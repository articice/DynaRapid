// Library unit wr_ring_tx_A6 (flow/wrapper_units.py): flow/rtl/wrapper/wr_ring.v with AW = 6, ENGINE = 2.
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
module wr_ring_tx_A6 #(
    parameter integer AW = 6,
    parameter integer ENGINE = 2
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

// warp-net's ring engine (host/crates/warp-net/rtl/warp_net_ring_tx.v)
// warp-net transmit ring engine: turns the records a kernel puts in its Tx ring into frames for
// the region's net_tx port. Sits in the region wrapper next to the ring's memory.
//
// Ring layout (warp-net): word 0 head (the kernel's), word 1 tail (this engine's), words 2..N-1
// data; a record is a header word (len | peer << 16 | port << 24) and its payload words. The
// engine polls the head, reads a record one word per cycle, and sends it as a frame whose header
// travels in band, in its own bytes (see warp_net_l2_tx.v):
//    5      destination card       14  destination port      15  source port (PORT)
//   16..17  payload length (big endian)
// Everything else in bytes 0..19 is zero; the static shell fills in the MACs and the EtherType and
// stamps the source port with the region's own. The payload follows from byte 20 (word 5), so the
// frame is word aligned at any width. The engine frees the record's words by writing the tail
// once the frame's last beat is taken.
//
// A reset in the middle of a frame (the kernel stops, the region is reset) ends the frame with a
// last beat marked bad (m_bad), so the static FIFO drops the part already sent instead of joining
// it to the next frame.
//
// Memory port: `ra` is read asynchronously (distributed RAM), `rd` is that word in the same cycle.
// A write is held on we/wa/wd until `wack` (the circuit has the write port first).
// rst is held while the kernel isn't running: the ring starts empty with each call.
`default_nettype none
module warp_net_ring_tx #(
    parameter N = 64,               // ring words
    parameter [7:0] PORT = 8'd0,    // this ring's port: the frames' source port
    parameter DATA_W = 64
) (
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     clear,          // zeroes the counters (at a call's start)

    output reg  [$clog2(N)-1:0]     ra,
    input  wire [31:0]              rd,
    output reg                      we,
    output reg  [$clog2(N)-1:0]     wa,
    output reg  [31:0]              wd,
    input  wire                     wack,

    output reg                      m_valid,
    input  wire                     m_ready,
    output reg  [DATA_W-1:0]        m_data,
    output reg  [DATA_W/8-1:0]      m_keep,
    output reg                      m_last,
    output reg                      m_bad,

    output reg  [31:0]              frames
);
    localparam AW = $clog2(N), CAP = N - 2, K = DATA_W / 8, WPB = DATA_W / 32, HW = 5;

    function [AW-1:0] nxt(input [AW-1:0] i); nxt = i + 1 < CAP ? i + 1 : 0; endfunction
    function [AW-1:0] clamp(input [31:0] v); clamp = v < CAP ? v[AW-1:0] : 0; endfunction
    function [K-1:0] keep_n(input [16:0] n);        // the first n bytes
        integer b;
        for (b = 0; b < K; b = b + 1) keep_n[b] = b < n;
    endfunction

    localparam S_POLL = 0, S_HDR = 1, S_FILL = 2, S_EMIT = 3, S_TAIL = 4;
    reg [2:0]       st = S_POLL;
    reg [AW-1:0]    tail = 0, idx = 0;
    reg [15:0]      total = 0, j = 0;                // frame words (header and payload), next word
    reg [16:0]      rem = 0;                         // frame bytes not yet in a beat
    reg [$clog2(WPB):0] w = 0;
    reg             last = 1'b0, in_frame = 1'b0;
    reg [7:0]       card = 0, port = 0;
    reg [15:0]      len = 0;
    reg [DATA_W-1:0] beat = {DATA_W{1'b0}};

    // the frame's words: the in-band header (bytes 0..19), then the payload from the ring
    reg [31:0] word;
    always @(*) case (j)
        16'd1:   word = {16'h0000, card, 8'h00};               // byte 5: destination card
        16'd3:   word = {PORT, port, 16'h0000};                // bytes 14, 15: ports
        16'd4:   word = {16'h0000, len[7:0], len[15:8]};       // bytes 16, 17: length
        16'd0, 16'd2: word = 32'd0;
        default: word = rd;
    endcase

    wire take = m_valid && m_ready;
    always @(posedge clk) begin
        if (take) in_frame <= !m_last;
        if (rst) begin
            st <= S_POLL; ra <= 0; tail <= 0; we <= 1'b0;
            wa <= 0; wd <= 32'd0;   // outputs too (see warp_net_l2_rx.v)
            if (in_frame || m_valid) begin           // end the frame: a bad last beat
                if (take) begin m_valid <= 1'b0; in_frame <= 1'b0; end
                else begin m_valid <= 1'b1; m_last <= 1'b1; m_bad <= 1'b1; m_keep <= 1; m_data <= 0; end
            end else begin
                m_valid <= 1'b0; m_data <= {DATA_W{1'b0}}; m_keep <= {K{1'b0}}; m_last <= 1'b0; m_bad <= 1'b0;
            end
        end else case (st)
            S_POLL:                                  // ra = 0: rd is the head
                if (clamp(rd) != tail) begin
                    ra <= 2 + tail;
                    st <= S_HDR;
                end
            S_HDR: begin                             // rd is the record's header
                card  <= rd[23:16];
                port  <= rd[31:24];
                len   <= rd[15:0];
                total <= HW + ((rd[15:0] + 16'd3) >> 2);
                rem   <= 17'd20 + rd[15:0];
                j     <= 0;
                w     <= 0;
                idx   <= nxt(tail);
                ra    <= 2 + nxt(tail);              // the first payload word, read when j = HW
                beat  <= {DATA_W{1'b0}};
                st    <= S_FILL;
            end
            S_FILL: begin
                beat[32*w +: 32] <= word;
                if (j >= HW) begin idx <= nxt(idx); ra <= 2 + nxt(idx); end
                j <= j + 1;
                w <= w + 1;
                if (j + 1 == total) begin last <= 1'b1; st <= S_EMIT; end
                else if (w + 1 == WPB) begin last <= 1'b0; st <= S_EMIT; end
            end
            S_EMIT:
                if (!m_valid) begin
                    m_valid <= 1'b1;
                    m_data  <= beat;
                    m_keep  <= keep_n(rem < K ? rem : K);
                    m_last  <= last;
                    m_bad   <= 1'b0;
                    rem     <= rem < K ? 17'd0 : rem - K;
                end else if (m_ready) begin
                    m_valid <= 1'b0;
                    beat    <= {DATA_W{1'b0}};
                    w       <= 0;
                    if (last) begin
                        we <= 1'b1; wa <= 1; wd <= idx;   // free the record's words
                        frames <= frames + 32'd1;
                        st <= S_TAIL;
                    end else st <= S_FILL;           // ra already points at the next word
                end
            S_TAIL:
                if (wack) begin
                    we   <= 1'b0;
                    tail <= idx;
                    ra   <= 0;
                    st   <= S_POLL;
                end
        endcase
        if (clear) frames <= 32'd0;
    end
endmodule
`default_nettype wire
