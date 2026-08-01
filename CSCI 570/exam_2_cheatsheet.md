## DP General Efficiency Rule

- Subproblem index = **count** of items/elements $\Rightarrow$ polynomial (independent of any input values).
- Subproblem index = **numeric magnitude** (capacity, budget, target sum) $\Rightarrow$ pseudo-polynomial (runtime depends on the *value*, not $\log$ of it). Check each dimension of the table separately -- a table can be poly in one dimension and pseudo-poly in another.

## DP Problem Patterns

- **Simple prefix DP** (include/skip choice). Subproblem: $OPT(i)=$ best value using elements $\{1..i\}$.
  - *House Robber*: $OPT(i)=\max(OPT(i-1),\ a_i+OPT(i-2))$.
  - *Weighted Interval Scheduling*: sort by finish time, $P(j)=$ largest compatible index $<j$; $OPT(j)=\max(OPT(j-1),\ w_j+OPT(P(j)))$.
- **Prefix DP, "ends at i"** -- needed only when the recurrence must check a local condition against the actual last element chosen (not just "best so far"). Subproblem: $OPT(i)=$ best subsequence ending *exactly* at $i$.
  - *LIS*: $OPT(i)=1+\max\{OPT(j): j<i, a_j<a_i\}$ (0 if none) -- final answer is $\max_i OPT(i)$, not $OPT(n)$.
- **Two-sequence prefix DP**. Subproblem: $OPT(i,j)=$ best using prefixes $x_1..x_i$, $y_1..y_j$.
  - *LCS*: $OPT(i,j)=OPT(i-1,j-1)+1$ if $x_i=y_j$, else $\max(OPT(i-1,j), OPT(i,j-1))$.
  - *Edit Distance/Sequence Alignment*: $OPT(i,j)=\min(OPT(i-1,j-1)+\alpha_{x_i y_j},\ OPT(i-1,j)+\delta,\ OPT(i,j-1)+\delta)$.
- **Interval DP** -- both endpoints float, split at internal $k$. Subproblem: $OPT(i,j)=$ best solution for range/substring $i..j$.
  - *MCM*: $OPT(i,j)=\min_k[OPT(i,k)+OPT(k+1,j)+R_i C_k C_j]$, base $OPT(i,i)=0$.
  - *Word Break*: $OPT(i,j)=(s[i..j]\in dict)$ OR $\exists k: OPT(i,k)$ AND $OPT(k+1,j)$.
  - *Palindrome Partition (min cuts)*: $OPT(i,j)=0$ if palindrome, else $\min_k[1+OPT(i,k)+OPT(k+1,j)]$.
- **Budget/capacity-augmented DP** (pseudo-poly). Subproblem: $OPT(i,w)=$ best value, items $\{1..i\}$, capacity $w$.
  - *0/1 Knapsack*: if $w<w_i$: $OPT(i,w)=OPT(i-1,w)$; else $\max(OPT(i-1,w),\ v_i+OPT(i-1,w-w_i))$.
- **Multi-state augmented DP** -- extra dimension tracks the last discrete decision. Subproblem: $OPT(i,\text{budget},\text{state})=$ best value, prefix $1..i$, last decision $=$ state.
  - *Film Festival*: if $l=L_i$: $\max(OPT(i-1,t,l),\ \max_{l'\ne L_i}[OPT(i-1,t-t_i,l')+r_i])$; else $OPT(i,t,l)=OPT(i-1,t,l)$.
- **Graph shortest-path DP (Bellman-Ford)**. Subproblem: $OPT(i,v)=$ min cost $v\to t$ using $\le i$ edges.
  - Recurrence: $OPT(i,v)=\min(OPT(i-1,v),\ \min_{w\in Adj(v)}[OPT(i-1,w)+c_{vw}])$.
  - Base case: $OPT(0,t)=0$, $OPT(0,v)=\infty$ for every other $v$.
  - **Steps to actually run it**:
    1. Build an $(n)\times n$ table: rows $i=0..n-1$ (edge budget), columns $v\in V$.
    2. Fill row $i=0$ using the base case above.
    3. For each $i=1..n-1$, for each $v$: compute $OPT(i,v)$ from row $i-1$ using the recurrence -- either "do nothing" (carry over $OPT(i-1,v)$) or "take one edge $(v,w)$" (relax via each neighbor $w$).
    4. Answer is $OPT(n-1,s)$ (any simple shortest path uses $\le n-1$ edges).
    5. **Path reconstruction**: at each cell, also store *which* choice achieved the min (stay, or which neighbor $w$). Starting at $(n-1,s)$, follow these back-pointers forward to $t$ to recover the actual path.
  - **Negative cycle detection**: run 1 extra ($n$-th) iteration on top of step 3 -- if any $OPT(n,v) < OPT(n-1,v)$, a negative cycle exists on some path to $t$.
  - Complexity $O(mn)$: $n$ rows, and each row does $O(m)$ total work across all $v$ (each edge relaxed once per row).
