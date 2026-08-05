# Homework 5 Ungraded Solutions

## Problem 1: Zero-Weight-Cycle is NP-complete

(Given a directed graph G=(V,E) with positive or negative integer weights on edges, decide if there is a simple cycle whose edge weights sum to exactly 0.)

### 1. Zero-Weight-Cycle ∈ NP

**Certificate:** an ordered sequence of vertices forming the proposed simple cycle.

**Certifier:**

- Every vertex in the sequence is unique and belongs to V.
- For each consecutive pair in the sequence (including the wraparound edge from the last vertex back to the first, to close the cycle), a directed edge actually exists between them in G.
- Sum the weights of all these edges and check that the total equals exactly 0.

(This is polynomial time, linear in the length of the sequence.)

### 2. NP-hardness: reduce from Hamiltonian Cycle

**Construction.** Given a Hamiltonian Cycle instance — an undirected, unweighted graph G = (V, E) with n = |V| vertices — construct a directed, weighted graph G' as follows:

- For each undirected edge {u, v} ∈ E, create two directed edges: (u, v) and (v, u).
- Pick an arbitrary vertex s ∈ V. Assign weight −(n−1) to every directed edge *leaving* s (i.e., every edge (s, v) for v a neighbor of s).
- Assign weight 1 to every other directed edge (every edge not leaving s, including edges *into* s).

This is a polynomial-time construction (at most 2|E| directed edges, one weight assignment pass).

**Claim:** G has a Hamiltonian cycle iff G' has a simple cycle with weight sum exactly 0.

**(⇒) G has a Hamiltonian cycle ⟹ G' has a zero-weight cycle.**

Take a Hamiltonian cycle in G and orient it as a directed cycle in G' (using the corresponding directed edges) — this uses all n vertices and n edges, including exactly one edge leaving s (since the cycle passes through s exactly once). That one edge has weight −(n−1); the other n−1 edges each have weight 1. Total weight = (n−1)(1) + (−(n−1)) = 0.

**(⇐) G' has a zero-weight cycle ⟹ G has a Hamiltonian cycle.**

Let C be a simple cycle in G' with k edges and total weight 0. Since a simple cycle can use at most one edge leaving s (as it visits s at most once), consider two cases:

- **C uses the special edge leaving s:** then k−1 of its edges have weight 1 and one has weight −(n−1), giving total weight (k−1) − (n−1) = k − n. For this to equal 0, k must equal n.
- **C does not use any edge leaving s:** then C cannot pass through s at all (since s has no other way to be exited by a simple cycle without using one of its outgoing edges), so all k of its edges have weight 1, giving total weight k. Since k ≥ 1 for any cycle, this is never 0.

So the only way to achieve total weight 0 is the first case with k = n. Since G' (and correspondingly G) has only n vertices total, a simple cycle using exactly n edges must visit all n vertices — i.e., it is a Hamiltonian cycle. Converting this directed cycle back to its underlying undirected edges gives a Hamiltonian cycle in G.

This proves G has a Hamiltonian cycle ⟺ G' has a simple cycle of weight sum exactly 0, i.e., Hamiltonian Cycle ≤p Zero-Weight-Cycle. Combined with Zero-Weight-Cycle ∈ NP, this gives **the Zero-Weight-Cycle Problem is NP-complete.**

## Problem 2: Redundant Clubs is NP-complete

(Every adult in a town belongs to at least one club. Decide whether at most k clubs can be kept — disbanding the rest — such that every adult still belongs to at least one remaining club.)

### 1. Redundant Clubs ∈ NP

**Certificate:** the subset of clubs proposed to keep.

**Certifier:**

- Every club in the proposed subset belongs to the original list of clubs.
- The number of clubs in the subset is at most k.
- Every adult belongs to at least one club in the subset (the union of the kept clubs' memberships covers every adult).

(This is polynomial time.)

### 2. NP-hardness: reduce from Set Cover

**Construction.** Given a Set Cover instance — a universe U, a collection of subsets $S_1, \ldots, S_m$ of U, and a target k — construct a Redundant Clubs instance directly:

- The universe of adults is U itself.
- Each subset $S_i$ becomes a club, whose members are exactly the elements of $S_i$.
- The threshold is the same k.

This is a direct relabeling (no transformation needed) and is trivially polynomial time.

**Claim:** the Set Cover instance (U, $S_1,\ldots,S_m$, k) is a YES iff the constructed Redundant Clubs instance is a YES.

Since the construction is an identity mapping — the same universe, the same subsets, the same k, just described in different vocabulary (adults instead of universe elements, clubs instead of subsets) — a collection of at most k subsets covering U is, by definition, the same object as a collection of at most k clubs covering every adult. So the two instances are YES or NO together, immediately.

This proves the Set Cover instance is a YES ⟺ the constructed Redundant Clubs instance is a YES, i.e., Set Cover ≤p Redundant Clubs. Combined with Redundant Clubs ∈ NP, this gives **the Redundant Clubs Problem is NP-complete.**
