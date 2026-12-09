```{=latex}
\begin{center}
{\LARGE \textbf{EE 557 Project 3: Processor Simulator Design Space Exploration}}\\[8pt]
{\large University of Southern California}\\[4pt]
\textbf{Name:} Zaid Humayun \quad \textbf{Email:} zhumayun@usc.edu \quad \textbf{Student ID:} 8616060976
\end{center}
```

# MIPS Results

```{=latex}
\begingroup\small\setlength{\tabcolsep}{3pt}
```

| Design | CCe | CRf | EM5 | MC | Overall | Area (mm$^2$) | Transistors |
|---|---|---|---|---|---|---|---|
| Iteration 1 | 1966.78 | 2626.27 | 1162.38 | 2069.03 | 2071.46 | 10.98 | 92,686,596 |
| Iteration 2 | 1966.78 | 2626.27 | 1162.38 | 2581.17 | 2287.24 | 10.98 | 92,696,836 |
| Iteration 3 | 2371.71 | 3295.71 | 1235.03 | 2660.18 | 2553.20 | 17.67 | 94,000,690 |
| **Iteration 4 (best design)** | **2371.71** | **3361.62** | **1317.37** | **2660.18** | **2589.33** | **22.59** | **118,503,241** |

```{=latex}
\endgroup
```

```{=latex}
\begin{center}
\includegraphics[width=\textwidth]{mips_chart.png}
\end{center}
```

# Designs

## Iteration 1: estimator reference configuration

The starting point is the configuration the Real Estate Estimator ships with. Every parameter the estimator charges for is set explicitly on the command line, so the spreadsheet describes exactly what was simulated:

- 4-wide fetch, decode, issue and commit
- 2 integer ALUs and 1 integer multiplier/divider; 2 FP ALUs and 1 FP multiplier/divider
- 2 memory ports
- a 1024-entry bimodal predictor and a 128-entry BTB
- a 64-entry load/store queue
- a 16 kB 2-way L1I, a 32 kB 4-way L1D and a 1 MB 8-way L2

Issuing four instructions per cycle lets independent instructions overlap, so CRf reaches an IPC of 1.31.
The statistics show what holds it back. MC misses in its L1D on 63% of accesses, yet only 2% of those misses also miss in L2. Its data easily fits in the L2, so these are conflict misses, not capacity misses. Separately, the 1 MB L2 accounts for 10 of the design's 11 mm$^2$.

```{=latex}
\needspace{17\baselineskip}
```

```
build/RISCV/gem5.opt configs/example/se.py \
    --cpu-type=RiscvO3CPU --mem-size=8192MB --caches --l2cache --cacheline_size=64 \
    --l1d_size=32kB --l1d_assoc=4 --l1i_size=16kB --l1i_assoc=2 --l2_size=1024kB \
    --l2_assoc=8 -P 'system.cpu[:].fetchWidth=4' -P 'system.cpu[:].decodeWidth=4' \
    -P 'system.cpu[:].issueWidth=4' -P 'system.cpu[:].commitWidth=4' \
    -P 'system.cpu[:].branchPred.localPredictorSize=2048' \
    -P 'system.cpu[:].branchPred.BTBEntries=128' \
    -P 'system.cpu[:].branchPred.BTBTagSize=10' -P 'system.cpu[:].LQEntries=32' \
    -P 'system.cpu[:].SQEntries=32' -P 'system.cpu[:].fuPool.FUList[0].count=2' \
    -P 'system.cpu[:].fuPool.FUList[1].count=1' \
    -P 'system.cpu[:].fuPool.FUList[2].count=2' \
    -P 'system.cpu[:].fuPool.FUList[3].count=1' \
    -P 'system.cpu[:].fuPool.FUList[8].count=2' -c <benchmark>
```

## Iteration 2: 8-way L1D

The only change is raising L1D associativity from 4 to 8.
MC walks several arrays whose addresses map to the same L1D sets. With 4 ways those lines keep evicting each other, and with 8 they all stay resident.
MC's L1D miss rate falls from 63% to 16%, so MC goes from 2069 to 2581 MIPS and overall MIPS rises 10.4%, from 2071 to 2287.
The other three benchmarks don't change: their L1D misses are not conflict misses, so extra ways don't remove them.
Higher associativity costs almost nothing. Only the tag array grows (each line gains one LRU bit and one tag bit), adding 10,240 transistors, and the area stays at 10.98 mm$^2$.

```{=latex}
\needspace{17\baselineskip}
```

```
build/RISCV/gem5.opt configs/example/se.py \
    --cpu-type=RiscvO3CPU --mem-size=8192MB --caches --l2cache --cacheline_size=64 \
    --l1d_size=32kB --l1d_assoc=8 --l1i_size=16kB --l1i_assoc=2 --l2_size=1024kB \
    --l2_assoc=8 -P 'system.cpu[:].fetchWidth=4' -P 'system.cpu[:].decodeWidth=4' \
    -P 'system.cpu[:].issueWidth=4' -P 'system.cpu[:].commitWidth=4' \
    -P 'system.cpu[:].branchPred.localPredictorSize=2048' \
    -P 'system.cpu[:].branchPred.BTBEntries=128' \
    -P 'system.cpu[:].branchPred.BTBTagSize=10' -P 'system.cpu[:].LQEntries=32' \
    -P 'system.cpu[:].SQEntries=32' -P 'system.cpu[:].fuPool.FUList[0].count=2' \
    -P 'system.cpu[:].fuPool.FUList[1].count=1' \
    -P 'system.cpu[:].fuPool.FUList[2].count=2' \
    -P 'system.cpu[:].fuPool.FUList[3].count=1' \
    -P 'system.cpu[:].fuPool.FUList[8].count=2' -c <benchmark>
```

