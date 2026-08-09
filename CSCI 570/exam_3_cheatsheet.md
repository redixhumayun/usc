## Graph Basics

- **Complete graph**: every pair of vertices is connected by an edge.
- **Subgraph**: a graph formed from a subset of a larger graph's vertices and edges.
- **Dense graph**: a graph whose edge count is close to the maximum possible (close to a complete graph).
- **Edge count of a complete graph on n vertices** $=n(n-1)/2$: each of the n vertices has degree $n-1$; summing degrees over all vertices counts every edge twice (once from each endpoint), so divide by 2.
- **Bridge**: an edge whose removal disconnects the graph (increases the number of connected components). A bridge can never be part of any cycle -- a cycle needs an alternate path between its two endpoints, and removing a bridge eliminates the only path between the two sides it connects.

## Complexity Classes

![](np_hard_diagram.png){width=95%}

- **P**: solvable in poly time.
- **NP**: efficiently *certifiable* (not necessarily solvable). "In NP" only ever means efficiently verifiable -- it says nothing about difficulty. $P\subseteq NP$ always, so every P problem is trivially in NP too.
- **NP-complete (NPC)**: in NP, and every problem in NP reduces to it -- the "hardest" problems *inside* NP.
- **NP-hard**: at least as hard as NPC, but *not required to be in NP itself* (e.g. general TSP optimization, Halting Problem).
- **NPC = NP-hard $\cap$ NP.** Not every NP-hard *decision* problem is NP-complete -- Halting Problem is a decision problem and is NP-hard, but isn't in NP (undecidable), so it's NP-hard without being NP-complete.
- **Decision vs optimization**: NP and NP-complete are defined only over *decision* problems (yes/no). The *optimization* version (e.g. "find the max clique") isn't a decision problem, so it's not "in NP" or "NP-complete" -- it's **NP-hard** (at least as hard as the decision version, since comparing its optimal value to k solves the decision version).
- $P\subseteq NP$ always. $P\overset{?}{=}NP$ is open.
- **What P=NP would actually mean**: NPC collapses into P (since NPC$\subseteq$NP), so NP collapses into P too (everything in NP reduces to an NPC problem, now poly-solvable) -- i.e. $P=NP=NPC$. This does **not** touch NP-hard problems that sit outside NP (e.g. Halting Problem) -- those stay unsolved for a separate reason (undecidability), unaffected by the P vs NP question.
- **NP-intermediate** (believed in NP, not proven NPC, no known poly algorithm): Graph Isomorphism, Integer Factoring.
- **Undecidable** (harder than NP-hard, no algorithm at all): Halting Problem.

## Certificates & NP

- **NP** = decision problems with an **efficient certifier**: poly-*length* certificate + poly-*time* certifier.
- **Certificate = extra info beyond the input** (exam trap: don't restate the input as the certificate -- it's what a prover hands you *in addition to* G, k, etc. to verify a YES quickly).
- Certifier checks: certificate is well-formed (right size, elements belong to input), and it actually satisfies the YES condition.

## Polynomial-Time Reductions

- $Y\le_p X$: Y solvable using poly \#steps **+** poly \#calls to a black box solving X.
- If $Y\le_p X$ and X solvable in poly time $\Rightarrow$ Y solvable in poly time.
- **Contrapositive** (what we actually use): if $Y\le_p X$ and Y is NP-hard $\Rightarrow$ X is NP-hard.
- **Transitivity**: $Z\le_p Y,\ Y\le_p X\ \Rightarrow\ Z\le_p X$.

## Proving X is NP-Complete (3 steps)

1. **$X\in NP$**: state certificate, state certifier, argue poly time.
2. **Choose known-NPC problem Y** (pick the one whose "shape" matches X -- see shape-matching section below).
3. **Show $Y\le_p X$**: construct instance of X from instance of Y (poly time), then prove the **iff** in both directions:
   - ($\Rightarrow$) Y-instance is YES $\Rightarrow$ constructed X-instance is YES.
   - ($\Leftarrow$) constructed X-instance is YES $\Rightarrow$ Y-instance is YES.
   - Direction labels are arbitrary -- both must be proven as **direct implications from a YES instance**, not contrapositives.

