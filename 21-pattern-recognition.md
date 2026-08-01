# 21 · Pattern Recognition — Reading a Problem and Knowing the Tool

> This is the guide's decision engine. Every other chapter teaches you a tool; this one teaches you **which tool the problem is secretly asking for.** If you only re-read one chapter before an interview, make it this one.

**In this chapter:**

- [🧭 The Thesis](#-the-thesis)
- [📏 The Constraint Table](#-the-constraint-table)
- [🔑 The Keyword → Tool Table](#-the-keyword--tool-table)
- [🗺️ Decision Flowcharts](#-decision-flowcharts)
- [🔒 The Reverse Map — When Is This Tool Even Legal?](#-the-reverse-map--when-is-this-tool-even-legal)
- [⚖️ Confusable Pairs](#-confusable-pairs)
- [⬆️ From Brute Force to Optimal](#-from-brute-force-to-optimal)
- [🎓 Ten "Name the Tool" Drills](#-ten-name-the-tool-drills)

---

## 🧭 The Thesis

**Strong solvers do not memorise solutions. They memorise mappings from problem *signals* to *tools*.**

When a 2000-rated competitive programmer reads a new problem, they are not searching their memory for "have I seen this exact problem?" They are scanning for **signals** — the size of `n`, a keyword like *"subarray"* or *"prerequisites"*, the shape of the input (grid, tree, sorted array), the thing being optimised — and each signal collapses the space of possible tools. Within seconds they've narrowed a universe of algorithms down to two or three candidates, and then they reason about which one fits.

This is a *learnable* skill, and it is far more valuable than memorising 500 solutions, because:

- **Interviewers deliberately reword problems** so you can't pattern-match on the surface. But they cannot hide the underlying structure — the constraints and the operations betray the tool.
- **The number of tools is small** (maybe 30). The number of problems is infinite. Learning the mapping is finite work with unbounded payoff.
- **Recognising the tool is 80% of the solve.** Once you know "this is a binary-search-on-the-answer problem," the implementation is mechanical.

The rest of this chapter is that mapping, made explicit and drilled: constraints → complexity, keywords → tools, the flowcharts that branch from problem-shape to algorithm-family, the **legality conditions** that tell you when a tool is *unsound* (the #1 way strong-looking candidates fail), the confusable pairs people mix up, the standard brute-force→optimal upgrades, and ten drills to practise the reflex.

> 💡 **How to train this:** after solving any problem, don't just note the solution — note **the signal that should have pointed you there**. "n was 20 → bitmask DP." "It said *contiguous* → sliding window." Build your own signal→tool table. This chapter is a starting one; your reps personalise it.

---

## 📏 The Constraint Table

**The size of `n` is the single fastest signal available**, because it tells you the *target complexity* before you've understood anything else. Work **backwards** from the constraint to the allowed complexity, and that eliminates most tools instantly.

The rule of thumb: **a modern CPU does very roughly `10⁸` simple operations per second** in a compiled/JVM language, and interview/CP time limits are ~1 second. So your algorithm's operation count at the maximum `n` should sit around `10⁸` or below.

> ⚠️ **This is a heuristic, not a law.** The `10⁸` figure is order-of-magnitude only — the true constant swings by 10× depending on constant factors (cache behaviour, hashing, allocation, `%` operations, JVM warmup, recursion overhead). Treat it as *"which complexity class am I aiming for,"* never as *"3·10⁸ will pass but 4·10⁸ won't."* When you're on a boundary, assume the *safer* (faster) target.

| `n` up to | Target complexity | Tools that fit | Signal |
|---|---|---|---|
| **10–12** | `O(n!)`, `O(2ⁿ · n)` | Backtracking over all permutations; brute-force all orderings | "try every arrangement," TSP-tiny |
| **15–20** | `O(2ⁿ)`, `O(2ⁿ · n)` | **Bitmask DP** (subset states), meet-in-the-middle | "subset of ≤20 items," "assign each to one of two" |
| **~40** | `O(2^(n/2))` | **Meet-in-the-middle** (split, combine halves) | subset-sum with n≈40 |
| **100–500** | `O(n³)` | Floyd–Warshall, interval DP, matrix-chain, some 3-nested DP | "all pairs shortest path," "merge intervals optimally" |
| **1,000–5,000** | `O(n²)` | 2-D DP, all-pairs-of-elements, `O(n²)` DP on strings | "compare every pair," LCS/edit-distance |
| **10⁵ (100k)** | `O(n log n)` | Sort, heap, binary search, segment tree/BIT, divide-and-conquer | the most common CP/interview size |
| **10⁶ (1M)** | `O(n)` or `O(n log log n)` | Two pointers, sliding window, prefix sums, counting sort, sieve | "linear scan," "single pass" |
| **10⁷–10⁸** | `O(n)` with a tiny constant | Counting, prefix sums, careful single pass (avoid hashing/allocation) | tight I/O, "process a stream" |
| **10⁹–10¹⁸** | `O(log n)` or `O(1)` | **Binary search on the answer**, math/closed form, matrix exponentiation, fast doubling | "n is huge," "find the value," "count up to N" |

**How to read it in an interview:**

- See `n ≤ 20`? Your brain should say **"exponential is allowed — probably bitmask or backtracking,"** and you *stop* looking for a clever polynomial trick because you don't need one.
- See `n = 10⁵`? Think **"`O(n log n)` — so sort, heap, binary search, or a log-factor structure,"** and you *rule out* `O(n²)` (10¹⁰ ops — far too slow).
- See `n = 10⁹` but the array isn't even that long — the *answer* lives in a huge range? That's **binary search on the answer** or math, because you can't even iterate the range. See [07 · Binary Search](07-binary-search.md#binary-search-on-the-answer).
- Small `n` (≤ 500) with a "minimum cost to arrange/partition" flavour? The generous constraint is *permission* to run `O(n²)`/`O(n³)` **interval DP** ([17 · Dynamic Programming](17-dynamic-programming.md#family-6--interval--mcm-style-dp)).

> 💡 **The constraint is a gift, not an obstacle.** A small `n` is the interviewer *telling you* an exponential solution is acceptable — don't waste time hunting for a polynomial one. A huge `n` is them telling you the answer must be logarithmic or mathematical. Read the gift.

**A subtlety the table hides — the base of the log and the hidden constant.** `O(n log n)` at `n = 10⁵` is ~1.7·10⁶ comparisons — trivially fast. But a segment tree with a big constant, heavy allocation, or boxed `Integer`s can be 20–50× slower per "operation" than a tight array loop. Two algorithms of the *same* complexity class can differ by an order of magnitude in wall-clock time. When you're near the limit, **prefer primitive arrays over boxed collections, iterative over recursive, and avoid per-element hashing** — see [25 · Kotlin Toolkit](25-kotlin-toolkit.md#11-jvm-performance-traps-that-cause-tle).

## 🔑 The Keyword → Tool Table

This is the densest, most-referenced table in the guide: **literal phrases from problem statements, mapped to the tool they almost always imply.** Interviewers reword, so treat these as strong priors, not certainties — but when you see the phrase, the mapped tool is where you start. Grouped by family; every row cross-links to its chapter.

**Arrays, strings, and windows:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**sorted** array" / "already sorted" | Binary search **or** two pointers | [07](07-binary-search.md), [06](06-two-pointers-and-sliding-window.md) | Sortedness is the precondition both exploit |
| "**contiguous** subarray" / "substring" | Sliding window / prefix sums / Kadane | [06](06-two-pointers-and-sliding-window.md), [04](04-arrays-and-strings.md) | Contiguity ⇒ a window or a running sum |
| "**subsequence**" (not contiguous) | Dynamic programming | [17](17-dynamic-programming.md) | Order kept, gaps allowed ⇒ DP over indices |
| "maximum sum subarray" | **Kadane's** | [04](04-arrays-and-strings.md#kadanes-algorithm) | Running max ending here |
| "**next greater / smaller** element" | **Monotonic stack** | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) | Stack keeps a monotone frontier |
| "**sliding window maximum**" | **Monotonic deque** | [09](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum) | Deque evicts stale + dominated |
| "**palindrome**" | Expand-around-centre / DP | [04](04-arrays-and-strings.md#string-specific-techniques), [17](17-dynamic-programming.md) | Symmetry from centre, or `dp[i][j]` |
| "**in-place** / O(1) extra space" | Pointers, XOR, index-as-hash, cyclic sort | [04](04-arrays-and-strings.md), [18](18-bit-manipulation.md) | The array itself is your storage |
| "**duplicates in 1..n**" / "missing number 1..n" | Cyclic sort / negation marking / Floyd | [04](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick) | Values are indices — abuse that |
| "**anagram** / grouping by letters" | HashMap of counts / sorted key | [05](05-hashing.md) | Frequency signature |
| "**prefix** / autocomplete / dictionary" | **Trie** | [20](20-advanced-data-structures.md#-trie-prefix-tree) | Shared-prefix structure |

**Searching, ordering, and selection:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**kth largest / smallest**" | Heap **or** quickselect | [12](12-heaps-and-priority-queues.md), [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) | Heap `O(n log k)`; quickselect `O(n)` avg |
| "**top k frequent**" | Heap + HashMap **or** bucket sort | [12](12-heaps-and-priority-queues.md), [05](05-hashing.md) | Count, then select top k |
| "**median** of a stream" | **Two heaps** (max-heap + min-heap) | [12](12-heaps-and-priority-queues.md#two-heaps-for-a-running-median) | Balance halves around the middle |
| "min/max ... such that ... (monotone feasibility)" | **Binary search on the answer** | [07](07-binary-search.md#binary-search-on-the-answer) | Guess value, check feasibility monotone |
| "smallest/largest value that satisfies P" | Binary search on a **monotone predicate** | [07](07-binary-search.md#binary-search-on-the-answer) | Needs `false…false true…true` shape |
| "**intervals**" (merge / overlap / schedule) | Sort by start or end + greedy / sweep | [08](08-sorting-and-intervals.md#-intervals--a-first-class-topic) | Sorting exposes the overlap structure |
| "**meeting rooms** / max overlap" | Sort endpoints + heap / sweep line | [08](08-sorting-and-intervals.md#-intervals--a-first-class-topic), [12](12-heaps-and-priority-queues.md) | Count concurrent intervals |
| "nearest / floor / ceiling / just larger" | **TreeMap / TreeSet** | [20](20-advanced-data-structures.md#-ordered-structures-on-the-jvm) | Ordered navigation in `O(log n)` |

**Trees, graphs, and connectivity:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**shortest path**" (unweighted) | **BFS** | [13](13-graphs-fundamentals.md#breadth-first-search-bfs) | BFS layers = shortest hop count |
| "**shortest path**" (non-negative weights) | **Dijkstra** | [14](14-graphs-advanced.md#dijkstras-algorithm) | Greedy on a min-heap |
| "shortest path with **negative** edges" | **Bellman–Ford** / SPFA | [14](14-graphs-advanced.md#bellmanford) | Dijkstra is unsound with negatives |
| "**all pairs** shortest path", `n ≤ 400` | **Floyd–Warshall** | [14](14-graphs-advanced.md#floydwarshall) | `O(n³)` triple loop |
| "**prerequisites / ordering / dependencies**" | **Topological sort** | [13](13-graphs-fundamentals.md#topological-sort) | DAG linearisation (Kahn / DFS) |
| "**connected / groups / merge accounts / provinces**" | **Union-Find** or DFS/BFS flood | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union), [13](13-graphs-fundamentals.md) | Dynamic connectivity ⇒ DSU |
| "**cycle** detection" | Fast-slow pointers (list) / DFS colours (graph) | [10](10-linked-lists.md#-fast--slow-pointers), [13](13-graphs-fundamentals.md#cycle-detection) | Undirected: DSU also works |
| "**grid** / matrix of cells" | BFS / DFS / DP **by shape** | [13](13-graphs-fundamentals.md), [17](17-dynamic-programming.md) | Grid = implicit graph; see flowchart |
| "**minimum spanning tree** / connect all at min cost" | Kruskal (DSU) / Prim (heap) | [14](14-graphs-advanced.md#mst--the-cut-and-cycle-properties) | "connect everything cheaply" |
| "**bipartite** / two camps / two-colour" | BFS/DFS 2-colouring / parity DSU | [13](13-graphs-fundamentals.md#bipartite-check-and-graph-colouring) | Odd cycle ⇒ not bipartite |
| "**lowest common ancestor**" | LCA (parent walk / binary lifting) | [11](11-trees-and-bst.md#lowest-common-ancestor) | Repeated queries ⇒ binary lifting |

**Counting, optimisation, and DP:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**count the ways** / number of ways" | **Dynamic programming** (counting) | [17](17-dynamic-programming.md) | Ways add over sub-choices |
| "**minimum / maximum cost** to ..." | DP or greedy (check greedy-choice) | [17](17-dynamic-programming.md), [16](16-greedy.md) | Overlapping subproblems ⇒ DP |
| "**mod 1e9+7**" | Counting DP / combinatorics | [19](19-math-and-number-theory.md#modular-arithmetic) | Huge count ⇒ they want it counted, not listed |
| "**game**, both play **optimally**" | **Minimax DP** / Grundy | [17](17-dynamic-programming.md) | State = whose turn + position |
| "all **permutations / combinations / subsets**" | **Backtracking** | [15](15-recursion-and-backtracking.md) | Enumerate the decision tree |
| "**partition** into k / equal sum" | Backtracking or bitmask DP | [15](15-recursion-and-backtracking.md), [17](17-dynamic-programming.md#family-7--bitmask-dp) | `n` small ⇒ bitmask |
| "longest / shortest **path in a DAG**" | DP over topological order | [14](14-graphs-advanced.md#shortest-and-longest-path-in-a-dag) | DAG ⇒ no cycles ⇒ DP legal |

**Ranges, updates, and streaming:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**range sum** with **updates**" | **BIT** or segment tree | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) | Mutable ⇒ not a prefix array |
| "range **min/max** with updates" | **Segment tree** | [20](20-advanced-data-structures.md#-segment-tree) | Min/max not invertible ⇒ not BIT |
| "range sum, **no updates**" | **Prefix sums** | [04](04-arrays-and-strings.md#prefix-sums-1d) | Static ⇒ don't over-engineer |
| "**count smaller / inversions**" | BIT / merge sort | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree), [08](08-sorting-and-intervals.md) | Count-while-sweeping |
| "**stream / online** / one pass" | Heap, ordered map, **reservoir sampling** | [12](12-heaps-and-priority-queues.md), [20](20-advanced-data-structures.md#-ordered-structures-on-the-jvm) | Can't see the future |
| "**maximum XOR** of a pair" | **Binary trie** | [20](20-advanced-data-structures.md#-trie-prefix-tree) | Greedy bit-walk |
| "dedup / count uniques **at scale**" | Bloom filter / HyperLogLog (design round) | [20](20-advanced-data-structures.md#-probabilistic-structures) | Space-vs-exactness trade |

> ⚠️ **Two traps with keyword-matching.** (1) *"Subarray" vs "subsequence" flips the entire toolset* — contiguous ⇒ window/prefix-sum; non-contiguous ⇒ DP. Misreading one word costs the problem. (2) *A keyword is a prior, not a proof* — always confirm the [legality conditions](#-the-reverse-map--when-is-this-tool-even-legal) before committing. "Sorted" suggests binary search, but only if what you're searching for is *monotone*.

## 🗺 Decision Flowcharts

One giant flowchart would be unreadable, so here are **four** — pick the one matching your problem's shape, then follow the branches. These encode the keyword table as decisions. They're deliberately lossy: they get you to the *right family* in seconds, and you refine from there.

**Flowchart 1 — Arrays and strings.**

```mermaid
flowchart TD
    A["Array or string problem"] --> B{"Is the input sorted?"}
    B -->|"yes"| C{"Looking for a value or a pair?"}
    C -->|"a value with monotone check"| D["Binary search"]
    C -->|"a pair or partition"| E["Two pointers"]
    B -->|"no"| F{"Contiguous piece?"}
    F -->|"yes: subarray or substring"| G{"Fixed or variable length?"}
    G -->|"variable, with a constraint"| H["Sliding window"]
    G -->|"any range sum"| I["Prefix sums"]
    F -->|"no: subsequence, gaps allowed"| J["Dynamic programming"]
    A --> K{"Special signal?"}
    K -->|"next greater or smaller"| L["Monotonic stack"]
    K -->|"kth or top-k"| M["Heap or quickselect"]
    K -->|"values are 1..n"| N["Cyclic sort or index marking"]
    K -->|"prefix or dictionary"| O["Trie"]
```

**Flowchart 2 — Trees and graphs.**

```mermaid
flowchart TD
    A["Graph or tree problem"] --> B{"Tree or general graph?"}
    B -->|"tree"| C{"What is asked?"}
    C -->|"traverse or aggregate"| D["DFS or BFS"]
    C -->|"ancestor queries"| E["LCA, binary lifting"]
    B -->|"graph"| F{"Weighted edges?"}
    F -->|"no"| G["BFS for shortest path"]
    F -->|"yes, non-negative"| H["Dijkstra"]
    F -->|"yes, negatives"| I["Bellman-Ford"]
    A --> J{"Structural signal?"}
    J -->|"dependencies or ordering"| K["Topological sort"]
    J -->|"connected groups or merges"| L["Union-Find"]
    J -->|"all-pairs, small n"| M["Floyd-Warshall"]
    J -->|"connect all at min cost"| N["MST: Kruskal or Prim"]
    J -->|"grid of cells"| O["Grid BFS, DFS, or DP"]
```

**Flowchart 3 — Optimisation and counting.**

```mermaid
flowchart TD
    A["Optimisation or counting problem"] --> B{"What is the goal?"}
    B -->|"count number of ways"| C["Counting DP"]
    B -->|"minimise or maximise cost"| D{"Greedy-choice property holds?"}
    D -->|"yes, provably"| E["Greedy"]
    D -->|"no, choices interact"| F["Dynamic programming"]
    B -->|"list every configuration"| G["Backtracking"]
    A --> H{"Other signals?"}
    H -->|"min-max with monotone feasibility"| I["Binary search on the answer"]
    H -->|"two players, optimal"| J["Minimax or Grundy DP"]
    H -->|"n <= 20, pick a subset"| K["Bitmask DP"]
    H -->|"partition or arrange, n small"| L["Backtracking"]
```

**Flowchart 4 — Design and streaming.**

```mermaid
flowchart TD
    A["Design or streaming problem"] --> B{"What is the access pattern?"}
    B -->|"O#40;1#41; get and put with eviction"| C["LRU or LFU cache"]
    B -->|"nearest, floor, ceiling"| D["TreeMap or TreeSet"]
    B -->|"kth or median as data arrives"| E["Heap, or two heaps"]
    B -->|"range query with updates"| F{"Sum or min-max?"}
    F -->|"sum, invertible"| G["Fenwick / BIT"]
    F -->|"min, max, assign"| H["Segment tree"]
    B -->|"membership or count at scale"| I["Bloom filter, HyperLogLog"]
    B -->|"random sample from a stream"| J["Reservoir sampling"]
```

> 💡 **Use these as a triage, not a verdict.** The flowchart narrows you to a family in one pass; the [reverse map](#-the-reverse-map--when-is-this-tool-even-legal) then confirms the tool is *legal* for your specific problem. Family first, legality second, implementation third.

## 🔒 The Reverse Map — When Is This Tool Even Legal?

The keyword table tells you *what to try*. This table tells you *when you're allowed to*. **The single most common way strong-looking candidates fail is applying a pattern whose precondition doesn't hold** — binary searching a predicate that isn't monotone, running a greedy that has no greedy-choice property, using Dijkstra with negative edges. For each tool, know the **legality condition** and be ready to *say it out loud* ("this works because the predicate is monotone: once feasible, always feasible for larger x").

| Tool | Legal **only if…** | If the condition fails… | Chapter |
|---|---|---|---|
| **Two pointers** | The array is **sorted** (or the quantity you track is **monotone** as pointers move) | You skip valid pairs / miss the answer | [06](06-two-pointers-and-sliding-window.md) |
| **Sliding window** | **Shrinking never hurts** — extending right can only add, shrinking left can only remove, and the constraint is monotone in window size | Window gives wrong optima; use DP instead | [06](06-two-pointers-and-sliding-window.md) |
| **Binary search on the answer** | The feasibility predicate is **monotone**: `false…false true…true` (or reverse) over the value range | You binary-search a non-monotone function and land anywhere | [07](07-binary-search.md#binary-search-on-the-answer) |
| **Plain binary search** | The array is **sorted** by the key you compare | Comparisons point the wrong way | [07](07-binary-search.md) |
| **Greedy** | The **greedy-choice property** holds — a locally optimal pick is part of some global optimum — **and** optimal substructure | You get a plausible-looking wrong answer | [16](16-greedy.md) |
| **Dynamic programming** | **Overlapping subproblems** + **optimal substructure**; state fully captures the future | Exponential blow-up, or wrong memo (state too small) | [17](17-dynamic-programming.md) |
| **Dijkstra** | **No negative edge weights** | Can finalise a node too early ⇒ wrong distances | [14](14-graphs-advanced.md#dijkstras-algorithm) |
| **Topological sort** | The graph is a **DAG** (no directed cycle) | No valid ordering exists — detect the cycle | [13](13-graphs-fundamentals.md#topological-sort) |
| **BFS for shortest path** | Edges are **unweighted** (or all equal weight) | Layer count ≠ min cost; use Dijkstra | [13](13-graphs-fundamentals.md#breadth-first-search-bfs) |
| **Monotonic stack / deque** | You want **nearest greater/smaller** or a window extremum, and elements can be **discarded once dominated** | Keeping dominated elements breaks the invariant | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) |
| **Prefix sums** | The array is **static** between queries and the op is **invertible** (sum) | A single update invalidates the whole prefix array | [04](04-arrays-and-strings.md#prefix-sums-1d) |
| **Fenwick / BIT** | The aggregate is **invertible** (sum, count) | Can't do min/max — no inverse to subtract | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) |
| **Sparse table** | The merge is **idempotent** (min, max, gcd) **and** data is **static** | Sum double-counts overlap; updates break it | [20](20-advanced-data-structures.md#-sparse-table-and-binary-lifting) |
| **Quickselect** | You need an **order statistic** and can tolerate **average `O(n)`** (worst `O(n²)`) | Adversarial pivots ⇒ `O(n²)`; use median-of-medians or heap | [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| **Fast-slow (Floyd) cycle** | A **deterministic successor** (linked list / functional graph — each node has exactly one next) | Multiple successors ⇒ use DFS colours | [10](10-linked-lists.md#-fast--slow-pointers) |
| **Cyclic sort / index-as-hash** | Values are a **known bounded range** (usually `1..n`) usable as indices | Out-of-range values corrupt the mapping | [04](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick) |
| **Memoisation** | Subproblems are **pure and deterministic** (same inputs ⇒ same result), keyed by a **complete** state | Hidden state ⇒ wrong cached answers | [17](17-dynamic-programming.md#top-down-vs-bottom-up-one-problem-four-forms) |
| **Union-Find** | Connectivity only **grows** (edges added, never removed) — for offline deletions use rollback DSU | Deletions ⇒ plain DSU can't undo | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union) |

**The three you'll be grilled on most — rehearse the justification:**

- **Binary search on the answer needs monotonicity.** Say: *"Let `P(x)` = 'can we do it with budget x'. `P` is monotone — if `x` works, any larger `x` works — so there's a single threshold, and I binary-search for it."* If you can't articulate why `P` is monotone, **you don't yet know binary search is legal here.**
- **Greedy needs the greedy-choice property.** The honest move: *"I'll conjecture the greedy rule, then either prove it with an exchange argument or find a counterexample."* Interviewers love watching you *test* a greedy rather than assume it. When in doubt, DP is the safe fallback — it never needs the greedy-choice property.
- **Dijkstra needs non-negative weights.** With even one negative edge, Dijkstra can permanently commit to a node before a cheaper negative-edge path is discovered. Negative edges ⇒ **Bellman–Ford**; negative *cycle* ⇒ no shortest path exists (and Bellman–Ford detects it).

> ⚠️ **This section is the guardrail.** Before you write a line of code, state the legality condition for your chosen tool and check it against the problem. Ninety percent of "my solution is elegant but wrong" moments are a violated precondition — a non-monotone predicate, an unproven greedy, a negative edge. **Recognising the tool is 80% of the solve; verifying it's legal is the other 20% that keeps you from confidently shipping a wrong answer.**

## ⚖ Confusable Pairs

These are the tool pairs people mix up under pressure. Each row gives the distinguishing question that tells them apart.

| A vs B | Use **A** when… | Use **B** when… | The distinguishing question |
|---|---|---|---|
| **Sliding window** vs **two pointers** | Contiguous window with a size/constraint you grow and shrink | Two ends of a **sorted** array converging on a pair/partition | "Is it one moving window, or two ends closing in?" |
| **BFS** vs **DFS** | **Shortest path / fewest steps** in an unweighted graph; level-order | Reachability, connected components, path existence, backtracking | "Do I need the *shortest* path? Then BFS — DFS can't guarantee it." |
| **Greedy** vs **DP** | A provable local choice reaches the global optimum | Choices **interact**; you must consider combinations | "Can a locally best pick ever be globally wrong? If yes ⇒ DP." |
| **Backtracking** vs **DP** | You must **enumerate/return the actual configurations** | You only need a **count or an optimum value** over overlapping subproblems | "Do I list solutions, or just count/optimise? Listing ⇒ backtracking." |
| **Heap** vs **sorting** vs **quickselect** | Streaming / need top-k incrementally (heap); need everything ordered (sort); need **one** kth element (quickselect) | — | "Do I need all sorted, the top k, or just the kth?" |
| **Memoisation** (top-down) vs **tabulation** (bottom-up) | Recursion natural, sparse state space, hard to order | Full state space, want `O(1)` space tricks / no recursion overhead | "Is the recursion natural, or can I fill a table in order?" |
| **Monotonic stack** vs **monotonic deque** | **Nearest** greater/smaller element (one direction) | **Window** maximum/minimum (evict from *both* ends) | "Nearest element, or a sliding-window extreme?" |
| **Segment tree** vs **BIT** vs **prefix sums** | Range min/max/assign with updates (segtree); range **sum** with point updates (BIT); range sum, **no updates** (prefix) | — | "Updates? Invertible aggregate? Static?" |
| **Dijkstra** vs **BFS** vs **Bellman–Ford** | Weighted non-negative (Dijkstra); unweighted (BFS); **negative edges** (Bellman–Ford) | — | "Weighted? Any negative edges?" |
| **DFS colours** vs **Union-Find** for cycles | Directed graph / need the cycle itself | Undirected, edges added online, just "is there a cycle?" | "Directed? ⇒ DFS colours. Undirected + online? ⇒ DSU." |

### ⚖ Subset vs subsequence vs subarray vs substring — define all four

**People lose problems on this single distinction.** The four words look similar and mean very different things; misreading one flips your entire toolset. Here they are precisely, on the array `[a, b, c, d]`:

| Term | Definition | Order preserved? | Contiguous? | Example from `[a,b,c,d]` | Count for size n |
|---|---|---|---|---|---|
| **Subarray** | A **contiguous** block | ✅ yes | ✅ yes | `[b, c]` ✓ · `[b, d]` ✗ | `n(n+1)/2` |
| **Substring** | A subarray, but for **strings** (contiguous chars) | ✅ yes | ✅ yes | `"bc"` ✓ · `"bd"` ✗ | `n(n+1)/2` |
| **Subsequence** | Delete some elements, **keep the order** | ✅ yes | ❌ no | `[a, c, d]` ✓ · `[c, a]` ✗ | `2ⁿ` |
| **Subset** | Any selection; **order irrelevant** | ❌ no | ❌ no | `{a, c}` = `{c, a}` | `2ⁿ` |

**Why the distinction drives the tool:**

- **Subarray / substring (contiguous)** ⇒ **sliding window, prefix sums, Kadane, monotonic structures.** Contiguity is what makes a window meaningful. There are only `O(n²)` of them, and often you find the best in `O(n)`.
- **Subsequence (ordered, gaps allowed)** ⇒ **dynamic programming** almost always (LIS, LCS, edit distance). There are `2ⁿ` of them, so you never enumerate — you DP over `(index, state)`.
- **Subset (order irrelevant)** ⇒ **backtracking** to enumerate, or **bitmask DP** when `n ≤ 20`. Because order doesn't matter, you make an include/exclude decision per element.

> ⚠️ **The classic trap:** "longest increasing **subsequence**" (DP, `O(n log n)`) vs "longest increasing **subarray**" (one linear scan). Same adjective, completely different problem, because one word — *subsequence* vs *subarray* — changed whether gaps are allowed. **Underline these words when you read a statement.**

> 💡 **Memory hook:** *Sub**array** and sub**string** are the contiguous twins (array/string = a run of adjacent cells). Sub**sequence** keeps the **sequence** (order) but allows gaps. Sub**set** is a **set** — order and adjacency both irrelevant.*

## ⬆ From Brute Force to Optimal

**Always start from a correct brute force** — it clarifies the problem, gives you a baseline, and reveals the *repeated work* that the optimisation eliminates. Then look for one of these standard upgrade paths. Almost every optimisation is "I'm recomputing something; cache it, order it, or prune it."

| The brute-force smell | Upgrade to | Speedup | Why it works | Chapter |
|---|---|---|---|---|
| Nested loops checking `a[i] + a[j]` or `a[i] == target − a[j]` | **HashMap** of seen values | `O(n²) → O(n)` | Trade the inner loop for `O(1)` lookup | [05](05-hashing.md) |
| Nested loops on **sorted** data seeking a pair/sum | **Two pointers** | `O(n²) → O(n)` | Monotonic movement skips impossible pairs | [06](06-two-pointers-and-sliding-window.md) |
| Recomputing `sum(a[l..r])` for many ranges | **Prefix sums** | `O(nq) → O(n + q)` | Precompute once, answer by subtraction | [04](04-arrays-and-strings.md#prefix-sums-1d) |
| Recomputing the same recursive subproblem | **Memoisation / tabulation** | exponential `→` polynomial | Each subproblem solved once | [17](17-dynamic-programming.md) |
| Re-scanning for the max/min of a moving window | **Heap** or **monotonic deque** | `O(nk) → O(n log n)` or `O(n)` | Maintain the extreme incrementally | [12](12-heaps-and-priority-queues.md), [09](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum) |
| Trying **every threshold/value** and testing it | **Binary search on the answer** | `O(nV) → O(n log V)` | Monotone feasibility ⇒ bisect | [07](07-binary-search.md#binary-search-on-the-answer) |
| Checking all pairs for an order-based property | **Sort first**, then linear/two-pointer | `O(n²) → O(n log n)` | Sorting exposes structure | [08](08-sorting-and-intervals.md) |
| Repeated "**next greater/smaller**" scans | **Monotonic stack** | `O(n²) → O(n)` | Each element pushed/popped once | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) |
| Repeated "have I seen x?" membership tests | **HashSet** | `O(n²) → O(n)` | `O(1)` membership | [05](05-hashing.md) |
| Repeated string **prefix** matching against a word set | **Trie** | `O(N·L) → O(L)` per query | Share prefixes, walk once | [20](20-advanced-data-structures.md#-trie-prefix-tree) |
| Re-summing/re-min over a **mutable** range | **BIT / segment tree** | `O(nq) → O(q log n)` | Log-time range ops on updates | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) |
| Trying all orderings/permutations of `n ≤ 20` (e.g. TSP, assignment) | **Bitmask DP** | `O(n!) → O(2ⁿ·n)` | Reuse overlapping "set of visited items" states | [17](17-dynamic-programming.md#family-7--bitmask-dp) |
| Finding kth element by full sort | **Quickselect** or **heap** | `O(n log n) → O(n)` avg / `O(n log k)` | You don't need everything ordered | [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| BFS/DFS re-run after every connectivity change | **Union-Find** | `O(V+E)` per query `→ O(α)` | Incremental connectivity | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union) |

**The meta-pattern behind the whole table:** every upgrade removes **repeated work** by one of three moves —

1. **Cache it.** You computed something and threw it away, then needed it again → store it (hashmap, prefix sums, memoisation, BIT).
2. **Order it.** The data has structure you're not exploiting → sort, or keep it sorted (two pointers, binary search, TreeMap).
3. **Prune it.** You're exploring branches that can't win → cut them (backtracking pruning, monotonic-stack eviction, branch-and-bound, the "null out found leaves" trick in Word Search II).

> 💡 **In the interview, narrate the upgrade.** *"Brute force is `O(n²)` because for each `i` I re-scan for its complement. I'm repeating membership checks — so I'll cache seen values in a hash set and drop it to `O(n)."* Showing the *reason* for the speedup (not just the faster code) is exactly the signal that separates the candidates who understand from those who memorised. See [02 · Problem-Solving Framework](02-problem-solving-framework.md) for how to sequence this out loud.

## 🎓 Ten "Name the Tool" Drills

Active recall beats re-reading tables. For each statement below, **name the tool and the signal that points to it before expanding the answer.** The reveal explains the *reasoning*, not just the name — that reasoning is the skill.

**Drill 1.** *"You have `n ≤ 18` cities and a distance between every pair. Find the shortest tour that visits every city exactly once and returns home."*

<details><summary>Reveal</summary>

- **Signal:** `n ≤ 18` (tiny!) + "visit every city exactly once" (a subset/permutation of visited cities).
- **Tool:** **Bitmask DP** (Held–Karp), state `dp[mask][last]`. `2ⁿ · n` states.
- **Why:** The constraint screams exponential-is-fine (`2¹⁸ ≈ 260k`). "Visit each once" ⇒ track the *set* of visited cities as a bitmask. A greedy/nearest-neighbour tour is not optimal, so DP over subsets. See [17 · DP](17-dynamic-programming.md#family-7--bitmask-dp).
</details>

**Drill 2.** *"Given `nums` and a `threshold`, find the smallest positive integer `divisor` such that the sum of `ceil(x / divisor)` over all `x` is ≤ `threshold`."*

<details><summary>Reveal</summary>

- **Signal:** "smallest value such that a condition holds" + the condition is **monotone** (bigger divisor ⇒ smaller sum).
- **Tool:** **Binary search on the answer** over the divisor.
- **Why:** Feasibility `P(divisor) = (sum ≤ threshold)` flips from false to true exactly once as the divisor grows — a monotone predicate. Bisect the threshold in `O(n log(max))`. See [07 · Binary Search](07-binary-search.md#binary-search-on-the-answer).
</details>

**Drill 3.** *"Return the `k` most frequent elements in an array."*

<details><summary>Reveal</summary>

- **Signal:** "top k" + "frequent".
- **Tool:** **HashMap for counts + heap of size k** (`O(n log k)`), or **bucket sort by frequency** (`O(n)`).
- **Why:** Count first (hashmap), then select top k. A size-k min-heap keeps the k largest; or bucket by frequency `0..n` and read from the top for linear time. See [12 · Heaps](12-heaps-and-priority-queues.md).
</details>

**Drill 4.** *"Numbers arrive one at a time; after each arrival, report the median of everything seen so far."*

<details><summary>Reveal</summary>

- **Signal:** "arrive one at a time" (stream/online) + "median."
- **Tool:** **Two heaps** — a max-heap for the lower half, a min-heap for the upper half.
- **Why:** Keep the halves balanced (sizes differ by ≤ 1); the median is a heap top (or the average of both). Each insert is `O(log n)`. A sort-per-query would be `O(n log n)` each. See [12 · Heaps](12-heaps-and-priority-queues.md#two-heaps-for-a-running-median).
</details>

**Drill 5.** *"How many distinct ways can you climb `n` stairs taking 1 or 2 steps at a time?"*

<details><summary>Reveal</summary>

- **Signal:** "how many ways" + choices that build on subproblems.
- **Tool:** **Counting DP** — `ways[i] = ways[i−1] + ways[i−2]` (it's Fibonacci).
- **Why:** "Count the ways" + overlapping subproblems ⇒ DP. Ways to reach step `i` = ways to reach `i−1` (then +1) plus ways to reach `i−2` (then +2). `O(n)` time, `O(1)` space. See [17 · DP](17-dynamic-programming.md).
</details>

**Drill 6.** *"Given a list of courses and their prerequisites, return a valid order to complete them, or report that none exists."*

<details><summary>Reveal</summary>

- **Signal:** "prerequisites / ordering / dependencies" + "or report impossible."
- **Tool:** **Topological sort** (Kahn's BFS on in-degrees, or DFS), which also **detects the cycle**.
- **Why:** Dependencies form a directed graph; a valid order exists iff it's a DAG. If the topo sort emits fewer than all nodes, there's a cycle ⇒ impossible. See [13 · Graphs Fundamentals](13-graphs-fundamentals.md#topological-sort).
</details>

**Drill 7.** *"Find the length of the longest substring containing at most `k` distinct characters."*

<details><summary>Reveal</summary>

- **Signal:** "**substring**" (contiguous!) + "at most k" (a constraint that only tightens as the window grows).
- **Tool:** **Sliding window** with a hashmap of character counts.
- **Why:** Contiguous + a monotone constraint (too many distinct ⇒ shrink from the left) ⇒ variable-size window. Grow right, shrink left when distinct > k, track the max width. `O(n)`. See [06 · Sliding Window](06-two-pointers-and-sliding-window.md).
</details>

**Drill 8.** *"Each account has a name and a list of emails. Merge all accounts that share at least one email into one person."*

<details><summary>Reveal</summary>

- **Signal:** "merge" + "share at least one" (transitive grouping).
- **Tool:** **Union-Find** over emails (DFS/BFS also works).
- **Why:** Shared email ⇒ same person, and the relation is transitive (A–B share, B–C share ⇒ A, B, C are one) — exactly what DSU maintains. Union emails, then group by representative. See [20 · Union-Find](20-advanced-data-structures.md#-union-find-disjoint-set-union).
</details>

**Drill 9.** *"For each day's temperature, output how many days you must wait for a warmer day (0 if none)."*

<details><summary>Reveal</summary>

- **Signal:** "next warmer/greater element to the right."
- **Tool:** **Monotonic stack** (decreasing, holding indices).
- **Why:** "Next greater element" is the textbook monotonic-stack trigger. Keep a stack of indices with decreasing temperatures; when today is warmer, pop and resolve their waiting time. Each index is pushed/popped once ⇒ `O(n)`. See [09 · Stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece).
</details>

**Drill 10.** *"An array of `n + 1` integers has every value in `1..n`; exactly one value repeats. Find it **without modifying the array** and in `O(1)` extra space."*

<details><summary>Reveal</summary>

- **Signal:** "values in `1..n`" + "`O(1)` space" + "don't modify."
- **Tool:** **Floyd's fast-slow cycle detection** (treat `next = nums[i]`).
- **Why:** The value constraints normally suggest cyclic sort / negation marking — but "no modification" rules those out, and "`O(1)` space" rules out a hash set. Reframe: `i → nums[i]` is a functional graph with `n+1` nodes into `1..n`, so it must contain a cycle whose entrance is the duplicate. Fast-slow finds it in `O(n)`, `O(1)`. See [10 · Linked Lists](10-linked-lists.md#-fast--slow-pointers). *This one rewards reading **all** the constraints — two of them exist specifically to eliminate the easy tools.*
</details>

> 💡 **The habit these build:** read the statement, underline the size of `n`, underline the load-bearing nouns (*subarray*, *prerequisites*, *stream*), state the candidate tool **and its legality condition**, then code. Do that on every problem and pattern-recognition stops being luck.

---

**Read it as one sentence:** *You don't beat interviews by memorising solutions — you beat them by reading the constraints and keywords as a language that names the tool, then checking that the tool is actually legal before you write a line; this chapter is that language, and every other chapter is its vocabulary.*

**Where to go next:** drill the mappings against real problems in [22 · Study Plan and Problem Sets](22-study-plan-and-problem-sets.md), rehearse narrating the recognition out loud in [23 · Mock Interview Playbook](23-mock-interview-playbook.md), and keep [27 · Cheatsheet](27-cheatsheet.md) open for the condensed version of every table here.

---

## 📚 References & further reading

**Deep dives**
- [NeetCode Roadmap](https://neetcode.io/roadmap) — the dependency graph of patterns, in the order this chapter recommends learning them.
- [Tech Interview Handbook · Algorithms cheatsheet](https://www.techinterviewhandbook.org/algorithms/study-cheatsheet/) — per-topic "when to use" cues that mirror the keyword→tool table.
- [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) — read from §3 on to see how constraints imply target complexity (free PDF).

**Drill the mapping**
- [USACO Guide](https://usaco.guide/) — modules organised by technique, training signal→tool recall.
- [CP-Algorithms](https://cp-algorithms.com/) — browse by category to memorise which structure answers which query.

**Practice**
- [NeetCode · Practice](https://neetcode.io/practice) — filter by pattern and time yourself *naming the tool* before coding.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [20 · Advanced Data Structures](20-advanced-data-structures.md) | [README](README.md) | [22 · Study Plan and Problem Sets](22-study-plan-and-problem-sets.md) |
