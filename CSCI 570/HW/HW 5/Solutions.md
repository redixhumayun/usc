# Homework 5 Solutions

## Problem 1: 3-Sat(15/16) is NP-complete

### 1. 3-Sat(15/16) ∈ NP

**Certificate:** a truth assignment to the variables.

**Certifier:** evaluate all k clauses under the assignment (polynomial time), count how many are satisfied, and check that the count is ≥ (15/16)k.

### 2. NP-hardness: reduce from 3-SAT

**Construction.** Given a 3-SAT instance G with k clauses (each exactly 3 literals), build G' as follows. For each clause $C_i$ = (l1∨l2∨l3) in G, build a **gadget of 16 clauses**:

- **8 copies of $C_i$ itself.**
- **The 8 clauses formed from all sign-combinations of the same 3 underlying variables** (exactly the set from the hint) — e.g. if $C_i$ is on variables a,b,c: (a∨b∨c), (¬a∨b∨c), (a∨¬b∨c), (a∨b∨¬c), (¬a∨¬b∨c), (¬a∨b∨¬c), (a∨¬b∨¬c), (¬a∨¬b∨¬c).

G' is the union of these k gadgets — 16k clauses total. This is clearly a polynomial-time construction.

Checking all possible assignments to a, b, c shows that exactly 7 of these 8 variant clauses are true, always, regardless of the assignment — because exactly one of the 8 sign-patterns matches "all three literals false" for that particular assignment.

**Per-gadget behavior:**

- If $C_i$ is **satisfied**: all 8 copies of $C_i$ are true (8), plus 7 from the variant group → **15/16** satisfied in this gadget.
- If $C_i$ is **not satisfied**: 0 copies of $C_i$ true, plus 7 from the variant group → **7/16** satisfied in this gadget.

### 3. Correctness of the reduction

**(⇒) G satisfiable ⇒ G' has an assignment reaching 15/16.**

Use the satisfying assignment. Every gadget's $C_i$ is true, so every gadget contributes 15/16. Total satisfied = 15k / 16k = **exactly 15/16**.

**(⇐) G unsatisfiable ⇒ no assignment of G' reaches 15/16.**

For *any* assignment, since G is unsatisfiable, not all k of the $C_i$'s can be true simultaneously — at least one gadget is in the "false" state (7/16), and at most k−1 gadgets can be in the "true" state (15/16). So:

Total satisfied ≤ 15(k−1) + 7 = 15k − 8, out of 16k total.

Ratio ≤ (15k−8)/16k = 15/16 − 1/(2k) < 15/16, **strictly**, for every k ≥ 1.

So no assignment can reach the threshold.

This proves G satisfiable ⇔ G' has an assignment satisfying ≥15/16 of its clauses, i.e., 3-SAT ≤p 3-Sat(15/16). Combined with 3-Sat(15/16) ∈ NP, this gives **3-Sat(15/16) is NP-complete.**

## Problem 2a: Clique is NP-complete

### 1. Clique ∈ NP

**Certificate:** a set S of k vertices in G.

**Certifier:** check that (1) every vertex in S belongs to G, (2) every pair of vertices in S has an edge between them in G, and (3) |S| = k. Checking all pairs is O(k²), which is polynomial in the input size.

### 2. NP-hardness: reduce from Independent Set

**Construction.** Given a graph G = (V, E) and integer k, construct G' = (V, E') — the **complement graph** of G — by flipping every edge: (u, v) ∈ E' iff (u, v) ∉ E. This is a polynomial-time construction (same vertex set, edges flipped).

**Claim:** G has a clique of size k iff G' has an independent set of size k.

**(⇒) G has a clique of size k ⇒ G' has an independent set of size k.**

Let S be a clique of size k in G, so every pair of vertices in S has an edge between them in G. Since G' is formed by flipping every edge of G, every one of those edges is removed in G', so no pair of vertices in S has an edge between them in G'. Hence S is an independent set of size k in G'.

**(⇐) G' has an independent set of size k ⇒ G has a clique of size k.**

Let S be an independent set of size k in G', so no pair of vertices in S has an edge between them in G'. Flipping the edges of G' recovers G, so every pair of vertices in S that had no edge in G' now has an edge in G. Hence S is a clique of size k in G.

