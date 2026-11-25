# Exam 4 Practice Index — Coherence, Consistency, Synchronization

Paths are relative to the `EE 557` folder; `p.N` = PDF page where the question starts. Almost every file has its solution embedded — ask for the question to be reprinted without the solution before opening. Question-only copy of the F23 sample problems: `Final/Final/Sample_problems.pdf`.

Syllabus scope (Midterm 4, Nov 24): Coherence, Synchronization, Consistency. Interconnects come after the exam.

Not searched: contents of `Exam 2/midterm2.zip` (the Exam 3 index found only VLIW / vector / cache / VM material in it). `Final/Final.zip` is already unzipped as `Final/Final/` and was searched.

"=" means the same question (same wording/numbers) appears in another file. "same type" means same problem with different numbers.

## Cache protocol traces (MSI / MESI / MOESI / update / competitive)

| File | Question | Status |
|---|---|---|
| `HW/HW 3/HWK3_F26.pdf` | P1 (6) R1/X, W1/X, R2/X, W3/X, W2/X, W3/X, W3/X, R3/X, W3/X, R1/X, R2/X: MSI-invalidate, MSI-update, MESI cycle tables (bus read 30, next level 80, upgrade 10, update 25, BusRdX 35, snoop 5); Q2 MOESI beats MSI-update, Q3 MSI-update beats MOESI p.1 | new |
| `HW/HW 3/HWK3_F26.pdf` | P2 (6) book 5.6 with sequence R1/X, W1/X, R1/X, R2/X, W2/X, W2/X, W1/X, R1/X, R2/X, R3/X, R3/X, W3/X: MSI, MOESI, MESI with cycles and traffic p.4<br>= `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` P1 (20) p.1 (key: MSI 214, MOESI 180, MESI 200 cycles; traffic MSI 220 / MOESI 210 bytes) | new |
| `Final/Final/Sample_problems_solution.pdf` | Q3 (20) book 5.6 original sequence (R1/X, W1/X, W1/X, R2/X, W2/X, W2/X, R1/X, W1/X, W1/X, R2/X, W2/X, W2/X): MSI / MESI / MOESI time + traffic, 40 / 20 / 10 / 5 cycle table p.3 (same type as HW 3 P2) | ✅ done |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P5 (20) stream r1 w1 r1 w1 r2 w2 r2 w2 r3 w3 r3 w3 r2 w2 w2 r2: MSI-invalidate, MSI-update, MESI, competitive; hit 1 / BusUpgrade-Update 20 / block transfer 150 cycles; explain the differences p.6 (key 688 / 577 / 669 / 726) = book 7.7 | ✅ done (MSI-invalidate, MSI-update; skipped MESI, competitive) |
| `Exam 2/Midterm2.pdf` | Q4 (20) four processors, 256 B direct-mapped L1, 64 B blocks, MESI: given the final tag/state of all four caches and a 5-instruction sequence, fill in the initial tag/MESI state; scanned, filled-in copy p.10 | ✅ done |
| `Exam 2/MTSS24.pdf` | Q6 (16) snooping update protocol X (E / S / M) vs MSI: state and bus traffic table for Local read / write and Bus read / write events, word writes p.10 | ✅ done |

## Sharing, update protocols and state diagrams

| File | Question | Status |
|---|---|---|
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P2 (20) book 5.11 + part (d): three processors R/W words A, B, C in one block: classify misses (cold / true sharing / false sharing), ignorable misses, essential traffic; (d) best block alignment of A, B, C p.2 | ✅ done |
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P5 (20) book 7.5: competitive update protocol (UP-bit; states I, S0, S1, D) — derive the state diagram; key is a figure p.6 | new |
| `EE557 - solutions/quiz 5 solution.pdf` | Quiz 5: the same I / S0 / S1 / D competitive-protocol diagram (BusRd, BusUpd, PrRd, PrWr, shared line S); question text not included, diagram only p.1 | new |

## Consistency (SC / TSO / WO, store buffers)