- **Space optimization (Hirschberg)** -- layered on top of two-sequence prefix DP.
  - Split $X$ in half; run forward DP from $X_L$ and backward DP from $X_R$ over all of $Y$ (each needs only $O(m+n)$ space); combine to find the optimal split point in $Y$; recurse on each half. $T(mn)=cmn+2T(mn/2)=O(mn)$ time, $O(m+n)$ space.

## Flow Network Fundamentals

- **Flow network** $G=(V,E)$: directed graph, each edge $e$ has non-negative capacity $c_e$, single source $s$, single sink $t$.
- **Assumptions**:
  - No edges enter $s$ or leave $t$.
  - Every node touches $\ge1$ edge.
  - Capacities are integers.
- **$f(e)$ properties**:
  - **Capacity constraint**: $0\le f(e)\le c_e$.
  - **Conservation of flow**: $\sum_{e\text{ into }v}f(e)=\sum_{e\text{ out of }v}f(e)$ for every $v\ne s,t$.
- **Value of flow**: $v(f)=\sum_{e\text{ out of }s}f(e)$.

## Residual Graph (Gf)

Same node set as $G$. For each edge $e=(u,v)$:

```{=latex}
\begin{center}
\fontsize{9.5}{11}\selectfont
\begin{tabular}{lll}
\textbf{Case} & \textbf{Fwd} & \textbf{Bwd} \\
\hline
$f(e)=0$ & $c_e$ & -- \\
$f(e)=c_e$ & -- & $c_e$ \\
$0<f(e)<c_e$ & $c_e-f(e)$ & $f(e)$ \\
\end{tabular}
\end{center}
```

Fwd edge = $(u,v)$, cap as shown. Bwd edge = $(v,u)$, cap as shown (only exists if nonzero).

- **bottleneck($P$)** = min residual capacity of any edge on simple path $P$ in $G_f$.
- **Augment($f,C,P$)**: $b=$bottleneck($P$); for each edge $(v,u)\in P$: if forward, $f(e)\mathrel{+}=b$; if backward (real edge is $(u,v)$), $f(e)\mathrel{-}=b$.
- **Fact**: $v(f)=$ sum of residual capacities on edges entering $s$ in $G_f$.
  - These are exactly the backward edges created by $s$'s outgoing edges in $G$ (each with residual cap $f(e)$).
  - True for **any** flow $f$, at **any** point during the algorithm -- just restates $v(f)=\sum_{e\text{ out of }s}f(e)$ using $G_f$'s backward edges instead of $G$'s forward edges. Not specific to termination.

## Ford-Fulkerson

- `MaxFlow(G,s,t,C)`:
  - Initially $f(e)=0$ for all $e$ in $G$.
  - While there is an $s$-$t$ path in $G_f$:
    - Let $P$ be a simple $s$-$t$ path in $G_f$.
    - $f'=$Augment$(f,C,P)$.
    - $f=f'$.
    - Update $G_f$.
  - Return $f$.
- **Complexity**: $O(Cm)$ where $C=\sum_{e\text{ out of }s}c_e$ -- **pseudo-polynomial** (depends on the *value* of $C$, not $\log C$).
- **Termination proof**:
  - Integer capacities $\Rightarrow$ each augmentation raises $v(f)$ by $\ge1$.
  - $v(f)$ can never exceed $v(f^*)$ (the true max flow value).
  - So the number of iterations is bounded above by $v(f^*)$.
  - $C$ is an upper bound on the max flow value of the network ($C\ge v(f^*)$). Bounding iterations by $v(f^*)$ is tighter (smaller/more precise) than bounding by $C$ -- but $C$ is computable in advance, from the input alone, while $v(f^*)$ is only known after the algorithm finishes.
- **Reading off the answer once terminated**: sum the residual capacities of the backward edges entering $s$ in $G_f$ (equivalently, the backward edges leaving $t$) -- that sum is $v(f^*)$.

## Max-Flow Min-Cut

