# 10 · Linked Lists

> **Linked lists are the interview world's favourite pointer gym.** In real systems
> arrays usually win on speed (cache locality), so linked lists survive mostly as an
> *interview* topic and inside *systems* structures — LRU caches, free lists,
> adjacency lists, allocator blocks. What they test is whether you can manipulate
> `next` pointers without losing the list, off by one node, or dereferencing null.
> Master six techniques — **dummy head, three-pointer reverse, fast & slow, splice,
> two-list partition, and node+hashmap** — and every problem here becomes routine.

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
[Problem set](#-problem-set--linked-lists)

---

## 🧭 Question decoding — values, nodes, or structure?

Linked-list prompts often sound alike but expect different kinds of answers.
Clarify **identity** and **mutation** before moving a pointer.

| Extract from the question | Clarify/write down | Why it changes the solution |
|---|---|---|
| **Expected answer** | Return a value, a node object, a new head, or mutate in place? | Returning an equal-valued node is wrong when node identity is required. |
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

1. **Name the edge being destroyed.** In reversal, `cur.next` currently leads to
   the untouched suffix.
2. **Save anything still needed.** `val next = cur.next` keeps the only route
   forward.
3. **Perform one structural change.** `cur.next = prev` moves exactly one node
   from the untouched suffix to the reversed prefix.
4. **Re-establish the invariant.** Advance `prev = cur; cur = next`, then check
   that `prev` is a complete reversed prefix and `cur` is still the untouched
   suffix.

This is also a debugging method: draw only the nodes currently named by local
variables and the arrows they own. If an unreachable node appears, the path was
overwritten before it was saved.

---

## 🔗 Why linked lists exist

### In one line
A linked list trades **contiguous memory** for **O(1) structural edits**: given a
node, you can splice it in or out by rewiring a couple of pointers — no shifting.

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
writing ``node.`val``` — a small tax worth remembering so it doesn't surprise you.

### ⚠ Nullability makes pointer code *safer* but *noisier*

Kotlin forces `next` to be `ListNode?` (nullable), so the compiler **won't let you
forget** the end-of-list case — a real advantage over Java's silent NPEs. The price is
more `?.` and `!!`. The idioms that keep it clean:

```kotlin
// 1) A local nullable cursor — the standard traversal:
var cur: ListNode? = head
while (cur != null) {          // inside the loop, Kotlin SMART-CASTS cur to non-null
    // ... use cur.`val`, cur.next freely — no ?. needed here
    cur = cur.next
}

// 2) Safe-call chains for peeking ahead:
while (fast?.next != null) { /* fast and fast.next both known non-null */ }

// 3) !! only when you have PROVEN non-null (e.g. just after a null check):
head.next!!.next = head        // OK: we already returned early if head.next was null
```

> 💡 **`!!` discipline:** every `!!` is a promise to the compiler *and* a landmine. Use
> it only when a prior check guarantees non-null (or a dummy node guarantees it).
> Prefer restructuring so the smart-cast does the work. A stray `!!` on an empty-list
> edge case is the #1 linked-list crash.

---

## 🎯 The dummy/sentinel head

### In one line
Allocate a throwaway node **before** the real head so that "insert/delete at the front"
stops being a special case — the list *never* looks empty from the builder's side.

### 🧠 Why it works — the named technique
Almost every linked-list bug is an **edge case at the head**: deleting the first node,
building a result when you don't yet know the first element, merging when one list is
empty. A **dummy head** (`val dummy = ListNode(0); dummy.next = head`) means you always
have a valid "previous" node to write through. You build with a `tail` cursor and
**return `dummy.next`** at the end — the real head, whatever it turned out to be.

```mermaid
flowchart LR
    D["dummy"] --> A["? · first real node"] --> B["... · ..."] --> N["null"]
    style D fill:#f9f,stroke:#333
```

```kotlin
// The universal "build a new list" skeleton:
val dummy = ListNode(0)
var tail = dummy
// ... tail.next = someNode; tail = tail.next ... (repeat)
return dummy.next          // the real head — no first-element special case
```

Use it whenever you **build** a list (merge, partition, add-two-numbers) or **delete**
nodes that might include the head (remove-nth, remove-duplicates). It's the single
highest-value habit in this chapter — treat it as reflexive.

---

## 🔁 Reversing a list

### Reverse a Linked List — iterative three-pointer

#### In one line
Walk the list once, flipping each node's `next` to point **backwards**, carrying three
pointers: `prev`, `cur`, and a saved `next`.

#### 🧠 Why it works — the invariant
> **Invariant:** at the top of each iteration, `prev` heads a fully-reversed prefix and
> `cur` heads the untouched suffix. Reversing one link (`cur.next = prev`) moves exactly
> one node from the front of the suffix to the front of the reversed prefix.

The only trap is that overwriting `cur.next` **destroys your path forward** — so you
must **save `next` first**. When `cur` becomes null, `prev` is the new head.

```mermaid
flowchart TD
    S0["start: prev=null, cur=10→20→30"] --> S1["save next=20; 10.next=null; prev=10; cur=20"]
    S1 --> S2["save next=30; 20.next=10; prev=20; cur=30"]
    S2 --> S3["save next=null; 30.next=20; prev=30; cur=null"]
    S3 --> S4["cur==null → return prev = 30→20→10"]
```

```kotlin
// LC 206 — Reverse Linked List (iterative)
fun reverseList(head: ListNode?): ListNode? {
    var prev: ListNode? = null
    var cur = head
    while (cur != null) {
        val next = cur.next     // 1) SAVE the path forward BEFORE overwriting
        cur.next = prev         // 2) flip the link backwards
        prev = cur              // 3) advance prev
        cur = next              // 4) advance cur
    }
    return prev                 // prev is the new head
}
```

**⏱️** O(n) time, **O(1)** space, one pass.

#### The recursive version — "trust the recursion"
Reverse everything *after* `head`, then make the node after `head` point back to
`head`:

```kotlin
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
// LC 25 — Reverse Nodes in k-Group
fun reverseKGroup(head: ListNode?, k: Int): ListNode? {
    // 1) check there are at least k nodes left; if not, leave as-is
    var node = head
    repeat(k) { if (node == null) return head; node = node!!.next }
    // 2) reverse the first k nodes
    var prev: ListNode? = null
    var cur = head
    repeat(k) {
        val next = cur!!.next
        cur!!.next = prev
        prev = cur
        cur = next
    }
    // 3) head is now the tail of this group; link it to the recursively-reversed rest
    head!!.next = reverseKGroup(cur, k)
    return prev                                  // new head of this group
}
```

**⏱️ Complexity:** `O(n)` time and `O(n/k)` recursive call-stack space—`O(n)` in
the extreme case `k=1`. The pointer rewiring itself is in place, but this recursive
version is **not O(1) auxiliary space**. Use an iterative dummy-head/group-boundary
version when constant extra space or deep-input safety is required.

**Reverse a sublist between positions `left..right`** (LC 92) uses a dummy head, walks
`prev` to just before `left`, then **head-inserts** each following node to flip the
segment in place. Getting the four boundary links right (before-left, the two ends of
the reversed run, after-right) is the entire difficulty — draw it.

---

## 🐢🐇 Fast & slow pointers

The "Floyd" family: one pointer moves **one** step, another **two**. Their *relative*
speed exposes the middle, cycles, and cycle entrances — all in **O(1) space**.

### Find the Middle

#### 🧠 Why it works — and the odd/even off-by-one
When `fast` (2×) reaches the end, `slow` (1×) is at the **halfway** point. The only
decision is *which* middle for even length:

```kotlin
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

When they meet, fast may have completed **one or more** extra laps:
- `slow` has travelled `F + a`.
- `fast` has travelled `F + a + kC` for some integer `k ≥ 1`.
- `fast = 2 · slow` ⟹ `F + a + kC = 2(F + a)` ⟹
  `F = kC - a = (k-1)C + b`.

Walking `F` steps from the meeting point therefore means walking `b` steps to the
entrance plus `(k-1)` complete cycles, ending at the entrance. Reset `slow` to
`head`, keep `fast` at the meeting point, and advance both one step at a time:
after `F` steps they **collide at the entrance**. ∎

```kotlin
// LC 142 — Linked List Cycle II (return the node where the cycle begins, or null)
fun detectCycle(head: ListNode?): ListNode? {
    var slow = head; var fast = head
    while (fast?.next != null) {
        slow = slow?.next
        fast = fast.next?.next
        if (slow === fast) {                     // meeting inside the cycle
            var p = head
            while (p !== slow) { p = p?.next; slow = slow?.next }
            return p                             // entrance because F ≡ b (mod cycle length)
        }
    }
    return null                                  // fast hit null → no cycle
}
```

**⏱️** O(n) time, **O(1)** space.

- **Cycle length:** after the meeting, freeze one pointer and step the other until it
  returns, counting → `C`.
- **Hash-set alternative:** walk the list adding each node to a `HashSet`; the first
  repeat *is* the entrance. Simpler to derive but **O(n) space** — Floyd's O(1) space is
  the expected answer, so know both and state the trade-off.

---

## 🔀 Merging sorted lists

### Merge Two Sorted Lists

#### 🧠 Why it works
Same **merge invariant** as [merge sort](08-sorting-and-intervals.md#merge-sort): the
next-smallest overall is at one of the two heads. A **dummy head** lets you append
without a first-element special case; splice the smaller head and advance it.

```kotlin
// LC 21 — Merge Two Sorted Lists
fun mergeTwoLists(l1: ListNode?, l2: ListNode?): ListNode? {
    val dummy = ListNode(0); var tail = dummy
    var a = l1; var b = l2
    while (a != null && b != null) {
        if (a.`val` <= b.`val`) { tail.next = a; a = a.next }   // '<=' keeps it stable
        else                    { tail.next = b; b = b.next }
        tail = tail.next!!
    }
    tail.next = a ?: b           // attach whatever remains (at most one is non-null)
    return dummy.next
}
```

**⏱️** O(m + n), O(1) extra.

### Merge k Sorted Lists

#### 🧠 Why it works — two optimal strategies
Merging `k` lists of `N` total nodes naively (merge one-by-one) is O(N·k). Two ways to
reach **O(N log k)**:

1. **Min-heap of the `k` heads.** Always poll the global minimum, then push its
   successor. The heap never exceeds `k` entries → each of `N` nodes costs O(log k).
2. **Divide & conquer.** Pairwise-merge lists (k → k/2 → … → 1). `log k` rounds, each
   round touches all `N` nodes → O(N log k), and **O(1)** extra space (no heap).

```kotlin
// LC 23 — Merge k Sorted Lists, min-heap. Cross-link: 12-heaps-and-priority-queues.md
fun mergeKLists(lists: Array<ListNode?>): ListNode? {
    val pq = java.util.PriorityQueue<ListNode>(compareBy { it.`val` })
    for (node in lists) if (node != null) pq.add(node)
    val dummy = ListNode(0); var tail = dummy
    while (pq.isNotEmpty()) {
        val node = pq.poll()
        tail.next = node; tail = node
        node.next?.let { pq.add(it) }            // push the successor of what we took
    }
    return dummy.next
}
```

**⏱️** O(N log k) time; heap version O(k) space, D&C version O(1) extra. See
[heaps](12-heaps-and-priority-queues.md) for the priority-queue mechanics.

---

## ✂ Removal & restructuring

### Remove Nth Node From End — one pass, the gap technique

#### 🧠 Why it works
You can't index from the end, but you can create a **fixed gap of `n`** between two
pointers: advance `fast` by `n` first, then move `fast` and `slow` together. When
`fast` hits the end, `slow` sits exactly on the node **before** the target — a dummy
head handles "remove the actual head."

```kotlin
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

**⏱️** O(n), one pass. The `n + 1` gap (not `n`) is the classic off-by-one — it lands
`slow` on the predecessor.

### Removing duplicates, partitioning, and reshaping

| Problem | LC | The move |
|---------|-----|----------|
| Remove Duplicates from Sorted List (keep one) | 83 | If `cur.`val` == cur.next.`val``, skip the next; else advance |
| Remove Duplicates from Sorted List II (remove all dups) | 82 | **Dummy head**; when a run of duplicates is detected, splice the *entire* run |
| Remove duplicates from **unsorted** list | — | `HashSet` of seen values, O(n) time / O(n) space (no sort → need the set) |
| [Partition List](https://leetcode.com/problems/partition-list/) | 86 | **Two dummy lists** (`< x` and `≥ x`), append to each, then join |
| [Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) | 328 | Weave two chains (odd-indexed, even-indexed), reconnect |
| [Rotate List](https://leetcode.com/problems/rotate-list/) | 61 | Close into a **ring**, walk to new tail at `len − k%len`, break the ring |
| [Swap Nodes in Pairs](https://leetcode.com/problems/swap-nodes-in-pairs/) | 24 | Dummy head; relink each adjacent pair |
| [Remove Linked List Elements](https://leetcode.com/problems/remove-linked-list-elements/) | 203 | Dummy head; skip nodes equal to target |

**Partition List** shows the two-dummy pattern cleanly:

```kotlin
// LC 86 — Partition List: all nodes < x before all nodes >= x, order preserved
fun partition(head: ListNode?, x: Int): ListNode? {
    val lessDummy = ListNode(0); var less = lessDummy
    val geDummy = ListNode(0);   var ge = geDummy
    var cur = head
    while (cur != null) {
        if (cur.`val` < x) { less.next = cur; less = cur }
        else               { ge.next = cur;   ge = cur }
        cur = cur.next
    }
    ge.next = null                               // ⚠️ terminate — or you create a cycle
    less.next = geDummy.next                     // stitch the two chains
    return lessDummy.next
}
```

> ⚠️ **Forgetting `ge.next = null`** leaves the last "≥" node pointing back into the
> list → an infinite loop. Always terminate the tail when you rebuild from existing
> nodes.

**Rotate List** needs the modulo insight: rotating by `k` where `k > len` is the same
as rotating by `k % len`; connect tail→head into a ring, then break it `len − k%len`
nodes along.

---

## 🪞 Palindrome linked list in O(1) space

### In one line
Find the middle, **reverse the second half**, compare the two halves node-by-node —
O(n) time, O(1) space.

### 🧠 Why it works
You can't walk a singly linked list backwards, so you *make* a backward half by
reversing it in place. Comparing the front half against the reversed back half detects
a palindrome. Because reversal is in place, no extra array is needed.

```kotlin
// LC 234 — Palindrome Linked List, O(1) extra space
fun isPalindrome(head: ListNode?): Boolean {
    if (head?.next == null) return true
    fun reverse(start: ListNode?): ListNode? {
        var prev: ListNode? = null
        var cur = start
        while (cur != null) {
            val next = cur.next
            cur.next = prev
            prev = cur
            cur = next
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
    var a = head; var b = secondHead; var ok = true
    while (b != null) {
        if (a!!.`val` != b.`val`) { ok = false; break }
        a = a.next; b = b.next
    }
    // 4) restore the original links before returning
    firstHalfEnd.next = reverse(secondHead)
    return ok
}
```

> 🎤 **The real follow-up:** *"Your solution mutates the input — is that acceptable?"*
> Honest answer: temporary mutation is fine if you **restore** the list before
> returning (step 4), which this implementation does. If mutation is forbidden
> outright, fall back to O(n)
> space (copy values to an array, two-pointer check). Naming this trade-off unprompted
> scores points.

---

## 🔗 Intersection of two lists

### In one line
Two pointers, each walking **its own list then the other**, meet at the intersection —
or at `null` together if there is none.

### 🧠 Why it works — why the switch terminates
Let list A have length `m = p + c` and B have `n = q + c`, where `c` is the shared
tail. Pointer `pA` walks A then B; `pB` walks B then A. Switching heads cancels the
prefix-length difference: each pointer is allowed to traverse the same combined
path length `m + n`. They may meet earlier (for example, when the heads are already
the same), but no later than the second pass they are aligned at the intersection.
If there is no intersection, both reach `null` together. No length pre-computation
is needed.

```mermaid
flowchart LR
    A1["a1"] --> A2["a2"] --> Cc["c1"] --> Cd["c2"] --> Ne["null"]
    B1["b1"] --> B2["b2"] --> B3["b3"] --> Cc
```

```kotlin
// LC 160 — Intersection of Two Linked Lists
fun getIntersectionNode(headA: ListNode?, headB: ListNode?): ListNode? {
    var a = headA; var b = headB
    while (a !== b) {                            // reference equality, not value
        a = if (a == null) headB else a.next     // switch to the other list at the end
        b = if (b == null) headA else b.next
    }
    return a                                     // the intersection node, or null
}
```

**⏱️** O(m + n) time, O(1) space, where `m` and `n` are the full list lengths.
Use **`!==`** (identity), never `!=` (value equality).

---

## 🎲 Copy list with random pointer

### In one line
Deep-copy a list where each node also has a `random` pointer to *any* node — either
with an O(n) **hashmap** (original → copy) or an O(1)-extra **interleaving** weave.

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
    var cur: Node? = head
    while (cur != null) {
        val copy = Node(cur.`val`)
        copy.next = cur.next; cur.next = copy; cur = copy.next
    }
    // 2) assign randoms: a copy's random is the node right after the original's random
    cur = head
    while (cur != null) {
        cur.next?.random = cur.random?.next
        cur = cur.next?.next
    }
    // 3) unweave: separate original and copy, restoring the original
    val dummy = Node(0); var copyTail = dummy; cur = head
    while (cur != null) {
        val copy = cur.next!!
        cur.next = copy.next                     // restore original
        copyTail.next = copy; copyTail = copy    // collect copy
        cur = cur.next
    }
    return dummy.next
}
```

**⏱️** Map: O(n) time, O(n) space. Interleaving: O(n) time, **O(1)** extra (besides the
output). The interleaving version is the "impress the interviewer" answer.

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
// LC 143 — Reorder List: L0→Ln→L1→Ln-1→...  (in place)
fun reorderList(head: ListNode?) {
    if (head?.next == null) return
    // 1) find end of first half
    var slow = head; var fast: ListNode? = head
    while (fast?.next?.next != null) { slow = slow?.next; fast = fast.next?.next }
    // 2) reverse second half
    var second = slow?.next; slow?.next = null
    var prev: ListNode? = null
    while (second != null) { val nx = second.next; second.next = prev; prev = second; second = nx }
    // 3) merge the two halves alternately
    var first = head; var back = prev
    while (back != null) {
        val f = first!!.next; val b = back.next
        first.next = back; back.next = f
        first = f; back = b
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
fun addTwoNumbersForward(a: ListNode?, b: ListNode?): ListNode? {
    val sa = ArrayDeque<Int>()
    val sb = ArrayDeque<Int>()
    var p = a
    var q = b
    while (p != null) { sa.addLast(p.`val`); p = p.next }
    while (q != null) { sb.addLast(q.`val`); q = q.next }

    var carry = 0
    var head: ListNode? = null
    while (sa.isNotEmpty() || sb.isNotEmpty() || carry != 0) {
        val sum = (if (sa.isEmpty()) 0 else sa.removeLast()) +
            (if (sb.isEmpty()) 0 else sb.removeLast()) + carry
        val node = ListNode(sum % 10)
        node.next = head                 // prepend: digits are produced right-to-left
        head = node
        carry = sum / 10
    }
    return head
}
```

| Pop from A | Pop from B | Carry in | Digit prepended | Carry out | Result so far |
|---:|---:|---:|---:|---:|---|
| 3 | 4 | 0 | 7 | 0 | `7` |
| 4 | 6 | 0 | 0 | 1 | `0→7` |
| 2 | 5 | 1 | 8 | 0 | `8→0→7` |
| 7 | — | 0 | 7 | 0 | `7→8→0→7` |

Reversing both inputs can reduce auxiliary stack use, but then you must either
restore them or be allowed to mutate them. The stack version is `O(m+n)` time and
`O(m+n)` extra space, preserves the inputs, and makes the right-to-left addition
explicit.

### Flatten a multilevel doubly linked list — full walkthrough

Each node has `prev`, `next`, and an optional `child` list. The output must be one
doubly linked list in depth-first order, with every `child` set to null.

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
        val cur = stack.removeLast()
        prev?.next = cur
        cur.prev = prev

        cur.next?.let { stack.addLast(it) }   // save sibling first
        cur.child?.let { stack.addLast(it) } // child pops first: depth-first order
        cur.child = null
        prev = cur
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

The crucial trick is saving `next` before the child is processed. With a LIFO
stack, push `next` first and `child` second so the child is visited next. Each
node is pushed and popped once: `O(n)` time and `O(d)` auxiliary space, where
`d` is the number of deferred sibling lists (at most `O(n)`).

---

## 💾 LRU Cache — doubly linked list + hashmap

### In one line
Get and put in **O(1)** by combining a **hashmap** (key → node, for instant lookup)
with a **doubly linked list** (recency order, for instant move-to-front and
evict-from-tail).

### 🌍 Real-world analogy
A stack of documents on your desk: whenever you use one, you put it back **on top**;
when the desk overflows, you toss the one at the **bottom** (least recently touched).
The hashmap is your memory of *where* each document sits so you never search the pile.

### 🧠 Why it works — why *both* structures are needed
Neither structure alone is O(1) for the job:
- A hashmap gives O(1) lookup but has **no order** → can't find the least-recently-used.
- A linked list keeps order but has **O(n) lookup** → can't find a key fast.

Together: the map finds the node in O(1); the **doubly** linked list lets you unlink
that node in O(1) (you need `prev` to splice, which a *singly* linked list can't give
you) and reinsert it at the front. Eviction is just "remove the node before the dummy
tail." **Dummy head *and* dummy tail** kill every boundary case.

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

    private fun unlink(n: Node) {                 // O(1) splice-out (needs prev → doubly linked)
        n.prev!!.next = n.next
        n.next!!.prev = n.prev
    }
    private fun pushFront(n: Node) {              // insert right after head (most recent)
        n.next = head.next; n.prev = head
        head.next!!.prev = n
        head.next = n
    }

    fun get(key: Int): Int {
        val n = map[key] ?: return -1
        unlink(n); pushFront(n)                   // touch → move to front
        return n.value
    }

    fun put(key: Int, value: Int) {
        map[key]?.let { it.value = value; unlink(it); pushFront(it); return }
        val n = Node(key, value)
        map[key] = n; pushFront(n)
        if (map.size > capacity) {                // evict LRU = node just before tail
            val lru = tail.prev!!
            unlink(lru); map.remove(lru.key)      // remove from BOTH structures
        }
    }
}
```

> 💡 **The "cheat" answer — `LinkedHashMap`:** Java's `LinkedHashMap` already maintains
> access order and exposes an eviction hook. It's a legitimate O(1) solution:
>
> ```kotlin
> class LRUCache(private val cap: Int) {
>     private val map = object : LinkedHashMap<Int, Int>(cap, 0.75f, true) { // access-order = true
>         override fun removeEldestEntry(e: MutableMap.MutableEntry<Int, Int>?) = size > cap
>     }
>     fun get(key: Int) = map.getOrDefault(key, -1)
>     fun put(key: Int, value: Int) { map[key] = value }
> }
> ```
>
> ⚠️ **But interviewers almost always want the manual hashmap-plus-DLL version** — the
> `LinkedHashMap` trick proves you know the library, not that you understand *why* it's
> O(1). Lead with the manual build; offer `LinkedHashMap` as "and in production I'd just
> use this." The frequency variant, **LFU Cache** (LC 460), needs a frequency-bucketed
> structure — see [20 · Advanced Data Structures](20-advanced-data-structures.md).

---

## 🧮 Sort a linked list — bottom-up merge sort

### In one line
Sort in **O(n log n)** with **O(1)** extra space using *bottom-up* merge sort — split
into runs of size 1, 2, 4, … and merge pairs on each pass.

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
// LC 148 — Sort List: bottom-up merge sort, O(n log n) time, O(1) extra space
fun sortList(head: ListNode?): ListNode? {
    if (head?.next == null) return head
    var n = 0; var p = head
    while (p != null) { n++; p = p.next }        // length

    val dummy = ListNode(0); dummy.next = head
    var size = 1
    while (size < n) {                           // merge runs of 1, 2, 4, ...
        var prev: ListNode? = dummy
        var cur = dummy.next
        while (cur != null) {
            val left = cur
            val right = split(left, size)        // detach first `size` nodes as left
            cur = split(right, size)             // detach next `size` as right; cur = rest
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
private fun mergeInto(prev: ListNode, a0: ListNode?, b0: ListNode?): ListNode {
    var a = a0; var b = b0; var tail = prev
    while (a != null && b != null) {
        if (a.`val` <= b.`val`) { tail.next = a; a = a.next } else { tail.next = b; b = b.next }
        tail = tail.next!!
    }
    tail.next = a ?: b
    while (tail.next != null) tail = tail.next!!  // advance to the true tail
    return tail
}
```

**⏱️** O(n log n) time, **O(1)** extra space (no recursion). The top-down recursive
merge sort is easier to write but uses O(log n) stack — mention both; bottom-up is the
O(1)-space answer.

---

## 📋 Problem set — Linked Lists

Order: easy → hard. ⭐ = must-do.

### 🧩 Worked: 1. Reverse Linked List ⭐

🔗 **[LeetCode 206 · Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/)** — *Easy*

**Easy · the atom of linked-list manipulation — half the harder problems call it.**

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
- **Variants:** **Reverse Linked List II** (92, sublist), **Reverse Nodes in k-Group**
  (25), **Swap Nodes in Pairs** (24).

---

### 🧩 Worked: 2. Linked List Cycle II ⭐

🔗 **[LeetCode 142 · Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/)** — *Medium*

**Medium · Floyd's algorithm and the `F ≡ b (mod C)` proof — a genuine reasoning test.**

- **Restate:** return the node where a cycle begins, or null.
- **Expected answer:** the actual entrance **node reference**, not its value or
  index; return `null` for an acyclic list.
- **Trigger:** "cycle", "loop", "does it terminate", "where does the loop start".
- **Brute force:** a `HashSet` of visited nodes; first repeat is the entrance — O(n)
  time / **O(n) space**.
- **Key insight:** fast/slow meet inside the loop; because `F ≡ b (mod C)`, resetting one
  pointer to the head and stepping both by one lands them on the entrance — **O(1)
  space**.
- **Solution / proof / complexity:** see
  [Detect a Cycle](#detect-a-cycle--and-prove-where-it-starts). O(n) / O(1).
- **Variants:** **Linked List Cycle** (141, just detect), **Find the Duplicate Number**
  (287 — Floyd on an *implicit* linked list over array indices!), cycle length.

---

### 🧩 Worked: 3. Merge Two Sorted Lists ⭐

🔗 **[LeetCode 21 · Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/)** — *Easy*

**Easy · the splice-with-a-dummy-head pattern, and the atom of merge-k and sort-list.**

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

| a | b | pick | result so far |
|---|---|------|---------------|
| 1 | 1 | a (≤) | 1 |
| 2 | 1 | b | 1→1 |
| 2 | 3 | a | 1→1→2 |
| 4 | 3 | b | 1→1→2→3 |
| 4 | 4 | a | 1→1→2→3→4 |
| — | 4 | attach rest | 1→1→2→3→4→4 |

- **Variants:** **Merge k Sorted Lists** (23), **Sort List** (148), **Merge Sorted
  Array** (88).

---

### 🧩 Worked: 4. Remove Nth Node From End of List ⭐

🔗 **[LeetCode 19 · Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/)** — *Medium*

**Medium · the fixed-gap two-pointer, done in a single pass.**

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

- **Variants:** **Middle of the Linked List** (876), **Delete Node in a Linked List**
  (237 — you're given only the node!), **Delete the Middle Node** (2095).

---

### 🧩 Worked: 5. LRU Cache ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium*

**Medium–Hard · the #1 linked-list *systems* problem in big-tech loops.**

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
- **Variants:** **LFU Cache** (460 → [advanced structures](20-advanced-data-structures.md)),
  the `LinkedHashMap` one-liner, **Design Browser History** (1472).

---

### 🧩 Worked: 6. Copy List with Random Pointer

🔗 **[LeetCode 138 · Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/)** — *Medium*

**Medium · the O(1)-extra interleaving weave — a memorable "aha".**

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
- **Variants:** **Clone Graph** (133 — same map idea on a graph), deep-copy of a
  multilevel list.

---

### The rest — trigger → insight table

| # | Problem | LC | Diff | Trigger | Key insight | Complexity |
|---|---------|-----|------|---------|-------------|-----------|
| 876 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | 876 | Easy ⭐ | "find the middle" | Fast/slow; pick which middle deliberately | O(n)/O(1) |
| 141 | [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) | 141 | Easy ⭐ | "has a loop?" | Fast/slow meet ⇔ cycle | O(n)/O(1) |
| 83 | [Remove Duplicates from Sorted List](https://leetcode.com/problems/remove-duplicates-from-sorted-list/) | 83 | Easy | sorted dedupe (keep one) | Skip `cur.next` when equal | O(n)/O(1) |
| 234 | [Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) | 234 | Easy ⭐ | "is it a palindrome?" | Middle → reverse half → compare | O(n)/O(1) |
| 160 | [Intersection of Two Linked Lists](https://leetcode.com/problems/intersection-of-two-linked-lists/) | 160 | Easy ⭐ | "where do they merge?" | Two-pointer list switch cancels length difference | O(m+n)/O(1) |
| 2 | [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | 2 | Med ⭐ | digit lists, reversed | Add head-to-head with carry + dummy | O(max) |
| 328 | [Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) | 328 | Med | regroup by index parity | Weave odd & even chains, reconnect | O(n)/O(1) |
| 82 | [Remove Duplicates from Sorted List II](https://leetcode.com/problems/remove-duplicates-from-sorted-list-ii/) | 82 | Med | remove *all* dup runs | Dummy head; splice entire runs | O(n)/O(1) |
| 86 | [Partition List](https://leetcode.com/problems/partition-list/) | 86 | Med | reorder around a value | Two dummy lists, then join (terminate tail!) | O(n)/O(1) |
| 61 | [Rotate List](https://leetcode.com/problems/rotate-list/) | 61 | Med | rotate right by k | Ring up, break at `len − k%len` | O(n)/O(1) |
| 143 | [Reorder List](https://leetcode.com/problems/reorder-list/) | 143 | Med ⭐ | L0→Ln→L1→… interleave | Middle → reverse half → merge alternately | O(n)/O(1) |
| 148 | [Sort List](https://leetcode.com/problems/sort-list/) | 148 | Med ⭐ | "sort in O(n log n), O(1) space" | **Bottom-up merge sort** | O(n log n)/O(1) |
| 25 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | 25 | Hard ⭐ | reverse in blocks of k | Shown bounded reverse + recursion; iterative variant saves stack | O(n)/O(n/k) shown |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | 23 | Hard ⭐ | k ordered lists | Min-heap or D&C pairwise merge | O(N log k) |

> ⭐ **Study order:** Reverse List → Middle & Cycle (fast/slow) → Merge Two → Remove
> Nth → LRU Cache. That sequence walks you through **three-pointer reverse**, **fast &
> slow**, **dummy-head splice**, **gap two-pointer**, and **node+hashmap** — the five
> techniques every other problem in this chapter is built from.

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [09 · Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md) | [README](README.md) | [11 · Trees & BST](11-trees-and-bst.md) |
