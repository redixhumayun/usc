## Power

- **Clock-scaling trap**: pushing frequency alone forces $V$ up roughly linearly ($V\propto f$) to keep the circuit stable $\Rightarrow$ $P_{dynamic}\propto f^3$. E.g. clocking a uniprocessor 4x faster gives 4x speedup but **64x** dynamic power; replicating into 4 cores instead gives the same 4x speedup for only **4x** dynamic power. This is why parallelism beats raw clock scaling.
- **Pipelining voltage scaling**: $V \propto f/N$
  - $P_{dynamic} \propto V^2f = (f/N)^2 f = f^3/N^2$
  - $P_{static} \propto V = f/N$

## Amdahl's Law

- $s$ = serial fraction, $1-s$ = parallel fraction (sped up by $n$, e.g. $n$ processors):

$$T(n) = T(1)\left[s + \frac{1-s}{n}\right]$$

$$speedup = \frac{T(1)}{T(n)} = \frac{1}{s + (1-s)/n}$$

- **Hard ceiling**: as $n\to\infty$, capped by the serial fraction no matter how fast the parallel part gets:

$$speedup < \frac{1}{s}$$

## Gustafson's Law

- **Scaled** workload: problem size grows with processor count $n$ (Amdahl assumes a fixed problem).
- $s$ = serial fraction **of the run on $n$ processors**; normalize $T(n) = s + (1-s) = 1$.
- Same scaled work on 1 processor: $T(1) = s + n(1-s)$.

$$speedup = \frac{T(1)}{T(n)} = s + n(1-s) = n - s(n-1)$$

- Grows **linearly** with $n$ (no ceiling), unlike Amdahl's $1/s$.
- This $s$ is measured on the $n$-processor run; Amdahl's $s$ is measured on the 1-processor run.

## Speculative Scheduling: Rules This Semester

- **Store $\to$ cache** (TA rule): cache = max(store exec complete + 1, **previous instr retire + 1**); store retire = cache + 1. Past keys often use same-cycle — don't copy that.
- **Stores**: no CDB; S.D-A gets no ROB entry (one ROB entry per store); completed store waits in the store queue, not at issue.
- **Speculative scheduling**: consumer exec start = producer CDB cycle (= exec complete + 1; load: cache + 1); issue = exec start $-$ 2.
- **Freed ROB entry**: use what the problem states; if silent, state an assumption (HW1 P4: same cycle; `midterm1_sol` Q5 key: next cycle).
- **Defaults if unstated**: 1 dispatch/cycle (unless superscalar) $\cdot$ 1 issue per queue per cycle (int / mem / FP) $\cdot$ 1 CDB $\cdot$ 1 retire/cycle $\cdot$ FP unit pipelined $\cdot$ int, AGU, cache = 1 cycle.

## TAGE

**Predict**

- T0 = bimodal (2-bit ctr, PC-indexed). T1–T4 = tagged tables (3-bit ctr / tag / u), longer ghist each.
- Per table: fold its ghist slice into $FH_2$, $FH_3$ (XOR chunks, missing bits = 0) $\to$ index and tag from the problem's formulas.
- Hit = stored tag matches the computed tag. Prediction = ctr MSB (1xx / 1x = taken).
- **Provider** = longest-history table that hits (T0 if none). **Alt** = next-longest hitting table (else T0).

**Update — correct prediction**

- Provider ctr: +1 if taken, −1 if not taken (saturate at 111 / 000).
- Provider u: +1 **only if** provider and alt predictions differ; otherwise unchanged.
- No allocation; other tables untouched.

**Update — misprediction**

- Provider ctr: still move toward the actual outcome (+1 taken / −1 not taken).
- Provider u: −1 **only if** provider and alt differ; otherwise unchanged.
- Allocate in a **longer** table: walk longer tables at their computed index; a table with u ≠ 0 gets u −1; the first with u = 0 gets the new entry: tag = computed tag, ctr = 100 (taken) / 011 (not taken), u = 00.

## Cache Basics (slides 219–233)

