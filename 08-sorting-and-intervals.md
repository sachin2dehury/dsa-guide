# 08 · Sorting & Intervals

> **Sorting is the single highest-leverage preprocessing step in interviews.** Once
> data is ordered, search often becomes a linear scan. Learn how sorting establishes
> order, then use it for selection, custom comparisons and interval scans.

> 🧠 **Reframe:** Do not treat sorting as a boilerplate textbook warmup — treat it as a **locality builder**. By paying `O(n log n)` up front to enforce `numbers[i] <= numbers[i+1]`, you collapse global "compare everything to everything" `O(n²)` searches into local `O(n)` neighbour checks, converging pointers ([ch.06](06-two-pointers-and-sliding-window.md)), and `O(log n)` binary searches ([ch.07](07-binary-search.md)).

**In this chapter:**
[Question decoding](#-question-decoding--should-i-sort-count-partition-or-sweep) ·
[Why sort first](#-why-sorting-is-the-1-preprocessing-step) ·
[The Ω(n log n) lower bound](#-the-comparison-sort-lower-bound) ·
[Comparison sorts](#-the-comparison-sorts) ·
[Insertion sort](#insertion-sort) · [Merge sort](#merge-sort) ·
[Quicksort](#quicksort) ·
[Heapsort](#heapsort) ·
[Counting / radix / bucket](#-the-linear-time-family) ·
[Quickselect](#-quickselect--the-k-th-order-statistic-in-on) ·
[Stability & Java Virtual Machine (JVM) sorts](#-stability--the-jvm-sorts) ·
[The comparator contract](#-the-comparator-contract) ·
[Custom sorts](#-custom-sort-problems) ·
[Intervals](#-intervals--a-first-class-topic) ·
[Sweep line](#-sweep-line--event-based-counting) ·
[Problem set](#-problem-set--sorting--intervals) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 🧭 Question decoding — should I sort, count, partition, or sweep?

Before choosing an algorithm, write this six-line contract. A **comparison sort**
learns order by comparing keys; it is not always the best answer. A **partition**
groups items by a rule; a **sweep line** scans ordered positions and updates state.

| Extract from the question | What to write down | What it suggests |
|---|---|---|
| **Input** | Values, intervals, events, or records? Is original order meaningful? | Records need a comparator; intervals usually need an endpoint order. |
| **Expected answer** | Fully sorted data, one rank, merged ranges, count, or maximum overlap? | One rank → quickselect/heap; merged ranges → sort + scan; overlap count → sweep line. |
| **Key range** | Arbitrary values, or a small bounded range? | **Counting sort** tallies each value; **radix sort** orders one digit at a time (the radix is the digit base). |
| **Scale** | `n`, number of queries, memory limit | One `O(n log n)` sort can be cheaper than repeated `O(n)` scans. |
| **Guarantees** | Already sorted? Disjoint intervals? Stable order required? | A **stable sort** preserves input order among equal keys. Exploit existing order. |
| **Boundary rule** | Do touching intervals overlap? How are ties ordered? | Determines `<` vs `<=` and start-before-end vs end-before-start. |

```mermaid
flowchart TD
    A["What output is required?"] --> B{"Every item<br/>in order?"}
    B -- yes --> C{"Small bounded<br/>integer keys?"}
    C -- yes --> D["Counting / radix family"]
    C -- no --> E["Comparison sort"]
    B -- no --> F{"Only kth / top-k?"}
    F -- yes --> G["Quickselect or heap"]
    F -- no --> H{"Intervals or<br/>time events?"}
    H -- merge --> I["Sort by start + scan"]
    H -- schedule --> J["Sort by end + greedy"]
    H -- concurrency --> K["Sweep line / min-heap"]
```

### Walkthrough: decode a raw interval prompt

Suppose the prompt is: *Given meeting time ranges, return the minimum number of
rooms needed so every meeting can run without conflict.*

1. **Expected answer:** one integer, not an assignment of meetings to room IDs.
2. **Information gathered:** only simultaneous meetings matter; original input
   order does not.
3. **Boundary question:** if one meeting ends at `10` and another starts at `10`,
   they can share a room, so an end event must be processed first.
4. **Baseline:** at every meeting start, count meetings active at that instant,
   `O(n²)`. Count `start <= time < end`, not all meetings overlapping one range.
5. **Upgrade:** sort starts/ends and sweep, or sort by start and maintain active
   end times in a min-heap, both `O(n log n)`.
6. **Verification artefact:** a table of `(time, activeMeetings, maximum)`; the
   maximum is exactly the expected integer.

This same discipline prevents three common wrong turns: merging the meetings
(which loses concurrency), sorting by end as if this were interval scheduling,
or returning the final active count instead of the **maximum** active count.

---

## 🎯 Why sorting is the #1 preprocessing step

**The thesis of this chapter:** most array problems are hard because the data is in
*adversarial order*. Sorting removes that adversary. It buys you a permanent
structural guarantee — `numbers[i] <= numbers[i+1]` — and almost every efficient array technique
is really a way to *exploit that guarantee*.

> 🌍 **Real-world analogy.** Put receipts in date order before checking for missing
days. Each neighbouring pair now answers a question that once needed a search.

```mermaid
flowchart TD
    U["Unsorted data<br/>(search is O(n) per query)"] -->|"sort once: O(n log n)"| S["Sorted data<br/>numbers(i) &le; numbers(i+1) forever"]
    S --> B["Binary search<br/>O(log n) lookup"]
    S --> T["Two pointers<br/>converging / fast-slow"]
    S --> G["Greedy<br/>process in order, never look back"]
    S --> D["Dedup / group<br/>equal keys are adjacent"]
    S --> I["Intervals<br/>scan a running block"]
```

| Before sorting | After sorting | Technique unlocked |
|----------------|---------------|--------------------|
| "Does a pair sum to `k`?" → O(n²) | Converging two pointers → O(n) | [two pointers](06-two-pointers-and-sliding-window.md) |
| "Is `x` present?" → O(n) scan | Binary search → O(log n) | [binary search](07-binary-search.md) |
| "How many distinct values?" | Equal values are adjacent → one scan | grouping |
| "Combine overlapping intervals" → O(n²) or worse | Compare each start with the running merged end → O(n) | this chapter |
| "Pick the max non-conflicting set" | Greedy by endpoint is provably optimal | [greedy](16-greedy.md) |

> 💡 **The load-bearing sentence:** *sorting converts a global question ("compare
> everything to everything") into a local one ("compare each element to its
> neighbour").* Locality is what makes the O(n) scan possible.

**When sorting is the wrong move:** when you need the *original order* (sort a copy,
or sort indices), when a hash set already gives O(1) membership and order is
irrelevant, or when the input is a stream you cannot buffer. Sorting costs
O(n log n); if a single linear pass with a `HashMap` solves it, don't pay for the
sort — see [hashing](05-hashing.md).

> 🏭 **Where this is actually used.** Database query planners choose sort-based plans
for ordered results, grouping and deduplication: equal keys become neighbours.
Sorting edge weights also enables a **minimum spanning tree (MST)** — the cheapest
set of edges connecting all vertices — via [Kruskal](14-graphs-advanced.md).

> 📖 **Go deeper:** [Sorting algorithms](https://en.wikipedia.org/wiki/Sorting_algorithm) ·
> [VisuAlgo · Sorting](https://visualgo.net/en/sorting)

---

## 📐 The comparison-sort lower bound

### In one line
**A comparison sort needs Ω(n log n) comparisons in the worst case.** `Ω` means
an asymptotic lower bound: some inputs force at least this growth rate, however
clever the algorithm.

### 🌍 Real-world analogy
Arrange three sealed parcels from lightest to heaviest using a balance. Each
weighing answers one yes/no question; the parcels stand for keys and the balance
for a comparison. An unlucky answer can leave at least half the possibilities,
so no strategy can guarantee eliminating more than half at each question.

### 🧠 Why it works — the decision-tree argument

1. **Start with distinct keys.** There are `n! = n × (n−1) × … × 1` possible
   relative orders: `n` choices for smallest, then `n−1` for next, and so on.
2. **Draw every possible comparison.** A node asks `numbers[i] < numbers[j]`; its yes/no
   branches lead to more questions. A leaf specifies the final ordering of the
   original items. Different relative orders need different leaves.
3. **Count the leaves.** After at most `h` binary questions, there can be at most
   `2ʰ` answer sequences. Correctness requires `2ʰ ≥ n!`, so `h ≥ log₂(n!)`.
4. **Explain the growth.** For even `n`, the largest `n/2` factors of `n!` are each
   at least `n/2`. Thus `log₂(n!) ≥ (n/2)·log₂(n/2)`. Also `n! ≤ nⁿ`, giving the
   upper bound `n log₂ n`. Together these give `Θ(n log n)`; odd `n` changes only
   rounding. Stirling's approximation gives the same result more precisely.

```mermaid
flowchart TD
    R["a &lt; b ?"] -->|yes| N1["b &lt; c ?"]
    R -->|no| N2["a &lt; c ?"]
    N1 -->|yes| L1["a,b,c"]
    N1 -->|no| N3["a &lt; c ?"]
    N2 -->|yes| L2["b,a,c"]
    N2 -->|no| N4["b &lt; c ?"]
    N3 -->|yes| L4["a,c,b"]
    N3 -->|no| L5["c,a,b"]
    N4 -->|yes| L3["b,c,a"]
    N4 -->|no| L6["c,b,a"]
```

> 🤔 **In plain English**

| Tree part | What it means for the sort |
|-----------|----------------------------|
| Internal node | One comparison the algorithm makes |
| Leaf | One possible sorted output (a permutation) |
| ≥ `n!` leaves | Must be able to output *any* permutation → correctness |
| Height `h` | Worst-case comparison count |
| `h ≥ log₂(n!) = Θ(n log n)` | **The floor no comparison sort can break** |

**Dry run** on parcel weights `a=3, b=1, c=2`, following the tree above:

| Comparison | Answer | Remaining order |
|---|---|---|
| `a < b` | no | `b` must precede `a` |
| `a < c` | no | `c` must also precede `a` |
| `b < c` | yes | `b, c, a` → weights `[1,2,3]` ✓ |

Three items have `3! = 6` possible orders. Two comparisons distinguish at most
`2² = 4` outcomes, so some inputs need three comparisons, as this one does.

**⏱️ Complexity.** The floor is worst-case `Ω(n log n)` **comparisons**, not a
claim that every input takes that long. No executable sorting code is needed for
this proof; the decision tree models every comparison-only implementation.

### 🎤 How interviewers probe it
- *"Can you sort faster than O(n log n)?"* → **Yes, but only by not comparing.**
  Counting/radix/bucket sort read the *keys themselves*, sidestepping the model.
  A **bucket** is a group reserved for a range of keys.
  The follow-up tests whether you know the assumption behind the bound.
- *"Where does `n!` come from?"* → There are `n!` orderings; a correct sort must
  reach every one for some input.
- *"Does this bound apply to a nearly-sorted array?"* → No — the bound is worst-case
  over all inputs. Adaptive sorts (insertion, TimSort) do O(n) on already-sorted
  input.

> ⚠️ The bound assumes arbitrary order with no extra information. Small key ranges
> and promises about existing order change the problem; they do not disprove it.

> 🏭 **Where this is actually used.** It explains why general-purpose database sorts
cannot promise linear comparison work, while specialised integer-key plans can.

> 📖 **Go deeper:** [Sorting algorithms · complexity](https://en.wikipedia.org/wiki/Sorting_algorithm)

---

## 🔧 The comparison sorts

The four sorts below trade stability, speed and memory differently. **In-place**
means rearranging the input without a separate output array; count any recursion
stack separately. Indices use `i`, `j`, `k`; `n` is a size, and `low`, `high`, `mid`
mark range boundaries and their midpoint.

---

### Insertion sort

#### In one line
Grow a **sorted prefix** one element at a time by sliding each new value left into
its slot — exactly how you sort a hand of playing cards.

#### 🌍 Real-world analogy
Picking up cards one by one: your left hand always holds a sorted run; each new card
slides left past the bigger ones until it lands.

#### 🧠 Why it works — the invariant
An **invariant** is a fact that remains true after each step. Here, after processing
index `i`, the subarray `numbers[0..i]` is a sorted
permutation of the original `numbers[0..i]`. The inner loop shifts everything greater than
the "key" one slot right, opening the exact gap the key belongs in — so inserting
preserves sortedness. Induction on `i` finishes at a fully sorted array.

Two properties fall straight out of the mechanism:
- **Stable** — we stop shifting on the *first* element `≤ key` (`>` not `≥`), so
  equal elements keep their order.
- **Adaptive** — on already-sorted input the inner `while` never fires → **O(n)**.
  Runtime is `Θ(n + inversions)`.

In Kotlin, `1 until numbers.size` excludes the upper endpoint; `0..i` includes `i`.

```kotlin
fun insertionSort(numbers: IntArray) {
    for (i in 1 until numbers.size) {
        val key = numbers[i]
        var j = i - 1
        while (j >= 0 && numbers[j] > key) {   // '>' not '>=' keeps it STABLE
            numbers[j + 1] = numbers[j]        // slide the bigger element right
            j--
        }
        numbers[j + 1] = key                   // drop key into the opened gap
    }
}
```

**Dry run** on `numbers=[3,1,2]`:

| Pass `i` | `key` | `numbers` after insertion |
|---|---|---|
| 1 | 1 | `[1,3,2]` |
| 2 | 2 | `[1,2,3]` ✓ |

#### ⏱ Complexity
O(n²) average/worst (each of `n` keys may shift past O(n) elements), **O(n)** on
inputs with O(n) inversions, **O(1)** space, stable. "Nearly sorted" alone is not a
precise bound: even one badly displaced item can require many shifts.

#### 🎯 When it's actually asked
- **The base case of a hybrid sort.** Real merge/quick sorts switch to insertion
  sort for subarrays below ~16 elements, because its low constant factor and cache
  friendliness beat the recursion overhead on tiny inputs. TimSort's "runs" are
  built with a binary insertion sort. *This is the #1 reason it comes up.*
- Nearly-sorted / small streaming data, or as the inner sort of bucket sort.

#### 🐛 Bugs & edge cases
- `>=` instead of `>` in the `while` → **breaks stability**.
- Forgetting the final `numbers[j + 1] = key` (off-by-one on where the gap ends up).

> 🏭 **Where this is actually used.** Hybrid library sorts use insertion sorting for
short runs, avoiding recursion overhead on tiny pieces.

> 📖 **Go deeper:** [VisuAlgo · Sorting](https://visualgo.net/en/sorting)

---

### Merge sort

#### In one line
**Divide** the array in half, **sort each half recursively**, then **merge** two
sorted halves in linear time.

#### 🌍 Real-world analogy
Two people each sort half the deck. To combine, you both flip your top (smallest)
card face-up and repeatedly take the smaller of the two exposed cards — one linear
pass produces a fully sorted pile.

#### 🧠 Why it works — the merge invariant
The engine is **merge**. Given two sorted arrays `left` and `right` and output index `k`:

> **Merge invariant:** the smallest element not yet placed is always `left[i]` or
> `right[j]` (the two "fronts"). Everything already output is `≤` both fronts.

Because both inputs are sorted, the global minimum of what's left *must* be at one of
the two fronts — so comparing just those two and taking the smaller is correct at
every step. Correctness of the whole sort is induction on subarray length: length-1
is trivially sorted; merge combines two sorted halves into a sorted whole.

**Stability** is a deliberate tie-break: when `left[i] == right[j]`, take from `left` first
(`<=`). Since `left` held the earlier elements, equal keys keep their original order.

```mermaid
flowchart TD
    A["(5, 2, 4, 7, 1, 3, 2, 6)"] --> B["(5, 2, 4, 7)"] & C["(1, 3, 2, 6)"]
    B --> D["(5, 2)"] & E["(4, 7)"]
    C --> F["(1, 3)"] & G["(2, 6)"]
    D --> H["merge → (2, 5)"]
    E --> I["merge → (4, 7)"]
    F --> J["merge → (1, 3)"]
    G --> K["merge → (2, 6)"]
    H & I --> L["merge → (2, 4, 5, 7)"]
    J & K --> M["merge → (1, 2, 3, 6)"]
    L & M --> N["merge → (1, 2, 2, 3, 4, 5, 6, 7)"]
```

```kotlin
fun mergeSort(numbers: IntArray): IntArray {
    if (numbers.size <= 1) return numbers
    val mid = numbers.size / 2
    val left = mergeSort(numbers.copyOfRange(0, mid))
    val right = mergeSort(numbers.copyOfRange(mid, numbers.size))
    return merge(left, right)
}

private fun merge(left: IntArray, right: IntArray): IntArray {
    val merged = IntArray(left.size + right.size)
    var i = 0; var j = 0; var k = 0
    while (i < left.size && j < right.size) {
        // '<=' — take from LEFT on ties → STABLE
        if (left[i] <= right[j]) merged[k++] = left[i++] else merged[k++] = right[j++]
    }
    while (i < left.size) merged[k++] = left[i++]
    while (j < right.size) merged[k++] = right[j++]
    return merged
}
```

#### ⏱ Complexity
`T(n) = 2T(n/2) + O(n)`: sort two halves, then scan their combined `n` elements.
There are O(log n) splitting levels with O(n) work each → **O(n log n)** in all
cases. Peak live extra space is **O(n)** for arrays plus O(log n) stack space.

#### 🎯 When it's asked
- **Guaranteed** O(n log n) with **stability** required.
- **External sorting** — data too big for RAM. You sort chunks that *do* fit, write
  them to disk as sorted "runs," then k-way merge the runs with a small buffer per
  run (a min-heap of the run fronts — see [heaps](12-heaps-and-priority-queues.md)).
  Merge sort is sequential-access friendly, so it's the disk/tape sort of choice.
- **Linked lists** — merge sort needs no random access, so it's the natural
  O(n log n)/O(1)-extra list sort (see [linked lists](10-linked-lists.md#-sort-a-linked-list--bottom-up-merge-sort)).
- **The classic twist: counting inversions.**

#### 🔁 The classic twist — counting inversions

An **inversion** is a pair `i < j` with `numbers[i] > numbers[j]` (a measure of "how unsorted").
Brute force is O(n²). The insight: **during the merge, when you pull an element from
the *right* half while `k` elements remain in the *left* half, each of those `k` left
elements is greater than the one you just took — that's `k` inversions, counted for
free.**

The code uses **half-open intervals** `[low, high)`: include `low`, exclude `high`, so
the length is `high - low` and adjacent halves share a boundary without sharing an item.

```kotlin
fun countInversions(numbers: IntArray): Long {
    var count = 0L
    fun sort(low: Int, high: Int, buffer: IntArray) {
        if (high - low <= 1) return
        val mid = low + (high - low) / 2
        sort(low, mid, buffer); sort(mid, high, buffer)
        var i = low; var j = mid; var k = low
        while (i < mid && j < high) {
            if (numbers[i] <= numbers[j]) buffer[k++] = numbers[i++]
            else { count += (mid - i); buffer[k++] = numbers[j++] }  // numbers[i..mid) all > numbers[j]
        }
        while (i < mid) buffer[k++] = numbers[i++]
        while (j < high) buffer[k++] = numbers[j++]
        System.arraycopy(buffer, low, numbers, low, high - low)
    }
    sort(0, numbers.size, IntArray(numbers.size))
    return count
}
```

This same skeleton solves **Count of Smaller Numbers After Self** (LC 315) and
**Reverse Pairs** (LC 493) — see the problem set.

#### 🐛 Bugs & edge cases
- `count += (mid - i)` uses the number of elements *remaining* in the left half, not
  a constant `1`. Off here is the classic mistake.
- Inversion count can overflow `Int` (up to ~`n²/2`) → accumulate in **`Long`**.

> 🏭 **Where this is actually used.** External merge sort orders data larger than
random-access memory (RAM), and merging combines timestamp-sorted log streams.
Log-structured merge-tree (LSM-tree) compaction similarly combines sorted runs.

> 📖 **Go deeper:** [Comparison-sort visualiser](https://www.cs.usfca.edu/~galles/visualization/ComparisonSort.html) ·
> [Merging with heaps](12-heaps-and-priority-queues.md)

---

### Quicksort

#### In one line
Pick a **pivot** (a value to compare the others against), **partition** so smaller
values go left and larger go right, then
recurse on each side — the pivot is already in its final place.

#### 🌍 Real-world analogy
Sorting people by height: pick one person, tell everyone shorter to stand left,
taller to stand right. That person is now correctly placed; repeat within each group.

#### 🧠 Why it works — the partition invariant
Partitioning around a chosen `pivot` establishes: **everything left of `pivot` is `≤ pivot`,
everything right is `≥ pivot`.** So `pivot` is in its **final sorted position** and the two
sides are independent subproblems. Recursion sorts each; correctness is induction on
subarray size.

**Why the worst case is O(n²):** if every pivot is the current min or max (e.g.
always picking the last element on an *already sorted* array), one side is empty and
the other has `n − 1` elements → `T(n) = T(n−1) + O(n) = O(n²)`. **Randomising the
pivot** gives expected O(n log n) work on distinct keys.

Unlucky choices remain possible. Median-of-three is a heuristic, not the same probabilistic
guarantee. With this two-way partition, all-equal keys still take O(n²).

```mermaid
flowchart TD
    A["pivot chosen"] --> B["partition"]
    B --> C["≤ pivot (left)"]
    B --> D["pivot in final spot"]
    B --> E["≥ pivot (right)"]
    C --> F["recurse left"]
    E --> G["recurse right"]
```

**Lomuto vs Hoare — know both:**

| | Lomuto | Hoare |
|---|--------|-------|
| Pivot | usually last element | usually first/middle |
| Pointers | one scan pointer `i` | two pointers converging |
| Swaps | more (up to `n`) | ~3× fewer on average |
| Handles many duplicates | poorly (O(n²)) | better |
| Returns | pivot's final index | a split point (pivot *not* fixed) |
| Ease | simpler to write correctly | trickier boundaries |

```kotlin
// Lomuto — simplest to write correctly under pressure
fun quickSort(numbers: IntArray, low: Int = 0, high: Int = numbers.size - 1) {
    var left = low; var right = high
    while (left < right) {
        val pivotIndex = partition(numbers, left, right)
        // Recurse on the SMALLER side, loop on the larger → O(log n) stack depth
        if (pivotIndex - left < right - pivotIndex) { quickSort(numbers, left, pivotIndex - 1); left = pivotIndex + 1 }
        else                                        { quickSort(numbers, pivotIndex + 1, right); right = pivotIndex - 1 }
    }
}

private fun partition(numbers: IntArray, low: Int, high: Int): Int {
    val randomIndex = low + kotlin.random.Random.nextInt(high - low + 1)
    // Randomisation avoids fixed-pivot bad orderings; O(n²) remains possible.
    numbers.swap(randomIndex, high)
    val pivot = numbers[high]
    var i = low                                 // numbers[low..i) are all ≤ pivot
    for (j in low until high) if (numbers[j] <= pivot) numbers.swap(i++, j)
    numbers.swap(i, high)                       // pivot into its final slot
    return i
}
private fun IntArray.swap(firstIndex: Int, secondIndex: Int) {
    val saved = this[firstIndex]; this[firstIndex] = this[secondIndex]; this[secondIndex] = saved
}
```

**Dry run** on `numbers=[3,1,2]`, choosing the last value as the first random pivot:

| Active range | `pivot` | `numbers` after partition | `pivotIndex` |
|---|---|---|---|
| `0..2` | 2 | `[1,2,3]` | 1 |

Both remaining ranges have one item, so `numbers=[1,2,3]` is finished ✓. Other random
pivots change the intermediate arrays, not the sorted result.

#### ⏱ Complexity & space
Average **O(n log n)**, worst **O(n²)**. **Space is the recursion stack.** The
tail-call trick above (recurse on the smaller half, iterate on the larger) caps depth
at **O(log n)** — without it, a bad pivot streak can blow the stack at O(n) depth.

#### 🎯 When it's asked
- "Sort in place with the best constant factor" — quicksort wins on real hardware
  (contiguous, cache-friendly partition passes).
- As a lead-in to **[quickselect](#-quickselect--the-k-th-order-statistic-in-on)**
  ("find the k-th largest without fully sorting").
- 3-way partition (**[Dutch national flag](#sort-colors--the-dutch-national-flag)**)
  for arrays with many duplicate keys.

#### 🐛 Bugs & edge cases
- **Not randomising** the pivot → interviewer feeds you a sorted array → O(n²).
- Recursing on the *larger* side instead of looping over it → O(n) stack depth risk.
- Hoare partition off-by-one: the pivot is **not** placed at the returned index — do
  not treat it like Lomuto's return.

> ⚠️ Randomisation does not cure duplicate-heavy Lomuto partitions. A **time limit
> exceeded (TLE)** result on equal keys calls for the three-way partition below.

> 🏭 **Where this is actually used.** Runtime primitive-array sorts use quicksort
variants in their hybrids; exact choices depend on the runtime version.

> 📖 **Go deeper:** [Quicksort](https://en.wikipedia.org/wiki/Quicksort)

---

### Heapsort

#### In one line
Build a **max-heap**, then repeatedly swap the root (the max) to the end and
sift-down the reduced heap — sorted in place, no extra memory.

> 🌍 **Real-world analogy.** A tournament always exposes its tallest contestant at
the top. Move that winner to the end of the queue, then repair the tournament
among the remaining contestants; the completed queue grows from the right.

#### 🧠 Why it works
A binary max-heap guarantees `parent ≥ children`, so the **root is the maximum**.
Swapping the root to position `n−1` puts the largest element in its final place;
shrinking the heap by one and sifting the new root down restores the heap property.

After `n−1` extractions the array is sorted ascending. `build-heap` is O(n) (the
tight bound, not O(n log n)); each of `n` sift-downs is O(log n) → **O(n log n)
total, O(1) space**.

⚠️ **Heapsort is *unstable***: sift-down swaps distant elements, scrambling the
relative order of equal keys. It's also **cache-unfriendly** (jumps by factors of 2
through the array), so despite matching quicksort's asymptotics it's usually slower in
practice. Its niche among these four sorts: **guaranteed** O(n log n) *and* O(1)
space.

| Phase | Array (heap before `\|`, sorted suffix after it) |
|---|---|
| Build max-heap from `[3,1,2]` | `[3,1,2 \| ]` |
| Move max to end; sift down | `[2,1 \| 3]` |
| Move next max to end | `[1 \| 2,3]` ✓ |

The heap mechanics (`sift-down`, the `2i+1`/`2i+2` index math, `build-heap`'s O(n)
proof) live in **[12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md)** —
heapsort is "just" repeatedly calling `poll()` on an in-place heap.

#### 🎤 How interviewers probe the comparison sorts
- *"Which would you use for `sort()` in a standard library, and why?"* → A **hybrid**:
  TimSort (stable, adaptive, O(n log n)) for objects; dual-pivot quicksort for
  primitives (no stability needed, best constants). Real answer, real libraries.
- *"Quicksort vs merge sort trade-off?"* → Quick: in-place, faster constants, O(n²)
  worst. Merge: stable, guaranteed O(n log n), O(n) space, external/linked-list
  friendly.
- *"You need O(n log n) worst case in O(1) space — what sort?"* → **Heapsort**
  (that's its entire reason to exist).

Now compare the mechanisms you have seen:

| Sort | Time: best / average / worst | Extra space; in-place? | Stable? | Use |
|---|---|---|---|---|
| Insertion | O(n) / O(n²) / O(n²) | O(1); yes | yes | Tiny or few-inversion inputs |
| Merge | O(n log n) throughout | O(n); no | yes | Guaranteed; parallel/external friendly |
| Quick | O(n log n) / expected O(n log n) / O(n²) | O(log n) stack; in-place partition | no | Cache-friendly partition passes |
| Heap | O(n log n) throughout | O(1); yes | no | Guaranteed; less cache-friendly |

Quicksort's expected bound assumes distinct keys for the shown two-way partition;
its stack bound follows from recursing only on the smaller side.

> 🏭 **Where this is actually used.** Introspective sorting hybrids fall back to
heapsort when partition recursion becomes too deep, retaining an O(n log n) bound.

> 📖 **Go deeper:** [Heap mechanics and heapify](12-heaps-and-priority-queues.md) ·
> [VisuAlgo · Sorting](https://visualgo.net/en/sorting)

> 🔗 **What if `O(n log n)` is still too slow?** The `Ω(n log n)` floor only applies when your sole operation is comparing two keys. When keys are small integers or fixed-width digits, you can index directly into buckets and break the comparison barrier entirely.

---

## 🚀 The linear-time family

These bypass the comparison-only model by reading values or digits directly.
Counting and radix sort exploit bounded keys; bucket sort exploits a known range
and distribution, though it may still compare values inside each bucket.

### Counting sort

#### In one line
Count how many times each key value appears, then rebuild the array straight from the
tallies — no comparisons at all.

> 🌍 **Real-world analogy.** Put numbered raffle tickets into trays labelled by
number, then empty the trays in order. Counting each tray tells you how much room
to reserve for that number in the output.

#### 🧠 Why it works
If keys are integers in `[0, k]`, a size-`k+1` count array is a **histogram**. A
prefix-sum over the histogram tells you the **final index** of each key. Placing
elements by walking the input **right-to-left** and decrementing the running position
keeps equal keys in input order → **stable**.

```kotlin
fun countingSort(numbers: IntArray, k: Int): IntArray {   // keys in 0..k
    val count = IntArray(k + 1)
    for (value in numbers) count[value]++
    for (i in 1..k) count[i] += count[i - 1]              // prefix sums → end positions
    val sorted = IntArray(numbers.size)
    for (i in numbers.indices.reversed()) {               // reverse walk keeps it STABLE
        val value = numbers[i]
        sorted[--count[value]] = value
    }
    return sorted
}
```

**Dry run** on `numbers=[2,0,2,1]`, `k=2`:

| Phase | `count` | `sorted` |
|---|---|---|
| Tally | `[1,1,2]` | not allocated yet |
| Prefix sums | `[1,2,4]` | `[0,0,0,0]` |
| Place `numbers[3]=1`, then `numbers[2]=2` | `[1,1,3]` | `[0,1,0,2]` |
| Place `numbers[1]=0`, then `numbers[0]=2` | `[0,1,2]` | `[0,1,2,2]` ✓ |

The initial zeros in `sorted` are placeholders; only assigned positions are final.

#### ⏱ Complexity
**O(n + k)** time, **O(n + k)** space. A win when `k = O(n)`; a disaster when `k` is
huge (sorting `[0, 10⁹]` values would allocate a billion-entry array).

#### 🎯 When it's asked
Bounded small keys: ages, lowercase letters (26 counts, indices `0..25`), scores
0–100, and — crucially
— as the **stable inner pass of radix sort**.

> 🏭 **Where this is actually used.** Histogram-based ordering groups records with
small integer categories, and counting is the stable digit pass in radix sorting.

> 📖 **Go deeper:** [Sorting algorithms · non-comparison sorts](https://en.wikipedia.org/wiki/Sorting_algorithm)

---

### Radix sort (LSD)

#### In one line
Counting-sort the keys **one digit at a time**, from the **least-significant digit
(LSD)** to the most-significant — stability makes earlier digits "stick."

#### 🌍 Real-world analogy
Sorting mail by ZIP code with pigeonholes: first pass sorts by the last digit, next
pass by the second-to-last, and so on. Because each pass is stable, when you finish
the most-significant digit the whole thing is sorted.

#### 🧠 Why it works
**Invariant:** after processing the `t` least-significant digits, the array is sorted
by the number formed by those `t` digits. A **stable** counting sort on digit `t+1`
preserves the existing order among equal `(t+1)`-th digits — which is exactly the
correct order by the lower `t` digits.

Induction over the `d` digits finishes with a fully sorted array.
**Stability of the per-digit pass is not optional — it is the
entire correctness argument.**

Here `t` counts processed digits, rather than holding a temporary array value.

```mermaid
flowchart LR
    A["329<br/>457<br/>657<br/>839<br/>436<br/>720<br/>355"] -->|"by 1s digit"| B["720<br/>355<br/>436<br/>457<br/>657<br/>329<br/>839"]
    B -->|"by 10s digit"| C["720<br/>329<br/>436<br/>839<br/>355<br/>457<br/>657"]
    C -->|"by 100s digit"| D["329<br/>355<br/>436<br/>457<br/>657<br/>720<br/>839"]
```

#### ⏱ Complexity — why it's `O(d · (n + k))`
`d` = number of digits, `k` = radix (base, e.g. 10 or 256). Each of the `d` passes is
a counting sort costing `O(n + k)`. For fixed-width integers (say 32-bit, processed as
four 8-bit digits: `d = 4`, `k = 256`), `d` and `k` are **constants**, so radix sort
is **O(n)**.

> 💡 **Signed Kotlin `Int` keys:** Raw byte order is unsigned and would place negative
> values after positives. Transform each key with `x xor Int.MIN_VALUE` (flip the
> sign bit) and sort the transformed bits as unsigned, or explicitly restrict the
> radix implementation to non-negative integers. Kotlin spells bitwise exclusive OR
> as `xor`, not `^`; flipping the sign bit moves negative keys before non-negative
> keys when those bit patterns are read unsigned.

**When it beats a comparison sort:** large `n`, keys of bounded width. Comparison sort
is `O(n log n)`; radix is `O(d·n)`. In the pure model radix wins once `log n > d` —
with `d = 4` that is merely `n > 2⁴ = 16`, which shows how crude the model is once
you ignore constants (radix's per-pass constant is much larger).

In practice the reason to reach for radix is **guaranteed linearity on huge
fixed-width integer/string datasets** — the classic answer to *"sort a billion
32-bit integers"*.

> ⚠️ **LSD vs MSD:** LSD (shown) needs fixed-width keys and is simplest. MSD
> (most-significant first) recurses per bucket and suits **variable-length strings**
> (like a trie), but is fiddlier. Say "LSD" unless the interviewer wants strings.

> 🏭 **Where this is actually used.** Bulk integer-key sorting can process fixed-width
identifiers a byte at a time, avoiding pairwise comparison work.

> 📖 **Go deeper:** [Sorting algorithms · radix sorting](https://en.wikipedia.org/wiki/Sorting_algorithm)

---

### Bucket sort

#### In one line
Scatter values into `n` buckets by range, sort each bucket, then concatenate — O(n)
average when the input is roughly **uniformly distributed**.

> 🌍 **Real-world analogy.** Sort coins into trays by diameter range, then order the
coins within each tray. Emptying the trays from smallest range to largest works
because no coin in an earlier tray is larger than a coin in a later one.

#### 🧠 Why it works
For independent uniform values over `[0, 1)`, index `⌊n·x⌋` gives each bucket
expected constant occupancy and expected constant sorting work. Concatenating in
range order is correct because every value in bucket `i` precedes every value in
bucket `i+1`. The code uses Kotlin's stable library sort inside each bucket.

Its expected time is **O(n)**, but its worst case is **O(n log n)** when a large
bucket needs comparison sorting. The textbook version using insertion sort within
buckets instead has an **O(n²)** worst case; that is not the implementation below.

```kotlin
fun bucketSort(values: DoubleArray) {            // values in [0, 1)
    val n = values.size
    val buckets = Array(n) { mutableListOf<Double>() }
    for (value in values) buckets[(n * value).toInt().coerceIn(0, n - 1)].add(value)
    for (bucket in buckets) bucket.sort()        // stable library sort per bucket
    var k = 0
    for (bucket in buckets) for (value in bucket) values[k++] = value
}
```

**Dry run** on `values=[0.72,0.12,0.65,0.30]` (`n=4`):

| Phase | Buckets `0`, `1`, `2`, `3` | `values` after concatenation |
|---|---|---|
| Distribute | `[0.12]`, `[0.30]`, `[0.72,0.65]`, `[]` | not yet written |
| Sort each bucket | `[0.12]`, `[0.30]`, `[0.65,0.72]`, `[]` | `[0.12,0.30,0.65,0.72]` ✓ |

**⏱️ Complexity.** Expected O(n) time under the uniform model, O(n log n) worst
case for this code, O(n) space. Bucket appends cost **amortised O(1)**: occasional
resizing is spread across the whole sequence of appends.

#### 🎯 When it's asked
Uniformly distributed floats, or as the trick behind **Maximum Gap** (LC 164): place
numbers into narrow value-range buckets so the maximum gap must straddle a bucket
boundary. Keep only each bucket's minimum and maximum — no inner sort is needed.
See the problem set for the width argument.

| Linear sort | Model / sweet spot | Time | Space | Stable? |
|---|---|---|---|---|
| Counting | integer keys `0..k`, small `k` | O(n + k) | O(n + k) | yes |
| Radix (LSD) | huge `n`, fixed-width keys | O(d·(n + k)) | O(n + k) | with stable digit passes |
| Bucket (shown) | independent uniform reals | expected O(n), worst O(n log n) | O(n) | with stable bucket sorts |

> 🏭 **Where this is actually used.** Range partitioning divides numeric records
into locally sortable groups; uneven distributions create overloaded buckets.

> 📖 **Go deeper:** [Sorting algorithms · bucket sorting](https://en.wikipedia.org/wiki/Sorting_algorithm)

> 🔗 **Do you really need every element sorted?** Often an interview asks only for the *k-th* largest or median. Ordering the entire array does `O(n log n)` work for `n - 1` ranks you never inspect — partitioning only the side that holds rank `k` drops average time to `O(n)`.

---

## 🎯 Quickselect — the k-th order statistic in O(n)

### In one line
An **order statistic** is a value at a chosen rank in sorted order. To find the
**k-th smallest**, run quicksort's partition but **recurse into
only the side that contains rank `k`** — you never sort the other side.

### 🌍 Real-world analogy
Find the fifth-shortest person in a queue by choosing one person as a height marker.
Group people as shorter, equal or taller; the group sizes tell you which group
contains fifth place. There is no need to order the other groups.

### 🧠 Why it works — the expected-time argument
The three-way partition establishes an equal-valued range `equal.first..equal.last`
in O(n). Every value before it is smaller; every value after it is larger. For the
zero-based `target` rank:
- if `target` lies inside `equal` → the pivot value **is** the answer;
- if `target < equal.first` → continue left; otherwise continue right.

With a random pivot the expected recursion **shrinks the problem by a constant factor**
each step, so the expected work is a *geometric* series:
schematically `O(n) + O(n/2) + O(n/4) + … = O(n)` — **not** O(n log n), because
there is no second branch. The fraction need not be exactly one half.

Worst case is still O(n²) under unlucky pivots. A two-way Lomuto partition also
degrades deterministically on all-equal input, so the implementation below uses a
**three-way partition**: smaller than, equal to, and greater than the pivot.

```kotlin
// LC 215 — Kth Largest Element in an Array (k-th largest = (n-k)-th smallest, 0-based)
fun findKthLargest(numbers: IntArray, k: Int): Int {
    require(k in 1..numbers.size)
    val target = numbers.size - k                    // index we want in sorted order
    var low = 0; var high = numbers.size - 1
    while (true) {
        val equal = partition3(numbers, low, high)
        when {
            target < equal.first -> high = equal.first - 1
            target > equal.last  -> low = equal.last + 1
            else                 -> return numbers[target]
        }
    }
}

private fun partition3(numbers: IntArray, low: Int, high: Int): IntRange {
    // Partition into smaller, equal and larger regions.
    val pivot = numbers[low + kotlin.random.Random.nextInt(high - low + 1)]
    var lessThan = low
    var i = low
    var greaterThan = high
    while (i <= greaterThan) {
        when {
            numbers[i] < pivot -> numbers.swap(lessThan++, i++)
            numbers[i] > pivot -> numbers.swap(i, greaterThan--)
            else -> i++
        }
    }
    return lessThan..greaterThan
}

private fun IntArray.swap(i: Int, j: Int) {
    val saved = this[i]; this[i] = this[j]; this[j] = saved
}
```

The indices `lessThan` and `greaterThan` bound the equal region; `i` scans the unknown region.
The [worked trace](#-worked-3-kth-largest-element-in-an-array-) below shows actual
array states for two stated pivot choices.

### ⏱ Complexity
**Expected O(n)**, worst O(n²), O(1) extra (iterative). C++'s `std::nth_element`
offers average-linear selection but need not use this exact implementation.

To get **guaranteed worst-case O(n)**, use **median-of-medians**: split
into groups of 5, take the median of each group, recursively select the median of
those medians as the pivot. At least about 30% of the elements are no greater than
it and about 30% are no smaller, up to rounding and incomplete groups. Thus the
recurrence is `T(n) ≤ T(n/5) + T(7n/10 + O(1)) + O(n) = O(n)`.

It's rarely coded (large constant), but explain that guaranteed discard fraction for
*"how do you make quickselect worst-case linear?"*

### 🎯 How to recognise it
- "**k-th largest / smallest**", "**top k**" *without needing them sorted*, "the
  **median**", "the k closest" → quickselect gives average O(n), beating a full sort.
- If you *also* need the top-k *in order*, or it's a **stream**, prefer a size-k
  **heap** (O(n log k)) — see [heaps](12-heaps-and-priority-queues.md).

### 🐛 Bugs & edge cases
- Off-by-one converting "k-th largest" ↔ index `n − k` (0-based).
- Forgetting to **randomise** the pivot → sorted input degrades to O(n²).
- Infinite loop if `partition` boundaries are wrong and `low`/`high` never converge.

> 🏭 **Where this is actually used.** Batch latency analysis can select a p95 or p99
threshold without fully sorting every recorded request duration.

> 📖 **Go deeper:** [Quicksort and partitioning](https://en.wikipedia.org/wiki/Quicksort) ·
> [Streaming selection with heaps](12-heaps-and-priority-queues.md)

---

## ⚖ Stability & the JVM sorts

### What "stable" means
A sort is **stable** if elements with **equal keys keep their original relative
order**. It's invisible for bare integers, but decisive the moment records carry
*more than* the sort key.

> 🌍 **Real-world analogy.** First line up envelopes by recipient, then stably group
them by street. Each street's envelopes still appear in recipient order because
the second pass never overtakes an envelope with the same street.

### 🧠 Why it matters — multi-key sorting
To sort people by **last name, then first name**, a stable sort lets you sort by first
name, *then* by last name, and the first-name order **survives** within each last-name
group. Unstable sorts scramble the earlier pass. (You can also do it in one pass with a
compound comparator — shown below.)

```mermaid
flowchart LR
    A["(3,'a') (1,'b') (3,'c') (1,'d')"] -->|"stable sort by number"| B["(1,'b') (1,'d') (3,'a') (3,'c')"]
    A -->|"unstable sort by number"| C["(1,'d') (1,'b') (3,'c') (3,'a')<br/>equal keys reordered!"]
```

### ⚠ The Kotlin/JVM detail you must know

| API | Underlying algorithm | Stable? | Worst case |
|-----|---------------------|---------|-----------|
| `IntArray.sort()` / `LongArray` etc. | Primitive-array sort; implementation is runtime-version-specific | ❌ (irrelevant for primitives) | Check the target runtime; modern implementations may include worst-case guards |
| `Array<T>.sort()` / `sortWith` | **TimSort** | ✅ | **O(n log n)** guaranteed |
| `List.sortedBy` / `sortedWith` / `MutableList.sortWith` | **TimSort** | ✅ | **O(n log n)** guaranteed |
| `Arrays.sort(int[])` (Java) | Primitive-array sort; JDK-version-specific hybrid | ❌ | Do not infer the exact bound from the word “quicksort” alone |
| `Collections.sort` / `Arrays.sort(Object[])` (Java) | TimSort | ✅ | O(n log n) |

> ⚠️ **The two facts that bite:**
> 1. **Primitive sorts are not stable**, and their exact hybrid/fallback strategy
>    depends on the JDK version. State the API's observable guarantees; do not claim
>    an adversarial bound from an older implementation without checking the runtime.
> 2. **Object sorts are TimSort** — stable and O(n log n) guaranteed. So
>    `sortedBy` / `sortedWith` on `Array<T>` / `List<T>` are safe and stable.
>
> 💡 Do not box a large primitive array merely out of fear of an old quicksort
> worst case—boxing adds substantial memory and allocation cost. If a problem
> explicitly requires a guaranteed algorithm, implement/choose one under that
> contract and state the trade-off.

### Idiomatic Kotlin multi-key sorting

`compareBy` builds a comparator from an extracted key; `thenBy` breaks ties using
another key, and `thenByDescending` reverses only that tie-break.

```kotlin
data class Employee(val department: String, val salary: Int, val name: String)
data class Point(val x: Int, val y: Int)

// Sort by department asc, then salary DESC, then name asc — one compound comparator:
fun sortEmployees(employees: List<Employee>): List<Employee> =
    employees.sortedWith(
        compareBy<Employee> { it.department }
            .thenByDescending { it.salary }
            .thenBy { it.name }
    )

// Equivalent multi-argument form for all-ascending keys:
fun sortPoints(points: List<Point>): List<Point> =
    points.sortedWith(compareBy({ it.x }, { it.y }))
```

`compareBy` / `thenBy` / `thenByDescending` build a total order **without ever
subtracting** — they call `compareValues` internally, so **no overflow**. Use them.

**Dry run** on `points=[Point(2,0),Point(1,3),Point(1,2)]`: compare `x` first,
then `y` only within `x=1`; `sortPoints` returns `[(1,2),(1,3),(2,0)]` ✓.

**⏱️ Complexity.** O(n log n) key comparisons and O(n) additional storage for
these returned lists; comparing strings also costs time proportional to the
characters inspected.

> 🏭 **Where this is actually used.** Report generators and user-interface tables
use stable multi-key ordering so tied rows do not unexpectedly shuffle.

> 📖 **Go deeper:** [Kotlin · Collection ordering](https://kotlinlang.org/docs/collection-ordering.html) ·
> [Timsort](https://en.wikipedia.org/wiki/Timsort) ·
> [Java · Arrays.sort](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/Arrays.html)

---

## ⚠ The comparator contract

**In one line.** A comparator answers "before, tied, or after" with a negative,
zero or positive result; those answers must describe one consistent order.

> 🌍 **Real-world analogy.** Three people queue by height. If the usher places Ana
before Ben and Ben before Cal, Ana must also go before Cal. A rule that instead
puts Cal before Ana gives the usher a cycle, not a queue.

### 🧠 Why it works — and why it explodes
1. **Reverse comparisons must reverse the sign.** If `a` is before `b`, `b` is
   after `a`; comparing an item with itself returns zero.
2. **The order must be transitive.** If `a < b` and `b < c`, then `a < c`.
   Distinct records may tie: a comparator need not distinguish every object.
3. **Ties must behave alike.** If `compare(a,b) == 0`, comparing either one with
   any third item must give the same sign. Keep comparison keys unchanged while
   sorting so repeated comparisons agree.
4. **Subtraction can break these promises.** An `Int` has a fixed 32-bit range.
   `Int.MIN_VALUE - Int.MAX_VALUE` is mathematically `-4294967295`, but wraps to
   `+1`. The comparator therefore says the smallest integer belongs *after* the
   largest.

| Comparison | Mathematical difference | Wrapped `Int` result | Consequence |
|---|---|---|---|
| `MIN - 0` | `-2147483648` | negative | `MIN < 0` |
| `0 - MAX` | `-2147483647` | negative | `0 < MAX` |
| `MIN - MAX` | `-4294967295` | `+1` | claims `MIN > MAX`: a cycle |

**🤔 In plain English.** A sort trusts earlier comparisons when merging or
partitioning. A contradictory answer destroys that reasoning. TimSort can detect
some impossible merge states and throw
`IllegalArgumentException: Comparison method violates its general contract!`;
other bad comparators merely produce an incorrect order. Detection is not promised.

```kotlin
data class Point(val x: Int)

fun sortPointsByX(points: List<Point>): List<Point> =
    points.sortedWith(compareBy<Point> { it.x })

fun comparatorDemo(): List<Int> {
    val minPoint = Point(Int.MIN_VALUE)
    val maxPoint = Point(Int.MAX_VALUE)
    // Deliberately broken counterexample; never pass this to a sort.
    val broken = Comparator<Point> { left, right -> left.x - right.x }
    check(broken.compare(minPoint, maxPoint) == 1)
    val safe = listOf(
        Comparator<Point> { left, right -> left.x.compareTo(right.x) },
        Comparator<Point> { left, right -> Integer.compare(left.x, right.x) },
        Comparator<Point> { left, right -> compareValues(left.x, right.x) },
        compareBy<Point> { it.x }
    )
    check(safe.all { it.compare(minPoint, maxPoint) < 0 })
    return sortPointsByX(listOf(maxPoint, Point(0), minPoint)).map { it.x }
}
```

**Dry run** of `comparatorDemo()`:

| Phase | Result |
|---|---|
| Compare `minPoint=MIN`, `maxPoint=MAX` using `broken` | `+1`, the wrong sign |
| Compare using each comparator in `safe` | negative, the correct sign |
| Sort `[MAX,0,MIN]` with `sortPointsByX` | `[-2147483648,0,2147483647]` ✓ |

**⏱️ Complexity.** Each integer comparison is O(1); sorting `n` points takes
O(n log n) comparisons and O(n) additional storage for the returned list.

> ⚠️ Use `compareTo` or `compareBy`, not subtraction. Hand-written floating-point
> branches must handle NaN consistently; standard floating-point comparators do.
> Returning only `0`/`1` or reading mutable external state can also violate the contract.

> 🏭 **Where this is actually used.** Sorting records and ordered sets/maps depend on
the same contract; a wrong comparator can misorder results or collapse distinct keys.

> 📖 **Go deeper:** [Kotlin · Collection ordering](https://kotlinlang.org/docs/collection-ordering.html) ·
> [Java · Arrays.sort contract](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/Arrays.html)


---

## 🎨 Custom-sort problems

### Sort Colors — the Dutch National Flag

#### In one line
Sort an array of only `{0, 1, 2}` **in one pass, in place** by maintaining three
regions with three pointers — a 3-way partition.

> 🌍 **Real-world analogy.** Sort red, white and blue counters on a table. Push red
ones left and blue ones right; inspect any counter brought back from the right
before moving on. The unexamined middle shrinks until nothing remains.

#### 🧠 Why it works — the loop invariant
Maintain four regions with pointers `low`, `mid`, `high`:

> **Invariant, always true:**
> - `nums[0, low)` are all **0** (settled)
> - `nums[low, mid)` are all **1** (settled)
> - `nums[mid, high]` are **unknown** (still to process)
> - `nums[high+1, n)` are all **2** (settled), where `n = nums.size`

Process `nums[mid]`:
- `== 0` → swap into the 1-region's left edge: `swap(low, mid); low++; mid++`.
- `== 1` → already in place: `mid++`.
- `== 2` → swap to the far right: `swap(mid, high); high--` — **do not advance
  `mid`**, because the element swapped *in* from the right is still unknown.

The unknown region `[mid, high]` shrinks every iteration, so the loop terminates and
the invariant guarantees correctness when `mid > high`.

```mermaid
flowchart LR
    subgraph array
    Z["0 0 0"] --- O["1 1"] --- U["? ? ?"] --- T["2 2"]
    end
    Z -.->|"[0, low)"| Z
    O -.->|"[low, mid)"| O
    U -.->|"[mid, high]"| U
    T -.->|"(high, n)"| T
```

```kotlin
// LC 75 — Sort Colors
fun sortColors(nums: IntArray) {
    var low = 0; var mid = 0; var high = nums.size - 1
    while (mid <= high) {
        when (nums[mid]) {
            0 -> { nums.swap(low, mid); low++; mid++ }
            1 -> mid++
            else -> { nums.swap(mid, high); high-- }   // 2: don't advance mid!
        }
    }
}
private fun IntArray.swap(i: Int, j: Int) {
    val saved = this[i]; this[i] = this[j]; this[j] = saved
}
```

**Dry run** on `[2,0,2,1,1,0]`:

| low | mid | high | array | action |
|-----|-----|------|-------|--------|
| 0 | 0 | 5 | `2 0 2 1 1 0` | `nums[mid]=2` → swap(0,5), high=4 |
| 0 | 0 | 4 | `0 0 2 1 1 2` | `nums[mid]=0` → swap(0,0), low=1, mid=1 |
| 1 | 1 | 4 | `0 0 2 1 1 2` | `nums[mid]=0` → swap(1,1), low=2, mid=2 |
| 2 | 2 | 4 | `0 0 2 1 1 2` | `nums[mid]=2` → swap(2,4), high=3 |
| 2 | 2 | 3 | `0 0 1 1 2 2` | `nums[mid]=1` → mid=3 |
| 2 | 3 | 3 | `0 0 1 1 2 2` | `nums[mid]=1` → mid=4 |
| 2 | 4 | 3 | `0 0 1 1 2 2` | `mid>high` → **done** ✓ |

**⏱️** O(n) time, O(1) space, one pass. The same 3-way partition speeds up quicksort
on duplicate-heavy inputs.

> 🏭 **Where this is actually used.** Three-way quicksort and quickselect avoid
reprocessing large groups of equal keys by settling the whole equal region at once.

---

### Largest Number — the concatenation comparator

#### In one line
To make the **largest number** by concatenating the inputs, sort strings by the
comparator "`a` before `b` iff `a+b > b+a`."

> 🌍 **Real-world analogy.** Arrange numbered tiles to display the largest possible
number. For any two neighbouring tiles, compare the two possible joined readings;
the better pair order stays better regardless of the tiles outside the pair.

#### 🧠 Why it works — and why that comparator is a *valid total order*
We want an ordering of the number-strings whose concatenation is maximal. The greedy
claim: string `a` should precede `b` exactly when the concatenation `a+b` (as a
number) is **larger** than `b+a`. Comparing `a+b` vs `b+a` neatly cancels the "length"
problem that ordinary string order misses: descending string order puts `"30"`
before `"3"`, but `"330" > "303"`, so concatenation needs `"3"` first.

**Why it's a genuine total order (transitive):** define `a ⪰ b` iff `a+b ≥ b+a`. The
key fact is that this is equivalent to comparing the **infinite repetitions**
`aaaa…` vs `bbbb…` — i.e. the real numbers `0.a̅` and `0.b̅` formed by repeating each
digit-string forever. Real numbers are totally ordered and transitivity is
inherited. Different strings can tie (`"12"` and `"1212"`), which is permitted.

Swapping an out-of-order adjacent pair increases the result, proving optimality.

The input here is non-empty and contains only non-negative integers, as required
by this digit-concatenation problem.

```kotlin
// LC 179 — Largest Number
fun largestNumber(nums: IntArray): String {
    val strings = nums.map { it.toString() }
        .sortedWith(Comparator { first, second -> (second + first).compareTo(first + second) })  // DESC by concat
    return if (strings[0] == "0") "0"              // all zeros → "0", not "000"
           else strings.joinToString("")
}
```

**Dry run** on `[3, 30, 34, 5, 9]`: compare `"9"+"5"="95"` vs `"5"+"9"="59"` → 9 first;
`"34"+"3"="343"` vs `"3"+"34"="334"` → 34 first; final order `9, 5, 34, 3, 30` →
`"9534330"` ✓.

**⏱️ Complexity.** O(n log n · d) time and O(n·d) storage, where `d` bounds the
number of digits per value: each comparison constructs and compares concatenations.

> ⚠️ **Edge case:** input `[0, 0]` → sorted `"0","0"` → naive join `"00"`. Guard: if the
> largest string starts with `"0"`, the answer is `"0"`.

> 🏭 **Where this is actually used.** This is a specialised numeric-label arrangement
task, not a normal numeric or alphabetical sort; the objective determines the order.

> 📖 **Go deeper:** [Kotlin · Custom ordering](https://kotlinlang.org/docs/collection-ordering.html)

---

### The rest of the custom-sort family

#### [451 · Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) — Medium

- **What it asks.** Rearrange a string so more frequent characters come first.
- **Signal.** The key belongs to a character's total count, not its position.
- **Approach.** Count occurrences, then put each distinct character in the bucket
  indexed by its count. Visit buckets from largest to smallest and emit each
  character that many times. This groups equal characters and places every more
  frequent group before a less frequent one. Sorting by count works too; a
  character tie-break is optional, not part of the required order.
- **Complexity.** O(n) time and O(n) space with buckets, including the output.

#### [347 · Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) ⭐ — Medium

- **What it asks.** Return the `k` most frequent values in an array.
- **Signal.** Rank by occurrence count, not by numeric value.
- **Approach.** Count each value and place it in the bucket for that frequency.
  Counts cannot exceed the input length, so scan buckets downwards and take values
  until `k` have been collected. Every skipped lower bucket has no better
  candidate. Alternatively, a size-`k` min-heap drops the least frequent retained
  candidate whenever a better one arrives.
- **Complexity.** Expected O(n) time with hashing and buckets, O(n) space;
  heap selection costs O(u log k) after counting `u` distinct values.

#### [1122 · Relative Sort Array](https://leetcode.com/problems/relative-sort-array/) — Easy

- **What it asks.** Order one array by a supplied priority order, then put unlisted
  values at the end in ascending order.
- **Signal.** The required order differs from ordinary numeric order.
- **Approach.** Map priority values to ranks. Compare listed values by rank;
  listed values always precede unlisted ones, and two unlisted values compare
  numerically. Separating these cases keeps the two groups disjoint without a
  made-up large offset. In Kotlin, `rank[x] ?: fallback` means use the fallback
  only when the map lookup is null; it does not make an unsafe fallback safe.
- **Complexity.** O(n log n + r) time, O(n + r) space including sort storage.
- **Watch out.** `BIG + x` can overflow or collide with a legitimate rank.

#### [406 · Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) — Medium

- **What it asks.** Rebuild a queue where each person's `k` says how many
  taller-or-equal people must stand ahead of them.
- **Signal.** Shorter people do not affect a taller person's requirement.
- **Approach.** Sort height descending, then `k` ascending. Insert each person at
  index `k`: everyone already placed is tall enough to count, so exactly `k`
  qualifying people precede them. Later shorter insertions cannot alter that
  count. Equal heights need increasing `k` because equals count each other.
  See the [greedy explanation](16-greedy.md#queue-reconstruction-by-height-406--tallest-first).
- **Complexity.** O(n²) time for list insertions, O(n) space.

#### [274 · H-Index](https://leetcode.com/problems/h-index/) — Medium

- **What it asks.** Find the largest `h` such that at least `h` papers have at
  least `h` citations each.
- **Signal.** A sorted prefix can certify a threshold for several values at once.
- **Approach.** Sort citation counts descending. At zero-based index `i`, there
  are `i+1` papers in the prefix, each with at least `citations[i]` citations.
  Therefore `citations[i] >= i+1` certifies `h=i+1`. Keep the largest certified
  count, or zero if none qualifies; the answer is a paper count, not an index.
- **Complexity.** O(n log n) time; O(n) space if sorting a copy.

#### [324 · Wiggle Sort II](https://leetcode.com/problems/wiggle-sort-ii/) — Medium

- **What it asks.** Rearrange values into strict alternating low/high order.
- **Signal.** You need separated small and large groups, not a fully sorted result.
- **Approach.** A sorting solution splits the ordered values into lower and upper
  halves, taking from each half backwards into even and odd positions. Reversing
  both halves separates repeated boundary values instead of pairing them together.
  An expected-linear solution selects the median, then three-way partitions using
  a virtual index order that fills odd positions before even ones.
- **Complexity.** O(n log n) time and O(n) space for the sorting solution;
  expected O(n) time and O(1) extra space for virtual-index partitioning.
- **Watch out.** Strict inequalities require an input admitting such an arrangement.

**⭐ Must-do core:** Top K Frequent Elements (347).

> 🔗 **From scalar keys to 2D ranges:** Custom comparators really shine when each item has *two* coordinates — a `start` and an `end`. Choosing which endpoint to sort by turns messy range-overlap puzzles into a single linear sweep.

---

## 📅 Intervals — a first-class topic

Intervals are the highest-frequency "sorting unlocks it" family in big-tech loops.
**One decision dominates everything: sort by *start* or sort by *end*?**

**In one line.** An interval describes every point between two endpoints; the
task decides whether those endpoints themselves belong to the range.

> 🌍 **Real-world analogy.** Lay appointment slips along a clock face. Joining
overlapping slips finds busy blocks; selecting slips that finish earliest fits
the most appointments. Those are different goals and need different choices.

```mermaid
flowchart TD
    Q["Interval problem"] --> A{"What do you need?"}
    A -->|"combine / detect overlaps"| S1["Sort by START<br/>merge, insert, min rooms"]
    A -->|"keep the most / remove the fewest"| S2["Sort by END<br/>greedy activity selection"]
    S1 --> R1["Merge Intervals, Insert Interval,<br/>Meeting Rooms II"]
    S2 --> R2["Non-overlapping Intervals,<br/>Min Arrows to Burst Balloons (452)"]
```

> 🤔 **In plain English**

| Sort key | Why | Unlocks |
|----------|-----|---------|
| **by start** | Compare each start with a running end or room availability | Merge / Insert / Meeting Rooms |
| **by end** | The interval that **finishes first** leaves the most room → greedy | Max non-overlapping set / min removals |

---

### Merge Intervals

#### In one line
Sort by start; then sweep, extending the current interval whenever the next one
overlaps, otherwise closing it off.

> 🌍 **Real-world analogy.** Overlay strips marking busy times on a paper calendar.
Keep extending the current strip until the next one starts beyond its end; that
gap means the busy block is finished.

#### 🧠 Why it works — the invariant
After sorting by start, **any interval that overlaps the current merged block must
start within it** (because everything after is start-sorted). So a single pass
suffices: keep a "current" interval; if the next `start ≤ current.end`, they overlap →
extend `current.end = max(current.end, next.end)`; else emit `current` and start
fresh. Sorting means you never have to look backwards.

```kotlin
// LC 56 — Merge Intervals
fun merge(intervals: Array<IntArray>): Array<IntArray> {
    if (intervals.isEmpty()) return emptyArray()
    intervals.sortBy { it[0] }                       // sort by START
    val merged = ArrayList<IntArray>()
    var current = intervals[0].clone()
    for (i in 1 until intervals.size) {
        val next = intervals[i]
        if (next[0] <= current[1]) current[1] = maxOf(current[1], next[1])  // overlap → extend
        else { merged.add(current); current = next.clone() }                // gap → close & reopen
    }
    merged.add(current)
    return merged.toTypedArray()
}
```

**Dry run** on `[[1,3],[2,6],[8,10],[15,18]]` (already start-sorted):

| i | next | `current` before | overlap? | `current` after |
|---|------|-----------|----------|-----------|
| 1 | `[2,6]` | `[1,3]` | `2≤3` yes | `[1,6]` |
| 2 | `[8,10]` | `[1,6]` | `8≤6` no | emit `[1,6]`, `current`=`[8,10]` |
| 3 | `[15,18]` | `[8,10]` | `15≤10` no | emit `[8,10]`, `current`=`[15,18]` |

→ emit `[15,18]`. Result `[[1,6],[8,10],[15,18]]` ✓.
**⏱️** O(n log n) sort + O(n) sweep, O(n) storage including output and object sort.

> ⚠️ **Overlap test:** use `next.start <= current.end`. Whether *touching* intervals
> (`[1,2]`,`[2,3]`) merge depends on the problem's closed/open convention — clarify it.

> 🏭 **Where this is actually used.** Calendar software combines overlapping
bookings into busy blocks before displaying availability.

---

### Insert Interval

#### In one line
Into an **already-sorted, non-overlapping** list, splice one new interval in three
phases: copy those entirely before it, merge all that overlap it, copy those entirely
after.

> 🌍 **Real-world analogy.** Insert a new strip into an already tidy calendar. Leave
earlier strips untouched, join only those the new strip reaches, then copy the
later strips without comparing them again.

#### 🧠 Why it works
Because the list is pre-sorted and disjoint, the intervals overlapping the newcomer
form a **contiguous run**. Walk once: (1) intervals ending before `newStart` are
untouched; (2) intervals overlapping (`start ≤ newEnd && end ≥ newStart`) get absorbed
by expanding `newInterval` to the min-start/max-end; (3) the rest are copied after. O(n), no
sort needed.

```kotlin
// LC 57 — Insert Interval
fun insert(intervals: Array<IntArray>, newInterval: IntArray): Array<IntArray> {
    val inserted = ArrayList<IntArray>()
    var i = 0; val n = intervals.size
    while (i < n && intervals[i][1] < newInterval[0]) inserted.add(intervals[i++])  // before
    while (i < n && intervals[i][0] <= newInterval[1]) {                            // overlap
        newInterval[0] = minOf(newInterval[0], intervals[i][0])
        newInterval[1] = maxOf(newInterval[1], intervals[i][1])
        i++
    }
    inserted.add(newInterval)
    while (i < n) inserted.add(intervals[i++])                                      // after
    return inserted.toTypedArray()
}
```

**Dry run** on `intervals=[[1,2],[4,5],[7,9]]`, `newInterval=[3,6]`:

| Interval | `newInterval` before | Decision | `newInterval` after | `inserted` |
|---|---|---|---|---|
| `[1,2]` | `[3,6]` | copy before | `[3,6]` | `[[1,2]]` |
| `[4,5]` | `[3,6]` | absorb overlap | `[3,6]` | `[[1,2]]` |
| `[7,9]` | `[3,6]` | append `newInterval`, then copy after | `[3,6]` | `[[1,2],[3,6],[7,9]]` ✓ |

**⏱️** O(n), O(n) output. The three-phase structure is the whole trick — recognise the
"already sorted, insert one" shape.

> 🏭 **Where this is actually used.** An availability cache can incorporate one new
booking without sorting its existing disjoint busy blocks again.

---

### Non-overlapping Intervals — greedy by earliest end

#### In one line
To remove the **fewest** intervals so none overlap, greedily **keep the interval that
ends earliest** at each step.

> 🌍 **Real-world analogy.** Choose talks to attend without clashes. When two talks
compete for the next slot, leaving earlier cannot block a later talk that leaving
later would have allowed; the exchange proof makes that intuition precise.

#### 🧠 Why it works — the exchange argument
This is **activity selection**. Sort by **end**. Scan; keep an interval iff its start
is `≥` the end of the last kept one; otherwise it overlaps and must be removed.

**Proof (exchange):** Let `OPT` be an optimal set of kept (non-overlapping) intervals, ordered by start/end time.
Consider the greedy's first choice `g` — the interval with the **globally earliest
end**. If `OPT` doesn't contain `g`, take `OPT`'s first interval `o` (also earliest-end
in `OPT`) and swap it for `g`. Since `g.end ≤ o.end`, and every remaining interval in `OPT` starts at or after `o.end`, `g` cannot overlap with any later interval in `OPT`, so the swapped set is still valid and **the same size**.

Repeat down the line: greedy matches OPT at every step, so greedy is optimal.
"Earliest finish leaves the most room for everyone after" is the intuition.

```kotlin
// LC 435 — Non-overlapping Intervals: min removals to make the rest disjoint
fun eraseOverlapIntervals(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[1] }                       // sort by END
    var kept = 1
    var lastEnd = intervals[0][1]
    for (i in 1 until intervals.size) {
        if (intervals[i][0] >= lastEnd) {            // no overlap → keep it
            kept++
            lastEnd = intervals[i][1]
        }                                            // else: overlaps → remove (skip)
    }
    return intervals.size - kept
}
```

**⏱️** O(n log n) time, O(n) sort workspace on Kotlin/JVM. The sibling **Minimum
Arrows to Burst Balloons** (LC 452) also sorts by end, but shoots at the earliest
end and starts a new arrow only when `start > arrow`: touching balloons share an
arrow. Do not copy the `>=` test from activity selection.

> 🏭 **Where this is actually used.** Unweighted meeting-room booking uses this
selection rule when the goal is to accept the greatest number of compatible requests.


---

### Meeting Rooms I / II

#### In one line
**I:** can one person attend all meetings? Sort by start, check no adjacent overlap.
**II:** minimum rooms = the **maximum number of meetings in progress at any instant**.

> 🌍 **Real-world analogy.** At a venue, keep one return-time ticket per room. Give
the next group the earliest free room; if even that room is still occupied, every
other room is busy too and another room is necessary.

Meetings below have positive duration and use `[start,end)`: the room is free at
`end`. Empty input is allowed; zero-duration ranges are not meetings in this model.

#### 🧠 Why it works — two equivalent lenses on Meeting Rooms II
The answer is the **peak concurrency**. Two standard formulations:

**(a) Min-heap of room-availability times.** Sort meetings by start. Keep one latest
end time per room allocated so far. For each meeting, if the earliest availability
(`heap.peek()`) is `≤` this start, reuse that room (`poll` then push the new end);
otherwise allocate another room. Because heap size grows only when every allocated
room is busy, its final size equals the peak number of rooms required.

It may still contain availability times for rooms that are idle *now*, so it is
not literally the set of ongoing meetings.

**(b) Sweep line / difference array.** A start is a `+1` event, an end is a `−1`
event. Sort all events by time (ties: process `−1` **before** `+1` so a meeting ending
exactly when another starts shares a room). Sweep, keeping a running sum; the **max
running sum** is the answer.

```mermaid
flowchart LR
    A["starts: 0, 5, 15<br/>ends: 30, 10, 20"] --> B["events sorted:<br/>+0 +5 -10 +15 -20 -30"]
    B --> C["running: 1 → 2 → 1 → 2 → 1 → 0"]
    C --> D["max = 2 rooms"]
```

```kotlin
// LC 253 — Meeting Rooms II, heap formulation
fun minMeetingRooms(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[0] }                       // by START
    val endHeap = java.util.PriorityQueue<Int>()     // min-heap of end times
    for (meeting in intervals) {
        if (endHeap.isNotEmpty() && endHeap.peek() <= meeting[0]) endHeap.poll()  // free a room
        endHeap.add(meeting[1])
    }
    return endHeap.size
}

// Sweep-line / difference-array formulation (also great for "car pooling"):
fun minMeetingRoomsSweep(intervals: Array<IntArray>): Int {
    val starts = intervals.map { it[0] }.sorted()
    val ends = intervals.map { it[1] }.sorted()
    var rooms = 0; var maxRooms = 0; var event = 0
    for (start in starts) {
        while (event < ends.size && ends[event] <= start) { rooms--; event++ }  // ends before this start free up
        rooms++; maxRooms = maxOf(maxRooms, rooms)
    }
    return maxRooms
}
```

**⏱️** Both O(n log n). Allocated heap size / running-sum peak = rooms. The heap version
cross-links to **[12 · Heaps](12-heaps-and-priority-queues.md)**. Both use O(n) space.

> 🏭 **Where this is actually used.** Meeting-room capacity planning sizes the room
pool by peak demand, rather than by the total number of bookings in a day.


---

### Interval List Intersection — two pointers

#### In one line
Given **two** start-sorted, internally disjoint lists of closed intervals, find
their overlaps by advancing whichever pointer's interval **ends first**.

> 🌍 **Real-world analogy.** Slide two strips of marked availability beside each
other. Record their shared part; once one strip ends, only the next strip on that
side can add any new overlap.

#### 🧠 Why it works
For `firstList[i]` and `secondList[j]`, their intersection is `[max(starts), min(ends)]` — valid iff
`max(starts) ≤ min(ends)`. After recording it, advance the pointer whose interval
**ends sooner**, because that interval can't intersect anything later in the other
list. Both lists are sorted, so the two pointers only move forward → O(m + n).

```kotlin
// LC 986 — Interval List Intersections
fun intervalIntersection(firstList: Array<IntArray>, secondList: Array<IntArray>): Array<IntArray> {
    val intersections = ArrayList<IntArray>()
    var i = 0; var j = 0
    while (i < firstList.size && j < secondList.size) {
        val low = maxOf(firstList[i][0], secondList[j][0])
        val high = minOf(firstList[i][1], secondList[j][1])
        if (low <= high) intersections.add(intArrayOf(low, high))  // real overlap
        if (firstList[i][1] < secondList[j][1]) i++ else j++       // drop the one that ends first
    }
    return intersections.toTypedArray()
}
```

**Dry run** on `firstList=[[1,3],[5,7]]`, `secondList=[[2,6]]`:

| `i,j` | `low,high` | Decision | `intersections` |
|---|---|---|---|
| `0,0` | `2,3` | accept overlap; advance `i` | `[[2,3]]` |
| `1,0` | `5,6` | accept overlap; advance `j` | `[[2,3],[5,6]]` ✓ |

**⏱️** O(m + n) time, O(1) auxiliary space beyond output. Each pointer only moves
forward; this is the interval cousin of the [two-pointer merge](06-two-pointers-and-sliding-window.md).

> 🏭 **Where this is actually used.** Booking systems intersect two already-merged
availability lists to find times when both resources are available.

---

### Employee Free Time

#### In one line
Flatten **all** employees' busy intervals, sort by start, **merge**, and the **gaps
between merged blocks** are the common free time.

> 🌍 **Real-world analogy.** Shade everyone's busy periods on the same wall calendar.
Only unshaded gaps between the shaded blocks are finite windows when everyone is free.

#### 🧠 Why it works
"Everyone is free" = "no one is busy." Pool every interval from every employee, merge
them (Merge Intervals above); whenever the next start is beyond the running `end`, the gap is
an interval nobody is busy in → common free time. Sorting is what makes the gaps visible.

```kotlin
// LC 759 — Employee Free Time (schedule: list of each employee's busy intervals)
fun employeeFreeTime(schedule: List<List<IntArray>>): List<IntArray> {
    val all = schedule.flatten().sortedBy { it[0] }
    if (all.isEmpty()) return emptyList()  // no bounded gaps between busy blocks
    val free = ArrayList<IntArray>()
    var end = all[0][1]
    for (interval in all) {
        if (interval[0] > end) free.add(intArrayOf(end, interval[0]))   // a gap = common free time
        end = maxOf(end, interval[1])
    }
    return free
}
```

**Dry run** on `schedule=[[[1,2],[5,6]],[[2,3]]]`:

| `interval` in start order | `end` before | Decision | `end` after | `free` |
|---|---|---|---|---|
| `[1,2]` | 2 | same initial block | 2 | `[]` |
| `[2,3]` | 2 | extend busy block | 3 | `[]` |
| `[5,6]` | 3 | record gap, start next block | 6 | `[[3,5]]` ✓ |

**⏱️** O(n log n) time, O(n) space for `n` total busy intervals. A min-heap merge
across the `k` already-sorted lists gets the same result in O(n log k).

> 🏭 **Where this is actually used.** Team calendar booking finds common free windows
by merging everyone's busy periods, not by summing their individual free time.

> 📖 **Go deeper:** [Interval scheduling](https://en.wikipedia.org/wiki/Interval_scheduling) ·
> [Heap merging](12-heaps-and-priority-queues.md)

---

## 🧹 Sweep line / event-based counting

### In one line
Turn interval endpoints into **`+1` / `−1` events on a timeline**, sort the events,
and sweep left-to-right maintaining a running count — the general tool behind rooms,
platforms, car pooling, and skylines.

> 🌍 **Real-world analogy.** A door attendant records people entering and leaving
a hall. Add arrivals and subtract departures in time order; the largest running
total tells you the busiest moment, without following each person around.

### 🧠 Why it works
Any "how many things are simultaneously active?" question is a **prefix sum over
events**. `+1` at each start, `−1` at each end; the running total *is* the active count
at every moment, and its **maximum** is the peak concurrency. When the coordinate
space is small and fixed, skip sorting with a **difference array**: add to the
start position, subtract from the end position, then take a prefix sum.

The Kotlin loop below uses **destructuring**: `(passengers, from, to)` names the first
three entries of each trip array.

```kotlin
// LC 1094 — Car Pooling: capacity check via difference array over stops (0..1000)
fun carPooling(trips: Array<IntArray>, capacity: Int): Boolean {
    val difference = IntArray(1001)
    for ((passengers, from, to) in trips) {
        difference[from] += passengers  // passengers board
        difference[to] -= passengers    // and get off (they're gone AT 'to')
    }
    var onboard = 0
    for (delta in difference) {
        onboard += delta
        if (onboard > capacity) return false
    }
    return true
}
```

**Dry run** on `trips=[[2,1,5],[3,3,7]]`, `capacity=4`:

| Stop | Non-zero `difference` entry | `onboard` after event | Decision |
|---|---|---|---|
| 1 | `+2` | 2 | continue |
| 3 | `+3` | 5 | exceeds 4; return `false` ✓ |

The later entries at stops 5 and 7 are `-2` and `-3`; this call returns before
reaching them. **⏱️ Complexity:** O(n + R) time and O(R) space for `R=1001` stops.

| Problem | LC | Event | Answer is |
|---------|----|-------|-----------|
| [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) | 253 | +1 start, −1 end | max running sum |
| [Car Pooling](https://leetcode.com/problems/car-pooling/) | 1094 | +num board, −num drop | any sum > capacity? |
| Minimum Platforms | (GfG classic) | +1 arrival, −1 departure | max running sum |
| [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | 218 | building edges | max-heap of active heights → key changes |

> 💡 **Ties matter.** Decide whether an interval that *ends* exactly when another
> *starts* counts as overlapping. Convention: process **`−1` (end) before `+1`
> (start)** at the same timestamp when touching should *not* overlap (they can share a
> room / platform). The **Skyline** problem needs a max-heap of active heights and is
> covered with heaps in **[12](12-heaps-and-priority-queues.md)**.

> 🏭 **Where this is actually used.** Booking systems track peak occupancy with
endpoint events; CPU (central processing unit) scheduling simulations similarly
process ordered arrivals and completions to track resource occupancy.

> 📖 **Go deeper:** [Interval problems](https://en.wikipedia.org/wiki/Interval_scheduling) ·
> [Active sets with heaps](12-heaps-and-priority-queues.md)

---

## 📋 Problem set — Sorting & Intervals

Order: easy → hard. ⭐ = must-do (high frequency in big-tech loops).

### 🧩 Worked: 1. Merge Intervals ⭐

🔗 **[LeetCode 56 · Merge Intervals](https://leetcode.com/problems/merge-intervals/)** — *Medium*

**Medium · the canonical "sort by start" problem — everything else is a variant.**

> 🌍 **Real-world framing:** Collapse overlapping calendar bookings into busy blocks.

- **Restate:** given intervals, combine every set that overlaps into one.
- **Expected answer:** a list of disjoint intervals covering the same points. For
  `[[1,3],[2,6],[8,10]]`, return `[[1,6],[8,10]]`.
- **Trigger:** "overlapping intervals", "combine ranges."
- **Brute force:** repeatedly scan all pairs, merge any overlapping pair, restart —
  O(n²) or worse.
- **Key insight:** **sort by start** → keep one running merged block; a later
  start beyond that block's end makes the gap final.
- **Solution / dry run / complexity:** see [Merge Intervals](#merge-intervals) above.
  O(n log n).

**Step-by-step** on `[[1,3],[2,6],[8,10]]`:

| Next interval | `current` after decision | Decision | `merged` |
|---|---|---|---|
| `[1,3]` | `[1,3]` | initialise `current` | `[]` |
| `[2,6]` | `[1,6]` | extend because `2 <= 3` | `[]` |
| `[8,10]` | `[8,10]` | append old `current`; start a new block | `[[1,6]]` |

Append the final `current`; return `[[1,6],[8,10]]` ✓. The code holds the unfinished
block outside `merged`, rather than updating an already-emitted output row.

**Code map:** sort once; keep the last merged interval; compare only the next
start with the last end; extend or append. A sweep-line event count is useful for
**how many** intervals overlap, but it is unnecessary when the output must contain
the merged ranges themselves.

- **Variants:** Insert Interval (57) starts with disjoint sorted ranges, so only
  the newcomer needs merging. Merging intervals from `k` sorted lists uses a
  heap to expose the next start. **Remove Covered Intervals** (1288) sorts start
  ascending/end descending so a running maximum end identifies covered ranges.
  **Interval List Intersections** (986) returns only the coverage shared by two lists.

---

### 🧩 Worked: 2. Sort Colors (Dutch National Flag) ⭐

🔗 **[LeetCode 75 · Sort Colors](https://leetcode.com/problems/sort-colors/)** — *Medium*

**Medium · the one-pass in-place 3-way partition every interviewer loves.**

> 🌍 **Real-world framing:** Sort three colours of counters without making extra piles.

- **Restate:** sort an array of `0/1/2` in place, one pass, O(1) space.
- **Expected answer:** mutate the same array into non-decreasing order. For
  `[2,0,2,1,1,0]`, the array becomes `[0,0,1,1,2,2]`.
- **Trigger:** "only three distinct values", "in place", "one pass", "follow-up:
  don't just count."
- **Brute force:** counting sort — tally 0s/1s/2s, overwrite. Two passes; the
  interviewer will ask for **one**.
- **Key insight:** three pointers partition into `<pivot / ==pivot / >pivot`; the
  `==2` branch must **not** advance `mid`, because its incoming value is unexamined.
- **Solution / dry run / complexity:** see [Dutch National Flag](#sort-colors--the-dutch-national-flag).
  O(n)/O(1).

**Pointer trace** on `[2,0,2,1,1,0]`:

| `low, mid, high` before | `nums[mid]` | Action | `nums` after |
|---|---:|---|---|
| `0,0,5` | 2 | swap `mid` with `high`; decrement `high` | `[0,0,2,1,1,2]` |
| `0,0,4` | 0 | swap with `low`; increment both | `[0,0,2,1,1,2]` |
| `1,1,4` | 0 | swap with `low`; increment both | `[0,0,2,1,1,2]` |
| `2,2,4` | 2 | swap with `high`; decrement `high` | `[0,0,1,1,2,2]` |
| `2,2,3` | 1 | increment `mid` | `[0,0,1,1,2,2]` |
| `2,3,3` | 1 | increment `mid`; stop | `[0,0,1,1,2,2]` |

Finished: `nums=[0,0,1,1,2,2]` ✓.

The important line is the `2` case: do **not** advance `mid`, because the value
swapped in from `high` has not been classified yet. Counting sort is simpler and
also `O(n)`, but it takes two passes and does not teach the one-pass partition
used inside quicksort and quickselect.

- **Variants:** three-way quicksort settles all values equal to a chosen pivot
  before recursing. **Wiggle Sort II** (324) partitions around a selected median
  in virtual index order so large values occupy alternating positions.

---

### 🧩 Worked: 3. Kth Largest Element in an Array ⭐

🔗 **[LeetCode 215 · Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/)** — *Medium*

**Medium · Quickselect — the average-O(n) selection every "top-k" question rests on.**

> 🌍 **Real-world framing:** Find the second-tallest person without ordering the whole queue.

- **Restate:** return the k-th largest value (not the k-th distinct).
- **Expected answer:** one value. For `[3,2,1,5,6,4]` with `k=2`, return `5`.
- **Trigger:** "k-th largest/smallest", "median", "top k" *without* needing them
  ordered.
- **Brute force:** sort, index `n − k` → O(n log n). Acceptable but beatable.
- **Key insight:** **partition once, recurse into only the side holding rank
  `n − k`** → expected O(n).
- **Solution / complexity:** see [Quickselect](#-quickselect--the-k-th-order-statistic-in-on).
  Average O(n), worst O(n²); median-of-medians → worst O(n).

**Dry run** for `numbers=[3,2,1,5,6,4], k=2` → target index `= 6−2 = 4` (the 2nd largest
= value 5):

The random pivots in this particular run are `4`, then `5`:

| `low..high` | `pivot` | `numbers` after `partition3` | `equal` | Decision |
|---|---|---|---|---|
| `0..5` | 4 | `[3,2,1,4,6,5]` | `3..3` | `target > equal.last`; `low=4` |
| `4..5` | 5 | `[3,2,1,4,5,6]` | `4..4` | target in `equal`; return `numbers[4]=5` ✓ |

- **Variants:** **Top K Frequent Elements** (347) ranks frequency counts, so count
  first and bucket or heap those counts. **K Closest Points to Origin** (973)
  partitions by squared distance instead of value. **Kth Largest in a Stream**
  (703) retains a size-`k` min-heap because new values keep arriving.
  **Wiggle Sort II** (324) uses the median to separate alternating low/high positions.

---

### 🧩 Worked: 4. Non-overlapping Intervals ⭐

🔗 **[LeetCode 435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/)** — *Medium*

**Medium · the greedy "sort by END" archetype with a clean exchange-argument proof.**

> 🌍 **Real-world framing:** Cancel as few clashing appointments as possible.

- **Restate:** remove the fewest intervals so the remainder don't overlap.
- **Expected answer:** the minimum removal **count**, not the remaining intervals.
  For `[[1,2],[2,3],[3,4],[1,3]]`, return `1`.
- **Trigger:** "minimum removals", "maximum non-overlapping set", "activities."
- **Brute force:** try every subset, check disjointness — exponential.
- **Key insight:** **sort by end**, greedily keep an interval whenever its start ≥ the
  last kept end. Earliest finish leaves maximal room (provably optimal — see the
  [exchange argument](#non-overlapping-intervals--greedy-by-earliest-end)).
- **Solution / complexity:** above. O(n log n).

**Dry run** on `[[1,2],[2,3],[3,4],[1,3]]` sorted by end → `[1,2],[2,3],[1,3],[3,4]`:

| interval | start ≥ lastEnd? | action | lastEnd | kept |
|----------|------------------|--------|---------|------|
| `[1,2]` | — | keep | 2 | 1 |
| `[2,3]` | `2≥2` ✓ | keep | 3 | 2 |
| `[1,3]` | `1≥3` ✗ | remove | 3 | 2 |
| `[3,4]` | `3≥3` ✓ | keep | 4 | 3 |

→ return `intervals.size - kept = 4 − 3 = 1` ✓.

- **Variants:** **Minimum Arrows to Burst Balloons** (452) places an arrow at the
  earliest end, starting another only when `start > arrow`; touching balloons
  share an arrow. **Maximum Length of Pair Chain** (646) keeps earliest-ending
  pairs but requires a strict gap between successive pairs.

---

### 🧩 Worked: 5. Meeting Rooms II ⭐

🔗 **[LeetCode 253 · Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/)** — *Medium* · 🔒 Premium

**Medium · peak-concurrency; the heap ↔ sweep-line duality is the teachable moment.**

> 🌍 **Real-world framing:** Work out how many rooms a conference venue must open.

- **Restate:** minimum rooms so no two overlapping meetings share one.
- **Expected answer:** the peak number of simultaneous meetings. For
  `[[0,30],[5,10],[15,20]]`, return `2`.
- **Trigger:** "minimum rooms/servers/platforms", "maximum simultaneous."
- **Brute force:** at each meeting start, count intervals satisfying
  `start <= time < end`; take the maximum — O(n²). Counting all meetings that
  overlap one long meeting is wrong: those shorter meetings may not overlap each other.
- **Key insight:** answer = **max meetings active at once**. Min-heap of end times, or
  split starts/ends and sweep. See [Meeting Rooms II](#meeting-rooms-i--ii).
- **Complexity:** O(n log n).

**Dry run** (heap) on `[[0,30],[5,10],[15,20]]` sorted by start:

| meeting | `endHeap.peek() <= start`? | `endHeap` after (sorted view) | `endHeap.size` |
|---------|--------------------|------------|-------|
| `[0,30]` | empty | `{30}` | 1 |
| `[5,10]` | `30≤5`? no | `{10,30}` | 2 |
| `[15,20]` | `10≤15`? yes → poll 10 | `{20,30}` | 2 |

→ return **2 rooms** ✓.

- **Variants:** **Meeting Rooms I** (252) only asks whether one room suffices.
  **Car Pooling** (1094) weights events by passengers and checks capacity.
  **Minimum Platforms** counts simultaneous trains under its stated tie rule.
  **My Calendar I/II/III** (729/731/732) receives bookings online: reject overlaps,
  reject triple bookings, or report peak overlap, respectively.

---

### 🧩 Worked: 6. Count of Smaller Numbers After Self

🔗 **[LeetCode 315 · Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/)** — *Hard*

**Hard · merge sort's counting twist — the "sorting has a side effect" insight.**

> 🌍 **Real-world framing:** In a queue of priced items, count cheaper items behind each one.

- **Restate:** for each index, how many elements to its right are smaller.
- **Expected answer:** one count per original index. For `[5,2,6,1]`, return
  `[2,1,1,0]`; equal values do **not** count as smaller.
- **Trigger:** "count pairs `i < j` with a condition", "count smaller/greater to the
  right", "count inversions."
- **Brute force:** O(n²) nested loop.
- **Key insight:** it's an **inversion-count** — do a merge sort on *(value, original
  index)*; when an element from the **right** half is merged before left elements
  remain, those left elements are all greater → credit them. A Binary Indexed Tree
  ([Fenwick](20-advanced-data-structures.md)) also solves it in O(n log n).

```kotlin
// LC 315 — Count of Smaller Numbers After Self (merge-sort on indices)
fun countSmaller(nums: IntArray): List<Int> {
    val n = nums.size
    val counts = IntArray(n)
    val indices = IntArray(n) { it }                 // indices, sorted by value as we go
    val buffer = IntArray(n)
    // Sort index ranges, charging each left value for smaller right values.
    fun sort(low: Int, high: Int) {
        if (high - low <= 1) return
        val mid = low + (high - low) / 2
        sort(low, mid); sort(mid, high)
        var i = low; var j = mid; var k = low; var rightPlaced = 0
        while (i < mid && j < high) {
            if (nums[indices[j]] < nums[indices[i]]) {   // right element smaller → it "passes" left
                rightPlaced++; buffer[k++] = indices[j++]
            } else {                                     // left settles: rightPlaced elems were smaller
                counts[indices[i]] += rightPlaced; buffer[k++] = indices[i++]
            }
        }
        while (i < mid) { counts[indices[i]] += rightPlaced; buffer[k++] = indices[i++] }
        while (j < high) buffer[k++] = indices[j++]
        System.arraycopy(buffer, low, indices, low, high - low)
    }
    sort(0, n)
    return counts.toList()
}
```

**Merge-count trace** for `[5,2,6,1]`:

| Merge by value | Right values placed first | `indices` after merge | `counts` |
|---|---|---|---|
| `[5]` with `[2]` | `2` before `5` | `[1,0,2,3]` | `[1,0,0,0]` |
| `[6]` with `[1]` | `1` before `6` | `[1,0,3,2]` | `[1,0,1,0]` |
| `[2,5]` with `[1,6]` | `1` before `2` and `5` | `[3,1,0,2]` | `[2,1,1,0]` |

- **Result:** return `counts.toList() = [2,1,1,0]` ✓. `nums` stays `[5,2,6,1]`; only `indices`
  is reordered, so the counts still refer to original positions.
- **Why the counter is safe:** during a merge, both halves are already sorted.
  Once a right-side value moves before a left-side value, it is smaller than that
  left value; every such moved right value remains smaller for each later left
  value too.
- **Competing algorithms:** a Fenwick tree reaches the same `O(n log n)` bound after coordinate
  compression; merge sort is often easier when the question already looks like an
  inversion count.

- **Complexity:** O(n log n) time, O(n) space. **Why:** each merge charges every left
  element the number of right elements that jumped ahead of it — exactly its smaller-to-the-right count.
- **Variants:** **Reverse Pairs** (493 — count `a[i] > 2·a[j]`, add a count pass before
  merging) widens the values before doubling. **Count of Range Sum** (327) counts
  differences between prefix sums within a range using two moving bounds.
  Plain **inversion count** adds all per-index counts into one `Long` total.

---

### The rest — trigger → insight table

Use these cards as drills: state the input and output before reading the approach.

#### [88 · Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) ⭐ — Easy

- **What it asks.** Merge two sorted arrays into the first array's available
  storage, leaving it sorted.
- **Signal.** Writing the answer must not overwrite unread input.
- **Approach.** Compare the last unconsumed values and write the larger into the
  last free destination slot. It is the largest value still to place, so that
  position is final. Moving backwards consumes spare tail space before reaching
  unread first-array values. Remaining first-array values are already in place
  once the second array is exhausted.
- **Complexity.** O(m+n) time, O(1) extra space.

#### [252 · Meeting Rooms I](https://leetcode.com/problems/meeting-rooms/) 🔒 — Easy

- **What it asks.** Decide whether one person can attend every meeting.
- **Signal.** You need to detect any clash, not count rooms or discard meetings.
- **Approach.** Sort by start and compare neighbouring meetings. If the next start
  is before the previous end, they clash. If every adjacent pair is compatible,
  each meeting ends before the next begins, so all earlier meetings have also
  finished; there cannot be a hidden non-adjacent clash.
- **Complexity.** O(n log n) time, O(n) workspace for Kotlin/JVM object sorting.
- **Watch out.** Under `[start,end)`, an equal end and start do not clash.

#### [905 · Sort Array By Parity](https://leetcode.com/problems/sort-array-by-parity/) — Easy

- **What it asks.** Rearrange an array so even values precede odd values.
- **Signal.** Only membership in two groups matters; neither group needs sorting.
- **Approach.** Scan from the left until an odd value is misplaced, and from the
  right until an even value is misplaced. Swap them, then advance both pointers.
  Every value left behind is in the correct group, and the unclassified middle
  shrinks. No ordering within either group is required.
- **Complexity.** O(n) time because both pointers move only inward, O(1) space.

#### [1122 · Relative Sort Array](https://leetcode.com/problems/relative-sort-array/) — Easy

- **What it asks.** Follow a supplied value-priority list, with unlisted values
  appended in numeric order.
- **Signal.** Some values have explicit ranks while others use the default order.
- **Approach.** Build a rank map and compare in two stages: listed before unlisted,
  then rank for two listed values or numeric value for two unlisted ones.
  Duplicates naturally stay within their value's group. This directly expresses
  the required order without mixing two unrelated ranges into one magic number.
- **Complexity.** O(n log n + r) time, O(n + r) space including sort workspace,
  where `r` is the priority-list length.

#### [57 · Insert Interval](https://leetcode.com/problems/insert-interval/) ⭐ — Medium

- **What it asks.** Insert one interval into a sorted disjoint list, merging any
  overlaps so the result remains sorted and disjoint.
- **Signal.** The existing order is a guarantee, not something to rebuild.
- **Approach.** Copy intervals wholly before the newcomer. Expand its endpoints
  across the contiguous run that overlaps it, append the expanded block, then
  copy everything after it. Once a later start exceeds the expanded end, no
  subsequent interval can overlap. See [the three-phase trace](#insert-interval).
- **Complexity.** O(n) time, O(n) output space; no sorting pass.

#### [179 · Largest Number](https://leetcode.com/problems/largest-number/) ⭐ — Medium

- **What it asks.** Arrange non-negative integers to form the largest concatenated
  number, returned as a string.
- **Signal.** A value's best position depends on its neighbour's digits.
- **Approach.** Compare `a+b` with `b+a` as strings and place the larger joined
  result first. Swapping any adjacent pair that violates this rule improves the
  whole result while leaving the surrounding digits unchanged. The repeated-digit
  argument [above](#largest-number--the-concatenation-comparator) establishes transitivity.
- **Complexity.** O(n log n · d) time, O(n·d) space for at most `d` digits per value.
- **Watch out.** All-zero input returns `"0"`, not a string of repeated zeros.

#### [347 · Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) ⭐ — Medium

- **What it asks.** Find the `k` values occurring most often.
- **Signal.** Frequencies range from one to the input length, even if values are huge.
- **Approach.** Build a frequency map, then group values by their count rather
  than by their numeric value. Scan count buckets downwards until `k` values have
  been chosen. Higher buckets always dominate lower ones, so there is no reason
  to order values inside a bucket. A size-`k` heap is the alternative when you
  prefer not to allocate all frequency buckets.
- **Complexity.** Expected O(n) time with hashing and buckets, O(n) space.

#### [451 · Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) — Medium

- **What it asks.** Return a rearrangement with more frequent characters first.
- **Signal.** Repeated occurrences should form groups ordered by their sizes.
- **Approach.** Count each character, place it into its count bucket, then emit
  buckets from highest count to lowest. Writing each character its counted number
  of times preserves the input's contents; bucket order supplies the required
  frequency order. Alternatively sort distinct characters by count descending,
  rather than repeatedly counting inside a comparator.
- **Complexity.** O(n) time and O(n) space with buckets; sorting adds O(u log u)
  for `u` distinct characters.

#### [406 · Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) — Medium

- **What it asks.** Reconstruct each person's position from their height and count
  of taller-or-equal people ahead.
- **Signal.** A shorter insertion cannot affect a taller person's count.
- **Approach.** Sort tallest first, with equal heights ordered by increasing `k`.
  Place a person at index `k`: every person placed so far qualifies, so exactly
  `k` are ahead. Later shorter people may shift positions but do not change the
  qualifying counts. Equal-height ordering makes each requested insertion index
  valid when it is used.
- **Complexity.** O(n²) time because insertion shifts a list suffix, O(n) space.

#### [452 · Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) ⭐ — Medium

- **What it asks.** Choose the fewest arrow positions that hit every balloon interval.
- **Signal.** One point can cover several overlapping closed intervals.
- **Approach.** Sort by end and shoot at the earliest end. Any solution must hit
  that first interval; moving its arrow to this end cannot lose another interval
  it hit, because all remaining ends are at least as large. Skip intervals
  containing the arrow, then repeat at the next uncovered interval's end.
- **Complexity.** O(n log n) time, O(n) Kotlin/JVM sort workspace.
- **Watch out.** Start a new arrow only when `start > arrow`; equality is covered.

#### [1094 · Car Pooling](https://leetcode.com/problems/car-pooling/) — Medium

- **What it asks.** Decide whether all passenger trips fit within a vehicle's capacity.
- **Signal.** Passenger load changes only at pickup and drop-off stops.
- **Approach.** Add each passenger count at its pickup stop and subtract it at its
  drop-off stop. The prefix sum equals the passengers still onboard because each
  completed trip's addition has been cancelled by its subtraction. Reject as soon
  as that sum exceeds capacity. See [the difference-array code](#-sweep-line--event-based-counting).
- **Complexity.** O(n + R) time, O(R) space for a stop range of size `R`.
- **Watch out.** Drop-offs free seats before pickups at the same stop.

#### [164 · Maximum Gap](https://leetcode.com/problems/maximum-gap/) — Medium

- **What it asks.** Find the largest gap between neighbours in sorted order,
  without paying for a full comparison sort.
- **Signal.** Only gaps matter; internal bucket order need not be recovered.
- **Approach.** For range `max-min` and `n>1`, the largest gap is at least
  `ceil((max-min)/(n-1))`: the `n-1` gaps sum to that range. Use this as a positive
  bucket width. Integer values within one bucket differ by less than the width,
  so compare each non-empty bucket's minimum with the preceding bucket's maximum.
- **Complexity.** O(n) time and space; the width bounds the number of buckets by O(n).
- **Watch out.** Handle fewer than two values or all-equal values with zero;
  compute range and ceiling division in `Long`.

#### [493 · Reverse Pairs](https://leetcode.com/problems/reverse-pairs/) — Hard

- **What it asks.** Count pairs `i<j` for which `a[i] > 2·a[j]`.
- **Signal.** It resembles inversion counting, but the comparison has a scale factor.
- **Approach.** Recursively sort both halves. Before merging, scan left values in
  order and advance a right pointer while the doubled right value is smaller.
  The qualifying right prefix cannot shrink as the left value increases, so each
  cross-half pair is counted once in linear time. Then perform an ordinary merge.
- **Complexity.** O(n log n) time, O(n) space.
- **Watch out.** Widen before doubling: `2L * value`, not `(2 * value).toLong()`.

#### [218 · The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) — Hard

- **What it asks.** Return the outline formed by overlapping rectangular buildings.
- **Signal.** Only building edges can change the visible maximum height.
- **Approach.** Sweep edges in coordinate order while maintaining active heights.
  A max-heap can retain height/end pairs and lazily discard expired entries when
  they reach its top. After processing all events at one coordinate, emit a point
  only if the active maximum changes; this records the outline without redundant
  same-height segments.
- **Complexity.** O(n log n) time, O(n) space; each building enters and leaves once.
- **Watch out.** Arbitrary deletion from Java's `PriorityQueue` is linear;
  use lazy expiration or a counted ordered map instead.

**⭐ Must-do core:** Merge Sorted Array (88), Insert Interval (57), Largest Number
(179), Top K Frequent Elements (347), Minimum Arrows to Burst Balloons (452).

> ⭐ **Study order:** Merge Intervals → Sort Colors → Kth Largest → Non-overlapping →
> Meeting Rooms II first. They cover *sort-by-start*, *3-way partition*, *quickselect*,
> *sort-by-end greedy*, and *sweep/heap* — the five reusable engines of this chapter.

---

## 📚 References & further reading

**Deep dives**
- [Sorting algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Sorting_algorithm) — stability, the comparison lower bound, and the family map.
- [Timsort (Wikipedia)](https://en.wikipedia.org/wiki/Timsort) — the adaptive merge sort behind `Collections.sort` and Kotlin's `sortedBy`.
- [Quicksort (Wikipedia)](https://en.wikipedia.org/wiki/Quicksort) — pivoting and the dual-pivot variant Java uses for primitives.
- [Interval scheduling (Wikipedia)](https://en.wikipedia.org/wiki/Interval_scheduling) — the earliest-finish-time greedy proof for interval problems.

**Visualise it**
- [VisuAlgo · Sorting](https://visualgo.net/en/sorting) — race every comparison sort side by side.
- [USFCA · Comparison sorting](https://www.cs.usfca.edu/~galles/visualization/ComparisonSort.html) — single-step merge / quick / heap sort.

**Kotlin/JVM docs**
- [Kotlin · Collection ordering](https://kotlinlang.org/docs/collection-ordering.html) — `sortedWith`, `compareBy`, `thenBy` for stable custom comparators.
- [Java · Arrays.sort](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/Arrays.html) — primitive vs object sort guarantees (and why one is not stable).

**Practice**
- [NeetCode · Intervals](https://neetcode.io/practice) — the merge / insert / erase-interval pattern set.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 56 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) | [AlgoMonster #56](https://algo.monster/liteproblems/56) | Medium | ⭐ 🧩 Worked — sort by start and extend running block |
| 57 | [Insert Interval](https://leetcode.com/problems/insert-interval/) | [AlgoMonster #57](https://algo.monster/liteproblems/57) | Medium | ⭐ Drill + template — three-phase splice into disjoint sorted intervals |
| 75 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | [AlgoMonster #75](https://algo.monster/liteproblems/75) | Medium | ⭐ 🧩 Worked — one-pass three-way Dutch National Flag partition |
| 88 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | [AlgoMonster #88](https://algo.monster/liteproblems/88) | Easy | ⭐ Drill — backwards three-pointer merge into tail buffer |
| 164 | [Maximum Gap](https://leetcode.com/problems/maximum-gap/) | [AlgoMonster #164](https://algo.monster/liteproblems/164) | Medium | Drill — pigeonhole value buckets comparing adjacent min/max |
| 179 | [Largest Number](https://leetcode.com/problems/largest-number/) | [AlgoMonster #179](https://algo.monster/liteproblems/179) | Medium | ⭐ Drill + template — transitive string-concatenation comparator |
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | [AlgoMonster #215](https://algo.monster/liteproblems/215) | Medium | ⭐ 🧩 Worked — quickselect three-way partition in expected O(n) |
| 218 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | [AlgoMonster #218](https://algo.monster/liteproblems/218) | Hard | Drill — building-edge sweep line with active-height max-heap |
| 252 | [Meeting Rooms](https://leetcode.com/problems/meeting-rooms/) 🔒 | [AlgoMonster #252](https://algo.monster/liteproblems/252) | Easy | Drill — sort by start and check adjacent overlap |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🔒 | [AlgoMonster #253](https://algo.monster/liteproblems/253) | Medium | ⭐ 🧩 Worked — min-heap / sweep line |
| 274 | [H-Index](https://leetcode.com/problems/h-index/) | [AlgoMonster #274](https://algo.monster/liteproblems/274) | Medium | Custom-sort drill — descending citation prefix threshold |
| 315 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | [AlgoMonster #315](https://algo.monster/liteproblems/315) | Hard | 🧩 Worked — merge sort on indices counting right-half jumps |
| 324 | [Wiggle Sort II](https://leetcode.com/problems/wiggle-sort-ii/) | [AlgoMonster #324](https://algo.monster/liteproblems/324) | Medium | Custom-sort drill + variant — reversed-half interleave or median virtual-index partition |
| 327 | [Count of Range Sum](https://leetcode.com/problems/count-of-range-sum/) | [AlgoMonster #327](https://algo.monster/liteproblems/327) | Hard | Variant of 315 — merge sort over prefix sums with two moving bounds |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | ⭐ Drill — frequency map + count buckets |
| 406 | [Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) | [AlgoMonster #406](https://algo.monster/liteproblems/406) | Medium | Drill — sort height descending, then insert at index k |
| 435 | [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | [AlgoMonster #435](https://algo.monster/liteproblems/435) | Medium | ⭐ 🧩 Worked — sort by end greedy activity selection |
| 451 | [Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) | [AlgoMonster #451](https://algo.monster/liteproblems/451) | Medium | Drill — character counts + descending frequency buckets |
| 452 | [Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) | [AlgoMonster #452](https://algo.monster/liteproblems/452) | Medium | ⭐ Drill — sort by end, new arrow only on strict gap |
| 493 | [Reverse Pairs](https://leetcode.com/problems/reverse-pairs/) | [AlgoMonster #493](https://algo.monster/liteproblems/493) | Hard | Drill — merge-sort two-pointer count before merging |
| 646 | [Maximum Length of Pair Chain](https://leetcode.com/problems/maximum-length-of-pair-chain/) | [AlgoMonster #646](https://algo.monster/liteproblems/646) | Medium | Variant of 435 — earliest-end greedy with strict gap |
| 703 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | [AlgoMonster #703](https://algo.monster/liteproblems/703) | Easy | Variant of 215 — streaming size-k min-heap |
| 729 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | [AlgoMonster #729](https://algo.monster/liteproblems/729) | Medium | Variant of 253 — online booking overlap rejection |
| 731 | [My Calendar II](https://leetcode.com/problems/my-calendar-ii/) | [AlgoMonster #731](https://algo.monster/liteproblems/731) | Medium | Variant of 253 — online booking rejecting triple overlaps |
| 732 | [My Calendar III](https://leetcode.com/problems/my-calendar-iii/) | [AlgoMonster #732](https://algo.monster/liteproblems/732) | Hard | Variant of 253 — online booking reporting peak k-overlap |
| 759 | [Employee Free Time](https://leetcode.com/problems/employee-free-time/) 🔒 | [AlgoMonster #759](https://algo.monster/liteproblems/759) | Hard | Intervals template — flatten, sort by start, and collect gaps between merged busy blocks |
| 905 | [Sort Array By Parity](https://leetcode.com/problems/sort-array-by-parity/) | [AlgoMonster #905](https://algo.monster/liteproblems/905) | Easy | Drill — inward two-pointer parity partition |
| 973 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | [AlgoMonster #973](https://algo.monster/liteproblems/973) | Medium | Variant of 215 — quickselect by squared Euclidean distance |
| 986 | [Interval List Intersections](https://leetcode.com/problems/interval-list-intersections/) | [AlgoMonster #986](https://algo.monster/liteproblems/986) | Medium | Intervals template — two-pointer scan advancing the earlier-ending interval |
| 1094 | [Car Pooling](https://leetcode.com/problems/car-pooling/) | [AlgoMonster #1094](https://algo.monster/liteproblems/1094) | Medium | Drill + template — passenger difference array over stops |
| 1122 | [Relative Sort Array](https://leetcode.com/problems/relative-sort-array/) | [AlgoMonster #1122](https://algo.monster/liteproblems/1122) | Easy | Drill — two-stage rank-map comparator |
| 1288 | [Remove Covered Intervals](https://leetcode.com/problems/remove-covered-intervals/) | [AlgoMonster #1288](https://algo.monster/liteproblems/1288) | Medium | Variant of 56 — sort start ascending, end descending, track max end |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [07 · Binary Search](07-binary-search.md) | [README](README.md) | [09 · Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md) |
