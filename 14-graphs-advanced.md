# 14 · Graphs — Shortest Paths, MST & Beyond

> Chapter 13 taught you to *walk* a graph (BFS/DFS, topological sort, connected
> components). This chapter teaches you to **optimise over** a graph: find the
> cheapest route, the lightest tree that connects everything, the edges whose
> removal disconnects the network. The single most valuable thing here is the
> **shortest-path decision table** — get the algorithm choice right and the code
> almost writes itself; get it wrong and you'll pour a correct implementation of
> the *wrong* algorithm into the interview and fail.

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
[Kruskal](#kruskals-algorithm) ·
[Prim](#prims-algorithm) ·
[Union-Find](#union-find-operationally) ·
[Strongly connected components](#strongly-connected-components) ·
[Bridges & articulation points](#bridges-and-articulation-points) ·
[Eulerian paths](#eulerian-paths-and-circuits) ·
[Max-flow / min-cut](#max-flow-min-cut-and-bipartite-matching) ·
[Problem set](#-problem-set--advanced-graphs)

---

## Question-decoding card

Before naming an algorithm, decode **what object is being optimised or
classified**. "Weighted graph" is not enough: shortest path, MST, and SCC can all
appear on the same graph and answer different questions.

| Graph / choice model | Expected answer | Guarantees to extract | Constraint signals | Legality preconditions | Target complexity | First candidate |
|---|---|---|---|---|---|---|
| One source, minimise route cost to one/all vertices | distance, path, or unreachable marker | directed/undirected; edge-weight domain; stop/resource bound | sparse `E ≪ V²`; `V,E` large; weights are 0/1, non-negative, or may be negative | Dijkstra needs non-negative edge weights; BFS needs equal weights; a stop cap must be part of the state | O(V+E) or O((V+E) log V) | BFS / 0-1 BFS / Dijkstra |
| Connect **all** vertices for minimum **total edge cost** | tree cost and sometimes its `V-1` edges | undirected; graph connected or failure allowed; explicit vs implicit edges | complete/dense graph suggests O(V²) Prim; sparse edge list suggests sort | MST is not a route problem; chosen edges must remain acyclic and eventually connect all vertices | O(E log E) or O(V²) | Kruskal (sparse) / Prim (dense) |
| Partition a directed graph into mutually reachable groups | component ID/list, often a condensation DAG | direction matters; reachability both ways | linear-time expectation; downstream topo/DP after collapsing cycles | SCC applies to directed mutual reachability, not ordinary undirected components | O(V+E) | Kosaraju / Tarjan |
| Find edges/vertices whose deletion disconnects an undirected graph | bridges or articulation points | undirected; parallel-edge handling may matter | `V,E` up to large linear scale | low-link bridge rule is for DFS tree edges; skip the parent **edge**, not every parent vertex, if parallel edges exist | O(V+E) | Tarjan low-link DFS |
| Satisfy prerequisites / dependencies | topological order, cycle flag, DAG path DP | directed; all vertices may not be reachable from one source | linear target; indegrees supplied or cheap to build | topo order exists only for a DAG | O(V+E) | Kahn / DFS topo |
| Route units through capacities or make maximum matching | max flow, min cut, matching pairs | non-negative capacities; integral capacities when an integral matching/flow is expected | moderate `V,E`; capacities rather than additive costs | every augmentation must update forward **and reverse** residual capacity | algorithm-dependent | Dinic / Hopcroft-Karp |

> **Decode in this order:** answer shape → edge semantics → guarantees → state
> dimensions → complexity. Only then choose the algorithm.

## The shortest-path decision table

**This table is the chapter.** Almost every shortest-path interview question is a
disguised row in it. Read the constraints, find the row, write the algorithm.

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

Throughout this chapter graphs are represented as an **adjacency list**:

```kotlin
// adj[u] = list of edges leaving u, each edge = intArrayOf(neighbour, weight)
val adj = Array(n) { mutableListOf<IntArray>() }
// add a directed edge u -> v with weight w
adj[u].add(intArrayOf(v, w))
// for an undirected edge, add both directions
```

---

## Do not confuse shortest path, MST, and SCC

These are commonly mixed up because all three consume "a graph." Their objective,
state, and proof are unrelated:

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

**In one line** — From a single source, repeatedly *settle* the nearest
un-settled vertex and relax its outgoing edges; because weights are non-negative,
a settled distance is final forever.

**🌍 Real-world analogy** — Water flooding out of a spring through a network of
pipes. The wavefront reaches the *closest* junction first, and once the water has
arrived somewhere it never "un-arrives" — there is no way for a later, longer
route to beat the one that already got there. Dijkstra is that flood, simulated
one nearest-junction-at-a-time.

**🧠 Why it works** ⭐ — The engine is one **greedy invariant**:

> **When a vertex `u` is popped from the priority queue with the smallest
> tentative distance, that tentative distance is already its true shortest
> distance and will never change.**

*Proof sketch (by contradiction).* Suppose `u` is popped with tentative value
`d[u]`, but the true shortest distance `δ(u) < d[u]`. The real shortest path from
the source `s` to `u` starts inside the set of already-settled vertices (at least
`s` is settled) and at some point leaves it — let `(x, y)` be the first edge on
that path crossing from settled to unsettled, so `x` is settled and `y` is not.
When `x` was settled we relaxed `(x, y)`, so `d[y] ≤ δ(x) + w(x,y) = δ(y)` (that
prefix is a shortest path). Because all edge weights are **≥ 0**, the rest of the
path from `y` to `u` has non-negative length, so `δ(y) ≤ δ(u) < d[u]`. Therefore
`d[y] ≤ δ(y) < d[u]` — but then `y`, not `u`, would have the smallest tentative
value and would have been popped first. Contradiction. ∎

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

| Step | Popped | dist[A] | dist[B] | dist[C] | Note |
|------|--------|---------|---------|---------|------|
| init | — | 0 | ∞ | ∞ | |
| 1 | A (0) | 0 | 2 | 3 | relax A→B=2, A→C=3 |
| 2 | **B (2)** | 0 | **2 ← finalised** | 3 | B popped as the min → committed to 2 |
| 3 | C (3) | 0 | 2 | 3 | relax C→B: 3+(−2)=1 < 2 … too late |

The instant `B` is popped at distance **2**, Dijkstra *commits* to 2 — but the
true answer is **1**. The negative edge `C→B` would have improved `B`, yet `C`
is processed *after* `B`. The greedy invariant "popped ⇒ final" is exactly what a
negative edge can violate. (In the lazy-deletion code below, `B` would actually
get re-added with distance 1 and reprocessed — so this tiny case might *print* 1 —
but that reprocessing is precisely what destroys the `O((V+E) log V)` bound; on
larger graphs it can go **exponential**, and on a **negative cycle it never
terminates**. Use Bellman–Ford when negatives are possible.)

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
    // Entry = [tentativeDistance, vertex], ordered by distance ascending.
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })
    pq.add(intArrayOf(0, src))

    while (pq.isNotEmpty()) {
        val (d, u) = pq.poll()
        if (d > dist[u]) continue            // ← lazy deletion: stale entry, skip
        for (e in adj[u]) {
            val v = e[0]; val w = e[1]
            val nd = d + w                    // d is finite here; w >= 0
            if (nd < dist[v]) {
                dist[v] = nd
                pq.add(intArrayOf(nd, v))     // push the improved entry
            }
        }
    }
    return dist
}
```

**Why lazy deletion instead of decrease-key?** The textbook Dijkstra calls
`decrease-key` to lower a vertex's priority in place. But `java.util.PriorityQueue`
(a binary heap) has **no O(log n) decrease-key** — locating the element is O(n).
So on the JVM we don't mutate the old entry; we just **push a new, smaller entry**
and let the old one rot. When the stale entry finally surfaces, the guard
`if (d > dist[u]) continue` discards it in O(1). The heap can hold up to `E`
entries instead of `V`, but `log E = O(log V)` for simple graphs (`E ≤ V²`), so the
bound is unchanged and the code is far simpler and cache-friendlier. This is the
**idiomatic Dijkstra on the JVM** — write it this way in the interview.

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
fun networkDelayTime(times: Array<IntArray>, n: Int, k: Int): Int {
    val adj = Array(n + 1) { mutableListOf<IntArray>() }   // nodes are 1..n
    for (t in times) adj[t[0]].add(intArrayOf(t[1], t[2]))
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
(Equivalently, minimise `∑ −log(p)`: since `p ≤ 1`, `−log(p) ≥ 0`, so it's a
non-negative-weight shortest path — the classic reduction.)

```kotlin
fun maxProbability(n: Int, edges: Array<IntArray>, succ: DoubleArray, start: Int, end: Int): Double {
    val adj = Array(n) { mutableListOf<Pair<Int, Double>>() }
    for (i in edges.indices) {
        val (a, b) = edges[i]
        adj[a].add(b to succ[i]); adj[b].add(a to succ[i])   // undirected
    }
    val best = DoubleArray(n)                                  // best[v] = max product to v
    best[start] = 1.0
    val pq = PriorityQueue<Pair<Double, Int>>(compareByDescending { it.first }) // MAX-heap
    pq.add(1.0 to start)
    while (pq.isNotEmpty()) {
        val (p, u) = pq.poll()
        if (p < best[u]) continue                             // stale
        if (u == end) return p
        for ((v, pe) in adj[u]) {
            if (p * pe > best[v]) { best[v] = p * pe; pq.add(best[v] to v) }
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
fun minimumEffortPath(heights: Array<IntArray>): Int {
    val R = heights.size; val C = heights[0].size
    val effort = Array(R) { IntArray(C) { Int.MAX_VALUE } }
    effort[0][0] = 0
    val pq = PriorityQueue<IntArray>(compareBy { it[0] })   // [effort, r, c]
    pq.add(intArrayOf(0, 0, 0))
    val dirs = arrayOf(intArrayOf(0,1), intArrayOf(0,-1), intArrayOf(1,0), intArrayOf(-1,0))
    while (pq.isNotEmpty()) {
        val (e, r, c) = pq.poll()
        if (e > effort[r][c]) continue
        if (r == R - 1 && c == C - 1) return e
        for (d in dirs) {
            val nr = r + d[0]; val nc = c + d[1]
            if (nr in 0 until R && nc in 0 until C) {
                val ne = maxOf(e, Math.abs(heights[nr][nc] - heights[r][c]))  // ← max, not +
                if (ne < effort[nr][nc]) { effort[nr][nc] = ne; pq.add(intArrayOf(ne, nr, nc)) }
            }
        }
    }
    return 0
}
```

(Both problems also fall to **binary search on the answer** + BFS/union-find, or
to a **Kruskal-style union-find** that adds cells/edges in increasing weight until
source and target connect — see [minimax via union-find](#kruskals-algorithm).)

---

## 0-1 BFS

**In one line** — When every edge weighs **0 or 1**, replace Dijkstra's heap with
a **double-ended queue**: push 0-weight neighbours to the *front*, 1-weight
neighbours to the *back*. Same shortest paths, but O(V+E).

**🌍 Real-world analogy** — A metro map where staying on the same line is *free*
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
    val dq = ArrayDeque<IntArray>()                 // [queuedDistance, vertex]
    dq.addFirst(intArrayOf(0, src))
    while (dq.isNotEmpty()) {
        val (queuedDistance, u) = dq.removeFirst()
        if (queuedDistance != dist[u]) continue     // stale entry from an older, worse route
        for (e in adj[u]) {
            val v = e[0]; val w = e[1]   // w is 0 or 1
            require(w == 0 || w == 1) { "0-1 BFS requires edge weights 0 or 1" }
            val nextDistance = queuedDistance + w
            if (nextDistance < dist[v]) {
                dist[v] = nextDistance
                val entry = intArrayOf(nextDistance, v)
                if (w == 0) dq.addFirst(entry) else dq.addLast(entry)   // ← the whole trick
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

---

## Bellman–Ford

**In one line** — Relax **every** edge, **V−1** times. No greedy, no heap — brute
relaxation that is immune to negative edges and can **detect negative cycles**.

**🌍 Real-world analogy** — Currency arbitrage. Each "edge" is an exchange rate;
negative-weight cycles are money-printing loops. Bellman–Ford is the auditor who
re-checks *every* conversion repeatedly until nothing improves — and if something
*still* improves after the books should have settled, they've found the illegal
money loop.

**🧠 Why it works** ⭐ — **Invariant for the in-place code below:** *after round
`i`, every path with at most `i` edges has had a chance to set its endpoint's
distance.* In-place updates may discover a path with **more** than `i` edges early
when its edges happen to appear in helpful order, so do not claim exact
edge-layer semantics unless each round reads from a snapshot.

Base case: before any round, only `dist[src] = 0` (zero edges). Inductive step:
take any path of at most `i` edges. Its prefix to predecessor `u` has at most
`i−1` edges and was available by the previous round; round `i` scans edge `u→v`,
so the full path can relax `v`. Extra in-place improvements are also costs of real
walks; when no reachable negative cycle exists, they cannot undercut the true
shortest path. A reachable negative cycle is caught by the extra detection pass.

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
    val inf = Long.MAX_VALUE / 4
    val dist = LongArray(n) { inf }
    dist[src] = 0L
    repeat(n - 1) {                                    // V-1 rounds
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

---

## Floyd–Warshall

**In one line** — All-pairs shortest paths by dynamic programming over
*"which intermediate vertices am I allowed to route through?"* — three nested
loops, `k` **outermost**.

**🌍 Real-world analogy** — A flight-connections table. You start with only direct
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

**⚠️ Why the `k` loop MUST be outermost.** Stage `D_{k+1}` depends on the completed
stage `D_k`. Making `k` the outer loop finishes all routes using earlier
intermediates before introducing vertex `k`. We can collapse the stages to a
**2D array updated in place**, because
`D_k[i][k]` and `D_k[k][j]` are not improved by allowing `k` as an intermediate
(routing `i→k` through `k` itself is pointless; `D_k[k][k]=0` with no negative
cycle), so the current-round values equal the previous-round values for those two
cells. If you put `k` inside, stages mix before `D_k` is complete and the
recurrence no longer applies.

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
    val inf = Long.MAX_VALUE / 4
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

---

## Shortest and longest path in a DAG

**In one line** — On a **Directed Acyclic Graph**, process vertices in
**topological order** and relax edges once; every vertex is final when you reach
it — even with negative weights — in **O(V+E)**.

**🌍 Real-world analogy** — A project schedule of tasks with dependencies. Because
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
    val inf = Long.MAX_VALUE / 4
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

---

## MST — the cut and cycle properties

A **Minimum Spanning Tree** of a connected, undirected, weighted graph is a subset
of edges that connects all `V` vertices with **no cycle** and **minimum total
weight** (exactly `V−1` edges). Both classic algorithms — Kruskal and Prim — are
*greedy*, and both are correct for the **same** reason: two structural facts about
MSTs. Learn the properties; the algorithms are corollaries.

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

---

## Kruskal's algorithm

**In one line** — Sort all edges ascending; add each edge that connects two
*different* components (checked with **Union-Find**); stop at `V−1` edges.

**🌍 Real-world analogy** — Laying the cheapest possible fibre between towns. Rank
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

**Kotlin template:**

```kotlin
class DSU(n: Int) {
    val parent = IntArray(n) { it }
    val rank = IntArray(n)
    fun find(x: Int): Int {                       // path compression
        var r = x
        while (parent[r] != r) r = parent[r]
        var c = x
        while (parent[c] != c) { val nxt = parent[c]; parent[c] = r; c = nxt }
        return r
    }
    fun union(a: Int, b: Int): Boolean {          // union by rank; false if already joined
        val ra = find(a); val rb = find(b)
        if (ra == rb) return false
        when {
            rank[ra] < rank[rb] -> parent[ra] = rb
            rank[ra] > rank[rb] -> parent[rb] = ra
            else -> { parent[rb] = ra; rank[ra]++ }
        }
        return true
    }
}

// edges: array of [u, v, w]. Returns null if no spanning tree exists.
fun kruskal(n: Int, edges: Array<IntArray>): Long? {
    if (n == 0) return 0L
    edges.sortBy { it[2] }                         // O(E log E)
    val dsu = DSU(n)
    var total = 0L; var used = 0
    for (e in edges) {
        if (dsu.union(e[0], e[1])) {               // connects two components?
            total += e[2].toLong(); used++
            if (used == n - 1) break
        }
    }
    return if (used == n - 1) total else null
}
```

`null` means disconnected. It is safer than `-1`, which could also be a valid MST
total when negative edge weights are allowed.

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

---

## Prim's algorithm

**In one line** — Grow **one** tree from an arbitrary start vertex, repeatedly
pulling in the **cheapest edge that leaves the tree** (via a min-heap), until all
vertices are in.

**🌍 Real-world analogy** — A power grid expanding outward from one station. At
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

---

## Union-Find (operationally)

Union-Find (a.k.a. **Disjoint Set Union**, DSU) maintains a partition of elements
into disjoint sets with two near-O(1) operations: `find(x)` (which set?) and
`union(a, b)` (merge two sets). It's the engine behind Kruskal and behind a whole
family of *connectivity* problems. The full treatment — the `α(n)` inverse-Ackermann
analysis, union-by-rank vs by-size, rollback/persistent DSU — lives in
[20 · Advanced Data Structures](20-advanced-data-structures.md#-union-find-disjoint-set-union). Here is
what you use operationally (the `DSU` class from [Kruskal](#kruskals-algorithm)):

**With path compression + union by rank, `m` operations on `n` elements run in
O(m · α(n))**, where `α` (inverse Ackermann) is ≤ 4 for any realistic input — call
it *amortised constant*.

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
inside Kruskal.

---

## Strongly connected components

**In one line** — In a **directed** graph, an SCC is a maximal set of vertices
where **everyone can reach everyone** (mutually reachable). Collapsing each SCC to
a single node turns any digraph into a **DAG** (the *condensation*).

**🌍 Real-world analogy** — Groups of friends who can all eventually reach each
other through one-way "follows". Within a clique, follow-chains loop back to
everyone; between cliques, influence flows only one way. Zoom out and the cliques
form a hierarchy with no loops.

**🧠 Why it works — Kosaraju (two passes + reversed graph)** ⭐

1. **DFS the original graph**, pushing each vertex onto a stack when it
   *finishes* (post-order).
2. **Reverse every edge** (the transpose `Gᵀ`).
3. **DFS `Gᵀ` in decreasing finish-time order** (pop the stack). Each DFS tree is
   exactly one SCC.

*Why the reversed second pass works.* Finish times give a topological-like order
of the **condensation DAG**: the SCC finishing last is a **source** SCC of `G`.
Reversing edges makes source SCCs into **sink** SCCs, so a DFS from the
latest-finishing vertex in `Gᵀ` can reach *only* its own SCC — it cannot leak into
another SCC because in `Gᵀ` the edges to other SCCs point the wrong way. Peel it
off, move to the next-latest unvisited vertex, repeat.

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
    fun dfs1(s: Int) {
        val st = ArrayDeque<IntArray>(); st.addLast(intArrayOf(s, 0)); visited[s] = true
        while (st.isNotEmpty()) {
            val top = st.last(); val u = top[0]
            if (top[1] < adj[u].size) {
                val v = adj[u][top[1]++]
                if (!visited[v]) { visited[v] = true; st.addLast(intArrayOf(v, 0)) }
            } else { order.add(u); st.removeLast() }   // finished u
        }
    }
    for (i in 0 until n) if (!visited[i]) dfs1(i)

    val radj = Array(n) { mutableListOf<Int>() }  // transpose
    for (u in 0 until n) for (v in adj[u]) radj[v].add(u)

    // Pass 2 — DFS transpose in reverse finish order.
    val comp = IntArray(n) { -1 }
    val sccs = ArrayList<MutableList<Int>>()
    for (i in order.indices.reversed()) {
        val s = order[i]
        if (comp[s] != -1) continue
        val group = mutableListOf<Int>()
        val st = ArrayDeque<Int>(); st.addLast(s); comp[s] = sccs.size
        while (st.isNotEmpty()) {
            val u = st.removeLast(); group.add(u)
            for (v in radj[u]) if (comp[v] == -1) { comp[v] = sccs.size; st.addLast(v) }
        }
        sccs.add(group)
    }
    return sccs
}
```

**Tarjan (low-link) — one pass.** A single DFS maintains `disc[u]`, `low[u]`, and
`onStack[u]`. Here `low[u]` is the smallest discovery time reachable while staying
inside the current unfinished SCC candidate. The edge rules are:

```kotlin
if (disc[v] == -1) {                 // DFS-tree edge
    dfs(v)
    low[u] = minOf(low[u], low[v])
} else if (onStack[v]) {             // edge into the active SCC candidate
    low[u] = minOf(low[u], disc[v])
}                                    // edge to a completed SCC: ignore for low-link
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

---

## Bridges and articulation points

**In one line** — A **bridge** is an edge whose removal disconnects the graph; an
**articulation point** is a vertex whose removal does. Both are found in one DFS
using **discovery times and low-link** values.

**🌍 Real-world analogy** — Single points of failure in a network. A bridge is the
*one cable* whose cut splits the network; an articulation point is the *one router*
whose failure partitions it. Finding them is a reliability audit.

**🧠 Why it works — the low-link idea** ⭐ — DFS assigns each vertex a discovery
time `disc[u]`. Define `low[u]` = the *earliest* discovery time reachable from
`u`'s DFS subtree using tree edges and **at most one back edge**. For a tree edge
`u → v`:

> **`low[v] > disc[u]` ⇒ edge `(u, v)` is a bridge.**

**In words:** `low[v] > disc[u]` says *the entire subtree rooted at `v` has no back
edge that climbs to `u` or any ancestor of `u`.* So the **only** way out of `v`'s
subtree to the rest of the graph is through the edge `(u, v)` itself. Cut that
edge and the subtree falls off — it's a bridge. If instead some descendant of `v`
had a back edge reaching `u` or higher (`low[v] ≤ disc[u]`), there'd be an
alternative route and the edge would be redundant.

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

---

## Eulerian paths and circuits

**In one line** — An **Eulerian path** uses **every edge exactly once**; a circuit
is an Eulerian path that returns to start. **Hierholzer's algorithm** builds one in
**O(E)**.

**🌍 Real-world analogy** — The *Seven Bridges of Königsberg*: can you walk a route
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
fun findItinerary(tickets: List<List<String>>): List<String> {
    // Min-heaps so we always take the smallest destination first.
    val graph = HashMap<String, PriorityQueue<String>>()
    for (t in tickets) graph.getOrPut(t[0]) { PriorityQueue() }.add(t[1])
    val route = ArrayDeque<String>()
    val stack = ArrayDeque<String>().apply { addLast("JFK") }
    var consumedEdges = 0
    while (stack.isNotEmpty()) {
        val u = stack.last()
        val nbrs = graph[u]
        if (nbrs != null && nbrs.isNotEmpty()) {
            stack.addLast(nbrs.poll())          // dive into smallest unused edge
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

---

## Topological-order DP — the bridge to DP

Everything in the [DAG section](#shortest-and-longest-path-in-a-dag) generalises:
**most dynamic programming is longest/shortest path on the implicit DAG of
subproblems.** The subproblem "states" are vertices; a dependency "solve `A` before
`B`" is a directed edge `A → B`; the DP recurrence is exactly *relaxation in
topological order*.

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
Memoised DFS visits the same states and edges once, so it is also O(V+E). Use the
topological sweep when you already have indegrees/order, want an iterative
stack-safe solution, or need answers for many starts. Use memo DFS when the graph
is implicit and only a small reachable portion may be needed. Both are DP; one
chooses states bottom-up, the other on demand. A dead end other than `E` must
return `-∞`, not `0`, or it would pretend an incomplete path reached the target.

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

- **Ford–Fulkerson**: repeatedly find an *augmenting path* with spare capacity in
  the **residual graph** and push flow along it. With arbitrary path choice its
  termination/running time is not polynomial in general.
- **Edmonds–Karp**: Ford–Fulkerson using **BFS** to pick the *shortest* augmenting
  path → **O(V·E²)**, polynomial and easy to code.
- **Dinic's**: level graph + blocking flows → **O(V²·E)** (and much faster in
  practice); the go-to for competitive programming.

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
- **Hopcroft–Karp** does it directly in **O(E·√V)** — the fast specialised
  algorithm (worth *naming*).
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
fun findCircleNum(isConnected: Array<IntArray>): Int {
    val n = isConnected.size
    val dsu = DSU(n)                          // from the Kruskal section
    for (i in 0 until n)
        for (j in i + 1 until n)
            if (isConnected[i][j] == 1) dsu.union(i, j)
    return (0 until n).count { dsu.find(it) == it }   // roots = components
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
fun networkDelayTime(times: Array<IntArray>, n: Int, k: Int): Int {
    val adj = Array(n + 1) { mutableListOf<IntArray>() }
    for (t in times) adj[t[0]].add(intArrayOf(t[1], t[2]))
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
fun minimumEffortPath(heights: Array<IntArray>): Int {
    val R = heights.size; val C = heights[0].size
    val eff = Array(R) { IntArray(C) { Int.MAX_VALUE } }; eff[0][0] = 0
    val pq = PriorityQueue<IntArray>(compareBy { it[0] }); pq.add(intArrayOf(0, 0, 0))
    val dirs = arrayOf(intArrayOf(0,1), intArrayOf(1,0), intArrayOf(0,-1), intArrayOf(-1,0))
    while (pq.isNotEmpty()) {
        val (e, r, c) = pq.poll()
        if (e > eff[r][c]) continue
        if (r == R - 1 && c == C - 1) return e
        for (d in dirs) {
            val nr = r + d[0]; val nc = c + d[1]
            if (nr in 0 until R && nc in 0 until C) {
                val ne = maxOf(e, Math.abs(heights[nr][nc] - heights[r][c]))
                if (ne < eff[nr][nc]) { eff[nr][nc] = ne; pq.add(intArrayOf(ne, nr, nc)) }
            }
        }
    }
    return 0
}
```

**Priority-queue dry run** — showing only useful pops/updates:

| Pop `(effort,r,c)` | useful neighbour updates | best effort to goal | decision |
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

**Variants** — *Connecting Cities With Minimum Cost* (1135, sparse → Kruskal);
*Optimize Water Distribution* (1168, virtual-node trick); *Find Critical and
Pseudo-Critical Edges in MST* (1489).

### 🧩 Worked: 6. Critical Connections in a Network (1192) ⭐

🔗 **[LeetCode 1192 · Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/)** — *Hard*

**Hard.** The canonical **bridges** problem; tests DFS low-link fluency.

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

**Variants** — **articulation points** (vertices, `low[v] ≥ disc[u]` + root rule);
biconnected components; *Find Bridges* in a road network.

### The rest — trigger → insight table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| 1514 | [Path with Maximum Probability](https://leetcode.com/problems/path-with-maximum-probability/) ⭐ | Med | max product, edges in [0,1] | Dijkstra with a **max-heap**, multiply on relax; factors ≤1 keep it monotonic | O((V+E) log V) |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) ⭐ | Hard | minimise the **max** cell on a path | minimax Dijkstra (`max` relax) or binary-search + BFS or Kruskal-union-find | O(V² log V) |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) ⭐ | Med | one extra edge makes a cycle | the edge whose `union` returns **false** closes the cycle | O(E·α) |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) ⭐ | Med | merge accounts sharing an email | Union-Find over emails, then group by root and sort | O(N·α + sort) |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) ⭐ | Med | is it a tree? | exactly `n−1` edges **and** no union returns false (connected + acyclic) | O(E·α) |
| 990 | [Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) | Med | `a==b` / `a!=b` constraints | union all `==`, then verify no `!=` shares a root | O(N·α) |
| 1135 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) | Med | connect all cities cheapest | Kruskal; −1 if fewer than V−1 edges used | O(E log E) |
| 1168 | Optimize Water Distribution | Hard | per-house well **or** pipe | **virtual node 0**: well = edge (0, house); then MST | O(E log E) |
| 1489 | Find Critical & Pseudo-Critical Edges in MST | Hard | classify each MST edge | baseline MST; edge critical if excluding raises weight, pseudo if forcing keeps it | O(E² α) |
| 207 | [Course Schedule](https://leetcode.com/problems/course-schedule/) ⭐ | Med | prereqs, detect cycle | topo sort (Kahn); cycle iff not all vertices emitted | O(V+E) |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) ⭐ | Med | valid order of courses | Kahn's order is the answer | O(V+E) |
| 310 | [Minimum Height Trees](https://leetcode.com/problems/minimum-height-trees/) | Med | roots giving shortest tree | peel leaves layer by layer; last ≤2 remain | O(V+E) |
| 399 | [Evaluate Division](https://leetcode.com/problems/evaluate-division/) ⭐ | Med | `a/b` ratios, query `x/y` | weighted Union-Find or DFS product of edge ratios | O(Q·(V+E)) |
| 787 | (covered above) | — | — | — | — |
| 815 | [Bus Routes](https://leetcode.com/problems/bus-routes/) | Hard | fewest bus changes | BFS over **routes** (0-1-ish), not stops | O(sum route lengths) |
| 127 | [Word Ladder](https://leetcode.com/problems/word-ladder/) ⭐ | Hard | transform word one letter at a time | **unweighted BFS**; precompute `*`-pattern buckets | O(N·L²) |
| 505 | [The Maze II](https://leetcode.com/problems/the-maze-ii/) | Med | ball rolls until a wall | Dijkstra where an edge = a full roll's length | O((V+E) log V) |
| 1334 | City With Smallest Number of Neighbors at Threshold | Med | all-pairs, small V | **Floyd–Warshall**, then count reachable within threshold | O(V³) |
| 1319 | [Number of Operations to Make Network Connected](https://leetcode.com/problems/number-of-operations-to-make-network-connected/) | Med | connect components with spare cables | components − 1, if `edges ≥ n−1` | O(E·α) |
| 947 | Most Stones Removed with Same Row/Column | Med | remove stones sharing row/col | Union-Find rows & columns; answer = `n − #components` | O(N·α) |
| 332 | [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | Hard | use every ticket once | **Eulerian path**, Hierholzer with min-heaps | O(E log E) |
| 1192 | (covered above) | — | — | — | — |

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