- **Address split**: offset = $\log_2$(block size in addressable units), index = $\log_2$(\#sets), tag = rest. \#sets = size / (ways $\times$ block). Word-addressable $\Rightarrow$ count in words. "Size / ways" = bytes **per way**, not per set.
- **Mapping**: DM line = block mod \#lines; SA set = block mod \#sets; FA anywhere (fill empty lines in order, then the policy picks the victim).
- **AMAT** = hit time + miss rate $\times$ miss penalty. **CPI** = $CPI_0$ + (stall cycles / instruction count). Nested loops: instructions **add** per level (inner $N^2\times$ per-iter + outer $N\times$ per-iter), never multiply.
- **LRU**: counter = recency rank (00 = MRU, 11 = LRU). Hit: line $\to$ 00, lines that were more recent move back one. Miss: evict 11, new line 00, all others +1. FIFO = LRU when there are no hits.
- **Tree PLRU** ($n{-}1$ bits for $n$ ways, 0 = left): **hit** $\Rightarrow$ set bits on that way's path to point **away** from it (no lookup via bits); **miss** $\Rightarrow$ follow bits from root to the victim, then update. Root only knows which half is newer $\Rightarrow$ can evict a non-LRU block (slide 229: C,B,D,A $\Rightarrow$ evicts B, LRU would evict C).
- **3 C's**: **cold** = \# **distinct blocks** (not trace length); **capacity** = FA misses $-$ cold; **conflict** = (this cache's misses) $-$ FA misses. Each step adds one restriction (infinite $\to$ same-size FA adds size limit $\to$ real cache adds mapping limit).
- **Use FA-OPT as the reference**, not FA-LRU: cyclic trace of $>$ capacity blocks makes LRU/FIFO miss every access $\Rightarrow$ negative conflict counts (HWK3F23 P4: DM $-3$, LIFO $-9$, 2-way $-6$). OPT = evict block with farthest next use; OPT $\le$ any same-size cache $\Rightarrow$ conflict $\ge 0$.

## Cache Hierarchy Extras (slides 234–237)

- **Inclusion**: block in $L_i$ $\Rightarrow$ in all lower levels. L1 miss fills all levels; L2 eviction **back-invalidates** L1. Distinct capacity = L2 only (32 KB + 256 KB $\Rightarrow$ **256 KB**). Why used: L2 is a complete record of L1 $\Rightarrow$ answers "is X in L1?" (coherence snoops) without disturbing L1.
- **Exclusion**: block in exactly one level. L1 miss/L2 hit **moves** block up; L1 eviction goes to L2 (victim cache). Capacity = sum ($\Rightarrow$ **288 KB**).
- **Parameters**: bigger cache $\Rightarrow$ fewer capacity misses, slower. Bigger block $\Rightarrow$ spatial locality, but **fewer blocks** (more misses when too big) + higher miss penalty. Higher associativity $\Rightarrow$ fewer conflict misses, higher hit time. 8–16-way $\approx$ FA. 2-way size $N$ $\approx$ DM size $2N$.
- **Non-blocking (lockup-free)**: serve hits/misses while misses pending; needed for OoO + prefetching. **MSHRs** track pending misses (block addr, cache dest, dest reg, word, status); \#MSHRs limits outstanding misses.
  - **Primary** miss = first to a block $\Rightarrow$ memory request. **Secondary** = access to an already-pending block $\Rightarrow$ merged into MSHR, no new request. E.g. X.w0, X.w8, Y $\Rightarrow$ P, S, P $\Rightarrow$ **2** requests.

## Virtual Memory: Page Tables and TLB (slides 313–320)

- VA = **VPN | page offset**. Page table maps **VPN $\to$ PPN** (one PTE per **virtual page**, not per byte); offset passes through unchanged.
- **The VPN is never stored in a forward page table** (any number of levels): each slice of the VPN is the **index** into that level's table. Upper-level entry = pointer to next table + valid; last-level entry = **PFN + state bits**. Only **inverted tables** (PID, VPN) and **TLBs** (VPN = tag) store it, because they are searched, not indexed.
- **PTE size** = PFN bits + state bits, **rounded up to the alignment unit** (word/byte). MTSS24 Q4: 5 PFN + 5 state = 10 bits $\Rightarrow$ one 16-bit word = 2 B; $2^{21}$ PTEs $\times$ 2 B = **4 MB**. Watch **word-addressable** memory: offset bits = $\log_2$(page size in **words**), e.g. 4 KB / 2 B = $2^{11}$ $\Rightarrow$ 11 offset bits.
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

- **Address split** (HWK3F23 P2: 41-bit VA, 32 KB pages, 3-level 10/10/6, 512 MB PA, 2048-entry 4-way TLB, 128 MB 4-way L2, 64 B blocks):

