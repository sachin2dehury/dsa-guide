# 16 · Greedy Algorithms

> Greedy is the most **dangerous** pattern in interviews: the code is short, it
> *feels* obviously right, and it is wrong just often enough to sink you. "I
> guessed greedy and it passed the samples" is exactly what fails a Google
> interview — they'll hand you the counterexample. This chapter is built around the
> only thing that matters: **when is greedy provably correct?** You'll learn the two
> proof techniques (exchange argument, greedy-stays-ahead), the habit of *hunting a
> counterexample before committing*, and the sort-key instinct that solves most
> greedy problems before you write a line.

**In this chapter:**
[Question-decoding card](#question-decoding-card) ·
[When is greedy correct?](#when-is-greedy-correct) ·
[Exchange argument](#proof-technique-1-the-exchange-argument) ·
[Greedy stays ahead](#proof-technique-2-greedy-stays-ahead) ·
[Matroid / cut intuition](#greedy-and-the-matroid-cut-property-intuition) ·
[Greedy vs DP](#greedy-choice-property-optimal-substructure-and-greedy-vs-dp) ·
[Counterexamples](#-counterexamples-hunt-one-before-you-commit) ·
[Sorting as the enabler](#sorting-the-greedy-enabler) ·
[Interval scheduling](#interval-scheduling-and-non-overlapping-intervals) ·
[Jump game](#jump-game-i--ii) ·
[Gas station](#gas-station) ·
[Task scheduler](#task-scheduler) ·
[The interview script](#the-interview-script-for-greedy) ·
[Problem set](#-problem-set--greedy)

---

## Question-decoding card

Greedy is not triggered by "minimum" or "maximum" alone. Decode the choice, the
source of irreversibility, and the proof obligation before writing the one-pass
code.

| Choice model | Expected answer | Guarantees to extract | Constraint signals | Legality preconditions | Target complexity | First candidate |
|---|---|---|---|---|---|---|
| Select maximum compatible intervals / remove minimum conflicts | count, selected set, or removals | touching endpoints allowed? open/closed intervals? | large `n`; sorting affordable, subset search not | earliest-finish exchange must preserve compatibility | O(n log n) | sort by end + sweep |
| Match two ordered populations under a threshold | maximum pairs/assignments | one-use items; monotone `small` can satisfy `small` | two arrays, pairwise feasibility rule | smallest-feasible match must be exchange-safe | O(n log n + m log m) | sort + two pointers |
| Extend a reachable frontier | reachability or minimum number of layers/jumps | destination guaranteed reachable? moves only forward? | linear-time expectation; O(n²) DP is too slow | every index in the current layer must be scanned before committing the next boundary | O(n) | farthest-frontier greedy |
| Maintain a running resource and choose a restart/cut | feasible start or minimum resets | total conservation; circular sequence | one pass, O(1) state | discarded starts must be provably impossible, not merely currently bad | O(n) | prefix-deficit / restart greedy |
| Schedule repeated labels under separation constraints | minimum length or explicit schedule | unit task lengths? identical cooldown? | small alphabet but large task count | frequency formula needs uniform cooldown and unit duration | O(n) or O(n log σ) | max-frequency skeleton / heap |
| Make lexicographically/numerically smallest sequence by deletions | resulting sequence/string | fixed number of removals; order must stay | linear target | local inversion removal must dominate keeping the larger prefix | O(n) | monotonic stack |
| Choose items with capacity/budget | maximum value or minimum cost | divisible or 0/1? repeated states? | pseudo-polynomial budget often signals DP | density greedy is legal for fractional, generally illegal for 0/1 | O(n log n) fractional; O(n·budget) DP | counterexample test, then greedy or DP |

> **Decode in this order:** local choice → what future options it destroys → proof
> or counterexample → sort/state design → complexity.

## When is greedy correct?

A **greedy algorithm** builds a solution one step at a time, at each step taking
the choice that looks best **right now** — and **never reconsidering** it. That
"never reconsider" is the whole gamble. Greedy is correct **only** when a locally
optimal choice is guaranteed to be part of *some* globally optimal solution.

Two structural properties must hold (defined precisely
[below](#greedy-choice-property-optimal-substructure-and-greedy-vs-dp)):

1. **Greedy-choice property** — a globally optimal solution can be reached by making
   locally optimal choices.
2. **Optimal substructure** — an optimal solution contains optimal solutions to its
   subproblems.

You **prove** the greedy-choice property with one of two techniques. Memorise both;
in an interview you *say the proof out loud*, and that is what earns the tick.

```mermaid
flowchart TD
    A["Candidate greedy rule"] --> B{"Can I PROVE the greedy choice is safe?"}
    B -->|"Exchange argument"| C["Transform any optimal -> greedy without loss"]
    B -->|"Greedy stays ahead"| D["Induct: greedy prefix >= any prefix"]
    B -->|"Can't prove / found counterexample"| E["Greedy is WRONG -> use DP or search"]
    C --> F["Greedy is correct"]
    D --> F
```

---

## Proof technique 1: the exchange argument

**In one line** — Take **any** optimal solution; show that you can **swap** one of
its choices for the greedy choice **without making it worse**; repeat until the
optimal solution *is* the greedy one. Since each swap preserves optimality, the
greedy solution is optimal.

**🌍 Real-world analogy** — Proving your packing is as good as any expert's: take the
expert's suitcase, and show that any place they differ from your method, you can
swap items to match your method without losing any fit. If every difference can be
reconciled in your favour (or neutrally), your method is at least as good.

**🧠 Why it works — full worked proof: Activity Selection (earliest finishing time).**

> **Problem.** Given activities with start/finish times, select the **maximum
> number** of mutually non-overlapping activities.
> **Greedy rule.** Repeatedly pick the activity with the **earliest finish time**
> among those compatible with what's chosen so far.

**Claim.** This greedy selects a maximum-size set.

**Proof (exchange).** Let `g₁` be the activity the greedy picks first — the one with
the **earliest finish time** overall. Let `O = {o₁, o₂, …, o_k}` be **any** optimal
solution, sorted by finish time. We show an optimal solution exists that *starts
with `g₁`*:

- If `o₁ = g₁`, done.
- Otherwise, because `g₁` has the **earliest finish time of all activities**,
  `finish(g₁) ≤ finish(o₁)`. Since `o₁` doesn't overlap `o₂, …, o_k` and `g₁`
  finishes no later than `o₁`, `g₁` also doesn't overlap `o₂, …, o_k`. So
  `O' = {g₁, o₂, …, o_k}` is **also** valid and has the **same size** `k` → still
  optimal.

Now `g₁` is fixed; the remaining problem is "select max activities compatible with
`g₁`", a smaller instance of the *same* problem. By induction, greedy solves it
optimally. Hence greedy is optimal overall. ∎

The engine is the **swap** `o₁ → g₁` that never reduces the solution's size. That's
the exchange argument. The property that licenses it is *"earliest finish leaves the
most room for the rest"*.

```mermaid
flowchart LR
    subgraph "Optimal O"
    O1["o1"] --- O2["o2"] --- O3["o3"]
    end
    subgraph "After exchange O'"
    G1["g1 (earliest finish)"] --- O2b["o2"] --- O3b["o3"]
    end
    O1 -. "swap: finish(g1) <= finish(o1), still valid" .-> G1
```

**🤔 In plain English**

| Step | Meaning |
|------|---------|
| "take any optimal" | don't assume greedy is optimal — start from an arbitrary optimum |
| "exchange" | replace one of its choices with the greedy choice |
| "without loss" | the swap keeps it valid **and** no worse |
| "repeat" | inductively morph the optimum into greedy |

**🎯 When to reach for it** — most **sorting-based** greedy proofs (intervals,
Huffman, scheduling): sort by a key, then argue "swapping in the greedy pick never
hurts".

---

## Proof technique 2: greedy stays ahead

**In one line** — Show by **induction** that after each step, the greedy solution's
progress is **at least as good** as *any* other solution's progress at that step —
so it can never fall behind, and ends at least as good.

**🌍 Real-world analogy** — Two runners, and you prove that at **every** checkpoint
the greedy runner is at or ahead of the rival. If greedy leads at every checkpoint,
greedy wins (or ties) the race — you never even need to see the finish.

**🧠 Why it works — worked proof: Activity Selection (maximise non-overlapping
activities).** Take the problem again but frame it as *"greedy stays ahead"* to
see the second technique:

Let greedy pick activities `g₁, g₂, …` (by earliest finish) and let `o₁, o₂, …` be
any valid selection (both sorted by finish time). 

**Claim (the invariant).** For every `i`, `finish(gᵢ) ≤ finish(oᵢ)`.

**Proof by induction on `i`.**

- **Base `i = 1`:** greedy picks the globally earliest finish, so
  `finish(g₁) ≤ finish(o₁)`.
- **Step:** assume `finish(gᵢ) ≤ finish(oᵢ)`. Activity `o_{i+1}` starts **after**
  `finish(oᵢ) ≥ finish(gᵢ)`, so `o_{i+1}` is compatible with greedy's first `i`
  picks — it was *available* to greedy at step `i+1`. Greedy chose the compatible
  activity with the **earliest finish**, so `finish(g_{i+1}) ≤ finish(o_{i+1})`. ∎

**Consequence.** Greedy is never "behind", so it can fit **at least as many**
activities. If some valid selection had *more* activities than greedy, greedy —
always finishing earlier — could have fit that extra one too, contradiction. Hence
greedy is maximum. ∎

```mermaid
flowchart LR
    G["greedy finish times: g1 <= g2 <= g3 ..."]
    O["any solution:        o1 <= o2 <= o3 ..."]
    G -. "invariant: gi <= oi at every step" .- O
```

**Exchange vs stays-ahead — which to use:**

| | **Exchange argument** | **Greedy stays ahead** |
|---|----------------------|------------------------|
| Shape | transform an optimum *into* greedy | show greedy's prefix ≥ any prefix |
| Best for | "max set / min cost by sorting" | "greedy is never behind at step k" |
| Feels like | proof by *swapping* | proof by *induction on progress* |
| Classic | activity selection, Huffman, MST | activity selection, Dijkstra (non-negative weights), interval covering |

Both prove the *same* greedy correct — pick whichever is cleaner to *say* out loud.

---

## Greedy and the matroid cut-property intuition

**In one line** — Some greedy algorithms are correct because the problem has a
**matroid** structure, where the greedy algorithm is *provably* optimal — the
deepest "why Kruskal works" reason.

**🧠 Why it works** ⭐ — A **matroid** is a system of "independent sets" closed under
the exchange property. **Forests of a graph form a matroid** (a set of edges is
"independent" if it's acyclic). The relevant theorem says: to obtain a
**minimum-weight basis**, sort elements by increasing weight and repeatedly add an
element that preserves independence **until a basis is complete**. Stopping at an
arbitrary smaller independent set does not solve the basis objective.

For a connected graph, the bases of the graphic matroid are spanning trees. Thus
Kruskal takes the cheapest edge that does not form a cycle until it has `V-1`
edges. This is why the [cut
property](14-graphs-advanced.md#the-cut-property-why-we-can-safely-add-an-edge)
holds.

You won't be asked to prove matroid optimality in a SWE loop, but the intuition is
worth carrying: **"is this the cheapest thing I can safely add without breaking
feasibility?"** — if adding cheapest-first never forces a later regret, you're
likely on a matroid and greedy is safe. Cross-reference:
[MST cut & cycle properties](14-graphs-advanced.md#mst--the-cut-and-cycle-properties).

---

## Greedy-choice property, optimal substructure, and greedy vs DP

Two definitions that pin down *when* greedy is legal:

- **Greedy-choice property** — you can assemble a globally optimal solution by
  making the locally optimal choice at each step, **without revisiting** earlier
  choices. (DP does *not* have this — it must compare across choices.)
- **Optimal substructure** — an optimal solution to the problem contains optimal
  solutions to its subproblems. (Greedy **and** DP both need this.)

The single difference: **greedy commits immediately; DP keeps its options open and
compares.**

```mermaid
flowchart TD
    A["Optimal substructure? (needed by both)"] --> B{"Greedy-choice property?"}
    B -->|"Yes: local optimum is provably safe"| G["GREEDY - O(n log n)-ish, commit and move on"]
    B -->|"No: must compare choices"| D["DP - explore all choices, memoise"]
```

**Greedy vs DP vs sorting — the decision table:**

| | **Sorting only** | **Greedy** | **Dynamic Programming** |
|---|---|---|---|
| What it is | a preprocessing/order operation, not an optimisation proof | commit to the locally best, never undo | try **all** relevant choices, keep the best |
| State | reordered input; no decision invariant by itself | compact frontier/resource/last accepted choice | table/cache keyed by complete subproblem state |
| Needs | comparator consistent with the desired traversal | greedy-choice **+** optimal substructure | optimal substructure **+** overlapping subproblems |
| Proof | sorting puts candidates in useful order; another argument must prove what the scan does | exchange / stays-ahead argument required | recurrence correctness |
| Cost | O(n log n), often followed by O(n) | usually O(n log n) (a sort) or O(n) | usually O(states × transitions) |
| Fails when | "sort by biggest/smallest" is mistaken for a solution | a local choice can be *regretted* later | state is incomplete or recurrence omits a choice |
| Example | merge intervals sorts by start, then merges | activity selection, Huffman, Dijkstra (non-negative weights) | 0/1 knapsack, edit distance, minimum coin change |

**The decision heuristic** 💡 — ask: *"if I make the locally optimal choice now, could
a different choice ever have led to a strictly better final answer?"*

- **Provably no** (you can exchange/stay-ahead) → **greedy**.
- **Yes, or you're unsure** → **DP** (or at least verify greedy with a
  counterexample hunt first).

The tell for DP is *"I must compare the outcomes of taking vs not taking this
item"* — e.g. 0/1 knapsack, where a heavy-but-valuable item might or might not be
worth its weight, and you can't know without comparing both worlds.

```mermaid
flowchart TD
    A["Propose local rule<br/>for example: earliest finish / largest coin"] --> B["Sort or choose a data structure<br/>to expose that local candidate"]
    B --> C{"Can any optimal solution be<br/>exchanged to take this candidate?"}
    C -->|Yes| G["Greedy is legal<br/>record invariant and commit"]
    C -->|No / unclear| D{"Can a tiny counterexample<br/>make the local pick regretful?"}
    D -->|Yes| DP["Use DP/search<br/>state compares competing futures"]
    D -->|No example yet| P{"Can greedy be shown to<br/>stay ahead at every prefix?"}
    P -->|Yes| G
    P -->|No| DP
    G --> S["Dry-run decision state<br/>and state complexity"]
    DP --> R["Write recurrence + base cases<br/>and state complexity"]
```

**Sorting is an enabler, not a verdict.** Both correct activity selection and
incorrect 0/1-knapsack-by-density begin with a sort. The difference is not the
presence of sorting; it is whether the subsequent irreversible choice has a proof.

---

## ⚠ Counterexamples: hunt one *before* you commit

The professional habit that separates a pass from a fail: **before** you commit to a
greedy rule, spend 30 seconds actively trying to **break** it with a small input. If
you can't break it, sketch why (exchange/stays-ahead). If you can, you just saved
yourself from a wrong solution.

### Counterexample 1 — coin change with `{1, 3, 4}`, amount 6

Greedy "take the largest coin ≤ remaining":

| Step | Remaining | Take | Coins used |
|------|-----------|------|-----------|
| 1 | 6 | 4 | `[4]` |
| 2 | 2 | 1 | `[4,1]` |
| 3 | 1 | 1 | `[4,1,1]` |

Greedy → **3 coins** (`4+1+1`). But the optimum is **2 coins** (`3+3`). Greedy is
**wrong** — taking the big coin `4` *forces* two `1`s, a regret you can't undo.
Minimum-coin change needs **DP** in general:

```kotlin
// Correct minimum-coin change (LeetCode 322) — DP, NOT greedy.
fun coinChange(coins: IntArray, amount: Int): Int {
    val dp = IntArray(amount + 1) { amount + 1 }     // "infinity"
    dp[0] = 0
    for (a in 1..amount)
        for (c in coins)
            if (c <= a) dp[a] = minOf(dp[a], dp[a - c] + 1)   // compare taking each coin
    return if (dp[amount] > amount) -1 else dp[amount]
}
```

(Greedy *does* work for **canonical** coin systems like `{1,5,10,25}` — but you must
**prove** the system is canonical, which you can't assume. Don't bet on it.)

### Counterexample 2 — 0/1 knapsack by value-density

**Greedy rule:** sort items by value/weight ratio, take greedily. **Fails** for 0/1
knapsack:

| Item | Value | Weight | Ratio |
|------|-------|--------|-------|
| A | 60 | 10 | 6.0 |
| B | 100 | 20 | 5.0 |
| C | 120 | 30 | 4.0 |

Capacity **50**. Density-greedy takes A (10) then B (20) → weight 30, value 160,
capacity left 20 can't fit C (30). But the optimum is **B + C** = weight 50, value
**220**. Greedy is **wrong** for **0/1** knapsack → use
[DP](17-dynamic-programming.md#family-2--the-knapsack-family).

⚠️ **But density-greedy IS optimal for _fractional_ knapsack** — because you can
take a *fraction* of the last item, there's never a wasted-capacity regret:

```kotlin
// Fractional knapsack — greedy by density IS optimal (you can split the last item).
fun fractionalKnapsack(values: IntArray, weights: IntArray, capacity: Int): Double {
    val idx = values.indices.sortedByDescending { values[it].toDouble() / weights[it] }
    var cap = capacity.toDouble(); var total = 0.0
    for (i in idx) {
        if (weights[i] <= cap) { cap -= weights[i]; total += values[i] }   // take whole
        else { total += values[i] * (cap / weights[i]); break }            // take fraction
    }
    return total
}
```

💡 **The lesson isn't "knapsack is DP"** — it's the *habit*: the same value-density
idea is **right** for fractional and **wrong** for 0/1, and a 30-second
counterexample tells you which world you're in. **Always hunt the counterexample
first.**

---

## Sorting: the greedy enabler

For a huge fraction of greedy problems, **"which key do I sort by?" is the entire
problem.** Once the data is in the right order, the greedy sweep is trivial. The
skill is choosing the key — and the choice usually falls straight out of the
exchange argument ("what order makes swapping-in the greedy pick provably safe?").

**Sort-key → problem-family table:**

| Sort by… | Problem family | Why that key |
|----------|----------------|--------------|
| **finish/end time** ↑ | activity selection, non-overlapping intervals | earliest finish leaves the most room for later intervals |
| **right endpoint** ↑ | minimum arrows for closed balloon intervals | place an arrow at the earliest ending balloon; it also hits every currently overlapping balloon |
| **start time** ↑ | merge intervals, meeting rooms (with a heap of end times) | process intervals in the order they open |
| **value/weight ratio** ↓ | fractional knapsack | take the densest value first |
| **profit** ↓ | unit-time job sequencing with deadlines | consider valuable jobs first; place each in its latest free slot before its deadline |
| **(height ↓, k ↑)** | queue reconstruction by height (406) | taller people first; insert at index `k` |
| **absolute value / magnitude** | some two-heap / k-largest problems | extremes dominate the objective |
| **frequency** ↓ | task scheduler | most frequent tasks determine the spacing lower bound |
| **frequency** ↑ (via min-heap) | Huffman coding | repeatedly merge the two least frequent nodes |
| **the number's digits** (lexical) | remove k digits, largest number (monotonic stack) | build the optimal digit sequence left-to-right |
| **weight** ↑ | boats to save people | two pointers expose the lightest possible partner for the heaviest person |

⚠️ **Kotlin sorting notes.** Kotlin delegates primitive-array sorting to the
target runtime. On Kotlin/JVM, the JDK currently uses an unstable primitive sort,
but the exact algorithm, worst-case behaviour, and workspace are runtime/version
details—do not build correctness on them. Report the usual **O(n log n)** sorting
cost in interview analysis unless a stated platform guarantee requires more
precision.

`list.sortedBy { }` creates a new O(n) list. `Array<T>.sortBy { }` /
`sortWith` on JVM uses a stable object sort and may require **O(n)** auxiliary
storage. For a custom key use `compareBy { it.end }` or `compareByDescending`; for
multi-key use `compareBy({ it.h }, { it.k })`. Watch overflow in comparators—never
use `a - b` on large ints; use `a.compareTo(b)` / `Integer.compare`.

```kotlin
// Multi-key sort: primary height DESC, secondary k ASC (queue reconstruction).
people.sortWith(compareByDescending<IntArray> { it[0] }.thenBy { it[1] })
```

---

## Interval scheduling and non-overlapping intervals

**In one line** — Sort by **finish time**; sweep left to right greedily keeping
each interval that doesn't overlap the last kept one. Maximises the count kept
(equivalently, minimises removals).

**🌍 Real-world analogy** — Booking the most meetings into one room. Always commit to
the meeting that **frees the room earliest**, because that leaves the maximum time
for everything after it. Choosing a meeting that ends late is what costs you later
bookings.

**🧠 Why it works** ⭐ — This is [activity selection](#proof-technique-1-the-exchange-argument):
the exchange/stays-ahead argument proves that *"earliest finish time"* is the safe
greedy choice. The invariant during the sweep:

> **`lastEnd` = the finish time of the last interval we kept.** An interval is
> compatible iff `start ≥ lastEnd`. Keeping the compatible interval with the
> smallest end (which, after sorting by end, is simply the next compatible one)
> never blocks a later interval that a different choice could have kept.

For **Non-overlapping Intervals (435)**, the problem explicitly allows touching:
`[1,2]` and `[2,3]` do not overlap, so the test is `start >= lastEnd`. Do not copy
that comparator into every interval problem; endpoint semantics differ below.

```mermaid
flowchart LR
    A["Sort intervals by END time"] --> B["lastEnd = -inf, kept = 0"]
    B --> C["For each interval [s,e]:"]
    C --> D{"s >= lastEnd?"}
    D -->|Yes| E["keep it; lastEnd = e; kept++"]
    D -->|"No (overlaps)"| F["drop it (a removal)"]
    E --> C
    F --> C
```

**Kotlin template (Non-overlapping Intervals, 435 — minimum removals):**

```kotlin
fun eraseOverlapIntervals(intervals: Array<IntArray>): Int {
    if (intervals.isEmpty()) return 0
    intervals.sortBy { it[1] }                       // ← sort by END time
    var lastEnd = Int.MIN_VALUE; var kept = 0
    for (iv in intervals) {
        if (iv[0] >= lastEnd) { kept++; lastEnd = iv[1] }   // compatible → keep
        // else overlaps the last kept one → remove it (do nothing)
    }
    return intervals.size - kept                     // removals = total − kept
}
```

**⏱️ Complexity** — **O(n log n)** (the sort dominates), with O(1) scan state.
On Kotlin/JVM, sorting this object array may use **O(n)** auxiliary storage.

**🎯 How to recognise it** — "maximum non-overlapping intervals", "minimum intervals
to remove", or "can you attend all meetings". Balloons and room/platform counts
are related sweeps, but their objectives and tie rules are different.

**🐛 Bugs & edge cases** — sorting by **start** instead of end (wrong for
maximisation); copying `>=` into a problem with closed endpoints; empty input.

**🎤 How interviewers probe it** — *"Prove earliest-finish is optimal"* (exchange
argument); *"What if you sort by start?"* (need a heap of ends → harder); *"Minimum
meeting rooms?"* → different problem (sweep-line / heap of end times, LeetCode 253);
*"Minimum arrows to burst balloons?"* (452 — keep by end, count groups).

### Related interval sweeps — different objectives and tie rules

| Problem | Endpoint/tie meaning | Decision |
|---|---|---|
| Non-overlap removals (435) | touching is allowed | keep when `start >= lastEnd` |
| Balloons (452) | intervals are closed; an arrow at `x` hits both endpoints | reuse arrow while `start <= arrow`; new arrow only when `start > arrow` |
| Meeting Rooms II (253) | treat meetings as `[start,end)`; an end at time `t` frees a room for a start at `t` | process end before equal start (`end <= start`) |
| Minimum railway platforms | many statements say an arrival at the same time as a departure still needs another platform | process arrival before equal departure; verify the statement |

```kotlin
// Closed balloon intervals: one arrow at the earliest end hits every balloon whose start <= it.
fun findMinArrowShots(points: Array<IntArray>): Int {
    if (points.isEmpty()) return 0
    points.sortBy { it[1] }
    var arrows = 1
    var arrow = points[0][1]
    for (i in 1 until points.size) {
        if (points[i][0] > arrow) {                   // equality still intersects the arrow
            arrows++
            arrow = points[i][1]
        }
    }
    return arrows
}
```

```kotlin
// Meeting Rooms II: end == next start frees the room first.
fun minMeetingRooms(intervals: Array<IntArray>): Int {
    val starts = intervals.map { it[0] }.sorted()
    val ends   = intervals.map { it[1] }.sorted()
    var rooms = 0; var maxRooms = 0; var e = 0
    for (s in starts) {
        while (e < ends.size && ends[e] <= s) { rooms--; e++ }   // a meeting freed up
        rooms++; maxRooms = maxOf(maxRooms, rooms)               // this meeting needs a room
    }
    return maxRooms
}
```

```kotlin
// Railway convention shown here: arrival == departure needs a second platform.
fun minPlatforms(arrival: IntArray, departure: IntArray): Int {
    require(arrival.size == departure.size)
    if (arrival.isEmpty()) return 0
    arrival.sort(); departure.sort()
    var a = 0; var d = 0; var used = 0; var best = 0
    while (a < arrival.size) {
        if (arrival[a] <= departure[d]) {             // arrival wins an equal-time tie
            used++; best = maxOf(best, used); a++
        } else {
            used--; d++
        }
    }
    return best
}
```

---

## Jump Game I & II

**In one line** — I: can you reach the end? Track the **farthest reachable index**.
II: fewest jumps? Treat each "jump range" as a **BFS layer** and count layers.

**🌍 Real-world analogy** — Crossing a river on stepping stones where each stone lets
you leap up to `nums[i]` stones ahead. For *"can I cross?"* you only care about the
**farthest** stone still in reach. For *"fewest leaps?"* you leap to wherever gets
you the widest next range — like ripples expanding one splash at a time.

**🧠 Why it works — Jump Game I (can-reach)** ⭐ — **Invariant:** `farthest` = the
maximum index reachable using any stones seen so far. Scan left to right; at index
`i`, if `i > farthest` you're **stuck** (unreachable). Otherwise extend
`farthest = max(farthest, i + nums[i])`. If `farthest` ever reaches the last index,
you're done. Greedy is safe because reachability is **monotonic**: if you can reach
`i`, you can reach everything up to `farthest`, so tracking only the maximum loses
nothing.

```kotlin
fun canJump(nums: IntArray): Boolean {
    var farthest = 0
    for (i in nums.indices) {
        if (i > farthest) return false               // gap: can't get here
        farthest = maxOf(farthest, i + nums[i])       // extend reach
        if (farthest >= nums.size - 1) return true
    }
    return true
}
```

**🧠 Why it works — Jump Game II (fewest jumps): the BFS-layer view** ⭐ — This is the
beautiful one. Think of indices reachable in **exactly `j` jumps** as **BFS level
`j`**. Level 0 is `{0}`. From all indices in the current level, the next level
covers `[curEnd+1 … farthest]` where `farthest` is the max reach of the current
level. Each time the scan **crosses the current level's right boundary**
(`i == curEnd`), you've *had* to spend one more jump → increment the count and
extend the boundary to `farthest`.

```mermaid
flowchart LR
    L0["level 0: {0}"] --> L1["level 1: reachable from 0 = [1..nums0]"]
    L1 --> L2["level 2: [curEnd+1 .. farthest]"]
    L2 --> L3["... until last index enters a level"]
```

```kotlin
fun jump(nums: IntArray): Int {
    var jumps = 0; var curEnd = 0; var farthest = 0
    for (i in 0 until nums.size - 1) {               // no need to jump FROM the last index
        farthest = maxOf(farthest, i + nums[i])       // widen the next layer's reach
        if (i == curEnd) {                            // crossed this layer's boundary
            jumps++; curEnd = farthest                //  → must take another jump
        }
    }
    return jumps
}
```

**🤔 In plain English**

| Symbol | Meaning |
|--------|---------|
| `farthest` | the widest index the **current BFS layer** can reach |
| `curEnd` | right boundary of the current layer (where this jump "runs out") |
| `i == curEnd` | you've consumed the layer → spend one jump, open the next layer |

**⏱️ Complexity** — both **O(n)** time, **O(1)** space. **Why:** each index is
visited once; the BFS-layer interpretation guarantees the jump count is the minimum
because you never advance a layer until forced.

**🎯 How to recognise it** — "minimum jumps / steps to reach the end", "can you reach
the last index", array of reach-lengths.

**🐛 Bugs & edge cases** — looping to the **last** index in Jump II (you'd overcount
by one — stop at `n-2`); single-element array (0 jumps); a `0` that traps you in
Jump I.

---

## Gas Station

**In one line** — A circular route of stations with `gas[i]` available and `cost[i]`
to reach the next; find the start from which you can complete the loop. Track the
**total** balance (feasibility) and a **running tank** that **restarts** after any
deficit.

**🌍 Real-world analogy** — A road trip around a ring of fuel stops. If the *total*
fuel available is less than the *total* needed, no start works — period. Otherwise,
wherever you first run dry, none of the stations you passed could have been the
start either, so you jump the start to the next station and try again.

**🧠 Why it works — the two invariants, proved** ⭐

**Invariant 1 — total feasibility.** If `Σ gas < Σ cost`, the answer is `−1`:
you burn more than you can ever collect, so no starting point completes the loop.
Conversely, **if `Σ gas ≥ Σ cost`, a solution is guaranteed to exist** (proof
below). One pass computes `total = Σ(gas − cost)`.

**Invariant 2 — the restart argument.** Sweep once, keeping a running `tank`
(current fuel). If `tank` drops **below 0** at station `i` (starting from candidate
`start`), then **no station in `[start … i]` can be a valid start** — so set
`start = i + 1` and reset `tank = 0`.

**Global-minimum-prefix proof.** Let `diff[i] = gas[i] - cost[i]` and
`P[0]=0`, `P[i+1]=P[i]+diff[i]`. If total `P[n] < 0`, no start works. Otherwise,
choose `start` immediately after a global minimum prefix value `P[start]`.

- Before wrapping, fuel from `start` through position `j` is
  `P[j+1]-P[start] ≥ 0` because `P[start]` is minimal.
- After wrapping, fuel through an earlier position `j < start` is
  `P[n]-P[start]+P[j+1] ≥ 0`: total is non-negative and
  `P[j+1] ≥ P[start]`.

So the station after a global minimum prefix completes the circuit.

The restart scan finds such a station without storing `P`: while testing candidate
`start`, `tank` equals `P[i+1]-P[start]`. If it becomes negative, `P[i+1]` is a
new lower prefix, so the next candidate must be `i+1`. The final candidate is
therefore positioned at a global minimum prefix; equal minimum ties need no
restart. ∎

```mermaid
flowchart LR
    A["total = sum(gas - cost)"] --> B{"total < 0?"}
    B -->|Yes| C["return -1 (impossible)"]
    B -->|No| D["sweep: tank += gas(i)-cost(i)"]
    D --> E{"tank < 0?"}
    E -->|Yes| F["start = i+1; tank = 0 (restart)"]
    E -->|No| D
    F --> D
    D --> G["answer = start"]
```

**Kotlin template:**

```kotlin
fun canCompleteCircuit(gas: IntArray, cost: IntArray): Int {
    var total = 0     // grand balance → feasibility
    var tank = 0      // running balance → restart trigger
    var start = 0
    for (i in gas.indices) {
        val diff = gas[i] - cost[i]
        total += diff
        tank  += diff
        if (tank < 0) { start = i + 1; tank = 0 }    // can't reach i+1 from current start
    }
    return if (total < 0) -1 else start
}
```

**⏱️ Complexity** — **O(n)** time, **O(1)** space — a single pass replaces the naive
**O(n²)** "try every start". **Why:** the restart argument proves we never need to
revisit a skipped start.

**🎯 How to recognise it** — circular array, "can you complete the loop", running
resource that must stay non-negative, "find the starting index".

**🐛 Bugs & edge cases** — forgetting the total-feasibility check (running-tank alone
isn't enough); off-by-one on `start = i + 1`; wrapping — you *don't* actually
simulate the wrap because Invariant 1 already certifies feasibility.

---

## Task Scheduler

**In one line** — Schedule tasks with a cooldown `n` between identical tasks in the
fewest slots. A **closed-form formula** built around the **most frequent** task
gives the answer; a **max-heap** simulation is the general fallback.

**🌍 Real-world analogy** — A gym machine that needs `n` minutes to cool between uses
by the *same* muscle group. The muscle you train **most often** dictates your whole
schedule — you space its sessions out and slot the other exercises into the gaps.

**🧠 Why it works — the formula derivation** ⭐ — Let `maxFreq` be the highest task
count and `k` the number of tasks that share that top frequency. The most frequent
task forces a skeleton of `maxFreq − 1` "frames", each of length `n + 1` (the task
plus its cooldown), followed by one final block of the `k` maxed tasks:

```
frame length (n+1):  [A ? ? ? | A ? ? ? | ... ] A B C   (k tasks in the tail)
                      \___ maxFreq - 1 frames ___/  \_ last _/
```

- Total from the skeleton = `(maxFreq − 1) × (n + 1) + k`.
- **But** if there are *many distinct tasks*, the gaps fill up and there's **no
  idle time** — then the answer is just `tasks.size`.

So the answer is **`max( (maxFreq − 1) × (n + 1) + k , tasks.size )`**. The `max`
elegantly handles both regimes: cooldown-bound (formula) vs task-bound (no idles).

```mermaid
flowchart TD
    A["Count freqs; maxFreq = top count; k = #tasks with maxFreq"] --> B["skeleton = (maxFreq-1)*(n+1) + k"]
    B --> C["answer = max(skeleton, tasks.size)"]
```

**Kotlin — the formula (O(N)):**

```kotlin
fun leastInterval(tasks: CharArray, n: Int): Int {
    if (tasks.isEmpty()) return 0
    val freq = IntArray(26)
    for (t in tasks) freq[t - 'A']++
    val maxFreq = freq.maxOrNull()!!
    val k = freq.count { it == maxFreq }             // #tasks tied at the top
    val skeleton = (maxFreq - 1) * (n + 1) + k
    return maxOf(skeleton, tasks.size)               // task-bound vs cooldown-bound
}
```

**The heap alternative** (when you must also *emit the schedule*, or costs vary):
repeatedly take the `n+1` most frequent available tasks, decrement them, and
re-add those still remaining; count slots (including idles).

```kotlin
import java.util.PriorityQueue
fun leastIntervalHeap(tasks: CharArray, n: Int): Int {
    val freq = IntArray(26); for (t in tasks) freq[t - 'A']++
    val pq = PriorityQueue<Int>(compareByDescending { it })
    for (f in freq) if (f > 0) pq.add(f)
    var time = 0
    while (pq.isNotEmpty()) {
        val temp = mutableListOf<Int>()
        var slots = n + 1                            // one cooldown window
        while (slots > 0 && pq.isNotEmpty()) {
            val f = pq.poll(); if (f - 1 > 0) temp.add(f - 1)
            time++; slots--
        }
        pq.addAll(temp)
        if (pq.isNotEmpty()) time += slots           // remaining slots are idles
    }
    return time
}
```

**⏱️ Complexity** — formula **O(N)** time, **O(1)** space (26 letters); heap
**O(N log 26) = O(N)**. **Why the formula works:** the most-frequent task is the
binding constraint, and the `max` picks whichever regime dominates.

**🎯 How to recognise it** — "cooldown / cooling interval between identical items",
"minimum time to run all tasks", "rearrange so no two same are within k" (358 and
767 are cousins).

**🐛 Bugs & edge cases** — empty tasks (answer 0; guard before applying the
formula); `n = 0` (answer is `tasks.size`); the `k` tie-count is essential
(forgetting it undercounts the tail); the `max` with `tasks.size` handles the
"plenty of distinct tasks" case.

---

## More greedy families (compact)

Each of these is a first-class interview problem; here's the greedy core.

### Candy (135) — two passes

Children in a row with ratings; each gets ≥ 1 candy and **more than a strictly
lower-rated neighbour**. Greedy in **two sweeps**: left-to-right give `+1` over the
left neighbour when rating increases; right-to-left do the same for the right
neighbour; take the **max** at each position so both constraints hold.

```kotlin
fun candy(ratings: IntArray): Int {
    if (ratings.isEmpty()) return 0
    val n = ratings.size; val c = IntArray(n) { 1 }
    for (i in 1 until n) if (ratings[i] > ratings[i-1]) c[i] = c[i-1] + 1       // L→R
    for (i in n-2 downTo 0) if (ratings[i] > ratings[i+1]) c[i] = maxOf(c[i], c[i+1]+1)  // R→L
    return c.sum()
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `ratings=[1,0,2]` → **5** candies |
| Greedy state | start `[1,1,1]`; left pass → `[1,1,2]`; right pass raises index 0 → `[2,1,2]`; sum `5` |
| Tempting wrong alternative | one left-to-right pass leaves `[1,1,2]`, violating `rating[0] > rating[1]`; one direction cannot see both neighbour constraints |

**Why two passes:** each pass enforces **one** neighbour constraint; the `max`
merges them. A single pass can't see both sides. **O(n)** / **O(n)**.

### Partition Labels (763) — extend to the last occurrence

Partition a string so each letter appears in **one** part, maximising the number of
parts. Greedy: precompute each letter's **last index**; sweep, extending the current
part's `end` to `max(end, last[c])`; close a part when `i == end`.

```kotlin
fun partitionLabels(s: String): List<Int> {
    val last = IntArray(26); for (i in s.indices) last[s[i]-'a'] = i
    val res = mutableListOf<Int>(); var start = 0; var end = 0
    for (i in s.indices) {
        end = maxOf(end, last[s[i]-'a'])             // this part must reach c's last occurrence
        if (i == end) { res.add(end - start + 1); start = i + 1 }   // close the part
    }
    return res
}
```

**Why it works:** a part can close only when every letter it contains has no later
occurrence — exactly `i == end`. **O(n)** / **O(1)**.

### Queue Reconstruction by Height (406) — tallest first

Each person `[h, k]` should have exactly `k` taller-or-equal people ahead. Greedy:
sort by **height descending, then k ascending**; insert each person at index `k`.
Because taller people are placed first, inserting a shorter person at index `k`
doesn't disturb the count of the taller ones already placed.

The **`k` ascending tie-break for equal heights is required** because equal-height
people count each other. Insert the person needing fewer equals ahead first. For
example, `[7,0]` must be placed before `[7,1]`; reversing that order tries to put
`[7,1]` at index 1 before any equal-height person exists.

```kotlin
fun reconstructQueue(people: Array<IntArray>): Array<IntArray> {
    people.sortWith(compareByDescending<IntArray> { it[0] }.thenBy { it[1] })
    val out = ArrayList<IntArray>()
    for (p in people) out.add(p[1], p)               // insert at index k
    return out.toTypedArray()
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `[[7,0],[4,4],[7,1],[5,0],[6,1],[5,2]]` → `[[5,0],[7,0],[5,2],[6,1],[4,4],[7,1]]` |
| Greedy state | sorted: `[7,0],[7,1],[6,1],[5,0],[5,2],[4,4]`; insert at `k`: `[7,0]` → `[7,0;7,1]` → `[7,0;6,1;7,1]` → … |
| Tempting wrong alternative | shortest-first insertion is unstable: adding a taller person later changes the number of taller people ahead of those already placed |

**Why it works:** equal-height people are made correct by `k`-ascending insertion;
later shorter insertions are invisible to their taller-or-equal counts. Time is
**O(n²)** from list insertion; sorting and the output list use **O(n)** auxiliary
storage on Kotlin/JVM.

### Remove K Digits (402) — monotonic-stack greedy

Remove `k` digits to make the smallest number. Greedy with a **monotonic increasing
stack**: while the incoming digit is **smaller** than the stack top and you still
have removals left, pop (removing a bigger high-order digit shrinks the number most).
This is the [monotonic stack](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) pattern.

```kotlin
fun removeKdigits(num: String, k: Int): String {
    var rem = k; val st = ArrayDeque<Char>()
    for (d in num) {
        while (rem > 0 && st.isNotEmpty() && st.last() > d) { st.removeLast(); rem-- }  // pop bigger
        st.addLast(d)
    }
    repeat(rem) { st.removeLast() }                  // still have removals → drop from the end
    val s = st.joinToString("").trimStart('0')
    return if (s.isEmpty()) "0" else s
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `num="1432219"`, `k=3` → **`"1219"`** |
| Greedy state | stack/rem: `[1]/3`, `[1,4]/3`, incoming `3` pops `4` → `[1,3]/2`, incoming `2` pops `3` → `[1,2]/1`, later incoming `1` pops one `2` → `[1,2,1]/0`, then append `9` |
| Tempting wrong alternative | deleting the three numerically largest digits (`4,3,9`) yields `1221`; position matters, so remove a large **earlier** digit when a smaller successor proves it is dominated |

**Why it works:** a higher-order digit weighs more, so removing a big digit that
precedes a smaller one yields the largest decrease — the greedy pop. **O(n)** /
**O(n)**. Cross-link: [monotonic stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece).

### Huffman Coding — merge the two smallest (exchange proof)

Build an optimal prefix code: repeatedly **merge the two lowest-frequency nodes** (a
min-heap), assigning them the longest codewords. **Exchange-argument sketch:** for
the selected two minimum-frequency symbols, **there exists an optimal tree** in
which they are sibling leaves at greatest depth. Starting from any optimal tree,
swap those minimum-frequency symbols with deepest sibling leaves; weighted path
length does not increase. Contracting that sibling pair gives a smaller optimal
instance, so merging them first is safe. With ties, other optimal trees may pair
different minimum-frequency symbols.

```kotlin
import java.util.PriorityQueue
fun huffmanCost(freqs: IntArray): Long {           // total weighted code length
    val pq = PriorityQueue<Long>(); for (f in freqs) pq.add(f.toLong())
    var cost = 0L
    while (pq.size > 1) {
        val a = pq.poll(); val b = pq.poll()        // two smallest
        cost += a + b; pq.add(a + b)                // merge; the sum "pays" one bit each
    }
    return cost
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | frequencies `[5,9,12,13,16,45]` → minimum weighted code cost **224** |
| Greedy state | merge `5+9=14` (cost 14), `12+13=25` (39), `14+16=30` (69), `25+30=55` (124), `45+55=100` (224) |
| Tempting wrong alternative | merging large frequencies early pushes common symbols deeper and repeatedly charges their weight; an optimal tree can instead place the selected least-frequent pair as deepest siblings |

**O(n log n)** (heap operations). The greedy merge is optimal by the exchange
argument above.

### Boats to Save People (881) — two pointers after sort

Each boat carries ≤ 2 people within a weight `limit`. Sort; pair the **heaviest**
with the **lightest** if they fit, else the heaviest goes alone. Two pointers from
both ends.

```kotlin
fun numRescueBoats(people: IntArray, limit: Int): Int {
    people.sort(); var lo = 0; var hi = people.size - 1; var boats = 0
    while (lo <= hi) {
        if (people[lo] + people[hi] <= limit) lo++   // lightest joins the heaviest
        hi--; boats++                                // heaviest always leaves
    }
    return boats
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `people=[3,2,2,1]`, `limit=3` → **3 boats** |
| Greedy state | sorted `[1,2,2,3]`; `3` cannot pair with `1` → alone; pair `2+1`; final `2` alone |
| Tempting wrong alternative | pairing the two lightest first can waste partners: `[1,1,2,2]`, limit `3` takes 3 boats that way, but pairing each `2` with a `1` takes 2 |

**Why it works (exchange):** the heaviest person must travel; pairing them with the
lightest compatible person is never worse than pairing with anyone heavier.
**O(n log n)**.

### Hand of Straights (846) / Hand of Groups — smallest-first

Rearrange cards into groups of `w` consecutive values. Greedy: always start a group
at the **smallest remaining** card; it *must* anchor a group, so consume
`v, v+1, …, v+w−1` (a `TreeMap`/frequency map). If any is missing → impossible.

```kotlin
fun isNStraightHand(hand: IntArray, groupSize: Int): Boolean {
    if (hand.size % groupSize != 0) return false
    val count = java.util.TreeMap<Int, Int>()
    for (c in hand) count.merge(c, 1, Int::plus)
    while (count.isNotEmpty()) {
        val start = count.firstKey()                 // smallest must start a group
        for (v in start until start + groupSize) {
            val c = count[v] ?: return false          // missing → impossible
            if (c == 1) count.remove(v) else count[v] = c - 1
        }
    }
    return true
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `hand=[1,2,3,6,2,3,4,7,8]`, `groupSize=3` → **`true`** |
| Greedy state | counts start at `1`; consume `[1,2,3]`, then smallest is `2` → consume `[2,3,4]`, then consume `[6,7,8]`; map becomes empty |
| Tempting wrong alternative | starting at an arbitrary card can trap a valid hand: for `[1,2,3,4,5,6]`, size 3, consuming `[2,3,4]` first leaves `[1,5,6]`; smallest-first gives `[1,2,3]` and `[4,5,6]` |

**Why it works:** the smallest card can only ever be the **lowest** element of its
group, so its group is forced. **O(n log n)**.

### Minimum Deletions to Make a String Balanced — running count

Given a string of `a`/`b`, delete the fewest chars so no `b` precedes an `a` (all
`a`s before all `b`s). Greedy one pass: track the count of `b`s seen; on each `a`,
you must delete **either** all preceding `b`s **or** this `a` — take the cheaper
(`min`). This is greedy sliding into DP territory but stays O(n)/O(1).

```kotlin
fun minimumDeletions(s: String): Int {
    var deletions = 0; var bCount = 0
    for (ch in s) {
        if (ch == 'b') bCount++
        else deletions = minOf(deletions + 1, bCount)   // delete this 'a' OR all prior 'b's
    }
    return deletions
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `"aababbab"` → **2 deletions** |
| Greedy/DP state | `(bCount,deletions)` after each char: `a:(0,0)`, `a:(0,0)`, `b:(1,0)`, `a:(1,1)`, `b:(2,1)`, `b:(3,1)`, `a:(3,2)`, `b:(4,2)` |
| Tempting wrong alternative | always deleting the current `a` fails on `"baaaa"` (4 vs 1); always deleting prior `b`s fails on `"bbbba"` (4 vs 1). The `min` keeps both futures compressed into one state |

**Why it works.** After a prefix, `deletions` is the cheapest way to balance that
prefix. A new `a` creates exactly two complete choices: delete this `a`
(`deletions+1`) or keep it and delete every preceding `b` (`bCount`). Taking the
minimum is a one-state DP, **O(n)** time and **O(1)** space.

---

## Greedy + heap, and greedy + binary-search combos

Two recurring "greedy plus a helper structure" shapes worth a pointer each:

- **Greedy + heap** — when the greedy choice is "take the current best among a
  *changing* set", a **priority queue** supplies it in `O(log n)`. Examples: *Task
  Scheduler* (heap of frequencies), *IPO / Maximize Capital* (502 — max-heap of
  affordable projects), *Minimum Cost to Hire K Workers* (857 — sort by ratio, heap
  of the k smallest quality), *Reorganize String* (767 — heap of most-frequent
  chars). See [12 · Heaps](12-heaps-and-priority-queues.md).

- **Greedy + binary search** — when you're greedily testing feasibility of a
  numeric answer that's **monotonic** ("is `X` achievable?"), **binary-search the
  answer** and greedily check each guess. Examples: *Koko Eating Bananas* (875),
  *Split Array Largest Sum* (410), *Capacity to Ship Packages in D Days* (1011),
  *Minimum Number of Days to Make m Bouquets* (1482). See
  [binary search on the answer](07-binary-search.md#binary-search-on-the-answer).

💡 Both combos share a signature: a **greedy verifier** that runs in one pass, wrapped
in a structure (heap or binary search) that feeds it candidates in the right order.

| Combo | Compact sample → output | Greedy state | Tempting wrong alternative |
|---|---|---|---|
| **Greedy + heap (IPO 502)** | `k=2`, capital `0`, profits `[1,2,3]`, required capital `[0,1,1]` → final capital **4** | sort by required capital; push every newly affordable profit; max-heap chooses `1`, then `3` | choosing merely the lowest-capital project after several are affordable can take profit `2` instead of `3` |
| **Greedy verifier + binary search (Ship Packages 1011)** | weights `[1,2,3,1,1]`, `days=4` → minimum capacity **3** | for capacity `C`, greedily fill each day in order; “ships within 4 days” is false below 3 and true from 3 upward | reordering packages changes the problem; binary search is legal only because feasibility is monotone in `C` |

---

## The interview script for greedy

When you suspect greedy, **say this out loud** — it's what converts "you guessed" into
"you reasoned", and it's exactly what a Google/Meta interviewer is grading:

> 1. **"My greedy rule is: at each step, pick ___."** — state the choice crisply
>    (e.g. "the interval that finishes earliest").
> 2. **"Here's why it's safe: ___."** — name and sketch the proof. *"By an exchange
>    argument: given any optimal solution, swapping in my earliest-finishing choice
>    keeps it valid and no smaller."* Or *"greedy stays ahead: after each step my
>    solution's finish time is ≤ any other's."*
> 3. **"I checked a counterexample: ___, and it doesn't apply because ___."** — show
>    you *tried to break it*. *"I tested `{1,3,4}` coin-change style thinking, but
>    here the choices don't create a regret because …"*
> 4. **"Complexity is ___ , dominated by the sort."**

```mermaid
flowchart LR
    A["1. State the rule"] --> B["2. Prove it (exchange / stays-ahead)"]
    B --> C["3. Hunt a counterexample, explain why safe"]
    C --> D["4. State complexity"]
```

⚠️ **If you can't complete step 2 or 3, that's your signal to pivot to DP** — out
loud: *"I can't prove the greedy choice is safe, and here's a case that breaks it,
so I'll switch to DP where I compare both choices."* Interviewers reward that
self-correction far more than a confidently-wrong greedy.

**The habit in one line:** *rule → proof → counterexample → complexity.* Never ship a
greedy solution you can't defend against the counterexample the interviewer is
already holding.

---

## 📋 Problem set — greedy

Ordered easy → hard. ⭐ = must-do. Real LeetCode numbers; title-only where unsure.

### 🧩 Worked: 1. Assign Cookies (455) ⭐

🔗 **[LeetCode 455 · Assign Cookies](https://leetcode.com/problems/assign-cookies/)** — *Easy*

**Easy.** The gentlest possible greedy + exchange argument — a clean warm-up.

**Restate.** Each child has a greed factor `g[i]`; each cookie a size `s[j]`. A
child is content if given a cookie with `s[j] ≥ g[i]`. Maximise content children;
each cookie used once.

**Expected result / sample I/O.** `g=[1,2,3]`, `s=[1,1]` → **`1`**.

**Constraint clues & legality.** Feasibility is monotone: if a cookie cannot
satisfy the least-greedy remaining child, it cannot satisfy any greedier one.
One-use assignments and a maximum-count objective make an exchange proof
possible. Target: sorting plus one scan.

**The trigger** — "maximise matched pairs under a threshold" → sort both, greedily
match smallest cookie that satisfies the least-greedy child.

**Brute force** — try all assignments → factorial. Pointless.

**Key insight** — Sort children and cookies ascending; walk both with two pointers,
giving the **smallest sufficient** cookie to the **least greedy** unsatisfied child.

**Alternatives.** Bipartite maximum matching is correct but unnecessarily heavy
and slower for this ordered threshold graph. Giving the largest cookie first can
waste it on a child a smaller cookie could satisfy, reducing future options.

```kotlin
fun findContentChildren(g: IntArray, s: IntArray): Int {
    g.sort(); s.sort()
    var child = 0; var cookie = 0
    while (child < g.size && cookie < s.size) {
        if (s[cookie] >= g[child]) child++           // this cookie satisfies this child
        cookie++                                     // either way, move past this cookie
    }
    return child
}
```

**Dry run** — `g=[1,2,3]`, `s=[1,1]`:

| child | cookie | s[cookie] ≥ g[child]? | content |
|-------|--------|-----------------------|---------|
| 0 (g=1) | 0 (s=1) | 1≥1 ✔ | child→1 |
| 1 (g=2) | 1 (s=1) | 1≥2 ✗ | — |
| 1 | 2 (end) | stop | — |

Result **1**. ✔

**Complexity** — **O(n log n + m log m)** time. The two-pointer scan is O(1)
space; primitive-sort workspace and worst-case details depend on the Kotlin target
and runtime version. **Why (exchange):** giving the smallest sufficient cookie to
the least-greedy child never wastes a large cookie that a greedier child needs —
swap-safe.

**Correctness proof idea.** In any optimal assignment, consider the least-greedy
unmatched child. If it is matched with a larger cookie while the greedy
smallest-sufficient cookie is unused or used for a no-greedier child, swap those
cookies without losing a match. Repeating transforms an optimum into the greedy
assignment.

**Variants** — *Boats to Save People* (881, pair extremes); *Two City Scheduling*
(1029, sort by cost difference).

### 🧩 Worked: 2. Non-overlapping Intervals (435) ⭐

🔗 **[LeetCode 435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/)** — *Medium*

**Medium.** The interval-scheduling exchange argument in its purest form.

**Restate.** Minimum number of intervals to remove so the rest don't overlap.

**Expected result / sample I/O.**
`[[1,2],[2,3],[3,4],[1,3]]` → **`1`** removal.

**Constraint clues & legality.** "Minimum removals" is equivalent to maximising
the number kept. Compatibility uses `next.start >= lastEnd`, so touching endpoints
are legal. Earliest finish leaves a superset of future opportunities, licensing
the exchange. Target: **O(n log n)**.

**The trigger** — "minimum removals to make non-overlapping" → sort by **end**, keep
greedily.

**Brute force** — try all subsets, check disjoint → `2ⁿ`.

**Key insight** — Maximise the kept set (`= n − removals`) by always keeping the
interval that ends earliest among compatible ones.

**Alternatives.** Weighted interval scheduling needs DP because intervals have
different profits; earliest finish only maximises **count** here. Sorting by start
and keeping the first interval fails—for `[1,10],[2,3],[3,4]` it keeps one instead
of two. Subset search is correct but O(2ⁿ).

```kotlin
fun eraseOverlapIntervals(intervals: Array<IntArray>): Int {
    intervals.sortBy { it[1] }
    var lastEnd = Int.MIN_VALUE; var kept = 0
    for (iv in intervals) if (iv[0] >= lastEnd) { kept++; lastEnd = iv[1] }
    return intervals.size - kept
}
```

**Dry run** — `[[1,2],[2,3],[3,4],[1,3]]` → sort by end: `[1,2],[2,3],[1,3],[3,4]`:

| iv | start ≥ lastEnd? | lastEnd | kept |
|----|------------------|---------|------|
| [1,2] | 1 ≥ −∞ ✔ | 2 | 1 |
| [2,3] | 2 ≥ 2 ✔ | 3 | 2 |
| [1,3] | 1 ≥ 3 ✗ | 3 | 2 (remove) |
| [3,4] | 3 ≥ 3 ✔ | 4 | 3 |

Kept 3, removals **1**. ✔

**Complexity** — **O(n log n)** time. The greedy scan is O(1) space, but
`Array<IntArray>.sortBy` on Kotlin/JVM is an object-array sort and may use O(n)
temporary space. **Why:** earliest-finish is exchange-safe (activity selection).

**Correctness proof idea.** Replace the first interval of any optimal kept set with
the greedy earliest-finishing compatible interval. It finishes no later, so every
later interval remains feasible and the count is unchanged. Induct on the
remaining suffix.

**Variants** — *Minimum Arrows to Burst Balloons* (452); *Meeting Rooms II* (253,
sweep-line); *Merge Intervals* (56).

### 🧩 Worked: 3. Jump Game II (45) ⭐

🔗 **[LeetCode 45 · Jump Game II](https://leetcode.com/problems/jump-game-ii/)** — *Medium*

**Medium.** The BFS-layer greedy — a favourite because the naive DP is `O(n²)`.

**Restate.** Minimum jumps to reach the last index, where `nums[i]` is the max jump
from `i`.

**Expected result / sample I/O.** `[2,3,1,1,4]` → **`2`**.

**Constraint clues & legality.** The standard problem guarantees the last index is
reachable; otherwise detect `farthest == curEnd` at a boundary and report failure.
Forward jumps make reachable indices contiguous layers, which is what permits an
O(1)-state BFS simulation. Target: **O(n)**, improving on O(n²) DP.

**The trigger** — "minimum jumps/steps", reach-lengths array.

**Brute force** — DP `dp[i] = min jumps to i` → **O(n²)**.

**Key insight** — Indices reachable in `j` jumps form **BFS layer `j`**; increment
the count each time the scan crosses the current layer's boundary.

**Alternatives.** `dp[i]=min(dp[j]+1)` over all predecessors succeeds in O(n²).
An explicit BFS also succeeds but redundantly enqueues contiguous indices.
Jumping immediately from each position to its locally farthest landing can fail;
the algorithm instead scans the **whole current layer** before choosing its next
boundary.

```kotlin
fun jump(nums: IntArray): Int {
    var jumps = 0; var curEnd = 0; var farthest = 0
    for (i in 0 until nums.size - 1) {
        farthest = maxOf(farthest, i + nums[i])
        if (i == curEnd) { jumps++; curEnd = farthest }
    }
    return jumps
}
```

**Dry run** — `nums=[2,3,1,1,4]`:

| i | nums[i] | farthest | i==curEnd? | jumps | curEnd |
|---|---------|----------|------------|-------|--------|
| 0 | 2 | 2 | 0==0 ✔ | 1 | 2 |
| 1 | 3 | 4 | 1==2 ✗ | 1 | 2 |
| 2 | 1 | 4 | 2==2 ✔ | 2 | 4 |
| 3 | 1 | 4 | (loop ends at n−2=3) | 2 | 4 |

Answer **2** (`0→1→4`). ✔

**Complexity** — **O(n)** / **O(1)**. **Why:** you advance a layer only when forced,
so the layer count is minimal.

**Correctness proof idea.** Before a boundary update, every scanned index is
reachable in exactly `jumps` moves and `farthest` is the farthest index reachable
in one more move from that entire layer. Setting `curEnd=farthest` therefore
constructs the next BFS layer; the first layer containing the end has minimum
depth.

**Variants** — *Jump Game* (55, reachability only); *Jump Game III/IV* (BFS on
explicit moves); *Video Stitching* (1024, interval-jump cousin).

### 🧩 Worked: 4. Gas Station (134) ⭐

🔗 **[LeetCode 134 · Gas Station](https://leetcode.com/problems/gas-station/)** — *Medium*

**Medium.** Two invariants + the restart argument — a proof interviewers love to
probe.

**Restate.** Circular stations; `gas[i]` fuel, `cost[i]` to reach the next. Return a
start index that completes the loop, or `−1`.

**Expected result / sample I/O.** `gas=[1,2,3,4,5]`,
`cost=[3,4,5,1,2]` → **`3`**.

**Constraint clues & legality.** The resource change is additive
`diff[i]=gas[i]-cost[i]`; a full tour is possible only if the total is
non-negative. The restart proof relies on collecting every deficit since the
current candidate start. Target: **O(n)** rather than simulating all starts.

**The trigger** — circular array, non-negative running resource, "find the start".

**Brute force** — simulate from every start → **O(n²)**.

**Key insight** — Feasible iff `Σgas ≥ Σcost`; the answer is the station **after**
the last point where a running tank went negative.

**Alternatives.** Brute simulation from every start succeeds in O(n²). A prefix-sum
solution that starts after the minimum prefix is another correct formulation.
Restarting after each individually negative station is wrong: feasibility depends
on the cumulative tank, not a single edge.

```kotlin
fun canCompleteCircuit(gas: IntArray, cost: IntArray): Int {
    var total = 0; var tank = 0; var start = 0
    for (i in gas.indices) {
        val d = gas[i] - cost[i]; total += d; tank += d
        if (tank < 0) { start = i + 1; tank = 0 }
    }
    return if (total < 0) -1 else start
}
```

**Dry run** — `gas=[1,2,3,4,5]`, `cost=[3,4,5,1,2]`:

| i | diff | tank | total | restart? | start |
|---|------|------|-------|----------|-------|
| 0 | −2 | −2 | −2 | tank<0 | 1 |
| 1 | −2 | −2 | −4 | tank<0 | 2 |
| 2 | −2 | −2 | −6 | tank<0 | 3 |
| 3 | +3 | 3 | −3 | — | 3 |
| 4 | +3 | 6 | 0 | — | 3 |

`total = 0 ≥ 0` → start **3**. ✔

**Complexity** — **O(n)** / **O(1)**. **Why:** the restart argument proves skipped
starts can't work, so one pass suffices.

**Correctness proof idea.** With prefix sums of `gas[i]-cost[i]`, the algorithm's
final `start` is immediately after the minimum prefix. Every rotated prefix from
that start is non-negative: before wrapping it is a difference from the minimum;
after wrapping it additionally includes the non-negative total sum. Therefore the
tank never drops below zero.

**Variants** — *Gas Station* with multiple tanks; general "circular running-sum
feasibility" problems.

### 🧩 Worked: 5. Task Scheduler (621) ⭐

🔗 **[LeetCode 621 · Task Scheduler](https://leetcode.com/problems/task-scheduler/)** — *Medium*

**Medium.** The most-frequent-item formula — elegant once derived.

**Restate.** Given task letters and a cooldown `n` between identical tasks, return
the minimum number of time units (tasks + idles).

**Expected result / sample I/O.** `[A,A,A,B,B,B]`, `n=2` → **`8`**.

**Constraint clues & legality.** Unit-duration tasks, identical cooldown for every
label, and free reordering license the frequency formula. If durations,
label-specific cooldowns, release times, or precedence constraints vary, use a
simulation/scheduling model instead. Target: O(N+alphabet).

**The trigger** — "cooldown between identical items", "minimum time".

**Brute force** — simulate slot-by-slot with a heap (the `leastIntervalHeap` above)
→ correct but longer.

**Key insight** — The top-frequency task builds a skeleton of `(maxFreq−1)` frames of
length `(n+1)`, plus `k` tied-max tasks in the tail; answer =
`max(skeleton, tasks.size)`.

**Alternatives.** A max-heap plus cooldown queue constructs a valid optimal
schedule and generalises better, at O(N log σ). Backtracking schedules all task
orders and explodes. Using only the single top frequency fails when several task
types tie for maximum; the tail must include `k`.

```kotlin
fun leastInterval(tasks: CharArray, n: Int): Int {
    if (tasks.isEmpty()) return 0
    val freq = IntArray(26); for (t in tasks) freq[t - 'A']++
    val maxFreq = freq.maxOrNull()!!; val k = freq.count { it == maxFreq }
    return maxOf((maxFreq - 1) * (n + 1) + k, tasks.size)
}
```

**Skeleton state dry run** — `tasks=[A,A,A,B,B,B]`, `n=2`:

| Quantity | Value | Meaning |
|---|---:|---|
| `maxFreq` | 3 | three copies determine the number of rows |
| full gaps | `maxFreq-1 = 2` | only gaps before the final copies require spacing |
| frame width | `n+1 = 3` | one anchor task plus two cooldown positions |
| tied maxima `k` | 2 | both `A` and `B` occupy the tail |
| skeleton | `2×3+2 = 8` | schedule `A B _ | A B _ | A B` |
| task bound | 6 | cannot use fewer slots than tasks |
| answer | `max(8,6)=8` | cooldown, not task count, is binding |

For `n=0`, the skeleton bound falls below `tasks.size`, so the answer is 6.

**Complexity** — **O(N)** / **O(1)**. **Why:** the most-frequent task binds the
schedule; the `max` picks cooldown-bound vs task-bound.

**Correctness proof idea.** The `maxFreq` copies create `maxFreq-1` mandatory
separations, each needing at least `n` intervening slots; `k` tied maxima occupy
the final positions, proving the skeleton lower bound. Other tasks fill its holes;
if they overflow it, a no-idle schedule of length `tasks.size` is possible.

**Variants** — *Rearrange String k Distance Apart* (358); *Reorganize String* (767,
heap); *Distant Barcodes* (1054).

### 🧩 Worked: 6. Partition Labels (763) ⭐

🔗 **[LeetCode 763 · Partition Labels](https://leetcode.com/problems/partition-labels/)** — *Medium*

**Medium.** "Extend to the last occurrence" — a reusable sweep idiom.

**Restate.** Split a string into the maximum number of parts such that each letter
appears in at most one part; return the part sizes.

**Expected result / sample I/O.** `"abaccd"` → **`[3,2,1]`**; the longer standard
example in the dry run yields `[9,7,8]`.

**Constraint clues & legality.** A cut after `i` is legal only if every character
seen in the current part has its last occurrence at or before `i`. Lowercase
alphabet size makes last-position storage O(1). Closing at the first legal index
maximises the number of remaining parts. Target: **O(n)**.

**The trigger** — "each character in exactly one part", "as many parts as possible".

**Brute force** — for each cut, check no letter spans it → **O(n²)**.

**Key insight** — Precompute each letter's **last index**; a part can close only when
the scan index reaches the max last-index of all letters seen so far.

**Alternatives.** Expanding/merging character intervals also succeeds but is the
same invariant in heavier form. Testing every possible cut is O(n²). Cutting at a
character's own last occurrence without tracking the maximum for the whole
current part fails when an earlier character extends farther.

```kotlin
fun partitionLabels(s: String): List<Int> {
    val last = IntArray(26); for (i in s.indices) last[s[i]-'a'] = i
    val res = mutableListOf<Int>(); var start = 0; var end = 0
    for (i in s.indices) {
        end = maxOf(end, last[s[i]-'a'])
        if (i == end) { res.add(end - start + 1); start = i + 1 }
    }
    return res
}
```

**Dry run** — `s = "abaccd"`. Last occurrence of each letter:
`a→2, b→1, c→4, d→5`.

| i | `s[i]` | `last[s[i]]` | `end = max(end, last)` | `i == end`? | emit | new `start` |
|---|--------|--------------|------------------------|-------------|------|-------------|
| 0 | a | 2 | 2 | 0 ≠ 2 ✗ | — | 0 |
| 1 | b | 1 | 2 | 1 ≠ 2 ✗ | — | 0 |
| 2 | a | 2 | 2 | 2 = 2 ✔ | `2−0+1 = 3` (`"aba"`) | 3 |
| 3 | c | 4 | 4 | 3 ≠ 4 ✗ | — | 3 |
| 4 | c | 4 | 4 | 4 = 4 ✔ | `4−3+1 = 2` (`"cc"`) | 5 |
| 5 | d | 5 | 5 | 5 = 5 ✔ | `5−5+1 = 1` (`"d"`) | 6 |

Result **`[3, 2, 1]`** ✔ — and every letter lives in exactly one part.

> Running the same walk on the canonical longer input
> `"ababcbacadefegdehijhklij"` yields `[9, 7, 8]`.

**Complexity** — **O(n)** / **O(1)** (26 letters). **Why:** a part is minimal-closable
exactly at `i == end`, greedily maximising the number of parts.

**Correctness proof idea.** Before `end`, at least one character already in the
part appears later, so an earlier cut is illegal. At `i=end`, every seen
character ends inside the part, so the cut is legal. Taking this earliest legal
cut leaves the longest possible suffix and therefore cannot reduce the number of
future parts.

**Variants** — *Merge Intervals* (56, same "extend the reach" idea on intervals);
interval-union problems.

### The rest — trigger → insight table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| 860 | [Lemonade Change](https://leetcode.com/problems/lemonade-change/) ⭐ | Easy | make change with $5/$10/$20 | greedily give the **largest** bills first, keep $5s | O(n) |
| 55 | [Jump Game](https://leetcode.com/problems/jump-game/) ⭐ | Med | can reach the end | track `farthest` reachable; fail if `i > farthest` | O(n) |
| 56 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) ⭐ | Med | merge overlapping | sort by start; extend/append by `end` | O(n log n) |
| 452 | Minimum Arrows to Burst Balloons ⭐ | Med | fewest points hitting all intervals | sort by end; new arrow when `start > lastEnd` | O(n log n) |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) ⭐ | Med | max simultaneous intervals | sweep starts/ends, running count | O(n log n) |
| 135 | Candy ⭐ | Hard | neighbour-constrained candies | two passes (L→R, R→L), take max | O(n) |
| 406 | [Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) ⭐ | Med | k taller ahead | sort height↓, k↑; insert at index k | O(n²) |
| 402 | [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) ⭐ | Med | smallest number after k removals | monotonic increasing stack; pop bigger tops | O(n) |
| 767 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) ⭐ | Med | no two adjacent equal | max-heap of frequencies; place top two | O(n log 26) |
| 846 | [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | Med | groups of w consecutive | smallest card must start a group (TreeMap) | O(n log n) |
| 881 | [Boats to Save People](https://leetcode.com/problems/boats-to-save-people/) ⭐ | Med | ≤2 per boat under limit | sort; two pointers pair heaviest+lightest | O(n log n) |
| 1029 | [Two City Scheduling](https://leetcode.com/problems/two-city-scheduling/) | Med | send n each to A/B | sort by `costA − costB`; cheapest-diff to A | O(n log n) |
| 122 | Best Time to Buy/Sell Stock II ⭐ | Med | unlimited transactions | sum every positive day-to-day gain | O(n) |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) ⭐ | Med | max contiguous sum | Kadane: `cur = max(x, cur+x)` (greedy/DP) | O(n) |
| 376 | [Wiggle Subsequence](https://leetcode.com/problems/wiggle-subsequence/) | Med | longest alternating up/down | count direction flips | O(n) |
| 1167 | [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | Med | merge with cost = sum | min-heap, always merge two smallest (Huffman) | O(n log n) |
| 502 | IPO | Hard | k projects, capital-gated | sort by capital; max-heap of affordable profits | O(n log n) |
| 621 | (covered above) | — | — | — | — |
| 1653 | [Minimum Deletions to Make String Balanced](https://leetcode.com/problems/minimum-deletions-to-make-string-balanced/) | Med | all `a` before all `b` | running `b` count; `min(del+1, bCount)` | O(n) |
| 870 | [Advantage Shuffle](https://leetcode.com/problems/advantage-shuffle/) | Med | maximise `A[i] > B[i]` count | sort both; assign smallest A that beats B, else dump smallest | O(n log n) |

💡 Note how many rows are just **"sort by the right key, then one pass"** — revisit
the [sort-key table](#sorting-the-greedy-enabler); picking the key *is* the problem.
And note *Maximum Subarray* (53) and *Best Time to Buy/Sell II* (122) sit on the
**greedy/DP boundary** — Kadane is a one-state DP you can read as greedy; if you
can't prove the greedy, the DP framing in
[17 · Dynamic Programming](17-dynamic-programming.md) always backs you up.

---

## 📚 References & further reading

**Deep dives**
- [Greedy algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Greedy_algorithm) — when local optima compose into a global one.
- [Matroid (Wikipedia)](https://en.wikipedia.org/wiki/Matroid) — the theory that *proves* a greedy choice is optimal.
- [Activity selection (Wikipedia)](https://en.wikipedia.org/wiki/Activity_selection_problem) — the canonical exchange-argument proof.
- [Huffman coding (Wikipedia)](https://en.wikipedia.org/wiki/Huffman_coding) — a greedy build that is provably optimal.

**Practice**
- [NeetCode · Greedy](https://neetcode.io/practice) — jump-game, gas-station, and interval greedy patterns.
- [CSES · Sorting and Searching](https://cses.fi/problemset/) — many "sort, then greedily pick" tasks.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) | [README](README.md) | [17 · Dynamic Programming](17-dynamic-programming.md) |
