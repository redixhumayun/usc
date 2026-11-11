# Exam 3 Practice Index — VLIW, Vectors, Caches, Prefetching, Virtual Memory

Paths are relative to the `EE 557` folder; `p.N` = PDF page where the question starts. Almost every file has its solution embedded — ask for the question to be reprinted without the solution before opening.

Zips: `Exam 2/midterm2.zip` adds only `midterm2/Midterm 2 practice.pdf` (+ `Midterm 2 practice solutions.pdf`, handwritten key); the rest are copies of files listed below. `Final/Final.zip` contains only copies of `EE557 - solutions/` files — nothing new for Exam 3.

"=" means the same question (same wording/numbers) appears in another file. "same type" means same problem with different numbers.

## VLIW

| File | Question | Status |
|---|---|---|
| `HW/HW 2/HWK2_F26_Sol.pdf` | P1 (6) L.D / ADD.D / S.D loop: (a) latency table, (b) rotating-register kernel on 3-slot machine, (c) on 2 LD/ST + 2 FP + INT + BR p.1 | ✅ done (walked through) |
| `Exam 2/MTSS24.pdf` | Q2 (15) L.D / SUB.D / S.D loop: (a) latency table (FP→FP 3/2/1), (b) rotating-register kernel, 3-slot machine p.3<br>= `HW/Past Homeworks/Midterm2_Practice_Problems_F25_sol.pdf` Q2 p.2<br>= `Exam 2/Midterm2.pdf` Q2 (20) p.5 | ✅ done (II = 3, 3-row kernel, `S.D -24(R2)` for window 5–7) |
| `EE557 - solutions/EE557-HWK2.2F23-sol.pdf` | P3 (30) same L.D / SUB.D / S.D loop but FP→FP 4/3/2; (c) 2 LD/ST + 1 FP + INT + BR p.5 | new |
| `EE557 - solutions/Midterm2-Sol.pdf` | Q2 (20) two-load loop (L.D, L.D, ADD.D, S.D, 2×ADDI, BNE), 2 mem + 1 FP + 1 INT: A unroll ×4, B schedule + kernel, C rotating registers p.6<br>= `Exam 2/MTF23 2.pdf` Q2 p.6 | ✅ done |
| `Exam 2/midterm2_sol.pdf` | Q5 (15) same two-load loop + machine: A schedule + kernel, B rotating registers (no unroll part) p.13<br>= `Exam 2/Midterm 2.pdf` Q5 (scanned, filled-in copy) | new |
| `Exam 2/Prac24S.pdf` | Q1 (16) same two-load loop, **3 mem + 2 FP** + 1 INT: a unroll ×4, b schedule, c rotating registers p.2 | ✅ done |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P3 latency table + rotating-register kernel, ADD/MUL chain (book problem) p.8; key in `Midterm 2 practice solutions.pdf` p.5–7 (handwritten) | new |
| `EE557 - solutions/Quiz1_sol.pdf` | Loop unrolling ×2 on a scalar pipeline (LD, LD, MULT.D, ADD.D), rename + offsets p.1 — related warm-up | new |

## Vectors

| File | Question | Status |
|---|---|---|
| `HW/HW 2/HWK2_F26_Sol.pdf` | P2 (6) bank conflicts: 16 vs 17 banks, 6-clock access; conflict-free strides, generalize mod B, pros/cons p.4 | 🔶 method covered (k = B / gcd(s, B)); full answer not redone |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P1 (20) same type, **11-cycle** access p.1 | ✅ done |
| `Exam 2/MTSS24.pdf` | Q1 (10) X = Y×Z + X, 64-element registers, bank 20, MUL 5, ADD 3: a strip-mined code, b time for n = 1629 p.2<br>= `HW/Past Homeworks/Midterm2_Practice_Problems_F25_sol.pdf` Q1 p.1 | new |
| `Exam 2/midterm2_sol.pdf` | Q4 (15) same type, **128** elements, bank 30, MUL 7, ADD 5: A code, B with 16 vector regs, C time for n = 2784 + speedup p.10<br>= `Exam 2/Midterm 2.pdf` Q4 (scanned) | ✅ done |
| `EE557 - solutions/EE557-HWK2.2F23-sol.pdf` | P4 (20) same type, 64 elements, 1024 banks, bank 30, MUL 7, ADD 3 (book 3.26) p.8 | new |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P4 dot product: vector code, timing, unrolled vector loop p.9; key p.8–9 | new |

## Caches