```
VIRTUAL ADDRESS (41 bits)
 40          31 30          21 20    15 14                  0
+--------------+--------------+--------+---------------------+
|  L1 idx (10) |  L2 idx (10) | L3 (6) |   page offset (15)  |   page-table walk
+--------------+--------------+--------+---------------------+
|<------------- VPN (26) ------------->|
+------------------------+-------------+---------------------+
|      TLB tag (17)      | TLB idx (9) |   page offset (15)  |   TLB lookup
+------------------------+-------------+---------------------+
 40                    24 23         15 14                  0

                 TLB / page table: VPN (26) -> PPN (14)
                                     |
                                     v
PHYSICAL ADDRESS (29 bits)
 28          15 14                  0
+--------------+---------------------+
|  PPN (14)    |   page offset (15)  |   offset copied straight from the VA
+--------------+---------------------+
+-------+--------------------------+-----------+
|tag (4)|     L2 set index (19)    |offset (6) |   L2 cache (128 MB, 4-way, 64 B)
+-------+--------------------------+-----------+
 28   25 24                       6 5         0
```

## AM/PM Prefetcher (slides 279–290)

- **AMPM**: OoO / unrolling scramble order $\Rightarrow$ stride table fails (0, 4, 2, 6). Per-zone **access map**, 2-bit state per line (Init, Access, Prefetch, Success). Order-free.
- **Course/key convention** (current block $t$):
  - Shifter output for **+ve** = blocks $t, t{+}1, \dots, t{+}7$; for **−ve** = $t, t{-}1, \dots, t{-}7$.
  - **+ve stride $k$** detected iff $(t{+}k)$ AND $(t{+}2k$ OR $t{+}2k{+}1)$ are Accessed.
  - **−ve stride $k$** iff $(t{-}k)$ AND $(t{-}2k$ OR $t{-}2k{-}1)$.
  - Check every $k$ in parallel.

## Coherence (textbook Sec. 7.3)

- **Coherence**: multiple cached copies of one address must behave like a **single copy**. It is **per address**; it says nothing about order across different addresses.
- **Strict coherence** (Def. 7.1): a load returns the value of the **latest store in real time** to that address. Needs a global temporal order of stores per address. Achieved by **store atomicity** (Def. 7.2): a store takes effect everywhere at one instant, so no two threads ever see different values of the same address.
- **Plain coherence** (Def. 7.5): for every execution there exists a **serial order** of all accesses to each address such that
  1. each thread's accesses to that address are in **thread order**, and
  2. each load returns the **latest store in that serial order**.

  The serial order need **not** match real time. Store atomic $\Rightarrow$ strictly coherent $\Rightarrow$ plain coherent. E.g. a **forwarding store buffer** is plain coherent but **not** store atomic (the forwarded value is visible to one thread only).
- **Not coherent**: no valid serial order exists, e.g. one write to A, but a thread reads `R1=A` $\to$ 1 then `R2=A` $\to$ 0.
- Coherence fixes **no particular interleaving** across threads, only that all threads agree on **one** order per address.

## Coherence Protocols

### State Diagrams (slides)

- **MSI invalidate** diagram: slide 357 (recap on slide 419; textbook Fig. 5.10).
- **MSI update** diagram: slide 417 (states M, S, I/NIC; BusUpdate).
- **MESI**: no separate slide. It is the MOESI diagram on slides 360–361 without the O state.
- **MOESI** diagram: slides 360–361 (textbook Fig. 5.12).
- **MOESI update** diagram: slide 364 (states M, O, S, E; BusUpdate).

### MSI Update Protocol (slide 417)

- States **M, S, I/NIC** (no E). Writes to a shared block **update** the other copies instead of invalidating them.
- **Sole copy goes straight to M**: a miss with the Shared line low (S-bar) loads into M. Writes in M are local hits (1 cycle) and memory is **stale**.
- **Second reader**: BusRd/Flush. The M holder flushes (memory updated) and **both copies go to S**.
- **S = 2 or more copies, memory clean.** Every write in S is a **BusUpdate** (20 cycles, never a hit). All copies stay S, nobody is invalidated, and **memory is updated each time**.
- **S $\to$ M** only when a write finds the Shared line low, i.e. the other copies were replaced: `PrWr(S-bar)/BusUpdate`. Copies disappear only by **replacement** (capacity or conflict), never by a write.
- vs. invalidate: one BusUpgr, then writes hit. Update: **every write pays** while the block is shared.

## Memory Ordering: the Four Pairs

- Four program-order pairs within a thread: **S→S, S→L, L→L, L→S**.
- **Same thread, same address: all four are always kept** (coherence + single-thread semantics), in every model:

| Pair | Must hold |
|---|---|
| S→S | writes reach A's order in program order |
| S→L | load sees own store or later (forwarding OK) |
| L→L | 2nd load can't see an older value than the 1st |
| L→S | load can't see the later store's value |

