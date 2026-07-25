## Flow Network Fundamentals

- **Flow network** $G=(V,E)$: directed graph, each edge $e$ has non-negative capacity $c_e$, single source $s$, single sink $t$. **Assumptions**: no edges enter $s$ or leave $t$; every node touches $\ge1$ edge; capacities are integers.
- **$f(e)$ properties**: (1) **Capacity constraint**: $0\le f(e)\le c_e$. (2) **Conservation of flow**: $\sum_{e\text{ into }v}f(e)=\sum_{e\text{ out of }v}f(e)$ for every $v\ne s,t$.
- **Value of flow**: $v(f)=\sum_{e\text{ out of }s}f(e)$.

## Residual Graph (Gf)

Same node set as $G$. For each edge $e=(u,v)$:

```{=latex}
\begin{center}
\scriptsize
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

## Ford-Fulkerson

- `MaxFlow(G,s,t,C)`: $f(e)=0\ \forall e$. While $\exists$ $s$-$t$ path $P$ in $G_f$: $f=$Augment$(f,C,P)$; update $G_f$. Return $f$.
- **Complexity**: $O(Cm)$ where $C=\sum_{e\text{ out of }s}c_e$ (bounds max flow value) -- **pseudo-polynomial** (depends on the *value* of $C$, not $\log C$).
- **Termination proof**: integer capacities $\Rightarrow$ each augmentation raises $v(f)$ by $\ge1$ integer unit; $v(f)\le C$ always $\Rightarrow \le C$ iterations.

## Max-Flow Min-Cut

- **Cut** $(A,B)$: partition of $V$ with $s\in A,t\in B$. **Cut capacity** $C(A,B)=\sum_{e\text{ out of }A}c_e$ -- **only edges leaving $A$**, edges entering $A$ don't count (regardless of their capacity).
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

- **No augmenting path $\Rightarrow$ f is max flow**: let $A^*=$ nodes reachable from $s$ in $G_f$, $B^*=V-A^*$. For crossing edge $(v,u)$, $v\in A^*,u\in B^*$: must have $f(e)=c_e$ (else residual fwd edge would make $u$ reachable). For edge $(u',v')$, $u'\in B^*,v'\in A^*$: must have $f(e')=0$ (else residual bwd edge would make $u'$ reachable). $\Rightarrow v(f)=f^{out}(A^*)-f^{in}(A^*)=C(A^*,B^*)-0=C(A^*,B^*)$. Since $v(f)\le$ every cut and $v(f)=$ this cut $\Rightarrow$ this is a min cut $\Rightarrow$ no flow can beat $v(f)$ $\Rightarrow$ $f$ is max.
- **Min cut uniqueness check**: find min cut closest to $s$, find min cut closest to $t$ -- same cut $\iff$ unique min cut. (Not unique in general even with all-distinct edge capacities -- cut capacity is a *sum*, distinct edges can still sum to the same total across two different cuts.)

## Complexity Comparison

```{=latex}
\begin{center}
\small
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
- `while` $\Delta\ge1$: `while` $\exists$ $s$-$t$ path in $G_f(\Delta)$ (residual cap $\ge\Delta$ on every edge): find path, augment (recompute $G_f(\Delta)$ after **every** augmentation, not once per phase); `endwhile`; $\Delta=\Delta/2$.
- **Fact**: each augmentation within a $\Delta$-phase raises $v(f)$ by **$\ge\Delta$**.
- **Fact**: each phase has $O(m)$ augmentations (cut-based argument: the residual cut at phase-end bounds the remaining flow gap by $O(m\Delta)$, and each next-phase augmentation closes $\ge\Delta/2$ of it).
- **Total**: $O(\log C)$ phases $\times$ $O(m)$ augmentations/phase = $O(m\log C)$ total augmentations; $\times O(m)$ per augmentation (BFS/DFS) = $O(m^2\log C)$.

## Reduction Patterns

- **Bipartite matching** ($G=(X\cup Y,E)$): $s\to X$ (cap 1), $X\to Y$ (cap 1, only real edges), $Y\to t$ (cap 1). Max flow = max matching size. $O(mn)$ using F-F since $C=O(n)$.
- **Edge-disjoint $s$-$t$ paths**: same skeleton, cap 1 on every edge of $G$. Max flow = max \# edge-disjoint paths. **Extraction**: chase flow from $s$ to $t$ one path at a time, removing edges as traversed; **flow cycles** (revisit a node) contribute 0 net value -- strip them first, doesn't change $v(f)$.
- **Undirected graphs**: represent each undirected edge as 2 opposite directed edges. Risk: a path could use both directed copies of the same undirected edge (using it "twice"). Fix: remove any flow cycles on paired opposite edges before extracting paths.
- **Node-disjoint $s$-$t$ paths**: split every $v$ into $v_{in},v_{out}$, internal edge cap 1, all real in-edges $\to v_{in}$, all real out-edges from $v_{out}$. Forces $\le1$ path through any node.
- **When node-splitting is/isn't needed**: only needed when a node has **multiple independent in-edges AND multiple out-edges** with no natural single bottleneck (e.g. a "P" node with several neighbors in the SPY-grid problem). **Not** needed when the node already has a single edge to/from $s$/$t$ that caps its total throughput (e.g. the "S"/"Y" nodes in the same problem -- capacity-1 edge to source/sink already forces $\le1$ usage via conservation).

## Circulation Networks

- **Demand** $d_v$: $f^{in}(v)-f^{out}(v)=d_v$ (exact equality, always). $d_v>0$: sink/demand node. $d_v<0$: source/supply node ($|d_v|$ supplied). $d_v=0$: pure transshipment.
- **Fact**: feasible circulation exists $\Rightarrow \sum_v d_v=0$ (every edge's flow counted once positive, once negative across all nodes, cancels).
- **Feasibility via max flow**: build $S^*,T^*$. For $d_v<0$: edge $(S^*,v)$ cap $|d_v|$. For $d_v>0$: edge $(v,T^*)$ cap $d_v$. Let $D=\sum_{v:d_v<0}|d_v|$. Feasible circulation exists $\iff$ max flow($S^*,T^*$) $=D$ (i.e. **all edges leaving $S^*$ saturated** -- not just "capacities out of $S^*$ = capacities into $T^*$," which is always true by construction and proves nothing).

## Circulation with Lower Bounds

- Edges have $(l_e,c_e)$: need $l_e\le f(e)\le c_e$.
- **Step 1**: push $f_0(e)=l_e$ on every edge.
- **Step 2**: adjusted capacities $c'_e=c_e-l_e$. Flow imbalance $L_v=(\sum f_0 \text{ into }v)-(\sum f_0\text{ out of }v)$ (computed purely from $f_0$/lower bounds -- **not** related to original $d_v$). Adjusted demand $d'_v=d_v-L_v$.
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
- **"Max flow $\Rightarrow$ *a* config" is not "max flow $\Rightarrow$ the *maximum* config."** Showing achievability (flow of value $F$ gives *a* config of size $F$) only proves one inequality. Need **both**: any config of size $F'$ gives a flow $\le$ max flow (so max-config $\le$ max-flow), **and** the max flow itself gives a config of that size (so max-flow $\le$ max-config) $\Rightarrow$ equality. Skipping either direction only proves achievability, not optimality.
- "Forward"/"backward" labeling is arbitrary -- what matters is that *both* directions get proven, not which one is called which.
