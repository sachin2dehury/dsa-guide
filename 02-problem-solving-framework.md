# 02 · The Problem-Solving Framework

> **A routine for problems you have never seen.** Knowing algorithms is not enough if you
> cannot get from a blank page to one of them. This chapter gives you six steps that turn
> *"I have no idea"* into *"here is my next step"*, and shows them working on three
> problems of increasing difficulty.

It is tempting to think strong solvers see the answer in the first thirty seconds.
Mostly they do something duller. They write the slow solution that is certainly right,
find the exact work it repeats, and arrange to do that work once.

**Where this fits:** [00](00-how-to-use-this-guide.md) showed the routine once.
[03 · Complexity Analysis](03-complexity-analysis.md), next, makes the counting precise.
Until then you need only this: **O(n)** means the work grows in step with the input size
`n`, **O(n²)** means that doubling the input makes about four times the work, and
**O(1)** means a fixed amount whatever the size.

**First reading:** the first worked example, the six steps, and the stuck protocol. The
[window-maximum](#the-framework-end-to-end-on-a-real-problem) and
[shipping](#second-example-when-the-first-idea-is-wrong) examples are full interview
problems. They are explained from scratch, but they will feel easier after chapters
[09](09-stacks-and-queues.md) and [07](07-binary-search.md).

**In this chapter:**
[A first worked example](#a-first-worked-example) ·
[The framework](#the-framework-clear) ·
[Step 1 Clarify](#step-1--clarify-3-5-min) ·
[Step 2 Lay out a brute force](#step-2--lay-out-a-brute-force-2-4-min) ·
[Step 3 Expose the bottleneck](#step-3--expose-the-bottleneck-the-optimisation-engine) ·
[Step 4 Argue correctness](#step-4--argue-correctness-1-3-min) ·
[Step 5 Realise the code](#step-5--realise-the-code-15-20-min) ·
[Step 6 Verify](#step-6--verify-5-7-min) ·
[The stuck protocol](#the-stuck-protocol) ·
[Full worked example](#the-framework-end-to-end-on-a-real-problem) ·
[Second example](#second-example-when-the-first-idea-is-wrong) ·
[How interviewers probe](#-how-interviewers-probe-the-framework-itself) ·
[One-page summary](#the-one-page-summary) ·
[Check yourself](#check-yourself) ·
[Problem index](#-problem-index)

---

## A first worked example

Your phone records steps per day, in thousands. You want the best three days in a row:

```text
day:      0  1  2  3  4  5
steps:    2  1  5  1  3  2          three days in a row
```

**The slow way.** List every run of three days and add it up.

```text
days 0–2:  2 + 1 + 5 = 8
days 1–3:  1 + 5 + 1 = 7
days 2–4:  5 + 1 + 3 = 9   ← best
days 3–5:  1 + 3 + 2 = 6
```

```kotlin
fun bestRunSlow(steps: IntArray, days: Int): Long {
    require(days in 1..steps.size)
    var best = Long.MIN_VALUE
    for (start in 0..steps.size - days) {
        var total = 0L
        for (offset in 0 until days) total += steps[start + offset]
        best = maxOf(best, total)
    }
    return best
}
```

This is correct. For six days it is also fast enough. Now imagine 100,000 readings and
runs of 1,000: there are 99,001 runs with 1,000 additions each, about 99 million.

**What is repeated?** Compare the first two lines. The total for days 0–2 contains
`1 + 5`. The total for days 1–3 contains `1 + 5` again. Between one run and the next,
only two things change: one day leaves on the left and one day joins on the right.

**So keep the total and adjust it.** Days 1–3 is the previous 8, minus the 2 that left,
plus the 1 that joined: 7.

| Run | Leaves | Joins | Total | Best so far |
|---|---:|---:|---:|---:|
| 0–2 | – | – | 8 | 8 |
| 1–3 | 2 | 1 | 8 − 2 + 1 = 7 | 8 |
| 2–4 | 1 | 3 | 7 − 1 + 3 = 9 | **9** |
| 3–5 | 5 | 2 | 9 − 5 + 2 = 6 | 9 |

```kotlin
fun bestRun(steps: IntArray, days: Int): Long {
    require(days in 1..steps.size)
    var total = 0L
    for (day in 0 until days) total += steps[day]     // the first run, added in full
    var best = total
    for (joining in days until steps.size) {
        total += steps[joining].toLong() - steps[joining - days]
        best = maxOf(best, total)
    }
    return best
}
```

The 100,000-reading case now needs 1,000 additions for the first run and two operations
for each of the other 99,000, about 199,000 in all. That is roughly 500 times less work.

**Why is it right?** Before every comparison with `best`, `total` is exactly the sum of
the current run. That is true for the first run because we added it in full. It stays
true because each step removes exactly the day that left and adds exactly the day that
joined. Every run is considered once, so the best one cannot be missed.

**Does it hold at the edges?** With `days = 1`, each run is one reading, and the answer is
the largest reading. With `days = 6`, there is one run and the second loop never executes.
With `days = 7` there is no such run, so the function refuses the input.

Nothing in that needed inspiration. It was: pin down the question, do it slowly, find the
repeated work, say why the shortcut is safe, write it, check it. Those are the six steps.

---

## The framework: **CLEAR**

Six steps, in order, out loud, on every problem in practice and in the interview. The
name exists so that you can recall them when your mind goes blank. The sections after
this one take the steps one at a time.

> 🌍 **Real-world analogy.** A mechanic does not start by rebuilding the engine.
> They ask what you heard (clarify), try the obvious check (brute force), find
> the part wasting motion (bottleneck), explain why the replacement is safe
> (correctness), fit it (code), then drive around the block (verify).

| | Step | Time (45-min round) | Output |
|---|------|------|--------|
| **C** | **Clarify** | 3–5 min | Precise inputs, outputs, constraints, edge cases |
| **L** | **Lay out a brute force** | 2–4 min | A correct-but-slow approach + its complexity |
| **E** | **Expose the bottleneck** | 3–6 min | The specific wasteful step, and the tool that removes it |
| **A** | **Argue correctness** | 1–3 min | Invariant (a fact true every iteration) + buy-in |
| **R** | **Realise the code** | 15–20 min | Clean, complete implementation |
| **V** | **Verify** | 5–7 min | Dry run (trace on a tiny input) + edge cases + complexity |

*(The name covers five steps. The sixth, **Verify**, is the one people forget, so it
stands apart on purpose.)*

```mermaid
flowchart TD
    Clarify["C · Clarify<br/>what exactly is being asked?"] --> BruteForce["L · Lay out a brute force<br/>what is the dumbest correct way?"]
    BruteForce --> Bottleneck["E · Expose the bottleneck<br/>what work is being repeated?"]
    Bottleneck --> Correctness["A · Argue correctness<br/>why is the fast way still right?"]
    Correctness --> Implement["R · Realise the code<br/>write it cleanly"]
    Implement --> Verify["V · Verify<br/>dry run, edge cases, complexity"]
    Bottleneck -.->|"no idea?"| Stuck["Stuck protocol"]
    Stuck -.-> Bottleneck
    Verify -.->|"bug found"| Implement
```

The output of each step should be a **visible artefact**, not just a thought:

```mermaid
flowchart LR
    Wording["wording + constraints"] --> Contract["decoded contract<br/>inputs · answer · guarantees"]
    Contract --> BruteForce["brute-force trace<br/>where is work repeated?"]
    BruteForce --> Invariant["improved invariant<br/>what state is sufficient?"]
    Invariant --> Variables["Kotlin variables<br/>that represent the state"]
    Variables --> Trace["trace table<br/>state before/after each step"]
    Trace --> Check{"matches expected<br/>result + edge cases?"}
    Check -->|no| Variables
    Check -->|yes| Complexity["final time + space<br/>with justification"]
```

> 💡 **Why brute force first, always.** (1) You have *something* if time runs out.
> (2) It shows you understood the problem. (3) The faster method usually comes from
> asking what the slow one wastes, as it did with the step counts. (4) It gives you a
> trusted answer to test the fast version against.

> 🏭 **Where this is actually used.** This is literally how engineers approach an
> unfamiliar production bug: clarify the symptom, reproduce it the slow obvious
> way, find the bottleneck, argue the fix is correct, then verify with a trace
> and edge cases.

> 📖 **Go deeper:** [03 · Complexity Analysis](03-complexity-analysis.md) ·
> [21 · Pattern Recognition](21-pattern-recognition.md) ·
> [23 · Mock Interview Playbook](23-mock-interview-playbook.md)

---

<a id="step-1-clarify-3-5-min"></a>
## Step 1 — Clarify (3-5 min)

Never start solving the problem in front of you. Start solving the problem
*after* you've pinned down what it is.

### The checklist

| Category | Ask |
|----------|-----|
| **Input shape** | Type? Nested? Is it sorted? Can it be empty or null? |
| **Size** | What's the largest n? (It tells you the slowest method you can still afford. See [21](21-pattern-recognition.md#-the-constraint-table)) |
| **Values** | Range? Negatives? Zeros? Duplicates? Whole numbers or decimals? Only English letters, or any language's characters (Unicode)? |
| **Output** | Return the value, the index, the count, or the actual object? What if there are ties? |
| **Behaviour** | What on invalid input — throw, return a special value such as −1, or "assume valid"? |
| **Guarantees** | Is a solution guaranteed to exist? Is the answer unique? |
| **Constraints on you** | Can I mutate the input? Memory limit? Is it a stream (single pass)? |

### Scripts you can say verbatim

> *"Before I start — can I confirm the input is an array of 32-bit integers, and
> that it may contain duplicates and negatives?"*
>
> *"What's the maximum size of n? … 10⁵, so comparing all pairs would be about
> 5 billion steps. I need something much closer to a single pass."*
>
> *"If there are multiple valid answers, should I return any one of them, or is
> there a tie-break rule?"*
>
> *"Am I allowed to modify the input array? That may let me save space."*
>
> *"Let me restate the problem to make sure I have it: given …, I need to return …
> Is that right?"*

The last one, **restating the problem in your own words**, is the most useful. It
catches misunderstandings while they are still free to fix.

### Then write down 2–3 examples

Write a small example and its expected output. Then write an **edge case** — an
input at a boundary (empty, one element, already sorted, all duplicates). This
takes 30 seconds and it:

- catches misunderstandings the restatement missed,
- gives you a dry-run vehicle for Step 6,
- often *reveals the pattern* — many problems become obvious once you see
  input → output on paper.

> ⚠️ **The size constraint is not small talk.** `n ≤ 20` and `n ≤ 10⁶` are two
> entirely different problems even with identical statements. If the interviewer
> doesn't volunteer it, ask.

### Reusable question-decoding box

Fill this before naming a pattern. Unknowns stay as questions; do not silently
invent guarantees.

| Decode field | What to write |
|---|---|
| **Given inputs** | Types, shape, ordering, mutability, value ranges |
| **Expected answer** | Exact return value, tie rule, and one tiny input → output |
| **Constraints / guarantees** | Maximum sizes, negatives/duplicates, existence, uniqueness |
| **Clues in the wording** | Words such as *contiguous* (next to each other, no gaps), *sorted*, *in place* (reuse the input's memory), *smallest value that works* |
| **Target complexity** | The slowest credible bound implied by the largest constraint |
| **First safe move** | A correct baseline or tiny manual trace—not a guessed pattern |

> **Copyable form:** `Inputs → Answer → Guarantees → Clues → Target → First move`.
> If one cell is blank, that is usually the next **clarifying question** — one
> that pins down the spec, not a request for the algorithm.

> 📖 **Go deeper:** [23 · Clarifying-question checklist](23-mock-interview-playbook.md#3-the-clarifying-question-checklist) ·
> [21 · Constraint table](21-pattern-recognition.md#-the-constraint-table)

---

<a id="step-2-lay-out-a-brute-force-2-4-min"></a>
## Step 2 — Lay out a brute force (2-4 min)

State the **brute force** — the slow-but-always-right idea you could code in two
minutes — even if it's embarrassing. Then state its complexity. Then say you'll
improve it.

> *"The brute force is to check every pair, which is O(n²) time and O(1) space.
> That's clearly too slow for n = 10⁵, so let me look for something better — but I
> wanted to establish a correct baseline first."*

**How to find a brute force when nothing is obvious:**

| Problem smell | Brute force |
|---|---|
| Find a pair/triple with a property | Nested loops over all pairs/triples |
| Find the best subarray/substring | All O(n²) start/end pairs, evaluate each |
| Find the best subset/arrangement | Enumerate all 2ⁿ subsets or n! orderings (recursion) |
| Can I get from A to B? | From A, visit every neighbour, then their neighbours, keeping a set of places already visited ([chapter 13](13-graphs-fundamentals.md)) |
| List every valid path | Try each next step in turn, never revisiting a place already on the current path, and undo it afterwards ([chapter 15](15-recursion-and-backtracking.md)); there may be a huge number of paths |
| Find a minimum/maximum value X | Try every candidate X and test feasibility |
| Answer q queries | Answer each query independently from scratch |

Between them, those rows cover most interview problems, so you will nearly always have
*something* correct to say. (`2ⁿ` counts the ways to choose or not choose each of `n`
items; `n!` is `n × (n − 1) × … × 1`, the number of orders you can put them in.) Each
row is also where the faster solution comes from, which is the next step.

> 📖 **Go deeper:** [21 · From brute force to optimal](21-pattern-recognition.md#-from-brute-force-to-optimal)

---

<a id="step-3-expose-the-bottleneck-the-optimisation-engine"></a>
## Step 3 — Expose the bottleneck (the optimisation engine)

This is the step that looks like magic from outside. The **bottleneck** is the operation
that accounts for most of the running time. Most improvements are one of a small set of
upgrades, and each goes with a particular kind of waste.

Ask exactly one question:

> ### 🔑 *"What work is my brute force repeating or throwing away?"*

### A beginner-safe optimisation procedure

Do not jump from “too slow” to a pattern name. Use the same five steps every time. On the
step-count example they look like this:

1. **Name the repeated operation.** “For every run, I add `days` readings from scratch.”
2. **Count how often it repeats.** There are `n − days + 1` runs of `days` additions
   each, so at most `n × days`.
3. **Ask what you would need to remember to make it cheap.** The previous run's total.
4. **Compare realistic ways to do that.** Adjusting one running total needs a single
   extra variable. Storing the total of everything before each day
   ([prefix sums, chapter 04](04-arrays-and-strings.md#prefix-sums-1d)) also works and
   would allow runs of *different* lengths, but needs an array.
5. **State why it is safe, and the new cost, before coding.** If you cannot explain why
   the information you threw away is never needed, the idea is not ready.

Step 3 is where the thinking happens. If you are stuck there, ask it backwards: *if I
could have the answer to one question for free at each step, which question would I
choose?* Then look for the structure that answers that question cheaply. For the run
total the question was "what is the sum of the days I already know?". For the duplicate
IDs in the [README](README.md) it was "have I seen this value?".

### Say it out loud

> *"The brute force recomputes the sum of every window from scratch — that's the
> waste. Consecutive windows of `k` days differ by only two elements, so I can slide: add the
> incoming element, subtract the outgoing one. That takes each window from O(k) to
> O(1), so the whole thing becomes O(n)."*

Notice the order: **waste → observation → mechanism → new cost.** An interviewer can write
that down almost word for word.

### Get buy-in before coding

> *"So my plan is to keep one running total and slide it, O(n) time and O(1) space.
> Does that sound reasonable, or would you like me to explore a different
> direction before I start coding?"*

This costs 5 seconds and can save you 15 minutes of coding the wrong thing. It also
gives a well-disposed interviewer a natural moment to nudge you.

### Reference: which waste goes with which tool

These two tables name tools from the whole guide. On a first reading, look only at the
first four rows of the first one. Return as you finish each chapter: by the end, each row
should remind you of a problem you have solved.

<details>
<summary><b>Table 1 — the waste, the upgrade, and what it saves</b></summary>

`k` is a window length or a number of items wanted, `q` a number of queries, `R` the size
of a range of candidate answers, `L` a word length, and `log` is explained in
[chapter 03](03-complexity-analysis.md#logarithms-how-many-times-can-you-halve-it).

| The waste in the brute force | The upgrade | Cost change | Chapter |
|---|---|---|---|
| Re-scanning for "have I seen this value?" | **Hash set / map** | O(n²) → O(n) | [05](05-hashing.md) |
| Re-scanning a **sorted** array for a partner | **Two pointers** | O(n²) → O(n) | [06](06-two-pointers-and-sliding-window.md) |
| Recomputing overlapping window sums/counts | **Sliding window** | O(n·k) → O(n) | [06](06-two-pointers-and-sliding-window.md) |
| Recomputing range sums from scratch | **Prefix sums** | O(n·q) → O(n + q) | [04](04-arrays-and-strings.md) |
| Repeatedly finding the min/max of a set | **Heap** | O(n·k) → O(n log k) | [12](12-heaps-and-priority-queues.md) |
| Repeatedly finding the max in a *window* | **Monotonic deque** | O(n·k) → O(n) | [09](09-stacks-and-queues.md) |
| Repeatedly scanning right for "next bigger" | **Monotonic stack** | O(n²) → O(n) | [09](09-stacks-and-queues.md) |
| Solving the same subproblem again and again | **Memoisation → dynamic programming (DP)** | often exponential → number of *different* subproblems × work for each | [17](17-dynamic-programming.md) |
| Trying every candidate answer in a **monotone** space (once true, it stays true) | **Binary search on the answer** | O(n·R) → O(n log R) | [07](07-binary-search.md) |
| Comparing every element against every other | **Sort first** | O(n²) → O(n log n) | [08](08-sorting-and-intervals.md) |
| Exploring branches that can't possibly win | **Pruning / branch & bound** | huge constant factor | [15](15-recursion-and-backtracking.md) |
| Re-deriving group membership | **Union-Find** | for `n` items and `m` merges or questions: O(n·m) → almost O(n + m) | [20](20-advanced-data-structures.md) |
| Re-walking string prefixes | **Trie** | O(n·L) lookups → O(L) | [20](20-advanced-data-structures.md) |
| Range queries **with updates** | **Segment tree / Binary Indexed Tree (BIT)** | O(n) per op → O(log n) | [20](20-advanced-data-structures.md) |
| Making a choice you can prove you'll never regret | **Greedy** | often exponential → one sort plus one pass | [16](16-greedy.md) |

</details>

<details>
<summary><b>Table 2 — when to prefer each tool, and how it goes wrong</b></summary>

| Repeated work | Keep this state | Prefer it when | Alternative | Main pitfall |
|---|---|---|---|---|
| Membership / complement lookup | hash set or map | Order is not needed; average O(1) lookup is acceptable | sort + scan | Losing original indices by sorting |
| Work on one moving contiguous range | sliding-window counts/sum | Adding/removing an endpoint updates state cheaply | prefix sums for fixed ranges | Using it when negatives destroy monotonic shrink/grow logic |
| Many immutable range queries | prefix sums | Data does not change between queries | segment tree/BIT for updates | Off-by-one without a leading-zero prefix |
| Repeated min/max | heap | Need the best item under insertions; O(log n) is enough | monotonic deque for window extrema | Assuming removal of an arbitrary heap item is O(log n) |
| Next greater/smaller or window extreme | monotonic stack/deque | Dominated items can never become useful again | heap | Popping without stating why the item is permanently useless |
| Same state solved repeatedly | memoisation / DP | The answer is built from overlapping smaller states | backtracking without caching | Memoising an incomplete state key |
| First feasible value in an ordered answer space | binary search on the answer | Feasibility changes only once from false to true | linear scan of candidates | Searching without proving monotonicity |
| Connectivity changes | Union-Find | Operations merge groups and ask whether items are connected | DFS/BFS per query | Using it when edges must be deleted |
| Prefix-based string lookup | trie | Many keys share prefixes | hash set for whole-key lookup | Paying large memory overhead for a small data set |
| Choice search | greedy or pruning | A choice can be proved safe, or a branch can be proved hopeless | DP/backtracking | Calling a heuristic “greedy” without an exchange/invariant proof |

</details>

> 📖 **Go deeper:** [21 · From brute force to optimal](21-pattern-recognition.md#-from-brute-force-to-optimal) ·
> [03 · Reading constraints backwards](03-complexity-analysis.md#8-reading-constraints-backwards)

---

<a id="step-4-argue-correctness-1-3-min"></a>
<a id="step-4--argue-correctness-13-min"></a>
## Step 4 — Argue correctness (1-3 min)

Few candidates do this without being asked, and it is often what an interviewer probes
next. You do not need a formal proof. You need one or two sentences saying *why* the
shortcut cannot miss the answer. For the step counts it was: "`total` is always exactly
the current run, and I look at every run."

**How to build one.** Go through these five checks:

1. **State the invariant in plain language.** An **invariant** is a fact that
   stays true before and after every iteration. Name it.
2. **Check the start.** Why is it true before any work?
3. **Check one update.** Why does each branch preserve it?
4. **Connect it to the answer.** When the loop stops, why does the invariant imply
   the returned value is exactly right?
5. **Try to break it.** Use the smallest awkward case: duplicates, all negatives,
   one item, or an answer at a boundary.

**Example.** You must find two positions in an unsorted list whose values add to `target`.
You walk along the list keeping a map called `seen`, from each earlier value to its
position, and at each value you look up `target − value`. The invariant is “`seen` contains exactly
the earlier values.” It starts empty, inserting after the lookup preserves it, and
a found complement uses two different indices. Inserting before looking up would
break the proof when `target = 2 × value`, because the current element could match itself.

<details>
<summary><b>Reference: the sentence each technique needs</b> (come back as you learn them)</summary>

| Technique | The sentence you need |
|---|---|
| **Two pointers** | "On sorted input, if the sum is too small, moving the left pointer right is the only move that can increase it; if the sum is too large, moving the right pointer left is the only move that can decrease it." |
| **Sliding window** | "For this monotone validity rule, once the window is invalid, growing it cannot repair it, so shrinking is safe." |
| **Binary search on answer** | "Feasibility is monotone: if capacity `capacity` works, every `largerCapacity > capacity` also works. So the feasible set is a suffix and I can binary search its boundary." |
| **Greedy** | "An **exchange argument** is a swap-proof: given any optimal solution, I can swap in my greedy choice without making it worse — so a greedy-optimal solution exists." |
| **DP** | "The optimal solution for `i` uses an optimal solution for a smaller index — optimal substructure — and the same subproblems recur, so memoising is both correct and efficient." |
| **BFS shortest path** | "In an unweighted graph, or when every edge has equal cost, BFS visits nodes in non-decreasing distance order, so the first time I reach a node is via a shortest path." |
| **Dijkstra** | "With non-negative weights, once a node is popped with the smallest tentative distance, no later path can improve it." |
| **Monotonic stack** | "The stack holds indices with monotone values (increasing for next-smaller, decreasing for next-greater); anything popped has just found its answer and can never be an answer for anything later." |
| **Heap for top-k** | "The min-heap's root is the smallest of the current best k; anything smaller than it can never be in the final k." |

</details>

> 🎤 **A follow-up to expect:** *"How do you know that's
> correct?"* If you have already answered it unprompted, you have converted a
> potential stumble into a strong signal.

⚠️ **This step is also your bug filter.** If you can't articulate why the approach
is correct, there is a real chance it isn't. Be most careful with a **greedy** method, one
that takes what looks best at each step and never reconsiders. Before committing, spend 30
seconds trying to break it with a small input. See [16 · Greedy](16-greedy.md).

> 📖 **Go deeper:** [16 · Greedy](16-greedy.md) ·
> [07 · Binary search on the answer](07-binary-search.md#binary-search-on-the-answer)

---

<a id="step-5-realise-the-code-15-20-min"></a>
## Step 5 — Realise the code (15-20 min)

### Rules for interview-quality code

1. **Declare your variables with meaning.** `left`, `right`, `windowSum`,
   `characterCount` — never `i2`, `tmp3`, `flag`.
2. **Handle the guard clauses first.** Empty input, single element, null. Get them
   out of the way at the top so the main logic is clean.
3. **Extract helpers rather than nesting deeply.** *"I'll assume a helper
   `isValid(window)` and implement it right after"* is a perfectly good move, and
   reads as senior.
4. **Write the loop skeleton before the body.** Structure first, details second.
5. **Narrate while typing** — but at a lower intensity than while designing.
   *"Now I expand the right edge and update the count…"*
6. **Don't optimise prematurely.** Correct and readable beats clever. If there's a
   micro-optimisation, mention it verbally instead of obscuring the code.
7. **Finish.** An almost-complete elegant solution scores worse than a complete
   plain one.

### Bad vs good — the same algorithm

The task here: find the length of the longest stretch of a string that uses at most a
given number of *different* characters. In `"eceba"` with a limit of 2 the answer is 3, for
`"ece"`. The method is a stretch with two moving ends: take in one character on the right,
and while there are too many different characters, let go of characters on the left. A map
holds how many of each character are inside; a character whose count reaches zero is removed
from the map, so the map's size is the number of different characters. (The limit is assumed to be
zero or more, and "character" means one Kotlin `Char`.) Read both versions and see how long it takes
you to check each one.

```kotlin
// 👎 Correct, but hard to follow — the interviewer can't verify it in their head
fun f(s: String, k: Int): Int {
    var a = 0; var b = 0; var c = 0
    val m = HashMap<Char, Int>()
    while (b < s.length) {
        m[s[b]] = (m[s[b]] ?: 0) + 1
        while (m.size > k) {
            m[s[a]] = m[s[a]]!! - 1
            if (m[s[a]] == 0) m.remove(s[a])
            a++
        }
        c = maxOf(c, b - a + 1); b++
    }
    return c
}
```

```kotlin
// 👍 Same algorithm, same complexity — but self-documenting
fun longestSubstringWithDistinctLimit(text: String, distinctLimit: Int): Int {
    if (distinctLimit == 0 || text.isEmpty()) return 0

    val countInWindow = HashMap<Char, Int>()
    var left = 0
    var bestLength = 0

    for (right in text.indices) {
        // 1. Expand: bring text[right] into the window.
        countInWindow[text[right]] = countInWindow.getOrDefault(text[right], 0) + 1

        // 2. Shrink while the window violates the "at most distinctLimit distinct" rule.
        while (countInWindow.size > distinctLimit) {
            val leaving = text[left]
            countInWindow[leaving] = countInWindow[leaving]!! - 1
            if (countInWindow[leaving] == 0) countInWindow.remove(leaving)
            left++
        }

        // 3. The window is now valid — record it.
        bestLength = maxOf(bestLength, right - left + 1)
    }
    return bestLength
}
```

The second version takes a little longer to type. In return the interviewer can check it
by reading, and so can you, which is what Step 6 needs.

`?:` is Kotlin for "if this is null, use the default"; `!!` means "this key is
present — crash if I am wrong." `getOrDefault` is the same idea with a named
default. `text.indices` is `0 until text.length` (it excludes the end).

> 📖 **Go deeper:** [23 · Writing interview-quality code](23-mock-interview-playbook.md#4-writing-interview-quality-code) ·
> [Kotlin collections](https://kotlinlang.org/docs/collections-overview.html)

---

<a id="step-6-verify-5-7-min"></a>
## Step 6 — Verify (5-7 min)

**Never say "I'm done".** Say *"let me trace through an example"*. Finding your own
bug is a strong positive signal; having the interviewer find it is a negative one.

### The dry-run table

A **dry run** is a trace: walk the code on a tiny input, updating every variable
each step. Write it down — in a shared editor, as a comment block.

**Dry run** on `text = "eceba"`, `distinctLimit = 2`, using the 👍 names (`right`, `left`,
`countInWindow`, `bestLength`). Each row is the state *after* the inner `while`:

| right | window | countInWindow | left | bestLength |
|-------|--------|---------------|------|------|
| 0 | `e` | {e:1} | 0 | 1 |
| 1 | `ec` | {e:1, c:1} | 0 | 2 |
| 2 | `ece` | {e:2, c:1} | 0 | 3 |
| 3 | `eceb` → `eb` | {e:1, b:1} | 2 | 3 |
| 4 | `eba` → `ba` | {b:1, a:1} | 3 | 3 |

At `right = 3`, adding `b` makes three distinct characters, so the inner `while`
drops `e` then `c` and leaves `"eb"`. At `right = 4` it drops `e` and leaves
`"ba"`. Answer: **3** (`"ece"`). ✅

### The edge-case checklist

| Category | Cases |
|---|---|
| **Size** | empty, one element, two elements, maximum size |
| **Values** | all identical, all distinct, negatives, zeros, `Int.MAX_VALUE` |
| **Structure** | already sorted, reverse sorted, all duplicates |
| **Trees/graphs** | null root, single node, skewed chain, disconnected, self-loop, cycle |
| **The answer** | no valid answer exists, multiple valid answers, answer at the boundary |
| **Arithmetic** | overflow in a sum or a midpoint, division by zero, negative modulo |

### When you can run code: compare with the brute force

A hand trace checks the cases you thought of. When you are practising, or at work, you can
also check the ones you did not. Keep the slow version, generate thousands of *small*
random inputs, and stop at the first disagreement. This is called **stress testing**. (The two
functions are repeated here, without their input checks, so that the block runs on its own.)

```kotlin
import kotlin.random.Random

fun bestRunSlow(steps: IntArray, days: Int): Long =
    (0..steps.size - days).maxOf { start -> (0 until days).sumOf { steps[start + it].toLong() } }

fun bestRun(steps: IntArray, days: Int): Long {
    var total = 0L
    for (day in 0 until days) total += steps[day]
    var best = total
    for (joining in days until steps.size) {
        total += steps[joining].toLong() - steps[joining - days]
        best = maxOf(best, total)
    }
    return best
}

fun main() {
    val random = Random(seed = 1)
    repeat(100_000) {
        val steps = IntArray(random.nextInt(1, 7)) { random.nextInt(-3, 4) }
        val days = random.nextInt(1, steps.size + 1)
        check(bestRun(steps, days) == bestRunSlow(steps, days)) { "${steps.toList()}, days=$days" }
    }
    println("no disagreement found")
}
```

Three choices make it effective. The arrays are short, so a failing case is small enough
to trace by hand. The values come from a tiny range that includes negatives and zero, so
repeats and ties happen constantly. The seed is fixed, so a failure can be reproduced. To
see it work, start `best` at `0L` instead of `total`: it fails almost at once on an array
of negative numbers, a case that is easy to forget by hand.

Passing does not prove the code is right. It makes a mistake on inputs *like these* unlikely.
Invalid input, overflow and speed each need a test of their own.

### Close with complexity, unprompted

For the two-ended method above, a good closing statement sounds like this:

> *"Time is O(n): each of `left` and `right` moves forward at most n times, so
> despite the nested while loop each character is added once and removed at most once.
> That is an **amortised** bound — some iterations do more work, but the total
> across all of them is still O(n). Space is O(k) (where k = distinctLimit) for the map — at most k+1
> keys at any moment."*

⚠️ **Justify, don't just assert.** "O(n)" is a claim; "each pointer moves forward at
most n times" is the reasoning that earns the point.

> 📖 **Go deeper:** [06 · Why a nested while is still O(n)](06-two-pointers-and-sliding-window.md#-amortised-analysis-why-a-nested-while-is-still-on) ·
> [03 · Amortised analysis](03-complexity-analysis.md#6-amortised-analysis)

---

## The stuck protocol

You will get stuck. What matters is having a next thing to do. Work down this
list, out loud. It names tools from later chapters; until you know them, steps 1–3 and 6
are the ones to use.

```mermaid
flowchart TD
    Stuck["Stuck"] --> Constraints["1. Re-read the constraints<br/>What complexity is implied by size?"]
    Constraints --> Example["2. Do a tiny example by hand<br/>size=3. What did I actually DO?"]
    Example --> Simplify["3. Solve an easier version<br/>sorted? no duplicates? limit=1? size small?"]
    Simplify --> Category["4. Name the category<br/>optimise? count? search? construct? decide?"]
    Category --> Toolbox["5. Walk the toolbox<br/>hash · sort · 2-ptr · BS · heap · stack ·<br/>DFS/BFS · DP · greedy · bits"]
    Toolbox --> BruteForce["6. Brute force it and<br/>attack the waste"]
    BruteForce --> Hint["7. Ask for a hint<br/>— specifically"]
```

- **1. Re-read the constraints.** `n ≤ 20` suggests trying every combination. `n ≤ 10⁵`
  suggests sorting or a single pass. `1 ≤ nums[i] ≤ n` suggests using values as array
  positions. The limits often tell you which solution was intended — see the table in
  [21 · Pattern Recognition](21-pattern-recognition.md).
- **2. Do a tiny example by hand, then introspect.** Solve size = 3 or size = 4 manually,
  then ask: *"what did I just do, exactly?"* You have already carried out some procedure;
  your job is to describe it precisely enough to code.
- **3. Solve an easier version.** What if the array were sorted? What if there were no
  duplicates? What if limit = 1? What if it were a tree instead of a graph? Solving the
  easy version usually reveals the structure, and the general case is often the easy
  case plus one adjustment.
- **4. Name the category.** *Optimise* (min/max) → greedy, DP, or binary search on the
  answer. *Count the ways* → DP or combinatorics. *Find/search* → hashing, binary
  search, BFS/DFS. *Construct* → greedy or backtracking. *Decide (yes/no)* → often a
  feasibility check inside a binary search.
- **5. Walk the toolbox out loud.** Ten seconds each: *"Would sorting help? Would a
  hash map help? Is there a monotone quantity I could binary search on? Is this
  secretly a graph?"* It also lets the interviewer see where you are and nudge you.
- **6. Brute force it and attack the waste.** Fall back to Steps 2–3. It always
  produces *something*.
- **7. Ask for a hint — specifically.** Not *"I'm stuck"*, but:

> *"I've established the O(n²) approach and I believe the bottleneck is the repeated
> max query over the window. I'm considering either a heap or a monotonic deque. Am
> I looking in the right area?"*

That question demonstrates progress, self-awareness and a hypothesis. It reads as
*collaboration*, which is one of the things being measured.

> ⚠️ **Don't go silent.** Thirty seconds of silence is fine for thinking; ninety is
> not. If you need to think, say so: *"Give me twenty seconds to think about the
> data structure here."* Then actually think.

> 📖 **Go deeper:** [21 · Constraint table](21-pattern-recognition.md#-the-constraint-table) ·
> [23 · Asking for a hint](23-mock-interview-playbook.md#asking-for-a-hint-gracefully)

*The next two sections run all six steps on full interview problems. If this is your first
time through the guide, you can go to the [one-page summary](#the-one-page-summary) and
[check yourself](#check-yourself), and return here after chapters 07 and 09.*

---

## The framework end-to-end on a real problem

**Problem (paraphrased):** given an integer array `numbers` and an integer `windowSize`, return
the maximum value in every contiguous window of size `windowSize`, as an array.

**Expected result:** `[1,3,-1,-3,5,3,6,7]`, `windowSize = 3` → `[3,3,5,5,6,7]`.

It looks like the step-count problem, and the first idea is to reuse that trick. It does
not work: when a value leaves a *sum* you can subtract it, but when the largest value
leaves a window, the old maximum tells you nothing about what the new one is. So we need
to remember something else.

> 🌍 **Real-world framing:** Imagine tracking the peak CPU load over a rolling 3-minute
> monitoring window. When a new spike of `5` arrives, any older, smaller reading still
> inside the 3-minute window can never become the peak again—so you can discard it
> immediately instead of rescanning the whole window.

| Question decoding | Extracted information |
|---|---|
| **Given inputs** | `IntArray numbers`, integer `windowSize`; order matters |
| **Expected answer** | One maximum per length-`windowSize` contiguous window; output length `n-windowSize+1` |
| **Constraints / guarantees** | `1 ≤ windowSize ≤ n`, negatives allowed, `n ≤ 10⁵` |
| **Clues** | *contiguous windows*, adjacent windows overlap, repeatedly need a maximum |
| **Target complexity** | Scanning every window, O(n·k) where `k` is the window size, is too slow. O(n) is best; O(n log n), a little more than O(n), would pass |
| **First safe move** | Enumerate each window and scan it for a maximum |

### C — Clarify

> *"Can `windowSize` be larger than the array length? … Assume 1 ≤ windowSize ≤ n. Can values be
> negative? … Yes. What's the max n? … 10⁵ — so O(n²) is out, I need roughly
> O(n log n) or O(n). Output is an array of length n − windowSize + 1, correct?"*

Example: `numbers = [1,3,-1,-3,5,3,6,7]`, `windowSize = 3` → `[3,3,5,5,6,7]`.

### L — Lay out a brute force

> *"For each of the n − windowSize + 1 windows, scan its windowSize elements for the max. That's
> O(n·k). The worst case is a window of about half the array: with n = 10⁵ that is about
> 50,000 windows of 50,000 elements, 2.5×10⁹ steps, far too slow. But it's correct, so
> it's my baseline."*

### E — Expose the bottleneck

> *"The waste is obvious: consecutive windows overlap in windowSize − 1 elements, and I
> rescan all of them. I need the max of a set that changes by one insertion and one
> deletion per step."*

Before choosing a structure, look at which values could still matter. Take the window
`1, 3, -1`. The `1` arrived before the `3` and is smaller. Every later window that still
contains the `1` also contains the `3`, because the `3` leaves later. So the `1` is never
needed again, and you can forget it. (If the two were equal, the older one would be just as
unnecessary: the newer one gives the same maximum for longer.) The `-1` is different: it is smaller than the
`3` but will still be there after the `3` has gone, so it must be kept.

The rule: **an element is useless as soon as a newer element at least as large arrives.**
What survives is a list in arrival order whose values get smaller and smaller, and its
first entry is the current maximum. We remove from both ends of that list: useless values
from the back, and expired ones from the front. A list that allows cheap adding and
removing at both ends is called a **deque** (say "deck"; short for double-ended queue).
Because its values only go down, this one is called a *monotonic* deque.

Said aloud in an interview, including the alternative (a **heap** is a structure that
always hands you its largest or smallest item; see [chapter 12](12-heaps-and-priority-queues.md)):

> *"Option A: a max-heap. Insert is O(log n), but removing the outgoing element is
> O(n) in a binary heap — unless I use lazy deletion and only pop stale entries from
> the top, which gives O(n log n). That would pass."*
>
> *"Option B: a monotonic deque. Here's the observation — **if `numbers[earlier] ≤ numbers[later]`
> and `earlier < later`, then `numbers[earlier]` is never needed in any window that contains
> `later`**, because `later` is in every future window that `earlier` is in, and it's at least as
> big. So `numbers[earlier]` is permanently useless and I can discard it. That leaves a deque
> of indices whose values are strictly decreasing, and the front is always the
> window max. O(n)."*

### A — Argue correctness

> *"Invariant: the deque holds indices from the current window, in increasing index
> order, with strictly decreasing values, and every index still inside the window that I dropped early
> has a newer value at least as large in the deque. The front is therefore the maximum of the
> window. It's maintained because (a) I pop from the back anything ≤ the incoming
> value — by the observation above those are never needed again — and (b) I pop
> from the front any index that has fallen out of the window. Every index is pushed
> once and popped at most once, so the total work is O(n) amortised."*

*Buy-in:* *"I'll go with the deque — O(n) time, O(k) space (where k = windowSize). Sound good?"*

### R — Realise the code

```kotlin
fun maxSlidingWindow(numbers: IntArray, windowSize: Int): IntArray {
    require(windowSize in 1..numbers.size) { "window must fit inside the array" }

    val result = IntArray(numbers.size - windowSize + 1)
    // Holds INDICES, values strictly decreasing front → back.
    val deque = ArrayDeque<Int>()

    for (index in numbers.indices) {
        // 1. Drop indices that have slid out of the window.
        if (deque.isNotEmpty() && deque.first() <= index - windowSize) {
            deque.removeFirst()
        }

        // 2. Drop back elements that can never be a maximum again.
        while (deque.isNotEmpty() && numbers[deque.last()] <= numbers[index]) {
            deque.removeLast()
        }

        deque.addLast(index)

        // 3. Once the first full window exists, the front is its maximum.
        if (index >= windowSize - 1) {
            result[index - windowSize + 1] = numbers[deque.first()]
        }
    }
    return result
}
```

**Code-to-state walkthrough.**

- `deque` stores **indices**, not values, because expiry depends on position.
- The front-removal block restores the *inside the current window* part of the
  invariant before the new answer is read.
- The back-removal loop discards dominated candidates. For example, when `5`
  arrives at index `4`, index `1` expires from the **front** first. Then indices
  `3` and `2` are dominated by `5` and are popped from the **back**.
- After `deque.addLast(index)`, values are decreasing front → back. Therefore
  `numbers[deque.first()]` is the current maximum, and
  `index - windowSize + 1` is exactly its output slot.

`// Java note:` use `java.util.ArrayDeque<Integer>` with
`peekFirst/pollFirst/peekLast/pollLast/offerLast`. Kotlin's `kotlin.collections.ArrayDeque`
uses `first()/removeFirst()/last()/removeLast()/addLast()`.

### V — Verify

`numbers = [1,3,-1,-3,5,3,6,7]`, `windowSize = 3`:

| index | numbers[index] | pops | deque indices (values) | output |
|---|---------|------|------------------|--------|
| 0 | 1 | — | [0] (1) | — |
| 1 | 3 | back 0 | [1] (3) | — |
| 2 | −1 | — | [1,2] (3,−1) | **3** |
| 3 | −3 | — | [1,2,3] (3,−1,−3) | **3** |
| 4 | 5 | front 1; back 3,2 | [4] (5) | **5** |
| 5 | 3 | — | [4,5] (5,3) | **5** |
| 6 | 6 | back 5,4 | [6] (6) | **6** |
| 7 | 7 | back 6 | [7] (7) | **7** |

Output `[3,3,5,5,6,7]` ✅

**Edge cases:** `windowSize = 1` → deque never holds more than one useful index, output equals
the input ✅. `windowSize = n` → one window, the deque converges to the global max ✅. All
equal values → the `<=` in the back-pop keeps only the newest index, still correct ✅.
An empty array or a window longer than the array is rejected by `require`; ask
what the interviewer wants there ✅.

**Complexity:** *"O(n) time — each index is added to the deque exactly once and
removed at most once, so the inner while loop is amortised O(1). O(k) space for the
deque, plus the O(n − k + 1) output which is required."*

> 📖 **Go deeper:** [09 · Monotonic deque](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum) ·
> [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/) ·
> [03 · Amortised analysis](03-complexity-analysis.md#6-amortised-analysis)

---

## Second example: when the first idea is wrong

The framework's real value shows when your first idea *fails*. This is the more
realistic interview and the one nobody practises.

**Problem (paraphrased):** given an array of positive integers `weights` (packages
in order) and `days`, find the minimum ship capacity such that all packages ship
within `days` days, shipping in the given order.

**Expected result:** `weights = [1,2,3,1,1]`, `days = 2` → minimum capacity `5`: day one
carries `1 + 2`, day two carries `3 + 1 + 1`.

> 🌍 **Real-world framing:** You are booking a cargo ship for a fixed conveyor belt of
> parcels. If a ship with capacity `10` can clear the belt in 4 days, a larger ship with
> capacity `11` or `12` can definitely clear it in 4 days too—that one-way
> behaviour is what we will use.

| Question decoding | Extracted information |
|---|---|
| **Given inputs** | Positive package weights in fixed order; number of available days |
| **Expected answer** | The smallest integer capacity that finishes on time |
| **Constraints / guarantees** | Contiguous daily loads, no reordering; `n` around `5×10⁴` |
| **Clues** | *minimum feasible value* and increasing capacity can only help |
| **Target complexity** | A few dozen simulations is fine; one simulation per possible capacity is not |
| **First safe move** | Simulate shipping for one proposed capacity, then try all capacities |

### C — Clarify

> *"Order is fixed, so I'm partitioning the array into at most `days` contiguous groups.
> Weights are positive. n up to ~5×10⁴. Capacity must be at least the largest single
> weight, or that package can never ship."*

### L — Brute force

> *"Try every capacity from `max(weights)` up to `sum(weights)`, and for each one
> simulate greedily in O(n). That's O(n × sum) — way too slow, but correct."*

### First idea — and why it fails

> *"My instinct is to split the packages into equally sized groups. But the groups
> must be contiguous and package weights are uneven. Counterexample:
> `[1,1,1,1,10,1]`, `days = 2`:"*

| Split | Day loads | Capacity |
|-------|-----------|----------|
| 3 + 3 packages | `[1,1,1]` and `[1,10,1]` | 12 |
| After the 4th package | `[1,1,1,1]` and `[10,1]` | **11** |

> *"Balancing the *number* of packages is not an optimisation rule — the equal
> split is worse. I will keep greedy only as the feasibility check for a
> **fixed** capacity, where I can prove it."*

**That rejection is worth points.** Naming the dead end *with a counterexample*
is a positive signal. Silently guessing and hoping is not.

### E — Expose the bottleneck

Write out what the brute force finds on the example, with `days = 2`:

| Capacity | Loads per day | Days needed | Within 2 days? |
|---:|---|---:|---|
| 3 | `1+2`, `3`, `1+1` | 3 | no |
| 4 | `1+2`, `3+1`, `1` | 3 | no |
| 5 | `1+2`, `3+1+1` | 2 | **yes** |
| 6 | `1+2+3`, `1+1` | 2 | yes |
| 7 | `1+2+3+1`, `1` | 2 | yes |
| 8 | everything | 1 | yes |

The last column says no, no, then yes for ever. After seeing "yes" at 6 there was no need
to test 7 or 8. So test one in the middle: a "yes" rules out everything larger as the
*smallest* answer, and a "no" rules out everything smaller. Each test removes half of what
is left. That is **binary search**, applied to possible answers rather than to an array.

> *"The brute force tries every capacity linearly. But notice: **if capacity `capacity`
> works, then any capacity larger than `capacity` also works** — more room can never
> require more days. So `canShip(capacity)` is a monotone boolean: false, false, …, false,
> true, true, … I don't need to scan it; I can binary search for the first `true`."*

### A — Argue correctness

> *"Two claims. First, monotonicity: take any schedule that works with some capacity. The very
> same schedule works with a larger one. So once a capacity is feasible, every larger one is, and
> binary search is valid. Second, `canShip` itself: loading each day until the next package
> would not fit is optimal for a fixed capacity, because after every day it has shipped at least
> as many packages as any other schedule could have. Search range is `[max(weights), sum(weights)]`."*

### R — Realise the code

```kotlin
fun shipWithinDays(weights: IntArray, days: Int): Long {
    require(weights.isNotEmpty() && weights.all { it > 0 } && days > 0)
    var low = weights.maxOrNull()!!.toLong() // can't be smaller than the heaviest package
    var high = weights.sumOf { it.toLong() } // one day: carry everything

    while (low < high) {             // converge on the FIRST feasible capacity
        val middle = low + (high - low) / 2 // overflow-safe midpoint
        if (canShip(weights, days, middle)) high = middle // middle works → answer ≤ middle
        else low = middle + 1                            // middle fails → answer > middle
    }
    return low                      // low == high == smallest feasible capacity
}

private fun canShip(weights: IntArray, days: Int, capacity: Long): Boolean {
    var daysUsed = 1
    var load = 0L
    for (weight in weights) {
        if (load + weight.toLong() > capacity) {  // start a new day
            daysUsed++
            load = 0L
            if (daysUsed > days) return false   // early exit
        }
        load += weight.toLong()
    }
    return true
}
```

**Code-to-state walkthrough.**

- `low` and `high` are not array indices: they delimit the remaining **answer
  values**. The invariant is that the minimum feasible capacity lies in
  `[low, high]`.
- `canShip` keeps only the state needed for one simulation: `load` on the current
  day and `daysUsed`. Starting a new day before overflow packs every day as far as
  possible.
- A feasible `middle` keeps `middle` in the search (`high = middle`) because it may be the
  first feasible value. An infeasible `middle` is discarded (`low = middle + 1`).
- At termination the interval contains one value. The monotonicity proof turns
  `low == high` from “search stopped” into “this is the minimum feasible capacity.”

### V — Verify

**Dry run** on the stated example `weights = [1,2,3,1,1]`, `days = 2`.
`low = 3` (heaviest package), `high = 8` (sum). Midpoint is `low + (high - low) / 2`.

| low | high | middle | canShip(middle)? | new range |
|----|----|-----|---------------|-----------|
| 3 | 8 | 5 | ✅ (2 days) | [3, 5] |
| 3 | 5 | 4 | ❌ (3 days) | [5, 5] |

`low == high == 5` ✅ — matches the table above after two simulations instead of three.
The saving grows with the range: a range of a million capacities needs about 20.

**Edge cases:** `days = 1` → `low` converges to `sum` ✅. `days ≥ n` → converges to
`max(weights)` ✅. Single package ✅. **Overflow:** `sum` of 5×10⁴ packages of weight
500 is 2.5×10⁷, so `Int` would be enough for those limits. The code uses `Long` so that it stays
correct if weights can reach 10⁹; say which limits you assumed.

**Complexity:** *"O(n log(sum − max + 1)) time — each check is O(n), and the number of
checks is how many times the range can be halved, which is what `log` means. O(1) extra space."*

> 📖 **Go deeper:** [07 · Binary search on the answer](07-binary-search.md#binary-search-on-the-answer) ·
> [07 · Overflow-safe midpoint](07-binary-search.md#overflow-safe-midpoint) ·
> [16 · Greedy](16-greedy.md)

---

## 🎤 How interviewers probe the framework itself

| Question | What they're testing | Good answer shape |
|---|---|---|
| *"Can you do better?"* | Whether you know your own bound | Name the current bottleneck, then either give the upgrade or argue a lower bound: *"any correct algorithm must read every element, so O(n) is optimal here."* |
| *"Why is that correct?"* | Depth vs memorisation | The invariant, in one sentence (Step 4) |
| *"What's the space complexity?"* | Completeness | Count every allocation, including the recursion stack |
| *"What if the input doesn't fit in memory?"* | Scaling instinct | Streaming, external sort, chunking, sketch structures |
| *"What if the data changes between questions?"* | Whether you notice that precomputed results go stale | A structure that supports updates, such as a segment tree ([20](20-advanced-data-structures.md)). If several *threads* are involved, that is a separate problem: say who owns the data, and use a lock or immutable snapshots |
| *"Would you change anything for production?"* | Judgement | Input validation, naming, tests, and *"I'd keep the O(n log n) version if it's clearer and n is small"* |

---

## The one-page summary

| Step | Say this | Produce this |
|------|----------|--------------|
| **C**larify | *"Let me restate the problem…"* + constraint questions | Precise spec + 2 examples |
| **L**ay out brute force | *"The obvious approach is … which is O(?)"* | A correct baseline |
| **E**xpose bottleneck | *"The waste is … so I'll use …"* | The optimised approach + new complexity |
| **A**rgue correctness | *"This is safe because …"* | The invariant + buy-in |
| **R**ealise | *"I'll write a helper for …"* | Clean, complete code |
| **V**erify | *"Let me trace an example…"* | Dry-run table + edge cases + complexity |

---

## Check yourself

Work these on paper. For each, write the brute force, name the repeated work, and say why
your improvement is safe.

1. You are given daily temperatures and asked, for many pairs of days `(a, b)`, for the sum
   of temperatures from day `a` to day `b`. The brute force adds them up for each question.
   What is repeated, and what would you store?
2. `bestRun` is changed to find the best run of *at least* `days` days. Does sliding one
   total still consider every candidate? If not, which candidates are missed?
3. You have unlimited coins worth `1, 3, 4` and want to make an amount with as *few* coins as
   possible. A friend's plan is "always take the largest
   coin that fits". Find an amount where it uses too
   many.
4. *(After reading the window-maximum example.)* Trace the deque for `[4, 2, 2, 1]` with window size 2.

<details>
<summary><b>Answers</b></summary>

1. Every question re-adds days that other questions already added. Store `upTo[i]`, the
   total of all days before day `i`. The answer is `upTo[b + 1] − upTo[a]`: everything up to
   and including `b`, minus everything before `a`. It is safe because the days before `a`
   appear in both totals and cancel. One pass to build, then one subtraction per question.
2. No. Sliding one fixed-length total only ever looks at runs of exactly `days` days. With
   `[5, 5, 5]` and `days = 2` it answers 10, but the whole array gives 15. Every start with
   every sufficient length is a candidate, so a different quantity must be remembered: for
   each end, the *smallest* `upTo` value at least `days` positions earlier.
3. Amount 6. The rule takes `4 + 1 + 1`, three coins, while `3 + 3` uses two. One small
   counterexample is enough to reject a rule.
4. Positions, with values in brackets: after index 0, `[0(4)]`. Index 1: `2` is smaller, so
   keep both, `[0(4), 1(2)]`, output 4. Index 2: position 0 has expired, and the older `2`
   is no larger than the new one, so it goes too: `[2(2)]`, output 2. Index 3:
   `[2(2), 3(1)]`, output 2. Result `[4, 2, 2]`.

</details>

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | Correctness example — `seen`-map invariant, look up before inserting |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | 🧩 Worked — full CLEAR loop, monotonic deque |
| 340 | [Longest Substring with At Most K Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-k-distinct-characters/) 🔒 | [AlgoMonster #340](https://algo.monster/liteproblems/340) | Medium | Code example — bad vs good naming, `"eceba"` dry run |
| 1011 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | [AlgoMonster #1011](https://algo.monster/liteproblems/1011) | Medium | 🧩 Worked — rejected first idea, binary search on the answer |

---

You can now take an unfamiliar problem from its statement to a checked solution, and you
have something to do when you are stuck. So far "too slow" has been a rough count.

➡️ Next: **[03 · Complexity Analysis](03-complexity-analysis.md)** makes steps 2, 3 and 6
precise.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [01 · The Interview Landscape](01-interview-landscape.md) | [README](README.md) | [03 · Complexity Analysis](03-complexity-analysis.md) |

