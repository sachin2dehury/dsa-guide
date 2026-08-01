# 27 · Cheatsheet

> The one page to skim on the morning of the interview. Everything here is a **lookup**, not
> a tutorial — each row links back to the chapter that teaches it. If you open only one file
> before you walk in, open this one, then jump to the [10-minute review](#10-ten-minute-pre-interview-review).

**In this chapter:**
[Data-structure complexity](#1-data-structure-complexity) ·
[Algorithm complexity](#2-algorithm-complexity) ·
[Constraints → complexity](#3-constraints-to-complexity) ·
[What each cost feels like](#4-what-each-complexity-costs) ·
[Growth-rate ordering](#5-growth-rate-ordering) ·
[Math identities](#6-math-identities) ·
[Problem → pattern](#7-problem-to-pattern) ·
[Every pattern in one line](#8-every-pattern-in-one-line) ·
[The 20 most common bugs](#9-the-20-most-common-bugs) ·
[10-minute review](#10-ten-minute-pre-interview-review)

```mermaid
flowchart TD
    A["What does the operation need?"] --> B{"Index access?"}
    B -->|Fixed size| C["Array / IntArray"]
    B -->|Growable| D["ArrayList"]
    A --> E{"Lookup by key?"}
    E -->|Unordered, O(1)| F["HashMap / HashSet"]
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
| **Trie** | O(Σ·N) | O(L) | O(L) insert/delete | O(Σ·N) | prefix search, autocomplete, XOR |
| **Union-Find** | O(n) | O(α(n)) find | O(α(n)) union | O(n) | dynamic connectivity, MST, grouping |
| **Segment tree** | O(n) | O(log n) | O(log n) point/range | O(n) | range aggregate + updates |
| **Fenwick (BIT)** | O(n) | O(log n) prefix | O(log n) point | O(n) | prefix sums, tiny constant |
| **Sparse table** | O(n log n) | O(1) | immutable | O(n log n) | static range min/max/gcd |

Legend: **n** = element count · **L** = key length · **Σ** = alphabet size · **N** = total
characters stored · **α** = inverse Ackermann (≤ 4 for any realistic n).

> 💡 Worst-case hashing is O(n) only under adversarial collisions; with a decent hash and
> load factor it behaves as O(1). A balanced BST (`TreeMap`) guarantees O(log n) *worst*
> case — reach for it when you also need order, not just presence.

## 2. Algorithm complexity

> 📖 Each algorithm is taught in its chapter; this is the recall table. **V** = vertices,
> **E** = edges, **W** = capacity/weight budget, **k** = a small parameter (colours, digits,
> rounds).

### Sorting

| Algorithm | Best | Average | Worst | Space | Notes |
|---|---|---|---|---|---|
| Insertion sort | O(n) | O(n²) | O(n²) | O(1) | fast on nearly-sorted / tiny n |
| Selection sort | O(n²) | O(n²) | O(n²) | O(1) | always n² swaps-minimal |
| Merge sort | O(n log n) | O(n log n) | O(n log n) | O(n) | stable, predictable |
| Quicksort | O(n log n) | O(n log n) | O(n²) | O(log n) | in-place, great constant |
| Heapsort | O(n log n) | O(n log n) | O(n log n) | O(1) | no recursion, not stable |
| Counting sort | O(n + k) | O(n + k) | O(n + k) | O(k) | small integer range k |
| Radix sort | O(d(n + b)) | O(d(n + b)) | O(d(n + b)) | O(n + b) | d digits, base b |
| `IntArray.sort()` | O(n log n) | O(n log n) | O(n²)† | O(log n) | dual-pivot quicksort |
| `List.sorted()` | O(n) | O(n log n) | O(n log n) | O(n) | TimSort, stable |

† Extremely rare; adversarial inputs only. For objects, TimSort's O(n log n) worst case holds.

### Searching & selection

| Algorithm | Best | Average | Worst | Space | Notes |
|---|---|---|---|---|---|
| Linear scan | O(1) | O(n) | O(n) | O(1) | unsorted data |
| Binary search | O(1) | O(log n) | O(log n) | O(1) | **sorted** input |
| Binary search on answer | — | O(n log R) | O(n log R) | O(1) | R = value range, monotone predicate |
| Ternary search | — | O(log n) | O(log n) | O(1) | unimodal function |
| Quickselect | O(n) | O(n) | O(n²) | O(1) | k-th element, no full sort |

### Graph

| Algorithm | Time | Space | Notes |
|---|---|---|---|
| BFS / DFS | O(V + E) | O(V) | traversal, shortest path in **unweighted** graph |
| Topological sort (Kahn / DFS) | O(V + E) | O(V) | DAG ordering, cycle detection |
| Union-Find (per op) | O(α(V)) | O(V) | connectivity, cycle in undirected |
| Dijkstra (binary heap) | O((V + E) log V) | O(V) | **non-negative** weights |
| 0-1 BFS (deque) | O(V + E) | O(V) | weights ∈ {0, 1} |
| Bellman–Ford | O(V·E) | O(V) | negative edges, detects negative cycles |
| Floyd–Warshall | O(V³) | O(V²) | all-pairs shortest paths |
| Kruskal | O(E log E) | O(V) | MST via sorted edges + union-find |
| Prim (heap) | O((V + E) log V) | O(V) | MST, dense-graph friendly |
| SCC (Tarjan / Kosaraju) | O(V + E) | O(V) | strongly connected components |
| Bipartite check | O(V + E) | O(V) | 2-colouring by BFS/DFS |

### Dynamic programming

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

| Algorithm | Time | Space | Notes |
|---|---|---|---|
| Naive match | O(n·m) | O(1) | fine when m tiny |
| KMP | O(n + m) | O(m) | prefix function |
| Rabin–Karp | O(n + m) avg · O(n·m) worst | O(1) | rolling hash, verify hits |
| Z-algorithm | O(n + m) | O(n) | pattern occurrences, borders |
| Manacher | O(n) | O(n) | longest palindromic substring |
| Trie build | O(total chars) | O(Σ·N) | prefix queries |

### Math & number theory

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
| ≤ 10⁶–10⁷ | O(n) · O(n log n) | linear | two pointers, sliding window, sieve |
| ≥ 10⁸ | O(log n) · O(1) | sublinear | closed form, precomputation |

**The ~10⁸-operations-per-second rule (hedged):** a common contest guess is that a modern
machine does on the order of **10⁸ simple operations per second** inside a ~1 s limit. Treat
it as a *class selector, not a stopwatch*:

- Primitive-array arithmetic runs closer to 10⁸–10⁹/s; **boxed** collections, hashing, cache
  misses, and `%` can cost 10× more per "operation".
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
| O(n) | 10⁶ | ~1 ms – a few ms |
| O(n log n) | ~2·10⁷ | tens of ms |
| O(n²) | 10¹² | minutes → **TLE** |
| O(2ⁿ) | > 10³⁰⁰⁰⁰⁰ | heat death of the universe |

**Where the cliff sits for smaller `n`** (× = too slow, ✅ = fine within ~1 s):

| n | O(n) | O(n log n) | O(n²) | O(n³) |
|---|---|---|---|---|
| 10³ | ✅ | ✅ | ✅ (10⁶) | ✅ (10⁹, borderline) |
| 10⁴ | ✅ | ✅ | ✅ (10⁸, borderline) | ✕ (10¹²) |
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
| 1 + r + r² + … + rⁿ⁻¹ | (rⁿ − 1) / (r − 1) |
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
| Ordering under dependencies, cycle in a DAG | topological sort | [13](13-graphs-fundamentals.md) |
| Enumerate subsets/permutations/combinations | backtracking | [15](15-recursion-and-backtracking.md) |
| Optimal value with overlapping subproblems | dynamic programming | [17](17-dynamic-programming.md) |
| n ≤ 20 and "choose a subset optimally" | bitmask DP | [17](17-dynamic-programming.md) |
| Intervals: merge, schedule, or cover | sort + greedy | [08](08-sorting-and-intervals.md) · [16](16-greedy.md) |
| Prefix / autocomplete / word dictionary | trie | [20](20-advanced-data-structures.md) |
| Palindrome (longest / count) | expand around centre · Manacher | [04](04-arrays-and-strings.md) |
| Substring search in text | KMP · Rabin–Karp | [04](04-arrays-and-strings.md) |
| Cycle in / middle of a linked list | fast & slow pointers | [10](10-linked-lists.md) |
| "Single number", subset via mask, parity | bit manipulation | [18](18-bit-manipulation.md) |
| GCD, primes, modular arithmetic | number theory | [19](19-math-and-number-theory.md) |
| Design LRU / insert-delete-random O(1) | hash map + linked list / array | [09](09-stacks-and-queues.md) · [20](20-advanced-data-structures.md) |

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
| Trees & BST | Recurse structurally; BST order gives O(log n) search and sorted traversal. | [11 · Trees & Binary Search Trees](11-trees-and-bst.md) |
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
| Competitive programming | Fast IO, meet-in-the-middle, and heavier templates under a clock. | [24 · Competitive Programming](24-competitive-programming.md) |

## 9. The 20 most common bugs

> 📖 Debugging discipline lives in [23 · The Interview Playbook](23-mock-interview-playbook.md).
> Run this checklist mentally before you say "done" — most rejections are one of these, not a
> wrong idea.

- [ ] **1. Off-by-one.** `<` vs `<=`, `n` vs `n - 1`, inclusive vs exclusive ends. State which convention you're using and stick to it.
- [ ] **2. Binary-search mid & bounds.** Use `(lo + hi) ushr 1`; keep `[lo, hi]` vs `[lo, hi)` consistent or you loop forever or skip the answer.
- [ ] **3. Integer overflow.** `Int` sums/products wrap **silently**. Use `Long`, or `lo + (hi - lo) / 2` for a mid that can't overflow.
- [ ] **4. Integer division truncates toward zero.** `5 / 2 == 2`, `-5 / 2 == -2`. Round explicitly when you need a ceiling.
- [ ] **5. Negative modulo.** Kotlin `%` can return a negative result. Use `((a % m) + m) % m` or `Math.floorMod(a, m)` for indices and hashes.
- [ ] **6. Mutating while iterating.** Modifying a collection inside its own `for` loop skips elements or throws. Iterate a copy, or collect changes and apply after.
- [ ] **7. Forgetting to mark visited.** Mark a BFS node **when you enqueue it**, not when you dequeue it, or it enters the queue many times.
- [ ] **8. Backtracking aliasing.** `results.add(path)` stores the live list — every result ends up empty/identical. Snapshot with `ArrayList(path)`.
- [ ] **9. Wrong or missing base case.** Recursion without a correct stopping condition overflows the stack or returns nonsense.
- [ ] **10. Colliding memo sentinel.** If `-1` or `0` is a valid answer, don't also use it for "uncomputed" — pick a value the answer can never take.
- [ ] **11. Shallow copy of nested structures.** `list.toList()` / `array.copyOf()` copy the outer level only; inner lists/rows are still shared.
- [ ] **12. Shared inner rows.** `Array(n) { sharedRow }` makes n references to one row. Use `Array(n) { IntArray(m) }` so each row is fresh.
- [ ] **13. Invalid comparator.** `a - b` overflows and returns wrong signs; an inconsistent comparator throws or mis-sorts. Prefer `compareBy { … }`.
- [ ] **14. Min-heap by default.** `PriorityQueue` pops the smallest. For a max-heap pass `compareByDescending { it }`.
- [ ] **15. O(n) front removal.** `ArrayList.removeAt(0)` shifts everything. Use `ArrayDeque` for queue/stack behaviour.
- [ ] **16. `java.util.Stack`.** Legacy and synchronised — avoid. Use `ArrayDeque` for both stack and queue.
- [ ] **17. String building in a loop.** `s += x` is O(n) each time → O(n²). Accumulate in a `StringBuilder`.
- [ ] **18. `substring` in a loop.** Each call is O(length). Index into the original string instead of slicing repeatedly.
- [ ] **19. Floating-point equality.** Never `==` two `Double`s; compare `abs(a - b) < eps`.
- [ ] **20. Untested edge cases.** Empty input, single element, all-equal, negatives, overflow-sized `n`, and stale state left over between multiple test cases.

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

**The five patterns most likely to show up:**

1. **Hashing** — count / dedup / seen-before in O(1). ([05](05-hashing.md))
2. **Two pointers & sliding window** — contiguous or sorted. ([06](06-two-pointers-and-sliding-window.md))
3. **BFS / DFS** — traversal, shortest unweighted path, components. ([13](13-graphs-fundamentals.md))
4. **Binary search** — on a sorted array *or* on the answer. ([07](07-binary-search.md))
5. **Dynamic programming** — state + recurrence + memo. ([17](17-dynamic-programming.md))

**Kotlin reflexes** (details in [25 · The Kotlin Interview Toolkit](25-kotlin-toolkit.md)):

- `PriorityQueue` is a **min-heap**; max-heap = `compareByDescending { it }`.
- Use `ArrayDeque`, **never** `java.util.Stack`.
- Negative `%` → fix with `((a % m) + m) % m`.
- Sums overflow `Int` silently → use `Long`.
- Build strings with `StringBuilder`, not `+=`.
- 2-D array: `Array(n) { IntArray(m) }` — never share the inner row.

**On the whiteboard / no-autocomplete platforms:** write the smallest correct template you
have memorised from [26 · Copy-Paste Templates](26-templates.md), name your complexity out
loud, and dry-run one small example before you claim it works.

> 🎯 If you remember nothing else: **clarify, brute-force, state the cost, optimise to the
> class the constraints demand, then code and test.** The pattern almost always comes from
> the five above.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [26 · Copy-Paste Templates](26-templates.md) | [README](README.md) | [28 · Resources & Master Problem Index](28-resources-and-links.md) |
