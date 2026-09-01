# 15 · Recursion & Backtracking

> Backtracking is the pattern interviewers reach for when they want to see whether
> you can **structure a search** rather than memorise an algorithm. Subsets,
> permutations, N-Queens, Sudoku, word search, generate-parentheses — they are all
> **one template** (`choose → explore → un-choose`) with a different choice set and
> a different pruning rule. This chapter builds the recursion mental model from the
> call stack up, derives the three canonical shapes so you can regenerate them
> under pressure, and turns *pruning* — the part that actually separates a pass
> from a fail — into a checklist.

**In this chapter:**
[Question-decoding card](#question-decoding-card) ·
[Recursion vs backtracking vs DP](#do-not-confuse-recursion-backtracking-and-dp) ·
[The call stack](#the-call-stack-and-jvm-stack-depth) ·
[Trust the recursion](#trust-the-recursion) ·
[Proving termination](#proving-termination) ·
[Recursion trees & complexity](#recursion-trees--reading-complexity-off-them) ·
[tailrec & iteration](#head-vs-tail-recursion-and-kotlins-tailrec) ·
[The backtracking template](#the-universal-backtracking-template) ·
[Subsets](#shape-1-subsets) ·
[Permutations](#shape-2-permutations) ·
[Combinations & duplicates](#shape-3-combinations-and-the-duplicate-rule) ·
[Backtracking complexity](#counting-the-cost-nodes-vs-leaves) ·
[Pruning](#pruning-the-real-skill) ·
[Backtracking → DP](#backtracking--memo--top-down-dp) ·
[Divide & conquer](#recursion-without-backtracking-divide--conquer) ·
[Problem set](#-problem-set--recursion--backtracking)

---

## Question-decoding card

Backtracking questions become much easier when you first name the **choice made at
one recursion level** and decide whether the output needs every path or only an
aggregate.

| Choice / state model | Expected answer | Guarantees to extract | Constraint signals | Legality preconditions | Target complexity | First candidate |
|---|---|---|---|---|---|---|
| Include/skip each item | all subsets, a count, or existence | duplicates? order relevant? each item once? | `n` around the low 20s when enumerating; output may be 2ⁿ | listing all subsets has an Ω(2ⁿ) output bound; sort before same-level duplicate skipping | O(n·2ⁿ) to list | subset backtracking / bitmask |
| Fill positions using unused items | all permutations/orderings | values distinct or repeated; all positions required | very small `n`; output may be n! | `used[i]` must represent indices; duplicate skip needs sorted input and `!used[i-1]` | O(n·n!) to list | permutation backtracking |
| Choose a forward sequence from index `start` | combinations, partitions, target sums | reuse allowed? fixed length? positives? sorted? | target small enough for bounded depth; exponential output | `i` permits reuse, `i+1` forbids it; overshoot pruning needs non-negative candidates | output-sensitive exponential | combination backtracking |
| Assign values under local constraints | one/all board placements or paths | what conflicts? can cells/items be reused? | small board but huge raw search | every mutation must be undone for sibling branches; prune only on a sound impossibility test | exponential, aggressively pruned | constraint backtracking |
| Same state reached by different histories | boolean/count/min/max | future depends only on a compact state signature | large enough that repeated recursion times out | memoisation is legal only when the future answer is path-independent | O(number of states × transitions) | top-down DP |
| Split into independent smaller inputs and combine | one computed value/structure | subproblems do not share mutable choices | balanced splits; recursion depth log n | combine step must reconstruct the parent answer from child answers | often O(n log n) | divide and conquer |

> **Decode in this order:** answer shape → one-level choice → mutable state →
> legality/prune → repeated-state test → complexity.

## Do not confuse recursion, backtracking, and DP

**Recursion is a control-flow tool.** Backtracking and top-down DP are two
different ways to use it.

| Technique | Does it undo choices? | Does it revisit a state? | Typical output | Correctness lens | Example |
|---|---|---|---|---|---|
| **Plain recursion / divide & conquer** | usually no shared choice to undo | subproblems are independent | one value/structure | induction: solve smaller inputs, combine | merge sort, tree height |
| **Backtracking** | **yes**: choose → explore → un-choose | may visit equivalent-looking states via different paths | all solutions, or search until one works | exhaustive decision tree + sound pruning | permutations, N-Queens |
| **Top-down DP** | not conceptually; it compares and caches results | repeated states are collapsed by memo | count, boolean, minimum/maximum | recurrence over complete state | word break, coin change |

```mermaid
flowchart TD
    A["At state S<br/>What must the answer contain?"] --> B{"List distinct solution paths?"}
    B -->|Yes| BT["Backtracking<br/>state = partial solution + legality sets"]
    BT --> C["choose x<br/>mutate S"]
    C --> D{"feasible / promising?"}
    D -->|No| U["undo x<br/>prune subtree"]
    D -->|Yes| E["recurse to S'"]
    E --> U
    B -->|No| R{"Can different histories reach<br/>the same future state key?"}
    R -->|Yes| DP["Top-down DP<br/>cache answer[key(S)]"]
    R -->|No| DC["Plain recursion / divide-and-conquer<br/>solve smaller independent inputs"]
```

**Fast decision rule.** If the prompt says "return **all** arrangements," expect
backtracking and an exponential output bound. If it asks only "is it possible?",
"how many?", or "what is the minimum?", immediately test whether `(index, budget,
mask, …)` repeats; if it does, cache it and call the result DP.

---

## The call stack and JVM stack depth

**In one line** — Every function call pushes a **stack frame** (its parameters,
locals, and return address); a recursive call just pushes *another* frame of the
same function, and each `return` pops one.

**🌍 Real-world analogy** — Russian nesting dolls, or a stack of sticky notes. To
work on a sub-task you write a new note and slap it on top; you can only ever act
on the **top** note; when it's done you peel it off and the note beneath resumes
exactly where it paused. The pile of notes *is* the call stack.

**🧠 Why it works** ⭐ — The call stack is what makes recursion *possible*: each
invocation gets its **own private copy** of the parameters and locals, so the
"same" function running at depth 5 doesn't clobber the variables of the same
function at depth 4. When a call returns, its frame is discarded and control
resumes in the caller's frame with the caller's values intact. This automatic
save/restore of state is precisely what a manual iterative solution has to
re-implement with an **explicit stack**.

```mermaid
sequenceDiagram
    participant M as main
    participant F3 as fact(3)
    participant F2 as fact(2)
    participant F1 as fact(1)
    M->>F3: call fact(3)
    F3->>F2: call fact(2)
    F2->>F1: call fact(1)
    F1-->>F2: return 1
    F2-->>F3: return 2*1 = 2
    F3-->>M: return 3*2 = 6
```

**🤔 In plain English**

| Term | Meaning |
|------|---------|
| stack frame | one function call's private scratch space (args + locals) |
| push | a call starts → a frame is added on top |
| pop | a `return` → the top frame is removed, caller resumes |
| stack depth | how many frames are stacked *right now* (max = recursion depth) |
| stack overflow | too many frames → the JVM throws `StackOverflowError` |

**⚠️ JVM stack depth is a real, hard constraint (~10⁴ frames).** The default JVM
thread stack (`-Xss`, typically ~512 KB–1 MB) holds only on the order of **10,000
nested frames** before `StackOverflowError`. If a problem has `n = 10⁵` and your
recursion depth is `O(n)` — a DFS down a degenerate linked-list-shaped graph, a
recursive tree traversal on a skewed tree, quicksort on sorted input — **you will
overflow**. Fixes:

- **Convert to iteration with an explicit `ArrayDeque` stack** (shown
  [below](#head-vs-tail-recursion-and-kotlins-tailrec)).
- Bound the depth by construction (balance, or recurse on the smaller half first).
- Run the recursion on a thread created with a bigger stack:
  `Thread(null, { solve() }, "big", 1L shl 26).apply { start(); join() }`.

```
// Java note: same StackOverflowError, same ~10^4 default depth.
// Python note: far worse — default recursion limit is 1000
//   (sys.setrecursionlimit raises it, but you can still crash the C stack).
//   Kotlin/JVM depth is much higher than Python's default, but still finite.
```

---

## Trust the recursion

**In one line** — Write a recursive function by **assuming the recursive call
already works** for a smaller input, then combining its result — don't try to
trace the whole tree in your head.

**🌍 Real-world analogy** — Delegation. A manager solving "sort these 100 files"
doesn't personally sort everything; they hand two stacks of 50 to two trusted
deputies (*assume they return them sorted*) and only do the **merge**. The
"recursive leap of faith" is trusting the deputies.

**🧠 Why it works** ⭐ — This is **induction** in disguise. A recursive function is
correct if:

1. **Base case** is correct (the smallest input, handled directly).
2. **Recursive case** is correct *given* that the recursive call is correct for a
   strictly smaller input (the *inductive hypothesis*).

If both hold, induction guarantees correctness for **all** inputs. So you never
need to unfold the recursion mentally — you only verify one level: *"if my
subproblem answers are right, do I combine them right?"*

```kotlin
// "Trust" that reverse(rest) reverses the shorter list; just prepend head at the end.
fun reverse(s: String): String {
    if (s.length <= 1) return s               // base case: correct by inspection
    return reverse(s.substring(1)) + s[0]     // trust reverse of the tail, then append head
}
```

Reading it: *base case* — a 0/1-char string is its own reverse. *Recursive case* —
if `reverse(s[1:])` correctly reverses the tail, appending the old first char to
the end yields the full reverse. One level of reasoning; induction does the rest.

**The three ingredients every correct recursion needs:**

| Ingredient | Question to ask | Failure if missing |
|------------|-----------------|--------------------|
| **Base case** | What's the smallest input I can answer directly? | infinite recursion → stack overflow |
| **Recursive case** | How do I build the answer from smaller answers? | wrong result |
| **Progress toward base** | Does each call get *strictly closer* to a base case? | infinite recursion |

⚠️ The most common recursion bug is a **missing or unreachable base case** — or a
recursive call that **doesn't shrink the input** (e.g. `reverse(s)` instead of
`reverse(s.substring(1))`), so it never makes progress.

---

## Proving termination

**In one line** — A recursion terminates if you choose a **problem-specific
measure** that strictly decreases in a **well-founded order** on every recursive
call. Most interview measures are non-negative integers, but a lexicographic tuple
such as `(remainingRows, remainingBudget)` can also work.

**🌍 Real-world analogy** — A countdown timer. As long as every step subtracts at
least one second and you can't go below zero, the alarm *must* eventually ring.

**🧠 Why it works** ⭐ — A well-founded order has no infinite descending chain.
Choose a *variant* `μ(state)` that matches the actual problem and prove every
recursive call makes `μ` smaller. For `μ ∈ ℕ`, this is the well-ordering
principle: it cannot decrease below zero forever. The base case must cover the
states where no further decrease is possible.

| Recursion | Decreasing measure `μ` | Why it hits base |
|-----------|------------------------|------------------|
| `factorial(n)` | `n` | `n → n−1`, stops at 0 |
| `reverse(s)` | `s.length` | drops by 1 each call |
| binary search | `hi − lo` | halves each call |
| merge sort | array length | halves each call |
| Fibonacci `fib(n)` | `n` | both calls use `< n` |
| Euclid `gcd(a,b)` | `b` | `b → a mod b < b` |

💡 If you **can't** name the problem's decreasing measure, your recursion may not
terminate. Different backtrackers use different measures: remaining positions for
permutations/N-Queens, remaining word characters for Word Search, or remaining
target for Combination Sum (which works only because candidates are positive).

---

## Recursion trees — reading complexity off them

**In one line** — Draw the tree of recursive calls; the total work is **(work per
node) × (number of nodes)**, and the node count is governed by the **branching
factor** raised to the **depth**.

**🌍 Real-world analogy** — A pyramid scheme or a family tree: each person recruits
`b` others, and after `d` generations the crowd is `b^d`. Recursion trees grow the
same way — which is why naive recursive Fibonacci explodes.

**🧠 Why it works** ⭐ — Two questions determine the complexity of any recursion:

1. **How many nodes** does the call tree have? For branching factor `b` and depth
   `d`, a full tree has `≈ b^d` leaves and `O(b^d)` nodes.
2. **How much work** happens at each node *excluding* the recursive calls?

Multiply them. Naive `fib(n)` branches into 2, depth `n`, O(1) per node →
**O(2ⁿ)**. Merge sort branches into 2, depth `log n`, but does **O(n)** merge work
per level across all nodes → **O(n log n)**.

```mermaid
flowchart TD
    F5["fib(5)"] --> F4["fib(4)"]
    F5 --> F3["fib(3)"]
    F4 --> F3b["fib(3)"]
    F4 --> F2["fib(2)"]
    F3 --> F2b["fib(2)"]
    F3 --> F1["fib(1)"]
    F3b --> F2c["fib(2)"]
    F3b --> F1b["fib(1)"]
```

*Look at the tree:* `fib(3)` is computed twice, `fib(2)` three times — the
**overlapping subproblems** that memoisation (→ DP) eliminates.

**The recursion-tree → recurrence → Master-theorem bridge.** A divide-and-conquer
recursion that splits into `a` subproblems of size `n/b` with `O(n^d)` combine work
obeys `T(n) = a·T(n/b) + O(n^d)`. The [Master
Theorem](03-complexity-analysis.md#method-2--the-master-theorem) reads the answer off
`(a, b, d)`:

| Compare | Result | Example |
|---------|--------|---------|
| `d > log_b a` | `O(n^d)` — combine dominates | — |
| `d = log_b a` | `O(n^d log n)` | merge sort `a=2,b=2,d=1` → `O(n log n)` |
| `d < log_b a` | `O(n^{log_b a})` — leaves dominate | Karatsuba `a=3,b=2,d=1` → `O(n^{1.585})` |

So: **draw the tree → write the recurrence → apply Master**. Full treatment in
[03 · Complexity Analysis](03-complexity-analysis.md#5-recursive-complexity-trees-and-the-master-theorem).

---

## Head vs tail recursion, and Kotlin's `tailrec`

**In one line** — A call is **tail recursive** when the recursive call is the
**very last thing** the function does (nothing waits on its result); Kotlin's
`tailrec` modifier then rewrites it into a **loop**, using O(1) stack.

**🌍 Real-world analogy** — Passing a baton in a relay vs. holding it and waiting.
In **tail** recursion you hand off the baton (all state) and walk away — no frame
needs to linger. In **head** recursion you must *wait* for the runner to come back
because you still have work (`+ s[0]`, `n * …`) to do with their result, so your
frame stays on the stack.

**🧠 Why it works** ⭐ — If the recursive call is in tail position, the current
frame has **nothing left to compute** after it returns. So instead of pushing a new
frame, the compiler can **reuse the current one** — overwrite the parameters and
jump back to the top. That's literally a `while` loop. This transformation
(*tail-call optimisation*) turns O(n) stack into O(1) stack.

```kotlin
import java.math.BigInteger

// Long is exact only through 20!; reject negative or overflowing inputs.
fun factHead(n: Int): Long {
    require(n in 0..20)
    return if (n <= 1) 1L else n.toLong() * factHead(n - 1)  // multiply waits after return
}

fun factTail(n: Int): Long {
    require(n in 0..20)
    tailrec fun loop(x: Int, acc: Long): Long =
        if (x <= 1) acc else loop(x - 1, acc * x)    // final operation → compiler loops it
    return loop(n, 1L)
}

// Use arbitrary precision when n may exceed 20.
fun factorialBig(n: Int): BigInteger {
    require(n >= 0)
    var result = BigInteger.ONE
    for (x in 2..n) result *= BigInteger.valueOf(x.toLong())
    return result
}
```

**⚠️ `tailrec`'s limits** — the modifier only works when the recursive call is
*genuinely* the last operation in the **same** function:

- ❌ Not the last op (`n * factHead(n-1)`) — the multiply is pending.
- ❌ **Mutual** recursion (`a` calls `b` calls `a`) — `tailrec` handles only
  self-calls.
- ❌ Inside a `try`/`catch` (the handler could run after).
- If `tailrec` can't optimise, Kotlin emits a **warning** and leaves normal
  (stack-consuming) recursion — so check for that warning.

**Converting recursion to iteration with an explicit stack** — the general escape
hatch when depth might overflow. Simulate the call stack yourself:

```kotlin
// Iterative DFS — replaces recursion with an ArrayDeque acting as the call stack.
fun dfsIterative(start: Int, adj: Array<MutableList<Int>>): List<Int> {
    val visited = BooleanArray(adj.size)
    val order = mutableListOf<Int>()
    val stack = ArrayDeque<Int>()
    stack.addLast(start)
    while (stack.isNotEmpty()) {
        val u = stack.removeLast()                  // pop = "return into" this frame
        if (visited[u]) continue
        visited[u] = true; order.add(u)
        for (v in adj[u].asReversed()) stack.addLast(v)   // push children (reversed for order)
    }
    return order
}
```

Any recursion converts this way: the explicit stack holds the state that frames
held implicitly. It costs heap memory instead of call-stack memory — which is the
point, because the heap is vastly larger than the ~10⁴-frame call stack.

---

## The universal backtracking template

**In one line** — Backtracking is a **DFS over a tree of partial solutions**: at
each node you **choose** an option, **explore** deeper, then **un-choose** (undo
the choice) to try the next option.

**🌍 Real-world analogy** — Exploring a maze with a ball of string. At each junction
you pick a corridor (**choose**), walk down it (**explore**); if it dead-ends you
walk back to the junction and *unwind the string* (**un-choose**) so the maze looks
untouched for your next attempt. The string is the recursion stack; unwinding is
the undo.

**🧠 Why it works** ⭐ — The set of all candidate solutions forms an implicit
**decision tree**: level `k` fixes the `k`-th choice. A DFS visits every
root-to-leaf path = every candidate. The **invariant** that makes it correct and
efficient:

> **On entering and on leaving a node, the shared mutable state (`current`, `used`,
> the board) is in exactly the same configuration.** Each choice is applied before
> recursing and *undone* immediately after, so sibling branches never see each
> other's mutations.

Maintaining that invariant is what "un-choose" buys you: it lets a **single**
mutable buffer stand in for the exponentially many partial solutions, instead of
copying state at every node.

```mermaid
flowchart TD
    Root["[] (nothing chosen)"] --> A["choose 1"]
    Root --> B["choose 2"]
    Root --> C["choose 3"]
    A --> A2["1,2"]
    A --> A3["1,3"]
    A2 --> A23["1,2,3"]
    B --> B3["2,3"]
    style Root fill:#eef
```

**🤔 In plain English**

| Template step | What it does | Concretely |
|---------------|--------------|------------|
| **choose** | apply one option to the state | `current.add(x)` / place a queen |
| **explore** | recurse to decide the *next* position | `backtrack(next)` |
| **un-choose** | undo the option (restore invariant) | `current.removeAt(last)` / lift the queen |
| **base case** | a complete solution (or dead end) | record a copy, or prune and return |

**The labelled Kotlin skeleton — memorise this shape:**

```kotlin
fun solve(input: X): List<Solution> {
    val results = mutableListOf<Solution>()
    val current = mutableListOf<Choice>()          // the partial solution (shared buffer)

    fun backtrack(state: State) {
        if (isComplete(state)) {                    // ── base case
            results.add(current.toList())           //    record a COPY (current keeps mutating)
            return
        }
        for (choice in choicesFor(state)) {         // ── the choice set (differs per problem)
            if (!isValid(choice, state)) continue   // ── PRUNING (the real skill)
            current.add(choice)                     // ── choose
            backtrack(advance(state, choice))       // ── explore
            current.removeAt(current.size - 1)      // ── un-choose (restore the invariant)
        }
    }

    backtrack(initialState(input))
    return results
}
```

💡 **The claim of this chapter:** subsets, permutations, combinations, N-Queens,
Sudoku, word search, palindrome partitioning, combination sum, generate
parentheses are **all this skeleton** — they differ only in (a) the **choice set**
`choicesFor`, (b) the **pruning rule** `isValid`, and (c) what counts as
**complete**. Learn the skeleton once; regenerate each problem by filling three
blanks.

---

## Shape 1: Subsets

**In one line** — For each element, make a binary choice: **include** it or
**exclude** it. `2ⁿ` subsets, one per leaf of a depth-`n` binary decision tree.

**🧠 Why it works** ⭐ — Each of the `n` elements is decided independently (in or
out), so the tree has `2ⁿ` leaves — exactly the number of subsets. The
`startIndex` parameter ensures every element is offered **once**, in order, so no
subset is generated twice.

```mermaid
flowchart TD
    R["{}"] --> A1["exclude 1"]
    R --> B1["include 1 -> {1}"]
    A1 --> A2["{}"]
    A1 --> B2["{2}"]
    B1 --> A3["{1}"]
    B1 --> B3["{1,2}"]
```

**Two idioms — the recursive include/exclude, and the bitmask enumeration:**

```kotlin
// (a) Backtracking: every node on the path IS a valid subset, so record at entry.
fun subsets(nums: IntArray): List<List<Int>> {
    val res = mutableListOf<List<Int>>()
    val cur = mutableListOf<Int>()
    fun backtrack(start: Int) {
        res.add(cur.toList())                       // record the current subset (a copy)
        for (i in start until nums.size) {          // choose the next element to include
            cur.add(nums[i])                        // choose
            backtrack(i + 1)                        // explore (i+1: never reuse earlier indices)
            cur.removeAt(cur.size - 1)              // un-choose
        }
    }
    backtrack(0)
    return res
}

// (b) Bitmask: subset i's j-th bit = "is nums[j] in this subset?"  No recursion.
fun subsetsBitmask(nums: IntArray): List<List<Int>> {
    val n = nums.size
    return (0 until (1 shl n)).map { mask ->
        (0 until n).filter { (mask shr it) and 1 == 1 }.map { nums[it] }
    }
}
```

**⏱️ Complexity** — **O(n · 2ⁿ)** time: `2ⁿ` subsets, each costing up to O(n) to
build/copy. **Space O(n)** for the recursion + `cur` (excluding the output).

**🎯 How to recognise it** — "all subsets / the power set", "all combinations of
choices", `2ⁿ` result count, "each element in or out".

### Subsets with duplicates

If `nums` may repeat, **sort** and skip a duplicate at the same tree level:

```kotlin
fun subsetsWithDup(nums: IntArray): List<List<Int>> {
    nums.sort()                                     // ← group equal values together
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    fun backtrack(start: Int) {
        res.add(cur.toList())
        for (i in start until nums.size) {
            if (i > start && nums[i] == nums[i - 1]) continue   // ← skip dup at THIS level
            cur.add(nums[i]); backtrack(i + 1); cur.removeAt(cur.size - 1)
        }
    }
    backtrack(0); return res
}
```

The condition `i > start && nums[i] == nums[i-1]` is the same duplicate rule
explained in full [below](#the-duplicate-rule-and-why-it-works).

---

## Shape 2: Permutations

**In one line** — Arrange **all** `n` elements in every order: at each position
pick an **unused** element. `n!` leaves.

**🧠 Why it works** ⭐ — Position 0 has `n` choices, position 1 has `n−1` (one is
used), … → `n!` orderings. A `used[]` boolean array enforces "each element appears
exactly once per permutation"; unmarking on un-choose restores the invariant.

```mermaid
flowchart TD
    R["[]"] --> A["1..."] --> A2["1,2"] --> A23["1,2,3"]
    A --> A3["1,3"] --> A32["1,3,2"]
    R --> B["2..."]
    R --> C["3..."]
```

**Two idioms — `used[]` array vs swap-in-place:**

```kotlin
// (a) used[] array — sort a copy so emitted distinct-value permutations are lexicographic.
fun permute(nums: IntArray): List<List<Int>> {
    val values = nums.sortedArray()
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    val used = BooleanArray(values.size)
    fun backtrack() {
        if (cur.size == values.size) { res.add(cur.toList()); return }  // base: full length
        for (i in values.indices) {
            if (used[i]) continue                    // skip already-placed elements
            used[i] = true; cur.add(values[i])       // choose
            backtrack()                              // explore
            cur.removeAt(cur.size - 1); used[i] = false  // un-choose
        }
    }
    backtrack(); return res
}

// (b) Swap-in-place — no used[] or cur; partition nums into [fixed prefix | rest].
fun permuteSwap(nums: IntArray): List<List<Int>> {
    val res = mutableListOf<List<Int>>()
    fun backtrack(k: Int) {                          // positions 0..k-1 are fixed
        if (k == nums.size) { res.add(nums.toList()); return }
        for (i in k until nums.size) {
            nums[k] = nums[i].also { nums[i] = nums[k] }   // choose: swap i into position k
            backtrack(k + 1)                               // explore
            nums[k] = nums[i].also { nums[i] = nums[k] }   // un-choose: swap back
        }
    }
    backtrack(0); return res
}
```

⚠️ **Why the swap version's output order differs.** The `used[]` version above
sorts `values` first and then scans left-to-right, so distinct-value permutations
are emitted in value-lexicographic order. Without that sort it would preserve only
the input's index order, not numeric lexicographic order. The swap version
disturbs the unfixed suffix, so its output order differs even if the input starts
sorted. Both produce the same set of `n!` permutations.

**⏱️ Complexity** — **O(n · n!)** time (`n!` permutations, O(n) to copy each),
**O(n)** extra space.

**🎯 How to recognise it** — "all orderings / arrangements", "all permutations",
`n!` result count, position matters.

### Permutations with duplicates (47)

Sort, and only let the **first unused copy** of a value start a branch at each
level:

```kotlin
fun permuteUnique(nums: IntArray): List<List<Int>> {
    nums.sort()
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    val used = BooleanArray(nums.size)
    fun backtrack() {
        if (cur.size == nums.size) { res.add(cur.toList()); return }
        for (i in nums.indices) {
            if (used[i]) continue
            if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue  // ← key dedup line
            used[i] = true; cur.add(nums[i]); backtrack()
            cur.removeAt(cur.size - 1); used[i] = false
        }
    }
    backtrack(); return res
}
```

The extra `!used[i-1]` says: *only use `nums[i]` if its identical predecessor is
already placed in this branch* — which forces equal values to be consumed
left-to-right and kills the mirror-image duplicates.

---

## Shape 3: Combinations and the duplicate rule

**In one line** — Choose `k` of `n` elements where **order doesn't matter**; a
`startIndex` that only ever moves forward prevents generating the same combination
in a different order.

**🧠 Why it works** ⭐ — By always recursing with `i + 1` (or `i` when reuse is
allowed) and never looking back, each combination is built in **one canonical
increasing order**, so `{1,3}` is generated but `{3,1}` never is. That single
"start index moves forward" rule is what separates *combinations* (`startIndex`)
from *permutations* (`used[]`, can look anywhere).

```kotlin
// Combinations of k from 1..n (LeetCode 77).
fun combine(n: Int, k: Int): List<List<Int>> {
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    fun backtrack(start: Int) {
        if (cur.size == k) { res.add(cur.toList()); return }
        // Pruning: stop if not enough numbers remain to reach size k.
        for (i in start..n - (k - cur.size) + 1) {
            cur.add(i); backtrack(i + 1); cur.removeAt(cur.size - 1)
        }
    }
    backtrack(1); return res
}
```

### The duplicate rule, and *why* it works

This is a **top-5 interview stumble**. The rule, for a **sorted** array:

> **`if (i > start && a[i] == a[i - 1]) continue`** — at a given recursion level,
> skip a value equal to the one you *just tried at this same level*.

**Why it works — the argument in full.** Consider the choices available at one
recursion node (one "level"), scanning `i` from `start`. Suppose `a = [1, 2, 2]`
and we're at `start = 1`, so the candidates for this position are `a[1]=2` and
`a[2]=2`:

```mermaid
flowchart TD
    L["level, start=1, candidates: a(1)=2, a(2)=2"]
    L -->|"i=1: pick a(1)=2"| S1["subtree explores (..,2) then recurses into a(2)"]
    L -->|"i=2: pick a(2)=2 (i>start, a(i)==a(i-1))"| S2["outputs already covered by first subtree -> SKIP"]
    style S2 fill:#fdd
```

- Picking `a[1]=2` opens a subtree that will, deeper down, still consider `a[2]`.
- Picking `a[2]=2` at the same level has a **smaller remaining suffix**
  (`a[3..]`). Every value sequence it can produce is therefore already produced
  by the `a[1]` branch, which chose the same value and still had access to
  `a[2..]`. The later-equal subtree is **contained in** the first subtree; it is
  not structurally identical because the first branch can additionally form
  results such as `[2,2]`.

Skipping second-and-later equal sibling choices removes only already-covered
outputs. The `i > start` guard skips them at this level while still allowing equal
values at deeper levels.

**Two subtleties that trip people up:**

- ✅ The check is `i > **start**`, **not** `i > 0`. Using `i > 0` would wrongly skip
  a legitimate `2` that appears deeper in the tree after a `2` was chosen at a
  *shallower* level (e.g. the combination `{2, 2}` itself). `start` scopes the skip
  to "this level only".
- ✅ It requires a **sorted** array so equal values are adjacent — otherwise `a[i]
  == a[i-1]` won't catch them.

This exact pattern deduplicates **Subsets II (90)**, **Combination Sum II (40)**,
and **Permutations II (47)** (with the `!used[i-1]` twist). Master it once.

---

## Counting the cost: nodes vs leaves

**In one line** — Backtracking complexity = **(number of nodes explored) × (work
per node)**; whether "leaves" or "internal nodes" dominate depends on the shape.

**🧠 Why it works** ⭐ — The recursion tree's **leaves** are the complete solutions;
its **internal nodes** are partial ones. Total time sums work over *all* nodes, but
for a full `b`-ary tree of depth `d`, the leaf level alone has `b^d` nodes — as many
as **all** other levels combined — so leaf work usually dominates the asymptotics.

| Problem | # nodes / leaves | Work per leaf | Total |
|---------|------------------|---------------|-------|
| [Subsets](https://leetcode.com/problems/subsets/) | `2ⁿ` subsets | O(n) to copy | **O(n · 2ⁿ)** |
| [Permutations](https://leetcode.com/problems/permutations/) | `n!` permutations | O(n) to copy | **O(n · n!)** |
| **Combinations** `C(n,k)` | `C(n,k)` | O(k) to copy | O(k · C(n,k)) |
| [N-Queens](https://leetcode.com/problems/n-queens/) | ≤ `n!` (pruned far below) | O(n²) to materialise one board | search + O(S·n²) output for `S` boards |
| [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | `Cₙ` (Catalan) ≈ `4ⁿ/n^1.5` | O(n) | O(n · Cₙ) |

⚠️ **Why "O(n · 2ⁿ)" for subsets includes a factor of `n`.** There are `2ⁿ`
subsets, but *emitting* each one costs O(n) to **copy** the buffer into the result
list (`cur.toList()`). If you only *counted* subsets you'd say O(2ⁿ); because you
**materialise** them, it's O(n · 2ⁿ). Same reasoning gives permutations O(n · n!):
`n!` outputs, O(n) to copy each. **Always fold the copy cost into the bound.**

💡 The output itself is exponential, so these bounds are *optimal* — you can't
enumerate `2ⁿ` subsets in less than `Ω(2ⁿ)` time. When an interviewer asks to
"make it faster", they mean **prune** (visit fewer nodes) or **stop enumerating**
(count/DP instead of list).

---

## Pruning: the real skill

**In one line** — The template is the easy part; **pruning** (cutting branches that
*cannot* lead to a valid or optimal solution) is what turns an exponential blow-up
into something that finishes — and what interviewers actually grade.

**🌍 Real-world analogy** — A chess player doesn't examine every legal move to the
end of the game; they discard hopeless lines ("that hangs my queen") instantly and
spend their thinking on the promising few. Pruning is that discarding.

**🧠 Why it works** ⭐ — A prune is any test, applied **before** recursing, that
proves the entire subtree is worthless. Because subtrees are exponential, killing
one near the **root** removes a huge fraction of the search. Correctness condition:
**a prune must never discard a branch that could contain a valid/optimal answer** —
it must be a *sound* rejection.

**The five pruning tools, in order of how often they matter:**

| Prune type | Idea | Example |
|-----------|------|---------|
| **Feasibility** | reject a partial that already violates a constraint | N-Queens: this column/diagonal is attacked → skip |
| **Bound** | reject if even the best-case completion can't beat the current best | branch-and-bound; combination sum: running sum already `> target` |
| **Duplicate / symmetry** | don't explore mirror-image branches | the `i > start && a[i]==a[i-1]` rule; N-Queens first-row halving |
| **Ordering heuristic** | try the **most-constrained** choice first to fail fast | Sudoku: fill the cell with the fewest candidates next (MRV) |
| **Precomputation** | precheck feasibility cheaply before recursing | palindrome partition: DP table of `isPalindrome[i][j]` |

**Feasibility pruning example — combination sum, stop when the sum overshoots:**

```kotlin
fun combinationSum(candidates: IntArray, target: Int): List<List<Int>> {
    candidates.sort()                               // enables the early break below
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    fun backtrack(start: Int, remain: Int) {
        if (remain == 0) { res.add(cur.toList()); return }
        for (i in start until candidates.size) {
            if (candidates[i] > remain) break       // ← sorted: all later are bigger too → prune whole tail
            cur.add(candidates[i])
            backtrack(i, remain - candidates[i])     // i (not i+1): unlimited reuse allowed
            cur.removeAt(cur.size - 1)
        }
    }
    backtrack(0, target); return res
}
```

The single line `if (candidates[i] > remain) break` — valid only because the array
is **sorted** — discards every remaining (larger) candidate at once. That's the
difference between "times out" and "accepted".

**Most-constrained-variable (MRV) heuristic** — when you get to pick *which*
decision to make next (not just which value), pick the one with the **fewest legal
options**. In Sudoku, filling the cell with only 1–2 candidates first prunes the
tree dramatically versus scanning left-to-right. Failing fast high in the tree beats
failing slowly at the leaves.

---

## Backtracking + memo = top-down DP

**In one line** — When a backtracker's **subproblems repeat** (the same *state*
reached by different choice orders), caching the result of each state converts
exponential backtracking into polynomial **top-down dynamic programming**.

**🌍 Real-world analogy** — A researcher who writes each proven lemma in a notebook.
The first time they need "lemma X" they prove it; every later time they just look it
up. Memoisation is the notebook; DP is the discipline of always checking it first.

**🧠 Why it works** ⭐ — Plain backtracking re-solves identical subproblems (recall
`fib(3)` appearing repeatedly in the [recursion tree](#recursion-trees--reading-complexity-off-them)).
If the answer to a subproblem depends **only on its state** — not on *how* you got
there (the *path*) — then it's the same answer every time, so you can compute it
**once** and store it. The number of distinct states bounds the work: exponential
paths collapse to polynomial **states**.

> **The test for "can I memoise this backtracker?":** does the future of the search
> depend only on a small **state signature** (indices, counts, a bitmask) and *not*
> on the exact sequence of past choices? If yes → memoise on that signature → DP.

```mermaid
flowchart LR
    A["Backtracking<br/>(explore every path)"] -->|"states repeat?"| B{"Answer depends<br/>only on state?"}
    B -->|Yes| C["Add a cache keyed on state<br/>= TOP-DOWN DP"]
    B -->|No| D["Stay backtracking<br/>(need every path, e.g. list all solutions)"]
```

**Example — Word Break: exponential recursion → memoised DP.**

```kotlin
// Naive backtracking: try every split point → exponential, re-solves suffixes.
// Memoised: the answer for "can suffix starting at i be segmented?" depends ONLY on i.
fun wordBreak(s: String, wordDict: List<String>): Boolean {
    val words = wordDict.toHashSet()
    val memo = HashMap<Int, Boolean>()              // state = start index i
    fun canBreak(i: Int): Boolean {
        if (i == s.length) return true              // consumed everything
        memo[i]?.let { return it }                  // ← notebook lookup
        for (end in i + 1..s.length) {
            if (s.substring(i, end) in words && canBreak(end)) {
                memo[i] = true; return true
            }
        }
        memo[i] = false; return false
    }
    return canBreak(0)
}
```

Without `memo`, suffixes are re-segmented exponentially; with it, each of the
`n+1` start indices is solved once and O(n²) cut positions are tested. On modern
Kotlin/JVM, `substring(i, end)` copies characters, so this exact code is
**O(n³)** worst case; using a Trie, range hashing, or precomputed word matches can
make the transition work O(n²). **This is the doorway to
[17 · Dynamic Programming](17-dynamic-programming.md)** — most top-down DP is
*exactly* "a backtracker plus a cache". When you spot repeated states, reach for
the cache.

⚠️ Memoisation usually cannot remove the output-size cost when the job is to
**list all solutions**: an exponential number of subsets, permutations, or boards
still has to be emitted. It can still help cache feasibility, counts, dead states,
or reusable suffix structure when the state is path-independent. Aggregates
(count, boolean, min/max) benefit most because many histories can collapse to one
cached value.

---

## Recursion without backtracking: divide & conquer

Not every recursion is a backtracking search. **Divide & conquer** splits a
problem into independent subproblems, solves each recursively, and **combines** —
no "un-choose", because the branches don't share mutable state.

**🧠 Why it works** ⭐ — Correctness is again induction (trust the sub-solves);
efficiency comes from the [recursion-tree/Master-theorem](#recursion-trees--reading-complexity-off-them)
analysis of `T(n) = a·T(n/b) + combine`.

```kotlin
// Merge sort — split in half, sort each half (trust), merge. T(n)=2T(n/2)+O(n)=O(n log n).
fun mergeSort(a: IntArray): IntArray {
    if (a.size <= 1) return a
    val mid = a.size / 2
    val left = mergeSort(a.copyOfRange(0, mid))
    val right = mergeSort(a.copyOfRange(mid, a.size))
    val out = IntArray(a.size); var i = 0; var j = 0; var k = 0
    while (i < left.size && j < right.size)
        out[k++] = if (left[i] <= right[j]) left[i++] else right[j++]   // stable: <=
    while (i < left.size) out[k++] = left[i++]
    while (j < right.size) out[k++] = right[j++]
    return out
}

// Quickselect — find the k-th smallest in average O(n); recurse into ONE side only.
fun quickselect(a: IntArray, k: Int): Int {          // k is 0-based
    var lo = 0; var hi = a.size - 1
    while (lo < hi) {
        val p = partition(a, lo, hi)
        when {
            p == k -> return a[k]
            p < k  -> lo = p + 1                      // ← recurse (iteratively) into one half only
            else   -> hi = p - 1
        }
    }
    return a[lo]
}
private fun partition(a: IntArray, lo: Int, hi: Int): Int {
    val pivot = a[hi]; var i = lo
    for (j in lo until hi) if (a[j] < pivot) { a[i] = a[j].also { a[j] = a[i] }; i++ }
    a[i] = a[hi].also { a[hi] = a[i] }; return i
}
```

**Other divide & conquer classics:**

- **Different Ways to Add Parentheses (241)** — split the expression at each
  operator, recursively evaluate both sides, combine all left×right results.
- **Beautiful Array (932)** — build size-`n` from the odds-mapped and evens-mapped
  halves of size `⌈n/2⌉` and `⌊n/2⌋`; a divide-and-conquer *construction*.
- **Tree recursion** — most binary-tree problems (height, diameter, path sums) are
  divide & conquer on `left` and `right` subtrees; see
  [11 · Trees & BST](11-trees-and-bst.md).

💡 **Backtracking vs divide & conquer, in one line:** backtracking explores
*overlapping* choices over **shared** mutable state and must **undo**; divide &
conquer splits into **independent** subproblems over **separate** data and just
**combines**. Same recursion skeleton, opposite relationship between the branches.

### Beginner checkpoints for the remaining recursion tricks

| Trick | Compact sample → output | State / invariant | Tempting wrong alternative |
|---|---|---|---|
| **Trust the recursive call** | `reverse("abc")` → `"cba"` | current frame handles `'a'`; trust `reverse("bc") == "cb"`, then append `'a'` | tracing the entire call tree at once hides the one-level induction argument |
| **Termination measure** | `factorial(3)` → `6` | measure `n` changes `3→2→1`; base handles `n≤1` | calling with the same `n`, or moving away from the base, causes infinite recursion |
| **Tail recursion** | `factTail(5)` visits `(5,1)→(4,5)→(3,20)→…` → `120` | accumulator contains the completed work; recursive call is the final operation | `n * fact(n-1)` is not tail-recursive because multiplication waits after return |
| **Bitmask subsets** | `[a,b]` with masks `00,01,10,11` → `[],[a],[b],[a,b]` | bit `j` says whether item `j` is included | using `1 shl n` when `n` exceeds the integer bit width overflows; enumeration is legal only when exponential output is feasible |
| **Swap permutations** | `[1,2]` → `[1,2]`, `[2,1]` | positions before `k` are fixed; suffix remains available | forgetting the swap-back corrupts sibling branches |
| **Same-level duplicate skip** | `[1,2,2]` → six distinct subsets | skip equal `a[i]` only when `i > start`; deeper reuse stays legal | `i > 0` globally skips the second `2` and can lose `[2,2]`; unsorted input hides duplicates |
| **Feasibility pruning** | candidates `[2,3,7]`, target `7` → `[2,2,3]`, `[7]` | `remain` never increases; sorted candidates allow `candidate > remain` to prune the entire tail | `break` is unsound on unsorted data, and positivity is required for overshoot logic |
| **Memoised recursion** | `"leetcode"` with `{leet,code}` → `true` | state `i` means “can suffix starting at `i` be segmented?”; cache each `i` once | caching only part of the true state—for example omitting remaining budget—merges different subproblems and gives wrong answers |
| **Divide and conquer** | merge-sort `[3,1,2]` → `[1,2,3]` | recursively sorted halves are independent; merge combines them | shared mutable choices that need undo are backtracking, not divide and conquer |

---

## 📋 Problem set — recursion & backtracking

Ordered easy → hard. ⭐ = must-do. Real LeetCode numbers; title-only where I'm
unsure.

### 🧩 Worked: 1. Subsets II (90) ⭐

🔗 **[LeetCode 90 · Subsets II](https://leetcode.com/problems/subsets-ii/)** — *Medium*

**Medium.** The cleanest home for the duplicate rule you'll reuse everywhere.

**Restate.** Given an integer array that **may contain duplicates**, return all
**distinct** subsets (the power set without repeats).

**Expected result / sample I/O.** `[1,2,2]` →
`[[],[1],[1,2],[1,2,2],[2],[2,2]]` (result order may vary).

**Constraint clues & legality.** "All subsets" implies exponential output;
"distinct" plus duplicate values requires canonical generation. Sorting is the
precondition for comparing adjacent equal values, and skipping is legal only
among siblings (`i > start`), not across recursion depths. Target:
**O(n·2ⁿ)** including result copies.

**The trigger** — "all subsets" → subsets template; "may contain duplicates" +
"distinct" → **sort + skip-duplicate-at-level** rule.

**Brute force** — generate all `2ⁿ` subsets, dedup with a `HashSet` of sorted
lists. Works, but the hashing/sorting of every subset is wasteful — **O(n·2ⁿ)** plus
set overhead.

**Key insight** — Sort, then at each recursion level skip a value equal to the one
just tried (`i > start && nums[i] == nums[i-1]`), which never emits a duplicate
subtree.

**Alternatives.** Include/exclude recursion plus a `HashSet` succeeds but pays
hash/copy overhead. Bitmask enumeration is natural for distinct values but still
needs canonicalisation or deduplication here. Global "skip every equal value" is
wrong because `[2,2]` must remain legal at different depths.

```kotlin
fun subsetsWithDup(nums: IntArray): List<List<Int>> {
    nums.sort()
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    fun backtrack(start: Int) {
        res.add(cur.toList())
        for (i in start until nums.size) {
            if (i > start && nums[i] == nums[i - 1]) continue   // skip dup at this level
            cur.add(nums[i]); backtrack(i + 1); cur.removeAt(cur.size - 1)
        }
    }
    backtrack(0); return res
}
```

**Dry run** — `nums=[1,2,2]` (already sorted):

| Call (start) | cur recorded | loop i | action |
|--------------|--------------|--------|--------|
| bt(0) | `[]` | 0 → add 1 | bt(1) |
| bt(1) | `[1]` | 1 → add 2 | bt(2) |
| bt(2) | `[1,2]` | 2 → add 2 | bt(3) |
| bt(3) | `[1,2,2]` | — | return |
| back in bt(1) | | 2 → `i>start && nums[2]==nums[1]` → **skip** | |
| bt(0) | | 1 → add 2 | bt(2') |
| bt(2') | `[2]` | 2 → add 2 | → `[2,2]` |
| bt(0) | | 2 → `i>start && dup` → **skip** | |

Result: `[], [1], [1,2], [1,2,2], [2], [2,2]` — 6 distinct subsets, no repeats. ✔

**Complexity** — **O(n · 2ⁿ)** time, **O(n)** space. **Why:** the first equal value
at each level has the broadest remaining suffix; every output of a later-equal
sibling branch is already contained in that first branch's outputs.

**Correctness proof idea.** Every emitted path uses increasing indices, so it is a
valid subset. Sorting groups equal choices; at one level, the first copy generates
the complete subtree for that value, so skipped sibling copies would only
duplicate it. Keeping equal values at deeper levels preserves subsets with
multiple copies.

**Variants** — *Subsets* (78, no dups); *Combination Sum II* (40, same rule + a
target); *Permutations II* (47, dup rule with `!used[i-1]`).

### 🧩 Worked: 2. Permutations (46) ⭐

🔗 **[LeetCode 46 · Permutations](https://leetcode.com/problems/permutations/)** — *Medium*

**Medium.** The permutation skeleton every "all orderings" question reduces to.

**Restate.** Return every ordering of a list of **distinct** integers.

**Expected result / sample I/O.** `[1,2,3]` → the six orderings
`[1,2,3]`, `[1,3,2]`, `[2,1,3]`, `[2,3,1]`, `[3,1,2]`, `[3,2,1]`.

**Constraint clues & legality.** "Every ordering" makes Ω(n!) work unavoidable.
Distinct values mean index-level `used[]` is sufficient; with duplicates it would
emit repeats unless the array were sorted and equal sibling choices constrained.
Target: **O(n·n!)** including copies.

**The trigger** — "all arrangements/orderings", order matters, `n!` outputs.

**Brute force** — there's no cheaper way to *list* `n!` permutations; the
backtracking IS the intended solution (the question is whether you write it
cleanly).

**Key insight** — At each position pick any **unused** element; a `used[]` array
enforces "each element once".

**Alternatives.** In-place swapping also succeeds and uses O(n) stack space; Heap's
algorithm iteratively generates permutations. `nextPermutation` is preferable
only when the question asks for the next or k-th ordering, not the complete set.

```kotlin
fun permute(nums: IntArray): List<List<Int>> {
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    val used = BooleanArray(nums.size)
    fun backtrack() {
        if (cur.size == nums.size) { res.add(cur.toList()); return }
        for (i in nums.indices) {
            if (used[i]) continue
            used[i] = true; cur.add(nums[i])
            backtrack()
            cur.removeAt(cur.size - 1); used[i] = false
        }
    }
    backtrack(); return res
}
```

**Choice/undo dry run** — first two leaves:

| Depth | choice | `cur` after choose | `used` | return / undo |
|---:|---|---|---|---|
| 0 | index 0 (`1`) | `[1]` | `100` | later clear index 0 |
| 1 | index 1 (`2`) | `[1,2]` | `110` | later clear index 1 |
| 2 | index 2 (`3`) | `[1,2,3]` | `111` | record copy; remove `3` |
| 1 | index 2 (`3`) | `[1,3]` | `101` | branch after undoing `2` |
| 2 | index 1 (`2`) | `[1,3,2]` | `111` | record copy; unwind to root |

The root then chooses `2` and `3`, producing the other four leaves. Sibling
branches see clean state because every `used[i]=true` and `cur.add` is undone. ✔

**Complexity** — **O(n · n!)** time, **O(n)** space. **Why:** `n · (n−1) ⋯ 1 = n!`
leaves, O(n) to copy each.

**Correctness proof idea.** At depth `d`, the loop tries every item not already in
the length-`d` prefix. Thus every leaf contains each input exactly once. Any
permutation has a unique sequence of index choices, so all are generated and none
twice.

**Variants** — *Permutations II* (47, duplicates); *Next Permutation* (31, the O(n)
in-place successor — not backtracking); *Permutation Sequence* (60, the k-th one
directly via factorial number system, no enumeration).

### 🧩 Worked: 3. Combination Sum (39) ⭐

🔗 **[LeetCode 39 · Combination Sum](https://leetcode.com/problems/combination-sum/)** — *Medium*

**Medium.** Teaches **unlimited reuse** (`i`, not `i+1`) and feasibility pruning.

**Restate.** From an array of **distinct** positive integers, list all
combinations that sum to `target`; each number may be used **unlimited** times.

**Expected result / sample I/O.** `candidates=[2,3,6,7]`, `target=7` →
`[[2,2,3],[7]]`.

**Constraint clues & legality.** Positivity guarantees recursion decreases
`remain` and terminates; sorted positive candidates make `candidate > remain`
sound for pruning. Unlimited reuse means recurse with `i`, while increasing
indices prevent order-duplicate outputs such as both `[2,2,3]` and `[3,2,2]`.

**The trigger** — "combinations that sum to target", "reuse allowed" → combinations
template with `backtrack(i, …)` (stay on `i`) + prune when the running sum exceeds
target.

**Brute force** — try every multiset up to `target/min` copies of each → wildly
exponential without pruning.

**Key insight** — Sort; recurse with the **same index `i`** to allow reuse; `break`
the loop when `candidates[i] > remain` (all later candidates are larger).

**Alternatives.** A count-only version should use coin-change DP. DFS that restarts
the loop at zero generates order duplicates; using `i+1` fails because it forbids
reuse. With zero or negative candidates, this recursion is not legal without an
additional usage bound because `remain` need not decrease.

```kotlin
fun combinationSum(candidates: IntArray, target: Int): List<List<Int>> {
    candidates.sort()
    val res = mutableListOf<List<Int>>(); val cur = mutableListOf<Int>()
    fun backtrack(start: Int, remain: Int) {
        if (remain == 0) { res.add(cur.toList()); return }
        for (i in start until candidates.size) {
            if (candidates[i] > remain) break        // prune the whole tail (sorted)
            cur.add(candidates[i])
            backtrack(i, remain - candidates[i])      // i: reuse candidates[i] again
            cur.removeAt(cur.size - 1)
        }
    }
    backtrack(0, target); return res
}
```

**Dry run** — `candidates=[2,3,6,7]`, `target=7`:

| Path | remain | outcome |
|------|--------|---------|
| 2 → 2 → 2 → (2>1 break) | 1 | dead |
| 2 → 2 → 3 | 0 | ✔ `[2,2,3]` |
| 2 → 3 → (3>2 break) | 2 | dead |
| 3 → … | | no exact hit |
| 7 | 0 | ✔ `[7]` |

Result: `[[2,2,3],[7]]`. ✔

**Complexity** — with `D = target / minCandidate`, a coarse upper bound is
**O(n^D)** search nodes; actual work is output-sensitive and usually much smaller
after sorting/pruning. Recursion space is **O(D)** (plus primitive-sort stack).
Every recorded leaf is a distinct multiset summing to `target`; the sorted
`break` removes hopeless tails.

**Correctness proof idea.** Every recursive path is nondecreasing by candidate
index and therefore represents one multiset exactly once. Staying at `i`
enumerates every allowed multiplicity; advancing the loop eventually tries every
larger next value. `remain == 0` is exactly validity, and positivity makes the
overshoot prune sound.

**Variants** — *Combination Sum II* (40, each used once + dup rule); *Combination
Sum III* (216, exactly `k` numbers from 1–9); *Coin Change II* (518, **count** ways
→ DP, since we only need the aggregate).

### 🧩 Worked: 4. Generate Parentheses (22) ⭐

🔗 **[LeetCode 22 · Generate Parentheses](https://leetcode.com/problems/generate-parentheses/)** — *Medium*

**Medium.** Beautiful example of building validity into the **choice set** so you
never generate an invalid candidate.

**Restate.** Generate all well-formed strings of `n` pairs of parentheses.

**Expected result / sample I/O.** `n=2` → `["(())","()()"]`.

**Constraint clues & legality.** "All valid strings" means output size is the
Catalan number, so exponential generation is expected. A prefix can be completed
iff it never has more closes than opens and never uses more than `n` opens; these
are legality conditions, not post-processing checks.

**The trigger** — "all valid combinations of brackets", Catalan-number output.

**Brute force** — generate all `2^{2n}` strings of `(`/`)`, keep the balanced ones.
**O(2^{2n} · n)** — wasteful; most are invalid.

**Key insight — the counting invariant.** Track how many `(` and `)` you've placed.
A prefix is extendable to a valid string iff:

> **`open ≤ n`** (don't exceed `n` opens) **and** **`close ≤ open`** (never close
> more than you've opened).

Only ever make choices that keep the invariant true, so **every** leaf is valid — no
post-filtering.

**Alternatives.** Generate-all-and-filter succeeds but explores `2^(2n)` leaves.
DP can count the strings without listing them, and a Catalan formula can compute
the count, but neither produces the requested strings.

```kotlin
fun generateParenthesis(n: Int): List<String> {
    val res = mutableListOf<String>(); val sb = StringBuilder()
    fun backtrack(open: Int, close: Int) {
        if (sb.length == 2 * n) { res.add(sb.toString()); return }
        if (open < n) {                              // can we open another?
            sb.append('('); backtrack(open + 1, close); sb.deleteAt(sb.length - 1)
        }
        if (close < open) {                          // can we close one? (invariant)
            sb.append(')'); backtrack(open, close + 1); sb.deleteAt(sb.length - 1)
        }
    }
    backtrack(0, 0); return res
}
```

**Choice/pruning dry run** — `n=2`:

| Prefix | `(open,close)` | legal next choices | pruned choice / reason |
|---|---|---|---|
| `""` | `(0,0)` | `(` | `)` would make `close > open` |
| `"("` | `(1,0)` | `(` or `)` | — |
| `"(("` | `(2,0)` | `)` | `(` would exceed `n` |
| `"(()"` | `(2,1)` | `)` | no opens remain |
| `"(())"` | `(2,2)` | record | complete |
| `"()"` | `(1,1)` | `(` | `)` would make `close > open` |
| `"()()"` | `(2,2)` | record | complete |

**Complexity** — **O(n · Cₙ)** where `Cₙ` is the n-th Catalan number ≈ `4ⁿ/(n^1.5 √π)`;
space O(n). **Why:** the invariant guarantees every explored leaf is a distinct
valid string, so no work is wasted on invalid candidates.

**Correctness proof idea.** The two guards maintain the balanced-prefix invariant,
so no generated prefix is invalid and every length-`2n` leaf is balanced. Any
well-formed string also obeys both guards at every prefix, so following its
characters traces an unpruned root-to-leaf path.

**Variants** — *Valid Parentheses* (20, just validate — a stack); *Remove Invalid
Parentheses* (301, BFS/backtracking to the minimum removals); *Different Ways to Add
Parentheses* (241, divide & conquer).

### 🧩 Worked: 5. Word Search (79) ⭐

🔗 **[LeetCode 79 · Word Search](https://leetcode.com/problems/word-search/)** — *Medium*

**Medium.** Grid backtracking with **in-place marking** as the undo.

**Restate.** Does `word` exist in a character grid via a path of **orthogonally
adjacent** cells, each used at most once?

**Expected result / sample I/O.** `board=[[A,B],[C,D]]`, `word="ABD"` → **`true`**;
`word="ABA"` → **`false`** because the `A` cell cannot be reused.

**Constraint clues & legality.** The path may start anywhere, movement is
four-directional, and "at most once" makes visited state path-local. In-place
marking is legal only if the character is restored on every return path. Target:
roughly **O(RC·4^L)** worst case with O(L) stack.

**The trigger** — "path in a grid", "adjacent cells", "can't reuse a cell" → DFS
backtracking with visited-marking that you **undo** on the way out.

**Brute force** — it *is* backtracking; the naive version without early mismatch
pruning just explores more.

**Key insight** — DFS from every cell matching `word[0]`; mark the current cell
(e.g. overwrite with `#`) before recursing and **restore** it after, so other paths
can reuse it. Prune the instant a character mismatches.

**Alternatives.** A per-start `visited` matrix succeeds but costs clearing or
allocation overhead. Plain graph DFS with one global visited set fails because a
cell forbidden on one candidate path must remain available to a sibling path.
For many words, repeated searches fail to share prefix work; a Trie + DFS succeeds.

```kotlin
fun exist(board: Array<CharArray>, word: String): Boolean {
    val R = board.size; val C = board[0].size
    fun dfs(r: Int, c: Int, k: Int): Boolean {
        if (k == word.length) return true                       // matched all chars
        if (r !in 0 until R || c !in 0 until C || board[r][c] != word[k]) return false
        val tmp = board[r][c]; board[r][c] = '#'                // choose: mark visited
        val found = dfs(r+1,c,k+1) || dfs(r-1,c,k+1) ||
                    dfs(r,c+1,k+1) || dfs(r,c-1,k+1)            // explore 4 directions
        board[r][c] = tmp                                       // un-choose: restore
        return found
    }
    for (r in 0 until R) for (c in 0 until C) if (dfs(r, c, 0)) return true
    return false
}
```

**State/restore dry run** — grid `[[A,B],[C,D]]`, `word="ABD"`:

| Call | expected char | board mutation | next decision | unwind |
|---|---|---|---|---|
| `dfs(0,0,0)` | `A` | `A→#` | right to `(0,1)` | restore `A` |
| `dfs(0,1,1)` | `B` | `B→#` | down to `(1,1)` | restore `B` |
| `dfs(1,1,2)` | `D` | `D→#` | recurse with `k=3` | restore `D` |
| `k == word.length` | — | — | return `true` | each caller restores before returning |

**Complexity** — **O(R·C·4^L)** time (`L = word.length`; four directions per step),
**O(L)** recursion space. **Why:** in-place marking makes the visited-set free and
the restore preserves the invariant for sibling starts.

**Correctness proof idea.** A DFS state `(r,c,k)` represents exactly paths whose
chosen cells spell `word[0 until k]` without reuse. It tries every legal next
neighbour and rejects all illegal ones. Reaching `k=L` proves a valid path;
exhausting all starts proves none exists.

**Variants** — *Word Search II* (212, many words at once → **Trie**-prune shared
prefixes so you scan the grid once; see
[20 · Advanced Data Structures](20-advanced-data-structures.md#-trie-prefix-tree)).
If `D` is the total number of dictionary characters and `L` the maximum word
length, the worst-case bound is **O(D + R·C·4·3^(L−1))**: O(D) builds the Trie,
then grid DFS explores matching prefixes. *Number of Islands* (200) is a
flood-fill with no undo because you consume land.

### 🧩 Worked: 6. N-Queens (51) ⭐

🔗 **[LeetCode 51 · N-Queens](https://leetcode.com/problems/n-queens/)** — *Hard*

**Hard.** The classic constraint-satisfaction backtracker; the diagonal-index trick
makes validity O(1).

**Restate.** Place `n` queens on an `n×n` board so none attack another (no shared
row, column, or diagonal); return all solutions.

**Expected result / sample I/O.** `n=4` → **2 boards**, represented by column
vectors `[1,3,0,2]` and `[2,0,3,1]` (then rendered as strings).

**Constraint clues & legality.** Exactly one queen per row can be built into the
recursion level, leaving only column and diagonal conflicts to test. O(1)
boolean-set checks are essential; every set bit must be cleared after recursion.
The output itself may be exponential.

**The trigger** — "place N non-attacking …", "no two share a row/column/diagonal" →
row-by-row backtracking with O(1) conflict sets.

**Brute force** — try all `C(n², n)` placements and check each → astronomically
slow. Placing one queen per row cuts it to `≤ n!`; pruning cuts far below that.

**Key insight — the diagonal-index trick.** Process one **row per recursion level**
(guarantees no row conflict). Track attacked **columns**, and both diagonals via
arithmetic identities:

- **Anti-diagonal (`/`):** all cells on it share **`r + c`** (range `0 … 2n−2`).
- **Main diagonal (`\`):** all cells share **`r − c`**, shifted to **`r − c + n − 1`**
  to make it a non-negative index (range `0 … 2n−2`).

So a placement `(r, c)` is legal iff `col[c]`, `diag1[r+c]`, `diag2[r-c+n-1]` are
all free — O(1) per check.

**Alternatives.** Checking the whole board after each placement succeeds but adds
O(n) per candidate. Permuting columns and filtering diagonals enumerates all `n!`
placements with little early pruning. Bitmasks preserve the same search and proof
while reducing constants.

```kotlin
fun solveNQueens(n: Int): List<List<String>> {
    val res = mutableListOf<List<String>>()
    val cols = BooleanArray(n)
    val diag1 = BooleanArray(2 * n - 1)              // r + c
    val diag2 = BooleanArray(2 * n - 1)              // r - c + n - 1
    val pos = IntArray(n)                            // pos[r] = chosen column in row r
    fun backtrack(r: Int) {
        if (r == n) {                                // all rows placed → build the board
            res.add((0 until n).map { row ->
                CharArray(n) { if (it == pos[row]) 'Q' else '.' }.concatToString()
            })
            return
        }
        for (c in 0 until n) {
            val d1 = r + c; val d2 = r - c + n - 1
            if (cols[c] || diag1[d1] || diag2[d2]) continue   // feasibility prune
            cols[c] = true; diag1[d1] = true; diag2[d2] = true; pos[r] = c   // choose
            backtrack(r + 1)                                                 // explore
            cols[c] = false; diag1[d1] = false; diag2[d2] = false            // un-choose
        }
    }
    backtrack(0); return res
}
```

**Pruning/undo dry run** — selected branches for `n=4`:

| Row | attempted column | state / conflict | decision |
|---:|---:|---|---|
| 0 | 0 | all sets free | choose `(0,0)` |
| 1 | 0,1 | column / diagonal attacked | prune both |
| 1 | 2 | free | choose `(1,2)` |
| 2 | 0..3 | each conflicts with a used column/diagonal | dead end; undo `(1,2)`, then `(0,0)` |
| 0 | 1 | free after undo | choose |
| 1,2,3 | `3,0,2` | each legal in turn | record `[1,3,0,2]` |
| root siblings | continue | mirror branch survives | record `[2,0,3,1]` |

**Complexity** — conventionally **O(n!)** search in the worst case, far less after
pruning, plus **O(S·n²)** to materialise `S` returned boards (`n` strings of length
`n` each). Auxiliary search space is **O(n)** excluding output. One-queen-per-row
removes row conflicts structurally; the three boolean arrays reject
column/diagonal conflicts in O(1).

**Correctness proof idea.** Each level chooses exactly one queen for one row.
Conflict arrays admit exactly placements that attack no earlier queen, so every
leaf is valid. Conversely, every valid board has one legal column choice at each
row; the loop eventually follows that unique column vector, so no solution is
missed or duplicated.

**The bitmask version** (constant-factor faster, common follow-up): represent
`cols`, `diag1`, `diag2` as **integers**; the free columns in a row are
`free = (cols or diag1 or diag2).inv() and fullMask`; iterate set bits with
`p = free and (-free)` (lowest set bit), recurse with
`(cols or p, (diag1 or p) shl 1, (diag2 or p) shr 1)`. See
[18 · Bit Manipulation](18-bit-manipulation.md#the-essential-idioms).

**Variants** — *N-Queens II* (52, just **count** solutions → drop board
construction, ideal for the bitmask form); *Sudoku Solver* (37, same
constraint-propagation idea with 27 conflict sets).

### The rest — trigger → insight table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| 78 | [Subsets](https://leetcode.com/problems/subsets/) ⭐ | Med | power set | include/exclude, or bitmask enumeration | O(n·2ⁿ) |
| 77 | [Combinations](https://leetcode.com/problems/combinations/) ⭐ | Med | choose k of n | start-index forward only; prune when too few remain | O(k·C(n,k)) |
| 17 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) ⭐ | Med | digit→letters mapping | backtrack over each digit's letter set | O(4ⁿ·n) |
| 40 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | Med | sum, each used once, dups | `i+1` + `i>start && a[i]==a[i-1]` skip | exp |
| 216 | [Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) | Med | k numbers 1–9 sum to n | combinations of fixed size + sum prune | O(C(9,k)) |
| 47 | [Permutations II](https://leetcode.com/problems/permutations-ii/) | Med | orderings with dups | sort + `!used[i-1]` skip | O(n·n!) |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) ⭐ | Med | split into palindromes | backtrack cut points; **precompute `isPal[i][j]` DP** to O(1)-check | O(n·2ⁿ) |
| 93 | [Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) | Med | insert 3 dots, 4 valid octets | backtrack 4 segments, each 1–3 digits, 0–255, no leading zero | O(1) (≤ 3⁴) |
| 22 | (covered above) | — | — | — | — |
| 79 | (covered above) | — | — | — | — |
| 37 | [Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) ⭐ | Hard | fill 9×9 under constraints | backtrack empty cells; row/col/box sets; MRV pruning helps | exp, pruned |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ | Hard | many words in a grid | **Trie** of words + grid DFS; prune when no Trie child | O(D + R·C·4·3^{L−1}), `D` = dictionary chars |
| 282 | [Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) | Hard | insert +,−,× to reach target | backtrack operator slots; **carry the last operand** to undo × precedence | O(4ⁿ) |
| 842 | [Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) | Med | split digits into Fibonacci-like | backtrack first two numbers; rest forced by `a+b`; overflow guard | O(n²) |
| 473 | [Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) | Med | partition into 4 equal sides | backtrack sticks into 4 buckets; **sort desc + skip empty-bucket symmetry + skip dup bucket** | O(4ⁿ) |
| 698 | [Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) ⭐ | Hard | k equal-sum subsets | fill one bucket at a time; sort desc; `used` bitmask + memo; prune | O(n·2ⁿ): each mask tries up to n next items |
| 241 | [Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) | Med | all evaluations | **divide & conquer** at each operator; combine left×right | Catalan |
| 932 | [Beautiful Array](https://leetcode.com/problems/beautiful-array/) | Med | construct index-constrained array | D&C: interleave odd-mapped and even-mapped halves | O(n log n) |
| 51/52 | (covered above) | — | — | — | — |

⚠️ **The `473`/`698` pruning set is the crucial teaching point:** sort sticks
**descending** (place big ones first — they constrain hardest), **skip a bucket that
equals a previous bucket's current sum** (symmetry — the buckets are
interchangeable), and **abandon** the moment a stick overflows a side. Without these
three prunes it times out; with them it's fast. This is the same
*most-constrained-first + symmetry-breaking* toolkit from
[pruning](#pruning-the-real-skill).

---

## 📚 References & further reading

**Deep dives**
- [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) — base/recursive cases and the call-stack model.
- [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) — the prune-on-partial-solution search skeleton.
- [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) — §5 "Complete search" for permutation/subset generation (free PDF).

**Visualise it**
- [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) — see the branching factor and depth of a recursive call.

**Practice**
- [NeetCode · Backtracking](https://neetcode.io/practice) — subsets, permutations, combination-sum and word-search.
- [CSES · Introductory Problems](https://cses.fi/problemset/) — generate permutations and grid paths by recursion.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [14 · Graphs — Advanced](14-graphs-advanced.md) | [README](README.md) | [16 · Greedy Algorithms](16-greedy.md) |
