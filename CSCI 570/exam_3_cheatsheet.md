## Complexity Classes

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.62]
  \draw[thick] (0,0) ellipse (3.1 and 1.5);
  \draw[thick] (-1.3,0) circle (1.0);
  \draw[thick] (2.0,0) ellipse (0.9 and 0.6);
  \draw[thick,dashed] (2.5,-0.5) rectangle (4.3,0.5);
  \node[font=\tiny] at (0,1.7) {NP};
  \node[font=\tiny] at (-1.3,0) {P};
  \node[font=\tiny] at (1.5,0) {NPC};
  \node[font=\tiny] at (3.6,0.75) {NP-hard};
\end{tikzpicture}
\end{center}
```

- **P**: solvable in poly time. **NP**: efficiently *certifiable* (not necessarily solvable).
- **NP-complete (NPC)**: in NP, and every problem in NP reduces to it -- the "hardest" problems *inside* NP.
- **NP-hard**: at least as hard as NPC, but *not required to be in NP itself* (e.g. general TSP optimization, Halting Problem).
- $P\subseteq NP$ always. $P\overset{?}{=}NP$ is open.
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

- **3-SAT**: k clauses, exactly 3 literals each, over n vars -- satisfying assignment?
- **Independent Set**: $S\subseteq V$, no two adjacent, $|S|\ge k$?
- **Vertex Cover**: $S\subseteq V$, every edge has an endpoint in S, $|S|\le k$?
- **Set Cover**: universe U, sets $S_1..S_m$, $\le k$ sets whose union $=U$?
- **Set Packing**: $\ge k$ **pairwise disjoint** sets from $S_1..S_m$? (opposite "shape" from Set Cover -- disjointness, not union-coverage.)
- **Hamiltonian Cycle/Path**: simple cycle/path visiting every vertex exactly once?
- **TSP (decision)**: tour of cost $\le D$?
- Also fair game (already covered pre-lecture): 0-1 Knapsack, Subset Sum decision versions.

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

**5. Target needs new gadget vertices to force/fix a property $\to$ isolated fixed-cost gadget.** Watch for the "arbitrary construction choice changes the answer" bug here specifically.
  - Parity-fixing triangle gadget (VC $\to$ Even-Degree VC): handshake lemma $\Rightarrow$ \#odd-degree vertices is even; pair them arbitrarily; for pair $(u_i,v_i)$ add $w_i,a_i,b_i$ + edges $u_iw_i, w_iv_i, w_ia_i, w_ib_i, a_ib_i$ (triangle on $\{w_i,a_i,b_i\}$, **not just a path**). $k'=k+2p$. The triangle's edges can't be covered by anything outside $\{w_i,a_i,b_i\}$, so it forces $\ge2$ new vertices *regardless of* whether $u_i,v_i$ are separately needed elsewhere -- a plain path gadget instead lets a min cover that happens to include both $u_i,v_i$ "buy the gadget for free," which is pairing-dependent and breaks the reduction.

## Hamiltonian Cycle (HC) & TSP

- **HC**: does G have a simple cycle visiting every vertex exactly once? Certificate: ordered vertex list; certifier checks all present once, consecutive pairs (+wraparound) are edges.
- **HC is NP-complete**: reduce from VC, via a per-edge gadget so a Hamiltonian cycle in the constructed graph corresponds exactly to a valid vertex cover choice in G.
- **TSP**: order all cities minimizing total tour cost (optimization); decision version asks for tour cost $\le D$.
- **TSP is NP-complete**: reduce from HC -- complete graph on same vertices, cost 1 on real G-edges, cost 2 otherwise, $D=|V|$. HC exists $\iff$ tour of cost $\le|V|$ exists.

## Exam Traps

- **Certificate = input**: it's extra info *beyond* the input, not a restatement of it.
- **Backwards direction**: reduce FROM known-NPC TO target; label which instance is "given" vs. "constructed" carefully.
- **Identity reduction**: can't reuse the same instance with a relabeled threshold unless the structural iff genuinely holds -- check small cases.
- **Exactly vs at most**: decision versions use $\le k/\ge k$ unless the problem explicitly says "exactly."