## Base NP-Complete Problems

- **SAT (general)**: a boolean formula in CNF, clauses of *arbitrary* length, over n variables -- does a truth assignment exist that satisfies every clause simultaneously? (No k/threshold parameter.)
- **3-SAT**: same as general SAT but every clause has exactly 3 literals. (No k/threshold parameter.)
- **Independent Set**: a graph G -- does a set of vertices $S\subseteq V$ exist, $|S|\ge k$, such that no two vertices in S share an edge (S is mutually non-adjacent)?
- **Vertex Cover**: a graph G -- does a set of vertices $S\subseteq V$ exist, $|S|\le k$, such that every edge has at least one endpoint in S (S "touches" every edge)?
- **Set Cover**: a universe U and subsets $S_1,\ldots,S_m$ of U -- can at most k of these subsets be chosen so their union equals all of U (every element covered)?
- **Set Packing**: a universe U and subsets $S_1,\ldots,S_m$ of U -- can at least k of these subsets be chosen so they're **pairwise disjoint** (no two chosen subsets share an element)? (Opposite "shape" from Set Cover -- disjointness, not union-coverage.)
- **Hamiltonian Cycle/Path**: a graph G -- does a simple cycle/path visiting every vertex exactly once exist? (Cycle additionally closes back to the start via an edge; Path doesn't need to. No k/threshold parameter.)
- **TSP (decision)**: a complete graph with a cost on every edge, and a bound D -- does a tour visiting every vertex exactly once, total cost $\le D$, exist?
- Also fair game (already covered pre-lecture): **0-1 Knapsack** -- items with weight/value and a capacity -- can a subset be chosen with total weight $\le$ capacity and total value $\ge$ target? **Subset Sum** -- a set of integers and target T -- does a subset summing to exactly T exist?

## Picking the Reduction Source (Shape Matching)

Match the target problem's "shape" to narrow candidates fast -- this is more than half the battle before any construction work starts.

- **Covering**: a small/cheap set must *touch* every constraint (edge, element). $\to$ VC, Set Cover. Cue words: "every edge/element has at least one," "cover."
- **Avoiding-overlap / packing**: maximize a set with *no* internal conflicts. $\to$ Independent Set, Set Packing. Cue words: "no two conflict," "disjoint," "pairwise."
- **Path/cycle existence**: visiting order matters, not just membership. $\to$ Hamiltonian Cycle/Path, TSP. Cue words: "visit every," "tour," "route."
- **Clause-satisfaction**: boolean formula, satisfying (or threshold-satisfying) assignment. $\to$ 3-SAT and variants. Cue words: "assignment," "clauses," "literals."
- **Dense-subset / extremal-subgraph**: a subset achieving a density/edge-count target. $\to$ Clique, Dense Subgraph. Cue words: "at least m edges among k vertices," "fully connected."

## Independent Set vs Vertex Cover

- **Fact**: S is an independent set in $G$ $\iff$ $V-S$ is a vertex cover in $G$.
- Proof: for any edge $(u,v)$, exactly 3 valid placements across $S,V-S$ (never both in S) -- case-check each.
- Gives both directions for free: $\text{IS}\le_p\text{VC}$ (ask box "VC of size $\le n-k$?") and $\text{VC}\le_p\text{IS}$ (ask box "IS of size $\ge n-k$?").
- **IS closure**: "downward closed" -- if an IS of size $\ge k$ exists, removing elements still gives valid IS's of every size down to 0, including $k-1$.
- **VC closure**: "upward closed" (opposite direction) -- if a VC of size $k$ exists, adding more vertices only helps cover more, so VCs of size $k+1,k+2,...$ also exist.
- **IS inapproximability**: finding *any* $\frac{1}{n^{1-\epsilon}}$-approximation for max IS (any $\epsilon>0$, n = \#nodes) would prove $P=NP$ -- stronger than "no constant-factor approx," since $\frac{1}{n^{1-\epsilon}}\to0$ as n grows. This is why VC's 2-approx does **not** transfer to IS via the complement, despite the exact-existence duality above.

## Vertex Cover vs Set Cover

- Let universe $=E$, and for each vertex $v$ let $S_v=$ edges incident to $v$ (every edge belongs to exactly 2 sets, one per endpoint -- a restricted family, unlike general Set Cover).
- **VC = special case of Set Cover**: a Vertex Cover of size k = a Set Cover using k of these $S_v$'s (their union hits every edge).

## Independent Set vs Set Packing

- Same setup: universe $=E$, $S_v=$ edges incident to $v$.
- **IS = special case of Set Packing**: an Independent Set of size k = a Set Packing using k of these $S_v$'s (pairwise disjoint $\iff$ their vertices share no edge).

## Hamiltonian Cycle (HC) & TSP

- **HC**: does G have a simple cycle visiting every vertex exactly once? Certificate: ordered vertex list; certifier checks all present once, consecutive pairs (+wraparound) are edges.
- **HC vs HAM-Path**: a Hamiltonian Path just needs to visit every vertex exactly once (start/end can differ, no requirement to close the loop). A Hamiltonian Cycle additionally requires an edge closing the loop back to the start.
- **HC $\Rightarrow$ HAM-Path**: removing any single edge from a Hamiltonian cycle leaves a Hamiltonian path (between that edge's two endpoints) -- a Hamiltonian cycle is a "stronger" structure that always contains a Hamiltonian path, but not vice versa.
- A Hamiltonian cycle on n vertices has **exactly n edges** (one between each consecutive pair, plus the wraparound edge closing the cycle back to the start).
- **HC is NP-complete**: reduce from VC, via a per-edge gadget so a Hamiltonian cycle in the constructed graph corresponds exactly to a valid vertex cover choice in G.
- **TSP**: defined on a **complete graph** (a distance/cost is given between every pair of cities). Order all cities minimizing total tour cost (optimization); decision version asks for tour cost $\le D$.
- **TSP is NP-complete**: reduce from HC -- complete graph on same vertices, cost 1 on real G-edges, cost 2 otherwise, $D=|V|$. HC exists $\iff$ tour of cost $\le|V|$ exists.
- **General TSP inapproximability**: finding any constant-factor $\rho\ge1$ approximation for general TSP would prove $P=NP$.
- **TSP with triangle inequality**: 2-approximation via MST -- build MST, walk it (each edge twice), shortcut repeated vertices using the triangle inequality (cost only decreases). Total cost $\le2\cdot MST\le2\cdot OPT$ (since $MST\le OPT$ -- removing any one tour edge already gives a spanning tree).

## Reduction Technique Library

Organized by the **relationship between source and target**, not by which specific problems were involved -- this is what actually predicts the technique.

**1. Target is basically source with a parameter tweak $\to$ direct/trivial reduction.** No graph transformation needed; the target's own free parameter absorbs the difference.
  - VC $\to$ Partial VC: set $t=|E|$ (target's edge-threshold parameter), same graph, same k.
  - Set Cover $\to$ Redundant Clubs: pure relabeling (universe=people, sets=clubs), no construction at all.

**2. Same object type, exploit a structural duality $\to$ bijective transform.** Fixed rule, no new gadget vertices.
  - Clique $\Leftrightarrow$ IS: flip every edge, $G'=\bar G$. S clique in $G$ $\iff$ S independent set in $G'$.
  - IS $\Leftrightarrow$ VC: $S$ independent $\iff$ $V-S$ a vertex cover (case-check per edge).

**3. Target needs an exact/ceiling numeric threshold $\to$ padding or max-achievable trick.**
  - "Max achievable = target" (Clique $\to$ Dense/Max-Edges Subgraph): set $m=k(k-1)/2$, the max possible edges on k vertices. "$\ge m$" collapses to "exactly complete."
  - Rigid $\pm$ padding pairs (SAT $\to$ SAT$'$; 3-SAT $\to$ 3-Sat($\alpha$)): fresh-variable clause pairs like $(A),(\lnot A)$ always contribute exactly 1 satisfied clause **regardless of assignment** -- a fixed, non-adjustable count, used to shift an "exactly $m-2$" or "$\ge\alpha k$" target to align with "all original clauses satisfied."

**4. Target's object type is fundamentally different $\to$ cross-domain encoding.** Map vertices/edges to variables/clauses/time-slots/weights.
  - Interval/time-slot encoding (IS $\to$ Course Scheduling): one globally unique time slot per edge $(u,v)$; course v's schedule = slots of all edges incident to v. Two courses overlap $\iff$ their vertices are adjacent.
  - Edge-to-clause encoding, monotone SAT (VC $\to$ Min-3-SAT): one variable per vertex; one clause $(u\lor v\lor v)$ per edge (repeat a literal to pad to exactly 3 -- padding by repetition never changes what a clause satisfies).
  - Uniform weight + special-vertex adjustment (HC $\to$ Zero-Weight-Cycle): all directed edges weight 1, except edges *leaving* one designated vertex $s$, weighted $-(n-1)$. Only a simple cycle using exactly $n$ edges (i.e. Hamiltonian) can sum to exactly 0.

## Exam Traps

- **Certificate = input**: it's extra info *beyond* the input, not a restatement of it.
- **Backwards direction**: reduce FROM known-NPC TO target; label which instance is "given" vs. "constructed" carefully.
- **Identity reduction**: can't reuse the same instance with a relabeled threshold unless the structural iff genuinely holds -- check small cases.
- **Exactly vs at most**: decision versions use $\le k/\ge k$ unless the problem explicitly says "exactly."

## Approximation Algorithms

- **$\rho$-approximation**: algorithm ALG guarantees $ALG/OPT\le\rho$ (minimization) or $OPT/ALG\le\rho$ (maximization), for every instance.
- **Sandwich technique**: to prove a $\rho$-approximation, find a simple lower bound $L\le OPT$ (often just a basic combinatorial fact), then show $ALG\le\rho\cdot L$ directly.
- **Paired greedy choice technique**: when a greedy algorithm makes a sequence of binary choices where the two options' contributions sum to a fixed total at each step, picking the better option each time guarantees $\ge$half that step's total; summing across all steps gives a global $\ge$half-of-everything bound.

## Linear Programming

- **Standard form**: $Ax\le b$, maximize $c^Tx$, all variables non-negative, all constraints $\le$.
- **LP vs IP vs MIP vs Nonlinear Programming**:
  - LP = continuous variables.
  - Integer Programming = discrete/integer variables.
  - Mixed Integer Programming = both continuous and discrete.
  - Nonlinear Programming = nonlinear constraints or objective.
- LP is solvable in polynomial time (since 1979) -- Simplex has exponential worst-case but is normally polynomial in practice.
- **General pattern**:
  - Identify the actual decision variables (usually "how much of X to produce/order/assign").
  - Keep given data (costs, capacities, rates) as constants embedded in the objective/constraints, not as variables.
  - Write the objective as a linear combination of the decision variables.
  - Translate each requirement sentence into one constraint using those same variables.
  - **Always state decision variables are non-negative, explicitly**: e.g. $x\ge0,\ y\ge0$.

## Integer Linear Programming

- ILP = LP + at least one variable restricted to integers (often binary).
- **Unlike LP, ILP is hard**: ILP's decision version is NP-complete (e.g. binary ILP); the optimization version is NP-hard (not in NP, since it's not a decision problem). The integer/binary restriction is exactly what breaks LP's polynomial-time solvability.
- **General pattern**:
  - Same process as LP.
  - Most common structure: a **binary membership variable per element** (one variable per vertex/item/pair, 1 if included in the chosen set, 0 otherwise).
  - Build the objective and constraints around summing these indicators.
  - **Always state decision variables' integer domain, explicitly**: e.g. $x\in\{0,1\}$.
