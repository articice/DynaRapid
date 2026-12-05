# Sourced by the scripts: RW, the RapidWright checkout DynaRapid compiles and runs against, and
# RW_CP, its class path. Default ~/RapidWright-2024.2.3: branch ag-2024.2.3 (v2024.2.3 + the
# 2026.2.0 fix for parallel EDIF loads + createCeSrRstPinsToVCC for FFs behind LUT routethrus),
# needed for AWS F2's xcvu47p and its shell checkpoint. router/Safe* use its routing-graph API,
# so DynaRapid compiles against neither ~/RapidWright-2023.2.2 (ag-2023.2.2) nor ../ (ag) any more.
# DYNARAPID_RW=<checkout> overrides (bin/ built, jars/ present).
RW=${DYNARAPID_RW:-$HOME/RapidWright-2024.2.3}
[ -d "$RW/bin/com/xilinx" ] || { echo "RapidWright checkout $RW: no bin/com/xilinx (DYNARAPID_RW)" >&2; exit 1; }
RW_CP="$RW/bin:$RW/jars/*"
