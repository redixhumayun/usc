#!/usr/bin/env bash
# Usage: run_design.sh <design_name> <se.py flags...>
# Runs all 4 benchmarks in parallel; outputs to ~/gem5/m5out/p3/<design>/<bench>/
set -u
DESIGN=$1; shift
cd ~/gem5
BENCH_DIR=configs/ee557/project3
OUT=m5out/p3/$DESIGN
mkdir -p "$OUT"
printf '%q ' "$@" > "$OUT/flags.txt"; echo >> "$OUT/flags.txt"
for b in CCe CRf EM5 MC; do
  ( /usr/bin/time -v build/RISCV/gem5.opt -d "$OUT/$b" configs/example/se.py \
      --cpu-type=RiscvO3CPU "$@" -c "$BENCH_DIR/$b" > "$OUT/$b.log" 2>&1
    echo "exit=$?" >> "$OUT/$b.log" ) &
done
wait
# Summary: MIPS = simInsts / (simSeconds * 1e6)
echo "design=$DESIGN"
for b in CCe CRf EM5 MC; do
  awk -v b="$b" '/^simInsts/{i=$2} /^simSeconds/{s=$2} END{if(s>0) printf "%-4s insts=%d secs=%s MIPS=%.2f\n", b, i, s, i/(s*1e6); else print b" FAILED"}' "$OUT/$b/stats.txt" 2>/dev/null || echo "$b FAILED (no stats)"
done
cat "$OUT"/*/stats.txt 2>/dev/null | awk '/^simInsts/{i+=$2} /^simSeconds/{s+=$2} END{if(s>0) printf "OVERALL MIPS=%.2f\n", i/(s*1e6)}'
