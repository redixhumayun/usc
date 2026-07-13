## Stable Matching

- **Definitions**: **matching** = set of ordered pairs $(m,w)$; **perfect matching** = every man and woman appears in exactly one pair; **instability** = pairs $(m,w),(m',w')\in S$ where $m$ prefers $w'$ over $w$ **and** $w'$ prefers $m$ over $m'$; **stable matching** = perfect matching with zero instabilities.
- **Gale-Shapley pseudocode**:
  - Initially all `m` in `M`, `w` in `W` are free.
  - While there is a free man `m`:
    - Let `w` = `m`'s highest-ranked woman he hasn't proposed to yet.
    - If `w` is free: `(m,w)` become engaged.
    - Else (`w` engaged to `m'`): if `w` prefers `m'` to `m`, `m` stays free; else `(m,w)` become engaged and `m'` becomes free.
  - Return the set of engaged pairs.
- **Correctness proof skeleton (3 parts)**:
  1. **Termination in $O(n^2)$**: claim -- a man can't be free after proposing to all $n$ women. Proof by contradiction: if he were, all $n$ women would already be engaged (women never become unengaged) -- but only $n-1$ *other* men exist to engage them. Contradiction. So each man proposes $\le n$ times $\Rightarrow \le n^2$ total iterations.
  2. **Perfect matching at termination**: loop exits only when no free men remain; equal set sizes $\Rightarrow$ perfect matching.
  3. **No instabilities -- proof by contradiction**, resting on two invariants:
     - Women only ever trade **up** (once engaged, any partner change is to someone preferred more).
     - Men only ever trade **down** (each rejection forces a proposal further down his own list).
     - Assume instability $(m,w')$: $m$ prefers $w'$ over his match $w$, and $w'$ prefers $m$ over her match $m'$. Ask: did $m$ ever propose to $w'$?
       - **No** $\Rightarrow$ $w$ ranks higher than $w'$ on $m$'s list (GS proposes in decreasing order) -- contradicts $m$ preferring $w'$.
       - **Yes** $\Rightarrow$ $m$ was rejected in favor of someone $w'$ liked better at the time; by the trade-up invariant her final partner $m'$ is at least that good -- so $w'$ prefers $m'$ to $m$ -- contradiction.
- **Valid partner**: $w$ is a valid partner of $m$ if *some* stable matching contains $(m,w)$. Best/worst valid partner = highest/lowest-ranked valid partner on $m$'s preference list.
- **Theorem: men get their best valid partner** (man-proposing GS) -- proof by contradiction on the *first* rejection-of-a-valid-partner anywhere in the execution. Suppose $w$ rejects/dumps $m$ in favor of $m'$, and $w$ is a valid partner of $m$ (some stable $S^*$ contains $(m,w)$; in $S^*$, $m'$ is matched to some $w''\ne w$):

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.75]
  \tikzstyle{pt}=[circle,fill=black,inner sep=1.1pt]
  \node[pt,label=left:{\scriptsize $m$}]  (m1)  at (0,3.2) {};
  \node[pt,label=left:{\scriptsize $m'$}] (mp1) at (0,2.2) {};
  \node[pt,label=right:{\scriptsize $w$}] (w1)  at (1.7,2.7) {};
  \draw[thick] (mp1) -- (w1);
  \draw[thick,dotted,red] (m1) -- (w1) node[midway,fill=white,inner sep=1pt,text=red,font=\tiny]{$\times$};
  \node[font=\tiny,align=center] at (0.85,3.7) {GS execution: $w$ rejects $m$ for $m'$};

  \node[pt,label=left:{\scriptsize $m$}]   (m2)   at (0,0.8) {};
  \node[pt,label=left:{\scriptsize $m'$}]  (mp2)  at (0,-0.2) {};
  \node[pt,label=right:{\scriptsize $w$}]  (w2)   at (1.7,0.8) {};
  \node[pt,label=right:{\scriptsize $w''$}] (wpp2) at (1.7,-0.2) {};
  \draw[thick] (m2) -- (w2);
  \draw[thick] (mp2) -- (wpp2);
  \draw[thick,red,dashed] (mp2) to[bend right=20] (w2);
  \node[font=\tiny,align=center] at (0.85,1.3) {$S^*$ (must contain $(m,w)$)};
\end{tikzpicture}
\end{center}
```
  - Since this is the *first* such rejection ever, $m'$ hasn't been rejected by any valid partner yet -- so he hasn't reached $w''$ on his list by now $\Rightarrow$ $m'$ prefers $w$ to $w''$.
  - But $w$ prefers $m'$ to $m$ (why she rejected him). So in $S^*$: $(m',w)$ is an instability -- contradicts $S^*$ stable.
  - So no man is ever rejected by a valid partner $\Rightarrow$ each ends up with his best valid partner (first valid partner he proposes to).
- **Corollary: women get their worst valid partner** -- derive directly from the theorem above:
  - Suppose GS matches $(m,w)$ but $m$ is *not* $w$'s worst valid partner $\Rightarrow$ some valid partner $m'$ of $w$ is worse for her than $m$ (she prefers $m$ to $m'$).
  - $m'$ valid for $w$ $\Rightarrow$ some stable $S'$ contains $(m',w)$; in $S'$, $m$ is matched to some $w'\ne w$.
  - $w$ is $m$'s *best* valid partner (theorem above), and $w'$ is also valid for $m$ (via $S'$) $\Rightarrow$ $m$ prefers $w$ to $w'$.
  - Combined with $w$ preferring $m$ to $m'$: $(m,w)$ is an instability in $S'$ -- contradicts $S'$ stable. So $m$ must be $w$'s worst valid partner.
- **Uniqueness (exam trap)**: stable matchings are generally **not unique**. Gale-Shapley produces at most **two**: man-optimal (men propose) or woman-optimal (women propose).
- **Complexity**: $O(n^2)$ overall -- $O(n^2)$ prep (build a `WomanRanking` array so "who does $w$ prefer" is $O(1)$) + $O(n^2)$ iterations (each $O(1)$ via a `Next[]` pointer array for men's proposals and a `Current[]` array for women's engagement status).

## Growth-Rate / Ordering Quick Hacks

- **Formal definitions**:
  - $f(n)=O(g(n))$: $\exists c>0,n_0$ s.t. $f(n)\le cg(n)\ \forall n\ge n_0$.
  - $f(n)=o(g(n))$: $\forall c>0,\exists n_0$ s.t. $f(n)<cg(n)\ \forall n\ge n_0$.
  - $f(n)=\Omega(g(n))$: $\exists c>0,n_0$ s.t. $f(n)\ge cg(n)\ \forall n\ge n_0$.
  - $f(n)=\Theta(g(n))$: $\exists c_1,c_2>0,n_0$ s.t. $c_1g(n)\le f(n)\le c_2g(n)\ \forall n\ge n_0$.
- **Core rule**: $\log n = o(n^\epsilon)$ for any fixed $\epsilon>0$; nested logs strictly decrease too -- $\log(h(n))=o(h(n))$ for any $h(n)\to\infty$ (so $\log\log n=o(\log n)$, etc.).
- **3-tier comparison** for compound functions (e.g. $3^n n^2\log^5 n$ vs $2^n n^8\log n$): compare **exponential** component first; only if tied, compare **polynomial** component; only if still tied, compare **polylog** component.
- **Take log of both sides** for tower functions (e.g. $n^{\log n}$ vs $n\log n$): $\log_2(n^{\log n})=(\log n)^2$, $\log_2(n\log n)=\log n+\log\log n$. Gotcha: ratio of logs $\to c\ne1$ means originals are **not** $\Theta$ of each other (only conclude $\Theta$ if ratio $\to 1$).
- **Simplify on sight**: $2^{\log_2 n}=n$.
- **$\log(n!)=\Theta(n\log n)$**: $n!\le n^n$ (upper, every factor $\le n$); $n!\ge(n/2)^{n/2}$ (lower, top half of factors each $\ge n/2$).
- **Polynomial degree rule**: $f(n)=a_kn^k+\dots+a_0 \Rightarrow f(n)=\Theta(n^k)$.
- **General ratio test**: $\lim f(n)/g(n) \to 0/\infty/\text{const} \Rightarrow f=o(g)/\omega(g)/\Theta(g)$.
- **Exam trap**: asymptotic bounds alone don't tell you which algorithm is faster **for a given input size** -- e.g. $\Theta(2^n)$ vs $\Theta(n^2)$, the exponential one can still run faster for small/specific $n$.

## Graph Basics (BFS/DFS)

- **BFS/DFS baseline**: both $\Theta(m+n)$. BFS = queue, explores level-by-level from source. DFS = stack, follows one path to a dead end then backtracks.
- **Bipartite check**: BFS from any node, 2-color by level parity (even/odd level). Then scan all edges: bipartite iff every edge connects the two different color classes. $O(m+n)$.
  - **Fact**: a graph is bipartite $\iff$ it has no odd-length cycle.
- **Strongly-connected check**: BFS/DFS from arbitrary $s$ in $G$ (all reached?); build $G^T$ (reverse every edge), BFS/DFS from $s$ again (all reached?). Strongly connected iff both pass. $O(m+n)$ total -- vs. brute force $O(n^2+nm)$ (BFS/DFS from every node). Same "run it twice, once forward once reversed" idea as Forward+Backward Dijkstra.
  - **Connectivity definitions**: weakly connected = connected ignoring edge directions; connected = for every pair $(u,v)$, a path exists in at least one direction; strongly connected = a path exists in **both** directions for every pair.
- **Topological ordering** (DAG only): maintain in-degree per node + a working set $S$ of zero-in-degree nodes. Repeatedly remove one node from $S$, place it next in the order, decrement in-degree of its neighbors, add any that hit zero to $S$. $O(m+n)$.

## Greedy Correctness Proofs

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.65, every node/.style={font=\tiny,align=center}]
  \node[draw,rectangle] (q) at (0,3) {Solution shape?};
  \node[draw,rectangle] (a) at (-2.4,1.6) {ordered steps,\\progress metric};
  \node[draw,rectangle] (b) at (0,1.6) {unordered\\set/matching};
  \node[draw,rectangle] (c) at (2.4,1.6) {sequence\\to arrange};
  \node[draw,rectangle,fill=blue!10] (A) at (-2.4,0.2) {Greedy stays\\ahead};
  \node[draw,rectangle,fill=blue!10] (B) at (0,0.2) {Exchange\\argument};
  \node[draw,rectangle,fill=blue!10] (C) at (2.4,0.2) {Inversion /\\adj. swap};
  \draw[->] (q) -- (a);
  \draw[->] (q) -- (b);
  \draw[->] (q) -- (c);
  \draw[->] (a) -- (A);
  \draw[->] (b) -- (B);
  \draw[->] (c) -- (C);
\end{tikzpicture}
\end{center}
```

- **Greedy stays ahead**: prove index-by-index (induction) that greedy's $r$-th choice dominates OPT's $r$-th choice on some progress measure; then show sizes must match (if OPT were strictly larger, greedy could have extended too -- contradiction). Fits problems built up over ordered incremental steps.
- **Exchange argument**: take an arbitrary OPT, swap one of its choices to match greedy's, show cost doesn't increase. Fits problems where the solution is a *set or matching*, not inherently ordered.
- **Inversion / adjacent swap**: fits problems where the solution is a *sequence/ordering* to be arranged. Define an inversion (two elements out of greedy's preferred relative order); show (1) an optimal solution with no "wasted structure" exists, (2) ties don't matter, (3) swapping an adjacent inverted pair never worsens the objective, (4) repeating (3) reaches greedy's zero-inversion order.

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.8]
  \node[font=\tiny] at (-0.3,1.3) {\textbf{before}};
  \node[draw,minimum width=0.8cm,minimum height=0.35cm,font=\tiny] (y1) at (0.6,1) {$y$};
  \node[draw,minimum width=0.8cm,minimum height=0.35cm,font=\tiny] (x1) at (1.5,1) {$x$};
  \node[font=\tiny] at (-0.3,0) {\textbf{after}};
  \node[draw,minimum width=0.8cm,minimum height=0.35cm,font=\tiny,fill=blue!10] (x2) at (0.6,-0.3) {$x$};
  \node[draw,minimum width=0.8cm,minimum height=0.35cm,font=\tiny,fill=blue!10] (y2) at (1.5,-0.3) {$y$};
\end{tikzpicture}
\end{center}
```
$x$ ranks before $y$ under greedy's key but appears after it (inversion). Swapping the adjacent inverted pair never worsens the objective (problem-specific argument needed) $\Rightarrow$ repeat until zero inversions = greedy's order.

- **Cut property / cycle property** (MST-specific exchange arguments) -- see MST Edge Mechanics.

## Heap Patterns

- **Complete binary tree array indexing**: $\text{Parent}(i)=\lfloor i/2\rfloor$ ($i\ne1$; root if $i=1$); $\text{LChild}(i)=2i$ if $2i\le n$; $\text{RChild}(i)=2i+1$ if $2i+1\le n$.
- **Heap cost comparison** (Binary/Binomial worst-case; Fibonacci **amortized**):

```{=latex}
\begin{center}
\small
\begin{tabular}{lccc}
\textbf{Op} & \textbf{Binary} & \textbf{Binomial} & \textbf{Fib.} \\
\hline
Find-Min & $O(1)$ & $O(\log n)$ & $O(1)$ \\
Insert & $O(\log n)$ & $O(\log n)$ & $O(1)$ \\
Extract-Min & $O(\log n)$ & $O(\log n)$ & $O(\log n)$ \\
Delete & $O(\log n)$ & $O(\log n)$ & $O(\log n)$ \\
Decrease-key & $O(\log n)$ & $O(\log n)$ & $O(1)$ \\
Merge & $O(n)$ & $O(\log n)$ & $O(1)$ \\
Construct & $O(n)$ & $O(n)$ & $O(n)$ \\
\end{tabular}
\end{center}
```

## Amortized Analysis

- **Aggregate method**: bound total worst-case cost of $n$ operations as $T(n)$; amortized cost/op = $T(n)/n$.
  - Example: stack, $n$ ops of push/pop/multipop from empty. Naive per-op worst case gives $O(n^2)$. But total pops (incl. multipop's internal pops) can never exceed total pushes $\le n$ $\Rightarrow$ total work is $O(n)$ $\Rightarrow$ $O(1)$ amortized/op.
- **Accounting method**: assign a charge to each op type (possibly $\ne$ actual cost); excess over actual cost is banked as credit, spent later on ops costing more than their charge. Credit must never go negative.
  - Example: charge push=2, pop=0, multipop=0. Push's actual cost is 1 $\Rightarrow$ banks 1 credit/element. Every pop/multipop is paid from banked credit (each popped element had exactly 1 credit stored at push time) $\Rightarrow$ never negative $\Rightarrow$ $O(1)$ amortized/op.

## Shortest-Path Toolbox

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.7, every node/.style={circle,fill=black,inner sep=1.2pt}]
  \draw[thick] (0,0) ellipse (1.1 and 0.8);
  \draw[thick] (3,0) ellipse (1.1 and 0.8);
  \node[fill=none,font=\tiny] at (0,1.15) {$S$};
  \node[fill=none,font=\tiny] at (3,1.15) {$V{-}S$};
  \node (v) at (0.6,0) {};
  \node[fill=none,font=\tiny] at (0.6,-0.35) {$v$};
  \node (w) at (2.4,0) {};
  \node[fill=none,font=\tiny] at (2.4,-0.35) {$w$};
  \node (s1) at (-0.5,0.35) {};
  \node (t1) at (3.6,0.35) {};
  \draw[thick,red] (v) -- (w);
  \node[fill=none,font=\tiny] at (1.5,0.35) {min-cost crossing edge};
\end{tikzpicture}
\end{center}
```
**Shared boundary-crossing idea**: for a cut splitting nodes into $S$ (settled/known side) and $V{-}S$, the minimum-cost edge crossing it is always safe to take. This is the **cut property** (below, for MST) and also the core of **Dijkstra's correctness**: any alternate path crossing the boundary at a different edge can only be longer or equal by the time it reaches the target, since remaining suffix length is non-negative.

- **Vanilla Dijkstra**: grow $S$ (nodes with known shortest dist) one at a time via a priority queue keyed on $d(v)$: repeatedly Extract-Min, then relax neighbors with Decrease-Key.
  - Complexity: $O(m\log n)$ with binary/binomial heap ($n$ extract-mins + $m$ decrease-keys); $O(m+n\log n)$ with Fibonacci heap -- but Fibonacci doesn't actually beat binary heap in practice (higher constants/memory), same caveat as the heap table above.
  - Pseudocode: $S=\emptyset$; init priority queue `Q` on all nodes, key $d(v)$ ($\infty$ except $d(s)=0$). While $S \ne V$: `v` = Extract-Min(`Q`); $S = S \cup \{v\}$; for each `u` in `Adj(v)`: if $d(u) > d(v)+l_e$, Decrease-Key(`Q,u,`$d(v)+l_e$).
- **State-space layering** (constraint: "at most $k$ uses of some resource along the path"):
  - Duplicate every vertex into $k+1$ layers ($0$=unused ... $k$=used $k$ times). Run **one** Dijkstra on the full layered graph.
  - **Optional-benefit resource** (e.g. a coupon/discount): triggering edge gets 3 versions -- stay (skip it), transition (use it, modified cost), stay-primed (already used, normal cost).
  - **Mandatory-trigger resource** (e.g. a risky/special edge): triggering edge gets only 1 version -- one-way transition (using it isn't optional once you take that edge).
  - Answer = $\min$ over all layers of dist-to-target.
  - **Correctness invariant**: edges only move forward through layers, never backward -- this is what makes "at most $k$" hold topologically, not just by convention.
- **Forward + backward Dijkstra** (evaluate many candidates in $O(1)$ each, no per-candidate re-run):
  - Dijkstra once from $s$ (forward) $\Rightarrow dist_s[v]$.
  - Reverse all edges, Dijkstra once from $t$ $\Rightarrow dist_t[v]$ (true distance to $t$ in original graph).
  - Each candidate (shortcut edge $(u,v,w)$, required waypoint $p$) scored in $O(1)$: $dist_s[u]+w+dist_t[v]$, or $dist_s[p]+dist_t[p]$.
  - Relies on **optimal substructure**: a path through a fixed point splits into two independently-optimal segments.
- **Which to reach for**: both hit the same asymptotic complexity, often interchangeable. Layering fits a *persistent state* changing across the whole path (used-or-not-yet). Forward+backward fits scoring many *independent candidate points/edges* against fixed endpoints.

## MST Edge Mechanics

- **Three base algorithms**:
  - **Kruskal's**: sort edges increasing, add if it doesn't create a cycle (Union-Find for the check). $O(m\log m)$.
    - Pseudocode:
      - $A=\emptyset$; Make-Set(`v`) for every vertex.
      - Sort edges of `E` non-decreasing by cost.
      - For each `(u,v)` in this order: if Find-Set(`u`) $\ne$ Find-Set(`v`), then $A = A \cup \{(u,v)\}$ and Union(`u,v`).
  - **Prim's**: grows $S$ exactly like Dijkstra, attaches the min-cost edge crossing $S/V{-}S$ each step. $O(m\log n)$. (Dense-graph worst case: $m\log m = m\log n^2 = 2m\log n$ -- same complexity as Prim's.)
    - Pseudocode:
      - Identical skeleton to Dijkstra's (grow `S` via Extract-Min + Decrease-Key).
      - Relax on the **raw edge weight**, not cumulative distance: if $\text{key}(u) > l_e$ (not $d(v)+l_e$), Decrease-Key(`Q,u,`$l_e$).
      - That's the one-line difference between "shortest path from $s$" and "min attachment cost to $S$."
  - **Reverse-Delete**: sort edges decreasing, remove if it doesn't disconnect the graph (BFS/DFS check per edge). $O(m^2)$.
    - Pseudocode:
      - Sort edges of `E` non-increasing by cost.
      - For each `(u,v)` in this order: if removing `(u,v)` doesn't disconnect the graph, remove it.
- **Cut property** (proves Kruskal's/Prim's): the min-cost edge crossing *any* cut $(S,V{-}S)$ -- see diagram above -- is in every MST.
- **Cycle property** (proves Reverse-Delete): the max-cost edge on *any* cycle is never in an MST.

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.6, every node/.style={circle,fill=black,inner sep=1.1pt}]
  \node[fill=none,font=\tiny] at (1.3,2.0) {\textbf{Cut property}};
  \draw[thick] (0,0.8) ellipse (0.9 and 0.7);
  \draw[thick] (2.6,0.8) ellipse (0.9 and 0.7);
  \node[fill=none,font=\tiny] at (0,1.65) {$S$};
  \node[fill=none,font=\tiny] at (2.6,1.65) {$V{-}S$};
  \node (a1) at (0.6,0.8) {};
  \node (a2) at (2.0,0.8) {};
  \draw[thick,green!50!black] (a1) -- (a2);
  \node[fill=none,font=\tiny] at (1.3,-0.05) {min-wt edge = safe};

  \node[fill=none,font=\tiny] at (1.3,-1.3) {\textbf{Cycle property}};
  \node (c1) at (0.3,-2.0) {};
  \node (c2) at (2.3,-2.0) {};
  \node (c3) at (1.3,-3.4) {};
  \draw[thick] (c1) -- (c2);
  \draw[thick] (c2) -- (c3);
  \draw[thick,red,dashed] (c1) -- (c3);
  \node[fill=none,font=\tiny] at (1.3,-3.9) {max-wt edge = excluded};
\end{tikzpicture}
\end{center}
```

- **Union-Find costs**: Make-Set $O(1)$; Find-Set/Union $O(\log n)$ or $O(1)$ depending on array vs. pointer implementation.
- **Forcing/replacing a specific edge** -- two equivalent ways:
  - **Contraction**: merge the edge's endpoints into one super-node, solve the smaller unconstrained MST, re-expand.
  - **Build-then-swap**: build unconstrained MST first, then swap out max-weight edge on the cycle created by forcing the edge in, or find min-weight edge crossing the cut created by removing an edge (BFS/DFS to find cut in $O(V)$, one linear scan of edges in $O(E)$).

## Master Theorem

- **Setup**: $T(n) = aT(n/b) + f(n)$. Compare $f(n)$ against $n^{\log_b a}$.
- **Case 1**: $f(n) = O(n^{\log_b a - \epsilon})$ for some $\epsilon>0$ $\Rightarrow$ $T(n) = \Theta(n^{\log_b a})$.
- **Case 2 (generalized)**: $f(n) = \Theta(n^{\log_b a}\log^k n)$, $k \ge 0$ $\Rightarrow$ $T(n) = \Theta(n^{\log_b a}\log^{k+1} n)$. ($k=0$ = vanilla case 2.)
- **Case 3**: $f(n) = \Omega(n^{\log_b a + \epsilon})$ for some $\epsilon>0$, **and** regularity $af(n/b)\le cf(n)$ for some $c<1$, large $n$ $\Rightarrow$ $T(n)=\Theta(f(n))$.
- **Fast classification**: let $h(n) = f(n)/n^{\log_b a}$.
  - $h(n)$ behaves like $n^{\delta}$ (genuine power of $n$) $\Rightarrow$ real polynomial gap $\Rightarrow$ case 1 or 3.
  - $h(n)$ is only a log-power term ($\log^k n$, $\log\log n$, constant) $\Rightarrow$ no polynomial gap $\Rightarrow$ generalized case 2.
- **$\epsilon$ is existential, not a free choice**: need *some* $\epsilon>0$ that works. If none works in either direction (only a log-factor gap, no polynomial gap), that's the signal for generalized case 2, not "try a smaller $\epsilon$."
- **Comparing $\log_b(a)$ to integer $k$ without decimals**: exponentiate -- compare $a$ vs $b^k$ directly.
- **Regularity condition -- don't spot-check one $n$**: fix a constant $c<1$ (e.g. $1/2$), solve for threshold $N$ s.t. inequality holds for all $n\ge N$.
  - Exponential $f(n)$ (e.g. $2^n$): ratio $af(n/b)/f(n)$ still depends on $n$ $\Rightarrow$ derive explicit threshold $N$.
  - Pure-power $f(n)$ (e.g. $n^{k}$): ratio is a fixed constant, independent of $n$ $\Rightarrow$ holds outright or not at all, no threshold needed.
- **Master theorem does NOT apply** if: multiple distinct recursive terms (e.g. $T(n)=T(n/2)+T(n/4)+n$), or $a<1$.
- **Common series** (useful for recursion-tree / brute-force solving when Master theorem doesn't apply):
  - Arithmetic: $\sum_{i=1}^n i = \frac{n(n+1)}{2} = \Theta(n^2)$. Look for: cost grows by a fixed *additive* amount each step -- e.g. nested loop `for i=1..n: for j=1..i` does $1+2+\dots+n$ total work.
  - Geometric: $\sum_{i=0}^n r^i = \frac{r^{n+1}-1}{r-1}$ ($r\ne1$) -- $r<1$: converges, $\Theta(1)$ (dominated by first term); $r>1$: dominated by last term, $\Theta(r^n)$. Look for: cost shrinks/grows by a fixed *ratio* each recursion-tree level -- e.g. $T(n)=T(n/2)+T(n/4)+n^2$'s level costs $n^2,\frac{5}{16}n^2,(\frac{5}{16})^2n^2,\dots$ ($r=5/16$).
  - Harmonic: $\sum_{i=1}^n \frac{1}{i} = \Theta(\log n)$. Look for: cost term shrinks as $1/i$ (not by a fixed ratio) -- e.g. $\sum_{i=1}^n \frac{n}{i} = n\cdot H_n = \Theta(n\log n)$, common when subproblem $i$ does $n/i$ work.
