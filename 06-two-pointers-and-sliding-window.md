# 06 · Two Pointers & Sliding Window

> **How two positions in an array can replace a loop inside a loop.** Instead of re-examining every pair or
> re-adding every stretch, you keep one or two positions that never move backwards. The technique is short to
> write and easy to misuse, so this chapter spends as much time on *when it is correct* as on the code.

You have already used both ideas in this chapter. In
[chapter 00](00-how-to-use-this-guide.md#a-concrete-learning-loop-walkthrough) two positions closed in from the ends
of a sorted list to find a pair with a given sum. In
[chapter 02](02-problem-solving-framework.md#a-first-worked-example) a stretch of three days slid along a list of
step counts. Here we find out how far each idea goes and exactly where it stops working.

**First reading:** everything up to and including "Window with a frequency map", then worked problems 1, 2 and 4.
**Second reading:** the exactly-k trick, and worked problems 3, 5 and 6.

**In this chapter:**
[Opposite-direction pointers](#opposite-direction-two-pointers) ·
[Same-direction / fast-slow](#same-direction--fast-slow-pointers) ·
[Merging & intersection](#merging-two-sorted-arrays--intersection) ·
[Fixed-size window](#fixed-size-sliding-window) ·
[Variable-size window](#variable-size-sliding-window) ·
[Amortised analysis](#-amortised-analysis-why-a-nested-while-is-still-on) ·
[The monotonicity requirement](#the-monotonicity-requirement-the-crux) ·
[Window with a frequency map](#window-with-a-frequency-map) ·
[Exactly-k trick](#the-exactly-k--atmostk--atmostk1-trick) ·
[Choosing the right sweep](#two-pointers-vs-sliding-window-vs-prefix-sum) ·
[Question decoding](#question-decoding) ·
[Problem set](#-problem-set--two-pointers--sliding-window) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Opposite-direction two pointers

### Converging from both ends of a sorted array

**The problem.** In the sorted array `[2,7,11,15]`, find the positions of two values that add up to 9.

**The slow way** tries pairs until one fits, up to all six when none does. In general that is O(n²).

**What is repeated?** Put the smallest value with every partner: `2+7`, `2+11`, `2+15`. They only get larger, because
the array is sorted. So one look at an *extreme* pair settles many others. `2 + 15 = 17` is too large; 2 is the smallest
value there is, so 15 with *anything* is too large, and all three pairs containing 15 are finished. If the answer were not there, the slow
method would compute the other two anyway.

**In one line.** Start one position (a **pointer**) at each end; after each comparison, move the one whose value can no
longer be part of any answer.

**🧠 Why it works — the invariant.** For sorted-array pair
problems (e.g. "find `numbers[i] + numbers[j] = target`"), maintain the invariant:

> **If the array contains a valid pair at all, then some valid pair has both its indices
> inside `[left, right]`.**

Suppose `numbers[left] + numbers[right] < target`. Because the array is sorted, `numbers[right]` is the
*largest* value still available to pair with `numbers[left]`. If even that maximal partner
undershoots, then **`numbers[left]` cannot be part of any valid pair** — every remaining
partner is `≤ numbers[right]`, so every sum with `numbers[left]` is `< target`. We can safely
discard `left` (move it right) *without discarding any valid answer*. Symmetric
argument when the sum overshoots: `numbers[right]` is too big to pair with anyone remaining,
so discard `right`. Each move provably eliminates
only impossible candidates, so the invariant is preserved and the search is
correct. Because `left` only rises and `right` only falls, it terminates in ≤ n steps.

```mermaid
flowchart LR
    subgraph sorted array
      L["left →"] -.-> M["…"] -.-> R["← right"]
    end
    S{"numbers at left + numbers at right vs target"} -->|"< target"| A["left++ (need bigger)"]
    S -->|"> target"| B["right-- (need smaller)"]
    S -->|"== target"| C["found ✓"]
```

**🤔 In plain English.**

| Comparison | Meaning | Move | Why safe |
|------------|---------|------|----------|
| sum `<` target | too small | `left++` | `numbers[left]`'s best partner already failed |
| sum `>` target | too big | `right--` | `numbers[right]` too big for anyone left |
| sum `==` target | match | done / record | — |

**Kotlin template.**

> 💡 **Names used throughout this chapter.** `left` and `right` are the two boundary
> indices of the interval or sliding window still under consideration; `result` is the
> output being accumulated. Every variable here is spelled out clearly.

```kotlin
// Two Sum II — sorted input (LC 167). 1-based indices per the problem.
fun twoSumSorted(numbers: IntArray, target: Int): IntArray {
    var left = 0; var right = numbers.size - 1
    while (left < right) {
        val sum = numbers[left].toLong() + numbers[right].toLong()
        when {
            sum == target.toLong() -> return intArrayOf(left + 1, right + 1)
            sum < target.toLong()  -> left++ // decision point: need a larger sum
            else          -> right--         // need a smaller sum
        }
    }
    return intArrayOf()
}
```

**Question signals and legal conditions.** The values must be sorted, or there must
be another order rule that proves one endpoint impossible. For pair search, the two
indices must be different.

**Numbered procedure.**

1. Put `left` at the smallest value and `right` at the largest.
2. Compute the current sum.
3. If the sum is too small, move `left` right because only a larger left value can
   help. If too large, move `right` left.
4. Return on equality, or report no pair when the pointers meet.

**State trace** for `numbers = [2,7,11,15]`, `target = 9`:

| `left` / `right` | values | sum | state change |
|-------------|--------|-----|--------------|
| `0 / 3` | `2,15` | 17 | too large → `right=2` |
| `0 / 2` | `2,11` | 13 | too large → `right=1` |
| `0 / 1` | `2,7` | 9 | return 1-based indices `[1,2]` |

**Alternative.** For an unsorted array, a value-to-index map finds the pair in
O(n) expected time but uses O(n) space. Sorting first enables two pointers, but it
loses original indices unless you store them with the values.

The next three subsections apply the same reasoning to harder questions. Each gives the argument; the full problem, starting
from the slow method and with code and a trace, is in the problem set. On a first reading, read the first one and then go on
to [same-direction pointers](#same-direction--fast-slow-pointers).

### Container With Most Water — proving the move rule

You have a row of upright boards with given heights and choose two of them to hold water between them. The area between `left` and `right` is `min(heights[left], heights[right]) × (right − left)`. Rule: **move
the pointer at the shorter line.**

**🧠 Why moving the shorter side is correct.** The area is bounded by the *shorter*
line. If you moved the **taller** pointer inward, the width strictly decreases, and
the height is still capped by the (unchanged) shorter line — so the area **cannot
increase**. Therefore keeping the shorter line can never yield a larger area than
what you already recorded; you lose nothing by discarding it. Moving the **shorter**
pointer is the only move that has a *chance* of finding a taller bound to offset the
lost width. So the greedy move provably never skips the optimum.

The slow version, the code and a full trace are in
[Worked problem 1](#-worked-1-container-with-most-water-).

### 3Sum with dedup

The question is to find all *different* triples of values that add to zero.

**🧠 Why sort + two pointers.** Sorting lets you (a) run the O(n) two-pointer sweep
for each fixed first element and (b) **skip duplicates** cleanly (equal values are
adjacent). Fix `numbers[i]`; find pairs in `numbers[i+1..n-1]` summing to `−numbers[i]` with converging
pointers. Total **O(n²)**, beating the O(n³) triple loop.

The complete deduplication procedure and trace are in
[Worked problem 2](#-worked-2-3sum-).

### Trapping Rain Water — why the smaller known maximum is safe

Now every board is a solid column, and rain fills the dips between them. How much water stays?

**🧠 The invariant.** Water above column `i` is `min(maxLeft[i], maxRight[i]) −
heights[i]`. The two-pointer version tracks `leftMax` and `rightMax` while converging. Key
claim: **if `leftMax <= rightMax`, the next left column is decided entirely by
`leftMax`** — because a right wall at least `rightMax` already exists, so the
smaller side is `leftMax`. Hence it is safe to advance `left` and calculate that
column. The same reasoning works from the right.
Each column is resolved exactly once → O(n), O(1) space (vs the O(n)-space
precomputed-arrays version).

The complete state invariant and water-accumulation trace are in
[Worked problem 3](#-worked-3-trapping-rain-water-).

**⏱️ Complexity.** All of the above: **O(n)** after any needed sort (3Sum is
O(n²) dominated by the outer loop), **O(1)** extra space (3Sum O(1) beyond the
output / sort).

**🎯 How to recognise it.** "**Sorted** array" + "pair / triple with a target sum",
"two lines/walls and an area/volume", "closest sum", "reverse in place". Sorted +
pair-sum is the loudest signal.

**🐛 Bugs & edge cases.**
- **Forgetting dedup** in 3Sum → duplicate triplets (skip equal `i`, `left`, `right`).
- Moving the wrong pointer in max-area (must move the shorter).
- `left < right` vs `left <= right`: for pair problems you need two *distinct* indices → `<`.
- Empty / single-element arrays.
- Overflow in sums for large values → widen to `Long`.

**🎤 How interviewers probe it.**
- *"Prove moving the shorter line can't skip the answer."* → the area-bound argument
  above (Meta/Google favourite).
- *"3Sum without sorting?"* → possible with hashing but dedup is nastier; sorting is
  cleaner.
- *"3Sum closest?"* → track the minimal `|sum − target|` while sweeping (LC 16).
- *"Trapping rain water in O(1) space?"* → the two-pointer leftMax/rightMax version.

> 🏭 **Where this is actually used.** Matching two sorted lists of amounts so that they balance, or picking two items that together
use up a limit, are the everyday forms.

### Counting a whole block of pairs at once

Discarding one value per step also lets you *count* without visiting every pair. How many pairs in `[1,3,4,7]` add up to
less than 8?

Start with `1 + 7 = 8`: not less, so 7 pairs with nothing and `right` moves to 4. Now `1 + 4 = 5` is less. Everything
between them is smaller than 4, so 1 also works with 3. That is `right − left = 2` pairs settled by one comparison: add 2
and move `left`. Then `3 + 4 = 7` is less: add 1. The total is 3: `(1,3)`, `(1,4)`, `(3,4)`.

```kotlin
fun countPairsBelow(sorted: IntArray, limit: Int): Long {
    var left = 0; var right = sorted.size - 1
    var count = 0L
    while (left < right) {
        if (sorted[left].toLong() + sorted[right] < limit) {
            count += right - left       // left works with every index in left+1..right
            left++
        } else {
            right--
        }
    }
    return count
}
```

There may be `n²/2` such pairs, yet this takes O(n) steps. The same move, *one comparison decides a whole range, so add its
size*, returns in the sliding-window counting problems below.

> 📖 **Go deeper:** [Two pointers (USACO Guide)](https://usaco.guide/silver/two-pointers) ·
> [Prefix sums (1D)](04-arrays-and-strings.md#prefix-sums-1d) ·
> [In-place merge](#merging-two-sorted-arrays--intersection)

---

## Same-direction / fast-slow pointers

### Two pointers moving the same way at different speeds (or conditions)

In the last section the two positions moved towards each other. Here both start at the left and move right, one ahead of the
other. You met this in chapter 04 as the write pointer.

**In one line.** A **write/slow** pointer marks a boundary while a **read/fast**
pointer scans ahead; or a fast pointer moves 2× a slow one to find midpoints and
cycles.

> 🌍 **Real-world analogy.** Tidying a shelf of books without a second shelf to work
on. One hand (`fast`) runs along the row inspecting every book; the other hand
(`slow`) stays at the first slot that still needs filling. Keepers get placed at
`slow`, which then moves on by one. Neither hand ever goes back, and you never
needed anywhere else to put things.

**🧠 Why it works.** This is the [write-pointer idiom](04-arrays-and-strings.md#the-write-pointer-stable-partition-idiom)
generalised. The slow pointer maintains an invariant over the processed prefix
(e.g. "everything before `slow` is deduped / partitioned"); the fast pointer feeds
it candidates. Because both only advance, it's one linear pass. The **fast/slow at
2× speed** variant is the engine of **cycle detection** (Floyd's tortoise & hare):
in a cycle the fast pointer laps the slow one and they must meet — proved and
applied in the [linked lists chapter](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts).

```kotlin
// Dedup a sorted array in place (LC 26): slow = boundary of uniques.
fun removeDuplicates(numbers: IntArray): Int {
    if (numbers.isEmpty()) return 0
    var slow = 0
    for (fast in 1 until numbers.size)
        if (numbers[fast] != numbers[slow]) { slow++; numbers[slow] = numbers[fast] }
    return slow + 1
}

// Compact matching elements in order; rejected elements may be reordered.
fun compactMatching(numbers: IntArray, predicate: (Int) -> Boolean): Int {
    var slow = 0
    for (fast in numbers.indices) if (predicate(numbers[fast])) {
        val kept = numbers[slow]; numbers[slow] = numbers[fast]; numbers[fast] = kept   // swap keeper into place
        slow++
    }
    return slow
}
```

**Two related contracts.**

| Shape | What it does | Question signals / legal conditions | Invariant |
|-------|--------------|------------------------------------|-----------|
| **Read/write** | compacts, removes, or partitions in place | one pass, keep chosen items, input may be changed | everything before `slow` is already the correct output prefix |
| **Fast at 2× slow** | finds a midpoint or detects a cycle | linked path; `fast` can safely check one/two next links | after `t` steps, slow moved `t` links and fast moved `2t` links |

The two functions above use `slow` slightly differently. In `removeDuplicates` it is the *last kept* position, so it moves first and
then writes. In `compactMatching` it is the *next free* position, so it writes first and then moves. Either is fine; mixing them is an
off-by-one bug. The steps below follow `removeDuplicates`.

**Read/write procedure.**

1. Let `fast` inspect each item once.
2. If the item belongs in the output prefix, move `slow` to its next write position.
3. Write or swap the item at `slow`.
4. Return the length/boundary represented by `slow`.

**State trace** for deduplicating `[1,1,2,2,3]`:

| `fast` | compared with | action | array prefix known correct |
|--------|---------------|--------|----------------------------|
| 1 (`1`) | `numbers[slow]=1` | duplicate; skip | `[1]` |
| 2 (`2`) | `numbers[slow]=1` | `slow=1`, write 2 | `[1,2]` |
| 3 (`2`) | `numbers[slow]=2` | duplicate; skip | `[1,2]` |
| 4 (`3`) | `numbers[slow]=2` | `slow=2`, write 3 | `[1,2,3]` |

Expected output: length `3`; the first three array values are `[1,2,3]`.
Using a set is simpler for uniqueness, but it uses extra space and does not solve
the in-place write requirement.

**Fast/slow midpoint trace** for
`10 → 20 → 30 → 40 → 50`. The trace below belongs to this code:

```kotlin
// Fast/slow at 2× speed: find the middle node of a list in one pass (LC 876).
class ListNode(val value: Int) { var next: ListNode? = null }

fun middleNode(head: ListNode?): ListNode? {
    var slow = head
    var fast = head
    // fast consumes two links per step, so when it runs out slow has gone half as far
    while (fast?.next != null) {
        slow = slow?.next
        fast = fast.next?.next
    }
    return slow
}
```

| step | slow | fast |
|------|------|------|
| start | 10 | 10 |
| 1 | 20 | 30 |
| 2 | 30 | 50 |

Fast cannot move two more links, so slow is at the middle value `30`. For cycle
detection, the same speed difference makes fast eventually catch slow inside a
cycle; the linked-list chapter gives the full proof.

> 💡 **Kotlin note.** `fast?.next` is a *safe call*: it yields `null` instead of
> throwing when `fast` is already `null`, so the loop ends cleanly on an empty or
> one-node list without a separate guard.

**🤔 In plain English.**

| Pointer | Role |
|---------|------|
| slow / write | boundary of the finished region (invariant holds behind it) |
| fast / read | scout scanning new elements |
| fast at 2× | laps the slow pointer inside a cycle → they meet |

**⏱️ Complexity.** O(n) time, O(1) space.

**🎯 How to recognise it.** "In place", "remove/partition/dedup", "find the middle of
a list", "detect a cycle", "nth from the end". A single sequence processed once with
a moving boundary.

**🐛 Bugs & edge cases.** Empty input; the `slow` starts at 0 or 1 depending on the
problem; off-by-one in "return length" (`slow + 1` vs `slow`).

**🎤 How interviewers probe it.** *"Find the middle in one pass?"* → fast/slow.
*"Detect and locate a cycle's start?"* (LC 142) → Floyd's, then reset one pointer to head
(see [linked lists](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts)).

> 🏭 **Where this is actually used.** Log deduplication pipelines compact a sorted
run of records in place exactly like `removeDuplicates`, and garbage collectors use
the same write-pointer sweep when compacting a heap region. Floyd's cycle detection
is used to check linked structures for loops and to find where a pseudorandom-number
sequence starts to repeat.

> 📖 **Go deeper:** [The write-pointer idiom](04-arrays-and-strings.md#the-write-pointer-stable-partition-idiom) ·
> [Detect a cycle — and prove where it starts](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts)

---

## Merging two sorted arrays / intersection

So far both positions were in one array. They can also walk two arrays, one each.

**The slow way** to combine two sorted arrays is to join them and sort again, O((n+m) log(n+m)). That ignores the work already
done: both are in order, so the smallest remaining value must be at the front of one of them, and there are only two places
to look.

**In one line.** Walk both sorted sequences at once, always consuming from whichever
side currently shows the smaller value.

> 🌍 **Real-world analogy.** Two people each holding a pile of alphabetised index
cards, building one combined pile. Nobody re-reads their stack: each time, whoever's
top card comes first alphabetically plays it and reveals the next. The merged pile
comes out sorted after a single pass through both hands.

**🧠 Why two pointers merge in O(n+m).** With both arrays sorted, the next element
of the merged output is always the smaller of the two pointers' current values —
because everything behind each pointer is already emitted and everything ahead is
larger. Advance the pointer you consumed. Each step uses up one element → O(n+m),
no re-scan. Same logic yields **intersection** (advance the smaller; on a tie,
record and advance both).

```kotlin
// Intersection of two sorted arrays (values present in both).
fun intersectSorted(first: IntArray, second: IntArray): List<Int> {
    var i = 0; var j = 0; val result = ArrayList<Int>()
    while (i < first.size && j < second.size) {
        when {
            first[i] < second[j] -> i++
            first[i] > second[j] -> j++
            else -> { result.add(first[i]); i++; j++ }   // equal → in both
        }
    }
    return result
}

// Merge Sorted Array in place (LC 88): fill from the BACK to avoid overwrites.
fun merge(first: IntArray, m: Int, second: IntArray, n: Int) {
    var i = m - 1; var j = n - 1; var k = m + n - 1
    while (j >= 0) {
        first[k--] = if (i >= 0 && first[i] >= second[j]) first[i--] else second[j--]
    }
}
```

**Numbered procedure for in-place merge.**

1. Point `i` and `j` at the last real values of the two arrays.
2. Point `k` at the final free slot in `first`.
3. Write the larger of `first[i]` and `second[j]` at `k`, then move the pointer that
   supplied it.
4. Continue until `second` is exhausted. Any remaining `first` values are already
   in the correct places.

**State trace** for `first = [1,3,0,0]`, `m = 2`, `second = [2,4]`, `n = 2`:

| `i,j,k` | larger value written | `first` after write |
|---------|----------------------|---------------------|
| `1,1,3` | 4 from `second` | `[1,3,0,4]` |
| `1,0,2` | 3 from `first` | `[1,3,3,4]` |
| `0,0,1` | 2 from `second` | `[1,2,3,4]` |

Expected final array: `[1,2,3,4]`.

For intersection, move only the pointer with the smaller value. On equality,
record the value and move both. For example,
`[1,2,2,4] ∩ [2,2,3] → [2,2]` when duplicates must be kept.

> **Merge Sorted Array in place** is a classic: writing from the **front** would
> overwrite unprocessed `first` values; writing from the **back** (largest first)
> uses the free tail space safely. A frequently-missed trick.

**One more use: is one text hidden inside another, in order?** Is `"ace"` a subsequence of `"abcde"`? Walk through the long
text with one position, and advance the position in the short one whenever the letters match. `a` matches, `b` does not, `c`
matches, `d` does not, `e` matches: yes.

```kotlin
fun isSubsequence(short: String, long: String): Boolean {
    var matched = 0
    for (character in long)
        if (matched < short.length && short[matched] == character) matched++
    return matched == short.length
}
```

Taking the *earliest* match is always safe. Any solution that uses a later `a` still works if you swap in the earlier one,
because that leaves at least as much text for the rest. Swapping a choice into someone else's solution without breaking it
is a standard way to justify a choice, called an **exchange argument**; [chapter 16](16-greedy.md) builds on it.

**⏱️ Complexity.** O(n + m) time; O(1) extra for the in-place merge (output aside).

**🎯 How to recognise it.** "Merge / intersect **sorted** sequences", "merge step of
merge sort", "combine k sorted lists" (heap generalisation, see
[heaps](12-heaps-and-priority-queues.md)).

**🐛 Bugs & edge cases.** In-place merge must go back-to-front. Intersection with
duplicates: LC 350 keeps multiplicity (advance both on tie), LC 349 wants unique
(skip dups). One array exhausted before the other.

**🎤 How interviewers probe it.** *"Merge k sorted lists?"* (LC 23) → min-heap of heads, O(N
log k). *"Intersection preserving counts?"* → advance both on equal (LC 350);
unsorted → hashmap of counts.

> 🏭 **Where this is actually used.** This is the merge step of external sort, so it
runs whenever a database sorts more data than fits in memory, and it is how
log-aggregation tools interleave timestamped files into one stream. Search engines
intersect sorted posting lists the same way to answer multi-term queries.

> 📖 **Go deeper:** [Merge Sorted Array (LC 88)](https://leetcode.com/problems/merge-sorted-array/) ·
> [Heaps & priority queues](12-heaps-and-priority-queues.md) ·
> [In-place algorithms](https://en.wikipedia.org/wiki/In-place_algorithm)

---

## Fixed-size sliding window

### A window of constant width k, slid in O(1) per step

A **window** is a run of consecutive elements that you are currently looking at, from `left` to `right`, together with a small
summary of what is inside it. The [step-count example](02-problem-solving-framework.md#a-first-worked-example) was a window of
fixed size, and it was derived there from the slow version. This section states the general form.

**In one line.** Maintain a window summary, such as a sum or frequency count, over
exactly `k` consecutive elements. To slide, **add the entering element and remove
the leaving one** — no re-scan.

> 🌍 **Real-world analogy.** A moving average on a stock chart. To get the next 5-day
average you don't re-add five prices — you add today's and drop the price from five
days ago, which was the oldest in the old average. One in, one out.

**🧠 Why it works.** The window `[i, i+k)` and `[i+1, i+k+1)` share `k−1`
elements. Recomputing from scratch wastes that shared work (O(k) per step, O(nk)
total). Instead, update the summary: a sum uses `+arriving − leaving`, and a
frequency map uses one increment and one decrement. Each slide is O(1), so the
whole scan is O(n). The invariant is: **the summary always describes exactly the
current `k`-wide window.**

```mermaid
flowchart LR
    W1["window [i, i+k)"] -->|"+ numbers[i+k],  − numbers[i]"| W2["window [i+1, i+k+1)"]
    W2 --> N["O(1) update, no re-scan"]
```

**Kotlin template.**

```kotlin
// Max sum of any k consecutive elements — the canonical fixed window.
fun maxSumK(numbers: IntArray, k: Int): Long {
    require(k in 1..numbers.size) { "k must be between 1 and numbers.size" }
    var sum = 0L
    for (i in 0 until k) sum += numbers[i]        // first window
    var best = sum
    for (i in k until numbers.size) {
        sum += numbers[i].toLong() - numbers[i - k].toLong() // slide: one in, one out
        best = maxOf(best, sum)
    }
    return best
}
```

**Question signals and legal conditions.** Look for "exactly `k` consecutive
items." The window state must support a cheap add and remove. Sums and frequency
counts do; a maximum needs a monotonic deque because removing the old maximum is
not a simple subtraction.

**Numbered procedure.**

1. Reject or define behaviour for invalid `k` (`k <= 0` or `k > n`).
2. Build the state for the first `k` items.
3. Move one step: add the entering item and remove the item at `i-k`.
4. Update the answer from the new window state.

**State trace** for `numbers = [2,1,5,1,3]`, `k = 3`:

| window | update from previous | sum | best |
|--------|----------------------|-----|------|
| `[2,1,5]` | build first window | 8 | 8 |
| `[1,5,1]` | `+1 -2` | 7 | 8 |
| `[5,1,3]` | `+3 -1` | 9 | **9** |

Expected output: `9`.

- **⏱️ Complexity:** O(n) time, O(1) space (O(alphabet) if a frequency map rides along). Beats the O(nk) recompute.
- **🎯 How to recognise it:** "**subarray/substring of size exactly k**", "fixed-length window", "average / max / count over every k-window", "find all anagrams of length `|p|`" (fixed window + freq map, LC 438).
- **🐛 Bugs & edge cases:** `k > n`; forgetting to seed the first window before sliding; using `Int` where the window sum overflows (use `Long`); the leaving index is `i − k`, not `i − k − 1`.

**🎤 How interviewers probe it.** *"Now the window size varies with a constraint."* →
switch to the variable window below. *"Sliding window **maximum** (not sum)?"* → a
monotonic deque (LC 239) — a different tool.

> 🏭 **Where this is actually used.** "Last 5 minutes" dashboard metrics are commonly
kept as a fixed window advanced one bucket at a time rather than re-summed. Audio and
video players buffer a fixed number of frames the same way — one frame in at the
front, one out at the back — and moving averages in charting libraries do exactly
the `+arriving − leaving` update shown above.

> 📖 **Go deeper:** [Kotlin · `windowed(size, step)`](https://kotlinlang.org/docs/collection-operations.html) ·
> [Minimum queue / sliding-window minimum (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) ·
> [Prefix sums (1D)](04-arrays-and-strings.md#prefix-sums-1d)

---

## Variable-size sliding window

### Grow the right, shrink the left to maintain a constraint

**The problem.** In `[2,1,3,1]`, what is the longest run of consecutive values whose sum is at most 5? The length is no longer
given; it is what we are asked for.

**The slow way.** From each start, extend until the sum passes 5:

```text
start 0:  2, 3, 6 ✗          length 2
start 1:     1, 4, 5         length 3
start 2:        3, 4         length 2
start 3:           1         length 1
```

**What is repeated?** Start 0 already found that `2+1+3 = 6`. Start 1 adds `1 + 3` again, although it is just 6 − 2. More than
that: from start 0 we know `1 + 3` fits inside 6, and it turns out to fit the limit, so start 1 never needs to look at a run
shorter than that one. When we move the left end, the right end can stay where it is.

**In one line.** Expand the window by advancing `right`; whenever the window
**violates** the constraint, advance `left` until it's valid again — recording the
best valid (or counting) as you go.

> 🌍 **Real-world analogy.** Filling a moving bus that has a rule (say, "at most 3
standing passengers"). You keep letting people on at the back (`right`); the moment
the rule breaks, you make people get off at the front (`left`) until it holds again.
The bus never reverses; everyone boards once and alights once.

**🧠 Why it works — the universal template.** For a longest-window problem with an
upper limit, shrinking stops at the earliest valid `left`. Therefore
`[left,right]` is the longest valid window ending at `right`; starting earlier
would be invalid. Expanding `right` may break the rule, and shrinking `left`
restores it. This depends on the **monotonicity property** below. Without it, the
template can return a wrong answer.

```mermaid
flowchart TD
    A["right++ (include numbers at right)"] --> B{"window valid?"}
    B -->|no| C["left++ (shrink) until valid"]
    C --> B
    B -->|yes| D["update answer<br/>(longest or count)"]
    D --> A
```

For a *shortest* window the inner loop runs while the window is **good enough**, not while it is broken; the code for that form follows
the trace.

**Kotlin template (the one skeleton to remember).** The three numbered comments are
the whole skeleton; everything else is filled in per problem. Here it is filled in
for the concrete rule the trace below uses — *longest window whose sum stays within
a limit* — so you can run it rather than squint at a placeholder.

```kotlin
// Longest window whose sum stays <= limit. Values and limit are non-negative, so the rule is
// monotone and a forward-only sweep is correct (see the next section for why).
fun longestWindowWithSumAtMost(numbers: IntArray, limit: Long): Int {
    require(limit >= 0L) { "limit must be non-negative so an empty window (left > right) is valid" }
    var left = 0
    var sum = 0L        // window state: the sum of numbers[left]..numbers[right]
    var best = 0
    for (right in numbers.indices) {
        sum += numbers[right]                    // 1) include numbers[right] in the state
        while (sum > limit) {                    //    window INVALID → shrink
            sum -= numbers[left]                 // 2) exclude numbers[left] from the state
            left++
        }
        best = maxOf(best, right - left + 1)     // 3) [left, right] is valid → record
    }
    return best
}
```

To reuse this skeleton across longest/count problems, update the state operations in lockstep: how `numbers[right]` enters the state (step 1), what makes the window invalid in the `while` test, how `numbers[left]` leaves the state (step 2), and how a valid window is recorded (step 3 — or inside the `while` loop for shortest-window problems). The forward-only movement of `left` and `right` stays identical.

**Question signals and legal conditions.** Use this for a longest, shortest, or
counted contiguous interval whose validity changes predictably when items enter or
leave. For sum limits, values usually need to be non-negative. If negatives are
allowed, check the monotonicity section before using the template.

**Numbered procedure.**

1. Move `right` forward and add `numbers[right]` to the state.
2. *Longest or count:* while the window is invalid, remove `numbers[left]` and move `left` forward. Then record the
   length, or count all valid starts.
3. *Shortest:* instead of step 2, while the window **is** valid, record its length, then remove `numbers[left]` and move
   `left` forward.

**State trace** on `longestWindowWithSumAtMost([2,1,3,1], limit = 5)`:

| `right` / value | sum after add | shrink step | valid window | best length |
|-----------------|---------------|-------------|--------------|-------------|
| `0 / 2` | 2 | none | `[2]` | 1 |
| `1 / 1` | 3 | none | `[2,1]` | 2 |
| `2 / 3` | 6 | remove 2 → sum 4, `left=1` | `[1,3]` | 2 |
| `3 / 1` | 5 | none | `[1,3,1]` | **3** |

Returns `3`. ✓

**Complexity.** O(n) time because `right` moves `n` times and `left` also moves at
most `n` times in total. Space is O(1) for a sum, or O(number of distinct values)
for a frequency map.

**The other two forms, in code.** Two small changes turn "longest" into "shortest" or "how many". All values must still be
non-negative.

```kotlin
// Shortest run with sum >= target, or 0 if there is none.
fun shortestWindowWithSumAtLeast(numbers: IntArray, target: Long): Int {
    require(target > 0)
    var left = 0; var sum = 0L; var best = Int.MAX_VALUE
    for (right in numbers.indices) {
        sum += numbers[right]
        while (sum >= target) {                  // still good enough: record, then try shorter
            best = minOf(best, right - left + 1)
            sum -= numbers[left++]
        }
    }
    return if (best == Int.MAX_VALUE) 0 else best
}

// How many runs have sum <= limit?
fun countWindowsWithSumAtMost(numbers: IntArray, limit: Long): Long {
    require(limit >= 0)
    var left = 0; var sum = 0L; var count = 0L
    for (right in numbers.indices) {
        sum += numbers[right]
        while (sum > limit) sum -= numbers[left++]
        count += right - left + 1                // runs ending here: start at left, left+1, …, right
    }
    return count
}
```

On `[2,1,3,1]`, the first with target 4 returns 2 (for `[1,3]` or `[3,1]`). The second with limit 5 adds 1, 2, 2 and 3, giving 8:
of the ten runs, only `[2,1,3]` and the whole array are over 5. To count runs with sum *at least* some positive target, count all
`n(n+1)/2` runs (as a `Long`) and subtract those with sum at most `target − 1`.

> The three variants are just *which line changes*: **longest** valid window updates
> in step 3 (shrink only while invalid); **shortest** valid window updates *inside*
> the shrink loop (shrink while still valid, recording each time); **count** of valid
> windows adds `right − left + 1` per position (each new right contributes that many
> valid windows ending at it).

> 🏭 **Where this is actually used.** A sliding-window rate limiter is precisely this
loop: requests enter at `right`, requests older than the window are evicted at
`left`, and the "constraint" is the request cap. TCP's sender keeps a similar interval of
bytes in flight: new data enters at the right, and acknowledged data leaves at the left.

> 📖 **Go deeper:** [Two pointers (USACO Guide)](https://usaco.guide/silver/two-pointers) ·
> [The monotonicity requirement](#the-monotonicity-requirement-the-crux) ·
> [Prefix sums (1D)](04-arrays-and-strings.md#prefix-sums-1d)

---

## ⏱ Amortised analysis: why a nested `while` is still O(n)

**The apparent paradox.** Sliding-window and two-pointer code often has a `for`
loop with a **nested `while`** — which *looks* O(n²). It isn't. **Both pointers only
ever move forward, and each moves at most `n` times total across the entire run.**

**"Amortised" means averaged over the whole run**, not per step. An amortised O(1)
step may occasionally be expensive, as long as those expensive steps are paid for by
cheap ones and the *total* across `n` steps stays O(n). It is a statement about the
whole sequence of operations, never about any single one.

> 🌍 **Real-world analogy.** A monthly travel pass. One journey might be a three-hour
trip across the city and another a single stop, but you paid once for the month, so
the cost *per journey* is the monthly fee divided by however many trips you took —
not the price of the longest trip multiplied by the number of days. Charging the
worst trip to every day is exactly the mistake "`for` × `while` = O(n²)" makes.

**🧠 The argument (aggregate method).** Charge the work to pointer movements.
`right` advances exactly `n` times (once per `for` iteration). `left` advances only
inside the `while`, and it can never pass `right + 1` (an empty window), so across *all* iterations it
advances at most `n` times **in total** — not `n` times *per* outer step. Total
pointer movements ≤ `2n` → **O(n)**. The inner `while` doesn't multiply the cost; it
just redistributes a fixed budget of `left`-advances. This is the same amortised
reasoning behind [dynamic-array appends](04-arrays-and-strings.md#dynamic-array-growth--amortised-o1-append)
and the [cyclic sort's](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick)
nested loop.

**Count the inner iterations yourself.** Run
`longestWindowWithSumAtMost([5,1,1,5,1,1], limit = 5)` and tally how many times the
`while` body actually executes:

| `right` | sum after add | inner `while` iterations | `left` after | running total of inner steps |
|---------|---------------|--------------------------|--------------|------------------------------|
| 0 | 5 | 0 | 0 | 0 |
| 1 | 6 | 1 | 1 | 1 |
| 2 | 2 | 0 | 1 | 1 |
| 3 | 7 | 2 | 3 | 3 |
| 4 | 6 | 1 | 4 | **4** |
| 5 | 2 | 0 | 4 | **4** |

The worst single step ran the inner loop twice, but the **total** over all six steps
is 4 — and 4 is simply where `left` finished. That is the whole proof made concrete:
the running total of inner iterations is always exactly `left`, and `left` can never
pass `n`. Six outer steps plus four inner steps is `O(n)`, not `6 × 6`.

```mermaid
flowchart LR
    R["right: 0 → n-1<br/>(n moves)"] --- L["left: 0 → at most n<br/>(≤ n moves TOTAL)"]
    L --> T["total ≤ 2n moves → O(n)"]
```

**🤔 In plain English.**

| Looks like | Actually | Reason |
|------------|----------|--------|
| `for` × `while` = O(n²) | O(n) | `left` has a *global* budget of n advances, not per-step |

**🎤 How interviewers probe it.** *"Your solution has a loop inside a loop — isn't
that O(n²)?"* → No: amortised O(n) because each pointer advances ≤ n times total.
Saying this crisply is a strong signal.

> 📖 **Go deeper:** [Dynamic array growth & amortised O(1) append](04-arrays-and-strings.md#dynamic-array-growth--amortised-o1-append) ·
> [Amortised analysis (Wikipedia)](https://en.wikipedia.org/wiki/Amortized_analysis) ·
> [Minimum queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html)

---

## The monotonicity requirement (the crux)

The variable window relied on one fact we have not examined: when the sum is too big, taking in more values cannot fix it, and
letting go of values can. That is true only because no value was negative. While a **fixed-size** window works even with negative numbers (because both pointers step in lockstep), a **variable-size** two-pointer sweep is correct **only when the constraint is monotone in the window** — and nothing crashes when it is not: you just get a wrong answer.

(**Monotone** means "changes in only one direction".)

**In one line.** A forward-only sweep is correct when *shrinking the window
can only help and growing it can only hurt* — because then `left` never has a reason
to go back.

> 🌍 **Real-world analogy.** A dimmer switch versus a switch wired by a prankster.
Turning a dimmer clockwise **always** brightens the room, so "turn until it is bright
enough" is a strategy — you never overshoot and have to double back. On the prankster's switch some clicks brighten and others darken, so a position you already walked past might have been the right one. A monotone constraint is the dimmer; negative numbers make it the prankster's switch.

**🧠 The property, stated precisely.** The two-pointer sweep (both pointers moving
only forward) is correct when: **for a fixed `right`, once the window becomes valid
by shrinking `left`, it *stays* valid — and once invalid, extending `right` keeps it
invalid until you shrink.** Equivalently, "**shrinking the window can only move you
*toward* validity, and growing it can only move you *away*** (for an upper-bound
constraint), or vice-versa." When this holds, `left` never needs to move backward —
so a single forward sweep suffices.

> 💡 **Why that licenses a forward-only `left`:** Suppose for `right` the earliest valid start is `left`. Now advance to `right + 1`. The window only got bigger, so every start *before* `left` was already invalid and adding an element cannot have rescued it. The new earliest valid start is therefore at `left` or later — never earlier. That single fact is what makes the whole sweep O(n) instead of O(n²), and it is false the moment the constraint stops being monotone.

Concretely, for **"longest subarray with sum ≤ k"** on **non-negative** numbers:

- Growing the window (`right++`) adds a **non-negative** value → sum **only
  increases** → moves *away* from `sum ≤ k`.
- Shrinking (`left++`) removes a non-negative value → sum **only decreases** → moves
  *toward* validity.

That monotonic relationship is exactly what lets `left` chase `right` forward
without ever backtracking. **The technique is correct because the constraint is
monotone in the window.**

**Legality check before coding.**

1. Write the rule that makes a window valid.
2. Ask what adding the next right item can do to that rule.
3. Ask what removing the left item can do.
4. Use a plain sliding window only if those changes are predictable and `left`
   never needs to move backward.

### ⚠ The counterexample: negatives break it

Take **"shortest subarray with sum ≥ K"** with **negative** numbers allowed
(this is LC 862, and it is famously **not** solvable by a plain sliding window).

`numbers = [84, -37, 32, 40, 95]`, `K = 167`. True answer: `[32, 40, 95]` = 167, length
**3**.

Trace a naive "expand `right`; while `sum ≥ K` record length and shrink `left`":

| right | element | window sum | `sum ≥ 167`? | action | recorded min |
|-------|---------|-----------|--------------|--------|--------------|
| 0 | 84 | 84 | no | grow | — |
| 1 | −37 | 47 | no | grow | — |
| 2 | 32 | 79 | no | grow | — |
| 3 | 40 | 119 | no | grow | — |
| 4 | 95 | 214 | yes | record len 5, shrink: −84 → 130 `<K`, stop | **5** |

The sweep reports **5**, missing the length-**3** answer `[32,40,95]`.

**Where exactly monotonicity dies.** Watch the sum of the window that starts at
index `0` as `right` advances:

| window growing from index 0 | sum | direction |
|-----------------------------|-----|-----------|
| `[84]` | 84 | — |
| `[84,−37]` | **47** | ⬇ **fell** |
| `[84,−37,32]` | 79 | ⬆ rose |
| `[84,−37,32,40]` | 119 | ⬆ rose |
| `[84,−37,32,40,95]` | 214 | ⬆ rose |

The sum **fell** from 84 to 47 when `−37` entered. Growing the window did not move
it in one direction, so "keep growing until the sum is big enough, then shrink"
is no longer a valid search — the dimmer has become the prankster switch.

**Why the answer is lost:** when the sweep finally reached `right = 4` it shrank
`left` from 0 to 1, saw the sum drop below `K`, and stopped. The shrink loop stops as soon as `sum < K`, so it never tries removing `−37` (which would actually increase the sum), and `left` can never go
*forward* to 2 and re-test later because the outer loop has no `right` left to advance.
The window starting at index `2` — the actual answer — is never formed at all. The
forward-only `left` **failed to reach a valid answer**, so the technique is simply wrong
here.

**The correct tool** for "subarray sum with negatives" is **prefix sums** — either a
[hashmap for exact sums](04-arrays-and-strings.md#subarray-sum-equals-k-with-a-hashmap)
or a **monotonic deque over prefix sums** for "shortest ≥ K" (LC 862).

```mermaid
flowchart TD
    Q{"Is the constraint MONOTONE<br/>in the window?"} -->|"yes (e.g. non-neg sum ≤ k,<br/>distinct-count ≤ k)"| SW["Sliding window ✓ O(n)"]
    Q -->|"no (e.g. sum with negatives)"| PS["Prefix sums + hashmap / monotonic deque"]
```

**🤔 In plain English.**

| Constraint | Monotone? | Right tool |
|------------|-----------|-----------|
| sum ≤ k, **non-negative** values | ✅ grow raises sum, shrink lowers it | variable sliding window |
| at most k **distinct** chars/values | ✅ grow can only add distinct, shrink can only remove | variable sliding window |
| product < k, **positive integers (`≥ 1`)** | ✅ multiplying/dividing by `≥ 1` is monotone | variable sliding window (LC 713) |
| sum ≥ k with **negative** values | ❌ growth not monotone | prefix sums + deque (LC 862) |
| exactly-k-sum with negatives | ❌ | prefix + hashmap (LC 560) |

**🎯 How to recognise the trap.** The instant a problem allows **negative numbers**
(or sign-changing operations) with a **sum-based** constraint, *distrust* the
sliding window and reach for prefix sums. If the constraint is about **counts /
distinct elements / non-negative sums / products of positives**, the window is
sound.

**🐛 Bugs & edge cases.**
- Applying a window to a **sum-with-negatives** problem — the silent wrong answer
  above. **The #1 sliding-window bug.**
- Shrinking with the wrong loop condition (`while invalid` for longest vs
  `while still valid` for shortest).
- Updating the answer at the wrong place (inside vs after the shrink loop).
- Forgetting to remove `numbers[left]` from the window state before `left++`.

**🎤 How interviewers probe it.**
- *"Would your sliding window work if the array had negatives?"* → No, for sum
  constraints; explain the monotonicity break (a *classic* Google/Meta gotcha).
- *"Prove the left pointer never needs to move backward."* → monotonicity: shrinking
  only helps, so a valid window for `right` starts at some `left ≥` the previous
  `left`.
- *"Shortest subarray with sum ≥ K, negatives allowed?"* → prefix sums + monotonic
  deque, not a window (LC 862).

> 🏭 **Where this is actually used.** This is the check an engineer makes before
trusting a windowed aggregate in production. A total over the last five minutes can always be slid, even for
signed values, because its length is fixed. "The longest period in which the net change stayed under a limit" cannot when
credits and debits mix; that needs running totals instead.

> 📖 **Go deeper:** [Subarray-sum-equals-k with a hashmap](04-arrays-and-strings.md#subarray-sum-equals-k-with-a-hashmap) ·
> [Monotonic queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) ·
> [Prefix sums (USACO Guide)](https://usaco.guide/silver/prefix-sums)

---

## Window with a frequency map

### Variable window carrying a hashmap / count array

**In one line.** When the constraint is about **character/element composition**
("no repeats", "cover all of `pattern`", "at most k distinct"), the window state is a
**frequency map**, updated `+1` on entry and `−1` on exit.

> 🌍 **Real-world analogy.** A nightclub door with a tally sheet. The bouncer does not
re-count the whole room every time someone arrives — they add a mark when a person
enters and rub one out when a person leaves, so the sheet always describes exactly
who is inside right now. "Are there too many people in red shirts?" is then a glance
at the sheet, not a headcount.

**🧠 Why it works.** "Number of different values" and "required character counts"
change predictably as the window grows or shrinks. Adding can introduce a new value
or satisfy a requirement; removing can undo it. A map plus a small counter answers
"is the window valid?" in O(1), so the whole sweep stays O(n).

**Choose the smallest state that answers validity.**

| Question | State | What changes when `right` enters? | What changes when `left` leaves? |
|----------|-------|-----------------------------------|----------------------------------|
| no repeated character | `char → last index` | jump `left` past the old index if it is still inside | no count removal needed |
| at most `k` different values | frequency map; map size = distinct count | increase one count | decrease it; remove the key at zero |
| cover every character of `pattern` | `need`, `window`, and satisfied-type count | a type may become fully satisfied | a type may stop being satisfied |
| fixed-length anagram | count difference or two count arrays | add entering character | remove leaving character |

**Shared procedure.**

1. Add the new right character to the chosen state.
2. Update the small summary used for validity: last index, map size, or satisfied
   type count.
3. For a longest window or a count, move `left` until the rule holds again, then record.
4. For a shortest window, record and move `left` for as long as the rule holds.

The first row of the table is worked in full, with code and two traces, in
[Worked problem 4](#-worked-4-longest-substring-without-repeating-characters-).
The second row, **at most k different characters**, is written out here, because the
[exactly-k trick](#the-exactly-k--atmostk--atmostk1-trick) is built on it. On `"eceba"` with `k = 2` it returns 3, for
`"ece"`; [chapter 02](02-problem-solving-framework.md#the-dry-run-table) traces that input.

```kotlin
// Longest substring with at most k distinct chars (LC 340).
fun atMostKDistinctLongest(text: String, k: Int): Int {
    require(k >= 0) { "k must be non-negative" }
    val count = HashMap<Char, Int>()
    var left = 0; var best = 0
    for (right in text.indices) {
        count.merge(text[right], 1, Int::plus)          // include
        while (count.size > k) {                        // invalid: too many distinct
            val leftChar = text[left]
            // merge returns the NEW count; a count of 0 must leave the map,
            // otherwise count.size keeps counting a character that has gone
            if (count.merge(leftChar, -1, Int::plus) == 0) count.remove(leftChar)
            left++
        }
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

### Minimum Window Substring — the `have == need` counter

**🧠 Why the counter works.** For "smallest window of `text` containing all of `pattern`",
track `need` (required counts from `pattern`) and a single integer `formed` = how many
distinct required chars are currently satisfied. When `formed == required` the
window is valid; then **shrink from the left while still valid**, recording the
minimum. The single counter avoids re-scanning the whole map each step → O(n).

The slow version, the code and a complete trace are in
[Worked problem 5](#-worked-5-minimum-window-substring-).

**⏱️ Complexity.** All O(n) time (each of `left`, `right` advances ≤ n). Space
O(alphabet) — O(1) for a fixed alphabet, O(|pattern|) for the need map.

**🎯 How to recognise it.** "Longest/shortest **substring** with [no repeats / at
most k distinct / containing all of pattern / at most k replacements]", "permutation /
anagram in a string" (fixed window + counts, LC 567/438).

**🐛 Bugs & edge cases.**
- Removing a char whose count hits 0 must delete the key, or `count.size` (distinct)
  is wrong.
- `formed`/`required` comparisons off by one; update the answer at the right spot
  (inside the shrink loop for *shortest*, after for *longest*).
- Empty `pattern` or `pattern` longer than `text` in Min Window.
- Unicode vs `IntArray(128)` — pick the map for arbitrary alphabets.

**🎤 How interviewers probe it.**
- *"Min window — why is it O(n) not O(n²) despite the inner while?"* → amortised:
  `left` advances at most n times total ([shown above](#-amortised-analysis-why-a-nested-while-is-still-on)).
- *"Permutation in string?"* → fixed-size window of `|p|` + count match (LC 567).
- *"At most k distinct vs exactly k distinct?"* → the subtraction trick below.

> 🏭 **Where this is actually used.** Log-deduplication and intrusion-detection systems
keep a frequency map over a recent window to answer "have I seen this signature too
often lately?" without rescanning the stream. The same `+1` on entry / `−1` on exit
bookkeeping backs per-user quota counters in rate limiters.

> 📖 **Go deeper:** [How a hash table actually works](05-hashing.md#how-a-hash-table-actually-works) ·
> [Kotlin · Collection operations](https://kotlinlang.org/docs/collection-operations.html) ·
> [Two pointers (USACO Guide)](https://usaco.guide/silver/two-pointers)

---

## The exactly-k = atMost(k) − atMost(k−1) trick

**In one line.** You can't slide a window for "**exactly** k" directly (it's not
monotone), but **"at most k"** *is* monotone — so compute
`exactly(k) = atMost(k) − atMost(k−1)`.

> 🌍 **Real-world analogy.** Suppose a queue of people and you want to know how many
are *exactly* 30 years old. Asking each person their age as the queue shifts is
fiddly. But two easy signs exist: "aged 30 or under" and "aged 29 or under". Count
the heads under each sign and subtract — everyone 29 or under was counted twice and
cancels, and only the 30-year-olds are left. Cumulative counts are easy; exact
counts are their difference.

**🧠 Deriving it, step by step.** Nothing here is magic; each step follows from the
one before.

1. **Why "exactly k" cannot be windowed directly.** A sliding window needs
   shrinking to move you *toward* validity. "Exactly k distinct" has a limit on
   **both** sides: `[1,3]` has exactly 2 distinct and is valid, but shrink once more
   to `[3]` and it has only 1 — invalid again, from the *other* direction. Validity
   flickers off at both ends, so there is no single stopping point for `left`. (You can keep two windows with different
   left ends, which is what subtracting two counts amounts to.)
2. **"At most k" has only one limit, so it is monotone.** Removing an element can
   only lower the distinct count, never raise it. Shrinking therefore always moves
   toward validity, `left` never backtracks, and the standard template applies.
3. **Classify every subarray by its exact distinct count `d`.** Each subarray has
   one, and only one, value of `d`.
4. **Ask which of the two counts each class lands in.** A subarray with `d ≤ k−1`
   satisfies both "≤ k" and "≤ k−1", so it is counted **twice** and cancels in the
   subtraction. A subarray with `d = k` satisfies "≤ k" but not "≤ k−1", so it is
   counted **once** and survives. A subarray with `d > k` satisfies neither and is
   never counted.
5. **Therefore the difference counts exactly the `d = k` subarrays** — which is the
   answer. `exactly(k) = atMost(k) − atMost(k−1)`.

**The cancellation, on every subarray of `[1,2,1]` with `k = 2`:**

| subarray | `d` | in `atMost(2)` | in `atMost(1)` | survives subtraction |
|----------|-----|----------------|----------------|----------------------|
| `[1]` | 1 | ✅ | ✅ | ❌ cancels |
| `[2]` | 1 | ✅ | ✅ | ❌ cancels |
| `[1]` (index 2) | 1 | ✅ | ✅ | ❌ cancels |
| `[1,2]` | 2 | ✅ | ❌ | ✅ |
| `[2,1]` | 2 | ✅ | ❌ | ✅ |
| `[1,2,1]` | 2 | ✅ | ❌ | ✅ |

Totals: `atMost(2) = 6`, `atMost(1) = 3`, so `exactly(2) = 6 − 3 = 3`. ✓ The three
survivors are precisely the rows with `d = 2`.

```mermaid
flowchart LR
    A["atMost(k):<br/>d ≤ k"] --- B["atMost(k-1):<br/>d ≤ k-1"]
    A -->|subtract| C["exactly k:<br/>d == k"]
    B --> C
```

**Kotlin template.**

```kotlin
// Subarrays with K Different Integers (LC 992)
fun subarraysWithKDistinct(numbers: IntArray, k: Int): Long =
    atMost(numbers, k) - atMost(numbers, k - 1)

private fun atMost(numbers: IntArray, k: Int): Long {      // Long: n values have n(n+1)/2 runs
    if (k < 0) return 0                // guards the atMost(k-1) call when k == 0
    val count = HashMap<Int, Int>()
    var left = 0; var result = 0L
    for (right in numbers.indices) {
        count.merge(numbers[right], 1, Int::plus)
        while (count.size > k) {
            val leftValue = numbers[left]
            if (count.merge(leftValue, -1, Int::plus) == 0) count.remove(leftValue)
            left++
        }
        result += right - left + 1     // every window ending at right with ≤ k distinct
    }
    return result
}
```

**Numbered procedure.**

1. Count all subarrays with at most `k` distinct values.
2. Count all subarrays with at most `k-1` distinct values.
3. Subtract. Every subarray with fewer than `k` distinct values appears in both
   totals and cancels — as the table above shows row by row.

> 💡 The `result += right - left + 1` line is itself a mini-proof: with `[left, right]`
> the maximal valid window ending at `right`, **every** subarray ending at `right`
> and starting in `[left, right]` is valid — that's `right − left + 1` of them.

**⏱️ Complexity.** Two O(n) passes → **O(n)** time, O(k) space.

**🎯 How to recognise it.** "**Exactly** k distinct / exactly k odds / exactly k
[property]" where "at most" is easy but "exactly" isn't → subtract two at-mosts.
(LC 992, LC 1248 "Count Number of Nice Subarrays".)

**🐛 Bugs & edge cases.** `atMost(k−1)` with `k = 0` → guard `k < 0` returns 0.
Counting (not longest) uses `result += right − left + 1`.

**🎤 How interviewers probe it.** *"Count subarrays with exactly k odd numbers?"* →
map odd→1/even→0, `atMost(k) − atMost(k−1)` (LC 1248). *"Why can't you window
'exactly k' directly?"* → not monotone; "at most" is.

> 🏭 **Where this is actually used.** This is the analytics idiom of "cumulative
buckets, then difference": dashboards store *at-most* totals (requests under 100 ms,
under 200 ms) and subtract adjacent buckets to get the exact band. Histogram and
percentile backends are built on the same cancellation.

> 📖 **Go deeper:** [Window with a frequency map](#window-with-a-frequency-map) ·
> [Prefix sums (USACO Guide)](https://usaco.guide/silver/prefix-sums) ·
> [Subarrays with K Different Integers (LC 992)](https://leetcode.com/problems/subarrays-with-k-different-integers/)

---

## Two pointers vs sliding window vs prefix sum

All three use indices, but each stores different information.

| Technique | State meaning | Legal when | Best for | Why another choice loses |
|-----------|---------------|------------|----------|--------------------------|
| **Two pointers** | Two possible positions, or read/write positions | A comparison safely removes one endpoint, or each item is consumed once | Sorted pair/triple search, merging, in-place partition, container/rain problems | A window is unnecessary when you do not need a running sum, count, or map for one interval |
| **Sliding window** | Sum, counts, or map for the current interval `[left,right]` | Adding/removing is cheap **and** growing/shrinking changes validity in one direction | Longest/shortest/count windows with different-value limits, required items, or positive-sum rules | Prefix sums do not directly track “no repeats” or required character counts |
| **Prefix sum (+ map/deque)** | Total up to each boundary; a subarray value is the difference of two totals | Negative values break window movement, or you need an exact sum | Exact-sum counts, range sums, shortest sum with negatives | A forward-only window may remove a start that becomes useful later |

**Fast test.**

1. Are you choosing between possible endpoints in sorted data? → two pointers.
2. Are you maintaining a valid contiguous interval whose state updates one-in /
   one-out? → sliding window.
3. Can negative values make a longer interval smaller, or do you need an exact sum?
   → prefix sums, often with a map or a deque kept in increasing/decreasing order.

> A sliding window is one kind of two-pointer sweep. The important extra rule is
> that it stores state for one interval, and moving the boundaries must change
> validity in a predictable direction.

---

## Question decoding

First decide what each index does. It may point to a possible answer, mark one end
of the current window, or mark a prefix used in a prefix-sum difference. This
simple check prevents choosing the wrong pattern.

**The words this chapter used**, collected in one place:

| Term | What it means here |
|------|--------------------|
| **contiguous** | Elements that sit next to each other with no gaps — `[2,1,5]` inside `[9,2,1,5,4]`. |
| **subarray / substring** | A *contiguous* slice. **Subsequence** keeps order but may skip items, so it is not itself a window. |
| **window** | The slice `[left, right]` you are currently looking at, plus a small summary of it. |
| **expand / shrink** | Move `right` forward to let one element *in*; move `left` forward to push one element *out*. |
| **invariant** | A fact that is still true after every pointer move, e.g. "the window holds no repeated character". |
| **monotone** | Changes in only one useful direction. With non-negative values, expanding can only raise the window sum, never lower it. |
| **frequency map** | A `value → how many times it is in the window` counter, bumped `+1` on entry and `−1` on exit. |
| **amortised** | "Averaged over the whole run." A step that is occasionally slow is still cheap *on average* — see [the analysis section](#-amortised-analysis-why-a-nested-while-is-still-on). |
| **two pointers vs fast-slow** | Two pointers may start at opposite ends and converge; **fast-slow** start together and move the same way at different speeds. |

| Decode | Questions to ask | Consequence |
|--------|------------------|-------------|
| **Inputs** | Sorted array, unsorted array, string, two sorted sequences, or linked structure? | Sorted order may let one comparison remove many choices. A contiguous array/string may support a window. |
| **Expected return/output** | Pair/triplets, maximum length/area, shortest covering window, subarray count, or changing the input array directly (in place)? | Decide whether to stop on a match, update a best answer, add `right-left+1`, or write through `slow`. |
| **Guarantees** | Positive/non-negative values? Fixed window size? Sorted? Unique result? Small alphabet? | These facts may make window validity monotone or make each state update O(1). |
| **Constraint clues** | Would checking every pair or subarray cost O(n²)? Is O(n) expected? | Look for pointers that only move forward and never need to undo a safe decision. |
| **Legality conditions** | Does moving a pointer remove only impossible choices? Does shrinking always move the window toward valid? | If not, do not use a plain window. Try prefix sums (running totals), hashing, a double-ended queue (`deque`), or dynamic programming. |
| **Target complexity** | O(n), O(n log n) including sorting, O(m+n), O(1) extra space? | Include sorting time and any map/count-array space. |
| **Initial candidates** | Opposite pointers, slow/fast, fixed window, variable window, prefix sum, or a deque kept in increasing/decreasing order? | Choose by how the state must change, not just because the prompt says “subarray.” |

The diagram shows fixed windows and the *longest / at most* form. For the *shortest* form the loop is the other way round: while the
window is good enough, record it and then remove from the left.

```mermaid
flowchart TD
    A["include numbers at right"] --> B{"fixed width?"}
    B -->|yes| C["once right >= k:<br/>remove numbers at right-k"]
    B -->|no| D{"over the limit?"}
    D -->|yes| E["remove numbers at left, left++"]
    E --> D
    D -->|no| F["record or count valid window"]
    C --> H{"full width?<br/>right >= k-1"}
    H -->|yes| F
    H -->|no| G
    F --> G["right++"]
    G --> A
```

This shows the state change. `right` adds one item. `left` removes items only when
they are too old or make the window invalid. The stored sum, counts, or map must
always match the current interval exactly.

---

## 📋 Problem set — Two Pointers & Sliding Window

⭐ = do these first. Six problems are worked end to end; the rest are drill cards that explain the idea and leave the code to
you.

> Before reading any solution below, write its four-line contract yourself: what you
> are given, what you must return, the brute force, and the target complexity. Then
> compare.

### 🧩 Worked: 1. Container With Most Water ⭐

🔗 **[LeetCode 11 · Container With Most Water](https://leetcode.com/problems/container-with-most-water/)** — *Medium* — the cleanest "prove the greedy pointer move" problem.

**The question.** Board heights are `[1,8,6,2,5,4,8,3,7]`, one unit apart. Choose two boards so that the water held between them is
as large as possible. The water level is set by the shorter board, so the amount is *shorter height × distance*. The answer is 49:
the boards at positions 1 and 8, `min(8, 7) × 7`.

**The slow way.** Compute the area for every pair: O(n²).

```kotlin
fun maxAreaSlow(heights: IntArray): Int {
    var best = 0
    for (left in heights.indices)
        for (right in left + 1 until heights.size)
            best = maxOf(best, minOf(heights[left], heights[right]) * (right - left))
    return best
}
```

**What is wasted?** Start from the widest pair: positions 0 and 8, heights 1 and 7, area `1 × 8 = 8`. Now keep the short board (height
1) and try any other partner. The distance can only shrink, and the level can never rise above 1. So no other pair containing
position 0 can beat 8. The slow version computes seven of them. After one comparison, position 0 can be dropped for good.

That argument never used the particular numbers: **of the current two boards, the shorter one has already had its best partner.** Drop
it and repeat. Sorting is not an option here, because the distances depend on the original positions. Nor does knowing the tallest board on each side
help, as it will in the rainwater problem: height alone ignores the distance.

```kotlin
fun maxArea(heights: IntArray): Int {
    var left = 0; var right = heights.size - 1; var best = 0
    while (left < right) {
        best = maxOf(best, minOf(heights[left], heights[right]) * (right - left))
        if (heights[left] < heights[right]) left++ else right--
    }
    return best
}
```

**Correctness invariant.** Before each loop, the largest area is either already in
`best` or belongs to a pair inside `[left,right]`. Removing the shorter endpoint is
safe: every future pair using it has less width and cannot have a taller limiting
side.

**Kotlin/state walkthrough.**
1. Start with maximum width and compute the current bottleneck height and area.
2. Update `best` if this area is larger.
3. Advance only the shorter side; width falls, so only replacing the bottleneck
   with a taller line can improve the answer.

**Dry run** on `[1, 8, 6, 2, 5, 4, 8, 3, 7]`:

| left | right | heights[left] | heights[right] | area | move |
|----|----|---------------|----------------|------|------|
| 0 | 8 | 1 | 7 | 8 | left++ (1<7) |
| 1 | 8 | 8 | 7 | **49** | right-- (8>7) |
| 1 | 7 | 8 | 3 | 18 | right-- |
| 1 | 6 | 8 | 8 | 40 | right-- (equal: either may go) |
| 1 | 5 | 8 | 4 | 16 | right-- |
| 1 | 4 | 8 | 5 | 15 | right-- |
| 1 | 3 | 8 | 2 | 4 | right-- |
| 1 | 2 | 8 | 6 | 6 | right--, and they meet |

Answer **49**. ✓

**Complexity.** O(n)/O(1). **Why:** the move rule discards only provably-inferior
containers, preserving the optimum inside `[left, right]`.

**Variants.** Trapping Rain Water (below) also converges two pointers, but it sums
water over *every* interior column instead of picking one best pair. Trapping Rain
Water II (LC 407) moves the same idea to a 2D grid where "the lower of two walls"
becomes "the lowest cell on the boundary", so a min-heap replaces the pointers.

---

### 🧩 Worked: 2. 3Sum ⭐

🔗 **[LeetCode 15 · 3Sum](https://leetcode.com/problems/3sum/)** — *Medium* — the archetypal "sort then two-pointer with dedup" problem.

**The question.** Find every different set of three values, at three different positions, that adds to zero. `[-1,0,1,2,-1,-4]`
gives `[[-1,-1,2],[-1,0,1]]`. A set is listed once even if its values occur several times.

**The slow way.** Three nested loops, plus a set to remove repeats: O(n³).

**What is repeated?** Fix the first value, say −1. The two inner loops are now looking for *a pair that adds to 1*. That is a problem
we have solved: if the array is sorted, closing in from both ends does it in O(n). The order of the input does not matter here, so we
may sort. One pair search for each first value gives O(n²).

**Avoiding repeats.** Sorting helps a second time, because equal values now sit side by side. If the first value is the same as the
one just used, it would find the same sets again, so skip it. After recording a set, step both positions past equal neighbours for the
same reason. And once the first value is positive, stop: three positive numbers cannot add to zero.

Using a hash set for the inner pair search is also O(n²) on average and avoids sorting, but it needs O(n) extra memory and removing repeats is harder to get
right.

```kotlin
fun threeSum(numbers: IntArray): List<List<Int>> {
    numbers.sort()
    val result = ArrayList<List<Int>>()
    for (i in 0 until numbers.size - 2) {
        if (numbers[i] > 0) break
        if (i > 0 && numbers[i] == numbers[i - 1]) continue
        var left = i + 1; var right = numbers.size - 1
        while (left < right) {
            val sum = numbers[i].toLong() + numbers[left].toLong() + numbers[right].toLong()
            when {
                sum < 0L -> left++
                sum > 0L -> right--
                else -> {
                    result.add(listOf(numbers[i], numbers[left], numbers[right]))
                    left++; right--
                    while (left < right && numbers[left] == numbers[left - 1]) left++
                    while (left < right && numbers[right] == numbers[right + 1]) right--
                }
            }
        }
    }
    return result
}
```

**Correctness invariant.** For one fixed `numbers[i]`, every pair outside `[left,right]`
has already been used or proved impossible. Because the array is sorted, only
`left++` can raise a small sum and only `right--` can lower a large sum. Skipping equal
values stops duplicate triplets.

**Kotlin/state walkthrough.**
1. Sort, skip a repeated fixed value, and stop once it is positive.
2. Compare the three-value sum; move `left` right to increase it or `right` left to
   decrease it.
3. On zero, emit the triplet, move both pointers, then cross adjacent duplicates
   before continuing.

**Dry run** on `[-1, 0, 1, 2, -1, -4]` → sorted `[-4,-1,-1,0,1,2]`:

| i | numbers[i] | left,right sweep | triplets |
|---|---------|-------------|----------|
| 0 | −4 | needs 4; max pair 1+2=3 | none |
| 1 | −1 | `left=2(-1), right=5(2)` → sum 0; emit. Then `left=3(0), right=4(1)` → sum 0; emit | [−1,−1,2], [−1,0,1] |
| 2 | −1 | dup of i=1 → skip | — |
| 3 | 0 | only pair `1+2` is positive; move `right`, then stop | none |

Answer `[[-1,-1,2], [-1,0,1]]`. ✓

**Complexity.** O(n²) time (outer × two-pointer), O(1) extra beyond output/sort.
**Why:** each fixed `i` runs a correct O(n) opposite-pointer sweep; dedup guarantees
uniqueness.

**Variants.** 3Sum Closest (LC 16) → track min `|sum−target|`. 4Sum (LC 18) → one
more outer loop → O(n³). 3Sum Smaller (LC 259) → count pairs `< target`.

---

### 🧩 Worked: 3. Trapping Rain Water ⭐

🔗 **[LeetCode 42 · Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/)** — *Hard* — the two-pointer O(1)-space version and why the smaller known maximum is safe to process.

**The question.** Columns have heights `[0,1,0,2,1,0,1,3,2,1,2,1]`. Rain fills the dips. How many units of water stay? The answer
is 6.

**Think about one column first.** At position 5 the height is 0. The tallest column anywhere to its left is 2, and the tallest to its
right is 3. Water rises until it spills over the lower of those two, so it stands at 2, and 2 units sit on this column. In general:

```text
water above a column = min(tallest up to here from the left, tallest from here to the right) − its own height
(both include the column itself, so the result is never negative)
```

**The slow way.** For each column, scan left and scan right for the two tallest: O(n²).

**What is repeated?** The scan to the left of position 6 looks at everything the scan for position 5 did, plus one more column. "The
tallest so far" is a running value, like the cheapest price in chapter 04. So make one pass from the left and one from the right, and
store both:

```kotlin
fun trapWithArrays(heights: IntArray): Int {
    if (heights.isEmpty()) return 0
    val leftMax = heights.copyOf()
    for (i in 1 until heights.size) leftMax[i] = maxOf(leftMax[i - 1], heights[i])
    val rightMax = heights.copyOf()
    for (i in heights.size - 2 downTo 0) rightMax[i] = maxOf(rightMax[i + 1], heights[i])
    return heights.indices.sumOf { i -> minOf(leftMax[i], rightMax[i]) - heights[i] }
}
```

That is O(n) time and O(n) memory, and in many interviews it is a complete answer.

**Can we drop the arrays?** The formula takes a *minimum*, so we need only the smaller of the two maxima, not both. Walk in from both
ends, keeping the tallest seen on each side. If the left maximum is 1 and there is already a column of height 2 somewhere on the right,
then the exact right maximum does not matter: the minimum is 1. So the side with the smaller maximum can always be settled now.

(There is also an O(n) solution that keeps a stack of columns waiting for a taller one on their right and fills the water in
horizontal layers. [Chapter 09](09-stacks-and-queues.md) teaches that kind of stack; for this problem its arithmetic is harder to explain.)

```kotlin
fun trap(heights: IntArray): Int {
    if (heights.isEmpty()) return 0
    var left = 0; var right = heights.size - 1
    var leftMax = heights[left]; var rightMax = heights[right]; var water = 0
    while (left < right) {
        if (leftMax <= rightMax) {
            left++; leftMax = maxOf(leftMax, heights[left]); water += leftMax - heights[left]
        } else {
            right--; rightMax = maxOf(rightMax, heights[right]); water += rightMax - heights[right]
        }
    }
    return water
}
```

**Correctness invariant.** `leftMax` and `rightMax` include the columns the two positions stand on, so no column ever adds a
negative amount. Every column outside `[left,right]` has its final amount in the total. The column where they meet is reached from both
sides, but one side stops only on its own tallest column, which holds no water, so nothing is counted twice. If `leftMax <= rightMax`, a right wall at least as high as
`rightMax` already exists, so the next left column is limited by `leftMax`. The
same reasoning works from the right.

**Kotlin/state walkthrough.**
1. Start with `leftMax` and `rightMax` equal to the two endpoint heights.
2. If `leftMax <= rightMax`, move `left` inward, update `leftMax`, and add the water
   above that new column.
3. Otherwise do the same from the right. Neither position ever moves back outwards.

**Dry run** on `[0,1,0,2,1,0,1,3,2,1,2,1]`, leaving out columns that add 0:

| resolved index | side | side max after update | water added | total |
|----------------|------|-----------------------|-------------|-------|
| 2 (`heights=0`) | left | 1 | 1 | 1 |
| 4 (`heights=1`) | left | 2 | 1 | 2 |
| 5 (`heights=0`) | left | 2 | 2 | 4 |
| 6 (`heights=1`) | left | 2 | 1 | 5 |
| 9 (`heights=1`) | right | 2 | 1 | **6** |

Every omitted resolved column adds `0`; the final total is **6**. ✓

**Complexity.** O(n) time, O(1) space. **Why:** the two positions only move towards
each other, at most `n − 1` moves in all, and each move settles one column.

**Variants.** Precomputed-arrays version (simpler to derive, O(n) space). Trapping
Rain Water II (2D, LC 407) → min-heap on the boundary. Container With Most Water
(different: no interior columns).

---

### 🧩 Worked: 4. Longest Substring Without Repeating Characters ⭐

🔗 **[LeetCode 3 · Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/)** — *Medium* — the canonical variable window + last-seen map.

**The question.** Find the length of the longest stretch of a string in which no character repeats. For `"abcabcbb"` it is 3
(`"abc"`).

**The slow way.** From each start, extend until a character repeats, using a set to notice it. That is O(n²) in the worst case.

```text
start 0:  a b c a✗        length 3
start 1:    b c a b✗      length 3
start 2:      c a b c✗    length 3
```

**What is repeated?** From start 0 we learnt that `b c` contains no repeat. Start 1 checks `b` and `c` again. The right end never has to
go back.

**A second saving.** At start 0 we stopped because of the second `a`, and the first `a` was at position 0. Any stretch that still
includes both is hopeless. So the left end can go straight to the position after the *earlier copy*, without passing through the starts
in between. All we need is the last position of each character: a map.

A repeat outside the current stretch must be ignored. That is what `it >= left` checks in the code, and the second trace shows why.

Two variations: keep *counts* instead of positions and move `left` one step at a time, which is also O(n) and adapts better to rules such
as "at most two copies"; or, for a small known alphabet, use an `IntArray` of last positions, filled with −1 at the start,
instead of a map, which is faster.

```kotlin
fun lengthOfLongestSubstring(text: String): Int {
    val lastIndex = HashMap<Char, Int>(); var left = 0; var best = 0
    for (right in text.indices) {
        val character = text[right]
        lastIndex[character]?.let { if (it >= left) left = it + 1 }
        lastIndex[character] = right
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

**Correctness invariant.** Before updating `best`, `[left,right]` has no repeated
character. `left` never moves backward. If the new character already exists in the
window, moving just past its old position is the smallest move that makes the
window valid again.

**Kotlin/state walkthrough.**
1. Read the previous index before overwriting it.
2. If that index is still inside the window, set `left = previous + 1`; an older
   occurrence outside the window is irrelevant.
3. Store the new last index and update `best` from the now-valid window length.

**Dry run** on `"abcabcbb"`:

| right | char | last seen | left | window | best |
|-------|------|-----------|------|--------|------|
| 0 | a | — | 0 | a | 1 |
| 1 | b | — | 0 | ab | 2 |
| 2 | c | — | 0 | abc | **3** |
| 3 | a | 0 ≥ 0 | 1 | bca | 3 |
| 4 | b | 1 ≥ 1 | 2 | cab | 3 |
| 5 | c | 2 ≥ 2 | 3 | abc | 3 |
| 6 | b | 4 ≥ 3 | 5 | cb | 3 |
| 7 | b | 6 ≥ 5 | 7 | b | 3 |

Answer **3**. ✓

**A second trace,** on `"abba"`, where an old copy must not pull `left` backwards:

| `right` / char | last seen | `left` after | stretch | best |
|---|---|---:|---|---:|
| 0 / a | – | 0 | `a` | 1 |
| 1 / b | – | 0 | `ab` | 2 |
| 2 / b | 1, inside | 2 | `b` | 2 |
| 3 / a | 0, before `left` | 2 | `ba` | **2** |

Without the check, `left` would jump back to 1 on the last row, and the stretch `bba` would be counted as valid.

**Complexity.** O(n) time, O(min(n, alphabet)) space. **Why:** `left` and `right`
each advance ≤ n times (amortised O(n)); distinctness monotone → window correct.

**Variants.** At most k distinct (LC 340): the rule loosens from "zero repeats" to
"at most k different characters", so the last-index jump is replaced by a frequency
map and a one-step shrink. At most **two** distinct (LC 159) is that same problem
with `k` fixed at 2. Longest Repeating Character Replacement (LC 424) changes the
rule again: the window may contain repeats provided `length − maxFrequency ≤ k`, so
the state gains a running maximum frequency.

---

### 🧩 Worked: 5. Minimum Window Substring ⭐

🔗 **[LeetCode 76 · Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/)** — *Hard* — the flagship "shrink-while-valid" window with a coverage counter.

**The question.** Find the shortest stretch of `text` that contains every character of `pattern`, including repeats, in any order. For
`"ADOBECODEBANC"` and `"ABC"` it is `"BANC"`. If there is none, return an empty string.

**The slow way.** Check every stretch, counting its characters each time: there are about `n²/2` stretches, each up to `n` long, so
recounting makes it O(n³).

**What is repeated?** Neighbouring stretches differ by one character, so the counts can be adjusted. And the rule is one-directional:
adding a character never stops a stretch from covering the pattern, and removing one never makes it start. So the forward-only window is
allowed: grow until the pattern is covered, then shrink while it stays covered, noting the shortest.

**The remaining cost.** After each step we must ask "is the pattern covered now?". Comparing all the counts each time would be repeated
work of its own. Only one count changed, so keep a single number, `formed`: how many *different* characters currently have enough
copies. It goes up only when a count reaches what is needed, and down only when it falls below. (For a small known alphabet, two `IntArray`s can replace the maps; the counter works the same
way.)

```kotlin
fun minWindow(text: String, pattern: String): String {
    if (pattern.isEmpty() || text.length < pattern.length) return ""
    val need = HashMap<Char, Int>(); for (character in pattern) need.merge(character, 1, Int::plus)
    val required = need.size; val window = HashMap<Char, Int>()
    var formed = 0; var left = 0; var bestLen = Int.MAX_VALUE; var bestStart = 0
    for (right in text.indices) {
        val character = text[right]; window.merge(character, 1, Int::plus)
        if (window[character] == need[character]) formed++
        while (formed == required) {
            if (right - left + 1 < bestLen) { bestLen = right - left + 1; bestStart = left }
            val leftChar = text[left]; window.merge(leftChar, -1, Int::plus)
            if (window[leftChar]!! < (need[leftChar] ?: 0)) formed--
            left++
        }
    }
    return if (bestLen == Int.MAX_VALUE) "" else text.substring(bestStart, bestStart + bestLen)
}
```

**Correctness invariant.** `formed` is the number of required character types whose
needed count is currently met. When `formed == required`, the window covers `pattern`.
A start is dropped only after its shortest covering window has been recorded; with a later `right`, any window from that
start would be longer. So the shortest one overall is always recorded.

**Kotlin/state walkthrough.**
1. Build target counts and include `text[right]`; increment `formed` only when a
   requirement becomes exactly satisfied.
2. While all requirements are satisfied, record a shorter answer before removing
   `text[left]`.
3. If removal drops a required count below its need, decrement `formed`; expansion
   resumes from the next `right`.

**Dry run** on `text = "ADOBECODEBANC"`, `pattern = "ABC"` (required = 3):

| Step | Window (positions) | `formed` | Best |
|---|---|---:|---|
| Grow until covered | `ADOBEC` (0–5) | 3 | `ADOBEC`, 6 |
| Drop `A` (0) | `DOBEC` (1–5) | 2 | 6 |
| Grow until covered | `DOBECODEBA` (1–10) | 3 | 6 (this one is 10) |
| Drop `D`, `O`, then the first `B`: a second `B` remains | `ECODEBA` (4–10) | 3 | 6 (this one is 7) |
| Drop `E` | `CODEBA` (5–10) | 3 | 6 (equal) |
| Drop `C` | `ODEBA` (6–10) | 2 | 6 |
| Grow until covered | `ODEBANC` (6–12) | 3 | 6 (this one is 7) |
| Drop `O`, `D`, `E` | `BANC` (9–12) | 3 | **`BANC`, 4** |
| Drop `B`; the text is finished | `ANC` (10–12) | 2 | 4 |

Answer **"BANC"**. ✓

**Complexity.** O(|text| + |pattern|) time, O(alphabet) space. **Why:** `left`/`right`
advance ≤ |text| times total (amortised O(n)); coverage is monotone under
grow/shrink.

**Variants.** Fixed-length anagram windows: Find All Anagrams (LC 438), Permutation
in String (LC 567) — fixed window + exact count match. Min window subsequence
(LC 727) is different (order matters) → DP/two-pointer hybrid.

---

### 🧩 Worked: 6. Subarrays with K Different Integers ⭐

🔗 **[LeetCode 992 · Subarrays with K Different Integers](https://leetcode.com/problems/subarrays-with-k-different-integers/)** — *Hard* — the "exactly k = atMost(k) − atMost(k−1)" transformation.

**The question.** Count the runs of consecutive values that contain **exactly** `k` different values. For `[1,2,1,2,3]` and `k = 2` the
answer is 7.

**The slow way.** From each start, extend to the right with a set of values seen, counting while its size is exactly `k`: O(n²).

**Why the usual window fails.** For the start of a run to be allowed to only move right, shrinking must always move us towards a valid
run. Here a run can have too many different values or too *few*, so shrinking can both repair and break it. For one right end there may
be several valid starts with invalid ones on both sides.

**The way round.** Counting runs with *at most* `k` different values has no such problem. And a run with exactly 2 is one that has at
most 2 but not at most 1. So count both and subtract. The [section above](#the-exactly-k--atmostk--atmostk1-trick) shows the
cancellation on a small example and has the code, which is used here unchanged.

**Correctness invariant.** After shrinking for one `right`, `left` is the earliest
valid start with at most `k` distinct values. Every later start is also valid, so
there are `right-left+1` valid subarrays ending here. No earlier start is valid.
Subtracting the two totals leaves only windows with exactly `k` distinct values.

**Kotlin/state walkthrough.**
1. Include `numbers[right]`; while there are too many distinct values, decrement/remove
   `numbers[left]` and advance `left`.
2. Add the number of valid starts for this `right`.
3. Run that logic for `k` and `k-1`; every window with fewer than `k` distinct
   values appears in both totals and cancels.

**Dry run** on `[1,2,1,2,3]`:

| right | value | `atMost(2)`: left / added / total | `atMost(1)`: left / added / total |
|-------|-------|-----------------------------------|-----------------------------------|
| 0 | 1 | 0 / 1 / 1 | 0 / 1 / 1 |
| 1 | 2 | 0 / 2 / 3 | 1 / 1 / 2 |
| 2 | 1 | 0 / 3 / 6 | 2 / 1 / 3 |
| 3 | 2 | 0 / 4 / 10 | 3 / 1 / 4 |
| 4 | 3 | 3 / 2 / **12** | 4 / 1 / **5** |

`12 - 5 = 7`. ✓ The seven are `[1,2]`, `[2,1]`, `[1,2]`, `[1,2,1]`,
`[2,1,2]`, `[1,2,1,2]`, and `[2,3]`.

**Complexity.** O(n) time (two passes), O(k) space. **Why:** each `atMost` is a
correct monotone window; the subtraction isolates exactly-k.

**Variants.** Count Nice Subarrays — exactly k odd numbers (LC 1248, map odd→1).
"Subarrays with exactly k [property]" in general.

---

### The rest — drill these

Each card gives you the idea, not the code. Read the **Approach** until you could
explain *why* it is correct to someone else, then go and write it yourself.

#### [125 · Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) ⭐ — Easy

- **What it asks.** Given a string, decide whether it reads the same forwards and
  backwards once you ignore case and every non-alphanumeric character.
- **Signal.** "Reads the same both ways" — a symmetric property, so compare the two
  ends rather than building a reversed copy.
- **Approach.** A palindrome is defined by pairs: the first meaningful character must
  match the last, the second must match the second-last, and so on. So walk `left`
  forward and `right` backward, skipping anything that is not a letter or digit, and
  compare the lower-cased characters at each meeting. One mismatch is a definitive
  no. Meeting in the middle with no mismatch means every pair matched. Reversing the
  string instead works but allocates a second string for no benefit.
- **Complexity.** O(n) time, O(1) extra space.
- **Watch out.** Skip non-alphanumerics *inside* the loop with bounds checks
  (`while (left < right && !text[left].isLetterOrDigit()) left++`), or you will index past the end
  on a string of pure punctuation.

**Already met in [chapter 04](04-arrays-and-strings.md#the-write-pointer-stable-partition-idiom).**
[Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) (26) and
[Move Zeroes](https://leetcode.com/problems/move-zeroes/) (283) are both the slow/fast pattern. Write them again without looking; in the
first, the answer is a *length*, `slow + 1`, not the last index.

#### [88 · Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) ⭐ — Easy

- **What it asks.** Given `first` holding `m` sorted values followed by `n` free
  slots, and `second` holding `n` sorted values, merge them into `first` in sorted
  order.
- **Signal.** "Merge two sorted sequences into the first one, in place."
- **Approach.** Merging front-to-back would overwrite `first` values you have not read
  yet. The free space is at the **end**, so fill from the end: compare the two largest
  unplaced values and write the bigger one into the last free slot. That slot is
  always beyond both read pointers, so nothing is ever clobbered. Stop when `second` is
  exhausted — any `first` values left are already smaller and already in place. Trace
  in [merging two sorted arrays](#merging-two-sorted-arrays--intersection).
- **Complexity.** O(m + n) time, O(1) extra space.
- **Watch out.** Loop on `j >= 0` (is `second` done?), not on both, or you will do
  needless work shuffling `first` onto itself.

#### [167 · Two Sum II — Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) ⭐ — Medium

- **What it asks.** Given an array sorted in non-decreasing order and a target,
  return the 1-based indices of the two values that sum to the target.
- **Signal.** "Sorted" plus "pair with a target sum" — the loudest two-pointer signal
  in the whole chapter.
- **Approach.** Put `left` at the smallest value and `right` at the largest. If the sum is
  too small, `numbers[right]` was already the **largest** partner available for `numbers[left]`, so
  `numbers[left]` can never work and `left` moves right. If the sum is too big, `numbers[left]` was the
  smallest partner for `numbers[right]`, so `right` moves left. Each move deletes only pairs that
  were provably impossible, so the answer is never skipped. Full derivation in
  [converging from both ends](#converging-from-both-ends-of-a-sorted-array).
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** The problem is 1-based; return `left + 1` and `right + 1`.

#### [75 · Sort Colors](https://leetcode.com/problems/sort-colors/) ⭐ — Medium

- **What it asks.** Given an array containing only the values `0`, `1` and `2`, sort
  it in a single pass without using a sorting routine.
- **Signal.** "Exactly three categories", "one pass", "in place" — the Dutch national
  flag partition, named by Edsger Dijkstra after the flag's three bands.
- **Approach.** Keep three pointers that define four regions: everything before `low`
  is `0`, everything in `[low, mid)` is `1`, everything after `high` is `2`, and
  `[mid, high]` is unexamined. Look at `numbers[mid]`: a `0` is swapped down to `low` and
  both advance; a `1` is already in the right band so only `mid` advances; a `2` is
  swapped up to `high` and **`mid` does not move**, because the value just swapped in
  has not been classified yet. The unexamined region shrinks every step, so one pass
  suffices.
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Advancing `mid` after a `2`-swap is the classic bug — it skips an
  unclassified value.

#### [209 · Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) ⭐ — Medium

- **What it asks.** Given an array of **positive** integers and a target, return the
  length of the shortest contiguous subarray whose sum is at least the target, or `0`
  if none exists.
- **Signal.** "Shortest subarray with sum ≥ target" **and the stated guarantee that
  values are positive** — that guarantee is what makes a window legal at all.
- **Approach.** With positive values the sum is monotone: growing raises it, shrinking
  lowers it. So expand `right` until the sum reaches the target, then shrink `left`
  **while the window is still valid**, recording the length before each removal. A
  start is dropped only after its shortest qualifying window has been recorded; any later window from that start would be longer, so
  nothing better is lost. This is the *shortest* variant of the template: the answer is
  recorded inside the shrink loop, not after it.
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Allow negative values and this becomes LC 862 below, where
  the same code is **wrong**. Return `0`, not `Int.MAX_VALUE`, when nothing qualifies.

#### [424 · Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) — Medium

- **What it asks.** Given a string and a budget `k`, return the length of the longest
  window you can turn into a single repeated character by replacing at most `k`
  characters.
- **Signal.** "At most k changes" plus "longest run of the same character".
- **Approach.** Replacements are only ever wasted on the *minority* characters, so the
  cheapest plan for any window is to keep the most frequent character and replace
  everything else. That costs `windowLength − maxFrequency`, and the window is legal
  exactly when that number is `≤ k`. Track a frequency map plus the running maximum
  frequency, and shrink whenever the cost exceeds the budget.
- **Complexity.** O(n) time, O(alphabet) space.
- **Watch out.** The running `maxFrequency` is deliberately never decreased when the
  window shrinks. That is safe. No recorded length exceeds `maxFrequency + k`, and some earlier stretch really did contain
  `maxFrequency` equal characters. Widening that stretch to the recorded length leaves at most `k` others to replace, so a window
  of that length is genuinely possible.

#### [438 · Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) — Medium

- **What it asks.** Given strings `text` and `pattern`, return every start index in `text` at
  which a substring is an anagram of `pattern` — the same characters in any order.
- **Signal.** "Anagram" plus a **fixed** length (`pattern.length`) → fixed window plus
  counts.
- **Approach.** An anagram is defined entirely by its character counts, so two windows
  are anagrams exactly when their count arrays are equal. Because every candidate has
  the same length `|pattern|`, use a fixed window: add the entering character, remove the
  character leaving `|pattern|` positions back, and record the start index whenever the
  counts match. Comparing two 26-slot arrays is O(1), or keep a single "number of
  positions currently matching" counter to avoid even that.
- **Complexity.** O(|text|) time, O(1) space for a fixed alphabet.
- **Watch out.** Only start recording once the window has reached full width; earlier
  windows are shorter than `pattern` and can never match.

#### [862 · Shortest Subarray with Sum at Least K](https://leetcode.com/problems/shortest-subarray-with-sum-at-least-k/) — Hard

- **What it asks.** Given an array that **may contain negative values**, return the
  length of the shortest contiguous subarray whose sum is at least `K`, or `-1`.
- **Signal.** It looks exactly like LC 209 above — and that is the trap. The moment
  negatives are allowed, the window is wrong.
- **Approach.** With negatives the running sum is not monotone, so the shrink loop can
  stop too early and miss a shorter run further on — demonstrated in
  [the monotonicity section](#-the-counterexample-negatives-break-it). Work with
  prefix sums instead: a subarray sum is the difference of two prefix totals, so you
  want the nearest earlier prefix that is at least `K` smaller. Keep a deque of prefix indices whose totals increase, starting with
  index 0 for the empty prefix, total 0. For each new
  total: while it exceeds the front total by at least `K`, record the length and remove the front, since any later end would give a
  longer run. Then, while the back total is at least the new one, remove the back: the new index is later and no larger, so it is
  better in every way. Then add the new index at the back. Each index enters once and leaves at most once, so this is amortised O(1) per step.
- **Complexity.** O(n) time, O(n) space.
- **Watch out.** Recognising that this is *not* a sliding-window problem is most of
  the credit in an interview. Say so explicitly.

**⭐ Must-do core:** 167, 125, 26, 283, 88, 15, 75, 3, 209, 76, 992.

> 💡 **Pattern radar.** "**Sorted** + pair/triple" → opposite pointers. "In place /
> partition / dedup" → slow-fast. "Longest/shortest/count **substring or subarray**
> with a constraint" → sliding window — *but first check monotonicity*: if it's a
> **sum with negatives**, switch to [prefix sums](04-arrays-and-strings.md#prefix-sums-1d).
> "**Exactly** k" → two at-mosts. "Merge/intersect sorted" → two pointers.

---

## 📚 References & further reading

**Deep dives**
- [Two pointers (USACO Guide)](https://usaco.guide/silver/two-pointers) — opposite-end and same-direction variants with correctness arguments.
- [Minimum stack / minimum queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) — the O(n) sliding-window-minimum deque this chapter leans on.
- [Prefix sums (USACO Guide)](https://usaco.guide/silver/prefix-sums) — the fixed-window companion technique.
- [Longest palindromic substring (Wikipedia)](https://en.wikipedia.org/wiki/Longest_palindromic_substring) — expand-around-centre as a two-pointer application.

**Kotlin/JVM docs**
- [Kotlin · Collection operations](https://kotlinlang.org/docs/collection-operations.html) — `windowed(size, step)` for fixed windows without manual indices.

**Practice**
- [NeetCode · Two Pointers + Sliding Window](https://neetcode.io/practice) — both patterns split out and mapped to LeetCode.
- [CSES · Sorting and Searching](https://cses.fi/problemset/) — a section dense with two-pointer/window tasks.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | [AlgoMonster #3](https://algo.monster/liteproblems/3) | Medium | ⭐ 🧩 Worked — variable window with last-seen index map |
| 11 | [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | [AlgoMonster #11](https://algo.monster/liteproblems/11) | Medium | ⭐ 🧩 Worked + code example — opposite-end pointers, move shorter wall |
| 15 | [3Sum](https://leetcode.com/problems/3sum/) | [AlgoMonster #15](https://algo.monster/liteproblems/15) | Medium | ⭐ 🧩 Worked — sort + outer anchor + deduplicated two-pointer sweep |
| 16 | [3Sum Closest](https://leetcode.com/problems/3sum-closest/) | [AlgoMonster #16](https://algo.monster/liteproblems/16) | Medium | Variant of 15 — track minimum `abs(sum − target)` while sweeping |
| 18 | [4Sum](https://leetcode.com/problems/4sum/) | [AlgoMonster #18](https://algo.monster/liteproblems/18) | Medium | Variant of 15 — add one outer loop before the two-pointer sweep |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | [AlgoMonster #23](https://algo.monster/liteproblems/23) | Hard | Merge probe — k-way merge via a min-heap of list heads |
| 26 | [Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) | [AlgoMonster #26](https://algo.monster/liteproblems/26) | Easy | ⭐ Code example, revisit from chapter 04 — slow/fast in-place sorted deduplication |
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | [AlgoMonster #42](https://algo.monster/liteproblems/42) | Hard | ⭐ 🧩 Worked + code example — two-pointer `leftMax`/`rightMax` water trap |
| 75 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | [AlgoMonster #75](https://algo.monster/liteproblems/75) | Medium | ⭐ Drill — three-way partition (`low`/`middle`/`high`) in one pass |
| 76 | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) | [AlgoMonster #76](https://algo.monster/liteproblems/76) | Hard | ⭐ 🧩 Worked — variable window with `have == need` frequency counts |
| 88 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | [AlgoMonster #88](https://algo.monster/liteproblems/88) | Easy | ⭐ Drill + code example — merge from the back into the first array's buffer |
| 125 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | [AlgoMonster #125](https://algo.monster/liteproblems/125) | Easy | ⭐ Drill — converging pointers skipping non-alphanumerics |
| 142 | [Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/) | [AlgoMonster #142](https://algo.monster/liteproblems/142) | Medium | Fast/slow probe — Floyd's cycle detection + entry-point reset |
| 159 | [Longest Substring with At Most Two Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-two-distinct-characters/) 🔒 | [AlgoMonster #159](https://algo.monster/liteproblems/159) | Medium | Variant of 3 — variable window with at most two distinct characters |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | ⭐ Drill + code example — canonical sorted two-sum sweep |
| 209 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | [AlgoMonster #209](https://algo.monster/liteproblems/209) | Medium | ⭐ Drill — shortest valid window over positive numbers |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | Fixed-window contrast — requires a monotonic deque, not running sum |
| 259 | [3Sum Smaller](https://leetcode.com/problems/3sum-smaller/) 🔒 | [AlgoMonster #259](https://algo.monster/liteproblems/259) | Medium | Variant of 15 — count whole pointer ranges where `sum < target` |
| 283 | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) | [AlgoMonster #283](https://algo.monster/liteproblems/283) | Easy | ⭐ Revisit from chapter 04 — slow/fast compaction preserving non-zero order |
| 340 | [Longest Substring with At Most K Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-k-distinct-characters/) 🔒 | [AlgoMonster #340](https://algo.monster/liteproblems/340) | Medium | Code example + variant of 3 — frequency map capped at `k` distinct |
| 349 | [Intersection of Two Arrays](https://leetcode.com/problems/intersection-of-two-arrays/) | [AlgoMonster #349](https://algo.monster/liteproblems/349) | Easy | Merge/intersection contrast — unique intersection of two arrays |
| 350 | [Intersection of Two Arrays II](https://leetcode.com/problems/intersection-of-two-arrays-ii/) | [AlgoMonster #350](https://algo.monster/liteproblems/350) | Easy | Code example — sorted two-pointer intersection preserving multiplicity |
| 407 | [Trapping Rain Water II](https://leetcode.com/problems/trapping-rain-water-ii/) | [AlgoMonster #407](https://algo.monster/liteproblems/407) | Hard | Variant of 42 — 2D boundary min-heap generalisation |
| 424 | [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | [AlgoMonster #424](https://algo.monster/liteproblems/424) | Medium | Drill — variable window using `windowLen − maxFreq ≤ k` |
| 438 | [Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) | [AlgoMonster #438](https://algo.monster/liteproblems/438) | Medium | Drill — fixed-length window with 26-letter count match |
| 560 | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) | [AlgoMonster #560](https://algo.monster/liteproblems/560) | Medium | Monotonicity counterexample — negatives require prefix sum + hashmap |
| 567 | [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | [AlgoMonster #567](https://algo.monster/liteproblems/567) | Medium | Variant of 438 — fixed pattern-length permutation window |
| 713 | [Subarray Product Less Than K](https://leetcode.com/problems/subarray-product-less-than-k/) | [AlgoMonster #713](https://algo.monster/liteproblems/713) | Medium | Monotonicity table — variable window on products of integers `≥ 1` |
| 727 | [Minimum Window Subsequence](https://leetcode.com/problems/minimum-window-subsequence/) 🔒 | [AlgoMonster #727](https://algo.monster/liteproblems/727) | Hard | Variant of 76 — order-sensitive window requiring DP / two-pointer hybrid |
| 862 | [Shortest Subarray with Sum at Least K](https://leetcode.com/problems/shortest-subarray-with-sum-at-least-k/) | [AlgoMonster #862](https://algo.monster/liteproblems/862) | Hard | Drill + monotonicity trap — prefix sums + monotonic deque under negatives |
| 876 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | [AlgoMonster #876](https://algo.monster/liteproblems/876) | Easy | Code example — fast/slow (`2×`/`1×`) middle-node finder |
| 992 | [Subarrays with K Different Integers](https://leetcode.com/problems/subarrays-with-k-different-integers/) | [AlgoMonster #992](https://algo.monster/liteproblems/992) | Hard | ⭐ 🧩 Worked — `atMost(k) − atMost(k − 1)` exact-count reduction |
| 1248 | [Count Number of Nice Subarrays](https://leetcode.com/problems/count-number-of-nice-subarrays/) | [AlgoMonster #1248](https://algo.monster/liteproblems/1248) | Medium | Variant of 992 — map odd/even to `1`/`0`, then `atMost(k) − atMost(k − 1)` |

---

You can now replace many nested loops with two positions that only move forward, and you can say in one sentence whether that is
allowed. Both ideas throw away one candidate at a time. When a sorted order or a one-way rule lets you throw away *half* the candidates at
once, you can do much better than O(n).

➡️ Next: **[07 · Binary Search](07-binary-search.md)**.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [05 · Hashing](05-hashing.md) | [README](README.md) | [07 · Binary Search](07-binary-search.md) |

