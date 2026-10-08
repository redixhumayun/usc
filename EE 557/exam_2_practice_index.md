# Exam 2 Practice Index — Tomasulo & Branch Prediction

Paths are relative to the `EE 557` folder. Almost every file has its solution embedded — ask for the question to be reprinted without the solution before opening.

## Tomasulo / Out-of-Order

| File | Question | Status |
|---|---|---|
| `Exam 1/midterm1_sol.pdf` | Q4 Tomasulo — ROB sizing (16 pts) | ✅ done |
| `Exam 2/Prac24S.pdf` | Q4 Tomasulo w/ speculative scheduling (10) | ✅ done |
| `Exam 2/Midterm2.pdf` | Q1 Tomasulo w/ ROB (Y = Y×X + Z) | ✅ reprinted & discussed |
| `HW/Past Homeworks/Midterm1_Practice_Problems_F25_sol.pdf` | Q3 speculative scheduling, 2-wide | ✅ discussed |
| `Midterm1_Practice` Q5, `EE557 - solutions/Midterm2-Sol.pdf`, `Exam 2/MTF23 2.pdf`, `Exam 2/midterm2_sol.pdf`, `Exam 2/Midterm 2.pdf` | Q1/Q5 Tomasulo w/ ROB | ✅ done (all the same code) |
| `Exam 1/midterm1_sol.pdf` | Q5 Tomasulo w/ speculative execution + HW limitation (20 pts) | 🔶 key reviewed; not solved independently |
| `Exam 1/EE557F25_Midterm1Sol.pdf` | Q5 Tomasulo with branch misprediction (20) | new |
| `Exam 2/MTS24.pdf` | Q3 Tomasulo (10), Q5 Tomasulo (16) | new |
| `Exam 2/MTSS24.pdf` | Q3 Tomasulo w/ ROB (10) | ✅ same code as MT1 practice Q5 (done) |
| `EE557 - solutions/Midterm1-Sol.pdf` | Q5 Tomasulo, no speculation (20) | new |
| `EE557 - solutions/HWK1F23Sol.pdf` | P6 Tomasulo (20) | new |
| `EE557 - solutions/EE557-HWK2.2F23-sol.pdf` | P1 Branch misprediction w/ Tomasulo (30), P2 Tomasulo (20) | new |
| `HW/Past Homeworks/HWK1_F25_sol.pdf` | P4 Branch misprediction w/ Tomasulo (30) | new |
| `Final/Final.zip` → `Sample_problems.pdf` | Q4 Tomasulo (FIFO issue-queue variant) | new — key is separate (`Sample_problems_solution.pdf`) |

## Branch Prediction / Statistics

| File | Question | Status |
|---|---|---|
| `EE557 - solutions/Quiz2_sol.pdf` | TAGE (different values from HW1) | ✅ done |
| `Exam 1/midterm1_sol.pdf` | Q3 Perceptron predictor (20) | ✅ done |
| `Exam 1/EE557F25_Midterm1Sol.pdf` | Q3 Part A Perceptron (8) | ✅ done |
| `Exam 1/EE557F25_Midterm1Sol.pdf` | Q3 Part B 1-bit / global-history / combined predictor, 3 branches (12) | ✅ done |
| `HW/Past Homeworks/HWK1_F25_sol.pdf` | Q3 TAGE | ✅ identical to HW1 F26 Problem 1 |
| `HW/Past Homeworks/HWK1_F25_sol.pdf` | P2 Branch execution statistics (book 3.19) | ✅ done (branch statistics) |
| `EE557 - solutions/Midterm1-Sol.pdf` | Q2 Branch analysis — hint-bit static prediction, penalty + EPI (20) | ✅ done (branch statistics) |
| `EE557 - solutions/Midterm1-Sol.pdf` | Q4 Perceptron predictor (20) | new |
| `Exam 2/MTS24.pdf` | Q6 Branch prediction — TAGE, different values (20) | new |
| `EE557 - solutions/HWK2.1F23Sol.pdf` | P1 Static branch prediction | ✅ done — same problem as `HWK1_F25` P5 (book 3.7 on 7-stage superpipeline) |
| `EE557 - solutions/HWK2.1F23Sol.pdf` | P2 Dynamic branch prediction | ✅ same as `EE557F25_Midterm1Sol` Q3 Part B |
| `HW/Past Homeworks/HWK1_F25_sol.pdf` | P1 Branch predictor (book 3.16 variant) | ✅ identical to HW1 F26 Problem 5 |
| `HW/Past Homeworks/HWK1_F25_sol.pdf` | P5 Static branch prediction — book 3.7 on 7-stage superpipeline (20) | ✅ done — same as `HWK2.1F23` P1 |
| `Final/Final.zip` → `Sample_problems.pdf` | Q5 Branch predictor | new — key is separate |

## Suggested next
1. `Exam 1/EE557F25_Midterm1Sol.pdf` Q5 — Tomasulo with branch misprediction
2. `Exam 2/MTS24.pdf` Q5 Tomasulo, Q6 Branch prediction
3. `EE557 - solutions/Midterm1-Sol.pdf` Q4 — perceptron

## Known key quirks
- `Exam 1/midterm1_sol.pdf` Q5: printed key uses retire + 1 for freed ROB entries (handwritten edits switch to same-cycle); a few 1-cycle rows wrongly show 2-cycle exec (table 1 rows 18, 21, 22; table 2 row 22).
- `Exam 1/midterm1_sol.pdf` Q3(c): key gives new ghist as 010011 (copied from part b); correct is 010010.
- `Exam 2/Midterm2.pdf` Q1 and `Exam 2/Prac24S.pdf` Q4: keys let a store hit cache in the same cycle the prior instruction retires — TA rule this semester is prior retire + 1.
