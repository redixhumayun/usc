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
- Chain built in lecture: $\text{3-SAT}\le_p \text{IS}\le_p \text{VC}\le_p \text{Set Cover}$ -- any of these (or anything later shown NPC) is fair game as the "known" problem in a new proof.

## Proving X is NP-Complete (3 steps)

1. **$X\in NP$**: state certificate, state certifier, argue poly time.
2. **Choose known-NPC problem Y** (pick the one whose "shape" matches X -- see traps below).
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

## Independent Set vs Vertex Cover

- **Fact**: S is an independent set in $G$ $\iff$ $V-S$ is a vertex cover in $G$.
- Proof: for any edge $(u,v)$, exactly 3 valid placements across $S,V-S$ (never both in S) -- case-check each.
- Gives both directions for free: $\text{IS}\le_p\text{VC}$ (ask box "VC of size $\le n-k$?") and $\text{VC}\le_p\text{IS}$ (ask box "IS of size $\ge n-k$?").

## Reduction Pattern Library

- **Complement-graph trick** (Clique $\Leftrightarrow$ IS): flip every edge, $G'=\bar G$. S clique in $G$ $\iff$ S independent set in $G'$.
- **"Max achievable = target" trick** (Clique $\to$ Dense/Max-Edges Subgraph): set $m=k(k-1)/2$ (max possible edges on k vertices). "$\ge m$ edges" collapses to "exactly complete" since m is already the ceiling -- forces the subset to be a clique.
- **Direct/trivial reduction** (VC $\to$ Partial VC via $t=|E|$; Set Cover $\to$ Redundant Clubs via pure relabeling): when the target problem's own parameters can be set (without touching the graph) so it *literally becomes* the source problem.
- **Interval/time-slot encoding** (IS $\to$ Course Scheduling): one globally unique time slot per edge $(u,v)$; course v's schedule = slots of all edges incident to v. Two courses overlap $\iff$ their vertices are adjacent.
- **Parity-fixing triangle gadget** (VC $\to$ Even-Degree VC): handshake lemma $\Rightarrow$ \#odd-degree vertices is even; pair them arbitrarily; for pair $(u_i,v_i)$ add $w_i,a_i,b_i$ + edges $u_iw_i, w_iv_i, w_ia_i, w_ib_i, a_ib_i$ (triangle on $\{w_i,a_i,b_i\}$, **not just a path**). $k'=k+2p$. Triangle forces $\ge2$ new vertices *regardless of* whether $u_i,v_i$ are separately needed -- avoids the "arbitrary pairing changes the answer" bug (a plain path gadget lets a min cover that happens to include both $u_i,v_i$ "buy the gadget for free," which is pairing-dependent and breaks the reduction).
- **Edge-to-clause encoding, monotone SAT** (VC $\to$ Min-3-SAT): one variable per vertex; one clause $(u\lor v\lor v)$ per edge (repeat a literal to pad to exactly 3 -- doesn't change satisfiability). $k'=k$.
- **Rigid $\pm$ padding pairs** (SAT $\to$ SAT$'$; 3-SAT $\to$ 3-Sat($\alpha$)): fresh-variable clause pairs like $(A),(\lnot A)$ always contribute exactly 1 satisfied clause **regardless of assignment** -- a fixed, non-adjustable count. Use enough such pairs to shift the "exactly $m-2$" or "$\ge\alpha k$" target to align precisely with "all original clauses satisfied."
- **Uniform weight + special-vertex adjustment** (HC $\to$ Zero-Weight-Cycle): all directed edges weight 1, except edges *leaving* one designated vertex $s$, weighted $-(n-1)$. Only a simple cycle using exactly $n$ edges (i.e. Hamiltonian) can sum to exactly 0.
- **Literal repetition** (general, any clause-based reduction): padding a clause by repeating an existing literal never changes what satisfies it.

## Hamiltonian Cycle (HC) NP-Completeness

- **Certificate**: ordered list of vertices. **Certifier**: all vertices present exactly once, consecutive pairs (incl. wraparound) are edges.
- Reduce from VC: gadget $W_{uv}$ per edge of G (ladder-shaped, 12 nodes, only 3 ways to traverse fully -- corresponding to the 3 ways an edge can be covered by $S,V{-}S$ combos), selector vertices $s_1..s_k$ connect to gadget entry/exit points. G has VC of size $k$ $\iff$ G' has a Hamiltonian Cycle.

## TSP

- **Optimization**: order n cities minimizing $\sum d(v_{i_j},v_{i_{j+1}}) + d(v_{i_n},v_{i_1})$.
- **Decision version**: tour of cost $\le D$?
- **NP-complete**: reduce from HC. $G'$ = complete graph on same vertices; edges in $G$ cost 1, edges not in $G$ cost 2; $D=|V|$. HC in $G$ $\iff$ tour of cost $\le|V|$ in $G'$.
- **2-approximation** (triangle inequality holds): build MST of G, walk it doubling every edge (cost $=2\cdot\text{MST}$), shortcut past repeated nodes (triangle ineq. $\Rightarrow$ shortcutting never increases cost). Since $\text{OPT}\ge\text{MST}$, approx tour $\le2\cdot\text{OPT}$.
- **General TSP (no triangle ineq.) is inapproximable**: if $P\ne NP$, no poly-time $\rho$-approximation exists for any constant $\rho\ge1$. Proof: assume one exists; build $G'$ from an HC instance with real edges cost 1, non-edges cost $\rho|V|+1$; run the approximation on $G'$ -- HC exists in $G$ $\iff$ approx tour cost $\le\rho|V|$, solving HC in poly time, contradiction.

## Exam Traps

- **Certificate = input**: it's extra info *beyond* the input, not a restatement of it.
- **Backwards direction**: reduce FROM known-NPC TO target; label which instance is "given" vs. "constructed" carefully.
- **Identity reduction**: can't reuse the same instance with a relabeled threshold unless the structural iff genuinely holds -- check small cases.
- **Exactly vs at most**: decision versions use $\le k/\ge k$ unless the problem explicitly says "exactly."
- **"Arbitrary" choices**: any unconstrained construction choice (pairing, labeling) must be shown *not* to change the answer -- verify with a concrete adversarial example, not intuition.
- **"Not extra cost" hand-wave**: a gadget cost that varies with outside factors isn't a valid size bound -- isolate the gadget's structure so its min-cover cost is fixed, independent of anything outside it.

- **Picking the reduction source fast**: match the "shape." Covering (VC, Set Cover) vs. avoiding-overlap (IS, Set Packing) vs. path/cycle (HC, TSP) vs. clause-satisfaction (3-SAT) vs. dense-subset (Clique) rule out most candidates in one pass.
- A problem you just proved NPC is immediately fair game as the "known" problem for the next one -- no need to re-derive from 3-SAT each time.