- S→L may **complete** early through a store buffer, but **forwarding** keeps the outcome identical. Not a real relaxation.
- **Same thread, different addresses**: this is what models relax.

| Pair | SC | TSO | WO |
|---|---|---|---|
| S→L | kept | **relaxed** | relaxed |
| S→S | kept | kept | relaxed |
| L→L | kept | kept | relaxed |
| L→S | kept | kept | relaxed |

- **WO**: relaxed only **between SYNC ops**. SYNC (lock/unlock, barrier, T\&S, flag) is a **fence**: earlier ops complete before it, later ops start after it, SYNCs stay in order. Assumes data-race-free programs.
- **Different threads**: no program order between threads, so there is nothing to relax. Models only restrict which interleavings are legal.

## Synchronization (slides 403–413)

- **Why atomics:** a plain `LW / BNEZ / SW` lock isn't atomic, so two threads can both see 0 and both take the lock.
- **Barrier vs flag:** a barrier increment (`BAR += 1`) needs a critical section. A point-to-point flag (`A = 1; FLAG = 1` / `while (FLAG == 0)`) doesn't.

### Primitives

| Primitive | Atomically does |
|---|---|
| `T&S R1, lock` | R1 ← lock; lock ← 1. Success if R1 = 0 |
| `SWAP R1, X` | exchange R1 and X |
| `F&A R1, X` (F&ADD, const 1) | R1 ← X; X ← X + 1 |
| `CAS (R1, R2, X)` | if X == R1: swap R2 and X |
| `LL Rx, X` / `SC R1, X` | SC stores R1 only if no other write to X since LL; on failure, no store and R1 ← 0 |

### T&S Lock

Every spin is a bus write, causing heavy invalidation traffic.

```
Lock:   T&S  R1, lock
        BNEZ R1, Lock
        RET
Unlock: SW   R0, lock
        RET
```

### Test and Test&Set

Spin on the cached copy with plain loads; T&S only once the lock looks free.

```
Lock:   LW   R1, lock      ; test: spin on cached copy, no bus traffic
        BNEZ R1, Lock
        T&S  R1, lock      ; test&set: only when the lock looks free
        BNEZ R1, Lock
        RET
```

- **Backoff:** after the i-th failure, wait k·cⁱ before retrying (exponential).

### LL/SC

- Splits the read-modify-write into two instructions that fit a 5-stage pipeline.
- SC fails if another thread wrote X since the LL, or if another SC won the bus first.
- Implemented with an **LL-bit** in the bus interface: set by LL, reset by a snooped invalidate or update; SC checks it.
- Keep the code between LL and SC short, with no stores and nothing that can't be undone.

T&S built from LL/SC:

```
T&S:    ADDI R1, R0, 1
        LL   Rx, lock
        SC   R1, lock
        BEQZ R1, T&S      ; SC failed -> retry
        RET
```

### Barriers

- **Counter barrier:** `BAR += 1` must be atomic (in a critical section, or one `F&A`). The wait `while (BAR < N)` needs **no lock**: BAR is monotonic, so a stale read only means extra spins, never an early exit.
- The wait loop must **reload BAR on every iteration** (not reuse a register, not F&A's old value).

```
; test and test&set
lock:     LW   R1, bar_lock
          BNEZ R1, lock
          T&S  R1, bar_lock
          BNEZ R1, lock
          LW   R2, BAR          ; BAR += 1
          ADDI R2, R2, #1
          SW   R2, BAR          ; write back before unlocking
          SW   R0, bar_lock     ; unlock
barrier:  LW   R2, BAR          ; re-read every iteration
          BNE  R2, R3, barrier  ; R3 = N

; F&A
          F&A  R1, BAR          ; R1 = old BAR (unused)
wait:     LW   R2, BAR
          BNE  R2, R3, wait     ; R3 = N
```

- **Re-entry with `if (BAR == N) BAR = 0; while (BAR != 0);`:**
  - Atomic version: `CAS(R3, R0, BAR)` with R3 = N.
  - Atomicity isn't needed: only the **last** incrementer can see BAR == N; everyone else is already spinning.
  - **Can deadlock:** the resetter is delayed before its `while`; the others leave, re-enter the next barrier and make BAR ≠ 0; the resetter spins on the old barrier forever and never increments, so BAR never reaches N. Never assume relative speeds. Fix (book 7.2 e): alternate counting up and down.

### Waiting

- Blocking means the thread is descheduled (high overhead). Busy-waiting has low overhead but holds the processor. Busy-waiting is better when the scheduling overhead is larger than the expected wait.