| File | Question | Status |
|---|---|---|
| `HW/HW 3/HWK3_F26.pdf` | P3 (6) three programs on X: can X end as 4, 5, 6; can a reordering processor give a non-SC result p.6<br>= `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` P2 (20) p.2<br>= `HW/Past Homeworks/HWK4_F25.pdf` P7 (20) p.6<br>= `Final/Final/Sample_problems_solution.pdf` Q2 (same type: ST X,2 / ST X,7; asks 8, 9, 10) p.2 | ✅ done (HW 3 version) |
| `Final/Final/Sample_problems_solution.pdf` | Q1 (SC? / TSO? outcome tables) four small programs: store-store vs load-load, same-address stores, store-then-load, 4-thread write atomicity p.1 | ✅ done |
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P3 (20) book 7.1: four programs (a)–(d), list executions that are not coherent / not SC / not TSO / not WO p.3 | ✅ done (parts a, b) |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P1 (10) x = 1, y = 1, z = 1 and print(·,·) on three cores under SC: are 001011, 101011, 001100 legal? p.1 | ✅ done |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P3 (20) two cores S1: X=NEW … L6: R6=Y: (a) minimal time under SC, (b) with write buffer + store-to-load relaxation and forwarding, (c) RMW and store-to-store order p.3 | new |
| `EE557 - solutions/EE557-HWK5F23 - Solutions.pdf` | P4 (30) store-buffer variants (a)–(e): coherent / SC / store atomic / WO / TSO for each p.4 = book 7.4 (a)–(e) (book also has (f), stores out of order) | new |

## Synchronization (T&S, test&test&set, SWAP, F&A, CAS, LL/SC, barriers)

| File | Question | Status |
|---|---|---|
| `HW/HW 3/HWK3_F26.pdf` | P4 (6) critical section for `C = A + B`: (a) T&S, (b) test and test&set, (c) SWAP p.7<br>= `HW/Past Homeworks/HWK4_F25.pdf` P8 (20) p.7 | new |
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P4 (20) book 7.2 minus (e): barrier with test&test&set, with F&A, with CAS; why re-entry can deadlock p.5 | new |
| `Final/Final/Sample_problems_solution.pdf` | Q6 (A) barrier for two threads using F&A; (B) F&A built from LL / SC p.6 | new |

## Directory protocols, COMA, hierarchical (no past-exam question found)

No past exam, homework or quiz in these folders asks about directory protocols. The F26 slides do cover them (slides 370–372, 424–428). Textbook exercises, if they are in scope:

| Textbook exercise | Question | Status |
|---|---|---|
| Ch. 5, 5.14 (p.305) | Presence-flag vector, Figure 5.20 protocol, Table 5.9 latencies: miss latency and traffic for home = requester / remote cases (a)–(e) | new |
| Ch. 5, 5.15 (p.306) | Same as 5.14 with the 3-hop protocol of Figure 5.21 (f: compare) | new |
| Ch. 5, 5.16 (p.306) | Write to Shared / Invalid block under the directory protocol: latency and traffic (a)–(e) | new |
| Ch. 5, 5.17 (p.307) | 128 processors in clusters of 8: directory overhead for PFV / limited-pointer + coarse-vector / SCI + limited-pointer | new |
| Ch. 5, 5.18 (p.307) | SCI (cache-centric) invalidation time with N copies vs presence-flag vector | new |

## Textbook exercises on the same topics (printed page numbers)

| Exercise | Question | Status |
|---|---|---|
| Ch. 5, 5.4 (p.300) | MSI timing with duplicated tag directory: R1/X, R2/X, R3/Y, R4/X, W1/X, R2/X, R3/Y, R4/X | new |
| Ch. 5, 5.5 (p.301) | MSI vs MESI, 12-access sequence, time and traffic | new |
| Ch. 5, 5.6 (p.301) | MSI vs MOESI; (c) compare with MESI — basis of HW 3 P2 | new |
| Ch. 5, 5.7 (p.302) | MESI with and without read snarfing | new |
| Ch. 5, 5.8 (p.302) | MESI vs update-based protocol | new |
| Ch. 5, 5.9 (p.302) | MESI with and without migratory-sharing optimization | new |
| Ch. 5, 5.10 (p.303) | Add transient states for I → M in MSI (data races) | new |
| Ch. 5, 5.12 (p.304) | Miss classification with replacement misses (cold / replacement / true / false sharing) | new |
| Ch. 7, 7.3 (p.417) | LL / SC: F&ADD (three forms), SWAP, CAS, and an atomic critical section | new |
| Ch. 7, 7.6 (p.420) | Jacobi coherence misses under SC (two timings) and release consistency, four protocols | new |
| Ch. 7, 7.9 (p.422) | CAS, atomic execution and speculative CAS, circular queue | new |

## Related, probably not on Exam 4

| File | Question | Status |
|---|---|---|
| `EE557 - solutions/EE557-HWK4F23 - Solutions.pdf` | P6 (20) book 7.8 task scheduling: static / semi-static / dynamic / optimum, speedups p.7 (labeled "Cache Protocol" in the PDF but it is scheduling) | new |
