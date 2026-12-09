# Project 3 sweep log

Running record of the design-space sweep: what was tried, what was thrown out and why, and what was learned.
The newest phase is at the bottom.

## Setup

- **Simulator:** gem5 v22.1.0.0, `build/RISCV/gem5.opt` (built 2026-11-30, 5h21m), `configs/example/se.py`, `--cpu-type=RiscvO3CPU`.
  Fixed in every run: `--mem-size=8192MB --caches --l2cache --cacheline_size=64`.
- **Knobs:** only parameters the estimator charges for. Every one is set explicitly in every run, so the estimator always describes what was simulated.
  Rename/dispatch/writeback width, ROB/IQ size, physical register count, the predictor's global/choice tables, and the clock stay at gem5 defaults.
- **Budget check:** `estimator.py` reproduces `estimator_v3_F26.xlsx` exactly (default config: 92,686,595.73 transistors, 42,885,132,176 λ²).
  Every candidate is checked before it runs; over-budget designs are logged and never simulated.
  Area = λ² × 2.56e-10 mm² (λ = 16 nm). The sheet's `Results!C31` multiplies by 0.000256, which assumes M λ², but C30 is raw λ², so that cell needs fixing.
- **Metric:** overall MIPS = Σ simInsts / Σ seconds over the 4 benchmarks.
  stats.txt prints `simSeconds` with only 6 decimal places (e.g. 0.000062 s), which can be off by up to ~1% per benchmark.
  So the sweep **ranks designs on simTicks** (exact, in ps). The "printed" MIPS (from `simSeconds`, which is what a grader computing from stats.txt would get) is also recorded.
- **Tooling:** `sweep/lib.py` (generate designs, budget check, launch, analyse), `sweep/vm_sweep.py` (runs on the VM, 8 gem5 jobs in parallel).
  All results: `sweep/results.jsonl`. Raw outputs on the VM: `~/gem5/m5out/p3/sweep/<design-id>/<bench>/{stats.txt.gz,config.ini.gz}`.
- **Design-id format:** `w{fetch}-{decode}-{issue}-{commit}_bp{localPredictorSize}_btb{entries}t{tagbits}_lsq{LQ}-{SQ}_fu{ialu}-{imul}-{fpalu}-{fpmul}_mp{memports}_i{L1I kB}k{assoc}_d{L1D kB}k{assoc}_l2{L2 kB}k{assoc}`

## Phase 0: checking the setup (2 designs)

| Design | Overall MIPS | CCe | CRf | EM5 | MC | Area | Transistors |
|---|---|---|---|---|---|---|---|
| PDF example command, all params written out explicitly | 1197.5 (printed 1198.55) | 1298.2 | 1510.7 | 962.8 | 1068.6 | 27.3 mm² | 149M |
| Estimator's default config | 2068.8 | 1971.9 | 2618.2 | 1162.5 | 2064.9 | 11.0 mm² | 93M |

- The explicit version of the PDF command reproduces the earlier hand-run baseline exactly (printed 1198.55), so the flag handling is right.
- `config.ini` shows every flag took effect, including `fuPool.FUList[N].count`, so the PDF's fuPool workaround isn't needed on this build.
- The PDF example config is 27.3 mm² because gem5's default is 4 memory ports, which makes the 1 MB L2 expensive.
- **Kept:** the estimator default as the centre point for Phase 1.

## Phase 1: one knob at a time (75 designs: 71 ran, 4 crashed, 0 over budget)

Centre: the estimator default config (2068.8 MIPS, 11.0 mm²). Each knob was moved on its own through its range, plus all four widths together and LQ=SQ together.
Full numbers: `python3 sweep/analyze.py sens w4-4-4-4_bp2048_btb128t10_lsq32-32_fu2-1-2-1_mp2_i16k2_d32k4_l21024k8`.

