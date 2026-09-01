# 12 · Heaps & Priority Queues

> **A heap is the data structure for "give me the best one, repeatedly."** It keeps
> the minimum (or maximum) reachable in `O(1)` and re-settles in `O(log n)` after each
> take — without ever fully sorting. This chapter is the mechanism (an array pretending
> to be a tree), the JVM API and its sharp edges, and the five problem shapes —
> top-K, two-heaps, k-way merge, greedy scheduling, and the skyline sweep — that heaps
> own in interviews.

**In this chapter:**
[The implicit-array heap](#the-implicit-array-heap) ·
[Sift-up and sift-down](#sift-up-and-sift-down) ·
[Heapify in linear time](#heapify-in-linear-time) ·
[The Kotlin/JVM PriorityQueue API](#the-kotlinjvm-priorityqueue-api) ·
[Top-K selection](#top-k-selection) ·
[Two heaps for a running median](#two-heaps-for-a-running-median) ·
[k-way merge](#k-way-merge) ·
[Scheduling and greedy with heaps](#scheduling-and-greedy-with-heaps) ·
[The skyline problem](#the-skyline-problem) ·
[When not to reach for a heap](#-when-not-to-reach-for-a-heap) ·
[Problem set](#-problem-set--heaps-and-priority-queues)

---

## The implicit-array heap

A **binary heap** is a **complete binary tree** (every level full except the last,
which fills left to right) obeying the **heap property**:

> **Min-heap property:** every node's key is `≤` both of its children's keys.
> (Max-heap: `≥`.) Therefore the **minimum sits at the root**, always.

The magic is that a complete tree has **no gaps**, so you can store it in a plain
array with *no pointers at all* — the parent/child relationships become **index
arithmetic**:

```mermaid
graph TD
    subgraph "tree view"
        A["1 (idx 0)"] --> B["3 (idx 1)"]
        A --> C["6 (idx 2)"]
        B --> D["5 (idx 3)"]
        B --> E["9 (idx 4)"]
        C --> F["8 (idx 5)"]
    end
```

*Stored as:* `[1, 3, 6, 5, 9, 8]` — index 0 is the root, and:

| From node at index `i` | Formula |
|------------------------|---------|
| **Parent** | `(i - 1) / 2` (integer division) |
| **Left child** | `2 * i + 1` |
| **Right child** | `2 * i + 2` |

### 🧠 Why an array beats pointers here

A general BST needs `left`/`right` pointers because it has *holes* — a node might
have a left child but no right. A heap is **complete by construction**, so the
children of index `i` are *guaranteed* to be at `2i+1` and `2i+2` with nothing
missing in between. That buys you three things a pointer tree can't:

- **Zero pointer overhead** — no per-node object header, no `left`/`right` fields.
  An `IntArray` of `n` heap entries is just `n` ints.
- **Cache locality** — parent and children are near each other in one contiguous
  block, so sift operations stride through memory the CPU has already prefetched. A
  pointer tree scatters nodes across the heap (the memory kind) and thrashes cache.
- **Trivial "last node"** — the last leaf is simply `a[size - 1]`, which is exactly
  what insert and extract need. In a pointer tree, *finding* the last position of a
  complete tree is itself annoying.

The heap property is **weaker than sorting** — siblings are unordered, and the array
is *not* sorted. That weakness is the point: maintaining the full sort costs
`O(n log n)`; maintaining only "root is the min" costs `O(log n)` per update.

### 🎯 Decode the question before choosing a priority structure

| Prompt shape | Input representation | Expected return | Constraints / guarantees to extract | Clue | Target complexity | Data structure / traversal that follows |
|--------------|----------------------|-----------------|-------------------------------------|------|-------------------|-----------------------------------------|
| kth largest / smallest, top k | array or stream + `k` | one rank or `k` values | streaming? mutate input? need sorted output? `k << n`? | retain only the best boundary | `O(n log k)`, `O(k)` space | size-`k` heap; quickselect for one in-memory rank |
| running median | online `add` + query calls | median after any prefix | duplicates? even-count definition? deletion/window? | need both middle boundaries | `O(log n)` add, `O(1)` query | max-heap lower half + min-heap upper half |
| merge sorted sources | `k` lists/arrays/iterators | one globally sorted stream | total `N`; sources individually sorted | next answer is among current fronts | `O(N log k)` | min-heap containing one frontier per source |
| rooms / machines / jobs | intervals or tasks | minimum resources or schedule | can endpoints touch? preemption? tie order? | repeatedly choose earliest finish / best available | usually `O(n log n)` | sort one dimension + heap the other |
| repeated combine-two-best | multiset of costs/frequencies | total cost or final item | operation is greedy and creates a new item | every step needs the current two extremes | `O(n log n)` | min- or max-heap |
| arbitrary delete / floor / range | dynamic keyed values | lookup, neighbour, or ordered range | duplicates? frequent removals by value? | need more than the root extreme | `O(log n)` per update/query | `TreeMap` multiset, not a plain heap |

---

## Sift-up and sift-down

Two primitives repair the heap property after a local violation. Everything else —
insert, extract, heapify — is built from them.

- **sift-up** (a.k.a. *bubble-up* / *swim*): a node is **smaller than its parent**
  (violates min-heap upward). Swap it up until it fits. Used after **insert**.
- **sift-down** (a.k.a. *bubble-down* / *sink*): a node is **larger than a child**
  (violates downward). Swap it down toward the smaller child until it fits. Used
  after **extract-min**.

```mermaid
flowchart LR
    subgraph "insert 2 -> sift-up"
        I1["append 2 at the end"] --> I2["2 < parent? swap up"] --> I3["repeat until parent <= 2 or root"]
    end
    subgraph "extract-min -> sift-down"
        E1["swap root with last, drop last"] --> E2["new root > a child? swap with SMALLER child"] --> E3["repeat until <= both children or leaf"]
    end
```

### 🤔 In plain English

| Operation | What happens | Cost |
|-----------|--------------|------|
| **peek** | Read `a[0]`. | `O(1)` |
| **insert(x)** | Append `x` at the end (keeps completeness), then **sift-up**. | `O(log n)` |
| **extract-min** | Save `a[0]`; move the last element to the root; shrink; **sift-down**. | `O(log n)` |

A complete heap of `n` nodes has height `⌊log₂ n⌋`, and sift moves cross **at most
one level per step**, so both insert and extract are `O(log n)`.

### Concrete array-state walkthroughs

**Sift-up after inserting `1`.** Start with the valid min-heap
`[2,5,4,9,7,8]`; append at the end first so the complete-tree shape stays valid.

| Step | Index / parent | Comparison | Array state |
|------|----------------|------------|-------------|
| append | `i=6`, parent `2` | `1 < 4` | `[2,5,4,9,7,8,1]` |
| swap | `i=2`, parent `0` | `1 < 2` | `[2,5,1,9,7,8,4]` |
| swap | `i=0` | reached root | `[1,5,2,9,7,8,4]` |

Only the new node can violate the upward parent chain; every untouched subtree
remains a heap. That is why following one parent path is enough.

**Sift-down after extracting `1`.** Start with `[1,3,4,8,6,7,5]`; move the last
value `5` to the root after removing the minimum.

| Step | Index / children | Choice | Array state |
|------|------------------|--------|-------------|
| replace root | `i=0`, children `3,4` | smaller child is 3 | `[5,3,4,8,6,7]` |
| swap | `i=1`, children `8,6` | swap 5 with 3 | `[3,5,4,8,6,7]` |
| stop | `i=1` | `5 <= 8` and `5 <= 6` | `[3,5,4,8,6,7]` |

Only the replacement root can violate a downward path. Always compare **both**
children and swap with the smaller one; swapping with 4 here would leave `3` below
`4` and the heap would still be broken.

Here is a complete, correct min-heap over `Int` built from the two primitives:

```kotlin
class IntMinHeap {
    private val a = ArrayList<Int>()
    val size: Int get() = a.size
    fun isEmpty() = a.isEmpty()
    fun peek(): Int = a[0]                                  // O(1)

    fun push(x: Int) {                                      // O(log n)
        a.add(x)                                            // append keeps completeness
        siftUp(a.size - 1)
    }

    fun pop(): Int {                                        // O(log n)
        val top = a[0]
        val last = a.removeAt(a.size - 1)                  // remove the real last slot
        if (a.isNotEmpty()) { a[0] = last; siftDown(0) }   // move it to root, sink it
        return top
    }

    private fun siftUp(start: Int) {
        var i = start
        while (i > 0) {
            val parent = (i - 1) / 2
            if (a[parent] <= a[i]) break                    // parent already smaller → done
            swap(parent, i); i = parent
        }
    }

    private fun siftDown(start: Int) {
        var i = start; val n = a.size
        while (true) {
            val l = 2 * i + 1; val r = 2 * i + 2
            var smallest = i
            if (l < n && a[l] < a[smallest]) smallest = l   // compare with children
            if (r < n && a[r] < a[smallest]) smallest = r
            if (smallest == i) break                        // fits → done
            swap(i, smallest); i = smallest                 // sink toward smaller child
        }
    }

    private fun swap(i: Int, j: Int) { val t = a[i]; a[i] = a[j]; a[j] = t }
}
```

- **🐛 Bugs & edge cases:** in `siftDown` you must swap with the **smaller** child, not
  just any out-of-order child, or you re-break the property. In `pop`, when the heap
  had exactly one element, the removed last *is* the root — guard with `isNotEmpty()`
  before writing `a[0]`. `peek()` and `pop()` also require a non-empty heap; decide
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

The algorithm: put all `n` elements in the array as-is, then **sift-down every
internal node**, from the last one up to the root. Leaves (the bottom half of the
array) are already valid one-node heaps, so you start at index `n/2 − 1`.

```kotlin
fun buildHeap(a: IntArray) {
    for (i in a.size / 2 - 1 downTo 0) siftDown(a, i, a.size)   // last internal node → root
}

private fun siftDown(a: IntArray, start: Int, n: Int) {
    var i = start
    while (true) {
        val l = 2 * i + 1; val r = 2 * i + 2
        var smallest = i
        if (l < n && a[l] < a[smallest]) smallest = l
        if (r < n && a[r] < a[smallest]) smallest = r
        if (smallest == i) break
        val t = a[i]; a[i] = a[smallest]; a[smallest] = t
        i = smallest
    }
}
```

### Bottom-up heapify walkthrough

Heapify `[9,4,7,1,0,3,2]`. The last internal node is
`n/2 - 1 = 2`; indices `3..6` are leaves and already valid one-node heaps.

| Start index | Local action | Array after that subtree is repaired |
|-------------|--------------|--------------------------------------|
| `i=2` (value 7; children 3,2) | swap with 2 | `[9,4,2,1,0,3,7]` |
| `i=1` (value 4; children 1,0) | swap with 0 | `[9,0,2,1,4,3,7]` |
| `i=0` (value 9; children 0,2) | swap with 0, then with 1 | `[0,1,2,9,4,3,7]` |

The invariant moves upward: before processing index `i`, both child subtrees are
already heaps; `siftDown(i)` makes the subtree rooted at `i` a heap too. When
`i=0` finishes, the whole array is a heap. **Do not sift-up every element and call
that heapify**—it works, but costs `O(n log n)` instead of `O(n)`.

### 🧠 Why it works — the summation

The insight: **most nodes are near the bottom, where sift-down is cheap.** A node at
**height `h`** (leaves are height 0) does `O(h)` work. The number of nodes at that
height is `O(n / 2^(h+1))`; this asymptotic bound safely absorbs the final partial
level and integer rounding. Summing the work:

```
Total  =  Σ (nodes at height h) · O(h)
       =  Σ_{h=0}^{log n} O(n / 2^(h+1)) · O(h)
       =  O(n) · Σ_{h=0}^{∞} h / 2^(h+1)
```

The tail sum `Σ_{h≥0} h / 2^(h+1)` **converges to 1**. Therefore:

```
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

---

## The Kotlin/JVM PriorityQueue API

Kotlin has no stdlib heap; you use **`java.util.PriorityQueue`**. It is a binary
**min-heap by default** (natural ordering). Know its API *and its three sharp edges*
— they are frequent follow-up questions.

```kotlin
import java.util.PriorityQueue

val minHeap = PriorityQueue<Int>()                        // min-heap (natural order)
val maxHeap = PriorityQueue<Int>(reverseOrder())          // max-heap
val maxHeap2 = PriorityQueue<Int>(compareByDescending { it })   // same thing

minHeap.offer(5); minHeap.offer(1); minHeap.offer(3)      // add: O(log n)
minHeap.peek()                                            // 1, without removing: O(1)
minHeap.poll()                                            // 1, and removes it: O(log n)

// Comparator heaps — the interview workhorse:
val byFreq  = PriorityQueue<Int>(compareBy { freq[it] })            // by a derived key
val pairs   = PriorityQueue<IntArray>(compareBy { it[0] })          // by first field
val byTwo   = PriorityQueue<IntArray>(compareBy({ it[0] }, { it[1] }))  // tie-break
val heapOfN = PriorityQueue<Node>(compareByDescending { it.cost })     // custom object
```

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
// Lazy-deletion skeleton (used for decrease-key-free Dijkstra):
data class State(val node: Int, val distance: Long)

val dist = LongArray(adj.size) { Long.MAX_VALUE }
val pq = PriorityQueue<State>(compareBy { it.distance })
dist[src] = 0L
pq.offer(State(src, 0L))
while (pq.isNotEmpty()) {
    val (u, d) = pq.poll()
    if (d != dist[u]) continue                           // stale entry, skip it
    for ((v, w) in adj[u]) {
        val nextDistance = d + w.toLong()                // keep the addition in Long
        if (nextDistance < dist[v]) {
            dist[v] = nextDistance
            pq.offer(State(v, nextDistance))             // fresh, better entry
        }
    }
}
```

### When to use `TreeSet`/`TreeMap` instead

If you need ordered access **and** deletion/lookup by key, a **balanced BST** wins.
`java.util.TreeSet`/`TreeMap` give `O(log n)` `add`, `remove`, `contains`, plus
`first`/`last`/`floor`/`ceiling`/`higher`/`lower` and range views — capabilities a
heap simply lacks. A `TreeMap<value, count>` acts as a **multiset** when you need
duplicates (a `TreeSet` can't hold them). See
[when not to reach for a heap](#-when-not-to-reach-for-a-heap).

---

## Top-K selection

"Find the k largest / smallest / most frequent" is the single most common heap cue.
The key realisation: a **size-`k` min-heap** yields the **k largest** elements.

### 🧠 Why a size-k min-heap gives the k largest

Keep a min-heap capped at `k`. Push each element; if the heap exceeds `k`, **poll the
minimum**. The invariant: *the heap always holds the `k` largest elements seen so far,
and its root is the smallest of those `k` — i.e. the current kth-largest.* Any new
element bigger than the root belongs in the top-k, so it displaces the root; anything
smaller than the root can never be in the top-k and is discarded. After one pass, the
root **is** the kth largest.

```kotlin
fun findKthLargest(nums: IntArray, k: Int): Int {
    val heap = PriorityQueue<Int>()                       // min-heap of size ≤ k
    for (x in nums) {
        heap.offer(x)
        if (heap.size > k) heap.poll()                    // evict the smallest
    }
    return heap.peek()                                    // smallest of the k largest
}
```

- **⏱️ Complexity:** `O(n log k)` time, `O(k)` space. **Space is the win** — you never
  hold more than `k` elements, so this streams over data far larger than memory.

### Heap vs quickselect vs sort — the streaming axis

| Approach | Time | Space | Streaming? | Dynamic delete / order queries? | Reach for it when |
|----------|------|-------|-----------|---------------------------------|-------------------|
| **Sort, take k** | `O(n log n)` | `O(1)`–`O(n)` | ❌ needs all data | no updates after sorting | `n` small, or you need everything sorted anyway |
| **Size-k heap** | `O(n log k)` | `O(k)` | ✅ **yes** | root only; arbitrary remove is `O(k)` | huge/streaming `n`, small `k`, repeated extreme access |
| **Quickselect** | `O(n)` avg, `O(n²)` worst | `O(1)` extra | ❌ needs full array, mutates it | no | one-shot rank in an in-memory array; output need not be sorted |
| **`TreeMap` multiset** | `O(n log k)` if capped | `O(k)` | ✅ | **yes**: remove, floor, ceiling, min/max | sliding windows or keyed deletion/order queries |
| **Bucket / counting** | `O(n+R)` | `O(R)` | usually ❌ | direct counts only | bounded value/frequency range `R` |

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
    H0["{}"] -->|"3"| H1["{3}"]
    H1 -->|"2"| H2["{2,3}"]
    H2 -->|"1; evict 1"| H3["{2,3}"]
    H3 -->|"5; evict 2"| H4["{3,5}"]
    H4 -->|"6; evict 3"| H5["{5,6}"]
    H5 -->|"4; evict 4"| H6["{5,6}; root 5"]
```

**Top K Frequent Elements** (LC 347) combines a hashmap with the size-k heap:

```kotlin
fun topKFrequent(nums: IntArray, k: Int): IntArray {
    val freq = HashMap<Int, Int>()
    for (x in nums) freq[x] = (freq[x] ?: 0) + 1
    val heap = PriorityQueue<Int>(compareBy { freq.getValue(it) })   // min-heap by frequency
    for (key in freq.keys) {
        heap.offer(key)
        if (heap.size > k) heap.poll()                    // evict the least frequent
    }
    return IntArray(k) { heap.poll() }
}
```

Bucket sort solves this in `O(n)` (index buckets by frequency `0..n`) — mention it as
the optimal follow-up when `k` is large.

---

## Two heaps for a running median

**Find Median from Data Stream** (LC 295): numbers arrive one at a time; after each,
report the median in `O(1)`. Re-sorting is `O(n log n)` per query — far too slow.

### 🧠 Why two heaps work — the balance invariant

Split the numbers into a **lower half** and an **upper half**. Store the lower half in
a **max-heap** (so its top is the *largest of the small numbers*) and the upper half
in a **min-heap** (its top is the *smallest of the big numbers*). Keep the invariant:

> `lo` and `hi` differ in size by **at most one**, and **every element of `lo` ≤ every
> element of `hi`**.

Then the two heap tops straddle the median: if the halves are equal size the median
is their **average**; if `lo` has one extra, the median is **`lo.peek()`**. Insertion
is `O(log n)` (one push + at most one rebalancing move); the median read is `O(1)`.

```mermaid
flowchart LR
    subgraph "lower half: MAX-heap"
        L["... 3, 5, 7  (top = 7)"]
    end
    subgraph "upper half: MIN-heap"
        H["8, 10, 12 ...  (top = 8)"]
    end
    L -->|"top 7"| M["median between 7 and 8"]
    H -->|"top 8"| M
```

The **"funnel then rebalance"** idiom keeps both invariants with no manual comparison
against the two tops:

```kotlin
class MedianFinder {
    private val lo = PriorityQueue<Int>(reverseOrder())   // max-heap, lower half
    private val hi = PriorityQueue<Int>()                 // min-heap, upper half

    fun addNum(num: Int) {
        lo.offer(num)
        hi.offer(lo.poll())                               // funnel largest-of-low into high
        if (hi.size > lo.size) lo.offer(hi.poll())        // rebalance: lo holds the extra
    }

    fun findMedian(): Double =
        if (lo.size > hi.size) lo.peek().toDouble()       // odd count → lo's top
        else (lo.peek().toDouble() + hi.peek().toDouble()) / 2.0 // avoid Int overflow
}
```

- **⏱️ Complexity:** `addNum` `O(log n)`, `findMedian` `O(1)`, space `O(n)`.
- **The "funnel then rebalance" trick** guarantees the *ordering* invariant for free:
  by always routing the new number through `lo` and then moving `lo`'s max into `hi`,
  you never have to compare `num` against both tops manually.

### The sliding-window-median complication (LC 480)

If the median is over a **sliding window**, elements must **leave** the heaps as the
window advances — and heaps have no efficient arbitrary delete (edge #1 above). Two
fixes: **lazy deletion** (a `HashMap<value, pendingRemovals>`, purge stale tops before
reading) with a running size correction; **two `TreeSet<Pair<value,index>>`**
structures, where the unique index preserves duplicate values; or two
`TreeMap<value,count>` multisets. The ordered-set/map variants support `O(log k)`
removal directly. A plain `TreeSet<Int>` is wrong because equal window values would
collapse into one entry. This is a genuinely harder problem — flag the deletion
issue explicitly in an interview.

---

## k-way merge

Merging `k` already-sorted sequences is a heap's home turf: a **size-`k` min-heap**
holds the current front of each sequence, so the global next-smallest is always the
heap's root.

### 🧠 Why it works

Each sorted list is exhausted in order, so at any moment the overall smallest unmerged
element is the smallest among the `k` list-fronts. A min-heap of those `k` fronts
gives that in `O(log k)`; after popping one, you push the **next** element from the
*same* list. Every element is pushed and popped exactly once → `O(N log k)` where `N`
is the total element count.

```mermaid
flowchart LR
    A["list A: 1 -> 4 -> 7"] --> H
    B["list B: 2 -> 5 -> 8"] --> H
    C["list C: 3 -> 6 -> 9"] --> H
    H["min-heap of the k fronts"] --> O["poll smallest, push its successor"]
```

**Merge k Sorted Lists** (LC 23):

```kotlin
class ListNode(var `val`: Int) { var next: ListNode? = null }

fun mergeKLists(lists: Array<ListNode?>): ListNode? {
    val heap = PriorityQueue<ListNode>(compareBy { it.`val` })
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
fun kthSmallest(matrix: Array<IntArray>, k: Int): Int {
    val n = matrix.size
    val heap = PriorityQueue<IntArray>(compareBy { it[0] })  // (value, row, col)
    for (r in 0 until minOf(n, k)) heap.offer(intArrayOf(matrix[r][0], r, 0))
    var result = 0
    repeat(k) {
        val cell = heap.poll()
        result = cell[0]
        val r = cell[1]; val c = cell[2]
        if (c + 1 < n) heap.offer(intArrayOf(matrix[r][c + 1], r, c + 1))  // step right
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

---

## Scheduling and greedy with heaps

A heap turns many greedy strategies into clean code: *"always process the most urgent
/ most frequent / cheapest thing next"* is exactly a `poll`.

**Meeting Rooms II** (LC 253) — minimum rooms to host all meetings. Sort by start;
keep a **min-heap of room-availability times** (one entry per room allocated so far).
For each meeting, if the earliest available room is free by its start, remove that
old end time and reuse the room; otherwise allocate a new room. Then insert this
meeting's end. The heap size is the number of rooms allocated, which only grows when
all existing rooms are busy, so it equals the peak concurrency.

```kotlin
fun minMeetingRooms(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[0] }                            // by start time
    val ends = PriorityQueue<Int>()                       // one latest end per allocated room
    for (iv in intervals) {
        if (ends.isNotEmpty() && ends.peek() <= iv[0]) ends.poll()   // a room freed up
        ends.offer(iv[1])                                 // occupy a room until iv end
    }
    return ends.size                                      // rooms held at peak
}
```

More greedy-heap classics:

| Problem | LC | Heap does | Insight |
|---------|----|-----------|---------|
| [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | 621 | Max-heap of remaining counts | Or the closed-form `max(n+1)*(maxCount-1) + ties`. |
| [Reorganize String](https://leetcode.com/problems/reorganize-string/) | 767 | Max-heap by frequency | Repeatedly place the two most-frequent chars; feasible iff `maxFreq ≤ ⌈n/2⌉`. |
| [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | 1167 | Min-heap of lengths | Always fuse the two shortest (Huffman-style). |
| **IPO** | 502 | Sort by capital + max-heap by profit | Unlock affordable projects, take the most profitable. |
| [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | 1834 | Min-heap by (duration, index) | Advance time; among available tasks pick the shortest. |
| [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | 743 | Min-heap by distance | This **is** [Dijkstra](14-graphs-advanced.md) — a bridge to weighted graphs. |
| [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | 1642 | Min-heap of climbs | Spend ladders on the biggest gaps; bricks on the rest. |

> 💡 The recurring pattern: **sort to fix one dimension, heap to greedily pick along
> the other.** IPO sorts by capital and heaps by profit; Meeting Rooms II sorts by
> start and heaps by end. Spotting "two competing dimensions" is the trigger.

---

## The skyline problem

**The Skyline Problem** (LC 218) is the hard capstone: given rectangular buildings
`[left, right, height]`, output the outline as "key points" where the visible height
changes. It fuses an **event sweep** with a **max-heap plus lazy deletion**.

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
    S["sort events by x, tie-break by height field"] --> P["for each event"]
    P --> A{"start? height < 0"}
    A -->|yes| B["heap.offer(-height)"]
    A -->|no| C["toRemove[height]++"]
    B --> D["purge stale tops while top is marked"]
    C --> D
    D --> E{"heap max != prev max?"}
    E -->|yes| F["emit [x, curMax]; prev = curMax"]
    E -->|no| P
```

```kotlin
fun getSkyline(buildings: Array<IntArray>): List<List<Int>> {
    val events = ArrayList<IntArray>()
    for (b in buildings) {
        events.add(intArrayOf(b[0], -b[2]))               // start: negative height
        events.add(intArrayOf(b[1], b[2]))                // end:   positive height
    }
    events.sortWith(compareBy({ it[0] }, { it[1] }))      // x asc, then height field asc

    val res = ArrayList<List<Int>>()
    val heap = PriorityQueue<Int>(reverseOrder())         // max-heap of active heights
    heap.offer(0)                                         // ground level
    val toRemove = HashMap<Int, Int>()                    // lazy-deletion counts
    var prevMax = 0

    for (e in events) {
        val x = e[0]; val h = e[1]
        if (h < 0) heap.offer(-h)                         // a building starts
        else toRemove[h] = (toRemove[h] ?: 0) + 1         // mark a building's end
        while (heap.isNotEmpty() && (toRemove[heap.peek()] ?: 0) > 0) {
            toRemove[heap.peek()] = toRemove[heap.peek()]!! - 1
            heap.poll()                                   // discard an ended building
        }
        val curMax = heap.peek()
        if (curMax != prevMax) {                          // height changed → key point
            res.add(listOf(x, curMax))
            prevMax = curMax
        }
    }
    return res
}
```

- **⏱️ Complexity:** `O(n log n)` — sorting dominates; each building is offered and
  lazily removed once. Space `O(n)`.
- **Why lazy deletion is safe:** a marked height only matters when it reaches the
  **top** of the heap; we purge it exactly then, so it never pollutes a `curMax`
  reading. Buried marked heights sit harmlessly until they surface.

### Beginner contracts for the named heap algorithms

| Algorithm | What / when | Core steps and why | Tiny example | Complexity | Alternative / pitfall |
|-----------|-------------|--------------------|--------------|------------|-----------------------|
| Sift-up | Repair after append makes child smaller than parent | Compare with parent; swap upward until ordered | append 1 to `[2,5,4]` → `[1,2,4,5]` after full path | `O(log n)` | Used for insert, not bulk build; stop as soon as parent fits |
| Sift-down | Repair after root replacement or a key increases | Compare both children; swap with the better child | `[5,3,4]` → `[3,5,4]` | `O(log n)` | Choosing the wrong child can preserve a violation |
| Bottom-up heapify | Turn one unsorted array into a heap | Sift down internal nodes from `n/2-1` to 0; children are ready first | `[9,4,7,1,0,3,2]` → `[0,1,2,9,4,3,7]` | `O(n)` | Repeated insertion is simpler but `O(n log n)` |
| Size-`k` top-K heap | Keep only the best `k`, including streams | Offer each item; if size is `k+1`, evict the boundary | second largest of `[3,2,5]` keeps `{3,5}` | `O(n log k)`, `O(k)` | Quickselect is faster on average for one in-memory rank; sorting gives full order |
| Two-heaps median | Query the median after each insertion | Max-heap lower half, min-heap upper half; rebalance sizes | `1,2,3` → medians `1,1.5,2` | add `O(log n)`, query `O(1)` | Sliding windows need deletion support; convert to `Double` before adding tops |
| k-way merge | Merge sorted lists/streams | Heap one current front per source; pop then advance that source | `[1,4] + [2,3]` → `[1,2,3,4]` | `O(N log k)`, `O(k)` | Balanced pairwise merge has the same time; never heap all `N` items |
| Sort + greedy heap | One field unlocks items; another chooses the next best | Sort events/tasks, offer available choices, poll the required extreme | meetings: sort starts, heap end times | usually `O(n log n)` | Define tie rules; sometimes a two-pointer sweep is simpler |
| Lazy deletion | Heap lacks fast arbitrary remove/decrease-key | Mark stale entries; discard only when they reach the root | old distance 9 skipped after best becomes 5 | each entry `O(log n)` | Must keep validity counts/versions correct; stale entries increase memory |
| Skyline sweep | Visible maximum changes only at building edges | Sort start/end events; maintain active max; emit only height changes | one building `[2,5,3]` → `[[2,3],[5,0]]` | `O(n log n)` | Shared-`x` tie order is essential; `TreeMap` multiset is a removal-friendly alternative |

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

- **Restate:** return the kth largest value (by rank, duplicates count) in an
  unsorted array.
- **Example / expected output:** `nums=[3,2,1,5,6,4]`, `k=2` → `5`.
- **Extracted contract:** `1 <= k <= nums.size`; duplicates occupy separate ranks,
  the input need not remain sorted, and the target should beat full sorting when
  `k` is small or input streams.
- **Extracted clues:** "kth largest/smallest", no requirement that the rest be sorted.
- **Brute force:** sort descending, index `k−1` → `O(n log n)`.
- **Key insight:** a **size-`k` min-heap** holds the k largest; its root is the answer,
  in `O(n log k)` time and `O(k)` space — and it *streams*.
- **Alternatives / trade-offs:** quickselect is `O(n)` average and `O(1)` extra but
  mutates an in-memory array and has quadratic worst case; sorting is simplest when
  the caller also needs global order; a max-heap of all `n` values wastes space.
- **Correctness invariant:** after processing any prefix, the heap contains exactly
  its `min(k, prefixSize)` largest values, with the smallest retained value at root.

```kotlin
fun findKthLargest(nums: IntArray, k: Int): Int {
    val heap = PriorityQueue<Int>()                       // min-heap, capped at k
    for (x in nums) {
        heap.offer(x)
        if (heap.size > k) heap.poll()
    }
    return heap.peek()
}
```

- **Code walkthrough:** offer each value, temporarily allowing `k+1`; polling removes
  the only value that cannot belong to that prefix's top `k`. After the final value,
  the root is the smallest member of the top `k`, hence rank `k` from the top.
- **Dry run** on `nums = [3, 2, 1, 5, 6, 4]`, `k = 2`:

| x | heap after offer | size > k? poll | heap (the 2 largest so far) |
|---|------------------|----------------|------------------------------|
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
fun topKFrequent(nums: IntArray, k: Int): IntArray {
    val freq = HashMap<Int, Int>()
    for (x in nums) freq[x] = (freq[x] ?: 0) + 1
    val heap = PriorityQueue<Int>(compareBy { freq.getValue(it) })   // min-heap by freq
    for (key in freq.keys) {
        heap.offer(key)
        if (heap.size > k) heap.poll()                    // drop the least frequent
    }
    return IntArray(k) { heap.poll() }
}
```

- **Code walkthrough:** first build `value → count`; then offer each distinct value
  using count as priority, evicting the least frequent whenever size becomes `k+1`;
  finally drain the retained keys. Heap drain order is irrelevant because any result
  order is accepted.
- **Dry run** on `nums = [1,1,1,2,2,3]`, `k = 2`. `freq = {1:3, 2:2, 3:1}`. Offer 1,
  offer 2 → heap `[2,1]` (min by freq, so 2 on top). Offer 3 → heap `[3,1,2]`, size 3 >
  2 → poll least frequent (3). Heap holds `{1, 2}`. Result `[2, 1]` (any order accepted).
- **Complexity:** `O(n log k)` time, `O(n)` space.
- **Follow-up (asked often):** *"Beat `O(n log k)`?"* → **bucket sort**: index buckets
  `0..n` by frequency, walk buckets high→low collecting `k` — `O(n)` time. The heap is
  the natural first answer; the bucket is the "can you do better".

### 🧩 Worked: 3. Find Median from Data Stream — LC 295 ⭐

🔗 **[LeetCode 295 · Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/)** — *Hard*

**Hard.** The two-heaps pattern in its purest form.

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
- **Correctness invariant:** `lo.size == hi.size` or `lo.size == hi.size+1`, and every
  value in `lo` is `<=` every value in `hi`; therefore their tops are the middle one
  or two values.

```kotlin
class MedianFinder {
    private val lo = PriorityQueue<Int>(reverseOrder())   // max-heap: lower half
    private val hi = PriorityQueue<Int>()                 // min-heap: upper half

    fun addNum(num: Int) {
        lo.offer(num)
        hi.offer(lo.poll())                               // route the max of lo into hi
        if (hi.size > lo.size) lo.offer(hi.poll())        // keep lo the (possibly) bigger half
    }
    fun findMedian(): Double =
        if (lo.size > hi.size) lo.peek().toDouble()
        else (lo.peek().toDouble() + hi.peek().toDouble()) / 2.0
}
```

- **Code walkthrough:** (1) insert into `lo`; (2) move `lo`'s maximum to `hi`, which
  restores cross-half ordering; (3) if `hi` became larger, move its minimum back;
  (4) read one or both boundary tops.
- **Dry run** — add `1, 2, 3`:

| add | after step 1 (lo.offer) | after step 2 (hi gets lo.max) | after rebalance | median |
|-----|-------------------------|-------------------------------|-----------------|--------|
| 1 | lo=[1] | lo=[], hi=[1] | hi>lo → lo=[1], hi=[] | 1.0 |
| 2 | lo=[2,1] | lo=[1], hi=[2] | equal | (1+2)/2 = 1.5 |
| 3 | lo=[3,1] | lo=[1], hi=[2,3] | hi>lo → lo=[2,1], hi=[3] | 2.0 |

- **Complexity:** `addNum` `O(log n)`, `findMedian` `O(1)`, space `O(n)`. **Why it
  works:** the [balance invariant](#two-heaps-for-a-running-median).
- **Variant:** *Sliding Window Median* (480) — elements must leave; use lazy deletion,
  two `TreeSet<(value,index)>` sets, or `TreeMap<value,count>` multisets so duplicates
  remain distinct.

### 🧩 Worked: 4. Merge k Sorted Lists — LC 23 ⭐

🔗 **[LeetCode 23 · Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/)** — *Hard*

**Hard.** The k-way merge template; extremely common at Amazon/Microsoft.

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
fun mergeKLists(lists: Array<ListNode?>): ListNode? {
    val heap = PriorityQueue<ListNode>(compareBy { it.`val` })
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
  *Divide-and-conquer* pairwise merging also hits `O(N log k)` with `O(1)` extra space.

### 🧩 Worked: 5. Meeting Rooms II — LC 253 ⭐

🔗 **[LeetCode 253 · Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/)** — *Medium* · 🔒 Premium

**Medium.** The archetypal "sort one dimension, heap the other".

- **Restate:** the minimum number of rooms so that no two overlapping meetings share
  one.
- **Example / expected output:** `[[0,30],[5,10],[15,20]]` → `2`.
- **Extracted contract:** intervals are half-open for reuse (`end <= nextStart`);
  input may be empty and can be reordered; output is peak simultaneous demand.
- **Extracted clues:** "minimum rooms / resources", "maximum overlap of intervals".
- **Brute force:** for each meeting count how many others overlap it → `O(n²)`.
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
fun minMeetingRooms(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[0] }
    val ends = PriorityQueue<Int>()
    for (iv in intervals) {
        if (ends.isNotEmpty() && ends.peek() <= iv[0]) ends.poll()   // free a room
        ends.offer(iv[1])
    }
    return ends.size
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
  maximum height covering that `x`; emit only when it differs from `prevMax`.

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

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| LC 1046 ⭐ | [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | Easy | "smash two heaviest repeatedly" | Max-heap; poll two, push the difference | `O(n log n)` |
| LC 703 | Kth Largest in a Stream | Easy | "kth largest as data arrives" | Size-k min-heap kept across `add` calls | `O(log k)` per add |
| LC 1337 | K Weakest Rows in a Matrix | Easy | "k smallest by a key" | Count each row, then size-k heap by `(strength, index)` | `O(mn + m log k)`; binary-count variant `O(m log n + m log k)` |
| LC 973 ⭐ | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | "k nearest" | Size-k **max**-heap by squared distance (no `sqrt`) | `O(n log k)` |
| LC 692 | [Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) | Medium | "k frequent, ties by lexicographic" | Size-k heap keeps the **worst** at root: frequency asc, word desc; reverse the drain | `O(n log k)` |
| LC 451 | [Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) | Medium | "reorder by frequency" | Count, then max-heap or bucket by count | `O(n)` |
| LC 767 ⭐ | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | Medium | "no two adjacent equal" | Max-heap by count; place, cool down the last used | `O(n log Σ)` |
| LC 621 ⭐ | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | Medium | "cooldown between same tasks" | Max-heap sim, or closed-form on `maxCount` | `O(n)` |
| LC 1167 | [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | Medium | "repeatedly combine cheapest two" | Min-heap; fuse two smallest (Huffman) | `O(n log n)` |
| LC 373 | K Pairs with Smallest Sums | Medium | "k smallest pair sums" | Heap of frontier `(i, j)`; expand neighbours | `O(k log k)` |
| LC 378 ⭐ | Kth Smallest in a Sorted Matrix | Medium | "kth smallest, sorted rows/cols" | k-way merge heap, **or** binary search on value | `O(k log n)` / `O(n log R)` |
| LC 632 | Smallest Range Covering K Lists | Hard | "range touching all k lists" | Min-heap of one-per-list; track min & running max | `O(N log k)` |
| LC 502 | IPO | Hard | "budget, pick most profitable" | Sort by capital; max-heap by profit of affordable | `O(n log n)` |
| LC 1834 | [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | Medium | "pick shortest available job" | Sort by enqueue; min-heap by `(dur, idx)`; advance time | `O(n log n)` |
| LC 1642 | [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | Medium | "spend ladders/bricks on climbs" | Min-heap of the largest climbs to reserve for ladders | `O(n log k)` |
| LC 480 | [Sliding Window Median](https://leetcode.com/problems/sliding-window-median/) | Hard | "median over a moving window" | Two heaps + lazy deletion, `(value,index)` TreeSets, or `TreeMap` multisets | `O(n log k)` |
| LC 295 ⭐ | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | Hard | "running median" | Two balanced heaps | `O(log n)` / `O(1)` |
| LC 743 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | Medium | "time for signal to reach all" | **Dijkstra** = min-heap by distance (bridge to [ch.14](14-graphs-advanced.md)) | `O(E log V)` |
| LC 218 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | Hard | "silhouette of rectangles" | Event sweep + max-heap + lazy deletion | `O(n log n)` |
| LC 23 ⭐ | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | Hard | "merge k sorted sequences" | Min-heap of the k fronts | `O(N log k)` |

---

## 📚 References & further reading

**Deep dives**
- [Binary heap (Wikipedia)](https://en.wikipedia.org/wiki/Binary_heap) — the array layout, sift-up/down, and O(n) build-heap.
- [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue) — the ADT and its heap / BST / bucket implementations.
- [Heapsort (Wikipedia)](https://en.wikipedia.org/wiki/Heapsort) — in-place sorting built on the same sift primitives.
- [Sedgewick · Priority queues](https://algs4.cs.princeton.edu/24pq/) — binary-heap code, indexed PQ, and the heapify proof.

**Visualise it**
- [VisuAlgo · Heap](https://visualgo.net/en/heap) — insert / extract plus linear-time build-heap.
- [USFCA · Heap](https://www.cs.usfca.edu/~galles/visualization/Heap.html) — single-step sift operations.

**Kotlin/JVM docs**
- [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) — the only JVM heap; min-heap by default, `reverseOrder()` for max.

**Practice**
- [NeetCode · Heap / Priority Queue](https://neetcode.io/practice) — top-K, merge-K, and two-heap median patterns.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [11 · Trees & BST](11-trees-and-bst.md) | [README](README.md) | [13 · Graphs — Fundamentals](13-graphs-fundamentals.md) |
