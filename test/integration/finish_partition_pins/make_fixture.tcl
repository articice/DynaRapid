# Makes this test's fixture: a small DFX design on the xcvu9p, all of it from the Verilog below (no
# IP), whose region sits one clock region above the static flip-flops that drive and read it, so Vivado
# puts partition pins on wires that begin below the region's pblock (as in a warp BCU1525 shell's
# regions 1 and 2: 66 and 81 pins). Outputs in <out dir>:
#   abstract.dcp, abstract.edf     the region's abstract shell (write_abstract_shell) and its netlist
#   footprint.tcl, placement.tcl   the region's routing and placement tiles (hd_visual)
#   pplocs.txt                     the region's partition-pin nodes ("<pin>\t<node>", get_pplocs)
#   rm.dcp, rm.edf                 the region's contents placed by Vivado, no boundary or clock
#                                  routing: what FinishRegion gets from DynaRapid
# usage: vivado -mode batch -source make_fixture.tcl -tclargs <out dir>     (Vivado 2022.1)
set out [file normalize [lindex $argv 0]]
set part xcvu9p-fsgd2104-2L-e
file mkdir $out/work
cd $out/work

set fh [open top.v w]
puts $fh {
// the region: 64 flip-flops from its inputs to its outputs
module rm (input wire clk, input wire [63:0] din, output wire [63:0] dout);
    (* DONT_TOUCH = "yes" *) reg [63:0] q = 0;
    always @(posedge clk) q <= din;
    assign dout = q;
endmodule

// static: a shift register into the region and a register out of it
module top (input wire clk, input wire si, output wire so);
    (* DONT_TOUCH = "yes", SHREG_EXTRACT = "no" *) reg [63:0] to_rm = 0;
    (* DONT_TOUCH = "yes", SHREG_EXTRACT = "no" *) reg [63:0] from_rm = 0;
    wire [63:0] dout;
    always @(posedge clk) begin
        to_rm <= {to_rm[62:0], si ^ from_rm[63]};
        from_rm <= dout;
    end
    assign so = from_rm[0];
    (* KEEP_HIERARCHY = "yes" *) rm u_rm (.clk(clk), .din(to_rm), .dout(dout));
endmodule
}
close $fh

# the whole design: the region's pblock is clock region X1Y12 (rows 720-779, in SLR2), the static
# flip-flops in clock region X1Y10 (rows 600-659)
read_verilog top.v
synth_design -top top -part $part
set_property HD.RECONFIGURABLE true [get_cells u_rm]
create_pblock pblock_rm
resize_pblock pblock_rm -add CLOCKREGION_X1Y12:CLOCKREGION_X1Y12
add_cells_to_pblock pblock_rm [get_cells u_rm]
set_property SNAPPING_MODE ON [get_pblocks pblock_rm]
create_pblock pblock_static
resize_pblock pblock_static -add CLOCKREGION_X1Y10:CLOCKREGION_X1Y10
add_cells_to_pblock pblock_static [get_cells -filter {NAME =~ to_rm_reg* || NAME =~ from_rm_reg*}]
# the partition pins on the region's bottom row of switch boxes, so the routes from the static
# flip-flops two clock regions down reach them on wires that begin below the pblock
set bottom [lsort -dictionary [get_tiles -of [get_clock_regions X1Y12] -filter {TYPE == INT && NAME =~ *Y720}]]
set i 0
foreach pin [get_pins -filter {REF_PIN_NAME != clk} -of [get_cells u_rm]] {
    set_property HD.PARTPIN_LOCS [lindex $bottom [expr {$i % [llength $bottom]}]] $pin
    incr i
}
create_clock -period 4 -name clk [get_ports clk]
# the I/O pins go where the placer puts them (no bitstream is written): the clock input needn't be a
# clock-capable pin
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets -of [get_pins -of [get_cells -hier -filter {REF_NAME =~ BUFG*}] -filter {DIRECTION == IN}]]
opt_design
place_design
route_design

set fh [open $out/pplocs.txt w]
foreach pin [get_pins -of [get_cells u_rm]] {
    foreach node [get_pplocs -quiet -pins $pin] {
        puts $fh "[string range [get_property NAME $pin] [string length u_rm/] end]\t$node"
    }
}
close $fh
file delete -force hd_visual
write_abstract_shell -force -cell [get_cells u_rm] $out/abstract.dcp
file rename -force hd_visual/pblock_rm_Routing_AllTiles.tcl $out/footprint.tcl
file rename -force hd_visual/pblock_rm_Placement_AllTiles.tcl $out/placement.tcl
# the region's contents as DynaRapid leaves them: placed (here where Vivado placed them in context),
# no routing on the nets that cross the boundary nor on the clock
route_design -unroute -nets [get_nets -of [get_pins -of [get_cells u_rm]]]
write_checkpoint -force -cell [get_cells u_rm] $out/rm.dcp
close_project
# RapidWright reads a DCP's netlist from the EDIF next to it
foreach d {abstract rm} {
    open_checkpoint $out/$d.dcp
    write_edif -force $out/$d.edf
    close_project
}
cd $out
file delete -force $out/work
