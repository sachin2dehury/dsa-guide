# 14 · Graphs — Shortest Paths, MST & Beyond

> Chapter 13 taught you to *walk* a graph (breadth-first search (BFS), depth-first
> search (DFS), topological sort, connected components). This chapter teaches you
> to **optimise over** a graph: find the cheapest route, the lightest tree that
> connects everything, the edges whose removal disconnects the network. The single
> most valuable thing here is the **shortest-path decision table** — get the
> algorithm choice right and the code almost writes itself; get it wrong and
> you'll pour a correct implementation of the *wrong* algorithm into the interview
> and fail.

> 🧠 **Reframe:** Every shortest-path algorithm performs the exact same atomic step — **edge relaxation** (`dist[to] = min(dist[to], dist[from] + weight)`). The algorithms only differ in **what order** they relax edges so they can stop as early as the edge weights allow.

**Where this fits:** Continues directly from [ch.13 · Graphs — Fundamentals](13-graphs-fundamentals.md), combining graph traversal with priority queues ([ch.12](12-heaps-and-priority-queues.md)) for Dijkstra and Prim, greedy cut/cycle invariants ([ch.16](16-greedy.md)) for minimum spanning trees, and DAG topological sweeps that bridge directly into [ch.17 · Dynamic Programming](17-dynamic-programming.md).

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
[Problem set](#-problem-set--advanced-graphs) ·
[Problem index](#-problem-index)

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

One word appears in every row, so fix it now. To **relax** an edge
`(from, to, weight)` is to ask *"is `dist[from] + weight` cheaper than the best
route to `to` I know of?"* and, if so, lower `dist[to]` to that. **Relaxation**
is the *only* thing these algorithms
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
| **Minimise the *maximum* edge on the path** (minimax / bottleneck) | **Dijkstra with `max` relaxation** or **union-find + sort** | O((V+E) log V) | Replace `dist[from] + weight` with `max(dist[from], weight)`; `max` is monotonic so the greedy invariant still holds. |
| **Maximise a *product* of edge factors in [0,1]** (probabilities) | **Dijkstra (max-heap)** | O((V+E) log V) | Factors ≤ 1 make the product non-increasing along a path — same monotonicity Dijkstra needs. |
| **Cheapest path with ≤ k stops (`k+1` edges)** | **Bellman–Ford by layers** or **state-augmented Dijkstra `(node, stops)`** | O((k+1)·(V+E)) layered BF · O((k+1)·E log((k+1)V)) augmented Dijkstra | Plain Dijkstra is *wrong* here — see [state augmentation](#variant-cheapest-flights-within-k-stops-the-state-augmentation-lesson). |

💡 **The one-sentence heuristic:** *non-negative weights → Dijkstra; negative
weights → Bellman–Ford; all-pairs and small → Floyd–Warshall; a DAG → topo-order
DP; unweighted → plain BFS.* Everything else is a twist on one of these.

```mermaid
flowchart TD
    A["Shortest path?"] --> S{"Single source or all pairs?"}
    S -->|Single| C{"Weight domain?"}
    C -->|"unweighted (1)"| BFS["BFS - O(V+E)"]
    C -->|"only 0/1"| ZO["0-1 BFS deque - O(V+E)"]
    C -->|"non-negative"| DJ["Dijkstra - O((V+E) log V)"]
    C -->|"negative allowed"| F{"Is it a DAG?"}
    F -->|Yes| TG["Topological-order DP - O(V+E)"]
    F -->|No| BF["Bellman-Ford - O(V*E)"]
    S -->|All pairs| D{"Dense & small V (<= 500)?"}
    D -->|Yes| FW["Floyd-Warshall - O(V^3)<br/>(handles negative edges too)"]
    D -->|No| N{"Any negative edges?"}
    N -->|No| DV["BFS / 0-1 BFS / Dijkstra × V"]
    N -->|Yes| J["Johnson's or Bellman-Ford × V"]
```

Throughout this chapter graphs are represented as an **adjacency list**, built
once like this. Note the naming that holds for the rest of the chapter: an edge
runs `from` one vertex `to` another and carries a `weight`; when we walk a
vertex's adjacency list, the vertex being expanded is `node` and each entry it
leads to is a `neighbour`.

```kotlin
// adjacency[from] = list of edges leaving `from`; each edge = intArrayOf(to, weight).
fun buildWeightedAdjacency(
    vertexCount: Int,
    edges: Array<IntArray>,          // each entry is [from, to, weight]
    directed: Boolean
): Array<MutableList<IntArray>> {
    val adjacency = Array(vertexCount) { mutableListOf<IntArray>() }
    for (edge in edges) {
        val from = edge[0]; val to = edge[1]; val weight = edge[2]
        adjacency[from].add(intArrayOf(to, weight))            // the edge from -> to
        if (!directed) {
            adjacency[to].add(intArrayOf(from, weight))        // undirected: add both directions
        }
    }
    return adjacency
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
| **Shortest path** | one route (or best route to every vertex) from a source | `dist[node]`, plus budget dimensions such as stops | relaxation invariant; Dijkstra's popped minimum is final only with non-negative weights | MST: its globally cheap edges need not form the cheapest source-to-target route |
| **MST** | `V-1` edges connecting every vertex with minimum **sum** | DSU components (Kruskal) or `inTree/minEdge` (Prim) | cut/cycle property | Dijkstra: a shortest-path tree minimises source distances, not total tree weight |
| **SCC** | maximal directed groups with two-way reachability | finish order/transpose, or `discovery/lowLink/onStack` | condensation graph is a DAG; SCC root boundary is exact | Union-Find: direction and reachability paths cannot be represented by undirected unions |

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
    S -->|Yes| SCC["SCC<br/>finish order or discovery/lowLink/stack"]
    S -->|No| X["Bridge / topo / flow / another graph model"]
```

**Tiny separation example.** With edges `S-A=2`, `S-B=2`, `A-B=1`, the shortest
`S→B` path costs `2`, while an MST uses `A-B=1` plus either source edge for total
`3`. A shortest-path tree may use both source edges (total `4`); an MST may route
`S→B` through `A` (cost `3`). Each is correct for its own objective.

---

## Dijkstra's algorithm

**In one line** — **Dijkstra's algorithm** (Edsger W. Dijkstra, 1959): from a
single source, repeatedly *settle* the nearest un-settled vertex and relax its
outgoing edges; because weights are non-negative, a settled distance is final
forever.

> 🌍 **Real-world analogy.** Water flooding out of a spring through a network of
pipes. The wavefront reaches the *closest* junction first, and once the water has
arrived somewhere it never "un-arrives" — there is no way for a later, longer
route to beat the one that already got there. Dijkstra is that flood, simulated
one nearest-junction-at-a-time.

**🧠 Why it works** ⭐ — The engine is one **greedy invariant**:

> **When a vertex `node` is popped from the priority queue with the smallest
> tentative distance, that tentative distance is already its true shortest
> distance and will never change.**

*Proof sketch (by contradiction).* Suppose `node` is popped with tentative value
`d[node]`, but the true shortest distance `δ(node) < d[node]`.

1. The real shortest path from the source `source` to `node` starts inside the set
   of already-settled vertices (at least `source` is settled) and at some point
   leaves it. Let `(inside, outside)` be the first edge on that path crossing from
   settled to unsettled, so `inside` is settled and `outside` is not.
2. When `inside` was settled we relaxed `(inside, outside)`, so
   `d[outside] ≤ δ(inside) + weight(inside, outside) = δ(outside)` — that prefix is
   itself a shortest path.
3. Because all edge weights are **≥ 0**, the rest of the path from `outside` to
   `node` has non-negative length, so `δ(outside) ≤ δ(node) < d[node]`.
4. Therefore `d[outside] ≤ δ(outside) < d[node]` — but then `outside`, not `node`,
   would have the smallest tentative value and would have been popped first.
   Contradiction. ∎

The load-bearing step is **"all edge weights ≥ 0"**. That is the single assumption
that lets the greedy commit.

**⚠️ Exactly why negative edges break it — a concrete 3-node counterexample.**
Vertices `A` (source), `B`, `C`:

```mermaid
flowchart LR
    A("A") -->|2| B("B")
    A("A") -->|3| C("C")
    C("C") -->|"-2"| B("B")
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
    S["Pop (distance, vertex) = min of heap"] --> G{"distance > dist(vertex)?"}
    G -->|"Yes - stale entry"| S
    G -->|No| R["For each edge (vertex -> to, weight):<br/>relax if dist(vertex)+weight < dist(to)"]
    R --> P["dist(to) = dist(vertex)+weight<br/>push (dist(to), to)"]
    P --> S
```

**🤔 In plain English**

| Piece | What it means |
|-------|---------------|
| `dist[vertex]` | Best distance to `vertex` found *so far* (tentative until popped). |
| priority queue | Always hands back the smallest tentative distance next. |
| **relaxation** | "Is going through `vertex` a cheaper way to reach `to`?" If yes, update. |
| `distance > dist[vertex]` guard | This heap entry is **stale** — a better one was pushed after it. Skip it. |
| "settle / finalise" | The moment we pop `vertex`, `dist[vertex]` is provably final. |

**Kotlin template — `PriorityQueue` + lazy deletion:**

```kotlin
import java.util.PriorityQueue

// Shortest distances from source to every vertex. Unreachable stays Int.MAX_VALUE.
fun dijkstra(
    vertexCount: Int,
    adjacency: Array<MutableList<IntArray>>,
    source: Int
): IntArray {
    val dist = IntArray(vertexCount) { Int.MAX_VALUE }
    dist[source] = 0
    // `heap` is the priority queue (a min-heap). Entry = [tentativeDistance, vertex],
    // ordered by distance ascending, so poll() always returns the nearest candidate.
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })
    heap.add(intArrayOf(0, source))

    while (heap.isNotEmpty()) {
        val (distance, vertex) = heap.poll()
        if (distance > dist[vertex]) continue // ← lazy deletion: stale entry, skip
        for (edge in adjacency[vertex]) {
            val to = edge[0]; val weight = edge[1]
            val newDistance = distance + weight   // distance is finite, weight >= 0
            if (newDistance < dist[to]) {
                dist[to] = newDistance
                heap.add(intArrayOf(newDistance, to))   // push the improved entry
            }
        }
    }
    return dist
}
```

> 💡 **Two Kotlin idioms used above, once for the whole chapter.**
> `compareBy { it[0] }` builds a comparator that orders entries by their first
> element, so the heap is a *min*-heap on distance (`compareByDescending` flips
> it). `val (distance, vertex) = heap.poll()` is **destructuring** — it unpacks the
> returned `IntArray` into two named locals instead of writing `entry[0]` and
> `entry[1]`.

**Dry run** on a 5-vertex graph, `src = 0`, with edges
`0→1=4, 0→2=1, 2→1=2, 2→3=5, 1→3=1, 3→4=3`:

```mermaid
flowchart LR
    N0("0") -->|4| N1("1")
    N0 -->|1| N2("2")
    N2 -->|2| N1
    N2 -->|5| N3("3")
    N1 -->|1| N3
    N3 -->|3| N4("4")
```

`heap` entries are `[distance, vertex]`; `dist` is shown for vertices `0..4` with
`∞` for `Int.MAX_VALUE`:

| pop `(distance, vertex)` | stale? | relaxations performed | `dist` after | `heap` after |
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
and the `distance > dist[vertex]` guard, not a visited set, is what discards them.

**Why lazy deletion instead of decrease-key?**

- The textbook Dijkstra calls `decrease-key` to lower a vertex's priority in
  place. `java.util.PriorityQueue` (a binary heap) has **no O(log n)
  decrease-key** — just locating the element is O(n).
- So on the JVM we never mutate the old entry. We **push a new, smaller entry**
  and let the old one rot; when it finally surfaces,
  `if (distance > dist[vertex]) continue` discards it in O(1).
- The heap can therefore hold up to `E` entries instead of `V` — but
  `log E = O(log V)` for simple graphs (`E ≤ V²`), so the bound is unchanged and
  the code is simpler and more cache-friendly.

This is the **idiomatic Dijkstra on the JVM** — write it this way in the interview.

```text
// Java note: identical idea. Use PriorityQueue<int[]> with
//   new PriorityQueue<>((left, right) -> Integer.compare(left[0], right[0]))
// Python note: heapq has no decrease-key either — the lazy (distance, node) push
//   with a visited-check is THE standard pattern there too.
```

**⏱️ Complexity**

- **Time O((V + E) log V).** Each vertex is settled once; each edge triggers at
  most one push. The heap holds ≤ E entries, each push/pop is O(log E) = O(log V),
  giving O(E log V); plus O(V log V) for the pops → **O((V+E) log V)**. The
  `log E = O(log V)` step assumes a simple graph (`E ≤ V²`); with unbounded
  parallel edges (a multigraph), state the bound as **O((V+E) log E)**.
- **Space O(V + E)** for the graph and `dist`, plus O(E) worst case for the heap.
- ⚠️ **Overflow:** `dist[vertex] + weight` can overflow `Int` if weights are large.
  Use `Long` distances when weights or path lengths can exceed ~2·10⁹.

**🎯 How to recognise it** — "shortest / cheapest / fastest path", **non-negative**
weights (times, costs, distances), a single source. Trigger words: *minimum time
for all nodes to receive a signal*, *cheapest cost*, *shortest travel time*.

**🐛 Bugs & edge cases**

- Forgetting the `if (distance > dist[vertex]) continue` guard → still correct but
  slower (reprocesses stale entries); on huge graphs it matters.
- Using a **visited set that blocks re-relaxation** *and* having negative edges →
  silently wrong. (With non-negative edges a visited set is fine, but the lazy
  guard is cleaner.)
- Initialising `dist[source]` but forgetting to push it.
- Integer overflow on `dist[vertex] + weight`.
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

fun dijkstraPath(
    vertexCount: Int,
    adjacency: Array<MutableList<IntArray>>,
    source: Int,
    target: Int
): List<Int> {
    val dist = IntArray(vertexCount) { Int.MAX_VALUE }
    val parent = IntArray(vertexCount) { -1 }
    dist[source] = 0
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })
    heap.add(intArrayOf(0, source))
    while (heap.isNotEmpty()) {
        val (distance, vertex) = heap.poll()
        if (distance > dist[vertex]) continue
        if (vertex == target) break               // optional early exit
        for (edge in adjacency[vertex]) {
            val to = edge[0]; val weight = edge[1]
            if (distance + weight < dist[to]) {
                dist[to] = distance + weight
                parent[to] = vertex               // remember the predecessor
                heap.add(intArrayOf(dist[to], to))
            }
        }
    }
    if (dist[target] == Int.MAX_VALUE) return emptyList()
    val path = ArrayDeque<Int>()
    var current = target
    while (current != -1) { path.addFirst(current); current = parent[current] }  // walk back
    return path
}
```

### Variant: Network Delay Time

> Signals start at node `start` and take `weight` time along each directed edge.
> Return the time for **all** nodes to receive the signal, or `-1` if some node
> never does.

Pure Dijkstra: the answer is `max` over all finalised distances; `-1` if any is
still `Int.MAX_VALUE`.

```kotlin
import java.util.PriorityQueue

fun dijkstra(
    vertexCount: Int,
    adjacency: Array<MutableList<IntArray>>,
    source: Int
): IntArray {
    val dist = IntArray(vertexCount) { Int.MAX_VALUE }
    dist[source] = 0
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })
    heap.add(intArrayOf(0, source))
    while (heap.isNotEmpty()) {
        val (distance, vertex) = heap.poll()
        if (distance > dist[vertex]) continue
        for (edge in adjacency[vertex]) {
            val to = edge[0]; val weight = edge[1]
            if (distance + weight < dist[to]) {
                dist[to] = distance + weight
                heap.add(intArrayOf(dist[to], to))
            }
        }
    }
    return dist
}

