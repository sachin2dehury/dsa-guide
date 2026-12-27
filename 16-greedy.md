# 16 · Greedy Algorithms

> **Take what looks best now, and never look back.** Greedy programs are short and fast. The hard part is knowing whether they are *right*, because a wrong greedy rule looks exactly as reasonable as a correct one.

Chapter 15 tried every choice and undid it. This chapter is about problems where one choice at each step is provably safe, so nothing needs to be undone. You need sorting and intervals from [chapter 08](08-sorting-and-intervals.md), the priority queue from [chapter 12](12-heaps-and-priority-queues.md), and the idea of trying everything from [chapter 15](15-recursion-and-backtracking.md).

**First reading:** the meeting room, both proof techniques, the counterexamples, greedy against dynamic programming, intervals, both jump games and the gas station, with worked problems 1–4. **Second reading:** the task scheduler, the compact families, matroids, and greedy with a heap or binary search, with worked problems 5 and 6.

**In this chapter:**
[One room, many meetings](#one-room-many-meetings) ·
[When is greedy correct?](#when-is-greedy-correct) ·
[Exchange argument](#proof-technique-1-the-exchange-argument) ·
[Greedy stays ahead](#proof-technique-2-greedy-stays-ahead) ·
[Counterexamples](#-counterexamples-hunt-one-before-you-commit) ·
[Greedy vs dynamic programming (DP)](#greedy-choice-property-optimal-substructure-and-greedy-vs-dp) ·
[Sorting as the enabler](#sorting-the-greedy-enabler) ·
[Interval scheduling](#interval-scheduling-and-non-overlapping-intervals) ·
[Jump game](#jump-game-i--ii) · [Gas station](#gas-station) ·
[Task scheduler](#task-scheduler) · [More greedy families](#more-greedy-families-compact) ·
[Heap / binary-search combos](#greedy--heap-and-greedy--binary-search-combos) ·
[Matroids](#greedy-and-the-matroid-cut-property-intuition) ·
[Decode the question](#question-decoding-card) ·
[The interview script](#the-interview-script-for-greedy) ·
[Check yourself](#check-yourself) ·
[Problem set](#-problem-set--greedy) · [References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## One room, many meetings

You manage one meeting room. Several people want it for fixed times, and you want to say yes to **as many meetings as possible**. A meeting may start at the moment another ends.

**The slow way** is to try every set of meetings and keep the largest one without a clash. With 5 meetings that is 32 sets. With 40 it is about a trillion.

So you would like a simple rule: look at the meetings in some order, and accept each one that does not clash with those already accepted. Which order?

**Rule 1: whoever starts first.** It sounds fair. Try it on three requests:

```text
hour   9   10   11   12   13   14   15   16   17
A      |=======================================|     9–17
B          |====|                                    10–11
C                    |====|                          12–13
```

A starts first, takes the whole day, and B and C are refused. One meeting instead of two.

**Rule 2: the shortest first.** That would have handled A. Now try this:

```text
hour   9   10   11   12   13   14   15
A      |==============|                       9–12
B                |=========|                  11–13
C                     |==============|        12–15
```

B is the shortest, and it clashes with both others. Again one instead of two.

Each rule sounded right and needed only three meetings to fail. What went wrong is the same both times: the accepted meeting *used up time that others needed*. When we go through the day from left to right, what matters about a meeting is neither its start nor its length. It is **when the room becomes free again**.

**Rule 3: whoever finishes first.** In the first picture that accepts B (ends 11), then C (starts 12), and refuses A. In the second it accepts A (ends 12), refuses B (starts 11), and accepts C. Both give two.

Two examples are not a proof; rules 1 and 2 also have examples on which they work. Here is the reason. Take any best plan, and look at its first meeting. Replace it by the meeting that finishes first of all. The new one ends no later, so it cannot clash with the rest of the plan, and the plan still has the same number of meetings. So there is always a best plan that begins with *our* choice. After it, the remaining time is a smaller problem of the same kind, and the argument repeats.

A method that commits to the choice that looks best now and never takes it back is a **greedy algorithm**. This page already contains everything important about them: a tempting rule, a small input that breaks it, a rule that survives, and a reason why. The rest of the chapter makes each part into something you can do on a new problem.

---

## When is greedy correct?

In the meeting room, the choice was safe because *some* best plan contained it. That is the whole requirement:

> A greedy choice is correct if, at every step, at least one best solution for the remaining problem contains that choice.

"At least one" matters. There may be other best solutions without it, and we do not care.

Textbooks split the requirement in two, and you will meet the names:

1. **Greedy-choice property.** The choice that looks best now belongs to some best complete solution.
2. **Optimal substructure.** After that choice, what remains is a smaller problem of the same kind, and solving *it* in the best way completes a best solution.

The second is usually easy to see. The first needs a proof, and there are two standard ways to give one. Both are short enough to say aloud in an interview.

```mermaid
flowchart TD
    A["Candidate greedy rule"] --> B{"Can I PROVE the greedy choice is safe?"}
    B -->|"Exchange argument"| C["Transform any optimal -> greedy without loss"]
    B -->|"Greedy stays ahead"| D["Induct: greedy prefix >= any prefix"]
    B -->|"Found a counterexample"| E["This rule is wrong -> another rule, DP or search"]
    B -->|"No proof yet, no counterexample"| H["Unknown: keep looking, or use DP to be safe"]
    C --> F["Greedy is correct"]
    D --> F
```

> 🏭 **Where this is actually used.** Zip files and JPEG images use Huffman codes, built by a greedy rule with a proof. Many real schedulers are greedy *without* a proof: they accept a good answer now instead of the best answer too late. That is a respectable choice, as long as you know that you made it.

> 📖 **Go deeper:** [Greedy algorithms](https://en.wikipedia.org/wiki/Greedy_algorithm) · [Arguing correctness](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min)

---

## Proof technique 1: the exchange argument

The argument in the meeting room has a name. Take any best solution. Exchange one of its choices for the greedy choice, and show that the result is still allowed and no worse. Repeat until the best solution *is* the greedy one. Since no exchange made it worse, the greedy solution is a best one.

Here it is once more with all the details, because the details are what an interviewer asks about. The textbook name of the problem is **activity selection**: given activities with start and finish times, choose the largest number that do not overlap. The rule is to pick, again and again, the activity with the **earliest finish** among those that fit.

### 🧠 Why it works

**Claim.** This rule selects a largest possible set.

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

Check it on the second picture above. A best plan is {A, C}; greedy picks A first; nothing to exchange. Now add a meeting D from 9 to 11. Greedy starts with D. In the plan {A, C}, exchange A for D: D ends at 11, C starts at 12, still fine, still two meetings.

Why does the same proof *fail* for "shortest first"? Exchange A for the shortest meeting B, 11–13, and it runs into C, which starts at 12. The exchange breaks the plan. When you try to prove a rule and the exchange does not go through, the place where it breaks usually shows you the counterexample.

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

**When to reach for it:** when the algorithm sorts and then picks. The question to ask is: "if a best solution did *not* take my choice, what would I take out to put mine in, and does anything break?"

> 📖 **Go deeper:** [Activity selection](https://en.wikipedia.org/wiki/Activity_selection_problem)

---

## Proof technique 2: greedy stays ahead

The second technique does not change any solution. It compares greedy with a rival, step by step, and shows that greedy is never behind. If a runner is level or in front at every kilometre mark, including the last, nobody can have beaten him.

What "ahead" means depends on the problem: finished earlier, reached further, spent less. Choosing that measure is the real work. For activity selection, it is the finish time after `i` activities.

- **Setup:** Let greedy pick activities `g₁, g₂, …` (by earliest finish) and let `o₁, o₂, …` be any valid selection (both sorted by finish time).
- **Claim (the invariant, true after every step):** For every `i`, `finish(gᵢ) ≤ finish(oᵢ)`.

**Proof by induction on `i`.**

- **Base `i = 1`:** greedy picks the globally earliest finish, so
  `finish(g₁) ≤ finish(o₁)`.
- **Step:** assume `finish(gᵢ) ≤ finish(oᵢ)`. Activity `o_{i+1}` starts **after**
  `finish(oᵢ) ≥ finish(gᵢ)`, so `o_{i+1}` is compatible with greedy's first `i`
  picks — it was *available* to greedy at step `i+1`. Greedy chose the compatible
  activity with the **earliest finish**, so `finish(g_{i+1}) ≤ finish(o_{i+1})`. ∎

**So greedy has at least as many.** Suppose the rival had one more activity than greedy, number `k + 1`. It starts after the rival's `k`-th activity, which ended no earlier than greedy's `k`-th. So it was still available to greedy, and greedy would not have stopped. Contradiction. ∎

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
| Classic | activity selection, [Huffman codes](#huffman-coding--merge-the-two-smallest-exchange-proof), the cheapest network that connects all points ([chapter 14](14-graphs-advanced.md#mst--the-cut-and-cycle-properties)) | activity selection, [Jump Game](#jump-game-i--ii), shortest paths with Dijkstra ([chapter 14](14-graphs-advanced.md#dijkstras-algorithm)) |

Both prove the same rule correct. Use the one that is easier to say aloud.

> 📖 **Go deeper:** [Activity selection](https://en.wikipedia.org/wiki/Activity_selection_problem) · [Dijkstra's proof](14-graphs-advanced.md#dijkstras-algorithm)

---

## ⚠ Counterexamples: hunt one *before* you commit

A proof takes minutes. A counterexample, if there is one, is often found in thirty seconds. So before you code a greedy rule, try to break it. Use small inputs, three or four items, and look for a case where the attractive choice *gets in the way* of the others. Here are two famous ones.

### Counterexample 1 — coin change with `{1, 3, 4}`, amount 6

**The task:** pay an exact amount with as few coins as possible, using each kind of coin as often as you like.

**The tempting rule:** always take the largest coin that still fits. Most people do this at the shop.

| Step | Remaining | Take | Coins used |
|------|-----------|------|-----------|
| 1 | 6 | 4 | `[4]` |
| 2 | 2 | 1 | `[4,1]` |
| 3 | 1 | 1 | `[4,1,1]` |

Three coins. But 3 + 3 = 6 needs only two. Taking the 4 left a remainder of 2, which is awkward to pay, and greedy cannot go back.

So the largest coin is not a safe choice, and we have no other rule with a proof. We have to compare. The last coin was a 1, a 3 or a 4. Whichever it was, the rest had to be paid in the best way. So the best answer for 6 is one more than the smallest of the answers for 5, 3 and 2. This is dynamic programming, the subject of the next chapter; here is the code to compare with:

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

**But it works at the shop!** With coins of 1, 5, 10 and 25, largest-first is right. Here is why. A best solution never has five 1s (use a 5), nor two 5s (use a 10), nor three 10s (use 25 + 5), nor two 10s with a 5 (use a 25). So without a 25 it can reach at most 10 + 10 + 4 = 24. Any amount of 25 or more must therefore contain a 25, and the same reasoning works for 10 and for 5. Sets of coins for which largest-first is always right are called **canonical**. Our `{1, 3, 4}` is not one of them.

How do you check a coin set? Compare greedy with the DP above for every amount below the sum of the two largest coins. It is known (Kozen and Zaks, 1994) that if a counterexample exists, one exists in that range, provided there are at least three kinds of coins, the smallest is 1, and every kind is available without limit.

> 📖 **Go deeper:** [Coin-change and knapsack models](17-dynamic-programming.md#family-2--the-knapsack-family)

### Counterexample 2 — 0/1 knapsack by value-density

**The task:** choose items for a bag that can carry 50 kg, so that their total value is as large as possible. "0/1" means that each item is either taken whole or left.

| Item | Value | Weight | Value per kg |
|------|-------|--------|-------|
| A | 60 | 10 | 6.0 |
| B | 100 | 20 | 5.0 |
| C | 120 | 30 | 4.0 |

**The tempting rule:** take the item with the best value per kilogram first. It takes A and then B: 30 kg, value 160. C no longer fits, and 20 kg of space stay empty. The best choice is B and C: exactly 50 kg, value **220**.

The rule was beaten by the *empty space* that no whole item could fill. Allow items to be divided, and the rule becomes correct. If the items are sacks of rice, nuts and coffee and you may take part of a sack (**fractional knapsack**), take A, B, and 20 of the 30 kg of C: 60 + 100 + 120 · 20/30 = **240**.

The exchange argument now goes through. If a best bag contains a kilogram of something less dense while a kilogram of something denser is left behind, swap them, and the value does not fall. In the 0/1 version you cannot swap a single kilogram, and the proof breaks at exactly that point.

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

So the same rule is right for one problem and wrong for its neighbour. Remember the habit, not the verdict.

> 📖 **Go deeper:** [The knapsack family](17-dynamic-programming.md#family-2--the-knapsack-family)

### Let the computer hunt

When you practise, you need not search by hand. Write the slow, certain method for tiny inputs, run both on random cases, and stop at the first difference. Contest programmers call this **stress testing**, and it is just as useful for real code.

```kotlin
import kotlin.random.Random

typealias Meeting = Pair<Int, Int>                       // start to end

fun clash(a: Meeting, b: Meeting) = a.first < b.second && b.first < a.second

fun greedyCount(meetings: List<Meeting>, order: Comparator<Meeting>): Int {
    val accepted = mutableListOf<Meeting>()
    for (meeting in meetings.sortedWith(order)) {
        if (accepted.none { clash(it, meeting) }) accepted.add(meeting)
    }
    return accepted.size
}

fun bestCount(meetings: List<Meeting>): Int =            // slow but certain: every subset
    (0 until (1 shl meetings.size)).maxOf { mask ->
        val chosen = meetings.filterIndexed { i, _ -> mask shr i and 1 == 1 }
        val valid = chosen.indices.all { i -> (0 until i).none { j -> clash(chosen[i], chosen[j]) } }
        if (valid) chosen.size else 0
    }

fun findCounterexample(order: Comparator<Meeting>): List<Meeting>? {
    val random = Random(1)
    repeat(20_000) {
        val meetings = List(random.nextInt(1, 5)) {
            val start = random.nextInt(0, 8)
            Meeting(start, start + random.nextInt(1, 6))
        }
        if (greedyCount(meetings, order) < bestCount(meetings)) return meetings
    }
    return null
}
```

(`bestCount` lists the subsets with numbers used as rows of bits, as in chapter 15: `1 shl n` is 2ⁿ, and `mask shr i and 1 == 1` asks whether meeting `i` is in the set. [Chapter 18](18-bit-manipulation.md) explains it; here it is enough to know that it goes through all subsets.)

`findCounterexample(compareBy { it.first })` and `findCounterexample(compareBy { it.second - it.first })` each return a small list at once. `findCounterexample(compareBy { it.second })` returns `null`. That is not a proof, but after 20,000 cases it is a good reason to go and look for one.

One warning: random tiny cases can miss a counterexample that needs more items. The rule "accept the meeting that clashes with the fewest others" passes this test, and it is wrong; its known counterexample has 11 meetings. [Question 3](#check-yourself) at the end of the chapter shows it.

---

## Greedy-choice property, optimal substructure, and greedy vs DP

The coin problem had optimal substructure: after the last coin, the rest had to be paid in the best way. What it lacked was the greedy-choice property. That is the line between this chapter and the next:

- **Greedy** knows which choice is safe. It takes it and solves one smaller problem.
- **Dynamic programming (DP)** does not know. It solves the smaller problem behind *every* choice and compares.

DP therefore works wherever greedy works, but it does more. If you are unsure, DP is the safe answer. If you can prove the choice, greedy is faster and shorter.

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
| Fails when | the order is mistaken for a solution | a local choice can be *regretted* later | state is incomplete or recurrence omits a choice |
| Example | merge intervals sorts by start, then merges | activity selection, Huffman, Dijkstra (non-negative weights) | 0/1 knapsack, edit distance, minimum coin change |

**How to decide.** Ask: *could taking the attractive choice now ever leave me worse off at the end?* If you can prove that it cannot, use greedy. If you find a case where it does, or you are not sure, use DP. A sentence that points to DP is "it depends on what else fits", as with the knapsack: whether a heavy, valuable item is worth its weight can only be known by comparing both worlds.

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

Note the box about sorting. The correct rule for meetings and the wrong rule for the knapsack both begin with a sort. Sorting only brings the candidate to the front. Whether it is safe to take is a separate question.

> 📖 **Go deeper:** [DP's diagnostic questions](17-dynamic-programming.md#two-diagnostic-questions)

---

## Sorting: the greedy enabler

Sorting puts the next candidate in front of you, so that a single pass over the data is enough. In the meeting room, the whole difficulty was choosing the key: start, length or finish.

Do not guess the key. Get it from the exchange argument: *in which order can I swap my choice in without breaking the rest?* The table lists the usual answers. On a first reading, look at the first five rows and come back for the others as you meet the problems.

**Sort-key → problem-family table:**

| Sort by… | Problem family | Why that key |
|----------|----------------|--------------|
| **finish/end time** ↑ | activity selection, non-overlapping intervals | earliest finish leaves the most room for later intervals |
| **right endpoint** ↑ | minimum arrows for closed balloon intervals | place an arrow at the earliest ending balloon; it also hits every currently overlapping balloon |
| **start time** ↑ | merge intervals, meeting rooms (with a heap of end times) | process intervals in the order they open |
| **value/weight ratio** ↓ | fractional knapsack | replacing equal weight with denser value never hurts |
| **profit** ↓ | unit-time job sequencing with deadlines | place valuable jobs in their latest free legal slot, leaving earlier slots for tighter deadlines |
| **(height ↓, k ↑)** | queue reconstruction by height (406) | insert at index `k`; later shorter people cannot change taller-or-equal counts |
| **frequency** ↓ | task scheduler | most frequent tasks determine the spacing lower bound |
| **frequency** ↑ (via min-heap) | Huffman coding | repeatedly merge the two least frequent nodes |
| **which order joins better**, `a+b` against `b+a` | arrange numbers to form the largest number (179) | compare the two joined strings directly: `"9"` before `"34"`, because `934 > 349` |
| **weight** ↑ | boats to save people | two pointers expose the lightest possible partner for the heaviest person |

⚠️ **Kotlin sorting notes.** Count O(n log n) for a sort, and O(n) extra memory for `sortedBy` (a new list) and for sorting an `Array<T>` of objects. Sorting objects is **stable**: items with equal keys keep their order. `compareBy` builds a comparator from a key, `compareByDescending` reverses it, and `thenBy` breaks ties. Never write a comparator as `first - second`: the subtraction can overflow. Use `first.compareTo(second)`.

```kotlin
// Multi-key sort: primary height DESC, secondary k ASC (queue reconstruction).
fun sortPeopleForQueue(people: Array<IntArray>): Array<IntArray> {
    people.sortWith(compareByDescending<IntArray> { it[0] }.thenBy { it[1] })
    return people
}
```

> 📖 **Go deeper:** [Kotlin multi-key sorting](08-sorting-and-intervals.md#idiomatic-kotlin-multi-key-sorting) · [Kotlin collections](https://kotlinlang.org/docs/collections-overview.html)

---

## Interval scheduling and non-overlapping intervals

The meeting-room rule, turned around, answers a popular interview question: *given a list of intervals, what is the smallest number you must remove so that the rest do not overlap?* Removing few is the same as keeping many. So keep as many as possible with the earliest finish, and subtract from the total.

The scan needs one variable:

> **`lastEnd` is the finish time of the last interval we kept.** Everything kept so far is over by then, so a new interval fits exactly when `start >= lastEnd`.

Because the list is sorted by end, the next one that fits is also the one that finishes first among all that fit. That is the greedy choice whose safety we [have proved](#proof-technique-1-the-exchange-argument).

Here `[1,2]` and `[2,3]` only touch, which the problem allows, so the test is `>=`. In other interval problems touching counts as overlapping, and the test is `>`. Always read that sentence of the question twice; the table further down shows how much it matters.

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
- **🐛 Bugs & edge cases** — sorting by **start** and keeping the first that fits; copying `>=` into a problem in which touching counts as overlapping; empty input.
- **🎤 How interviewers probe it** — *"Prove earliest-finish is optimal"* (exchange
  argument); *"What if you sort by start?"* (it can be made to work: whenever two overlap, keep the one with the smaller end); *"Minimum
  meeting rooms?"* → different problem (sweep-line / heap of end times, LeetCode 253);
  *"Minimum arrows to burst balloons?"* (452 — keep by end, count groups).

### Related interval sweeps — different objectives and tie rules

The same picture of intervals carries several different questions. The first two choose; the last two count.

| Problem | Question | What happens when one ends exactly where another starts |
|---|---|---|
| Non-overlap removals (435) | keep as many as possible | allowed: keep when `start >= lastEnd` |
| Balloons (452) | fewest points that touch every interval | one arrow at that point hits both: new arrow only when `start > arrow` |
| Meeting Rooms II (253) | how many rooms are needed at the busiest moment | the room is free again: handle the end before the start |
| Railway platforms | the same with trains | often stated the other way: the platform is still occupied, so handle the arrival first. Check the statement |

**Balloons.** Each balloon covers a stretch of a wall, and an arrow shot at position `x` bursts every balloon that covers `x`. Look at the balloon that ends first. Some arrow must hit it. Moving that arrow to the balloon's right end loses nothing, because every other balloon it hit ends later and still covers that point. So shoot at the earliest end, skip everything it bursts, and repeat.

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

**Rooms.** For the number of rooms it does not matter *which* meeting ends, only how many are running. So sort all starts and all ends separately, walk through the starts, and before each one release every room whose meeting has ended:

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

For meetings 9–12, 10–11 and 11–13, the starts are 9, 10, 11 and the ends 11, 12, 13. At 9: one room. At 10: two. At 11 the meeting that ends at 11 frees a room first, so still two. The answer is 2.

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

> 🏭 **Where this is actually used.** Counting how many calls, streams or database connections were open at the busiest moment is Meeting Rooms II on a log file.

> 📖 **Go deeper:** [Interval scheduling](08-sorting-and-intervals.md#non-overlapping-intervals--greedy-by-earliest-end) · [Activity selection proof](https://en.wikipedia.org/wiki/Activity_selection_problem)

---

## Jump Game I & II

You stand on the first stone of a row. The number on a stone is the *furthest* you may jump from it; shorter jumps are allowed too. Two questions: can you reach the last stone, and in how few jumps?

Here you may not sort. The order of the stones is the problem.

### Can you reach the end?

**The slow way** tries every jump from every stone. From a stone with the number 5 there are five branches, so the number of routes explodes. **What is repeated?** Different routes arrive at the same stone, and what is possible from there does not depend on the route.

In fact we need even less than "which stones can be reached". If you can reach stone 7, you can reach every stone before it as well, because jumps may be shortened. So the reachable stones always form an unbroken stretch from the start, and one number describes it: `farthest`.

Walk from left to right. If stone `i` lies beyond `farthest`, no earlier stone reaches it, and you are stuck. Otherwise stand on it and see whether `i + nums[i]` pushes `farthest` further out.

This is "greedy stays ahead" with the measure *how far can we get*. Nothing is given up by remembering only the largest reach.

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

Why `minOf(nums[i], nums.lastIndex - i)` and not simply `nums[i]`? With `[1, Int.MAX_VALUE, 0]`, the sum `i + nums[i]` would overflow to a negative number, and the code would report a gap that is not there. A jump past the end is worth no more than a jump to the end.

### In how few jumps?

**The tempting rule:** always jump as far as you can. On `[2,3,1,1,4]` that goes from 0 to 2, then 3, then 4: three jumps. But 0 → 1 → 4 takes two. Stone 1 is nearer, but it has a better number on it. The longest jump now may land on a weak stone.

**The repair:** do not decide where to land until you have looked at *all* the stones you could land on. Group the stones by the number of jumps needed to reach them:

```text
index        0    1    2    3    4
nums         2    3    1    1    4
jumps needed 0    1    1    2    2
             └┘  └──────┘  └──────┘
           layer 0  layer 1   layer 2
```

These are the layers of a [breadth-first search](13-graphs-fundamentals.md#breadth-first-search-bfs). BFS would need a queue, but here each layer is an unbroken stretch, so its right end `curEnd` is enough. While walking through a layer, keep track of how far the *next* one will reach (`farthest`). At the end of the layer, one more jump is due, and the next layer ends at `farthest`.

### 🧠 Why it works

The claim is: when the scan stands at `curEnd` after `jumps` jumps, no stone beyond `curEnd` can be reached with `jumps` jumps. It holds at the start (0 jumps reach only stone 0). If it holds for one layer, then one more jump starts from a stone up to `curEnd`, and the best of those reaches `farthest`, so nothing beyond `farthest` is possible either. The layer in which the last stone appears therefore gives the smallest number.

The usual statement promises that the end can be reached. If yours does not, check at each boundary whether `farthest == curEnd`; then the next layer is empty, and the answer is "impossible".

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

**⏱️ Complexity** — both O(n) time and O(1) space: every stone is visited once.

**🎯 How to recognise it** — "minimum jumps / steps to reach the end", "can you reach
the last index", array of reach-lengths.

**🐛 Bugs & edge cases** — looping to the **last** index in Jump II (you'd overcount
by one — stop at `n-2`); single-element array (0 jumps); a `0` that traps you in
Jump I.

> 🏭 **Where this is actually used.** Covering a stretch with the fewest pieces is the same problem: the fewest radio masts along a road, or the fewest video clips that cover a whole match.

> 📖 **Go deeper:** [BFS layers](13-graphs-fundamentals.md#breadth-first-search-bfs) · [Jump Game II](https://leetcode.com/problems/jump-game-ii/)

---

## Gas Station

Fuel stations stand in a circle. Station `i` gives you `gas[i]` litres, and driving on to the next station uses `cost[i]`. You start with an empty tank at a station of your choice. From which one can you drive the whole circle?

**The slow way** tries every start and drives the circle each time: O(n²).

**A tempting rule:** start where the surplus is largest. Take `gas = [4,1,3]` and `cost = [1,5,1]`. The surpluses are +3, −4 and +2. Starting at the +3, you have 3 litres and then need 4 more than you get: stuck. Starting at the +2: 2, then 5, then 1. It works. The largest surplus says nothing about what comes right after it.

**What does the slow way waste?** Suppose you start at A, pass B and C, and run dry on the way to D. The slow method now tries B. But when you came through B the first time, you arrived with zero *or more* litres left. Starting at B with an empty tank can only be worse, so it also runs dry before D. The same is true for C. All of them are ruled out at once, and the next candidate is D.

That gives a single pass. Keep the `tank` since the current start. When it falls below zero at station `i`, throw away everything up to `i` and set `start = i + 1`.

### 🧠 Why it works

Two things remain to be shown.

**If the total is negative, there is no answer.** Every full circle uses all the fuel and pays all the costs, wherever it starts.

**If the total is zero or more, the last candidate works.** Draw the running total of `gas − cost` from station 0. For `gas = [1,2,3,4,5]`, `cost = [3,4,5,1,2]` it goes:

```text
before station   0    1    2    3    4    (end)
running total    0   -2   -4   -6   -3    0
                                ↑ lowest: start here
```

Start at the station where the running total is lowest. From there on, the total is never lower than at your start, so your tank is never below zero. After the wrap you continue from the end value, which is at least 0, plus the early values, and none of them is lower than the lowest. So the tank stays at zero or above all the way round.

And the single pass finds just this place: it moves the start each time the running total falls below its previous low.

<details>
<summary>The same argument in formulas</summary>

Let `diff[i] = gas[i] - cost[i]`, `P[0] = 0` and `P[i+1] = P[i] + diff[i]`, and let `P[start]` be a smallest value. Before the wrap, the fuel after station `j` is `P[j+1] - P[start] ≥ 0`. After the wrap, for `j < start`, it is `P[n] - P[start] + P[j+1] ≥ 0`, because `P[n] ≥ 0` and `P[j+1] ≥ P[start]`. While the scan tests a candidate, `tank = P[i+1] - P[start]`. If that is negative, `P[i+1]` is a new minimum, and the next candidate is `i + 1`. ∎
</details>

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

**⏱️ Complexity** — O(n) time and O(1) space, against O(n²) for trying every start.

**🎯 How to recognise it** — circular array, "can you complete the loop", running
resource that must stay non-negative, "find the starting index".

**🐛 Bugs & edge cases** — forgetting the total-feasibility check (running-tank alone
isn't enough); off-by-one on `start = i + 1`; wrapping — you *don't* actually
drive the second part of the circle in code, because the total already guarantees it.

> 🏭 **Where this is actually used.** The model assumes a tank without a limit. With a limited tank, the proof no longer holds, and you need a different method. Check such assumptions before applying a textbook rule to a real route.

> 📖 **Go deeper:** [Prefix sums](04-arrays-and-strings.md#prefix-sums-1d) · [Gas Station](https://leetcode.com/problems/gas-station/)

---

## Task Scheduler

*Second reading.* A machine runs tasks labelled with letters, one per time slot. After a task, it must wait at least `n` slots before running the *same* letter again; it may run other letters or stand idle. In how few slots can everything be done?

Take A three times, B once and C once, with `n = 2`.

**A tempting rule:** run whatever is allowed, and prefer the ones that are quickly finished. That gives `B C A _ _ A _ _ A`: nine slots. Starting with A instead gives `A B C A _ _ A`: seven. B and C could have filled A's waiting time, and the first schedule had already used them up.

**The insight:** the letter with the most copies sets the pace. Put its copies down first, with their gaps, and then drop the other letters into the gaps. For A three times and `n = 2`:

```text
A _ _ | A _ _ | A
frame 1  frame 2  last copy
```

Let `maxFreq` be the largest number of copies. There are `maxFreq − 1` frames, each `n + 1` slots long, and then the last copy. If several letters share the maximum, each of them also needs a last copy, so the tail has `tiedMax` entries. No schedule can be shorter than

`(maxFreq − 1) × (n + 1) + tiedMax`.

And if there are so many other letters that the gaps are not enough? Then make the frames wider by adding letters to them. The copies of A only move further apart, which is allowed, and no slot is idle. The answer is simply the number of tasks. So the answer is the *larger* of the two numbers.

Do the *other* letters keep their own distance when we fill the gaps? Yes, if you fill them in this way: take the letters one after the other, most frequent first, and put the copies of each into *consecutive frames*, going round to the first frame after the last. A letter has at most as many copies as there are frames (those tied with A also have one in the tail), so no frame gets the same letter twice. And because the most frequent letters go first, copies in *neighbouring* frames always stand at the same place within the frame, so they are a full frame, `n + 1` slots or more, apart.

```mermaid
flowchart TD
    A["Find maxFreq and tiedMax"] --> B["skeleton = (maxFreq-1)*(n+1) + tiedMax"]
    B --> C["answer = max(skeleton, tasks.size)"]
```

**Kotlin, the formula.** The code expects capital letters. It counts in `Long`, because a large `n` could overflow an `Int`; `Math.toIntExact` throws an exception instead of returning a wrong number.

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

**With a heap.** If you did not find the formula, simulate it. In each window of `n + 1` slots, run the letters with the most copies left, each at most once. A [max-heap](12-heaps-and-priority-queues.md) gives you the largest count. If fewer than `n + 1` letters are left and work remains, the rest of the window is idle time. (To output the schedule and not only its length, store the letter with its count, and always break ties between equal counts in the same order.) Both methods assume that every task takes one slot and that every letter has the same waiting time.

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

**Dry run** of the heap on `[A,A,A,B,B,B]`, `n = 2`, so each window has three slots:

| Window | Counts before | Runs | Idle | Counts after | Slots so far |
|---:|---|---|---:|---|---:|
| 1 | 3, 3 | A, B | 1 | 2, 2 | 3 |
| 2 | 2, 2 | A, B | 1 | 1, 1 | 6 |
| 3 | 1, 1 | A, B | none, since nothing is left | | 8 |

The result is **8**, the same as the formula: `A B _ A B _ A B` ✓.

**⏱️ Complexity** — the formula takes O(N) time for `N` tasks and O(1) space (26 counters). The heap holds at most 26 entries, so it is O(N) as well.

**🎯 How to recognise it** — "cooldown / cooling interval between identical items",
"minimum time to run all tasks", "rearrange so no two same are within k" (358 and
767 are cousins).

**🐛 Bugs & edge cases** — no tasks (answer 0); `n = 0` (answer `tasks.size`); forgetting `tiedMax`, so that only one letter is counted in the tail; forgetting the comparison with `tasks.size`.

> 🏭 **Where this is actually used.** Sending requests to several servers when each allows only one request every few seconds: serve the server with the longest queue first.

> 📖 **Go deeper:** [PriorityQueue API](12-heaps-and-priority-queues.md#the-kotlinjvm-priorityqueue-api) · [Task Scheduler](https://leetcode.com/problems/task-scheduler/)

---

## More greedy families (compact)

*Second reading.* Each of these is a full interview problem. For each: the question, what goes wrong with the first idea, the rule that works, and why. Take them one at a time.

### Candy (135) — two passes

Children stand in a row, each with a rating. Each gets at least one candy, and a child with a higher rating than a direct neighbour must get more than that neighbour. How few candies are enough?

**First idea:** walk from left to right, and give one more than the left neighbour whenever the rating rises. For the ratings `[1,0,2]` that gives `[1,1,2]`. But the first child has a higher rating than the second and only the same number. From the left you cannot see what the right neighbour will need.

**The repair:** treat the two directions separately. A pass from the left gives the smallest numbers that satisfy every *left* neighbour. A pass from the right does the same for every *right* neighbour. Each child needs the larger of the two.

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

For `[1,0,2]`: from the left `[1,1,2]`; from the right, the first child is raised to 2: `[2,1,2]`, 5 candies ✓.

**Why it works.** The first pass gives each child the length of the rising run that ends there, and no valid distribution can give less. The same holds for the second pass. So the larger of the two is needed. It is also enough: for a rising step, the pass from that side already made the right child larger than the left one, and taking maxima keeps that. O(n) time and space. (The sum is a `Long`, because a long rising row needs about n²/2 candies.)

> 📖 **Go deeper:** [Proving allocation rules](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min)

### Partition Labels (763) — extend to the last occurrence

Cut a string into as many parts as possible so that no letter appears in two parts. For `"abaccd"` the parts are `aba`, `cc` and `d`.

**First idea:** cut after the last `b`, since `b` is finished there. But that is inside `aba`, and `a` appears again later. A part can end only where *every* letter in it is finished. So keep the furthest last position of all letters seen in the current part, and cut when the scan reaches it. The code, a trace and the proof are in [worked problem 6](#-worked-6-partition-labels-763-).

The same idea divides a finished log into batches so that all records with the same key are in one batch. It is an interval problem in disguise: each letter covers the stretch from its first to its last position, and overlapping stretches must stay together, as in [merging intervals](08-sorting-and-intervals.md#merge-intervals).

### Queue Reconstruction by Height (406) — tallest first

People stood in a queue and have been mixed up. Each remembers their own height `h` and the number `k` of people in front who were at least as tall. Rebuild the queue.

**First idea:** place the shortest first. But whenever somebody taller is added later in front of them, their count changes, and what was right becomes wrong.

**The rule that works:** place the tallest first, each at index `k`. Everyone already in the line is at least as tall, so index `k` puts exactly `k` such people in front. And a shorter person added later does not change the counts of those already standing.

**People of equal height** do count each other, so among them the smaller `k` goes first, and each later one is inserted *behind* the earlier ones, where it does not count for them. `[7,0]` must be there before `[7,1]` can be placed at index 1.

```kotlin
fun reconstructQueue(people: Array<IntArray>): Array<IntArray> {
    people.sortWith(compareByDescending<IntArray> { it[0] }.thenBy { it[1] })
    val result = ArrayList<IntArray>()
    for (person in people) result.add(person[1], person) // insert at index k
    return result.toTypedArray()
}
```

For `[7,0] [4,4] [7,1] [5,0] [6,1] [5,2]`, sorted by height falling and `k` rising:

```text
insert 7,0 at 0:   7,0
insert 7,1 at 1:   7,0  7,1
insert 6,1 at 1:   7,0  6,1  7,1
insert 5,0 at 0:   5,0  7,0  6,1  7,1
insert 5,2 at 2:   5,0  7,0  5,2  6,1  7,1
insert 4,4 at 4:   5,0  7,0  5,2  6,1  4,4  7,1   ✓
```

Inserting into the middle of a list moves the elements behind it, so the whole takes O(n²). For the usual limit of 2,000 people that is fine. A [Fenwick tree](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) can find the k-th free place in O(log n), if it ever matters.

> 📖 **Go deeper:** [Multi-key ordering](08-sorting-and-intervals.md#idiomatic-kotlin-multi-key-sorting)

### Remove K Digits (402) — monotonic-stack greedy

Delete exactly `k` digits from a number so that what remains, in the same order, is as small as possible.

**First idea:** delete the `k` largest digits. From `1432219` with `k = 3`, that removes 9, 4 and 3 and leaves `1221`. But `1219` is smaller. The 9 at the end does little harm; the digits near the front decide.

**The rule that works:** compare two numbers of equal length and look at the first place where they differ. The smaller digit there wins, whatever follows. So a deletion helps most when it lets a smaller digit move forward: delete a digit that is directly followed by a smaller one, as far to the left as possible. In `1432219` that is the 4, because of the 3 behind it. Then the 3, because of the 2. Then one of the 2s, because of the 1.

Reading from left to right, this is a [monotonic stack](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece): while the new digit is smaller than the one on top and deletions remain, pop.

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

| Digit read | Popped | Stack | Deletions left |
|---|---|---|---:|
| 1 | | 1 | 3 |
| 4 | | 1 4 | 3 |
| 3 | 4 | 1 3 | 2 |
| 2 | 3 | 1 2 | 1 |
| 2 | | 1 2 2 | 1 |
| 1 | 2 | 1 2 1 | 0 |
| 9 | | 1 2 1 9 | 0 |

Result `1219` ✓. Two details: if the digits only rise, as in `12345`, nothing is popped, and the deletions come off the end. And `10200` with `k = 1` gives `0200`, so strip leading zeros, and return `"0"` if nothing is left. Each digit is pushed once and popped at most once: O(n).

> 📖 **Go deeper:** [Monotonic stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece)

### Huffman Coding — merge the two smallest (exchange proof)

A text file normally spends the same number of bits on every character. But in English `e` is common and `q` is rare. If `e` gets a short code and `q` a long one, the file shrinks.

The codes must be readable without separators. If `e` is `0`, `n` is `1` and `t` is `01`, then `01` could be `t` or `en`. The simple way to avoid this, and to recognise each code as soon as it ends, is that no code may be the beginning of another (a **prefix code**). Such codes are the paths in a binary tree: go left for 0 and right for 1, with the characters at the *leaves*. A character's depth is the number of bits it costs, so we want the tree with the smallest sum of *frequency × depth*.

**First idea:** put the most frequent character at the top, then the next, and so on in a chain. For four characters that are equally frequent, that gives depths 1, 2, 3, 3: nine units, while the balanced tree has 2, 2, 2, 2: eight.

**The rule that works** builds from the bottom. The two *rarest* characters should be deepest. Join them into one node, whose frequency is the sum, and treat it as a single character. Repeat until one node is left.

**Why it works (exchange).** In a best tree, look at two leaves at the greatest depth that hang from the same parent. If they are not the two rarest, exchange them with the two rarest. A rarer character moves down and a more frequent one moves up, so the total does not grow. So some best tree has the two rarest side by side at the bottom. Joining them leaves the same problem with one character fewer.

Each join puts one more bit on every character below it, so it adds the sum of their frequencies to the total. The code adds up exactly that:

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

For the frequencies 5, 9, 12, 13, 16, 45:

| Join | Gives | Total so far | Left in the heap |
|---|---:|---:|---|
| 5 + 9 | 14 | 14 | 12, 13, 14, 16, 45 |
| 12 + 13 | 25 | 39 | 14, 16, 25, 45 |
| 14 + 16 | 30 | 69 | 25, 30, 45 |
| 25 + 30 | 55 | 124 | 45, 55 |
| 45 + 55 | 100 | 224 | 100 |

With 100 characters, 224 bits are used, against 300 for a fixed 3 bits each. The heap makes it O(n log n) for `n` different characters. (With only one different character nothing is joined, and the function returns 0. A real file format must still give that character a code of one bit.)

> 🏭 **Where this is actually used.** Huffman coding is part of the DEFLATE method inside ZIP, gzip and PNG files, and of common JPEG images. (Newer formats often use other codes that can spend a fraction of a bit on a very common character.)

> 📖 **Go deeper:** [Huffman coding](https://en.wikipedia.org/wiki/Huffman_coding)

### Boats to Save People (881) — two pointers after sort

Every boat carries at most two people and at most `limit` kilograms. How few boats are enough? (Nobody is heavier than the limit.)

**First idea:** fill boats with the two lightest people, since they fit easily. For weights `[1,1,2,2]` and a limit of 3, that puts 1 and 1 together, and each 2 needs its own boat: three boats. Pairing each 2 with a 1 takes two. The light people are the only ones who can share with the heavy, so do not waste them on each other.

**The rule that works:** the heaviest person must leave on *some* boat. Offer the free seat to the lightest person. If even that is too heavy, nobody can share, and the heaviest goes alone.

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

For `[3,2,2,1]` and a limit of 3, sorted `1 2 2 3`: 3 with 1 is 4, too heavy, so 3 goes alone. Then 2 with 1 fits. The last 2 goes alone. Three boats ✓.

**Why it works (exchange).** Suppose the heaviest H and the lightest L fit together, but some best plan does not pair them. If H sits with X and L with Y, change to H with L and X with Y. The first boat is fine. The second is too, because Y is not heavier than H, and H with X was allowed. If one of them travelled alone, it is even easier. The number of boats stays the same. O(n log n) for the sort, then one pass from [both ends](06-two-pointers-and-sliding-window.md#opposite-direction-two-pointers).

The proof needs the limit of *two* people. With three or more seats, this becomes a packing problem for which no fast exact method is known.

### Hand of Straights (846) / Hand of Groups — smallest-first

Can a hand of cards be divided into groups of `groupSize` consecutive numbers?

**First idea:** build a group from any cards that fit. With `[1,2,3,4,5,6]` and groups of 3, taking 2, 3, 4 first leaves 1, 5, 6, and you are stuck, although 1, 2, 3 and 4, 5, 6 works.

**The rule that works:** look at the *smallest* card left. In its group it cannot be second or third, because the smaller card it would need is gone. So it must start a group, and the rest of that group is fixed. There is no choice, so nothing can go wrong. Keep the counts in a sorted map (`TreeMap`), take the first key, and use up the group. If a card is missing, the answer is no.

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

For `[1,2,3,6,2,3,4,7,8]` and groups of 3: smallest 1 → take 1, 2, 3. Smallest 2 → take 2, 3, 4. Smallest 6 → take 6, 7, 8. Nothing is left: `true` ✓. Each card costs O(log n) in the map: O(n log n). (`count[value] ?: return false` leaves the function at once if the key is absent. The keys are `Long` so that `start + groupSize` cannot overflow.)

> 📖 **Go deeper:** [Ordered frequency maps](12-heaps-and-priority-queues.md#when-to-use-treesettreemap-instead)

### Minimum Deletions to Make a String Balanced — running count

In a string of `a`s and `b`s, delete as few characters as possible so that no `b` comes before an `a`.

**First ideas:** whenever an `a` arrives after a `b`, delete that `a`. On `"baaaa"` that deletes 4 characters instead of 1. Or always delete the `b`s before it: on `"bbbba"` that deletes 4 instead of 1. Neither choice is safe by itself.

**So compare both.** Let `deletions` be the cheapest way to clean up everything read so far. When an `a` arrives, either delete it (`deletions + 1`), or keep it, and then every `b` before it must go (`bCount`). Take the smaller. A `b` never causes trouble when it arrives.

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

For `"aababbab"`:

| Letter | a | a | b | a | b | b | a | b |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| `bCount` | 0 | 0 | 1 | 1 | 2 | 3 | 3 | 4 |
| `deletions` | 0 | 0 | 0 | 1 | 1 | 1 | 2 | 2 |

Two deletions ✓. (A log whose "start" events should all come before its "stop" events can be cleaned in this way.) It looks greedy, one pass and two variables, but it is not: at each `a` it compares two futures. It is a very small dynamic program, and a good bridge to [chapter 17](17-dynamic-programming.md#two-diagnostic-questions).

---

## Greedy + heap, and greedy + binary-search combos

*Second reading.* In the meeting room, one sort was enough, because the candidates were all known at the start. Two situations need a helper.

**The candidates change while you choose: use a heap.** (Simulations work like this too: always take the next event in time, which may create new events.) You have no capital and may do two projects. They need capital 0, 1, 1 and bring profits of 1, 2, 3. At first only the first is affordable. After it you have 1, and *both* others become affordable. Take the more profitable: 1 + 3 = 4. A sort by profit would start with a project you cannot afford; a sort by capital cannot tell the last two apart. So sort by capital, and whenever you have more money, move the newly affordable projects into a max-heap ordered by profit. This is *IPO* (502).

The same shape appears in *Task Scheduler* (heap of remaining counts), *Reorganize String* (767, heap of the most frequent letters), and *Minimum Cost to Hire K Workers* (857: sort by the ratio of wage to quality, and keep the `k` smallest qualities in a heap).

**The question asks for the smallest number that is enough: use binary search.** Packages of weight 1, 2, 3, 1, 1 must be shipped in this order within 4 days. How large must the ship be? Guessing the size directly is hard. *Testing* a size is easy and greedy: load each day until the next package does not fit. With size 3: `1 2 | 3 | 1 1`, three days, fine. With size 2 the package of weight 3 never fits. If a size is enough, every larger size is too, so [binary search on the answer](07-binary-search.md#binary-search-on-the-answer) finds the smallest: 3.

Why is loading greedily correct inside the test? Greedy stays ahead: after each day it has shipped at least as many packages as any other plan with the same size.

Also of this kind: *Koko Eating Bananas* (875), *Split Array Largest Sum* (410), *Capacity to Ship Packages Within D Days* (1011), *Minimum Number of Days to Make m Bouquets* (1482).

> 📖 **Go deeper:** [Binary search on the answer](07-binary-search.md#binary-search-on-the-answer) · [Priority queues](12-heaps-and-priority-queues.md#the-kotlinjvm-priorityqueue-api)

---

## Greedy and the matroid cut-property intuition

*Second reading. Nobody will ask you to prove this; it explains why one family of greedy rules always works.*

You want to connect five villages with cable, as cheaply as possible, and you know the price of every possible line. A greedy rule: go through the lines from the cheapest up, and lay each one unless it would close a loop. (In a loop, one line is always superfluous.) Stop when all the villages are connected. This is *Kruskal's algorithm* ([chapter 14](14-graphs-advanced.md#kruskals-algorithm)), and it is always right. The knapsack rule had the same form, "best first, if it still fits", and was wrong. What is the difference?

Both have a family of allowed sets: sets of lines without a loop; sets of items that fit in the bag. The loop-free sets have a special property:

> If one allowed set is smaller than another allowed set, some element of the larger one can be added to the smaller one, and it stays allowed.

For cables it holds. Take two lines without a loop, and another three without a loop. Suppose none of the three could be added to the two. Then each of the three would run inside one of the groups of villages that the two lines already connect. But inside those groups, a loop-free set can have at most as many lines as the two we had. Three do not fit, so at least one of them joins two groups and can be added. For bags it is false. Let the bag carry 50 kg. One allowed set is a single 45 kg item, another is two items of 25 kg, and neither of those two can be added to the first set. One choice has blocked two others.

A family of sets in which every part of an allowed set is allowed, and in which this exchange property holds, is called a **matroid**. The allowed sets are its **independent sets**, and those that cannot grow any further are its **bases**. The theorem: *if the allowed sets form a matroid, then taking the cheapest element that keeps the set allowed, until nothing can be added, gives a cheapest basis, for every possible set of prices.* For a connected network, the bases are the loop-free sets that connect everything, called **spanning trees**.

For cables there is also a direct argument, the [cut property](14-graphs-advanced.md#the-cut-property-why-we-can-safely-add-an-edge): divide the villages into two groups in any way; the cheapest line between the groups belongs to some cheapest network.

**What to take from it.** When you add things one at a time, ask whether adding a good one can ever *block two others that would have fitted together*. If it can never cost you more than one, greedy by price is probably right. If it can, look for a counterexample there.

> 🏭 **Where this is actually used.** Laying out cables and pipes, and grouping similar items by joining the closest pairs first.

> 📖 **Go deeper:** [Matroids](https://en.wikipedia.org/wiki/Matroid) · [Kruskal's algorithm](14-graphs-advanced.md#kruskals-algorithm)

---

## Question-decoding card

"Minimum" or "maximum" in a question does not mean greedy. Find out what is chosen, what each choice uses up, and what you would have to prove. The last column is the usual tool.

| What you choose | What to read carefully | What must be proved | Tool and cost |
|---|---|---|---|
| intervals that fit together | is touching allowed? | the earliest finish can be exchanged in | sort by end, one pass; O(n log n) |
| pairs from two groups | is each item used once? does a larger item serve everyone a smaller one does? | the smallest that is enough can be exchanged in | sort both, two pointers; O(n log n + m log m) |
| how far to extend | only forward moves? is the end reachable? | everything up to the frontier is reachable | furthest reach; O(n) |
| a start, with a running balance | circle? is the total enough? | the starts you skip are impossible, not just bad | restart after a deficit; O(n) |
| an order with equal items kept apart | same waiting time for all? one slot each? | the most frequent item sets the length | counting formula or max-heap; O(n) or O(n log σ) for σ different labels |
| what to delete from a sequence | must the order stay? how many deletions? | removing a larger earlier item is better | monotonic stack; O(n) |
| items under a budget | can items be split? | for split items, the densest first; for whole items there is *no* proof | O(n log n) for split items; otherwise DP, O(n · budget) |

> **Read in this order:** what is chosen → which later options it uses up → proof or counterexample → sort key or data structure → cost.

> 📖 **Go deeper:** [Clarify the question](02-problem-solving-framework.md#step-1--clarify-3-5-min)

---

## The interview script for greedy

An interviewer who hears "I'll just sort and take the best" has one question ready: *why is that correct?* Answer it before it is asked. Four sentences are enough:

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

**For the meeting room,** it could sound like this: "I sort by end time and keep every meeting that starts after the last one I kept. It is safe because in any best plan I can replace the first meeting by the one that ends first; it ends no later, so nothing after it breaks. I also tried shortest-first and found that 9–12, 11–13, 12–15 breaks it, but that example is fine with my rule. It costs O(n log n) for the sort."

**If you cannot finish the second or third sentence,** say that too, and change direction: "I cannot show that this choice is safe, and here is a case that breaks it, so I will compare both choices with dynamic programming." Correcting yourself makes a better impression than defending a wrong rule.

> 📖 **Go deeper:** [Arguing correctness out loud](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min)

---

## Check yourself

1. You have jobs with different lengths and one machine. A job's *completion time* is the moment when it is finished. Which order makes the **sum** of all completion times smallest? Prove it by exchanging two neighbours.
2. Jobs have a length and a deadline, and you want the largest *lateness* (completion time minus deadline) to be as small as possible. Somebody proposes "shortest job first". Find a counterexample with two jobs, and guess the right rule.
3. In the meeting room, somebody proposes: "Accept the meeting that clashes with the fewest others." Test it on these 11 meetings: 0–4, 4–8, 8–12, 12–16 (four in a row); 7–9; three copies of 3–5; three copies of 11–13.
4. Greedy finds a set of 7 non-overlapping meetings. Your colleague finds *different* sets of 7. Does that disprove the greedy rule?
5. Coins are 1, 7 and 10. Is largest-first right for every amount? How do you find out without trying for ever?
6. In Gas Station, may the answer be read as "start after the station with the worst deficit"?

<details>
<summary><b>Answers</b></summary>

1. Shortest first. Take any order in which a longer job (length L) stands directly before a shorter one (S). Swap the two. Everyone else finishes at the same time as before. Before the swap, the pair finishes at t + L and t + L + S; afterwards at t + S and t + S + L. The sum falls by L − S. So any order that is not sorted by length can be improved. Exchanging *neighbours* is the standard form of the argument when the answer is an order.
2. Job A: length 1, deadline 10. Job B: length 5, deadline 5. Shortest first finishes A at 1 and B at 6, which is one late. B first finishes at 5 and 6, and nothing is late. The right rule is the earliest *deadline* first, with the same proof by exchanging neighbours.
3. The clashes are: 7–9 clashes with two (4–8 and 8–12). 0–4 with three, 12–16 with three, 4–8 and 8–12 with four each, and every copy with four (two in the row and its two twins). So the rule takes 7–9 first, which shuts out 4–8 and 8–12. After that, only one meeting on each side fits: three in total. The four in a row are better.
4. No. Greedy promises *a* best solution, not the only one. A set of 8 would disprove it.
5. No: 14 = 7 + 7, but greedy pays 10 + 1 + 1 + 1 + 1. If there is a counterexample at all, there is one below 7 + 10 = 17, so checking 1 to 16 is enough.
6. No. In the first example of that section the surpluses were +3, −4, +2, and there it works by luck. What counts is the lowest *running total*, not the worst single station. With surpluses −3, −3, +8, −4, +2, the worst single station is the one with −4, but starting after it gives +2, −1: stuck. The running total 0, −3, −6, +2, −2 is lowest before the +8, and starting there works: 8, 4, 6, 3, 0.
</details>

---

## 📋 Problem set — greedy

Easy → hard; ⭐ = must-do. For each problem, write down a tempting rule and try to break it *before* you read on.

### 🧩 Worked: 1. Assign Cookies (455) ⭐

🔗 **[LeetCode 455 · Assign Cookies](https://leetcode.com/problems/assign-cookies/)** — *Easy · The gentlest possible greedy + exchange argument — a clean warm-up.*

**The question.** Each child wants a cookie of at least a certain size. You have cookies of various sizes, and each child gets at most one. How many children can you satisfy? With wishes `[1,2,3]` and cookies `[1,1]`, one.

**The slow way** tries every way to hand out the cookies, which for `n` children and `n` cookies is `n!` ways.

**A tempting rule:** give each child, in the order they stand, the largest cookie left. With wishes `[1,3]` and cookies `[1,3]`, the first child takes the 3, and the second gets nothing. A big cookie was wasted on a small wish.

**The rule that works:** serve the least demanding child first, with the *smallest cookie that is enough*. Sort both lists and walk along them together. If the current cookie is too small for the current child, it is too small for everyone after, so throw it away.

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

- **Why it is correct (exchange):** let `s` be the smallest cookie that is enough for the least demanding child. Take any best plan. If that child has a larger cookie there, swap it for `s`; whoever had `s` gets the larger one and is still satisfied. If the child has nothing there, give it `s`; at most one other child loses a cookie, so the count does not fall. So some best plan contains our first step, and the rest is the same problem with one child fewer.
- **Complexity:** O(n log n + m log m) for the two sorts; the walk is O(n + m).
- **Variants:** *Boats to Save People* (881) pairs people with each other. *Two City Scheduling* (1029) has fixed quotas, so what counts is the *difference* between two prices.

### 🧩 Worked: 2. Non-overlapping Intervals (435) ⭐

🔗 **[LeetCode 435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/)** — *Medium · The interval-scheduling exchange argument in its purest form.*

**The question.** Remove as few intervals as possible so that the rest do not overlap; touching is allowed. `[[1,2],[2,3],[3,4],[1,3]]` → 1.

**The slow way** checks every subset: 2ⁿ. **The step that opens the problem** is to turn it round: removing the fewest means keeping the most, and keeping the most is [the meeting room](#one-room-many-meetings).

The code and the trace for this input are [in the section on intervals](#interval-scheduling-and-non-overlapping-intervals): sorted by end, three are kept, so 4 − 3 = 1 is removed ✓.

- **Try to break it first:** sort by start and keep the first that fits. `[1,10],[2,3],[3,4]` keeps one instead of two.
- **Why it is correct:** the [exchange proof](#proof-technique-1-the-exchange-argument): the interval that ends first can replace the first interval of any best plan.
- **Complexity:** O(n log n) for the sort.
- **Where the rule stops:** suppose each meeting pays a different price, and you want the most *money*. One long, expensive meeting may beat three cheap ones, so the exchange no longer works. That is *weighted* interval scheduling, and it needs dynamic programming: for each meeting, take it plus the best result up to its start, or leave it.
- **Variants:** *Minimum Number of Arrows to Burst Balloons* (452), *Meeting Rooms II* (253), and *Merge Intervals* (56), which joins intervals instead of choosing among them.

### 🧩 Worked: 3. Jump Game II (45) ⭐

🔗 **[LeetCode 45 · Jump Game II](https://leetcode.com/problems/jump-game-ii/)** — *Medium · The BFS-layer greedy — a favourite because the naive DP is `O(n²)`.*

**The question.** From index `i` you may jump forward by up to `nums[i]`. In how few jumps do you reach the last index? (It is promised that you can.) `[2,3,1,1,4]` → 2.

**The slow way** computes, for each index, the fewest jumps to it: one more than the smallest value among all earlier indices that reach it. That is O(n²).

**What is wasted?** Those values never fall from left to right: 0, 1, 1, 2, 2. So there is no need to store and compare them. It is enough to know where the 1s end, where the 2s end, and so on. Those are the layers in [the section on Jump Game](#jump-game-i--ii), with the code and a trace: the boundary moves 0 → 2 → 4, so 2 jumps ✓.

- **Try to break it first:** "always jump as far as possible" takes 3 jumps on this input.
- **Why it is correct:** after `j` jumps, nothing beyond the current boundary can be reached by *any* route, so the first layer that contains the end gives the minimum.
- **Complexity:** O(n) time, O(1) space.
- **A frequent slip:** letting the loop run to the last index. If the last index happens to be a boundary, one jump too many is counted.
- **Variants:** *Jump Game* (55) only asks whether it is possible. *Jump Game III* (1306) and *IV* (1345) allow jumps backwards or to equal values. Then the reachable places are no longer an unbroken stretch, and you need a real BFS. *Video Stitching* (1024) is the same idea with clips that must cover a period.

### 🧩 Worked: 4. Gas Station (134) ⭐

🔗 **[LeetCode 134 · Gas Station](https://leetcode.com/problems/gas-station/)** — *Medium · Two invariants + the restart argument — a proof interviewers love to probe.*

**The question.** On a circle of stations you get `gas[i]` and pay `cost[i]` to drive on. From which station can you go all the way round, starting with an empty tank? Return −1 if there is none. `gas = [1,2,3,4,5]`, `cost = [3,4,5,1,2]` → 3.

**The slow way** drives the circle from every start: O(n²). **What is wasted?** A failed attempt that began at A and got stuck before D also rules out every station between, because each was reached with fuel to spare. The [section above](#gas-station) turns this into one pass and has the code and the trace.

- **Try to break it first:** "start where the surplus is largest" fails on surpluses +3, −4, +2.
- **Why it is correct:** the last start chosen stands at the lowest point of the running total, and from the lowest point you never go below where you began.
- **Complexity:** O(n) time, O(1) space.
- **A frequent slip:** restarting after every single station with a deficit. A deficit of −1 is harmless if you arrive with 5 in the tank. Only the *accumulated* tank decides.
- **Variant:** the same "throw away everything so far when it has become negative" gives the largest sum of a contiguous stretch: *Maximum Subarray* (53).

### 🧩 Worked: 5. Task Scheduler (621) ⭐

🔗 **[LeetCode 621 · Task Scheduler](https://leetcode.com/problems/task-scheduler/)** — *Medium · The most-frequent-item formula — elegant once derived.*

**The question.** Tasks are given as letters, each takes one time slot, and between two equal letters there must be at least `n` other slots. What is the shortest total time, idle slots included? `[A,A,A,B,B,B]` with `n = 2` → 8.

**The slow way** tries every order. **Better:** simulate, always running the letter with the most copies left. **Best:** do not simulate at all; [the section above](#task-scheduler) derives `max((maxFreq − 1)(n + 1) + tiedMax, number of tasks)`, with the code for both and their traces. Here (3 − 1) · 3 + 2 = 8 ✓. With `n = 0` the second term wins: 6.

- **Why it is correct:** *not shorter:* the first copy and the last copy of the most frequent letter are at least `(maxFreq − 1)(n + 1)` slots apart, and all letters tied with it need a slot in the tail. *Not longer:* the frames can be filled so that idle slots remain only if the other letters run out.
- **Complexity:** O(N) time for `N` tasks, O(1) space.
- **When the formula is not allowed:** tasks of different lengths, different waiting times for different letters, tasks that arrive later, or tasks that depend on each other. Then simulate or use a scheduling model.
- **Variants:** *Rearrange String k Distance Apart* (358) asks for the schedule itself. *Reorganize String* (767) and *Distant Barcodes* (1054) are the case where neighbours must differ.

### 🧩 Worked: 6. Partition Labels (763) ⭐

🔗 **[LeetCode 763 · Partition Labels](https://leetcode.com/problems/partition-labels/)** — *Medium · "Extend to the last occurrence" — a reusable sweep idiom.*

**The question.** Cut a string into as many parts as possible so that every letter appears in only one part. Return the lengths. `"abaccd"` → `[3,2,1]`.

**The slow way** checks for every possible cut whether a letter appears on both sides: O(n²). **What is repeated?** For each cut we look again for the last place of the same letters. One pass beforehand can write down the last position of each letter.

**The rule:** walk along and remember the furthest last position of all the letters seen in this part. When the walk reaches it, everything in the part is finished: cut.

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

- **Why it is correct:** before `partitionEnd`, some letter of the part still has a copy to come, so no cut is allowed there. At `partitionEnd` a cut *is* allowed. Taking it at once is never worse than waiting: a part that ends later contains this one, so cutting here as well only adds a part.
- **Complexity:** O(n) time; O(1) extra space, 26 positions.
- **Variant:** *Merge Intervals* (56): each letter is the interval from its first to its last position, and overlapping ones are joined.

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

**What you can do now.** You can propose a greedy rule, try to break it by hand or by program, prove it by exchange or by staying ahead, and keep apart "refuted" and "not proved yet". **Next:** [17 · Dynamic Programming](17-dynamic-programming.md) is for that last case, in which you must compare all the choices without repeating work. *Maximum Subarray* (53) and *Best Time to Buy and Sell Stock II* (122) appear there again, seen from the other side.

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

