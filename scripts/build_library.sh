#!/usr/bin/env bash
#
# Builds the DynaRapid component library for one part, one component at a time.
#
#   scripts/build_library.sh <part> <variants.txt> [workers]
#
# Two passes over the variant list:
#   pass1: up to PASS1_SHAPES shapes per component, so a usable library exists early
#   pass2: the full shape sweep (as in the published xcvu13p library)
#
# Restartable: finished components are marked in libbuild/<part>/state/<pass>/<name>.done
# and are skipped on the next start. A component that is interrupted mid-way is redone.
# Stop gracefully with:  touch libbuild/<part>/STOP   (workers exit after their current component)
# PASSES="pass1" builds only the early library (default: "pass1 pass2").
#
set -u

PART=${1:?usage: build_library.sh <part> <variants.txt> [workers]}
VARIANTS=${2:?usage: build_library.sh <part> <variants.txt> [workers]}
WORKERS=${3:-2}
PASS1_SHAPES=${PASS1_SHAPES:-3}
MIN_FREE_MEM_GB=${MIN_FREE_MEM_GB:-10}
JAVA_HEAP=${JAVA_HEAP:-6G}
PASSES=${PASSES:-pass1 pass2}
# JAVA_OPTS: extra JVM options for every DynaRapid step (e.g. -Ddynarapid.distinctPatterns=true with
# PASS1_SHAPES=N: N more shapes per unit, each at a column pattern it has no shape at yet)
JAVA_OPTS=${JAVA_OPTS:-}
# PBLOCK_UTIL: logic utilization shapes are first tried at (GeneratePblocks -util), e.g. 0.5 for
# shapes twice the unit's logic. Default: GeneratePblocks' own (1.0 for small units, 0.75 for large)
PBLOCK_UTIL=${PBLOCK_UTIL:-}

ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD=$ROOT/libbuild/$PART${BUILD_TAG:+-$BUILD_TAG}   # BUILD_TAG: separate state for a second build
. "$ROOT/scripts/rapidwright.sh"
CP="$ROOT/build/classes/java/main:$RW_CP"
LIBDIR=$ROOT/library/placedRoutedDCPs/$PART-0.1.1

mkdir -p "$BUILD/state" "$BUILD/logs"
cp "$VARIANTS" "$BUILD/variants.txt"

# Sub-units live in a folder of their own, in the library and in vhdlFiles (LocationParser):
#   lsq/      the pieces an LSQ is assembled from (lsq_core_, lsq_ga_, lsq_ptq_, lsq_qtp_); their
#             VHDL is written on demand by lsq_subunits.py
#   wrapper/  the region wrapper's units (wr_*), Verilog written by warp's flow/wrapper_units.py
#             (build_kernel.sh writes the ones a kernel needs)
is_subunit() { [[ $1 =~ ^lsq_(core|ptq|qtp|ga)_ ]]; }
is_wrapper_unit() { [[ $1 =~ ^wr_[a-z] ]]; }
libdir() {
    if is_subunit "$1"; then echo "$LIBDIR/lsq"
    elif is_wrapper_unit "$1"; then echo "$LIBDIR/wrapper"
    else echo "$LIBDIR"; fi
}

log() { echo "$(date '+%F %T') $*" | tee -a "$BUILD/build.log"; }

java_run() { # <worker dir> <logfile> <class> <args...>
    local wdir=$1 logf=$2 cls=$3; shift 3
    (cd "$wdir" && java -Xmx$JAVA_HEAP $JAVA_OPTS -cp "$CP" "ch.agsl.dynarapid.entry.$cls" "$@" -part "$PART") >> "$logf" 2>&1
}

wait_for_memory() {
    while true; do
        local free_gb=$(( $(awk '/MemAvailable/ {print $2}' /proc/meminfo) / 1024 / 1024 ))
        [ "$free_gb" -ge "$MIN_FREE_MEM_GB" ] && return
        sleep 60
    done
}

# Picks the next component of a pass that is neither done nor claimed; prints nothing when the pass is exhausted
claim_next() { # <pass>
    local pass=$1
    (
        flock 9
        while read -r name; do
            [ -z "$name" ] && continue
            [ -e "$BUILD/state/$pass/$name.done" ] && continue
            [ -e "$BUILD/state/$pass/$name.claimed" ] && continue
            [ -e "$BUILD/state/$pass/$name.failed" ] && continue
            touch "$BUILD/state/$pass/$name.claimed"
            echo "$name"
            break
        done < "$BUILD/variants.txt"
    ) 9> "$BUILD/state/queue.lock"
}

