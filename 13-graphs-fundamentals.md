# 13 · Graphs — Fundamentals

> **Most "hard" interview problems are graph problems wearing a costume.** A grid, a
> word list, a lock, a set of course prerequisites — all are graphs once you name the
> *nodes* and *edges*. This chapter gives you that x-ray vision, then the two engines
> (BFS and DFS) and the handful of algorithms — cycle detection, topological sort,
> connected components, bipartite check — that ride on top of them.

> 🧠 **Reframe:** A graph is not a special data structure you rarely meet — it is any system of *states* (nodes) and *legal transitions* (edges). Once you answer "what is a node?" and "what is an edge?", the traversal engine chooses itself.

**Where this fits:** Builds on queue/stack mechanics ([ch.09](09-stacks-and-queues.md)) and tree traversals ([ch.11](11-trees-and-bst.md)), where a tree was just a connected, acyclic graph. Here we add a `visited` guard to handle cycles and multiple paths, setting the stage for weighted shortest paths and spanning trees in [ch.14 · Graphs — Advanced](14-graphs-advanced.md).

**In this chapter:**
[Vocabulary](#vocabulary) ·
[Representations](#representations) ·
[Decode the question](#-decode-the-question-before-choosing-a-graph-engine) ·
[The implicit graph](#the-implicit-graph) ·
[Breadth-first search](#breadth-first-search-bfs) ·
[Depth-first search](#depth-first-search-dfs) ·
[Cycle detection](#cycle-detection) ·
[Topological sort](#topological-sort) ·
[Connected components](#connected-components) ·
[Bipartite check](#bipartite-check-and-graph-colouring) ·
[Grid traversal template](#the-grid-traversal-template) ·
[Problem set](#-problem-set--graphs) ·
[Problem index](#-problem-index)

---

## Vocabulary

A **graph** `G = (V, E)` is a set of **vertices** `V` joined by **edges** `E`.

- A **vertex** (used interchangeably with **node** throughout this guide) is one thing
  in the system: a city, a course, a grid cell, a word.
- An **edge** is one permitted connection between two vertices: a road, a
  prerequisite, a legal move.

Precision here prevents whole classes of bugs.

| Term | Meaning |
|------|---------|
| **Directed** | Edges have a direction: `A → B` ≠ `B → A`. Following an edge backwards is not allowed. (Twitter "follows".) |
| **Undirected** | Edges are symmetric: `A — B` means both ways. (Facebook "friends".) |
| **Weighted** | Each edge carries a cost/length (distance, price, time). Unweighted = every edge costs 1. |
| **Degree** | Number of edges at a vertex. Directed graphs split it into **in-degree** (edges arriving at the vertex) and **out-degree** (edges leaving it). |
| **Path** | A sequence of vertices connected by edges. **Simple** = no repeated vertex. |
| **Cycle** | A path that returns to its start. A graph with no cycle is **acyclic**. |
| **Connected** | (Undirected) every vertex is reachable from every other. |
| **Connected component** | A maximal connected chunk of an undirected graph — every vertex inside it is reachable from every other, and nothing outside it is reachable at all. |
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
        A1("A") --- B1("B")
        B1 --- C1("C")
        A1 --- C1
    end
    subgraph "Directed (a DAG)"
        A2("A") --> B2("B")
        A2 --> C2("C")
        B2 --> C2
    end
```

---

## Representations

Three ways to store `E`. **Choosing right is a real interview signal** — it shows you
reason about density and access patterns. Throughout, vertices are numbered `0` to
`vertexCount − 1` and `edges` is an `Array<IntArray>` of `[from, to]` pairs.

> 🤔 **In plain English.** An **adjacency list** stores, per vertex, only the
> neighbours it actually has — like each person keeping a personal contacts list. An
> **adjacency matrix** stores an entry for *every* pair — like a full class register
> with a tick box for each possible pairing.

### Adjacency list — the default

For each vertex, a list of its neighbours. Compact for **sparse** graphs (the common
case), and iterating a vertex's neighbours is optimal.

```kotlin
// vertexCount vertices numbered 0..vertexCount-1; edges holds [from, to] pairs.
fun buildAdjacencyList(vertexCount: Int, edges: Array<IntArray>): Array<MutableList<Int>> {
    val adjacency = Array(vertexCount) { mutableListOf<Int>() }  // one list per vertex
    for ((from, to) in edges) {
        adjacency[from].add(to)
        adjacency[to].add(from)                   // ← omit this line for a DIRECTED graph
    }
    return adjacency
}
```

For weighted graphs, store pairs: `Array(vertexCount) { mutableListOf<IntArray>() }` where each
entry is `intArrayOf(neighbour, weight)`.

### Adjacency matrix — for dense graphs & O(1) edge tests

An `n × n` grid. For an unweighted graph, a `BooleanArray` cleanly separates
edge/no-edge. For weighted graphs, use `INF` (or nullable entries) for no edge so
a legitimate zero-weight edge remains representable.

```kotlin
fun buildAdjacencyMatrix(vertexCount: Int, edges: Array<IntArray>): Array<BooleanArray> {
    val hasEdge = Array(vertexCount) { BooleanArray(vertexCount) }  // all false = no edges
    for ((from, to) in edges) {
        hasEdge[from][to] = true
        hasEdge[to][from] = true                  // omit for directed
    }
    return hasEdge
}

// Weighted variant: weightedEdges holds [from, to, weight] triples.
fun buildWeightMatrix(vertexCount: Int, weightedEdges: Array<IntArray>): Array<LongArray> {
    val infinity = Long.MAX_VALUE / 4             // /4 leaves head-room to add two of them
    val weightMatrix = Array(vertexCount) { LongArray(vertexCount) { infinity } }
    for (node in 0 until vertexCount) weightMatrix[node][node] = 0L   // reaches itself free
    for ((from, to, weight) in weightedEdges) {
        weightMatrix[from][to] =
            minOf(weightMatrix[from][to], weight.toLong())  // keep the cheapest parallel edge
    }
    return weightMatrix
}
```

### Edge list — for Kruskal & pure edge iteration

Just the raw edges, `Array<IntArray>` of `(from, to)` or `(from, to, weight)`. Minimal;
you scan it when the algorithm only cares about edges — for example **Kruskal's
algorithm** for the **minimum spanning tree (MST)**, the cheapest set of edges that still
connects every vertex, which works by sorting edges by weight (see
[ch.14](14-graphs-advanced.md)).

### The complexity comparison

| Operation | Adjacency list | Adjacency matrix | Edge list |
|-----------|----------------|------------------|-----------|
| **Space** | `O(V + E)` | `O(V²)` | `O(E)` |
| **Is there an edge `from → to`?** | `O(deg from)` | **`O(1)`** | `O(E)` |
| **Iterate neighbours of `node`** | **`O(deg node)`** | `O(V)` | `O(E)` |
| **Add an edge** | `O(1)` | `O(1)` | `O(1)` |
| **Add a vertex** | `O(V)` with the shown fixed `Array`; **amortised** `O(1)` (cheap on average across many calls, even though an occasional resize is expensive) with a dynamic outer `MutableList` | `O(V²)` rebuild | `O(1)` |

### 🎯 The decision rule

- **Sparse graph** (`E = O(V)`, which covers *most* interview graphs including all
  grids) → **adjacency list**. It is the default; reach for it unless told otherwise.
- **Dense graph** (`E ≈ V²`) or you need **`O(1)` "does edge exist?"** or you're
  running **Floyd-Warshall** → **adjacency matrix**.
- Algorithm only **iterates all edges** (Kruskal, or a one-off) → **edge list**.

> 💡 A grid is an *implicit* adjacency list: each cell's "neighbours" are computed on
> the fly from the [direction arrays](#the-grid-traversal-template) — you never build
> an `adjacency` array at all.

> 📖 **Go deeper:** [Graph traversal (USACO Guide)](https://usaco.guide/silver/graph-traversal) ·
> [Kotlin standard library API](https://kotlinlang.org/api/latest/jvm/stdlib/)

### 🎯 Decode the question before choosing a graph engine

Read the prompt for four things — what you are given, what you must return, what the
constraints quietly promise, and which clue fires. The engine then picks itself.

| Prompt shape | Input → expected return | Constraints to extract | Clue → engine | Target |
|---|---|---|---|---|
| shortest / fewest moves | adjacency list or implicit states → distance, path, or `-1` | unweighted? weights only `0/1`? one or many sources? | distance layers matter → BFS; deque for 0-1 BFS; multi-source seeding | `O(V+E)` |
| reachability / regions | edges, matrix, or grid → boolean, count, or labels | directed? disconnected? input mutable? recursion depth? | visit every reachable node once → DFS/BFS + visited; flood fill for grids | `O(V+E)` or `O(rows·cols)` |
| prerequisites / dependencies | directed pairs → feasible boolean or valid order | edge direction? duplicate edges? cycle possible? | every edge imposes "before" → Kahn in-degrees or 3-colour DFS | `O(V+E)` |
| dynamic undirected connectivity | edge additions / queries → connected?, component count | online updates? removals absent? | traversal would repeat after each union → Union-Find | near `O(α(V))` per op |
| two groups with conflicts | undirected adjacency → boolean or two sets | graph may be disconnected/self-looped | neighbours must take opposite labels → BFS/DFS 2-colouring | `O(V+E)` |
| clone / memoised state graph | node reference with neighbours → new root / computed state | cycles? shared neighbours? identity matters? | revisit must reuse prior work → DFS/BFS + map from original/state to result | `O(V+E)` |

---

## The implicit graph

**This is the most important idea in the chapter.** Half of graph problems never say
"graph". They give you a grid, a set of words, a puzzle, a lock — and the entire
solution is *recognising the hidden graph*.

**In one line.** An **implicit graph** is a graph you never build: its vertices and
edges are *described by a rule*, and you compute a vertex's neighbours on demand
instead of storing an `adjacency` array.

> 🌍 **Real-world analogy.** A London Underground map is drawn as coloured lines, but
what you actually use is a graph: each station is a node, each "one stop along this
line" is an edge, and "fewest changes to Paddington" is a shortest-path query. Nobody
hands you an adjacency list — you read it off the picture. An implicit graph is the
same move applied to a grid, a word list or a combination lock.

### 🧠 Why it works — the mechanism, step by step

1. **Name the node.** Ask: *what is the smallest bundle of facts that fully describes
   "where I am"?* That bundle is one vertex. If two situations share the bundle, they
   are the same vertex and must not be explored twice.
2. **Name the edge.** Ask: *what single legal action takes me from one bundle to
   another?* One action = one edge. Actions that cost the same make the graph
   unweighted, which is exactly what BFS needs.
3. **Write a neighbour function** that, given a node, generates every node reachable by
   one action. This replaces `adjacency[node]`.
4. **Key the visited set on the node**, not on anything else. Get this wrong and you
   either revisit forever or wrongly prune a distinct state.
5. **Run BFS or DFS unchanged.** The engines never knew what a node was anyway.

### Worked example — naming the nodes and edges of *Open the Lock* (LC 752)

You are given a 4-wheel lock showing `"0000"`, a list of forbidden "deadend"
combinations, and a target. Each move turns **one** wheel by one notch. Find the fewest
moves. There is no graph in that sentence — so build one.

| Question | Answer for this problem | Why |
|---|---|---|
| What is a node? | the 4-character string currently displayed, e.g. `"0000"` | it is the whole state; nothing else affects the future |
| What is an edge? | turning one wheel `+1` or `−1` (with `9` wrapping to `0`) | one edge = one legal move |
| How many neighbours? | exactly 8 — four wheels × two directions | generated on demand, never stored |
| Weighted? | no, every move costs 1 move | so **BFS**, not Dijkstra |
| What is "visited"? | a `HashSet<String>` of displays already reached | deadends are simply pre-loaded into it |
| What is the answer? | the BFS layer number at which the target is dequeued | BFS layer = fewest moves |

That table *is* the solution design. The state space is `10⁴ = 10000` nodes and
`8 × 10000` edges, so BFS runs comfortably — and you never allocate an `adjacency` array.

| Problem surface | A **node** is… | An **edge** is… |
|-----------------|----------------|-----------------|
| Grid / maze (LC 200, 994) | a cell `(row, col)` | a step to a 4- (or 8-) neighbour |
| Word ladder (LC 127) | a word | a **one-letter change** to another dictionary word |
| Open the Lock (LC 752) | a 4-digit state `"0000"` | turning one wheel `±1` |
| Sliding Puzzle (LC 773) | a board configuration | one legal tile slide |
| Keys and doors (LC 864) | `(row, col, keyBitmask)` | a move that may pick up a key |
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
> instead of materialising `adjacency`.

> ⚠️ **Put every fact that changes the future into the node.** In *Keys and Doors*
> (864) the node is `(row, col, keysCollected)`, not `(row, col)` — the same cell with a
> different key set is a genuinely different state, and collapsing them loses real
> solutions.

> 🏭 **Where this is actually used.** Puzzle and game engines search move-states exactly
this way, and model checkers explore a program's reachable configurations as an
implicit graph far too large to store. Route planners do the same with
`(junction, time-of-day)` states rather than pre-building every variant of the map.

---

## Breadth-first search (BFS)

BFS explores the graph in **rings of increasing distance** from the source: all
vertices at distance 1, then all at distance 2, and so on. It uses a **FIFO queue**.

### 🌍 Real-world analogy

Drop a stone in a pond. The ripple reaches every point 1 metre away before any point
2 metres away. BFS is that ripple — it cannot reach a far node before a near one.

### 🧠 Why BFS finds shortest paths on unweighted graphs

**The invariant:** BFS dequeues vertices in **non-decreasing order of their true
distance from the source**, and assigns every vertex its correct shortest distance.

Run it on a graph small enough to check by hand — `A—B`, `A—C`, `B—D`, `C—E`, from `A`:

```mermaid
graph LR
    A("A") --- B("B")
    A --- C("C")
    B --- D("D")
    C --- E("E")
```

**See the claim rather than accept it.** `D` is two edges from `A`. Could BFS ever
label it `1`? Only if `D` were a neighbour of `A` — and it is not, so the only labels
handed out at step 1 are `B = 1` and `C = 1`.

Could BFS label `D` as `3`? Only if `D` were still unlabelled after every distance-2
vertex had been processed; but `B` carries label `1`, FIFO order dequeues it before
anything labelled `2`, and `B` labels `D` immediately. So `D` is labelled exactly once
— the moment its nearest already-labelled neighbour is dequeued. That moment *is* a
shortest path.

Generalising that argument is a one-line induction on the distance layer `d`:

- **Base (`d = 0`):** only `start`, `dist[start] = 0`. Correct.
- **Inductive step:** assume every vertex at distance `≤ d` was enqueued with the
  correct `dist` and *before* any vertex at distance `d + 1`. Take any vertex `far`
  with true distance `d + 1`. It has a neighbour `near` at distance `d` lying on a
  shortest path. All distance-`d` vertices are in the queue (hypothesis), and when
  `near` is dequeued it labels `far` with `dist[near] + 1 = d + 1` (if not already
  labelled). `far` cannot have been given anything smaller earlier, because a smaller
  label would require a neighbour at distance `< d`, contradicting
  `d(start, far) = d + 1`. The **FIFO** order
  guarantees all distance-`d` vertices are dequeued before any distance-`(d+1)` one. ∎

Weights break this: a 1-edge "shortcut" of weight 10 should lose to a 3-edge path of
weight 3, but BFS counts *edges*, not weight. **Weighted shortest paths need
[Dijkstra](14-graphs-advanced.md).**

The queue therefore empties in complete distance layers, never interleaving them:

```mermaid
flowchart LR
    Q0["queue (A); dist 0"] -->|"pop A; add B,C"| Q1["queue (B,C); dist 1"]
    Q1 -->|"pop B; add D"| Q2["queue (C,D)"]
    Q2 -->|"pop C; add E"| Q3["queue (D,E); dist 2"]
    Q3 -->|"finish layer"| Q4["visited A,B,C,D,E"]
```

```kotlin
fun bfs(adjacency: Array<MutableList<Int>>, start: Int): IntArray {
    val vertexCount = adjacency.size
    val dist = IntArray(vertexCount) { -1 }       // -1 = unvisited; doubles as `visited`
    val queue = ArrayDeque<Int>()
    dist[start] = 0
    queue.addLast(start)
    while (queue.isNotEmpty()) {
        val node = queue.removeFirst()            // FIFO: front of the queue
        for (neighbour in adjacency[node]) {
            if (dist[neighbour] == -1) {          // first time we reach it = shortest
                dist[neighbour] = dist[node] + 1
                queue.addLast(neighbour)          // ← mark visited HERE, on ENQUEUE
            }
        }
    }
    return dist
}
```

### Step-by-step BFS walkthrough

**Dry run** on the graph above with `A=0, B=1, C=2, D=3, E=4`, calling
`bfs(adjacency, 0)`.

**Expected output:** `dist = [0, 1, 1, 2, 2]` — visited by layers `A`, then `B,C`,
then `D,E`. There is no separate `visited` array: an entry is visited exactly when
`dist[neighbour] != -1`, which is why marking happens on enqueue.

| Step | `node` popped | Neighbours inspected | `dist[]` after the pop | `queue` after the pop |
|---|---|---|---|---|
| seed | — | — | `[0,-1,-1,-1,-1]` | `[A]` |
| 1 | `A` | `B` new → 1; `C` new → 1 | `[0,1,1,-1,-1]` | `[B,C]` |
| 2 | `B` | `A` already `0`; `D` new → 2 | `[0,1,1,2,-1]` | `[C,D]` |
| 3 | `C` | `A` already `0`; `E` new → 2 | `[0,1,1,2,2]` | `[D,E]` |
| 4 | `D` | `B` already `1` — nothing new | `[0,1,1,2,2]` | `[E]` |
| 5 | `E` | `C` already `1` — nothing new | `[0,1,1,2,2]` | `[]` |

Returns `[0,1,1,2,2]`. ✓

Notice rows 1–3: every label written is one more than the label of the vertex being
popped, and pops come out in the order `0, 1, 1, 2, 2`. That non-decreasing pop order
is the entire shortest-path guarantee.

**Code walkthrough:** `dist[start] = 0` both records the source distance and marks
it visited. Each loop removes the oldest waiting node. An unvisited neighbour gets
`dist[node] + 1` and is marked **before** it enters the queue. Because FIFO finishes
the whole current layer before the next one, the first assigned distance is the
shortest possible distance.

### ⚠ Mark visited on enqueue, not on dequeue

If you set `visited` only when you *dequeue*, the same vertex can be enqueued many
times (by each of its neighbours) before it is first processed. That bloats the queue
— up to `O(E)` copies — causing duplicate work and a **time limit exceeded (TLE)**
verdict, and can corrupt distances. **Mark the moment you push.** This one-line
discipline is the most common BFS bug.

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
    val queue = ArrayDeque<IntArray>()
    var fresh = 0
    // 1. seed every rotten cell and count the fresh ones
    for (row in 0 until rows) for (col in 0 until cols) {
        if (grid[row][col] == 2) queue.addLast(intArrayOf(row, col))  // all sources at minute 0
        else if (grid[row][col] == 1) fresh++
    }
    if (fresh == 0) return 0
    val directions = arrayOf(
        intArrayOf(1,0), intArrayOf(-1,0), intArrayOf(0,1), intArrayOf(0,-1)
    )
    var minutes = 0
    // 2. spread one whole layer per minute
    while (queue.isNotEmpty() && fresh > 0) {
        repeat(queue.size) {                       // size snapshot = exactly this layer
            val (row, col) = queue.removeFirst()
            for (direction in directions) {
                val nextRow = row + direction[0]; val nextCol = col + direction[1]
                if (nextRow in 0 until rows && nextCol in 0 until cols &&
                    grid[nextRow][nextCol] == 1) {
                    grid[nextRow][nextCol] = 2     // rot it (mark visited in place)
                    fresh--
                    queue.addLast(intArrayOf(nextRow, nextCol))
                }
            }
        }
        minutes++
    }
    // 3. read the answer
    return if (fresh == 0) minutes else -1         // leftover fresh = unreachable
}
```

Same skeleton solves **01 Matrix** (542 — distance to nearest 0) and **Walls and
Gates** (286 — distance to nearest gate).

### 0-1 BFS

If edges weigh only **0 or 1**, you don't need Dijkstra's heap. Use a **deque**
(double-ended queue — you may push and pop at either end): push 0-weight moves to the
**front**, 1-weight moves to the **back**. This keeps the deque in non-decreasing
distance order, giving `O(V + E)`:

```kotlin
// adjacency[node] holds intArrayOf(neighbour, weight) with weight 0 or 1.
fun zeroOneBfs(adjacency: Array<MutableList<IntArray>>, start: Int): IntArray {
    val infinity = Int.MAX_VALUE / 2               // /2 so dist + weight cannot overflow
    val dist = IntArray(adjacency.size) { infinity }  // every distance initialised, not blank
    val deque = ArrayDeque<Int>()
    dist[start] = 0
    deque.addFirst(start)
    while (deque.isNotEmpty()) {
        val node = deque.removeFirst()
        for (edge in adjacency[node]) {
            val neighbour = edge[0]; val weight = edge[1]    // weight is 0 or 1
            val candidate = dist[node] + weight
            if (candidate < dist[neighbour]) {     // relaxation, NOT a visited flag
                dist[neighbour] = candidate
                if (weight == 0) deque.addFirst(neighbour)   // 0 → front
                else deque.addLast(neighbour)                // 1 → back
            }
        }
    }
    return dist
}
```

**Dry run** on `A→B (1)`, `A→C (0)`, `C→B (0)` from `A`:

| Pop | Relaxation | Deque | Best distances |
|-----|------------|-------|----------------|
| A | B gets 1 to back; C gets 0 to front | `[C,B]` | `A=0, B=1, C=0` |
| C | B improves to 0 and goes to front | `[B,B]` | `A=0, B=0, C=0` |
| B | no improvement | stale duplicate may remain | final `B=0` |

Final `dist = [0, 0, 0]`. ✓

All distances start at `infinity` and the **relaxation check** is
`dist[node] + weight < dist[neighbour]`;
a plain visited boolean is not enough, because a later 0-edge can still improve a node
that was already reached. Duplicate deque entries are safe but may do extra work.

It's the conceptual midpoint between BFS and [Dijkstra](14-graphs-advanced.md).

### 🎯 How to recognise BFS

"**Shortest / fewest** steps/moves/transformations", "minimum number of…", "nearest",
"level by level", or an *unweighted* graph where you need distance. If the graph is
**weighted**, it's Dijkstra, not BFS.

> 🏭 **Where this is actually used.** Web crawlers fetch pages in BFS order so that
pages near the seed URL are indexed first, and social networks compute "degrees of
separation" and friend-of-a-friend suggestions as BFS layers. Network tools report hop
counts the same way.

> 📖 **Go deeper:** [Breadth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/breadth-first-search.html) ·
> [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) ·
> [14 · Dijkstra](14-graphs-advanced.md)

> 🔗 **What BFS can't easily give you:** BFS keeps the entire distance ring in memory and finishes all near nodes before stepping deeper. When you instead need to follow a single chain of dependencies to the end, detect cycles along the active path, or aggregate subtree results on the way back up, you need a stack-driven plunge — **Depth-first search (DFS)**.

---

## Depth-first search (DFS)

DFS plunges as **deep as possible** along one path before backtracking. It's the
natural fit for connectivity, cycle detection, topological sort on directed DAGs,
and anything recursive on graph structure. Implement it recursively or with an
explicit stack.

### 🌍 Real-world analogy

Exploring a cave system alone with a ball of string. At every junction you take the
first unexplored passage and keep going until you hit a dead end, then reel the string
back to the last junction that still has an unexplored passage. You never teleport
between branches — you must finish (or exhaust) one branch before starting the next.
BFS, by contrast, is a whole search party fanning out together.

> 💡 The **frontier** is the set of discovered-but-not-yet-expanded vertices — the
> queue in BFS, the stack in DFS. Its shape is the only real difference between the
> two engines.

```kotlin
// Recursive — clean, but risks stack overflow on deep graphs (see the warning).
fun dfs(node: Int, adjacency: Array<MutableList<Int>>, visited: BooleanArray) {
    visited[node] = true
    for (neighbour in adjacency[node]) {
        if (!visited[neighbour]) dfs(neighbour, adjacency, visited)
    }
}

// Explicit stack — reverse-push neighbours to match recursive adjacency order.
fun dfsIterative(start: Int, adjacency: Array<MutableList<Int>>) {
    val visited = BooleanArray(adjacency.size)
    val stack = ArrayDeque<Int>()
    stack.addLast(start)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()              // LIFO
        if (visited[node]) continue                // may be pushed by several neighbours
        visited[node] = true
        for (index in adjacency[node].lastIndex downTo 0) {  // reverse: last push pops first
            val neighbour = adjacency[node][index]
            if (!visited[neighbour]) stack.addLast(neighbour)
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

**How the recursive code maps to the trace:**

1. Marking `visited[node]` happens on **entry**, so a node is never entered twice.
2. The `for` loop picks one unvisited neighbour, and the recursive call pauses the
   current node until that neighbour's whole branch is complete.
3. The iterative version stores those paused nodes in an explicit LIFO stack instead
   of the JVM call stack.
4. Because a stack reverses insertion order, the iterative code pushes neighbours
   **right-to-left**. For `A:[B,C]` it pushes `C` and then `B`, so `B` pops first and
   the shown order remains `A,B,D,C,E`.

Push `B` then `C` instead and the iterative order becomes `A,C,E,B,D` — still valid
DFS, but no longer the recursive order for that adjacency list.

**BFS vs DFS on this example:** both take `O(V+E)`. BFS is the right choice if the
question asks for the fewest edges from `A`; DFS is often simpler for marking a
component, detecting cycles, or computing values while returning from children.

### The three colours

For richer analyses, track each vertex in one of **three states** rather than a plain
boolean:

- ⚪ **White** — undiscovered.
- 🔘 **Grey** — discovered and **on the current DFS path** (in the recursion stack).
- ⚫ **Black** — fully explored (all descendants finished).

A **back edge** is an edge that points from the vertex you are currently at back to one
of its own ancestors on the active path — in colour terms, an edge into a **grey**
vertex. It is the fingerprint of a cycle, because you can follow the path down from
that ancestor and then take the back edge to return to it.

```mermaid
stateDiagram-v2
    [*] --> White
    White --> Grey: discover (enter DFS)
    Grey --> Black: finish (all children done)
    Grey --> Grey: encountering a GREY node = back edge = cycle
```

> 💡 In a **directed** graph, hitting a **grey** neighbour means you found a back edge
> to an ancestor still on the stack → a **cycle**. This is the cleanest
> directed-cycle test (see [cycle detection](#cycle-detection)).

### Entry / exit times

Stamp each vertex with a **discovery time** `tin[node]` (when it turns grey) and a
**finish time** `tout[node]` (when it turns black) using a global counter. These bracket
the subtree: `ancestor` is an ancestor of `descendant` iff
`tin[ancestor] < tin[descendant] ≤ tout[descendant] < tout[ancestor]`.
Entry/exit times power the [topological sort](#topological-sort) finish-order argument,
bridge/articulation-point algorithms, and Euler tours (see
[ch.20](20-advanced-data-structures.md)).

### ⚠ Stack-depth danger on large graphs

Recursive DFS on a `10⁵`-vertex **path** graph recurses `10⁵` deep and **overflows the
JVM call stack** (typically 512 KB–1 MB, platform-dependent → roughly `10⁴`–`10⁵` frames
depending on frame size). Two fixes:

- **Explicit stack** (the iterative form above) — the traversal lives on the heap.
- **A worker thread with a big stack:**

```kotlin
// Run any deep recursion on a thread whose stack you size yourself.
fun runWithBigStack(body: () -> Unit) {
    val worker = Thread(null, body, "dfs", 1L shl 26)   // 4th arg = 64 MB stack request
    worker.start()
    worker.join()                                       // block until the DFS has finished
}

// Call site: runWithBigStack { dfs(0, adjacency, visited) }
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

> 🏭 **Where this is actually used.** Build tools and package managers run DFS over a
dependency graph to find import cycles, and tracing garbage collectors mark live
objects by depth-first traversal from the roots. Maze generators, constraint solvers
and file-system walkers are all DFS.

> 📖 **Go deeper:** [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) ·
> [15 · Recursion & backtracking](15-recursion-and-backtracking.md)

---

## Cycle detection

Directed and undirected graphs need **different** cycle tests. Mixing them up is a
classic mistake.

### Directed — grey-node back edge

A directed graph has a cycle iff DFS ever reaches a **grey** (on-stack) vertex.

```kotlin
fun hasCycleDirected(vertexCount: Int, adjacency: Array<MutableList<Int>>): Boolean {
    val color = IntArray(vertexCount)               // 0 white, 1 grey, 2 black
    fun dfs(node: Int): Boolean {
        color[node] = 1                             // grey: entering, on the path
        for (neighbour in adjacency[node]) {
            if (color[neighbour] == 1) return true  // back edge to an ancestor → cycle
            if (color[neighbour] == 0 && dfs(neighbour)) return true
        }
        color[node] = 2                             // black: fully explored
        return false
    }
    for (node in 0 until vertexCount) if (color[node] == 0 && dfs(node)) return true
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
fun hasCycleUndirected(vertexCount: Int, adjacency: Array<MutableList<Int>>): Boolean {
    val visited = BooleanArray(vertexCount)
    fun dfs(node: Int, parent: Int): Boolean {
        visited[node] = true
        for (neighbour in adjacency[node]) {
            if (!visited[neighbour]) { if (dfs(neighbour, node)) return true }
            else if (neighbour != parent) return true  // visited & not the parent → cycle
        }
        return false
    }
    for (node in 0 until vertexCount) if (!visited[node] && dfs(node, -1)) return true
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

> ⚠️ With **multi-edges**, the `neighbour != parent` shortcut mis-fires (two parallel
> edges to the parent *are* a cycle) — track the edge id instead of the parent vertex.
> **Union-find** ([ch.20](20-advanced-data-structures.md)) is another clean undirected
> cycle test: if an edge joins two vertices already in the same set, it closes a cycle.

**Kahn's algorithm is another cycle test only for directed graphs:** a directed graph
is acyclic iff Kahn can emit all `V` vertices. Do **not** run Kahn on an undirected
adjacency list—every ordinary undirected edge contributes in-degree at both ends, so
even a two-node tree would incorrectly look blocked. Use parent-aware DFS/BFS or
Union-Find for undirected cycles.

> 🏭 **Where this is actually used.** Build systems and package managers report
"circular dependency" errors by exactly this test, and module bundlers and linkers use
it to reject import cycles. Spreadsheet engines run it to catch circular formula
references before recalculating.

> 📖 **Go deeper:** [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [14 · Graphs — advanced](14-graphs-advanced.md)

> 🔗 **From detecting cycles to ordering work:** Knowing a directed graph has *no* cycle (it is a DAG) immediately unlocks a new guarantee: its vertices can be lined up so every prerequisite appears before the tasks that depend on it. That linearisation is **topological sort**.

---

## Topological sort

> **Scope: directed graphs only.** Topological order and Kahn's in-degree algorithm
> do not apply to undirected graphs.

A **topological order** of a directed graph is a linear ordering of vertices such that
**every edge `from → to` has `from` before `to`**. Think "valid order to take courses
given prerequisites", "build order given dependencies".

> 🌍 **Real-world analogy.** Getting dressed. Socks before shoes, shirt before jumper,
trousers before belt — but socks and shirt have no relationship, so either may come
first. A topological order is any complete get-dressed sequence that never violates a
"before" rule. If someone insisted the belt goes on before the trousers *and* the
trousers before the belt, no sequence exists — that is a cycle.

> **Theorem: a topological order exists iff the graph is a DAG (has no cycle).** A
> cycle `a → b → … → a` is unorderable (each demands the other first). Conversely,
> every DAG has one, because a DAG always has a vertex with **in-degree 0** (a
> source — nothing has to happen before it) — place it, remove it, and the rest is
> still a DAG; repeat.

Two standard algorithms.

### Kahn's algorithm (BFS on in-degrees)

Named after Arthur Kahn, who published it in 1962. For a **directed** graph,
repeatedly emit a vertex whose in-degree has dropped to 0, decrementing its outgoing
neighbours. If you can't emit all `V`, a directed cycle remains.

```kotlin
fun topoSort(vertexCount: Int, adjacency: Array<MutableList<Int>>): IntArray {
    val inDegree = IntArray(vertexCount)
    for (node in 0 until vertexCount) {
        for (neighbour in adjacency[node]) inDegree[neighbour]++
    }
    val queue = ArrayDeque<Int>()
    for (node in 0 until vertexCount) {
        if (inDegree[node] == 0) queue.addLast(node)            // all sources
    }
    val order = IntArray(vertexCount); var emitted = 0          // emitted = how many placed
    while (queue.isNotEmpty()) {
        val node = queue.removeFirst()
        order[emitted++] = node
        for (neighbour in adjacency[node]) {
            if (--inDegree[neighbour] == 0) queue.addLast(neighbour)  // it becomes a source
        }
    }
    // emitted < vertexCount ⇒ leftover cycle ⇒ no order
    return if (emitted == vertexCount) order else IntArray(0)
}
```

**Dry run** on the directed DAG `A→C`, `B→C`, `C→D` (the queue column shows the state
*after* that step's `removeFirst` and any pushes):

| Step | Zero-in-degree queue | Emit | In-degree change | Order |
|------|----------------------|------|------------------|-------|
| seed | `[A,B]` | — | `C=2, D=1` | `[]` |
| 1 | `[B]` | A | `C: 2→1` | `[A]` |
| 2 | `[C]` | B | `C: 1→0` | `[A,B]` |
| 3 | `[D]` | C | `D: 1→0` | `[A,B,C]` |
| 4 | `[]` | D | — | `[A,B,C,D]` |

`emitted == 4 == vertexCount`, so it returns `[A,B,C,D]`. ✓

For `A→B→C→A`, every vertex starts with in-degree 1, so the queue is empty and
`emitted = 0 < V`: return failure. **Cost:** `O(V+E)` time and `O(V)` extra space. DFS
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
fun topoSortDFS(vertexCount: Int, adjacency: Array<MutableList<Int>>): IntArray {
    val color = IntArray(vertexCount)               // 0 white, 1 grey, 2 black
    val order = IntArray(vertexCount)
    var writeIndex = vertexCount - 1                // fill from the back = reverse finish
    fun dfs(node: Int): Boolean {
        color[node] = 1
        for (neighbour in adjacency[node]) {
            if (color[neighbour] == 1) return false // back edge → cycle → no topo order
            if (color[neighbour] == 0 && !dfs(neighbour)) return false
        }
        color[node] = 2
        order[writeIndex--] = node                  // record on FINISH
        return true
    }
    for (node in 0 until vertexCount) {
        if (color[node] == 0 && !dfs(node)) return IntArray(0)
    }
    return order
}
```

On `A→B→C`, DFS finishes `C`, then `B`, then `A`; filling from the back returns
`[A,B,C]`. On `A→B→C→A`, the edge `C→A` sees `A=grey`, so the function returns an
empty array. **Pitfall:** a boolean `visited` version cannot distinguish that back
edge from a harmless edge to a fully finished node.

### 🧠 Why reverse post-order is a valid topological order

Consider any edge `from → to`. When DFS explores `from`, either `to` is undiscovered —
then DFS recurses into `to` and **finishes `to` before returning to finish `from`** — or
`to` is already finished. Either way, in a DAG (no back edges to grey nodes), **`to`
finishes before `from`**: `tout[to] < tout[from]`.

So in *decreasing* finish order `from` precedes `to` — for **every** edge. That is
exactly
the definition of a topological order. ∎ If the graph has a cycle, the three-colour
DFS hits a grey node and rejects before returning an order.

**Course Schedule** (LC 207) is "is it a DAG?" (cycle detection); **Course Schedule
II** (LC 210) is "give a valid order" (topo sort). Both are Kahn's verbatim.

> 🏭 **Where this is actually used.** Build systems topologically sort a task dependency
graph and fail loudly on a cycle — Make, Gradle and Bazel all do this — and package
managers (apt, npm) use it to choose install order. Spreadsheets recalculate cells in
topological order so a formula never reads a stale input.

> 📖 **Go deeper:** [Topological sorting (CP-Algorithms)](https://cp-algorithms.com/graph/topological-sort.html) ·
> [14 · Topological-order DP](14-graphs-advanced.md#topological-order-dp--the-bridge-to-dp)

---

## Connected components

A **connected component** is a maximal set of mutually reachable vertices in an
undirected graph. Counting them, or labelling each vertex's component, is a bread-and-
butter DFS/BFS: **start a fresh traversal from every unvisited vertex; each new start
is a new component.**

> 🌍 **Real-world analogy.** A party where people stand in conversation circles. Pick
anyone, follow every conversation they are part of, then everyone those people talk
to, until no new faces appear — that is one circle. Then look for someone you have not
met yet; they must be the start of a different circle. The number of times you have to
start again is the number of circles.

```kotlin
fun countComponents(vertexCount: Int, edges: Array<IntArray>): Int {
    val adjacency = Array(vertexCount) { mutableListOf<Int>() }
    for ((from, to) in edges) { adjacency[from].add(to); adjacency[to].add(from) }
    val visited = BooleanArray(vertexCount)
    fun dfs(node: Int) {
        visited[node] = true
        for (neighbour in adjacency[node]) if (!visited[neighbour]) dfs(neighbour)
    }
    var components = 0
    for (node in 0 until vertexCount) {
        if (!visited[node]) { components++; dfs(node) }   // new start = new component
    }
    return components
}
```

**Dry run** on `n = 5`, `edges = [[0,1],[1,2],[3,4]]` — two chains and no bridge
between them:

```mermaid
graph LR
    N0("0") --- N1("1") --- N2("2")
    N3("3") --- N4("4")
```

| Outer `node` | `visited[node]` on arrival | Action | `visited[]` after | `components` |
|---|---|---|---|---|
| 0 | false | new start → `dfs(0)` reaches 1, 2 | `[T,T,T,F,F]` | 1 |
| 1 | true | skip — same component | `[T,T,T,F,F]` | 1 |
| 2 | true | skip — same component | `[T,T,T,F,F]` | 1 |
| 3 | false | new start → `dfs(3)` reaches 4 | `[T,T,T,T,T]` | 2 |
| 4 | true | skip — same component | `[T,T,T,T,T]` | 2 |

Returns **2**. ✓ The `components++` fires only on rows where `visited[node]` was still
false, which is exactly once per component.

> 💡 For **incremental** connectivity ("after adding this edge, how many components?"),
> DFS re-runs are wasteful — use **Union-Find**, also called **disjoint set union
> (DSU)**, which merges in near-`O(1)` amortised time. It's the right tool for *Number
> of Provinces* (547), *Redundant Connection* (684), and *Accounts Merge* (721). Full
> treatment in [ch.20 · Advanced data structures](20-advanced-data-structures.md).

Component reasoning drives a family of grid and graph problems:

- **Number of Islands** (200), **Max Area of Island** (695) — components of `1`-cells.
- **Number of Provinces** (547) — components in a friendship matrix.
- **Surrounded Regions** (130) — components of `O` **not** touching the border get
  flipped (start from the border, mark survivors).
- **Graph Valid Tree** (LC 261) — `n` vertices form a tree iff there are **exactly
  `n − 1` edges** *and* the graph is **connected** (one component). The edge count
  rules out extra cycles; connectivity rules out a forest. Check both.

> 🏭 **Where this is actually used.** Computer vision labels connected components to
separate objects from background in a binary image — the same scan that counts islands
counts cells in a microscope photo. Social platforms use it to find isolated clusters,
and network monitoring uses it to spot partitioned segments.

> 📖 **Go deeper:** [USFCA · Connected components](https://www.cs.usfca.edu/~galles/visualization/ConnectedComponent.html) ·
> [20 · Union-Find](20-advanced-data-structures.md)

---

## Bipartite check and graph colouring

A graph is **bipartite** if its vertices split into **two groups** with **no edge
inside a group** — every edge crosses between them. Equivalently, it's **2-colourable**:
you can paint every vertex one of two colours so no edge ever joins two same-coloured
vertices.

> 🌍 **Real-world analogy.** Seating quarrelling relatives at two long tables. Every
quarrel is an edge, and the rule is that the two people in any quarrel must sit at
different tables. Sometimes it works; sometimes three people who all dislike each
other make it impossible — that trio is an odd cycle.

### 🧠 Why bipartite ⟺ no odd cycle

Try to 2-colour with BFS/DFS: colour the start `0`, and every neighbour the opposite
colour. A conflict — an edge whose endpoints want the **same** colour — happens iff
some cycle has **odd length** (walking an odd cycle, the colour you're forced into
clashes when you return to the start). So **bipartite ⟺ no odd-length cycle**, and one
traversal both tests it and produces the 2-colouring.

```mermaid
flowchart LR
    A("A · 0") --- B("B · 1")
    B --- C("C · 0")
    C --- D("D · 1")
    D --- A
    A -. "conflict if A-C present" .- C
```

```kotlin
fun isBipartite(graph: Array<IntArray>): Boolean {
    val vertexCount = graph.size
    val color = IntArray(vertexCount) { -1 }        // -1 uncoloured; 0 / 1 the two sides
    for (start in 0 until vertexCount) {
        if (color[start] != -1) continue            // handle every component
        color[start] = 0
        val queue = ArrayDeque<Int>()
        queue.addLast(start)
        while (queue.isNotEmpty()) {
            val node = queue.removeFirst()
            for (neighbour in graph[node]) {
                if (color[neighbour] == -1) {
                    color[neighbour] = color[node] xor 1   // flip 0↔1
                    queue.addLast(neighbour)
                } else if (color[neighbour] == color[node]) {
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

> 🏭 **Where this is actually used.** Any "split into two non-conflicting sides" task:
assigning jobs to two shifts that must not clash, allocating two radio frequencies to
transmitters that interfere, or checking that a test suite can run in two parallel
groups without two mutually incompatible tests sharing a group.

> 📖 **Go deeper:** [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs)

---

## The grid traversal template

Grids are the most common implicit graph, so bank a reusable template. The **direction
arrays** encode the edges; you compute neighbours instead of storing an `adjacency`
list. Running
a traversal that spreads through a region of same-valued cells like this is usually
called a **flood fill** — the paint-bucket tool in any image editor.

```kotlin
val directions4 = arrayOf(                          // 4-neighbour (orthogonal)
    intArrayOf(-1, 0), intArrayOf(1, 0), intArrayOf(0, -1), intArrayOf(0, 1)
)
val directions8 = arrayOf(                          // 8-neighbour (adds diagonals)
    intArrayOf(-1,-1), intArrayOf(-1,0), intArrayOf(-1,1),
    intArrayOf( 0,-1),                   intArrayOf( 0,1),
    intArrayOf( 1,-1), intArrayOf( 1,0), intArrayOf( 1,1)
)

fun traverse(grid: Array<IntArray>, startRow: Int, startCol: Int) {
    val rows = grid.size; val cols = grid[0].size
    fun dfs(row: Int, col: Int) {
        if (row !in 0 until rows || col !in 0 until cols) return  // bounds check FIRST
        if (grid[row][col] != 1) return                           // wall / already visited
        grid[row][col] = -1                                       // mark visited IN PLACE
        for (direction in directions4) dfs(row + direction[0], col + direction[1])
    }
    dfs(startRow, startCol)
}
```

### ⚠ In-place marking vs a separate `visited` array

| | In-place (`grid[row][col] = -1`) | Separate `BooleanArray` |
|--|------------------------------|--------------------------|
| Extra space | `O(1)` | `O(rows·cols)` |
| Speed | Slightly faster | Slightly slower |
| **Mutates the input** | **Yes** ⚠️ | No |

In-place is the interview default (say *"I'll sink visited cells; I can restore them if
the caller needs the grid intact"*). Use a separate array when the grid is `val`,
shared, or must be preserved. **Order matters:** bounds-check *before* indexing, or you
throw `IndexOutOfBounds`.

### 8-direction and bidirectional variants

*Shortest Path in Binary Matrix* (1091) uses `directions8` with BFS. Long word/state
searches
use **bidirectional BFS** (next section's *Word Ladder*) — two searches grown from the
start and the target, each expanding whichever **frontier** is currently smaller, and
stopping when they meet.

> 🏭 **Where this is actually used.** Flood fill is the paint-bucket tool in image
editors and the "magic wand" selection in photo software. Game engines path-find over
tile grids with the same template, and vision pipelines use it to label connected
regions of pixels.

> 📖 **Go deeper:** [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) ·
> [NeetCode · Graphs](https://neetcode.io/practice)

### Beginner contracts for the named graph algorithms

| Algorithm | What / when | Core steps, why, and a tiny example | Complexity | Alternative / pitfall |
|-----------|-------------|-------------------------------------|------------|-----------------------|
| BFS | Shortest edge count in an unweighted graph | Queue source; mark on enqueue; expand FIFO layers. `A—B—C` gives distances `0,1,2` | `O(V+E)` | DFS reaches nodes but does not guarantee first path is shortest |
| Multi-source BFS | Nearest source or simultaneous spread | Put every source at distance 0; run one BFS. Two fires spread in the same minute | `O(V+E)` | Running one BFS per source repeats work |
| 0-1 BFS | Shortest path when weights are only 0 or 1 | Relax edges; push weight 0 to deque front, weight 1 to back, so costs `0,1` stay distance-ordered | `O(V+E)` | Ordinary BFS ignores weights; Dijkstra handles general non-negative weights |
| Bidirectional BFS | Shortest path when start and target are known and branching is large | Grow the smaller frontier from both ends; stop when they meet. Word Ladder searches from `hit` and `cog` | roughly `O(b^(d/2))` states per side | Harder path reconstruction; use ordinary BFS when the state space is small |
| Recursive DFS | Reachability, components, return-time work | Mark on entry; fully explore one neighbour before the next. `A:[B,C]` visits B's branch first | `O(V+E)`, `O(V)` stack worst case | Deep paths overflow the JVM stack |
| Iterative DFS | DFS without recursion risk | Pop LIFO; reverse-push neighbours if matching recursive order matters — push C then B so B pops first | `O(V+E)`, `O(V)` space | Forward pushes reverse visible order; mark/skip duplicates consistently |
| Directed cycle DFS | Detect a back edge on the active path | White→grey on entry, grey→black on finish; a grey neighbour means a cycle, so `A→B→A` fails | `O(V+E)` | Boolean visited cannot separate active from finished |
| Undirected cycle DFS | Detect a visited neighbour other than the arrival edge | Carry parent; ignore it; any other visited neighbour closes a cycle. The triangle fails at `2—0` | `O(V+E)` | Parallel edges require edge IDs, not only parent vertex |
| Kahn topological sort | Order a **directed** DAG or detect directed cycle | Count in-degrees; queue zeros; emit and decrement outgoing edges. `A→C, B→C` emits A/B before C | `O(V+E)` | Never use on undirected graphs; min-heap gives smallest valid order |
| DFS topological sort | Directed DAG order from finish times | Three-colour DFS; fail on grey edge; write node on finish. `A→B→C` finishes C,B,A and returns A,B,C | `O(V+E)` | Boolean-only code can return nonsense on a cycle |
| Components | Count disconnected undirected groups | Start DFS/BFS at every unvisited vertex; each start adds one. Edges `{0—1}` plus node 2 → two | `O(V+E)` | Union-Find is better for many online edge additions |
| Bipartite colouring | Split an undirected graph into two opposing sides | Colour each component; every edge must join opposite colours. An even cycle passes; a triangle fails | `O(V+E)` | Do not forget disconnected components or self-loops |
| Grid flood fill | Treat cells as implicit graph nodes | Bounds-check; test cell; mark before exploring directions, so one land region is sunk once | `O(rows·cols)` | In-place marking mutates input; recursive flood can overflow |

---

## 📋 Problem set — graphs

Easy → hard; ⭐ = must-do. Six worked in full; the rest as drill cards that explain the
idea without handing you the code.

Before reading any solution below, write its four-line contract yourself: what you are
given, what you must return, the brute force, and the target complexity. Then compare.

### 🧩 Worked: 1. Number of Islands — LC 200 ⭐

🔗 **[LeetCode 200 · Number of Islands](https://leetcode.com/problems/number-of-islands/)** — *Medium · The canonical grid-as-graph problem; expect it at Amazon/Microsoft.*

> 🌍 **Real-world framing:** Counting separate landmasses on a satellite raster, or counting
> distinct cell clusters in a microscope image.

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
    fun sink(row: Int, col: Int) {
        if (row !in 0 until rows || col !in 0 until cols || grid[row][col] != '1') return
        grid[row][col] = '0'                        // sink: mark visited in place
        sink(row-1, col); sink(row+1, col); sink(row, col-1); sink(row, col+1)
    }
    for (row in 0 until rows) for (col in 0 until cols) {
        if (grid[row][col] == '1') { count++; sink(row, col) }   // new island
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
- **Variants:**
  - *Max Area of Island* (695) — identical flood, but `sink` returns the number of
    cells it sank so you can keep a running maximum instead of a count of islands.
  - *Number of Closed Islands* (1254) — an island touching the border is disqualified,
    so flood from every border cell first and only then count what is left.
  - *Surrounded Regions* (130) — the regions you must keep are exactly those reachable
    from the border, so flood inward from the border to mark survivors and flip
    everything else.

### 🧩 Worked: 2. Rotting Oranges — LC 994 ⭐

🔗 **[LeetCode 994 · Rotting Oranges](https://leetcode.com/problems/rotting-oranges/)** — *Medium · The multi-source BFS archetype.*

> 🌍 **Real-world framing:** Modelling how long a contagion, a rumour or a wildfire takes to
> reach every susceptible point when it starts from several places at once.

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
    val queue = ArrayDeque<IntArray>(); var fresh = 0
    for (row in 0 until rows) for (col in 0 until cols) {
        if (grid[row][col] == 2) queue.addLast(intArrayOf(row, col))
        else if (grid[row][col] == 1) fresh++
    }
    if (fresh == 0) return 0
    val directions = arrayOf(
        intArrayOf(1,0), intArrayOf(-1,0), intArrayOf(0,1), intArrayOf(0,-1)
    )
    var minutes = 0
    while (queue.isNotEmpty() && fresh > 0) {
        repeat(queue.size) {                       // snapshot = exactly one minute's cells
            val (row, col) = queue.removeFirst()
            for (direction in directions) {
                val nextRow = row + direction[0]; val nextCol = col + direction[1]
                if (nextRow in 0 until rows && nextCol in 0 until cols &&
                    grid[nextRow][nextCol] == 1) {
                    grid[nextRow][nextCol] = 2
                    fresh--
                    queue.addLast(intArrayOf(nextRow, nextCol))
                }
            }
        }
        minutes++
    }
    return if (fresh == 0) minutes else -1
}
```

- **Code walkthrough:** count fresh cells and seed all sources; snapshot `queue.size`
  to process one minute; mark each fresh neighbour rotten **before enqueueing**;
  decrement `fresh`; after the layer, increment time; leftover fresh cells are
  unreachable.
- **Dry run** on `[[2,1,1],[1,1,0],[0,1,1]]` (row `seed` is the state before the loop):

| Minute | queue at start of the layer | newly rotten | fresh left |
|--------|-----------------------------|--------------|------------|
| seed | `(0,0)` | — | 6 |
| 1 | `(0,0)` | `(0,1),(1,0)` | 4 |
| 2 | `(0,1),(1,0)` | `(0,2),(1,1)` | 2 |
| 3 | `(0,2),(1,1)` | `(2,1)` | 1 |
| 4 | `(2,1)` | `(2,2)` | 0 |

  `fresh == 0`, so it returns **4**. ✓
- **Complexity:** `O(rows · cols)` time and space. **Why it works:** BFS levels equal
  distance-from-nearest-source, which is exactly elapsed minutes; leftover `fresh`
  means unreachable → `-1`.
- **Variants:**
  - *01 Matrix* (542) — same seeding, but the sources are all the `0` cells and you
    write each cell's BFS layer into a distance grid instead of counting minutes.
  - *Walls and Gates* (286) — identical again with gates as the sources; walls are
    simply never enqueued.

### 🧩 Worked: 3. Course Schedule — LC 207 ⭐

🔗 **[LeetCode 207 · Course Schedule](https://leetcode.com/problems/course-schedule/)** — *Medium · Cycle detection / topological sort, phrased as prerequisites.*

> 🌍 **Real-world framing:** Deciding whether a set of module prerequisites can ever be
> completed — the same check a build tool runs before scheduling tasks.

- **Restate:** given course prerequisite pairs, decide whether all courses can be
  completed (i.e. the prerequisite graph has no cycle).
- **Example / expected output:** `numCourses=2`, `[[1,0]]` → `true`;
  `[[1,0],[0,1]]` → `false`.
- **Extracted contract:** pair `[course, prerequisite]` means edge
  `prerequisite → course`; isolated courses count, and duplicate prerequisite pairs are
  handled naturally by Kahn's algorithm (each increments in-degree and adds a parallel
  edge).
- **Extracted clues:** "prerequisites", "dependencies", "ordering", "can you finish".
- **Brute force:** repeatedly scan for a course with all prereqs met and remove it —
  essentially Kahn's, but the naive scan is `O(V²)`.
- **Key insight:** it's a **DAG test**. Kahn's algorithm: if the number of vertices you
  can peel off (in-degree 0, repeatedly) is less than `V`, a cycle blocks completion.
- **Alternatives / trade-offs:** 3-colour DFS detects a back edge with the same
  asymptotics and may be shorter; Kahn's avoids recursion depth and naturally returns
  an order for Course Schedule II. Union-Find is wrong because direction matters.
- **Correctness invariant:** the queue contains exactly courses whose prerequisites have
  all been satisfied (in-degree 0); removing one deletes all of its outgoing prerequisite
  obligations.

```kotlin
fun canFinish(numCourses: Int, prerequisites: Array<IntArray>): Boolean {
    val adjacency = Array(numCourses) { mutableListOf<Int>() }
    val inDegree = IntArray(numCourses)
    for ((course, prerequisite) in prerequisites) {  // must take prerequisite before course
        adjacency[prerequisite].add(course)          // edge prerequisite → course
        inDegree[course]++
    }
    val queue = ArrayDeque<Int>()
    for (course in 0 until numCourses) {
        if (inDegree[course] == 0) queue.addLast(course)
    }
    var taken = 0
    while (queue.isNotEmpty()) {
        val node = queue.removeFirst(); taken++
        for (neighbour in adjacency[node]) {
            if (--inDegree[neighbour] == 0) queue.addLast(neighbour)
        }
    }
    return taken == numCourses                      // all taken ⇒ acyclic ⇒ finishable
}
```

- **Code walkthrough:** build `prerequisite → course` edges and in-degrees; seed every
  zero;
  dequeue a legal next course, count it, decrement its dependents, and enqueue each
  dependent precisely when its final prerequisite disappears.
- **Dry run** on `numCourses = 2`, prereqs `[[1,0]]`:

| Step | queue | indegree | taken |
|------|-------|----------|-------|
| seed | `[0]` | `[0,1]` | 0 |
| take 0 | `[1]` | `[0,0]` | 1 |
| take 1 | `[]` | `[0,0]` | 2 |

  `taken == numCourses` → **true**. ✓ For the 2-cycle `[[1,0],[0,1]]` both in-degrees
  are 1, so the seed queue is empty, `taken` stays 0, and the result is **false**. ✓
- **Complexity:** `O(V + E)` time and space. **Why it works:** Kahn's emits exactly the
  vertices reachable in a valid order; a cycle is a knot none of whose members ever
  reach in-degree 0.
- **Variants:**
  - *Course Schedule II* (210) — identical algorithm, but instead of only counting
    `taken` you record the dequeue sequence and return it (or an empty array if a
    cycle left some course unemitted).
  - *Alien Dictionary* (269) — the edges are not given; you derive them by comparing
    adjacent words and taking the first differing letter pair as an ordering edge,
    then run this same topological sort.

### 🧩 Worked: 4. Clone Graph — LC 133 ⭐

🔗 **[LeetCode 133 · Clone Graph](https://leetcode.com/problems/clone-graph/)** — *Medium · Traversal + a hashmap to break cycles — a pattern that recurs everywhere (deep copy, memoised graph DP).*

> 🌍 **Real-world framing:** Deep-copying an object graph for an undo snapshot, where two
> fields pointing at the same object must still point at the same object afterwards.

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
- **Correctness invariant:** once `clones[current]` is installed, every future edge to
  `current` reuses that one clone; after `dfs(current)` returns, all of `current`'s
  neighbour edges have matching cloned endpoints.

```kotlin
class Node(var `val`: Int) { var neighbors: ArrayList<Node?> = ArrayList() }

fun cloneGraph(node: Node?): Node? {
    if (node == null) return null
    val clones = HashMap<Node, Node>()
    fun dfs(current: Node): Node {
        // already cloned → reuse it; this is what breaks cycles
        clones[current]?.let { existing -> return existing }
        val copy = Node(current.`val`)
        clones[current] = copy                      // register BEFORE recursing
        for (neighbour in current.neighbors) {
            if (neighbour != null) copy.neighbors.add(dfs(neighbour))
        }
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

  Returns `1'`, the root of a new triangle `1'—2'—3'—1'`. ✓ Note that `HashMap` keys on
  `Node`, which does not override `equals`/`hashCode`, so lookup is by object identity
  — exactly what "same original ⇒ same clone" requires.

- **Complexity:** `O(V + E)` time, `O(V)` for the map + recursion. **Why it works:** the
  map guarantees each original is cloned once and its identity is shared, reproducing
  the exact structure including cycles.
- **Variants:**
  - *Copy List with Random Pointer* (138) — the same `HashMap<original, clone>` trick,
    only the "neighbours" are the `next` and `random` pointers of a linked list.
  - *Clone N-ary tree* / weighted graph — identical: the map still breaks revisits, and
    you copy whatever extra payload each edge or node carries.

### 🧩 Worked: 5. Word Ladder — LC 127 ⭐

🔗 **[LeetCode 127 · Word Ladder](https://leetcode.com/problems/word-ladder/)** — *Hard · The definitive "hidden graph" + shortest-path (BFS) problem, with a bidirectional optimisation.*

> 🌍 **Real-world framing:** "Did you mean…?" spelling correction, where you hop between
> real dictionary words one edit at a time and want the fewest hops.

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
  count, and `visited.add(candidate)` marks each dictionary word at its first—and
  therefore shortest—arrival.

```kotlin
fun ladderLength(beginWord: String, endWord: String, wordList: List<String>): Int {
    val dictionary = wordList.toHashSet()
    if (endWord !in dictionary) return 0
    val queue = ArrayDeque<String>(); queue.addLast(beginWord)
    val visited = hashSetOf(beginWord)
    var steps = 1
    while (queue.isNotEmpty()) {
        val levelSize = queue.size
        repeat(levelSize) {                         // one BFS level = one transformation
            val word = queue.removeFirst()
            if (word == endWord) return steps
            val chars = word.toCharArray()
            for (position in chars.indices) {
                val original = chars[position]
                for (letter in 'a'..'z') {
                    if (letter == original) continue
                    chars[position] = letter
                    val candidate = String(chars)
                    // visited.add() returns true only the first time, so this both
                    // tests and marks in one step.
                    if (candidate in dictionary && visited.add(candidate)) {
                        queue.addLast(candidate)
                    }
                }
                chars[position] = original          // restore for the next position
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
- **Dry run** on `begin="hit"`, `end="cog"`, dictionary
  `[hot,dot,dog,lot,log,cog]`:

| Sequence length | frontier |
|-----------------|----------|
| 1 | `hit` |
| 2 | `hot` |
| 3 | `dot, lot` |
| 4 | `dog, log` |
| 5 | `cog` → return 5 |

  `cog` is dequeued while `steps == 5`, so it returns **5**. ✓

- **Complexity:** commonly stated as `O(N · L · 26)` neighbour attempts; including
  `String(chars)` hashing/construction gives `O(N · 26 · L²)` character work in this
  literal implementation. Space is `O(N·L)`. BFS correctness follows from unweighted
  distance layers.
- **Bidirectional BFS (the optimisation):** search **from both ends**, always expanding
  the **smaller** frontier, and stop when the frontiers meet. With branching factor `b`
  and answer depth `d`, unidirectional BFS explores `O(b^d)` but bidirectional explores
  only `O(b^{d/2})` from each side — a massive cut.
- **Variants:**
  - *Word Ladder II* (126) — same BFS to establish each word's layer, but you must also
    keep every predecessor that reached a word at its shortest layer, then DFS backwards
    through those predecessor lists to rebuild all shortest paths.
  - *Minimum Genetic Mutation* (433) — the identical search with an alphabet of four
    bases instead of twenty-six letters.

### 🧩 Worked: 6. Is Graph Bipartite? — LC 785 ⭐

🔗 **[LeetCode 785 · Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/)** — *Medium · Graph 2-colouring, and the odd-cycle characterisation made concrete.*

> 🌍 **Real-world framing:** Splitting a set of tasks across two machines when certain pairs
> must never land on the same one.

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
    val vertexCount = graph.size
    val color = IntArray(vertexCount) { -1 }
    for (start in 0 until vertexCount) {
        if (color[start] != -1) continue
        color[start] = 0
        val queue = ArrayDeque<Int>(); queue.addLast(start)
        while (queue.isNotEmpty()) {
            val node = queue.removeFirst()
            for (neighbour in graph[node]) {
                if (color[neighbour] == -1) {
                    color[neighbour] = color[node] xor 1
                    queue.addLast(neighbour)
                } else if (color[neighbour] == color[node]) return false
            }
        }
    }
    return true
}
```

- **Code walkthrough:** start each uncoloured component at colour 0; BFS its edges;
  assign each new neighbour the opposite colour; reject immediately when an existing
  neighbour has the same colour.
- **Dry run** on the two examples above:

| Graph | Colour evolution | Outcome |
|-------|------------------|---------|
| `0-1-2-3-0` | `0:0, 1:1, 3:1, 2:0` | every edge crosses → `true` ✓ |
| `0-1-2-0` | `0:0, 1:1, 2:1`; edge `1-2` clashes | odd cycle → `false` ✓ |

- **Complexity:** `O(V + E)` time, `O(V)` space. **Why it works:** a proper 2-colouring
  exists iff there is no odd cycle, and BFS colouring finds a conflict exactly when one
  exists.
- **Variants:**
  - *Possible Bipartition* (886) — the input is a list of "these two dislike each
    other" pairs rather than an adjacency list, so build the dislike graph first and
    then run this function unchanged.
  - *Flower Planting With No Adjacent* (1042) — the same colouring idea with four
    colours and a degree bound, so a greedy first-free-colour choice always succeeds.

<a id="the-rest--trigger-table"></a>
### The rest — drill these

Each card states the task, the signal that identifies it, and **why** the approach
works — enough to attempt the problem unaided, without handing you the code.

#### [733 · Flood Fill](https://leetcode.com/problems/flood-fill/) ⭐ — Easy

- **What it asks.** Given a grid of colour values, a starting cell and a new colour,
  repaint the starting cell and every cell connected to it 4-directionally that shares
  the starting cell's original colour; return the grid.
- **Signal.** "Fill connected same-colour region" — one seed, one region, a repaint.
- **Approach.** Record the start cell's original colour *first*, because you are about
  to overwrite it and every later comparison depends on it. Then DFS or BFS from the
  seed: recolour the current cell and recurse into the four neighbours that still hold
  the original colour. Recolouring before recursing is what marks a cell visited — no
  separate `visited` array is needed.
- **Complexity.** `O(rows·cols)` time, `O(rows·cols)` worst-case recursion.
- **Watch out.** If the new colour equals the original, every neighbour still matches
  after repainting and the search never terminates. Return early in that case.

#### [463 · Island Perimeter](https://leetcode.com/problems/island-perimeter/) — Easy

- **What it asks.** Given a binary grid containing exactly one island of `1` cells,
  return the length of that island's perimeter.
- **Signal.** "Perimeter of a region" — geometry over a region, not a traversal.
- **Approach.** A perimeter edge is simply a side of a land cell that does not touch
  another land cell. So no traversal is needed: scan every cell and, for each land
  cell, add 1 for each of its four sides whose neighbour is water or off the grid.
  Every perimeter side is therefore counted by exactly one cell. Equivalent counting:
  add 4 per land cell, then subtract 2 for each adjacent land pair, inspecting only
  the right and down neighbour so each pair is seen once.
- **Complexity.** `O(rows·cols)` time, `O(1)` space.

#### [1971 · Find if Path Exists in Graph](https://leetcode.com/problems/find-if-path-exists-in-graph/) — Easy

- **What it asks.** Given `n` vertices, an undirected edge list, a source and a
  destination, return whether any path connects them.
- **Signal.** "Are `source` and `destination` connected?" — pure reachability, no
  distance required.
- **Approach.** Build the adjacency list, then DFS or BFS from the source with a
  `visited` array, and report whether the destination was ever marked. Either engine
  works because you only need "reached at all", not "reached soonest". Union-Find is
  the better choice if many such queries share one edge set: union every edge once,
  then each query is a near-constant `find(source) == find(destination)`.
- **Complexity.** `O(V + E)`.

#### [841 · Keys and Rooms](https://leetcode.com/problems/keys-and-rooms/) — Medium

- **What it asks.** Rooms `0..n-1` are locked except room `0`; each room holds keys to
  other rooms. Return whether you can visit every room.
- **Signal.** "Can you visit all rooms?" — reachability from a fixed start, measured
  against the whole vertex set.
- **Approach.** The key lists *are* the adjacency list: the keys in room `i` are room
  `i`'s out-neighbours. DFS or BFS from room 0, marking each room the first time you
  enter, then answer "did I mark all `n`?". Collecting a key you already hold changes
  nothing about the future, which is precisely why the room number alone is a
  sufficient node and a plain `visited` array suffices.
- **Complexity.** `O(V + E)`, where `E` is the total number of keys.

#### [695 · Max Area of Island](https://leetcode.com/problems/max-area-of-island/) ⭐ — Medium

- **What it asks.** In a binary grid, return the number of cells in the largest
  4-directionally connected group of `1`s, or `0` if there is none.
- **Signal.** "Largest region" — the Number of Islands scan, but you need each
  region's size rather than a count of regions.
- **Approach.** Make the flood *return a value*: an out-of-bounds or water cell
  contributes `0`; otherwise sink the cell and return `1 +` the sum of the four
  recursive calls. Sinking before recursing guarantees each cell is added exactly
  once, so the returned sum is the region's true area. Take the maximum over every
  scan start.
- **Complexity.** `O(rows·cols)`.

#### [547 · Number of Provinces](https://leetcode.com/problems/number-of-provinces/) ⭐ — Medium

- **What it asks.** Given an `n × n` matrix where `isConnected[i][j] == 1` means cities
  `i` and `j` are directly connected, return the number of provinces (connected
  groups).
- **Signal.** "Friend circles / components" — components presented as a matrix.
- **Approach.** Identical to [counting components](#connected-components); the only
  difference is that a vertex's neighbours are found by scanning a whole matrix row
  instead of reading a short list. Start a DFS at every unvisited city and count the
  starts, because one start consumes exactly one whole province. Union-Find is equally
  natural: union `i` with each `j` where the entry is `1`, then count distinct roots.
- **Complexity.** `O(V²)` — the matrix itself has `V²` entries, so you cannot do better.

#### [130 · Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) — Medium

- **What it asks.** In a board of `'X'` and `'O'`, flip to `'X'` every `'O'` region
  that is completely surrounded by `'X'`. Regions touching the border survive.
- **Signal.** "Capture regions not on the border" — a negated condition.
- **Approach.** Testing "is this region surrounded?" directly is awkward, so invert it:
  a region survives **iff** it touches the border. Flood from every `'O'` on the four
  borders and mark those cells with a temporary symbol. Afterwards every remaining
  `'O'` is enclosed by definition, so flip it; restore each temporary mark to `'O'`.
- **Complexity.** `O(rows·cols)`.

#### [417 · Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) ⭐ — Medium

- **What it asks.** Given a matrix of heights, return every cell from which water can
  reach both the top/left (Pacific) and the bottom/right (Atlantic) edges, where water
  flows only to an equal-or-lower neighbour.
- **Signal.** "Reaches both oceans" — reachability to two targets at once.
- **Approach.** Searching forward from every cell repeats enormous work. Reverse the
  edges instead: starting from an ocean's border cells, walk **uphill** — to any
  neighbour of equal or greater height — which marks exactly the cells that could have
  drained into that ocean. Run this once per ocean to get two boolean grids, then
  return the cells that are true in both.
- **Complexity.** `O(rows·cols)`.

#### [542 · 01 Matrix](https://leetcode.com/problems/01-matrix/) ⭐ — Medium

- **What it asks.** Given a binary matrix, return a matrix giving each cell's distance
  to the nearest `0`.
- **Signal.** "Distance to nearest 0" — nearest of *many* sources.
- **Approach.** [Multi-source BFS](#multi-source-bfs). Seed the queue with **every**
  `0` at distance 0 and leave every `1` unvisited, then expand normally. Because all
  sources occupy the same first layer, the first time BFS reaches a cell it has
  arrived via the closest `0` — this is the super-source argument made concrete.
- **Complexity.** `O(rows·cols)`.
- **Watch out.** A separate BFS from each `1` is `O((rows·cols)²)` and will exceed the
  time limit.

#### [286 · Walls and Gates](https://leetcode.com/problems/walls-and-gates/) 🔒 — Medium

- **What it asks.** Given a grid of walls (`-1`), gates (`0`) and empty rooms (`INF`),
  fill each empty room with the distance to its nearest gate.
- **Signal.** "Distance to nearest gate" — the same shape as *01 Matrix*.
- **Approach.** Multi-source BFS seeded from every gate. Never enqueue a wall, and
  only overwrite a room that still holds `INF` — that test doubles as the visited
  check, so no extra array is needed. Unreachable rooms simply keep `INF`.
- **Complexity.** `O(rows·cols)`.

#### [1091 · Shortest Path in Binary Matrix](https://leetcode.com/problems/shortest-path-in-binary-matrix/) — Medium

- **What it asks.** In a binary matrix, return the number of cells on the shortest
  clear path from the top-left to the bottom-right, moving in any of 8 directions, or
  `-1` if none exists.
- **Signal.** "Shortest 8-directional path" — shortest, unweighted, on a grid.
- **Approach.** BFS with `directions8` in place of `directions4`. A diagonal move still
  costs 1, so
  the graph remains unweighted and BFS layers are the answer. Count **cells**, not
  steps: the start cell already counts as 1.
- **Complexity.** `O(rows·cols)`.
- **Watch out.** Return `-1` immediately if the start or the end cell is blocked — the
  BFS would otherwise report a path that does not exist.

#### [210 · Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) ⭐ — Medium

- **What it asks.** Given `numCourses` and prerequisite pairs, return any valid order
  in which all courses can be taken, or an empty array if that is impossible.
- **Signal.** "Valid ordering" — the constructive version of *Course Schedule*.
- **Approach.** [Kahn's algorithm](#kahns-algorithm-bfs-on-in-degrees) unchanged;
  instead of only counting emissions, append each dequeued course to an output array.
  Every emitted course had in-degree 0 at that moment, meaning all its prerequisites
  were already emitted — which is exactly the ordering guarantee. If fewer than
  `numCourses` were emitted, a cycle remains and you return an empty array.
- **Complexity.** `O(V + E)`.

#### [802 · Find Eventual Safe States](https://leetcode.com/problems/find-eventual-safe-states/) — Medium

- **What it asks.** In a directed graph, return in ascending order every node from
  which **every** path ends at a terminal node (one with no outgoing edges) — that is,
  no path can ever get stuck in a cycle.
- **Signal.** "Nodes on no cycle" — a property over all outgoing paths, not one path.
- **Approach.** A node is safe iff *all* its successors are safe, and terminal nodes
  are safe for free. That recursion runs backwards, so reverse every edge and run
  Kahn's from the terminals: peeling a node off tells each predecessor that one more
  of its obligations is discharged, and a predecessor becomes safe when its remaining
  out-degree hits 0. Three-colour DFS is the alternative — a node is unsafe exactly
  when its exploration reaches a grey node.
- **Complexity.** `O(V + E)`.

#### [207 · Course Schedule](https://leetcode.com/problems/course-schedule/) ⭐ — Medium

- **What it asks.** Given `numCourses` and prerequisite pairs, decide whether all
  courses can be completed.
- **Signal.** "Can finish / no cycle" — feasibility only, no order required.
- **Approach.** It is a DAG test: feasible iff the prerequisite graph is acyclic.
  Fully worked as **worked problem 3** above, with the Kahn's implementation and trace.
- **Complexity.** `O(V + E)`.

#### [261 · Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 — Medium

- **What it asks.** Given `n` vertices and an undirected edge list, decide whether they
  form a tree.
- **Signal.** "Is it a tree" — two conditions hiding as one.
- **Approach.** A tree is a connected acyclic graph, and on `n` vertices those two
  conditions collapse into a pair of cheap checks: **exactly `n − 1` edges** *and*
  **connected**. The edge count rules out any extra cycle (a connected graph with `n`
  or more edges must contain one); the connectivity check rules out a forest. Test the
  count first, then run one DFS/BFS from vertex 0 and confirm it reaches all `n`.
- **Complexity.** `O(V + E)`.
- **Watch out.** Checking only one of the two conditions is the classic failure — a
  triangle plus an isolated vertex has `n − 1` edges and is not a tree.

#### [684 · Redundant Connection](https://leetcode.com/problems/redundant-connection/) — Medium

- **What it asks.** A graph was built by adding exactly one extra edge to a tree.
  Return the edge that can be removed so a tree remains; if several qualify, the one
  latest in the input.
- **Signal.** "Edge that creates a cycle".
- **Approach.** Process the edges in the given order with Union-Find. A normal tree
  edge joins two different sets and merges them. The first edge whose two endpoints
  are *already* in the same set must be closing a cycle, and since only one extra edge
  exists, that edge is the answer. Scanning in input order satisfies the "latest"
  rule automatically.
- **Complexity.** Near `O(V α(V))`, where `α` is the inverse Ackermann function —
  effectively constant for any realistic input.

#### [323 · Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) 🔒 — Medium

- **What it asks.** Given `n` vertices and an undirected edge list, return how many
  connected components the graph has.
- **Signal.** "How many components".
- **Approach.** Exactly the [`countComponents`](#connected-components) routine: build
  the adjacency list, then start a DFS/BFS at each still-unvisited vertex and count
  the starts, because one start consumes exactly one whole component. Union-Find
  alternative: begin with `n` sets, union each edge, and the answer is `n` minus the
  number of unions that actually merged two different sets.
- **Complexity.** `O(V + E)`.

#### [797 · All Paths From Source to Target](https://leetcode.com/problems/all-paths-from-source-to-target/) — Medium

- **What it asks.** Given a DAG as an adjacency list, return every path from node `0`
  to node `n − 1`.
- **Signal.** "List all paths in a DAG" — enumerate, not count and not minimise.
- **Approach.** This is backtracking, not a visited-set traversal. Append the current
  node to a path list, recurse into each neighbour, then remove it on the way out so
  sibling branches start from a clean path. Deliberately use **no** `visited` array:
  the graph is acyclic so you cannot loop, and the same node legitimately appears on
  many different paths — a visited array would suppress most of the answers.
- **Complexity.** `O(2^V · V)` in the worst case, simply because that many paths can
  exist.

#### [785 · Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) ⭐ — Medium

- **What it asks.** Decide whether an undirected graph's vertices can be split into two
  sets with every edge crossing between them.
- **Signal.** "Two sides, no internal edge".
- **Approach.** BFS/DFS 2-colouring, one pass per component; a same-colour edge reveals
  an odd cycle. Fully worked as **worked problem 6** above.
- **Complexity.** `O(V + E)`.

#### [886 · Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) — Medium

- **What it asks.** Given `n` people and a list of mutually disliked pairs, decide
  whether everyone can be split into two groups with no disliked pair together.
- **Signal.** "Split people, keep enemies apart".
- **Approach.** Each dislike is an undirected edge and "different groups" is "different
  colours", so this is the bipartite test verbatim once you build the dislike
  adjacency list from the pairs. Colour every component, since the dislike graph is
  usually disconnected. It is impossible exactly when some cycle of dislikes has odd
  length — three people who all dislike each other being the smallest case.
- **Complexity.** `O(V + E)`.

#### [133 · Clone Graph](https://leetcode.com/problems/clone-graph/) ⭐ — Medium

- **What it asks.** Return a deep copy of a connected undirected graph given one node
  reference.
- **Signal.** "Deep copy a graph".
- **Approach.** Traversal plus a `HashMap<original, clone>` registered *before*
  recursing, so a cycle finds the in-progress clone instead of looping. Fully worked
  as **worked problem 4** above.
- **Complexity.** `O(V + E)`.

#### [994 · Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) ⭐ — Medium

- **What it asks.** Return the minutes until no fresh orange remains as rot spreads
  from every rotten cell each minute, or `-1` if some fresh orange is unreachable.
- **Signal.** "Spread from many sources".
- **Approach.** Multi-source BFS where one BFS layer equals one minute. Fully worked as
  **worked problem 2** above.
- **Complexity.** `O(rows·cols)`.

#### [752 · Open the Lock](https://leetcode.com/problems/open-the-lock/) — Medium

- **What it asks.** Starting from `"0000"` on a four-wheel lock, return the fewest
  single-notch turns needed to reach a target, never passing through a listed deadend
  combination, or `-1`.
- **Signal.** "Fewest wheel turns" — fewest moves over states.
- **Approach.** The implicit graph designed [earlier in the
  chapter](#the-implicit-graph): a node is the four-character display, an edge is
  turning one wheel one notch in either direction, giving 8 neighbours with `9`
  wrapping to `0`. Every move costs 1, so BFS layers are the answer. Load the deadends
  into the visited set *before* starting and they are skipped for free.
- **Complexity.** `O(10⁴ · 8)` states and transitions.
- **Watch out.** Check whether `"0000"` is itself a deadend before seeding the queue.

#### [433 · Minimum Genetic Mutation](https://leetcode.com/problems/minimum-genetic-mutation/) — Medium

- **What it asks.** Given a start gene, an end gene and a bank of valid genes (each 8
  characters over `A`, `C`, `G`, `T`), return the fewest single-character mutations
  needed to get from start to end, or `-1`.
- **Signal.** "One base change at a time" — *Word Ladder* with a four-letter alphabet.
- **Approach.** The same BFS: a node is a gene string, an edge changes one position to
  one of the other three bases and keeps only results present in the bank. Mark on
  enqueue; the layer at which the end gene is dequeued is the answer.
- **Complexity.** `O(N · L · 4)` candidate generations for `N` bank genes of length `L`.

#### [909 · Snakes and Ladders](https://leetcode.com/problems/snakes-and-ladders/) — Medium

- **What it asks.** On an `n × n` board numbered in boustrophedon (zig-zag) order, roll
  a die `1..6` each turn from square 1; landing on a snake or ladder moves you to its
  destination. Return the fewest rolls to reach square `n²`, or `-1`.
- **Signal.** "Fewest dice rolls" — fewest moves, therefore BFS.
- **Approach.** A node is a board square `1..n²`; the edges out of it are the up-to-six
  squares reachable by one roll, each redirected once if it carries a snake or ladder.
  Every roll costs 1, so BFS layers give the answer. The fiddly part is converting a
  square number into a `(row, col)` on the zig-zag board — write that as its own
  helper and test it separately.
- **Complexity.** `O(n²)`.
- **Watch out.** A snake or ladder is followed only once per roll; do not chase a chain
  of them.

#### [1306 · Jump Game III](https://leetcode.com/problems/jump-game-iii/) — Medium

- **What it asks.** Given an array and a start index, from index `i` you may jump to
  `i + arr[i]` or `i - arr[i]`. Return whether you can reach any index holding `0`.
- **Signal.** "Reach a zero via ± jumps" — reachability over index states.
- **Approach.** The array is an implicit graph: a node is an index, and its edges are
  the two jumps that stay in bounds. Run BFS or DFS from the start with a `visited`
  array over indices, returning true the moment you stand on a zero. The `visited`
  array is what stops two indices bouncing off each other forever.
- **Complexity.** `O(n)` — each index is entered at most once.

#### [127 · Word Ladder](https://leetcode.com/problems/word-ladder/) ⭐ — Hard

- **What it asks.** Return the length of the shortest one-letter-at-a-time
  transformation sequence from `beginWord` to `endWord` through dictionary words, or
  `0`.
- **Signal.** "Shortest word transformation".
- **Approach.** Nodes are words and edges are one-letter differences, so BFS layers
  give the fewest steps. Fully worked as **worked problem 5** above.
- **Complexity.** `O(N · 26 · L²)` character work for the literal `String(chars)`
  implementation shown there.

#### [126 · Word Ladder II](https://leetcode.com/problems/word-ladder-ii/) — Hard

- **What it asks.** Return **all** shortest transformation sequences from `beginWord`
  to `endWord`, not merely the length.
- **Signal.** "All shortest transformations".
- **Approach.** Two phases. Phase one is ordinary layered BFS, but instead of a single
  visited set you record for each word the layer it was first reached at **and** every
  predecessor that reached it at that layer. Phase two walks those predecessor lists
  backwards from `endWord`, emitting each complete chain. Splitting it this way is what
  stops the search degenerating into exhaustive DFS over all paths.
- **Complexity.** The BFS matches *Word Ladder*; the output itself can be exponential
  in the number of shortest paths.
- **Watch out.** Remove a layer's words from the dictionary only *after* finishing that
  whole layer, or you will delete a word that another word in the same layer still
  needs as a predecessor.

#### [269 · Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) 🔒 — Hard

- **What it asks.** Given words sorted according to an unknown alphabet, return a
  possible ordering of that alphabet, or `""` if the input is inconsistent.
- **Signal.** "Letter order from sorted words".
- **Approach.** Sorted order tells you about *adjacent* word pairs only. Compare words
  `i` and `i + 1` character by character; the first position where they differ yields
  exactly one edge `first → second`, and nothing after that position is constrained.
  Those edges are the whole graph, over the set of letters that appear; a topological
  sort of it is the answer, and `""` if the sort leaves letters unemitted (a cycle).
- **Complexity.** `O(total characters)`.
- **Watch out.** If a word is a strict prefix of the word *before* it (`"abc"` then
  `"ab"`), the input is invalid and no ordering exists. That case produces no edge, so
  you must test for it explicitly.

#### [773 · Sliding Puzzle](https://leetcode.com/problems/sliding-puzzle/) — Hard

- **What it asks.** On a 2×3 board holding tiles `1..5` and one blank `0`, each move
  swaps the blank with an adjacent tile. Return the fewest moves to reach `"123450"`,
  or `-1`.
- **Signal.** "Fewest slides to solve" — fewest moves over configurations.
- **Approach.** A node is the whole board serialised as a six-character string; an edge
  swaps the blank with a neighbouring position. Precompute, for each of the six
  positions, which positions are adjacent, so generating neighbours is a table lookup
  rather than coordinate arithmetic. Every move costs 1, so BFS layers give the answer
  — and the entire state space is only `6! = 720` boards.
- **Complexity.** `O(states)`, bounded by 720 here.

**⭐ Must-do core:** 733, 695, 547, 417, 542, 210, 207, 785, 133, 994, 127 — plus
*Number of Islands* (200) from the worked set.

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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 126 | [Word Ladder II](https://leetcode.com/problems/word-ladder-ii/) | [AlgoMonster #126](https://algo.monster/liteproblems/126) | Hard | Drill card — layered BFS predecessor DAG + reverse DFS |
| 127 | [Word Ladder](https://leetcode.com/problems/word-ladder/) | [AlgoMonster #127](https://algo.monster/liteproblems/127) | Hard | ⭐ 🧩 Worked — implicit word graph + shortest-path BFS |
| 130 | [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | [AlgoMonster #130](https://algo.monster/liteproblems/130) | Medium | Drill card — border-seeded flood fill to mark survivors |
| 133 | [Clone Graph](https://leetcode.com/problems/clone-graph/) | [AlgoMonster #133](https://algo.monster/liteproblems/133) | Medium | ⭐ 🧩 Worked — DFS + `HashMap<original, clone>` cycle breaker |
| 138 | [Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | [AlgoMonster #138](https://algo.monster/liteproblems/138) | Medium | Variant of 133 — `original → clone` map over `next` and `random` |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | ⭐ 🧩 Worked — 4-directional grid flood-fill component count |
| 207 | [Course Schedule](https://leetcode.com/problems/course-schedule/) | [AlgoMonster #207](https://algo.monster/liteproblems/207) | Medium | ⭐ 🧩 Worked — Kahn's in-degree DAG feasibility check |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | [AlgoMonster #210](https://algo.monster/liteproblems/210) | Medium | ⭐ Drill + template — Kahn's topological ordering emission |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 | [AlgoMonster #261](https://algo.monster/liteproblems/261) | Medium | Drill card — connected + `n − 1` edges |
| 269 | [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) 🔒 | [AlgoMonster #269](https://algo.monster/liteproblems/269) | Hard | Drill card — derive adjacent-word letter edges + topological sort |
| 286 | [Walls and Gates](https://leetcode.com/problems/walls-and-gates/) 🔒 | [AlgoMonster #286](https://algo.monster/liteproblems/286) | Medium | Drill card — multi-source BFS seeded from every gate |
| 323 | [Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) 🔒 | [AlgoMonster #323](https://algo.monster/liteproblems/323) | Medium | Drill + template — component-counting DFS/BFS (or Union-Find) |
| 365 | [Water and Jug Problem](https://leetcode.com/problems/water-and-jug-problem/) | [AlgoMonster #365](https://algo.monster/liteproblems/365) | Medium | Implicit-graph table — `(jug1, jug2)` state transitions |
| 417 | [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) | [AlgoMonster #417](https://algo.monster/liteproblems/417) | Medium | ⭐ Drill card — reverse uphill flood from both ocean borders |
| 433 | [Minimum Genetic Mutation](https://leetcode.com/problems/minimum-genetic-mutation/) | [AlgoMonster #433](https://algo.monster/liteproblems/433) | Medium | Drill card — shortest-path BFS over 4-base gene strings |
| 463 | [Island Perimeter](https://leetcode.com/problems/island-perimeter/) | [AlgoMonster #463](https://algo.monster/liteproblems/463) | Easy | Drill card — count exposed water/border cell edges |
| 542 | [01 Matrix](https://leetcode.com/problems/01-matrix/) | [AlgoMonster #542](https://algo.monster/liteproblems/542) | Medium | ⭐ Drill card — multi-source BFS seeded from all `0` cells |
| 547 | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | [AlgoMonster #547](https://algo.monster/liteproblems/547) | Medium | ⭐ Drill card — connected components on an adjacency matrix |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | [AlgoMonster #684](https://algo.monster/liteproblems/684) | Medium | Drill card — first cycle-closing edge via Union-Find |
| 695 | [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | [AlgoMonster #695](https://algo.monster/liteproblems/695) | Medium | ⭐ Drill card — flood fill returning component cell count |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | [AlgoMonster #721](https://algo.monster/liteproblems/721) | Medium | Connected-components note — Union-Find / DFS over shared emails |
| 733 | [Flood Fill](https://leetcode.com/problems/flood-fill/) | [AlgoMonster #733](https://algo.monster/liteproblems/733) | Easy | ⭐ Drill card — single-seed same-colour grid repaint |
| 752 | [Open the Lock](https://leetcode.com/problems/open-the-lock/) | [AlgoMonster #752](https://algo.monster/liteproblems/752) | Medium | Drill + section example — BFS over 4-wheel states avoiding deadends |
| 773 | [Sliding Puzzle](https://leetcode.com/problems/sliding-puzzle/) | [AlgoMonster #773](https://algo.monster/liteproblems/773) | Hard | Drill card — BFS over serialised `2 × 3` board configurations |
| 785 | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | [AlgoMonster #785](https://algo.monster/liteproblems/785) | Medium | ⭐ 🧩 Worked — BFS/DFS 2-colouring odd-cycle check |
| 797 | [All Paths From Source to Target](https://leetcode.com/problems/all-paths-from-source-to-target/) | [AlgoMonster #797](https://algo.monster/liteproblems/797) | Medium | Drill card — DAG path backtracking without a `visited` set |
| 802 | [Find Eventual Safe States](https://leetcode.com/problems/find-eventual-safe-states/) | [AlgoMonster #802](https://algo.monster/liteproblems/802) | Medium | Drill card — reverse-edge Kahn's from terminal nodes (or 3-colour DFS) |
| 841 | [Keys and Rooms](https://leetcode.com/problems/keys-and-rooms/) | [AlgoMonster #841](https://algo.monster/liteproblems/841) | Medium | Drill card — single-source reachability from room `0` |
| 864 | [Shortest Path to Get All Keys](https://leetcode.com/problems/shortest-path-to-get-all-keys/) | [AlgoMonster #864](https://algo.monster/liteproblems/864) | Hard | Implicit-graph state example — `(row, col, keyBitmask)` BFS |
| 886 | [Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) | [AlgoMonster #886](https://algo.monster/liteproblems/886) | Medium | Drill card — 2-colouring on the undirected dislike graph |
| 909 | [Snakes and Ladders](https://leetcode.com/problems/snakes-and-ladders/) | [AlgoMonster #909](https://algo.monster/liteproblems/909) | Medium | Drill card — unweighted BFS over boustrophedon board squares |
| 994 | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | [AlgoMonster #994](https://algo.monster/liteproblems/994) | Medium | ⭐ 🧩 Worked — simultaneous multi-source BFS by minute layers |
| 1042 | [Flower Planting With No Adjacent](https://leetcode.com/problems/flower-planting-with-no-adjacent/) | [AlgoMonster #1042](https://algo.monster/liteproblems/1042) | Medium | Variant of 785 — greedy 4-colouring on degree-`≤ 3` graphs |
| 1091 | [Shortest Path in Binary Matrix](https://leetcode.com/problems/shortest-path-in-binary-matrix/) | [AlgoMonster #1091](https://algo.monster/liteproblems/1091) | Medium | Drill card — 8-directional grid BFS counting path cells |
| 1254 | [Number of Closed Islands](https://leetcode.com/problems/number-of-closed-islands/) | [AlgoMonster #1254](https://algo.monster/liteproblems/1254) | Medium | Variant of 200 — border flood fill first, then count remaining islands |
| 1306 | [Jump Game III](https://leetcode.com/problems/jump-game-iii/) | [AlgoMonster #1306](https://algo.monster/liteproblems/1306) | Medium | Drill card — index-state BFS/DFS over `i ± arr[i]` jumps |
| 1971 | [Find if Path Exists in Graph](https://leetcode.com/problems/find-if-path-exists-in-graph/) | [AlgoMonster #1971](https://algo.monster/liteproblems/1971) | Easy | Drill card — undirected source-to-destination reachability |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) | [README](README.md) | [14 · Graphs — Advanced](14-graphs-advanced.md) |
