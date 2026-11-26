# 07 · Binary Search

> **Binary search is not "search a sorted array" — it's "halve any monotone search
> space".** Most candidates memorise three fiddly templates and still off-by-one
> under pressure. This chapter teaches **one** invariant-driven template and derives
> everything else from it — including the highest-value idea in the whole topic:
> **binary search on the answer**, which converts "find the minimum feasible X" into
> a boolean feasibility check. Get this and a whole class of "hard" problems becomes
> mechanical.

**In this chapter:**
[Question decoding](#question-decoding) ·
[The invariant](#the-invariant-first-framing) ·
[Three loop shapes](#the-three-loop-shapes) ·
[Overflow-safe midpoint](#overflow-safe-midpoint) ·
[lowerBound / upperBound](#lowerbound--upperbound) ·
[Choosing the search shape](#exact-search-vs-boundary-search-vs-binary-search-on-answer) ·
[Binary search on the answer](#binary-search-on-the-answer) ·
[Rotated arrays](#rotated-sorted-arrays) ·
[2D matrices](#search-in-a-2d-matrix) ·
[Median of two sorted arrays](#median-of-two-sorted-arrays) ·
[Floating point](#binary-search-on-floating-point) ·
[Bugs](#-the-classic-bugs) ·
[Problem set](#-problem-set--binary-search) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Question decoding

Binary search starts by finding a **monotone search space**. Everything below is
vocabulary for that one idea, so fix the words first.

- **Monotone** — a yes/no test whose answer changes exactly once along the space, e.g.
  `false, false, false, true, true`. **Monotonicity** is that property.
- **Predicate** — the test itself, as a function of one candidate. When the candidate
  is a possible *answer* rather than an index, it is called a **feasibility** check.
- **Boundary** — where the predicate flips. **Boundary search** returns that place;
  exact search returns a matching element instead.
- **Invariant** — a fact still true after *every* update to `low` or `high`; here always
  "the answer, if it exists, is still inside the range".
- **Sentinel** — a deliberate out-of-range result, such as `size`, meaning "no match".

> 💡 **The three names used in every template below.** `low` is the lowest
> still-possible position or value, `high` the highest, `middle` the candidate tested this
> step. `[low, high]` is **closed** — both ends belong. `[low, high)` is **half-open** —
> `low` belongs, `high` does not, so `[2, 5)` means `2, 3, 4`.

| Decode | Questions to ask | Binary-search consequence |
|--------|------------------|---------------------------|
| **Inputs** | Sorted values, rotated values, matrix, numeric answer range, or a yes/no **API** (application programming interface — a call you may make but cannot look inside)? | Decide whether you are searching positions, values, split points, or capacities. |
| **Expected return/output** | Any matching index, first/last index, insertion point (where a value would be added), smallest value that works, largest valid value, or boolean? | This chooses exact search, first true, or last true. It also defines the “not found” result. |
| **Guarantees** | Sorted? Distinct? Duplicates? Non-empty? Is some answer guaranteed? | Duplicates need boundary logic. Duplicates in a rotated array may stop the range from halving. |
| **Constraint clues** | Is O(log n) required? Can the answer be near `10^9`? Does one check scan all `n` items? | A large ordered range suggests O(log range) checks. Include the cost of each check. |
| **Legality conditions** | Can `middle` prove that one whole half is impossible? Does the predicate change only once? | If not, binary search is the wrong tool even if the prompt asks for a minimum. |
| **Target complexity** | O(log n), O(n log range), or O(log min(m,n))? | Say what range is halved and multiply by the work done per step. |
| **Initial candidates** | Exact search, lower/upper bound, first/last true, rotated search, search on answer, or matrix staircase (move left/down)? | State what `[low, high]` means and what the function returns before writing updates. |

```mermaid
flowchart TD
    stateRange["state: answer is inside current range"] --> chooseMiddle["choose middle"]
    chooseMiddle --> proof{"What did middle prove?"}
    proof -->|"middle is answer"| exactReturn["return for exact search"]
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

> 🧠 **Reframe:** Binary search never searches for a value directly — it searches for the **boundary where a yes/no predicate flips from `false` to `true`**. Once you express your problem as a monotonic predicate (`numbers[i] >= target`, `hoursNeeded(speed) <= limit`, or `groupsNeeded(capacity) <= m`), the exact same five-line loop solves all of them.

---

## The invariant-first framing

### One idea: keep the answer inside `[low, high]`

**In one line.** Maintain a range `[low, high]` with the invariant **"if the answer
exists, it is inside `[low, high]`"**, and each step throw away a half that provably
*cannot* contain it — until the range is one element.

> 🌍 **Real-world analogy.** Guessing a number in 1–100 where each guess is told
"higher" or "lower". You never re-guess a number you've ruled out; each answer
eliminates half the remaining range. Seven guesses cover 100 numbers because
`2⁷ = 128 > 100`. That "halve the survivors" move is the entire algorithm.

**🧠 Why it works — the main invariant.** Binary search works only when testing
`middle` proves that one whole half cannot contain the answer. Sorted values have this
property. So does a yes/no predicate shaped like
`F, F, …, F, T, T, …, T`. After each test, discard only the impossible half. The
answer stays inside the remaining range, and that range is about half as large.
This gives O(log n) steps. **No monotonicity means no binary search.**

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

**Numbered procedure.**

1. Start with every possible answer in `[low, high)`. `high` may be the end sentinel.
2. Test the middle position.
3. If it is true, keep `middle` because it may be the first true position.
4. If it is false, remove `middle` and everything left of it.
5. Stop when `low == high`; that position is the boundary.

**State trace** for `pred(i) = (i >= 3)` over indices `[0,6)`. Note the distinction between the half-open **untested search interval** `[low, high)` and the closed **candidate boundary range** `[low, high]` (since `high` itself could be the first true index or the end sentinel):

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
- *"Derive lower/upper bound from your template."* → just change `pred`.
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

You'll see three conventions in the wild. They're **equivalent**; pick one and know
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

```kotlin
// LC 704 = LeetCode problem 704; "LC" means LeetCode throughout this chapter.
// Classic exact search on a closed range.
fun search(numbers: IntArray, target: Int): Int {
    var low = 0; var high = numbers.size - 1                 // closed [low, high]
    while (low <= high) {
        val middle = low + (high - low) / 2
        when {
            numbers[middle] == target -> return middle
            numbers[middle] < target  -> low = middle + 1        // discard [low, middle]
            else                      -> high = middle - 1       // discard [middle, high]
        }
    }
    return -1
}
```

**Exact-search trace** for `numbers = [1,3,5,7]`, `target = 5`:

| `[low, high]` | `middle` / value | why the range changes | invariant after the update |
|-----------|---------------|-----------------------|----------------------------|
| `[0,3]` | `1 / 3` | 3 is too small → `low=2` | if 5 is present it is in `[2,3]` |
| `[2,3]` | `2 / 5` | exact match → return `2` | found, so the invariant discharges |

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

To find the **last** index where `predicate` is true (`low = middle` keeps `middle`, `high = middle −
1` discards), you **must** bias `middle` **upward** or you loop forever:

```kotlin
// LAST index where pred is true (mirror of firstTrue).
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
`middle = high` in that case, so `low` advances. **Rule of thumb: whenever a branch does
`low = middle` (not `middle+1`), use the ceiling midpoint.**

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

**⏱️ Complexity.** O(log n) time, O(1) space.

**🎯 How to recognise it.** "First/last occurrence", "how many equal to x", "insert
position", "smallest element ≥ x" (a floor/ceiling query — a `TreeMap` alternative,
see [hashing](05-hashing.md#hashmap-vs-linkedhashmap-vs-treemap-vs-hashset)).

**🐛 Bugs & edge cases.** Empty array (returns `0` / insertion point 0). All elements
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

## Exact search vs boundary search vs binary search on answer

The loops look similar, but they answer different questions.

| Shape | Search space | Question answered | Typical updates | Return |
|-------|--------------|-------------------|-----------------|--------|
| **Exact search** | Indices of a sorted collection | “Does `target` occur, and at which matching index?” | `< target → low=middle+1`; `> target → high=middle-1` | matching `middle`, else `-1` |
| **Boundary search** | Ordered positions or values whose predicate is `F…FT…T` | “Where does a property first or last become true?” | first true: `true → high=middle`, `false → low=middle+1` | the boundary; it may be an end position when no exact value exists |
| **Binary search on answer** | Numeric values that could be the answer | “What is the smallest value that works, or the largest valid value?” | check `middle`, then keep the side that can still contain the best answer | the best value, not an input index |

**Do not confuse them.**

- Exact search may return *any* duplicate; boundary search deliberately keeps a
  matching `middle` to find the first/last one.
- Boundary search can return `size` as a legal **sentinel** (a special end position);
  exact search normally returns `-1` when absent.
- Binary-search-on-answer does not require the input array itself to be sorted. It
  requires only that the yes/no check change in one direction over the value range.

---

## Binary search on the answer

### The highest-value idea: search the *answer space*, not the array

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
tightens). Then the answer space looks like `F, F, …, F, T, T, …, T` with exactly
one flip, and the optimum is the **first `T`** (for "minimum feasible X") or **last
`T`** (for "maximum feasible X") — which is precisely `firstTrue`/`lastTrue`.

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

**Small state example.** Find the smallest integer `x` with `x² >= 20`:

| `[low, high]` | `middle` | does `middle² >= 20`? | update | invariant after the update |
|-----------|-------|---------------------|--------|----------------------------|
| `[1,20]` | 10 | yes | `high=10` | answer ∈ `[1,10]`, and `high` is still feasible |
| `[1,10]` | 5 | yes | `high=5` | answer ∈ `[1,5]`, `high` still feasible |
| `[1,5]` | 3 | no | `low=4` | answer ∈ `[4,5]`, 1–3 proven infeasible |
| `[4,5]` | 4 | no | `low=5` | answer ∈ `[5,5]` — one value left |

Expected output: `5`. ✓

### Worked shapes of the same idea

**Koko Eating Bananas (LC 875)** — min eating speed to finish in `H` hours:

```kotlin
// minFeasible is the template just above, repeated so this block compiles on its own.
private fun minFeasible(lowAnswer: Int, highAnswer: Int, feasible: (Int) -> Boolean): Int {
    var low = lowAnswer; var high = highAnswer
    while (low < high) { val middle = low + (high - low) / 2; if (feasible(middle)) high = middle else low = middle + 1 }
    return low
}

fun minEatingSpeed(piles: IntArray, hourLimit: Int): Int {
    val highestUsefulSpeed = piles.maxOrNull()!!            // eating faster than the biggest pile never helps
    return minFeasible(1, highestUsefulSpeed) { speed -> hoursNeeded(piles, speed) <= hourLimit }
}
private fun hoursNeeded(piles: IntArray, speed: Int): Long {
    var hours = 0L
    for (pile in piles) hours += (pile.toLong() + speed - 1L) / speed   // ceil(pile / speed)
    return hours
}
```

**Capacity To Ship Packages Within D Days (LC 1011)** and **Split Array Largest Sum
(LC 410)** are the *same problem*: minimise the largest chunk when partitioning into
`≤ groupLimit` contiguous groups. `feasible(capacity)` = "can we cover everything in ≤ groupLimit groups
with each group ≤ capacity?" Monotone: bigger `capacity` ⇒ fewer groups needed.
For Split Array's “exactly `groupLimit`” wording, non-negative values let you split any
solution using fewer groups until it has exactly `groupLimit`, without increasing its
largest sum.

```kotlin
// Split Array Largest Sum (LC 410) == Capacity to Ship Packages (LC 1011)
fun splitArray(numbers: IntArray, groupLimit: Int): Int {
    var low = numbers.maxOrNull()!!.toLong()     // a group must hold its largest element
    var high = numbers.sumOf { value -> value.toLong() }      // one group = everything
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

> The **lower bound** of the answer space is `max(element)` (no group can be smaller
> than its biggest item) and the **upper bound** is `sum(all)` (one group). Choosing
> tight bounds is part of the craft. The code uses `Long` for safe addition, then
> checks the problem's `Int` return contract before converting.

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
- *"What are your low and high, and why?"* → tightest provable bounds on the answer.
- *"Complexity?"* → O(n log(range)); note the `log` is over the value range.
- *"Minimise the maximum vs maximise the minimum?"* → firstTrue vs lastTrue on the
  flipped predicate.

> 🏭 **Where this is actually used.** This is the everyday shape of capacity planning in
site-reliability work: "what is the smallest instance count / connection-pool size /
timeout that still keeps the error budget?" is a feasibility check you can run, and
the answer is monotone, so you bisect it instead of trying every value. Rate-limit
and batch-size tuning are the same loop.

> 📖 **Go deeper:** [Binary search on the answer (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Binary search (USACO Guide)](https://usaco.guide/silver/binary-search) ·
> [Ternary search — the unimodal cousin](https://cp-algorithms.com/num_methods/ternary_search.html)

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
  *why* (uninformative comparison). A classic Meta/Amazon follow-up.
- *"Find the rotation count?"* → it's the index of the minimum.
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
sorted shards without shipping every row to one machine; the partition trick gives
the exact median from the shard boundaries alone. The same idea powers "k-th value
across sorted files" in external merge tooling.

> 📖 **Go deeper:** [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [k-way merge with a heap](12-heaps-and-priority-queues.md) ·
> [NeetCode · Binary Search pattern set](https://neetcode.io/practice)

---

## Binary search on floating point

### Fixed iterations vs epsilon

**In one line.** On real numbers you can't hit an exact boundary, so either loop a
**fixed number of iterations** (each halves the interval) or loop **until
`high − low < ε`**. Here epsilon (`ε`) is the allowed error, and **convergence** means
the interval shrinking towards a single point. Fixed iterations is usually safer.

**🧠 Why fixed iterations wins.** Floating-point can't represent most reals exactly,
so a `while (high - low > epsilon)` loop can **stall** — the interval stops shrinking below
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
        if (middle * middle < number) low = middle else high = middle  // feasible predicate: middle² ≥ number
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
handing off to a faster method, and physics/graphics engines bisect a collision time
inside a frame — "were the objects already overlapping at time *t*?" is a monotone
predicate on a real interval.

> 📖 **Go deeper:** [Binary search on real numbers (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Ternary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/ternary_search.html)

---

## 🐛 The classic bugs

The six ways binary search goes wrong. Memorise the symptom → cause map; it's worth
more than any single template.

| 🐛 Symptom | Cause | Fix |
|-----------|-------|-----|
| **Infinite loop** | `low = middle` with a **floor** midpoint (no progress when `high = low+1`) | use **ceiling** `low + (high-low+1)/2` whenever a branch does `low = middle` |
| **Infinite loop** | `while (low < high)` but updating `high = middle - 1` *and* `low = middle` inconsistently | pick one shape; keep its update rule pure |
| **Off-by-one in the answer** | mixing closed `[low, high]` rules with half-open `[low, high)` | commit to one convention; know what the loop returns |
| **Wrong half discarded** | `<` vs `<=` in the bound test, or updating `low`/`high` to the wrong side | re-derive from "which half provably lacks the answer" |
| **`middle` overflow** | `(low + high) / 2` with large bounds | `low + (high - low) / 2` or `(low + high) ushr 1` |
| **Just… wrong** | searching a **non-monotone / unsorted** space | binary search needs monotonicity — verify it exists first |

**⚠️ The deepest one: non-monotone space.** Binary search is *only* valid when
`numbers[middle]` lets you discard a half. If the data isn't sorted, or your feasibility
predicate isn't actually monotone, the algorithm returns confident garbage. **Before
writing binary search, state the monotone property you're exploiting.** If you can't,
you're using the wrong tool.

```mermaid
flowchart TD
    planning["about to write binary search"] --> monotoneCheck{"can I name the<br/>monotone property?"}
    monotoneCheck -->|yes| proceed["proceed — pick a loop shape,<br/>overflow-safe middle"]
    monotoneCheck -->|no| stop["STOP — not a binary-search problem"]
```

**🎤 How interviewers probe it.** *"Your code hangs — walk me through `low`, `high`,
`middle` on two elements."* → exposes the `low = middle` floor bug. *"Is this space
monotone?"* → the sanity check they want you to perform unprompted.

---

## 📋 Problem set — Binary Search

Ordered easy → hard. ⭐ = must-do. Six problems are worked end to end; the rest are
drill cards that explain the idea without handing you the code.

> Before reading any solution below, write its four-line contract yourself: what you
> are given, what you must return, the brute force, and the target complexity. Then
> compare.

### 🧩 Worked: 1. Find First and Last Position of Element in Sorted Array ⭐

🔗 **[LeetCode 34 · Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/)** — *Medium* — the definitive lowerBound/upperBound exercise.

> 🌍 **Real-world framing:** In the real world this is "which rows of a sorted log fall inside this one minute?" — you want the block's two ends, not one arbitrary row inside it.

| Decode Field | Details |
|---|---|
| **Restated** | In a sorted array with duplicates, return the first and last indices of `target`, or `[-1, -1]` when it is absent. |
| **Sample / Expected Output** | For `[5,7,7,8,8,10]` and target `8`, return `[3,4]`; for target `6`, return `[-1,-1]`. |
| **Constraints & Clues** | "Sorted", "first and last occurrence", "duplicates", and an O(log n) target → use two boundary searches. A normal exact search may stop at any copy of the target. |
| **Brute Force** | Linear scan for both ends → **O(n)** (defeats the sorted structure). |
| **Key Insight** | `first = lowerBound(target)` (first index `≥ target`); `last = upperBound(target) − 1` (one before the first index `> target`). Both are `firstTrue` with a different predicate. |
| **Competing Algorithms** | A linear scan is O(n). Finding one target and then walking left and right is also O(n) when many values are equal. You can find one target and binary-search both sides, but lower and upper bound use one clear helper and handle missing targets directly. |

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

> 🌍 **Real-world framing:** In the real world this is provisioning a worker pool: what is the slowest (cheapest) throughput that still clears the whole backlog before the deadline?

| Decode Field | Details |
|---|---|
| **Restated** | Given positive banana-pile sizes and `hourLimit` hours, find the smallest positive integer speed `speed` that finishes every pile within the deadline; only one pile can be worked on during an hour. |
| **Sample / Expected Output** | For piles `[3,6,7,11]` and `hourLimit = 8`, return `4`. |
| **Constraints & Clues** | "Minimum speed/rate", integer speed, deadline, non-empty piles, and guaranteed feasibility (`hourLimit ≥ piles.size`) → search the speed values. Once a speed is fast enough, every faster speed is also fast enough. |
| **Brute Force** | Try `speed = 1, 2, 3, …` until one works → **O(maxPile · n)**. |
| **Key Insight** | Call a speed **feasible** when it finishes on time. `feasible(speed) = hoursNeeded(speed) ≤ hourLimit` is monotone: faster eating never needs more hours. Binary-search `speed ∈ [1, max(piles)]` for the first feasible speed. |
| **Competing Algorithms** | Trying every speed is O(n·maxPile). Sorting piles does not reveal the answer because every pile contributes a ceiling division. Binary search wins because a speed check is O(n) and the answer range is ordered by feasibility. |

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

**Complexity.** O(n log(maxPile)) time, O(1) space. **Why:** monotone feasibility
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

> 🌍 **Real-world framing:** In the real world this is balancing a pipeline across `groupLimit` machines when the tasks must stay in order: the run time is set by the busiest machine, so you minimise that maximum.

| Decode Field | Details |
|---|---|
| **Restated** | Partition a non-negative array into exactly `groupLimit` non-empty contiguous groups so that the largest group sum is as small as possible. |
| **Sample / Expected Output** | For `[7,2,5,10,8]` and `groupLimit = 2`, return `18`. |
| **Constraints & Clues** | "**Minimise the maximum**", contiguous groups, non-negative values, and a fixed group count → guess a maximum allowed group sum, called `capacity`, and count how many groups that capacity needs. |
| **Brute Force** | Dynamic programming over all split positions takes O(n²·groupLimit); another option is to try every possible maximum sum one by one. |
| **Key Insight** | Call a capacity **feasible** when it needs at most `groupLimit` groups. `feasible(capacity) = (groups needed with each ≤ capacity) ≤ groupLimit` is monotone: a larger capacity never needs more groups. Search `capacity ∈ [max(numbers), sum(numbers)]` for the first capacity that works. Because values are non-negative and `groupLimit ≤ n`, any solution with fewer than `groupLimit` groups can be split further without increasing its largest sum. |
| **Competing Algorithms** | Dynamic programming can handle harder versions, such as negative values or extra group costs, but takes about O(n²·groupLimit). Trying every possible capacity can take time proportional to the total sum, which may be huge. The greedy check—put as much as possible into each group—plus binary search takes O(n log(sum-max)). It works because this greedy filling uses the fewest groups for one capacity. |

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

**Complexity.** O(n log(sum)) time, O(1) space. **Why:** monotone feasibility;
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

> 🌍 **Real-world framing:** In the real world this is finding where a circular log buffer wrapped, so you can read its records back in true chronological order.

| Decode Field | Details |
|---|---|
| **Restated** | A non-empty ascending array of distinct values was rotated at an unknown pivot; return its minimum value. |
| **Sample / Expected Output** | For `[4,5,6,7,0,1,2]`, return `0`. |
| **Constraints & Clues** | "Rotated sorted array", distinct values, and "minimum/pivot" → compare the middle value with the right value. This tells us whether the drop from large values to small values is to the right of `middle`. |
| **Brute Force** | Linear scan → **O(n)**. |
| **Key Insight** | Compare `numbers[middle]` to `numbers[high]`: if `numbers[middle] > numbers[high]`, the array "wraps" between `middle` and `high`, so the minimum is **right** of `middle`; otherwise it's `middle` or **left**. Converge with `firstTrue`-style updates. |
| **Competing Algorithms** | A linear scan is O(n). Looking for the first adjacent drop is also O(n) unless we can remove half the range. Comparing with `numbers[low]` can work, but an already sorted range needs another case. Comparing with `numbers[high]` uses the same rule every time. |

```kotlin
fun findMin(numbers: IntArray): Int {
    var low = 0; var high = numbers.size - 1
    while (low < high) {
        val middle = low + (high - low) / 2
        if (numbers[middle] > numbers[high]) low = middle + 1 else high = middle
    }
    return numbers[low]
}
```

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
- **Rotation count** — no new code: the array was rotated by exactly the index of the
  minimum, so `findMin`'s `low` is the answer.

---

### 🧩 Worked: 5. Search a 2D Matrix II ⭐

🔗 **[LeetCode 240 · Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/)** — *Medium* — the staircase; a different search-space shape.

> 🌍 **Real-world framing:** In the real world this is a price or availability grid that rises along both axes — look up one cell and a whole row or column is ruled out.

| Decode Field | Details |
|---|---|
| **Restated** | In a non-decreasing matrix where every row and every column is sorted, report whether a target value appears. |
| **Sample / Expected Output** | In `[[1,4,7,11],[2,5,8,12],[3,6,9,16]]`, target `5` returns `true`; target `10` returns `false`. |
| **Constraints & Clues** | "Rows sorted **and** columns sorted" but no promise that every row starts after the previous row ends → use a staircase from a corner. Treating the matrix as one sorted array would be wrong. |
| **Brute Force** | Scan all cells → **O(m·n)**. Binary-search each row → O(m log n). |
| **Key Insight** | From the **top-right** corner, each cell is the max of its row and min of its column, so one comparison eliminates a whole row or column → **O(m + n)**. |
| **Competing Algorithms** | Scanning every cell is O(mn). Binary-searching each row is O(m log n) and can win on very wide, few-row matrices, but staircase is simple and O(m+n). Flattened O(log mn) search is illegal because row-major order is not globally sorted under these guarantees. |

```kotlin
fun searchMatrix(matrix: Array<IntArray>, target: Int): Boolean {
    if (matrix.isEmpty() || matrix[0].isEmpty()) return false
    var row = 0; var col = matrix[0].size - 1
    while (row < matrix.size && col >= 0) {
        when {
            matrix[row][col] == target -> return true
            matrix[row][col] > target  -> col--
            else                       -> row++
        }
    }
    return false
}
```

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
- **Count elements < x** — the same staircase walk, but add the row remainder at each
  step instead of returning on a match.

---

### 🧩 Worked: 6. Median of Two Sorted Arrays ⭐

🔗 **[LeetCode 4 · Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/)** — *Hard* — the partition-binary-search capstone. See the [full derivation](#median-of-two-sorted-arrays); condensed here.

> 🌍 **Real-world framing:** In the real world this is reading a median latency across two sorted shards without shipping either shard over the network.

| Decode Field | Details |
|---|---|
| **Restated** | Return the median of two individually sorted arrays without fully merging them, meeting **O(log(min(m,n)))** time; at least one array is non-empty. |
| **Sample / Expected Output** | For `[1,3]` and `[2]`, return `2.0`; for `[1,2]` and `[3,4]`, return `2.5`. |
| **Constraints & Clues** | Two sorted arrays, a median or k-th value, and a logarithmic time requirement → search how many values to take from the smaller array's left side. We are searching a split position, not a target value. |
| **Brute Force** | Merge and index the middle → **O(m + n)** time/space; the log requirement rules it out. |
| **Key Insight** | Binary-search a cut `firstCut` in the **smaller** array; `secondCut = halfSize − firstCut` is forced. The cut is correct when `firstNumbers[firstCut-1] ≤ secondNumbers[secondCut]` **and** `secondNumbers[secondCut-1] ≤ firstNumbers[firstCut]` (left ≤ right); read the median off the four boundary values. |
| **Competing Algorithms** | A full merge is easiest and takes O(m+n) time and space. A two-pointer partial merge can use O(1) extra space, but still takes linear time. Repeatedly removing part of one array can also be logarithmic, but needs more cases. Searching a split position meets the required time with one main rule. |

```kotlin
fun findMedianSortedArrays(firstNumbers: IntArray, secondNumbers: IntArray): Double {
    if (firstNumbers.size > secondNumbers.size) return findMedianSortedArrays(secondNumbers, firstNumbers)
    val firstSize = firstNumbers.size; val secondSize = secondNumbers.size; val halfSize = (firstSize + secondSize + 1) / 2
    var low = 0; var high = firstSize
    while (low <= high) {
        val firstCut = low + (high - low) / 2; val secondCut = halfSize - firstCut
        val firstLeft = if (firstCut == 0) Int.MIN_VALUE else firstNumbers[firstCut - 1]
        val firstRight = if (firstCut == firstSize) Int.MAX_VALUE else firstNumbers[firstCut]
        val secondLeft = if (secondCut == 0) Int.MIN_VALUE else secondNumbers[secondCut - 1]
        val secondRight = if (secondCut == secondSize) Int.MAX_VALUE else secondNumbers[secondCut]
        if (firstLeft <= secondRight && secondLeft <= firstRight)
            return if ((firstSize + secondSize) % 2 == 1) maxOf(firstLeft, secondLeft).toDouble()
                   else (maxOf(firstLeft, secondLeft).toLong() + minOf(firstRight, secondRight).toLong()) / 2.0
        else if (firstLeft > secondRight) high = firstCut - 1 else low = firstCut + 1
    }
    error("sorted input must have a valid partition")
}
```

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

**Dry run** on `firstNumbers=[1,3]`, `secondNumbers=[2]`: the function swaps them, so `firstNumbers=[2]`, `secondNumbers=[1,3]`,
`halfSize=2`. The invariant `firstCut + secondCut == halfSize` holds on every row.

| `low..high` | `firstCut` / `secondCut` | `(firstLeft, firstRight)` | `(secondLeft, secondRight)` | decision |
|-----------|-----------|------------|------------|----------|
| `0..1` | 0 / 2 | `(-∞, 2)` | `(3, +∞)` | `secondLeft > firstRight` → `low = 1` |
| `1..1` | 1 / 1 | `(2, +∞)` | `(1, 3)` | valid split |

The total length is odd, so return `max(2,1) = 2.0`. ✓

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

#### [34 · Find First and Last Position](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) ⭐ — Medium

- **What it asks.** In a sorted array that may repeat values, return the first and
  last index of `target`, or `[-1, -1]`.
- **Signal.** "Range of a value" with duplicates present.
- **Approach.** Worked in full [above](#-worked-1-find-first-and-last-position-of-element-in-sorted-array-).
  Two monotone predicates, `numbers[index] >= target` and `numbers[index] > target`, give the first and
  last boundary; the answer is `[lowerBound, upperBound - 1]` after checking that the
  lower bound really lands on `target`.
- **Complexity.** O(log n) time, O(1) space.

#### [153 · Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) ⭐ — Medium

- **What it asks.** A sorted array of distinct values was cut at an unknown pivot and
  its two pieces swapped; return the smallest value.
- **Signal.** "Rotated sorted array" plus "minimum" or "pivot".
- **Approach.** Worked in full [above](#-worked-4-find-minimum-in-rotated-sorted-array-).
  The predicate is `numbers[index] <= numbers[high]` — true exactly on the second (smaller) run and
  false on the first, so it is monotone over the current range. Return the **first
  true**, which is the seam itself.
- **Complexity.** O(log n) time, O(1) space.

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
  weaker matrix is LC 240 below.

#### [240 · Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/) ⭐ — Medium

- **What it asks.** In a matrix where every row and every column is sorted but rows
  do **not** join up, report whether `target` is present.
- **Signal.** "Rows sorted **and** columns sorted", with no end-to-end promise.
- **Approach.** Worked in full [above](#-worked-5-search-a-2d-matrix-ii-). Start at
  the top-right corner, which is the largest in its row and smallest in its column,
  so one comparison always retires a whole row or a whole column.
- **Complexity.** O(m + n) time, O(1) space.

#### [875 · Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) ⭐ — Medium

- **What it asks.** Given pile sizes and `h` hours, return the smallest integer
  eating speed that clears every pile in time, working on one pile per hour.
- **Signal.** "Minimum rate to meet a deadline" over a huge numeric range.
- **Approach.** Worked in full [above](#-worked-2-koko-eating-bananas-). Feasibility
  is `hoursNeeded(speed) <= hourLimit`, monotone because eating faster can never need more hours;
  binary search `speed` in `[1, max(piles)]` and return the **first feasible** speed.
- **Complexity.** O(n log maxPile) time, O(1) space.

#### [1011 · Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) ⭐ — Medium

- **What it asks.** Packages must ship in the given order; return the smallest daily
  ship capacity that gets them all away within `days` days.
- **Signal.** "Least capacity to finish in D days" — again a minimum threshold.
- **Approach.** Identical to Split Array Largest Sum below, with "day" for "group".
  Feasibility is "greedily filling each day up to `capacity` needs at most `days` days",
  monotone because a bigger capacity can only merge days, never split them. The
  answer range is `[max(weights), sum(weights)]`: no day can hold less than the
  heaviest single package, and one day can hold everything. Return the **first
  feasible** capacity.
- **Complexity.** O(n log sum) time, O(1) space.

#### [410 · Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) ⭐ — Hard

- **What it asks.** Split a non-negative array into `groupLimit` contiguous groups so that the
  largest group sum is as small as possible; return that sum.
- **Signal.** "**Minimise the maximum**" — the loudest binary-search-on-answer cue.
- **Approach.** Worked in full [above](#-worked-3-split-array-largest-sum-).
  Feasibility is "a greedy left-to-right fill with capacity `capacity` uses at most `groupLimit`
  groups", monotone because raising the capacity never forces an extra group. Return the
  **first feasible** capacity over `[max(numbers), sum(numbers)]`.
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

#### [4 · Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) ⭐ — Hard

- **What it asks.** Return the median of two sorted arrays in O(log(min(m,n))) time.
- **Signal.** "Median", "two sorted arrays", and an explicit logarithmic bound.
- **Approach.** Worked in full [above](#-worked-6-median-of-two-sorted-arrays-).
  Binary search the cut position `firstCut` in the smaller array; `secondCut` is forced by
  `firstCut + secondCut = halfSize`. The predicate "did I take too many from `firstNumbers`?" is monotone in `firstCut`,
  and the boundary returned is the one valid cut, off which the median is read.
- **Complexity.** O(log(min(m, n))) time, O(1) space.

**⭐ Must-do core:** 704, 35, 278, 34, 153, 33, 74, 240, 875, 1011, 410, 4.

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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 4 | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | [AlgoMonster #4](https://algo.monster/liteproblems/4) | Hard | ⭐ 🧩 Worked + drill — binary search the partition of the shorter array |
| 33 | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) | [AlgoMonster #33](https://algo.monster/liteproblems/33) | Medium | ⭐ Drill + code example — identify the sorted half, then range-check target |
| 34 | [Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) | [AlgoMonster #34](https://algo.monster/liteproblems/34) | Medium | ⭐ 🧩 Worked + drill — `lowerBound` and `upperBound − 1` pair |
| 35 | [Search Insert Position](https://leetcode.com/problems/search-insert-position/) | [AlgoMonster #35](https://algo.monster/liteproblems/35) | Easy | ⭐ Drill + variant of 34 — direct `lowerBound` insertion index |
| 69 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | [AlgoMonster #69](https://algo.monster/liteproblems/69) | Easy | Code example — `lastTrue` integer square root with division guard |
| 74 | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | [AlgoMonster #74](https://algo.monster/liteproblems/74) | Medium | ⭐ Drill + code example — flattened `0 until R*C` binary search |
| 81 | [Search in Rotated Sorted Array II](https://leetcode.com/problems/search-in-rotated-sorted-array-ii/) | [AlgoMonster #81](https://algo.monster/liteproblems/81) | Medium | Rotated-array duplicates note — `numbers[middle] == numbers[high]` degrades to O(n) |
| 153 | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) | [AlgoMonster #153](https://algo.monster/liteproblems/153) | Medium | ⭐ 🧩 Worked + drill — compare `numbers[middle]` against `numbers[high]` for the seam |
| 154 | [Find Minimum in Rotated Sorted Array II](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array-ii/) | [AlgoMonster #154](https://algo.monster/liteproblems/154) | Hard | Drill + code example — duplicate-safe `high--` tie-breaker |
| 162 | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) | [AlgoMonster #162](https://algo.monster/liteproblems/162) | Medium | Drill — local slope comparison (`numbers[middle] < numbers[middle + 1]`) |
| 240 | [Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/) | [AlgoMonster #240](https://algo.monster/liteproblems/240) | Medium | ⭐ 🧩 Worked + drill — O(R + C) top-right staircase elimination |
| 278 | [First Bad Version](https://leetcode.com/problems/first-bad-version/) | [AlgoMonster #278](https://algo.monster/liteproblems/278) | Easy | ⭐ Drill — canonical `firstTrue` boundary search |
| 378 | [Kth Smallest Element in a Sorted Matrix](https://leetcode.com/problems/kth-smallest-element-in-a-sorted-matrix/) | [AlgoMonster #378](https://algo.monster/liteproblems/378) | Medium | Variant of 240 — binary search on value + staircase count `≤ middle` |
| 410 | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) | [AlgoMonster #410](https://algo.monster/liteproblems/410) | Hard | ⭐ 🧩 Worked + drill — `firstTrue` on the maximum subarray sum cap |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | [AlgoMonster #704](https://algo.monster/liteproblems/704) | Easy | ⭐ Drill — textbook exact-match `[low, high]` binary search |
| 774 | [Minimize Max Distance to Gas Station](https://leetcode.com/problems/minimize-max-distance-to-gas-station/) 🔒 | [AlgoMonster #774](https://algo.monster/liteproblems/774) | Hard | Floating-point BS-on-answer example — fixed-iteration real-valued threshold |
| 875 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | [AlgoMonster #875](https://algo.monster/liteproblems/875) | Medium | ⭐ 🧩 Worked + drill — `firstTrue` on eating speed with ceiling division |
| 1011 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | [AlgoMonster #1011](https://algo.monster/liteproblems/1011) | Medium | ⭐ Drill + code twin of 410 — minimum ship capacity within `D` days |
| 1283 | [Find the Smallest Divisor Given a Threshold](https://leetcode.com/problems/find-the-smallest-divisor-given-a-threshold/) | [AlgoMonster #1283](https://algo.monster/liteproblems/1283) | Medium | Variant of 875 — minimum divisor keeping ceiling-sum within threshold |
| 1482 | [Minimum Number of Days to Make m Bouquets](https://leetcode.com/problems/minimum-number-of-days-to-make-m-bouquets/) | [AlgoMonster #1482](https://algo.monster/liteproblems/1482) | Medium | Variant of 875 — minimum day yielding `m` adjacent-flower bouquets |
| 1552 | [Magnetic Force Between Two Balls](https://leetcode.com/problems/magnetic-force-between-two-balls/) | [AlgoMonster #1552](https://algo.monster/liteproblems/1552) | Medium | Variant of 410 — `lastTrue` (`maximise the minimum` gap) with upper midpoint |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) | [README](README.md) | [08 · Sorting & Intervals](08-sorting-and-intervals.md) |
