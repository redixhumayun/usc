# Exam 2 — Question-Type Lookup

Find the question type → read the method → open a worked example. Page numbers are PDF pages (start of the question). "=" means the same question appears in another file. Book page numbers are the printed ones.

---

# Part 1 — Branch Prediction

## 1. Static prediction: branch penalty & EPI (predict taken / untaken / compiler hint bit)

**Recognize by:** "hint bit", "predicted always taken / untaken", "compiler sets the hint bit", a table of fraction-taken + success rates, "Energy Per Instruction", "fraction f of branches … good choice", "success rate X … function of f".

**Method:**
1. From the pipeline description, find (a) the stage where the **target** is known and (b) the stage where the **condition** is resolved.
2. Build the 2×2 penalty grid (prediction × outcome):
   - predicted T, actually T → stages flushed until the target is known (e.g. 1: IF flushed after ID)
   - mispredicted (either way) → stages flushed until resolution (5-stage, resolved in EX: 2; 7-stage, resolved in EX2: 3)
   - predicted NT, actually NT → 0
3. Build the matching fraction grid: taken & predicted T = fX, taken & predicted NT = f(1−X), untaken & predicted T = (1−f)(1−X), untaken & predicted NT = (1−f)X (or use the given separate success rates for taken / untaken).
4. Average penalty per branch = Σ fraction × penalty.
5. Break-even questions: write the average penalty of each scheme and solve the inequality (flip the sign when dividing by a negative).
6. EPI (S = number of stages, b = fraction of branches): **EPI = S + b × S × (avg penalty per branch)**. "Compare / relative" = EPI_scheme / EPI_baseline = 1 + b × (avg penalty).

