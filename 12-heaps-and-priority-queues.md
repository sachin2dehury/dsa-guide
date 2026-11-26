# 12 · Heaps & Priority Queues

> **A heap is the data structure for "give me the best one, repeatedly."** It keeps
> the minimum (or maximum) reachable in `O(1)` and re-settles in `O(log n)` after each
> take — without ever fully sorting. This chapter is the mechanism (an array pretending
> to be a tree), the JVM API and its sharp edges, and the five problem shapes —
> top-K, two-heaps, k-way merge, greedy scheduling, and the skyline sweep — that heaps
> own in interviews.

> 🧠 **Reframe:** Full sorting is overpaying when you only ever inspect the current winner. A heap deliberately leaves siblings unordered so that maintaining "who is on top right now" costs `O(log n)` per change instead of `O(n)` or `O(n log n)` — and because the tree is complete, the entire structure lives inside a flat, cache-friendly array with zero node pointers.

**In this chapter:**
[The implicit-array heap](#the-implicit-array-heap) ·
[Decode the question](#-decode-the-question-before-choosing-a-priority-structure) ·
[Sift-up and sift-down](#sift-up-and-sift-down) ·
[Heapify in linear time](#heapify-in-linear-time) ·
[The Kotlin/JVM PriorityQueue API](#the-kotlinjvm-priorityqueue-api) ·
[Top-K selection](#top-k-selection) ·
[Two heaps for a running median](#two-heaps-for-a-running-median) ·
[k-way merge](#k-way-merge) ·
[Scheduling and greedy with heaps](#scheduling-and-greedy-with-heaps) ·
[The skyline problem](#the-skyline-problem) ·
[When not to reach for a heap](#-when-not-to-reach-for-a-heap) ·
[Problem set](#-problem-set--heaps-and-priority-queues) ·
[Problem index](#-problem-index)

---

## The implicit-array heap

A **binary heap** is a **complete binary tree** (every level full except the last,
which fills left to right) obeying the **heap property**:

> **Min-heap property:** every node's key is `≤` both of its children's keys.
> (Max-heap: `≥`.) Therefore the **minimum sits at the root**, always.

> 🌍 **Real-world analogy.** A hospital emergency waiting room. The triage nurse always
knows who is seen next — the most urgent patient — and can name them instantly. But
nobody has ranked the whole room from most to least urgent, and nobody needs to. When
a new patient arrives, the nurse only re-compares them against a handful of others to
find where they slot in. That is a heap: **one extreme is instantly available, and the
rest is deliberately left unsorted.**

The magic is that a complete tree has **no gaps**, so you can store it in a plain
array with *no pointers at all* — the parent/child relationships become **index
arithmetic**:

```mermaid
graph TD
    subgraph "tree view"
        rootNode["1 (index 0)"] --> leftChild["3 (index 1)"]
        rootNode --> rightChild["6 (index 2)"]
        leftChild --> leftChildLeft["5 (index 3)"]
        leftChild --> leftChildRight["9 (index 4)"]
        rightChild --> rightChildLeft["8 (index 5)"]
    end
```

*Stored as:* `[1, 3, 6, 5, 9, 8]` — index 0 is the root, and:

| From node at `index` | Formula |
|------------------------|---------|
| **Parent** | `(index - 1) / 2` (integer division) |
| **Left child** | `2 * index + 1` |
| **Right child** | `2 * index + 2` |

The tree is called **implicit** because nothing in memory actually stores it. There
are no node objects and no links — only a flat array plus those three formulas. The
tree exists purely as a way of *reading* the array.

### 🧠 Why an array beats pointers here

A general **binary search tree (BST)** — a tree keeping smaller keys left and larger
keys right (see [chapter 11](11-trees-and-bst.md)) — needs `left`/`right` pointers
because it has *holes*: a node might
have a left child but no right. A heap is **complete by construction**, so the
children of any `index` are *guaranteed* to be at `2 * index + 1` and
`2 * index + 2` with nothing missing in between. That buys you three things a
pointer tree can't:

- **Zero pointer overhead** — no per-node object header, no `left`/`right` fields.
  An `IntArray` of `n` heap entries is just `n` ints.
- **Cache locality** — parent and children are near each other in one contiguous
  block, so sift operations stride through memory the CPU has already prefetched. A
  pointer tree scatters nodes across the heap (the memory kind) and thrashes cache.
- **Trivial "last node"** — the last leaf is simply `items[size - 1]`, which is exactly
  what insert and extract need. In a pointer tree, *finding* the last position of a
  complete tree is itself annoying.

The heap property is **weaker than sorting** — siblings are unordered, and the array
is *not* sorted. That weakness is the point: maintaining the full sort costs
`O(n log n)`; maintaining only "root is the min" costs `O(log n)` per update.

> 🏭 **Where this is actually used.** Operating-system process schedulers pick the
next runnable thread from a priority queue, and discrete-event simulators (network
models, queueing models, circuit simulators) keep pending events in a min-heap keyed
by timestamp so the next event to happen is always one `poll` away.

> 📖 **Go deeper:** [Binary heap (Wikipedia)](https://en.wikipedia.org/wiki/Binary_heap) ·
> [VisuAlgo · Heap](https://visualgo.net/en/heap) ·
> [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html)

### 🎯 Decode the question before choosing a priority structure

**Step 1 — read the shape of the question.**

| Prompt shape | Input representation | Expected return | Clue |
|---|---|---|---|
| kth largest / smallest, top k | array or stream + `k` | one rank or `k` values | retain only the best boundary |
| running median | online `add` + query calls | median after any prefix | need both middle boundaries |
| merge sorted sources | `k` lists/arrays/iterators | one globally sorted stream | next answer is among current fronts |
| rooms / machines / jobs | intervals or tasks | minimum resources or schedule | repeatedly choose earliest finish / best available |
| repeated combine-two-best | multiset of costs/frequencies | total cost or final item | every step needs the current two extremes |
| arbitrary delete / floor / range | dynamic keyed values | lookup, neighbour, or ordered range | need more than the root extreme |

**Step 2 — pin down the constraints, then pick the structure.**

| Prompt shape | Constraints / guarantees to extract | Target complexity | Structure that follows |
|---|---|---|---|
| kth largest / smallest, top k | streaming? mutate input? need sorted output? `k << n`? | `O(n log k)`, `O(k)` space | size-`k` heap; quickselect for one in-memory rank |
| running median | duplicates? even-count definition? deletion/window? | `O(log n)` add, `O(1)` query | max-heap lower half + min-heap upper half |
| merge sorted sources | total `N`; sources individually sorted | `O(N log k)` | min-heap containing one frontier per source |
| rooms / machines / jobs | can endpoints touch? preemption? tie order? | usually `O(n log n)` | sort one dimension + heap the other |
| repeated combine-two-best | operation is greedy and creates a new item | `O(n log n)` | min- or max-heap |
| arbitrary delete / floor / range | duplicates? frequent removals by value? | `O(log n)` per update/query | `TreeMap` multiset, not a plain heap |

---

## Sift-up and sift-down

Two primitives repair the heap property after a local violation. Everything else —
insert, extract, heapify — is built from them.

- **sift-up** (a.k.a. *bubble-up*, *swim*, *percolate up*): a node is **smaller than
  its parent** (violates min-heap upward). Swap it up until it fits. Used after
  **insert**.
- **sift-down** (a.k.a. *bubble-down*, *sink*, *percolate down*): a node is **larger
  than a child** (violates downward). Swap it down toward the smaller child until it
  fits. Used after **extract-min**.

> 💡 The three names mean the same thing; textbooks differ — swim/sink in Sedgewick,
> percolate in Weiss, and heapify/sift in CLRS and standard libraries.

```mermaid
flowchart LR
    subgraph "insert 2 -> sift-up"
        insertStep1["append 2 at the end"] --> insertStep2["2 < parent? swap up"] --> insertStep3["repeat until parent <= 2 or root"]
    end
    subgraph "extract-min -> sift-down"
        extractStep1["swap root with last, drop last"] --> extractStep2["new root > a child? swap with SMALLER child"] --> extractStep3["repeat until <= both children or leaf"]
    end
```

### 🤔 In plain English

| Operation | What happens | Cost |
|-----------|--------------|------|
| **peek** | Read `items[0]`. | `O(1)` |
| **insert(value)** | Append `value` at the end (keeps completeness), then **sift-up**. | `O(log n)` |
| **extract-min** | Save `items[0]`; move the last element to the root; shrink; **sift-down**. | `O(log n)` |

A complete heap of `n` nodes has height `⌊log₂ n⌋`, and sift moves cross **at most
one level per step**, so both insert and extract are `O(log n)`.

### Concrete array-state walkthroughs

Both views matter. The **array** is what actually exists in memory; the **tree** is
what the index formulas let you pretend exists. Each trace below shows the two side
by side so you can see one move happen in both at once.

**Dry run — sift-up** after `push(1)` on the valid min-heap `[2,5,4,9,7,8]`. Append
at the end first, so the complete-tree shape stays valid, then walk the parent chain.

| Step | `index` / parent | Comparison | `items` after the step |
|---|---|---|---|
| append & swap | `index=6`, parent `2` | `items[2]=4 > 1` → swap | `[2,5,1,9,7,8,4]` |
| swap | `index=2`, parent `0` | `items[0]=2 > 1` → swap | `[1,5,2,9,7,8,4]` |
| stop | `index=0` | reached the root, loop ends | `[1,5,2,9,7,8,4]` ✓ |

```text
   append 1              swap at index=6       swap at index=2
      2(0)                  2(0)                  1(0)  ← new minimum
     /    \                /    \                /    \
   5(1)   4(2)           5(1)   1(2)           5(1)   2(2)
   / \    / \            / \    / \            / \    / \
 9(3) 7(4) 8(5) 1(6)   9(3) 7(4) 8(5) 4(6)   9(3) 7(4) 8(5) 4(6)
```

Only the new node can violate the upward parent chain; every untouched subtree
remains a heap. That is why following **one parent path** — here the spine
`6 → 2 → 0` — is enough, and why the cost is the height, `O(log n)`.

**Dry run — sift-down** after `pop()` on `[1,3,4,8,6,7,5]`. Removing the minimum
leaves a hole at the root, so the *last* element (`5`) is promoted there and sunk.

| Step | `index` / children | Choice | `items` after the step |
|---|---|---|---|
| promote last | `index=0`, children `3,4` | `smallest = 1` (value 3) | `[5,3,4,8,6,7]` |
| swap | `index=0` → `index=1` | swap 5 with its smaller child 3 | `[3,5,4,8,6,7]` |
| stop | `index=1`, children `8,6` | `5 <= 8` and `5 <= 6` → `smallest == index` | `[3,5,4,8,6,7]` ✓ |

```text
  after promoting 5      swap at index=0
      5(0)                  3(0)  ← new minimum
     /    \                /    \
   3(1)   4(2)           5(1)   4(2)
   / \    /              / \    /
 8(3) 6(4) 7(5)        8(3) 6(4) 7(5)
```

Only the replacement root can violate a downward path. Always compare **both**
children and swap with the smaller one; swapping with `4` here would leave `3` below
`4` and the heap would still be broken.

Here is a complete, correct min-heap over `Int` built from the two primitives:

```kotlin
class IntMinHeap {
    private val items = ArrayList<Int>()                    // the implicit tree
    val size: Int get() = items.size
    fun isEmpty() = items.isEmpty()
    fun peek(): Int = items[0]                              // O(1)

    fun push(value: Int) {                                  // O(log n)
        items.add(value)                                    // append keeps completeness
        siftUp(items.size - 1)
    }

    fun pop(): Int {                                        // O(log n)
        val top = items[0]
        val last = items.removeAt(items.size - 1)           // remove the real last slot
        if (items.isNotEmpty()) {                           // move it to the root, sink it
            items[0] = last
            siftDown(0)
        }
        return top
    }

    private fun siftUp(start: Int) {
        var index = start
        while (index > 0) {
            val parent = (index - 1) / 2
            if (items[parent] <= items[index]) break        // parent already smaller → done
            swap(parent, index); index = parent
        }
    }

    private fun siftDown(start: Int) {
        var index = start
        val itemCount = items.size
        while (true) {
            val left = 2 * index + 1                        // the child-index formulas
            val right = 2 * index + 2
            var smallest = index
            if (left < itemCount && items[left] < items[smallest]) smallest = left
            if (right < itemCount && items[right] < items[smallest]) smallest = right
            if (smallest == index) break                    // fits → done
            swap(index, smallest); index = smallest         // sink toward the smaller child
        }
    }

    private fun swap(firstIndex: Int, secondIndex: Int) {
        val temp = items[firstIndex]
        items[firstIndex] = items[secondIndex]
        items[secondIndex] = temp
    }
}
```

- **🐛 Bugs & edge cases:** in `siftDown` you must swap with the **smaller** child, not
  just any out-of-order child, or you re-break the property. In `pop`, when the heap
  had exactly one element, the removed last *is* the root — guard with `isNotEmpty()`
  before writing `items[0]`. `peek()` and `pop()` also require a non-empty heap; decide
  whether your public API throws or returns null. Integer parent formula uses
  **floor** division, which Kotlin `Int / Int` already gives.

> 💡 You will almost never hand-roll this in an interview — reach for
> `java.util.PriorityQueue`. Write it only when you need a **decrease-key** or an
> **index map** the stdlib does not provide (see
> [the API caveats](#the-kotlinjvm-priorityqueue-api)).

---

## Heapify in linear time

Building a heap from `n` unsorted elements looks like it should cost `O(n log n)` —
push each element (`log n`) `n` times. But **bulk heapify is `O(n)`**, and the
"prove it" follow-up is a classic.

> **Heapify** is the name for rearranging an arbitrary array *in place* until it
> satisfies the heap property, without producing a sorted array along the way.

The algorithm: put all `n` elements in the array as-is, then **sift-down every
internal node**, from the last one up to the root. Leaves (the bottom half of the
array) are already valid one-node heaps, so you start at index `n/2 − 1`.

```kotlin
fun buildHeap(items: IntArray) {
    // Indices n/2 .. n-1 are leaves — already valid one-node heaps — so start just below.
    for (index in items.size / 2 - 1 downTo 0) siftDown(items, index, items.size)
}

private fun siftDown(items: IntArray, start: Int, itemCount: Int) {
    var index = start
    while (true) {
        val left = 2 * index + 1
        val right = 2 * index + 2
        var smallest = index
        if (left < itemCount && items[left] < items[smallest]) smallest = left
        if (right < itemCount && items[right] < items[smallest]) smallest = right
        if (smallest == index) break                        // subtree here is a heap → done
        val temp = items[index]
        items[index] = items[smallest]
        items[smallest] = temp
        index = smallest
    }
}
```

### Bottom-up heapify walkthrough

**Dry run** on `items = [9,4,7,1,0,3,2]` (`n = 7`). The last internal node is
`n/2 - 1 = 2`; indices `3..6` are leaves and already valid one-node heaps, so the
loop never visits them.

| `index` | Node / children | Swaps performed | `items` after that subtree is repaired |
|---|---|---|---|
| `index=2` | value 7; children 3, 2 | 1 — swap 7 with 2 | `[9,4,2,1,0,3,7]` |
| `index=1` | value 4; children 1, 0 | 1 — swap 4 with 0 | `[9,0,2,1,4,3,7]` |
| `index=0` | value 9; children 0, 2 | 2 — swap 9 with 0, then with 1 | `[0,1,2,9,4,3,7]` ✓ |

```text
      start              after index=2        after index=1         after index=0
      9(0)                  9(0)                  9(0)                  0(0)
     /    \                /    \                /    \                /    \
   4(1)   7(2)           4(1)   2(2)           0(1)   2(2)           1(1)   2(2)
   / \    / \            / \    / \            / \    / \            / \    / \
 1(3) 0(4) 3(5) 2(6)   1(3) 0(4) 3(5) 7(6)   1(3) 4(4) 3(5) 7(6)   9(3) 4(4) 3(5) 7(6)
```

The invariant moves **upward**: before processing `index`, both of its child
subtrees are already heaps, so `siftDown(index)` only has to push one value down and
the subtree rooted there becomes a heap too. When `index=0` finishes, the whole array
is a heap. **Do not sift-up every element and call that heapify** — it works, but costs
`O(n log n)` instead of `O(n)`.

### Counting the work per level — where the `O(n)` comes from

The whole run above cost **4 swaps** for 7 elements. That is the claim made concrete,
and here is why it stays linear. Lay out a perfect heap of `n = 15` and count each
level separately — a node at **height `h`** (leaves are height 0) can sink at most
`h` levels:

| Height `h` | Nodes at that height | Max swaps each | Max work at this level |
|---|---|---|---|
| 0 — leaves | 8 | 0 | **0** |
| 1 | 4 | 1 | 4 |
| 2 | 2 | 2 | 4 |
| 3 — the root | 1 | 3 | 3 |
| **total** | **15** | — | **11 swaps** |

Read the two middle columns against each other: as you climb, the per-node cost grows
by `1` while the node count **halves**. Their product — the right-hand column — peaks
almost immediately and then *shrinks*, because halving beats adding one. The levels
that are expensive per node are exactly the levels that have almost no nodes in them,
so the column never gets a chance to accumulate: it totals `11`, comfortably under
`n = 15`, rather than climbing toward `n log n`. The summation below turns that
observation into the formal bound.

Now do the same count for the naive **sift-up** build, where each element is inserted
and can climb the full distance to the root. The costs land on the *opposite* side:

| Depth | Nodes at that depth | Max swaps each | Max work |
|---|---|---|---|
| 3 — leaves | 8 | 3 | **24** |
| 2 | 4 | 2 | 8 |
| 1 | 2 | 1 | 2 |
| 0 — the root | 1 | 0 | 0 |
| **total** | **15** | — | **34 swaps** |

**34 versus 11 on the same 15 elements.** The eight leaves are half the tree, and
sift-up charges them the *maximum* while sift-down charges them *nothing*. That single
asymmetry is the entire result.

### 🧠 Why it works — the summation

The insight: **most nodes are near the bottom, where sift-down is cheap.** A node at
**height `h`** (leaves are height 0) does `O(h)` work. The number of nodes at that
height is `O(n / 2^(h+1))`; this asymptotic bound safely absorbs the final partial
level and integer rounding. Summing the work:

```text
Total  =  Σ (nodes at height h) · O(h)
       =  Σ_{h=0}^{log n} O(n / 2^(h+1)) · O(h)
       =  O(n) · Σ_{h=0}^{∞} h / 2^(h+1)
```

The tail sum `Σ_{h≥0} h / 2^(h+1)` **converges to 1**. Therefore:

```text
Total  =  O(n) · 1  =  O(n)
```

The intuition in one line: **half the nodes are leaves and do zero work; a quarter
are one level up and sift at most once; only the lone root can sift the full
`log n`** — the cheap-many dominate the expensive-few, and the geometric series
tames the sum.

| Build method | Cost | Why |
|--------------|------|-----|
| `n` × insert (sift-**up**) | `O(n log n)` | Most nodes are leaves, and sift-**up** from a leaf can travel the full height. |
| Bulk heapify (sift-**down**) | **`O(n)`** | Most nodes are leaves, and sift-**down** from a leaf travels **zero**. |

> 💡 The asymmetry is the whole trick: sift-**up** is expensive exactly where the
> nodes are numerous (the bottom), while sift-**down** is cheap exactly there. Same
> tree, opposite direction, different complexity class. **`Heapsort`** uses this
> `O(n)` build followed by `n` extract-max for `O(n log n)` total, in-place.

> 🏭 **Where this is actually used.** Any system that loads a large batch and then
wants repeated extremes builds the heap this way rather than inserting one by one —
Python's `heapq.heapify`, C++'s `std::make_heap`, and the build phase of heapsort
inside sorting libraries all take the `O(n)` bottom-up route.

> 📖 **Go deeper:** [Heapsort (Wikipedia)](https://en.wikipedia.org/wiki/Heapsort) ·
> [Sedgewick · Priority queues](https://algs4.cs.princeton.edu/24pq/) ·
> [VisuAlgo · Heap](https://visualgo.net/en/heap)

---

## The Kotlin/JVM PriorityQueue API

Kotlin has no stdlib heap; you use **`java.util.PriorityQueue`**. It is a binary
**min-heap by default** (natural ordering). Know its API *and its three sharp edges*
— they are frequent follow-up questions.

A **comparator** is just an object that answers "which of these two comes first?".
Kotlin builds one for you from a *selector* — `compareBy { it.cost }` means "order by
the `cost` field, ascending" — and `compareByDescending` / `reverseOrder()` flip that
answer. Pass one to `PriorityQueue` and it decides what "minimum" means.

```kotlin
import java.util.PriorityQueue

data class Task(val id: Int, val cost: Int)

fun priorityQueueTour(frequency: Map<Int, Int>) {
    val minHeap = PriorityQueue<Int>()                         // min-heap (natural order)
    val maxHeap = PriorityQueue<Int>(reverseOrder<Int>())      // max-heap
    val maxHeapAlt = PriorityQueue<Int>(compareByDescending<Int> { it })   // same thing

    minHeap.offer(5); minHeap.offer(1); minHeap.offer(3)       // add: O(log n)
    minHeap.peek()                                             // 1, without removing: O(1)
    minHeap.poll()                                             // 1, and removes it: O(log n)

    // Comparator heaps — the interview workhorse:
    val byFrequency = PriorityQueue<Int>(compareBy<Int> { frequency.getValue(it) })  // derived key
    val byFirst = PriorityQueue<IntArray>(compareBy<IntArray> { it[0] })    // by first field
    val byTwo   = PriorityQueue<IntArray>(compareBy<IntArray>({ it[0] }, { it[1] })) // tie-break
    val byCost  = PriorityQueue<Task>(compareByDescending<Task> { it.cost }) // custom object
}
```

> ⚠️ **Write `compareBy<T> { … }`, not `compareBy { … }`, inside a `PriorityQueue(…)`
> call.** `PriorityQueue` has several one-argument constructors (`Comparator`,
> `Collection`, `SortedSet`, `PriorityQueue`), so Kotlin cannot work backwards from the
> argument to the element type and reports *"cannot infer type for this parameter"*.
> The same applies to `reverseOrder<Int>()` and `compareByDescending<Int> { it }`. The
> alternative is to annotate the variable instead —
> `val heap: PriorityQueue<Int> = PriorityQueue(reverseOrder())`.

> ⚠️ **Never write `{ first, second -> first - second }` in a comparator.** `Int`
> subtraction wraps on extreme values (for example, `Int.MIN_VALUE - 1` overflows
> positive and flips the comparison); always use `compareValues(first, second)`,
> `first.compareTo(second)`, or `Integer.compare(first, second)`.

```kotlin
// Java note: `new PriorityQueue<>(Collections.reverseOrder())` for a max-heap;
//            `(a, b) -> a.cost - b.cost` risks overflow — use Integer.compare / Comparator.comparingInt.
// Python note: heapq is a min-heap over a list — heappush / heappop; for a max-heap
//              push negated values; heapify(list) is the O(n) build.
```

### ⚠ The three sharp edges

1. **`remove(element)` is `O(n)`, not `O(log n)`.** `PriorityQueue.remove(Object)`
   does a **linear scan** to find the element, then a sift. There is *no* efficient
   "delete this arbitrary value". If your algorithm needs arbitrary deletion, either
   use **lazy deletion** (below) or switch to `TreeSet`/`TreeMap`.
2. **Iteration order is NOT sorted.** `for (x in pq)`, `pq.toArray()`, and
   `pq.forEach` walk the *internal array*, which is only heap-ordered — the root is
   first, the rest is not sorted. The **only** way to get sorted output is to `poll()`
   repeatedly (which drains the heap).
3. **There is no decrease-key.** Classic Dijkstra/Prim assume you can lower a node's
   priority in `O(log n)`. `PriorityQueue` can't. Two standard workarounds:
   - **Lazy deletion** — never update in place; `offer` a *new* entry with the better
     key, and on `poll` **skip stale entries** with a validity check (compare the
     popped distance against the best-known array; if worse, discard). This is the
     idiom used in [Dijkstra](14-graphs-advanced.md).
   - **Index-map heap** — maintain `pos[element] = its index in the heap array` and a
     hand-rolled `decreaseKey` that sifts from that index. More code, exact `O(log n)`.

```kotlin
import java.util.PriorityQueue

// Lazy-deletion skeleton (used for decrease-key-free Dijkstra):
data class State(val node: Int, val distance: Long)

/** `adjacency[node]` lists `(neighbour, edgeWeight)` pairs. Returns the best distance to each node. */
fun dijkstra(adjacency: List<List<Pair<Int, Int>>>, source: Int): LongArray {
    val distances = LongArray(adjacency.size) { Long.MAX_VALUE }
    val heap = PriorityQueue<State>(compareBy<State> { it.distance })
    distances[source] = 0L
    heap.offer(State(source, 0L))
    while (heap.isNotEmpty()) {
        val (node, distance) = heap.poll()
        if (distance != distances[node]) continue            // stale entry, skip it
        for ((neighbour, weight) in adjacency[node]) {
            val nextDistance = distance + weight.toLong()    // keep the addition in Long
            if (nextDistance < distances[neighbour]) {
                distances[neighbour] = nextDistance
                heap.offer(State(neighbour, nextDistance))   // fresh, better entry
            }
        }
    }
    return distances
}
```

### When to use `TreeSet`/`TreeMap` instead

If you need ordered access **and** deletion/lookup by key, a **balanced BST** wins.
`java.util.TreeSet`/`TreeMap` give `O(log n)` `add`, `remove`, `contains`, plus
`first`/`last`/`floor`/`ceiling`/`higher`/`lower` and range views — capabilities a
heap simply lacks. A `TreeMap<value, count>` acts as a **multiset** when you need
duplicates (a `TreeSet` can't hold them). See
[when not to reach for a heap](#-when-not-to-reach-for-a-heap).

> 📖 **Go deeper:** [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) ·
> [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue) ·
> [Dijkstra and the lazy-deletion frontier](14-graphs-advanced.md)

> 🔗 **From mechanics to the five interview patterns:** Now that you know how `PriorityQueue` maintains its extreme in `O(log n)`, the first high-frequency pattern flips your intuition: to keep the `k` **largest** items, you actually want a **min**-heap of size `k`.

---

## Top-K selection

"Find the k largest / smallest / most frequent" is the single most common heap cue.
The key realisation: a **size-`k` min-heap** yields the **k largest** elements.

> 🌍 **Real-world analogy.** A talent show with only three trophies on the table. As
each act finishes you compare them against the *weakest* act currently holding a
trophy — and only that one. If the newcomer is better, the weakest act hands their
trophy over and leaves; otherwise the newcomer leaves. You never rank all 500 acts,
and you only ever need to know who is *currently worst of the three*. That "currently
worst of the keepers" is exactly the root of a size-3 min-heap.

### 🧠 Why a size-k min-heap gives the k largest

Keep a min-heap capped at `k`. Push each element; if the heap exceeds `k`, **poll the
minimum**. The invariant: *the heap always holds the `k` largest elements seen so far,
and its root is the smallest of those `k` — i.e. the current kth-largest.* Any new
element bigger than the root belongs in the top-k, so it displaces the root; anything
smaller than the root can never be in the top-k and is discarded. After one pass, the
root **is** the kth largest.

```kotlin
import java.util.PriorityQueue

fun findKthLargest(numbers: IntArray, rank: Int): Int {
    val heap = PriorityQueue<Int>()                       // min-heap of size ≤ rank
    for (number in numbers) {
        heap.offer(number)
        if (heap.size > rank) heap.poll()                 // evict the smallest
    }
    return heap.peek()                                    // smallest of the rank largest
}
```

- **⏱️ Complexity:** `O(n log k)` time, `O(k)` space. **Space is the win** — you never
  hold more than `k` elements, so this streams over data far larger than memory.

### Heap vs quickselect vs sort — the streaming axis

| Approach | Time · Space | Streaming? | Dynamic delete / order queries? | Reach for it when |
|---|---|---|---|---|
| **Sort, take k** | `O(n log n)` · `O(1)`–`O(n)` | ❌ needs all data | no updates after sorting | `n` small, or you need everything sorted anyway |
| **Size-k heap** | `O(n log k)` · `O(k)` | ✅ **yes** | root only; arbitrary remove is `O(k)` | huge/streaming `n`, small `k`, repeated extreme access |
| **Quickselect** | `O(n)` avg, `O(n²)` worst · `O(1)` extra | ❌ needs full array, mutates it | no | one-shot rank in an in-memory array; output need not be sorted |
| **`TreeMap` multiset** | `O(n log k)` if capped · `O(k)` | ✅ | **yes**: remove, floor, ceiling, min/max | sliding windows or keyed deletion/order queries |
| **Bucket / counting** | `O(n+R)` · `O(R)` | usually ❌ | direct counts only | bounded value/frequency range `R` |

> 💡 **The streaming argument is why interviewers love heaps.** If the data arrives as
> a stream or is too big for RAM, quickselect (which needs the whole array in memory
> and mutates it) is off the table, and the `O(k)`-space heap is the only clean
> answer. If it's a fixed in-memory array and you just want *a* kth element,
> **quickselect is asymptotically better** — say so. See
> [quickselect](08-sorting-and-intervals.md) and
> [binary search on the answer](07-binary-search.md).

Here is the size-2 heap's state on the sample `[3,2,1,5,6,4]`; each arrow applies
"offer, then evict the minimum if size exceeds 2":

```mermaid
flowchart LR
    heapState0["{}"] -->|"3"| heapState1["{3}"]
    heapState1 -->|"2"| heapState2["{2,3}"]
    heapState2 -->|"1; evict 1"| heapState3["{2,3}"]
    heapState3 -->|"5; evict 2"| heapState4["{3,5}"]
    heapState4 -->|"6; evict 3"| heapState5["{5,6}"]
    heapState5 -->|"4; evict 4"| heapState6["{5,6}; root 5"]
```

**Top K Frequent Elements** (LC 347 — "LC" is LeetCode's problem number throughout
this guide) combines a hashmap with the size-k heap:

```kotlin
import java.util.PriorityQueue

fun topKFrequent(numbers: IntArray, topCount: Int): IntArray {
    val frequency = HashMap<Int, Int>()
    for (number in numbers) frequency[number] = (frequency[number] ?: 0) + 1
    // min-heap by frequency; <Int> is required because PriorityQueue is overloaded
    val heap = PriorityQueue<Int>(compareBy<Int> { frequency.getValue(it) })
    for (key in frequency.keys) {
        heap.offer(key)
        if (heap.size > topCount) heap.poll()             // evict the least frequent
    }
    return IntArray(topCount) { heap.poll() }
}
```

Bucket sort solves this in `O(n)` (index buckets by frequency `0..n`) — mention it as
the optimal follow-up when `k` is large.

> 🏭 **Where this is actually used.** "Trending now" feeds, game leaderboards and
"top 10 slowest endpoints" dashboards are top-K over a stream too large to
sort, and a bounded heap per window — discarding everything that cannot beat its
root — is the standard way to compute them.

> 📖 **Go deeper:** [quickselect and partitioning](08-sorting-and-intervals.md) ·
> [binary search on the answer](07-binary-search.md) ·
> [NeetCode · Heap / Priority Queue](https://neetcode.io/practice)

> 🔗 **What if the rank you need is not a fixed `k`, but the moving middle of a growing stream?** One heap can guard one boundary; pairing a max-heap below the midpoint with a min-heap above it pins the median between their two roots in `O(1)`.

---

## Two heaps for a running median

**Find Median from Data Stream** (LC 295): numbers arrive one at a time; after each,
report the median in `O(1)`. Re-sorting is `O(n log n)` per query — far too slow.
This pattern is usually called **median maintenance**: keeping the middle of a
growing collection continuously available without ever sorting it.

> 🌍 **Real-world analogy.** A school photograph where the class must line up by
height. Rather than re-sorting the whole line each time a pupil joins, keep two
groups: the shorter half and the taller half, each facing the gap in the middle. Only
the *tallest of the short group* and the *shortest of the tall group* stand at the
boundary, and the middle of the class is always one of those two faces. A newcomer
joins one group and, if that makes it larger, the boundary pupil steps across.

### 🧠 Why two heaps work — the balance invariant

Split the numbers into a **lower half** and an **upper half**. Store the lower half in
a **max-heap** (so its top is the *largest of the small numbers*) and the upper half
in a **min-heap** (its top is the *smallest of the big numbers*). Keep the invariant:

> `lowerHalf` and `upperHalf` differ in size by **at most one**, and **every element
> of `lowerHalf` ≤ every element of `upperHalf`**.

Then the two heap tops straddle the median: if the halves are equal size the median
is their **average**; if `lowerHalf` has one extra, the median is
**`lowerHalf.peek()`**. Insertion is `O(log n)` (one push + at most one rebalancing
move); the median read is `O(1)`.

```mermaid
flowchart LR
    subgraph "lower half: MAX-heap"
        lowerHalf["... 3, 5, 7  (top = 7)"]
    end
    subgraph "upper half: MIN-heap"
        upperHalf["8, 10, 12 ...  (top = 8)"]
    end
    lowerHalf -->|"top 7"| median["median between 7 and 8"]
    upperHalf -->|"top 8"| median
```

The **"funnel then rebalance"** idiom keeps both invariants with no manual comparison
against the two tops:

```kotlin
import java.util.PriorityQueue

class MedianFinder {
    private val lowerHalf = PriorityQueue<Int>(reverseOrder<Int>())  // max-heap, lower half
    private val upperHalf = PriorityQueue<Int>()                     // min-heap, upper half

    fun addNum(number: Int) {
        lowerHalf.offer(number)
        upperHalf.offer(lowerHalf.poll())                 // funnel largest-of-low into high
        if (upperHalf.size > lowerHalf.size) {            // rebalance: lower holds the extra
            lowerHalf.offer(upperHalf.poll())
        }
    }

    fun findMedian(): Double =
        if (lowerHalf.size > upperHalf.size) lowerHalf.peek().toDouble()   // odd → lower top
        else (lowerHalf.peek().toDouble() + upperHalf.peek().toDouble()) / 2.0  // no overflow
}
```

- **⏱️ Complexity:** `addNum` `O(log n)`, `findMedian` `O(1)`, space `O(n)`.
- **The "funnel then rebalance" trick** guarantees the *ordering* invariant for free:
  by always routing the new number through `lowerHalf` and then moving its max into
  `upperHalf`, you never have to compare `number` against both tops manually.

### The sliding-window-median complication (LC 480)

If the median is over a **sliding window**, elements must **leave** the heaps as the
window advances — and heaps have no efficient arbitrary delete (edge #1 above). Three
fixes: **lazy deletion** (a `HashMap<value, pendingRemovals>`, purge stale tops before
reading) with a running size correction; **two `TreeSet<Pair<value,index>>`**
structures, where the unique index preserves duplicate values; or two
`TreeMap<value,count>` multisets. The ordered-set/map variants support `O(log k)`
removal directly. A plain `TreeSet<Int>` is wrong because equal window values would
collapse into one entry. This is a genuinely harder problem — flag the deletion
issue explicitly in an interview.

> 🏭 **Where this is actually used.** Latency dashboards face this problem for percentiles:
a rolling p50/p95/p99 over a metrics stream is median maintenance with the split moved
off centre. Production monitoring backends more often use a bounded histogram or sketch
than two heaps, but the goal is the same — never buffer every request time.

> 📖 **Go deeper:** [Priority queue — applications (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue) ·
> [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html)

---

## k-way merge

Merging `k` already-sorted sequences is a heap's home turf: a **size-`k` min-heap**
holds the current front of each sequence, so the global next-smallest is always the
heap's root. This is the **k-way merge**: merge sort combines two runs at a time, and
this generalises that step to `k` at once.

> 🌍 **Real-world analogy.** Three queues of people already standing in order of
ticket number, and you must serve everyone in global ticket order. You never look
past the front of each queue — the next person to serve is always one of the three
people currently at the front. Serve one, and that queue's next person steps forward.

### 🧠 Why it works

Each sorted list is exhausted in order, so at any moment the overall smallest unmerged
element is the smallest among the `k` list-fronts. A min-heap of those `k` fronts
gives that in `O(log k)`; after popping one, you push the **next** element from the
*same* list. Every element is pushed and popped exactly once → `O(N log k)` where `N`
is the total element count.

```mermaid
flowchart LR
    listA["list A: 1 -> 4 -> 7"] --> heap
    listB["list B: 2 -> 5 -> 8"] --> heap
    listC["list C: 3 -> 6 -> 9"] --> heap
    heap["min-heap of the k fronts"] --> output["poll smallest, push its successor"]
```

**Merge k Sorted Lists** (LC 23):

```kotlin
import java.util.PriorityQueue

class ListNode(var `val`: Int) { var next: ListNode? = null }

fun mergeKLists(lists: Array<ListNode?>): ListNode? {
    val heap = PriorityQueue<ListNode>(compareBy<ListNode> { it.`val` })
    for (node in lists) if (node != null) heap.offer(node)   // seed with each list's head
    val dummy = ListNode(0)
    var tail = dummy
    while (heap.isNotEmpty()) {
        val node = heap.poll()                               // global smallest front
        tail.next = node; tail = node
        node.next?.let { heap.offer(it) }                    // advance that list
    }
    return dummy.next
}
```

- **⏱️ Complexity:** `O(N log k)` time, `O(k)` heap space.

**Kth Smallest Element in a Sorted Matrix** (LC 378) is a 2-D k-way merge — each row
is a sorted list. Seed the heap with the first column, then pop `k` times, pushing the
right-neighbour each time:

```kotlin
import java.util.PriorityQueue

fun kthSmallest(matrix: Array<IntArray>, rank: Int): Int {
    val size = matrix.size
    val heap = PriorityQueue<IntArray>(compareBy<IntArray> { it[0] })  // (value, row, col)
    for (row in 0 until minOf(size, rank)) heap.offer(intArrayOf(matrix[row][0], row, 0))
    var result = 0
    repeat(rank) {
        val cell = heap.poll()
        result = cell[0]
        val row = cell[1]; val col = cell[2]
        if (col + 1 < size) {
            heap.offer(intArrayOf(matrix[row][col + 1], row, col + 1))  // step right
        }
    }
    return result
}
```

- **⏱️ Complexity:** `O(k log n)`. The **binary-search-on-the-answer** alternative
  runs in `O(n log(max−min))` and is often preferred when `k` is large — it counts
  "how many matrix entries `≤ mid`" per guess. Cross-link:
  [binary search on the answer](07-binary-search.md#binary-search-on-the-answer).

Other k-way problems: **Smallest Range Covering Elements from K Lists** (632 — keep
one element per list in the heap, track the min/max spread) and **Find K Pairs with
Smallest Sums** (373).

> 🏭 **Where this is actually used.** External sorting merges sorted chunks that were
each small enough to fit in memory, and log-structured merge trees (the storage engine
under Cassandra, RocksDB and LevelDB) merge sorted on-disk segments exactly this way.
Log aggregators merge per-host files into one timeline with the same heap.

> 📖 **Go deeper:** [merge sort and external sorting](08-sorting-and-intervals.md) ·
> [binary search on the answer](07-binary-search.md#binary-search-on-the-answer) ·
> [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue)

---

## Scheduling and greedy with heaps

A heap turns many greedy strategies into clean code: *"always process the most urgent
/ most frequent / cheapest thing next"* is exactly a `poll`.

> 🌍 **Real-world analogy.** A hotel receptionist with a rack of room keys. Guests
arrive in check-in order (that is the sort), and the receptionist only ever looks at
the key whose room frees up soonest (that is the heap top). If that room is already
clean by the time this guest arrives, reuse it; otherwise open another room. The
number of keys off the rack at the busiest moment is the answer.

**Meeting Rooms II** (LC 253) — minimum rooms to host all meetings. Sort by start;
keep a **min-heap of room-availability times** (one entry per room allocated so far).
For each meeting, if the earliest available room is free by its start, remove that
old end time and reuse the room; otherwise allocate a new room. Then insert this
meeting's end. The heap size is the number of rooms allocated, which only grows when
all existing rooms are busy, so it equals the peak concurrency.

```kotlin
import java.util.PriorityQueue

fun minMeetingRooms(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[0] }                            // by start time
    val endTimes = PriorityQueue<Int>()                   // one latest end per allocated room
    for (interval in intervals) {
        if (endTimes.isNotEmpty() && endTimes.peek() <= interval[0]) endTimes.poll()   // a room freed up
        endTimes.offer(interval[1])                       // occupy a room until interval end
    }
    return endTimes.size                                  // rooms held at peak
}
```

More greedy-heap classics:

| Problem | LC | Heap does | Insight |
|---------|----|-----------|---------|
| [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | 621 | Max-heap of remaining counts | Or the closed-form `max(tasks.size, (maxCount - 1) * (n + 1) + ties)`. |
| [Reorganize String](https://leetcode.com/problems/reorganize-string/) | 767 | Max-heap by frequency | Repeatedly place the two most-frequent chars; feasible iff `maxFreq ≤ ⌈n/2⌉`. |
| [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | 1167 | Min-heap of lengths | Always fuse the two shortest (Huffman-style). |
| [IPO](https://leetcode.com/problems/ipo/) | 502 | Sort by capital + max-heap by profit | Unlock affordable projects, take the most profitable. |
| [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | 1834 | Min-heap by (duration, index) | Advance time; among available tasks pick the shortest. |
| [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | 743 | Min-heap by distance | This **is** [Dijkstra](14-graphs-advanced.md) — a bridge to weighted graphs. |
| [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | 1642 | Min-heap of climbs | Spend ladders on the biggest gaps; bricks on the rest. |

> 💡 The recurring pattern: **sort to fix one dimension, heap to greedily pick along
> the other.** IPO sorts by capital and heaps by profit; Meeting Rooms II sorts by
> start and heaps by end. Spotting "two competing dimensions" is the trigger.

> 🏭 **Where this is actually used.** Sizing a worker pool for overlapping jobs — cluster
schedulers, CI runners — is the Meeting Rooms II shape, and Huffman coding, the "fuse the
two cheapest" greedy behind DEFLATE (ZIP) and JPEG, is a min-heap loop.

> 📖 **Go deeper:** [greedy interval scheduling](08-sorting-and-intervals.md) ·
> [Dijkstra on weighted graphs](14-graphs-advanced.md) ·
> [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue)

---

## The skyline problem

**The Skyline Problem** (LC 218) is the hard capstone: given rectangular buildings
`[left, right, height]`, output the outline as "key points" where the visible height
changes. It fuses an **event sweep** with a **max-heap plus lazy deletion**.

A **sweep line** is an imaginary vertical line dragged across the input from left to
right; you only stop it at the handful of `x` coordinates where something can change,
and you carry a small "currently active" structure along with it.

### 🧠 Why the event encoding works

Sweep a vertical line left to right. The skyline's height at any `x` is the **tallest
currently-active building**. Heights only *change* at building edges, so those edges
are the only `x` we must examine — the **events**. Encode each building `[L, R, H]` as
two events:

- a **start** `(L, −H)` — negative height flags "a building begins",
- an **end** `(R, +H)` — positive height flags "a building ends".

Sort events by `x`, breaking ties by the *second field ascending*. That single
comparator gets **all** the tricky ties right:

- **Two starts at the same `x`** → the more-negative (taller) is processed first, so
  we emit the taller height once.
- **A start and an end at the same `x`** → the start (negative) precedes the end
  (positive), so the outline never dips to reappear.
- **Two ends at the same `x`** → the shorter end (smaller positive) first.

Maintain a **max-heap of active heights** (seeded with `0` = ground). On a **start**,
add the height. On an **end**, you can't remove from a binary heap in `O(log n)`
(edge #1), so **lazily mark it** and purge stale tops before reading. After each
event, if the current max differs from the previous emitted height, that `x` is a key
point.

```mermaid
flowchart TD
    sortEvents["sort events by x-coordinate, tie-break by height field"] --> eachEvent["for each event"]
    eachEvent --> isStart{"start? height < 0"}
    isStart -->|yes| pushHeight["heap.offer(-height)"]
    isStart -->|no| markEnd["toRemove(height)++"]
    pushHeight --> purge["purge stale tops while top is marked"]
    markEnd --> purge
    purge --> changed{"heap max != previousMax?"}
    changed -->|yes| emit["emit (positionX, currentMax); previousMax = currentMax"]
    changed -->|no| eachEvent
```

```kotlin
import java.util.PriorityQueue

fun getSkyline(buildings: Array<IntArray>): List<List<Int>> {
    // 1. turn each building into two edge events
    val events = ArrayList<IntArray>()
    for (building in buildings) {
        events.add(intArrayOf(building[0], -building[2]))  // start: negative height
        events.add(intArrayOf(building[1], building[2]))   // end:   positive height
    }
    events.sortWith(compareBy({ it[0] }, { it[1] }))      // x asc, then height field asc

    // 2. sweep left to right, tracking the tallest active building
    val keyPoints = ArrayList<List<Int>>()
    val heap = PriorityQueue<Int>(reverseOrder<Int>())    // max-heap of active heights
    heap.offer(0)                                         // ground level
    val toRemove = HashMap<Int, Int>()                    // lazy-deletion counts
    var previousMax = 0

    for (event in events) {
        val positionX = event[0]; val height = event[1]
        if (height < 0) heap.offer(-height)               // a building starts
        else toRemove[height] = (toRemove[height] ?: 0) + 1  // mark a building's end
        while (heap.isNotEmpty() && (toRemove[heap.peek()] ?: 0) > 0) {
            toRemove[heap.peek()] = toRemove[heap.peek()]!! - 1
            heap.poll()                                   // discard an ended building
        }
        // 3. emit a key point only when the visible height actually changes
        val currentMax = heap.peek()
        if (currentMax != previousMax) {
            keyPoints.add(listOf(positionX, currentMax))
            previousMax = currentMax
        }
    }
    return keyPoints
}
```

- **⏱️ Complexity:** `O(n log n)` — sorting dominates; each building is offered and
  lazily removed once. Space `O(n)`.
- **Why lazy deletion is safe:** a marked height only matters when it reaches the
  **top** of the heap; we purge it exactly then, so it never pollutes a `currentMax`
  reading. Buried marked heights sit harmlessly until they surface.

> 🏭 **Where this is actually used.** The same sweep renders histogram and chart
outlines in plotting libraries, computes the union of rectangles in computational
geometry, and drives VLSI layout checks where overlapping metal shapes must be merged
into one silhouette.

> 📖 **Go deeper:** [interval sweeps and merging](08-sorting-and-intervals.md) ·
> [Binary heap (Wikipedia)](https://en.wikipedia.org/wiki/Binary_heap)

### Beginner contracts for the named heap algorithms

| Algorithm | What / when | Core steps, why, and a tiny example | Complexity | Alternative / pitfall |
|---|---|---|---|---|
| Sift-up | Repair after an append makes a child smaller than its parent | Compare with the parent and swap upward until ordered — only the new node's parent chain can be wrong. Append 1 to `[2,5,4]` → `[1,2,4,5]`. | `O(log n)` | Used for insert, not bulk build; stop as soon as the parent fits |
| Sift-down | Repair after a root replacement or after a key increases | Compare **both** children and swap with the smaller one, or the violation just moves. `[5,3,4]` → `[3,5,4]`. | `O(log n)` | Choosing the wrong child can preserve a violation |
| Bottom-up heapify | Turn one unsorted array into a heap | Sift down internal nodes from `n/2-1` to `0`, so both child subtrees are already heaps when you reach a node. `[9,4,7,1,0,3,2]` → `[0,1,2,9,4,3,7]`. | `O(n)` | Repeated insertion is simpler but `O(n log n)` |
| Size-`k` top-K heap | Keep only the best `k`, including over streams | Offer each item; when the size hits `k+1`, evict the root — it is the weakest keeper and can never re-enter. Second largest of `[3,2,5]` keeps `{3,5}`. | `O(n log k)`, `O(k)` | Quickselect is faster on average for one in-memory rank; sorting gives full order |
| Two-heaps median | Query the median after each insertion | Max-heap for the lower half, min-heap for the upper half, sizes kept within one so the tops straddle the middle. `1,2,3` → medians `1, 1.5, 2`. | add `O(log n)`, query `O(1)` | Sliding windows need deletion support; convert to `Double` before adding tops |
| k-way merge | Merge sorted lists or streams | Heap one current front per source; pop the global minimum, then advance only that source. `[1,4] + [2,3]` → `[1,2,3,4]`. | `O(N log k)`, `O(k)` | Balanced pairwise merge has the same time; never heap all `N` items |
| Sort + greedy heap | One field unlocks items; another chooses the next best | Sort events/tasks on the unlocking field, offer what is now available, poll the required extreme. Meetings: sort starts, heap end times. | usually `O(n log n)` | Define tie rules; sometimes a two-pointer sweep is simpler |
| Lazy deletion | Heap lacks fast arbitrary remove or decrease-key | Mark stale entries and discard them only once they surface at the root, where they would first do harm. Old distance 9 is skipped after the best becomes 5. | each entry `O(log n)` | Must keep validity counts/versions correct; stale entries increase memory |
| Skyline sweep | Visible maximum changes only at building edges | Sort start/end events, maintain the active max, emit only genuine height changes. One building `[2,5,3]` → `[[2,3],[5,0]]`. | `O(n log n)` | Shared-`x` tie order is essential; `TreeMap` multiset is a removal-friendly alternative |

---

## ⚠ When not to reach for a heap

A heap is *only* good at "repeatedly give me the extreme." The moment you need more,
it is the wrong tool:

| You need… | Heap? | Use instead |
|-----------|-------|-------------|
| Arbitrary **delete by value** / **search** / **update** | ❌ `remove` is `O(n)`, no lookup | **`TreeSet` / `TreeMap`** (`O(log n)`), or a hand-rolled index-map heap |
| **floor / ceiling / range** queries | ❌ | **`TreeMap`** (`floorKey`, `ceilingKey`, `subMap`) |
| Everything in **sorted order** | ❌ iteration isn't sorted; draining is `O(n log n)` | **just sort** the array once |
| The **k largest when `k ≈ n`** | ❌ `O(n log k) ≈ O(n log n)` and messier | **just sort** |
| **Decrease-key** (textbook Dijkstra/Prim) | ⚠️ not built in | **lazy deletion** or an index-map heap |
| The min **once** (no repeated extraction) | ❌ heap build is overkill | a single **linear scan** `O(n)` |

> 💡 The clean interview line: *"A heap gives me the min/max repeatedly in `O(log n)`,
> but no ordered iteration, no `O(log n)` arbitrary delete, and no range queries — for
> those I'd use a `TreeMap`. And if `k` is close to `n`, I'd just sort."*

---

## 📋 Problem set — heaps and priority queues

Easy → hard; ⭐ = must-do. Six worked in full, the rest as compact triggers.

### 🧩 Worked: 1. Kth Largest Element in an Array — LC 215 ⭐

🔗 **[LeetCode 215 · Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/)** — *Medium*

**Medium.** The canonical top-K, and the natural stage for the heap-vs-quickselect
debate.

> 🌍 **Real-world framing:** Reporting the 5th-slowest API endpoint from a day of
> latency samples, without sorting the whole day.

- **Restate:** return the kth largest value (by rank, duplicates count) in an
  unsorted array.
- **Example / expected output:** `numbers=[3,2,1,5,6,4]`, `rank=2` → `5`.
- **Extracted contract:** `1 <= rank <= numbers.size`; duplicates occupy separate ranks,
  the input need not remain sorted, and the target should beat full sorting when
  `rank` is small or input streams.
- **Extracted clues:** "kth largest/smallest", no requirement that the rest be sorted.
- **Brute force:** sort descending, index `rank−1` → `O(n log n)`.
- **Key insight:** a **size-`rank` min-heap** holds the `rank` largest; its root is the answer,
  in `O(n log k)` time and `O(k)` space — and it *streams*.
- **Alternatives / trade-offs:** quickselect is `O(n)` average and `O(1)` extra but
  mutates an in-memory array and has quadratic worst case; sorting is simplest when
  the caller also needs global order; a max-heap of all `n` values wastes space.
- **Correctness invariant:** after processing any prefix, the heap contains exactly
  its `min(rank, prefixSize)` largest values, with the smallest retained value at root.

```kotlin
import java.util.PriorityQueue

fun findKthLargest(numbers: IntArray, rank: Int): Int {
    val heap = PriorityQueue<Int>()                       // min-heap, capped at rank
    for (number in numbers) {
        heap.offer(number)
        if (heap.size > rank) heap.poll()
    }
    return heap.peek()
}
```

- **Code walkthrough:** offer each value, temporarily allowing `rank+1`; polling removes
  the only value that cannot belong to that prefix's top `rank`. After the final value,
  the root is the smallest member of the top `rank`, hence rank `rank` from the top.
- **Dry run** on `numbers = [3, 2, 1, 5, 6, 4]`, `rank = 2`:

| number | heap after offer | size > rank? poll | heap (the 2 largest so far) |
|--------|------------------|-------------------|------------------------------|
| 3 | [3] | no | [3] |
| 2 | [2,3] | no | [2,3] |
| 1 | [1,3,2] | yes → poll 1 | [2,3] |
| 5 | [2,3,5] | yes → poll 2 | [3,5] |
| 6 | [3,5,6] | yes → poll 3 | [5,6] |
| 4 | [4,6,5] | yes → poll 4 | [5,6] |

  `heap.peek() = 5` = 2nd largest. ✓

- **Complexity:** `O(n log k)` time, `O(k)` space. **Why it works:** see the
  [size-k invariant](#top-k-selection).
- **Follow-up:** *"Faster?"* → **quickselect**, `O(n)` average (partition around a
  pivot, recurse into the side containing rank `k`), but `O(n²)` worst case and it
  needs the full array in memory. *"Streaming?"* → the heap, because quickselect can't
  stream. This tension is the point of the question.

### 🧩 Worked: 2. Top K Frequent Elements — LC 347 ⭐

🔗 **[LeetCode 347 · Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/)** — *Medium*

**Medium.** Hashmap + heap, with a slick linear-time follow-up.

> 🌍 **Real-world framing:** Building a "trending hashtags" panel from a firehose of
> posts.

- **Restate:** return the `k` values that occur most often.
- **Example / expected output:** `[1,1,1,2,2,3]`, `k=2` → `{1,2}` in any order.
- **Extracted contract:** `k` does not exceed the number of distinct values; ties may
  permit multiple valid outputs unless an order is explicitly required.
- **Extracted clues:** "k most frequent/common".
- **Brute force:** count, sort entries by frequency, take `k` → `O(n log n)`.
- **Key insight:** count with a hashmap, then a **size-`k` min-heap keyed by
  frequency** keeps the k most frequent in `O(n log k)`.
- **Alternatives / trade-offs:** frequency buckets give `O(n)` time and are ideal
  because frequencies lie in `1..n`; sorting distinct entries is often simplest;
  the heap generalises to streaming counts but updated keys require reinsertion or a
  custom indexed heap.
- **Correctness invariant:** after each distinct key, the heap retains the `k`
  highest-frequency keys seen so far; its root is the cheapest retained key to evict.

```kotlin
import java.util.PriorityQueue

fun topKFrequent(numbers: IntArray, topCount: Int): IntArray {
    val frequency = HashMap<Int, Int>()
    for (number in numbers) frequency[number] = (frequency[number] ?: 0) + 1
    val heap = PriorityQueue<Int>(compareBy<Int> { frequency.getValue(it) })  // min by freq
    for (key in frequency.keys) {
        heap.offer(key)
        if (heap.size > topCount) heap.poll()             // drop the least frequent
    }
    return IntArray(topCount) { heap.poll() }
}
```

- **Code walkthrough:** first build `value → count`; then offer each distinct value
  using count as priority, evicting the least frequent whenever size becomes
  `topCount+1`; finally drain the retained keys. Heap drain order is irrelevant
  because any result order is accepted.
- **Dry run** on `numbers = [1,1,1,2,2,3]`, `topCount = 2`. `frequency = {1:3, 2:2,
  3:1}`. Offer 1,
  offer 2 → heap `[2,1]` (min by freq, so 2 on top). Offer 3 → heap `[3,1,2]`, size 3 >
  2 → poll least frequent (3). Heap holds `{1, 2}`. Result `[2, 1]` (any order accepted).
- **Complexity:** `O(n log k)` time, `O(n)` space.
- **Follow-up (asked often):** *"Beat `O(n log k)`?"* → **bucket sort**: index buckets
  `0..n` by frequency, walk buckets high→low collecting `k` — `O(n)` time. The heap is
  the natural first answer; the bucket is the "can you do better".

### 🧩 Worked: 3. Find Median from Data Stream — LC 295 ⭐

🔗 **[LeetCode 295 · Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/)** — *Hard*

**Hard.** The two-heaps pattern in its purest form.

> 🌍 **Real-world framing:** A monitoring agent reporting the median request latency
> continuously, without storing every request it has ever seen in sorted order.

- **Restate:** support `addNum(x)` on a stream and `findMedian()` after each, both fast.
- **Example / expected output:** after adding `1`, `2`, `3`, reported medians are
  `1.0`, `1.5`, `2.0`.
- **Extracted contract:** calls are online; duplicates and negative values are valid;
  median of an even prefix is the arithmetic mean. Convert before addition to avoid
  `Int` overflow; `findMedian()` follows at least one insertion.
- **Extracted clues:** "median of a running stream", "median so far".
- **Brute force:** keep a sorted list; `addNum` is `O(n)` (insertion), `findMedian`
  `O(1)`. The `O(n)` insert per element is the bottleneck.
- **Key insight:** a **max-heap (lower half) + min-heap (upper half)** balanced within
  one in size; the median is one top or the average of both.
- **Alternatives / trade-offs:** an order-statistic tree supports rank plus deletion
  but is not in the JVM standard library; a `TreeMap` multiset helps sliding windows;
  re-sorting on every query is simple but too slow.
- **Correctness invariant:** `lowerHalf.size == upperHalf.size` or
  `lowerHalf.size == upperHalf.size+1`, and every value in `lowerHalf` is `<=` every
  value in `upperHalf`; therefore their tops are the middle one or two values.

```kotlin
import java.util.PriorityQueue

class MedianFinder {
    private val lowerHalf = PriorityQueue<Int>(reverseOrder<Int>())  // max-heap: lower half
    private val upperHalf = PriorityQueue<Int>()                     // min-heap: upper half

    fun addNum(number: Int) {
        lowerHalf.offer(number)
        upperHalf.offer(lowerHalf.poll())             // route the max of lower into upper
        if (upperHalf.size > lowerHalf.size) {        // keep lower the (possibly) bigger half
            lowerHalf.offer(upperHalf.poll())
        }
    }
    fun findMedian(): Double =
        if (lowerHalf.size > upperHalf.size) lowerHalf.peek().toDouble()
        else (lowerHalf.peek().toDouble() + upperHalf.peek().toDouble()) / 2.0
}
```

- **Code walkthrough:** (1) insert into `lowerHalf`; (2) move `lowerHalf`'s maximum to
  `upperHalf`, which restores cross-half ordering; (3) if `upperHalf` became larger,
  move its minimum back; (4) read one or both boundary tops.
- **Dry run** — add `1, 2, 3`:

| add | after step 1 (lowerHalf.offer) | after step 2 (upperHalf gets max) | after rebalance | median |
|-----|-------------------------|-------------------------------|-----------------|--------|
| 1 | lowerHalf=[1] | lowerHalf=[], upperHalf=[1] | upper>lower → lowerHalf=[1], upperHalf=[] | 1.0 |
| 2 | lowerHalf=[2,1] | lowerHalf=[1], upperHalf=[2] | equal | (1+2)/2 = 1.5 |
| 3 | lowerHalf=[3,1] | lowerHalf=[1], upperHalf=[2,3] | upper>lower → lowerHalf=[2,1], upperHalf=[3] | 2.0 |

- **Complexity:** `addNum` `O(log n)`, `findMedian` `O(1)`, space `O(n)`. **Why it
  works:** the [balance invariant](#two-heaps-for-a-running-median).
- **Variant:** *Sliding Window Median* (480) — elements must leave; use lazy deletion,
  two `TreeSet<(value,index)>` sets, or `TreeMap<value,count>` multisets so duplicates
  remain distinct.

### 🧩 Worked: 4. Merge k Sorted Lists — LC 23 ⭐

🔗 **[LeetCode 23 · Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/)** — *Hard*

**Hard.** The k-way merge template; extremely common at Amazon/Microsoft.

> 🌍 **Real-world framing:** Combining per-server log files, each already in timestamp
> order, into one chronological stream.

- **Restate:** merge `k` sorted linked lists into one sorted list.
- **Example / expected output:** `[1→4], [2→6], [3→5]` → `1→2→3→4→5→6`.
- **Extracted contract:** lists may be empty, nodes should be relinked rather than
  copied unless required, and `N` is the total node count.
- **Extracted clues:** "merge k sorted …", "combine k streams in order".
- **Brute force:** concatenate all nodes and sort → `O(N log N)`; or merge lists
  pairwise one-by-one → `O(Nk)`.
- **Key insight:** a **min-heap of the k current heads** always surfaces the global
  next-smallest in `O(log k)` → `O(N log k)`.
- **Alternatives / trade-offs:** balanced divide-and-conquer merging also gives
  `O(N log k)` and avoids a heap; sequential pairwise merging degrades to `O(Nk)`;
  collect-and-sort discards the useful per-list ordering.
- **Correctness invariant:** the heap contains the smallest unmerged node from every
  non-exhausted list, so its root is the globally smallest remaining node.

```kotlin
import java.util.PriorityQueue

class ListNode(var `val`: Int) { var next: ListNode? = null }

fun mergeKLists(lists: Array<ListNode?>): ListNode? {
    val heap = PriorityQueue<ListNode>(compareBy<ListNode> { it.`val` })
    for (node in lists) if (node != null) heap.offer(node)
    val dummy = ListNode(0); var tail = dummy
    while (heap.isNotEmpty()) {
        val node = heap.poll()
        tail.next = node; tail = node
        node.next?.let { heap.offer(it) }
    }
    return dummy.next
}
```

- **Code walkthrough:** seed one head per list; repeatedly poll the global minimum,
  append that existing node to the result, and offer its successor—the new frontier
  for exactly that list.
- **Dry run** on `[[1,4],[2,6],[3,5]]`: heap seeds `{1,2,3}` → poll 1 (push 4) → poll 2
  (push 6) → poll 3 (push 5) → poll 4 → poll 5 → poll 6. Output `1→2→3→4→5→6`.
- **Complexity:** `O(N log k)` time, `O(k)` space (`N` = total nodes). **Why it works:**
  each list is consumed in order, so the min of the fronts is the global min.
- **Variant:** *Merge k sorted arrays* — identical, store `(value, arrayIdx, elemIdx)`.
  *Divide-and-conquer* pairwise merging also hits `O(N log k)` with `O(1)` extra space
  when iterative (`O(log k)` stack if recursive).

### 🧩 Worked: 5. Meeting Rooms II — LC 253 ⭐

🔗 **[LeetCode 253 · Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/)** — *Medium* · 🔒 Premium

**Medium.** The archetypal "sort one dimension, heap the other".

> 🌍 **Real-world framing:** Sizing a pool of CI build agents so no queued job ever
> waits for a runner.

- **Restate:** the minimum number of rooms so that no two overlapping meetings share
  one.
- **Example / expected output:** `[[0,30],[5,10],[15,20]]` → `2`.
- **Extracted contract:** intervals are half-open for reuse (`end <= nextStart`);
  input may be empty and can be reordered; output is peak simultaneous demand.
- **Extracted clues:** "minimum rooms / resources", "maximum overlap of intervals".
- **Brute force:** at each meeting's start time, count how many meetings have `start <= t < end`; take the maximum → `O(n²)`.
- **Key insight:** sort by **start**; a **min-heap of room-availability times**
  identifies the earliest reusable room. Replace that room's old end time when it
  is free; otherwise add a new room. Heap size = rooms allocated = peak demand.
- **Alternatives / trade-offs:** sorting starts and ends separately gives a compact
  two-pointer sweep with the same asymptotics; a `TreeMap` event sweep is useful when
  coordinates are aggregated; the heap most directly models room reuse.
- **Correctness invariant:** before assigning a meeting, the heap stores one latest
  end time for every room allocated so far, and its root is the earliest availability.
  If the root exceeds the new start, every allocated room is busy and a new room is
  necessary; otherwise replacing that root safely reuses a room.

```kotlin
import java.util.PriorityQueue

fun minMeetingRooms(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[0] }
    val endTimes = PriorityQueue<Int>()
    for (interval in intervals) {
        if (endTimes.isNotEmpty() && endTimes.peek() <= interval[0]) endTimes.poll()   // free a room
        endTimes.offer(interval[1])
    }
    return endTimes.size
}
```

- **Code walkthrough:** sort starts; for each interval, release the earliest room if
  it is available, then push this meeting's end. The heap size never decreases below
  the number of rooms allocated, so its final size is the peak required count.
- **Dry run** on `[[0,30],[5,10],[15,20]]` (sorted):

| meeting | earliest end | free? | heap (end times) | rooms |
|---------|--------------|-------|------------------|-------|
| [0,30] | — | — | [30] | 1 |
| [5,10] | 30 | 30 > 5 → no | [10,30] | 2 |
| [15,20] | 10 | 10 ≤ 15 → poll 10 | [20,30] | 2 |

  Answer **2**. ✓

- **Complexity:** `O(n log n)` time, `O(n)` space. **Why it works:** the heap top is
  always the soonest a room frees; if even *that* room is still busy at the next start,
  every room is busy → we truly need one more.
- **Variant:** the **sweep-line** version — sort starts and ends separately, `+1` on a
  start, `−1` on an end, track the running max — same `O(n log n)`, no heap.

### 🧩 Worked: 6. The Skyline Problem — LC 218

🔗 **[LeetCode 218 · The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/)** — *Hard*

**Hard.** Event sweep + max-heap with lazy deletion — the chapter's capstone.

> 🌍 **Real-world framing:** Rendering the visible outline of overlapping bars in a
> chart, where only the tallest shape at each `x` is drawn.

- **Restate:** from building rectangles, produce the outer silhouette as points where
  its height changes.
- **Example / expected output:** `[[2,9,10],[3,7,15],[5,12,12]]` →
  `[[2,10],[3,15],[7,12],[12,0]]`.
- **Extracted contract:** coordinates can be large, buildings may overlap or share
  edges, and output contains only height-change key points in increasing `x`.
- **Extracted clues:** "outline/silhouette", "height changes", overlapping rectangles.
- **Brute force:** for every unit `x` compute the max active height → `O(n · range)`,
  far too slow for large coordinates.
- **Key insight:** process only building **edges** as events; a **max-heap of active
  heights** gives the silhouette height; **lazy deletion** handles removals the heap
  can't do directly. (Full walkthrough and code in
  [the skyline section](#the-skyline-problem).)
- **Alternatives / trade-offs:** a `TreeMap<height,count>` removes active heights in
  `O(log n)` directly and simplifies staleness; divide-and-conquer merges skylines
  in `O(n log n)`; coordinate scanning is unacceptable when the range dwarfs `n`.
- **Correctness invariant:** after processing all edge events at the current sweep
  position in tie-safe order and purging marked tops, `heap.peek()` is exactly the
  maximum height covering that `x`; emit only when it differs from `previousMax`.

- **Code walkthrough:** encode starts as negative heights and ends as positive,
  sort by `(x, encodedHeight)`, add starts or mark ends, purge ended heights only
  when they reach the top, then compare the active maximum with the last emitted one.
- **Dry run** on `[[2,9,10],[3,7,15],[5,12,12],[15,20,10],[19,24,8]]` → emits
  `[2,10] [3,15] [7,12] [12,0] [15,10] [20,8] [24,0]`. At `x=7` the tallest (15) ends,
  the heap's next max is 12 → key point `[7,12]`; at `x=12` the last building over the
  gap ends, max drops to ground `0` → `[12,0]`.
- **Complexity:** `O(n log n)` time, `O(n)` space. **Why it works:** the tie-break
  comparator makes starts precede ends at equal `x` and orders same-type edges so each
  key point is emitted exactly once.
- **Variant:** *The Skyline* also has a **divide-and-conquer** solution (merge two
  skylines like merge-sort) with the same `O(n log n)`.

### The rest — drill these

Each card gives you the statement, the signal that should fire, and *why* the heap
trick is correct — enough to attempt the problem unaided, without handing you the code.

#### [1046 · Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) ⭐ — Easy

- **What it asks.** Given stone weights, repeatedly smash the two heaviest together;
  they cancel if equal, otherwise the difference remains as a new stone. Return the
  weight of the last stone, or `0` if none remains.
- **Signal.** "Repeatedly take the two largest" — the set changes after every step, so
  a one-off sort is not enough.
- **Approach.** A max-heap gives the two heaviest in `O(log n)` each, and the leftover
  difference is pushed straight back in, so the next round is ready immediately.
  Re-sorting after every smash would be `O(n log n)` *per round*; the heap pays that
  cost once at build time and only `O(log n)` per change afterwards.
- **Complexity.** `O(n log n)` time, `O(n)` space.

#### [703 · Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) — Easy

- **What it asks.** Support an `add(value)` call on a stream and, after each call,
  return the kth largest value seen so far.
- **Signal.** "Kth largest **as data arrives**" — the answer must survive between calls.
- **Approach.** Hold the [size-`k` min-heap](#top-k-selection) as a *field*, not a
  local, so it persists across `add` calls. Its root is permanently the kth largest,
  so `add` is just offer-then-evict-if-oversized and the answer is a `peek`. Nothing
  smaller than the root can ever be the kth largest again, which is why discarding it
  is safe.
- **Complexity.** `O(log k)` per `add`, `O(k)` space.

#### [1337 · The K Weakest Rows in a Matrix](https://leetcode.com/problems/the-k-weakest-rows-in-a-matrix/) — Easy

- **What it asks.** Given a binary matrix whose rows list soldiers (`1`) before
  civilians (`0`), return the indices of the `k` weakest rows — fewest soldiers first,
  and for equal counts the smaller row index first.
- **Signal.** "K smallest by a derived key", with an explicit tie rule.
- **Approach.** Reduce each row to its soldier count, then run a size-`k` heap ordered
  by `(strength, index)` so the comparator encodes the tie rule directly rather than
  needing a second pass. Because each row's `1`s come first, the count is the position
  of the first `0`, which binary search finds in `O(log n)` instead of `O(n)`.
- **Complexity.** `O(mn + m log k)`; with the binary-count variant `O(m log n + m log k)`.

#### [973 · K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) ⭐ — Medium

- **What it asks.** Given points on a plane and an integer `k`, return the `k` points
  nearest the origin.
- **Signal.** "K nearest" — top-K where the key is computed, not stored.
- **Approach.** This is top-K *smallest*, so invert the trick from the chapter: keep a
  size-`k` **max**-heap, whose root is the *worst* keeper, and evict the root whenever
  the heap overflows. Order by `x*x + y*y` and skip `sqrt` entirely — square root is
  monotonic, so it never changes which point is closer, and avoiding it removes
  floating-point error and a per-point cost.
- **Complexity.** `O(n log k)` time, `O(k)` space. Quickselect gives `O(n)` average.

#### [692 · Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) — Medium

- **What it asks.** Given a list of words, return the `k` most frequent; words with
  equal frequency must come back in lexicographic order.
- **Signal.** "K frequent" **plus an explicit tie rule** — the tie rule is the whole
  difficulty.
- **Approach.** A size-`k` heap must keep the *worst* candidate at the root so that
  eviction removes it. "Worst" here means lowest frequency, and among equal
  frequencies the *lexicographically largest* word — so the comparator is frequency
  ascending, word **descending**. That is the opposite of the final answer order, so
  drain the heap and reverse the result at the end.
- **Watch out.** Getting the comparator right but forgetting to reverse the drain is
  the most common wrong submission here.
- **Complexity.** `O(n log k)` time, `O(n)` space.

#### [451 · Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) — Medium

- **What it asks.** Given a string, return a rearrangement in which characters are
  grouped and ordered by decreasing frequency.
- **Signal.** "Reorder by frequency" — output length equals input length.
- **Approach.** Count each character, then drain a max-heap keyed by count, appending
  each character `count` times. Because counts are bounded by the string length, the
  bucket alternative beats the heap: index an array by count, walk it from high to low,
  and skip the `log` factor entirely.
- **Complexity.** `O(n log Σ)` with the heap, `O(n)` with buckets (`Σ` = alphabet size).

#### [767 · Reorganize String](https://leetcode.com/problems/reorganize-string/) ⭐ — Medium

- **What it asks.** Rearrange a string so no two adjacent characters are equal, or
  report that it is impossible.
- **Signal.** "No two adjacent equal" — a spacing constraint driven by frequency.
- **Approach.** The only thing that can break you is the most frequent character, so
  spend it first and never twice in a row: poll the two highest-count characters, emit
  both, decrement, and push back whatever still has count left. Emitting *two distinct*
  characters per round guarantees the pair placed is never adjacent-equal. It is
  feasible exactly when `maxFreq ≤ ⌈n/2⌉` — with more than that, some copy has no gap
  left to sit in by the pigeonhole principle.
- **Complexity.** `O(n log Σ)` time, `O(Σ)` space.

#### [621 · Task Scheduler](https://leetcode.com/problems/task-scheduler/) ⭐ — Medium

- **What it asks.** Given task labels and a cooldown `n` that must elapse between two
  runs of the *same* task, return the minimum number of time units (including idles)
  to run them all.
- **Signal.** "Cooldown between identical items" — again the most frequent task is the
  bottleneck.
- **Approach.** Simulate with a max-heap of remaining counts: each round, pull up to
  `n+1` distinct tasks, then return the still-positive ones to the heap. The closed
  form falls out of the same picture — the most frequent task creates `maxCount - 1`
  gaps of width `n + 1`, plus one final slot for each task tied at `maxCount`. Guard it
  with `max(thatFormula, totalTasks)`, because with many distinct tasks the gaps fill
  naturally and no idling is needed at all.
- **Complexity.** `O(n)` with the closed form; the simulation is `O(n log Σ)`.

#### [1167 · Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) 🔒 — Medium

- **What it asks.** Repeatedly join two sticks at a cost equal to their combined
  length until one stick remains; return the minimum total cost.
- **Signal.** "Repeatedly combine the cheapest two, and the result re-enters the pool."
- **Approach.** This is **Huffman coding** — David Huffman's 1952 construction. Every
  join a stick survives charges its length again, so a stick's total contribution is
  its length times its depth in the merge tree. Merging the two *shortest* sticks first
  pushes the small lengths deepest and the large lengths shallowest, which is exactly
  what minimises that sum. A min-heap supplies the two shortest and absorbs the new
  combined stick in `O(log n)`.
- **Complexity.** `O(n log n)` time, `O(n)` space.

#### [373 · Find K Pairs with Smallest Sums](https://leetcode.com/problems/find-k-pairs-with-smallest-sums/) — Medium

- **What it asks.** Given two sorted arrays, return the `k` pairs `(a, b)` — one
  element from each — with the smallest sums.
- **Signal.** "K smallest over a grid of combinations" that is far too large to build.
- **Approach.** Think of the pairs as an implicit matrix, sorted along both axes. Seed
  a min-heap with the first column `(i, 0)` for `i in 0 until min(n, k)` and, each time
  you pop `(i, j)`, push only its right neighbour `(i, j + 1)`. That explores `O(k)`
  cells instead of `n·m`. Because each row only advances `j -> j + 1`, every cell has a
  unique predecessor and can never be pushed twice — no `visited` set is needed (a
  `visited` set is only required if seeding `(0, 0)` alone and pushing both
  `(i + 1, j)` and `(i, j + 1)`).
- **Complexity.** `O(k log min(n, k))` time, `O(min(n, k))` space.

#### [378 · Kth Smallest Element in a Sorted Matrix](https://leetcode.com/problems/kth-smallest-element-in-a-sorted-matrix/) ⭐ — Medium

- **What it asks.** Given an `n × n` matrix whose rows and columns are each sorted
  ascending, return the kth smallest value in the whole matrix.
- **Signal.** "Kth smallest, rows and columns already sorted."
- **Approach.** Two good answers. Treat each row as a sorted list and run the
  [k-way merge](#k-way-merge), popping `k` times. Or **binary search on the value**:
  guess a value `mid`, count how many entries are `≤ mid` by walking a staircase from
  one corner in `O(n)`, and narrow the range. The second wins when `k` is large,
  because its cost depends on the value range rather than on `k`.
- **Complexity.** `O(k log n)` for the heap, `O(n log R)` for the binary search over a
  value range `R`.

#### [632 · Smallest Range Covering Elements from K Lists](https://leetcode.com/problems/smallest-range-covering-elements-from-k-lists/) — Hard

- **What it asks.** Given `k` sorted lists, find the smallest value range `[a, b]`
  that contains at least one element from every list.
- **Signal.** "A window that must touch all `k` sources at once."
- **Approach.** A valid range must span the current front of every list, so hold
  exactly one element per list in a min-heap and separately track the maximum among
  them. The heap root is the range's low end and that tracked maximum is its high end.
  Advancing the *smallest* element is the only move that can shrink the range — moving
  any other would leave the low end unchanged while raising the high end.
- **Complexity.** `O(N log k)` time, `O(k)` space.

#### [502 · IPO](https://leetcode.com/problems/ipo/) — Hard

- **What it asks.** Given project profits, their required capital, a starting capital
  and a limit of `k` projects, return the maximum capital achievable.
- **Signal.** Two competing dimensions — capital *unlocks* projects, profit *chooses*
  between them.
- **Approach.** Sort projects by required capital ascending and sweep: everything now
  affordable is pushed into a max-heap keyed by profit, and you take the heap's root.
  Taking the largest affordable profit is safe because capital only ever increases, so
  a project affordable now stays affordable later — a bigger profit can never close a
  door that a smaller one would have kept open. Re-admit newly unlocked projects after
  each pick.
- **Complexity.** `O(n log n)` time, `O(n)` space.

#### [1834 · Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) — Medium

- **What it asks.** Given tasks with an enqueue time and a processing duration, and a
  CPU that runs one task at a time, return the order in which the tasks are processed.
  Shortest available task wins; ties go to the smaller index.
- **Signal.** "Pick the shortest job that has already arrived" — availability changes
  as the clock moves.
- **Approach.** Sort by enqueue time so you can release tasks in arrival order, then
  keep a min-heap by `(duration, index)` of everything released but not yet run. The
  index inside the comparator settles ties without extra code. If the heap empties,
  jump the clock forward to the next enqueue time rather than stepping one unit at a
  time — the idle gap can be enormous.
- **Complexity.** `O(n log n)` time, `O(n)` space.

#### [1642 · Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) — Medium

- **What it asks.** Given building heights, a supply of bricks and a number of
  ladders, return the furthest index reachable. Going up costs either the height
  difference in bricks or one ladder; going down is free.
- **Signal.** "A scarce, unlimited-size resource versus a cheap, measured one."
- **Approach.** A ladder should always be spent on a *large* climb, but you cannot
  know which climbs are largest until you have seen them. So be optimistic: use a
  ladder on every climb, and keep the climbs you covered with ladders in a min-heap.
  Once you have used more ladders than you own, the heap's root is the smallest
  ladder-covered climb — demote exactly that one to bricks. This is a retroactive
  greedy: the heap lets you undo the cheapest past decision instead of guessing.
- **Complexity.** `O(n log k)` time, `O(k)` space for `k` ladders.

#### [480 · Sliding Window Median](https://leetcode.com/problems/sliding-window-median/) — Hard

- **What it asks.** Given an array and a window size `k`, return the median of every
  window as it slides one position at a time.
- **Signal.** "Running median" **plus** elements that must *leave*.
- **Approach.** Start from the [two-heap median](#two-heaps-for-a-running-median), then
  solve the removal problem that heaps cannot: use lazy deletion with a
  `HashMap<value, pendingRemovals>` plus a corrected size count, or swap the heaps for
  two `TreeSet<Pair<value, index>>` sets, or two `TreeMap<value, count>` multisets.
- **Watch out.** A plain `TreeSet<Int>` is wrong — duplicate window values would
  collapse into a single entry. Pairing each value with its index keeps them distinct.
- **Complexity.** `O(n log k)` time, `O(k)` space.

#### [295 · Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) ⭐ — Hard

- **What it asks.** Support `addNum` on a stream and `findMedian` after any number of
  insertions.
- **Signal.** "Median so far" on an online stream.
- **Approach.** Two balanced heaps straddling the middle — worked in full
  [above](#-worked-3-find-median-from-data-stream--lc-295-).
- **Complexity.** `O(log n)` per add, `O(1)` per query.

#### [743 · Network Delay Time](https://leetcode.com/problems/network-delay-time/) — Medium

- **What it asks.** Given a directed weighted graph and a source node, return the time
  for a signal to reach *every* node, or `-1` if some node is unreachable.
- **Signal.** "Shortest time to all nodes" over **weighted** edges — breadth-first
  search counts hops, so it is the wrong tool here.
- **Approach.** This is **Dijkstra's algorithm**, and the min-heap *is* the frontier:
  it always hands you the unvisited node with the smallest known distance. Because all
  weights are non-negative, that node's distance can never improve later, so it can be
  finalised on the spot. The answer is the maximum of the final distances. Use the
  [lazy-deletion idiom](#the-kotlinjvm-priorityqueue-api) — skip a popped entry whose
  distance no longer matches the best known — since `PriorityQueue` has no decrease-key.
- **Complexity.** `O(E log V)` time. See [chapter 14](14-graphs-advanced.md).

#### [218 · The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) — Hard

- **What it asks.** Given rectangular buildings, return the outline's key points.
- **Signal.** "Silhouette of overlapping rectangles."
- **Approach.** Event sweep plus a max-heap with lazy deletion — worked in full
  [above](#the-skyline-problem).
- **Complexity.** `O(n log n)` time, `O(n)` space.

#### [23 · Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) ⭐ — Hard

- **What it asks.** Merge `k` sorted linked lists into one sorted list.
- **Signal.** "Merge k sorted sequences."
- **Approach.** A min-heap of the `k` current heads — worked in full
  [above](#-worked-4-merge-k-sorted-lists--lc-23-).
- **Complexity.** `O(N log k)` time, `O(k)` space.

**⭐ Must-do core:** 215, 347, 295, 23, 253; then 1046, 973, 767, 621, 378 (with worked
218 rounding out the sweep-line + heap pattern). Together they cover all five heap
shapes: top-K, two-heaps, k-way merge, greedy scheduling, and the sweep.

---

## 📚 References & further reading

**Deep dives**
- [Binary heap (Wikipedia)](https://en.wikipedia.org/wiki/Binary_heap) — the array layout, sift-up/down, and O(n) build-heap.
- [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue) — the **abstract data type (ADT)**, i.e. the operations without a fixed implementation, and its heap / BST / bucket realisations.
- [Heapsort (Wikipedia)](https://en.wikipedia.org/wiki/Heapsort) — in-place sorting built on the same sift primitives.
- [Sedgewick · Priority queues](https://algs4.cs.princeton.edu/24pq/) — binary-heap code, the indexed priority queue (an index-map heap with real `decreaseKey`), and the heapify proof.

**Visualise it**
- [VisuAlgo · Heap](https://visualgo.net/en/heap) — insert / extract plus linear-time build-heap.
- [USFCA · Heap](https://www.cs.usfca.edu/~galles/visualization/Heap.html) — single-step sift operations.

**Kotlin/JVM docs**
- [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) — the only JVM heap; min-heap by default, `reverseOrder()` for max.

**Practice**
- [NeetCode · Heap / Priority Queue](https://neetcode.io/practice) — top-K, merge-K, and two-heap median patterns.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | [AlgoMonster #23](https://algo.monster/liteproblems/23) | Hard | ⭐ 🧩 Worked — k-way merge with a min-heap of list heads |
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | [AlgoMonster #215](https://algo.monster/liteproblems/215) | Medium | ⭐ 🧩 Worked — size-`k` min-heap vs quickselect |
| 218 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | [AlgoMonster #218](https://algo.monster/liteproblems/218) | Hard | 🧩 Worked — edge-event sweep + max-heap with lazy deletion |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🔒 | [AlgoMonster #253](https://algo.monster/liteproblems/253) | Medium | ⭐ 🧩 Worked — sort by start + min-heap of room end times |
| 295 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | [AlgoMonster #295](https://algo.monster/liteproblems/295) | Hard | ⭐ 🧩 Worked — balanced lower max-heap + upper min-heap |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | ⭐ 🧩 Worked — frequency map + size-`k` min-heap (or bucket sort) |
| 373 | [Find K Pairs with Smallest Sums](https://leetcode.com/problems/find-k-pairs-with-smallest-sums/) | [AlgoMonster #373](https://algo.monster/liteproblems/373) | Medium | Drill card — implicit sorted matrix k-way frontier |
| 378 | [Kth Smallest Element in a Sorted Matrix](https://leetcode.com/problems/kth-smallest-element-in-a-sorted-matrix/) | [AlgoMonster #378](https://algo.monster/liteproblems/378) | Medium | ⭐ Drill + template — 2-D row k-way merge vs value binary search |
| 451 | [Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) | [AlgoMonster #451](https://algo.monster/liteproblems/451) | Medium | Drill card — max-heap by frequency (or frequency buckets) |
| 480 | [Sliding Window Median](https://leetcode.com/problems/sliding-window-median/) | [AlgoMonster #480](https://algo.monster/liteproblems/480) | Hard | Drill + variant — two heaps + lazy deletion (or two `TreeSet`s) |
| 502 | [IPO](https://leetcode.com/problems/ipo/) | [AlgoMonster #502](https://algo.monster/liteproblems/502) | Hard | Drill card — sort by required capital + max-heap by profit |
| 621 | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | [AlgoMonster #621](https://algo.monster/liteproblems/621) | Medium | ⭐ Drill card — max-heap cooldown cycle simulation / math bound |
| 632 | [Smallest Range Covering Elements from K Lists](https://leetcode.com/problems/smallest-range-covering-elements-from-k-lists/) | [AlgoMonster #632](https://algo.monster/liteproblems/632) | Hard | Drill card — k-way min-heap frontier + tracked running max |
| 692 | [Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) | [AlgoMonster #692](https://algo.monster/liteproblems/692) | Medium | Drill card — size-`k` heap with reversed lexicographic tie-break |
| 703 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | [AlgoMonster #703](https://algo.monster/liteproblems/703) | Easy | Drill card — persistent size-`k` min-heap across `add` calls |
| 743 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | [AlgoMonster #743](https://algo.monster/liteproblems/743) | Medium | Drill card — Dijkstra min-heap frontier with lazy deletion |
| 767 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | [AlgoMonster #767](https://algo.monster/liteproblems/767) | Medium | ⭐ Drill card — greedily interleave top two character frequencies |
| 973 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | [AlgoMonster #973](https://algo.monster/liteproblems/973) | Medium | ⭐ Drill card — size-`k` max-heap ordered by `x² + y²` |
| 1046 | [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | [AlgoMonster #1046](https://algo.monster/liteproblems/1046) | Easy | ⭐ Drill card — max-heap repeated two-heaviest smash |
| 1167 | [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) 🔒 | [AlgoMonster #1167](https://algo.monster/liteproblems/1167) | Medium | Drill card — Huffman-style min-heap merging of two shortest |
| 1337 | [The K Weakest Rows in a Matrix](https://leetcode.com/problems/the-k-weakest-rows-in-a-matrix/) | [AlgoMonster #1337](https://algo.monster/liteproblems/1337) | Easy | Drill card — binary-search soldier count + `(strength, row)` heap |
| 1642 | [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | [AlgoMonster #1642](https://algo.monster/liteproblems/1642) | Medium | Drill card — retroactive greedy min-heap of ladder climbs |
| 1834 | [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | [AlgoMonster #1834](https://algo.monster/liteproblems/1834) | Medium | Drill card — sort by arrival + `(duration, index)` min-heap |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [11 · Trees & BST](11-trees-and-bst.md) | [README](README.md) | [13 · Graphs — Fundamentals](13-graphs-fundamentals.md) |

