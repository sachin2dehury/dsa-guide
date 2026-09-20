# 14 · Graphs — Shortest Paths, MST & Beyond

> Chapter 13 taught you to *walk* a graph (breadth-first search (BFS), depth-first
> search (DFS), topological sort, connected components). This chapter teaches you
> to **optimise over** a graph: find the cheapest route, the lightest tree that
> connects everything, the edges whose removal disconnects the network. The single
> most valuable thing here is the **shortest-path decision table** — get the
> algorithm choice right and the code almost writes itself; get it wrong and
> you'll pour a correct implementation of the *wrong* algorithm into the interview
> and fail.

**In this chapter:**
[Question-decoding card](#question-decoding-card) ·
[Decision table](#the-shortest-path-decision-table) ·
[Shortest path vs MST vs SCC](#do-not-confuse-shortest-path-mst-and-scc) ·
[Dijkstra](#dijkstras-algorithm) ·
[0-1 BFS](#0-1-bfs) ·
[Bellman–Ford](#bellmanford) ·
[Floyd–Warshall](#floydwarshall) ·
[DAG shortest & longest path](#shortest-and-longest-path-in-a-dag) ·
[MST: cut & cycle properties](#mst--the-cut-and-cycle-properties) ·
[Union-Find](#union-find-operationally) ·
[Kruskal](#kruskals-algorithm) ·
[Prim](#prims-algorithm) ·
[Strongly connected components](#strongly-connected-components) ·
[Bridges & articulation points](#bridges-and-articulation-points) ·
[Eulerian paths](#eulerian-paths-and-circuits) ·
[Topological-order DP](#topological-order-dp--the-bridge-to-dp) ·
[Max-flow / min-cut](#max-flow-min-cut-and-bipartite-matching) ·
[Problem set](#-problem-set--advanced-graphs)

---

## Question-decoding card

Before naming an algorithm, decode **what object is being optimised or
classified**. "Weighted graph" is not enough: shortest path, MST, and SCC can all
appear on the same graph and answer different questions.

| Question shape | Expected answer | Signals to extract | Legality precondition | First candidate · target |
|---|---|---|---|---|
| One source, minimise route cost to one/all vertices | distance, path, or an unreachable marker | directed or undirected; edge-weight domain (0/1, non-negative, possibly negative); any stop/resource cap; sparse `E ≪ V²` | Dijkstra needs non-negative edge weights; BFS needs equal weights; a stop cap must be part of the state | BFS / 0-1 BFS / Dijkstra · O(V+E) or O((V+E) log V) |
| Connect **all** vertices for minimum **total edge cost** | tree cost, sometimes its `V-1` edges | undirected; connected or failure allowed; explicit edge list (sparse) vs implicit complete graph (dense) | an MST is not a route problem; chosen edges must stay acyclic and eventually connect every vertex | Kruskal (sparse) / Prim (dense) · O(E log E) or O(V²) |
| Partition a directed graph into mutually reachable groups | component ID/list, often a **condensation** (each group collapsed to one node) | direction matters; reachability must hold **both** ways; a topological sweep or DP usually follows | strongly connected components describe *directed* mutual reachability, not ordinary undirected components | Kosaraju / Tarjan · O(V+E) |
| Find edges/vertices whose deletion disconnects an undirected graph | bridges or articulation points | undirected; parallel edges may need special handling; `V,E` up to large linear scale | the **low-link** bridge rule applies to DFS *tree* edges; skip the parent **edge**, not every parent vertex | Tarjan low-link DFS · O(V+E) |
| Satisfy prerequisites / dependencies | topological order, cycle flag, or DAG path DP | directed; not every vertex need be reachable from one source; indegrees supplied or cheap to build | a topological order exists only for a **DAG** (directed acyclic graph) | Kahn / DFS topo · O(V+E) |
| Route units through capacities, or build a maximum matching | max flow, min cut, matching pairs | non-negative capacities; integral capacities when an integral flow/matching is expected; capacities rather than additive costs | every augmentation must update the forward **and** reverse **residual** capacity | Dinic / Hopcroft–Karp · algorithm-dependent |

> **Decode in this order:** answer shape → edge semantics → signals → legality →
> complexity. Only then choose the algorithm.

---

## The shortest-path decision table

**This table is the chapter.** Almost every shortest-path interview question is a
disguised row in it. Read the constraints, find the row, write the algorithm.

One word appears in every row, so fix it now. To **relax** an edge `(u, v, w)` is
to ask *"is `dist[u] + w` cheaper than the best route to `v` I know of?"* and, if
so, lower `dist[v]` to that. **Relaxation** is the *only* thing these algorithms
do to distances; they differ purely in the order they relax edges and when they
may stop.

| Graph shape | Right tool | Time | Why this one |
|-------------|-----------|------|--------------|
| **Unweighted** (every edge cost 1) | **BFS** | O(V+E) | BFS visits nodes in non-decreasing distance order for free; the first time you reach a node is via a shortest path. |
| **Weights ∈ {0, 1}** | **0-1 BFS** (deque) | O(V+E) | A deque keeps the frontier sorted with only two distance buckets — no heap needed. |
| **Weights small integers 0..k** | **Dial's / k-bucket BFS** | O(E + V·k) | Relaxing edges costs O(E); scanning distance buckets up to the largest simple-path distance costs O(V·k). |
| **Non-negative weights, single source** | **Dijkstra** | O((V+E) log V) | Greedy finalisation is valid *only* when no edge can later lower a settled distance — i.e. no negative edges. |
| **Any weights (incl. negative), single source** | **Bellman–Ford** | O(V·E) | Relax-all-edges is immune to negative edges and *detects* negative cycles. |
| **All-pairs, dense, small V (≤ ~400–500)** | **Floyd–Warshall** | O(V³) | Three nested loops, trivial to code, handles negatives; V³ is fine when V is small. |
| **All-pairs, sparse** | **Dijkstra × V** (or Johnson's) | O(V·(V+E) log V) | Run Dijkstra from every source; Johnson's reweights to allow this even with negatives. |
| **DAG, any weights** | **Topological-order DP** | O(V+E) | Process vertices in topo order; each is final when reached. Also gives **longest** path (which is NP-hard on a general graph). |
| **Minimise the *maximum* edge on the path** (minimax / bottleneck) | **Dijkstra with `max` relaxation** or **union-find + sort** | O((V+E) log V) | Replace `dist[u] + w` with `max(dist[u], w)`; `max` is monotonic so the greedy invariant still holds. |
| **Maximise a *product* of edge factors in [0,1]** (probabilities) | **Dijkstra (max-heap)** | O((V+E) log V) | Factors ≤ 1 make the product non-increasing along a path — same monotonicity Dijkstra needs. |
| **Cheapest path with ≤ k stops (`k+1` edges)** | **Bellman–Ford by layers** or **state-augmented Dijkstra `(node, stops)`** | O((k+1)·E) | Plain Dijkstra is *wrong* here — see [state augmentation](#variant-cheapest-flights-within-k-stops-the-state-augmentation-lesson). |

💡 **The one-sentence heuristic:** *non-negative weights → Dijkstra; negative
weights → Bellman–Ford; all-pairs and small → Floyd–Warshall; a DAG → topo-order
DP; unweighted → plain BFS.* Everything else is a twist on one of these.

```mermaid
flowchart TD
    A["Shortest path?"] --> B{"Weighted?"}
    B -->|No| U{"Single source or all pairs?"}
    U -->|Single| BFS["BFS - O(V+E)"]
    U -->|All pairs| BV["BFS from every source"]
    B -->|Yes| S{"Single source or all pairs?"}
    S -->|Single| C{"Weight domain?"}
    C -->|"only 0/1"| ZO["0-1 BFS deque - O(V+E)"]
    C -->|"non-negative"| DJ["Dijkstra - O((V+E) log V)"]
    C -->|"negative allowed"| F{"Is it a DAG?"}
    F -->|Yes| TG["Topological-order DP - O(V+E)"]
    F -->|No| BF["Bellman-Ford - O(V*E)"]
    S -->|All pairs| N{"Any negative edges?"}
    N -->|No| D{"Dense and small V?"}
    D -->|Yes| FW["Floyd-Warshall - O(V^3)"]
    D -->|No| DV["0-1 BFS or Dijkstra from every source"]
    N -->|Yes| H{"Dense and small V?"}
    H -->|Yes| FWN["Floyd-Warshall - O(V^3)"]
    H -->|No| J["Johnson if no negative cycle<br/>or Bellman-Ford from every source"]
```

Throughout this chapter graphs are represented as an **adjacency list**, built
once like this. Note the naming that holds for the rest of the chapter: `u` and
`v` are vertices, and `w` is an edge weight.

```kotlin
// adj[u] = list of edges leaving u, each edge = intArrayOf(neighbour, weight).
fun buildWeightedAdjacency(
    n: Int,
    edges: Array<IntArray>,          // each entry is [u, v, w]
    directed: Boolean
): Array<MutableList<IntArray>> {
    val adj = Array(n) { mutableListOf<IntArray>() }
    for (e in edges) {
        val u = e[0]; val v = e[1]; val w = e[2]
        adj[u].add(intArrayOf(v, w))                  // the edge u -> v
        if (!directed) adj[v].add(intArrayOf(u, w))   // undirected: add both directions
    }
    return adj
}
```

---

## Do not confuse shortest path, MST, and SCC

Three names first, because the rest of the chapter uses them constantly: a
**minimum spanning tree (MST)** is the cheapest set of edges that connects every
vertex (see [Kruskal](#kruskals-algorithm)); a **strongly connected component
(SCC)** is a group of vertices in a directed graph that can all reach one another
(see [SCC](#strongly-connected-components)); **DSU** is *disjoint-set union*, the
[Union-Find](#union-find-operationally) structure that tracks which vertices are
already joined.

These three are commonly mixed up because all of them consume "a graph." Their
objective, state, and proof are unrelated:

| Question | What is selected? | State that evolves | Safe-decision proof | A tempting wrong choice |
|---|---|---|---|---|
| **Shortest path** | one route (or best route to every vertex) from a source | `dist[v]`, plus budget dimensions such as stops | relaxation invariant; Dijkstra's popped minimum is final only with non-negative weights | MST: its globally cheap edges need not form the cheapest `s→t` route |
| **MST** | `V-1` edges connecting every vertex with minimum **sum** | DSU components (Kruskal) or `inTree/minEdge` (Prim) | cut/cycle property | Dijkstra: a shortest-path tree minimises source distances, not total tree weight |
| **SCC** | maximal directed groups with two-way reachability | finish order/transpose, or `disc/low/onStack` | condensation graph is a DAG; SCC root boundary is exact | DSU: direction and reachability paths cannot be represented by undirected unions |

```mermaid
flowchart TD
    Q["What must the answer describe?"] --> R{"A route from a source?"}
    R -->|Yes| W{"Edge guarantees?"}
    W -->|"equal"| BFS["BFS<br/>state: queue + dist"]
    W -->|"0/1"| Z["0-1 BFS<br/>state: deque + dist"]
    W -->|"non-negative"| D["Dijkstra<br/>state: min-PQ (distance,node)"]
    W -->|"negative allowed"| B["Bellman-Ford<br/>state: previous/current distance layer"]
    R -->|No| C{"Connect every vertex<br/>at minimum total cost?"}
    C -->|Yes| M["MST<br/>Kruskal: sorted edge + DSU<br/>Prim: frontier edge + inTree"]
    C -->|No| S{"Mutual reachability<br/>in a directed graph?"}
    S -->|Yes| SCC["SCC<br/>finish order or disc/low/stack"]
    S -->|No| X["Bridge / topo / flow / another graph model"]
```

**Tiny separation example.** With edges `s-a=2`, `s-b=2`, `a-b=1`, the shortest
`s→b` path costs `2`, while an MST uses `a-b=1` plus either source edge for total
`3`. A shortest-path tree may use both source edges (total `4`); an MST may route
`s→b` through `a` (cost `3`). Each is correct for its own objective.

---

## Dijkstra's algorithm

**In one line** — **Dijkstra's algorithm** (Edsger W. Dijkstra, 1959): from a
single source, repeatedly *settle* the nearest un-settled vertex and relax its
outgoing edges; because weights are non-negative, a settled distance is final
forever.

**🌍 Real-world analogy.** Water flooding out of a spring through a network of
pipes. The wavefront reaches the *closest* junction first, and once the water has
arrived somewhere it never "un-arrives" — there is no way for a later, longer
route to beat the one that already got there. Dijkstra is that flood, simulated
one nearest-junction-at-a-time.

**🧠 Why it works** ⭐ — The engine is one **greedy invariant**:

> **When a vertex `u` is popped from the priority queue with the smallest
> tentative distance, that tentative distance is already its true shortest
> distance and will never change.**

*Proof sketch (by contradiction).* Suppose `u` is popped with tentative value
`d[u]`, but the true shortest distance `δ(u) < d[u]`.

1. The real shortest path from the source `s` to `u` starts inside the set of
   already-settled vertices (at least `s` is settled) and at some point leaves it.
   Let `(x, y)` be the first edge on that path crossing from settled to unsettled,
   so `x` is settled and `y` is not.
2. When `x` was settled we relaxed `(x, y)`, so `d[y] ≤ δ(x) + w(x,y) = δ(y)` —
   that prefix is itself a shortest path.
3. Because all edge weights are **≥ 0**, the rest of the path from `y` to `u` has
   non-negative length, so `δ(y) ≤ δ(u) < d[u]`.
4. Therefore `d[y] ≤ δ(y) < d[u]` — but then `y`, not `u`, would have the smallest
   tentative value and would have been popped first. Contradiction. ∎

The load-bearing step is **"all edge weights ≥ 0"**. That is the single assumption
that lets the greedy commit.

**⚠️ Exactly why negative edges break it — a concrete 3-node counterexample.**
Vertices `A` (source), `B`, `C`:

```mermaid
flowchart LR
    A((A)) -->|2| B((B))
    A((A)) -->|3| C((C))
    C((C)) -->|"-2"| B((B))
```

True shortest `A→B` = `min(2, 3 + (−2)) = min(2, 1) = 1`, via `A→C→B`.

Trace Dijkstra:

| Step · popped | dist[A] | dist[B] | dist[C] | Note |
|---|---|---|---|---|
| init | 0 | ∞ | ∞ | |
| 1 · A (0) | 0 | 2 | 3 | relax A→B=2, A→C=3 |
| 2 · **B (2)** | 0 | **2 ← finalised** | 3 | B popped as the min → committed to 2 |
| 3 · C (3) | 0 | 2 | 3 | relax C→B: 3+(−2)=1 < 2 … too late |

The instant `B` is popped at distance **2**, Dijkstra *commits* to 2 — but the
true answer is **1**. The negative edge `C→B` would have improved `B`, yet `C`
is processed *after* `B`. The greedy invariant "popped ⇒ final" is exactly what a
negative edge can violate.

> ⚠️ In the lazy-deletion code below, `B` *would* get re-added with distance 1 and
> reprocessed, so this tiny case might even **print** the right answer. Do not be
> reassured: that reprocessing is precisely what destroys the `O((V+E) log V)`
> bound. On larger graphs it can go **exponential**, and on a **negative cycle it
> never terminates**. Use Bellman–Ford whenever negatives are possible.

**Diagram — the settle/relax loop:**

```mermaid
flowchart TD
    S["Pop (d, u) = min of PQ"] --> G{"d > dist(u)?"}
    G -->|"Yes - stale entry"| S
    G -->|No| R["For each edge (u,v,w):<br/>relax if dist(u)+w < dist(v)"]
    R --> P["dist(v) = dist(u)+w<br/>push (dist(v), v)"]
    P --> S
```

**🤔 In plain English**

| Piece | What it means |
|-------|---------------|
| `dist[u]` | Best distance to `u` found *so far* (tentative until popped). |
| priority queue | Always hands back the smallest tentative distance next. |
| **relaxation** | "Is going through `u` a cheaper way to reach `v`?" If yes, update. |
| `d > dist[u]` guard | This PQ entry is **stale** — a better one was pushed after it. Skip it. |
| "settle / finalise" | The moment we pop `u`, `dist[u]` is provably final. |

**Kotlin template — `PriorityQueue` + lazy deletion:**

```kotlin
import java.util.PriorityQueue

// Shortest distances from src to every vertex. Unreachable stays Int.MAX_VALUE.
fun dijkstra(n: Int, adj: Array<MutableList<IntArray>>, src: Int): IntArray {
    val dist = IntArray(n) { Int.MAX_VALUE }
    dist[src] = 0
    // `pq` is the priority queue (a min-heap). Entry = [tentativeDistance, vertex],
    // ordered by distance ascending, so poll() always returns the nearest candidate.
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })
    pq.add(intArrayOf(0, src))

    while (pq.isNotEmpty()) {
        val (d, u) = pq.poll()
        if (d > dist[u]) continue            // ← lazy deletion: stale entry, skip
        for (e in adj[u]) {
            val v = e[0]; val w = e[1]
            val nd = d + w                    // nd = "new distance"; d is finite, w >= 0
            if (nd < dist[v]) {
                dist[v] = nd
                pq.add(intArrayOf(nd, v))     // push the improved entry
            }
        }
    }
    return dist
}
```

> 💡 **Two Kotlin idioms used above, once for the whole chapter.**
> `compareBy { it[0] }` builds a comparator that orders entries by their first
> element, so the heap is a *min*-heap on distance (`compareByDescending` flips
> it). `val (d, u) = pq.poll()` is **destructuring** — it unpacks the returned
> `IntArray` into two named locals instead of writing `entry[0]` and `entry[1]`.

**Dry run** on a 5-vertex graph, `src = 0`, with edges
`0→1=4, 0→2=1, 2→1=2, 2→3=5, 1→3=1, 3→4=3`:

```mermaid
flowchart LR
    N0((0)) -->|4| N1((1))
    N0 -->|1| N2((2))
    N2 -->|2| N1
    N2 -->|5| N3((3))
    N1 -->|1| N3
    N3 -->|3| N4((4))
```

`pq` entries are `[d, u]`; `dist` is shown for vertices `0..4` with `∞` for
`Int.MAX_VALUE`:

| pop `(d, u)` | stale? | relaxations performed | `dist` after | `pq` after |
|---|---|---|---|---|
| — (init) | — | — | `[0,∞,∞,∞,∞]` | `[(0,0)]` |
| `(0,0)` | no | `1←4`, `2←1` | `[0,4,1,∞,∞]` | `[(1,2),(4,1)]` |
| `(1,2)` | no | `1←1+2=3`, `3←1+5=6` | `[0,3,1,6,∞]` | `[(3,1),(4,1),(6,3)]` |
| `(3,1)` | no | `3←3+1=4` | `[0,3,1,4,∞]` | `[(4,1),(4,3),(6,3)]` |
| `(4,1)` | **yes** — `4 > dist[1]=3` | none, skipped | `[0,3,1,4,∞]` | `[(4,3),(6,3)]` |
| `(4,3)` | no | `4←4+3=7` | `[0,3,1,4,7]` | `[(6,3),(7,4)]` |
| `(6,3)` | **yes** — `6 > dist[3]=4` | none, skipped | `[0,3,1,4,7]` | `[(7,4)]` |
| `(7,4)` | no | none (no outgoing edges) | `[0,3,1,4,7]` | `[]` |

Returns `dist = [0, 3, 1, 4, 7]`. ✓ Note vertex `1` was **improved after** it was
first pushed (`4` then `3`), which is exactly what produces the two stale entries —
and the `d > dist[u]` guard, not a visited set, is what discards them.

**Why lazy deletion instead of decrease-key?**

- The textbook Dijkstra calls `decrease-key` to lower a vertex's priority in
  place. `java.util.PriorityQueue` (a binary heap) has **no O(log n)
  decrease-key** — just locating the element is O(n).
- So on the JVM we never mutate the old entry. We **push a new, smaller entry**
  and let the old one rot; when it finally surfaces, `if (d > dist[u]) continue`
  discards it in O(1).
- The heap can therefore hold up to `E` entries instead of `V` — but
  `log E = O(log V)` for simple graphs (`E ≤ V²`), so the bound is unchanged and
  the code is simpler and more cache-friendly.

This is the **idiomatic Dijkstra on the JVM** — write it this way in the interview.

```
// Java note: identical idea. Use PriorityQueue<int[]> with
//   new PriorityQueue<>((a,b) -> Integer.compare(a[0], b[0]))
// Python note: heapq has no decrease-key either — the lazy (dist, node) push
//   with a visited-check is THE standard pattern there too.
```

**⏱️ Complexity**

- **Time O((V + E) log V).** Each vertex is settled once; each edge triggers at
  most one push. The heap holds ≤ E entries, each push/pop is O(log E) = O(log V),
  giving O(E log V); plus O(V log V) for the pops → **O((V+E) log V)**.
- **Space O(V + E)** for the graph and `dist`, plus O(E) worst case for the heap.
- ⚠️ **Overflow:** `dist[u] + w` can overflow `Int` if weights are large. Use
  `Long` distances when weights or path lengths can exceed ~2·10⁹.

**🎯 How to recognise it** — "shortest / cheapest / fastest path", **non-negative**
weights (times, costs, distances), a single source. Trigger words: *minimum time
for all nodes to receive a signal*, *cheapest cost*, *shortest travel time*.

**🐛 Bugs & edge cases**

- Forgetting the `if (d > dist[u]) continue` guard → still correct but slower
  (reprocesses stale entries); on huge graphs it matters.
- Using a **visited set that blocks re-relaxation** *and* having negative edges →
  silently wrong. (With non-negative edges a visited set is fine, but the lazy
  guard is cleaner.)
- Initialising `dist[src]` but forgetting to push it.
- Integer overflow on `dist[u] + w`.
- Reporting unreachable nodes as `Int.MAX_VALUE` instead of `-1` when the problem
  asks for `-1`.

**🎤 How interviewers probe it**

- *"Why does Dijkstra fail on negative edges?"* → the popped-is-final invariant
  needs weights ≥ 0; give the 3-node counterexample. *(very common, Amazon/Google)*
- *"Your heap has no decrease-key — is the algorithm still correct?"* → yes, lazy
  deletion; the stale-entry guard makes duplicates harmless.
- *"What's the complexity with a Fibonacci heap?"* → O(E + V log V); theoretically
  better but not worth it in an interview or on the JVM.
- *"Reconstruct the actual path, not just the distance."* → parent array (below).
- *"All-pairs?"* → Dijkstra from each source, or Floyd–Warshall if V is small.

### Path reconstruction with a parent array

Record *who relaxed you*, then walk the parents backward from the target.

```kotlin
import java.util.PriorityQueue

fun dijkstraPath(n: Int, adj: Array<MutableList<IntArray>>, src: Int, dst: Int): List<Int> {
    val dist = IntArray(n) { Int.MAX_VALUE }
    val parent = IntArray(n) { -1 }
    dist[src] = 0
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })
    pq.add(intArrayOf(0, src))
    while (pq.isNotEmpty()) {
        val (d, u) = pq.poll()
        if (d > dist[u]) continue
        if (u == dst) break                       // optional early exit
        for (e in adj[u]) {
            val v = e[0]; val w = e[1]
            if (d + w < dist[v]) {
                dist[v] = d + w
                parent[v] = u                     // remember the predecessor
                pq.add(intArrayOf(dist[v], v))
            }
        }
    }
    if (dist[dst] == Int.MAX_VALUE) return emptyList()
    val path = ArrayDeque<Int>()
    var cur = dst
    while (cur != -1) { path.addFirst(cur); cur = parent[cur] }  // walk back
    return path
}
```

### Variant: Network Delay Time

> Signals start at node `k` and take `w` time along each directed edge. Return the
> time for **all** nodes to receive the signal, or `-1` if some node never does.

Pure Dijkstra: the answer is `max` over all finalised distances; `-1` if any is
still `Int.MAX_VALUE`.

```kotlin
// Reuses the `dijkstra` function from the Kotlin template earlier in this section
// (## Dijkstra's algorithm). Paste that function alongside this one to run it.
fun networkDelayTime(times: Array<IntArray>, n: Int, k: Int): Int {
    val adj = Array(n + 1) { mutableListOf<IntArray>() }   // nodes are 1..n
    for (edge in times) adj[edge[0]].add(intArrayOf(edge[1], edge[2]))
    val dist = dijkstra(n + 1, adj, k)
    val ans = (1..n).maxOf { dist[it] }
    return if (ans == Int.MAX_VALUE) -1 else ans
}
```

### Variant: Path with Maximum Probability (max-product → still Dijkstra)

> Each edge has a success probability in `[0, 1]`; maximise the product of
> probabilities along a path from `start` to `end`.

Why can we still use Dijkstra when we're *maximising a product*? Because every
factor is **≤ 1**, so extending a path can only **keep or shrink** the product —
exactly the monotonicity ("a longer route is never better") that Dijkstra needs.

Run it with a **max-heap keyed on probability** and multiply during relaxation.
Equivalently, minimise `∑ −log(p)`: since `p ≤ 1`, `−log(p) ≥ 0`, so it becomes a
non-negative-weight shortest path — the classic reduction.

```kotlin
import java.util.PriorityQueue

fun maxProbability(n: Int, edges: Array<IntArray>, succProb: DoubleArray, start: Int, end: Int): Double {
    val adj = Array(n) { mutableListOf<Pair<Int, Double>>() }
    for (i in edges.indices) {
        val (a, b) = edges[i]
        adj[a].add(b to succProb[i]); adj[b].add(a to succProb[i])   // undirected
    }
    val best = DoubleArray(n)                                  // best[v] = max product to v
    best[start] = 1.0
    val pq = PriorityQueue<Pair<Double, Int>>(compareByDescending { it.first }) // MAX-heap
    pq.add(1.0 to start)
    while (pq.isNotEmpty()) {
        val (p, u) = pq.poll()
        if (p < best[u]) continue                             // stale
        if (u == end) return p
        for ((v, edgeProb) in adj[u]) {
            if (p * edgeProb > best[v]) { best[v] = p * edgeProb; pq.add(best[v] to v) }
        }
    }
    return 0.0
}
```

### Variant: Cheapest Flights Within K Stops, the state-augmentation lesson

> Cheapest price from `src` to `dst` using **at most `k` stops** (so ≤ `k+1`
> edges).

**⚠️ Plain Dijkstra is wrong here.** Dijkstra finalises a city by *cheapest cost*
and never reconsiders it. But the cheapest way to reach an intermediate city might
use *too many stops*, causing Dijkstra to discard a **pricier-but-fewer-stops**
route that is the only one able to reach `dst` within budget. The stop budget
makes "cheapest so far" an **insufficient state**.

**The fix is state augmentation:** make the state `(city, stopsUsed)` instead of
just `city`. Two states for the same city with different stop counts are genuinely
different subproblems and must both survive.

```mermaid
flowchart LR
    subgraph "State space"
    A0["(A, 0 stops)"] --> B1["(B, 1)"]
    A0 --> C1["(C, 1)"]
    B1 --> D2["(dst, 2)"]
    C1 --> D2b["(dst, 2)"]
    end
```

Two clean implementations:

**(a) Bellman–Ford by layers** — relax *all* edges exactly `k+1` times; after
round `i`, `dist[v]` is the cheapest cost reaching `v` using ≤ `i` edges. Snapshot
the array each round so a single round can't chain multiple edges.

```kotlin
fun findCheapestPrice(n: Int, flights: Array<IntArray>, src: Int, dst: Int, k: Int): Int {
    var dist = IntArray(n) { Int.MAX_VALUE }
    dist[src] = 0
    repeat(k + 1) {                                  // at most k stops = k+1 edges
        val next = dist.copyOf()                     // ← snapshot: use last round's values
        for (f in flights) {
            val (u, v, w) = f
            if (dist[u] != Int.MAX_VALUE && dist[u] + w < next[v]) next[v] = dist[u] + w
        }
        dist = next
    }
    return if (dist[dst] == Int.MAX_VALUE) -1 else dist[dst]
}
```

**(b) State-augmented Dijkstra** on `(cost, node, stopsLeft)` — pop by cost, but
keep expanding while `stopsLeft ≥ 0`. This is the general template for *"shortest
path with a resource budget"*.

💡 **Remember the lesson, not just the problem:** when a constraint (stops, fuel,
colour parity, keys collected) means "cheapest to a node" is no longer enough to
decide the future, **fold the constraint into the state**. This same trick powers
*shortest path visiting all keys*, *minimum cost with at most k refuels*, and many
DP-on-graph problems.

### Variant: Swim in Rising Water / Path with Minimum Effort — minimax paths

> **Path with Minimum Effort:** cost of a path is the **maximum** absolute height
> difference between adjacent cells on it; minimise that maximum.
> **Swim in Rising Water:** minimise the **maximum** cell value on a path.

These are **bottleneck / minimax** paths. The only change from Dijkstra is the
relaxation operator: instead of *adding* edge weights, take the **max** of the
running bottleneck and the new edge:

```
dist[v] = min(dist[v], max(dist[u], weight(u, v)))
```

`max` is monotonic (extending a path can only keep or raise the bottleneck), so
the popped-is-final invariant survives and Dijkstra applies unchanged.

```kotlin
import java.util.PriorityQueue

fun minimumEffortPath(heights: Array<IntArray>): Int {
    val R = heights.size; val C = heights[0].size
    val effort = Array(R) { IntArray(C) { Int.MAX_VALUE } }
    effort[0][0] = 0
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })   // [effort, r, c]
    pq.add(intArrayOf(0, 0, 0))
    val dirs = arrayOf(intArrayOf(0,1), intArrayOf(0,-1), intArrayOf(1,0), intArrayOf(-1,0))
    while (pq.isNotEmpty()) {
        val (currentEffort, r, c) = pq.poll()
        if (currentEffort > effort[r][c]) continue
        if (r == R - 1 && c == C - 1) return currentEffort
        for (d in dirs) {
            val nr = r + d[0]; val nc = c + d[1]
            if (nr in 0 until R && nc in 0 until C) {
                // newEffort = bottleneck of this route so far — max, NOT a sum.
                val newEffort = maxOf(currentEffort, Math.abs(heights[nr][nc] - heights[r][c]))
                if (newEffort < effort[nr][nc]) {
                    effort[nr][nc] = newEffort
                    pq.add(intArrayOf(newEffort, nr, nc))
                }
            }
        }
    }
    return 0
}
```

(Both problems also fall to **binary search on the answer** + BFS/union-find, or
to a **Kruskal-style union-find** that adds cells/edges in increasing weight until
source and target connect — see [minimax via union-find](#kruskals-algorithm).)

**🏭 Where this is actually used.** Every satnav and mapping app runs a
shortest-path search of this family over the road network. Link-state routing
protocols such as **OSPF** and **IS-IS** run Dijkstra on each router to build its
forwarding table.

> 📖 **Go deeper:** [CP-Algorithms · Dijkstra](https://cp-algorithms.com/graph/dijkstra.html) ·
> [VisuAlgo · Single-source shortest paths](https://visualgo.net/en/sssp) ·
> [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html)

---

## 0-1 BFS

**In one line** — When every edge weighs **0 or 1**, replace Dijkstra's heap with
a **double-ended queue**: push 0-weight neighbours to the *front*, 1-weight
neighbours to the *back*. Same shortest paths, but O(V+E).

**🌍 Real-world analogy.** A metro map where staying on the same line is *free*
(cost 0) and every line change costs one ticket (cost 1). To find the fewest
changes, you fully explore everything reachable for free *before* spending a
ticket — a deque naturally keeps the "free now" stops ahead of the "costs one"
stops.

**🧠 Why it works** ⭐ — Store `(queuedDistance, vertex)`, not just the vertex.
Ignoring stale entries, the deque's live entries are in non-decreasing distance
order. When a live `(d,u)` is popped, a 0-edge proposes distance `d`, so its target
goes to the front; a 1-edge proposes `d+1`, so its target goes to the back.

This is Dijkstra's finalisation argument specialised to weights 0/1: the first
**non-stale** pop of `u` has the smallest possible distance. A vertex may have old
entries left in the deque after being improved; comparing the queued distance with
`dist[u]` discards them without rescanning edges.

```mermaid
flowchart LR
    subgraph Deque
    F["live front: distance d"] --- M["... live d ..."] --- B["live back: distance d+1"]
    end
    Z["0-weight edge -> push FRONT (stays d)"] -.-> F
    O["1-weight edge -> push BACK (becomes d+1)"] -.-> B
    S["older queued distances may be stale<br/>skip when queuedDistance != dist(vertex)"] -.-> M
```

**🤔 In plain English**

| Action | Effect on distance | Where it goes |
|--------|--------------------|---------------|
| Traverse a 0-edge | unchanged | **front** of deque |
| Traverse a 1-edge | +1 | **back** of deque |
| Pop from front | smallest live tentative distance | skip if stale; otherwise finalise |

**Kotlin template:**

```kotlin
fun zeroOneBfs(n: Int, adj: Array<MutableList<IntArray>>, src: Int): IntArray {
    val dist = IntArray(n) { Int.MAX_VALUE }
    dist[src] = 0
    // Kotlin's ArrayDeque is a double-ended queue: O(1) push/pop at either end.
    val deque = ArrayDeque<IntArray>()              // entry = [queuedDistance, vertex]
    deque.addFirst(intArrayOf(0, src))
    while (deque.isNotEmpty()) {
        val (queuedDistance, u) = deque.removeFirst()
        if (queuedDistance != dist[u]) continue     // stale entry from an older, worse route
        for (e in adj[u]) {
            val v = e[0]; val w = e[1]   // w is 0 or 1
            require(w == 0 || w == 1) { "0-1 BFS requires edge weights 0 or 1" }
            val nextDistance = queuedDistance + w
            if (nextDistance < dist[v]) {
                dist[v] = nextDistance
                val entry = intArrayOf(nextDistance, v)
                if (w == 0) deque.addFirst(entry) else deque.addLast(entry)  // ← the whole trick
            }
        }
    }
    return dist
}
```

**⏱️ Complexity** — **Time O(V + E)**, **space O(V+E)** in the duplicate-entry
presentation above. Every vertex has one live final pop, so its adjacency list is
scanned once; stale entries are bounded by successful relaxations, at most O(E).
Implementations that remove old deque entries can reduce queue space to O(V).

**🎯 How to recognise it** — a grid or graph where moves are "free vs costs one":
*flip the fewest cells*, *fewest direction changes*, *minimum obstacles to remove*
(LeetCode 1293 *Shortest Path in a Grid with Obstacles Elimination* is close;
1368 *Minimum Cost to Make at Least One Valid Path in a Grid* is the canonical
0-1 BFS).

**🐛 Bugs & edge cases** — pushing to the wrong end (0→back, 1→front) silently
returns non-shortest paths; forgetting the improvement check `nextDistance < dist[v]`
lets a vertex thrash.

**🏭 Where this is actually used.** Grid pathfinding in games and robot motion
planning, wherever some moves are free and others cost exactly one — continuing
straight versus turning, or sliding along a wall versus stepping off it.

> 📖 **Go deeper:** [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/) ·
> [CP-Algorithms · Breadth-first search](https://cp-algorithms.com/graph/breadth-first-search.html) ·
> [26 · Templates §9 Graphs](26-templates.md#9-graphs)

---

## Bellman–Ford

**In one line** — **Bellman–Ford** (Richard Bellman and Lester Ford Jr.): relax
**every** edge, **V−1** times. No greedy, no heap — brute relaxation that is
immune to negative edges and can **detect negative cycles**.

**🌍 Real-world analogy.** Currency arbitrage. Each "edge" is an exchange rate;
negative-weight cycles are money-printing loops. Bellman–Ford is the auditor who
re-checks *every* conversion repeatedly until nothing improves — and if something
*still* improves after the books should have settled, they've found the illegal
money loop.

**🧠 Why it works** ⭐ — **Invariant for the in-place code below:** *after round
`i`, every path with at most `i` edges has had a chance to set its endpoint's
distance.* In-place updates may discover a path with **more** than `i` edges early
when its edges happen to appear in helpful order, so do not claim exact
edge-layer semantics unless each round reads from a snapshot.

**Base case.** Before any round, only `dist[src] = 0` — a path of zero edges.

**Inductive step.** Take any path of at most `i` edges. Its prefix to the
predecessor `u` has at most `i−1` edges and was therefore available by the
previous round; round `i` scans edge `u→v`, so the full path can relax `v`.

Extra in-place improvements are also the costs of real walks, so when no
reachable negative cycle exists they cannot undercut the true shortest path — and
a reachable negative cycle is caught by the extra detection pass.

A shortest path in a graph with **no negative cycle** is *simple* (no repeated
vertex), hence has at most **V−1 edges**. So after **V−1 rounds** every shortest
distance is final.

**Negative-cycle detection** falls out for free: run **one more** (the V-th) round.
If any edge still relaxes, some shortest "path" is still shrinking after V−1
edges — only possible if a **negative cycle** is reachable from the source.

```mermaid
flowchart TD
    A["Round i = 1..V-1"] --> B["For EVERY edge (u,v,w):<br/>if dist(u)+w < dist(v): relax"]
    B --> A
    A --> C["Round V (extra):<br/>any edge still relaxes?"]
    C -->|Yes| D["Negative cycle reachable"]
    C -->|No| E["All distances final"]
```

**🤔 In plain English**

| Concept | Meaning |
|---------|---------|
| "relax all edges" | one full sweep over the edge list, updating any it can improve |
| V−1 rounds | the longest a *simple* shortest path can be |
| the V-th round | a tripwire: if it fires, there's a negative cycle |

**Kotlin template:**

```kotlin
// edges: array of [u, v, w]. Returns dist[], or null if a negative cycle is reachable.
fun bellmanFord(n: Int, edges: Array<IntArray>, src: Int): LongArray? {
    // `inf` is the "not reached yet / unreachable" sentinel — a stand-in for ∞.
    // It is NOT Long.MAX_VALUE: dividing by 4 leaves headroom so that a guarded
    // dist[u] + w can never silently wrap around to a negative number.
    val inf = Long.MAX_VALUE / 4
    val dist = LongArray(n) { inf }
    dist[src] = 0L
    for (round in 1 until n) {                         // V-1 rounds
        var changed = false
        for (e in edges) {
            val (u, v, w) = e
            if (dist[u] == inf) continue
            val candidate = dist[u] + w.toLong()       // safe under the stated finite-path bound
            if (candidate < dist[v]) {
                dist[v] = candidate
                changed = true
            }
        }
        if (!changed) break                            // early exit: converged
    }
    for (e in edges) {                                 // V-th round: detection
        val (u, v, w) = e
        if (dist[u] != inf && dist[u] + w.toLong() < dist[v]) return null  // neg cycle
    }
    return dist
}
```

Precondition: every finite simple-path distance fits strictly inside
`(-inf, inf)`. Using `Long.MAX_VALUE / 4` leaves room for guarded additions while
keeping the sentinel distinct from real distances.

**Dry run** on 5 vertices, `src = 0`, with a negative edge. The edge list is
deliberately given in a *bad* order so each round advances exactly one layer:
`3→4 = 2`, `2→3 = −1`, `1→2 = 3`, `0→1 = 6`, `0→2 = 7`.

```mermaid
flowchart LR
    V0((0)) -->|6| V1((1))
    V0 -->|7| V2((2))
    V1 -->|3| V2
    V2 -->|"-1"| V3((3))
    V3 -->|2| V4((4))
```

| round | edges that relaxed | `dist` `[0,1,2,3,4]` after | `changed` |
|---|---|---|---|
| init | — | `[0, inf, inf, inf, inf]` | — |
| 1 | `0→1` (6), `0→2` (7); the other three start from `inf` and are skipped | `[0, 6, 7, inf, inf]` | `true` |
| 2 | `2→3` (7 + (−1) = 6) | `[0, 6, 7, 6, inf]` | `true` |
| 3 | `3→4` (6 + 2 = 8) | `[0, 6, 7, 6, 8]` | `true` |
| 4 | none — the `if (!changed) break` fires | `[0, 6, 7, 6, 8]` | `false` |

Detection pass: no edge relaxes, so there is no reachable negative cycle and the
function returns `[0, 6, 7, 6, 8]`. ✓ Note `0→1→2` costs `9` and loses to the
direct `0→2 = 7`, and that the single negative edge `2→3` is handled without any
special case.

> 💡 If you now add the edge `4→2 = −9`, the cycle `2→3→4→2` has weight
> `−1 + 2 − 9 = −8`. Distances would keep shrinking, the V-th round would still
> find a relaxable edge, and the function would correctly return `null`.

**⏱️ Complexity** — **Time O(V·E)** (V−1 sweeps of E edges), **space O(V)**. Slower
than Dijkstra, but it's the price of handling negatives.

**🎯 How to recognise it** — **negative** weights present; *detect a negative
cycle*; *arbitrage*; "at most k edges" (the layered variant — see
[Cheapest Flights](#variant-cheapest-flights-within-k-stops-the-state-augmentation-lesson)).

**🐛 Bugs & edge cases** — use `Long`, keep `inf` well below `Long.MAX_VALUE`, and
never add from an infinite state. To recover *which* vertices are poisoned by a
negative cycle, run extra rounds and mark everything reachable from a relaxed
vertex as `-∞`.

**🎤 How interviewers probe it** — *"How do you know V−1 rounds suffice?"* (simple
path ≤ V−1 edges); *"How do you detect a negative cycle?"* (V-th round);
*"Optimise the average case?"* → **SPFA** (Shortest Path Faster Algorithm): a
queue-based Bellman–Ford that only re-relaxes vertices whose distance just changed.
Often fast in practice but **still O(V·E) worst case** — mention it, don't rely on
it.

**🏭 Where this is actually used.** Distance-vector routing protocols such as
**RIP** are Bellman–Ford run in a distributed way, one router at a time. Trading
systems use the negative-cycle test to detect **currency arbitrage** — a loop of
exchange rates whose product exceeds 1.

> 📖 **Go deeper:** [CP-Algorithms · Bellman–Ford](https://cp-algorithms.com/graph/bellman_ford.html) ·
> [VisuAlgo · Single-source shortest paths](https://visualgo.net/en/sssp) ·
> [USACO Guide · Shortest paths](https://usaco.guide/gold/shortest-paths)

---

## Floyd–Warshall

**In one line** — **Floyd–Warshall** (Robert Floyd and Stephen Warshall): all-pairs
shortest paths by dynamic programming over *"which intermediate vertices am I
allowed to route through?"* — three nested loops, `k` **outermost**.

**🌍 Real-world analogy.** A flight-connections table. You start with only direct
flights, then ask: *"if I'm allowed a layover in city 0, does any route get
shorter?"* Update the table. *"Now also allow layovers in city 1…"* After you've
allowed every city as a possible layover, the table holds every optimal route.

**🧠 Why it works** ⭐ — Let `D_k[i][j]` be the shortest `i→j` distance when only
vertices `{0, 1, …, k−1}` may be used as **intermediates**. Thus `D_0` contains
only direct edges (and zeroes on the diagonal).

When the outer loop considers vertex `k`, the next stage is:

`D_{k+1}[i][j] = min(D_k[i][j], D_k[i][k] + D_k[k][j])`.

The best route either does not use new intermediate `k`, or uses it and splits
into `i→k` plus `k→j`; both halves use only earlier intermediates `{0..k−1}`.

**⚠️ Why the `k` loop MUST be outermost.**

1. Stage `D_{k+1}` depends on the *completed* stage `D_k`. Making `k` the outer
   loop finishes every route that uses only earlier intermediates before it
   introduces vertex `k` at all.
2. We can still collapse the stages into a **single 2D array updated in place**,
   because `D_k[i][k]` and `D_k[k][j]` are never improved by allowing `k` as an
   intermediate — routing `i→k` through `k` itself is pointless, and
   `D_k[k][k] = 0` when there is no negative cycle. Those two cells therefore hold
   the same value this round as last round.
3. Put `k` inside, and stages mix before `D_k` is complete: the recurrence no
   longer describes what the array actually contains, and answers come out wrong.

```mermaid
flowchart TD
    K["for k in 0..V-1  (INTERMEDIATE, outermost)"] --> I["for i in 0..V-1  (source)"]
    I --> J["for j in 0..V-1  (target)"]
    J --> U["dist(i,j) = min(dist(i,j), dist(i,k) + dist(k,j))"]
```

**🤔 In plain English**

| Symbol | Meaning |
|--------|---------|
| `k` (outer) | "allowed to use vertices `0..k` as stopovers" |
| `dist[i][k] + dist[k][j]` | best route from `i` to `j` that *goes through* `k` |
| after all `k` | every stopover allowed → every pair optimal |

**Kotlin template:**

```kotlin
fun floydWarshall(n: Int, w: Array<LongArray>): Array<LongArray> {
    val inf = Long.MAX_VALUE / 4                     // the "no route" sentinel, with add headroom
    val dist = Array(n) { i -> w[i].copyOf() }       // w[i][j]=inf if no edge, 0 on diagonal
    for (k in 0 until n)                  // ← intermediate: OUTERMOST
        for (i in 0 until n)
            for (j in 0 until n) {
                if (dist[i][k] == inf || dist[k][j] == inf) continue
                val throughK = dist[i][k] + dist[k][j]      // safe when finite paths stay in (-inf, inf)
                if (throughK < dist[i][j]) dist[i][j] = throughK
            }
    // Negative cycle iff any dist[i][i] < 0 after the loops.
    return dist
}
```

The caller should use the same `inf = Long.MAX_VALUE / 4` sentinel when building
`w`. The finite guards are required: “no path + no path” is not a candidate route.

**⏱️ Complexity** — **Time O(V³)**, **space O(V²)**. Perfectly fine for **small,
dense** graphs (V up to a few hundred). For sparse graphs, V Dijkstras beat it.

**Transitive closure** — swap `min/+` for `OR/AND`:
`reach[i][j] = reach[i][j] || (reach[i][k] && reach[k][j])`. Same triple loop
answers *"is j reachable from i?"* for all pairs
(the Floyd–Warshall/Warshall reachability variant).

**🎯 How to recognise it** — *all-pairs* shortest paths; **small V**; "find the
city with the fewest reachable neighbours within a distance threshold" (LeetCode
1334); dense graph; you need the whole distance matrix.

**🐛 Bugs & edge cases** — `k` not outermost (wrong answers); overflow from adding
two `INF`s; forgetting the diagonal is 0; negative cycle shows up as a negative
diagonal.

**🏭 Where this is actually used.** Anywhere a small, dense distance matrix is
computed once and then queried constantly — transit journey-time tables, and the
**transitive-closure** (reachability) step inside static analysers and query
planners, which is the same triple loop with `min/+` swapped for `OR/AND`.

> 📖 **Go deeper:** [CP-Algorithms · Floyd–Warshall](https://cp-algorithms.com/graph/all-pair-shortest-path-floyd-warshall.html) ·
> [17 · DP — the universal 5-step recipe](17-dynamic-programming.md#the-universal-5-step-recipe)

---

## Shortest and longest path in a DAG

**In one line** — On a **Directed Acyclic Graph**, process vertices in
**topological order** and relax edges once; every vertex is final when you reach
it — even with negative weights — in **O(V+E)**.

**🌍 Real-world analogy.** A project schedule of tasks with dependencies. Because
a task can't start before its prerequisites, if you tackle tasks in dependency
order, by the time you reach a task you already know the earliest/latest it can
happen. No cycles means no chicken-and-egg, so no iteration is needed.

**🧠 Why it works** ⭐ — In topological order, **every predecessor of `v` is
processed before `v`**. So when we relax `v`'s incoming edges (equivalently, relax
outgoing edges as we visit each `u`), `dist[u]` is already final. One pass suffices
— no need for Dijkstra's heap or Bellman–Ford's V−1 rounds. Negative weights are
fine because acyclicity guarantees finiteness (no negative cycle can exist).

```mermaid
flowchart LR
    A["Topological sort<br/>(Kahn or DFS)"] --> B["Visit vertices in that order"]
    B --> C["For each u, relax every edge u->v:<br/>dist(v) = min(dist(v), dist(u)+w)"]
    C --> D["Each dist(v) final when u..preds done"]
```

**Kotlin template (shortest path):**

```kotlin
fun dagShortestPath(n: Int, adj: Array<MutableList<IntArray>>, src: Int): LongArray {
    val indeg = IntArray(n)
    for (u in 0 until n) for (e in adj[u]) indeg[e[0]]++
    val order = ArrayList<Int>(n)
    val q = ArrayDeque<Int>()
    for (u in 0 until n) if (indeg[u] == 0) q.addLast(u)
    while (q.isNotEmpty()) {                          // Kahn's topological sort
        val u = q.removeFirst(); order.add(u)
        for (e in adj[u]) if (--indeg[e[0]] == 0) q.addLast(e[0])
    }
    require(order.size == n) { "Graph must be acyclic" }
    val inf = Long.MAX_VALUE / 4                      // "unreachable" sentinel, not Long.MAX_VALUE
    val dist = LongArray(n) { inf }
    dist[src] = 0L
    for (u in order) {                                // relax in topo order
        if (dist[u] == inf) continue
        for (e in adj[u]) {
            val candidate = dist[u] + e[1].toLong()
            if (candidate < dist[e[0]]) dist[e[0]] = candidate
        }
    }
    return dist
}
```

As with Bellman–Ford, choose `inf` so every finite path value fits strictly inside
`(-inf, inf)`; the finite-state guard prevents adding the sentinel.

**Longest path in a DAG** — flip the relaxation to `max` (start `dist` at `-∞`
except the source, or at `0` everywhere if any start is allowed), use `Long`, and
skip unreachable `-∞` states before adding. **Same O(V+E).**

**⚠️ Why longest path is easy on a DAG but NP-hard in general.** In a general
graph, "longest **simple** path" contains the **Hamiltonian path** problem as a
special case (a Hamiltonian path is a simple path of length V−1) — and Hamiltonian
path is NP-complete. Worse, if you allow *repeated* vertices and there's any
positive-weight cycle, the "longest path" is unbounded (loop forever). A DAG has
**no cycles**, so paths are automatically simple and finite, and the topo-order DP
nails the optimum in linear time. The absence of cycles is the entire difference.

**🎯 How to recognise it** — the graph is (or can be made) acyclic: *course
prerequisites*, *build order*, *task scheduling*, *DP where subproblems form a
dependency order*. This is the **bridge to
[dynamic programming](#topological-order-dp--the-bridge-to-dp)**: most DP *is*
longest/shortest path on the implicit DAG of subproblems.

**🏭 Where this is actually used.** Project-management tools compute a schedule's
**critical path** exactly this way — the longest path through the task DAG is the
shortest possible project duration, and every task on it is one that cannot slip
without delaying delivery.

> 📖 **Go deeper:** [CP-Algorithms · Topological sort](https://cp-algorithms.com/graph/topological-sort.html) ·
> [13 · Topological sort](13-graphs-fundamentals.md#topological-sort) ·
> [17 · DP — the universal 5-step recipe](17-dynamic-programming.md#the-universal-5-step-recipe)

---

## MST — the cut and cycle properties

A **Minimum Spanning Tree** of a connected, undirected, weighted graph is a subset
of edges that connects all `V` vertices with **no cycle** and **minimum total
weight** (exactly `V−1` edges). Both classic algorithms — Kruskal and Prim — are
*greedy*, and both are correct for the **same** reason: two structural facts about
MSTs. Learn the properties; the algorithms are corollaries.

**🌍 Real-world analogy.** You must run a single water pipe to every house in a
village, and you are paying by the metre. You do not care how long any one
household's route to the reservoir ends up being — only that the **total** length
of trench you dig is as small as possible. The cut property is the surveyor's rule
"the cheapest trench leaving the already-plumbed part of the village is always
safe to dig"; the cycle property is "never dig a trench that closes a loop, because
the most expensive trench on that loop was wasted money."

### The cut property (why we can safely *add* an edge)

> **A *cut* is any split of the vertices into two non-empty groups `S` and
> `V∖S`. The minimum-weight edge crossing that cut belongs to some MST.**

**Proof sketch (exchange argument).** Let `e` be a lightest edge crossing the cut,
and suppose an MST `T` doesn't contain `e`. Adding `e` to `T` creates exactly one
cycle. That cycle must cross the cut an **even** number of times (it leaves and
returns), so it contains **another** crossing edge `f ≠ e`. Since `e` is a lightest
crossing edge, `w(e) ≤ w(f)`. Swap: `T' = T − f + e` is still a spanning tree and
`w(T') = w(T) − w(f) + w(e) ≤ w(T)`. So `T'` is also an MST, and it contains `e`. ∎

### The cycle property (why we can safely *reject* an edge)

> **For any cycle, a strictly-heaviest edge on that cycle is in *no* MST.**

**Proof sketch.** If an MST contained that heaviest cycle edge `e`, deleting `e`
splits the tree into two components. The rest of the cycle must reconnect them via
some other edge `f` with `w(f) < w(e)`. Then `T − e + f` is a spanning tree of
smaller weight — contradicting minimality. ∎

```mermaid
flowchart LR
    subgraph "Cut property: ADD the lightest crossing edge"
    S1["S = {A, B}"] -. "lightest crossing edge -> in MST" .- T1["V\\S = {C, D}"]
    end
    subgraph "Cycle property: REJECT the heaviest cycle edge"
    X["heaviest edge on a cycle -> in no MST"]
    end
```

**🤔 In plain English**

| Property | Greedy licence it grants | Powers |
|----------|--------------------------|--------|
| **Cut** | "the cheapest edge leaving this group is safe to take" | **Prim** (grow one group), **Kruskal** (each added edge is cheapest across the cut between its two trees) |
| **Cycle** | "the most expensive edge on a loop is safe to drop" | **Kruskal** (skip an edge that would close a cycle) |

💡 These are a **matroid** phenomenon: forests form a matroid, and the greedy
algorithm is optimal on any matroid. That's the deep "why Kruskal works" — see the
[greedy chapter](16-greedy.md#greedy-and-the-matroid-cut-property-intuition).

**🏭 Where this is actually used.** Minimum spanning trees lay telecommunications
cable, power lines and pipelines at minimum total cost, and route wiring on
circuit boards. They are also the backbone of **single-linkage clustering** in
data analysis.

> 📖 **Go deeper:** [Wikipedia · Matroid](https://en.wikipedia.org/wiki/Matroid) ·
> [16 · Greedy and the matroid cut property](16-greedy.md#greedy-and-the-matroid-cut-property-intuition) ·
> [VisuAlgo · Minimum spanning tree](https://visualgo.net/en/mst)

---

## Union-Find (operationally)

Kruskal's algorithm, next, has to answer one question thousands of times — *"are
these two vertices already in the same piece of my part-built forest?"* — so the
structure that answers it comes first.

**In one line** — Union-Find (also called **disjoint-set union**, abbreviated
**DSU**) maintains a partition of elements into non-overlapping sets under two
near-O(1) operations: `find(x)` ("which set is `x` in?") and `union(a, b)`
("merge these two sets").

**🌍 Real-world analogy.** Company mergers. Every company has exactly one CEO;
`find` walks an employee up the management chain until it reaches that CEO, and
`union` merges two companies by making one CEO report to the other. Two people
work for the same company precisely when they reach the same CEO.

**🧠 Why it works — the mechanism, step by step.**

1. Each element points at a **parent**; following parents ends at a **root**,
   and the root *is* the set's identity. Same root ⇒ same set.
2. **Path compression:** after `find` locates the root, it walks the path a
   second time and re-points every node it passed straight at the root, so the
   next `find` on any of them is one hop.
3. **Union by rank:** when merging, hang the shallower tree under the deeper one.
   `rank` is an upper bound on a root's height; it only grows when two equal-rank
   trees merge, which keeps trees flat.

**The `DSU` class used throughout this chapter:**

```kotlin
// DSU = disjoint-set union, the data structure behind Union-Find.
class DSU(n: Int) {
    val parent = IntArray(n) { it }   // parent[x] == x means x is its own set's root
    val rank = IntArray(n)            // an upper bound on a root's tree height

    /** Returns the root of x's set, flattening every node on the way. */
    fun find(x: Int): Int {
        var root = x
        while (parent[root] != root) root = parent[root]   // 1. walk up to the root
        var cur = x
        while (parent[cur] != cur) {                       // 2. path compression
            val next = parent[cur]
            parent[cur] = root
            cur = next
        }
        return root
    }

    /** Merges the two sets; returns false if a and b were already together. */
    fun union(a: Int, b: Int): Boolean {
        val rootA = find(a); val rootB = find(b)
        if (rootA == rootB) return false
        when {                                   // union by rank: shallower hangs under deeper
            rank[rootA] < rank[rootB] -> parent[rootA] = rootB
            rank[rootA] > rank[rootB] -> parent[rootB] = rootA
            else -> { parent[rootB] = rootA; rank[rootA]++ }
        }
        return true
    }
}
```

**Dry run** on `union(0,1)`, `union(2,3)`, `union(1,2)`, `union(0,3)` over
`{0,1,2,3}`:

| call | roots found | action | `parent` after | components |
|---|---|---|---|---:|
| init | — | — | `[0,1,2,3]` | 4 |
| `union(0,1)` | `0`, `1` | equal rank → `1` under `0`, `rank[0]=1` | `[0,0,2,3]` | 3 |
| `union(2,3)` | `2`, `3` | equal rank → `3` under `2`, `rank[2]=1` | `[0,0,2,2]` | 2 |
| `union(1,2)` | `0`, `2` | equal rank → `2` under `0`, `rank[0]=2` | `[0,0,0,2]` | 1 |
| `union(0,3)` | `0`, `0` | already joined → returns `false` | `[0,0,0,0]` | 1 |

The last call returns **`false`** — and `find(3)` compressed `3` straight onto
root `0` on its way. ✓ That `false` is not a failure; it is the cycle signal
Kruskal relies on.

**⏱️ Complexity** — with path compression **and** union by rank, `m` operations on
`n` elements run in **O(m · α(n))**, where `α` (the inverse Ackermann function) is
≤ 4 for any input that fits in memory. Treat it as **amortised constant** —
*amortised* meaning "averaged over the whole sequence of operations", since one
individual `find` may still walk a long path before compressing it. Space is
**O(n)**.

The deeper treatment — the `α(n)` proof, union-by-rank vs union-by-size, and
rollback/persistent DSU — lives in
[20 · Advanced Data Structures](20-advanced-data-structures.md#-union-find-disjoint-set-union).

**🎯 Where it shows up (all one-liners once you see DSU):**

| Problem | # | How DSU solves it |
|---------|---|-------------------|
| [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | 547 | Union directly-connected cities; count distinct roots. |
| [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | 684 | The first edge whose `union` returns `false` (endpoints already joined) is the one that closes a cycle. |
| [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | 721 | Union emails that share an account; group by root; sort each group. |
| **Number of Connected Components** | 323 | `n − (successful unions)`. |
| [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) | 261 | Valid iff exactly `n−1` edges **and** no `union` ever returns `false` (no cycle). |
| [Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) | 990 | Union all `a==b`; then check no `a!=b` pair shares a root. |
| **Most Stones Removed** | 947 | Union stones sharing a row or column; answer = `n − #components`. |

**Cycle detection with DSU** — while adding undirected edges, if `union(u, v)`
finds `u` and `v` *already* in the same set, this edge **creates a cycle**. That
single fact solves *Redundant Connection*, *Graph Valid Tree*, and the cycle check
inside Kruskal — which is the next section.

> ⚠️ Plain DSU only ever **merges**. It cannot split a set again, and it cannot
> represent one-way reachability, so it is the wrong tool for directed graphs and
> for "remove this edge, now what?" queries.

**🏭 Where this is actually used.** It is the engine inside Kruskal's MST for
network design, inside **connected-component labelling** for image segmentation,
and inside **percolation** models in physics, which ask at what density a random
medium first conducts from one side to the other.

> 📖 **Go deeper:** [CP-Algorithms · Disjoint set union](https://cp-algorithms.com/data_structures/disjoint_set_union.html) ·
> [VisuAlgo · Union-Find (UFDS)](https://visualgo.net/en/ufds) ·
> [20 · Union-Find in depth](20-advanced-data-structures.md#-union-find-disjoint-set-union)

---

## Kruskal's algorithm

**In one line** — **Kruskal's algorithm** (Joseph Kruskal, 1956): sort all edges
ascending; add each edge that connects two *different* components (checked with
the **Union-Find** structure above); stop at `V−1` edges.

**🌍 Real-world analogy.** Laying the cheapest possible fibre between towns. Rank
every candidate cable by cost, lay them cheapest-first, but **skip** any cable
whose two endpoints are already linked (directly or indirectly) — that would waste
money closing a loop.

**🧠 Why it works** ⭐ — Maintain this invariant:

> **The selected forest `F` can be extended to at least one MST.**

When edge `e=(u,v)` joins two different DSU components, consider the cut formed by
one of those components. No lighter edge can cross that cut—such an edge would
have been processed earlier and would already have joined the components.
Therefore `e` is a minimum-weight crossing edge (possibly tied), and the cut
property lets us choose an MST that contains `F + e`.

When `e` is rejected, `u` and `v` are already connected by edges in `F`, so adding
`e` would create a cycle and `F` stays unchanged. With equal weights, do **not**
claim the rejected edge belongs to no MST: it may appear in a different MST, but
the invariant guarantees some MST extends the choices already made without it.

```mermaid
flowchart TD
    A["Sort edges by weight ascending"] --> B["For each edge (u,v,w):"]
    B --> C{"find(u) == find(v)?"}
    C -->|"Yes (same tree)"| D["Skip - would make a cycle"]
    C -->|"No"| E["union(u,v); add to MST"]
    D --> B
    E --> F{"V-1 edges chosen?"}
    F -->|No| B
    F -->|Yes| G["Done"]
```

**Kotlin template** (uses the `DSU` class from the
[Union-Find section](#union-find-operationally)):

```kotlin
// Uses the `DSU` class from the Union-Find section above — paste it alongside to run this.
// edges: array of [u, v, w]. Returns null if no spanning tree exists.
fun kruskal(n: Int, edges: Array<IntArray>): Long? {
    if (n == 0) return 0L
    edges.sortBy { it[2] }                         // 1. cheapest edge first, O(E log E)
    val unionFind = DSU(n)                         // 2. one component per vertex
    var total = 0L; var used = 0
    for (e in edges) {                             // 3. accept or reject each edge in turn
        if (unionFind.union(e[0], e[1])) {         // true = it joined two components
            total += e[2].toLong(); used++
            if (used == n - 1) break               // a spanning tree has exactly V-1 edges
        }
    }
    return if (used == n - 1) total else null
}
```

`null` means disconnected. It is safer than `-1`, which could also be a valid MST
total when negative edge weights are allowed.

**Dry run** on the 5-vertex graph `A=0, B=1, C=2, D=3, E=4` with edges
`AB=1, CD=2, BC=3, AC=4, DE=5, BE=6`:

```mermaid
flowchart LR
    A((A)) ---|1| B((B))
    C((C)) ---|2| D((D))
    B ---|3| C
    A ---|4| C
    D ---|5| E((E))
    B ---|6| E
```

Sorted order is already `AB=1, CD=2, BC=3, AC=4, DE=5, BE=6`:

| edge | `union` result | why | components after | `used` / `total` |
|---|---|---|---|---|
| `AB=1` | `true` | different roots | `{A,B} {C} {D} {E}` | 1 / 1 |
| `CD=2` | `true` | different roots | `{A,B} {C,D} {E}` | 2 / 3 |
| `BC=3` | `true` | different roots | `{A,B,C,D} {E}` | 3 / 6 |
| `AC=4` | `false` | `find(A) == find(C)` → **cycle**, reject | unchanged | 3 / 6 |
| `DE=5` | `true` | different roots | `{A,B,C,D,E}` | 4 / 11 |
| `BE=6` | — | loop stops: `used == n-1 == 4` | — | 4 / 11 |

MST = `{AB, CD, BC, DE}`, total weight **`11`**. ✓ Note `AC=4` was rejected even
though `BE=6` is heavier — Kruskal rejects on **connectivity**, never on weight.

**⏱️ Complexity** — **Time O(E log E)** dominated by the sort (`log E = O(log V)`);
the Union-Find operations add only near-constant `O(E·α(V))`. DSU uses O(V)
space; on Kotlin/JVM, `Array<IntArray>.sortBy` may additionally use O(E)
temporary object-sort storage.

**🎯 How to recognise it** — "connect all X with minimum total cost", edges given
as a list, **sparse** graph. *Min cost to connect all points/cities*, *most stones
removed*, network-building problems.

### Minimax via Kruskal (bonus)

To get the **minimum possible maximum edge** between `s` and `t` (bottleneck
shortest path), add edges in increasing weight with Union-Find and stop the moment
`find(s) == find(t)` — the last edge added is the answer. This is the union-find
alternative for *Path with Minimum Effort* and *Swim in Rising Water*.

**🏭 Where this is actually used.** The textbook application is laying cable or
pipeline between towns for the least total cost. The same sorted-edge sweep drives
**single-linkage clustering**: stop early, and the components you are left with
are the clusters.

> 📖 **Go deeper:** [CP-Algorithms · Kruskal's MST](https://cp-algorithms.com/graph/mst_kruskal.html) ·
> [VisuAlgo · Minimum spanning tree](https://visualgo.net/en/mst) ·
> [26 · Templates §10 Union-Find](26-templates.md#10-union-find)

---

## Prim's algorithm

**In one line** — **Prim's algorithm** (Robert C. Prim, 1957): grow **one** tree
from an arbitrary start vertex, repeatedly pulling in the **cheapest edge that
leaves the tree** (via a min-heap), until all vertices are in.

**🌍 Real-world analogy.** A power grid expanding outward from one station. At
each step you build the single cheapest line that reaches a **not-yet-powered**
town, never a town you already power.

**🧠 Why it works** ⭐ — Let `S` be the set of vertices already in the tree. The
cheapest edge leaving `S` is the lightest edge across the cut `(S, V∖S)` → **cut
property** ⇒ it's in some MST. Adding it grows `S` by one and preserves the
invariant *"the current tree is a subtree of some MST"*. After `V−1` additions the
tree spans everything.

```mermaid
flowchart TD
    A["Start: tree S = {any vertex}"] --> B["Min-heap of edges leaving S"]
    B --> C["Pop the lightest edge (u in S, v not in S)"]
    C --> D{"v already in S?"}
    D -->|Yes| B
    D -->|No| E["Add v to S; add edge to MST;<br/>push v's outgoing edges"]
    E --> F{"All vertices in S?"}
    F -->|No| B
    F -->|Yes| G["Done"]
```

**Kotlin template (lazy Prim with a heap):**

```kotlin
import java.util.PriorityQueue

fun prim(n: Int, adj: Array<MutableList<IntArray>>): Long? {
    if (n == 0) return 0L
    val inTree = BooleanArray(n)
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })   // [weight, vertex]
    pq.add(intArrayOf(0, 0))                                // start at vertex 0, cost 0
    var total = 0L; var count = 0
    while (pq.isNotEmpty() && count < n) {
        val (w, u) = pq.poll()
        if (inTree[u]) continue                             // lazy deletion
        inTree[u] = true; total += w.toLong(); count++
        for (e in adj[u]) if (!inTree[e[0]]) pq.add(intArrayOf(e[1], e[0]))
    }
    return if (count == n) total else null
}
```

Again, `null` means the graph is disconnected; every numeric `Long`, including
`-1`, remains available as a legitimate total weight.

**Dry run** on the **same graph Kruskal just used** — `A=0, B=1, C=2, D=3, E=4`
with undirected edges `AB=1, CD=2, BC=3, AC=4, DE=5, BE=6` — starting at `A`:

| pop `(w, u)` | `inTree[u]` already? | edges pushed (to vertices outside the tree) | tree after | `total` |
|---|---|---|---|---:|
| `(0, A)` | no | `(1,B)`, `(4,C)` | `{A}` | 0 |
| `(1, B)` | no | `(3,C)`, `(6,E)` | `{A,B}` | 1 |
| `(3, C)` | no | `(2,D)` | `{A,B,C}` | 4 |
| `(2, D)` | no | `(5,E)` | `{A,B,C,D}` | 6 |
| `(4, C)` | **yes** → `continue` (lazy deletion) | none | unchanged | 6 |
| `(5, E)` | no | none left | `{A,B,C,D,E}` | **11** |

`count == n == 5`, so the loop ends and Prim returns **`11`** — the *same* total
as Kruskal, reached by a different edge order (`AB, BC, CD, DE`). ✓ That is the
point: an MST's **weight** is unique even when the chosen edge set is not.

> ⚠️ Prim pushes an entry per *edge*, so a vertex can sit in the heap several
> times at different weights. The `if (inTree[u]) continue` line is what makes
> those duplicates harmless — drop it and you will add a vertex twice.

**⏱️ Complexity** — **Heap Prim: O(E log V)**. **Space O(V+E)**. With an
adjacency-matrix + array-scan (no heap) it's **O(V²)**, which *beats* the heap on
**dense** graphs. A Fibonacci-heap Prim is O(E + V log V) — theoretical.

### Kruskal vs Prim — which to reach for

| | **Kruskal** | **Prim (heap)** | **Prim (array)** |
|---|-------------|-----------------|------------------|
| Idea | sort edges, union-find | grow one tree, min-heap | grow one tree, scan |
| Time | O(E log E) | O(E log V) | O(V²) |
| Best when | **sparse** (E ≈ V) | medium | **dense** (E ≈ V²) |
| Needs | Union-Find | priority queue | just arrays |
| Edge list vs adjacency | edge list | adjacency list | adjacency matrix |

**Rule of thumb:** *edges given as a list / sparse → Kruskal; dense adjacency
matrix → Prim (array). Both are correct; pick by graph density and input format.*

### MST problems worth internalising

| Problem | # | Trick |
|---------|---|-------|
| [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | 1584 | Complete graph, weights = Manhattan distance; Prim O(V²) is ideal (dense). |
| [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) | 1135 | Plain Kruskal; return −1 if fewer than V−1 edges used. |
| [Optimize Water Distribution in a Village](https://leetcode.com/problems/optimize-water-distribution-in-a-village/) | 1168 | **Virtual-node trick**: model each well as an edge from a super-source node 0 to the house with weight = well cost, then MST over houses + node 0. |
| **Find Critical and Pseudo-Critical Edges in MST** | 1489 | For each edge: *critical* = MST weight rises (or graph disconnects) if you **forbid** it; *pseudo-critical* = MST weight stays the same if you **force** it in. Compute a baseline MST weight, then re-run Kruskal excluding / pre-including each edge. |

💡 **The virtual-node trick** (problem 1168) is a reusable modelling move: when
each node has an *individual* cost as well as pairwise connection costs, invent a
single super-node and turn the individual costs into edges to it. Then the problem
is a plain MST.

**🏭 Where this is actually used.** Preferred wherever the graph is dense or
geometric and the edge list would be enormous — connecting every pad on a circuit
board, or every building on a campus, where any two points could in principle be
joined.

> 📖 **Go deeper:** [VisuAlgo · Minimum spanning tree](https://visualgo.net/en/mst) ·
> [26 · Templates §9 Graphs](26-templates.md#9-graphs) ·
> [12 · The Kotlin/JVM PriorityQueue API](12-heaps-and-priority-queues.md#the-kotlinjvm-priorityqueue-api)

---

## Strongly connected components

**In one line** — In a **directed** graph, a **strongly connected component (SCC)**
is a maximal set of vertices where **everyone can reach everyone** (mutually
reachable). Collapsing each SCC to a single node turns any digraph into a **DAG**
— that collapsed graph is called the **condensation**.

**🌍 Real-world analogy.** A city centre of one-way streets. A **strongly connected
component** is a block of streets where you can drive from any point to any other
*and back again* without breaking the law. Between two such blocks, traffic may
only ever flow one way — once you leave, you cannot drive back in. Shrink each
block to a single dot and the city map becomes a strict downhill hierarchy with no
loops at all.

**🧠 Why it works — Kosaraju's algorithm (S. Rao Kosaraju): two passes plus the
reversed graph** ⭐

1. **DFS the original graph**, pushing each vertex onto a stack when it
   *finishes* (post-order).
2. **Reverse every edge** (the transpose `Gᵀ`).
3. **DFS `Gᵀ` in decreasing finish-time order** (pop the stack). Each DFS tree is
   exactly one SCC.

*Why the reversed second pass works.* Finish times give a topological-like order
of the **condensation**: the SCC that finishes last is a **source** SCC of `G` —
one that nothing else points into.

Reversing every edge turns source SCCs into **sink** SCCs. So a DFS started at the
latest-finishing vertex of `Gᵀ` can reach *only* its own SCC: in `Gᵀ` the edges to
every other SCC point the wrong way. Peel that component off, move to the
next-latest unvisited vertex, and repeat.

```mermaid
flowchart LR
    A["Pass 1: DFS G,<br/>push vertices by finish time"] --> B["Build G^T (reverse all edges)"]
    B --> C["Pass 2: DFS G^T in<br/>decreasing finish order"]
    C --> D["Each DFS tree = one SCC"]
    D --> E["Condensation: SCCs -> DAG"]
```

**Kotlin — Kosaraju:**

```kotlin
fun kosaraju(n: Int, adj: Array<MutableList<Int>>): List<List<Int>> {
    val visited = BooleanArray(n)
    val order = ArrayList<Int>(n)                 // vertices by finish time (ascending)
    // Pass 1 — record finish order (iterative to avoid deep recursion).
    // Each stack frame is [vertex, indexOfNextNeighbourToTry].
    fun dfs1(s: Int) {
        val stack = ArrayDeque<IntArray>()
        stack.addLast(intArrayOf(s, 0)); visited[s] = true
        while (stack.isNotEmpty()) {
            val top = stack.last(); val u = top[0]
            if (top[1] < adj[u].size) {
                val v = adj[u][top[1]++]
                if (!visited[v]) { visited[v] = true; stack.addLast(intArrayOf(v, 0)) }
            } else { order.add(u); stack.removeLast() }   // finished u
        }
    }
    for (i in 0 until n) if (!visited[i]) dfs1(i)

    // Pass 2 — build the transpose G^T, then DFS it in reverse finish order.
    val reverseAdj = Array(n) { mutableListOf<Int>() }
    for (u in 0 until n) for (v in adj[u]) reverseAdj[v].add(u)

    val comp = IntArray(n) { -1 }                 // comp[v] = which SCC v landed in
    val sccs = ArrayList<MutableList<Int>>()
    for (i in order.indices.reversed()) {
        val s = order[i]
        if (comp[s] != -1) continue
        val group = mutableListOf<Int>()
        val stack = ArrayDeque<Int>(); stack.addLast(s); comp[s] = sccs.size
        while (stack.isNotEmpty()) {
            val u = stack.removeLast(); group.add(u)
            for (v in reverseAdj[u]) if (comp[v] == -1) {
                comp[v] = sccs.size; stack.addLast(v)
            }
        }
        sccs.add(group)
    }
    return sccs
}
```

**Tarjan's algorithm (Robert Tarjan) — one pass, using low-link.** A single DFS
maintains `disc[u]` (the time `u` was discovered), `low[u]`, and `onStack[u]`.

**Low-link, in plain English:** `low[u]` is the *earliest* discovery time that
`u` can still reach while staying inside the current, unfinished SCC candidate.
If `u` can loop back to something older than itself, it is not the top of its
component. The edge rules are:

```kotlin
// The neighbour-loop body of Tarjan's DFS, written as a compilable function so
// every piece of state it needs is visible. In the real algorithm this is inlined
// inside dfs(u) and `recurse` is dfs itself.
fun tarjanLowLinkRule(
    u: Int,
    v: Int,
    disc: IntArray,          // disc[x] = discovery time, or -1 if not yet visited
    low: IntArray,           // low[x]  = earliest disc reachable inside the SCC candidate
    onStack: BooleanArray,   // onStack[x] = x is in the current, unfinished SCC candidate
    recurse: (Int) -> Unit   // the recursive dfs
) {
    if (disc[v] == -1) {                 // DFS-tree edge
        recurse(v)
        low[u] = minOf(low[u], low[v])
    } else if (onStack[v]) {             // edge into the active SCC candidate
        low[u] = minOf(low[u], disc[v])
    }                                    // edge to a completed SCC: ignore for low-link
}
```

The `onStack[v]` guard is essential. An edge to a vertex already removed into a
completed SCC must not pull `low[u]` down and merge separate components. When
`low[u] == disc[u]`, `u` is an SCC root; pop through `u` and clear `onStack` for
those vertices. Tarjan does in one DFS what Kosaraju does in two—same **O(V+E)**—
but has more state to maintain.

**Condensation → DAG.** Contract each SCC to one node; keep an edge between
super-nodes if any edge ran between their members. The result is acyclic and lets
you run DAG algorithms (topo-order DP, longest path) on top — the standard move for
*Course Schedule*-style problems that contain cycles.

**⏱️ Complexity** — both Kosaraju and Tarjan are **O(V+E)** time, **O(V+E)** space.

**🎯 How to recognise it** — directed graph; "mutually reachable", "can everyone
reach everyone", "collapse cycles"; a preprocessing step before topo-order DP on a
cyclic digraph.

**🏭 Where this is actually used.** Compilers and static analysers collapse
**mutually recursive** functions into a single unit so the call graph becomes
acyclic and can be processed in dependency order. Module and package tooling runs
the same analysis to report circular imports.

> 📖 **Go deeper:** [CP-Algorithms · Strongly connected components](https://cp-algorithms.com/graph/strongly-connected-components.html) ·
> [13 · Depth-first search (DFS)](13-graphs-fundamentals.md#depth-first-search-dfs) ·
> [13 · Topological sort](13-graphs-fundamentals.md#topological-sort)

---

## Bridges and articulation points

**In one line** — A **bridge** is an edge whose removal disconnects the graph; an
**articulation point** is a vertex whose removal does. Both are found in one DFS
using **discovery times and low-link** values.

**🌍 Real-world analogy.** A country's road map. A **bridge** is the single causeway
to an island: drop it and the island is cut off, because there is no other way
across. An **articulation point** is the one roundabout that every route between
two halves of a town passes through — close it for roadworks and the town is split
in two. Everywhere else, a closed road is merely an inconvenience, because some
loop of streets still gets you around.

**🧠 Why it works — the low-link idea** ⭐ — A DFS splits every edge into one of
two kinds. A **tree edge** is one the DFS actually descended through; a **back
edge** is an edge from a vertex to an ancestor it has already visited, i.e. a
shortcut back up the tree. Back edges are exactly what create cycles.

DFS assigns each vertex a discovery time `disc[u]`. Define `low[u]` = the
*earliest* discovery time reachable from `u`'s DFS subtree using tree edges and
**at most one back edge**. For a tree edge `u → v`:

> **`low[v] > disc[u]` ⇒ edge `(u, v)` is a bridge.**

**In words:** `low[v] > disc[u]` says *the entire subtree rooted at `v` has no back
edge that climbs to `u` or any ancestor of `u`.*

So the **only** way out of `v`'s subtree to the rest of the graph is the edge
`(u, v)` itself. Cut it and the subtree falls off — it is a bridge. If instead
some descendant of `v` had a back edge reaching `u` or higher
(`low[v] ≤ disc[u]`), that back edge is an alternative route and the edge is
redundant.

**Articulation points** use the sibling condition:

- The DFS **root** is an articulation point iff it has **≥ 2 DFS children**.
- A **non-root** `u` is an articulation point iff it has a child `v` with
  **`low[v] ≥ disc[u]`** (`v`'s subtree can't bypass `u` to reach an ancestor).

```mermaid
flowchart TD
    U(("u  disc=3")) -->|tree edge| V(("v  disc=4"))
    V --> W(("subtree of v"))
    W -. "back edge climbs above u?" .-> ROOT(("ancestor"))
    style U fill:#eef
    style V fill:#efe
```

**Kotlin — bridges (LeetCode 1192 *Critical Connections in a Network*).** Each
undirected edge gets one ID shared by its two adjacency entries. DFS skips only
the exact edge it arrived on, so a second parallel edge to the parent is correctly
treated as a back edge:

```kotlin
fun criticalConnections(n: Int, connections: List<List<Int>>): List<List<Int>> {
    // adj[u] stores [neighbour, edgeId].
    val adj = Array(n) { mutableListOf<IntArray>() }
    for ((edgeId, c) in connections.withIndex()) {
        val u = c[0]; val v = c[1]
        adj[u].add(intArrayOf(v, edgeId))
        adj[v].add(intArrayOf(u, edgeId))
    }
    val disc = IntArray(n) { -1 }
    val low = IntArray(n)
    var timer = 0
    val bridges = mutableListOf<List<Int>>()
    fun dfs(u: Int, parentEdge: Int) {
        disc[u] = timer; low[u] = timer; timer++
        for (edge in adj[u]) {
            val v = edge[0]; val edgeId = edge[1]
            if (edgeId == parentEdge) continue        // skip only the edge used to enter u
            if (disc[v] == -1) {                      // tree edge
                dfs(v, edgeId)
                low[u] = minOf(low[u], low[v])        // child can pull u's low down
                if (low[v] > disc[u]) bridges.add(listOf(u, v))   // ← the bridge test
            } else {                                  // back edge
                low[u] = minOf(low[u], disc[v])
            }
        }
    }
    for (i in 0 until n) if (disc[i] == -1) dfs(i, -1)
    return bridges
}
```

(For very large graphs convert this DFS to an explicit stack to dodge the JVM's
~10⁴-frame recursion limit — see
[recursion & the stack](15-recursion-and-backtracking.md#the-call-stack-and-jvm-stack-depth).)

**⏱️ Complexity** — **O(V+E)** time, **O(V+E)** space. One DFS finds *all* bridges
(or all articulation points).

**🎯 How to recognise it** — undirected graph, "critical connection", "single point
of failure", "edges whose removal disconnects", "servers that would partition the
network".

**🐛 Bugs & edge cases** — skip the **parent edge ID**, not the parent vertex.
With two parallel edges `u-v`, DFS enters on one and must see the other as a back
edge, giving `low[v] ≤ disc[u]`; neither copy is a bridge. Also do not mix up `>`
(bridge) with `≥` (articulation).

**🏭 Where this is actually used.** Network, power-grid and transport operators run
this as a reliability audit: which single cable, substation or road link, if lost,
would split the system into disconnected pieces that can no longer reach each
other.

> 📖 **Go deeper:** [CP-Algorithms · Depth-first search & edge classification](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [15 · The call stack and JVM stack depth](15-recursion-and-backtracking.md#the-call-stack-and-jvm-stack-depth)

---

## Eulerian paths and circuits

**In one line** — An **Eulerian path** uses **every edge exactly once**; a circuit
is an Eulerian path that returns to start. **Hierholzer's algorithm** (Carl
Hierholzer, 1873) builds one in **O(E)**.

**🌍 Real-world analogy.** The *Seven Bridges of Königsberg*: can you walk a route
crossing every bridge exactly once? Euler proved when it's possible — and a mail
carrier who must traverse every street once is solving the same problem today.

**🧠 The degree conditions** ⭐ — First ignore isolated vertices; all remaining
vertices must belong to one connected component when edge directions are ignored.
Then apply the degree test:

| Graph | Eulerian **circuit** exists iff | Eulerian **path** exists iff |
|-------|--------------------------------|------------------------------|
| **Undirected** | connected (non-isolated verts) **and every vertex has even degree** | connected and **exactly 0 or 2** vertices have **odd** degree (odd ones are the endpoints) |
| **Directed** | weakly connected (non-isolated verts) **and `in = out` for every vertex** | weakly connected and exactly one vertex has `out − in = 1` (start), one has `in − out = 1` (end), rest `in = out` |

**Why even degree?** Every time the walk *enters* a vertex it must *leave* by a
fresh edge, pairing edges up — only the two endpoints of an open path may have an
unpaired (odd) edge.

**Circuit start vs open-path start — do not pick arbitrarily:**

| Case | Required start | Required end | What Hierholzer returns |
|---|---|---|---|
| Undirected circuit | any vertex with degree > 0 | same vertex | closed route of `E+1` vertices |
| Undirected open path | either odd-degree vertex | the other odd-degree vertex | open route |
| Directed circuit | any vertex with outdegree > 0 | same vertex | closed route |
| Directed open path | unique vertex with `out-in = 1` | unique vertex with `in-out = 1` | open route |

If the graph has edges and you start an open Euler path anywhere else, the walk
can get stuck before consuming every edge. If the graph has no edges, returning
the chosen lone start vertex is a conventional valid answer.

**Hierholzer's algorithm** — follow unused edges until you get stuck (you can only
get stuck at the circuit start or at the forced open-path end), then splice in
detours from any vertex that still has unused edges. Implemented as a DFS that
**appends a vertex to the route only when it has no more unused edges**, then
reverses.

```mermaid
flowchart LR
    A["Start at a valid vertex"] --> B["Greedily walk unused edges<br/>(DFS), consuming each"]
    B --> C["Stuck? append vertex to route"]
    C --> D["Backtrack, splice detours<br/>from vertices with edges left"]
    D --> E["Reverse route = Eulerian path"]
```

**Kotlin — Reconstruct Itinerary (LeetCode 332):** all tickets `[from, to]` must be
used once, starting at `"JFK"`, choosing the **lexicographically smallest** path.
This problem guarantees that such an itinerary exists. In a generic directed
graph, first validate the in/out-degree pattern, check weak connectivity among
non-isolated vertices, and choose the forced open-path start (or any non-isolated
start for a circuit).

```kotlin
import java.util.PriorityQueue

fun findItinerary(tickets: List<List<String>>): List<String> {
    // Min-heaps so we always take the smallest destination first.
    // getOrPut(key) { default } reads the map, inserting `default` if the key is absent.
    val graph = HashMap<String, PriorityQueue<String>>()
    for (ticket in tickets) graph.getOrPut(ticket[0]) { PriorityQueue() }.add(ticket[1])
    val route = ArrayDeque<String>()
    val stack = ArrayDeque<String>().apply { addLast("JFK") }
    var consumedEdges = 0
    while (stack.isNotEmpty()) {
        val u = stack.last()
        val neighbours = graph[u]
        if (neighbours != null && neighbours.isNotEmpty()) {
            stack.addLast(neighbours.poll())    // dive into smallest unused edge
            consumedEdges++
        } else {
            route.addFirst(stack.removeLast())  // stuck: prepend to route (Hierholzer)
        }
    }
    require(consumedEdges == tickets.size && route.size == tickets.size + 1) {
        "Not all ticket occurrences belong to one Euler trail from JFK"
    }
    return route.toList()
}
```

This ticket graph is directed, so polling removes one edge once. For an
**undirected** Euler walk, each edge appears in two adjacency lists; assign an
edge ID and mark that ID used so the two entries are not consumed as two edges.

**Open-path stack/route trace.** For tickets
`JFK→SFO, JFK→ATL, SFO→ATL, ATL→JFK, ATL→SFO`, degree balance forces start
`JFK` and end `SFO`. Min-heaps choose `ATL` before `SFO`.

| Step | action | traversal stack | finished route (front first) |
|---:|---|---|---|
| 0 | start | `[JFK]` | `[]` |
| 1 | consume `JFK→ATL` | `[JFK,ATL]` | `[]` |
| 2 | consume `ATL→JFK` | `[JFK,ATL,JFK]` | `[]` |
| 3 | consume `JFK→SFO` | `[JFK,ATL,JFK,SFO]` | `[]` |
| 4 | consume `SFO→ATL` | `[JFK,ATL,JFK,SFO,ATL]` | `[]` |
| 5 | consume `ATL→SFO` | `[JFK,ATL,JFK,SFO,ATL,SFO]` | `[]` |
| 6 | `SFO` stuck: prepend; keep unwinding | `[JFK,ATL,JFK,SFO,ATL]` | `[SFO]` |
| 7 | all remaining stack vertices are stuck; prepend each | `[]` | `[JFK,ATL,JFK,SFO,ATL,SFO]` |

Expected route: **`[JFK, ATL, JFK, SFO, ATL, SFO]`**, using all five edges once.
For a circuit such as `0→1→2→0`, start and end are both `0`; the same stack
mechanics return `[0,1,2,0]`.

For duplicate tickets, each heap entry is one distinct edge occurrence. Counting
polls verifies the input **edge multiset**, not just the set of airport pairs.
Route length alone follows from the number of consumed edges; it is not a
substitute for choosing a legal start or checking connectivity in a generic
implementation.

**⏱️ Complexity** — **O(E log E)** here because of the per-node min-heaps
(plain Hierholzer is **O(E)**). **Space O(E)**.

**🎯 How to recognise it** — "use every edge/ticket exactly once", "traverse every
street", "one continuous route covering all connections". Contrast with
**Hamiltonian** path (every *vertex* once), which is NP-hard.

**🏭 Where this is actually used.** The **route-inspection** problem — planning
street-sweeping, postal-delivery and snow-plough rounds that must cover every
street — is Eulerian. Genome assemblers also walk Eulerian paths through **de
Bruijn graphs** to reconstruct a sequence from overlapping fragments.

> 📖 **Go deeper:** [CSES · Graph problem set](https://cses.fi/problemset/) ·
> [13 · Depth-first search (DFS)](13-graphs-fundamentals.md#depth-first-search-dfs)

---

## Topological-order DP — the bridge to DP

Everything in the [DAG section](#shortest-and-longest-path-in-a-dag) generalises:
**most dynamic programming is longest/shortest path on the implicit DAG of
subproblems.** The subproblem "states" are vertices; a dependency "solve `A` before
`B`" is a directed edge `A → B`; the DP recurrence is exactly *relaxation in
topological order*.

**🌍 Real-world analogy.** Assembling flat-pack furniture. Each step is a
subproblem, and the instruction booklet is a dependency order: you cannot attach
the door until the frame is built, and you cannot build the frame until the panels
are screwed together. Work through the steps in booklet order and every step you
reach already has everything it needs — no step is ever half-done when you get to
it. Shuffle the pages and you will be holding a door with nothing to hang it on.

### One complete DAG-DP example

**Question.** Tasks are vertices and an edge `u→v` with weight `w` means finishing
`u` unlocks `v` and adds `w` points. Starting at `A`, what is the maximum score
on a path ending at `E`?

Edges: `A→B(3)`, `A→C(2)`, `B→D(4)`, `C→D(1)`, `C→E(5)`,
`D→E(1)`. One valid topological order is **`A,B,C,D,E`**.

```mermaid
flowchart LR
    A((A)) -->|3| B((B))
    A -->|2| C((C))
    B -->|4| D((D))
    C -->|1| D
    C -->|5| E((E))
    D -->|1| E
```

**State.** `best[v]` = maximum score of any path from `A` to `v`;
unreachable states start at `-∞`, and `best[A]=0`.

**Recurrence.** For every edge `u→v(w)` in topological order:
`best[v] = max(best[v], best[u] + w)`. Store `parent[v]=u` when the value
improves if the path itself is required.

| Process vertex | relaxations | `best[A,B,C,D,E]` after processing |
|---|---|---|
| initialise | `best[A]=0` | `[0,-∞,-∞,-∞,-∞]` |
| `A` | `B=max(-∞,0+3)=3`; `C=2` | `[0,3,2,-∞,-∞]` |
| `B` | `D=max(-∞,3+4)=7` | `[0,3,2,7,-∞]` |
| `C` | `D=max(7,2+1)=7`; `E=2+5=7` | `[0,3,2,7,7]` |
| `D` | `E=max(7,7+1)=8` | `[0,3,2,7,8]` |
| `E` | no outgoing edges | `[0,3,2,7,8]` |

**Output.** Maximum score is **`8`**; parents reconstruct
`A→B→D→E`. Topological sorting plus the DP sweep is **O(V+E)** time and
O(V+E) graph space (O(V) extra state).

**Why order matters.** If `D` were processed before `B`, `best[D]` would still be
unknown and its contribution to `E` could be missed. Topological order guarantees
all predecessors have already offered their final values.

**Memoised DFS comparison.** Define
`solve(v) = max(w(v,x) + solve(x))` over outgoing edges, with `solve(E)=0`.
Memoised DFS visits the same states and edges once, so it is also O(V+E).

- Use the **topological sweep** when you already have indegrees or an order, want
  an iterative stack-safe solution, or need answers from many starts.
- Use **memoised DFS** when the graph is implicit and only a small reachable
  portion may ever be needed.

Both are DP; one chooses states bottom-up, the other on demand. A dead end other
than `E` must return `-∞`, not `0`, or it would pretend an incomplete path
reached the target.

**Legality check.** If Kahn's algorithm emits fewer than `V` vertices, the graph
contains a cycle and this one-pass order is invalid. Either reject the input,
collapse SCCs when that matches the problem, or use an algorithm designed for
cycles.

- *Course Schedule II* (210) → topo sort **is** the answer.
- *Longest Increasing Path in a Matrix* (329) → longest path on the DAG of
  "smaller-neighbour → larger-neighbour" edges; memoised DFS = topo-order DP.
- *Parallel Courses* (1136) → longest path length = minimum number of semesters.

When you meet a DP whose states have a clear "must-happen-before" order, you can
either recurse-with-memo or sort topologically and sweep — they're the same
computation. This is the doorway to
[17 · Dynamic Programming](17-dynamic-programming.md).

**🏭 Where this is actually used.** Build systems (Make, Gradle, Bazel) and package
managers topologically sort a dependency graph, do the work in that order, and
fail loudly on a cycle. Spreadsheets recalculate the same way — formula
dependencies form a DAG, and a circular reference is a detected cycle.

> 📖 **Go deeper:** [CP-Algorithms · Topological sort](https://cp-algorithms.com/graph/topological-sort.html) ·
> [17 · The universal 5-step recipe](17-dynamic-programming.md#the-universal-5-step-recipe) ·
> [USACO Guide · Intro to DP](https://usaco.guide/gold/intro-dp)

---

## Max-flow, min-cut and bipartite matching

**Honest scope note.** ⚠️ Network flow is **rare in standard SWE interview loops**.
It shows up occasionally at **Google**, at **quant/HFT shops**, and it's bread-and-
butter in **competitive programming**. Know the vocabulary and recognise the
reductions; you almost never need a from-scratch Dinic's in a 45-minute loop.

**Max-flow / min-cut.** Model a network with a **source** `s`, a **sink** `t`, and
edge **capacities**. The **maximum flow** from `s` to `t` equals the **minimum cut**
(the least-capacity set of edges whose removal disconnects `s` from `t`) — the
**max-flow min-cut theorem**.

**🌍 Real-world analogy.** A city's water mains between a reservoir and a factory.
Every pipe has a diameter, so it can carry only so many litres per second. No
matter how you open the valves, the total reaching the factory is capped by the
*narrowest complete set of pipes* you could cut to sever reservoir from factory —
the bottleneck is a **cross-section**, not any single pipe. That equality between
"most you can push" and "cheapest set of pipes to cut" is the whole theorem.

An **augmenting path** is any route from `s` to `t` along edges that still have
spare capacity in the **residual graph** — the bookkeeping copy of the network
that records how much more can be pushed along each edge and how much already-sent
flow could be taken back.

- **Ford–Fulkerson** (Lester Ford Jr. and Delbert Fulkerson): repeatedly find an
  augmenting path and push flow along it. With arbitrary path choice its
  termination and running time are not polynomial in general.
- **Edmonds–Karp** (Jack Edmonds and Richard Karp): Ford–Fulkerson using **BFS**
  to pick the *shortest* augmenting path → **O(V·E²)**, polynomial and easy to
  code.
- **Dinic's** (Yefim Dinitz): level graph + blocking flows → **O(V²·E)** (and much
  faster in practice); the go-to for competitive programming.

**Residual graph mechanics — the part beginners must not skip.** For an original
edge `u→v` of capacity `c`, store:

- a forward residual edge with capacity `c` (how much more can still be sent);
- a reverse residual edge `v→u` with capacity `0` (how much sent flow can later
  be cancelled or rerouted).

Pushing `Δ` units changes both sides:

```text
residual(u→v) -= Δ
residual(v→u) += Δ
```

The reverse edge is not a new real pipe. It is permission for a later augmenting
path to undo up to `Δ` units of an earlier choice. Without reverse edges,
Ford–Fulkerson can get trapped by a legal but poor first path.

**A reroute that actually uses a reverse edge.** In the unit-capacity network
`s→a`, `s→b`, `a→b`, `a→t`, `b→t`, suppose the first chosen path is
`s→a→b→t`. That creates reverse residual edge `b→a`. The next residual path is
`s→b→a→t`: traversing `b→a` cancels the earlier `a→b` unit and reroutes it.
The final real flow is `s→a→t` plus `s→b→t`, value **2**. Without `b→a`, the
implementation would incorrectly stop at 1.

```kotlin
data class FlowEdge(val to: Int, var cap: Int, val reverseIndex: Int)

fun addEdge(graph: Array<MutableList<FlowEdge>>, u: Int, v: Int, capacity: Int) {
    require(capacity >= 0 && u != v) { "Use non-negative capacities; omit self-loops" }
    val forward = FlowEdge(v, capacity, graph[v].size)
    val reverse = FlowEdge(u, 0, graph[u].size)
    graph[u].add(forward)
    graph[v].add(reverse)
}

fun applyFlow(graph: Array<MutableList<FlowEdge>>, u: Int, edgeIndex: Int, pushed: Int) {
    val edge = graph[u][edgeIndex]
    edge.cap -= pushed
    graph[edge.to][edge.reverseIndex].cap += pushed
}
```

Use `Long` capacities and totals when the sum of capacities may exceed `Int`.

```mermaid
flowchart LR
    S["source s"] -->|3| A["a"] -->|2| T["sink t"]
    S -->|2| B["b"] -->|3| T
    A -->|1| B
    subgraph note[" "]
    N["Expected max flow = 5<br/>cut leaving s has capacity 3+2"]
    end
```

**Augmenting-path trace:**

| Augmentation | bottleneck `Δ` | forward residuals changed | reverse residuals created | total flow |
|---|---:|---|---|---:|
| `s→a→t` | 2 | `s→a: 3→1`, `a→t: 2→0` | `a→s: 0→2`, `t→a: 0→2` | 2 |
| `s→b→t` | 2 | `s→b: 2→0`, `b→t: 3→1` | `b→s: 0→2`, `t→b: 0→2` | 4 |
| `s→a→b→t` | 1 | `s→a: 1→0`, `a→b: 1→0`, `b→t: 1→0` | corresponding reverse edges gain 1 | **5** |

No residual edge leaves `s`, so no augmenting path remains. The cut
`{s} | {a,b,t}` has capacity `3+2=5`, matching the flow; therefore the flow is
provably maximum, and the expected maximum flow is **5**.

**Algorithm choice:**

| Algorithm | How it chooses paths | Bound | Use when |
|---|---|---|---|
| Ford–Fulkerson | any residual augmenting path | O(E·F) for integer max flow `F`; poor path choices can be slow | tiny integer-capacity teaching cases |
| Edmonds–Karp | BFS shortest-edge-count augmenting path | O(VE²) | simplest predictable implementation |
| Dinic | BFS level graph + DFS blocking flow | O(V²E) general bound | practical general max flow / competitive programming |
| Hopcroft–Karp | layered augmenting paths specialised to bipartite matching | O(E√V) | unweighted bipartite maximum matching |

**Bipartite matching.** A **matching** pairs up vertices across the two sides with
no shared endpoint; **maximum matching** maximises the pairs.

- Reduce to max-flow: add a super-source → left side (cap 1), right side → super-
  sink (cap 1), unit-capacity edges across → max flow = max matching.
- **Hopcroft–Karp** (John Hopcroft and Richard Karp) does it directly in
  **O(E·√V)** — the fast specialised algorithm (worth *naming*).
- **König's theorem:** in a **bipartite** graph, **maximum matching = minimum
  vertex cover**. This bridges matching to covering problems (and, via complement,
  to **maximum independent set** on bipartite graphs).

**Matching reroute example.** Left side `{A,B}`, right side `{1,2}`, edges
`A-1`, `A-2`, `B-2`. Greedily matching `A-2` first appears to block `B`, but the
augmenting path `B→2→A→1` flips `A-2` off and turns `B-2` and `A-1` on. Expected
maximum matching: **2 pairs**. This is the matching version of using reverse
residual edges.

**🎯 How to recognise it** — "assign each X to at most one Y", "maximum number of
disjoint pairs", "minimum edges/vertices to cut/cover", capacities on edges. If you
spot a **bipartite assignment** or a **cut/cover duality**, flow is lurking.

**🏭 Where this is actually used.** Logistics and supply-chain planners use max-flow
to locate throughput bottlenecks, bipartite matching assigns staff to shifts or
students to schools, and computer-vision **graph cuts** segment an image by
computing a minimum cut between foreground and background.

> 📖 **Go deeper:** [CP-Algorithms (graph algorithms index)](https://cp-algorithms.com/) ·
> [CSES · Graph problem set](https://cses.fi/problemset/) ·
> [13 · Bipartite check and graph colouring](13-graphs-fundamentals.md#bipartite-check-and-graph-colouring)

### Beginner checkpoints for the remaining graph tools

This table supplies a tiny concrete contract for the chapter's other named
algorithms without repeating their full sections.

| Tool | Compact sample → output | State / safe decision | Tempting wrong alternative |
|---|---|---|---|
| **0-1 BFS** | `0→1(1), 0→2(0), 2→1(0)` from 0 → `dist[1]=0` | deque starts `[0]`; relax `1` to back and `2` to front, so `2` is processed next and improves `1` | ordinary BFS treats both edges as one step; Dijkstra works but pays a heap log factor |
| **Bellman–Ford** | `s→a(2), s→b(5), b→a(-4)` → `dist[a]=1` | after pass `i`, every path with at most `i` edges has been considered; in-place relaxation may discover longer paths early | Dijkstra may finalise `a=2` before processing `b`, missing the later negative improvement |
| **Floyd–Warshall** | `0→1=3, 1→2=4, 0→2=10` → all-pairs result `dist[0][2]=7` | after outer loop `k`, `dist[i][j]` allows only vertices `0..k` as intermediates | putting `k` in an inner loop destroys that staged invariant |
| **Kruskal** | triangle edges `AB=1, BC=2, AC=5` → MST cost `3` | scan sorted edges; DSU accepts `AB`, `BC`, rejects `AC` as cyclic | taking edges for a cheap route from one source solves shortest path, not total connection cost |
| **Prim** | same triangle → MST cost `3` | tree `{A}`; cheapest crossing edge is `AB`, then cheapest edge leaving `{A,B}` is `BC` | choosing the globally cheapest unused edge without a cycle check is not a complete algorithm |
| **Union-Find** | union `(0,1)`, `(1,2)` among four items → two components | `find` names the current set; successful union reduces component count by one | DSU cannot represent directed reachability or answer deletions without extra machinery |
| **SCC** | `0↔1, 1→2, 2↔3` → SCCs `{0,1}` and `{2,3}` | finish order identifies which component to peel next on the transpose | an undirected/weak component would merge all four and lose direction |
| **Articulation point** | chain `0-1-2` → vertex `1` | child `2` has `low[2] ≥ disc[1]`, so its subtree cannot bypass `1`; DFS root needs two children | using the bridge test `low[child] > disc[u]` without the root rule misses vertex cases |

---

## 📋 Problem set — advanced graphs

Ordered roughly easy → hard. ⭐ = must-do (heavy big-tech overlap). Numbers are
real LeetCode IDs; where I'm not certain of a number I give the title only.

### 🧩 Worked: 1. Number of Provinces (547) ⭐

🔗 **[LeetCode 547 · Number of Provinces](https://leetcode.com/problems/number-of-provinces/)** — *Medium*

**Easy–Medium.** The cleanest Union-Find warm-up; teaches "count components".

**🌍 Real-world framing.** Counting how many separate road networks exist on a map
where some towns are directly linked.

**Restate.** Given an `n×n` boolean matrix where `isConnected[i][j] == 1` means
cities `i` and `j` are directly linked, count the groups of mutually reachable
cities.

**Expected result / sample I/O.** Input
`[[1,1,0],[1,1,0],[0,0,1]]` → output **`2`**.

**Constraint clues & legality.** A matrix already costs Θ(V²) to read, so no
algorithm can beat that input bound. The relation is undirected/symmetric, making
both flood fill and DSU legal; a directed matrix would require SCC reasoning
instead. Target: **O(V²)** time and O(V) auxiliary space.

**The trigger** — "count groups of connected things" over an undirected relation →
Union-Find (or DFS/BFS flood fill).

**Brute force** — DFS/BFS from every unvisited city, marking its whole component;
count how many times you launch. **O(V²)** (the matrix has V² cells). Perfectly
acceptable; Union-Find is the same complexity with tidier code for the *dynamic*
variants.

**Key insight** — Union every directly-connected pair; the answer is the number of
**distinct roots**.

**Alternatives.** DFS/BFS is equally successful for this static matrix and is
often simpler. Floyd–Warshall also computes reachability but wastes O(V³);
shortest-path algorithms answer the wrong question because edge cost is irrelevant.

```kotlin
// Uses the `DSU` class from the Union-Find section — paste it alongside to run this.
fun findCircleNum(isConnected: Array<IntArray>): Int {
    val n = isConnected.size
    val unionFind = DSU(n)                    // DSU = disjoint-set union
    for (i in 0 until n)
        for (j in i + 1 until n)
            if (isConnected[i][j] == 1) unionFind.union(i, j)
    return (0 until n).count { unionFind.find(it) == it }   // roots = components
}
```

**Dry run** — `[[1,1,0],[1,1,0],[0,0,1]]`:

| Pair | union | parent after |
|------|-------|--------------|
| (0,1)=1 | union(0,1) | {0,1} joined |
| (0,2)=0 | — | — |
| (1,2)=0 | — | — |

Roots: `find(0)=find(1)=0`, `find(2)=2` → **2 provinces**. ✔

**Complexity** — **O(V²·α(V))** time, **O(V)** space. **Why it works:** DSU
maintains the connectivity equivalence relation exactly; distinct roots = distinct
equivalence classes.

**Correctness proof idea.** Every `1` entry unions endpoints that must share a
province; transitivity of `find` joins every path-connected pair. No union crosses
between unconnected pairs, so roots are in one-to-one correspondence with
provinces.

**Variants** — *Number of Connected Components in an Undirected Graph* (323, edge
list instead of matrix); *Number of Operations to Make Network Connected* (1319,
answer = `components − 1` if you have enough spare cables).

### 🧩 Worked: 2. Network Delay Time (743) ⭐

🔗 **[LeetCode 743 · Network Delay Time](https://leetcode.com/problems/network-delay-time/)** — *Medium*

**Medium.** The archetypal single-source Dijkstra.

**🌍 Real-world framing.** How long before a broadcast alert reaches every station
on a relay network — and whether any station is unreachable at all.

**Restate.** Directed weighted graph; a signal starts at node `k`. Return the time
until **every** node has the signal, or `−1` if some node is unreachable.

**Expected result / sample I/O.** `times=[[2,1,1],[2,3,1],[3,4,1]]`,
`n=4`, `k=2` → **`2`**.

**Constraint clues & legality.** One source, sparse edge list, and non-negative
travel times license Dijkstra. If even one weight could be negative, the
popped-is-final proof would fail. Target: **O((V+E) log V)**, with adjacency-list
space O(V+E).

**The trigger** — "minimum time for all nodes to receive", non-negative travel
times, single source → Dijkstra; the answer is the **max** finalised distance.

**Brute force** — Bellman–Ford (O(V·E)) works and is simpler to reason about, but
Dijkstra is the intended O((V+E) log V).

**Key insight** — Run Dijkstra from `k`; if any distance is still `∞`, return `−1`;
otherwise return the maximum.

**Alternatives.** Bellman–Ford succeeds but is O(VE); Floyd–Warshall succeeds but
is O(V³); BFS fails when travel times differ. A shortest-path tree is required,
not an MST: low total wiring cost says nothing about earliest arrival from `k`.

```kotlin
import java.util.PriorityQueue

fun networkDelayTime(times: Array<IntArray>, n: Int, k: Int): Int {
    val adj = Array(n + 1) { mutableListOf<IntArray>() }
    for (edge in times) adj[edge[0]].add(intArrayOf(edge[1], edge[2]))
    val dist = IntArray(n + 1) { Int.MAX_VALUE }; dist[k] = 0
    val pq = PriorityQueue<IntArray>(compareBy { it[0] }); pq.add(intArrayOf(0, k))
    while (pq.isNotEmpty()) {
        val (d, u) = pq.poll()
        if (d > dist[u]) continue
        for (e in adj[u]) if (d + e[1] < dist[e[0]]) {
            dist[e[0]] = d + e[1]; pq.add(intArrayOf(dist[e[0]], e[0]))
        }
    }
    val ans = (1..n).maxOf { dist[it] }
    return if (ans == Int.MAX_VALUE) -1 else ans
}
```

**Priority-queue dry run** — entries are `(distance,node)`; ties may pop in either
order without changing correctness:

| Pop | stale? | successful relaxations | distances `(1,2,3,4)` | PQ after relax |
|---|---|---|---|---|
| `(0,2)` | no | `2→1=1`, `2→3=1` | `(1,0,1,∞)` | `[(1,1),(1,3)]` |
| `(1,1)` | no | none | `(1,0,1,∞)` | `[(1,3)]` |
| `(1,3)` | no | `3→4=2` | `(1,0,1,2)` | `[(2,4)]` |
| `(2,4)` | no | none | `(1,0,1,2)` | `[]` |

max = 2 → **2**. ✔

**Complexity** — **O((V+E) log V)** time, **O(V+E)** space. **Why:** the
popped-is-final invariant makes each finalised distance the true earliest arrival;
the last node to receive it bounds the total time.

**Correctness proof idea.** By Dijkstra's invariant, each non-stale pop fixes the
true earliest arrival for that vertex. Therefore the largest finite fixed distance
is exactly when the final reachable vertex receives the signal; any `∞` means no
route exists.

**Variants** — *Path with Maximum Probability* (1514, max-heap × product);
*Cheapest Flights Within K Stops* (787, add a stop budget — next problem);
*Swim in Rising Water* (778, minimax relaxation).

### 🧩 Worked: 3. Cheapest Flights Within K Stops (787) ⭐

🔗 **[LeetCode 787 · Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/)** — *Medium*

**Medium.** *The* teaching problem for state augmentation / Bellman–Ford by layers.

**🌍 Real-world framing.** Booking the cheapest ticket when you refuse to sit
through more than `k` layovers — the literal problem, not a metaphor.

**Restate.** Cheapest price from `src` to `dst` using **at most `k` stops**
(≤ `k+1` flights), or `−1`.

**Expected result / sample I/O.** With flights
`[[0,1,100],[1,2,100],[0,2,500]]`, `src=0`, `dst=2`, `k=1` → **`200`**;
with `k=0` → **`500`**.

**Constraint clues & legality.** "At most `k` stops" adds an edge-count dimension:
`node` alone is not a complete state. Layered Bellman–Ford is legal even with
arbitrary prices, provided no useful path exceeds `k+1` edges. Target:
**O((k+1)E)** time and O(V) space.

**The trigger** — shortest path **with a bound on the number of edges**. The bound
is the tell that plain Dijkstra is unsafe.

**Brute force** — DFS all paths of length ≤ `k+1` → exponential. Prune with best-
cost memo keyed on `(node, stopsLeft)` — which *is* the DP below.

**Key insight** — Relax **all** edges exactly `k+1` times, snapshotting the array
each round so one round can't chain two flights. After round `i`, `dist[v]` is the
cheapest cost using ≤ `i` flights.

**Alternatives.** DP/memo on `(node, flightsUsed)` and state-augmented Dijkstra both
succeed. Plain Dijkstra keyed only by node can wrongly discard a costlier arrival
that used fewer flights and still has budget; in-place Bellman–Ford is also wrong
because one round could chain multiple edges and violate the layer meaning.

```kotlin
fun findCheapestPrice(n: Int, flights: Array<IntArray>, src: Int, dst: Int, k: Int): Int {
    var dist = IntArray(n) { Int.MAX_VALUE }; dist[src] = 0
    repeat(k + 1) {
        val next = dist.copyOf()                       // ← snapshot prevents multi-hop in one round
        for (f in flights) {
            val (u, v, w) = f
            if (dist[u] != Int.MAX_VALUE && dist[u] + w < next[v]) next[v] = dist[u] + w
        }
        dist = next
    }
    return if (dist[dst] == Int.MAX_VALUE) -1 else dist[dst]
}
```

**Dry run** — `n=3`, `flights=[[0,1,100],[1,2,100],[0,2,500]]`, `src=0`, `dst=2`,
`k=1`:

| Round | next[0] | next[1] | next[2] | note |
|-------|---------|---------|---------|------|
| start | 0 | ∞ | ∞ | |
| 1 (≤1 flight) | 0 | 100 | 500 | 0→1, 0→2 |
| 2 (≤2 flights) | 0 | 100 | **200** | 1→2 using snapshot dist[1]=100 |

`dist[2] = 200` → **200** (the 0→1→2 route, 1 stop). ✔ Without the stop cap the
direct 0→2=500 would lose to 0→1→2=200 anyway; with `k=0` the answer would be 500.

**Complexity** — **O((k+1)·E)** time, **O(V)** space. **Why:** the layered invariant
ties each round to "≤ i edges", so capping rounds caps edges — exactly the stop
budget.

**Correctness proof idea.** Induct on rounds. Before round `i`, `dist[u]` is the
best price using at most `i-1` flights. Relaxing one edge from that snapshot
enumerates every route using at most `i` flights, while copying preserves shorter
routes. After `k+1` rounds, exactly the legal routes have been considered.

**Variants** — state-augmented Dijkstra on `(cost, node, stopsLeft)`; *Minimum Cost
to Reach Destination in Time* (1928, budget on total time instead of stops).

### 🧩 Worked: 4. Path with Minimum Effort (1631) ⭐

🔗 **[LeetCode 1631 · Path With Minimum Effort](https://leetcode.com/problems/path-with-minimum-effort/)** — *Medium*

**Medium.** Minimax/bottleneck path — the "`max` instead of `+`" Dijkstra.

**🌍 Real-world framing.** Planning a hiking route that keeps the single steepest
climb as gentle as possible, rather than one that minimises total ascent.

**Restate.** On a grid of heights, a path's *effort* is the largest absolute height
difference between consecutive cells. Minimise the effort from top-left to
bottom-right.

**Expected result / sample I/O.** `[[1,2,2],[3,8,2],[5,3,5]]` → **`2`**.

**Constraint clues & legality.** The objective says "minimum of the maximum edge,"
not a sum. The path cost extension `max(old, edge)` is monotone, so Dijkstra's
finalisation remains legal. Target: **O(RC log(RC))**.

**The trigger** — "minimise the **maximum** step / the bottleneck" → minimax path
→ Dijkstra with `max` relaxation, or binary search + BFS, or Kruskal-union-find.

**Brute force** — binary search the answer `X`; test with BFS "can I reach the end
using only steps ≤ X?" → **O(R·C·log(maxDiff))**. Clean and interview-friendly.

**Key insight** — Dijkstra where a cell's cost is the **minimum achievable
bottleneck**; relax with `max(currentEffort, |Δheight|)`.

**Alternatives.** Binary-search a threshold and BFS succeeds when effort values
have a manageable numeric range; Kruskal succeeds by joining cells in increasing
edge-difference order. Ordinary additive Dijkstra fails because summing height
changes optimises a different objective.

```kotlin
import java.util.PriorityQueue

fun minimumEffortPath(heights: Array<IntArray>): Int {
    val R = heights.size; val C = heights[0].size
    val effort = Array(R) { IntArray(C) { Int.MAX_VALUE } }; effort[0][0] = 0
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })   // min-heap on [effort, r, c]
    pq.add(intArrayOf(0, 0, 0))
    val dirs = arrayOf(intArrayOf(0,1), intArrayOf(1,0), intArrayOf(0,-1), intArrayOf(-1,0))
    while (pq.isNotEmpty()) {
        val (currentEffort, r, c) = pq.poll()
        if (currentEffort > effort[r][c]) continue
        if (r == R - 1 && c == C - 1) return currentEffort
        for (d in dirs) {
            val nr = r + d[0]; val nc = c + d[1]
            if (nr in 0 until R && nc in 0 until C) {
                val newEffort = maxOf(currentEffort, Math.abs(heights[nr][nc] - heights[r][c]))
                if (newEffort < effort[nr][nc]) {
                    effort[nr][nc] = newEffort
                    pq.add(intArrayOf(newEffort, nr, nc))
                }
            }
        }
    }
    return 0
}
```

**Priority-queue dry run** — showing only useful pops/updates:

| Pop `(currentEffort, r, c)` | useful neighbour updates | best effort to goal | decision |
|---|---|---|---|
| `(0,0,0)` | `(1,0,1)`, `(2,1,0)` | ∞ | expand smallest bottleneck |
| `(1,0,1)` | `(1,0,2)`, `(6,1,1)` | ∞ | top row remains cheap |
| `(1,0,2)` | `(1,1,2)` | ∞ | `max(1,0)=1` |
| `(1,1,2)` | `(3,2,2)`; centre stays at `6` | 3 tentative | goal enters PQ, not final |
| `(2,1,0)` | `(2,2,0)`, improve `(1,1)` to `5` | 3 | lower-bottleneck frontier wins |
| `(2,2,0)` | `(2,2,1)` | 3 | continue along bottom row |
| `(2,2,1)` | improve goal to `(2,2,2)` | 2 tentative | stale effort-3 goal remains |
| `(2,2,2)` | — | **2 final** | first goal pop is optimal |

The settled route `1→2→2→2→5` has edge differences `1,0,0,3` if read directly,
so that particular route has effort 3. The actual effort-2 route is
`1→3→5→3→5`, with differences `2,2,2,2`; the state table exposes why the goal is
first settled at **2**. ✔

**Complexity** — **O(R·C·log(R·C))** time, **O(R·C)** space. **Why:** `max` is
monotonic, so the popped-is-final invariant holds and the first time we pop the
goal we have its minimum bottleneck.

**Correctness proof idea.** For any frontier path extended by one edge, its
bottleneck never decreases. Thus the unsettled cell with smallest tentative
bottleneck cannot later be improved through a cell with a larger one—the same cut
argument as Dijkstra with `+`, replacing addition by `max`.

**Variants** — *Swim in Rising Water* (778, minimise max **cell value**); *Path
With Maximum Minimum Value* (1102, maximise the **minimum** — flip to a max-heap).

### 🧩 Worked: 5. Min Cost to Connect All Points (1584) ⭐

🔗 **[LeetCode 1584 · Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/)** — *Medium*

**Medium.** MST on a complete graph — Prim's O(V²) shines because it's dense.

**🌍 Real-world framing.** Laying the least total length of cable needed to reach
every building on a campus, where any two buildings could be trenched together.

**Restate.** Given points on a plane, connect all of them with minimum total
**Manhattan** distance (any two points may be linked).

**Expected result / sample I/O.** `[[0,0],[2,2],[3,10]]` → **`13`**.

**Constraint clues & legality.** "Connect all" + "minimum total cost" is MST
language. Every pair is a possible edge, so the graph is implicit and dense;
array Prim avoids materialising Θ(V²) edge objects. Target: **O(V²)** time,
O(V) auxiliary space.

**The trigger** — "connect **all** with minimum total cost" → MST. The graph is
**complete** (V² implicit edges), so it's **dense** → Prim with an array beats
Kruskal's edge-sort.

**Brute force** — build all `V²/2` edges and run Kruskal: **O(V² log V)**. Fine for
`V ≤ 1000`, but Prim-array is `O(V²)` with no log and no explicit edge list.

**Key insight** — Prim without a heap: keep `minDist[v]` = cheapest edge from the
growing tree to `v`; each step pick the closest outside vertex, add it, and update
its neighbours.

**Alternatives.** Explicit-edge Kruskal succeeds in O(V² log V) but uses Θ(V²)
memory. Dijkstra fails conceptually: it minimises distance from one source, not the
sum of selected connection edges.

```kotlin
fun minCostConnectPoints(points: Array<IntArray>): Int {
    val n = points.size
    val inTree = BooleanArray(n)
    val minDist = IntArray(n) { Int.MAX_VALUE }; minDist[0] = 0
    var total = 0L
    repeat(n) {
        var u = -1
        for (v in 0 until n) if (!inTree[v] && (u == -1 || minDist[v] < minDist[u])) u = v
        inTree[u] = true; total += minDist[u].toLong()        // add closest outside vertex
        for (v in 0 until n) if (!inTree[v]) {
            val d = Math.abs(points[u][0]-points[v][0]) + Math.abs(points[u][1]-points[v][1])
            if (d < minDist[v]) minDist[v] = d                // relax across the new cut
        }
    }
    return Math.toIntExact(total)                            // problem constraints guarantee Int
}
```

**State dry run**:

| Iteration | chosen `u` / edge cost | tree after choice | `minDist` after updates | total |
|---|---|---|---|---|
| 1 | point 0 / 0 | `{0}` | `[0,4,13]` | 0 |
| 2 | point 1 / 4 | `{0,1}` | `[0,4,9]` | 4 |
| 3 | point 2 / 9 | `{0,1,2}` | unchanged | **13** |

**Complexity** — **O(V²)** time, **O(V)** space. **Why:** each accepted edge is the
lightest crossing the cut `(tree, rest)` → cut property → globally minimal tree.

**Correctness proof idea.** At each iteration `minDist[u]` is the lightest edge
crossing from the current tree to `u`. Choosing the minimum of these is the
lightest edge crossing the whole cut, so the cut property says some MST contains
it. Repeating produces an MST.

**Variants** — *Connecting Cities With Minimum Cost* (1135, a sparse edge list
instead of an implicit complete graph, so Kruskal wins); *Optimize Water
Distribution* (1168, per-house well costs become edges to a virtual node, then
it is this same MST); *Find Critical and Pseudo-Critical Edges in MST* (1489, the
MST weight is no longer the answer — you re-run Kruskal once per edge to see
whether forbidding it raises the total).

### 🧩 Worked: 6. Critical Connections in a Network (1192) ⭐

🔗 **[LeetCode 1192 · Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/)** — *Hard*

**Hard.** The canonical **bridges** problem; tests DFS low-link fluency.

**🌍 Real-world framing.** Auditing a network to find the one cable whose failure
would cut part of it off with no alternative route around.

**Restate.** Given an undirected server network, return every **critical**
connection — an edge whose removal splits the network.

**Expected result / sample I/O.** `n=4`,
`connections=[[0,1],[1,2],[2,0],[1,3]]` → **`[[1,3]]`** (edge orientation/order
may vary).

**Constraint clues & legality.** "Remove one edge and disconnect" defines a
bridge. Linear constraints rule out retesting connectivity per edge. The
`low[v] > disc[u]` test is legal for an undirected DFS tree edge; for a multigraph,
identify and skip only the exact parent edge so a parallel edge counts as a back
edge. Target: **O(V+E)**.

**The trigger** — "connection whose removal disconnects" is the literal definition
of a **bridge** → Tarjan low-link in one DFS.

**Brute force** — remove each edge and test connectivity with BFS/DFS:
**O(E·(V+E))** — too slow for large inputs but a valid fallback to mention.

**Key insight** — Edge `(u,v)` (tree edge) is a bridge iff `low[v] > disc[u]`:
`v`'s subtree has **no** back edge reaching `u` or above, so this edge is its only
lifeline.

**Alternatives.** Remove-each-edge + DFS is correct but O(E(V+E)). DSU can detect
whether adding an edge closes a cycle, but ordinary DSU cannot answer all bridge
deletions because it has no rollback/history. SCC algorithms are for directed
mutual reachability, not undirected edge criticality.

```kotlin
fun criticalConnections(n: Int, connections: List<List<Int>>): List<List<Int>> {
    val adj = Array(n) { mutableListOf<IntArray>() }       // [neighbour, edgeId]
    for ((edgeId, c) in connections.withIndex()) {
        adj[c[0]].add(intArrayOf(c[1], edgeId))
        adj[c[1]].add(intArrayOf(c[0], edgeId))
    }
    val disc = IntArray(n) { -1 }; val low = IntArray(n); var timer = 0
    val res = mutableListOf<List<Int>>()
    fun dfs(u: Int, parentEdge: Int) {
        disc[u] = timer; low[u] = timer; timer++
        for (edge in adj[u]) {
            val v = edge[0]; val edgeId = edge[1]
            if (edgeId == parentEdge) continue
            if (disc[v] == -1) {
                dfs(v, edgeId); low[u] = minOf(low[u], low[v])
                if (low[v] > disc[u]) res.add(listOf(u, v))
            } else low[u] = minOf(low[u], disc[v])
        }
    }
    for (i in 0 until n) if (disc[i] == -1) dfs(i, -1)
    return res
}
```

**Low-link dry run** — one valid DFS order is `0→1→2`, then `1→3`:

| Return from child | `disc[parent]` | child's `low` after back edges | bridge test | decision |
|---|---:|---:|---|---|
| `2 → 1` | 1 | 0 (via `2→0`) | `0 > 1` false | `1-2` lies on a cycle |
| `3 → 1` | 1 | 3 | `3 > 1` true | record `1-3` |
| `1 → 0` | 0 | 0 | `0 > 0` false | `0-1` lies on a cycle |

**Complexity** — **O(V+E)** time, **O(V+E)** space. **Why:** `low[v] > disc[u]`
precisely captures "no alternative route around this edge".

**Correctness proof idea.** `low[v]` is the earliest ancestor reachable from
`v`'s DFS subtree without using parent edge `(u,v)`. If it is greater than
`disc[u]`, no such alternate route reaches `u` or above, so deleting `(u,v)`
separates the subtree. Otherwise a back edge supplies a cycle around it.

**Variants** — **articulation points** (the same DFS, but asking about *vertices*:
`low[v] ≥ disc[u]` instead of `>`, plus the separate rule for the DFS root);
**biconnected components** (group the edges *between* articulation points, so each
group survives any single vertex failure); *Find Bridges* in a road network (the
identical algorithm under a different cover story).

### The rest — drill these

Each card states the task, the signal that identifies it, and **why** the named
algorithm is the correct one. The idea is here; the code is not — attempt the
problem before looking at the chapter template it points to.

#### [1514 · Path with Maximum Probability](https://leetcode.com/problems/path-with-maximum-probability/) ⭐ — Medium

- **What it asks.** Given an undirected graph whose edges each carry a success
  probability, return the largest product of probabilities along any path from
  `start` to `end`.
- **Signal.** Maximise a **product** of factors in `[0, 1]`, not a sum.
- **Approach.** Every factor is ≤ 1, so extending a path can only keep or shrink
  the product. That is the same monotonicity Dijkstra's popped-is-final argument
  needs, just pointing the other way — so run **Dijkstra** (Edsger Dijkstra) with a
  **max-heap** keyed on probability and multiply instead of add when relaxing.
  Equivalently, minimise `∑ −log(p)`: since `p ≤ 1`, every `−log(p) ≥ 0`, which is
  a plain non-negative-weight shortest path. Template in
  [Dijkstra's algorithm](#dijkstras-algorithm).
- **Complexity.** `O((V+E) log V)` time, `O(V+E)` space.
- **Watch out.** The stale-entry guard flips direction too: skip when
  `p < best[u]`, not `p > best[u]`.

#### [778 · Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) ⭐ — Hard

- **What it asks.** On a square grid of elevations, return the smallest possible
  value of the **largest cell** on any path from the top-left to the bottom-right.
- **Signal.** "Minimise the **maximum**" along a path — a bottleneck, not a total.
- **Approach.** Because the cost of a path is a `max` rather than a sum,
  extending a path can only keep or **raise** it. `max` is therefore monotone, the
  popped-is-final invariant survives, and Dijkstra works unchanged once you swap
  the relaxation to `dist[v] = min(dist[v], max(dist[u], value(v)))`. Two
  equivalents: binary-search a threshold `X` and BFS *"can I reach the end using
  only cells ≤ X?"*, or add cells in increasing value with **Union-Find** until
  the two corners share a root.
- **Complexity.** `O(V² log V)` time for the Dijkstra form.
- **Watch out.** Relaxing with `+` silently optimises a different objective and
  still returns a plausible-looking number.

#### [684 · Redundant Connection](https://leetcode.com/problems/redundant-connection/) ⭐ — Medium

- **What it asks.** Given an undirected graph built from a tree plus one extra
  edge, return the edge whose removal leaves a tree.
- **Signal.** "One extra edge makes a cycle."
- **Approach.** Feed the edges to **Union-Find** in the order given. `union(u, v)`
  returns `true` while it genuinely merges two components. The first time it
  returns `false`, `u` and `v` already shared a root — meaning a path between them
  already existed — so this edge closes the cycle and is the redundant one. No
  cycle-finding DFS is needed; the `false` return *is* the cycle detector.
- **Complexity.** `O(E·α(V))` time, `O(V)` space.

#### [721 · Accounts Merge](https://leetcode.com/problems/accounts-merge/) ⭐ — Medium

- **What it asks.** Given accounts, each a name followed by emails, merge all
  accounts that share at least one email and return each merged account as the
  name plus its sorted emails.
- **Signal.** "Merge things that share an attribute" — grouping, not routing.
- **Approach.** "Belongs to the same person" is an equivalence relation, which is
  exactly what **Union-Find** models. Union each account's first email with every
  other email in that account. Transitivity then comes for free: two accounts end
  up merged even when they share no email *directly*, as long as a chain of
  accounts links them — which is the part a naive pairwise comparison gets wrong.
  Finally bucket every email by `find(email)` and sort within each bucket.
- **Complexity.** `O(N·α(N))` for the unions plus the sort.

#### [261 · Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) ⭐ — Medium

- **What it asks.** Given `n` nodes and a list of undirected edges, return whether
  they form a tree.
- **Signal.** "Is this a tree?" — a connectivity **and** acyclicity question.
- **Approach.** A tree on `n` nodes is precisely "connected and acyclic", and any
  two of *connected*, *acyclic*, *exactly `n−1` edges* imply the third. So check
  the edge count is `n−1` first, then `union` every edge: if any call returns
  `false` the edge closed a cycle, so reject. With the count already correct, "no
  cycle" forces "connected", and you never need a separate traversal.
- **Complexity.** `O(E·α(V))` time, `O(V)` space.

#### [990 · Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) — Medium

- **What it asks.** Given equations of the form `a==b` and `a!=b` over single-letter
  variables, return whether all of them can hold simultaneously.
- **🌍 Real-world framing.** Seating rules at a wedding: some guests insist on
  sharing a table, others refuse to. Can every rule be honoured at once?
- **Signal.** Constraints that split into "must be the same" and "must differ".
- **Approach.** Equality is an equivalence relation, so make **two passes**. Pass
  one unions the two variables of every `a==b`; afterwards, two variables share a
  root exactly when the equalities *force* them equal. Pass two scans the `a!=b`
  equations: one is violated precisely when its two variables share a root.
  Inequality is not transitive, so it can only ever be checked, never unioned.
- **Complexity.** `O(N·α)` time, `O(1)` space (26 letters).
- **Watch out.** The order is load-bearing — a `!=` tested before all the unions
  are done can pass spuriously.

#### [1135 · Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) — Medium

- **What it asks.** Given cities and a list of weighted connection options, return
  the minimum total cost to connect every city, or report that it is impossible.
- **Signal.** "Connect **all** at minimum **total** cost" with edges given as a
  list — MST language, and sparse.
- **Approach.** Total cost, not route cost, so this is a minimum spanning tree and
  not a shortest path. Edges arrive as a list, so **Kruskal's algorithm** (Joseph
  Kruskal) fits: sort ascending and accept an edge only when `union` merges two
  components. The cut property guarantees each accepted edge is safe, because any
  lighter edge across that cut would already have been processed. If fewer than
  `V−1` edges are accepted, some city was never reachable.
- **Complexity.** `O(E log E)`, dominated by the sort.

#### 1168 · Optimize Water Distribution in a Village — Hard

- **What it asks.** Each house can either have a well dug at its own cost or be
  linked by a pipe to another house at a pipe cost. Supply every house for the
  minimum total cost.
- **Signal.** Two *kinds* of cost — one per node, one per pair.
- **Approach.** MST only understands **pairwise** costs, so the per-house well
  cost has nowhere to live. The **virtual-node trick** fixes that: invent a node
  `0` meaning "the water source", and turn each well cost into an edge
  `(0, house)` of that weight. Now "dig a well" and "lay a pipe" are both just
  edges, and supplying every house is exactly a minimum spanning tree over
  `houses + node 0`. Run Kruskal or Prim unchanged.
- **Complexity.** `O(E log E)`.

#### 1489 · Find Critical and Pseudo-Critical Edges in MST — Hard

- **What it asks.** Classify each edge of a weighted undirected graph as
  *critical* (present in every MST), *pseudo-critical* (present in some MST but
  not all), or neither.
- **Signal.** A question about MST **membership**, not MST weight.
- **Approach.** Turn both definitions into experiments against a baseline. Compute
  the MST weight `W` once. For an edge `e`: re-run Kruskal with `e` **forbidden** —
  if the total rises above `W`, or the graph no longer spans, then every MST needed
  `e`, so it is critical. Otherwise re-run with `e` **forced in** (union its
  endpoints and pre-add its weight) — if the total still equals `W`, some MST
  contains `e`, so it is pseudo-critical. Anything else is in no MST.
- **Complexity.** `O(E²·α)` — two Kruskal runs per edge.

#### [207 · Course Schedule](https://leetcode.com/problems/course-schedule/) ⭐ — Medium

- **What it asks.** Given courses and prerequisite pairs, return whether all
  courses can be finished.
- **Signal.** "Prerequisites" / "must happen before" — a directed dependency graph.
- **Approach.** Each prerequisite is a directed edge, and a legal completion order
  exists exactly when the graph is a **DAG** (directed acyclic graph). Kahn's
  algorithm repeatedly emits any vertex whose indegree has fallen to `0`. A vertex
  inside a cycle can never reach indegree `0`, because some other cycle member is
  always still waiting — so if the loop emits fewer than `V` vertices, a cycle
  exists and the answer is "no".
- **Complexity.** `O(V+E)` time and space.

#### [210 · Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) ⭐ — Medium

- **What it asks.** The same graph, but return an actual valid course order (or
  signal that none exists).
- **Signal.** "Give me the order", not just "is there one".
- **Approach.** Identical algorithm — the sequence Kahn emits **is** the answer.
  A vertex only leaves the queue after every prerequisite has already been emitted
  and decremented its indegree, so the output is a legal topological order by
  construction rather than by a later check. The same "fewer than `V` emitted"
  test detects the cycle case. See
  [Topological-order DP](#topological-order-dp--the-bridge-to-dp).
- **Complexity.** `O(V+E)` time and space.

#### [310 · Minimum Height Trees](https://leetcode.com/problems/minimum-height-trees/) — Medium

- **What it asks.** Given an undirected tree on `n` nodes, return every node that,
  used as the root, yields a tree of minimum height.
- **Signal.** "Best root" on a tree — a centre problem, not a shortest path.
- **Approach.** The best root sits at the **centre** of the tree's longest path:
  from any node further out, stepping one hop towards the centre strictly shortens
  the far side. Find the centre by **peeling** — repeatedly delete all current
  degree-1 nodes at once, like a BFS seeded with every leaf. Each peel strips a
  layer off *both* ends of the longest path, so whatever survives last is the
  centre, and a tree's centre is always one or two nodes.
- **Complexity.** `O(V+E)` time and space.
- **Watch out.** Stop as soon as `≤ 2` nodes remain, and handle the single-node
  tree, where the loop body never runs.

#### [399 · Evaluate Division](https://leetcode.com/problems/evaluate-division/) ⭐ — Medium

- **What it asks.** Given equations such as `a / b = 2.0`, answer queries of the
  form `x / y`, or report that a query is not determined by the input.
- **🌍 Real-world framing.** Unit conversion. `a / b = 2` is "one `a` equals two
  `b`", and answering `x / y` means chaining conversion factors along a path —
  metres → feet → inches.
- **Signal.** Ratios that chain — `a/b` and `b/c` should give you `a/c`.
- **Approach.** Make each variable a vertex and each equation `a / b = k` a pair
  of directed edges: `a → b` weighted `k` and `b → a` weighted `1/k`. A query
  `x / y` is then the **product** of edge weights along any path `x → y`, and a
  consistent input gives the same product on every path. Either DFS from `x`
  multiplying as you descend, or use a **weighted Union-Find** storing each node's
  ratio to its root, making a query `weight(x) / weight(y)`. No path ⇒ undetermined.
- **Complexity.** `O(Q·(V+E))` for the DFS form.

#### [815 · Bus Routes](https://leetcode.com/problems/bus-routes/) — Hard

- **What it asks.** Given bus routes as lists of stops, return the fewest buses
  you must ride to travel from a source stop to a target stop.
- **Signal.** The cost being counted is **buses boarded**, not stops passed.
- **Approach.** Model what is actually being counted: make each **route** a
  vertex, not each stop. Two routes are adjacent when they share a stop — build a
  `stop → routes` index once so you can find those adjacencies without comparing
  every pair of routes. Every hop between routes now costs exactly one bus, the
  graph is unweighted, and plain **BFS** from the routes serving the source gives
  the fewest changes. A stop-as-vertex BFS would minimise stops travelled, which
  is a different question.
- **Complexity.** `O(total number of stops across all routes)`.

#### [127 · Word Ladder](https://leetcode.com/problems/word-ladder/) ⭐ — Hard

- **What it asks.** Given a begin word, an end word and a dictionary, return the
  length of the shortest transformation sequence that changes one letter at a
  time, with every intermediate word present in the dictionary.
- **Signal.** "One letter at a time" — every move costs the same.
- **Approach.** Words are vertices; a single-letter change is an edge of cost `1`.
  Equal edge costs mean this is an **unweighted** shortest path, so plain **BFS**
  is correct and optimal — the first time you dequeue the end word you have the
  shortest chain, no heap needed. Comparing every pair of words to build edges is
  quadratic in the dictionary; instead bucket words by wildcard patterns
  (`hit` → `*it`, `h*t`, `hi*`), so a word's neighbours are the other members of
  its `L` buckets.
- **Complexity.** `O(N·L²)` for `N` words of length `L`.

#### [505 · The Maze II](https://leetcode.com/problems/the-maze-ii/) — Medium

- **What it asks.** A ball rolls in a chosen direction until it hits a wall.
  Return the fewest cells travelled from start to destination.
- **Signal.** The mover cannot stop wherever it likes.
- **Approach.** Because the ball cannot halt mid-roll, individual cells are **not**
  the vertices — the **stopping points** are, and one edge is a whole roll whose
  weight is the number of cells it covered. Those weights differ, so BFS (which
  assumes equal costs) is wrong. They are all non-negative, so **Dijkstra** is
  right, relaxing normally with
  `dist[stop] = min(dist[stop], dist[u] + rollLength)`.
- **Complexity.** `O((V+E) log V)`.

#### 1334 · City With the Smallest Number of Neighbors at a Threshold Distance — Medium

- **What it asks.** Given a weighted undirected graph and a distance threshold,
  return the city with the fewest other cities reachable within that threshold.
- **Signal.** *Every* city is a source, and `V` is small.
- **Approach.** The question is about all pairs, not one source, so running a
  Dijkstra per city is more machinery than the small `V` justifies.
  **Floyd–Warshall** (Robert Floyd and Stephen Warshall) fills the whole distance
  matrix with three loops and `k` outermost, where stage `k` means "vertices
  `0..k` are allowed as stopovers". Then one `O(V²)` sweep counts, per city, how
  many entries in its row are `≤` the threshold. Template in
  [Floyd–Warshall](#floydwarshall).
- **Complexity.** `O(V³)` time, `O(V²)` space.
- **Watch out.** Keep `k` outermost, guard against adding two "no route"
  sentinels, and apply whatever tie-break the statement specifies.

#### [1319 · Number of Operations to Make Network Connected](https://leetcode.com/problems/number-of-operations-to-make-network-connected/) — Medium

- **What it asks.** Given `n` computers and a list of cables, you may unplug any
  cable and replug it elsewhere. Return the fewest moves that connect every
  computer, or report that it cannot be done.
- **Signal.** "Rearrange existing connections", not "buy new ones".
- **Approach.** Two independent facts settle it. First, merging `c` components
  into one always takes exactly `c − 1` cables, because a single cable can join at
  most two components. Second, a spare cable exists whenever some cable is
  **redundant** — which is exactly a `union` call that returned `false`. So run
  **Union-Find** over the cables, count the components `c`, and answer `c − 1`;
  the job is possible only when you hold at least `n − 1` cables in total.
- **Complexity.** `O(E·α)` time, `O(V)` space.

#### 947 · Most Stones Removed with Same Row or Column — Medium

- **What it asks.** Stones sit on a grid; you may remove a stone if another stone
  shares its row or its column. Return the largest number you can remove.
- **🌍 Real-world framing.** Clearing a warehouse floor where a pallet may only be
  moved while another pallet still shares its aisle row or column.
- **Signal.** "Removable while a partner remains" — a grouping question wearing a
  simulation costume.
- **Approach.** Union stones that share a row or a column (cheaply: union each
  stone's row identifier with its column identifier). Within one connected group
  you can always strip down to a **single** survivor — remove stones in the
  reverse of a spanning-tree order, so each one still has a partner at the moment
  it goes. You can never remove a group's last stone, so the answer is
  `n − (number of components)`. No simulation of the removals is needed.
- **Complexity.** `O(N·α)`.

#### [332 · Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) — Hard

- **What it asks.** Given flight tickets, use **every ticket exactly once**
  starting from `"JFK"`, returning the lexicographically smallest itinerary.
- **Signal.** "Use every edge once" — not every *vertex* once.
- **Approach.** "Every edge exactly once" is the definition of an **Eulerian
  path**, so the tool is **Hierholzer's algorithm** (Carl Hierholzer), not an
  ordinary DFS. Keep each airport's destinations in a min-heap so the walk always
  takes the smallest unused ticket — lexicographic order falls out for free. Walk
  greedily until stuck; append an airport to the route only once it has no tickets
  left, then reverse. That deferred append is what splices a dead-end back into
  the right place. Walkthrough in [Eulerian paths](#eulerian-paths-and-circuits).
- **Complexity.** `O(E log E)` because of the per-airport heaps.
- **Watch out.** A duplicated ticket is a **separate edge** — keep it as a second
  heap entry, not a deduplicated one.

**⭐ Must-do core:** 1514, 778, 684, 721, 261, 207, 210, 399, 127 — plus the two
already fully worked above, **787 Cheapest Flights Within K Stops** and
**1192 Critical Connections in a Network**.

---

## 📚 References & further reading

**Deep dives**
- [Dijkstra (CP-Algorithms)](https://cp-algorithms.com/graph/dijkstra.html) — the priority-queue SSSP and why it needs non-negative weights.
- [Bellman–Ford (CP-Algorithms)](https://cp-algorithms.com/graph/bellman_ford.html) — negative edges and negative-cycle detection.
- [Floyd–Warshall (CP-Algorithms)](https://cp-algorithms.com/graph/all-pair-shortest-path-floyd-warshall.html) — all-pairs shortest paths in `O(V³)`.
- [Kruskal's MST (CP-Algorithms)](https://cp-algorithms.com/graph/mst_kruskal.html) — union-find-driven minimum spanning tree.
- [Strongly connected components (CP-Algorithms)](https://cp-algorithms.com/graph/strongly-connected-components.html) — Kosaraju / Tarjan and the condensation graph.

**Visualise it**
- [VisuAlgo · Single-source shortest paths](https://visualgo.net/en/sssp) — Dijkstra and Bellman-Ford relaxations animated.
- [VisuAlgo · Minimum spanning tree](https://visualgo.net/en/mst) — Kruskal vs Prim side by side.

**Practice**
- [CSES · Graph Algorithms](https://cses.fi/problemset/) — shortest-path, MST, and SCC tasks with tight limits.
- [USACO Guide · Shortest paths (Gold)](https://usaco.guide/gold/shortest-paths) — a structured path from Dijkstra to negative weights.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [13 · Graphs — Fundamentals](13-graphs-fundamentals.md) | [README](README.md) | [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) |