| Knob | Range tried | Best change vs centre | Verdict |
|---|---|---|---|
| **L1D assoc** | 1, 2, 4, 8, 16 | **8 ways: +10.7%** (MC 2065→2589). 1 way: −22.6% | **Big lever.** MC needs ≥8 ways; free in area |
| L1D size | 8–256 kB | 256 kB (4-way): +10.7% | Only helps through fewer conflicts; 8-way at 32 kB gets the same for free |
| **L2 size** | 128 kB–2 MB | 256 kB or less: **−29.7%** (MC collapses). 512 kB = 1 MB = 2 MB | **Must be ≥512 kB.** Anything above 512 kB is wasted area (1 MB costs 5 mm² more) |
| L2 assoc | 1–16 | 0% | No effect |
| **LSQ (LQ=SQ)** | 8–128 | 8: −36%, 16: −11%, 64: +0.2% | Must be ≥32 each; almost free |
| **Widths (all four)** | 1–12 | 12: +4.6%, 8: +3.7% | Real gain; about 0.5 mm² |
| fetch alone | 1–12 | 12: +3.7% | Most of the width gain comes from fetch |
| decode alone | 1–12 | 1: −29% | Decode > fetch **crashes gem5** (see below) |
| issue / commit alone | 1–12 | +0% / −0.4% at 8 | Above 4 does nothing on its own |
| **Integer ALUs** | 1–8 | 3+: +1.8–2.0% (CCe +12%) | Use ≥4 |
| Memory ports | 1–4 | 4: +1.2%, 1: −3.8% | Small gain, large area cost (2→4 ports: +15.8 mm² with a 1 MB L2) |
| L1I size/assoc | 2–128 kB, 1–8 ways | 64 kB 8-way: +0.2% | Tiny gain; cheap |
| Int mult, FP ALU, FP mult | 1–4 | 0% | No effect (these benchmarks are integer-only, with few multiplies) |
| Branch predictor (local table) | 256–65536 | +0.1% | No effect |
| BTB entries / tag bits | 16–65536 / 4–24 | +0.1% | No effect beyond ~512 entries |

**Thrown away: gem5 crashes (4 designs).** `decode.cc:408: Assertion 'skidBuffer[tid].size() <= skidBufferMax' failed` for every design with **decode width > fetch width** (fetch 1 or 2 with decode 4; decode 8 or 12 with fetch 4).
gem5 sizes decode's skid buffer from the fetch width, so this is a simulator limitation. **New rule from here on: decode ≤ fetch.**

**What we now know:**
- MC dominates overall MIPS: it has the most instructions and the lowest MIPS. Everything that helps MC counts double.
- Area is wasted in the default config: L2 above 512 kB buys nothing. Dropping to 512 kB frees about 5 mm², which can pay for memory ports.
- The knobs worth exploring jointly are widths, integer ALUs, memory ports, L1D size/assoc and L2 size (512 kB vs more).
  The no-effect knobs get fixed at cheap, sensible values for the rest of the sweep: local predictor 2048, BTB 4096 entries with 16 tag bits, int mult 1, FP ALU 2, FP mult 1, L2 8-way, L1I 64 kB 8-way.

## Phase 2a: widths × integer ALUs × memory ports

Memory side fixed at the best Phase 1 values: L1D 32 kB 8-way, L2 512 kB 8-way, L1I 64 kB 8-way, LQ=SQ=64.
Grid: (fetch, decode) ∈ {(4,4), (8,4), (8,8), (12,4), (12,8), (12,12)} (decode ≤ fetch) × issue {4,8,12} × commit {4,8,12} × integer ALUs {4,8} × memory ports {2,4}.

**Result (216 designs: 216 ran, 0 crashed, 0 over budget).** Best: **2551.9 MIPS**, up from 2289 (the best Phase 1 single-knob change).

| Design | Overall | CCe | CRf | EM5 | MC | Area |
|---|---|---|---|---|---|---|
| `w12-8-8-4 … fu8-1-2-1_mp4 …` (best) | 2551.9 | 2350.0 | 3297.6 | 1243.4 | 2659.1 | 16.9 mm² |
| `w12-8-8-12 … fu8-1-2-1_mp2 …` (best with 2 ports) | 2549.0 | 2344.4 | 3301.3 | 1236.7 | 2657.8 | **8.6 mm²** |
| `w4-4-12-8 … mp4 …` (worst) | 2353.8 | 2236.4 | 2646.4 | 1172.8 | 2608.3 | 15.0 mm² |

