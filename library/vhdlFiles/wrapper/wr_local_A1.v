// Library unit wr_local_A1 (flow/wrapper_units.py): flow/rtl/wrapper/wr_local.v with AW = 1.
// Region wrapper sub-unit (README.md): one of the kernel's own block-RAM arrays (warp-hls `Bram`,
// the signature's `locals`), the circuit's alone: block RAM written on one port and read on the
// other, no bus window. 1 << AW words.
// Library variant: wr_local_A<AW>.
`default_nettype none
module wr_local_A1 #(
    parameter integer AW = 1
) (
    input  wire          clk,
    input  wire          rst,          // not used: every library unit has clk and rst (DynaRapid's pin exposure)
    // the finish chain
    input  wire          fin_i,
    output reg           fin_o = 1'b0,
    // from wr_ctrl
    input  wire          core_rst,
    input  wire          go,
    // the circuit's port for this memory, and its start and end tokens
    input  wire          c_en,
    input  wire [AW-1:0] c_a,
    output reg  [31:0]   c_q = 32'd0,
    input  wire          c_we,
    input  wire [AW-1:0] c_wa,
    input  wire [31:0]   c_wd,
    output wire          start_valid,
    input  wire          start_ready,
    input  wire          end_valid
);
    (* ram_style = "block" *) reg [31:0] mem [0:(1 << AW) - 1];
    always @(posedge clk) begin
        if (c_we) mem[c_wa] <= c_wd;
        if (c_en) c_q <= mem[c_a];
    end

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
