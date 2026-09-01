# 21 · Pattern Recognition — Reading a Problem and Knowing the Tool

> This is the guide's decision engine. Every other chapter teaches you a tool; this one teaches you **which tool the problem is secretly asking for.** If you only re-read one chapter before an interview, make it this one.

**In this chapter:**

- [🧭 The Thesis](#-the-thesis)
- [🧪 Raw Prompt → Algorithm Walkthrough](#-raw-prompt--algorithm-walkthrough)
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
- **Recognising the tool removes much of the uncertainty.** Once you know "this is
  a binary-search-on-the-answer problem," the implementation becomes far more
  mechanical—but legality, boundaries, and verification still decide correctness.

The rest of this chapter is that mapping, made explicit and drilled: constraints → complexity, keywords → tools, the flowcharts that branch from problem-shape to algorithm-family, the **legality conditions** that tell you when a tool is *unsound* (the #1 way strong-looking candidates fail), the confusable pairs people mix up, the standard brute-force→optimal upgrades, and ten drills to practise the reflex.

> 💡 **How to train this:** after solving any problem, don't just note the solution — note **the signal that should have pointed you there**. "n was 20 → bitmask DP." "It said *contiguous* → sliding window." Build your own signal→tool table. This chapter is a starting one; your reps personalise it.

---

## 🧪 Raw Prompt → Algorithm Walkthrough

Pattern recognition is **constraint solving**, not keyword bingo. A word such as “substring” proposes a family; the guarantees decide whether a member of that family is legal.

### The question-decoding card

| Decoder field | What to extract verbatim or paraphrase | What it does to the search space |
|---|---|---|
| **What is given / asked?** | Input shape, permitted operations, exact output, tie-breaking | Separates “return a value” from “return a witness/path/configuration” |
| **Constraints / guarantees** | `n`, value range, sortedness, positivity, graph direction/weights, online/static | Establishes the target complexity and legality conditions |
| **Extracted signals** | Contiguous, order preserved, repeated queries, threshold, dependencies, nearest, top-k | Produces 2–3 candidates—not a verdict |
| **Legal tools** | Candidate + invariant/precondition stated in one sentence | Removes attractive but unsound choices |
| **Target complexity** | Maximum acceptable time and space at the largest input | Rejects brute force quantitatively |
| **Next diagnostic move** | Tiny counterexample, monotonicity check, draw state graph, or trace one operation | Breaks ties between the surviving candidates |

```mermaid
flowchart LR
    A["Raw prompt"] --> B["Rewrite given + asked"]
    B --> C["Read constraints<br/>and guarantees"]
    C --> D["Generate 2-3 candidates"]
    D --> E{"Can I state each<br/>legality condition?"}
    E -->|"no"| F["Reject or find a counterexample"]
    E -->|"yes"| G["Match target complexity"]
    G --> H["Trace a tiny sample"]
    H --> I["Commit to algorithm"]
```

### Concrete walkthrough: do not stop at the word “subarray”

**Paraphrased prompt.** Given up to `100,000` **positive** package weights and a target `S`, return the minimum length of a contiguous block whose total is at least `S`; return `0` if no block qualifies.

**Sample / expected output.** `weights=[2,3,1,2,4,3]`, `S=7` → `2`, because `[4,3]` is the shortest qualifying block.

| Decoder field | Filled-in reasoning |
|---|---|
| **Given / asked** | Positive array; find a minimum-length **contiguous** interval satisfying a lower-bound sum |
| **Constraints / guarantees** | `n≤10^5` rules out checking all `O(n²)` intervals; positivity means removing the left item never increases the sum |
| **Extracted signals** | “contiguous” suggests window/prefix sums; “minimum satisfying” suggests shrink aggressively once valid |
| **Legal tools** | Variable sliding window is legal **because all values are positive**, so right expansion never lowers the sum and left shrinking never raises it |
| **Target complexity** | `O(n)` or `O(n log n)` time; `O(1)` extra space is available |
| **Next diagnostic move** | Ask whether negative values are allowed. If yes, this window proof collapses |

**Brute force.** Start every left endpoint, extend right until the sum reaches `S`, and keep the minimum: `O(n²)` time. Prefix sums reduce each interval sum to `O(1)` but still leave `O(n²)` intervals.

**Competing algorithms and trade-offs.**

- Positive values: sliding window is `O(n)` and simplest.
- Non-negative prefix sums: binary-search the first sufficient prefix for each left endpoint, `O(n log n)`.
- Arbitrary negative values: neither ordinary window nor monotone prefix binary search is legal; a prefix-sum + monotonic deque approach handles the harder variant.

**Correctness idea.** For each right endpoint, after the inner loop finishes, the window has been shrunk through every valid left boundary, so the shortest qualifying window ending at that right endpoint was considered. Positivity guarantees a discarded left endpoint can never become useful again.

**State walkthrough.**

| `right` / added | Sum before shrinking | Shrink actions | Best |
|---|---:|---|---:|
| `0 / 2` | 2 | none | — |
| `1 / 3` | 5 | none | — |
| `2 / 1` | 6 | none | — |
| `3 / 2` | 8 | record length 4; remove 2 → sum 6 | 4 |
| `4 / 4` | 10 | record 4; remove 3 → 7, record 3; remove 1 → 6 | 3 |
| `5 / 3` | 9 | record 3; remove 2 → 7, record 2; remove 4 → 3 | **2** |

**Kotlin core.**

```kotlin
fun minLengthAtLeast(target: Long, a: IntArray): Int {
    var left = 0
    var sum = 0L
    var best = Int.MAX_VALUE
    for (right in a.indices) {
        sum += a[right]
        while (sum >= target) {
            best = minOf(best, right - left + 1)
            sum -= a[left++]
        }
    }
    return if (best == Int.MAX_VALUE) 0 else best
}
```

> ⚠️ **Keyword-only failure mode:** seeing “subarray” and reflexively writing a window is wrong when negative numbers can make shrinking increase the future potential. The decisive signal was not the noun; it was the **positivity guarantee that proved monotonic movement legal**.

### Named-tool translation for beginners

This is a **synthesis chapter**, so it does not repeat every implementation.
When a surname or short label appears, first translate it into the plain action
below, then follow the teaching link for the invariant, template, and edge
cases.

| Name used here | Plain-language meaning | Use / failure check | Teaching chapter |
|---|---|---|---|
| **Kadane's algorithm** | Keep the best subarray sum ending here; discard a negative running prefix | Maximum-sum **contiguous** range; it is not a subsequence algorithm | [04 · Arrays](04-arrays-and-strings.md#kadanes-algorithm) |
| **Cyclic sort / index marking** | Use a bounded value as an array position | Legal only when values map safely into a known index range; mutation rules matter | [04 · Arrays](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick) |
| **Quickselect** | Partition around pivots until the wanted rank lands in place | One in-memory rank; expected `O(n)`, worst `O(n²)`, usually mutates input | [08 · Sorting](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| **Floyd's cycle detection** | Move one pointer one step and another two steps in a deterministic next-pointer graph | Every state must have one next state; this is different from Floyd–Warshall | [10 · Linked Lists](10-linked-lists.md#-fast--slow-pointers) |
| **Floyd–Warshall** | Repeatedly allow each vertex as an intermediate in all-pairs paths | `O(V³)`; useful only for fairly small graphs | [14 · Advanced Graphs](14-graphs-advanced.md#floydwarshall) |
| **Kahn's algorithm** | Repeatedly remove directed vertices with indegree zero | Produces a topological order; leftover vertices mean a directed cycle | [13 · Graphs](13-graphs-fundamentals.md#topological-sort) |
| **Dijkstra / Bellman–Ford** | Relax distance estimates; Dijkstra finalises cheapest non-negative frontiers, Bellman–Ford repeats all edges | Any negative edge makes ordinary Dijkstra illegal | [14 · Advanced Graphs](14-graphs-advanced.md#dijkstras-algorithm) |
| **Kruskal / Prim** | Grow a minimum spanning tree by cheapest safe edge / cheapest edge leaving the built tree | Connect all vertices at minimum total edge cost; not a shortest-path tree | [14 · Advanced Graphs](14-graphs-advanced.md#mst--the-cut-and-cycle-properties) |
| **Held–Karp** | Bitmask DP whose state is “visited set + last city” | Travelling-salesman-sized inputs around `n≤18–20`; still exponential | [17 · Dynamic Programming](17-dynamic-programming.md#travelling-salesman-bitmask-heldkarp) |
| **Reservoir sampling** | Keep a uniform random sample while reading an unknown-length stream once | Requires correct replacement probabilities and a trustworthy RNG | [19 · Math and Probability](19-math-and-number-theory.md#reservoir-sampling--uniform-pick-from-a-stream-of-unknown-length) |
| **Meet-in-the-middle** | Split about 40 choices into two halves, enumerate each half, then match compatible half-results | Cuts `2^n` to roughly `2^(n/2)`, but still needs memory and a way to combine halves | Explained here; compare [17 · Bitmask DP](17-dynamic-programming.md#family-7--bitmask-dp) |
| **Matrix-chain / interval DP** | Solve every interval `[l,r]` by trying its final split point | Only when subproblems are contiguous intervals and `O(n³)` fits | [17 · Dynamic Programming](17-dynamic-programming.md#matrix-chain-multiplication-classic) |
| **Matrix exponentiation / fast doubling** | Jump through a recurrence in powers of two instead of advancing one term at a time | Useful for huge recurrence indices; arithmetic overflow or missing modulus is the common failure | [19 · Math](19-math-and-number-theory.md#matrix-exponentiation--linear-recurrences-in-olog-n) |
| **Sieve of Eratosthenes** | Mark multiples to find every prime up to `n` in one batch | Use when the whole range is bounded; memory is `O(n)` and a one-number primality test may be cheaper | [19 · Math](19-math-and-number-theory.md#sieve-of-eratosthenes--all-primes-up-to-n) |
| **Minimax / Grundy** | Model a game state and assume each player chooses their best future result; Grundy numbers are a specialist shortcut for impartial games | The state must include everything affecting future legal moves; cycles need explicit handling | Explained here; [24 · CP](24-competitive-programming.md) gives Grundy awareness |
| **Branch-and-bound** | Enumerate choices but stop a branch when a proven bound says it cannot beat the best answer | Can be fast on friendly inputs but keeps exponential worst-case time | [15 · Backtracking](15-recursion-and-backtracking.md) |

---

## 📏 The Constraint Table

**The size of `n` is the single fastest signal available**, because it tells you the *target complexity* before you've understood anything else. Work **backwards** from the constraint to the allowed complexity, and that eliminates most tools instantly.

The rule of thumb: **a modern CPU does very roughly `10⁸` simple operations per second** in a compiled/JVM language, and interview/CP time limits are ~1 second. So your algorithm's operation count at the maximum `n` should sit around `10⁸` or below.

> ⚠️ **This is a heuristic, not a law.** The `10⁸` figure is order-of-magnitude only — the true constant swings by 10× depending on constant factors (cache behaviour, hashing, allocation, `%` operations, JVM warmup, recursion overhead). Treat it as *"which complexity class am I aiming for,"* never as *"3·10⁸ will pass but 4·10⁸ won't."* When you're on a boundary, assume the *safer* (faster) target.

| `n` up to | Target complexity | Tools that fit | Signal |
|---|---|---|---|
| **≤10** *(sometimes 11–12 with strong pruning)* | `O(n!)`, `O(2ⁿ · n)` | Backtracking over all permutations; brute-force all orderings | "try every arrangement," tiny search |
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
| "**duplicates in 1..n**" / "missing number 1..n" | Cyclic sort / negation marking / Floyd cycle detection | [04](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick), [10](10-linked-lists.md#-fast--slow-pointers) | Values may be indices; no-mutation + O(1)-space may force Floyd |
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
| "shortest path with **negative** edges" | **Bellman–Ford** | [14](14-graphs-advanced.md#bellmanford) | Dijkstra is unsound with negatives |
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
| "**game**, both play **optimally**" | Game-state DP / **minimax** | [17](17-dynamic-programming.md), [24](24-competitive-programming.md) | State includes the position and whose turn; Grundy is a later impartial-game special case |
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
| "**stream / online** / one pass" | Heap, ordered map, **reservoir sampling** | [12](12-heaps-and-priority-queues.md), [20](20-advanced-data-structures.md#-ordered-structures-on-the-jvm), [19](19-math-and-number-theory.md#reservoir-sampling--uniform-pick-from-a-stream-of-unknown-length) | Choose by output: top-k, ordered neighbour, or uniform random sample |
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
    H -->|"two players, optimal"| J["Game-state DP or minimax"]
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
    B -->|"membership at scale"| I["Bloom filter"]
    B -->|"per-key frequency at scale"| K["Count-Min Sketch"]
    B -->|"distinct-count estimate"| L["HyperLogLog"]
    B -->|"random sample from a stream"| J["Reservoir sampling"]
```

> 💡 **Use these as a triage, not a verdict.** The flowchart narrows you to a family in one pass; the [reverse map](#-the-reverse-map--when-is-this-tool-even-legal) then confirms the tool is *legal* for your specific problem. Family first, legality second, implementation third.

## 🔒 The Reverse Map — When Is This Tool Even Legal?

The keyword table tells you *what to try*. This table tells you *when you're allowed to*. **The single most common way strong-looking candidates fail is applying a pattern whose precondition doesn't hold** — binary searching a predicate that isn't monotone, running a greedy that has no greedy-choice property, using Dijkstra with negative edges. For each tool, know the **legality condition** and be ready to *say it out loud* ("this works because the predicate is monotone: once feasible, always feasible for larger x").

| Tool | Legal **only if…** | If the condition fails… | Chapter |
|---|---|---|---|
| **Two pointers** | The array is **sorted** (or the quantity you track is **monotone** as pointers move) | You skip valid pairs / miss the answer | [06](06-two-pointers-and-sliding-window.md) |
| **Fixed-size sliding window** | The question asks about every contiguous window of one fixed width `k` | If widths vary, a fixed update rule cannot represent the search | [06](06-two-pointers-and-sliding-window.md) |
| **Variable-size sliding window** | Once a boundary is discarded, extending later cannot make that old boundary useful again; prove the validity/score rule is monotone | Consider prefix sums + hashing, a monotonic deque, binary search, or another problem-specific tool—not automatically DP | [06](06-two-pointers-and-sliding-window.md) |
| **Binary search on the answer** | The feasibility predicate is **monotone**: `false…false true…true` (or reverse) over the value range | You binary-search a non-monotone function and land anywhere | [07](07-binary-search.md#binary-search-on-the-answer) |
| **Plain binary search** | The array is **sorted** by the key you compare | Comparisons point the wrong way | [07](07-binary-search.md) |
| **Greedy** | The **greedy-choice property** holds — a locally optimal pick is part of some global optimum — **and** optimal substructure | You get a plausible-looking wrong answer | [16](16-greedy.md) |
| **Dynamic programming** | A complete state and valid acyclic dependency/recurrence let each state be evaluated once; overlap is what makes memoisation especially useful | Incomplete state gives wrong answers; an enormous state space may still be exponential | [17](17-dynamic-programming.md) |
| **Dijkstra** | **No negative edge weights** | Can finalise a node too early ⇒ wrong distances | [14](14-graphs-advanced.md#dijkstras-algorithm) |
| **Topological sort** | A complete order exists only for a **DAG**; Kahn/three-colour DFS may still run on a cyclic directed graph to detect failure | A cycle means no complete ordering exists | [13](13-graphs-fundamentals.md#topological-sort) |
| **BFS for shortest path** | Edges are **unweighted** (or all equal weight) | Layer count ≠ min cost; use Dijkstra | [13](13-graphs-fundamentals.md#breadth-first-search-bfs) |
| **Monotonic stack / deque** | You want **nearest greater/smaller** or a window extremum, and elements can be **discarded once dominated** | Keeping dominated elements breaks the invariant | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) |
| **Prefix sums** | The array is **static** between queries and the op is **invertible** (sum) | A single update invalidates the whole prefix array | [04](04-arrays-and-strings.md#prefix-sums-1d) |
| **Fenwick / BIT** | The aggregate is **invertible** (sum, count) | Can't do min/max — no inverse to subtract | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) |
| **Sparse table** | The merge is **idempotent** (min, max, gcd) **and** data is **static** | Sum double-counts overlap; updates break it | [20](20-advanced-data-structures.md#-sparse-table-and-binary-lifting) |
| **Quickselect** | You need an **order statistic** and can tolerate **average `O(n)`** (worst `O(n²)`) | Adversarial pivots ⇒ `O(n²)`; use median-of-medians or heap | [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| **Fast-slow (Floyd) cycle** | A **deterministic successor** (linked list / functional graph — each node has exactly one next) | Multiple successors ⇒ use DFS colours | [10](10-linked-lists.md#-fast--slow-pointers) |
| **Cyclic sort / index-as-hash** | Values are a **known bounded range** (usually `1..n`) usable as indices | Out-of-range values corrupt the mapping | [04](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick) |
| **Memoisation** | Subproblems are **pure and deterministic** (same inputs ⇒ same result), keyed by a **complete** state | Hidden state ⇒ wrong cached answers | [17](17-dynamic-programming.md#top-down-vs-bottom-up-one-problem-four-forms) |
| **Union-Find** | You need connectivity/components in a static graph or under insert-only updates | Online deletions cannot be undone by plain DSU; use offline reversal/rollback or another structure | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union) |

**The three you'll be grilled on most — rehearse the justification:**

- **Binary search on the answer needs monotonicity.** Say: *"Let `P(x)` = 'can we do it with budget x'. `P` is monotone — if `x` works, any larger `x` works — so there's a single threshold, and I binary-search for it."* If you can't articulate why `P` is monotone, **you don't yet know binary search is legal here.**
- **Greedy needs the greedy-choice property.** The honest move: *"I'll conjecture the greedy rule, then either prove it with an exchange argument or find a counterexample."* Interviewers love watching you *test* a greedy rather than assume it. When in doubt, DP is the safe fallback — it never needs the greedy-choice property.
- **Dijkstra needs non-negative weights.** With even one negative edge, Dijkstra can permanently commit to a node before a cheaper negative-edge path is discovered. Negative edges ⇒ **Bellman–Ford**; negative *cycle* ⇒ no shortest path exists (and Bellman–Ford detects it).

> ⚠️ **This section is the guardrail.** Before you write a line of code, state the
> legality condition for your chosen tool and check it against the problem. Many
> elegant-looking wrong solutions come from a violated precondition—a non-monotone
> predicate, an unproven greedy rule, or a negative edge. Recognising a candidate
> tool is only the start; proving it is legal prevents confident wrong answers.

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
| Re-scanning for the max/min of a moving window | **Heap** or **monotonic deque** | `O(nk) → O(n log k)` or `O(n)` | Maintain the extreme incrementally | [12](12-heaps-and-priority-queues.md), [09](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum) |
| Trying **every threshold/value** and testing it | **Binary search on the answer** | `O(nV) → O(n log V)` | Monotone feasibility ⇒ bisect | [07](07-binary-search.md#binary-search-on-the-answer) |
| Checking all pairs for an order-based property | **Sort first**, then linear/two-pointer | `O(n²) → O(n log n)` | Sorting exposes structure | [08](08-sorting-and-intervals.md) |
| Repeated "**next greater/smaller**" scans | **Monotonic stack** | `O(n²) → O(n)` | Each element pushed/popped once | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) |
| Repeated "have I seen x?" membership tests | **HashSet** | `O(n²) → O(n)` | `O(1)` membership | [05](05-hashing.md) |
| Repeated string **prefix** matching against a word set | **Trie** | `O(N·L) → O(L)` per query | Share prefixes, walk once | [20](20-advanced-data-structures.md#-trie-prefix-tree) |
| Re-summing/re-min over a **mutable** range | **BIT / segment tree** | `O(nq) → O(q log n)` | Log-time range ops on updates | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) |
| Trying all orderings/permutations of small `n` | **Bitmask DP** | Assignment-style DP: `O(2ⁿ·n)`; Held–Karp TSP: `O(2ⁿ·n²)` | Reuse overlapping "set of visited items" states | [17](17-dynamic-programming.md#family-7--bitmask-dp) |
| Finding kth element by full sort | **Quickselect** or **heap** | `O(n log n) → O(n)` avg / `O(n log k)` | You don't need everything ordered | [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| BFS/DFS re-run after every connectivity change | **Union-Find** | `O(V+E)` per query `→ O(α)` | Incremental connectivity | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union) |

**The meta-pattern behind the whole table:** every upgrade removes **repeated work** by one of three moves —

1. **Cache it.** You computed something and threw it away, then needed it again → store it (hashmap, prefix sums, memoisation, BIT).
2. **Order it.** The data has structure you're not exploiting → sort, or keep it sorted (two pointers, binary search, TreeMap).
3. **Prune it.** You're exploring branches that can't win → cut them (backtracking pruning, monotonic-stack eviction, branch-and-bound, the "null out found leaves" trick in Word Search II).

> 💡 **In the interview, narrate the upgrade.** *"Brute force is `O(n²)` because for each `i` I re-scan for its complement. I'm repeating membership checks — so I'll cache seen values in a hash set and drop it to `O(n)."* Showing the *reason* for the speedup (not just the faster code) is exactly the signal that separates the candidates who understand from those who memorised. See [02 · Problem-Solving Framework](02-problem-solving-framework.md) for how to sequence this out loud.

## 🎓 Ten "Name the Tool" Drills

Active recall beats re-reading tables. For each statement below, **name the tool and the signal that points to it before expanding the answer.** The reveal explains the *reasoning*, not just the name — that reasoning is the skill.

The drill prompt is the **paraphrased statement**. Before opening a reveal, also predict a sample output, the brute force, one competitor, and the first two state transitions. This audit table supplies those pieces so each drill can be studied as a compact worked example rather than as a keyword flashcard.

| # | Sample → expected | Brute force | Competing algorithms / trade-off | Correctness idea + representative state trace |
|---:|---|---|---|---|
| 1 | 4-city symmetric matrix `[[0,10,15,20],[10,0,35,25],[15,35,0,30],[20,25,30,0]]` → tour cost `80` | Enumerate `(n-1)!` tours | Held–Karp `O(2^n n²)`; branch-and-bound may prune well but has exponential worst case | `dp[mask][v]` is the cheapest path from city 0 visiting exactly `mask` and ending at `v`; e.g. `dp[0011][1]=10`, then extend to city 3 |
| 2 | `nums=[1,2,5,9]`, threshold `6` → divisor `5` | Test every divisor `1..max(nums)` | Sort does not create the needed answer; binary search is legal because feasibility changes only false→true | At `d=5`, sum is `1+1+1+2=5` (feasible); at `d=3`, it is `1+1+2+3=7` (not), so move the lower bound above 3 |
| 3 | `[1,1,1,2,2,3]`, `k=2` → `{1,2}` in any order | Recount every value, then repeatedly scan for the largest | Heap `O(n log k)` is good for streaming/small `k`; buckets give `O(n)` but use `O(n)` slots; full sort is `O(u log u)` | Count map becomes `{1:3,2:2,3:1}`; a size-2 min-heap evicts **value 3** (frequency 1) and retains **values 1 and 2** |
| 4 | stream `[1,2,3]` → medians `[1.0,1.5,2.0]` | Append, sort the whole prefix after every arrival | An order-statistic tree also works but is not in the Kotlin standard library; two heaps are direct | Invariant: all `lower≤upper`, sizes differ by at most 1; after 1,2: `lower=[1]`, `upper=[2]`; after 3 rebalance to `lower=[2,1]`, `upper=[3]` |
| 5 | `n=4` → `5` ways | Enumerate every sequence of 1/2 steps | Memoisation, tabulation, or two rolling variables share `O(n)` time; matrix exponentiation matters only for huge `n` | Every route to `i` ends with 1 from `i-1` or 2 from `i-2`; states `1,2,3,5` for steps `1..4` |
| 6 | `numCourses=4`, prerequisites `[[1,0],[2,0],[3,1],[3,2]]` → `[0,1,2,3]` or `[0,2,1,3]` | Try every course permutation and validate prerequisites | Kahn's BFS exposes indegrees; DFS postorder is compact but needs 3-colour cycle detection | Only indegree-0 courses are legal next; queue starts `[0]`, removing 0 unlocks 1 and 2, and removing both unlocks 3 |
| 7 | `"eceba"`, `k=2` → `3` (`"ece"`) | Enumerate all substrings and count distinct characters | Last-seen maps can optimise related no-repeat windows; ordinary DP is unnecessary | Counts track exactly the current window; after adding `b`, distinct becomes 3, so remove left chars until valid; best remains length 3 |
| 8 | `["Ana","a@x","b@x"]` and `["Ana","b@x","c@x"]` → `["Ana","a@x","b@x","c@x"]` | Compare every pair of accounts, then repeatedly merge overlaps | DFS over an email graph is ideal if groups must be traversed; DSU is lean for repeated unions | Shared email defines an equivalence relation; union first account's email with each sibling, then group by root |
| 9 | `[73,74,75,71,69,72,76,73]` → `[1,1,4,2,1,1,0,0]` | Scan right from every day | Reverse scan with a jump table is possible; monotonic stack is the canonical amortised `O(n)` method | Stack stores unresolved indices in decreasing temperatures: push 73; reading 74 pops 73 and writes distance 1 |
| 10 | `[1,3,4,2,2]` → duplicate `2` | Compare all pairs; a hash set gives `O(n)` space | Sorting/modification and index marking violate the contract; binary search on value counts is `O(n log n)` and `O(1)` space | Array indices form a functional graph; slow/fast meet inside the cycle, then resetting one pointer makes their next meeting the entrance value 2 |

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
