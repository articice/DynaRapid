// Library unit wr_stop (flow/wrapper_units.py): flow/rtl/wrapper/wr_stop.v with no parameters.
// Region wrapper sub-unit (README.md): the hidden `warp_stop` memory of a kernel that calls
// process::stop_requested(): every load answers the stop request bit (CTRL bit 4); stores are
// ignored. Its start and end tokens are a memory's.
// Library variant: wr_stop.
`default_nettype none
module wr_stop (
    input  wire        clk,
    input  wire        rst,          // not used: every library unit has clk and rst (DynaRapid's pin exposure)
    // the finish chain
    input  wire        fin_i,
    output reg         fin_o = 1'b0,
    // from wr_ctrl
    input  wire        core_rst,
    input  wire        go,
    input  wire        stop_req,
    // the circuit's port for warp_stop (its addresses and stores are not used)
    input  wire        c_en,
    output reg  [31:0] c_q = 32'd0,
    output wire        start_valid,
    input  wire        start_ready,
    input  wire        end_valid
);
    always @(posedge clk) if (c_en) c_q <= {31'd0, stop_req};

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
