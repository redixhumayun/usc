# Final Exam Practice Index — Amdahl, Power, Speculative Scheduling, TAGE, Caches + VM, AM/PM, Coherence, Consistency, Synchronization

Paths are relative to the `EE 557` folder; `p.N` = PDF page where the question starts (textbook = printed page). Almost every file has its solution embedded — ask for the question to be reprinted without the solution before opening.

Scope (instructor's list): Amdahl's law; power and performance; Tomasulo with **speculative instruction scheduling incl. replay** (no other Tomasulo designs, no VLIW / vector); caches and VM (**no VIPT, homonyms, synonyms**); **TAGE only**; **AM/PM only**; cache coherence protocols; consistency models (**not release consistency**); synchronization (added by you).

"=" means the same question (same wording/numbers) appears in another file. "same type" means same problem with different numbers. Status is carried over from the Exam 2 / 3 / 4 indexes; "📝 on your midterm" = was on your F26 midterm (listed last in each table) (your scanned copy: MT2 `Exam 2/EE 557 Midterm 20008.pdf`, MT3 `Exam 3/EE 557 Midterm 30008.pdf`, MT4 `Exam 4/EE557_F26_Midterm4_Zaid_H.pdf`).

Duplicates not listed again: `2026 Exam/EE557_F26_Midterm2_solution.pdf` = `Exam 2/EE557_F26_Midterm2_solution.pdf`; `Exam 2/MTS24 3.pdf` = `MTS24.pdf`; `Exam 2/MTSS24 2.pdf` = `MTSS24.pdf`; `Final/Final/*` = copies of `EE557 - solutions/*` except `Sample_problems(_solution).pdf`.

## 1. Amdahl's Law and Performance (slides 25–34)

| File | Question | Status |
|---|---|---|
| `HW/HW 0/HWK0_F26_sol.pdf` | P2 (6) 4-core 30 s, 16-core 15 s: A speedup vs 1 core, max speedup, 64-core vs 16-core; B parallel part ×4 → Gustafson scaled speedup vs Amdahl; C halve the serial time vs going to 64 cores p.3 (question `HWK0_F26.pdf` p.1; your answer `HW/HW 0/HW_0.pdf`) | ✅ done |
| `Exam 1/midterm1_sol.pdf` | Q2 (20) a 5× enhancement, what fraction for 10% overall; b max speedup with infinite enhancement; c 50% @ 1.2× vs 20% @ ? — speedup needed to win; d M1 (loads ÷4, stores ÷2) vs M2 (FP mult ÷5) p.4 | new |
| `Exam 2/MTS24.pdf` | Q2 (20) same type as midterm1_sol Q2 (2.5×; 40% @ 1.5 vs 25% @ ?; M1 / M2; **E** max speedup if memory / FP infinitely fast; **F** register-memory ADD.MEM, +5% cycle time, % of loads to eliminate) p.4 | new |
| `Exam 1/EE557F25_Midterm1Sol.pdf` | Q1 C (3) M1 / M2 same type (24 / 10 / 15 / 51%); **D** (6) ADD.MEM +10% cycle time, loads 30% → % loads eliminated (CPU-time equation) p.2 | new |
| `EE557 - solutions/Midterm1-Sol.pdf` | Q1 (20) 25% serial: a Amdahl for 2, 6, ∞ processors; b Gustafson for 2, 6; c why they differ; d 80% serial program: 4 cores vs 2 cores + 2× FP hardware (generalized Amdahl) p.2<br>= `Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q1 p.1 (question-only: `Midterm1_Practice_Problems_F25.pdf` p.1) | new |
| `HW/HW 0/HWK0_F25_sol.pdf` | P2 (30) 2 cores + 4 L2 banks (bank = 5 core areas), 6× chip area: choose (# cores, # banks), max speedup with overlapping parallel + L2-stall enhancements p.3<br>= `EE557 - solutions/HWK1F23Sol.pdf` P1 p.1 | new |
| `HW/HW 0/HWK0_F25_sol.pdf` | P3 (20) Amdahl reversed: 4-way CMP + FP co-processor (8×) used 45% of time; 1 / 2 / 4 cores active 20 / 25 / 55% → speedup over base p.5<br>= `EE557 - solutions/HWK1F23Sol.pdf` P2 p.3 (key 12.03)<br>= book Ex. 1.6 | new |
| Slides 28–29 | Arithmetic / harmonic / geometric means of speedups, reference-machine dependence (worked table on slide 29) | slide example |

## 2. Power and Energy (slides 13–14)

| File | Question | Status |
|---|---|---|
| `HW/HW 0/HWK0_F26_sol.pdf` | P1 (6) book 2.1 with 6-stage pipelines: A 6-stage @ 3f, B 6-stage @ f, C 6-way MP of A, D 6-way MP of B vs single-cycle @ f; P, D, E, PD², PD³ for (a) dynamic only, (b) static only p.1 | ✅ done |
| `HW/HW 0/HWK0_F25_sol.pdf` | P1 (20) same type with 5-stage pipelines (4f / f, 5-way MP) p.1<br>slide 14 = the 5-stage @ f / 4f part (worked in the notes) | new |
| `Exam 1/midterm1_sol.pdf` | Q1 (20) a dynamic vs static power; b static 10% of total at 90 nm, 50% at 45 nm → run at f/2, 2f or f? p.2 (part c is a branch-EPI question, out of scope) | new |
| `Exam 1/EE557F25_Midterm1Sol.pdf` | Q1 A sub-threshold leakage, does clock gating help?; B = midterm1_sol Q1 b p.2 | new |
| `Exam 2/MTS24.pdf` | Q1 (20) A dynamic vs static; B leakage + clock gating; **C–E** hybrid P / E cores: split 100 units of work for shortest runtime, then energy; 4 P cores only; E cores at higher VDD and 1.5f p.2 | new |

## 3. Speculative Instruction Scheduling and Replay (slides 154–158, Fig. 3.27, Table 3.17)

| File | Question | Status |
|---|---|---|
| `HW/HW 1/HWK1_F26_Sol.pdf` | P3(c) book 3.13 on the Fig. 3.27 machine (parts a / b are other Tomasulo designs) p.7 | ✅ done |
| `Exam 2/Prac24S.pdf` | Q4 (10) Tomasulo with speculative scheduling p.12 | ✅ done |
| `Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` | Q3 Table 3.17, ×2/×4/×8 loop, **2-wide dispatch / retire, 4-entry ROB**, remaining-ROB count in the dispatch column p.4<br>= `EE557 - solutions/EE557-HWK2.2F23-sol.pdf` P2 (20) p.3 (also part **b: 3-wide**) | ✅ discussed (part a) |
| `Final/Final/Sample_problems.pdf` | Q4 Table 3.17 with **FIFO issue queues** (issue only from the head), 8-instruction loop p.3; key `Sample_problems_solution.pdf` p.4 | new |
| `Exam 1/midterm1_sol.pdf` | Q5 (20) 2-wide, 5-entry ROB; the key shows a second table with "CDB→ExecStart forwarding as in speculative scheduling" p.14 (that table p.18) | 🔶 key reviewed |
| Slide 158 | Worked Table 3.17 example (L.S / L.S / ADD.S / S.S loop, CDB conflict) | slide example |
| `Exam 2/EE557_F26_Midterm2_solution.pdf` | **Q3 (8) replay**: I1 ADD.D, I2 L.D (L1 miss +10), I3 MUL.D, I4 ADD.D — dependents issue one cycle after their producer, checker + replay queue, replay row re-executes when the operand reaches the CDB p.14 — **the only replay question in the folder** | 📝 on your midterm (MT2) |

## 4. TAGE (slides 133–137)

| File | Question | Status |
|---|---|---|
| `HW/HW 1/HWK1_F26_Sol.pdf` | P1 (6) TAGE: fold ghist → index / tag per table, predict, update p.1<br>= `HW/Past Homeworks/HWK1_F25_sol.pdf` Q3 p.4 | ✅ done |
| `EE557 - solutions/Quiz2_sol.pdf` | TAGE, different values p.1 | ✅ done |
| `Exam 2/MTS24.pdf` | Q6 (20) TAGE, different values p.15 | new |
| `Exam 2/EE557_F26_Midterm2_solution.pdf` | Q1 (12) ghist 101100110101100, 4 tagged tables + bimodal: A per-table and final prediction, B update if taken, C update if not taken p.2 | 📝 on your midterm (MT2) |

## 5. Caches (slides 207–237, 299–301)

| File | Question | Status |
|---|---|---|
| `HW/HW 2/HWK2_F26_Sol.pdf` | P3 (6) same type, (0,4,1,2,1)⁴: DM, FA LRU / FIFO / LIFO, 2-way LRU; 3C; OPT p.5 | ✅ done |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P4 (20) same type, (0,2,5,4,1)⁴ p.9 (parts a, b only) | ✅ done |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P7 same type, blocks 0–5 (book 4.5) p.13; key p.12–15 | new |
| `HW/HW 2/HWK2_F26_Sol.pdf` | P4 (6) trace ABCDDEACEBCADA, FA 4 lines: LRU, FIFO, pseudo-LRU, LFU, OPT; conflict vs FA-LRU and FA-OPT p.10 (same type as book 4.6) | ✅ done |
| `HW/Past Homeworks/Extra_HW.pdf` | P2 (10) tree pseudo-LRU, 4-way, ABCDAEEDAF p.2<br>= `EE557 - solutions/Quiz3-Solution.pptx` | ✅ done |
| `EE557 - solutions/Midterm2-Sol.pdf` | Q4 (20) matrix transpose, 2-way 64 KB, 64 B blocks: sets, max N, cold misses (N=32), stall cycles p.12<br>= `Exam 2/MTF23 2.pdf` Q4 p.12<br>= `Exam 2/Midterm2.pdf` Q3 p.7 | ✅ done |
| `Exam 2/Prac24S.pdf` | Q2 (16) same type, matrix **multiply**, 3-way 72 KB, 32 B blocks p.7 | new |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P5 (20) non-blocking cache + prefetch in a strided loop (book 4.8, text p.230–231), DM, 32 B blocks, 31-cycle miss p.12 | ✅ done |
| `Exam 3/EE557_F26_Midterm3_Sol.pdf` | P3 (12) cyclic string (1,5,2,1,6,3,2)³, 4 lines: DM / FA-LRU / 2-way LRU misses, 3C split, FA-OPT p.6 | 📝 on your midterm (MT3) |

## 6. Virtual Memory (slides 302–321; skip 322–323)

| File | Question | Status |
|---|---|---|
| `HW/HW 2.5/HWK2.5_F26_Sol.pdf` | P2 (6) same base setup (no scheduling / LRU twist): address sizes, translations p.3<br>= `EE557 - solutions/EE557-HWK3F23_solution.pdf` P3 (20) p.5 | ✅ done |
| `HW/HW 2.5/HWK2.5_F26_Sol.pdf` | P1 (6) 42-bit VA, 8 GB, 16 KB pages: page-table size for 1-, 2-, 3-level p.1 | ✅ done |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P5 same type, 512 MB, 4 KB pages (book version) p.11; key p.10 | new |
| `HW/HW 2.5/HWK2.5_F26_Sol.pdf` | P3 (6) 40-bit VA, 512 MB, 32 KB pages, 3-level (10/10/5): **A page tables, B TLB** (skip C, VIPT) p.7<br>= `EE557 - solutions/Midterm2-Sol.pdf` Q3 p.9 = `Exam 2/MTF23 2.pdf` Q3 p.9 | ✅ done |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P2 (20) same type, 41-bit VA (book 4.2) p.3 — skip the VIPT / synonym parts | ✅ done (a–c) |
| `Exam 2/Prac24S.pdf` | Q3 (14) 40-bit VA, 2 GB, 64 KB pages, 8 B PTEs: single vs 3-level size, page-walk / TLB cycle cost p.9 | ✅ done |
| `Exam 4/EE557_F26_Midterm4_Zaid_H.pdf` | P1 (10) word-addressable, 1024-word pages, 8 pages / frames, two processes: address bits; then **round-robin every 3 accesses, global-LRU frame eviction, segmentation fault frees frames**, fill PA table p.2 (no key in folder) | 📝 on your midterm (MT4) |
| `Exam 3/EE557_F26_Midterm3_Sol.pdf` | P6 (6) 16-bit VA, 1 KB pages, 2-entry FA-LRU TLB: VPN / offset, TLB hit / miss / page fault, PA, TLB state for 5 addresses p.13 | 📝 on your midterm (MT3) |

## 7. AM/PM Prefetcher (slides 279–297)

| File | Question | Status |
|---|---|---|
| `Exam 2/Midterm2.pdf` | Q5 B (10) AMPM: shifter outputs, ±ve strides with AND / OR p.13 | ✅ done |
| `HW/HW 2/HWK2_F26_Sol.pdf` | P6 **B** AMPM (part A is content-directed, out of scope) p.16 | ✅ done |
| `EE557 - solutions/Quiz4-Solution.pptx` | AMPM: shifter outputs, ±ve strides, two access maps (map 2, slide 2, has no key) | ✅ done |

## 8. Cache Coherence Protocols (slides 350–372, 414–436)

**Protocol traces (MSI / MESI / MOESI / update / competitive)**

| File | Question | Status |
|---|---|---|
| `HW/HW 3/HWK3_F26.pdf` | P1 (6) R1/X, W1/X, R2/X, W3/X … : MSI-invalidate, MSI-update, MESI cycle tables (bus read 30, next level 80, upgrade 10, update 25, BusRdX 35, snoop 5); Q2 MOESI beats MSI-update, Q3 MSI-update beats MOESI p.1; key `HWK3_F26_Sol.pdf` p.1 | ✅ done |
| `HW/HW 3/HWK3_F26.pdf` | P2 (6) book 5.6 variant: MSI, MOESI, MESI cycles + traffic p.4; key `HWK3_F26_Sol.pdf` p.4<br>= `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` P1 (20) p.1 (MSI 214, MOESI 180, MESI 200 cycles) | ✅ done |
| `Final/Final/Sample_problems_solution.pdf` | Q3 (20) book 5.6 original sequence: MSI / MESI / MOESI time + traffic p.3 | ✅ done |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P5 (20) r1 w1 r1 w1 r2 w2 …: MSI-invalidate, MSI-update, MESI, competitive (1 / 20 / 150 cycles) p.6 (key 688 / 577 / 669 / 726) = book 7.7 | ✅ done (MSI-inv, MSI-update, MESI; competitive pending) |
| `Exam 2/Midterm2.pdf` | Q4 (20) 4 CPUs, 256 B DM L1, 64 B blocks, MESI: work backwards from final tags / states to the initial state p.10 | ✅ done |
| `Exam 2/MTSS24.pdf` | Q6 (16) snooping update protocol X (E / S / M) vs MSI: state + bus-traffic table p.10 | ✅ done |

**Protocol design / state diagrams / sharing** (skip protocol design: tested on MT4)

| File | Question | Status |
|---|---|---|
| `Exam 4/EE557_MSI_Screenshots_Only.pdf` | External protocol-modification questions: p.2 MIT 6.823 MESIF (F state) Q5; p.3–5 CMU 15-418 S22 Q5.2 "MUSI" (U state, BusReduce / PrAdd) — fill the transition table; p.6 CMU S21 Q6.3 MSI with M→S without flush; p.7 book 7.5 competitive | new (no keys) |
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P5 (20) book 7.5 competitive update protocol (UP bit; I, S0, S1, D) — derive the diagram p.6<br>= `EE557 - solutions/quiz 5 solution.pdf` (diagram only) | new |
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P2 (20) book 5.11 + (d): cold / true / false sharing, essential traffic, block alignment p.2 | ✅ done |
| `Exam 4/EE557_F26_Midterm4_Zaid_H.pdf` | P2 (8) **hybrid update-invalidate** protocol on top of MSI-update (invalidate after 2 BusUpdates with no local access; two shared states) — draw the diagram p.6 (no key in folder) | 📝 on your midterm (MT4) |

**Directory protocols (slides 370–372, 424–428) — no past exam / HW question; textbook only (see §11)**

## 9. Consistency Models (slides 437–471; skip 472–474 release consistency)

| File | Question | Status |
|---|---|---|
| `Exam 4/Practice_questions_Midterm_4.pdf` | P2 same type as MT4 P4 (ST X,1 / ST Y,2 / ST Z,3; +2 / +1 / +3): (a) 2,6,5 (b) 4,4,4 (c) 2,1,3 under SC, (d) store→load relaxation p.2; key p.5 | ✅ done |
| `Exam 4/Practice_questions_Midterm_4.pdf` | P1 x=1 / y=1 / z=1 + print on 3 cores, SC: are 001011, 101011, 001100 legal? p.1; key p.5<br>= `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` P1 (10) p.1<br>= `HW/Extra HW/HWK_Extra_F26_Sol.pdf` P6 (10) p.10 (solution file only) | ✅ done |
| `HW/HW 3/HWK3_F26.pdf` | P3 (6) three programs on X: can X end as 4, 5, 6; can a reordering CPU give a non-SC result p.6; key `HWK3_F26_Sol.pdf` p.6<br>= `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` P2 p.2<br>= `HW/Past Homeworks/HWK4_F25.pdf` P7 p.6<br>`Final/Final/Sample_problems_solution.pdf` Q2 (same type: ST X,2 / ST X,7; 8, 9, 10) p.2 | ✅ done (HW 3 version) |
| `Final/Final/Sample_problems_solution.pdf` | Q1 SC? / TSO? outcome tables: store-store vs load-load, same-address stores, store-then-load, 4-thread write atomicity p.1 | ✅ done |
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P3 (20) book 7.1 (a)–(d): executions not coherent / not SC / not TSO / not WO p.3 | ✅ done (parts a, b) |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P3 (20) S1: X=NEW … L6: R6=Y: (a) min time under SC, (b) write buffer + store→load relaxation + forwarding, (c) RMW and store→store order p.3<br>= `HW/Extra HW/ExtraHW_F26.pdf` P4 p.4 (key `HWK_Extra_F26_Sol.pdf` p.5) | ✅ done |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P4 (30) store-buffer variants (a)–(e): coherent / SC / store atomic / WO / TSO p.4 = book 7.4<br>= `HW/Extra HW/ExtraHW_F26.pdf` P3 (a)–(d) p.3 (key `HWK_Extra_F26_Sol.pdf` p.3) | ✅ done (a–e) |
| `HW/Extra HW/HWK_Extra_F26_Sol.pdf` | P5 Memory ordering (**solution file only**, not in `ExtraHW_F26.pdf`): OoO core with conservative disambiguation; given store queue (5, 7, 11, 13, 17 with some unknown addresses / values) and cache contents, which loads 2, 6, 12, 16, 18 can complete and with what value under (a) SC, (b) TSO, (c) fully relaxed weak model p.7 (key p.8–9) | ✅ done |
| `Exam 4/EE557_F26_Midterm4_Zaid_H.pdf` | P4 (6) A1 ST X,#1 / A2 R1=LD Y / A3 ADD R1,#1 / A4 ST X,R1 (×3 CPUs): (a) X=1,Y=2,Z=2? (b) X=2,Y=2,Z=2? (c) X=Y=Z=1? under SC; (d) loads bypass earlier stores → non-SC result p.10 (no key in folder) | 📝 on your midterm (MT4) |

## 10. Synchronization (slides 340–349, 397–413)

| File | Question | Status |
|---|---|---|
| `Exam 4/Practice_questions_Midterm_4.pdf` | P3 two threads: T&S vs test-and-T&S?; does Dekker's algorithm deadlock? p.3; key p.6 | new |
| `Exam 4/Practice_questions_Midterm_4.pdf` | P4 book 7.2 minus (e): barrier with test-and-T&S, F&A, CAS; why re-entry deadlocks p.4; key p.6<br>= `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` P4 (20) p.5 | ✅ done |
| `HW/HW 3/HWK3_F26.pdf` | P4 (6) critical section `C = A + B`: (a) T&S, (b) test-and-T&S, (c) SWAP p.7; key `HWK3_F26_Sol.pdf` p.8<br>= `HW/Past Homeworks/HWK4_F25.pdf` P8 (20) p.7 | ✅ done |
| `Final/Final/Sample_problems_solution.pdf` | Q6 (A) 2-thread barrier with F&A; (B) F&A from LL / SC p.6 | new |
| `Exam 4/EE557_F26_Midterm4_Zaid_H.pdf` | P3 (6) LL / SC lock: (a) R3-after-LL / R4-after-SC table → who holds the lock; (b) can SC succeed while LL "fails"?; (c) write the acquire loop with LL, SC, MOV, branches p.8 (no key in folder) | 📝 on your midterm (MT4) |

## 11. Textbook Exercises (printed page numbers)

| Exercise | Question | Status |
|---|---|---|
| Ch. 1, 1.1 (p.30) | FP-unit vs cache upgrade: Amdahl relations between F_fp and F_ls, max speedups | new |
| Ch. 1, 1.2 (p.31) | 1024 processors, Amdahl vs Gustafson as a function of P and R, min processors | new |
| Ch. 1, 1.3 (p.32) | Arithmetic / harmonic / geometric means of speedups | new |
| Ch. 1, 1.4 (p.33) | M1 @ 100 MHz vs M2 / M3 @ 80 MHz, CPU-time equation | new |
| Ch. 1, 1.6 (p.35) | = HWK0_F25 P3 (Amdahl reversed) | see §1 |
| Ch. 2, 2.1 (p.71) | = HW 0 P1 base problem (P, PD, PD², PD³) | see §2 |
| Ch. 2, 2.3 (p.72) | 64 FO4 block: pipeline depth vs dynamic power; 4× parallel duplication | new |
| Ch. 3, 3.13 (p.174) | Figures 3.15 / 3.23 / **3.27** — HW 1 P3 is part (c) | see §3 |
| Ch. 4, 4.1 (p.224) | Non-blocking cache + structural hazards in a pipeline | new |
| Ch. 4, 4.4 (p.227) | Pseudo-LRU, describe + example | new |
| Ch. 5, 5.4 (p.300) | MSI timing with duplicated tag directory | new |
| Ch. 5, 5.5 (p.301) | MSI vs MESI, 12-access sequence, time and traffic | new |
| Ch. 5, 5.6 (p.301) | MSI vs MOESI; (c) vs MESI — basis of HW 3 P2 | new |
| Ch. 5, 5.7 (p.302) | MESI with / without read snarfing | new |
| Ch. 5, 5.8 (p.302) | MESI vs update-based protocol | new |
| Ch. 5, 5.9 (p.302) | MESI with / without migratory-sharing optimization | new |
| Ch. 5, 5.10 (p.303) | Transient states for I → M in MSI | new |
| Ch. 5, 5.12 (p.304) | Miss classification with replacement misses | new |
| Ch. 5, 5.14 (p.305) | **Directory**: presence-flag vector, Fig. 5.20, Table 5.9 latencies, home = requester / remote (a)–(e) | new |
| Ch. 5, 5.15 (p.306) | Same with the 3-hop protocol (Fig. 5.21) | new |
| Ch. 5, 5.16 (p.306) | Directory: write to Shared / Invalid block, latency + traffic | new |
| Ch. 5, 5.17 (p.307) | 128 processors in clusters of 8: directory overhead (PFV / limited pointer / coarse vector / SCI) | new |
| Ch. 5, 5.18 (p.307) | SCI invalidation time vs presence-flag vector | new |
| Ch. 7, 7.3 (p.417) | LL / SC: F&ADD, SWAP, CAS, atomic critical section | new |
| Ch. 7, 7.6 (p.420) | Jacobi coherence misses under SC (skip the release-consistency part) | new |
| Ch. 7, 7.9 (p.422) | CAS, speculative CAS, circular queue | new |

## Suggested next

1. **Replay**: redo F26 MT2 Q3 cold (key p.14). It's the only replay question, so also re-time slide 158 with I1 made a cache miss.
2. **Amdahl + power** (only HW 0 is ✅): `MTS24` Q1 + Q2, then `EE557F25_Midterm1Sol` Q1 D, then `HWK0_F25` P2 (the hardest Amdahl).
3. **TAGE**: `MTS24` Q6 cold.
4. **Sync**: Sample Q6 (2-thread F&A barrier; F&A from LL/SC).

## Known key quirks

- `Exam 2/MTS24.pdf` Q1 E (E cores at 1.5f, raised VDD): key scales E-core dynamic power by 1.5² (21 P_D total) — the slide-13 rule (V ∝ f ⇒ P_dyn ∝ f³) gives 1.5³ = 3.375 P_D per E core (25.5 P_D total). Static 1.5 P_S per E core matches.
- `EE557 - solutions/Midterm1-Sol.pdf` Q1: c says the Amdahl ceiling is "2" (25% serial → it is 4, as the F25 practice copy says); d computes 1.176 vs 1.25 and then says "choose enhancement 1" — the practice copy correctly picks 2.
- Store → cache (TA rule, F26): cache = max(store exec complete + 1, **previous retire + 1**). `Prac24S` Q4 and `Midterm2.pdf` Q1 keys use the same cycle.
- `Exam 1/midterm1_sol.pdf` Q5: printed key frees ROB entries at retire + 1 (handwritten edits switch to same-cycle); a few 1-cycle rows show 2-cycle exec.
- F26 MT2 Q3 replay key: a replayed instruction's exec start = the producer's CDB cycle (I3 replays at 16 = I2 CDB 16; I4 at 21 = I3 CDB 21), with no extra RegRead.
