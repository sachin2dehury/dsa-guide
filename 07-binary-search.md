# 07 · Binary Search

> **Binary search is not "search a sorted array" — it's "halve any monotone search
> space".** Most candidates memorise three fiddly templates and still off-by-one
> under pressure. This chapter teaches **one** invariant-driven template and derives
> everything else from it — including the highest-value idea in the whole topic:
> **binary search on the answer**, which converts "find the minimum feasible X" into
> a boolean feasibility check. Get this and a whole class of "hard" problems becomes
> mechanical.

**In this chapter:**
[The invariant](#the-invariant-first-framing) ·
[Three loop shapes](#the-three-loop-shapes) ·
[Overflow-safe midpoint](#overflow-safe-midpoint) ·
[lowerBound / upperBound](#lowerbound--upperbound) ·
[Binary search on the answer](#binary-search-on-the-answer) ·
[Rotated arrays](#rotated-sorted-arrays) ·
[2D matrices](#search-in-a-2d-matrix) ·
[Median of two sorted arrays](#median-of-two-sorted-arrays) ·
[Floating point](#binary-search-on-floating-point) ·
[Bugs](#-the-classic-bugs) ·
[Problem set](#-problem-set--binary-search)

---

## The invariant-first framing

### One idea: keep the answer inside `[lo, hi]`

**In one line.** Maintain a range `[lo, hi]` with the invariant **"if the answer
exists, it is inside `[lo, hi]`"**, and each step throw away a half that provably
*cannot* contain it — until the range is one element.

**🌍 Real-world analogy.** Guessing a number in 1–100 where each guess is told
"higher" or "lower". You never re-guess a number you've ruled out; each answer
eliminates half the remaining range. Seven guesses cover 100 numbers because
`2⁷ = 128 > 100`. That "halve the survivors" move is the entire algorithm.

**🧠 Why it works — the load-bearing invariant.** Binary search is correct **iff**
you can, from `a[mid]` alone, decide which half *cannot* contain the answer. That
requires the search space to be **monotone** with respect to your decision: sorted
values (for value search), or a boolean predicate that goes `F, F, …, F, T, T, …, T`
exactly once (for "first true"). Given monotonicity, `pred(mid)` tells you the
answer is entirely in one half, so discarding the other **preserves the
invariant**. Repeat: the range shrinks geometrically, so after `⌈log₂ n⌉` steps it
collapses to the answer. **No monotonicity ⇒ no binary search** — this is the single
most important precondition, and violating it is the deepest bug (see
[searching a non-monotone space](#-the-classic-bugs)).

```mermaid
flowchart LR
    A["[lo ......... hi]<br/>answer ∈ here"] --> B{"decide from a[mid]"}
    B -->|"answer not in right half"| C["hi = mid or mid-1"]
    B -->|"answer not in left half"| D["lo = mid or mid+1"]
    C --> E["range halved,<br/>invariant preserved"]
    D --> E
```

**🤔 In plain English.**

| Piece | Role |
|-------|------|
| `[lo, hi]` | the range still possibly containing the answer |
| invariant | "answer, if any, is in `[lo, hi]`" — true at every step |
| `mid` decision | proves one half is answer-free → discard it |
| termination | range shrinks each step → O(log n) |

**⭐ The one template to remember** — "find the first index where a monotone
predicate is true":

```kotlin
// pred is monotone: false...false, true...true. Returns the FIRST index where
// pred is true, or `hi` (the exclusive upper sentinel) if it's never true.
fun firstTrue(loIncl: Int, hiExcl: Int, pred: (Int) -> Boolean): Int {
    var lo = loIncl; var hi = hiExcl        // search space [lo, hi)
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2        // floor; overflow-safe (see below)
        if (pred(mid)) hi = mid             // mid MIGHT be the answer → keep it
        else           lo = mid + 1         // mid is false → discard it
    }
    return lo                               // lo == hi: the boundary
}
```

Almost every binary-search problem is this template with a different `pred`:
exact-search, lower/upper bound, "binary search on the answer", peak-finding — all
below are derived from it, not memorised separately.

**⏱️ Complexity.** **O(log n)** comparisons; each `pred` call is O(1) for value
search, or O(n) for feasibility checks (so "BS on the answer" is O(n log range)).
Space **O(1)** iterative (O(log n) if you write it recursively).

**🎯 How to recognise it.** "**Sorted**" + "find / count / insert position". "Find
the **minimum/maximum X such that** …" (BS on answer). "Monotone predicate". Target
constraints like `n ≤ 10⁹` with an O(log n) expectation.

**🐛 Bugs & edge cases.** The whole ["classic bugs"](#-the-classic-bugs) section —
infinite loops, wrong bound updates, off-by-one, non-monotone space. Read it.

**🎤 How interviewers probe it.**
- *"Why must the space be monotone / sorted?"* → otherwise `a[mid]` can't rule out a
  half; the invariant breaks.
- *"Derive lower/upper bound from your template."* → just change `pred`.
- *"What's the search space here?"* (for a BS-on-answer problem) → the *answer's*
  range, not the array's indices.

---

## The three loop shapes

You'll see three conventions in the wild. They're **equivalent**; pick one and know
*why it terminates*. The confusion (and most bugs) come from mixing their rules.

| Shape | Range meaning | Loop | Update on "go right" / "go left" | Returns |
|-------|---------------|------|----------------------------------|---------|
| **Closed** | `[lo, hi]` inclusive both ends | `while (lo <= hi)` | `lo = mid+1` / `hi = mid-1` | `-1` or `mid` on match |
| **Half-open converge** | `[lo, hi)` — `hi` exclusive | `while (lo < hi)` | `lo = mid+1` / `hi = mid` | `lo` (the boundary) |
| **Exclusive bounds** | `(lo, hi)` both exclusive | `while (lo + 1 < hi)` | `lo = mid` / `hi = mid` | `lo` or `hi` as boundary |

### Closed range `while (lo <= hi)` — exact match

**🧠 Why it can't infinite-loop.** Both branches move a pointer **strictly past**
`mid` (`lo = mid+1` or `hi = mid-1`), so the interval `[lo, hi]` strictly shrinks
every iteration. When `target` is absent, `lo` eventually exceeds `hi` and the loop
exits. The key: **never** write `lo = mid` or `hi = mid` in this shape — that can
leave the interval unchanged and hang.

```kotlin
// Binary Search (LC 704): classic exact search on a closed range.
fun search(a: IntArray, target: Int): Int {
    var lo = 0; var hi = a.size - 1                 // closed [lo, hi]
    while (lo <= hi) {
        val mid = lo + (hi - lo) / 2
        when {
            a[mid] == target -> return mid
            a[mid] < target  -> lo = mid + 1        // discard [lo, mid]
            else             -> hi = mid - 1        // discard [mid, hi]
        }
    }
    return -1
}
```

### Half-open `while (lo < hi)` — find a boundary

**🧠 Why it can't infinite-loop.** This is the `firstTrue` template. `mid = lo +
(hi−lo)/2` is `< hi` whenever `lo < hi` (floor division). So `hi = mid` strictly
decreases `hi`, and `lo = mid+1` strictly increases `lo` — the gap always shrinks,
converging to `lo == hi`. Because `hi = mid` **keeps** `mid`, this shape naturally
finds the *first* true — ideal for lower/upper bound and "leftmost" answers.

### Exclusive bounds `while (lo + 1 < hi)`

**🧠 Why it can't infinite-loop.** The loop stops when `lo` and `hi` are *adjacent*
(`lo + 1 == hi`), so there's always at least one index strictly between them for
`mid`; both `lo = mid` and `hi = mid` make real progress. You then check `lo`/`hi`
explicitly at the end. It's popular for peak/boundary problems because it never
reads out of bounds, at the cost of a post-loop check.

### The ceiling-midpoint gotcha (finding the *last* true)

To find the **last** index where `pred` is true (`lo = mid` keeps `mid`, `hi = mid −
1` discards), you **must** bias `mid` **upward** or you loop forever:

```kotlin
// LAST index where pred is true (mirror of firstTrue).
fun lastTrue(loIncl: Int, hiIncl: Int, pred: (Int) -> Boolean): Int {
    var lo = loIncl; var hi = hiIncl
    while (lo < hi) {
        val mid = lo + (hi - lo + 1) / 2    // CEILING — biases toward hi
        if (pred(mid)) lo = mid             // keep mid
        else           hi = mid - 1         // discard mid
    }
    return lo
}
```

Why the ceiling? With `lo = mid` and a *floor* midpoint, when `hi = lo + 1` you get
`mid = lo`, then `lo = mid = lo` — **no progress, infinite loop**. The `+1` makes
`mid = hi` in that case, so `lo` advances. **Rule of thumb: whenever a branch does
`lo = mid` (not `mid+1`), use the ceiling midpoint.**

```mermaid
flowchart TD
    A["branch sets lo = mid?"] -->|yes| B["use CEILING mid = lo + (hi-lo+1)/2"]
    A -->|no, uses lo = mid+1| C["use FLOOR mid = lo + (hi-lo)/2"]
    B --> D["progress guaranteed"]
    C --> D
```

**🎤 How interviewers probe it.** *"Your loop hangs on two elements — why?"* → `lo =
mid` with a floor midpoint; fix with the ceiling. *"`<=` vs `<` — which and why?"* →
closed range needs `<=` and `mid±1`; converging needs `<` and `hi = mid`.

---

## Overflow-safe midpoint

**⚠️ `(lo + hi) / 2` can overflow.** If `lo` and `hi` are large `Int`s, `lo + hi`
can exceed `Int.MAX_VALUE` (~2.1×10⁹) and **wrap negative**, making `mid` negative →
out-of-bounds or wrong half. This is a real, famous bug (it lived in the JDK's own
`Arrays.binarySearch` for nine years). Two safe forms:

```kotlin
val mid = lo + (hi - lo) / 2      // subtract first: (hi - lo) fits, add back to lo
val mid = (lo + hi) ushr 1        // unsigned right shift: treats the sum as 32-bit unsigned
```

**🧠 Why they're safe.** `lo + (hi − lo) / 2` never forms the dangerous `lo + hi`
sum — `hi − lo` is a valid non-negative `Int` (assuming `lo ≤ hi`), halving it is
fine, and adding to `lo` stays in range. The `ushr` trick lets the sum overflow into
the sign bit but interprets it as **unsigned**, so the shift recovers the correct
average for non-negative indices. Use `lo + (hi − lo) / 2` by default — it's clearer
and works for the "binary search on the answer" case where `lo`/`hi` are *values*
(possibly up to 10⁹), not just array indices.

> Both compute the **floor**. For the ceiling (needed when a branch does `lo =
> mid`), use `lo + (hi − lo + 1) / 2`.

**🎤 How interviewers probe it.** *"Any bug in `mid = (lo+hi)/2`?"* → overflow for
large bounds; the fix and *why*. This is a favourite one-line "do you know the
footgun?" check (Microsoft/Google).

---

## lowerBound / upperBound

### First `≥ x`, first `> x`, and count-of-x — all from `firstTrue`

**In one line.** `lowerBound(x)` = first index with `a[i] ≥ x`; `upperBound(x)` =
first index with `a[i] > x`; and `count(x) = upperBound − lowerBound` falls out for
free.

**🧠 Why it works.** In a sorted array both predicates are monotone:
`a[i] ≥ x` is `F…FT…T` and `a[i] > x` is `F…FT…T`. Feed each to `firstTrue`. Every
occurrence of `x` sits in `[lowerBound, upperBound)`, so their difference counts
them. This is exactly C++'s `lower_bound`/`upper_bound` and it's the cleanest way to
handle duplicates.

```kotlin
fun lowerBound(a: IntArray, x: Int): Int = firstTrue(0, a.size) { a[it] >= x }
fun upperBound(a: IntArray, x: Int): Int = firstTrue(0, a.size) { a[it] >  x }
fun countOf(a: IntArray, x: Int): Int = upperBound(a, x) - lowerBound(a, x)

// (firstTrue is the template from "The invariant-first framing" above.)
```

```mermaid
flowchart LR
    A["sorted: 1 2 2 2 3 5"] --> B["lowerBound(2) = 1 (first ≥ 2)"]
    A --> C["upperBound(2) = 4 (first > 2)"]
    B --> D["count(2) = 4 − 1 = 3"]
    C --> D
```

**🤔 In plain English.**

| Query | Predicate | Meaning |
|-------|-----------|---------|
| `lowerBound(x)` | `a[i] ≥ x` | insertion point keeping order; first `x` if present |
| `upperBound(x)` | `a[i] > x` | one past the last `x` |
| `count(x)` | — | `upperBound − lowerBound` |

### Kotlin's built-in `binarySearch` contract

Kotlin (via `java.util.Arrays` / `List.binarySearch`) returns:

- **≥ 0**: an index where the element was found (**not necessarily the first**, if
  duplicates exist).
- **< 0**: `-(insertionPoint) - 1`, where `insertionPoint` is where the key *would*
  be inserted to keep the array sorted.

So to recover the insertion point from a negative result:

```kotlin
val idx = a.toList().binarySearch(target)        // or Arrays.binarySearch(a, target)
val insertionPoint = if (idx >= 0) idx else -idx - 1   // -(idx) - 1
```

> ⚠️ **Two gotchas.** (1) On duplicates, the built-in gives you *some* match, not the
> leftmost — if you need the first/last occurrence, **write your own** lowerBound.
> (2) The array **must** be sorted, or the result is meaningless (no error thrown).

**⏱️ Complexity.** O(log n) time, O(1) space.

**🎯 How to recognise it.** "First/last occurrence", "how many equal to x", "insert
position", "smallest element ≥ x" (a floor/ceiling query — a `TreeMap` alternative,
see [hashing](05-hashing.md#hashmap-vs-linkedhashmap-vs-treemap-vs-hashset)).

**🐛 Bugs & edge cases.** Empty array (returns `0` / insertion point 0). All elements
`< x` → `lowerBound == a.size` (a valid "not found" sentinel — don't index with it).
Relying on the built-in for the *first* duplicate.

**🎤 How interviewers probe it.**
- *"Find the first and last position of a target."* → lowerBound and upperBound − 1
  (LC 34, worked below).
- *"Kotlin's `binarySearch` returned −5 — what does that mean?"* → not found;
  insertion point is `4`.
- *"Ceiling of x in a sorted array?"* → `lowerBound(x)`; floor → `lowerBound(x+1) −
  1` or `upperBound(x) − 1`.

---

## Binary search on the answer

### The highest-value idea: search the *answer space*, not the array

**In one line.** When you can't binary-search the *input* but you *can* ask "is a
candidate answer `X` feasible?" — and feasibility is **monotone** in `X` — binary
search over the **range of possible answers**.

**🌍 Real-world analogy.** Finding the lightest backpack that still holds all your
gear. You don't try every gram; you guess a capacity, check "does everything fit?",
and halve: too small → go bigger, fits → try smaller. The "does it fit?" test is a
yes/no with a single flip point, so binary search nails the threshold.

**🧠 Why it works — reframing as `[F, F, F, T, T, T]`.** Define a boolean predicate
`feasible(X)` = "can we achieve the goal with parameter `X`?" For the pattern to
work, `feasible` must be **monotone**: once true, it stays true as `X` relaxes (or
tightens). Then the answer space looks like `F, F, …, F, T, T, …, T` with exactly
one flip, and the optimum is the **first `T`** (for "minimum feasible X") or **last
`T`** (for "maximum feasible X") — which is precisely `firstTrue`/`lastTrue`.

```mermaid
flowchart LR
    subgraph "answer space (X increasing)"
      F1["F"] --> F2["F"] --> F3["F"] --> T1["T ← first feasible = answer"] --> T2["T"] --> T3["T"]
    end
```

**How to *prove* your predicate is monotone** (say this out loud in the interview):
argue that increasing `X` only *loosens* the constraint. E.g. for Koko: a **larger**
eating speed can only take **fewer or equal** hours — you never need *more* hours by
eating faster. So `hoursNeeded(k)` is non-increasing in `k`, hence `feasible(k) =
hoursNeeded(k) ≤ H` is `F…FT…T`. That monotonicity *is* the licence to binary
search.

**The template (find the minimum feasible answer):**

```kotlin
fun minFeasible(loAns: Int, hiAns: Int, feasible: (Int) -> Boolean): Int {
    var lo = loAns; var hi = hiAns          // range of POSSIBLE ANSWERS (values!)
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (feasible(mid)) hi = mid          // mid works → maybe smaller works too
        else               lo = mid + 1      // mid too small/infeasible → go bigger
    }
    return lo
}
```

### Worked shapes of the same idea

**Koko Eating Bananas (LC 875)** — min eating speed to finish in `H` hours:

```kotlin
fun minEatingSpeed(piles: IntArray, h: Int): Int {
    val hi0 = piles.maxOrNull()!!            // eating faster than the biggest pile never helps
    return minFeasible(1, hi0) { k -> hoursNeeded(piles, k) <= h }
}
private fun hoursNeeded(piles: IntArray, k: Int): Long {
    var hours = 0L
    for (p in piles) hours += (p + k - 1L) / k   // ceil(p / k)
    return hours
}
```

**Capacity To Ship Packages Within D Days (LC 1011)** and **Split Array Largest Sum
(LC 410)** are the *same problem*: minimise the largest chunk when partitioning into
`≤ m` contiguous groups. `feasible(cap)` = "can we cover everything in ≤ m groups
with each group ≤ cap?" Monotone: bigger `cap` ⇒ fewer groups needed.

```kotlin
// Split Array Largest Sum (LC 410) == Capacity to Ship Packages (LC 1011)
fun splitArray(nums: IntArray, m: Int): Int {
    val lo = nums.maxOrNull()!!              // a group must hold its largest element
    val hi = nums.sum()                      // one group = everything
    return minFeasible(lo, hi) { cap -> groupsNeeded(nums, cap) <= m }
}
private fun groupsNeeded(nums: IntArray, cap: Int): Int {
    var groups = 1; var cur = 0
    for (x in nums) if (cur + x > cap) { groups++; cur = x } else cur += x
    return groups
}
```

> The **lower bound** of the answer space is `max(element)` (no group can be smaller
> than its biggest item) and the **upper bound** is `sum(all)` (one group). Choosing
> tight bounds is part of the craft. ⚠️ `nums.sum()` can overflow `Int` for large
> inputs — widen to `Long` when constraints demand.

**Minimise Max Distance to Gas Station (LC 774)** and **sqrt / nth-root** are the
**floating-point** members of this family — same predicate framing, but you iterate
a fixed number of times instead of to an exact integer (see
[floating point](#binary-search-on-floating-point)).

**⏱️ Complexity.** **O(n · log(range))** — `log(range)` binary-search steps, each a
feasibility check that scans the input in O(n). Space O(1). This turns
exponential/greedy-search problems into near-linear ones.

**🎯 How to recognise it — the loudest signals.**
- "**Minimise the maximum** …" / "**maximise the minimum** …" (the dead giveaway).
- "Smallest / largest value such that [some condition] holds."
- "Least capacity / speed / time / threshold to achieve X."
- A huge numeric answer range (`10⁹+`) with an easy O(n) feasibility test.

**🐛 Bugs & edge cases.**
- **Search space is the answer's range, not indices** — the most common conceptual
  slip.
- **Predicate not actually monotone** → wrong answer (verify the direction!).
- Wrong bounds (too tight misses the answer; too loose still works but wastes time).
- Overflow in the feasibility sum / midpoint (use `Long`).
- Off-by-one between "min feasible" (`firstTrue`) and "max feasible" (`lastTrue`).

**🎤 How interviewers probe it.**
- *"Prove `feasible` is monotone."* → the "increasing X only loosens the constraint"
  argument (they *will* ask; Google/Amazon).
- *"What are your lo and hi, and why?"* → tightest provable bounds on the answer.
- *"Complexity?"* → O(n log(range)); note the `log` is over the value range.
- *"Minimise the maximum vs maximise the minimum?"* → firstTrue vs lastTrue on the
  flipped predicate.

---

## Rotated sorted arrays

### Binary search when the array is sorted-then-rotated

**In one line.** A rotated sorted array is *two* sorted runs; at each `mid` **one
half is still fully sorted** — detect which, and you can decide where the target (or
the minimum) lives.

**🧠 Why it works.** Rotating a sorted array around a pivot gives `[larger-sorted-run
| smaller-sorted-run]`. For any `mid`, at least one of `[lo, mid]` or `[mid, hi]` is
a contiguous, un-rotated sorted run (you can tell by comparing endpoints). If the
target lies within the *sorted* half's range, recurse there; otherwise it's in the
other half. The invariant "answer ∈ [lo, hi]" holds throughout. Finding the
**minimum** is even cleaner: compare `a[mid]` with `a[hi]` — if `a[mid] > a[hi]` the
rotation point (minimum) is strictly right of `mid`; else it's at `mid` or left.

```kotlin
// Find Minimum in Rotated Sorted Array (LC 153), no duplicates.
fun findMin(a: IntArray): Int {
    var lo = 0; var hi = a.size - 1
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (a[mid] > a[hi]) lo = mid + 1     // min is to the RIGHT of mid
        else                hi = mid         // min is mid or to the LEFT
    }
    return a[lo]                              // lo == hi == index of minimum
}

// Search in Rotated Sorted Array (LC 33): find target's index or -1.
fun searchRotated(a: IntArray, target: Int): Int {
    var lo = 0; var hi = a.size - 1
    while (lo <= hi) {
        val mid = lo + (hi - lo) / 2
        if (a[mid] == target) return mid
        if (a[lo] <= a[mid]) {                        // left half [lo, mid] is sorted
            if (a[lo] <= target && target < a[mid]) hi = mid - 1 else lo = mid + 1
        } else {                                      // right half [mid, hi] is sorted
            if (a[mid] < target && target <= a[hi]) lo = mid + 1 else hi = mid - 1
        }
    }
    return -1
}
```

```mermaid
flowchart TD
    A["a[lo] <= a[mid]?"] -->|yes| B["left half sorted"]
    A -->|no| C["right half sorted"]
    B --> D{"target in [a[lo], a[mid])?"}
    D -->|yes| E["search left: hi = mid-1"]
    D -->|no| F["search right: lo = mid+1"]
    C --> G{"target in (a[mid], a[hi]]?"}
    G -->|yes| H["search right: lo = mid+1"]
    G -->|no| I["search left: hi = mid-1"]
```

### Why duplicates degrade to O(n)

**🧠 The problem with duplicates (LC 81, LC 154).** The whole method relies on
`a[lo] ≤ a[mid]` telling you *which half is sorted*. But if `a[lo] == a[mid] ==
a[hi]` (e.g. `[3, 3, 3, 1, 3]`), you **cannot tell** which side is sorted — the
minimum could be on either side. The only safe move is to **shrink by one**
(`hi--` or `lo++`) and retry. In the worst case (all equal, e.g. `[3,3,3,3,3]`) you
do this `n` times → **O(n)**. Duplicates destroy the "halve every step" guarantee
because a comparison can now be *uninformative*.

```kotlin
// Find Minimum in Rotated Sorted Array II (LC 154), with duplicates → O(n) worst.
fun findMinDup(a: IntArray): Int {
    var lo = 0; var hi = a.size - 1
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        when {
            a[mid] > a[hi] -> lo = mid + 1
            a[mid] < a[hi] -> hi = mid
            else           -> hi--            // a[mid] == a[hi]: can't decide, shrink
        }
    }
    return a[lo]
}
```

**⏱️ Complexity.** O(log n) without duplicates; **O(n) worst case with duplicates**
(all-equal input). Space O(1).

**🎯 How to recognise it.** "Sorted array that has been **rotated**", "find target /
minimum in a rotated array", "pivot unknown". Mention of *possible duplicates* is a
flag to discuss the O(n) degradation.

**🐛 Bugs & edge cases.** Comparing against `a[hi]` (robust) vs `a[lo]` (needs extra
care) for finding the min. The `a[lo] <= a[mid]` must be `<=` (not `<`) to handle a
two-element sorted half. Not rotated at all (still works). Single element.

**🎤 How interviewers probe it.**
- *"What if there are duplicates?"* → can't always halve; O(n) worst case; explain
  *why* (uninformative comparison). A classic Meta/Amazon follow-up.
- *"Find the rotation count?"* → it's the index of the minimum.
- *"Two sorted halves — how do you know which is sorted?"* → compare `a[lo]` and
  `a[mid]`.

---

## Search in a 2D matrix

### Two very different matrices, two techniques

**In one line.** A **fully sorted** matrix (row-major sorted end-to-end) → binary
search a virtual 1D array in O(log mn). A **row- and column-sorted** matrix (rows
increase, columns increase, but rows aren't globally ordered) → **staircase** search
from the top-right corner in O(m + n).

**🧠 Why the flattened binary search works (LC 74).** If each row's first element
exceeds the previous row's last, the matrix read row-by-row is one sorted sequence of
length `m·n`. Index `k` maps to cell `(k / cols, k % cols)` — the exact
[row-major conversion](04-arrays-and-strings.md#row-major-indexing--index--r-c). So
run the ordinary template over `[0, m·n)`.

```kotlin
// Search a 2D Matrix (LC 74): fully sorted → treat as one sorted array.
fun searchMatrix(m: Array<IntArray>, target: Int): Boolean {
    val rows = m.size; val cols = m[0].size
    var lo = 0; var hi = rows * cols - 1
    while (lo <= hi) {
        val mid = lo + (hi - lo) / 2
        val v = m[mid / cols][mid % cols]          // flat index → (r, c)
        when {
            v == target -> return true
            v < target  -> lo = mid + 1
            else        -> hi = mid - 1
        }
    }
    return false
}
```

**🧠 Why the staircase works (LC 240) and why it's O(m + n).** Start at the
**top-right** cell `(0, cols−1)`. This corner is special: it's the **largest in its
row** and the **smallest in its column**. So one comparison eliminates an entire row
or column:

- `value > target` → everything **below** in this column is even larger → the column
  is useless → move **left** (`col--`).
- `value < target` → everything **left** in this row is even smaller → the row is
  useless → move **down** (`row++`).

Each step removes one full row or one full column, and there are only `m` rows and
`n` columns to remove, so at most **m + n** steps. (Top-right or bottom-left work;
top-left / bottom-right do **not** — there the comparison is ambiguous, exactly like
the duplicate-rotation problem.)

```kotlin
// Search a 2D Matrix II (LC 240): rows & cols sorted → staircase from top-right.
fun searchMatrixII(m: Array<IntArray>, target: Int): Boolean {
    if (m.isEmpty() || m[0].isEmpty()) return false
    var r = 0; var c = m[0].size - 1                 // top-right corner
    while (r < m.size && c >= 0) {
        val v = m[r][c]
        when {
            v == target -> return true
            v > target  -> c--                       // drop this column
            else        -> r++                       // drop this row
        }
    }
    return false
}
```

```mermaid
flowchart LR
    S["start top-right (0, cols-1)"] --> Q{"v vs target"}
    Q -->|"v > target"| L["c-- (eliminate column)"]
    Q -->|"v < target"| D["r++ (eliminate row)"]
    Q -->|"v == target"| F["found ✓"]
    L --> Q
    D --> Q
```

**🤔 In plain English.**

| Matrix type | Property | Technique | Complexity |
|-------------|----------|-----------|------------|
| Fully sorted (LC 74) | row-major globally sorted | binary search flattened | O(log mn) |
| Row & col sorted (LC 240) | each row ↑, each col ↑ | staircase from a corner | O(m + n) |

**⏱️ Complexity.** LC 74: O(log(m·n)) = O(log m + log n). LC 240: O(m + n). Both O(1)
space.

**🎯 How to recognise it.** "Matrix where each row is sorted **and the first of each
row > last of the previous**" → flatten + binary search. "Each row sorted **and each
column sorted**" (weaker) → staircase.

**🐛 Bugs & edge cases.** Confusing the two matrix types (flattened binary search is
**wrong** on a merely row/col-sorted matrix). Empty matrix / empty first row.
Starting the staircase at the wrong corner (top-left doesn't work). `mid % cols` vs
`mid / cols` swapped.

**🎤 How interviewers probe it.**
- *"Why start at the top-right, not top-left?"* → top-right disambiguates row-vs-col
  elimination; top-left doesn't.
- *"Can you binary search LC 240?"* → not directly across the whole matrix; you can
  binary-search each row (O(m log n)) but staircase O(m+n) is simpler/often better.
- *"k-th smallest in a sorted matrix?"* → binary search on the *value* + count-≤-x
  via staircase (LC 378) — a BS-on-answer hybrid.

---

## Median of two sorted arrays

### The hard capstone: partition-based binary search

**In one line.** Don't merge — **binary-search a partition point** that splits both
arrays so the combined left half holds the smaller half of all elements, with every
left element ≤ every right element. O(log(min(m, n))).

**🧠 Why it works — the partition invariant.** Cut array `A` after `i` elements and
`B` after `j` elements with **`i + j = ⌈(m+n)/2⌉`** — so the two left parts together
are exactly the lower half (plus the middle for odd totals). The partition is
**correct** when *both* cross-conditions hold:

```
A[i-1] ≤ B[j]   AND   B[j-1] ≤ A[i]
```

This guarantees **everything on the left ≤ everything on the right**. When it holds,
the median is read straight off the boundary: for an odd total it's
`max(A[i-1], B[j-1])` (the largest left element); for even it's the average of that
and `min(A[i], B[j])` (the smallest right element). We binary-search `i` (over the
**smaller** array, so the range is `[0, m]` and `j` is determined): if
`A[i-1] > B[j]`, we took too many from `A` → move `i` left; if `B[j-1] > A[i]`, too
few → move `i` right. Sentinels `±∞` handle the edges where a partition sits at an
array's start or end.

```mermaid
flowchart LR
    subgraph A
      AL["A[..i-1]"] --- AR["A[i..]"]
    end
    subgraph B
      BL["B[..j-1]"] --- BR["B[j..]"]
    end
    C["valid when A[i-1] ≤ B[j] AND B[j-1] ≤ A[i]"] --> M["median from the 4 boundary values"]
```

**Kotlin solution.**

```kotlin
// Median of Two Sorted Arrays (LC 4). O(log(min(m, n))).
fun findMedianSortedArrays(nums1: IntArray, nums2: IntArray): Double {
    if (nums1.size > nums2.size) return findMedianSortedArrays(nums2, nums1)  // A = smaller
    val m = nums1.size; val n = nums2.size
    val half = (m + n + 1) / 2                    // size of the combined LEFT part
    var lo = 0; var hi = m
    while (lo <= hi) {
        val i = lo + (hi - lo) / 2                // cut in A
        val j = half - i                          // cut in B (determined by i)
        val aLeft  = if (i == 0) Int.MIN_VALUE else nums1[i - 1]
        val aRight = if (i == m) Int.MAX_VALUE else nums1[i]
        val bLeft  = if (j == 0) Int.MIN_VALUE else nums2[j - 1]
        val bRight = if (j == n) Int.MAX_VALUE else nums2[j]
        if (aLeft <= bRight && bLeft <= aRight) { // correct partition
            return if ((m + n) % 2 == 1) maxOf(aLeft, bLeft).toDouble()
                   else (maxOf(aLeft, bLeft) + minOf(aRight, bRight)) / 2.0
        } else if (aLeft > bRight) hi = i - 1     // took too many from A
        else                       lo = i + 1     // took too few from A
    }
    return 0.0                                     // unreachable for valid input
}
```

**Dry run** on `A = [1, 3]`, `B = [2]` (m=2, n=1, half=(3+1)/2=2):

| i | j=2−i | aLeft | aRight | bLeft | bRight | valid? |
|---|-------|-------|--------|-------|--------|--------|
| 1 | 1 | 1 | 3 | 2 | +∞ | `1≤+∞` ✓ and `2≤3` ✓ → valid |

Odd total → median = `max(aLeft, bLeft) = max(1, 2) = 2`. ✓

**⏱️ Complexity.** **O(log(min(m, n)))** time (binary search over the smaller array),
**O(1)** space. Merging would be O(m + n) — this is exponentially better and the
whole point.

**🎯 How to recognise it.** "Median of two **sorted** arrays in **O(log …)**",
"k-th smallest across two sorted arrays" (the general form). If O(m+n) is acceptable,
a merge is far simpler — reach for this only when logarithmic is required.

**🐛 Bugs & edge cases.**
- **Always binary-search the smaller array**, or `j` can go out of range.
- `±∞` sentinels for partitions at the boundaries (`i = 0`, `i = m`, etc.).
- `half = (m + n + 1) / 2` (the `+1`) puts the extra element on the **left** so odd
  medians read from the left side uniformly.
- Empty array (one of them size 0) must still work via the sentinels.

**🎤 How interviewers probe it.**
- *"Why search only the smaller array?"* → keeps `j = half − i` in `[0, n]` and the
  complexity `log(min)`.
- *"Generalise to the k-th element."* → same partition idea targeting size `k`.
- *"Why the `+1` in `half`?"* → handles odd totals so the median is on the left.
- This is a well-known *hard* problem; interviewers care more about the **partition
  invariant explanation** than flawless first-try code.

---

## Binary search on floating point

### Fixed iterations vs epsilon

**In one line.** On real numbers you can't hit an exact boundary, so either loop a
**fixed number of iterations** (each halves the interval) or loop **until
`hi − lo < ε`** — fixed iterations is safer.

**🧠 Why fixed iterations wins.** Floating-point can't represent most reals exactly,
so an `while (hi - lo > eps)` loop can **stall** (the interval stops shrinking below
machine precision) → infinite loop. A **fixed count** sidesteps this: each iteration
halves the range, so `k` iterations give precision `(hi₀ − lo₀) / 2ᵏ`. **100
iterations ⇒ ~2⁻¹⁰⁰ ≈ 10⁻³⁰ precision** — far beyond any required tolerance, and
guaranteed to terminate.

```kotlin
// Square root as a real number, via binary search on the answer.
fun sqrt(x: Double): Double {
    var lo = 0.0; var hi = maxOf(x, 1.0)          // for x<1, root is in [x, 1]
    repeat(100) {                                  // fixed iterations: no stall, ~1e-30 precision
        val mid = (lo + hi) / 2
        if (mid * mid < x) lo = mid else hi = mid  // feasible predicate: mid² ≥ x
    }
    return lo
}

// Integer Sqrt(x) (LC 69): floor of the real square root, overflow-safe.
fun mySqrt(x: Int): Int {
    if (x < 2) return x
    var lo = 1; var hi = x / 2
    while (lo <= hi) {
        val mid = lo + (hi - lo) / 2
        val sq = mid.toLong() * mid                // widen BEFORE multiply (overflow!)
        when {
            sq == x.toLong() -> return mid
            sq < x           -> lo = mid + 1
            else             -> hi = mid - 1
        }
    }
    return hi                                       // hi is the floor when not exact
}
```

**⏱️ Complexity.** `O(iterations)` = O(1) for a fixed count, or `O(log((hi−lo)/ε))`
for the epsilon form. Space O(1).

**🎯 How to recognise it.** "sqrt / nth-root", "answer is a real number", "within
`10⁻⁶`", "minimise the maximum **distance**" (LC 774 — floating BS-on-answer).

**🐛 Bugs & edge cases.** For `x < 1`, the root is **larger** than `x` (set `hi =
max(x, 1)`). Integer sqrt: `mid * mid` overflows `Int` → use `Long`. Epsilon too
small for `double` precision → prefer fixed iterations. Return `lo`, `hi`, or their
average depending on the required side.

**🎤 How interviewers probe it.** *"Why not loop until `hi−lo < 1e-9`?"* → FP can
stall; fixed iterations is robust. *"How many iterations for 1e-6?"* → ~`log2(range /
1e-6)`, ~50 is plenty.

---

## 🐛 The classic bugs

The five ways binary search goes wrong. Memorise the symptom → cause map; it's worth
more than any single template.

| 🐛 Symptom | Cause | Fix |
|-----------|-------|-----|
| **Infinite loop** | `lo = mid` with a **floor** midpoint (no progress when `hi = lo+1`) | use **ceiling** `lo + (hi-lo+1)/2` whenever a branch does `lo = mid` |
| **Infinite loop** | `while (lo < hi)` but updating `hi = mid - 1` *and* `lo = mid` inconsistently | pick one shape; keep its update rule pure |
| **Off-by-one in the answer** | mixing closed `[lo,hi]` rules with half-open `[lo,hi)` | commit to one convention; know what the loop returns |
| **Wrong half discarded** | `<` vs `<=` in the bound test, or updating `lo`/`hi` to the wrong side | re-derive from "which half provably lacks the answer" |
| **`mid` overflow** | `(lo + hi) / 2` with large bounds | `lo + (hi - lo) / 2` or `(lo + hi) ushr 1` |
| **Just… wrong** | searching a **non-monotone / unsorted** space | binary search needs monotonicity — verify it exists first |

**⚠️ The deepest one: non-monotone space.** Binary search is *only* valid when
`a[mid]` lets you discard a half. If the data isn't sorted, or your feasibility
predicate isn't actually monotone, the algorithm returns confident garbage. **Before
writing binary search, state the monotone property you're exploiting.** If you can't,
you're using the wrong tool.

```mermaid
flowchart TD
    A["about to write binary search"] --> B{"can I name the<br/>monotone property?"}
    B -->|yes| C["proceed — pick a loop shape,<br/>overflow-safe mid"]
    B -->|no| D["STOP — not a binary-search problem"]
```

**🎤 How interviewers probe it.** *"Your code hangs — walk me through `lo`, `hi`,
`mid` on two elements."* → exposes the `lo = mid` floor bug. *"Is this space
monotone?"* → the sanity check they want you to perform unprompted.

---

## 📋 Problem set — Binary Search

Ordered easy → hard. ⭐ = must-do. Six worked; the rest are triggers.

### 🧩 Worked: 1. Find First and Last Position of Element in Sorted Array ⭐

🔗 **[LeetCode 34 · Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/)** — *Medium*

**Medium** — the definitive lowerBound/upperBound exercise.

**Restate.** In a sorted array with duplicates, return the first and last indices of
`target`, or `[-1, -1]`.

**The trigger.** "Sorted", "first and last occurrence", "duplicates" → two boundary
searches.

**Brute force.** Linear scan for both ends → **O(n)** (defeats the sorted structure).

**Key insight.** `first = lowerBound(target)` (first index `≥ target`); `last =
upperBound(target) − 1` (one before the first index `> target`). Both are `firstTrue`
with a different predicate.

```kotlin
fun searchRange(nums: IntArray, target: Int): IntArray {
    val lo = firstTrue(0, nums.size) { nums[it] >= target }   // lowerBound
    if (lo == nums.size || nums[lo] != target) return intArrayOf(-1, -1)
    val hi = firstTrue(0, nums.size) { nums[it] > target } - 1 // upperBound − 1
    return intArrayOf(lo, hi)
}
private inline fun firstTrue(loIncl: Int, hiExcl: Int, pred: (Int) -> Boolean): Int {
    var lo = loIncl; var hi = hiExcl
    while (lo < hi) { val mid = lo + (hi - lo) / 2; if (pred(mid)) hi = mid else lo = mid + 1 }
    return lo
}
```

**Dry run** on `[5,7,7,8,8,10]`, `target = 8`:

| search | predicate | converges to |
|--------|-----------|--------------|
| lowerBound(8) | `nums[i] ≥ 8` | index 3 (first 8) |
| upperBound(8) | `nums[i] > 8` | index 5 (the 10) |
| result | | `[3, 5−1] = [3, 4]` ✓ |

**Complexity.** O(log n) time, O(1) space. **Why:** each boundary is a monotone
predicate; `firstTrue` finds its flip point.

**Variants.** Count occurrences = `upperBound − lowerBound`. Search Insert Position
(LC 35) = `lowerBound`. Ceiling/floor of a missing value.

---

### 🧩 Worked: 2. Koko Eating Bananas ⭐

🔗 **[LeetCode 875 · Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/)** — *Medium*

**Medium** — the gateway "binary search on the answer" problem.

**Restate.** Given banana piles and `H` hours, find the **minimum** integer eating
speed `k` (bananas/hour, one pile at a time) to finish within `H` hours.

**The trigger.** "Minimum speed/rate such that a time budget is met" → BS on the
answer; feasibility monotone in speed.

**Brute force.** Try `k = 1, 2, 3, …` until feasible → **O(maxPile · n)**.

**Key insight.** `feasible(k) = hoursNeeded(k) ≤ H` is **monotone**: faster eating
⇒ never more hours. Binary-search `k ∈ [1, max(piles)]` for the first feasible.

```kotlin
fun minEatingSpeed(piles: IntArray, h: Int): Int {
    var lo = 1; var hi = piles.maxOrNull()!!
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (hoursNeeded(piles, mid) <= h) hi = mid else lo = mid + 1
    }
    return lo
}
private fun hoursNeeded(piles: IntArray, k: Int): Long {
    var hours = 0L; for (p in piles) hours += (p + k - 1L) / k; return hours   // ceil
}
```

**Dry run** on `piles = [3,6,7,11]`, `h = 8`, range `[1, 11]`:

| k (mid) | hoursNeeded | ≤ 8? | move |
|---------|-------------|------|------|
| 6 | 1+1+2+2 = 6 | yes | hi = 6 |
| 3 | 1+2+3+4 = 10 | no | lo = 4 |
| 5 | 1+2+2+3 = 8 | yes | hi = 5 |
| 4 | 1+2+2+3 = 8 | yes | hi = 4 |

Converges to **4**. ✓

**Complexity.** O(n log(maxPile)) time, O(1) space. **Why:** monotone feasibility
lets binary search find the threshold; each check is O(n).

**Variants.** Minimum days to make m bouquets (LC 1482). Smallest divisor given a
threshold (LC 1283). Any "min rate to hit a deadline".

---

### 🧩 Worked: 3. Split Array Largest Sum ⭐

🔗 **[LeetCode 410 · Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/)** — *Hard*

**Hard** — "minimise the maximum", the canonical BS-on-answer shape (identical to
Capacity to Ship Packages, LC 1011).

**Restate.** Split `nums` into `m` contiguous subarrays to **minimise the largest
subarray sum**.

**The trigger.** "**Minimise the maximum**" + "contiguous partition into m groups" →
BS on the answer (the candidate maximum).

**Brute force.** DP over splits → O(n²·m); or try every possible max sum linearly.

**Key insight.** `feasible(cap) = (groups needed with each ≤ cap) ≤ m` is monotone:
a larger cap needs fewer groups. Search `cap ∈ [max(nums), sum(nums)]` for the first
feasible.

```kotlin
fun splitArray(nums: IntArray, m: Int): Int {
    var lo = nums.maxOrNull()!!; var hi = nums.sum()
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (groupsNeeded(nums, mid) <= m) hi = mid else lo = mid + 1
    }
    return lo
}
private fun groupsNeeded(nums: IntArray, cap: Int): Int {
    var groups = 1; var cur = 0
    for (x in nums) if (cur + x > cap) { groups++; cur = x } else cur += x
    return groups
}
```

**Dry run** on `nums = [7,2,5,10,8]`, `m = 2`, range `[10, 32]`:

| cap (mid) | groups needed | ≤ 2? | move |
|-----------|---------------|------|------|
| 21 | [7,2,5],[10,8] = 2 | yes | hi = 21 |
| 15 | [7,2,5],[10],[8] = 3 | no | lo = 16 |
| 18 | [7,2,5],[10,8]=2 | yes | hi = 18 |
| … | … | … | converges 18 |

Answer **18** (`[7,2,5]=14`, `[10,8]=18`). ✓

**Complexity.** O(n log(sum)) time, O(1) space. **Why:** monotone feasibility;
`groupsNeeded` is a greedy O(n) check. ⚠️ Use `Long` for `hi`/sums if constraints are
large.

**Variants.** Capacity To Ship Packages in D Days (LC 1011) — *same code*. Maximise
the minimum (e.g. Aggressive Cows / Magnetic Force Between Balls, LC 1552) → flip to
`lastTrue`.

---

### 🧩 Worked: 4. Find Minimum in Rotated Sorted Array ⭐

🔗 **[LeetCode 153 · Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/)** — *Medium*

**Medium** — rotated-array reasoning distilled to its cleanest form.

**Restate.** A sorted array was rotated at an unknown pivot; find its minimum
(distinct values).

**The trigger.** "Rotated sorted array", "find minimum / pivot".

**Brute force.** Linear scan → **O(n)**.

**Key insight.** Compare `a[mid]` to `a[hi]`: if `a[mid] > a[hi]`, the array
"wraps" between `mid` and `hi`, so the minimum is **right** of `mid`; otherwise it's
`mid` or **left**. Converge with `firstTrue`-style updates.

```kotlin
fun findMin(a: IntArray): Int {
    var lo = 0; var hi = a.size - 1
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (a[mid] > a[hi]) lo = mid + 1 else hi = mid
    }
    return a[lo]
}
```

**Dry run** on `[4,5,6,7,0,1,2]`:

| lo | hi | mid | a[mid] vs a[hi] | move |
|----|----|-----|-----------------|------|
| 0 | 6 | 3 | 7 > 2 | lo = 4 |
| 4 | 6 | 5 | 1 < 2 | hi = 5 |
| 4 | 5 | 4 | 0 < 1 | hi = 4 |

lo == hi == 4 → `a[4] = 0`. ✓

**Complexity.** O(log n) / O(1). **Why:** each comparison with `a[hi]` provably
locates the wrap side.

**Variants.** With duplicates (LC 154) → `hi--` on ties, O(n) worst. Search a value
in a rotated array (LC 33). Rotation count = index of min.

---

### 🧩 Worked: 5. Search a 2D Matrix II ⭐

🔗 **[LeetCode 240 · Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/)** — *Medium*

**Medium** — the staircase; a different search-space shape.

**Restate.** In a matrix where every row and every column is sorted ascending,
determine whether `target` exists.

**The trigger.** "Rows sorted **and** columns sorted" (but not globally) → staircase
from a corner.

**Brute force.** Scan all cells → **O(m·n)**. Binary-search each row → O(m log n).

**Key insight.** From the **top-right** corner, each cell is the max of its row and
min of its column, so one comparison eliminates a whole row or column → **O(m + n)**.

```kotlin
fun searchMatrix(m: Array<IntArray>, target: Int): Boolean {
    if (m.isEmpty() || m[0].isEmpty()) return false
    var r = 0; var c = m[0].size - 1
    while (r < m.size && c >= 0) {
        when {
            m[r][c] == target -> return true
            m[r][c] > target  -> c--
            else              -> r++
        }
    }
    return false
}
```

**Dry run** on target `5` in `[[1,4,7,11],[2,5,8,12],[3,6,9,16]]`, start `(0,3)=11`:

| (r,c) | value | vs 5 | move |
|-------|-------|------|------|
| (0,3) | 11 | > | c-- |
| (0,2) | 7 | > | c-- |
| (0,1) | 4 | < | r++ |
| (1,1) | 5 | == | found ✓ |

**Complexity.** O(m + n) time, O(1) space. **Why:** each step deletes a full row or
column; ≤ m + n deletions possible.

**Variants.** Fully sorted matrix (LC 74) → flatten + O(log mn) binary search. K-th
smallest in a sorted matrix (LC 378) → binary search on value + staircase count.
Count elements < x → staircase.

---

### 🧩 Worked: 6. Median of Two Sorted Arrays ⭐

🔗 **[LeetCode 4 · Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/)** — *Hard*

**Hard** — the partition-binary-search capstone. See the
[full derivation](#median-of-two-sorted-arrays); condensed here.

**Restate.** Median of two sorted arrays in **O(log(min(m, n)))**.

**Brute force.** Merge and index the middle → **O(m + n)** time/space; the log
requirement rules it out.

**Key insight.** Binary-search a cut `i` in the **smaller** array; `j = half − i` is
forced. The cut is correct when `A[i-1] ≤ B[j]` **and** `B[j-1] ≤ A[i]` (left ≤
right); read the median off the four boundary values.

```kotlin
fun findMedianSortedArrays(nums1: IntArray, nums2: IntArray): Double {
    if (nums1.size > nums2.size) return findMedianSortedArrays(nums2, nums1)
    val m = nums1.size; val n = nums2.size; val half = (m + n + 1) / 2
    var lo = 0; var hi = m
    while (lo <= hi) {
        val i = lo + (hi - lo) / 2; val j = half - i
        val aL = if (i == 0) Int.MIN_VALUE else nums1[i - 1]
        val aR = if (i == m) Int.MAX_VALUE else nums1[i]
        val bL = if (j == 0) Int.MIN_VALUE else nums2[j - 1]
        val bR = if (j == n) Int.MAX_VALUE else nums2[j]
        if (aL <= bR && bL <= aR)
            return if ((m + n) % 2 == 1) maxOf(aL, bL).toDouble()
                   else (maxOf(aL, bL) + minOf(aR, bR)) / 2.0
        else if (aL > bR) hi = i - 1 else lo = i + 1
    }
    return 0.0
}
```

**Complexity.** O(log(min(m, n))) time, O(1) space. **Why:** the partition invariant
"left half ≤ right half with the correct size" pins down the median; binary search on
the smaller array converges in log steps. Dry run is in the
[section above](#median-of-two-sorted-arrays).

**Variants.** K-th smallest across two sorted arrays (same partition idea). K-th
smallest across *many* sorted lists → heap (see
[heaps](12-heaps-and-priority-queues.md)).

---

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| ⭐ | [Binary Search](https://leetcode.com/problems/binary-search/) (704) | Easy | "sorted, find target" | closed-range template | O(log n)/O(1) |
| ⭐ | [Search Insert Position](https://leetcode.com/problems/search-insert-position/) (35) | Easy | "index to insert to keep sorted" | lowerBound | O(log n)/O(1) |
| ⭐ | [First Bad Version](https://leetcode.com/problems/first-bad-version/) (278) | Easy | "first true in F…FT…T" | `firstTrue` on the API | O(log n)/O(1) |
| ⭐ | Find First and Last Position (34) | Medium | "range of a value, duplicates" | lower & upper bound | O(log n)/O(1) |
| ⭐ | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) (153) | Medium | "rotated, find min" | compare `a[mid]` vs `a[hi]` | O(log n)/O(1) |
| ⭐ | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) (33) | Medium | "rotated, find target" | one half is sorted → decide | O(log n)/O(1) |
| | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) (162) | Medium | "any element > both neighbours" | climb toward the higher side | O(log n)/O(1) |
| ⭐ | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) (74) | Medium | "fully sorted matrix" | flatten → binary search | O(log mn)/O(1) |
| ⭐ | [Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/) (240) | Medium | "rows & cols sorted" | staircase from top-right | O(m+n)/O(1) |
| ⭐ | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) (875) | Medium | "min rate to meet deadline" | BS on answer, monotone hours | O(n log max)/O(1) |
| ⭐ | Capacity To Ship Packages in D Days (1011) | Medium | "min capacity to finish in D days" | BS on answer (== Split Array) | O(n log sum)/O(1) |
| ⭐ | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) (410) | Hard | "minimise the maximum group sum" | BS on answer + greedy feasibility | O(n log sum)/O(1) |
| | Find Min in Rotated Sorted Array II (154) | Hard | "rotated **with duplicates**" | `hi--` on ties → O(n) worst | O(n) worst/O(1) |
| ⭐ | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) (4) | Hard | "median, two sorted, O(log)" | partition binary search | O(log min(m,n))/O(1) |

> 💡 **Pattern radar.** "**Sorted** + find/insert/count" → plain binary search
> (`firstTrue`). "First/last occurrence" → lower/upper bound. "**Minimise the
> maximum / maximise the minimum / least X such that**" → **binary search on the
> answer** (define a monotone `feasible`). "**Rotated**" → find the sorted half.
> "Row+col sorted matrix" → staircase. And always, *before you write it*: **name the
> monotone property** — no monotonicity, no binary search.

---

## 📚 References & further reading

**Deep dives**
- [Binary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) — binary-search-on-the-answer and the predicate formulation.
- [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) — loop invariants, off-by-one pitfalls, and `lowerBound` vs `upperBound`.
- [Ternary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/ternary_search.html) — the unimodal-function analogue for optimisation.
- [Binary search (USACO Guide)](https://usaco.guide/silver/binary-search) — search-on-answer patterns with graded problems.

**Visualise it**
- [Khan Academy · Binary search](https://www.khanacademy.org/computing/computer-science/algorithms/binary-search/a/binary-search) — the halving intuition built from scratch.

**Practice**
- [NeetCode · Binary Search](https://neetcode.io/practice) — the pattern set, including rotated arrays and 2-D matrices.
- [CSES · Sorting and Searching](https://cses.fi/problemset/) — several binary-search-on-answer tasks.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) | [README](README.md) | [08 · Sorting & Intervals](08-sorting-and-intervals.md) |
