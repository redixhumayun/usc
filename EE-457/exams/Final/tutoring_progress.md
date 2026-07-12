# EE457 Final Exam Tutoring — Progress Notes

**Exam**: Tue 07/14/26, 8:30-10:30AM. Closed book/notes. Style = HW/lab-like depth, not memorization.
**Source of truth for scope**: `Su26_EE457Final_Peek.pdf` (real exam skeleton, page/point breakdown, no question text) + `Su25EE457Final-Practice.pdf` + `ee457_final_review.pdf` (+ solutions) + `Su20EE457Final-Practice.pdf`.

## Point breakdown (from the Peek doc, 100 pts total)
- Short answer/fill-in-blank incl. ROB — 25 pts
- Tomasulo's Algorithm tracing — 16 pts
- Caching: address breakdown + block/set hit-miss trace — 13 pts
- Cache Coherence / MESI table (3 processors) — 15 pts
- Virtual Memory Multiple Choice — 5 pts
- Virtual Memory Tracing via a given page table — 8 pts
- Cache/TLB full circuit diagram fill-in — 15 pts
- Load/Store Queue & OoO memory disambiguation — 10 pts

## Status: all priority gaps from the last pass are now closed except the diagram fill-in (see below)

## Covered so far (solid, tested via practice problems)
- **Unit 7a Cache**: block addressing (tag/set/word/byte), LRU trace w/ eviction, write-back block ops, plus conceptual round (SRAM vs DRAM tradeoff, Principle of Inclusion definition, associativity cost, Load-Through vs No-Load-Through). Early confusion on block-alignment vs. hex-digit alignment — resolved.
- **Unit 7b Memory**: interleaving timing (narrow/wide/interleaved), N-way L.O.I. bit breakdown, cache Word-field ↔ bank-select bit connection, plus conceptual: why wide memory is impractical (byte-enable/write-granularity scaling, standard-part economics).
- **Unit 7c Coherence (MESI)**: two full traces (3-proc and 2-proc). Solid on E vs S, silent E→M, BusRd/Flush semantics, eviction writeback rules, BusUpgr-from-S. Did NOT yet do a standalone "why" conceptual round (invalidate vs update tradeoffs, false sharing, why MESI's E-state vs plain MSI) — minor remaining gap, low priority.
- **Unit 7d Virtual Memory**: page offset/PPFN sizing, TLB tag/set breakdown, multi-level page table sizing/indexing, binary↔hex VA construction, **plus now**: page-table-based VA→PA tracing (incl. invalid entries) and a 5-question conceptual round (TLB-miss vs page-fault, why multi-level tables, page-size/VPN relationship, dirty vs valid bit, why TLB entries need no word/byte field). Solid.
- **Unit 8 Exceptions**: pipeline stage/cause identification, EPC/Cause mechanics, precise-exception flush timing, program order vs. temporal order (WB-only processing), full fault→handler→eret→refetch lifecycle. Strong.
- **Unit 9a Tomasulo 1**: RST construction, tag-based renaming, RS operand substitution, RAW chains, register-file state mid-flight. Self-corrected two errors here early on (sw mistakenly updating RST; missed tag substitution).
- **Unit 9b Tomasulo 2**: ROB structure/depth formula, dispatch producer-search (Unproduced/Produced/Unfound), 2-bit branch predictor FSM, **plus now**: full Load/Store Queue & memory disambiguation model (SW/LW issue rules, Store Address Buffer contents, bypass counter mechanics and direction of the matches-vs-BC inequality, issue-vs-commit distinction) and ROB flush-depth arithmetic drilled numerically. ROB/speculation "purpose" question (precise exceptions vs memory disambiguation) confirmed correct against the actual Su25 solution key.
- **Unit 9c (Multithreading/Multicore)**: coarse-grained vs fine-grained vs SMT distinctions, per-thread vs shared resources, multicore-vs-hardware-multithreading boundary. Solid after one correction (fine-grained's cost is *utilization*, not "flushing every cycle" — fine-grained switching is actually free/zero-cycle).

## Remaining gap
- **Cache/TLB combined circuit diagram** (15 pts, mirrors Unit 7d slide 39: VA breakdown → TLB → PA w/ byte enables → cache Tag RAM + Data RAM wiring). **Text-based Q&A does not work for this** — student explicitly tried it and it wasn't useful without seeing the actual diagram. If picked up again, needs either a rendered visual (e.g. an Artifact/image) or to be deferred to when student has the actual practice-exam diagram in front of them on paper.

## Tutor calibration notes (see also memory files)
- Student is strong; skip warmups, start at exam difficulty.
- Probe wrong answers at most twice, then state the correct answer.
- Watch for recurring slip patterns: decimal/hex mixups in arithmetic; bit-field boundary errors when hand-building binary addresses (needs very explicit field-by-field construction); occasionally states an inequality/direction backwards on first pass (e.g. matches-vs-bypass-counter comparison, ROB depth arithmetic with wrong pointer value) but self-corrects fast once flagged.
- Student actively questions the *mechanism* behind rules rather than accepting them at face value (e.g. pushed hard on why SAB stores addresses not data, why bypass counters can't go negative in normal operation) — respond with the underlying reasoning, not just the rule; this style of question-asking is productive and should be encouraged/matched, not rushed past.
- Diagram-based/circuit-labeling questions do not work in plain text chat for this student — needs a visual medium.
