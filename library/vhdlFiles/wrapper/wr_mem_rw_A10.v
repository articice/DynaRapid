// Library unit wr_mem_rw_A10 (flow/wrapper_units.py): flow/rtl/wrapper/wr_mem.v with AW = 10, RW = 1.
// Region wrapper sub-unit (README.md): one memory argument of the kernel.
//   RW = 0: read-only for the circuit (`&[T]`): block RAM, the circuit on port A, the bus on port B.
//   RW = 1: `&mut` or `Shared`: block RAM, the circuit's loads on port A; port B takes the
//           circuit's stores while the kernel runs and the bus otherwise (a bus write while it runs
//           is dropped). The host can read it while the kernel runs: a bus read waits for a cycle
//           without a store (its token waits with it).
// Its bus window is memory n's, 0x10000 * (n + 1), one 32-bit word per 4 bytes; it also answers
// its BUF_DEPTH register, 0x20 + 4n. win (= n + 1), num (= n) and depth are tied by the wrapper.
// DW: element bits (8, 16 or 32), one element per bus word: a bus write keeps wdata's low DW bits,
// a bus read returns the element zero-extended to 32 bits.
// Library variants: wr_mem_ro_A<AW>, wr_mem_rw_A<AW> (DW = 32), wr_mem_ro_A<AW>_D<DW>, wr_mem_rw_A<AW>_D<DW>.
`default_nettype none
module wr_mem_rw_A10 #(
    parameter integer AW = 10,
    parameter integer RW = 1,
    parameter integer DW = 32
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
    // the kernel's constants
    input  wire [3:0]    win,
    input  wire [2:0]    num,
    input  wire [15:0]   depth,
    // the circuit's port for this memory, and its start and end tokens
    input  wire          c_en,
    input  wire [AW-1:0] c_a,
    output reg  [DW-1:0] c_q = {DW{1'b0}},
    input  wire          c_we,
    input  wire [AW-1:0] c_wa,
    input  wire [DW-1:0] c_wd,
    output wire          start_valid,
    input  wire          start_ready,
    input  wire          end_valid
);
    wire [AW-1:0] host_a = addr[AW+1:2];
    wire          in_win = addr[19:16] == win;
    wire          in_dep = addr[19:5] == 15'd1 && addr[4:2] == num;
    reg  [31:0]   host_q = 32'd0;

    generate if (RW == 0) begin : ro
        (* ram_style = "block" *) reg [DW-1:0] mem [0:(1 << AW) - 1];
        always @(posedge clk) begin
            if (c_en) c_q <= mem[c_a];
            if (tok_i && wr_i && in_win) mem[host_a] <= wdata[DW-1:0];
            host_q <= mem[host_a];
        end

        // the request chain: one cycle per token; host_q already holds the word at addr, which
        // has been stable since the strobe (wr_ctrl, the head, is at least one cycle ahead)
        always @(posedge clk) begin
            tok_o <= 1'b0;
            if (!rst && tok_i) begin
                tok_o <= 1'b1;
                wr_o  <= wr_i;
                rd_o  <= wr_i ? rd_i : in_win ? host_q : in_dep ? {16'd0, depth} : rd_i;
            end
        end
    end else begin : rw
        (* ram_style = "block" *) reg [DW-1:0] mem [0:(1 << AW) - 1];
        reg           hold = 1'b0, got = 1'b0;   // a bus read waiting for port B; its word read
        wire          core  = running && c_we;
        wire          b_we  = core || (tok_i && wr_i && in_win && !running);
        wire          b_en  = b_we || (hold && !core);
        wire [AW-1:0] b_a   = core ? c_wa : host_a;
        wire [DW-1:0] b_d   = core ? c_wd : wdata[DW-1:0];
        always @(posedge clk) begin
            if (c_en) c_q <= mem[c_a];
            if (b_en) begin
                if (b_we) mem[b_a] <= b_d;
                host_q <= mem[b_a];
            end
        end

        // the request chain: one cycle per token, except a read of the window, whose token
        // waits for port B
        always @(posedge clk) begin
            tok_o <= 1'b0;
            if (rst) begin
                hold <= 1'b0;
                got  <= 1'b0;
            end else begin
                if (tok_i && !wr_i && in_win) begin
                    hold <= 1'b1;
                end else if (tok_i) begin
                    tok_o <= 1'b1;
                    wr_o  <= wr_i;
                    rd_o  <= !wr_i && in_dep ? {16'd0, depth} : rd_i;
                end
                if (hold && !core) begin hold <= 1'b0; got <= 1'b1; end
                if (got) begin
                    got   <= 1'b0;
                    tok_o <= 1'b1;
                    wr_o  <= 1'b0;
                    rd_o  <= host_q;
                end
            end
        end
    end endgenerate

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
