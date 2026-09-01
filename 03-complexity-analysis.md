# 03 · Complexity Analysis

> **Complexity is the language interviews are conducted in.** Every design decision
> you make in [the framework](02-problem-solving-framework.md) is justified by a
> complexity claim, and every claim will be probed. This chapter makes you able to
> *derive* a bound rather than recall one — including the awkward cases (amortised,
> recursive, expected-vs-worst) where most candidates get vague and lose points.

**In this chapter:**
[Why it matters](#1-why-it-actually-matters) ·
[The notations](#2-the-notations-o-omega-theta) ·
[Deriving a bound](#3-deriving-a-bound-mechanically) ·
[The complexity zoo](#4-the-complexity-zoo-with-a-feel-for-scale) ·
[Recursive complexity](#5-recursive-complexity-trees-and-the-master-theorem) ·
[Amortised analysis](#6-amortised-analysis) ·
[Space complexity](#7-space-complexity-including-the-part-everyone-forgets) ·
[Constraints → algorithm](#8-reading-constraints-backwards) ·
[Operation reference](#9-complexity-of-every-operation-you-will-use) ·
[Mistakes](#10-the-mistakes-that-cost-points) ·
[Drills](#11-drills)

---

## 1. Why it actually matters

Three distinct reasons, and only the first is obvious:

1. **It tells you if your idea is viable** — *before* you spend 15 minutes coding it.
2. **It is the vocabulary of the optimisation step.** "This is O(n²) because I rescan
   the window" is simultaneously the diagnosis and the fix.
3. **It is directly scored.** Stating time *and* space unprompted, with a
   justification, is a checkbox on the rubric. Saying "it's O(n) I think" is not.

> 💡 **The single most useful skill here** is going *backwards*: reading `n ≤ 10⁵`
> and concluding "the intended solution is O(n log n)". That inference alone
> eliminates most wrong directions before you take them. See
> [§8](#8-reading-constraints-backwards).

### Reusable question-decoding box

Complexity analysis starts with the contract, not the loops. Use this before
choosing an algorithm:

| Decode field | What to record |
|---|---|
| **Given inputs** | Independent sizes (`n`, `m`, `V`, `E`, value range), data shape, mutability |
| **Expected answer** | Value/index/count/collection, plus one tiny input → output |
| **Constraints / guarantees** | Maximum sizes, sortedness, uniqueness, value bounds, number of queries |
| **Clues** | *all pairs*, *contiguous*, *many queries*, *stream*, *minimum feasible* |
| **Target complexity** | Candidate bounds that fit the largest case, including body and I/O costs |
| **First safe move** | Write the obvious correct method and count its operations before optimising |

> Keep sizes separate until the end. A loop over `n` items nested inside a loop
> over `m` items is O(n·m), not automatically O(n²).

---

## 2. The notations: O, Omega, Theta

| Notation | Means | Plain English | Interview usage |
|----------|-------|---------------|-----------------|
| **O(f)** | Upper bound | "grows *no faster than* f" | What you almost always say |
| **Ω(f)** | Lower bound | "grows *at least as fast as* f" | Used for "you can't do better than…" arguments |
| **Θ(f)** | Tight bound | "grows *exactly like* f" | The precise thing you usually mean by O |

Formally, `T(n) = O(f(n))` means there exist constants `c > 0` and `n₀` such that
`T(n) ≤ c·f(n)` for all `n ≥ n₀`. Two consequences worth internalising:

- **Constants are dropped.** `3n + 100` is O(n). *(But see the warning in §10 —
  constants can still decide whether you pass.)*
- **Only the dominant term survives.** `n² + 1000n + 10⁶` is O(n²).

```mermaid
flowchart LR
    A["T(n) = 3n² + 50n + 200"] --> B["drop constants:<br/>n² + n + 1"]
    B --> C["keep dominant term:<br/>Θ(n²)"]
```

⚠️ **Technically**, saying "bubble sort is O(n³)" is *true* (O is only an upper
bound) but it is a bad answer. Interviewers expect the **tight** bound. When they
ask "what's the complexity?", answer with Θ even though you'll say the letter O.

### Best / average / worst — and "expected"

| Case | Meaning | Where it matters |
|------|---------|------------------|
| **Best** | Luckiest input | Almost never useful; don't lead with it |
| **Average** | Averaged over *inputs*, assuming a distribution | Hash tables (O(1) average lookup) |
| **Worst** | Adversarial input | What you should default to quoting |
| **Expected** | Averaged over the algorithm's *own randomness* | Randomised quicksort, quickselect, skip lists |

The last distinction is a genuinely good follow-up answer:

> *"Randomised quickselect is **expected** O(n) — the expectation is over my random
> pivot choices, not over the input, so no adversary can force the bad case by
> choosing the input. Its worst case is still O(n²), which is why median-of-medians
> exists if you need a worst-case guarantee."*

**Beginner contract — reporting a bound.**

1. Name the input sizes: “`n` numbers and `m` queries.”
2. Choose the case: default to **worst case** unless you explicitly mean average,
   expected, or amortised.
3. Count the dominant work and state the tight growth class.
4. Report auxiliary space separately, including recursion.
5. Give one reason, not just a label.

Example: two full scans of an `n`-element array perform about `2n` visits. The
expected report is: **Θ(n) time and Θ(1) extra space, because the scans are
sequential, not nested.** Saying only “O(n)” is less useful because it hides both
the tightness and the reason.

Use **O** for a safe upper bound, **Ω** for a lower-bound argument, and **Θ** when
the upper and lower growth rates match. The common pitfall is mixing cases:
“hash lookup is O(1)” normally means average/expected behavior, not an
unqualified worst-case guarantee.

---

## 3. Deriving a bound mechanically

You don't need intuition. You need four rules.

### Rule 1 — Sequential code adds (so the max wins)

```kotlin
for (x in a) { /* O(1) */ }        // O(n)
for (x in a) { /* O(1) */ }        // O(n)
// total: O(n) + O(n) = O(2n) = O(n)

sortedArray = a.sorted()           // O(n log n)
for (x in sortedArray) { /* O(1) */ }  // O(n)
// total: O(n log n) + O(n) = O(n log n)   ← the larger term dominates
```

### Rule 2 — Nested loops multiply

```kotlin
for (i in 0 until n)               // n iterations
    for (j in 0 until m)           // × m iterations
        doWork()                   // × O(1)
// O(n · m)
```

⚠️ **But count the *actual* iterations, not the loop nesting depth.** This is where
people go wrong:

```kotlin
for (i in 0 until n)
    for (j in i until n)  // n, then n-1, then n-2, ...
        doWork()
// total = n + (n-1) + ... + 1 = n(n+1)/2 = O(n²)   ← still quadratic
```

```kotlin
var j = 0
for (i in 0 until n) {
    while (j < n && cond()) j++    // j NEVER resets
}
// O(n) total, NOT O(n²) — j advances at most n times across the whole run.
// This is the two-pointer / sliding-window argument. Say it out loud.
```

> 🎯 **The tell**: if an inner pointer never resets, the nested loop is **linear**,
> not quadratic. This one insight is why [sliding window](06-two-pointers-and-sliding-window.md)
> and [monotonic stack](09-stacks-and-queues.md) are O(n) despite looking O(n²).

### Rule 3 — Halving gives a log

```kotlin
var i = n
while (i > 0) { i /= 2 }     // O(log n) — n → n/2 → n/4 → … → 1
```

Any process that multiplies or divides the remaining work by a constant factor runs
`log n` times. That's binary search, heap sift-down, and the depth of a balanced
tree.

**Log base doesn't matter in O-notation** — `log₂ n` and `log₁₀ n` differ by a
constant factor. But say "log base 2" when describing a mechanism, because it
communicates the *halving*.

### Rule 4 — The cost of the body counts

The most common error in the room:

```kotlin
// 👎 Looks O(n). Is O(n²).
val result = mutableListOf<String>()
for (i in 0 until n) {
    result.add(s.substring(0, i))   // substring is O(i), not O(1)!
}
```

```kotlin
// 👎 Looks O(n). Is O(n²).
var out = ""
for (c in s) { out += c }           // string concat copies the whole string each time
```

```kotlin
// 👍 O(n)
val sb = StringBuilder()
for (c in s) { sb.append(c) }       // amortised O(1) per append
```

Other body costs that are silently non-constant: `list.removeAt(0)` (O(n)),
`list.contains(x)` (O(n)), `set.toList()` (O(n)), copying an array into a result
(O(n)), `PriorityQueue.remove(obj)` (O(n)), comparing two strings (O(L)).

### The general procedure

```mermaid
flowchart TD
    A["Read the code"] --> B["For each loop:<br/>how many iterations,<br/>as a function of n?"]
    B --> C["For the body:<br/>is it really O(1)?<br/>check hidden copies"]
    C --> D["Multiply nested,<br/>add sequential"]
    D --> E["Recursive?<br/>→ recurrence + tree §5"]
    E --> F["Any structure that<br/>resizes/pops-once?<br/>→ amortised §6"]
    F --> G["Drop constants,<br/>keep dominant term"]
```

For a nested-looking two-pointer loop, make the **movement budget** visible:

```mermaid
flowchart LR
    S["start<br/>i=0, j=0"] --> O["outer advances i<br/>at most n times"]
    O --> I["inner advances j<br/>at most n times TOTAL<br/>because j never resets"]
    I --> L["operation ledger<br/>n outer + n inner + O(1) each"]
    L --> T["T(n) ≤ c1*n + c2*n + c3"]
    T --> R["Θ(n), not Θ(n²)"]
```

The diagram is a proof obligation: if `j` can move backwards or reset for every
`i`, the `n`-movement budget is false and the linear conclusion no longer follows.

**Numbered procedure for non-recursive code:**

1. Give every independent input its own symbol (`n`, `m`, `L`).
2. Count each loop's actual iterations. Do not infer the answer from indentation.
3. Multiply work that is truly nested; add work that runs one phase after another.
4. Multiply by the cost of the body, including copies, hashing, sorting, and
   output construction.
5. Simplify only at the end: remove constants and lower-order terms.

Small trace: if phase A scans `n` items, phase B sorts them, and phase C scans
again, the ledger is `n + n log n + n`. The expected result is **Θ(n log n)**.
An alternative implementation that uses counting sort may be Θ(n+k), but only
when keys lie in a small range of size `k`. The pitfall is replacing a real body
cost with O(1) because the source line looks short.

---

## 4. The complexity zoo, with a feel for scale

| Class | Name | Typical source | n = 10 | n = 1,000 | n = 10⁶ |
|-------|------|----------------|--------|-----------|---------|
| **O(1)** | constant | hash lookup, array index, math formula | 1 | 1 | 1 |
| **O(log n)** | logarithmic | binary search, heap push, balanced-BST op | 3 | 10 | 20 |
| **O(√n)** | root | trial division to √n, sqrt decomposition | 3 | 32 | 1,000 |
| **O(n)** | linear | one scan, two pointers, BFS/DFS | 10 | 10³ | 10⁶ |
| **O(n log n)** | linearithmic | sorting, heap-based sweeps, divide & conquer | 33 | 10⁴ | 2×10⁷ |
| **O(n²)** | quadratic | all pairs, simple 2-D DP | 100 | 10⁶ | **10¹²** ❌ |
| **O(n³)** | cubic | Floyd–Warshall, interval DP, matrix multiply | 1,000 | **10⁹** ❌ | ❌ |
| **O(2ⁿ)** | exponential | all subsets, naive recursion | 1,024 | ❌ | ❌ |
| **O(n!)** | factorial | all permutations, brute-force TSP | 3.6×10⁶ | ❌ | ❌ |

```mermaid
flowchart LR
    A["O(1)"] --> B["O(log n)"] --> C["O(√n)"] --> D["O(n)"] --> E["O(n log n)"] --> F["O(n²)"] --> G["O(n³)"] --> H["O(2ⁿ)"] --> I["O(n!)"]
```

> 💡 **The rule of thumb**: a modern judge or interview machine does roughly **10⁸
> simple operations per second** (order-of-magnitude; JVM with boxing can be several
> times slower, tight `IntArray` loops several times faster). Use it to sanity-check,
> never as a precise budget.

### Making it visceral

For **n = 10⁶**:

| Complexity | Operations | Feels like |
|---|---|---|
| O(log n) | 20 | instant |
| O(n) | 10⁶ | ~10 ms — instant |
| O(n log n) | 2×10⁷ | ~0.2 s — fine |
| O(n √n) | 10⁹ | ~10 s — too slow |
| O(n²) | 10¹² | ~3 hours — hopeless |

**That gap between O(n log n) and O(n²)** — 0.2 seconds versus 3 hours — is the
entire reason this subject exists.

---

## 5. Recursive complexity: trees and the Master Theorem

### Method 1 — Draw the recursion tree (use this in interviews)

Write the recurrence, then count: **how much work per level × how many levels**.

Use this four-step method:

1. Write `T(n)` as **recursive calls + non-recursive work**.
2. Draw two or three levels and total the work on each level.
3. Count the number of levels until the base case.
4. Sum the level costs, then separately report maximum recursion depth for space.

**Merge sort:** `T(n) = 2T(n/2) + O(n)`

```mermaid
flowchart TD
    A["n"] --> B["n/2"]
    A --> C["n/2"]
    B --> D["n/4"]
    B --> E["n/4"]
    C --> F["n/4"]
    C --> G["n/4"]
```

| Level | Nodes | Work per node | Work at level |
|-------|-------|---------------|---------------|
| 0 | 1 | n | n |
| 1 | 2 | n/2 | n |
| 2 | 4 | n/4 | n |
| … | … | … | n |
| log₂n | n | 1 | n |

**log n levels × n work each = O(n log n).** ✅

For `n = 8`, the levels contain subproblems `8`, then `4+4`, then
`2+2+2+2`. Each non-leaf level still merges a total of 8 elements. There are
`log₂8 = 3` merge levels, so the expected total is `3 × 8`, or Θ(n log n).
The recursion stack follows only one branch at a time, so its depth is Θ(log n),
not Θ(n).

**Naive Fibonacci:** `T(n) = T(n−1) + T(n−2) + O(1)` — a tree of depth n where each
node has ~2 children, giving roughly `2ⁿ` nodes. (The precise bound is
O(φⁿ) ≈ O(1.618ⁿ), and saying that is a nice touch.) Memoising collapses it to
**O(n)** because there are only n distinct subproblems — this is the entire idea of
[dynamic programming](17-dynamic-programming.md).

### Method 2 — The Master Theorem

For `T(n) = a·T(n/b) + f(n)` with `a ≥ 1`, `b > 1`, compare `f(n)` against
`n^(log_b a)`:

1. Read `a` as the number of recursive calls and `b` as the shrink factor.
2. Compute the leaf-growth term `n^(log_b a)`.
3. Compare `f(n)` with that term.
4. Use the matching case only if the recurrence has the required form.

| Case | Condition | Result | Intuition |
|------|-----------|--------|-----------|
| **1** | `f(n) = O(n^(log_b a − ε))` | `Θ(n^(log_b a))` | Leaves dominate |
| **2** | `f(n) = Θ(n^(log_b a))` | `Θ(n^(log_b a) · log n)` | Every level costs the same |
| **3** | `f(n) = Ω(n^(log_b a + ε))` and regularity holds | `Θ(f(n))` | The root dominates |

| Recurrence | log_b a | Case | Result | Example |
|---|---|---|---|---|
| `T(n) = 2T(n/2) + O(n)` | 1 | 2 | **O(n log n)** | Merge sort |
| `T(n) = 2T(n/2) + O(1)` | 1 | 1 | **O(n)** | Tree traversal |
| `T(n) = T(n/2) + O(1)` | 0 | 2 | **O(log n)** | Binary search |
| `T(n) = T(n/2) + O(n)` | 0 | 3 | **O(n)** | Quickselect (best case) |
| `T(n) = 2T(n/2) + O(n log n)` | 1 | — | **O(n log² n)** | *(gap case — Master Theorem doesn't apply)* |
| `T(n) = 8T(n/2) + O(n²)` | 3 | 1 | **O(n³)** | Naive matrix multiply |
| `T(n) = 7T(n/2) + O(n²)` | ≈2.807 | 1 | **O(n^2.807)** | Strassen |

> 🎤 **Interview reality:** you will rarely be asked to *apply* the Master Theorem by
> name, but you will often be asked "why is merge sort n log n?" The **recursion
> tree** answer — "log n levels, n work per level" — is the one that lands. Know the
> theorem so you're not surprised; use the tree to explain.

**When to use which method.** Prefer a recursion tree when you can see level
costs; use the Master Theorem for standard equal-size divide-and-conquer; use
unrolling when the input shrinks by one or the recurrence does not fit the
theorem. A common pitfall is forcing `T(n-1)` into the Master Theorem—it requires
subproblems of size `n/b`, not `n-1`.

### Method 3 — Substitution / unrolling

For non-standard recurrences, unroll a few terms and find the pattern:

`T(n) = T(n−1) + n` → `n + (n−1) + (n−2) + … + 1` = **O(n²)**
`T(n) = T(n−1) + 1` → **O(n)** *(and note: O(n) stack depth too)*
`T(n) = 2T(n−1) + 1` → **O(2ⁿ)** *(Towers of Hanoi, subsets)*
`T(n) = n·T(n−1)` → **O(n!)** *(permutations)*

The steps are: expand two or three times, identify the resulting sum/product,
stop at the base case, then bound the expression. For
`T(n)=T(n-1)+n`, expansion gives `n+(n-1)+...+1`; the expected result is
`n(n+1)/2 = Θ(n²)`. Unrolling is slower than the Master Theorem on standard
divide-and-conquer, but it works on more recurrence shapes.

### Complexity of backtracking

Count the **leaves** of the decision tree, then multiply by the work per leaf:

| Problem | Decision tree | Complexity |
|---|---|---|
| All subsets of n items | 2 choices per item | **O(n · 2ⁿ)** — 2ⁿ subsets, O(n) to copy each |
| All permutations of n items | n! orderings | **O(n · n!)** |
| Combinations C(n, k) | C(n,k) leaves | **O(k · C(n,k))** |
| [N-Queens](https://leetcode.com/problems/n-queens/) | n choices per row, heavily pruned | **O(n!)** upper bound; far better in practice |

Beginner procedure:

1. Count choices at each depth.
2. Count the maximum depth.
3. Bound the number of leaves.
4. Add work done at each node and the cost of copying each completed answer.
5. Report stack/path space separately from the size of the returned answers.

For subsets of `[a,b]`, the decision trace has two choices per item
(exclude/include), so it returns `[ ], [a], [b], [a,b]`: `2² = 4` leaves.
Generating the choices is Θ(2ⁿ); materialising every length-up-to-`n` list costs
Θ(n·2ⁿ). Memoisation is an alternative only when different branches reach the
same reusable state. Pruning helps runtime in practice but does not improve the
worst-case bound unless you can prove how many branches it removes.

⚠️ **Don't forget the copy cost.** `result.add(current.toList())` inside a backtracker
is O(n) per solution, not O(1) — which is exactly why subsets is `n · 2ⁿ` and not
`2ⁿ`.

---

## 6. Amortised analysis

**Amortised** = the average cost per operation over a *worst-case sequence* of
operations. It is not the same as average-case: there's no probability involved and
no assumption about the input. It's a guarantee.

This matters because several structures you use constantly have an occasional
expensive operation that is *paid for* by many cheap ones.

### The canonical proof: dynamic array append

Use a hypothetical growable array that **doubles** its capacity when full. The
doubling copy is O(n). So is `add()` O(n)? Java/Kotlin JVM `ArrayList` actually
grows by roughly 1.5×, but that is still geometric and has the same amortised proof.
`MutableList` itself is an interface; this section is specifically about an
array-backed implementation such as `ArrayList`.

**No — it's amortised O(1).** Here's the aggregate argument:

Starting from capacity 1, inserting `n` elements triggers copies of the old
capacities `1, 2, 4, 8, …`, each strictly smaller than `n`. The total copy work is:

```
1 + 2 + 4 + 8 + … + largest old capacity < n  <  2n
```

That's a geometric series, so **total work for n appends is O(n)**, giving
**O(1) amortised per append**. ✅

```mermaid
flowchart LR
    A["append ×1<br/>copy 1"] --> B["append ×2<br/>copy 2"] --> C["append ×4<br/>copy 4"] --> D["append ×8<br/>copy 8"] --> E["…sum &lt; 2n"]
```

For capacities `1 → 2 → 4 → 8`, appending five values has per-operation costs
`1, 2, 3, 1, 5` if a write costs 1 and each resize copies the old elements.
One append costs Θ(n), but the five-app sequence costs 12, which is still linear
in the number of appends. The expected conclusion is **Θ(1) amortised append,
Θ(n) worst case for one unlucky append**.

To prove an amortised bound:

1. Choose a whole sequence of operations, not a random input.
2. Count how many times one item can cause expensive work.
3. Sum that work across the sequence.
4. Divide by the number of operations.

Aggregate counting is usually simplest. The accounting method below is an
alternative proof of the same guarantee. The pitfall is calling amortised
analysis “average case”; no probability assumption is involved.

> 💡 **Why *doubling* specifically?** Growing by a constant amount (say +10) gives
> resizes at 10, 20, 30, … and total copy work `10 + 20 + … + n = O(n²)` — an
> arithmetic series, so **O(n) amortised per append**. Multiplicative growth is what
> makes the series geometric and therefore bounded. This is a genuinely common
> follow-up; the answer is "geometric series converges, arithmetic doesn't."

### The accounting (banker's) method

Charge each cheap operation slightly more than it costs and save the surplus as
"credit" to pay for the rare expensive one.

**Two-stack queue** ([09 · Stacks & Queues](09-stacks-and-queues.md)): `push` onto
stack A; `pop` moves everything from A to B when B is empty, then pops from B. A
single `pop` can be O(n) — but **each element is moved from A to B at most once in
its lifetime**. Charge 4 units at push: push to A, later pop from A, push to B, and
the final pop from B. Every unit of work is then prepaid. **O(1) amortised.**

### Where amortised bounds show up

| Structure / technique | Operation | Amortised | Why |
|---|---|---|---|
| Dynamic array | append | O(1) | Doubling → geometric series |
| Hash map | insert | O(1) | Rehash amortised over insertions |
| Two-stack queue | pop | O(1) | Each element transferred once |
| [Monotonic stack](09-stacks-and-queues.md) | per element | O(1) | Pushed once, popped once |
| [Sliding window](06-two-pointers-and-sliding-window.md) | per element | O(1) | Each pointer only moves right |
| [Union-Find](20-advanced-data-structures.md) | find/union | O(α(n)) ≈ O(1) | Path compression + union by rank |
| [Binary heap](12-heaps-and-priority-queues.md) | build (heapify) | O(n) total | Most nodes are shallow |

> 🎤 **The follow-up:** *"Is that worst case?"* The honest answer for a monotonic
> stack is: *"a single step can be O(n) if it pops everything, but across the whole
> run each index is pushed once and popped at most once, so the total is O(n) and
> the amortised per-element cost is O(1)."* Say **both halves** of that sentence.

---

## 7. Space complexity, including the part everyone forgets

Space complexity is **auxiliary space**: extra memory your algorithm allocates
beyond the input.

Audit it in this order:

1. Fixed scalars and indices.
2. Containers whose size grows with input.
3. Temporary copies made by library calls.
4. Maximum recursion depth × per-call state.
5. Required output, stated separately by convention.

Example: recursive DFS on a chain of `n` nodes has Θ(n) stack space; iterative DFS
replaces that with an explicit Θ(n) stack. The alternative avoids JVM stack
overflow but does **not** change the asymptotic memory bound. A common pitfall is
calling recursion “free” because no collection was allocated in the source.

| Source | Counts? | Note |
|--------|---------|------|
| Input array | ❌ usually not | You didn't allocate it — but say so explicitly |
| Output array | ⚠️ by convention often excluded | State your convention: *"O(1) auxiliary, excluding the O(n) output"* |
| Extra arrays/maps/sets | ✅ | The obvious part |
| **Recursion call stack** | ✅ **and it's the one people forget** | Depth × frame size |
| Sorting | ✅ | Depends on the algorithm — see below |

### The recursion stack is real memory

```kotlin
fun dfs(node: TreeNode?) {
    if (node == null) return
    dfs(node.left)
    dfs(node.right)
}
```

This is **O(h)** space where `h` is the tree height — **O(log n)** for a balanced
tree, **O(n)** for a degenerate chain. Saying "O(1) space, it's just recursion" is
wrong and interviewers catch it.

⚠️ **Practical JVM consequence:** the default thread stack overflows at roughly
10⁴ frames. With `n = 10⁵` a linear-depth recursion (a path graph, a skewed tree, a
long linked list) will `StackOverflowError`. The interview-safe answers are: convert
to an explicit stack, or note the risk aloud and say you'd increase the stack size in
production.

### Space of common sorts

| Sort | Auxiliary space | Note |
|---|---|---|
| Merge sort (array) | O(n) | The merge buffer |
| Merge sort (linked list) | O(log n) | Recursion only — no buffer needed |
| Quicksort | O(log n) | Recursion depth, if you recurse on the smaller side |
| Heapsort | O(1) | Fully in place |
| Counting sort | O(k) | k = value range |
| Kotlin `IntArray.sort()` | O(log n) | Dual-pivot quicksort |
| Kotlin `sortedBy` / `Array<T>.sort()` | O(n) | TimSort |

### The time–space trade-off, stated well

> *"I can do this in O(n) time with O(n) space using a hash set, or in O(n log n)
> time with O(1) extra space by sorting in place. Which do you prefer? If memory is
> the binding constraint I'd sort; otherwise the hash set is better."*

That sentence is worth real points. It shows you know there *is* a trade-off and
that the right answer depends on context.

---

## 8. Reading constraints backwards

⭐ **The highest-leverage table in this guide.** The constraints tell you the
intended solution.

Use constraints as an elimination process:

1. Multiply the largest independent sizes.
2. Reject candidates that clearly exceed the operation budget.
3. Use value/alphabet/order guarantees to identify cheaper operations.
4. Compare remaining algorithms on memory, worst-case guarantees, and constants.
5. Recheck hidden costs such as output size and string length.

Example: with `n = 100,000`, all pairs mean about `10¹⁰` checks, so Θ(n²) is out.
Sorting at about `n log₂n ≈ 1.7×10⁶` comparisons remains plausible, and a hash
scan is even cheaper if extra memory and average-case hashing are acceptable.

| Constraint on n | Target complexity | Likely technique |
|---|---|---|
| n ≤ 10–12 | O(n!) | Permutations, brute-force TSP, [backtracking](15-recursion-and-backtracking.md) |
| n ≤ 20–25 | O(2ⁿ) or O(2ⁿ·n) | Subsets, [bitmask DP](17-dynamic-programming.md), meet-in-the-middle |
| n ≤ 100 | O(n³) or O(n⁴) | [Floyd–Warshall](14-graphs-advanced.md), interval DP, MCM |
| n ≤ 500 | O(n³) | 3 nested loops, DP on pairs with an inner loop |
| n ≤ 2,000–5,000 | O(n²) | 2-D DP, all pairs, LCS/edit distance |
| n ≤ 10⁵ | **O(n log n)** | [Sort](08-sorting-and-intervals.md), [heap](12-heaps-and-priority-queues.md), [binary search](07-binary-search.md), [segment tree](20-advanced-data-structures.md), [Dijkstra](14-graphs-advanced.md) |
| n ≤ 10⁶ | **O(n)** or O(n log n) | [Two pointers](06-two-pointers-and-sliding-window.md), [prefix sums](04-arrays-and-strings.md), counting, [hashing](05-hashing.md), sieve |
| n ≤ 10⁷–10⁸ | O(n) with a small constant | Single tight pass, `IntArray` only, no boxing |
| Huge numeric/search range supplied compactly—not 10⁹ materialized items | O(log range) or O(1) | [Binary search on the answer](07-binary-search.md), math/closed form, matrix exponentiation |

**Other coded messages in constraints:**

| You see | It probably means |
|---|---|
| `1 ≤ nums[i] ≤ n` | Cyclic sort, index-as-hash, or negation marking ([04](04-arrays-and-strings.md)) |
| "answer modulo 10⁹+7" | Counting DP or combinatorics — the count is huge ([19](19-math-and-number-theory.md)) |
| "lowercase English letters" | A 26-slot array beats a HashMap; or a 26-bit bitmask ([18](18-bit-manipulation.md)) |
| "the array is sorted" | [Two pointers](06-two-pointers-and-sliding-window.md) or [binary search](07-binary-search.md) — the sortedness is *given* for a reason |
| "in-place" / "O(1) extra space" | Pointer manipulation, XOR, index marking, in-place reversal |
| "return any valid answer" | No tie-breaking/optimisation may be needed, but greedy still requires a proof; backtracking may still be necessary |
| "the graph may contain cycles" | Use visited/visiting state for traversal or cycle detection; topological sorting applies only after establishing a DAG (or to detect that no order exists) |
| "weights can be negative" | Not Dijkstra → [Bellman–Ford](14-graphs-advanced.md) |
| "stream" / "you cannot store all input" | [Heap](12-heaps-and-priority-queues.md), reservoir sampling, or a sketch structure |
| very large `k` but small `n` | The answer likely cycles — find the period |

> 🎯 **Use this in the room.** *"n is up to 10⁵ and I need to consider pairs, so an
> O(n²) approach is out. That points me at sorting, a hash map, or binary search."*
> You have just narrowed the search space out loud, which is exactly the behaviour
> the problem-solving axis rewards.

Here is that elimination as a decision trace for `n = 100,000`:

```mermaid
flowchart TD
    C["n = 100,000<br/>budget roughly 10^7–10^8 simple ops"] --> A{"candidate"}
    A -->|"all pairs: ~10^10"| N["reject O(n²)"]
    A -->|"sort: ~1.7*10^6 comparisons"| S["keep O(n log n)"]
    A -->|"one scan / hash / pointers: ~10^5"| L["prefer O(n) when valid"]
    A -->|"binary search × scan: n log R"| B["keep if feasibility is monotone"]
    N --> Q["ask what repeated pair work<br/>can be indexed or ordered"]
    S --> V["verify constants + space"]
    L --> V
    B --> V
```

### Worked constraint decode: many immutable range sums

**Problem (paraphrased).** Given an integer array and many inclusive `[l, r]`
queries, return the sum for every requested range. The array never changes.

**Expected result.** For `a = [3,-1,4,2]` and queries `[[0,2],[1,3]]`, return
`[6,5]`.

| Question decoding | Extracted information |
|---|---|
| **Given inputs** | `n` integers and `q` index ranges |
| **Expected answer** | One sum per query, preserving query order |
| **Constraints / guarantees** | Suppose `n,q ≤ 200,000`; queries are valid; no updates |
| **Clues** | *many queries*, same immutable array, overlapping ranges |
| **Target complexity** | Near O(n+q); O(n·q) can reach `4×10¹⁰` additions |
| **First safe move** | Sum `a[l..r]` separately for each query |

**Approach comparison.**

| Approach | Time | Space | Decision |
|---|---:|---:|---|
| Scan each queried range | O(n·q) worst case | O(1) extra | Correct baseline; eliminated by constraints |
| Build a prefix sum once | O(n+q) | O(n) | Best fit for immutable data |
| Fenwick/segment tree | O((n+q) log n) | O(n) | Unnecessary unless updates are interleaved |

**Algorithm steps.**

1. Build a leading-zero prefix array.
2. For each query `[l,r]`, subtract `prefix[l]` from `prefix[r+1]`.
3. Store each result in the same order as the queries.

The repeated work is summing the same prefixes. Store
`prefix[i] = a[0] + ... + a[i-1]`; then every shared prefix cancels:
`sum(l..r) = prefix[r+1] - prefix[l]`.

```kotlin
fun rangeSums(a: IntArray, queries: Array<IntArray>): LongArray {
    val prefix = LongArray(a.size + 1)
    for (i in a.indices) {
        prefix[i + 1] = prefix[i] + a[i]
    }

    return LongArray(queries.size) { qi ->
        val l = queries[qi][0]
        val r = queries[qi][1]
        prefix[r + 1] - prefix[l]
    }
}
```

**Correctness idea.** `prefix[r+1]` contains every value through `r`;
`prefix[l]` contains exactly the values before `l`. Subtracting removes those
earlier values and leaves precisely `a[l..r]`.

**Code/state walkthrough.** Building from `[3,-1,4,2]` changes `prefix` as
`[0] → [0,3] → [0,3,2] → [0,3,2,6] → [0,3,2,6,8]`. Query `[1,3]`
reads `prefix[4] - prefix[1] = 8 - 3 = 5`. `LongArray` protects the accumulated
sum even though each input element is an `Int`.

**Complexity.** O(n+q) time and O(n) auxiliary space, plus O(q) required output.
The lower bound is Ω(n+q): the algorithm must read the array and every query.

---

## 9. Complexity of every operation you will use

### Data structures

| Structure | Access | Search | Insert | Delete | Space | Kotlin/JVM type |
|---|---|---|---|---|---|---|
| Array | O(1) | O(n) | O(n) | O(n) | O(n) | `IntArray`, `Array<T>` |
| Dynamic array | O(1) | O(n) | O(1)* | O(n) | O(n) | `ArrayList`, `MutableList` |
| Singly linked list | O(n) | O(n) | O(1)† | O(1)¶ | O(n) | custom `ListNode` |
| Doubly linked list | O(n) | O(n) | O(1)† | O(1)† | O(n) | `LinkedList` |
| Stack / Deque | O(1) ends | O(n) | O(1)* | O(1)* | O(n) | `ArrayDeque` |
| Hash map / set | — | O(1) avg, O(n) worst‡ | O(1) avg | O(1) avg | O(n) | `HashMap`, `HashSet` |
| Balanced BST | O(log n) | O(log n) | O(log n) | O(log n) | O(n) | `TreeMap`, `TreeSet` |
| Binary heap | O(1) peek | O(n) | O(log n) | O(log n) pop | O(n) | `PriorityQueue` |
| Trie | — | O(L) | O(L) | O(L) | O(Σ·N·L) | custom |
| Union-Find | — | O(α(n)) | — | — | O(n) | custom |
| Segment tree | — | O(log n) | O(log n) | O(log n) | O(n) | custom |
| Fenwick (BIT) | — | O(log n) | O(log n) | — | O(n) | custom |
| Sparse table | — | O(1)§ | — | — | O(n log n) | custom |

\* amortised · † given a pointer to the node · ‡ O(log n) worst in Java 8+ once a
bucket treeifies · § idempotent operations only (min/max/gcd), no updates ·
¶ **singly**-linked delete is O(1) only at the head or given the *predecessor* —
deleting an arbitrary node you hold a pointer to is O(n), because you must find
the node before it · L = key length · α = inverse Ackermann (≤ 4 for any realistic n)

### Algorithms

| Algorithm | Time | Space | Note |
|---|---|---|---|
| Linear search | O(n) | O(1) | |
| [Binary search](07-binary-search.md) | O(log n) | O(1) | Requires sorted / monotone |
| [Merge sort](08-sorting-and-intervals.md) | O(n log n) | O(n) | Stable, guaranteed |
| Quicksort | O(n log n) avg, **O(n²) worst** | O(log n) expected, O(n) worst | O(log n) worst only with smaller-side recursion + larger-side iteration |
| Heapsort | O(n log n) | O(1) | Unstable |
| Counting sort | O(n + k) | O(k) | Small integer range only |
| Radix sort | O(d(n + k)) | O(n + k) | Fixed-width keys |
| Quickselect | **O(n) expected**, O(n²) worst | O(1) | k-th element |
| Heapify (build heap) | **O(n)** | O(1) | Not O(n log n) — see §6 |
| [BFS / DFS](13-graphs-fundamentals.md) | O(V + E) | O(V) | |
| [Topological sort](13-graphs-fundamentals.md) | O(V + E) | O(V) | DAG only |
| [Dijkstra](14-graphs-advanced.md) (lazy binary heap) | O((V + E) log V) | O(V + E) | Non-negative weights; stale heap entries |
| Bellman–Ford | O(V·E) | O(V) | Handles negative edges |
| Floyd–Warshall | O(V³) | O(V²) | All pairs |
| Kruskal | O(E log E) | O(V) | Sort + union-find |
| Prim (lazy heap) | O(E log V) | O(V + E) | Stale/candidate heap entries |
| [KMP](20-advanced-data-structures.md) | O(n + m) | O(m) | String matching |
| [Sieve of Eratosthenes](19-math-and-number-theory.md) | O(n log log n) | O(n) | |
| Fast exponentiation | O(log n) | O(1) | |
| [0/1 knapsack DP](17-dynamic-programming.md) | O(n·W) | O(W) | **Pseudo-polynomial** |
| [LCS / edit distance](17-dynamic-programming.md) | O(n·m) | O(min(n,m)) | |
| [LIS](17-dynamic-programming.md) | O(n log n) | O(n) | Patience/binary-search version |

> ⚠️ **"Pseudo-polynomial"** is a great word to know. 0/1 knapsack is O(n·W), which
> looks polynomial — but `W` is a *value*, and its size in bits is log W, so the
> runtime is exponential in the input *length*. That's why knapsack is NP-hard
> despite the DP. Dropping this term in an interview is a genuine differentiator.

---

## 10. The mistakes that cost points

| # | Mistake | Reality |
|---|---------|---------|
| 1 | "Two nested loops ⇒ O(n²)" | Not if the inner pointer never resets — that's O(n) |
| 2 | Forgetting the recursion stack in space | O(h) minimum; O(n) for a skewed tree |
| 3 | Ignoring the cost of the loop body | `substring`, `+=` on strings, `removeAt(0)`, `contains` on a list |
| 4 | Quoting hash map as O(1) worst case | It's O(1) **average**; worst is O(n) (O(log n) after treeify) |
| 5 | Saying heapify is O(n log n) | It's **O(n)** — most nodes are near the bottom |
| 6 | Forgetting the copy in backtracking | Subsets is O(n·2ⁿ), not O(2ⁿ) |
| 7 | Saying quicksort is O(n log n) flatly | Average/expected; worst case is O(n²) |
| 8 | Confusing average-case with expected | Average is over inputs; expected is over the algorithm's randomness |
| 9 | Dropping constants that matter | O(n) with a 64× constant can lose to O(n log n). Mention it when it's real |
| 10 | Not counting the output space | Say your convention explicitly |
| 11 | Using n for two different things | In graphs, be explicit: **V** and **E**, not "n" |
| 12 | Forgetting the input-reading cost | If you must read all input, you cannot beat O(n) |
| 13 | Sorting inside a loop | O(n² log n) sneaks in easily |
| 14 | Assuming `k` is small | If k can equal n, "O(n log k)" is "O(n log n)" |
| 15 | Ignoring string length | Comparing strings is O(L); a `HashSet<String>` hashes in O(L) |

> ⚠️ **Mistake 9 deserves emphasis.** Big-O deliberately hides constants, and on
> LeetCode/Codeforces those constants sometimes decide TLE. A `HashMap<Int, Int>`
> boxes every key and value and can be 5–20× slower than an `IntArray` of the same
> asymptotic complexity. When an interviewer asks *"would this pass?"*, the answer
> may be about constants, not asymptotics — and noticing that is a senior signal.

---

## 11. Drills

Analyse each. Answers below — cover them first.

```kotlin
// A
fun a(n: Int): Int {
    var count = 0
    var i = 1L
    while (i < n.toLong()) { count++; i *= 2 }
    return count
}

// B
fun b(nums: IntArray): Int {
    var total = 0
    for (i in nums.indices)
        for (j in i until nums.size)
            total += nums[j]
    return total
}

// C
fun c(s: String): List<String> {
    val out = mutableListOf<String>()
    for (i in s.indices)
        for (j in i + 1..s.length)
            out.add(s.substring(i, j))
    return out
}

// D
fun d(nums: IntArray, target: Int): Boolean {
    val seen = HashSet<Int>()
    for (x in nums) { if (target - x in seen) return true; seen.add(x) }
    return false
}

// E
fun e(nums: IntArray): Int {
    var left = 0; var best = 0; var sum = 0
    for (right in nums.indices) {
        sum += nums[right]
        while (sum > 100) { sum -= nums[left]; left++ }
        best = maxOf(best, right - left + 1)
    }
    return best
}

// F
fun f(n: Int): Int = if (n <= 1) n else f(n - 1) + f(n - 2)

// G
fun g(grid: Array<IntArray>): Int {
    var count = 0
    for (r in grid.indices)
        for (c in grid[0].indices)
            if (grid[r][c] == 1) { count++; dfsFlood(grid, r, c) }
    return count
}

// H
fun h(words: List<String>): Map<String, List<String>> =
    words.groupBy { String(it.toCharArray().sortedArray()) }
```

<details>
<summary><b>Answers</b></summary>

| | Time | Space | Reasoning |
|---|---|---|---|
| **A** | O(log n) | O(1) | `i` doubles each step → log₂ n iterations |
| **B** | O(n²) | O(1) | n + (n−1) + … + 1 = n(n+1)/2 |
| **C** | **O(n³)** | O(n³) | O(n²) substrings × O(n) to build each. ⚠️ The classic trap — the body isn't O(1). Total output size is also Θ(n³) characters |
| **D** | O(n) avg | O(n) | One pass, O(1) average hash ops. For the shown current-JVM `HashSet<Int>`, treeified collision bins give a pessimistic O(n log n) total; an abstract chained hash table can degrade to O(n²) |
| **E** | **O(n)** | O(1) | `left` never resets — it advances at most n times *in total*, so the nested while is amortised O(1) |
| **F** | O(φⁿ) ≈ O(1.618ⁿ) | O(n) | Exponential tree; space is the O(n) recursion depth. Memoise → O(n)/O(n) |
| **G** | O(R·C) | O(R·C) | Each cell visited once by the scan and once by a flood fill; space is the recursion stack in the worst case (all land) |
| **H** | O(N·L log L) | O(N·L) | N words × sorting each length-L word. ⚠️ Sorting per word is the hidden cost — a 26-count key would make it O(N·L) |

</details>

---

## 🎤 How interviewers probe complexity

| Question | What to say |
|---|---|
| *"What's the time complexity?"* | The bound **plus the reason**: *"O(n) — each index enters and leaves the stack at most once."* |
| *"And space?"* | Every allocation, **including the recursion stack**, and your convention on output space |
| *"Is that the worst case?"* | Distinguish worst / average / amortised / expected explicitly |
| *"Can you do better?"* | Either the next upgrade, or a lower-bound argument: *"we must examine every element, so Ω(n) is a floor."* |
| *"Why is heapify O(n)?"* | Most nodes are shallow: `Σ (n/2^(h+1))·h` converges to O(n) |
| *"Why does the dynamic array double?"* | Geometric series → O(1) amortised; constant growth gives an arithmetic series → O(n) amortised |
| *"Would this pass with n = 10⁶?"* | Do the arithmetic out loud against the ~10⁸ ops/sec heuristic, and mention constants (boxing, allocation) if relevant |

---

➡️ Foundations done. Next: **[04 · Arrays & Strings](04-arrays-and-strings.md)** —
or jump to **[21 · Pattern Recognition](21-pattern-recognition.md)** if you want the
decision engine first.

---

## 📚 References & further reading

**Deep dives**
- [Big-O notation (Wikipedia)](https://en.wikipedia.org/wiki/Big_O_notation) — the formal O / Θ / Ω definitions behind the intuition used here.
- [Master theorem (Wikipedia)](https://en.wikipedia.org/wiki/Master_theorem_%28analysis_of_algorithms%29) — closed-form solver for divide-and-conquer recurrences `T(n) = aT(n/b) + f(n)`.
- [Amortized analysis (Wikipedia)](https://en.wikipedia.org/wiki/Amortized_analysis) — aggregate, accounting and potential methods behind every "O(1) amortised" claim.
- [Best, worst and average case (Wikipedia)](https://en.wikipedia.org/wiki/Best,_worst_and_average_case) — the distinctions interviewers push on right after you state a bound.

**Lectures & proofs**
- [MIT 6.006 · Introduction to Algorithms](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/) — full lectures on computation models and asymptotic analysis.
- [Sedgewick · Analysis of Algorithms](https://algs4.cs.princeton.edu/14analysis/) — the empirical doubling method for measuring order of growth in practice.
- *CLRS*, ch. 3–4 — the canonical asymptotics + recurrence reference (the substitution method in full).

**Quick reference**
- [Big-O Cheat Sheet](https://www.bigocheatsheet.com/) — one-glance table of time/space for every structure in this guide.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [02 · Problem-Solving Framework](02-problem-solving-framework.md) | [README](README.md) | [04 · Arrays & Strings](04-arrays-and-strings.md) |
