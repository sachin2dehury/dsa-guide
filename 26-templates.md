# 26 · Copy-Paste Templates

> Interviews are timed. When you have recognised the pattern, you should not be
> *inventing* the code — you should be *recalling* it. This chapter is a single file of
> correct, minimal, commented Kotlin templates: memorise the shape, and in the room you
> only spend brain-cycles on the parts that are actually specific to the problem. Every
> template has a one-line **use when**, a **complexity**, and a link to the chapter that
> explains *why* it works.

**In this chapter:**
[Question decoder](#question-decoding-card) ·
[Adapting templates](#how-to-adapt-any-template) ·
[Worked adaptation](#worked-adaptation-first-and-last-occurrence) ·
[Binary search](#1-binary-search) ·
[Two pointers & window](#2-two-pointers-and-sliding-window) ·
[Prefix sums](#3-prefix-sums-and-difference-arrays) ·
[Monotonic stack/deque](#4-monotonic-stack-and-deque) ·
[Sorting](#5-sorting-toolkit) ·
[Linked lists](#6-linked-lists) ·
[Trees](#7-trees) ·
[Heaps](#8-heaps) ·
[Graphs](#9-graphs) ·
[Union-Find](#10-union-find) ·
[Backtracking](#11-backtracking) ·
[DP](#12-dynamic-programming) ·
[Trie](#13-trie) ·
[Range queries](#14-range-query-structures) ·
[Strings](#15-string-algorithms) ·
[Math](#16-math) ·
[Design](#17-design-templates)

---

## How to use this file

These are **reference implementations**, not the only way to write each algorithm.
They are chosen to be short, hard to get wrong under pressure, and consistent with each
other (same variable names, same half-open `[lo, hi)` conventions, same `ArrayDeque`
usage). Read the explaining chapter first; come here to lock in the muscle memory.

A few conventions used throughout:

| Convention | Choice made here | Why |
|---|---|---|
| Deque / stack / queue | `kotlin.collections.ArrayDeque` (`addLast` / `removeLast` / `removeFirst`) | One import-free type for all three; see [25 · Kotlin Toolkit](25-kotlin-toolkit.md). |
| Heap | `java.util.PriorityQueue` | The only heap on the JVM; min-heap by default. |
| Mid-point | `lo + ((hi.toLong() - lo) / 2).toInt()` | The widened difference also works when signed `Int` bounds span most of the domain. |
| Range in binary search | half-open `[lo, hi)` for bounds | Makes `lowerBound` / `upperBound` symmetric. |
| List node payload | `value` | LeetCode names it `` `val` `` (a Kotlin keyword — you must backtick it). |
| Sentinel for "no answer" | `-1`, or a value outside the valid domain | Never reuse `0` if `0` is a legal answer. |

> ⚠️ **The single most common templating bug:** in backtracking, adding the *live*
> `path` list to your result instead of a **copy** (`ArrayList(path)`). Every row ends up
> pointing at the same list, which is empty by the time you return. This bug appears in
> [§11](#11-backtracking) and is worth burning into memory now.

### Question-decoding card

Fill this before choosing or pasting a template. If a row is unknown, clarify it rather
than encoding an assumption into the implementation.

| Decode | Write down | Why it changes the template |
|---|---|---|
| **Given** | Types, shape, ordering, mutability, graph direction/weights | Determines legal operations and data structures. |
| **Asked** | Exact value, boundary, count, path, ordering, or construction | Distinguishes search from enumeration and value from witness. |
| **Constraints / guarantees** | `n`, value range, duplicates, positivity, sortedness, acyclicity | Sets the complexity budget and validates template preconditions. |
| **Expected output shape** | Scalar, index, pair, list, path, modified input; empty-case sentinel | Determines return type, reconstruction, and tie handling. |
| **Algorithm clue** | Contiguous, monotone, shortest, top-k, dependencies, repeated states | Produces a small candidate-template shortlist. |
| **Target complexity** | Time and space justified from the largest constraint | Rejects attractive but unaffordable alternatives. |
| **Verification** | One normal case, one boundary, one absent/impossible case, invariant check | Catches adaptation errors before submission. |

### Template-selection flow

```mermaid
flowchart TD
    A["Decode given, asked,<br/>output and constraints"] --> B{"Sorted input or<br/>monotonic answer?"}
    B -->|Yes| C["Binary search - section 1"]
    B -->|No| D{"Contiguous window<br/>or paired indices?"}
    D -->|Yes| E["Two pointers or window - section 2"]
    D -->|No| F{"Graph or grid?"}
    F -->|Yes| G["BFS, DFS, Dijkstra - section 9"]
    F -->|No| H{"Optimal substructure<br/>with overlap?"}
    H -->|Yes| I["Dynamic programming - section 12"]
    H -->|No| J{"Try all valid<br/>configurations?"}
    J -->|Yes| K["Backtracking - section 11"]
    J -->|No| L["Greedy, math, or a design structure"]
    C --> M["State the invariant;<br/>trace a boundary case"]
    E --> M
    G --> M
    I --> M
    K --> M
    L --> M
```

### How to adapt any template

1. **Confirm every precondition.** Sorted input, positive window values, non-negative edge
   weights, monotonic feasibility, and DAG guarantees are not cosmetic.
2. **Match the contract.** Rename parameters and change the return type/sentinel first.
   Decide whether the caller needs a value, index, count, path, or in-place mutation.
3. **State the invariant in one sentence.** Keep the template's loop/state meaning; change
   only the problem-specific predicate, transition, or aggregation.
4. **Replace placeholders deliberately.** Define `feasible`, neighbours, validity checks,
   DP state/transition, comparator keys, and tie-breaking from the decoded clues.
5. **Promote arithmetic when needed.** Use `Long` for sums, distances, products, capacities,
   and midpoint ranges that can exceed `Int`.
6. **Add reconstruction only if asked.** Parent arrays, predecessor maps, and stored choices
   cost memory; do not add them when only a distance/count is required.
7. **Trace before polishing.** Use the smallest case that executes every branch, then test
   empty/singleton, duplicate, absent/impossible, and maximum-value behaviour.
8. **Re-state complexity after adaptation.** A costly predicate, copied state, or hidden
   `substring`/front-removal can change the template's advertised bound.

**Variable invariants worth saying aloud:**

| Variables | Invariant to preserve |
|---|---|
| `lo`, `hi` in a lower/upper bound | The boundary remains in `[lo, hi]`; indices before `lo` fail the boundary test and indices at/after `hi` satisfy it. |
| `left`, `right` in a valid window | After shrinking, `[left, right]` satisfies the window rule; discarded starts cannot improve the answer under the stated guarantees. |
| `i`, `j` in opposite-end pointers | All pairs removed from consideration are provably too small, too large, or dominated. |
| `queue`, `visited`, `dist` in BFS | Every enqueued node is already marked; first discovery has minimum edge count in an unweighted graph. |
| monotonic `stack` / `deque` | Stored indices remain ordered by position and value; dominated candidates are removed permanently. |
| `path`, `used`, constraint sets | They describe exactly the current recursion prefix; every `apply` has one matching `undo`. |
| `dp[state]` / `memo[state]` | The value has one precise meaning and depends only on already-solved or strictly smaller states. |
| bounded heap of size `k` | The heap contains the best `k` candidates seen so far; its root is the first candidate to replace. |

**Similar shapes that are not interchangeable:**

| Need | Choose | Not the neighbour because… |
|---|---|---|
| Any exact match | classic binary search | It may return any duplicate, not the first/last boundary. |
| First `>= x` / insertion point | lower bound | Upper bound skips values equal to `x`. |
| First `> x` / duplicate count endpoint | upper bound | Lower bound stops on the first equal value. |
| Minimum/maximum feasible numeric answer | binary search on answer | There may be no searched array; the predicate must be monotone. |
| Pair in sorted data | opposite-end pointers | A hash map is better when order is absent and extra O(n) space is allowed. |
| Longest/shortest positive-sum contiguous range | variable window | With negative values, shrinking is not monotone; consider prefix sums/deque/hash map. |
| Unweighted shortest path | BFS | Dijkstra adds a heap without improving correctness or complexity. |
| Non-negative weighted shortest path | Dijkstra | BFS minimises edge count, not total weight. |
| Static associative range query | sparse table / prefix sum | Fenwick/segment trees pay for updates you do not need. |
| Point updates plus prefix/range sums | Fenwick tree | Segment tree is more general but larger and easier to mis-adapt. |
| Each item used once | 0/1 knapsack, capacity downward | Upward iteration reuses the same item in the current row. |
| Item reusable | unbounded knapsack, capacity upward | Downward iteration prevents reuse. |

### Worked adaptation: first and last occurrence

**Paraphrased prompt.** Given a sorted `IntArray` that may contain duplicates, return the
inclusive first and last indices of a requested value. Return `[-1, -1]` when absent.

**Sample contract:** `a = [1, 2, 2, 2, 5]`, `target = 2` → `[1, 3]`;
`target = 4` → `[-1, -1]`.

**Extracted clues:** sorted input; duplicate boundaries; output is an index pair; `n` may be
large enough to require O(log n); absence needs an explicit sentinel.

**Alternatives:** a linear scan is O(n); classic binary search is O(log n) for one match but
walking left/right can degrade to O(n). Two boundary searches stay O(log n).

```kotlin
fun firstAndLast(a: IntArray, target: Int): IntArray {
    val first = lowerBound(a, target)
    if (first == a.size || a[first] != target) return intArrayOf(-1, -1)
    val afterLast = upperBound(a, target)
    return intArrayOf(first, afterLast - 1)
}
```

**Step-by-step use:**

1. Keep `lowerBound` and `upperBound` unchanged because their half-open invariants match the
   needed boundaries.
2. Adapt only the output contract: validate `first`, then convert the exclusive
   `afterLast` boundary to an inclusive index.
3. On `[1, 2, 2, 2, 5]`, lower bound narrows to `1`; upper bound narrows to `4`; return
   `[1, 3]`.
4. For target `4`, lower bound is `4`, but `a[4] != 4`, so return the absent sentinel.
5. Verify duplicates at both ends (`[2, 2]`), one element, empty input, and values outside
   the array range. Time is O(log n), space O(1).

---

## Template index

Use each local entry for the code shape, trigger, cost, and nearby adaptation warning. Use
the last column for the full what/when/why, proof, worked examples, pitfalls, and variants.

| # | Section | Templates | Canonical detail |
|---|---|---|---|
| 1 | [Binary search](#1-binary-search) | [Classic](#classic-binary-search) · [Lower bound](#lower-bound) · [Upper bound](#upper-bound) · [On the answer](#binary-search-on-the-answer) | [07 · Binary Search](07-binary-search.md) |
| 2 | [Two pointers & window](#2-two-pointers-and-sliding-window) | [Opposite ends](#opposite-ends) · [Same direction](#same-direction-in-place-filter) · [Fixed window](#fixed-sliding-window) · [Variable window](#variable-sliding-window) · [At-most-k → exactly-k](#at-most-k-to-exactly-k) | [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) |
| 3 | [Prefix sums](#3-prefix-sums-and-difference-arrays) | [1-D](#1-d-prefix-sum) · [2-D](#2-d-prefix-sum) · [Difference array](#difference-array) | [04 · Arrays & Strings](04-arrays-and-strings.md) |
| 4 | [Monotonic stack/deque](#4-monotonic-stack-and-deque) | [Monotonic stack](#monotonic-stack) · [Monotonic deque](#monotonic-deque-for-sliding-window-maximum) | [09 · Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md) |
| 5 | [Sorting toolkit](#5-sorting-toolkit) | [Comparators](#custom-comparators) · [Dutch flag](#dutch-national-flag) · [Quickselect](#quickselect) · [Inversions](#merge-sort-with-inversion-count) | [08 · Sorting & Intervals](08-sorting-and-intervals.md) |
| 6 | [Linked lists](#6-linked-lists) | [Node + dummy](#node-and-dummy-head) · [Reverse](#reverse-a-linked-list) · [Fast/slow](#fast-and-slow-pointers) · [Merge two](#merge-two-sorted-lists) | [10 · Linked Lists](10-linked-lists.md) |
| 7 | [Trees](#7-trees) | [Node](#tree-node) · [DFS](#recursive-dfs-traversals) · [Iterative inorder](#iterative-inorder) · [BFS](#level-order-bfs) · [Morris](#morris-inorder) · [LCA](#lowest-common-ancestor) · [Serialize](#serialize-and-deserialize) | [11 · Trees & BST](11-trees-and-bst.md) |
| 8 | [Heaps](#8-heaps) | [Top-k](#top-k-with-a-heap) · [Median](#two-heap-running-median) · [K-way merge](#k-way-merge) | [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) |
| 9 | [Graphs](#9-graphs) | [Adjacency list](#build-an-adjacency-list) · [BFS path](#bfs-shortest-path) · [Multi-source](#multi-source-bfs) · [DFS](#dfs-recursive-and-iterative) · [Grid](#grid-traversal) · [Topo Kahn](#topological-sort-with-kahn) · [Topo DFS](#topological-sort-with-dfs) · [Cycle directed](#cycle-detection-in-a-directed-graph) · [Cycle undirected](#cycle-detection-in-an-undirected-graph) · [Dijkstra](#dijkstra) · [0-1 BFS](#0-1-bfs) · [Bellman-Ford](#bellman-ford) · [Floyd-Warshall](#floyd-warshall) · [Kruskal](#kruskal) · [Prim](#prim) · [Bipartite](#bipartite-check) | [13 · Fundamentals](13-graphs-fundamentals.md) · [14 · Advanced](14-graphs-advanced.md) |
| 10 | [Union-Find](#10-union-find) | [Path compression + union by size](#union-find-with-path-compression-and-union-by-size) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| 11 | [Backtracking](#11-backtracking) | [Universal](#the-universal-template) · [Subsets](#subsets) · [Permutations](#permutations) · [Combinations](#combinations) · [Dedup](#duplicate-skipping) · [N-Queens](#n-queens) · [Word search](#grid-word-search) | [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) |
| 12 | [Dynamic programming](#12-dynamic-programming) | [Coin change](#coin-change-bottom-up-preferred) · [1-D](#1-d-tabulation) · [0/1 knapsack](#zero-one-knapsack) · [Unbounded](#unbounded-knapsack) · [LCS](#longest-common-subsequence) · [Edit distance](#edit-distance) · [LIS](#longest-increasing-subsequence) · [Interval](#interval-dp) · [Bitmask](#bitmask-dp) · [Digit](#digit-dp) | [17 · Dynamic Programming](17-dynamic-programming.md) |
| 13 | [Trie](#13-trie) | [Prefix trie](#prefix-trie) · [Binary trie](#binary-trie-for-maximum-xor) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| 14 | [Range queries](#14-range-query-structures) | [Segment tree](#iterative-segment-tree-point-update-range-sum) · [Lazy segment tree](#lazy-segment-tree-range-add-range-sum) · [Fenwick](#fenwick-tree-binary-indexed-tree) · [Sparse table](#sparse-table-immutable-range-minimum) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| 15 | [Strings](#15-string-algorithms) | [KMP](#kmp-prefix-function-and-search) · [Rabin-Karp](#rabin-karp-rolling-hash) · [Manacher](#manacher-longest-palindromic-substring) · [Expand around centre](#expand-around-centre) | [04 · Arrays & Strings](04-arrays-and-strings.md) |
| 16 | [Math](#16-math) | [GCD/LCM](#gcd-and-lcm) · [Fast power](#fast-exponentiation) · [Modular inverse](#modular-inverse-fermat) · [Sieve](#sieve-of-eratosthenes) · [nCr mod p](#ncr-mod-p) · [Shuffle](#fisher-yates-shuffle) | [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md) |
| 17 | [Design](#17-design-templates) | [LRU (LinkedHashMap)](#lru-cache-with-linkedhashmap) · [LRU (from scratch)](#lru-cache-from-scratch) · [RandomizedSet](#randomizedset) · [Fast IO](#fast-io-for-contests) | [05 · Hashing](05-hashing.md) · [09 · Stacks & Queues](09-stacks-and-queues.md) · [20 · Advanced Structures](20-advanced-data-structures.md) · [24 · Competitive Programming](24-competitive-programming.md) |

## 1. Binary search

> 📖 Explained in [07 · Binary Search](07-binary-search.md). The whole family rests on one
> idea: maintain an invariant about which side the answer is on, and shrink the range
> until it is a single point.

### Classic binary search

🎯 **Use when:** the array is sorted and you want the exact index of `target`.

```kotlin
// Returns an index of `target`, or -1 if absent.
fun binarySearch(a: IntArray, target: Int): Int {
    var lo = 0
    var hi = a.size - 1
    while (lo <= hi) {                 // closed range [lo, hi]
        val mid = lo + ((hi.toLong() - lo) / 2).toInt()
        when {
            a[mid] == target -> return mid
            a[mid] < target  -> lo = mid + 1
            else             -> hi = mid - 1
        }
    }
    return -1
}
```

⏱️ **O(log n)** time, O(1) space.

### Lower bound

🎯 **Use when:** you want the **first index whose value is ≥ target** (the insertion
point). This is the workhorse — most "binary search" problems are really `lowerBound`.

```kotlin
// First index i with a[i] >= target; returns a.size if every element is smaller.
fun lowerBound(a: IntArray, target: Int): Int {
    var lo = 0
    var hi = a.size                    // half-open [lo, hi)
    while (lo < hi) {
        val mid = lo + ((hi.toLong() - lo) / 2).toInt()
        if (a[mid] < target) lo = mid + 1 else hi = mid
    }
    return lo
}
```

⏱️ **O(log n)**. `java.util.Arrays.binarySearch` exists but returns a *negative encoded*
insertion point on a miss — rolling your own `lowerBound` is less error-prone.

### Upper bound

🎯 **Use when:** you want the **first index whose value is > target**. `upperBound - lowerBound`
is the count of elements equal to `target`.

```kotlin
// First index i with a[i] > target.
fun upperBound(a: IntArray, target: Int): Int {
    var lo = 0
    var hi = a.size
    while (lo < hi) {
        val mid = lo + ((hi.toLong() - lo) / 2).toInt()
        if (a[mid] <= target) lo = mid + 1 else hi = mid
    }
    return lo
}
```

⏱️ **O(log n)**.

### Binary search on the answer

🎯 **Use when:** the answer is a number in a range, and there is a **monotonic predicate**
`feasible(x)` that is false for small `x` and true for large `x` (or vice-versa). You are
searching for the boundary, not indexing an array. Classic: "minimum capacity", "smallest
divisor", "minimum days".

```kotlin
// Smallest x in [lo, hi] with feasible(x) == true. Requires feasible to be monotonic
// (false ... false true ... true) and feasible(hi) == true.
fun minFeasible(lo0: Int, hi0: Int, feasible: (Int) -> Boolean): Int {
    require(lo0 <= hi0 && feasible(hi0)) { "need a non-empty range with a feasible upper bound" }
    var lo = lo0
    var hi = hi0
    while (lo < hi) {
        val mid = lo + ((hi.toLong() - lo) / 2).toInt()
        if (feasible(mid)) hi = mid else lo = mid + 1
    }
    return lo
}
```

⏱️ **O(log(range) · cost of `feasible`)**.

```mermaid
flowchart LR
    A["x increasing ->"] --> B["false false false TRUE true true"]
    B --> C["binary search returns the first TRUE"]
```

> 🐛 The two killers here: (1) an **off-by-one** that skips the boundary — always test the
> 2-element case by hand; (2) a predicate that is **not actually monotonic**, in which case
> binary search is the wrong tool.

---

## 2. Two pointers and sliding window

> 📖 Explained in [06 · Two Pointers and Sliding Window](06-two-pointers-and-sliding-window.md).

### Opposite ends

🎯 **Use when:** the array is **sorted** (or the problem is symmetric) and you move two
indices toward each other — two-sum on a sorted array, container-with-most-water,
valid-palindrome.

```kotlin
// Two indices whose values sum to target in a SORTED array, or [-1, -1].
fun twoSumSorted(a: IntArray, target: Long): IntArray {
    var i = 0
    var j = a.size - 1
    while (i < j) {
        val sum = a[i].toLong() + a[j].toLong()
        when {
            sum == target -> return intArrayOf(i, j)
            sum < target  -> i++
            else          -> j--
        }
    }
    return intArrayOf(-1, -1)
}
```

⏱️ **O(n)**.

### Same direction (in-place filter)

🎯 **Use when:** a slow write-pointer trails a fast read-pointer — remove-duplicates,
move-zeroes, remove-element. Everything before `slow` is the finished answer.

```kotlin
// Compacts a sorted array in place; returns the new logical length.
fun removeDuplicates(a: IntArray): Int {
    if (a.isEmpty()) return 0
    var slow = 0
    for (fast in 1 until a.size) {
        if (a[fast] != a[slow]) {
            slow++
            a[slow] = a[fast]
        }
    }
    return slow + 1
}
```

⏱️ **O(n)**.

### Fixed sliding window

🎯 **Use when:** the window has a **known fixed size k** — maximum sum of k consecutive
elements, averages, fixed-length anagrams.

```kotlin
// Max sum of any k consecutive elements.
fun maxSumWindow(a: IntArray, k: Int): Long {
    require(k in 1..a.size) { "k must be in 1..a.size" }
    var sum = 0L
    for (i in 0 until k) sum += a[i]
    var best = sum
    for (i in k until a.size) {
        sum += a[i].toLong() - a[i - k].toLong()
        best = maxOf(best, sum)
    }
    return best
}
```

⏱️ **O(n)**.

### Variable sliding window

🎯 **Use when:** the window **grows and shrinks** to stay valid — longest substring
without repeats, minimum window substring, longest with at-most-k of something.

```kotlin
// Length of the longest substring with all distinct characters.
fun longestUniqueSubstring(s: String): Int {
    val lastSeen = HashMap<Char, Int>()
    var left = 0
    var best = 0
    for (right in s.indices) {
        val prev = lastSeen[s[right]]
        if (prev != null && prev >= left) left = prev + 1   // jump left past the repeat
        lastSeen[s[right]] = right
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

⏱️ **O(n)**.

### At most k to exactly k

🎯 **Use when:** "**exactly k**" is hard but "**at most k**" is an easy sliding window.
Then `exactly(k) = atMost(k) - atMost(k - 1)`. Classic: subarrays with exactly K distinct.

```kotlin
fun subarraysWithKDistinct(a: IntArray, k: Int): Int =
    atMostKDistinct(a, k) - atMostKDistinct(a, k - 1)

private fun atMostKDistinct(a: IntArray, k: Int): Int {
    if (k < 0) return 0
    val freq = HashMap<Int, Int>()
    var left = 0
    var count = 0
    for (right in a.indices) {
        freq[a[right]] = (freq[a[right]] ?: 0) + 1
        while (freq.size > k) {                 // too many distinct: shrink
            val f = freq[a[left]]!! - 1
            if (f == 0) freq.remove(a[left]) else freq[a[left]] = f
            left++
        }
        count += right - left + 1               // all windows ending at `right`
    }
    return count
}
```

⏱️ **O(n)**.

---

## 3. Prefix sums and difference arrays

> 📖 Explained in [04 · Arrays and Strings](04-arrays-and-strings.md). Trade O(1) memory
> for O(1) range queries after an O(n) precompute.

### 1-D prefix sum

🎯 **Use when:** many range-sum queries on a static array. Use `LongArray` to dodge
overflow.

```kotlin
class PrefixSum(a: IntArray) {
    private val pre = LongArray(a.size + 1)
    init {
        for (i in a.indices) pre[i + 1] = pre[i] + a[i]
    }
    // Inclusive sum of a[l..r].
    fun query(l: Int, r: Int): Long = pre[r + 1] - pre[l]
}
```

⏱️ Build **O(n)**, query **O(1)**.

### 2-D prefix sum

🎯 **Use when:** many rectangle-sum queries on a static matrix (inclusion–exclusion).

```kotlin
class PrefixSum2D(m: Array<IntArray>) {
    private val rows = m.size
    private val cols = if (rows == 0) 0 else m[0].size
    private val pre = Array(rows + 1) { LongArray(cols + 1) }
    init {
        for (i in 0 until rows)
            for (j in 0 until cols)
                pre[i + 1][j + 1] = m[i][j] + pre[i][j + 1] + pre[i + 1][j] - pre[i][j]
    }
    // Inclusive sum of the rectangle [r1..r2] x [c1..c2].
    fun query(r1: Int, c1: Int, r2: Int, c2: Int): Long =
        pre[r2 + 1][c2 + 1] - pre[r1][c2 + 1] - pre[r2 + 1][c1] + pre[r1][c1]
}
```

⏱️ Build **O(m·n)**, query **O(1)**.

### Difference array

🎯 **Use when:** many **range updates** ("add v to [l, r]"), then one final read — booking
calendars, range increments.

```kotlin
class DifferenceArray(n: Int) {
    private val diff = LongArray(n + 1)
    // Add `value` to every index in [l, r].
    fun update(l: Int, r: Int, value: Long) {
        diff[l] += value
        diff[r + 1] -= value
    }
    // Materialise the final array with a prefix scan.
    fun build(): LongArray {
        val res = LongArray(diff.size - 1)
        var running = 0L
        for (i in res.indices) {
            running += diff[i]
            res[i] = running
        }
        return res
    }
}
```

⏱️ **O(1)** per update, **O(n)** to build.

---

## 4. Monotonic stack and deque

> 📖 Explained in [09 · Stacks and Queues](09-stacks-and-queues.md). A monotonic stack keeps
> its contents sorted so the useful neighbour is always on top; each element is pushed and
> popped at most once, so the whole scan is linear.

### Monotonic stack

🎯 **Use when:** for each element you need the **nearest greater/smaller** element to one
side — next-greater-temperature, largest-rectangle-in-histogram, stock span.

```kotlin
// Next STRICTLY greater element to the RIGHT. ans[i] = that index, or -1.
fun nextGreaterRight(a: IntArray): IntArray {
    val n = a.size
    val ans = IntArray(n) { -1 }
    val stack = ArrayDeque<Int>()          // indices; a[stack] strictly decreasing
    for (i in 0 until n) {
        while (stack.isNotEmpty() && a[stack.last()] < a[i]) {
            ans[stack.removeLast()] = i    // i is the answer for the popped index
        }
        stack.addLast(i)
    }
    return ans
}
```

All four directions come from two switches — **iteration direction** and **comparison**:

| I want, for each i… | Iterate | Pop while | Answer is |
|---|---|---|---|
| Next greater to the **right** | left → right | `a[top] < a[i]` | set when popped: `i` |
| Next smaller to the **right** | left → right | `a[top] > a[i]` | set when popped: `i` |
| Previous greater to the **left** | left → right | `a[top] <= a[i]` | `if (stack.isEmpty()) -1 else stack.last()` before pushing |
| Previous smaller to the **left** | left → right | `a[top] >= a[i]` | `if (stack.isEmpty()) -1 else stack.last()` before pushing |

> Use `<` / `>` for **strict** neighbours and `<=` / `>=` when equal values should not
> block each other. Getting this wrong is the #1 monotonic-stack bug.

⏱️ **O(n)** — each index is pushed and popped once.

### Monotonic deque for sliding window maximum

🎯 **Use when:** you need the **max (or min) of every window of size k** in O(n). The deque
holds indices whose values are decreasing; the front is always the window max.

```kotlin
// Maximum of every window of length k.
fun maxSlidingWindow(a: IntArray, k: Int): IntArray {
    require(k in 1..a.size) { "k must be in 1..a.size" }
    val n = a.size
    val res = IntArray(n - k + 1)
    val dq = ArrayDeque<Int>()             // indices; a[dq] decreasing front -> back
    for (i in 0 until n) {
        if (dq.isNotEmpty() && dq.first() == i - k) dq.removeFirst()  // drop out-of-window
        while (dq.isNotEmpty() && a[dq.last()] <= a[i]) dq.removeLast()
        dq.addLast(i)
        if (i >= k - 1) res[i - k + 1] = a[dq.first()]
    }
    return res
}
```

⏱️ **O(n)**. For window **minimum**, flip the comparison to `a[dq.last()] >= a[i]`.

---

## 5. Sorting toolkit

> 📖 Explained in [08 · Sorting and Intervals](08-sorting-and-intervals.md).

### Custom comparators

🎯 **Use when:** you sort by a key, multiple keys, or a custom order. ⚠️ `IntArray` has **no**
comparator sort — box to `Array<Int>`/`List<Int>`, or (usually) sort `Array<IntArray>`
rows instead.

```kotlin
data class Interval(val start: Int, val end: Int)

fun comparatorExamples(items: MutableList<Interval>, arr: Array<IntArray>) {
    items.sortBy { it.start }                                    // ascending by key
    items.sortByDescending { it.end }                           // descending by key
    items.sortWith(compareBy<Interval> { it.start }             // multi-key:
        .thenByDescending { it.end })                           //   start asc, end desc
    arr.sortBy { it[0] }                                        // sort rows by column 0
    arr.sortWith(compareBy({ it[0] }, { it[1] }))              // by col 0, then col 1
}
```

⏱️ **O(n log n)**.

### Dutch national flag

🎯 **Use when:** partition into **three** groups in one pass — sort-colors (0/1/2),
partition around a pivot value.

```kotlin
// Sorts an array of 0s, 1s and 2s in place, one pass.
fun sortColors(a: IntArray) {
    var low = 0
    var mid = 0
    var high = a.size - 1
    while (mid <= high) {
        when (a[mid]) {
            0 -> { swap(a, low, mid); low++; mid++ }
            1 -> mid++
            else -> { swap(a, mid, high); high-- }   // don't advance mid: recheck swapped-in
        }
    }
}

private fun swap(a: IntArray, i: Int, j: Int) {
    val t = a[i]; a[i] = a[j]; a[j] = t
}
```

⏱️ **O(n)** time, O(1) space.

### Quickselect

🎯 **Use when:** you need the **k-th smallest/largest** value (not the full sort) — median,
top-k by value. Average O(n); randomise the pivot to avoid the O(n²) worst case.

```kotlin
import java.util.Random

private val rng = Random()

// k is 1-based. Rearranges `a` and returns the k-th smallest value.
fun quickselect(a: IntArray, k: Int): Int {
    require(a.isNotEmpty() && k in 1..a.size) { "need non-empty input and k in 1..a.size" }
    var lo = 0
    var hi = a.size - 1
    val target = k - 1
    while (lo < hi) {
        val p = partition(a, lo, hi)
        when {
            p == target -> return a[p]
            p < target  -> lo = p + 1
            else        -> hi = p - 1
        }
    }
    return a[lo]
}

private fun partition(a: IntArray, lo: Int, hi: Int): Int {
    swap(a, lo + rng.nextInt(hi - lo + 1), hi)   // random pivot -> a[hi]
    val pivot = a[hi]
    var i = lo
    for (j in lo until hi) {
        if (a[j] < pivot) { swap(a, i, j); i++ }
    }
    swap(a, i, hi)
    return i
}
```

⏱️ **O(n)** average, **O(n²)** worst (mitigated by the random pivot).

### Merge sort with inversion count

🎯 **Use when:** you need **inversions** (pairs `i < j` with `a[i] > a[j]`) — "count smaller
after self", array-sortedness measures.

```kotlin
fun countInversions(a: IntArray): Long {
    val tmp = IntArray(a.size)
    return sortCount(a, tmp, 0, a.size - 1)
}

private fun sortCount(a: IntArray, tmp: IntArray, lo: Int, hi: Int): Long {
    if (lo >= hi) return 0
    val mid = (lo + hi) ushr 1
    var inv = sortCount(a, tmp, lo, mid) + sortCount(a, tmp, mid + 1, hi)
    var i = lo; var j = mid + 1; var k = lo
    while (i <= mid && j <= hi) {
        if (a[i] <= a[j]) {
            tmp[k++] = a[i++]
        } else {
            inv += (mid - i + 1)       // a[i..mid] are all > a[j]
            tmp[k++] = a[j++]
        }
    }
    while (i <= mid) tmp[k++] = a[i++]
    while (j <= hi) tmp[k++] = a[j++]
    for (t in lo..hi) a[t] = tmp[t]
    return inv
}
```

⏱️ **O(n log n)** time, O(n) space.

---

## 6. Linked lists

> 📖 Explained in [10 · Linked Lists](10-linked-lists.md). Two tricks defuse almost every
> linked-list problem: a **dummy head** (so the real head is never a special case) and
> **fast/slow pointers**.

### Node and dummy head

🎯 **Adaptation contract:** match the judge's node field names and constructor, then keep
`tail` on the last real node while building. The dummy is never returned; `dummy.next` is.
It costs O(1) extra space and removes head-specific branches.

```kotlin
class ListNode(var value: Int) {
    var next: ListNode? = null
}
// On LeetCode the field is named `val` (a Kotlin keyword): class ListNode(var `val`: Int).
```

🎯 **Dummy-head pattern** — build a new list without special-casing the first node:

```kotlin
fun buildWithDummy(): ListNode? {
    val dummy = ListNode(0)
    var tail = dummy
    // tail.next = ...; tail = tail.next!!  (repeat)
    return dummy.next          // the real head
}
```

### Reverse a linked list

🎯 **Use when:** reverse the whole list or a sublist; also the core of palindrome and
k-group problems.

```kotlin
fun reverseList(head: ListNode?): ListNode? {
    var prev: ListNode? = null
    var cur = head
    while (cur != null) {
        val next = cur.next    // smart-cast: cur is non-null inside the loop
        cur.next = prev
        prev = cur
        cur = next
    }
    return prev
}
```

⏱️ **O(n)** time, O(1) space.

### Fast and slow pointers

🎯 **Use when:** find the **middle**, detect a **cycle** (Floyd), or find a cycle's start.

```kotlin
// Middle node (for even length, the second middle).
fun middleNode(head: ListNode?): ListNode? {
    var slow = head
    var fast = head
    while (fast?.next != null) {
        slow = slow?.next
        fast = fast?.next?.next
    }
    return slow
}

// Cycle detection: the pointers meet iff there is a cycle.
fun hasCycle(head: ListNode?): Boolean {
    var slow = head
    var fast = head
    while (fast?.next != null) {
        slow = slow?.next
        fast = fast?.next?.next
        if (slow === fast) return true   // reference equality
    }
    return false
}
```

⏱️ **O(n)** time, O(1) space.

### Merge two sorted lists

🎯 **Use when:** merge sorted lists; the merge step of list merge-sort.

```kotlin
fun mergeTwoLists(l1: ListNode?, l2: ListNode?): ListNode? {
    val dummy = ListNode(0)
    var tail = dummy
    var a = l1
    var b = l2
    while (a != null && b != null) {           // both smart-cast to non-null
        if (a.value <= b.value) { tail.next = a; a = a.next }
        else                    { tail.next = b; b = b.next }
        tail = tail.next!!
    }
    tail.next = a ?: b                          // attach the remaining tail
    return dummy.next
}
```

⏱️ **O(n + m)**.

---

## 7. Trees

> 📖 Explained in [11 · Trees and BST](11-trees-and-bst.md). Almost every tree problem is a
> traversal with a twist: decide **when** you visit the node relative to its children
> (pre/in/post) and **what** you thread through the recursion.

### Tree node

🎯 **Adaptation contract:** match the supplied node type; add parent or metadata fields only
if the output needs them. Defining or accessing one node is O(1); traversal cost is about
visited nodes, not this wrapper. Keep `null` as the empty subtree and avoid creating
accidental parent-child cycles.

```kotlin
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}
// LeetCode names the payload `val`.
```

### Recursive DFS traversals

🎯 **Use when:** you can express the answer in terms of children — sizes, heights, sums,
path problems.

```kotlin
fun preorder(root: TreeNode?, out: MutableList<Int>) {
    if (root == null) return
    out.add(root.value)                // visit BEFORE children
    preorder(root.left, out)
    preorder(root.right, out)
}
// inorder:  left,  visit, right   -> sorted order for a BST
// postorder: left, right, visit   -> children finished before parent
```

⏱️ **O(n)** time, **O(h)** stack (h = height).

### Iterative inorder

🎯 **Use when:** recursion depth is a worry, or an interviewer asks for the explicit stack.

```kotlin
fun inorderIterative(root: TreeNode?): List<Int> {
    val res = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    var cur = root
    while (cur != null || stack.isNotEmpty()) {
        while (cur != null) { stack.addLast(cur); cur = cur.left }  // go left
        cur = stack.removeLast()
        res.add(cur.value)
        cur = cur.right                                             // then right
    }
    return res
}
```

⏱️ **O(n)** time, **O(h)** space.

### Level-order BFS

🎯 **Use when:** you need results **by depth** — level averages, right-side view, zig-zag,
minimum depth.

```kotlin
fun levelOrder(root: TreeNode?): List<List<Int>> {
    val res = ArrayList<List<Int>>()
    if (root == null) return res
    val queue = ArrayDeque<TreeNode>()
    queue.addLast(root)
    while (queue.isNotEmpty()) {
        val size = queue.size                 // freeze this level's width
        val level = ArrayList<Int>(size)
        repeat(size) {
            val node = queue.removeFirst()
            level.add(node.value)
            node.left?.let { queue.addLast(it) }
            node.right?.let { queue.addLast(it) }
        }
        res.add(level)
    }
    return res
}
```

⏱️ **O(n)** time, **O(width)** space.

### Morris inorder

🎯 **Use when:** you must traverse in **O(1) extra space**. Temporarily threads each node
to its inorder predecessor, then unthreads it.

```kotlin
fun morrisInorder(root: TreeNode?): List<Int> {
    val res = ArrayList<Int>()
    var cur = root
    while (cur != null) {
        val left = cur.left
        if (left == null) {
            res.add(cur.value)
            cur = cur.right
        } else {
            var pred: TreeNode = left
            while (pred.right != null && pred.right !== cur) pred = pred.right!!
            if (pred.right == null) {
                pred.right = cur          // thread and descend left
                cur = cur.left
            } else {
                pred.right = null         // unthread, visit, go right
                res.add(cur.value)
                cur = cur.right
            }
        }
    }
    return res
}
```

⏱️ **O(n)** time, **O(1)** space.

### Lowest common ancestor

🎯 **Use when:** general binary tree; returns the node where `p` and `q` first meet going up.

```kotlin
fun lowestCommonAncestor(root: TreeNode?, p: TreeNode, q: TreeNode): TreeNode? {
    if (root == null || root === p || root === q) return root
    val left = lowestCommonAncestor(root.left, p, q)
    val right = lowestCommonAncestor(root.right, p, q)
    return when {
        left != null && right != null -> root   // split point
        left != null -> left
        else -> right
    }
}
```

⏱️ **O(n)**. (For a **BST**, walk down comparing values: O(h).)

### Serialize and deserialize

🎯 **Use when:** encode a tree to a string and back — a classic hard-ish design question.

```kotlin
class Codec {
    fun serialize(root: TreeNode?): String {
        val sb = StringBuilder()
        fun dfs(node: TreeNode?) {
            if (node == null) { sb.append("#,"); return }
            sb.append(node.value).append(',')
            dfs(node.left)
            dfs(node.right)
        }
        dfs(root)
        return sb.toString()
    }

    fun deserialize(data: String): TreeNode? {
        val tokens = data.split(',')
        var idx = 0
        fun build(): TreeNode? {
            val t = tokens[idx++]
            if (t == "#" || t.isEmpty()) return null
            val node = TreeNode(t.toInt())
            node.left = build()
            node.right = build()
            return node
        }
        return build()
    }
}
```

⏱️ **O(n)** each way.

---

## 8. Heaps

> 📖 Explained in [12 · Heaps and Priority Queues](12-heaps-and-priority-queues.md).
> `java.util.PriorityQueue` is a **min-heap**; for a max-heap pass a reversed comparator.
> Always annotate the element type so autoboxing is explicit.

### Top-k with a heap

🎯 **Use when:** k largest/smallest/most-frequent out of n, with **k ≪ n**. Keep a heap of
size k; it costs O(n log k) instead of O(n log n).

```kotlin
import java.util.PriorityQueue

// The k largest values in descending order.
// Keep a size-k MIN-heap: the smallest kept is on top to be evicted.
fun topKLargest(a: IntArray, k: Int): List<Int> {
    require(k in 1..a.size) { "k must be in 1..a.size" }
    val heap = PriorityQueue<Int>()        // min-heap
    for (x in a) {
        heap.offer(x)
        if (heap.size > k) heap.poll()     // drop the smallest
    }
    return heap.toList().sortedDescending()
}
```

⏱️ **O(n log k + k log k)** time including the final ordering, O(k) space.

### Two-heap running median

🎯 **Use when:** the median of a **stream** must stay queryable as numbers arrive. A
max-heap holds the lower half, a min-heap the upper half; keep sizes balanced.

```kotlin
import java.util.PriorityQueue

class MedianFinder {
    private val low = PriorityQueue<Int>(compareByDescending { it })  // max-heap, lower half
    private val high = PriorityQueue<Int>()                           // min-heap, upper half

    fun addNum(num: Int) {
        low.offer(num)
        high.offer(low.poll())                        // funnel the max of low into high
        if (high.size > low.size) low.offer(high.poll())  // rebalance so low >= high
    }

    fun findMedian(): Double {
        require(low.isNotEmpty()) { "median is undefined for an empty stream" }
        return if (low.size > high.size) low.peek().toDouble()
        else (low.peek().toLong() + high.peek().toLong()) / 2.0
    }
}
```

⏱️ **O(log n)** per insert, **O(1)** per query.

### K-way merge

🎯 **Use when:** merge k sorted sequences — merge-k-sorted-lists, smallest-range, external
sort. The heap always holds one frontier element per list.

```kotlin
import java.util.PriorityQueue

// Merge k sorted arrays into one sorted array.
fun mergeKSorted(lists: List<IntArray>): IntArray {
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })  // (value, listIdx, elemIdx)
    var total = 0
    for (i in lists.indices) {
        if (lists[i].isNotEmpty()) heap.offer(intArrayOf(lists[i][0], i, 0))
        total += lists[i].size
    }
    val res = IntArray(total)
    var idx = 0
    while (heap.isNotEmpty()) {
        val top = heap.poll()
        val value = top[0]; val li = top[1]; val ei = top[2]
        res[idx++] = value
        if (ei + 1 < lists[li].size) heap.offer(intArrayOf(lists[li][ei + 1], li, ei + 1))
    }
    return res
}
```

⏱️ **O(N log k)** where N is the total element count.

---

## 9. Graphs

> 📖 Explained in [13 · Graphs Fundamentals](13-graphs-fundamentals.md) and
> [14 · Graphs Advanced](14-graphs-advanced.md). Pick the traversal by the edge model:

```mermaid
flowchart TD
    A["Shortest path or connectivity?"] --> B{"Edge weights?"}
    B -->|Unweighted| C["BFS or 0-1 BFS"]
    B -->|Non-negative| D["Dijkstra"]
    B -->|Negatives allowed| E["Bellman-Ford"]
    A --> F{"All pairs, small n?"}
    F -->|Yes| G["Floyd-Warshall"]
    A --> H{"Connectivity or MST?"}
    H -->|Connectivity| I["Union-Find or DFS"]
    H -->|Minimum spanning tree| J["Kruskal or Prim"]
```

### Build an adjacency list

🎯 **Use when:** the input is an edge list. This is the first line of most graph solutions.

```kotlin
fun buildAdjacencyList(n: Int, edges: Array<IntArray>, directed: Boolean): Array<MutableList<Int>> {
    val adj = Array(n) { mutableListOf<Int>() }
    for (e in edges) {
        adj[e[0]].add(e[1])
        if (!directed) adj[e[1]].add(e[0])
    }
    return adj
}
```

⏱️ **O(V + E)** space.

### BFS shortest path

🎯 **Use when:** fewest **edges** in an unweighted graph. `dist == -1` marks unvisited.

```kotlin
fun bfsDistances(adj: Array<MutableList<Int>>, source: Int): IntArray {
    val dist = IntArray(adj.size) { -1 }
    val queue = ArrayDeque<Int>()
    dist[source] = 0
    queue.addLast(source)
    while (queue.isNotEmpty()) {
        val u = queue.removeFirst()
        for (v in adj[u]) if (dist[v] == -1) {
            dist[v] = dist[u] + 1
            queue.addLast(v)
        }
    }
    return dist
}
```

⏱️ **O(V + E)**.

### Multi-source BFS

🎯 **Use when:** distance from the **nearest** of many sources — rotting oranges,
walls-and-gates, nearest 0. Seed the queue with **all** sources at distance 0 and supply the
cell rule; the BFS must not silently walk through blocked cells.

```kotlin
fun multiSourceBfs(
    grid: Array<IntArray>,
    sources: List<IntArray>,
    canEnter: (cellValue: Int) -> Boolean
): Array<IntArray> {
    require(grid.isNotEmpty() && grid[0].isNotEmpty()) { "grid must be non-empty" }
    val rows = grid.size
    val cols = grid[0].size
    require(grid.all { it.size == cols }) { "grid must be rectangular" }
    val dist = Array(rows) { IntArray(cols) { -1 } }
    val queue = ArrayDeque<IntArray>()
    for (s in sources) {
        require(s.size >= 2 && s[0] in 0 until rows && s[1] in 0 until cols)
        if (canEnter(grid[s[0]][s[1]]) && dist[s[0]][s[1]] == -1) {
            dist[s[0]][s[1]] = 0
            queue.addLast(intArrayOf(s[0], s[1]))
        }
    }
    val dirs = arrayOf(intArrayOf(1, 0), intArrayOf(-1, 0), intArrayOf(0, 1), intArrayOf(0, -1))
    while (queue.isNotEmpty()) {
        val cell = queue.removeFirst()
        val r = cell[0]; val c = cell[1]
        for (d in dirs) {
            val nr = r + d[0]; val nc = c + d[1]
            if (nr in 0 until rows && nc in 0 until cols &&
                dist[nr][nc] == -1 && canEnter(grid[nr][nc])) {
                dist[nr][nc] = dist[r][c] + 1
                queue.addLast(intArrayOf(nr, nc))
            }
        }
    }
    return dist
}
```

⏱️ **O(rows · cols)**.

### DFS recursive and iterative

🎯 **Use when:** reachability, connected components, path existence. The iterative form
avoids stack overflow on deep graphs.

```kotlin
fun dfsRecursive(adj: Array<MutableList<Int>>, u: Int, visited: BooleanArray) {
    visited[u] = true
    for (v in adj[u]) if (!visited[v]) dfsRecursive(adj, v, visited)
}

fun dfsIterative(adj: Array<MutableList<Int>>, source: Int, visited: BooleanArray) {
    val stack = ArrayDeque<Int>()
    stack.addLast(source)
    while (stack.isNotEmpty()) {
        val u = stack.removeLast()
        if (visited[u]) continue          // may be queued more than once
        visited[u] = true
        for (v in adj[u]) if (!visited[v]) stack.addLast(v)
    }
}
```

⏱️ **O(V + E)**.

### Grid traversal

🎯 **Use when:** the graph *is* a grid. The direction-array trick keeps the code short; the
5-element array `[-1, 0, 1, 0, -1]` yields the four `(dr, dc)` pairs from consecutive slots.

```kotlin
val dirs4 = arrayOf(intArrayOf(-1, 0), intArrayOf(1, 0), intArrayOf(0, -1), intArrayOf(0, 1))
val dirs8 = arrayOf(
    intArrayOf(-1, -1), intArrayOf(-1, 0), intArrayOf(-1, 1),
    intArrayOf(0, -1),                     intArrayOf(0, 1),
    intArrayOf(1, -1),  intArrayOf(1, 0),  intArrayOf(1, 1)
)

// Count islands by flooding each unvisited land cell.
fun numIslands(grid: Array<CharArray>): Int {
    if (grid.isEmpty() || grid[0].isEmpty()) return 0
    val rows = grid.size; val cols = grid[0].size
    require(grid.all { it.size == cols }) { "grid must be rectangular" }
    var count = 0
    fun flood(r: Int, c: Int) {
        if (r !in 0 until rows || c !in 0 until cols || grid[r][c] != '1') return
        grid[r][c] = '0'                   // mark visited in place
        for (d in dirs4) flood(r + d[0], c + d[1])
    }
    for (r in 0 until rows) for (c in 0 until cols) if (grid[r][c] == '1') { flood(r, c); count++ }
    return count
}
```

⏱️ **O(rows · cols)**.

### Topological sort with Kahn

🎯 **Use when:** order a DAG by dependencies, or **detect a cycle** (fewer than n nodes
emerge). BFS on in-degrees.

```kotlin
// Returns a valid order, or an empty array if the graph has a cycle.
fun topoSortKahn(n: Int, adj: Array<MutableList<Int>>): IntArray {
    val indeg = IntArray(n)
    for (u in 0 until n) for (v in adj[u]) indeg[v]++
    val queue = ArrayDeque<Int>()
    for (u in 0 until n) if (indeg[u] == 0) queue.addLast(u)
    val order = IntArray(n)
    var idx = 0
    while (queue.isNotEmpty()) {
        val u = queue.removeFirst()
        order[idx++] = u
        for (v in adj[u]) if (--indeg[v] == 0) queue.addLast(v)
    }
    return if (idx == n) order else IntArray(0)   // idx < n => cycle
}
```

⏱️ **O(V + E)**.

### Topological sort with DFS

🎯 **Use when:** you prefer recursion; the order is the **reverse of finish times**.

```kotlin
fun topoSortDfs(n: Int, adj: Array<MutableList<Int>>): IntArray {
    val visited = BooleanArray(n)
    val order = IntArray(n)
    var idx = n - 1
    fun dfs(u: Int) {
        visited[u] = true
        for (v in adj[u]) if (!visited[v]) dfs(v)
        order[idx--] = u                 // place on finish, filling from the back
    }
    for (u in 0 until n) if (!visited[u]) dfs(u)
    return order                         // assumes the graph is a DAG
}
```

⏱️ **O(V + E)**.

### Cycle detection in a directed graph

🎯 **Use when:** you only need yes/no for a directed cycle. Three colours: 0 unvisited,
1 on the current path, 2 done. A back-edge to a **1** node is a cycle.

```kotlin
fun hasCycleDirected(n: Int, adj: Array<MutableList<Int>>): Boolean {
    val color = IntArray(n)              // 0 = white, 1 = grey (in stack), 2 = black
    fun dfs(u: Int): Boolean {
        color[u] = 1
        for (v in adj[u]) {
            if (color[v] == 1) return true
            if (color[v] == 0 && dfs(v)) return true
        }
        color[u] = 2
        return false
    }
    for (u in 0 until n) if (color[u] == 0 && dfs(u)) return true
    return false
}
```

⏱️ **O(V + E)**.

### Cycle detection in an undirected graph

🎯 **Use when:** undirected cycle test. Any visited neighbour that is **not the parent** is
a cycle (assumes a simple graph, no parallel edges).

```kotlin
fun hasCycleUndirected(n: Int, adj: Array<MutableList<Int>>): Boolean {
    val visited = BooleanArray(n)
    fun dfs(u: Int, parent: Int): Boolean {
        visited[u] = true
        for (v in adj[u]) {
            if (!visited[v]) { if (dfs(v, u)) return true }
            else if (v != parent) return true
        }
        return false
    }
    for (u in 0 until n) if (!visited[u] && dfs(u, -1)) return true
    return false
}
```

⏱️ **O(V + E)**. (Union-Find, [§10](#10-union-find), also detects this as edges are added.)

### Dijkstra

🎯 **Use when:** shortest paths with **non-negative** weights. Lazy deletion (skip stale
heap entries) avoids needing decrease-key.

```kotlin
import java.util.PriorityQueue

// adj[u] holds edges as intArrayOf(v, w). Returns distances (Long.MAX_VALUE = unreachable).
fun dijkstra(n: Int, adj: Array<MutableList<IntArray>>, source: Int): LongArray {
    val dist = LongArray(n) { Long.MAX_VALUE }
    dist[source] = 0
    val pq = PriorityQueue<LongArray>(compareBy { it[0] })   // (distance, node)
    pq.offer(longArrayOf(0, source.toLong()))
    while (pq.isNotEmpty()) {
        val top = pq.poll()
        val d = top[0]; val u = top[1].toInt()
        if (d > dist[u]) continue                            // stale entry
        for (e in adj[u]) {
            val v = e[0]; val w = e[1].toLong()
            if (dist[u] + w < dist[v]) {
                dist[v] = dist[u] + w
                pq.offer(longArrayOf(dist[v], v.toLong()))
            }
        }
    }
    return dist
}
```

⏱️ **O((V + E) log V)** time. Lazy deletion can retain stale entries, so auxiliary space
is **O(V + E)** in the worst case.

### 0-1 BFS

🎯 **Use when:** edge weights are only **0 or 1**. A deque replaces the heap: push 0-edges to
the front, 1-edges to the back. O(V + E) instead of O(E log V).

```kotlin
fun zeroOneBfs(n: Int, adj: Array<MutableList<IntArray>>, source: Int): IntArray {
    val dist = IntArray(n) { Int.MAX_VALUE }
    dist[source] = 0
    val dq = ArrayDeque<Int>()
    dq.addFirst(source)
    while (dq.isNotEmpty()) {
        val u = dq.removeFirst()
        for (e in adj[u]) {
            val v = e[0]; val w = e[1]        // w is 0 or 1
            if (dist[u] + w < dist[v]) {
                dist[v] = dist[u] + w
                if (w == 0) dq.addFirst(v) else dq.addLast(v)
            }
        }
    }
    return dist
}
```

⏱️ **O(V + E)**.

### Bellman-Ford

🎯 **Use when:** weights may be **negative**; also detects a reachable negative cycle. Relax
all edges V−1 times.

```kotlin
// edges: intArrayOf(u, v, w). Returns null if a negative cycle is reachable from source.
fun bellmanFord(n: Int, edges: Array<IntArray>, source: Int): LongArray? {
    val dist = LongArray(n) { Long.MAX_VALUE }
    dist[source] = 0
    repeat(n - 1) {
        for (e in edges) {
            val u = e[0]; val v = e[1]; val w = e[2]
            if (dist[u] != Long.MAX_VALUE && dist[u] + w < dist[v]) dist[v] = dist[u] + w
        }
    }
    for (e in edges) {                        // one more pass detects improvement
        val u = e[0]; val v = e[1]; val w = e[2]
        if (dist[u] != Long.MAX_VALUE && dist[u] + w < dist[v]) return null
    }
    return dist
}
```

⏱️ **O(V · E)**.

### Floyd-Warshall

🎯 **Use when:** **all-pairs** shortest paths and n is small (≤ ~500). `dist` starts with 0
on the diagonal, edge weights off it, `Long.MAX_VALUE` elsewhere.

```kotlin
fun floydWarshall(dist: Array<LongArray>) {
    val n = dist.size
    for (k in 0 until n)
        for (i in 0 until n)
            for (j in 0 until n)
                if (dist[i][k] != Long.MAX_VALUE && dist[k][j] != Long.MAX_VALUE &&
                    dist[i][k] + dist[k][j] < dist[i][j]) {
                    dist[i][j] = dist[i][k] + dist[k][j]
                }
}
```

⏱️ **O(V³)**.

### Kruskal

🎯 **Use when:** **minimum spanning tree** via sorted edges + Union-Find (see [§10](#10-union-find)).

```kotlin
// edges: intArrayOf(u, v, w). Returns the total MST weight; rejects disconnected graphs.
fun kruskal(n: Int, edges: Array<IntArray>): Long {
    require(n > 0) { "MST requires at least one vertex" }
    edges.sortBy { it[2] }                    // by weight ascending
    val dsu = UnionFind(n)
    var total = 0L
    var used = 0
    for (e in edges) {
        if (dsu.union(e[0], e[1])) {          // union returns true if it merged
            total += e[2]
            if (++used == n - 1) break
        }
    }
    require(used == n - 1) { "graph is disconnected" }
    return total
}
```

⏱️ **O(E log E)**.

### Prim

🎯 **Use when:** MST from an adjacency list, especially for a **sparse** graph; grow the
tree via a heap. For a dense adjacency matrix, the simple O(V²) Prim variant is often better.

```kotlin
import java.util.PriorityQueue

fun prim(n: Int, adj: Array<MutableList<IntArray>>): Long {
    require(n > 0) { "MST requires at least one vertex" }
    val visited = BooleanArray(n)
    val pq = PriorityQueue<IntArray>(compareBy { it[1] })  // (node, edgeWeight)
    pq.offer(intArrayOf(0, 0))
    var total = 0L
    var count = 0
    while (pq.isNotEmpty() && count < n) {
        val top = pq.poll()
        val u = top[0]; val w = top[1]
        if (visited[u]) continue
        visited[u] = true
        total += w
        count++
        for (e in adj[u]) if (!visited[e[0]]) pq.offer(intArrayOf(e[0], e[1]))
    }
    require(count == n) { "graph is disconnected" }
    return total
}
```

⏱️ **O((V + E) log V)** with an adjacency list and binary heap.

### Bipartite check

🎯 **Use when:** can the graph be **2-coloured** — bipartite matching feasibility, "is this a
valid two-team split". Colour with BFS; a same-colour edge fails.

```kotlin
fun isBipartite(n: Int, adj: Array<MutableList<Int>>): Boolean {
    val color = IntArray(n) { -1 }
    val queue = ArrayDeque<Int>()
    for (start in 0 until n) {
        if (color[start] != -1) continue
        color[start] = 0
        queue.addLast(start)
        while (queue.isNotEmpty()) {
            val u = queue.removeFirst()
            for (v in adj[u]) {
                if (color[v] == -1) { color[v] = color[u] xor 1; queue.addLast(v) }
                else if (color[v] == color[u]) return false
            }
        }
    }
    return true
}
```

⏱️ **O(V + E)**.

---

## 10. Union-Find

> 📖 Explained in [20 · Advanced Data Structures](20-advanced-data-structures.md).
> Near-constant-time "are these connected?" and "merge these two sets". Path compression
> plus union by size gives the inverse-Ackermann bound.

### Union-Find with path compression and union by size

🎯 **Use when:** dynamic connectivity, Kruskal's MST, counting components, cycle detection
as edges arrive, account-merging.

```kotlin
class UnionFind(n: Int) {
    private val parent = IntArray(n) { it }
    private val size = IntArray(n) { 1 }
    var components = n
        private set

    fun find(x: Int): Int {
        var root = x
        while (parent[root] != root) root = parent[root]
        var cur = x
        while (parent[cur] != root) {        // path compression: point everyone at root
            val next = parent[cur]
            parent[cur] = root
            cur = next
        }
        return root
    }

    // Returns true if x and y were in different sets (a merge happened).
    fun union(x: Int, y: Int): Boolean {
        val rx = find(x)
        val ry = find(y)
        if (rx == ry) return false
        if (size[rx] < size[ry]) {           // attach smaller under larger
            parent[rx] = ry; size[ry] += size[rx]
        } else {
            parent[ry] = rx; size[rx] += size[ry]
        }
        components--
        return true
    }

    fun connected(x: Int, y: Int): Boolean = find(x) == find(y)
}
```

⏱️ **O(α(n))** amortised per operation — effectively constant.

---

## 11. Backtracking

> 📖 Explained in [15 · Recursion and Backtracking](15-recursion-and-backtracking.md). One
> shape underlies subsets, permutations, combinations, and constraint puzzles: **choose →
> recurse → un-choose**.

### The universal template

🎯 **Use when:** choices form a search tree and invalid partial states can be rejected.
Adapt `state`, `choices`, `valid`, and the completion test; preserve choose–recurse–undo.
Time is output/search-tree dependent, and recursion depth is the number of decisions.

```kotlin
// Pseudocode shape shared by every backtracker below.
// fun backtrack(state) {
//     if (isComplete(state)) { results.add(snapshot(state)); return }
//     for (choice in choices(state)) {
//         if (!valid(choice)) continue
//         apply(choice)            // choose
//         backtrack(state)         // recurse
//         undo(choice)             // un-choose (restore exactly what apply changed)
//     }
// }
```

> 🐛 **The bug that fails more submissions than any other:** `results.add(path)` adds the
> *live* list. Every result then aliases the same object, which is empty once recursion
> unwinds. Always snapshot: `results.add(ArrayList(path))`.

### Subsets

🎯 **Use when:** enumerate the power set (2ⁿ subsets).

```kotlin
fun subsets(nums: IntArray): List<List<Int>> {
    val res = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    fun backtrack(start: Int) {
        res.add(ArrayList(path))                 // snapshot, not the live list
        for (i in start until nums.size) {
            path.add(nums[i])
            backtrack(i + 1)
            path.removeAt(path.size - 1)
        }
    }
    backtrack(0)
    return res
}
```

⏱️ **O(n · 2ⁿ)**.

### Permutations

🎯 **Use when:** all orderings (n! of them). A `used` array tracks what is already placed.

```kotlin
fun permutations(nums: IntArray): List<List<Int>> {
    val res = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    val used = BooleanArray(nums.size)
    fun backtrack() {
        if (path.size == nums.size) { res.add(ArrayList(path)); return }
        for (i in nums.indices) {
            if (used[i]) continue
            used[i] = true; path.add(nums[i])
            backtrack()
            path.removeAt(path.size - 1); used[i] = false
        }
    }
    backtrack()
    return res
}
```

⏱️ **O(n · n!)**.

### Combinations

🎯 **Use when:** choose k of n (order-insensitive). The loop bound prunes branches that can
no longer reach size k.

```kotlin
fun combinations(n: Int, k: Int): List<List<Int>> {
    require(n >= 0 && k in 0..n) { "need n >= 0 and k in 0..n" }
    val res = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    fun backtrack(start: Int) {
        if (path.size == k) { res.add(ArrayList(path)); return }
        // need (k - path.size) more; stop where not enough remain
        for (i in start..n - (k - path.size) + 1) {
            path.add(i)
            backtrack(i + 1)
            path.removeAt(path.size - 1)
        }
    }
    backtrack(1)
    return res
}
```

⏱️ **O(k · C(n, k))**.

### Duplicate skipping

🎯 **Use when:** the input has duplicates and you must not emit duplicate results. **Sort
first**, then skip a value that equals its left neighbour *at the same depth*.

```kotlin
fun subsetsWithDup(nums: IntArray): List<List<Int>> {
    nums.sort()
    val res = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    fun backtrack(start: Int) {
        res.add(ArrayList(path))
        for (i in start until nums.size) {
            if (i > start && nums[i] == nums[i - 1]) continue   // skip sibling duplicate
            path.add(nums[i])
            backtrack(i + 1)
            path.removeAt(path.size - 1)
        }
    }
    backtrack(0)
    return res
}
```

⏱️ **O(n · 2ⁿ)** worst case.

### N-Queens

🎯 **Use when:** place n non-attacking queens; the archetypal constraint-propagation
puzzle. Track occupied columns and both diagonals as boolean arrays.

```kotlin
fun totalNQueens(n: Int): Int {
    var count = 0
    val cols = BooleanArray(n)
    val diag = BooleanArray(2 * n - 1)      // r + c
    val anti = BooleanArray(2 * n - 1)      // r - c + (n - 1)
    fun backtrack(r: Int) {
        if (r == n) { count++; return }
        for (c in 0 until n) {
            val d = r + c; val a = r - c + n - 1
            if (cols[c] || diag[d] || anti[a]) continue
            cols[c] = true; diag[d] = true; anti[a] = true
            backtrack(r + 1)
            cols[c] = false; diag[d] = false; anti[a] = false
        }
    }
    backtrack(0)
    return count
}
```

⏱️ **O(n!)** search-tree upper bound, heavily pruned; O(n) recursion/constraint space.

### Grid word search

🎯 **Use when:** find a path spelling a word in a grid. Mark the cell, recurse, restore.

```kotlin
fun wordSearch(board: Array<CharArray>, word: String): Boolean {
    if (word.isEmpty()) return true
    if (board.isEmpty() || board[0].isEmpty()) return false
    val rows = board.size; val cols = board[0].size
    require(board.all { it.size == cols }) { "board must be rectangular" }
    fun dfs(r: Int, c: Int, k: Int): Boolean {
        if (k == word.length) return true
        if (r !in 0 until rows || c !in 0 until cols || board[r][c] != word[k]) return false
        val tmp = board[r][c]
        board[r][c] = '#'                   // mark visited
        val found = dfs(r + 1, c, k + 1) || dfs(r - 1, c, k + 1) ||
                    dfs(r, c + 1, k + 1) || dfs(r, c - 1, k + 1)
        board[r][c] = tmp                   // restore
        return found
    }
    for (r in 0 until rows) for (c in 0 until cols) if (dfs(r, c, 0)) return true
    return false
}
```

⏱️ **O(rows · cols · 4ᴸ)** where L is the word length.

---

## 12. Dynamic programming

> 📖 Explained in [17 · Dynamic Programming](17-dynamic-programming.md). Two dialects of the
> same recurrence: **top-down** (memoised recursion — write the recurrence, cache it) and
> **bottom-up** (fill a table in dependency order). Start top-down to find the state, then
> convert if you need the constant factor or O(1) rolling space.

```mermaid
flowchart LR
    A["0/1 knapsack:<br/>iterate capacity DOWN"] --> B["each item used at most once"]
    C["Unbounded knapsack:<br/>iterate capacity UP"] --> D["item reusable any number of times"]
```

### Coin change: bottom-up (preferred)

🎯 **Use when:** you need the fewest positive-denomination coins for a non-negative amount.
A top-down version expresses the recurrence neatly, but its recursion depth can reach
`amount / minCoin` and overflow the JVM stack. Prefer this bottom-up copy-paste form.

```kotlin
// Fewest coins to make `amount`, or -1 if impossible.
fun coinChange(coins: IntArray, amount: Int): Int {
    require(amount >= 0) { "amount must be non-negative" }
    require(amount < Int.MAX_VALUE) { "amount is too large for an indexed DP table" }
    require(coins.all { it > 0 }) { "coin denominations must be positive" }
    val unreachable = Int.MAX_VALUE / 2
    val dp = IntArray(amount + 1) { unreachable }
    dp[0] = 0
    for (value in 1..amount) {
        for (c in coins) {
            if (c <= value) dp[value] = minOf(dp[value], dp[value - c] + 1)
        }
    }
    return if (dp[amount] == unreachable) -1 else dp[amount]
}
```

⏱️ **O(amount · coins)** time, O(amount) space.

### 1-D tabulation

🎯 **Use when:** each state depends only on the previous one or two — Fibonacci, climbing
stairs, house robber. Roll two variables instead of an array.

```kotlin
// Max non-adjacent sum (house robber) in O(1) space.
fun rob(nums: IntArray): Int {
    var prev = 0     // best up to i-2
    var cur = 0      // best up to i-1
    for (x in nums) {
        val next = maxOf(cur, prev + x)
        prev = cur
        cur = next
    }
    return cur
}
```

⏱️ **O(n)** time, **O(1)** space.

### Zero-one knapsack

🎯 **Use when:** pick a subset under a capacity, each item **once**. Iterate capacity
**descending** so each item is counted at most once in the 1-D table.

```kotlin
fun knapsack01(weights: IntArray, values: IntArray, capacity: Int): Int {
    val dp = IntArray(capacity + 1)
    for (i in weights.indices) {
        for (w in capacity downTo weights[i]) {          // DOWN — item used once
            dp[w] = maxOf(dp[w], dp[w - weights[i]] + values[i])
        }
    }
    return dp[capacity]
}
```

⏱️ **O(n · capacity)**.

### Unbounded knapsack

🎯 **Use when:** items are **reusable** — coin change (ways/fewest), rod cutting. Iterate
capacity **ascending** so an item can be reused within the same pass.

```kotlin
fun unboundedKnapsack(weights: IntArray, values: IntArray, capacity: Int): Int {
    val dp = IntArray(capacity + 1)
    for (i in weights.indices) {
        for (w in weights[i]..capacity) {                // UP — item reusable
            dp[w] = maxOf(dp[w], dp[w - weights[i]] + values[i])
        }
    }
    return dp[capacity]
}
```

⏱️ **O(n · capacity)**.

### Longest common subsequence

🎯 **Use when:** similarity of two sequences — diff tools, LCS, shortest common
supersequence.

```kotlin
fun lcs(a: String, b: String): Int {
    val n = a.length; val m = b.length
    val dp = Array(n + 1) { IntArray(m + 1) }
    for (i in 1..n)
        for (j in 1..m)
            dp[i][j] = if (a[i - 1] == b[j - 1]) dp[i - 1][j - 1] + 1
                       else maxOf(dp[i - 1][j], dp[i][j - 1])
    return dp[n][m]
}
```

⏱️ **O(n · m)**.

### Edit distance

🎯 **Use when:** minimum insert/delete/replace to turn one string into another — spell-check,
fuzzy match.

```kotlin
fun editDistance(a: String, b: String): Int {
    val n = a.length; val m = b.length
    val dp = Array(n + 1) { IntArray(m + 1) }
    for (i in 0..n) dp[i][0] = i          // delete all of a[0..i)
    for (j in 0..m) dp[0][j] = j          // insert all of b[0..j)
    for (i in 1..n)
        for (j in 1..m)
            dp[i][j] = if (a[i - 1] == b[j - 1]) dp[i - 1][j - 1]
                       else 1 + minOf(dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1])
    return dp[n][m]
}
```

⏱️ **O(n · m)**.

### Longest increasing subsequence

🎯 **Use when:** the O(n log n) LIS is needed — patience sorting. `tails[k]` is the smallest
possible tail of an increasing subsequence of length k+1; binary-search its slot.

```kotlin
fun lengthOfLIS(nums: IntArray): Int {
    val tails = ArrayList<Int>()
    for (x in nums) {
        var lo = 0
        var hi = tails.size
        while (lo < hi) {                 // lower bound of x within tails
            val mid = (lo + hi) ushr 1
            if (tails[mid] < x) lo = mid + 1 else hi = mid
        }
        if (lo == tails.size) tails.add(x) else tails[lo] = x
    }
    return tails.size
}
```

⏱️ **O(n log n)**. (Use `tails[mid] <= x` for the longest *non-decreasing* subsequence.)

### Interval DP

🎯 **Use when:** the answer over `[i, j]` combines answers of sub-intervals split at k —
matrix-chain, burst balloons, stone games. Fill by **increasing length**.

```kotlin
// Skeleton: dp[i][j] = best merge cost over interval [i, j]. Supply your own `cost`.
fun intervalDp(n: Int, cost: (Int, Int, Int) -> Int): Int {
    val dp = Array(n) { IntArray(n) }
    for (len in 2 until n) {
        for (i in 0 until n - len) {
            val j = i + len
            var best = Int.MAX_VALUE
            for (k in i + 1 until j) best = minOf(best, dp[i][k] + dp[k][j] + cost(i, k, j))
            dp[i][j] = best
        }
    }
    return dp[0][n - 1]
}
```

⏱️ **O(n³)** typical.

### Bitmask DP

🎯 **Use when:** n ≤ ~20 and state is a **set of used items** — travelling salesman,
assignment, Hamiltonian paths.

```kotlin
// Minimum-cost Hamiltonian cycle from node 0. dist is a full non-negative n x n matrix.
fun tsp(dist: Array<LongArray>): Long {
    val n = dist.size
    require(n in 1..20) { "need 1 <= n <= 20 for an Int bitmask and feasible memory" }
    require(dist.all { it.size == n }) { "dist must be square" }
    val inf = Long.MAX_VALUE / 4
    val maxEdge = dist.maxOf { row ->
        require(row.all { it >= 0 }) { "this template requires non-negative costs" }
        row.maxOrNull()!!
    }
    require(maxEdge <= (inf - 1) / n) { "path costs are too large for the safe INF bound" }
    if (n == 1) return 0L

    val stateCount = 1 shl n
    val dp = Array(stateCount) { LongArray(n) { inf } }
    dp[1][0] = 0L                          // only node 0 visited, sitting at 0
    for (mask in 1 until stateCount) {
        if ((mask and 1) == 0) continue      // must include the start
        for (u in 0 until n) {
            if ((mask and (1 shl u)) == 0 || dp[mask][u] == inf) continue
            for (v in 0 until n) {
                if ((mask and (1 shl v)) != 0) continue
                val nmask = mask or (1 shl v)
                val cand = dp[mask][u] + dist[u][v]
                if (cand < dp[nmask][v]) dp[nmask][v] = cand
            }
        }
    }
    val full = stateCount - 1
    var ans = inf
    for (u in 0 until n) ans = minOf(ans, dp[full][u] + dist[u][0])
    return ans
}
```

⏱️ **O(2ⁿ · n²)** time, **O(2ⁿ · n)** space.

### Digit DP

🎯 **Use when:** count numbers in `[0, N]` with a digit property — count digits, sum
constraints, "no consecutive equal digits". The `tight` flag marks the prefix that still
hugs N.

```kotlin
// Skeleton: counts numbers formed digit-by-digit. `digits` = N's digits, most significant
// first. Add your own per-digit constraint inside the loop.
fun digitDp(digits: IntArray): Long {
    val n = digits.size
    val memo = Array(n) { LongArray(2) { -1L } }   // memo[pos][tight]
    fun rec(pos: Int, tight: Boolean): Long {
        if (pos == n) return 1L
        val t = if (tight) 1 else 0
        if (!tight && memo[pos][t] != -1L) return memo[pos][t]
        val hi = if (tight) digits[pos] else 9
        var total = 0L
        for (d in 0..hi) {
            // enforce your constraint on digit d here
            total += rec(pos + 1, tight && d == hi)
        }
        if (!tight) memo[pos][t] = total
        return total
    }
    return rec(0, true)
}
```

⏱️ **O(digits · states · 10)**.

---

## 13. Trie

> 📖 Explained in [20 · Advanced Data Structures](20-advanced-data-structures.md). A tree
> keyed by characters (or bits). Prefix queries, autocomplete, and max-XOR all fall out of
> the same node structure.

### Prefix trie

🎯 **Use when:** insert/search whole words plus `startsWith` prefix queries — autocomplete,
word dictionaries, replacing many `String.startsWith` scans.

```kotlin
class Trie {
    private class Node {
        val next = arrayOfNulls<Node>(26)
        var isWord = false
    }
    private val root = Node()

    fun insert(word: String) {
        var cur = root
        for (ch in word) {
            val i = ch - 'a'
            if (cur.next[i] == null) cur.next[i] = Node()
            cur = cur.next[i]!!
        }
        cur.isWord = true
    }

    private fun find(prefix: String): Node? {
        var cur = root
        for (ch in prefix) {
            val i = ch - 'a'
            cur = cur.next[i] ?: return null
        }
        return cur
    }

    fun search(word: String): Boolean = find(word)?.isWord == true
    fun startsWith(prefix: String): Boolean = find(prefix) != null
}
```

⏱️ **O(L)** per operation for a word of length L; **O(alphabet · totalChars)** space.

### Binary trie for maximum XOR

🎯 **Use when:** maximise `a xor b` over a set of **non-negative `Int` values**, or answer
max-XOR queries. Bits 30 down to 0 avoid signed-bit ordering; greedily walk toward the
opposite bit.

```kotlin
class MaxXorTrie {
    private val next = ArrayList<IntArray>()        // next[node][bit] = child index or -1
    private var size = 0
    init { next.add(intArrayOf(-1, -1)) }           // node 0 is the root

    fun insert(value: Int) {
        require(value >= 0) { "this template accepts non-negative Int values only" }
        var node = 0
        for (b in 30 downTo 0) {
            val bit = (value shr b) and 1
            if (next[node][bit] == -1) {
                next.add(intArrayOf(-1, -1))
                next[node][bit] = next.size - 1
            }
            node = next[node][bit]
        }
        size++
    }

    // Largest XOR of `value` with any inserted number.
    fun maxXor(value: Int): Int {
        require(value >= 0) { "this template accepts non-negative Int values only" }
        require(size > 0) { "insert at least one value before querying" }
        var node = 0
        var result = 0
        for (b in 30 downTo 0) {
            val bit = (value shr b) and 1
            val want = bit xor 1                     // prefer the opposite bit
            if (next[node][want] != -1) {
                result = result or (1 shl b)
                node = next[node][want]
            } else {
                node = next[node][bit]
            }
        }
        return result
    }
}
```

⏱️ **O(bits)** per insert/query.

---

## 14. Range query structures

> 📖 Explained in [20 · Advanced Data Structures](20-advanced-data-structures.md). When you
> need range aggregates *and* updates faster than O(n) per query. Pick the lightest tool
> that covers your update pattern.

| Structure | Point update | Range update | Range query | Notes |
|---|---|---|---|---|
| **Fenwick (BIT)** | ✅ O(log n) | via trick | prefix sums | smallest constant, sums only |
| **Segment tree** | ✅ O(log n) | — | any associative op | most flexible |
| **Lazy segment tree** | ✅ | ✅ O(log n) | any op | range add / range assign |
| **Sparse table** | ❌ immutable | ❌ | idempotent (min/gcd) O(1) | build O(n log n) |

### Iterative segment tree (point update, range sum)

🎯 **Use when:** point updates with range-sum (or any associative merge) queries on a fixed
size. The half-open query range is `[l, r)`.

```kotlin
class SegmentTree(private val n: Int) {
    private val tree = LongArray(2 * n)

    fun build(a: IntArray) {
        for (i in 0 until n) tree[n + i] = a[i].toLong()
        for (i in n - 1 downTo 1) tree[i] = tree[2 * i] + tree[2 * i + 1]
    }

    fun update(index: Int, value: Int) {
        var i = index + n
        tree[i] = value.toLong()
        i /= 2
        while (i >= 1) { tree[i] = tree[2 * i] + tree[2 * i + 1]; i /= 2 }
    }

    fun query(l: Int, r: Int): Long {          // sum over [l, r)
        var lo = l + n; var hi = r + n
        var sum = 0L
        while (lo < hi) {
            if ((lo and 1) == 1) sum += tree[lo++]
            if ((hi and 1) == 1) sum += tree[--hi]
            lo /= 2; hi /= 2
        }
        return sum
    }
}
```

⏱️ **O(log n)** per update/query, **O(n)** space.

### Lazy segment tree (range add, range sum)

🎯 **Use when:** you must add a value to a whole range *and* query range sums. Deferred
"lazy" tags push down only when needed.

```kotlin
class LazySegmentTree(private val n: Int) {
    private val sum = LongArray(4 * n)
    private val lazy = LongArray(4 * n)

    private fun push(node: Int, len: Int) {
        if (lazy[node] != 0L) {
            val left = 2 * node; val right = 2 * node + 1
            val leftLen = len - len / 2       // left child covers the larger half
            val rightLen = len / 2
            sum[left] += lazy[node] * leftLen;  lazy[left] += lazy[node]
            sum[right] += lazy[node] * rightLen; lazy[right] += lazy[node]
            lazy[node] = 0
        }
    }

    // Call as update(1, 0, n - 1, ql, qr, value); range [ql, qr] inclusive.
    fun update(node: Int, lo: Int, hi: Int, ql: Int, qr: Int, value: Long) {
        if (qr < lo || hi < ql) return
        if (ql <= lo && hi <= qr) {
            sum[node] += value * (hi - lo + 1)
            lazy[node] += value
            return
        }
        push(node, hi - lo + 1)
        val mid = (lo + hi) ushr 1
        update(2 * node, lo, mid, ql, qr, value)
        update(2 * node + 1, mid + 1, hi, ql, qr, value)
        sum[node] = sum[2 * node] + sum[2 * node + 1]
    }

    // Call as query(1, 0, n - 1, ql, qr).
    fun query(node: Int, lo: Int, hi: Int, ql: Int, qr: Int): Long {
        if (qr < lo || hi < ql) return 0
        if (ql <= lo && hi <= qr) return sum[node]
        push(node, hi - lo + 1)
        val mid = (lo + hi) ushr 1
        return query(2 * node, lo, mid, ql, qr) + query(2 * node + 1, mid + 1, hi, ql, qr)
    }
}
```

⏱️ **O(log n)** per range update/query.

### Fenwick tree (binary indexed tree)

🎯 **Use when:** prefix sums with point updates and the smallest possible constant factor.
**1-indexed**; `x and (-x)` isolates the lowest set bit.

```kotlin
class Fenwick(private val n: Int) {
    init {
        require(n > 0) { "Fenwick size must be positive" }
    }

    private val tree = LongArray(n + 1)

    fun update(index: Int, delta: Long) {       // add delta at 1-based index
        require(index in 1..n) { "update index must be in 1..n" }
        var i = index
        while (i <= n) { tree[i] += delta; i += i and (-i) }
    }

    fun prefixSum(index: Int): Long {           // sum of [1, index]
        require(index in 0..n) { "prefix index must be in 0..n" }
        var i = index
        var sum = 0L
        while (i > 0) { sum += tree[i]; i -= i and (-i) }
        return sum
    }

    fun rangeSum(l: Int, r: Int): Long {
        require(l in 1..r && r <= n) { "range must satisfy 1 <= l <= r <= n" }
        return prefixSum(r) - prefixSum(l - 1)
    }
}
```

⏱️ **O(log n)** per update/query, **O(n)** space.

### Sparse table (immutable range minimum)

🎯 **Use when:** the array never changes and you need **O(1)** idempotent range queries
(min, max, gcd). Not for sums (overlap double-counts).

```kotlin
class SparseTable(a: IntArray) {
    private val n = a.size
    private val log = IntArray(n + 1)
    private val table: Array<IntArray>

    init {
        for (i in 2..n) log[i] = log[i / 2] + 1
        val k = log[n] + 1
        table = Array(k) { IntArray(n) }
        a.copyInto(table[0])
        for (j in 1 until k) {
            val span = 1 shl j
            for (i in 0..n - span) {
                table[j][i] = minOf(table[j - 1][i], table[j - 1][i + (1 shl (j - 1))])
            }
        }
    }

    fun queryMin(l: Int, r: Int): Int {          // min over [l, r] inclusive
        val j = log[r - l + 1]
        return minOf(table[j][l], table[j][r - (1 shl j) + 1])
    }
}
```

⏱️ Build **O(n log n)**, query **O(1)**.

---

## 15. String algorithms

> 📖 Explained in [04 · Arrays and Strings](04-arrays-and-strings.md). Linear-time pattern
> matching and palindrome structure — the algorithms interviewers love because the naive
> version is quadratic.

### KMP prefix function and search

🎯 **Use when:** find a pattern in text in **O(n + m)**, or compute the longest
border/period of a string. `pi[i]` is the length of the longest proper prefix of
`pattern[0..i]` that is also a suffix.

```kotlin
fun prefixFunction(pattern: String): IntArray {
    val pi = IntArray(pattern.length)
    for (i in 1 until pattern.length) {
        var j = pi[i - 1]
        while (j > 0 && pattern[i] != pattern[j]) j = pi[j - 1]
        if (pattern[i] == pattern[j]) j++
        pi[i] = j
    }
    return pi
}

// All start indices where pattern occurs in text.
fun kmpSearch(text: String, pattern: String): List<Int> {
    if (pattern.isEmpty()) return emptyList()
    val pi = prefixFunction(pattern)
    val result = ArrayList<Int>()
    var j = 0
    for (i in text.indices) {
        while (j > 0 && text[i] != pattern[j]) j = pi[j - 1]
        if (text[i] == pattern[j]) j++
        if (j == pattern.length) { result.add(i - j + 1); j = pi[j - 1] }
    }
    return result
}
```

⏱️ **O(n + m)**.

### Rabin-Karp rolling hash

🎯 **Use when:** average-case linear search, or comparing many substrings by hash. Always
verify a hash hit against the real characters to defeat collisions.

```kotlin
fun rabinKarp(text: String, pattern: String): List<Int> {
    val n = text.length; val m = pattern.length
    if (m == 0 || m > n) return emptyList()
    val base = 256L
    val mod = 1_000_000_007L
    var patHash = 0L; var winHash = 0L; var power = 1L
    for (i in 0 until m) {
        patHash = (patHash * base + pattern[i].code) % mod
        winHash = (winHash * base + text[i].code) % mod
        if (i < m - 1) power = power * base % mod       // base^(m-1)
    }
    val result = ArrayList<Int>()
    for (i in 0..n - m) {
        if (patHash == winHash && text.regionMatches(i, pattern, 0, m)) result.add(i)
        if (i < n - m) {
            winHash = (winHash - text[i].code * power % mod + mod) % mod
            winHash = (winHash * base + text[i + m].code) % mod
        }
    }
    return result
}
```

⏱️ **O(n + m)** average, **O(n · m)** worst case.

### Manacher (longest palindromic substring)

🎯 **Use when:** the O(n) longest-palindrome length is required. Interleave a separator so
even and odd palindromes share one code path. This version uses an `IntArray` separator
outside the `Char.code` range plus explicit bounds, so every input character is safe.

```kotlin
fun longestPalindrome(s: String): String {
    if (s.isEmpty()) return ""
    val transformed = IntArray(2 * s.length + 1) { i ->
        if (i % 2 == 0) -1 else s[i / 2].code
    }
    val p = IntArray(transformed.size)
    var center = 0; var right = 0
    for (i in transformed.indices) {
        val mirror = 2 * center - i
        if (i < right && mirror >= 0) p[i] = minOf(right - i, p[mirror])
        while (i - p[i] - 1 >= 0 && i + p[i] + 1 < transformed.size &&
            transformed[i - p[i] - 1] == transformed[i + p[i] + 1]) {
            p[i]++
        }
        if (i + p[i] > right) { center = i; right = i + p[i] }
    }
    var maxLen = 0; var centerIndex = 0
    for (i in p.indices) if (p[i] > maxLen) { maxLen = p[i]; centerIndex = i }
    val start = (centerIndex - maxLen) / 2
    return s.substring(start, start + maxLen)
}
```

⏱️ **O(n)**.

### Expand around centre

🎯 **Use when:** you just need palindrome counting or the longest one without memorising
Manacher — **O(n²)** but trivially correct. Expand for both odd and even centres.

```kotlin
fun countPalindromes(s: String): Int {
    var count = 0
    fun expand(l0: Int, r0: Int) {
        var l = l0; var r = r0
        while (l >= 0 && r < s.length && s[l] == s[r]) { count++; l--; r++ }
    }
    for (i in s.indices) {
        expand(i, i)        // odd-length centre
        expand(i, i + 1)    // even-length centre
    }
    return count
}
```

⏱️ **O(n²)** time, **O(1)** space.

---

## 16. Math

> 📖 Explained in [19 · Math and Number Theory](19-math-and-number-theory.md). The handful of
> numeric routines that show up again and again — keep them in muscle memory.

### GCD and LCM

🎯 **Use when:** simplify fractions, find periods, combine step sizes. `tailrec` makes the
Euclidean recursion a loop with no stack growth.

```kotlin
tailrec fun gcd(a: Long, b: Long): Long {
    require(a >= 0 && b >= 0) { "gcd inputs must be non-negative" }
    return if (b == 0L) a else gcd(b, a % b)
}

fun lcm(a: Long, b: Long): Long {
    require(a >= 0 && b >= 0) { "lcm inputs must be non-negative" }
    if (a == 0L || b == 0L) return 0L
    val scaled = a / gcd(a, b)             // divide before multiply
    require(scaled <= Long.MAX_VALUE / b) { "lcm overflows Long" }
    return scaled * b
}
```

⏱️ **O(log(min(a, b)))**.

### Fast exponentiation

🎯 **Use when:** compute `base^exp` (optionally mod m) in logarithmic time — modular powers,
matrix power. ⚠️ Keep the parentheses in `(e and 1L) == 1L`. Kotlin's infix `and` binds
*tighter* than `==` (the opposite of `&` in C/Java), but the explicit bit-test reads
unambiguously.

```kotlin
fun power(base: Long, exp: Long, mod: Long): Long {
    require(exp >= 0) { "exponent must be non-negative" }
    require(mod in 1..3_037_000_500L) {
        "mod must be positive and small enough for Long multiplication"
    }
    var result = 1L % mod
    var b = Math.floorMod(base, mod)
    var e = exp
    while (e > 0) {
        if ((e and 1L) == 1L) result = result * b % mod
        b = b * b % mod
        e = e shr 1
    }
    return result
}
```

⏱️ **O(log exp)**.

### Modular inverse (Fermat)

🎯 **Use when:** divide under a **prime** modulus — combinatorics mod p. Fermat's little
theorem gives `a⁻¹ ≡ a^(p-2) (mod p)`. The residue must be non-zero.

```kotlin
fun modInverse(a: Long, prime: Long): Long {
    require(prime > 1) { "prime modulus must be greater than 1" }
    val residue = Math.floorMod(a, prime)
    require(residue != 0L) { "zero has no modular inverse" }
    return power(residue, prime - 2, prime)       // caller guarantees prime is prime
}
```

⏱️ **O(log p)**.

### Sieve of Eratosthenes

🎯 **Use when:** every prime up to n, or smallest prime factors. Marking a `isComposite`
array is cache-friendly and simple.

```kotlin
fun sieve(n: Int): List<Int> {
    val isComposite = BooleanArray(n + 1)
    val primes = ArrayList<Int>()
    for (i in 2..n) {
        if (!isComposite[i]) {
            primes.add(i)
            var j = i.toLong() * i                       // start at i*i, avoid overflow
            while (j <= n) { isComposite[j.toInt()] = true; j += i }
        }
    }
    return primes
}
```

⏱️ **O(n log log n)**.

### nCr mod p

🎯 **Use when:** binomial coefficients under a prime modulus. Precompute factorials and
inverse factorials once, then each query is **O(1)**. This Fermat-based table requires
`0 <= maxN < mod`; queries require `0 <= n <= maxN`.

```kotlin
class Binomial(private val maxN: Int, private val mod: Long = 1_000_000_007L) {
    private val fact: LongArray
    private val invFact: LongArray

    init {
        require(maxN >= 0) { "maxN must be non-negative" }
        require(maxN < Int.MAX_VALUE) { "maxN is too large for an indexed table" }
        require(mod in 2..3_037_000_500L && maxN.toLong() < mod) {
            "need 0 <= maxN < prime modulus with safe Long multiplication"
        }
        fact = LongArray(maxN + 1)
        invFact = LongArray(maxN + 1)
        fact[0] = 1
        for (i in 1..maxN) fact[i] = fact[i - 1] * i % mod
        invFact[maxN] = modInverse(fact[maxN], mod)
        for (i in maxN downTo 1) invFact[i - 1] = invFact[i] * i % mod
    }

    fun nCr(n: Int, r: Int): Long {
        require(n in 0..maxN) { "n must be in 0..maxN" }
        if (r < 0 || r > n) return 0
        return fact[n] * invFact[r] % mod * invFact[n - r] % mod
    }
}
```

⏱️ **O(maxN)** precompute, **O(1)** per query.

### Fisher-Yates shuffle

🎯 **Use when:** an unbiased in-place shuffle. Swap each position with a random index at or
after it — every permutation is equally likely.

```kotlin
fun shuffle(a: IntArray) {
    val rng = java.util.Random()
    for (i in a.size - 1 downTo 1) {
        val j = rng.nextInt(i + 1)          // 0..i inclusive
        val tmp = a[i]; a[i] = a[j]; a[j] = tmp
    }
}
```

⏱️ **O(n)**.

---

## 17. Design templates

> 📖 Explained in [09 · Stacks and Queues](09-stacks-and-queues.md) and
> [05 · Hashing](05-hashing.md). "Design a data structure" questions reward a clean
> invariant: pick the two structures whose strengths cover every operation in O(1) or
> O(log n).

### LRU cache with LinkedHashMap

🎯 **Use when:** you want the shortest correct LRU in an interview. `accessOrder = true`
plus an overridden `removeEldestEntry` does all the bookkeeping.

```kotlin
class LRUCache(private val capacity: Int) {
    private val map = object : LinkedHashMap<Int, Int>(capacity, 0.75f, true) {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>): Boolean {
            return size > capacity          // evict once we exceed capacity
        }
    }
    fun get(key: Int): Int = map.getOrDefault(key, -1)
    fun put(key: Int, value: Int) { map[key] = value }
}
```

⏱️ **O(1)** per `get`/`put`.

### LRU cache from scratch

🎯 **Use when:** the interviewer bans the library shortcut. A hash map for lookup plus a
doubly linked list for recency; sentinel head/tail remove all null checks on the ends.

```kotlin
class LRUCacheManual(private val capacity: Int) {
    private class Node(val key: Int, var value: Int) {
        var prev: Node? = null
        var next: Node? = null
    }
    private val map = HashMap<Int, Node>()
    private val head = Node(0, 0)          // sentinel: most-recently-used side
    private val tail = Node(0, 0)          // sentinel: least-recently-used side
    init { head.next = tail; tail.prev = head }

    private fun remove(node: Node) {
        node.prev!!.next = node.next
        node.next!!.prev = node.prev
    }
    private fun addFront(node: Node) {
        node.next = head.next
        node.prev = head
        head.next!!.prev = node
        head.next = node
    }

    fun get(key: Int): Int {
        val node = map[key] ?: return -1
        remove(node); addFront(node)       // mark as most-recently-used
        return node.value
    }

    fun put(key: Int, value: Int) {
        map[key]?.let { remove(it) }
        val node = Node(key, value)
        map[key] = node
        addFront(node)
        if (map.size > capacity) {
            val lru = tail.prev!!          // real node before the tail sentinel
            remove(lru)
            map.remove(lru.key)
        }
    }
}
```

⏱️ **O(1)** per `get`/`put`.

### RandomizedSet

🎯 **Use when:** insert, remove, and `getRandom` must all be **O(1)**. An array gives random
access; a map from value to index lets removal swap the victim with the last element.

```kotlin
class RandomizedSet {
    private val values = ArrayList<Int>()
    private val index = HashMap<Int, Int>()    // value -> position in `values`
    private val rng = java.util.Random()

    fun insert(value: Int): Boolean {
        if (index.containsKey(value)) return false
        index[value] = values.size
        values.add(value)
        return true
    }

    fun remove(value: Int): Boolean {
        val pos = index[value] ?: return false
        val last = values.size - 1
        val lastVal = values[last]
        values[pos] = lastVal              // move last element into the hole
        index[lastVal] = pos
        values.removeAt(last)              // O(1): removing the tail
        index.remove(value)
        return true
    }

    fun getRandom(): Int = values[rng.nextInt(values.size)]
}
```

⏱️ **O(1)** average for every operation.

### Fast IO for contests

🎯 **Use when:** competitive judges with 10⁵–10⁶ tokens where `readLine()` per token or
`println` per line would TLE. A byte scanner treats every whitespace character alike, so a
token may appear on any physical line. Batch output and flush once.

```kotlin
import java.io.BufferedInputStream

private class FastScanner {
    private val input = BufferedInputStream(System.`in`)
    private val buffer = ByteArray(1 shl 16)
    private var length = 0
    private var pointer = 0

    private fun readByte(): Int {
        if (pointer >= length) {
            length = input.read(buffer)
            pointer = 0
            if (length <= 0) return -1
        }
        return buffer[pointer++].toInt()
    }

    fun nextLong(): Long {
        var c = readByte()
        while (c <= 32) {
            if (c == -1) throw NoSuchElementException("unexpected end of input")
            c = readByte()
        }
        var sign = 1
        if (c == '-'.code) { sign = -1; c = readByte() }
        require(c in '0'.code..'9'.code) { "expected an integer token" }
        var value = 0L
        while (c in '0'.code..'9'.code) {
            value = value * 10 + (c - '0'.code)
            c = readByte()
        }
        return if (sign == 1) value else -value
    }

    fun nextInt(): Int {
        val value = nextLong()
        require(value in Int.MIN_VALUE.toLong()..Int.MAX_VALUE.toLong())
        return value.toInt()
    }
}

fun main() {
    val fs = FastScanner()
    val sb = StringBuilder()

    val n = fs.nextInt()
    require(n >= 0)
    var sum = 0L
    repeat(n) { sum += fs.nextLong() }             // tokens may cross line boundaries

    sb.append(sum).append('\n')
    print(sb)                                       // single flush at the end
}
```

⏱️ Turns IO from the bottleneck back into **O(input size)**.

---

## 📚 References & further reading

**Canonical implementations**
- [CP-Algorithms](https://cp-algorithms.com/) — reference code for every structure here, with the edge cases spelled out.
- [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) — compact, correct templates to compare yours against (free PDF).
- [Sedgewick · Algorithms, 4th ed. booksite](https://algs4.cs.princeton.edu/home/) — clean, tested Java implementations mirroring these templates.
- [USACO Guide](https://usaco.guide/) — module-by-module implementations with problems to test them on.

**Kotlin specifics**
- [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/) — the deque API the stack/queue templates assume.
- [Kotlin · Collection ordering](https://kotlinlang.org/docs/collection-ordering.html) — comparators for the sorting and heap templates.

**Verify against a judge**
- [CSES Problem Set](https://cses.fi/problemset/) — paste a template, solve the matching problem, confirm it is correct.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [25 · The Kotlin Interview Toolkit](25-kotlin-toolkit.md) | [README](README.md) | [27 · Cheatsheet](27-cheatsheet.md) |
