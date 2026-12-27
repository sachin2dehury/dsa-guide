# 27 · Cheatsheet

> Tables and short lists to look things up, and a ten-minute review for the morning of an interview.
> Nothing is taught here; every row links to the chapter that does.

**How to use it.** While you study: when you forget whether a heap insert is O(1) or O(log n), or how large `n`
may be for O(n²). On the last evening: read section 9, the common mistakes, and mark the three that are yours.
In the morning: only the [ten-minute review](#10-ten-minute-pre-interview-review). If a row means nothing to you, that is
useful to know weeks before an interview and useless one day before; then leave it.

**In this chapter:**
[Question decoder](#question-decoding-card) ·
[Abbreviations](#abbreviations-used-on-this-page) ·
[Rapid decode → choice](#rapid-decode-to-choice) ·
[Traceable example](#traceable-example-shortest-qualifying-window) ·
[Data-structure complexity](#1-data-structure-complexity) ·
[Algorithm complexity](#2-algorithm-complexity) ·
[Constraints → complexity](#3-constraints-to-complexity) ·
[What each cost feels like](#4-what-each-complexity-costs) ·
[Growth-rate ordering](#5-growth-rate-ordering) ·
[Math identities](#6-math-identities) ·
[Problem → pattern](#7-problem-to-pattern) ·
[Every pattern in one line](#8-every-pattern-in-one-line) ·
[The 20 most common bugs](#9-the-20-most-common-bugs) ·
[10-minute review](#10-ten-minute-pre-interview-review) ·
[Problem index](#-problem-index)

## Abbreviations used on this page

This page is deliberately terse, so it leans on shorthand. Every term is spelled out
here once; the linked chapter teaches it properly.

| Short | Stands for | Taught in |
|---|---|---|
| **MST** | minimum spanning tree — cheapest edge set connecting every vertex | [14](14-graphs-advanced.md#mst--the-cut-and-cycle-properties) |
| **SCC** | strongly connected component — every vertex reachable from every other | [14](14-graphs-advanced.md#strongly-connected-components) |
| **LCS** | longest common subsequence | [17](17-dynamic-programming.md#family-4--two-sequence--string-dp) |
| **LIS** | longest increasing subsequence | [17](17-dynamic-programming.md#family-1--linear--1-d-dp) |
| **KMP** | Knuth–Morris–Pratt substring search | [20](20-advanced-data-structures.md) |
| **LRU** | least recently used (cache eviction policy) | [20](20-advanced-data-structures.md) |
| **TLE** | time limit exceeded — the judge killed your submission | [03](03-complexity-analysis.md) |
| **α(n)** | inverse Ackermann — grows so slowly it is ≤ 4 for any real input | [20](20-advanced-data-structures.md) |

## Question-decoding card

Write seven short lines before naming an algorithm:

| Field | Fast question | Record |
|---|---|---|
| **Given** | What data and structure do I receive? | Types, dimensions, ordering, mutability, graph weights/direction. |
| **Asked** | What exactly must be found or built? | Value, index, count, path, ordering, or in-place change. |
| **Constraints / guarantees** | What is promised and how large can it get? | `n`, ranges, duplicates, signs, sortedness, acyclicity. |
| **Expected output shape** | What must be returned for success and failure? | Scalar/pair/list/path; tie rule; empty/impossible sentinel. |
| **Algorithm clue** | Which phrase constrains the shape? | Contiguous, monotone, shortest, top-k, dependencies, repeated state. |
| **Target complexity** | What can the largest input afford? | Time plus auxiliary space. |
| **Verification** | What would disprove my choice? | Normal, boundary, absent/impossible, overflow, and invariant trace. |

## Rapid decode-to-choice

```mermaid
flowchart LR
    A["Decode given + asked"] --> B["Fix output shape"]
    B --> C["Use constraints to set budget"]
    C --> D["Extract structural clues"]
    D --> E["Shortlist 1-2 patterns"]
    E --> F["State invariant / precondition"]
    F --> G["Trace one tiny case"]
    G --> H["Code, verify, state cost"]
```

**Operational pattern card — trigger → first move → proof obligation:**

| Trigger | Choice and first move | Invariant / reject condition | Learn |
|---|---|---|---|
| Need counts, membership, complements | Hash map/set; define the key and stored value | Every processed item has the exact summary future items need. | [05](05-hashing.md) |
| Sorted pair/triple relation | Two pointers; sort if index identity is not required | Moving one pointer permanently rejects dominated pairs. | [06](06-two-pointers-and-sliding-window.md) |
| Contiguous range, condition changes monotonically | Sliding window; expand right, shrink left | Current window is valid after shrinking. Reject for arbitrary negative-sum behaviour. | [06](06-two-pointers-and-sliding-window.md) |
| First/last position in sorted data | Lower/upper bound on `[low, high)` | Answer remains inside the interval. | [07](07-binary-search.md) |
| Minimum feasible / maximum valid numeric answer | Binary search on a monotone predicate | Feasibility changes once; prove endpoint feasibility. | [07](07-binary-search.md) |
| Next greater/smaller or window extreme | Monotonic stack/deque; store indices | Removed candidates can never become answers later. | [09](09-stacks-and-queues.md) |
| Fewest unweighted steps | BFS; mark when enqueued | First discovery is minimum edge count. | [13](13-graphs-fundamentals.md) |
| Non-negative weighted shortest path | Dijkstra; relax from a min-heap | A finalised minimum distance cannot improve. Reject negative edges. | [14](14-graphs-advanced.md) |
| Dependencies / prerequisite order | Topological sort; compute indegrees | Queue contains exactly currently unblocked nodes. | [13](13-graphs-fundamentals.md) |
| Enumerate valid configurations | Backtracking; choose–recurse–undo | State equals the current prefix; undo restores it exactly. | [15](15-recursion-and-backtracking.md) |
| Optimise/count with repeated subproblems | DP; define state before recurrence | State contains all information needed by future decisions. | [17](17-dynamic-programming.md) |
| Repeated min/max or best `k` | Heap; decide what root represents | Heap retains the best candidates seen so far. | [12](12-heaps-and-priority-queues.md) |
| Dynamic connectivity | Union-Find; map items to components | Roots identify components; union changes the count only on a merge. | [20](20-advanced-data-structures.md) |
| Range aggregates | Prefix/Fenwick/segment tree based on update needs | Query algebra and update model match the chosen structure. | [04](04-arrays-and-strings.md) · [20](20-advanced-data-structures.md) |

### Traceable example: shortest qualifying window

**Paraphrased prompt.** Given a non-empty array of **positive** integers and a positive
threshold, return the minimum length of a contiguous range whose sum reaches the threshold;
return `0` if no range qualifies.

**Sample I/O:** `nums = [2, 3, 1, 2, 4, 3]`, `threshold = 7` → `2` (the final `[4, 3]`).

**Decode:** given = positive array; asked/output = minimum length scalar; guarantee =
positivity; clue = contiguous range; target = O(n) for large `n`; verification = no answer,
one-element answer, whole-array answer, and overflow-safe sum.

**Alternatives:** enumerate all ranges in O(n²); prefix sums plus binary search in
O(n log n); positivity makes a variable window monotone, so O(n) is available. See
[06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) for the full
why, template, examples, and failure cases.

| `right` / value | Sum after add | Shrinks performed | Best length |
|---|---:|---|---:|
| `0 / 2` | 2 | none | — |
| `1 / 3` | 5 | none | — |
| `2 / 1` | 6 | none | — |
| `3 / 2` | 8 | remove `2` → 6 | 4 |
| `4 / 4` | 10 | remove `3` → 7; remove `1` → 6 | 3 |
| `5 / 3` | 9 | remove `2` → 7; remove `4` → 3 | **2** |

The invariant after shrinking is `sum < threshold`; every qualifying window ending at
`right` was measured before its left edge was discarded. Each index enters and leaves once,
so time is O(n), auxiliary space O(1). If values could be negative, this invariant would
fail and the same template would be invalid.

**Pre-interview structure choice:**

```mermaid
flowchart TD
    A["What does the operation need?"] --> B{"Index access?"}
    B -->|Fixed size| C["Array / IntArray"]
    B -->|Growable| D["ArrayList"]
    A --> E{"Lookup by key?"}
    E -->|"Unordered, O(1)"| F["HashMap / HashSet"]
    E -->|Ordered + floor/ceil| G["TreeMap / TreeSet"]
    A --> H{"Repeated min / max?"}
    H -->|Yes| I["Binary heap"]
    A --> J{"Range query with updates?"}
    J -->|Sums, point update| K["Fenwick"]
    J -->|Any op, range update| L["Segment tree"]
    A --> M{"Connectivity of sets?"}
    M -->|Yes| N["Union-Find"]
```

---

## 1. Data-structure complexity

> 📖 Foundations in [03 · Complexity Analysis](03-complexity-analysis.md); structures in
> [20 · Advanced Data Structures](20-advanced-data-structures.md). Cells read **average /
> worst** where they differ; a single value means average and worst match.

**Canonical routes:** arrays → [04](04-arrays-and-strings.md) · hashing →
[05](05-hashing.md) · linked lists → [10](10-linked-lists.md) · heaps →
[12](12-heaps-and-priority-queues.md) · tries, union-find, Fenwick/segment/sparse tables →
[20](20-advanced-data-structures.md). Use [25](25-kotlin-toolkit.md) for Kotlin APIs.

**Core containers** — access, search, insert, delete, space:

| Structure | Access | Search | Insert | Delete | Space | Use when |
|---|---|---|---|---|---|---|
| **Array** (fixed) | O(1) | O(n) | O(n) | O(n) | O(n) | size known, pure index access |
| **Dynamic array** (`ArrayList`) | O(1) | O(n) | O(1)* / O(n) | O(1) end · O(n) middle | O(n) | growable, index access, cache-friendly |
| **Singly linked list** | O(n) | O(n) | O(1) at head/known node | O(1) at head | O(n) | O(1) splice, no random access |
| **Doubly linked list** | O(n) | O(n) | O(1) at known node | O(1) at known node | O(n) | LRU, deque-like splicing |
| **Hash map / set** | — | O(1) / O(n) | O(1) / O(n) | O(1) / O(n) | O(n) | membership, counting, dedup by key |
| **TreeMap / TreeSet** (balanced BST) | — | O(log n) | O(log n) | O(log n) | O(n) | sorted keys, floor/ceil/range |
| **Binary heap** | O(1) peek | O(n) | O(log n) | O(log n) pop | O(n) | repeated min/max, top-k, scheduling |

\* Amortised — a single push can trigger an O(n) resize, but the average over many pushes is O(1).

**Specialised structures** — shown with their natural operations (they don't map onto
access/search/insert/delete cleanly):

| Structure | Build | Query | Update | Space | Use when |
|---|---|---|---|---|---|
| **Trie** | O(total chars) | O(L) | O(L) insert/delete | O(Σ·N) | prefix search, autocomplete, XOR |
| **Union-Find** | O(n) | O(α(n)) amortised find | O(α(n)) amortised union | O(n) | dynamic connectivity, MST, grouping |
| **Segment tree** | O(n) | O(log n) | O(log n) point/range | O(n) | range aggregate + updates |
| **Fenwick (BIT)** | O(n) | O(log n) prefix | O(log n) point | O(n) | prefix sums, tiny constant |
| **Sparse table** | O(n log n) | O(1) | immutable | O(n log n) | static range min/max/gcd |

Legend: **n** = element count · **L** = key length · **Σ** = alphabet size · **N** = total
characters stored · **α** = inverse Ackermann (≤ 4 for any realistic n).

> 💡 Worst-case hashing is O(n) only under adversarial collisions (on Java 8+, `HashMap`
> treeifies long buckets to O(log n) when keys implement `Comparable`); with a decent hash
> and load factor it behaves as O(1). A balanced BST (`TreeMap`) guarantees O(log n) *worst*
> case unconditionally — reach for it when you also need order, not just presence.

## 2. Algorithm complexity

> 📖 Each algorithm is taught in its chapter; this is the recall table. **V** = vertices,
> **E** = edges, **W** = capacity/weight budget, **k** = a small parameter (colours, digits,
> rounds).

### Sorting

> Full choice rules, steps, examples, stability, and pitfalls:
> [08 · Sorting & Intervals](08-sorting-and-intervals.md).

| Algorithm | Best | Average | Worst | Space | Notes |
|---|---|---|---|---|---|
| Insertion sort | O(n) | O(n²) | O(n²) | O(1) | fast on nearly-sorted / tiny n |
| Selection sort | O(n²) | O(n²) | O(n²) | O(1) | always n² comparisons, only O(n) swaps |
| Merge sort | O(n log n) | O(n log n) | O(n log n) | O(n) | stable, predictable |
| Quicksort | O(n log n) | O(n log n) | O(n²) | O(log n) | in-place, great constant |
| Heapsort | O(n log n) | O(n log n) | O(n log n) | O(1) | no recursion, not stable |
| Counting sort | O(n + k) | O(n + k) | O(n + k) | O(n + k) | small integer range k |
| Radix sort | O(d(n + b)) | O(d(n + b)) | O(d(n + b)) | O(n + b) | d digits, base b |
| `IntArray.sort()` (JVM) | O(n) on a large array already in order | O(n log n) | O(n log n) on current OpenJDK† | O(log n) typical, O(n) when it merges sorted runs | delegates to the JDK primitive-array sort |
| `List.sorted()` | O(n) | O(n log n) | O(n log n) | O(n) | TimSort, stable |

† Kotlin/JVM delegates primitive sorting to `java.util.Arrays.sort`. Since JDK 14, OpenJDK
switches to heap sort when the recursion of its quicksort gets too deep; older versions could be driven to O(n²). Other
JVM/JDK implementations may differ, so verify the target runtime when a formal guarantee
matters. Object sorting uses stable TimSort with O(n log n) worst-case time.

### Searching & selection

> Binary/ternary search and answer search: [07 · Binary Search](07-binary-search.md).
> Quickselect and partitioning: [08 · Sorting & Intervals](08-sorting-and-intervals.md).

| Algorithm | Best | Average | Worst | Space | Notes |
|---|---|---|---|---|---|
| Linear scan | O(1) | O(n) | O(n) | O(1) | unsorted data |
| Binary search | O(1) | O(log n) | O(log n) | O(1) | **sorted** input |
| Binary search on answer | — | O(n log R) | O(n log R) | O(1) | R = value range, monotone predicate |
| Ternary search | — | O(log n) | O(log n) | O(1) | unimodal function |
| Quickselect | O(n) | O(n) | O(n²) | O(1) | k-th element, no full sort |

### Graph

> Traversal, topological order, bipartite checks: [13 · Graphs Fundamentals](13-graphs-fundamentals.md).
> Weighted paths, SCC, and MST: [14 · Graphs Advanced](14-graphs-advanced.md).
> Union-Find details: [20 · Advanced Data Structures](20-advanced-data-structures.md).

| Algorithm | Time | Space | Notes |
|---|---|---|---|
| BFS / DFS | O(V + E) | O(V) | traversal, shortest path in **unweighted** graph |
| Topological sort (Kahn / DFS) | O(V + E) | O(V) | DAG ordering, cycle detection |
| Union-Find (per op) | O(α(V)) amortised | O(V) | connectivity, cycle in undirected |
| Dijkstra (lazy binary heap) | O((V + E) log V) | O(V + E) | non-negative weights; stale heap entries may remain |
| 0-1 BFS (deque) | O(V + E) | O(V + E) | weights ∈ {0, 1}; outdated entries may remain in the deque |
| Bellman–Ford | O(V·E) | O(V) | negative edges, detects negative cycles |
| Floyd–Warshall | O(V³) | O(V²) | all-pairs shortest paths |
| Kruskal | O(E log E) | O(V), plus O(E) for sorting objects on the JVM | MST via sorted edges + union-find |
| Prim (heap) | O((V + E) log V) | O(V + E) | adjacency-list MST; good for sparse graphs |
| SCC (Tarjan / Kosaraju) | O(V + E) | O(V + E) | strongly connected components; Kosaraju stores the reversed graph |
| Bipartite check | O(V + E) | O(V) | 2-colouring by BFS/DFS |

### Dynamic programming

> State design, recurrences, fill order, reconstruction, examples, and pitfalls:
> [17 · Dynamic Programming](17-dynamic-programming.md).

| Problem | Time | Space | Notes |
|---|---|---|---|
| 0/1 knapsack | O(n·W) | O(W) | capacity iterated downward |
| Unbounded knapsack | O(n·W) | O(W) | capacity iterated upward |
| [Coin change](https://leetcode.com/problems/coin-change/) | O(amount·coins) | O(amount) | fewest / count ways |
| LCS · edit distance | O(n·m) | O(min(n, m)) | rolling row saves space |
| LIS | O(n log n) | O(n) | patience sorting |
| Interval DP (matrix chain) | O(n³) | O(n²) | split point k |
| Bitmask DP (TSP) | O(2ⁿ·n²) | O(2ⁿ·n) | n ≤ ~20 |
| Digit DP | O(digits·states·10) | O(digits·states) | counting by digit constraints |

### String

> Palindrome algorithms: [04 · Arrays & Strings](04-arrays-and-strings.md).
> String matching (KMP, Z, Rabin–Karp) and tries: [20 · Advanced Data Structures](20-advanced-data-structures.md) (plus rolling hash in [05 · Hashing](05-hashing.md)).

| Algorithm | Time | Space | Notes |
|---|---|---|---|
| Naive match | O(n·m) | O(1) | fine when m tiny |
| KMP | O(n + m) | O(m) | prefix function |
| Rabin–Karp | O(n + m) avg · O(n·m) worst | O(1) | rolling hash, verify hits |
| Z-algorithm | O(n + m) | O(n + m) | pattern occurrences, borders |
| Manacher | O(n) | O(n) | longest palindromic substring |
| Trie build | O(total chars) | O(Σ·N) | prefix queries |

### Math & number theory

> Preconditions, derivations, overflow/modulo rules, and examples:
> [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md).

| Algorithm | Time | Space | Notes |
|---|---|---|---|
| Euclid GCD | O(log min(a, b)) | O(1) | `tailrec` |
| Fast exponentiation | O(log exp) | O(1) | modular powers |
| Sieve of Eratosthenes | O(n log log n) | O(n) | primes ≤ n |
| Modular inverse (Fermat) | O(log p) | O(1) | prime modulus |
| nCr mod p (precompute) | O(n) build · O(1) query | O(n) | factorials + inverse factorials |
| Matrix exponentiation | O(k³ log n) | O(k²) | linear recurrences |

## 3. Constraints to complexity

> 📖 The single most useful interview heuristic — see
> [02 · The Problem-Solving Framework](02-problem-solving-framework.md). Read `n` off the
> constraints, then read the intended complexity off this table **before** you start coding.

| Input size `n` | Budget you can afford | Intended complexity | Typical technique |
|---|---|---|---|
| ≤ 10–12 | O(n!) | factorial | brute-force permutations |
| ≤ 20 | O(2ⁿ) · O(2ⁿ·n) | exponential | bitmask DP, subset search |
| ≤ 40 | O(2^(n/2)) | meet in the middle | split-and-combine |
| ≤ 500 | O(n³) | cubic | interval DP, Floyd–Warshall |
| ≤ 5·10³ | O(n²) | quadratic | pairwise DP, nested loops |
| ≤ 10⁵ | O(n log n) | linearithmic | sort, heap, binary search |
| ≤ 10⁶–10⁷ | O(n); O(n log n) up to about 10⁶ | linear | two pointers, sliding window, sieve |
| ≥ 10⁸ | O(log n) · O(1) | sublinear | closed form, precomputation |

**The ~10⁸-operations-per-second rule (hedged):** a common contest guess is that a modern
machine does on the order of **10⁸ simple operations per second** inside a ~1 s limit. Treat
it as a *class selector, not a stopwatch*:

- Primitive-array arithmetic runs closer to 10⁸–10⁹/s; **boxed** collection overhead costs
  several times more memory and cache misses, and hashing or `%` adds further per-step cost.
- On the JVM, add JIT warm-up and GC jitter — early iterations are slower.
- Use it to decide *O(n²) vs O(n log n)*, never to justify shipping something borderline.

---

## 4. What each complexity costs

> 📖 The point of [03 · Complexity Analysis](03-complexity-analysis.md) made concrete. Same
> `n`, wildly different reality.

**Operation counts for n = 10⁶:**

| Complexity | Operations at n = 10⁶ | Rough wall-clock feel |
|---|---|---|
| O(1) | 1 | instant |
| O(log n) | ~20 | instant |
| O(√n) | ~1 000 | instant |
| O(n) | 10⁶ | ~10 ms |
| O(n log n) | ~2·10⁷ | ~0.2 s |
| O(n²) | 10¹² | ~3 hours → **TLE** |
| O(2ⁿ) | > 10³⁰⁰⁰⁰⁰ | heat death of the universe |

**Where the cliff sits for smaller `n`** (illustrative only: ✕ = too slow, ⚠️ =
borderline/runtime-dependent, ✅ = usually comfortable):

| n | O(n) | O(n log n) | O(n²) | O(n³) |
|---|---|---|---|---|
| 10³ | ✅ | ✅ | ✅ (10⁶) | ⚠️ (~10⁹; usually too slow) |
| 10⁴ | ✅ | ✅ | ⚠️ (10⁸) | ✕ (10¹²) |
| 10⁵ | ✅ | ✅ (~1.7·10⁶) | ✕ (10¹⁰) | ✕ |
| 10⁶ | ✅ | ✅ (~2·10⁷) | ✕ (10¹²) | ✕ |

> 💡 The jump from O(n²) to O(n log n) is what separates an accepted solution from a
> time-limit-exceeded one at n = 10⁵. When you see n ≈ 10⁵ and your idea is O(n²), that is
> the signal to find a sort, a heap, a hash map, or a monotonic structure.

---

## 5. Growth-rate ordering

> 📖 [03 · Complexity Analysis](03-complexity-analysis.md). Memorise the order; you will use
> it to sanity-check every design.

```mermaid
flowchart LR
    A["O(1)"] --> B["O(log n)"] --> C["O(√n)"] --> D["O(n)"] --> E["O(n log n)"] --> F["O(n²)"] --> G["O(n³)"] --> H["O(2ⁿ)"] --> I["O(n!)"]
```

| Class | Name | A problem that hits it | Verdict |
|---|---|---|---|
| O(1) | constant | hash lookup, array index | ideal |
| O(log n) | logarithmic | binary search, heap push | excellent |
| O(√n) | root | trial division, sqrt decomposition | great |
| O(n) | linear | single scan, two pointers | great |
| O(n log n) | linearithmic | sorting, divide & conquer | the usual target |
| O(n²) | quadratic | all pairs, naive DP | ok only to n ≈ few·10³ |
| O(n³) | cubic | Floyd–Warshall, matrix chain | ok only to n ≈ 500 |
| O(2ⁿ) | exponential | subset enumeration | ok only to n ≈ 20 |
| O(n!) | factorial | permutation search | ok only to n ≈ 11 |

## 6. Math identities

> 📖 Derivations in [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md).
> These turn an O(n) loop into an O(1) formula and explain where complexities come from.

**Sums & series:**

| Identity | Closed form |
|---|---|
| 1 + 2 + … + n | n(n + 1) / 2 |
| 1² + 2² + … + n² | n(n + 1)(2n + 1) / 6 |
| 1³ + 2³ + … + n³ | (n(n + 1) / 2)² |
| 1 + r + r² + … + rⁿ⁻¹, for r ≠ 1 | (rⁿ − 1) / (r − 1) |
| Infinite geometric (abs(r) < 1) | 1 / (1 − r) |
| 2⁰ + 2¹ + … + 2ⁿ⁻¹ | 2ⁿ − 1 |
| Harmonic Hₙ = 1 + ½ + … + 1/n | ≈ ln n + 0.577 |

**Logs & powers:**

| Identity | Value |
|---|---|
| log(ab) | log a + log b |
| log(a / b) | log a − log b |
| log(aᵇ) | b · log a |
| change of base | logₐ n = ln n / ln a |
| 2¹⁰ | 1024 ≈ 10³ |
| 2²⁰ | ≈ 10⁶ |
| 2³⁰ | ≈ 10⁹ |
| log₂(10⁶) · log₂(10⁹) | ≈ 20 · ≈ 30 |

**Combinatorics:**

| Identity | Value / meaning |
|---|---|
| n choose k | n! / (k!(n − k)!) |
| symmetry | C(n, k) = C(n, n − k) |
| Pascal's rule | C(n, k) = C(n−1, k−1) + C(n−1, k) |
| sum of a row | Σₖ C(n, k) = 2ⁿ |
| Catalan Cₙ | C(2n, n) / (n + 1) → 1, 1, 2, 5, 14, 42, … |

Catalan Cₙ counts balanced-parenthesis strings, distinct BST shapes on n keys, and polygon
triangulations.

**Counting the parts of a length-n string / set:**

| Object | Count |
|---|---|
| Subsets of an n-element set | 2ⁿ |
| Permutations of n distinct items | n! |
| Subsequences (incl. empty) | 2ⁿ |
| Contiguous substrings (non-empty) | n(n + 1) / 2 |
| Prefixes · suffixes | n each |
| Edges in a complete graph Kₙ | n(n − 1) / 2 |
| Nodes in a perfect binary tree of height h | 2^(h+1) − 1 (leaves 2ʰ) |

> 💡 The three that silently cause overflow: **n!**, **2ⁿ**, and **C(2n, n)** blow past
> `Int` around n = 13, n = 31, and n = 17 respectively — reach for `Long` or a modulus.
> See [18 · Bit Manipulation](18-bit-manipulation.md) and the toolkit's overflow notes.

## 7. Problem to pattern

> 📖 The full treatment is [21 · Pattern Recognition](21-pattern-recognition.md). This is the
> compressed lookup: match the **signal** in the prompt to the **tool**.

```mermaid
flowchart TD
    S["Read the problem"] --> A{"Sorted or sortable?"}
    A -->|Yes| B["Binary search / two pointers"]
    A -->|No| C{"Contiguous window?"}
    C -->|Yes| D["Sliding window"]
    C -->|No| E{"Graph, grid or dependencies?"}
    E -->|Yes| F["BFS / DFS / topo / Dijkstra"]
    E -->|No| G{"Optimal + overlapping subproblems?"}
    G -->|Yes| H["Dynamic programming"]
    G -->|No| I{"Enumerate all configurations?"}
    I -->|Yes| J["Backtracking"]
    I -->|No| K["Greedy / math / design structure"]
```

| When you see / need… | Reach for | Chapter |
|---|---|---|
| Sorted array, find pair or target | two pointers · binary search | [06](06-two-pointers-and-sliding-window.md) · [07](07-binary-search.md) |
| Longest/shortest contiguous subarray with a condition | sliding window | [06](06-two-pointers-and-sliding-window.md) |
| "Minimise the maximum" / "largest value that works" | binary search on the answer | [07](07-binary-search.md) |
| K-th largest, top-k, or a running median | heap (one or two) | [12](12-heaps-and-priority-queues.md) |
| Next greater/smaller element, stock spans | monotonic stack | [09](09-stacks-and-queues.md) |
| Maximum/minimum of every window | monotonic deque | [09](09-stacks-and-queues.md) |
| Many range-sum queries, no updates | prefix sum (1-D/2-D) | [04](04-arrays-and-strings.md) |
| Range queries **with** updates | Fenwick · segment tree | [20](20-advanced-data-structures.md) |
| Count, dedup, group, or "seen before?" | hash map / set | [05](05-hashing.md) |
| Shortest path, unweighted | BFS | [13](13-graphs-fundamentals.md) |
| Shortest path, non-negative weights | Dijkstra | [14](14-graphs-advanced.md) |
| Shortest path, weights 0/1 | 0-1 BFS | [14](14-graphs-advanced.md) |
| Shortest path, negative edges | Bellman–Ford | [14](14-graphs-advanced.md) |
| Connectivity, components, or MST | union-find · Kruskal/Prim | [20](20-advanced-data-structures.md) · [14](14-graphs-advanced.md) |
| Ordering under dependencies, cycle in a directed graph | topological sort | [13](13-graphs-fundamentals.md) |
| Enumerate subsets/permutations/combinations | backtracking | [15](15-recursion-and-backtracking.md) |
| Optimal value with overlapping subproblems | dynamic programming | [17](17-dynamic-programming.md) |
| n ≤ 20 and "choose a subset optimally" | bitmask DP | [17](17-dynamic-programming.md) |
| Intervals: merge, schedule, or cover | sort + greedy | [08](08-sorting-and-intervals.md) · [16](16-greedy.md) |
| Prefix / autocomplete / word dictionary | trie | [20](20-advanced-data-structures.md) |
| Palindrome (longest / count) | expand around centre · Manacher | [04](04-arrays-and-strings.md) |
| Substring search in text | KMP · Rabin–Karp | [20](20-advanced-data-structures.md) · [05](05-hashing.md) |
| Cycle in / middle of a linked list | fast & slow pointers | [10](10-linked-lists.md) |
| "Single number", subset via mask, parity | bit manipulation | [18](18-bit-manipulation.md) |
| GCD, primes, modular arithmetic | number theory | [19](19-math-and-number-theory.md) |
| Design LRU / insert-delete-random O(1) | hash map + linked list / array | [05](05-hashing.md) · [10](10-linked-lists.md) · [20](20-advanced-data-structures.md) |

---

## 8. Every pattern in one line

> 📖 The whole guide, one sentence per chapter. Follow a link when a sentence is the one you
> needed.

| Pattern | Essence | Chapter |
|---|---|---|
| Arrays & strings | Index math, prefix sums, and careful bounds on contiguous data. | [04 · Arrays & Strings](04-arrays-and-strings.md) |
| Hashing | Trade space for O(1) lookup — count, dedup, group, detect seen-before. | [05 · Hashing](05-hashing.md) |
| Two pointers & sliding window | Two indices sweep a sorted array or a window to drop a factor of n. | [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) |
| Binary search | Halve a sorted range, or search the answer under a monotone predicate. | [07 · Binary Search](07-binary-search.md) |
| Sorting & intervals | Sort first, then merge, schedule, or exploit the order. | [08 · Sorting & Intervals](08-sorting-and-intervals.md) |
| Stacks, queues & monotonic | LIFO/FIFO discipline; monotonic stack/deque for extremes and next-greater. | [09 · Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md) |
| Linked lists | Dummy heads and fast/slow pointers make pointer surgery safe. | [10 · Linked Lists](10-linked-lists.md) |
| Trees & BST | Recurse structurally; BST search is O(h): O(log n) balanced, O(n) worst. | [11 · Trees & Binary Search Trees](11-trees-and-bst.md) |
| Heaps & priority queues | Keep the best k or the running min/max with a partial order. | [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) |
| Graphs — fundamentals | Model as nodes + edges; BFS/DFS/topo cover traversal and ordering. | [13 · Graphs — Fundamentals](13-graphs-fundamentals.md) |
| Graphs — advanced | Weighted shortest paths and MST: Dijkstra, Bellman–Ford, Floyd, Kruskal, Prim. | [14 · Graphs — Shortest Paths, MST & Beyond](14-graphs-advanced.md) |
| Recursion & backtracking | Choose–recurse–undo to enumerate configurations with pruning. | [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) |
| Greedy | Take the locally best choice when an exchange argument proves it optimal. | [16 · Greedy Algorithms](16-greedy.md) |
| Dynamic programming | Define a state, write the recurrence, cache overlapping subproblems. | [17 · Dynamic Programming](17-dynamic-programming.md) |
| Bit manipulation | Sets as integers; XOR/AND/shift tricks and bitmask states. | [18 · Bit Manipulation](18-bit-manipulation.md) |
| Math & number theory | GCD, primes, modular arithmetic, combinatorics, geometry. | [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md) |
| Advanced data structures | Trie, union-find, segment/Fenwick trees for prefix and range power. | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| Pattern recognition | Map problem signals to the tool that solves them. | [21 · Pattern Recognition](21-pattern-recognition.md) |
| Competitive programming | Triage the problems, read and write fast, and test against a slow version, under a clock. | [24 · Competitive Programming](24-competitive-programming.md) |

## 9. The 20 most common bugs

> 📖 Debugging discipline lives in [23 · The Interview Playbook](23-mock-interview-playbook.md).
> Go through the list before you say "done". When the idea is right and the answer is wrong, the
> reason is usually here.

- [ ] **1. Off-by-one.** `<` vs `<=`, `n` vs `n - 1`, inclusive vs exclusive ends. State which convention you're using and stick to it.
- [ ] **2. Binary-search mid & bounds.** Use `low + ((high.toLong() - low) / 2).toInt()` for wide signed bounds; keep `[low, high]` vs `[low, high)` consistent.
- [ ] **3. Integer overflow.** `Int` sums/products wrap **silently**. Widen operands to `Long` *before* adding, subtracting, or multiplying.
- [ ] **4. Integer division truncates toward zero.** `5 / 2 == 2`, `-5 / 2 == -2`. Round explicitly when you need a ceiling.
- [ ] **5. Negative modulo.** For positive `modulus`, use `Math.floorMod(value, modulus)`, or `val remainder = value % modulus; if (remainder < 0) remainder + modulus else remainder`. Avoid adding `modulus` unconditionally because that addition can overflow.
- [ ] **6. Mutating while iterating.** Modifying a collection inside its own `for` loop skips elements or throws. Iterate a copy, or collect changes and apply after.
- [ ] **7. Forgetting to mark visited.** Mark a BFS node **when you enqueue it**, not when you dequeue it, or it enters the queue many times.
- [ ] **8. Backtracking aliasing.** `results.add(path)` stores the live list — every result ends up empty/identical. Snapshot with `ArrayList(path)`.
- [ ] **9. Wrong or missing base case.** Recursion without a correct stopping condition overflows the stack or returns nonsense.
- [ ] **10. Colliding memo sentinel.** If `-1` or `0` is a valid answer, don't also use it for "uncomputed" — pick a value the answer can never take.
- [ ] **11. Shallow copy of nested structures.** `list.toList()` / `array.copyOf()` copy the outer level only; inner lists/rows are still shared.
- [ ] **12. Shared inner rows.** `Array(rowCount) { sharedRow }` makes `rowCount` references to one row. Use `Array(rowCount) { IntArray(colCount) }` so each row is fresh.
- [ ] **13. Invalid comparator.** `first - second` overflows and returns wrong signs; an inconsistent comparator throws or mis-sorts. Prefer `compareBy { … }`.
- [ ] **14. Min-heap by default.** `PriorityQueue` pops the smallest. For a max-heap pass `compareByDescending { it }`.
- [ ] **15. O(n) front removal.** `ArrayList.removeAt(0)` shifts everything. Use `ArrayDeque` for queue/stack behaviour.
- [ ] **16. `java.util.Stack`.** Legacy and synchronised — avoid. Use `ArrayDeque` for both stack and queue.
- [ ] **17. String building in a loop.** `text += piece` is O(n) each time → O(n²). Accumulate in a `StringBuilder`.
- [ ] **18. `substring` in a loop.** Each call is O(length). Index into the original string instead of slicing repeatedly.
- [ ] **19. Floating-point equality.** Do not use `==` on *calculated* `Double`s; compare `abs(first - second) < epsilon`, or stay with integers.
- [ ] **20. Untested edge cases.** Empty input, single element, all-equal, negatives, overflow-sized `n`, and stale state left over between multiple test cases.
- [ ] **And one more: an incomplete state.** In BFS and DP, ask whether two arrivals at the same state could have different futures. If so, something is missing from it ([example](21-pattern-recognition.md#aloud-3-walking-through-a-few-walls)).

### Seven more that only bite in DP

> 📖 Each is derived in [17 · Dynamic Programming](17-dynamic-programming.md).

- [ ] **21. Reading the wrong cell at the end.** A state meaning "ending exactly at `i`" must be aggregated with `max(dp)`; only a "first `i` items" state can be read off as `dp[n]`.
- [ ] **22. A forward capacity loop reusing a 0/1 item.** Iterate capacity **downward** for 0/1 knapsack, **upward** only when items are genuinely unbounded.
- [ ] **23. Obstacle cells left stale in a rolling grid row.** Set a blocked cell to `0` *instead of* adding to it. Skipping it leaves the old value of the row above; setting it to 0 and then adding counts routes through the obstacle.
- [ ] **24. Palindromic substring vs subsequence.** Substring is contiguous and resets on a mismatch; subsequence may skip characters. They are different recurrences.
- [ ] **25. Interval DP filled by raw ascending `i`.** `dp[i][j]` depends on shorter ranges (`i+1..j` and `i..j-1`), so iterate by **increasing range length** (or `i` descending with `j` ascending) — never `i` ascending.
- [ ] **26. Digit DP ignoring leading zeros or the range contract.** Carry a `started` flag, and write down whether the range is `[0, n]` or `[1, n]` next to the base case.
- [ ] **27. A state machine updated in place.** Updating today's states in order makes a later state read today's value as if it were yesterday's. Copy the previous row first. Going through that dimension in descending order is enough only if each state reads nothing but lower-numbered ones.

---

## 10. Ten-minute pre-interview review

> 📖 The absolute minimum to skim on the morning of. Pairs with
> [02 · The Problem-Solving Framework](02-problem-solving-framework.md) and
> [23 · The Interview Playbook](23-mock-interview-playbook.md).

**The process, every time:**

```mermaid
flowchart LR
    A["Clarify + write examples"] --> B["Brute force, state its cost"] --> C["Optimise to the target complexity"] --> D["Code cleanly"] --> E["Test edge cases + say the complexity"]
```

**Read the constraint, pick the class** (full table in [§3](#3-constraints-to-complexity)):

| n | Target |
|---|---|
| ≤ 20 | O(2ⁿ) bitmask / backtracking |
| ≤ 500 | O(n³) |
| ≤ 5·10³ | O(n²) |
| ≤ 10⁵ | O(n log n) |
| ≥ 10⁶ | O(n) or O(log n) |

**Attack your first idea for two minutes before you type:** multiply out the cost with the largest `n`; try it on an input of
three or four elements; say what the known method *assumes* and check that it is given.
([How this looks in practice](21-pattern-recognition.md#how-the-wrong-guesses-were-noticed).)

**The five patterns most likely to show up:**

1. **Hashing** — count / dedup / seen-before in O(1). ([05](05-hashing.md))
2. **Two pointers & sliding window** — contiguous or sorted. ([06](06-two-pointers-and-sliding-window.md))
3. **BFS / DFS** — traversal, shortest unweighted path, components. ([13](13-graphs-fundamentals.md))
4. **Binary search** — on a sorted array *or* on the answer. ([07](07-binary-search.md))
5. **Dynamic programming** — state + recurrence + memo. ([17](17-dynamic-programming.md))

**Kotlin reflexes** (details in [25 · The Kotlin Interview Toolkit](25-kotlin-toolkit.md)):

- `PriorityQueue` is a **min-heap**; max-heap = `compareByDescending { it }`.
- Use `ArrayDeque`, **never** `java.util.Stack`.
- Negative `%` with positive `modulus` → use `Math.floorMod(value, modulus)`.
- Sums overflow `Int` silently → use `Long`.
- Build strings with `StringBuilder`, not `+=`.
- 2-D array: `Array(rowCount) { IntArray(colCount) }` — never share the inner row.

**On the whiteboard / no-autocomplete platforms:** write the smallest correct template you
have memorised from [26 · Copy-Paste Templates](26-templates.md), name your complexity out
loud, and dry-run one small example before you claim it works.

**The rules of the round:** do you know whether an AI assistant, autocompletion or documentation is allowed? If not, make it your first
question ([23](23-mock-interview-playbook.md#may-you-use-an-ai-assistant)).

> 🎯 If you remember nothing else: **clarify, brute-force, state the cost, optimise to the
> class the constraints demand, then code and test.**

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 136 | [Single Number](https://leetcode.com/problems/single-number/) | [AlgoMonster #136](https://algo.monster/liteproblems/136) | Easy | Pattern lookup (§7) — XOR cancellation for single number |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | Abbreviations & pattern lookup (§7) — `HashMap` + doubly linked list LRU cache |
| 209 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | [AlgoMonster #209](https://algo.monster/liteproblems/209) | Medium | Traceable example — shortest qualifying positive-sum window |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | [AlgoMonster #322](https://algo.monster/liteproblems/322) | Medium | DP complexity table (§2) — unbounded knapsack coin change in `O(amount·coins)` |
| 380 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | [AlgoMonster #380](https://algo.monster/liteproblems/380) | Medium | Pattern lookup (§7) — `HashMap` + array swap-remove for `O(1)` insert/delete/random |
| 901 | [Online Stock Span](https://leetcode.com/problems/online-stock-span/) | [AlgoMonster #901](https://algo.monster/liteproblems/901) | Medium | Pattern lookup (§7) — monotonic stack for online stock spans |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [26 · Copy-Paste Templates](26-templates.md) | [README](README.md) | [28 · Resources & Master Problem Index](28-resources-and-links.md) |