This proves G has a clique of size k ⇔ G' has an independent set of size k, i.e., Independent Set ≤p Clique. Combined with Clique ∈ NP, this gives **Clique is NP-complete.**

## Problem 2b: Dense Subgraph Problem is NP-complete

### 1. Dense Subgraph ∈ NP

**Certificate:** a subset of vertices V' ⊆ V.

**Certifier:** check that (1) |V'| ≤ k, (2) every vertex in V' is unique and belongs to G, and (3) count the edges of G with both endpoints in V' (the induced edge set E'), and check |E'| ≥ m. Checking all pairs within V' is O(k²), which is polynomial in the input size.

### 2. NP-hardness: reduce from Clique

Since Clique was proven NP-complete in Problem 2a, it can be used as the known NP-complete problem here.

**Construction.** Given a Clique instance (G, k), construct a Dense Subgraph instance with the same graph G, the same k, and m = k(k−1)/2 (the maximum possible number of edges among k vertices, achieved exactly by a complete graph on k vertices). This is a polynomial-time construction.

**Claim:** G has a clique of size k iff the Dense Subgraph instance (G, k, m=k(k−1)/2) is a YES.

**(⇒) G has a clique of size k ⇒ Dense Subgraph instance is a YES.**

Let S be a clique of size k in G. Since every pair of vertices in S has an edge between them, S has exactly k(k−1)/2 = m edges. So S is a subgraph with |S| = k ≤ k vertices and exactly m ≥ m edges, satisfying the Dense Subgraph instance.

**(⇐) Dense Subgraph instance is a YES ⇒ G has a clique of size k.**

Suppose there exists V' with |V'| ≤ k and at least m = k(k−1)/2 edges among its vertices. Since k(k−1)/2 is the maximum number of edges possible among any set of k vertices, and this maximum only grows with more vertices, any vertex set with fewer than k vertices cannot reach m edges. Hence |V'| must be exactly k. Since m is also the maximum possible number of edges for k vertices (achieved only by a complete graph), achieving at least m edges among exactly k vertices forces every pair to be connected — i.e., V' is a clique of size k in G.

This proves G has a clique of size k ⇔ the Dense Subgraph instance (G, k, k(k−1)/2) is a YES, i.e., Clique ≤p Dense Subgraph. Combined with Dense Subgraph ∈ NP, this gives **the Dense Subgraph Problem is NP-complete.**

## Problem 3: Course Scheduling (max non-overlapping courses) is NP-complete

### 1. Course Scheduling ∈ NP

**Certificate:** a subset of at least K courses out of the n given courses.

**Certifier:** check that (1) every course in the selected subset belongs to the original set of n courses, (2) no course is repeated (all elements unique), (3) the subset has size ≥ K, and (4) for every pair of selected courses, their time intervals do not overlap. Checking all pairs within the selected subset is polynomial in the input size.

### 2. NP-hardness: reduce from Independent Set

**Construction.** Given an Independent Set instance (G = (V, E), k), construct a course-scheduling instance as follows:

- Create one course for each vertex v ∈ V.
- For each edge (u, v) ∈ E, assign a globally unique one-hour time slot $t_{uv}$ (distinct from every other edge's slot).
- Course v's schedule consists of the set of time slots {$t_{uv}$ : (u, v) ∈ E for some u} — i.e., one interval per edge incident to v. (This is valid since the problem allows a course to occupy multiple disjoint time intervals, as in the example given.)
- Set K = k.

This is a polynomial-time construction (one time slot per edge, one course per vertex).

**Key property:** course$_{u}$ and course$_{v}$ share a time slot if and only if (u, v) ∈ E, since $t_{uv}$ is the only slot that could possibly be shared between them, and it exists only when (u,v) is an edge.

**Claim:** G has an independent set of size k iff the course-scheduling instance has a selection of at least K non-overlapping courses.

**(⇒) G has an independent set of size k ⇒ K non-overlapping courses exist.**

Let S be an independent set of size k in G. No two vertices in S are adjacent, so for any u, v ∈ S, (u,v) ∉ E, meaning course$_{u}$ and course$_{v}$ share no time slot. Hence the courses corresponding to S are pairwise non-overlapping, giving K = k non-overlapping courses.

**(⇐) K non-overlapping courses exist ⇒ G has an independent set of size k.**

Let T be a set of K non-overlapping courses. For any two courses in T (corresponding to vertices u, v), since they don't overlap, they share no time slot, so (u, v) ∉ E (otherwise they'd share slot $t_{uv}$). Hence no two vertices corresponding to T are adjacent, so the corresponding vertex set is an independent set of size K = k in G.

