# 11 · Trees & Binary Search Trees

> **Data that branches.** Folders inside folders, views inside views, replies to replies. The good news is that every part of a tree is itself a smaller tree, so if you can say what to do at *one* node, a function that calls itself does the rest.

You need a function that calls itself: read [15 · Recursion](15-recursion-and-backtracking.md) up to "Recursion trees" first, as the README's path suggests. You also need stacks and queues from [chapter 09](09-stacks-and-queues.md) and node references from [chapter 10](10-linked-lists.md).

**First reading:** from here through the three recursive traversals, level-order, the DFS return-value pattern, root-to-leaf paths, why inorder on a BST is sorted, and search and insert, with worked problems 1–3. **Second reading:** iterative postorder, Morris traversal, maximum width, Path Sum III, deletion, balanced trees, lowest common ancestor,
serialising, and worked problems 4–6.

**In this chapter:**
[A first tree](#a-first-tree) ·
[Terminology](#terminology) ·
[The TreeNode](#the-treenode) ·
[Traversals](#traversals) ·
[The DFS return-value pattern](#the-dfs-return-value-pattern) ·
[Path problems](#path-problems) ·
[Why inorder on a BST is sorted](#why-inorder-on-a-bst-is-sorted) ·
[BST operations](#bst-operations) ·
[Balanced trees](#balanced-trees-avl-and-red-black) ·
[Lowest common ancestor](#lowest-common-ancestor) ·
[Serialise & deserialise](#serialize-and-deserialize) ·
[N-ary trees & the graph bridge](#n-ary-trees-and-the-graph-bridge) ·
[Decode the question](#-decode-the-question-before-choosing-a-traversal) ·
[Problem set](#-problem-set--trees-and-bsts) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## A first tree

A linked-list node has one arrow, to the next node. Give each node *two* arrows, left and right, and you get this:

```text
          8
        /   \
       3     10
      / \      \
     1   6      14
```

How many nodes does it have? You can see six, but how would a program count them? In a list you walk along one arrow. Here, at node 8, there are two ways to go, and after walking down to 1 there is no arrow back up to reach 6.

Look at the picture again and cover everything except the part under the left arrow. What is left, 3 with 1 and 6 below it, *is also a tree*. So is the part under the right arrow. That suggests an answer that does not need any walking about:

> The number of nodes in a tree is 1 for the top node, plus the number in the left tree, plus the number in the right tree. An empty tree has 0.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun countNodes(node: TreeNode?): Int {
    if (node == null) return 0
    return 1 + countNodes(node.left) + countNodes(node.right)
}
```

Follow the answers coming back up, starting from the bottom:

```text
countNodes(1)  = 1 + 0 + 0 = 1
countNodes(6)  = 1 + 0 + 0 = 1
countNodes(3)  = 1 + 1 + 1 = 3
countNodes(14) = 1 + 0 + 0 = 1
countNodes(10) = 1 + 0 + 1 = 2
countNodes(8)  = 1 + 3 + 2 = 6
```

And the missing arrow back up? Each unfinished call remembers where it was, on the [call stack](09-stacks-and-queues.md#-the-call-stack--recursion-as-an-explicit-stack). That is what the recursion does for us.

Most of this chapter is this function with a different last line. The question to ask is always the same: *if someone gave me the answers for the left and right trees, how would I get the answer for the whole?*

---

## Terminology

A few exact words are needed before going on. In the tree above, 8 is the root; 1, 6 and 14 are leaves; 3 is the parent of 1 and 6.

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

Both count steps between levels, but from opposite ends:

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

A **binary tree** is one where every node has at most two children, called `left` and `right`. Four shapes have names, and they are *not* synonyms:

```text
full (0 or 2 children)    complete               perfect               a chain
        1                       1                      1               1
       / \                    /   \                  /   \              \
      2   3                  2     3                2     3              2
         / \                / \   /                / \   / \              \
        6   7              4   5 6                4   5 6   7              3
```

| Shape | Rule | Node count relation |
|-------|------|---------------------|
| **Full** (strict / proper) | Every node has **0 or 2** children — never exactly 1. | Leaves = internal nodes + 1. |
| **Complete** | Every level is full **except possibly the last**, which fills strictly **left to right**. | Shape of a **binary heap** ([ch.12](12-heaps-and-priority-queues.md)). |
| **Perfect** | All internal nodes have 2 children **and** all leaves share the same depth. | Exactly `n = 2^(h+1) − 1` nodes; `h = log₂(n+1) − 1`. |
| **Balanced** | Height is bounded by `O(log n)` — subtrees stay roughly equal. | **AVL tree**, named after its inventors Adelson-Velsky and Landis: heights differ by ≤ 1. |

### The n-vs-height relations (know these cold)

Most tree operations walk from the root towards a leaf, so their cost is the **height** `h`. How large is that? Each level of a binary tree can hold twice as many nodes as the one above: 1, 2, 4, 8. A million nodes fit in 20 levels. But they can also form a chain a million deep.

For a binary tree with `n` nodes and height `h` (in edges):

- **Minimum height:** `h ≥ ⌈log₂(n + 1)⌉ − 1`. Packed into a perfect tree
  (`n = 2^(h+1) − 1`), height cannot drop below `Ω(log n)`. Balanced operations
  run in `O(log n)`.
- **Maximum height:** `h = n − 1`. Degenerates into a **linked list** spine.

The next two points are about one kind of tree, the binary *search* tree (BST), which keeps smaller keys to the left and larger ones to the right. It has its [own section](#why-inorder-on-a-bst-is-sorted) later; come back to them then.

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

> 🏭 **Where this is actually used.** File systems, the views on an Android screen, HTML pages, and the structure a compiler builds from your source code (an *abstract syntax tree*, in which `2 + 3 * 4` is a `+` node with `2` on the left and a `*` node on the right).

> 📖 **Go deeper:** [Tree data structure (Wikipedia)](https://en.wikipedia.org/wiki/Tree_(data_structure)) ·
> [Binary tree (Wikipedia)](https://en.wikipedia.org/wiki/Binary_tree)

---

## The TreeNode

Every LeetCode tree problem uses this class. As with `ListNode`, the field is called `` `val` ``, which needs backticks because `val` is a Kotlin keyword.
Later code blocks repeat it in a one-line form so that each can be run by itself.

```kotlin
class TreeNode(var `val`: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}
```

- The value is `` `val` `` — access it as `` node.`val` ``.
- `left` / `right` are **nullable** (`TreeNode?`). Null means "no child here", in other words an empty tree. Writing the null case *first*, as in `countNodes`, removes most tree bugs.

```kotlin
// Java note: fields are `int val; TreeNode left, right;` — no backticks needed.
// Python note: `self.val`, `self.left`, `self.right`; None instead of null.
```

For an **N-ary** tree the shape changes to a list of children — covered in
[N-ary trees](#n-ary-trees-and-the-graph-bridge).

---

## Traversals

A **traversal** is a systematic procedure for visiting every node in a tree exactly once.
The three depth-first orders differ **only in where you place the root** relative to
recursing into the two subtrees:

- **Preorder** (prefix order): root → left → right (**before** children).
- **Inorder** (infix / symmetric order): left → root → right (**between** children).
- **Postorder** (postfix order): left → right → root (**after** children).

Going down one branch as far as possible before trying the next is called **depth-first search (DFS)**, and these are its three orders. The names say where the *node itself* comes: before, in between, or after its two subtrees.

Take a folder. To print a listing, you print the folder's name and then its contents: preorder. To delete it, you must first delete what is inside: postorder.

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

Check the inorder line by hand. Inorder of the tree at F is "everything left of F, then F, then everything right of F". The left part is the tree at B, so by the same rule it is `A`, then `B`, then the tree at D, which is `C D E`. Together: `A B C D E`, then `F`, then `G H I`. (G has no left child, so G comes first, and then the tree at I gives `H I`.)

### 🎯 Which traversal do I need?

Ask what a node needs to know when you reach it. If it needs only what is *above* it, use preorder. If it needs results from *below*, use postorder. If distance from the root matters, go level by level.

| What you need | Traversal | Why |
|---------------|-----------|-----|
| Copy / serialise a tree, print a directory tree | **Preorder** | You need the root before its subtrees to reconstruct top-down. |
| Read a **BST in sorted order**, kth smallest, validate BST | **Inorder** | On a BST, inorder = ascending (proved [below](#why-inorder-on-a-bst-is-sorted)). |
| Delete / free a tree, compute size/height, post-order aggregation (diameter, max-path-sum) | **Postorder** | You need **children's answers before the parent's**. |
| Shortest path in edges, level grouping, "right side view", "min depth" | **Level-order (BFS)** | Explores by distance from the root. |
| Inorder with **O(1)** extra space | **Morris** | Threads the tree instead of using a stack. |

### Recursive traversals

All three are the same function. Only the position of the `result.add(...)` line differs.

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

- **⏱️ Complexity:** `O(n)` time, since each node is visited once. Space is the number of unfinished calls at one time, which is the height: `O(h)`. That is about 20 for a million nodes in a well-spread tree, but a million for a chain, and then the program crashes with a stack overflow.

### Iterative preorder & inorder

To survive very deep trees, keep the unfinished work on your own stack, as in [chapter 09](09-stacks-and-queues.md#-the-call-stack--recursion-as-an-explicit-stack). Interviewers ask for this to see whether you know what the recursion was doing for you.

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

### Iterative postorder — the genuinely tricky one

*Second reading.* Postorder is hard iteratively because you must emit a node **only after both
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

On the small tree `2` with children `1` and `3`, the single-stack version goes: push 2, push 1; 1 has no right child, so emit 1; look at 2, whose right child 3 has not been done, so go there and push 3; emit 3 and remember it; look at 2 again, whose right child *is* the one just finished, so emit 2. Result `[1, 3, 2]` ✓.

### Morris traversal — inorder in O(1) space

*Second reading; asked rarely.* The traversals above use memory to remember the way back up, O(h) for most of them (O(n) for the version with two stacks). Can the tree itself remember it?

### 🧠 Why it works

A tree with `n` nodes has `n + 1` empty child slots doing nothing. Inorder needs one piece of information per left subtree: after its *last* node, go back up to me. That last node is the rightmost one in the left subtree, and its right slot is empty. So write the way back into that slot. This borrowed arrow is called a **thread**.

```text
       4                 4 <------+            Visiting 4 for the first time:
      / \               / \       |            the last node of its left subtree is 3.
     2   6             2   6      |            Set 3.right = 4, then go left.
    / \               / \         |
   1   3             1   3 -------+            After 1, 2, 3, following 3.right leads back to 4.
                                               Now 3.right is already 4: left part done.
                                               Remove the thread, emit 4, go right.
```

So when we arrive at a node with a left child, we look at the end of its left subtree. No thread there means this is the first visit; a thread means we have come back. Each thread is removed when it has been used, so the tree ends as it began.

Finding the end of the left subtree looks like extra work inside the loop, but those walks go down each edge at most twice over the whole run, so the total is still `O(n)`, with `O(1)` extra memory.

```mermaid
flowchart TD
    A["curr has a left child?"] -->|no| B["emit curr; go right"]
    A -->|yes| C["find predecessor = rightmost of left subtree"]
    C --> D{"predecessor.right == null?"}
    D -->|yes, no thread yet| E["set thread predecessor.right = curr; go left"]
    D -->|no, thread exists| F["remove thread; emit curr; go right"]
```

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

Process the tree **row by row**, top to bottom. This is **breadth-first search (BFS)**. Recursion does not help here, because the next node in the row is usually in a different subtree.

What must be remembered? When we handle a node, its children belong to the *next* row, so they have to wait until this row is finished. First to be noticed, first to be handled: a queue.

One question remains: how do we know where a row ends? At the moment a row begins, the queue holds *exactly that row*. So write down its size, and take out that many.

For the tree 8 / 3, 10 / 1, 6, 14 from the start of the chapter:

| Queue when the row begins | Size | Taken out | Children added behind them |
|---|---:|---|---|
| `8` | 1 | 8 | 3, 10 |
| `3, 10` | 2 | 3, 10 | 1, 6, 14 |
| `1, 6, 14` | 3 | 1, 6, 14 | none |

Result: `[[8], [3, 10], [1, 6, 14]]`.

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
  `(n + 1)/2` for the bottom level of a perfect tree, so `O(n)` worst case.
- **🎯 How to recognise it:** "level", "each row", "left/right side view", "zigzag",
  "minimum depth", "connect nodes at the same level", "widest level". Any per-level
  aggregation → BFS with the size snapshot.
- **🐛 Bugs:** forgetting the size snapshot and reading `queue.size` *inside* the loop
  after you have already enqueued children — that mixes two levels together. Capture
  it **once**, before the `repeat`.

**Maximum width with virtual indices** (LC 662, second reading) asks how wide the widest row is, *counting the gaps* where nodes are missing. Give each position in a row a number, as if the tree were perfect: the children of position `i` get `2i` and `2i + 1`. Then the width is last minus first plus one, gaps included. These numbers double at every level and would soon overflow, even as
`Long`. Only the differences matter, so subtract the first number of each row before numbering its children.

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

Traversals only *visit*. Most questions want something *computed* from the whole tree, and for that each call must hand something back.

---

## The DFS return-value pattern

`countNodes` at the start of the chapter returned a number, and the parent combined two such numbers. For many problems the only real decision is **what each call should return to its parent**.

Often it is simply the answer. Sometimes the answer cannot be computed from the children's *answers*, and you must return something else. Here is the standard case.

**The question.** What is the longest path between any two nodes, counted in edges (the **diameter**)? In the tree below it is 4, along `7 – 4 – 2 – 5 – 8`, which does not go through the root.

```text
        1
       /
      2
     / \
    4   5
   /     \
  7       8
```

**The slow way.** The longest path has a highest node, where it turns. At that node, its length is the height of the left side plus the height of the right side (counting height in nodes here). So for every node compute both heights and take the best sum. Each height needs a walk through the subtree, so on a chain of `n` nodes this is O(n²).

**What is wasted?** To get the height at 1, we walk through 2, 4, 5, 7 and 8. Then at 2 we walk through 4, 5, 7 and 8 again. But the height at 1 is just one more than the height at 2, which we would have known if we had done 2 first.

**The better idea.** One postorder walk that *returns heights*, and at each node also compares left plus right with the best sum so far. Each node is handled once.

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

**Diameter of a binary tree** (LC 543), from the question above:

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

| Node (children first) | Left, right heights | Left + right | `best` | Returned |
|---:|---|---:|---:|---:|
| 7 | 0, 0 | 0 | 0 | 1 |
| 4 | 1, 0 | 1 | 1 | 2 |
| 8 | 0, 0 | 0 | 1 | 1 |
| 5 | 0, 1 | 1 | 1 | 2 |
| 2 | 2, 2 | **4** | 4 | 3 |
| 1 | 3, 0 | 3 | 4 | 4 |

At node 2 the call *records* 4 and *returns* 3. Those are different on purpose. If it returned 4, node 1 would believe there is a straight path of 4 below it.

**Binary tree maximum path sum** (LC 124) has the same shape with sums instead of lengths. Values can be negative, so a branch whose best sum is below zero is better left out; `maxOf(…, 0)` does that. (A trace is in [worked problem 3](#-worked-3-binary-tree-maximum-path-sum--lc-124-).)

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

**Balanced binary tree** (LC 110) asks whether, at *every* node, the two heights differ by at most one. The slow way computes heights again at each node, with the same waste as before. One walk is enough if each call reports two things: the height, and whether something below was already wrong. Since a height is never negative, `-1` can
carry the second message. (A special value like that is a **sentinel**.)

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

> 🏭 **Where this is actually used.** Android measures a screen this way: each parent view asks its children for their sizes, combines them, and reports its own size upwards.

> 📖 **Go deeper:** [Recursion and tree DFS (GeeksforGeeks)](https://www.geeksforgeeks.org/tree-traversals-inorder-preorder-and-postorder/) ·
> [Tree diameter (Wikipedia)](https://en.wikipedia.org/wiki/Longest_path_problem)

---

## Path problems

So far information travelled up. It can also travel *down*, as a parameter: the sum so far, the largest value so far. Each child gets its own copy, so what happens in one branch cannot disturb the other.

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
downward segment (need not start at the root or end at a leaf).

**The slow way.** Start at every node and walk down from it, adding up. A node deep in the tree is added once for each of its ancestors, so the cost is `O(n · h)`, which is `O(n²)` on a chain. The repeated work is adding the same stretch of values again for every starting point.

### 🧠 Why it works — prefix sums, but on a tree path

Look at a single path from the root: `10, 5, 3`, with target 8. The running totals are 0 (before the first), 10, 15, 18. The stretch `5, 3` sums to `18 − 10 = 8`. So at the node with total 18, ask: *did some earlier total equal 18 − 8 = 10?* This is [subarray sum equals k](04-arrays-and-strings.md#subarray-sum-equals-k-with-a-hashmap) from chapter 04, with the path as the
array and a hash map of earlier totals.

The new difficulty is the branching. When the walk leaves a branch and enters its sibling, the totals from the first branch must no longer count, since they are not above us any more. So **each node lowers the count of its own total again before returning**. Then the map always describes exactly the path from the root to the current node.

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

> 📖 **Go deeper:** [Prefix sum (Wikipedia)](https://en.wikipedia.org/wiki/Prefix_sum) ·
> [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking)

---

## Why inorder on a BST is sorted

[Binary search](07-binary-search.md) finds a value in a sorted array by looking at the middle and discarding half. But inserting into a sorted array means shifting everything after it: O(n). Can we keep the halving and avoid the shifting?

Keep the *decisions* and drop the array. Look at the tree from the start of the chapter again:

```text
          8
        /   \
       3     10
      / \      \
     1   6      14
```

Search for 6. At 8: 6 is smaller, so go left, and the whole right side is out of the question. At 3: larger, go right. Found, after three looks. To *insert* 7, search for it: left at 8, right at 3, right at 6, and there the place is empty. Put 7 there. Nothing was shifted.

This works because the tree follows a rule. It is a **binary search tree (BST)**:

> **BST property:** for every node, *all* keys in its left subtree are smaller than its key, and *all* keys in its right subtree are larger.

Note the word *all*. It is not enough that each child is on the correct side of its parent. If 6 above were a 9, it would still be larger than its parent 3, but searching for 9 would go right at 8 and never find it.

The rule has a useful consequence. Walk the tree inorder, that is left part, node, right part, and you get `1, 3, 6, 8, 10, 14`: **an inorder walk of a BST gives the keys in ascending order.**

### 🧠 Why it works — proof by induction

In short: everything in the left part is smaller than the node, everything in the right part is larger, and inside each part the same holds again. Written out as a proof, where `++` means "followed by":

- **Base case:** `T` is empty → the sequence is empty → trivially sorted.
- **Inductive hypothesis:** assume `inorder(L)` and `inorder(R)` are each sorted for
  the left and right subtrees of the root `r`.
- **Inductive step:** by definition, `inorder(T) = inorder(L) ++ [r.key] ++ inorder(R)`.
  By the BST property, **every** key in `L` is `< r.key` and **every** key in `R` is
  `> r.key`. By the hypothesis, `inorder(L)` is sorted and its last element is `< r.key`;
  `inorder(R)` is sorted and its first element is `> r.key`. Concatenating a sorted
  block, then a value larger than all of it, then a sorted block all larger still,
  yields a globally sorted sequence. ∎

### 🎯 The BST-inorder family

Each of these becomes easy when you ask what you would do with the *sorted array*, and then do it during the inorder walk:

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
> The *bounds* method (pass `(min, max)` down) is the common alternative, and needs
> `Long` limits for the same reason — shown in the [problem set](#-problem-set--trees-and-bsts).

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
| Worst case | Traversal remains `O(n)` | Plain BST can still have `h = n − 1`; balance is not guaranteed |

> 📖 **Go deeper:** [Binary search tree (Wikipedia)](https://en.wikipedia.org/wiki/Binary_search_tree) ·
> [Sedgewick · BSTs](https://algs4.cs.princeton.edu/32bst/) ·
> [VisuAlgo · BST](https://visualgo.net/en/bst)

Next, how to change such a tree without breaking its rule.

---

## BST operations

All three walk down one path, so all are `O(h)`: `O(log n)` when the tree is well spread, `O(n)` when it is a chain.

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

In `insertIntoBST`, a line like `root.left = insertIntoBST(root.left, value)` says "my left subtree is whatever the insertion returns". Usually that is the same node as before. At the empty place it is the new node, and that is how it gets attached.

New keys always land as a **leaf** — you never reshuffle existing nodes on insert.
This version follows the chapter's **strict BST** contract and leaves the tree
unchanged when the key already exists. If a problem permits duplicates, choose and
document one policy, such as "equal keys go right," in every operation.

### Delete — the three cases (LC 450)

A deleted node may have children that need a new parent. There are three cases: no child, one child, or two.
With no child, just remove the node. With one child, that child moves up into its place.

Two children are harder. Delete 8 from the tree below. Two subtrees would be left without a top. Which key could take the place of 8? It must be larger than everything on the left and smaller than everything else on the right. The next key in sorted order fits: the smallest on the right, found by going right once and then left as far as possible.

```text
delete 8:  the next key is 10     copy 10 over 8          remove the old 10

          8                            10                          10
        /   \                         /  \                        /  \
       3     12                      3    12                     3    12
            /  \                         /  \                        /  \
          10    14                     10    14                    11    14
            \                            \
             11                           11
```

The old 10 has no left child (otherwise that child would have been smaller, and we would have gone there), so removing it is an easy case: its right child 11 moves up.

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

> 📖 **Go deeper:** [Hibbard deletion in BSTs (Sedgewick)](https://algs4.cs.princeton.edu/32bst/) ·
> [VisuAlgo · BST Operations](https://visualgo.net/en/bst)

---

## Balanced trees (AVL and red-black)

Interviews rarely ask you to write a balanced tree. They do ask why such trees exist, what Java's `TreeMap` is, and when you would use one.

### Why balancing exists

Insert 1, 2, 3, … into a plain BST in that order. Each key is larger than all before it, so it goes to the far right, and the tree is a chain. Search is O(n), no better than a list. Data arriving in sorted order, such as timestamps or increasing IDs, is common, so this is not a rare accident.

**Self-balancing** trees repair the shape after each insertion or deletion. The repair is a small rearrangement called a **rotation**. Here, 3 has just been inserted below 2 below 1:

```text
   1                              2
    \                            / \
     2        rotate left       1   3
      \       around 1
       3

In general, with whole subtrees A, B, C hanging below:

     x                            y
    / \                          / \
   A   y        ------>         x   C
      / \                      / \
     B   C                    A   B
```

Is it still a BST? Read both general pictures inorder: `A x B y C`, and `A x B y C`. The same, so the order rule holds. Only B changed its parent, and it lies between `x` and `y` in both. That is three references changed, whatever the size of A, B and C:

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

/** Returns the new top of this subtree; the caller stores it where `x` was. */
fun rotateLeft(x: TreeNode): TreeNode {
    val y = x.right!!
    x.right = y.left        // B moves across
    y.left = x
    return y
}
```

A right rotation is the mirror image. The kinds of balanced tree differ in *when* they rotate, that is, in how much imbalance they put up with.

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

> 💡 **For an interview.** Java's `TreeMap` and `TreeSet` are red-black
> trees, and the common C++ `std::map`/`std::set` implementations are too. They accept slightly weaker
> balance for cheaper inserts, which suits a general-purpose ordered map. When
> a problem needs **sorted order plus `O(log n)` insert/delete/search plus
> floor/ceiling/range queries**, say: *"I'd use a balanced BST — in Kotlin/JVM, a
> `TreeMap`."* See [ch.12](12-heaps-and-priority-queues.md#-when-not-to-reach-for-a-heap)
> for when `TreeMap`/`TreeSet` beats a heap.

`java.util.TreeMap` offers `firstKey`, `lastKey`, `floorKey` (largest key ≤ x) and `ceilingKey` (smallest key ≥ x), each `O(log n)`. `TreeSet` has the same operations under the names `first`, `last`, `floor` and `ceiling`. `headMap`, `tailMap` and `subMap` (for sets: `headSet`, `tailSet`, `subSet`) give a view of a range; going through that view costs time for each entry you visit.

**When is a hash map better, and when a tree?** A `HashMap` finds one key in expected O(1), faster than O(log n). It cannot tell you the *next* key, the smallest, or all keys between two values. If you need order, use the tree; if not, the hash map.

**Why databases use B-trees instead.** Each step down a binary tree may be a separate read from disk, and disks deliver a whole page of several kilobytes at a time. A **B-tree** puts hundreds of keys in each node, so that a node fills a page. A billion keys then need about four or five levels instead of thirty.

> 🏭 **Where this is actually used.** The normal Linux scheduler keeps the runnable tasks of each processor in a red-black tree. Since version 6.6 it moved from the older Completely Fair Scheduler to [EEVDF](https://docs.kernel.org/scheduler/sched-eevdf.html), which orders the tree by a virtual deadline and stores one extra value in each node, so that it finds the earliest deadline among the tasks that are owed time in O(log n). Index files in PostgreSQL, SQLite and MySQL InnoDB are B-trees or close relatives.

> 📖 **Go deeper:** [AVL tree (Wikipedia)](https://en.wikipedia.org/wiki/AVL_tree) ·
> [Red–black tree (Wikipedia)](https://en.wikipedia.org/wiki/Red%E2%80%93black_tree) ·
> [VisuAlgo · AVL](https://visualgo.net/en/bst)

---

## Lowest common ancestor

The **lowest common ancestor (LCA)** of nodes `p` and `q` is the **deepest** node
in the tree that has both `p` and `q` as descendants (a node is defined as its own
ancestor). In a company chart, it is the closest manager two people share. In our tree of `8 / 3, 10 / 1, 6, 14`, the LCA of 1 and 6 is 3; of 1 and 14 it is 8; of 3 and 6 it is 3 itself.

**The slow way** works for any tree: find the path from the root to each node, `8, 3, 1` and `8, 3, 6`, and compare them from the top. The last node they have in common is the answer, 3. It takes two searches and memory for two paths. What we can improve depends on what we know about the tree.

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

With no order to guide us, both subtrees must be searched, and the [DFS return pattern](#the-dfs-return-value-pattern) decides what to report.

### 🧠 Why it works

Each call returns "a node I found (`p`, `q`, or an LCA) in my subtree, else null". At
any node: if the left subtree reports a find **and** the right subtree reports a
find, then `p` and `q` are on opposite sides, so **this node is their LCA**. If only
one side reports, pass that report upward unchanged.

Why may the search stop as soon as it meets `p`, without looking whether `q` is below? If `q` is below `p`, then `p` is the answer, and `p` is what gets reported, because no other branch reports anything. If `q` is elsewhere, the node where the two reports meet is the answer.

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

With 100,000 questions about the same large tree, O(n) each is too slow. **Binary lifting** stores, for every node, its ancestors 1, 2, 4, 8, … levels up. Any distance is a sum of such jumps, so a node can climb `h` levels in about `log₂ h` jumps instead of `h` steps. First lift the deeper node to the level of the other. If they are now the same node, that is the answer: one was above the other. Otherwise lift both together with the largest jumps that keep them apart, and the parent of where they stop is the answer.
That costs `O(n log n)` to prepare and `O(log n)` per question. (An alternative writes down the depths met on a walk round the whole tree, an *Euler tour*. The LCA is then the shallowest node between two positions, a **range minimum query (RMQ)**, which a sparse table answers in `O(1)`.) The code is in
[20 · Advanced data structures](20-advanced-data-structures.md).

> 🏭 **Where this is actually used.** `git merge-base` finds the commit from which two branches separated. A commit can have two parents, so the history is not a tree and Git needs a more general version, but the question is the same.

> 📖 **Go deeper:** [Lowest common ancestor (Wikipedia)](https://en.wikipedia.org/wiki/Lowest_common_ancestor) ·
> [LCA via binary lifting (CP-Algorithms)](https://cp-algorithms.com/graph/lca_binary_lifting.html)

---

## Serialize and deserialize

To **serialise** a tree is to encode its hierarchical structure and values into a linear
string or byte sequence; to **deserialise** is to reconstruct the original identical tree
from that stream (LC 297). The clean, canonical solution is **preorder with explicit
null markers**.

### 🧠 Why it works — why null markers are the whole trick

A traversal sequence of *values only* is **ambiguous**. The preorder `1, 2` could be a 1 with a left child 2, or a 1 with a right child 2. The missing children are part of the tree's shape, so they must be written too. Writing a marker (say `#`) for every missing child records the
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

Read it back from the left. `1` is the root, and next comes its whole left subtree. `2` starts that subtree; its left is `#` and its right is `#`, so the subtree is complete and the next token must begin the right subtree of 1. `3` starts it, and so on. Nobody had to tell us where a subtree ends.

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
> `postorder + inorder` reconstruct the tree **uniquely**. Preorder and postorder together
> are *not* enough: a 1 with left child 2 and a 1 with right child 2 both give `1, 2` and `2, 1`.

**Build from preorder + inorder** (LC 105). Do one by hand. Preorder is `3, 9, 20, 15, 7` and inorder is `9, 3, 15, 20, 7`.

- Preorder begins with the root: 3. In the inorder list, everything before 3 is its left subtree, `9`, and everything after is its right subtree, `15, 20, 7`.
- The next preorder value, 9, is the root of the left subtree. That part has only one value, so it is a leaf.
- The next, 20, is the root of the right subtree. In `15, 20, 7` it has 15 on its left and 7 on its right.

```text
      3
     / \
    9   20
       /  \
      15   7
```

Each step looks up a root in the inorder list. Scanning for it makes the whole O(n²) in the worst case; a map from value to position makes each lookup O(1) and the whole O(n):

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

> 📖 **Go deeper:** [Serialisation (Wikipedia)](https://en.wikipedia.org/wiki/Serialization) ·
> [Tree reconstruction (GeeksforGeeks)](https://www.geeksforgeeks.org/construct-tree-from-given-inorder-and-preorder-traversal/)

---

## N-ary trees and the graph bridge

Folders and views have any number of children, not two. An **N-ary tree** stores them in a list:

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

A summary for revision. `h` is the height and `w` the width of the widest row.

| Algorithm | Time, extra space | The mistake to avoid |
|---|---|---|
| Recursive traversals | O(n), O(h) | crash on a very deep tree |
| Iterative inorder | O(n), or O(h + k) for the first k; O(h) | loop condition needs `curr != null \|\| stack.isNotEmpty()` |
| Iterative postorder | O(n), O(h) with one stack | compare nodes with `!==`, not values |
| Morris inorder | O(n), O(1) | stopping early leaves threads in the tree |
| Level-order | O(n), O(w) | reading `queue.size` after adding children |
| BST validation | O(n), O(h) | checking only against the parent; use `Long` bounds |
| Height, diameter, best path | O(n), O(h) | returning the answer instead of the part a parent can extend |
| LCA | O(h) in a BST, O(n) otherwise | the general version assumes both nodes exist |
| Serialise | O(n), O(n) | leaving out the null markers |
| Rebuild from two orders | O(n), O(n) with an index map | needs distinct values |
| Root-to-leaf paths | O(n), O(h) | treating a missing child as a leaf |
| Prefix sums on a path | O(n), O(n) | not removing the total on the way back |
| BST search, insert, delete | O(h) | O(n) on a chain; decide what duplicates do |
| Balanced BST (`TreeMap`) | O(log n) | writing rotations by hand when the library has them |
| N-ary traversals | O(n), O(h) or O(w) | there is no standard inorder |

---

<a id="decode-the-question-before-choosing-a-traversal"></a>
## 🎯 Decode the question before choosing a traversal

Before writing code, decide what one call must return, or that you want rows instead. Then pick the row below that matches.

| Prompt shape | Return contract | Clues & guarantees | Target complexity | Traversal & mechanism |
|---|---|---|---|---|
| "per level", minimum depth, side view | Levels, a depth, or one value per level | Distance from root matters; width can reach `O(n)` | `O(n)` time, `O(w)` space | **BFS queue** + level-size snapshot |
| Subtree height, balance, diameter | Scalar per tree or boolean | Parent needs completed child results; skew can reach `n` | `O(n)` time, `O(h)` space | **Postorder DFS** returning height or sentinel |
| Kth, predecessor, sorted keys | One key or ordered sequence | BST inorder is sorted; strict keys; `1 <= k <= n` | `O(h + k)` once; `O(h)` if augmented | **Inorder** stack; subtree sizes for repeated rank queries |
| Root-to-leaf condition | Boolean, count, or path list | Must end at a true leaf; state belongs to ancestor chain | `O(n)` time, `O(h)` space (+ output) | **Preorder DFS** carrying sum/path down; backtrack |
| Any-node path optimum | Global maximum or minimum | Path bends once through highest node; negatives allowed | `O(n)` time, `O(h)` space | **Postorder DFS**; update global best + return single-branch gain |
| LCA / ancestor query | Node reference | BST value split vs generic tree bubble; targets present | `O(h)` BST, `O(n)` generic | **BST split walk**; generic **postorder bubble-up** |


---

## 📋 Problem set — trees and BSTs

Ordered easy → hard. ⭐ = must-do (heavy Blind-75 / NeetCode-150 overlap). Six are
worked in full; the rest are compact drill cards.

### 🧩 Worked: 1. Validate Binary Search Tree — LC 98 ⭐

🔗 **[LeetCode 98 · Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/)** — *Medium*

**The question.** Does a given binary tree follow the BST rule at every node? Equal keys are not allowed.

**The obvious answer is wrong.** Check that each left child is smaller and each right child larger than its parent. Now look at this tree:

```text
      5
     / \
    1   7
       / \
      4   9
```

Every child is on the correct side of its parent, yet 4 is to the right of 5. A search for 4 would go left at 5 and miss it.

**The slow correct way.** At each node, find the largest key on the left and the smallest on the right and compare. Each search walks a subtree, so it can take O(n²).

**What is wasted?** The same comparison, seen from below. Going down to 4, we already passed 5 (going right, so everything below must be larger than 5) and 7 (going left, so smaller than 7). Those two facts are all that 4 must satisfy: it must lie strictly between 5 and 7. So pass the allowed range *down*. Going left replaces the upper limit, and going right replaces the lower one. Each node is then checked once.

(The other O(n) solution, walking inorder and checking that each key is larger than the one before, is [above](#why-inorder-on-a-bst-is-sorted).)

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

**Dry run** on the tree above:

| Node | Must lie between | OK? |
|---:|---|---|
| 5 | −∞ and +∞ | yes |
| 1 | −∞ and 5 | yes |
| 7 | 5 and +∞ | yes |
| 4 | 5 and 7 | **no** → return `false` ✓ |

**Why it is correct.** The range passed to a node is the combination of all limits set by its ancestors. So "every node is within its range" is the BST rule, looked at from each descendant instead of from each ancestor.

**Why `Long`?** A node may hold `Int.MIN_VALUE`. With an `Int` lower limit of the same value, the check `<=` would reject it.

**Complexity.** O(n) time, O(h) space.

- **Variants:** return the largest valid BST subtree ([Largest BST Subtree](https://leetcode.com/problems/largest-bst-subtree/), LC 333 🔒); *[Recover BST](https://leetcode.com/problems/recover-binary-search-tree/)* (99)
  swaps the fix — find the two out-of-order nodes via inorder and swap them back.

### 🧩 Worked: 2. Kth Smallest Element in a BST — LC 230 ⭐

🔗 **[LeetCode 230 · Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/)** — *Medium*

**The question.** Return the k-th smallest key of a BST, counting from 1. For `3` with children `1` and `4`, where 1 has a right child 2, and `k = 2`, the answer is 2.

**The slow way.** Walk inorder into a list and take item `k − 1`. O(n) time and memory. (Slower still would be to ignore the BST and sort.)

**What is wasted?** If `k` is 2 and there are a million keys, we collect 999,998 that nobody asked for. Inorder delivers them in ascending order, so count them as they come and stop. Stopping in the middle is awkward with recursion, since all the waiting calls must be told to stop too, and easy with an explicit stack.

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

**Dry run** on that tree, `k = 2`:

| Action | Stack, top last | `remaining` |
|---|---|---:|
| push 3, push 1 | `3, 1` | 2 |
| pop 1; it is the smallest | `3` | 1 |
| move to its right child, push 2 | `3, 2` | 1 |
| pop 2 | `3` | **0 → return 2** ✓ |

**Complexity.** O(h + k) time: up to `h` steps down to the smallest, then `k` keys. O(h) space.

- **Follow-up (very common):** *"What if the BST is modified often and you need many
  kth queries?"* → augment each node with its **subtree size**; then descend using
  those counts in `O(h)` per query. Store counts, update on insert/delete.
- **Variants:** kth *largest* → reverse inorder (right, root, left).

### 🧩 Worked: 3. Binary Tree Maximum Path Sum — LC 124 ⭐

🔗 **[LeetCode 124 · Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/)** — *Hard*

**The question.** A path is a chain of connected nodes, each used at most once. It may start and end anywhere. What is the largest possible sum of its values, when values may be negative?

```text
     -10
     /  \
    9    20
        /  \
       15   7            best path: 15 - 20 - 7 = 42
```

**The slow way.** Every pair of nodes has exactly one path between them. Try all pairs: at least O(n²).

**The better idea.** Group the paths by their *highest* node. The best path whose highest node is 20 is 20, plus the best way down on the left if that helps, plus the best way down on the right if that helps. So at each node we need one number from each child: the best sum of a path that starts at the child and only goes down. This is the [diameter](#the-dfs-return-value-pattern) solution with sums instead of lengths, and the code is there.

What a node may *return* is the point of the problem. The 42 at node 20 uses both children. If −10 extended it, the path would visit 20 and then have three branches, which is not a path. So 20 returns only `20 + 15 = 35`.

**Dry run**, children before parents:


| Node | leftGain, rightGain | through = val+leftGain+rightGain | best | return = val+max(leftGain,rightGain) |
|------|---------------------|----------------------------------|------|--------------------------------------|
| 9 | 0, 0 | 9 | 9 | 9 |
| 15 | 0, 0 | 15 | 15 | 15 |
| 7 | 0, 0 | 7 | 15 | 7 |
| 20 | 15, 7 | **42** | **42** | 35 |
| −10 | 9, 35 | 34 | 42 | 25 |

Answer **42** ✓. Try it also on a tree with the single node −3. The answer must be −3, not 0: a path has at least one node. That is why `best` starts at `Int.MIN_VALUE` and not at 0.

**Why it is correct.** Every path has exactly one highest node, so taking the best over all highest nodes misses nothing.

**Complexity.** O(n) time, O(h) space.

- **Variants:** *Diameter* (543) is the same shape counting edges; *House Robber III*
  (337) returns a `(rob, skip)` pair instead of a single gain.

### 🧩 Worked: 4. Lowest Common Ancestor of a Binary Tree — LC 236 ⭐

🔗 **[LeetCode 236 · Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/)** — *Medium*

**The question.** Given references to two nodes `p` and `q` that are both in a binary tree without any ordering, return the lowest node that has both below it, where a node counts as being below itself.

The slow way (two root paths) and the one-pass method with its code are in [Lowest common ancestor](#in-a-general-binary-tree--the-post-order-return). Trace both kinds of case on this tree:

```text
        3
      /   \
     5     1
    / \   / \
   6   2 0   8
```

| Call at | `p = 5`, `q = 1` | `p = 5`, `q = 2` |
|---|---|---|
| 5 | it is `p`: return 5 at once | it is `p`: return 5 at once, without seeing 2 |
| 1 | it is `q`: return 1 at once | nothing found in 0 or 8: return null |
| 3 | both sides report: return **3** ✓ | only the left reports: return **5** ✓ |

In the second case we never looked for 2. The answer is still right because of the promise that both nodes exist. Without that promise, search both sides fully and count how many of the two were found.

**Complexity.** O(n) time, O(h) space.

- **Follow-ups:** *with parent pointers* → treat as
  [linked-list intersection](10-linked-lists.md); *many queries* → binary lifting in
  [ch.20](20-advanced-data-structures.md); *BST version* (235) → the `O(h)` value
  split.

### 🧩 Worked: 5. Serialize and Deserialize Binary Tree — LC 297 ⭐

🔗 **[LeetCode 297 · Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/)** — *Hard*

**The question.** Turn a tree into a string, and the string back into exactly the same tree. The format is yours to choose.

The idea (preorder with a marker for each missing child), the code and a read-through are in [Serialize and deserialize](#serialize-and-deserialize). Before looking, answer these yourself:

- *Why is inorder with markers not enough?* A single node 1 gives `# 1 #`. A 1 with right child 2 gives `# 1 # 2 #`, and so does a 2 with left child 1. Two different trees, one string.
- *How many tokens does a tree of `n` nodes produce?* `2n + 1`. Each node has two child slots, `2n` in all, of which `n − 1` hold nodes. That leaves `n + 1` empty ones, plus the `n` values.
- *What does an empty tree become?* `#`, and reading it back gives `null`.

A real format would need more: a version number, a check for damaged input (`tokens.next()` simply fails on a cut-off string), and a way to write values that contain a comma or `#`. And both functions are recursive, so a chain of 100,000 nodes would overflow the stack; a level-order format with a queue avoids that.

**Complexity.** O(n) time and space each way.

- **Variants:** *[Serialize and Deserialize BST](https://leetcode.com/problems/serialize-and-deserialize-bst/)* (449) needs no null markers — bounds let you rebuild
  from preorder alone, so the string is shorter. *[Serialize and Deserialize N-ary Tree](https://leetcode.com/problems/serialize-and-deserialize-n-ary-tree/)* (428) 🔒 also
  encodes each node's **child count**.

### 🧩 Worked: 6. Path Sum III — LC 437 ⭐

🔗 **[LeetCode 437 · Path Sum III](https://leetcode.com/problems/path-sum-iii/)** — *Medium*

**The question.** Count the downward paths whose values add up to a target. A path may begin and end at any node but only goes from parent to child. Values may be negative.

```text
            10
           /  \
          5    -3
         / \     \
        3   2     11         target 8: three paths,
       / \   \               5 -> 3,  5 -> 2 -> 1,  -3 -> 11
      3  -2   1
```

The slow way, the running totals and the code are in [Path Sum III](#path-sum-iii--prefix-sums-on-the-path-the-key-trick) above. Because of the negative values, a sliding window will not work: extending a path may lower its sum, so you never know when to stop.

**Dry run**, showing only the nodes where a path is found:


| Closing node | `curr` | lookup `curr-8` | matching path |
|--------------|--------|-----------------|---------------|
| left `3` below `5` | 18 | 10 exists | `5→3` |
| `1` below `2` | 18 | 10 exists | `5→2→1` |
| `11` below `-3` | 18 | 10 exists | `-3→11` |

Look at the second row. When the walk reaches the 2, it has already visited 5's left child and everything under it. Their totals 18, 21 and 16 have been counted back down to zero, so only 0, 10 and 15 still have a positive count: exactly the nodes above. Without that removal, a total from the left branch could be matched with a node in the right branch, and we would count a "path" that does not exist.

**Complexity.** O(n) time on average, O(h) space for the calls. The map as written keeps keys whose count has dropped to zero, so it can hold up to `n` entries; removing them would bring it to O(h).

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
- **Approach.** Same BFS size snapshot as 102; reverse the list on odd levels (or fill it with `ArrayDeque.addFirst`; inserting at the front of an `ArrayList` shifts everything each time). The queue stays left-to-right so children are discovered in a stable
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
  `O(1)`. Otherwise recurse on both children. In a complete tree the last row ends in
  only one of the two subtrees, so the other one is perfect and finishes at once. That leaves one
  real recursive call per level, `O(log n)` levels with spine walks of `O(log n)` each: `O(log² n)` rather than `O(n)`.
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
- **Approach.** Inorder of a valid BST is sorted, so a swap leaves one or two
  places where a value is followed by a smaller one: one if the two were neighbours in the order, else two. The larger value of the *first* such place and
  the smaller value of the *last* are the swapped pair; swap them back. Morris inorder does this in `O(1)` extra space.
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
  plus `skip` of both children; `skip` is the *sum* over both children of the better of their two states, `max(L.rob, L.skip) + max(R.rob, R.skip)`. The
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

### Check your understanding

1. A binary tree has 1,000 nodes. What are the smallest and the largest possible heights, in edges?
2. You insert 5, 2, 8, 1, 9, 3 into an empty BST. Draw it. What does a level-order walk give?
3. Someone computes the diameter by returning `leftHeight + rightHeight` from each call. Find a tree of three nodes for which this gives a wrong answer.
4. In a BST, how do you find the smallest key larger than `x` in O(h) without a full inorder walk?
5. You are given the preorder of a BST without null markers. Why is that enough to rebuild it?

<details>
<summary>Answers</summary>

1. Smallest: 9, since levels 0 to 8 hold at most 511 nodes and level 9 is needed. Largest: 999, a chain.
2. The root is 5, with 2 (children 1 and 3) on the left and 8 (right child 9) on the right. Level order: `5, 2, 8, 1, 3, 9`.
3. The chain 1 → 2 → 3. The lowest node returns 0 + 0 = 0, the middle returns 0, and the top returns 0. The answer should be 2. The returned value must be a *height*, which grows by one at each node.
4. Walk from the root. If the node's key is larger than `x`, remember it as the best so far and go left to look for a smaller one; otherwise go right. The last remembered key is the answer. (`TreeMap.higherKey` does this.)
5. Sorting the preorder gives the inorder, and preorder plus inorder determine the tree. Directly: the first value is the root, the following smaller values form the left subtree and the larger ones the right.

</details>

**⭐ Must-do core:** 104, 226, 101, 112, 543, 110, 235, 102, 199, 105, 98, 230,
236, 124, 297.

**What you can do now.** You can write a tree function by deciding what one call returns, walk a tree in four orders, and use a BST when you need data that is both sorted and easy to change. [12 · Heaps](12-heaps-and-priority-queues.md) comes next: another tree, with a weaker rule that is much cheaper to maintain, for when you only ever want the smallest item.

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

