// Library unit wr_ring_rx_A6 (flow/wrapper_units.py): flow/rtl/wrapper/wr_ring.v with AW = 6, ENGINE = 1.
// Region wrapper sub-unit (README.md): a warp-net ring, a memory argument written by both sides
// while the kernel runs (each word has one writer: data and head the producer, tail the
// consumer). Distributed RAM; the circuit's stores can't wait, so they have the write port first,
// then the network engine's, then a bus write, which waits in pend for a free cycle (its token
// waits with it, so the ack comes once the word is in).
//   ENGINE = 0: no engine (`&Ring<N>`, between the kernel and the host)
//   ENGINE = 1: warp-net's Rx ring engine (`&Rx<N>`): net_rx_* in; registers 0x60 NET_RX_RECORDS,
//               0x64 NET_RX_DROPPED
//   ENGINE = 2: warp-net's Tx ring engine (`&Tx<N>`): net_tx_* out; register 0x68 NET_TX_FRAMES
// The ring holds 1 << AW words. Bus window and BUF_DEPTH as in wr_mem.v.
// Library variants: wr_ring_A<AW>, wr_ring_rx_A<AW>, wr_ring_tx_A<AW>.
`default_nettype none
module wr_ring_rx_A6 #(
    parameter integer AW = 6,
    parameter integer ENGINE = 1
) (
    input  wire          clk,
    input  wire          rst,
    input  wire [19:0]   addr,
    input  wire [31:0]   wdata,
    // the request chain
    input  wire          tok_i,
    input  wire          wr_i,
    input  wire [31:0]   rd_i,
    output reg           tok_o = 1'b0,
    output reg           wr_o = 1'b0,
    output reg  [31:0]   rd_o = 32'd0,
    // the finish chain
    input  wire          fin_i,
    output reg           fin_o = 1'b0,
    // from wr_ctrl
    input  wire          core_rst,
    input  wire          go,
    input  wire          running,
    input  wire          call,
    // the kernel's constants
    input  wire [3:0]    win,
    input  wire [2:0]    num,
    input  wire [15:0]   depth,
    // the circuit's port for this memory, and its start and end tokens
    input  wire          c_en,
    input  wire [AW-1:0] c_a,
    output reg  [31:0]   c_q = 32'd0,
    input  wire          c_we,
    input  wire [AW-1:0] c_wa,
    input  wire [31:0]   c_wd,
    output wire          start_valid,
    input  wire          start_ready,
    input  wire          end_valid,
    // the region's network ports (ENGINE = 1: Rx; 2: Tx; tie the inputs otherwise)
    input  wire          net_rx_valid,
    output wire          net_rx_ready,
    input  wire [63:0]   net_rx_data,
    input  wire          net_rx_first,
    input  wire          net_rx_last,
    output wire          net_tx_valid,
    input  wire          net_tx_ready,
    output wire [63:0]   net_tx_data,
    output wire [7:0]    net_tx_keep,
    output wire          net_tx_last,
    output wire          net_tx_bad
);
    wire [AW-1:0] host_a = addr[AW+1:2];
    wire          in_win = addr[19:16] == win;
    wire          in_dep = addr[19:5] == 15'd1 && addr[4:2] == num;

    (* ram_style = "distributed" *) reg [31:0] mem [0:(1 << AW) - 1];
    reg  [31:0]   host_q = 32'd0;
    reg           pend = 1'b0;
    reg  [AW-1:0] pa = {AW{1'b0}};
    reg  [31:0]   pd = 32'd0;
    wire          core = running && c_we;
    // the network engine: reads asynchronously, writes after the circuit
    wire [AW-1:0] era, ewa;
    wire [31:0]   ewd;
    wire          ewe;
    wire          eng = ewe && !core;
    wire          bus = pend && !core && !ewe;
    always @(posedge clk) begin
        if (core) mem[c_wa] <= c_wd;
        else if (eng) mem[ewa] <= ewd;
        else if (bus) mem[pa] <= pd;
        if (c_en) c_q <= mem[c_a];
        host_q <= mem[host_a];
    end

    // the engine's registers on the bus
    wire [31:0] reg_a, reg_b;   // ENGINE 1: records at 0x60, dropped at 0x64; 2: frames at 0x68
    wire        in_reg_a = ENGINE == 1 ? addr == 20'h00060 : ENGINE == 2 ? addr == 20'h00068 : 1'b0;
    wire        in_reg_b = ENGINE == 1 && addr == 20'h00064;
    generate if (ENGINE == 1) begin : rx
        warp_net_ring_rx #(.N(1 << AW)) engine (
            .clk(clk), .rst(core_rst), .clear(call),
            .s_valid(net_rx_valid), .s_ready(net_rx_ready), .s_data(net_rx_data), .s_first(net_rx_first),
            .s_last(net_rx_last),
            .ra(era), .rd(mem[era]), .we(ewe), .wa(ewa), .wd(ewd), .wack(eng),
            .records(reg_a), .dropped(reg_b));
        assign {net_tx_valid, net_tx_data, net_tx_keep, net_tx_last, net_tx_bad} = 75'd0;
    end else if (ENGINE == 2) begin : tx
        warp_net_ring_tx #(.N(1 << AW)) engine (
            .clk(clk), .rst(core_rst), .clear(call),
            .ra(era), .rd(mem[era]), .we(ewe), .wa(ewa), .wd(ewd), .wack(eng),
            .m_valid(net_tx_valid), .m_ready(net_tx_ready), .m_data(net_tx_data), .m_keep(net_tx_keep),
            .m_last(net_tx_last), .m_bad(net_tx_bad), .frames(reg_a));
        assign reg_b = 32'd0;
        assign net_rx_ready = 1'b0;
    end else begin : none
        assign {era, ewa, ewd, ewe} = {(2 * AW + 33){1'b0}};
        assign {reg_a, reg_b} = 64'd0;
        assign net_rx_ready = 1'b0;
        assign {net_tx_valid, net_tx_data, net_tx_keep, net_tx_last, net_tx_bad} = 75'd0;
    end endgenerate

    // the request chain: one cycle per token, except a write to the ring, whose token waits until
    // the word is in
    always @(posedge clk) begin
        tok_o <= 1'b0;
        if (rst) begin
            pend <= 1'b0;
        end else begin
            if (tok_i && wr_i && in_win) begin
                pend <= 1'b1;
                pa   <= host_a;
                pd   <= wdata;
            end else if (tok_i) begin
                tok_o <= 1'b1;
                wr_o  <= wr_i;
                rd_o  <= wr_i ? rd_i : in_win ? host_q : in_dep ? {16'd0, depth} :
                         in_reg_a ? reg_a : in_reg_b ? reg_b : rd_i;
            end
            if (bus) begin
                pend  <= 1'b0;
                tok_o <= 1'b1;
                wr_o  <= 1'b1;
                rd_o  <= 32'd0;
            end
        end
    end

    // the start and end tokens
    reg give = 1'b0, taken = 1'b0, seen = 1'b0;
    assign start_valid = give;
    always @(posedge clk)
        if (core_rst) begin
            give <= 1'b0; taken <= 1'b0; seen <= 1'b0; fin_o <= 1'b0;
        end else begin
            if (go) give <= 1'b1;
            else if (give && start_ready) begin give <= 1'b0; taken <= 1'b1; end
            if (end_valid) seen <= 1'b1;
            fin_o <= fin_i && taken && seen;
        end
endmodule
`default_nettype wire