This proves G has an independent set of size k ⇔ the course-scheduling instance has a selection of at least K non-overlapping courses, i.e., Independent Set ≤p Course Scheduling. Combined with Course Scheduling ∈ NP, this gives **the Course Scheduling Problem is NP-complete.**

## Problem 4: Vertex Cover remains NP-complete restricted to even-degree graphs

### 1. Even-Degree Vertex Cover ∈ NP

**Certificate:** a set S of vertices (proposed cover), with |S| ≤ k.

**Certifier:** check that every vertex in S belongs to G, that |S| ≤ k, and that every edge in E has at least one endpoint in S. Checking every edge against S is polynomial (O(|E|)).

### 2. NP-hardness: reduce from (general) Vertex Cover

**Construction.** Given a Vertex Cover instance (G = (V,E), k):

- By the handshake lemma (the sum of all vertex degrees equals 2|E|, which is even), the number of odd-degree vertices in G is always even. Pair them up arbitrarily into p = (number of odd-degree vertices)/2 pairs.
- For each pair ($u_i$, $v_i$), add a new vertex $w_i$ and two new edges ($u_i$, $w_i$) and ($w_i$, $v_i$).
- This produces G' where $u_i$ and $v_i$ each gain +1 to their degree (odd → even), and each new $w_i$ has degree exactly 2 (even). Every original even-degree vertex is untouched. So every vertex in G' has even degree.
- Set k' = k + p.

This is a polynomial-time construction (one new vertex and two new edges per pair, at most |V|/2 pairs).

**Claim:** G has a vertex cover of size ≤ k iff G' has a vertex cover of size ≤ k + p.

**(⇒) G has a cover of size ≤k ⇒ G' has a cover of size ≤k+p.**

Take a cover C of G with |C| ≤ k, and add all p of the new vertices $w_i$ to it: C' = C ∪ {$w_1$,...,$w_p$}. C already covers every original edge of G. Each new edge ($u_i$,$w_i$) and ($w_i$,$v_i$) is covered by $w_i$. So C' covers all of G', and |C'| = |C| + p ≤ k + p.

**(⇐) G' has a cover of size ≤k+p ⇒ G has a cover of size ≤k.**

Let C' be any vertex cover of G' with |C'| ≤ k+p. For each gadget ($u_i$, $w_i$, $v_i$), covering its two edges requires at least one of: $w_i$ alone, or both $u_i$ and $v_i$. Consider each gadget:

- If $w_i$ ∈ C' (alone, or alongside $u_i$/$v_i$ present for other reasons), the gadget is handled by $w_i$.
- If $w_i$ ∉ C', both $u_i$ and $v_i$ must be in C'. If neither is independently required by any other edge of G, swap: remove the one not otherwise needed (or both, if neither is needed) and add $w_i$ instead — this keeps the total size the same or smaller, and now the gadget is handled by $w_i$. If both $u_i$ and $v_i$ are independently required by other edges of G, they would need to be in any valid cover of G regardless of the gadget, so their presence isn't "extra" cost beyond what a cover of G already requires.

After these swaps, every gadget's cost is accounted for by at most 1 vertex ($w_i$) beyond whatever G's own edges already require, contributing at most p extra vertices in total. Removing the $w_i$'s used (which are not part of G) leaves a valid cover of G — since all of G's original edges are still covered by the non-gadget portion — of size ≤ k+p − p = k.

This proves G has a vertex cover of size ≤k iff G' (with all even degrees) has a vertex cover of size ≤k+p, i.e., Vertex Cover ≤p Even-Degree Vertex Cover. Combined with Even-Degree Vertex Cover ∈ NP, this gives **Vertex Cover restricted to even-degree graphs is NP-complete.**

