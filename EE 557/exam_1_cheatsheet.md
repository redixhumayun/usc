## Power

- **Total power**: $P_{total} = P_{dynamic} + P_{static}$ (dynamic = switching, static = leakage).
- **Dynamic power**: $P_{dynamic} = \alpha C V^2 f$ -- $\alpha$ = activity factor, $C$ = capacitance, $V$ = supply voltage, $f$ = frequency.
- **Static (leakage) power**: $P_{static} = AVI_{sub} \approx AVe^{-KV_{th}/T}$ -- $A$ = area, $V_{th}$ = threshold voltage, $T$ = temperature. Proportional to $V$ and area, **independent of frequency** -- leaks regardless of clocking.
- **Clock-scaling trap**: pushing frequency alone forces $V$ up roughly linearly ($V\propto f$) to keep the circuit stable $\Rightarrow$ $P_{dynamic}\propto f^3$. E.g. clocking a uniprocessor 4x faster gives 4x speedup but **64x** dynamic power; replicating into 4 cores instead gives the same 4x speedup for only **4x** dynamic power. This is why parallelism beats raw clock scaling.
- **Pipelining voltage scaling**: $V \propto f/N$
  - $P_{dynamic} \propto V^2f = (f/N)^2 f = f^3/N^2$
  - $P_{static} \propto V = f/N$

## Amdahl's Law

- Enhancement $E$ speeds up a fraction $F$ of the task by factor $S$:

$$speedup(E) = \frac{1}{(1-F)+F/S}$$

- **Hard ceiling**: as $S\to\infty$, capped by the unenhanced fraction no matter how fast the enhanced part gets:

$$speedup < \frac{1}{1-F}$$

- Law of diminishing returns -- optimize the common case, push the rare case to software.

## Gustafson's Law

- Redefines speedup on a **scaled** workload (problem size grows with processor count), not the fixed problem Amdahl assumes. Recipe: scale the work, then reapply Amdahl's $T_{exe}$ form to it.
  1. Start with serial time $s$, parallel time $p$ (on 1 processor).
  2. Scale: parallel work grows by factor $P$ $\Rightarrow$ $T_{exe}(\text{without speedup}) = s+pP$ (whole scaled workload on 1 processor).
  3. On this scaled problem, parallelizable fraction and its speedup: $F=\dfrac{pP}{s+pP}$, $N=P$.
  4. Apply Amdahl -- this collapses back to the real $T_P$:

     ```{=latex}
     \begin{align*}
     T_{exe}(\text{with sp.}) &= (s+pP)\left[(1-F)+\frac{F}{N}\right]\\
     &= (s+pP)\left[\frac{s}{s+pP}+\frac{p}{s+pP}\right]\\
     &= (s+pP)\cdot\frac{s+p}{s+pP}\\
     &= s+p
     \end{align*}
     ```

  5. Speedup:

     $$S_P = \frac{T_{exe}(\text{without sp.})}{T_{exe}(\text{with sp.})} = \frac{s+pP}{s+p}$$

- Grows **linearly** with $P$ (unbounded), unlike Amdahl's fixed-problem ceiling $1/(1-F)$.

## Data Hazards

- **RAW** (read after write, true dependency): $I_2$ reads a value before $I_1$ writes it.

  ```{=latex}
  \texttt{ADD R1,R2,R3}\\
  \texttt{SUB R4,R1,R5}\quad\textit{// needs R1}
  ```

- **WAR** (write after read, anti-dependency): $I_2$ writes a register before $I_1$ reads the old value.

  ```{=latex}
  \texttt{SUB R4,R1,R5}\\
  \texttt{ADD R1,R2,R3}\quad\textit{// overwrites R1}
  ```

- **WAW** (write after write, output dependency): $I_2$ writes the same register as $I_1$; final value depends on order.

  ```{=latex}
  \texttt{ADD R1,R2,R3}\\
  \texttt{SUB R1,R4,R5}\quad\textit{// both write R1}
  ```
