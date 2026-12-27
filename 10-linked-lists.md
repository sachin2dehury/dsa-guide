# 10 · Linked Lists

> **A sequence in which each item knows only where the next one is.** Adding or removing in the middle means changing a couple of references instead of shifting everything after it.
> The price is that you can no longer jump to position 500; you have to walk there.

The operations are short, often four lines, and easy to get wrong, because changing one reference can cut off the rest of the list for good. So the method in this chapter is to **draw the list before and after every change**.
Once you can do that, a handful of moves covers nearly every problem: a dummy first node, reversing, two pointers at different speeds, merging, splitting into two lists, and combining a list with a hash map.

You need O(1) and O(n) from chapter 03, hash maps from [chapter 05](05-hashing.md), and the stack from [chapter 09](09-stacks-and-queues.md) in one place. The recursive versions can wait until you have read the first part of
[chapter 15](15-recursion-and-backtracking.md).

**First reading:** from here to the end of "Merge Two Sorted Lists", then removing the n-th node from the end, and the LRU cache, with worked problems 1–5. **Second reading:** k-groups, merging `k` lists, palindrome, intersection,
random pointers, the multilevel list, and sorting.

**In this chapter:**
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
[Question decoding](#-question-decoding--values-nodes-or-structure) ·
[Problem set](#-problem-set--linked-lists) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 🔗 Why linked lists exist

### In one line
Each item sits in its own small object, a **node**, together with a reference to the next node. The items can be anywhere in memory; the references give the order.

Take a playlist: A, B, D. In an array the songs sit side by side, so inserting C before D means moving D and everything after it. In a linked list nothing moves:

```text
before:   head -> [A] -> [B] -> [D] -> null

step 1:   make [C] point to D                  head -> [A] -> [B] -> [D] -> null
                                                              [C] ----^

step 2:   make [B] point to C                  head -> [A] -> [B]    [D] -> null
                                                              |      ^
                                                              +>[C]--+
```

Two references changed, whether the list has four songs or four million. **The order of the steps matters.** If you point B at C first, nothing refers to D any more, and D and everything behind it is lost. C must learn where D is while B still knows.

`head` is just a variable that refers to the first node, and `null` after the last node means "the end". That is the entire structure: if you hold `head`, you can reach everything by walking.

### 🧠 Why it works — and why arrays usually win anyway

| | Array / `ArrayList` | Linked list |
|---|---|---|
| Index access `a[i]` | **O(1)** random access | **O(n)** — must walk from head |
| Insert after a node you hold, or delete the one after it | O(n) (shift the tail) | **O(1)** (rewire pointers) |
| Insert/delete **by value** (must find it first) | O(n) | O(n) (search dominates) |
| Memory | one contiguous block, tiny overhead | node + pointer each; scattered |
| Cache behaviour | **excellent** (prefetch-friendly) | **poor** (pointer chasing) |

Look hard at rows two and three. The famous O(1) insert is only O(1) *if you already hold the node before the place*. If you must first find it, you walk, and that is O(n). Holding only the node you want to *delete* is not enough in a list with arrows in one direction, since the arrow to change belongs to the node before it.

An array also has to do O(n) work for that insert, yet it is usually faster. A processor reads memory in small blocks and guesses that you will want the neighbours next (the **cache**, see [chapter 04](04-arrays-and-strings.md#the-memory-model)). Array items *are* neighbours. List nodes are scattered, so many hops wait for main memory. For ordinary
work in Kotlin, use `ArrayList` or `ArrayDeque`, not `java.util.LinkedList`.

**So where do they genuinely earn their place?**
- **Caches that drop the least recently used item** (LRU): a hash map gives you the node directly, so moving it is really O(1). This is the main worked example later on.
- **Memory allocators**, which chain together the free blocks, using the free memory itself to hold the references.
- **Hash tables**, whose buckets chain colliding entries, as in [chapter 05](05-hashing.md).
- **Data that several versions share.** Two lists can have the same tail without copying it, which is how immutable lists in functional languages work.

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

### Two kinds of assignment

Most confusion with linked lists comes from two lines that look alike:

```text
current = current.next          moves your finger to the next node. The list is unchanged.
current.next = other            changes an arrow in the list. Your finger stays where it is.
```

A variable such as `current` is a finger pointing at a node. Several fingers may point at the same node, and copying one (`val saved = current`) does not copy the node. A node exists as long as *something* refers to it. When you overwrite the last reference to a node, you cannot get it back.

### The pointer-write walkthrough

So before any line of the form `node.next = …`, go through four steps:

1. **Which arrow am I about to destroy?** The one `node.next` holds now.
2. **Do I still need what it points to?** If so, is another variable holding it? If not, save it: `val next = node.next`.
3. **Make one change.**
4. **Say what is true now.** For example "everything before `current` is reversed, everything from `current` on is untouched."

When code goes wrong, use the same steps to debug: draw the nodes your variables point at, draw their arrows, and execute one line at a time. A node that no arrow or finger reaches was overwritten before it was saved.

### ⚠ Nullability makes pointer code *safer* but *noisier*

In Kotlin the type of `next` is `ListNode?`; the `?` says it may be `null`. The compiler then refuses code that forgets the end of the list. The price is some extra punctuation: `a?.b` means "`b`, or null if `a` is null", and `a!!` means "I promise this is not null; crash if I am wrong". The usual patterns:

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
    if (fast?.next != null) { /* here fast and fast.next are both known to be non-null */ }

    // 3) !! only when you have PROVEN non-null (e.g. just after a null check):
    if (head?.next != null) {
        head.next!!.next = head // OK: the check above guarantees head.next (this line turns one arrow round)
    }

    // 4) Elvis ?:  — "this if non-null, otherwise that"
    tail.next = first ?: second // equivalent to: if (first != null) first else second
}
```

> 💡 Write `!!` only when you can point at the line that guarantees it. Then test your code on an empty list and on a list of one node, because that is where a wrong promise crashes.

You will see the `ListNode` class repeated in every code block below. That is only so each block can be copied and run by itself.

> 📖 **Go deeper:** [Kotlin standard library](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [Kotlin collections](https://kotlinlang.org/docs/collections-overview.html)

---

## 🎯 The dummy/sentinel head

### In one line
Allocate a throwaway node **before** the real head so that "insert/delete at the front"
stops being a special case — the list *never* looks empty from the builder's side.

### 🧠 Why it works — the named technique
**The problem.** Remove every node whose value is 7 from `7 → 3 → 7 → 5`.

To remove a node, you change the arrow *of the node before it*. For the second 7 that is node 3: make it point to 5. For the first 7 there is no node before it. So the plain version needs separate code: "while the head is a 7, move the head", then a loop for the rest, plus a check for the case where nothing is left. Three pieces of code for one idea, and most mistakes are in
the first and last.

**What is awkward is only that the first node lacks a predecessor. So give it one:**

```text
dummy -> 7 -> 3 -> 7 -> 5 -> null         `before` points at dummy
dummy ------> 3 -> 7 -> 5 -> null         next was a 7: skip it, `before` stays
dummy ------> 3 -> 7 -> 5 -> null         next is a 3: move `before` to 3
dummy ------> 3 ------> 5 -> null         next was a 7: skip it
```

Now every real node has a node before it and one rule handles them all. At the end the answer is `dummy.next`, whatever is first by then, or `null` if everything was removed. The value inside the dummy is never read. A placeholder like this is also called a **sentinel**.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 203 — Remove Linked List Elements
fun removeElements(head: ListNode?, target: Int): ListNode? {
    val dummy = ListNode(0, head)
    var before = dummy
    while (true) {
        val candidate = before.next ?: return dummy.next    // end of the list
        if (candidate.`val` == target) before.next = candidate.next   // skip it; `before` stays put
        else before = candidate
    }
}
```

Why does `before` stay after a removal? Because the *new* next node has not been examined yet. Moving on would miss the second of two 7s in a row.

The same trick helps when you **build** a list. The first item you add would otherwise be a special case ("is the result still empty?"). Keep a `tail` finger on the last node so far, starting at the dummy:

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

Use a dummy whenever the first node might be removed or is not known yet. It costs one small object.

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/)

---

## 🔁 Reversing a list

### Reverse a Linked List — iterative three-pointer

#### In one line
Walk the list once, flipping each node's `next` to point **backwards**, carrying three
pointers: `prev`, `current`, and a saved `next`.

**The slow way.** Copy the values into an `ArrayList`, walk the list again and write them back in reverse. O(n) time, which is as good as it gets, but O(n) extra memory. **What is unnecessary?** The values. We want the same nodes with their arrows turned round, and each arrow can be turned where it is.

**First attempt, which fails.** For each node, `current.next = previous`. After doing that to node 1 of `1 → 2 → 3`, node 1 points to null. And how do we get to node 2? The only arrow leading there was the one we just overwrote. So save it first.

#### 🧠 Why it works — the invariant
> **Invariant:** `prev` is the first node of the part already reversed, and `current` is the first node of the part not yet touched.

One step of the loop, on `1 → 2 → 3 → 4`, starting when 1 has been reversed:

```text
before           null <- 1     2 -> 3 -> 4 -> null
                         prev  current

save             null <- 1     2 -> 3 -> 4 -> null
                         prev  cur  next

turn the arrow   null <- 1 <- 2     3 -> 4 -> null
                         prev cur   next

move fingers     null <- 1 <- 2     3 -> 4 -> null
                              prev  current
```

The last picture has the same shape as the first, with one more node on the left. So the invariant holds again, and after `n` steps everything is on the left. Then `current` is null and `prev` is the new head.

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
*Second reading, after the first part of [chapter 15](15-recursion-and-backtracking.md).* Reverse everything *after* `head`, then make the node after `head` point back to `head`. For `1 → 2 → 3`, suppose the inner call has already turned `2 → 3` into `3 → 2`:

```text
after the inner call      1 -> 2 <- 3        node 1 still points at 2, which is now the last
head.next.next = head     1 <=> 2 <- 3       2 points at 1, and 1 at 2
head.next = null          null <- 1 <- 2 <- 3
```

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

> 💡 Do not trace all `n` calls. Assume the call on the shorter list works, and check that your few lines finish the job. ⚠️ But note the **O(n) stack** — on
> `n = 10⁵` this can overflow (see [call-stack limits](09-stacks-and-queues.md#-the-call-stack--recursion-as-an-explicit-stack)); the iterative version is safer.

### Reverse in k-Groups & Reverse a Sublist

Reversing only part of a list adds one difficulty: joining the reversed part to what comes before and after it.

**Reverse the nodes at positions `left..right`** (LC 92). In `1 → 2 → 3 → 4 → 5` with 2 to 4, the result is `1 → 4 → 3 → 2 → 5`. Keep a finger `before` on the node before the section (a dummy makes sure one exists). Then take the nodes of the section one at a time and move each to the *front* of the section:

```text
1 -> 2 -> 3 -> 4 -> 5        before = 1, tail = 2 (it is first now and will be last)
1 -> 3 -> 2 -> 4 -> 5        moved 3 to just after `before`
1 -> 4 -> 3 -> 2 -> 5        moved 4 to just after `before`
```

Because `tail` stays on the same node and `tail.next` is always the first node not yet moved, the join with the rest of the list is right at every moment, not only at the end.

```kotlin
class ListNode(var `val`: Int, var next: ListNode? = null)

// LC 92 — Reverse Linked List II. Positions count from 1; 1 <= left <= right <= length.
fun reverseBetween(head: ListNode?, left: Int, right: Int): ListNode? {
    val dummy = ListNode(0, head)
    var before = dummy
    repeat(left - 1) { before = before.next!! }
    val tail = before.next!!
    repeat(right - left) {
        val moved = tail.next!!            // the node to move
        tail.next = moved.next             // take it out
        moved.next = before.next           // put it in front of the section
        before.next = moved
    }
    return dummy.next
}
```

**Reverse in groups of `k`** (LC 25). With `k = 2`, `1 → 2 → 3 → 4 → 5` becomes `2 → 1 → 4 → 3 → 5`; the 5 is alone and stays. For each group: check that `k` nodes remain, reverse them, and join. After a group is reversed, its old first node is its last, so that is the node that must point to the next group:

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
the extreme case `k=1`. No nodes are created, but the waiting calls use memory, so this version is **not O(1) extra space**. For that, use a loop: count `k` nodes ahead,
call the `reverseBetween` idea on that group from a finger `before`, then set `before` to the group's new last node and repeat.

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [NeetCode · Linked List](https://neetcode.io/practice) ·
> [call-stack limits](09-stacks-and-queues.md#-the-call-stack--recursion-as-an-explicit-stack)

Reversing used several fingers on neighbouring nodes. The next idea uses two fingers that move at different speeds.

---

## 🐢🐇 Fast & slow pointers

Let one finger move one node per step and the other two. When the fast one has covered the whole list, the slow one is halfway. And if the list loops back on itself, the fast one can never reach the end, and will catch the slow one from behind. Both facts cost no extra memory. The method is known as Floyd's **tortoise and hare**, after Robert Floyd.

### Find the Middle

#### 🧠 Why it works — and the odd/even off-by-one
**The plain way** walks the list to count `n` nodes, then walks `n / 2` again. It is O(n) and perfectly acceptable. With two speeds you do it in a single walk, which matters when the middle is only the first step of something else.

When `fast` reaches the end, `slow` has made half as many moves. The only decision is *which* middle you want when the length is even:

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

**The slow way.** Walk along and put each node in a `HashSet`. The first node that is already in the set is where the loop begins. It is O(n) time and correct; its cost is O(n) memory. Compare nodes, not values: two different nodes may hold the same number.

**Can we do without the memory?** First, only *is there* a loop? Send two walkers, one twice as fast. Without a loop, the fast one reaches `null`. With a loop, both end up going round. Each step the fast one gains one node on the slow one, so the distance between them shrinks 3, 2, 1, 0. It cannot jump over.

They meet somewhere in the loop, though, not necessarily at its entrance. Finding the entrance needs a little arithmetic.

#### 🧠 Why it works — the algebra (this is the interview gold)

Call the number of steps from the head to the entrance `F`, and the length of the loop `C`. Suppose the walkers meet after `s` steps. The slow one has then taken `s` single steps and the fast one has moved `2s` nodes.

```mermaid
flowchart LR
    Head["head"] -->|"F steps"| E["entrance"]
    E -->|"s − F steps"| M["meeting point"]
    M -->|"rest of the loop"| E
```

1. They stand on the same node of the loop, and the fast one has gone `2s − s = s` nodes further. Extra steps that bring you back to the same node of a loop are whole laps. So **`s` is a multiple of `C`**.
2. The slow one is now `s − F` steps past the entrance. If it walks `F` more, it will be `s` steps past the entrance.
3. But `s` steps are whole laps, so it will be *at* the entrance.
4. A finger starting at the head also needs exactly `F` steps to the entrance. Let both walk one step at a time, and they arrive together. ∎

(They cannot meet earlier on the way: before the entrance, the finger from the head is not in the loop at all. If the loop begins at the head itself, `F = 0`, and the meeting point already is the entrance.)

With the numbers of the dry run below: `F = 1`, `C = 3`, and they meet after `s = 3` steps, one lap. One more step takes the slow one to the entrance, and the head is one step away from it too.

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
            return start                         // both needed F steps to the entrance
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
| start | 1 | 1 | not tested: both start here |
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

It also works where there is no list at all. If every number leads to exactly one other, as `i → numbers[i]` does, following them is walking a list. [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) (287) is solved that way.

> 📖 **Go deeper:** [Cycle detection (Wikipedia)](https://en.wikipedia.org/wiki/Cycle_detection) ·
> [VisuAlgo · Linked List](https://visualgo.net/en/list)

---

## 🔀 Merging sorted lists

### Merge Two Sorted Lists

#### 🧠 Why it works
[Merge sort](08-sorting-and-intervals.md#merge-sort) already contains the idea: the smallest value not yet used is at the front of one of the two lists, so compare the fronts and take the smaller. With arrays that needed a second array for the output. With lists we can reuse the nodes: "take" means pointing the last arrow of the result at the chosen node.

```text
result: dummy -> 1            first: 2 -> 4      second: 1 -> 3 -> 4
                 ^tail

1 is smaller:    dummy -> 1 -> 1                 first: 2 -> 4      second: 3 -> 4
                               ^tail
```

When one list runs out, the other is already in order and already linked, so a single arrow attaches all of it. (With arrays you would have to copy it.)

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
**The slow way** keeps one result and merges the lists into it one after another. With 8 lists of 100 nodes, the nodes of the first list are walked again in each of the 7 merges. If `N` is the total number of nodes, that is O(N·k).

**What is wasted?** Nodes merged early are read over and over. There are two ways to touch each less often, and both reach **O(N log k)**:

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

> 📖 **Go deeper:** [merge sort](08-sorting-and-intervals.md#merge-sort) ·
> [heaps](12-heaps-and-priority-queues.md) ·
> [Java SE API](https://docs.oracle.com/en/java/javase/21/docs/api/index.html)

---

## ✂ Removal & restructuring

### Remove Nth Node From End — one pass, the gap technique

#### 🧠 Why it works
**The plain way** counts the nodes, `L`, then walks to number `L − n` and removes the one after it. Two walks, still O(L). (Here `n` is the position from the end, with `1 ≤ n ≤ L`.) Interviewers ask for a single pass.

You cannot look back from the end, but you can arrange for a second finger to be at the right place when the first one gets there. Keep the distance between them fixed. If `fast` is `n + 1` nodes ahead of `slow`, then when `fast` falls off the end, `slow` is `n + 1` places before that, which is the node just *before* the one to remove. That is where
we need to be, since removal changes the previous node's arrow. A dummy handles the case where the first node is the one to go.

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

**⏱️** O(L) for a list of `L` nodes, one pass. The `n + 1` gap (not `n`) is the classic off-by-one — it lands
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

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list) ·
> [NeetCode · Linked List](https://neetcode.io/practice)

---

## 🪞 Palindrome linked list in O(1) space

### In one line
Find the middle, **reverse the second half**, compare the two halves node-by-node —
O(n) time, O(1) space.

**The plain way** copies the values into an array and compares from both ends, as in [chapter 06](06-two-pointers-and-sliding-window.md). O(n) time, O(n) memory; give this answer first. The follow-up is "without the extra memory?"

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

`firstHalfEnd` is the 3. Reversing the part after it turns `2→1` into `1→2`, and `secondHead` is the last 1:

```text
before:   1 -> 2 -> 3 -> 2 -> 1 -> null
after:    1 -> 2 -> 3 -> 2 <- 1          the right-hand 2 now ends the reversed half
          first                secondHead
```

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

> 📖 **Go deeper:** [VisuAlgo · Linked List](https://visualgo.net/en/list)

---

## 🔗 Intersection of two lists

### In one line
Two pointers, each walking **its own list then the other**, meet at the intersection —
or at `null` together if there is none.

**The question.** Two lists may share their last part: from some node on, they are the *same nodes*. Find the first shared node.

**The slow way.** Put all nodes of the first list in a `HashSet` and walk the second until you find one that is in it. O(m + n) time, O(m) memory.

**Without the memory.** If both lists had the same length, you could walk them side by side and stop where the two fingers are on the same node. The trouble is only that one has a longer start. You could measure both lengths and let the longer one's finger start ahead by the difference. That is a complete O(1)-space solution.

### 🧠 Why it works — why the switch terminates
There is a neat way to get the same head start without counting: when a finger reaches the end of its list, send it to the start of the *other* list. In the picture below, list A has 2 nodes before the shared part and B has 3; the shared part has 2.

```text
step:       0    1    2    3    4     5     6    7    8
finger A:   a1   a2   c1   c2   null  b1    b2   b3   c1
finger B:   b1   b2   b3   c1   c2    null  a1   a2   c1      same node
```

Before arriving at `c1` for the second time, finger A has walked its own start, the shared part, and B's start; finger B has walked its own start, the shared part, and A's start. Same three pieces in a different order, so the same number of steps. If nothing is shared, both have walked everything after `m + n + 1` steps and
are at `null` together, so the loop still ends. (If the starts have equal length, they meet on the first walk.)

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

> 📖 **Go deeper:** [Linked list (Wikipedia)](https://en.wikipedia.org/wiki/Linked_list)

---

## 🎲 Copy list with random pointer

### In one line
Deep-copy a list where each node also has a `random` pointer to *any* node — either
with an O(n) **hashmap** (original → copy) or an O(1)-extra **interleaving** weave.

**The question.** Each node has `next` and also `random`, which may point to any node in the list or to null. Make a complete copy whose arrows lead only to other copies.

**Where is the difficulty?** Copy the nodes in order. When you reach A, whose `random` points to C, the copy of C does not exist yet. And when it does exist, how do you find it, given only the original C?

### 🧠 Why it works — two solutions

**Map solution (O(n) space):** first pass creates every copy and records
`original → copy` in a map; second pass wires each copy's `next` and `random` by
looking up the originals' targets in the map. Simple, always correct.

```kotlin
class Node(var `val`: Int) { var next: Node? = null; var random: Node? = null }

fun copyWithMap(head: Node?): Node? {
    val copyOf = HashMap<Node, Node>()
    var current = head
    while (current != null) { copyOf[current] = Node(current.`val`); current = current.next }
    for ((original, copy) in copyOf) {
        copy.next = copyOf[original.next]            // looking up null simply gives null
        copy.random = copyOf[original.random]
    }
    return copyOf[head]
}
```

The map answers one question: "given an original, where is its copy?" To save the memory, find a place to keep that answer inside the list itself.

**Interleaving (O(1) extra):** the elegant one, in three passes:
1. **Weave** a copy after each original: `A → A' → B → B' → …` so each copy sits right
   after its source. Now "where is the copy of X?" is always answered by `X.next`.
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
output). In real code prefer the map: the interleaving version changes the original while it runs, so nobody else may be reading it at that moment.

> 📖 **Go deeper:** [NeetCode · Linked List](https://neetcode.io/practice)

---

## 🧠 Add two numbers, reorder, flatten

| Problem | LC | The idea |
|---------|-----|----------|
| [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | 2 | Digits stored **reversed** → add head-to-head with a `carry`, dummy head |
| [Add Two Numbers II](https://leetcode.com/problems/add-two-numbers-ii/) | 445 | Digits stored **forward** → push to two **stacks** (or reverse), add from least-significant |
| [Reorder List](https://leetcode.com/problems/reorder-list/) | 143 | Find middle → reverse second half → **merge alternately** |
| [Flatten a Multilevel Doubly Linked List](https://leetcode.com/problems/flatten-a-multilevel-doubly-linked-list/) | 430 | Depth-first (finish a child list before going on): when a node has a `child`, splice the child list in before `next` (stack/recursion) |

**Reorder List** asks for the first node, then the last, the second, the second last, and so on. It is three moves you already know, one after another:

```text
start                 1 -> 2 -> 3 -> 4 -> 5
cut at the middle     1 -> 2 -> 3        4 -> 5
reverse the second    1 -> 2 -> 3        5 -> 4
take in turns         1 -> 5 -> 2 -> 4 -> 3
```

The slow way, walking to the last node each time, is O(n²). The repeated work is finding the end again and again; reversing the second half puts those nodes in the order in which they are needed.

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

**The question.** Two non-empty linked lists store one decimal digit per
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

> 📖 **Go deeper:** [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/) ·
> [Kotlin standard library](https://kotlinlang.org/api/latest/jvm/stdlib/)

At the start of the chapter, the O(1) insert and remove came with a condition: you must already hold the node. The next structure is built so that you always do.

---

## 💾 LRU Cache — doubly linked list + hashmap

### In one line
Get and put in **O(1)** by combining a **hashmap** (key → node, for instant lookup)
with a **doubly linked list** (recency order: instant move-to-front, and
**cache eviction** — dropping the least-recent entry to make room — from the tail).

**The question.** An app keeps the last 100 pictures it decoded, so that scrolling back is instant. When picture 101 arrives, one must go, and the best guess is the one that has not been looked at for the longest time: the **least recently used** (LRU). Looking up a picture counts as using it. Both `get` and `put` must be O(1).

**The slow way.** Keep a hash map from key to value and the time of last use. Lookup is O(1). To make room, scan all entries for the oldest time: O(n) for every new picture once the cache is full.

**What is wasted?** The scan sorts out an order that changes only slightly each time: one item moves to the front, and nothing else changes place. So keep the items *in order of use* permanently. Then the one to drop is always at the end.

### 🧠 Why it works — why *both* structures are needed
Which structure can move an item from the middle to the front in O(1)? An array cannot; it must shift the others. A linked list can, *if you hold the node*. And a hash map from key to **node** gives you exactly that. Each covers the other's weakness: the map has no order, the list has no quick search.

To take a node out, you must change the arrow of the node before it. In a singly linked list you would have to walk from the start to find that node. So each node also stores `prev`, a reference backwards: a **doubly linked list**. Taking out B:

```text
before      A <=> B <=> C
B.prev.next = B.next        A's arrow now goes to C
B.next.prev = B.prev        C's arrow now goes back to A
after       A <=> C         B still points at both, but nobody points at B
```

A dummy node at *each* end means that B always has a neighbour on both sides, so there are no special cases for the first, the last or the only entry.

The node must store its **key** as well as its value. When you drop the last node, you also have to remove its entry from the map, and the key is how you find it.

```mermaid
flowchart LR
    HEAD["head (dummy)"] <--> M["most recently used"] <--> Dots["..."] <--> L["least recently used"] <--> TAIL["tail (dummy)"]
    MAP["HashMap key→node"] -. "O(1) lookup" .-> M
    MAP -. "O(1) lookup" .-> L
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

> ⚠️ **In an interview, build it by hand** unless told otherwise, and add "in production I would use `LinkedHashMap`, or `LruCache` on Android". The question is there to see whether you understand why it is O(1). The frequency variant, **least frequently used (LFU) Cache** (LC 460),
> needs a frequency-bucketed structure — see
> [20 · Advanced Data Structures](20-advanced-data-structures.md).

**What a professional adds.** This class is not safe to use from several threads: even `get` changes the list. The usual fix is one lock around both operations. Real caches also limit by total *size in bytes* rather than by count, since one picture may be a hundred times larger than another. [Android's `LruCache`](https://developer.android.com/reference/android/util/LruCache) does both: its calls are synchronised, and you override `sizeOf` to say how much each entry costs. And LRU has a known weakness: reading a long list once, top to bottom, pushes out everything useful. That is
why busy systems use approximations or combine recency with frequency. Redis, for example, does not keep an exact order, because that would cost memory for every key. When it has to make room under an LRU policy, it [looks at a few random keys](https://redis.io/docs/latest/develop/reference/eviction/), five unless you change the setting, and evicts the one not used for longest; since version 3.0 it also remembers good candidates from earlier samples.

> 📖 **Go deeper:** [Java SE API](https://docs.oracle.com/en/java/javase/21/docs/api/index.html) ·
> [20 · Advanced Data Structures](20-advanced-data-structures.md)

---

## 🧮 Sort a linked list — bottom-up merge sort

### In one line
Sort in **O(n log n)** with **O(1)** extra space using *bottom-up* merge sort — split
into runs of size 1, 2, 4, … and merge pairs on each pass.

**The plain way** copies the values into an array, sorts, and writes them back: O(n log n) time, O(n) memory. Fine in practice. The interview version forbids the memory.

[Merge sort](08-sorting-and-intervals.md#merge-sort) is the natural candidate, because merging lists needs no second array. The version in chapter 08 calls itself, which still uses O(log n) stack space. To avoid even that, start at the bottom: treat each node as a sorted run of one, merge neighbours into runs of two, then four, and so on until one run is left.

```text
4 -> 2 -> 1 -> 3        runs of 1:  4 | 2 | 1 | 3
2 -> 4 -> 1 -> 3        runs of 2:  2 4 | 1 3
1 -> 2 -> 3 -> 4        one run
```

### 🧠 Why it works — and why quicksort is the wrong tool
Merge sort needs only **sequential access** and a **splice merge** — both natural on a
list — and the *bottom-up* form avoids the recursion stack, giving true O(1) extra
space. Each pass doubles the run size and touches all `n` nodes; there are `log n`
passes → **O(n log n)**.

**Why not quicksort on a list?**
- It can be done, by splitting into a smaller, an equal and a larger list. But choosing a random or median pivot means walking to it, and taking the first node instead makes sorted input O(n²).
- Quicksort's advantage on arrays was working in place in neighbouring memory. A list has neither problem to solve nor locality to gain.
- Merge sort gives a guaranteed O(n log n) and is stable, at no extra cost here.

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

> 📖 **Go deeper:** [merge sort](08-sorting-and-intervals.md#merge-sort) ·
> [Sedgewick · Stacks, queues and linked lists](https://algs4.cs.princeton.edu/13stacks/)

---

## 🧭 Question decoding — values, nodes, or structure?

Before writing code, settle what kind of answer is wanted. The most common trap is **identity against equality**: is the question about the same *node object* (`===` in Kotlin), or about equal *values* (`==` on `` `val` ``)?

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

---

## 📋 Problem set — Linked Lists

Order: easy → hard. ⭐ = must-do.

### 🧩 Worked: 1. Reverse Linked List ⭐

🔗 **[LeetCode 206 · Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/)** — *Easy*

**Easy · the atom of linked-list manipulation — half the harder problems call it.**

**The question.** Return the new head after turning every arrow round, reusing the nodes. `1→2→3` becomes `3→2→1`.

The derivation and pictures are in [the section above](#reverse-a-linked-list--iterative-three-pointer). Write the four lines of the loop without looking, then test them on the two smallest lists:

- *Empty list:* `current` is null at once, the loop never runs, and `prev`, still null, is returned. Correct.
- *One node:* `next` is null, the node's arrow is set to null, and `prev` is that node. Correct.

If you wrote `return head` at the end, you got a list of one: the old head is now the last node.

**Complexity.** O(n) time, O(1) space.

- **Variants:** **Reverse Linked List II** (92) reverses only positions `left..right`,
  not the whole list. **Reverse Nodes in k-Group** (25) reverses every block of `k`
  and leaves a short tail. **Swap Nodes in Pairs** (24) is the `k = 2` case.

---

### 🧩 Worked: 2. Linked List Cycle II ⭐

🔗 **[LeetCode 142 · Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/)** — *Medium*

**Medium · Floyd's algorithm, and explaining why it finds the entrance.**

**The question.** Return the *node* where the loop begins, or null if there is no loop. Not its value, and not its position.

The `HashSet` solution, the two walkers and the proof are in [Detect a Cycle](#detect-a-cycle--and-prove-where-it-starts). Explaining the proof aloud is the hard part, so try it on a case where the start is *longer* than the loop: `F = 5`, `C = 3`.

```text
1 -> 2 -> 3 -> 4 -> 5 -> 6 -> 7 -> 8
                         ^---------+           entrance 6, loop 6-7-8
```

| Step | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---:|---:|---:|---:|---:|---:|---:|
| slow | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| fast | 1 | 3 | 5 | 7 | 6 | 8 | 7 |

They meet at 7 after `s = 6` steps, which is two laps of 3, as the proof says it must be. From 7, five steps go 8, 6, 7, 8, 6 and end at the entrance. From the head, five steps also end at 6 ✓.

**Complexity.** O(n) time, O(1) space.

- **Variants:** **Linked List Cycle** (141) only asks whether they meet, not where.
  **Find the Duplicate Number** (287) runs Floyd on the *implicit* list `i → nums[i]`.
  Cycle length: freeze one pointer after the meeting and count steps until it returns.

---

### 🧩 Worked: 3. Merge Two Sorted Lists ⭐

🔗 **[LeetCode 21 · Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/)** — *Easy*

**Easy · the splice-with-a-dummy-head pattern, and the atom of merge-k and sort-list.**

**The question.** Join two sorted lists into one sorted list, reusing the nodes. `1→2→4` and `1→3→4` give `1→1→2→3→4→4`.

**The slow way** puts everything in an array and sorts it, ignoring that both lists are already in order. The better way, with code, is in [Merge Two Sorted Lists](#merge-two-sorted-lists): only the two fronts can be next. O(m + n) time, O(1) extra space.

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

**The question.** Remove the n-th node counted from the end and return the head. `1→2→3→4→5` with `n = 2` gives `1→2→3→5`.

The two-finger method and a trace are in [the section above](#remove-nth-node-from-end--one-pass-the-gap-technique). The trace there removes a middle node. The case that breaks most solutions is removing the *first* one: `1→2` with `n = 2`.

| | `slow` | `fast` |
|---|---|---|
| start | dummy | dummy |
| after 3 moves of `fast` | dummy | null |
| loop | does not run | |
| `slow.next = slow.next.next` | dummy now points to 2 | |

Return `dummy.next`, which is `2` ✓. Without the dummy, `fast` would run off the list during the first three moves and there would be no node before the target.

**Complexity.** O(L) time for a list of `L` nodes, O(1) space.

- **Variants:** **Middle of the Linked List** (876) uses fast/slow to *return* the
  middle, not delete it. **Delete Node in a Linked List** (237) gives you only the
  target node — copy the next node's value over it and skip `next`. **Delete the
  Middle Node** (2095) finds the middle, then splices it out.

---

### 🧩 Worked: 5. LRU Cache ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium*

**Medium · the #1 linked-list *systems* problem in big-tech loops.**

**The question.** Build a cache with a fixed capacity. `get(key)` returns the value or −1; `put(key, value)` adds or updates. Both count as a use and both must be O(1). When there is no room, drop the key that has not been used for the longest time.

The [section above](#-lru-cache--doubly-linked-list--hashmap) derives the design: a map to find the node, a doubly linked list to keep the order. Follow the operations and predict each row before reading it:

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

**The question.** Copy a list whose nodes also have a `random` arrow to any node or null. No arrow in the copy may lead to an original.

Both solutions are [above](#-copy-list-with-random-pointer). Take `A → B`, where `A.random = B` and `B.random = B`, and follow the version without a map:

```text
weave      A -> A' -> B -> B'
randoms    A'.random = A.random.next = B.next = B'
           B'.random = B.random.next = B.next = B'      a node may point at itself
unweave    A -> B       A' -> B'
```

A wrong solution often passes a quick look at the values. To test properly, check that no node reachable from the copy is the same object (`===`) as any original, and that the original list is unchanged.

**Complexity.** O(n) time; O(n) extra space with the map, O(1) with weaving, not counting the copy itself.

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
  `pointerB` walks B then A. Both take at most `m + n + 1` steps (the extra one is the stop at null), so the prefix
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

### Check your understanding

1. `val a = head; head = head.next`. How many nodes were changed? What does `a` refer to?
2. In `reverseList`, swap the lines `val next = current.next` and `current.next = prev`. What does the function return for `1→2→3`?
3. You are given only a reference to a node in the middle of a singly linked list, not the head. Can you delete it?
4. Why can you not use binary search on a sorted linked list to get O(log n)?
5. A cache uses a `HashMap` from key to node plus a *singly* linked list. Which operation is no longer O(1), and why? Can it be repaired?

<details>
<summary>Answers</summary>

1. None. Only your finger `head` moved. `a` still refers to the old first node, which still points to the second.
2. After `current.next = prev`, `next` is null, so the loop ends after one node. It returns a list containing only 1; nodes 2 and 3 are lost.
3. Not truly, because you cannot change the arrow of the node before it. The usual trick is to copy the next node's value into this one and remove the next node instead. It fails for the last node, and it is wrong if anyone else holds a reference to the next node.
4. The comparisons would be O(log n), but reaching the middle takes O(n) steps. The total walk is `n/2 + n/4 + …`, about `n`.
5. Moving a used entry to the front, because unlinking needs the node before it, and finding that means walking. The same holds for dropping the last entry. It can be repaired: let the map point to the node *before* each entry, and correct the map for the neighbours whenever something moves. It works, but a `prev` reference is simpler.

</details>

**⭐ Must-do core:** Reverse Linked List (206) → Middle (876) and Cycle (141, 142) → Merge Two Sorted Lists (21) → Remove Nth From End (19) → LRU Cache (146), then Partition List (86).

**What you can do now.** You can change a list without losing part of it, and you know when a list is worth using at all. A node here has one `next`. Give it two, and you have a tree. On the [path in the README](README.md#-suggested-paths), read the first part of [15 · Recursion](15-recursion-and-backtracking.md) now (up to "Recursion trees"), then go on to
[11 · Trees & BST](11-trees-and-bst.md).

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

