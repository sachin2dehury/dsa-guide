# 08 · Sorting & Intervals

> **Put things in order once, and many hard questions become easy ones.** This chapter first shows what order buys you, then
> how sorting is done and what it costs, and finally uses it on the family of problems interviewers like most: ranges of time that overlap.

You have a day's meetings in the order people typed them in and want to know whether any two clash. Checking every meeting against every
other works, but it is slow. Put them in order of start time and you only have to look at neighbours. Almost everything here is a
version of that move.

You need [counting steps](03-complexity-analysis.md#start-by-counting-steps), and the half page in chapter 03 on
[a function that calls itself](03-complexity-analysis.md#5-recursive-complexity-trees-and-the-master-theorem), because merge sort and quicksort
both do. The word *invariant*, a statement that is true before and after every step, is used as in chapters 04–07.

**First reading:** why sorting helps, insertion sort, merge sort, quicksort, stability, sorting by several keys, Sort Colors, then intervals up to
Meeting Rooms, with worked problems 1–5. **Second reading:** heapsort (after [12 · Heaps](12-heaps-and-priority-queues.md)), the lower bound,
counting, radix and bucket sort, quickselect, counting inversions, the comparator contract in full, and the remaining interval problems.

**In this chapter:**
[Why sort first](#-why-sorting-is-the-1-preprocessing-step) ·
[Comparison sorts](#-the-comparison-sorts) ·
[Insertion sort](#insertion-sort) · [Merge sort](#merge-sort) ·
[Quicksort](#quicksort) ·
[Heapsort](#heapsort) ·
[The Ω(n log n) lower bound](#-the-comparison-sort-lower-bound) ·
[Counting / radix / bucket](#-the-linear-time-family) ·
[Quickselect](#-quickselect--the-k-th-order-statistic-in-on) ·
[Stability & Java Virtual Machine (JVM) sorts](#-stability--the-jvm-sorts) ·
[The comparator contract](#-the-comparator-contract) ·
[Custom sorts](#-custom-sort-problems) ·
[Intervals](#-intervals--a-first-class-topic) ·
[Sweep line](#-sweep-line--event-based-counting) ·
[Question decoding](#-question-decoding--should-i-sort-count-partition-or-sweep) ·
[Problem set](#-problem-set--sorting--intervals) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 🎯 Why sorting is the #1 preprocessing step

Five sensors report `[41, 7, 19, 88, 23]`. Which two readings are closest together?

**The slow way** compares every pair: 41 with 7, 41 with 19, and so on, 10 pairs here and about `n²/2` in general.

**What is wasted?** Most of those pairs could never win. Take 7, 19 and 23. The gap from 7 to 23 is 16, and it *contains* the gap from 19 to 23, which is
only 4. Whenever some reading lies between two others, the outer pair cannot be the closest. So only readings that are next to each other in value matter,
and we are checking all the others because we do not know who is next to whom.

**The better idea** is to find out. Sort, then look at neighbours only:

```text
sorted:   7   19   23   41   88
gaps:       12    4   18   47        smallest: 4, between 19 and 23
```

Four gaps instead of ten pairs. In general the sort costs O(n log n), as this chapter will show, and the scan costs O(n). For 100,000 readings that is about
2 million steps instead of 5 billion.

That is why sorting comes first in so many solutions. It turns a question about *all pairs* into a question about *neighbours*, because afterwards you know
that `numbers[i] <= numbers[i + 1]` everywhere. Here are the questions it changes most:

| Before sorting | After sorting | Technique unlocked |
|----------------|---------------|--------------------|
| "Does a pair sum to `k`?" → O(n²) | Converging two pointers → O(n) | [two pointers](06-two-pointers-and-sliding-window.md) |
| "Is `x` present?" → O(n) scan | Binary search → O(log n) | [binary search](07-binary-search.md) |
| "How many distinct values?" | Equal values are adjacent → one scan | grouping |
| "Combine overlapping intervals" → O(n²) or worse | Compare each start with the running merged end → O(n) | this chapter |
| "Pick the max non-conflicting set" | Greedy by endpoint is provably optimal | [greedy](16-greedy.md) |

**When sorting is the wrong move.** If a single pass with a `HashMap` answers the question, as in Two Sum, do not pay for a sort (see
[hashing](05-hashing.md)). If the input is a stream too big to keep in memory, you cannot sort it in place. And if the answer must mention *original
positions*, sorting destroys them. The usual repair is to sort the positions instead of the values: for `[41, 7, 19]`, the list of positions sorted by
value is `[1, 2, 0]`. In Kotlin that is `numbers.indices.sortedBy { numbers[it] }`.

> 🏭 **Where this is actually used.** Database query planners choose sort-based plans
for ordered results, grouping and deduplication: equal keys become neighbours.
Sorting edge weights also enables a **minimum spanning tree (MST)** — the cheapest
set of edges connecting all vertices — via [Kruskal](14-graphs-advanced.md).

> 📖 **Go deeper:** [Sorting algorithms](https://en.wikipedia.org/wiki/Sorting_algorithm) ·
> [VisuAlgo · Sorting](https://visualgo.net/en/sorting)

---

## 🔧 The comparison sorts

A **comparison sort** learns the order only by asking "is this one bigger than that one?". You will nearly always call the library's sort, so why
learn how they work? Because their inner steps, *merging* and *partitioning*, solve many problems that are not about sorting at all, and because
interviewers ask.

Two words to know first. **In-place** means rearranging the array itself rather than building a second one. **Stable** means that two items which compare as
equal stay in their original order; that matters when the items carry more than the number you sorted by, and it has its own section later.

---

### Insertion sort

#### In one line
Grow a **sorted prefix** one element at a time by sliding each new value left into
its slot — exactly how you sort a hand of playing cards.

#### 🧠 Why it works — the invariant

Take `[5, 2, 4, 1]`. The bar separates the part that is already in order from the part not yet looked at. One item is always in order by itself.

```text
5 | 2 4 1      take 2: slide 5 right, put 2 in the gap
2 5 | 4 1      take 4: slide 5 right, 2 is not bigger so stop, put 4 in the gap
2 4 5 | 1      take 1: slide 5, 4 and 2 right, put 1 in the gap
1 2 4 5 |      done
```

The **invariant** is: before each step, everything left of the bar is in order. Sliding only the bigger values right opens the gap exactly where the new
value belongs, so the left part stays in order and grows by one. When the bar reaches the end, the whole array is in order.

How much work was that? Five slides: one, one and three. Now count the pairs that started in the wrong order: (5,2), (5,4), (5,1), (2,1), (4,1). Also five. Such a pair
is called an **inversion**, and each slide repairs exactly one of them. So the running time is `n` plus the number of inversions. That tells you everything
about when this sort is good: an array already in order has none and costs O(n), while a reversed array has `n(n − 1)/2` of them and costs O(n²).

It is stable because the loop stops at the first value that is *not bigger*. An equal value is never slid past.

`1 until numbers.size` runs from 1 to the last position and leaves out `numbers.size` itself; `0..i` would include `i`.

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

#### ⏱ Complexity
O(n²) average and worst, **O(n)** when there are at most a constant times `n` inversions, **O(1)** space, stable. Say "few inversions" rather than "nearly
sorted": a handful of items far from home can still cost many slides.

#### 🎯 When it's actually asked
- **As the finishing step inside faster sorts.** Library sorts switch to insertion sort for pieces of a few dozen items or fewer. On such
  small pieces O(n²) is a small number, and the loop is so simple that it beats the overhead of more function calls. *This is the main reason it comes up.*
- Nearly-sorted / small streaming data, or as the inner sort of bucket sort.

#### 🐛 Bugs & edge cases
- `>=` instead of `>` in the `while` → **breaks stability**.
- Forgetting the final `numbers[j + 1] = key` (off-by-one on where the gap ends up).

---

### Merge sort

#### In one line
**Divide** the array in half, **sort each half recursively**, then **merge** two
sorted halves in linear time.

#### 🧠 Why it works — the merge invariant

**From the slow way.** Insertion sort on 1,000 items can cost about 500,000 slides. Sort two halves of 500 separately and each costs about 125,000, so 250,000 for
both. Cutting the array in two halved the work, because cost grows with the *square* of the size. That is only useful if two sorted halves can be put together
cheaply, and they can: at most 1,000 more steps. If one cut helps, cut the halves too, and keep going until each piece has one item and nothing is left to sort.

**Putting two sorted lists together.** Imagine two piles of cards, each sorted, smallest on top. The smallest card of all must be one of the two you can see,
since everything under a card is at least as big. Take the smaller, and the same is true again. For `left = [2, 4, 5, 7]` and `right = [1, 2, 3, 6]`:

| Fronts (left, right) | Take | Output so far |
|---|---|---|
| 2, 1 | 1 from right | `1` |
| 2, 2 | 2 from left (a tie) | `1 2` |
| 4, 2 | 2 from right | `1 2 2` |
| 4, 3 | 3 from right | `1 2 2 3` |
| 4, 6 | 4 from left | `1 2 2 3 4` |
| 5, 6 | 5 from left | `1 2 2 3 4 5` |
| 7, 6 | 6 from right | `1 2 2 3 4 5 6` |
| 7, none | copy what is left | `1 2 2 3 4 5 6 7` |

Every comparison places one item, so merging `n` items costs at most `n` steps.

> **Merge invariant:** the smallest item not yet placed is at one of the two fronts, and everything already placed is no bigger than either front.

**The whole sort is then correct** for a simple reason. A piece of one item is sorted. If the two halves come back sorted, the merge makes their union sorted. So
every size is handled, building up from one. (Arguing "it holds for the smallest size, and each size follows from smaller ones" is called **induction**.)

**Stability** comes from the tie rule: when the fronts are equal, take from `left` (`<=` in the code). Those items came earlier in the original array, so they
stay earlier.

The complete picture for `[5, 2, 4, 7, 1, 3, 2, 6]`. The top half only cuts; all the work happens in the merges below.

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
Halving `n` down to 1 takes about `log₂ n` levels, and the merges on one level handle `n` items between them, so the total is **O(n log n)** in all
cases. For 1,000 items that is about 10 levels of 1,000 steps: 10,000 instead of 500,000. Peak live extra space is **O(n)** for arrays plus O(log n) stack space.

#### 🎯 When it's asked
- **Guaranteed** O(n log n) with **stability** required.
- **External sorting** — data too big for RAM. You sort chunks that *do* fit, write
  them to disk as sorted "runs", then merge all `k` runs at once, keeping only the front of each in memory. To find the smallest of `k` fronts quickly
  you use a *min-heap*, a container that hands back its smallest item ([chapter 12](12-heaps-and-priority-queues.md)).
  Merging reads each run from start to end, which is what disks are good at.
- **Linked lists** — merge sort needs no random access, so it's the natural
  O(n log n)/O(1)-extra list sort (see [linked lists](10-linked-lists.md#-sort-a-linked-list--bottom-up-merge-sort)).
- **The classic twist: counting inversions.**

#### 🔁 The classic twist — counting inversions

Recall that an **inversion** is a pair `i < j` with `numbers[i] > numbers[j]`. Suppose you want to *count* them, for instance to measure how differently two people
ranked the same films.

**The slow way** checks every pair: O(n²). **What is wasted?** Suppose the left half is already sorted as `[2, 4, 5, 7]` and you compare it with a 1 from the right half. If 2 is
bigger than 1, then so are 4, 5 and 7. Four comparisons, but only the first told you anything.

Merging already makes exactly that one comparison. **When you take an item from the right while `k` items remain on the left, all `k` are bigger than it: add `k`.** Using
the merge table above:

| Taken from right | Still waiting on the left | Inversions added |
|---:|---|---:|
| 1 | 2, 4, 5, 7 | 4 |
| 2 | 4, 5, 7 | 3 |
| 3 | 4, 5, 7 | 3 |
| 6 | 7 | 1 |

That is 11 pairs with one item in each half. The smaller merges had already counted the pairs *within* each half: two in `[5, 2, 4, 7]` and one in `[1, 3, 2, 6]`.
Total 14. No pair is missed or counted twice, because any two positions are separated by exactly one cut.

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

> 🏭 **Where this is actually used.** Databases sort tables that do not fit in random-access memory (RAM) this way, and log viewers merge files that are each
already in time order. Some storage engines (*log-structured merge-trees*, LSM-trees) write small sorted files and merge them in the background.

> 📖 **Go deeper:** [Comparison-sort visualiser](https://www.cs.usfca.edu/~galles/visualization/ComparisonSort.html) ·
> [Merging with heaps](12-heaps-and-priority-queues.md)

---

### Quicksort

#### In one line
Pick a **pivot** (a value to compare the others against), **partition** so smaller
values go left and larger go right, then
recurse on each side — the pivot is already in its final place.

#### 🧠 Why it works — the partition invariant

Merge sort cuts without thinking and then works hard to combine. Quicksort does the opposite: it works while cutting, so that nothing needs combining. Move every small value to the
left part and every large one to the right part. Then sort each part, and the whole array is sorted, because nothing in the left part belongs in the right.

"Small" and "large" are measured against one chosen value, the **pivot**. Rearranging the array around it is called **partitioning**. Here it is for `[5, 2, 8, 1, 9, 4]` with
the last value, 4, as pivot. `j` reads every value once; `i` marks where the next small one goes.

| `j` reads | ≤ 4? | Action | Array | `i` after |
|---:|---|---|---|---:|
| 5 | no | nothing | `5 2 8 1 9 [4]` | 0 |
| 2 | yes | swap positions 0 and 1 | `2 5 8 1 9 [4]` | 1 |
| 8 | no | nothing | `2 5 8 1 9 [4]` | 1 |
| 1 | yes | swap positions 1 and 3 | `2 1 8 5 9 [4]` | 2 |
| 9 | no | nothing | `2 1 8 5 9 [4]` | 2 |
| end | | swap the pivot into position 2 | `2 1 [4] 5 9 8` | |

This is the write-pointer from [chapter 04](04-arrays-and-strings.md#the-write-pointer-stable-partition-idiom), with swaps. The invariant: everything before `i` is small, and
everything from `i` up to `j` is large. At the end **the pivot is in its final place**: two values are smaller, so it belongs at position 2 however the rest is arranged. What
remains is to sort `[2, 1]` and `[5, 9, 8]` the same way.

**The cost depends on where the pivot lands.** If it lands near the middle each time, there are about `log₂ n` levels of `n` steps, as in merge sort. If it is always the smallest or largest, one
side is empty and the other has `n − 1` items, giving `n + (n − 1) + (n − 2) + …`, which is O(n²). Always choosing the last value makes that happen on an array that is *already sorted*, a
very common input. So choose the pivot **at random**. No particular input is then bad, and with distinct values the expected time is O(n log n).

Two warnings. Unlucky choices are still possible, only improbable for large arrays. (Taking the median of three items as pivot is a common heuristic, but does not carry that
guarantee.) And if all values are *equal*, this partition calls every one of them small, the split is as lopsided as can be, and no pivot choice helps. The three-way partition in
[Sort Colors](#sort-colors--the-dutch-national-flag) repairs that.

**Lomuto vs Hoare — know both.** The version just traced is named after Nico Lomuto. Tony Hoare's original walks two pointers inwards from the ends and swaps a large value on the left
with a small one on the right:

| | Lomuto | Hoare |
|---|--------|-------|
| Pivot | usually last element | usually first/middle |
| Pointers | `j` scans, `i` marks the boundary | two pointers converging |
| Swaps | more (up to `n`) | ~3× fewer on average |
| All values equal | O(n²) | splits evenly |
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

Hoare's partition, for comparison. Both pointers *stop* on a value equal to the pivot, which is why equal values end up spread over both sides:

```kotlin
// Returns a split point: everything in low..split is <= everything in split+1..high.
fun hoarePartition(numbers: IntArray, low: Int, high: Int): Int {
    val pivot = numbers[low + (high - low) / 2]
    var i = low - 1; var j = high + 1
    while (true) {
        do i++ while (numbers[i] < pivot)
        do j-- while (numbers[j] > pivot)
        if (i >= j) return j
        val saved = numbers[i]; numbers[i] = numbers[j]; numbers[j] = saved
    }
}
fun quickSortHoare(numbers: IntArray, low: Int = 0, high: Int = numbers.size - 1) {
    if (low >= high) return
    val split = hoarePartition(numbers, low, high)
    quickSortHoare(numbers, low, split)          // `split` is included: the pivot is not known to be there
    quickSortHoare(numbers, split + 1, high)
}
```

This one uses the middle item as pivot to keep it short. To randomise it, choose any position from `low` to `high − 1`, never `high`: with `[1, 2]` and pivot 2, the split would be `high`, the left call would get the same range again, and the recursion would not end.

#### ⏱ Complexity & space
Average **O(n log n)**, worst **O(n²)**. No second array is needed, but each unfinished call occupies memory on the call stack. `quickSort` above calls itself only for the
*smaller* part and loops for the larger one. The smaller part is at most half the range, so calls can be nested at most about `log₂ n` deep, even when pivots are bad. Without that trick, bad pivots nest `n` calls and can crash with a
stack overflow.

#### 🎯 When it's asked
- "Sort in place with the best constant factor" — quicksort wins on real hardware
  (contiguous, cache-friendly partition passes).
- As a lead-in to **[quickselect](#-quickselect--the-k-th-order-statistic-in-on)**
  ("find the k-th largest without fully sorting").
- 3-way partition (**[Dutch national flag](#sort-colors--the-dutch-national-flag)**)
  for arrays with many duplicate keys.

#### 🐛 Bugs & edge cases
- **Always taking the first or last item as pivot** → a sorted array costs O(n²).
- Recursing on the *larger* side instead of looping over it → O(n) stack depth risk.
- Hoare partition off-by-one: the pivot is **not** placed at the returned index — do
  not treat it like Lomuto's return.

> 📖 **Go deeper:** [Quicksort](https://en.wikipedia.org/wiki/Quicksort)

---

### Heapsort

#### In one line
Keep the unsorted items arranged so that the largest is always at the front; repeatedly move it to the end.

*Second reading: come back after [chapter 12](12-heaps-and-priority-queues.md), which draws the structure and explains the repair step. Until then this gives you what you need to
compare it with the others.*

#### 🧠 Why it works
A **max-heap** is an array arranged so that the item at position `i` is at least as large as those at positions `2i + 1` and `2i + 2`, called its children. Follow that rule from the front
and you find the front item, the **root**, is the largest of all. After you remove it, the arrangement can be repaired in O(log n) steps by moving one item
down, always swapping it with its larger child (**sift down**).

So: build the heap; swap the root with the last item, which puts the largest value in its final place; treat the array as one shorter; repair; repeat. Building costs O(n), and each of the
`n` repairs costs O(log n), so the total is **O(n log n) every time, with O(1) extra space**.

It is **not stable**, because swaps carry items across the array past equal ones. It also jumps around in memory instead of reading along it, so it is usually slower in practice than quicksort. Its
place among these four sorts is that it alone guarantees both O(n log n) time *and* O(1) space.

| Phase | Array (heap before `\|`, sorted suffix after it) |
|---|---|
| Build max-heap from `[3,1,2]` | `[3,1,2 \| ]` |
| Move max to end; sift down | `[2,1 \| 3]` |
| Move next max to end | `[1 \| 2,3]` ✓ |

#### 🎤 How interviewers probe the comparison sorts
- *"Which would you use for `sort()` in a standard library, and why?"* → A **hybrid**. Java and Kotlin/JVM use TimSort for objects (a merge sort that takes advantage of order
  already present; stable, O(n log n)) and a quicksort with two pivots for plain numbers, where nobody could notice instability and speed matters most.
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

> 🏭 **Where this is actually used.** *Introsort*, used by common C++ libraries, starts as quicksort and switches to heapsort if the calls nest too deeply. That keeps quicksort's speed and
removes its O(n²) worst case.

> 📖 **Go deeper:** [Heap mechanics and heapify](12-heaps-and-priority-queues.md) ·
> [VisuAlgo · Sorting](https://visualgo.net/en/sorting)

Three different ideas all ended at O(n log n). Is that a coincidence, or can nobody do better?

---

## 📐 The comparison-sort lower bound

### In one line
**A comparison sort needs Ω(n log n) comparisons in the worst case.** `Ω` means
an asymptotic lower bound: some inputs force at least this growth rate, however
clever the algorithm.

### 🧠 Why it works — the decision-tree argument

Each comparison answers one yes/no question. If several orders are still possible, one of the two answers leaves at least half of them. So the question is how often you must halve the number
of possible orders to get down to one.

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
   rounding. For a feel of the numbers: 10 items have 3,628,800 orders, `log₂` of that is about 21.8, so no comparison sort can always finish 10 items in fewer than 22 comparisons.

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

**Dry run** on parcel weights `a=3, b=1, c=2`, following the tree above:

| Comparison | Answer | Remaining order |
|---|---|---|
| `a < b` | no | `b` must precede `a` |
| `a < c` | no | `c` must also precede `a` |
| `b < c` | yes | `b, c, a` → weights `[1,2,3]` ✓ |

Three items have `3! = 6` possible orders. Two comparisons distinguish at most
`2² = 4` outcomes, so some inputs need three comparisons, as this one does.

The floor is about the worst case, not a claim that every input takes that long. It holds for every comparison-only method, including ones nobody has invented, because the tree describes any
of them.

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

The way round the limit is in the first answer: do something other than compare.

---

## 🚀 The linear-time family

These bypass the comparison-only model by reading values or digits directly.
Counting and radix sort exploit bounded keys; bucket sort exploits a known range
and distribution, though it may still compare values inside each bucket.

### Counting sort

#### In one line
Count how many times each key value appears, then rebuild the array straight from the
tallies — no comparisons at all.

#### 🧠 Why it works
Suppose 10,000 exam scores all lie between 0 and 100. If you know that 37 students scored 0, 12 scored 1 and 20 scored 2, you know where the 2s go in the sorted list: after the first 49 places,
in positions 49 to 68. No two scores were ever compared.

In general, for keys from 0 to `k`: count each key, then take running totals ([prefix sums](04-arrays-and-strings.md#prefix-sums-1d)). The total for key `v` says how many items are `≤ v`, which is one past the last
place a `v` can occupy. Walk the input **from right to left**, putting each item in the last free place for its key and moving that place one left. The last of several equal items
gets the last place, so equal items keep their order: the sort is **stable**. That is pointless for bare numbers but essential for the next sort.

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

#### 🧠 Why it works
Counting sort needs one counter per possible key, which is hopeless for keys up to a billion. But a key is made of digits, and a digit has only ten values. So sort by one digit at a time. The surprising
part is that you start with the *last* digit.

Look at 329 and 355 in the diagram. After the pass on the tens digit, 329 is ahead of 355 because 2 < 5. In the final pass both have hundreds digit 3, a tie, and a stable sort leaves them as they
were: 329 first, which is right. The earlier passes have already settled every tie the later passes meet.

**Invariant:** after processing the `t` least-significant digits, the array is sorted
by the number formed by those `t` digits. A **stable** counting sort on digit `t+1`
preserves the existing order among equal `(t+1)`-th digits — which is exactly the
correct order by the lower `t` digits.

Induction over the `d` digits finishes with a fully sorted array.
**Stability of the per-digit pass is not optional — it is the
entire correctness argument.**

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

Computers use bytes as digits, since taking byte number 0, 1, 2 or 3 out of an `Int` is a cheap shift. `key ushr shift` moves the wanted byte to the end and `and 255` keeps only that byte:

```kotlin
fun radixSort(numbers: IntArray) {
    var source = IntArray(numbers.size) { numbers[it] xor Int.MIN_VALUE }   // flip the sign bit
    var target = IntArray(numbers.size)
    for (shift in 0..24 step 8) {                       // lowest byte first
        val next = IntArray(257)                        // next[b] = where the next key with byte b goes
        for (key in source) next[((key ushr shift) and 255) + 1]++
        for (byte in 0 until 256) next[byte + 1] += next[byte]
        for (key in source) target[next[(key ushr shift) and 255]++] = key   // left to right: stable
        val swap = source; source = target; target = swap
    }
    for (i in numbers.indices) numbers[i] = source[i] xor Int.MIN_VALUE
}
```

This is the counting sort above with one change: it stores where each group *starts* instead of ends, so it can fill from left to right.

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

> 📖 **Go deeper:** [Sorting algorithms · radix sorting](https://en.wikipedia.org/wiki/Sorting_algorithm)

---

### Bucket sort

#### In one line
Scatter values into `n` buckets by range, sort each bucket, then concatenate — O(n)
average when the input is roughly **uniformly distributed**.

#### 🧠 Why it works
Say you have 1,000 values spread evenly between 0 and 1. Make 1,000 buckets, the first for values below 0.001, the next for 0.001 to 0.002, and so on. On average each bucket gets one value, so
hardly anything is left to sort. For independent uniform values over `[0, 1)`, a value `x` goes to bucket `⌊n·x⌋` (`⌊ ⌋` means round down), and both the expected size of a bucket and the expected work of
sorting it are constant. Concatenating in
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

> 📖 **Go deeper:** [Sorting algorithms · bucket sorting](https://en.wikipedia.org/wiki/Sorting_algorithm)

All of these put *everything* in order. The next question is what to do when you only want one value, such as the median.

---

## 🎯 Quickselect — the k-th order statistic in O(n)

### In one line
An **order statistic** is a value at a chosen rank in sorted order. To find the
**k-th smallest**, run quicksort's partition but **recurse into
only the side that contains rank `k`** — you never sort the other side.

### 🧠 Why it works — the expected-time argument
Look again at the quicksort partition that ended `2 1 [4] 5 9 8`. Suppose you only wanted the *smallest-but-one* value, which belongs at position 1 of the sorted array. The pivot 4 is settled at position 2, so your value is to
the left. Quicksort would now sort `[5, 9, 8]` too. Nothing you find there can change the answer: that is the wasted work, so skip it.

The code uses a **three-way partition**, which groups the values into smaller than, equal to and greater than the pivot (derived in
[Sort Colors](#sort-colors--the-dutch-national-flag)). It establishes an equal-valued range `equal.first..equal.last`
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
those medians as the pivot. Half of the groups have a median no greater than the pivot, and each of those
groups contributes three such elements (its median and the two below it): `n/10` groups times 3 is about 30% of all elements. The same count
holds on the other side, up to rounding and incomplete groups. So each step discards about 30%, and the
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

> 🏭 **Where this is actually used.** Finding the response time that 95% of requests beat (the *p95*) from a day's recorded durations is a selection problem; the rest need not be sorted.

> 📖 **Go deeper:** [Quicksort and partitioning](https://en.wikipedia.org/wiki/Quicksort) ·
> [Streaming selection with heaps](12-heaps-and-priority-queues.md)

---

## ⚖ Stability & the JVM sorts

### What "stable" means
A sort is **stable** if elements with **equal keys keep their original relative
order**. It's invisible for bare integers, but decisive the moment records carry
*more than* the sort key.

You have met this when a table on screen is sorted by date and you click the "customer" column. If the sort is stable, each customer's rows are still in date order. If not, they are shuffled.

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

What these mean in practice:

1. **Object sorts are stable and never quadratic.** You can rely on `sortedBy` and `sortedWith` keeping ties in order.
2. **Primitive sorts promise no stability**, which nobody can observe on bare numbers. Older versions of the Java Development Kit (JDK) could be driven to O(n²) by a specially built input,
   which people did in programming contests. Since JDK 14, OpenJDK switches to heapsort when the recursion gets too deep ([source](https://github.com/openjdk/jdk/blob/jdk-14-ga/src/java.base/share/classes/java/util/DualPivotQuicksort.java), the constant `MAX_RECURSION_DEPTH`). If the runtime is unknown, say
   "O(n log n) on ordinary input" and mention the caveat.
3. Do not turn a large `IntArray` into a boxed array just to avoid that old worst case; the memory costs more than it saves (see
   [the boxing trap](04-arrays-and-strings.md#kotlin-arrays-and-strings)).

**What TimSort does.** It is merge sort with one observation added: real data often contains stretches that are already in order. It walks the array, finds each such stretch (a **run**; a strictly falling
one is reversed), and extends short runs to a minimum length, 16 to 32 items in the Java version, using insertion sort. Then it merges neighbouring runs, choosing the order of merges so that the lengths stay
balanced. An array that is already sorted is a single run, so it costs O(n). Appending 100 new rows to a million sorted ones and sorting again is close to O(n) too. That is why "just sort it again" is often
cheaper than it sounds.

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

A tempting shortcut is `left.x - right.x`: negative when `left` is smaller, positive when it is larger. It works in every small test and fails in production. The rules below explain why.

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

A sort trusts earlier answers: once it knows `a < b` and `b < c`, it never asks about `a` and `c`. A contradictory answer destroys that reasoning. TimSort can detect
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

> ⚠️ Ordered sets and maps such as `TreeSet` use the comparator to decide *equality* too. If yours compares only salaries, two employees with the same salary are one entry, and the second is lost.

> 📖 **Go deeper:** [Kotlin · Collection ordering](https://kotlinlang.org/docs/collection-ordering.html) ·
> [Java · Arrays.sort contract](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/Arrays.html)


---

## 🎨 Custom-sort problems

### Sort Colors — the Dutch National Flag

#### In one line
Sort an array of only `{0, 1, 2}` **in one pass, in place** by maintaining three
regions with three pointers — a 3-way partition.

The name comes from Edsger Dijkstra, who posed it with the three stripes of the Dutch flag.

**The simple way.** Count the 0s, 1s and 2s, then write that many of each. It is O(n) and perfectly good for bare numbers. It has two limits: it reads the array twice, and it *overwrites* values, which is
impossible if each item is a record whose colour is only one field. So the interviewer asks for one pass that moves the items themselves.

**The better idea.** The quicksort partition splits into two groups with one boundary. For three groups, keep two boundaries, one growing from each end, and whatever is left in the middle belongs to the third
group.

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

```text
index:      0 .. low-1 | low .. mid-1 | mid .. high | high+1 .. n-1
contents:     all 0    |    all 1     |   unknown   |     all 2
                        ^low           ^mid     ^high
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

**Why it matters beyond colours.** Read "0, 1, 2" as "smaller than, equal to, greater than the pivot" and this is a partition for quicksort. All copies of the pivot settle at once and are never looked at again, so
an array of equal values takes one pass instead of O(n²). `partition3` in the quickselect code is exactly this loop.

---

### Largest Number — the concatenation comparator

#### In one line
To make the **largest number** by concatenating the inputs, sort strings by the
comparator "`a` before `b` iff `a+b > b+a`."

**The slow way** tries every order: `n!` of them, 3.6 million for ten numbers. **First guess:** put the biggest first. For 9 and 34 that gives 349, but 934 is larger. **Second guess:** compare them as text, so
9 beats 34 on the first digit. That fails for 30 and 3: text order puts the longer `"30"` first, giving 303, but 330 is larger.

Both guesses judge each number alone, while the only thing that matters is the joined result. So compare the joined results: put `a` before `b` when `a+b` is larger than `b+a`.

#### 🧠 Why it works — and why that comparator is a *valid total order*
Suppose the final answer has two neighbours in the wrong order by this rule. Swapping them changes only their own digits, in the same places and with the same total length, and makes that stretch larger. So the
answer was not the largest. Therefore the best arrangement has no neighbours in the wrong order, which is what sorting produces.

That argument needs the rule to be consistent (transitive), which is not obvious for such an odd comparison.

**Why it is consistent.** Write the joined strings as numbers. If `a` has `m` digits and `b` has `n`, then `a+b` is `a·10ⁿ + b` and `b+a` is `b·10ᵐ + a`. So "`a+b` is at least `b+a`" says

```text
a·10ⁿ + b  ≥  b·10ᵐ + a
a·(10ⁿ − 1)  ≥  b·(10ᵐ − 1)
a / (10ᵐ − 1)  ≥  b / (10ⁿ − 1)
```

In the last line, the left side depends only on `a` and the right side only on `b`. So each string has one fixed number, `a / (10ᵐ − 1)`, and the comparator just compares those numbers, which is always consistent. For 34 it is `34/99 = 0.3434…`, for 3 it is `3/9 = 0.333…`: the digits repeated for ever. Different strings can
tie (`"12"` and `"1212"`), which a comparator may do.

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

> 📖 **Go deeper:** [Kotlin · Custom ordering](https://kotlinlang.org/docs/collection-ordering.html)

---

### The rest of the custom-sort family

Two more problems where choosing *what* to sort by is the whole solution. Four others (347, 406, 451 and 1122) are in the [problem set](#the-rest--trigger--insight-table).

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

So far each item had one obvious value to sort by. A meeting has two, a start and an end, and choosing between them is the main decision in the next section.

---

## 📅 Intervals — a first-class topic

An **interval** is everything between two endpoints: a meeting from 9 to 11, a page range, a span of time a server was down. We write `[9, 11]`.

**When do two intervals overlap?** People list cases here (one inside the other, partly over the left end, …) and miss one. It is easier to ask when they do *not*. There are only two ways: `a` finishes before `b` starts, or `b`
finishes before `a` starts.

```text
a: |-----|                      a:            |-----|
b:           |-----|            b: |-----|
   a.end < b.start                 b.end < a.start
```

So they overlap exactly when neither holds: `a.start <= b.end` **and** `b.start <= a.end`. If touching does not count, as with a meeting that ends at 10 and another that starts at 10, use `<` instead. Always ask which is meant.

**Sort by start or by end?** That one choice drives most of these problems. If you want to *combine* intervals, sort by start, because the next one that could join your current block is then always the next in the list. If you want to
*choose* as many as possible, sort by end, because the one that finishes first leaves the most room for others. Each claim is proved below.

```mermaid
flowchart TD
    Q["Interval problem"] --> A{"What do you need?"}
    A -->|"combine / detect overlaps"| S1["Sort by START<br/>merge, insert, min rooms"]
    A -->|"keep the most / remove the fewest"| S2["Sort by END<br/>greedy activity selection"]
    S1 --> R1["Merge Intervals, Insert Interval,<br/>Meeting Rooms II"]
    S2 --> R2["Non-overlapping Intervals,<br/>Min Arrows to Burst Balloons (452)"]
```

---

### Merge Intervals

#### In one line
Sort by start; then sweep, extending the current interval whenever the next one
overlaps, otherwise closing it off.

**The question.** Turn a list of bookings, in any order, into the busy blocks they cover. `[8,10], [1,3], [2,6]` becomes `[1,6], [8,10]`.

**The slow way.** Look for any two that overlap, replace them with one, and start looking again until no two overlap. Each search compares up to `n²/2` pairs and there can be `n − 1` replacements: O(n³) as written.

**What is wasted?** Every search starts again from nothing, because an interval that could join a block might be anywhere in the list. Sort by start and it cannot be anywhere. Suppose your current block ends at 6 and the next
interval starts at 8. Everything after it starts at 8 or later too, so nothing can ever join the block again. It is finished, and one pass is enough.

#### 🧠 Why it works — the invariant
Before each step, the finished blocks are final and `current` is the union of the intervals read since the last gap. The next interval, in start order, does one of two things:

- it starts at or before `current`'s end, so it overlaps: extend the end to the *larger* of the two ends;
- it starts later, so there is a gap: `current` is final, and this interval opens a new block.

Why the larger end, and not simply the new one? Because a long meeting may contain a short one: after `[1, 10]`, the interval `[2, 3]` must not shrink the block to 3.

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

> ⚠️ **Side effect:** `intervals.sortBy` reorders the *caller's* array, here and in the solutions below. That is accepted in an interview if you say so. In an app,
> sort a copy instead: `intervals.sortedArrayWith(compareBy { it[0] })`. In the same way, `insert` below changes the `newInterval` passed to it.

> ⚠️ **Overlap test:** use `next.start <= current.end`. Whether *touching* intervals
> (`[1,2]`,`[2,3]`) merge depends on the problem's closed/open convention — clarify it.

---

### Insert Interval

#### In one line
Into an **already-sorted, non-overlapping** list, splice one new interval in three
phases: copy those entirely before it, merge all that overlap it, copy those entirely
after.

**The slow way** is to add the newcomer, sort again and merge: O(n log n). It works, but it ignores that everything except one interval is already in order.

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

**Dry run** on `intervals=[[1,2],[4,5],[6,8],[10,12]]`, `newInterval=[3,7]`:

```text
        1  2  3  4  5  6  7  8  9  10 11 12
list:   |--|     |--|  |-----|     |-----|
new:          |-----------|
```

| Interval | Decision | `newInterval` after | `inserted` |
|---|---|---|---|
| `[1,2]` | ends before 3: copy | `[3,7]` | `[1,2]` |
| `[4,5]` | overlaps: absorb | `[3,7]` | `[1,2]` |
| `[6,8]` | overlaps: absorb, the end grows to 8 | `[3,8]` | `[1,2]` |
| `[10,12]` | starts after 8: add the newcomer, then copy the rest | `[3,8]` | `[1,2], [3,8], [10,12]` ✓ |

**⏱️** O(n), O(n) output. The three-phase structure is the whole trick — recognise the
"already sorted, insert one" shape.

---

### Non-overlapping Intervals — greedy by earliest end

#### In one line
To remove the **fewest** intervals so none overlap, greedily **keep the interval that
ends earliest** at each step.

**The question.** You want to attend as many talks as possible and no two may clash. Removing the fewest is the same thing: with 4 talks, attending 3 means removing 1.

**The slow way.** Try every subset of talks and keep the largest without clashes: `2ⁿ` subsets.

We would like to decide one talk at a time and never reconsider. That is called a **greedy** method, and it is only right if the choice is one we can never regret. Two rules that sound sensible fail:

```text
Earliest start first:   |--------------------|          picks the long one, attends 1
                          |--|  |--|  |--|              could have attended 3

Shortest first:         |---------|  |---------|        could have attended 2
                               |-------|                picks this one, attends 1
```

What we want from a chosen talk is that it leaves the most time for the others. The one that *ends* first does exactly that.

#### 🧠 Why it works — the exchange argument
This problem is known as **activity selection**. Sort by **end**. Scan; keep an interval if its start is `≥` the end of the last kept one; otherwise it overlaps a kept one and is removed.

**Proof (exchange):** Let `OPT` be an optimal set of kept (non-overlapping) intervals, ordered by start/end time.
Consider the greedy's first choice `g` — the interval with the **globally earliest
end**. If `OPT` doesn't contain `g`, take `OPT`'s first interval `o` (also earliest-end
in `OPT`) and swap it for `g`. Since `g.end ≤ o.end`, and every remaining interval in `OPT` starts at or after `o.end`, `g` cannot overlap with any later interval in `OPT`, so the swapped set is still valid and **the same size**.

After that first choice, only intervals starting at or after `g.end` remain, and the same argument applies to them. So the greedy set is as large as the best one. This style of proof, "take the best answer and swap your choice into it without loss", is
called an **exchange argument** and returns in [chapter 16](16-greedy.md). A full trace is in [worked problem 4](#-worked-4-non-overlapping-intervals-).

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

Note the limit of the rule: it counts intervals. If each has a *value* and you want the largest total, one long valuable interval can beat three short ones, and you need [dynamic programming](17-dynamic-programming.md).

---

### Meeting Rooms I / II

#### In one line
**I:** can one person attend all meetings? Sort by start, check no adjacent overlap.
**II:** minimum rooms = the **maximum number of meetings in progress at any instant**.

Meetings here take some time and use `[start, end)`: a room is free again at `end`, so a meeting ending at 10 and one starting at 10 can share.

**Meeting Rooms I** is the neighbour check from the start of the chapter: sort by start, and if any meeting starts before the previous one ends, answer no.

**Meeting Rooms II, the slow way.** For `[0,30], [5,10], [15,20]`, how many rooms? A room is needed for each meeting in progress, so find the busiest moment. The number in progress only goes *up* when a meeting
starts, so it is enough to look at each start time and count the meetings running then: 1 at time 0, 2 at time 5, 2 at time 15. Answer 2. That is `n` counts over `n` meetings, O(n²).

(Why are that many rooms *enough*? Hand rooms out in start order. When a meeting starts, the others in progress are at most the peak minus one, so one of the rooms is free.)

**What is wasted?** Each count starts from zero, although between time 5 and time 15 only one thing changed: the meeting `[5,10]` ended. Keep a running count and update it.

#### 🧠 Why it works — two equivalent lenses on Meeting Rooms II

**(a) A running count, in time order.** Going forward in time, each start adds one and each end takes one away. Which meeting ended does not matter, only that one did. So sort all the starts, sort all the ends separately, and walk through both.

```mermaid
flowchart LR
    A["starts: 0, 5, 15<br/>ends: 10, 20, 30"] --> B["events in time order:<br/>+0 +5 -10 +15 -20 -30"]
    B --> C["running: 1 → 2 → 1 → 2 → 1 → 0"]
    C --> D["max = 2 rooms"]
```

If an end and a start fall at the same time, process the end first, so that the room can be reused. In `minMeetingRoomsSweep` below that is the `<=` in the inner loop.

**(b) A list of when each room becomes free.** Sort meetings by start. For each meeting, look at the room that becomes free *earliest*. If it is free by now, reuse it and note its new end time. If not, every other room is busy too, so open another. "Which
room is free earliest?" is a repeated smallest-item question, and Kotlin/JVM has a container for it: `java.util.PriorityQueue`, also called a **min-heap**. `peek()` shows the smallest item, `poll()` removes it, and `add` puts one in,
each in O(log n) or better. [Chapter 12](12-heaps-and-priority-queues.md) opens it up; here you can treat it as given.

The heap keeps one entry per room opened, including rooms that are idle now, so its final size is the answer.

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

**⏱️** Both take O(n log n) time and O(n) space. Use the running count when only the number matters. Use the heap when you must also say *which* room each meeting gets: store the room number beside the end time.


---

### Interval List Intersection — two pointers

#### In one line
Given **two** start-sorted, internally disjoint lists of closed intervals, find
their overlaps by advancing whichever pointer's interval **ends first**.

**The question.** Ana is free in `[1,3]` and `[5,7]`; Ben is free in `[2,6]`. When could they meet? In `[2,3]` and `[5,6]`.

**The slow way** compares each of her slots with each of his: O(m · n). **What is wasted?** Once we know that Ana's `[1,3]` ends before Ben's `[2,6]` does, there is no point comparing it with Ben's later slots. They start after 6.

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

---

### Employee Free Time

#### In one line
Flatten **all** employees' busy intervals, sort by start, **merge**, and the **gaps
between merged blocks** are the common free time.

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

> 📖 **Go deeper:** [Interval scheduling](https://en.wikipedia.org/wiki/Interval_scheduling) ·
> [Heap merging](12-heaps-and-priority-queues.md)

---

## 🧹 Sweep line / event-based counting

### In one line
Turn interval endpoints into **`+1` / `−1` events on a timeline**, sort the events,
and sweep left-to-right maintaining a running count — the general tool behind rooms,
platforms, car pooling, and skylines.

### 🧠 Why it works
Meeting Rooms II already did this. The name comes from imagining a vertical line sweeping across the timeline from left to right. Nothing changes between endpoints, so the line may jump from one to the next.

At any moment the running total is the starts passed minus the ends passed, which is the number of intervals still open. Two things can vary:

- **What each event adds.** A car trip with 3 passengers adds 3 at the pickup and takes 3 away at the drop-off.
- **How the events are put in order.** Normally you sort them. If positions are small whole numbers, you can skip the sort with a [difference array](04-arrays-and-strings.md#difference-arrays-range-update): add at the start position, subtract at the
  end position, and take running totals.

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

> 🏭 **Where this is actually used.** "How many connections were open at the busiest moment?" can be answered from a log of connect and disconnect times in exactly this way.

> 📖 **Go deeper:** [Interval problems](https://en.wikipedia.org/wiki/Interval_scheduling) ·
> [Active sets with heaps](12-heaps-and-priority-queues.md)

---

## 🧭 Question decoding — should I sort, count, partition, or sweep?

You now have the tools. On a new problem, the skill is picking one, so write down these six things before you choose.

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

## 📋 Problem set — Sorting & Intervals

Order: easy → hard. ⭐ = must-do (high frequency in big-tech loops).

### 🧩 Worked: 1. Merge Intervals ⭐

🔗 **[LeetCode 56 · Merge Intervals](https://leetcode.com/problems/merge-intervals/)** — *Medium*

**Medium · the canonical "sort by start" problem — everything else is a variant.**

**The question.** Given intervals in any order, return disjoint intervals covering the same points. `[[1,3],[2,6],[8,10]]` gives `[[1,6],[8,10]]`.

The derivation, code and first trace are in [Merge Intervals](#merge-intervals) above. Close this page and write it from memory, then test yourself on the input that catches most first attempts:
`[[5,8],[1,10],[2,3],[12,13]]`, unsorted and with one interval inside another.

| Next, in start order | `current` before | Overlap? | `current` after | Finished |
|---|---|---|---|---|
| `[1,10]` | none | | `[1,10]` | |
| `[2,3]` | `[1,10]` | `2 ≤ 10` yes | `[1,10]`, since max(10, 3) = 10 | |
| `[5,8]` | `[1,10]` | `5 ≤ 10` yes | `[1,10]` | |
| `[12,13]` | `[1,10]` | `12 ≤ 10` no | `[12,13]` | `[1,10]` |

Then the last block is added: `[[1,10],[12,13]]` ✓. Code that sets the end to `next[1]` instead of the maximum would shrink the block to 3, and then report `[5,8]` as separate. The other common slip is forgetting to add the last block after the loop.

A sweep-line count tells you **how many** intervals overlap, but it is unnecessary when the output is the merged ranges themselves.

**Complexity.** O(n log n) for the sort, O(n) for the pass, O(n) space.

- **Variants:** Insert Interval (57) starts with disjoint sorted ranges, so only
  the newcomer needs merging. Merging intervals from `k` sorted lists uses a
  heap to expose the next start. **Remove Covered Intervals** (1288) sorts start
  ascending/end descending so a running maximum end identifies covered ranges.
  **Interval List Intersections** (986) returns only the coverage shared by two lists.

---

### 🧩 Worked: 2. Sort Colors (Dutch National Flag) ⭐

🔗 **[LeetCode 75 · Sort Colors](https://leetcode.com/problems/sort-colors/)** — *Medium*

**Medium · the one-pass in-place 3-way partition every interviewer loves.**

**The question.** Rearrange an array of 0s, 1s and 2s into order, in place, reading it once. `[2,0,2,1,1,0]` becomes `[0,0,1,1,2,2]`.

The idea and a full trace are in [Sort Colors](#sort-colors--the-dutch-national-flag). The part people get wrong is one line: after swapping a 2 to the right, `mid` must stay. Here is why, on `[1,2,0]`:

| `low, mid, high` | `nums[mid]` | Correct action | Array |
|---|---:|---|---|
| `0,0,2` | 1 | `mid` moves on | `[1,2,0]` |
| `0,1,2` | 2 | swap positions 1 and 2, `high` moves left | `[1,0,2]` |
| `0,1,1` | 0 | swap positions 0 and 1, `low` and `mid` move on | `[0,1,2]` ✓ |

If `mid` had moved on after the second row, the 0 that came from the right would never have been looked at, and the result would be `[1,0,2]`. After swapping a *0* to the left it is safe to move on, because what comes back from `low` is either a 1, already
examined, or the same item.

**Complexity.** Each step moves `mid` right or `high` left, so there are at most `n` steps: O(n) time, O(1) space.

- **Variants:** three-way quicksort settles all values equal to a chosen pivot
  before recursing. **Wiggle Sort II** (324) partitions around a selected median
  in virtual index order so large values occupy alternating positions.

---

### 🧩 Worked: 3. Kth Largest Element in an Array ⭐

🔗 **[LeetCode 215 · Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/)** — *Medium*

**Medium · Quickselect — the average-O(n) selection every "top-k" question rests on.**

**The question.** Return the k-th largest value, counting repeats separately. For `[3,2,1,5,6,4]` and `k = 2`, the answer is 5. In `[5,5,4]` the second largest is 5, not 4.

**The slow way.** Sort and read position `n − k`: O(n log n). This is a perfectly good first answer; say it.

**What is wasted?** Sorting puts *every* value in its place and we asked about one. A partition puts one pivot in its place and tells us which side our position is on, so the other side can be dropped. See
[Quickselect](#-quickselect--the-k-th-order-statistic-in-on) for the code and the argument that the total is O(n) on average.

**Dry run** for `numbers=[3,2,1,5,6,4], k=2` → target index `= 6−2 = 4` (the 2nd largest
= value 5):

Suppose the random pivots are `4`, then `5`:

| `low..high` | `pivot` | `numbers` after `partition3` | `equal` | Decision |
|---|---|---|---|---|
| `0..5` | 4 | `[3,2,1,4,6,5]` | `3..3` | `target > equal.last`; `low=4` |
| `4..5` | 5 | `[3,2,1,4,5,6]` | `4..4` | target in `equal`; return `numbers[4]=5` ✓ |

**Complexity.** O(n) expected, O(n²) worst, O(1) extra space. Choosing the pivot with median-of-medians makes the worst case O(n).

- **Variants:** **Top K Frequent Elements** (347) ranks frequency counts, so count
  first and bucket or heap those counts. **K Closest Points to Origin** (973)
  partitions by squared distance instead of value. **Kth Largest in a Stream**
  (703) retains a size-`k` min-heap because new values keep arriving.
  **Wiggle Sort II** (324) uses the median to separate alternating low/high positions.

---

### 🧩 Worked: 4. Non-overlapping Intervals ⭐

🔗 **[LeetCode 435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/)** — *Medium*

**Medium · the greedy "sort by END" archetype with a clean exchange-argument proof.**

**The question.** What is the smallest number of intervals to remove so that no two of the rest overlap? Touching is allowed. For `[[1,2],[2,3],[3,4],[1,3]]` the answer is 1: remove `[1,3]`. Return the count, not the intervals.

The slow way, two tempting rules that fail, and the proof of the one that works are in [the section above](#non-overlapping-intervals--greedy-by-earliest-end). In short: sort by end, keep an interval whenever it starts at or after the last kept end.

**Dry run** on `[[1,2],[2,3],[3,4],[1,3]]` sorted by end → `[1,2],[2,3],[1,3],[3,4]`:

| interval | start ≥ lastEnd? | action | lastEnd | kept |
|----------|------------------|--------|---------|------|
| `[1,2]` | — | keep | 2 | 1 |
| `[2,3]` | `2≥2` ✓ | keep | 3 | 2 |
| `[1,3]` | `1≥3` ✗ | remove | 3 | 2 |
| `[3,4]` | `3≥3` ✓ | keep | 4 | 3 |

→ return `intervals.size - kept = 4 − 3 = 1` ✓.

**Complexity.** O(n log n) for the sort; the scan is O(n).

- **Variants:** **Minimum Arrows to Burst Balloons** (452) places an arrow at the
  earliest end, starting another only when `start > arrow`; touching balloons
  share an arrow. **Maximum Length of Pair Chain** (646) keeps earliest-ending
  pairs but requires a strict gap between successive pairs.

---

### 🧩 Worked: 5. Meeting Rooms II ⭐

🔗 **[LeetCode 253 · Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/)** — *Medium* · 🔒 Premium

**Medium · peak-concurrency; the heap ↔ sweep-line duality is the teachable moment.**

**The question.** What is the smallest number of rooms so that no two meetings running at the same time share one? For `[[0,30],[5,10],[15,20]]` the answer is 2.

A common wrong first answer counts, for each meeting, how many others overlap it. The long meeting overlaps both short ones, which suggests 3 rooms, but the short ones do not overlap *each other*. What counts is how many run at one moment.

Both solutions are derived in [Meeting Rooms I / II](#meeting-rooms-i--ii). That section draws the running count, so here is the heap:

**Dry run** (heap) on `[[0,30],[5,10],[15,20]]` sorted by start:

| meeting | `endHeap.peek() <= start`? | `endHeap` after (sorted view) | `endHeap.size` |
|---------|--------------------|------------|-------|
| `[0,30]` | empty | `{30}` | 1 |
| `[5,10]` | `30≤5`? no | `{10,30}` | 2 |
| `[15,20]` | `10≤15`? yes → poll 10 | `{20,30}` | 2 |

→ return **2 rooms** ✓.

**Complexity.** O(n log n) time, O(n) space.

- **Variants:** **Meeting Rooms I** (252) only asks whether one room suffices.
  **Car Pooling** (1094) weights events by passengers and checks capacity.
  **Minimum Platforms** counts simultaneous trains under its stated tie rule.
  **My Calendar I/II/III** (729/731/732) receives bookings online: reject overlaps,
  reject triple bookings, or report peak overlap, respectively.

---

### 🧩 Worked: 6. Count of Smaller Numbers After Self

🔗 **[LeetCode 315 · Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/)** — *Hard*

**Hard · merge sort's counting twist — the "sorting has a side effect" insight.**

**The question.** For each position, how many values *to its right* are smaller? For `[5,2,6,1]` the answer is `[2,1,1,0]`: after 5 come 2 and 1; after 2 comes 1; after 6 comes 1; after 1, nothing. Equal values do not count.

**The slow way.** For each value, scan everything to its right: O(n²).

**What is wasted?** The same thing as in [counting inversions](#-the-classic-twist--counting-inversions). That problem wanted one total; this one wants the total split up by the *left* item of each pair.

**The better idea.** During a merge, when a left item is finally placed, every right item placed before it was smaller. So keep a counter of right items placed, and add it to the left item's answer at that moment.

One difficulty: sorting moves the values, and then we no longer know whose answer to add to. So leave `nums` alone and sort a list of *positions* by the values they point at. (A Fenwick tree, a structure for running totals from
[chapter 20](20-advanced-data-structures.md), also solves this in O(n log n).)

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
- **Watch out.** The shortcut `rank[x] ?: (BIG + x)`, where `?:` supplies a fallback when the map has no entry, can overflow or collide with a real rank.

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
  valid when it is used. See the [greedy explanation](16-greedy.md#queue-reconstruction-by-height-406--tallest-first).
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

### Check your understanding

1. An array of 1,000,000 values was sorted, then exactly one value was changed to something random. Which of insertion sort, merge sort and heapsort would you expect to be fastest, and why?
2. `[[1,4],[4,5]]`: one block or two? What must you ask, and which character of the code changes?
3. Someone sorts employees by name, then by department with `IntArray`-style quicksort on department numbers, and finds the names out of order within a department. What went wrong, and what are two fixes?
4. A conference wants the maximum *total prize money* from non-overlapping competitions. Why does "earliest end first" fail? Give a two-interval example.
5. You must find the 10 largest of 50 million numbers read from a file that does not fit in memory. Does quickselect help?

<details>
<summary>Answers</summary>

1. Insertion sort. One changed value creates at most `n − 1` inversions, so it needs at most about 2 million steps. Merge sort as written here always does about 20 million (`n log₂ n`), and heapsort on distinct values usually needs a similar number or more, jumping around in memory. (TimSort would notice the long runs and also be close to linear.)
2. Ask whether touching counts as overlapping. With `next[0] <= current[1]` you get one block, `[1,5]`; with `<` you get two.
3. The second sort was not stable, so it shuffled equal departments. Either use a stable sort for the second pass, or sort once with a comparator that uses department and then name.
4. Take `[1,2]` with prize 1 and `[1,10]` with prize 100. Earliest end takes the first and blocks the second. The exchange argument breaks because swapping one interval for another keeps the *count* the same but not the *value*.
5. Not directly: it needs random access to the whole array. Keep only the best 10 seen so far and replace the smallest of them when a larger number arrives. That is the size-`k` min-heap of [chapter 12](12-heaps-and-priority-queues.md).

</details>

**What you can do now.** You can say what sorting buys, explain merge sort and quicksort from their inner steps, sort records safely by several keys, and recognise which endpoint an interval problem wants. If you did only the first reading, go on: chapter 09 does not
depend on the second. Next is [09 · Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md), about containers that decide *which* item you are allowed to take out next.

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
