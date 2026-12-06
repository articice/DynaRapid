#!/usr/bin/env bash
# Regression test: FinishRegion with partition pins below the region.
#
# Vivado puts some partition pins on wires that begin in the static rows below a region's pblock and
# end inside it (a warp BCU1525 shell's regions 1 and 2: 66 and 81 pins; Varium region 1: 15). A
# boundary net from the static side hangs its region sinks below that node, so routes must start
# there although the node's tile is outside the footprint. Before that (2026-12-06), every such net
# failed with "expanded 0": fir -O0 in BCU region 2 left 89 boundary sinks unrouted, on RapidWright
# 2023.2.2 as on 2024.2.3. FinishRegionStartTest covers the start rule on its own.
#
# Fixture (make_fixture.tcl, Vivado 2022.1, from its own Verilog, no IP): a region of 64 flip-flops in
# clock region X1Y12 of the xcvu9p, its abstract shell, whose static flip-flops two clock regions
# down reach the region's partition pins on its bottom row (46 of 128 on wires that begin below the
# pblock), and the region's contents placed by Vivado with nothing routed, as DynaRapid leaves them.
# Pass: the fixture has partition pins below the region, FinishRegion exits 0, every boundary sink is
# routed, and no region net is left for Vivado.
#
# usage: run.sh [work dir]      exit 0 on pass
#   DR_CLASSES   another DynaRapid build (default build/classes/java/main)
set -o pipefail
T=$(realpath "$(dirname "$0")"); DR=$(realpath "$T/../../..")
W=$(realpath -m "${1:-$(mktemp -d "${TMPDIR:-/tmp}/finish_partition_pins.XXXXXX")}"); mkdir -p "$W"
. "$DR/scripts/rapidwright.sh"
CP="${DR_CLASSES:-$DR/build/classes/java/main}:$RW_CP"
# RapidWright may write next to a checkpoint (an EDIF cache): the fixture is read from a copy
cp "$T"/fixture/* "$W"/

# the case this test is for: partition pins whose node starts outside the footprint
tr -s ' \\' '\n' < "$W/footprint.tcl" | grep -E '^[A-Z]' | sort -u > "$W/footprint_tiles.txt"
below=$(cut -f2 "$W/pplocs.txt" | cut -d/ -f1 | sort | join -v1 - "$W/footprint_tiles.txt" | grep -c '^INT_')
[ "$below" -gt 0 ] || { echo "FAIL finish_partition_pins: no partition pin below the region in the fixture"; exit 2; }

(cd "$DR" && java -Xmx6G -cp "$CP" -Dfinish.footprint="$W/footprint.tcl" -Dfinish.placement="$W/placement.tcl" \
    -Dfinish.pplocs="$W/pplocs.txt" ch.agsl.dynarapid.entry.FinishRegion "$W/abstract.dcp" "$W/rm.dcp" u_rm "$W/fin.dcp") \
    > "$W/finish.log" 2>&1
rc=$?
grep -q 'FINISH partition-pin nodes' "$W/finish.log" || { echo "FAIL finish_partition_pins: FinishRegion did not run (see $W/finish.log)"; exit 2; }
boundary=$(grep -m1 -E '^FINISH boundary [0-9.]+ s:' "$W/finish.log")
failed=$(sed -E -n 's/.* ([0-9]+) failed;.*/\1/p' <<< "$boundary")
left=$(sed -E -n 's/^FINISH write .*; ([0-9]+) region nets left for Vivado/\1/p' "$W/finish.log")
if [ $rc = 0 ] && [ "$failed" = 0 ] && [ "$left" = 0 ]; then
    echo "PASS finish_partition_pins: $below partition pins below the region; ${boundary#FINISH }"
    exit 0
fi
echo "FAIL finish_partition_pins: exit $rc, ${failed:-?} boundary sinks failed, ${left:-?} nets left for Vivado ($below partition pins below the region; see $W/finish.log)"
grep -m5 'FINISH   failed' "$W/finish.log"
exit 1
