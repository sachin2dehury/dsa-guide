# 07 · Binary Search

> **How to throw away half of what is left, every time.** Binary search finds a word in a dictionary of a million entries in about
> twenty looks. The same idea also answers questions with no array in them, such as "what is the smallest ship that delivers on time?".
> The loop is five lines long and famous for being written wrongly, so this chapter builds it from one rule that you can check.

You need two things from earlier chapters: what a [logarithm](03-complexity-analysis.md#logarithms-how-many-times-can-you-halve-it) counts,
and the idea of an *invariant*, a statement that stays true after every step.

**First reading:** from here to the end of "Binary search on the answer", then "The classic bugs" and worked problems 1–3.
**Second reading:** rotated arrays, matrices, the median of two arrays, real-valued answers, and searching without a known end.

**In this chapter:**
[A first search](#a-first-search) ·
[The invariant](#the-invariant-first-framing) ·
[Three loop shapes](#the-three-loop-shapes) ·
[Overflow-safe midpoint](#overflow-safe-midpoint) ·
[lowerBound / upperBound](#lowerbound--upperbound) ·
[Binary search on the answer](#binary-search-on-the-answer) ·
[Choosing the search shape](#exact-search-vs-boundary-search-vs-binary-search-on-answer) ·
[Bugs](#-the-classic-bugs) ·
[Rotated arrays](#rotated-sorted-arrays) ·
[2D matrices](#search-in-a-2d-matrix) ·
[Median of two sorted arrays](#median-of-two-sorted-arrays) ·
[Floating point](#binary-search-on-floating-point) ·
[Unknown length](#when-you-do-not-know-where-the-end-is) ·
[Question decoding](#question-decoding) ·
[Problem set](#-problem-set--binary-search) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## A first search

A sorted list of 15 order numbers, and you want to know where order 52 is:

```text
position:   0   1   2   3   4   5   6   7   8   9  10  11  12  13  14
order:      3   8  12  17  21  25  30  34  41  46  52  58  63  70  77
```

**The slow way** is to read from the left until you find it: 11 looks here, and up to `n` in general. After reading 3, we know only that
3 is not 52. One look removes one candidate.

**What is wasted?** The list is sorted, and we are not using it. Read position 7 instead: 34. That is less than 52, so 52 is not at
position 7, and *it is not at any of positions 0–6 either*, because those are smaller still. One look removed eight candidates. Repeat on
what remains:

| Still possible | Middle | Value there | What it proves |
|---|---:|---:|---|
| 0–14 | 7 | 34 | too small: 0–7 are out |
| 8–14 | 11 | 58 | too large: 11–14 are out |
| 8–10 | 9 | 46 | too small: 8–9 are out |
| 10–10 | 10 | 52 | found |

Four looks instead of eleven. Each one halves what is left, so 15 candidates need at most 4 looks, a million need about 20, and a billion
about 30. That is **O(log n)**.

Why the *middle*? You could look a quarter of the way in, and sometimes discard three quarters. But when unlucky you would discard only
one quarter. The middle gives the best guarantee.

In code, `low` and `high` are the first and last positions still possible:

```kotlin
// Binary Search (LC 704; "LC" means LeetCode throughout this chapter).
fun search(numbers: IntArray, target: Int): Int {
    var low = 0; var high = numbers.size - 1
    while (low <= high) {                            // while something is still possible
        val middle = low + (high - low) / 2          // the middle position; see "Overflow-safe midpoint"
        when {
            numbers[middle] == target -> return middle
            numbers[middle] < target  -> low = middle + 1        // middle and everything before it are out
            else                      -> high = middle - 1       // middle and everything after it are out
        }
    }
    return -1                                        // nothing left: the target is not there
}
```

Check the end of the search by looking for 50 in the same list. The first three rows are identical; then position 10 holds 52, which is too
large, so `high` becomes 9 while `low` is 10. Nothing is possible any more, and the function returns −1.

**When does this fail?** Shuffle the list, and reading 34 at position 7 says nothing about positions 0–6. The code still runs and still
returns something. Binary search never checks that the data is sorted; you must know it.

---

## The invariant-first framing

### One idea: keep the answer inside `[low, high]`

Finding an exact value is the simplest use. More often the question is "where do things *change*?": the first order after a date, the first
broken build, the smallest size that is big enough. To cover them all with one loop, look at a case first.

**A concrete case.** Builds 0–5 were made in order and at some point one broke. Every build after it is broken too. Testing each one in turn
would give `ok ok ok BROKEN BROKEN BROKEN`, and we want the first `BROKEN`, position 3. Test build 3: broken. It may be the first, so *keep
it*, but nothing after it can be the first. Test build 1: ok. It is not the answer and neither is anything before it.

Notice the difference from the first search. We do not stop when we see a broken build, because an earlier one may exist. We keep narrowing
until one position is left.

Now state the rule we were following.

**In one line.** Maintain a range `[low, high]` with the invariant **"if the answer
exists, it is inside `[low, high]`"**, and each step throw away a half that provably
*cannot* contain it — until the range is one element.

**🧠 Why it works — the main invariant.** Binary search works only when testing
`middle` proves that one whole half cannot contain the answer. Sorted values have this
property. So does a yes/no predicate shaped like
`F, F, …, F, T, T, …, T`. After each test, discard only the impossible half. The
answer stays inside the remaining range, and that range is about half as large.
This gives O(log n) steps. A yes/no test (a **predicate**) that changes at most once along the range is called
**monotone**, meaning "it only goes one way". Without a reason to discard one half, a look at the middle proves nothing. (A few
problems have a different reason, such as finding a peak in the problem set, but you must always be able to state it.)

```mermaid
flowchart LR
    answerRange["low ......... high<br/>answer ∈ here"] --> decision{"decide from predicate(middle)"}
    decision -->|"answer not in right half"| keepLeftRange["high = middle or middle-1"]
    decision -->|"answer not in left half"| keepRightRange["low = middle or middle+1"]
    keepLeftRange --> preservedRange["range halved,<br/>invariant preserved"]
    keepRightRange --> preservedRange
```

**🤔 In plain English.**

| Piece | Role |
|-------|------|
| `[low, high]` | the range still possibly containing the answer |
| invariant | "answer, if any, is in `[low, high]`" — true at every step |
| `middle` decision | proves one half is answer-free → discard it |
| termination | range shrinks each step → O(log n) |

**⭐ The one template to remember** — "find the first index where a monotone
predicate is true":

```kotlin
// predicate is monotone: false...false, true...true. Returns the FIRST index where
// predicate is true, or `highExclusive` (the end sentinel) if it's never true.
fun firstTrue(lowInclusive: Int, highExclusive: Int, predicate: (Int) -> Boolean): Int {
    require(lowInclusive <= highExclusive) { "invalid half-open range" }
    var low = lowInclusive; var high = highExclusive        // search space [low, high)
    while (low < high) {
        val middle = (low.toLong() + (high.toLong() - low.toLong()) / 2L).toInt()
        if (predicate(middle)) high = middle             // middle MIGHT be the answer → keep it
        else                    low = middle + 1         // middle is false → discard it
    }
    return low                               // low == high: the boundary
}
```

The range here is **half-open**, written `[low, high)`: `low` is still to be tested, `high` is not. So `[2, 5)` means positions 2, 3 and 4.
`high` starts one past the last position, and if no position passes the test, that is what comes back, meaning "none". So the *answer* can
be anywhere from `low` to `high` inclusive, while only `low` to `high − 1` still need testing. A special value used
like that is called a **sentinel**.

**Numbered procedure.**

1. Start with every possible answer in `[low, high)`. `high` may be the end sentinel.
2. Test the middle position.
3. If it is true, keep `middle` because it may be the first true position.
4. If it is false, remove `middle` and everything left of it.
5. Stop when `low == high`; that position is the boundary.

**State trace** for the builds, where the predicate "is broken" is `index >= 3`, over indices `[0,6)`. Note the distinction between the half-open **untested search interval** `[low, high)` and the closed **candidate boundary range** `[low, high]` (since `high` itself could be the first true index or the end sentinel):

| untested `[low, high)` | `middle` | `predicate(middle)` | update | candidate boundary range `[low, high]` |
|-----------|-------|-------------|--------|----------------------------|
| `[0,6)` | 3 | true | `high=3` | first true ∈ `[0,3]` — 3 is kept as `high`, it may be the flip |
| `[0,3)` | 1 | false | `low=2` | first true ∈ `[2,3]` — 0 and 1 are proven false |
| `[2,3)` | 2 | false | `low=3` | first true ∈ `[3,3]` — converged to a single boundary |

Expected output: `3`, the first true index. ✓

Many binary-search problems are this template with a different `predicate`: exact-search
boundaries, lower/upper bound, and "binary search on the answer." Peak finding also
halves a range, but its local slope rule does **not** require one globally monotone
false→true predicate; it is a related half-elimination proof, not a direct
`firstTrue` instance.

- **⏱️ Complexity:** **O(log n)** comparisons; each `predicate` call is O(1) for value search, or O(n) for feasibility checks (so binary search on the answer, abbreviated **BS on the answer** below, is O(n log range)). Space **O(1)** iterative (O(log n) if you write it recursively).
- **🎯 How to recognise it:** "**Sorted**" + "find / count / insert position". "Find the **minimum/maximum X such that** …" (BS on answer). "Monotone predicate". Target constraints like `n ≤ 10⁹` with an O(log n) expectation.
- **🐛 Bugs & edge cases:** The whole ["classic bugs"](#-the-classic-bugs) section — infinite loops, wrong bound updates, off-by-one, non-monotone space. Read it.

**🎤 How interviewers probe it.**
- *"Why must the space be monotone / sorted?"* → otherwise `numbers[middle]` can't rule out a
  half; the invariant breaks.
- *"Derive lower/upper bound from your template."* → keep the loop and change only `predicate`: `>= target` for lower, `> target` for upper.
- *"What's the search space here?"* (for a BS-on-answer problem) → the *answer's*
  range, not the array's indices.

> 🏭 **Where this is actually used.** Ordered indexes search this way: a B-tree node keeps
its keys sorted, so the engine bisects within the node before descending — though many
engines instead use hash, bitmap or LSM-tree indexes, for which this loop does not apply.
`git bisect` applies the same *idea* — halve a monotone search space — to a commit DAG
rather than a sorted array, finding the first bad commit in roughly `log₂(commits)`
builds.

> 📖 **Go deeper:** [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [Binary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Khan Academy · Binary search](https://www.khanacademy.org/computing/computer-science/algorithms/binary-search/a/binary-search)

---

## The three loop shapes

You have now seen two versions of the loop: one with `low <= high`, one with `low < high`. There is a third in common use. They can all solve
the same problems; pick one and know
*why it terminates*. The confusion (and most bugs) come from mixing their rules.

| Shape | Range meaning | Loop | Update on "go right" / "go left" | Returns |
|-------|---------------|------|----------------------------------|---------|
| **Closed** | `[low, high]` inclusive both ends | `while (low <= high)` | `low = middle+1` / `high = middle-1` | `-1` or `middle` on match |
| **Half-open converge** | `[low, high)` — `high` exclusive | `while (low < high)` | `low = middle+1` / `high = middle` | `low` (the boundary) |
| **Exclusive bounds** | `(low, high)` both exclusive | `while (low + 1 < high)` | `low = middle` / `high = middle` | `low` or `high` as boundary |

### Closed range `while (low <= high)` — exact match

**🧠 Why it can't infinite-loop.** Both branches move a pointer **strictly past**
`middle` (`low = middle+1` or `high = middle-1`), so the interval `[low, high]` strictly shrinks
every iteration. When `target` is absent, `low` eventually exceeds `high` and the loop
exits. The key: **never** write `low = middle` or `high = middle` in this shape — that can
leave the interval unchanged and hang.

The first search in this chapter used this shape, and its table is a trace of it.

This differs from boundary search: exact search can return immediately on a match.

### Half-open `while (low < high)` — find a boundary

**🧠 Why it can't infinite-loop.** This is the `firstTrue` template. `middle = low +
(high−low)/2` is `< high` whenever `low < high` (floor division). So `high = middle` strictly
decreases `high`, and `low = middle+1` strictly increases `low` — the gap always shrinks,
converging to `low == high`. Because `high = middle` **keeps** `middle`, this shape naturally
finds the *first* true — ideal for lower/upper bound and "leftmost" answers.

### Exclusive bounds `while (low + 1 < high)`

**🧠 Why it can't infinite-loop.** The loop stops when `low` and `high` are *adjacent*
(`low + 1 == high`), so there's always at least one index strictly between them for
`middle`; both `low = middle` and `high = middle` make real progress. You then check `low`/`high`
explicitly at the end. It's popular for peak/boundary problems because it never
reads out of bounds, at the cost of a post-loop check.

**Procedure and example.** Start with a known-false `low` and known-true `high`.
For `predicate(index) = (index >= 3)`, use `low=-1`, `high=5`:

| `low, high` | `middle` | predicate | update | invariant after the update |
|---------|-------|-----------|--------|----------------------------|
| `-1,5` | 2 | false | `low=2` | `predicate(low)` false, `predicate(high)` true; untested interior `(2,5)`, first true ∈ `(2,5]` |
| `2,5` | 3 | true | `high=3` | `predicate(low)` false, `predicate(high)` true; untested interior `(2,3)` is empty, so `high=3` is the flip |

Now the bounds are adjacent, so `high=3` is the first true position. The extra
sentinels make the loop safe, but the caller must choose valid known-false and
known-true bounds.

### The ceiling-midpoint gotcha (finding the *last* true)

So far the test was no-then-yes and we wanted the first yes. Some questions are yes-then-no: "what is the *largest* discount that still makes a
profit?" You can always turn one into the other, since the last yes is just before the first no, or you can write the mirror image of the loop.
The mirror image has a trap.

To find the **last** index where `predicate` is true (`low = middle` keeps `middle`, `high = middle −
1` discards), you **must** bias `middle` **upward** or you loop forever:

```kotlin
// LAST index where predicate is true (mirror of firstTrue).
// Preconditions: lowInclusive <= highInclusive, predicate(lowInclusive) is true, and predicate is true-then-false.
fun lastTrue(lowInclusive: Int, highInclusive: Int, predicate: (Int) -> Boolean): Int {
    require(lowInclusive <= highInclusive) { "empty search range" }
    require(predicate(lowInclusive)) { "the range contains no known true position" }
    var low = lowInclusive; var high = highInclusive
    while (low < high) {
        // Widen before subtracting: Int.MIN_VALUE..Int.MAX_VALUE must stay safe.
        val middle = (low.toLong() + (high.toLong() - low.toLong() + 1L) / 2L).toInt()
        if (predicate(middle)) low = middle             // keep middle
        else                    high = middle - 1       // discard middle
    }
    return low
}
```

Why the ceiling? With `low = middle` and a *floor* midpoint, when `high = low + 1` you get
`middle = low`, then `low = middle = low` — **no progress, infinite loop**. The `+1` makes
`middle = high` in that case, so `low` advances. **Rule of thumb: in a `while (low < high)` loop, whenever a branch does
`low = middle` (not `middle+1`), use the ceiling midpoint.** (The exclusive-bounds loop stops earlier, so it does not need it.)

This helper deliberately requires `predicate(lowInclusive) == true`. Without a known true
position, an `Int` return value cannot distinguish "the last true index is
`lowInclusive`" from "no true index exists." If absence is legal in your problem,
check it before calling or return a nullable/sentinel result from a wrapper.

**Two-position check.** Let `low=0`, `high=1`, and both positions be true. The ceiling
midpoint is `1`, so `low` becomes `1` and the loop ends with output `1`. A floor
midpoint would be `0`; assigning `low=middle` would change nothing and loop forever.

```mermaid
flowchart TD
    branchCheck["branch sets low = middle?"] -->|yes| ceilingRule["use CEILING midpoint<br/>with widened Long arithmetic"]
    branchCheck -->|no, uses low = middle+1| floorRule["use FLOOR middle = low + (high-low)/2"]
    ceilingRule --> progress["progress guaranteed"]
    floorRule --> progress
```

**🎤 How interviewers probe it.** *"Your loop hangs on two elements — why?"* → `low =
middle` with a floor midpoint; fix with the ceiling. *"`<=` vs `<` — which and why?"* →
closed range needs `<=` and `middle±1`; converging needs `<` and `high = middle`.

---

## Overflow-safe midpoint

**⚠️ `(low + high) / 2` can overflow.** **Overflow** is what happens when a result needs
more bits than its type has: the extra bits are simply discarded, so the value silently
wraps around instead of raising an error.

If `low` and `high` are large `Int`s, `low + high` exceeds `Int.MAX_VALUE` (~2.1×10⁹) and
**wraps negative**, making `middle` negative → out-of-bounds or wrong half. This is a real,
famous bug: it lived in the Java Development Kit's own `Arrays.binarySearch` for nine
years. Two safe forms:

```kotlin
// Both return the FLOOR midpoint of the closed range [low, high], for 0 <= low <= high.

// Subtract first: (high - low) always fits, then add the gap's half back onto low.
fun middleFloor(low: Int, high: Int): Int = low + (high - low) / 2

// `ushr` is Kotlin's UNSIGNED RIGHT SHIFT (Java's >>>). An ordinary `shr` copies the
// sign bit down; `ushr` shifts a 0 into the top instead. So even when low + high has
// already wrapped negative, its 32 bits still hold the true sum read as unsigned, and
// shifting right by one halves that unsigned value — recovering the correct midpoint.
fun middleFloorShift(low: Int, high: Int): Int = (low + high) ushr 1
```

**Overflow example.** With `low = 2_000_000_000` and `high = 2_100_000_000`,
`low + high` is larger than `Int.MAX_VALUE` and wraps. The safe formula computes
`2_000_000_000 + 100_000_000 / 2 = 2_050_000_000`.

**🧠 Why they're safe.** For normal non-negative array indices, `middleFloor` avoids the
dangerous `low + high` sum entirely. `middleFloorShift` lets the sum wrap but then reads those
same bits as unsigned, which is only valid for non-negative bounds. Use `middleFloor` by
default because it is clearer. If the search can span almost the full signed `Int`
range, even `high - low` can overflow; widen to `Long` first:

```kotlin
// Safe even for low near Int.MIN_VALUE and high near Int.MAX_VALUE: the subtraction
// happens in 64-bit Long, where it cannot wrap, and only the result narrows back.
fun middleFloorWide(low: Int, high: Int): Int =
    (low.toLong() + (high.toLong() - low.toLong()) / 2L).toInt()
```

> Both compute the **floor**. For the ceiling (needed when a branch does `low =
> middle`), widen first:
> `(low.toLong() + (high.toLong() - low.toLong() + 1L) / 2L).toInt()`.
> The shorter `low + (high - low + 1) / 2` is safe only when that subtraction and
> addition are already guaranteed to fit in `Int`.

**🎤 How interviewers probe it.** *"Any bug in `middle = (low+high)/2`?"* → overflow for
large bounds; the fix and *why*. This is a favourite one-line "do you know the
footgun?" check (Microsoft/Google).

---

## lowerBound / upperBound

### First `≥ x`, first `> x`, and count-of-x — all from `firstTrue`

**In one line.** `lowerBound(target)` = first index with `numbers[index] ≥ target`; `upperBound(target)` =
first index with `numbers[index] > target`; and `count(target) = upperBound − lowerBound` falls out for
free.

> 🌍 **Real-world analogy.** A filing cabinet of dated invoices. "Where does January's
first invoice sit?" is a lower bound; "where does January end?" is the upper bound of
the same month. You never count the January invoices one by one — you find the two
dividers and subtract their positions.

**🧠 Why it works.** In a sorted array both predicates are monotone:
`numbers[index] ≥ target` is `F…FT…T` and `numbers[index] > target` is `F…FT…T`. Feed each to `firstTrue`. Every
occurrence of `target` sits in `[lowerBound, upperBound)`, so their difference counts
them. This is exactly C++'s `lower_bound`/`upper_bound` and it's the cleanest way to
handle duplicates.

```kotlin
// firstTrue is the template from "The invariant-first framing" above, repeated in
// compact form so this block stands on its own.
private inline fun firstTrue(lowInclusive: Int, highExclusive: Int, predicate: (Int) -> Boolean): Int {
    var low = lowInclusive; var high = highExclusive
    while (low < high) { val middle = low + (high - low) / 2; if (predicate(middle)) high = middle else low = middle + 1 }
    return low
}

fun lowerBound(numbers: IntArray, target: Int): Int =
    firstTrue(0, numbers.size) { index -> numbers[index] >= target }
fun upperBound(numbers: IntArray, target: Int): Int =
    firstTrue(0, numbers.size) { index -> numbers[index] > target }
fun countOf(numbers: IntArray, target: Int): Int =
    upperBound(numbers, target) - lowerBound(numbers, target)
```

**Numbered procedure.**

1. Use `numbers[index] >= target` to find where values first become large enough.
2. Use `numbers[index] > target` to find where values first become strictly larger.
3. If `lowerBound == numbers.size` or `numbers[lowerBound] != target`, the value is absent.
4. Otherwise, occurrences occupy `[lowerBound, upperBound)`, so their count is
   `upperBound - lowerBound`.

```mermaid
flowchart LR
    sortedValues["sorted: 1 2 2 2 3 5"] --> lowerBoundary["lowerBound(2) = 1 (first ≥ 2)"]
    sortedValues --> upperBoundary["upperBound(2) = 4 (first > 2)"]
    lowerBoundary --> countedOccurrences["count(2) = 4 − 1 = 3"]
    upperBoundary --> countedOccurrences
```

**🤔 In plain English.**

| Query | Predicate | Meaning |
|-------|-----------|---------|
| `lowerBound(target)` | `numbers[index] ≥ target` | insertion point keeping order; first `target` if present |
| `upperBound(target)` | `numbers[index] > target` | one past the last `target` |
| `count(target)` | — | `upperBound − lowerBound` |

### Kotlin's built-in `binarySearch` contract

Kotlin (via `java.util.Arrays` / `List.binarySearch`) returns:

- **≥ 0**: an index where the element was found (**not necessarily the first**, if
  duplicates exist).
- **< 0**: `-(insertionPoint) - 1`, where `insertionPoint` is where the key *would*
  be inserted to keep the array sorted.

So to recover the insertion point from a negative result:

```kotlin
// Turn the built-in's encoded result into a plain insertion point.
fun insertionPointOf(numbers: IntArray, target: Int): Int {
    val encodedIndex = java.util.Arrays.binarySearch(numbers, target)  // >= 0 found, < 0 absent
    return if (encodedIndex >= 0) encodedIndex else -encodedIndex - 1
}
```

**Small example.** In `[1,3,7,9]`, target `8` belongs at insertion point `3`.
Kotlin therefore returns `-(3)-1 = -4`. Decoding gives `-(-4)-1 = 3`.

> ⚠️ **Two gotchas.** (1) On duplicates, the built-in gives you *some* match, not the
> leftmost — if you need the first/last occurrence, **write your own** lowerBound.
> (2) The array **must** be sorted, or the result is meaningless (no error thrown).

**⏱️ Complexity.** O(log n) time, O(1) space, on an array or `ArrayList`, where reading any position takes one step. On a linked list,
reaching the middle is itself slow.

**🎯 How to recognise it.** "First/last occurrence", "how many equal to x", "insert
position", "smallest element ≥ x" (a floor/ceiling query — a `TreeMap` alternative,
see [hashing](05-hashing.md#hashmap-vs-linkedhashmap-vs-treemap-vs-hashset)).

**🐛 Bugs & edge cases.** Empty array (`lowerBound` returns `0`; the built-in returns `-1`, which decodes to insertion point 0). All elements
`< target` → `lowerBound == numbers.size` (a valid "not found" sentinel — don't index with it).
Relying on the built-in for the *first* duplicate.

**🎤 How interviewers probe it.**
- *"Find the first and last position of a target."* → lowerBound and upperBound − 1
  (LC 34, worked below).
- *"Kotlin's `binarySearch` returned −5 — what does that mean?"* → not found;
  insertion point is `4`.
- *"Ceiling of target in a sorted array?"* → `lowerBound(target)`; floor →
  `upperBound(target) − 1`. Avoid `lowerBound(target + 1)` because `target + 1` overflows at
  `Int.MAX_VALUE`.

> 🏭 **Where this is actually used.** Range queries in databases and time-series stores
are two bound lookups and a subtraction: "all rows between these timestamps" is
`upperBound(end) − lowerBound(start)` over a sorted index. Log search tools locate a
time window in a sorted file the same way.

> 📖 **Go deeper:** [Binary search algorithm · Duplicate elements (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [Binary search (USACO Guide)](https://usaco.guide/silver/binary-search) ·
> [TreeMap floor/ceiling alternatives](05-hashing.md#hashmap-vs-linkedhashmap-vs-treemap-vs-hashset)

---

## Binary search on the answer

### The highest-value idea: search the *answer space*, not the array

**The problem.** Find the smallest positive whole number `x` with `x × x ≥ 20`. There is no array anywhere in this question.

**The slow way** is to try 1, 2, 3, … and stop at the first that works:

```text
x:          1   2   3   4   5   6   7  …  20
x·x ≥ 20:   no  no  no  no  yes yes yes … yes
```

That row of answers has the same shape as the builds: no, no, no, then yes for ever, because a larger `x` always has a larger square. So we do
not need the whole row. Test the middle candidate, and one answer settles half of the remaining candidates.

The slow method spends most of its time testing candidates whose result it could have deduced. Whenever that is so, and the candidates are in an
order in which the result changes once, you can search *them*.

**In one line.** When you can't binary-search the *input* but you *can* ask "is a
candidate answer `X` feasible?" — and feasibility is **monotone** in `X` — binary
search over the **range of possible answers**.

> 🌍 **Real-world analogy.** Finding the lightest backpack that still holds all your
gear. You don't try every gram; you guess a capacity, check "does everything fit?",
and halve: too small → go bigger, fits → try smaller. The "does it fit?" test is a
yes/no with a single flip point, so binary search nails the threshold.

**🧠 Why it works — reframing as `[F, F, F, T, T, T]`.** Define a boolean predicate
`feasible(X)` = "can we achieve the goal with parameter `X`?" For the pattern to
work, `feasible` must be **monotone**: once true, it stays true as `X` relaxes (or
tightens). If larger values make it easier, the answers read `F, …, F, T, …, T` and the smallest value that works is the **first `T`**:
`firstTrue`. If larger values make it harder, they read `T, …, T, F, …, F` and the largest value that works is the **last `T`**:
`lastTrue`.

```mermaid
flowchart LR
    subgraph "answer space (X increasing)"
      falseBeforeBoundaryOne["F"] --> falseBeforeBoundaryTwo["F"] --> falseBeforeBoundaryThree["F"] --> firstFeasible["T ← first feasible = answer"] --> trueAfterBoundaryOne["T"] --> trueAfterBoundaryTwo["T"]
    end
```

**How to *prove* your predicate is monotone** (say this out loud in the interview):
argue that increasing `X` only *loosens* the constraint. E.g. for Koko: a **larger**
eating speed can only take **fewer or equal** hours — you never need *more* hours by
eating faster. So `hoursNeeded(speed)` is non-increasing in `speed`, hence `feasible(speed) =
hoursNeeded(speed) ≤ hourLimit` is `F…FT…T`. That monotonicity *is* the licence to binary
search.

**The template (find the minimum feasible answer):**

```kotlin
fun minFeasible(lowAnswer: Int, highAnswer: Int, feasible: (Int) -> Boolean): Int {
    require(lowAnswer <= highAnswer) { "empty answer range" }
    require(feasible(highAnswer)) { "no feasible answer in the supplied range" }
    var low = lowAnswer; var high = highAnswer          // range of POSSIBLE ANSWERS (values!)
    while (low < high) {
        val middle = (low.toLong() + (high.toLong() - low.toLong()) / 2L).toInt()
        if (feasible(middle)) high = middle          // middle works → maybe smaller works too
        else                  low = middle + 1       // middle too small/infeasible → go bigger
    }
    return low
}
```

**Numbered procedure.**

1. Choose the smallest and largest possible answer values.
2. Write a yes/no check for one value and prove that its answer changes only once.
3. Test `middle`. If it works, keep it and search smaller values; otherwise discard it
   and search larger values.
4. Return the one value left.

**Small state example.** Find the smallest positive integer `x` with `x² >= 20`:

| `[low, high]` | `middle` | does `middle² >= 20`? | update | invariant after the update |
|-----------|-------|---------------------|--------|----------------------------|
| `[1,20]` | 10 | yes | `high=10` | answer ∈ `[1,10]`, and `high` is still feasible |
| `[1,10]` | 5 | yes | `high=5` | answer ∈ `[1,5]`, `high` still feasible |
| `[1,5]` | 3 | no | `low=4` | answer ∈ `[4,5]`, 1–3 proven infeasible |
| `[4,5]` | 4 | no | `low=5` | answer ∈ `[5,5]` — one value left |

Expected output: `5`. ✓

### Worked shapes of the same idea

**Koko Eating Bananas (LC 875)** asks for the slowest eating speed that finishes on time. It is worked from the slow version in
[Worked problem 2](#-worked-2-koko-eating-bananas-); do that one first.

**Capacity To Ship Packages Within D Days (LC 1011)** and **Split Array Largest Sum
(LC 410)** are the *same problem*: minimise the largest chunk when partitioning into
`≤ groupLimit` contiguous groups. `feasible(capacity)` = "can we cover everything in ≤ groupLimit groups
with each group ≤ capacity?" Monotone: bigger `capacity` ⇒ fewer groups needed.
For Split Array's “exactly `groupLimit`” wording, non-negative values let you split any
solution using fewer groups until it has exactly `groupLimit`, without increasing its
largest sum.

The full solution is in [Worked problem 3](#-worked-3-split-array-largest-sum-), and
[chapter 02](02-problem-solving-framework.md#second-example-when-the-first-idea-is-wrong) works through the shipping version.

> The **lower bound** of the answer space is `max(element)` (no group can be smaller
> than its biggest item) and the **upper bound** is `sum(all)` (one group). Choosing
> tight bounds is part of the craft.

**Maximise the minimum: the mirror image.** Stalls stand at positions 1, 2, 4, 8 and 9. Place 3 animals so that the closest two are as far apart
as possible. The answer is 3, using positions 1, 4 and 8.

The slow way tries every choice of 3 stalls. Instead, guess the gap `g` and ask "can I place 3 animals at least `g` apart?". That is easy to check:
put the first in the first stall, then walk along, using each stall that is at least `g` past the last one used. Taking the earliest possible stall
never hurts, because it leaves the most room for the rest.

| Gap `g` | Stalls used | Placed | Enough? |
|---:|---|---:|---|
| 1 | 1, 2, 4, 8, 9 | 5 | yes |
| 2 | 1, 4, 8 | 3 | yes |
| 3 | 1, 4, 8 | 3 | yes |
| 4 | 1, 8 | 2 | no |

A bigger gap is harder, so this runs yes-then-no and we want the *last* yes. That is `lastTrue`, with the midpoint rounded up.

```kotlin
fun largestMinimumGap(stalls: IntArray, animals: Int): Int {
    require(animals in 2..stalls.size)
    val sorted = stalls.sortedArray()
    require(sorted.last().toLong() - sorted.first() < Int.MAX_VALUE)
    fun fits(gap: Int): Boolean {
        var placed = 1; var last = sorted[0]
        for (index in 1 until sorted.size)
            if (sorted[index] - last >= gap) { placed++; last = sorted[index] }
        return placed >= animals
    }
    var low = 0; var high = sorted.last() - sorted.first()     // gap 0 always fits
    while (low < high) {
        val middle = low + (high - low + 1) / 2                // rounded up, because low = middle keeps middle
        if (fits(middle)) low = middle else high = middle - 1
    }
    return low
}
```

(This is the shape of LC 1552. Sorting a copy adds O(n log n) time and O(n) memory to the search itself.)

**How an experienced person decides.** Three checks before writing the loop. *Can I test one candidate cheaply?* If the test is as hard as the
original question, guessing gains nothing. *Does the result change once?* Say why, in a sentence about the problem and not about the code.
*What are the smallest and largest sensible candidates?* A generous upper bound costs one extra step each time it doubles, but one that is too low
gives a wrong answer without any warning.

**Minimise Max Distance to Gas Station (LC 774)** and **sqrt / nth-root** are the
**floating-point** members of this family — same predicate framing, but you iterate
a fixed number of times instead of to an exact integer (see
[floating point](#binary-search-on-floating-point)).

**⏱️ Complexity.** **O(n · log(range))** — `log(range)` binary-search steps, each a
feasibility check that scans the input in O(n). Space O(1), unless the check needs more.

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
- *"What are your low and high, and why?"* → tightest provable bounds on the answer.
- *"Complexity?"* → O(n log(range)); note the `log` is over the value range.
- *"Minimise the maximum vs maximise the minimum?"* → firstTrue vs lastTrue on the
  flipped predicate.

> 🏭 **Where this is actually used.** This is the everyday shape of capacity planning in
site-reliability work: "what is the smallest instance count / connection-pool size /
timeout that still keeps the error budget?" is a feasibility check you can run. If more capacity never makes things worse, you can bisect
instead of trying every value. Check that first: more instances usually help, but a larger connection pool can overload the database
behind it, and then the results do not change just once.

> 📖 **Go deeper:** [Binary search on the answer (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Binary search (USACO Guide)](https://usaco.guide/silver/binary-search) ·
> [Ternary search — the unimodal cousin](https://cp-algorithms.com/num_methods/ternary_search.html)

---

## Exact search vs boundary search vs binary search on answer

The loops look similar, but they answer different questions.

| Shape | Search space | Question answered | Typical updates | Return |
|-------|--------------|-------------------|-----------------|--------|
| **Exact search** | Indices of a sorted collection | “Does `target` occur, and at which matching index?” | `< target → low=middle+1`; `> target → high=middle-1` | matching `middle`, else `-1` |
| **Boundary search** | Ordered positions or values whose predicate is `F…FT…T` (want the first true) or `T…TF…F` (want the last true) | “Where does the property change?” | first true: `true → high=middle`, `false → low=middle+1`; last true: `true → low=middle`, `false → high=middle-1`, midpoint rounded up | the boundary; it may be an end position when no exact value exists |
| **Binary search on answer** | Numeric values that could be the answer | “What is the smallest value that works, or the largest valid value?” | check `middle`, then keep the side that can still contain the best answer | the best value, not an input index |

**Do not confuse them.**

- Exact search may return *any* duplicate; boundary search deliberately keeps a
  matching `middle` to find the first/last one.
- Boundary search can return `size` as a legal **sentinel** (a special end position);
  exact search normally returns `-1` when absent.
- Binary-search-on-answer does not require the input array itself to be sorted. It
  requires only that the yes/no check change at most once over the value range.

---

## 🐛 The classic bugs

The six ways binary search goes wrong. Memorise the symptom → cause map; it's worth
more than any single template.

| 🐛 Symptom | Cause | Fix |
|-----------|-------|-----|
| **Infinite loop** | `low = middle` with a **floor** midpoint (no progress when `high = low+1`) | in a `low < high` loop, use **ceiling** `low + (high-low+1)/2` whenever a branch does `low = middle` |
| **Infinite loop** | `while (low <= high)` with `high = middle`: when `low == high`, nothing changes | in a closed range, always step past `middle` |
| **Off-by-one in the answer** | mixing closed `[low, high]` rules with half-open `[low, high)` | commit to one convention; know what the loop returns |
| **Wrong half discarded** | `<` vs `<=` in the bound test, or updating `low`/`high` to the wrong side | re-derive from "which half provably lacks the answer" |
| **`middle` overflow** | `(low + high) / 2` with large bounds | `low + (high - low) / 2` or `(low + high) ushr 1` |
| **Just… wrong** | searching **unsorted** data, or a test that changes more than once | say first why the discarded half cannot contain the answer |

**⚠️ The deepest one: a half discarded without a reason.** If the data isn't sorted, or your yes/no test changes more than
once, the code still runs and returns something wrong. **Before writing binary search, say why one half can be discarded.**
Usually the reason is a monotone property. Occasionally it is something else: in [Find Peak Element](#162--find-peak-element--medium)
the reason is that a rising slope must lead to a peak. If you have no reason, use another method.

```mermaid
flowchart TD
    planning["about to write binary search"] --> monotoneCheck{"can I say why one half<br/>can be discarded?"}
    monotoneCheck -->|yes| proceed["proceed — pick a loop shape,<br/>overflow-safe middle"]
    monotoneCheck -->|no| stop["STOP — not a binary-search problem"]
```

**🎤 How interviewers probe it.** *"Your code hangs — walk me through `low`, `high`,
`middle` on two elements."* → exposes the `low = middle` floor bug. *"Is this space
monotone?"* → the sanity check they want you to perform unprompted.

---

## Rotated sorted arrays

### Binary search when the array is sorted-then-rotated

**In one line.** A **rotated** sorted array is a sorted array that was cut at one
index — the **pivot** — and had its two pieces swapped, so it is *two* sorted runs;
at each `middle` **one half is still fully sorted** — detect which, and you can decide
where the target (or the minimum) lives.

> 🌍 **Real-world analogy.** A ring of numbered seats in a theatre. The numbers still
ascend as you walk round, but wherever you happen to start you will pass exactly one
seam where the count drops back to 1. Standing anywhere, you can always see that one
side of you is climbing normally — that side is safe to reason about, the other side
contains the seam.

**🧠 Why it works.** Rotating a sorted array around a pivot gives `[larger-sorted-run
| smaller-sorted-run]`. For any `middle`, at least one of `[low, middle]` or `[middle, high]` is
a contiguous, un-rotated sorted run (you can tell by comparing endpoints). If the
target lies within the *sorted* half's range, continue there; otherwise it's in the
other half. The invariant "answer ∈ [low, high]" holds throughout. Finding the
**minimum** is even cleaner: compare `numbers[middle]` with `numbers[high]` — if `numbers[middle] > numbers[high]` the
rotation point (minimum) is strictly right of `middle`; else it's at `middle` or left.

```kotlin
// Find Minimum in Rotated Sorted Array (LC 153), no duplicates.
fun findMin(numbers: IntArray): Int {
    var low = 0; var high = numbers.size - 1
    while (low < high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] > numbers[high]) low = middle + 1     // min is to the RIGHT of middle
        else                                 high = middle        // min is middle or to the LEFT
    }
    return numbers[low]                       // low == high == index of minimum
}

// Search in Rotated Sorted Array (LC 33): find target's index or -1.
fun searchRotated(numbers: IntArray, target: Int): Int {
    var low = 0; var high = numbers.size - 1
    while (low <= high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] == target) return middle
        if (numbers[low] <= numbers[middle]) {                        // left half [low, middle] is sorted
            if (numbers[low] <= target && target < numbers[middle]) high = middle - 1 else low = middle + 1
        } else {                                                       // right half [middle, high] is sorted
            if (numbers[middle] < target && target <= numbers[high]) low = middle + 1 else high = middle - 1
        }
    }
    return -1
}
```

**Numbered procedure for target search.**

1. Check `numbers[middle]` for an exact match.
2. Compare `numbers[low]` and `numbers[middle]` to find which half is fully sorted.
3. If the target value fits inside that sorted half's endpoint values, keep that
   half. Otherwise keep the other half.
4. Repeat until found or the range becomes empty.

**State trace** for `numbers = [4,5,6,7,0,1,2]`, `target = 0`:

| `[low, high]` | `middle` / value | sorted half and decision | invariant after the update |
|-----------|---------------|--------------------------|----------------------------|
| `[0,6]` | `3 / 7` | left `[4..7]` is sorted; 0 is not inside → `low=4` | if 0 exists it is in `[4,6]` |
| `[4,6]` | `5 / 1` | left `[0..1]` is sorted; 0 is inside → `high=4` | if 0 exists it is in `[4,4]` |
| `[4,4]` | `4 / 0` | found; return `4` | invariant discharges at the match |

Finding only the minimum uses the simpler `numbers[middle]` versus `numbers[high]` rule and is
traced in [Worked problem 4](#-worked-4-find-minimum-in-rotated-sorted-array-).

```mermaid
flowchart TD
    sortedSideCheck["numbers at low <= numbers at middle?"] -->|yes| leftSorted["left half sorted"]
    sortedSideCheck -->|no| rightSorted["right half sorted"]
    leftSorted --> targetLeft{"target in numbers at low .. numbers at middle?"}
    targetLeft -->|yes| searchLeft["search left: high = middle-1"]
    targetLeft -->|no| searchRight["search right: low = middle+1"]
    rightSorted --> targetRight{"target in numbers at middle .. numbers at high?"}
    targetRight -->|yes| searchRightAgain["search right: low = middle+1"]
    targetRight -->|no| searchLeftAgain["search left: high = middle-1"]
```

### Why duplicates degrade to O(n)

**🧠 The problem with duplicates (LC 81, LC 154).** The whole method relies on
`numbers[low] ≤ numbers[middle]` telling you *which half is sorted*. But if `numbers[low] == numbers[middle] ==
numbers[high]` (e.g. `[3, 3, 3, 1, 3]`), you **cannot tell** which side is sorted — the
minimum could be on either side. The only safe move is to **shrink by one**
(`high--` or `low++`) and retry. In the worst case (all equal, e.g. `[3,3,3,3,3]`) you
do this `n` times → **O(n)**. Duplicates destroy the "halve every step" guarantee
because a comparison can now be *uninformative*.

```kotlin
// Find Minimum in Rotated Sorted Array II (LC 154), with duplicates → O(n) worst.
fun findMinWithDuplicates(numbers: IntArray): Int {
    var low = 0; var high = numbers.size - 1
    while (low < high) {
        val middle = low + (high - low) / 2
        when {
            numbers[middle] > numbers[high] -> low = middle + 1
            numbers[middle] < numbers[high] -> high = middle
            else                            -> high--            // numbers[middle] == numbers[high]: can't decide, shrink
        }
    }
    return numbers[low]
}
```

**Duplicate state trace** for `[3,3,3,1,3]`:

| `low, high, middle` | comparison | safe change | invariant after the change |
|-------------|------------|-------------|---------------------------|
| `0,4,2` | `numbers[middle] == numbers[high] == 3` | cannot choose a half → `high=3` | min ∈ `[0,3]`; dropping one copy of a tied value cannot drop the only minimum |
| `0,3,1` | `3 > 1` | minimum is right of `middle` → `low=2` | min ∈ `[2,3]` |
| `2,3,2` | `3 > 1` | `low=3`; return `1` | min ∈ `[3,3]` — one index left |

The first step removes only one position. Repeating that tie on an all-equal array
causes the O(n) worst case.

- **⏱️ Complexity:** O(log n) without duplicates; **O(n) worst case with duplicates** (all-equal input). Space O(1).
- **🎯 How to recognise it:** "Sorted array that has been **rotated**", "find target / minimum in a rotated array", "pivot unknown". Mention of *possible duplicates* is a flag to discuss the O(n) degradation.
- **🐛 Bugs & edge cases:** Comparing against `numbers[high]` (robust) vs `numbers[low]` (needs extra care) for finding the min. The `numbers[low] <= numbers[middle]` check uses `<=` (not `<`) to handle the 1-element left half when `low == middle` (which occurs when 2 elements remain). Not rotated at all (still works). Single element.

**🎤 How interviewers probe it.**
- *"What if there are duplicates?"* → can't always halve; O(n) worst case; explain
  *why* (uninformative comparison). LeetCode has this follow-up as separate problems, 81 and 154.
- *"Find the rotation count?"* → with different values, the index of the minimum is how far the array was rotated to the right.
- *"Two sorted halves — how do you know which is sorted?"* → compare `numbers[low]` and
  `numbers[middle]`.

> 🏭 **Where this is actually used.** Fixed-size ring buffers — the circular logs that
flight recorders, kernel `dmesg` and high-throughput services write into — are
physically a rotated sorted array of timestamps. Locating "the record at time *t*"
inside one is exactly this search, and finding the wrap point is how you recover the
true chronological start.

> 📖 **Go deeper:** [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [NeetCode · Binary Search pattern set](https://neetcode.io/practice)

---

## Search in a 2D matrix

### Two very different matrices, two techniques

**In one line.** A **fully sorted** matrix (row-major sorted end-to-end) → binary
search a virtual 1D array in O(log mn). A **row- and column-sorted** matrix (rows
increase, columns increase, but rows aren't globally ordered) → **staircase** search
from the top-right corner in O(m + n).

> 🌍 **Real-world analogy.** A seating plan where prices rise left-to-right along every
row and rise front-to-back down every column. Stand at the top-right seat: it is the
dearest in its row and the cheapest in its column. Too expensive? The whole column
behind it is worse — step left. Too cheap? The whole row to its left is worse — step
back. Each step retires an entire row or column.

**🧠 Why the flattened binary search works (LC 74).** If each row's first element
exceeds the previous row's last, the matrix read row-by-row is one sorted sequence of
length `rowCount·columnCount`. A flat index maps to cell `(flatIndex / columnCount, flatIndex % columnCount)` — the exact
[row-major conversion](04-arrays-and-strings.md#row-major-indexing--index--r-c). So
run the ordinary template over `[0, rowCount·columnCount)`.

```kotlin
// Search a 2D Matrix (LC 74): fully sorted → treat as one sorted array.
fun searchMatrix(matrix: Array<IntArray>, target: Int): Boolean {
    if (matrix.isEmpty() || matrix[0].isEmpty()) return false
    val rowCount = matrix.size; val columnCount = matrix[0].size
    var low = 0; var high = rowCount * columnCount - 1
    while (low <= high) {
        val middle = low + (high - low) / 2
        val value = matrix[middle / columnCount][middle % columnCount]      // flat index → (row, col)
        when {
            value == target -> return true
            value < target  -> low = middle + 1
            else            -> high = middle - 1
        }
    }
    return false
}
```

**Flattened-search procedure.**

1. Confirm the matrix is globally sorted in row-major order: each row starts after
   the previous row ends.
2. Binary-search flat indices `0..rowCount*columnCount-1`.
3. Convert a flat index with `row = middle / columnCount` and `col = middle % columnCount`.
4. Compare that cell with the target exactly as in a normal sorted array.

**State trace** for `[[1,3,5],[7,9,11]]`, target `9`:

| flat `[low, high]` | `middle` | cell / value | action | invariant after the action |
|----------------|-------|--------------|--------|---------------------------|
| `[0,5]` | 2 | `(0,2) / 5` | too small → `low=3` | if 9 exists its flat index ∈ `[3,5]` |
| `[3,5]` | 4 | `(1,1) / 9` | found → `true` | invariant discharges at the match ✓ |

**🧠 Why the staircase works (LC 240) and why it's O(m + n).** Start at the
**top-right** cell `(0, columnCount−1)`. This corner is special: it's the **largest in its
row** and the **smallest in its column**. So one comparison eliminates an entire row
or column:

- `value > target` → everything **below** in this column is even larger → the column
  is useless → move **left** (`col--`).
- `value < target` → everything **left** in this row is even smaller → the row is
  useless → move **down** (`row++`).

Each step removes one full row or one full column, and there are only `rowCount` rows and
`columnCount` columns to remove, so at most **rowCount + columnCount** steps. (Top-right or bottom-left work;
top-left / bottom-right do **not** — there the comparison is ambiguous, exactly like
the duplicate-rotation problem.)

```kotlin
// Search a 2D Matrix II (LC 240): rows & cols sorted → staircase from top-right.
fun searchMatrixII(matrix: Array<IntArray>, target: Int): Boolean {
    if (matrix.isEmpty() || matrix[0].isEmpty()) return false
    var row = 0; var col = matrix[0].size - 1             // top-right corner
    while (row < matrix.size && col >= 0) {
        val value = matrix[row][col]
        when {
            value == target -> return true
            value > target  -> col--                 // drop this column
            else            -> row++                 // drop this row
        }
    }
    return false
}
```

```mermaid
flowchart LR
    startCorner["start top-right (0, columnCount-1)"] --> comparison{"value vs target"}
    comparison -->|"value > target"| moveLeft["col-- (eliminate column)"]
    comparison -->|"value < target"| moveDown["row++ (eliminate row)"]
    comparison -->|"value == target"| found["found ✓"]
    moveLeft --> comparison
    moveDown --> comparison
```

The staircase procedure is: compare at the top-right, move left when too large,
move down when too small, and stop when found or outside the matrix. Its full state
trace is in [Worked problem 5](#-worked-5-search-a-2d-matrix-ii-).

**🤔 In plain English.**

| Matrix type | Property | Technique | Complexity |
|-------------|----------|-----------|------------|
| Fully sorted (LC 74) | row-major globally sorted | binary search flattened | O(log rowCount·columnCount) |
| Row & col sorted (LC 240) | each row ↑, each col ↑ | staircase from a corner | O(rowCount + columnCount) |

**⏱️ Complexity.** LC 74: O(log(rowCount·columnCount)) = O(log rowCount + log columnCount). LC 240: O(rowCount + columnCount). Both O(1)
space.

**🎯 How to recognise it.** "Matrix where each row is sorted **and the first of each
row > last of the previous**" → flatten + binary search. "Each row sorted **and each
column sorted**" (weaker) → staircase.

**🐛 Bugs & edge cases.** Confusing the two matrix types (flattened binary search is
**wrong** on a merely row/col-sorted matrix). Empty matrix / empty first row.
Starting the staircase at the wrong corner (top-left doesn't work). `middle % columnCount` vs
`middle / columnCount` swapped.

**🎤 How interviewers probe it.**
- *"Why start at the top-right, not top-left?"* → top-right disambiguates row-vs-col
  elimination; top-left doesn't.
- *"Can you binary search LC 240?"* → not directly across the whole matrix; you can
  binary-search each row (O(rowCount log columnCount)) but staircase O(rowCount+columnCount) is simpler/often better.
- *"k-th smallest in a sorted matrix?"* → binary search on the *value* + count-≤-x
  via staircase (LC 378) — a BS-on-answer hybrid.

> 🏭 **Where this is actually used.** Any store that keeps data on a two-key grid —
spreadsheet ranges, tiled map and image pyramids, sorted column blocks in an
analytics engine — uses the flattened form when the tiles are laid out in one global
order, and the staircase when only each axis is individually sorted.

> 📖 **Go deeper:** [row-major index conversion](04-arrays-and-strings.md#row-major-indexing--index--r-c) ·
> [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [NeetCode · Binary Search pattern set](https://neetcode.io/practice)

---

## Median of two sorted arrays

### The hard capstone: partition-based binary search

*Second reading.* This is the hardest use of binary search you are likely to be asked about.

**The problem.** Two arrays are each sorted. Find the median of all their values together: the middle one, or the average of the middle two. For
`[1,3]` and `[2]` it is 2. For `[1,2]` and `[3,4]` it is 2.5.

**The slow way** is to merge them as in [chapter 06](06-two-pointers-and-sliding-window.md#merging-two-sorted-arrays--intersection) and stop at the
middle. That is O(m + n) and usually good enough. What it wastes is ordering the entire lower half, when all we need is where the lower half *ends*.

**What are we really looking for?** A cut. Suppose the lower half of `[1,3,8]` and `[2,7,9,10]` together has 4 values. If we take 2 of them from the
first array (`1,3`), we must take 2 from the second (`2,7`). So one number, how many to take from the first array, decides everything. There are only 4
possibilities, and each can be judged by the values next to the cuts: is the largest value taken no bigger than the smallest value left? Here we took up
to 7 and left 8 and 9, so the cut is right, and with 7 values in total the median is the largest one taken, 7.

If the first array's contribution is too large (its last taken value is bigger than the other's first value left), taking more would only make it worse. So
"too many" is a yes/no test that changes once, and we can binary-search the number to take.

**In one line.** Don't merge — **binary-search a partition point** that splits both
arrays so the combined left half holds the smaller half of all elements, with every
left element ≤ every right element. O(log(min(firstSize, secondSize))).

**🧠 Why it works — the partition invariant.** Cut array `firstNumbers` after `firstCut` elements and
`secondNumbers` after `secondCut` elements with **`firstCut + secondCut = ⌈(firstSize+secondSize)/2⌉`** — so the two left parts together
are exactly the lower half (plus the middle for odd totals). The partition is
**correct** when *both* cross-conditions hold:

```text
firstNumbers[firstCut-1] ≤ secondNumbers[secondCut]   AND   secondNumbers[secondCut-1] ≤ firstNumbers[firstCut]
```

This guarantees **everything on the left ≤ everything on the right**. When it holds,
the median is read straight off the boundary: for an odd total it's
`max(firstNumbers[firstCut-1], secondNumbers[secondCut-1])` (the largest left element); for even it's the average of that
and `min(firstNumbers[firstCut], secondNumbers[secondCut])` (the smallest right element). We binary-search `firstCut` (over the
**smaller** array, so the range is `[0, firstSize]` and `secondCut` is determined): if
`firstNumbers[firstCut-1] > secondNumbers[secondCut]`, we took too many from `firstNumbers` → move `firstCut` left; if `secondNumbers[secondCut-1] > firstNumbers[firstCut]`, too
few → move `firstCut` right. Sentinels `±∞` handle the edges where a partition sits at an
array's start or end.

```mermaid
flowchart LR
    subgraph firstNumbers
      firstLeftPart["firstNumbers 0..firstCut-1"] --- firstRightPart["firstNumbers firstCut..end"]
    end
    subgraph secondNumbers
      secondLeftPart["secondNumbers 0..secondCut-1"] --- secondRightPart["secondNumbers secondCut..end"]
    end
    validPartition["valid when firstNumbers at firstCut-1 ≤ secondNumbers at secondCut AND secondNumbers at secondCut-1 ≤ firstNumbers at firstCut"] --> medianValue["median from the 4 boundary values"]
```

**Numbered procedure.**

1. Make `firstNumbers` the smaller array so every tested cut in `firstNumbers` gives a valid cut range in
   `secondNumbers`.
2. Choose `firstCut`, the number taken from the left side of `firstNumbers`. Set `secondCut = halfSize - firstCut`.
3. Read the four values beside the cuts, using `-∞` or `+∞` when one side is empty.
4. If both cross-checks hold, compute the median. If `firstLeft > secondRight`, move `firstCut`
   left; otherwise move `firstCut` right.

```kotlin
// Median of Two Sorted Arrays (LC 4). O(log(min(m, n))).
fun findMedianSortedArrays(firstNumbers: IntArray, secondNumbers: IntArray): Double {
    if (firstNumbers.size > secondNumbers.size) return findMedianSortedArrays(secondNumbers, firstNumbers)
    val firstSize = firstNumbers.size; val secondSize = secondNumbers.size
    require(secondSize > 0) { "at least one array must have a value" }
    val halfSize = (firstSize + secondSize + 1) / 2                    // size of the combined LEFT part
    var low = 0; var high = firstSize
    while (low <= high) {
        val firstCut = low + (high - low) / 2
        val secondCut = halfSize - firstCut
        val firstLeft  = if (firstCut == 0) Int.MIN_VALUE else firstNumbers[firstCut - 1]
        val firstRight = if (firstCut == firstSize) Int.MAX_VALUE else firstNumbers[firstCut]
        val secondLeft  = if (secondCut == 0) Int.MIN_VALUE else secondNumbers[secondCut - 1]
        val secondRight = if (secondCut == secondSize) Int.MAX_VALUE else secondNumbers[secondCut]
        if (firstLeft <= secondRight && secondLeft <= firstRight) { // correct partition
            return if ((firstSize + secondSize) % 2 == 1) maxOf(firstLeft, secondLeft).toDouble()
                   else (maxOf(firstLeft, secondLeft).toLong() + minOf(firstRight, secondRight).toLong()) / 2.0
        } else if (firstLeft > secondRight) high = firstCut - 1
        else                                low = firstCut + 1
    }
    error("sorted input must have a valid partition")
}
```

**Dry run** on inputs `[1,3]` and `[2]`: the initial guard swaps them, so
`firstNumbers=[2]`, `secondNumbers=[1,3]`, `firstSize=1`, `secondSize=2`, and `halfSize=2`. The invariant `firstCut + secondCut = halfSize` holds on
every row, so the left side always has exactly two of the three values.

| firstCut | secondCut=2−firstCut | firstNumbers side `(firstLeft, firstRight)` | secondNumbers side `(secondLeft, secondRight)` | decision |
|---|-------|--------------------------|--------------------------|----------|
| 0 | 2 | `(−∞, 2)` | `(3, +∞)` | `secondLeft > firstRight` → move `firstCut` right |
| 1 | 1 | `(2, +∞)` | `(1, 3)` | both cross-conditions hold |

Odd total → median = `max(firstLeft, secondLeft) = max(2, 1) = 2`. ✓

**⏱️ Complexity.** **O(log(min(m, n)))** time (binary search over the smaller array),
**O(1)** space. Merging would be O(firstSize + secondSize) — the required logarithmic improvement is
the whole point.

**🎯 How to recognise it.** "Median of two **sorted** arrays in **O(log …)**",
"k-th smallest across two sorted arrays" (the general form). If O(m+n) is acceptable,
a merge is far simpler — reach for this only when logarithmic is required.

**🐛 Bugs & edge cases.**
- **Always binary-search the smaller array**, or `secondCut` can go out of range.
- `±∞` sentinels for partitions at the boundaries (`firstCut = 0`, `firstCut = firstSize`, etc.).
- `halfSize = (firstSize + secondSize + 1) / 2` (the `+1`) puts the extra element on the **left** so odd
  medians read from the left side uniformly.
- Empty array (one of them size 0) must still work via the sentinels.

**🎤 How interviewers probe it.**
- *"Why search only the smaller array?"* → keeps `secondCut = halfSize − firstCut` in `[0, secondSize]` and the
  complexity `log(min)`.
- *"Generalise to the k-th element."* → same partition idea targeting size `k`.
- *"Why the `+1` in `halfSize`?"* → handles odd totals so the median is on the left.
- This is a well-known *hard* problem; interviewers care more about the **partition
  invariant explanation** than flawless first-try code.

> 🏭 **Where this is actually used.** Distributed query engines need percentiles across
sorted shards without shipping every row to one machine; the partition trick finds
the exact median of two shards by asking each for a few values. With many shards, other selection methods are used. The same idea powers "k-th value
across sorted files" in external merge tooling.

> 📖 **Go deeper:** [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [k-way merge with a heap](12-heaps-and-priority-queues.md) ·
> [NeetCode · Binary Search pattern set](https://neetcode.io/practice)

---

## Binary search on floating point

### Fixed iterations vs epsilon

*Second reading.* Sometimes the answer is not a whole number: the square root of 2, or a distance to within a millionth.

**In one line.** On real numbers you can't hit an exact boundary, so either loop a
**fixed number of iterations** (each halves the interval) or loop **until
`high − low < ε`**. Here epsilon (`ε`) is the allowed error, and **convergence** means
the interval shrinking towards a single point. Fixed iterations is usually safer.

**🧠 Why fixed iterations wins.** A `Double` stores only a limited number of digits, so neighbouring values have gaps between them, and
a `while (high - low > epsilon)` loop can **stall** — the interval stops shrinking below
machine precision, so convergence never completes and the loop spins forever. A
**fixed count** sidesteps this: each iteration halves the mathematical range
regardless.

A `Double` keeps only about 15–16 decimal digits, so useful precision stops near that
limit even if the formula suggests more. For a modest, already-normalised interval,
80–100 iterations reaches useful `Double` precision. The initial interval below can
span nearly the full finite `Double` exponent range, so it deliberately uses 600.

```kotlin
// Square root as a real number, via binary search on the answer.
fun sqrt(number: Double): Double {
    require(number.isFinite() && number >= 0.0) { "square root needs a finite number >= 0" }
    if (number == 0.0) return 0.0
    var low = 0.0; var high = maxOf(number, 1.0)          // for number<1, root is in [number, 1]
    repeat(600) {                                  // handles very large and very tiny finite numbers
        val middle = (low + high) / 2
        if (middle < number / middle) low = middle else high = middle  // same as middle² < number, but cannot overflow or vanish
    }
    return low
}

// Integer Sqrt(number) (LC 69): floor of the real square root, overflow-safe.
fun mySqrt(number: Int): Int {
    require(number >= 0) { "square root needs number >= 0" }
    if (number < 2) return number
    var low = 1; var high = number / 2
    while (low <= high) {
        val middle = low + (high - low) / 2
        val square = middle.toLong() * middle                // widen BEFORE multiply (overflow!)
        when {
            square == number.toLong() -> return middle
            square < number           -> low = middle + 1
            else                      -> high = middle - 1
        }
    }
    return high                                       // high is the floor when not exact
}
```

**Numbered procedure for a real-valued answer.**

1. Choose an interval known to contain the answer.
2. Repeat a fixed number of times: compute `middle` and decide which half still
   contains the answer.
3. Keep the side required by the problem, then return `low`, `high`, or their average.

**State trace** for `sqrt(2)` with interval `[0,2]`. The invariant is
`low² < 2 ≤ high²`, so the true root is trapped in the kept interval on every row:

| iteration | `middle` | `middle²` | interval kept | invariant `low² < 2 ≤ high²` |
|-----------|-------|--------|---------------|---------------------------|
| 1 | 1.0 | 1.0 | `[1.0,2.0]` | `1 < 2 ≤ 4` ✓ |
| 2 | 1.5 | 2.25 | `[1.0,1.5]` | `1 < 2 ≤ 2.25` ✓ |
| 3 | 1.25 | 1.5625 | `[1.25,1.5]` | `1.5625 < 2 ≤ 2.25` ✓ |
| 4 | 1.375 | 1.890625 | `[1.375,1.5]` | `1.890625 < 2 ≤ 2.25` ✓ |

Continuing the same halving approaches `1.414213...`; with ordinary output
tolerance, the expected result is approximately `1.414214`.

- **⏱️ Complexity:** `O(iterations)` = O(1) for a fixed count, or `O(log((high−low)/ε))` for the epsilon form. Space O(1).
- **🎯 How to recognise it:** "sqrt / nth-root", "answer is a real number", "within `10⁻⁶`", "minimise the maximum **distance**" (LC 774 — floating BS-on-answer).
- **🐛 Bugs & edge cases:** For `number < 1`, the root is **larger** than `number` (set `high = max(number, 1)`). Integer sqrt: `middle * middle` overflows `Int` → use `Long`. Epsilon too small for `double` precision → prefer fixed iterations. Return `low`, `high`, or their average depending on the required side.

**🎤 How interviewers probe it.** *"Why not loop until `high−low < 1e-9`?"* →
floating-point arithmetic can stall; fixed iterations is robust. *"How many
iterations for 1e-6?"* → ~`log2(range / 1e-6)`, ~50 is plenty.

> 🏭 **Where this is actually used.** Numerical libraries bracket a root this way before
handing off to a faster method, and physics engines bisect for the moment of first contact:
"has a collision happened by time *t*?" changes only once, whereas "are they overlapping at time *t*?" may not.

> 📖 **Go deeper:** [Binary search on real numbers (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Ternary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/ternary_search.html)

---

## When you do not know where the end is

*Second reading.* Binary search needs a `high` to start from. Suppose you can only ask "what is at position `i`?" of a log so long
that its length is unknown, or you expect the target near the front of a huge array and do not want to start in the middle.

**The slow way** is to walk from the front, which takes `p` steps if the target is at position `p`.

Double instead of walking. Look at positions 1, 2, 4, 8, 16, … until the value there is at least the target or you run past the end. If
position 16 is the first one that is large enough, the target must lie after 8 and no later than 16. Now you have both ends, and an
ordinary binary search finishes the job. This is called **exponential search** or **galloping**.

```kotlin
// valueAt returns null past the end. Values are sorted. Returns the first index with value >= target,
// or the length if there is none.
fun firstAtLeast(target: Int, valueAt: (Int) -> Int?): Int {
    fun largeEnough(index: Int): Boolean { val value = valueAt(index); return value == null || value >= target }
    if (largeEnough(0)) return 0
    var tooSmall = 0
    var high = 1
    while (!largeEnough(high)) {
        tooSmall = high
        high = if (high > Int.MAX_VALUE / 2) Int.MAX_VALUE else high * 2     // doubling must not overflow
    }
    var low = tooSmall + 1
    while (low < high) {
        val middle = low + (high - low) / 2
        if (largeEnough(middle)) high = middle else low = middle + 1
    }
    return low
}
```

On `[1,3,5,7,9,11]` with target 9: position 0 holds 1, too small; 1 holds 3; 2 holds 5; 4 holds 9, large enough. So the answer is in
3..4. Position 3 holds 7, too small, leaving 4.

Doubling takes about `log₂ p` looks and so does the search inside the last block, giving O(log p). Here `p` is the position of the
answer, not the size of the data. That is why merge routines use galloping when one of the two lists supplies a long run of values:
Python's and Java's built-in object sorts do. (The code relies on `valueAt(Int.MAX_VALUE)` being past the end, which is true of any array or list.)

---

## Question decoding

Binary search usually starts by finding a **monotone search space**. The vocabulary of the chapter, in one place:

- **Monotone** — a yes/no test whose answer changes at most once along the space, e.g.
  `false, false, false, true, true`, or `true, true, false`. **Monotonicity** is that property.
- **Predicate** — the test itself, as a function of one candidate. When the candidate
  is a possible *answer* rather than an index, it is called a **feasibility** check.
- **Boundary** — where the predicate flips. **Boundary search** returns that place;
  exact search returns a matching element instead.
- **Invariant** — a fact still true after *every* update to `low` or `high`; here always
  "the answer, if it exists, is still inside the range".
- **Sentinel** — a deliberate out-of-range result, such as `size`, meaning "no match".

> 💡 **The three names used in every template.** `low` is the lowest
> still-possible position or value, `high` the highest, `middle` the candidate tested this
> step. `[low, high]` is **closed** — both ends belong. `[low, high)` is **half-open** —
> `low` belongs, `high` does not, so `[2, 5)` means `2, 3, 4`.

| Decode | Questions to ask | Binary-search consequence |
|--------|------------------|---------------------------|
| **Inputs** | Sorted values, rotated values, matrix, numeric answer range, or a yes/no **API** (application programming interface — a call you may make but cannot look inside)? | Decide whether you are searching positions, values, split points, or capacities. |
| **Expected return/output** | Any matching index, first/last index, insertion point (where a value would be added), smallest value that works, largest valid value, or boolean? | This chooses exact search, first true, or last true. It also defines the “not found” result. |
| **Guarantees** | Sorted? Distinct? Duplicates? Non-empty? Is some answer guaranteed? | Duplicates need boundary logic. Duplicates in a rotated array may stop the range from halving. |
| **Constraint clues** | Is O(log n) required? Can the answer be near `10^9`? Does one check scan all `n` items? | A large ordered range suggests O(log range) checks. Include the cost of each check. |
| **Legality conditions** | Can `middle` prove that one whole half is impossible? Does the predicate change at most once? | If you cannot rule out a half, binary search is the wrong tool even if the prompt asks for a minimum. |
| **Target complexity** | O(log n), O(n log range), or O(log min(m,n))? | Say what range is halved and multiply by the work done per step. |
| **Initial candidates** | Exact search, lower/upper bound, first/last true, rotated search, search on answer, or matrix staircase (move left/down)? | State what `[low, high]` means and what the function returns before writing updates. |

The diagram is for a *first yes* search. (For a last yes, keep `low = middle`, discard with `high = middle - 1`, and round the midpoint up.) An exact search can also stop early on a match, and ends with
"not there" when the range is empty.

```mermaid
flowchart TD
    stateRange["state: answer is inside current range"] --> chooseMiddle["choose middle"]
    chooseMiddle --> proof{"What did middle prove?"}
    proof -->|"answer may include middle on left"| keepLeft["high = middle"]
    proof -->|"middle and left side impossible"| keepRight["low = middle + 1"]
    keepLeft --> preserved["smaller range, invariant preserved"]
    keepRight --> preserved
    preserved --> converged{"low == high?"}
    converged -->|no| chooseMiddle
    converged -->|yes| boundaryReturn["return boundary low"]
```

Every arrow must shrink the range and keep the answer inside it. If you cannot
explain why one half is impossible, do not write the binary search yet.

---

## 📋 Problem set — Binary Search

⭐ = do these first. Six problems are worked end to end; the rest are drill cards that explain the idea and leave the code to you.

> Before reading any solution below, write its four-line contract yourself: what you
> are given, what you must return, the brute force, and the target complexity. Then
> compare.

### 🧩 Worked: 1. Find First and Last Position of Element in Sorted Array ⭐

🔗 **[LeetCode 34 · Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/)** — *Medium* — the definitive lowerBound/upperBound exercise.

**The question.** A sorted array may contain repeats. Return the first and last positions of `target`, or `[-1,-1]`. For `[5,7,7,8,8,10]` and 8 the
answer is `[3,4]`; for 6 it is `[-1,-1]`. (Think of finding which rows of a time-sorted log fall within one minute.)

**The slow way.** Scan the array and note where the target starts and stops: O(n).

**First improvement, and why it is not enough.** Find any copy with the ordinary search, then walk left and right to the ends of the run. If the array is
`[8,8,8,…,8]`, the walk visits everything, so it is still O(n) in the worst case. The walk is the repeated work: it steps through equal values one by one
although the array is sorted there too. (Replacing each walk with another binary search would fix it, but the version below is shorter and
handles a missing target by itself.)

**The better idea.** Do not look for the value 8. Look for the two *places where something changes*:

```text
value:       5   7   7   8   8   10
≥ 8 ?        no  no  no  yes yes yes      first yes: position 3
> 8 ?        no  no  no  no  no  yes      first yes: position 5
```

The run of 8s begins at the first yes of the first row and ends just before the first yes of the second. Both rows change once, so each is one call to
`firstTrue`.

If the target is missing, the first search still returns a position: where it *would* go. So check that the target is really there, and check first that the
position is inside the array.

```kotlin
fun searchRange(numbers: IntArray, target: Int): IntArray {
    val firstIndex = firstTrue(0, numbers.size) { index -> numbers[index] >= target }   // lowerBound
    if (firstIndex == numbers.size || numbers[firstIndex] != target) return intArrayOf(-1, -1)
    val lastIndex = firstTrue(0, numbers.size) { index -> numbers[index] > target } - 1 // upperBound − 1
    return intArrayOf(firstIndex, lastIndex)
}
private inline fun firstTrue(lowInclusive: Int, highExclusive: Int, predicate: (Int) -> Boolean): Int {
    var low = lowInclusive; var high = highExclusive
    while (low < high) { val middle = low + (high - low) / 2; if (predicate(middle)) high = middle else low = middle + 1 }
    return low
}
```

**Correctness invariant.** In each `firstTrue` call, every index before `low` is
known false and every real index at or after `high` is known true. `numbers.size` acts
as a special end position. The loop returns where false changes to true. The next
check tells us whether that position holds the target or is only an insertion point.

**Kotlin/state walkthrough.**
1. Find the first index whose value is at least `target`.
2. Guard `firstIndex == size` before indexing and reject when that insertion value is not
   the target.
3. Find the first value greater than `target`; subtract one to obtain the last
   target index.

**Dry run** on `[5,7,7,8,8,10]`, `target = 8`:

| search | `[low, high)` | middle / value | predicate | update |
|--------|-----------|-------------|-----------|--------|
| lower | `[0,6)` | 3 / 8 | `≥8` true | `high=3` |
| lower | `[0,3)` | 1 / 7 | false | `low=2` |
| lower | `[2,3)` | 2 / 7 | false | `low=3` |
| upper | `[0,6)` | 3 / 8 | `>8` false | `low=4` |
| upper | `[4,6)` | 5 / 10 | true | `high=5` |
| upper | `[4,5)` | 4 / 8 | false | `low=5` |

Boundaries are `3` and `5`, so the result is `[3, 5−1] = [3,4]`. ✓

**Complexity.** O(log n) time, O(1) space. **Why:** each boundary is a monotone
predicate; `firstTrue` finds its flip point.

**Variants.**
- **Count occurrences** — the same two searches, but return `upperBound − lowerBound`
  instead of the index pair; no third search is needed.
- **Search Insert Position (LC 35)** — drop the "is it really the target?" check and
  return `lowerBound` directly, because the insertion point *is* the answer there.
- **Ceiling / floor of a missing value** — the ceiling is `lowerBound(x)` unchanged;
  the floor is `upperBound(x) − 1`, which steps back one place from the first value
  strictly greater than `x`.

---

### 🧩 Worked: 2. Koko Eating Bananas ⭐

🔗 **[LeetCode 875 · Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/)** — *Medium* — the gateway "binary search on the answer" problem.

**The question.** Piles hold `[3,6,7,11]` bananas and there are 8 hours. Each hour Koko picks one pile and eats up to `speed` bananas from it; if the pile
runs out, she waits for the next hour. What is the smallest whole speed that finishes everything in time? The answer is 4. (Every pile has at
least one banana and there are at least as many hours as piles; otherwise no speed would work.) (Replace bananas with jobs in
queues and it is a capacity-planning question.)

**The slow way.** Work out the hours for one speed: a pile of 7 at speed 3 takes 3 hours, 7 ÷ 3 rounded up. Then try speed 1, 2, 3, … until one is fast enough.

| Speed | Hours for 3, 6, 7, 11 | Total | In 8 hours? |
|---:|---|---:|---|
| 1 | 3 + 6 + 7 + 11 | 27 | no |
| 2 | 2 + 3 + 4 + 6 | 15 | no |
| 3 | 1 + 2 + 3 + 4 | 10 | no |
| 4 | 1 + 2 + 2 + 3 | 8 | **yes** |
| 5 | 1 + 2 + 2 + 3 | 8 | yes |
| 6 | 1 + 1 + 2 + 2 | 6 | yes |

With piles of up to a billion, that could be a billion trials, each reading every pile: O(n · largest pile). Sorting the piles would not
help, since every pile's hours must be rounded up and added whatever the order.

**What is wasted?** The last column. Eating faster can never take *more* hours, so once a speed works, every faster one does, and once a speed fails, every
slower one does. Trying them one at a time ignores that. Test a speed in the middle and half the remaining speeds are settled.

**The range.** The slowest speed worth trying is 1. The fastest is the largest pile: at that speed every pile takes one hour, and going faster changes nothing.

`(pile + speed − 1) / speed` is the usual way to round a division up using whole numbers: adding `speed − 1` first pushes any remainder over to the next whole
number. For 7 and 3: `(7 + 2) / 3 = 3`.

```kotlin
fun minEatingSpeed(piles: IntArray, hourLimit: Int): Int {
    var low = 1; var high = piles.maxOrNull()!!
    while (low < high) {
        val middle = low + (high - low) / 2
        if (hoursNeeded(piles, middle) <= hourLimit) high = middle else low = middle + 1
    }
    return low
}
private fun hoursNeeded(piles: IntArray, speed: Int): Long {
    var hours = 0L; for (pile in piles) hours += (pile.toLong() + speed - 1L) / speed; return hours   // ceil
}
```

**Correctness invariant.** Every speed below `low` is too slow. `high` is fast enough.
The smallest valid speed stays inside `[low, high]`. If `middle` works, keep it because it
might be the answer. If it fails, remove it and every slower speed.

**Kotlin/state walkthrough.**
1. Bound the speed by `1` and the largest pile.
2. Sum `ceil(pile/speed)` as `(pile.toLong() + speed - 1L) / speed`, using `Long` for the total hours.
3. When `middle` works, keep it with `high = middle` because it may be the smallest valid
   speed.

**Dry run** on `piles = [3,6,7,11]`, `hourLimit = 8`, range `[1, 11]`:

| speed (middle) | hoursNeeded | ≤ 8? | move | invariant after the move |
|---------|-------------|------|------|--------------------------|
| 6 | 1+1+2+2 = 6 | yes | high = 6 | answer ∈ `[1,6]`, `high` still feasible |
| 3 | 1+2+3+4 = 10 | no | low = 4 | answer ∈ `[4,6]`, speeds 1–3 too slow |
| 5 | 1+2+2+3 = 8 | yes | high = 5 | answer ∈ `[4,5]` |
| 4 | 1+2+2+3 = 8 | yes | high = 4 | answer ∈ `[4,4]` — one speed left |

Converges to **4**. ✓

**Complexity.** O(n log(maxPile)) time (plus one pass to find the largest pile), O(1) space. **Why:** monotone feasibility
lets binary search find the threshold; each check is O(n).

**Variants.**
- **Minimum days to make m bouquets (LC 1482)** — the guessed value is a *day*
  instead of a speed; waiting longer only opens more flowers, so feasibility is
  monotone in exactly the same way.
- **Smallest divisor given a threshold (LC 1283)** — identical arithmetic, since the
  sum of `ceil(numbers[index] / divisor)` shrinks as `divisor` grows.
- **Any "minimum rate to hit a deadline"** — the deadline is the constant, the rate
  is the searched value, and "faster never hurts" is the monotonicity argument.

---

### 🧩 Worked: 3. Split Array Largest Sum ⭐

🔗 **[LeetCode 410 · Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/)** — *Hard* — "minimise the maximum", the canonical BS-on-answer shape (identical to Capacity to Ship Packages, LC 1011).

**The question.** Cut `[7,2,5,10,8]` into 2 consecutive groups so that the larger group sum is as small as possible. The answer is 18: `[7,2,5]` and `[10,8]`.
Values are not negative, and there are at least as many
values as groups.

**The slow way.** Try every place to cut. With 2 groups there are 4 places:

```text
7 | 2 5 10 8     sums 7, 25    larger: 25
7 2 | 5 10 8     sums 9, 23    larger: 23
7 2 5 | 10 8     sums 14, 18   larger: 18  ← best
7 2 5 10 | 8     sums 24, 8    larger: 24
```

With more groups the number of ways to cut grows very quickly. Remembering results for shorter prefixes (dynamic programming, chapter 17) brings it down to
O(n²·groups), which is still slow for a long array. Keep it in mind, though: it still works if values can be negative,
and the method below does not.

**Turn the question round.** Choosing cuts is hard. But suppose someone fixes the limit: "no group may exceed 18". Then the cuts are easy. Fill the first group
until the next value would not fit, start a new one, and so on. Filling each group as full as possible uses the fewest groups, because stopping early only leaves
more for the rest. So for any limit we can quickly find the number of groups needed.

Now try limits instead of cuts. A bigger limit never needs more groups, so "are 2 groups enough?" goes no, no, …, yes, yes, and we want the first yes.

**The range.** A limit below the largest value is impossible, since that value must go somewhere. The total of all values is always enough. (If fewer groups than
allowed are used, split any group with more than one value; the sums can only get smaller. So "at most" and "exactly" give the same answer.)

```kotlin
fun splitArray(numbers: IntArray, groupLimit: Int): Int {
    var low = numbers.maxOrNull()!!.toLong()
    var high = numbers.sumOf { value -> value.toLong() }
    while (low < high) {
        val middle = low + (high - low) / 2
        if (groupsNeeded(numbers, middle) <= groupLimit) high = middle else low = middle + 1
    }
    check(low <= Int.MAX_VALUE) { "answer does not fit Int" }
    return low.toInt()
}
private fun groupsNeeded(numbers: IntArray, capacity: Long): Int {
    var groups = 1; var currentSum = 0L
    for (value in numbers) if (currentSum + value > capacity) { groups++; currentSum = value.toLong() } else currentSum += value
    return groups
}
```

**Correctness invariant.** The best capacity always stays inside `[low, high]`, and `high`
always works. During `groupsNeeded`, `currentSum` is the sum of the current group.
`groups` is the smallest number of groups needed for the items processed so far,
because a new group starts only when the current one cannot accept `value`.

**Kotlin/state walkthrough.**
1. The smallest possible capacity is the largest element. The largest useful capacity is the
   total sum. Store both as `Long` to avoid overflow.
2. Scan left to right. If `currentSum + value` fits, add `value` to `currentSum`. Otherwise increase
   `groups` and start a new group with `currentSum = value`.
3. If at most `groupLimit` groups are needed, keep the capacity as a possible answer; otherwise
   discard it and every smaller capacity.

**Dry run** on `numbers = [7,2,5,10,8]`, `groupLimit = 2`, range `[10, 32]`:

| capacity (middle) | groups needed | ≤ 2? | move | invariant after the move |
|-----------|---------------|------|------|--------------------------|
| 21 | [7,2,5],[10,8] = 2 | yes | high = 21 | answer ∈ `[10,21]`, `high` still feasible |
| 15 | [7,2,5],[10],[8] = 3 | no | low = 16 | answer ∈ `[16,21]`, capacities ≤ 15 need > 2 groups |
| 18 | [7,2,5],[10,8] = 2 | yes | high = 18 | answer ∈ `[16,18]` |
| 17 | [7,2,5],[10],[8] = 3 | no | low = 18 | answer ∈ `[18,18]` — one capacity left |

Answer **18** (`[7,2,5]=14`, `[10,8]=18`). ✓

**Complexity.** O(n log(sum)) time (plus one pass for the largest value and the total), O(1) space. **Why:** monotone feasibility;
`groupsNeeded` is a greedy O(n) check. ⚠️ Use `Long` for `high`/sums if constraints are
large.

**Variants.**
- **Capacity To Ship Packages in D Days (LC 1011)** — *same code*; "package weights
  shipped in order within D days" is literally "contiguous groups with a capped sum".
- **Maximise the minimum** (Aggressive Cows, or Magnetic Force Between Balls, LC
  1552) — the predicate flips to "can I place all items with gaps of at least `d`?",
  which is true for small `d` and false for large `d`, so you want the **last true**
  and therefore `lastTrue` with the ceiling midpoint.

---

### 🧩 Worked: 4. Find Minimum in Rotated Sorted Array ⭐

🔗 **[LeetCode 153 · Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/)** — *Medium* — rotated-array reasoning distilled to its cleanest form.

**The question.** A sorted array of different values was cut somewhere and the two pieces swapped: `[4,5,6,7,0,1,2]`. Find the smallest value, 0, in O(log n).

**The slow way.** Read everything and keep the smallest: O(n). It ignores that the array is *almost* sorted.

**What does one look tell us?** Read the middle: 7. On its own that means nothing, because we do not know which piece it is in. Compare it with the *last* value, 2.
In a sorted stretch the middle would be smaller than the last value. Here `7 > 2`, so the drop from large to small must be somewhere between them, and the smallest value
is just after the drop. Everything from the start up to and including the 7 can go. If instead the middle is smaller than the last value, that stretch has no drop, so the
smallest value is the middle or something before it.

Why compare with the last value and not the first? With `[1,2,3]`, never rotated, the middle is larger than the first value, just as in `[4,5,6,7,0,1,2]`, but now the
smallest is on the *left*. Comparing with the first value cannot tell those two cases apart. Comparing with the last one can.

The code is `findMin` in [the section above](#rotated-sorted-arrays).

**Correctness invariant.** The minimum's index always stays inside `[low, high]`. If
`numbers[middle] > numbers[high]`, `middle` is in the larger-value part, so the minimum must be to its
right. Otherwise `middle` is in the smaller-value part and may itself be the minimum,
so keep it with `high = middle`.

**Kotlin/state walkthrough.**
1. Choose the middle of the remaining index range.
2. Discard `middle` and everything left of it only when `numbers[middle] > numbers[high]`.
3. Otherwise keep `middle`. When `low == high`, only one possible minimum remains.

**Dry run** on `[4,5,6,7,0,1,2]`:

| `[low, high]` | middle | numbers[middle] vs numbers[high] | move | invariant after the move |
|-----------|-----|-----------------|------|--------------------------|
| `[0,6]` | 3 | 7 > 2 | low = 4 | min index ∈ `[4,6]` — `middle` is above the seam |
| `[4,6]` | 5 | 1 < 2 | high = 5 | min index ∈ `[4,5]` — `middle` may itself be the min |
| `[4,5]` | 4 | 0 < 1 | high = 4 | min index ∈ `[4,4]` — one index left |

low == high == 4 → `numbers[4] = 0`. ✓

**Complexity.** O(log n) / O(1). **Why:** each comparison with `numbers[high]` provably
locates the wrap side.

**Variants.**
- **With duplicates (LC 154)** — `numbers[middle] == numbers[high]` no longer says which side holds
  the seam, so the only safe move is `high--`, dropping one tied copy; on an all-equal
  array that happens `n` times, giving the O(n) worst case.
- **Search a value in a rotated array (LC 33)** — instead of hunting the seam you
  ask which half is clean, then whether the target's value falls inside that half's
  endpoints.
- **Rotation count** — no new code: with different values, the array was rotated right by the index of the
  minimum, so `findMin`'s `low` is the answer.

---

### 🧩 Worked: 5. Search a 2D Matrix II ⭐

🔗 **[LeetCode 240 · Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/)** — *Medium* — the staircase; a different search-space shape.

**The question.** In a grid every row increases to the right and every column increases downwards. Is a value present? In
`[[1,4,7,11],[2,5,8,12],[3,6,9,16]]`, 5 is and 10 is not.

**The slow way.** Read every cell: O(m·n). Searching each row by halving is better, O(m log n), but it uses only the order of the rows and searches each one as if the
others had told us nothing. Treating the whole grid as one long sorted list is wrong, because the second row starts at 2, which is less than the 11 that ends the first.

**Where should we look first?** We want a cell where *either* outcome rules out a lot. At the top-left, the smallest cell, "too small" rules out only that one cell. At the
**top-right** it is different. The 11 is the largest in its row and the smallest in its column. If it is too large for us, its whole column is too large. If it is too small, its
whole row is too small. Either way a full line disappears, and the new top-right corner of what remains has the same property.

There are `m` rows and `n` columns to remove, so at most `m + n` steps. (With very few, very wide rows, halving each row can still win: 3 rows
of a million columns need about 60 looks that way, against up to a million here.) The code is `searchMatrixII` in [the section above](#search-in-a-2d-matrix).

**Correctness invariant.** If the target still exists, it is inside rows `row..last`
and columns `0..col`. At `(row, col)`, a value that is too large removes the whole
current column. A value that is too small removes the whole current row.

**Kotlin/state walkthrough.**
1. Handle an empty matrix, then start at the top-right. From this corner, each
   comparison gives one safe direction.
2. Compare once: move left for a value that is too large, down for one that is too
   small.
3. Return false only after the remaining submatrix has no rows or columns left.

**Dry run** on target `5` in `[[1,4,7,11],[2,5,8,12],[3,6,9,16]]`, start `(0,3)=11`:

| (row,col) | value | vs 5 | move | invariant after the move |
|-------|-------|------|------|--------------------------|
| (0,3) | 11 | > | col-- | if 5 exists it is in rows `0..2`, cols `0..2` |
| (0,2) | 7 | > | col-- | 5 ∈ rows `0..2`, cols `0..1` |
| (0,1) | 4 | < | row++ | 5 ∈ rows `1..2`, cols `0..1` |
| (1,1) | 5 | == | found ✓ | invariant discharges at the match |

**Complexity.** O(m + n) time, O(1) space. **Why:** each step deletes a full row or
column; ≤ m + n deletions possible.

**Variants.**
- **Fully sorted matrix (LC 74)** — the stronger guarantee that each row starts after
  the previous row ends makes row-major order one sorted sequence, so you binary
  search flat indices in O(log mn) instead.
- **K-th smallest in a sorted matrix (LC 378)** — binary search on the *value*, using
  a staircase walk as the feasibility check that counts how many cells are ≤ the
  guess.
- **Count elements < x** — the same staircase walk. When the current value is less than `x`, so is everything to its left: add
  `col + 1` and move down. Otherwise move left.

---

### 🧩 Worked: 6. Median of Two Sorted Arrays ⭐

🔗 **[LeetCode 4 · Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/)** — *Hard* — the partition-binary-search capstone. See the [full derivation](#median-of-two-sorted-arrays); condensed here.

**The question.** Return the median of two sorted arrays in O(log(min(m, n))) time. `[1,3]` and `[2]` give 2.0; `[1,2]` and `[3,4]` give 2.5.

The [section above](#median-of-two-sorted-arrays) goes from the merge to the cut, with the code and the odd-length trace. In an interview, say the merge first. It is
correct, short, and easy to improve from:

```kotlin
fun medianByMerging(first: IntArray, second: IntArray): Double {
    val total = first.size + second.size
    require(total > 0)
    var i = 0; var j = 0; var previous = 0; var current = 0
    repeat(total / 2 + 1) {
        previous = current
        current = if (j == second.size || (i < first.size && first[i] <= second[j])) first[i++] else second[j++]
    }
    return if (total % 2 == 1) current.toDouble() else (previous.toLong() + current) / 2.0
}
```

It takes O(m + n) time and O(1) memory. Then explain why only the position of the cut matters. Another logarithmic method finds the k-th smallest value directly. Compare the
value about `k/2` places into what remains of each array (or the last value, if an array is shorter). The block that ends in the smaller
value cannot contain the k-th, so discard it, reduce `k` by its size, and repeat. Stop when one array is empty or `k` is 1, where the answer can
be read off. It is about as fast, with more special cases.

**Correctness invariant.** `firstCut + secondCut = halfSize`, so the combined left side always has the
right number of values. A split is valid when `firstLeft <= secondRight` and `secondLeft <= firstRight`. These two
checks mean every value on the left is no larger than every value on the right.
The values beside the split therefore determine the median.

**Kotlin/state walkthrough.**
1. Swap recursively so `firstNumbers` is the smaller array; this keeps the searched cut
   compact and `secondCut` valid.
2. Compute `secondCut`, then compute the four values beside the two split points. Use
   `-∞` or `+∞` when a side is empty.
3. Move left if too many `firstNumbers` values were taken, right if too few; at a valid
   cut, return the largest left value or the average of the two middle boundaries.

**Dry run for an even total,** `firstNumbers=[1,2]`, `secondNumbers=[3,4]`, so `halfSize=2`. The cuts always add up to 2.

| `low..high` | `firstCut` / `secondCut` | `(firstLeft, firstRight)` | `(secondLeft, secondRight)` | decision |
|-----------|-----------|------------|------------|----------|
| `0..2` | 1 / 1 | `(1, 2)` | `(3, 4)` | `secondLeft` 3 > `firstRight` 2: too few from the first → `low = 2` |
| `2..2` | 2 / 0 | `(2, +∞)` | `(-∞, 3)` | valid split |

The total is even, so average the largest value on the left and the smallest on the right: `(2 + 3) / 2 = 2.5`. ✓

**Complexity.** O(log(min(m, n))) time, O(1) space. **Why:** a valid split has the
correct number of values on the left, and every left value is no larger than every
right value. Binary search finds that split in the smaller array.

**Variants.**
- **K-th smallest across two sorted arrays** — replace `halfSize` with `rank`, clamping the search bounds on `firstCut` to `maxOf(0, rank - secondNumbers.size)..minOf(firstNumbers.size, rank)` so `secondCut = rank - firstCut` stays in `0..secondNumbers.size`; the same cross-conditions hold, and the answer is `max(firstLeft, secondLeft)` once the split is valid.
- **K-th smallest across *many* sorted lists** — the partition trick no longer
  generalises cleanly, so switch to a k-way merge with a heap (see
  [heaps](12-heaps-and-priority-queues.md)).

---

### The rest — drill these

Each card gives the task, the phrase that should make you reach for binary search,
and — the part a one-liner always omits — **why the predicate is monotone** and
**which boundary you return**. Attempt the problem from the card; the templates above
have the code.

#### [704 · Binary Search](https://leetcode.com/problems/binary-search/) ⭐ — Easy

- **What it asks.** Given a sorted array of distinct integers and a `target`, return
  the index of `target`, or `-1` if it is not there.
- **Signal.** "Sorted array" plus "find this exact value" and an O(log n) budget.
- **Approach.** Sorting makes the comparison `numbers[middle] < target` monotone: it is true
  for a prefix of the array and false afterwards, so one look at `middle` proves a whole
  half cannot hold the target. Use the **closed** shape `while (low <= high)` with
  `low = middle + 1` / `high = middle - 1`, returning `middle` the moment values match. Because
  both branches step *past* `middle`, the range always shrinks and the loop ends.
- **Complexity.** O(log n) time, O(1) space.

#### [35 · Search Insert Position](https://leetcode.com/problems/search-insert-position/) ⭐ — Easy

- **What it asks.** Given a sorted array of distinct integers and a `target`, return
  the index of `target`, or the index where it should be inserted to keep the array
  sorted.
- **Signal.** "Index where it would go" — a position is wanted even when nothing
  matches.
- **Approach.** The predicate `numbers[index] >= target` is monotone on a sorted array: once a
  value is big enough, every later value is too. Its first true position is exactly
  the insertion point, and it coincides with the index of `target` when `target` is
  present — so this is `lowerBound` with **no** post-check, returning the **first
  true** boundary. When every element is smaller the loop returns `size`, which is the
  correct "append at the end" answer.
- **Complexity.** O(log n) time, O(1) space.

#### [278 · First Bad Version](https://leetcode.com/problems/first-bad-version/) ⭐ — Easy

- **What it asks.** Versions `1..n` were released in order and every version after
  the first bad one is also bad. Using a provided `isBadVersion(v)` call, return the
  first bad version while making as few calls as possible.
- **Signal.** "Everything after the first failure also fails" — monotonicity is
  stated in the prompt, and there is no array at all, only a yes/no call.
- **Approach.** `isBadVersion` *is* the predicate, and the problem guarantees it is
  `false … false, true … true`. So run `firstTrue` over the version numbers `1..n`
  and return the **first true**: if `middle` is bad keep it (`high = middle`) because it may
  be the earliest, otherwise discard it and everything before it (`low = middle + 1`).
  This is `git bisect` in miniature.
- **Complexity.** O(log n) calls, O(1) space.
- **Watch out.** `n` can be `Int.MAX_VALUE`, so `(low + high) / 2` overflows —
  use `low + (high - low) / 2` and use inclusive bounds `[1, n]` with the converging `while (low < high)` / `high = middle` shape (since version `n` is guaranteed bad, `low == high` converges without needing `n + 1`).

#### [33 · Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) ⭐ — Medium

- **What it asks.** In a rotated sorted array of distinct values, return the index of
  `target`, or `-1`.
- **Signal.** "Rotated" plus "find this value" plus an O(log n) requirement.
- **Approach.** The array as a whole is not monotone, but *locally* it always is:
  comparing `numbers[low]` with `numbers[middle]` tells you which of the two halves contains no seam
  and is therefore genuinely sorted. Inside that clean half an ordinary range test —
  is `target` between its two endpoint values? — decides whether to keep it or the
  other half. Each step still discards half, so the O(log n) guarantee survives; the
  returned value is a matching index, not a boundary. Notice `numbers[low] <= numbers[middle]` uses `<=` to handle the 1-element left half when `low == middle` (which occurs when 2 elements remain).
- **Complexity.** O(log n) time, O(1) space.

#### [162 · Find Peak Element](https://leetcode.com/problems/find-peak-element/) — Medium

- **What it asks.** Given an array where no two neighbours are equal, return the
  index of *any* element strictly greater than both of its neighbours; treat the
  outside of the array as `-∞`.
- **Signal.** "Any peak", "neighbours", and an O(log n) requirement on **unsorted**
  input — a hint that the usual monotone framing is not what is being used.
- **Approach.** This one is *not* a monotone predicate, which is why it feels
  different. The argument is instead about slopes: if `numbers[middle] < numbers[middle + 1]` the array
  is rising at `middle`, and since the far end falls off to `-∞`, a peak must exist
  somewhere to the right — so `low = middle + 1` is safe. Otherwise the array is falling
  at `middle`, and by the same reasoning a peak lies at `middle` or to its left, so
  `high = middle`. Every step halves the range while keeping "this range contains a peak"
  true, and the surviving single index is one.
- **Complexity.** O(log n) time, O(1) space.

#### [74 · Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) ⭐ — Medium

- **What it asks.** In a matrix whose rows are sorted and where each row's first
  value exceeds the previous row's last, report whether `target` is present.
- **Signal.** The extra guarantee that rows join up end-to-end.
- **Approach.** That guarantee means the matrix read row by row is *one* sorted
  sequence of length `m·n`, so the ordinary sorted-array predicate is monotone over
  flat indices `0 until m*n`. Binary search those indices and convert each one back
  with `row = middle / columnCount`, `col = middle % columnCount`. Returning a boolean means either loop
  shape works; the closed shape lets you return the instant values match.
- **Complexity.** O(log mn) time, O(1) space.
- **Watch out.** Without the "rows join up" guarantee this is simply wrong — that
  weaker matrix is LC 240, [worked above](#-worked-5-search-a-2d-matrix-ii-).

#### [1011 · Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) ⭐ — Medium

- **What it asks.** Packages must ship in the given order; return the smallest daily
  ship capacity that gets them all away within `days` days.
- **Signal.** "Least capacity to finish in D days" — again a minimum threshold.
- **Approach.** Identical to [Split Array Largest Sum](#-worked-3-split-array-largest-sum-), with "day" for "group".
  Feasibility is "greedily filling each day up to `capacity` needs at most `days` days",
  monotone because any schedule that fits a smaller ship also fits a bigger one. The
  answer range is `[max(weights), sum(weights)]`: the ship must be able to carry the
  heaviest single package, and one day can hold everything. Return the **first
  feasible** capacity.
- **Complexity.** O(n log sum) time, O(1) space.

#### [154 · Find Minimum in Rotated Sorted Array II](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array-ii/) — Hard

- **What it asks.** Same as LC 153, but values may repeat; return the minimum.
- **Signal.** "Rotated **with duplicates**".
- **Approach.** The halving proof rests on `numbers[middle]` versus `numbers[high]` telling you which
  side holds the seam. When they are *equal* it tells you nothing — `[3,3,3,1,3]` and
  `[3,1,3,3,3]` look identical at those two positions — so the predicate is no longer
  monotone in a usable way. The only provably safe move is `high--`, which discards one
  copy of a tied value and cannot remove the unique minimum. That costs the halving
  guarantee: an all-equal array degrades to **O(n)**.
- **Complexity.** O(log n) when ties at `numbers[middle] == numbers[high]` are rare, O(n) worst case; O(1) space.

**⭐ Must-do core:** 704, 35, 278, 34, 153, 33, 74, 240, 875, 1011, 410, 4.

> 💡 **Pattern radar.** "**Sorted** + find/insert/count" → plain binary search
> (`firstTrue`). "First/last occurrence" → lower/upper bound. "**Minimise the
> maximum / maximise the minimum / least X such that**" → **binary search on the
> answer** (define a monotone `feasible`). "**Rotated**" → find the sorted half.
> "Row+col sorted matrix" → staircase. And always, *before you write it*: **say why
> one half can be discarded**, usually by naming the monotone property.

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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 4 | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | [AlgoMonster #4](https://algo.monster/liteproblems/4) | Hard | ⭐ 🧩 Worked — binary search the partition of the shorter array |
| 33 | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) | [AlgoMonster #33](https://algo.monster/liteproblems/33) | Medium | ⭐ Drill + code example — identify the sorted half, then range-check target |
| 34 | [Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) | [AlgoMonster #34](https://algo.monster/liteproblems/34) | Medium | ⭐ 🧩 Worked — `lowerBound` and `upperBound − 1` pair |
| 35 | [Search Insert Position](https://leetcode.com/problems/search-insert-position/) | [AlgoMonster #35](https://algo.monster/liteproblems/35) | Easy | ⭐ Drill + variant of 34 — direct `lowerBound` insertion index |
| 69 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | [AlgoMonster #69](https://algo.monster/liteproblems/69) | Easy | Code example — integer square root, squaring in `Long` to avoid overflow |
| 74 | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | [AlgoMonster #74](https://algo.monster/liteproblems/74) | Medium | ⭐ Drill + code example — flattened `0 until R*C` binary search |
| 81 | [Search in Rotated Sorted Array II](https://leetcode.com/problems/search-in-rotated-sorted-array-ii/) | [AlgoMonster #81](https://algo.monster/liteproblems/81) | Medium | Rotated-array duplicates note — `numbers[middle] == numbers[high]` degrades to O(n) |
| 153 | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) | [AlgoMonster #153](https://algo.monster/liteproblems/153) | Medium | ⭐ 🧩 Worked — compare `numbers[middle]` against `numbers[high]` for the seam |
| 154 | [Find Minimum in Rotated Sorted Array II](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array-ii/) | [AlgoMonster #154](https://algo.monster/liteproblems/154) | Hard | Drill + code example — duplicate-safe `high--` tie-breaker |
| 162 | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) | [AlgoMonster #162](https://algo.monster/liteproblems/162) | Medium | Drill — local slope comparison (`numbers[middle] < numbers[middle + 1]`) |
| 240 | [Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/) | [AlgoMonster #240](https://algo.monster/liteproblems/240) | Medium | ⭐ 🧩 Worked — O(R + C) top-right staircase elimination |
| 278 | [First Bad Version](https://leetcode.com/problems/first-bad-version/) | [AlgoMonster #278](https://algo.monster/liteproblems/278) | Easy | ⭐ Drill — canonical `firstTrue` boundary search |
| 378 | [Kth Smallest Element in a Sorted Matrix](https://leetcode.com/problems/kth-smallest-element-in-a-sorted-matrix/) | [AlgoMonster #378](https://algo.monster/liteproblems/378) | Medium | Variant of 240 — binary search on value + staircase count `≤ middle` |
| 410 | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) | [AlgoMonster #410](https://algo.monster/liteproblems/410) | Hard | ⭐ 🧩 Worked — `firstTrue` on the maximum subarray sum cap |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | [AlgoMonster #704](https://algo.monster/liteproblems/704) | Easy | ⭐ Drill — textbook exact-match `[low, high]` binary search |
| 774 | [Minimize Max Distance to Gas Station](https://leetcode.com/problems/minimize-max-distance-to-gas-station/) 🔒 | [AlgoMonster #774](https://algo.monster/liteproblems/774) | Hard | Floating-point BS-on-answer example — fixed-iteration real-valued threshold |
| 875 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | [AlgoMonster #875](https://algo.monster/liteproblems/875) | Medium | ⭐ 🧩 Worked — `firstTrue` on eating speed with ceiling division |
| 1011 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | [AlgoMonster #1011](https://algo.monster/liteproblems/1011) | Medium | ⭐ Drill + code twin of 410 — minimum ship capacity within `D` days |
| 1283 | [Find the Smallest Divisor Given a Threshold](https://leetcode.com/problems/find-the-smallest-divisor-given-a-threshold/) | [AlgoMonster #1283](https://algo.monster/liteproblems/1283) | Medium | Variant of 875 — minimum divisor keeping ceiling-sum within threshold |
| 1482 | [Minimum Number of Days to Make m Bouquets](https://leetcode.com/problems/minimum-number-of-days-to-make-m-bouquets/) | [AlgoMonster #1482](https://algo.monster/liteproblems/1482) | Medium | Variant of 875 — minimum day yielding `m` adjacent-flower bouquets |
| 1552 | [Magnetic Force Between Two Balls](https://leetcode.com/problems/magnetic-force-between-two-balls/) | [AlgoMonster #1552](https://algo.monster/liteproblems/1552) | Medium | Variant of 410 — `lastTrue` (`maximise the minimum` gap) with upper midpoint |

---

You can now search anything that changes once, whether it is a sorted array or a range of possible answers, and you can prove that your loop stops in the right place.
That completes the second stage of the guide: positions, lookups, moving ends, and halving.

Before going on, solve one problem from each of chapters 04–07 without knowing which chapter it came from; choosing the tool is a separate skill from using it.

➡️ Next: **[08 · Sorting & Intervals](08-sorting-and-intervals.md)**. This chapter kept assuming sorted input; the next one is about getting it. If you skipped the recursion
section of [03](03-complexity-analysis.md#5-recursive-complexity-trees-and-the-master-theorem), read it first, because merge sort uses it.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) | [README](README.md) | [08 · Sorting & Intervals](08-sorting-and-intervals.md) |
