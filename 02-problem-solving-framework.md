# 02 · The Problem-Solving Framework

> **This is the most important chapter in the guide.** Algorithms are the
> vocabulary; this is the grammar. A candidate with the framework and 8 patterns
> beats a candidate with no framework and 40 patterns, because the framework is what
> converts *"I have no idea"* into *"here is my next concrete step"* — reliably,
> under pressure, on a problem nobody has seen.

> 🧠 **Reframe:** Beginners think strong solvers experience a flash of insight in the
> first thirty seconds. In reality, strong solvers run a **mechanical reduction**: they
> write down the dumbest correct brute force, name the exact work it repeats, and swap
> in the data structure that eliminates that repetition.

**Where this fits:** After seeing how interview rounds are scored in [01 · The Interview Landscape](01-interview-landscape.md), learn the six-step **CLEAR** loop here, then pair it with [03 · Complexity Analysis](03-complexity-analysis.md) to price every step and [21 · Pattern Recognition](21-pattern-recognition.md) to choose the upgrade tool.

**In this chapter:**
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
[Problem index](#-problem-index)

---

## The framework: **CLEAR**

Six steps. Run them in order, out loud, on every problem — practice *and*
interview. The mnemonic exists so you can recall it when your mind goes blank.
The next six headings are those steps (C–V), not a second numbering scheme.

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

*(The mnemonic keeps six steps under five letters — **CLEAR** plus **V**erify, which
is the step people forget, so it gets to be the odd one out.)*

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

> 💡 **Why brute force first, always.** Three reasons, and all three are scored:
> (1) it guarantees you have *something* if you run out of time; (2) it proves you
> understood the problem; (3) **the optimisation almost always comes from staring at
> the brute force and asking what it wastes.** Skipping to the clever answer works
> only on problems you've memorised — which is exactly the case the interviewer is
> trying to exclude.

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
| **Size** | What's the max n? (This is the **complexity target** — the slowest bound you can still afford. See [21](21-pattern-recognition.md#-the-constraint-table)) |
| **Values** | Range? Negatives? Zeros? Duplicates? Integer or floating point? Unicode or ASCII? |
| **Output** | Return the value, the index, the count, or the actual object? What if there are ties? |
| **Behaviour** | What on invalid input — throw, return a sentinel, or "assume valid"? |
| **Guarantees** | Is a solution guaranteed to exist? Is the answer unique? |
| **Constraints on you** | Can I mutate the input? Memory limit? Is it a stream (single pass)? |

### Scripts you can say verbatim

> *"Before I start — can I confirm the input is an array of 32-bit integers, and
> that it may contain duplicates and negatives?"*
>
> *"What's the maximum size of n? … 10⁵, so I should be aiming for something around
> O(n log n) or better."*
>
> *"If there are multiple valid answers, should I return any one of them, or is
> there a tie-break rule?"*
>
> *"Am I allowed to modify the input array? That may let me save space."*
>
> *"Let me restate the problem to make sure I have it: given …, I need to return …
> Is that right?"*

That last one — **restating the problem in your own words** — is the highest-value
sentence in the whole interview. It catches misunderstandings while they are free
to fix, and it demonstrably scores on the communication axis.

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
| **Clues in the wording** | Words such as *contiguous*, *sorted*, *in place*, *minimum feasible* |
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
| Test reachability | Run depth-first / breadth-first search (**DFS**/**BFS**) with a `visited` set; each reachable vertex/edge is processed once |
| List every valid path | Backtrack through all paths; output size may be exponential |
| Find a minimum/maximum value X | Try every candidate X and test feasibility |
| Answer q queries | Answer each query independently from scratch |

That last column is a complete list of "how to always have *something*". Each row is
also the seed of the optimised solution — see the next step.

> 📖 **Go deeper:** [21 · From brute force to optimal](21-pattern-recognition.md#-from-brute-force-to-optimal)

---

<a id="step-3-expose-the-bottleneck-the-optimisation-engine"></a>
## Step 3 — Expose the bottleneck (the optimisation engine)

This is the step that people treat as magic. It isn't. The **bottleneck** is the
operation that dominates the running time. **Optimisation is a small set of
mechanical upgrades**, each triggered by a specific kind of waste.

Ask exactly one question:

> ### 🔑 *"What work is my brute force repeating or throwing away?"*

Then match the answer to the table. **Memorise this table** — it is the single most
reusable artefact in the guide.

| The waste in the brute force | The upgrade | Cost change | Chapter |
|---|---|---|---|
| Re-scanning for "have I seen this value?" | **Hash set / map** | O(n²) → O(n) | [05](05-hashing.md) |
| Re-scanning a **sorted** array for a partner | **Two pointers** | O(n²) → O(n) | [06](06-two-pointers-and-sliding-window.md) |
| Recomputing overlapping window sums/counts | **Sliding window** | O(n·k) → O(n) | [06](06-two-pointers-and-sliding-window.md) |
| Recomputing range sums from scratch | **Prefix sums** | O(n·q) → O(n + q) | [04](04-arrays-and-strings.md) |
| Repeatedly finding the min/max of a set | **Heap** | O(n·k) → O(n log k) | [12](12-heaps-and-priority-queues.md) |
| Repeatedly finding the max in a *window* | **Monotonic deque** | O(n·k) → O(n) | [09](09-stacks-and-queues.md) |
| Repeatedly scanning right for "next bigger" | **Monotonic stack** | O(n²) → O(n) | [09](09-stacks-and-queues.md) |
| Solving the same subproblem again and again | **Memoisation → dynamic programming (DP)** | exponential → polynomial | [17](17-dynamic-programming.md) |
| Trying every candidate answer in a **monotone** space (once true, it stays true) | **Binary search on the answer** | O(n·R) → O(n log R) | [07](07-binary-search.md) |
| Comparing every element against every other | **Sort first** | O(n²) → O(n log n) | [08](08-sorting-and-intervals.md) |
| Exploring branches that can't possibly win | **Pruning / branch & bound** | huge constant factor | [15](15-recursion-and-backtracking.md) |
| Re-deriving group membership | **Union-Find** | O(n·m) → ~O(n α(n)) | [20](20-advanced-data-structures.md) |
| Re-walking string prefixes | **Trie** | O(n·L) lookups → O(L) | [20](20-advanced-data-structures.md) |
| Range queries **with updates** | **Segment tree / Binary Indexed Tree (BIT)** | O(n) per op → O(log n) | [20](20-advanced-data-structures.md) |
| Making a choice you can prove you'll never regret | **Greedy** | exponential → O(n log n) | [16](16-greedy.md) |

```mermaid
flowchart TD
    BruteForce["Brute force written"] --> Waste{"What is it wasting?"}
    Waste -->|"repeated lookups"| Hashing["hash map/set"]
    Waste -->|"repeated range work"| Ranges["prefix sums / sliding window"]
    Waste -->|"repeated subproblems"| Memoisation["memoisation → DP"]
    Waste -->|"repeated min/max"| Heap["heap / monotonic structure"]
    Waste -->|"scanning a monotone space"| BinarySearch["binary search on answer"]
    Waste -->|"unordered comparisons"| Sort["sort first"]
    Waste -->|"hopeless branches"| Prune["pruning"]
    Hashing --> Complexity["State new complexity,<br/>check against size"]
    Ranges --> Complexity
    Memoisation --> Complexity
    Heap --> Complexity
    BinarySearch --> Complexity
    Sort --> Complexity
    Prune --> Complexity
```

### A beginner-safe optimisation procedure

Do not jump from “too slow” to a pattern name. Use the same five steps every time:

1. **Name the repeated operation.** Example: “For every window, I scan `windowSize`
   elements to find the maximum.”
2. **Count how often it repeats.** There are `n-k+1` windows, so the scan costs
   O(n·k).
3. **Ask what state would make that operation cheap.** For a window maximum, keep
   only values that could still become the maximum.
4. **Compare realistic tools.** A lazy max-heap gives O(n log n); a monotonic deque
   gives O(n). Both are correct, but the deque uses the stronger “dominated values
   never recover” observation.
5. **State the proof and new bound before coding.** If you cannot explain why
   discarded information is permanently useless, the optimisation is not ready.

Small example: for `[1,3,-1,-3,5]`, `windowSize = 3`, the expected maxima are `[3,3,5]`.
When `5` arrives, index `1` (`3`) has already expired; `-3` and `-1` are still in
range but are dominated by the newer `5`. This separates the two jobs a deque
performs: **expire from the front, dominate from the back**.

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

### Say it out loud

> *"The brute force recomputes the sum of every window from scratch — that's the
> waste. Consecutive windows differ by only two elements, so I can slide: add the
> incoming element, subtract the outgoing one. That takes each window from O(k) to
> O(1), so the whole thing becomes O(n)."*

Notice the structure of that sentence: **waste → observation → mechanism → new
complexity.** That is exactly what an interviewer needs to write in their feedback.

### Get buy-in before coding

> *"So my plan is a sliding window with a frequency map, O(n) time and O(k) space.
> Does that sound reasonable, or would you like me to explore a different
> direction before I start coding?"*

This costs 5 seconds and can save you 15 minutes of coding the wrong thing. It also
gives a well-disposed interviewer a natural moment to nudge you.

> 📖 **Go deeper:** [21 · From brute force to optimal](21-pattern-recognition.md#-from-brute-force-to-optimal) ·
> [03 · Reading constraints backwards](03-complexity-analysis.md#8-reading-constraints-backwards)

---

<a id="step-4-argue-correctness-1-3-min"></a>
<a id="step-4--argue-correctness-13-min"></a>
## Step 4 — Argue correctness (1-3 min)

**This is the step that separates good from great**, and it is the step almost
nobody does unprompted. You do not need a formal proof. You need a
**correctness argument**: one or two sentences naming *why* the shortcut is
safe.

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

**Rubber-duck correctness check:**

1. **State the invariant in plain language.** An **invariant** is a fact that
   stays true before and after every iteration. Name it.
2. **Check the start.** Why is it true before any work?
3. **Check one update.** Why does each branch preserve it?
4. **Connect it to the answer.** When the loop stops, why does the invariant imply
   the returned value is exactly right?
5. **Try to break it.** Use the smallest awkward case: duplicates, all negatives,
   one item, or an answer at a boundary.

Example: in two-sum with a `seen` map, the invariant is “`seen` contains exactly
the earlier values.” It starts empty, inserting after the lookup preserves it, and
a found complement uses two different indices. Inserting before looking up would
break the proof for `target = 2*value` because the current element could match itself.

> 🎤 **The follow-up you should expect at Google:** *"How do you know that's
> correct?"* If you have already answered it unprompted, you have converted a
> potential stumble into a strong signal.

⚠️ **This step is also your bug filter.** If you can't articulate why the approach
is correct, there is a meaningful chance it isn't. Greedy especially: before
committing, spend 30 seconds actively *hunting a counterexample*. See
[16 · Greedy](16-greedy.md).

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

The second version costs you ten extra seconds of typing and buys you a materially
better score on the **coding** axis — plus it makes Step 6 far easier, because you
can actually read your own code while dry-running it.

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

### Close with complexity, unprompted

> *"Time is O(n): each of `left` and `right` moves forward at most n times, so
> despite the nested while loop each character is added once and removed once.
> That is an **amortised** bound — some iterations do more work, but the total
> across all of them is still O(n). Space is O(k) (where k = distinctLimit) for the map — at most k+1
> keys at any moment."*

⚠️ **Justify, don't just assert.** "O(n)" is a claim; "each pointer moves forward at
most n times" is the reasoning that earns the point.

> 📖 **Go deeper:** [06 · Why a nested while is still O(n)](06-two-pointers-and-sliding-window.md#-amortised-analysis-why-a-nested-while-is-still-on) ·
> [03 · Amortised analysis](03-complexity-analysis.md#6-amortised-analysis)

---

## The stuck protocol

You will get stuck. The difference between candidates is whether being stuck looks
like *panic* or like *method*. Run this ladder, out loud.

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

- **1. Re-read the constraints.** `n ≤ 20` screams bitmask/backtracking. `n ≤ 10⁵`
  screams O(n log n). `1 ≤ nums[i] ≤ n` screams cyclic sort or index-as-hash. The
  constraints are often a coded message about the intended solution — see the table in
  [21 · Pattern Recognition](21-pattern-recognition.md).
- **2. Do a tiny example by hand, then introspect.** Solve size = 3 or size = 4 manually,
  then ask: *"what did my brain just do?"* Your intuition already ran an algorithm —
  your job is to name it. This is remarkably effective and badly underused.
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
  secretly a graph?"* Interviewers explicitly like this — it shows a systematic mind
  rather than a lucky one.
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

*Let's put all six steps together on a classic interview problem so you can hear what the full CLEAR loop sounds like in real time.*

---

## The framework end-to-end on a real problem

**Problem (paraphrased):** given an integer array `numbers` and an integer `windowSize`, return
the maximum value in every contiguous window of size `windowSize`, as an array.

**Expected result:** `[1,3,-1,-3,5,3,6,7]`, `windowSize = 3` → `[3,3,5,5,6,7]`.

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
| **Target complexity** | O(n log n) is viable; O(n) is preferable; O(n·k) is not |
| **First safe move** | Enumerate each window and scan it for a maximum |

### C — Clarify

> *"Can `windowSize` be larger than the array length? … Assume 1 ≤ windowSize ≤ n. Can values be
> negative? … Yes. What's the max n? … 10⁵ — so O(n²) is out, I need roughly
> O(n log n) or O(n). Output is an array of length n − windowSize + 1, correct?"*

Example: `numbers = [1,3,-1,-3,5,3,6,7]`, `windowSize = 3` → `[3,3,5,5,6,7]`.

### L — Lay out a brute force

> *"For each of the n − windowSize + 1 windows, scan its windowSize elements for the max. That's
> O(n·k) — with n = 10⁵ and windowSize = 10⁵ that's one window of 10⁵ elements (10⁵ operations), not 10¹⁰. Mid-size windows are the expensive case: windowSize ≈ n/2 is about 2.5×10⁹ operations, far too slow. But it's
> correct, so it's my baseline."*

### E — Expose the bottleneck

> *"The waste is obvious: consecutive windows overlap in windowSize − 1 elements, and I
> rescan all of them. I need the max of a set that changes by one insertion and one
> deletion per step."*
>
> *"Option A: a max-heap. Insert is O(log n), but removing the outgoing element is
> O(n) in a binary heap — unless I use lazy deletion and only pop stale entries from
> the top, which gives O(n log n). That would pass."*
>
> *"Option B: a monotonic deque. Here's the observation — **if `numbers[earlier] ≤ numbers[later]`
> and `earlier < later`, then `numbers[earlier]` can never be the maximum of any window that contains
> `later`**, because `later` is in every future window that `earlier` is in, and it's at least as
> big. So `numbers[earlier]` is permanently useless and I can discard it. That leaves a deque
> of indices whose values are strictly decreasing, and the front is always the
> window max. O(n)."*

### A — Argue correctness

> *"Invariant: the deque holds indices from the current window, in increasing index
> order, with strictly decreasing values. The front is therefore the maximum of the
> window. It's maintained because (a) I pop from the back anything ≤ the incoming
> value — by the observation above those can never be a future max — and (b) I pop
> from the front any index that has fallen out of the window. Every index is pushed
> once and popped at most once, so the total work is O(n) amortised."*

*Buy-in:* *"I'll go with the deque — O(n) time, O(k) space (where k = windowSize). Sound good?"*

### R — Realise the code

```kotlin
fun maxSlidingWindow(numbers: IntArray, windowSize: Int): IntArray {
    if (numbers.isEmpty() || windowSize <= 0) return IntArray(0)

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
Empty array → guarded ✅.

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

**Expected result:** `weights = [1,2,3,1,1]`, `days = 4` → minimum capacity `3`.

> 🌍 **Real-world framing:** You are booking a cargo ship for a fixed conveyor belt of
> parcels. If a ship with capacity `10` can clear the belt in 4 days, a larger ship with
> capacity `11` or `12` can definitely clear it in 4 days too—that monotone threshold is
> what unlocks binary search on the capacity.

| Question decoding | Extracted information |
|---|---|
| **Given inputs** | Positive package weights in fixed order; number of available days |
| **Expected answer** | The smallest integer capacity that finishes on time |
| **Constraints / guarantees** | Contiguous daily loads, no reordering; `n` around `5×10⁴` |
| **Clues** | *minimum feasible value* and increasing capacity can only help |
| **Target complexity** | About O(n log range); scanning every capacity is too slow |
| **First safe move** | Simulate shipping for one proposed capacity, then try all capacities |

### C — Clarify

> *"Order is fixed, so I'm partitioning the array into `days` contiguous groups.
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

> *"The brute force tries every capacity linearly. But notice: **if capacity `capacity`
> works, then any capacity larger than `capacity` also works** — more room can never
> require more days. So `canShip(capacity)` is a monotone boolean: false, false, …, false,
> true, true, … I don't need to scan it; I can binary search for the first `true`."*

### A — Argue correctness

> *"Two claims. First, monotonicity: with capacity `largerCapacity > capacity`, run the same greedy —
> every day can carry at least what it carried before, so the number of days is
> non-increasing. Hence the feasible set is an upward-closed interval and binary
> search is valid. Second, `canShip` itself: loading greedily until the next package
> would overflow is optimal for a fixed capacity, because deliberately leaving room
> on a day can never let you finish sooner — you'd just be pushing the same suffix
> further right. Search range is `[max(weights), sum(weights)]`."*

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

**Dry run** on the stated example `weights = [1,2,3,1,1]`, `days = 4`.
`low = 3` (heaviest package), `high = 8` (sum). Midpoint is `low + (high - low) / 2`.

| low | high | middle | canShip(middle)? | new range |
|----|----|-----|---------------|-----------|
| 3 | 8 | 5 | ✅ (2 days) | [3, 5] |
| 3 | 5 | 4 | ✅ (3 days) | [3, 4] |
| 3 | 4 | 3 | ✅ (3 days) | [3, 3] |

`low == high == 3` ✅ — matches the expected result.

`canShip(3)` packs day 1 as `1+2`, day 2 as `3`, day 3 as `1+1`. Three days
fit in four, and nothing smaller can carry the weight-3 package.

**Edge cases:** `days = 1` → `low` converges to `sum` ✅. `days ≥ n` → converges to
`max(weights)` ✅. Single package ✅. **Overflow:** `sum` of 5×10⁴ packages of weight
500 is 2.5×10⁷, comfortably inside `Int` — but *"if weights could be up to 10⁹ I'd
use `Long` for the sum"* is worth saying.

**Complexity:** *"O(n log(sum − max + 1)) time — each feasibility check is O(n)
and we do log(range size) of them. O(1) extra space."*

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
| *"What if there are concurrent updates?"* | Real-world instinct | Segment tree / BIT, or locking/immutability trade-offs |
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

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | Correctness example — `seen`-map invariant, look up before inserting |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | 🧩 Worked — full CLEAR loop, monotonic deque |
| 340 | [Longest Substring with At Most K Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-k-distinct-characters/) 🔒 | [AlgoMonster #340](https://algo.monster/liteproblems/340) | Medium | Code example — bad vs good naming, `"eceba"` dry run |
| 1011 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | [AlgoMonster #1011](https://algo.monster/liteproblems/1011) | Medium | 🧩 Worked — rejected first idea, binary search on the answer |

---

➡️ Next: **[03 · Complexity Analysis](03-complexity-analysis.md)** — the language you
need to make Steps 2, 3 and 6 precise.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [01 · The Interview Landscape](01-interview-landscape.md) | [README](README.md) | [03 · Complexity Analysis](03-complexity-analysis.md) |

