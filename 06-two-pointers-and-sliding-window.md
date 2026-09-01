# 06 · Two Pointers & Sliding Window

> **Two pointers turn O(n²) into O(n).** Instead of re-examining every pair or
> re-summing every window, you keep one or two indices that *only ever move
> forward*, carrying just enough state to avoid redundant work. The catch is
> knowing **when the technique is provably correct** — that hinges on a
> *monotonicity* property most people never articulate. This chapter makes it
> explicit, because "why is the sweep correct?" is the follow-up that separates
> pattern-matchers from problem-solvers.

**In this chapter:**
[Question decoding](#question-decoding) ·
[Opposite-direction pointers](#opposite-direction-two-pointers) ·
[Same-direction / fast-slow](#same-direction--fast-slow-pointers) ·
[Fixed-size window](#fixed-size-sliding-window) ·
[Variable-size window](#variable-size-sliding-window) ·
[The monotonicity requirement](#the-monotonicity-requirement-the-crux) ·
[Window with a frequency map](#window-with-a-frequency-map) ·
[Exactly-k trick](#the-exactly-k--atmostk--atmostk1-trick) ·
[Merging & intersection](#merging-two-sorted-arrays--intersection) ·
[Amortised analysis](#-amortised-analysis-why-a-nested-while-is-still-on) ·
[Choosing the right sweep](#two-pointers-vs-sliding-window-vs-prefix-sum) ·
[Problem set](#-problem-set--two-pointers--sliding-window)

---

## Question decoding

First decide what each index does. It may point to a possible answer, mark one end
of the current window, or mark a prefix used in a prefix-sum difference. This
simple check prevents choosing the wrong pattern.

Here **monotone** means "changes in only one useful direction." For example, with
non-negative numbers, adding an item cannot make a window sum smaller.
An **invariant** is a fact that remains true after every pointer move.

| Decode | Questions to ask | Consequence |
|--------|------------------|-------------|
| **Inputs** | Sorted array, unsorted array, string, two sorted sequences, or linked structure? | Sorted order may let one comparison remove many choices. A contiguous array/string may support a window. |
| **Expected return/output** | Pair/triplets, maximum length/area, shortest covering window, subarray count, or changing the input array directly (in place)? | Decide whether to stop on a match, update a best answer, add `right-left+1`, or write through `slow`. |
| **Guarantees** | Positive/non-negative values? Fixed window size? Sorted? Unique result? Small alphabet? | These facts may make window validity monotone or make each state update O(1). |
| **Constraint clues** | Would checking every pair or subarray cost O(n²)? Is O(n) expected? | Look for pointers that only move forward and never need to undo a safe decision. |
| **Legality conditions** | Does moving a pointer remove only impossible choices? Does shrinking always move the window toward valid? | If not, do not use a plain window. Try prefix sums (running totals), hashing, a double-ended queue (`deque`), or dynamic programming. |
| **Target complexity** | O(n), O(n log n) including sorting, O(m+n), O(1) extra space? | Include sorting time and any map/count-array space. |
| **Initial candidates** | Opposite pointers, slow/fast, fixed window, variable window, prefix sum, or a deque kept in increasing/decreasing order? | Choose by how the state must change, not just because the prompt says “subarray.” |

```mermaid
flowchart TD
    A["include a[right]"] --> B{"fixed width?"}
    B -->|yes| C["remove a[right-k]"]
    B -->|no| D{"constraint violated?"}
    D -->|yes| E["remove a[left], left++"]
    E --> D
    D -->|no| F["record or count valid window"]
    C --> F
    F --> G["right++"]
    G --> A
```

This shows the state change. `right` adds one item. `left` removes items only when
they are too old or make the window invalid. The stored sum, counts, or map must
always match the current interval exactly.

---

## Opposite-direction two pointers

### Converging from both ends of a sorted array

**In one line.** Start one pointer at the left, one at the right; based on a
comparison, move the one that *can only make things worse if left alone* — the
answer is guaranteed to survive inside the shrinking interval.

**🌍 Real-world analogy.** Two people tuning a duet from opposite ends of a piano.
If the chord is too low, only the low player can help by moving up; if too high,
only the high player moves down. Neither ever moves in a way that could skip the
perfect chord — they close in on it.

**🧠 Why it works — the invariant + exchange argument.** For sorted-array pair
problems (e.g. "find `a[i] + a[j] = target`"), maintain the invariant:

> **If a valid pair exists using any index in `[lo, hi]`, it uses two indices still
> inside `[lo, hi]`.**

Suppose `a[lo] + a[hi] < target`. Because the array is sorted, `a[hi]` is the
*largest* value still available to pair with `a[lo]`. If even that maximal partner
undershoots, then **`a[lo]` cannot be part of any valid pair** — every remaining
partner is `≤ a[hi]`, so every sum with `a[lo]` is `< target`. We can safely
discard `lo` (move it right) *without discarding any valid answer*. Symmetric
argument when the sum overshoots: `a[hi]` is too big to pair with anyone remaining,
so discard `hi`. **This is the exchange argument** — each move provably eliminates
only impossible candidates, so the invariant is preserved and the search is
correct. Because `lo` only rises and `hi` only falls, it terminates in ≤ n steps.

```mermaid
flowchart LR
    subgraph sorted array
      L["lo →"] -.-> M["…"] -.-> R["← hi"]
    end
    S{"a[lo] + a[hi] vs target"} -->|"< target"| A["lo++ (need bigger)"]
    S -->|"> target"| B["hi-- (need smaller)"]
    S -->|"== target"| C["found ✓"]
```

**🤔 In plain English.**

| Comparison | Meaning | Move | Why safe |
|------------|---------|------|----------|
| sum `<` target | too small | `lo++` | `a[lo]`'s best partner already failed |
| sum `>` target | too big | `hi--` | `a[hi]` too big for anyone left |
| sum `==` target | match | done / record | — |

**Kotlin template.**

```kotlin
// Two Sum II — sorted input (LC 167). 1-based indices per the problem.
fun twoSumSorted(a: IntArray, target: Int): IntArray {
    var lo = 0; var hi = a.size - 1
    while (lo < hi) {
        val sum = a[lo].toLong() + a[hi].toLong()
        when {
            sum == target.toLong() -> return intArrayOf(lo + 1, hi + 1)
            sum < target.toLong()  -> lo++ // decision point: need a larger sum
            else          -> hi--          // need a smaller sum
        }
    }
    return intArrayOf()
}
```

**Question signals and legal conditions.** The values must be sorted, or there must
be another order rule that proves one endpoint impossible. For pair search, the two
indices must be different.

**Numbered procedure.**

1. Put `lo` at the smallest value and `hi` at the largest.
2. Compute the current sum.
3. If the sum is too small, move `lo` right because only a larger left value can
   help. If too large, move `hi` left.
4. Return on equality, or report no pair when the pointers meet.

**State trace** for `a = [2,7,11,15]`, `target = 9`:

| `lo` / `hi` | values | sum | state change |
|-------------|--------|-----|--------------|
| `0 / 3` | `2,15` | 17 | too large → `hi=2` |
| `0 / 2` | `2,11` | 13 | too large → `hi=1` |
| `0 / 1` | `2,7` | 9 | return 1-based indices `[1,2]` |

**Alternative.** For an unsorted array, a value-to-index map finds the pair in
O(n) expected time but uses O(n) space. Sorting first enables two pointers, but it
loses original indices unless you store them with the values.

### Container With Most Water — proving the move rule

The move rule is subtler when you're **maximising**, so it's a favourite. You have
heights; area between `lo` and `hi` is `min(h[lo], h[hi]) × (hi − lo)`. Rule: **move
the pointer at the shorter line.**

**🧠 Why moving the shorter side is correct.** The area is bounded by the *shorter*
line. If you moved the **taller** pointer inward, the width strictly decreases, and
the height is still capped by the (unchanged) shorter line — so the area **cannot
increase**. Therefore keeping the shorter line can never yield a larger area than
what you already recorded; you lose nothing by discarding it. Moving the **shorter**
pointer is the only move that has a *chance* of finding a taller bound to offset the
lost width. So the greedy move provably never skips the optimum.

```kotlin
// Container With Most Water (LC 11)
fun maxArea(h: IntArray): Int {
    var lo = 0; var hi = h.size - 1; var best = 0
    while (lo < hi) {
        best = maxOf(best, minOf(h[lo], h[hi]) * (hi - lo))
        if (h[lo] < h[hi]) lo++ else hi--        // move the shorter line
    }
    return best
}
```

The complete problem contract, alternatives, and pointer trace are in
[Worked problem 1](#-worked-1-container-with-most-water-).

### 3Sum with dedup

**🧠 Why sort + two pointers.** Sorting lets you (a) run the O(n) two-pointer sweep
for each fixed first element and (b) **skip duplicates** cleanly (equal values are
adjacent). Fix `a[i]`; find pairs in `a[i+1..n-1]` summing to `−a[i]` with converging
pointers. Total **O(n²)**, beating the O(n³) triple loop.

```kotlin
// 3Sum (LC 15): all unique triplets summing to 0.
fun threeSum(nums: IntArray): List<List<Int>> {
    nums.sort()
    val res = ArrayList<List<Int>>()
    for (i in 0 until nums.size - 2) {
        if (i > 0 && nums[i] == nums[i - 1]) continue         // skip dup first element
        if (nums[i] > 0) break                                // sorted: no positive triple sums to 0
        var lo = i + 1; var hi = nums.size - 1
        while (lo < hi) {
            val s = nums[i].toLong() + nums[lo].toLong() + nums[hi].toLong()
            when {
                s < 0L -> lo++
                s > 0L -> hi--
                else -> {
                    res.add(listOf(nums[i], nums[lo], nums[hi]))
                    lo++; hi--
                    while (lo < hi && nums[lo] == nums[lo - 1]) lo++   // skip dup lo
                    while (lo < hi && nums[hi] == nums[hi + 1]) hi--   // skip dup hi
                }
            }
        }
    }
    return res
}
```

The complete deduplication procedure and trace are in
[Worked problem 2](#-worked-2-3sum-).

### Trapping Rain Water — why the smaller known maximum is safe

**🧠 The invariant.** Water above column `i` is `min(maxLeft[i], maxRight[i]) −
h[i]`. The two-pointer version tracks `leftMax` and `rightMax` while converging. Key
claim: **if `leftMax <= rightMax`, the next left column is decided entirely by
`leftMax`** — because a right wall at least `rightMax` already exists, so the
smaller side is `leftMax`. Hence it is safe to advance `lo` and calculate that
column. The same reasoning works from the right.
Each column is resolved exactly once → O(n), O(1) space (vs the O(n)-space
precomputed-arrays version).

```kotlin
// Trapping Rain Water (LC 42), two-pointer O(1) space.
fun trap(h: IntArray): Int {
    if (h.isEmpty()) return 0
    var lo = 0; var hi = h.size - 1
    var leftMax = h[lo]; var rightMax = h[hi]; var water = 0
    while (lo < hi) {
        if (leftMax <= rightMax) {
            lo++
            leftMax = maxOf(leftMax, h[lo])
            water += leftMax - h[lo]
        } else {
            hi--
            rightMax = maxOf(rightMax, h[hi])
            water += rightMax - h[hi]
        }
    }
    return water
}
```

The complete state invariant and water-accumulation trace are in
[Worked problem 3](#-worked-3-trapping-rain-water-).

**⏱️ Complexity.** All of the above: **O(n)** after any needed sort (3Sum is
O(n²) dominated by the outer loop), **O(1)** extra space (3Sum O(1) beyond the
output / sort).

**🎯 How to recognise it.** "**Sorted** array" + "pair / triple with a target sum",
"two lines/walls and an area/volume", "closest sum", "reverse in place". Sorted +
pair-sum is the loudest signal.

**🐛 Bugs & edge cases.**
- **Forgetting dedup** in 3Sum → duplicate triplets (skip equal `i`, `lo`, `hi`).
- Moving the wrong pointer in max-area (must move the shorter).
- `lo < hi` vs `lo <= hi`: for pair problems you need two *distinct* indices → `<`.
- Empty / single-element arrays.
- Overflow in sums for large values → widen to `Long`.

**🎤 How interviewers probe it.**
- *"Prove moving the shorter line can't skip the answer."* → the area-bound argument
  above (Meta/Google favourite).
- *"3Sum without sorting?"* → possible with hashing but dedup is nastier; sorting is
  cleaner.
- *"3Sum closest?"* → track the minimal `|sum − target|` while sweeping (LC 16).
- *"Trapping rain water in O(1) space?"* → the two-pointer leftMax/rightMax version.

---

## Same-direction / fast-slow pointers

### Two pointers moving the same way at different speeds (or conditions)

**In one line.** A **write/slow** pointer marks a boundary while a **read/fast**
pointer scans ahead; or a fast pointer moves 2× a slow one to find midpoints and
cycles.

**🧠 Why it works.** This is the [write-pointer idiom](04-arrays-and-strings.md#the-write-pointer-stable-partition-idiom)
generalised. The slow pointer maintains an invariant over the processed prefix
(e.g. "everything before `slow` is deduped / partitioned"); the fast pointer feeds
it candidates. Because both only advance, it's one linear pass. The **fast/slow at
2× speed** variant is the engine of **cycle detection** (Floyd's tortoise & hare):
in a cycle the fast pointer laps the slow one and they must meet — proved and
applied in the [linked lists chapter](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts).

```kotlin
// Dedup a sorted array in place (LC 26): slow = boundary of uniques.
fun removeDuplicates(a: IntArray): Int {
    if (a.isEmpty()) return 0
    var slow = 0
    for (fast in 1 until a.size)
        if (a[fast] != a[slow]) { slow++; a[slow] = a[fast] }
    return slow + 1
}

// Compact matching elements in order; rejected elements may be reordered.
fun compactMatching(a: IntArray, pred: (Int) -> Boolean): Int {
    var slow = 0
    for (fast in a.indices) if (pred(a[fast])) { val t = a[slow]; a[slow] = a[fast]; a[fast] = t; slow++ }
    return slow
}
```

**Two related contracts.**

| Shape | What it does | Question signals / legal conditions | Invariant |
|-------|--------------|------------------------------------|-----------|
| **Read/write** | compacts, removes, or partitions in place | one pass, keep chosen items, input may be changed | everything before `slow` is already the correct output prefix |
| **Fast at 2× slow** | finds a midpoint or detects a cycle | linked path; `fast` can safely check one/two next links | after `t` steps, slow moved `t` links and fast moved `2t` links |

**Read/write procedure.**

1. Let `fast` inspect each item once.
2. If the item belongs in the output prefix, move `slow` to its next write position.
3. Write or swap the item at `slow`.
4. Return the length/boundary represented by `slow`.

**State trace** for deduplicating `[1,1,2,2,3]`:

| `fast` | compared with | action | array prefix known correct |
|--------|---------------|--------|----------------------------|
| 1 (`1`) | `a[slow]=1` | duplicate; skip | `[1]` |
| 2 (`2`) | `a[slow]=1` | `slow=1`, write 2 | `[1,2]` |
| 3 (`2`) | `a[slow]=2` | duplicate; skip | `[1,2]` |
| 4 (`3`) | `a[slow]=2` | `slow=2`, write 3 | `[1,2,3]` |

Expected output: length `3`; the first three array values are `[1,2,3]`.
Using a set is simpler for uniqueness, but it uses extra space and does not solve
the in-place write requirement.

**Fast/slow midpoint trace** for
`10 → 20 → 30 → 40 → 50`:

| step | slow | fast |
|------|------|------|
| start | 10 | 10 |
| 1 | 20 | 30 |
| 2 | 30 | 50 |

Fast cannot move two more links, so slow is at the middle value `30`. For cycle
detection, the same speed difference makes fast eventually catch slow inside a
cycle; the linked-list chapter gives the full proof.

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
*"Detect and locate a cycle's start?"* → Floyd's, then reset one pointer to head
(see [linked lists](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts)).

---

## Fixed-size sliding window

### A window of constant width k, slid in O(1) per step

**In one line.** Maintain a window summary, such as a sum or frequency count, over
exactly `k` consecutive elements. To slide, **add the entering element and remove
the leaving one** — no re-scan.

**🌍 Real-world analogy.** A moving average on a stock chart. To get the next 5-day
average you don't re-add five prices — you add today's and drop the price from six
days ago. One in, one out.

**🧠 Why it works.** The window `[i, i+k)` and `[i+1, i+k+1)` share `k−1`
elements. Recomputing from scratch wastes that shared work (O(k) per step, O(nk)
total). Instead, update the summary: a sum uses `+arriving − leaving`, and a
frequency map uses one increment and one decrement. Each slide is O(1), so the
whole scan is O(n). The invariant is: **the summary always describes exactly the
current `k`-wide window.**

```mermaid
flowchart LR
    W1["window [i, i+k)"] -->|"+ a[i+k],  − a[i]"| W2["window [i+1, i+k+1)"]
    W2 --> N["O(1) update, no re-scan"]
```

**Kotlin template.**

```kotlin
// Max sum of any k consecutive elements — the canonical fixed window.
fun maxSumK(a: IntArray, k: Int): Long {
    require(k in 1..a.size) { "k must be between 1 and a.size" }
    var sum = 0L
    for (i in 0 until k) sum += a[i]        // first window
    var best = sum
    for (i in k until a.size) {
        sum += a[i].toLong() - a[i - k].toLong() // slide: one in, one out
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

**State trace** for `a = [2,1,5,1,3]`, `k = 3`:

| window | update from previous | sum | best |
|--------|----------------------|-----|------|
| `[2,1,5]` | build first window | 8 | 8 |
| `[1,5,1]` | `+1 -2` | 7 | 8 |
| `[5,1,3]` | `+3 -1` | 9 | **9** |

Expected output: `9`.

**⏱️ Complexity.** O(n) time, O(1) space (O(alphabet) if a frequency map rides
along). Beats the O(nk) recompute.

**🎯 How to recognise it.** "**subarray/substring of size exactly k**", "fixed-length
window", "average / max / count over every k-window", "find all anagrams of length
`|p|`" (fixed window + freq map, LC 438).

**🐛 Bugs & edge cases.** `k > n`; forgetting to seed the first window before
sliding; using `Int` where the window sum overflows (use `Long`); the leaving index
is `i − k`, not `i − k − 1`.

**🎤 How interviewers probe it.** *"Now the window size varies with a constraint."* →
switch to the variable window below. *"Sliding window **maximum** (not sum)?"* → a
monotonic deque (LC 239) — a different tool.

---

## Variable-size sliding window

### Grow the right, shrink the left to maintain a constraint

**In one line.** Expand the window by advancing `right`; whenever the window
**violates** the constraint, advance `left` until it's valid again — recording the
best valid (or counting) as you go.

**🌍 Real-world analogy.** Filling a moving bus that has a rule (say, "at most 3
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
    A["right++ (include a[right])"] --> B{"window valid?"}
    B -->|no| C["left++ (shrink) until valid"]
    C --> B
    B -->|yes| D["update answer<br/>(longest / count / min)"]
    D --> A
```

**Kotlin template (the one skeleton to remember).**

```kotlin
// Longest window satisfying some `valid()` predicate.
fun longestValid(a: IntArray): Int {
    var left = 0; var best = 0
    // ... window state (sum / counts / distinct) ...
    for (right in a.indices) {
        // 1) include a[right] into the window state
        while (/* window is INVALID */ false) {
            // 2) exclude a[left] from the state
            left++
        }
        // 3) here [left, right] is valid → record
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

**Question signals and legal conditions.** Use this for a longest, shortest, or
counted contiguous interval whose validity changes predictably when items enter or
leave. For sum limits, values usually need to be non-negative. If negatives are
allowed, check the monotonicity section before using the template.

**Numbered procedure.**

1. Move `right` forward and add `a[right]` to the state.
2. While the window is invalid, remove `a[left]` and move `left` forward.
3. Once valid, update the longest answer or count all valid starts.
4. For a shortest valid window, record the answer *before each shrink* while the
   window is still valid.

**State trace:** longest subarray with sum `<= 5` in `[2,1,3,1]`.

| `right` / value | sum after add | shrink step | valid window | best length |
|-----------------|---------------|-------------|--------------|-------------|
| `0 / 2` | 2 | none | `[2]` | 1 |
| `1 / 1` | 3 | none | `[2,1]` | 2 |
| `2 / 3` | 6 | remove 2 → sum 4, `left=1` | `[1,3]` | 2 |
| `3 / 1` | 5 | none | `[1,3,1]` | **3** |

Expected output: `3`.

**Complexity.** O(n) time because `right` moves `n` times and `left` also moves at
most `n` times in total. Space is O(1) for a sum, or O(number of distinct values)
for a frequency map.

> The three variants are just *which line changes*: **longest** valid window updates
> in step 3 (shrink only while invalid); **shortest** valid window updates *inside*
> the shrink loop (shrink while still valid, recording each time); **count** of valid
> windows adds `right − left + 1` per position (each new right contributes that many
> valid windows ending at it).

---

## The monotonicity requirement (the crux)

**⭐ This is the section that matters most.** The sliding window is *not* a
universal hammer. It is correct **only when the constraint is monotone in the
window** — and getting this wrong is the most common silent bug in the technique.

**🧠 The property, stated precisely.** The two-pointer sweep (both pointers moving
only forward) is correct when: **for a fixed `right`, once the window becomes valid
by shrinking `left`, it *stays* valid — and once invalid, extending `right` keeps it
invalid until you shrink.** Equivalently, "**shrinking the window can only move you
*toward* validity, and growing it can only move you *away*** (for an upper-bound
constraint), or vice-versa." When this holds, `left` never needs to move backward —
so a single forward sweep suffices.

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

`nums = [84, -37, 32, 40, 95]`, `K = 167`. True answer: `[32, 40, 95]` = 167, length
**3**.

Trace a naive "expand `right`; while `sum ≥ K` record length and shrink `left`":

| right | element | window sum | `sum ≥ 167`? | action | recorded min |
|-------|---------|-----------|--------------|--------|--------------|
| 0 | 84 | 84 | no | grow | — |
| 1 | −37 | 47 | no | grow | — |
| 2 | 32 | 79 | no | grow | — |
| 3 | 40 | 119 | no | grow | — |
| 4 | 95 | 214 | yes | record len 5, shrink: −84 → 130 `<K`, stop | **5** |

The sweep reports **5**, missing the length-**3** answer `[32,40,95]`. **Why it
fails:** because of the `−37`, the running sum is **not monotone** as the window
grows — a longer window can have a *smaller* sum than a shorter one. So when `left`
advanced past index 0 (sum dropped below `K`), it never revisited the possibility of
starting at index 2; the forward-only `left` **discarded a valid answer**. The
monotonicity invariant is violated, so the technique is simply wrong here.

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
| sum ≤ k, **non-negative** values | ✅ grow raises sum, shrink lowers it | sliding window |
| at most k **distinct** chars/values | ✅ grow can only add distinct, shrink can only remove | sliding window |
| product < k, **positive** values | ✅ | sliding window (LC 713) |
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
- Forgetting to remove `a[left]` from the window state before `left++`.

**🎤 How interviewers probe it.**
- *"Would your sliding window work if the array had negatives?"* → No, for sum
  constraints; explain the monotonicity break (a *classic* Google/Meta gotcha).
- *"Prove the left pointer never needs to move backward."* → monotonicity: shrinking
  only helps, so a valid window for `right` starts at some `left ≥` the previous
  `left`.
- *"Shortest subarray with sum ≥ K, negatives allowed?"* → prefix sums + monotonic
  deque, not a window (LC 862).

---

## Window with a frequency map

### Variable window carrying a hashmap / count array

**In one line.** When the constraint is about **character/element composition**
("no repeats", "cover all of `t`", "at most k distinct"), the window state is a
**frequency map**, updated `+1` on entry and `−1` on exit.

**🧠 Why it works.** "Number of different values" and "required character counts"
change predictably as the window grows or shrinks. Adding can introduce a new value
or satisfy a requirement; removing can undo it. A map plus a small counter answers
"is the window valid?" in O(1), so the whole sweep stays O(n).

**Choose the smallest state that answers validity.**

| Question | State | What changes when `right` enters? | What changes when `left` leaves? |
|----------|-------|-----------------------------------|----------------------------------|
| no repeated character | `char → last index` | jump `left` past the old index if it is still inside | no count removal needed |
| at most `k` different values | frequency map; map size = distinct count | increase one count | decrease it; remove the key at zero |
| cover every character of `t` | `need`, `window`, and satisfied-type count | a type may become fully satisfied | a type may stop being satisfied |
| fixed-length anagram | count difference or two count arrays | add entering character | remove leaving character |

**Shared procedure.**

1. Add the new right character to the chosen state.
2. Update the small summary used for validity: last index, map size, or satisfied
   type count.
3. Jump or shrink `left` until the required rule holds.
4. Record the length, count, or best window.

```kotlin
// Longest Substring Without Repeating Characters (LC 3)
fun lengthOfLongestSubstring(s: String): Int {
    val last = HashMap<Char, Int>()      // char -> most recent index
    var left = 0; var best = 0
    for (right in s.indices) {
        val c = s[right]
        // if c seen inside the window, jump left past its previous occurrence
        last[c]?.let { if (it >= left) left = it + 1 }
        last[c] = right
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

**Small state trace** for `s = "abba"`:

| `right` / char | previous index | `left` after update | valid window | best |
|----------------|----------------|---------------------|--------------|------|
| `0 / a` | none | 0 | `"a"` | 1 |
| `1 / b` | none | 0 | `"ab"` | 2 |
| `2 / b` | 1 inside window | 2 | `"b"` | 2 |
| `3 / a` | 0 before `left` | 2 | `"ba"` | **2** |

Expected output: `2`. The old `a` at index 0 does not move `left` backward.

The **at-most-k-distinct** shape is the workhorse; internalise it, because the
[exactly-k trick](#the-exactly-k--atmostk--atmostk1-trick) is built on it:

```kotlin
// Longest substring with at most k distinct chars (LC 340).
fun atMostKDistinctLongest(s: String, k: Int): Int {
    require(k >= 0) { "k must be non-negative" }
    val count = HashMap<Char, Int>()
    var left = 0; var best = 0
    for (right in s.indices) {
        count.merge(s[right], 1, Int::plus)             // include
        while (count.size > k) {                        // invalid: too many distinct
            val lc = s[left]
            if (count.merge(lc, -1, Int::plus) == 0) count.remove(lc)  // exclude
            left++
        }
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

### Minimum Window Substring — the `have == need` counter

**🧠 Why the counter works.** For "smallest window of `s` containing all of `t`",
track `need` (required counts from `t`) and a single integer `formed` = how many
distinct required chars are currently satisfied. When `formed == required` the
window is valid; then **shrink from the left while still valid**, recording the
minimum. The single counter avoids re-scanning the whole map each step → O(n).

```kotlin
// Minimum Window Substring (LC 76)
fun minWindow(s: String, t: String): String {
    if (t.isEmpty() || s.length < t.length) return ""
    val need = HashMap<Char, Int>()
    for (c in t) need.merge(c, 1, Int::plus)
    val required = need.size
    val window = HashMap<Char, Int>()
    var formed = 0
    var left = 0; var bestLen = Int.MAX_VALUE; var bestL = 0
    for (right in s.indices) {
        val c = s[right]
        window.merge(c, 1, Int::plus)
        if (window[c] == need[c]) formed++              // this char now fully covered
        while (formed == required) {                    // valid → try to shrink
            if (right - left + 1 < bestLen) { bestLen = right - left + 1; bestL = left }
            val lc = s[left]
            window.merge(lc, -1, Int::plus)
            if (window[lc]!! < (need[lc] ?: 0)) formed-- // dropped below requirement
            left++
        }
    }
    return if (bestLen == Int.MAX_VALUE) "" else s.substring(bestL, bestL + bestLen)
}
```

The full coverage example and shrink trace are in
[Worked problem 5](#-worked-5-minimum-window-substring-).

**⏱️ Complexity.** All O(n) time (each of `left`, `right` advances ≤ n). Space
O(alphabet) — O(1) for a fixed alphabet, O(|t|) for the need map.

**🎯 How to recognise it.** "Longest/shortest **substring** with [no repeats / at
most k distinct / containing all of t / at most k replacements]", "permutation /
anagram in a string" (fixed window + counts, LC 567/438).

**🐛 Bugs & edge cases.**
- Removing a char whose count hits 0 must delete the key, or `count.size` (distinct)
  is wrong.
- `formed`/`required` comparisons off by one; update the answer at the right spot
  (inside the shrink loop for *shortest*, after for *longest*).
- Empty `t` or `t` longer than `s` in Min Window.
- Unicode vs `IntArray(128)` — pick the map for arbitrary alphabets.

**🎤 How interviewers probe it.**
- *"Min window — why is it O(n) not O(n²) despite the inner while?"* → amortised:
  `left` advances at most n times total (next section).
- *"Permutation in string?"* → fixed-size window of `|p|` + count match (LC 567).
- *"At most k distinct vs exactly k distinct?"* → the subtraction trick below.

---

## The exactly-k = atMost(k) − atMost(k−1) trick

**In one line.** You can't slide a window for "**exactly** k" directly (it's not
monotone), but **"at most k"** *is* monotone — so compute
`exactly(k) = atMost(k) − atMost(k−1)`.

**🧠 Why it works — the proof line.** Let `atMost(k)` = number of subarrays with **≤
k** distinct values. Every subarray has some exact distinct-count `d`. `atMost(k)`
counts all subarrays with `d ≤ k`; `atMost(k−1)` counts all with `d ≤ k−1`.
Subtracting cancels every subarray with `d ≤ k−1`, leaving **exactly** those with
`d = k`. So `exactly(k) = atMost(k) − atMost(k−1)`. And `atMost(·)` is computable
with a standard sliding window because "≤ k distinct" is monotone (shrinking can
only reduce the distinct count → toward validity).

```mermaid
flowchart LR
    A["atMost(k):<br/>d ≤ k"] --- B["atMost(k-1):<br/>d ≤ k-1"]
    A -->|subtract| C["exactly k:<br/>d == k"]
    B --> C
```

**Kotlin template.**

```kotlin
// Subarrays with K Different Integers (LC 992)
fun subarraysWithKDistinct(a: IntArray, k: Int): Int =
    atMost(a, k) - atMost(a, k - 1)

private fun atMost(a: IntArray, k: Int): Int {
    if (k < 0) return 0
    val count = HashMap<Int, Int>()
    var left = 0; var res = 0
    for (right in a.indices) {
        count.merge(a[right], 1, Int::plus)
        while (count.size > k) {
            val lv = a[left]
            if (count.merge(lv, -1, Int::plus) == 0) count.remove(lv)
            left++
        }
        res += right - left + 1        // every window ending at right with ≤ k distinct
    }
    return res
}
```

**Numbered procedure.**

1. Count all subarrays with at most `k` distinct values.
2. Count all subarrays with at most `k-1` distinct values.
3. Subtract. Every subarray with fewer than `k` distinct values appears in both
   totals and cancels.

**Small example.** For `[1,2,1]`, `atMost(2) = 6` because all six subarrays are
valid. `atMost(1) = 3` because only the three one-value subarrays are valid.
Expected output for exactly 2 distinct values: `6 - 3 = 3`.

> 💡 The `res += right - left + 1` line is itself a mini-proof: with `[left, right]`
> the maximal valid window ending at `right`, **every** subarray ending at `right`
> and starting in `[left, right]` is valid — that's `right − left + 1` of them.

**⏱️ Complexity.** Two O(n) passes → **O(n)** time, O(k) space.

**🎯 How to recognise it.** "**Exactly** k distinct / exactly k odds / exactly k
[property]" where "at most" is easy but "exactly" isn't → subtract two at-mosts.
(LC 992, LC 1248 "Count Number of Nice Subarrays".)

**🐛 Bugs & edge cases.** `atMost(k−1)` with `k = 0` → guard `k < 0` returns 0.
Counting (not longest) uses `res += right − left + 1`.

**🎤 How interviewers probe it.** *"Count subarrays with exactly k odd numbers?"* →
map odd→1/even→0, `atMost(k) − atMost(k−1)` (LC 1248). *"Why can't you window
'exactly k' directly?"* → not monotone; "at most" is.

---

## Merging two sorted arrays / intersection

**🧠 Why two pointers merge in O(n+m).** With both arrays sorted, the next element
of the merged output is always the smaller of the two pointers' current values —
because everything behind each pointer is already emitted and everything ahead is
larger. Advance the pointer you consumed. Each element is looked at once → O(n+m),
no re-scan. Same logic yields **intersection** (advance the smaller; on a tie,
record and advance both).

```kotlin
// Intersection of two sorted arrays (values present in both).
fun intersectSorted(a: IntArray, b: IntArray): List<Int> {
    var i = 0; var j = 0; val res = ArrayList<Int>()
    while (i < a.size && j < b.size) {
        when {
            a[i] < b[j] -> i++
            a[i] > b[j] -> j++
            else -> { res.add(a[i]); i++; j++ }      // equal → in both
        }
    }
    return res
}

// Merge Sorted Array in place (LC 88): fill from the BACK to avoid overwrites.
fun merge(nums1: IntArray, m: Int, nums2: IntArray, n: Int) {
    var i = m - 1; var j = n - 1; var k = m + n - 1
    while (j >= 0) {
        nums1[k--] = if (i >= 0 && nums1[i] >= nums2[j]) nums1[i--] else nums2[j--]
    }
}
```

**Numbered procedure for in-place merge.**

1. Point `i` and `j` at the last real values of the two arrays.
2. Point `k` at the final free slot in `nums1`.
3. Write the larger of `nums1[i]` and `nums2[j]` at `k`, then move the pointer that
   supplied it.
4. Continue until `nums2` is exhausted. Any remaining `nums1` values are already
   in the correct places.

**State trace** for `nums1 = [1,3,0,0]`, `m = 2`, `nums2 = [2,4]`, `n = 2`:

| `i,j,k` | larger value written | `nums1` after write |
|---------|----------------------|---------------------|
| `1,1,3` | 4 from `nums2` | `[1,3,0,4]` |
| `1,0,2` | 3 from `nums1` | `[1,3,3,4]` |
| `0,0,1` | 2 from `nums2` | `[1,2,3,4]` |

Expected final array: `[1,2,3,4]`.

For intersection, move only the pointer with the smaller value. On equality,
record the value and move both. For example,
`[1,2,2,4] ∩ [2,2,3] → [2,2]` when duplicates must be kept.

> **Merge Sorted Array in place** is a classic: writing from the **front** would
> overwrite unprocessed `nums1` values; writing from the **back** (largest first)
> uses the free tail space safely. A frequently-missed trick.

**⏱️ Complexity.** O(n + m) time; O(1) extra for the in-place merge (output aside).

**🎯 How to recognise it.** "Merge / intersect **sorted** sequences", "merge step of
merge sort", "combine k sorted lists" (heap generalisation, see
[heaps](12-heaps-and-priority-queues.md)).

**🐛 Bugs & edge cases.** In-place merge must go back-to-front. Intersection with
duplicates: LC 350 keeps multiplicity (advance both on tie), LC 349 wants unique
(skip dups). One array exhausted before the other.

**🎤 How interviewers probe it.** *"Merge k sorted lists?"* → min-heap of heads, O(N
log k). *"Intersection preserving counts?"* → advance both on equal (LC 350);
unsorted → hashmap of counts.

---

## ⏱ Amortised analysis: why a nested `while` is still O(n)

**The apparent paradox.** Sliding-window and two-pointer code often has a `for`
loop with a **nested `while`** — which *looks* O(n²). It isn't. **Both pointers only
ever move forward, and each moves at most `n` times total across the entire run.**

**🧠 The argument (aggregate method).** Charge the work to pointer movements.
`right` advances exactly `n` times (once per `for` iteration). `left` advances only
inside the `while`, and it can never exceed `right`, so across *all* iterations it
advances at most `n` times **in total** — not `n` times *per* outer step. Total
pointer movements ≤ `2n` → **O(n)**. The inner `while` doesn't multiply the cost; it
just redistributes a fixed budget of `left`-advances. This is the same amortised
reasoning behind [dynamic-array appends](04-arrays-and-strings.md#dynamic-array-growth--amortised-o1-append)
and the [cyclic sort's](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick)
nested loop.

```mermaid
flowchart LR
    R["right: 0 → n-1<br/>(n moves)"] --- L["left: 0 → ≤ n-1<br/>(≤ n moves TOTAL)"]
    L --> T["total ≤ 2n moves → O(n)"]
```

**🤔 In plain English.**

| Looks like | Actually | Reason |
|------------|----------|--------|
| `for` × `while` = O(n²) | O(n) | `left` has a *global* budget of n advances, not per-step |

**🎤 How interviewers probe it.** *"Your solution has a loop inside a loop — isn't
that O(n²)?"* → No: amortised O(n) because each pointer advances ≤ n times total.
Saying this crisply is a strong signal.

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

## 📋 Problem set — Two Pointers & Sliding Window

Ordered easy → hard. ⭐ = must-do. Six worked; the rest are triggers.

### 🧩 Worked: 1. Container With Most Water ⭐

🔗 **[LeetCode 11 · Container With Most Water](https://leetcode.com/problems/container-with-most-water/)** — *Medium*

**Medium** — the cleanest "prove the greedy pointer move" problem.

**Paraphrased statement.** Given bar heights, pick two bars forming a container;
maximise `min(height) × width` of water held.

**Expected output.** For `[1,8,6,2,5,4,8,3,7]`, return `49`, produced by the bars at
indices `1` and `8`.

**Clues from the question.** "Two boundaries", "maximise area/volume between them",
non-negative heights, and an O(n) target suggest proving that one endpoint can be
removed after each comparison.

**Brute force.** All pairs → **O(n²)**.

**Key insight.** [Proved above](#container-with-most-water--proving-the-move-rule):
move the **shorter** pointer inward — keeping the shorter line can never beat the
current area (width only shrinks, height still capped by the short side).

**Alternatives and trade-offs.** Checking all pairs is simple but O(n²). Sorting is
illegal because width depends on original indices. Precomputed maxima do not tell
which two boundaries maximise the product. The converging sweep wins because one
endpoint can be proved useless after every comparison.

```kotlin
fun maxArea(h: IntArray): Int {
    var lo = 0; var hi = h.size - 1; var best = 0
    while (lo < hi) {
        best = maxOf(best, minOf(h[lo], h[hi]) * (hi - lo))
        if (h[lo] < h[hi]) lo++ else hi--
    }
    return best
}
```

**Correctness invariant.** Before each loop, the best pair is either already in
`best` or still uses two indices inside `[lo,hi]`. Removing the shorter endpoint is
safe: every future pair using it has less width and cannot have a taller limiting
side.

**Kotlin/state walkthrough.**
1. Start with maximum width and compute the current bottleneck height and area.
2. Update `best` if this area is larger.
3. Advance only the shorter side; width falls, so only replacing the bottleneck
   with a taller line can improve the answer.

**Dry run** on `[1, 8, 6, 2, 5, 4, 8, 3, 7]`:

| lo | hi | h[lo] | h[hi] | area | move |
|----|----|-------|-------|------|------|
| 0 | 8 | 1 | 7 | 8 | lo++ (1<7) |
| 1 | 8 | 8 | 7 | **49** | hi-- (8>7) |
| 1 | 7 | 8 | 3 | 18 | hi-- |
| 1 | 6 | 8 | 8 | 40 | hi-- |
| … | … | … | … | ≤49 | … |

Answer **49**. ✓

**Complexity.** O(n)/O(1). **Why:** the move rule discards only provably-inferior
containers, preserving the optimum inside `[lo, hi]`.

**Variants.** Trapping Rain Water (below) uses related reasoning. "Most water with 3
walls" and 2D "trapping rain water II" (heap-based, LC 407).

---

### 🧩 Worked: 2. 3Sum ⭐

🔗 **[LeetCode 15 · 3Sum](https://leetcode.com/problems/3sum/)** — *Medium*

**Medium** — the archetypal "sort then two-pointer with dedup" problem.

**Paraphrased statement.** Find all **unique** value triplets summing to zero.

**Expected output.** For `[-1,0,1,2,-1,-4]`, return
`[[-1,-1,2],[-1,0,1]]`; triplet order is not important.

**Clues from the question.** "Triplet sum = target", "unique triplets", and no need
to keep input order → sort first. Then a small sum tells us to move left, a large
sum tells us to move right, and duplicates sit next to each other.

**Brute force.** Three nested loops + a set to dedup → **O(n³)**.

**Key insight.** Sort. Fix `a[i]`; two-pointer the rest for `−a[i]`. Sorting makes
duplicates adjacent so you can skip them in O(1), and lets you `break` once `a[i] >
0`.

**Alternatives and trade-offs.** Three loops plus a result set is O(n³). Fixing one
value and hashing complements is O(n²) expected but needs careful duplicate checks
in every pass and O(n) extra space. Sort + two pointers always takes O(n²), uses
O(1) extra space beyond sorting/output, and keeps duplicate checks local.

```kotlin
fun threeSum(nums: IntArray): List<List<Int>> {
    nums.sort()
    val res = ArrayList<List<Int>>()
    for (i in 0 until nums.size - 2) {
        if (nums[i] > 0) break
        if (i > 0 && nums[i] == nums[i - 1]) continue
        var lo = i + 1; var hi = nums.size - 1
        while (lo < hi) {
            val s = nums[i].toLong() + nums[lo].toLong() + nums[hi].toLong()
            when {
                s < 0L -> lo++
                s > 0L -> hi--
                else -> {
                    res.add(listOf(nums[i], nums[lo], nums[hi]))
                    lo++; hi--
                    while (lo < hi && nums[lo] == nums[lo - 1]) lo++
                    while (lo < hi && nums[hi] == nums[hi + 1]) hi--
                }
            }
        }
    }
    return res
}
```

**Correctness invariant.** For one fixed `nums[i]`, every pair outside `[lo,hi]`
has already been used or proved impossible. Because the array is sorted, only
`lo++` can raise a small sum and only `hi--` can lower a large sum. Skipping equal
values stops duplicate triplets.

**Kotlin/state walkthrough.**
1. Sort, skip a repeated fixed value, and stop once it is positive.
2. Compare the three-value sum; move `lo` right to increase it or `hi` left to
   decrease it.
3. On zero, emit the triplet, move both pointers, then cross adjacent duplicates
   before continuing.

**Dry run** on `[-1, 0, 1, 2, -1, -4]` → sorted `[-4,-1,-1,0,1,2]`:

| i | a[i] | lo,hi sweep | triplets |
|---|------|-------------|----------|
| 0 | −4 | needs 4; max pair 1+2=3 | none |
| 1 | −1 | `lo=2(-1), hi=5(2)` → sum 0; emit. Then `lo=3(0), hi=4(1)` → sum 0; emit | [−1,−1,2], [−1,0,1] |
| 2 | −1 | dup of i=1 → skip | — |
| 3 | 0 | only pair `1+2` is positive; move `hi`, then stop | none |

Answer `[[-1,-1,2], [-1,0,1]]`. ✓

**Complexity.** O(n²) time (outer × two-pointer), O(1) extra beyond output/sort.
**Why:** each fixed `i` runs a correct O(n) opposite-pointer sweep; dedup guarantees
uniqueness.

**Variants.** 3Sum Closest (LC 16) → track min `|sum−target|`. 4Sum (LC 18) → one
more outer loop → O(n³). 3Sum Smaller (LC 259) → count pairs `< target`.

---

### 🧩 Worked: 3. Trapping Rain Water ⭐

🔗 **[LeetCode 42 · Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/)** — *Hard*

**Hard** — the two-pointer O(1)-space version and why the smaller known maximum is
safe to process.

**Paraphrased statement.** Given non-negative bar heights, compute the total units
of rainwater held above the bars.

**Expected output.** For `[0,1,0,2,1,0,1,3,2,1,2,1]`, return `6`.

**Clues from the question.** "Water trapped between bars", each column depends on
the lower of its best left and right walls, and O(1) extra space → calculate the
side whose known maximum is lower, then move inward.

**Brute force.** For each column, scan left and right for the max walls →
**O(n²)**. Precomputed `leftMax[]`/`rightMax[]` arrays → O(n) time but O(n) space.

**Key insight.** [Proved above](#trapping-rain-water--why-the-smaller-known-maximum-is-safe):
converge two pointers. When `leftMax <= rightMax`, the next left column's water is
fixed by `leftMax`, so advance left and calculate it. Otherwise do the symmetric
step from the right.

**Alternatives and trade-offs.** Scanning left and right for every column costs
O(n²). Precomputed `leftMax` and `rightMax` arrays are easy to understand and take
O(n) time, but also O(n) space. A stack of decreasing bar heights is O(n), but its
basin calculations are harder to explain. Two pointers keep O(n) time and use only
O(1) extra space.

```kotlin
fun trap(h: IntArray): Int {
    if (h.isEmpty()) return 0
    var lo = 0; var hi = h.size - 1
    var leftMax = h[lo]; var rightMax = h[hi]; var water = 0
    while (lo < hi) {
        if (leftMax <= rightMax) {
            lo++; leftMax = maxOf(leftMax, h[lo]); water += leftMax - h[lo]
        } else {
            hi--; rightMax = maxOf(rightMax, h[hi]); water += rightMax - h[hi]
        }
    }
    return water
}
```

**Correctness invariant.** Every column outside `[lo,hi]` has been counted once and
will never change. If `leftMax <= rightMax`, a right wall at least as high as
`rightMax` already exists, so the next left column is limited by `leftMax`. The
same reasoning works from the right.

**Kotlin/state walkthrough.**
1. Start with `leftMax` and `rightMax` equal to the two endpoint heights.
2. If `leftMax <= rightMax`, move `lo` inward, update `leftMax`, and add the water
   above that new column.
3. Otherwise do the same from the right. Never revisit a resolved column.

**Dry run** on `[0,1,0,2,1,0,1,3,2,1,2,1]` (zero-addition rows compressed):

| resolved index | side | side max after update | water added | total |
|----------------|------|-----------------------|-------------|-------|
| 2 (`h=0`) | left | 1 | 1 | 1 |
| 4 (`h=1`) | left | 2 | 1 | 2 |
| 5 (`h=0`) | left | 2 | 2 | 4 |
| 6 (`h=1`) | left | 2 | 1 | 5 |
| 9 (`h=1`) | right | 2 | 1 | **6** |

Every omitted resolved column adds `0`; the final total is **6**. ✓

**Complexity.** O(n) time, O(1) space. **Why:** each column is resolved once from
the side with the smaller known maximum.

**Variants.** Precomputed-arrays version (simpler to derive, O(n) space). Trapping
Rain Water II (2D, LC 407) → min-heap on the boundary. Container With Most Water
(different: no interior columns).

---

### 🧩 Worked: 4. Longest Substring Without Repeating Characters ⭐

🔗 **[LeetCode 3 · Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/)** — *Medium*

**Medium** — the canonical variable window + last-seen map.

**Paraphrased statement.** Return the length of the longest contiguous substring
whose characters are all distinct.

**Expected output.** For `"abcabcbb"`, return `3` (for example, `"abc"`).

**Clues from the question.** "Longest substring", "no repeats", and contiguous
characters → use a variable window. Adding a repeated character can only break the
rule; removing characters can only help. A last-seen map lets `left` jump directly.

**Brute force.** All substrings, check distinctness → **O(n²)** or worse.

**Key insight.** Keep a window `[left, right]` with no repeats. On seeing `s[right]`,
if it occurred at index `≥ left`, jump `left` to just past that occurrence. A
`char → last index` map makes the jump O(1).

**Alternatives and trade-offs.** Enumerating starts and extending with a set is
O(n²). A frequency-window version is also O(n) but may move `left` one step at a
time. A fixed-size alphabet can use an index array instead of a map for lower
constants; the map is safer for arbitrary characters.

```kotlin
fun lengthOfLongestSubstring(s: String): Int {
    val last = HashMap<Char, Int>(); var left = 0; var best = 0
    for (right in s.indices) {
        last[s[right]]?.let { if (it >= left) left = it + 1 }
        last[s[right]] = right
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

**Complexity.** O(n) time, O(min(n, alphabet)) space. **Why:** `left` and `right`
each advance ≤ n times (amortised O(n)); distinctness monotone → window correct.

**Variants.** At most k distinct (LC 340). At most **two** distinct (LC 159). With
at most k replacements → Longest Repeating Character Replacement (LC 424).

---

### 🧩 Worked: 5. Minimum Window Substring ⭐

🔗 **[LeetCode 76 · Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/)** — *Hard*

**Hard** — the flagship "shrink-while-valid" window with a coverage counter.

**Paraphrased statement.** Return the shortest substring of `s` whose character
multiset covers all characters of `t`; return `""` if no such window exists.

**Expected output.** For `s = "ADOBECODEBANC"` and `t = "ABC"`, return `"BANC"`.

**Clues from the question.** "Smallest/shortest window containing all of …", each
repeated character in `t` must be included the required number of times, and order
does not matter → grow until covered, then shrink while coverage remains valid.

**Brute force.** All substrings, check coverage → **O(n²·|t|)**.

**Key insight.** Expand `right` until the window covers `t` (`formed == required`),
then **shrink `left` while still covered**, recording the minimum. A `formed` counter
tracks how many required characters are fully satisfied, so validity is O(1).

**Alternatives and trade-offs.** Checking every substring is quadratic or worse.
Rechecking the entire frequency map at each pointer move adds an alphabet factor.
An array replaces maps for a known small alphabet, but the `formed`/`required`
logic is the same. The variable window wins because coverage grows monotonically
on expansion and can be restored by shrinking.

```kotlin
fun minWindow(s: String, t: String): String {
    if (t.isEmpty() || s.length < t.length) return ""
    val need = HashMap<Char, Int>(); for (c in t) need.merge(c, 1, Int::plus)
    val required = need.size; val window = HashMap<Char, Int>()
    var formed = 0; var left = 0; var bestLen = Int.MAX_VALUE; var bestL = 0
    for (right in s.indices) {
        val c = s[right]; window.merge(c, 1, Int::plus)
        if (window[c] == need[c]) formed++
        while (formed == required) {
            if (right - left + 1 < bestLen) { bestLen = right - left + 1; bestL = left }
            val lc = s[left]; window.merge(lc, -1, Int::plus)
            if (window[lc]!! < (need[lc] ?: 0)) formed--
            left++
        }
    }
    return if (bestLen == Int.MAX_VALUE) "" else s.substring(bestL, bestL + bestLen)
}
```

**Correctness invariant.** `formed` is the number of required character types whose
needed count is currently met. When `formed == required`, the window covers `t`.
Shrinking until coverage breaks finds the shortest valid window ending at this
`right`.

**Kotlin/state walkthrough.**
1. Build target counts and include `s[right]`; increment `formed` only when a
   requirement becomes exactly satisfied.
2. While all requirements are satisfied, record a shorter answer before removing
   `s[left]`.
3. If removal drops a required count below its need, decrement `formed`; expansion
   resumes from the next `right`.

**Dry run** on `s = "ADOBECODEBANC"`, `t = "ABC"` (required = 3):

| phase | window | formed | best so far |
|-------|--------|--------|-------------|
| expand to `ADOBEC` | A,B,C covered | 3 | "ADOBEC" (6) |
| shrink → `DOBEC`… | drop A → formed 2 | 2 | — |
| expand to `…BANC` | covers A,B,C | 3 | "BANC" (4) |

Answer **"BANC"**. ✓

**Complexity.** O(|s| + |t|) time, O(alphabet) space. **Why:** `left`/`right`
advance ≤ |s| times total (amortised O(n)); coverage is monotone under
grow/shrink.

**Variants.** Fixed-length anagram windows: Find All Anagrams (LC 438), Permutation
in String (LC 567) — fixed window + exact count match. Min window subsequence
(LC 727) is different (order matters) → DP/two-pointer hybrid.

---

### 🧩 Worked: 6. Subarrays with K Different Integers ⭐

🔗 **[LeetCode 992 · Subarrays with K Different Integers](https://leetcode.com/problems/subarrays-with-k-different-integers/)** — *Hard*

**Hard** — the "exactly k = atMost(k) − atMost(k−1)" transformation.

**Paraphrased statement.** Count contiguous subarrays containing **exactly** `k`
distinct integer values.

**Expected output.** For `[1,2,1,2,3]` and `k = 2`, return `7`.

**Clues from the question.** "Exactly `k` distinct", contiguous subarrays, and a
large input rule out O(n²). "Exactly" is hard to maintain directly: adding one
value may move the count below, to, or above `k`. "At most `k`" has a simple window,
so count two at-most cases and subtract.

**Brute force.** All subarrays, count distinct each → **O(n²)**.

**Key insight.** [Proved above](#the-exactly-k--atmostk--atmostk1-trick):
`exactly(k) = atMost(k) − atMost(k−1)`, and `atMost` counts via a monotone window
adding `right − left + 1` per position.

**Alternatives and trade-offs.** Trying every start is O(n²). A one-pass method can
keep two different left pointers and count exactly `k` directly, but it is harder
to write and prove. Prefix sums help with exact numeric sums, not exact distinct
counts. Two `atMost` passes are still O(n) and reuse the same simple helper.

```kotlin
fun subarraysWithKDistinct(a: IntArray, k: Int): Int = atMost(a, k) - atMost(a, k - 1)
private fun atMost(a: IntArray, k: Int): Int {
    if (k < 0) return 0
    val cnt = HashMap<Int, Int>(); var left = 0; var res = 0
    for (right in a.indices) {
        cnt.merge(a[right], 1, Int::plus)
        while (cnt.size > k) { val lv = a[left]; if (cnt.merge(lv, -1, Int::plus) == 0) cnt.remove(lv); left++ }
        res += right - left + 1
    }
    return res
}
```

**Correctness invariant.** After shrinking for one `right`, `left` is the earliest
valid start with at most `k` distinct values. Every later start is also valid, so
there are `right-left+1` valid subarrays ending here. No earlier start is valid.
Subtracting the two totals leaves only windows with exactly `k` distinct values.

**Kotlin/state walkthrough.**
1. Include `a[right]`; while there are too many distinct values, decrement/remove
   `a[left]` and advance `left`.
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

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| ⭐ | Two Sum II — Sorted (167) | Easy | "sorted, pair = target" | converge from both ends | O(n)/O(1) |
| ⭐ | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) (125) | Easy | "reads same both ways" | pointers from ends, skip non-alnum | O(n)/O(1) |
| ⭐ | Remove Duplicates Sorted Array (26) | Easy | "in place, sorted, unique" | slow/fast write pointer | O(n)/O(1) |
| ⭐ | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) (283) | Easy | "shift, keep order, in place" | slow/fast partition | O(n)/O(1) |
| ⭐ | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) (88) | Easy | "merge into A in place" | two pointers filling from the back | O(m+n)/O(1) |
| ⭐ | 3Sum (15) | Medium | "triplet = 0, unique" | sort + two pointers + dedup | O(n²)/O(1) |
| ⭐ | [Sort Colors](https://leetcode.com/problems/sort-colors/) (75) | Medium | "3 values, one pass, in place" | Dutch-flag: low/mid/high pointers | O(n)/O(1) |
| ⭐ | Longest Substring w/o Repeat (3) | Medium | "longest, no repeats" | window + last-seen index map | O(n)/O(Σ) |
| ⭐ | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) (209) | Medium | "shortest subarray sum ≥ s, **positive**" | shrink-while-valid window | O(n)/O(1) |
| | Longest Repeating Char Replacement (424) | Medium | "≤ k replacements, longest same" | window: len − maxFreq ≤ k | O(n)/O(1) |
| | [Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) (438) | Medium | "all anagram start indices" | fixed window + count match | O(n)/O(1) |
| ⭐ | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) (76) | Hard | "smallest window covering t" | shrink-while-valid + coverage counter | O(n)/O(Σ) |
| ⭐ | Subarrays with K Distinct (992) | Hard | "**exactly** k distinct" | atMost(k) − atMost(k−1) | O(n)/O(k) |
| | Shortest Subarray Sum ≥ K (862) | Hard | "shortest sum ≥ k, **negatives**" | ⚠️ NOT a window — prefix + monotonic deque | O(n)/O(n) |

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [05 · Hashing](05-hashing.md) | [README](README.md) | [07 · Binary Search](07-binary-search.md) |
