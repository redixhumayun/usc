```{=latex}
\setlist[enumerate]{leftmargin=*,itemsep=2pt,topsep=2pt,parsep=0pt,partopsep=0pt}
```

## VLIW: Software Pipelining with Rotating Registers

- **Latency rule**: latency $L$ = number of **empty clocks** between producer and consumer $\Rightarrow$ consumer issues at $\ge$ producer $+\,L+1$.
- **Missing row in latency table** (e.g. FP $\to$ store): use the row whose consumer needs the value at the **same pipeline stage**. Store data forwarded to EX $\Rightarrow$ FP$\to$ST = FP$\to$FP, LD$\to$ST = LD$\to$FP.
- **Rotating registers**: kernel uses names `RRi`; hardware maps
  $$\text{physical} = (RRB + i) \bmod 16$$
  $RRB \mathrel{+}= 1$ every pass of the kernel.
  - The instruction text is the **same every pass**, but each pass's write lands in a **fresh** physical register (no WAR/WAW).
  - Base counts **up** $\Rightarrow$ the name of a fixed physical register counts **down**: written as `RRk`, it is `RR(k-1)` next pass, `RR(k-g)` after $g$ passes.
  - Gaps are in **passes** (kernel iterations), not clocks. 1-clock kernel: passes = clocks.

**Recipe**

1. **One iteration alone**: offset of each op from its load (latency rule).
2. **Iteration table**: iteration $n$ loads at clock $n$. Kernel = first clock where every op is active; op with offset $d$ in that clock belongs to iteration (clock $-\,d$).
3. **Value lifetimes**: for each value, its writer, its readers, and the gap $g$ (passes) to each reader.
4. **Work backwards from the last consumer.** Give the last reader the smallest free name $r$ $\Rightarrow$ writer writes `RR(r+g)`. Other readers use writer name $-$ their gap.
5. A value **blocks names** $[r,\,r+g]$ for its lifetime $\Rightarrow$ the next value's range starts above it. Never read and write the same name for one value.
6. **Displacement** of a memory op $k$ passes behind the load $= k \times$ bytes/iter. Sign points back to where the pointer was: `SUBI` loop $\Rightarrow +$, `ADDI` loop $\Rightarrow -$.
7. **Check**: total names $\le 16$; ops fit the slots.

**Initiation interval (II) and gaps**

