# 26 · Copy-Paste Templates

> Interviews are timed. When you have recognised the pattern, you should not be
> *inventing* the code — you should be *recalling* it. This chapter is a single file of
> correct, minimal, commented Kotlin templates: memorise the shape, and in the room you
> only spend brain-cycles on the parts that are actually specific to the problem. Every
> template has a one-line **use when**, a **complexity**, and a link to the chapter that
> explains *why* it works.

> 🧠 **Reframe:** A template is **not a substitute for understanding**—it is a
> pre-verified skeleton that frees your working memory during the interview. Once you
> prove the invariant in Step 4 of [CLEAR](02-problem-solving-framework.md), having the
> loop bounds and data-structure calls in muscle memory prevents off-by-one bugs.

**Where this fits:** Use after studying the "Why it works" section of each technique chapter (`04`–`20`) and the API rules in [25 · The Kotlin Interview Toolkit](25-kotlin-toolkit.md). Pair with [27 · Cheatsheet](27-cheatsheet.md) for final pre-interview review.

**In this chapter:**
[How to use this file](#how-to-use-this-file) ·
[Question decoder](#question-decoding-card) ·
[Adapting templates](#how-to-adapt-any-template) ·
[Worked adaptation](#worked-adaptation-first-and-last-occurrence) ·
[Template index](#template-index) ·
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
[Dynamic programming (DP)](#12-dynamic-programming) ·
[Trie](#13-trie) ·
[Range queries](#14-range-query-structures) ·
[Strings](#15-string-algorithms) ·
[Math](#16-math) ·
[Design](#17-design-templates) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## How to use this file

**Paste one Kotlin fence at a time:** each includes its imports, helpers and node types.
When combining fences, keep only one copy of repeated declarations; omit node types
supplied by the judge. The commented backtracking outline is explicitly pseudocode.
Read the linked teaching chapter first; range and return conventions are stated locally.
Unless stated otherwise, indices must be valid and arithmetic must fit the return type.

A few conventions used throughout:

| Convention | Choice made here | Why |
|---|---|---|
| Deque / stack / queue | `kotlin.collections.ArrayDeque` (`addLast` / `removeLast` / `removeFirst`) | One import-free type for all three; see [25 · Kotlin Toolkit](25-kotlin-toolkit.md). |
| Heap | `java.util.PriorityQueue` | Standard JVM heap; min-heap by default. |
| Mid-point | `low + (high - low) / 2` for array indices | For signed answer ranges, widen the whole expression to `Long`, as in [07](07-binary-search.md). |
| Range in binary search | half-open `[low, high)` for bounds | Makes `lowerBound` / `upperBound` symmetric. |
| List node payload | `value` | LeetCode names it `` `val` `` (a Kotlin keyword — you must backtick it). |
| Sentinel (reserved marker) for "no answer" | `-1`, or a value outside the valid domain | Never reuse `0` if `0` is a legal answer. |

Kotlin's `until` excludes the end; `..` includes it; `downTo` descends. `?:` supplies a
fallback and `!!` asserts non-null. Bitwise operations use named functions such as
`and`, `xor` and `shl`, not C-style symbols.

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
    decodeProblem["Decode given, asked,<br/>output and constraints"] --> sortedInput{"Sorted input or<br/>monotonic answer?"}
    sortedInput -->|Yes| binarySearch["Binary search - section 1"]
    sortedInput -->|No| contiguousInput{"Contiguous window<br/>or paired indices?"}
    contiguousInput -->|Yes| twoPointers["Two pointers or window - section 2"]
    contiguousInput -->|No| graphInput{"Graph or grid?"}
    graphInput -->|Yes| traversal["Breadth-first search (BFS),<br/>depth-first search (DFS), Dijkstra - section 9"]
    graphInput -->|No| overlappingStates{"Optimal substructure<br/>with overlap?"}
    overlappingStates -->|Yes| dynamicProgramming["Dynamic programming - section 12"]
    overlappingStates -->|No| enumerateChoices{"Try all valid<br/>configurations?"}
    enumerateChoices -->|Yes| backtracking["Backtracking - section 11"]
    enumerateChoices -->|No| otherApproach["Greedy, math, or a design structure"]
    binarySearch --> verifyInvariant["State the invariant;<br/>trace a boundary case"]
    twoPointers --> verifyInvariant
    traversal --> verifyInvariant
    dynamicProgramming --> verifyInvariant
    backtracking --> verifyInvariant
    otherApproach --> verifyInvariant
```

### How to adapt any template

1. **Confirm every precondition.** Sorted input, positive window values, non-negative edge
   weights, monotonic feasibility, and directed acyclic graph (DAG) guarantees matter.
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
| `low`, `high` in a lower/upper bound | The boundary remains in `[low, high]`; indices before `low` fail the boundary test and indices at/after `high` satisfy it. |
| `left`, `right` in a valid window | After shrinking, `[left, right]` satisfies the window rule; discarded starts cannot improve the answer under the stated guarantees. |
| `left`, `right` in opposite-end pointers | All pairs removed from consideration are provably too small, too large, or dominated. |
| `queue`, `visited`, `distances` in BFS | Every enqueued node is already marked; first discovery has minimum edge count in an unweighted graph. |
| monotonic `stack` / `deque` | Stored indices remain ordered by position and value; dominated candidates are removed permanently. |
| `path`, `used`, constraint sets | They describe exactly the current recursion prefix; every `apply` has one matching `undo`. |
| `minimumCosts[state]` / `cachedCounts[state]` | The value has one precise meaning and depends only on already-solved or strictly smaller states. |
| bounded heap of size `count` | The heap contains the best `count` candidates seen so far; its root is the first candidate to replace. |

**Similar shapes that are not interchangeable:**

| Need | Choose | Not the neighbour because… |
|---|---|---|
| Any exact match | classic binary search | It may return any duplicate, not the first/last boundary. |
| First `>= target` / insertion point | lower bound | Upper bound skips values equal to `target`. |
| First `> target` / duplicate count endpoint | upper bound | Lower bound stops on the first equal value. |
| Minimum/maximum feasible numeric answer | binary search on answer | There may be no searched array; the predicate must be monotone. |
| Pair in sorted data | opposite-end pointers | A hash map is better when order is absent and extra O(n) space is allowed. |
| Longest/shortest positive-sum contiguous range | variable window | With negative values, shrinking is not monotone; consider prefix sums/deque/hash map. |
| Unweighted shortest path | BFS | Dijkstra adds a heap without improving correctness or complexity. |
| Non-negative weighted shortest path | Dijkstra | BFS minimises edge count, not total weight. |
| Static idempotent query (min/max/gcd) | sparse table | Fenwick/segment trees pay for updates you do not need; prefix sum requires an invertible operation. |
| Static invertible query (sum/xor) | prefix sum | Sparse table uses O(n log n) space where O(n) prefix differences suffice; Fenwick/segment trees pay for updates you do not need. |
| Point updates plus prefix/range sums | Fenwick tree | Segment tree is more general but larger and easier to mis-adapt. |
| Each item used once | 0/1 knapsack, capacity downward | Upward iteration reuses the same item in the current row. |
| Item reusable | unbounded knapsack, capacity upward | Downward iteration prevents reuse. |

### Worked adaptation: first and last occurrence

- **Paraphrased prompt:** Given a sorted `IntArray` that may contain duplicates, return the
  inclusive first and last indices of a requested value. Return `[-1, -1]` when absent.
- **Sample contract:** `numbers = [1, 2, 2, 2, 5]`, `target = 2` → `[1, 3]`;
  `target = 4` → `[-1, -1]`.
- **Extracted clues:** sorted input; duplicate boundaries; output is an index pair; `n` may be
  large enough to require O(log n); absence needs an explicit sentinel.
- **Alternatives:** a linear scan is O(n); classic binary search is O(log n) for one match but
  walking left/right can degrade to O(n). Two boundary searches stay O(log n).

🎯 **Use when:** both duplicate boundaries are needed; see [07](07-binary-search.md).

```kotlin
fun firstAndLast(numbers: IntArray, target: Int): IntArray {
    val first = lowerBound(numbers, target)
    if (first == numbers.size || numbers[first] != target) return intArrayOf(-1, -1)
    val afterLast = upperBound(numbers, target)
    return intArrayOf(first, afterLast - 1)
}

private fun lowerBound(numbers: IntArray, target: Int): Int {
    var low = 0
    var high = numbers.size
    while (low < high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] < target) low = middle + 1 else high = middle
    }
    return low
}

private fun upperBound(numbers: IntArray, target: Int): Int {
    var low = 0
    var high = numbers.size
    while (low < high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] <= target) low = middle + 1 else high = middle
    }
    return low
}
```

**Step-by-step use:**

1. Keep `lowerBound` and `upperBound` unchanged because their half-open invariants match the
   needed boundaries.
2. Adapt only the output contract: validate `first`, then convert the exclusive
   `afterLast` boundary to an inclusive index.
3. On `[1, 2, 2, 2, 5]`, lower bound narrows to `1`; upper bound narrows to `4`; return
   `[1, 3]`.
4. For target `4`, lower bound is `4`, but `numbers[4] != 4`, so return the absent sentinel.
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
| 7 | [Trees](#7-trees) | [Node](#tree-node) · [DFS](#recursive-dfs-traversals) · [Iterative inorder](#iterative-inorder) · [BFS](#level-order-bfs) · [Morris](#morris-inorder) · [Lowest common ancestor (LCA)](#lowest-common-ancestor) · [Serialise](#serialize-and-deserialize) | [11 · Trees & binary search trees (BST)](11-trees-and-bst.md) |
| 8 | [Heaps](#8-heaps) | [Top-k](#top-k-with-a-heap) · [Median](#two-heap-running-median) · [K-way merge](#k-way-merge) | [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) |
| 9 | [Graphs](#9-graphs) | [Adjacency list](#build-an-adjacency-list) · [BFS path](#bfs-shortest-path) · [Multi-source](#multi-source-bfs) · [DFS](#dfs-recursive-and-iterative) · [Grid](#grid-traversal) · [Topo Kahn](#topological-sort-with-kahn) · [Topo DFS](#topological-sort-with-dfs) · [Cycle directed](#cycle-detection-in-a-directed-graph) · [Cycle undirected](#cycle-detection-in-an-undirected-graph) · [Dijkstra](#dijkstra) · [0-1 BFS](#0-1-bfs) · [Bellman-Ford](#bellman-ford) · [Floyd-Warshall](#floyd-warshall) · [Kruskal](#kruskal) · [Prim](#prim) · [Bipartite](#bipartite-check) | [13 · Fundamentals](13-graphs-fundamentals.md) · [14 · Advanced](14-graphs-advanced.md) |
| 10 | [Union-Find](#10-union-find) | [Path compression + union by size](#union-find-with-path-compression-and-union-by-size) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| 11 | [Backtracking](#11-backtracking) | [Universal](#the-universal-template) · [Subsets](#subsets) · [Permutations](#permutations) · [Combinations](#combinations) · [Dedup](#duplicate-skipping) · [N-Queens](#n-queens) · [Word search](#grid-word-search) | [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) |
| 12 | [Dynamic programming](#12-dynamic-programming) | [Coin change](#coin-change-bottom-up-preferred) · [1-D](#1-d-tabulation) · [0/1 knapsack](#zero-one-knapsack) · [Unbounded](#unbounded-knapsack) · [Longest common subsequence (LCS)](#longest-common-subsequence) · [Edit distance](#edit-distance) · [Longest increasing subsequence (LIS)](#longest-increasing-subsequence) · [Interval](#interval-dp) · [Bitmask](#bitmask-dp) · [Digit](#digit-dp) | [17 · Dynamic Programming](17-dynamic-programming.md) |
| 13 | [Trie](#13-trie) | [Prefix trie](#prefix-trie) · [Binary trie](#binary-trie-for-maximum-xor) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| 14 | [Range queries](#14-range-query-structures) | [Segment tree](#iterative-segment-tree-point-update-range-sum) · [Lazy segment tree](#lazy-segment-tree-range-add-range-sum) · [Fenwick](#fenwick-tree-binary-indexed-tree) · [Sparse table](#sparse-table-immutable-range-minimum) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
| 15 | [Strings](#15-string-algorithms) | [Knuth–Morris–Pratt (KMP)](#kmp-prefix-function-and-search) · [Rabin-Karp](#rabin-karp-rolling-hash) · [Manacher](#manacher-longest-palindromic-substring) · [Expand around centre](#expand-around-centre) | [04 · Arrays & Strings](04-arrays-and-strings.md) · [20 · Advanced Structures](20-advanced-data-structures.md) |
| 16 | [Math](#16-math) | [Greatest common divisor (GCD) / least common multiple (LCM)](#gcd-and-lcm) · [Fast power](#fast-exponentiation) · [Modular inverse](#modular-inverse-fermat) · [Sieve](#sieve-of-eratosthenes) · [nCr mod p](#ncr-mod-p) · [Shuffle](#fisher-yates-shuffle) | [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md) |
| 17 | [Design](#17-design-templates) | [Least recently used (LRU) cache](#lru-cache-with-linkedhashmap) · [LRU (from scratch)](#lru-cache-from-scratch) · [RandomizedSet](#randomizedset) · [Fast input/output (IO)](#fast-io-for-contests) | [05 · Hashing](05-hashing.md) · [09 · Stacks & Queues](09-stacks-and-queues.md) · [20 · Advanced Structures](20-advanced-data-structures.md) · [24 · Competitive Programming](24-competitive-programming.md) |

## 1. Binary search

> 📖 Explained in [07 · Binary Search](07-binary-search.md). The whole family rests on one
> idea: maintain an invariant about which side the answer is on, and shrink the range
> until it is a single point.

### Classic binary search

🎯 **Use when:** the array is sorted and you want the exact index of `target`.

```kotlin
// Returns an index of `target`, or -1 if absent.
fun binarySearch(numbers: IntArray, target: Int): Int {
    var low = 0
    var high = numbers.size - 1
    while (low <= high) {                 // closed range [low, high]
        val middle = low + (high - low) / 2
        when {
            numbers[middle] == target -> return middle
            numbers[middle] < target  -> low = middle + 1
            else             -> high = middle - 1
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
// First index with numbers[index] >= target; returns numbers.size if all are smaller.
fun lowerBound(numbers: IntArray, target: Int): Int {
    var low = 0
    var high = numbers.size                    // half-open [low, high)
    while (low < high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] < target) low = middle + 1 else high = middle
    }
    return low
}
```

⏱️ **O(log n)**. `java.util.Arrays.binarySearch` exists but returns a *negative encoded*
insertion point on a miss — rolling your own `lowerBound` is less error-prone.

### Upper bound

🎯 **Use when:** you want the **first index whose value is > target**. `upperBound - lowerBound`
is the count of elements equal to `target`.

```kotlin
// First index with numbers[index] > target.
fun upperBound(numbers: IntArray, target: Int): Int {
    var low = 0
    var high = numbers.size
    while (low < high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] <= target) low = middle + 1 else high = middle
    }
    return low
}
```

⏱️ **O(log n)**.

### Binary search on the answer

🎯 **Use when:** the answer is a number in a range, and there is a **monotonic predicate**
`feasible(value)` that is false for small values and true for large ones. You are
searching for the boundary, not indexing an array. Classic: "minimum capacity", "smallest
divisor", "minimum days".

```kotlin
// Smallest value in [low, high] with feasible(value) == true. Requires monotonic feasibility
// (false ... false true ... true) and feasible(high) == true.
fun minimumFeasibleValue(lowerBound: Int, upperBound: Int, feasible: (Int) -> Boolean): Int {
    require(lowerBound <= upperBound && feasible(upperBound)) {
        "need a non-empty range with a feasible upper bound"
    }
    var low = lowerBound
    var high = upperBound
    while (low < high) {
        val middle = (low.toLong() + (high.toLong() - low.toLong()) / 2L).toInt()
        if (feasible(middle)) high = middle else low = middle + 1
    }
    return low
}
```

⏱️ **O(log(range) · cost of `feasible`)**.

```mermaid
flowchart LR
    orderedValues["value increasing ->"] --> predicateValues["false false false TRUE true true"]
    predicateValues --> boundaryResult["binary search returns the first TRUE"]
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
fun twoSumSorted(numbers: IntArray, target: Long): IntArray {
    var left = 0
    var right = numbers.size - 1
    while (left < right) {
        val sum = numbers[left].toLong() + numbers[right].toLong()
        when {
            sum == target -> return intArrayOf(left, right)
            sum < target  -> left++
            else          -> right--
        }
    }
    return intArrayOf(-1, -1)
}
```

⏱️ **O(n)**.

### Same direction (in-place filter)

🎯 **Use when:** a slow write-pointer trails a fast read-pointer — remove-duplicates,
move-zeroes, remove-element. Everything before `writeIndex` is the finished answer.

```kotlin
// Compacts a sorted array in place; returns the new logical length.
fun removeDuplicates(numbers: IntArray): Int {
    if (numbers.isEmpty()) return 0
    var writeIndex = 0
    for (readIndex in 1 until numbers.size) {
        if (numbers[readIndex] != numbers[writeIndex]) {
            writeIndex++
            numbers[writeIndex] = numbers[readIndex]
        }
    }
    return writeIndex + 1
}
```

⏱️ **O(n)**.

### Fixed sliding window

🎯 **Use when:** the window has a **known fixed `windowSize`** — maximum sum of that many consecutive
elements, averages, fixed-length anagrams.

```kotlin
// Max sum of any windowSize consecutive elements.
fun maximumWindowSum(numbers: IntArray, windowSize: Int): Long {
    require(windowSize in 1..numbers.size) { "windowSize must be in 1..numbers.size" }
    var sum = 0L
    for (index in 0 until windowSize) sum += numbers[index]
    var bestSum = sum
    for (index in windowSize until numbers.size) {
        sum += numbers[index].toLong() - numbers[index - windowSize].toLong()
        bestSum = maxOf(bestSum, sum)
    }
    return bestSum
}
```

⏱️ **O(n)**.

### Variable sliding window

🎯 **Use when:** the window **grows and shrinks** to stay valid — longest substring
without repeats, minimum window substring, longest with at-most-k of something.

```kotlin
// Length of the longest substring with all distinct characters.
fun longestUniqueSubstring(text: String): Int {
    val lastSeen = HashMap<Char, Int>()
    var left = 0
    var bestLength = 0
    for (right in text.indices) {
        val previousIndex = lastSeen[text[right]]
        // Jump left past the repeat.
        if (previousIndex != null && previousIndex >= left) left = previousIndex + 1
        lastSeen[text[right]] = right
        bestLength = maxOf(bestLength, right - left + 1)
    }
    return bestLength
}
```

⏱️ **O(n)**.

### At most k to exactly k

🎯 **Use when:** "**exactly k**" is hard but "**at most k**" is an easy sliding window.
Then `exactly(k) = atMost(k) - atMost(k - 1)`. Classic: subarrays with exactly K distinct.

```kotlin
fun countSubarraysWithDistinctCount(numbers: IntArray, distinctCount: Int): Long {
    if (distinctCount <= 0) return 0L
    return countSubarraysWithAtMostDistinctCount(numbers, distinctCount) -
        countSubarraysWithAtMostDistinctCount(numbers, distinctCount - 1)
}

private fun countSubarraysWithAtMostDistinctCount(numbers: IntArray, distinctCount: Int): Long {
    val frequencies = HashMap<Int, Int>()
    var left = 0
    var count = 0L
    for (right in numbers.indices) {
        frequencies[numbers[right]] = (frequencies[numbers[right]] ?: 0) + 1
        while (frequencies.size > distinctCount) {                 // too many distinct: shrink
            val remaining = frequencies[numbers[left]]!! - 1
            if (remaining == 0) frequencies.remove(numbers[left])
            else frequencies[numbers[left]] = remaining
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

> 📖 Explained in [04 · Arrays and Strings](04-arrays-and-strings.md). Trade O(n) memory
> for O(1) range queries after an O(n) precompute.

### 1-D prefix sum

🎯 **Use when:** many range-sum queries on a static array. Use `LongArray` to dodge
overflow.

```kotlin
class PrefixSum(numbers: IntArray) {
    private val prefixSums = LongArray(numbers.size + 1)
    init {
        for (index in numbers.indices) prefixSums[index + 1] = prefixSums[index] + numbers[index]
    }
    // Inclusive sum of numbers[left..right].
    fun query(left: Int, right: Int): Long = prefixSums[right + 1] - prefixSums[left]
}
```

⏱️ Build **O(n)**, query **O(1)**.

### 2-D prefix sum

🎯 **Use when:** many rectangle-sum queries on a static matrix (inclusion–exclusion).

```kotlin
class PrefixSum2D(matrix: Array<IntArray>) {
    private val rowCount = matrix.size
    private val columnCount = if (rowCount == 0) 0 else matrix[0].size
    private val prefixSums = Array(rowCount + 1) { LongArray(columnCount + 1) }
    init {
        require(matrix.all { it.size == columnCount }) { "matrix must be rectangular" }
        for (row in 0 until rowCount)
            for (column in 0 until columnCount)
                prefixSums[row + 1][column + 1] = matrix[row][column] +
                    prefixSums[row][column + 1] + prefixSums[row + 1][column] -
                    prefixSums[row][column]
    }
    // Inclusive rectangle from (rowStart, columnStart) to (rowEnd, columnEnd).
    fun query(rowStart: Int, columnStart: Int, rowEnd: Int, columnEnd: Int): Long =
        prefixSums[rowEnd + 1][columnEnd + 1] - prefixSums[rowStart][columnEnd + 1] -
            prefixSums[rowEnd + 1][columnStart] + prefixSums[rowStart][columnStart]
}
```

⏱️ Build **O(m·n)**, query **O(1)**.

### Difference array

🎯 **Use when:** many **range updates** ("add value to [left, right]"), then one final
read — booking calendars, range increments.

```kotlin
class DifferenceArray(size: Int) {
    private val differences = LongArray(size + 1)
    // Add `value` to every index in [left, right].
    fun update(left: Int, right: Int, value: Long) {
        differences[left] += value
        differences[right + 1] -= value
    }
    // Materialise the final array with a prefix scan.
    fun build(): LongArray {
        val result = LongArray(differences.size - 1)
        var running = 0L
        for (index in result.indices) {
            running += differences[index]
            result[index] = running
        }
        return result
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
// Next STRICTLY greater element to the RIGHT. nextGreaterIndices[index] = that index, or -1.
fun nextGreaterRight(numbers: IntArray): IntArray {
    val size = numbers.size
    val nextGreaterIndices = IntArray(size) { -1 }
    val stack = ArrayDeque<Int>()          // indices; values are non-increasing
    for (index in 0 until size) {
        while (stack.isNotEmpty() && numbers[stack.last()] < numbers[index]) {
            nextGreaterIndices[stack.removeLast()] = index // answer for the popped index
        }
        stack.addLast(index)
    }
    return nextGreaterIndices
}
```

All four directions come from two switches — **iteration direction** and **comparison**:

| I want, for each index… | Iterate | Pop while | Answer is |
|---|---|---|---|
| Next greater to the **right** | left → right | `numbers[stack.last()] < numbers[index]` | set when popped: `index` |
| Next smaller to the **right** | left → right | `numbers[stack.last()] > numbers[index]` | set when popped: `index` |
| Previous greater to the **left** | left → right | `numbers[stack.last()] <= numbers[index]` | `if (stack.isEmpty()) -1 else stack.last()` before pushing |
| Previous smaller to the **left** | left → right | `numbers[stack.last()] >= numbers[index]` | `if (stack.isEmpty()) -1 else stack.last()` before pushing |

> For *next* neighbours (answer set when popped), `<` / `>` gives **strict** and `<=` / `>=`
> gives **non-strict**. For *previous* neighbours (answer read before pushing), it is the
> reverse: pop with `<=` / `>=` for strict. Getting this wrong is the #1 monotonic-stack bug.

⏱️ **O(n)** — each index is pushed and popped once.

### Monotonic deque for sliding window maximum

🎯 **Use when:** you need the **max (or min) of every `windowSize` window** in O(n). The deque
holds indices whose values are decreasing; the front is always the window max.

```kotlin
// Maximum of every window of length windowSize.
fun slidingWindowMaximums(numbers: IntArray, windowSize: Int): IntArray {
    require(windowSize in 1..numbers.size) { "windowSize must be in 1..numbers.size" }
    val size = numbers.size
    val result = IntArray(size - windowSize + 1)
    val deque = ArrayDeque<Int>()          // indices; values decrease front -> back
    for (index in 0 until size) {
        if (deque.isNotEmpty() && deque.first() == index - windowSize) deque.removeFirst()
        while (deque.isNotEmpty() && numbers[deque.last()] <= numbers[index]) deque.removeLast()
        deque.addLast(index)
        if (index >= windowSize - 1) result[index - windowSize + 1] = numbers[deque.first()]
    }
    return result
}
```

⏱️ **O(n)**. For window **minimum**, flip to `numbers[deque.last()] >= numbers[index]`.

---

## 5. Sorting toolkit

> 📖 Explained in [08 · Sorting and Intervals](08-sorting-and-intervals.md).

### Custom comparators

🎯 **Use when:** you sort by a key, multiple keys, or a custom order. ⚠️ `IntArray` has **no**
comparator sort — box to `Array<Int>`/`List<Int>`, or (usually) sort `Array<IntArray>`
rows instead.

```kotlin
data class Interval(val start: Int, val end: Int)

fun comparatorExamples(items: MutableList<Interval>, rows: Array<IntArray>) {
    items.sortBy { it.start }                                    // ascending by key
    items.sortByDescending { it.end }                           // descending by key
    items.sortWith(compareBy<Interval> { it.start }             // multi-key:
        .thenByDescending { it.end })                           //   start asc, end desc
    rows.sortBy { it[0] }                                        // sort rows by column 0
    rows.sortWith(compareBy({ it[0] }, { it[1] }))              // by col 0, then col 1
}
```

⏱️ **O(n log n)**.

### Dutch national flag

🎯 **Use when:** partition into **three** groups in one pass — sort-colors (0/1/2),
partition around a pivot value.

```kotlin
// Sorts an array of 0s, 1s and 2s in place, one pass.
fun sortColors(numbers: IntArray) {
    var low = 0
    var middle = 0
    var high = numbers.size - 1
    while (middle <= high) {
        when (numbers[middle]) {
            0 -> { swap(numbers, low, middle); low++; middle++ }
            1 -> middle++
            else -> { swap(numbers, middle, high); high-- } // recheck the swapped-in value
        }
    }
}

private fun swap(numbers: IntArray, firstIndex: Int, secondIndex: Int) {
    val saved = numbers[firstIndex];
    numbers[firstIndex] = numbers[secondIndex];
    numbers[secondIndex] = saved
}
```

⏱️ **O(n)** time, O(1) space.

### Quickselect

🎯 **Use when:** you need the **k-th smallest/largest** value (not the full sort) — median,
top-k by value. Random pivots give expected O(n); three-way partitioning handles duplicates.
Like [08](08-sorting-and-intervals.md)'s `findKthLargest`, it groups equal values;
here `rank` is the 1-based **smallest** rank, and `swap` is included.

```kotlin
import java.util.Random

private val random = Random()

// rank is 1-based. Rearranges `numbers` and returns the rank-th smallest value.
fun quickselect(numbers: IntArray, rank: Int): Int {
    require(rank in 1..numbers.size) { "need non-empty input and rank in 1..numbers.size" }
    var low = 0
    var high = numbers.size - 1
    val target = rank - 1
    while (low < high) {
        val pivot = numbers[low + random.nextInt(high - low + 1)]
        var less = low
        var scan = low
        var greater = high
        while (scan <= greater) {
            when {
                numbers[scan] < pivot -> { swap(numbers, less, scan); less++; scan++ }
                numbers[scan] > pivot -> { swap(numbers, scan, greater); greater-- }
                else -> scan++
            }
        }
        when {
            target < less -> high = less - 1
            target > greater -> low = greater + 1
            else -> return numbers[target]
        }
    }
    return numbers[low]
}

private fun swap(numbers: IntArray, firstIndex: Int, secondIndex: Int) {
    val saved = numbers[firstIndex];
    numbers[firstIndex] = numbers[secondIndex];
    numbers[secondIndex] = saved
}
```

⏱️ **O(n)** average, **O(n²)** worst (mitigated by the random pivot).

### Merge sort with inversion count

🎯 **Use when:** you need **inversions** (`leftIndex < rightIndex` but
`numbers[leftIndex] > numbers[rightIndex]`) — "count smaller after self", array-sortedness.

```kotlin
fun countInversions(numbers: IntArray): Long {
    val buffer = IntArray(numbers.size)
    return sortAndCount(numbers, buffer, 0, numbers.size - 1)
}

private fun sortAndCount(numbers: IntArray, buffer: IntArray, low: Int, high: Int): Long {
    if (low >= high) return 0
    val middle = low + (high - low) / 2
    var inversions = sortAndCount(numbers, buffer, low, middle) +
        sortAndCount(numbers, buffer, middle + 1, high)
    var leftIndex = low; var rightIndex = middle + 1; var writeIndex = low
    while (leftIndex <= middle && rightIndex <= high) {
        if (numbers[leftIndex] <= numbers[rightIndex]) {
            buffer[writeIndex++] = numbers[leftIndex++]
        } else {
            // numbers[leftIndex..middle] are all > numbers[rightIndex].
            inversions += middle - leftIndex + 1
            buffer[writeIndex++] = numbers[rightIndex++]
        }
    }
    while (leftIndex <= middle) buffer[writeIndex++] = numbers[leftIndex++]
    while (rightIndex <= high) buffer[writeIndex++] = numbers[rightIndex++]
    for (index in low..high) numbers[index] = buffer[index]
    return inversions
}
```

⏱️ **O(n log n)** time, O(n) space.

---

## 6. Linked lists

> 📖 Explained in [10 · Linked Lists](10-linked-lists.md). Two tricks defuse almost every
> linked-list problem: a **dummy head** (so the real head is never a special case) and
> **fast/slow pointers**.

### Node and dummy head

🎯 **Use when:** constructing a list. Match the judge's node fields and constructor; keep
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
class ListNode(var value: Int) {
    var next: ListNode? = null
}

fun buildWithDummy(values: IntArray): ListNode? {
    val dummy = ListNode(0)
    var tail = dummy
    for (value in values) {
        val node = ListNode(value)
        tail.next = node
        tail = node
    }
    return dummy.next          // the real head
}
```

⏱️ Build **O(n)** time and O(n) output space; O(1) auxiliary space.

### Reverse a linked list

🎯 **Use when:** reverse the whole list or a sublist; also the core of palindrome and
k-group problems.

```kotlin
class ListNode(var value: Int) {
    var next: ListNode? = null
}

fun reverseList(head: ListNode?): ListNode? {
    var previous: ListNode? = null
    var current = head
    while (current != null) {
        val next = current.next    // smart-cast: current is non-null inside the loop
        current.next = previous
        previous = current
        current = next
    }
    return previous
}
```

⏱️ **O(n)** time, O(1) space.

### Fast and slow pointers

🎯 **Use when:** find the **middle**, detect a **cycle** (Floyd), or find a cycle's start.

```kotlin
class ListNode(var value: Int) {
    var next: ListNode? = null
}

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
class ListNode(var value: Int) {
    var next: ListNode? = null
}

fun mergeTwoLists(first: ListNode?, second: ListNode?): ListNode? {
    val dummy = ListNode(0)
    var tail = dummy
    var left = first
    var right = second
    while (left != null && right != null) {           // both smart-cast to non-null
        if (left.value <= right.value) { tail.next = left; left = left.next }
        else                          { tail.next = right; right = right.next }
        tail = tail.next!!
    }
    tail.next = left ?: right                          // attach the remaining tail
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

🎯 **Use when:** representing a binary tree. Add parent or metadata fields only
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
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}

fun preorder(root: TreeNode?, output: MutableList<Int>) {
    if (root == null) return
    output.add(root.value)                // visit BEFORE children
    preorder(root.left, output)
    preorder(root.right, output)
}
// inorder:  left,  visit, right   -> sorted order for a BST
// postorder: left, right, visit   -> children finished before parent
```

⏱️ **O(n)** time, **O(h)** stack (h = height).

### Iterative inorder

🎯 **Use when:** recursion depth is a worry, or an interviewer asks for the explicit stack.

```kotlin
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}

fun inorderIterative(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    var current = root
    while (current != null || stack.isNotEmpty()) {
        while (current != null) { stack.addLast(current); current = current.left }  // go left
        current = stack.removeLast()
        result.add(current.value)
        current = current.right                                             // then right
    }
    return result
}
```

⏱️ **O(n)** time, **O(h)** auxiliary space, plus O(n) output.

### Level-order BFS

🎯 **Use when:** you need results **by depth** — level averages, right-side view, zig-zag,
minimum depth.

```kotlin
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}

fun levelOrder(root: TreeNode?): List<List<Int>> {
    val result = ArrayList<List<Int>>()
    if (root == null) return result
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
        result.add(level)
    }
    return result
}
```

⏱️ **O(n)** time, **O(width)** auxiliary space, plus O(n) output.

### Morris inorder

🎯 **Use when:** you must traverse in **O(1) extra space**. Temporarily threads each node
to its inorder predecessor, then unthreads it.

```kotlin
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}

fun morrisInorder(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
    var current = root
    while (current != null) {
        val left = current.left
        if (left == null) {
            result.add(current.value)
            current = current.right
        } else {
            var predecessor: TreeNode = left
            while (predecessor.right != null && predecessor.right !== current)
                predecessor = predecessor.right!!
            if (predecessor.right == null) {
                predecessor.right = current          // thread and descend left
                current = current.left
            } else {
                predecessor.right = null         // unthread, visit, go right
                result.add(current.value)
                current = current.right
            }
        }
    }
    return result
}
```

⏱️ **O(n)** time, **O(1)** auxiliary space, plus O(n) output.

### Lowest common ancestor

🎯 **Use when:** both targets occur in a general binary tree; find their shared ancestor.

```kotlin
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}

fun lowestCommonAncestor(root: TreeNode?, nodeA: TreeNode, nodeB: TreeNode): TreeNode? {
    if (root == null || root === nodeA || root === nodeB) return root
    val left = lowestCommonAncestor(root.left, nodeA, nodeB)
    val right = lowestCommonAncestor(root.right, nodeA, nodeB)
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
class TreeNode(var value: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}

class Codec {
    fun serialize(root: TreeNode?): String {
        val builder = StringBuilder()
        fun traverse(node: TreeNode?) {
            if (node == null) { builder.append("#,"); return }
            builder.append(node.value).append(',')
            traverse(node.left)
            traverse(node.right)
        }
        traverse(root)
        return builder.toString()
    }

    fun deserialize(data: String): TreeNode? {
        val tokens = data.split(',')
        var tokenIndex = 0
        fun build(): TreeNode? {
            val token = tokens[tokenIndex++]
            if (token == "#" || token.isEmpty()) return null
            val node = TreeNode(token.toInt())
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
> `compareBy<Type>` builds a comparator with an explicit element type.
> Destructuring `val (weight, node)` reads the first two array entries in that order.

### Top-k with a heap

🎯 **Use when:** k largest/smallest/most-frequent out of n, with **k ≪ n**. Keep a heap of
size k; it costs O(n log k) instead of O(n log n).

```kotlin
import java.util.PriorityQueue

// The count largest values in descending order.
// Keep at most count values in the MIN-heap: the smallest kept is evicted first.
fun largestValues(numbers: IntArray, count: Int): List<Int> {
    require(count in 1..numbers.size) { "count must be in 1..numbers.size" }
    val heap = PriorityQueue<Int>()        // min-heap
    for (value in numbers) {
        heap.offer(value)
        if (heap.size > count) heap.poll()     // drop the smallest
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
    private val low = PriorityQueue<Int>(compareByDescending<Int> { it }) // lower half
    private val high = PriorityQueue<Int>()                           // min-heap, upper half

    fun addNumber(number: Int) {
        low.offer(number)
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

// Merge the sorted arrays into one sorted array.
fun mergeSortedArrays(lists: List<IntArray>): IntArray {
    val heap = PriorityQueue<IntArray>(compareBy<IntArray> { it[0] })
    var total = 0
    for (listIndex in lists.indices) {
        if (lists[listIndex].isNotEmpty())
            heap.offer(intArrayOf(lists[listIndex][0], listIndex, 0))
        total += lists[listIndex].size
    }
    val result = IntArray(total)
    var writeIndex = 0
    while (heap.isNotEmpty()) {
        val top = heap.poll()
        val value = top[0]; val listIndex = top[1]; val elementIndex = top[2]
        result[writeIndex++] = value
        if (elementIndex + 1 < lists[listIndex].size) {
            heap.offer(intArrayOf(lists[listIndex][elementIndex + 1], listIndex, elementIndex + 1))
        }
    }
    return result
}
```

⏱️ **O(N log k)** where N is the total element count.

---

## 9. Graphs

> 📖 Explained in [13 · Graphs Fundamentals](13-graphs-fundamentals.md) and
> [14 · Graphs Advanced](14-graphs-advanced.md). Pick the traversal by the edge model:

```mermaid
flowchart TD
    graphQuestion["Shortest path or connectivity?"] --> edgeWeights{"Edge weights?"}
    edgeWeights -->|"Unweighted / 0-1 weights"| unweightedTraversal["BFS or 0-1 BFS"]
    edgeWeights -->|Non-negative| nonNegativeTraversal["Dijkstra"]
    edgeWeights -->|Negatives allowed| negativeTraversal["Bellman-Ford"]
    graphQuestion --> allPairsQuestion{"All pairs, small n?"}
    allPairsQuestion -->|Yes| allPairsAlgorithm["Floyd-Warshall"]
    graphQuestion --> connectivityQuestion{"Connectivity or minimum<br/>spanning tree (MST)?"}
    connectivityQuestion -->|Connectivity| connectivityAlgorithms["Union-Find or DFS"]
    connectivityQuestion -->|Minimum spanning tree| spanningTreeAlgorithms["Kruskal or Prim"]
```

### Build an adjacency list

🎯 **Use when:** the input is an edge list. This is the first line of most graph solutions.

```kotlin
fun buildAdjacencyList(
    vertexCount: Int, edges: Array<IntArray>, directed: Boolean
): Array<MutableList<Int>> {
    val adjacency = Array(vertexCount) { mutableListOf<Int>() }
    for (edge in edges) {
        adjacency[edge[0]].add(edge[1])
        if (!directed) adjacency[edge[1]].add(edge[0])
    }
    return adjacency
}
```

⏱️ **O(V + E)** space.

### BFS shortest path

🎯 **Use when:** fewest **edges** in an unweighted graph. A `distances` entry of `-1` marks unvisited.

```kotlin
fun breadthFirstDistances(adjacency: Array<MutableList<Int>>, source: Int): IntArray {
    val distances = IntArray(adjacency.size) { -1 }
    val queue = ArrayDeque<Int>()
    distances[source] = 0
    queue.addLast(source)
    while (queue.isNotEmpty()) {
        val node = queue.removeFirst()
        for (neighbour in adjacency[node]) if (distances[neighbour] == -1) {
            distances[neighbour] = distances[node] + 1
            queue.addLast(neighbour)
        }
    }
    return distances
}
```

⏱️ **O(V + E)**.

### Multi-source BFS

🎯 **Use when:** distance from the **nearest** of many sources — rotting oranges,
walls-and-gates, nearest 0. Seed the queue with **all** sources at distance 0 and supply the
cell rule; the BFS must not silently walk through blocked cells.

```kotlin
fun multiSourceBreadthFirstSearch(
    grid: Array<IntArray>,
    sources: List<IntArray>,
    canEnter: (cellValue: Int) -> Boolean
): Array<IntArray> {
    require(grid.isNotEmpty() && grid[0].isNotEmpty()) { "grid must be non-empty" }
    val rowCount = grid.size
    val columnCount = grid[0].size
    require(grid.all { it.size == columnCount }) { "grid must be rectangular" }
    val distances = Array(rowCount) { IntArray(columnCount) { -1 } }
    val queue = ArrayDeque<IntArray>()
    for (source in sources) {
        require(source.size >= 2 && source[0] in 0 until rowCount &&
            source[1] in 0 until columnCount)
        if (canEnter(grid[source[0]][source[1]]) && distances[source[0]][source[1]] == -1) {
            distances[source[0]][source[1]] = 0
            queue.addLast(intArrayOf(source[0], source[1]))
        }
    }
    val directions = arrayOf(
        intArrayOf(1, 0), intArrayOf(-1, 0), intArrayOf(0, 1), intArrayOf(0, -1)
    )
    while (queue.isNotEmpty()) {
        val cell = queue.removeFirst()
        val row = cell[0]; val column = cell[1]
        for (direction in directions) {
            val nextRow = row + direction[0]; val nextColumn = column + direction[1]
            if (nextRow in 0 until rowCount && nextColumn in 0 until columnCount &&
                distances[nextRow][nextColumn] == -1 && canEnter(grid[nextRow][nextColumn])) {
                distances[nextRow][nextColumn] = distances[row][column] + 1
                queue.addLast(intArrayOf(nextRow, nextColumn))
            }
        }
    }
    return distances
}
```

⏱️ **O(rows · cols)**.

### DFS recursive and iterative

🎯 **Use when:** reachability, connected components, path existence. The iterative form
avoids stack overflow on deep graphs.

```kotlin
fun depthFirstRecursive(adjacency: Array<MutableList<Int>>, node: Int, visited: BooleanArray) {
    visited[node] = true
    for (neighbour in adjacency[node]) {
        if (!visited[neighbour]) depthFirstRecursive(adjacency, neighbour, visited)
    }
}

fun depthFirstIterative(adjacency: Array<MutableList<Int>>, source: Int, visited: BooleanArray) {
    val stack = ArrayDeque<Int>()
    stack.addLast(source)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()
        if (visited[node]) continue          // may be queued more than once
        visited[node] = true
        for (neighbour in adjacency[node]) if (!visited[neighbour]) stack.addLast(neighbour)
    }
}
```

⏱️ **O(V + E)**.

### Grid traversal

🎯 **Use when:** the graph *is* a grid. Direction arrays give `(row change, column change)`
pairs: `cardinalDirections` for edge-sharing cells, `allDirections` when diagonals also count.

```kotlin
val cardinalDirections = arrayOf(
    intArrayOf(-1, 0), intArrayOf(1, 0), intArrayOf(0, -1), intArrayOf(0, 1)
)
val allDirections = arrayOf(
    intArrayOf(-1, -1), intArrayOf(-1, 0), intArrayOf(-1, 1),
    intArrayOf(0, -1),                     intArrayOf(0, 1),
    intArrayOf(1, -1),  intArrayOf(1, 0),  intArrayOf(1, 1)
)

// Count islands by flooding each unvisited land cell.
fun countIslands(grid: Array<CharArray>): Int {
    if (grid.isEmpty() || grid[0].isEmpty()) return 0
    val rowCount = grid.size; val columnCount = grid[0].size
    require(grid.all { it.size == columnCount }) { "grid must be rectangular" }
    var count = 0
    fun flood(row: Int, column: Int) {
        if (row !in 0 until rowCount || column !in 0 until columnCount ||
            grid[row][column] != '1') return
        grid[row][column] = '0'                   // mark visited in place
        for (direction in cardinalDirections) flood(row + direction[0], column + direction[1])
    }
    for (row in 0 until rowCount) for (column in 0 until columnCount) {
        if (grid[row][column] == '1') { flood(row, column); count++ }
    }
    return count
}
```

⏱️ **O(rows · cols)**.

### Topological sort with Kahn

🎯 **Use when:** order a DAG by dependencies, or **detect a cycle** (fewer than n nodes
emerge). BFS on in-degrees.

```kotlin
// Returns a valid order, or an empty array if the graph has a cycle.
fun topologicalSortKahn(vertexCount: Int, adjacency: Array<MutableList<Int>>): IntArray {
    val indegree = IntArray(vertexCount)
    for (node in 0 until vertexCount) for (neighbour in adjacency[node]) indegree[neighbour]++
    val queue = ArrayDeque<Int>()
    for (node in 0 until vertexCount) if (indegree[node] == 0) queue.addLast(node)
    val order = IntArray(vertexCount)
    var writeIndex = 0
    while (queue.isNotEmpty()) {
        val node = queue.removeFirst()
        order[writeIndex++] = node
        for (neighbour in adjacency[node]) if (--indegree[neighbour] == 0) queue.addLast(neighbour)
    }
    // writeIndex < vertexCount means there is a cycle.
    return if (writeIndex == vertexCount) order else IntArray(0)
}
```

⏱️ **O(V + E)**.

### Topological sort with DFS

🎯 **Use when:** the graph is guaranteed acyclic and you prefer recursion; reverse finish times.

```kotlin
fun topologicalSortDepthFirst(vertexCount: Int, adjacency: Array<MutableList<Int>>): IntArray {
    val visited = BooleanArray(vertexCount)
    val order = IntArray(vertexCount)
    var writeIndex = vertexCount - 1
    fun visit(node: Int) {
        visited[node] = true
        for (neighbour in adjacency[node]) if (!visited[neighbour]) visit(neighbour)
        order[writeIndex--] = node                 // place on finish, filling from the back
    }
    for (node in 0 until vertexCount) if (!visited[node]) visit(node)
    return order                         // assumes the graph is a DAG
}
```

⏱️ **O(V + E)**.

### Cycle detection in a directed graph

🎯 **Use when:** you only need yes/no for a directed cycle. Three colours: 0 unvisited,
1 on the current path, 2 done. A back-edge to a **1** node is a cycle.

```kotlin
fun hasCycleDirected(vertexCount: Int, adjacency: Array<MutableList<Int>>): Boolean {
    val colour = IntArray(vertexCount)              // 0 = white, 1 = grey (in stack), 2 = black
    fun visit(node: Int): Boolean {
        colour[node] = 1
        for (neighbour in adjacency[node]) {
            if (colour[neighbour] == 1) return true
            if (colour[neighbour] == 0 && visit(neighbour)) return true
        }
        colour[node] = 2
        return false
    }
    for (node in 0 until vertexCount) if (colour[node] == 0 && visit(node)) return true
    return false
}
```

⏱️ **O(V + E)**.

### Cycle detection in an undirected graph

🎯 **Use when:** undirected cycle test. Any visited neighbour that is **not the parent** is
a cycle (assumes a simple graph, no parallel edges).

```kotlin
fun hasCycleUndirected(vertexCount: Int, adjacency: Array<MutableList<Int>>): Boolean {
    val visited = BooleanArray(vertexCount)
    fun visit(node: Int, parent: Int): Boolean {
        visited[node] = true
        for (neighbour in adjacency[node]) {
            if (!visited[neighbour]) { if (visit(neighbour, node)) return true }
            else if (neighbour != parent) return true
        }
        return false
    }
    for (node in 0 until vertexCount) if (!visited[node] && visit(node, -1)) return true
    return false
}
```

⏱️ **O(V + E)**. (Union-Find, [§10](#10-union-find), also detects this as edges are added.)

### Dijkstra

🎯 **Use when:** shortest paths with **non-negative** weights. Lazy deletion (skip stale
heap entries) avoids needing decrease-key.

```kotlin
import java.util.PriorityQueue

// adjacency[from] holds [to, weight]. Long.MAX_VALUE means unreachable.
fun dijkstra(vertexCount: Int, adjacency: Array<MutableList<IntArray>>, source: Int): LongArray {
    val distances = LongArray(vertexCount) { Long.MAX_VALUE }
    distances[source] = 0
    val heap = PriorityQueue<LongArray>(compareBy<LongArray> { it[0] }) // [distance, vertex]
    heap.offer(longArrayOf(0, source.toLong()))
    while (heap.isNotEmpty()) {
        val top = heap.poll()
        val distance = top[0]; val from = top[1].toInt()
        if (distance > distances[from]) continue                            // stale entry
        for (edge in adjacency[from]) {
            val to = edge[0]; val weight = edge[1].toLong()
            require(weight >= 0) { "Dijkstra requires non-negative weights" }
            val candidate = distance + weight
            if (candidate < distances[to]) {
                distances[to] = candidate
                heap.offer(longArrayOf(candidate, to.toLong()))
            }
        }
    }
    return distances
}
```

⏱️ **O((V + E) log V)** time. Lazy deletion can retain stale entries, so auxiliary space
is **O(V + E)** in the worst case.

### 0-1 BFS

🎯 **Use when:** edge weights are only **0 or 1**. A deque replaces the heap: push 0-edges to
the front, 1-edges to the back. O(V + E) instead of O(E log V).

```kotlin
fun zeroOneBreadthFirstSearch(
    vertexCount: Int, adjacency: Array<MutableList<IntArray>>, source: Int
): IntArray {
    val distances = IntArray(vertexCount) { Int.MAX_VALUE }
    distances[source] = 0
    val deque = ArrayDeque<IntArray>()              // [queuedDistance, vertex]
    deque.addFirst(intArrayOf(0, source))
    while (deque.isNotEmpty()) {
        val (queuedDistance, node) = deque.removeFirst()
        if (queuedDistance != distances[node]) continue
        for (edge in adjacency[node]) {
            val neighbour = edge[0]; val weight = edge[1]
            require(weight == 0 || weight == 1) { "0-1 BFS requires weights 0 or 1" }
            val nextDistance = queuedDistance + weight
            if (nextDistance < distances[neighbour]) {
                distances[neighbour] = nextDistance
                val entry = intArrayOf(nextDistance, neighbour)
                if (weight == 0) deque.addFirst(entry) else deque.addLast(entry)
            }
        }
    }
    return distances
}
```

⏱️ **O(V + E)** time and space, including stale entries, as in [14](14-graphs-advanced.md).

### Bellman-Ford

🎯 **Use when:** weights may be **negative**; also detects a reachable negative cycle. Relax
all edges V−1 times.

```kotlin
// edges: intArrayOf(from, to, weight). Returns null for a reachable negative cycle.
fun bellmanFord(vertexCount: Int, edges: Array<IntArray>, source: Int): LongArray? {
    val distances = LongArray(vertexCount) { Long.MAX_VALUE }
    distances[source] = 0
    repeat(vertexCount - 1) {
        for (edge in edges) {
            val from = edge[0]; val to = edge[1]; val weight = edge[2]
            if (distances[from] != Long.MAX_VALUE && distances[from] + weight < distances[to]) {
                distances[to] = distances[from] + weight
            }
        }
    }
    for (edge in edges) {                        // one more pass detects improvement
        val from = edge[0]; val to = edge[1]; val weight = edge[2]
        if (distances[from] != Long.MAX_VALUE && distances[from] + weight < distances[to])
            return null
    }
    return distances
}
```

⏱️ **O(V · E)**.

### Floyd-Warshall

🎯 **Use when:** **all-pairs** shortest paths and n is small (≤ ~500). `distances` starts with 0
on the diagonal, edge weights off it, `Long.MAX_VALUE` elsewhere. No negative cycles;
finite path sums must fit `Long` and remain below the unreachable sentinel.

```kotlin
fun floydWarshall(distances: Array<LongArray>) {
    val vertexCount = distances.size
    for (via in 0 until vertexCount)
        for (from in 0 until vertexCount)
            for (to in 0 until vertexCount)
                if (distances[from][via] != Long.MAX_VALUE &&
                    distances[via][to] != Long.MAX_VALUE) {
                    val candidate = Math.addExact(distances[from][via], distances[via][to])
                    if (candidate < distances[from][to]) distances[from][to] = candidate
                }
}
```

⏱️ **O(V³)**.

### Kruskal

🎯 **Use when:** **minimum spanning tree** via sorted edges + Union-Find (see [§10](#10-union-find)).

Unlike [14](14-graphs-advanced.md), both MST templates reject empty/disconnected graphs
with `require`, rather than returning `0`/`null`.

```kotlin
class UnionFind(vertexCount: Int) {
    private val parent = IntArray(vertexCount) { it }
    private val componentSizes = IntArray(vertexCount) { 1 }
    var components = vertexCount
        private set

    fun find(node: Int): Int {
        var root = node
        while (parent[root] != root) root = parent[root]
        var current = node
        while (parent[current] != root) {
            val next = parent[current]
            parent[current] = root
            current = next
        }
        return root
    }

    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA)
        val rootB = find(nodeB)
        if (rootA == rootB) return false
        if (componentSizes[rootA] < componentSizes[rootB]) {
            parent[rootA] = rootB; componentSizes[rootB] += componentSizes[rootA]
        } else {
            parent[rootB] = rootA; componentSizes[rootA] += componentSizes[rootB]
        }
        components--
        return true
    }

    fun connected(nodeA: Int, nodeB: Int): Boolean = find(nodeA) == find(nodeB)
}

// edges: intArrayOf(nodeA, nodeB, weight). Returns total MST weight.
fun kruskal(vertexCount: Int, edges: Array<IntArray>): Long {
    require(vertexCount > 0) { "MST requires at least one vertex" }
    edges.sortBy { it[2] }                    // sorts caller's array in-place by weight ascending
    val unionFind = UnionFind(vertexCount)
    var total = 0L
    var used = 0
    for (edge in edges) {
        if (unionFind.union(edge[0], edge[1])) {          // true if it merged
            total += edge[2]
            if (++used == vertexCount - 1) break
        }
    }
    require(used == vertexCount - 1) { "graph is disconnected" }
    return total
}
```

⏱️ **O(E log E)**.

### Prim

🎯 **Use when:** MST from an adjacency list, especially for a **sparse** graph; grow the
tree via a heap. For a dense adjacency matrix, the simple O(V²) Prim variant is often better.

```kotlin
import java.util.PriorityQueue

// adjacency[from] holds [to, weight]; heap entries are [weight, vertex], as in ch14.
fun prim(vertexCount: Int, adjacency: Array<MutableList<IntArray>>): Long {
    require(vertexCount > 0) { "MST requires at least one vertex" }
    val visited = BooleanArray(vertexCount)
    val heap = PriorityQueue<IntArray>(compareBy<IntArray> { it[0] })
    heap.offer(intArrayOf(0, 0))
    var total = 0L
    var count = 0
    while (heap.isNotEmpty() && count < vertexCount) {
        val (weight, node) = heap.poll()
        if (visited[node]) continue
        visited[node] = true
        total += weight
        count++
        for (edge in adjacency[node]) {
            if (!visited[edge[0]]) heap.offer(intArrayOf(edge[1], edge[0]))
        }
    }
    require(count == vertexCount) { "graph is disconnected" }
    return total
}
```

⏱️ **O((V + E) log V)** with an adjacency list and binary heap.

### Bipartite check

🎯 **Use when:** can the graph be **2-coloured** — bipartite matching feasibility, "is this a
valid two-team split". Colour with BFS; a same-colour edge fails.

```kotlin
fun isBipartite(vertexCount: Int, adjacency: Array<MutableList<Int>>): Boolean {
    val colour = IntArray(vertexCount) { -1 }
    val queue = ArrayDeque<Int>()
    for (start in 0 until vertexCount) {
        if (colour[start] != -1) continue
        colour[start] = 0
        queue.addLast(start)
        while (queue.isNotEmpty()) {
            val node = queue.removeFirst()
            for (neighbour in adjacency[node]) {
                if (colour[neighbour] == -1) {
                    colour[neighbour] = colour[node] xor 1
                    queue.addLast(neighbour)
                } else if (colour[neighbour] == colour[node]) return false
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

Here `UnionFind` uses size and full compression; [14](14-graphs-advanced.md) calls its
rank variant **disjoint-set union (DSU)**, while [20](20-advanced-data-structures.md)
uses size with path halving. All have the same amortised bound.

### Union-Find with path compression and union by size

🎯 **Use when:** dynamic connectivity, Kruskal's MST, counting components, cycle detection
as edges arrive, account-merging.

```kotlin
class UnionFind(vertexCount: Int) {
    private val parent = IntArray(vertexCount) { it }
    private val componentSizes = IntArray(vertexCount) { 1 }
    var components = vertexCount
        private set

    fun find(node: Int): Int {
        var root = node
        while (parent[root] != root) root = parent[root]
        var current = node
        while (parent[current] != root) {        // path compression: point everyone at root
            val next = parent[current]
            parent[current] = root
            current = next
        }
        return root
    }

    // Returns true if nodeA and nodeB were in different sets.
    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA)
        val rootB = find(nodeB)
        if (rootA == rootB) return false
        if (componentSizes[rootA] < componentSizes[rootB]) { // attach smaller under larger
            parent[rootA] = rootB; componentSizes[rootB] += componentSizes[rootA]
        } else {
            parent[rootB] = rootA; componentSizes[rootA] += componentSizes[rootB]
        }
        components--
        return true
    }

    fun connected(nodeA: Int, nodeB: Int): Boolean = find(nodeA) == find(nodeB)
}
```

⏱️ **O(α(n))** amortised per operation (averaged over a sequence) — effectively constant.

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
fun subsets(numbers: IntArray): List<List<Int>> {
    val result = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    fun backtrack(start: Int) {
        result.add(ArrayList(path))                 // snapshot, not the live list
        for (index in start until numbers.size) {
            path.add(numbers[index])
            backtrack(index + 1)
            path.removeAt(path.size - 1)
        }
    }
    backtrack(0)
    return result
}
```

⏱️ **O(n · 2ⁿ)**.

### Permutations

🎯 **Use when:** all orderings (n! of them). A `used` array tracks what is already placed.

```kotlin
fun permutations(numbers: IntArray): List<List<Int>> {
    val result = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    val used = BooleanArray(numbers.size)
    fun backtrack() {
        if (path.size == numbers.size) { result.add(ArrayList(path)); return }
        for (index in numbers.indices) {
            if (used[index]) continue
            used[index] = true; path.add(numbers[index])
            backtrack()
            path.removeAt(path.size - 1); used[index] = false
        }
    }
    backtrack()
    return result
}
```

⏱️ **O(n · n!)**.

### Combinations

🎯 **Use when:** choose k of n (order-insensitive). The loop bound prunes branches that can
no longer reach size k.

```kotlin
fun combinations(itemCount: Int, selectionSize: Int): List<List<Int>> {
    require(itemCount >= 0 && selectionSize in 0..itemCount) {
        "need itemCount >= 0 and selectionSize in 0..itemCount"
    }
    val result = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    fun backtrack(start: Int) {
        if (path.size == selectionSize) { result.add(ArrayList(path)); return }
        // need (selectionSize - path.size) more; stop where not enough remain
        for (value in start..itemCount - (selectionSize - path.size) + 1) {
            path.add(value)
            backtrack(value + 1)
            path.removeAt(path.size - 1)
        }
    }
    backtrack(1)
    return result
}
```

⏱️ **O(k · C(n, k))**.

### Duplicate skipping

🎯 **Use when:** the input has duplicates and you must not emit duplicate results. **Sort
first**, then skip a value that equals its left neighbour *at the same depth*.

```kotlin
fun subsetsWithDuplicates(numbers: IntArray): List<List<Int>> {
    numbers.sort()
    val result = ArrayList<List<Int>>()
    val path = ArrayList<Int>()
    fun backtrack(start: Int) {
        result.add(ArrayList(path))
        for (index in start until numbers.size) {
            // Skip sibling duplicates.
            if (index > start && numbers[index] == numbers[index - 1]) continue
            path.add(numbers[index])
            backtrack(index + 1)
            path.removeAt(path.size - 1)
        }
    }
    backtrack(0)
    return result
}
```

⏱️ **O(n · 2ⁿ)** worst case.

### N-Queens

🎯 **Use when:** place n non-attacking queens; the archetypal constraint-propagation
puzzle. Track occupied columns and both diagonals as boolean arrays.

```kotlin
fun countQueenPlacements(boardSize: Int): Int {
    require(boardSize > 0) { "board size must be positive" }
    var count = 0
    val occupiedColumns = BooleanArray(boardSize)
    val occupiedDiagonals = BooleanArray(2 * boardSize - 1)      // row + column
    val occupiedAntiDiagonals = BooleanArray(2 * boardSize - 1) // row-column+boardSize-1
    fun backtrack(row: Int) {
        if (row == boardSize) { count++; return }
        for (column in 0 until boardSize) {
            val diagonal = row + column; val antiDiagonal = row - column + boardSize - 1
            if (occupiedColumns[column] || occupiedDiagonals[diagonal] ||
                occupiedAntiDiagonals[antiDiagonal]) continue
            occupiedColumns[column] = true;
            occupiedDiagonals[diagonal] = true;
            occupiedAntiDiagonals[antiDiagonal] = true
            backtrack(row + 1)
            occupiedColumns[column] = false;
            occupiedDiagonals[diagonal] = false;
            occupiedAntiDiagonals[antiDiagonal] = false
        }
    }
    backtrack(0)
    return count
}
```

⏱️ **O(n!)** search-tree upper bound, heavily pruned; O(n) recursion/constraint space.

### Grid word search

🎯 **Use when:** find a path spelling a word without reusing a cell. Mark, recurse, restore;
a separate `visited` array permits every character, including `'#'`.

```kotlin
fun wordSearch(board: Array<CharArray>, word: String): Boolean {
    if (word.isEmpty()) return true
    if (board.isEmpty() || board[0].isEmpty()) return false
    val rowCount = board.size; val columnCount = board[0].size
    require(board.all { it.size == columnCount }) { "board must be rectangular" }
    val visited = Array(rowCount) { BooleanArray(columnCount) }
    fun searchFrom(row: Int, column: Int, letterIndex: Int): Boolean {
        if (letterIndex == word.length) return true
        if (row !in 0 until rowCount || column !in 0 until columnCount ||
            visited[row][column] || board[row][column] != word[letterIndex]) return false
        visited[row][column] = true
        val found = searchFrom(row + 1, column, letterIndex + 1) ||
                    searchFrom(row - 1, column, letterIndex + 1) ||
                    searchFrom(row, column + 1, letterIndex + 1) ||
                    searchFrom(row, column - 1, letterIndex + 1)
        visited[row][column] = false
        return found
    }
    for (row in 0 until rowCount) for (column in 0 until columnCount)
        if (searchFrom(row, column, 0)) return true
    return false
}
```

⏱️ **O(rows · cols · 4ᴸ)** time, O(rows · cols + L) space, where L is the word length.

---

## 12. Dynamic programming

> 📖 Explained in [17 · Dynamic Programming](17-dynamic-programming.md). Two dialects of the
> same recurrence: **top-down** (memoised recursion — write the recurrence, cache it) and
> **bottom-up** (fill a table in dependency order). Start top-down to find the state, then
> convert if you need the constant factor or O(1) rolling space.

```mermaid
flowchart LR
    zeroOneCapacity["0/1 knapsack:<br/>iterate capacity DOWN"] --> eachItemOnce["each item used at most once"]
    unboundedCapacity["Unbounded knapsack:<br/>iterate capacity UP"] --> reuseItems["item reusable any number of times"]
```

### Coin change: bottom-up (preferred)

🎯 **Use when:** you need the fewest positive-denomination coins for a non-negative amount.
A top-down version expresses the recurrence neatly, but its recursion depth can reach
`amount / smallestCoin` and overflow the JVM stack. Prefer this bottom-up copy-paste form.

```kotlin
// Fewest coins to make `amount`, or -1 if impossible.
fun coinChange(coins: IntArray, amount: Int): Int {
    require(amount >= 0) { "amount must be non-negative" }
    require(amount < Int.MAX_VALUE) { "amount is too large for an indexed DP table" }
    require(coins.all { it > 0 }) { "coin denominations must be positive" }
    val unreachable = amount + 1
    val minimumCoins = IntArray(amount + 1) { unreachable }
    minimumCoins[0] = 0
    for (value in 1..amount) {
        for (coin in coins) {
            if (coin <= value && minimumCoins[value - coin] != unreachable) {
                minimumCoins[value] = minOf(minimumCoins[value], minimumCoins[value - coin] + 1)
            }
        }
    }
    return if (minimumCoins[amount] == unreachable) -1 else minimumCoins[amount]
}
```

⏱️ **O(amount · coins)** time, O(amount) space.

### 1-D tabulation

🎯 **Use when:** each state depends only on the previous one or two — Fibonacci, climbing
stairs, house robber. Roll two variables instead of an array.

```kotlin
// Max non-adjacent sum (house robber) in O(1) space.
fun maximumNonAdjacentSum(numbers: IntArray): Int {
    var previousBest = 0     // best up to index-2
    var currentBest = 0      // best up to index-1
    for (value in numbers) {
        val next = maxOf(currentBest, previousBest + value)
        previousBest = currentBest
        currentBest = next
    }
    return currentBest
}
```

⏱️ **O(n)** time, **O(1)** space.

### Zero-one knapsack

🎯 **Use when:** pick a subset under a capacity, each item **once**. Iterate capacity
**descending** so each item is counted at most once in the 1-D table.

```kotlin
fun knapsack01(weights: IntArray, values: IntArray, capacity: Int): Int {
    require(capacity >= 0 && weights.size == values.size && weights.all { it >= 0 })
    val bestValues = IntArray(capacity + 1)
    for (itemIndex in weights.indices) {
        for (remainingCapacity in capacity downTo weights[itemIndex]) { // DOWN: used once
            bestValues[remainingCapacity] = maxOf(
                bestValues[remainingCapacity],
                bestValues[remainingCapacity - weights[itemIndex]] + values[itemIndex]
            )
        }
    }
    return bestValues[capacity]
}
```

⏱️ **O(n · capacity)**.

### Unbounded knapsack

🎯 **Use when:** items are **reusable** — coin change (ways/fewest), rod cutting. Iterate
capacity **ascending** so an item can be reused within the same pass.

```kotlin
fun unboundedKnapsack(weights: IntArray, values: IntArray, capacity: Int): Int {
    require(capacity >= 0 && weights.size == values.size && weights.all { it > 0 }) {
        "need matching arrays, non-negative capacity and positive weights"
    }
    val bestValues = IntArray(capacity + 1)
    for (itemIndex in weights.indices) {
        for (remainingCapacity in weights[itemIndex]..capacity) { // UP: reusable
            bestValues[remainingCapacity] = maxOf(
                bestValues[remainingCapacity],
                bestValues[remainingCapacity - weights[itemIndex]] + values[itemIndex]
            )
        }
    }
    return bestValues[capacity]
}
```

⏱️ **O(n · capacity)**.

### Longest common subsequence

🎯 **Use when:** similarity of two sequences — diff tools, LCS, shortest common
supersequence.

```kotlin
fun longestCommonSubsequence(first: String, second: String): Int {
    val firstLength = first.length; val secondLength = second.length
    val commonLengths = Array(firstLength + 1) { IntArray(secondLength + 1) }
    for (row in 1..firstLength)
        for (column in 1..secondLength)
            commonLengths[row][column] =
                if (first[row - 1] == second[column - 1])
                    commonLengths[row - 1][column - 1] + 1
                else maxOf(commonLengths[row - 1][column], commonLengths[row][column - 1])
    return commonLengths[firstLength][secondLength]
}
```

⏱️ **O(n · m)**.

### Edit distance

🎯 **Use when:** minimum insert/delete/replace to turn one string into another — spell-check,
fuzzy match.

```kotlin
fun editDistance(first: String, second: String): Int {
    val firstLength = first.length; val secondLength = second.length
    val editCounts = Array(firstLength + 1) { IntArray(secondLength + 1) }
    for (row in 0..firstLength) editCounts[row][0] = row // delete all of first[0..row)
    for (column in 0..secondLength) editCounts[0][column] = column // insert second[0..column)
    for (row in 1..firstLength)
        for (column in 1..secondLength)
            editCounts[row][column] =
                if (first[row - 1] == second[column - 1]) editCounts[row - 1][column - 1]
                else 1 + minOf(
                    editCounts[row - 1][column], editCounts[row][column - 1],
                    editCounts[row - 1][column - 1]
                )
    return editCounts[firstLength][secondLength]
}
```

⏱️ **O(n · m)**.

### Longest increasing subsequence

🎯 **Use when:** the O(n log n) LIS is needed — patience sorting. Each slot in `tails` is the
smallest possible tail for its subsequence length; binary-search the slot.

```kotlin
fun longestIncreasingSubsequenceLength(numbers: IntArray): Int {
    val tails = ArrayList<Int>()
    for (value in numbers) {
        var low = 0
        var high = tails.size
        while (low < high) {                 // lower bound of value within tails
            val middle = low + (high - low) / 2
            if (tails[middle] < value) low = middle + 1 else high = middle
        }
        if (low == tails.size) tails.add(value) else tails[low] = value
    }
    return tails.size
}
```

⏱️ **O(n log n)**. (Use `tails[middle] <= value` for the longest *non-decreasing* subsequence.)

### Interval DP

🎯 **Use when:** fixed boundaries enclose an interval split at k, as in burst balloons.
Fill by **increasing gap**. Unlike [17](17-dynamic-programming.md)'s closed-range recurrence
that splits at an inclusive middle, this template uses open `(left, right)` and
`minimumCosts[left][split] + minimumCosts[split][right]`.

```kotlin
// Skeleton: minimumCosts[left][right] = minimum cost inside boundaries left and right (excluded).
// Supply cost(left, split, right); adjacent boundaries enclose nothing and cost zero.
fun minimumIntervalCost(boundaryCount: Int, cost: (Int, Int, Int) -> Int): Int {
    require(boundaryCount >= 2) { "need at least two boundary positions" }
    val minimumCosts = Array(boundaryCount) { IntArray(boundaryCount) }
    for (gap in 2 until boundaryCount) {
        for (left in 0 until boundaryCount - gap) {
            val right = left + gap
            var best = Int.MAX_VALUE
            for (split in left + 1 until right)
                best = minOf(best,
                    minimumCosts[left][split] + minimumCosts[split][right] +
                    cost(left, split, right))
            minimumCosts[left][right] = best
        }
    }
    return minimumCosts[0][boundaryCount - 1]
}
```

⏱️ **O(n³)** typical.

### Bitmask DP

🎯 **Use when:** n ≤ ~20 and state is a **set of used items** — travelling salesman,
assignment, Hamiltonian paths.

```kotlin
// Minimum-cost Hamiltonian cycle from node 0.
// distances is a full non-negative vertexCount x vertexCount matrix.
fun minimumHamiltonianCycleCost(distances: Array<LongArray>): Long {
    val vertexCount = distances.size
    require(vertexCount in 1..20) {
        "need 1 <= vertexCount <= 20 for an Int bitmask and feasible memory"
    }
    require(distances.all { it.size == vertexCount }) { "distances must be square" }
    val unreachable = Long.MAX_VALUE / 4
    val maximumEdgeCost = distances.maxOf { row ->
        require(row.all { it >= 0 }) { "this template requires non-negative costs" }
        row.maxOrNull()!!
    }
    require(maximumEdgeCost <= (unreachable - 1) / vertexCount) {
        "path costs are too large for the safe INF bound"
    }
    if (vertexCount == 1) return 0L

    val stateCount = 1 shl vertexCount
    // Note: Array(1 shl vertexCount) { LongArray(vertexCount) } at vertexCount = 20 uses ~190 MB
    // on the JVM; for tighter memory limits, use Array(vertexCount) { LongArray(1 shl vertexCount) }
    // (only 20 array headers).
    val minimumCosts = Array(stateCount) { LongArray(vertexCount) { unreachable } }
    minimumCosts[1][0] = 0L                          // only node 0 visited, sitting at 0
    for (mask in 1 until stateCount) {
        if ((mask and 1) == 0) continue      // must include the start
        for (from in 0 until vertexCount) {
            if ((mask and (1 shl from)) == 0 || minimumCosts[mask][from] == unreachable) continue
            for (to in 0 until vertexCount) {
                if ((mask and (1 shl to)) != 0) continue
                val nextMask = mask or (1 shl to)
                val candidate = minimumCosts[mask][from] + distances[from][to]
                if (candidate < minimumCosts[nextMask][to]) minimumCosts[nextMask][to] = candidate
            }
        }
    }
    val full = stateCount - 1
    var shortestTour = unreachable
    for (from in 0 until vertexCount)
        shortestTour = minOf(shortestTour, minimumCosts[full][from] + distances[from][0])
    return shortestTour
}
```

⏱️ **O(2ⁿ · n²)** time, **O(2ⁿ · n)** space.

### Digit DP

🎯 **Use when:** count numbers in `[0, N]` with a digit property — count digits, sum
constraints, "no consecutive equal digits". The `tight` flag marks the prefix that still
hugs N.

```kotlin
// Skeleton: counts [0, N], including leading-zero representations. Without constraints,
// returns N + 1. Add constraint state (and a started flag if needed) to the cachedCounts key.
fun countNumbersByDigits(digits: IntArray): Long {
    require(digits.isNotEmpty() && digits.all { it in 0..9 }) { "need decimal digits" }
    var bound = 0L
    for (digit in digits) {
        require(bound <= (Long.MAX_VALUE - digit) / 10) { "N must fit Long" }
        bound = bound * 10 + digit
    }
    require(bound < Long.MAX_VALUE) { "N + 1 must fit Long" }
    val digitCount = digits.size
    val cachedCounts = Array(digitCount) { LongArray(2) { -1L } } // [position][tight]
    fun countCompletions(position: Int, tight: Boolean): Long {
        if (position == digitCount) return 1L
        val tightIndex = if (tight) 1 else 0
        if (!tight && cachedCounts[position][tightIndex] != -1L)
            return cachedCounts[position][tightIndex]
        val highestDigit = if (tight) digits[position] else 9
        var total = 0L
        for (digit in 0..highestDigit) {
            // Enforce your constraint on digit here.
            total += countCompletions(position + 1, tight && digit == highestDigit)
        }
        if (!tight) cachedCounts[position][tightIndex] = total
        return total
    }
    return countCompletions(0, true)
}
```

⏱️ **O(digits · states · 10)**.

---

## 13. Trie

> 📖 Explained in [20 · Advanced Data Structures](20-advanced-data-structures.md). A tree
> keyed by characters (or bits). Prefix queries, autocomplete, and maximum exclusive OR
> (XOR) queries all fall out of the same node structure.

### Prefix trie

🎯 **Use when:** insert/search whole words plus `startsWith` prefix queries — autocomplete,
word dictionaries over lowercase `a`–`z`, replacing many `String.startsWith` scans.
This is [20](20-advanced-data-structures.md)'s `Trie` with a private node and no payload.

```kotlin
class Trie {
    private class Node {
        val children = arrayOfNulls<Node>(26)
        var isEnd = false
    }
    private val root = Node()

    fun insert(word: String) {
        require(word.all { it in 'a'..'z' }) { "expected lowercase a-z" }
        var current = root
        for (character in word) {
            val childIndex = character - 'a'
            if (current.children[childIndex] == null) current.children[childIndex] = Node()
            current = current.children[childIndex]!!
        }
        current.isEnd = true
    }

    private fun walk(prefix: String): Node? {
        require(prefix.all { it in 'a'..'z' }) { "expected lowercase a-z" }
        var current = root
        for (character in prefix) {
            val childIndex = character - 'a'
            current = current.children[childIndex] ?: return null
        }
        return current
    }

    fun search(word: String): Boolean = walk(word)?.isEnd == true
    fun startsWith(prefix: String): Boolean = walk(prefix) != null
}
```

⏱️ **O(L)** per operation for a word of length L; **O(alphabet · totalChars)** space.

### Binary trie for maximum XOR

🎯 **Use when:** maximise `a xor b` over a set of **non-negative `Int` values**, or answer
max-XOR queries. Bits 30 down to 0 avoid signed-bit ordering; greedily walk toward the
opposite bit.

`MaximumExclusiveOrTrie` deliberately guards non-negative inputs and scans 30..0;
[20](20-advanced-data-structures.md)'s `BinaryTrie` scans 31..0. Do not infer signed
maximum-XOR support from that extra bit.

```kotlin
class MaximumExclusiveOrTrie {
    private val next = ArrayList<IntArray>()        // next[node][bit] = child index or -1
    private var size = 0
    init { next.add(intArrayOf(-1, -1)) }           // node 0 is the root

    fun insert(value: Int) {
        require(value >= 0) { "this template accepts non-negative Int values only" }
        var node = 0
        for (bitIndex in 30 downTo 0) {
            val bit = (value shr bitIndex) and 1
            if (next[node][bit] == -1) {
                next.add(intArrayOf(-1, -1))
                next[node][bit] = next.size - 1
            }
            node = next[node][bit]
        }
        size++
    }

    // Largest XOR of `value` with any inserted number.
    fun maximumExclusiveOr(value: Int): Int {
        require(value >= 0) { "this template accepts non-negative Int values only" }
        require(size > 0) { "insert at least one value before querying" }
        var node = 0
        var result = 0
        for (bitIndex in 30 downTo 0) {
            val bit = (value shr bitIndex) and 1
            val want = bit xor 1                     // prefer the opposite bit
            if (next[node][want] != -1) {
                result = result or (1 shl bitIndex)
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

| Structure | Updates | Range query | Notes |
|---|---|---|---|
| **Fenwick (binary indexed tree, BIT)** | point O(log n); range via trick | sums O(log n) | smallest constant |
| **Segment tree** | point O(log n) | associative merge O(log n) | flexible aggregation |
| **Lazy segment tree** | compatible range tags O(log n) | O(log n) | here: range add / sum |
| **Sparse table** | immutable | idempotent min/gcd O(1) | overlap leaves the result unchanged; build O(n log n) |

### Iterative segment tree (point update, range sum)

🎯 **Use when:** point updates with range-sum (or any associative merge) queries on a fixed
size. The half-open query range is `[left, right)`. `IterativeSegmentTree` corresponds
to [20](20-advanced-data-structures.md)'s `IterativeSegTree`; here construction takes
a size, followed by `build(numbers)`, rather than an array.

```kotlin
class IterativeSegmentTree(private val size: Int) {
    private val tree = LongArray(2 * size)

    fun build(numbers: IntArray) {
        require(numbers.size == size) { "input length must match the tree size" }
        for (treeIndex in 0 until size) tree[size + treeIndex] = numbers[treeIndex].toLong()
        for (treeIndex in size - 1 downTo 1)
            tree[treeIndex] = tree[2 * treeIndex] + tree[2 * treeIndex + 1]
    }

    fun update(index: Int, value: Int) {
        var treeIndex = index + size
        tree[treeIndex] = value.toLong()
        treeIndex /= 2
        while (treeIndex >= 1) {
            tree[treeIndex] = tree[2 * treeIndex] + tree[2 * treeIndex + 1];
            treeIndex /= 2
        }
    }

    fun query(left: Int, right: Int): Long {          // sum over [left, right)
        var low = left + size; var high = right + size
        var sum = 0L
        while (low < high) {
            if ((low and 1) == 1) sum += tree[low++]
            if ((high and 1) == 1) sum += tree[--high]
            low /= 2; high /= 2
        }
        return sum
    }
}
```

⏱️ **O(log n)** per update/query, **O(n)** space.

### Lazy segment tree (range add, range sum)

🎯 **Use when:** you must add a value to a whole range *and* query range sums. Deferred
"lazy" tags push down only when needed.
As in [20](20-advanced-data-structures.md), start with zeros; this low-level variant
takes the root and its inclusive bounds explicitly instead of `updateRange`/`queryRange`.

```kotlin
class LazySegmentTree(private val size: Int) {
    init { require(size > 0) { "tree size must be positive" } }
    private val sum = LongArray(4 * size)
    private val lazy = LongArray(4 * size)

    private fun push(node: Int, length: Int) {
        if (lazy[node] != 0L) {
            val left = 2 * node; val right = 2 * node + 1
            val leftLength = length - length / 2       // left child covers the larger half
            val rightLength = length / 2
            sum[left] += lazy[node] * leftLength;  lazy[left] += lazy[node]
            sum[right] += lazy[node] * rightLength; lazy[right] += lazy[node]
            lazy[node] = 0
        }
    }

    // Call as update(1, 0, size - 1, queryLeft, queryRight, value).
    // The range [queryLeft, queryRight] is inclusive.
    fun update(node: Int, low: Int, high: Int, queryLeft: Int, queryRight: Int, value: Long) {
        if (queryRight < low || high < queryLeft) return
        if (queryLeft <= low && high <= queryRight) {
            sum[node] += value * (high - low + 1)
            lazy[node] += value
            return
        }
        push(node, high - low + 1)
        val middle = (low + high) ushr 1
        update(2 * node, low, middle, queryLeft, queryRight, value)
        update(2 * node + 1, middle + 1, high, queryLeft, queryRight, value)
        sum[node] = sum[2 * node] + sum[2 * node + 1]
    }

    // Call as query(1, 0, size - 1, queryLeft, queryRight).
    fun query(node: Int, low: Int, high: Int, queryLeft: Int, queryRight: Int): Long {
        if (queryRight < low || high < queryLeft) return 0
        if (queryLeft <= low && high <= queryRight) return sum[node]
        push(node, high - low + 1)
        val middle = (low + high) ushr 1
        return query(2 * node, low, middle, queryLeft, queryRight) +
            query(2 * node + 1, middle + 1, high, queryLeft, queryRight)
    }
}
```

⏱️ **O(log n)** per range update/query.

### Fenwick tree (binary indexed tree)

🎯 **Use when:** prefix sums with point updates and the smallest possible constant factor.
**1-indexed**; `index and (-index)` isolates the lowest set bit.

```kotlin
class FenwickTree(private val size: Int) {
    init {
        require(size > 0) { "Fenwick size must be positive" }
    }

    private val tree = LongArray(size + 1)

    fun update(index: Int, delta: Long) {       // add delta at 1-based index
        require(index in 1..size) { "update index must be in 1..size" }
        var indexInTree = index
        while (indexInTree <= size) {
            tree[indexInTree] += delta;
            indexInTree += indexInTree and (-indexInTree)
        }
    }

    fun prefixSum(index: Int): Long {           // sum of [1, index]
        require(index in 0..size) { "prefix index must be in 0..size" }
        var indexInTree = index
        var sum = 0L
        while (indexInTree > 0) {
            sum += tree[indexInTree];
            indexInTree -= indexInTree and (-indexInTree)
        }
        return sum
    }

    fun rangeSum(left: Int, right: Int): Long {
        require(left in 1..right && right <= size) { "need 1 <= left <= right <= size" }
        return prefixSum(right) - prefixSum(left - 1)
    }
}
```

⏱️ **O(log n)** per update/query, **O(n)** space.

### Sparse table (immutable range minimum)

🎯 **Use when:** the array never changes and you need **O(1)** idempotent range queries
(min, max, gcd). Not for sums (overlap double-counts).

`MinimumSparseTable.queryMinimum` corresponds to
[20](20-advanced-data-structures.md)'s `SparseTableMin.queryMin`.

```kotlin
class MinimumSparseTable(numbers: IntArray) {
    private val size = numbers.size
    private val floorLogarithms = IntArray(size + 1)
    private val table: Array<IntArray>

    init {
        for (start in 2..size) floorLogarithms[start] = floorLogarithms[start / 2] + 1
        val levelCount = floorLogarithms[size] + 1
        table = Array(levelCount) { IntArray(size) }
        numbers.copyInto(table[0])
        for (level in 1 until levelCount) {
            val span = 1 shl level
            for (start in 0..size - span) {
                table[level][start] = minOf(
                    table[level - 1][start],
                    table[level - 1][start + (1 shl (level - 1))]
                )
            }
        }
    }

    fun queryMinimum(left: Int, right: Int): Int {          // inclusive [left, right]
        require(left in 0..right && right < size) { "need 0 <= left <= right < size" }
        val level = floorLogarithms[right - left + 1]
        return minOf(table[level][left], table[level][right - (1 shl level) + 1])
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
border/period of a string. `prefixLengths[index]` is the length of the longest proper
prefix of `pattern[0..index]` that is also a suffix.

`prefixFunction` matches [20](20-advanced-data-structures.md); `knuthMorrisPrattSearch` returns
**all** overlapping matches, unlike its first-match `strStr`. Here an empty pattern
returns an empty list, not index `0`.

```kotlin
fun prefixFunction(pattern: String): IntArray {
    val prefixLengths = IntArray(pattern.length)
    for (index in 1 until pattern.length) {
        var matchedLength = prefixLengths[index - 1]
        while (matchedLength > 0 && pattern[index] != pattern[matchedLength])
            matchedLength = prefixLengths[matchedLength - 1]
        if (pattern[index] == pattern[matchedLength]) matchedLength++
        prefixLengths[index] = matchedLength
    }
    return prefixLengths
}

// All start indices where pattern occurs in text.
fun knuthMorrisPrattSearch(text: String, pattern: String): List<Int> {
    if (pattern.isEmpty()) return emptyList()
    val prefixLengths = prefixFunction(pattern)
    val result = ArrayList<Int>()
    var matchedLength = 0
    for (index in text.indices) {
        while (matchedLength > 0 && text[index] != pattern[matchedLength])
            matchedLength = prefixLengths[matchedLength - 1]
        if (text[index] == pattern[matchedLength]) matchedLength++
        if (matchedLength == pattern.length) {
            result.add(index - matchedLength + 1);
            matchedLength = prefixLengths[matchedLength - 1]
        }
    }
    return result
}
```

⏱️ **O(n + m)**.

### Rabin-Karp rolling hash

🎯 **Use when:** average-case linear search, or comparing many substrings by hash. Always
verify a hash hit against the real characters to defeat collisions.

Unlike [05](05-hashing.md)'s first-index `rabinKarp`, this returns **all** matching
indices (including overlaps), and an empty list for an empty pattern.

```kotlin
fun rabinKarp(text: String, pattern: String): List<Int> {
    val textLength = text.length; val patternLength = pattern.length
    if (patternLength == 0 || patternLength > textLength) return emptyList()
    val base = 256L
    val modulus = 1_000_000_007L
    var patternHash = 0L; var windowHash = 0L; var power = 1L
    for (index in 0 until patternLength) {
        patternHash = (patternHash * base + pattern[index].code) % modulus
        windowHash = (windowHash * base + text[index].code) % modulus
        if (index < patternLength - 1) power = power * base % modulus // base^(patternLength-1)
    }
    val result = ArrayList<Int>()
    for (index in 0..textLength - patternLength) {
        if (patternHash == windowHash && text.regionMatches(index, pattern, 0, patternLength))
            result.add(index)
        if (index < textLength - patternLength) {
            windowHash = (windowHash - text[index].code * power % modulus + modulus) % modulus
            windowHash = (windowHash * base + text[index + patternLength].code) % modulus
        }
    }
    return result
}
```

⏱️ **O(n + m)** expected with few verified hits; **O(n · m)** worst case,
including many genuine matches, not just hash collisions.

### Manacher (longest palindromic substring)

🎯 **Use when:** the O(n) longest-palindrome length is required. Interleave a separator so
even and odd palindromes share one code path. This version uses an `IntArray` separator
outside the `Char.code` range plus explicit bounds, so every input character is safe.

```kotlin
fun longestPalindrome(text: String): String {
    if (text.isEmpty()) return ""
    val transformed = IntArray(2 * text.length + 1) { index ->
        if (index % 2 == 0) -1 else text[index / 2].code
    }
    val radii = IntArray(transformed.size)
    var centre = 0; var right = 0
    for (index in transformed.indices) {
        val mirror = 2 * centre - index
        if (index < right && mirror >= 0) radii[index] = minOf(right - index, radii[mirror])
        while (index - radii[index] - 1 >= 0 && index + radii[index] + 1 < transformed.size &&
            transformed[index - radii[index] - 1] == transformed[index + radii[index] + 1]) {
            radii[index]++
        }
        if (index + radii[index] > right) { centre = index; right = index + radii[index] }
    }
    var maximumLength = 0; var centreIndex = 0
    for (index in radii.indices) if (radii[index] > maximumLength) {
        maximumLength = radii[index]; centreIndex = index
    }
    val start = (centreIndex - maximumLength) / 2
    return text.substring(start, start + maximumLength)
}
```

⏱️ **O(n)**.

### Expand around centre

🎯 **Use when:** you just need palindrome counting or the longest one without memorising
Manacher — **O(n²)** but trivially correct. Expand for both odd and even centres.

```kotlin
fun countPalindromes(text: String): Int {
    var count = 0
    fun expand(leftStart: Int, rightStart: Int) {
        var left = leftStart; var right = rightStart
        while (left >= 0 && right < text.length && text[left] == text[right]) {
            count++; left--; right++
        }
    }
    for (index in text.indices) {
        expand(index, index)        // odd-length centre
        expand(index, index + 1)    // even-length centre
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
tailrec fun greatestCommonDivisor(first: Long, second: Long): Long {
    require(first >= 0 && second >= 0) { "greatestCommonDivisor inputs must be non-negative" }
    return if (second == 0L) first else greatestCommonDivisor(second, first % second)
}

fun leastCommonMultiple(first: Long, second: Long): Long {
    require(first >= 0 && second >= 0) { "leastCommonMultiple inputs must be non-negative" }
    if (first == 0L || second == 0L) return 0L
    val scaled = first / greatestCommonDivisor(first, second)             // divide before multiply
    require(scaled <= Long.MAX_VALUE / second) { "leastCommonMultiple overflows Long" }
    return scaled * second
}
```

⏱️ **O(log(min(a, b)))**.

### Fast exponentiation

🎯 **Use when:** compute `base^exponent` (optionally mod m) in logarithmic time — modular powers,
matrix power. ⚠️ Keep `(remainingExponent and 1L) == 1L` parenthesised. Kotlin's infix `and` binds
*tighter* than `==` (the opposite of `&` in C/Java), but the explicit bit-test reads
unambiguously.

```kotlin
fun power(base: Long, exponent: Long, modulus: Long): Long {
    require(exponent >= 0) { "exponent must be non-negative" }
    require(modulus in 1..3_037_000_500L) {
        "modulus must be positive and small enough for Long multiplication"
    }
    var result = 1L % modulus
    var factor = Math.floorMod(base, modulus)
    var remainingExponent = exponent
    while (remainingExponent > 0) {
        if ((remainingExponent and 1L) == 1L) result = result * factor % modulus
        factor = factor * factor % modulus
        remainingExponent = remainingExponent shr 1
    }
    return result
}
```

⏱️ **O(log exp)**.

### Modular inverse (Fermat)

🎯 **Use when:** divide under a **prime** modulus — combinatorics mod p. Fermat's little
theorem gives `a⁻¹ ≡ a^(p-2) (mod p)`. The residue must be non-zero.

```kotlin
fun modularInverse(value: Long, prime: Long): Long {
    require(prime > 1) { "prime modulus must be greater than 1" }
    val residue = Math.floorMod(value, prime)
    require(residue != 0L) { "zero has no modular inverse" }
    return power(residue, prime - 2, prime)       // caller guarantees prime is prime
}

private fun power(base: Long, exponent: Long, modulus: Long): Long {
    require(exponent >= 0) { "exponent must be non-negative" }
    require(modulus in 1..3_037_000_500L) {
        "modulus must be positive and small enough for Long multiplication"
    }
    var result = 1L % modulus
    var factor = Math.floorMod(base, modulus)
    var remainingExponent = exponent
    while (remainingExponent > 0) {
        if ((remainingExponent and 1L) == 1L) result = result * factor % modulus
        factor = factor * factor % modulus
        remainingExponent = remainingExponent shr 1
    }
    return result
}
```

⏱️ **O(log p)**.

### Sieve of Eratosthenes

🎯 **Use when:** every prime up to n, or smallest prime factors. Marking a `isComposite`
array is cache-friendly and simple.

```kotlin
fun sieve(limit: Int): List<Int> {
    val isComposite = BooleanArray(limit + 1)
    val primes = ArrayList<Int>()
    for (candidate in 2..limit) {
        if (!isComposite[candidate]) {
            primes.add(candidate)
            var multiple = candidate.toLong() * candidate // start at its square; avoid overflow
            while (multiple <= limit) {
                isComposite[multiple.toInt()] = true; multiple += candidate
            }
        }
    }
    return primes
}
```

⏱️ **O(n log log n)**.

### nCr mod p

🎯 **Use when:** binomial coefficients under a prime modulus. Precompute factorials and
inverse factorials once, then each query is **O(1)**. This Fermat-based table requires
`0 <= maximumNumber < modulus`; queries require `0 <= total <= maximumNumber`.

```kotlin
class Binomial(private val maximumNumber: Int, private val modulus: Long = 1_000_000_007L) {
    private val factorials: LongArray
    private val inverseFactorials: LongArray

    init {
        require(maximumNumber >= 0) { "maximumNumber must be non-negative" }
        require(maximumNumber < Int.MAX_VALUE) {
            "maximumNumber is too large for an indexed table"
        }
        require(modulus in 2..3_037_000_500L && maximumNumber.toLong() < modulus) {
            "need 0 <= maximumNumber < prime modulus with safe Long multiplication"
        }
        factorials = LongArray(maximumNumber + 1)
        inverseFactorials = LongArray(maximumNumber + 1)
        factorials[0] = 1
        for (number in 1..maximumNumber)
            factorials[number] = factorials[number - 1] * number % modulus
        inverseFactorials[maximumNumber] = modularInverse(factorials[maximumNumber], modulus)
        for (number in maximumNumber downTo 1)
            inverseFactorials[number - 1] = inverseFactorials[number] * number % modulus
    }

    fun combinationsCount(total: Int, chosen: Int): Long {
        require(total in 0..maximumNumber) { "total must be in 0..maximumNumber" }
        if (chosen < 0 || chosen > total) return 0
        return factorials[total] * inverseFactorials[chosen] % modulus *
            inverseFactorials[total - chosen] % modulus
    }
}

private fun modularInverse(value: Long, prime: Long): Long {
    require(prime > 1) { "prime modulus must be greater than 1" }
    val residue = Math.floorMod(value, prime)
    require(residue != 0L) { "zero has no modular inverse" }
    return power(residue, prime - 2, prime)       // caller guarantees prime is prime
}

private fun power(base: Long, exponent: Long, modulus: Long): Long {
    require(exponent >= 0) { "exponent must be non-negative" }
    require(modulus in 1..3_037_000_500L) {
        "modulus must be positive and small enough for Long multiplication"
    }
    var result = 1L % modulus
    var factor = Math.floorMod(base, modulus)
    var remainingExponent = exponent
    while (remainingExponent > 0) {
        if ((remainingExponent and 1L) == 1L) result = result * factor % modulus
        factor = factor * factor % modulus
        remainingExponent = remainingExponent shr 1
    }
    return result
}
```

⏱️ **O(maxN + log p)** precompute, **O(1)** per query.

### Fisher-Yates shuffle

🎯 **Use when:** an unbiased in-place shuffle. Scan backwards, swapping each position with
a random index at or before it — every permutation is equally likely.

```kotlin
fun shuffle(numbers: IntArray) {
    val random = java.util.Random()
    for (index in numbers.size - 1 downTo 1) {
        val randomIndex = random.nextInt(index + 1)          // 0..index inclusive
        val saved = numbers[index];
        numbers[index] = numbers[randomIndex];
        numbers[randomIndex] = saved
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

`LeastRecentlyUsedCache` and `LeastRecentlyUsedCacheManual` expose the same operations
as [05](05-hashing.md)'s `LRUCache` and `LRUCacheManual`.
[20](20-advanced-data-structures.md)'s `LRUCache` is the manual variant.

### LRU cache with LinkedHashMap

🎯 **Use when:** you want the shortest correct LRU in an interview. `accessOrder = true`
plus an overridden `removeEldestEntry` does all the bookkeeping.

```kotlin
class LeastRecentlyUsedCache(private val capacity: Int) {
    init { require(capacity >= 0) { "capacity must be non-negative" } }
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
class LeastRecentlyUsedCacheManual(private val capacity: Int) {
    init { require(capacity >= 0) { "capacity must be non-negative" } }
    private class Node(val key: Int, var value: Int) {
        var previous: Node? = null
        var next: Node? = null
    }
    private val map = HashMap<Int, Node>()
    private val head = Node(0, 0)          // sentinel: most-recently-used side
    private val tail = Node(0, 0)          // sentinel: least-recently-used side
    init { head.next = tail; tail.previous = head }

    private fun remove(node: Node) {
        node.previous!!.next = node.next
        node.next!!.previous = node.previous
    }
    private fun addFront(node: Node) {
        node.next = head.next
        node.previous = head
        head.next!!.previous = node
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
            val leastRecent = tail.previous!!          // real node before the tail sentinel
            remove(leastRecent)
            map.remove(leastRecent.key)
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
    private val random = java.util.Random()

    fun insert(value: Int): Boolean {
        if (index.containsKey(value)) return false
        index[value] = values.size
        values.add(value)
        return true
    }

    fun remove(value: Int): Boolean {
        val position = index[value] ?: return false
        val last = values.size - 1
        val lastValue = values[last]
        values[position] = lastValue              // move last element into the hole
        index[lastValue] = position
        values.removeAt(last)              // O(1): removing the tail
        index.remove(value)
        return true
    }

    fun getRandom(): Int {
        require(values.isNotEmpty()) { "insert a value before requesting a random one" }
        return values[random.nextInt(values.size)]
    }
}
```

⏱️ **O(1)** average for every operation.

### Fast IO for contests

🎯 **Use when:** competitive judges with 10⁵–10⁶ tokens where `readLine()` per token or
`println` per line would cause **time limit exceeded (TLE)**. This byte scanner accepts
ASCII whitespace-separated integers, which may cross lines; batch output and flush once.
See [24](24-competitive-programming.md) for contest IO.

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
        return buffer[pointer++].toInt() and 0xff
    }

    fun nextLong(): Long {
        var character = readByte()
        while (character <= 32) {
            if (character == -1) throw NoSuchElementException("unexpected end of input")
            character = readByte()
        }
        val negative = character == '-'.code
        if (negative || character == '+'.code) character = readByte()
        require(character in '0'.code..'9'.code) { "expected an integer token" }
        val limit = if (negative) Long.MIN_VALUE else -Long.MAX_VALUE
        var value = 0L
        while (character in '0'.code..'9'.code) {
            val digit = character - '0'.code
            // Accumulate negatively so Long.MIN_VALUE needs no positive counterpart.
            require(value >= limit / 10) { "integer overflows Long" }
            value *= 10
            require(value >= limit + digit) { "integer overflows Long" }
            value -= digit
            character = readByte()
        }
        require(character == -1 || character in 0..32) { "expected whitespace after integer" }
        return if (negative) value else -value
    }

    fun nextInt(): Int {
        val value = nextLong()
        require(value in Int.MIN_VALUE.toLong()..Int.MAX_VALUE.toLong())
        return value.toInt()
    }
}

fun main() {
    val scanner = FastScanner()
    val output = StringBuilder()

    val count = scanner.nextInt()
    require(count >= 0)
    var sum = 0L
    repeat(count) { sum = Math.addExact(sum, scanner.nextLong()) }

    output.append(sum).append('\n')
    print(output)                                       // single flush at the end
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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | [AlgoMonster #3](https://algo.monster/liteproblems/3) | Medium | Template (§2 Variable sliding window) — `longestUniqueSubstring` with last-seen map |
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | [AlgoMonster #5](https://algo.monster/liteproblems/5) | Medium | Template (§15 Manacher & Expand around centre) — `longestPalindrome` in `O(n)` |
| 11 | [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | [AlgoMonster #11](https://algo.monster/liteproblems/11) | Medium | Use-when cue (§2 Opposite ends) — converging two pointers |
| 21 | [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) | [AlgoMonster #21](https://algo.monster/liteproblems/21) | Easy | Template (§6 Merge two sorted lists) — `mergeTwoLists` with dummy head |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | [AlgoMonster #23](https://algo.monster/liteproblems/23) | Hard | Use-when cue (§8 K-way merge) — min-heap over `k` sorted frontier heads |
| 25 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | [AlgoMonster #25](https://algo.monster/liteproblems/25) | Hard | Use-when cue (§6 Reverse a linked list) — core pointer-reversal building block for `k`-group reversal |
| 26 | [Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) | [AlgoMonster #26](https://algo.monster/liteproblems/26) | Easy | Template (§2 Same direction) — `removeDuplicates` in-place compaction |
| 27 | [Remove Element](https://leetcode.com/problems/remove-element/) | [AlgoMonster #27](https://algo.monster/liteproblems/27) | Easy | Use-when cue (§2 Same direction) — read/write pointer in-place filter |
| 28 | [Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) | [AlgoMonster #28](https://algo.monster/liteproblems/28) | Easy | Adaptation note (§15 KMP) — first-match `strStr` vs all-occurrences KMP search |
| 34 | [Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) | [AlgoMonster #34](https://algo.monster/liteproblems/34) | Medium | 🧩 Worked adaptation — `firstAndLast` combining `lowerBound` and `upperBound` |
| 46 | [Permutations](https://leetcode.com/problems/permutations/) | [AlgoMonster #46](https://algo.monster/liteproblems/46) | Medium | Template (§11 Permutations) — `permutations` with `used` boolean array |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | [AlgoMonster #51](https://algo.monster/liteproblems/51) | Hard | Template (§11 N-Queens) — column, diagonal, and anti-diagonal constraint arrays |
| 52 | [N-Queens II](https://leetcode.com/problems/n-queens-ii/) | [AlgoMonster #52](https://algo.monster/liteproblems/52) | Hard | Template (§11 N-Queens) — `countQueenPlacements` counting valid `n`-queen boards |
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | [AlgoMonster #70](https://algo.monster/liteproblems/70) | Easy | Use-when cue (§12 1-D tabulation) — rolling two-variable recurrence |
| 72 | [Edit Distance](https://leetcode.com/problems/edit-distance/) | [AlgoMonster #72](https://algo.monster/liteproblems/72) | Medium | Template (§12 Edit distance) — `editDistance` 2-D DP table |
| 75 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | [AlgoMonster #75](https://algo.monster/liteproblems/75) | Medium | Template (§5 Dutch national flag) — `sortColors` 3-way partition in one pass |
| 76 | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) | [AlgoMonster #76](https://algo.monster/liteproblems/76) | Hard | Use-when cue (§2 Variable sliding window) — grow-then-shrink valid window |
| 77 | [Combinations](https://leetcode.com/problems/combinations/) | [AlgoMonster #77](https://algo.monster/liteproblems/77) | Medium | Template (§11 Combinations) — `combinations` with remaining-items pruning |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | [AlgoMonster #78](https://algo.monster/liteproblems/78) | Medium | Template (§11 Subsets) — `subsets` power-set backtracking with `ArrayList(path)` snapshot |
| 79 | [Word Search](https://leetcode.com/problems/word-search/) | [AlgoMonster #79](https://algo.monster/liteproblems/79) | Medium | Template (§11 Grid word search) — `wordSearch` DFS with `visited` undo |
| 84 | [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) | [AlgoMonster #84](https://algo.monster/liteproblems/84) | Hard | Use-when cue (§4 Monotonic stack) — nearest smaller boundaries for histogram rectangles |
| 90 | [Subsets II](https://leetcode.com/problems/subsets-ii/) | [AlgoMonster #90](https://algo.monster/liteproblems/90) | Medium | Template (§11 Duplicate skipping) — `subsetsWithDuplicates` sorting + sibling skip |
| 94 | [Binary Tree Inorder Traversal](https://leetcode.com/problems/binary-tree-inorder-traversal/) | [AlgoMonster #94](https://algo.monster/liteproblems/94) | Easy | Template (§7 Iterative & Morris inorder) — `inorderIterative` and `O(1)`-space `morrisInorder` |
| 102 | [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) | [AlgoMonster #102](https://algo.monster/liteproblems/102) | Medium | Template (§7 Level-order BFS) — `levelOrder` freezing queue width per depth |
| 103 | [Binary Tree Zigzag Level Order Traversal](https://leetcode.com/problems/binary-tree-zigzag-level-order-traversal/) | [AlgoMonster #103](https://algo.monster/liteproblems/103) | Medium | Use-when cue (§7 Level-order BFS) — depth-grouped zig-zag traversal |
| 111 | [Minimum Depth of Binary Tree](https://leetcode.com/problems/minimum-depth-of-binary-tree/) | [AlgoMonster #111](https://algo.monster/liteproblems/111) | Easy | Use-when cue (§7 Level-order BFS) — shortest root-to-leaf depth by BFS |
| 125 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | [AlgoMonster #125](https://algo.monster/liteproblems/125) | Easy | Use-when cue (§2 Opposite ends) — symmetric two-pointer palindrome scan |
| 141 | [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) | [AlgoMonster #141](https://algo.monster/liteproblems/141) | Easy | Template (§6 Fast and slow pointers) — `hasCycle` Floyd tortoise-and-hare |
| 142 | [Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/) | [AlgoMonster #142](https://algo.monster/liteproblems/142) | Medium | Use-when cue (§6 Fast and slow pointers) — cycle entry detection |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | Template (§17 Design) — `LeastRecentlyUsedCache` (`LinkedHashMap`) and `LeastRecentlyUsedCacheManual` |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | Template (§2 Opposite ends) — `twoSumSorted` converging pointers |
| 198 | [House Robber](https://leetcode.com/problems/house-robber/) | [AlgoMonster #198](https://algo.monster/liteproblems/198) | Medium | Template (§12 1-D tabulation) — `maximumNonAdjacentSum` in `O(1)` space |
| 199 | [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | [AlgoMonster #199](https://algo.monster/liteproblems/199) | Medium | Use-when cue (§7 Level-order BFS) — recording the last node per level |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | Template (§9 Grid traversal) — `countIslands` 4-directional flood-fill |
| 206 | [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | [AlgoMonster #206](https://algo.monster/liteproblems/206) | Easy | Template (§6 Reverse a linked list) — `reverseList` iterative pointer reversal |
| 208 | [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) | [AlgoMonster #208](https://algo.monster/liteproblems/208) | Medium | Template (§13 Prefix trie) — `Trie` (`insert`, `search`, `startsWith`) |
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | [AlgoMonster #215](https://algo.monster/liteproblems/215) | Medium | Template (§5 Quickselect & §8 Top-k) — 3-way partition `quickselect` / bounded min-heap |
| 234 | [Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) | [AlgoMonster #234](https://algo.monster/liteproblems/234) | Easy | Use-when cue (§6 Reverse a linked list) — reverse second half to check palindrome list |
| 235 | [Lowest Common Ancestor of a Binary Search Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) | [AlgoMonster #235](https://algo.monster/liteproblems/235) | Medium | Adaptation note (§7 Lowest common ancestor) — `O(h)` value-guided walk in a BST |
| 236 | [Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) | [AlgoMonster #236](https://algo.monster/liteproblems/236) | Medium | Template (§7 Lowest common ancestor) — `lowestCommonAncestor` in a general binary tree |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | Template (§4 Monotonic deque) — `slidingWindowMaximums` in `O(n)` |
| 283 | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) | [AlgoMonster #283](https://algo.monster/liteproblems/283) | Easy | Use-when cue (§2 Same direction) — read/write pointer compaction |
| 286 | [Walls and Gates](https://leetcode.com/problems/walls-and-gates/) 🔒 | [AlgoMonster #286](https://algo.monster/liteproblems/286) | Medium | Use-when cue (§9 Multi-source BFS) — simultaneous wavefront from all gates |
| 295 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | [AlgoMonster #295](https://algo.monster/liteproblems/295) | Hard | Template (§8 Two-heap running median) — `MedianFinder` balanced max/min heaps |
| 297 | [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) | [AlgoMonster #297](https://algo.monster/liteproblems/297) | Hard | Template (§7 Serialize and deserialize) — `Codec` preorder with `#` null markers |
| 300 | [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) | [AlgoMonster #300](https://algo.monster/liteproblems/300) | Medium | Template (§12 Longest increasing subsequence) — `longestIncreasingSubsequenceLength` in `O(n log n)` |
| 312 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | [AlgoMonster #312](https://algo.monster/liteproblems/312) | Hard | Use-when cue (§12 Interval DP) — `minimumIntervalCost` over open `(left, right)` boundaries |
| 315 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | [AlgoMonster #315](https://algo.monster/liteproblems/315) | Hard | Use-when cue (§5 Merge sort with inversion count) — `countInversions` divide-and-conquer |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | [AlgoMonster #322](https://algo.monster/liteproblems/322) | Medium | Template (§12 Coin change) — `coinChange` bottom-up unbounded DP |
| 380 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | [AlgoMonster #380](https://algo.monster/liteproblems/380) | Medium | Template (§17 RandomizedSet) — `RandomizedSet` (`ArrayList` + index `HashMap` swap-remove) |
| 421 | [Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/) | [AlgoMonster #421](https://algo.monster/liteproblems/421) | Medium | Template (§13 Binary trie) — `MaximumExclusiveOrTrie` greedy opposite-bit walk |
| 509 | [Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) | [AlgoMonster #509](https://algo.monster/liteproblems/509) | Easy | Use-when cue (§12 1-D tabulation) — two-state rolling recurrence |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | [AlgoMonster #518](https://algo.monster/liteproblems/518) | Medium | Use-when cue (§12 Unbounded knapsack) — ascending-capacity loop for coin combinations |
| 542 | [01 Matrix](https://leetcode.com/problems/01-matrix/) | [AlgoMonster #542](https://algo.monster/liteproblems/542) | Medium | Use-when cue (§9 Multi-source BFS) — `multiSourceBreadthFirstSearch` nearest-zero distances |
| 632 | [Smallest Range Covering Elements from K Lists](https://leetcode.com/problems/smallest-range-covering-elements-from-k-lists/) | [AlgoMonster #632](https://algo.monster/liteproblems/632) | Hard | Use-when cue (§8 K-way merge) — heap tracking one frontier element per sorted list |
| 637 | [Average of Levels in Binary Tree](https://leetcode.com/problems/average-of-levels-in-binary-tree/) | [AlgoMonster #637](https://algo.monster/liteproblems/637) | Easy | Use-when cue (§7 Level-order BFS) — per-depth aggregation |
| 647 | [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | [AlgoMonster #647](https://algo.monster/liteproblems/647) | Medium | Template (§15 Expand around centre) — `countPalindromes` over odd and even centres |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | [AlgoMonster #721](https://algo.monster/liteproblems/721) | Medium | Use-when cue (§10 Union-Find) — `UnionFind` component merging for accounts |
| 739 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | [AlgoMonster #739](https://algo.monster/liteproblems/739) | Medium | Template (§4 Monotonic stack) — `nextGreaterRight` resolving waiting cooler days |
| 785 | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | [AlgoMonster #785](https://algo.monster/liteproblems/785) | Medium | Template (§9 Bipartite check) — `isBipartite` two-colouring BFS |
| 876 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | [AlgoMonster #876](https://algo.monster/liteproblems/876) | Easy | Template (§6 Fast and slow pointers) — `middleNode` returning second middle on even length |
| 901 | [Online Stock Span](https://leetcode.com/problems/online-stock-span/) | [AlgoMonster #901](https://algo.monster/liteproblems/901) | Medium | Use-when cue (§4 Monotonic stack) — previous-greater monotonic stack for stock spans |
| 992 | [Subarrays with K Different Integers](https://leetcode.com/problems/subarrays-with-k-different-integers/) | [AlgoMonster #992](https://algo.monster/liteproblems/992) | Hard | Template (§2 At most k to exactly k) — `countSubarraysWithDistinctCount` difference trick |
| 994 | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | [AlgoMonster #994](https://algo.monster/liteproblems/994) | Medium | Template (§9 Multi-source BFS) — `multiSourceBreadthFirstSearch` wavefront distance |
| 1092 | [Shortest Common Supersequence](https://leetcode.com/problems/shortest-common-supersequence/) | [AlgoMonster #1092](https://algo.monster/liteproblems/1092) | Hard | Use-when cue (§12 Longest common subsequence) — supersequence built on LCS DP |
| 1143 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | [AlgoMonster #1143](https://algo.monster/liteproblems/1143) | Medium | Template (§12 Longest common subsequence) — `longestCommonSubsequence` 2-D DP |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [25 · The Kotlin Interview Toolkit](25-kotlin-toolkit.md) | [README](README.md) | [27 · Cheatsheet](27-cheatsheet.md) |
