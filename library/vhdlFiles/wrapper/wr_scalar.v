// Library unit wr_scalar (flow/wrapper_units.py): flow/rtl/wrapper/wr_scalar.v with no parameters.
// Region wrapper sub-unit (README.md): scalar argument k, its register at 0x40 + 4k (num = k,
// tied by the wrapper), written while the kernel is idle, and its start token, which carries the
// value into the circuit.
// Library variant: wr_scalar.
`default_nettype none
module wr_scalar (
    input  wire        clk,
    input  wire        rst,
    input  wire [19:0] addr,
    input  wire [31:0] wdata,
    // the request chain
    input  wire        tok_i,
    input  wire        wr_i,
    input  wire [31:0] rd_i,
    output reg         tok_o = 1'b0,
    output reg         wr_o = 1'b0,
    output reg  [31:0] rd_o = 32'd0,
    // the finish chain
    input  wire        fin_i,
    output reg         fin_o = 1'b0,
    // from wr_ctrl (core_rst: also "idle")
    input  wire        core_rst,
    input  wire        go,
    // the kernel's constant
    input  wire [2:0]  num,
    // to the circuit
    output reg  [31:0] value = 32'd0,
    output wire        start_valid,
    input  wire        start_ready
);
    wire mine = addr[19:5] == 15'd2 && addr[4:2] == num;

    always @(posedge clk) begin
        tok_o <= 1'b0;
        if (!rst && tok_i) begin
            tok_o <= 1'b1;
            wr_o  <= wr_i;
            rd_o  <= !wr_i && mine ? value : rd_i;
            if (wr_i && mine && core_rst) value <= wdata;
        end
    end

    reg give = 1'b0, taken = 1'b0;
    assign start_valid = give;
    always @(posedge clk)
        if (core_rst) begin
            give <= 1'b0; taken <= 1'b0; fin_o <= 1'b0;
        end else begin
            if (go) give <= 1'b1;
            else if (give && start_ready) begin give <= 1'b0; taken <= 1'b1; end
            fin_o <= fin_i && taken;
        end
endmodule
`default_nettype wire
