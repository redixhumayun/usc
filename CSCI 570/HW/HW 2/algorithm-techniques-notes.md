# CSCI 570 — Algorithmic Technique Categories (from HW2)

## 1. Two-layer state-space augmentation + Dijkstra
**Used in:** Q10 (single coupon), Q11 (at most one dangerous edge), Q12 (alternate approach)

Pattern: "shortest path subject to using some limited resource at most once." Double every vertex into (unprimed, primed) copies — unprimed = resource unused, primed = resource used.

Two sub-patterns depending on the resource type:
- **Optional-benefit resource** (Q10's coupon): the triggering edge gets *three* versions — stay-unprimed (skip it), transition (use it here, at a modified cost), stay-primed (already used, continue normally at original cost). Any edge can optionally trigger it.
- **Mandatory-trigger resource** (Q11's dangerous edges, Q12's shortcut candidates): the triggering edge gets *only one* version — the one-way unprimed→primed transition. No stay-unprimed version (using it isn't optional if you take that edge), no primed→primed version (can't trigger it twice).

Both end the same way: answer = min(dist to target in layer 0, dist to target in layer 1).

**Correctness always rests on one structural invariant:** no edge ever goes from primed back to unprimed. That's what makes "at most once" hold *topologically*, not just by convention.

## 2. Forward + backward Dijkstra passes with precomputed combination
**Used in:** Q12 (official), Q13 (must visit a or b)

Pattern: "evaluate many candidate routes/waypoints cheaply, without re-running shortest path per candidate."
- Run Dijkstra once from s (forward) → `dist_s[v]` for all v.
- Reverse all edges, run Dijkstra once from t on the reversed graph (backward) → `dist_t[v]` = true distance *to* t from v in the original graph.
- Every candidate (a shortcut edge, a required waypoint) evaluated in O(1): `dist_s[u] + w + dist_t[v]`.

Relies on **optimal substructure**: any path through a fixed point decomposes into two independently-optimal segments, each bounded below by its own shortest-path value, and that bound is achievable by concatenation.

**Relationship to #1:** close cousins — both avoid re-running Dijkstra per candidate. #1 folds everything into *one* Dijkstra call on a bigger (2x) graph; #2 uses *two* calls plus O(1) arithmetic per candidate. Both hit the same asymptotic complexity; either can substitute for the other (confirmed on both Q12 and Q7).

## 3. Greedy algorithms + matching correctness-proof technique
**Used in:** Q1 (battery swaps), Q2 (boat pairing), Q6 (k-clustering)

- **Greedy stays ahead** (induction on a progress measure, e.g. Q1's "position reached after k swaps"): fits problems with a natural sequential/incremental structure where partial progress can be directly compared step-by-step against any competing solution.
- **Exchange argument** (take an arbitrary OPT, swap its choice to match greedy's, show cost doesn't increase, e.g. Q2's heaviest+lightest pairing): fits problems where the solution is a *set or matching*, not inherently ordered — swappability, not timing, is what matters.
- **Cut property / cycle property** (Q6's clustering, also Q7, Q9): MST-specific versions of the exchange argument.
  - Cut property: the minimum-weight edge crossing *any* cut is always MST-safe.
  - Cycle property: the maximum-weight edge on *any* cycle is never in an MST (assuming distinct weights).

**How to pick which proof technique fits:** ask whether the solution is built up over ordered steps with a comparable "progress" metric (→ staying ahead) or is fundamentally a set/pairing compared as a whole (→ exchange argument). Both are usually provable either way with enough contortion, but one is always the natural fit.

## 4. Heap patterns
**Used in:** Q3 (k-way merge), Q4 (k smallest products), Q5 (indexed priority queue)

- **k-way merge**: seed the heap with one entry per sorted list's front element, extract-and-replace-from-same-list. O(N log k) total (N = total elements, k = number of lists).
- **Lazy grid expansion with a visited set** (Q4): seed with just the single best candidate (0,0), expand only the 1-2 "next" neighbors per extraction (not a whole row/column upfront), dedupe with a visited set to avoid pushing the same cell twice. Keeps total work O(k log k), independent of the grid's full dimensions (n, m).
- **Indexed priority queue** (Q5): maintain an auxiliary hash map (jobID → heap index) alongside the heap array. Crucial detail: update the map on **every** swap during bubble-up/bubble-down, not just at insert/extract — this is what makes O(1) `Contains` and O(log n) `DecreasePriority` possible.

## 5. MST-specific edge mechanics
**Used in:** Q7 (MST containing e*), Q8 (subset proof), Q9 (MST after edge removal)

Two equivalent ways to force/replace a specific edge in an MST:
- **Contraction**: merge the edge's two endpoints into one super-node, solve the (now smaller) unconstrained MST problem, re-expand.
- **Build-then-swap**: build the unconstrained MST first, then swap out the max-weight edge on the cycle created by forcing the edge in (Q7), or find the min-weight edge crossing the cut created by removing an edge (Q9) — via BFS/DFS to identify the cut (O(V)), then one linear scan of all edges to find the minimum crossing edge (O(E)).

**Q8's cautionary tale:** individual edges each being "locally MST-valid" (each belongs to *some* MST) does not imply that a tree combining edges from *different* MSTs' tie-breaks is itself globally optimal. Cut/cycle properties are about specific structures (a specific cut, a specific cycle), not a property that transfers freely between edges picked independently.

## 6. Divide-and-conquer counting (merge-sort skeleton)
**Used in:** Q14 (reverse-deadline pairs)

Standard merge-sort recursion, but replace the O(k) merge step with whatever counting logic the problem needs.

**The trick that makes it valid:** divide by *position* (array index) before any sorting happens — so cross-half relative order (i<j) is preserved automatically regardless of how each half gets internally reordered by value during recursive sorting. Only within-half pairs need the original index order preserved, and those are handled correctly by the recursion itself.

**Keeping the merge linear:** a monotonic two-pointer sweep — as the left pointer advances (increasing threshold), the right pointer only ever needs to move forward, never backward/reset. This is what keeps the merge O(k) instead of O(k²), giving the overall O(n log n) via T(n) = 2T(n/2) + O(n).

---

## The throughline

Most of the graph problems in this set (Q7, Q9, Q10, Q11, Q12, Q13) reduce to **"run Dijkstra (or Kruskal's/BFS) once or twice on a cleverly constructed graph"** rather than inventing a new search algorithm. The real design work is in the *construction* — state-space layering, contraction, cut identification — not the shortest-path/MST search itself, which is always just the standard textbook algorithm applied to the right input.
