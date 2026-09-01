# 17 · Dynamic Programming

> **Dynamic programming is not a bag of tricks — it is a single, mechanical
> method** for evaluating a state graph from smaller states. Its cost is the
> number of states times the transition work per state; that may be polynomial,
> pseudo-polynomial, or exponential. This is the
> chapter that decides your Google/Meta/Amazon loop. People fail DP not because
> the problems are hard but because they try to *recall* solutions instead of
> *deriving* them. This chapter teaches the derivation so you can solve a problem
> you have never seen.

**In this chapter:**
[Decode the question](#decoding-a-dp-question) ·
[Two diagnostic questions](#two-diagnostic-questions) ·
[The universal 5-step recipe](#the-universal-5-step-recipe) ·
[Top-down vs bottom-up](#top-down-vs-bottom-up-one-problem-four-forms) ·
[How to find the state](#how-to-find-the-state) ·
[Complexity of DP](#complexity-of-dp--states--work-per-state) ·
[Family 1 · Linear / 1-D](#family-1--linear--1-d-dp) ·
[Family 2 · Knapsack](#family-2--the-knapsack-family) ·
[Family 3 · 2-D grid](#family-3--2-d-grid-dp) ·
[Family 4 · Two-sequence / string](#family-4--two-sequence--string-dp) ·
[Family 5 · Palindrome](#family-5--palindrome-dp) ·
[Family 6 · Interval / MCM](#family-6--interval--mcm-style-dp) ·
[Family 7 · Bitmask](#family-7--bitmask-dp) ·
[Family 8 · Tree](#family-8--tree-dp) ·
[Family 9 · Digit](#family-9--digit-dp) ·
[Family 10 · State machine / stocks](#family-10--dp-on-state-machines--the-stock-family) ·
[Space optimisation](#space-optimisation-as-a-technique) ·
[Reconstructing the solution](#reconstructing-the-actual-solution) ·
[When DP is wrong](#when-dp-is-the-wrong-tool) ·
[Kotlin specifics](#-kotlin-specifics-for-dp) ·
[Debugging checklist](#-a-dp-debugging-checklist) ·
[Problem set](#-problem-set--dynamic-programming)

---

## Decoding a DP question

Before naming a recurrence, translate the prompt into a contract. The last three
columns are the important ones: they tell you whether a compact reusable state
exists, how large its table can be, and which implementation is safest to derive
first.

| Inputs | Output | Guarantees / constraints | Extracted clues | State / candidate-space implications | Target complexity | First safe approach |
|---|---|---|---|---|---|---|
| indexable sequence, local moves | count of ways | `n` is moderate; answers fit stated type | “how many ways”, choices partition by the last move | one state per prefix/index; combine predecessors with `+` | usually `O(n · choices)` | write the recursive “last move” equation, then memoise |
| items + capacity/budget | min/max/feasible subset | each item once or reusable; capacity bounded | “at most W”, “choose items”, “minimum coins” | state needs `(item, remaining)`; reuse decides loop direction | `O(nW)` pseudo-polynomial | 2-D memo first; roll to 1-D only after proving direction |
| grid + allowed moves | paths or best path value | moves are directional; obstacles/costs given | “right/down”, “reach bottom-right” | cell is a state; edges reveal dependency order | `O(rows · cols)` | memoise `(r,c)`, then tabulate in dependency order |
| two strings/sequences | length, count, or edit cost | order preserved; lengths often `≤ 10³` | “subsequence”, “transform”, “match prefixes” | state is usually two prefix lengths `(i,j)` | `O(nm)` | define exactly what prefixes `i,j` mean before coding |
| interval / choose a split | min/max over an ordering | `n` small enough for cubic work | “parenthesise”, “burst/cut last”, interacting neighbours | `O(n²)` ranges, often `O(n)` split choices each | `O(n³)` | recursion on `(left,right)` and enumerate the final split |
| bounded flags/resources | count/optimise under rules | small `k`, mask, tight flag, holding state | “at most k”, “which used”, “cannot act tomorrow” | every fact that changes future legality becomes a dimension | states × transitions | memoised state machine; compress only after invariants are clear |

```mermaid
flowchart TD
    A["Read the contract"] --> B["List choices at one decision"]
    B --> C["Record only facts that affect future choices"]
    C --> D["State sentence: dp[...] means ..."]
    D --> E["Write recurrence and bases"]
    E --> F{"Dependencies point where?"}
    F -->|"smaller indices"| G["tabulate forward"]
    F -->|"larger indices"| H["tabulate backward"]
    F -->|"shorter ranges"| I["tabulate by increasing length"]
    G --> J["read answer, then consider rolling space"]
    H --> J
    I --> J
```

**Sanity check.** If two histories map to the same proposed state but allow
different future moves, the state is missing information. If no state repeats,
memoisation cannot improve the search.

### Beginner contract map for the chapter

Use this as a first-pass audit before reading the detailed sections.

| Topic | What / when | Why it works | Safe steps | Tiny example | Complexity / alternatives | Main pitfalls |
|---|---|---|---|---|---|---|
| recursion → memo → table | repeated choices lead to repeated states | caching makes each distinct state run once | write brute recurrence, add memo, derive dependency order, then roll | Fibonacci repeats `f(n-2)` | states × transitions; divide-and-conquer if states do not repeat | tabulating before the state sentence is clear |
| linear DP | one index and a small look-back window | the last decision reduces to nearby prefixes | define “ending at” or “first `i`”, seed smallest prefixes, sweep | stairs: `dp[i-1]+dp[i-2]` | usually `O(n)`; greedy may collapse the state | returning `dp[n-1]` when the answer is `max(dp)` |
| knapsack | choose items under a bounded resource | take/skip separates item choice from remaining capacity | identify reuse and objective; initialise; choose capacity direction | partition asks for sum `total/2` | `O(nW)`; meet-in-the-middle for small `n`, huge `W` | forward loop accidentally reuses a 0/1 item |
| grid DP | directional movement through cells | paths to a cell partition by their previous cell | draw incoming arrows, seed border/start, sweep with the arrows | unique paths uses up + left | `O(rows·cols)`; graph shortest path if movement is general | obstacle cells must reset rolling state to zero |
| two-sequence DP | compare/transform two ordered sequences | prefixes isolate the last pair of characters | define prefix lengths, initialise empty row/column, fill both axes | LCS match uses diagonal + 1 | `O(nm)`; automata/greedy for special patterns | mixing character index with prefix length |
| palindrome DP | decisions depend on both ends of a range | matching ends reduce to the inside range | use `(i,j)`, fill short ranges before long ones | `"aba"` reads state for `"b"` | `O(n²)`; centre expansion saves space for substrings | confusing substring with subsequence |
| interval DP | choose a split/last event inside a range | fixing the split makes independent shorter ranges | use open/closed interval consistently; iterate by length | Burst Balloons chooses the last burst | often `O(n³)`; greedy only with a proof | iterating raw indices before shorter ranges exist |
| bitmask DP | state must remember exactly which small items were used | one bit compactly stores each yes/no fact | define bit meaning, enumerate transitions to unused bits | TSP state `(mask,last)` | `O(2^n·poly(n))`; backtracking may prune better | attempting it when `n` is too large |
| tree DP | each child reports a small summary to its parent | subtrees are independent once parent choice is fixed | decide returned tuple, recurse children, combine once | robber returns `(take,skip)` | `O(n)`; rerooting for answers at every root | returning too little information |
| digit DP | count huge numeric ranges with digit rules | equal prefixes share the same remaining choices | use `(pos,tight,started,propertyState)` and range subtraction | `[0,20]` no equal neighbours → 20 | digits × states × 10; brute force is an oracle for small bounds | zero contract and leading zeros |
| state-machine DP | a few legal modes change after each event | each transition captures every legal previous mode | draw states/arrows, set impossible bases to `-∞`, sweep events | stock uses `cash` and `hold` | `O(n·states)`; greedy for unrestricted special cases | in-place updates reading today's value by accident |
| space/reconstruction | reduce memory after correctness is established | only live dependency layers must remain | identify dependency window; keep full parents if output path is needed | grid keeps one row | often table → one row; Hirschberg can reconstruct LCS in less space | rolling away information needed to reconstruct |

---

## Two diagnostic questions

Treat these as **two diagnostic questions, not an if-and-only-if definition**.
A valid DP needs a state whose answer can be composed from already-solved states.
Repeated states make memoisation valuable, but repetition is not required:
bottom-up DP on a DAG and post-order tree DP often evaluate each state exactly
once.

### Requirement 1 — a valid state recurrence

**In one line.** The answer for a state can be built from answers to smaller
states without needing history that the state forgot.

Formally: if you fix one decision (the first step, the last item, the split
point), the remaining problem is a smaller instance of the *same* problem, and the
global optimum uses the optimum of that smaller instance. You never have to
"regret" a subproblem's optimal choice.

### 🧠 Why it works — the cut-and-paste argument

Optimal substructure is proved by **exchange / cut-and-paste**: assume the global
optimum contains a *sub*-solution that is **not** optimal for its subproblem. Then
cut it out, paste in the true optimum for that subproblem — the total only
improves (or ties). That contradicts the assumption that we started at the global
optimum. Therefore the global optimum *must* be built from sub-optima. This is the
same skeleton you use to justify greedy (see
[16 · Greedy](16-greedy.md)), but DP does not need the *greedy
choice* to be locally forced — it tries **all** first choices and takes the best.
For counting or feasibility DP, replace “optimal” with “complete”: the recurrence
must represent every valid smaller case exactly as intended.

### Diagnostic 2 — do states overlap?

**In one line.** A naive recursion solves the *same* subproblem many times.

If you draw the recursion tree and the *same* argument tuple appears in more than
one place, you have overlap — and memoisation reduces work to “number of reachable
states × transition work”. That result is **not necessarily polynomial**: bitmask
DP still has exponentially many distinct states. If every state is reached once,
memoisation adds no speedup, but a dependency-ordered computation may still be
described and implemented as DP.

### One property without the other

| Problem | Optimal substructure? | Overlapping subproblems? | Verdict |
|---|---|---|---|
| **Fibonacci** `f(n)=f(n-1)+f(n-2)` | trivially | ✅ `f(n-2)` computed twice | **DP** (or matrix power) |
| **Merge sort** | ✅ sorted halves merge to sorted whole | ❌ each slice is unique | Usually called **divide & conquer**; a memo adds nothing |
| **DAG path problem** | ✅ topological predecessors determine each node | not required | **DP on a DAG**; each vertex may be evaluated once |
| **Tree DP** | ✅ child summaries combine at the parent | not required | **DP on a tree**; post-order visits each node once |
| **Longest simple path, state = vertex only** | ❌ visited vertices affect legal future moves | states collide incorrectly | **Invalid state**, not evidence that all DP is impossible |
| **Longest simple path, state = `(mask, vertex)`** | ✅ mask records visited vertices | many subset states | Exact subset DP exists in `O(2ⁿ·n²)`, still exponential as expected for an NP-hard problem |
| **0/1 Knapsack** | ✅ | ✅ `(i, capacity)` repeats | **DP** |

💡 **The longest-simple-path distinction is the one to remember.** `dp[v]` is
insufficient because two paths ending at `v` can have different visited sets and
therefore different legal continuations. Adding `mask` repairs the state, but
creates exponentially many states. “NP-hard” means no polynomial algorithm is
known; it does not mean an exact exponential DP cannot exist.

### How to check the recurrence and state graph (out loud)

1. **Substructure test.** Say: *"Suppose I fix the last decision — the last item I
   take, the last index I stop at, the last cut. Is the rest of the problem the
   same problem on a smaller input?"* If yes, and combining sub-answers is cheap,
   you have substructure.
2. **State-graph test.** Identify the states and dependency edges. If calls repeat,
   memoise; if dependencies form a natural DAG/tree order, compute each state once
   in that order. No repetition is required.
3. **The tell.** Phrases like *"count the number of ways"*, *"minimum / maximum
   cost to..."*, *"is it possible to reach..."*, *"longest / shortest ...
   subsequence"*, plus **small, bounded parameters** (an index, a remaining
   capacity, a count of transactions) are the fingerprint of DP.

```mermaid
flowchart TD
    A["New problem"] --> B{"Fix the last<br/>decision — is the<br/>rest the SAME<br/>problem, smaller?"}
    B -- no --> C["Not DP.<br/>Try greedy / graph /<br/>divide-and-conquer"]
    B -- yes --> D{"Do subproblems<br/>REPEAT in the<br/>recursion tree?"}
    D -- no --> E["Memo buys nothing.<br/>Could still be tree / DAG DP<br/>or divide-and-conquer"]
    D -- yes --> F["Memoise or tabulate.<br/>Apply the 5-step recipe"]
```

---

## The universal 5-step recipe

**This recipe is the spine of the whole chapter.** Every worked problem below is
solved with these exact five steps, in this order, verbatim. Internalise the
*steps*, not the solutions — that is the entire transfer goal of this guide.

| Step | Question you answer | Output |
|---|---|---|
| **1. State** | What does `dp[i][j]` **mean**, in one English sentence? | A precise definition |
| **2. Recurrence** | How does a state depend on **smaller** states? | The transition equation |
| **3. Base cases** | What are the smallest states whose value is known outright? | Seed values |
| **4. Iteration order** | In what order do I fill states so dependencies come first? | Loop directions |
| **5. Answer** | Which state (or aggregate) is the final answer? | The return + reconstruction |
| **6. Optimise space** *(optional)* | Do I need the whole table, or only a window? | Rolling array / variables |

### Step 1 — Define the state (the hardest step)

The state is a **description of a subproblem** compressed into a few integers. The
golden rule:

> 💡 **`dp[state]` must be a self-contained answer: everything you need to finish
> the job from here is captured by the state's coordinates.** If two different
> histories lead to the same state coordinates but *should* give different future
> answers, your state is missing a dimension.

Write the meaning as an **English sentence with the word "the"**, e.g. *"`dp[i]` is
**the** maximum money robbable from houses `0..i`."* If you cannot finish that
sentence cleanly, you do not yet have the state.

### Step 2 — Write the recurrence

Express `dp[state]` as a function of *strictly smaller* states. You do this by
**enumerating the choices at this state** and combining:

- **Optimisation** (min/max): `dp[s] = best over choices c of ( cost(c) + dp[s']) `.
- **Counting**: `dp[s] = sum over choices c of dp[s']`.
- **Feasibility** (boolean): `dp[s] = OR over choices c of dp[s']`.

The recurrence *is* "try every first/last decision and defer the rest to a smaller
subproblem". That is optimal substructure made concrete.

### Step 3 — Base cases

The **smallest** subproblems, answered without recursion: empty string, zero
capacity, single element, a range of length 1. ⚠️ Getting base cases wrong is the
#1 source of off-by-one DP bugs. Derive them by plugging the smallest input into
your Step-1 sentence, **not** by pattern-matching another problem.

### Step 4 — Iteration order (derive it, don't guess)

For bottom-up (tabulation) you must fill a state **only after all states it depends
on are already filled**. You *derive* the order directly from the recurrence:

> **Rule.** Look at the recurrence. For each dimension, note whether `dp[i]`
> depends on **smaller** indices (`i-1`, `i-2`) or **larger** ones (`i+1`). If it
> depends on smaller → iterate that dimension **increasing**. If it depends on
> larger → iterate **decreasing**. If it depends on both directions (rare, e.g.
> some interval DP), iterate by **increasing sub-length** instead of by index.

This mechanical rule removes all guessing. Dungeon Game iterates **backwards**
purely because its recurrence reads `dp[i][j]` from `dp[i+1][j]` and `dp[i][j+1]`
— larger indices. Interval DP iterates by length because `dp[i][j]` depends on
`dp[i][k]` and `dp[k+1][j]`, which are *shorter* ranges.

### Step 5 — Read off the answer

The answer is a specific cell (`dp[n]`), an aggregate (`max(dp)`, `sum(dp)`), or
requires a **reconstruction walk** (see
[Reconstructing the actual solution](#reconstructing-the-actual-solution)). Decide
this from your Step-1 sentence: if `dp[i]` means "using the first `i`", the answer
is usually `dp[n]`; if it means "ending exactly at `i`", the answer is usually
`max over i of dp[i]`.

### Step 6 — Optimise space (only after it works)

If `dp[i]` depends only on `dp[i-1]` (and maybe `dp[i-2]`), you never need the full
array — keep a rolling window. Do this **last**, and never at the cost of a
reconstruction you still need. Details in
[Space optimisation as a technique](#space-optimisation-as-a-technique).

---

## Top-down vs bottom-up: one problem, four forms

There are two ways to execute the recurrence, and they compute *exactly the same
values*:

- **Top-down (memoisation).** Write the natural recursion, then cache results in a
  memo keyed by the state. Lazy: only reachable states are computed.
- **Bottom-up (tabulation).** Fill a table from base cases up in dependency order.
  Eager: every state in the table is computed.

| Aspect | Top-down (memo) | Bottom-up (table) |
|---|---|---|
| How you write it | brute-force recursion **+ cache** | loops filling an array |
| Which states computed | only **reachable** ones (can be fewer) | **all** in range |
| Iteration order | handled automatically by recursion | **you** must get it right (Step 4) |
| Constant factor | function-call + hashing overhead | tight array loops, faster |
| Space optimisation | awkward (call stack) | easy (rolling arrays) |
| Recursion-depth risk | ⚠️ `StackOverflowError` for deep chains (`n≈10⁵`) | none |
| Ease under pressure | ✅ **usually easier to derive** | needs the order figured out |
| Reconstruction | via memo + re-walk | via table + parent pointers |

### 💡 The single most useful piece of DP advice

> **Write the brute-force recursion first, then add a memo. It is nearly impossible
> to write the correct table straight away under interview pressure.** The
> recursion makes the *recurrence* and *base cases* obvious; the memo is a
> two-line mechanical add-on; and only *then*, if asked for `O(1)` space or if
> recursion depth is a risk, convert to a table. Interviewers respect a clean
> memoised solution just as much as a table.

### The mechanical transformation — House Robber (LC 198)

We now take **one** problem from brute force → memoised → tabulated →
space-optimised, so you can *see* it is a mechanical pipeline, not four separate
insights.

**Problem.** Given `nums` (money in each house), you cannot rob two adjacent
houses. Maximise the money robbed.

**Small contract example.** `nums = [2, 7, 9, 3, 1]` → **12**, by taking
`2 + 9 + 1`. From the question we infer that order is fixed, each house is a
take/skip choice, and taking `i` changes the next legal index to `i+2`; therefore
the complete future is determined by the current index alone.

**Apply the recipe once, up front:**

1. **State.** `rob(i)` = the max money robbable from the suffix `nums[i..n-1]`.
2. **Recurrence.** At house `i` you either **skip** it (`rob(i+1)`) or **take** it
   (`nums[i] + rob(i+2)`): `rob(i) = max(rob(i+1), nums[i] + rob(i+2))`.
3. **Base cases.** `rob(i) = 0` for `i >= n` (no houses left).
4. **Iteration order.** `rob(i)` needs *larger* indices `i+1`, `i+2` → fill `i`
   **decreasing** from `n-1` to `0`.
5. **Answer.** `rob(0)`.

**Form A — brute-force recursion** (exponential, `O(2ⁿ)`):

```kotlin
fun rob(nums: IntArray): Int {
    fun go(i: Int): Int {
        if (i >= nums.size) return 0                 // base case
        return maxOf(go(i + 1),                      // skip house i
                     nums[i] + go(i + 2))            // rob house i
    }
    return go(0)
}
```

The recursion tree for `go(i)` re-computes `go(i+2)` from both `go(i)` and
`go(i+1)` → **overlapping subproblems**. That is the cue to memoise.

**Form B — top-down memoisation** (`O(n)` time, `O(n)` space + call stack). We add
**one array** and **two lines**:

```kotlin
fun rob(nums: IntArray): Int {
    val memo = IntArray(nums.size) { -1 }            // -1 = "not computed"
    fun go(i: Int): Int {
        if (i >= nums.size) return 0
        if (memo[i] != -1) return memo[i]            // cache hit
        val best = maxOf(go(i + 1), nums[i] + go(i + 2))
        memo[i] = best                               // cache store
        return best
    }
    return go(0)
}
```

⚠️ Use a sentinel that **cannot be a real answer**. Money is `>= 0`, so `-1` is
safe. If `0` were a legal "not computed" marker you would recompute forever or
return wrong values — for problems where `0` is a valid answer, use a `Boolean[]`
"seen" array or `Int.MIN_VALUE`.

**Form C — bottom-up tabulation** (`O(n)` time, `O(n)` space, no recursion). The
memo array *becomes* the `dp` array; the recursion *becomes* a loop in the Step-4
order (decreasing `i`), and the base cases *become* the initial cells:

```kotlin
fun rob(nums: IntArray): Int {
    val n = nums.size
    if (n == 0) return 0
    val dp = IntArray(n + 2)                         // dp[n] = dp[n+1] = 0 (base)
    for (i in n - 1 downTo 0) {                      // Step-4 order: decreasing
        dp[i] = maxOf(dp[i + 1], nums[i] + dp[i + 2])
    }
    return dp[0]
}
```

**Form D — space optimised** (`O(n)` time, **`O(1)` space**). `dp[i]` only ever
reads `dp[i+1]` and `dp[i+2]` — a window of two. Replace the array with two
variables:

```kotlin
fun rob(nums: IntArray): Int {
    var ahead1 = 0                                   // dp[i+1]
    var ahead2 = 0                                   // dp[i+2]
    for (i in nums.indices.reversed()) {
        val cur = maxOf(ahead1, nums[i] + ahead2)    // dp[i]
        ahead2 = ahead1
        ahead1 = cur
    }
    return ahead1                                    // dp[0]
}
```

**Rolling-state walkthrough — `[2,7,9,3,1]`.** The loop runs right-to-left because
`dp[i]` reads `dp[i+1]` and `dp[i+2]`.

| `i`, value | `ahead1 = dp[i+1]` | `ahead2 = dp[i+2]` | skip | take | `cur = dp[i]` |
|---|---:|---:|---:|---:|---:|
| 4, 1 | 0 | 0 | 0 | 1 | 1 |
| 3, 3 | 1 | 0 | 1 | 3 | 3 |
| 2, 9 | 3 | 1 | 3 | 10 | 10 |
| 1, 7 | 10 | 3 | 10 | 10 | 10 |
| 0, 2 | 10 | 10 | 10 | 12 | **12** |

### 🤔 The four forms in plain English

| Form | What changed vs the previous form | Cost |
|---|---|---|
| **A. Recursion** | the raw recurrence, nothing cached | `O(2ⁿ)` time |
| **B. + Memo** | added a `-1`-initialised array and *store/lookup* | `O(n)` time, `O(n)` space |
| **C. Table** | flipped recursion into a loop in dependency order | `O(n)` time, `O(n)` space, no stack |
| **D. Rolling** | replaced the array with 2 variables (window size 2) | `O(n)` time, `O(1)` space |

**Read it as one sentence:** *the only real intellectual work is A (the
recurrence); B, C and D are mechanical rewrites that trade recursion for iteration
and then shrink the memory.* Practise this pipeline until it is reflex — most
"hard" DP is just a bigger version of this same four-step slide.

---

## How to find the state

Finding the state is 80% of DP. Here are the practical heuristics, in the order you
should try them.

### Heuristic 1 — "What varies as I recurse?"

Write the brute-force recursion first. **Every parameter that changes between
recursive calls is a state dimension.** In House Robber the only thing that changed
was the index `i` → 1-D state. In knapsack, both the index `i` *and* the remaining
capacity `c` change → 2-D state `(i, c)`.

### Heuristic 2 — "What would I need to know to finish the job from here?"

Stand at a partial solution and ask what information about the *past* the *future*
decisions actually depend on. That set of facts, minimised, is your state.

- Deciding the next stock action? You need **which day** and **whether you
  currently hold a share** → `(day, holding)`.
- Placing the next queen? You need **which columns / diagonals are already used** →
  a bitmask.
- Everything else about the past is **irrelevant** and must be dropped, or your
  state explodes.

### Heuristic 3 — the "index + resource remaining" shape

A huge fraction of interview DP has the shape **`dp[i][r]` = best answer
considering the first `i` items with `r` units of a resource left** (capacity,
budget, number of transactions, steps, deletions). If you see a bound like *"at
most k ..."* or *"with a budget of W"*, that bound is almost always a state
dimension.

### Heuristic 4 — add a dimension when a constraint is carried

When a constraint threads through the recursion, it becomes a coordinate:

| Constraint carried | Extra dimension | Example problem |
|---|---|---|
| "at most **k** transactions" | `t` in `0..k` | Best Time to Buy/Sell Stock IV |
| "**cooldown** of one day" | a state-machine state | Stock with Cooldown |
| "remaining **capacity** W" | `c` in `0..W` | 0/1 Knapsack |
| "which items are **used**" | a **bitmask** | TSP, k-subset partition |
| "must / must not be **tight** to N" | a `tight` boolean | Digit DP |
| "current **run length / parity**" | a small counter | many string DPs |

### 🧠 Why minimality matters

If your state carries *more* than the future needs, two equivalent situations look
different and you compute redundant states (slow, but still correct). If it carries
*less* than the future needs, two genuinely different situations collide and you
get **wrong answers**. **Aim for the smallest set of facts that makes the future
independent of the past** — this is exactly the Markov property.

---

## Complexity of DP = states × work per state

> **Memorise this formula. Say it out loud in every DP interview.**
>
> **Time = (number of distinct states) × (work done per state, i.e. the number of
> choices in the transition).**
> **Space = (number of states you must keep) — often reducible with a rolling
> window.**

This is the operational definition to use. DP is not synonymous with polynomial
time: TSP has exponentially many subset states, knapsack is pseudo-polynomial in
capacity, and tree/DAG DP may be linear even though a naive traversal never
repeats a state.

Everything follows from it:

| Problem | #states | work / state | Time | Space (naive → optimised) |
|---|---|---|---|---|
| [House Robber](https://leetcode.com/problems/house-robber/) | `n` | `O(1)` (2 choices) | `O(n)` | `O(n)` → `O(1)` |
| 0/1 Knapsack | `n·W` | `O(1)` | `O(nW)` | `O(nW)` → `O(W)` |
| [Coin Change](https://leetcode.com/problems/coin-change/) | `amount` | `O(coins)` | `O(amount·coins)` | `O(amount)` |
| LCS | `n·m` | `O(1)` | `O(nm)` | `O(nm)` → `O(min(n,m))` |
| [Edit Distance](https://leetcode.com/problems/edit-distance/) | `n·m` | `O(1)` | `O(nm)` | `O(nm)` → `O(m)` |
| Interval DP (MCM, Burst Balloons) | `n²` | `O(n)` (split point) | `O(n³)` | `O(n²)` |
| Bitmask (TSP) | `2ⁿ·n` | `O(n)` | `O(2ⁿ·n²)` | `O(2ⁿ·n)` |
| Digit DP | `digits·states·2` | `O(10)` | `O(digits·states·10)` | small |

💡 When an interviewer asks "can you do better?", the answer is almost always
**"reduce the number of states"** (find a smaller state) or **"reduce work per
state"** (precompute a prefix sum, use a monotonic deque, binary-search the
transition). LIS from `O(n²)` to `O(n log n)` is exactly "reduce work per state
from `O(n)` to `O(log n)`".

## Family 1 · Linear / 1-D DP

**Shape.** State is a single index `dp[i]`; each state looks back a *constant*
number of steps (`i-1`, `i-2`, or a bounded window). This is the gateway family and
the most common in phone screens.

```mermaid
flowchart LR
    D0["dp[0]"] --> D1["dp[1]"] --> D2["dp[2]"] --> D3["dp[3]"] --> D4["dp[i]"]
    D2 -. "also feeds" .-> D4
    D3 -. feeds .-> D4
```

*Dependency direction: each cell reads a fixed window just behind it, so you sweep
left→right once.*

### Climbing Stairs (LC 70)

**Recipe.** (1) `dp[i]` = number of distinct ways to reach step `i`. (2) You arrive
from `i-1` (one step) or `i-2` (two steps) → `dp[i] = dp[i-1] + dp[i-2]`. (3)
`dp[0]=1`, `dp[1]=1`. (4) `i` reads smaller indices → increasing. (5) answer
`dp[n]`. This is Fibonacci in disguise.

```kotlin
fun climbStairs(n: Int): Int {
    var a = 1; var b = 1                 // dp[i-2], dp[i-1]
    repeat(n - 1) { val c = a + b; a = b; b = c }
    return b
}
```
**⏱️** `O(n)` time, `O(1)` space. **Variant:** *Min Cost Climbing Stairs (LC 746)* —
same window, but `dp[i] = cost[i] + min(dp[i-1], dp[i-2])`, answer
`min(dp[n-1], dp[n-2])`. **Variant:** steps of size `1..k` → sum of the last `k`,
maintain a running window sum → still `O(n)`.

### House Robber I & II (LC 198, 213)

House Robber I is the running example above. **House Robber II wraps the houses in
a circle** — house `0` and house `n-1` are now adjacent, so you cannot take both.

### 🧠 Why it works — the circular trick

You cannot express "don't take both ends" cleanly in one linear pass. The clean
move: **a circular arithmetic-optimisation over a line is the max of two linear
sub-runs.** Either house `0` is *not* robbed → solve the line `1..n-1`; or house
`n-1` is *not* robbed → solve the line `0..n-2`. In both cases the two ends can
never both be chosen, so the circular constraint is respected, and every valid
selection falls into at least one case. Take the max.

```kotlin
fun rob(nums: IntArray): Int {
    val n = nums.size
    if (n == 1) return nums[0]
    fun robLine(lo: Int, hi: Int): Int {           // inclusive line rob
        var ahead1 = 0; var ahead2 = 0
        for (i in hi downTo lo) {
            val cur = maxOf(ahead1, nums[i] + ahead2)
            ahead2 = ahead1; ahead1 = cur
        }
        return ahead1
    }
    return maxOf(robLine(0, n - 2), robLine(1, n - 1))
}
```
**⏱️** `O(n)` time, `O(1)` space. ⚠️ Handle `n == 1` separately or the two ranges
become empty/negative. **Variant:** *House Robber III (LC 337)* is the same idea on
a **tree** → see [Family 8 · Tree DP](#family-8--tree-dp).

### Decode Ways (LC 91)

**Restate.** `"12"` decodes as `"AB"` (1,2) or `"L"` (12) → count the decodings of a
digit string, where `1..26 → A..Z`.

**Recipe.** (1) `dp[i]` = number of ways to decode the **first `i` characters**
`s[0..i-1]`. (2) The last piece is either **one digit** `s[i-1]` (valid if it is
`1..9`, i.e. not `'0'`) contributing `dp[i-1]`, or **two digits** `s[i-2..i-1]`
(valid if it forms `10..26`) contributing `dp[i-2]`. (3) `dp[0] = 1` (the empty
string has one decoding — the empty one). (4) increasing. (5) `dp[n]`.

```kotlin
fun numDecodings(s: String): Int {
    val n = s.length
    if (s[0] == '0') return 0
    var prev2 = 1                     // dp[i-2]
    var prev1 = 1                     // dp[i-1]  (dp[0]=dp[1]=1 here)
    for (i in 2..n) {
        var cur = 0
        if (s[i - 1] != '0') cur += prev1                         // one-digit
        val two = (s[i - 2] - '0') * 10 + (s[i - 1] - '0')
        if (two in 10..26) cur += prev2                           // two-digit
        prev2 = prev1; prev1 = cur
    }
    return prev1
}
```
**⏱️** `O(n)` time, `O(1)` space. 🐛 The `'0'` cases are the whole difficulty:
`"0"`, `"06"` (leading zero in a pair → invalid), `"100"`. A `'0'` is only legal as
the second digit of `10` or `20`.

### 🤔 Decode Ways dry run — `s = "226"`

| `i` | last 1 digit | last 2 digits | `dp[i-1]` used? | `dp[i-2]` used? | `dp[i]` |
|-----|------|------|------|------|-----|
| 0 | — | — | — | — | `1` |
| 1 | `2` ✓ | — | +1 | — | `1` |
| 2 | `2` ✓ | `22`∈[10,26] ✓ | +1 | +1 | `2` |
| 3 | `6` ✓ | `26`∈[10,26] ✓ | +2 | +1 | `3` |

Answer `dp[3] = 3` → `"BBF"`, `"BZ"`, `"VF"`.

### Word Break (LC 139)

**Restate.** Can `s` be segmented into a sequence of dictionary words?

**Recipe.** (1) `dp[i]` = *is the prefix `s[0..i-1]` fully segmentable?* (boolean).
(2) `dp[i] = OR over j<i of ( dp[j] AND s[j..i-1] ∈ dict )`. (3) `dp[0] = true`
(empty prefix). (4) increasing. (5) `dp[n]`.

```kotlin
fun wordBreak(s: String, wordDict: List<String>): Boolean {
    val words = wordDict.toHashSet()
    val maxLen = wordDict.maxOfOrNull { it.length } ?: 0
    val n = s.length
    val dp = BooleanArray(n + 1); dp[0] = true
    for (i in 1..n) {
        // only look back up to the longest word — a real optimisation
        var j = i - 1
        while (j >= 0 && i - j <= maxLen) {
            if (dp[j] && s.substring(j, i) in words) { dp[i] = true; break }
            j--
        }
    }
    return dp[n]
}
```
**⏱️** The shown code tries at most `L = maxLen` cuts for each endpoint, and each
`substring` creation/hash can cost `O(L)`, so its worst case is **`O(n·L²)`**
time and `O(n + dictionary size)` space. **Trie/index optimisation:**
storing words in a **trie** lets you extend one character at a time from `j`,
finding all dictionary words starting at `j` in `O(reach)` and avoiding repeated
`substring` allocation, giving `O(nL)` character visits. **Variant:**
*Word Break II (LC 140)* asks for **all** segmentations → memoised backtracking
returning `List<String>`; beware exponential output.

### Jump Game (LC 55) — DP vs greedy

**Restate.** `nums[i]` is the max jump length from `i`; can you reach the last
index?

- **DP view.** `dp[i]` = *is index `i` reachable?* `dp[i] = OR over j<i of ( dp[j]
  AND j + nums[j] >= i )`. That is `O(n²)`.
- **Greedy view.** Track the **farthest reachable index** in one pass; if `i` ever
  exceeds it, fail; else answer is `farthest >= n-1`. That is `O(n)`.

```kotlin
fun canJump(nums: IntArray): Boolean {
    var farthest = 0
    for (i in nums.indices) {
        if (i > farthest) return false            // stuck before reaching i
        farthest = maxOf(farthest, i + nums[i])
    }
    return true
}
```

### 💡 When DP is *not* the best tool

Jump Game **has** valid DP, but a greedy pass dominates it (`O(n)` vs `O(n²)`,
`O(1)` vs `O(n)` space). This is the canonical "DP works but greedy is better" case
— see [16 · Greedy](16-greedy.md#jump-game-i--ii) for the exchange-argument proof that
the greedy frontier is optimal. **Recognising when the frontier collapses the state
is a senior signal.** *Jump Game II (LC 45)* (min jumps) is the same frontier idea
counting "levels" — a BFS-flavoured greedy.

### Maximum Subarray / Kadane (LC 53)

**Restate.** Find the contiguous subarray with the largest sum.

### 🧠 Why it works — deriving Kadane as DP

Define `dp[i]` = *the max sum of a subarray that **ends exactly at** index `i`*.
This is the key modelling choice: forcing the subarray to end at `i` makes the
recurrence local. To end at `i` you either **extend** the best subarray ending at
`i-1`, or **start fresh** at `i`:

`dp[i] = max(nums[i], nums[i] + dp[i-1]) = nums[i] + max(0, dp[i-1])`.

The global answer is `max over i of dp[i]` (not `dp[n-1]`, because the best subarray
can end anywhere). Kadane is exactly this recurrence with `dp[i-1]` kept in one
variable.

```kotlin
fun maxSubArray(nums: IntArray): Int {
    var endingHere = nums[0]      // dp[i]
    var best = nums[0]            // max over all dp
    for (i in 1 until nums.size) {
        endingHere = maxOf(nums[i], endingHere + nums[i])
        best = maxOf(best, endingHere)
    }
    return best
}
```
**⏱️** `O(n)` time, `O(1)` space. 🐛 Initialise `best` to `nums[0]`, **not** `0` —
an all-negative array like `[-3,-1,-2]` must return `-1`. **Variant:** *Maximum
Product Subarray (LC 152)* carries **two** states (max and min ending here) because
a negative flips min↔max. **Variant:** to return the indices, remember where the
current run started whenever you "start fresh".

### Longest Increasing Subsequence (LC 300) — two algorithms

**Restate.** Length of the longest strictly increasing (not necessarily contiguous)
subsequence.

**Algorithm A — `O(n²)` DP.** (1) `dp[i]` = *length of the longest increasing
subsequence **ending at** index `i`*. (2) `dp[i] = 1 + max( dp[j] for j<i with
nums[j] < nums[i] )`, or `1` if none. (3) every `dp[i]` starts at `1`. (4)
increasing. (5) `max(dp)`.

```kotlin
fun lengthOfLIS(nums: IntArray): Int {
    val dp = IntArray(nums.size) { 1 }
    var best = 1
    for (i in nums.indices) {
        for (j in 0 until i) if (nums[j] < nums[i]) dp[i] = maxOf(dp[i], dp[j] + 1)
        best = maxOf(best, dp[i])
    }
    return best
}
```

**Algorithm B — `O(n log n)` patience / binary search.** Keep an array `tails`
where `tails[k]` = *the smallest possible tail value of any increasing subsequence
of length `k+1`* seen so far. For each `x`, binary-search the **first** tail `>= x`
and overwrite it (or append if `x` is bigger than all tails).

```kotlin
fun lengthOfLIS(nums: IntArray): Int {
    val tails = ArrayList<Int>()
    for (x in nums) {
        var lo = 0; var hi = tails.size
        while (lo < hi) {                       // lower_bound: first tail >= x
            val mid = (lo + hi) ushr 1
            if (tails[mid] < x) lo = mid + 1 else hi = mid
        }
        if (lo == tails.size) tails.add(x) else tails[lo] = x
    }
    return tails.size
}
```

### ⚠ The `tails` array is **not** the LIS — but its length is correct

This trips everyone up. `tails` is *not* a real subsequence of the input; after
processing `[10, 9, 2, 5, 3, 7]`, `tails` might be `[2, 3, 7]`, which **is** a valid
LIS here, but in general the overwrites can leave values that never co-occur in one
subsequence. **What is invariant, and provably correct, is `tails.size` = the
length of the LIS.** Why: (a) `tails` is always sorted (each length's minimal tail
grows with length); (b) overwriting `tails[k]` with a smaller `x` never *decreases*
any achievable length — it only makes future extensions *easier* while preserving
that a subsequence of length `k+1` ending `≤ x` exists; (c) we append only when `x`
extends the longest chain, so `tails.size` tracks the true maximum length. Use the
`O(n log n)` version when `n` can be `10⁴–10⁵`. Cross-link:
[7 · Binary Search — lower/upper bound](07-binary-search.md#lowerbound--upperbound).
💡 For strictly increasing use `lower_bound` (first `>= x`); for
non-decreasing (allow equal) use `upper_bound` (first `> x`).

### 🤔 LIS `O(n log n)` dry run — `nums = [10, 9, 2, 5, 3, 7, 101, 18]`

| `x` | binary-search slot | action | `tails` after |
|-----|-----|-----|-----|
| 10 | 0 (empty) | append | `[10]` |
| 9 | 0 (`10>=9`) | overwrite | `[9]` |
| 2 | 0 (`9>=2`) | overwrite | `[2]` |
| 5 | 1 (past `2`) | append | `[2,5]` |
| 3 | 1 (`5>=3`) | overwrite | `[2,3]` |
| 7 | 2 (past `3`) | append | `[2,3,7]` |
| 101 | 3 | append | `[2,3,7,101]` |
| 18 | 3 (`101>=18`) | overwrite | `[2,3,7,18]` |

`tails.size = 4` → LIS length is 4 (e.g. `2,3,7,101`). Note the final `tails`
`[2,3,7,18]` is itself a valid LIS here, but that is not guaranteed in general.

### Number of LIS (LC 673) & Russian Doll Envelopes (LC 354)

- **Number of LIS.** Carry a second array `count[i]` alongside `dp[i]`: when
  `dp[j]+1 > dp[i]` reset `count[i] = count[j]`; when `dp[j]+1 == dp[i]` add
  `count[i] += count[j]`. Answer = sum of `count[i]` over all `i` with maximal
  `dp[i]`. `O(n²)`.
- **Russian Doll Envelopes.** Sort by width **ascending**, and for equal widths by
  height **descending** (so two same-width envelopes never nest), then run LIS on
  the **heights**. The descending tie-break is the trick — it forbids stacking
  equal widths while letting the `O(n log n)` LIS do the rest. `O(n log n)`.

### Linear DP recap

| Problem | State `dp[i]` means | Transition | Space opt |
|---|---|---|---|
| Climbing Stairs 70 | #ways to reach step `i` | `dp[i-1]+dp[i-2]` | 2 vars |
| House Robber 198 | best rob of prefix/suffix | `max(dp[i-1], nums[i]+dp[i-2])` | 2 vars |
| Min Cost Climb 746 | min cost to reach `i` | `cost[i]+min(dp[i-1],dp[i-2])` | 2 vars |
| Decode Ways 91 | #decodings of first `i` | `[digit ok]dp[i-1]+[pair ok]dp[i-2]` | 2 vars |
| Word Break 139 | prefix `i` segmentable? | OR over cuts `j` | full array |
| Max Subarray 53 | best sum ending at `i` | `nums[i]+max(0,dp[i-1])` | 1 var |
| LIS 300 | longest inc. subseq ending at `i` | `1+max(dp[j])` / patience | `tails` array |

## Family 2 · The Knapsack family

**Learn all of these as ONE family.** Every problem below is "choose a subset of
items to hit a target under a capacity constraint". Master the two axes and you own
a dozen LeetCode problems:

| Axis | Options | Meaning |
|---|---|---|
| **Item reuse** | **0/1** (each item once) vs **unbounded** (unlimited copies) | governs loop *direction* |
| **Objective** | **feasibility** (can we?) / **optimisation** (min/max) / **counting** (how many ways) | governs `OR` / `min·max` / `+` |

**Canonical 0/1 knapsack.** Items with weight `w[i]` and value `v[i]`, capacity
`W`; maximise value without exceeding `W`.

**Recipe.** (1) `dp[i][c]` = max value using the **first `i` items** with capacity
exactly `≤ c`. (2) For item `i-1`: **skip** → `dp[i-1][c]`; **take** (if it fits) →
`v[i-1] + dp[i-1][c - w[i-1]]`; take the max. (3) `dp[0][c] = 0` (no items). (4)
both dims increasing. (5) `dp[n][W]`.

```kotlin
fun knapsack01(w: IntArray, v: IntArray, W: Int): Int {
    val n = w.size
    val dp = Array(n + 1) { IntArray(W + 1) }
    for (i in 1..n) for (c in 0..W) {
        dp[i][c] = dp[i - 1][c]                                   // skip item i-1
        if (w[i - 1] <= c)
            dp[i][c] = maxOf(dp[i][c], v[i - 1] + dp[i - 1][c - w[i - 1]])
    }
    return dp[n][W]
}
```
**⏱️** `O(nW)` time, `O(nW)` space. Note `W` makes this **pseudo-polynomial** — it is
polynomial in the *value* `W`, not in the *bits* of `W`; that is why huge capacities
break it.

```mermaid
flowchart TD
    A["dp[i][c]"] --> B["dp[i-1][c]  (skip)"]
    A --> C["dp[i-1][c - w]  (take)"]
    B --> D["needs previous ROW only"]
    C --> D
```

### The 1-D rolling array — and the reverse-iteration rule

Because `dp[i][*]` depends only on **row `i-1`**, collapse to a single `dp[c]`. But
now the *direction* of the inner loop encodes item-reuse, and this is the crux of
the whole family:

```kotlin
// 0/1 knapsack, 1-D: iterate capacity DOWNWARD
fun knapsack01(w: IntArray, v: IntArray, W: Int): Int {
    val dp = IntArray(W + 1)
    for (i in w.indices)
        for (c in W downTo w[i])                      // ⬅ reverse
            dp[c] = maxOf(dp[c], v[i] + dp[c - w[i]])
    return dp[W]
}
```

### 🧠 Why reverse for 0/1, forward for unbounded

When we drop the `i` dimension, `dp[c - w[i]]` must still refer to the value **from
the previous item's row** (item `i` not yet used) for 0/1 semantics.

- **Iterate `c` downward:** when we compute `dp[c]`, the cell `dp[c - w[i]]`
  (smaller index) has **not yet been touched in this item's pass**, so it still
  holds the *previous* row's value → item `i` is used **at most once**. ✅ 0/1.
- **Iterate `c` upward:** `dp[c - w[i]]` was **already updated in this same pass**,
  so it may *already include* item `i` → item `i` can be reused → **unbounded**.

That single loop-direction flip is the entire difference between 0/1 and unbounded
knapsack. Say this reasoning out loud; interviewers love it.

```kotlin
// Unbounded knapsack, 1-D: iterate capacity UPWARD
fun knapsackUnbounded(w: IntArray, v: IntArray, W: Int): Int {
    val dp = IntArray(W + 1)
    for (i in w.indices)
        for (c in w[i]..W)                            // ➡ forward
            dp[c] = maxOf(dp[c], v[i] + dp[c - w[i]])
    return dp[W]
}
```

### Subset Sum / Partition Equal Subset Sum (LC 416)

**Restate (416).** Can `nums` be split into two subsets of equal sum?

**Reduction.** Equal split ⇔ some subset sums to `total/2`. If `total` is odd,
impossible. So it is **subset-sum feasibility** with target `total/2`.

**Recipe.** (1) `dp[c]` = *is a subset sum of exactly `c` achievable?* (boolean).
(2) `dp[c] = dp[c] OR dp[c - num]`. (3) `dp[0] = true` (empty subset). (4) 0/1 →
`c` **downward**. (5) `dp[target]`.

```kotlin
fun canPartition(nums: IntArray): Boolean {
    val total = nums.sum()
    if (total % 2 != 0) return false
    val target = total / 2
    val dp = BooleanArray(target + 1); dp[0] = true
    for (num in nums)
        for (c in target downTo num)                  // 0/1 → reverse
            dp[c] = dp[c] || dp[c - num]
    return dp[target]
}
```
**⏱️** `O(n · sum)` time, `O(sum)` space.

### Target Sum (LC 494) — the +/− → subset-sum reduction

**Restate.** Assign `+` or `−` to each number so the signed total equals `target`;
count the assignments.

### 🧠 Why it reduces to subset sum

Let `P` = sum of the `+` group, `N` = sum of the `−` group. Then `P − N = target`
and `P + N = total`. Add them: `2P = target + total`, so `P = (target + total) / 2`.
**Counting sign assignments becomes counting subsets that sum to `P`.** If
`target + total` is odd or negative, the answer is `0`.

```kotlin
fun findTargetSumWays(nums: IntArray, target: Int): Int {
    val total = nums.sum()
    val s = target + total
    if (s < 0 || s % 2 != 0) return 0
    val P = s / 2
    val dp = IntArray(P + 1); dp[0] = 1              // counting → start at 1
    for (num in nums)
        for (c in P downTo num)                      // 0/1 → reverse
            dp[c] += dp[c - num]
    return dp[P]
}
```
**⏱️** `O(n·P)`. **Variant:** *Last Stone Weight II (LC 1049)* is the same
partition — smash stones = split into two groups minimising `|P − N|`; find the
achievable subset sum closest to `total/2`, answer `total − 2·best`. **Variant:**
*Ones and Zeroes (LC 474)* is knapsack with a **2-D capacity** `(zeros, ones)` — the
"weight" of a string is a pair, so you get `dp[z][o]` and iterate both **downward**.

### Coin Change (LC 322) vs Coin Change II (LC 518) — the loop-order gotcha

This is one of the **highest-value interview distinctions** in all of DP. Both use
unbounded coins, but:

- **Coin Change (322)** asks the **minimum number of coins** to make `amount`.
- **Coin Change II (518)** asks the **number of combinations** that make `amount`
  (`{1,2,2}` and `{2,1,2}` are the **same** combination).

**Coin Change (min coins).** `dp[a]` = fewest coins summing to `a`;
`dp[a] = min over coins of ( 1 + dp[a - coin] )`; `dp[0] = 0`, else `∞`.

```kotlin
fun coinChange(coins: IntArray, amount: Int): Int {
    val dp = IntArray(amount + 1) { amount + 1 }     // "∞" sentinel
    dp[0] = 0
    for (coin in coins)
        for (a in coin..amount)                      // unbounded → forward
            dp[a] = minOf(dp[a], dp[a - coin] + 1)
    return if (dp[amount] > amount) -1 else dp[amount]
}
```

**Coin Change II (count combinations).**

```kotlin
fun change(amount: Int, coins: IntArray): Int {
    val dp = IntArray(amount + 1); dp[0] = 1
    for (coin in coins)                              // OUTER: coin
        for (a in coin..amount)                      // INNER: amount
            dp[a] += dp[a - coin]
    return dp[amount]
}
```

### 🧠 Why outer-item = combinations, outer-amount = permutations

This is *the* rule to memorise:

> **Outer loop over items, inner loop over amount → counts COMBINATIONS**
> (order-insensitive).
> **Outer loop over amount, inner loop over items → counts PERMUTATIONS**
> (order-sensitive).

**The mechanism.** When the **coin loop is outermost**, coin `c` is fully processed
before coin `c'` ever appears. So any counted way lists coins in the **fixed order
they were introduced** — you can never form both `1 then 2` and `2 then 1`, because
by the time you use coin `2`, coin `1`'s contributions are frozen. That collapses
`{1,2}` and `{2,1}` into one → **combinations**.

When the **amount loop is outermost**, at each amount you re-consider **all** coins,
so `dp[3]` counts "reach 3 by last adding a 1 (from `dp[2]`)" **and** "by last
adding a 2 (from `dp[1]`)" independently — every *ordering* of coins is a distinct
path → **permutations** (this is exactly *Combination Sum IV, LC 377*, whose title
is a misnomer: it counts ordered sequences).

### 🤔 Dry run — combinations vs permutations, `coins=[1,2]`, `amount=3`

**Combinations (outer coin):**

| after processing | `dp[0]` | `dp[1]` | `dp[2]` | `dp[3]` |
|---|---|---|---|---|
| init | 1 | 0 | 0 | 0 |
| coin **1** (a: 1→3) | 1 | 1 | 1 | 1 |
| coin **2** (a: 2→3) | 1 | 1 | 2 | 2 |

Result `dp[3] = 2`: `{1,1,1}` and `{1,2}`. Order ignored. ✅

**Permutations (outer amount), `dp[a] += dp[a-coin]` for both coins each `a`:**

| `a` | contributions | `dp[a]` |
|---|---|---|
| 0 | — | 1 |
| 1 | `dp[0]` (coin 1) | 1 |
| 2 | `dp[1]`(c1) + `dp[0]`(c2) | 2 |
| 3 | `dp[2]`(c1) + `dp[1]`(c2) | 3 |

Result `3`: `1+1+1`, `1+2`, `2+1`. Order matters. ✅ Same recurrence, **swapped loop
nesting**, different meaning. ⚠️ If you ever get "too many" ways in a combination
problem, you almost certainly nested the loops the permutation way.

### Knapsack family recap

| Problem | Reuse | Objective | Loop dir | Init |
|---|---|---|---|---|
| 0/1 Knapsack | once | max value | reverse | `dp[0]=0` |
| Partition Equal Subset 416 | once | feasible | reverse | `dp[0]=true` |
| Target Sum 494 | once | count | reverse | `dp[0]=1` |
| Last Stone Weight II 1049 | once | min diff | reverse | `dp[0]=true` |
| Ones and Zeroes 474 | once | max count (2-D cap) | reverse×2 | `dp[0][0]=0` |
| Coin Change 322 | unlimited | min coins | forward | `dp[0]=0`, rest ∞ |
| Coin Change II 518 | unlimited | count combos | forward, **outer coin** | `dp[0]=1` |
| Combination Sum IV 377 | unlimited | count perms | forward, **outer amount** | `dp[0]=1` |

## Family 3 · 2-D grid DP

**Shape.** State is a cell `dp[r][c]`; you move in a fixed direction (usually right
/ down), so a cell depends on its neighbours *behind* the direction of travel.
These are the most *visual* DPs — draw the grid and the arrows.

```mermaid
flowchart LR
    subgraph "dependency of dp[r][c] when moving right/down"
      U["dp[r-1][c]  (from above)"] --> X["dp[r][c]"]
      L["dp[r][c-1]  (from left)"] --> X
    end
```

### Unique Paths I / II (LC 62, 63)

**Restate (62).** Count paths from top-left to bottom-right moving only right/down.

**Recipe.** (1) `dp[r][c]` = #paths to reach cell `(r,c)`. (2)
`dp[r][c] = dp[r-1][c] + dp[r][c-1]`. (3) first row and first column are all `1`
(one straight path). (4) both increasing. (5) `dp[m-1][n-1]`.

```kotlin
fun uniquePaths(m: Int, n: Int): Int {
    val dp = IntArray(n) { 1 }                  // first row
    for (r in 1 until m)
        for (c in 1 until n)
            dp[c] += dp[c - 1]                  // dp[c] is "above", dp[c-1] is "left"
    return dp[n - 1]
}
```
**⏱️** `O(mn)` time, `O(n)` space (rolling row). **Unique Paths II (63)** adds
obstacles: an obstacle cell gets `dp = 0` (unreachable), and the first row/column
stop propagating once blocked. 🐛 Reset `dp[c] = 0` on an obstacle *before* adding.

### Minimum Path Sum (LC 64)

Same lattice, **optimisation** instead of counting: `dp[r][c] = grid[r][c] +
min(dp[r-1][c], dp[r][c-1])`. Answer `dp[m-1][n-1]`. First row/column accumulate
prefix sums (only one way in). Rolling-row space `O(n)`. **Variant:** *Triangle
(LC 120)* — a triangular grid where `dp[i][j] = tri[i][j] + min(dp[i+1][j],
dp[i+1][j+1])`; iterate rows **bottom-up** so each cell reads the row below, answer
`dp[0][0]`, `O(n)` space. **Variant:** *Minimum Falling Path Sum (LC 931)* allows a
diagonal step so three predecessors.

### Dungeon Game (LC 174) — why you MUST iterate backwards

**Restate.** A knight walks top-left → bottom-right; each cell adds/subtracts
health; health must stay `≥ 1` at all times. Find the **minimum starting health**.

### 🧠 Why forward DP fails and backward DP works

The naive idea "track max health collected so far" is **wrong**, because the future
requirement changes what "enough health" means *now* — a cell that looks fine
forward may doom you two steps later. The requirement propagates **from the goal
backward**: the health you need *entering* a cell depends on the health you need to
survive everything *after* it. So the state must be defined toward the end:

- **State.** `dp[r][c]` = *the minimum health needed **upon entering** `(r,c)` to
  survive to the goal.*
- **Recurrence.** You will next go to the cheaper of below/right, needing
  `need = min(dp[r+1][c], dp[r][c+1])`. Entering `(r,c)` you have `need -
  dungeon[r][c]` before this cell's effect, but health must never drop below `1`,
  so `dp[r][c] = max(1, need - dungeon[r][c])`.
- **Iteration order.** `dp[r][c]` reads `dp[r+1][c]` and `dp[r][c+1]` — **larger**
  indices → iterate `r` and `c` **decreasing** (bottom-right → top-left). This is
  the Step-4 rule doing its job: larger-index dependency ⇒ reverse sweep.

```kotlin
fun calculateMinimumHP(dungeon: Array<IntArray>): Int {
    val m = dungeon.size; val n = dungeon[0].size
    val dp = Array(m + 1) { IntArray(n + 1) { Int.MAX_VALUE } }
    dp[m][n - 1] = 1; dp[m - 1][n] = 1                  // just past the goal
    for (r in m - 1 downTo 0) for (c in n - 1 downTo 0) {
        val need = minOf(dp[r + 1][c], dp[r][c + 1]) - dungeon[r][c]
        dp[r][c] = maxOf(1, need)
    }
    return dp[0][0]
}
```
**⏱️** `O(mn)`. 💡 The lesson generalises: **when a constraint is "never violate a
running threshold to reach the end", define the state at the end and iterate
backward.**

### Maximal Square (LC 221)

**Restate.** In a binary matrix, find the area of the largest all-`1`s square.

### 🧠 Why the min-of-three neighbours works

Define `dp[r][c]` = *the side length of the largest all-1 square whose **bottom-right
corner** is `(r,c)`*. If `grid[r][c] == 1`, that square can extend only as far as the
**smallest** of the three squares ending just **above**, **left**, and
**above-left** allow — any of them being smaller caps the new square:
`dp[r][c] = 1 + min(dp[r-1][c], dp[r][c-1], dp[r-1][c-1])`. The `min` is the
insight: a square needs *all three* neighbours to be at least `k` to become `k+1`.

```kotlin
fun maximalSquare(matrix: Array<CharArray>): Int {
    val m = matrix.size; val n = matrix[0].size
    val dp = Array(m + 1) { IntArray(n + 1) }
    var best = 0
    for (r in 1..m) for (c in 1..n) if (matrix[r - 1][c - 1] == '1') {
        dp[r][c] = 1 + minOf(dp[r - 1][c], dp[r][c - 1], dp[r - 1][c - 1])
        best = maxOf(best, dp[r][c])
    }
    return best * best
}
```
**⏱️** `O(mn)` time, `O(n)` space if rolled. **Variant:** *Maximal Rectangle
(LC 85)* is harder — reduce each row to a histogram and run "largest rectangle in
histogram" (a monotonic-stack problem, see
[9 · Stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece)).

### Cherry Pickup (LC 741 / 1463) — two agents share a state

**Restate (1463, cleaner).** Two robots start at the top corners and walk down;
each collects cherries; if both land on the same cell it counts once. Maximise the
total.

### 🧠 Why you walk both robots simultaneously, not one then the other

Walking robot A greedily then robot B is **not** optimal — A can hog cherries B
needed. The fix is to move **both at the same time, row by row**, so at every row
they are on the *same* row and the "shared cell" rule is local. Since both are on
row `r`, the state is `(r, colA, colB)` — you have *added a dimension* (the second
agent's column). Each robot has 3 moves → `3×3 = 9` transitions.

- **State.** `dp[r][a][b]` = max cherries when robot 1 is at `(r,a)` and robot 2 at
  `(r,b)`.
- **Recurrence.** `grid[r][a] (+ grid[r][b] if a≠b)` plus the best of the 9
  next-row column pairs.
- **Complexity.** states `n·n·n`, work `O(1)` → `O(n³)`.

This "run two/more pointers in lock-step and let the state hold all their positions"
is a recurring senior-level trick. **⏱️** `O(n³)`.

### 2-D grid recap

| Problem | `dp[r][c]` means | Transition | Sweep |
|---|---|---|---|
| Unique Paths 62 | #paths to `(r,c)` | `dp[r-1][c]+dp[r][c-1]` | forward |
| Min Path Sum 64 | min cost to `(r,c)` | `grid + min(up,left)` | forward |
| Triangle 120 | min sum from `(r,c)` down | `tri + min(below, below+1)` | backward |
| Dungeon Game 174 | min HP entering `(r,c)` | `max(1, min(down,right)-cell)` | **backward** |
| Maximal Square 221 | square side ending at `(r,c)` | `1+min(3 neighbours)` | forward |
| Cherry Pickup 1463 | best with 2 agents on row `r` | best of 9 moves | backward |

## Family 4 · Two-sequence / string DP

**Shape.** Two strings/arrays, state `dp[i][j]` = an answer about **prefix `i` of
A** and **prefix `j` of B**. The transition compares `A[i-1]` vs `B[j-1]` and either
matches (consume both) or edits (consume one). ⚠️ Convention that removes 90% of
off-by-one bugs: **`dp[i][j]` uses the *first `i`* characters of A and *first `j`*
of B, with `dp[0][*]`/`dp[*][0]` the empty-prefix base row/column.** Then `A[i-1]`
is "the current char". Be religiously consistent about this.

### Longest Common Subsequence (LC 1143) — the archetype

**Restate.** Length of the longest subsequence common to both strings (characters in
order, not necessarily contiguous).

**Recipe.** (1) `dp[i][j]` = LCS length of `A[0..i-1]` and `B[0..j-1]`. (2) If the
current chars match, they extend the LCS: `dp[i][j] = 1 + dp[i-1][j-1]`. Else drop
one char from whichever side: `dp[i][j] = max(dp[i-1][j], dp[i][j-1])`. (3)
`dp[0][j] = dp[i][0] = 0`. (4) both increasing. (5) `dp[n][m]`.

```kotlin
fun longestCommonSubsequence(a: String, b: String): Int {
    val n = a.length; val m = b.length
    val dp = Array(n + 1) { IntArray(m + 1) }
    for (i in 1..n) for (j in 1..m)
        dp[i][j] = if (a[i - 1] == b[j - 1]) 1 + dp[i - 1][j - 1]
                   else maxOf(dp[i - 1][j], dp[i][j - 1])
    return dp[n][m]
}
```
**⏱️** `O(nm)` time, `O(nm)` space (`O(min(n,m))` if rolled, but then you lose
reconstruction).

### 🤔 LCS full table dry run — `A="abcde"`, `B="ace"`

Rows = prefixes of `A`, columns = prefixes of `B`. `↖` = match (`+1` diagonal),
else copy the larger of up/left.

|       | ∅ | a | c | e |
|-------|---|---|---|---|
| **∅** | 0 | 0 | 0 | 0 |
| **a** | 0 | **1↖** | 1 | 1 |
| **b** | 0 | 1 | 1 | 1 |
| **c** | 0 | 1 | **2↖** | 2 |
| **d** | 0 | 1 | 2 | 2 |
| **e** | 0 | 1 | 2 | **3↖** |

`dp[5][3] = 3` → LCS is `"ace"`.

### Reconstructing the LCS (not just its length)

Walk **backward** from `dp[n][m]`: if `A[i-1]==B[j-1]` the char is in the LCS →
emit it and go diagonally `(i-1,j-1)`; else move toward the larger of `dp[i-1][j]`
/ `dp[i][j-1]`. Reverse at the end.

```kotlin
fun lcsString(a: String, b: String): String {
    val n = a.length; val m = b.length
    val dp = Array(n + 1) { IntArray(m + 1) }
    for (i in 1..n) for (j in 1..m)
        dp[i][j] = if (a[i - 1] == b[j - 1]) 1 + dp[i - 1][j - 1]
                   else maxOf(dp[i - 1][j], dp[i][j - 1])
    val sb = StringBuilder(); var i = n; var j = m
    while (i > 0 && j > 0) {
        when {
            a[i - 1] == b[j - 1] -> { sb.append(a[i - 1]); i--; j-- }   // ↖ match
            dp[i - 1][j] >= dp[i][j - 1] -> i--                          // ↑
            else -> j--                                                  // ←
        }
    }
    return sb.reverse().toString()
}
```
💡 **This simple backward walk needs the full table**, because each step compares
neighbouring cells from earlier rows. That is the usual interview trade-off, not a
universal lower bound: **Hirschberg's algorithm** reconstructs an LCS in
`O(nm)` time and `O(min(n,m))` space by divide-and-conquer, and recomputing missing
rows can trade extra time for less stored history. **Variant:** *Longest Common
**Substring*** (contiguous) uses
`dp[i][j] = if match 1+dp[i-1][j-1] else 0` (reset on mismatch), answer = table max;
on arrays that is *Maximum Length of Repeated Subarray (LC 718)*. **Variant:**
*Shortest Common Supersequence (LC 1092)* = `n + m − LCS` in length; reconstruct by
weaving in the non-LCS chars. **Variant:** *Delete Operation for Two Strings
(LC 583)* = `n + m − 2·LCS` deletions.

### Edit Distance (LC 72) — three operations, three transitions

**Restate.** Minimum single-character **insert / delete / replace** operations to
turn `A` into `B` (Levenshtein distance).

### 🧠 Why exactly three transitions

Look at the last characters. If `A[i-1]==B[j-1]`, they already agree → free,
`dp[i][j] = dp[i-1][j-1]`. Otherwise you must spend one operation, and there are
exactly three ways to make progress:

```mermaid
flowchart TD
    X["dp[i][j]  (align A[0..i-1] with B[0..j-1])"]
    X -->|"replace A[i-1] → B[j-1]"| R["1 + dp[i-1][j-1]"]
    X -->|"delete A[i-1]"| D["1 + dp[i-1][j]"]
    X -->|"insert B[j-1]"| I["1 + dp[i][j-1]"]
```

- **Replace** consumes both current chars → `1 + dp[i-1][j-1]`.
- **Delete** `A[i-1]` consumes A only → `1 + dp[i-1][j]`.
- **Insert** `B[j-1]` consumes B only → `1 + dp[i][j-1]`.

Take the min. Base cases: turning a length-`i` string into empty costs `i` deletes
(`dp[i][0]=i`); from empty costs `j` inserts (`dp[0][j]=j`).

```kotlin
fun minDistance(a: String, b: String): Int {
    val n = a.length; val m = b.length
    val dp = Array(n + 1) { IntArray(m + 1) }
    for (i in 0..n) dp[i][0] = i
    for (j in 0..m) dp[0][j] = j
    for (i in 1..n) for (j in 1..m)
        dp[i][j] = if (a[i - 1] == b[j - 1]) dp[i - 1][j - 1]
                   else 1 + minOf(dp[i - 1][j - 1], dp[i - 1][j], dp[i][j - 1])
    return dp[n][m]
}
```
**⏱️** `O(nm)` time, `O(m)` space if rolled. **Variant:** *Distinct Subsequences
(LC 115)* counts how many times `B` appears as a subsequence of `A`:
`dp[i][j] = dp[i-1][j] + (if match) dp[i-1][j-1]` — "skip `A[i-1]`, plus if it
matches, use it". **Variant:** *Interleaving String (LC 97)* asks if `C` is an
interleaving of `A` and `B`: `dp[i][j]` = can `A[0..i-1]` + `B[0..j-1]` interleave
to `C[0..i+j-1]`; step from the char that matches `C[i+j-1]`.

### Regular Expression Matching (LC 10) — the `*` cases, slowly

This is the classic "hard" string DP. `.` matches any single char; `x*` matches
**zero or more** of the *preceding* element `x`. Full match required.

**State.** `dp[i][j]` = *does pattern prefix `p[0..j-1]` match text prefix
`s[0..i-1]`?* (boolean). Base `dp[0][0]=true`.

**The transitions, case by case:**

1. **`p[j-1]` is a normal char or `.`** — it must consume one text char, and that
   char must match: `dp[i][j] = dp[i-1][j-1] AND ( p[j-1]=='.' OR p[j-1]==s[i-1] )`.
2. **`p[j-1] == '*'`** — the `*` and its preceding element `p[j-2]` form one unit
   `x*`, with **two sub-cases**:
   - **Use `x*` as ZERO copies** — skip the whole `x*` in the pattern:
     `dp[i][j] = dp[i][j-2]`. *(This alone handles `"a*"` matching `""`.)*
   - **Use `x*` as ONE MORE copy** — only if `x` matches the current text char
     `s[i-1]` (i.e. `p[j-2]=='.'` or `p[j-2]==s[i-1]`): then consume that text char
     and *stay* on the same `*` for possibly more: `dp[i][j] = dp[i][j] OR
     dp[i-1][j]`.

### 🧠 Why "one more copy" stays on `dp[i-1][j]` (same `j`)

The subtle line is `dp[i-1][j]`, **not** `dp[i-1][j-2]`. Because `x*` can match
*many* characters, after consuming `s[i-1]` we must allow it to consume **still
more** — so we remain at pattern position `j` (the `*`), only shrinking the text by
one. That is how one `x*` swallows a run like `"aaaa"`. The zero-copy branch
(`dp[i][j-2]`) is the *exit*: it lets us finally move past `x*` in the pattern.

```kotlin
fun isMatch(s: String, p: String): Boolean {
    val n = s.length; val m = p.length
    val dp = Array(n + 1) { BooleanArray(m + 1) }
    dp[0][0] = true
    // empty text vs patterns like a*, a*b*, a*b*c* (each * erases its pair)
    for (j in 1..m) if (p[j - 1] == '*') dp[0][j] = dp[0][j - 2]
    for (i in 1..n) for (j in 1..m) {
        if (p[j - 1] == '*') {
            dp[i][j] = dp[i][j - 2]                                   // zero copies
            if (p[j - 2] == '.' || p[j - 2] == s[i - 1])
                dp[i][j] = dp[i][j] || dp[i - 1][j]                  // one more copy
        } else if (p[j - 1] == '.' || p[j - 1] == s[i - 1]) {
            dp[i][j] = dp[i - 1][j - 1]                               // single match
        }
    }
    return dp[n][m]
}
```
**⏱️** `O(nm)`. 🐛 Do **not** forget the `dp[0][j]` warm-up loop — patterns like
`"a*b*"` must match the empty string. **Variant:** *Wildcard Matching (LC 44)* has
`*` mean "any sequence" (independent of a preceding char), so its `*` transition is
`dp[i][j] = dp[i][j-1] (star = empty) OR dp[i-1][j] (star eats one more char)` — no
pairing, which makes it a touch simpler and also greedy-solvable.

### Two-sequence recap

| Problem | `dp[i][j]` means | Match rule | Mismatch rule |
|---|---|---|---|
| LCS 1143 | LCS of prefixes | `1+dp[i-1][j-1]` | `max(up, left)` |
| Longest Common Substring / 718 | common suffix ending here | `1+dp[i-1][j-1]` | `0` |
| Edit Distance 72 | min edits | `dp[i-1][j-1]` | `1+min(3)` |
| Distinct Subseq 115 | #times B in A | `dp[i-1][j]+dp[i-1][j-1]` | `dp[i-1][j]` |
| Interleaving 97 | interleave to C? | step from matching side | — |
| Regex Match 10 | full match? | see cases | `*` two branches |
| Wildcard 44 | full match? | `dp[i-1][j-1]` | `*`: `dp[i][j-1] \|\| dp[i-1][j]` |

## Family 5 · Palindrome DP

**Shape.** State is a **range** `dp[i][j]` over `s[i..j]`, and the recurrence peels
the two ends. Palindromes are inherently about symmetric ends, so range DP fits
perfectly — and the iteration order (by increasing length, or `i` decreasing / `j`
increasing) matters.

### Longest Palindromic Substring (LC 5) — DP vs expand-around-centre

**Restate.** Find the longest **contiguous** substring that is a palindrome.

**DP view.** (1) `dp[i][j]` = *is `s[i..j]` a palindrome?* (2) `s[i..j]` is a
palindrome iff the ends match **and** the inside is a palindrome:
`dp[i][j] = (s[i]==s[j]) AND (j-i < 2 OR dp[i+1][j-1])`. (3) length-1 ranges are
palindromes. (4) `dp[i][j]` reads `dp[i+1][j-1]` → **`i` decreasing, `j`
increasing** (or iterate by increasing length). (5) track the longest true range.

```kotlin
fun longestPalindrome(s: String): String {
    val n = s.length
    if (n < 2) return s
    val dp = Array(n) { BooleanArray(n) }
    var start = 0; var maxLen = 1
    for (i in n - 1 downTo 0) {                 // i decreasing
        dp[i][i] = true
        for (j in i + 1 until n) {              // j increasing
            if (s[i] == s[j] && (j - i < 2 || dp[i + 1][j - 1])) {
                dp[i][j] = true
                if (j - i + 1 > maxLen) { start = i; maxLen = j - i + 1 }
            }
        }
    }
    return s.substring(start, start + maxLen)
}
```
**⏱️** `O(n²)` time, `O(n²)` space.

### 🧠 Expand-around-centre — same idea, less memory

A palindrome is defined by its **centre**, and there are `2n-1` centres (`n` single
chars + `n-1` gaps between chars). From each centre, expand outward while the two
sides match. This computes the same information without a table:

```kotlin
fun longestPalindrome(s: String): String {
    if (s.length < 2) return s
    var lo = 0; var hi = 0
    fun expand(l: Int, r: Int) {
        var a = l; var b = r
        while (a >= 0 && b < s.length && s[a] == s[b]) { a--; b++ }
        if (b - a - 2 > hi - lo) { lo = a + 1; hi = b - 1 }
    }
    for (c in s.indices) { expand(c, c); expand(c, c + 1) }  // odd & even centres
    return s.substring(lo, hi + 1)
}
```
**⏱️** `O(n²)` time but **`O(1)` space** — usually the preferred interview answer
because it is shorter and space-cheap. 💡 A `O(n)` algorithm exists —
**Manacher's** — but it is rarely expected; *know its name* and that it transforms
the string with separators to unify odd/even centres, and reuses mirror information.
Mentioning it and then coding expand-around-centre is the ideal interview move.

### Longest Palindromic Subsequence (LC 516) — LCS with the reverse

**Restate.** Longest palindromic **subsequence** (order preserved, gaps allowed).

### 🧠 Why its length equals `LCS(s, reverse(s))`

The **length theorem** is `LPSLength(s) = LCSLength(s, reverse(s))`: every
palindromic subsequence appears in both strings, and the maximum lengths are equal.
Do not strengthen this into the false claim that **every** common subsequence is
palindromic. If the actual palindrome is required, the direct range DP gives the
clearest reconstruction:
`dp[i][j] = if s[i]==s[j] then 2 + dp[i+1][j-1] else max(dp[i+1][j], dp[i][j-1])`.

```kotlin
fun longestPalindromeSubseq(s: String): Int =
    longestCommonSubsequence(s, s.reversed())        // reuse Family 4
```
**⏱️** `O(n²)`. This "compare a structure with its own reverse/mirror" reduction is
worth internalising.

### Palindrome Partitioning I / II (LC 131, 132)

- **I (131)** — return **all** ways to cut `s` into palindromic pieces. This is
  **backtracking**, not DP (you enumerate solutions), but a palindrome-precompute
  table `pal[i][j]` (the Family-5 DP above) makes the "is this piece a palindrome?"
  check `O(1)` and prunes hard. See
  [15 · Backtracking](15-recursion-and-backtracking.md).
- **II (132)** — **minimum** cuts so every piece is a palindrome. This *is* DP.

**Recipe (132).** (1) `cut[i]` = min cuts for the prefix `s[0..i-1]`. (2)
`cut[i] = min over j of ( cut[j] + 1 )` for every `j` where `s[j..i-1]` is a
palindrome; if `s[0..i-1]` is itself a palindrome, `cut[i] = 0`. (3) `cut[0] = 0`.
(4) increasing. (5) `cut[n]`. Precompute palindrome-ness with the range DP.

```kotlin
fun minCut(s: String): Int {
    val n = s.length
    val pal = Array(n) { BooleanArray(n) }
    for (i in n - 1 downTo 0) for (j in i until n)
        if (s[i] == s[j] && (j - i < 2 || pal[i + 1][j - 1])) pal[i][j] = true
    val cut = IntArray(n + 1)
    for (i in 0..n) cut[i] = i - 1                    // cut[0] = -1 makes the math work
    for (i in 1..n) for (j in 0 until i)
        if (pal[j][i - 1]) cut[i] = minOf(cut[i], cut[j] + 1)
    return cut[n]
}
```
**⏱️** `O(n²)`. 💡 The `cut[0] = -1` seed makes "the whole prefix is a palindrome"
yield `0` cuts automatically (`cut[j] + 1` with `cut[0] = -1`).

### Palindrome recap

| Problem | State | Transition | Space |
|---|---|---|---|
| Longest Palindromic Substring 5 | `dp[i][j]` palindrome? | ends match ∧ inside palindrome | `O(n²)` / `O(1)` expand |
| Longest Palindromic Subseq 516 | `LCS(s, reverse)` | `2+dp[i+1][j-1]` or max | `O(n²)` |
| Palindrome Partitioning II 132 | `cut[i]` min cuts | `min(cut[j]+1)` over palindromic tails | `O(n²)` |

## Family 6 · Interval / MCM-style DP

**Shape.** State `dp[i][j]` = the best answer for the **sub-range `[i..j]`**, built by
choosing a **split point `k`** inside the range and combining the two halves. The
defining feature: **`dp[i][j]` depends on shorter ranges** (`dp[i][k]`,
`dp[k][j]`), so you **iterate by increasing range length**, never by raw index.

```mermaid
flowchart TD
    IJ["dp[i][j]  (range i..j)"] -->|"pick split k"| L["dp[i][k]"]
    IJ --> R["dp[k+1][j]"]
    L --> N["both are SHORTER ranges → fill by length"]
    R --> N
```

**The universal interval-DP skeleton:**

```kotlin
val dp = Array(n) { IntArray(n) }
for (len in 2..n)                       // ⬅ increasing length is the whole trick
    for (i in 0..n - len) {
        val j = i + len - 1
        dp[i][j] = /* best */ Int.MAX_VALUE
        for (k in i until j)            // split point
            dp[i][j] = minOf(dp[i][j], dp[i][k] + dp[k + 1][j] + cost(i, k, j))
    }
```

### Matrix Chain Multiplication (classic)

**Restate.** Given matrix dimensions `p[0..n]` (matrix `i` is `p[i-1]×p[i]`),
parenthesise the product `A₁·A₂···Aₙ` to minimise scalar multiplications.

**Recipe.** (1) `dp[i][j]` = min cost to multiply matrices `i..j`. (2) Pick the
**last** multiplication `k`: cost of left block `dp[i][k]` + right block
`dp[k+1][j]` + `p[i-1]·p[k]·p[j]` (multiplying the two resulting matrices). (3)
`dp[i][i] = 0` (a single matrix). (4) increasing length. (5) `dp[1][n]`.
**⏱️** states `O(n²)` × split `O(n)` = **`O(n³)`**.

### Burst Balloons (LC 312) — think about which balloon bursts LAST

**Restate.** Balloons have values; bursting balloon `i` yields
`nums[left]·nums[i]·nums[right]` where `left`/`right` are its *current* neighbours;
after bursting, neighbours become adjacent. Maximise total coins.

### 🧠 Why "first to burst" fails and "last to burst" works — the whole trick

If you define the state by *which balloon you burst **first***, the two sides are
**not independent**: after the first burst, the remaining balloons re-close, so the
left group and right group can still interact through the gap. The subproblems are
**not** separable → no clean recurrence.

Flip it. Ask **which balloon `k` in the range is burst *LAST***. If `k` is last in
range `(i, j)` (using an *open* interval with sentinel `1`s at both ends), then at
the moment `k` bursts, **everything else in `(i, j)` is already gone**, so `k`'s
neighbours are exactly the fixed boundaries `i` and `j`. Its contribution is
`nums[i]·nums[k]·nums[j]` — constant, not dependent on burst order inside the
halves. And crucially, the balloons in `(i, k)` and `(k, j)` are burst **before**
`k` and **never interact across `k`** (because `k` is still standing, separating
them). That independence is what "last" buys you and "first" does not.

- **State.** `dp[i][j]` = max coins from bursting all balloons **strictly between**
  `i` and `j` (open interval), with `i` and `j` still intact as walls. Pad the
  array with `1` at both ends.
- **Recurrence.**
  `dp[i][j] = max over i<k<j of ( dp[i][k] + nums[i]·nums[k]·nums[j] + dp[k][j] )`.
- **Base.** `dp[i][i+1] = 0` (no balloons between adjacent walls).
- **Order.** by increasing range length. **Answer** `dp[0][n+1]`.

```kotlin
fun maxCoins(input: IntArray): Int {
    val n = input.size
    val nums = IntArray(n + 2)
    nums[0] = 1; nums[n + 1] = 1
    for (i in 0 until n) nums[i + 1] = input[i]
    val dp = Array(n + 2) { IntArray(n + 2) }
    for (len in 2..n + 1)                             // gap between the two walls
        for (i in 0..n + 1 - len) {
            val j = i + len
            for (k in i + 1 until j)                  // k = LAST balloon to burst
                dp[i][j] = maxOf(dp[i][j],
                    dp[i][k] + nums[i] * nums[k] * nums[j] + dp[k][j])
        }
    return dp[0][n + 1]
}
```
**⏱️** `O(n³)` time, `O(n²)` space. 💡 The "reverse the timeline / think about the
last event" reframing recurs across hard DP (also *Remove Boxes*, *Strange
Printer*). When "first move" tangles the subproblems, try **"last move"**.

### More interval DPs

- **Minimum Cost to Cut a Stick (LC 1547).** Add the two stick ends `0` and `L` to
  the cut positions and sort. `dp[i][j]` = min cost to make all cuts strictly
  between positions `i` and `j`; cutting at `k` first costs `(pos[j]-pos[i])` plus
  the two sub-ranges. Same open-interval shape as Burst Balloons. `O(m³)` in the
  number of cuts.
- **Strange Printer (LC 664).** `dp[i][j]` = min prints for `s[i..j]`; if
  `s[k]==s[i]` you can "extend" the first print to cover `k`, merging cost:
  `dp[i][j] = min(dp[i][k-1] + dp[k+1][j])` over matching `k`. `O(n³)`.
- **Remove Boxes (LC 546)** *(mention)* — needs a **third** state dimension `k` =
  "number of extra boxes equal to the right boundary colour `boxes[j]` already
  attached immediately to the right of `j`", giving
  `dp[i][j][k]`. A notorious `O(n⁴)` hard; recognise that the extra dimension
  carries context the 2-D range cannot.
- **Stone Game family (LC 877, 1140, ...).** Two players alternately take stones
  from the ends; `dp[i][j]` = the best *score difference* (current player minus
  opponent) achievable on `[i..j]`: `dp[i][j] = max(a[i] - dp[i+1][j], a[j] -
  dp[i][j-1])`. The "difference" trick turns a two-player game into one clean
  range DP; player 1 wins iff `dp[0][n-1] > 0`.

### Interval DP recap

| Problem | `dp[i][j]` means | Split choice | Time |
|---|---|---|---|
| Matrix Chain | min multiplies for `i..j` | last multiplication `k` | `O(n³)` |
| Burst Balloons 312 | coins inside open `(i,j)` | **last** balloon `k` | `O(n³)` |
| Cut a Stick 1547 | min cost between cuts `i..j` | first cut `k` | `O(m³)` |
| Strange Printer 664 | min prints `i..j` | merge equal `s[k]==s[i]` | `O(n³)` |
| Stone Game 877 | best score diff on `i..j` | take left or right end | `O(n²)` |

## Family 7 · Bitmask DP

**Shape.** When `n` is **small (≤ ~20)** and the state must remember *which subset*
of items is used, encode that subset as the bits of an integer `mask`. Bit `i` set
⇔ item `i` used. The state is often `dp[mask][i]` = "best having visited exactly the
set `mask`, currently at `i`". This is the bridge from
[18 · Bit Manipulation](18-bit-manipulation.md#bitmask-as-a-set) into DP.

| Trick | Kotlin | Meaning |
|---|---|---|
| is item `i` in the set? | `(mask shr i) and 1 == 1` | membership test |
| add item `i` | `mask or (1 shl i)` | set the bit |
| full set of `n` items | `(1 shl n) - 1` | all bits `1` |
| iterate all subsets | `for (mask in 0 until (1 shl n))` | `2ⁿ` masks |
| popcount (set size) | `Integer.bitCount(mask)` | how many used |

### Travelling Salesman (bitmask, Held–Karp)

**Restate.** Visit all `n` cities exactly once starting at city `0`, minimising
total distance (return-to-start optional).

**Recipe.** (1) `dp[mask][i]` = min cost of a path that starts at `0`, visits
**exactly** the cities in `mask`, and **ends at city `i`** (`i ∈ mask`). (2) to be
at `i` we came from some `j ∈ mask\{i}`:
`dp[mask][i] = min over j of ( dp[mask without i][j] + dist[j][i] )`. (3)
`dp[{0}][0] = 0`. (4) masks **increasing** (a superset has more bits → larger
integer, so ascending mask order respects "subset computed first"). (5)
`min over i of ( dp[full][i] + dist[i][0] )`.

```kotlin
fun tsp(dist: Array<LongArray>): Long {
    val n = dist.size
    require(n in 1..20) { "Held-Karp needs a small non-empty city set" }

    val INF = Long.MAX_VALUE / 4
    require(dist.all { row ->
        row.size == n && row.all { edge -> edge >= 0L && edge <= INF }
    })
    if (n == 1) return 0L

    val FULL = (1 shl n) - 1
    val dp = Array(1 shl n) { LongArray(n) { INF } }
    dp[1][0] = 0L                                        // mask {0}, at city 0

    for (mask in 1..FULL) for (i in 0 until n) {
        val current = dp[mask][i]
        if (current == INF) continue                      // never add to unreachable
        if ((mask shr i) and 1 == 0) continue             // i must be in mask

        for (j in 0 until n) if ((mask shr j) and 1 == 0) {
            val edge = dist[i][j]
            if (edge == INF) continue                       // missing edge
            if (current > INF - edge) continue            // avoid overflowing/saturating
            val next = mask or (1 shl j)
            dp[next][j] = minOf(dp[next][j], current + edge)
        }
    }

    var answer = INF
    for (i in 0 until n) {
        val path = dp[FULL][i]
        val back = dist[i][0]
        if (path != INF && back != INF && path <= INF - back)
            answer = minOf(answer, path + back)
    }
    return answer
}
```

The contract uses non-negative distances below `INF`, with the value `INF`
reserved to mean a missing edge. If the function returns `INF`, no representable
tour was found.
Skipping unreachable and unsafe additions is essential: `INF + edge` must never
be allowed to wrap into an apparently cheap path.
**⏱️** states `2ⁿ·n`, work `O(n)` → **`O(2ⁿ·n²)`** time, `O(2ⁿ·n)` space. This is
*exponential but tractable* to `n ≈ 18` — far better than `O(n!)` brute force. Real
LeetCode instances: *Shortest Path Visiting All Nodes (LC 847)* (BFS over
`(node, mask)` states), *Find the Shortest Superstring (LC 943)*, *Campus Bikes II*.

### Partition to K Equal Sum Subsets (LC 698)

**Restate.** Can `nums` be split into `k` groups of equal sum?

**Bitmask view.** Target each group sum `= total/k`. `dp[mask]` = *is the set of used
elements `mask` partitionable into complete groups, and what is the running sum of
the current (incomplete) group?* A clean formulation stores `dp[mask]` = the
remainder `(sum of mask) mod target` when reachable, filling one element at a time.

```kotlin
fun canPartitionKSubsets(nums: IntArray, k: Int): Boolean {
    val total = nums.sum()
    if (total % k != 0) return false
    val target = total / k
    if (nums.any { it > target }) return false
    val n = nums.size
    val FULL = (1 shl n) - 1
    val dp = arrayOfNulls<Boolean>(1 shl n)              // reachable?
    val rem = IntArray(1 shl n)                          // running group remainder
    dp[0] = true
    for (mask in 0..FULL) {
        if (dp[mask] != true) continue
        for (i in 0 until n) if ((mask shr i) and 1 == 0) {
            if (rem[mask] + nums[i] <= target) {
                val next = mask or (1 shl i)
                if (dp[next] != true) {
                    dp[next] = true
                    rem[next] = (rem[mask] + nums[i]) % target
                }
            }
        }
    }
    return dp[FULL] == true
}
```
**⏱️** `O(2ⁿ·n)`. 💡 The `rem` array captures "how full the current bucket is"
*without* a separate dimension — a neat encoding. (Backtracking with pruning also
solves 698 and is often faster in practice for small `k`.)

### Submask enumeration — the `O(3ⁿ)` trick

Sometimes a transition must consider **every subset of the current mask** (e.g.
"partition this set into two groups", "assign this exact set to one worker"). Enumerate
all submasks of `mask` like this:

```kotlin
var sub = mask
while (sub > 0) {
    // ... use submask `sub` (and its complement `mask xor sub`) ...
    sub = (sub - 1) and mask          // magic: jumps to the next lower submask
}
// (loop above skips sub == 0; handle the empty submask separately if needed)
```

### 🧠 Why `(sub - 1) and mask` walks the submasks, and why the total is `O(3ⁿ)`

`sub - 1` borrows through the low zero bits of `sub`, turning the lowest set bit off
and all bits below it on. **AND-ing with `mask`** immediately discards any of those
newly-on bits that are **not** part of `mask`, landing exactly on the next-smaller
subset of `mask`. Repeating enumerates every submask, in strictly decreasing order,
down to `0`.

**Total cost across all masks:** a bit is either *not in `mask`*, *in `mask` and in
`sub`*, or *in `mask` but not in `sub`* — **three** independent possibilities per
bit → `3ⁿ` `(mask, submask)` pairs overall. So "for every mask, enumerate its
submasks" is `O(3ⁿ)`, **not** `O(4ⁿ)`. This bound is a classic interview flex —
state it with the "3 choices per bit" argument.

### Bitmask DP recap

| Problem | State | Note |
|---|---|---|
| TSP / Held–Karp | `dp[mask][end]` | `O(2ⁿ·n²)`, `n ≤ 18` |
| Shortest Path Visiting All Nodes 847 | BFS on `(node, mask)` | unit edges → BFS |
| Partition to K Equal Subsets 698 | `dp[mask]` + running remainder | `O(2ⁿ·n)` |
| Assignment / submask splits | submask enumeration | `O(3ⁿ)` total |

## Family 8 · Tree DP

**Shape.** The "table" is the tree itself; the state is computed in a **post-order**
traversal (children before parent), and each node **returns a small tuple** of
answers that its parent combines. There is no array — recursion *is* the DP, and the
tree's acyclic structure guarantees no overlapping recomputation (each node visited
once). Cross-link:
[11 · Trees & BST](11-trees-and-bst.md#in-a-general-binary-tree--the-post-order-return).

### The `(take, skip)` pattern — House Robber III (LC 337)

**Restate.** Houses form a **binary tree**; you cannot rob a node and its direct
child. Maximise the loot.

### 🧠 Why return a pair instead of a single number

If each node returned just "best loot in my subtree", the parent could not tell
whether the child's best *used the child* (which would forbid robbing the parent).
So each node returns **two** numbers — the best loot for its subtree **when this
node is robbed** and **when it is not**:

- `rob = node.value + left.notRob + right.notRob` (rob me → children must be
  skipped).
- `notRob = max(left.rob, left.notRob) + max(right.rob, right.notRob)` (skip me →
  each child independently does its best).

The parent then picks per-branch. This "return `(take, skip)`" tuple is the single
most reusable tree-DP idea.

```kotlin
fun rob(root: TreeNode?): Int {
    // returns Pair(robThis, skipThis)
    fun dfs(node: TreeNode?): Pair<Int, Int> {
        if (node == null) return 0 to 0
        val (lRob, lSkip) = dfs(node.left)
        val (rRob, rSkip) = dfs(node.right)
        val robThis = node.`val` + lSkip + rSkip
        val skipThis = maxOf(lRob, lSkip) + maxOf(rRob, rSkip)
        return robThis to skipThis
    }
    val (a, b) = dfs(root)
    return maxOf(a, b)
}
```
**⏱️** `O(n)` time (each node once), `O(h)` recursion depth. 💡 `Pair`/`IntArray(2)`
returns keep it clean; for hot paths a small `IntArray` avoids boxing (see
[Kotlin specifics](#-kotlin-specifics-for-dp)).

### Diameter of Binary Tree (LC 543) as DP

**Restate.** Longest path (in edges) between *any* two nodes.

**The DP.** Each node returns its **height** (longest downward chain). The best path
*through* a node is `leftHeight + rightHeight`; the global answer is the max of that
over all nodes — computed as a side effect during the height post-order. This is
"return one value (height), update a global with a combined value" — a common
tree-DP variant.

```kotlin
fun diameterOfBinaryTree(root: TreeNode?): Int {
    var best = 0
    fun height(node: TreeNode?): Int {
        if (node == null) return 0
        val l = height(node.left)
        val r = height(node.right)
        best = maxOf(best, l + r)                 // path through this node (edges)
        return 1 + maxOf(l, r)                    // height reported upward
    }
    height(root)
    return best
}
```
**⏱️** `O(n)`. **Variant:** *Binary Tree Maximum Path Sum (LC 124)* is the same
shape with values: return the best *downward* sum (clamped at `0` to drop negative
branches), update a global with `node + leftGain + rightGain`.

### Binary Tree Cameras (LC 968) — states as an enum

**Restate.** Place the fewest cameras so every node is *covered* (a camera sees its
parent, itself, and its children).

**The DP.** Each node returns one of **three states**: `0` = not covered, `1` =
covered but has no camera, `2` = has a camera. A parent decides based on children:
if any child is *uncovered* it **must** place a camera; if any child *has a camera*
it is covered for free. This is a **greedy-flavoured tree DP** — cameras are pushed
as high (toward the root) as possible.

```kotlin
fun minCameraCover(root: TreeNode?): Int {
    var cameras = 0
    // 0 = uncovered, 1 = covered (no camera), 2 = has camera
    fun dfs(node: TreeNode?): Int {
        if (node == null) return 1                // null is "covered", needs nothing
        val l = dfs(node.left); val r = dfs(node.right)
        if (l == 0 || r == 0) { cameras++; return 2 }   // a child is uncovered → cover now
        return if (l == 2 || r == 2) 1 else 0           // seen a camera → covered, else uncovered
    }
    if (dfs(root) == 0) cameras++                 // root ended uncovered
    return cameras
}
```
**⏱️** `O(n)`. 💡 Tree DPs frequently reduce to **"what does each node report to its
parent"**; enumerating the small set of reportable states is the design step.

### Tree DP recap

| Problem | Each node returns | Combine at parent |
|---|---|---|
| House Robber III 337 | `(robThis, skipThis)` | pick per branch |
| Diameter 543 | height | update global with `l+r` |
| Max Path Sum 124 | best downward sum (≥0) | update global with `node+l+r` |
| Binary Tree Cameras 968 | state ∈ {uncovered, covered, camera} | place camera if child uncovered |

## Family 9 · Digit DP

**Shape.** "Count the integers in `[0, N]` (or `[L, R]`) with some **digit
property**" when `N` is astronomically large (up to `10¹⁸`). You cannot iterate the
numbers; instead you build them **digit by digit, left to right**, and DP over the
position plus a few flags. Brief but genuinely asked at Google/Meta for "count
numbers with ..." questions.

### The `(pos, tight, started, state)` template

- **`pos`** — index of the digit we are choosing (0 = most significant).
- **`tight`** — are we still equal to `N`'s prefix? If `tight`, the current digit
  may not exceed `N[pos]` (going higher would exceed `N`); if not tight, digits
  `0..9` are all free.
- **`started`** — have we placed a non-zero digit yet? Handles **leading zeros**,
  which matter when the property counts digits (e.g. "no two equal adjacent
  digits").
- **`state`** — the problem-specific carry: last digit, running remainder mod `m`,
  a bitmask of used digits, a count so far, etc.

Answer = count of full assignments of length = `len(N)` satisfying the property.
For the example below, **zero is included**: the all-leading-zero assignment is
the number `0`, counted exactly once. Memoise on `(pos, state)` only for the
`!tight && started` branch. You may cache `tight` and `started` if both are part
of the key, but it adds little because there are very few tight states; the compact
memo below deliberately stores only reusable free-prefix states.

```kotlin
// Count integers in [0, n] whose usual decimal representation has no equal
// adjacent digits. Zero is valid and is counted once.
fun countNoAdjacentEqual(n: Long): Long {
    if (n < 0L) return 0L                       // makes f(R) - f(L-1) safe for L = 0
    val digits = n.toString().map { it - '0' }
    val len = digits.size
    // memo[pos][lastDigit+1] for the free (!tight, started) region; -1 = unset
    val memo = Array(len) { LongArray(11) { -1L } }
    fun dfs(pos: Int, last: Int, tight: Boolean, started: Boolean): Long {
        if (pos == len) return 1L               // all-leading-zero path represents 0
        if (!tight && started && memo[pos][last + 1] != -1L) return memo[pos][last + 1]
        val hi = if (tight) digits[pos] else 9
        var count = 0L
        for (d in 0..hi) {
            if (started && d == last) continue                 // property: no repeat
            val nowStarted = started || d != 0
            count += dfs(pos + 1,
                         if (nowStarted) d else -1,
                         tight && d == digits[pos],
                         nowStarted)
        }
        if (!tight && started) memo[pos][last + 1] = count
        return count
    }
    return dfs(0, -1, true, false)
}
```

`Long` is required here for both the bound and the count. An `Int` version is
fine only for an explicitly `Int`-sized teaching input; it cannot represent the
advertised `N` near `10^18` or an answer of similar size.

#### Beginner contract and range semantics

| Question | Answer for this template |
|---|---|
| **What is counted?** | Integers in the inclusive range `[0,n]` whose normal decimal form has no equal neighbouring digits. Leading padding zeros are not digits of the number. |
| **What does `started` mean?** | `false` means every chosen digit so far is padding. Choosing another `0` keeps it false; choosing `1..9` starts the number. |
| **What does `tight` mean?** | The chosen prefix still equals `n`'s prefix, so the next digit is capped by `digits[pos]`. Choosing a smaller digit makes all later positions free. |
| **Why is zero special?** | The path that chooses padding zero at every position represents the single integer `0`; therefore the base returns `1`, not `0`. |
| **How is `[L,R]` handled?** | `count(R) - count(L-1)`. The `n < 0` guard makes `L=0` work: `count(-1)=0`. |
| **Pitfall** | If a problem excludes zero, change only the terminal rule to `if (started) 1 else 0` and document the contract as `[1,n]`. |

**Trace for `n = 20`.** The valid answer is **20**: every number in `[0,20]`
except `11`. The first chosen digit explains both flags:

| position / choice | `tight` after choice | `started` after choice | remaining choices | numbers represented | count |
|---|---|---|---|---|---:|
| pos 0 chooses `0` | `false` (`0 < 2`) | `false` | pos 1 may be `0..9` | all-zero path is `0`; non-zero last digit gives `1..9` | 10 |
| pos 0 chooses `1` | `false` (`1 < 2`) | `true`, `last=1` | pos 1 may be `0..9` except `1` | `10,12,13,...,19` | 9 |
| pos 0 chooses `2` | `true` (`2 == 2`) | `true`, `last=2` | bound forces pos 1 to `0` | `20` | 1 |
| **total** |  |  |  | every value in `[0,20]` except `11` | **20** |

Notice why leading zeros need `started`: the padded digits `00`, `01`, ..., `09`
must represent `0..9`, not invalid two-digit numbers with repeated or meaningful
leading zeros.

**⏱️** States are `O(len · propertyStates)` and each tries at most 10 digits; this
example has at most `len · 10` free started states, so time is
`O(len · 10 · 10)` and space is `O(len · 10)` plus recursion depth `O(len)`.
🐛 The classic bugs are: omitting the `n < 0` range guard; letting leading zeros
change the property; mixing `[0,n]` code with a `[1,n]` description; or caching a
state without including every flag that affects its future. **Alternative:** for
small `n`, brute-force enumeration is simpler and useful as a test oracle.
**Real problems:** *Numbers At Most N Given Digit Set (LC 902)*,
*Non-negative Integers without Consecutive Ones (LC 600)*, *Count of Integers
(LC 2719)*, *Numbers With Repeated Digits (LC 1012)*. For a range `[L, R]`, compute
`f(R) - f(L-1)`. The sample accepts and returns `Long`, so bounds near `10¹⁸`
and similarly sized counts remain representable. If a bound can exceed `Long`, accept
the decimal digits as a `String`; if the answer itself can exceed `Long`, return it
modulo the value requested by the problem or use an arbitrary-precision type.

## Family 10 · DP on state machines — the stock family

**The single most valuable unification in interview DP.** The six "Best Time to Buy
and Sell Stock" problems look different but are **one state machine** with the same
transitions. Learn the machine once and you solve all six by changing one or two
parameters. This is a frequent Amazon/Meta/Bloomberg sequence.

### The universal stock state machine

On each day you are in one of two **states**: `hold` (you own a share) or `cash`
(you don't). The transitions each day:

```mermaid
stateDiagram-v2
    [*] --> cash
    cash --> cash: rest (do nothing)
    cash --> hold: BUY (pay price, uses a transaction)
    hold --> hold: rest (keep holding)
    hold --> cash: SELL (gain price)
```

- **State.** `cash[i]` = max profit on day `i` **not** holding; `hold[i]` = max
  profit on day `i` **holding** a share.
- **Transitions.**
  `cash[i] = max( cash[i-1], hold[i-1] + price[i] )` (rest, or sell today)
  `hold[i] = max( hold[i-1], cash[i-1] - price[i] )` (rest, or buy today)
- **Base.** `cash[-1] = 0`, `hold[-1] = -∞` (can't hold before day 0).
- **Answer.** `cash[n-1]` (end in cash — never advantageous to end holding).

#### Base machine, day by day

Use **old** `cash` and `hold` to compute both new states. For unlimited
transactions and `prices = [3,1,4]`:

| day | price | previous `cash` | previous `hold` | new `cash = max(rest, sell)` | new `hold = max(rest, buy)` | meaning |
|---:|---:|---:|---:|---:|---:|---|
| before day 0 | — | `0` | `-∞` | — | — | no trade has happened |
| 0 | 3 | 0 | `-∞` | `max(0,-∞+3)=0` | `max(-∞,0-3)=-3` | either rest or buy at 3 |
| 1 | 1 | 0 | -3 | `max(0,-3+1)=0` | `max(-3,0-1)=-1` | replace the expensive buy with a buy at 1 |
| 2 | 4 | 0 | -1 | `max(0,-1+4)=3` | `max(-1,0-4)=-1` | sell the share bought at 1 |

The answer is `cash = 3`. The invariant is: after processing each day, `cash` and
`hold` are the best profits among **all** legal histories ending in those states.
We keep a negative `hold` because it includes the money paid for the share.

That is **Stock II (unlimited transactions, LC 122)** verbatim. Every other variant
is this machine with a tweak:

| Variant | Change to the machine | Extra state |
|---|---|---|
| **I — one transaction (121)** | buying resets from `0`, not `cash[i-1]`: `hold = max(hold, -price)` | none (k=1) |
| **II — unlimited (122)** | the base machine above | none |
| **III — at most 2 (123)** | add a transaction-count dimension `k ∈ {0,1,2}` | `k` |
| **IV — at most k (188)** | general `k`; if `k ≥ n/2` it degenerates to unlimited | `k` |
| **with cooldown (309)** | after selling you must rest one day → buy reads `cash[i-2]` | a `prevCash` |
| **with fee (714)** | subtract `fee` on each sell (or buy) | none |

#### How the transition changes by variant

Start from the unlimited base:
`newCash = max(oldCash, oldHold + p)` and
`newHold = max(oldHold, oldCash - p)`.

| Rule | Changed transition | Why that enforces the rule | Small example / expected result | Complexity | Main pitfall |
|---|---|---|---|---|---|
| **fee** | `newCash = max(oldCash, oldHold + p - fee)` | every completed buy/sell pair pays exactly one fee | `[1,3,2,8,4,9]`, fee `2` → `8` | `O(n)` / `O(1)` | subtracting the fee on both buy and sell |
| **cooldown** | `newHold = max(oldHold, cash[i-2] - p)` | a buy today cannot use profit from a sale yesterday | `[1,2,3,0,2]` → `3` | `O(n)` / `O(1)` | reading `cash[i-1]`, which permits sell-then-buy on adjacent days |
| **at most `k`** | `newHold[t] = max(oldHold[t], oldCash[t-1] - p)`; sell stays within `t` | opening the `t`-th position consumes one transaction budget | `k=2`, `[3,3,5,0,0,3,1,4]` → `6` | `O(nk)` / `O(k)` | updating `t` upward and accidentally reading today's `cash[t-1]` |
| **one transaction** | `newHold = max(oldHold, -p)` | every buy starts from zero profit, so a completed trade cannot fund another buy | `[7,1,5,3,6,4]` → `5` | `O(n)` / `O(1)` | using `oldCash-p`, which silently becomes Stock II |

**Alternative view.** Three explicit states—`hold`, `sold`, `rest`—make cooldown
easier to derive; the two-variable code below is the rolled form. For `k`, a
top-down state `(day, holding, transactionsLeft)` is often safer to derive first,
then convert to arrays once the transaction-count convention is fixed.

### Stock I, II, with fee — `O(1)` space

```kotlin
fun maxProfitI(prices: IntArray): Int {          // at most ONE transaction (121)
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    for (i in 1 until prices.size) {
        val p = prices[i]
        cash = maxOf(cash, hold + p)             // sell
        hold = maxOf(hold, -p)                   // buy resets from 0 → single txn
    }
    return cash
}

fun maxProfitII(prices: IntArray): Int {         // UNLIMITED transactions (122)
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    for (i in 1 until prices.size) {
        val p = prices[i]
        val prevCash = cash
        cash = maxOf(cash, hold + p)
        hold = maxOf(hold, prevCash - p)         // buy from accumulated cash
    }
    return cash
}

fun maxProfitWithFee(prices: IntArray, fee: Int): Int {   // (714)
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    for (i in 1 until prices.size) {
        val p = prices[i]
        val prevCash = cash
        cash = maxOf(cash, hold + p - fee)       // pay fee on sell
        hold = maxOf(hold, prevCash - p)
    }
    return cash
}
```

The mathematical base still uses `hold[-1] = -∞`; the rolled code materialises
day 0 directly as `hold = -prices[0]`. This avoids evaluating arithmetic such as
`Int.MIN_VALUE + price - fee`, which can wrap below `Int.MIN_VALUE` when the fee
exceeds the first price.

### Stock with Cooldown (LC 309)

After a **sell**, the next day is a forced rest. So a **buy today** must come from
cash **two days ago** (not yesterday), because yesterday might have been the
mandatory cooldown:

```kotlin
fun maxProfitCooldown(prices: IntArray): Int {
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    var prevCash = 0                                  // after day 0: cash[-1]
    for (i in 1 until prices.size) {
        val p = prices[i]
        val curCashBefore = cash
        cash = maxOf(cash, hold + p)             // sell today
        hold = maxOf(hold, prevCash - p)         // buy uses cash from 2 days ago
        prevCash = curCashBefore
    }
    return cash
}
```

### Stock III & IV — the `k`-transaction dimension

**Recipe (IV, LC 188).** (1) `hold[t]` / `cash[t]` = best profit using **at most `t`
transactions**, currently holding / not. A transaction is counted on **buy**. (2)
`cash[t] = max(cash[t], hold[t] + p)`; `hold[t] = max(hold[t], cash[t-1] - p)` (the
`t-1` is where a new transaction is "spent"). (3) all `cash = 0`, `hold = -∞`. (4)
day outer, `t` **descending**. Descending is required for this in-place old-state
recurrence: when updating `hold[t]`, `cash[t-1]` must still be yesterday's value.
Alternatively copy/snapshot `oldCash` and `oldHold` arrays first; then any `t`
order is correct because every transition reads only the snapshots. (5) `cash[k]`.

```kotlin
fun maxProfitIV(k: Int, prices: IntArray): Int {
    if (prices.isEmpty() || k == 0) return 0
    if (k >= prices.size / 2) return maxProfitII(prices)   // unlimited regime
    val cash = IntArray(k + 1)
    val hold = IntArray(k + 1) { Int.MIN_VALUE }
    for (p in prices)
        for (t in k downTo 1) {                            // t descending
            cash[t] = maxOf(cash[t], hold[t] + p)          // sell (t-th txn)
            // cash[t-1] is still from yesterday because smaller t is not updated yet.
            hold[t] = maxOf(hold[t], cash[t - 1] - p)      // buy → consumes one txn
        }
    return cash[k]
}
```
**⏱️** `O(n·k)` time, `O(k)` space. **Stock III (123)** is just `k = 2`. 💡 The
`k ≥ n/2` short-circuit matters: with that many allowed transactions the cap is
irrelevant (you can't make more than `n/2` profitable trades), so fall back to the
`O(n)` unlimited machine and avoid a huge `k`.

### 🧠 Why "end in cash" and why buy consumes the transaction

- **End in cash.** Holding a share at the end means you spent money you never
  recovered; selling (or never buying) always dominates → the answer is a `cash`
  state.
- **Count the transaction on buy (or sell — pick one).** A round trip is one
  transaction; charging it at the buy step and reading `cash[t-1]` cleanly enforces
  "you may open at most `k` positions". Charging on sell also works; just be
  consistent, or you double-count.

### Stock family recap

| Problem | k | Special rule | Space |
|---|---|---|---|
| Stock I 121 | 1 | buy resets from 0 | `O(1)` |
| Stock II 122 | ∞ | base machine | `O(1)` |
| Stock III 123 | 2 | `k`-dimension, k=2 | `O(1)` |
| Stock IV 188 | k | degenerate if `k≥n/2` | `O(k)` |
| Cooldown 309 | ∞ | buy from `cash[i-2]` | `O(1)` |
| Fee 714 | ∞ | subtract fee on sell | `O(1)` |

## Space optimisation as a technique

Space optimisation is **mechanical** once the table works. Do it *last*, and only if
asked or if memory is genuinely tight.

### The rolling-array rule

> **If `dp[i]` depends only on rows `i-1` (and maybe `i-2`), you never need rows
> older than that.** Keep a window: one array for "previous row", one for "current"
> (or two/three variables for 1-D).

| Table dependency | Reduce to | Example |
|---|---|---|
| `dp[i]` reads `dp[i-1]`, `dp[i-2]` | **2 variables** | Fibonacci, House Robber |
| previous-row up `dp[i-1][j]` + current-row left `dp[i][j-1]` | one array: `dp[j]` is old/up before writing; `dp[j-1]` is new/left | Unique Paths and similar grids |
| previous-row up + current-row left + previous diagonal | one array + saved `prevDiag` | Edit Distance, LCS |
| previous-row `dp[i-1][c]` and `dp[i-1][c-w]` | one array, capacity **descending** so `dp[c-w]` is still old | 0/1 knapsack |
| current-row `dp[i][c-w]` for a reusable item | one array, capacity **ascending** so `dp[c-w]` is already new | unbounded knapsack |

### The two-variable / saved-corner trick (2-D → 1-D)

When collapsing `dp[i][j]` to a single row and the recurrence needs the **diagonal**
`dp[i-1][j-1]`, that cell gets overwritten before you read it. Save it in a
`prevDiag` variable *before* the write:

```kotlin
// Edit Distance in O(m) space
fun minDistance(a: String, b: String): Int {
    val n = a.length; val m = b.length
    val dp = IntArray(m + 1) { it }                 // dp[0][j] = j
    for (i in 1..n) {
        var prevDiag = dp[0]                         // dp[i-1][0]
        dp[0] = i                                    // dp[i][0] = i
        for (j in 1..m) {
            val tmp = dp[j]                          // this is dp[i-1][j] (about to overwrite)
            dp[j] = if (a[i - 1] == b[j - 1]) prevDiag
                    else 1 + minOf(prevDiag, dp[j], dp[j - 1])
            prevDiag = tmp                           // becomes dp[i-1][j-1] for next j
        }
    }
    return dp[m]
}
```

### ⚠ When you CANNOT optimise space

**If you use the simple backward walk**, you generally need the whole table (or
parent pointers), because rolling arrays discard earlier decisions. That is the
best default interview answer, but alternatives exist: Hirschberg reconstructs an
LCS with linear space, and recomputation/checkpointing can exchange more time for
less memory. So: **value only → roll aggressively; solution required → keep
history unless you deliberately choose a reconstruction trade-off.**

---

## Reconstructing the actual solution

Interviewers love the follow-up *"don't just give me the max value — tell me the
actual subsequence / items / path."* Two ways:

### Method A — walk the table backward

Keep the full `dp` table and, starting from the answer cell, **re-derive which
choice was taken** by checking which predecessor the value came from. You saw this
in [LCS reconstruction](#reconstructing-the-lcs-not-just-its-length): at each cell,
match ⇒ diagonal, else move toward the neighbour whose value you used. No extra
storage beyond the table.

### Method B — parent pointers

Store, per state, **which choice produced it** (`from[i]`, `pick[i]`), then follow
the chain from the answer back to the base case.

```kotlin
// 0/1 knapsack: report WHICH items are taken
fun knapsackItems(w: IntArray, v: IntArray, W: Int): List<Int> {
    val n = w.size
    val dp = Array(n + 1) { IntArray(W + 1) }
    for (i in 1..n) for (c in 0..W) {
        dp[i][c] = dp[i - 1][c]
        if (w[i - 1] <= c)
            dp[i][c] = maxOf(dp[i][c], v[i - 1] + dp[i - 1][c - w[i - 1]])
    }
    val taken = ArrayList<Int>()
    var c = W
    for (i in n downTo 1) {
        if (dp[i][c] != dp[i - 1][c]) {              // value changed ⇒ item i-1 was taken
            taken.add(i - 1); c -= w[i - 1]
        }
    }
    return taken.reversed()
}
```
💡 The trick: `dp[i][c] != dp[i-1][c]` means item `i-1` **must** have been used to
achieve `dp[i][c]`; subtract its weight and continue. This is why reconstruction
needs the **full 2-D table**, not the rolled 1-D one.

---

## When DP is the wrong tool

DP is a hammer; not everything is a nail. Reach for something else when:

| Symptom | Better tool |
|---|---|
| A **local greedy choice is provably optimal** (exchange argument holds) | **Greedy** — `O(n)` beats `O(n²)` DP. Jump Game, interval scheduling. See [16 · Greedy](16-greedy.md). |
| The state space is **exponential and irreducible** (e.g. `n > 20` but you need subsets) | Approximation, meet-in-the-middle, branch & bound, or accept NP-hardness |
| It is really **shortest path** with weights | Dijkstra / Bellman-Ford / BFS (a DAG-DP in disguise, but the graph tools are cleaner). See [13 · Graphs](13-graphs-fundamentals.md) & [14 · Graphs Advanced](14-graphs-advanced.md). |
| Recursive partitions are independent (merge sort, quickselect) | Memoisation adds nothing; use divide & conquer. Tree/DAG DP can still evaluate each distinct state once even without repeated recursion. |
| A proposed state loses needed history (for example, vertex-only longest simple path) | Enlarge the state if feasible. Exact `(visitedMask, vertex)` DP exists for small graphs but costs `O(2ⁿ·n²)`; no polynomial-size state is known in general. |
| You need **all** solutions, not an optimum/count | Backtracking. See [15 · Backtracking](15-recursion-and-backtracking.md). |

💡 **The greedy-vs-DP decision** is the one most often tested. If you can prove the
greedy choice never needs to be undone (exchange argument / matroid), greedy wins.
If a locally-suboptimal choice can lead to a globally-better outcome, you need DP's
"try all choices" breadth.

---

## ⚠ Kotlin specifics for DP

Kotlin details that bite in interviews and on the JVM:

- **Allocate 2-D arrays correctly.** `Array(n) { IntArray(m) }` gives `n` **distinct**
  int rows (zero-filled). ⚠️ `Array(n) { IntArray(m) }` is right; a common mistake is
  reusing one inner array. For a fill value: `Array(n) { IntArray(m) { -1 } }`.
- **Memo sentinels.** `IntArray(n) { -1 }` when the real answer is always `≥ 0`. If
  `0`/`-1` can be legitimate answers, use `Array<Int?>(n) { null }` or a parallel
  `BooleanArray` "computed" flag. Sentinel `Int.MAX_VALUE/2` (not `MAX_VALUE`) as
  "∞" so `∞ + cost` doesn't **overflow**.
- **Sparse states → `HashMap` with an encoded key.** When the state is huge but few
  states are reachable (digit DP, big coordinates), memoise in a
  `HashMap<Long, Int>` with a **packed key**: `val key = i.toLong() * M + j`. Prefer
  `Long` keys over `Pair<Int,Int>` to avoid object allocation and boxing.
- **Avoid boxing in hot loops.** `IntArray`/`LongArray` are primitive-backed;
  `Array<Int>`/`List<Int>` **box** every element. In tight DP always use the
  primitive arrays. Returning `Pair<Int,Int>` boxes twice per call — for very hot
  tree DP, return an `IntArray(2)` or encode two ints into a `Long`.
- **Deep recursion → `StackOverflowError`.** The JVM default stack overflows around
  a **few thousand** frames. Top-down DP on a chain of `n = 10⁵` (e.g. a degenerate
  linked-list-shaped input) will crash. Fixes: convert to **bottom-up**, or raise
  the stack by running the work on a `Thread(null, { ... }, "dp", stackSize)` with a
  bigger stack. Mention this trade-off — it is a real gotcha the table form avoids.
- **`ushr` for midpoints**, and Kotlin's bitwise ops are the **named** infix
  functions `and`, `or`, `xor`, `shl`, `shr`, `ushr`, `inv()` — **not** `&`, `|`,
  `>>` (see [18 · Bit Manipulation](18-bit-manipulation.md)). `1 shl n` builds a
  bitmask; mind operator precedence — parenthesise `(1 shl n) - 1`.
- **`Long` for products / counts.** Counting DPs (paths, decodings) can exceed
  `Int`; either take everything **mod `1_000_000_007`** as the problem asks, or use
  `Long`. `MOD` arithmetic: keep values reduced each step.

```kotlin
// Packed-key sparse memo pattern
val memo = HashMap<Long, Int>()
fun key(i: Int, j: Int) = i.toLong() * 100_000L + j      // choose a base > max j
fun solve(i: Int, j: Int): Int =
    memo.getOrPut(key(i, j)) { /* compute from smaller states */ 0 }
```

---

## 📝 A DP debugging checklist

When a DP is wrong, run this list **in order** — it catches ~all interview bugs:

1. **Print the table.** For 1-D/2-D, dump `dp` and eyeball it against a hand-worked
   tiny input. Most bugs are visible instantly.
2. **Check the base cases.** Plug the smallest input into your Step-1 sentence. Is
   `dp[0]` (empty) `0`, `1`, or `true`? Counting DPs almost always seed `dp[0] = 1`
   (one way to do nothing); feasibility seeds `dp[0] = true`.
3. **Check the iteration order** against the recurrence (Step 4). Reads smaller
   indices ⇒ ascending; larger ⇒ descending; both ⇒ by length. A wrong direction
   reads *unfilled* cells (silently zero) → wrong answers.
4. **Off-by-one: lengths vs indices.** Adopt the convention **`dp[i]` = "first `i`
   items/characters"**, so `dp` has size `n+1`, `dp[0]` is the empty case, and the
   current element is `arr[i-1]`. Be consistent; mixing "first `i`" with "ending at
   `i`" is the #1 cause of confusion.
5. **Sentinel sanity.** Is your "not computed" / "∞" value impossible as a real
   answer? Does `∞ + cost` overflow? (Use `Int.MAX_VALUE / 2`.)
6. **Transition completeness.** Did you enumerate **every** choice at a state? A
   missing branch (forgot the "skip" option, forgot the two-digit decode) silently
   undercounts.
7. **Answer cell.** Is the answer `dp[n]`, `max(dp)`, or a reconstruction? "Ending
   at `i`" states aggregate with `max`; "first `i`" states read `dp[n]`.
8. **Overlap actually happening?** If it's slow, confirm the memo key captures the
   *whole* state — a missing dimension means cache hits return stale answers (wrong)
   or never hit (slow).

## 📋 Problem set — dynamic programming

DP is the highest-leverage topic in a big-tech loop, so this set is deliberately
large: **6 fully-worked problems** (each run through the 5-step recipe with a dry
run) plus a **30-problem trigger table** spanning all ten families. Order is easy →
hard; ⭐ marks the must-dos (heavy Blind 75 / NeetCode 150 overlap).

> **How to practise.** For each problem, *derive* the state from the recipe before
> looking at the answer. If you can state `dp[i]`'s meaning in one English sentence
> and write the recurrence, the code is mechanical. Speed comes from recognising the
> **family**, not from memorising code.

### Worked-problem contract audit

Each row decodes the prompt before any code. The examples also make the expected
output explicit.

| Problem | Paraphrased input → expected output | Information inferred from the question | First safe approach | Alternative comparison |
|---|---|---|---|---|
| Climbing Stairs | `n=5` → `8` step sequences | order matters; last move is 1 or 2; answers for smaller heights repeat | recursive last-step split, then memo/table | closed-form Fibonacci is numerically fragile; matrix power is useful only for enormous `n` |
| Coin Change | `coins=[1,2,5], amount=6` → `2` | unlimited reuse; minimise count; unreachable totals need a sentinel | memoise remaining amount, then forward unbounded table | BFS also finds the minimum but stores a frontier; greedy fails for denominations such as `[1,3,4]` |
| LIS | `[10,9,2,5,3,7,101,18]` → `4` | subsequence preserves order but may skip; “strict” controls lower bound | `O(n²)` ending-at-index DP | `tails` improves to `O(n log n)` but does not reconstruct without predecessor metadata |
| Unique Paths II | centre-blocked `3×3` grid → `2` paths | only right/down; last moves are disjoint; obstacle means zero incoming paths | 2-D memo/table | combinatorics works only without obstacles; rolling row saves space |
| Edit Distance | `"horse" → "ros"` → `3` edits | prefixes are sufficient; mismatch exposes exactly insert/delete/replace | memoise `(i,j)`, then prefix table | BFS on strings has an enormous candidate space; rolling DP loses simple reconstruction |
| Maximum Product Subarray | `[2,3,-2,4]` → `6` | contiguity permits an ending-at-index state; negative values swap best/worst roles | carry max and min products ending here | enumerating subarrays is `O(n²)`; ordinary Kadane is wrong because it discards the minimum |

### Worked-problem DP traceability ledger

This is the checklist to reproduce beside the code. “Space” is an optimisation,
not a change to the recurrence.

| Problem | State definition | Recurrence | Bases | Fill order | Answer | Space |
|---|---|---|---|---|---|---|
| Climbing Stairs | `dp[i]`: ways to reach height `i` | `dp[i-1]+dp[i-2]` | `dp[0]=dp[1]=1` | `i` increasing | `dp[n]` | last 2 cells |
| Coin Change | `dp[a]`: minimum coins for exact amount `a` | `min(dp[a], 1+dp[a-c])` | `dp[0]=0`, others `∞` | coin outer, `a` increasing | `dp[amount]`, or `-1` | one `amount+1` row |
| LIS | `dp[i]`: LIS ending exactly at `i` | `1+max(dp[j])` for valid `j<i` | every `dp[i]=1` | `i` increasing | `max(dp)` | full `O(n)` row; `tails` is a different representation |
| Unique Paths II | `dp[r][c]`: paths reaching cell `(r,c)` | obstacle → `0`; else `up+left` | start `1` unless blocked | rows and columns increasing | bottom-right cell | one row; `dp[c]` is up, `dp[c-1]` left |
| Edit Distance | `dp[i][j]`: edits between prefixes of lengths `i,j` | match → diagonal; else `1+min(diag,up,left)` | `dp[i][0]=i`, `dp[0][j]=j` | both increasing | `dp[n][m]` | one row + saved diagonal if no reconstruction |
| Maximum Product Subarray | `maxEnd/minEnd`: extreme products ending at `i` | extrema of `x`, `x·oldMax`, `x·oldMin` | both equal `nums[0]` | `i` increasing | max of every `maxEnd` | two states + global best |

### 🧩 Worked: 1. Climbing Stairs (LC 70)

🔗 **[LeetCode 70 · Climbing Stairs](https://leetcode.com/problems/climbing-stairs/)** — *Easy*

**Easy · the "hello world" of DP — proves you can run the whole pipeline.**

**Restate.** You climb `n` stairs, `1` or `2` at a time. How many distinct ways to
the top?

**The trigger.** "Number of ways" + "each step is a small local choice" ⇒ counting
1-D DP.

**Brute force.** Recurse `ways(n) = ways(n-1) + ways(n-2)`; `O(2ⁿ)` — the recursion
tree recomputes `ways(n-2)` everywhere ⇒ overlap ⇒ memoise.

**Key insight.** To stand on step `n` you arrived from `n-1` (a 1-step) or `n-2` (a
2-step); those are disjoint and cover all ways ⇒ **sum**. It is Fibonacci.

**Recipe.** State `dp[i]` = #ways to reach step `i`; recurrence `dp[i]=dp[i-1]+dp[i-2]`;
base `dp[0]=dp[1]=1`; order ascending; answer `dp[n]`; space → 2 vars.

```kotlin
fun climbStairs(n: Int): Int {
    var a = 1; var b = 1
    repeat(n - 1) { val c = a + b; a = b; b = c }
    return b
}
```

**Dry run — `n = 5`:**

| step | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| ways | 1 | 2 | 3 | 5 | 8 |

**⏱️** `O(n)` time, `O(1)` space. **Why it works:** the two arrival routes partition
the ways with no overlap or omission. **Variants:** steps of size `1..k` (window
sum); *Min Cost Climbing Stairs (746)*; *Fibonacci (509)* / *Tribonacci (1137)*.

### 🧩 Worked: 2. Coin Change (LC 322)

🔗 **[LeetCode 322 · Coin Change](https://leetcode.com/problems/coin-change/)** — *Medium*

**Medium · ⭐ the canonical unbounded-knapsack minimisation — extremely common.**

**Restate.** Given coin denominations (unlimited supply) and an `amount`, return the
**fewest** coins that sum to `amount`, or `-1` if impossible.

**The trigger.** "Fewest / minimum count to reach a target" + "reuse allowed" ⇒
unbounded knapsack, **min** objective.

**Brute force.** Try every coin at every amount recursively: `O(coinsᵃᵐᵒᵘⁿᵗ)`.
Overlaps massively (`amount - c` recurs from many coins) ⇒ DP.

**Key insight.** `dp[a]` depends only on `dp[a - coin]` for each coin — the last
coin used. Forward iteration lets a coin be reused (unbounded).

**Recipe.** State `dp[a]` = fewest coins to make `a`; recurrence
`dp[a] = min(dp[a], dp[a-coin] + 1)`; base `dp[0]=0`, else `∞`; order: coins outer,
amount **ascending** (reuse); answer `dp[amount]` (or `-1` if still `∞`).

```kotlin
fun coinChange(coins: IntArray, amount: Int): Int {
    val dp = IntArray(amount + 1) { amount + 1 }     // amount+1 acts as ∞
    dp[0] = 0
    for (coin in coins)
        for (a in coin..amount)
            dp[a] = minOf(dp[a], dp[a - coin] + 1)
    return if (dp[amount] > amount) -1 else dp[amount]
}
```

**Dry run — `coins = [1,2,5]`, `amount = 6`** (dp after each coin):

| dp index | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| init | 0 | ∞ | ∞ | ∞ | ∞ | ∞ | ∞ |
| after **1** | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
| after **2** | 0 | 1 | 1 | 2 | 2 | 3 | 3 |
| after **5** | 0 | 1 | 1 | 2 | 2 | **1** | **2** |

Answer `dp[6] = 2` (`5 + 1`). **⏱️** `O(amount · coins)` time, `O(amount)` space.
**Why it works:** every optimal solution ends in *some* coin; taking the min over
that last coin explores all optima. **Variants:** *Coin Change II (518)* switches to
**counting** with outer-coin ordering; *Perfect Squares (279)* is Coin Change with
coins = squares; *Combination Sum IV (377)* counts ordered ways (outer amount).

### 🧩 Worked: 3. Longest Increasing Subsequence (LC 300)

🔗 **[LeetCode 300 · Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/)** — *Medium*

**Medium · ⭐ two algorithms, and the `O(n log n)` one is a senior signal.**

**Restate.** Length of the longest strictly increasing subsequence.

**The trigger.** "Longest ... subsequence" with an order constraint ⇒ 1-D DP over
"ending at `i`", upgradable with binary search.

**Brute force.** Enumerate all `2ⁿ` subsequences ⇒ exponential.

**Key insight (`O(n²)`).** `dp[i]` = LIS length **ending at `i`** =
`1 + max(dp[j])` over `j < i` with `nums[j] < nums[i]`. **Key insight
(`O(n log n)`).** Maintain `tails[]` = smallest tail for each achievable length;
binary-search each element's slot (see
[the tails-array explanation](#-the-tails-array-is-not-the-lis--but-its-length-is-correct)).

```kotlin
fun lengthOfLIS(nums: IntArray): Int {          // O(n log n)
    val tails = ArrayList<Int>()
    for (x in nums) {
        var lo = 0; var hi = tails.size
        while (lo < hi) { val m = (lo + hi) ushr 1; if (tails[m] < x) lo = m + 1 else hi = m }
        if (lo == tails.size) tails.add(x) else tails[lo] = x
    }
    return tails.size
}
```

**Dry run (`O(n²)` view) — `nums = [10,9,2,5,3,7,101,18]`:**

| i | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| num | 10 | 9 | 2 | 5 | 3 | 7 | 101 | 18 |
| dp | 1 | 1 | 1 | 2 | 2 | 3 | 4 | 4 |

`max(dp) = 4`. **⏱️** `O(n²)` or `O(n log n)` time, `O(n)` space. **Why it works:**
the "ending at `i`" framing makes each state a clean extension of a smaller one;
`max(dp)` because the LIS can end anywhere. **Variants:** *Number of LIS (673)*
(carry counts); *Russian Doll Envelopes (354)* (2-D → sort + LIS); *Longest String
Chain (1048)*; *Maximum Length of Pair Chain (646)*.

### 🧩 Worked: 4. Unique Paths II (LC 63)

🔗 **[LeetCode 63 · Unique Paths II](https://leetcode.com/problems/unique-paths-ii/)** — *Medium*

**Medium · grid DP with a twist that catches people — obstacles.**

**Restate.** Count top-left → bottom-right paths (right/down only) on a grid where
some cells are blocked.

**The trigger.** "Grid" + "count paths" + "moves in fixed directions" ⇒ 2-D lattice
DP.

**Brute force.** Recurse from each cell into right+down; `O(2^(m+n))`. Overlaps at
shared cells ⇒ DP.

**Key insight.** A blocked cell contributes **0** paths; otherwise
`dp[r][c] = dp[r-1][c] + dp[r][c-1]`. The first row/column stop propagating after the
first obstacle.

**Recipe.** State `dp[r][c]` = #paths to `(r,c)`; recurrence sum of up+left (or 0 if
blocked); base `dp[0][0] = 1` unless blocked; order both ascending; answer
`dp[m-1][n-1]`; space → rolling row.

```kotlin
fun uniquePathsWithObstacles(grid: Array<IntArray>): Int {
    val n = grid[0].size
    val dp = IntArray(n)
    dp[0] = if (grid[0][0] == 1) 0 else 1
    for (r in grid.indices) for (c in 0 until n) {
        if (grid[r][c] == 1) dp[c] = 0                       // obstacle → unreachable
        else if (c > 0) dp[c] += dp[c - 1]                   // dp[c] is "up", dp[c-1] "left"
    }
    return dp[n - 1]
}
```

**Dry run — grid `[[0,0,0],[0,1,0],[0,0,0]]`** (rolling `dp` after each row):

| after row | dp[0] | dp[1] | dp[2] |
|---|---|---|---|
| row 0 | 1 | 1 | 1 |
| row 1 (obstacle at c=1) | 1 | 0 | 1 |
| row 2 | 1 | 1 | 2 |

Answer `2`. **⏱️** `O(mn)` time, `O(n)` space. **Why it works:** paths into a cell
partition by their last move (from up or from left), disjoint and complete; blocked
cells inject zero. **Variants:** *Unique Paths (62)* (no obstacles); *Minimum Path
Sum (64)* (min instead of sum); *Cherry Pickup (741)* (two agents).

### 🧩 Worked: 5. Edit Distance (LC 72)

🔗 **[LeetCode 72 · Edit Distance](https://leetcode.com/problems/edit-distance/)** — *Medium*

**Hard · ⭐ the string-DP archetype; appears verbatim at Google/Amazon.**

**Restate.** Minimum insert/delete/replace operations to turn `word1` into `word2`.

**The trigger.** "Transform one string into another with per-character operations" ⇒
two-sequence `dp[i][j]` over prefixes.

**Brute force.** Recurse on the last characters with 3 branches; `O(3^(n+m))`.
Overlaps on `(i,j)` ⇒ DP.

**Key insight.** If the last chars match, no cost and recurse on `(i-1,j-1)`; else
pay 1 and take the best of replace `(i-1,j-1)`, delete `(i-1,j)`, insert `(i,j-1)`
(see [the three-transition diagram](#-why-exactly-three-transitions)).

```kotlin
fun minDistance(a: String, b: String): Int {
    val n = a.length; val m = b.length
    val dp = Array(n + 1) { IntArray(m + 1) }
    for (i in 0..n) dp[i][0] = i
    for (j in 0..m) dp[0][j] = j
    for (i in 1..n) for (j in 1..m)
        dp[i][j] = if (a[i - 1] == b[j - 1]) dp[i - 1][j - 1]
                   else 1 + minOf(dp[i - 1][j - 1], dp[i - 1][j], dp[i][j - 1])
    return dp[n][m]
}
```

**Dry run — `a = "horse"`, `b = "ros"`:**

|       | ∅ | r | o | s |
|-------|---|---|---|---|
| **∅** | 0 | 1 | 2 | 3 |
| **h** | 1 | 1 | 2 | 3 |
| **o** | 2 | 2 | 1 | 2 |
| **r** | 3 | 2 | 2 | 2 |
| **s** | 4 | 3 | 3 | 2 |
| **e** | 5 | 4 | 4 | 3 |

Answer `dp[5][3] = 3` (replace `h→r`, delete `r`, delete `e` — one of several
3-op scripts). **⏱️** `O(nm)` time, `O(m)` space (rolled with a saved diagonal).
**Why it works:** the three operations are exactly the ways to reduce *some* prefix
by one character, so the min over them is optimal by substructure. **Variants:**
*Distinct Subsequences (115)*; *Delete Operation for Two Strings (583)* = `n+m−2·LCS`;
*One Edit Distance (161)*.

### 🧩 Worked: 6. Maximum Product Subarray (LC 152)

🔗 **[LeetCode 152 · Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/)** — *Medium*

**Medium · ⭐ the "carry two states" twist people miss.**

**Restate.** Find the contiguous subarray with the largest **product**.

**The trigger.** "Max contiguous product" — like Kadane, but multiplication ⇒ signs
flip, so a single running max is insufficient.

**Brute force.** All `O(n²)` subarrays, product each ⇒ `O(n²)`.

**Key insight.** A negative number turns the **smallest** (most negative) product
into the largest. So track **both** the max and the min product ending at `i`; on a
negative element they **swap roles**.

**Recipe.** State `(maxEnd, minEnd)` ending at `i`; recurrence
`maxEnd = max(x, x·maxEnd, x·minEnd)`, `minEnd = min(x, x·maxEnd_old, x·minEnd)`;
base = `nums[0]`; order ascending; answer = max over all `maxEnd`.

```kotlin
fun maxProduct(nums: IntArray): Int {
    var maxEnd = nums[0]; var minEnd = nums[0]; var best = nums[0]
    for (i in 1 until nums.size) {
        val x = nums[i]
        val a = x * maxEnd; val b = x * minEnd
        maxEnd = maxOf(x, a, b)
        minEnd = minOf(x, a, b)
        best = maxOf(best, maxEnd)
    }
    return best
}
```

**Dry run — `nums = [2,3,-2,4]`:**

| i | num | maxEnd | minEnd | best |
|---|---|---|---|---|
| 0 | 2 | 2 | 2 | 2 |
| 1 | 3 | 6 | 3 | 6 |
| 2 | −2 | −2 | −12 | 6 |
| 3 | 4 | 4 | −48 | 6 |

Answer `6` (`[2,3]`). **⏱️** `O(n)` time, `O(1)` space. **Why it works:** carrying the
min preserves the "a future negative can resurrect a large positive" possibility —
the missing state Kadane didn't need. **Variants:** *Maximum Subarray (53)* (sum,
one state); *Subarray Product Less Than K (713)* (sliding window, not DP).

### The trigger table — 30 more DP problems

Every row names the **family**, the phrase that triggers it, and the one-sentence
insight. `dp[i]` uses the "first `i`" convention throughout.

**Easy / warm-up**

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) ⭐ | E | #ways, 1/2 steps | Fibonacci recurrence | O(n) / O(1) |
| 746 | [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | E | min cost, 1/2 steps | `cost[i]+min(dp[i-1],dp[i-2])` | O(n) / O(1) |
| 198 | [House Robber](https://leetcode.com/problems/house-robber/) ⭐ | E→M | no two adjacent | `max(dp[i-1], nums[i]+dp[i-2])` | O(n) / O(1) |
| 121 | Best Time to Buy/Sell Stock ⭐ | E | one transaction | min price so far, max spread | O(n) / O(1) |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) ⭐ | M | max contiguous sum | Kadane: `nums[i]+max(0,dp[i-1])` | O(n) / O(1) |
| 509 | [Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) | E | fib / tribonacci | rolling window | O(n) / O(1) |

**Medium**

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) ⭐ | M | fewest coins | unbounded knapsack, min | O(A·C) |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) ⭐ | M | count combinations | **outer coin**, inner amount | O(A·C) |
| 377 | [Combination Sum IV](https://leetcode.com/problems/combination-sum-iv/) | M | count ordered sums | **outer amount**, inner num | O(A·n) |
| 300 | Longest Increasing Subseq ⭐ | M | longest increasing subseq | patience + binary search | O(n log n) |
| 673 | Number of LIS | M | count the LIS | carry `count[i]` beside `dp[i]` | O(n²) |
| 91 | [Decode Ways](https://leetcode.com/problems/decode-ways/) ⭐ | M | digit→letter decodings | 1-digit + 2-digit split; `'0'` traps | O(n) / O(1) |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) ⭐ | M | segment into dict words | OR over cuts; cap by max word len | O(n·L²) shown; O(nL) with trie/index scan |
| 152 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) ⭐ | M | max contiguous product | track max **and** min ending here | O(n) / O(1) |
| 62 | [Unique Paths](https://leetcode.com/problems/unique-paths/) ⭐ | M | grid paths right/down | `dp[r][c]=up+left` | O(mn) / O(n) |
| 64 | [Minimum Path Sum](https://leetcode.com/problems/minimum-path-sum/) ⭐ | M | min-cost grid path | `grid+min(up,left)` | O(mn) / O(n) |
| 931 | [Minimum Falling Path Sum](https://leetcode.com/problems/minimum-falling-path-sum/) | M | min falling path | 3 predecessors per cell | O(n²) |
| 416 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) ⭐ | M | split into equal halves | subset-sum to `total/2` (reverse loop) | O(n·S) |
| 494 | [Target Sum](https://leetcode.com/problems/target-sum/) | M | assign `+`/`−` to hit target | reduce to subset-sum `P=(t+Σ)/2` | O(n·S) |
| 1049 | [Last Stone Weight II](https://leetcode.com/problems/last-stone-weight-ii/) | M | smash to min residue | subset closest to `Σ/2` | O(n·S) |
| 279 | [Perfect Squares](https://leetcode.com/problems/perfect-squares/) | M | fewest squares to `n` | unbounded knapsack, coins = squares | O(n√n) |
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) ⭐ | M | longest palindrome substring | expand around 2n−1 centres | O(n²) / O(1) |
| 516 | Longest Palindromic Subseq | M | longest palindrome subseq | `LCS(s, reverse(s))` | O(n²) |
| 1143 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) ⭐ | M | subsequence common to both | match → diagonal+1, else max | O(nm) |
| 718 | Max Length Repeated Subarray | M | longest common **substring** | reset to 0 on mismatch | O(nm) |
| 213 | [House Robber II](https://leetcode.com/problems/house-robber-ii/) | M | houses in a **circle** | max of two linear runs | O(n) / O(1) |
| 337 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | M | tree, no adjacent | return `(rob, skip)` tuple | O(n) |
| 96 | [Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) | M | count distinct BSTs | Catalan: `Σ dp[j]·dp[i-1-j]` | O(n²) |
| 221 | [Maximal Square](https://leetcode.com/problems/maximal-square/) ⭐ | M | largest all-1 square | `1+min(up,left,diag)` | O(mn) |
| 309 | Buy/Sell with Cooldown ⭐ | M | rest a day after selling | state machine; buy from `cash[i-2]` | O(n) / O(1) |
| 714 | Buy/Sell with Fee | M | fee per transaction | subtract `fee` on sell | O(n) / O(1) |
| 343 | [Integer Break](https://leetcode.com/problems/integer-break/) | M | max product of a partition | `max(j·(i-j), j·dp[i-j])` | O(n²) |

**Hard**

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| 72 | [Edit Distance](https://leetcode.com/problems/edit-distance/) ⭐ | H | min edits between strings | 3 transitions: replace/delete/insert | O(nm) |
| 10 | [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) ⭐ | H | regex with `.` and `*` | `*` = zero copies OR one-more-copy | O(nm) |
| 44 | [Wildcard Matching](https://leetcode.com/problems/wildcard-matching/) | H | `?` and `*` globbing | `*`: `dp[i][j-1] ∨ dp[i-1][j]` | O(nm) |
| 115 | [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | H | count B as subseq of A | `dp[i-1][j] + [match]dp[i-1][j-1]` | O(nm) |
| 97 | [Interleaving String](https://leetcode.com/problems/interleaving-string/) | H | interleave A,B → C | step from the side matching `C` | O(nm) |
| 132 | [Palindrome Partitioning II](https://leetcode.com/problems/palindrome-partitioning-ii/) | H | min palindrome cuts | `cut[i]=min(cut[j]+1)` over pal tails | O(n²) |
| 312 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) ⭐ | H | burst for coins, neighbours merge | think **last** to burst; interval DP | O(n³) |
| 1547 | Min Cost to Cut a Stick | H | order cuts to minimise cost | interval DP over cut positions | O(m³) |
| 664 | [Strange Printer](https://leetcode.com/problems/strange-printer/) | H | fewest print passes | merge equal chars; interval DP | O(n³) |
| 123 | Buy/Sell Stock III | H | at most 2 transactions | `k`-dimension machine, `k=2` | O(n) |
| 188 | Buy/Sell Stock IV ⭐ | H | at most `k` transactions | `k`-dim machine; degenerate if `k≥n/2` | O(nk) |
| 354 | [Russian Doll Envelopes](https://leetcode.com/problems/russian-doll-envelopes/) ⭐ | H | nest by both dims | sort w↑,h↓ then LIS on heights | O(n log n) |
| 174 | [Dungeon Game](https://leetcode.com/problems/dungeon-game/) ⭐ | H | min start HP, threshold ≥1 | define state at goal, iterate **backward** | O(mn) |
| 741 | [Cherry Pickup](https://leetcode.com/problems/cherry-pickup/) | H | collect both ways on a grid | two agents move in lock-step | O(n³) |
| 968 | [Binary Tree Cameras](https://leetcode.com/problems/binary-tree-cameras/) | H | fewest cameras covering tree | 3-state tree DP, push cameras up | O(n) |
| 887 | [Super Egg Drop](https://leetcode.com/problems/super-egg-drop/) | H | `k` eggs, `n` floors, min trials | `dp[k][m]` floors coverable in `m` moves | O(kn) |
| 698 | Partition to K Equal Subsets | M→H | split into `k` equal groups | bitmask over used items | O(2ⁿ·n) |
| 847 | [Shortest Path Visiting All Nodes](https://leetcode.com/problems/shortest-path-visiting-all-nodes/) | H | visit every node, shortest | BFS over `(node, mask)` | O(2ⁿ·n²) |
| 943 | [Find the Shortest Superstring](https://leetcode.com/problems/find-the-shortest-superstring/) | H | shortest string containing all | bitmask DP + pairwise overlap | O(2ⁿ·n²) |
| 546 | [Remove Boxes](https://leetcode.com/problems/remove-boxes/) | H | remove equal-colour runs | `dp[i][j][k]` — carry attached count | O(n⁴) |

### 🎤 How interviewers probe DP (typical follow-ups)

| Probe | What they're testing | One-line answer |
|---|---|---|
| *"What does your `dp` cell mean?"* | Do you understand or memorised? | State the one-sentence definition (Step 1). |
| *"Can you do it bottom-up?"* *(Amazon)* | Table fluency | Flip recursion → loop in dependency order (Step 4). |
| *"Reduce the space."* *(Meta)* | Rolling-array insight | Depends only on last 1–2 rows → array/vars. |
| *"Reconstruct the actual answer, not the count."* *(Google)* | Parent-pointer walk | Keep the full table; backtrack the decisions. |
| *"Complexity?"* | The core formula | **states × work/state**, then the space. |
| *"Why not greedy here?"* | Greedy-vs-DP judgement | A locally-suboptimal choice can win globally → need DP. |
| *"What if `n` is 10⁵ and you recurse?"* | Stack-depth awareness | Risk of `StackOverflowError` → go bottom-up. |
| *"The array is huge but the answer small — better bound?"* | State reduction | Find a smaller state or prune unreachable ones. |

💡 **The meta-skill this chapter builds:** given an unseen problem, you (1) test the
two preconditions, (2) name the **family** from the trigger, (3) run the 5-step
recipe, (4) write brute-force recursion, (5) add a memo, (6) tabulate and optimise
space if pushed. That pipeline — not memorised solutions — is what passes the loop.

---

## 📚 References & further reading

**Deep dives**
- [Dynamic programming (Wikipedia)](https://en.wikipedia.org/wiki/Dynamic_programming) — optimal substructure and overlapping subproblems, defined.
- [Memoization (Wikipedia)](https://en.wikipedia.org/wiki/Memoization) — the top-down cache that turns plain recursion into DP.
- [Knapsack (CP-Algorithms)](https://cp-algorithms.com/dynamic_programming/knapsack.html) — 0/1 and unbounded with the rolling-array space trick.
- [Longest increasing subsequence (CP-Algorithms)](https://cp-algorithms.com/sequences/longest_increasing_subsequence.html) — the `O(n log n)` patience-sorting upgrade.
- [DP (USACO Guide · Gold)](https://usaco.guide/gold/intro-dp) — a structured ladder from 1-D DP to bitmask and tree DP.

**Practice & drills**
- [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp) — 26 problems, one per DP archetype; the standard rite of passage.
- [NeetCode · 1-D & 2-D DP](https://neetcode.io/practice) — the interview-frequency DP set.
- [Brilliant · Dynamic programming](https://brilliant.org/wiki/dynamic-programming/) — gentle intuition when the recurrences feel opaque.

**Videos**
- [MIT 6.006 · DP lectures](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/) — Erik Demaine's "five easy steps" framing.

---
### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [16 · Greedy](16-greedy.md) | [README](README.md) | [18 · Bit Manipulation](18-bit-manipulation.md) |
