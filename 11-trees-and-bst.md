# 11 · Trees & Binary Search Trees

> **Trees are recursion made visible.** Almost every tree problem is "do something
> to the children, combine their answers, return upward" — once you can decide
> *what each call returns*, half the interview is solved. This chapter builds that
> instinct from traversals up to **lowest common ancestor (LCA)**, serialisation,
> and the **binary search tree (BST)** invariant that quietly powers a dozen "hard"
> problems.

> 🧠 **Reframe:** Stop thinking of a tree as a giant diagram you have to navigate all at once. Every node is the root of its own smaller tree. Write a contract for **one node** — what information flows *down* via parameters and what summary flows *up* via the return value — and recursion handles the rest.

**In this chapter:**
[Terminology](#terminology) ·
[The TreeNode](#the-treenode) ·
[Decode the question](#-decode-the-question-before-choosing-a-traversal) ·
[Traversals](#traversals) ·
[Why inorder on a BST is sorted](#why-inorder-on-a-bst-is-sorted) ·
[The DFS return-value pattern](#the-dfs-return-value-pattern) ·
[Lowest common ancestor](#lowest-common-ancestor) ·
[Serialise & deserialise](#serialize-and-deserialize) ·
[Path problems](#path-problems) ·
[BST operations](#bst-operations) ·
[Balanced trees](#balanced-trees-avl-and-red-black) ·
[N-ary trees & the graph bridge](#n-ary-trees-and-the-graph-bridge) ·
[Problem set](#-problem-set--trees-and-bsts) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Terminology

Get this vocabulary exact. Interviewers use it precisely, and a single confusion
(**depth vs height**) causes more off-by-one bugs than anything else in this topic.

> 🌍 **Real-world analogy.** A company organisational hierarchy. The chief executive
is the root with no manager; department heads are internal nodes managing teams;
individual contributors with no direct reports are leaves. Every employee reports to
exactly one manager, so there are no reporting cycles.

| Term | Definition |
|------|------------|
| **Node** | A single element holding a value and links to children. |
| **Edge** | The link between a parent and a child. A tree with `n` nodes has exactly **`n − 1` edges**. |
| **Root** | The single node with no parent. Entry point for all traversals. |
| **Leaf** | A node with **no children** (both child links are null). |
| **Internal node** | A node with at least one child (non-leaf). |
| **Parent / child** | Directly connected nodes, one level apart. |
| **Ancestor / descendant** | Reachable by stepping strictly up toward the root / strictly down toward leaves. |
| **Sibling** | Nodes sharing the exact same parent. |
| **Subtree** | A node together with *all* its descendants. |
| **Size** | The total number of nodes in the (sub)tree. |

### Depth vs height — the one everyone confuses

```mermaid
graph TD
    A["A depth 0, height 2"] --> B["B depth 1, height 1"]
    A --> C["C depth 1, height 0"]
    B --> D["D depth 2, height 0"]
    B --> E["E depth 2, height 0"]
```

- **Depth of a node** = number of edges on the path **from the root down to it**.
  The root has depth `0`. Depth is measured strictly **from the top down**.
- **Height of a node** = number of edges on the **longest path down to a leaf**.
  A leaf has height `0`. Height is measured strictly **from the bottom up**.
- **Height of the tree** = height of the root = depth of the deepest node.

> ⚠️ **The classic trap.** "Depth of the tree" is not a formal term — trees have a
> *height*; *nodes* have a depth. Some textbooks and LeetCode count **nodes** on
> the path instead of edges, so a single leaf has height `1` not `0`. **Always state
> your convention.** In this guide: **edges**, so leaf height = 0. LeetCode
> *Maximum Depth of Binary Tree* (104) counts **nodes**, so a root-only tree is `1`.

### Shapes of binary trees

A **binary tree** = every node has ≤ 2 children (`left`, `right`). Four special
shapes come up constantly, and they are *not* synonyms:

```mermaid
graph TD
    subgraph Perfect
        P1["1"] --> P2["2 (children: 4, 5)"]
        P1 --> P3["3 (children: 6, 7)"]
    end
    subgraph Complete
        C1["1"] --> C2["2"]
        C1 --> C3["3 (left child: 6)"]
        C2 --> C4["4"]
        C2 --> C5["5"]
    end
    subgraph Full
        F1["1"] --> F2["2"]
        F1 --> F3["3"]
        F3 --> F6["6"]
        F3 --> F7["7"]
    end
```

| Shape | Rule | Node count relation |
|-------|------|---------------------|
| **Full** (strict / proper) | Every node has **0 or 2** children — never exactly 1. | Leaves = internal nodes + 1. |
| **Complete** | Every level is full **except possibly the last**, which fills strictly **left to right**. | Shape of a **binary heap** ([ch.12](12-heaps-and-priority-queues.md)). |
| **Perfect** | All internal nodes have 2 children **and** all leaves share the same depth. | Exactly `n = 2^(h+1) − 1` nodes; `h = log₂(n+1) − 1`. |
| **Balanced** | Height is bounded by `O(log n)` — subtrees stay roughly equal. | **AVL tree**, named after its inventors Adelson-Velsky and Landis: heights differ by ≤ 1. |

### The n-vs-height relations (know these cold)

For a binary tree with `n` nodes and height `h` (in edges):

- **Minimum height:** `h ≥ ⌈log₂(n + 1)⌉ − 1`. Packed into a perfect tree
  (`n = 2^(h+1) − 1`), height cannot drop below `Ω(log n)`. Balanced operations
  run in `O(log n)`.
- **Maximum height:** `h = n − 1`. Degenerates into a **linked list** spine.
- **Random BST:** `n` keys in random order yield expected height `Θ(log n)`
  (expected depth ≈ `2 ln n`). Operations run in `O(log n)` on average.
- **Adversarial BST:** inserting sorted keys (`1, 2, 3, …`) sends every key right,
  collapsing the tree into an `O(n)` chain where search/insert take **`O(n)`**.
  This failure mode is why self-balancing trees (AVL, red-black) exist — see
  [Balanced trees](#balanced-trees-avl-and-red-black).

```mermaid
graph TD
    subgraph "Sorted insert 1,2,3,4 -> O(n) spine"
        S1["1"] --> S2["2"]
        S2 --> S3["3"]
        S3 --> S4["4"]
    end
```

> 🏭 **Where this is actually used.** Filesystem directory trees (`/usr/local/bin`),
the browser HTML Document Object Model (DOM), and compiler Abstract Syntax Trees
(ASTs) representing structured code expressions.

> 📖 **Go deeper:** [Tree data structure (Wikipedia)](https://en.wikipedia.org/wiki/Tree_(data_structure)) ·
> [Binary tree (Wikipedia)](https://en.wikipedia.org/wiki/Binary_tree)

---

## The TreeNode

Every LeetCode tree problem hands you this exact class. Memorise it. Note that
`val` is a **Kotlin keyword**, so LeetCode wraps it in backticks — you must too.

> 💡 **Shared definition:** All subsequent code blocks throughout this chapter rely on
> this `TreeNode` declaration (`val`, `left`, `right`).

```kotlin
class TreeNode(var `val`: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}
```

- The value is `` `val` `` — access it as `` node.`val` ``.
- `left` / `right` are **nullable** (`TreeNode?`). Null = "no child here". Almost
  every bug in this chapter is a missing null check, so lean on Kotlin's `?.`,
  `?:`, and `!!` deliberately.

```kotlin
// Java note: fields are `int val; TreeNode left, right;` — no backticks needed.
// Python note: `self.val`, `self.left`, `self.right`; None instead of null.
```

For an **N-ary** tree the shape changes to a list of children — covered in
[N-ary trees](#n-ary-trees-and-the-graph-bridge).

<a id="decode-the-question-before-choosing-a-traversal"></a>
### 🎯 Decode the question before choosing a traversal

Translate the prompt into a return contract before writing **depth-first search (DFS)**
or **breadth-first search (BFS)**. This table captures the decision rules worth stating.

| Prompt shape | Return contract | Clues & guarantees | Target complexity | Traversal & mechanism |
|---|---|---|---|---|
| "per level", minimum depth, side view | Levels, a depth, or one value per level | Distance from root matters; width can reach `O(n)` | `O(n)` time, `O(w)` space | **BFS queue** + level-size snapshot |
| Subtree height, balance, diameter | Scalar per tree or boolean | Parent needs completed child results; skew can reach `n` | `O(n)` time, `O(h)` space | **Postorder DFS** returning height or sentinel |
| Kth, predecessor, sorted keys | One key or ordered sequence | BST inorder is sorted; strict keys; `1 <= k <= n` | `O(h + k)` once; `O(h)` if augmented | **Inorder** stack; subtree sizes for repeated rank queries |
| Root-to-leaf condition | Boolean, count, or path list | Must end at a true leaf; state belongs to ancestor chain | `O(n)` time, `O(h)` space (+ output) | **Preorder DFS** carrying sum/path down; backtrack |
| Any-node path optimum | Global maximum or minimum | Path bends once through highest node; negatives allowed | `O(n)` time, `O(h)` space | **Postorder DFS**; update global best + return single-branch gain |
| LCA / ancestor query | Node reference | BST value split vs generic tree bubble; targets present | `O(h)` BST, `O(n)` generic | **BST split walk**; generic **postorder bubble-up** |

---

## Traversals

A **traversal** is a systematic procedure for visiting every node in a tree exactly once.
The three depth-first orders differ **only in where you place the root** relative to
recursing into the two subtrees:

- **Preorder** (prefix order): root → left → right (**before** children).
- **Inorder** (infix / symmetric order): left → root → right (**between** children).
- **Postorder** (postfix order): left → right → root (**after** children).

> 🌍 **Real-world analogy.** Touring an exhibition hall with branching wings. In
preorder, you log the gallery entrance hall before touring its rooms. In postorder,
a facility manager inspects both display wings and turns off their lights before
locking up the central hallway. Inorder walks an exhibit arranged chronologically
from earliest artefact to latest.

| Order | Visit sequence | Root position |
|-------|----------------|---------------|
| **Preorder** | root → left → right | **before** children |
| **Inorder** | left → root → right | **between** children |
| **Postorder** | left → right → root | **after** children |

```mermaid
graph TD
    F["F"] --> B["B"]
    F --> G["G"]
    B --> A["A"]
    B --> D["D"]
    D --> C["C"]
    D --> E["E"]
    G --> I["I"]
    I --> H["H"]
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
| Copy / serialise a tree, print a directory tree | **Preorder** | You need the root before its subtrees to reconstruct top-down. |
| Read a **BST in sorted order**, kth smallest, validate BST | **Inorder** | On a BST, inorder = ascending (proved [below](#why-inorder-on-a-bst-is-sorted)). |
| Delete / free a tree, compute size/height, post-order aggregation (diameter, max-path-sum) | **Postorder** | You need **children's answers before the parent's**. |
| Shortest path in edges, level grouping, "right side view", "min depth" | **Level-order (BFS)** | Explores by distance from the root. |
| Inorder with **O(1)** extra space | **Morris** | Threads the tree instead of using a stack. |

### Recursive traversals

The recursive forms are trivial and you should be able to write all three in
fifteen seconds. The *only* thing that moves is the `result.add(...)` line.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun preorder(node: TreeNode?, result: MutableList<Int>) {
    if (node == null) return
    result.add(node.`val`)       // ← root FIRST
    preorder(node.left, result)
    preorder(node.right, result)
}

fun inorder(node: TreeNode?, result: MutableList<Int>) {
    if (node == null) return
    inorder(node.left, result)
    result.add(node.`val`)       // ← root in the MIDDLE
    inorder(node.right, result)
}

fun postorder(node: TreeNode?, result: MutableList<Int>) {
    if (node == null) return
    postorder(node.left, result)
    postorder(node.right, result)
    result.add(node.`val`)       // ← root LAST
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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun preorderIter(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    if (root != null) stack.addLast(root)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()
        result.add(node.`val`)
        node.right?.let { stack.addLast(it) }   // push right FIRST
        node.left?.let { stack.addLast(it) }    // so left is processed first
    }
    return result
}
```

**Inorder** — walk left as far as possible, pushing; pop, emit, then go right:

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun inorderIter(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
    val stack = ArrayDeque<TreeNode>()
    var curr = root
    while (curr != null || stack.isNotEmpty()) {
        while (curr != null) {                  // dive to the leftmost node
            stack.addLast(curr)
            curr = curr.left
        }
        curr = stack.removeLast()               // leftmost unvisited
        result.add(curr.`val`)                  // emit
        curr = curr.right                       // then explore its right subtree
    }
    return result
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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun postorderTwoStacks(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
    if (root == null) return result
    val traversalStack = ArrayDeque<TreeNode>()
    val outputStack = ArrayDeque<TreeNode>()
    traversalStack.addLast(root)
    while (traversalStack.isNotEmpty()) {
        val node = traversalStack.removeLast()
        outputStack.addLast(node)               // outputStack collects root, right, left...
        node.left?.let { traversalStack.addLast(it) }   // push left first
        node.right?.let { traversalStack.addLast(it) }  // so right is on top, handled first
    }
    while (outputStack.isNotEmpty()) result.add(outputStack.removeLast().`val`)  // reverse = postorder
    return result
}
```

**(b) Single-stack with `lastVisited`** — the one interviewers prefer because it uses
`O(h)` space instead of the two-stack method's `O(n)`: the second stack above
eventually holds every node. The trick: when you peek a node whose **right child
exists and was not the node you just finished**, you must go right first; otherwise
both subtrees are done, so emit and pop.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun postorderOneStack(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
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
            result.add(peek.`val`)              // both children done → emit
            lastVisited = stack.removeLast()
        }
    }
    return result
}
```

> ⚠️ Use **`!==`** (reference inequality), not `!=`. Two different nodes can hold the
> same `` `val` ``; you are comparing *identity*, "did I just return from *this exact*
> right child?".

### Morris traversal — inorder in O(1) space

Every traversal above pays `O(h)` for a stack (implicit or explicit). A **threaded tree**
temporarily repurposes null pointers to point back to higher-level ancestor nodes.
**Morris traversal** creates these threads dynamically to achieve inorder in
**`O(1)` extra space** by temporarily wiring each subtree's rightmost node (the
**inorder predecessor**) to thread back up to the current node — finding the path back
without remembering it on a stack.

### 🧠 Why it works

**The invariant:** before descending left, we create a **thread** — a temporary
`right` pointer from the current node's inorder predecessor back to the current
node. When we later hit that predecessor and see the thread already exists, we know
the entire left subtree is finished, so we *emit the current node and follow the
thread up*. Each tree edge is traversed at most a constant number of times (at most 3:
down to find predecessor, down to visit, and up via thread), giving `O(n)` total time
and `O(1)` auxiliary space. The tree is **mutated mid-traversal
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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun morrisInorder(root: TreeNode?): List<Int> {
    val result = ArrayList<Int>()
    var curr = root
    while (curr != null) {
        if (curr.left == null) {
            result.add(curr.`val`)              // no left subtree → emit now
            curr = curr.right
        } else {
            var pred = curr.left!!               // find inorder predecessor
            while (pred.right != null && pred.right !== curr) pred = pred.right!!
            if (pred.right == null) {
                pred.right = curr                // (1) create thread, dive left
                curr = curr.left
            } else {
                pred.right = null                // (2) thread found → restore tree
                result.add(curr.`val`)           //     left subtree done → emit
                curr = curr.right
            }
        }
    }
    return result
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
before moving to floor 2. `queue.size` at the top of the loop is "how many people are on
this floor right now" — you serve exactly them, and they press buttons that load the
next floor.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun levelOrder(root: TreeNode?): List<List<Int>> {
    val result = ArrayList<List<Int>>()
    val queue = ArrayDeque<TreeNode>()
    if (root != null) queue.addLast(root)
    while (queue.isNotEmpty()) {
        val size = queue.size                   // ← SNAPSHOT this level's width
        val level = ArrayList<Int>(size)
        repeat(size) {                          // process exactly one level
            val node = queue.removeFirst()
            level.add(node.`val`)
            node.left?.let { queue.addLast(it) }
            node.right?.let { queue.addLast(it) }
        }
        result.add(level)
    }
    return result
}
```

- **⏱️ Complexity:** `O(n)` time; space `O(w)` where `w` is the maximum width — up to
  `n/2` for the bottom level of a perfect tree, so `O(n)` worst case.
- **🎯 How to recognise it:** "level", "each row", "left/right side view", "zigzag",
  "minimum depth", "connect nodes at the same level", "widest level". Any per-level
  aggregation → BFS with the size snapshot.
- **🐛 Bugs:** forgetting the size snapshot and reading `queue.size` *inside* the loop
  after you have already enqueued children — that mixes two levels together. Capture
  it **once**, before the `repeat`.

**Maximum width with virtual indices** (LC 662) counts the null-shaped gaps between
the leftmost and rightmost real nodes. Use `Long` indices, and subtract the first
index of each level **before** creating child indices. Normalising keeps the same
relative gaps without letting indices grow exponentially on a deep sparse tree.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun widthOfBinaryTree(root: TreeNode?): Int {
    if (root == null) return 0
    val queue = ArrayDeque<Pair<TreeNode, Long>>()
    queue.addLast(root to 0L)
    var best = 0L

    while (queue.isNotEmpty()) {
        val size = queue.size
        val base = queue.first().second             // normalise this level near zero
        var first = 0L
        var last = 0L

        repeat(size) { indexInLevel ->
            val (node, rawIndex) = queue.removeFirst()
            val index = rawIndex - base
            if (indexInLevel == 0) first = index
            last = index
            node.left?.let { queue.addLast(it to 2L * index) }
            node.right?.let { queue.addLast(it to (2L * index + 1L)) }
        }
        best = maxOf(best, last - first + 1L)
    }
    return best.toInt()                            // problem guarantee: answer fits Int
}
```

> 🏭 **Where this is actually used.** Preorder copies directory trees and serialises
ASTs; postorder computes folder disk usage (`du`) and frees heap memory in garbage
collection; level-order BFS broadcasts packets across network hops and generates web
crawler frontiers.

> 📖 **Go deeper:** [Tree traversal (Wikipedia)](https://en.wikipedia.org/wiki/Tree_traversal) ·
> [Threaded binary tree (Wikipedia)](https://en.wikipedia.org/wiki/Threaded_binary_tree) ·
> [VisuAlgo · BST Traversals](https://visualgo.net/en/bst)

### 🎤 How interviewers probe traversals

- *"Do it iteratively"* — they want to see you convert recursion to an explicit
  stack (preorder/inorder are easy; postorder tests you).
- *"Now in O(1) space"* — they want Morris, or at least that you know it exists.
- *"Right side view"* (LC 199) — level-order, take the last node of each level.
- *"Zigzag order"* (LC 103) — level-order, reverse alternate levels.
- *"Why is your stack O(n) and not O(log n)?"* — because the tree may be skewed.

> 🔗 **When does a traversal order gain mathematical power?** On a general binary tree, inorder is just one of three visit sequences. Add the **BST ordering rule** (`left < node < right`), and inorder suddenly becomes a free sorted array.

---

## Why inorder on a BST is sorted

A **binary search tree (BST)** adds one rule to a binary tree:

> **BST property:** for every node, *all* keys in its **left** subtree are `<` its key,
> and *all* keys in its **right** subtree are `>` its key. (Recursively — it must hold
> at every node, not just the root.)

**This single fact drives half of all BST problems.** Learn to *see* it: an inorder
traversal of a BST emits keys in **strictly ascending order**.

> 🌍 **Real-world analogy.** A Dewey Decimal library shelf. Every book shelved to your
left has a smaller catalogue number, and every book to your right has a larger catalogue
number. Walking left-to-right along the shelf visits books in strictly sorted order
without any extra sorting step.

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
    R["r = 8"] --> L["L: all < 8"]
    R --> RR["R: all > 8"]
    L -.inorder.-> seqL["…, 3, 5, 7"]
    RR -.inorder.-> seqR["9, 11, …"]
    seqL --> mid["+ 8 +"] --> seqR
```

### 🎯 The BST-inorder family

Once you internalise "inorder(BST) = sorted", these problems become one idea:

| Problem | The move |
|---------|----------|
| **[Validate BST](https://leetcode.com/problems/validate-binary-search-tree/)** (98) | Inorder must be **strictly increasing** — track the previous value; any `prev >= curr` fails. |
| **[Kth smallest](https://leetcode.com/problems/kth-smallest-element-in-a-bst/)** (230) | Inorder and stop at the kth emitted value — no need to finish. |
| **BST → sorted list / array** | Inorder *is* the answer. |
| **[Two-sum in a BST](https://leetcode.com/problems/two-sum-iv-input-is-a-bst/)** (653) | Inorder to a sorted array, then two-pointer; or a `HashSet` in one pass. |
| **[Recover swapped nodes](https://leetcode.com/problems/recover-binary-search-tree/)** (99) | Inorder reveals exactly the one or two places where order breaks; swap those two nodes back. |
| **Minimum absolute difference** ([530](https://leetcode.com/problems/minimum-absolute-difference-in-bst/) / [783](https://leetcode.com/problems/minimum-distance-between-bst-nodes/)) | In sorted order the min gap is between **adjacent** inorder neighbours. |

**Validate BST**, done via inorder with a running previous value:

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun isValidBST(root: TreeNode?): Boolean {
    var prev: Long = Long.MIN_VALUE            // Long guards against Int.MIN_VALUE nodes
    var isValid = true
    fun inorder(node: TreeNode?) {
        if (node == null || !isValid) return
        inorder(node.left)
        if (node.`val`.toLong() <= prev) isValid = false   // must be STRICTLY increasing
        prev = node.`val`.toLong()
        inorder(node.right)
    }
    inorder(root)
    return isValid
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

> 🏭 **Where this is actually used.** Database B-tree index range scans (PostgreSQL,
SQLite), sorted collections (`java.util.TreeSet`, C++ `std::set`), and any order book
or price ladder that must be read in price order.

> 📖 **Go deeper:** [Binary search tree (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_tree) ·
> [Sedgewick · BSTs](https://algs4.cs.princeton.edu/32bst/) ·
> [VisuAlgo · BST](https://visualgo.net/en/bst)

> 🔗 **What if the tree is not a BST and you need a global property like diameter or max path sum?** You cannot prune branches by value anymore, so you must visit every node — and the secret is distinguishing the best answer *through* a node from the single extendable branch it *returns* to its parent.

---

## The DFS return-value pattern

This is the **single most transferable idea in the chapter.** Most "hard" tree
problems are one recursion where the only real decision is: **what does each call
return to its parent?** Get that contract right and the code writes itself.

> 🌍 **Real-world analogy.** An annual corporate budget roll-up. Each regional vice
president asks branch offices for their figures, combines them with local costs,
records the single highest-performing branch on the executive leaderboard, but reports
only the single consolidated bottom-line total upward to the board.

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun diameterOfBinaryTree(root: TreeNode?): Int {
    var best = 0
    fun height(node: TreeNode?): Int {         // downward node count; left+right counts path edges
        if (node == null) return 0
        val leftHeight = height(node.left)
        val rightHeight = height(node.right)
        best = maxOf(best, leftHeight + rightHeight)   // path THROUGH node (both sides)
        return 1 + maxOf(leftHeight, rightHeight)      // RETURN a straight, extendable path
    }
    height(root)
    return best
}
```

**Binary tree maximum path sum** (LC 124) — the poster child. Values can be
negative, so we clamp each child's contribution at `0` ("don't take a branch that
hurts"):

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun maxPathSum(root: TreeNode?): Int {
    var best = Int.MIN_VALUE
    fun gain(node: TreeNode?): Int {
        if (node == null) return 0
        val leftGain = maxOf(gain(node.left), 0)       // drop a branch if it is negative
        val rightGain = maxOf(gain(node.right), 0)
        best = maxOf(best, node.`val` + leftGain + rightGain)  // THROUGH node: use both branches
        return node.`val` + maxOf(leftGain, rightGain)         // RETURN: at most one branch upward
    }
    gain(root)
    return best
}
```

**Balanced binary tree** (LC 110) — the **sentinel** variant. A **sentinel** is a
special marker value (here `-1` for height) that signals failure upward. Instead of
a boolean + separate height (which recomputes heights → `O(n²)`), return the height,
but return `-1` the instant any subtree is unbalanced, and short-circuit upward:

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun isBalanced(root: TreeNode?): Boolean {
    fun check(node: TreeNode?): Int {          // height, or -1 = "already unbalanced" sentinel
        if (node == null) return 0
        val leftHeight = check(node.left)
        if (leftHeight == -1) return -1        // early exit propagates up
        val rightHeight = check(node.right)
        if (rightHeight == -1) return -1
        if (kotlin.math.abs(leftHeight - rightHeight) > 1) return -1
        return 1 + maxOf(leftHeight, rightHeight)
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

> 🏭 **Where this is actually used.** Decision trees in machine learning, minimax game
tree evaluation with alpha-beta pruning in chess engines, and UI layout engines
computing component box dimensions bottom-up.

> 📖 **Go deeper:** [Recursion and tree DFS (GeeksforGeeks)](https://www.geeksforgeeks.org/tree-traversals-inorder-preorder-and-postorder/) ·
> [Tree diameter (Wikipedia)](https://en.wikipedia.org/wiki/Longest_path_problem)

---

## Lowest common ancestor

The **lowest common ancestor (LCA)** of nodes `p` and `q` is the **deepest** node
in the tree that has both `p` and `q` as descendants (a node is defined as its own
ancestor). Four situations, four techniques:

> 🌍 **Real-world analogy.** Finding the closest shared junction switch in a railway
network where two converging branch lines merge into a single main track, or
identifying the most recent shared ancestor language (Vulgar Latin) between Spanish
and Italian on an Indo-European linguistic family tree.

### In a BST — O(h) using the value split

Because a BST is ordered, you never need to search both sides. Walk down from the
root: if both `p` and `q` are smaller, go left; if both larger, go right; the moment
they **split** (one on each side, or one equals the node), you are standing on the
LCA.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun lowestCommonAncestor(root: TreeNode?, p: TreeNode?, q: TreeNode?): TreeNode? {
    if (root == null || root === p || root === q) return root  // found one, or dead end
    val leftResult = lowestCommonAncestor(root.left, p, q)
    val rightResult = lowestCommonAncestor(root.right, p, q)
    return when {
        leftResult != null && rightResult != null -> root   // p and q split here → LCA
        else -> leftResult ?: rightResult                   // bubble up whichever side found one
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
`O(log n)` per query, or Euler tour + sparse-table **range minimum query (RMQ)** for
`O(1)` per query. That machinery lives in
[20 · Advanced data structures](20-advanced-data-structures.md).

> 🏭 **Where this is actually used.** Phylogenetic evolutionary trees and hierarchical
access-control inheritance in directory services (LDAP / Active Directory). `git
merge-base` answers the same question on a commit **DAG**, which needs the harder
DAG generalisation rather than this tree algorithm.

> 📖 **Go deeper:** [Lowest common ancestor (Wikipedia)](https://en.wikipedia.org/wiki/Lowest_common_ancestor) ·
> [LCA via binary lifting (CP-Algorithms)](https://cp-algorithms.com/graph/lca_binary_lifting.html)

---

## Serialize and deserialize

To **serialise** a tree is to encode its hierarchical structure and values into a linear
string or byte sequence; to **deserialise** is to reconstruct the original identical tree
from that stream (LC 297). The clean, canonical solution is **preorder with explicit
null markers**.

> 🌍 **Real-world analogy.** Packing a modular flat-pack shelving unit into a shipping
crate. You write down the exact sequence of assembly joints and put a blank placeholder
tag at every socket where an optional shelf was omitted, so the recipient can rebuild
the exact same unit without guessing.

### 🧠 Why it works — why null markers are the whole trick

A traversal sequence of *values only* is **ambiguous** — many different trees produce
the same preorder. Writing a marker (say `#`) for every missing child records the
tree's **shape** alongside its values, and preorder is **self-terminating**: when you
rebuild, each node greedily consumes the next token, recursing left then right, and
the `#`s tell it exactly where subtrees end.

```mermaid
graph TD
    A["1"] --> B["2"]
    A --> C["3"]
    C --> D["4"]
    C --> E["5"]
```

*Serialises (preorder) to:* `1,2,#,#,3,4,#,#,5,#,#`

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

class Codec {
    fun serialize(root: TreeNode?): String {
        val builder = StringBuilder()
        fun dfs(node: TreeNode?) {
            if (node == null) { builder.append("#,"); return }   // null marker
            builder.append(node.`val`).append(',')
            dfs(node.left)
            dfs(node.right)
        }
        dfs(root)
        return builder.toString()
    }

    fun deserialize(data: String): TreeNode? {
        val tokens = data.split(',').iterator()
        fun build(): TreeNode? {
            val token = tokens.next()
            if (token == "#") return null                    // marker → no node
            val node = TreeNode(token.toInt())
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
- **Level-order also works.** BFS with `#` markers serialises and rebuilds just as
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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun buildTree(preorder: IntArray, inorder: IntArray): TreeNode? {
    val inorderIndex = HashMap<Int, Int>()            // value → its index in inorder
    for (index in inorder.indices) inorderIndex[inorder[index]] = index
    var preIndex = 0                                  // next root to place, from preorder
    fun build(lowerBound: Int, upperBound: Int): TreeNode? { // inorder range [lowerBound, upperBound]
        if (lowerBound > upperBound) return null
        val rootVal = preorder[preIndex++]
        val node = TreeNode(rootVal)
        val mid = inorderIndex[rootVal]!!            // root's split point in inorder
        node.left = build(lowerBound, mid - 1)       // left BEFORE right (preorder order)
        node.right = build(mid + 1, upperBound)
        return node
    }
    return build(0, inorder.size - 1)
}
```

**Build from postorder + inorder** (LC 106): the root is postorder's **last**
element, and because you consume postorder from the back, you must build the
**right** subtree **before** the left:

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun buildTreePost(inorder: IntArray, postorder: IntArray): TreeNode? {
    val inorderIndex = HashMap<Int, Int>()
    for (index in inorder.indices) inorderIndex[inorder[index]] = index
    var postIndex = postorder.size - 1
    fun build(lowerBound: Int, upperBound: Int): TreeNode? {
        if (lowerBound > upperBound) return null
        val rootVal = postorder[postIndex--]
        val node = TreeNode(rootVal)
        val mid = inorderIndex[rootVal]!!
        node.right = build(mid + 1, upperBound)      // RIGHT first (postorder reversed)
        node.left = build(lowerBound, mid - 1)
        return node
    }
    return build(0, inorder.size - 1)
}
```

> 🏭 **Where this is actually used.** Network remote procedure calls (Protocol
Buffers, gRPC, JSON APIs), browser DOM snapshot serialisation for server-side
rendering, and game state save files storing hierarchical scene graphs.

> 📖 **Go deeper:** [Serialisation (Wikipedia)](https://en.wikipedia.org/wiki/Serialization) ·
> [Tree reconstruction (GeeksforGeeks)](https://www.geeksforgeeks.org/construct-tree-from-given-inorder-and-preorder-traversal/)

---

## Path problems

A whole family reduces to "carry state down a root-to-node path". Two sub-styles:
**root-to-leaf** (state resets per branch) and **any-downward-path** (needs the
prefix-sum trick).

### Root-to-leaf sums

**[Path Sum](https://leetcode.com/problems/path-sum/)** (LC 112 — does *any* root-to-leaf path hit the target?) and **[Path Sum II](https://leetcode.com/problems/path-sum-ii/)** (LC 113 — list them all) subtract the current value on the way down and check at
the leaf:

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun hasPathSum(root: TreeNode?, targetSum: Int): Boolean {
    if (root == null) return false
    if (root.left == null && root.right == null)   // leaf?
        return root.`val` == targetSum
    val remainingSum = targetSum - root.`val`
    return hasPathSum(root.left, remainingSum) || hasPathSum(root.right, remainingSum)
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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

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

> 🏭 **Where this is actually used.** Auditing financial transaction trees for
suspicious cumulative transfers, packet route validation across networks, and static
analysis checkers verifying security policy constraints on code paths.

> 📖 **Go deeper:** [Prefix sum (Wikipedia)](https://en.wikipedia.org/wiki/Prefix_sum) ·
> [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking)

---

## BST operations

Search, insert, delete — the three you must be able to write. All are `O(h)`:
`O(log n)` on a balanced tree, `O(n)` on a degenerate one.

### Search & insert

Both follow the same comparison walk that the BST property makes possible.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun deleteNode(root: TreeNode?, key: Int): TreeNode? {
    if (root == null) return null
    when {
        key < root.`val` -> root.left = deleteNode(root.left, key)
        key > root.`val` -> root.right = deleteNode(root.right, key)
        else -> {                                   // found the node to delete
            if (root.left == null) return root.right     // cases 1 & 2
            if (root.right == null) return root.left
            var successor = root.right!!            // case 3: inorder successor
            while (successor.left != null) successor = successor.left!!   // = leftmost of right subtree
            root.`val` = successor.`val`            // copy value up
            root.right = deleteNode(root.right, successor.`val`)  // delete the successor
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

> 🏭 **Where this is actually used.** Dynamic symbol tables in compilers, in-memory
key-value caches, and network routing lookup tables where IP prefixes or keys are
inserted and retired continuously.

> 📖 **Go deeper:** [Hibbard deletion in BSTs (Sedgewick)](https://algs4.cs.princeton.edu/32bst/) ·
> [VisuAlgo · BST Operations](https://visualgo.net/en/bst)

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

> 🌍 **Real-world analogy.** A mechanical balance scale or suspension bridge. When weight
accumulates excessively on one arm, an automated counterweight shifts across the pivot
(a rotation) to restore balance and prevent the entire structure from listing.

```mermaid
flowchart LR
    A["right-heavy: x < y, chain x->y->z"] -->|left rotation about x| B["balanced: y as root, x left, z right"]
```

A **rotation** is a constant-time pointer re-wiring that changes the tree's height
locally **without breaking the BST ordering** (an inorder walk is unchanged before
and after). That "inorder is preserved" property is why rotations are safe.

### AVL vs red-black — the guarantees

An **AVL tree** (named after Soviet mathematicians Georgy Adelson-Velsky and Evgenii
Landis, who introduced it in 1962) enforces strict balance. A **red-black tree**
uses node colours to maintain looser, cheaper-to-update balance.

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

> 🏭 **Where this is actually used.** The Linux kernel's Completely Fair Scheduler ordered
runnable tasks in a red-black tree, and the EEVDF scheduler that replaced it in Linux 6.6
keeps a red-black tree too; `java.util.TreeMap`, C++
`std::map`, and database B-tree storage engines (PostgreSQL, SQLite, MySQL InnoDB)
rely on self-balancing tree invariants.

> 📖 **Go deeper:** [AVL tree (Wikipedia)](https://en.wikipedia.org/wiki/AVL_tree) ·
> [Red–black tree (Wikipedia)](https://en.wikipedia.org/wiki/Red%E2%80%93black_tree) ·
> [VisuAlgo · AVL](https://visualgo.net/en/bst)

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
defines a convention. Canonical LeetCode: [N-ary Preorder](https://leetcode.com/problems/n-ary-tree-preorder-traversal/) (589), [Postorder](https://leetcode.com/problems/n-ary-tree-postorder-traversal/) (590),
[Level Order](https://leetcode.com/problems/n-ary-tree-level-order-traversal/) (429), [Maximum Depth](https://leetcode.com/problems/maximum-depth-of-n-ary-tree/) (559).

Use this concrete tree:

```mermaid
graph TD
    N1["1"] --> N3["3"]
    N1 --> N2["2"]
    N1 --> N4["4"]
    N3 --> N5["5"]
    N3 --> N6["6"]
```

- **Preorder (node, then children left-to-right):** `[1, 3, 5, 6, 2, 4]`
- **Postorder (all children, then node):** `[5, 6, 3, 2, 4, 1]`
- **Level-order:** `[[1], [3, 2, 4], [5, 6]]`

```kotlin
class Node(var `val`: Int, var children: List<Node?> = emptyList())

fun naryPreorder(root: Node?): List<Int> {
    val result = ArrayList<Int>()
    fun dfs(node: Node?) {
        if (node == null) return
        result.add(node.`val`)
        for (child in node.children) dfs(child)
    }
    dfs(root)
    return result
}

fun naryPostorder(root: Node?): List<Int> {
    val result = ArrayList<Int>()
    fun dfs(node: Node?) {
        if (node == null) return
        for (child in node.children) dfs(child)
        result.add(node.`val`)
    }
    dfs(root)
    return result
}

fun naryLevelOrder(root: Node?): List<List<Int>> {
    if (root == null) return emptyList()
    val result = ArrayList<List<Int>>()
    val queue = ArrayDeque<Node>()
    queue.addLast(root)
    while (queue.isNotEmpty()) {
        val size = queue.size
        val level = ArrayList<Int>()
        repeat(size) {
            val node = queue.removeFirst()
            level.add(node.`val`)
            for (child in node.children) if (child != null) queue.addLast(child)
        }
        result.add(level)
    }
    return result
}
```

All three take `O(n)` time. Recursive DFS uses `O(h)` call-stack space, where `h`
is the longest root-to-leaf chain. BFS uses `O(w)` queue space, where `w` is the
widest level. **Choose DFS** for subtree answers or preorder/postorder output;
**choose BFS** for levels or minimum edge depth. Pitfalls: preserve the given child
order, skip nullable children, and still snapshot `queue.size` before processing a level.

### Tree = acyclic connected graph

Here is the bridge to the next chapters. **A tree is just a special graph:**

- A tree with `n` nodes is **connected**, **acyclic**, and has exactly **`n − 1` edges**.
- Any **two** of {connected, acyclic, exactly `n − 1` edges} imply the third. This is
  precisely the argument behind *[Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/)* (LC 261) 🔒.
- A **rooted** tree is an undirected tree where you pick a root and orient every edge
  away from it — which is why tree DFS never needs a "visited" set (there is only one
  path between any two nodes, so you can never revisit). **General graphs can have
  cycles and multiple paths, so they *do* need a visited set** — that single
  difference is most of what [13 · Graphs](13-graphs-fundamentals.md) is about.
  Cycle detection using **Disjoint-Set Union (DSU)** or DFS/BFS is the central
  bridge to general graphs.

**Tries** — prefix trees over strings — are another tree variant; they get full
treatment in [20 · Advanced data structures](20-advanced-data-structures.md).

### Beginner contracts for the named tree algorithms

Each row is the answer to: *what is it, when do I use it, why does it work, and what
can go wrong?*

| Algorithm & Complexity | When to use | Core mechanism and why | Tiny example | Alternative / pitfall |
|---|---|---|---|---|
| **Recursive traversals**<br>`O(n)` time, `O(h)` stack | Visit every node in chosen order | Null-stop; recurse in required order (pre/in/post); each node reached once | BST `2←1,→3`: inorder `[1,2,3]` | Iterative stack avoids call-stack overflow; moving emit line changes order |
| **Iterative inorder**<br>`O(n)` or `O(h+k)`, `O(h)` space | Sorted BST scan, kth smallest | Push left spine; pop/emit; move right | Same tree → `[1,2,3]` | Do not forget `curr != null \|\| stack.isNotEmpty()` |
| **Iterative postorder**<br>`O(n)`, `O(h)` one-stack | Children before parent without recursion | Track whether right subtree completed (`lastVisited`), or reverse modified preorder | `2←1,→3` → `[1,3,2]` | Compare node identity with `!==`, not values |
| **Morris inorder**<br>`O(n)` time, `O(1)` space | Inorder with constant auxiliary space | Thread predecessor to current; on second visit remove thread and emit | BST emits sorted order | Mutates temporarily; early exit can leave corrupt threads |
| **Level-order BFS**<br>`O(n)` time, `O(w)` space | Per-level output, minimum depth, views | Queue root; snapshot level size; enqueue children | `[[2],[1,3]]` | Without size snapshot, levels mix |
| **BST validation**<br>`O(n)` time, `O(h)` space | Verify every key respects all ancestors | Carry open `(minAllowed, maxAllowed)` bounds or require strictly increasing inorder | `[2,1,3]` → true | Local parent-child checks miss ancestor violations; use `Long` bounds |
| **Postorder aggregation**<br>`O(n)` time, `O(h)` space | Height, diameter, max path, balance | Get child returns; update through-node answer; return one extendable value | Leaf returns 1 for diameter | Global answer and returned value often have different shapes |
| **LCA**<br>`O(h)` BST, `O(n)` generic | Deepest shared ancestor | BST: follow value side; generic tree: bubble non-null finds upward | Opposite root sides → root | Generic solution assumes both nodes exist |
| **Serialise / deserialise**<br>`O(n)` time, `O(n)` space | Round-trip values **and shape** | Preorder value/null tokens; rebuild by consuming one subtree at a time | `1,#,#` ↔ one node | Values alone are ambiguous; malformed input needs validation |
| **Rebuild from traversals**<br>`O(n)` time, `O(n)` space (inorder index map + recursion stack) | Construct tree from orders | Root comes from preorder/postorder; index map splits inorder; recurse | Pre `[2,1,3]`, in `[1,2,3]` | Requires unique values unless duplicate positions are handled explicitly |
| **Root-to-leaf DFS**<br>`O(n)` time, `O(h)` space | Test or collect root-to-leaf paths | Carry sum/path downward; accept only when both children are null | `1→2`, target 3 → true | A null child is not a leaf; backtrack mutable path lists |
| **Prefix sums on path**<br>`O(n)` time, `O(n)` worst-case map entries (`O(h)` active path) | Count any downward path summing to target | Lookup `curr-target`; add current prefix; recurse; undo on return | `5→3`, target 8 → one | Missing the backtrack undo mixes sibling branches |
| **BST search / insert / delete**<br>`O(h)` time, `O(1)` iterative search / `O(h)` recursive insert/delete | Dynamic ordered keys | Compare down one path; deletion handles 0/1/2 children | Delete 2 from `1,2,3` via succ 3 | Plain BST can degrade to `O(n)`; duplicate policy must be consistent |
| **AVL / red-black balancing**<br>`O(log n)` search/update | Keep tree height logarithmic under adversarial input | Rotate locally while preserving inorder; enforce balance invariants | Sorted inserts do not form spine | Use `TreeMap` in interviews; hand-coding rotations is error-prone |
| **N-ary preorder / post / BFS**<br>`O(n)` time, `O(h)`/`O(w)` space | Traverse nodes with arbitrary child count | Iterate through children in stored order; emit before, after, or by level | Example tree gives 3 orders | No canonical N-ary inorder; nullable children and order still matter |

---

## 📋 Problem set — trees and BSTs

Ordered easy → hard. ⭐ = must-do (heavy Blind-75 / NeetCode-150 overlap). Six are
worked in full; the rest are compact drill cards.

### 🧩 Worked: 1. Validate Binary Search Tree — LC 98 ⭐

🔗 **[LeetCode 98 · Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/)** — *Medium*

**Medium.** The canonical "do you *really* understand the BST property" filter.

> 🌍 **Real-world framing:** Verifying that a partitioned database index tree has no misplaced keys violating ancestor partition boundaries after a bulk import.

- **Restate:** decide whether a binary tree obeys the BST property at *every* node.
- **Example / expected output:** root `[2,1,3]` → `true`; root
  `[5,1,4,null,null,3,6]` → `false`.
- **Extracted contract:** input is an arbitrary binary tree, duplicates are invalid,
  and values may equal `Int.MIN_VALUE` / `Int.MAX_VALUE`; return one boolean in
  `O(n)` time.
- **Extracted clues:** "is this a valid BST" — and the seductive-but-wrong instinct to
  compare each node only to its immediate children.
- **Brute force / wrong idea:** checking `left.val < node.val < right.val` locally is
  **wrong** — a node deep in the left subtree can exceed the root while still satisfying
  the local check against its own parent (e.g. root 5 → left 1 → right 6). You must
  enforce an *inherited* bound.
- **Key insight:** thread a **`(minAllowed, maxAllowed)` open interval** down the recursion; each
  node must lie strictly inside it, and it tightens the bound for its children.
  (Equivalent to the inorder-strictly-increasing check shown
  [earlier](#why-inorder-on-a-bst-is-sorted).)
- **Alternatives / trade-offs:** inorder with a previous value is equally `O(n)` and
  concise; bounds mirror the definition more directly and identify the violated
  ancestor constraint. Building an inorder list then checking it wastes `O(n)` space.
- **Correctness invariant:** `valid(node, minAllowed, maxAllowed)` is called only with the tightest
  open interval allowed by **all** ancestors; it returns true iff every key in that
  subtree respects that interval.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun isValidBST(root: TreeNode?): Boolean {
    fun valid(node: TreeNode?, minAllowed: Long, maxAllowed: Long): Boolean {
        if (node == null) return true
        if (node.`val` <= minAllowed || node.`val` >= maxAllowed) return false
        return valid(node.left, minAllowed, node.`val`.toLong()) &&      // right bound tightens
               valid(node.right, node.`val`.toLong(), maxAllowed)        // left bound tightens
    }
    return valid(root, Long.MIN_VALUE, Long.MAX_VALUE)
}
```

- **Code walkthrough:** (1) an empty subtree is valid; (2) reject a key outside its
  inherited interval; (3) recurse left with `maxAllowed = node.val`; (4) recurse right with
  `minAllowed = node.val`; (5) require both subtrees to pass.
- **Dry run** on `[5, 1, 4, null, null, 3, 6]` (root 5, right child 4 has children 3, 6):

| Node | minAllowed | maxAllowed | Check | Result |
|------|------------|------------|-------|--------|
| 5 | −∞ | +∞ | 5 in range | ok |
| 1 | −∞ | 5 | 1 in range | ok |
| 4 | 5 | +∞ | **4 ≤ 5** | ❌ fail |

  The `4` is a right descendant of `5`, so its lower bound is `5`; `4` violates it →
  correctly rejected. A naive local check would have missed this.

- **Complexity:** `O(n)` time, `O(h)` space. **Why it works:** the interval is the
  *tightest* constraint any ancestor imposes; satisfying it everywhere is exactly the
  BST property.
- **Variants:** return the largest valid BST subtree ([Largest BST Subtree](https://leetcode.com/problems/largest-bst-subtree/), LC 333 🔒); *[Recover BST](https://leetcode.com/problems/recover-binary-search-tree/)* (99)
  swaps the fix — find the two out-of-order nodes via inorder and swap them back.

### 🧩 Worked: 2. Kth Smallest Element in a BST — LC 230 ⭐

🔗 **[LeetCode 230 · Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/)** — *Medium*

**Medium.** Cements "inorder(BST) = sorted" and the early-stop.

> 🌍 **Real-world framing:** Fetching the *k*-th cheapest limit order from an in-memory order-book tree without flattening the entire book.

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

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

> 🌍 **Real-world framing:** Finding the highest net-profit communication route between any two offices in a hierarchical network where intermediate hubs can add or drain value.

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun maxPathSum(root: TreeNode?): Int {
    var best = Int.MIN_VALUE
    fun gain(node: TreeNode?): Int {
        if (node == null) return 0
        val leftGain = maxOf(gain(node.left), 0)        // clamp: skip negative branches
        val rightGain = maxOf(gain(node.right), 0)
        best = maxOf(best, node.`val` + leftGain + rightGain)   // best path THROUGH this node
        return node.`val` + maxOf(leftGain, rightGain)          // extendable gain RETURNED upward
    }
    gain(root)
    return best
}
```

- **Code walkthrough:** (1) recurse for child gains; (2) clamp negative gains to zero;
  (3) test the legal two-branch path through this node against `best`; (4) return the
  node plus only the better branch so the parent still receives a path, not a fork.
- **Dry run** on `[-10, 9, 20, null, null, 15, 7]`:

| Node | leftGain, rightGain | through = val+leftGain+rightGain | best | return = val+max(leftGain,rightGain) |
|------|---------------------|----------------------------------|------|--------------------------------------|
| 15 | 0, 0 | 15 | 15 | 15 |
| 7 | 0, 0 | 7 | 15 | 7 |
| 20 | 15, 7 | **42** | **42** | 35 |
| 9 | 0, 0 | 9 | 42 | 9 |
| −10 | 9, 35 | 34 | 42 | 25 |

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

> 🌍 **Real-world framing:** Finding the lowest shared manager of two employees in an org chart, or the closest common merge commit of two branches in a tree-shaped history.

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
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun lowestCommonAncestor(root: TreeNode?, p: TreeNode?, q: TreeNode?): TreeNode? {
    if (root == null || root === p || root === q) return root
    val leftResult = lowestCommonAncestor(root.left, p, q)
    val rightResult = lowestCommonAncestor(root.right, p, q)
    return if (leftResult != null && rightResult != null) root else (leftResult ?: rightResult)
}
```

- **Code walkthrough:** (1) stop at null or either target; (2) collect left and right
  reports; (3) if both report, the targets split here, so return this node; (4)
  otherwise propagate the sole non-null report.
- **Dry run** on `[3, 5, 1, 6, 2, 0, 8]`, `p = 5`, `q = 1` (`lowestCommonAncestor`
  returns immediately when `root === p` (`5`) or `root === q` (`1`) without recursing
  into their children `6, 2, 0, 8`):

| Node | left result | right result | returns |
|------|-------------|--------------|---------|
| 5 | — (`root === p`, immediate return; skips `6, 2`) | — | **5** |
| 1 | — (`root === q`, immediate return; skips `0, 8`) | — | **1** |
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

> 🌍 **Real-world framing:** Marshalling an in-memory UI view hierarchy or expression tree into a flat network payload so the receiver can reconstruct the exact structure.

- **Restate:** implement `serialize(tree) -> String` and `deserialize(String) -> tree`
  that round-trip any binary tree.
- **Example / expected output:** `[1,2,3,null,null,4,5]` serialises as
  `1,2,#,#,3,4,#,#,5,#,#`; deserialising that string reconstructs the same shape and
  values.
- **Extracted contract:** arbitrary shape and integer values are allowed; the encoded
  format may be custom but must round-trip null and non-null trees in `O(n)`.
- **Extracted clues:** "encode a tree to a string and back", design `Codec`.
- **Brute force / trap:** serialising inorder only — **irreversible**, because inorder
  loses the root position (see [why](#serialize-and-deserialize)).
- **Key insight:** **preorder + explicit null markers** captures values *and* shape,
  and preorder is self-terminating on rebuild.
- **Alternatives / trade-offs:** level-order with null markers is easier to inspect
  but usually longer; preorder is compact and recursive. A BST can omit markers if
  bounds are used while rebuilding.
- **Correctness invariant:** every real node emits one value followed by encodings of
  exactly two child slots; every `build()` consumes exactly one subtree encoding.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

class Codec {
    fun serialize(root: TreeNode?): String = buildString {
        fun dfs(node: TreeNode?) {
            if (node == null) { append("#,"); return }
            append(node.`val`).append(',')
            dfs(node.left); dfs(node.right)
        }
        dfs(root)
    }

    fun deserialize(data: String): TreeNode? {
        val tokens = data.split(',').iterator()
        fun build(): TreeNode? {
            val token = tokens.next()
            if (token == "#") return null
            return TreeNode(token.toInt()).apply { left = build(); right = build() }
        }
        return build()
    }
}
```

- **Code walkthrough:** serialisation emits root, then left and right, writing `#`
  for each missing slot. Deserialisation consumes the same stream: `#` returns null;
  a value creates a node, then recursively fills its left and right fields.
- **Dry run:** tree `[1, 2, 3, null, null, 4, 5]` serialises to
  `1,2,#,#,3,4,#,#,5,#,#`. Deserialisation reads `1` (root), recurses left → `2`, whose
  two children are `#,#`, back up to `1`'s right → `3`, etc. — reproducing the tree
  exactly.
- **Complexity:** `O(n)` time and space each way.
- **Variants:** *[Serialize and Deserialize BST](https://leetcode.com/problems/serialize-and-deserialize-bst/)* (449) needs no null markers — bounds let you rebuild
  from preorder alone, so the string is shorter. *[Serialize and Deserialize N-ary Tree](https://leetcode.com/problems/serialize-and-deserialize-n-ary-tree/)* (428) 🔒 also
  encodes each node's **child count**.

### 🧩 Worked: 6. Path Sum III — LC 437 ⭐

🔗 **[LeetCode 437 · Path Sum III](https://leetcode.com/problems/path-sum-iii/)** — *Medium*

**Medium.** The tree incarnation of "subarray sum equals k".

> 🌍 **Real-world framing:** Auditing a call tree or cost hierarchy to count how many contiguous parent-to-descendant chains accumulate to an exact latency or budget threshold.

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
- **Correctness invariant:** while visiting a node, `prefix[someSum]` counts occurrences of
  `someSum` on the current root-to-parent chain only; decrementing on return prevents
  sibling paths from being combined.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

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
  `prefix[curr - targetSum]` to the answer; (3) publish `curr` for descendants; (4) recurse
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

### The rest — drill these

Each card gives you the question, the signal, and *why* the trick works — enough to
attempt the problem without being handed the code.

#### [104 · Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) ⭐ — Easy

- **What it asks.** Given a binary tree, return how far it is from the root down to
  the deepest node.
- **Signal.** "depth / height" of the whole tree, not of one named node.
- **Approach.** Each recursive call returns the depth of *its* subtree: `0` for
  null, otherwise `1 + max(left, right)`. That return is a **node count**, so a
  root-only tree is `1`. The parent only needs those two numbers — it never
  inspects grandchildren. See [Depth vs height](#depth-vs-height--the-one-everyone-confuses).
- **Complexity.** `O(n)` time, `O(h)` space.
- **Watch out.** This guide measures height in **edges** (a leaf is `0`); LeetCode
  104 counts **nodes**. State the convention before coding.

#### [111 · Minimum Depth of Binary Tree](https://leetcode.com/problems/minimum-depth-of-binary-tree/) — Easy

- **What it asks.** Given a binary tree, return the shortest root-to-leaf depth.
- **Signal.** "min depth" — the first finished path, not the longest.
- **Approach.** BFS returns at the first **true leaf** because level-order visits
  nodes by distance from the root, so that leaf is the closest. Each dequeued node
  is one step farther than its parent; you never need a child's return value, only
  "is this a leaf?". DFS would still walk the whole tree.
- **Complexity.** `O(n)` time, `O(w)` space.
- **Watch out.** A node with one child is **not** a leaf — do not treat a null
  child as a finished path.

#### [226 · Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) ⭐ — Easy

- **What it asks.** Given a binary tree, swap every left and right child so the
  tree is mirrored, and return the root.
- **Signal.** "mirror / flip" the whole tree.
- **Approach.** At each node swap the two child pointers, then recurse in either
  order. Each call returns after its subtree has already been inverted, so the
  parent sees mirrored children and does not rearrange them again.
- **Complexity.** `O(n)` time, `O(h)` space.

#### [100 · Same Tree](https://leetcode.com/problems/same-tree/) — Easy

- **What it asks.** Given two binary trees, return whether they have the same
  structure and the same values.
- **Signal.** "identical?" compared node-for-node.
- **Approach.** Recurse in lockstep. A call returns `true` when both nodes are
  null, `false` when exactly one is null or the values differ, otherwise the
  boolean AND of "left pair same" and "right pair same". Two booleans are enough;
  you never return the trees themselves.
- **Complexity.** `O(n)` time, `O(h)` space.

#### [101 · Symmetric Tree](https://leetcode.com/problems/symmetric-tree/) ⭐ — Easy

- **What it asks.** Given one binary tree, return whether it is a mirror of itself.
- **Signal.** "mirror of itself" — symmetry, not equality with a second tree.
- **Approach.** Compare the two sides as Same Tree but **crossed**:
  `(L.left, R.right)` and `(L.right, R.left)`. Each call returns whether that pair
  of nodes is a mirror pair. The root's two children are the first pair.
- **Complexity.** `O(n)` time, `O(h)` space.

#### [112 · Path Sum](https://leetcode.com/problems/path-sum/) ⭐ — Easy

- **What it asks.** Return whether any root-to-leaf path sums to a given target.
- **Signal.** "root-to-leaf == target".
- **Approach.** Subtract the node's value on the way down. A call returns `true`
  if this node is a **true leaf** whose remaining target is `0`, or if either
  child path succeeds. Null returns `false` — it is not a leaf. See
  [Root-to-leaf sums](#root-to-leaf-sums).
- **Complexity.** `O(n)` time, `O(h)` space.
- **Watch out.** `hasPathSum(null, 0)` must be `false`. Check
  `left == null && right == null`, not `root == null`, for the leaf test.

#### [543 · Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) ⭐ — Easy

- **What it asks.** Return the longest path between any two nodes, counted in
  **edges**.
- **Signal.** "longest path" that need not pass through the root.
- **Approach.** Height DFS: a call returns `1 + max(left, right)` — a downward
  node count the parent can extend. The path *through* the node uses both sides
  (`leftH + rightH` edges) and updates a global best; that bent path cannot be
  returned upward. See [The DFS return-value pattern](#the-dfs-return-value-pattern).
- **Complexity.** `O(n)` time, `O(h)` space.

#### [110 · Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) ⭐ — Easy

- **What it asks.** Return whether every node's two subtree heights differ by at
  most one.
- **Signal.** "height-balanced".
- **Approach.** Each call returns a height, or `-1` if that subtree is already
  unbalanced. After both children return, if either is `-1` or
  `|left − right| > 1`, return `-1`; else `1 + max(left, right)`. The sentinel
  bubbles failure in one pass instead of recomputing heights.
- **Complexity.** `O(n)` time, `O(h)` space.
- **Watch out.** Checking `isBalanced(left) && isBalanced(right)` plus a separate
  height walk is `O(n²)`.

#### [108 · Convert Sorted Array to BST](https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/) — Easy

- **What it asks.** Convert a sorted array into a height-balanced BST.
- **Signal.** "sorted array → balanced BST".
- **Approach.** The middle element becomes the root, which keeps left and right
  counts within one. Recurse on the left half for the left subtree and the right
  half for the right. Each call returns the root of a balanced BST over its slice;
  inorder of the result is the original array because you pick in sorted order.
- **Complexity.** `O(n)` time, `O(n)` space.

#### [235 · Lowest Common Ancestor of a BST](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) ⭐ — Medium

- **What it asks.** Given two nodes in a BST, return their lowest common ancestor.
- **Signal.** "LCA" **and** the tree is a BST.
- **Approach.** Walk from the root using the value split: if both keys are smaller
  go left; both larger go right; otherwise they split (or one equals the node) and
  you are standing on the LCA. No child's return value is required — the BST
  property tells you which single child to follow. See
  [Lowest common ancestor](#lowest-common-ancestor).
- **Complexity.** `O(h)` time, `O(1)` space.

#### [102 · Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) ⭐ — Medium

- **What it asks.** Return the node values grouped by level, top to bottom, left
  to right.
- **Signal.** "per level" / "each row".
- **Approach.** BFS with a queue. Snapshot `queue.size` at the start of each outer
  iteration so you drain exactly one level and enqueue only the next. The snapshot
  *is* the return contract for that level. See
  [Level-order traversal (BFS)](#level-order-traversal-bfs).
- **Complexity.** `O(n)` time, `O(w)` space.
- **Watch out.** Reading `queue.size` inside the loop after enqueueing children mixes
  two levels.

#### [103 · Binary Tree Zigzag Level Order Traversal](https://leetcode.com/problems/binary-tree-zigzag-level-order-traversal/) — Medium

- **What it asks.** Return level order, but alternate left-to-right and
  right-to-left.
- **Signal.** "alternate direction" / zigzag.
- **Approach.** Same BFS size snapshot as 102; reverse (or insert-at-front) on odd
  levels. The queue stays left-to-right so children are discovered in a stable
  order; only the emitted list flips.
- **Complexity.** `O(n)` time, `O(w)` space.

#### [199 · Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) ⭐ — Medium

- **What it asks.** Return the values you would see looking at the tree from the
  right.
- **Signal.** "what you see from the right".
- **Approach.** BFS: the last node processed in each level is the rightmost, so
  each level contributes one value. Equivalently, DFS right-child first and record
  the first node seen at each depth. Either way the per-level "last / first" is
  the whole answer.
- **Complexity.** `O(n)` time, `O(w)` or `O(h)` space.

#### [105 · Construct Binary Tree from Preorder and Inorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-preorder-and-inorder-traversal/) ⭐ — Medium

- **What it asks.** Rebuild a binary tree from its preorder and inorder arrays.
- **Signal.** "reconstruct from two orders".
- **Approach.** Preorder's next value is the root. Its index in inorder splits
  left and right sizes. Each call consumes one preorder root and returns the
  subtree for an inorder range `[lowerBound, upperBound]`. An index map makes the split `O(1)`.
  See [Rebuilding from two traversals](#rebuilding-from-two-traversals).
- **Complexity.** `O(n)` time, `O(n)` space.
- **Watch out.** Inorder alone cannot pin the root — many trees share one inorder
  sequence.

#### [106 · Construct Binary Tree from Inorder and Postorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-inorder-and-postorder-traversal/) — Medium

- **What it asks.** Rebuild a binary tree from its inorder and postorder arrays.
- **Signal.** Same reconstruction prompt, but the second array is postorder.
- **Approach.** Postorder's **last** value is the root. Consume postorder from the
  back; because reversed postorder emits root then right then left, each call
  builds the **right** subtree **before** the left, then returns that root.
- **Complexity.** `O(n)` time, `O(n)` space.

#### [114 · Flatten Binary Tree to Linked List](https://leetcode.com/problems/flatten-binary-tree-to-linked-list/) — Medium

- **What it asks.** Flatten the tree into a linked list in preorder, using the
  `right` pointers, in place.
- **Signal.** "flatten to preorder list".
- **Approach.** Rewire each node's `right` pointer so the preorder sequence
  becomes a single right spine (old left first, then old right). A Morris-style
  thread from the left subtree's predecessor onto the old right does this in
  `O(1)` extra space, mutating as you walk. See
  [Morris traversal](#morris-traversal--inorder-in-o1-space).
- **Complexity.** `O(n)` time; `O(1)` extra space for the threaded variant.

#### [116 · Populating Next Right Pointers in Each Node](https://leetcode.com/problems/populating-next-right-pointers-in-each-node/) / [117 · II](https://leetcode.com/problems/populating-next-right-pointers-in-each-node-ii/) — Medium

- **What it asks.** Connect each node's `next` pointer to its right-hand neighbour
  on the same level.
- **Signal.** "connect same-level nodes".
- **Approach.** BFS processes a level left to right, so consecutive dequeued nodes
  can be linked. Once `next` pointers exist on a level, you can walk that level
  via `next` and wire the level below with no extra queue — `O(1)` extra space.
- **Complexity.** `O(n)` time, `O(w)` or `O(1)` extra space.

#### [129 · Sum Root to Leaf Numbers](https://leetcode.com/problems/sum-root-to-leaf-numbers/) — Medium

- **What it asks.** Each root-to-leaf path spells a decimal number; return the sum
  of those numbers.
- **Signal.** "path spells a number".
- **Approach.** Carry `cur = cur * 10 + node.val` down. A call returns that number
  at a true leaf, otherwise the sum of the values its children return. The parent
  only needs those integers — not the paths themselves.
- **Complexity.** `O(n)` time, `O(h)` space.

#### [1448 · Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) — Medium

- **What it asks.** Count nodes that are greater than or equal to every ancestor
  on the path from the root.
- **Signal.** "no bigger ancestor".
- **Approach.** Carry the running **max** down. A call returns the count of good
  nodes in its subtree: `1` if `node.val >= maxSoFar`, plus the two children's
  counts with the updated max. See [Count Good Nodes](#count-good-nodes-lc-1448).
- **Complexity.** `O(n)` time, `O(h)` space.

#### [662 · Maximum Width of Binary Tree](https://leetcode.com/problems/maximum-width-of-binary-tree/) — Medium

- **What it asks.** Return the maximum width of any level, counting the null-shaped
  gaps between the leftmost and rightmost real nodes.
- **Signal.** "widest level".
- **Approach.** BFS with `Long` virtual heap indices. Subtract the first index of
  the level **before** forming `2i` and `2i+1`, so relative gaps stay the same
  without exponential blow-up. Width of a level is `last − first + 1`. See the
  template under [Level-order traversal](#level-order-traversal-bfs).
- **Complexity.** `O(n)` time, `O(w)` space.
- **Watch out.** Use `Long` indices; the problem guarantees the answer fits in
  `Int`.

#### [222 · Count Complete Tree Nodes](https://leetcode.com/problems/count-complete-tree-nodes/) — Medium

- **What it asks.** Return the number of nodes in a **complete** binary tree.
- **Signal.** "count nodes, complete tree" — the shape is the clue.
- **Approach.** Walk the left and right spines. If those heights match, the
  subtree is **perfect** and the chapter formula `n = 2^(h+1) − 1` applies in
  `O(1)`. Otherwise recurse on both children. Each spine walk is `O(h) = O(log n)`
  on a complete tree, so the whole count is `O(log² n)` rather than `O(n)`.
- **Complexity.** `O(log² n)` time, `O(log n)` space.

#### [230 · Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) ⭐ — Medium

- **What it asks.** Return the kth smallest key in a BST (`k` is 1-indexed).
- **Signal.** "kth smallest" **and** BST.
- **Approach.** Inorder of a BST is sorted, so emit until the kth node and stop.
  The iterative stack pushes the left spine, pops/emits, then moves right — each
  pop returns the next value in sorted order. See
  [Why inorder on a BST is sorted](#why-inorder-on-a-bst-is-sorted).
- **Complexity.** `O(h + k)` time, `O(h)` space.

#### [98 · Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) ⭐ — Medium

- **What it asks.** Decide whether a binary tree obeys the BST property at every
  node.
- **Signal.** "is it a BST".
- **Approach.** Thread an open `(minAllowed, maxAllowed)` interval down: a call returns whether
  every key in that subtree lies strictly inside it, tightening `maxAllowed` on the left
  and `minAllowed` on the right. Equivalently, inorder must be strictly increasing. See
  the [worked solution](#-worked-1-validate-binary-search-tree--lc-98-).
- **Complexity.** `O(n)` time, `O(h)` space.
- **Watch out.** Comparing a node only to its immediate children misses an
  ancestor violation. Use `Long` bounds so `Int.MIN_VALUE` is legal.

#### [450 · Delete Node in a BST](https://leetcode.com/problems/delete-node-in-a-bst/) — Medium

- **What it asks.** Delete a key from a BST and return the (possibly new) root.
- **Signal.** "delete a key" in a BST.
- **Approach.** Recurse to the node; the call returns the root of that subtree
  after the deletion. Zero children → `null`; one child → that child; two children
  → copy the inorder successor (leftmost of the right subtree) into the node, then
  delete the successor (which has at most one child). See
  [Delete — the three cases](#delete--the-three-cases-lc-450).
- **Complexity.** `O(h)` time, `O(h)` space.

#### [99 · Recover Binary Search Tree](https://leetcode.com/problems/recover-binary-search-tree/) — Medium

- **What it asks.** Two nodes of a BST were swapped; restore the BST.
- **Signal.** "two nodes swapped".
- **Approach.** Inorder of a valid BST is sorted, so a swap produces one or two
  inversions. The first and last out-of-order nodes are the swapped pair; swap
  their values back. Morris inorder does this in `O(1)` extra space.
- **Complexity.** `O(n)` time; `O(1)` extra space with Morris.

#### [236 · Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) ⭐ — Medium

- **What it asks.** Given two nodes in a general binary tree, return their lowest
  common ancestor.
- **Signal.** "LCA" with **no** BST ordering.
- **Approach.** Each call returns a find (`p`, `q`, or an already-known LCA) or
  `null`. If both children report a find, this node is the LCA — `p` and `q` split
  here — and that is what you return; otherwise bubble the non-null side. See
  [In a general binary tree](#in-a-general-binary-tree--the-post-order-return).
- **Complexity.** `O(n)` time, `O(h)` space.

#### [863 · All Nodes Distance K in Binary Tree](https://leetcode.com/problems/all-nodes-distance-k-in-binary-tree/) — Medium

- **What it asks.** Return every node at distance `k` from a given target.
- **Signal.** "distance k from a target".
- **Approach.** Parent pointers turn the tree into an undirected graph (a tree is
  connected and acyclic). BFS from the target on that graph, `k` steps, using a
  visited set so you do not walk back through the parent. Each BFS layer is one
  edge farther.
- **Complexity.** `O(n)` time, `O(n)` space.

#### [337 · House Robber III](https://leetcode.com/problems/house-robber-iii/) — Medium

- **What it asks.** Max money from tree nodes such that no two adjacent
  (parent–child) nodes are both robbed.
- **Signal.** "no two adjacent on a tree".
- **Approach.** Each call returns a `(rob, skip)` pair: `rob` is this node's value
  plus `skip` of both children; `skip` is the max of each child's two states. The
  parent only needs those two numbers — the DFS return-value pattern with a pair
  instead of a single gain. See [DFS return-value shapes](#dfs-return-value-shapes).
- **Complexity.** `O(n)` time, `O(h)` space.

#### [124 · Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) ⭐ — Hard

- **What it asks.** Return the maximum sum of any node-to-node path (it need not
  pass through the root or a leaf).
- **Signal.** "max path any-to-any".
- **Approach.** `gain` returns the best **downward, extendable** sum: the node
  plus at most one child, with negatives clamped at `0`. The path *through* the
  node uses both children and updates a global best; that fork cannot be returned.
  See [The DFS return-value pattern](#the-dfs-return-value-pattern).
- **Complexity.** `O(n)` time, `O(h)` space.

#### [297 · Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) ⭐ — Hard

- **What it asks.** Encode a binary tree to a string and rebuild the identical
  tree from that string.
- **Signal.** "encode a tree" / design a `Codec`.
- **Approach.** Preorder with explicit null markers records values **and** shape.
  `serialize`'s DFS returns after emitting one node (or a `#`) plus both children.
  `deserialize`'s `build()` consumes one token and returns one subtree: `#` →
  null, else a node whose left and right are the next two `build()` results. See
  [Serialise and deserialise](#serialize-and-deserialize).
- **Complexity.** `O(n)` time and space each way.

#### [987 · Vertical Order Traversal of a Binary Tree](https://leetcode.com/problems/vertical-order-traversal-of-a-binary-tree/) — Hard

- **What it asks.** Group node values by vertical column, left column to right.
- **Signal.** "group by column".
- **Approach.** DFS or BFS keyed by `(col, row, val)`, then sort so columns go
  left to right and nodes in the same column follow row then value. Each visit
  records one triple; the return is the sorted grouping, not a recursive subtree
  answer. Sorting dominates.
- **Complexity.** `O(n log n)` time, `O(n)` space.

**⭐ Must-do core:** 104, 226, 101, 112, 543, 110, 235, 102, 199, 105, 98, 230,
236, 124, 297 — height and balance, BFS levels, BST inorder, LCA, and the
through-versus-return path pattern, which between them unlock most tree questions
you will see in a loop.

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
- [NeetCode · Trees](https://neetcode.io/practice) — DFS/BFS, BST validation, LCA and serialisation.
- [USACO Guide · Introduction to trees](https://usaco.guide/silver/intro-tree) — rooting, subtree sizes, and traversal problems.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 98 | [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) | [AlgoMonster #98](https://algo.monster/liteproblems/98) | Medium | ⭐ 🧩 Worked — inherited open-interval range bounds |
| 99 | [Recover Binary Search Tree](https://leetcode.com/problems/recover-binary-search-tree/) | [AlgoMonster #99](https://algo.monster/liteproblems/99) | Medium | Drill card — locate swapped inorder inversions |
| 100 | [Same Tree](https://leetcode.com/problems/same-tree/) | [AlgoMonster #100](https://algo.monster/liteproblems/100) | Easy | Drill card — lockstep recursive equality |
| 101 | [Symmetric Tree](https://leetcode.com/problems/symmetric-tree/) | [AlgoMonster #101](https://algo.monster/liteproblems/101) | Easy | ⭐ Drill card — crossed mirror recursion |
| 102 | [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) | [AlgoMonster #102](https://algo.monster/liteproblems/102) | Medium | ⭐ Drill card — BFS queue with level-size snapshot |
| 103 | [Binary Tree Zigzag Level Order Traversal](https://leetcode.com/problems/binary-tree-zigzag-level-order-traversal/) | [AlgoMonster #103](https://algo.monster/liteproblems/103) | Medium | Drill card — BFS alternating level direction |
| 104 | [Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) | [AlgoMonster #104](https://algo.monster/liteproblems/104) | Easy | ⭐ Drill card — postorder `1 + max(left, right)` |
| 105 | [Construct Binary Tree from Preorder and Inorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-preorder-and-inorder-traversal/) | [AlgoMonster #105](https://algo.monster/liteproblems/105) | Medium | ⭐ Drill + template — preorder root + inorder index-map split |
| 106 | [Construct Binary Tree from Inorder and Postorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-inorder-and-postorder-traversal/) | [AlgoMonster #106](https://algo.monster/liteproblems/106) | Medium | Drill + template — postorder from back, build right before left |
| 108 | [Convert Sorted Array to Binary Search Tree](https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/) | [AlgoMonster #108](https://algo.monster/liteproblems/108) | Easy | Drill card — midpoint root divide-and-conquer |
| 110 | [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | [AlgoMonster #110](https://algo.monster/liteproblems/110) | Easy | ⭐ Drill + template — postorder height with `-1` failure sentinel |
| 111 | [Minimum Depth of Binary Tree](https://leetcode.com/problems/minimum-depth-of-binary-tree/) | [AlgoMonster #111](https://algo.monster/liteproblems/111) | Easy | Drill card — BFS stops at first true leaf |
| 112 | [Path Sum](https://leetcode.com/problems/path-sum/) | [AlgoMonster #112](https://algo.monster/liteproblems/112) | Easy | ⭐ Drill + template — root-to-leaf remaining sum |
| 113 | [Path Sum II](https://leetcode.com/problems/path-sum-ii/) | [AlgoMonster #113](https://algo.monster/liteproblems/113) | Medium | Root-to-leaf variant — collect all matching paths with backtracking |
| 114 | [Flatten Binary Tree to Linked List](https://leetcode.com/problems/flatten-binary-tree-to-linked-list/) | [AlgoMonster #114](https://algo.monster/liteproblems/114) | Medium | Drill card — in-place right-spine rewiring / Morris thread |
| 116 | [Populating Next Right Pointers in Each Node](https://leetcode.com/problems/populating-next-right-pointers-in-each-node/) | [AlgoMonster #116](https://algo.monster/liteproblems/116) | Medium | Drill card — wire level `next` pointers on a perfect tree |
| 117 | [Populating Next Right Pointers in Each Node II](https://leetcode.com/problems/populating-next-right-pointers-in-each-node-ii/) | [AlgoMonster #117](https://algo.monster/liteproblems/117) | Medium | Drill card — `O(1)`-space level walk on an arbitrary binary tree |
| 124 | [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) | [AlgoMonster #124](https://algo.monster/liteproblems/124) | Hard | ⭐ 🧩 Worked — through-node fork vs single-branch return gain |
| 129 | [Sum Root to Leaf Numbers](https://leetcode.com/problems/sum-root-to-leaf-numbers/) | [AlgoMonster #129](https://algo.monster/liteproblems/129) | Medium | Drill card — carry `cur * 10 + val` down to leaves |
| 199 | [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | [AlgoMonster #199](https://algo.monster/liteproblems/199) | Medium | ⭐ Drill card — last node per BFS level (or right-first DFS) |
| 222 | [Count Complete Tree Nodes](https://leetcode.com/problems/count-complete-tree-nodes/) | [AlgoMonster #222](https://algo.monster/liteproblems/222) | Medium | Drill card — `O(log² n)` left/right spine height comparison |
| 226 | [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) | [AlgoMonster #226](https://algo.monster/liteproblems/226) | Easy | ⭐ Drill card — swap child pointers recursively |
| 230 | [Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) | [AlgoMonster #230](https://algo.monster/liteproblems/230) | Medium | ⭐ 🧩 Worked — iterative BST inorder with early stop |
| 235 | [Lowest Common Ancestor of a Binary Search Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) | [AlgoMonster #235](https://algo.monster/liteproblems/235) | Medium | ⭐ Drill + template — `O(h)` BST value-split walk |
| 236 | [Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) | [AlgoMonster #236](https://algo.monster/liteproblems/236) | Medium | ⭐ 🧩 Worked — postorder target bubble-up |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 | [AlgoMonster #261](https://algo.monster/liteproblems/261) | Medium | Graph bridge — connected + `n − 1` edges |
| 297 | [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) | [AlgoMonster #297](https://algo.monster/liteproblems/297) | Hard | ⭐ 🧩 Worked — preorder stream with explicit `#` null markers |
| 333 | [Largest BST Subtree](https://leetcode.com/problems/largest-bst-subtree/) 🔒 | [AlgoMonster #333](https://algo.monster/liteproblems/333) | Medium | Variant of 98 — bottom-up `(isBST, min, max, size)` summary |
| 337 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | [AlgoMonster #337](https://algo.monster/liteproblems/337) | Medium | Drill card — `(rob, skip)` state-pair DFS return |
| 428 | [Serialize and Deserialize N-ary Tree](https://leetcode.com/problems/serialize-and-deserialize-n-ary-tree/) 🔒 | [AlgoMonster #428](https://algo.monster/liteproblems/428) | Hard | Variant of 297 — encode each node's child count |
| 429 | [N-ary Tree Level Order Traversal](https://leetcode.com/problems/n-ary-tree-level-order-traversal/) | [AlgoMonster #429](https://algo.monster/liteproblems/429) | Medium | N-ary template — BFS over `children` lists |
| 437 | [Path Sum III](https://leetcode.com/problems/path-sum-iii/) | [AlgoMonster #437](https://algo.monster/liteproblems/437) | Medium | ⭐ 🧩 Worked — prefix-sum frequency map on root-to-node path |
| 449 | [Serialize and Deserialize BST](https://leetcode.com/problems/serialize-and-deserialize-bst/) | [AlgoMonster #449](https://algo.monster/liteproblems/449) | Medium | Variant of 297 — preorder without null markers via BST bounds |
| 450 | [Delete Node in a BST](https://leetcode.com/problems/delete-node-in-a-bst/) | [AlgoMonster #450](https://algo.monster/liteproblems/450) | Medium | Drill + template — 0/1/2-child cases via inorder successor |
| 530 | [Minimum Absolute Difference in BST](https://leetcode.com/problems/minimum-absolute-difference-in-bst/) | [AlgoMonster #530](https://algo.monster/liteproblems/530) | Easy | BST-inorder table — minimum gap between adjacent inorder keys |
| 543 | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | [AlgoMonster #543](https://algo.monster/liteproblems/543) | Easy | ⭐ Drill + template — `leftHeight + rightHeight` edges through node |
| 559 | [Maximum Depth of N-ary Tree](https://leetcode.com/problems/maximum-depth-of-n-ary-tree/) | [AlgoMonster #559](https://algo.monster/liteproblems/559) | Easy | N-ary variant — `1 + max` across `children` |
| 589 | [N-ary Tree Preorder Traversal](https://leetcode.com/problems/n-ary-tree-preorder-traversal/) | [AlgoMonster #589](https://algo.monster/liteproblems/589) | Easy | N-ary template — emit root before iterating `children` |
| 590 | [N-ary Tree Postorder Traversal](https://leetcode.com/problems/n-ary-tree-postorder-traversal/) | [AlgoMonster #590](https://algo.monster/liteproblems/590) | Easy | N-ary template — iterate `children` before emitting root |
| 653 | [Two Sum IV - Input is a BST](https://leetcode.com/problems/two-sum-iv-input-is-a-bst/) | [AlgoMonster #653](https://algo.monster/liteproblems/653) | Easy | BST-inorder table — sorted inorder two-pointer or `HashSet` |
| 662 | [Maximum Width of Binary Tree](https://leetcode.com/problems/maximum-width-of-binary-tree/) | [AlgoMonster #662](https://algo.monster/liteproblems/662) | Medium | Drill + template — BFS with per-level normalised `Long` heap indices |
| 783 | [Minimum Distance Between BST Nodes](https://leetcode.com/problems/minimum-distance-between-bst-nodes/) | [AlgoMonster #783](https://algo.monster/liteproblems/783) | Easy | BST-inorder table — adjacent inorder gap (paired with 530) |
| 863 | [All Nodes Distance K in Binary Tree](https://leetcode.com/problems/all-nodes-distance-k-in-binary-tree/) | [AlgoMonster #863](https://algo.monster/liteproblems/863) | Medium | Drill card — parent map + `k`-layer undirected BFS |
| 987 | [Vertical Order Traversal of a Binary Tree](https://leetcode.com/problems/vertical-order-traversal-of-a-binary-tree/) | [AlgoMonster #987](https://algo.monster/liteproblems/987) | Hard | Drill card — collect and sort `(col, row, val)` triples |
| 1448 | [Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | [AlgoMonster #1448](https://algo.monster/liteproblems/1448) | Medium | Drill + template — preorder carrying ancestor `maxSoFar` |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [10 · Linked Lists](10-linked-lists.md) | [README](README.md) | [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md) |

