## Coherence (textbook §7.3)

- **Coherence**: multiple cached copies of one address must behave like a **single copy**. It is **per address**; it says nothing about order across different addresses.
- **Strict coherence** (Def. 7.1): a load returns the value of the **latest store in real time** to that address. Needs a global temporal order of stores per address. Achieved by **store atomicity** (Def. 7.2): a store takes effect everywhere at one instant, so no two threads ever see different values of the same address.
- **Plain coherence** (Def. 7.5): for every execution there exists a **serial order** of all accesses to each address such that
  1. each thread's accesses to that address are in **thread order**, and
  2. each load returns the **latest store in that serial order**.

  The serial order need **not** match real time. Store atomic $\Rightarrow$ strictly coherent $\Rightarrow$ plain coherent. E.g. a **forwarding store buffer** is plain coherent but **not** store atomic (the forwarded value is visible to one thread only).
- **Not coherent**: no valid serial order exists, e.g. one write to A, but a thread reads `R1=A` $\to$ 1 then `R2=A` $\to$ 0.
- Coherence fixes **no particular interleaving** across threads, only that all threads agree on **one** order per address.

## Memory Ordering: the Four Pairs

- Four program-order pairs within a thread: **S$\to$S, S$\to$L, L$\to$L, L$\to$S**.
- **Same thread, same address: all four are always kept** (coherence + single-thread semantics), in every model:

```{=latex}
{\fontsize{8.5}{10}\selectfont
\setlength{\tabcolsep}{3pt}
\begin{tabular}{|l|p{2.7in}|}
\hline
Pair & Must hold\\ \hline
S$\to$S & writes reach A's order in program order\\ \hline
S$\to$L & load sees own store or later (forwarding OK)\\ \hline
L$\to$L & 2nd load can't see an older value than the 1st\\ \hline
L$\to$S & load can't see the later store's value\\ \hline
\end{tabular}}
```

- S$\to$L may **complete** early through a store buffer, but **forwarding** keeps the outcome identical. Not a real relaxation.
- **Same thread, different addresses**: this is what models relax.

```{=latex}
{\fontsize{8.5}{10}\selectfont
\setlength{\tabcolsep}{4pt}
\begin{tabular}{|l|c|c|c|}
\hline
Pair & SC & TSO & WO\\ \hline
S$\to$L & kept & \textbf{relaxed} & relaxed\\ \hline
S$\to$S & kept & kept & relaxed\\ \hline
L$\to$L & kept & kept & relaxed\\ \hline
L$\to$S & kept & kept & relaxed\\ \hline
\end{tabular}}
```

- **WO**: relaxed only **between SYNC ops**. SYNC (lock/unlock, barrier, T\&S, flag) is a **fence**: earlier ops complete before it, later ops start after it, SYNCs stay in order. Assumes data-race-free programs.
- **Different threads**: no program order between threads, so there is nothing to relax. Models only restrict which interleavings are legal.

## Protocol State Diagrams (slides)

- **MSI invalidate** diagram: slide 357 (recap on slide 419; textbook Fig. 5.10).
- **MSI update** diagram: slide 417 (states M, S, I/NIC; BusUpdate).
- **MESI**: no separate slide. It is the MOESI diagram on slides 360--361 without the O state.
- **MOESI** diagram: slides 360--361 (textbook Fig. 5.12).
- **MOESI update** diagram: slide 364 (states M, O, S, E; BusUpdate).

## MSI Update Protocol (slide 417)

- States **M, S, I/NIC** (no E). Writes to a shared block **update** the other copies instead of invalidating them.
- **Sole copy goes straight to M**: a miss with the Shared line low (S-bar) loads into M. Writes in M are local hits (1 cycle) and memory is **stale**.
- **Second reader**: BusRd/Flush. The M holder flushes (memory updated) and **both copies go to S**.
- **S = 2 or more copies, memory clean.** Every write in S is a **BusUpdate** (20 cycles, never a hit). All copies stay S, nobody is invalidated, and **memory is updated each time**.
- **S $\to$ M** only when a write finds the Shared line low, i.e. the other copies were replaced: `PrWr(S-bar)/BusUpdate`. Copies disappear only by **replacement** (capacity or conflict), never by a write.
- vs. invalidate: one BusUpgr, then writes hit. Update: **every write pays** while the block is shared.