- **Theorem**: $\max_f v(f) = \min_{(A,B)} C(A,B)$ -- the max flow value equals the min cut capacity, over all $s$-$t$ cuts.
- **Cut** $(A,B)$: partition of $V$ with $s\in A,t\in B$.
- **Cut capacity** $C(A,B)=\sum_{e\text{ out of }A}c_e$.
  - **Only edges leaving $A$** count -- edges entering $A$ don't count, regardless of their capacity.
- **Fact**: removing every edge leaving $A$ (the ones counted in $C(A,B)$) always disconnects $s$ from $t$ -- any $s$-$t$ path must cross from $A$ to $B$ at some point, so at least one leaving-$A$ edge lies on it. ($B\to A$ edges aren't needed for this -- they don't even count toward $C(A,B)$.)
- **Fact** (any flow $f$, any cut $(A,B)$): $v(f)=f^{out}(A)-f^{in}(A)$.
- **Fact**: $v(f)\le C(A,B)$ for every cut $\Rightarrow$ max flow $\le$ every cut's capacity.

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.6, every node/.style={circle,fill=black,inner sep=1.1pt}]
  \draw[thick] (0,0) ellipse (1.0 and 0.9);
  \draw[thick] (2.6,0) ellipse (1.0 and 0.9);
  \node[fill=none,font=\tiny] at (0,1.15) {$A^*$};
  \node[fill=none,font=\tiny] at (2.6,1.15) {$B^*$};
  \node (v) at (0.5,0) {};
  \node (u) at (2.1,0) {};
  \node[fill=none,font=\tiny] at (0.5,-0.35) {$v$};
  \node[fill=none,font=\tiny] at (2.1,-0.35) {$u$};
  \draw[thick,->] (v) -- (u) node[midway,fill=none,above,font=\tiny]{$f(e){=}c_e$};
\end{tikzpicture}
\end{center}
```

- **No augmenting path $\Rightarrow$ f is max flow**:
  - Let $A^*=$ nodes reachable from $s$ in $G_f$, $B^*=V-A^*$.
  - Crossing edge $(v,u)$, $v\in A^*,u\in B^*$: must have $f(e)=c_e$ (else residual fwd edge would make $u$ reachable).
  - Crossing edge $(u',v')$, $u'\in B^*,v'\in A^*$: must have $f(e')=0$ (else residual bwd edge would make $u'$ reachable).
  - $\Rightarrow v(f)=f^{out}(A^*)-f^{in}(A^*)=C(A^*,B^*)-0=C(A^*,B^*)$.
  - Since $v(f)\le$ every cut, and $v(f)=$ this cut's capacity $\Rightarrow$ this is a min cut $\Rightarrow$ no flow can beat $v(f)$ $\Rightarrow$ $f$ is max.
- **Min cut uniqueness check**: find min cut closest to $s$, find min cut closest to $t$ -- same cut $\iff$ unique min cut. (Not unique in general even with all-distinct edge capacities -- cut capacity is a *sum*, distinct edges can still sum to the same total across two different cuts.)
- **Concrete counterexample** (distinct capacities, still 2 min cuts):

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.75, every node/.style={circle,fill=black,inner sep=1.3pt}]
  \node[fill=none,font=\tiny,inner sep=0pt] (s) at (0,0) {$s$};
  \node[fill=none,font=\tiny,inner sep=0pt] (a) at (1.3,0.7) {$a$};
  \node[fill=none,font=\tiny,inner sep=0pt] (b) at (1.3,-0.7) {$b$};
  \node[fill=none,font=\tiny,inner sep=0pt] (c) at (2.6,0) {$c$};
  \node[fill=none,font=\tiny,inner sep=0pt] (t) at (3.9,0) {$t$};
  \draw[thick,->] (s) -- (a) node[midway,above,fill=none,font=\tiny]{4};
  \draw[thick,->] (s) -- (b) node[midway,below,fill=none,font=\tiny]{6};
  \draw[thick,->] (a) -- (c) node[midway,above,fill=none,font=\tiny]{2};
  \draw[thick,->] (b) -- (c) node[midway,below,fill=none,font=\tiny]{3};
  \draw[thick,->] (c) -- (t) node[midway,above,fill=none,font=\tiny]{5};
\end{tikzpicture}
\end{center}
```

  - Capacities 2,3,4,5,6 -- all distinct. Min cut $A=\{s,a,b\}$ has capacity $2+3=5$ (edges $a{\to}c, b{\to}c$). Min cut $A=\{s,a,b,c\}$ has capacity $5$ (edge $c{\to}t$ alone). Both are minimum (every other cut is strictly larger) -- two distinct min cuts, zero repeated edge values.