## Iteration 3: wider machine, smaller L2

This design changes several parameters at once:

- fetch 12, decode 8, issue 8, commit 4
- 8 integer ALUs
- 4 memory ports
- a 64-entry load queue and a 64-entry store queue
- 64 kB 8-way L1I and L1D
- L2 reduced to 512 kB
- a 4096-entry BTB with 16 tag bits

After Iteration 2, all four benchmarks still ran at an IPC between 0.58 and 1.31 on a 4-wide machine.
Fetching up to 12 and issuing up to 8 instructions per cycle keeps more independent instructions in flight. CCe's IPC rises from 0.99 to 1.18 and CRf's from 1.31 to 1.65. The extra integer ALUs serve that wider issue; CCe benefits most from them.
Decode is 8 rather than 12 because gem5's rename stage is fixed at 8 instructions per cycle. Decoding 12 per cycle only queues instructions in front of rename, and it measured slower than decoding 8.
On the memory side, a 512 kB L2 performed the same as 1 MB, because the remaining L2 misses are compulsory (cold) misses that no L2 size removes. Halving the L2 freed about 5 mm$^2$. Each memory port adds a read and a write port to every L1D and L2 cell, so the freed area is what makes 4 ports affordable.
Four ports gave a small further gain over two, about 0.1% overall.
Overall MIPS rises 11.6%, from 2287 to 2553.

```{=latex}
\needspace{17\baselineskip}
```

```
build/RISCV/gem5.opt configs/example/se.py \
    --cpu-type=RiscvO3CPU --mem-size=8192MB --caches --l2cache --cacheline_size=64 \
    --l1d_size=64kB --l1d_assoc=8 --l1i_size=64kB --l1i_assoc=8 --l2_size=512kB \
    --l2_assoc=8 -P 'system.cpu[:].fetchWidth=12' -P 'system.cpu[:].decodeWidth=8' \
    -P 'system.cpu[:].issueWidth=8' -P 'system.cpu[:].commitWidth=4' \
    -P 'system.cpu[:].branchPred.localPredictorSize=2048' \
    -P 'system.cpu[:].branchPred.BTBEntries=4096' \
    -P 'system.cpu[:].branchPred.BTBTagSize=16' -P 'system.cpu[:].LQEntries=64' \
    -P 'system.cpu[:].SQEntries=64' -P 'system.cpu[:].fuPool.FUList[0].count=8' \
    -P 'system.cpu[:].fuPool.FUList[1].count=1' \
    -P 'system.cpu[:].fuPool.FUList[2].count=2' \
    -P 'system.cpu[:].fuPool.FUList[3].count=1' \
    -P 'system.cpu[:].fuPool.FUList[8].count=4' -c <benchmark>
```

## Iteration 4 (best design): fine-tuning one parameter at a time

Starting from Iteration 3, I changed one parameter at a time, kept any change that improved overall MIPS, and repeated until no single change gained more than 0.05 MIPS. The changes that survived:

- **A second integer multiplier/divider**, the largest gain. EM5's loop is made of chains of five dependent instructions that include multiplies. The wide machine can work on separate chains at once, but with one multiplier their multiplies queue behind each other. EM5 goes from 1235 to 1317 MIPS. On the 4-wide Iteration 1 machine, a second multiplier made no difference.
- **A local predictor table doubled to 4096 entries.** CRf's recursion produces many distinct branch patterns. Its branch mispredictions drop from 1199 to 1003, and CRf goes from 3296 to 3362 MIPS.
- **Smaller adjustments:** a 96-entry store queue, issue width 10, commit width 5 and a 16384-entry BTB, each adding under 2 MIPS.

The larger BTB accounts for most of the growth in area, to 22.59 mm$^2$, which is still half the budget.
Overall MIPS reaches 2589.33.

```{=latex}
\needspace{17\baselineskip}
```

```
build/RISCV/gem5.opt configs/example/se.py \
    --cpu-type=RiscvO3CPU --mem-size=8192MB --caches --l2cache --cacheline_size=64 \
    --l1d_size=64kB --l1d_assoc=8 --l1i_size=64kB --l1i_assoc=8 --l2_size=512kB \
    --l2_assoc=8 -P 'system.cpu[:].fetchWidth=12' -P 'system.cpu[:].decodeWidth=8' \
    -P 'system.cpu[:].issueWidth=10' -P 'system.cpu[:].commitWidth=5' \
    -P 'system.cpu[:].branchPred.localPredictorSize=4096' \
    -P 'system.cpu[:].branchPred.BTBEntries=16384' \
    -P 'system.cpu[:].branchPred.BTBTagSize=16' -P 'system.cpu[:].LQEntries=64' \
    -P 'system.cpu[:].SQEntries=96' -P 'system.cpu[:].fuPool.FUList[0].count=8' \
    -P 'system.cpu[:].fuPool.FUList[1].count=2' \
    -P 'system.cpu[:].fuPool.FUList[2].count=2' \
    -P 'system.cpu[:].fuPool.FUList[3].count=1' \
    -P 'system.cpu[:].fuPool.FUList[8].count=4' -c <benchmark>
```