| File | Question | Status |
|---|---|---|
| `HW/HW 2/HWK2_F26_Sol.pdf` | P3 (6) cyclic string (0,4,1,2,1)^4, 4 lines: DM, FA LRU/FIFO/LIFO, 2-way LRU; cold/capacity/conflict; OPT p.5 | 🔶 DM count + 3C split discussed |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P4 (20) same type, (0,2,5,4,1)^4 p.9 (only parts a, b in this file) | ✅ done |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P7 same type, blocks 0–5 (book 4.5) p.13; key p.12–15 | new |
| `HW/HW 2/HWK2_F26_Sol.pdf` | P4 (6) trace ABCDDEACEBCADA, FA 4 lines: LRU, FIFO, pseudo-LRU, LFU, OPT; conflict misses vs FA-LRU and FA-OPT p.10 | new |
| `HW/Past Homeworks/Extra_HW.pdf` | P2 (10) tree pseudo-LRU, 4-way, ABCDAEEDAF p.2<br>= `EE557 - solutions/Quiz3-Solution.pptx` | ✅ done |
| `EE557 - solutions/Midterm2-Sol.pdf` | Q4 (20) matrix transpose, 2-way 64 KB, 64 B blocks: sets, max N, cold misses (N=32), stall cycles p.12<br>= `Exam 2/MTF23 2.pdf` Q4 p.12<br>= `Exam 2/Midterm2.pdf` Q3 p.7 | ✅ done |
| `Exam 2/Prac24S.pdf` | Q2 (16) same type, matrix **multiply**, 3-way 72 KB, 32 B blocks (N=16, 8-cycle stall) p.7 | new |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P5 (20) non-blocking cache + prefetch in a strided loop (book 4.8, question text in the textbook PDF p.230–231), DM, 32 B blocks, 31-cycle miss p.12 | ✅ done |

## Prefetching

| File | Question | Status |
|---|---|---|
| `HW/HW 2/HWK2_F26_Sol.pdf` | P5 (6) next-line prefetch on miss: `a[i] = sin(a[i])` forward/backward + Part C; misses and bytes loaded with/without, 64 B lines, 8 B elements p.13 | new |
| `Exam 2/MTSS24.pdf` | Q5 (18) same type, 16 B blocks, 4 B elements, 128 elements p.8<br>= `HW/Past Homeworks/Midterm2_Practice_Problems_F25_sol.pdf` Q4 p.5 | ✅ done |
| `Exam 2/midterm2_sol.pdf` | Q3 (20) same type, 32 B blocks, Parts A–F p.7<br>= `Exam 2/Midterm 2.pdf` Q3 (scanned) | new |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P6 (20) software prefetch: cycles without prefetch, then insert `prefetch()` (FA LRU, 32 × 16 B lines, 10 + 40 cycles) p.14 | ✅ done |
| `EE557 - solutions/Midterm2-Sol.pdf` | Q5 (20) A Markov (E @ 60%, C @ 40% bandwidth), B content-directed p.14<br>= `Exam 2/MTF23 2.pdf` Q5 p.14 | ✅ done |
| `Exam 2/Midterm2.pdf` | Q5 (10+10) A Markov (= Midterm2-Sol Q5 A), **B AMPM** (shifter outputs, ±ve strides with AND/OR) p.13 | ✅ done |
| `HW/Past Homeworks/Extra_HW.pdf` | Q4 (10) Markov — same as Midterm2-Sol Q5 A p.4 | ✅ done |
| `HW/HW 2/HWK2_F26_Sol.pdf` | P6 (6) A content-directed (block at 0x80000000, 32 KB page), B AMPM p.16 | new |
| `EE557 - solutions/Quiz4-Solution.pptx` | AMPM: shifter outputs, ±ve strides with AND/OR (two access maps) | new |

## Virtual Memory

| File | Question | Status |
|---|---|---|
| `HW/HW 2.5/HWK2.5_F26_Sol.pdf` | P1 (6) 42-bit VA, 8 GB, 16 KB pages: page-table size for 1-, 2-, 3-level p.1 | new |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P5 same type, 512 MB, 4 KB pages (book version) p.11; key p.10 | new |
| `HW/HW 2.5/HWK2.5_F26_Sol.pdf` | P2 (6) word-addressable, 1024-word pages, 8 pages/frames, two processes' page tables: address sizes, translations p.3<br>= `EE557 - solutions/EE557-HWK3F23_solution.pdf` P3 (20) p.5 | ✅ done |
| `HW/HW 2.5/HWK2.5_F26_Sol.pdf` | P3 (6) 40-bit VA, 512 MB, 32 KB pages, 3-level (10/10/5): A page tables, B TLB, C first-level VIPT cache (synonyms) p.7<br>= `EE557 - solutions/Midterm2-Sol.pdf` Q3 (20) p.9<br>= `Exam 2/MTF23 2.pdf` Q3 p.9 | ✅ done |
| `EE557 - solutions/EE557-HWK3F23_solution.pdf` | P2 (20) same type, **41-bit** VA (book 4.2) p.3 | new |
| `Exam 2/midterm2.zip` → `midterm2/Midterm 2 practice.pdf` | P6 same type, 42-bit VA, 256 MB; synonyms + page coloring p.12; key p.11 | new |
| `Exam 2/Prac24S.pdf` | Q3 (14) 40-bit VA, 32-bit PA, 2 GB, 64 KB pages, 8 B PTEs: single vs 3-level size, page-walk / TLB cycle cost p.9 | ✅ done |
| `Exam 2/MTSS24.pdf` | Q4 (22) VIPT fill-in: 16-bit PA, 32-bit VA, 4 KB pages, word-addressable, 32 KB 8-way, 16-word lines (VPN/PPN bits, index/tag, synonyms) p.6<br>= `HW/Past Homeworks/Extra_HW.pdf` P1 (10) p.1 | ✅ done |
| `Exam 2/midterm2_sol.pdf` | Q2 (22) same type, **20-bit** PA, 64 KB 16-way, 32-word lines p.5<br>= `Exam 2/Midterm 2.pdf` Q2 (scanned) | ✅ done |
