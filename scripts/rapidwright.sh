# Sourced by the scripts: RW, the RapidWright checkout DynaRapid compiles and runs against, and
# RW_CP, its class path. Default ~/RapidWright-2023.2.2: branch ag-2023.2.2, a worktree of the
# RapidWright repository DynaRapid sits in (v2023.2.2-beta + the ag branch's PartialRouter fixes +
# createCeSrRstPinsToVCC). router/Safe* use its RouteNodeGraph API and its GND-to-VCC LUT-input
# inversion, so DynaRapid no longer compiles against ../ (branch ag, 2023.2.0).
# DYNARAPID_RW=<checkout> overrides (bin/ built, jars/ present).
RW=${DYNARAPID_RW:-$HOME/RapidWright-2023.2.2}
[ -d "$RW/bin/com/xilinx" ] || { echo "RapidWright checkout $RW: no bin/com/xilinx (DYNARAPID_RW)" >&2; exit 1; }
RW_CP="$RW/bin:$RW/jars/*"