cleanup_component() { # <name> <worker dir>
    local name=$1 wdir=$2
    rm -rf "$ROOT/exposedDCPs/$PART/$name" "$ROOT/library/pre-exposedDCPs/$PART/$name"
    rm -f "$(libdir "$name")/$name"/*.report
    # Vivado scratch in the worker directory (.Xil, hd_visual, journals)
    find "$wdir" -mindepth 1 -delete 2>/dev/null
}

build_component() { # <worker id> <pass> <name>
    local wid=$1 pass=$2 name=$3
    local wdir=$BUILD/work/w$wid logf=$BUILD/logs/$pass/$name.log
    mkdir -p "$wdir" "$BUILD/logs/$pass"
    : > "$logf"
    local t0=$(date +%s)

    local lib=$(libdir "$name")
    if is_subunit "$name" && [ ! -e "$ROOT/library/vhdlFiles/lsq/$name.vhd" ]; then
        if ! python3 "$ROOT/scripts/lsq_subunits.py" emit "$name" "$ROOT/library/vhdlFiles/lsq" >> "$logf" 2>&1; then
            log "w$wid $pass $name FAILED writing its VHDL (see $logf)"; return 1
        fi
    fi
    if is_wrapper_unit "$name"; then
        if [ ! -e "$ROOT/library/vhdlFiles/wrapper/$name.v" ]; then
            log "w$wid $pass $name FAILED: no library/vhdlFiles/wrapper/$name.v (warp flow/wrapper_units.py emit)"; return 1
        fi
        # Built before from other RTL (the library keeps the source of a built unit): synthesize
        # again, and drop every file made from the old netlist (its utilization, report, Tcl and
        # RapidWright metadata are otherwise reused) and its old shapes
        if ! cmp -s "$ROOT/library/vhdlFiles/wrapper/$name.v" "$lib/$name.v"; then
            rm -f "$ROOT/library/vhdlSynthDCPs/$PART/$name".{util,report,report.stderr,tcl} \
                "$ROOT/library/vhdlSynthDCPs/$PART/${name}"_synth* "$lib/$name".{data,bin.data,v}
            rm -rf "$lib/$name"
        fi
    fi
    if [ ! -e "$ROOT/library/vhdlSynthDCPs/$PART/${name}_synth.dcp" ] && [ ! -e "$ROOT/library/genericSynthDCPs/$PART/${name}_synth.dcp" ]; then
        java_run "$wdir" "$logf" GenerateSynthesis -m "$name" -vhdl
        if [ ! -e "$ROOT/library/vhdlSynthDCPs/$PART/${name}_synth.dcp" ]; then
            log "w$wid $pass $name FAILED synthesis (see $logf)"; return 1
        fi
    fi

    local num_args=()
    [ "$pass" = pass1 ] && num_args=(-num "$PASS1_SHAPES")
    [ -n "$PBLOCK_UTIL" ] && num_args+=(-util "$PBLOCK_UTIL")
    java_run "$wdir" "$logf" GeneratePblocks -m "$name" -r "${num_args[@]}"

    local shapes=$(ls "$lib/$name"/*_placedRouted.dcp 2>/dev/null | wc -l)
    if [ "$shapes" -eq 0 ]; then
        cleanup_component "$name" "$wdir"
        log "w$wid $pass $name FAILED: no placed and routed shapes (see $logf)"; return 1
    fi

    java_run "$wdir" "$logf" GenerateDatabase -m "$name"
    if ! grep -q "^Pblock Name" "$lib/$name.data" 2>/dev/null; then
        cleanup_component "$name" "$wdir"
        log "w$wid $pass $name FAILED database (see $logf)"; return 1
    fi

    # a wrapper unit's source, for the check that it is still current (warp flow/build_kernel.sh)
    is_wrapper_unit "$name" && cp "$ROOT/library/vhdlFiles/wrapper/$name.v" "$lib/$name.v"
    cleanup_component "$name" "$wdir"
    gzip -f "$logf"
    log "w$wid $pass $name done: $shapes shapes in $(( ($(date +%s) - t0) / 60 )) min, library $(du -sh "$LIBDIR" | cut -f1), disk free $(df -h --output=avail "$ROOT" | tail -1 | tr -d ' ')"
}

worker() { # <worker id>
    local wid=$1
    for pass in $PASSES; do
        mkdir -p "$BUILD/state/$pass"
        while true; do
            [ -e "$BUILD/STOP" ] && { log "w$wid stopping (STOP file present)"; return; }
            wait_for_memory
            local name=$(claim_next "$pass")
            [ -z "$name" ] && break
            log "w$wid $pass $name started"
            if build_component "$wid" "$pass" "$name"; then
                touch "$BUILD/state/$pass/$name.done"
            else
                touch "$BUILD/state/$pass/$name.failed"
            fi
            rm -f "$BUILD/state/$pass/$name.claimed"
        done
        # pass2 starts only once every worker has finished pass1, so the early library is complete first
        while ls "$BUILD/state/$pass/"*.claimed >/dev/null 2>&1; do sleep 60; done
    done
    log "w$wid finished"
}

# Claims left over from an interrupted run are redone
rm -f "$BUILD"/state/pass*/*.claimed
rm -f "$BUILD/STOP"
log "build started: part=$PART workers=$WORKERS passes=\"$PASSES\" pass1_shapes=$PASS1_SHAPES variants=$(grep -c . "$BUILD/variants.txt")"
for w in $(seq 1 "$WORKERS"); do
    worker "$w" &
    sleep 5
done
wait
log "build finished"
