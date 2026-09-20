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
[References](#-references--further-reading)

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
- **Invariant** — a fact still true after *every* update to `lo` or `hi`; here always
  "the answer, if it exists, is still inside the range".
- **Sentinel** — a deliberate out-of-range result, such as `n`, meaning "no match".

> 💡 **The three names used in every template below.** `lo` is the lowest
> still-possible position or value, `hi` the highest, `mid` the candidate tested this
> step. `[lo, hi]` is **closed** — both ends belong. `[lo, hi)` is **half-open** —
> `lo` belongs, `hi` does not, so `[2, 5)` means `2, 3, 4`.

| Decode | Questions to ask | Binary-search consequence |
|--------|------------------|---------------------------|
| **Inputs** | Sorted values, rotated values, matrix, numeric answer range, or a yes/no **API** (application programming interface — a call you may make but cannot look inside)? | Decide whether you are searching positions, values, split points, or capacities. |
| **Expected return/output** | Any matching index, first/last index, insertion point (where a value would be added), smallest value that works, largest valid value, or boolean? | This chooses exact search, first true, or last true. It also defines the “not found” result. |
| **Guarantees** | Sorted? Distinct? Duplicates? Non-empty? Is some answer guaranteed? | Duplicates need boundary logic. Duplicates in a rotated array may stop the range from halving. |
| **Constraint clues** | Is O(log n) required? Can the answer be near `10^9`? Does one check scan all `n` items? | A large ordered range suggests O(log range) checks. Include the cost of each check. |
| **Legality conditions** | Can `mid` prove that one whole half is impossible? Does the predicate change only once? | If not, binary search is the wrong tool even if the prompt asks for a minimum. |
| **Target complexity** | O(log n), O(n log range), or O(log min(m,n))? | Say what range is halved and multiply by the work done per step. |
| **Initial candidates** | Exact search, lower/upper bound, first/last true, rotated search, search on answer, or matrix staircase (move left/down)? | State what `[lo,hi]` means and what the function returns before writing updates. |

```mermaid
flowchart TD
    A["state: answer is inside current range"] --> B["choose mid"]
    B --> C{"What did mid prove?"}
    C -->|"mid is answer"| D["return for exact search"]
    C -->|"answer may include mid on left"| E["hi = mid"]
    C -->|"mid and left side impossible"| F["lo = mid + 1"]
    E --> G["smaller range, invariant preserved"]
    F --> G
    G --> H{"lo == hi?"}
    H -->|no| B
    H -->|yes| I["return boundary lo"]
```

Every arrow must shrink the range and keep the answer inside it. If you cannot
explain why one half is impossible, do not write the binary search yet.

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

**🧠 Why it works — the main invariant.** Binary search works only when testing
`mid` proves that one whole half cannot contain the answer. Sorted values have this
property. So does a yes/no predicate shaped like
`F, F, …, F, T, T, …, T`. After each test, discard only the impossible half. The
answer stays inside the remaining range, and that range is about half as large.
This gives O(log n) steps. **No monotonicity means no binary search.**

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
    require(loIncl <= hiExcl) { "invalid half-open range" }
    var lo = loIncl; var hi = hiExcl        // search space [lo, hi)
    while (lo < hi) {
        val mid = (lo.toLong() + (hi.toLong() - lo.toLong()) / 2L).toInt()
        if (pred(mid)) hi = mid             // mid MIGHT be the answer → keep it
        else           lo = mid + 1         // mid is false → discard it
    }
    return lo                               // lo == hi: the boundary
}
```

**Numbered procedure.**

1. Start with every possible answer in `[lo,hi)`. `hi` may be the end sentinel.
2. Test the middle position.
3. If it is true, keep `mid` because it may be the first true position.
4. If it is false, remove `mid` and everything left of it.
5. Stop when `lo == hi`; that position is the boundary.

**State trace** for `pred(i) = (i >= 3)` over indices `[0,6)`. The last column is the
invariant — read it as "the first true index is still somewhere in here":

| `[lo,hi)` | `mid` | `pred(mid)` | update | invariant after the update |
|-----------|-------|-------------|--------|----------------------------|
| `[0,6)` | 3 | true | `hi=3` | first true ∈ `[0,3]` — 3 is kept, it may be the flip |
| `[0,3)` | 1 | false | `lo=2` | first true ∈ `[2,3]` — 0 and 1 are proven false |
| `[2,3)` | 2 | false | `lo=3` | first true ∈ `[3,3]` — the range is now one position |

Expected output: `3`, the first true index. ✓

Many binary-search problems are this template with a different `pred`: exact-search
boundaries, lower/upper bound, and "binary search on the answer." Peak finding also
halves a range, but its local slope rule does **not** require one globally monotone
false→true predicate; it is a related half-elimination proof, not a direct
`firstTrue` instance.

**⏱️ Complexity.** **O(log n)** comparisons; each `pred` call is O(1) for value
search, or O(n) for feasibility checks (so binary search on the answer, abbreviated
**BS on the answer** below, is O(n log range)). Space **O(1)** iterative (O(log n) if
you write it recursively).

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

**🏭 Where this is actually used.** Every database index lookup is this loop in
disguise: a B-tree node stores its keys in sorted order, the engine halves within the
node and then descends to the child it lands on. `git bisect` runs the identical
template over commit history with "is the bug present in this build?" as the
predicate, finding the first bad commit in about `log₂(commits)` builds instead of
checking every one.

> 📖 **Go deeper:** [Binary search algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_algorithm) ·
> [Binary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Khan Academy · Binary search](https://www.khanacademy.org/computing/computer-science/algorithms/binary-search/a/binary-search)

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
// LC 704 = LeetCode problem 704; "LC" means LeetCode throughout this chapter.
// Classic exact search on a closed range.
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

**Exact-search trace** for `a = [1,3,5,7]`, `target = 5`:

| `[lo,hi]` | `mid` / value | why the range changes | invariant after the update |
|-----------|---------------|-----------------------|----------------------------|
| `[0,3]` | `1 / 3` | 3 is too small → `lo=2` | if 5 is present it is in `[2,3]` |
| `[2,3]` | `2 / 5` | exact match → return `2` | found, so the invariant discharges |

This differs from boundary search: exact search can return immediately on a match.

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

**Procedure and example.** Start with a known-false `lo` and known-true `hi`.
For `pred(i) = (i >= 3)`, use `lo=-1`, `hi=5`:

| `lo,hi` | `mid` | predicate | update | invariant after the update |
|---------|-------|-----------|--------|----------------------------|
| `-1,5` | 2 | false | `lo=2` | `pred(lo)` false, `pred(hi)` true, flip ∈ `(2,5)` |
| `2,5` | 3 | true | `hi=3` | same fact, flip ∈ `(2,3)` — bounds now adjacent |

Now the bounds are adjacent, so `hi=3` is the first true position. The extra
sentinels make the loop safe, but the caller must choose valid known-false and
known-true bounds.

### The ceiling-midpoint gotcha (finding the *last* true)

To find the **last** index where `pred` is true (`lo = mid` keeps `mid`, `hi = mid −
1` discards), you **must** bias `mid` **upward** or you loop forever:

```kotlin
// LAST index where pred is true (mirror of firstTrue).
// Preconditions: loIncl <= hiIncl, pred(loIncl) is true, and pred is true-then-false.
fun lastTrue(loIncl: Int, hiIncl: Int, pred: (Int) -> Boolean): Int {
    require(loIncl <= hiIncl) { "empty search range" }
    require(pred(loIncl)) { "the range contains no known true position" }
    var lo = loIncl; var hi = hiIncl
    while (lo < hi) {
        // Widen before subtracting: Int.MIN_VALUE..Int.MAX_VALUE must stay safe.
        val mid = (lo.toLong() + (hi.toLong() - lo.toLong() + 1L) / 2L).toInt()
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

This helper deliberately requires `pred(loIncl) == true`. Without a known true
position, an `Int` return value cannot distinguish "the last true index is
`loIncl`" from "no true index exists." If absence is legal in your problem,
check it before calling or return a nullable/sentinel result from a wrapper.

**Two-position check.** Let `lo=0`, `hi=1`, and both positions be true. The ceiling
midpoint is `1`, so `lo` becomes `1` and the loop ends with output `1`. A floor
midpoint would be `0`; assigning `lo=mid` would change nothing and loop forever.

```mermaid
flowchart TD
    A["branch sets lo = mid?"] -->|yes| B["use CEILING midpoint<br/>with widened Long arithmetic"]
    A -->|no, uses lo = mid+1| C["use FLOOR mid = lo + (hi-lo)/2"]
    B --> D["progress guaranteed"]
    C --> D
```

**🎤 How interviewers probe it.** *"Your loop hangs on two elements — why?"* → `lo =
mid` with a floor midpoint; fix with the ceiling. *"`<=` vs `<` — which and why?"* →
closed range needs `<=` and `mid±1`; converging needs `<` and `hi = mid`.

---

## Overflow-safe midpoint

**⚠️ `(lo + hi) / 2` can overflow.** **Overflow** is what happens when a result needs
more bits than its type has: the extra bits are simply discarded, so the value silently
wraps around instead of raising an error.

If `lo` and `hi` are large `Int`s, `lo + hi` exceeds `Int.MAX_VALUE` (~2.1×10⁹) and
**wraps negative**, making `mid` negative → out-of-bounds or wrong half. This is a real,
famous bug: it lived in the Java Development Kit's own `Arrays.binarySearch` for nine
years. Two safe forms:

```kotlin
// Both return the FLOOR midpoint of the closed range [lo, hi], for 0 <= lo <= hi.

// Subtract first: (hi - lo) always fits, then add the gap's half back onto lo.
fun midFloor(lo: Int, hi: Int): Int = lo + (hi - lo) / 2

// `ushr` is Kotlin's UNSIGNED RIGHT SHIFT (Java's >>>). An ordinary `shr` copies the
// sign bit down; `ushr` shifts a 0 into the top instead. So even when lo + hi has
// already wrapped negative, its 32 bits still hold the true sum read as unsigned, and
// shifting right by one halves that unsigned value — recovering the correct midpoint.
fun midFloorShift(lo: Int, hi: Int): Int = (lo + hi) ushr 1
```

**Overflow example.** With `lo = 2_000_000_000` and `hi = 2_100_000_000`,
`lo + hi` is larger than `Int.MAX_VALUE` and wraps. The safe formula computes
`2_000_000_000 + 100_000_000 / 2 = 2_050_000_000`.

**🧠 Why they're safe.** For normal non-negative array indices, `midFloor` avoids the
dangerous `lo + hi` sum entirely. `midFloorShift` lets the sum wrap but then reads those
same bits as unsigned, which is only valid for non-negative bounds. Use `midFloor` by
default because it is clearer. If the search can span almost the full signed `Int`
range, even `hi - lo` can overflow; widen to `Long` first:

```kotlin
// Safe even for lo near Int.MIN_VALUE and hi near Int.MAX_VALUE: the subtraction
// happens in 64-bit Long, where it cannot wrap, and only the result narrows back.
fun midFloorWide(lo: Int, hi: Int): Int =
    (lo.toLong() + (hi.toLong() - lo.toLong()) / 2L).toInt()
```

> Both compute the **floor**. For the ceiling (needed when a branch does `lo =
> mid`), widen first:
> `(lo.toLong() + (hi.toLong() - lo.toLong() + 1L) / 2L).toInt()`.
> The shorter `lo + (hi - lo + 1) / 2` is safe only when that subtraction and
> addition are already guaranteed to fit in `Int`.

**🎤 How interviewers probe it.** *"Any bug in `mid = (lo+hi)/2`?"* → overflow for
large bounds; the fix and *why*. This is a favourite one-line "do you know the
footgun?" check (Microsoft/Google).

---

## lowerBound / upperBound

### First `≥ x`, first `> x`, and count-of-x — all from `firstTrue`

**In one line.** `lowerBound(x)` = first index with `a[i] ≥ x`; `upperBound(x)` =
first index with `a[i] > x`; and `count(x) = upperBound − lowerBound` falls out for
free.

**🌍 Real-world analogy.** A filing cabinet of dated invoices. "Where does January's
first invoice sit?" is a lower bound; "where does January end?" is the upper bound of
the same month. You never count the January invoices one by one — you find the two
dividers and subtract their positions.

**🧠 Why it works.** In a sorted array both predicates are monotone:
`a[i] ≥ x` is `F…FT…T` and `a[i] > x` is `F…FT…T`. Feed each to `firstTrue`. Every
occurrence of `x` sits in `[lowerBound, upperBound)`, so their difference counts
them. This is exactly C++'s `lower_bound`/`upper_bound` and it's the cleanest way to
handle duplicates.

```kotlin
// firstTrue is the template from "The invariant-first framing" above, repeated in
// compact form so this block stands on its own.
private inline fun firstTrue(loIncl: Int, hiExcl: Int, pred: (Int) -> Boolean): Int {
    var lo = loIncl; var hi = hiExcl
    while (lo < hi) { val mid = lo + (hi - lo) / 2; if (pred(mid)) hi = mid else lo = mid + 1 }
    return lo
}

fun lowerBound(a: IntArray, x: Int): Int = firstTrue(0, a.size) { a[it] >= x }
fun upperBound(a: IntArray, x: Int): Int = firstTrue(0, a.size) { a[it] >  x }
fun countOf(a: IntArray, x: Int): Int = upperBound(a, x) - lowerBound(a, x)
```

**Numbered procedure.**

1. Use `a[i] >= x` to find where values first become large enough.
2. Use `a[i] > x` to find where values first become strictly larger.
3. If `lowerBound == a.size` or `a[lowerBound] != x`, the value is absent.
4. Otherwise, occurrences occupy `[lowerBound, upperBound)`, so their count is
   `upperBound - lowerBound`.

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
// Turn the built-in's encoded result into a plain insertion point.
fun insertionPointOf(a: IntArray, target: Int): Int {
    val idx = java.util.Arrays.binarySearch(a, target)  // >= 0 found, < 0 absent
    return if (idx >= 0) idx else -idx - 1              // absent: idx == -(insertionPoint) - 1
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
`< x` → `lowerBound == a.size` (a valid "not found" sentinel — don't index with it).
Relying on the built-in for the *first* duplicate.

**🎤 How interviewers probe it.**
- *"Find the first and last position of a target."* → lowerBound and upperBound − 1
  (LC 34, worked below).
- *"Kotlin's `binarySearch` returned −5 — what does that mean?"* → not found;
  insertion point is `4`.
- *"Ceiling of x in a sorted array?"* → `lowerBound(x)`; floor →
  `upperBound(x) − 1`. Avoid `lowerBound(x + 1)` because `x + 1` overflows at
  `Int.MAX_VALUE`.

**🏭 Where this is actually used.** Range queries in databases and time-series stores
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
| **Exact search** | Indices of a sorted collection | “Does `target` occur, and at which matching index?” | `< target → lo=mid+1`; `> target → hi=mid-1` | matching `mid`, else `-1` |
| **Boundary search** | Ordered positions or values whose predicate is `F…FT…T` | “Where does a property first or last become true?” | first true: `true → hi=mid`, `false → lo=mid+1` | the boundary; it may be an end position when no exact value exists |
| **Binary search on answer** | Numeric values that could be the answer | “What is the smallest value that works, or the largest valid value?” | check `mid`, then keep the side that can still contain the best answer | the best value, not an input index |

**Do not confuse them.**

- Exact search may return *any* duplicate; boundary search deliberately keeps a
  matching `mid` to find the first/last one.
- Boundary search can return `n` as a legal **sentinel** (a special end position);
  exact search normally returns `-1` when absent.
- Binary-search-on-answer does not require the input array itself to be sorted. It
  requires only that the yes/no check change in one direction over the value range.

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
    require(loAns <= hiAns) { "empty answer range" }
    require(feasible(hiAns)) { "no feasible answer in the supplied range" }
    var lo = loAns; var hi = hiAns          // range of POSSIBLE ANSWERS (values!)
    while (lo < hi) {
        val mid = (lo.toLong() + (hi.toLong() - lo.toLong()) / 2L).toInt()
        if (feasible(mid)) hi = mid          // mid works → maybe smaller works too
        else               lo = mid + 1      // mid too small/infeasible → go bigger
    }
    return lo
}
```

**Numbered procedure.**

1. Choose the smallest and largest possible answer values.
2. Write a yes/no check for one value and prove that its answer changes only once.
3. Test `mid`. If it works, keep it and search smaller values; otherwise discard it
   and search larger values.
4. Return the one value left.

**Small state example.** Find the smallest integer `x` with `x² >= 20`:

| `[lo,hi]` | `mid` | does `mid² >= 20`? | update | invariant after the update |
|-----------|-------|---------------------|--------|----------------------------|
| `[1,20]` | 10 | yes | `hi=10` | answer ∈ `[1,10]`, and `hi` is still feasible |
| `[1,10]` | 5 | yes | `hi=5` | answer ∈ `[1,5]`, `hi` still feasible |
| `[1,5]` | 3 | no | `lo=4` | answer ∈ `[4,5]`, 1–3 proven infeasible |
| `[4,5]` | 4 | no | `lo=5` | answer ∈ `[5,5]` — one value left |

Expected output: `5`. ✓

### Worked shapes of the same idea

**Koko Eating Bananas (LC 875)** — min eating speed to finish in `H` hours:

```kotlin
// minFeasible is the template just above, repeated so this block compiles on its own.
private fun minFeasible(loAns: Int, hiAns: Int, feasible: (Int) -> Boolean): Int {
    var lo = loAns; var hi = hiAns
    while (lo < hi) { val mid = lo + (hi - lo) / 2; if (feasible(mid)) hi = mid else lo = mid + 1 }
    return lo
}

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
For Split Array's “exactly `m`” wording, non-negative values let you split any
solution using fewer groups until it has exactly `m`, without increasing its
largest sum.

```kotlin
// Split Array Largest Sum (LC 410) == Capacity to Ship Packages (LC 1011)
fun splitArray(nums: IntArray, m: Int): Int {
    var lo = nums.maxOrNull()!!.toLong()     // a group must hold its largest element
    var hi = nums.sumOf { it.toLong() }      // one group = everything
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (groupsNeeded(nums, mid) <= m) hi = mid else lo = mid + 1
    }
    check(lo <= Int.MAX_VALUE) { "answer does not fit Int" }
    return lo.toInt()
}
private fun groupsNeeded(nums: IntArray, cap: Long): Int {
    var groups = 1; var cur = 0L
    for (x in nums) if (cur + x > cap) { groups++; cur = x.toLong() } else cur += x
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
- *"What are your lo and hi, and why?"* → tightest provable bounds on the answer.
- *"Complexity?"* → O(n log(range)); note the `log` is over the value range.
- *"Minimise the maximum vs maximise the minimum?"* → firstTrue vs lastTrue on the
  flipped predicate.

**🏭 Where this is actually used.** This is the everyday shape of capacity planning in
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
at each `mid` **one half is still fully sorted** — detect which, and you can decide
where the target (or the minimum) lives.

**🌍 Real-world analogy.** A ring of numbered seats in a theatre. The numbers still
ascend as you walk round, but wherever you happen to start you will pass exactly one
seam where the count drops back to 1. Standing anywhere, you can always see that one
side of you is climbing normally — that side is safe to reason about, the other side
contains the seam.

**🧠 Why it works.** Rotating a sorted array around a pivot gives `[larger-sorted-run
| smaller-sorted-run]`. For any `mid`, at least one of `[lo, mid]` or `[mid, hi]` is
a contiguous, un-rotated sorted run (you can tell by comparing endpoints). If the
target lies within the *sorted* half's range, continue there; otherwise it's in the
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

**Numbered procedure for target search.**

1. Check `a[mid]` for an exact match.
2. Compare `a[lo]` and `a[mid]` to find which half is fully sorted.
3. If the target value fits inside that sorted half's endpoint values, keep that
   half. Otherwise keep the other half.
4. Repeat until found or the range becomes empty.

**State trace** for `a = [4,5,6,7,0,1,2]`, `target = 0`:

| `[lo,hi]` | `mid` / value | sorted half and decision | invariant after the update |
|-----------|---------------|--------------------------|----------------------------|
| `[0,6]` | `3 / 7` | left `[4..7]` is sorted; 0 is not inside → `lo=4` | if 0 exists it is in `[4,6]` |
| `[4,6]` | `5 / 1` | left `[0..1]` is sorted; 0 is inside → `hi=4` | if 0 exists it is in `[4,4]` |
| `[4,4]` | `4 / 0` | found; return `4` | invariant discharges at the match |

Finding only the minimum uses the simpler `a[mid]` versus `a[hi]` rule and is
traced in [Worked problem 4](#-worked-4-find-minimum-in-rotated-sorted-array-).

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

**Duplicate state trace** for `[3,3,3,1,3]`:

| `lo,hi,mid` | comparison | safe change | invariant after the change |
|-------------|------------|-------------|---------------------------|
| `0,4,2` | `a[mid] == a[hi] == 3` | cannot choose a half → `hi=3` | min ∈ `[0,3]`; dropping one copy of a tied value cannot drop the only minimum |
| `0,3,1` | `3 > 1` | minimum is right of `mid` → `lo=2` | min ∈ `[2,3]` |
| `2,3,2` | `3 > 1` | `lo=3`; return `1` | min ∈ `[3,3]` — one index left |

The first step removes only one position. Repeating that tie on an all-equal array
causes the O(n) worst case.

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

**🏭 Where this is actually used.** Fixed-size ring buffers — the circular logs that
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

**🌍 Real-world analogy.** A seating plan where prices rise left-to-right along every
row and rise front-to-back down every column. Stand at the top-right seat: it is the
dearest in its row and the cheapest in its column. Too expensive? The whole column
behind it is worse — step left. Too cheap? The whole row to its left is worse — step
back. Each step retires an entire row or column.

**🧠 Why the flattened binary search works (LC 74).** If each row's first element
exceeds the previous row's last, the matrix read row-by-row is one sorted sequence of
length `m·n`. Index `k` maps to cell `(k / cols, k % cols)` — the exact
[row-major conversion](04-arrays-and-strings.md#row-major-indexing--index--r-c). So
run the ordinary template over `[0, m·n)`.

```kotlin
// Search a 2D Matrix (LC 74): fully sorted → treat as one sorted array.
fun searchMatrix(m: Array<IntArray>, target: Int): Boolean {
    if (m.isEmpty() || m[0].isEmpty()) return false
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

**Flattened-search procedure.**

1. Confirm the matrix is globally sorted in row-major order: each row starts after
   the previous row ends.
2. Binary-search flat indices `0..rows*cols-1`.
3. Convert a flat index with `row = mid / cols` and `col = mid % cols`.
4. Compare that cell with the target exactly as in a normal sorted array.

**State trace** for `[[1,3,5],[7,9,11]]`, target `9`:

| flat `[lo,hi]` | `mid` | cell / value | action | invariant after the action |
|----------------|-------|--------------|--------|---------------------------|
| `[0,5]` | 2 | `(0,2) / 5` | too small → `lo=3` | if 9 exists its flat index ∈ `[3,5]` |
| `[3,5]` | 4 | `(1,1) / 9` | found → `true` | invariant discharges at the match ✓ |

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

The staircase procedure is: compare at the top-right, move left when too large,
move down when too small, and stop when found or outside the matrix. Its full state
trace is in [Worked problem 5](#-worked-5-search-a-2d-matrix-ii-).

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

**🏭 Where this is actually used.** Any store that keeps data on a two-key grid —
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

**Numbered procedure.**

1. Make `A` the smaller array so every tested cut in `A` gives a valid cut range in
   `B`.
2. Choose `i`, the number taken from `A`'s left side. Set `j = half - i`.
3. Read the four values beside the cuts, using `-∞` or `+∞` when one side is empty.
4. If both cross-checks hold, compute the median. If `aLeft > bRight`, move `i`
   left; otherwise move `i` right.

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
                   else (maxOf(aLeft, bLeft).toLong() + minOf(aRight, bRight).toLong()) / 2.0
        } else if (aLeft > bRight) hi = i - 1     // took too many from A
        else                       lo = i + 1     // took too few from A
    }
    error("sorted input must have a valid partition")
}
```

**Dry run** on inputs `[1,3]` and `[2]`: the initial guard swaps them, so
`A=[2]`, `B=[1,3]`, `m=1`, `n=2`, and `half=2`. The invariant `i + j = half` holds on
every row, so the left side always has exactly two of the three values.

| i | j=2−i | A side `(aLeft, aRight)` | B side `(bLeft, bRight)` | decision |
|---|-------|--------------------------|--------------------------|----------|
| 0 | 2 | `(−∞, 2)` | `(3, +∞)` | `bLeft > aRight` → move `i` right |
| 1 | 1 | `(2, +∞)` | `(1, 3)` | both cross-conditions hold |

Odd total → median = `max(aLeft, bLeft) = max(2, 1) = 2`. ✓

**⏱️ Complexity.** **O(log(min(m, n)))** time (binary search over the smaller array),
**O(1)** space. Merging would be O(m + n) — the required logarithmic improvement is
the whole point.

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

**🏭 Where this is actually used.** Distributed query engines need percentiles across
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
`hi − lo < ε`**. Here epsilon (`ε`) is the allowed error, and **convergence** means
the interval shrinking towards a single point. Fixed iterations is usually safer.

**🧠 Why fixed iterations wins.** Floating-point can't represent most reals exactly,
so a `while (hi - lo > eps)` loop can **stall** — the interval stops shrinking below
machine precision, so convergence never completes and the loop spins forever. A
**fixed count** sidesteps this: each iteration halves the mathematical range
regardless.

A `Double` keeps only about 15–16 decimal digits, so useful precision stops near that
limit even if the formula suggests more. For a modest, already-normalised interval,
80–100 iterations reaches useful `Double` precision. The initial interval below can
span nearly the full finite `Double` exponent range, so it deliberately uses 600.

```kotlin
// Square root as a real number, via binary search on the answer.
fun sqrt(x: Double): Double {
    require(x.isFinite() && x >= 0.0) { "square root needs a finite x >= 0" }
    if (x == 0.0) return 0.0
    var lo = 0.0; var hi = maxOf(x, 1.0)          // for x<1, root is in [x, 1]
    repeat(600) {                                  // handles very large and very tiny finite x
        val mid = (lo + hi) / 2
        if (mid * mid < x) lo = mid else hi = mid  // feasible predicate: mid² ≥ x
    }
    return lo
}

// Integer Sqrt(x) (LC 69): floor of the real square root, overflow-safe.
fun mySqrt(x: Int): Int {
    require(x >= 0) { "square root needs x >= 0" }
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

**Numbered procedure for a real-valued answer.**

1. Choose an interval known to contain the answer.
2. Repeat a fixed number of times: compute `mid` and decide which half still
   contains the answer.
3. Keep the side required by the problem, then return `lo`, `hi`, or their average.

**State trace** for `sqrt(2)` with interval `[0,2]`. The invariant is
`lo² < 2 ≤ hi²`, so the true root is trapped in the kept interval on every row:

| iteration | `mid` | `mid²` | interval kept | invariant `lo² < 2 ≤ hi²` |
|-----------|-------|--------|---------------|---------------------------|
| 1 | 1.0 | 1.0 | `[1.0,2.0]` | `1 < 2 ≤ 4` ✓ |
| 2 | 1.5 | 2.25 | `[1.0,1.5]` | `1 < 2 ≤ 2.25` ✓ |
| 3 | 1.25 | 1.5625 | `[1.25,1.5]` | `1.5625 < 2 ≤ 2.25` ✓ |
| 4 | 1.375 | 1.890625 | `[1.375,1.5]` | `1.890625 < 2 ≤ 2.25` ✓ |

Continuing the same halving approaches `1.414213...`; with ordinary output
tolerance, the expected result is approximately `1.414214`.

**⏱️ Complexity.** `O(iterations)` = O(1) for a fixed count, or `O(log((hi−lo)/ε))`
for the epsilon form. Space O(1).

**🎯 How to recognise it.** "sqrt / nth-root", "answer is a real number", "within
`10⁻⁶`", "minimise the maximum **distance**" (LC 774 — floating BS-on-answer).

**🐛 Bugs & edge cases.** For `x < 1`, the root is **larger** than `x` (set `hi =
max(x, 1)`). Integer sqrt: `mid * mid` overflows `Int` → use `Long`. Epsilon too
small for `double` precision → prefer fixed iterations. Return `lo`, `hi`, or their
average depending on the required side.

**🎤 How interviewers probe it.** *"Why not loop until `hi−lo < 1e-9`?"* →
floating-point arithmetic can stall; fixed iterations is robust. *"How many
iterations for 1e-6?"* → ~`log2(range / 1e-6)`, ~50 is plenty.

**🏭 Where this is actually used.** Numerical libraries bracket a root this way before
handing off to a faster method, and physics/graphics engines bisect a collision time
inside a frame — "were the objects already overlapping at time *t*?" is a monotone
predicate on a real interval.

> 📖 **Go deeper:** [Binary search on real numbers (CP-Algorithms)](https://cp-algorithms.com/num_methods/binary_search.html) ·
> [Ternary search (CP-Algorithms)](https://cp-algorithms.com/num_methods/ternary_search.html)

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

Ordered easy → hard. ⭐ = must-do. Six problems are worked end to end; the rest are
drill cards that explain the idea without handing you the code.

> Before reading any solution below, write its four-line contract yourself: what you
> are given, what you must return, the brute force, and the target complexity. Then
> compare.

### 🧩 Worked: 1. Find First and Last Position of Element in Sorted Array ⭐

🔗 **[LeetCode 34 · Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/)** — *Medium*

**Medium** — the definitive lowerBound/upperBound exercise.

**Paraphrased statement.** In a sorted array with duplicates, return the first and
last indices of `target`, or `[-1, -1]` when it is absent.

**🌍 In the real world** this is "which rows of a sorted log fall inside this one
minute?" — you want the block's two ends, not one arbitrary row inside it.

**Expected output.** For `[5,7,7,8,8,10]` and target `8`, return `[3,4]`; for target
`6`, return `[-1,-1]`.

**Clues from the question.** "Sorted", "first and last occurrence", "duplicates",
and an O(log n) target → use two boundary searches. A normal exact search may stop
at any copy of the target.

**Brute force.** Linear scan for both ends → **O(n)** (defeats the sorted structure).

**Key insight.** `first = lowerBound(target)` (first index `≥ target`); `last =
upperBound(target) − 1` (one before the first index `> target`). Both are `firstTrue`
with a different predicate.

**Alternatives and trade-offs.** A linear scan is O(n). Finding one target and then
walking left and right is also O(n) when many values are equal. You can find one
target and binary-search both sides, but lower and upper bound use one clear helper
and handle missing targets directly.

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

**Correctness invariant.** In each `firstTrue` call, every index before `lo` is
known false and every real index at or after `hi` is known true. `nums.size` acts
as a special end position. The loop returns where false changes to true. The next
check tells us whether that position holds the target or is only an insertion point.

**Kotlin/state walkthrough.**
1. Find the first index whose value is at least `target`.
2. Guard `lo == size` before indexing and reject when that insertion value is not
   the target.
3. Find the first value greater than `target`; subtract one to obtain the last
   target index.

**Dry run** on `[5,7,7,8,8,10]`, `target = 8`:

| search | `[lo,hi)` | mid / value | predicate | update |
|--------|-----------|-------------|-----------|--------|
| lower | `[0,6)` | 3 / 8 | `≥8` true | `hi=3` |
| lower | `[0,3)` | 1 / 7 | false | `lo=2` |
| lower | `[2,3)` | 2 / 7 | false | `lo=3` |
| upper | `[0,6)` | 3 / 8 | `>8` false | `lo=4` |
| upper | `[4,6)` | 5 / 10 | true | `hi=5` |
| upper | `[4,5)` | 4 / 8 | false | `lo=5` |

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

🔗 **[LeetCode 875 · Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/)** — *Medium*

**Medium** — the gateway "binary search on the answer" problem.

**Paraphrased statement.** Given positive banana-pile sizes and `H` hours, find the
smallest positive integer speed `k` that finishes every pile within the deadline;
only one pile can be worked on during an hour.

**🌍 In the real world** this is provisioning a worker pool: what is the slowest
(cheapest) throughput that still clears the whole backlog before the deadline?

**Expected output.** For piles `[3,6,7,11]` and `h = 8`, return `4`.

**Clues from the question.** "Minimum speed/rate", integer speed, deadline,
non-empty piles, and guaranteed feasibility (`h ≥ piles.size`) → search the speed
values. Once a speed is fast enough, every faster speed is also fast enough.

**Brute force.** Try `k = 1, 2, 3, …` until one works → **O(maxPile · n)**.

**Key insight.** Call a speed **feasible** when it finishes on time.
`feasible(k) = hoursNeeded(k) ≤ H` is monotone: faster eating never needs more
hours. Binary-search `k ∈ [1, max(piles)]` for the first feasible speed.

**Alternatives and trade-offs.** Trying every speed is O(n·maxPile). Sorting piles
does not reveal the answer because every pile contributes a ceiling division.
Binary search wins because a speed check is O(n) and the answer range is ordered by
feasibility.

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

**Correctness invariant.** Every speed below `lo` is too slow. `hi` is fast enough.
The smallest valid speed stays inside `[lo,hi]`. If `mid` works, keep it because it
might be the answer. If it fails, remove it and every slower speed.

**Kotlin/state walkthrough.**
1. Bound the speed by `1` and the largest pile.
2. Sum `ceil(p/k)` as `(p + k - 1L) / k`, using `Long` for the total hours.
3. When `mid` works, keep it with `hi = mid` because it may be the smallest valid
   speed.

**Dry run** on `piles = [3,6,7,11]`, `h = 8`, range `[1, 11]`:

| k (mid) | hoursNeeded | ≤ 8? | move | invariant after the move |
|---------|-------------|------|------|--------------------------|
| 6 | 1+1+2+2 = 6 | yes | hi = 6 | answer ∈ `[1,6]`, `hi` still feasible |
| 3 | 1+2+3+4 = 10 | no | lo = 4 | answer ∈ `[4,6]`, speeds 1–3 too slow |
| 5 | 1+2+2+3 = 8 | yes | hi = 5 | answer ∈ `[4,5]` |
| 4 | 1+2+2+3 = 8 | yes | hi = 4 | answer ∈ `[4,4]` — one speed left |

Converges to **4**. ✓

**Complexity.** O(n log(maxPile)) time, O(1) space. **Why:** monotone feasibility
lets binary search find the threshold; each check is O(n).

**Variants.**
- **Minimum days to make m bouquets (LC 1482)** — the guessed value is a *day*
  instead of a speed; waiting longer only opens more flowers, so feasibility is
  monotone in exactly the same way.
- **Smallest divisor given a threshold (LC 1283)** — identical arithmetic, since the
  sum of `ceil(nums[i] / d)` shrinks as `d` grows.
- **Any "minimum rate to hit a deadline"** — the deadline is the constant, the rate
  is the searched value, and "faster never hurts" is the monotonicity argument.

---

### 🧩 Worked: 3. Split Array Largest Sum ⭐

🔗 **[LeetCode 410 · Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/)** — *Hard*

**Hard** — "minimise the maximum", the canonical BS-on-answer shape (identical to
Capacity to Ship Packages, LC 1011).

**Paraphrased statement.** Partition a non-negative array into exactly `m`
non-empty contiguous groups so that the largest group sum is as small as possible.

**🌍 In the real world** this is balancing a pipeline across `m` machines when the
tasks must stay in order: the run time is set by the busiest machine, so you minimise
that maximum.

**Expected output.** For `[7,2,5,10,8]` and `m = 2`, return `18`.

**Clues from the question.** "**Minimise the maximum**", contiguous groups,
non-negative values, and a fixed group count → guess a maximum allowed group sum,
called `cap`, and count how many groups that cap needs.

**Brute force.** Dynamic programming over all split positions takes O(n²·m);
another option is to try every possible maximum sum one by one.

**Key insight.** Call a cap **feasible** when it needs at most `m` groups.
`feasible(cap) = (groups needed with each ≤ cap) ≤ m` is monotone: a larger cap
never needs more groups. Search `cap ∈ [max(nums), sum(nums)]` for the first cap
that works. Because values are non-negative and `m ≤ n`, any solution with fewer
than `m` groups can be split further without increasing its largest sum.

**Alternatives and trade-offs.** Dynamic programming can handle harder versions,
such as negative values or extra group costs, but takes about O(n²m). Trying every
possible cap can take time proportional to the total sum, which may be huge. The
greedy check—put as much as possible into each group—plus binary search takes
O(n log(sum-max)). It works because this greedy filling uses the fewest groups for
one cap.

```kotlin
fun splitArray(nums: IntArray, m: Int): Int {
    var lo = nums.maxOrNull()!!.toLong()
    var hi = nums.sumOf { it.toLong() }
    while (lo < hi) {
        val mid = lo + (hi - lo) / 2
        if (groupsNeeded(nums, mid) <= m) hi = mid else lo = mid + 1
    }
    check(lo <= Int.MAX_VALUE) { "answer does not fit Int" }
    return lo.toInt()
}
private fun groupsNeeded(nums: IntArray, cap: Long): Int {
    var groups = 1; var cur = 0L
    for (x in nums) if (cur + x > cap) { groups++; cur = x.toLong() } else cur += x
    return groups
}
```

**Correctness invariant.** The best cap always stays inside `[lo,hi]`, and `hi`
always works. During `groupsNeeded`, `cur` is the sum of the current group.
`groups` is the smallest number of groups needed for the items processed so far,
because a new group starts only when the current one cannot accept `x`.

**Kotlin/state walkthrough.**
1. The smallest possible cap is the largest element. The largest useful cap is the
   total sum. Store both as `Long` to avoid overflow.
2. Scan left to right. If `cur + x` fits, add `x` to `cur`. Otherwise increase
   `groups` and start a new group with `cur = x`.
3. If at most `m` groups are needed, keep the cap as a possible answer; otherwise
   discard it and every smaller cap.

**Dry run** on `nums = [7,2,5,10,8]`, `m = 2`, range `[10, 32]`:

| cap (mid) | groups needed | ≤ 2? | move | invariant after the move |
|-----------|---------------|------|------|--------------------------|
| 21 | [7,2,5],[10,8] = 2 | yes | hi = 21 | answer ∈ `[10,21]`, `hi` still feasible |
| 15 | [7,2,5],[10],[8] = 3 | no | lo = 16 | answer ∈ `[16,21]`, caps ≤ 15 need > 2 groups |
| 18 | [7,2,5],[10,8] = 2 | yes | hi = 18 | answer ∈ `[16,18]` |
| 17 | [7,2,5],[10],[8] = 3 | no | lo = 18 | answer ∈ `[18,18]` — one cap left |

Answer **18** (`[7,2,5]=14`, `[10,8]=18`). ✓

**Complexity.** O(n log(sum)) time, O(1) space. **Why:** monotone feasibility;
`groupsNeeded` is a greedy O(n) check. ⚠️ Use `Long` for `hi`/sums if constraints are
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

🔗 **[LeetCode 153 · Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/)** — *Medium*

**Medium** — rotated-array reasoning distilled to its cleanest form.

**Paraphrased statement.** A non-empty ascending array of distinct values was
rotated at an unknown pivot; return its minimum value.

**🌍 In the real world** this is finding where a circular log buffer wrapped, so you
can read its records back in true chronological order.

**Expected output.** For `[4,5,6,7,0,1,2]`, return `0`.

**Clues from the question.** "Rotated sorted array", distinct values, and
"minimum/pivot" → compare the middle value with the right value. This tells us
whether the drop from large values to small values is to the right of `mid`.

**Brute force.** Linear scan → **O(n)**.

**Key insight.** Compare `a[mid]` to `a[hi]`: if `a[mid] > a[hi]`, the array
"wraps" between `mid` and `hi`, so the minimum is **right** of `mid`; otherwise it's
`mid` or **left**. Converge with `firstTrue`-style updates.

**Alternatives and trade-offs.** A linear scan is O(n). Looking for the first
adjacent drop is also O(n) unless we can remove half the range. Comparing with
`a[lo]` can work, but an already sorted range needs another case. Comparing with
`a[hi]` uses the same rule every time.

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

**Correctness invariant.** The minimum's index always stays inside `[lo,hi]`. If
`a[mid] > a[hi]`, `mid` is in the larger-value part, so the minimum must be to its
right. Otherwise `mid` is in the smaller-value part and may itself be the minimum,
so keep it with `hi = mid`.

**Kotlin/state walkthrough.**
1. Choose the middle of the remaining index range.
2. Discard `mid` and everything left of it only when `a[mid] > a[hi]`.
3. Otherwise keep `mid`. When `lo == hi`, only one possible minimum remains.

**Dry run** on `[4,5,6,7,0,1,2]`:

| `[lo,hi]` | mid | a[mid] vs a[hi] | move | invariant after the move |
|-----------|-----|-----------------|------|--------------------------|
| `[0,6]` | 3 | 7 > 2 | lo = 4 | min index ∈ `[4,6]` — `mid` is above the seam |
| `[4,6]` | 5 | 1 < 2 | hi = 5 | min index ∈ `[4,5]` — `mid` may itself be the min |
| `[4,5]` | 4 | 0 < 1 | hi = 4 | min index ∈ `[4,4]` — one index left |

lo == hi == 4 → `a[4] = 0`. ✓

**Complexity.** O(log n) / O(1). **Why:** each comparison with `a[hi]` provably
locates the wrap side.

**Variants.**
- **With duplicates (LC 154)** — `a[mid] == a[hi]` no longer says which side holds
  the seam, so the only safe move is `hi--`, dropping one tied copy; on an all-equal
  array that happens `n` times, giving the O(n) worst case.
- **Search a value in a rotated array (LC 33)** — instead of hunting the seam you
  ask which half is clean, then whether the target's value falls inside that half's
  endpoints.
- **Rotation count** — no new code: the array was rotated by exactly the index of the
  minimum, so `findMin`'s `lo` is the answer.

---

### 🧩 Worked: 5. Search a 2D Matrix II ⭐

🔗 **[LeetCode 240 · Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/)** — *Medium*

**Medium** — the staircase; a different search-space shape.

**Paraphrased statement.** In a non-decreasing matrix where every row and every
column is sorted, report whether a target value appears.

**🌍 In the real world** this is a price or availability grid that rises along both
axes — look up one cell and a whole row or column is ruled out.

**Expected output.** In
`[[1,4,7,11],[2,5,8,12],[3,6,9,16]]`, target `5` returns `true`; target `10`
returns `false`.

**Clues from the question.** "Rows sorted **and** columns sorted" but no promise
that every row starts after the previous row ends → use a staircase from a corner.
Treating the matrix as one sorted array would be wrong.

**Brute force.** Scan all cells → **O(m·n)**. Binary-search each row → O(m log n).

**Key insight.** From the **top-right** corner, each cell is the max of its row and
min of its column, so one comparison eliminates a whole row or column → **O(m + n)**.

**Alternatives and trade-offs.** Scanning every cell is O(mn). Binary-searching
each row is O(m log n) and can win on very wide, few-row matrices, but staircase is
simple and O(m+n). Flattened O(log mn) search is illegal because row-major order is
not globally sorted under these guarantees.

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

**Correctness invariant.** If the target still exists, it is inside rows `r..last`
and columns `0..c`. At `(r,c)`, a value that is too large removes the whole current
column. A value that is too small removes the whole current row.

**Kotlin/state walkthrough.**
1. Handle an empty matrix, then start at the top-right. From this corner, each
   comparison gives one safe direction.
2. Compare once: move left for a value that is too large, down for one that is too
   small.
3. Return false only after the remaining submatrix has no rows or columns left.

**Dry run** on target `5` in `[[1,4,7,11],[2,5,8,12],[3,6,9,16]]`, start `(0,3)=11`:

| (r,c) | value | vs 5 | move | invariant after the move |
|-------|-------|------|------|--------------------------|
| (0,3) | 11 | > | c-- | if 5 exists it is in rows `0..2`, cols `0..2` |
| (0,2) | 7 | > | c-- | 5 ∈ rows `0..2`, cols `0..1` |
| (0,1) | 4 | < | r++ | 5 ∈ rows `1..2`, cols `0..1` |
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

🔗 **[LeetCode 4 · Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/)** — *Hard*

**Hard** — the partition-binary-search capstone. See the
[full derivation](#median-of-two-sorted-arrays); condensed here.

**Paraphrased statement.** Return the median of two individually sorted arrays
without fully merging them, meeting **O(log(min(m,n)))** time; at least one array is
non-empty.

**🌍 In the real world** this is reading a median latency across two sorted shards
without shipping either shard over the network.

**Expected output.** For `[1,3]` and `[2]`, return `2.0`; for `[1,2]` and `[3,4]`,
return `2.5`.

**Brute force.** Merge and index the middle → **O(m + n)** time/space; the log
requirement rules it out.

**Clues from the question.** Two sorted arrays, a median or k-th value, and a
logarithmic time requirement → search how many values to take from the smaller
array's left side. We are searching a split position, not a target value.

**Key insight.** Binary-search a cut `i` in the **smaller** array; `j = half − i` is
forced. The cut is correct when `A[i-1] ≤ B[j]` **and** `B[j-1] ≤ A[i]` (left ≤
right); read the median off the four boundary values.

**Alternatives and trade-offs.** A full merge is easiest and takes O(m+n) time and
space. A two-pointer partial merge can use O(1) extra space, but still takes linear
time. Repeatedly removing part of one array can also be logarithmic, but needs more
cases. Searching a split position meets the required time with one main rule.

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
                   else (maxOf(aL, bL).toLong() + minOf(aR, bR).toLong()) / 2.0
        else if (aL > bR) hi = i - 1 else lo = i + 1
    }
    error("sorted input must have a valid partition")
}
```

**Correctness invariant.** `i + j = half`, so the combined left side always has the
right number of values. A split is valid when `aL <= bR` and `bL <= aR`. These two
checks mean every value on the left is no larger than every value on the right.
The values beside the split therefore determine the median.

**Kotlin/state walkthrough.**
1. Swap recursively so `nums1` is the smaller array; this keeps the searched cut
   compact and `j` valid.
2. Compute `j`, then compute the four values beside the two split points. Use
   `-∞` or `+∞` when a side is empty.
3. Move left if too many `nums1` values were taken, right if too few; at a valid
   cut, return the largest left value or the average of the two middle boundaries.

**Dry run** on `A=[1,3]`, `B=[2]`: the function swaps them, so `A=[2]`, `B=[1,3]`,
`half=2`. The invariant `i + j == half` holds on every row.

| `lo..hi` | `i` / `j` | `(aL, aR)` | `(bL, bR)` | decision |
|-----------|-----------|------------|------------|----------|
| `0..1` | 0 / 2 | `(-∞, 2)` | `(3, +∞)` | `bL > aR` → `lo = 1` |
| `1..1` | 1 / 1 | `(2, +∞)` | `(1, 3)` | valid split |

The total length is odd, so return `max(2,1) = 2.0`. ✓

**Complexity.** O(log(min(m, n))) time, O(1) space. **Why:** a valid split has the
correct number of values on the left, and every left value is no larger than every
right value. Binary search finds that split in the smaller array.

**Variants.**
- **K-th smallest across two sorted arrays** — replace `half` with `k`; the same
  cross-conditions hold, and the answer is `max(aL, bL)` once the split is valid.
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
- **Approach.** Sorting makes the comparison `a[mid] < target` monotone: it is true
  for a prefix of the array and false afterwards, so one look at `mid` proves a whole
  half cannot hold the target. Use the **closed** shape `while (lo <= hi)` with
  `lo = mid + 1` / `hi = mid - 1`, returning `mid` the moment values match. Because
  both branches step *past* `mid`, the range always shrinks and the loop ends.
- **Complexity.** O(log n) time, O(1) space.

#### [35 · Search Insert Position](https://leetcode.com/problems/search-insert-position/) ⭐ — Easy

- **What it asks.** Given a sorted array of distinct integers and a `target`, return
  the index of `target`, or the index where it should be inserted to keep the array
  sorted.
- **Signal.** "Index where it would go" — a position is wanted even when nothing
  matches.
- **Approach.** The predicate `a[i] >= target` is monotone on a sorted array: once a
  value is big enough, every later value is too. Its first true position is exactly
  the insertion point, and it coincides with the index of `target` when `target` is
  present — so this is `lowerBound` with **no** post-check, returning the **first
  true** boundary. When every element is smaller the loop returns `n`, which is the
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
  and return the **first true**: if `mid` is bad keep it (`hi = mid`) because it may
  be the earliest, otherwise discard it and everything before it (`lo = mid + 1`).
  This is `git bisect` in miniature.
- **Complexity.** O(log n) calls, O(1) space.
- **Watch out.** `n` can be near `Int.MAX_VALUE`, so `(lo + hi) / 2` overflows —
  use `lo + (hi - lo) / 2`.

#### [34 · Find First and Last Position](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) ⭐ — Medium

- **What it asks.** In a sorted array that may repeat values, return the first and
  last index of `target`, or `[-1, -1]`.
- **Signal.** "Range of a value" with duplicates present.
- **Approach.** Worked in full [above](#-worked-1-find-first-and-last-position-of-element-in-sorted-array-).
  Two monotone predicates, `a[i] >= target` and `a[i] > target`, give the first and
  last boundary; the answer is `[lowerBound, upperBound - 1]` after checking that the
  lower bound really lands on `target`.
- **Complexity.** O(log n) time, O(1) space.

#### [153 · Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) ⭐ — Medium

- **What it asks.** A sorted array of distinct values was cut at an unknown pivot and
  its two pieces swapped; return the smallest value.
- **Signal.** "Rotated sorted array" plus "minimum" or "pivot".
- **Approach.** Worked in full [above](#-worked-4-find-minimum-in-rotated-sorted-array-).
  The predicate is `a[i] <= a[hi]` — true exactly on the second (smaller) run and
  false on the first, so it is monotone over the current range. Return the **first
  true**, which is the seam itself.
- **Complexity.** O(log n) time, O(1) space.

#### [33 · Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) ⭐ — Medium

- **What it asks.** In a rotated sorted array of distinct values, return the index of
  `target`, or `-1`.
- **Signal.** "Rotated" plus "find this value" plus an O(log n) requirement.
- **Approach.** The array as a whole is not monotone, but *locally* it always is:
  comparing `a[lo]` with `a[mid]` tells you which of the two halves contains no seam
  and is therefore genuinely sorted. Inside that clean half an ordinary range test —
  is `target` between its two endpoint values? — decides whether to keep it or the
  other half. Each step still discards half, so the O(log n) guarantee survives; the
  returned value is a matching index, not a boundary. Use `<=` in `a[lo] <= a[mid]`
  so a two-element half is handled.
- **Complexity.** O(log n) time, O(1) space.

#### [162 · Find Peak Element](https://leetcode.com/problems/find-peak-element/) — Medium

- **What it asks.** Given an array where no two neighbours are equal, return the
  index of *any* element strictly greater than both of its neighbours; treat the
  outside of the array as `-∞`.
- **Signal.** "Any peak", "neighbours", and an O(log n) requirement on **unsorted**
  input — a hint that the usual monotone framing is not what is being used.
- **Approach.** This one is *not* a monotone predicate, which is why it feels
  different. The argument is instead about slopes: if `a[mid] < a[mid + 1]` the array
  is rising at `mid`, and since the far end falls off to `-∞`, a peak must exist
  somewhere to the right — so `lo = mid + 1` is safe. Otherwise the array is falling
  at `mid`, and by the same reasoning a peak lies at `mid` or to its left, so
  `hi = mid`. Every step halves the range while keeping "this range contains a peak"
  true, and the surviving single index is one.
- **Complexity.** O(log n) time, O(1) space.

#### [74 · Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) ⭐ — Medium

- **What it asks.** In a matrix whose rows are sorted and where each row's first
  value exceeds the previous row's last, report whether `target` is present.
- **Signal.** The extra guarantee that rows join up end-to-end.
- **Approach.** That guarantee means the matrix read row by row is *one* sorted
  sequence of length `m·n`, so the ordinary sorted-array predicate is monotone over
  flat indices `0 until m*n`. Binary search those indices and convert each one back
  with `row = mid / cols`, `col = mid % cols`. Returning a boolean means either loop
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
  is `hoursNeeded(k) <= h`, monotone because eating faster can never need more hours;
  binary search `k` in `[1, max(piles)]` and return the **first feasible** speed.
- **Complexity.** O(n log maxPile) time, O(1) space.

#### 1011 · Capacity To Ship Packages Within D Days ⭐ — Medium

- **What it asks.** Packages must ship in the given order; return the smallest daily
  ship capacity that gets them all away within `days` days.
- **Signal.** "Least capacity to finish in D days" — again a minimum threshold.
- **Approach.** Identical to Split Array Largest Sum below, with "day" for "group".
  Feasibility is "greedily filling each day up to `cap` needs at most `days` days",
  monotone because a bigger capacity can only merge days, never split them. The
  answer range is `[max(weights), sum(weights)]`: no day can hold less than the
  heaviest single package, and one day can hold everything. Return the **first
  feasible** capacity.
- **Complexity.** O(n log sum) time, O(1) space.

#### [410 · Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) ⭐ — Hard

- **What it asks.** Split a non-negative array into `m` contiguous groups so that the
  largest group sum is as small as possible; return that sum.
- **Signal.** "**Minimise the maximum**" — the loudest binary-search-on-answer cue.
- **Approach.** Worked in full [above](#-worked-3-split-array-largest-sum-).
  Feasibility is "a greedy left-to-right fill with cap `cap` uses at most `m`
  groups", monotone because raising the cap never forces an extra group. Return the
  **first feasible** cap over `[max(nums), sum(nums)]`.
- **Complexity.** O(n log sum) time, O(1) space.

#### 154 · Find Minimum in Rotated Sorted Array II — Hard

- **What it asks.** Same as LC 153, but values may repeat; return the minimum.
- **Signal.** "Rotated **with duplicates**".
- **Approach.** The halving proof rests on `a[mid]` versus `a[hi]` telling you which
  side holds the seam. When they are *equal* it tells you nothing — `[3,3,3,1,3]` and
  `[3,1,3,3,3]` look identical at those two positions — so the predicate is no longer
  monotone in a usable way. The only provably safe move is `hi--`, which discards one
  copy of a tied value and cannot remove the unique minimum. That costs the halving
  guarantee: an all-equal array degrades to **O(n)**.
- **Complexity.** O(log n) average, O(n) worst case; O(1) space.

#### [4 · Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) ⭐ — Hard

- **What it asks.** Return the median of two sorted arrays in O(log(min(m,n))) time.
- **Signal.** "Median", "two sorted arrays", and an explicit logarithmic bound.
- **Approach.** Worked in full [above](#-worked-6-median-of-two-sorted-arrays-).
  Binary search the cut position `i` in the smaller array; `j` is forced by
  `i + j = half`. The predicate "did I take too many from `A`?" is monotone in `i`,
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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) | [README](README.md) | [08 · Sorting & Intervals](08-sorting-and-intervals.md) |