- **Scaling edge capacities -- multiplicative vs. additive (exam trap)**:
  - **Multiply every edge by $k$**: every cut's capacity also scales by exactly $k$, since $\sum_{e\text{ out of }A}k\cdot c_e=k\sum_{e\text{ out of }A}c_e$ regardless of how many edges cross that particular cut. Relative ordering between *all* cuts is preserved $\Rightarrow$ min-cut (and max-cut) location never changes.
  - **Add a constant to every edge**: does *not* preserve ordering. A cut's capacity increases by (constant) $\times$ (\# edges crossing it), and different cuts generally have different edge-counts crossing them -- a cut with few crossing edges but high original capacity can be overtaken by a cut with many crossing edges but lower original capacity.
  - Example: cut $X$ (1 edge, capacity 100) vs.\ cut $Y$ (99 edges, capacity 1 each, total 99). Originally $X>Y$. Add 1 to every edge: $X\to101$, $Y\to99+99=198$ -- $Y$ is now larger, the max/min cut identity flipped.

## Complexity Comparison

```{=latex}
\begin{center}
\fontsize{9.5}{11}\selectfont
\begin{tabular}{lll}
\textbf{Algorithm} & \textbf{Time} & \textbf{Class} \\
\hline
Ford-Fulkerson & $O(Cm)$ & pseudo-poly \\
Scaled F-F & $O(m^2\log C)$ & weakly poly \\
Edmonds-Karp & $O(nm^2)$ & strongly poly \\
Orlin + KRT & $O(nm)$ & strongly poly \\
\end{tabular}
\end{center}
```

- **Strongly polynomial**: \#ops bounded by poly in the **number of integers** (items) in input -- never depends on capacity magnitudes.
- **Weakly polynomial**: \#ops bounded by poly in the **number of bits** to represent input numbers, i.e. poly in $\log C$ -- not poly in the number of items alone.
- **Pseudo-polynomial**: \#ops bounded by poly in the **value** of input numbers ($C$ itself), not $\log C$.
- **Edmonds-Karp**: same as F-F, but every augmenting path must be a **shortest path** (fewest edges, via BFS) with available capacity. $O(nm^2)$, strongly poly.

## Capacity Scaling

- Initialize $\Delta=$ largest power of $2\le C$ (problem-given $C$; lecture default is max capacity of an edge **out of $s$**, but HW problems often redefine $C=\max_{e}c_e$ over all edges -- use whichever the problem states).
- **Scaled MaxFlow**:
  - Initially $f(e)=0$ for all $e$ in $G$.
  - Set $\Delta$ as above.
  - While $\Delta\ge1$:
    - While there is an $s$-$t$ path in $G_f(\Delta)$:
      - Let $P$ be a simple $s$-$t$ path in $G_f(\Delta)$.
      - $f'=$Augment$(f,C,P)$.
      - $f=f'$.
      - Update $G_f(\Delta)$.
    - $\Delta=\Delta/2$.
  - Return $f$.
- **Fact**: each augmentation within a $\Delta$-phase raises $v(f)$ by **$\ge\Delta$**.
- **Fact**: each phase has $O(m)$ augmentations (cut-based argument: the residual cut at phase-end bounds the remaining flow gap by $O(m\Delta)$, and each next-phase augmentation closes $\ge\Delta/2$ of it).
- **Total**: $O(\log C)$ phases $\times$ $O(m)$ augmentations/phase = $O(m\log C)$ total augmentations; $\times O(m)$ per augmentation (BFS/DFS) = $O(m^2\log C)$.

## Reduction Patterns

- **Bipartite matching** ($G=(X\cup Y,E)$):
  - $s\to X$ (cap 1), $X\to Y$ (cap 1, only real edges), $Y\to t$ (cap 1).
  - Max flow = max matching size. $O(mn)$ using F-F since $C=O(n)$.
- **Edge-disjoint $s$-$t$ paths**: same skeleton, cap 1 on every edge of $G$. Max flow = max \# edge-disjoint paths.
  - **Extraction**: chase flow from $s$ to $t$ one path at a time, removing edges as traversed.
  - **Flow cycles** (revisit a node) contribute 0 net value -- strip them first, doesn't change $v(f)$.
- **Undirected graphs**: represent each undirected edge as 2 opposite directed edges.
  - Risk: a path could use both directed copies of the same undirected edge (using it "twice").
  - Fix: remove any flow cycles on paired opposite edges before extracting paths.
