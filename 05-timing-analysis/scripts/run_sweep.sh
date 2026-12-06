#!/bin/bash
# Frequency sweep for HW5 timing analysis.
# Usage: ./run_sweep.sh [SKEW]   (SKEW defaults to 0.0)
#
# Icarus Verilog does not evaluate the $setup/$hold timing checks in
# dff_timing's specify block ("Timing checks are not supported"), so this
# script instead detects the *functional* critical period: it compares the
# per-edge Q sequence (the last 17 "EDGE n Q=...." lines = the 7 input edges
# + 10 drain edges defined in tb_timing_analysis.v) against the golden
# PERIOD=10.0/SKEW=0.0 sequence. A mismatch means the design produced an
# incorrect bit pattern at that (PERIOD, SKEW).
set -e
cd "$(dirname "$0")"

SKEW="${1:-0.0}"
SRC="../rtl/dff_timing.v ../rtl/gates_timing.v ../rtl/clk_gen.v ../rtl/shift_register.v ../tb/tb_timing_analysis.v"
RESULTS="sweep_results_skew${SKEW}.txt"
LOGDIR="sweep_logs_skew${SKEW}"
mkdir -p "$LOGDIR"

PERIODS="10.0 5.0 3.0 2.4 2.0 1.9 1.8 1.7 1.6 1.55 1.5 1.45 1.4 1.35 1.3 1.2 1.1 1.0 0.9 0.8"

# --- golden reference sequence (PERIOD = 10.0, SKEW = 0.0, known-correct) ---
iverilog -g2012 -o /tmp/sweep_gold.out \
    -Ptb_timing_analysis.PERIOD=10.0 -Ptb_timing_analysis.SKEW=0.0 $SRC
golden=$(vvp /tmp/sweep_gold.out | grep '^EDGE' | tail -17 | sed 's/^EDGE [0-9]* //')

{
    echo "SKEW = ${SKEW} ns"
    echo "Golden (PERIOD=10.0, SKEW=0.0) Q sequence (7 input edges + 10 drain edges):"
    echo "$golden"
    echo ""
    printf "%-8s %-6s %s\n" "PERIOD" "RESULT" "DETAIL"
} > "$RESULTS"

# --- sweep ------------------------------------------------------------------
for p in $PERIODS; do
    iverilog -g2012 -o /tmp/sweep_run.out \
        -Ptb_timing_analysis.PERIOD=$p -Ptb_timing_analysis.SKEW=$SKEW $SRC
    vvp /tmp/sweep_run.out > "$LOGDIR/period_${p}.log"

    seq=$(grep '^EDGE' "$LOGDIR/period_${p}.log" | tail -17 | sed 's/^EDGE [0-9]* //')

    if [ "$seq" == "$golden" ]; then
        result="PASS"
        detail="-"
    else
        result="FAIL"
        detail=$(paste -d' ' <(echo "$golden") <(echo "$seq") \
                 | awk '{if($1!=$2){print "first diff @ rel-edge "(NR-1)": golden="$1" got="$2; exit}}')
    fi
    printf "%-8s %-6s %s\n" "$p" "$result" "$detail" >> "$RESULTS"
done

cat "$RESULTS"
