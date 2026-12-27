# 13 · Graphs — Fundamentals

> **Things, and the connections between them.** People and friendships, cities and roads, tasks and what they depend on. Two ways of exploring such a network, one going wide and one going deep, solve most of the problems.

You need a queue and a stack from [chapter 09](09-stacks-and-queues.md), recursion from the first part of [chapter 15](15-recursion-and-backtracking.md), and trees from [chapter 11](11-trees-and-bst.md). A tree is a graph with no loops. What changes here is that you can arrive at the same place by two routes.

**First reading:** from here through BFS, DFS, connected components, grids and the implicit graph, then cycle detection and Kahn's algorithm, with worked problems 1–4. **Second reading:** 0-1 BFS, entry and exit times, topological order by DFS, the bipartite check, and worked problems 5 and 6. Costs on the edges are the subject of [chapter 14](14-graphs-advanced.md).

**In this chapter:**
[A first graph](#a-first-graph) ·
[Vocabulary](#vocabulary) ·
[Representations](#representations) ·
[Breadth-first search](#breadth-first-search-bfs) ·
[Depth-first search](#depth-first-search-dfs) ·
[Connected components](#connected-components) ·
[Grid traversal template](#the-grid-traversal-template) ·
[Multi-source BFS](#multi-source-bfs) ·
[The implicit graph](#the-implicit-graph) ·
[Cycle detection](#cycle-detection) ·
[Topological sort](#topological-sort) ·
[Bipartite check](#bipartite-check-and-graph-colouring) ·
[Decode the question](#-decode-the-question-before-choosing-a-graph-engine) ·
[Problem set](#-problem-set--graphs) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## A first graph

Six people, and who has whose phone number:

```mermaid
graph LR
    Ana --- Ben
    Ana --- Cem
    Ben --- Cem
    Cem --- Dia
    Eve --- Fay
```

Ana hears a rumour and tells everyone she knows, and they do the same. Who ends up hearing it?

**First attempt.** "To spread from a person, spread from each of their contacts." That is how we walked a tree. But Ana calls Ben, Ben calls Ana, Ana calls Ben, and the program never ends. In a tree there was only one way to reach each node. Here there are loops.

**The repair** is what people do: do not tell somebody who has already heard. Keep a set of those who have heard, and a list of those who still have calls to make.

```kotlin
fun whoHears(start: String, contacts: Map<String, List<String>>): Set<String> {
    val heard = linkedSetOf(start)
    val toCall = ArrayDeque(listOf(start))
    while (toCall.isNotEmpty()) {
        val person = toCall.removeFirst()
        for (contact in contacts[person].orEmpty()) {
            if (heard.add(contact)) toCall.addLast(contact)    // add() is false if already there
        }
    }
    return heard
}
```

| Making calls | Tells | Already knew | Still to make calls |
|---|---|---|---|
| Ana | Ben, Cem | | Ben, Cem |
| Ben | | Ana, Cem | Cem |
| Cem | Dia | Ana, Ben | Dia |
| Dia | | Cem | nobody |

Ana, Ben, Cem and Dia hear it. Eve and Fay never do, because no chain of contacts leads to them.

This small function is the core of the chapter. It took people from the *front* of the list, so everyone Ana knows is called before anyone further away. Take from the *back* instead, and the newest find is followed up first, so the search goes deep before it goes wide. Those are the ideas of **breadth-first** and **depth-first** search. (For a true depth-first order, one more detail is needed; it comes in the DFS section.) Everything else here is a use of one or the other.

---

## Vocabulary

A **graph** `G = (V, E)` is a set of **vertices** `V` joined by **edges** `E`. In formulas, `V` and `E` also stand for *how many* there are: above, `V = 6` and `E = 5`.

- A **vertex** (used interchangeably with **node** throughout this guide) is one thing
  in the system: a city, a course, a grid cell, a word.
- An **edge** is one permitted connection between two vertices: a road, a
  prerequisite, a legal move.

The first five rows are enough to begin with; come back for the others when they are used.

| Term | Meaning |
|------|---------|
| **Directed** | Edges have a direction: `A → B` ≠ `B → A`. Following an edge backwards is not allowed. (Twitter "follows".) |
| **Undirected** | Edges are symmetric: `A — B` means both ways. (Facebook "friends".) |
| **Weighted** | Each edge carries a cost/length (distance, price, time). Unweighted = every edge costs 1. |
| **Degree** | Number of edges at a vertex. Directed graphs split it into **in-degree** (edges arriving at the vertex) and **out-degree** (edges leaving it). |
| **Path** | A sequence of vertices connected by edges. **Simple** = no repeated vertex. |
| **Cycle** | A path that returns to its start without using any edge twice. (So `A — B — A` along one undirected edge is not a cycle.) A graph with no cycle is **acyclic**. |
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

A program needs the connections in memory. There are three common ways, and they differ in which question they answer quickly: "who are this node's neighbours?" or "are these two connected?". Throughout, vertices are numbered `0` to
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

Traversals ask for neighbours, so the **adjacency list** is the default. The matrix is worth its `V²` memory when the graph is small or nearly every pair is connected, or when you keep asking "is there an edge between these two?". To see the difference: 100,000 users with 50 friends each need 5 million list entries, but 10 billion matrix entries. Use an **edge list** when an algorithm only goes through the edges, for example in order of weight.

> 💡 A grid is an *implicit* adjacency list: each cell's "neighbours" are computed on
> the fly from the [direction arrays](#the-grid-traversal-template) — you never build
> an `adjacency` array at all.

> 📖 **Go deeper:** [Graph traversal (USACO Guide)](https://usaco.guide/silver/graph-traversal) ·
> [Kotlin standard library API](https://kotlinlang.org/api/latest/jvm/stdlib/)

---

## Breadth-first search (BFS)

**Breadth-first search** visits everything one step away, then everything two steps away, and so on, like a ripple in a pond. The queue does this by itself: whoever was found first is handled first.

That gives more than "who can be reached". It gives **the smallest number of steps** to each of them.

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

Could BFS label `D` as `3`? Only if `D` were still unlabelled after every distance-1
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

**When it fails.** BFS counts *edges*. If roads have lengths, one road of 10 km counts as 1 step, and three roads of 1 km count as 3, so BFS prefers the longer way. If all edges cost the *same*, BFS is still right. For different costs, [chapter 14](14-graphs-advanced.md#the-shortest-path-decision-table) has an algorithm for each case, most often Dijkstra's.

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

**What does it cost?** Each vertex enters the queue once and leaves once: `V` steps. When it leaves, we look at each of its edges, so over the whole run every undirected edge is looked at twice, once from each end: `2E` steps. The total is **O(V + E)**. Nothing cheaper is possible in general, since you must at least read the graph.

### Recovering the path itself

`dist` says that `E` is two steps away, but not which way to go. Remember, for each vertex, *who found it*. That neighbour is one step closer to the start, so following these notes back from the goal gives a shortest path, in reverse.

```kotlin
fun shortestPath(adjacency: Array<MutableList<Int>>, start: Int, goal: Int): List<Int> {
    val foundBy = IntArray(adjacency.size) { -1 }     // -1 = not reached yet
    foundBy[start] = start
    val queue = ArrayDeque<Int>(); queue.addLast(start)
    while (queue.isNotEmpty() && foundBy[goal] == -1) {
        val node = queue.removeFirst()
        for (neighbour in adjacency[node]) {
            if (foundBy[neighbour] == -1) { foundBy[neighbour] = node; queue.addLast(neighbour) }
        }
    }
    if (foundBy[goal] == -1) return emptyList()       // no way there
    val path = ArrayDeque<Int>()
    var node = goal
    while (node != start) { path.addFirst(node); node = foundBy[node] }
    path.addFirst(start)
    return path
}
```

For the graph above, `E` was found by `C` and `C` by `A`, so the path is `A, C, E`.

### ⚠ Mark visited on enqueue, not on dequeue

Suppose 1,000 people all know Dia, and you mark people only when their turn comes to make calls. Each of the 1,000 finds Dia unmarked and puts her in the queue: 1,000 copies. On a dense graph the queue grows to the number of edges, and the program runs out of time. **Mark at the moment you add to the queue.** This is the most common BFS mistake.

### 0-1 BFS

*Second reading; [chapter 14](14-graphs-advanced.md#0-1-bfs) returns to it.* Suppose some moves are free and others cost 1, for example walking through an open door or breaking a wall. If edges weigh only **0 or 1**, you don't need the general algorithm for weights. Use a **deque**
(double-ended queue — you may push and pop at either end): push 0-weight moves to the
**front**, 1-weight moves to the **back**. Something reached for free is as near as the current vertex, so it should be handled next; something that costs 1 belongs to the next ring. This keeps the deque in order of distance, giving `O(V + E)`:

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
"level by level", or a graph where every step costs the same. With costs 0 and 1, use 0-1 BFS; with other costs, see [chapter 14](14-graphs-advanced.md#the-shortest-path-decision-table).

> 📖 **Go deeper:** [Breadth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/breadth-first-search.html) ·
> [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) ·
> [14 · Dijkstra](14-graphs-advanced.md)

BFS is about distance. For questions about *structure*, such as whether something depends on itself, it is better to follow one chain to its end.

---

## Depth-first search (DFS)

**Depth-first search** is how you would explore a cave with a ball of string: take the first passage not yet explored, keep going until you are stuck, then follow the string back to the last junction with an unexplored passage.

The "string" is the stack of calls that have not finished. At every moment it is a path from the start to where you are now. That path is what BFS does not have, and it is what makes DFS useful for finding cycles and orders.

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
3. The iterative version stores something slightly different: nodes *still to be entered*, not paused ones. The same node
   can be on that stack several times, so it can grow to O(E). And it never notices when a node is *finished*. If you need
   that moment, as the topological sort below does, store each node together with the position of its next neighbour, as the
   strongly-connected-components code in [chapter 14](14-graphs-advanced.md#strongly-connected-components) does.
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

*Second reading.* Stamp each vertex with a **discovery time** `tin[node]` (when it turns grey) and a
**finish time** `tout[node]` (when it turns black) using a global counter. These bracket
the subtree. In the walkthrough above, `A` opens at 1, `B` at 2, `D` at 3; `D` closes at 4, `B` at 5; `C` opens at 6, `E` at 7; `E` closes at 8, `C` at 9, `A` at 10. They nest like brackets: `D` (3–4) lies inside `B` (2–5), which lies inside `A` (1–10), while `B` and `C` (6–9) do not overlap. So you can tell in O(1) whether one vertex is below another: `ancestor` is an ancestor of `descendant` iff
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

When a problem allows `n ≥ 10⁵`, say which of the two you would use.

### BFS vs DFS vs topological sort vs Union-Find

For orientation. Topological sort is explained later in this chapter and Union-Find in [chapter 20](20-advanced-data-structures.md). **Union-Find** is a structure that keeps groups of connected vertices and can merge two groups quickly.

| Tool | Preserves | Best for | Can return | Poor fit |
|------|-----------|----------|------------|----------|
| **BFS** | non-decreasing unweighted distance | shortest steps, levels, multi-source spread | distances, parents, reachability | edges with different weights |
| **DFS** | ancestor path and finish order | components, cycle reasoning, path enumeration | reachability, subtree aggregates, entry/exit times | guaranteed shortest unweighted path when early-stopping |
| **Topological sort** | every directed dependency before its consumer | DAG feasibility and scheduling | valid order or cycle failure; with weights, shortest paths in a DAG | undirected graphs; graphs with cycles |
| **Union-Find** | partition into undirected components | repeated edge additions, redundant-edge detection | same-set queries, component count | path reconstruction, direction, deletions, distances |

For one static undirected connectivity query, DFS/BFS is simplest. For thousands of
interleaved edge additions and connectivity queries, Union-Find avoids retraversing
the graph. For dependency order, plain BFS is insufficient—the in-degree state is
what turns it into Kahn's topological algorithm.

> 📖 **Go deeper:** [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) ·
> [15 · Recursion & backtracking](15-recursion-and-backtracking.md)

---

## Connected components

In the rumour example, one search from Ana reached four of the six people. Eve and Fay formed a second group. Such a group is a **connected component**: everyone in it can reach everyone else in it, and nobody outside.

How many are there? Search from anyone; that uses up one whole group. If someone is still unvisited, they belong to a different group, so search again from them. **The number of times you have to start is the number of components.**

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

> 📖 **Go deeper:** [USFCA · Connected components](https://www.cs.usfca.edu/~galles/visualization/ConnectedComponent.html) ·
> [20 · Union-Find](20-advanced-data-structures.md)

---

## The grid traversal template

A map made of cells is a graph too. Each open cell is a vertex, and it is joined to the open cells above, below, left and right. Here BFS from `S` has written into each cell how many steps it takes to get there (`#` is a wall):

```text
map:           steps:
S . # .        0 1 # 7
. # . .        1 # 5 6
. . . .        2 3 4 5
```

There is no need to build a list of neighbours. The neighbours of `(row, col)` can be computed by adding `(−1, 0)`, `(1, 0)`, `(0, −1)` and `(0, 1)`. Store those four pairs in an array and loop over it, which avoids writing nearly the same line four times and getting one wrong.

Spreading through a region of equal cells is called a **flood fill**, like the paint bucket in a drawing program:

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

In an interview, ask whether you may change the grid. If the caller still needs it, use a separate array. **Order matters:** bounds-check *before* indexing, or you
throw `IndexOutOfBounds`.

### 8-direction and bidirectional variants

*Shortest Path in Binary Matrix* (1091) uses `directions8` with BFS. Long word/state
searches
use **bidirectional BFS** ([worked problem 5](#-worked-5-word-ladder--lc-127-)) — two searches grown from the
start and the target, each expanding whichever **frontier** is currently smaller, and
stopping when they meet.

> 📖 **Go deeper:** [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs) ·
> [NeetCode · Graphs](https://neetcode.io/practice)

### Multi-source BFS

Some oranges in a crate are rotten, and each minute the rot spreads to the fresh ones next to them. How long until all are rotten?

**The slow way** runs a BFS from each rotten orange and takes, for every cell, the smallest distance. With `k` rotten ones that reads the grid `k` times. **What is wasted?** A cell next to one rotten orange is walked through by all the other searches too, though they arrive later and change nothing.

So start them all at once: **put every source into the queue at distance 0** and run one ordinary BFS. The rings from different sources grow together, and whichever arrives first claims the cell.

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

---

## The implicit graph

The grid was a graph although nobody said so, and we never stored its edges. That idea goes much further. Many problems never say "graph": they give you words, a puzzle, or a lock, and ask for the fewest moves. If you can say what the **positions** are and what a **move** is, you have a graph, and BFS answers the question.

**In one line.** An **implicit graph** is a graph you never build: its vertices and
edges are *described by a rule*, and you compute a vertex's neighbours on demand
instead of storing an `adjacency` array.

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

A few lines turn "what are the neighbours?" into code:

```kotlin
fun lockNeighbours(display: String): List<String> {
    val result = ArrayList<String>(8)
    for (wheel in display.indices) {
        val digit = display[wheel] - '0'
        for (next in intArrayOf((digit + 1) % 10, (digit + 9) % 10)) {   // +9 is -1, wrapping round
            result.add(display.substring(0, wheel) + next + display.substring(wheel + 1))
        }
    }
    return result
}
```

`lockNeighbours("0000")` gives `1000, 9000, 0100, 0900, 0010, 0090, 0001, 0009`. The rest is the BFS you already know, with a `HashSet<String>` in place of the `dist` array.

The state space is `10⁴ = 10000` nodes, each
with 8 moves to look at, so BFS runs comfortably — and you never allocate an `adjacency` array.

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

> 💡 **The reframing is the whole trick.** "Fewest moves to unlock" → *shortest path
> on the state graph* → BFS. "Can this configuration reach that one?" → *connectivity*
> → DFS/BFS. Say out loud: *"Nodes are X, edges are Y,"* and the algorithm chooses
> itself. When the graph is huge or infinite, you **generate neighbours on demand**
> instead of materialising `adjacency`.

> ⚠️ **Put every fact that changes the future into the node.** In *Keys and Doors*
> (864) the node is `(row, col, keysCollected)`, not `(row, col)` — the same cell with a
> different key set is a genuinely different state, and collapsing them loses real
> solutions.

**How many states are there?** Always estimate before you start. The lock has 10,000. A key-and-door grid of 30 × 30 with 6 keys has `900 · 2⁶ = 57,600`. A 15-tile sliding puzzle has more than 10 trillion, and plain BFS will not finish; that needs a search guided by an estimate of the remaining distance ([A-star](14-graphs-advanced.md#a-star-dijkstra-with-a-sense-of-direction)), or another idea.

---

## Cycle detection

If module A imports B, B imports C, and C imports A, nothing can be built first. Finding such a loop, a **cycle**, is one of the most common graph questions in practice. Directed and undirected graphs need **different** tests.

### Directed — grey-node back edge

**First guess:** if we meet a vertex already visited, there is a cycle. Try it on `A → B`, `A → C`, `B → D`, `C → D`. DFS goes A, B, D, comes back, goes to C, and meets D again. But there is no cycle: D is simply needed by two others.

What is the difference between that and a real cycle? In a real cycle, we meet a vertex that we have *not finished with*: we started there, and following the arrows led back to it. In the colours above, it is **grey**. A vertex met again after it is finished is black, and harmless. So a directed graph has a cycle exactly when DFS meets a grey vertex.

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

**Does it find every cycle?** Take any cycle and look at the first of its vertices that DFS enters. While that one is grey, DFS follows all arrows from it, so it gets round the cycle and meets the grey vertex again, unless it finds another cycle first.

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

> 🏭 **Where this is actually used.** Gradle's "circular dependency" error, and a spreadsheet's warning about a circular reference.

> 📖 **Go deeper:** [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [14 · Graphs — advanced](14-graphs-advanced.md)

If there is no cycle, something can always be done first. That is the next section.

---

## Topological sort

> **Scope: directed graphs only.** Topological order and Kahn's in-degree algorithm
> do not apply to undirected graphs.

A **topological order** of a directed graph is a linear ordering of vertices such that
**every edge `from → to` has `from` before `to`**. Think "valid order to take courses
given prerequisites", "build order given dependencies".

There may be several. Getting dressed: socks before shoes, trousers before belt, trousers before shoes. "Socks, trousers, shoes, belt" is valid, and so is "trousers, belt, socks, shoes".

**The slow way.** Look through all tasks for one whose requirements are done, do it, and look through all of them again. Up to `V` scans of `V` tasks. **What is wasted?** After finishing one task, only the tasks that *depend on it* can have become possible, and we look at all the others again. So keep a count for each task of how many requirements are still open. When a task is done, lower the count of those that depend on it, and whoever reaches zero is ready.

> **Theorem: a topological order exists iff the graph is a DAG (has no cycle).** A
> cycle `a → b → … → a` is unorderable (each demands the other first). Conversely,
> every DAG has one, because a DAG always has a vertex with **in-degree 0** (a
> source — nothing has to happen before it) — place it, remove it, and the rest is
> still a DAG; repeat. (Why must a source exist? Walk backwards along arrows from any
> vertex. You can never return to a vertex already seen, because that would be a cycle,
> and there are only finitely many, so the walk stops at a vertex no arrow points to.)

Two standard algorithms.

### Kahn's algorithm (BFS on in-degrees)

That is Kahn's algorithm, after Arthur Kahn, who published it in 1962. The count is the vertex's **in-degree**, the number of arrows pointing at it. For a **directed** graph,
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
topological sort, below, is the main alternative.

> 💡 **Lexicographically smallest** topo order: swap the `ArrayDeque` for a
> **`PriorityQueue<Int>()`** (min-heap) so you always emit the smallest available
> source. Cost rises to `O(V log V + E)`.

### DFS post-order reversal

*Second reading.* DFS from a task goes down into everything that comes after it, and finishes with it only when all of that is finished. So the task that finishes *last* can go *first*. Run DFS; when a vertex **finishes** (turns black, all descendants done), prepend it.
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

> 🏭 **Where this is actually used.** Gradle runs tasks in such an order. With Kahn's version you also see what can run *at the same time*: everything in the queue together is independent, so a build server can give each to a different worker.

> 📖 **Go deeper:** [Topological sorting (CP-Algorithms)](https://cp-algorithms.com/graph/topological-sort.html) ·
> [14 · Topological-order DP](14-graphs-advanced.md#topological-order-dp--the-bridge-to-dp)

---

## Bipartite check and graph colouring

A graph is **bipartite** if its vertices split into **two groups** with **no edge
inside a group** — every edge crosses between them. Equivalently, it's **2-colourable**:
you can paint every vertex one of two colours so no edge ever joins two same-coloured
vertices.

Think of guests at two tables, where some pairs must not sit together. Put the first guest at table 0. Everyone he quarrels with *must* go to table 1, everyone they quarrel with must go to table 0, and so on. There is no choice after the first one. So the slow way, trying all `2^V` seatings, is unnecessary: follow the forced moves, and either everyone gets a place or two people at the same table turn out to be enemies. With three who all quarrel with each other, it fails.

### 🧠 Why bipartite ⟺ no odd cycle

Try to 2-colour with BFS/DFS: colour the start `0`, and every neighbour the opposite
colour. A conflict — an edge whose endpoints want the **same** colour — happens iff
some cycle has **odd length** (walking an odd cycle, the colour you're forced into
clashes when you return to the start). The other direction holds too: if an edge joins
two vertices of the same colour, follow the search tree back from both to where the two
routes join. Their lengths are both even or both odd, so together they are even, and the
edge makes an odd cycle. So **bipartite ⟺ no odd-length cycle**, and one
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

> 📖 **Go deeper:** [Depth-first search (CP-Algorithms)](https://cp-algorithms.com/graph/depth-first-search.html) ·
> [VisuAlgo · DFS/BFS](https://visualgo.net/en/dfsbfs)

---

## 🎯 Decode the question before choosing a graph engine

Say in one sentence what a node is and what an edge is. Then find the row that matches what you must return.

| Prompt shape | Input → expected return | Constraints to extract | Clue → engine | Target |
|---|---|---|---|---|
| shortest / fewest moves | adjacency list or implicit states → distance, path, or `-1` | unweighted? weights only `0/1`? one or many sources? | distance layers matter → BFS; deque for 0-1 BFS; multi-source seeding | `O(V+E)` |
| reachability / regions | edges, matrix, or grid → boolean, count, or labels | directed? disconnected? input mutable? recursion depth? | visit every reachable node once → DFS/BFS + visited; flood fill for grids | `O(V+E)` or `O(rows·cols)` |
| prerequisites / dependencies | directed pairs → feasible boolean or valid order | edge direction? duplicate edges? cycle possible? | every edge imposes "before" → Kahn in-degrees or 3-colour DFS | `O(V+E)` |
| dynamic undirected connectivity | edge additions / queries → connected?, component count | online updates? removals absent? | traversal would repeat after each union → Union-Find | near `O(α(V))` per op |
| two groups with conflicts | undirected adjacency → boolean or two sets | graph may be disconnected/self-looped | neighbours must take opposite labels → BFS/DFS 2-colouring | `O(V+E)` |
| clone / memoised state graph | node reference with neighbours → new root / computed state | cycles? shared neighbours? identity matters? | revisit must reuse prior work → DFS/BFS + map from original/state to result | `O(V+E)` |


---

## Beginner contracts for the named graph algorithms

A summary for revision. All take O(V + E) time unless stated.

| Tool | Use it for | The mistake to avoid |
|---|---|---|
| BFS | fewest edges | marking a node when it leaves the queue instead of when it enters |
| Multi-source BFS | distance to the *nearest* of several starts | running one BFS per start |
| 0-1 BFS | weights 0 and 1 | using a visited flag; compare distances instead |
| Bidirectional BFS | one start, one goal, many neighbours | stopping before the two sides meet |
| Recursive DFS | reachability, components, work on the way back | stack overflow on a long path |
| Iterative DFS | the same on deep graphs | forgetting to skip a node that was pushed twice |
| Three-colour DFS | cycles in a **directed** graph | using a plain visited flag |
| DFS with parent | cycles in an **undirected** graph | two edges between the same pair need edge numbers |
| Kahn | an order for a **directed** graph without cycles | using it on an undirected graph |
| DFS finish order | the same | forgetting to reverse, or to check for a cycle |
| Component count | separate groups | starting from only one node |
| Two-colouring | splitting into two sides | missing the other components |
| Grid flood fill | regions of cells, O(rows · cols) | reading a cell before checking the bounds |

---

## 📋 Problem set — graphs

Easy → hard; ⭐ = must-do. Six worked in full; the rest as drill cards that explain the
idea without handing you the code.

Before reading a solution, write one line: "a node is …, an edge is …, and I need …". Then compare.

### 🧩 Worked: 1. Number of Islands — LC 200 ⭐

🔗 **[LeetCode 200 · Number of Islands](https://leetcode.com/problems/number-of-islands/)** — *Medium · The canonical grid-as-graph problem; expect it at Amazon/Microsoft.*

**The question.** In a grid of `'1'` (land) and `'0'` (water), count the islands. Cells belong together if they touch along a side, not only at a corner. For the grid in the trace below the answer is 2.

**Where is the difficulty?** Counting land cells is easy, but an island of three cells must count once. When the scan meets a land cell, is it a new island or part of one already counted? The answer is easy if every counted island has been *removed*. So when you meet land, count one, and at once flood the whole island and turn it into water. Whatever land the scan meets later must then be new.

In graph words: this is [counting components](#connected-components), with cells as vertices.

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

- **Dry run** on
  `[["1","1","0"],["1","0","0"],["0","0","1"]]`:

| Scan cell | value | action | count |
|-----------|-------|--------|-------|
| (0,0) | 1 | new island → sink (0,0),(0,1),(1,0) | 1 |
| (0,1)…(1,1) | 0 now | skip | 1 |
| (2,2) | 1 | new island → sink (2,2) | 2 |

  Answer **2**. ✓

- **Complexity:** `O(rows · cols)` time: the scan reads each cell once, and each land cell is sunk once and looks at four neighbours. If everything is land, the recursion can be `rows · cols` deep, so for a grid of 1000 × 1000 use a queue instead.
- **Follow-up:** *"Land is added one cell at a time, and you must report the count after each."* Flooding again each time is too slow. Union-Find ([chapter 20](20-advanced-data-structures.md)) merges the new cell with its land neighbours in almost constant time.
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

**The question.** In a grid, 2 is a rotten orange, 1 a fresh one, 0 an empty place. Every minute, each fresh orange next to a rotten one becomes rotten. Return the number of minutes until none is fresh, or −1 if some never rot. `[[2,1,1],[1,1,0],[0,1,1]]` gives 4.

**The slow way.** Each minute, scan the whole grid for fresh oranges with a rotten neighbour. The number of minutes can be as large as the number of cells, so this is O(cells²). **What is wasted?** Only the oranges that became rotten in the *last* minute can infect new ones, and we read all of them. Those are exactly the last ring of a BFS. Since there may be several rotten oranges at the start, it is a [multi-source BFS](#multi-source-bfs), and the code is there.

Two details decide whether the answer is right. Count minutes by whole rings: the size of the queue is read once at the start of the minute, as in level-order traversal. And keep a count of fresh oranges, both to stop in time and to see whether some were never reached.

- **Dry run** on `[[2,1,1],[1,1,0],[0,1,1]]` (row `seed` is the state before the loop):

| Minute | queue at start of the layer | newly rotten | fresh left |
|--------|-----------------------------|--------------|------------|
| seed | `(0,0)` | — | 6 |
| 1 | `(0,0)` | `(1,0),(0,1)` | 4 |
| 2 | `(1,0),(0,1)` | `(1,1),(0,2)` | 2 |
| 3 | `(1,1),(0,2)` | `(2,1)` | 1 |
| 4 | `(2,1)` | `(2,2)` | 0 |

  `fresh == 0`, so it returns **4**. ✓
- **Complexity:** `O(rows · cols)` time and space.
- **Check the edges:** no fresh orange at the start gives 0, not −1. Remove `&& fresh > 0` from the loop, and the last ring, which infects nobody, would add one minute too many.
- **Variants:**
  - *01 Matrix* (542) — same seeding, but the sources are all the `0` cells and you
    write each cell's BFS layer into a distance grid instead of counting minutes.
  - *Walls and Gates* (286) — identical again with gates as the sources; walls are
    simply never enqueued.

### 🧩 Worked: 3. Course Schedule — LC 207 ⭐

🔗 **[LeetCode 207 · Course Schedule](https://leetcode.com/problems/course-schedule/)** — *Medium · Cycle detection / topological sort, phrased as prerequisites.*

**The question.** A pair `[1, 0]` means "to take course 1 you must first take course 0". Given all the pairs, can every course be taken? `[[1,0]]` gives `true`; `[[1,0],[0,1]]` gives `false`, since each waits for the other.

**Name the graph.** Courses are vertices. Draw an arrow from the prerequisite to the course that needs it, `0 → 1`, so that arrows point forward in time. Everything can be taken exactly when there is no cycle.

**The slow way** scans for a course whose prerequisites are all done, takes it, and scans again: O(V²) or worse. [Kahn's algorithm](#kahns-algorithm-bfs-on-in-degrees) avoids the rescan by counting open prerequisites. At the end, compare how many were taken with how many there are.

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

- **Dry run** on `numCourses = 2`, prereqs `[[1,0]]`:

| Step | queue | indegree | taken |
|------|-------|----------|-------|
| seed | `[0]` | `[0,1]` | 0 |
| take 0 | `[1]` | `[0,0]` | 1 |
| take 1 | `[]` | `[0,0]` | 2 |

  `taken == numCourses` → **true**. ✓ For the 2-cycle `[[1,0],[0,1]]` both in-degrees
  are 1, so the seed queue is empty, `taken` stays 0, and the result is **false**. ✓
- **Why it is correct:** every course on a cycle waits for another on the same cycle, so none of them ever reaches zero and `taken` stays too small. If there is no cycle, some course is always free: start anywhere, walk backwards along prerequisites, and since you can never return to a course, you must arrive at one that needs nothing.
- **Complexity:** `O(V + E)` time and space.
- **A frequent slip:** reversing the arrow. The yes/no answer stays correct, because a cycle is still a cycle, but in Course Schedule II the order comes out backwards.
- **Variants:**
  - *Course Schedule II* (210) — identical algorithm, but instead of only counting
    `taken` you record the dequeue sequence and return it (or an empty array if a
    cycle left some course unemitted).
  - *Alien Dictionary* (269) — the edges are not given; you derive them by comparing
    adjacent words and taking the first differing letter pair as an ordering edge,
    then run this same topological sort.

### 🧩 Worked: 4. Clone Graph — LC 133 ⭐

🔗 **[LeetCode 133 · Clone Graph](https://leetcode.com/problems/clone-graph/)** — *Medium · Traversal + a hashmap to break cycles — a pattern that recurs everywhere (deep copy, memoised graph DP).*

**The question.** Given one node of a connected undirected graph, build a complete copy. No node of the copy may be a node of the original.

**First attempt.** "To copy a node, make a new one and copy each neighbour." With 1 and 2 joined: copying 1 copies 2, copying 2 copies 1, which copies 2, for ever. And even without a loop, a node with two neighbours that share a third would get two copies of the third.

Both problems have the same cause: we do not know that a node was copied before, and *which* node is its copy. A map from original to copy answers both. It is the map from [Copy List with Random Pointer](10-linked-lists.md#-copy-list-with-random-pointer).

One line's position matters. Put the new copy into the map **before** visiting the neighbours. When the walk comes back round to this node, its copy must already be there, even though it is not finished yet.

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

- **Complexity:** `O(V + E)` time, `O(V)` for the map and the calls.
- **Variants:**
  - *Copy List with Random Pointer* (138) — the same `HashMap<original, clone>` trick,
    only the "neighbours" are the `next` and `random` pointers of a linked list.
  - *Clone N-ary tree* / weighted graph — identical: the map still breaks revisits, and
    you copy whatever extra payload each edge or node carries.

### 🧩 Worked: 5. Word Ladder — LC 127 ⭐

🔗 **[LeetCode 127 · Word Ladder](https://leetcode.com/problems/word-ladder/)** — *Hard · The definitive "hidden graph" + shortest-path (BFS) problem, with a bidirectional optimisation.*

**The question.** Change `hit` into `cog`, one letter at a time, where every word on the way must be in the list `[hot,dot,dog,lot,log,cog]`. How many words does the shortest chain have, counting both ends? The answer is 5: `hit, hot, dot, dog, cog`.

**Name the graph.** Words are vertices, and two words are joined if they differ in one letter. "Shortest chain" is a shortest path without weights, so BFS.

**How do we find a word's neighbours?** Comparing it with every word in the list costs O(N) per word and O(N²) in total, which is 25 million comparisons for 5,000 words. Turn it round: a three-letter word has only `3 · 25 = 75` possible one-letter changes. Generate them and look each up in a hash set. For short words and long lists that is far less.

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
- **Bidirectional BFS (the optimisation).** Rings grow quickly. If each word leads to 10 new ones, a search 6 steps deep touches about a million words. Two searches, one from each end, meet after 3 steps each and touch about 1,000 each. Always expand the smaller ring, and stop when a word of one ring is found in the other:

```kotlin
fun ladderLengthFromBothEnds(beginWord: String, endWord: String, wordList: List<String>): Int {
    val dictionary = wordList.toHashSet()
    if (endWord !in dictionary) return 0
    if (beginWord == endWord) return 1
    var small = hashSetOf(beginWord)
    var large = hashSetOf(endWord)
    val visited = hashSetOf(beginWord, endWord)
    var length = 1
    while (small.isNotEmpty()) {
        length++                                        // one more word in the chain
        val next = HashSet<String>()
        for (word in small) {
            val chars = word.toCharArray()
            for (position in chars.indices) {
                val original = chars[position]
                for (letter in 'a'..'z') {
                    chars[position] = letter
                    val candidate = String(chars)
                    if (candidate in large) return length       // the two sides meet
                    if (candidate in dictionary && visited.add(candidate)) next.add(candidate)
                }
                chars[position] = original
            }
        }
        if (next.size <= large.size) small = next
        else { small = large; large = next }            // expand the smaller side next
    }
    return 0
}
```

  *Why may it stop at the first meeting?* The two rings contain everything at exactly `a` steps from the start and `b` steps from the goal. A word next to both sides gives a chain of `a + b + 1` steps. A chain that was shorter would have made the rings meet in an earlier round. The search from the goal is allowed because every move can be undone; in a directed graph it must follow the arrows in reverse.
- **Variants:**
  - *Word Ladder II* (126) — same BFS to establish each word's layer, but you must also
    keep every predecessor that reached a word at its shortest layer, then DFS backwards
    through those predecessor lists to rebuild all shortest paths.
  - *Minimum Genetic Mutation* (433) — the identical search with an alphabet of four
    bases instead of twenty-six letters.

### 🧩 Worked: 6. Is Graph Bipartite? — LC 785 ⭐

🔗 **[LeetCode 785 · Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/)** — *Medium · Graph 2-colouring, and the odd-cycle characterisation made concrete.*

**The question.** Can the vertices be divided into two groups so that every edge joins the two groups? A square `0-1-2-3-0` can: `{0, 2}` and `{1, 3}`. A triangle cannot.

Trying all divisions takes `2^V`. The [two-colouring](#bipartite-check-and-graph-colouring) above makes no guesses, because after the first vertex of a component every colour is forced. That also answers a common worry: *what if I had started with the other colour?* Then every colour in that component would be exchanged, and a conflict would still be a conflict.

- **Dry run** on the two examples above:

| Graph | Colour evolution | Outcome |
|-------|------------------|---------|
| `0-1-2-3-0` | `0:0, 1:1, 3:1, 2:0` | every edge crosses → `true` ✓ |
| `0-1-2-0` | `0:0, 1:1, 2:1`; edge `1-2` clashes | odd cycle → `false` ✓ |

- **Test the parts people forget:** a graph with two components where only the second contains a triangle (you need the outer loop), and a vertex joined to itself (its own colour clashes at once).
- **Complexity:** `O(V + E)` time, `O(V)` space.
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
- **Signal.** "Nodes that cannot *reach* a cycle" — a property over all outgoing paths, not one path. In `A→B→C→B`, A is on no cycle and still unsafe.
- **Approach.** A node is safe iff *all* its successors are safe, and terminal nodes
  are safe for free. That recursion runs backwards, so reverse every edge and run
  Kahn's from the terminals: peeling a node off tells each predecessor that one more
  of its obligations is discharged, and a predecessor becomes safe when its remaining
  out-degree hits 0. Three-colour DFS is the alternative — a node is unsafe exactly
  when its exploration reaches a grey node or one already found unsafe.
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
- **Complexity.** The BFS matches *Word Ladder*; the number of shortest paths, and so the
  output, can be exponential in the size of the input.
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

### Check your understanding

1. A graph has 6 vertices and 5 edges. Must it be a tree?
2. In the rumour example, replace `removeFirst` with `removeLast`. Does the *set* of people who hear the rumour change? Does the order?
3. You need the shortest route on a map where every road takes the same time, but some junctions are closed. Which algorithm, and where do the closed junctions go?
4. Kahn's algorithm on a graph of 10 tasks stops after 7. What do you know about the other 3?
5. A robot moves on a grid and may break at most one wall. What is a node?

<details>
<summary>Answers</summary>

1. No. A tree must also be connected. The rumour graph has 6 vertices and 5 edges, a triangle, and two components.
2. The set does not change: both explore everything reachable. The order of *making calls* does: Ana, Cem, Dia, Ben instead of Ana, Ben, Cem, Dia. The order of *hearing* happens to be the same here, because Ana tells Ben and Cem before anyone else calls.
3. BFS. Mark the closed junctions as visited before starting, and they will never be entered.
4. Each of them is on a cycle or depends, directly or through others, on one that is. They need not all be on it.
5. `(row, col, wallsBroken)` with `wallsBroken` 0 or 1. Standing on a cell with the wall-breaker still available is a different situation from standing there without it, and using only `(row, col)` would throw away good routes.

</details>

**⭐ Must-do core:** 733, 695, 547, 417, 542, 210, 207, 785, 133, 994, 127 — plus
*Number of Islands* (200) from the worked set.

**What you can do now.** You can turn a story into nodes and edges, find the fewest steps with BFS, and find groups, cycles and valid orders with DFS or Kahn. Apart from 0-1 BFS, every edge so far counted the same. [14 · Graphs — Advanced](14-graphs-advanced.md) deals with distances and prices. On the [path in the README](README.md#-suggested-paths), chapters 15 to 20 come before it, because it also uses Union-Find from chapter 20.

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
