```{=latex}
\begin{center}
{\LARGE \textbf{EE 557 Project 2: GEM5 \& Memory System Simulation}}\\[8pt]
{\large University of Southern California}\\[4pt]
\textbf{Name:} Zaid Humayun \quad \textbf{Email:} zhumayun@usc.edu \quad \textbf{Student ID:} 8616060976
\end{center}
```

# Part 1: Building and Running gem5

**Build time:** building gem5 with `scons build/X86/gem5.opt -j 8` took roughly 9 hours 35 minutes.

```{=latex}
\begin{center}
\includegraphics[width=0.95\textwidth]{part1_simple_run.png}
\end{center}
```

# Part 2: MIPS Results

| Design | Configuration | Simulated time (s) | MIPS |
|---|---|---|---|
| A | No cache (DDR3) | 7.7542 | 11.44 |
| B | One-level cache | 0.4352 | 203.79 |
| C | Two-level cache | 0.3648 | **243.07** |
| D | Three-level cache | 0.3650 | 242.96 |
| A-LP | No cache (low-power LPDDR2) | 8.3938 | 10.56 |

# Questions

## Q1: Which design resulted in the best MIPS performance? Why?

Design C (two-level cache) had the best performance at 243.07 MIPS, with Design D (three-level cache) essentially tied at 242.96 MIPS.

Matrix multiplication has both spatial and temporal locality. Spatially, each 64B cache line holds 8 doubles. Temporally, the inner statement `C[i][j] += A[i][k] * B[k][j]` reads every element of B once for every value of `i`, so all of B is reused 128 times over the run.

B is $128 \times 128 \times 8$ bytes = 128KB. That does not fit in the 64kB L1 data cache, so in Design B each pass over B keeps missing in L1 and going to DRAM. It does fit in the 256kB L2, so in Design C, after the first pass, B's reuse is served from the L2 instead of DRAM.

## Q2: Which design resulted in the worst MIPS performance? Why?

Design A-LP (no cache, LPDDR2 memory) had the worst performance at 10.56 MIPS, followed closely by Design A (no cache, DDR3 memory) at 11.44 MIPS.

With no cache, every instruction fetch and every data access has to go to main memory, which is far slower than a cache access.

A-LP is slower than A because its DRAM accesses take longer on average: 26.7ns compared to 22.3ns for A. Since every access goes to DRAM, that extra latency is paid on every one.

## Q3: Was there any redundant component in any of the designs? If yes, which one and why?

Yes: the L3 cache in Design D is redundant. Design D ran at 242.96 MIPS compared to 243.07 MIPS for Design C, so adding the L3 made performance slightly worse rather than better.

As explained in Q1, the data matMul reuses (all of matrix B, 128KB) already fits in the 256kB L2. In Design D, every L2 miss now has to look up the L3 first, so the path to memory becomes L2 $\rightarrow$ L3 $\rightarrow$ DRAM instead of L2 $\rightarrow$ DRAM.

The L3 does hit on 43% of its accesses (5,154 of 12,043), and each hit saves a trip to DRAM. An L3 is only worth adding if its hit rate is high enough that those savings outweigh the extra lookup paid on every access. Here, DRAM is not an order of magnitude slower than an L3 lookup, so the savings on the 43% of hits do not make up for the extra time the other 57% spend going through the L3 before reaching DRAM. The L2's average miss latency shows this: it rose from 109.4ns in Design C (straight to DRAM) to 119.0ns in Design D (through the L3), even though 43% of those misses hit in the L3. That latency covers the whole round trip: the L3 lookup, the DRAM access itself (47.2ns on average in Design D), and the response back through the L3 to the L2.

## Q4: Under an energy-constrained environment where only the provided benchmark will be used, is it worth it to have a high-power memory for configuration A? Why?

No. The high-power DDR3 memory buys only a small performance improvement at a very large energy cost, so the low-power LPDDR2 memory is the better choice.

On performance, Design A with DDR3 runs at 11.44 MIPS compared to 10.56 MIPS for Design A-LP with LPDDR2, so the high-power memory is only about 8% faster (11.44 / 10.56 $\approx$ 1.08).

On energy, Design A's DRAM consumes 9,270mJ compared to 717mJ for A-LP, which is about 13 times more (9,270 / 717 $\approx$ 12.9). Its average DRAM power is 1,195.5mW compared to 85.4mW for A-LP, which is about 14 times more (1,195.5 / 85.4 $\approx$ 14.0). A-LP's run time is only about 8% longer than A's (8.394s / 7.754s $\approx$ 1.08). So A draws 14$\times$ more power for only an 8% improvement in run time, which gives an energy ratio of about 13$\times$ (energy ratio = power ratio / time ratio = 14.0 / 1.08 $\approx$ 13).

Trading an 8% performance loss for roughly 13 times less memory energy is clearly worthwhile in an energy-constrained environment.