## Problem 5: Partial Vertex Cover is NP-complete

### 1. Partial Vertex Cover ∈ NP

**Certificate:** a set S of vertices with |S| ≤ k.

**Certifier:** check that every vertex in S belongs to G, that all vertices are unique, that |S| ≤ k, and that the edges of G with at least one endpoint in S number at least t. This is polynomial time (O(|E|)).

### 2. NP-hardness: reduce from (general) Vertex Cover

**Construction.** Given a Vertex Cover instance (G, k), construct a Partial Vertex Cover instance using the same graph G, the same k, and t = |E| (the total number of edges in G). No transformation of the graph is needed — this is a polynomial-time (in fact trivial) construction.

**Claim:** G has a vertex cover of size ≤k iff the Partial Vertex Cover instance (G, k, t=|E|) is a YES.

**(⇒) G has a vertex cover of size ≤k ⇒ Partial Vertex Cover instance is a YES.**

A vertex cover of size ≤k covers all |E| edges of G by definition. Since |E| = t, this same set of ≤k vertices covers at least t edges, so the Partial Vertex Cover instance is satisfied.

**(⇐) Partial Vertex Cover instance is a YES ⇒ G has a vertex cover of size ≤k.**

Suppose there is a set of at most k vertices covering at least t = |E| edges. Since |E| is the total number of edges in G, covering at least |E| edges means covering *all* of them. So this same set of at most k vertices is a valid vertex cover of G, of size ≤k (the standard Vertex Cover decision problem asks for size at most k, not exactly k, so no padding is needed).

This proves G has a vertex cover of size ≤k ⇔ the Partial Vertex Cover instance (G, k, |E|) is a YES, i.e., Vertex Cover ≤p Partial Vertex Cover. Combined with Partial Vertex Cover ∈ NP, this gives **the Partial Vertex Cover Problem is NP-complete.**

## Problem 6: Max-Edges City Subset Problem is NP-complete

(Given G(V,E), K, M: does there exist a subset of cities of size K such that the number of roads with both endpoints in the subset is ≥ M?)

### 1. This problem ∈ NP

**Certificate:** a subset S of cities (vertices) with |S| = K.

**Certifier:** check that |S| = K, that all elements of S are unique, that every element of S belongs to G, and count the edges of G with both endpoints in S (taking care not to double-count an edge from each of its two endpoints), checking that this count is ≥ M. This is polynomial time.

### 2. NP-hardness: reduce from Clique

**Construction.** Given a Clique instance (G, k), construct an instance of this problem using the same graph G, K = k, and M = k(k−1)/2 (the maximum possible number of edges among k vertices, achieved exactly by a complete graph on k vertices). This is a polynomial-time construction.

**Claim:** G has a clique of size k iff the constructed instance (G, K=k, M=k(k−1)/2) is a YES.

**(⇒) G has a clique of size k ⇒ the instance is a YES.**

A clique of size k has every pair of its vertices connected, giving exactly k(k−1)/2 = M edges. So this same set of k cities satisfies |S| = K with exactly M ≥ M edges among them.

**(⇐) The instance is a YES ⇒ G has a clique of size k.**

Suppose there is a subset of K = k cities with at least M = k(k−1)/2 edges among them. Since k(k−1)/2 is the maximum possible number of edges among any k vertices, having at least that many forces every pair of the k vertices to be connected — i.e., this subset is a clique of size k in G.

This proves G has a clique of size k ⇔ the constructed instance is a YES, i.e., Clique ≤p this problem. Combined with this problem ∈ NP, this gives **the Max-Edges City Subset Problem is NP-complete.**

## Problem 7: Min-3-SAT is NP-complete

### 1. Min-3-SAT ∈ NP

**Certificate:** a set S of literals (variables) to be set true, with |S| ≤ k.

**Certifier:** check that |S| ≤ k, and evaluate all clauses under the assignment (variables in S set true, all others false), confirming every clause is satisfied. This is polynomial time.

### 2. NP-hardness: reduce from Vertex Cover

