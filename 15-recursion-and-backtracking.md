# 15 · Recursion & Backtracking

> Backtracking is the pattern interviewers reach for when they want to see whether
> you can **structure a search** rather than memorise an algorithm. Subsets,
> permutations, N-Queens, Sudoku, word search, generate-parentheses — they are all
> **one template** (`choose → explore → un-choose`: apply a choice, recurse, then
> undo it) with a different choice set and a different pruning rule. This chapter
> builds the recursion mental model from the call stack up, derives the three
> canonical shapes so you can regenerate them under pressure, and turns *pruning*
> — cutting a branch that cannot lead to a valid answer — into a checklist.

> 🧠 **Reframe:** Backtracking is not ten different combinatorial algorithms — it is a single depth-first walk over an implicit decision tree where a **shared mutable buffer** stands in for exponentially many partial solutions, kept clean for sibling branches by one ironclad rule: **undo every mutation on the way out**.

**Where this fits:** Builds on stack frames ([ch.09](09-stacks-and-queues.md)), tree recursion ([ch.11](11-trees-and-bst.md)), and DFS ([ch.13](13-graphs-fundamentals.md)). When choices can be committed greedily without ever backtracking, see [ch.16 · Greedy Algorithms](16-greedy.md); when different choice paths reach the *same* future state, adding a cache turns backtracking directly into [ch.17 · Dynamic Programming](17-dynamic-programming.md).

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
[Problem set](#-problem-set--recursion--backtracking) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Question-decoding card

Backtracking questions become much easier when you first name the **choice made at
one recursion level** and decide whether the output needs every path or only an
aggregate.

**Answer shape → first candidate**

| Choice / state model | Expected answer | First candidate | Target complexity |
|---|---|---|---|
| Include/skip each item | all subsets, a count, or existence | subset backtracking / bitmask | O(n·2ⁿ) to list |
| Fill positions using unused items | all permutations/orderings | permutation backtracking | O(n·n!) to list |
| Choose a forward sequence from index `start` | combinations, partitions, target sums | combination backtracking | output-sensitive exponential |
| Assign values under local constraints | one/all board placements or paths | constraint backtracking | exponential, aggressively pruned |
| Same state reached by different histories | boolean/count/min/max | top-down DP | O(number of states × transitions) |
| Split into independent smaller inputs and combine | one computed value/structure | divide and conquer | often O(n log n) |

**Guarantees, constraints, legality**

| Choice / state model | Guarantees to extract | Constraint signals | Legality preconditions |
|---|---|---|---|
| Include/skip each item | duplicates? order relevant? each item once? | `n` around the low 20s when enumerating; output may be 2ⁿ | listing all subsets has an Ω(2ⁿ) output bound; sort before same-level duplicate skipping |
| Fill positions using unused items | values distinct or repeated; all positions required | very small `n`; output may be n! | `used[valueIndex]` must represent indices; duplicate skip needs sorted input and `!used[valueIndex - 1]` |
| Choose a forward sequence from index `start` | reuse allowed? fixed length? positives? sorted? | target small enough for bounded depth; exponential output | staying on `candidateIndex` permits reuse; `candidateIndex + 1` forbids it; overshoot pruning needs non-negative candidates |
| Assign values under local constraints | what conflicts? can cells/items be reused? | small board but huge raw search | every mutation must be undone for sibling branches; prune only on a sound impossibility test |
| Same state reached by different histories | future depends only on a compact state signature | large enough that repeated recursion times out | memoisation is legal only when the future answer is path-independent |
| Split into independent smaller inputs and combine | subproblems do not share mutable choices | balanced splits; recursion depth log n | combine step must reconstruct the parent answer from child answers |

> **Decode in this order:** answer shape → one-level choice → mutable state →
> legality/prune → repeated-state test → complexity.

## Do not confuse recursion, backtracking, and DP

**Recursion is a control-flow tool.** Backtracking and top-down **dynamic
programming (DP)** (see [17 · Dynamic Programming](17-dynamic-programming.md))
are two different ways to use it.

| Technique | Undo / revisit | Typical output | Correctness lens | Example |
|---|---|---|---|---|
| **Plain recursion / divide & conquer** | no shared choice to undo; subproblems independent | one value/structure | induction: solve smaller, combine | merge sort, tree height |
| **Backtracking** | **yes** undo; equivalent states may recur via different paths | all solutions, or search until one works | exhaustive tree + sound pruning | permutations, N-Queens |
| **Top-down DP** | no undo; repeated states collapsed by memo | count, boolean, min/max | recurrence over complete state | word break, coin change |

```mermaid
flowchart TD
    stateQuestion["At a state<br/>What must the answer contain?"] --> pathDecision{"List distinct solution paths?"}
    pathDecision -->|Yes| backtrackingStep["Backtracking<br/>state = partial solution + legality sets"]
    backtrackingStep --> chooseStep["choose option<br/>mutate state"]
    chooseStep --> feasibleDecision{"feasible / promising?"}
    feasibleDecision -->|No| undoStep["undo option<br/>prune subtree"]
    feasibleDecision -->|Yes| recurseStep["recurse to next state"]
    recurseStep --> undoStep
    pathDecision -->|No| repeatDecision{"Can different histories reach<br/>the same future state key?"}
    repeatDecision -->|Yes| memoisationStep["Top-down dynamic programming<br/>cache answer(state key)"]
    repeatDecision -->|No| divideConquerStep["Plain recursion / divide-and-conquer<br/>solve smaller independent inputs"]
```

**Fast decision rule.** If the prompt says "return **all** arrangements," expect
backtracking and an exponential output bound. If it asks only "is it possible?",
"how many?", or "what is the minimum?", immediately test whether `(index, budget,
mask, …)` repeats; if it does, cache it and call the result DP.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) ·
> [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [17 · Dynamic Programming](17-dynamic-programming.md)

---

## The call stack and JVM stack depth

**In one line** — Every function call pushes a **stack frame** (its parameters,
locals, and return address); a recursive call just pushes *another* frame of the
same function, and each `return` pops one.

> 🌍 **Real-world analogy.** Russian nesting dolls, or a stack of sticky notes. To
work on a sub-task you write a new note and slap it on top; you can only ever act
on the **top** note; when it's done you peel it off and the note beneath resumes
exactly where it paused. The pile of notes *is* the call stack.

**🧠 Why it works** ⭐ — The call stack is what makes recursion *possible*: each
invocation gets its **own private copy** of the parameters and locals, so the
"same" function running at depth 5 doesn't clobber the variables of the same
function at depth 4.

When a call returns, its frame is discarded and control resumes in the caller's
frame with the caller's values intact. This automatic save/restore of state is
precisely what a manual iterative solution has to re-implement with an
**explicit stack**.

```mermaid
sequenceDiagram
    participant mainCall as main
    participant factorialThree as factorial(3)
    participant factorialTwo as factorial(2)
    participant factorialOne as factorial(1)
    mainCall->>factorialThree: call factorial(3)
    factorialThree->>factorialTwo: call factorial(2)
    factorialTwo->>factorialOne: call factorial(1)
    factorialOne-->>factorialTwo: return 1
    factorialTwo-->>factorialThree: return 2*1 = 2
    factorialThree-->>mainCall: return 3*2 = 6
```

**🤔 In plain English**

| Term | Meaning |
|------|---------|
| stack frame | one function call's private scratch space (args + locals) |
| push | a call starts → a frame is added on top |
| pop | a `return` → the top frame is removed, caller resumes |
| stack depth | how many frames are stacked *right now* (max = recursion depth) |
| stack overflow | too many frames → the JVM throws `StackOverflowError` (call stack exhausted) |

**⚠️ JVM stack depth is a real, hard constraint (~10⁴ frames).** The default JVM
thread stack (`-Xss`, typically ~512 KB–1 MB) holds only on the order of **10,000
nested frames** before `StackOverflowError`.

If a problem has `n = 10⁵` and your recursion depth is `O(n)` — a **depth-first
search (DFS)** (see [13 · Graphs](13-graphs-fundamentals.md#depth-first-search-dfs))
down a degenerate linked-list-shaped graph, a recursive tree traversal on a
skewed tree, quicksort on sorted input — **you will overflow**.
Fixes:

- **Convert to iteration with an explicit `ArrayDeque` stack** (shown
  [below](#head-vs-tail-recursion-and-kotlins-tailrec)).
- Bound the depth by construction (balance, or recurse on the smaller half first).
- Run the recursion on a thread created with a bigger stack:
  `Thread(null, { solve() }, "big", 1L shl 26).apply { start(); join() }`.

```text
// Java note: same StackOverflowError, same ~10^4 default depth.
// Python note: far worse — default recursion limit is 1000
//   (sys.setrecursionlimit raises it, but you can still crash the C stack).
//   Kotlin/JVM depth is much higher than Python's default, but still finite.
```

> 🏭 **Where this is actually used.** Mainstream language runtimes implement nested
calls with a call stack, though some use heap-allocated frames or continuations
instead. Compilers and servers rewrite O(n)-depth recursion to an
explicit heap stack to avoid overflow.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) ·
> [Python Tutor](https://pythontutor.com/) ·
> [Kotlin · ArrayDeque](https://kotlinlang.org/api/latest/jvm/stdlib/)

---

## Trust the recursion

**In one line** — Write a recursive function by **assuming the recursive call
already works** for a smaller input, then combining its result — don't try to
trace the whole tree in your head.

> 🌍 **Real-world analogy.** Splitting a pile of laundry into two baskets. You do
not fold every shirt yourself: you hand each basket to a helper, *trust they
return it folded*, and only stack the two folded piles together. The recursive
leap of faith is trusting the helpers.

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
fun reverse(text: String): String {
    if (text.length <= 1) return text               // base case: correct by inspection
    return reverse(text.substring(1)) + text[0]     // trust reverse of the tail, then append head
}
```

Reading it: *base case* — a 0/1-char string is its own reverse. *Recursive case* —
if `reverse(text.substring(1))` correctly reverses the tail, appending the old first char to
the end yields the full reverse. One level of reasoning; induction does the rest.

**The three ingredients every correct recursion needs:**

| Ingredient | Question to ask | Failure if missing |
|------------|-----------------|--------------------|
| **Base case** | What's the smallest input I can answer directly? | infinite recursion → stack overflow |
| **Recursive case** | How do I build the answer from smaller answers? | wrong result |
| **Progress toward base** | Does each call get *strictly closer* to a base case? | infinite recursion |

⚠️ The most common recursion bug is a **missing or unreachable base case** — or a
recursive call that **doesn't shrink the input** (e.g. `reverse(text)` instead of
`reverse(text.substring(1))`), so it never makes progress.

> 🏭 **Where this is actually used.** Recursive directory walks, compiler AST
folds, and merge sort in external/LSM trees are written as one-level combine
after trust — not a mental trace of the whole tree.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf)

---

## Proving termination

**In one line** — A recursion terminates if you choose a **problem-specific
measure** that strictly decreases in a **well-founded order** on every recursive
call. Most interview measures are non-negative integers, but a lexicographic
tuple (compared left-to-right, like dictionary order) such as
`(remainingRows, remainingBudget)` can also work.

> 🌍 **Real-world analogy.** A countdown timer. As long as every step subtracts at
least one second and you can't go below zero, the alarm *must* eventually ring.

**🧠 Why it works** ⭐ — A well-founded order has no infinite descending chain.
Choose a *variant* `μ(state)` that matches the actual problem and prove every
recursive call makes `μ` smaller. For `μ ∈ ℕ`, this is the well-ordering
principle: it cannot decrease below zero forever. The base case must cover the
states where no further decrease is possible.

| Recursion | Decreasing measure `μ` | Why it hits base |
|-----------|------------------------|------------------|
| `factorial(n)` | `n` | `n → n−1`, stops at 0 |
| `reverse(text)` | `text.length` | drops by 1 each call |
| binary search | `high − low` | halves each call |
| merge sort | array length | halves each call |
| Fibonacci `fib(n)` | `n` | both calls use `< n` |
| Euclid `gcd(a,b)` | `b` | `b → a mod b < b` |

💡 If you **can't** name the problem's decreasing measure, your recursion may not
terminate. Different backtrackers use different measures: remaining positions for
permutations/N-Queens, remaining word characters for Word Search, or remaining
target for Combination Sum (which works only because candidates are positive).

> 🏭 **Where this is actually used.** The Kotlin compiler only checks syntactic
tail position for `tailrec`, not termination — proving that the arguments strictly
approach the base case is still your job; retry budgets and protocol timeouts are
the same finite countdown in production systems.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29)

---

## Recursion trees — reading complexity off them

**In one line** — Draw the tree of recursive calls; the total work is **(work per
node) × (number of nodes)**, and the node count is governed by the **branching
factor** (how many recursive calls each node makes) raised to the **depth**.

> 🌍 **Real-world analogy.** A family tree: each person has `b` children, so after
`d` generations there are about `b^d` descendants. Recursion trees grow the same
way — which is why naive Fibonacci explodes, and why you can read the cost off
the drawing.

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
**overlapping subproblems** that memoisation (caching a state's answer the first
time you compute it — the doorway to DP) eliminates.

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

> 🏭 **Where this is actually used.** This is how you cost a recursive algorithm
before writing it — the same tree argument behind merge-sort and naive-Fibonacci
bounds.

> 📖 **Go deeper:** [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) ·
> [Master Theorem](03-complexity-analysis.md#method-2--the-master-theorem) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf)

---

## Head vs tail recursion, and Kotlin's `tailrec`

**In one line** — A call is **tail recursive** when the recursive call is the
**very last thing** the function does (nothing waits on its result). Kotlin's
`tailrec` keyword is a request to the compiler: rewrite that self-call into a
**loop** so the function uses O(1) stack instead of one frame per step.

> 🌍 **Real-world analogy.** Passing a baton in a relay vs. holding it and waiting.
In **tail** recursion you hand off the baton (all state) and walk away — no frame
needs to linger. In **head** recursion you must *wait* for the runner to come back
because you still have work (`+ text[0]`, `inputNumber * …`) to do with their result, so your
frame stays on the stack.

**🧠 Why it works** ⭐ — If the recursive call is in tail position, the current
frame has **nothing left to compute** after it returns. So instead of pushing a new
frame, the compiler can **reuse the current one** — overwrite the parameters and
jump back to the top. That's literally a `while` loop. This transformation
(*tail-call optimisation*) turns O(n) stack into O(1) stack.

```kotlin
import java.math.BigInteger

// Long is exact only through 20!; reject negative or overflowing inputs.
fun factorialHeadRecursive(inputNumber: Int): Long {
    require(inputNumber in 0..20)
    return if (inputNumber <= 1) 1L else inputNumber.toLong() * factorialHeadRecursive(inputNumber - 1)  // multiply waits after return
}

fun factorialTailRecursive(inputNumber: Int): Long {
    require(inputNumber in 0..20)
    tailrec fun loop(currentNumber: Int, accumulator: Long): Long =
        if (currentNumber <= 1) accumulator else loop(currentNumber - 1, accumulator * currentNumber)    // final operation → compiler loops it
    return loop(inputNumber, 1L)
}

// Use arbitrary precision when the input may exceed 20.
fun factorialBigInteger(inputNumber: Int): BigInteger {
    require(inputNumber >= 0)
    var result = BigInteger.ONE
    for (factor in 2..inputNumber) result *= BigInteger.valueOf(factor.toLong())
    return result
}
```

**⚠️ `tailrec`'s limits** — the modifier only works when the recursive call is
*genuinely* the last operation in the **same** function:

- ❌ Not the last op (`inputNumber * factorialHeadRecursive(inputNumber - 1)`) — the multiply is pending.
- ❌ **Mutual** recursion (`firstFunction` calls `secondFunction` calls `firstFunction`) — `tailrec` handles only
  self-calls.
- ❌ Inside a `try`/`catch` (the handler could run after).
- If `tailrec` can't optimise, Kotlin emits a **warning** and leaves normal
  (stack-consuming) recursion — so check for that warning.

**Converting recursion to iteration with an explicit stack** — the general escape
hatch when depth might overflow. Simulate the call stack yourself:

```kotlin
// Iterative DFS — replaces recursion with an ArrayDeque acting as the call stack.
fun depthFirstSearchIterative(startNode: Int, adjacency: Array<MutableList<Int>>): List<Int> {
    require(startNode in adjacency.indices)
    val visited = BooleanArray(adjacency.size)
    val order = mutableListOf<Int>()
    val stack = ArrayDeque<Int>()
    stack.addLast(startNode)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()               // pop = "return into" this frame
        if (visited[node]) continue
        visited[node] = true; order.add(node)
        for (neighbour in adjacency[node].asReversed()) stack.addLast(neighbour)  // push children
    }
    return order
}
```

Any recursion converts this way: the explicit stack holds the state that frames
held implicitly. It costs heap memory instead of call-stack memory — which is the
point, because the heap is vastly larger than the ~10⁴-frame call stack.

> 🏭 **Where this is actually used.** Kotlin `tailrec` keeps a deep loop on O(1)
stack. Maze search, constraint search, and garbage-collector marking that would
overflow are rewritten as an explicit heap stack (DFS).

> 📖 **Go deeper:** [Kotlin documentation](https://kotlinlang.org/docs/home.html) ·
> [Kotlin · ArrayDeque](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [13 · Graphs · DFS](13-graphs-fundamentals.md#depth-first-search-dfs)

> 🔗 **From linear calls to branching choices:** A single recursive chain (`factorial`, `reverse`) only ever has one path forward. When each step instead faces **multiple candidate choices** and may need to undo a dead-end decision, plain recursion upgrades into **the universal backtracking template**.

---

## The universal backtracking template

**In one line** — Backtracking is a **DFS over a tree of partial solutions**: at
each node you **choose** an option, **explore** deeper, then **un-choose** (undo
the choice) to try the next option.

> 🌍 **Real-world analogy.** Exploring a maze with a ball of string. At each junction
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
    Root["empty (nothing chosen)"] --> chooseOne["choose 1"]
    Root --> chooseTwo["choose 2"]
    Root --> chooseThree["choose 3"]
    chooseOne --> oneTwo["1,2"]
    chooseOne --> oneThree["1,3"]
    oneTwo --> oneTwoThree["1,2,3"]
    chooseTwo --> twoThree["2,3"]
    style Root fill:#eef
```

**🤔 In plain English**

| Template step | What it does | Concretely |
|---------------|--------------|------------|
| **choose** | apply one option to the state | `current.add(choice)` / place a queen |
| **explore** | recurse to decide the *next* position | `backtrack(next)` |
| **un-choose** | undo the option (restore invariant) | `current.removeAt(last)` / lift the queen |
| **base case** | a complete solution (or dead end) | record a copy, or prune and return |

**The labelled Kotlin skeleton — memorise this shape.** It is a sketch, not a
compilable function: `X`, `State`, `Choice`, `Solution`, `isComplete`,
`choicesFor`, `isValid`, `advance`, and `initialState` are filled in per problem
(see the three shapes below).

```kotlin
// Sketch — placeholders, not declared types/helpers. Fill them per problem.
// fun solve(input: X): List<Solution> {
//     val results = mutableListOf<Solution>()
//     val current = mutableListOf<Choice>()       // partial solution (shared buffer)
//
//     fun backtrack(state: State) {
//         if (isComplete(state)) {                 // ── base case
//             results.add(current.toList())        //    record a COPY
//             return
//         }
//         for (choice in choicesFor(state)) {      // ── the choice set
//             if (!isValid(choice, state)) continue  // ── PRUNING
//             current.add(choice)                  // ── choose
//             backtrack(advance(state, choice))    // ── explore
//             current.removeAt(current.size - 1)   // ── un-choose
//         }
//     }
//
//     backtrack(initialState(input))
//     return results
// }
```

💡 **The claim of this chapter:** subsets, permutations, combinations, N-Queens,
Sudoku, word search, palindrome partitioning, combination sum, generate
parentheses are **all this skeleton** — they differ only in (a) the **choice set**
`choicesFor`, (b) the **pruning rule** `isValid`, and (c) what counts as
**complete**.

Learn the skeleton once; regenerate each problem by filling three blanks.

> 🏭 **Where this is actually used.** Constraint solvers, Sudoku and other puzzle
engines, and test-case / configuration generators all search this way.

> 📖 **Go deeper:** [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Shape 1: Subsets

**In one line** — For each element, make a binary choice: **include** it or
**exclude** it. `2ⁿ` subsets, one per leaf of a depth-`n` binary decision tree.

> 🌍 **Real-world analogy.** Packing a suitcase. For each item on the bed you either
put it in the case or leave it. After n items you have one packing; trying every
in/out choice is every possible packing. The suitcase is `current`; writing the list
down before you try the next item is recording a subset.

**🧠 Why it works** ⭐ — Each of the `n` elements is decided independently (in or
out), so the tree has `2ⁿ` leaves — exactly the number of subsets. The
`start` parameter ensures every element is offered **once**, in order, so no
subset is generated twice.

```mermaid
flowchart TD
    emptyRoot["{}"] --> excludeOne["exclude 1"]
    emptyRoot --> includeOne["include 1 -> {1}"]
    excludeOne --> excludeOneExcludeTwo["{}"]
    excludeOne --> excludeOneIncludeTwo["{2}"]
    includeOne --> includeOneExcludeTwo["{1}"]
    includeOne --> includeOneIncludeTwo["{1,2}"]
```

The diagram shows the binary include/exclude decision tree (subsets at the leaves); the
for-loop implementation below collapses that tree so every visited node records one
completed subset.

**Two idioms — the recursive include/exclude, and the bitmask enumeration:**

```kotlin
// (a) Backtracking: every node on the path IS a valid subset, so record at entry.
fun subsets(numbers: IntArray): List<List<Int>> {
    val result = mutableListOf<List<Int>>()
    val current = mutableListOf<Int>()                  // partial subset (shared buffer)
    fun backtrack(start: Int) {
        result.add(current.toList())                    // record the current subset (a copy)
        for (index in start until numbers.size) {       // choose the next element to include
            current.add(numbers[index])                 // choose
            backtrack(index + 1)                        // explore (index + 1: never reuse earlier indices)
            current.removeAt(current.size - 1)          // un-choose
        }
    }
    backtrack(0)
    return result
}

// (b) Bitmask: subsetMask's bitIndex-th bit = "is numbers[bitIndex] in this subset?"  No recursion.
fun subsetsBitmask(numbers: IntArray): List<List<Int>> {
    val itemCount = numbers.size
    return (0 until (1 shl itemCount)).map { subsetMask ->
        (0 until itemCount)
            .filter { bitIndex -> (subsetMask shr bitIndex) and 1 == 1 }
            .map { bitIndex -> numbers[bitIndex] }
    }
}
```

**Dry run** on `numbers = [1, 2]` (backtracking version — every node records `current`):

```text
backtrack(start=0)  current=[]
  record []                            → result = [[]]
  index=0: choose numbers[0]=1  current=[1]
    backtrack(start=1)  current=[1]
      record [1]                       → result = [[], [1]]
      index=1: choose numbers[1]=2  current=[1,2]
        backtrack(start=2)  current=[1,2]
          record [1,2]                 → result = [[], [1], [1,2]]
          loop empty (start == numbers.size)
        un-choose 2  current=[1]
    un-choose 1  current=[]
  index=1: choose numbers[1]=2  current=[2]
    backtrack(start=2)  current=[2]
      record [2]                       → result = [[], [1], [1,2], [2]]
      loop empty
    un-choose 2  current=[]

return [[], [1], [1,2], [2]]  ✓
```

**⏱️ Complexity** — **O(n · 2ⁿ)** time: `2ⁿ` subsets, each costing up to O(n) to
build/copy. **Space O(n)** for the recursion + `current` (excluding the output).

**🎯 How to recognise it** — "all subsets / the power set", "all combinations of
choices", `2ⁿ` result count, "each element in or out".

### Subsets with duplicates

If `numbers` may repeat, **sort** and skip a duplicate at the same tree level:

```kotlin
fun subsetsWithDup(numbers: IntArray): List<List<Int>> {
    numbers.sort()                                     // ← group equal values together
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(start: Int) {
        result.add(current.toList())
        for (index in start until numbers.size) {
            if (index > start && numbers[index] == numbers[index - 1]) continue   // ← skip duplicate at THIS level
            current.add(numbers[index])                    // choose
            backtrack(index + 1)                           // explore
            current.removeAt(current.size - 1)             // un-choose
        }
    }
    backtrack(0); return result
}
```

The condition `index > start && numbers[index] == numbers[index - 1]` is the same duplicate rule
explained in full [below](#the-duplicate-rule-and-why-it-works).

> 🏭 **Where this is actually used.** Test-case generators enumerate optional
feature flags this way; bitmask permissions are the same include/exclude choice.

> 📖 **Go deeper:** [78 · Subsets](https://leetcode.com/problems/subsets/) ·
> [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Shape 2: Permutations

**In one line** — Arrange **all** `n` elements in every order: at each position
pick an **unused** element. `n!` leaves.

> 🌍 **Real-world analogy.** Lining people up for a photo. The first slot can be
anyone still waiting; the next slot anyone without a name-tag, and so on. The
name-tag is `used[]`; taking it off when they step out of line is un-choose, so
the next arrangement starts from a clean lineup.

**🧠 Why it works** ⭐ — Position 0 has `n` choices, position 1 has `n−1` (one is
used), … → `n!` orderings. A `used[]` boolean array enforces "each element appears
exactly once per permutation"; unmarking on un-choose restores the invariant.

```mermaid
flowchart TD
    emptyRoot["empty"] --> startsWithOne["1..."] --> oneTwo["1,2"] --> oneTwoThree["1,2,3"]
    startsWithOne --> oneThree["1,3"] --> oneThreeTwo["1,3,2"]
    emptyRoot --> startsWithTwo["2..."]
    emptyRoot --> startsWithThree["3..."]
```

**Two idioms — `used[]` array vs swap-in-place:**

```kotlin
// (a) used[] array — sort a copy so emitted distinct-value permutations are lexicographic.
fun permute(numbers: IntArray): List<List<Int>> {
    val values = numbers.sortedArray()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    val used = BooleanArray(values.size)
    fun backtrack() {
        if (current.size == values.size) { result.add(current.toList()); return }  // base: full length
        for (valueIndex in values.indices) {
            if (used[valueIndex]) continue                         // skip already-placed elements
            used[valueIndex] = true; current.add(values[valueIndex])  // choose
            backtrack()                                            // explore
            current.removeAt(current.size - 1); used[valueIndex] = false  // un-choose
        }
    }
    backtrack(); return result
}

// (b) Swap-in-place — no used[] or current; partition numbers into [fixed prefix | rest].
fun permuteSwap(numbers: IntArray): List<List<Int>> {
    val result = mutableListOf<List<Int>>()
    fun backtrack(fixedCount: Int) {                          // positions 0..fixedCount-1 are fixed
        if (fixedCount == numbers.size) { result.add(numbers.toList()); return }
        for (swapIndex in fixedCount until numbers.size) {
            numbers[fixedCount] = numbers[swapIndex].also { numbers[swapIndex] = numbers[fixedCount] }   // choose: swap swapIndex into position fixedCount
            backtrack(fixedCount + 1)                               // explore
            numbers[fixedCount] = numbers[swapIndex].also { numbers[swapIndex] = numbers[fixedCount] }   // un-choose: swap back
        }
    }
    backtrack(0); return result
}
```

**Dry run** on `numbers = [1, 2]` (`values = [1, 2]`, `used[]` version):

```text
backtrack()  current=[]  used=[false, false]
  valueIndex=0: choose  used[0]=true  current=[1]
    backtrack()  current=[1]  used=[true, false]
      valueIndex=0 used → skip
      valueIndex=1: choose  used[1]=true  current=[1,2]
        backtrack()  current.size == 2 → record [1,2]
        un-choose  current=[1]  used[1]=false
    un-choose  current=[]  used[0]=false
  valueIndex=1: choose  used[1]=true  current=[2]
    backtrack()  current=[2]  used=[false, true]
      valueIndex=0: choose  used[0]=true  current=[2,1]
        backtrack()  record [2,1]
        un-choose  current=[2]  used[0]=false
      valueIndex=1 used → skip
    un-choose  current=[]  used[1]=false

return [[1, 2], [2, 1]]  ✓
```

⚠️ **Why the swap version's output order differs.** The `used[]` version above
sorts `values` first and then scans left-to-right, so distinct-value permutations
are emitted in value-lexicographic order. Without that sort it would preserve only
the input's index order, not numeric lexicographic order.

The swap version disturbs the unfixed suffix, so its output order differs even if
the input starts sorted. Both produce the same set of `n!` permutations.

**⏱️ Complexity** — **O(n · n!)** time (`n!` permutations, O(n) to copy each),
**O(n)** extra space.

**🎯 How to recognise it** — "all orderings / arrangements", "all permutations",
`n!` result count, position matters.

### Permutations with duplicates (47)

Sort, and only let the **first unused copy** of a value start a branch at each
level:

```kotlin
fun permuteUnique(numbers: IntArray): List<List<Int>> {
    numbers.sort()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    val used = BooleanArray(numbers.size)
    fun backtrack() {
        if (current.size == numbers.size) { result.add(current.toList()); return }
        for (valueIndex in numbers.indices) {
            if (used[valueIndex]) continue
            if (valueIndex > 0 && numbers[valueIndex] == numbers[valueIndex - 1] && !used[valueIndex - 1]) continue  // ← key dedup line
            used[valueIndex] = true; current.add(numbers[valueIndex])     // choose
            backtrack()                                                   // explore
            current.removeAt(current.size - 1); used[valueIndex] = false  // un-choose
        }
    }
    backtrack(); return result
}
```

The extra `!used[valueIndex - 1]` says: *only use `numbers[valueIndex]` if its identical predecessor is
already placed in this branch* — which forces equal values to be consumed
left-to-right and kills the mirror-image duplicates.

> 🏭 **Where this is actually used.** Puzzle engines and configuration generators
try every ordering; seating plans and job-shop sequences are the same search.

> 📖 **Go deeper:** [46 · Permutations](https://leetcode.com/problems/permutations/) ·
> [CSES · Introductory Problems](https://cses.fi/problemset/) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Shape 3: Combinations and the duplicate rule

**In one line** — Choose `k` of `n` elements where **order doesn't matter**; a
`startNumber` that only ever moves forward prevents generating the same combination
in a different order.

> 🌍 **Real-world analogy.** Picking k toppings from a menu. Once you have taken
olives you only look further down the list, so "olives then mushrooms" is one
combination and "mushrooms then olives" is never a second ticket. The moving
finger on the menu is `startNumber`.

**🧠 Why it works** ⭐ — By always recursing with `nextNumber + 1` (or the same candidate index when reuse is
allowed) and never looking back, each combination is built in **one canonical
increasing order** (a single representative, not every rearrangement), so `{1,3}`
is generated but `{3,1}` never is.

That single "start index moves forward" rule is what separates *combinations*
(`startNumber` here) from *permutations* (`used[]`, can look anywhere).

```kotlin
// Combinations of combinationSize from 1..maxNumber (LeetCode 77).
fun combine(maxNumber: Int, combinationSize: Int): List<List<Int>> {
    require(maxNumber >= 0 && combinationSize in 0..maxNumber)
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(startNumber: Int) {
        if (current.size == combinationSize) { result.add(current.toList()); return }
        // Pruning: stop if not enough numbers remain to reach combinationSize.
        for (nextNumber in startNumber..maxNumber - (combinationSize - current.size) + 1) {
            current.add(nextNumber)                          // choose
            backtrack(nextNumber + 1)                        // explore
            current.removeAt(current.size - 1)               // un-choose
        }
    }
    backtrack(1); return result
}
```

**Dry run** on `maxNumber = 3`, `combinationSize = 2`:

```text
backtrack(startNumber=1)  current=[]
  current.size != 2; nextNumber in 1..3-(2-0)+1 = 1..2
  nextNumber=1: choose 1  current=[1]
    backtrack(startNumber=2)  current=[1]
      nextNumber in 2..3-(2-1)+1 = 2..3
      nextNumber=2: choose 2  current=[1,2]
        backtrack(startNumber=3)  current.size==combinationSize → record [1,2]
        un-choose 2  current=[1]
      nextNumber=3: choose 3  current=[1,3]
        backtrack(startNumber=4)  record [1,3]
        un-choose 3  current=[1]
    un-choose 1  current=[]
  nextNumber=2: choose 2  current=[2]
    backtrack(startNumber=3)  current=[2]
      nextNumber in 3..3-(2-1)+1 = 3..3
      nextNumber=3: choose 3  current=[2,3]
        backtrack(startNumber=4)  record [2,3]
        un-choose 3  current=[2]
    un-choose 2  current=[]
  nextNumber=3 is outside 1..2 — not enough numbers remain to reach combinationSize=2, so pruned

return [[1,2], [1,3], [2,3]]  ✓
```

### The duplicate rule, and *why* it works

This is a **top-5 interview stumble**. The rule, for a **sorted** array:

> **`if (index > start && numbers[index] == numbers[index - 1]) continue`** — at a given recursion level,
> skip a value equal to the one you *just tried at this same level*.

**Why it works — the argument in full.** Consider the choices available at one
recursion node (one "level"), scanning `index` from `start`. Suppose `numbers = [1, 2, 2]`
and we're at `start = 1`, so the candidates for this position are `numbers[1]=2` and
`numbers[2]=2`:

```mermaid
flowchart TD
    levelNode["level, start=1, candidates: numbers(1)=2, numbers(2)=2"]
    levelNode -->|"index=1: pick numbers(1)=2"| firstCopyBranch["subtree explores (..,2) then recurses into numbers(2)"]
    levelNode -->|"index=2: pick numbers(2)=2 (index>start, equal to previous)"| secondCopyBranch["outputs already covered by first subtree -> SKIP"]
    style secondCopyBranch fill:#fdd
```

- Picking `numbers[1]=2` opens a subtree that will, deeper down, still consider `numbers[2]`.
- Picking `numbers[2]=2` at the same level has a **smaller remaining suffix**
  (`numbers[3..]`). Every value sequence it can produce is therefore already produced
  by the `numbers[1]` branch, which chose the same value and still had access to
  `numbers[2..]`. The later-equal subtree is **contained in** the first subtree; it is
  not structurally identical because the first branch can additionally form
  results such as `[2,2]`.

Skipping second-and-later equal sibling choices removes only already-covered
outputs. The `index > start` guard skips them at this level while still allowing equal
values at deeper levels.

**Two subtleties that trip people up:**

- ✅ The check is `index > **start**`, **not** `index > 0`. Using `index > 0` would wrongly skip
  a legitimate `2` that appears deeper in the tree after a `2` was chosen at a
  *shallower* level (e.g. the combination `{2, 2}` itself). `start` scopes the skip
  to "this level only".
- ✅ It requires a **sorted** array so equal values are adjacent — otherwise `numbers[index]
  == numbers[index - 1]` won't catch them.

This exact pattern deduplicates **Subsets II (90)**, **Combination Sum II (40)**,
and **Permutations II (47)** (with the `!used[valueIndex - 1]` twist). Master it once.

> 🏭 **Where this is actually used.** Committee selection, lottery-style draws, and
"pick k of n" experiment design — order does not matter, so the start-index form
is the one that matches the real task.

> 📖 **Go deeper:** [77 · Combinations](https://leetcode.com/problems/combinations/) ·
> [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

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
list (`current.toList()`). If you only *counted* subsets you'd say O(2ⁿ); because you
**materialise** them, it's O(n · 2ⁿ). Same reasoning gives permutations O(n · n!):
`n!` outputs, O(n) to copy each. **Always fold the copy cost into the bound.**

💡 The output itself is exponential, so these bounds are *optimal* — you can't
enumerate `2ⁿ` subsets in less than `Ω(2ⁿ)` time. When an interviewer asks to
"make it faster", they mean **prune** (visit fewer nodes) or **stop enumerating**
(count/DP instead of list).

> 📖 **Go deeper:** [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) ·
> [03 · Complexity Analysis](03-complexity-analysis.md#5-recursive-complexity-trees-and-the-master-theorem)

---

## Pruning: the real skill

**In one line** — The template is the easy part; **pruning** (cutting branches that
*cannot* lead to a valid or optimal solution) is what turns an exponential blow-up
into something that finishes — and what interviewers actually grade.

> 🌍 **Real-world analogy.** A chess player doesn't examine every legal move to the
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
| **Duplicate / symmetry** | don't explore mirror-image branches | the `index > start && numbers[index] == numbers[index - 1]` rule; N-Queens first-row halving |
| **Ordering heuristic** | try the **most-constrained** choice first to fail fast | Sudoku: fill the cell with the fewest candidates next (MRV) |
| **Precomputation** | precheck feasibility cheaply before recursing | palindrome partition: DP table of `isPalindrome[i][j]` |

**Feasibility / bound pruning example — combination sum, stop when the sum overshoots:**

```kotlin
fun combinationSum(candidates: IntArray, target: Int): List<List<Int>> {
    candidates.sort()                               // enables the early break below
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(startIndex: Int, remainingSum: Int) {
        if (remainingSum == 0) { result.add(current.toList()); return }
        for (candidateIndex in startIndex until candidates.size) {
            if (candidates[candidateIndex] > remainingSum) break       // ← sorted: all later are bigger too → prune whole tail
            current.add(candidates[candidateIndex])                    // choose
            backtrack(candidateIndex, remainingSum - candidates[candidateIndex])  // explore (candidateIndex, not candidateIndex + 1: unlimited reuse)
            current.removeAt(current.size - 1)                         // un-choose
        }
    }
    backtrack(0, target); return result
}
```

The single line `if (candidates[candidateIndex] > remainingSum) break` — valid only because the array
is **sorted** — discards every remaining (larger) candidate at once. That's the
difference between "times out" and "accepted".

**Most-constrained-variable (MRV) heuristic** — when you get to pick *which*
decision to make next (not just which value), pick the one with the **fewest legal
options**. In Sudoku, filling the cell with only 1–2 candidates first prunes the
tree dramatically versus scanning left-to-right. Failing fast high in the tree beats
failing slowly at the leaves.

> 🏭 **Where this is actually used.** Chess engines and SAT / constraint solvers
survive only because they discard hopeless branches early.

> 📖 **Go deeper:** [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) ·
> [37 · Sudoku Solver](https://leetcode.com/problems/sudoku-solver/)

> 🔗 **What if pruning isn't enough because branches keep colliding?** Pruning kills hopeless subtrees, but sometimes two *valid* choice histories arrive at the **exact same remaining subproblem**. Instead of re-exploring that subtree from scratch, we can cache its result — turning backtracking directly into **top-down dynamic programming**.

---

## Backtracking + memo = top-down DP

**In one line** — When a backtracker's **subproblems repeat** (the same *state*
reached by different choice orders), caching the result of each state converts
exponential backtracking into polynomial **top-down dynamic programming**.

> 🌍 **Real-world analogy.** Leftovers in labelled tubs in the fridge. The first
time you cook a sauce you write the result on the lid; every later request just
reads the lid instead of cooking again. Memoisation is the lid; DP is the habit
of always checking the fridge first.

**🧠 Why it works** ⭐ — Plain backtracking re-solves identical subproblems (recall
`fib(3)` appearing repeatedly in the [recursion tree](#recursion-trees--reading-complexity-off-them)).
If the answer to a subproblem depends **only on its state** — not on *how* you got
there (the *path*) — then it's the same answer every time, so you can compute it
**once** and store it.

The number of distinct states bounds the work: exponential paths collapse to
polynomial **states**.

> **The test for "can I memoise this backtracker?":** does the future of the search
> depend only on a small **state signature** (indices, counts, a bitmask) and *not*
> on the exact sequence of past choices? If yes → memoise on that signature → DP.

```mermaid
flowchart LR
    backtrackingNode["Backtracking<br/>(explore every path)"] -->|"states repeat?"| stateDecision{"Answer depends<br/>only on state?"}
    stateDecision -->|Yes| cacheNode["Add a cache keyed on state<br/>= TOP-DOWN DYNAMIC PROGRAMMING"]
    stateDecision -->|No| noCacheNode["Stay backtracking<br/>(need every path, e.g. list all solutions)"]
```

**Example — Word Break: exponential recursion → memoised DP.**

```kotlin
// Naive backtracking: try every split point → exponential, re-solves suffixes.
// Memoised (segmentationCache): the answer for "can suffix starting at startIndex be segmented?" depends ONLY on startIndex.
fun wordBreak(text: String, wordDictionary: List<String>): Boolean {
    val words = wordDictionary.toHashSet()
    val segmentationCache = HashMap<Int, Boolean>()              // state = startIndex
    fun canBreak(startIndex: Int): Boolean {
        if (startIndex == text.length) return true              // consumed everything
        segmentationCache[startIndex]?.let { cachedResult -> return cachedResult }  // ← segmentationCache lookup
        for (endIndex in startIndex + 1..text.length) {
            if (text.substring(startIndex, endIndex) in words && canBreak(endIndex)) {
                segmentationCache[startIndex] = true; return true
            }
        }
        segmentationCache[startIndex] = false; return false
    }
    return canBreak(0)
}
```

Without `segmentationCache`, suffixes are re-segmented exponentially; with it, each of the
`text.length + 1` start indices is solved once and O(n²) cut positions are tested. On modern
Kotlin/JVM, `substring(startIndex, endIndex)` copies characters, so this exact code is
**O(n³)** worst case; a Trie, range hashing, or precomputed word matches can make
the transition work O(n²).

**This is the doorway to
[17 · Dynamic Programming](17-dynamic-programming.md)** — most top-down DP is
*exactly* "a backtracker plus a cache". When you spot repeated states, reach for
the cache.

⚠️ Memoisation usually cannot remove the output-size cost when the job is to
**list all solutions**: an exponential number of subsets, permutations, or boards
still has to be emitted. It can still cache feasibility, counts, dead states, or
reusable suffix structure when the state is path-independent.

Aggregates (count, boolean, min/max) benefit most because many histories can
collapse to one cached value.

> 🏭 **Where this is actually used.** Diff algorithms, spell correction (edit
distance), sequence alignment, and resource allocation all cache repeating
subproblems this way.

> 📖 **Go deeper:** [17 · Dynamic Programming](17-dynamic-programming.md) ·
> [139 · Word Break](https://leetcode.com/problems/word-break/) ·
> [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion)

---

## Recursion without backtracking: divide & conquer

Not every recursion is a backtracking search. **Divide & conquer** splits a
problem into independent subproblems, solves each recursively, and **combines** —
no "un-choose", because the branches don't share mutable state.

> 🌍 **Real-world analogy.** Splitting a deck of cards into two halves, sorting each
half on its own table, then zipper-merging them back into one pile. The two tables
do not share cards, so there is nothing to undo — you only combine.

**🧠 Why it works** ⭐ — Correctness is again induction (trust the sub-solves);
efficiency comes from the [recursion-tree/Master-theorem](#recursion-trees--reading-complexity-off-them)
analysis of `T(n) = a·T(n/b) + combine`.

```kotlin
// Merge sort — split in half, sort each half (trust), merge. T(n)=2T(n/2)+O(n)=O(n log n).
fun mergeSort(array: IntArray): IntArray {
    if (array.size <= 1) return array
    val middle = array.size / 2
    val left = mergeSort(array.copyOfRange(0, middle))
    val right = mergeSort(array.copyOfRange(middle, array.size))
    val output = IntArray(array.size); var leftIndex = 0; var rightIndex = 0; var outputIndex = 0
    while (leftIndex < left.size && rightIndex < right.size)
        output[outputIndex++] = if (left[leftIndex] <= right[rightIndex]) left[leftIndex++] else right[rightIndex++]   // stable: <=
    while (leftIndex < left.size) output[outputIndex++] = left[leftIndex++]
    while (rightIndex < right.size) output[outputIndex++] = right[rightIndex++]
    return output
}

// Quickselect — find the targetIndex-th smallest in average O(n); recurse into ONE side only.
fun quickselect(array: IntArray, targetIndex: Int): Int {          // targetIndex is 0-based
    require(targetIndex in array.indices)
    var low = 0; var high = array.size - 1
    while (low < high) {
        val pivotIndex = partition(array, low, high)              // pivotIndex = pivot's final index
        when {
            pivotIndex == targetIndex -> return array[targetIndex]
            pivotIndex < targetIndex  -> low = pivotIndex + 1     // ← recurse (iteratively) into one half only
            else                      -> high = pivotIndex - 1
        }
    }
    return array[low]
}
private fun partition(array: IntArray, low: Int, high: Int): Int {
    val pivot = array[high]; var storeIndex = low
    for (scanIndex in low until high) if (array[scanIndex] < pivot) { array[storeIndex] = array[scanIndex].also { array[scanIndex] = array[storeIndex] }; storeIndex++ }
    array[storeIndex] = array[high].also { array[high] = array[storeIndex] }; return storeIndex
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
| **Tail recursion** | `factorialTailRecursive(5)` visits `(5,1)→(4,5)→(3,20)→…` → `120` | accumulator contains the completed work; recursive call is the final operation | `inputNumber * factorialHeadRecursive(inputNumber - 1)` is not tail-recursive because multiplication waits after return |
| **Bitmask subsets** | `[first,second]` with masks `00,01,10,11` → `[],[first],[second],[first,second]` | bit `bitIndex` says whether item `bitIndex` is included | using `1 shl itemCount` when `itemCount` exceeds the integer bit width overflows; enumeration is legal only when exponential output is feasible |
| **Swap permutations** | `[1,2]` → `[1,2]`, `[2,1]` | positions before `fixedCount` are fixed; suffix remains available | forgetting the swap-back corrupts sibling branches |
| **Same-level duplicate skip** | `[1,2,2]` → six distinct subsets | skip equal `numbers[index]` only when `index > start`; deeper reuse stays legal | `index > 0` globally skips the second `2` and can lose `[2,2]`; unsorted input hides duplicates |
| **Feasibility pruning** | candidates `[2,3,7]`, target `7` → `[2,2,3]`, `[7]` | `remainingSum` never increases; sorted candidates allow `candidate > remainingSum` to prune the entire tail | `break` is unsound on unsorted data, and positivity is required for overshoot logic |
| **Memoised recursion** | `"leetcode"` with `{leet,code}` → `true` | state `startIndex` means “can suffix starting at `startIndex` be segmented?”; cache each `startIndex` once | caching only part of the true state—for example omitting remaining budget—merges different subproblems and gives wrong answers |
| **Divide and conquer** | merge-sort `[3,1,2]` → `[1,2,3]` | recursively sorted halves are independent; merge combines them | shared mutable choices that need undo are backtracking, not divide and conquer |

> 🏭 **Where this is actually used.** External merge sort of data larger than RAM
and log-structured merge trees; quickselect for p95/p99 latency without a full
sort.

> 📖 **Go deeper:** [Master Theorem](03-complexity-analysis.md#method-2--the-master-theorem) ·
> [11 · Trees & BST](11-trees-and-bst.md) ·
> [241 · Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/)

---

## 📋 Problem set — recursion & backtracking

Ordered easy → hard. ⭐ = must-do. Every problem links to its canonical LeetCode
statement and appears in the chapter's Problem Index.

### 🧩 Worked: 1. Subsets II (90) ⭐

🔗 **[LeetCode 90 · Subsets II](https://leetcode.com/problems/subsets-ii/)** — *Medium · The cleanest home for the duplicate rule you'll reuse everywhere.*

> 🌍 **Real-world framing:** Finding every distinct packing of a bag when some items are identical.

- **Restate:** Given an integer array that **may contain duplicates**, return all
  **distinct** subsets (the power set without repeats).
- **Expected result / sample I/O:** `[1,2,2]` →
  `[[],[1],[1,2],[1,2,2],[2],[2,2]]` (result order may vary).
- **Constraint clues & legality:** "All subsets" implies exponential output;
  "distinct" plus duplicate values requires canonical generation. Sorting is the
  precondition for comparing adjacent equal values, and skipping is legal only
  among siblings (`index > start`), not across recursion depths. Target:
  **O(n·2ⁿ)** including result copies.
- **The trigger:** "all subsets" → subsets template; "may contain duplicates" +
  "distinct" → **sort + skip-duplicate-at-level** rule.
- **Brute force:** generate all `2ⁿ` subsets, dedup with a `HashSet` of sorted
  lists. Works, but the hashing/sorting of every subset is wasteful — **O(n·2ⁿ)** plus
  set overhead.
- **Key insight:** Sort, then at each recursion level skip a value equal to the one
  just tried (`index > start && numbers[index] == numbers[index - 1]`), which never emits a duplicate
  subtree.
- **Alternatives:** Include/exclude recursion plus a `HashSet` succeeds but pays
  hash/copy overhead. Bitmask enumeration is natural for distinct values but still
  needs canonicalisation or deduplication here. Global "skip every equal value" is
  wrong because `[2,2]` must remain legal at different depths.

```kotlin
fun subsetsWithDup(numbers: IntArray): List<List<Int>> {
    numbers.sort()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(start: Int) {
        result.add(current.toList())
        for (index in start until numbers.size) {
            if (index > start && numbers[index] == numbers[index - 1]) continue   // skip duplicate at this level
            current.add(numbers[index])                    // choose
            backtrack(index + 1)                           // explore
            current.removeAt(current.size - 1)             // un-choose
        }
    }
    backtrack(0); return result
}
```

**Dry run** — `numbers=[1,2,2]` (already sorted):

| Call (start) | current recorded | loop index | action |
|--------------|--------------|--------|--------|
| backtrack(0) | `[]` | 0 → add 1 | backtrack(1) |
| backtrack(1) | `[1]` | 1 → add 2 | backtrack(2) |
| backtrack(2) | `[1,2]` | 2 → add 2 | backtrack(3) |
| backtrack(3) | `[1,2,2]` | — | return |
| back in backtrack(1) | | 2 → `index > start && numbers[2] == numbers[1]` → **skip** | |
| backtrack(0) | | 1 → add 2 | backtrack(2') |
| backtrack(2') | `[2]` | 2 → add 2 | → `[2,2]` |
| backtrack(0) | | 2 → `index > start && duplicate` → **skip** | |

Result: `[], [1], [1,2], [1,2,2], [2], [2,2]` — 6 distinct subsets, no repeats. ✔

- **Complexity:** **O(n · 2ⁿ)** time, **O(n)** space. **Why:** the first equal value
  at each level has the broadest remaining suffix; every output of a later-equal
  sibling branch is already contained in that first branch's outputs.
- **Correctness proof idea:** Every emitted path uses increasing indices, so it is a
  valid subset. Sorting groups equal choices; at one level, the first copy generates
  the complete subtree for that value, so skipped sibling copies would only
  duplicate it. Keeping equal values at deeper levels preserves subsets with
  multiple copies.
- **Variants:** *Subsets* (78, no dups); *Combination Sum II* (40, same rule + a
  target); *Permutations II* (47, dup rule with `!used[valueIndex - 1]`).

### 🧩 Worked: 2. Permutations (46) ⭐

🔗 **[LeetCode 46 · Permutations](https://leetcode.com/problems/permutations/)** — *Medium · The permutation skeleton every "all orderings" question reduces to.*

> 🌍 **Real-world framing:** Finding every possible seating order of a group of distinct people.

- **Restate:** Return every ordering of a list of **distinct** integers.
- **Expected result / sample I/O:** `[1,2,3]` → the six orderings
  `[1,2,3]`, `[1,3,2]`, `[2,1,3]`, `[2,3,1]`, `[3,1,2]`, `[3,2,1]`.
- **Constraint clues & legality:** "Every ordering" makes Ω(n!) work unavoidable.
  Distinct values mean index-level `used[]` is sufficient; with duplicates it would
  emit repeats unless the array were sorted and equal sibling choices constrained.
  Target: **O(n·n!)** including copies.
- **The trigger:** "all arrangements/orderings", order matters, `n!` outputs.
- **Brute force:** there's no cheaper way to *list* `n!` permutations; the
  backtracking IS the intended solution (the question is whether you write it
  cleanly).
- **Key insight:** At each position pick any **unused** element; a `used[]` array
  enforces "each element once".
- **Alternatives:** In-place swapping also succeeds and uses O(n) stack space; Heap's
  algorithm iteratively generates permutations. `nextPermutation` is preferable
  only when the question asks for the next or k-th ordering, not the complete set.

```kotlin
fun permute(numbers: IntArray): List<List<Int>> {
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    val used = BooleanArray(numbers.size)
    fun backtrack() {
        if (current.size == numbers.size) { result.add(current.toList()); return }
        for (valueIndex in numbers.indices) {
            if (used[valueIndex]) continue
            used[valueIndex] = true; current.add(numbers[valueIndex])     // choose
            backtrack()                                                   // explore
            current.removeAt(current.size - 1); used[valueIndex] = false  // un-choose
        }
    }
    backtrack(); return result
}
```

**Dry run** — first two leaves:

| Depth | choice | `current` after choose | `used` | return / undo |
|---:|---|---|---|---|
| 0 | index 0 (`1`) | `[1]` | `100` | later clear index 0 |
| 1 | index 1 (`2`) | `[1,2]` | `110` | later clear index 1 |
| 2 | index 2 (`3`) | `[1,2,3]` | `111` | record copy; remove `3` |
| 1 | index 2 (`3`) | `[1,3]` | `101` | branch after undoing `2` |
| 2 | index 1 (`2`) | `[1,3,2]` | `111` | record copy; unwind to root |

The root then chooses `2` and `3`, producing the other four leaves. Sibling
branches see clean state because every `used[valueIndex]=true` and `current.add` is undone. ✔

- **Complexity:** **O(n · n!)** time, **O(n)** space. **Why:** `n · (n−1) ⋯ 1 = n!`
  leaves, O(n) to copy each.
- **Correctness proof idea:** At depth `d`, the loop tries every item not already in
  the length-`d` prefix. Thus every leaf contains each input exactly once. Any
  permutation has a unique sequence of index choices, so all are generated and none
  twice.
- **Variants:** *Permutations II* (47, duplicates); *Next Permutation* (31, the O(n)
  in-place successor — not backtracking); *Permutation Sequence* (60, the k-th one
  directly via factorial number system, no enumeration).

### 🧩 Worked: 3. Combination Sum (39) ⭐

🔗 **[LeetCode 39 · Combination Sum](https://leetcode.com/problems/combination-sum/)** — *Medium · Teaches unlimited reuse (same `candidateIndex`, not `candidateIndex + 1`) and feasibility pruning.*

> 🌍 **Real-world framing:** Making exact change when each coin denomination may be used as often as you like.

- **Restate:** From an array of **distinct** positive integers, list all
  combinations that sum to `target`; each number may be used **unlimited** times.
- **Expected result / sample I/O:** `candidates=[2,3,6,7]`, `target=7` →
  `[[2,2,3],[7]]`.
- **Constraint clues & legality:** Positivity guarantees recursion decreases
  `remainingSum` and terminates; sorted positive candidates make `candidate > remainingSum`
  sound for pruning. Unlimited reuse means recurse with the same `candidateIndex`, while increasing
  indices prevent order-duplicate outputs such as both `[2,2,3]` and `[3,2,2]`.
- **The trigger:** "combinations that sum to target", "reuse allowed" → combinations
  template with `backtrack(candidateIndex, …)` (stay on `candidateIndex`) + prune when the running sum exceeds
  target.
- **Brute force:** try every multiset up to `target/min` copies of each → wildly
  exponential without pruning.
- **Key insight:** Sort; recurse with the **same `candidateIndex`** to allow reuse; `break`
  the loop when `candidates[candidateIndex] > remainingSum` (all later candidates are larger).
- **Alternatives:** A count-only version should use coin-change DP. DFS that restarts
  the loop at zero generates order duplicates; using `candidateIndex + 1` fails because it forbids
  reuse. With zero or negative candidates, this recursion is not legal without an
  additional usage bound because `remainingSum` need not decrease.

```kotlin
fun combinationSum(candidates: IntArray, target: Int): List<List<Int>> {
    candidates.sort()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(startIndex: Int, remainingSum: Int) {
        if (remainingSum == 0) { result.add(current.toList()); return }
        for (candidateIndex in startIndex until candidates.size) {
            if (candidates[candidateIndex] > remainingSum) break        // prune the whole tail (sorted)
            current.add(candidates[candidateIndex])                     // choose
            backtrack(candidateIndex, remainingSum - candidates[candidateIndex])      // explore (candidateIndex: reuse candidates[candidateIndex] again)
            current.removeAt(current.size - 1)                          // un-choose
        }
    }
    backtrack(0, target); return result
}
```

**Dry run** — `candidates=[2,3,6,7]`, `target=7`:

| Path | remainingSum | outcome |
|------|--------|---------|
| 2 → 2 → 2 → (2>1 break) | 1 | dead |
| 2 → 2 → 3 | 0 | ✔ `[2,2,3]` |
| 2 → 3 → (3>2 break) | 2 | dead |
| 3 → … | | no exact hit |
| 6 → (6>1 break) | 1 | dead |
| 7 | 0 | ✔ `[7]` |

Result: `[[2,2,3],[7]]`. ✔

- **Complexity:** with `D = target / minCandidate`, a coarse upper bound is
  **O(n^D)** search nodes; actual work is output-sensitive and usually much smaller
  after sorting/pruning. Recursion space is **O(D)** (plus primitive-sort stack).
  Every recorded leaf is a distinct multiset summing to `target`; the sorted
  `break` removes hopeless tails.
- **Correctness proof idea:** Every recursive path is nondecreasing by candidate
  index and therefore represents one multiset exactly once. Staying at the same `candidateIndex`
  enumerates every allowed multiplicity; advancing the loop eventually tries every
  larger next value. `remainingSum == 0` is exactly validity, and positivity makes the
  overshoot prune sound.
- **Variants:** *Combination Sum II* (40, each used once + dup rule); *Combination
  Sum III* (216, exactly `k` numbers from 1–9); *Coin Change II* (518, **count** ways
  → DP, since we only need the aggregate).

### 🧩 Worked: 4. Generate Parentheses (22) ⭐

🔗 **[LeetCode 22 · Generate Parentheses](https://leetcode.com/problems/generate-parentheses/)** — *Medium · Beautiful example of building validity into the choice set so you never generate an invalid candidate.*

> 🌍 **Real-world framing:** Generating every well-formed way to nest `n` pairs of brackets — the same structural rule an IDE uses to validate matching parentheses.

- **Restate:** Generate all well-formed strings of `n` pairs of parentheses.
- **Expected result / sample I/O:** `pairCount=2` → `["(())","()()"]`.
- **Constraint clues & legality:** "All valid strings" means output size is the
  Catalan number, so exponential generation is expected. A prefix can be completed
  iff it never has more closes than opens and never uses more than `pairCount` opens; these
  are legality conditions, not post-processing checks.
- **The trigger:** "all valid combinations of brackets", Catalan-number output.
- **Brute force:** generate all `2^{2n}` strings of `(`/`)`, keep the balanced ones.
  **O(2^{2n} · n)** — wasteful; most are invalid.
- **Key insight — the counting invariant:** Track how many `(` and `)` you've placed.
  A prefix is extendable to a valid string iff **`open ≤ pairCount`** (don't exceed `pairCount` opens) **and** **`close ≤ open`** (never close more than you've opened). Only ever make choices that keep the invariant true, so **every** leaf is valid — no post-filtering.
- **Alternatives:** Generate-all-and-filter succeeds but explores `2^(2n)` leaves.
  DP can count the strings without listing them, and a Catalan formula can compute
  the count, but neither produces the requested strings.

```kotlin
fun generateParenthesis(pairCount: Int): List<String> {
    val result = mutableListOf<String>()
    val builder = StringBuilder()                         // current parenthesis prefix
    fun backtrack(open: Int, close: Int) {
        if (builder.length == 2 * pairCount) { result.add(builder.toString()); return }
        if (open < pairCount) {                      // can we open another?
            builder.append('(')                      // choose
            backtrack(open + 1, close)               // explore
            builder.deleteAt(builder.length - 1)     // un-choose
        }
        if (close < open) {                          // can we close one? (invariant)
            builder.append(')')                      // choose
            backtrack(open, close + 1)               // explore
            builder.deleteAt(builder.length - 1)     // un-choose
        }
    }
    backtrack(0, 0); return result
}
```

**Dry run** — `pairCount=2`:

| Prefix | `(open,close)` | legal next choices | pruned choice / reason |
|---|---|---|---|
| `""` | `(0,0)` | `(` | `)` would make `close > open` |
| `"("` | `(1,0)` | `(` or `)` | — |
| `"(("` | `(2,0)` | `)` | `(` would exceed `pairCount` |
| `"(()"` | `(2,1)` | `)` | no opens remain |
| `"(())"` | `(2,2)` | record | complete |
| `"()"` | `(1,1)` | `(` | `)` would make `close > open` |
| `"()()"` | `(2,2)` | record | complete |

- **Complexity:** **O(n · Cₙ)** where `Cₙ` is the n-th Catalan number ≈ `4ⁿ/(n^1.5 √π)`;
  space O(n). **Why:** the invariant guarantees every explored leaf is a distinct
  valid string, so no work is wasted on invalid candidates.
- **Correctness proof idea:** The two guards maintain the balanced-prefix invariant,
  so no generated prefix is invalid and every length-`2n` leaf is balanced. Any
  well-formed string also obeys both guards at every prefix, so following its
  characters traces an unpruned root-to-leaf path.
- **Variants:** *Valid Parentheses* (20, just validate — a stack); *Remove Invalid
  Parentheses* (301, **breadth-first search (BFS)**
  ([13 · Graphs](13-graphs-fundamentals.md#breadth-first-search-bfs)) / backtracking
  to the minimum removals); *Different Ways to Add Parentheses* (241, divide &
  conquer).

### 🧩 Worked: 5. Word Search (79) ⭐

🔗 **[LeetCode 79 · Word Search](https://leetcode.com/problems/word-search/)** — *Medium · Grid backtracking with in-place marking as the undo.*

> 🌍 **Real-world framing:** Finding a word on a Boggle-style letter grid without reusing a cell on the same path.

- **Restate:** Does `word` exist in a character grid via a path of **orthogonally
  adjacent** cells, each used at most once?
- **Expected result / sample I/O:** `board=[[A,B],[C,D]]`, `word="ABD"` → **`true`**;
  `word="ABA"` → **`false`** because the `A` cell cannot be reused.
- **Constraint clues & legality:** The path may start anywhere, movement is
  four-directional, and "at most once" makes visited state path-local. In-place
  marking is legal only if the character is restored on every return path. Target:
  roughly **O(RC·4^L)** worst case with O(L) stack.
- **The trigger:** "path in a grid", "adjacent cells", "can't reuse a cell" → DFS
  backtracking with visited-marking that you **undo** on the way out.
- **Brute force:** it *is* backtracking; the naive version without early mismatch
  pruning just explores more.
- **Key insight:** DFS from every cell matching `word[0]`; mark the current cell
  (e.g. overwrite with `#`) before recursing and **restore** it after, so other paths
  can reuse it. Prune the instant a character mismatches.
- **Alternatives:** A per-start `visited` matrix succeeds but costs clearing or
  allocation overhead. Plain graph DFS with one global visited set fails because a
  cell forbidden on one candidate path must remain available to a sibling path.
  For many words, repeated searches fail to share prefix work; a Trie + DFS succeeds.

```kotlin
fun exist(board: Array<CharArray>, word: String): Boolean {
    val rowCount = board.size
    if (rowCount == 0) return false
    val colCount = board[0].size
    fun searchFromCell(row: Int, col: Int, wordIndex: Int): Boolean {
        if (wordIndex == word.length) return true                       // matched all chars
        if (row !in 0 until rowCount || col !in 0 until colCount ||
            board[row][col] != word[wordIndex]) return false
        val savedChar = board[row][col]; board[row][col] = '#'        // choose: mark visited
        val found = searchFromCell(row + 1, col, wordIndex + 1) || searchFromCell(row - 1, col, wordIndex + 1) ||
                    searchFromCell(row, col + 1, wordIndex + 1) || searchFromCell(row, col - 1, wordIndex + 1)  // 4 directions
        board[row][col] = savedChar                                  // un-choose: restore
        return found
    }
    for (row in 0 until rowCount) for (col in 0 until colCount) if (searchFromCell(row, col, 0)) return true
    return false
}
```

**Dry run** — grid `[[A,B],[C,D]]`, `word="ABD"`:

| Call | expected char | board mutation | next decision | unwind |
|---|---|---|---|---|
| `searchFromCell(row=0,col=0,wordIndex=0)` | `A` | `A→#` | right to `(0,1)` | restore `A` |
| `searchFromCell(row=0,col=1,wordIndex=1)` | `B` | `B→#` | down to `(1,1)` | restore `B` |
| `searchFromCell(row=1,col=1,wordIndex=2)` | `D` | `D→#` | recurse with `wordIndex=3` | restore `D` |
| `wordIndex == word.length` | — | — | return `true` | each caller restores before returning |

- **Complexity:** **O(R·C·4^L)** time (`L = word.length`; four directions per step),
  **O(L)** recursion space. **Why:** in-place marking makes the visited-set free and
  the restore preserves the invariant for sibling starts.
- **Correctness proof idea:** A DFS state `(row,col,wordIndex)` represents exactly paths whose
  chosen cells spell `word[0 until wordIndex]` without reuse. It tries every legal next
  neighbour and rejects all illegal ones. Reaching `wordIndex = word.length` proves a valid path;
  exhausting all starts proves none exists.
- **Variants:**
  - *Word Search II* (212): many words at once, so **Trie**-prune shared prefixes and scan the grid once; see [20 · Advanced Data Structures](20-advanced-data-structures.md#-trie-prefix-tree). If `D` is the total number of dictionary characters and `L` the maximum word length, the worst-case bound is **O(D + R·C·4·3^(L−1))**: O(D) builds the Trie, then grid DFS explores matching prefixes.
  - *Number of Islands* (200) is a flood-fill with no undo because you consume land.

### 🧩 Worked: 6. N-Queens (51) ⭐

🔗 **[LeetCode 51 · N-Queens](https://leetcode.com/problems/n-queens/)** — *Hard · The classic constraint-satisfaction backtracker; the diagonal-index trick makes validity O(1).*

> 🌍 **Real-world framing:** Constraint-satisfaction search used in puzzle engines, timetable scheduling, and layout packing.

- **Restate:** Place `n` queens on an `n×n` board so none attack another (no shared
  row, column, or diagonal); return all solutions.
- **Expected result / sample I/O:** `n=4` → **2 boards**, represented by column
  vectors `[1,3,0,2]` and `[2,0,3,1]` (then rendered as strings).
- **Constraint clues & legality:** Exactly one queen per row can be built into the
  recursion level, leaving only column and diagonal conflicts to test. O(1)
  boolean-set checks are essential; every set bit must be cleared after recursion.
  The output itself may be exponential.
- **The trigger:** "place N non-attacking …", "no two share a row/column/diagonal" →
  row-by-row backtracking with O(1) conflict sets.
- **Brute force:** try all `C(n², n)` placements and check each → astronomically
  slow. Placing one queen per row cuts it to `≤ n!`; pruning cuts far below that.
- **Key insight — the diagonal-index trick:** Process one **row per recursion level**
  (guarantees no row conflict). Track attacked **columns**, and both diagonals via
  arithmetic identities:
  - **Anti-diagonal (`/`):** all cells on it share **`row + col`** (range `0 … 2n−2`).
  - **Main diagonal (`\`):** all cells share **`row − col`**, shifted to **`row − col + n − 1`** to make it a non-negative index (range `0 … 2n−2`).
  - So a placement `(row, col)` is legal iff `occupiedColumns[col]`, `occupiedAntiDiagonals[row + col]`, and `occupiedMainDiagonals[row - col + boardSize - 1]` are all free — O(1) per check.
- **Alternatives:** Checking the whole board after each placement succeeds but adds
  O(n) per candidate. Permuting columns and filtering diagonals enumerates all `n!`
  placements with little early pruning. Bitmasks preserve the same search and proof
  while reducing constants.

```kotlin
fun solveNQueens(boardSize: Int): List<List<String>> {
    val result = mutableListOf<List<String>>()
    val occupiedColumns = BooleanArray(boardSize)
    val occupiedAntiDiagonals = BooleanArray(2 * boardSize - 1)  // row + col
    val occupiedMainDiagonals = BooleanArray(2 * boardSize - 1)  // row - col + boardSize - 1
    val queenColumnByRow = IntArray(boardSize)                   // queenColumnByRow[row] = column chosen for that row
    fun backtrack(row: Int) {
        if (row == boardSize) {                                  // all rows placed → build the board
            result.add((0 until boardSize).map { boardRow ->
                CharArray(boardSize) { boardColumn -> if (boardColumn == queenColumnByRow[boardRow]) 'Q' else '.' }.concatToString()
            })
            return
        }
        for (col in 0 until boardSize) {
            val antiDiagonalIndex = row + col; val mainDiagonalIndex = row - col + boardSize - 1
            if (occupiedColumns[col] || occupiedAntiDiagonals[antiDiagonalIndex] || occupiedMainDiagonals[mainDiagonalIndex]) continue  // feasibility prune
            occupiedColumns[col] = true; occupiedAntiDiagonals[antiDiagonalIndex] = true; occupiedMainDiagonals[mainDiagonalIndex] = true; queenColumnByRow[row] = col  // choose
            backtrack(row + 1)                                                    // explore
            occupiedColumns[col] = false; occupiedAntiDiagonals[antiDiagonalIndex] = false; occupiedMainDiagonals[mainDiagonalIndex] = false               // un-choose
        }
    }
    backtrack(0); return result
}
```

**Dry run** — selected branches for `n=4`:

| Row | attempted column | state / conflict | decision |
|---:|---:|---|---|
| 0 | 0 | all sets free | choose `(0,0)` |
| 1 | 0,1 | column / diagonal attacked | prune both |
| 1 | 2 | free | choose `(1,2)` |
| 2 | 0..3 | each conflicts with a used column/diagonal | dead end; undo `(1,2)` |
| 1 | 3 | free | choose `(1,3)` |
| 2 | 1 | `0,2,3` attacked; `1` free | choose `(2,1)` |
| 3 | 0..3 | row 3 all attacked | dead end; undo `(2,1)`, `(1,3)`, then `(0,0)` |
| 0 | 1 | free after undo | choose |
| 1,2,3 | `3,0,2` | each legal in turn | record `[1,3,0,2]` |
| root siblings | continue | mirror branch survives | record `[2,0,3,1]` |

- **Complexity:** conventionally **O(n!)** search in the worst case, far less after
  pruning, plus **O(S·n²)** to materialise `S` returned boards (`n` strings of length
  `n` each). Auxiliary search space is **O(n)** excluding output. One-queen-per-row
  removes row conflicts structurally; the three boolean arrays reject
  column/diagonal conflicts in O(1).
- **Correctness proof idea:** Each level chooses exactly one queen for one row.
  Conflict arrays admit exactly placements that attack no earlier queen, so every
  leaf is valid. Conversely, every valid board has one legal column choice at each
  row; the loop eventually follows that unique column vector, so no solution is
  missed or duplicated.
- **The bitmask version** (constant-factor faster, common follow-up): represent the
  three conflict sets (`cols`, `diag1`, `diag2`) as **integer bitmasks** where bit `c`
  marks column `c` as attacked in the current row. The free columns in a row are
  `freeColumns = (cols or diag1 or diag2).inv() and fullMask`. Iterate set bits with
  `bit = freeColumns and (-freeColumns)` (lowest set bit), then recurse to the next row
  with `(cols or bit, (diag1 or bit) shl 1, (diag2 or bit) shr 1)` — stepping down one
  row shifts one diagonal's attacked columns one bit toward higher column indices
  (`(diag1 or bit) shl 1`) and the opposite diagonal's one bit toward lower column
  indices (`(diag2 or bit) shr 1`). See
  [18 · Bit Manipulation](18-bit-manipulation.md#the-essential-idioms).
- **Variants:** *N-Queens II* (52, just **count** solutions → drop board
  construction, ideal for the bitmask form); *Sudoku Solver* (37, same
  constraint-propagation idea with 27 conflict sets).

### The rest — drill these

22, 79, and 51/52 are worked above; the cards below are the remaining drills.

#### [78 · Subsets](https://leetcode.com/problems/subsets/) ⭐ — Medium

- **What it asks.** Given an integer array, return every subset of it (the power
  set).
- **Signal.** "all subsets / the power set", `2ⁿ` results, each element in or out.
- **Approach.** For each index, include the value or skip it. The `start` index
  only ever moves forward, so each subset is built in index order and never
  generated twice. Recording `current` at every node emits the subset that corresponds
  to "include nothing more from here". A bitmask `0 .. 2ⁿ−1` enumerates the same
  set without recursion: bit `bitIndex` means `numbers[bitIndex]` is in.
- **Complexity.** O(n·2ⁿ) time, O(n) extra space.

#### [77 · Combinations](https://leetcode.com/problems/combinations/) ⭐ — Medium

- **What it asks.** Given `n` and `k`, return every combination of `k` numbers
  chosen from `1..n`.
- **Signal.** "choose k of n", order does not matter.
- **Approach.** Recurse with `nextNumber + 1` so each combination is strictly increasing —
  `{1,3}` is generated, `{3,1}` is not. The loop bound
  `maxNumber - (combinationSize - current.size) + 1` is a feasibility prune: if too few numbers remain to
  reach size `combinationSize`, the tail is hopeless. That prune is sound because later values
  are larger and the remaining count only shrinks. See
  [Shape 3](#shape-3-combinations-and-the-duplicate-rule).
- **Complexity.** O(k·C(n,k)) time.

#### [17 · Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) ⭐ — Medium

- **What it asks.** Given a string of digits, return every letter string the
  phone keypad mapping could produce.
- **Signal.** Digit → letters mapping; cartesian product of small choice sets.
- **Approach.** One recursion level consumes one digit and appends one of its
  letters (at most four). There is no extra prune: every letter is legal, so
  every root-to-leaf path is a valid combination. Branching factor ≤ 4 and depth
  equals the number of digits, which is why the bound is O(4ⁿ·n) once you copy
  each string.
- **Complexity.** O(4ⁿ·n) time.

#### [40 · Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) — Medium

- **What it asks.** From candidates that may contain duplicates, return distinct
  combinations that sum to `target`; each index is used at most once.
- **Signal.** Target sum, no reuse of the same index, duplicate values.
- **Approach.** Sort, then recurse with `index + 1` (no index reuse). At one level skip
  `numbers[index] == numbers[index - 1]` when `index > start`: the first copy of a value already explores
  every continuation a later equal sibling could produce, so that sibling would
  only duplicate outputs. Equal values at *deeper* levels stay legal, which is
  why two copies can still form `[2,2]`. Same duplicate rule as
  [the duplicate rule](#the-duplicate-rule-and-why-it-works).
- **Complexity.** Exponential in the search tree; output-sensitive.

#### [216 · Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) — Medium

- **What it asks.** Return combinations of `k` numbers from `1..9` that sum to
  `n`.
- **Signal.** Fixed-size combinations plus a target sum, tiny universe.
- **Approach.** Same combinations template on `1..9` with size `k`. Prune when
  the running sum exceeds `n`, or when too few numbers remain to reach `k`. Both
  cuts are sound because the candidates are positive and strictly increasing, so
  overshoot and shortfall cannot be repaired later.
- **Complexity.** O(C(9,k)).

#### [47 · Permutations II](https://leetcode.com/problems/permutations-ii/) — Medium

- **What it asks.** Return all distinct permutations of an array that may contain
  duplicates.
- **Signal.** "all orderings" with repeated values.
- **Approach.** Sort, then at each position take an unused index. The extra
  `!used[valueIndex - 1]` skip means: only start a branch with `numbers[valueIndex]` if the previous
  identical copy is already placed in this permutation. That forces equal values
  to be consumed left-to-right, so the mirror-image branch that would swap two
  equal values never starts. Unsorted input hides duplicates because they are
  not adjacent. See [Shape 2](#shape-2-permutations).
- **Complexity.** O(n·n!) time.

#### [131 · Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) ⭐ — Medium

- **What it asks.** Partition a string into every possible list of palindromic
  substrings.
- **Signal.** "split into palindromes"; cut-point backtracking.
- **Approach.** At index `start`, try every cut `end` such that `s[start..end]`
  is a palindrome, then recurse on `end+1`. A non-palindrome cut cannot appear
  in any valid partition, so skipping it is a sound prune. Precompute
  `isPal[i][j]` so each check is O(1); without the table you re-test the same
  range exponentially often. Recording at `start == n` emits one full partition.
- **Complexity.** O(n·2ⁿ).

#### [93 · Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) — Medium

- **What it asks.** Insert dots into a digit string to form every valid IPv4
  address (four octets).
- **Signal.** Insert three dots; four valid octets.
- **Approach.** Backtrack exactly four segments. Each segment is 1–3 digits,
  value 0–255, and must not have a leading zero. The four-segment cap and the
  1–3 digit cap make the tree constant-size (≤ 3⁴ leaves). A partial that cannot
  fill four octets with the remaining characters is pruned: extra or missing
  digits cannot become a valid address.
- **Complexity.** O(1) (≤ 3⁴).

#### [37 · Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) ⭐ — Hard

- **What it asks.** Fill a 9×9 Sudoku board so every row, column, and 3×3 box
  stays valid.
- **Signal.** Fill a board under local constraints; 27 conflict sets.
- **Approach.** Backtrack over empty cells. Maintain row/col/box occupancy and
  skip any digit already present — a feasibility prune, because a repeated digit
  in a unit cannot become a valid board. Prefer the empty cell with the fewest
  legal digits (MRV): failing a tight cell high in the tree cuts a huge subtree,
  whereas left-to-right filling discovers the same conflict only at the leaves.
- **Complexity.** Exponential, aggressively pruned.

#### [212 · Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ — Hard

- **What it asks.** Given a board and a list of words, return every word that
  can be formed by an orthogonally adjacent path without reusing a cell.
- **Signal.** Many words in one grid — not one Word Search per word.
- **Approach.** Build a Trie of the dictionary, then DFS from every cell along
  Trie children. If the current prefix has no Trie child, the whole subtree is
  prefix-dead and can be pruned: no word starts with that prefix, so further
  letters cannot help. That is why one grid scan beats a separate search per
  word. Use the same in-place mark/restore as Word Search.
- **Complexity.** O(D + R·C·4·3^{L−1}), `D` = dictionary characters, `L` = max
  word length.

#### [282 · Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) — Hard

- **What it asks.** Insert `+`, `−`, or `×` between the digits of a numeral so
  the expression equals a target; return every such expression.
- **Signal.** Operator slots between digits; mixed precedence.
- **Approach.** Backtrack the operator slots. Multiplication binds tighter than
  `+`/`−`, so a running total is not enough: you must **carry the last operand**.
  To apply `× d`, subtract that last operand from the total, add `last * d`, and
  pass `last * d` as the new last. That undoes the previous addition of `last`
  and replaces it with the product — which is exactly × precedence.
- **Complexity.** O(4ⁿ).

#### [842 · Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) — Medium

- **What it asks.** Split a digit string into a Fibonacci-like list of numbers.
- **Signal.** Split digits; later terms forced by the recurrence.
- **Approach.** Backtrack only the first two numbers; every later number is
  forced as `a+b`. If the next digits do not match `a+b`, that first-pair choice
  is dead — a sound prune, because a Fibonacci-like sequence has no freedom after
  the first two terms. Guard overflow on `a+b` so a sum that cannot be a term
  fails immediately instead of wandering.
- **Complexity.** O(n²).

#### [473 · Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) — Medium

- **What it asks.** Partition matchstick lengths into four equal-length sides,
  if possible.
- **Signal.** Partition into 4 equal buckets.
- **Approach.** Backtrack each stick into one of four buckets. Sort descending
  so big sticks are placed first: they have the fewest legal buckets, so
  conflicts surface near the root. Skip a bucket whose current sum equals a
  previous bucket's — the buckets are interchangeable, so that assignment is a
  symmetry duplicate. Abandon a stick that overflows a side: positivity means
  overflow cannot be fixed later.
- **Complexity.** O(4ⁿ) without the prunes; much smaller with them.

#### [698 · Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) ⭐ — Medium

- **What it asks.** Partition an array into `k` subsets that all have the same
  sum, if possible.
- **Signal.** `k` equal-sum subsets; bitmask + memo.
- **Approach.** Fill one bucket at a time, then start the next. Completing a
  bucket reduces `k` independently of *which* items went in, so a `used` bitmask
  is a valid memo key: different histories that used the same set are the same
  future. Sort descending and skip duplicate bucket states. Each mask tries up
  to `n` next items, hence O(n·2ⁿ).
- **Complexity.** O(n·2ⁿ).

#### [241 · Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) — Medium

- **What it asks.** Given an expression of numbers and operators, return every
  value you can obtain by fully parenthesising it.
- **Signal.** All evaluations; split at operators.
- **Approach.** This is divide-and-conquer, not backtracking: there is no shared
  mutable state to undo. Split at each operator, recurse on the left and right
  fragments, and combine every left result with every right result through that
  operator. Each split point is independent, so the recursion tree is the
  Catalan parenthesisation tree.
- **Complexity.** Catalan in the number of operators.

#### [932 · Beautiful Array](https://leetcode.com/problems/beautiful-array/) — Medium

- **What it asks.** Construct an index-constrained array of size `n`.
- **Signal.** Construct, not search; odd/even halves.
- **Approach.** Divide-and-conquer construction: a size-`n` array is built from
  the odd-mapped and even-mapped halves of sizes `⌈n/2⌉` and `⌊n/2⌋`. The halves
  are independent subproblems — no undo — and interleaving them preserves the
  constraint by construction. See
  [divide & conquer](#recursion-without-backtracking-divide--conquer).
- **Complexity.** O(n log n).

**⭐ Must-do core:** 78, 77, 17, 131, 37, 212, 698 (plus the six worked ⭐s).

⚠️ **The `473`/`698` pruning set is the crucial teaching point:** sort sticks
**descending** (place big ones first — they constrain hardest), **skip a bucket
that equals a previous bucket's current sum** (symmetry — the buckets are
interchangeable), and **abandon** the moment a stick overflows a side.

Without these three prunes it times out; with them it's fast. This is the same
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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 17 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) | [AlgoMonster #17](https://algo.monster/liteproblems/17) | Medium | ⭐ Drill — Cartesian product of small choice sets |
| 20 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | [AlgoMonster #20](https://algo.monster/liteproblems/20) | Easy | Variant of 22 — validate with a stack, no backtracking |
| 22 | [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | [AlgoMonster #22](https://algo.monster/liteproblems/22) | Medium | ⭐ 🧩 Worked — validity built into the choice set (`close ≤ open`) |
| 31 | [Next Permutation](https://leetcode.com/problems/next-permutation/) | [AlgoMonster #31](https://algo.monster/liteproblems/31) | Medium | Variant of 46 — O(n) in-place successor, not backtracking |
| 37 | [Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) | [AlgoMonster #37](https://algo.monster/liteproblems/37) | Hard | ⭐ Drill — constraint backtracking with MRV ordering |
| 39 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | [AlgoMonster #39](https://algo.monster/liteproblems/39) | Medium | ⭐ 🧩 Worked — unbounded choice backtracking with sorted-overshoot pruning |
| 40 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | [AlgoMonster #40](https://algo.monster/liteproblems/40) | Medium | Drill — same-level duplicate skip plus a target |
| 46 | [Permutations](https://leetcode.com/problems/permutations/) | [AlgoMonster #46](https://algo.monster/liteproblems/46) | Medium | ⭐ 🧩 Worked — `used[]` permutation skeleton |
| 47 | [Permutations II](https://leetcode.com/problems/permutations-ii/) | [AlgoMonster #47](https://algo.monster/liteproblems/47) | Medium | Shape 2 template and drill — `!used[valueIndex - 1]` duplicate rule |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | [AlgoMonster #51](https://algo.monster/liteproblems/51) | Hard | ⭐ 🧩 Worked — row-by-row placement with O(1) diagonal sets |
| 52 | [N-Queens II](https://leetcode.com/problems/n-queens-ii/) | [AlgoMonster #52](https://algo.monster/liteproblems/52) | Hard | Variant of 51 — count only, ideal for bitmasks |
| 60 | [Permutation Sequence](https://leetcode.com/problems/permutation-sequence/) | [AlgoMonster #60](https://algo.monster/liteproblems/60) | Hard | Variant of 46 — k-th permutation via the factorial number system |
| 77 | [Combinations](https://leetcode.com/problems/combinations/) | [AlgoMonster #77](https://algo.monster/liteproblems/77) | Medium | ⭐ Shape 3 template and drill — forward start index with a feasibility bound |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | [AlgoMonster #78](https://algo.monster/liteproblems/78) | Medium | ⭐ Shape 1 template and drill — include/exclude and bitmask enumeration |
| 79 | [Word Search](https://leetcode.com/problems/word-search/) | [AlgoMonster #79](https://algo.monster/liteproblems/79) | Medium | ⭐ 🧩 Worked — grid backtracking with in-place mark/restore |
| 90 | [Subsets II](https://leetcode.com/problems/subsets-ii/) | [AlgoMonster #90](https://algo.monster/liteproblems/90) | Medium | ⭐ 🧩 Worked — sort + same-level duplicate skip |
| 93 | [Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) | [AlgoMonster #93](https://algo.monster/liteproblems/93) | Medium | Drill — four bounded segments |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | [AlgoMonster #131](https://algo.monster/liteproblems/131) | Medium | ⭐ Drill — cut-point backtracking with a palindrome table |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) | [AlgoMonster #139](https://algo.monster/liteproblems/139) | Medium | Backtracking → memo example — state is `startIndex` |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | Variant of 79 — flood fill with no undo |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | [AlgoMonster #212](https://algo.monster/liteproblems/212) | Hard | ⭐ Drill — Trie-pruned grid DFS |
| 216 | [Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) | [AlgoMonster #216](https://algo.monster/liteproblems/216) | Medium | Drill — fixed-size combinations from 1–9 |
| 241 | [Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) | [AlgoMonster #241](https://algo.monster/liteproblems/241) | Medium | Drill — divide and conquer at each operator |
| 282 | [Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) | [AlgoMonster #282](https://algo.monster/liteproblems/282) | Hard | Drill — carry the last operand for `×` precedence |
| 301 | [Remove Invalid Parentheses](https://leetcode.com/problems/remove-invalid-parentheses/) | [AlgoMonster #301](https://algo.monster/liteproblems/301) | Hard | Variant of 22 — BFS / backtracking to minimum removals |
| 473 | [Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) | [AlgoMonster #473](https://algo.monster/liteproblems/473) | Medium | Drill — four buckets with descending sort and symmetry pruning |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | [AlgoMonster #518](https://algo.monster/liteproblems/518) | Medium | Variant of 39 — count ways with DP instead of listing |
| 698 | [Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) | [AlgoMonster #698](https://algo.monster/liteproblems/698) | Medium | ⭐ Drill — bucket filling with a `used`-bitmask memo |
| 842 | [Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) | [AlgoMonster #842](https://algo.monster/liteproblems/842) | Medium | Drill — choose the first two terms; the rest are forced |
| 932 | [Beautiful Array](https://leetcode.com/problems/beautiful-array/) | [AlgoMonster #932](https://algo.monster/liteproblems/932) | Medium | Drill — divide-and-conquer construction from odd/even halves |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [14 · Graphs — Advanced](14-graphs-advanced.md) | [README](README.md) | [16 · Greedy Algorithms](16-greedy.md) |
