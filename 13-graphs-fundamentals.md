# 13 · Graphs — Fundamentals

> **Most "hard" interview problems are graph problems wearing a costume.** A grid, a
> word list, a lock, a set of course prerequisites — all are graphs once you name the
> *nodes* and *edges*. This chapter gives you that x-ray vision, then the two engines
> (BFS and DFS) and the handful of algorithms — cycle detection, topological sort,
> connected components, bipartite check — that ride on top of them.

**In this chapter:**
[Vocabulary](#vocabulary) ·
[Representations](#representations) ·
[The implicit graph](#the-implicit-graph) ·
[Breadth-first search](#breadth-first-search-bfs) ·
[Depth-first search](#depth-first-search-dfs) ·
[Cycle detection](#cycle-detection) ·
[Topological sort](#topological-sort) ·
[Connected components](#connected-components) ·
[Bipartite check](#bipartite-check-and-graph-colouring) ·
[Grid traversal template](#the-grid-traversal-template) ·
[Problem set](#-problem-set--graphs)

---

## Vocabulary

A **graph** `G = (V, E)` is a set of **vertices** (nodes) `V` connected by **edges**
`E`. Precision here prevents whole classes of bugs.

| Term | Meaning |
|------|---------|
| **Directed** | Edges have a direction: `u → v` ≠ `v → u`. (Twitter "follows".) |
| **Undirected** | Edges are symmetric: `u — v` means both ways. (Facebook "friends".) |
| **Weighted** | Each edge carries a cost/length. Unweighted = every edge costs 1. |
| **Degree** | Number of edges at a vertex. Directed graphs split it into **in-degree** and **out-degree**. |
| **Path** | A sequence of vertices connected by edges. **Simple** = no repeated vertex. |
| **Cycle** | A path that returns to its start. A graph with no cycle is **acyclic**. |
| **Connected** | (Undirected) every vertex is reachable from every other. |
| **Connected component** | A maximal connected chunk of an undirected graph. |
| **Strongly connected** | (Directed) every vertex reaches every other *following edge directions*. |
| **DAG** | **Directed Acyclic Graph** — directed, no cycles. The shape that admits a [topological order](#topological-sort). |
| **Dense vs sparse** | Dense: `E ≈ V²` (near every pair connected). Sparse: `E ≈ V` (few edges). Drives the [representation](#representations) choice. |
| **Self-loop** | An edge from a vertex to itself. |
| **Multi-edge** | More than one edge between the same pair (a **multigraph**). |

### A tree is a special graph

From [ch.11](11-trees-and-bst.md#tree--acyclic-connected-graph): **a tree is a
connected, acyclic, undirected graph with exactly `V − 1` edges.** Any two of those
three properties imply the third. The key practical difference:

> ⚠️ **Rooted child-pointer trees do not need a `visited` set; general graphs almost
> always do.** A binary-tree node points only to its children, so traversal cannot
> follow an edge back to its parent. An **undirected tree stored as an adjacency
> list does point both ways**: pass `parent` into DFS or use `visited`, otherwise
> the traversal immediately walks back along the same edge. General graphs also
> have cycles and multiple paths, so forgetting this guard can loop forever.

```mermaid
graph LR
    subgraph "Undirected"
        A1((A)) --- B1((B))
        B1 --- C1((C))
        A1 --- C1
    end
    subgraph "Directed (a DAG)"
        A2((A)) --> B2((B))
        A2 --> C2((C))
        B2 --> C2
    end
```

---

## Representations

Three ways to store `E`. **Choosing right is a real interview signal** — it shows you
reason about density and access patterns.

### Adjacency list — the default

For each vertex, a list of its neighbours. Compact for **sparse** graphs (the common
case), and iterating a vertex's neighbours is optimal.

```kotlin
val adj = Array(n) { mutableListOf<Int>() }      // n vertices, each with a neighbour list
for ((u, v) in edges) {
    adj[u].add(v)
    adj[v].add(u)                                 // ← omit this line for a DIRECTED graph
}
```

For weighted graphs, store pairs: `Array(n) { mutableListOf<IntArray>() }` where each
neighbour is `intArrayOf(v, w)`.

### Adjacency matrix — for dense graphs & O(1) edge tests

An `n × n` grid. For an unweighted graph, a `BooleanArray` cleanly separates
edge/no-edge. For weighted graphs, use `INF` (or nullable entries) for no edge so
a legitimate zero-weight edge remains representable.

```kotlin
val hasEdge = Array(n) { BooleanArray(n) }
for ((u, v) in edges) {
    hasEdge[u][v] = true
    hasEdge[v][u] = true                         // omit for directed
}

val inf = Long.MAX_VALUE / 4
val weight = Array(n) { LongArray(n) { inf } }
for (u in 0 until n) weight[u][u] = 0L
// For each weighted edge (u, v, w): weight[u][v] = minOf(weight[u][v], w)
```

### Edge list — for Kruskal & pure edge iteration

Just the raw edges, `Array<IntArray>` of `(u, v)` or `(u, v, w)`. Minimal; you scan it
when the algorithm only cares about edges (e.g. **Kruskal's MST**, sorting edges by
weight — see [ch.14](14-graphs-advanced.md)).

### The complexity comparison

| Operation | Adjacency list | Adjacency matrix | Edge list |
|-----------|----------------|------------------|-----------|
| **Space** | `O(V + E)` | `O(V²)` | `O(E)` |
| **Is there an edge (u,v)?** | `O(deg u)` | **`O(1)`** | `O(E)` |
| **Iterate neighbours of u** | **`O(deg u)`** | `O(V)` | `O(E)` |
| **Add an edge** | `O(1)` | `O(1)` | `O(1)` |
| **Add a vertex** | `O(V)` with the shown fixed `Array`; amortised `O(1)` with a dynamic outer `MutableList` | `O(V²)` rebuild | `O(1)` |

### 🎯 The decision rule

- **Sparse graph** (`E = O(V)`, which covers *most* interview graphs including all
  grids) → **adjacency list**. It is the default; reach for it unless told otherwise.
- **Dense graph** (`E ≈ V²`) or you need **`O(1)` "does edge exist?"** or you're
  running **Floyd-Warshall** → **adjacency matrix**.
- Algorithm only **iterates all edges** (Kruskal, or a one-off) → **edge list**.

> 💡 A grid is an *implicit* adjacency list: each cell's "neighbours" are computed on
> the fly from the [direction arrays](#the-grid-traversal-template) — you never build
> `adj` at all.

### 🎯 Decode the question before choosing a graph engine

| Prompt shape | Input representation | Expected return | Constraints / guarantees to extract | Clue | Target complexity | Traversal / data structure that follows |
|--------------|----------------------|-----------------|-------------------------------------|------|-------------------|-----------------------------------------|
| shortest / fewest moves | adjacency list or implicit states | distance, path, or `-1` | unweighted? weights only `0/1`? one or many sources? | distance layers matter | `O(V+E)` | BFS; deque for 0-1 BFS; multi-source seeding |
| reachability / regions | edges, matrix, or grid | boolean, count, or labels | directed? disconnected? input mutable? recursion depth? | visit every reachable node once | `O(V+E)` or `O(rows·cols)` | DFS/BFS + visited; flood-fill for grids |
| prerequisites / dependencies | directed pairs | feasible boolean or valid order | edge direction? duplicate edges? cycle possible? | every edge imposes "before" | `O(V+E)` | Kahn in-degrees or 3-colour DFS |
| dynamic undirected connectivity | edge additions / queries | connected?, component count | online updates? removals absent? | traversal would repeat after each union | near `O(α(V))` per op | Union-Find |
| two groups with conflicts | undirected adjacency | boolean or two sets | graph may be disconnected/self-looped | neighbours must take opposite labels | `O(V+E)` | BFS/DFS 2-colouring |
| clone / memoised state graph | node reference with neighbours | new root / computed state | cycles? shared neighbours? identity matters? | revisit must reuse prior work | `O(V+E)` | DFS/BFS + map from original/state to result |

---

## The implicit graph

**This is the most important idea in the chapter.** Half of graph problems never say
"graph". They give you a grid, a set of words, a puzzle, a lock — and the entire
solution is *recognising the hidden graph*. Once you can articulate **what a node is**
and **what an edge is**, BFS and DFS apply mechanically.

| Problem surface | A **node** is… | An **edge** is… |
|-----------------|----------------|-----------------|
| Grid / maze (LC 200, 994) | a cell `(r, c)` | a step to a 4- (or 8-) neighbour |
| Word ladder (LC 127) | a word | a **one-letter change** to another dictionary word |
| Open the Lock (LC 752) | a 4-digit state `"0000"` | turning one wheel `±1` |
| Sliding Puzzle (LC 773) | a board configuration | one legal tile slide |
| Keys and doors (LC 864) | `(r, c, keyBitmask)` | a move that may pick up a key |
| Water jug (LC 365) | `(jug1, jug2)` amounts | a fill / empty / pour operation |
| Gene mutation (LC 433) | an 8-char gene string | a single valid base change |
| Any state machine | a state | a valid transition |

```mermaid
flowchart LR
    subgraph "the grid you see"
        G["cells in a matrix"]
    end
    subgraph "the graph it IS"
        N["node = (row, col)"] -->|"edge"| M["4 neighbours: up/down/left/right"]
    end
    G --> N
```

> 💡 **The reframing is the whole trick.** "Fewest moves to unlock" → *shortest path
> on the state graph* → BFS. "Can this configuration reach that one?" → *connectivity*
> → DFS/BFS. Say out loud: *"Nodes are X, edges are Y,"* and the algorithm chooses
> itself. When the graph is huge or infinite, you **generate neighbours on demand**
> instead of materialising `adj`.

---

## Breadth-first search (BFS)

BFS explores the graph in **rings of increasing distance** from the source: all
vertices at distance 1, then all at distance 2, and so on. It uses a **FIFO queue**.

### 🌍 Real-world analogy

Drop a stone in a pond. The ripple reaches every point 1 metre away before any point
2 metres away. BFS is that ripple — it cannot reach a far node before a near one.

### 🧠 Why BFS finds shortest paths on unweighted graphs

**The invariant:** BFS dequeues vertices in **non-decreasing order of their true
distance from the source**, and assigns each `dist[v]` its correct shortest distance.
Proof by induction on the distance layer `d`:

- **Base (`d = 0`):** only the source, `dist[s] = 0`. Correct.
- **Inductive step:** assume every vertex at distance `≤ d` was enqueued with the
  correct `dist` and *before* any vertex at distance `d + 1`. Take any `w` with true
  distance `d + 1`. It has a neighbour `u` at distance `d` lying on a shortest path.
  All distance-`d` vertices are in the queue (hypothesis), and when `u` is dequeued it
  labels `w` with `dist[u] + 1 = d + 1` (if not already labelled). `w` cannot have
  been given anything smaller earlier, because a smaller label would require a
  neighbour at distance `< d`, contradicting `d(s, w) = d + 1`. The **FIFO** order
  guarantees all distance-`d` vertices are dequeued before any distance-`(d+1)` one. ∎

Weights break this: a 1-edge "shortcut" of weight 10 should lose to a 3-edge path of
weight 3, but BFS counts *edges*, not weight. **Weighted shortest paths need
[Dijkstra](14-graphs-advanced.md).**

For `A—B`, `A—C`, `B—D`, `C—E`, the queue evolves by complete distance layers:

```mermaid
flowchart LR
    Q0["queue [A]; dist 0"] -->|"pop A; add B,C"| Q1["queue [B,C]; dist 1"]
    Q1 -->|"pop B; add D"| Q2["queue [C,D]"]
    Q2 -->|"pop C; add E"| Q3["queue [D,E]; dist 2"]
    Q3 -->|"finish layer"| Q4["visited A,B,C,D,E"]
```

```kotlin
fun bfs(adj: Array<MutableList<Int>>, start: Int): IntArray {
    val n = adj.size
    val dist = IntArray(n) { -1 }                 // -1 = unvisited
    val q = ArrayDeque<Int>()
    dist[start] = 0
    q.addLast(start)
    while (q.isNotEmpty()) {
        val u = q.removeFirst()                   // FIFO: front of the queue
        for (v in adj[u]) {
            if (dist[v] == -1) {                  // first time we reach v = shortest
                dist[v] = dist[u] + 1
                q.addLast(v)                      // ← mark visited HERE, on ENQUEUE
            }
        }
    }
    return dist
}
```

### Step-by-step BFS walkthrough

Use the unweighted graph `A—B`, `A—C`, `B—D`, `C—E`, starting at `A`.

**Expected output:** visit by distance layers: `A`, then `B,C`, then `D,E`.
The distance map is `{A=0, B=1, C=1, D=2, E=2}`.

| Step | Remove from front | Newly discovered | Queue after step | Known distances |
|---|---|---|---|---|
| Start | — | `A` | `[A]` | `A=0` |
| 1 | `A` | `B, C` | `[B,C]` | `B=1, C=1` |
| 2 | `B` | `D` | `[C,D]` | `D=2` |
| 3 | `C` | `E` | `[D,E]` | `E=2` |
| 4 | `D` | none | `[E]` | unchanged |
| 5 | `E` | none | `[]` | complete |

**Code walkthrough:** `dist[start] = 0` both records the source distance and marks
it visited. Each loop removes the oldest waiting node. An unvisited neighbour gets
`dist[u] + 1` and is marked **before** it enters the queue. Because FIFO finishes
the whole current layer before the next one, the first assigned distance is the
shortest possible distance.

### ⚠ Mark visited on enqueue, not on dequeue

If you set `visited` only when you *dequeue*, the same vertex can be enqueued many
times (by each of its neighbours) before it is first processed. That bloats the queue
— up to `O(E)` copies — causing **duplicate work and TLE**, and can corrupt distances.
**Mark the moment you push.** This one-line discipline is the most common BFS bug.

### Multi-source BFS

When several starting points spread simultaneously (fire from many burning cells,
distance to the *nearest* gate), **seed the queue with *all* sources at distance 0**
and run one ordinary BFS.

### 🧠 Why it's correct — the super-source

Imagine a virtual **super-source** `S*` joined to every real source by one ordinary
unit edge. BFS from `S*` gives every real distance one extra step. Seeding all real
sources directly at distance 0 is equivalent to skipping that first layer and
subtracting the extra step. This is only a proof device—the implementation needs no
zero-weight edges and remains ordinary BFS.

```kotlin
// Rotting Oranges (LC 994): every rotten cell spreads at once.
fun orangesRotting(grid: Array<IntArray>): Int {
    val rows = grid.size; val cols = grid[0].size
    val q = ArrayDeque<IntArray>()
    var fresh = 0
    for (r in 0 until rows) for (c in 0 until cols) {
        if (grid[r][c] == 2) q.addLast(intArrayOf(r, c))   // ALL sources seeded at t=0
        else if (grid[r][c] == 1) fresh++
    }
    if (fresh == 0) return 0
    val dirs = arrayOf(intArrayOf(1,0), intArrayOf(-1,0), intArrayOf(0,1), intArrayOf(0,-1))
    var minutes = 0
    while (q.isNotEmpty() && fresh > 0) {
        repeat(q.size) {                           // one level = one minute
            val (r, c) = q.removeFirst()
            for (d in dirs) {
                val nr = r + d[0]; val nc = c + d[1]
                if (nr in 0 until rows && nc in 0 until cols && grid[nr][nc] == 1) {
                    grid[nr][nc] = 2               // rot it (mark visited in place)
                    fresh--
                    q.addLast(intArrayOf(nr, nc))
                }
            }
        }
        minutes++
    }
    return if (fresh == 0) minutes else -1         // leftover fresh = unreachable
}
```

Same skeleton solves **01 Matrix** (542 — distance to nearest 0) and **Walls and
Gates** (286 — distance to nearest gate).

### 0-1 BFS

If edges weigh only **0 or 1**, you don't need Dijkstra's heap. Use a **deque**: push
0-weight moves to the **front**, 1-weight moves to the **back**. This keeps the deque
in non-decreasing distance order, giving `O(V + E)`:

```kotlin
val dq = ArrayDeque<Int>()
dist[start] = 0
dq.addFirst(start)
while (dq.isNotEmpty()) {
    val u = dq.removeFirst()
    for ((v, w) in adj[u]) {                       // w is 0 or 1
        if (dist[u] + w < dist[v]) {
            dist[v] = dist[u] + w
            if (w == 0) dq.addFirst(v) else dq.addLast(v)   // 0 → front, 1 → back
        }
    }
}
```

Example: `A→B (1)`, `A→C (0)`, `C→B (0)`.

| Pop | Relaxation | Deque | Best distances |
|-----|------------|-------|----------------|
| A | B gets 1 to back; C gets 0 to front | `[C,B]` | `A=0, B=1, C=0` |
| C | B improves to 0 and goes to front | `[B,B]` | `A=0, B=0, C=0` |
| B | no improvement | stale duplicate may remain | final `B=0` |

Initialise all distances to a large value, and use the **relaxation check**
`newDist < dist[v]`; a plain visited boolean is not enough because a later 0-edge
can improve a node. Duplicate deque entries are safe but may do extra work.

It's the conceptual midpoint between BFS and [Dijkstra](14-graphs-advanced.md).

### 🎯 How to recognise BFS

"**Shortest / fewest** steps/moves/transformations", "minimum number of…", "nearest",
"level by level", or an *unweighted* graph where you need distance. If the graph is
**weighted**, it's Dijkstra, not BFS.

---

## Depth-first search (DFS)

DFS plunges as **deep as possible** along one path before backtracking. It's the
natural fit for connectivity, cycle detection, topological sort on directed DAGs,
and anything recursive on graph structure. Implement it recursively or with an
explicit stack.

```kotlin
// Recursive — clean, but risks stack overflow on deep graphs (see the warning).
fun dfs(u: Int, adj: Array<MutableList<Int>>, visited: BooleanArray) {
    visited[u] = true
    for (v in adj[u]) if (!visited[v]) dfs(v, adj, visited)
}

// Explicit stack — reverse-push neighbours to match recursive adjacency order.
fun dfsIterative(start: Int, adj: Array<MutableList<Int>>) {
    val visited = BooleanArray(adj.size)
    val stack = ArrayDeque<Int>()
    stack.addLast(start)
    while (stack.isNotEmpty()) {
        val u = stack.removeLast()                 // LIFO
        if (visited[u]) continue                   // may be pushed by several neighbours
        visited[u] = true
        for (i in adj[u].lastIndex downTo 0) {      // reverse because the last push pops first
            val v = adj[u][i]
            if (!visited[v]) stack.addLast(v)
        }
    }
}
```

### Step-by-step DFS walkthrough

Use the same graph and assume each adjacency list is read alphabetically:
`A:[B,C]`, `B:[A,D]`, `C:[A,E]`.

**Expected output:** recursive DFS from `A` visits `A, B, D, C, E`. A different
neighbour order can produce a different valid DFS order; reachability is the same.

| Step | Current call | What happens next | Visited |
|---|---|---|---|
| 1 | `dfs(A)` | mark A; first unvisited neighbour is B | `{A}` |
| 2 | `dfs(B)` | A is already visited; recurse to D | `{A,B}` |
| 3 | `dfs(D)` | no unvisited neighbour; return to B, then A | `{A,B,D}` |
| 4 | back at `dfs(A)` | B is complete; recurse to C | `{A,B,D,C}` |
| 5 | `dfs(C)` | A is visited; recurse to E | `{A,B,D,C,E}` |
| 6 | `dfs(E)` | no unvisited neighbour; unwind all calls | complete |

```mermaid
flowchart LR
    A["enter A"] --> B["enter B"] --> D["enter D"]
    D --> RB["return to B"] --> RA["return to A"]
    RA --> C["enter C"] --> E["enter E"] --> Done["return; complete"]
```

**How the recursive code maps to the trace:** marking `visited[u]` happens on
entry, the `for` loop chooses one unvisited neighbour, and the recursive call
pauses the current node until that neighbour's whole branch is complete. The
iterative version stores those paused nodes in an explicit LIFO stack instead of
the JVM call stack. Because a stack reverses insertion order, the iterative code
pushes neighbours **right-to-left**. For `A:[B,C]`, it pushes `C` and then `B`, so
`B` pops first and the shown order remains `A,B,D,C,E`. If you push `B` then `C`,
the iterative order is instead `A,C,E,B,D`—still valid DFS, but not the recursive
order for that adjacency list.

**BFS vs DFS on this example:** both take `O(V+E)`. BFS is the right choice if the
question asks for the fewest edges from `A`; DFS is often simpler for marking a
component, detecting cycles, or computing values while returning from children.

### The three colours

For richer analyses, track each vertex in one of **three states** rather than a plain
boolean:

- ⚪ **White** — undiscovered.
- 🔘 **Grey** — discovered and **on the current DFS path** (in the recursion stack).
- ⚫ **Black** — fully explored (all descendants finished).

```mermaid
stateDiagram-v2
    [*] --> White
    White --> Grey: discover (enter DFS)
    Grey --> Black: finish (all children done)
    Grey --> Grey: encountering a GREY node = back edge = cycle
```

> 💡 In a **directed** graph, hitting a **grey** neighbour means you found a **back
> edge** to an ancestor still on the stack → a **cycle**. This is the cleanest
> directed-cycle test (see [cycle detection](#cycle-detection)).

### Entry / exit times

Stamp each vertex with a **discovery time** `tin[u]` (when it turns grey) and a
**finish time** `tout[u]` (when it turns black) using a global counter. These bracket
the subtree: `u` is an ancestor of `v` iff `tin[u] < tin[v] ≤ tout[v] < tout[u]`.
Entry/exit times power the [topological sort](#topological-sort) finish-order argument,
bridge/articulation-point algorithms, and Euler tours (see
[ch.20](20-advanced-data-structures.md)).

### ⚠ Stack-depth danger on large graphs

Recursive DFS on a `10⁵`-vertex **path** graph recurses `10⁵` deep and **overflows the
JVM call stack** (default ≈ 512 KB → on the order of `10⁴`–`10⁵` frames, and you can't
rely on the higher end). Two fixes:

- **Explicit stack** (the iterative form above) — the traversal lives on the heap.
- **A worker thread with a big stack:**

```kotlin
Thread(null, { runDfs() }, "dfs", 1L shl 26).apply { start(); join() }   // 64 MB stack
```

Mention this trade-off proactively when the constraints show `n ≥ 10⁵` — interviewers
notice.

### BFS vs DFS vs topological sort vs Union-Find

These tools overlap on some yes/no questions, but their outputs and operating models
differ:

| Tool | Preserves | Best for | Can return | Poor fit |
|------|-----------|----------|------------|----------|
| **BFS** | non-decreasing unweighted distance | shortest steps, levels, multi-source spread | distances, parents, reachability | arbitrary positive weights |
| **DFS** | ancestor path and finish order | components, cycle reasoning, path enumeration | reachability, subtree aggregates, entry/exit times | guaranteed shortest unweighted path when early-stopping |
| **Topological sort** | every directed dependency before its consumer | DAG feasibility and scheduling | valid order or cycle failure | undirected graphs; shortest paths |
| **Union-Find** | partition into undirected components | repeated edge additions, redundant-edge detection | same-set queries, component count | path reconstruction, direction, deletions, distances |

For one static undirected connectivity query, DFS/BFS is simplest. For thousands of
interleaved edge additions and connectivity queries, Union-Find avoids retraversing
the graph. For dependency order, plain BFS is insufficient—the in-degree state is
what turns it into Kahn's topological algorithm.

---

## Cycle detection

Directed and undirected graphs need **different** cycle tests. Mixing them up is a
classic mistake.

### Directed — grey-node back edge

A directed graph has a cycle iff DFS ever reaches a **grey** (on-stack) vertex.

```kotlin
fun hasCycleDirected(n: Int, adj: Array<MutableList<Int>>): Boolean {
    val color = IntArray(n)                         // 0 white, 1 grey, 2 black
    fun dfs(u: Int): Boolean {
        color[u] = 1                                // grey: entering, on the path
        for (v in adj[u]) {
            if (color[v] == 1) return true          // back edge to an ancestor → cycle
            if (color[v] == 0 && dfs(v)) return true
        }
        color[u] = 2                                // black: fully explored
        return false
    }
    for (u in 0 until n) if (color[u] == 0 && dfs(u)) return true
    return false
}
```

Tiny trace for `A → B → C → A`:

| Event | Colours after event | Meaning |
|-------|---------------------|---------|
| enter A | `A=grey` | A is on the active DFS path |
| enter B | `A=grey, B=grey` | continue deeper |
| enter C | `A=grey, B=grey, C=grey` | continue deeper |
| inspect `C → A` | A is still grey | back edge to an ancestor → directed cycle |

> ⚠️ A plain boolean `visited` is **not enough** for directed cycles. Reaching an
> already-visited *black* node is fine (it's a finished branch, e.g. a diamond
> `A→B, A→C, B→D, C→D`); only a *grey* node — one still on the current stack — is a
> genuine cycle. You must distinguish "done" from "in progress".

### Undirected — visited neighbour that isn't the parent

In an undirected graph every edge points both ways, so the edge you *arrived* on would
falsely look like a back edge. The fix: ignore the **parent** you came from; a visited
neighbour that is *not* the parent means a real cycle.

```kotlin
fun hasCycleUndirected(n: Int, adj: Array<MutableList<Int>>): Boolean {
    val visited = BooleanArray(n)
    fun dfs(u: Int, parent: Int): Boolean {
        visited[u] = true
        for (v in adj[u]) {
            if (!visited[v]) { if (dfs(v, u)) return true }
            else if (v != parent) return true       // visited & not the parent → cycle
        }
        return false
    }
    for (u in 0 until n) if (!visited[u] && dfs(u, -1)) return true
    return false
}
```

Tiny trace for the undirected triangle `0—1—2—0`:

| At node | Parent | Neighbour inspected | Decision |
|---------|--------|---------------------|----------|
| 0 | `-1` | 1 unvisited | recurse to 1 |
| 1 | 0 | 0 visited | ignore: it is the arrival edge |
| 1 | 0 | 2 unvisited | recurse to 2 |
| 2 | 1 | 0 visited | `0 != parent` → undirected cycle |

> ⚠️ With **multi-edges**, the `v != parent` shortcut mis-fires (two parallel edges to
> the parent *are* a cycle) — track the edge id instead of the parent vertex.
> **Union-find** ([ch.20](20-advanced-data-structures.md)) is another clean undirected
> cycle test: if an edge joins two vertices already in the same set, it closes a cycle.

**Kahn's algorithm is another cycle test only for directed graphs:** a directed graph
is acyclic iff Kahn can emit all `V` vertices. Do **not** run Kahn on an undirected
adjacency list—every ordinary undirected edge contributes in-degree at both ends, so
even a two-node tree would incorrectly look blocked. Use parent-aware DFS/BFS or
Union-Find for undirected cycles.

---

## Topological sort

> **Scope: directed graphs only.** Topological order and Kahn's in-degree algorithm
> do not apply to undirected graphs.

A **topological order** of a directed graph is a linear ordering of vertices such that
**every edge `u → v` has `u` before `v`**. Think "valid order to take courses given
prerequisites", "build order given dependencies".

> **Theorem: a topological order exists iff the graph is a DAG (has no cycle).** A
> cycle `a → b → … → a` is unorderable (each demands the other first). Conversely,
> every DAG has one, because a DAG always has a vertex with **in-degree 0** (a
> source) — place it, remove it, and the rest is still a DAG; repeat.

Two standard algorithms.

### Kahn's algorithm (BFS on in-degrees)

For a **directed** graph, repeatedly emit a vertex whose in-degree has dropped to 0,
decrementing its outgoing neighbours. If you can't emit all `V`, a directed cycle
remains.

```kotlin
fun topoSort(n: Int, adj: Array<MutableList<Int>>): IntArray {
    val indeg = IntArray(n)
    for (u in 0 until n) for (v in adj[u]) indeg[v]++
    val q = ArrayDeque<Int>()
    for (u in 0 until n) if (indeg[u] == 0) q.addLast(u)   // all sources
    val order = IntArray(n); var idx = 0
    while (q.isNotEmpty()) {
        val u = q.removeFirst()
        order[idx++] = u
        for (v in adj[u]) if (--indeg[v] == 0) q.addLast(v)   // v becomes a source
    }
    return if (idx == n) order else IntArray(0)   // idx < n ⇒ leftover cycle ⇒ no order
}
```

Example directed DAG: `A→C`, `B→C`, `C→D`.

| Step | Zero-in-degree queue | Emit | In-degree change | Order |
|------|----------------------|------|------------------|-------|
| seed | `[A,B]` | — | `C=2, D=1` | `[]` |
| 1 | `[B]` | A | `C: 2→1` | `[A]` |
| 2 | `[C]` | B | `C: 1→0` | `[A,B]` |
| 3 | `[D]` | C | `D: 1→0` | `[A,B,C]` |
| 4 | `[]` | D | — | `[A,B,C,D]` |

For `A→B→C→A`, every vertex starts with in-degree 1, so the queue is empty and
`idx=0<V`: return failure. **Cost:** `O(V+E)` time and `O(V)` extra space. DFS
topological sort is the main alternative; a min-heap instead of the queue gives the
lexicographically smallest available order at `O(V log V + E)`.

> 💡 **Lexicographically smallest** topo order: swap the `ArrayDeque` for a
> **`PriorityQueue<Int>()`** (min-heap) so you always emit the smallest available
> source. Cost rises to `O(V log V + E)`.

### DFS post-order reversal

Run DFS; when a vertex **finishes** (turns black, all descendants done), prepend it.
The **reverse of finish order** is a topological order—but only if no edge reaches a
grey vertex. The three-colour version below reports failure instead of returning a
plausible-looking order for a cyclic graph.

```kotlin
fun topoSortDFS(n: Int, adj: Array<MutableList<Int>>): IntArray {
    val color = IntArray(n)                         // 0 white, 1 grey, 2 black
    val order = IntArray(n)
    var idx = n - 1                                 // fill from the back = reverse finish
    fun dfs(u: Int): Boolean {
        color[u] = 1
        for (v in adj[u]) {
            if (color[v] == 1) return false         // back edge → cycle → no topo order
            if (color[v] == 0 && !dfs(v)) return false
        }
        color[u] = 2
        order[idx--] = u                            // record on FINISH
        return true
    }
    for (u in 0 until n) {
        if (color[u] == 0 && !dfs(u)) return IntArray(0)
    }
    return order
}
```

On `A→B→C`, DFS finishes `C`, then `B`, then `A`; filling from the back returns
`[A,B,C]`. On `A→B→C→A`, the edge `C→A` sees `A=grey`, so the function returns an
empty array. **Pitfall:** a boolean `visited` version cannot distinguish that back
edge from a harmless edge to a fully finished node.

### 🧠 Why reverse post-order is a valid topological order

Consider any edge `u → v`. When DFS explores `u`, either `v` is undiscovered — then
DFS recurses into `v` and **finishes `v` before returning to finish `u`** — or `v` is
already finished. Either way, in a DAG (no back edges to grey nodes), **`v` finishes
before `u`**: `tout[v] < tout[u]`. So in *decreasing* finish order, `u` precedes `v` —
for **every** edge. That is exactly the definition of a topological order. ∎ If the
graph has a cycle, the three-colour DFS hits a grey node and rejects before returning
an order.

**Course Schedule** (LC 207) is "is it a DAG?" (cycle detection); **Course Schedule
II** (LC 210) is "give a valid order" (topo sort). Both are Kahn's verbatim.

---

## Connected components

A **connected component** is a maximal set of mutually reachable vertices in an
undirected graph. Counting them, or labelling each vertex's component, is a bread-and-
butter DFS/BFS: **start a fresh traversal from every unvisited vertex; each new start
is a new component.**

```kotlin
fun countComponents(n: Int, edges: Array<IntArray>): Int {
    val adj = Array(n) { mutableListOf<Int>() }
    for ((u, v) in edges) { adj[u].add(v); adj[v].add(u) }
    val visited = BooleanArray(n)
    fun dfs(u: Int) { visited[u] = true; for (v in adj[u]) if (!visited[v]) dfs(v) }
    var components = 0
    for (u in 0 until n) if (!visited[u]) { components++; dfs(u) }   // new start = new component
    return components
}
```

> 💡 For **incremental** connectivity ("after adding this edge, how many components?"),
> DFS re-runs are wasteful — use **Union-Find (DSU)**, which merges in near-`O(1)`
> amortised. It's the right tool for *Number of Provinces* (547), *Redundant
> Connection* (684), and *Accounts Merge* (721). Full treatment in
> [ch.20 · Advanced data structures](20-advanced-data-structures.md).

Component reasoning drives a family of grid and graph problems:

- **Number of Islands** (200), **Max Area of Island** (695) — components of `1`-cells.
- **Number of Provinces** (547) — components in a friendship matrix.
- **Surrounded Regions** (130) — components of `O` **not** touching the border get
  flipped (start from the border, mark survivors).
- **Graph Valid Tree** (LC 261) — `n` vertices form a tree iff there are **exactly
  `n − 1` edges** *and* the graph is **connected** (one component). The edge count
  rules out extra cycles; connectivity rules out a forest. Check both.

---

## Bipartite check and graph colouring

A graph is **bipartite** if its vertices split into **two groups** with **no edge
inside a group** — every edge crosses between them. Equivalently, it's **2-colourable**.

### 🧠 Why bipartite ⟺ no odd cycle

Try to 2-colour with BFS/DFS: colour the start `0`, and every neighbour the opposite
colour. A conflict — an edge whose endpoints want the **same** colour — happens iff
some cycle has **odd length** (walking an odd cycle, the colour you're forced into
clashes when you return to the start). So **bipartite ⟺ no odd-length cycle**, and one
traversal both tests it and produces the 2-colouring.

```mermaid
flowchart LR
    A(("A · 0")) --- B(("B · 1"))
    B --- C(("C · 0"))
    C --- D(("D · 1"))
    D --- A
    A -. "same colour on an edge = NOT bipartite" .- C
```

```kotlin
fun isBipartite(graph: Array<IntArray>): Boolean {
    val n = graph.size
    val color = IntArray(n) { -1 }                  // -1 uncoloured; 0 / 1 the two sides
    for (start in 0 until n) {
        if (color[start] != -1) continue            // handle every component
        color[start] = 0
        val q = ArrayDeque<Int>()
        q.addLast(start)
        while (q.isNotEmpty()) {
            val u = q.removeFirst()
            for (v in graph[u]) {
                if (color[v] == -1) {
                    color[v] = color[u] xor 1        // flip 0↔1
                    q.addLast(v)
                } else if (color[v] == color[u]) {
                    return false                     // edge inside a colour class → fail
                }
            }
        }
    }
    return true
}
```

- **⏱️ Complexity:** `O(V + E)`. **The loop over `start` matters** — a disconnected
  graph needs every component checked.
- **Problems:** *Is Graph Bipartite?* (785), *Possible Bipartition* (886 — "split
  people so enemies differ" is literally bipartiteness).

---

## The grid traversal template

Grids are the most common implicit graph, so bank a reusable template. The **direction
arrays** encode the edges; you compute neighbours instead of storing an `adj`.

```kotlin
val dirs4 = arrayOf(                                // 4-neighbour (orthogonal)
    intArrayOf(-1, 0), intArrayOf(1, 0), intArrayOf(0, -1), intArrayOf(0, 1)
)
val dirs8 = arrayOf(                                // 8-neighbour (adds diagonals)
    intArrayOf(-1,-1), intArrayOf(-1,0), intArrayOf(-1,1),
    intArrayOf( 0,-1),                   intArrayOf( 0,1),
    intArrayOf( 1,-1), intArrayOf( 1,0), intArrayOf( 1,1)
)

fun traverse(grid: Array<IntArray>, sr: Int, sc: Int) {
    val rows = grid.size; val cols = grid[0].size
    fun dfs(r: Int, c: Int) {
        if (r !in 0 until rows || c !in 0 until cols) return   // bounds check FIRST
        if (grid[r][c] != 1) return                            // wall / already visited
        grid[r][c] = -1                                        // mark visited IN PLACE
        for (d in dirs4) dfs(r + d[0], c + d[1])
    }
    dfs(sr, sc)
}
```

### ⚠ In-place marking vs a separate `visited` array

| | In-place (`grid[r][c] = -1`) | Separate `BooleanArray` |
|--|------------------------------|--------------------------|
| Extra space | `O(1)` | `O(rows·cols)` |
| Speed | Slightly faster | Slightly slower |
| **Mutates the input** | **Yes** ⚠️ | No |

In-place is the interview default (say *"I'll sink visited cells; I can restore them if
the caller needs the grid intact"*). Use a separate array when the grid is `val`,
shared, or must be preserved. **Order matters:** bounds-check *before* indexing, or you
throw `IndexOutOfBounds`.

### 8-direction and bidirectional variants

*Shortest Path in Binary Matrix* (1091) uses `dirs8` with BFS. Long word/state searches
use **bidirectional BFS** (next section's *Word Ladder*).

### Beginner contracts for the named graph algorithms

| Algorithm | What / when | Core steps and why | Tiny example | Complexity | Alternative / pitfall |
|-----------|-------------|--------------------|--------------|------------|-----------------------|
| BFS | Shortest edge count in an unweighted graph | Queue source; mark on enqueue; expand FIFO layers | `A—B—C` gives distances `0,1,2` | `O(V+E)` | DFS reaches nodes but does not guarantee first path is shortest |
| Multi-source BFS | Nearest source or simultaneous spread | Put every source at distance 0; run one BFS | two fires spread in the same minute | `O(V+E)` | Running one BFS per source repeats work |
| 0-1 BFS | Shortest path when weights are only 0 or 1 | Relax edges; push weight 0 to deque front, weight 1 to back | costs `0,1` stay distance-ordered | `O(V+E)` | Ordinary BFS ignores weights; Dijkstra handles general non-negative weights |
| Bidirectional BFS | Shortest path when start and target are known and branching is large | Grow the smaller frontier from both ends; stop when they meet | Word Ladder searches from `hit` and `cog` | roughly `O(b^(d/2))` states per side | Harder path reconstruction; use ordinary BFS when the state space is small |
| Recursive DFS | Reachability, components, return-time work | Mark on entry; fully explore one neighbour before the next | `A:[B,C]` visits B's branch first | `O(V+E)`, `O(V)` stack worst case | Deep paths overflow the JVM stack |
| Iterative DFS | DFS without recursion risk | Pop LIFO; reverse-push neighbours if matching recursive order matters | push C then B so B pops first | `O(V+E)`, `O(V)` space | Forward pushes reverse visible order; mark/skip duplicates consistently |
| Directed cycle DFS | Detect a back edge on the active path | White→grey on entry, grey→black on finish; grey neighbour means cycle | `A→B→A` fails | `O(V+E)` | Boolean visited cannot separate active from finished |
| Undirected cycle DFS | Detect a visited neighbour other than the arrival edge | Carry parent; ignore it; any other visited neighbour closes a cycle | triangle fails at `2—0` | `O(V+E)` | Parallel edges require edge IDs, not only parent vertex |
| Kahn topological sort | Order a **directed** DAG or detect directed cycle | Count in-degrees; queue zeros; emit and decrement outgoing edges | `A→C, B→C` emits A/B before C | `O(V+E)` | Never use on undirected graphs; min-heap gives smallest valid order |
| DFS topological sort | Directed DAG order from finish times | Three-colour DFS; fail on grey edge; write node on finish | `A→B→C` finishes C,B,A, returns A,B,C | `O(V+E)` | Boolean-only code can return nonsense on a cycle |
| Components | Count disconnected undirected groups | Start DFS/BFS at every unvisited vertex; each start adds one | edges `{0—1}` plus node 2 → two | `O(V+E)` | Union-Find is better for many online edge additions |
| Bipartite colouring | Split an undirected graph into two opposing sides | Colour each component; every edge must join opposite colours | even cycle passes; triangle fails | `O(V+E)` | Do not forget disconnected components or self-loops |
| Grid flood-fill | Treat cells as implicit graph nodes | Bounds-check; test cell; mark before exploring directions | one land region is sunk once | `O(rows·cols)` | In-place marking mutates input; recursive flood can overflow |

---

## 📋 Problem set — graphs

Easy → hard; ⭐ = must-do. Six worked in full; the rest as compact triggers.

### 🧩 Worked: 1. Number of Islands — LC 200 ⭐

🔗 **[LeetCode 200 · Number of Islands](https://leetcode.com/problems/number-of-islands/)** — *Medium*

**Medium.** The canonical grid-as-graph problem; expect it at Amazon/Microsoft.

- **Restate:** count connected groups of `'1'` (land) cells in a grid, 4-directionally.
- **Example / expected output:** `[[1,1,0],[1,0,0],[0,0,1]]` → `2`.
- **Extracted contract:** adjacency is orthogonal, not diagonal; the grid may be
  mutated only if the caller permits it; this platform guarantees positive dimensions.
- **Extracted clues:** "count regions / islands / groups" in a grid.
- **Brute force:** there isn't a meaningfully worse one — you must visit each cell; the
  question is just *not double-counting a single island*.
- **Key insight:** each unvisited land cell starts **one** island; a DFS/BFS "floods"
  the whole island, marking it so it's never recounted.
- **Alternatives / trade-offs:** BFS avoids recursion overflow; a separate visited
  matrix preserves input at `O(rows·cols)` space; Union-Find is useful if land cells
  are added online but is overkill for one static count.
- **Correctness invariant:** before the scan advances past a cell, every land cell in
  any previously discovered component has been marked water; therefore each
  component triggers exactly one `count++`.

```kotlin
fun numIslands(grid: Array<CharArray>): Int {
    val rows = grid.size; val cols = grid[0].size
    var count = 0
    fun sink(r: Int, c: Int) {
        if (r !in 0 until rows || c !in 0 until cols || grid[r][c] != '1') return
        grid[r][c] = '0'                            // sink: mark visited in place
        sink(r-1, c); sink(r+1, c); sink(r, c-1); sink(r, c+1)
    }
    for (r in 0 until rows) for (c in 0 until cols) {
        if (grid[r][c] == '1') { count++; sink(r, c) }   // new island
    }
    return count
}
```

- **Code walkthrough:** scan row-major; on unmarked land, increment once and call
  `sink`; `sink` rejects invalid/water cells, marks the current cell before recursing,
  then explores its four graph neighbours.
- **Dry run** on
  `[["1","1","0"],["1","0","0"],["0","0","1"]]`:

| Scan cell | value | action | count |
|-----------|-------|--------|-------|
| (0,0) | 1 | new island → sink (0,0),(0,1),(1,0) | 1 |
| (0,1)…(1,1) | 0 now | skip | 1 |
| (2,2) | 1 | new island → sink (2,2) | 2 |

  Answer **2**. ✓

- **Complexity:** `O(rows · cols)` time (each cell visited O(1) times), `O(rows·cols)`
  worst-case recursion space (all land). **Why it works:** sinking makes each island
  contribute exactly one `count++`.
- **Variants:** *Max Area of Island* (695) returns the largest flood; *Number of
  Closed Islands* (1254) excludes border-touching ones; *Surrounded Regions* (130)
  flips inland regions — start the flood from the **border** to find survivors.

### 🧩 Worked: 2. Rotting Oranges — LC 994 ⭐

🔗 **[LeetCode 994 · Rotting Oranges](https://leetcode.com/problems/rotting-oranges/)** — *Medium*

**Medium.** The multi-source BFS archetype.

- **Restate:** rot spreads from every rotten orange to adjacent fresh ones each minute;
  return the minutes until none are fresh, or `-1` if impossible.
- **Example / expected output:** `[[2,1,1],[1,1,0],[0,1,1]]` → `4`;
  `[[2,1,1],[0,1,1],[1,0,1]]` → `-1`.
- **Extracted contract:** spread is simultaneous and four-directional; all initial
  rotten cells act at time zero; return `0` when no fresh orange exists initially.
- **Extracted clues:** "spreads simultaneously from multiple sources", "minimum time to
  reach all", "minutes/steps until…".
- **Brute force:** simulate minute by minute scanning the whole grid each pass →
  `O((rows·cols)²)`.
- **Key insight:** **multi-source BFS** — seed the queue with *all* rotten cells at time
  0; each BFS level is one minute (the [super-source](#multi-source-bfs) argument).
- **Alternatives / trade-offs:** BFS from each rotten source repeats work; timestamp
  values stored in the grid can replace the explicit level loop, but the queue is
  still required. DFS cannot model simultaneous minimum arrival times cleanly.
- **Correctness invariant:** at the start of minute `m`, the queue contains exactly
  the cells that became rotten at minute `m-1`; each fresh cell is enqueued once at
  its earliest possible infection time.

```kotlin
fun orangesRotting(grid: Array<IntArray>): Int {
    val rows = grid.size; val cols = grid[0].size
    val q = ArrayDeque<IntArray>(); var fresh = 0
    for (r in 0 until rows) for (c in 0 until cols) {
        if (grid[r][c] == 2) q.addLast(intArrayOf(r, c))
        else if (grid[r][c] == 1) fresh++
    }
    if (fresh == 0) return 0
    val dirs = arrayOf(intArrayOf(1,0), intArrayOf(-1,0), intArrayOf(0,1), intArrayOf(0,-1))
    var minutes = 0
    while (q.isNotEmpty() && fresh > 0) {
        repeat(q.size) {
            val (r, c) = q.removeFirst()
            for (d in dirs) {
                val nr = r + d[0]; val nc = c + d[1]
                if (nr in 0 until rows && nc in 0 until cols && grid[nr][nc] == 1) {
                    grid[nr][nc] = 2; fresh--; q.addLast(intArrayOf(nr, nc))
                }
            }
        }
        minutes++
    }
    return if (fresh == 0) minutes else -1
}
```

- **Code walkthrough:** count fresh cells and seed all sources; snapshot `q.size` to
  process one minute; mark each fresh neighbour rotten **before enqueueing**; decrement
  `fresh`; after the layer, increment time; leftover fresh cells are unreachable.
- **Dry run** on `[[2,1,1],[1,1,0],[0,1,1]]`:

| Minute | queue at start | newly rotten | fresh left |
|--------|----------------|--------------|------------|
| 0 | `(0,0)` | — | 6 |
| 1 | `(0,0)` | `(0,1),(1,0)` | 4 |
| 2 | `(0,1),(1,0)` | `(0,2),(1,1)` | 2 |
| 3 | `(0,2),(1,1)` | `(2,1)` | 1 |
| 4 | `(2,1)` | `(2,2)` | 0 |

  Return **4**.
- **Complexity:** `O(rows · cols)` time and space. **Why it works:** BFS levels equal
  distance-from-nearest-source, which is exactly elapsed minutes; leftover `fresh`
  means unreachable → `-1`.
- **Variants:** *01 Matrix* (542), *Walls and Gates* (286) — same seeding, output the
  distance field.

### 🧩 Worked: 3. Course Schedule — LC 207 ⭐

🔗 **[LeetCode 207 · Course Schedule](https://leetcode.com/problems/course-schedule/)** — *Medium*

**Medium.** Cycle detection / topological sort, phrased as prerequisites.

- **Restate:** given course prerequisite pairs, decide whether all courses can be
  completed (i.e. the prerequisite graph has no cycle).
- **Example / expected output:** `numCourses=2`, `[[1,0]]` → `true`;
  `[[1,0],[0,1]]` → `false`.
- **Extracted contract:** pair `[course, prerequisite]` means edge
  `prerequisite → course`; isolated courses count and duplicate pairs may need
  deduplication if the input does not rule them out.
- **Extracted clues:** "prerequisites", "dependencies", "ordering", "can you finish".
- **Brute force:** repeatedly scan for a course with all prereqs met and remove it —
  essentially Kahn's, but the naive scan is `O(V²)`.
- **Key insight:** it's a **DAG test**. Kahn's algorithm: if the number of vertices you
  can peel off (in-degree 0, repeatedly) is less than `V`, a cycle blocks completion.
- **Alternatives / trade-offs:** 3-colour DFS detects a back edge with the same
  asymptotics and may be shorter; Kahn's avoids recursion depth and naturally returns
  an order for Course Schedule II. Union-Find is wrong because direction matters.
- **Correctness invariant:** the queue contains exactly currently unsatisfied-free
  courses (in-degree zero); removing one deletes all of its outgoing prerequisite
  obligations.

```kotlin
fun canFinish(numCourses: Int, prerequisites: Array<IntArray>): Boolean {
    val adj = Array(numCourses) { mutableListOf<Int>() }
    val indeg = IntArray(numCourses)
    for ((course, pre) in prerequisites) {          // must take `pre` before `course`
        adj[pre].add(course)                        // edge pre → course
        indeg[course]++
    }
    val q = ArrayDeque<Int>()
    for (i in 0 until numCourses) if (indeg[i] == 0) q.addLast(i)
    var taken = 0
    while (q.isNotEmpty()) {
        val u = q.removeFirst(); taken++
        for (v in adj[u]) if (--indeg[v] == 0) q.addLast(v)
    }
    return taken == numCourses                      // all taken ⇒ acyclic ⇒ finishable
}
```

- **Code walkthrough:** build `pre → course` edges and in-degrees; seed every zero;
  dequeue a legal next course, count it, decrement its dependents, and enqueue each
  dependent precisely when its final prerequisite disappears.
- **Dry run** on `numCourses = 2`, prereqs `[[1,0]]`:

| Step | queue | indegree | taken |
|------|-------|----------|-------|
| seed | `[0]` | `[0,1]` | 0 |
| take 0 | `[1]` | `[0,0]` | 1 |
| take 1 | `[]` | `[0,0]` | 2 |

  `taken == numCourses` → **true**. For the 2-cycle, the seed queue is empty, so the
  result is **false**.
- **Complexity:** `O(V + E)` time and space. **Why it works:** Kahn's emits exactly the
  vertices reachable in a valid order; a cycle is a knot none of whose members ever
  reach in-degree 0.
- **Variants:** *Course Schedule II* (210) returns the actual order (record the emit
  sequence); *Alien Dictionary* (269) builds the edges from letter orderings first.

### 🧩 Worked: 4. Clone Graph — LC 133 ⭐

🔗 **[LeetCode 133 · Clone Graph](https://leetcode.com/problems/clone-graph/)** — *Medium*

**Medium.** Traversal + a hashmap to break cycles — a pattern that recurs everywhere
(deep copy, memoised graph DP).

- **Restate:** return a deep copy of a connected undirected graph given a node
  reference.
- **Example / expected output:** a triangle `1—2—3—1` returns a new triangle with the
  same values/edges and no cloned node identical (`===`) to an original.
- **Extracted contract:** input may be null and cyclic; graph identity, shared
  neighbours, self-loops, and neighbour order must be preserved.
- **Extracted clues:** "deep copy / clone a graph", "duplicate with the same structure".
- **Brute force / trap:** naive recursion **infinite-loops** on cycles — you keep
  cloning the same neighbour.
- **Key insight:** a **`HashMap<original, clone>`**; register a node's clone **before**
  recursing into neighbours, so a cycle finds the in-progress clone instead of looping.
- **Alternatives / trade-offs:** iterative BFS with the same map avoids stack depth;
  mapping by node value is unsafe unless values are guaranteed unique—map by object
  identity/reference instead.
- **Correctness invariant:** once `clones[cur]` is installed, every future edge to
  `cur` reuses that one clone; after `dfs(cur)` returns, all of `cur`'s neighbour
  edges have matching cloned endpoints.

```kotlin
class Node(var `val`: Int) { var neighbors: ArrayList<Node?> = ArrayList() }

fun cloneGraph(node: Node?): Node? {
    if (node == null) return null
    val clones = HashMap<Node, Node>()
    fun dfs(cur: Node): Node {
        clones[cur]?.let { return it }              // already cloned → reuse (breaks cycles)
        val copy = Node(cur.`val`)
        clones[cur] = copy                          // register BEFORE recursing
        for (nb in cur.neighbors) if (nb != null) copy.neighbors.add(dfs(nb))
        return copy
    }
    return dfs(node)
}
```

- **Code walkthrough:** return null for null input; on first visit create and publish
  the clone; recursively obtain each neighbour's clone and append it; on revisits,
  immediately return the published clone.
- **Dry run** on the triangle `1—2—3—1`:

| Call | map after creation | next edge | result |
|------|--------------------|-----------|--------|
| `dfs(1)` | `{1→1'}` | `1→2` | recurse |
| `dfs(2)` | `{1→1',2→2'}` | `2→3` | recurse |
| `dfs(3)` | `{1→1',2→2',3→3'}` | `3→1` | reuse `1'` |
| unwind | unchanged | append cloned neighbours | triangle completed |
- **Complexity:** `O(V + E)` time, `O(V)` for the map + recursion. **Why it works:** the
  map guarantees each original is cloned once and its identity is shared, reproducing
  the exact structure including cycles.
- **Variants:** *Copy List with Random Pointer* (138) is the same map trick on a linked
  list; *Clone N-ary tree* / graph-with-weights follow identically.

### 🧩 Worked: 5. Word Ladder — LC 127 ⭐

🔗 **[LeetCode 127 · Word Ladder](https://leetcode.com/problems/word-ladder/)** — *Hard*

**Hard.** The definitive "hidden graph" + shortest-path (BFS) problem, with a
bidirectional optimisation.

- **Restate:** shortest transformation sequence from `beginWord` to `endWord`, changing
  one letter at a time, each intermediate word in the dictionary; return its length (in
  words), or 0.
- **Example / expected output:** `hit → cog` with
  `[hot,dot,dog,lot,log,cog]` → `5`; if `cog` is absent, return `0`.
- **Extracted contract:** all words share a length, each move changes exactly one
  position, only dictionary words may be intermediate/end states, and sequence length
  counts both endpoints.
- **Extracted clues:** "one change at a time", "shortest sequence of transformations".
- **Brute force:** DFS every transformation path → exponential.
- **Key insight:** nodes = words, edges = one-letter differences; **BFS** gives the
  fewest steps. Generate neighbours by trying all 26 letters at each position (cheaper
  than comparing all word pairs when words are short).
- **Alternatives / trade-offs:** bidirectional BFS drastically shrinks the frontier;
  wildcard-pattern buckets (`h*t → hot`) avoid trying all letters but require
  preprocessing; pairwise word comparison costs `O(N²L)`.
- **Correctness invariant:** the queue contains words in non-decreasing transformation
  count, and `visited.add(cand)` marks each dictionary word at its first—and therefore
  shortest—arrival.

```kotlin
fun ladderLength(beginWord: String, endWord: String, wordList: List<String>): Int {
    val dict = wordList.toHashSet()
    if (endWord !in dict) return 0
    val q = ArrayDeque<String>(); q.addLast(beginWord)
    val visited = hashSetOf(beginWord)
    var steps = 1
    while (q.isNotEmpty()) {
        val levelSize = q.size
        repeat(levelSize) {                         // one BFS level = one transformation
            val word = q.removeFirst()
            if (word == endWord) return steps
            val chars = word.toCharArray()
            for (i in chars.indices) {
                val original = chars[i]
                for (c in 'a'..'z') {
                    if (c == original) continue
                    chars[i] = c
                    val cand = String(chars)
                    if (cand in dict && visited.add(cand)) q.addLast(cand)  // add() = "was new"
                }
                chars[i] = original                 // restore for the next position
            }
        }
        steps++
    }
    return 0
}
```

- **Code walkthrough:** reject a missing target; seed `beginWord` at length 1; process
  one queue layer at a time; mutate one position through `'a'..'z'`, restore it, and
  enqueue valid unseen words; return when the target is dequeued.
- **Dry run** on `begin="hit"`, `end="cog"`, dict
  `[hot,dot,dog,lot,log,cog]`:

| Sequence length | frontier |
|-----------------|----------|
| 1 | `hit` |
| 2 | `hot` |
| 3 | `dot, lot` |
| 4 | `dog, log` |
| 5 | `cog` → return 5 |

- **Complexity:** commonly stated as `O(N · L · 26)` neighbour attempts; including
  `String(chars)` hashing/construction gives `O(N · 26 · L²)` character work in this
  literal implementation. Space is `O(N·L)`. BFS correctness follows from unweighted
  distance layers.
- **Bidirectional BFS (the optimisation):** search **from both ends**, always expanding
  the **smaller** frontier, and stop when the frontiers meet. With branching factor `b`
  and answer depth `d`, unidirectional BFS explores `O(b^d)` but bidirectional explores
  only `O(b^{d/2})` from each side — a massive cut. *Word Ladder II* (126) extends this
  to reconstruct **all** shortest paths.

### 🧩 Worked: 6. Is Graph Bipartite? — LC 785 ⭐

🔗 **[LeetCode 785 · Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/)** — *Medium*

**Medium.** Graph 2-colouring, and the odd-cycle characterisation made concrete.

- **Restate:** decide whether an undirected graph's vertices can be split into two sets
  with every edge crossing between them.
- **Example / expected output:** adjacency `[[1,3],[0,2],[1,3],[0,2]]` → `true`;
  `[[1,2],[0,2],[0,1]]` → `false`.
- **Extracted contract:** adjacency lists may describe multiple disconnected
  components; a self-loop immediately fails; return only feasibility, not necessarily
  the groups.
- **Extracted clues:** "two groups / teams / sides with no internal edge", "2-colour".
- **Brute force:** try all `2^V` colourings → hopeless.
- **Key insight:** BFS/DFS **2-colouring**; a same-colour edge means an **odd cycle** →
  not bipartite. One pass per component.
- **Alternatives / trade-offs:** recursive DFS uses the same colouring rule but risks
  stack overflow; Union-Find can encode parity with extra machinery, but ordinary DSU
  alone cannot represent "must be opposite".
- **Correctness invariant:** every coloured edge seen so far joins opposite colours;
  assigning an uncoloured neighbour the xor colour is forced by that invariant.

```kotlin
fun isBipartite(graph: Array<IntArray>): Boolean {
    val n = graph.size
    val color = IntArray(n) { -1 }
    for (start in 0 until n) {
        if (color[start] != -1) continue
        color[start] = 0
        val q = ArrayDeque<Int>(); q.addLast(start)
        while (q.isNotEmpty()) {
            val u = q.removeFirst()
            for (v in graph[u]) {
                if (color[v] == -1) { color[v] = color[u] xor 1; q.addLast(v) }
                else if (color[v] == color[u]) return false
            }
        }
    }
    return true
}
```

- **Code walkthrough:** start each uncoloured component at colour 0; BFS its edges;
  assign each new neighbour the opposite colour; reject immediately when an existing
  neighbour has the same colour.
- **Dry run:**

| Graph | Colour evolution | Outcome |
|-------|------------------|---------|
| `0-1-2-3-0` | `0:0, 1:1, 3:1, 2:0` | every edge crosses → `true` |
| `0-1-2-0` | `0:0, 1:1, 2:1`; edge `1-2` clashes | odd cycle → `false` |
- **Complexity:** `O(V + E)` time, `O(V)` space. **Why it works:** a proper 2-colouring
  exists iff there is no odd cycle, and BFS colouring finds a conflict exactly when one
  exists.
- **Variants:** *Possible Bipartition* (886) — build the "dislike" graph, then this.

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| LC 733 ⭐ | [Flood Fill](https://leetcode.com/problems/flood-fill/) | Easy | "fill connected same-colour region" | DFS/BFS from the seed; guard against the new==old colour infinite loop | `O(mn)` |
| LC 463 | [Island Perimeter](https://leetcode.com/problems/island-perimeter/) | Easy | "perimeter of a region" | For each land cell, count its 4 sides touching water/bounds; or add 4 and inspect only right/down, subtracting 2 per shared edge | `O(mn)` |
| LC 1971 | [Find if Path Exists in Graph](https://leetcode.com/problems/find-if-path-exists-in-graph/) | Easy | "are u and v connected?" | DFS/BFS reachability, or union-find | `O(V+E)` |
| LC 841 | [Keys and Rooms](https://leetcode.com/problems/keys-and-rooms/) | Medium | "can you visit all rooms?" | DFS from room 0; reachable == all | `O(V+E)` |
| LC 695 ⭐ | [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | Medium | "largest region" | Flood returns its size; track the max | `O(mn)` |
| LC 547 ⭐ | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | Medium | "friend circles / components" | Count DFS starts on the adjacency matrix (or union-find) | `O(V²)` |
| LC 130 | [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | Medium | "capture regions not on the border" | Flood `O` from the **border**, flip the rest | `O(mn)` |
| LC 417 ⭐ | [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) | Medium | "reaches both oceans" | BFS/DFS **inward from each ocean**, intersect the reachable sets | `O(mn)` |
| LC 542 ⭐ | [01 Matrix](https://leetcode.com/problems/01-matrix/) | Medium | "distance to nearest 0" | Multi-source BFS seeded from all 0s | `O(mn)` |
| LC 286 | [Walls and Gates](https://leetcode.com/problems/walls-and-gates/) | Medium | "distance to nearest gate" | Multi-source BFS from all gates | `O(mn)` |
| LC 1091 | [Shortest Path in Binary Matrix](https://leetcode.com/problems/shortest-path-in-binary-matrix/) | Medium | "shortest 8-dir path" | BFS with `dirs8` | `O(mn)` |
| LC 210 ⭐ | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | Medium | "valid ordering" | Kahn's; record the emit order | `O(V+E)` |
| LC 802 | [Find Eventual Safe States](https://leetcode.com/problems/find-eventual-safe-states/) | Medium | "nodes on no cycle" | Reverse graph + Kahn's, or 3-colour DFS | `O(V+E)` |
| LC 207 ⭐ | [Course Schedule](https://leetcode.com/problems/course-schedule/) | Medium | "can finish / no cycle" | DAG test via Kahn's | `O(V+E)` |
| LC 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) | Medium | "is it a tree" | Exactly `n−1` edges **and** connected | `O(V+E)` |
| LC 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | Medium | "edge that creates a cycle" | Union-find: first edge joining an existing set | `O(V α(V))` |
| LC 323 | Connected Components (undirected) | Medium | "how many components" | Count DFS starts, or union-find | `O(V+E)` |
| LC 797 | [All Paths From Source to Target](https://leetcode.com/problems/all-paths-from-source-to-target/) | Medium | "list all paths in a DAG" | DFS enumerating paths (backtracking) | `O(2^V · V)` |
| LC 785 ⭐ | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | Medium | "two sides, no internal edge" | 2-colour BFS/DFS; odd cycle fails | `O(V+E)` |
| LC 886 | [Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) | Medium | "split people, keep enemies apart" | Build dislike graph → bipartite check | `O(V+E)` |
| LC 133 ⭐ | [Clone Graph](https://leetcode.com/problems/clone-graph/) | Medium | "deep copy a graph" | Traversal + `HashMap<orig, clone>` | `O(V+E)` |
| LC 994 ⭐ | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | Medium | "spread from many sources" | Multi-source BFS, level = minute | `O(mn)` |
| LC 752 | [Open the Lock](https://leetcode.com/problems/open-the-lock/) | Medium | "fewest wheel turns" | BFS on 4-digit states, avoid deadends | `O(10⁴ · 8)` |
| LC 433 | [Minimum Genetic Mutation](https://leetcode.com/problems/minimum-genetic-mutation/) | Medium | "one base change at a time" | BFS on gene strings (Word Ladder clone) | `O(N·L·4)` |
| LC 909 | [Snakes and Ladders](https://leetcode.com/problems/snakes-and-ladders/) | Medium | "fewest dice rolls" | BFS on board squares with jump edges | `O(n²)` |
| LC 1306 | [Jump Game III](https://leetcode.com/problems/jump-game-iii/) | Medium | "reach a zero via ± jumps" | BFS/DFS reachability on index states | `O(n)` |
| LC 127 ⭐ | [Word Ladder](https://leetcode.com/problems/word-ladder/) | Hard | "shortest word transformation" | BFS; this `String(chars)` implementation builds/hashes every candidate | `O(N·26·L²)` character work |
| LC 126 | [Word Ladder II](https://leetcode.com/problems/word-ladder-ii/) | Hard | "all shortest transformations" | BFS to layer, then DFS to rebuild paths | exponential paths |
| LC 269 | [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) | Hard | "letter order from sorted words" | Derive edges from adjacent words → topo sort | `O(total chars)` |
| LC 773 | [Sliding Puzzle](https://leetcode.com/problems/sliding-puzzle/) | Hard | "fewest slides to solve" | BFS on board states (serialise the board) | `O(states)` |

---

## 📚 References & further reading

**Deep dives**
- [Breadth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/breadth-first-search.html) — BFS layers and shortest paths on unweighted graphs.
- [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) — edge classification and the DFS tree.
- [Topological sorting (CP-Algorithms)](https://cp-algorithms.com/graph/topological-sort.html) — Kahn's and DFS-based orderings.
- [Graph traversal (USACO Guide)](https://usaco.guide/silver/graph-traversal) — adjacency-list BFS/DFS with contest problems.

**Visualise it**
- [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) — traversal order animated on any graph you draw.
- [USFCA · Connected components](https://www.cs.usfca.edu/~galles/visualization/ConnectedComponent.html) — flood-fill component labelling.

**Practice**
- [NeetCode · Graphs](https://neetcode.io/practice) — grid flood-fill, islands, and traversal patterns.
- [CSES · Graph Algorithms](https://cses.fi/problemset/) — the definitive BFS/DFS/topo problem set.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) | [README](README.md) | [14 · Graphs — Advanced](14-graphs-advanced.md) |
