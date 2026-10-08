# Exam 2 — Question-Type Lookup

PDF page = page where the question starts. "=" means the same question appears in another file.

# Part 1 — Branch Prediction

| Type | Recognize by | Method (one line) | Where |
|---|---|---|---|
| **Static prediction: penalty + EPI** (numeric) | hint bit, stats table (fraction taken, success rates), EPI | 2×2 penalty grid (T/T, mispredict, NT/NT) → Σ fraction × penalty; EPI = S + b·S·penalty | `EE557 - solutions/Midterm1-Sol.pdf` Q2 p.4<br>= `Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q2 p.3<br>`Exam 1/midterm1_sol.pdf` Q1(c) p.3 |
| **Static prediction: symbolic f / X** | "fraction f … good choice", "success rate X as a function of f", relative EPI of 3 schemes | penalty grid → compare averages, solve for f / X; relative EPI = 1 + b·penalty | `HW/Past Homeworks/HWK1_F25_sol.pdf` P5 p.11 (7-stage)<br>= `EE557 - solutions/HWK2.1F23Sol.pdf` P1 p.1<br>Book Ex 3.7 p.169 (5-stage) |
| **Branch statistics from a trace** | basic-block numbers, execution trace, "% taken", cycles for the trace | outcome = next BB (fall-through N / target T) → stats → avg penalty → IC + stalls + drain | `HW/Past Homeworks/HWK1_F25_sol.pdf` P2 p.3<br>Book Ex 3.19 p.180 |
| **Flush / delay-slot counting** | static pipeline loop timing, "IF and ID flushed", "delay slot" | taken branch (predicted NT) adds flushed stages; delay slot adds a NOP | `HW/HW 0/HWK0_F25_sol.pdf` P4 p.6<br>= `EE557 - solutions/HWK1F23Sol.pdf` P3 p.4<br>`EE557 - solutions/Midterm1-Sol.pdf` Q6(e) p.16<br>`Exam 2/MTS24.pdf` Q4 p.9 |
| **1-bit / global g / combined** | "if (x is …)", list of x values, 1-bit g, selector | taken = condition false; 1-bit = last outcome; g picks table; selector switches when current wrong & other right | `HW/HW 1/HWK1_F26_Sol.pdf` P5 p.18<br>= `HW/Past Homeworks/HWK1_F25_sol.pdf` P1 p.1<br>`Exam 1/EE557F25_Midterm1Sol.pdf` Q3B p.12<br>= `EE557 - solutions/HWK2.1F23Sol.pdf` P2 p.3 |
| **Perceptron** | weights w5…w0, θ, hash | x = ±1, y = w0 + Σwᵢxᵢ; train if wrong or \|y\| ≤ θ | `Exam 1/EE557F25_Midterm1Sol.pdf` Q3A p.8<br>`Exam 1/midterm1_sol.pdf` Q3 p.6<br>`EE557 - solutions/Midterm1-Sol.pdf` Q4 p.9 |
| **TAGE** | T0 bimodal + T1–T4 (ctr/tag/u), ghist, FH₂/FH₃ | fold per table → index/tag → provider = longest hit → update provider; allocate longer on mispredict | `HW/HW 1/HWK1_F26_Sol.pdf` P1 p.1<br>= `HW/Past Homeworks/HWK1_F25_sol.pdf` Q3 p.4<br>`EE557 - solutions/Quiz2_sol.pdf` p.1<br>`Exam 2/MTS24.pdf` Q6 p.15 |
| **BTB** | PC index/tag fields, branch sequence with targets | hit = valid & tag match; insert taken only; invalidate on NT hit | `HW/HW 1/HWK1_F26_Sol.pdf` P2 p.5 |
| **Conceptual / MCQ** | bimodal vs BTB vs RAS, direct/indirect branches | — | `Final/Final.zip` → `Sample_problems_solution.pdf` Q5 p.5<br>Slides 105–125 |

# Part 2 — Tomasulo / Out-of-Order

| Type | Recognize by | Where |
|---|---|---|
| **No speculation** | Fig. 3.15, no Retire column | `HW/HW 1/HWK1_F26_Sol.pdf` P3(a) p.7<br>`EE557 - solutions/Midterm1-Sol.pdf` Q5 p.13<br>`EE557 - solutions/HWK1F23Sol.pdf` P6 p.10<br>`HW/HW 0/HWK0_F25_sol.pdf` P7 p.15<br>`HW/HW 0/HWK0_F26_sol.pdf` P5 p.9<br>Slide 103 |
| **Speculative + ROB** | Fig. 3.23, Retire column | `HW/HW 1/HWK1_F26_Sol.pdf` P3(b) p.7<br>`Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q5 p.7<br>= `Exam 2/MTF23 2.pdf` Q1 p.2<br>= `Exam 2/midterm2_sol.pdf` Q1 p.2<br>= `Exam 2/MTSS24.pdf` Q3 p.5<br>`Exam 2/Midterm2.pdf` Q1 p.2<br>Slide 149 |
| **Branch misprediction / flush** | prediction ≠ outcome, flush at ROB head | `Exam 1/EE557F25_Midterm1Sol.pdf` Q5 p.16<br>`EE557 - solutions/EE557-HWK2.2F23-sol.pdf` P1 p.1<br>`HW/Past Homeworks/HWK1_F25_sol.pdf` P4 p.8 |
| **Superscalar, ROB-limited** | 2 dispatched per clock, ROB size N, (entries left) | `HW/HW 1/HWK1_F26_Sol.pdf` P4 p.13<br>`Exam 1/midterm1_sol.pdf` Q5 p.14<br>`Exam 1/Midterm1_Practice_Problems_F25_sol.pdf` Q3 p.4 |
| **Speculative scheduling** | Fig. 3.27, Register-fetch column | `HW/HW 1/HWK1_F26_Sol.pdf` P3(c) p.7<br>`Exam 2/Prac24S.pdf` Q4 p.12<br>`EE557 - solutions/EE557-HWK2.2F23-sol.pdf` P2 p.3<br>`Final/Final.zip` → `Sample_problems_solution.pdf` Q4 p.4<br>Slide 158 |
| **ROB sizing** | "minimum ROB size", N-wide, FU latencies / miss rates | `Exam 1/midterm1_sol.pdf` Q4 p.12<br>`Exam 2/MTS24.pdf` Q5 p.13 |
| **Design what-if** | processor parameters (RS, ROB, depth) | `Exam 2/MTS24.pdf` Q3 p.7 |
| **RAT concept** | register alias table states | `HW/Past Homeworks/Extra_HW.pdf` P3 p.3 |

# Rules this semester (override past keys)

| Rule | Value |
|---|---|
| **Store → cache** (TA rule) | cache = max(store exec complete + 1, **previous instr retire + 1**); store retire = cache + 1. Past keys often use same-cycle — don't copy that |
| **Stores** | no CDB; S.D-A gets no ROB entry (one ROB entry per store); completed store waits in the store queue, not at issue |
| **Dependent issue** (Tomasulo / spec. Tomasulo) | issue = producer CDB + 1 |
| **Speculative scheduling** | consumer exec start = producer CDB cycle (= exec complete + 1; load: cache + 1); issue = exec start − 2 |
| **Freed ROB entry** | use what the problem states; if silent, state an assumption (HW1 P4: same cycle; `midterm1_sol` Q5 key: next cycle) |
| **Defaults if unstated** | 1 dispatch/cycle (unless superscalar) · 1 issue per queue per cycle (int / mem / FP) · 1 CDB · 1 retire/cycle · FP unit pipelined · int, AGU, cache = 1 cycle |