Average / best overall MIPS for each knob value across the grid:

| Knob | Values → avg (best) | Takeaway |
|---|---|---|
| fetch | 4 → 2354 (2355), 8 → 2473 (2506), **12 → 2507 (2552)** | Widest fetch wins |
| decode | 4 → 2425, **8 → 2520 (2552)**, 12 → 2507 (2511) | **decode 8 beats 12**. gem5's fixed rename width is 8, so decoding 12/cycle just backs up into rename |
| issue | 4 → 2465, 8 = 12 → 2473 (2552) | ≥8; 12 adds nothing |
| commit | 4 ≈ 8 ≈ 12 | Doesn't matter; keep 4 (cheapest) |
| integer ALUs | 4 → 2469, 8 → 2471 | +0.1%; 8 is nearly free so keep it |
| memory ports | 2 → 2471, 4 → 2470 (best 2549 vs 2552) | **4 ports buy only +0.1% for double the area.** Not worth it at this cache size |

**Where the time goes now** (best 2-port design):
- CCe, CRf, EM5: about 570 L2 misses each at **100% L2 miss rate**. These are first-touch misses (program startup code and data) that no cache configuration can remove.
- MC: 11.7k L1D misses (15%) that mostly hit L2 (10% L2 miss rate). MC's working set is 256–512 kB (Phase 1: L2 256 kB collapses it), so a larger L1D that holds it could save most of those 20-cycle L2 trips.
- So the remaining lever is L1D size. We use only 8.6 of the 45 mm², and a large L1D costs much less with fewer memory ports.

**Kept:** widths fetch 12 / decode 8 / issue 8 / commit 4, 8 integer ALUs.

## Phase 2b: memory-side grid

Widths and ALUs fixed at the Phase 2a winner (`w12-8-8-4`, 8 integer ALUs). L1I 64 kB 8-way, LQ=SQ=64.
Grid: memory ports {1,2,3,4} × L1D size {32, 64, 128, 256, 512, 1024 kB} × L1D assoc {8,16} × L2 size {128, 256, 512, 1024, 2048 kB}. Over-budget designs are rejected before running.

**Result (240 candidates: 18 over budget, 222 ran, 0 crashed).** Best: **2552.1 MIPS**, essentially the same as Phase 2a.

**Thrown away: 18 over-budget designs.** 14 with 4 memory ports and 4 with 3, all pairing a large L1D (512 kB–1 MB) with an L2 of 1–2 MB. For example, 4 ports + 1 MB L1D + 2 MB L2 exceeds 45 mm². Full list: `sweep/rejected_p2b.json`.

Best overall MIPS for each memory-port count and L1D size (best over L1D assoc and L2 size):

| Memory ports | 32 kB | 64 kB | 128 kB | 256 kB | 512 kB | 1 MB |
|---|---|---|---|---|---|---|
| 1 | 2530.5 | 2530.5 | 2530.5 | 2530.5 | 2530.5 | 2530.5 |
| 2 | 2548.9 | 2548.9 | 2548.9 | 2548.9 | 2548.9 | 2548.9 |
| 3 | 2549.5 | 2549.5 | 2549.5 | 2549.5 | 2549.5 | 2549.5 |
| 4 | 2552.0 | 2552.1 | 2552.1 | 2552.1 | 2552.0 | 2552.0 |

**What we now know:**
- **L1D size above 32 kB does nothing.** The guess from Phase 2a was wrong: MC's ~11.7k L1D "misses" include repeat requests for lines already on their way from memory. MC fetches only ~660 new lines from DRAM, so it is limited by first-touch DRAM misses, which no cache size fixes.
- **L2 can be tiny if the L1D is 16-way.** With a 16-way L1D, a 128 kB L2 performs the same as 2 MB (`mp4_d32k16_l2128k8` gives 2552.0 at **7.4 mm²**). With an 8-way L1D, L2 below 512 kB loses about 0.2%.
- Memory ports: 1 → 2530, 2 → 2549, 3 → 2550, 4 → 2552. That's diminishing returns, but still positive.
- **The design space has plateaued at about 2552 MIPS.** What's left is first-touch misses and dependency chains (EM5 is a 5-long chain of dependent instructions). All four benchmarks are well below what the hardware could do: EM5 IPC is about 0.6.