- **II** = clocks between consecutive iteration starts = clocks per kernel pass:
  $$\text{II} \ge \max_{\text{slot type}} \left\lceil \frac{\text{ops of that type per iteration}}{\text{slots of that type per clock}} \right\rceil$$
  **Round up** (ceiling): a kernel is a whole number of clocks. E.g. 3 mem ops / 2 mem slots = 1.5 $\Rightarrow$ **II = 2** (Midterm2-Sol Q2). Lower bound only: a larger II may be needed if ops collide.
  Iteration $n$ starts at clock $1 + (n-1)\cdot\text{II}$. Kernel = any II consecutive steady-state clocks containing one of each op.
  - HW2 (b), 1 LD/ST + 1 FP + 1 INT/BR: LD/ST $2/1$, INT/BR $2/1$ $\Rightarrow$ **II = 2** (slot conflict: O1 and O3 can't share the one mem slot).
  - HW2 (c), 2 LD/ST, 2 FP, 1 INT, 1 BR: all bounds 1 $\Rightarrow$ **II = 1**.
- **Gap** (for rotating-register names) = **difference of iteration numbers** of writer and reader **in the kernel row(s)**, NOT clocks and NOT the count of empty columns between them. One gap = one pass, so name drops by 1 per pass.
  - (b) kernel clocks 5--6: O1 it3, O2 it2, O3 it1 $\Rightarrow$ gaps **1, 1** $\Rightarrow$ ST reads `RR0`, ADD writes `RR1`, ADD reads `RR2`, LD writes `RR3`.
  - (c) kernel clock 6: O1 it6, O2 it4, O3 it1 $\Rightarrow$ gaps **2, 3** $\Rightarrow$ ST `RR0`, ADD writes `RR3`, reads `RR4`, LD writes `RR6`.
  - Same per-iteration clock distances (2, 3) in both; only II changes the gaps.
- **Delayed branch** (delay $d$): `BNE` must be $\ge d$ rows before the kernel's end $\Rightarrow$ kernel $\ge$ `BNE` row $+\,d$ rows (key fills with `NOOP`s). **Displacement** = program's own offset $-$ (pointer step) $\times$ (number of `ADDI`s executed **between that iteration's load and its store**). Count `ADDI`s, not passes (same-word reads see the old pointer). HW2 (b): `ADDI` row 1 with `L.D`, `S.D` row 2, 2 passes later $\Rightarrow$ 3 `ADDI`s $\Rightarrow$ `-24(R1)`. (c): all in one word, 5 passes $\Rightarrow$ 5 $\Rightarrow$ `-40(R1)`. MTSS24 Q2 (program `S.D F2,-16(R2)`): `L.D` row 3 after `ADDI` row 2, `S.D` row 1 two passes later $\Rightarrow$ 1 `ADDI` between $\Rightarrow -16-8 =$ **-24**. Check by plugging in `R2` = 1000.

**Worked example (slide 176)**

```{=latex}
\texttt{L.D F0,0(R1)}\quad O1\\
\texttt{ADD.D F4,F0,F2}\quad O2\\
\texttt{MUL.D F6,F0,F4}\quad O3\quad\textit{// F0 has 2 readers}\\
\texttt{S.D 0(R1),F6}\quad O4\quad\textit{// R1 -= 8 per iteration}
```

- Latencies: LD$\to$FP **1**, FP$\to$FP **2**, FP$\to$ST **2**. Slots: 2 Mem, 2 FP, 1 Int/BR $\Rightarrow$ 1 iteration/clock.
- **Offsets**: O1 $+0$, O2 $+2$, O3 $+5$, O4 $+8$.

```{=latex}
{\fontsize{8.5}{10}\selectfont
\setlength{\tabcolsep}{3pt}
\begin{tabular}{|c|c|c|c|c|c|c|c|c|c|}
\hline
Clk & I1 & I2 & I3 & I4 & I5 & I6 & I7 & I8 & I9\\ \hline
1 & O1 &&&&&&&&\\
2 & & O1 &&&&&&&\\
3 & O2 & & O1 &&&&&&\\
4 & & O2 & & O1 &&&&&\\
5 & & & O2 & & O1 &&&&\\
6 & O3 & & & O2 & & O1 &&&\\
7 & & O3 & & & O2 & & O1 &&\\
8 & & & O3 & & & O2 & & O1 &\\ \hline
\textbf{9} & \textbf{O4} & & & \textbf{O3} & & & \textbf{O2} & & \textbf{O1}\\ \hline
10 & & O4 & & & O3 & & & O2 & \\
11 & & & O4 & & & O3 & & & O2\\ \hline
\end{tabular}}
```

- **Kernel = clock 9**: O4 (I1), O3 (I4), O2 (I7), O1 (I9).
- **Why renaming**: I4's `MUL.D` reads F0 at clock 9, but I4's load landed at clock 6 and loads from I5, I6, I7 overwrote it (I7's lands at 9) $\Rightarrow$ **WAR on F0**; 4 values of F0 live at once.

**Assign names, last consumer first:**

```{=latex}
{\fontsize{8.5}{10}\selectfont
\setlength{\tabcolsep}{3pt}
\begin{tabular}{|l|l|c|l|c|}
\hline
Value & Writer $\to$ readers & gap & Names & Range\\ \hline
F6 & MUL $\to$ ST & 3 & ST reads \texttt{RR0}, MUL writes \texttt{RR3} & 0--3\\ \hline
F4 & ADD $\to$ MUL & 3 & MUL reads \texttt{RR4}, ADD writes \texttt{RR7} & 4--7\\ \hline
F0 & LD $\to$ ADD & 2 & ADD reads \texttt{RR11} & \\
   & LD $\to$ MUL & 5 & MUL reads \texttt{RR8}, LD writes \texttt{RR13} & 8--13\\ \hline
\end{tabular}}
```

- Store is 8 passes behind its load, $8 \times 8$, `SUBI` loop $\Rightarrow$ displacement **+64**.
- 14 names $\le 16$; 2 Mem + 2 FP fit in one word.

```{=latex}
\textbf{Kernel:}\\
\texttt{L.D RR13,0(R1) | S.D 64(R1),RR0 |}\\
\texttt{ADD.D RR7,RR11,F2 | MUL.D RR3,RR8,RR4}
```

- **Simpler check (slide 179, no MUL)**: offsets $+0,+2,+5$; ST reads `RR0`, ADD writes `RR3` (gap 3), ADD reads `RR4`, LD writes `RR6` (gap 2), store $+40$ $\Rightarrow$ `L.D RR6,0(R1) | S.D 40(R1),RR0 | ADD.D RR3,RR4,F2`.
- **Pitfalls**: picking the load's name first; reading the same name the producer wrote (must differ by the gap); a name inside another value's blocked range; counting gaps in clocks when the kernel is longer than 1 clock.

## Vectors

- **Execution time** of one vector op through a pipelined unit with $S$ stages, vector length $VL$:
  $$T = \underbrace{(S-1)}_{\text{startup}} + VL \;=\; S + (VL-1)$$
  The $-1$ goes in **one** place only. E.g. 10-stage add, $VL=64$: $9+64 = 73$.
- **Strides** (row-major $N\times N$ matrix): row $=1$, column $=N$, forward diagonal $=N+1$, backward diagonal $=N-1$. Element $i$ is at address base $+\;s\cdot i$.

**Memory banks and stride conflicts**

- $B$ interleaved banks: **bank = address mod $B$**. A bank is **busy for the full access time $t$** once it starts; one element is requested per clock.
- $k$ = number of requests before the stream returns to the **same bank**:
  $$k = \frac{B}{\gcd(s,\,B)}$$
  The stream only touches banks that are multiples of $\gcd(s,B)$; there are $B/\gcd$ of them and it cycles through all before repeating.
- **No conflict** $\iff k \ge t$. Equality is fine: the bank frees exactly when the stream returns.
- Depends only on $s \bmod B$. If $B$ is **prime**, $\gcd(s,B)=1$ for every $s \not\equiv 0 \pmod B$ $\Rightarrow k=B$ $\Rightarrow$ only $s \equiv 0$ conflicts (given $B \ge t$).
- On a conflict the request waits until the bank frees: requested at clock 2, bank busy clocks 1--4 $\Rightarrow$ starts at 5 (stall 3, not 4).

```{=latex}
\textbf{Example} ($B=8$, $t=4$):\\[1pt]
{\fontsize{8.5}{10}\selectfont
\setlength{\tabcolsep}{4pt}
\begin{tabular}{|c|l|c|c|c|}
\hline
$s$ & banks visited & $\gcd(s,8)$ & $k$ & conflict?\\ \hline
1 & 0,1,2,\dots,7 & 1 & 8 & no\\
4 & 0,4,0,4 & 4 & 2 & yes\\
6 & 0,6,4,2,0 & 2 & 4 & no ($k=t$)\\
8 & 0,0,0 & 8 & 1 & yes\\ \hline
\end{tabular}}
```

## Virtual Memory: Cache Indexing (slides 312, 320--323)

- **Homonym**: same VA $\to$ different PAs (different processes) $\Rightarrow$ virtually tagged cache gives a **false hit**. Fix: PID in tag, flush on context switch, or physical tag.
- **Synonym (alias)**: different VAs $\to$ same PA $\Rightarrow$ **two copies** in cache; write via one leaves the other **stale**. PID does **not** help.
- Page-offset bits are **identical in VA and PA** (translation only changes the page number).

```{=latex}
{\fontsize{8.5}{10}\selectfont
\setlength{\tabcolsep}{3pt}
\begin{tabular}{|l|l|l|p{1.35in}|}
\hline
Design & Index & Tag & Hit / problems\tabularnewline \hline
VIVT & VA & VA & \raggedright no TLB on hit; homonyms + synonyms\tabularnewline
VIPT, idx in offset & VA=PA & PPN & \raggedright TLB in parallel; safe\tabularnewline
VIPT, idx beyond & VA & PPN & \raggedright TLB in parallel; synonyms\tabularnewline
PIPT (e.g. L2) & PA & PA & \raggedright TLB first (serial); safe\tabularnewline \hline
\end{tabular}}
```

- **VIVT**: TLB used only on an L1 **miss** (L2/memory are physical).
- **VIPT**: read the set with VA index **in parallel** with the TLB; compare against PPN from TLB.
- **No-synonym constraint** (index + block offset within page offset):
  $$\text{L1 size} \le \text{page size} \times \text{associativity}$$
  E.g. 4 KB page, 64 B line, direct-mapped $\Rightarrow$ 6 offset + 6 index = 12 bits $\Rightarrow$ max 4 KB. 32 KB L1 $\Rightarrow$ 32/4 = **8 ways**. (Line size doesn't change the answer.) Why L1s stay small and get more associative.
- **Index beyond offset** by $e$ bits $\Rightarrow$ one physical block can land in $2^e$ sets. E.g. 32 KB direct-mapped, 4 KB pages: index 14:6, bits 14:12 from VPN $\Rightarrow$ 8 sets.
- **Tag = full PPN** (e.g. PA 27:12), not just bits above the index: index bits 14:12 came from the VA and say nothing about PA 14:12. Full PPN $\Rightarrow$ every hit is correct, but a synonym **in a different set** is never seen (tag check only looks in the indexed set).

**Aliasing fixes (slide 323)**

1. **Search all $2^e$ candidate sets on a miss**; if found, **move** the block (short miss), else long miss to L2. Keeps $\le 1$ copy. Other sets stay in normal use: candidates share offset bits 11:6, so a PPN match $\Rightarrow$ same physical block (no false positive).
2. **L2 tracks it**: L2 is physical + inclusive; each L2 entry points to the L1 copy.
3. **Page coloring** (software): OS makes all aliases share the extra index bits (e.g. VA/PA bits 14:12) $\Rightarrow$ same set.

## Virtual Memory: Page Tables and TLB (slides 313--320)

- VA = **VPN | page offset**. Page table maps **VPN $\to$ PPN** (one PTE per **virtual page**, not per byte); offset passes through unchanged.
- **The VPN is never stored in a forward page table** (any number of levels): each slice of the VPN is the **index** into that level's table. Upper-level entry = pointer to next table + valid; last-level entry = **PFN + state bits**. Only **inverted tables** (PID, VPN) and **TLBs** (VPN = tag) store it, because they are searched, not indexed.
- **PTE size** = PFN bits + state bits, **rounded up to the alignment unit** (word/byte). MTSS24 Q4: 5 PFN + 5 state = 10 bits $\Rightarrow$ one 16-bit word = 2 B; $2^{21}$ PTEs $\times$ 2 B = **4 MB**. Watch **word-addressable** memory: offset bits = log$_2$(page size in **words**), e.g. 4 KB / 2 B = $2^{11}$ $\Rightarrow$ 11 offset bits.
- **Flat table size** $= 2^{\#\text{VPN bits}} \times$ PTE size. E.g. 32-bit VA, 4 KB pages $\Rightarrow$ 12 offset, **20** VPN bits; 4 B PTE $\Rightarrow 2^{20}\times4 = 4$ MB **per process**, mostly invalid (most VA space unused).
- **Hierarchical**: split VPN into levels, e.g. 10 | 10 | 12. Each table $= 2^{10}\times 4$ B = 4 KB = one page. Lower-level tables allocated **only for regions in use**.
  - Coverage per entry: last level $\to$ 1 page (4 KB); one level up $\to 2^{10}\times4$ KB = 4 MB; next $\to$ 4 GB.
  - Small process in one 4 MB region: 1 L1 + 1 L2 table = **8 KB** (vs 4 MB flat). Slide 317: min 8192 B/process; 100 processes $<$ 1 MB.
  - Supports **superpages** (stop the walk at a higher level).
  - **Cost**: $n$-level walk = $n$ memory accesses + 1 for the data. 3 levels, no TLB $\Rightarrow$ **4 accesses** per load/store.
- **TLB**: cache of PTEs, looked up with **VPN (+PID** for homonyms), returns PPN + permissions (V, R, M, RWX). DM/SA/FA. Usually separate i-TLB and d-TLB.
  - Hit $\Rightarrow$ 1 memory access total. Miss $\Rightarrow$ **table walk** by hardware MMU FSM or software trap handler, then fill.
  - **Coverage (reach)** = entries $\times$ page size. 64 entries $\times$ 4 KB = **256 KB** vs 64-line $\times$ 64 B cache = 4 KB $\Rightarrow$ small TLB still hits most of the time. Superpages increase reach.
- **Inverted page table**: **one entry per physical frame**, storing (PID, VPN); one table **shared by all processes**; size scales with physical memory.
  - Lookup: entry index = frame number, so **search** for matching (PID, VPN); use a **hash** to a bucket.
  - Cons: slower lookups, hashing hurts cache locality, **shared memory is hard** (one (PID, VPN) per frame). Slide: no synonym problem.
- Page replacement: FIFO, LRU, LFU, approx. LRU with reference bit R (reset by OS). Write-back using modify bit M. Page fault = page not in MM.

## Prefetching (slides 238--290)

- Fetch blocks **before** demand. Misprediction never hurts **correctness** (unused data, no rollback); costs **bandwidth, cache space (pollution), energy**.
- **Four questions**: what, when, where (cache vs prefetch buffer; which level; insert at LRU?), how (SW, HW, execution-based).
- **Accuracy** = used / sent. **Timeliness**: too early $\Rightarrow$ evicted before use; too late $\Rightarrow$ latency not hidden.
- **Prefetch distance** (SW or HW):
  $$d = \left\lceil \frac{\text{memory latency}}{\text{cycles per iteration}} \right\rceil$$
  E.g. 100/10 $\Rightarrow$ 10 iterations $\Rightarrow$ `PREF -80(R1)` (8 B/iter, `SUBI` loop). Slide 253: `PREF -24(R1)` = 3 ahead.
- **Software**: non-binding `PREF` (cache only, no dest reg, no exceptions); needs non-blocking cache. Cons: issue slots, non-portable distance, branches reduce accuracy, **pointer chasing**: `p->next->next->next` needs dependent (missing) loads; arrays need only arithmetic.
- **Next-line**: prefetch $X{+}1..X{+}N$. Stride 2, $N=1$ $\Rightarrow$ **0% accuracy**. Useless for descending traversal.
- **PC-based stride**: table [PC tag | last addr | stride | confidence]; prefetch addr + stride. E.g. 1000, 1064, 1128 $\Rightarrow$ stride 64 $\Rightarrow$ 1192. Too late if triggered by next fetch $\Rightarrow$ prefetch **addr + $N\cdot$stride** (latency 200, load every 50 $\Rightarrow N=4 \Rightarrow 1128+256 = 1384$), multiple prefetches, or lookahead PC.
- **Block-address stride**: detects A, A+N, A+2N regardless of instruction; catches strides from multiple instructions, gets further ahead, more HW. **Stream buffers** (Jouppi) = $N=1$ case: FIFOs of sequential lines; on miss check **heads** of all buffers $\Rightarrow$ hit: pop to cache, top off; miss: allocate (LRU) buffer. **One buffer per concurrent stream** (A[i], B[i] alternating with 1 buffer $\Rightarrow$ re-allocate every access, 0 hits).
- **Feedback throttling**: measure accuracy, lateness, pollution. High acc + late $\Rightarrow$ increase; polluting $\Rightarrow$ decrease; low acc $\Rightarrow$ never increase.
- **Markov / address correlation**: table block $\to$ likely next blocks + confidence. Slide 270 history: after A $\Rightarrow$ B 0.6, C 0.2, A 0.2. Key on (A,B) for accuracy. + arbitrary/linked patterns; $-$ huge table, low timeliness, bandwidth, **can't fix compulsory misses** (only predicts seen addresses).
- **Content-directed (CDP)**: scan fetched block; word whose upper bits (e.g. [31:20], same 1 MB region) match block's address $\Rightarrow$ pointer $\Rightarrow$ prefetch. Block `0x80022220`: `0x80011100` yes, `0x40373551` no. + no table, **removes compulsory misses**; $-$ prefetches **all** pointers (hash chain: only `Next` used $\approx$ 1/3 useful) $\Rightarrow$ fix: prefetch only useful pointer fields.
- **AMPM**: OoO / unrolling scramble order $\Rightarrow$ stride table fails (0, 4, 2, 6). Per-zone **access map**, 2-bit state per line (Init, Access, Prefetch, Success). Order-free. **Course/key convention** (current block $t$): shifter output for **+ve** = blocks $t, t{+}1, \dots, t{+}7$; for **$-$ve** = $t, t{-}1, \dots, t{-}7$. **+ve stride $k$** detected iff $(t{+}k)$ AND $(t{+}2k$ OR $t{+}2k{+}1)$ are Accessed; **$-$ve stride $k$** iff $(t{-}k)$ AND $(t{-}2k$ OR $t{-}2k{-}1)$. Check every $k$ in parallel. E.g. HW2 P6B ($t=7$): +ve stride 1 = 8 AND (9 OR 10), stride 3 = 10 AND (13 OR 14); $-$ve stride 2 = 5 AND (3 OR 2). (Slide 287 notes: a forward match makes $t{-}k$ the prefetch candidate; keys only ask detected strides.)

## Cache Basics (slides 219--233)

- **Address split**: offset = log$_2$(block size in addressable units), index = log$_2$(\#sets), tag = rest. \#sets = size / (ways $\times$ block). Word-addressable $\Rightarrow$ count in words. "Size / ways" = bytes **per way**, not per set.
- **Mapping**: DM line = block mod \#lines; SA set = block mod \#sets; FA anywhere (fill empty lines in order, then the policy picks the victim).
- **AMAT** = hit time + miss rate $\times$ miss penalty. **CPI** = CPI$_0$ + (stall cycles / instruction count). Nested loops: instructions **add** per level (inner $N^2\times$ per-iter + outer $N\times$ per-iter), never multiply.
- **LRU**: counter = recency rank (00 = MRU, 11 = LRU). Hit: line $\to$ 00, lines that were more recent move back one. Miss: evict 11, new line 00, all others +1. FIFO = LRU when there are no hits.
- **Tree PLRU** ($n{-}1$ bits for $n$ ways, 0 = left): **hit** $\Rightarrow$ set bits on that way's path to point **away** from it (no lookup via bits); **miss** $\Rightarrow$ follow bits from root to the victim, then update. Root only knows which half is newer $\Rightarrow$ can evict a non-LRU block (slide 229: C,B,D,A $\Rightarrow$ evicts B, LRU would evict C).
- **3 C's**: **cold** = \# **distinct blocks** (not trace length); **capacity** = FA misses $-$ cold; **conflict** = (this cache's misses) $-$ FA misses. Each step adds one restriction (infinite $\to$ same-size FA adds size limit $\to$ real cache adds mapping limit).
- **Use FA-OPT as the reference**, not FA-LRU: cyclic trace of $>$ capacity blocks makes LRU/FIFO miss every access $\Rightarrow$ negative conflict counts (HWK3F23 P4: DM $-3$, LIFO $-9$, 2-way $-6$). OPT = evict block with farthest next use; OPT $\le$ any same-size cache $\Rightarrow$ conflict $\ge 0$.
- **Matrix cold misses**: \#matrices $\times N^2 \times$ elem size / block size (e.g. $2\times32^2\times8/64 = 256$). Max $N$ with one matrix per way: $N^2 \times$ elem $\le$ way size.

## Cache Hierarchy Extras (slides 234--237)

- **Inclusion**: block in $L_i$ $\Rightarrow$ in all lower levels. L1 miss fills all levels; L2 eviction **back-invalidates** L1. Distinct capacity = L2 only (32 KB + 256 KB $\Rightarrow$ **256 KB**). Why used: L2 is a complete record of L1 $\Rightarrow$ answers "is X in L1?" (aliasing fix #2, coherence snoops) without disturbing L1.
- **Exclusion**: block in exactly one level. L1 miss/L2 hit **moves** block up; L1 eviction goes to L2 (victim cache). Capacity = sum ($\Rightarrow$ **288 KB**).
- **Parameters**: bigger cache $\Rightarrow$ fewer capacity misses, slower. Bigger block $\Rightarrow$ spatial locality, but **fewer blocks** (more misses when too big) + higher miss penalty. Higher associativity $\Rightarrow$ fewer conflict misses, higher hit time. 8--16-way $\approx$ FA. 2-way size $N$ $\approx$ DM size $2N$.
- **Non-blocking (lockup-free)**: serve hits/misses while misses pending; needed for OoO + prefetching. **MSHRs** track pending misses (block addr, cache dest, dest reg, word, status); \#MSHRs limits outstanding misses.
  - **Primary** miss = first to a block $\Rightarrow$ memory request. **Secondary** = access to an already-pending block $\Rightarrow$ merged into MSHR, no new request. E.g. X.w0, X.w8, Y $\Rightarrow$ P, S, P $\Rightarrow$ **2** requests.

## Faster Hit Times (slides 300--301)

- **Princeton** = unified I+D (flexible capacity). **Harvard** = split I/D (each optimized). Pipelined CPU: **L1 Harvard** (IF and MEM access every clock $\Rightarrow$ structural hazard if unified), **L2 Princeton** (only L1 misses, little contention).
- **Pipelined stores**: tag check, then write next cycle (writes are destructive; reads can be discarded). Overlap store $i$ tag check with store $i{-}1$ write $\Rightarrow$ 1 store/clock; separate R/W ports.
- **Loads**: tags first, then only the hit way's data $\Rightarrow$ saves energy, +latency. More stages $\Rightarrow$ longer pipeline.
- Keep L1 simple (DM: less muxing, use data during tag check). Trend: L1 **smaller, more associative** to hide translation (VIPT rule).