- **Node-disjoint $s$-$t$ paths**: split every $v$ into $v_{in},v_{out}$, internal edge cap 1, all real in-edges $\to v_{in}$, all real out-edges from $v_{out}$. Forces $\le1$ path through any node.
- **When node-splitting is/isn't needed**:
  - **Needed**: node has **multiple independent in-edges AND multiple out-edges** with no natural single bottleneck (e.g. a "P" node with several neighbors in the SPY-grid problem).
  - **Not needed**: node already has a single edge to/from $s$/$t$ that caps its total throughput (e.g. the "S"/"Y" nodes in the same problem -- capacity-1 edge to source/sink already forces $\le1$ usage via conservation).

## Circulation Networks

- **Demand** $d_v$: $f^{in}(v)-f^{out}(v)=d_v$ (exact equality, always).
  - $d_v>0$: sink/demand node.
  - $d_v<0$: source/supply node ($|d_v|$ supplied).
  - $d_v=0$: pure transshipment.
- **Fact**: feasible circulation exists $\Rightarrow \sum_v d_v=0$.
  - Why: every edge's flow is counted once positive (at its head), once negative (at its tail), across all nodes -- cancels.
- **Feasibility via max flow**: build $S^*,T^*$.
  - For $d_v<0$: add edge $(S^*,v)$, cap $|d_v|$.
  - For $d_v>0$: add edge $(v,T^*)$, cap $d_v$.
  - Let $D=\sum_{v:d_v<0}|d_v|$.
  - Feasible circulation exists $\iff$ max flow($S^*,T^*$) $=D$, i.e. **all edges leaving $S^*$ saturated**.
  - Not the same check as "capacities out of $S^*$ = capacities into $T^*$" -- that's always true by construction and proves nothing.

## Circulation with Lower Bounds

- Edges have $(l_e,c_e)$: need $l_e\le f(e)\le c_e$.
- **Step 1**: push $f_0(e)=l_e$ on every edge.
- **Step 2**:
  - Adjusted capacities: $c'_e=c_e-l_e$.
  - Flow imbalance: $L_v=(\sum f_0 \text{ into }v)-(\sum f_0\text{ out of }v)$ -- computed purely from $f_0$/lower bounds, **not** related to original $d_v$.
  - Adjusted demand: $d'_v=d_v-L_v$.
- **Step 3**: solve feasible circulation on $(G',c',d')$ via the $S^*/T^*$ max-flow reduction above.
- **Final answer**: $f=f_0+f_1$ (where $f_1$ is the max flow found in step 3, restricted to original edges).

## "At Least m" vs "Exactly m" (exam trap)

- **Node demand = exact equality only.** Setting $d(t)=m$ directly forces net inflow to $t$ to be **exactly** $m$ -- cannot express "at least $m$."
- **"At least $m$" total flow**: add an edge $t\to s$ with **lower bound $m$, capacity $\infty$** (turns an $s$-$t$ flow problem into a circulation problem; all other nodes get demand 0). The lower bound gives the inequality; large capacity keeps it non-binding above $m$.
- **"Exactly $d$" total flow**: add edge $t\to s$ with **lower bound $d$ AND capacity $d$** (collapses $l_e\le f(e)\le c_e$ to $f(e)=d$ exactly) -- or equivalently, a node demand of $d$ directly (since node demands are already exact).

## Correctness Proof Checklist (reduction problems)

- State the claim as a **biconditional**: "valid config of size $k$ exists $\iff$ flow of value $k$ exists in $G'$." *Both directions are separately gradable pieces* -- don't skip either.
- **Direction 1** (config $\Rightarrow$ flow): map each unit of the config to an $s$-$t$ path/flow-unit; verify every capacity/lower-bound constraint is respected by construction.
- **Direction 2** (flow $\Rightarrow$ config): decompose an **integer** max flow (cite the Integrality Theorem) into unit paths/assignments; verify disjointness/uniqueness falls out of the capacity-1 constraints.
- **"Max flow $\Rightarrow$ *a* config" is not "max flow $\Rightarrow$ the *maximum* config."**
  - Showing achievability (flow of value $F$ gives *a* config of size $F$) only proves one inequality.
  - Need **both**: any config of size $F'$ gives a flow $\le$ max flow (so max-config $\le$ max-flow), **and** the max flow itself gives a config of that size (so max-flow $\le$ max-config).
  - Together $\Rightarrow$ equality. Skipping either direction only proves achievability, not optimality.
- "Forward"/"backward" labeling is arbitrary -- what matters is that *both* directions get proven, not which one is called which.