fun networkDelayTime(times: Array<IntArray>, nodeCount: Int, start: Int): Int {
    val adjacency = Array(nodeCount + 1) { mutableListOf<IntArray>() }   // nodes are 1..nodeCount
    for (edge in times) adjacency[edge[0]].add(intArrayOf(edge[1], edge[2]))
    val dist = dijkstra(nodeCount + 1, adjacency, start)
    val answer = (1..nodeCount).maxOf { dist[it] }
    return if (answer == Int.MAX_VALUE) -1 else answer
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

fun maxProbability(
    nodeCount: Int,
    edges: Array<IntArray>,
    successProbability: DoubleArray,
    start: Int,
    end: Int
): Double {
    val adjacency = Array(nodeCount) { mutableListOf<Pair<Int, Double>>() }
    for (index in edges.indices) {
        val (nodeA, nodeB) = edges[index]
        adjacency[nodeA].add(nodeB to successProbability[index])
        adjacency[nodeB].add(nodeA to successProbability[index])   // undirected
    }
    val best = DoubleArray(nodeCount)              // best[node] = max product to node
    best[start] = 1.0
    // MAX-heap: the largest surviving probability is expanded first.
    val heap = PriorityQueue<Pair<Double, Int>>(compareByDescending { it.first })
    heap.add(1.0 to start)
    while (heap.isNotEmpty()) {
        val (probability, node) = heap.poll()
        if (probability < best[node]) continue     // stale
        if (node == end) return probability
        for ((neighbour, edgeProbability) in adjacency[node]) {
            val candidate = probability * edgeProbability
            if (candidate > best[neighbour]) {
                best[neighbour] = candidate
                heap.add(candidate to neighbour)
            }
        }
    }
    return 0.0
}
```

### Variant: Cheapest Flights Within K Stops, the state-augmentation lesson

> Cheapest price from `source` to `destination` using **at most `maxStops`
> stops** (so `maxStops + 1` edges at most).

**⚠️ Plain Dijkstra is wrong here.** Dijkstra finalises a city by *cheapest cost*
and never reconsiders it. But the cheapest way to reach an intermediate city might
use *too many stops*, causing Dijkstra to discard a **pricier-but-fewer-stops**
route that is the only one able to reach `destination` within budget. The stop
budget makes "cheapest so far" an **insufficient state**.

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

**(a) Bellman–Ford by layers** — relax *all* edges exactly `maxStops + 1` times;
after `round` sweeps, `dist[to]` is the cheapest cost reaching `to` using at most
`round` edges. Snapshot the array each round so a single round can't chain
multiple edges.

```kotlin
fun findCheapestPrice(
    cityCount: Int,
    flights: Array<IntArray>,
    source: Int,
    destination: Int,
    maxStops: Int
): Int {
    var dist = IntArray(cityCount) { Int.MAX_VALUE }
    dist[source] = 0
    repeat(maxStops + 1) {                           // at most maxStops stops = that many + 1 edges
        val nextRound = dist.copyOf()                // ← snapshot: use last round's values
        for (flight in flights) {
            val (from, to, price) = flight
            if (dist[from] != Int.MAX_VALUE && dist[from] + price < nextRound[to]) {
                nextRound[to] = dist[from] + price
            }
        }
        dist = nextRound
    }
    return if (dist[destination] == Int.MAX_VALUE) -1 else dist[destination]
}
```

**(b) State-augmented Dijkstra** on `(cost, node, stopsUsed)` (or `stopsLeft`) — pop by
cost, keep expanding while within the stop budget, and skip a state if that city was
already reached using fewer or equal stops (`seenStops[city] <= stopsUsed`), otherwise
the search can re-expand dominated paths exponentially. This is the general template for
*"shortest path with a resource budget"*.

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

```text
dist[to] = min(dist[to], max(dist[from], weight(from, to)))
```

`max` is monotonic (extending a path can only keep or raise the bottleneck), so
the popped-is-final invariant survives and Dijkstra applies unchanged.

```kotlin
import java.util.PriorityQueue

fun minimumEffortPath(heights: Array<IntArray>): Int {
    val rowCount = heights.size; val colCount = heights[0].size
    val effort = Array(rowCount) { IntArray(colCount) { Int.MAX_VALUE } }
    effort[0][0] = 0
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })   // [effort, row, col]
    heap.add(intArrayOf(0, 0, 0))
    val directions = arrayOf(
        intArrayOf(0, 1), intArrayOf(0, -1), intArrayOf(1, 0), intArrayOf(-1, 0)
    )
    while (heap.isNotEmpty()) {
        val (currentEffort, row, col) = heap.poll()
        if (currentEffort > effort[row][col]) continue
        if (row == rowCount - 1 && col == colCount - 1) return currentEffort
        for (direction in directions) {
            val nextRow = row + direction[0]; val nextCol = col + direction[1]
            if (nextRow in 0 until rowCount && nextCol in 0 until colCount) {
                // newEffort = bottleneck of this route so far — max, NOT a sum.
                val step = Math.abs(heights[nextRow][nextCol] - heights[row][col])
                val newEffort = maxOf(currentEffort, step)
                if (newEffort < effort[nextRow][nextCol]) {
                    effort[nextRow][nextCol] = newEffort
                    heap.add(intArrayOf(newEffort, nextRow, nextCol))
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

> 🏭 **Where this is actually used.** Road-network route planners search shortest paths of
this family, though at map scale they add preprocessing layers such as contraction
hierarchies rather than running plain Dijkstra. Link-state routing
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

> 🌍 **Real-world analogy.** A metro map where staying on the same line is *free*
(cost 0) and every line change costs one ticket (cost 1). To find the fewest
changes, you fully explore everything reachable for free *before* spending a
ticket — a deque naturally keeps the "free now" stops ahead of the "costs one"
stops.

**🧠 Why it works** ⭐ — Store `(queuedDistance, vertex)`, not just the vertex.
Ignoring stale entries, the deque's live entries are in non-decreasing distance
order. When a live `(distance, node)` is popped, a 0-edge proposes distance
`distance`, so its target goes to the front; a 1-edge proposes `distance + 1`, so
its target goes to the back.

This is Dijkstra's finalisation argument specialised to weights 0/1: the first
**non-stale** pop of `node` has the smallest possible distance. A vertex may have
old entries left in the deque after being improved; comparing the queued distance
with `dist[node]` discards them without rescanning edges.

```mermaid
flowchart LR
    subgraph Deque
    F["live front: distance"] --- M["... same distance ..."] --- B["live back: distance + 1"]
    end
    Z["0-weight edge -> push FRONT (distance unchanged)"] -.-> F
    O["1-weight edge -> push BACK (distance + 1)"] -.-> B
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
fun zeroOneBfs(
    vertexCount: Int,
    adjacency: Array<MutableList<IntArray>>,
    source: Int
): IntArray {
    val dist = IntArray(vertexCount) { Int.MAX_VALUE }
    dist[source] = 0
    // Kotlin's ArrayDeque is a double-ended queue: O(1) push/pop at either end.
    val deque = ArrayDeque<IntArray>()              // entry = [queuedDistance, vertex]
    deque.addFirst(intArrayOf(0, source))
    while (deque.isNotEmpty()) {
        val (queuedDistance, node) = deque.removeFirst()
        if (queuedDistance != dist[node]) continue  // stale entry from an older, worse route
        for (edge in adjacency[node]) {
            val neighbour = edge[0]; val weight = edge[1]   // weight is 0 or 1
            require(weight == 0 || weight == 1) { "0-1 BFS requires edge weights 0 or 1" }
            val nextDistance = queuedDistance + weight
            if (nextDistance < dist[neighbour]) {
                dist[neighbour] = nextDistance
                val entry = intArrayOf(nextDistance, neighbour)
                // ← the whole trick: 0-edges jump the queue, 1-edges join the back
                if (weight == 0) deque.addFirst(entry) else deque.addLast(entry)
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
(LeetCode 2290 · *Minimum Obstacle Removal to Reach Corner* and 1368 · *Minimum Cost to
Make at Least One Valid Path in a Grid* are the canonical 0-1 BFS problems).

**🐛 Bugs & edge cases** — pushing to the wrong end (0→back, 1→front) silently
returns non-shortest paths; forgetting the improvement check
`nextDistance < dist[neighbour]` lets a vertex thrash.

> 🏭 **Where this is actually used.** Grid pathfinding in games and robot motion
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

> 🌍 **Real-world analogy.** Currency arbitrage. Each "edge" is an exchange rate;
negative-weight cycles are money-printing loops. Bellman–Ford is the auditor who
re-checks *every* conversion repeatedly until nothing improves — and if something
*still* improves after the books should have settled, they've found the illegal
money loop.

**🧠 Why it works** ⭐ — **Invariant for the in-place code below:** *after `round`
sweeps, every path with at most `round` edges has had a chance to set its
endpoint's distance.* In-place updates may discover a path with **more** than
`round` edges early when its edges happen to appear in helpful order, so do not
claim exact edge-layer semantics unless each round reads from a snapshot.

- **Base case:** Before any round, only `dist[source] = 0` — a path of zero edges.
- **Inductive step:** Take any path of at most `round` edges. Its prefix to the
  predecessor `from` has at most `round − 1` edges and was therefore available by
  the previous round; this round scans edge `from → to`, so the full path can relax
  `to`.
- **Safety of early in-place improvements:** Extra in-place improvements are also the costs of real walks, so when no
  reachable negative cycle exists they cannot undercut the true shortest path — and
  a reachable negative cycle is caught by the extra detection pass.
- **Why `V−1` rounds suffice:** A shortest path in a graph with **no negative cycle** is *simple* (no repeated
  vertex), hence has at most **V−1 edges**. So after **V−1 rounds** every shortest
  distance is final.

> 💡 **Negative-cycle detection falls out for free:** run **one more** (the V-th) round.
> If any edge still relaxes, some shortest "path" is still shrinking after V−1
> edges — only possible if a **negative cycle** is reachable from the source.

```mermaid
flowchart TD
    A["Rounds 1 .. V-1"] --> B["For EVERY edge (from, to, weight):<br/>if dist(from)+weight < dist(to): relax"]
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
// edges: array of [from, to, weight]. Returns dist[], or null if a negative
// cycle is reachable.
fun bellmanFord(vertexCount: Int, edges: Array<IntArray>, source: Int): LongArray? {
    // `infinity` is the "not reached yet / unreachable" sentinel — a stand-in for ∞.
    // It is NOT Long.MAX_VALUE: dividing by 4 leaves headroom so that a guarded
    // dist[from] + weight can never silently wrap around to a negative number.
    val infinity = Long.MAX_VALUE / 4
    val dist = LongArray(vertexCount) { infinity }
    dist[source] = 0L
    for (round in 1 until vertexCount) {               // V-1 rounds
        var changed = false
        for (edge in edges) {
            val (from, to, weight) = edge
            if (dist[from] == infinity) continue
            val candidate = dist[from] + weight.toLong()   // safe under the finite-path bound
            if (candidate < dist[to]) {
                dist[to] = candidate
                changed = true
            }
        }
        if (!changed) break                            // early exit: converged
    }
    for (edge in edges) {                              // V-th round: detection
        val (from, to, weight) = edge
        if (dist[from] != infinity && dist[from] + weight.toLong() < dist[to]) {
            return null                                // negative cycle
        }
    }
    return dist
}
```

Precondition: every finite simple-path distance fits strictly inside
`(-infinity, infinity)`. Using `Long.MAX_VALUE / 4` leaves room for guarded
additions while keeping the sentinel distinct from real distances.

**Dry run** on 5 vertices, `source = 0`, with a negative edge. The edge list is
deliberately given in a *bad* order so each round advances exactly one layer:
`3→4 = 2`, `2→3 = −1`, `1→2 = 3`, `0→1 = 6`, `0→2 = 7`.

```mermaid
flowchart LR
    V0("0") -->|6| V1("1")
    V0 -->|7| V2("2")
    V1 -->|3| V2
    V2 -->|"-1"| V3("3")
    V3 -->|2| V4("4")
```

| round | edges that relaxed | `dist` `[0,1,2,3,4]` after | `changed` |
|---|---|---|---|
| init | — | `[0, ∞, ∞, ∞, ∞]` | — |
| 1 | `0→1` (6), `0→2` (7); the other three start from `∞` and are skipped | `[0, 6, 7, ∞, ∞]` | `true` |
| 2 | `2→3` (7 + (−1) = 6) | `[0, 6, 7, 6, ∞]` | `true` |
| 3 | `3→4` (6 + 2 = 8) | `[0, 6, 7, 6, 8]` | `true` |
| 4 | none — the `if (!changed) break` fires | `[0, 6, 7, 6, 8]` | `false` |

Detection pass: no edge relaxes, so there is no reachable negative cycle and the
function returns `[0, 6, 7, 6, 8]`. ✓ Note `0→1→2` costs `9` and loses to the
direct `0→2 = 7`, and that the single negative edge `2→3` is handled without any
special case.

> 💡 If you now add the edge `4→2 = −9`, the cycle `2→3→4→2` has weight
> `−1 + 2 − 9 = −8`. Distances would keep shrinking, the V-th round would still
> find a relaxable edge, and the function would correctly return `null`.

- **⏱️ Complexity** — **Time O(V·E)** (V−1 sweeps of E edges), **space O(V)**. Slower
  than Dijkstra, but it's the price of handling negatives.
- **🎯 How to recognise it** — **negative** weights present; *detect a negative
  cycle*; *arbitrage*; "at most k edges" (the layered variant — see
  [Cheapest Flights](#variant-cheapest-flights-within-k-stops-the-state-augmentation-lesson)).
- **🐛 Bugs & edge cases** — use `Long`, keep `infinity` well below
  `Long.MAX_VALUE`, and never add from an infinite state. To recover *which* vertices are poisoned by a
  negative cycle, run extra rounds and mark everything reachable from a relaxed
  vertex as `-∞`.
- **🎤 How interviewers probe it** — *"How do you know V−1 rounds suffice?"* (simple
  path ≤ V−1 edges); *"How do you detect a negative cycle?"* (V-th round);
  *"Optimise the average case?"* → **SPFA** (Shortest Path Faster Algorithm): a
  queue-based Bellman–Ford that only re-relaxes vertices whose distance just changed.
  Often fast in practice but **still O(V·E) worst case** — mention it, don't rely on
  it.

> 🏭 **Where this is actually used.** Distance-vector routing protocols such as
**RIP** are Bellman–Ford run in a distributed way, one router at a time. The
negative-cycle test is also the standard formulation of **currency arbitrage** — a loop
of exchange rates whose product exceeds 1.

> 📖 **Go deeper:** [CP-Algorithms · Bellman–Ford](https://cp-algorithms.com/graph/bellman_ford.html) ·
> [VisuAlgo · Single-source shortest paths](https://visualgo.net/en/sssp) ·
> [USACO Guide · Shortest paths](https://usaco.guide/gold/shortest-paths)

---

## Floyd–Warshall

**In one line** — **Floyd–Warshall** (Robert Floyd and Stephen Warshall): all-pairs
shortest paths by dynamic programming over *"which intermediate vertices am I
allowed to route through?"* — three nested loops, the **intermediate loop
outermost**.

> 🌍 **Real-world analogy.** A flight-connections table. You start with only direct
> flights, then ask: *"if I'm allowed a layover in city 0, does any route get
> shorter?"* Update the table. *"Now also allow layovers in city 1…"* After you've
> allowed every city as a possible layover, the table holds every optimal route.

**🧠 Why it works** ⭐ — Let `D_k[i][j]` be the shortest `i→j` distance when only
vertices `{0, 1, …, k−1}` may be used as **intermediates**. Thus `D_0` contains
only direct edges (and zeroes on the diagonal).

- **Recurrence at stage `k`:** `D_{k+1}[i][j] = min(D_k[i][j], D_k[i][k] + D_k[k][j])`.
- **Why this splits cleanly:** The best route either does not use new intermediate `k`, or uses it and splits into `i→k` plus `k→j`; both halves use only earlier intermediates `{0..k−1}`.

**⚠️ Why the `via` loop MUST be outermost.**

1. Stage `D_{k+1}` depends on the *completed* stage `D_k`. Making the intermediate
   the outer loop finishes every route that uses only earlier intermediates before
   it introduces the new one at all.
2. We can still collapse the stages into a **single 2D array updated in place**,
   because `D_k[i][k]` and `D_k[k][j]` are never improved by allowing `k` as an
   intermediate — routing `i→k` through `k` itself is pointless, and
   `D_k[k][k] = 0` when there is no negative cycle. Those two cells therefore hold
   the same value this round as last round.
3. Put the intermediate loop inside, and stages mix before `D_k` is complete: the
   recurrence no longer describes what the array actually contains, and answers
   come out wrong.

```mermaid
flowchart TD
    K["for via in 0..V-1  (INTERMEDIATE, outermost)"] --> I["for from in 0..V-1  (source)"]
    I --> J["for to in 0..V-1  (target)"]
    J --> U["dist(from,to) = min(dist(from,to), dist(from,via) + dist(via,to))"]
```

**🤔 In plain English**

| Symbol | Meaning |
|--------|---------|
| `via` (outer loop) | "allowed to use the vertices seen so far as stopovers" |
| `dist[from][via] + dist[via][to]` | best route from `from` to `to` that *goes through* `via` |
| after every `via` | every stopover allowed → every pair optimal |

**Kotlin template:**

```kotlin
fun floydWarshall(vertexCount: Int, weights: Array<LongArray>): Array<LongArray> {
    // the "no route" sentinel, with headroom so a guarded addition cannot wrap
    val infinity = Long.MAX_VALUE / 4
    // weights[from][to] = infinity if no edge, 0 on the diagonal
    val dist = Array(vertexCount) { row -> weights[row].copyOf() }
    for (via in 0 until vertexCount)              // ← intermediate: OUTERMOST
        for (from in 0 until vertexCount)
            for (to in 0 until vertexCount) {
                if (dist[from][via] == infinity || dist[via][to] == infinity) continue
                // safe when finite paths stay inside (-infinity, infinity)
                val candidate = dist[from][via] + dist[via][to]
                if (candidate < dist[from][to]) dist[from][to] = candidate
            }
    // Negative cycle iff any dist[node][node] < 0 after the loops.
    return dist
}
```

The caller should use the same `infinity = Long.MAX_VALUE / 4` sentinel when
building `weights`. The finite guards are required: “no path + no path” is not a
candidate route.

- **⏱️ Complexity** — **Time O(V³)**, **space O(V²)**. Perfectly fine for **small,
  dense** graphs (V up to a few hundred). For sparse graphs, V Dijkstras beat it.
- **Transitive closure** — swap `min/+` for `OR/AND`:
  `reach[from][to] = reach[from][to] || (reach[from][via] && reach[via][to])`. Same
  triple loop answers *"is `to` reachable from `from`?"* for all pairs
  (the Floyd–Warshall/Warshall reachability variant).
- **🎯 How to recognise it** — *all-pairs* shortest paths; **small V**; "find the
  city with the fewest reachable neighbours within a distance threshold" (LeetCode
  1334); dense graph; you need the whole distance matrix.
- **🐛 Bugs & edge cases** — the intermediate (`via`) loop not outermost (wrong
  answers); overflow from adding two sentinels; forgetting the diagonal is 0;
  negative cycle shows up as a negative diagonal.

> 🏭 **Where this is actually used.** Anywhere a small, dense distance matrix is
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

> 🌍 **Real-world analogy.** A project schedule of tasks with dependencies. Because
a task can't start before its prerequisites, if you tackle tasks in dependency
order, by the time you reach a task you already know the earliest/latest it can
happen. No cycles means no chicken-and-egg, so no iteration is needed.

**🧠 Why it works** ⭐ — In topological order, **every predecessor of a vertex is
processed before that vertex**. So when we relax a vertex's incoming edges
(equivalently, relax outgoing edges as we visit each `from`), `dist[from]` is
already final. One pass suffices — no need for Dijkstra's heap or Bellman–Ford's
V−1 rounds. Negative weights are fine because acyclicity guarantees finiteness (no
negative cycle can exist).

```mermaid
flowchart LR
    A["Topological sort<br/>(Kahn or DFS)"] --> B["Visit vertices in that order"]
    B --> C["For each from, relax every edge from->to:<br/>dist(to) = min(dist(to), dist(from)+weight)"]
    C --> D["Each dist(to) final once all its predecessors are done"]
```

**Kotlin template (shortest path):**

```kotlin
fun dagShortestPath(
    vertexCount: Int,
    adjacency: Array<MutableList<IntArray>>,
    source: Int
): LongArray {
    val indegree = IntArray(vertexCount)
    for (node in 0 until vertexCount) for (edge in adjacency[node]) indegree[edge[0]]++
    val order = ArrayList<Int>(vertexCount)
    val queue = ArrayDeque<Int>()
    for (node in 0 until vertexCount) if (indegree[node] == 0) queue.addLast(node)
    while (queue.isNotEmpty()) {                      // Kahn's topological sort
        val node = queue.removeFirst(); order.add(node)
        for (edge in adjacency[node]) if (--indegree[edge[0]] == 0) queue.addLast(edge[0])
    }
    require(order.size == vertexCount) { "Graph must be acyclic" }
    // "unreachable" sentinel, deliberately not Long.MAX_VALUE
    val infinity = Long.MAX_VALUE / 4
    val dist = LongArray(vertexCount) { infinity }
    dist[source] = 0L
    for (from in order) {                             // relax in topo order
        if (dist[from] == infinity) continue
        for (edge in adjacency[from]) {
            val to = edge[0]; val weight = edge[1]
            val candidate = dist[from] + weight.toLong()
            if (candidate < dist[to]) dist[to] = candidate
        }
    }
    return dist
}
```

As with Bellman–Ford, choose `infinity` so every finite path value fits strictly
inside `(-infinity, infinity)`; the finite-state guard prevents adding the
sentinel.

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

> 🏭 **Where this is actually used.** Project-management tools compute a schedule's
**critical path** exactly this way — the longest path through the task DAG is the
shortest possible project duration, and every task on it is one that cannot slip
without delaying delivery.

> 📖 **Go deeper:** [CP-Algorithms · Topological sort](https://cp-algorithms.com/graph/topological-sort.html) ·
> [13 · Topological sort](13-graphs-fundamentals.md#topological-sort) ·
> [17 · DP — the universal 5-step recipe](17-dynamic-programming.md#the-universal-5-step-recipe)

> 🔗 **From cheapest routes to cheapest networks:** Every algorithm so far optimised paths *from a starting vertex*. When the problem instead asks to wire **all** vertices together for the lowest **total** edge cost—regardless of how long any single pair's path becomes—the objective shifts from shortest path to **Minimum Spanning Tree (MST)**.

---

## MST — the cut and cycle properties

A **Minimum Spanning Tree** of a connected, undirected, weighted graph is a subset
of edges that connects all `V` vertices with **no cycle** and **minimum total
weight** (exactly `V−1` edges). Both classic algorithms — Kruskal and Prim — are
*greedy*, and both are correct for the **same** reason: two structural facts about
MSTs. Learn the properties; the algorithms are corollaries.

> 🌍 **Real-world analogy.** You must run a single water pipe to every house in a
village, and you are paying by the metre. You do not care how long any one
household's route to the reservoir ends up being — only that the **total** length
of trench you dig is as small as possible. The cut property is the surveyor's rule
"the cheapest trench leaving the already-plumbed part of the village is always
safe to dig"; the cycle property is "never dig a trench that closes a loop, because
the most expensive trench on that loop was wasted money."

### The cut property (why we can safely *add* an edge)

> **A *cut* is any split of the vertices into two non-empty groups `S` and
> `V∖S`. The minimum-weight edge crossing that cut belongs to some MST.**

**Proof sketch (exchange argument).** Let `cheapest` be a lightest edge crossing
the cut, and suppose an MST `tree` does not contain it. Adding `cheapest` to
`tree` creates exactly one cycle. That cycle must cross the cut an **even** number
of times (it leaves and returns), so it contains **another** crossing edge
`other ≠ cheapest`. Since `cheapest` is a lightest crossing edge,
`weight(cheapest) ≤ weight(other)`. Swap: `swapped = tree − other + cheapest` is
still a spanning tree and
`weight(swapped) = weight(tree) − weight(other) + weight(cheapest) ≤ weight(tree)`.
So `swapped` is also an MST, and it contains `cheapest`. ∎

### The cycle property (why we can safely *reject* an edge)

> **For any cycle, a strictly-heaviest edge on that cycle is in *no* MST.**

**Proof sketch.** If an MST contained that heaviest cycle edge `heaviest`,
deleting `heaviest` splits the tree into two components. The rest of the cycle
must reconnect them via some other edge `other` with
`weight(other) < weight(heaviest)`. Then `tree − heaviest + other` is a spanning
tree of smaller weight — contradicting minimality. ∎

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

> 🏭 **Where this is actually used.** Minimum spanning trees lay telecommunications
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
near-O(1) operations: `find(node)` ("which set is `node` in?") and
`union(nodeA, nodeB)` ("merge these two sets").

> 🌍 **Real-world analogy.** Company mergers. Every company has exactly one CEO;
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

**The `UnionFind` class used throughout this chapter:**

```kotlin
// Union-Find, also known as DSU (disjoint-set union).
class UnionFind(elementCount: Int) {
    // parent[node] == node means node is its set's root
    val parent = IntArray(elementCount) { it }
    val rank = IntArray(elementCount)   // an upper bound on a root's tree height

    /** Returns the root of node's set, flattening every node on the way. */
    fun find(node: Int): Int {
        var root = node
        while (parent[root] != root) root = parent[root]   // 1. walk up to the root
        var current = node
        while (parent[current] != current) {               // 2. path compression
            val next = parent[current]
            parent[current] = root
            current = next
        }
        return root
    }

    /** Merges the two sets; returns false if nodeA and nodeB were already together. */
    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA); val rootB = find(nodeB)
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

**Cycle detection with DSU** — while adding undirected edges, if
`union(nodeA, nodeB)` finds `nodeA` and `nodeB` *already* in the same set, this
edge **creates a cycle**. That single fact solves *Redundant Connection*, *Graph
Valid Tree*, and the cycle check inside Kruskal — which is the next section.

> ⚠️ Plain DSU only ever **merges**. It cannot split a set again, and it cannot
> represent one-way reachability, so it is the wrong tool for directed graphs and
> for "remove this edge, now what?" queries.

> 🏭 **Where this is actually used.** It is the engine inside Kruskal's MST for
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

> 🌍 **Real-world analogy.** Laying the cheapest possible fibre between towns. Rank
every candidate cable by cost, lay them cheapest-first, but **skip** any cable
whose two endpoints are already linked (directly or indirectly) — that would waste
money closing a loop.

**🧠 Why it works** ⭐ — Maintain this invariant:

> **The selected forest `F` can be extended to at least one MST.**

When edge `(from, to)` joins two different DSU components, consider the cut formed
by one of those components. No lighter edge can cross that cut—such an edge would
have been processed earlier and would already have joined the components.
Therefore it is a minimum-weight crossing edge (possibly tied), and the cut
property lets us choose an MST that contains `F` plus that edge.

When an edge is rejected, `from` and `to` are already connected by edges in `F`,
so adding it would create a cycle and `F` stays unchanged. With equal weights, do
**not** claim the rejected edge belongs to no MST: it may appear in a different
MST, but the invariant guarantees some MST extends the choices already made
without it.

```mermaid
flowchart TD
    A["Sort edges by weight ascending"] --> B["For each edge (from, to, weight):"]
    B --> C{"find(from) == find(to)?"}
    C -->|"Yes (same tree)"| D["Skip - would make a cycle"]
    C -->|"No"| E["union(from, to); add to MST"]
    D --> B
    E --> F{"V-1 edges chosen?"}
    F -->|No| B
    F -->|Yes| G["Done"]
```

**Kotlin template** (uses the `UnionFind` class from the
[Union-Find section](#union-find-operationally)):

```kotlin
class UnionFind(elementCount: Int) {
    val parent = IntArray(elementCount) { it }
    val rank = IntArray(elementCount)

    fun find(node: Int): Int {
        var root = node
        while (parent[root] != root) root = parent[root]
        var current = node
        while (parent[current] != current) {
            val next = parent[current]
            parent[current] = root
            current = next
        }
        return root
    }

    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA); val rootB = find(nodeB)
        if (rootA == rootB) return false
        when {
            rank[rootA] < rank[rootB] -> parent[rootA] = rootB
            rank[rootA] > rank[rootB] -> parent[rootB] = rootA
            else -> { parent[rootB] = rootA; rank[rootA]++ }
        }
        return true
    }
}

// edges: array of [from, to, weight]. Returns null if no spanning tree exists.
fun kruskal(vertexCount: Int, edges: Array<IntArray>): Long? {
    if (vertexCount == 0) return 0L
    edges.sortBy { it[2] }                         // 1. cheapest edge first, O(E log E)
    val unionFind = UnionFind(vertexCount)         // 2. one component per vertex
    var total = 0L; var used = 0
    for (edge in edges) {                          // 3. accept or reject each edge in turn
        val from = edge[0]; val to = edge[1]; val weight = edge[2]
        if (unionFind.union(from, to)) {           // true = it joined two components
            total += weight.toLong(); used++
            if (used == vertexCount - 1) break     // a spanning tree has exactly V-1 edges
        }
    }
    return if (used == vertexCount - 1) total else null
}
```

`null` means disconnected. It is safer than `-1`, which could also be a valid MST
total when negative edge weights are allowed.

**Dry run** on the 5-vertex graph `A=0, B=1, C=2, D=3, E=4` with edges
`AB=1, CD=2, BC=3, AC=4, DE=5, BE=6`:

```mermaid
flowchart LR
    A("A") ---|1| B("B")
    C("C") ---|2| D("D")
    B ---|3| C
    A ---|4| C
    D ---|5| E("E")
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

To get the **minimum possible maximum edge** between a `source` and a `target`
(bottleneck shortest path), add edges in increasing weight with Union-Find and
stop the moment `find(source) == find(target)` — the last edge added is the
answer. This is the union-find alternative for *Path with Minimum Effort* and
*Swim in Rising Water*.

> 🏭 **Where this is actually used.** The textbook application is laying cable or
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

> 🌍 **Real-world analogy.** A power grid expanding outward from one station. At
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
    B --> C["Pop the lightest edge (node in S, neighbour not in S)"]
    C --> D{"neighbour already in S?"}
    D -->|Yes| B
    D -->|No| E["Add neighbour to S; add edge to MST;<br/>push neighbour's outgoing edges"]
    E --> F{"All vertices in S?"}
    F -->|No| B
    F -->|Yes| G["Done"]
```

**Kotlin template (lazy Prim with a heap):**

```kotlin
import java.util.PriorityQueue

fun prim(vertexCount: Int, adjacency: Array<MutableList<IntArray>>): Long? {
    if (vertexCount == 0) return 0L
    val inTree = BooleanArray(vertexCount)
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })   // [weight, vertex]
    heap.add(intArrayOf(0, 0))                                // start at vertex 0, cost 0
    var total = 0L; var count = 0
    while (heap.isNotEmpty() && count < vertexCount) {
        val (weight, node) = heap.poll()
        if (inTree[node]) continue                            // lazy deletion
        inTree[node] = true; total += weight.toLong(); count++
        for (edge in adjacency[node]) {
            val neighbour = edge[0]; val edgeWeight = edge[1]
            if (!inTree[neighbour]) heap.add(intArrayOf(edgeWeight, neighbour))
        }
    }
    return if (count == vertexCount) total else null
}
```

Again, `null` means the graph is disconnected; every numeric `Long`, including
`-1`, remains available as a legitimate total weight.

**Dry run** on the **same graph Kruskal just used** — `A=0, B=1, C=2, D=3, E=4`
with undirected edges `AB=1, CD=2, BC=3, AC=4, DE=5, BE=6` — starting at `A`:

| pop `(weight, node)` | `inTree[node]` already? | edges pushed (to vertices outside the tree) | tree after | `total` |
|---|---|---|---|---:|
| `(0, A)` | no | `(1,B)`, `(4,C)` | `{A}` | 0 |
| `(1, B)` | no | `(3,C)`, `(6,E)` | `{A,B}` | 1 |
| `(3, C)` | no | `(2,D)` | `{A,B,C}` | 4 |
| `(2, D)` | no | `(5,E)` | `{A,B,C,D}` | 6 |
| `(4, C)` | **yes** → `continue` (lazy deletion) | none | unchanged | 6 |
| `(5, E)` | no | none left | `{A,B,C,D,E}` | **11** |

`count == vertexCount == 5`, so the loop ends and Prim returns **`11`** — the
*same* total as Kruskal, reached by a different edge order (`AB, BC, CD, DE`). ✓
That is the point: an MST's **weight** is unique even when the chosen edge set is
not.

> ⚠️ Prim pushes an entry per *edge*, so a vertex can sit in the heap several
> times at different weights. The `if (inTree[node]) continue` line is what makes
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

> 🏭 **Where this is actually used.** Preferred wherever the graph is dense or
geometric and the edge list would be enormous — connecting every pad on a circuit
board, or every building on a campus, where any two points could in principle be
joined.

> 📖 **Go deeper:** [VisuAlgo · Minimum spanning tree](https://visualgo.net/en/mst) ·
> [26 · Templates §9 Graphs](26-templates.md#9-graphs) ·
> [12 · The Kotlin/JVM PriorityQueue API](12-heaps-and-priority-queues.md#the-kotlinjvm-priorityqueue-api)

> 🔗 **From undirected trees to directed structure:** Spanning trees and Union-Find assume undirected edges where reachability is symmetric. When edges have direction and cycles exist, we cannot immediately topologically sort or build a tree—first we must group mutually reachable vertices into **Strongly Connected Components (SCCs)**.

---

## Strongly connected components

**In one line** — In a **directed** graph, a **strongly connected component (SCC)**
is a maximal set of vertices where **everyone can reach everyone** (mutually
reachable). Collapsing each SCC to a single node turns any digraph into a **DAG**
— that collapsed graph is called the **condensation**.

> 🌍 **Real-world analogy.** A city centre of one-way streets. A **strongly connected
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

Reversing every edge turns source SCCs into **sink** SCCs. So a DFS of `Gᵀ` started
from the vertex that finished last in pass 1 (on `G`) can reach *only* its own SCC: in
`Gᵀ` the edges to every other SCC point the wrong way. Peel that component off, move to
the next-latest unvisited vertex, and repeat.

```mermaid
flowchart LR
    A["Pass 1: DFS G,<br/>push vertices by finish time"] --> B["Build G^T (reverse all edges)"]
    B --> C["Pass 2: DFS G^T in<br/>decreasing finish order"]
    C --> D["Each DFS tree = one SCC"]
    D --> E["Condensation: SCCs -> DAG"]
```

**Kotlin — Kosaraju:**

```kotlin
fun kosaraju(vertexCount: Int, adjacency: Array<MutableList<Int>>): List<List<Int>> {
    val visited = BooleanArray(vertexCount)
    val order = ArrayList<Int>(vertexCount)       // vertices by finish time (ascending)
    // Pass 1 — record finish order (iterative to avoid deep recursion).
    // Each stack frame is [vertex, indexOfNextNeighbourToTry].
    fun recordFinishOrder(start: Int) {
        val stack = ArrayDeque<IntArray>()
        stack.addLast(intArrayOf(start, 0)); visited[start] = true
        while (stack.isNotEmpty()) {
            val frame = stack.last(); val node = frame[0]
            if (frame[1] < adjacency[node].size) {
                val neighbour = adjacency[node][frame[1]++]
                if (!visited[neighbour]) {
                    visited[neighbour] = true
                    stack.addLast(intArrayOf(neighbour, 0))
                }
            } else { order.add(node); stack.removeLast() }   // finished node
        }
    }
    for (node in 0 until vertexCount) if (!visited[node]) recordFinishOrder(node)

    // Pass 2 — build the transpose G^T, then DFS it in reverse finish order.
    val reverseAdjacency = Array(vertexCount) { mutableListOf<Int>() }
    for (node in 0 until vertexCount) {
        for (neighbour in adjacency[node]) reverseAdjacency[neighbour].add(node)
    }

    val componentId = IntArray(vertexCount) { -1 }   // componentId[node] = which SCC it landed in
    val components = ArrayList<MutableList<Int>>()
    for (position in order.indices.reversed()) {
        val start = order[position]
        if (componentId[start] != -1) continue
        val group = mutableListOf<Int>()
        val stack = ArrayDeque<Int>()
        stack.addLast(start); componentId[start] = components.size
        while (stack.isNotEmpty()) {
            val node = stack.removeLast(); group.add(node)
            for (neighbour in reverseAdjacency[node]) if (componentId[neighbour] == -1) {
                componentId[neighbour] = components.size; stack.addLast(neighbour)
            }
        }
        components.add(group)
    }
    return components
}
```

**Tarjan's algorithm (Robert Tarjan) — one pass, using low-link.** A single DFS
maintains `discovery[node]` (the time `node` was discovered), `lowLink[node]`, and
`onStack[node]`.

**Low-link, in plain English:** `lowLink[node]` is the *earliest* discovery time
that `node` can still reach while staying inside the current, unfinished SCC
candidate. If `node` can loop back to something older than itself, it is not the
top of its component. The edge rules are:

```kotlin
// The neighbour-loop body of Tarjan's DFS, written as a compilable function so
// every piece of state it needs is visible. In the real algorithm this is inlined
// inside dfs(node) and `recurse` is dfs itself.
fun tarjanLowLinkRule(
    node: Int,
    neighbour: Int,
    discovery: IntArray,     // discovery time, or -1 if not yet visited
    lowLink: IntArray,       // earliest discovery reachable inside the SCC candidate
    onStack: BooleanArray,   // is this vertex in the current, unfinished SCC candidate?
    recurse: (Int) -> Unit   // the recursive dfs
) {
    if (discovery[neighbour] == -1) {          // DFS-tree edge
        recurse(neighbour)
        lowLink[node] = minOf(lowLink[node], lowLink[neighbour])
    } else if (onStack[neighbour]) {           // edge into the active SCC candidate
        lowLink[node] = minOf(lowLink[node], discovery[neighbour])
    }                                          // edge to a completed SCC: ignore for low-link
}
```

The `onStack[neighbour]` guard is essential. An edge to a vertex already removed
into a completed SCC must not pull `lowLink[node]` down and merge separate
components. When `lowLink[node] == discovery[node]`, `node` is an SCC root; pop
through `node` and clear `onStack` for those vertices. Tarjan does in one DFS what
Kosaraju does in two—same **O(V+E)**—but has more state to maintain.

**Condensation → DAG.** Contract each SCC to one node; keep an edge between
super-nodes if any edge ran between their members. The result is acyclic and lets
you run DAG algorithms (topo-order DP, longest path) on top — the standard move for
*Course Schedule*-style problems that contain cycles.

**⏱️ Complexity** — both Kosaraju and Tarjan are **O(V+E)** time, **O(V+E)** space.

**🎯 How to recognise it** — directed graph; "mutually reachable", "can everyone
reach everyone", "collapse cycles"; a preprocessing step before topo-order DP on a
cyclic digraph.

> 🏭 **Where this is actually used.** Compilers and static analysers collapse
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

> 🌍 **Real-world analogy.** A country's road map. A **bridge** is the single causeway
to an island: drop it and the island is cut off, because there is no other way
across. An **articulation point** is the one roundabout that every route between
two halves of a town passes through — close it for roadworks and the town is split
in two. Everywhere else, a closed road is merely an inconvenience, because some
loop of streets still gets you around.

**🧠 Why it works — the low-link idea** ⭐ — A DFS splits every edge into one of
two kinds. A **tree edge** is one the DFS actually descended through; a **back
edge** is an edge from a vertex to an ancestor it has already visited, i.e. a
shortcut back up the tree. Back edges are exactly what create cycles.

DFS assigns each vertex a discovery time `discovery[node]`. Define
`lowLink[node]` = the *earliest* discovery time reachable from `node`'s DFS
subtree using tree edges and **at most one back edge**. For a tree edge
`node → neighbour`:

> **`lowLink[neighbour] > discovery[node]` ⇒ edge `(node, neighbour)` is a bridge.**

**In words:** `lowLink[neighbour] > discovery[node]` says *the entire subtree
rooted at `neighbour` has no back edge that climbs to `node` or any ancestor of
`node`.*

So the **only** way out of `neighbour`'s subtree to the rest of the graph is the
edge `(node, neighbour)` itself. Cut it and the subtree falls off — it is a bridge.
If instead some descendant of `neighbour` had a back edge reaching `node` or higher
(`lowLink[neighbour] ≤ discovery[node]`), that back edge is an alternative route
and the edge is redundant.

**Articulation points** use the sibling condition:

- The DFS **root** is an articulation point iff it has **≥ 2 DFS children**.
- A **non-root** `node` is an articulation point iff it has a child `child` with
  **`lowLink[child] ≥ discovery[node]`** (`child`'s subtree can't bypass `node` to
  reach an ancestor).

```mermaid
flowchart TD
    U("node  discovery=3") -->|tree edge| V("neighbour  discovery=4")
    V --> W("subtree of neighbour")
    W -. "back edge climbs above node?" .-> ROOT("ancestor")
    style U fill:#eef
    style V fill:#efe
```

**Kotlin — bridges (LeetCode 1192 *Critical Connections in a Network*).** Each
undirected edge gets one ID shared by its two adjacency entries. DFS skips only
the exact edge it arrived on, so a second parallel edge to the parent is correctly
treated as a back edge:

```kotlin
fun criticalConnections(vertexCount: Int, connections: List<List<Int>>): List<List<Int>> {
    // adjacency[node] stores [neighbour, edgeId].
    val adjacency = Array(vertexCount) { mutableListOf<IntArray>() }
    for ((edgeId, connection) in connections.withIndex()) {
        val nodeA = connection[0]; val nodeB = connection[1]
        adjacency[nodeA].add(intArrayOf(nodeB, edgeId))
        adjacency[nodeB].add(intArrayOf(nodeA, edgeId))
    }
    val discovery = IntArray(vertexCount) { -1 }
    val lowLink = IntArray(vertexCount)
    var timer = 0
    val bridges = mutableListOf<List<Int>>()
    fun dfs(node: Int, parentEdge: Int) {
        discovery[node] = timer; lowLink[node] = timer; timer++
        for (edge in adjacency[node]) {
            val neighbour = edge[0]; val edgeId = edge[1]
            if (edgeId == parentEdge) continue        // skip only the edge used to enter node
            if (discovery[neighbour] == -1) {         // tree edge
                dfs(neighbour, edgeId)
                // the child can pull this node's low-link down
                lowLink[node] = minOf(lowLink[node], lowLink[neighbour])
                if (lowLink[neighbour] > discovery[node]) {    // ← the bridge test
                    bridges.add(listOf(node, neighbour))
                }
            } else {                                  // back edge
                lowLink[node] = minOf(lowLink[node], discovery[neighbour])
            }
        }
    }
    for (start in 0 until vertexCount) if (discovery[start] == -1) dfs(start, -1)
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
With two parallel edges between the same pair, DFS enters on one and must see the
other as a back edge, giving `lowLink[neighbour] ≤ discovery[node]`; neither copy
is a bridge. Also do not mix up `>` (bridge) with `≥` (articulation).

> 🏭 **Where this is actually used.** Network, power-grid and transport operators run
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

> 🌍 **Real-world analogy.** The *Seven Bridges of Königsberg*: can you walk a route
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
        val airport = stack.last()
        val neighbours = graph[airport]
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

> 🏭 **Where this is actually used.** The **route-inspection** problem — planning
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

> 🌍 **Real-world analogy.** Assembling flat-pack furniture. Each step is a
subproblem, and the instruction booklet is a dependency order: you cannot attach
the door until the frame is built, and you cannot build the frame until the panels
are screwed together. Work through the steps in booklet order and every step you
reach already has everything it needs — no step is ever half-done when you get to
it. Shuffle the pages and you will be holding a door with nothing to hang it on.

### One complete DAG-DP example

**Question.** Tasks are vertices and an edge `from → to` with weight `weight`
means finishing `from` unlocks `to` and adds `weight` points. Starting at `A`,
what is the maximum score on a path ending at `E`?

Edges: `A→B(3)`, `A→C(2)`, `B→D(4)`, `C→D(1)`, `C→E(5)`,
`D→E(1)`. One valid topological order is **`A,B,C,D,E`**.

```mermaid
flowchart LR
    A("A") -->|3| B("B")
    A -->|2| C("C")
    B -->|4| D("D")
    C -->|1| D
    C -->|5| E("E")
    D -->|1| E
```

**State.** `best[node]` = maximum score of any path from `A` to `node`;
unreachable states start at `-∞`, and `best[A]=0`.

**Recurrence.** For every edge `from → to` of weight `weight`, in topological
order: `best[to] = max(best[to], best[from] + weight)`. Store
`parent[to] = from` when the value improves if the path itself is required.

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
`solve(node) = max(weight(node, next) + solve(next))` over outgoing edges, with
`solve(E) = 0`. Memoised DFS visits the same states and edges once, so it is also
O(V+E).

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

> 🏭 **Where this is actually used.** Build systems (Make, Gradle, Bazel) and package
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

**Max-flow / min-cut.** Model a network with a **source** `S`, a **sink** `T`, and
edge **capacities**. The **maximum flow** from `S` to `T` equals the **minimum cut**
(the least-capacity set of edges whose removal disconnects `S` from `T`) — the
**max-flow min-cut theorem**.

> 🌍 **Real-world analogy.** A city's water mains between a reservoir and a factory.
Every pipe has a diameter, so it can carry only so many litres per second. No
matter how you open the valves, the total reaching the factory is capped by the
*narrowest complete set of pipes* you could cut to sever reservoir from factory —
the bottleneck is a **cross-section**, not any single pipe. That equality between
"most you can push" and "cheapest set of pipes to cut" is the whole theorem.

An **augmenting path** is any route from `S` to `T` along edges that still have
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
edge `from → to` of capacity `capacity`, store:

- a forward residual edge with that `capacity` (how much more can still be sent);
- a reverse residual edge `to → from` with capacity `0` (how much sent flow can
  later be cancelled or rerouted).

Pushing `Δ` units changes both sides:

```text
residual(from→to) -= Δ
residual(to→from) += Δ
```

The reverse edge is not a new real pipe. It is permission for a later augmenting
path to undo up to `Δ` units of an earlier choice. Without reverse edges,
Ford–Fulkerson can get trapped by a legal but poor first path.

**A reroute that actually uses a reverse edge.** In the unit-capacity network
`S→A`, `S→B`, `A→B`, `A→T`, `B→T`, suppose the first chosen path is
`S→A→B→T`. That creates reverse residual edge `B→A`. The next residual path is
`S→B→A→T`: traversing `B→A` cancels the earlier `A→B` unit and reroutes it.
The final real flow is `S→A→T` plus `S→B→T`, value **2**. Without `B→A`, the
implementation would incorrectly stop at 1.

```kotlin
data class FlowEdge(val to: Int, var capacity: Int, val reverseIndex: Int)

fun addEdge(graph: Array<MutableList<FlowEdge>>, from: Int, to: Int, capacity: Int) {
    require(capacity >= 0 && from != to) { "Use non-negative capacities; omit self-loops" }
    val forward = FlowEdge(to, capacity, graph[to].size)
    val reverse = FlowEdge(from, 0, graph[from].size)
    graph[from].add(forward)
    graph[to].add(reverse)
}

fun applyFlow(graph: Array<MutableList<FlowEdge>>, from: Int, edgeIndex: Int, pushed: Int) {
    val edge = graph[from][edgeIndex]
    edge.capacity -= pushed
    graph[edge.to][edge.reverseIndex].capacity += pushed
}
```

Use `Long` capacities and totals when the sum of capacities may exceed `Int`.

```mermaid
flowchart LR
    S["source S"] -->|3| A["A"] -->|2| T["sink T"]
    S -->|2| B["B"] -->|3| T
    A -->|1| B
    subgraph note[" "]
    N["Expected max flow = 5<br/>cut leaving the source has capacity 3+2"]
    end
```

**Augmenting-path trace:**

| Augmentation | bottleneck `Δ` | forward residuals changed | reverse residuals created | total flow |
|---|---:|---|---|---:|
| `S→A→T` | 2 | `S→A: 3→1`, `A→T: 2→0` | `A→S: 0→2`, `T→A: 0→2` | 2 |
| `S→B→T` | 2 | `S→B: 2→0`, `B→T: 3→1` | `B→S: 0→2`, `T→B: 0→2` | 4 |
| `S→A→B→T` | 1 | `S→A: 1→0`, `A→B: 1→0`, `B→T: 1→0` | corresponding reverse edges gain 1 | **5** |

No residual edge leaves `S`, so no augmenting path remains. The cut
`{S} | {A,B,T}` has capacity `3+2=5`, matching the flow; therefore the flow is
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

- Reduce to max-flow: add a super-source → left side (capacity 1), right side →
  super-sink (capacity 1), unit-capacity edges across → max flow = max matching.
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

> 🏭 **Where this is actually used.** Logistics and supply-chain planners use max-flow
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
| **Bellman–Ford** | `S→A(2), S→B(5), B→A(-4)` → `dist[A]=1` | after `round` sweeps, every path with at most `round` edges has been considered; in-place relaxation may discover longer paths early | Dijkstra may finalise `A=2` before processing `B`, missing the later negative improvement |
| **Floyd–Warshall** | `0→1=3, 1→2=4, 0→2=10` → all-pairs result `dist[0][2]=7` | after outer iteration `via`, `dist[from][to]` allows only the intermediates seen so far | putting `via` in an inner loop destroys that staged invariant |
| **Kruskal** | triangle edges `AB=1, BC=2, AC=5` → MST cost `3` | scan sorted edges; DSU accepts `AB`, `BC`, rejects `AC` as cyclic | taking edges for a cheap route from one source solves shortest path, not total connection cost |
| **Prim** | same triangle → MST cost `3` | tree `{A}`; cheapest crossing edge is `AB`, then cheapest edge leaving `{A,B}` is `BC` | choosing the globally cheapest unused edge without a cycle check is not a complete algorithm |
| **Union-Find** | union `(0,1)`, `(1,2)` among four items → two components | `find` names the current set; successful union reduces component count by one | DSU cannot represent directed reachability or answer deletions without extra machinery |
| **SCC** | `0↔1, 1→2, 2↔3` → SCCs `{0,1}` and `{2,3}` | finish order identifies which component to peel next on the transpose | an undirected/weak component would merge all four and lose direction |
| **Articulation point** | chain `0-1-2` → vertex `1` | child `2` has `lowLink[2] ≥ discovery[1]`, so its subtree cannot bypass `1`; DFS root needs two children | using the bridge test `lowLink[neighbour] > discovery[node]` without the root rule misses vertex cases |

---

## 📋 Problem set — advanced graphs

Ordered roughly easy → hard. ⭐ = must-do (heavy big-tech overlap). Every problem
links to its canonical LeetCode statement and appears in the chapter's Problem Index.

### 🧩 Worked: 1. Number of Provinces (547) ⭐

🔗 **[LeetCode 547 · Number of Provinces](https://leetcode.com/problems/number-of-provinces/)** — *Medium · The cleanest Union-Find warm-up; teaches "count components".*

> 🌍 **Real-world framing:** Counting how many separate road networks exist on a map where some towns are directly linked.

- **Restate:** Given an `n×n` boolean matrix where `isConnected[cityA][cityB] == 1`
  means cities `cityA` and `cityB` are directly linked, count the groups of mutually
  reachable cities.
- **Expected result / sample I/O:** Input
  `[[1,1,0],[1,1,0],[0,0,1]]` → output **`2`**.
- **Constraint clues & legality:** A matrix already costs Θ(V²) to read, so no
  algorithm can beat that input bound. The relation is undirected/symmetric, making
  both flood fill and DSU legal; a directed matrix would require SCC reasoning
  instead. Target: **O(V²)** time and O(V) auxiliary space.
- **The trigger:** "count groups of connected things" over an undirected relation →
  Union-Find (or DFS/BFS flood fill).
- **Brute force:** DFS/BFS from every unvisited city, marking its whole component;
  count how many times you launch. **O(V²)** (the matrix has V² cells). Perfectly
  acceptable; Union-Find is the same complexity with tidier code for the *dynamic*
  variants.
- **Key insight:** Union every directly-connected pair; the answer is the number of
  **distinct roots**.
- **Alternatives:** DFS/BFS is equally successful for this static matrix and is
  often simpler. Floyd–Warshall also computes reachability but wastes O(V³);
  shortest-path algorithms answer the wrong question because edge cost is irrelevant.

```kotlin
class UnionFind(elementCount: Int) {
    val parent = IntArray(elementCount) { it }
    val rank = IntArray(elementCount)

    fun find(node: Int): Int {
        var root = node
        while (parent[root] != root) root = parent[root]
        var current = node
        while (parent[current] != current) {
            val next = parent[current]
            parent[current] = root
            current = next
        }
        return root
    }

    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA); val rootB = find(nodeB)
        if (rootA == rootB) return false
        when {
            rank[rootA] < rank[rootB] -> parent[rootA] = rootB
            rank[rootA] > rank[rootB] -> parent[rootB] = rootA
            else -> { parent[rootB] = rootA; rank[rootA]++ }
        }
        return true
    }
}

fun findCircleNum(isConnected: Array<IntArray>): Int {
    val cityCount = isConnected.size
    val unionFind = UnionFind(cityCount)      // Union-Find, also called disjoint-set union
    for (cityA in 0 until cityCount)
        for (cityB in cityA + 1 until cityCount)
            if (isConnected[cityA][cityB] == 1) unionFind.union(cityA, cityB)
    // a city that is its own root starts a distinct province
    return (0 until cityCount).count { city -> unionFind.find(city) == city }
}
```

**Dry run** — `[[1,1,0],[1,1,0],[0,0,1]]`:

| Pair | union | parent after |
|------|-------|--------------|
| (0,1)=1 | union(0,1) | {0,1} joined |
| (0,2)=0 | — | — |
| (1,2)=0 | — | — |

Roots: `find(0)=find(1)=0`, `find(2)=2` → **2 provinces**. ✔

- **Complexity:** **O(V²·α(V))** time, **O(V)** space. **Why it works:** DSU
  maintains the connectivity equivalence relation exactly; distinct roots = distinct
  equivalence classes.
- **Correctness proof idea:** Every `1` entry unions endpoints that must share a
  province; transitivity of `find` joins every path-connected pair. No union crosses
  between unconnected pairs, so roots are in one-to-one correspondence with
  provinces.
- **Variants:** *Number of Connected Components in an Undirected Graph* (323, edge
  list instead of matrix); *Number of Operations to Make Network Connected* (1319,
  answer = `components − 1` if you have enough spare cables).

### 🧩 Worked: 2. Network Delay Time (743) ⭐

🔗 **[LeetCode 743 · Network Delay Time](https://leetcode.com/problems/network-delay-time/)** — *Medium · The archetypal single-source Dijkstra.*

> 🌍 **Real-world framing:** How long before a broadcast alert reaches every station on a relay network — and whether any station is unreachable at all.

- **Restate:** Directed weighted graph; a signal starts at node `start`. Return the
  time until **every** node has the signal, or `−1` if some node is unreachable.
- **Expected result / sample I/O:** `times=[[2,1,1],[2,3,1],[3,4,1]]`,
  `n=4`, `k=2` → **`2`**.
- **Constraint clues & legality:** One source, sparse edge list, and non-negative
  travel times license Dijkstra. If even one weight could be negative, the
  popped-is-final proof would fail. Target: **O((V+E) log V)**, with adjacency-list
  space O(V+E).
- **The trigger:** "minimum time for all nodes to receive", non-negative travel
  times, single source → Dijkstra; the answer is the **max** finalised distance.
- **Brute force:** Bellman–Ford (O(V·E)) works and is simpler to reason about, but
  Dijkstra is the intended O((V+E) log V).
- **Key insight:** Run Dijkstra from `start`; if any distance is still `∞`, return
  `−1`; otherwise return the maximum.
- **Alternatives:** Bellman–Ford succeeds but is O(VE); Floyd–Warshall succeeds but
  is O(V³); BFS fails when travel times differ. A shortest-path tree is required,
  not an MST: low total wiring cost says nothing about earliest arrival from
  `start`.

```kotlin
import java.util.PriorityQueue

fun networkDelayTime(times: Array<IntArray>, nodeCount: Int, start: Int): Int {
    val adjacency = Array(nodeCount + 1) { mutableListOf<IntArray>() }
    for (edge in times) adjacency[edge[0]].add(intArrayOf(edge[1], edge[2]))
    val dist = IntArray(nodeCount + 1) { Int.MAX_VALUE }; dist[start] = 0
    val heap = PriorityQueue<IntArray>(compareBy { it[0] }); heap.add(intArrayOf(0, start))
    while (heap.isNotEmpty()) {
        val (distance, vertex) = heap.poll()
        if (distance > dist[vertex]) continue
        for (edge in adjacency[vertex]) {
            val to = edge[0]; val weight = edge[1]
            if (distance + weight < dist[to]) {
                dist[to] = distance + weight
                heap.add(intArrayOf(dist[to], to))
            }
        }
    }
    val answer = (1..nodeCount).maxOf { dist[it] }
    return if (answer == Int.MAX_VALUE) -1 else answer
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

- **Complexity:** **O((V+E) log V)** time, **O(V+E)** space. **Why:** the
  popped-is-final invariant makes each finalised distance the true earliest arrival;
  the last node to receive it bounds the total time.
- **Correctness proof idea:** By Dijkstra's invariant, each non-stale pop fixes the
  true earliest arrival for that vertex. Therefore the largest finite fixed distance
  is exactly when the final reachable vertex receives the signal; any `∞` means no
  route exists.
- **Variants:** *Path with Maximum Probability* (1514, max-heap × product);
  *Cheapest Flights Within K Stops* (787, add a stop budget — next problem);
  *Swim in Rising Water* (778, minimax relaxation).

### 🧩 Worked: 3. Cheapest Flights Within K Stops (787) ⭐

🔗 **[LeetCode 787 · Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/)** — *Medium · The teaching problem for state augmentation / Bellman–Ford by layers.*

> 🌍 **Real-world framing:** Booking the cheapest ticket when you refuse to sit through more than `maxStops` layovers — the literal problem, not a metaphor.

- **Restate:** Cheapest price from `source` to `destination` using **at most
  `maxStops` stops** (`maxStops + 1` flights at most), or `−1`.
- **Expected result / sample I/O:** With flights
  `[[0,1,100],[1,2,100],[0,2,500]]`, `source=0`, `destination=2`, `maxStops=1` →
  **`200`**; with `maxStops=0` → **`500`**.
- **Constraint clues & legality:** "At most `maxStops` stops" adds an edge-count
  dimension: `node` alone is not a complete state. Layered Bellman–Ford is legal
  even with arbitrary prices, provided no useful path exceeds `maxStops + 1` edges.
  Target: **O((k+1)·(V + E))** time and O(V) space.
- **The trigger:** shortest path **with a bound on the number of edges**. The bound
  is the tell that plain Dijkstra is unsafe.
- **Brute force:** DFS all paths of length `maxStops + 1` or shorter → exponential.
  Prune with a best-cost memo keyed on `(node, stopsLeft)` — which *is* the DP below.
- **Key insight:** Relax **all** edges exactly `maxStops + 1` times, snapshotting
  the array each round so one round can't chain two flights. After `round` sweeps,
  `dist[to]` is the cheapest cost using at most `round` flights.
- **Alternatives:** DP/memo on `(node, flightsUsed)` and state-augmented Dijkstra both
  succeed. Plain Dijkstra keyed only by node can wrongly discard a costlier arrival
  that used fewer flights and still has budget; in-place Bellman–Ford is also wrong
  because one round could chain multiple edges and violate the layer meaning.

```kotlin
fun findCheapestPrice(
    cityCount: Int,
    flights: Array<IntArray>,
    source: Int,
    destination: Int,
    maxStops: Int
): Int {
    var dist = IntArray(cityCount) { Int.MAX_VALUE }; dist[source] = 0
    repeat(maxStops + 1) {
        val nextRound = dist.copyOf()                  // ← snapshot prevents multi-hop in one round
        for (flight in flights) {
            val (from, to, price) = flight
            if (dist[from] != Int.MAX_VALUE && dist[from] + price < nextRound[to]) {
                nextRound[to] = dist[from] + price
            }
        }
        dist = nextRound
    }
    return if (dist[destination] == Int.MAX_VALUE) -1 else dist[destination]
}
```

**Dry run** — `cityCount=3`, `flights=[[0,1,100],[1,2,100],[0,2,500]]`,
`source=0`, `destination=2`, `maxStops=1`:

| Round | nextRound[0] | nextRound[1] | nextRound[2] | note |
|-------|--------------|--------------|--------------|------|
| start | 0 | ∞ | ∞ | |
| 1 (one flight) | 0 | 100 | 500 | 0→1, 0→2 |
| 2 (two flights) | 0 | 100 | **200** | 1→2 using snapshot dist[1]=100 |

`dist[2] = 200` → **200** (the 0→1→2 route, 1 stop). ✔ Without the stop cap the
direct 0→2=500 would lose to 0→1→2=200 anyway; with `maxStops=0` the answer would
be 500.

- **Complexity:** **O((k+1)·(V + E))** time (scanning `E` flights plus the `O(V)` `dist.copyOf()` snapshot each round), **O(V)** space. **Why:** the layered invariant
  ties each round to a fixed edge budget, so capping rounds caps edges — exactly the
  stop budget.
- **Correctness proof idea:** Induct on rounds. Before a given round, `dist[from]`
  is the best price using one fewer flight than that round allows. Relaxing one edge
  from that snapshot enumerates every route using one more flight, while copying
  preserves shorter routes. After `maxStops + 1` rounds, exactly the legal routes
  have been considered.
- **Variants:** state-augmented Dijkstra on `(cost, node, stopsLeft)`; *Minimum Cost
  to Reach Destination in Time* (1928, budget on total time instead of stops).

### 🧩 Worked: 4. Path with Minimum Effort (1631) ⭐

🔗 **[LeetCode 1631 · Path With Minimum Effort](https://leetcode.com/problems/path-with-minimum-effort/)** — *Medium · Minimax/bottleneck path — the "`max` instead of `+`" Dijkstra.*

> 🌍 **Real-world framing:** Planning a hiking route that keeps the single steepest climb as gentle as possible, rather than one that minimises total ascent.

- **Restate:** On a grid of heights, a path's *effort* is the largest absolute height
  difference between consecutive cells. Minimise the effort from top-left to
  bottom-right.
- **Expected result / sample I/O:** `[[1,2,2],[3,8,2],[5,3,5]]` → **`2`**.
- **Constraint clues & legality:** The objective says "minimum of the maximum edge,"
  not a sum. The path cost extension `max(old, edge)` is monotone, so Dijkstra's
  finalisation remains legal. Target: **O(RC log(RC))**.
- **The trigger:** "minimise the **maximum** step / the bottleneck" → minimax path
  → Dijkstra with `max` relaxation, or binary search + BFS, or Kruskal-union-find.
- **Brute force:** binary search the answer `X`; test with BFS "can I reach the end
  using only steps ≤ X?" → **O(R·C·log(maxDiff))**. Clean and interview-friendly.
- **Key insight:** Dijkstra where a cell's cost is the **minimum achievable
  bottleneck**; relax with `max(currentEffort, |Δheight|)`.
- **Alternatives:** Binary-search a threshold and BFS succeeds when effort values
  have a manageable numeric range; Kruskal succeeds by joining cells in increasing
  edge-difference order. Ordinary additive Dijkstra fails because summing height
  changes optimises a different objective.

```kotlin
import java.util.PriorityQueue

fun minimumEffortPath(heights: Array<IntArray>): Int {
    val rowCount = heights.size; val colCount = heights[0].size
    val effort = Array(rowCount) { IntArray(colCount) { Int.MAX_VALUE } }; effort[0][0] = 0
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })   // min-heap on [effort, row, col]
    heap.add(intArrayOf(0, 0, 0))
    val directions = arrayOf(
        intArrayOf(0, 1), intArrayOf(1, 0), intArrayOf(0, -1), intArrayOf(-1, 0)
    )
    while (heap.isNotEmpty()) {
        val (currentEffort, row, col) = heap.poll()
        if (currentEffort > effort[row][col]) continue
        if (row == rowCount - 1 && col == colCount - 1) return currentEffort
        for (direction in directions) {
            val nextRow = row + direction[0]; val nextCol = col + direction[1]
            if (nextRow in 0 until rowCount && nextCol in 0 until colCount) {
                val step = Math.abs(heights[nextRow][nextCol] - heights[row][col])
                val newEffort = maxOf(currentEffort, step)
                if (newEffort < effort[nextRow][nextCol]) {
                    effort[nextRow][nextCol] = newEffort
                    heap.add(intArrayOf(newEffort, nextRow, nextCol))
                }
            }
        }
    }
    return 0
}
```

**Priority-queue dry run** — showing only useful pops/updates:

| Pop `(currentEffort, row, col)` | useful neighbour updates | best effort to goal | decision |
|---|---|---|---|
| `(0,0,0)` | `(1,0,1)`, `(2,1,0)` | ∞ | expand smallest bottleneck |
| `(1,0,1)` | `(1,0,2)`, `(6,1,1)` | ∞ | top row remains cheap |
| `(1,0,2)` | `(1,1,2)` | ∞ | `max(1,0)=1` |
| `(1,1,2)` | `(3,2,2)`; centre stays at `6` | 3 tentative | goal enters PQ, not final |
| `(2,1,0)` | `(2,2,0)`, improve `(1,1)` to `5` | 3 | lower-bottleneck frontier wins |
| `(2,2,0)` | `(2,2,1)` | 3 | continue along bottom row |
| `(2,2,1)` | improve goal to `(2,2,2)` | 2 tentative | stale effort-3 goal remains |
| `(2,2,2)` | — | **2 final** | first goal pop is optimal |

The first tentative goal entry (effort 3 via `1→2→2→2→5`) is superseded in the
priority queue by the effort-2 route `1→3→5→3→5` before the goal is popped; the
state table exposes why the goal is first settled at **2**. ✔

- **Complexity:** **O(R·C·log(R·C))** time, **O(R·C)** space. **Why:** `max` is
  monotonic, so the popped-is-final invariant holds and the first time we pop the
  goal we have its minimum bottleneck.
- **Correctness proof idea:** For any frontier path extended by one edge, its
  bottleneck never decreases. Thus the unsettled cell with smallest tentative
  bottleneck cannot later be improved through a cell with a larger one—the same cut
  argument as Dijkstra with `+`, replacing addition by `max`.
- **Variants:** *Swim in Rising Water* (778, minimise max **cell value**); *Path
  With Maximum Minimum Value* (1102, maximise the **minimum** — flip to a max-heap).

### 🧩 Worked: 5. Min Cost to Connect All Points (1584) ⭐

🔗 **[LeetCode 1584 · Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/)** — *Medium · MST on a complete graph — Prim's O(V²) shines because it's dense.*

> 🌍 **Real-world framing:** Laying the least total length of cable needed to reach every building on a campus, where any two buildings could be trenched together.

- **Restate:** Given points on a plane, connect all of them with minimum total
  **Manhattan** distance (any two points may be linked).
- **Expected result / sample I/O:** `[[0,0],[2,2],[3,10]]` → **`13`**.
- **Constraint clues & legality:** "Connect all" + "minimum total cost" is MST
  language. Every pair is a possible edge, so the graph is implicit and dense;
  array Prim avoids materialising Θ(V²) edge objects. Target: **O(V²)** time,
  O(V) auxiliary space.
- **The trigger:** "connect **all** with minimum total cost" → MST. The graph is
  **complete** (V² implicit edges), so it's **dense** → Prim with an array beats
  Kruskal's edge-sort.
- **Brute force:** build all `V²/2` edges and run Kruskal: **O(V² log V)**. Fine for
  `V ≤ 1000`, but Prim-array is `O(V²)` with no log and no explicit edge list.
- **Key insight:** Prim without a heap: keep `minDistance[point]` = cheapest edge
  from the growing tree to `point`; each step pick the closest outside vertex, add
  it, and update its neighbours.
- **Alternatives:** Explicit-edge Kruskal succeeds in O(V² log V) but uses Θ(V²)
  memory. Dijkstra fails conceptually: it minimises distance from one source, not the
  sum of selected connection edges.

```kotlin
fun minCostConnectPoints(points: Array<IntArray>): Int {
    val pointCount = points.size
    val inTree = BooleanArray(pointCount)
    val minDistance = IntArray(pointCount) { Int.MAX_VALUE }; minDistance[0] = 0
    var total = 0L
    repeat(pointCount) {
        var nearest = -1
        for (point in 0 until pointCount) {
            if (!inTree[point] && (nearest == -1 || minDistance[point] < minDistance[nearest])) {
                nearest = point
            }
        }
        inTree[nearest] = true
        total += minDistance[nearest].toLong()               // add closest outside vertex
        for (point in 0 until pointCount) if (!inTree[point]) {
            val distance = Math.abs(points[nearest][0] - points[point][0]) +
                Math.abs(points[nearest][1] - points[point][1])
            if (distance < minDistance[point]) minDistance[point] = distance  // relax the new cut
        }
    }
    return Math.toIntExact(total)                            // problem constraints guarantee Int
}
```

**State dry run**:

| Iteration | chosen vertex / edge cost | tree after choice | `minDistance` after updates | total |
|---|---|---|---|---|
| 1 | point 0 / 0 | `{0}` | `[0,4,13]` | 0 |
| 2 | point 1 / 4 | `{0,1}` | `[0,4,9]` | 4 |
| 3 | point 2 / 9 | `{0,1,2}` | unchanged | **13** |

- **Complexity:** **O(V²)** time, **O(V)** space. **Why:** each accepted edge is the
  lightest crossing the cut `(tree, rest)` → cut property → globally minimal tree.
- **Correctness proof idea:** At each iteration `minDistance[nearest]` is the
  lightest edge crossing from the current tree to `nearest`. Choosing the minimum of
  these is the lightest edge crossing the whole cut, so the cut property says some
  MST contains it. Repeating produces an MST.
- **Variants:** *Connecting Cities With Minimum Cost* (1135, a sparse edge list
  instead of an implicit complete graph, so Kruskal wins); *Optimize Water
  Distribution* (1168, per-house well costs become edges to a virtual node, then
  it is this same MST); *Find Critical and Pseudo-Critical Edges in MST* (1489, the
  MST weight is no longer the answer — you re-run Kruskal once per edge to see
  whether forbidding it raises the total).

### 🧩 Worked: 6. Critical Connections in a Network (1192) ⭐

🔗 **[LeetCode 1192 · Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/)** — *Hard · The canonical bridges problem; tests DFS low-link fluency.*

> 🌍 **Real-world framing:** Auditing a network to find the one cable whose failure would cut part of it off with no alternative route around.

- **Restate:** Given an undirected server network, return every **critical**
  connection — an edge whose removal splits the network.
- **Expected result / sample I/O:** `n=4`,
  `connections=[[0,1],[1,2],[2,0],[1,3]]` → **`[[1,3]]`** (edge orientation/order
  may vary).
- **Constraint clues & legality:** "Remove one edge and disconnect" defines a
  bridge. Linear constraints rule out retesting connectivity per edge. The
  `lowLink[neighbour] > discovery[node]` test is legal for an undirected DFS tree
  edge; for a multigraph, identify and skip only the exact parent edge so a parallel
  edge counts as a back edge. Target: **O(V+E)**.
- **The trigger:** "connection whose removal disconnects" is the literal definition
  of a **bridge** → Tarjan low-link in one DFS.
- **Brute force:** remove each edge and test connectivity with BFS/DFS:
  **O(E·(V+E))** — too slow for large inputs but a valid fallback to mention.
- **Key insight:** A tree edge `(node, neighbour)` is a bridge iff
  `lowLink[neighbour] > discovery[node]`: `neighbour`'s subtree has **no** back edge
  reaching `node` or above, so this edge is its only lifeline.
- **Alternatives:** Remove-each-edge + DFS is correct but O(E(V+E)). DSU can detect
  whether adding an edge closes a cycle, but ordinary DSU cannot answer all bridge
  deletions because it has no rollback/history. SCC algorithms are for directed
  mutual reachability, not undirected edge criticality.

```kotlin
fun criticalConnections(vertexCount: Int, connections: List<List<Int>>): List<List<Int>> {
    val adjacency = Array(vertexCount) { mutableListOf<IntArray>() }  // [neighbour, edgeId]
    for ((edgeId, connection) in connections.withIndex()) {
        adjacency[connection[0]].add(intArrayOf(connection[1], edgeId))
        adjacency[connection[1]].add(intArrayOf(connection[0], edgeId))
    }
    val discovery = IntArray(vertexCount) { -1 }
    val lowLink = IntArray(vertexCount)
    var timer = 0
    val result = mutableListOf<List<Int>>()
    fun dfs(node: Int, parentEdge: Int) {
        discovery[node] = timer; lowLink[node] = timer; timer++
        for (edge in adjacency[node]) {
            val neighbour = edge[0]; val edgeId = edge[1]
            if (edgeId == parentEdge) continue
            if (discovery[neighbour] == -1) {
                dfs(neighbour, edgeId)
                lowLink[node] = minOf(lowLink[node], lowLink[neighbour])
                if (lowLink[neighbour] > discovery[node]) result.add(listOf(node, neighbour))
            } else lowLink[node] = minOf(lowLink[node], discovery[neighbour])
        }
    }
    for (start in 0 until vertexCount) if (discovery[start] == -1) dfs(start, -1)
    return result
}
```

**Low-link dry run** — one valid DFS order is `0→1→2`, then `1→3`:

| Return from child | `discovery[node]` | `lowLink[neighbour]` after back edges | bridge test | decision |
|---|---:|---:|---|---|
| `2 → 1` | 1 | 0 (via `2→0`) | `0 > 1` false | `1-2` lies on a cycle |
| `3 → 1` | 1 | 3 | `3 > 1` true | record `1-3` |
| `1 → 0` | 0 | 0 | `0 > 0` false | `0-1` lies on a cycle |

- **Complexity:** **O(V+E)** time, **O(V+E)** space. **Why:**
  `lowLink[neighbour] > discovery[node]` precisely captures "no alternative route
  around this edge".
- **Correctness proof idea:** `lowLink[neighbour]` is the earliest ancestor reachable
  from `neighbour`'s DFS subtree without using the parent edge
  `(node, neighbour)`. If it is greater than `discovery[node]`, no such alternate
  route reaches `node` or above, so deleting `(node, neighbour)` separates the
  subtree. Otherwise a back edge supplies a cycle around it.
- **Variants:** **articulation points** (the same DFS, but asking about *vertices*:
  `lowLink[neighbour] ≥ discovery[node]` instead of `>`, plus the separate rule for the
  DFS root);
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
  `probability < best[node]`, not `probability > best[node]`.

#### [778 · Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) ⭐ — Hard

- **What it asks.** On a square grid of elevations, return the smallest possible
  value of the **largest cell** on any path from the top-left to the bottom-right.
- **Signal.** "Minimise the **maximum**" along a path — a bottleneck, not a total.
- **Approach.** Because the cost of a path is a `max` rather than a sum,
  extending a path can only keep or **raise** it. `max` is therefore monotone, the
  popped-is-final invariant survives, and Dijkstra works unchanged once you swap
  the relaxation to `dist[to] = min(dist[to], max(dist[from], value(to)))`. Two
  equivalents: binary-search a threshold `X` and BFS *"can I reach the end using
  only cells ≤ X?"*, or add cells in increasing value with **Union-Find** until
  the two corners share a root.
- **Complexity.** `O(n² log n)` time for an `n × n` grid using the Dijkstra form.
- **Watch out.** Relaxing with `+` silently optimises a different objective and
  still returns a plausible-looking number.

#### [684 · Redundant Connection](https://leetcode.com/problems/redundant-connection/) ⭐ — Medium

- **What it asks.** Given an undirected graph built from a tree plus one extra
  edge, return the edge whose removal leaves a tree.
- **Signal.** "One extra edge makes a cycle."
- **Approach.** Feed the edges to **Union-Find** in the order given.
  `union(nodeA, nodeB)` returns `true` while it genuinely merges two components.
  The first time it returns `false`, `nodeA` and `nodeB` already shared a root —
  meaning a path between them already existed — so this edge closes the cycle and
  is the redundant one. No cycle-finding DFS is needed; the `false` return *is*
  the cycle detector.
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

#### [261 · Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 ⭐ — Medium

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

#### [1135 · Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) 🔒 — Medium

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

#### [1168 · Optimize Water Distribution in a Village](https://leetcode.com/problems/optimize-water-distribution-in-a-village/) 🔒 — Hard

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

#### [1489 · Find Critical and Pseudo-Critical Edges in Minimum Spanning Tree](https://leetcode.com/problems/find-critical-and-pseudo-critical-edges-in-minimum-spanning-tree/) — Hard

- **What it asks.** Classify each edge of a weighted undirected graph as
  *critical* (present in every MST), *pseudo-critical* (present in some MST but
  not all), or neither.
- **Signal.** A question about MST **membership**, not MST weight.
- **Approach.** Turn both definitions into experiments against a baseline. Compute
  the MST weight `baseline` once. For an `edge`: re-run Kruskal with `edge`
  **forbidden** — if the total rises above `baseline`, or the graph no longer
  spans, then every MST needed `edge`, so it is critical. Otherwise re-run with
  `edge` **forced in** (union its endpoints and pre-add its weight) — if the total
  still equals `baseline`, some MST contains `edge`, so it is pseudo-critical.
  Anything else is in no MST.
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

#### [505 · The Maze II](https://leetcode.com/problems/the-maze-ii/) 🔒 — Medium

- **What it asks.** A ball rolls in a chosen direction until it hits a wall.
  Return the fewest cells travelled from start to destination.
- **Signal.** The mover cannot stop wherever it likes.
- **Approach.** Because the ball cannot halt mid-roll, individual cells are **not**
  the vertices — the **stopping points** are, and one edge is a whole roll whose
  weight is the number of cells it covered. Those weights differ, so BFS (which
  assumes equal costs) is wrong. They are all non-negative, so **Dijkstra** is
  right, relaxing normally with
  `dist[stop] = min(dist[stop], dist[node] + rollLength)`.
- **Complexity.** `O((V+E) log V)`.

#### [1334 · Find the City With the Smallest Number of Neighbors at a Threshold Distance](https://leetcode.com/problems/find-the-city-with-the-smallest-number-of-neighbors-at-a-threshold-distance/) — Medium

- **What it asks.** Given a weighted undirected graph and a distance threshold,
  return the city with the fewest other cities reachable within that threshold.
- **Signal.** *Every* city is a source, and `V` is small.
- **Approach.** The question is about all pairs, not one source, so running a
  Dijkstra per city is more machinery than the small `V` justifies.
  **Floyd–Warshall** (Robert Floyd and Stephen Warshall) fills the whole distance
  matrix with three loops and the intermediate (`via`) loop outermost, where each
  stage means "the vertices seen so far are allowed as stopovers". Then one
  `O(V²)` sweep counts, per city, how many entries in its row are `≤` the
  threshold. Template in [Floyd–Warshall](#floydwarshall).
- **Complexity.** `O(V³)` time, `O(V²)` space.
- **Watch out.** Keep the `via` loop outermost, guard against adding two "no route"
  sentinels, and apply whatever tie-break the statement specifies.

#### [1319 · Number of Operations to Make Network Connected](https://leetcode.com/problems/number-of-operations-to-make-network-connected/) — Medium

- **What it asks.** Given `n` computers and a list of cables, you may unplug any
  cable and replug it elsewhere. Return the fewest moves that connect every
  computer, or report that it cannot be done.
- **Signal.** "Rearrange existing connections", not "buy new ones".
- **Approach.** Two independent facts settle it. First, merging `components`
  separate pieces into one always takes exactly `components − 1` cables, because a
  single cable can join at most two of them. Second, a spare cable exists whenever
  some cable is **redundant** — which is exactly a `union` call that returned
  `false`. So run **Union-Find** over the cables, count the `components`, and
  answer `components − 1`; the job is possible only when you hold at least `n − 1`
  cables in total.
- **Complexity.** `O(E·α)` time, `O(V)` space.

#### [947 · Most Stones Removed with Same Row or Column](https://leetcode.com/problems/most-stones-removed-with-same-row-or-column/) — Medium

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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 127 | [Word Ladder](https://leetcode.com/problems/word-ladder/) | [AlgoMonster #127](https://algo.monster/liteproblems/127) | Hard | ⭐ Drill — unweighted shortest path via BFS over wildcard buckets |
| 207 | [Course Schedule](https://leetcode.com/problems/course-schedule/) | [AlgoMonster #207](https://algo.monster/liteproblems/207) | Medium | ⭐ Drill — Kahn's algorithm cycle detection on a dependency DAG |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | [AlgoMonster #210](https://algo.monster/liteproblems/210) | Medium | ⭐ Drill — topological order is the answer |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 | [AlgoMonster #261](https://algo.monster/liteproblems/261) | Medium | ⭐ Drill — `n−1` edges plus no failed Union-Find `union` |
| 310 | [Minimum Height Trees](https://leetcode.com/problems/minimum-height-trees/) | [AlgoMonster #310](https://algo.monster/liteproblems/310) | Medium | Drill — leaf peeling to the tree centre |
| 323 | [Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) 🔒 | [AlgoMonster #323](https://algo.monster/liteproblems/323) | Medium | Union-Find table / variant — `n − successful unions` |
| 329 | [Longest Increasing Path in a Matrix](https://leetcode.com/problems/longest-increasing-path-in-a-matrix/) | [AlgoMonster #329](https://algo.monster/liteproblems/329) | Hard | Topological-order DP example — longest path on an implicit DAG |
| 332 | [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | [AlgoMonster #332](https://algo.monster/liteproblems/332) | Hard | Eulerian-path template and drill — Hierholzer with min-heaps |
| 399 | [Evaluate Division](https://leetcode.com/problems/evaluate-division/) | [AlgoMonster #399](https://algo.monster/liteproblems/399) | Medium | ⭐ Drill — product of ratios along a path / weighted Union-Find |
| 505 | [The Maze II](https://leetcode.com/problems/the-maze-ii/) 🔒 | [AlgoMonster #505](https://algo.monster/liteproblems/505) | Medium | Drill — Dijkstra over stopping points with roll-length weights |
| 547 | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | [AlgoMonster #547](https://algo.monster/liteproblems/547) | Medium | ⭐ 🧩 Worked — Union-Find component counting |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | [AlgoMonster #684](https://algo.monster/liteproblems/684) | Medium | ⭐ Drill — first failed `union` closes the cycle |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | [AlgoMonster #721](https://algo.monster/liteproblems/721) | Medium | ⭐ Drill — Union-Find over shared emails |
| 743 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | [AlgoMonster #743](https://algo.monster/liteproblems/743) | Medium | ⭐ 🧩 Worked — single-source Dijkstra, answer is the max distance |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | [AlgoMonster #778](https://algo.monster/liteproblems/778) | Hard | ⭐ Drill — minimax path via `max`-relaxation Dijkstra or Union-Find |
| 787 | [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) | [AlgoMonster #787](https://algo.monster/liteproblems/787) | Medium | ⭐ 🧩 Worked — layered Bellman–Ford / state augmentation |
| 815 | [Bus Routes](https://leetcode.com/problems/bus-routes/) | [AlgoMonster #815](https://algo.monster/liteproblems/815) | Hard | Drill — BFS with routes as vertices |
| 947 | [Most Stones Removed with Same Row or Column](https://leetcode.com/problems/most-stones-removed-with-same-row-or-column/) | [AlgoMonster #947](https://algo.monster/liteproblems/947) | Medium | Drill — `n − components` via Union-Find |
| 990 | [Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) | [AlgoMonster #990](https://algo.monster/liteproblems/990) | Medium | Drill — union equalities, then check inequalities |
| 1102 | [Path With Maximum Minimum Value](https://leetcode.com/problems/path-with-maximum-minimum-value/) 🔒 | [AlgoMonster #1102](https://algo.monster/liteproblems/1102) | Medium | Variant of 1631 — maximin path with a max-heap |
| 1135 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) 🔒 | [AlgoMonster #1135](https://algo.monster/liteproblems/1135) | Medium | Drill — plain Kruskal on a sparse edge list |
| 1136 | [Parallel Courses](https://leetcode.com/problems/parallel-courses/) 🔒 | [AlgoMonster #1136](https://algo.monster/liteproblems/1136) | Medium | Topological-order DP example — longest path = semesters |
| 1168 | [Optimize Water Distribution in a Village](https://leetcode.com/problems/optimize-water-distribution-in-a-village/) 🔒 | [AlgoMonster #1168](https://algo.monster/liteproblems/1168) | Hard | Drill — virtual-node trick, then MST |
| 1192 | [Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/) | [AlgoMonster #1192](https://algo.monster/liteproblems/1192) | Hard | ⭐ 🧩 Worked — Tarjan low-link bridges with parent-edge IDs |
| 1319 | [Number of Operations to Make Network Connected](https://leetcode.com/problems/number-of-operations-to-make-network-connected/) | [AlgoMonster #1319](https://algo.monster/liteproblems/1319) | Medium | Drill — `components − 1` spare-cable count |
| 1334 | [Find the City With the Smallest Number of Neighbors at a Threshold Distance](https://leetcode.com/problems/find-the-city-with-the-smallest-number-of-neighbors-at-a-threshold-distance/) | [AlgoMonster #1334](https://algo.monster/liteproblems/1334) | Medium | Drill — Floyd–Warshall all-pairs, then threshold count |
| 1368 | [Minimum Cost to Make at Least One Valid Path in a Grid](https://leetcode.com/problems/minimum-cost-to-make-at-least-one-valid-path-in-a-grid/) | [AlgoMonster #1368](https://algo.monster/liteproblems/1368) | Hard | 0-1 BFS recognition example |
| 1489 | [Find Critical and Pseudo-Critical Edges in Minimum Spanning Tree](https://leetcode.com/problems/find-critical-and-pseudo-critical-edges-in-minimum-spanning-tree/) | [AlgoMonster #1489](https://algo.monster/liteproblems/1489) | Hard | Drill — forbid / force each edge and re-run Kruskal |
| 1514 | [Path with Maximum Probability](https://leetcode.com/problems/path-with-maximum-probability/) | [AlgoMonster #1514](https://algo.monster/liteproblems/1514) | Medium | ⭐ Drill + template — max-product Dijkstra with a max-heap |
| 1584 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | [AlgoMonster #1584](https://algo.monster/liteproblems/1584) | Medium | ⭐ 🧩 Worked — array Prim O(V²) on a dense implicit graph |
| 1631 | [Path With Minimum Effort](https://leetcode.com/problems/path-with-minimum-effort/) | [AlgoMonster #1631](https://algo.monster/liteproblems/1631) | Medium | ⭐ 🧩 Worked — minimax Dijkstra with `max` relaxation |
| 1928 | [Minimum Cost to Reach Destination in Time](https://leetcode.com/problems/minimum-cost-to-reach-destination-in-time/) | [AlgoMonster #1928](https://algo.monster/liteproblems/1928) | Hard | Variant of 787 — resource budget folded into the state |
| 2290 | [Minimum Obstacle Removal to Reach Corner](https://leetcode.com/problems/minimum-obstacle-removal-to-reach-corner/) | [AlgoMonster #2290](https://algo.monster/liteproblems/2290) | Hard | 0-1 BFS recognition example |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [13 · Graphs — Fundamentals](13-graphs-fundamentals.md) | [README](README.md) | [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) |

