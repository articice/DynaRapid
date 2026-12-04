#!/usr/bin/env bash
# An LSQ core cut into library sub-units of at most a few columns (warp docs/plans/lsq-subunits.md;
# the 2026-11-11 S6y split): 6 load sub-units (the load entries, 16/6 each), a store and a control
# sub-unit. Each holds its registers and a copy of their input cones (lsq_slice_cones.py), cut at
# can_load_<i> and st_ld_conflict_curr[<i>] (load entry i blocks the store at stq_issue: without
# that cut, the control sub-unit copied every entry's address comparators, 1.4k LUTs at a 12-bit
# address; wide cores keep the net through synthesis, lsq_subunits.py), with the store queue's
# address and status registers, stq_tail and stq_issue copied into every load sub-unit that reads
# them, so a register-to-register path crosses at most one boundary.
#
# usage: lsq_slice.sh <core unit> [part]       (part default xcu55n)
#   needs library/vhdlSynthDCPs/<part>/<core>_synth.edf (GenerateSynthesis -m <core> -vhdl);
#   writes per sub-unit <core>_S6y<L0..L5|ST|CT>: vhdlSynthDCPs/<part>/<sub>_synth.{dcp,edf},
#   vhdlFiles/lsq/<sub>.vhd (funcsim), and vhdlSynthDCPs/<part>/<core>.slices.json, the map that
#   LsqRequirement uses to put the sub-units in place of the core:
#     {"core", "subunits": {"L0": <sub>, ...}, "hub": "ST",
#      "ports": {"L0": [[port, "in"|"out", [core port bits]], ...], ...}}
#   Work files in library/lsqSlices/<part>/<core>/. Last: the sub-units joined back into one
#   netlist (Rejoin) and simulated against the core's VHDL (shape_cosim.py); exit 1 on mismatches.
set -eo pipefail
core=$1 part=${2:-xcu55n}
[ -n "$core" ] || { sed -n '2,/^set /p' "$0" | sed 's/^# \{0,1\}//; /^set /d'; exit 2; }
DR=$(realpath "$(dirname "$0")/..")
case $part in xcu55n) full=xcu55n-fsvh2892-2L-e;; xcvu9p) full=xcvu9p-fsgd2104-2L-e;; *) echo "lsq_slice: part $part?"; exit 2;; esac
. "$DR/scripts/rapidwright.sh"
CP="$DR/build/classes/java/main:$RW_CP"
S=$DR/library/vhdlSynthDCPs/$part E=$S/${core}_synth.edf O=$DR/library/lsqSlices/$part/$core
[ -f "$E" ] || { echo "lsq_slice: no $E (GenerateSynthesis -m $core -vhdl -part $part)"; exit 2; }
mkdir -p "$O"
J() { java -Xmx6G -cp "$CP" ch.agsl.dynarapid.lsq.slice."$@"; }
J Hgraph "$E" "$O"
python3 -I "$DR/scripts/lsq_slice_cones.py" "$O" --groups 6 --cut 'can_load_(\d+)' --cut 'st_ld_conflict_curr\[(\d+)\]' \
    --replicate '/stq_(addr|addr_valid|alloc|exec|data_valid)_\d+_q_reg' --replicate '/stq_tail_q_reg' --replicate '/stq_issue_q_reg' \
    --write "$O/s6y" > "$O/cones.log"
labels=(L0 L1 L2 L3 L4 L5 ST CT); args=(); : > "$O/mk.tcl"
for b in 0 1 2 3 4 5 6 7; do
    n=${core}_S6y${labels[$b]}
    J SliceCones "$E" "$O/cells.tsv" "$O/s6y.assign.tsv" $b $n "$O/$n.edf" "$O/$n.ports.tsv" $full | grep -E "^block|Exception"
    args+=("$O/$n.edf:$O/$n.ports.tsv")
    cat >> "$O/mk.tcl" <<EOF
read_edif {$O/$n.edf}
link_design -part $full -mode out_of_context -top $n
write_checkpoint -force {$S/${n}_synth.dcp}
write_edif -force {$S/${n}_synth.edf}
write_vhdl -force -mode funcsim {$DR/library/vhdlFiles/lsq/$n.vhd}
close_design
EOF
done
mkdir -p "$O/rj"
J Rejoin "$E" "$O/rj/$core.edf" $full "${args[@]}" | grep REJOIN
cat >> "$O/mk.tcl" <<EOF
read_edif {$O/rj/$core.edf}
link_design -part $full -mode out_of_context -top $core
write_checkpoint -force {$O/rejoin.dcp}
EOF
python3 - "$O" "$core" "$S/$core.slices.json" "${labels[@]}" <<'EOF'
import json, sys
o, core, out, labels = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
m = {'core': core, 'subunits': {}, 'hub': 'ST', 'ports': {}}
for l in labels:
    n = f'{core}_S6y{l}'
    m['subunits'][l] = n
    m['ports'][l] = [[f[0], f[1], [t for t in f[2].split(',') if t]]
                     for f in (x.rstrip('\n').split('\t') for x in open(f'{o}/{n}.ports.tsv')) if f[0]]
json.dump(m, open(out, 'w'), indent=1)
print(f'lsq_slice: map {out}')
EOF
(cd "$O" && source ~/Xilinx/Vivado/2022.1/settings64.sh > /dev/null && vivado -mode batch -nojournal -nolog -source mk.tcl > mk.log 2>&1) \
    || { grep -m3 ERROR "$O/mk.log"; exit 1; }
cd "$DR" && timeout 3000 python3 scripts/shape_cosim.py "$O/rejoin.dcp" --unit "$core" --cycles 5000 --work "$O/cosim" > "$O/cosim.log" 2>&1 \
    || { tail -3 "$O/cosim.log"; exit 1; }
tail -1 "$O/cosim.log"
