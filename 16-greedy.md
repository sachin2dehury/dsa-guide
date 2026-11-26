# 16 · Greedy Algorithms

> Greedy code can feel right yet fail an interview.
> A **counterexample** (input disproving a rule) exposes why.
>
> **When is greedy provably correct?** Learn the
> **exchange argument** (swap choices without worsening an optimum) and
> **greedy stays ahead** (compare progress after every step), then hunt a
> counterexample before committing. The sort key follows from the proof.

> 🧠 **Reframe:** A greedy algorithm is not a lucky shortcut — it is a decision problem where **one local choice provably never forces future regret**. If you cannot defend that choice with an exchange argument or a stays-ahead invariant (or if a 3-item counterexample breaks it), you are looking at a Dynamic Programming problem in disguise.

**Where this fits:** Contrasts directly with [ch.15 · Recursion & Backtracking](15-recursion-and-backtracking.md), where we had to explore and undo every branch, and prepares you for [ch.17 · Dynamic Programming](17-dynamic-programming.md), which takes over the moment a local choice *can* be regretted. Uses sorting ([ch.08](08-sorting-and-intervals.md)) and priority queues ([ch.12](12-heaps-and-priority-queues.md)) as its primary engines.

**In this chapter:**
[Question-decoding card](#question-decoding-card) ·
[When is greedy correct?](#when-is-greedy-correct) ·
[Exchange argument](#proof-technique-1-the-exchange-argument) ·
[Greedy stays ahead](#proof-technique-2-greedy-stays-ahead) ·
[Matroid / cut intuition](#greedy-and-the-matroid-cut-property-intuition) ·
[Greedy vs dynamic programming (DP)](#greedy-choice-property-optimal-substructure-and-greedy-vs-dp) ·
[Counterexamples](#-counterexamples-hunt-one-before-you-commit) ·
[Sorting as the enabler](#sorting-the-greedy-enabler) ·
[Interval scheduling](#interval-scheduling-and-non-overlapping-intervals) ·
[Jump game](#jump-game-i--ii) · [Gas station](#gas-station) ·
[Task scheduler](#task-scheduler) · [More greedy families](#more-greedy-families-compact) ·
[Heap / binary-search combos](#greedy--heap-and-greedy--binary-search-combos) ·
[The interview script](#the-interview-script-for-greedy) ·
[Problem set](#-problem-set--greedy) · [References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Question-decoding card

Greedy is not triggered by "minimum" or "maximum" alone. Decode the choice, the
source of irreversibility, and the proof obligation before writing the one-pass
code.

| Choice → answer | Guarantees and scale to check | What must be proved | Candidate / target cost |
|---|---|---|---|
| Compatible intervals → count, kept set, or removals | touching allowed? open/closed endpoints? large `n` permits sorting, not subsets | earliest-finish exchange preserves compatibility | sort by end + sweep; O(n log n) |
| Match two populations → maximum assignments | one-use items; a smaller requirement accepts every item a larger one does; two arrays of sizes `n`, `m` | smallest-feasible match is exchange-safe | sort + two pointers; O(n log n + m log m) |
| Extend reach → reachability or minimum jumps | forward moves? reachable destination guaranteed? linear target rules out O(n²) DP | scan the entire current layer before committing its next boundary | farthest-frontier greedy; O(n) |
| Running resource → feasible start or minimum resets | total conservation; circular order; one pass with O(1) state | discarded starts are impossible, not merely currently bad | prefix-deficit / restart greedy; O(n) |
| Separate repeated labels → minimum length or schedule | unit durations? uniform cooldown? small alphabet of `σ` labels, many tasks | frequency formula needs both guarantees | max-frequency skeleton / heap; O(n) or O(n log σ) |
| Delete to minimise a sequence → sequence/string | fixed removals; preserve order; linear target | removing a larger earlier item beats keeping that prefix | monotonic stack (ordered stack); O(n) |
| Capacity/budget → maximum value or minimum cost | divisible or 0/1? repeated states? cost depending on budget's numeric value (pseudo-polynomial) suggests DP | density greedy works for fractional, generally not 0/1 | test a counterexample; O(n log n) fractional or O(n·budget) DP |

> **Decode in this order:** local choice → what future options it destroys → proof
> or counterexample → sort/state design → complexity.

> 📖 **Go deeper:** [Clarify the question](02-problem-solving-framework.md#step-1--clarify-3-5-min)

---

## When is greedy correct?

A **greedy algorithm** builds a solution one step at a time, at each step taking
the choice that looks best **right now** — and **never reconsidering** it. That
"never reconsider" is the whole gamble. Greedy is correct **only** when a
**locally optimal** choice (best right now) belongs to *some* **globally optimal**
solution (best complete answer).

> 🌍 **Real-world analogy.** Fill a shopping bag by taking the best-looking item
still on the stall, without putting anything back. That is a local choice;
whether it makes the best whole bag depends on how it limits later purchases.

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

> 🏭 **Where this is actually used.** Selecting non-overlapping bookings and building
Huffman compression codes are real optimisation problems with provably safe greedy
rules; not every scheduling or allocation problem has that property.

> 📖 **Go deeper:** [Greedy algorithms](https://en.wikipedia.org/wiki/Greedy_algorithm) · [Arguing correctness](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min)

---

## Proof technique 1: the exchange argument

**In one line** — Take **any** optimal solution; show that you can **swap** one of
its choices for the greedy choice **without making it worse**; repeat until the
optimal solution *is* the greedy one. Since each swap preserves optimality, the
greedy solution is optimal.

> 🌍 **Real-world analogy.** Compare your suitcase packing with an expert's.
If each difference can be swapped to match your packing without losing space for
anything else, your arrangement is at least as good as theirs.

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
Huffman coding (repeatedly merge the two lowest frequencies), scheduling): sort by
a key, then argue "swapping in the greedy pick never hurts".

> 🏭 **Where this is actually used.** Exchange arguments justify the choices in
interval schedulers and Huffman code construction; they are correctness proofs,
not separate runtime components.

> 📖 **Go deeper:** [Activity selection](https://en.wikipedia.org/wiki/Activity_selection_problem)

---

## Proof technique 2: greedy stays ahead

**In one line** — Show by **induction** that after each step, the greedy solution's
progress is **at least as good** as *any* other solution's progress at that step —
so it can never fall behind, and ends at least as good.

> 🌍 **Real-world analogy.** Watch two runners and compare their progress at every
> checkpoint. If one is never behind at any checkpoint, including the finish,
> that runner cannot lose; the proof must establish every comparison, not just one.

**🧠 Why it works — worked proof: Activity Selection (maximise non-overlapping
activities).** Take the problem again but frame it as *"greedy stays ahead"* to
see the second technique:

- **Setup:** Let greedy pick activities `g₁, g₂, …` (by earliest finish) and let `o₁, o₂, …` be any valid selection (both sorted by finish time).
- **Claim (the invariant — a fact preserved at every step):** For every `i`, `finish(gᵢ) ≤ finish(oᵢ)`.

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
| Classic | activity selection, Huffman, [minimum spanning tree (MST)](14-graphs-advanced.md#mst--the-cut-and-cycle-properties): cheapest edges connecting all vertices without cycles | activity selection, Dijkstra (settle the nearest unvisited vertex; non-negative weights), interval covering |

Both prove the *same* greedy correct — pick whichever is cleaner to *say* out loud.

> 🏭 **Where this is actually used.** This argument certifies earliest-finish
schedulers and BFS-style minimum-hop searches; it proves the progress rule rather
than adding an extra step to the running system.

> 📖 **Go deeper:** [Activity selection](https://en.wikipedia.org/wiki/Activity_selection_problem) · [Dijkstra's proof](14-graphs-advanced.md#dijkstras-algorithm)

---

## Greedy and the matroid cut-property intuition

**In one line** — A **matroid** is a family of feasible sets where removing
elements preserves feasibility and a smaller set can grow using an element from
a larger one. This exchange structure explains why cheapest-first can be optimal.

> 🌍 **Real-world analogy.** Lay lengths of string between pegs on a board without
> making a loop. A smaller loop-free arrangement can borrow a connection from a
> larger one and still avoid a loop: that safe addition is the exchange property.

**🧠 Why it works** ⭐ — Feasible sets are called **independent sets**.
**Forests of a graph form a matroid**: edges are independent if they contain no
cycle. A **basis** is an independent set that cannot grow further.

- **Minimum-weight basis rule:** To obtain a **minimum-weight basis**, sort elements by increasing weight and repeatedly add an element that preserves independence **until a basis is complete**. Stopping at an arbitrary smaller independent set does not solve the basis objective.
- **Spanning trees as bases:** For a connected graph, the bases of the graphic matroid are spanning trees. Thus Kruskal takes the cheapest edge that does not form a cycle until it has `V-1` edges. The related [cut property](14-graphs-advanced.md#the-cut-property-why-we-can-safely-add-an-edge) says that a cheapest edge crossing a split of the vertices can belong to an MST; when the split respects the edges already chosen, adding it is safe.

> 💡 **Practical takeaway:** You won't be asked to prove matroid optimality in a SWE loop, but the intuition is worth carrying: **"is this the cheapest thing I can safely add without breaking feasibility?"** — if adding cheapest-first never forces a later regret, you're likely on a matroid and greedy is safe. Cross-reference: [MST cut & cycle properties](14-graphs-advanced.md#mst--the-cut-and-cycle-properties).

> 🏭 **Where this is actually used.** Minimum spanning trees model least-cost cable
and pipe networks and support graph-based clustering. The cut property is what
makes the cheapest safe connection a defensible choice.

> 📖 **Go deeper:** [Matroids](https://en.wikipedia.org/wiki/Matroid) · [Kruskal's algorithm](14-graphs-advanced.md#kruskals-algorithm)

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

> 🌍 **Real-world analogy.** At a market with a fixed budget, grabbing a tempting
item commits money immediately. Comparing several possible baskets keeps choices
open until you know which whole basket gives the most value.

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
| Needs | comparator (rule ordering two items) consistent with traversal | greedy-choice **+** optimal substructure | optimal substructure **+** overlapping subproblems |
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

> 🏭 **Where this is actually used.** Resource-allocation models can use greedy
choices when an exchange proof applies; competing indivisible choices often need
DP to compare their consequences.

> 📖 **Go deeper:** [DP's diagnostic questions](17-dynamic-programming.md#two-diagnostic-questions)

---

## ⚠ Counterexamples: hunt one *before* you commit

The professional habit that separates a pass from a fail: **before** you commit to a
greedy rule, spend 30 seconds actively trying to **break** it with a small input. If
you can't break it, sketch why (exchange/stays-ahead). If you can, you just saved
yourself from a wrong solution.

### Counterexample 1 — coin change with `{1, 3, 4}`, amount 6

Minimum-coin change asks for the fewest coins making an exact amount.

> 🌍 **Real-world analogy.** At a market stall, give exact change using the available
coin denominations. Taking the largest coin first feels natural, but it can leave
an awkward remainder needing more coins.

Greedy "take the largest coin ≤ remaining":

| Step | Remaining | Take | Coins used |
|------|-----------|------|-----------|
| 1 | 6 | 4 | `[4]` |
| 2 | 2 | 1 | `[4,1]` |
| 3 | 1 | 1 | `[4,1,1]` |

Greedy → **3 coins** (`4+1+1`). But the optimum is **2 coins** (`3+3`). Greedy is
**wrong** — taking the big coin `4` *forces* two `1`s, a regret you can't undo.
Minimum-coin change needs **DP** in general. For each subtotal, try every possible
last coin: `dp[subtotal - coin] + 1` adds that coin to a smaller answer.
In Kotlin, `1..amount` includes `amount`; `until` excludes its upper endpoint.

```kotlin
// Correct minimum-coin change (LeetCode 322) — DP, NOT greedy.
fun coinChange(coins: IntArray, amount: Int): Int {
    val dp = IntArray(amount + 1) { amount + 1 }     // "infinity"
    dp[0] = 0
    for (subtotal in 1..amount)
        for (coin in coins)
            if (coin <= subtotal)
                dp[subtotal] = minOf(dp[subtotal], dp[subtotal - coin] + 1)
    return if (dp[amount] > amount) -1 else dp[amount]
}
```

(Greedy *does* work for **canonical** coin systems — those where largest-first
always uses the fewest coins — like `{1,5,10,25}`. But you must **prove** that
property; don't assume it.)

> 🏭 **Where this is actually used.** Exact-change and denomination-allocation
problems use minimum-coin DP; limited coin inventory requires a bounded variant.

> 📖 **Go deeper:** [Coin-change and knapsack models](17-dynamic-programming.md#family-2--the-knapsack-family)

### Counterexample 2 — 0/1 knapsack by value-density

**Greedy rule:** sort items by value/weight ratio, take greedily. **Fails** for 0/1
knapsack.

> 🌍 **Real-world analogy.** Fill a bag from sacks of goods sold by weight: you may
take part of the last sack, so value per kilogram is the useful comparison.
Sealed boxes change the problem because a valuable box may not fit the remaining
space and cannot be split.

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
take a *fraction* of the last item, there's never a wasted-capacity regret.
Replacing equal weight of a lower-density item with a higher-density one cannot
reduce value. The final fraction contributes `value × remainingCapacity / weight`.

```kotlin
// Fractional knapsack — greedy by density IS optimal (you can split the last item).
fun fractionalKnapsack(values: IntArray, weights: IntArray, capacity: Int): Double {
    val sortedIndices = values.indices.sortedByDescending { values[it].toDouble() / weights[it] }
    var remainingCapacity = capacity.toDouble(); var total = 0.0
    for (i in sortedIndices) {
        if (weights[i] <= remainingCapacity) {
            remainingCapacity -= weights[i]; total += values[i]
        } else {
            total += values[i] * (remainingCapacity / weights[i]); break
        }
    }
    return total
}
```

**Dry run** on the items above: take A and B whole (`total: 0 → 60 → 160`),
then `20/30` of C adds 80. Return **240.0**. ✓

💡 **The lesson isn't "knapsack is DP"** — it's the *habit*: the same value-density
idea is **right** for fractional and **wrong** for 0/1, and a 30-second
counterexample tells you which world you're in. **Always hunt the counterexample
first.**

> 🏭 **Where this is actually used.** Fractional allocation models apply to divisible
material budgets when value scales linearly with quantity. Indivisible packages
or jobs need a different model, not the same density rule.

> 📖 **Go deeper:** [The knapsack family](17-dynamic-programming.md#family-2--the-knapsack-family)

---

## Sorting: the greedy enabler

For many greedy problems, **"which key do I sort by?" is the entire problem**:
the right order exposes the next candidate for a simple sweep.

> 🌍 **Real-world analogy.** Arrange parcels by pickup time before putting them on a
shelf. That order exposes the parcel needed next; sorting by weight would answer
a different question.

The skill is choosing the key, usually from the exchange argument: what order
makes swapping in the greedy pick provably safe?

**Sort-key → problem-family table:**

| Sort by… | Problem family | Why that key |
|----------|----------------|--------------|
| **finish/end time** ↑ | activity selection, non-overlapping intervals | earliest finish leaves the most room for later intervals |
| **right endpoint** ↑ | minimum arrows for closed balloon intervals | place an arrow at the earliest ending balloon; it also hits every currently overlapping balloon |
| **start time** ↑ | merge intervals, meeting rooms (with a heap of end times) | process intervals in the order they open |
| **value/weight ratio** ↓ | fractional knapsack | replacing equal weight with denser value never hurts |
| **profit** ↓ | unit-time job sequencing with deadlines | place valuable jobs in their latest free legal slot, leaving earlier slots for tighter deadlines |
| **(height ↓, k ↑)** | queue reconstruction by height (406) | insert at index `k`; later shorter people cannot change taller-or-equal counts |
| **absolute value / magnitude** | some two-heap / k-largest problems | extremes dominate the objective |
| **frequency** ↓ | task scheduler | most frequent tasks determine the spacing lower bound |
| **frequency** ↑ (via min-heap) | Huffman coding | repeatedly merge the two least frequent nodes |
| **digit order** (do not sort Remove K Digits) | remove k digits; contrast Largest Number | preserve input order when deleting; an earlier smaller digit dominates the remaining suffix |
| **weight** ↑ | boats to save people | two pointers expose the lightest possible partner for the heaviest person |

⚠️ **Kotlin sorting notes.** Kotlin delegates primitive-array sorting to the
target runtime. On Kotlin/JVM, the JDK currently uses an unstable primitive sort,
but the exact algorithm, worst-case behaviour, and workspace are runtime/version
details—do not build correctness on them.

Report the usual **O(n log n)** sorting cost in interview analysis unless a stated
platform guarantee requires more precision.

`list.sortedBy { }` creates a new O(n) list. `Array<T>.sortBy { }` /
`sortWith` on JVM uses a **stable sort** (equal keys retain input order) and may
require **O(n)** auxiliary storage.

`compareBy` builds a comparator from a key; `compareByDescending` reverses that
key's order, and `thenBy` breaks ties with another key. For multiple ascending
keys, use `compareBy({ it.height }, { it.tallerAhead })`.
Watch overflow: use `first.compareTo(second)` or `Integer.compare(first, second)`,
not `first - second`.

```kotlin
// Multi-key sort: primary height DESC, secondary k ASC (queue reconstruction).
fun sortPeopleForQueue(people: Array<IntArray>): Array<IntArray> {
    people.sortWith(compareByDescending<IntArray> { it[0] }.thenBy { it[1] })
    return people
}
```

> 🏭 **Where this is actually used.** Database query engines sort to group equal
keys for deduplication and to merge ordered inputs. Scheduling tools likewise
sort jobs before applying a selection rule.

> 📖 **Go deeper:** [Kotlin multi-key sorting](08-sorting-and-intervals.md#idiomatic-kotlin-multi-key-sorting) · [Kotlin collections](https://kotlinlang.org/docs/collections-overview.html)

---

## Interval scheduling and non-overlapping intervals

**In one line** — Sort by **finish time**; sweep left to right greedily keeping
each interval that doesn't overlap the last kept one. Maximises the count kept
(equivalently, minimises removals).

> 🌍 **Real-world analogy.** Book as many appointments as possible into one room.
Choose the compatible appointment that **frees the room earliest**, leaving the
most time for later visitors. A late-finishing appointment may block several
shorter ones.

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
    B --> C["For each interval"]
    C --> D{"interval(0) >= lastEnd?"}
    D -->|Yes| E["keep; lastEnd = interval(1); kept++"]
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
    for (interval in intervals) {
        if (interval[0] >= lastEnd) { kept++; lastEnd = interval[1] }   // compatible → keep
        // else overlaps the last kept one → remove it (do nothing)
    }
    return intervals.size - kept                     // removals = total − kept
}
```

**Dry run** on `[[1,2],[2,3],[3,4],[1,3]]`, sorted by end:
`[1,2],[2,3],[1,3],[3,4]`. State below is after each decision.

| `interval` | Accept/reject | `lastEnd`, `kept` | Why safe here |
|---|---|---|---|
| `[1,2]` | accept: `1 >= Int.MIN_VALUE` | `2`, `1` | earliest finish leaves every later option available |
| `[2,3]` | accept: `2 >= 2` | `3`, `2` | touching is legal; no compatible interval ends earlier |
| `[1,3]` | reject: `1 < 3` | `3`, `2` | it conflicts; replacing `[2,3]` gains no future room |
| `[3,4]` | accept: `3 >= 3` | `4`, `3` | adds an interval without disturbing earlier choices |

Return `intervals.size - kept = 4 - 3 = 1` removal. ✓

- **⏱️ Complexity** — **O(n log n)** (the sort dominates), with O(1) scan state.
  On Kotlin/JVM, sorting this object array may use **O(n)** auxiliary storage.
- **🎯 How to recognise it** — "maximum non-overlapping intervals", "minimum intervals
  to remove", or "can you attend all meetings". Balloons and room/platform counts
  are related sweeps, but their objectives and tie rules are different.
- **🐛 Bugs & edge cases** — sorting by **start** instead of end (wrong for
  maximisation); copying `>=` into a problem with closed endpoints; empty input.
- **🎤 How interviewers probe it** — *"Prove earliest-finish is optimal"* (exchange
  argument); *"What if you sort by start?"* (naive keep-first fails; you must still
  greedily keep the smaller end on every overlap); *"Minimum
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
    var rooms = 0; var maxRooms = 0; var endIndex = 0
    for (startTime in starts) {
        while (endIndex < ends.size && ends[endIndex] <= startTime) {
            rooms--; endIndex++                                // a meeting freed up
        }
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
    var arrivalIndex = 0; var departureIndex = 0; var used = 0; var best = 0
    while (arrivalIndex < arrival.size) {
        if (arrival[arrivalIndex] <= departure[departureIndex]) { // arrival wins ties
            used++; best = maxOf(best, used); arrivalIndex++
        } else {
            used--; departureIndex++
        }
    }
    return best
}
```

> 🏭 **Where this is actually used.** Booking tools use earliest finish when the
goal is to accept the most non-overlapping appointments. Room and railway-platform
capacity planning instead counts simultaneous occupancy using its own tie rules.

> 📖 **Go deeper:** [Interval scheduling](08-sorting-and-intervals.md#non-overlapping-intervals--greedy-by-earliest-end) · [Activity selection proof](https://en.wikipedia.org/wiki/Activity_selection_problem)

> 🔗 **When sorting is forbidden:** Interval scheduling reorders the input so the greedy choice is always at the front. When the input represents positions along a path that **must be visited in their original order**, you cannot sort—you must instead maintain a **monotonic frontier** as you scan.

---

## Jump Game I & II

**In one line** — I: can you reach the end? Track the **farthest reachable index**.
II: fewest jumps? Treat each "jump range" as a
**[breadth-first search (BFS)](13-graphs-fundamentals.md#breadth-first-search-bfs) layer**:
indices first reached using the same number of jumps.

> 🌍 **Real-world analogy.** Cross a river on stepping stones where each stone lets
you leap up to `nums[i]` stones ahead. For *"can I cross?"* you only care about the
**farthest** stone still in reach. For *"fewest leaps?"* you leap to wherever gets
you the widest next range — like ripples expanding one splash at a time.

**🧠 Why it works — Jump Game I (can-reach)** ⭐ — **Invariant:** `farthest` = the
maximum index reachable using any stones seen so far, capped at `nums.lastIndex`.

1. At index `i`, if `i > farthest` you're **stuck** (unreachable).
2. Otherwise extend by `minOf(nums[i], nums.lastIndex - i)`, never beyond the end.
3. If `farthest` reaches the last index, you're done.

Greedy is safe because the frontier is **monotonic** (it never moves backwards).
Every index up to it is reachable, so tracking only the maximum loses nothing.

```kotlin
fun canJump(nums: IntArray): Boolean {
    var farthest = 0
    for (i in nums.indices) {
        if (i > farthest) return false               // gap: can't get here
        farthest = maxOf(farthest, i + minOf(nums[i], nums.lastIndex - i))
        if (farthest >= nums.size - 1) return true
    }
    return true
}
```

**Dry run** on `nums=[2,0,0,1]`, in original index order — do not sort reach lengths:

| `i`, `nums[i]` | Decision | `farthest` before → after | Why safe here |
|---|---|---|---|
| `0`, `2` | accept reachable index | `0 → 2` | can reach both indices 1 and 2 |
| `1`, `0` | accept, no extension | `2 → 2` | this stone adds nothing; index 2 remains reachable |
| `2`, `0` | accept, no extension | `2 → 2` | every reachable stone has now been scanned |
| `3`, `1` | reject unreachable index | `2 → 2` | no earlier stone crosses the gap; cannot use `nums[3]` |

Return **`false`**. ✓

Clamping before addition avoids overflow in `i + nums[i]`: a jump past the last
index adds no useful reach. For `[1, Int.MAX_VALUE, 0]`, the answer is **`true`**,
not a false gap caused by integer wraparound.

**🧠 Why it works — Jump Game II (fewest jumps): the BFS-layer view** ⭐ — This is the
beautiful one. Think of indices **first reachable in `j` jumps** as BFS level `j`.
Level 0 is `{0}`.

1. Scan every index in the current level, extending `farthest`.
2. At its right boundary (`i == curEnd`), commit one more jump.
3. The next level covers `[curEnd+1 … farthest]`; set `curEnd = farthest`.

This version assumes the destination is reachable. Without that guarantee, detect
`farthest == curEnd` at a boundary: the next layer is empty.

```mermaid
flowchart LR
    L0["level 0: {0}"] --> L1["level 1: reach from 0, capped at lastIndex"]
    L1 --> L2["level 2: (curEnd+1 .. farthest)"]
    L2 --> L3["... until last index enters a level"]
```

**🤔 In plain English**

| Symbol | Meaning |
|--------|---------|
| `farthest` | the widest index the **current BFS layer** can reach |
| `curEnd` | right boundary of the current layer (where this jump "runs out") |
| `i == curEnd` | you've consumed the layer → spend one jump, open the next layer |

```kotlin
fun jump(nums: IntArray): Int {
    var jumps = 0; var curEnd = 0; var farthest = 0
    for (i in 0 until nums.size - 1) {               // no need to jump FROM the last index
        farthest = maxOf(farthest, i + minOf(nums[i], nums.lastIndex - i))
        if (i == curEnd) {                            // crossed this layer's boundary
            jumps++; curEnd = farthest                //  → must take another jump
        }
    }
    return jumps
}
```

**Dry run** on `nums=[2,3,1,1,4]`, still in original index order:

| `i`, `nums[i]` | `farthest` before → after | Decision; `jumps`, `curEnd` after | Why safe here |
|---|---|---|---|
| `0`, `2` | `0 → 2` | commit at `i == curEnd`; `1`, `2` | the initial layer is exhausted; one jump reaches up to 2 |
| `1`, `3` | `2 → 4` | defer; `1`, `2` | scan the whole layer before spending another jump |
| `2`, `1` | `4 → 4` | commit at `i == curEnd`; `2`, `4` | all one-jump options scanned; their best reach is 4 |
| `3`, `1` | `4 → 4` | defer (`3 != 4`); `2`, `4` | already inside the second layer; no extra jump needed |

The loop stops before index 4. Return **2** jumps (`0 → 1 → 4`). ✓

**⏱️ Complexity** — both **O(n)** time, **O(1)** space. **Why:** each index is
visited once; the BFS-layer interpretation guarantees the jump count is the minimum
because you never advance a layer until forced.

**🎯 How to recognise it** — "minimum jumps / steps to reach the end", "can you reach
the last index", array of reach-lengths.

**🐛 Bugs & edge cases** — looping to the **last** index in Jump II (you'd overcount
by one — stop at `n-2`); single-element array (0 jumps); a `0` that traps you in
Jump I.

> 🏭 **Where this is actually used.** Minimum-hop routing and puzzle/state-space
solvers use BFS layers. Jump Game is the compact special case where each layer
is a contiguous range, so a few boundaries replace an explicit queue.

> 📖 **Go deeper:** [BFS layers](13-graphs-fundamentals.md#breadth-first-search-bfs) · [Jump Game II](https://leetcode.com/problems/jump-game-ii/)

---

## Gas Station

**In one line** — A circular route of stations with `gas[i]` available and `cost[i]`
to reach the next; find the start from which you can complete the loop. Track the
**total** balance (feasibility) and a **running tank** that **restarts** after any
deficit.

> 🌍 **Real-world analogy.** Take a road trip around a ring of fuel stops. If the *total*
> fuel available is less than the *total* needed, no start works — period. Otherwise,
> wherever you first run dry, none of the stations you passed could have been the
> start either, so you jump the start to the next station and try again.

**🧠 Why it works — the two invariants, proved** ⭐

- **Invariant 1 — total feasibility:** If `Σ gas < Σ cost`, the answer is `−1`:
  you burn more than you can ever collect, so no starting point completes the loop.
  Conversely, **if `Σ gas ≥ Σ cost`, a solution is guaranteed to exist** (proof
  below). One pass computes `total = Σ(gas − cost)`.
- **Invariant 2 — the restart argument:** Sweep once, keeping a running `tank`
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

Use `Long` for fuel balances: even when every station fits in `Int`, their running
sum may not. The returned start remains an `Int` index.

```kotlin
fun canCompleteCircuit(gas: IntArray, cost: IntArray): Int {
    var total = 0L    // grand balance → feasibility
    var tank = 0L     // running balance → restart trigger
    var start = 0
    for (i in gas.indices) {
        val diff = gas[i].toLong() - cost[i]
        total += diff
        tank  += diff
        if (tank < 0) { start = i + 1; tank = 0L }   // can't reach i+1 from current start
    }
    return if (total < 0) -1 else start
}
```

**Dry run** on `gas=[1,2,3,4,5]`, `cost=[3,4,5,1,2]`, in route order, not sorted.
For `tank`, show addition and then any reset; other state is after the decision.

| `i`, `diff` | `tank` before → after | Decision; `total`, `start` | Why safe here |
|---|---|---|---|
| `0`, `-2` | `0 → -2 → 0` | reject start 0; `-2`, `1` | station 0 cannot reach station 1 |
| `1`, `-2` | `0 → -2 → 0` | reject start 1; `-4`, `2` | station 1 also fails its first leg |
| `2`, `-2` | `0 → -2 → 0` | reject start 2; `-6`, `3` | station 2 also fails its first leg |
| `3`, `+3` | `0 → 3` | retain start 3; `-3`, `3` | tank is non-negative; no new lower prefix |
| `4`, `+3` | `3 → 6` | retain start 3; `0`, `3` | non-negative total now certifies the wrap |

Return **3**. Wrapping from there gives tank values `3,6,4,2,0`. ✓

**⏱️ Complexity** — **O(n)** time, **O(1)** space — a single pass replaces the naive
**O(n²)** "try every start". **Why:** the restart argument proves we never need to
revisit a skipped start.

**🎯 How to recognise it** — circular array, "can you complete the loop", running
resource that must stay non-negative, "find the starting index".

**🐛 Bugs & edge cases** — forgetting the total-feasibility check (running-tank alone
isn't enough); off-by-one on `start = i + 1`; wrapping — you *don't* actually
simulate the wrap because Invariant 1 already certifies feasibility.

> 🏭 **Where this is actually used.** Choosing a feasible start on a circular
delivery route is this engineering model when fuel is collected along the way
and tank capacity does not bind.

> 📖 **Go deeper:** [Prefix sums](04-arrays-and-strings.md#prefix-sums-1d) · [Gas Station](https://leetcode.com/problems/gas-station/)

---

## Task Scheduler

**In one line** — Schedule tasks with a cooldown `n` between identical tasks in the
fewest slots. A **closed-form formula** built around the **most frequent** task
gives the answer; a **max-heap** simulation is the general fallback.

> 🌍 **Real-world analogy.** Alternate gym exercises so a muscle group gets `n`
rest slots before working again. The exercise repeated **most often** creates the
spacing pressure; put other exercises in those gaps instead of standing idle.

**🧠 Why it works — the formula derivation** ⭐ — Let `maxFreq` be the highest task
count and `tiedMax` the number of task labels sharing that frequency.
The most frequent task forces `maxFreq − 1` "frames", each of length `n + 1`
(the task plus its cooldown), followed by the `tiedMax` final copies:

```text
frame length (n+1):  [A ? ? ? | A ? ? ? | ... ] A B C   (tiedMax tasks in the tail)
                      \___ maxFreq - 1 frames ___/  \_ last _/
```

- Total from the skeleton = `(maxFreq − 1) × (n + 1) + tiedMax`.
- **But** if there are *many distinct tasks*, the gaps fill up and there's **no
  idle time** — then the answer is just `tasks.size`.

So the answer is **`max( (maxFreq − 1) × (n + 1) + tiedMax , tasks.size )`**. The `max`
elegantly handles both regimes: cooldown-bound (formula) vs task-bound (no idles).

```mermaid
flowchart TD
    A["Find maxFreq and tiedMax"] --> B["skeleton = (maxFreq-1)*(n+1) + tiedMax"]
    B --> C["answer = max(skeleton, tasks.size)"]
```

**Kotlin — the formula (O(N)):**

`maxOrNull()!!` asserts a non-null maximum; the 26-slot frequency array is nonempty.
These fixed-size arrays support uppercase `A`–`Z`. Compute times in `Long`;
`Math.toIntExact` preserves the `Int` API but throws `ArithmeticException` if a
generalised schedule is too long to represent, rather than returning a wrapped count.

```kotlin
fun leastInterval(tasks: CharArray, n: Int): Int {
    if (tasks.isEmpty()) return 0
    val freq = IntArray(26)
    for (task in tasks) freq[task - 'A']++
    val maxFreq = freq.maxOrNull()!!
    val tiedMax = freq.count { it == maxFreq }
    val skeleton = (maxFreq - 1L) * (n + 1L) + tiedMax
    return Math.toIntExact(maxOf(skeleton, tasks.size.toLong()))
}
```

**Skeleton dry run** on `tasks=[A,A,A,B,B,B]`, `n=2`:

| Quantity | Value | Meaning |
|---|---:|---|
| `maxFreq` | 3 | three copies determine the number of rows |
| full gaps | `maxFreq-1 = 2` | only gaps before the final copies require spacing |
| frame width | `n+1 = 3` | one anchor task plus two cooldown positions |
| `tiedMax` | 2 | both `A` and `B` occupy the tail |
| `skeleton` | `2×3+2 = 8` | schedule `A B _ \| A B _ \| A B` |
| task bound | `tasks.size = 6` | cannot use fewer slots than tasks |
| answer | `maxOf(8,6) = 8` | cooldown, not task count, is binding |

Return **8**. For `n=0`, the task bound instead gives **6**. ✓

**The heap alternative** (a basis for emitting a schedule if labels are retained):
repeatedly take the `n+1` most frequent available tasks, decrement them, and
re-add those still remaining; count slots (including idles).
This counting template still assumes unit durations and a uniform cooldown;
varying costs or durations need a different scheduling model.

```kotlin
import java.util.PriorityQueue
fun leastIntervalHeap(tasks: CharArray, n: Int): Int {
    val freq = IntArray(26); for (task in tasks) freq[task - 'A']++
    val pq = PriorityQueue<Int>(compareByDescending { it }) // priority queue: largest count first
    for (frequency in freq) if (frequency > 0) pq.add(frequency)
    var time = 0L
    while (pq.isNotEmpty()) {
        val remainingCounts = mutableListOf<Int>()
        var slots = n + 1L                           // one cooldown window
        while (slots > 0 && pq.isNotEmpty()) {
            val frequency = pq.poll()
            if (frequency - 1 > 0) remainingCounts.add(frequency - 1)
            time++; slots--
        }
        pq.addAll(remainingCounts)
        if (pq.isNotEmpty()) time += slots           // remaining slots are idles
    }
    return Math.toIntExact(time)
}
```

**Dry run** of the heap on `tasks=[A,A,A,B,B,B]`, `n=2`.
Each `pq` below is shown in descending poll order, not heap storage order.
Labels illustrate equal counts; the code needs no tie rule. Each window starts
with `slots=3` and an empty `remainingCounts`; `time` starts at 0.

| `pq` before → after | Accept/defer decision | State after step | Why safe here |
|---|---|---|---|
| `[3,3] → [3]` | accept A; defer its two copies | `remainingCounts=[2]`, `slots=2`, `time=1` | A ties for most copies; serving it begins mandatory spacing |
| `[3] → []` | accept B; defer its two copies | `remainingCounts=[2,2]`, `slots=1`, `time=2` | B differs from A; it fills a required gap |
| `[] → [2,2]` | re-add counts; accept one idle | `slots=1`, `time=3` | neither label may repeat yet |
| `[2,2] → [2]` | accept A; defer its final copy | `remainingCounts=[1]`, `slots=2`, `time=4` | A's cooldown is over; it remains a most-frequent task |
| `[2] → []` | accept B; defer its final copy | `remainingCounts=[1,1]`, `slots=1`, `time=5` | B's cooldown is over; again it fills A's gap |
| `[] → [1,1]` | re-add counts; accept one idle | `slots=1`, `time=6` | both final copies still need spacing |
| `[1,1] → [1]` | accept final A | `remainingCounts=[]`, `slots=2`, `time=7` | its cooldown is over; no copy remains to defer |
| `[1] → []` | accept final B; reject trailing idle | `remainingCounts=[]`, `slots=1`, `time=8` | all tasks are done; cooldown after them costs nothing |

Return **8**, meeting the skeleton lower bound, so no shorter schedule exists. ✓

**⏱️ Complexity** — formula **O(N)** time, **O(1)** space (26 letters); heap
**O(N log 26) = O(N)**. **Why the formula works:** the most-frequent task is the
binding constraint, and the `max` picks whichever regime dominates.

**🎯 How to recognise it** — "cooldown / cooling interval between identical items",
"minimum time to run all tasks", "rearrange so no two same are within k" (358 and
767 are cousins).

**🐛 Bugs & edge cases** — empty tasks (answer 0; guard before applying the
formula); `n = 0` (answer is `tasks.size`); the `tiedMax` tie-count is essential
(forgetting it undercounts the tail); the `max` with `tasks.size` handles the
"plenty of distinct tasks" case.

> 🏭 **Where this is actually used.** Cooldown-constrained work queues arise when
repeated operations must be spaced out. Priority queues also serve OS scheduling,
but the formula here assumes unit jobs and a uniform cooldown.

> 📖 **Go deeper:** [PriorityQueue API](12-heaps-and-priority-queues.md#the-kotlinjvm-priorityqueue-api) · [Task Scheduler](https://leetcode.com/problems/task-scheduler/)

---

## More greedy families (compact)

Each of these is a first-class interview problem; here's the greedy core.

### Candy (135) — two passes

Children in a row with ratings; each gets ≥ 1 candy and **more than a strictly
lower-rated neighbour**.

> 🌍 **Real-world analogy.** At a sports day, give every child at least one prize
token. A child who scored higher than the child next to them needs a larger pile;
checking only from the left misses comparisons on the right.

Greedy in **two sweeps**: left-to-right give `+1` over the left neighbour when
rating increases; right-to-left do the same for the right neighbour.
Take the **max** at each position so both constraints hold.
Kotlin's `downTo` visits indices in descending order, including the endpoint.

```kotlin
fun candy(ratings: IntArray): Int {
    if (ratings.isEmpty()) return 0
    val n = ratings.size; val candies = IntArray(n) { 1 }
    for (i in 1 until n)
        if (ratings[i] > ratings[i-1]) candies[i] = candies[i-1] + 1
    for (i in n-2 downTo 0)
        if (ratings[i] > ratings[i+1]) candies[i] = maxOf(candies[i], candies[i+1]+1)
    return Math.toIntExact(candies.sumOf { it.toLong() })
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `ratings=[1,0,2]` → **5** candies |
| Greedy state | `candies` starts `[1,1,1]`; left pass → `[1,1,2]`; right pass raises index 0 → `[2,1,2]`; sum `5` |
| Tempting wrong alternative | one left-to-right pass leaves `[1,1,2]`, violating `ratings[0] > ratings[1]`; one direction cannot see both neighbour constraints |

**Why two passes:** each pass enforces **one** neighbour constraint; the `max`
merges them. A single pass can't see both sides. **O(n)** / **O(n)**.
Sum in `Long` before the checked `Int` conversion: a long increasing run can need
more candies than `Int` can represent, even though each child's count fits.

> 🏭 **Where this is actually used.** Minimum resource allocation along an ordered
chain uses this pattern when neighbouring ranks impose strict lower bounds on
allocations.

> 📖 **Go deeper:** [Proving allocation rules](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min)

### Partition Labels (763) — extend to the last occurrence

Partition a string so each letter appears in **one** part, maximising the number of
parts.

> 🌍 **Real-world analogy.** Pack a row of labelled gifts into as many boxes as
possible, without splitting a label across boxes. Before closing a box, look
ahead to the last gift matching any label already inside; that gift determines
how far the box must extend.

Greedy: precompute each letter's **last index**; sweep, extending the current
`partitionEnd` to `maxOf(partitionEnd, last[text[i]-'a'])`.
A part can close at `i == partitionEnd`: every letter inside it has finished.

```kotlin
fun partitionLabels(text: String): List<Int> {
    val last = IntArray(26); for (i in text.indices) last[text[i]-'a'] = i
    val partitionSizes = mutableListOf<Int>(); var start = 0; var partitionEnd = 0
    for (i in text.indices) {
        partitionEnd = maxOf(partitionEnd, last[text[i]-'a'])
        if (i == partitionEnd) { partitionSizes.add(partitionEnd - start + 1); start = i + 1 }
    }
    return partitionSizes
}
```

The [worked trace](#-worked-6-partition-labels-763-) follows `"abaccd"` through
these boundaries, returning `[3,2,1]`.

**Why it works:** a part can close only when every letter it contains has no later
occurrence — exactly `i == partitionEnd`. **O(n)** / **O(1)**.

> 🏭 **Where this is actually used.** Batching an ordered dataset so every key belongs
to one batch uses this last-occurrence closure. It needs a finite input or known
last occurrences, not an unrestricted live stream.

> 📖 **Go deeper:** [Merging overlapping spans](08-sorting-and-intervals.md#merge-intervals)

### Queue Reconstruction by Height (406) — tallest first

Each person `[h, k]` should have exactly `k` taller-or-equal people ahead.

> 🌍 **Real-world analogy.** Rebuild a queue for a class photograph from each
person's count of equally tall or taller people ahead. Place tall people first;
inserting a shorter person later does not change the taller people's counts.

Greedy: sort by **height descending, then k ascending**; insert each person at
index `k`.
Because taller people are placed first, inserting a shorter person at index `k`
doesn't disturb the count of the taller ones already placed.

The **`k` ascending tie-break for equal heights is required** because equal-height
people count each other. Insert the person needing fewer equals ahead first. For
example, `[7,0]` must be placed before `[7,1]`; reversing that order tries to put
`[7,1]` at index 1 before any equal-height person exists.

```kotlin
fun reconstructQueue(people: Array<IntArray>): Array<IntArray> {
    people.sortWith(compareByDescending<IntArray> { it[0] }.thenBy { it[1] })
    val result = ArrayList<IntArray>()
    for (person in people) result.add(person[1], person) // insert at index k
    return result.toTypedArray()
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

> 🏭 **Where this is actually used.** Reconstructing an ordered roster from
relative-rank records is this class of problem. The insertion rule applies when
lower-ranked entries do not affect earlier counts.

> 📖 **Go deeper:** [Multi-key ordering](08-sorting-and-intervals.md#idiomatic-kotlin-multi-key-sorting)

### Remove K Digits (402) — monotonic-stack greedy

Remove `k` digits to make the smallest number.

> 🌍 **Real-world analogy.** Lay numbered tiles in a row and remove a fixed number
without moving the others. Removing a large tile just before a smaller one
brings the smaller tile forward, improving the first place where the row changes.

Greedy with a **monotonic increasing stack**: while the incoming digit is
**smaller** than the stack top and you still
have removals left, pop (removing a bigger high-order digit shrinks the number most).
This is the [monotonic stack](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) pattern.
`ArrayDeque` is a double-ended queue; using only its last end makes it a stack.

```kotlin
fun removeKdigits(digits: String, k: Int): String {
    var remaining = k; val stack = ArrayDeque<Char>()
    for (digit in digits) {
        while (remaining > 0 && stack.isNotEmpty() && stack.last() > digit) {
            stack.removeLast(); remaining--
        }
        stack.addLast(digit)
    }
    repeat(remaining) { stack.removeLast() }         // no smaller successor: trim the end
    val result = stack.joinToString("").trimStart('0')
    return if (result.isEmpty()) "0" else result
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `digits="1432219"`, `k=3` → **`"1219"`** |
| Greedy state | `stack`/`remaining`: `[1]/3`, `[1,4]/3`, incoming `3` pops `4` → `[1,3]/2`, incoming `2` pops `3` → `[1,2]/1`, later incoming `1` pops one `2` → `[1,2,1]/0`, then append `9` |
| Tempting wrong alternative | deleting the three numerically largest digits (`4,3,9`) yields `1221`; position matters, so remove a large **earlier** digit when a smaller successor proves it is dominated |

**Why it works:** a higher-order digit weighs more, so removing a big digit that
precedes a smaller one yields the largest decrease — the greedy pop.
Each digit is pushed and popped at most once: pops cost **amortised O(1)**
(constant per digit when spread over the whole scan), hence **O(n)** time and
**O(n)** space.

> 🏭 **Where this is actually used.** The monotonic-stack mechanism also computes
stock spans and maximal histogram rectangles. Removing digits teaches the same
rule of discarding an earlier item once a later one proves it unnecessary.

> 📖 **Go deeper:** [Monotonic stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece)

### Huffman Coding — merge the two smallest (exchange proof)

Build an optimal prefix code: repeatedly **merge the two lowest-frequency nodes** (a
min-heap), assigning them the longest codewords.

> 🌍 **Real-world analogy.** Build a hanging mobile from labelled cards.
Each fork adds one left/right turn to a card's route from the top, so frequently
chosen cards should hang nearer the top. Joining the two least-used cards at a
fork makes the extra turn cheapest.

**Exchange-argument sketch:** for the selected two minimum-frequency symbols,
**there exists an optimal tree** in which they are sibling leaves at greatest
depth. Swap those symbols with deepest sibling leaves; weighted path length
does not increase.

Contracting that sibling pair gives a smaller optimal instance, so merging them
first is safe. With ties, other optimal trees may pair different minimum-frequency
symbols. Each merge adds one bit for every symbol in its two subtrees, explaining
why its combined frequency is added to `cost`.

```kotlin
import java.util.PriorityQueue
fun huffmanCost(freqs: IntArray): Long {           // total weighted code length
    val pq = PriorityQueue<Long>(); for (frequency in freqs) pq.add(frequency.toLong())
    var cost = 0L
    while (pq.size > 1) {
        val smallest = pq.poll(); val nextSmallest = pq.poll()
        cost += smallest + nextSmallest
        pq.add(smallest + nextSmallest)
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

> 🏭 **Where this is actually used.** Huffman coding is part of DEFLATE compression
used by ZIP and of common JPEG encoding; shorter codes for frequent symbols
reduce the total bit count.

> 📖 **Go deeper:** [Huffman coding](https://en.wikipedia.org/wiki/Huffman_coding)

### Boats to Save People (881) — two pointers after sort

Minimise boats when each carries ≤ 2 people within a weight `limit`.

> 🌍 **Real-world analogy.** On a two-seat boat, the heaviest passenger must leave
> on some trip. Try the lightest waiting passenger beside them; if even that pair
> is too heavy, nobody else can share this trip.

Sort; pair the **heaviest** (`heaviestIndex`) with the **lightest** (`lightestIndex`) if they fit, else the heaviest
goes alone. Two pointers from both ends expose those candidates.

```kotlin
fun numRescueBoats(people: IntArray, limit: Int): Int {
    people.sort()
    var lightestIndex = 0
    var heaviestIndex = people.size - 1
    var boats = 0
    while (lightestIndex <= heaviestIndex) {
        if (people[lightestIndex].toLong() + people[heaviestIndex] <= limit) {
            lightestIndex++                          // lightest fits with heaviest
        }
        heaviestIndex--                              // heaviest always leaves
        boats++
    }
    return boats
}
```

| Beginner checkpoint | Answer |
|---|---|
| Sample / output | `people=[3,2,2,1]`, `limit=3` → **3 boats** |
| Greedy state | sorted `[1,2,2,3]` (`lightestIndex=0, heaviestIndex=3`); `3` cannot pair with `1` → alone (`heaviestIndex=2`); pair `2+1` (`lightestIndex=1, heaviestIndex=1`); final `2` alone |
| Tempting wrong alternative | pairing the two lightest first can waste partners: `[1,1,2,2]`, limit `3` takes 3 boats that way, but pairing each `2` with a `1` takes 2 |

**Why it works (exchange):** the heaviest person must travel; pairing them with the
lightest compatible person is never worse than pairing with anyone heavier.
**O(n log n)**.

> 🏭 **Where this is actually used.** Two-item capacity packing appears in two-seat
transport and paired-load planning. The proof depends on the two-item limit;
larger vehicle capacities are a different packing problem.

> 📖 **Go deeper:** [Opposite-direction two pointers](06-two-pointers-and-sliding-window.md#opposite-direction-two-pointers)

### Hand of Straights (846) / Hand of Groups — smallest-first

Rearrange cards into groups of `groupSize` consecutive values.

> 🌍 **Real-world analogy.** Bundle numbered tickets into fixed-size consecutive
runs. The lowest unused ticket cannot be in the middle of a bundle: the smaller
tickets it would need are already gone.

Greedy: always start a group at the **smallest remaining** card; it *must* anchor
a group, so consume
`start, start+1, …, start+groupSize-1` from a `TreeMap`/frequency map.
If any is missing → impossible.

In Kotlin, `count[value] ?: return false` returns immediately when the lookup is
null; `?:` supplies the alternative to a null value.
Store card values as `Long` keys so the exclusive bound `start + groupSize`
cannot wrap to a negative number and turn a required group into an empty loop.

```kotlin
fun isNStraightHand(hand: IntArray, groupSize: Int): Boolean {
    if (hand.size % groupSize != 0) return false
    val count = java.util.TreeMap<Long, Int>()
    for (card in hand) count.merge(card.toLong(), 1, Int::plus)
    while (count.isNotEmpty()) {
        val start = count.firstKey()                 // smallest must start a group
        for (value in start until start + groupSize) {
            val remaining = count[value] ?: return false // missing → impossible
            if (remaining == 1) count.remove(value) else count[value] = remaining - 1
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

> 🏭 **Where this is actually used.** Bundling sequentially numbered stock or tickets
into fixed-size runs is the same grouping problem; lowest-first prevents stranded
lower-numbered items.

> 📖 **Go deeper:** [Ordered frequency maps](12-heaps-and-priority-queues.md#when-to-use-treesettreemap-instead)

### Minimum Deletions to Make a String Balanced — running count

Given a string of `a`/`b`, delete the fewest chars so no `b` precedes an `a` (all
`a`s before all `b`s).

> 🌍 **Real-world analogy.** A tray holds unwashed (`a`) and washed (`b`) cups in
a fixed order. Remove cups, without moving the others, to leave all unwashed
cups before the washed ones. A late unwashed cup forces you to remove it or the
washed cups before it.

Greedy one pass: track the count of `b`s seen; on each `a`, you must delete
**either** all preceding `b`s **or** this `a` — take the cheaper
(`min`). This is greedy sliding into DP territory but stays O(n)/O(1).

```kotlin
fun minimumDeletions(text: String): Int {
    var deletions = 0; var bCount = 0
    for (ch in text) {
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

> 🏭 **Where this is actually used.** Cleaning a two-phase event log by deleting the
fewest out-of-order events is this model when events cannot be reordered.
More than two phases require a richer state.

> 📖 **Go deeper:** [DP state reasoning](17-dynamic-programming.md#two-diagnostic-questions)

---

## Greedy + heap, and greedy + binary-search combos

A heap exposes the best currently available choice; binary search chooses an
answer to test with a greedy feasibility check.

> 🌍 **Real-world analogy.** At a market, choose the best fruit from the baskets
currently on display; a newly arriving basket may change that choice.
For a different task, try a middle-sized crate for a fixed row of parcels:
if it fits, test a smaller crate; otherwise test a larger one.

These give two recurring "greedy plus a helper structure" shapes:

- **Greedy + heap** — when the greedy choice is "take the current best among a
  *changing* set", a **priority queue** supplies it in `O(log n)`.

  Examples: *Task Scheduler* (heap of frequencies), *IPO / Maximize Capital*
  (502 — max-heap of
  affordable projects), *Minimum Cost to Hire K Workers* (857 — sort by ratio, heap
  of the k smallest quality), *Reorganize String* (767 — heap of most-frequent
  chars). See [12 · Heaps](12-heaps-and-priority-queues.md).

- **Greedy + binary search** — when you're greedily testing feasibility of a
  numeric answer that's **monotonic** ("is `X` achievable?"), **binary-search the
  answer** and greedily check each guess.

  Examples: *Koko Eating Bananas* (875),
  *Split Array Largest Sum* (410), *Capacity to Ship Packages in D Days* (1011),
  *Minimum Number of Days to Make m Bouquets* (1482). See
  [binary search on the answer](07-binary-search.md#binary-search-on-the-answer).

💡 Both combos share a signature: a **greedy verifier** that runs in one pass, wrapped
in a structure (heap or binary search) that feeds it candidates in the right order.

| Combo | Compact sample → output | Greedy state | Tempting wrong alternative |
|---|---|---|---|
| **Greedy + heap (IPO 502)** | `k=2`, capital `0`, profits `[1,2,3]`, required capital `[0,1,1]` → final capital **4** | sort by required capital; push every newly affordable profit; max-heap chooses `1`, then `3` | choosing merely the lowest-capital project after several are affordable can take profit `2` instead of `3` |
| **Greedy verifier + binary search (Ship Packages 1011)** | weights `[1,2,3,1,1]`, `days=4` → minimum capacity **3** | for capacity `C`, greedily fill each day in order; “ships within 4 days” is false below 3 and true from 3 upward | reordering packages changes the problem; binary search is legal only because feasibility is monotone in `C` |

> 🏭 **Where this is actually used.** Priority queues drive discrete-event simulation
and scheduling. Binary search around a monotone capacity check supports sizing
ordered workloads without trying every possible capacity.

> 📖 **Go deeper:** [Binary search on the answer](07-binary-search.md#binary-search-on-the-answer) · [Priority queues](12-heaps-and-priority-queues.md#the-kotlinjvm-priorityqueue-api)

> 🔗 **Turning intuition into an interview pass:** Knowing the greedy patterns is half the battle; the other half is defending your choice out loud when an interviewer asks *"how do you know that local pick won't hurt you later?"* Use the four-step script below on every greedy problem.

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

> 📖 **Go deeper:** [Arguing correctness out loud](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min)

---

## 📋 Problem set — greedy

Ordered easy → hard. ⭐ = must-do. Every problem links to its canonical LeetCode statement and appears in the chapter's Problem Index.

### 🧩 Worked: 1. Assign Cookies (455) ⭐

🔗 **[LeetCode 455 · Assign Cookies](https://leetcode.com/problems/assign-cookies/)** — *Easy · The gentlest possible greedy + exchange argument — a clean warm-up.*

> 🌍 **Real-world framing:** Hand out limited snacks to satisfy as many appetites as possible.

- **Restate:** Each child has a greed factor `greedFactors[i]`; each cookie a size `cookieSizes[j]`. A
  child is content if given a cookie with `cookieSizes[j] ≥ greedFactors[i]`. Maximise content children;
  each cookie used once.
- **Expected result / sample I/O:** `greedFactors=[1,2,3]`, `cookieSizes=[1,1]` → **`1`**.
- **Constraint clues & legality:** Feasibility is monotone: if a cookie cannot
  satisfy the least-greedy remaining child, it cannot satisfy any greedier one.
  One-use assignments and a maximum-count objective make an exchange proof
  possible. Target: sorting plus one scan.
- **The trigger:** "maximise matched pairs under a threshold" → sort both, greedily
  match smallest cookie that satisfies the least-greedy child.
- **Brute force:** try all assignments → factorial. Pointless.
- **Key insight:** Sort children and cookies ascending; walk both with two pointers,
  giving the **smallest sufficient** cookie to the **least greedy** unsatisfied child.
- **Alternatives:** Bipartite maximum matching is correct but unnecessarily heavy
  and slower for this ordered threshold graph. Giving the largest cookie first can
  waste it on a child a smaller cookie could satisfy, reducing future options.

```kotlin
fun findContentChildren(greedFactors: IntArray, cookieSizes: IntArray): Int {
    greedFactors.sort(); cookieSizes.sort()
    var child = 0; var cookie = 0
    while (child < greedFactors.size && cookie < cookieSizes.size) {
        if (cookieSizes[cookie] >= greedFactors[child]) child++ // this cookie satisfies this child
        cookie++                                                // either way, move past this cookie
    }
    return child
}
```

**Dry run** — `greedFactors=[1,2,3]`, `cookieSizes=[1,1]`:

| child | cookie | cookieSizes[cookie] ≥ greedFactors[child]? | content |
|-------|--------|--------------------------------------------|---------|
| 0 (greedFactors=1) | 0 (cookieSizes=1) | 1≥1 ✔ | child→1 |
| 1 (greedFactors=2) | 1 (cookieSizes=1) | 1≥2 ✗ | — |
| 1 | 2 (end) | stop | — |

Result **1**. ✔

- **Complexity:** **O(n log n + m log m)** time. The two-pointer scan is O(1)
  space; primitive-sort workspace and worst-case details depend on the Kotlin target
  and runtime version. **Why (exchange):** giving the smallest sufficient cookie to
  the least-greedy child never wastes a large cookie that a greedier child needs —
  swap-safe.
- **Correctness proof idea:** In any optimal assignment, consider the least-greedy
  remaining child. If it has a larger cookie, swap in the smallest sufficient one;
  any displaced child can use the larger cookie. If it is unmatched, reassign that
  smallest sufficient cookie to it without reducing the count. If both are unused,
  the assignment was not optimal. Repeat on the remaining children and cookies.
- **Variants:** *Boats to Save People* (881) pairs people under a combined weight
  limit, so consider heaviest plus lightest; *Two City Scheduling* (1029) adds equal
  city quotas, so sort by the cost difference rather than absolute size.

### 🧩 Worked: 2. Non-overlapping Intervals (435) ⭐

🔗 **[LeetCode 435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/)** — *Medium · The interval-scheduling exchange argument in its purest form.*

> 🌍 **Real-world framing:** Cancel the fewest room bookings to leave a conflict-free calendar.

- **Restate:** Minimum number of intervals to remove so the rest don't overlap.
- **Expected result / sample I/O:**
  `[[1,2],[2,3],[3,4],[1,3]]` → **`1`** removal.
- **Constraint clues & legality:** "Minimum removals" is equivalent to maximising
  the number kept. Compatibility uses `next.start >= lastEnd`, so touching endpoints
  are legal. Earliest finish leaves a superset of future opportunities, licensing
  the exchange. Target: **O(n log n)**.
- **The trigger:** "minimum removals to make non-overlapping" → sort by **end**, keep
  greedily.
- **Brute force:** try all subsets, check disjoint → `2ⁿ`.
- **Key insight:** Maximise the kept set (`= n − removals`) by always keeping the
  interval that ends earliest among compatible ones.
- **Alternatives:** Weighted interval scheduling needs DP because intervals have
  different profits; earliest finish only maximises **count** here. Sorting by start
  and keeping the first interval fails—for `[1,10],[2,3],[3,4]` it keeps one instead
  of two. Subset search is correct but O(2ⁿ).

```kotlin
fun eraseOverlapIntervals(intervals: Array<IntArray>): Int {
    intervals.sortBy { it[1] }
    var lastEnd = Int.MIN_VALUE; var kept = 0
    for (interval in intervals)
        if (interval[0] >= lastEnd) { kept++; lastEnd = interval[1] }
    return intervals.size - kept
}
```

- **Dry run:** follow the [sorted step table above](#interval-scheduling-and-non-overlapping-intervals)
  for this same input: `kept = 3`, so return **1** removal. ✓
- **Complexity:** **O(n log n)** time. The greedy scan is O(1) space, but
  `Array<IntArray>.sortBy` on Kotlin/JVM is an object-array sort and may use O(n)
  temporary space. **Why:** earliest-finish is exchange-safe (activity selection).
- **Correctness proof idea:** Replace the first interval of any optimal kept set with
  the greedy earliest-finishing compatible interval. It finishes no later, so every
  later interval remains feasible and the count is unchanged. Induct on the
  remaining suffix.
- **Variants:** *Minimum Arrows to Burst Balloons* (452) covers all intervals with
  points rather than discarding conflicts; *Meeting Rooms II* (253) keeps every
  meeting and counts peak occupancy; *Merge Intervals* (56) combines coverage
  instead of selecting disjoint inputs.

### 🧩 Worked: 3. Jump Game II (45) ⭐

🔗 **[LeetCode 45 · Jump Game II](https://leetcode.com/problems/jump-game-ii/)** — *Medium · The BFS-layer greedy — a favourite because the naive DP is `O(n²)`.*

> 🌍 **Real-world framing:** Cross stepping stones in the fewest leaps, with limited reach at each stone.

- **Restate:** Minimum jumps to reach the last index, where `nums[i]` is the max jump
  from `i`.
- **Expected result / sample I/O:** `[2,3,1,1,4]` → **`2`**.
- **Constraint clues & legality:** The standard problem guarantees the last index is
  reachable; otherwise detect `farthest == curEnd` at a boundary and report failure.
  Forward jumps make reachable indices contiguous layers, which is what permits an
  O(1)-state BFS simulation. Target: **O(n)**, improving on O(n²) DP.
- **The trigger:** "minimum jumps/steps", reach-lengths array.
- **Brute force:** DP `dp[i] = min jumps to i` → **O(n²)**.
- **Key insight:** Indices first reachable in `j` jumps form **BFS layer `j`**; increment
  the count each time the scan crosses the current layer's boundary.
- **Alternatives:** `dp[i]=min(dp[j]+1)` over all predecessors succeeds in O(n²).
  An explicit BFS also succeeds but redundantly enqueues contiguous indices.
  Jumping immediately from each position to its locally farthest landing can fail;
  the algorithm instead scans the **whole current layer** before choosing its next
  boundary.

```kotlin
fun jump(nums: IntArray): Int {
    var jumps = 0; var curEnd = 0; var farthest = 0
    for (i in 0 until nums.size - 1) {
        farthest = maxOf(farthest, i + minOf(nums[i], nums.lastIndex - i))
        if (i == curEnd) { jumps++; curEnd = farthest }
    }
    return jumps
}
```

- **Dry run:** use the [Jump Game II step table](#jump-game-i--ii) on the same
  `nums=[2,3,1,1,4]`: the boundary advances `0 → 2 → 4`, giving **2** jumps. ✓
- **Complexity:** **O(n)** / **O(1)**: scan each index once with three counters.
  You advance a layer only when forced, so the layer count is minimal.
- **Correctness proof idea:** Before a boundary update, each scanned index in the
  current layer was first reachable in `jumps` moves. `farthest` records the best
  reach in one more move from that layer. Setting `curEnd=farthest` constructs
  the next BFS layer; the first layer containing the end has minimum depth.
- **Variants:** *Jump Game* (55) asks only reachability, so no layer count is needed;
  *Jump Game III/IV* require BFS over explicit moves rather than a contiguous
  frontier; *Video Stitching* (1024) extends interval coverage instead of index reach.

### 🧩 Worked: 4. Gas Station (134) ⭐

🔗 **[LeetCode 134 · Gas Station](https://leetcode.com/problems/gas-station/)** — *Medium · Two invariants + the restart argument — a proof interviewers love to probe.*

> 🌍 **Real-world framing:** Start a circular delivery loop where collected fuel keeps the trip moving.

- **Restate:** Circular stations; `gas[i]` fuel, `cost[i]` to reach the next. Return a
  start index that completes the loop, or `−1`.
- **Expected result / sample I/O:** `gas=[1,2,3,4,5]`,
  `cost=[3,4,5,1,2]` → **`3`**.
- **Constraint clues & legality:** The resource change is additive
  `diff = gas[i].toLong() - cost[i]`; a full tour is possible only if the total is
  non-negative. The restart proof relies on collecting every deficit since the
  current candidate start. Target: **O(n)** rather than simulating all starts.
- **The trigger:** circular array, non-negative running resource, "find the start".
- **Brute force:** simulate from every start → **O(n²)**.
- **Key insight:** Feasible iff `Σgas ≥ Σcost`; the answer is the station **after**
  the last point where a running tank went negative.
- **Alternatives:** Brute simulation from every start succeeds in O(n²). A prefix-sum
  solution that starts after the minimum prefix is another correct formulation.
  Restarting after each individually negative station is wrong: feasibility depends
  on the cumulative tank, not a single edge.

```kotlin
fun canCompleteCircuit(gas: IntArray, cost: IntArray): Int {
    var total = 0L; var tank = 0L; var start = 0
    for (i in gas.indices) {
        val diff = gas[i].toLong() - cost[i]; total += diff; tank += diff
        if (tank < 0) { start = i + 1; tank = 0L }
    }
    return if (total < 0) -1 else start
}
```

- **Dry run:** the [route-order table above](#gas-station) uses this same input.
  It shows each negative `tank` resetting to 0; `total = 0`, so return **3**. ✓
- **Complexity:** **O(n)** / **O(1)**. **Why:** the restart argument proves skipped
  starts can't work, so one pass suffices.
- **Correctness proof idea:** With prefix sums of `gas[i]-cost[i]`, the algorithm's
  final `start` is immediately after the minimum prefix. Every rotated prefix from
  that start is non-negative: before wrapping it is a difference from the minimum;
  after wrapping it additionally includes the non-negative total sum. Therefore the
  tank never drops below zero.
- **Variants:** *Gas Station* with multiple tanks requires tracking each resource,
  so the single-balance proof does not automatically transfer. General circular
  running-sum problems reuse the restart argument when resource changes are additive.

### 🧩 Worked: 5. Task Scheduler (621) ⭐

🔗 **[LeetCode 621 · Task Scheduler](https://leetcode.com/problems/task-scheduler/)** — *Medium · The most-frequent-item formula — elegant once derived.*

> 🌍 **Real-world framing:** Schedule repeated jobs with mandatory recovery time between matching jobs.

- **Restate:** Given task letters and a cooldown `n` between identical tasks, return
  the minimum number of time units (tasks + idles).
- **Expected result / sample I/O:** `[A,A,A,B,B,B]`, `n=2` → **`8`**.
- **Constraint clues & legality:** Unit-duration tasks, identical cooldown for every
  label, and free reordering license the frequency formula. If durations,
  label-specific cooldowns, release times, or precedence constraints vary, use a
  simulation/scheduling model instead. Target: O(N+alphabet).
- **The trigger:** "cooldown between identical items", "minimum time".
- **Brute force:** simulate slot-by-slot with a heap (the `leastIntervalHeap` above)
  → correct but longer.
- **Key insight:** The top-frequency task builds a skeleton of `(maxFreq−1)` frames of
  length `(n+1)`, plus `tiedMax` tied-max tasks in the tail; answer =
  `max(skeleton, tasks.size)`.
- **Alternatives:** A max-heap plus cooldown queue constructs a valid optimal
  schedule and generalises better, at O(N log σ). Backtracking schedules all task
  orders and explodes. Using only the single top frequency fails when several task
  types tie for maximum; the tail must include `tiedMax`.

```kotlin
fun leastInterval(tasks: CharArray, n: Int): Int {
    if (tasks.isEmpty()) return 0
    val freq = IntArray(26); for (task in tasks) freq[task - 'A']++
    val maxFreq = freq.maxOrNull()!!; val tiedMax = freq.count { it == maxFreq }
    val skeleton = (maxFreq - 1L) * (n + 1L) + tiedMax
    return Math.toIntExact(maxOf(skeleton, tasks.size.toLong()))
}
```

- **Skeleton state dry run:** the [formula and heap tables above](#task-scheduler)
  use `tasks=[A,A,A,B,B,B]`, `n=2`: `maxFreq=3`, `tiedMax=2`, so return **8**.
  For `n=0`, return **6** instead. ✓
- **Complexity:** **O(N)** / **O(1)**. **Why:** the most-frequent task binds the
  schedule; the `max` picks cooldown-bound vs task-bound.
- **Correctness proof idea:** The `maxFreq` copies create `maxFreq-1` mandatory
  separations, each needing at least `n` intervening slots; `tiedMax` tied maxima occupy
  the final positions, proving the skeleton lower bound. Other tasks fill its holes;
  if they overflow it, a no-idle schedule of length `tasks.size` is possible.
- **Variants:** *Rearrange String k Distance Apart* (358) asks for an actual spaced
  string, not just its length; *Reorganize String* (767) needs only unequal
  neighbours, so hold the previous character out of the heap; *Distant Barcodes*
  (1054) applies the repeated-label arrangement idea to barcodes rather than letters.

### 🧩 Worked: 6. Partition Labels (763) ⭐

🔗 **[LeetCode 763 · Partition Labels](https://leetcode.com/problems/partition-labels/)** — *Medium · "Extend to the last occurrence" — a reusable sweep idiom.*

> 🌍 **Real-world framing:** Pack an ordered row into the most boxes without splitting any label across boxes.

- **Restate:** Split a string into the maximum number of parts such that each letter
  appears in at most one part; return the part sizes.
- **Expected result / sample I/O:** `"abaccd"` → **`[3,2,1]`**; the longer standard
  example in the dry run yields `[9,7,8]`.
- **Constraint clues & legality:** A cut after `i` is legal only if every character
  seen in the current part has its last occurrence at or before `i`. Lowercase
  alphabet size makes last-position storage O(1). Closing at the first legal index
  maximises the number of remaining parts. Target: **O(n)**.
- **The trigger:** "each character in exactly one part", "as many parts as possible".
- **Brute force:** for each cut, check no letter spans it → **O(n²)**.
- **Key insight:** Precompute each letter's **last index**; a part can close only when
  the scan index reaches the max last-index of all letters seen so far.
- **Alternatives:** Expanding/merging character intervals also succeeds but is the
  same invariant in heavier form. Testing every possible cut is O(n²). Cutting at a
  character's own last occurrence without tracking the maximum for the whole
  current part fails when an earlier character extends farther.

```kotlin
fun partitionLabels(text: String): List<Int> {
    val last = IntArray(26); for (i in text.indices) last[text[i]-'a'] = i
    val partitionSizes = mutableListOf<Int>(); var start = 0; var partitionEnd = 0
    for (i in text.indices) {
        partitionEnd = maxOf(partitionEnd, last[text[i]-'a'])
        if (i == partitionEnd) { partitionSizes.add(partitionEnd - start + 1); start = i + 1 }
    }
    return partitionSizes
}
```

**Dry run** — `text = "abaccd"`. Last occurrence of each letter:
`a→2, b→1, c→4, d→5`.

| `i`, `text[i]`, `last[text[i]-'a']` | `partitionEnd` before → after | Decision and why safe | `partitionSizes`, `start` after |
|---|---|---|---|
| `0`, `a`, `2` | `0 → 2` | defer; another `a` remains | `[]`, `0` |
| `1`, `b`, `1` | `2 → 2` | defer; finishing `b` does not finish `a` | `[]`, `0` |
| `2`, `a`, `2` | `2 → 2` | close `"aba"`: `2-0+1 = 3`; all its letters end here | `[3]`, `3` |
| `3`, `c`, `4` | `2 → 4` | defer; another `c` remains | `[3]`, `3` |
| `4`, `c`, `4` | `4 → 4` | close `"cc"`: `4-3+1 = 2`; no `c` remains | `[3,2]`, `5` |
| `5`, `d`, `5` | `4 → 5` | close `"d"`: `5-5+1 = 1`; no `d` remains | `[3,2,1]`, `6` |

Return **`[3, 2, 1]`**; every letter lives in exactly one part. ✓

> Running the same walk on the canonical longer input
> `"ababcbacadefegdehijhklij"` yields `[9, 7, 8]`.

- **Complexity:** **O(n)** / **O(1)** (26 letters). **Why:** a part is minimal-closable
  exactly at `i == partitionEnd`, greedily maximising the number of parts.
- **Correctness proof idea:** Before `partitionEnd`, at least one character already in
  the part appears later, so an earlier cut is illegal. At `i == partitionEnd`, every seen
  character ends inside the part, so the cut is legal. Taking this earliest legal
  cut leaves the longest possible suffix and therefore cannot reduce the number of
  future parts.
- **Variants:** *Merge Intervals* (56) extends endpoints to combine overlapping
  intervals rather than character spans; interval-union problems similarly preserve
  coverage instead of maximising the number of separate parts.

<a id="the-rest--trigger--insight-table"></a>

### The rest — drill these

Use a sort key only when reordering is legal. Some cards instead need an
original-order scan, a forced choice, or a DP invariant — not an invented exchange.
Task Scheduler (621) is [worked above](#-worked-5-task-scheduler-621-).

#### [860 · Lemonade Change](https://leetcode.com/problems/lemonade-change/) ⭐ — Easy

- **What it asks.** Given customers paying with $5, $10, and $20 bills, decide
  whether you can give each customer change in order.
- **Signal.** Small bill denominations; today's change affects tomorrow's options.
- **Approach.** Do not sort customers. When change can use either a $10 bill or
  two $5 bills, prefer the $10. Exchanging two $5s for one $10 in today's payout
  preserves its value while keeping smaller bills: they can replace a $10 later,
  but a $10 cannot make a $5 payment. Track available bill counts.
- **Complexity.** O(n) time.
- **Watch out.** Largest-first is justified for this bill system, not arbitrary coins.

#### [55 · Jump Game](https://leetcode.com/problems/jump-game/) ⭐ — Medium

- **What it asks.** Given maximum jump lengths at each index, decide whether the
  last index is reachable.
- **Signal.** Forward reach lengths; only reachability matters, not the path.
- **Approach.** Keep original order and extend `farthest` from each reachable
  index. Every index up to that boundary is reachable, so discarding shorter
  reaches loses no option. If `i > farthest`, all earlier options fail to bridge
  the gap; stop rather than using an unreachable jump.
  See the [frontier trace](#jump-game-i--ii).
- **Complexity.** O(n) time.

#### [56 · Merge Intervals](https://leetcode.com/problems/merge-intervals/) ⭐ — Medium

- **What it asks.** Given intervals, combine overlapping ones into their union.
- **Signal.** Preserve all covered positions, rather than maximise a kept count.
- **Approach.** Sort by start ascending. Extend the current interval's end when
  the next overlaps it; otherwise emit it and begin another. The ordering makes
  a gap final: no later start can reach backwards to fill it. Merging overlapping
  intervals preserves exactly their coverage, so this is a scan invariant, not
  the earliest-finish exchange used for removals.
- **Complexity.** O(n log n) time.
- **Watch out.** Use the problem's endpoint convention to decide overlap.

#### [452 · Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) ⭐ — Medium

- **What it asks.** Given balloon intervals, find the fewest arrow positions
  that hit every interval.
- **Signal.** One point may cover many closed intervals.
- **Approach.** Sort by end ascending and place `arrow` at the earliest end.
  Any solution must hit that first balloon. Move its hitting arrow to this end:
  every other balloon it hit starts no later than the old arrow and ends no
  earlier than this first balloon, so remains hit. Repeat after `start > arrow`.
  See [related interval sweeps](#related-interval-sweeps--different-objectives-and-tie-rules).
- **Complexity.** O(n log n) time.
- **Watch out.** Equality still shares the arrow.

#### [253 · Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🔒 ⭐ — Medium

- **What it asks.** Given meeting intervals, find the minimum number of rooms
  needed to hold them all.
- **Signal.** Maximum simultaneous occupancy, not a subset to keep.
- **Approach.** Sort starts and ends ascending; release ended meetings before
  counting each new start. A free room is interchangeable with any other, so
  reusing it cannot hurt future assignments. If all rooms are occupied, another
  is unavoidable. The largest running count is therefore both necessary and
  achievable.
- **Complexity.** O(n log n) time.
- **Watch out.** For the chapter's `[start,end)` convention, process equal ends first.

#### [135 · Candy](https://leetcode.com/problems/candy/) ⭐ — Hard

- **What it asks.** Given children's ratings, minimise candies while giving each
  child at least one and more than any strictly lower-rated neighbour.
- **Signal.** Constraints come from both adjacent directions.
- **Approach.** Do not sort: neighbours matter. Sweep left-to-right to satisfy
  left-neighbour increases, then right-to-left to satisfy right-neighbour
  increases. At each position keep the larger requirement. Neither lower bound
  can be reduced without breaking a neighbour rule, and their maximum satisfies
  both, so no extra candy is useful. See the [two-pass example](#candy-135--two-passes).
- **Complexity.** O(n) time.

#### [406 · Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) ⭐ — Medium

- **What it asks.** Reconstruct a queue where each person's `k` records how many
  taller-or-equal people must precede them.
- **Signal.** A position depends on larger items but ignores smaller ones.
- **Approach.** Sort height descending, then `k` ascending. Insert each person
  at index `k`: all placed people count towards that requirement. Later shorter
  insertions cannot change earlier taller-or-equal counts. Equal heights need
  increasing `k` because equals do count each other; swapping that order can
  require a position that does not yet exist.
- **Complexity.** O(n²) time from list insertion.

#### [402 · Remove K Digits](https://leetcode.com/problems/remove-k-digits/) ⭐ — Medium

- **What it asks.** Given a number's digits and `k` removals, make the smallest
  remaining number.
- **Signal.** Earlier digits dominate later digits; remaining order must stay.
- **Approach.** Do not sort. Maintain an increasing stack; while removals remain,
  exchange keeping a larger earlier digit for keeping the smaller incoming one
  by popping that larger digit. This improves the first differing position,
  regardless of the suffix. If removals remain after the scan, trim the end:
  there is no smaller successor to bring forward.
- **Complexity.** O(n) time; each digit is pushed and popped at most once.
- **Watch out.** Remove leading zeroes and represent an empty result as `"0"`.

#### [767 · Reorganize String](https://leetcode.com/problems/reorganize-string/) ⭐ — Medium

- **What it asks.** Rearrange a string so equal characters are not adjacent.
- **Signal.** Frequent characters need enough other characters as separators.
- **Approach.** Prioritise remaining counts descending with a max-heap, not a
  one-time sort. Take the most frequent character other than the one just used;
  hold that previous character out of the heap for one turn. Serving the largest
  eligible count preserves the separators it still needs instead of spending
  them while that count grows harder to place. No other eligible character is
  safer: a smaller remaining count can wait a turn, while delaying the current
  max is the only move that can leave it above `(n+1)/2` of what remains — the
  infeasibility bound.

  The related pair-at-a-time version places two distinct most-frequent characters.
- **Complexity.** O(n log 26) time for the chapter's alphabet.
- **Watch out.** If the largest count exceeds `⌈n/2⌉`, there are too few separators.

#### [846 · Hand of Straights](https://leetcode.com/problems/hand-of-straights/) — Medium

- **What it asks.** Decide whether cards can be rearranged into groups of the
  requested size containing consecutive values.
- **Signal.** The smallest remaining value forces the beginning of a group.
- **Approach.** Keep card values ascending in a `TreeMap`. The smallest card
  cannot appear inside a group: that would require a smaller unused card.
  Its consecutive successors are therefore forced. Consume one copy of each;
  a missing successor proves impossibility. Repeating cannot discard an
  alternative grouping because every solution must satisfy this same first group.
- **Complexity.** O(n log n) time.

#### [881 · Boats to Save People](https://leetcode.com/problems/boats-to-save-people/) ⭐ — Medium

- **What it asks.** Minimise boats carrying at most two people each under a
  weight limit.
- **Signal.** One heavy person constrains the only possible companion.
- **Approach.** Sort weights ascending; consider heaviest and lightest. If they
  do not fit, the heaviest must go alone. Otherwise pair them. In any alternative
  pairing, exchange their partners: if both had partners, the two displaced
  people still fit because replacing the heaviest with either cannot increase
  that boat's load. Single-person boats make the exchange no harder.
- **Complexity.** O(n log n) time.

#### [1029 · Two City Scheduling](https://leetcode.com/problems/two-city-scheduling/) — Medium

- **What it asks.** Given travel costs to cities A and B, minimise total cost
  while sending `n` people to each.
- **Signal.** A fixed quota makes relative cost more important than either price.
- **Approach.** Sort by `costA - costB` ascending; send the first `n` to A.
  Think of everyone initially going to B: each move to A changes total cost by
  that difference. If an A traveller has a larger difference than a B traveller,
  swapping their cities preserves quotas and cannot increase cost.
- **Complexity.** O(n log n) time.

#### [122 · Best Time to Buy and Sell Stock II](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/) ⭐ — Medium

- **What it asks.** Given daily stock prices, maximise profit with unlimited
  transactions.
- **Signal.** No transaction-count limit couples separate profitable rises.
- **Approach.** Keep day order; sum positive adjacent price differences. A gain
  across a rising run equals the sum of its daily gains, so exchanging a long
  hold for those shorter trades loses nothing. Holding through a fall only
  reduces profit; skipping that fall improves or preserves the result.
  This is also the unlimited-transaction DP case.
- **Complexity.** O(n) time.
- **Watch out.** Fees, cooldowns, or transaction limits change the argument.

#### [53 · Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) ⭐ — Medium

- **What it asks.** Given an array, find the largest sum of a contiguous subarray.
- **Signal.** A negative prefix can only reduce any continuation's sum.
- **Approach.** Do not sort. **Kadane's algorithm** keeps the best sum `cur`
  ending here. For the next value `x`, either start at `x` or extend the previous
  subarray: `cur = max(x, cur + x)`. Those exhaust the possibilities; removing a
  negative prefix cannot hurt. Track the largest `cur` over all endings.
  See [the derivation](04-arrays-and-strings.md#kadanes-algorithm).
- **Complexity.** O(n) time.
- **Watch out.** Initialise from an element, not zero, for all-negative input.

#### [376 · Wiggle Subsequence](https://leetcode.com/problems/wiggle-subsequence/) — Medium

- **What it asks.** Find the longest subsequence whose successive changes
  alternate up and down.
- **Signal.** Direction changes matter more than the size of each change.
- **Approach.** Keep original order; count direction flips, ignoring equal
  neighbours. Within a rising run, replace the chosen endpoint with a higher
  one: this preserves the rise and makes a later fall no harder. Within a falling
  run, keep the lower endpoint for the symmetric reason. These exchanges
  preserve length until a direction flip lets you add another element.
- **Complexity.** O(n) time.

#### [1167 · Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) 🔒 — Medium

- **What it asks.** Connect sticks with minimum total cost when joining two
  costs their combined length.
- **Signal.** A merged length is charged again in later merges.
- **Approach.** Use a min-heap ordered by length, repeatedly merging the two
  smallest. The [Huffman exchange](#huffman-coding--merge-the-two-smallest-exchange-proof)
  applies: in an optimal merge tree, the smallest lengths can be swapped to
  deepest sibling positions without increasing cost. Merge them first, replace
  them by their sum, and solve the same smaller problem.
- **Complexity.** O(n log n) time.

#### [502 · IPO](https://leetcode.com/problems/ipo/) — Hard

- **What it asks.** Given project profits and required capital, maximise capital
  using the allowed number of projects.
- **Signal.** Available choices change as completed projects unlock more capital.
- **Approach.** Sort by required capital ascending; add newly affordable profits
  to a max-heap. Among affordable projects, choose the largest profit. Exchanging
  a lower-profit first choice for this one leaves at least as much capital, so
  cannot block a project that was affordable next. Repeat after admitting newly
  unlocked projects; sorting by capital alone does not select the best profit.
- **Complexity.** O(n log n) time.

#### [1653 · Minimum Deletions to Make String Balanced](https://leetcode.com/problems/minimum-deletions-to-make-string-balanced/) — Medium

- **What it asks.** Given a string of `a` and `b`, minimise deletions so every
  remaining `a` precedes every remaining `b`.
- **Signal.** A new `a` conflicts with all earlier retained `b`s.
- **Approach.** Do not sort. Track `bCount` and the best `deletions` for the prefix.
  At an `a`, either delete it (`deletions + 1`) or keep it and delete all earlier
  `b`s (`bCount`). Take the minimum: these are the only two possibilities.
  This is a one-state DP proof, not a largest-first exchange.
- **Complexity.** O(n) time.

#### [870 · Advantage Shuffle](https://leetcode.com/problems/advantage-shuffle/) — Medium

- **What it asks.** Rearrange A to maximise the number of positions with
  `A[i] > B[i]`.
- **Signal.** Win as many threshold matches as possible; the winning margin is irrelevant.
- **Approach.** Sort A ascending and process B ascending, retaining B's original
  positions. Give each B the smallest remaining A that beats it. Exchanging a
  larger winning A for this smaller winner preserves the win and saves the
  stronger value for later. If none can beat this B, none beats a later, larger B;
  sacrifice a smallest remaining A.
- **Complexity.** O(n log n) time.

**⭐ Must-do core:** 455, 435, 45, 134, 621, 763; drills 860, 55, 56, 452,
253, 135, 406, 402, 767, 881, 122, 53.

💡 Many cards begin **"sort by the right key, then one pass"** — revisit the
[sort-key table](#sorting-the-greedy-enabler); the proof explains why the key works.

And note *Maximum Subarray* (53) and *Best Time to Buy/Sell II* (122) sit on the
**greedy/DP boundary** — Kadane is a one-state DP you can read as greedy; if you
can't prove the greedy, the DP framing in
[17 · Dynamic Programming](17-dynamic-programming.md) always backs you up.

> 📖 **Go deeper:** [NeetCode practice](https://neetcode.io/practice) · [CSES problems](https://cses.fi/problemset/)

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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 45 | [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | [AlgoMonster #45](https://algo.monster/liteproblems/45) | Medium | ⭐ 🧩 Worked — implicit BFS-layer frontier greedy for minimum jumps |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | [AlgoMonster #53](https://algo.monster/liteproblems/53) | Medium | ⭐ Drill — Kadane reset-negative-prefix pass on the greedy/DP boundary |
| 55 | [Jump Game](https://leetcode.com/problems/jump-game/) | [AlgoMonster #55](https://algo.monster/liteproblems/55) | Medium | ⭐ Drill & section example — monotone farthest-reachable frontier |
| 56 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) | [AlgoMonster #56](https://algo.monster/liteproblems/56) | Medium | ⭐ Drill — sort intervals by start time and merge overlapping spans |
| 122 | [Best Time to Buy and Sell Stock II](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/) | [AlgoMonster #122](https://algo.monster/liteproblems/122) | Medium | ⭐ Drill — sum positive adjacent price deltas on the greedy/DP boundary |
| 134 | [Gas Station](https://leetcode.com/problems/gas-station/) | [AlgoMonster #134](https://algo.monster/liteproblems/134) | Medium | ⭐ 🧩 Worked — circular net-surplus invariant and running-tank restart |
| 135 | [Candy](https://leetcode.com/problems/candy/) | [AlgoMonster #135](https://algo.monster/liteproblems/135) | Hard | ⭐ Drill & section example — left-to-right and right-to-left neighbour sweeps |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🔒 | [AlgoMonster #253](https://algo.monster/liteproblems/253) | Medium | ⭐ Drill & sweep example — peak room occupancy via end-time min-heap or two-pointer sweep |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | [AlgoMonster #322](https://algo.monster/liteproblems/322) | Medium | Counterexample — `{1, 3, 4}` for amount `6` disproves largest-coin greedy and motivates DP |
| 358 | [Rearrange String k Distance Apart](https://leetcode.com/problems/rearrange-string-k-distance-apart/) 🔒 | [AlgoMonster #358](https://algo.monster/liteproblems/358) | Hard | Variant of 621 — max-heap plus `k`-step cooldown queue to emit a spaced string |
| 376 | [Wiggle Subsequence](https://leetcode.com/problems/wiggle-subsequence/) | [AlgoMonster #376](https://algo.monster/liteproblems/376) | Medium | Drill — count sign-alternating extrema by extending monotone runs |
| 402 | [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) | [AlgoMonster #402](https://algo.monster/liteproblems/402) | Medium | ⭐ Drill & section example — monotonic-stack digit deletion from left to right |
| 406 | [Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) | [AlgoMonster #406](https://algo.monster/liteproblems/406) | Medium | ⭐ Drill & section example — sort `(height ↓, k ↑)` then insert at index `k` |
| 410 | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) | [AlgoMonster #410](https://algo.monster/liteproblems/410) | Hard | Greedy + binary search example — greedy partition verifier inside binary search on max sum |
| 435 | [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | [AlgoMonster #435](https://algo.monster/liteproblems/435) | Medium | ⭐ 🧩 Worked — earliest-finish exchange argument for minimum interval removals |
| 452 | [Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) | [AlgoMonster #452](https://algo.monster/liteproblems/452) | Medium | ⭐ Drill & sweep example — sort closed balloon intervals by right endpoint to place arrows |
| 455 | [Assign Cookies](https://leetcode.com/problems/assign-cookies/) | [AlgoMonster #455](https://algo.monster/liteproblems/455) | Easy | ⭐ 🧩 Worked — sort both arrays and match smallest sufficient cookie |
| 502 | [IPO](https://leetcode.com/problems/ipo/) | [AlgoMonster #502](https://algo.monster/liteproblems/502) | Hard | Drill & greedy + heap example — sort by required capital, max-heap of affordable profits |
| 621 | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | [AlgoMonster #621](https://algo.monster/liteproblems/621) | Medium | ⭐ 🧩 Worked — max-frequency frame formula and heap-cooldown simulation |
| 763 | [Partition Labels](https://leetcode.com/problems/partition-labels/) | [AlgoMonster #763](https://algo.monster/liteproblems/763) | Medium | ⭐ 🧩 Worked — extend cut boundary to each character's last occurrence |
| 767 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | [AlgoMonster #767](https://algo.monster/liteproblems/767) | Medium | ⭐ Drill — max-heap placement holding back the immediately previous character |
| 846 | [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | [AlgoMonster #846](https://algo.monster/liteproblems/846) | Medium | Drill & section example — smallest remaining card forces each consecutive group |
| 857 | [Minimum Cost to Hire K Workers](https://leetcode.com/problems/minimum-cost-to-hire-k-workers/) | [AlgoMonster #857](https://algo.monster/liteproblems/857) | Hard | Greedy + heap example — sort by wage/quality ratio with a max-heap of `k` smallest qualities |
| 860 | [Lemonade Change](https://leetcode.com/problems/lemonade-change/) | [AlgoMonster #860](https://algo.monster/liteproblems/860) | Easy | ⭐ Drill — spend `$10` before `$5` bills when making change for `$20` |
| 870 | [Advantage Shuffle](https://leetcode.com/problems/advantage-shuffle/) | [AlgoMonster #870](https://algo.monster/liteproblems/870) | Medium | Drill — beat each target with the smallest winning card or sacrifice the smallest loser |
| 875 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | [AlgoMonster #875](https://algo.monster/liteproblems/875) | Medium | Greedy + binary search example — monotone eating-speed check inside binary search |
| 881 | [Boats to Save People](https://leetcode.com/problems/boats-to-save-people/) | [AlgoMonster #881](https://algo.monster/liteproblems/881) | Medium | ⭐ Drill & section example — sort weights and pair heaviest with lightest via two pointers |
| 1011 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | [AlgoMonster #1011](https://algo.monster/liteproblems/1011) | Medium | Greedy + binary search example — ordered day-packing verifier inside capacity binary search |
| 1024 | [Video Stitching](https://leetcode.com/problems/video-stitching/) | [AlgoMonster #1024](https://algo.monster/liteproblems/1024) | Medium | Variant of 45 — greedy interval-coverage extension per jump |
| 1029 | [Two City Scheduling](https://leetcode.com/problems/two-city-scheduling/) | [AlgoMonster #1029](https://algo.monster/liteproblems/1029) | Medium | Drill — sort by `costA − costB` saving to fill equal city quotas |
| 1054 | [Distant Barcodes](https://leetcode.com/problems/distant-barcodes/) | [AlgoMonster #1054](https://algo.monster/liteproblems/1054) | Medium | Variant of 621 / 767 — frequency-ordered placement so adjacent barcodes differ |
| 1167 | [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) 🔒 | [AlgoMonster #1167](https://algo.monster/liteproblems/1167) | Medium | Drill — Huffman min-heap repeatedly merging the two shortest sticks |
| 1306 | [Jump Game III](https://leetcode.com/problems/jump-game-iii/) | [AlgoMonster #1306](https://algo.monster/liteproblems/1306) | Medium | Variant of 45 / 55 — non-contiguous index jumps requiring explicit BFS rather than frontier greedy |
| 1345 | [Jump Game IV](https://leetcode.com/problems/jump-game-iv/) | [AlgoMonster #1345](https://algo.monster/liteproblems/1345) | Hard | Variant of 45 / 55 — value-portal graph requiring BFS layers rather than greedy |
| 1482 | [Minimum Number of Days to Make m Bouquets](https://leetcode.com/problems/minimum-number-of-days-to-make-m-bouquets/) | [AlgoMonster #1482](https://algo.monster/liteproblems/1482) | Medium | Greedy + binary search example — adjacent-bloom counting verifier inside day binary search |
| 1653 | [Minimum Deletions to Make String Balanced](https://leetcode.com/problems/minimum-deletions-to-make-string-balanced/) | [AlgoMonster #1653](https://algo.monster/liteproblems/1653) | Medium | Drill & section example — single-pass state compressing `b`-count vs deletion optimum |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [15 · Recursion & Backtracking](15-recursion-and-backtracking.md) | [README](README.md) | [17 · Dynamic Programming](17-dynamic-programming.md) |