| Variant | Where |
|---|---|
| 5-stage, numeric stats table → avg penalty + EPI | `EE557 - solutions/Midterm1-Sol.pdf` Q2, p.4 (= `Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q2, p.3) |
| 5-stage, numeric stats table → EPI only (different numbers) | `Exam 1/midterm1_sol.pdf` Q1(c), p.3 |
| 7-stage superpipeline, symbolic: break-even f, X thresholds, relative EPI for 3 schemes | `HW/Past Homeworks/HWK1_F25_sol.pdf` P5, p.11 (= `EE557 - solutions/HWK2.1F23Sol.pdf` P1, p.1) |
| Original 5-stage symbolic version | Book Exercise 3.7, p.169–170 |

## 2. Branch statistics from an execution trace

**Recognize by:** code with basic-block (BB) numbers, an execution trace of BB numbers, "branch behavior table", "times executed / taken / % taken", "number of cycles to execute the trace".

**Method:**
1. Basic blocks: a new block starts at every branch target and right after every branch.
2. Each branch ends its block; its outcome = which block follows it in the trace (fall-through → N, target → T). Column k = the k-th execution of *that* branch.
3. Statistics table: count executions / taken / not-taken per branch.
4. Average penalty: per branch, penalty × fraction where it is paid (e.g. predicted untaken → 2 × %taken; unconditional → fixed 1), then average.
5. Total cycles = instruction count + data-hazard stalls + branch stalls + (stages − 1) drain.

| Variant | Where |
|---|---|
| Bubble sort, predict untaken, unconditional resolved in ID | `HW/Past Homeworks/HWK1_F25_sol.pdf` P2, p.3 |
| Original | Book Exercise 3.19, p.180–182 |

## 3. Branch penalties inside static pipeline timing (flush / delay-slot counting)

**Recognize by:** a loop timed cycle-by-cycle on a static pipeline, "IF and ID must be flushed", "branch delay slot", "number of cycles in ID + any branch penalty".

**Method:** predicted untaken → a taken branch flushes the stages before the resolving stage (resolved in EX → 2 flushes); a delay slot adds one instruction (NOP if unfilled) after every branch; add these to the per-instruction cycle counts.

| Variant | Where |
|---|---|
| SEARCH loop, taken branch flushes IF+ID, with/without forwarding | `HW/HW 0/HWK0_F25_sol.pdf` P4, p.6 (= `EE557 - solutions/HWK1F23Sol.pdf` P3, p.4) |
| Multi-pipeline trace, "cycles in ID + flushes" column | `EE557 - solutions/Midterm1-Sol.pdf` Q6(e), p.16 |
| Branch resolved in ID with one delay slot | `Exam 2/MTS24.pdf` Q4, p.9 |

## 4. 1-bit predictor / 1-bit global history (g) / combined predictor

**Recognize by:** "if (x is …) then … branch b1 / b1 untaken", a list of x values, "1-bit state machine", "1-bit global history register (g)", "two separate predictor tables", "selector".

**Method:**
1. Branch is **taken when the if-condition is false** (it jumps over the then-body). Write the actual T/N row per branch.
2. 1-bit: prediction = that branch's previous actual outcome (start NT).
3. g-scheme: g = actual outcome of the most recently executed branch (any branch). Predict from table[g][branch], update only that entry, then set g to the actual outcome. Order inside an iteration: b1 → b2 → (b3), and g carries over to the next iteration.
4. Combined: selector starts on predictor (a); switch only when the current one is wrong and the other is right.
5. Accuracy = correct / total, per branch and overall.

| Variant | Where |
|---|---|
| 2 branches (even / multiple of 3), 1-bit + g, "b2 when g=0" | `HW/HW 1/HWK1_F26_Sol.pdf` P5, p.18 (= `HW/Past Homeworks/HWK1_F25_sol.pdf` P1, p.1) |
| 3 branches (even / odd / prime), 1-bit + g + combined selector | `Exam 1/EE557F25_Midterm1Sol.pdf` Q3 Part B, p.12 (= `EE557 - solutions/HWK2.1F23Sol.pdf` P2, p.3) |
| Original (odd / multiple of 5) | Book Exercise 3.16, p.177–178 |
| 1-bit vs 2-bit on nested loops (concept) | Slides 106–107 |

## 5. Perceptron predictor

**Recognize by:** weight table w5 … w0, threshold θ, hash function PC ⊕ ghist.

**Method:**
1. Index = hash (XOR the given bit fields).
2. xᵢ = +1 if ghist[i−1] = 1, −1 if 0; w0 is the bias (x₀ = 1).
3. y = w0 + Σ wᵢxᵢ; predict T if y ≥ 0.
4. Train if sign(y) ≠ t **or** |y| ≤ θ: wᵢ ← wᵢ + t·xᵢ (t = ±1 outcome), w0 ← w0 + t.
5. New ghist = shift left, insert the outcome bit.

| Variant | Where |
|---|---|
| ghist 101010, y large → no update when correct | `Exam 1/EE557F25_Midterm1Sol.pdf` Q3 Part A, p.8 |
| ghist 101001, \|y\| = θ → update even when correct | `Exam 1/midterm1_sol.pdf` Q3, p.6 |
| Third version | `EE557 - solutions/Midterm1-Sol.pdf` Q4, p.9 |
| Concept | Slides 129–132 |

## 6. TAGE

**Recognize by:** ghist[14:0], Table 0 bimodal + Tables 1–4 with ctr / tag / u, folded history FH₂ / FH₃.

**Method:**
1. T0 index from the given PC bits → 2-bit ctr.
2. Per table: fold its own ghist slice into FH₂ / FH₃ (chunks from bit 0, XOR, pad with 0); index = PC[3:2] ⊕ FH₂; tag = PC[4:2] ⊕ FH₃ ⊕ (FH₂ << 1).
3. Provider = longest-history tag hit; altpred = next hit (or T0). Prediction = provider ctr MSB.
4. Update: provider ctr ± 1 toward outcome; provider u ± 1 only if provider ≠ altpred (+ if right, − if wrong); on a misprediction allocate in a longer table whose u = 00 (tag, ctr = 100 / 011 weak toward outcome, u = 00), else decrement those u's.

| Variant | Where |
|---|---|
| ghist …010111, T3 provider | `HW/HW 1/HWK1_F26_Sol.pdf` P1, p.1 (= `HW/Past Homeworks/HWK1_F25_sol.pdf` Q3, p.4) |
| ghist …011001, T0 indexed by PC[4:2], T2 provider | `EE557 - solutions/Quiz2_sol.pdf`, p.1 |
| ghist[8:0], PC[5:0] | `Exam 2/MTS24.pdf` Q6, p.15 |
| Concept | Slides 133–137 |

## 7. Branch target buffer (BTB)

**Recognize by:** "BTB", PC split into index / tag, a sequence of branch PCs with taken / target.

**Method:** index = PC bits above the byte offset, tag = remaining upper bits; hit = valid + tag match; insert only taken branches; replace on tag mismatch (conflict miss); invalidate on a not-taken hit. Removing a conflict = add index bits until the addresses differ in the index.

| Variant | Where |
|---|---|
| 4-entry BTB, conflict between 0x1000 / 0x1010 | `HW/HW 1/HWK1_F26_Sol.pdf` P2, p.5 |
| Concept | Slide 108 |

## 8. Conceptual / multiple choice

| Variant | Where |
|---|---|
| Which predictor helps conditional / direct / indirect / return branches (bimodal, BTB, RAS) | `Final/Final.zip` → `Sample_problems_solution.pdf` Q5, p.5 |
| Global vs local, two-level naming (GAg, GAp, PAg, PAp), tournament | Slides 110–125 |

---

# Part 2 — Tomasulo / Out-of-Order

| Type | Recognize by | Where |
|---|---|---|
| **No speculation** (branch stalls dispatch) | Fig. 3.15, Table 3.14 / 3.28, no Retire column | `HW/HW 1/HWK1_F26_Sol.pdf` P3(a), p.7 · `EE557 - solutions/Midterm1-Sol.pdf` Q5, p.13 · `EE557 - solutions/HWK1F23Sol.pdf` P6, p.10 · `HW/HW 0/HWK0_F25_sol.pdf` P7, p.15 · `HW/HW 0/HWK0_F26_sol.pdf` P5, p.9 · Slide 103 |
| **Speculative + ROB** (single dispatch) | Fig. 3.23, Retire column, "stores at top of ROB" | `HW/HW 1/HWK1_F26_Sol.pdf` P3(b), p.7 · `Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q5, p.7 (= `Exam 2/MTF23 2.pdf` Q1, p.2 = `Exam 2/midterm2_sol.pdf` Q1, p.2 = `HW/Past Homeworks/Midterm2_Practice_Problems_F25_sol.pdf` Q3, p.4) · `Exam 2/Midterm2.pdf` Q1, p.2 · `Exam 2/MTSS24.pdf` Q3, p.5 · Slide 149 |
| **Speculative + branch misprediction / flush** | branch outcome differs from prediction, flush at ROB head | `Exam 1/EE557F25_Midterm1Sol.pdf` Q5, p.16 · `EE557 - solutions/EE557-HWK2.2F23-sol.pdf` P1, p.1 · `HW/Past Homeworks/HWK1_F25_sol.pdf` P4, p.8 |
| **Superscalar, ROB-size limited** | "two instructions dispatched per clock", "ROB size is N", remaining entries in brackets | `HW/HW 1/HWK1_F26_Sol.pdf` P4, p.13 · `Exam 1/midterm1_sol.pdf` Q5, p.14 · `Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q3, p.4 |
| **Speculative scheduling** | Fig. 3.27, Table 3.17 / 3.30, Register-fetch column | `HW/HW 1/HWK1_F26_Sol.pdf` P3(c), p.7 · `Exam 2/Prac24S.pdf` Q4, p.12 · `EE557 - solutions/EE557-HWK2.2F23-sol.pdf` P2, p.3 (= MT1 practice F25 Q3) · `Final/Final.zip` → `Sample_problems_solution.pdf` Q4, p.4 (FIFO issue queues) · Slide 158 |
| **ROB sizing reasoning** | "minimum ROB size", "fetch/decode/issue/commit N per cycle", FU latencies, miss rates | `Exam 1/midterm1_sol.pdf` Q4, p.12 · `Exam 2/MTS24.pdf` Q5, p.13 |
| **Design what-if (conceptual)** | processor parameters (RS counts, ROB entries, pipeline depth), "what would you change" | `Exam 2/MTS24.pdf` Q3, p.7 |
| **RAT concept** | register alias table states | `HW/Past Homeworks/Extra_HW.pdf` P3, p.3 |
