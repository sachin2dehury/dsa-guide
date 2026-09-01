# 11 · Trees & Binary Search Trees

> **Trees are recursion made visible.** Almost every tree problem is "do something
> to the children, combine their answers, return upward" — once you can decide
> *what each call returns*, half the interview is solved. This chapter builds that
> instinct from traversals up to LCA, serialization, and the BST invariant that
> quietly powers a dozen "hard" problems.

**In this chapter:**
[Terminology](#terminology) ·
[The TreeNode](#the-treenode) ·
[Traversals](#traversals) ·
[Why inorder on a BST is sorted](#why-inorder-on-a-bst-is-sorted) ·
[The DFS return-value pattern](#the-dfs-return-value-pattern) ·
[Lowest common ancestor](#lowest-common-ancestor) ·
[Serialize & deserialize](#serialize-and-deserialize) ·
[Path problems](#path-problems) ·
[BST operations](#bst-operations) ·
[Balanced trees](#balanced-trees-avl-and-red-black) ·
[N-ary trees & the graph bridge](#n-ary-trees-and-the-graph-bridge) ·
[Problem set](#-problem-set--trees-and-bsts)

---

## Terminology

Get this vocabulary exact. Interviewers use it precisely, and a single confusion
(**depth vs height**) causes more off-by-one bugs than anything else in this topic.

| Term | Definition |
|------|------------|
| **Node** | A single element holding a value and links to children. |
| **Edge** | The link between a parent and a child. A tree with `n` nodes has exactly **`n − 1` edges**. |
| **Root** | The single node with no parent. Entry point for everything. |
| **Leaf** | A node with **no children**. |
| **Internal node** | A node with at least one child (non-leaf). |
| **Parent / child** | Directly connected nodes, one level apart. |
| **Ancestor / descendant** | Reachable by walking strictly up / strictly down. |
| **Sibling** | Nodes sharing the same parent. |
| **Subtree** | A node together with *all* its descendants. |
| **Size** | The number of nodes in the (sub)tree. |

### Depth vs height — the one everyone confuses

```mermaid
graph TD
    A["A depth 0, height 2"] --> B["B depth 1, height 1"]
    A --> C["C depth 1, height 0"]
    B --> D["D depth 2, height 0"]
    B --> E["E depth 2, height 0"]
```

- **Depth of a node** = number of edges on the path **from the root down to it**.
  The root has depth `0`. Depth is measured *from the top*.
- **Height of a node** = number of edges on the **longest path down to a leaf**.
  A leaf has height `0`. Height is measured *from the bottom*.
- **Height of the tree** = height of the root = depth of the deepest node.

> ⚠️ **The classic trap.** "Depth of the tree" is not a thing — trees have a
> *height*; *nodes* have a depth. And some textbooks/LeetCode count **nodes** on
> the path instead of edges, so a single leaf has height `1` not `0`. **Always ask
> or state your convention.** In this guide: **edges**, so leaf height = 0. LeetCode
> problem *Maximum Depth of Binary Tree* (104) counts **nodes**, so its answer for a
> single node is `1`. Read each problem's examples and match them.

### Shapes of binary trees

A **binary tree** = every node has ≤ 2 children (`left`, `right`). Four special
shapes come up constantly, and they are *not* synonyms:

```mermaid
graph TD
    subgraph Perfect
        P1((1)) --> P2((2))
        P1 --> P3((3))
        P2 --> P4((4))
        P2 --> P5((5))
        P3 --> P6((6))
        P3 --> P7((7))
    end
    subgraph Complete
        C1((1)) --> C2((2))
        C1 --> C3((3))
        C2 --> C4((4))
        C2 --> C5((5))
        C3 --> C6((6))
    end
    subgraph Full
        F1((1)) --> F2((2))
        F1 --> F3((3))
        F2 --> F4((4))
        F2 --> F5((5))
    end
```

| Shape | Rule | Node count relation |
|-------|------|---------------------|
| **Full** (a.k.a. *proper* / *strict*) | Every node has **0 or 2** children — never exactly 1. | — |
| **Complete** | Every level is full **except possibly the last**, which fills **left to right**. | This is the shape a **binary heap** uses (see [ch.12](12-heaps-and-priority-queues.md)). |
| **Perfect** | All internal nodes have 2 children **and** all leaves share the same depth. | Exactly `n = 2^(h+1) − 1` nodes; `h = log₂(n+1) − 1`. |
| **Balanced** | Height is `O(log n)` — no subtree is dramatically taller than its sibling. | AVL: sibling heights differ by ≤ 1. |

### The n-vs-height relations (know these cold)

For a binary tree with `n` nodes and height `h` (in edges):

- **Minimum height:** `h ≥ ⌈log₂(n + 1)⌉ − 1`. You *pack* the most nodes into a
  given height with a perfect tree (`n = 2^(h+1) − 1`), so height can never drop
  below the logarithm. This is why balanced-tree operations are `O(log n)`.
- **Maximum height:** `h = n − 1`. A tree where every node has one child is a
  glorified **linked list** — a straight spine.
- **Random BST:** if you insert `n` distinct keys in *random* order, the expected
  height is `Θ(log n)` (expected depth of a node ≈ `2 ln n`). Operations are
  `O(log n)` **expected**.
- **Adversarial BST:** insert keys **already sorted** (`1, 2, 3, …`) and every new
  key goes right — the BST degenerates into that `n − 1` tall spine, and
  search/insert become **`O(n)`**. This single failure mode is *why balanced BSTs
  (AVL, red-black) exist* — see [Balanced trees](#balanced-trees-avl-and-red-black).

```mermaid
graph TD
    subgraph "Sorted insert 1,2,3,4 -> O(n) spine"
        S1((1)) --> S2((2))
        S2 --> S3((3))
        S3 --> S4((4))
    end
```

---

## The TreeNode

Every LeetCode tree problem hands you this exact class. Memorise it. Note that
`val` is a **Kotlin keyword**, so LeetCode wraps it in backticks — you must too.

```kotlin
class TreeNode(var `val`: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}
```

- The value is `` `val` `` — access it as `node.` + `` `val` ``. Ugly, but it is what
  the judge gives you. Many people alias it locally: `val v = node.` + `` `val` ``.
- `left` / `right` are **nullable** (`TreeNode?`). Null = "no child here". Almost
  every bug in this chapter is a missing null check, so lean on Kotlin's `?.`,
  `?:`, and `!!` deliberately.

```kotlin
// Java note: fields are `int val; TreeNode left, right;` — no backticks needed.
// Python note: `self.val`, `self.left`, `self.right`; None instead of null.
```

For an **N-ary** tree the shape changes to a list of children — covered in
[N-ary trees](#n-ary-trees-and-the-graph-bridge).

### 🎯 Decode the question before choosing a traversal

Translate the prompt into a return contract before writing DFS. This table captures
the details worth saying aloud.

| Prompt shape | Input representation | Expected return | Constraints / guarantees to extract | Clue | Target complexity | Traversal / state that follows |
|--------------|----------------------|-----------------|-------------------------------------|------|-------------------|-------------------------------|
| "per level", minimum depth, side view | `TreeNode?` root | levels, a depth, or one value per level | empty tree? width can be `O(n)` | distance from root matters | `O(n)` time, `O(width)` space | **BFS queue** + level-size snapshot |
| subtree height, balance, diameter | binary-tree root | scalar per tree or boolean | height counted in nodes or edges? skew can reach `n` | parent needs children's completed answers | `O(n)` / `O(h)` | **postorder DFS** returning height or a sentinel |
| kth / predecessor / sorted keys | BST root, often `k` | one key or ordered sequence | strict keys? `1 <= k <= n`? repeated queries? | BST inorder is sorted | `O(h+k)` once; `O(h)` if augmented | **inorder** stack; subtree sizes for repeated rank queries |
| root-to-leaf condition | root + target | boolean, count, or paths | must end at a true leaf? negative values? | state belongs to the current ancestor chain | `O(n)` / `O(h)` plus output | preorder-style DFS carrying sum/path |
| any-node path optimum | root | global maximum / minimum | negatives? path may bend once? | answer through a node differs from extendable return | `O(n)` / `O(h)` | postorder; global best + one-branch return |
| LCA / ancestor query | root + node references | a node reference | BST or generic? nodes guaranteed present? one or many queries? | ordering may avoid searching both sides | `O(h)` BST, `O(n)` generic | BST split walk; otherwise postorder find/bubble |

---

## Traversals

A **traversal** is a rule for the order in which you visit every node exactly once.
The three depth-first orders differ **only in where you place the root** relative to
recursing into the two subtrees:

| Order | Visit sequence | Root position |
|-------|----------------|---------------|
| **Preorder** | root → left → right | **before** children |
| **Inorder** | left → root → right | **between** children |
| **Postorder** | left → right → root | **after** children |

```mermaid
graph TD
    F((F)) --> B((B))
    F --> G((G))
    B --> A((A))
    B --> D((D))
    D --> C((C))
    D --> E((E))
    G --> I((I))
    I --> H((H))
```

For the tree above:
- **Preorder:** `F B A D C E G I H`
- **Inorder:** `A B C D E F G H I`
- **Postorder:** `A C E D B H I G F`

The same nodes produce three different output states solely by moving the moment
when the root is emitted:

```mermaid
flowchart LR
    P0["preorder"] --> P1["F"] --> P2["B A D C E"] --> P3["G I H"]
    I0["inorder"] --> I1["A B C D E"] --> I2["F"] --> I3["G H I"]
    O0["postorder"] --> O1["A C E D B"] --> O2["H I G"] --> O3["F"]
```

### 🎯 Which traversal do I need?

This table saves you in the room. Match the *goal* to the *order*.

| What you need | Traversal | Why |
|---------------|-----------|-----|
| Copy / serialize a tree, print a directory tree | **Preorder** | You need the root before its subtrees to reconstruct top-down. |
| Read a **BST in sorted order**, kth smallest, validate BST | **Inorder** | On a BST, inorder = ascending (proved [below](#why-inorder-on-a-bst-is-sorted)). |
| Delete / free a tree, compute size/height, post-order aggregation (diameter, max-path-sum) | **Postorder** | You need **children's answers before the parent's**. |
| Shortest path in edges, level grouping, "right side view", "min depth" | **Level-order (BFS)** | Explores by distance from the root. |
| Inorder with **O(1)** extra space | **Morris** | Threads the tree instead of using a stack. |

### Recursive traversals

The recursive forms are trivial and you should be able to write all three in
fifteen seconds. The *only* thing that moves is the `out.add(...)` line.

```kotlin
fun preorder(node: TreeNode?, out: MutableList<Int>) {
    if (node == null) return
    out.add(node.`val`)          // ← root FIRST
    preorder(node.left, out)
    preorder(node.right, out)
}

fun inorder(node: TreeNode?, out: MutableList<Int>) {
    if (node == null) return
    inorder(node.left, out)
    out.add(node.`val`)          // ← root in the MIDDLE
    inorder(node.right, out)
}

fun postorder(node: TreeNode?, out: MutableList<Int>) {
    if (node == null) return
    postorder(node.left, out)
    postorder(node.right, out)
    out.add(node.`val`)          // ← root LAST
}
```

- **⏱️ Complexity:** `O(n)` time (each node visited once). Space `O(h)` for the call
  stack — `O(log n)` if balanced, `O(n)` if degenerate. That worst-case stack is the
  reason iterative and Morris versions exist.

### Iterative preorder & inorder

Interviewers ask for iterative versions to check you understand that **recursion is
just a stack you can make explicit** — and because a 10⁵-deep tree overflows the
call stack.

**Preorder** — push right before left so left pops first:

```kotlin
fun preorderIter(root: TreeNode?): List<Int> {
    val out = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    if (root != null) stack.addLast(root)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()
        out.add(node.`val`)
        node.right?.let { stack.addLast(it) }   // push right FIRST
        node.left?.let { stack.addLast(it) }    // so left is processed first
    }
    return out
}
```

**Inorder** — walk left as far as possible, pushing; pop, emit, then go right:

```kotlin
fun inorderIter(root: TreeNode?): List<Int> {
    val out = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    var curr = root
    while (curr != null || stack.isNotEmpty()) {
        while (curr != null) {                  // dive to the leftmost node
            stack.addLast(curr)
            curr = curr.left
        }
        curr = stack.removeLast()               // leftmost unvisited
        out.add(curr.`val`)                     // emit
        curr = curr.right                       // then explore its right subtree
    }
    return out
}
```

#### Step-by-step inorder walkthrough

Use this BST:

```text
        4
       / \
      2   6
     / \
    1   3
```

**Expected output:** `[1, 2, 3, 4, 6]`. Inorder means **left subtree, node,
right subtree**, so a BST comes out in sorted order.

| Step | `curr` | Stack (bottom → top) | Action | Output |
|---|---:|---|---|---|
| 1 | 4 | `[]` | Push 4; move left | `[]` |
| 2 | 2 | `[4]` | Push 2; move left | `[]` |
| 3 | 1 | `[4,2]` | Push 1; move left to null | `[]` |
| 4 | null | `[4,2,1]` | Pop 1, emit it, move right | `[1]` |
| 5 | null | `[4,2]` | Pop 2, emit it, move to node 3 | `[1,2]` |
| 6 | 3 | `[4]` | Push then pop 3; emit it | `[1,2,3]` |
| 7 | null | `[4]` | Pop 4, emit it, move to node 6 | `[1,2,3,4]` |
| 8 | 6 | `[]` | Push then pop 6; emit it | `[1,2,3,4,6]` |

**How the code maps to the idea:**

1. The inner `while` saves the path back while walking to the leftmost node.
2. `removeLast()` returns the next node whose left subtree is complete.
3. Emitting that node performs the **node** part of left → node → right.
4. Moving to `curr.right` starts the same process for its right subtree.

Every node is pushed once and popped once, so the traversal is `O(n)` time and
uses `O(h)` stack space.

> 💡 **The `stack` is Kotlin's `ArrayDeque`.** Use `addLast` / `removeLast` for a
> stack, `addLast` / `removeFirst` for a queue. Do **not** reach for
> `java.util.Stack` — it is synchronised (slow) and legacy. `ArrayDeque` is the
> idiomatic choice for both stack and queue.

### Iterative postorder — the genuinely tricky one

Postorder is hard iteratively because you must emit a node **only after both
children are done**. Two standard techniques:

**(a) Two-stack** — the slick one. Do a *modified preorder* (root, right, left) into
a second stack, then drain it. Draining reverses to (left, right, root) = postorder.

```kotlin
fun postorderTwoStacks(root: TreeNode?): List<Int> {
    val out = ArrayList<Int>()
    if (root == null) return out
    val s1 = ArrayDeque<TreeNode>()
    val s2 = ArrayDeque<TreeNode>()
    s1.addLast(root)
    while (s1.isNotEmpty()) {
        val node = s1.removeLast()
        s2.addLast(node)                        // s2 collects root, right, left...
        node.left?.let { s1.addLast(it) }       // push left first
        node.right?.let { s1.addLast(it) }      // so right is on top, handled first
    }
    while (s2.isNotEmpty()) out.add(s2.removeLast().`val`)  // reverse = postorder
    return out
}
```

**(b) Single-stack with `lastVisited`** — the one interviewers prefer because it uses
`O(h)` space instead of the two-stack method's `O(n)`: the second stack above
eventually holds every node. The trick: when you peek a node whose **right child
exists and was not the node you just finished**, you must go right first; otherwise
both subtrees are done, so emit and pop.

```kotlin
fun postorderOneStack(root: TreeNode?): List<Int> {
    val out = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    var curr = root
    var lastVisited: TreeNode? = null
    while (curr != null || stack.isNotEmpty()) {
        while (curr != null) {                  // dive left, pushing
            stack.addLast(curr)
            curr = curr.left
        }
        val peek = stack.last()                 // look, don't pop yet
        // Right subtree exists AND we haven't just come back from it?
        if (peek.right != null && lastVisited !== peek.right) {
            curr = peek.right                   // go handle the right subtree
        } else {
            out.add(peek.`val`)                 // both children done → emit
            lastVisited = stack.removeLast()
        }
    }
    return out
}
```

> ⚠️ Use **`!==`** (reference inequality), not `!=`. Two different nodes can hold the
> same `` `val` ``; you are comparing *identity*, "did I just return from *this exact*
> right child?".

### Morris traversal — inorder in O(1) space

Every traversal above pays `O(h)` for a stack (implicit or explicit). **Morris
traversal** achieves inorder in **`O(1)` extra space** by temporarily wiring each
subtree's rightmost node (the **inorder predecessor**) to thread back up to the
current node — so you can find your way back without remembering it on a stack.

### 🧠 Why it works

**The invariant:** before descending left, we create a **thread** — a temporary
`right` pointer from the current node's inorder predecessor back to the current
node. When we later hit that predecessor and see the thread already exists, we know
the entire left subtree is finished, so we *emit the current node and follow the
thread up*. Each thread is created once and destroyed once, so we make at most
`2n` pointer moves → `O(n)` time, `O(1)` space. The tree is **mutated mid-traversal
but fully restored** by the time we leave each node.

```mermaid
flowchart TD
    A["curr has a left child?"] -->|no| B["emit curr; go right"]
    A -->|yes| C["find predecessor = rightmost of left subtree"]
    C --> D{"predecessor.right == null?"}
    D -->|yes, no thread yet| E["set thread predecessor.right = curr; go left"]
    D -->|no, thread exists| F["remove thread; emit curr; go right"]
```

#### 🤔 In plain English

| Step | What it means |
|------|---------------|
| No left child | Nothing smaller remains here — emit and move right. |
| Find predecessor | The largest node in the left subtree; it is visited *just before* `curr` in inorder. |
| Thread is null | First time here — build a breadcrumb back to `curr`, then explore left. |
| Thread exists | We already did the left subtree and looped back — remove the breadcrumb, emit `curr`, go right. |

```kotlin
fun morrisInorder(root: TreeNode?): List<Int> {
    val out = ArrayList<Int>()
    var curr = root
    while (curr != null) {
        if (curr.left == null) {
            out.add(curr.`val`)                 // no left subtree → emit now
            curr = curr.right
        } else {
            var pred = curr.left!!               // find inorder predecessor
            while (pred.right != null && pred.right !== curr) pred = pred.right!!
            if (pred.right == null) {
                pred.right = curr                // (1) create thread, dive left
                curr = curr.left
            } else {
                pred.right = null                // (2) thread found → restore tree
                out.add(curr.`val`)              //     left subtree done → emit
                curr = curr.right
            }
        }
    }
    return out
}
```

- **⏱️ Complexity:** `O(n)` time, **`O(1)` space**.
- **🐛 Bugs & edge cases:** the mutation makes Morris **not thread-safe** and unsafe
  if another thread reads the tree mid-traversal. If you bail out early (e.g. found
  the kth element), you must first **repair any dangling threads** or you corrupt the
  tree. In an interview, mention this trade-off explicitly — cleanliness (stack) vs
  space (Morris).

### Level-order traversal (BFS)

Process the tree **layer by layer**, top to bottom, left to right. The load-bearing
idiom: **snapshot the queue size at the start of each level** so one outer iteration
handles exactly one level.

### 🌍 Real-world analogy

Think of an elevator that stops at every floor: it empties everyone on floor 1
before moving to floor 2. `q.size` at the top of the loop is "how many people are on
this floor right now" — you serve exactly them, and they press buttons that load the
next floor.

```kotlin
fun levelOrder(root: TreeNode?): List<List<Int>> {
    val res = ArrayList<List<Int>>()
    val q = ArrayDeque<TreeNode>()
    if (root != null) q.addLast(root)
    while (q.isNotEmpty()) {
        val size = q.size                       // ← SNAPSHOT this level's width
        val level = ArrayList<Int>(size)
        repeat(size) {                          // process exactly one level
            val node = q.removeFirst()
            level.add(node.`val`)
            node.left?.let { q.addLast(it) }
            node.right?.let { q.addLast(it) }
        }
        res.add(level)
    }
    return res
}
```

- **⏱️ Complexity:** `O(n)` time; space `O(w)` where `w` is the maximum width — up to
  `n/2` for the bottom level of a perfect tree, so `O(n)` worst case.
- **🎯 How to recognise it:** "level", "each row", "left/right side view", "zigzag",
  "minimum depth", "connect nodes at the same level", "widest level". Any per-level
  aggregation → BFS with the size snapshot.
- **🐛 Bugs:** forgetting the size snapshot and reading `q.size` *inside* the loop
  after you have already enqueued children — that mixes two levels together. Capture
  it **once**, before the `repeat`.

**Maximum width with virtual indices** (LC 662) counts the null-shaped gaps between
the leftmost and rightmost real nodes. Use `Long` indices, and subtract the first
index of each level **before** creating child indices. Normalising keeps the same
relative gaps without letting indices grow exponentially on a deep sparse tree.

```kotlin
fun widthOfBinaryTree(root: TreeNode?): Int {
    if (root == null) return 0
    val q = ArrayDeque<Pair<TreeNode, Long>>()
    q.addLast(root to 0L)
    var best = 0L

    while (q.isNotEmpty()) {
        val size = q.size
        val base = q.first().second                 // normalise this level near zero
        var first = 0L
        var last = 0L

        repeat(size) { indexInLevel ->
            val (node, rawIndex) = q.removeFirst()
            val index = rawIndex - base
            if (indexInLevel == 0) first = index
            last = index
            node.left?.let { q.addLast(it to 2L * index) }
            node.right?.let { q.addLast(it to (2L * index + 1L)) }
        }
        best = maxOf(best, last - first + 1L)
    }
    return best.toInt()                            // problem guarantee: answer fits Int
}
```

### 🎤 How interviewers probe traversals

- *"Do it iteratively"* — they want to see you convert recursion to an explicit
  stack (preorder/inorder are easy; postorder tests you).
- *"Now in O(1) space"* — they want Morris, or at least that you know it exists.
- *"Right side view"* (LC 199) — level-order, take the last node of each level.
- *"Zigzag order"* (LC 103) — level-order, reverse alternate levels.
- *"Why is your stack O(n) and not O(log n)?"* — because the tree may be skewed.

---

## Why inorder on a BST is sorted

A **binary search tree** adds one rule to a binary tree:

> **BST property:** for every node, *all* keys in its **left** subtree are `<` its key,
> and *all* keys in its **right** subtree are `>` its key. (Recursively — it must hold
> at every node, not just the root.)

**This single fact drives half of all BST problems.** Learn to *see* it: an inorder
traversal of a BST emits keys in **strictly ascending order**.

### 🧠 Why it works — proof by induction

Let `inorder(T)` be the sequence produced by an inorder walk of tree `T`. Claim:
if `T` is a BST, `inorder(T)` is sorted ascending.

- **Base case:** `T` is empty → the sequence is empty → trivially sorted.
- **Inductive hypothesis:** assume `inorder(L)` and `inorder(R)` are each sorted for
  the left and right subtrees of the root `r`.
- **Inductive step:** by definition, `inorder(T) = inorder(L) ++ [r.key] ++ inorder(R)`.
  By the BST property, **every** key in `L` is `< r.key` and **every** key in `R` is
  `> r.key`. By the hypothesis, `inorder(L)` is sorted and its last element is `< r.key`;
  `inorder(R)` is sorted and its first element is `> r.key`. Concatenating a sorted
  block, then a value larger than all of it, then a sorted block all larger still,
  yields a globally sorted sequence. ∎

```mermaid
graph TD
    R(("r = 8")) --> L(("L: all < 8"))
    R --> RR(("R: all > 8"))
    L -.inorder.-> seqL["…, 3, 5, 7"]
    RR -.inorder.-> seqR["9, 11, …"]
    seqL --> mid["+ 8 +"] --> seqR
```

### 🎯 The BST-inorder family

Once you internalise "inorder(BST) = sorted", these problems become one idea:

| Problem | The move |
|---------|----------|
| **Validate BST** (98) | Inorder must be **strictly increasing** — track the previous value; any `prev >= curr` fails. |
| **Kth smallest** (230) | Inorder and stop at the kth emitted value — no need to finish. |
| **BST → sorted list / array** | Inorder *is* the answer. |
| **Two-sum in a BST** (653) | Inorder to a sorted array, then two-pointer; or a `HashSet` in one pass. |
| **Recover swapped nodes** (99) | Inorder reveals exactly the one or two places where order breaks; swap those two nodes back. |
| **Minimum absolute difference** (530 / 783) | In sorted order the min gap is between **adjacent** inorder neighbours. |

**Validate BST**, done via inorder with a running previous value:

```kotlin
fun isValidBST(root: TreeNode?): Boolean {
    var prev: Long = Long.MIN_VALUE            // Long guards against Int.MIN_VALUE nodes
    var ok = true
    fun inorder(node: TreeNode?) {
        if (node == null || !ok) return
        inorder(node.left)
        if (node.`val`.toLong() <= prev) ok = false   // must be STRICTLY increasing
        prev = node.`val`.toLong()
        inorder(node.right)
    }
    inorder(root)
    return ok
}
```

> ⚠️ The `<=` (not `<`) matters: a valid BST has **no duplicate** keys by the strict
> definition, so equal adjacent values are invalid. And use `Long` for `prev` — a
> node holding `Int.MIN_VALUE` would spuriously fail against an `Int` sentinel.
> The *bounds* method (pass `(min, max)` down) is the common alternative and avoids
> the sentinel entirely — shown in the [problem set](#-problem-set--trees-and-bsts).

### BST vs generic binary tree

Do not spend the BST invariant when the input is only a binary tree, and do not ignore
it when it is available.

| Need | Generic binary tree | Binary search tree |
|------|---------------------|--------------------|
| Search for a key | May inspect every node: `O(n)` | Compare and choose one child: `O(h)` |
| Sorted traversal | Requires collecting then sorting: `O(n log n)` | Inorder is already sorted: `O(n)` |
| Validate structure | Check the problem-specific property | Thread ancestor bounds or require strictly increasing inorder |
| LCA | Search both sides; postorder bubble-up: `O(n)` | Walk one side until values split: `O(h)` |
| kth smallest | Traverse/collect and select | Inorder early-stop, or subtree-size augmentation |
| Worst case | Traversal remains `O(n)` | Plain BST can still have `h=n`; balance is not guaranteed |

---

## The DFS return-value pattern

This is the **single most transferable idea in the chapter.** Most "hard" tree
problems are one recursion where the only real decision is: **what does each call
return to its parent?** Get that contract right and the code writes itself.

### 🧠 Why it works — "compute for children, combine, return upward"

Every node's answer depends only on answers from its two subtrees. So structure the
recursion as three steps:

1. **Recurse** into `left` and `right` to get their results.
2. **Combine** them with the current node to update a global answer *and* to compute
   what this node returns.
3. **Return** a value your parent can use.

The subtlety that trips everyone: **the answer *through* a node is usually different
from the value you *return* to the parent.** A path that bends through a node (using
*both* children) cannot be extended further up — so it can only ever update the
global answer, it can't be returned. The value you *return* must be something the
parent can **legally extend**: a *straight* path using at most **one** child.

```mermaid
flowchart TD
    N["at node X"] --> L["ask left: gain / height"]
    N --> R["ask right: gain / height"]
    L --> T["THROUGH X = combine BOTH sides -> update global best"]
    R --> T
    L --> U["RETURN to parent = X + best ONE side (extendable)"]
    R --> U
```

#### 🤔 In plain English

| Concept | Diameter | Max path sum | Balanced check |
|---------|----------|--------------|----------------|
| **Recurse returns** | downward node count (`null = 0`) | max downward *gain* | height, or `-1` sentinel |
| **Through-node answer** | `leftH + rightH` (edges) | `node + max(0,L) + max(0,R)` | n/a — validity |
| **Return upward** | `1 + max(leftH, rightH)` | `node + max(0, max(L,R))` | `1 + max(L,R)` or `-1` |
| **Global tracked** | max of all through-values | max of all through-sums | — (early-exit) |

### DFS return-value shapes

The return type is part of the algorithm, not an implementation detail:

| Return shape | Meaning of one call | Typical use | Combine step |
|--------------|---------------------|-------------|--------------|
| `Boolean` | "does my subtree contain / satisfy X?" | path existence, same tree | `left \|\| right`, or `left && right` |
| `Int` / `Long` | one extendable scalar | height, downward gain, subtree sum | update through-node answer; return one-side result |
| Sentinel scalar | value **or failure** (`-1`, `null`) | balanced check, search | short-circuit failure upward |
| Pair / small record | two states the parent must compare | House Robber III `(rob, skip)` | compute each state from both child pairs |
| Node reference | found target or completed answer | LCA | both non-null → current node; else bubble one side |
| Collection | all legal results below | root-to-leaf paths | append current choice, merge, then backtrack |

Prefer the smallest return that gives the parent everything it needs. Returning an
entire subtree result when one height or pair suffices usually creates avoidable
`O(n²)` copying or recomputation.

**Diameter of a binary tree** (LC 543) — longest path in **edges** between any two
nodes:

```kotlin
fun diameterOfBinaryTree(root: TreeNode?): Int {
    var best = 0
    fun height(node: TreeNode?): Int {         // downward node count; l+r counts path edges
        if (node == null) return 0
        val l = height(node.left)
        val r = height(node.right)
        best = maxOf(best, l + r)               // path THROUGH node (both sides)
        return 1 + maxOf(l, r)                  // RETURN a straight, extendable path
    }
    height(root)
    return best
}
```

**Binary tree maximum path sum** (LC 124) — the poster child. Values can be
negative, so we clamp each child's contribution at `0` ("don't take a branch that
hurts"):

```kotlin
fun maxPathSum(root: TreeNode?): Int {
    var best = Int.MIN_VALUE
    fun gain(node: TreeNode?): Int {
        if (node == null) return 0
        val l = maxOf(gain(node.left), 0)       // drop a branch if it is negative
        val r = maxOf(gain(node.right), 0)
        best = maxOf(best, node.`val` + l + r)  // THROUGH node: use both branches
        return node.`val` + maxOf(l, r)         // RETURN: at most one branch upward
    }
    gain(root)
    return best
}
```

**Balanced binary tree** (LC 110) — the **sentinel** variant. Instead of a bool +
separate height (which recomputes heights → `O(n²)`), return the height, but return
`-1` the instant any subtree is unbalanced, and short-circuit upward:

```kotlin
fun isBalanced(root: TreeNode?): Boolean {
    fun check(node: TreeNode?): Int {          // height, or -1 = "already unbalanced"
        if (node == null) return 0
        val l = check(node.left)
        if (l == -1) return -1                  // early exit propagates up
        val r = check(node.right)
        if (r == -1) return -1
        if (kotlin.math.abs(l - r) > 1) return -1
        return 1 + maxOf(l, r)
    }
    return check(root) != -1
}
```

- **⏱️ Complexity:** all three are `O(n)` time (one visit per node), `O(h)` space.
  The sentinel trick is what drops `isBalanced` from a naive `O(n²)` to `O(n)`.
- **🎯 How to recognise it:** "longest path", "maximum sum path", "is it balanced",
  "any-node-to-any-node" → you need a DFS that distinguishes *through* vs *returned*.
- **🎤 How interviewers probe it:** *"What does your recursion return, and why is it
  different from your answer?"* — if you can articulate the through-vs-return split
  crisply, you have demonstrated the exact insight they are testing.

---

## Lowest common ancestor

The **LCA** of nodes `p` and `q` is the **deepest** node that has both as
descendants (a node is its own ancestor). Four situations, four techniques:

### In a BST — O(h) using the value split

Because a BST is ordered, you never need to search both sides. Walk down from the
root: if both `p` and `q` are smaller, go left; if both larger, go right; the moment
they **split** (one on each side, or one equals the node), you are standing on the
LCA.

```kotlin
fun lcaBST(root: TreeNode?, p: TreeNode, q: TreeNode): TreeNode? {
    var node = root
    while (node != null) {
        node = when {
            p.`val` < node.`val` && q.`val` < node.`val` -> node.left   // both left
            p.`val` > node.`val` && q.`val` > node.`val` -> node.right  // both right
            else -> return node                                          // split → LCA
        }
    }
    return null
}
```

- **⏱️ Complexity:** `O(h)` time, `O(1)` space. On a balanced BST, `O(log n)`.

### In a general binary tree — the post-order return

No ordering to exploit, so search both subtrees and let the answers bubble up. This
is a beautiful application of the [DFS return pattern](#the-dfs-return-value-pattern).

### 🧠 Why it works

Each call returns "a node I found (`p`, `q`, or an LCA) in my subtree, else null". At
any node: if the left subtree reports a find **and** the right subtree reports a
find, then `p` and `q` are on opposite sides, so **this node is their LCA**. If only
one side reports, pass that report upward unchanged.

```kotlin
fun lowestCommonAncestor(root: TreeNode?, p: TreeNode?, q: TreeNode?): TreeNode? {
    if (root == null || root === p || root === q) return root  // found one, or dead end
    val l = lowestCommonAncestor(root.left, p, q)
    val r = lowestCommonAncestor(root.right, p, q)
    return when {
        l != null && r != null -> root         // p and q split here → LCA
        else -> l ?: r                          // bubble up whichever side found one
    }
}
```

- **⏱️ Complexity:** `O(n)` time, `O(h)` space. Assumes both nodes actually exist in
  the tree (the standard LeetCode guarantee). If they might be absent, do a
  presence-checking variant.

### With parent pointers

If each node has a `parent` link, LCA becomes the **intersection of two upward
linked lists** (see [ch.10](10-linked-lists.md)). Collect `p`'s ancestors into a
`HashSet`, then walk `q` upward until you hit one — `O(h)` time, `O(h)` space. Or use
the two-pointer "switch heads" trick for `O(1)` space.

### Many repeated queries — binary lifting

If you must answer *many* LCA queries on a static tree, preprocess with **binary
lifting** (`up[k][v]` = the `2^k`-th ancestor of `v`) for `O(n log n)` build and
`O(log n)` per query, or Euler tour + sparse-table RMQ for `O(1)` per query. That
machinery lives in
[20 · Advanced data structures](20-advanced-data-structures.md).

---

## Serialize and deserialize

**Serialize** = turn a tree into a string; **deserialize** = rebuild the identical
tree from that string (LC 297). The clean, canonical solution is **preorder with
explicit null markers**.

### 🧠 Why it works — why null markers are the whole trick

A traversal sequence of *values only* is **ambiguous** — many different trees produce
the same preorder. Writing a marker (say `#`) for every missing child records the
tree's **shape** alongside its values, and preorder is **self-terminating**: when you
rebuild, each node greedily consumes the next token, recursing left then right, and
the `#`s tell it exactly where subtrees end.

```mermaid
graph TD
    A((1)) --> B((2))
    A --> C((3))
    C --> D((4))
    C --> E((5))
```

*Serializes (preorder) to:* `1,2,#,#,3,4,#,#,5,#,#`

```kotlin
class Codec {
    fun serialize(root: TreeNode?): String {
        val sb = StringBuilder()
        fun dfs(node: TreeNode?) {
            if (node == null) { sb.append("#,"); return }   // null marker
            sb.append(node.`val`).append(',')
            dfs(node.left)
            dfs(node.right)
        }
        dfs(root)
        return sb.toString()
    }

    fun deserialize(data: String): TreeNode? {
        val tokens = data.split(',').iterator()
        fun build(): TreeNode? {
            val t = tokens.next()
            if (t == "#") return null                        // marker → no node
            val node = TreeNode(t.toInt())
            node.left = build()                              // preorder: left then right
            node.right = build()
            return node
        }
        return build()
    }
}
```

- **⏱️ Complexity:** `O(n)` both directions; `O(n)` space for the string and the call
  stack. (The trailing empty token from the final comma is never read, because
  preorder consumes exactly `2n + 1` tokens.)
- **Level-order also works.** BFS with `#` markers serializes and rebuilds just as
  well — you enqueue real children and skip `#`s. Preorder is usually shorter to
  write; level-order is natural if the problem is already phrased per level.

### Rebuilding from two traversals

> ⚠️ **You cannot rebuild a tree from inorder alone.** Inorder never tells you which
> element is the root, so structure is lost — many trees share one inorder sequence.
> You need a *second* traversal that pins the root: **preorder** (root is first) or
> **postorder** (root is last). Given distinct values, `preorder + inorder` or
> `postorder + inorder` reconstruct the tree **uniquely**.

**Build from preorder + inorder** (LC 105). Preorder's first element is the root;
find it in inorder to split into left/right sizes. The `O(1)` **index map** avoids
re-scanning inorder each call, dropping `O(n²)` → `O(n)`:

```kotlin
fun buildTree(preorder: IntArray, inorder: IntArray): TreeNode? {
    val idx = HashMap<Int, Int>()                    // value → its index in inorder
    for (i in inorder.indices) idx[inorder[i]] = i
    var pre = 0                                       // next root to place, from preorder
    fun build(lo: Int, hi: Int): TreeNode? {         // inorder range [lo, hi]
        if (lo > hi) return null
        val rootVal = preorder[pre++]
        val node = TreeNode(rootVal)
        val mid = idx[rootVal]!!                      // root's split point in inorder
        node.left = build(lo, mid - 1)               // left BEFORE right (preorder order)
        node.right = build(mid + 1, hi)
        return node
    }
    return build(0, inorder.size - 1)
}
```

**Build from postorder + inorder** (LC 106): the root is postorder's **last**
element, and because you consume postorder from the back, you must build the
**right** subtree **before** the left:

```kotlin
fun buildTreePost(inorder: IntArray, postorder: IntArray): TreeNode? {
    val idx = HashMap<Int, Int>()
    for (i in inorder.indices) idx[inorder[i]] = i
    var post = postorder.size - 1
    fun build(lo: Int, hi: Int): TreeNode? {
        if (lo > hi) return null
        val rootVal = postorder[post--]
        val node = TreeNode(rootVal)
        val mid = idx[rootVal]!!
        node.right = build(mid + 1, hi)              // RIGHT first (postorder reversed)
        node.left = build(lo, mid - 1)
        return node
    }
    return build(0, inorder.size - 1)
}
```

---

## Path problems

A whole family reduces to "carry state down a root-to-node path". Two sub-styles:
**root-to-leaf** (state resets per branch) and **any-downward-path** (needs the
prefix-sum trick).

### Root-to-leaf sums

**Path Sum** (LC 112 — does *any* root-to-leaf path hit the target?) and **Path Sum
II** (LC 113 — list them all) subtract the current value on the way down and check at
the leaf:

```kotlin
fun hasPathSum(root: TreeNode?, targetSum: Int): Boolean {
    if (root == null) return false
    if (root.left == null && root.right == null)   // leaf?
        return root.`val` == targetSum
    val rem = targetSum - root.`val`
    return hasPathSum(root.left, rem) || hasPathSum(root.right, rem)
}
```

> 🐛 **Edge case:** you must check `left == null && right == null` (a *true* leaf), not
> `root == null`. `hasPathSum(null, 0)` returning true would wrongly accept an empty
> child of a one-child node.

**Sum Root to Leaf Numbers** (LC 129) — each root-to-leaf path spells a decimal
number; sum them. Carry the running number down: `cur = cur * 10 + node.val`.

### Path Sum III — prefix sums on the path (the key trick)

**Path Sum III** (LC 437): count paths summing to the target where the path is *any*
downward segment (need not start at the root or end at a leaf). Brute force — start a
fresh downward DFS from every node — is `O(n²)`.

### 🧠 Why it works — prefix sums, but on a tree path

On an **array**, "count subarrays with sum `k`" is solved by a running prefix sum
and a hashmap of counts: a subarray `(i, j]` sums to `k` iff
`prefix[j] − prefix[i] == k`, so you look up `prefix[j] − k`. **The exact same idea
works on a tree**, where "the array" is the current **root-to-node path**. Maintain a
hashmap of prefix-sum counts *along the path*, and — crucially — **remove your
contribution as you backtrack**, so counts only ever reflect ancestors of the
current node.

```kotlin
fun pathSumIII(root: TreeNode?, targetSum: Int): Int {
    val prefix = HashMap<Long, Int>()
    prefix[0L] = 1                                  // empty prefix (path starting at root)
    var count = 0
    fun dfs(node: TreeNode?, running: Long) {
        if (node == null) return
        val curr = running + node.`val`
        count += prefix.getOrDefault(curr - targetSum, 0)   // ancestors closing a path
        prefix[curr] = prefix.getOrDefault(curr, 0) + 1
        dfs(node.left, curr)
        dfs(node.right, curr)
        prefix[curr] = prefix[curr]!! - 1           // BACKTRACK: leave the path clean
    }
    dfs(root, 0L)
    return count
}
```

- **⏱️ Complexity:** `O(n)` time, `O(n)` space (the hashmap + recursion). `Long`
  guards against overflow when values and depth are large.
- **🐛 The one bug everyone hits:** forgetting the backtracking decrement. Without it,
  a prefix sum from a *sibling* subtree leaks into the count and you overcount.

### Count Good Nodes (LC 1448)

A node is "good" if no node on the path from the root to it has a **greater** value.
Carry the running **max** down; increment when `node.val >= maxSoFar`:

```kotlin
fun goodNodes(root: TreeNode?): Int {
    fun dfs(node: TreeNode?, maxSoFar: Int): Int {
        if (node == null) return 0
        val here = if (node.`val` >= maxSoFar) 1 else 0
        val nextMax = maxOf(maxSoFar, node.`val`)
        return here + dfs(node.left, nextMax) + dfs(node.right, nextMax)
    }
    return dfs(root, Int.MIN_VALUE)
}
```

---

## BST operations

Search, insert, delete — the three you must be able to write. All are `O(h)`:
`O(log n)` on a balanced tree, `O(n)` on a degenerate one.

### Search & insert

Both follow the same comparison walk that the BST property makes possible.

```kotlin
fun searchBST(root: TreeNode?, target: Int): TreeNode? {
    var node = root
    while (node != null && node.`val` != target) {
        node = if (target < node.`val`) node.left else node.right
    }
    return node
}

fun insertIntoBST(root: TreeNode?, value: Int): TreeNode? {
    if (root == null) return TreeNode(value)       // fell off the tree → new leaf here
    when {
        value < root.`val` -> root.left = insertIntoBST(root.left, value)
        value > root.`val` -> root.right = insertIntoBST(root.right, value)
        else -> return root                         // strict BST: duplicate already exists
    }
    return root
}
```

New keys always land as a **leaf** — you never reshuffle existing nodes on insert.
This version follows the chapter's **strict BST** contract and leaves the tree
unchanged when the key already exists. If a problem permits duplicates, choose and
document one policy, such as "equal keys go right," in every operation.

### Delete — the three cases (LC 450)

Deletion is the interesting one because a deleted node may have children that need
re-homing. Three cases:

```mermaid
flowchart TD
    F["find node with key"] --> Z{"how many children?"}
    Z -->|0 leaf| A["just remove it"]
    Z -->|1 child| B["replace node with its only child"]
    Z -->|2 children| C["copy inorder successor's value in, then delete successor from right subtree"]
```

1. **Leaf (0 children):** unlink it — return `null` to the parent.
2. **One child:** splice it out — return that single child to the parent.
3. **Two children:** you cannot just remove it. Replace its value with its **inorder
   successor** (the smallest key in the right subtree — the next value in sorted
   order), then delete that successor from the right subtree (the successor has *at
   most one* child, so it collapses to case 1 or 2).

```kotlin
fun deleteNode(root: TreeNode?, key: Int): TreeNode? {
    if (root == null) return null
    when {
        key < root.`val` -> root.left = deleteNode(root.left, key)
        key > root.`val` -> root.right = deleteNode(root.right, key)
        else -> {                                   // found the node to delete
            if (root.left == null) return root.right     // cases 1 & 2
            if (root.right == null) return root.left
            var succ = root.right!!                 // case 3: inorder successor
            while (succ.left != null) succ = succ.left!!   // = leftmost of right subtree
            root.`val` = succ.`val`                 // copy value up
            root.right = deleteNode(root.right, succ.`val`)  // delete the successor
        }
    }
    return root
}
```

- **⏱️ Complexity:** `O(h)`. **You could symmetrically use the inorder *predecessor***
  (largest in the left subtree) — both are correct.

### 🐛 BST bugs & edge cases

- **Duplicates.** The strict BST definition forbids them. If a problem allows dupes,
  fix a convention (e.g. equal keys go right) and apply it *everywhere*.
- **`Int` overflow in validation.** Use `Long` bounds or a running previous value.
- **Confusing "subtree bound" with "immediate parent".** A node can satisfy its
  parent yet violate an ancestor — validation must thread the *tightest* bound down,
  which is exactly why the inorder or `(min, max)` methods are correct and the
  "compare only to children" method is wrong.

---

## Balanced trees (AVL and red-black)

You will rarely be asked to *code* rotations in a big-tech loop. You **will** be
asked *conceptual* questions: "why do balanced trees exist?", "what does Java's
`TreeMap` use?", "when would you reach for one?". Know the guarantees, not the
rotation code.

### Why balancing exists

A plain BST built from sorted input degrades to an `O(n)` spine (shown
[earlier](#the-n-vs-height-relations-know-these-cold)). Self-balancing trees perform
`O(1)`-ish local restructurings (**rotations**) on insert/delete to *guarantee*
`O(log n)` height — no matter the insertion order.

```mermaid
flowchart LR
    A["right-heavy: x < y, chain x->y->z"] -->|left rotation about x| B["balanced: y as root, x left, z right"]
```

A **rotation** is a constant-time pointer re-wiring that changes the tree's height
locally **without breaking the BST ordering** (an inorder walk is unchanged before
and after). That "inorder is preserved" property is why rotations are safe.

### AVL vs red-black — the guarantees

| Property | **AVL tree** | **Red-black tree** |
|----------|--------------|--------------------|
| Balance rule | Heights of a node's two subtrees differ by **≤ 1** | 5 colour invariants (see below) |
| Height bound | ≤ `1.44 · log₂ n` (tighter) | ≤ `2 · log₂(n + 1)` (looser) |
| Lookups | **Faster** (more rigidly balanced) | Slightly slower |
| Insert/delete rotations | More frequent rebalancing | **Fewer** — cheaper writes |
| Best when | Read-heavy workloads | Write-heavy / general purpose |

**Red-black invariants** (the "what does TreeMap use?" answer): every node is red or
black; the root is black; red nodes can't have red children (no two reds in a row);
every root-to-null path passes the same number of black nodes; null leaves count as
black. Together these force the longest path to be at most twice the shortest → `O(log n)`.

> 💡 **The interview soundbite.** *"Java's `TreeMap` and `TreeSet` are red-black
> trees; C++ `std::map`/`std::set` are too. Red-black trees trade slightly weaker
> balance for cheaper inserts, which suits a general-purpose ordered map."* And when
> a problem needs **sorted order plus `O(log n)` insert/delete/search plus
> floor/ceiling/range queries**, say: *"I'd use a balanced BST — in Kotlin/JVM, a
> `TreeMap`."* See [ch.12](12-heaps-and-priority-queues.md#-when-not-to-reach-for-a-heap)
> for when `TreeMap`/`TreeSet` beats a heap.

Kotlin/JVM has no *balanced BST literal*, but `java.util.TreeMap` / `TreeSet` give
you one with `firstKey`, `lastKey`, `floorKey`, `ceilingKey`, `headMap`, `tailMap`,
`subMap` — all `O(log n)`.

---

## N-ary trees and the graph bridge

An **N-ary tree** lets each node have an arbitrary list of children:

```kotlin
class Node(var `val`: Int) {
    var children: List<Node?> = listOf()
}
```

**Preorder and postorder** generalise directly, and BFS is unchanged except you
enqueue the whole `children` list. N-ary **inorder is not canonical**: with more than
two children, there is no single agreed place to emit the root unless the problem
defines a convention. Canonical LeetCode: N-ary Preorder (589), Postorder (590),
Level Order (429), Maximum Depth (559).

Use this concrete tree:

```mermaid
graph TD
    N1((1)) --> N3((3))
    N1 --> N2((2))
    N1 --> N4((4))
    N3 --> N5((5))
    N3 --> N6((6))
```

- **Preorder (node, then children left-to-right):** `[1, 3, 5, 6, 2, 4]`
- **Postorder (all children, then node):** `[5, 6, 3, 2, 4, 1]`
- **Level-order:** `[[1], [3, 2, 4], [5, 6]]`

```kotlin
fun naryPreorder(root: Node?): List<Int> {
    val out = ArrayList<Int>()
    fun dfs(node: Node?) {
        if (node == null) return
        out.add(node.`val`)
        for (child in node.children) dfs(child)
    }
    dfs(root)
    return out
}

fun naryPostorder(root: Node?): List<Int> {
    val out = ArrayList<Int>()
    fun dfs(node: Node?) {
        if (node == null) return
        for (child in node.children) dfs(child)
        out.add(node.`val`)
    }
    dfs(root)
    return out
}

fun naryLevelOrder(root: Node?): List<List<Int>> {
    if (root == null) return emptyList()
    val out = ArrayList<List<Int>>()
    val q = ArrayDeque<Node>()
    q.addLast(root)
    while (q.isNotEmpty()) {
        val size = q.size
        val level = ArrayList<Int>()
        repeat(size) {
            val node = q.removeFirst()
            level.add(node.`val`)
            for (child in node.children) if (child != null) q.addLast(child)
        }
        out.add(level)
    }
    return out
}
```

All three take `O(n)` time. Recursive DFS uses `O(h)` call-stack space, where `h`
is the longest root-to-leaf chain. BFS uses `O(w)` queue space, where `w` is the
widest level. **Choose DFS** for subtree answers or preorder/postorder output;
**choose BFS** for levels or minimum edge depth. Pitfalls: preserve the given child
order, skip nullable children, and still snapshot `q.size` before processing a level.

### Tree = acyclic connected graph

Here is the bridge to the next chapters. **A tree is just a special graph:**

- A tree with `n` nodes is **connected**, **acyclic**, and has exactly **`n − 1` edges**.
- Any **two** of {connected, acyclic, exactly `n − 1` edges} imply the third. This is
  precisely the argument behind *Graph Valid Tree* (LC 261).
- A **rooted** tree is an undirected tree where you pick a root and orient every edge
  away from it — which is why tree DFS never needs a "visited" set (there is only one
  path between any two nodes, so you can never revisit). **General graphs can have
  cycles and multiple paths, so they *do* need a visited set** — that single
  difference is most of what [13 · Graphs](13-graphs-fundamentals.md) is about.

**Tries** — prefix trees over strings — are another tree variant; they get full
treatment in [20 · Advanced data structures](20-advanced-data-structures.md).

### Beginner contracts for the named tree algorithms

Each row is the answer to: *what is it, when do I use it, why does it work, and what
can go wrong?*

| Algorithm | What / when | Core steps and why | Tiny example | Complexity | Alternative / pitfall |
|-----------|-------------|--------------------|--------------|------------|-----------------------|
| Recursive preorder / inorder / postorder | Visit every node in a chosen root position | Null-stop; recurse in the required order; each node is reached once | BST `2←1,→3`: inorder `[1,2,3]` | `O(n)` time, `O(h)` stack | Iterative stack avoids call overflow; moving the emit line changes the order |
| Iterative inorder | Sorted BST scan, kth smallest | Push left spine; pop/emit; move right | same tree → `[1,2,3]` | `O(n)` or `O(h+k)`, `O(h)` space | Do not forget `curr != null \|\| stack.isNotEmpty()` |
| Iterative postorder | Need children before parent without recursion | Track whether the right subtree was already completed, or reverse a modified preorder | `2←1,→3` → `[1,3,2]` | `O(n)`, `O(h)` one-stack | Compare node identity with `!==`, not values |
| Morris inorder | Inorder with constant auxiliary space | Thread predecessor to current; on second visit remove thread and emit | BST emits sorted order | `O(n)` time, `O(1)` space | Mutates temporarily; early exit can leave corrupt threads |
| Level-order BFS | Per-level output, minimum depth, views | Queue root; snapshot level size; enqueue children | `[[2],[1,3]]` | `O(n)` time, `O(w)` space | Without the size snapshot, levels mix |
| BST validation | Decide whether every key respects all ancestors | Carry open `(low, high)` bounds or require increasing inorder | `[2,1,3]` → true | `O(n)`, `O(h)` | Local parent-child checks miss ancestor violations; use `Long` bounds |
| Postorder aggregation | Height, diameter, max path, balance | Get child returns; update any through-node answer; return one extendable value | leaf returns 1 for diameter helper | `O(n)`, `O(h)` | The global answer and returned value may be different shapes |
| LCA | Deepest shared ancestor | BST: follow value side; generic tree: bubble non-null finds upward | targets on opposite root sides → root | `O(h)` BST; `O(n)` generic | Generic solution usually assumes both nodes exist |
| Serialize / deserialize | Round-trip values **and shape** | Preorder value/null tokens; rebuild by consuming one subtree at a time | `1,#,#` ↔ one node | `O(n)` time/space | Values alone are ambiguous; malformed input needs validation outside judge code |
| Rebuild from traversals | Construct tree from preorder/postorder plus inorder | Root comes from one order; index map splits inorder; recurse matching ranges | pre `[2,1,3]`, in `[1,2,3]` | `O(n)`, `O(h)` | Requires unique values unless duplicate positions are handled explicitly |
| Root-to-leaf DFS | Test or collect paths that must end at leaves | Carry sum/path downward; accept only when both children are null | `1→2`, target 3 → true | `O(n)`, `O(h)` plus output | A null child is not a leaf; backtrack mutable path lists |
| Prefix sums on a tree path | Count any downward path with target sum | Lookup `curr-target`; add current prefix; recurse; undo on return | `5→3`, target 8 → one | `O(n)` time, `O(h)`–`O(n)` space | Missing the undo mixes sibling branches |
| BST search / insert / delete | Dynamic ordered keys | Compare down one path; deletion handles 0/1/2 children | delete 2 from `1,2,3` using successor 3 | `O(h)` | Plain BST can degrade to `O(n)`; duplicate policy must be consistent |
| AVL / red-black balancing | Keep ordered-map height logarithmic under adversarial updates | Rotate locally while preserving inorder; each scheme enforces its balance rules | sorted inserts do not form a spine | `O(log n)` search/update | Use `TreeMap` in interviews; hand-coding rotations is error-prone unless requested |
| N-ary preorder / postorder / BFS | Traverse nodes with any child count | Loop through children in stored order; emit before, after, or by level | example above gives three expected orders | `O(n)`; DFS `O(h)`, BFS `O(w)` | No canonical N-ary inorder; nullable children and order still matter |

---

## 📋 Problem set — trees and BSTs

Ordered easy → hard. ⭐ = must-do (heavy Blind-75 / NeetCode-150 overlap). Six are
worked in full; the rest are compact triggers.

### 🧩 Worked: 1. Validate Binary Search Tree — LC 98 ⭐

🔗 **[LeetCode 98 · Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/)** — *Medium*

**Medium.** The canonical "do you *really* understand the BST property" filter.

- **Restate:** decide whether a binary tree obeys the BST property at *every* node.
- **Example / expected output:** root `[2,1,3]` → `true`; root
  `[5,1,4,null,null,3,6]` → `false`.
- **Extracted contract:** input is an arbitrary binary tree, duplicates are invalid,
  and values may equal `Int.MIN_VALUE` / `Int.MAX_VALUE`; return one boolean in
  `O(n)` time.
- **Extracted clues:** "is this a valid BST" — and the seductive-but-wrong instinct to
  compare each node only to its immediate children.
- **Brute force / wrong idea:** checking `left.val < node.val < right.val` locally is
  **wrong** — a node deep in the left subtree can exceed the root yet still be less
  than its parent. You must enforce an *inherited* bound.
- **Key insight:** thread a **`(low, high)` open interval** down the recursion; each
  node must lie strictly inside it, and it tightens the bound for its children.
  (Equivalent to the inorder-strictly-increasing check shown
  [earlier](#why-inorder-on-a-bst-is-sorted).)
- **Alternatives / trade-offs:** inorder with a previous value is equally `O(n)` and
  concise; bounds mirror the definition more directly and identify the violated
  ancestor constraint. Building an inorder list then checking it wastes `O(n)` space.
- **Correctness invariant:** `valid(node, low, high)` is called only with the tightest
  open interval allowed by **all** ancestors; it returns true iff every key in that
  subtree respects that interval.

```kotlin
fun isValidBST(root: TreeNode?): Boolean {
    fun valid(node: TreeNode?, low: Long, high: Long): Boolean {
        if (node == null) return true
        if (node.`val` <= low || node.`val` >= high) return false
        return valid(node.left, low, node.`val`.toLong()) &&      // right bound tightens
               valid(node.right, node.`val`.toLong(), high)       // left bound tightens
    }
    return valid(root, Long.MIN_VALUE, Long.MAX_VALUE)
}
```

- **Code walkthrough:** (1) an empty subtree is valid; (2) reject a key outside its
  inherited interval; (3) recurse left with `high = node.val`; (4) recurse right with
  `low = node.val`; (5) require both subtrees to pass.
- **Dry run** on `[5, 1, 4, null, null, 3, 6]` (root 5, right child 4 has children 3, 6):

| Node | low | high | Check | Result |
|------|-----|------|-------|--------|
| 5 | −∞ | +∞ | 5 in range | ok |
| 1 | −∞ | 5 | 1 in range | ok |
| 4 | 5 | +∞ | **4 ≤ 5** | ❌ fail |

  The `4` is a right descendant of `5`, so its lower bound is `5`; `4` violates it →
  correctly rejected. A naive local check would have missed this.

- **Complexity:** `O(n)` time, `O(h)` space. **Why it works:** the interval is the
  *tightest* constraint any ancestor imposes; satisfying it everywhere is exactly the
  BST property.
- **Variants:** return the largest valid BST subtree (LC 333); *Recover BST* (99)
  swaps the fix — find the two out-of-order nodes via inorder and swap them back.

### 🧩 Worked: 2. Kth Smallest Element in a BST — LC 230 ⭐

🔗 **[LeetCode 230 · Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/)** — *Medium*

**Medium.** Cements "inorder(BST) = sorted" and the early-stop.

- **Restate:** return the kth smallest key in a BST (1-indexed).
- **Example / expected output:** BST `[3,1,4,null,2]`, `k = 2` → `2`.
- **Extracted contract:** the root is a valid BST and `1 <= k <= nodeCount`; return a
  key, not the kth distinct key after deduplication. A skewed tree may have `h=n`.
- **Extracted clues:** "kth smallest" + "BST" → inorder, counting.
- **Brute force:** full inorder into a list, return `list[k-1]` — `O(n)` time and
  space. Fine, but wasteful.
- **Key insight:** inorder yields ascending order, so **stop at the kth emission** —
  no need to traverse the rest.
- **Alternatives / trade-offs:** recursive inorder is shorter but needs shared
  counter/result state; quickselect ignores the BST's ordering; subtree-size
  augmentation costs extra update bookkeeping but answers repeated ranks in `O(h)`.
- **Correctness invariant:** immediately before each pop, the stack stores the path
  to the smallest not-yet-emitted node; therefore emissions are strictly increasing,
  and `remaining == 0` identifies rank `k`.

```kotlin
fun kthSmallest(root: TreeNode?, k: Int): Int {
    val stack = ArrayDeque<TreeNode>()
    var curr = root
    var remaining = k
    while (curr != null || stack.isNotEmpty()) {
        while (curr != null) { stack.addLast(curr); curr = curr.left }
        curr = stack.removeLast()
        if (--remaining == 0) return curr.`val`     // kth node in sorted order
        curr = curr.right
    }
    return -1                                        // k > n (won't happen per constraints)
}
```

- **Code walkthrough:** (1) push the entire left spine; (2) pop the next inorder node;
  (3) decrement the unfilled rank; (4) return at zero; (5) otherwise move to its right
  subtree and repeat.
- **Dry run** on BST `[3,1,4,null,2]`, `k = 2`. Inorder emits `1, 2, 3, 4`:

| Step | Emitted | remaining |
|------|---------|-----------|
| pop 1 | 1 | 1 |
| pop 2 | 2 | **0 → return 2** |

- **Complexity:** `O(h + k)` time, `O(h)` space.
- **Follow-up (very common):** *"What if the BST is modified often and you need many
  kth queries?"* → augment each node with its **subtree size**; then descend using
  those counts in `O(h)` per query. Store counts, update on insert/delete.
- **Variants:** kth *largest* → reverse inorder (right, root, left).

### 🧩 Worked: 3. Binary Tree Maximum Path Sum — LC 124 ⭐

🔗 **[LeetCode 124 · Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/)** — *Hard*

**Hard.** The definitive test of the [through-vs-return](#the-dfs-return-value-pattern)
distinction.

- **Restate:** find the maximum sum of any path (a sequence of connected nodes, going
  up and back down at most once), where the path need not touch the root or a leaf.
- **Example / expected output:** `[-10,9,20,null,null,15,7]` → `42`, from
  `15 → 20 → 7`.
- **Extracted contract:** the tree is non-empty, values may be negative, endpoints
  are arbitrary, and a node may appear only once in a path; target `O(n)`.
- **Extracted clues:** "maximum path sum", any-to-any, values can be negative.
- **Brute force:** try every pair of nodes and the unique path between them — `O(n²)`
  or worse.
- **Key insight:** at each node the best path **through** it uses the node plus the
  best *non-negative* downward gain from **each** side; but the value **returned** to
  the parent may use **only one** side (a path can't fork twice and still be a path).
- **Alternatives / trade-offs:** explicitly enumerating endpoint pairs is quadratic;
  storing every downward path sum also explodes. The same postorder skeleton solves
  diameter by changing "sum" to "edge count".
- **Correctness invariant:** `gain(node)` returns the best sum of a path that starts
  at `node` and extends down at most one child. After processing node `u`, `best`
  includes the best path whose highest node is each processed node, including `u`.

```kotlin
fun maxPathSum(root: TreeNode?): Int {
    var best = Int.MIN_VALUE
    fun gain(node: TreeNode?): Int {
        if (node == null) return 0
        val l = maxOf(gain(node.left), 0)           // clamp: skip negative branches
        val r = maxOf(gain(node.right), 0)
        best = maxOf(best, node.`val` + l + r)      // best path THROUGH this node
        return node.`val` + maxOf(l, r)             // extendable gain RETURNED upward
    }
    gain(root)
    return best
}
```

- **Code walkthrough:** (1) recurse for child gains; (2) clamp negative gains to zero;
  (3) test the legal two-branch path through this node against `best`; (4) return the
  node plus only the better branch so the parent still receives a path, not a fork.
- **Dry run** on `[-10, 9, 20, null, null, 15, 7]`:

| Node | l | r | through = val+l+r | best | return = val+max(l,r) |
|------|---|---|-------------------|------|-----------------------|
| 15 | 0 | 0 | 15 | 15 | 15 |
| 7 | 0 | 0 | 7 | 15 | 7 |
| 20 | 15 | 7 | **42** | **42** | 35 |
| 9 | 0 | 0 | 9 | 42 | 9 |
| −10 | 9 | 35 | 34 | 42 | 25 |

  Answer **42** = `15 + 20 + 7`, a path that bends through `20` and is therefore never
  returned upward. That is the crux.

- **Complexity:** `O(n)` time, `O(h)` space. **Why it works:** for every node `u`, the
  through-value is the **best** path whose highest node is `u`. Taking the maximum of
  those `n` candidates covers the optimal path; the algorithm does not enumerate
  every possible path individually.
- **Variants:** *Diameter* (543) is the same shape counting edges; *House Robber III*
  (337) returns a `(rob, skip)` pair instead of a single gain.

### 🧩 Worked: 4. Lowest Common Ancestor of a Binary Tree — LC 236 ⭐

🔗 **[LeetCode 236 · Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/)** — *Medium*

**Medium.** The archetypal post-order "bubble a find upward".

- **Restate:** given two nodes in a binary tree (no BST ordering, no parent
  pointers), return their lowest common ancestor.
- **Example / expected output:** in `[3,5,1,6,2,0,8]`, `p=5`, `q=1` → node `3`;
  with `p=5`, `q=2` → node `5`.
- **Extracted contract:** inputs are node **references**, both targets exist, and a
  node counts as its own ancestor; the tree is not promised to be a BST.
- **Extracted clues:** "lowest/least common ancestor" in a *general* binary tree.
- **Brute force:** find the root-to-`p` and root-to-`q` paths as lists, then walk both
  until they diverge — `O(n)` time but two passes and `O(n)` extra space.
- **Key insight:** one post-order DFS. A node is the LCA iff `p` and `q` are found in
  **different** subtrees of it (or the node itself is one of them).
- **Alternatives / trade-offs:** parent pointers turn it into ancestor-set or
  linked-list intersection; a BST permits an `O(h)` split walk; many static queries
  justify binary-lifting preprocessing.
- **Correctness invariant:** each call returns `null` if neither target is below it,
  the found target if exactly one is below it, or the already-determined LCA if both
  are below it.

```kotlin
fun lowestCommonAncestor(root: TreeNode?, p: TreeNode?, q: TreeNode?): TreeNode? {
    if (root == null || root === p || root === q) return root
    val l = lowestCommonAncestor(root.left, p, q)
    val r = lowestCommonAncestor(root.right, p, q)
    return if (l != null && r != null) root else (l ?: r)
}
```

- **Code walkthrough:** (1) stop at null or either target; (2) collect left and right
  reports; (3) if both report, the targets split here, so return this node; (4)
  otherwise propagate the sole non-null report.
- **Dry run** on `[3, 5, 1, 6, 2, 0, 8]`, `p = 5`, `q = 1`:

| Node | left result | right result | returns |
|------|-------------|--------------|---------|
| 6 | null | null | null |
| 2 | null | null | null |
| 5 | (is p) | — | **5** |
| 0, 8 | null | null | null |
| 1 | (is q) | — | **1** |
| 3 | 5 | 1 | **3** (both sides non-null → LCA) |

- **Complexity:** `O(n)` time, `O(h)` space.
- **Follow-ups:** *with parent pointers* → treat as
  [linked-list intersection](10-linked-lists.md); *many queries* → binary lifting in
  [ch.20](20-advanced-data-structures.md); *BST version* (235) → the `O(h)` value
  split.

### 🧩 Worked: 5. Serialize and Deserialize Binary Tree — LC 297 ⭐

🔗 **[LeetCode 297 · Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/)** — *Hard*

**Hard** (mechanically easy once you see it). Tests encoding *structure*, not just
values.

- **Restate:** implement `serialize(tree) -> String` and `deserialize(String) -> tree`
  that round-trip any binary tree.
- **Example / expected output:** `[1,2,3,null,null,4,5]` serializes as
  `1,2,#,#,3,4,#,#,5,#,#`; deserializing that string reconstructs the same shape and
  values.
- **Extracted contract:** arbitrary shape and integer values are allowed; the encoded
  format may be custom but must round-trip null and non-null trees in `O(n)`.
- **Extracted clues:** "encode a tree to a string and back", design `Codec`.
- **Brute force / trap:** serializing inorder only — **irreversible**, because inorder
  loses the root position (see [why](#serialize-and-deserialize)).
- **Key insight:** **preorder + explicit null markers** captures values *and* shape,
  and preorder is self-terminating on rebuild.
- **Alternatives / trade-offs:** level-order with null markers is easier to inspect
  but usually longer; preorder is compact and recursive. A BST can omit markers if
  bounds are used while rebuilding.
- **Correctness invariant:** every real node emits one value followed by encodings of
  exactly two child slots; every `build()` consumes exactly one subtree encoding.

```kotlin
class Codec {
    fun serialize(root: TreeNode?): String = buildString {
        fun dfs(n: TreeNode?) {
            if (n == null) { append("#,"); return }
            append(n.`val`).append(',')
            dfs(n.left); dfs(n.right)
        }
        dfs(root)
    }

    fun deserialize(data: String): TreeNode? {
        val it = data.split(',').iterator()
        fun build(): TreeNode? {
            val t = it.next()
            if (t == "#") return null
            return TreeNode(t.toInt()).apply { left = build(); right = build() }
        }
        return build()
    }
}
```

- **Code walkthrough:** serialization emits root, then left and right, writing `#`
  for each missing slot. Deserialization consumes the same stream: `#` returns null;
  a value creates a node, then recursively fills its left and right fields.
- **Dry run:** tree `[1, 2, 3, null, null, 4, 5]` serializes to
  `1,2,#,#,3,4,#,#,5,#,#`. Deserialization reads `1` (root), recurses left → `2`, whose
  two children are `#,#`, back up to `1`'s right → `3`, etc. — reproducing the tree
  exactly.
- **Complexity:** `O(n)` time and space each way.
- **Variants:** *Serialize a BST* (449) needs no null markers — bounds let you rebuild
  from preorder alone, so the string is shorter. *Serialize an N-ary tree* (428) also
  encodes each node's **child count**.

### 🧩 Worked: 6. Path Sum III — LC 437 ⭐

🔗 **[LeetCode 437 · Path Sum III](https://leetcode.com/problems/path-sum-iii/)** — *Medium*

**Medium.** The tree incarnation of "subarray sum equals k".

- **Restate:** count downward paths (any start, any end, parent→child direction) whose
  values sum to a target.
- **Example / expected output:** tree
  `[10,5,-3,3,2,null,11,3,-2,null,1]`, target `8` → `3`.
- **Extracted contract:** paths must move parent-to-child but may start/end anywhere;
  negative values prevent sliding-window tricks, and prefix sums should use `Long`.
- **Extracted clues:** "count paths that sum to k", path need not start at root or end at
  a leaf.
- **Brute force:** from every node, DFS downward summing — `O(n²)` (or `O(n·h)`).
- **Key insight:** running **prefix sum along the current root-to-node path** + a
  hashmap of prefix counts; a path ending here with sum `k` exists once per ancestor
  whose prefix equals `curr − k`. **Backtrack** the hashmap on the way up.
- **Alternatives / trade-offs:** the start-from-every-node DFS is simpler and may be
  acceptable on tiny trees; copying a prefix map per branch is correct but costs
  avoidable time and space. One shared map plus undo keeps the traversal linear.
- **Correctness invariant:** while visiting a node, `prefix[s]` counts occurrences of
  sum `s` on the current root-to-parent chain only; decrementing on return prevents
  sibling paths from being combined.

```kotlin
fun pathSum(root: TreeNode?, targetSum: Int): Int {
    val prefix = HashMap<Long, Int>().apply { put(0L, 1) }
    var count = 0
    fun dfs(node: TreeNode?, running: Long) {
        if (node == null) return
        val curr = running + node.`val`
        count += prefix.getOrDefault(curr - targetSum, 0)
        prefix[curr] = prefix.getOrDefault(curr, 0) + 1
        dfs(node.left, curr); dfs(node.right, curr)
        prefix[curr] = prefix[curr]!! - 1            // undo before returning to parent
    }
    dfs(root, 0L)
    return count
}
```

- **Code walkthrough:** (1) extend the running sum; (2) add
  `prefix[curr-target]` to the answer; (3) publish `curr` for descendants; (4) recurse
  both sides; (5) undo `curr` before returning.
- **Dry run** on `[10,5,-3,3,2,null,11,3,-2,null,1]`, target `8`:

| Closing node | `curr` | lookup `curr-8` | matching path |
|--------------|--------|-----------------|---------------|
| left `3` below `5` | 18 | 10 exists | `5→3` |
| `1` below `2` | 18 | 10 exists | `5→2→1` |
| `11` below `-3` | 18 | 10 exists | `-3→11` |

  The backtracking removal means the `10` used at each close is an actual ancestor,
  never a prefix from a sibling branch. Answer **3**.
- **Complexity:** `O(n)` time, `O(n)` space. **Why it works:** identical to the array
  prefix-sum argument, restricted to the ancestor chain by the backtracking undo.
- **Variants:** *Longest path with equal 0/1 sums*, *paths XOR-ing to a value* — same
  prefix-on-path skeleton with a different combiner.

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| LC 104 ⭐ | [Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) | Easy | "depth / height" | `1 + max(depthL, depthR)`; counts **nodes** here | `O(n)` / `O(h)` |
| LC 111 | [Minimum Depth of Binary Tree](https://leetcode.com/problems/minimum-depth-of-binary-tree/) | Easy | "min depth" | BFS (first leaf) beats DFS; a one-child node is **not** a leaf | `O(n)` |
| LC 226 ⭐ | [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) | Easy | "mirror / flip" | Swap children at every node (any order) | `O(n)` |
| LC 100 | [Same Tree](https://leetcode.com/problems/same-tree/) | Easy | "identical?" | Compare structure + value in lockstep | `O(n)` |
| LC 101 ⭐ | [Symmetric Tree](https://leetcode.com/problems/symmetric-tree/) | Easy | "mirror of itself" | Compare `(L.left, R.right)` and `(L.right, R.left)` | `O(n)` |
| LC 112 ⭐ | [Path Sum](https://leetcode.com/problems/path-sum/) | Easy | "root-to-leaf == target" | Subtract down; test at a true leaf | `O(n)` |
| LC 543 ⭐ | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | Easy | "longest path" | `best = max(leftH + rightH)`; return `1+max` | `O(n)` |
| LC 110 ⭐ | [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | Easy | "height-balanced" | Height DFS with `-1` sentinel for early exit | `O(n)` |
| LC 108 | Convert Sorted Array to BST | Easy | "sorted array → balanced BST" | Pick the **middle** as root, recurse halves | `O(n)` |
| LC 235 ⭐ | LCA of a BST | Medium | "LCA" + BST | Descend until `p`, `q` split by value | `O(h)` |
| LC 102 ⭐ | Level Order Traversal | Medium | "per level" | BFS with the **size snapshot** idiom | `O(n)` |
| LC 103 | Zigzag Level Order | Medium | "alternate direction" | BFS; reverse odd levels | `O(n)` |
| LC 199 ⭐ | Right Side View | Medium | "what you see from the right" | BFS; last node per level (or DFS right-first, depth-keyed) | `O(n)` |
| LC 105 ⭐ | Build Tree (preorder + inorder) | Medium | "reconstruct from two orders" | Preorder gives roots; index-map splits inorder | `O(n)` |
| LC 106 | Build Tree (postorder + inorder) | Medium | same | Consume postorder from the back; **right before left** | `O(n)` |
| LC 114 | [Flatten Binary Tree to Linked List](https://leetcode.com/problems/flatten-binary-tree-to-linked-list/) | Medium | "flatten to preorder list" | Rewire right-pointers; Morris-style `O(1)` variant | `O(n)` |
| LC 116/117 | Populating Next Right Pointers | Medium | "connect same-level nodes" | BFS, or use existing `next` links for `O(1)` space | `O(n)` |
| LC 129 | [Sum Root to Leaf Numbers](https://leetcode.com/problems/sum-root-to-leaf-numbers/) | Medium | "path spells a number" | Carry `cur*10 + val`; add at leaves | `O(n)` |
| LC 1448 | Count Good Nodes | Medium | "no bigger ancestor" | Carry running **max** down the path | `O(n)` |
| LC 662 | [Maximum Width of Binary Tree](https://leetcode.com/problems/maximum-width-of-binary-tree/) | Medium | "widest level" | BFS with `Long` indices; normalise by the first index each level before `2i`, `2i+1` | `O(n)` |
| LC 222 | [Count Complete Tree Nodes](https://leetcode.com/problems/count-complete-tree-nodes/) | Medium | "count nodes, complete tree" | Compare left/right spine heights → `O(log² n)` | `O(log² n)` |
| LC 230 ⭐ | Kth Smallest in a BST | Medium | "kth smallest" + BST | Inorder, stop at k | `O(h + k)` |
| LC 98 ⭐ | Validate BST | Medium | "is it a BST" | `(low, high)` bounds or inorder-increasing | `O(n)` |
| LC 450 | [Delete Node in a BST](https://leetcode.com/problems/delete-node-in-a-bst/) | Medium | "delete a key" | Three cases; two-children → inorder successor | `O(h)` |
| LC 99 | [Recover Binary Search Tree](https://leetcode.com/problems/recover-binary-search-tree/) | Medium | "two nodes swapped" | Inorder finds the 1–2 inversions; swap them | `O(n)`, `O(1)` Morris |
| LC 236 ⭐ | LCA of a Binary Tree | Medium | "LCA", general tree | Post-order; both sides non-null → this node | `O(n)` |
| LC 863 | All Nodes Distance K | Medium | "distance k from a target" | Add parent pointers → BFS on the resulting graph | `O(n)` |
| LC 337 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | Medium | "no two adjacent on a tree" | DFS returns `(rob, skip)` pair | `O(n)` |
| LC 124 ⭐ | Max Path Sum | Hard | "max path any-to-any" | through vs return; clamp negatives | `O(n)` |
| LC 297 ⭐ | Serialize/Deserialize | Hard | "encode a tree" | Preorder + null markers | `O(n)` |
| LC 987 | Vertical Order Traversal | Hard | "group by column" | DFS/BFS keyed by `(col, row, val)`, then sort | `O(n log n)` |

---

## 📚 References & further reading

**Deep dives**
- [Binary search tree (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_tree) — the ordering invariant and why in-order yields sorted output.
- [Tree traversal (Wikipedia)](https://en.wikipedia.org/wiki/Tree_traversal) — pre / in / post / level order, recursive and iterative.
- [Self-balancing BST (Wikipedia)](https://en.wikipedia.org/wiki/Self-balancing_binary_search_tree) — why `O(log n)` needs balancing, framing red-black and AVL.
- [Sedgewick · Binary search trees](https://algs4.cs.princeton.edu/32bst/) — full BST code, Hibbard deletion, and analysis.

**Visualise it**
- [VisuAlgo · BST / AVL](https://visualgo.net/en/bst) — watch inserts, deletes and rotations preserve the invariant.
- [USFCA · Binary search tree](https://www.cs.usfca.edu/~galles/visualization/BST.html) — single-step traversals and deletions.

**Practice**
- [NeetCode · Trees](https://neetcode.io/practice) — DFS/BFS, BST validation, LCA and serialization.
- [USACO Guide · Introduction to trees](https://usaco.guide/silver/intro-tree) — rooting, subtree sizes, and traversal problems.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [10 · Linked Lists](10-linked-lists.md) | [README](README.md) | [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) |
