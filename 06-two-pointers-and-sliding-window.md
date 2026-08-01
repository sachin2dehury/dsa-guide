# 06 · Two Pointers & Sliding Window

> **Two pointers turn O(n²) into O(n).** Instead of re-examining every pair or
> re-summing every window, you keep one or two indices that *only ever move
> forward*, carrying just enough state to avoid redundant work. The catch is
> knowing **when the technique is provably correct** — that hinges on a
> *monotonicity* property most people never articulate. This chapter makes it
> explicit, because "why is the sweep correct?" is the follow-up that separates
> pattern-matchers from problem-solvers.

**In this chapter:**
[Opposite-direction pointers](#opposite-direction-two-pointers) ·
[Same-direction / fast-slow](#same-direction--fast-slow-pointers) ·
[Fixed-size window](#fixed-size-sliding-window) ·
[Variable-size window](#variable-size-sliding-window) ·
[The monotonicity requirement](#the-monotonicity-requirement-the-crux) ·
[Window with a frequency map](#window-with-a-frequency-map) ·
[Exactly-k trick](#the-exactly-k--atmostk--atmostk1-trick) ·
[Merging & intersection](#merging-two-sorted-arrays--intersection) ·
[Amortised analysis](#-amortised-analysis-why-a-nested-while-is-still-on) ·
[Problem set](#-problem-set--two-pointers--sliding-window)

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
        val sum = a[lo] + a[hi]
        when {
            sum == target -> return intArrayOf(lo + 1, hi + 1)
            sum < target  -> lo++          // decision point: need a larger sum
            else          -> hi--          // need a smaller sum
        }
    }
    return intArrayOf()
}
```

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
            val s = nums[i] + nums[lo] + nums[hi]
            when {
                s < 0 -> lo++
                s > 0 -> hi--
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

### Trapping Rain Water — why the shorter side is safe

**🧠 The invariant.** Water above column `i` is `min(maxLeft[i], maxRight[i]) −
h[i]`. The two-pointer version tracks `leftMax` and `rightMax` while converging. Key
claim: **if `leftMax < rightMax`, the water over the left pointer is decided
entirely by `leftMax`** — because the true right-bound is *at least* `rightMax >
leftMax`, so the `min(...)` is `leftMax` no matter what lies between. Hence it's
**safe to finalise the left column and advance `lo`**. Symmetric on the other side.
Each column is resolved exactly once → O(n), O(1) space (vs the O(n)-space
precomputed-arrays version).

```kotlin
// Trapping Rain Water (LC 42), two-pointer O(1) space.
fun trap(h: IntArray): Int {
    var lo = 0; var hi = h.size - 1
    var leftMax = 0; var rightMax = 0; var water = 0
    while (lo < hi) {
        if (h[lo] < h[hi]) {                     // left side is the binding constraint
            leftMax = maxOf(leftMax, h[lo])
            water += leftMax - h[lo]             // safe: right bound >= h[hi] > h[lo]
            lo++
        } else {
            rightMax = maxOf(rightMax, h[hi])
            water += rightMax - h[hi]
            hi--
        }
    }
    return water
}
```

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

// Partition: move all elements failing `pred` to the end, keep order of the rest.
fun partitionStable(a: IntArray, pred: (Int) -> Boolean): Int {
    var slow = 0
    for (fast in a.indices) if (pred(a[fast])) { val t = a[slow]; a[slow] = a[fast]; a[fast] = t; slow++ }
    return slow
}
```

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

**In one line.** Maintain an aggregate (sum, count, frequency) over exactly `k`
consecutive elements; to slide, **add the entering element and remove the leaving
one** — no re-scan.

**🌍 Real-world analogy.** A moving average on a stock chart. To get the next 5-day
average you don't re-add five prices — you add today's and drop the price from six
days ago. One in, one out.

**🧠 Why it works.** The window `[i, i+k)` and `[i+1, i+k+1)` overlap in `k−1`
elements. Recomputing from scratch wastes that overlap (O(k) per step, O(nk)
total). Because the aggregate is **incrementally updatable** — a sum is
`+arriving − leaving`, a frequency map is one increment and one decrement — each
slide is **O(1)**, giving O(n) overall. The invariant: **the aggregate always
reflects exactly the current `k`-wide window.**

```mermaid
flowchart LR
    W1["window [i, i+k)"] -->|"+ a[i+k],  − a[i]"| W2["window [i+1, i+k+1)"]
    W2 --> N["O(1) update, no re-scan"]
```

**Kotlin template.**

```kotlin
// Max sum of any k consecutive elements — the canonical fixed window.
fun maxSumK(a: IntArray, k: Int): Long {
    var sum = 0L
    for (i in 0 until k) sum += a[i]        // first window
    var best = sum
    for (i in k until a.size) {
        sum += a[i] - a[i - k]              // slide: one in, one out
        best = maxOf(best, sum)
    }
    return best
}
```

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

**🧠 Why it works — the universal template.** Maintain the invariant **"the window
`[left, right]` is the *best/only* candidate ending at `right` that satisfies the
constraint"**. Expanding `right` may break the constraint; shrinking `left`
restores it. The correctness rests entirely on the **monotonicity property** below —
without it, the template silently returns wrong answers.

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

**🧠 Why it works.** "Distinct count" and "coverage of a target multiset" **are
monotone** in the window (adding an element can only increase distinctness/coverage
progress; removing can only decrease it), so the sliding window is valid. The map
turns "is the window still valid?" into an O(1) check (a running `distinct` counter,
or a `have == need` counter), so the whole sweep stays O(n).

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

The **at-most-k-distinct** shape is the workhorse; internalise it, because the
[exactly-k trick](#the-exactly-k--atmostk--atmostk1-trick) is built on it:

```kotlin
// Longest substring with at most k distinct chars (LC 340).
fun atMostKDistinctLongest(s: String, k: Int): Int {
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

## 📋 Problem set — Two Pointers & Sliding Window

Ordered easy → hard. ⭐ = must-do. Six worked; the rest are triggers.

### 🧩 Worked: 1. Container With Most Water ⭐

🔗 **[LeetCode 11 · Container With Most Water](https://leetcode.com/problems/container-with-most-water/)** — *Medium*

**Medium** — the cleanest "prove the greedy pointer move" problem.

**Restate.** Given bar heights, pick two bars forming a container; maximise
`min(height) × width` of water held.

**The trigger.** "Two boundaries", "maximise area/volume between them", "O(n)".

**Brute force.** All pairs → **O(n²)**.

**Key insight.** [Proved above](#container-with-most-water--proving-the-move-rule):
move the **shorter** pointer inward — keeping the shorter line can never beat the
current area (width only shrinks, height still capped by the short side).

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

**Restate.** Find all **unique** triplets summing to zero.

**The trigger.** "Triplet sum = target", "no duplicate triplets" → sort + converging
pointers per fixed first element.

**Brute force.** Three nested loops + a set to dedup → **O(n³)**.

**Key insight.** Sort. Fix `a[i]`; two-pointer the rest for `−a[i]`. Sorting makes
duplicates adjacent so you can skip them in O(1), and lets you `break` once `a[i] >
0`.

```kotlin
fun threeSum(nums: IntArray): List<List<Int>> {
    nums.sort()
    val res = ArrayList<List<Int>>()
    for (i in 0 until nums.size - 2) {
        if (nums[i] > 0) break
        if (i > 0 && nums[i] == nums[i - 1]) continue
        var lo = i + 1; var hi = nums.size - 1
        while (lo < hi) {
            val s = nums[i] + nums[lo] + nums[hi]
            when {
                s < 0 -> lo++
                s > 0 -> hi--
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

**Dry run** on `[-1, 0, 1, 2, -1, -4]` → sorted `[-4,-1,-1,0,1,2]`:

| i | a[i] | lo,hi sweep | triplets |
|---|------|-------------|----------|
| 0 | −4 | needs 4; max pair 1+2=3 | none |
| 1 | −1 | −1+ (−1..2): (−1,0,1)? sum0 ✓; (−1,2)? −1+... | [−1,−1,2], [−1,0,1] |
| 2 | −1 | dup of i=1 → skip | — |
| 3 | 0 | 0+1+? no | none |

Answer `[[-1,-1,2], [-1,0,1]]`. ✓

**Complexity.** O(n²) time (outer × two-pointer), O(1) extra beyond output/sort.
**Why:** each fixed `i` runs a correct O(n) opposite-pointer sweep; dedup guarantees
uniqueness.

**Variants.** 3Sum Closest (LC 16) → track min `|sum−target|`. 4Sum (LC 18) → one
more outer loop → O(n³). 3Sum Smaller (LC 259) → count pairs `< target`.

---

### 🧩 Worked: 3. Trapping Rain Water ⭐

🔗 **[LeetCode 42 · Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/)** — *Hard*

**Hard** — the two-pointer O(1)-space version and *why the shorter side is safe*.

**Restate.** Given an elevation map, compute total trapped water.

**The trigger.** "Water trapped between bars", "O(1) space".

**Brute force.** For each column, scan left and right for the max walls →
**O(n²)**. Precomputed `leftMax[]`/`rightMax[]` arrays → O(n) time but O(n) space.

**Key insight.** [Proved above](#trapping-rain-water--why-the-shorter-side-is-safe):
converge two pointers; when `h[lo] < h[hi]`, the left column's water is fixed by
`leftMax` alone (the right bound is provably higher), so finalise it and advance.

```kotlin
fun trap(h: IntArray): Int {
    var lo = 0; var hi = h.size - 1; var leftMax = 0; var rightMax = 0; var water = 0
    while (lo < hi) {
        if (h[lo] < h[hi]) { leftMax = maxOf(leftMax, h[lo]); water += leftMax - h[lo]; lo++ }
        else               { rightMax = maxOf(rightMax, h[hi]); water += rightMax - h[hi]; hi-- }
    }
    return water
}
```

**Dry run** on `[0,1,0,2,1,0,1,3,2,1,2,1]` (abbreviated): the sweep accumulates the
water column-by-column; total = **6**. ✓

**Complexity.** O(n) time, O(1) space. **Why:** each column resolved once under the
"shorter side is binding" invariant.

**Variants.** Precomputed-arrays version (simpler to derive, O(n) space). Trapping
Rain Water II (2D, LC 407) → min-heap on the boundary. Container With Most Water
(different: no interior columns).

---

### 🧩 Worked: 4. Longest Substring Without Repeating Characters ⭐

🔗 **[LeetCode 3 · Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/)** — *Medium*

**Medium** — the canonical variable window + last-seen map.

**Restate.** Length of the longest substring with all distinct characters.

**The trigger.** "Longest substring", "no repeats" → variable window; distinctness
is monotone → window is valid.

**Brute force.** All substrings, check distinctness → **O(n²)** or worse.

**Key insight.** Keep a window `[left, right]` with no repeats. On seeing `s[right]`,
if it occurred at index `≥ left`, jump `left` to just past that occurrence. A
`char → last index` map makes the jump O(1).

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

**Restate.** Smallest substring of `s` that contains every character of `t`
(including multiplicities); `""` if none.

**The trigger.** "Smallest/shortest window containing all of …" → variable window,
shrink while valid, coverage counter.

**Brute force.** All substrings, check coverage → **O(n²·|t|)**.

**Key insight.** Expand `right` until the window covers `t` (`formed == required`),
then **shrink `left` while still covered**, recording the minimum. A `formed` counter
tracks how many required characters are fully satisfied, so validity is O(1).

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

**Restate.** Count contiguous subarrays with **exactly** `k` distinct integers.

**The trigger.** "Exactly k distinct" where "at most k" is a clean window → subtract
two at-mosts.

**Brute force.** All subarrays, count distinct each → **O(n²)**.

**Key insight.** [Proved above](#the-exactly-k--atmostk--atmostk1-trick):
`exactly(k) = atMost(k) − atMost(k−1)`, and `atMost` counts via a monotone window
adding `right − left + 1` per position.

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

**Dry run** on `[1,2,1,2,3]`, `k = 2`: `atMost(2) = 12`, `atMost(1) = 5` → exactly-2
= **7**. ✓ (The seven: `[1,2],[2,1],[1,2],[1,2,1],[2,1,2],[1,2,1,2]` and `[2,3]`.)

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