## Phase 3: automatic hill climb from the best design

Start: `w12-8-8-4_bp2048_btb4096t16_lsq64-64_fu8-1-2-1_mp4_i64k8_d64k8_l2512k8` (2552.1 MIPS, 17.7 mm²).
Each round tries every knob 1–2 steps either way (including non-power-of-2 widths and ALU counts, and LQ/SQ separately and together), keeps decode ≤ fetch, checks the budget, and moves to the best neighbour if it gains > 0.05 MIPS.
It stops when no neighbour improves. The per-round log is in `sweep/hillclimb_log.txt`.

**Result (7 rounds, 404 designs: 404 ran, 0 crashed, 0 over budget). Converged at 2586.88 MIPS.**
One false alarm along the way: my status check misread an empty log at launch as a crash. The runner was fine; the check was fixed and the climb reattached to the running round.

| Round | Move (the only knob changed) | Gain | Why it helped |
|---|---|---|---|
| 1 | int mult/div units 1 → **2** | +24.44 | EM5's dependency chains contain multiplies. At 12-wide fetch a single multiplier is the bottleneck (EM5 1243 → 1329). At 4-wide in Phase 1 it made no difference: an interaction the one-at-a-time sweep could not see |
| 2 | local predictor 2048 → **4096** | +8.16 | CRf (recursive Fibonacci) mispredicts drop 1199 → 1003 |
| 3 | SQ 64 → **96** | +1.70 | Fewer store-queue-full stalls |
| 4 | BTB 4096 → **16384** | +0.24 | Tiny; costs about 5 mm², but area isn't binding |
| 5 | commit 4 → **5** | +0.09 | |
| 6 | issue 8 → **10** | +0.17 | |
| 7 | none (best neighbour +0.00) | | **Converged.** Issue 11/12, BTB tag 8–20 and LQ 96/128 tie exactly |

## Final result

**Best design: 2586.88 MIPS overall** (2589.33 from the printed simSeconds), **22.6 mm², 118.5M transistors.**
That is 2.16× the PDF example command (1197.5) and 25.0% above the estimator's default config (2068.8). It also ranks first by the printed-simSeconds measure, so the rounding doesn't change which design wins.

`w12-8-10-5_bp4096_btb16384t16_lsq64-96_fu8-2-2-1_mp4_i64k8_d64k8_l2512k8`:
fetch 12, decode 8, issue 10, commit 5 · local predictor 4096 (estimator `bpred:bimod` = 2048) · BTB 16384 entries, 16 tag bits · LQ 64 + SQ 96 (estimator `lsq:size` = 160) ·
8 int ALUs, 2 int mult/div units, 2 FP ALUs, 1 FP mult/div unit · 4 memory ports · L1I 64 kB 8-way · L1D 64 kB 8-way · L2 512 kB 8-way.

```
build/RISCV/gem5.opt configs/example/se.py --cpu-type=RiscvO3CPU --mem-size=8192MB --caches --l2cache --cacheline_size=64 \
  --l1d_size=64kB --l1d_assoc=8 --l1i_size=64kB --l1i_assoc=8 --l2_size=512kB --l2_assoc=8 \
  -P 'system.cpu[:].fetchWidth=12' -P 'system.cpu[:].decodeWidth=8' -P 'system.cpu[:].issueWidth=10' -P 'system.cpu[:].commitWidth=5' \
  -P 'system.cpu[:].branchPred.localPredictorSize=4096' -P 'system.cpu[:].branchPred.BTBEntries=16384' -P 'system.cpu[:].branchPred.BTBTagSize=16' \
  -P 'system.cpu[:].LQEntries=64' -P 'system.cpu[:].SQEntries=96' \
  -P 'system.cpu[:].fuPool.FUList[0].count=8' -P 'system.cpu[:].fuPool.FUList[1].count=2' -P 'system.cpu[:].fuPool.FUList[2].count=2' \
  -P 'system.cpu[:].fuPool.FUList[3].count=1' -P 'system.cpu[:].fuPool.FUList[8].count=4' -c <benchmark>
```

