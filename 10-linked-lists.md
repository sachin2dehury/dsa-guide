# 10 · Linked Lists

> **Linked lists are the interview world's favourite pointer gym.** In real systems
> arrays usually win on speed (cache locality), so linked lists survive mostly as an
> *interview* topic and inside *systems* structures — **least recently used (LRU)**
> caches, free lists, adjacency lists, allocator blocks. What they test is whether
> you can manipulate `next` pointers without losing the list, off by one node, or
> dereferencing null.
> Master six techniques — **dummy head, three-pointer reverse, fast & slow, splice,
> two-list partition, and node+hashmap** — and every problem here becomes routine.

> 🧠 **Reframe:** A linked list has no indices — **every variable you hold is your only lifeline to the nodes behind it**. Never write `node.next = ...` until you have asked *"What node did `node.next` point to, and is another variable still holding it?"* Save the forward path first, then rewire.

**In this chapter:**
[Question decoding](#-question-decoding--values-nodes-or-structure) ·
[Why they exist](#-why-linked-lists-exist) ·
[Kotlin node & nullability](#-the-kotlin-node--nullability-idioms) ·
[Dummy head](#-the-dummysentinel-head) ·
[Reversing](#-reversing-a-list) ·
[Fast & slow pointers](#-fast--slow-pointers) ·
[Merging](#-merging-sorted-lists) ·
[Removal & restructuring](#-removal--restructuring) ·
[Palindrome](#-palindrome-linked-list-in-o1-space) ·
[Intersection](#-intersection-of-two-lists) ·
[Copy with random pointer](#-copy-list-with-random-pointer) ·
[Add two numbers, reorder, flatten](#-add-two-numbers-reorder-flatten) ·
[LRU cache](#-lru-cache--doubly-linked-list--hashmap) ·
[Sort a list](#-sort-a-linked-list--bottom-up-merge-sort) ·
[Problem set](#-problem-set--linked-lists) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 🧭 Question decoding — values, nodes, or structure?

Linked-list prompts often sound alike but expect different kinds of answers.
Clarify **identity** (the same node object, `===`) versus **value
equality** (`==` on `` `val` ``), and **mutation**, before moving a pointer.

| Extract from the question | Clarify/write down | Why it changes the solution |
|---|---|---|
| **Expected answer** | Return a value, a node object, a new head, or mutate **in place** (rewire the given nodes, no copy)? | An equal-valued node is wrong when the caller needs **node identity**. |
| **Node shape** | Singly, doubly, random pointer, child pointer? | Determines which links must be preserved/restored. |
| **Ownership** | May nodes be reused? Must the result be a deep copy? | Reuse enables `O(1)` splicing; deep copy requires new nodes. |
| **Input guarantees** | Sorted? Acyclic? Non-empty? Valid `n`? | Enables merge logic or protects null-sensitive operations. |
| **Space constraint** | Is a `HashSet`/map allowed? | Often separates the simple solution from Floyd/interleaving. |
| **Postcondition** | Must the original list be restored? | Palindrome checks and temporary weaving may require a cleanup pass. |

```mermaid
flowchart TD
    A["Linked-list prompt"] --> B{"What must be returned?"}
    B -->|"node identity"| C["Preserve and compare references"]
    B -->|"new head / mutation"| D["Plan pointer rewiring"]
    B -->|"deep copy"| E["Map original→copy<br/>or safe interleaving"]
    D --> F{"Can the head change?"}
    F -- yes --> G["Use a dummy head"]
    F -- no --> H["Track predecessor explicitly"]
    G --> I["Before every write:<br/>save the path forward"]
    H --> I
```

### The pointer-write walkthrough

For every line shaped like `node.next = ...`, narrate these four steps before
writing it:

1. **Name the edge being destroyed.** In reversal, `current.next` currently leads to
   the untouched suffix.
2. **Save anything still needed.** `val next = current.next` keeps the only route
   forward.
3. **Perform one structural change.** `current.next = prev` moves exactly one node
   from the untouched suffix to the reversed prefix.
4. **Re-establish the invariant.** Advance `prev = current; current = next`, then check
   that `prev` is a complete reversed prefix and `current` is still the untouched
   suffix.

This is also a debugging method: draw only the nodes currently named by local
variables and the arrows they own. If an unreachable node appears, the path was
overwritten before it was saved.

---

## 🔗 Why linked lists exist

### In one line
A linked list trades **contiguous memory** for **O(1) structural edits**: given a
node, you can **splice** it in or out — insert or delete by rewiring a couple of
pointers, with no shifting of later nodes.

### 🌍 Real-world analogy
A treasure hunt. Each clue (node) holds a prize (value) and tells you where the *next*
clue is (pointer). To insert a new clue mid-hunt you just rewrite two arrows — you
don't renumber the whole map the way inserting into a numbered list would.

### 🧠 Why it works — and why arrays usually win anyway

| | Array / `ArrayList` | Linked list |
|---|---|---|
| Index access `a[i]` | **O(1)** random access | **O(n)** — must walk from head |
| Insert/delete **given the position** | O(n) (shift the tail) | **O(1)** (rewire pointers) |
| Insert/delete **by value** (must find it first) | O(n) | O(n) (search dominates) |
| Memory | one contiguous block, tiny overhead | node + pointer each; scattered |
| Cache behaviour | **excellent** (prefetch-friendly) | **poor** (pointer chasing) |

> ⚠️ **Be honest in interviews:** the O(1) insert is only free *if you already hold the
> node*. If you have to search for it, you pay O(n) anyway — and then an array is
> usually faster in practice because of **cache locality**. Modern CPUs devour
> contiguous memory; a linked list's scattered nodes cause cache misses on every hop.
> This is why `ArrayList` beats `LinkedList` for almost all real workloads.

**So where do they genuinely earn their place?**
- **LRU caches** — O(1) move-to-front + O(1) evict-from-tail (this chapter's finale).
- **Free lists / memory allocators** — splice free blocks in/out in O(1).
- **Adjacency lists** for [graphs](13-graphs-fundamentals.md).
- Anywhere you hold a reference to the node you want to remove (intrusive lists).

```mermaid
flowchart LR
    H["head"] --> A["10 · next"] --> B["20 · next"] --> C["30 · next"] --> N["null"]
```

> 🏭 **Where this is actually used.** Allocator free lists, LRU recency order, and
graph adjacency lists all splice a node in O(1) once you hold it — the job
arrays cannot do.

> 📖 **Go deeper:** [Linked list (Wikipedia)](https://en.wikipedia.org/wiki/Linked_list) ·
> [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [graphs](13-graphs-fundamentals.md)

---

## 🧩 The Kotlin node & nullability idioms

### The node definition — and LeetCode's signature

LeetCode hands you this Kotlin definition. Note the **back-ticked `` `val` ``** — `val`
is a Kotlin keyword, so the field name must be escaped:

```kotlin
// Provided by LeetCode. Access the payload as node.`val`
class ListNode(var `val`: Int) {
    var next: ListNode? = null
}
```

For your own structures you'd name it normally (`value`), but on LeetCode you're stuck
writing `` node.`val` `` — a small tax worth remembering so it doesn't surprise you.

### ⚠ Nullability makes pointer code *safer* but *noisier*

Kotlin forces `next` to be `ListNode?` (nullable), so the compiler **won't let you
forget** the end-of-list case — a real advantage over Java's silent NPEs. The price is
more `?.` and `!!`. The idioms that keep it clean:

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// Idioms, not a problem solution.
fun pointerIdioms(
    head: ListNode?,
    fast: ListNode?,
    tail: ListNode,
    first: ListNode?,
    second: ListNode?,
) {
    // 1) A local nullable cursor — the standard traversal:
    var current: ListNode? = head
    while (current != null) {  // inside the loop, Kotlin SMART-CASTS current to non-null
        // ... use current.`val`, current.next freely — no ?. needed here
        current = current.next
    }

    // 2) Safe-call chains for peeking ahead:
    while (fast?.next != null) { /* fast and fast.next both known non-null */ }

    // 3) !! only when you have PROVEN non-null (e.g. just after a null check):
    if (head?.next != null) {
        head.next!!.next = head // OK: the check above guarantees head.next
    }

    // 4) Elvis ?:  — "this if non-null, otherwise that"
    tail.next = first ?: second // equivalent to: if (first != null) first else second
}
```

> 💡 **`!!` discipline:** every `!!` is a promise to the compiler *and* a landmine. Use
> it only when a prior check guarantees non-null (or a dummy node guarantees it).
> Prefer restructuring so the smart-cast does the work. A stray `!!` on an empty-list
> edge case is the #1 linked-list crash.

> 📖 **Go deeper:** [Kotlin standard library](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [Kotlin collections](https://kotlinlang.org/docs/collections-overview.html)

---

## 🎯 The dummy/sentinel head

### In one line
Allocate a throwaway node **before** the real head so that "insert/delete at the front"
stops being a special case — the list *never* looks empty from the builder's side.

> 🌍 **Real-world analogy.** A rail of coat hangers with an empty hook bolted at the
far left that never holds a coat. Every coat hangs after some hook that already
exists — including the first real coat, which hangs after the empty one. When
you are done you ignore the empty hook; the first real coat is the start of the
rail.

### 🧠 Why it works — the named technique
Almost every linked-list bug is an **edge case at the head**: deleting the first
node, building a result when you don't yet know the first element, merging when
one list is empty.

A **dummy head** (also called a **sentinel** — a node that holds no real payload
and exists only to erase boundary cases) is
`val dummy = ListNode(0); dummy.next = head`. You always have a valid "previous"
node to write through. Build with a `tail` cursor and **return `dummy.next`** —
the real head, whatever it turned out to be.

```mermaid
flowchart LR
    D["dummy"] --> A["? · first real node"] --> B["... · ..."] --> N["null"]
    style D fill:#f9f,stroke:#333
```

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// The universal "build a new list" skeleton:
fun buildWithDummy(): ListNode? {
    val dummy = ListNode(0)
    var tail = dummy
    // tail.next = someNode; tail = tail.next!!  (repeat)
    return dummy.next      // the real head — no first-element special case
}
```

Use it whenever you **build** a list (merge, partition, add-two-numbers) or **delete**
nodes that might include the head (remove-nth, remove-duplicates). It's the single
highest-value habit in this chapter — treat it as reflexive.

> 🏭 **Where this is actually used.** Allocator free lists and LRU caches keep dummy
head (and often dummy tail) nodes so insert and delete at either end are the same
splice as a middle node.

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/)

---

## 🔁 Reversing a list

### Reverse a Linked List — iterative three-pointer

#### In one line
Walk the list once, flipping each node's `next` to point **backwards**, carrying three
pointers: `prev`, `current`, and a saved `next`.

> 🌍 **Real-world analogy.** A line of people holding the shoulders of the person
in front. To turn the line around, each person lets go and grabs whoever was
behind — but they must glance forward first, or the rest of the line walks off
and is lost.

#### 🧠 Why it works — the invariant
> **Invariant:** at the top of each iteration, `prev` heads a fully-reversed prefix and
> `current` heads the untouched suffix. Reversing one link (`current.next = prev`) moves exactly
> one node from the front of the suffix to the front of the reversed prefix.

The only trap is that overwriting `current.next` **destroys your path forward** — so you
must **save `next` first**. When `current` becomes null, `prev` is the new head.

```mermaid
flowchart TD
    S0["start: prev=null, current=10→20→30"] --> S1["save next=20; 10.next=null; prev=10; current=20"]
    S1 --> S2["save next=30; 20.next=10; prev=20; current=30"]
    S2 --> S3["save next=null; 30.next=20; prev=30; current=null"]
    S3 --> S4["current==null → return prev = 30→20→10"]
```

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 206 — Reverse Linked List (iterative)
fun reverseList(head: ListNode?): ListNode? {
    var prev: ListNode? = null
    var current = head
    while (current != null) {
        val next = current.next // 1) SAVE the path forward BEFORE overwriting
        current.next = prev     // 2) flip the link backwards
        prev = current          // 3) advance prev
        current = next          // 4) advance current
    }
    return prev                 // prev is the new head
}
```

**Dry run** on `1→2→3→4` (state at the *end* of each iteration):

| iter | prev | current | next | shape after `current.next = prev` |
|---:|---|---|---|---|
| start | null | 1 | — | `1→2→3→4` |
| 1 | 1 | 2 | 2 | `null←1  2→3→4` |
| 2 | 2 | 3 | 3 | `null←1←2  3→4` |
| 3 | 3 | 4 | 4 | `null←1←2←3  4` |
| 4 | 4 | null | null | `null←1←2←3←4` |

Return `prev` = `4→3→2→1`. ✓

**⏱️** O(n) time, **O(1)** space, one pass.

#### The recursive version — "trust the recursion"
Reverse everything *after* `head`, then make the node after `head` point back to
`head`:

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 206 — recursive. O(n) time, O(n) stack space.
fun reverseListRec(head: ListNode?): ListNode? {
    if (head?.next == null) return head          // 0 or 1 node → already reversed
    val newHead = reverseListRec(head.next)      // TRUST: tail is now reversed
    head.next!!.next = head                      // make successor point back to head
    head.next = null                             // head becomes the new tail
    return newHead                               // unchanged all the way up
}
```

> 💡 **"Trust the recursion":** don't trace all `n` frames. Assume `reverse(head.next)`
> correctly reversed the rest; your only job is to fix the *one* link between `head` and
> `head.next`. That mental leap is the whole skill. ⚠️ But note the **O(n) stack** — on
> `n = 10⁵` this can overflow (see [call-stack limits](09-stacks-and-queues.md#-the-call-stack--recursion-as-an-explicit-stack)); the iterative version is safer.

### Reverse in k-Groups & Reverse a Sublist

Both are the three-pointer reverse **bounded** by careful boundary bookkeeping — the
place a dummy head earns its keep.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 25 — Reverse Nodes in k-Group
fun reverseKGroup(head: ListNode?, k: Int): ListNode? {
    // 1) check there are at least k nodes left; if not, leave as-is
    var node = head
    repeat(k) { if (node == null) return head; node = node!!.next }
    // 2) reverse the first k nodes
    var prev: ListNode? = null
    var current = head
    repeat(k) {
        val next = current!!.next
        current!!.next = prev
        prev = current
        current = next
    }
    // 3) head is now the tail of this group; link it to the recursively-reversed rest
    head!!.next = reverseKGroup(current, k)
    return prev                                  // new head of this group
}
```

**⏱️ Complexity:** `O(n)` time and `O(n/k)` recursive call-stack space—`O(n)` in
the extreme case `k=1`. The pointer rewiring itself is **in-place** (existing
nodes are reused; no second list is allocated), but this recursive version is
**not O(1) auxiliary space**. Use an iterative dummy-head/group-boundary
version when constant extra space or deep-input safety is required.

**Reverse a sublist between positions `left..right`** (LC 92) uses a dummy head, walks
`prev` to just before `left`, then **head-inserts** each following node to flip the
segment in place. Getting the four boundary links right (before-left, the two ends of
the reversed run, after-right) is the entire difficulty — draw it.

> 🏭 **Where this is actually used.** Undo buffers and one-way event logs reverse a
chain so the most recent action is visited first, without storing a `prev`
pointer on every node.

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [NeetCode · Linked List](https://neetcode.io/practice) ·
> [call-stack limits](09-stacks-and-queues.md#-the-call-stack--recursion-as-an-explicit-stack)

> 🔗 **How do you find the middle or detect a loop without `O(n)` extra memory or a length pre-pass?** In an array you compute `size / 2` in `O(1)`, but a linked list forces you to walk. Running two pointers at different speeds turns relative motion into a ruler.

---

## 🐢🐇 Fast & slow pointers

The **Floyd tortoise-and-hare** family (named for Robert Floyd): one pointer
moves **one** step, another **two**. Their *relative* speed exposes the middle,
**cycles** (a loop where following `next` never hits null), and cycle entrances —
all in **O(1) space**.

> 🌍 **Real-world analogy.** Two walkers on a footpath, one taking twice as long a
stride. On a dead-end path the faster walker hits the fence first and the slower
one is halfway. On a circular track they must meet.

### Find the Middle

#### 🧠 Why it works — and the odd/even off-by-one
When `fast` (2×) reaches the end, `slow` (1×) is at the **halfway** point. The only
decision is *which* middle for even length:

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 876 — Middle of the Linked List. For EVEN length, returns the SECOND middle.
fun middleNode(head: ListNode?): ListNode? {
    var slow = head; var fast = head
    while (fast?.next != null) {                 // stops with slow on the 2nd middle (even)
        slow = slow?.next
        fast = fast.next?.next
    }
    return slow
}
```

**Dry run** on `1→2→3→4` (even — the off-by-one case):

| step | slow | fast | `fast?.next` | action |
|---:|---|---|---|---|
| start | 1 | 1 | 2 | enter loop |
| 1 | 2 | 3 | 4 | enter loop |
| 2 | 3 | null | — | `fast?.next` is null → stop |

Return `slow` = **3** (second middle). ✓
On odd `1→2→3→4→5`, the same loop stops with `slow` on **3**, `fast` on **5**. ✓

> ⚠️ **The off-by-one choice.** With the loop condition `fast?.next != null`, an
> even-length list `[1,2,3,4]` returns **3** (second middle). To split a list into two
> halves for **reorder** or **palindrome**, you usually want `slow` to end on the **end
> of the first half** — start `fast` at `head.next`, or check `fast?.next?.next`.
> Decide deliberately; a silent off-by-one here corrupts the split.

### Detect a Cycle — and **prove** where it starts

#### In one line
If `fast` ever meets `slow`, there's a cycle; then **resetting one pointer to the head
and stepping both by one** makes them meet exactly at the **cycle entrance**.

#### 🧠 Why it works — the algebra (this is the interview gold)

Name the distances (see diagram): `F` = head → entrance, `a` = entrance → meeting
point, `b` = meeting point → entrance (rest of the loop). Cycle length `C = a + b`.

```mermaid
flowchart LR
    Head["head"] -->|"F"| E["entrance"]
    E -->|"a"| M["meeting point"]
    M -->|"b"| E
```

Once `slow` enters the cycle, the gap from `fast` behind `slow` closes by exactly 1 node
per step, so `fast` cannot skip over `slow` and must catch it within `C` steps — before
`slow` finishes its first lap. When they meet, fast may have completed **one or more**
extra laps:
- `slow` has travelled `F + a`.
- `fast` has travelled `F + a + kC` for some integer `k ≥ 1`.
- `fast = 2 · slow` ⟹ `F + a + kC = 2(F + a)` ⟹
  `F = kC - a = (k-1)C + b`.

Walking `F` steps from the meeting point therefore means walking `b` steps to the
entrance plus `(k-1)` complete cycles, ending at the entrance. Set `start = head`,
keep `slow` at the meeting point, and advance both one step at a time: after `F`
steps they **collide at the entrance**. ∎

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 142 — Linked List Cycle II (return the node where the cycle begins, or null)
fun detectCycle(head: ListNode?): ListNode? {
    var slow = head; var fast = head
    while (fast?.next != null) {
        slow = slow?.next
        fast = fast.next?.next
        if (slow === fast) {                     // meeting inside the cycle
            var start = head
            while (start !== slow) { start = start?.next; slow = slow?.next }
            return start                         // entrance because F ≡ b (mod cycle length)
        }
    }
    return null                                  // fast hit null → no cycle
}
```

**Dry run** on `1→2→3→4` with `4.next = 2` (entrance = 2):

```text
1 → 2 → 3 → 4
    ↑_______↓
```

Phase 1 — find a meeting:

| step | slow | fast | meet? |
|---:|---|---|---|
| start | 1 | 1 | no |
| 1 | 2 | 3 | no |
| 2 | 3 | 2 | no |
| 3 | 4 | 4 | yes — meeting at 4 |

Phase 2 — `start = head`, `slow` stays at 4:

| step | start | slow | meet? |
|---:|---|---|---|
| 0 | 1 | 4 | no |
| 1 | 2 | 2 | yes — entrance |

Return `start` = node **2**. ✓

**⏱️** O(n) time, **O(1)** space.

- **Cycle length:** after the meeting, freeze one pointer and step the other until it
  returns, counting → `C`.
- **Hash-set alternative:** walk the list adding each node to a `HashSet`; the first
  repeat *is* the entrance. Simpler to derive but **O(n) space** — Floyd's O(1) space is
  the expected answer, so know both and state the trade-off.

> 🏭 **Where this is actually used.** Cycle detection in pointer structures —
corrupted allocator free lists, and any chain that should end at null. The same
tortoise-and-hare idea finds a repeated index in an implicit functional graph.

> 📖 **Go deeper:** [Cycle detection (Wikipedia)](https://en.wikipedia.org/wiki/Cycle_detection) ·
> [VisuAlgo · Linked List](https://visualgo.net/en/list)

---

## 🔀 Merging sorted lists

### Merge Two Sorted Lists

> 🌍 **Real-world analogy.** Two stacks of already-sorted exam scripts. You always
take the lower mark from the two tops and lay it on a new pile. When one stack
runs out, you dump the rest of the other on the end.

#### 🧠 Why it works
Same **merge invariant** as [merge sort](08-sorting-and-intervals.md#merge-sort): the
next-smallest overall is at one of the two heads. A **dummy head** lets you append
without a first-element special case; splice the smaller head and advance it.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 21 — Merge Two Sorted Lists
fun mergeTwoLists(list1: ListNode?, list2: ListNode?): ListNode? {
    val dummy = ListNode(0); var tail = dummy
    var first = list1; var second = list2
    while (first != null && second != null) {
        if (first.`val` <= second.`val`) { tail.next = first; first = first.next } // '<=' is stable
        else                             { tail.next = second; second = second.next }
        tail = tail.next!!
    }
    tail.next = first ?: second  // attach whatever remains (at most one is non-null)
    return dummy.next
}
```

**⏱️** O(m + n), O(1) extra.

### Merge k Sorted Lists

#### 🧠 Why it works — two optimal strategies
Merging `k` lists of `N` total nodes naively (merge one-by-one) is O(N·k). Two ways to
reach **O(N log k)**:

1. **Min-heap of the `k` heads** (a **priority queue** that always yields the
   smallest remaining head). Always poll the global minimum, then push its
   successor. The heap never exceeds `k` entries → each of `N` nodes costs O(log k).
2. **Divide & conquer.** Pairwise-merge lists (k → k/2 → … → 1). `log k` rounds, each
   round touches all `N` nodes → O(N log k), using **O(1)** extra space when written
   iteratively (`O(log k)` call-stack space if written recursively, no heap).

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 23 — Merge k Sorted Lists, min-heap. Cross-link: 12-heaps-and-priority-queues.md
fun mergeKLists(lists: Array<ListNode?>): ListNode? {
    val minHeap = java.util.PriorityQueue<ListNode>(compareBy<ListNode> { it.`val` })
    for (node in lists) if (node != null) minHeap.add(node)
    val dummy = ListNode(0); var tail = dummy
    while (minHeap.isNotEmpty()) {
        val node = minHeap.poll() ?: break       // poll is nullable; queue was non-empty
        tail.next = node; tail = node
        node.next?.let { minHeap.add(it) }       // push the successor of what we took
    }
    return dummy.next
}
```

**⏱️** O(N log k) time; heap version O(k) space, iterative D&C version O(1) extra
space (`O(log k)` call-stack space if recursive). See
[heaps](12-heaps-and-priority-queues.md) for the priority-queue mechanics.

> 🏭 **Where this is actually used.** External sort of data larger than RAM, and
log-structured merge trees, merge sorted runs this way. OS process schedulers
and top-K feeds use the same "always take the current min" idea with a heap of
`k` heads.

> 📖 **Go deeper:** [merge sort](08-sorting-and-intervals.md#merge-sort) ·
> [heaps](12-heaps-and-priority-queues.md) ·
> [Java SE API](https://docs.oracle.com/en/java/javase/21/docs/api/index.html)

---

## ✂ Removal & restructuring

### Remove Nth Node From End — one pass, the gap technique

> 🌍 **Real-world analogy.** A queue at a ticket window. You send a friend `n + 1`
places ahead; when they walk out the door, you are standing immediately behind
the person who should leave, so you can tap that person's shoulder without
counting the whole queue.

#### 🧠 Why it works
You can't index from the end, but you can create a **fixed gap**. From a dummy,
advance `fast` by `n + 1` so that when both pointers later move together, `slow`
stays one node behind the target. When `fast` hits null, `slow` is the
predecessor — the dummy is why "remove the actual head" is not a special case.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 19 — Remove Nth Node From End of List (single pass)
fun removeNthFromEnd(head: ListNode?, n: Int): ListNode? {
    val dummy = ListNode(0); dummy.next = head
    var fast: ListNode? = dummy; var slow: ListNode? = dummy
    repeat(n + 1) { fast = fast?.next }          // open a gap of n+1 (so slow lands BEFORE target)
    while (fast != null) { fast = fast.next; slow = slow?.next }
    slow?.next = slow?.next?.next                // splice out the target
    return dummy.next
}
```

**Dry run** on `1→2→3→4→5`, `n = 2` (target = 4). Dummy `0` sits before 1.
`repeat(n + 1)` opens a gap of 3 so `slow` will land *before* the target.

| phase | dummy | slow | fast | list |
|---|---|---|---|---|
| start | 0 | 0 | 0 | `0→1→2→3→4→5` |
| after `repeat(3)` | 0 | 0 | 3 | gap of two real nodes between them |
| walk 1 | 0 | 1 | 4 | |
| walk 2 | 0 | 2 | 5 | |
| walk 3 | 0 | 3 | null | `fast` done; `slow` is predecessor of 4 |
| splice | 0 | 3 | null | `3.next = 5` → `0→1→2→3→5` |

Return `dummy.next` = `1→2→3→5`. ✓

**⏱️** O(n), one pass. The `n + 1` gap (not `n`) is the classic off-by-one — it lands
`slow` on the predecessor.

### Removing duplicates, partitioning, and reshaping

| Problem | LC | The move |
|---------|-----|----------|
| Remove Duplicates from Sorted List (keep one) | 83 | If `` current.`val` == current.next.`val` ``, skip the next; else advance |
| Remove Duplicates from Sorted List II (remove all dups) | 82 | **Dummy head**; when a run of duplicates is detected, splice the *entire* run |
| Remove duplicates from **unsorted** list | — | `HashSet` of seen values, O(n) time / O(n) space (no sort → need the set) |
| [Partition List](https://leetcode.com/problems/partition-list/) | 86 | **Two dummy lists** (`< x` and `≥ x`), append to each, then join |
| [Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) | 328 | Weave two chains (odd-indexed, even-indexed), reconnect |
| [Rotate List](https://leetcode.com/problems/rotate-list/) | 61 | Close into a **ring**, walk to new tail at `len − k%len`, break the ring |
| [Swap Nodes in Pairs](https://leetcode.com/problems/swap-nodes-in-pairs/) | 24 | Dummy head; relink each adjacent pair |
| [Remove Linked List Elements](https://leetcode.com/problems/remove-linked-list-elements/) | 203 | Dummy head; skip nodes equal to target |

**Partition List** shows the two-dummy pattern cleanly:

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 86 — Partition List: all nodes < x before all nodes >= x, order preserved
fun partition(head: ListNode?, x: Int): ListNode? {
    val lessDummy = ListNode(0); var less = lessDummy
    val greaterOrEqualDummy = ListNode(0); var greaterOrEqual = greaterOrEqualDummy
    var current = head
    while (current != null) {
        if (current.`val` < x) { less.next = current; less = current }
        else                   { greaterOrEqual.next = current; greaterOrEqual = current }
        current = current.next
    }
    greaterOrEqual.next = null                   // ⚠️ terminate — or you create a cycle
    less.next = greaterOrEqualDummy.next         // stitch the two chains
    return lessDummy.next
}
```

> ⚠️ **Forgetting `greaterOrEqual.next = null`** leaves the last "≥" node pointing back into the
> list → an infinite loop. Always terminate the tail when you rebuild from existing
> nodes.

**Rotate List** needs the modulo insight: rotating by `k` where `k > len` is the same
as rotating by `k % len`; connect tail→head into a ring, then break it `len − k%len`
nodes along.

> 🏭 **Where this is actually used.** Dropping the nth-oldest entry from a recency
list, or the nth-from-last request in a buffer, in one pass — the same splice an
LRU cache uses to unlink a node.

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [NeetCode · Linked List](https://neetcode.io/practice)

---

## 🪞 Palindrome linked list in O(1) space

### In one line
Find the middle, **reverse the second half**, compare the two halves node-by-node —
O(n) time, O(1) space.

> 🌍 **Real-world analogy.** Folding a strip of printed tickets in half to check both
halves match. You can only read the strip forwards, so you turn the back half
around first, then walk both halves together.

### 🧠 Why it works
You can't walk a singly linked list backwards, so you *make* a backward half by
reversing it in place (rewiring existing nodes). Comparing the front half against
the reversed back half detects a palindrome. No extra array is needed.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 234 — Palindrome Linked List, O(1) extra space
fun isPalindrome(head: ListNode?): Boolean {
    if (head?.next == null) return true
    fun reverse(start: ListNode?): ListNode? {
        var prev: ListNode? = null
        var current = start
        while (current != null) {
            val next = current.next
            current.next = prev
            prev = current
            current = next
        }
        return prev
    }

    // 1) find the middle (end of first half)
    var slow = head; var fast = head
    while (fast?.next?.next != null) {
        slow = slow?.next
        fast = fast.next?.next
    }
    // 2) reverse the second half
    val firstHalfEnd = slow!!
    val secondHead = reverse(firstHalfEnd.next)
    // 3) compare halves
    var first = head; var second = secondHead; var isPalindrome = true
    while (second != null) {
        if (first!!.`val` != second.`val`) { isPalindrome = false; break }
        first = first.next; second = second.next
    }
    // 4) restore the original links before returning
    firstHalfEnd.next = reverse(secondHead)
    return isPalindrome
}
```

**Dry run** on `1→2→3→2→1`:

Find end of first half (`fast?.next?.next`):

| step | slow | fast |
|---:|---|---|
| start | 1 | 1 |
| 1 | 2 | 3 |
| 2 | 3 | 1 |

`fast.next.next` is null → stop.

`firstHalfEnd = 3`. Reverse `2→1` → `secondHead = 1→2`.
Shape: `1→2→3` and `1→2`.

| first | second | equal? |
|---|---|---|
| 1 | 1 | yes |
| 2 | 2 | yes |
| 3 | null | stop |

Restore: reverse `1→2` back onto `firstHalfEnd.next`. Return `true`. ✓

> 🎤 **The real follow-up:** *"Your solution mutates the input — is that acceptable?"*
> Honest answer: temporary mutation is fine if you **restore** the list before
> returning (step 4), which this implementation does. If mutation is forbidden
> outright, fall back to O(n)
> space (copy values to an array, two-pointer check). Naming this trade-off unprompted
> scores points.

> 🏭 **Where this is actually used.** Validating a sequence that can only be read
forwards — a tape, a singly linked log — without copying it into an array.

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list)

---

## 🔗 Intersection of two lists

### In one line
Two pointers, each walking **its own list then the other**, meet at the intersection —
or at `null` together if there is none.

> 🌍 **Real-world analogy.** Two hiking trails that share the last stretch into town.
Walk your trail then your friend's, and they walk theirs then yours: both cover
the same total distance and meet at the junction — or at the car park if the
trails never join.

### 🧠 Why it works — why the switch terminates
Let list A have length `m = p + c` and B have `n = q + c`, where `c` is the shared
tail (`p` and `q` here are prefix *lengths*, not pointers). Pointer `pointerA` walks A
then B; `pointerB` walks B then A. Switching heads cancels the prefix-length
difference: each pointer is allowed to traverse the same combined path length
`m + n`. They may meet earlier (for example, when the heads are already the same),
but no later than the second pass they are aligned at the intersection. If there
is no intersection, both reach `null` together. No length pre-computation is
needed.

```mermaid
flowchart LR
    A1["a1"] --> A2["a2"] --> Cc["c1"] --> Cd["c2"] --> Ne["null"]
    B1["b1"] --> B2["b2"] --> B3["b3"] --> Cc
```

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 160 — Intersection of Two Linked Lists
fun getIntersectionNode(headA: ListNode?, headB: ListNode?): ListNode? {
    var pointerA = headA; var pointerB = headB
    while (pointerA !== pointerB) {              // reference equality, not value
        pointerA = if (pointerA == null) headB else pointerA.next  // switch list at the end
        pointerB = if (pointerB == null) headA else pointerB.next
    }
    return pointerA                              // the intersection node, or null
}
```

**⏱️** O(m + n) time, O(1) space, where `m` and `n` are the full list lengths.
Use **`!==`** (identity), never `!=` (value equality).

> 🏭 **Where this is actually used.** Finding a shared object in two ownership
chains; persistent lists that share a tail so two versions do not copy the
common suffix.

> 📖 **Go deeper:** [Linked list (Wikipedia)](https://en.wikipedia.org/wiki/Linked_list)

---

## 🎲 Copy list with random pointer

### In one line
Deep-copy a list where each node also has a `random` pointer to *any* node — either
with an O(n) **hashmap** (original → copy) or an O(1)-extra **interleaving** weave.

> 🌍 **Real-world analogy.** Photocopying a scavenger hunt: each original card has a
next-clue arrow and a random extra arrow. Slip a blank copy behind every original
first, then copy the random arrows — each copy sits immediately after its source,
so "the card after the original's random card" is the copy you want.

### 🧠 Why it works — two solutions

**Map solution (O(n) space):** first pass creates every copy and records
`original → copy` in a map; second pass wires each copy's `next` and `random` by
looking up the originals' targets in the map. Simple, always correct.

**Interleaving (O(1) extra):** the elegant one, in three passes:
1. **Weave** a copy after each original: `A → A' → B → B' → …` so each copy sits right
   after its source.
2. **Set randoms:** `copy.random = original.random.next` — because the copy of any node
   is always the node **right after** it.
3. **Unweave** into two separate lists, restoring the original.

```mermaid
flowchart LR
    A["A"] --> Ap["A'"] --> B["B"] --> Bp["B'"] --> C["C"] --> Cp["C'"]
    Ap -. "random = A.random.next" .-> Cp
```

```kotlin
// LC 138 — Copy List with Random Pointer, O(1) extra space (interleaving)
class Node(var `val`: Int) { var next: Node? = null; var random: Node? = null }

fun copyRandomList(head: Node?): Node? {
    if (head == null) return null
    // 1) weave copies in: A -> A' -> B -> B' -> ...
    var current: Node? = head
    while (current != null) {
        val copy = Node(current.`val`)
        copy.next = current.next; current.next = copy; current = copy.next
    }
    // 2) assign randoms: a copy's random is the node right after the original's random
    current = head
    while (current != null) {
        current.next?.random = current.random?.next
        current = current.next?.next
    }
    // 3) unweave: separate original and copy, restoring the original
    val dummy = Node(0); var copyTail = dummy; current = head
    while (current != null) {
        val copy = current.next!!
        current.next = copy.next                 // restore original
        copyTail.next = copy; copyTail = copy    // collect copy
        current = current.next
    }
    return dummy.next
}
```

**⏱️** Map: O(n) time, O(n) space. Interleaving: O(n) time, **O(1)** extra (besides the
output). The interleaving version is the "impress the interviewer" answer.

> 🏭 **Where this is actually used.** Deep-copying an object graph with aliasing
(extra pointers that are not the spine), so every link in the clone points
inside the clone.

> 📖 **Go deeper:** [NeetCode · Linked List](https://neetcode.io/practice)

---

## 🧠 Add two numbers, reorder, flatten

| Problem | LC | The idea |
|---------|-----|----------|
| [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | 2 | Digits stored **reversed** → add head-to-head with a `carry`, dummy head |
| [Add Two Numbers II](https://leetcode.com/problems/add-two-numbers-ii/) | 445 | Digits stored **forward** → push to two **stacks** (or reverse), add from least-significant |
| [Reorder List](https://leetcode.com/problems/reorder-list/) | 143 | Find middle → reverse second half → **merge alternately** |
| [Flatten a Multilevel Doubly Linked List](https://leetcode.com/problems/flatten-a-multilevel-doubly-linked-list/) | 430 | DFS: when a node has a `child`, splice the child list in before `next` (stack/recursion) |

**Reorder List** is a clean composition of three techniques you already have:

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 143 — Reorder List: L0→Ln→L1→Ln-1→...  (in place)
fun reorderList(head: ListNode?) {
    if (head?.next == null) return
    // 1) find end of first half
    var slow = head; var fast: ListNode? = head
    while (fast?.next?.next != null) { slow = slow?.next; fast = fast.next?.next }
    // 2) reverse second half
    var second = slow?.next; slow?.next = null
    var prev: ListNode? = null
    while (second != null) {
        val next = second.next
        second.next = prev
        prev = second
        second = next
    }
    // 3) merge the two halves alternately
    var first = head; var back = prev
    while (back != null) {
        val nextFirst = first!!.next
        val nextBack = back.next
        first.next = back
        back.next = nextFirst
        first = nextFirst
        back = nextBack
    }
}
```

**Add Two Numbers II** is the classic "you can't walk backwards, so use a stack"
insight — push both lists' digits onto stacks, pop together with a carry, and build the
result **prepending** each new digit.

### Add Two Numbers II — full walkthrough

**Paraphrased problem.** Two non-empty linked lists store one decimal digit per
node in normal left-to-right order. Return a new list for their sum without
changing the inputs.

For `7→2→4→3` plus `5→6→4`, the expected result is `7→8→0→7`.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

fun addTwoNumbersForward(first: ListNode?, second: ListNode?): ListNode? {
    // ArrayDeque as a stack: addLast / removeLast = last-in, first-out
    val stackA = ArrayDeque<Int>()
    val stackB = ArrayDeque<Int>()
    var currentA = first
    var currentB = second
    while (currentA != null) { stackA.addLast(currentA.`val`); currentA = currentA.next }
    while (currentB != null) { stackB.addLast(currentB.`val`); currentB = currentB.next }

    var carry = 0
    var head: ListNode? = null
    while (stackA.isNotEmpty() || stackB.isNotEmpty() || carry != 0) {
        val sum = (if (stackA.isEmpty()) 0 else stackA.removeLast()) +
            (if (stackB.isEmpty()) 0 else stackB.removeLast()) + carry
        val node = ListNode(sum % 10)
        node.next = head                 // prepend: digits are produced right-to-left
        head = node
        carry = sum / 10
    }
    return head
}
```

| Pop A | Pop B | Carry in → out | Digit | Result so far |
|---:|---:|---|---:|---|
| 3 | 4 | 0 → 0 | 7 | `7` |
| 4 | 6 | 0 → 1 | 0 | `0→7` |
| 2 | 5 | 1 → 0 | 8 | `8→0→7` |
| 7 | — | 0 → 0 | 7 | `7→8→0→7` |

Reversing both inputs can reduce auxiliary stack use, but then you must either
restore them or be allowed to mutate them. The stack version is `O(m+n)` time and
`O(m+n)` extra space, preserves the inputs, and makes the right-to-left addition
explicit.

### Flatten a multilevel doubly linked list — full walkthrough

Each node has `prev` and `next` (**doubly linked** — walk either way) and an
optional `child` list. The output must be one doubly linked list in depth-first
order, with every `child` set to null.

For `1↔2↔3`, where node `2` has child `7↔8`, the expected order is
`1↔2↔7↔8↔3`.

```kotlin
class MultiNode(var value: Int) {
    var prev: MultiNode? = null
    var next: MultiNode? = null
    var child: MultiNode? = null
}

fun flatten(head: MultiNode?): MultiNode? {
    if (head == null) return null
    val stack = ArrayDeque<MultiNode>()
    stack.addLast(head)
    var prev: MultiNode? = null

    while (stack.isNotEmpty()) {
        val current = stack.removeLast()
        prev?.next = current
        current.prev = prev

        current.next?.let { stack.addLast(it) }   // save sibling first
        current.child?.let { stack.addLast(it) }  // child pops first: depth-first order
        current.child = null
        prev = current
    }
    head.prev = null
    return head
}
```

| Pop | Push for later | Link created | Flat prefix |
|---|---|---|---|
| 1 | 2 | start at 1 | `1` |
| 2 | 3, then child 7 | `1↔2` | `1↔2` |
| 7 | 8 | `2↔7` | `1↔2↔7` |
| 8 | none | `7↔8` | `1↔2↔7↔8` |
| 3 | none | `8↔3` | `1↔2↔7↔8↔3` |

The crucial trick is saving `next` before the child is processed. With a
**last-in, first-out (LIFO)** stack, push `next` first and `child` second so the
child is visited next. Each node is pushed and popped once: `O(n)` time and
`O(d)` auxiliary space, where `d` is the number of deferred sibling lists
(at most `O(n)`).

> 🏭 **Where this is actually used.** Digit lists are interview-sized big-integer
arithmetic. Flattening a child pointer is the same splice as expanding a nested
document spine; DFS of this shape is also how garbage collectors mark reachable
objects.

> 📖 **Go deeper:** [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/) ·
> [Kotlin standard library](https://kotlinlang.org/api/latest/jvm/stdlib/)

> 🔗 **Why would production systems ever choose linked nodes over cache-friendly arrays?** Because a doubly linked node can be spliced out of the middle of a queue in `O(1)` time *if you already hold a direct reference to it*. Pairing a `HashMap` with a doubly linked list unlocks `O(1)` lookup *and* `O(1)` recency reordering.

---

## 💾 LRU Cache — doubly linked list + hashmap

### In one line
Get and put in **O(1)** by combining a **hashmap** (key → node, for instant lookup)
with a **doubly linked list** (recency order: instant move-to-front, and
**cache eviction** — dropping the least-recent entry to make room — from the tail).

### 🌍 Real-world analogy
A stack of documents on your desk: whenever you use one, you put it back **on top**;
when the desk overflows, you toss the one at the **bottom** (least recently touched).
The hashmap is your memory of *where* each document sits so you never search the pile.

### 🧠 Why it works — why *both* structures are needed
Neither structure alone is O(1) for the job:
- A hashmap gives O(1) lookup but has **no order** → can't find the least-recently-used.
- A linked list keeps order but has **O(n) lookup** → can't find a key fast.

Together: the map finds the node in O(1); the doubly linked list lets you unlink
that node in O(1) (you need `prev` to splice, which a *singly* linked list can't
give you) and reinsert it at the front. Eviction is "remove the node before the
dummy tail." **Dummy head *and* dummy tail** kill every boundary case.

```mermaid
flowchart LR
    HEAD["head (dummy)"] <--> M["MRU node"] <--> Dots["..."] <--> L["LRU node"] <--> TAIL["tail (dummy)"]
    MAP["HashMap key→node"] -. "O(1) lookup" .-> M
    MAP -. .-> L
```

```kotlin
// LC 146 — LRU Cache. All operations O(1).
class LRUCache(private val capacity: Int) {
    private class Node(val key: Int, var value: Int) {
        var prev: Node? = null
        var next: Node? = null
    }
    private val map = HashMap<Int, Node>()
    private val head = Node(0, 0)                 // dummy: MRU side
    private val tail = Node(0, 0)                 // dummy: LRU side
    init { head.next = tail; tail.prev = head }

    private fun unlink(node: Node) {              // O(1) splice-out (needs prev → doubly linked)
        node.prev!!.next = node.next
        node.next!!.prev = node.prev
    }
    private fun pushFront(node: Node) {           // insert right after head (most recent)
        node.next = head.next; node.prev = head
        head.next!!.prev = node
        head.next = node
    }

    fun get(key: Int): Int {
        val node = map[key] ?: return -1
        unlink(node); pushFront(node)             // touch → move to front
        return node.value
    }

    fun put(key: Int, value: Int) {
        map[key]?.let { it.value = value; unlink(it); pushFront(it); return }
        val node = Node(key, value)
        map[key] = node; pushFront(node)
        if (map.size > capacity) {                // evict LRU = node just before tail
            val leastRecent = tail.prev!!
            unlink(leastRecent); map.remove(leastRecent.key) // remove from BOTH structures
        }
    }
}
```

**Dry run** of `get(1)` when the list is `head ⇄ 2 ⇄ 1 ⇄ tail` (1 is LRU):

| step | `node.prev` | `node.next` | list |
|---|---|---|---|
| map hits key 1 | 2 | tail | `head ⇄ 2 ⇄ 1 ⇄ tail` |
| after `unlink(node)` | 2 | tail | `head ⇄ 2 ⇄ tail` |
| after `pushFront(node)` | head | 2 | `head ⇄ 1 ⇄ 2 ⇄ tail` |

Return `node.value` = `1`. ✓ Overflow eviction is the mirror image: `leastRecent = tail.prev`, then `unlink(leastRecent)` and `map.remove(leastRecent.key)`.

> 💡 **The "cheat" answer — `LinkedHashMap`:** Java's `LinkedHashMap` already maintains
> access order and exposes an eviction hook. It's a legitimate O(1) solution:

```kotlin
class LRUCache(private val capacity: Int) {
    private val cache = object : java.util.LinkedHashMap<Int, Int>(capacity, 0.75f, true) { // access-order = true
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>?) = size > capacity
    }
    fun get(key: Int) = cache.getOrDefault(key, -1)
    fun put(key: Int, value: Int) { cache[key] = value }
}
```

> ⚠️ **But interviewers almost always want the manual hashmap-plus-DLL version** — the
> `LinkedHashMap` trick proves you know the library, not that you understand *why* it's
> O(1). Lead with the manual build; offer `LinkedHashMap` as "and in production I'd just
> use this." The frequency variant, **least frequently used (LFU) Cache** (LC 460),
> needs a frequency-bucketed structure — see
> [20 · Advanced Data Structures](20-advanced-data-structures.md).

> 🏭 **Where this is actually used.** Recency-ordered eviction is the shape behind browser,
operating-system page and in-memory caches — but exact LRU is often too costly to
maintain, so hardware caches typically use pseudo-LRU or random replacement, and Redis's
`allkeys-lru` samples a few candidates to approximate it alongside several other
configurable policies.

> 📖 **Go deeper:** [Java SE API](https://docs.oracle.com/en/java/javase/21/docs/api/index.html) ·
> [20 · Advanced Data Structures](20-advanced-data-structures.md)

---

## 🧮 Sort a linked list — bottom-up merge sort

### In one line
Sort in **O(n log n)** with **O(1)** extra space using *bottom-up* merge sort — split
into runs of size 1, 2, 4, … and merge pairs on each pass.

> 🌍 **Real-world analogy.** Sorting a long row of envelopes by repeatedly merging
neighbouring sorted piles: first singles into pairs, then pairs into fours, until
one pile remains. You never jump to a random envelope — you only look at the
front of each pile.

### 🧠 Why it works — and why quicksort is the wrong tool
Merge sort needs only **sequential access** and a **splice merge** — both natural on a
list — and the *bottom-up* form avoids the recursion stack, giving true O(1) extra
space. Each pass doubles the run size and touches all `n` nodes; there are `log n`
passes → **O(n log n)**.

**Why not quicksort on a list?**
- Quicksort thrives on **random access** to pick a pivot and partition — a list has
  none, so pivot selection degrades and partitioning becomes awkward pointer surgery.
- Its **O(n²)** worst case has no cheap mitigation here (no easy median-of-three).
- Merge sort is **stable** and has a **guaranteed** bound — strictly better for lists.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 148 — Sort List: bottom-up merge sort, O(n log n) time, O(1) extra space
fun sortList(head: ListNode?): ListNode? {
    if (head?.next == null) return head
    var n = 0; var node = head
    while (node != null) { n++; node = node.next } // length (`n` = node count)

    val dummy = ListNode(0); dummy.next = head
    var size = 1
    while (size < n) {                           // merge runs of 1, 2, 4, ...
        var prev: ListNode? = dummy
        var current = dummy.next
        while (current != null) {
            val left = current
            val right = split(left, size)        // detach first `size` nodes as left
            current = split(right, size)         // detach next `size` as right; current = rest
            prev = mergeInto(prev!!, left, right) // merge left+right after prev, return new tail
        }
        size *= 2
    }
    return dummy.next
}

// detach the first `size` nodes of `start`, return the head of the REMAINDER
private fun split(start: ListNode?, size: Int): ListNode? {
    var node = start
    repeat(size - 1) { if (node == null) return@repeat; node = node?.next }
    val rest = node?.next
    node?.next = null                            // cut
    return rest
}

// merge two sorted runs after `prev`; return the tail node of the merged run
private fun mergeInto(prev: ListNode, leftHead: ListNode?, rightHead: ListNode?): ListNode {
    var left = leftHead; var right = rightHead; var tail = prev
    while (left != null && right != null) {
        if (left.`val` <= right.`val`) { tail.next = left; left = left.next }
        else                           { tail.next = right; right = right.next }
        tail = tail.next!!
    }
    tail.next = left ?: right
    while (tail.next != null) tail = tail.next!!  // advance to the true tail
    return tail
}
```

**Dry run** on `4→2→1→3` (`n = 4`):

`size = 1` — merge adjacent singles:
- `left = 4`, `right = 2`, `current` (rest) = `1→3`. `mergeInto` picks 2 then 4.
- `left = 1`, `right = 3`, rest = null. Merge → `1→3`.
Shape: `2→4→1→3`.

`size = 2` — merge the two pairs:
- `left = 2→4`, `right = 1→3`, rest = null.

| tail | left | right | pick |
|---|---|---|---|
| dummy | 2 | 1 | 1 |
| 1 | 2 | 3 | 2 |
| 2 | 4 | 3 | 3 |
| 3 | 4 | null | attach 4 |

Shape: `1→2→3→4`. `size = 4` is not `< n`, stop. Return `dummy.next` = `1→2→3→4`. ✓

**⏱️** O(n log n) time, **O(1)** extra space (no recursion). The top-down recursive
merge sort is easier to write but uses O(log n) stack — mention both; bottom-up is the
O(1)-space answer.

> 🏭 **Where this is actually used.** External sort of data larger than RAM, and
log-structured merge trees, merge sorted runs bottom-up for the same reason a
linked list cannot cheaply pivot.

> 📖 **Go deeper:** [merge sort](08-sorting-and-intervals.md#merge-sort) ·
> [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/)

---

## 📋 Problem set — Linked Lists

Order: easy → hard. ⭐ = must-do.

### 🧩 Worked: 1. Reverse Linked List ⭐

🔗 **[LeetCode 206 · Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/)** — *Easy*

**Easy · the atom of linked-list manipulation — half the harder problems call it.**

> 🌍 **Real-world framing:** Rewinding a chain of undo steps so the last action is visited first.

- **Restate:** reverse the direction of every `next` pointer.
- **Expected answer:** return the new head while reusing the original nodes. For
  `1→2→3→null`, return a head representing `3→2→1→null`.
- **Trigger:** "reverse", or any problem that needs to walk backwards (palindrome,
  add-two-numbers-II, reorder).
- **Brute force:** copy values into a list, rebuild reversed — O(n) time **and** O(n)
  space.
- **Key insight:** flip links in place with three pointers; **save `next` before
  overwriting it**.
- **Solution / dry run / complexity:** see
  [iterative three-pointer reverse](#reverse-a-linked-list--iterative-three-pointer).
  O(n) / O(1).
- **Variants:** **Reverse Linked List II** (92) reverses only positions `left..right`,
  not the whole list. **Reverse Nodes in k-Group** (25) reverses every block of `k`
  and leaves a short tail. **Swap Nodes in Pairs** (24) is the `k = 2` case.

---

### 🧩 Worked: 2. Linked List Cycle II ⭐

🔗 **[LeetCode 142 · Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/)** — *Medium*

**Medium · Floyd's algorithm and the `F ≡ b (mod C)` proof — a genuine reasoning test.**

> 🌍 **Real-world framing:** Finding the exact corrupted block where an allocator free-list starts looping infinitely.

- **Restate:** return the node where a cycle begins, or null.
- **Expected answer:** the actual entrance **node reference**, not its value or
  index; return `null` for an acyclic list.
- **Trigger:** "cycle", "loop", "does it terminate", "where does the loop start".
- **Brute force:** a `HashSet` of visited nodes; first repeat is the entrance — O(n)
  time / **O(n) space**.
- **Key insight:** fast/slow meet inside the loop; because `F ≡ b (mod C)`, setting
  `start = head` and stepping `start` and `slow` by one lands them on the entrance —
  **O(1) space**.
- **Solution / proof / complexity:** see
  [Detect a Cycle](#detect-a-cycle--and-prove-where-it-starts). O(n) / O(1).
- **Variants:** **Linked List Cycle** (141) only asks whether they meet, not where.
  **Find the Duplicate Number** (287) runs Floyd on the *implicit* list `i → nums[i]`.
  Cycle length: freeze one pointer after the meeting and count steps until it returns.

---

### 🧩 Worked: 3. Merge Two Sorted Lists ⭐

🔗 **[LeetCode 21 · Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/)** — *Easy*

**Easy · the splice-with-a-dummy-head pattern, and the atom of merge-k and sort-list.**

> 🌍 **Real-world framing:** Merging two chronological wait-lists into one unified queue without reallocating entries.

- **Restate:** interleave two sorted lists into one sorted list.
- **Expected answer:** the head of one non-decreasing chain, normally reusing the
  input nodes. `1→2→4` and `1→3→4` become `1→1→2→3→4→4`.
- **Trigger:** "merge sorted", "combine two ordered sequences."
- **Brute force:** dump both into an array, sort, rebuild — O((m+n) log(m+n)), throws
  away the existing order.
- **Key insight:** the next output is the smaller of the two heads; a **dummy head**
  removes the first-node special case.
- **Solution / complexity:** see
  [Merge Two Sorted Lists](#merge-two-sorted-lists). O(m+n) / O(1).

**Dry run** merging `1→2→4` and `1→3→4`:

| first | second | pick | result so far |
|---|---|------|---------------|
| 1 | 1 | first (≤) | 1 |
| 2 | 1 | second | 1→1 |
| 2 | 3 | first | 1→1→2 |
| 4 | 3 | second | 1→1→2→3 |
| 4 | 4 | first | 1→1→2→3→4 |
| — | 4 | attach rest | 1→1→2→3→4→4 |

- **Variants:** **Merge k Sorted Lists** (23) generalises to `k` heads via a size-`k`
  heap or pairwise divide-and-conquer (`O(1)` extra space iteratively, `O(log k)`
  call-stack space recursively). **Sort List** (148) builds the sorted runs itself, then merges.
  **Merge Sorted Array** (88) uses the same "smaller head" invariant on arrays.

---

### 🧩 Worked: 4. Remove Nth Node From End of List ⭐

🔗 **[LeetCode 19 · Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/)** — *Medium*

**Medium · the fixed-gap two-pointer, done in a single pass.**

> 🌍 **Real-world framing:** Dropping the nth-from-last track in a streaming playlist without buffering or counting the playlist twice.

- **Restate:** delete the n-th node counting from the tail.
- **Expected answer:** return the possibly changed head. For
  `1→2→3→4→5` with `n=2`, return `1→2→3→5`.
- **Trigger:** "n-th from the end", "one pass", "without computing the length."
- **Brute force:** pass one counts length `L`; pass two walks to `L − n` and unlinks —
  correct but two passes.
- **Key insight:** advance `fast` by `n + 1` first, then move both until `fast` is
  null; `slow` stops on the predecessor. A **dummy head** covers "remove the head."
- **Solution / complexity:** see
  [Remove Nth Node From End](#remove-nth-node-from-end--one-pass-the-gap-technique).
  O(n), one pass.

**Dry run** on `1→2→3→4→5, n=2` (target = node `4`): open gap `n+1 = 3` → `fast` on
`3`; advance together → `fast` null when `slow` on `3`; `slow.next = slow.next.next`
skips `4`. Result `1→2→3→5`.

- **Variants:** **Middle of the Linked List** (876) uses fast/slow to *return* the
  middle, not delete it. **Delete Node in a Linked List** (237) gives you only the
  target node — copy the next node's value over it and skip `next`. **Delete the
  Middle Node** (2095) finds the middle, then splices it out.

---

### 🧩 Worked: 5. LRU Cache ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium*

**Medium · the #1 linked-list *systems* problem in big-tech loops.**

> 🌍 **Real-world framing:** The eviction policy behind CPU caches, Redis/Memcached, and browser tabs you have not touched lately.

- **Restate:** a fixed-capacity key→value cache with **O(1)** get/put that evicts the
  least-recently-used key on overflow.
- **Expected answer:** implement observable cache operations, not return one final
  list. `get` returns the value or `-1`; every successful `get` and every `put`
  refreshes recency, and overflow evicts exactly one least-recent key.
- **Trigger:** "O(1) get and put", "evict least recently used", "design a cache."
- **Brute force:** a list scanned for recency → O(n) per op; or a map plus a timestamp
  scanned for the min → O(n) eviction.
- **Key insight:** **hashmap (O(1) find) + doubly linked list (O(1) reorder/evict)**;
  dummy head & tail remove edge cases.
- **Solution / complexity:** see
  [LRU Cache](#-lru-cache--doubly-linked-list--hashmap). O(1) all ops, O(capacity)
  space.

**Operation trace, capacity = 2** (`MRU → LRU`):

| Operation | Return | Recency order | Map keys | Eviction |
|---|---:|---|---|---|
| `put(1,1)` | — | `1` | `{1}` | — |
| `put(2,2)` | — | `2 → 1` | `{1,2}` | — |
| `get(1)` | `1` | `1 → 2` | `{1,2}` | — |
| `put(3,3)` | — | `3 → 1` | `{1,3}` | key `2` |
| `get(2)` | `-1` | `3 → 1` | `{1,3}` | — |

The map finds a node; unlink + push-front updates recency; overflow removes the
node before the dummy tail from **both** the list and map.
- **Variants:** **LFU Cache** (460 → [advanced structures](20-advanced-data-structures.md))
  evicts the *least frequently used* key, so it needs frequency buckets, not just
  recency. The `LinkedHashMap` one-liner is the library form of this recency list.
  **Design Browser History** (1472) uses a doubly linked list (or two stacks) for
  back/forward, with no eviction.

---

### 🧩 Worked: 6. Copy List with Random Pointer

🔗 **[LeetCode 138 · Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/)** — *Medium*

**Medium · the O(1)-extra interleaving weave — a memorable "aha".**

> 🌍 **Real-world framing:** Cloning a document with internal cross-references so every link in the copy points inside the copy rather than back to the original.

- **Restate:** deep-copy a list whose nodes each have an extra pointer to any node.
- **Expected answer:** a new head whose reachable nodes are all newly allocated,
  with `next` and `random` relationships matching the original by structure. No
  copied pointer may reference an original node.
- **Trigger:** "random pointer", "deep copy", "clone with arbitrary links."
- **Brute force / first solution:** hashmap `original → copy`, two passes — O(n) time,
  **O(n) space**.
- **Key insight:** weave each copy directly after its original so `copy.random =
  original.random.next` needs no map; then unweave — **O(1) extra**.
- **Solution / complexity:** see
  [Copy List with Random Pointer](#-copy-list-with-random-pointer). O(n) time, O(1)
  extra.
- **Variants:** **Clone Graph** (133) uses the same `original → copy` map, but on a
  graph rather than a linear list. A multilevel list adds a `child` pointer and is
  flattened by DFS splice (this chapter).

---

### The rest — drill these

#### [876 · Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) ⭐ — Easy

- **What it asks.** Given the head of a singly linked list, return the middle
  node; for even length, return the second middle.
- **Signal.** "Find the middle" with no other restructuring.
- **Approach.** `slow` steps one node, `fast` steps two. When `fast` can no
  longer move, it has covered the whole list and `slow` has covered half —
  that is why they land on the middle. The loop condition
  `fast?.next != null` is what picks the *second* middle on even length;
  a split for palindrome/reorder wants the end of the first half instead.
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Decide which middle you need before writing the loop.

#### [141 · Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) ⭐ — Easy

- **What it asks.** Given the head of a linked list, return whether it
  contains a cycle.
- **Signal.** "Has a loop?" / "does it terminate?" — boolean, not the
  entrance.
- **Approach.** If the list is acyclic, `fast` hits null. If there is a
  cycle, `fast` laps `slow` inside the loop and they meet: two runners on
  a track, one twice as fast, must collide. Meeting proves a cycle; you
  do not need Floyd's second phase unless the question asks *where*.
- **Complexity.** O(n) time, O(1) space.

#### [83 · Remove Duplicates from Sorted List](https://leetcode.com/problems/remove-duplicates-from-sorted-list/) — Easy

- **What it asks.** Given a sorted linked list, delete duplicates so each
  value appears once.
- **Signal.** Sorted dedupe, keep one.
- **Approach.** Sorted order puts equal values next to each other, so it
  is enough to look at `current` and `current.next`. When they match, skip
  `current.next`; when they differ, advance `current`. One pass rewires the list
  into unique adjacent values without extra storage.
- **Complexity.** O(n) time, O(1) space.

#### [234 · Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) ⭐ — Easy

- **What it asks.** Given the head of a singly linked list, return whether
  its values form a palindrome.
- **Signal.** "Is it a palindrome?" plus an O(1)-space follow-up.
- **Approach.** A singly linked list has no backwards pointer, so reverse
  the second half in place after finding the middle. Front-to-back on the
  first half then matches back-to-front on the original. Restore the
  reversed half before returning if mutation must be temporary.
- **Complexity.** O(n) time, O(1) extra space.

#### [160 · Intersection of Two Linked Lists](https://leetcode.com/problems/intersection-of-two-linked-lists/) ⭐ — Easy

- **What it asks.** Given two list heads, return the node at which they
  intersect, or null if they do not.
- **Signal.** "Where do they merge?" — node identity, not equal values.
- **Approach.** Let the prefixes differ in length. `pointerA` walks A then B;
  `pointerB` walks B then A. Both are allowed `m + n` steps, so the prefix
  gap cancels and they share the tail alignment — they meet at the
  intersection, or at null together if there is none.
- **Complexity.** O(m+n) time, O(1) space.
- **Watch out.** Compare with `!==` (same object), never `!=` on `` `val` ``.

#### [2 · Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) ⭐ — Medium

- **What it asks.** Given two lists of digits stored in reverse order, return
  the list that represents their sum.
- **Signal.** Digit lists, least-significant digit at the head.
- **Approach.** Because the head is already the ones place, schoolbook
  addition runs head-to-head: add both digits plus `carry`, emit
  `sum % 10`, keep `sum / 10`. A dummy head absorbs a possible extra
  carry node with no first-element special case.
- **Complexity.** O(max(m, n)) time, O(1) extra space.

#### [328 · Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) — Medium

- **What it asks.** Group odd-indexed nodes together, then even-indexed
  nodes, preserving relative order inside each group.
- **Signal.** Regroup by index parity, not by value.
- **Approach.** Weave two chains while walking once: each hop of two
  keeps odd nodes on one chain and even on the other, so order inside
  each chain never changes. Join the odd tail to the even head. Index
  parity is a structural property — values are irrelevant.
- **Complexity.** O(n) time, O(1) space.

#### [82 · Remove Duplicates from Sorted List II](https://leetcode.com/problems/remove-duplicates-from-sorted-list-ii/) — Medium

- **What it asks.** Given a sorted linked list, delete every node whose
  value appears more than once, leaving only distinct values.
- **Signal.** Remove *all* duplicate runs, not "keep one".
- **Approach.** A dummy head covers a run that includes the real head.
  When `current.next` starts a streak of equal values, walk to the end of
  that streak and splice the *entire* run out — keeping one would be
  LC 83, which this is not.
- **Complexity.** O(n) time, O(1) space.

#### [86 · Partition List](https://leetcode.com/problems/partition-list/) — Medium

- **What it asks.** Given a list and a value `x`, reorder so every node
  `< x` comes before every node `≥ x`, preserving relative order.
- **Signal.** Reorder around a value, stable on each side.
- **Approach.** Append each node to one of two dummy lists (`< x` and
  `≥ x`). Stable append keeps original order inside each side; joining
  `less` to `greaterOrEqual` puts the cut in the right place. Terminate the `≥`
  tail or a leftover `next` points back into the list and you have a
  cycle.
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** `greaterOrEqual.next = null` is mandatory.

#### [61 · Rotate List](https://leetcode.com/problems/rotate-list/) — Medium

- **What it asks.** Rotate the list to the right by `k` places.
- **Signal.** Rotate right by `k`, possibly `k > length`.
- **Approach.** Rotating by a full length is a no-op, so the true shift
  is `k % len`. Close tail→head into a ring, then break it
  `len − k%len` nodes along: that cut is the new tail, and the next
  node is the new head.
- **Complexity.** O(n) time, O(1) space.

#### [143 · Reorder List](https://leetcode.com/problems/reorder-list/) ⭐ — Medium

- **What it asks.** Reorder in place to `L0→Ln→L1→Ln-1→…`.
- **Signal.** Interleave front with back.
- **Approach.** Find the middle, reverse the second half, then merge
  alternately. Reversing the back half turns `Ln, Ln-1, …` into a
  forward list, so the interleave is the same splice as merge-two but
  taking turns rather than comparing values.
- **Complexity.** O(n) time, O(1) extra space.

#### [148 · Sort List](https://leetcode.com/problems/sort-list/) ⭐ — Medium

- **What it asks.** Sort a linked list in O(n log n) time and O(1) extra
  space.
- **Signal.** "Sort in O(n log n), O(1) space" on a list.
- **Approach.** Lists have sequential access and O(1) splice, which is
  exactly merge sort. Bottom-up starts with runs of size 1 and doubles:
  `log n` passes, each touching all `n` nodes, and no recursion stack
  — that is why the extra space is O(1). Quicksort wants random access
  a list does not have.
- **Complexity.** O(n log n) time, O(1) extra space.

#### [25 · Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) ⭐ — Hard

- **What it asks.** Reverse the list `k` nodes at a time; a leftover
  tail shorter than `k` stays as-is.
- **Signal.** Reverse in blocks of `k`.
- **Approach.** First count `k` nodes; if you run out, return `head`
  unchanged — that is why the tail is not reversed. Otherwise the
  three-pointer reverse flips exactly those `k` nodes, the old `head`
  is now the group's tail, and it links to the recursively reversed
  rest. The shown recursion uses `O(n/k)` stack; an iterative
  dummy-head version is O(1) extra space.
- **Complexity.** O(n) time, O(n/k) stack in the version shown.

#### [23 · Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) ⭐ — Hard

- **What it asks.** Merge `k` sorted linked lists into one sorted list.
- **Signal.** `k` ordered lists, not two.
- **Approach.** The next output is always the smallest remaining head.
  A min-heap of the `k` heads makes each of `N` nodes cost O(log k).
  Pairwise divide-and-conquer does `log k` rounds that each touch all
  `N` nodes — same O(N log k) time, using `O(1)` extra space when written
  iteratively (`O(log k)` call-stack space if written recursively).
  Naive one-by-one merge is O(N·k).
- **Complexity.** O(N log k) time; O(k) space with a min-heap, or `O(1)` extra space with iterative pairwise merge (`O(log k)` stack if recursive).

> ⭐ **Study order:** Reverse List → Middle & Cycle (fast/slow) → Merge Two → Remove
> Nth → LRU Cache. That sequence walks you through **three-pointer reverse**, **fast &
> slow**, **dummy-head splice**, **gap two-pointer**, and **node+hashmap**; add the
> **two-list partition** from Partition List (86) and you have the six techniques
> every other problem in this chapter is built from.

---

## 📚 References & further reading

**Deep dives**
- [Linked list (Wikipedia)](https://en.wikipedia.org/wiki/Linked_list) — singly / doubly / circular variants and their trade-offs.
- [Cycle detection (Wikipedia)](https://en.wikipedia.org/wiki/Cycle_detection) — Floyd's tortoise-and-hare with the proof of why the pointers meet.
- [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/) — reference implementations and iterator design.

**Visualise it**
- [VisuAlgo · Linked List](https://visualgo.net/en/list) — insert / delete / reverse with the pointer rewiring shown.

**Practice**
- [NeetCode · Linked List](https://neetcode.io/practice) — reversal, merge, cycle and deep-copy patterns.
- [CSES · Problem Set](https://cses.fi/problemset/) — pointer-manipulation drills.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 2 | [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | [AlgoMonster #2](https://algo.monster/liteproblems/2) | Medium | ⭐ Drill — reverse-order digit addition with carry and dummy head |
| 19 | [Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/) | [AlgoMonster #19](https://algo.monster/liteproblems/19) | Medium | ⭐ 🧩 Worked — dummy head + fixed `n + 1` pointer gap |
| 21 | [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) | [AlgoMonster #21](https://algo.monster/liteproblems/21) | Easy | ⭐ 🧩 Worked — dummy-head two-list splice |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | [AlgoMonster #23](https://algo.monster/liteproblems/23) | Hard | ⭐ Drill + template — size-k min-heap or iterative pairwise merge |
| 24 | [Swap Nodes in Pairs](https://leetcode.com/problems/swap-nodes-in-pairs/) | [AlgoMonster #24](https://algo.monster/liteproblems/24) | Medium | Reshaping table + variant of 206 — pairwise pointer swap (`k = 2`) |
| 25 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | [AlgoMonster #25](https://algo.monster/liteproblems/25) | Hard | ⭐ Drill + template — count `k` ahead, then three-pointer block reverse |
| 61 | [Rotate List](https://leetcode.com/problems/rotate-list/) | [AlgoMonster #61](https://algo.monster/liteproblems/61) | Medium | Drill — close tail to head into a ring and cut at `len − k % len` |
| 82 | [Remove Duplicates from Sorted List II](https://leetcode.com/problems/remove-duplicates-from-sorted-list-ii/) | [AlgoMonster #82](https://algo.monster/liteproblems/82) | Medium | Drill — dummy head splicing out entire duplicate runs |
| 83 | [Remove Duplicates from Sorted List](https://leetcode.com/problems/remove-duplicates-from-sorted-list/) | [AlgoMonster #83](https://algo.monster/liteproblems/83) | Easy | Drill — single-pass adjacent duplicate skip |
| 86 | [Partition List](https://leetcode.com/problems/partition-list/) | [AlgoMonster #86](https://algo.monster/liteproblems/86) | Medium | Drill + template — two dummy chains (`< x` and `≥ x`) joined cleanly |
| 88 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | [AlgoMonster #88](https://algo.monster/liteproblems/88) | Easy | Variant of 21 — array merge contrast |
| 92 | [Reverse Linked List II](https://leetcode.com/problems/reverse-linked-list-ii/) | [AlgoMonster #92](https://algo.monster/liteproblems/92) | Medium | Variant of 206 — dummy head + in-place reversal on `left..right` |
| 133 | [Clone Graph](https://leetcode.com/problems/clone-graph/) | [AlgoMonster #133](https://algo.monster/liteproblems/133) | Medium | Variant of 138 — `original → copy` map generalised to arbitrary graphs |
| 138 | [Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | [AlgoMonster #138](https://algo.monster/liteproblems/138) | Medium | 🧩 Worked — three-pass O(1)-space node weaving |
| 141 | [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) | [AlgoMonster #141](https://algo.monster/liteproblems/141) | Easy | ⭐ Drill — Floyd tortoise-and-hare meeting check |
| 142 | [Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/) | [AlgoMonster #142](https://algo.monster/liteproblems/142) | Medium | ⭐ 🧩 Worked — Floyd two-phase cycle-entrance detection |
| 143 | [Reorder List](https://leetcode.com/problems/reorder-list/) | [AlgoMonster #143](https://algo.monster/liteproblems/143) | Medium | ⭐ Drill + template — split middle, reverse second half, alternate-merge |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | ⭐ 🧩 Worked — HashMap + doubly linked list with sentinel ends |
| 148 | [Sort List](https://leetcode.com/problems/sort-list/) | [AlgoMonster #148](https://algo.monster/liteproblems/148) | Medium | ⭐ Drill + template — bottom-up run-doubling merge sort in O(1) space |
| 160 | [Intersection of Two Linked Lists](https://leetcode.com/problems/intersection-of-two-linked-lists/) | [AlgoMonster #160](https://algo.monster/liteproblems/160) | Easy | ⭐ Drill + template — head-switching two-pointer length equalisation |
| 203 | [Remove Linked List Elements](https://leetcode.com/problems/remove-linked-list-elements/) | [AlgoMonster #203](https://algo.monster/liteproblems/203) | Easy | Dummy-head template + table — uniform predecessor unlink including head |
| 206 | [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | [AlgoMonster #206](https://algo.monster/liteproblems/206) | Easy | ⭐ 🧩 Worked — three-pointer in-place link reversal |
| 234 | [Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) | [AlgoMonster #234](https://algo.monster/liteproblems/234) | Easy | ⭐ Drill + template — fast/slow middle + reversed second-half comparison |
| 237 | [Delete Node in a Linked List](https://leetcode.com/problems/delete-node-in-a-linked-list/) | [AlgoMonster #237](https://algo.monster/liteproblems/237) | Medium | Variant of 19 — overwrite value from `next` and bypass `next` |
| 287 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | [AlgoMonster #287](https://algo.monster/liteproblems/287) | Medium | Variant of 142 — Floyd cycle entrance on implicit `i → nums[i]` chain |
| 328 | [Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) | [AlgoMonster #328](https://algo.monster/liteproblems/328) | Medium | Drill — weave odd-index and even-index chains in place |
| 430 | [Flatten a Multilevel Doubly Linked List](https://leetcode.com/problems/flatten-a-multilevel-doubly-linked-list/) | [AlgoMonster #430](https://algo.monster/liteproblems/430) | Medium | Flatten template — splice child chain between `node` and `node.next` |
| 445 | [Add Two Numbers II](https://leetcode.com/problems/add-two-numbers-ii/) | [AlgoMonster #445](https://algo.monster/liteproblems/445) | Medium | Add-numbers template — two digit stacks + front insertion |
| 460 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) | [AlgoMonster #460](https://algo.monster/liteproblems/460) | Hard | Variant of 146 — frequency-bucketed doubly linked lists |
| 876 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | [AlgoMonster #876](https://algo.monster/liteproblems/876) | Easy | ⭐ Drill + template — fast/slow pointer landing on second middle |
| 1472 | [Design Browser History](https://leetcode.com/problems/design-browser-history/) | [AlgoMonster #1472](https://algo.monster/liteproblems/1472) | Medium | Variant of 146 — doubly linked history cursor without eviction |
| 2095 | [Delete the Middle Node of a Linked List](https://leetcode.com/problems/delete-the-middle-node-of-a-linked-list/) | [AlgoMonster #2095](https://algo.monster/liteproblems/2095) | Medium | Variant of 19 — fast/slow predecessor stop + single splice |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [09 · Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md) | [README](README.md) | [11 · Trees & BST](11-trees-and-bst.md) |

