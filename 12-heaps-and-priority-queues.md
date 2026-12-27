# 12 · Heaps & Priority Queues

> **Always know which item is next, without keeping everything in order.** A heap gives you the smallest item at once and repairs itself in a few steps after you take it.

Jobs arrive at a server all day, each with a deadline. Whenever a worker is free, it needs the job with the nearest deadline. Two simple designs come to mind:

| | Add a job | Take the most urgent |
|---|---|---|
| Unsorted list | O(1): put it at the end | O(n): look at all of them |
| Sorted list | O(n): shift others to make room | O(1): it is at the end |

Each is fast at one operation and slow at the other. The unsorted list knows too little. The sorted list knows too *much*: it maintains the exact order of the jobs in places 500 to 900, although nobody has asked. A **heap** keeps just enough order to have the first one ready, and both operations take O(log n).

(It has nothing to do with "the heap" where a program's objects live in memory. The two share only the name.)

You need trees, in particular height and "complete tree", from [chapter 11](11-trees-and-bst.md#shapes-of-binary-trees).

**First reading:** the array layout, sift up and sift down, the PriorityQueue API, top-K, and k-way merge, with worked problems 1, 2 and 4. **Second reading:** why building is O(n), heapsort, the running median, scheduling, the skyline, and worked problems 3, 5 and 6.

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
[Decode the question](#-decode-the-question-before-choosing-a-priority-structure) ·
[When not to reach for a heap](#-when-not-to-reach-for-a-heap) ·
[Problem set](#-problem-set--heaps-and-priority-queues) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## The implicit-array heap

Think of a knockout tournament. The winner beat everyone on the way up, so you know who is best. You do not know who is fourth, because nobody played for that. A heap is a tree with the same kind of partial knowledge.

A **binary heap** is a **complete binary tree** (every row full, except perhaps the last, which is filled from the left) with one rule, the **heap property**:

> **Min-heap:** every node's key is `≤` the keys of its children. (**Max-heap:** `≥`.)

Follow any path upwards from any node and the keys never increase. So the top, the root, is the smallest of all. Nothing is said about left against right, unlike in a BST.

Because the tree is complete, it has no gaps. Number the nodes row by row from 0, and you can store them in a plain array, with no arrows at all:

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

**Where do the formulas come from?** Children appear in the same row-by-row order as their parents. Before node `index` come `index` other nodes, and each of them has two children, which are numbered before ours. Those are `2 * index` numbers, plus number 0, which is the root and nobody's child. So our first child gets `2 * index + 1` and the second the number after it. Check with index 2 in the picture: its left child is at 5. ✓ The parent formula is the
same thing backwards.

The tree is called **implicit** because nothing in memory actually stores it. There
are no node objects and no links — only a flat array plus those three formulas. The
tree exists purely as a way of *reading* the array.

### 🧠 Why an array beats pointers here

- **Less memory.** No node objects and no references: `n` numbers are just `n` numbers.
- **Less waiting.** The items sit side by side in memory, so more of them are found in the processor's cache than with scattered nodes.
- **The last position is known.** It is `size − 1`. Both adding and removing need it, as you will see next, and in a tree of linked nodes it would be awkward to find.

A BST is not stored this way, because every missing child would leave an empty place. A chain of 30 nodes would need about a billion.

> 📖 **Go deeper:** [Binary heap (Wikipedia)](https://en.wikipedia.org/wiki/Binary_heap) ·
> [VisuAlgo · Heap](https://visualgo.net/en/heap) ·
> [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html)

---

## Sift-up and sift-down

**Adding.** Where can a new item go? The tree must stay complete, so there is only one possible place: the next free position in the last row. The item may be too small for that place, smaller than its parent. Swap the two. Now it may be smaller than its new parent, so repeat, until it is not, or it is at the top.

**Taking the smallest.** Removing the root leaves a hole at the top, but the position that must disappear is the *last* one. So move the last item into the hole. It is probably too large for that place. Swap it with its smaller child, and repeat until it fits.

Those two repairs are all a heap ever does:

- **sift-up** (a.k.a. *bubble-up*, *swim*, *percolate up*): a node is **smaller than
  its parent** (violates min-heap upward). Swap it up until it fits. Used after
  **insert**.
- **sift-down** (a.k.a. *bubble-down*, *sink*, *percolate down*): a node is **larger
  than a child** (violates downward). Swap it down toward the smaller child until it
  fits. Used after **extract-min**.

> 💡 The three names mean the same thing; textbooks differ — swim/sink in Sedgewick,
> percolate in Weiss, and heapify/sift in CLRS and standard libraries.

| Operation | What happens | Cost |
|-----------|--------------|------|
| **peek** | Read `items[0]`. | `O(1)` |
| **insert(value)** | Append `value` at the end (keeps completeness), then **sift-up**. | `O(log n)` |
| **extract-min** | Save `items[0]`; move the last element to the root; shrink; **sift-down**. | `O(log n)` |

A complete tree of `n` nodes has height `⌊log₂ n⌋`, and each swap moves one level, so both repairs take at most that many swaps: 19 for a million items.

### Concrete array-state walkthroughs

Each trace shows the array, which is what exists in memory, and the tree it stands for.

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

*Why must the swap be with the smaller child?* In the second trace the children were 3 and 4. The one that moves up becomes the parent of the other. If 4 moved up, it would be above 3, and the rule would be broken again.

> 💡 You will almost never write this by hand in an interview. Use
> `java.util.PriorityQueue`. Write it only when you need a **decrease-key** or an
> **index map** the stdlib does not provide (see
> [the API caveats](#the-kotlinjvm-priorityqueue-api)).

---

## Heapify in linear time

*Second reading, though the algorithm itself is short.* You have `n` items in an array and want a heap. The obvious way is to add them one by one, which costs up to `log n` each: O(n log n). If all the items are there from the start, you can do better: **O(n)**.

> **Heapify** is the name for rearranging an arbitrary array *in place* until it
> satisfies the heap property, without producing a sorted array along the way.

**The idea.** Read the unsorted array as a tree. Its leaves, about half of all nodes, have no children, so each is already a correct little heap. Go to the last node that has a child. Below it everything is correct, and only this node may be too large, which is exactly what sift down repairs. Then do the node before it, and so on up to the root. The last node with a child
is the parent of the last item, at index `n/2 − 1`.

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

(The sum is `1/4 + 2/8 + 3/16 + 4/32 + …`. Add the first few terms and you get 0.25, 0.5, 0.69, 0.81, and it never passes 1.)

In words: **half the nodes are leaves and do zero work; a quarter
are one level up and sift at most once; only the lone root can sift the full
`log n`** — the cheap-many dominate the expensive-few, and the geometric series
tames the sum.

| Build method | Cost | Why |
|--------------|------|-----|
| `n` × insert (sift-**up**) | `O(n log n)` | Most nodes are leaves, and sift-**up** from a leaf can travel the full height. |
| Bulk heapify (sift-**down**) | **`O(n)`** | Most nodes are leaves, and sift-**down** from a leaf travels **zero**. |

> 💡 The asymmetry is the whole trick: sift-**up** is expensive exactly where the
> nodes are numerous (the bottom), while sift-**down** is cheap exactly there. Same
> tree, opposite direction, different complexity class.

In library terms, this is Python's `heapq.heapify` and C++'s `std::make_heap`. In Kotlin/JVM, `PriorityQueue(collection)` does it when you pass a whole collection (using natural order), while calling `add` in a loop does not.

### Heapsort

Now [heapsort](08-sorting-and-intervals.md#heapsort) from chapter 08 takes only a few lines. To sort upwards you need the *largest* item at the end, so build a **max-heap**. Swap the root with the last item: the largest is now in its final place. Treat the heap as one shorter, repair the root, and repeat.

```text
[5 4 3 1 2]        max-heap
[2 4 3 1 | 5]      swap the root with the last; 5 is done
[4 2 3 1 | 5]      sift 2 down
[1 2 3 | 4 5]      swap; 4 is done
[3 2 1 | 4 5]      sift 1 down          ... and so on
```

```kotlin
fun heapSort(numbers: IntArray) {
    for (index in numbers.size / 2 - 1 downTo 0) sinkLargest(numbers, index, numbers.size)
    for (end in numbers.size - 1 downTo 1) {
        val largest = numbers[0]; numbers[0] = numbers[end]; numbers[end] = largest
        sinkLargest(numbers, 0, end)                 // only positions 0 until end are still a heap
    }
}

private fun sinkLargest(items: IntArray, start: Int, itemCount: Int) {
    var index = start
    while (true) {
        var child = 2 * index + 1
        if (child >= itemCount) return
        if (child + 1 < itemCount && items[child + 1] > items[child]) child++    // the larger child
        if (items[index] >= items[child]) return
        val temp = items[index]; items[index] = items[child]; items[child] = temp
        index = child
    }
}
```

The heap and the finished part share one array, so no extra memory is needed.

> 📖 **Go deeper:** [Heapsort (Wikipedia)](https://en.wikipedia.org/wiki/Heapsort) ·
> [Sedgewick · Priority queues](https://algs4.cs.princeton.edu/24pq/) ·
> [VisuAlgo · Heap](https://visualgo.net/en/heap)

---

## The Kotlin/JVM PriorityQueue API

"Heap" is the structure; **priority queue** is the name for the service it provides: add items, take the most urgent. Kotlin has none of its own, so use **`java.util.PriorityQueue`**, a binary heap that gives the *smallest* item first by default.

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

> ⚠️ **State the element type somewhere.** `val heap = PriorityQueue(compareBy { it.cost })`
> does not compile: nothing says what `it` is, and Kotlin reports *"cannot infer type for
> this parameter"*. One of these is enough: on the queue, `PriorityQueue<Task>(compareBy { it.cost })`;
> on the comparator, `PriorityQueue(compareBy<Task> { it.cost })`; or on the variable,
> `val heap: PriorityQueue<Int> = PriorityQueue(reverseOrder())`. This guide often writes it
> twice, which is harmless.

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
3. **You cannot change the priority of an item that is already inside.** Changing the object's field does not move it, and the heap silently becomes wrong. (Textbooks call the missing operation *decrease-key*; some graph algorithms want it.) Two standard workarounds:
   - **Lazy deletion** — leave the old entry where it is, add a *new* one with the new priority, and keep the current priority of each item in a map. When an entry comes out, check it against the map; if it is out of date, throw it away and take the next. An old entry does no harm as long as it is buried. [Dijkstra's algorithm](14-graphs-advanced.md#dijkstras-algorithm) uses this.
   - **Index-map heap** — maintain `pos[element] = its index in the heap array` and a
     hand-rolled `decreaseKey` that sifts from that index. More code, exact `O(log n)`.

```kotlin
import java.util.PriorityQueue

/** Jobs whose priority may change while they wait. Lower number = more urgent. */
class JobQueue {
    private val current = HashMap<String, Int>()          // the truth: job -> priority
    private val heap = PriorityQueue<Pair<String, Int>>(compareBy<Pair<String, Int>> { it.second })

    fun setPriority(job: String, priority: Int) {
        current[job] = priority
        heap.offer(job to priority)                       // an older entry may still be inside
    }

    fun takeMostUrgent(): String? {
        while (heap.isNotEmpty()) {
            val (job, priority) = heap.poll()
            if (current[job] != priority) continue        // out of date, or already taken
            current.remove(job)
            return job
        }
        return null
    }
}
```

Set backup to 9, email to 5, then backup to 1. The heap holds `(backup, 1)`, `(email, 5)`, `(backup, 9)`. The first take gives backup. The second gives email. On the third, `(backup, 9)` comes out, the map has no backup any more, and the answer is null ✓. The price is memory: every change leaves an entry behind until it surfaces. One `takeMostUrgent` may have to throw away many old entries, but each entry is thrown away only once, so over the whole run the cost per change is O(log m) for `m` entries in the heap. If priorities change very often, rebuild the heap from the map when it has grown to, say, twice the number of live jobs.

### When to use `TreeSet`/`TreeMap` instead

If you need ordered access **and** deletion/lookup by key, a **balanced BST** wins.
`java.util.TreeSet` gives `O(log n)` `add`, `remove` and `contains`, plus
`first`/`last`/`floor`/`ceiling`/`higher`/`lower` and range views, which a
heap lacks. `TreeMap` has `put`, `remove`, `containsKey`, and the same navigation as `firstKey`, `floorKey` and so on. A `TreeMap<value, count>` acts as a **multiset** when you need
duplicates (a `TreeSet` can't hold them). See
[when not to reach for a heap](#-when-not-to-reach-for-a-heap).

> 📖 **Go deeper:** [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) ·
> [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue) ·
> [Dijkstra and the lazy-deletion frontier](14-graphs-advanced.md)

The rest of the chapter is about recognising where a heap helps. The first pattern has a small surprise in it: to keep the `k` *largest* items, you want a *min*-heap.

---

## Top-K selection

**The question.** From 50 million response times, report the 10 largest.

**The slow way** sorts all of them, O(n log n), and needs them all in memory.

**What is wasted?** The order of the 49,999,990 that are not reported. Suppose you read the numbers one by one and keep the best 10 so far. When a new number arrives, which of the ten do you compare it with? Only the *weakest*. If the new one is not better than that, it is not in the top ten. If it is, the weakest leaves.

So the question asked again and again is "which of my ten is the smallest?", and that is what a **min**-heap answers.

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
    require(rank in 1..numbers.size)
    val heap = PriorityQueue<Int>()                       // min-heap of size ≤ rank
    for (number in numbers) {
        heap.offer(number)
        if (heap.size > rank) heap.poll()                 // evict the smallest
    }
    return heap.peek()                                    // smallest of the rank largest
}
```

- **⏱️ Complexity:** `O(n log k)` time, `O(k)` space. **Space is the win** — you never
  hold more than `k + 1` elements, so this streams over data far larger than memory.

### Heap vs quickselect vs sort — the streaming axis

| Approach | Time · Space | Streaming? | Dynamic delete / order queries? | Reach for it when |
|---|---|---|---|---|
| **Sort, take k** | `O(n log n)` · `O(1)`–`O(n)` | ❌ needs all data | no updates after sorting | `n` small, or you need everything sorted anyway |
| **Size-k heap** | `O(n log k)` · `O(k)` | ✅ **yes** | root only; arbitrary remove is `O(k)` | huge/streaming `n`, small `k`, repeated extreme access |
| **Quickselect** | `O(n)` avg, `O(n²)` worst · `O(1)` extra | ❌ needs full array, mutates it | no | one-shot rank in an in-memory array; output need not be sorted |
| **`TreeMap` multiset** | `O(n log k)` if capped · `O(k)` | ✅ | **yes**: remove, floor, ceiling, min/max | sliding windows or keyed deletion/order queries |
| **Bucket / counting** | `O(n+R)` · `O(R)` | usually ❌ | direct counts only | bounded value/frequency range `R` |

The deciding question is whether you have all the data at once. If it arrives as a stream or does not fit in memory, use the heap. If it is an array in memory and you want one rank, [quickselect](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) is faster on average.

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
    // min-heap by frequency: the least frequent key is at the root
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

> 📖 **Go deeper:** [quickselect and partitioning](08-sorting-and-intervals.md) ·
> [binary search on the answer](07-binary-search.md) ·
> [NeetCode · Heap / Priority Queue](https://neetcode.io/practice)

There one boundary was enough: between the best `k` and the rest. For the *middle* of a growing collection, we need to watch a boundary from both sides.

---

## Two heaps for a running median

**The question** (LC 295). Numbers arrive one at a time. At any moment, report the **median**: the middle value in sorted order, or the average of the two middle values if the count is even.

**The slow way.** Sort everything at each request: O(n log n). Better: keep a sorted list and insert each new number in its place. Reading the middle is then O(1), but inserting shifts up to `n` items.

**What is wasted?** The sorted list keeps the exact order of *all* numbers, and we only ever look at one or two in the middle. What must we know? Which numbers are in the lower half and which in the upper half, and the two that face each other across the gap: the *largest of the lower half* and the *smallest of the upper half*. Order inside each half does not matter. "The largest of a changing
group" is a max-heap. "The smallest of a changing group" is a min-heap.

### 🧠 Why two heaps work — the balance invariant

Split the numbers into a **lower half** and an **upper half**. Store the lower half in
a **max-heap** (so its top is the *largest of the small numbers*) and the upper half
in a **min-heap** (its top is the *smallest of the big numbers*). Keep the invariant:

> `lowerHalf` and `upperHalf` differ in size by **at most one**, and **every element
> of `lowerHalf` ≤ every element of `upperHalf`**.

Then the two heap tops straddle the median: if the halves are equal size the median
is their **average**; if `lowerHalf` has one extra, the median is
**`lowerHalf.peek()`**. Insertion is `O(log n)` (a fixed number of pushes and polls); the median read is `O(1)`.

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

**Adding a number.** To which half does it belong? You could compare it with the tops, but there is a way that needs no cases. Put it into the lower half, then move the largest of the lower half to the upper half. Whatever arrives, what crosses over is at least as large as everything left behind, so the order between the halves is right. If the upper half has become too big, move its smallest back.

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
- A step-by-step trace is in [worked problem 3](#-worked-3-find-median-from-data-stream--lc-295-).

### The sliding-window-median complication (LC 480)

If the median is over a **sliding window**, elements must **leave** the heaps as the
window advances — and heaps have no efficient arbitrary delete (edge #1 above). Three
fixes: **lazy deletion** (a `HashMap<value, pendingRemovals>`, purge stale tops before
reading) with a running size correction; **two `TreeSet<Pair<value,index>>`**
structures, where the unique index preserves duplicate values (a `Pair` has no natural order, so
pass a comparator: value first, then index); or two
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

Fifty servers each write a log in time order. You want one log, in time order. With two files, [merging](08-sorting-and-intervals.md#merge-sort) compares the two front lines and takes the earlier. With fifty, the next line is still one of the fifty fronts, but comparing all fifty for every line costs `50 · N` steps. From one line to the next, only *one* front changes, and we look at all fifty again.
That repeated "smallest of a group in which one item changed" is what a heap is for.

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

A **greedy** method always takes what looks best now and never goes back ([chapter 16](16-greedy.md) asks when that is right). If "best now" must be found again and again while the choices change, use a heap.

**Joining sticks** (LC 1167). Joining two sticks costs the sum of their lengths, and you must join all of them into one. For lengths 2, 4 and 3:

```text
join 2 and 4 (cost 6), then 6 and 3 (cost 9)      total 15
join 2 and 3 (cost 5), then 5 and 4 (cost 9)      total 14
```

Once a stick has been joined, its length is paid for again every time the piece it belongs to is joined further. So short sticks should be joined early. Always join the two shortest. The joined stick goes back among the others, so the group changes at each step, and sorting once is not enough:

```kotlin
import java.util.PriorityQueue

fun connectSticks(lengths: IntArray): Int {
    val heap = PriorityQueue<Int>()
    for (length in lengths) heap.offer(length)
    var cost = 0
    while (heap.size > 1) {
        val joined = heap.poll() + heap.poll()       // the two shortest
        cost += joined
        heap.offer(joined)
    }
    return cost
}
```

Why is it right? Each stick is charged once for every join it goes through. Picture the joins as a tree: the total cost is the sum of length times depth. At the deepest level there are always two sticks that are joined with each other. If those are not the two shortest, exchange them with the two shortest: the short ones go deeper, the longer ones come up, and the total does not grow. So there is a best solution that joins the two shortest with each other. Replace them by one stick of their joined length, and the same argument applies to what is left.
(File compression uses this under the name **Huffman coding**: frequent letters get short codes.)

**Meeting Rooms II** (LC 253, derived in [chapter 08](08-sorting-and-intervals.md#meeting-rooms-i--ii)) — minimum rooms to host all meetings. Sort by start;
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
| [Reorganize String](https://leetcode.com/problems/reorganize-string/) | 767 | Max-heap by frequency | Repeatedly place the most frequent char that differs from the last one placed; feasible iff `maxFreq ≤ ⌈n/2⌉`. |
| [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | 1167 | Min-heap of lengths | Always fuse the two shortest (Huffman-style). |
| [IPO](https://leetcode.com/problems/ipo/) | 502 | Sort by capital + max-heap by profit | Unlock affordable projects, take the most profitable. |
| [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | 1834 | Min-heap by (duration, index) | Advance time; among available tasks pick the shortest. |
| [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | 743 | Min-heap by distance | This **is** [Dijkstra](14-graphs-advanced.md) — a bridge to weighted graphs. |
| [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | 1642 | Min-heap of climbs | Spend ladders on the biggest gaps; bricks on the rest. |

> 💡 A recurring pattern: **one quantity decides what is available, another decides what is best.** Sort by the first and keep a heap on the second. IPO sorts by capital and picks by profit; Meeting Rooms II sorts by start and picks by end.

> 📖 **Go deeper:** [greedy interval scheduling](08-sorting-and-intervals.md) ·
> [Dijkstra on weighted graphs](14-graphs-advanced.md) ·
> [Priority queue (Wikipedia)](https://en.wikipedia.org/wiki/Priority_queue)

---

## The skyline problem

*Second reading.* **The question** (LC 218). Buildings are rectangles `[left, right, height]` standing on the ground, and may overlap. Describe their outline by the points where its height changes. For `[2,9,10]`, `[3,7,15]` and `[5,12,12]`:

```text
height 15      +-------+
       12      |       +---------+
       10   +--+                 |
        0 --+                    +----
     x =    2  3       7    9    12          outline: (2,10) (3,15) (7,12) (12,0)
```

**The slow way.** For every `x`, find the tallest building covering it. With coordinates up to a billion that is hopeless. But between two edges nothing changes, so checking only the `2n` edges is enough: O(n²) with a scan of all buildings at each. **What is wasted?** From one edge to the next, just one building starts or ends, and we look at all of them again. So keep the heights of the buildings now standing
under the line, and ask for the largest: the [sweep line](08-sorting-and-intervals.md#-sweep-line--event-based-counting) from chapter 08, with a max-heap in place of the count.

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

> 📖 **Go deeper:** [interval sweeps and merging](08-sorting-and-intervals.md) ·
> [Binary heap (Wikipedia)](https://en.wikipedia.org/wiki/Binary_heap)

### Beginner contracts for the named heap algorithms

A summary for revision:

| Tool | Cost | Remember |
|---|---|---|
| Sift up | O(log n) | after adding at the end; compare with the parent |
| Sift down | O(log n) | after replacing the root; swap with the *better* child |
| Heapify | O(n) | sift **down** from index `n/2 − 1` to 0 |
| Size-`k` heap | O(n log k), O(k) space | k largest → **min**-heap; the root is the weakest one kept |
| Two heaps | add O(log n), read O(1) | sizes within one; the tops are the middle |
| k-way merge | O(N log k), O(k) space | one item per source, never all `N` |
| Sort, then heap | usually O(n log n) | sorting decides what is *available*, the heap what is *best* |
| Lazy deletion | O(log n) per entry | throw stale entries away when they reach the top |
| Skyline sweep | O(n log n) | handle ties at the same `x` correctly |

---

## 🎯 Decode the question before choosing a priority structure

First see what kind of question it is, then what the limits are.

| Prompt shape | Input representation | Expected return | Clue |
|---|---|---|---|
| kth largest / smallest, top k | array or stream + `k` | one rank or `k` values | retain only the best boundary |
| running median | online `add` + query calls | median after any prefix | need both middle boundaries |
| merge sorted sources | `k` lists/arrays/iterators | one globally sorted stream | next answer is among current fronts |
| rooms / machines / jobs | intervals or tasks | minimum resources or schedule | repeatedly choose earliest finish / best available |
| repeated combine-two-best | multiset of costs/frequencies | total cost or final item | every step needs the current two extremes |
| arbitrary delete / floor / range | dynamic keyed values | lookup, neighbour, or ordered range | need more than the root extreme |


| Prompt shape | Constraints / guarantees to extract | Target complexity | Structure that follows |
|---|---|---|---|
| kth largest / smallest, top k | streaming? mutate input? need sorted output? `k << n`? | `O(n log k)`, `O(k)` space | size-`k` heap; quickselect for one in-memory rank |
| running median | duplicates? even-count definition? deletion/window? | `O(log n)` add, `O(1)` query | max-heap lower half + min-heap upper half |
| merge sorted sources | total `N`; sources individually sorted | `O(N log k)` | min-heap containing one frontier per source |
| rooms / machines / jobs | can endpoints touch? preemption? tie order? | usually `O(n log n)` | sort one dimension + heap the other |
| repeated combine-two-best | operation is greedy and creates a new item | `O(n log n)` | min- or max-heap |
| arbitrary delete / floor / range | duplicates? frequent removals by value? | `O(log n)` per update/query | `TreeMap` multiset, not a plain heap |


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

**The question.** Return the k-th largest value of an unsorted array, counting repeats separately. For `[3,2,1,5,6,4]` and `k = 2` the answer is 5.

**The slow way.** Sort and read position `n − k`: O(n log n). The waste is putting `n − k` values in order that cannot be the answer. The [size-`k` min-heap](#top-k-selection) above keeps only the candidates. Its code calls `k` the `rank`.

- **Dry run** on `numbers = [3, 2, 1, 5, 6, 4]`, `rank = 2`:

| number | heap after offer | size > rank? poll | heap (the 2 largest so far) |
|--------|------------------|-------------------|------------------------------|
| 3 | [3] | no | [3] |
| 2 | [2,3] | no | [2,3] |
| 1 | [1,3,2] | yes → poll 1 | [2,3] |
| 5 | [2,3,5] | yes → poll 2 | [3,5] |
| 6 | [3,5,6] | yes → poll 3 | [5,6] |
| 4 | [4,6,5] | yes → poll 4 | [5,6] |

At the end the root is 5, the second largest ✓.

**Why it is correct.** After each number, the heap holds the `k` largest so far. A number that was thrown out had `k` numbers at least as large in the heap at that moment, and they are only ever replaced by larger ones, so it can never come back into the top `k`.

**Complexity.** O(n log k) time, O(k) space.

- **Follow-up:** *"Faster?"* → **quickselect**, `O(n)` average (partition around a
  pivot, recurse into the side containing rank `k`), but `O(n²)` worst case and it
  needs the full array in memory. *"Streaming?"* → the heap, because quickselect can't
  stream. This tension is the point of the question.

### 🧩 Worked: 2. Top K Frequent Elements — LC 347 ⭐

🔗 **[LeetCode 347 · Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/)** — *Medium*

**The question.** Return the `k` values that occur most often, in any order. For `[1,1,1,2,2,3]` and `k = 2`: 1 and 2.

**The slow way.** Count with a hash map (that part is needed anyway), then sort the distinct values by count and take `k`: O(n log n) if most values are distinct. As before, the sort orders values that will not be reported, so keep a heap of size `k`. The only new thing is that the heap compares *counts* while storing *values*, which is what the comparator does. The code is in [Top-K selection](#top-k-selection).

- **Dry run** on `numbers = [1,1,1,2,2,3]`, `topCount = 2`. `frequency = {1:3, 2:2,
  3:1}`. Offer 1,
  offer 2 → heap `[2,1]` (min by freq, so 2 on top). Offer 3 → heap `[3,1,2]`, size 3 >
  2 → poll least frequent (3). Heap holds `{1, 2}`. Result `[2, 1]` (any order accepted).
- **Complexity:** `O(n + u log k)` time for `u` distinct values, at most `O(n log k)`; `O(n)` space for the counts.
- **Follow-up (asked often):** *"Beat `O(n log k)`?"* → **bucket sort**: index buckets
  `0..n` by frequency, walk buckets high→low collecting `k` — `O(n)` time. The heap is
  the natural first answer; the bucket is the "can you do better".

### 🧩 Worked: 3. Find Median from Data Stream — LC 295 ⭐

🔗 **[LeetCode 295 · Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/)** — *Hard*

**The question.** Support `addNum(x)` and `findMedian()` at any time. After adding 1, 2, 3 one by one, the medians are 1.0, 1.5 and 2.0.

The derivation and code are in [Two heaps for a running median](#two-heaps-for-a-running-median). The trace shows why the three-step add never puts a number into the wrong half. In the table, "lower" and "upper" list the heap's top first.

- **Dry run** — add `1, 2, 3`:

| add | after step 1 (lowerHalf.offer) | after step 2 (upperHalf gets max) | after rebalance | median |
|-----|-------------------------|-------------------------------|-----------------|--------|
| 1 | lowerHalf=[1] | lowerHalf=[], upperHalf=[1] | upper>lower → lowerHalf=[1], upperHalf=[] | 1.0 |
| 2 | lowerHalf=[2,1] | lowerHalf=[1], upperHalf=[2] | equal | (1+2)/2 = 1.5 |
| 3 | lowerHalf=[3,1] | lowerHalf=[1], upperHalf=[2,3] | upper>lower → lowerHalf=[2,1], upperHalf=[3] | 2.0 |

Now add a small number, 0. Lower becomes `[2, 1, 0]`; its largest, 2, moves to upper, giving `[2, 3]`. Sizes are equal, so nothing moves back. Median `(1 + 2) / 2 = 1.5`, and the sorted list `0, 1, 2, 3` agrees ✓. Although 0 never crossed over, 2 did, which is what was needed.

In `findMedian` each top is converted to `Double` *before* adding. Two large `Int` values could overflow otherwise.

- **Complexity:** `addNum` `O(log n)`, `findMedian` `O(1)`, space `O(n)`.
- **Variant:** *Sliding Window Median* (480) — elements must leave; use lazy deletion,
  two `TreeSet<(value,index)>` sets, or `TreeMap<value,count>` multisets so duplicates
  remain distinct.

### 🧩 Worked: 4. Merge k Sorted Lists — LC 23 ⭐

🔗 **[LeetCode 23 · Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/)** — *Hard*

**The question.** Join `k` sorted linked lists into one, reusing the nodes. `[1→4], [2→6], [3→5]` gives `1→2→3→4→5→6`.

**The slow way.** Collect all `N` nodes and sort, O(N log N), forgetting that each list was already in order. Or merge the lists into a result one after another, which reads the early nodes again in every merge: O(N·k).

**The better idea.** Only the `k` fronts can be next, and only one front changes per step. The code is in [k-way merge](#k-way-merge).

- **Dry run** on `[[1,4],[2,6],[3,5]]`: heap seeds `{1,2,3}` → poll 1 (push 4) → poll 2
  (push 6) → poll 3 (push 5) → poll 4 → poll 5 → poll 6. Output `1→2→3→4→5→6`.
- **Complexity:** `O(N log k)` time, `O(k)` space (`N` = total nodes). **Why it works:**
  each list is consumed in order, so the min of the fronts is the global min.
- **Variant:** *Merge k sorted arrays* — identical, store `(value, arrayIdx, elemIdx)`.
  *Divide-and-conquer* pairwise merging also hits `O(N log k)` with `O(1)` extra space
  when iterative (`O(log k)` stack if recursive).

### 🧩 Worked: 5. Meeting Rooms II — LC 253 ⭐

🔗 **[LeetCode 253 · Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/)** — *Medium* · 🔒 Premium

**The question.** What is the smallest number of rooms such that no two meetings at the same time share one? For `[[0,30],[5,10],[15,20]]` it is 2. A room is free again at the moment its meeting ends.

The slow way and the reasoning are in [chapter 08](08-sorting-and-intervals.md#meeting-rooms-i--ii), and the code is [above](#scheduling-and-greedy-with-heaps). Go through the meetings in start order, and for each ask one question: *is the room that becomes free first free already?*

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

**The question.** Return the outline of a group of buildings as the points where its height changes, from left to right.

The picture, the slow way and the code are in [the skyline section](#the-skyline-problem). Here is the sweep for `[[2,9,10],[3,7,15],[5,12,12]]`. "Marked" lists heights whose building has ended but which are still in the heap.

| x | Event | Heap, largest first | Marked | Largest | Output |
|---:|---|---|---|---:|---|
| 2 | 10 starts | 10, 0 | | 10 | (2, 10) |
| 3 | 15 starts | 15, 10, 0 | | 15 | (3, 15) |
| 5 | 12 starts | 15, 12, 10, 0 | | 15 | no change |
| 7 | 15 ends | 12, 10, 0 | | 12 | (7, 12) |
| 9 | 10 ends | 12, 10, 0 | 10 | 12 | no change |
| 12 | 12 ends | 0 | | 0 | (12, 0) |

At `x = 9` the 10 is not at the top, so it stays and is only marked. At `x = 12` the 12 is removed, then the marked 10 surfaces and is removed as well, and the ground is left ✓.

**Test the ties.** Two buildings that touch, `[0,2,3]` and `[2,5,3]`, must give `(0,3), (5,0)` with no dip at 2. Because starts are sorted before ends at the same `x`, the second 3 is added before the first is marked.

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
  spend it first and never twice in a row: take the character with the highest count, emit
  it, and *keep it out of the heap* until the next character has been emitted; then put it back if copies are left.
  A character held out cannot be chosen next, so no two neighbours are equal. (Emitting the top two per round is a common shortcut, but with equal counts one round can end with the letter that starts the next, `ab` then `ba`.) It is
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
- **Approach.** Hold one element per list in a min-heap and track the maximum among
  them. From the root to that maximum is *one* candidate range; remember the best seen (on equal length, the one with the smaller start).
  Then advance the list that owns the *smallest* element. That is the only move that can shrink the range; moving
  any other would leave the low end unchanged and perhaps raise the high end. Stop when that list is used up, because no later range could contain it.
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
- **Complexity.** `O(n log k)` time, `O(k)` space with the ordered sets or maps. With lazy deletion, expired values can stay buried, so the heaps may grow to `O(n)` and the time to `O(n log n)`.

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

### Check your understanding

1. Is `[1, 5, 2, 9, 6, 3]` a min-heap? What about `[1, 5, 2, 4, 6, 3]`?
2. In a min-heap of 15 items, where can the largest be?
3. You want the 5 *smallest* of a stream. Which kind of heap, and what do you compare each new item with?
4. A colleague stores objects with a mutable `var cost` in a `PriorityQueue` and lowers `cost` directly when something changes. A few tests pass. What can go wrong?
5. You have a million numbers in an array and need all of them in order. Is pushing them through a heap a good plan?

<details>
<summary>Answers</summary>

1. The first is: 1 ≤ 5 and 2; 5 ≤ 9 and 6; 2 ≤ 3. The second is not: position 1 holds 5 and its child at position 3 holds 4.
2. In any leaf, that is positions 7 to 14. (If keys repeat, an equal copy may be higher.) So finding the largest in a min-heap means looking at half of it.
3. A **max**-heap of size 5, whose root is the worst one kept. Compare with the root.
4. The object stays where it is in the array, so it can be smaller than its parent. `poll` may then return a different task first. Remove and add again, or add a new entry and skip old ones (lazy deletion).
5. It works, O(n log n), but `sort()` has the same bound, is simpler, and is faster in practice. A heap pays off when you take only some of the items, or when new ones keep arriving.

</details>

**⭐ Must-do core:** 215, 347, 295, 23, 253; then 1046, 973, 767, 621, 378, and 218 on a second reading.

**What you can do now.** When a problem asks "which is the best right now?" over and over while the items change, you can reach for a heap, say what it costs, and say when a sort, quickselect or `TreeMap` is the better answer. In [13 · Graphs](13-graphs-fundamentals.md), nodes may connect to any others, and there is no root to start from.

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
- [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) — the standard JVM heap; min-heap by default, `reverseOrder()` for max. It is not safe to share between threads; `java.util.concurrent.PriorityBlockingQueue` is the thread-safe version.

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
| 767 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | [AlgoMonster #767](https://algo.monster/liteproblems/767) | Medium | ⭐ Drill card — always place the most frequent character that was not just used |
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