**Proposed report designs.** Each is a real step on the path to the best design, and each has stats.txt + config.ini for all 4 benchmarks on the VM.

| Design | Overall | CCe | CRf | EM5 | MC | Area | Transistors | Change |
|---|---|---|---|---|---|---|---|---|
| (Baseline: PDF command, context only) | 1197.5 | 1298.2 | 1510.7 | 962.8 | 1068.6 | 27.3 mm² | 148.5M | issue width 1, gem5 defaults |
| Iteration 1 | 2068.8 | 1971.9 | 2618.2 | 1162.5 | 2064.9 | 11.0 mm² | 92.7M | estimator default config, set explicitly |
| Iteration 2 | 2289.3 | 1971.9 | 2618.2 | 1162.5 | 2589.0 | 11.0 mm² | 92.7M | + 8-way L1D (MC conflict misses) |
| Iteration 3 | 2552.1 | 2350.0 | 3297.6 | 1243.4 | 2659.5 | 17.7 mm² | 94.0M | wide front end, 8 ALUs, 4 ports, 512 kB L2 |
| **Best** | **2586.9** | 2350.0 | 3352.6 | 1329.0 | 2659.7 | 22.6 mm² | 118.5M | + 2nd int mult, bigger predictor, SQ 96, … |

**What limits it now:** CCe, CRf and EM5 miss in L2 on every first touch (~570 lines each, 100% L2 miss rate). MC is limited by first-touch DRAM misses (~660 lines). EM5 is a chain of dependent multiplies (IPC 0.66).
None of the allowed knobs touches DRAM latency or the dependencies themselves, which is why 913 designs top out within about 1.4% of each other above Iteration 3.

**Totals:** 917 designs simulated (913 ran, 4 gem5 crashes), 18 rejected as over budget before running.
Dashboard: https://claude.ai/artifact/EbRrL2KPBbFJjv3rmVJXD4 · data: `sweep/dash/*.csv|json` (regenerate with `python3 sweep/export.py <best-id>`).

**Still to do for submission (not started):** fill `estimator_v3_F26.xlsx` with the best design and fix `Results!C31`; copy the 4 × 4 stats.txt/config.ini out of `~/gem5/m5out/p3/sweep/<id>/<bench>/` (gzipped); write the report.

## Ceiling test (3 designs, intentionally over budget, not candidates)

Question: does the one-knob hill climb leave a large multi-knob gain on the table?
Test: everything at or beyond its useful maximum, ignoring the budget (about 725 mm², 2.4B transistors): 12-wide, 16 int ALUs, 8 of each other unit type, 8 memory ports, 1 MB 16-way L1I and L1D, 8 MB 16-way L2, 65536-entry predictor and BTB, LQ=SQ=256. Decode varied over 8, 10 and 12.

| Design | Overall | CCe | CRf | EM5 | MC | vs best |
|---|---|---|---|---|---|---|
| Best design (22.6 mm²) | 2586.9 | 2350.1 | 3352.6 | 1329.0 | 2659.7 | |
| Ceiling, decode 8 | 2587.5 | 2344.6 | 3365.7 | 1325.2 | 2660.4 | **+0.02%** |
| Ceiling, decode 10 | 2529.0 | 2335.0 | 3099.6 | 1314.9 | 2653.7 | −2.24% |
| Ceiling, decode 12 | 2543.4 | 2339.9 | 3161.2 | 1315.7 | 2656.0 | −1.68% |

**Conclusion:** even 16× the area budget buys only +0.6 MIPS. The best design is effectively at the ceiling for this core and these benchmarks, so no multi-knob combination within budget can improve it meaningfully.
It also confirms that decode > 8 hurts: gem5's rename width is fixed at 8, and CRf drops about 7% with a wider decode.