**Construction.** Given a Vertex Cover instance (G = (V,E), k), construct a Min-3-SAT instance as follows:

- Create one variable per vertex of G.
- For each edge (u,v) ∈ E, create the clause (u ∨ v ∨ v) — the two endpoints as literals, with one repeated to pad the clause to exactly 3 literals. (Repeating a literal doesn't change what satisfies the clause, since (u∨v∨v) is logically equivalent to (u∨v).)
- Set k' = k.

This is a polynomial-time construction (one clause per edge).

**Claim:** G has a vertex cover of size ≤k iff the constructed Min-3-SAT instance has a satisfying assignment setting at most k variables to true.

**(⇒) G has a vertex cover of size ≤k ⇒ Min-3-SAT instance has a satisfying assignment with ≤k true variables.**

Let S be a vertex cover of size ≤k. Set exactly the variables corresponding to S to true. Since S is a vertex cover, every edge (u,v) of G has at least one endpoint in S, so the corresponding clause (u∨v∨v) has at least one true literal. All clauses are satisfied, using ≤k true variables.

**(⇐) Min-3-SAT instance has a satisfying assignment with ≤k true variables ⇒ G has a vertex cover of size ≤k.**

Let S be the set of variables set to true in a satisfying assignment, with |S| ≤ k. Since the assignment satisfies every clause, and each clause (u∨v∨v) corresponds to an edge (u,v) of G, at least one of u, v is in S for every edge. So S (viewed as a set of vertices) covers every edge of G — a vertex cover of size ≤k.

This proves G has a vertex cover of size ≤k ⇔ the constructed Min-3-SAT instance has a satisfying assignment with ≤k true variables, i.e., Vertex Cover ≤p Min-3-SAT. Combined with Min-3-SAT ∈ NP, this gives **Min-3-SAT is NP-complete.**

## Problem 8: SAT' is NP-complete

(Given a CNF formula with m clauses in n variables, SAT' outputs YES iff there is an assignment satisfying exactly m−2 clauses.)

### 1. SAT' ∈ NP

**Certificate:** an assignment of truth values to the n variables.

**Certifier:** plug the assignment into all m clauses, count how many are satisfied, and check that this count is exactly m−2. This is polynomial time.

### 2. NP-hardness: reduce from SAT

**Construction.** Given a SAT instance with m clauses over n variables, construct a SAT' instance by adding 4 new clauses over 2 fresh variables A, B (not used anywhere in the original formula):

- P1 = (A)
- P2 = (¬A)
- P3 = (B)
- P4 = (¬B)

The new instance has m' = m + 4 clauses total.

**Key fact:** for any assignment of A and B, exactly one of {P1, P2} is satisfied (since exactly one of A, ¬A is true) and exactly one of {P3, P4} is satisfied (since exactly one of B, ¬B is true). So exactly 2 of these 4 padding clauses are satisfied, always, regardless of how A and B are assigned — this is a fixed, unavoidable contribution that cannot be adjusted by the solver.

**Claim:** the original SAT formula is satisfiable iff the constructed SAT' instance (with target m' − 2 = m + 2) is a YES.

**(⇒) Original formula satisfiable ⇒ SAT' instance is a YES.**

Take a satisfying assignment for the original m clauses (all m satisfied), and extend it with any values for A and B. Total satisfied = m (all original) + 2 (padding, always) = m + 2 = m' − 2, exactly the target.

**(⇐) SAT' instance is a YES ⇒ original formula satisfiable.**

Suppose some assignment achieves exactly m' − 2 = m + 2 satisfied clauses. Let a be the number of original clauses satisfied by this assignment (a ≤ m). Since the padding clauses always contribute exactly 2, total satisfied = a + 2. Setting a + 2 = m + 2 gives a = m — i.e., all m original clauses are satisfied by this assignment (restricted to the original variables), so the original formula is satisfiable. (Note: since a ≤ m always, and the padding is fixed at exactly 2 rather than adjustable, no assignment with a < m can ever reach the target — ruling out false positives.)

This proves the original formula is satisfiable ⇔ the constructed SAT' instance is a YES, i.e., SAT ≤p SAT'. Combined with SAT' ∈ NP, this gives **SAT' is NP-complete.**