// warp-net's ring engine (host/crates/warp-net/rtl/warp_net_ring_rx.v)
// warp-net receive ring engine: puts the frames from the region's net_rx port into a kernel's Rx
// ring. Sits in the region wrapper next to the ring's memory.
//
// The static shell has already done the hard part: its FIFO for this region holds whole frames
// for this region's port that the MAC received intact, and drops frames when it is full. So this
// engine takes its time: it reads the in-band header (warp_net_l2_tx.v: byte 11 the source card,
// 15 the source port, 16..17 the payload length), waits until the ring has room for the record,
// and writes a header word (len | source card << 16 | source port << 24) and the payload words,
// one per cycle, holding the stream meanwhile. The record is published by writing the head once
// all its words are in. A record larger than the whole ring is dropped, and so is a frame that
// ends before its length says it should; `dropped` counts both.
//
// The stream marks each frame's first beat (s_first), so the engine finds frame boundaries on
// its own: after a reset (a kernel call ends mid-frame, the region is reset or reconfigured) it
// skips beats until the next first one, and a frame that is cut short shows up as a first beat
// where the frame's next one should be.
//
// Memory port as in warp_net_ring_tx.v: asynchronous read of `ra`, writes held until `wack`.
// rst is held while the kernel isn't running.
`default_nettype none
module warp_net_ring_rx #(
    parameter N = 64,
    parameter DATA_W = 64
) (
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     clear,          // zeroes the counters (at a call's start)

    input  wire                     s_valid,
    output wire                     s_ready,
    input  wire [DATA_W-1:0]        s_data,
    input  wire                     s_first,
    input  wire                     s_last,

    output reg  [$clog2(N)-1:0]     ra,
    input  wire [31:0]              rd,
    output reg                      we,
    output reg  [$clog2(N)-1:0]     wa,
    output reg  [31:0]              wd,
    input  wire                     wack,

    output reg  [31:0]              records,
    output reg  [31:0]              dropped
);
    localparam AW = $clog2(N), CAP = N - 2, WPB = DATA_W / 32, HW = 5;

    function [AW-1:0] nxt(input [AW-1:0] i); nxt = i + 1 < CAP ? i + 1 : 0; endfunction
    function [AW-1:0] clamp(input [31:0] v); clamp = v < CAP ? v[AW-1:0] : 0; endfunction

    localparam S_HDR = 0, S_ROOM = 1, S_WRITE = 2, S_PUB = 3, S_END = 4, S_SKIP = 5;
    reg [2:0]    st = S_HDR;

    // the beat being read: words w..WPB-1 are still to use; w == WPB: empty
    reg [DATA_W-1:0] b = {DATA_W{1'b0}};
    reg          bl = 1'b1;                          // it was its frame's last beat
    reg [$clog2(WPB):0] w = WPB;
    wire [31:0]  bw = b[32*w +: 32];
    wire         empty = w == WPB;

    reg [AW-1:0] head = 0, widx = 0;
    reg [2:0]    j = 0;                              // header words read
    reg [15:0]   words = 0, cnt = 0;
    reg [7:0]    src_card = 0, src_port = 0;
    reg [15:0]   len = 0;
    wire [AW-1:0] tail = clamp(rd);                  // in S_ROOM, ra = 1
    wire [AW:0]  used = head >= tail ? head - tail : head + CAP - tail;
    wire [AW:0]  free = CAP - 1 - used;

    // the next word is needed and the beat is used up: take the next beat of this frame
    wire wr_free = !we || wack;
    wire more = empty && (st == S_HDR && j != 0 || st == S_WRITE && wr_free && cnt != words);
    wire need = more && !bl;
    // between frames: take the first beat of the next one, skipping any others
    wire start = empty && st == S_HDR && j == 0;
    // after a record: skip the rest of its frame, up to the next frame's first beat
    wire skip = st == S_SKIP && !s_first;
    assign s_ready = rst ? !s_first : need || start || skip;
    wire take = s_valid && s_ready;
    // the frame ended before its words did: it had its last beat, or the next frame begins
    wire short = more && (bl || s_valid && s_first);

    always @(posedge clk) begin
        if (take) begin b <= s_data; bl <= s_last; w <= 0; end
        if (rst) begin
            st <= S_HDR; head <= 0; we <= 1'b0; ra <= 1; j <= 0;
            wa <= 0; wd <= 32'd0;   // outputs too (see warp_net_l2_rx.v)
            w <= WPB; bl <= 1'b1;                    // whatever was taken is dropped
        end else if (short) begin
            we <= 1'b0;
            dropped <= dropped + 32'd1;
            j <= 0;
            st <= S_HDR;                             // a first beat waiting is the next frame
        end else case (st)
            S_HDR:
                if (start && take && !s_first) w <= WPB;   // not a frame's start: skip it
                else if (!empty) begin
                    case (j)
                        3'd2: src_card <= bw[31:24];
                        3'd3: src_port <= bw[31:24];
                        3'd4: len      <= {bw[7:0], bw[15:8]};
                        default: ;
                    endcase
                    w <= w + 1;
                    j <= j + 1;
                    if (j == HW - 1) begin
                        words <= ({bw[7:0], bw[15:8]} + 16'd3) >> 2;
                        ra <= 1;
                        st <= S_ROOM;
                    end
                end
            S_ROOM:                                  // rd: the tail
                if (1 + words > CAP - 1) begin
                    dropped <= dropped + 32'd1;      // can never fit
                    st <= S_END;
                end else if (free >= 1 + words) begin
                    we <= 1'b1; wa <= 2 + head; wd <= {src_port, src_card, len};
                    widx <= nxt(head); cnt <= 0;
                    st <= S_WRITE;
                end
            S_WRITE:
                if (wr_free) begin
                    if (cnt == words) begin          // header and payload are in: publish
                        we <= 1'b1; wa <= 0; wd <= widx;
                        st <= S_PUB;
                    end else if (!empty) begin
                        we <= 1'b1; wa <= 2 + widx; wd <= bw;
                        widx <= nxt(widx); cnt <= cnt + 1; w <= w + 1;
                    end else we <= 1'b0;             // waiting for the next beat
                end
            S_PUB:
                if (wack) begin
                    we <= 1'b0;
                    head <= widx;
                    records <= records + 32'd1;
                    st <= S_END;
                end
            S_END: begin                             // past the payload: on to the frame's end
                j <= 0;
                if (bl) begin
                    w <= WPB;                        // the rest of the last beat is padding
                    st <= S_HDR;
                end else st <= S_SKIP;
            end
            S_SKIP:
                if (s_valid && s_first) st <= S_HDR;          // the next frame
                else if (take) w <= WPB;
        endcase
        if (clear) begin records <= 32'd0; dropped <= 32'd0; end
    end
endmodule
`default_nettype wire
