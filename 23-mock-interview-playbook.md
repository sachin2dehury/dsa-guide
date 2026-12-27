# 23 · The Interview Playbook

> How to spend the 45 minutes, what to say while you work, and how what you say becomes a score. With
> one complete mock interview, mistakes included.

You can solve a problem alone at your desk. Now somebody watches, the editor has no colours and
perhaps no run button, and the clock says 45 minutes. After you leave, this person writes half a page
about you, and people who were not in the room decide from that page. They cannot see what you
thought, only what was written down, and that can only be what you said, typed and tested.

So there are two skills here: working in a fixed order, so that you finish, and making your thinking
audible. Both can be practised, and neither is acting.

**What you need:** [02 · The Problem-Solving Framework](02-problem-solving-framework.md), because the clock
below is that method with times attached, and [01 · The Interview Landscape](01-interview-landscape.md) for
what companies say about their own process.

**First reading:** sections 1 and 2, the [complete mock](#a-complete-mock-interview-written-out-and-scored),
and section 5. If you prefer to see a round before you read the advice, begin with the mock. **When you
have a date:** sections 7 to 12.

> ⚠️ Interview formats vary by team, level, place and year. Statements here without a link describe
> commonly reported practice. **Your recruiter is the authoritative source** for your rounds and rules.

**In this chapter:**
[The 45-minute clock](#1-the-45-minute-clock) ·
[Thinking out loud](#2-thinking-out-loud) ·
[Clarifying checklist](#3-the-clarifying-question-checklist) ·
[Interview-quality code](#4-writing-interview-quality-code) ·
[Testing without a compiler](#5-testing-without-a-compiler) ·
[Debugging under pressure](#6-debugging-under-pressure) ·
[The rubrics](#7-the-rubrics) ·
[**A complete mock, scored**](#a-complete-mock-interview-written-out-and-scored) ·
[Company by company](#8-company-by-company) ·
[Behavioural & LP prep](#9-behavioural-and-lp-prep) ·
[Remote specifics](#10-remote-and-virtual-specifics) ·
[Failure modes](#11-failure-modes-and-their-fixes) ·
[24 hours before](#12-the-24-hours-before-and-the-day-of) ·
[Check yourself](#check-yourself) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 1. The 45-minute clock

A common and avoidable mistake is **poor time management** — coding for 30
minutes then having no time to test, or clarifying for 15 minutes and never
finishing. Treat the interview as a budget.

**In one line.** Spend the 45 minutes in a fixed order — clarify, brute force,
optimise with buy-in, code, test, follow-ups — so a finished, tested solution
beats a half-written optimal one.

A **signal** is the evidence the interviewer can write on the score sheet: not
what you meant, but what they heard and saw. A **dry run** is a hand-trace of
the code on a tiny input; **edge cases** are the unusual inputs (empty, one
element, duplicates, overflow) that break naive code.

Here is the allocation that works for a standard single-question coding round.

| Time | Phase | What you are doing | The signal you send |
|------|-------|--------------------|---------------------|
| **0–5** | Clarify | Restate the problem, ask about inputs/outputs/constraints, write 1–2 examples | "I don't code before I understand" |
| **5–10** | Brute force + complexity | State the naive solution *and its complexity* out loud | "I can always produce a working answer" |
| **10–15** | Optimise + buy-in | Propose the better approach, its complexity, and **get the interviewer to agree before coding** | "I plan before I type" |
| **15–35** | Code | Implement the agreed approach, narrating decisions | "My code is clean and I explain it" |
| **35–42** | Test / dry-run | Walk a concrete input through the code; hit edge cases | "I verify my own work" |
| **42–45** | Follow-ups | Discuss optimisations, variants, trade-offs | "I see beyond the immediate ask" |

```mermaid
flowchart LR
    A["0-5<br/>Clarify"] --> B["5-10<br/>Brute + O( )"]
    B --> C["10-15<br/>Optimise<br/>+ buy-in"]
    C --> D["15-35<br/>Code"]
    D --> E["35-42<br/>Test"]
    E --> F["42-45<br/>Follow-ups"]
    C -.->|"interviewer<br/>steers you"| D
```

### Decode the question before choosing an algorithm

Write this six-line card in the scratch area. It turns a vague prompt into a
decision you can defend and gives the interviewer visible evidence of your
reasoning.

| Decode field | What to capture | Why it changes the solution |
|---|---|---|
| **Given** | Input shape, mutability, ordering, value domain | Reveals usable structure: sortedness, bounded keys, non-negative values |
| **Asked** | Exact return value and tie-breaking | Prevents returning values when indices, order, or an in-place mutation was required |
| **Constraints** | `n`, value range, memory, recursion depth | Sets the feasible time/space budget and whether `Int` can overflow |
| **Hidden signals** | Words such as *contiguous*, *online*, *nearest*, *top k*, *all paths* | Suggests windows, streaming state, ordered structures, heaps, or graph search |
| **Target complexity** | A justified budget, not a guess | Example: `n ≈ 10^5` usually rules out O(n²), subject to constants and the operation |
| **Verification artifact** | Example, invariant (a fact that stays true after every step), trace table, or tiny counterexample | Makes correctness inspectable instead of ending with “looks right” |

Use the card in this order:

1. Write the exact input and output contract.
2. Mark constraints that can break an approach: negatives, duplicates,
   mutation, overflow, recursion depth, and online versus offline input.
3. State a brute-force baseline and name its bottleneck.
4. Name the property that removes that bottleneck: fast lookup, sorted order,
   monotonicity, reusable subproblems, or connectivity.
5. Choose the simplest structure that uses that property.
6. State the invariant—the fact that remains true after every step.
7. Confirm the time/space target with the interviewer, then code.

This is the interview-sized version of [02 · Problem-Solving
Framework](02-problem-solving-framework.md); use [21 · Pattern
Recognition](21-pattern-recognition.md) to learn the patterns themselves.

```mermaid
flowchart TD
    P["Paraphrase: given X, return Y"] --> C["Extract constraints<br/>and output contract"]
    C --> S{"Which signal matters?"}
    S -->|"sorted / monotone"| B["Binary search or two pointers"]
    S -->|"contiguous + locally repairable"| W["Sliding window / prefix state"]
    S -->|"repeated best / top k"| H["Heap or ordered structure"]
    S -->|"connections / reachability"| G["BFS / DFS / DSU"]
    B --> T["State target time + space"]
    W --> T
    H --> T
    G --> T
    T --> V["Choose proof artifact:<br/>invariant + dry-run"]
    V --> I["Ask for buy-in, then implement"]
```

**DSU** in the diagram is **disjoint set union** (union-find): the structure
that merges sets and answers "are these two already connected?"

**For example**, the card for the problem used in the [mock below](#a-complete-mock-interview-written-out-and-scored),
a store that remembers old values of settings:

| Field | Candidate's note |
|---|---|
| **Given** | Calls `set(key, value, time)` and `get(key, time)`; times arrive in increasing order |
| **Asked** | The value in force at `time`, which may lie *between* two changes; null before the first |
| **Constraints** | Some hundred thousand calls, so `get` must not walk through the whole history |
| **Hidden signals** | "Nearest earlier" and "in order": a sorted list and a boundary search |
| **Target** | `set` O(1), `get` O(log m) for m versions of the key |
| **Verification** | Ask for a time between two changes, exactly at a change, and before the first |

A second decoded problem, the shortest stretch that reaches a sum, is worked through in
[chapter 21](21-pattern-recognition.md#concrete-walkthrough-do-not-stop-at-the-word-subarray).

### Route algorithm details to the canonical chapter

This playbook teaches **how to choose and explain**, not the full algorithms.
When one of these signals appears, ask the operational question and use the
linked chapter for derivation, templates, and proofs.

| Signal | First question to say aloud | Canonical teaching |
|---|---|---|
| Fast membership/count/index lookup | What must a previously seen value answer: existence, count, or index? | [05 · Hashing](05-hashing.md) |
| Opposite-end or same-direction pointers | What fact proves that moving this pointer cannot skip an answer? | [06 · Two Pointers and Sliding Window](06-two-pointers-and-sliding-window.md) |
| Sorted/monotone search space | What is the interval convention and monotone predicate? | [07 · Binary Search](07-binary-search.md) |
| Repeated minimum/maximum or top `k` | Which item must be available next, and what is the tie rule? | [12 · Heaps and Priority Queues](12-heaps-and-priority-queues.md) |
| Reachability/components | Is this one static traversal (BFS/DFS) or repeated online unions (**DSU** — disjoint set union / union-find)? | [13 · Graphs Fundamentals](13-graphs-fundamentals.md), [14 · Graphs Advanced](14-graphs-advanced.md) |
| All combinations/paths | What choices exist, and how is each choice undone? | [15 · Recursion and Backtracking](15-recursion-and-backtracking.md) |
| Locally best choice | What ordering or exchange argument makes the choice safe? | [16 · Greedy](16-greedy.md) |
| Best/count ways with repeated states | What are the state, transition, base case, and evaluation order? | [17 · Dynamic Programming](17-dynamic-programming.md) |
| Bit flags/parity/subsets | Can the state be represented safely with masks and shifts? | [18 · Bit Manipulation](18-bit-manipulation.md) |
| Static versus update-heavy range work | Is a prefix array enough, or are online updates required? | [20 · Advanced Data Structures](20-advanced-data-structures.md) |

### Interview mode is not contest mode

| Decision | Interview | Contest |
|---|---|---|
| **First move** | Clarify aloud and negotiate assumptions | Parse the statement and samples yourself |
| **Optimisation** | Prefer the simplest approach meeting the stated budget; explain alternatives | Optimise for accepted runtime, memory, and implementation speed |
| **I/O** | Usually a function signature; do not spend time building a scanner unless asked | Large token counts may require buffered input and batched output |
| **Data structure** | Readability often wins: `HashMap`, named records, clear helpers | Primitive arrays/direct-address tables can avoid boxing and GC in hot paths |
| **API choice** | Choose APIs you can write and explain without autocomplete | Choose low-constant-factor APIs you have stress-tested |
| **Verification** | Produce an invariant and manual trace for the interviewer | Run samples, adversarial tests, and ideally brute-vs-fast stress tests |

> 💡 **The 10–15 buy-in window is the highest-leverage 5 minutes in the room.**
> Getting explicit agreement — *"I'm going to use a hash map for O(n); does that
> sound good before I code?"* — does two things: it catches a wrong direction
> *before* you waste 20 minutes on it, and it turns the interviewer into a
> collaborator who wants you to succeed.

### When you're behind schedule

You *will* sometimes fall behind. Recover deliberately instead of panicking:

```mermaid
flowchart TD
    A["I'm behind"] --> B{"Where's the time going?"}
    B -->|"Still stuck on approach<br/>at minute 15"| C["Say it out loud + ask for a nudge:<br/>'I'm between two ideas, can I sanity-check my thinking?'"]
    B -->|"Coding is slow /<br/>bug-hunting at minute 30"| D["Get SOMETHING working:<br/>code the brute force, note the optimisation verbally"]
    B -->|"No time to test<br/>at minute 40"| E["Dry-run the ONE riskiest case out loud;<br/>name the others you'd test"]
    C --> F["Keep narrating"]
    D --> F
    E --> F
```

- **Behind on approach?** A working brute force scored + a described optimisation
  beats a half-finished optimal solution. Interviewers reward *a running
  program*. Get one, then improve.
- **Behind on coding?** Stop polishing and finish the smallest **correct**
  contract. Do not leave a required edge case as a `TODO`; add the short guard, or
  state an interviewer-approved assumption that makes the case unreachable.
- **Behind on testing?** Never skip verification silently. Even 90 seconds of
  *"let me trace the tricky case"* signals the verification skill the rubric
  explicitly rewards.

> 📖 **Go deeper:** [CLEAR framework](02-problem-solving-framework.md#the-framework-clear) ·
> [Four scoring axes](01-interview-landscape.md#2-the-four-scoring-axes) ·
> [Study cheatsheet](https://www.techinterviewhandbook.org/algorithms/study-cheatsheet/)

---

## 2. Thinking out loud

**Thinking out loud** means narrating your reasoning as you work, not chatting
for its own sake. Between two people who write the same code, this is
usually what makes the difference. The interviewer is
scoring what they can *hear*. A silent correct solution is a weak signal; a
narrated one is a strong one.

**In one line.** If you think it, say it — they cannot give you credit for a
thought that never left your head.

> 🌍 **Real-world analogy.** A pilot calls out each checklist item so the co-pilot
can catch a missed switch. Narrating your plan is the same: the interviewer
hears the next step in time to redirect you. Silence is a cockpit with no
call-outs — they cannot tell a careful pause from a stall.

**🧠 Why it works — the mechanism, step by step.**

1. The interviewer fills the communication and problem-solving boxes from
   spoken evidence, not from mind-reading.
2. A wrong idea said early is cheap to correct; a wrong idea typed for twenty
   minutes is a lost round.
3. Asking for buy-in turns them into a collaborator who wants the approach to
   work.

**🤔 In plain English.** Talk through the *why* of each decision. If you need
quiet, announce the pause so it still counts as communication.

The problem is that "just talk more" is useless advice under stress. So here are
**verbatim scripts** — actual sentences you can memorise and deploy. Adapt the
nouns; keep the structure. Every script below is in a blockquote so you can
find the lines to say out loud without rereading the prose.

### Clarifying inputs / outputs / constraints

**Say this.**

> - *"Before I start — can I restate the problem to make sure I have it? You want
>   `<X>`, given `<Y>`, returning `<Z>`. Is that right?"*
> - *"What are the size limits on the input? Are we talking hundreds, or
>   millions? That changes whether an O(n²) approach is acceptable."*
> - *"Can the input be empty or null? What should I return in that case?"*
> - *"Are the values integers? Can they be negative? Can there be duplicates?"*

### Stating assumptions

**Say this.**

> - *"I'll assume the input fits in memory and the array isn't sorted — I'll call
>   that out and revisit if it matters."*
> - *"I'm going to assume ASCII for now to keep it simple, and I'll note where
>   Unicode would change things."*
> - *"If it's fine with you, I'll assume valid input and add validation at the
>   end if we have time."*

### Proposing a brute force without sounding weak

The trick: frame the brute force as a *deliberate baseline*, not a failure of
imagination.

**Say this.**

> - *"Let me start with a straightforward approach so we have something correct
>   to improve on. The obvious solution is `<brute force>`, which is O(n²) time.
>   I can see the bottleneck is the repeated scan — let me improve that."*
> - *"The simplest thing that works is `<brute>`. That's my baseline; I think we
>   can do better with `<idea>`, but I wanted a correct reference point first."*

### Asking "should I optimise or start coding?"

**Say this.**

> - *"I have an O(n) idea using a hash map. Would you like me to code this, or
>   would you rather I explore whether we can reduce the space first?"*
> - *"I think O(n log n) is the target here. Are you happy for me to code that,
>   or is the O(n) version worth the extra complexity for this problem?"*

### Narrating a decision while coding

**Say this.**

> - *"I'm using a `dummy` head node here so I don't special-case the first
>   element."*
> - *"I'll reach for an `ArrayDeque` as a stack — `addLast`/`removeLast` — rather
>   than `java.util.Stack`, which is synchronised and slower."*
> - *"I'm shrinking the window from the left here because it just became invalid —
>   that keeps the invariant that everything inside the window is unique."*

### Recovering from a wrong turn

How you recover is evidence too. A mistake that you find and repair calmly shows
something that a flawless round never shows, because real engineering is full of wrong turns.

**Say this.**

> - *"Wait — I think this breaks when the array has duplicates. Let me reconsider…
>   yes, I need to skip equal elements. Good catch on my part, let me fix it."*
> - *"I'm going down a path that's getting complicated, which usually means
>   there's a cleaner idea. Let me step back for ten seconds and rethink."*

### Asking for a hint gracefully

Needing a nudge is not a failure — pretending you're fine while stuck for five
silent minutes is. Ask *specifically*.

**Say this.**

> - *"I'm weighing two approaches and I'm not sure which fits the constraints
>   better — can I talk them through with you?"*
> - *"I feel like there's a property of this input I'm not exploiting. Am I
>   missing something about the fact that it's sorted?"*
> - *"I've got the brute force. I sense there's an O(n) trick but I haven't seen
>   it yet — could you point me at the right area?"*

### Handling "can you do better?"

This question almost always means "yes, and I want to see your process." Don't
panic — reason.

**Say this.**

> - *"Probably. My current cost is dominated by `<the expensive step>`. To beat it
>   I'd need to avoid `<that>` — a hash map / sorting / a heap might let me trade
>   space for time. Let me think about which fits."*
> - *"Let me look at what I'm recomputing. If I'm redoing work across iterations,
>   there may be a way to carry state — that smells like a sliding window / DP."*

```mermaid
sequenceDiagram
    participant C as Candidate
    participant I as Interviewer
    C->>I: Restate + clarify constraints
    I-->>C: Confirms / corrects
    C->>I: "Brute force is O(n^2) — I think we can do better"
    I-->>C: "Go ahead, optimise"
    C->>I: Proposes O(n) + asks for buy-in
    I-->>C: Nods
    C->>C: Codes, narrating each decision
    C->>I: "Let me dry-run an example"
    I-->>C: "Can you do better on space?"
    C->>I: Reasons about the trade-off out loud
```

> 💡 **If you go silent, say why you're silent.** *"Give me twenty seconds to
> think about the edge cases"* is a perfectly good sentence. What kills you is
> *unexplained* silence — the interviewer can't score a blank screen and a quiet
> room.

> 📖 **Go deeper:** [Scripts you can say](02-problem-solving-framework.md#scripts-you-can-say-verbatim) ·
> [interviewing.io](https://interviewing.io/) ·
> [Pramp](https://www.pramp.com/) (sessions run on Aced Practice since July 2024)

---

## 3. The clarifying-question checklist

Great clarifying questions do double duty: they prevent you solving the wrong
problem, *and* they show the interviewer you think about edge cases before they
bite. Ask the ones that could **change your approach or your code** — skip the
performative ones.

Use this per input type. You won't ask all of them; you'll scan for the ones that
matter for *this* problem.

| Input type | Ask about… |
|-----------|-----------|
| **Array** | Size bounds? Sorted? Negatives? Duplicates? Empty/null? Integer overflow on sums? Can I mutate it in place? |
| **String** | Length? ASCII or Unicode? Case-sensitive? Whitespace/punctuation? Empty string? Is it mutable (build a new one)? |
| **Tree** | Binary or n-ary? Is it a BST (ordering)? Balanced or possibly a degenerate chain? Node value range/negatives? Can it be null/empty? Are there parent pointers? |
| **Graph** | Directed or undirected? Weighted (negative weights)? Connected? Can it have cycles? Self-loops / multi-edges? How is it given — edge list, adjacency list, matrix? Node count vs edge count (dense/sparse)? |
| **Matrix** | Dimensions and bounds? Rectangular (all rows equal)? Value range? Can I mutate in place? Row-major access assumed? Empty matrix? |
| **Stream** | Unbounded? Can I store it all, or only O(1)/O(k) state? Do I need answers *online* (after each element) or at the end? Ordering guarantees? |

### Cross-cutting, ask on almost anything

- **Empty / null input** — what do I return? (The most common uncaught crash.)
- **Single element / single node** — does my logic degenerate correctly?
- **Duplicates** — allowed? Do they change the answer?
- **Value range & overflow** — can sums/products exceed `Int.MAX_VALUE`? (In
  Kotlin, `Int` is 32-bit; reach for `Long` and *say why*.)
- **Expected output format** — indices or values? In-place or a new structure?
  Zero- or one-based indices? Inclusive or half-open intervals? Any order, stable
  order, or a specific tie-break? Are duplicates allowed in the result? Does the
  caller observe an in-place mutation?
- **Invalid input** — should I validate and reject, or assume it's well-formed?
  (Usually: *"I'll assume valid input and add a guard if we have time."*)

> ⚠️ **Two questions that repeatedly save candidates:** *"How large can the input
> get?"* (decides whether O(n²) is fine or fatal) and *"Can values be negative?"*
> (breaks a shocking number of greedy, prefix-sum, and binary-search solutions).
> Ask them almost every time.

---

## 4. Writing interview-quality code

Interview code is judged differently from production code. You may have only a
**shared editor** (a collaborative buffer you and the interviewer both see),
limited tests, or no compiler, while a human reads the code in real time.
Optimise for **legibility and correctness the reader can see**—not for terseness
or micro-performance.

The principles:

- **Name things fully.** `left`, `right`, `count`, `sinkIsland` — not `l`, `r`,
  `c`, `f`. The interviewer is building a mental model from your names.
- **Extract small helper functions.** A named helper (`isValid()`, `dfs()`) is
  self-documenting and lets you defer detail: *"I'll assume a helper `isValid()`
  and write it after the main logic."*
- **Guard clauses first.** Handle empty/null/base cases at the top and return
  early. It flattens nesting and shows you thought about edges.
- **No premature cleverness.** A clear `for` loop beats a dense chain of
  `fold`/`zipWithNext` that you then have to debug live. Clever code that breaks
  costs you far more than plain code that works.
- **Keep the interviewer able to follow.** Code top-to-bottom in the order you'd
  explain it; announce structure before you fill it in.

### Bad vs good — the same solution (Number of Islands)

**Paraphrased prompt:** given a rectangular grid of land/water cells, return how
many four-directionally connected land components it contains. For

```text
1100
1001
0011
```

the **expected output is `2`**. The clues are “connected component” and
four-directional adjacency, which point to DFS/BFS.

A DSU solution also works and is useful if cells arrive online, but it adds
parent/rank machinery. BFS avoids recursion-depth risk but needs an explicit
queue. The in-place DFS below is the shortest interview solution when mutation
is allowed. The contract assumes a rectangular grid; ragged rows need
row-specific column bounds.

**❌ Bad — correct, but the interviewer has to fight it:**

```kotlin
fun ni(g: Array<CharArray>): Int {
    var c = 0
    for (i in g.indices) for (j in g[0].indices)
        if (g[i][j] == '1') { c++; f(g, i, j) }
    return c
}
fun f(g: Array<CharArray>, i: Int, j: Int) {
    if (i < 0 || j < 0 || i >= g.size || j >= g[0].size || g[i][j] != '1') return
    g[i][j] = '0'; f(g,i+1,j); f(g,i-1,j); f(g,i,j+1); f(g,i,j-1)
}
```

Cryptic names (`ni`, `g`, `c`, `f`), everything crammed on shared lines, magic
`'1'`/`'0'`, no guard for an empty grid, and the flood-fill's *purpose* is
invisible. It works — and it reads like a puzzle.

**✅ Good — same algorithm, same complexity, readable at a glance:**

```kotlin
private const val LAND = '1'
private const val WATER = '0'

fun numIslands(grid: Array<CharArray>): Int {
    if (grid.isEmpty() || grid[0].isEmpty()) return 0        // guard clause
    // Contract: every row has the same length, and mutating the grid is allowed.

    var islands = 0
    for (row in grid.indices) {
        for (col in grid[0].indices) {
            if (grid[row][col] == LAND) {
                sinkIsland(grid, row, col)                   // flood this island away
                islands++
            }
        }
    }
    return islands
}

// Flood-fill: sink every connected LAND cell to WATER so it is never recounted.
private fun sinkIsland(grid: Array<CharArray>, row: Int, col: Int) {
    val outOfBounds = row !in grid.indices || col !in grid[0].indices
    if (outOfBounds || grid[row][col] != LAND) return

    grid[row][col] = WATER
    sinkIsland(grid, row + 1, col)
    sinkIsland(grid, row - 1, col)
    sinkIsland(grid, row, col + 1)
    sinkIsland(grid, row, col - 1)
}
```

Both are O(rows·cols) time. The second one *tells its own story*: named
constants, a guard clause, a helper whose name states its job, and a comment on
the one non-obvious idea (why we overwrite the grid). That is the difference
between "coding" and "communication" on the rubric.

**Walkthrough and changing state:** scanning `(0,0)` finds land, so
`sinkIsland` rewrites the three connected cells `(0,0)`, `(0,1)`, `(1,0)` to
water; only after that does `islands` become `1`. The scan later reaches `(1,3)`,
sinks `(1,3)`, `(2,3)`, `(2,2)`, and increments `islands` to `2`. Every later
visit sees water, which is the evidence that no component can be counted twice.
The verification artifact is the mutated all-water grid plus `islands == 2`.

**Traversal choice and steps:**

1. Define the four neighbours and the bounds rule.
2. Scan every cell.
3. When an unvisited land cell appears, mark it immediately and start one
   traversal.
4. Visit each reachable land neighbour once.
5. Increment the component count once per traversal, not once per cell.

DFS and BFS both cost O(rows·cols) time and O(rows·cols) worst-case auxiliary
space. Recursive DFS is shortest but can overflow the call stack on a long
component; BFS uses an explicit queue and should mark cells when enqueuing.
DSU is worth the extra machinery mainly when cells/edges arrive over time or
many connectivity queries follow. If mutation is forbidden, keep a separate
`BooleanArray`/visited grid. See [13 · Graphs
Fundamentals](13-graphs-fundamentals.md).

> 💡 **Deferring detail is a strength, not a dodge.** Saying *"I'll assume a
> helper `isValid(row, col)` that bounds-checks, and implement it once the main
> flow is clear"* keeps the interviewer focused on your high-level structure. Just
> remember to actually write the helper before time runs out.

> ⚠️ **Kotlin API traps to code correctly under pressure** (from the accuracy
> rules in [25 · Kotlin Toolkit](25-kotlin-toolkit.md)):
>
> - When the platform's Kotlin version supports `kotlin.collections.ArrayDeque`,
>   use `addLast`/`removeLast` for a stack and `addLast`/`removeFirst` for a
>   queue; avoid mixing it with Java deque verbs.
> - `PriorityQueue` needs an explicit `compareBy { }` for anything but natural
>   order.
> - `Int` overflows at ~2.1 billion, so sums may need `Long`.
> - Use `lo + (hi - lo) / 2` (or `(lo + hi) ushr 1`) for binary-search midpoints
>   to avoid overflow.

---

## 5. Testing without a compiler

You may have a run button, but you cannot rely on one in every coding interview.
Verifying by hand is a *scored skill*, not an afterthought — and doing it
unprompted is a strong-hire signal.

**In one line.** Pick a tiny input, write down every variable that changes, and
walk one row per step until the return value is forced — that is a **dry run**.

**🧠 Why it works — the mechanism, step by step.**

1. A bug is a state you did not expect. Writing the state makes the surprise
   visible.
2. Saying the row out loud lets the interviewer follow, and often they spot the
   off-by-one the same moment you do.
3. The table is also your proof: you did not just "think it looked right".

**🤔 In plain English.** Pretend the compiler is gone. If you cannot fill the
next row, you do not yet understand your own code.

The technique is the **dry-run table**: pick a small concrete input and trace
your program's state, one row per step.

### The dry-run table technique

Take a concrete input and tabulate the variables that change. Example — tracing
the classic longest-substring-without-repeating window on `"abcabcbb"`:

**Paraphrased ask:** return the maximum length of a substring containing no
repeated character. The expected result for `"abcabcbb"` is `3`.

“Substring” means contiguous; the repeated-character constraint suggests a
window, and a last-seen map lets `left` jump rather than move one step at a
time. A set-based window is equally O(n) and simpler, but may remove several
characters one by one; brute-force enumeration is O(n²) or worse. The trace
table is the verification artifact.

| `right` | char | window | `left` | best |
|--------|------|--------|--------|------|
| 0 | a | `a` | 0 | 1 |
| 1 | b | `ab` | 0 | 2 |
| 2 | c | `abc` | 0 | 3 |
| 3 | a | `bca` | 1 | 3 |
| 4 | b | `cab` | 2 | 3 |
| 5 | c | `abc` | 3 | 3 |
| 6 | b | `cb` | 5 | 3 |
| 7 | b | `b` | 7 | 3 |

The `seen` map after the same steps (last index of each character) is why
`left` jumps rather than crawling:

| `right` | `seen` map (char→idx) |
|--------|------------------------|
| 0 | a:0 |
| 1 | a:0 b:1 |
| 2 | a:0 b:1 c:2 |
| 3 | a:3 b:1 c:2 |
| 4 | a:3 b:4 c:2 |
| 5 | a:3 b:4 c:5 |
| 6 | a:3 b:6 c:5 |
| 7 | a:3 b:7 c:5 |

Walking this table *out loud* proves the window slides correctly and `left`
jumps past the previous occurrence. If a row contradicts your expectation, you've
found the bug — before the interviewer does.

### Choosing test cases (the checklist)

Don't test random inputs — test the **categories that break code**:

| Category | Why it breaks things |
|----------|----------------------|
| **Happy path** | Confirms the core logic at all |
| **Empty / null** | The #1 uncaught crash |
| **Single element** | Loops and two-pointers often degenerate |
| **All same values** | Duplicate handling, infinite-loop risk |
| **Duplicates** | Breaks dedup logic and set assumptions |
| **Negatives** | Breaks greedy, prefix sums, `abs`, sign assumptions |
| **Already sorted / reverse sorted** | Best/worst case for many algorithms |
| **Max size** | Overflow and O(n²)-too-slow surface here |
| **Overflow boundary** | Sum/product near `Int.MAX_VALUE` — use `Long`? |

> 💡 Pick **2–3** of these that are *most likely to break your specific
> solution*, not all nine. For a prefix-sum problem, test negatives and overflow.
> For a two-pointer problem, test single-element and all-same. Targeted beats
> exhaustive.

For each test, write the **expected state** as well as the final answer: pointer
positions, map entries, queue/heap contents, or mutated cells. “Answer is `3`”
is useful; “after index 4, `left == 2`, window is `cab`, answer is `3`” is much
easier to audit.

### Tracing a loop invariant out loud

Beyond examples, state the **invariant** — the property that's true at every
iteration — and check it holds. For binary search:

**Say this.**

> *"My invariant is: if the target exists, it's always within `[lo, hi]`. Each
> step I discard a half that can't contain it, so the invariant is preserved and
> the range shrinks — so it must terminate, and when `lo > hi` the target isn't
> present."*

Narrating the invariant proves *correctness*, not just *passing-my-examples*.
That is the difference between the "verification" rubric scoring you a pass
versus a strong signal. The invariant-first mindset is built in
[02 · Problem-Solving Framework](02-problem-solving-framework.md).

For a normal sorted-array search with inclusive bounds:

1. Start with `lo = 0`, `hi = a.lastIndex`.
2. Compute `mid = lo + (hi - lo) / 2`.
3. Return if `a[mid]` matches.
4. If `a[mid] < target`, set `lo = mid + 1`; otherwise set `hi = mid - 1`.
5. Stop when `lo > hi` and return the agreed “not found” value.

Example: `[1,3,5,7]`, target `6` checks `3`, then `5`, then `7`, then
returns `-1`.
Cost: O(log n) time and O(1) space. If duplicates require the **first** or
**last** match, do not return immediately—use the boundary-search form in
[07 · Binary Search](07-binary-search.md).

> 📖 **Go deeper:** [Verify step](02-problem-solving-framework.md#step-6--verify-5-7-min) ·
> [The dry-run table](02-problem-solving-framework.md#the-dry-run-table) ·
> [Ten-minute review](27-cheatsheet.md#10-ten-minute-pre-interview-review)

---

## 6. Debugging under pressure

Your code will sometimes be wrong on the first dry-run. That's fine and expected
— **how you debug is itself scored.** Flailing (randomly changing lines) reads as
a red flag; a systematic method reads as senior.

```mermaid
flowchart TD
    A["Dry-run fails"] --> B["Narrow: which input is the smallest that breaks?"]
    B --> C["Locate: add a mental/printed state trace at the suspect line"]
    C --> D["Re-check the invariant at that point"]
    D --> E{"Invariant<br/>violated?"}
    E -->|Yes| F["The bug is upstream of here — move the trace earlier"]
    E -->|No| G["Bug is downstream — move the trace later"]
    F --> H["Fix the line that first breaks the invariant"]
    G --> H
    H --> I["Re-run the SAME failing case, then re-run the others"]
```

The systematic method, in words:

1. **Narrow the failing case.** Find the *smallest* input that reproduces the bug.
   `[2,1]` is easier to reason about than `[5,3,8,1,9,2]`.
2. **Add a state trace.** Verbalise (or write) the value of the key variables at
   the suspect point: *"at this line, `left` should be 2 but I think it's 1."*
3. **Re-check the invariant.** Where does the property you rely on first stop
   holding? That's your bug's location.
4. **Check the boundaries.** Off-by-one in loop bounds, `<=` vs `<`, and index
   `+1`/`-1` are the most common culprits — inspect them first.
5. **Fix and re-verify the *same* case, then the others.** Don't declare victory
   after fixing one input; re-run your other test cases to be sure you didn't
   break them.

**Tiny example:** suppose a no-duplicate window moves `left` directly to
`lastSeen + 1`. On `"abba"`, the old `a` at index `0` must not move `left`
backwards after `left` already reached `2`. The first broken state exposes the
fix: `left = maxOf(left, lastSeen + 1)`. Re-run `"abba"` and expect maximum
length `2`.

### Staying calm

- **Narrate the debugging**, don't go silent. *"This is off by one — let me check
  my loop bound"* turns a scary moment into evidence of methodical thinking.
- **A found bug is a good sign, not a bad one.** It means your testing works.
  Interviewers *want* to see you catch your own mistakes.
- **Breathe and slow down.** Under adrenaline the instinct is to type faster;
  the correct move is to slow down and reason. Ninety careful seconds beats five
  frantic minutes.

---

## 7. The rubrics

Interviewers usually fill in a
**rubric** (the score sheet they complete after the round) and write a
recommendation. The axis *names* differ by company and change over time, but
almost every coding round maps to roughly **four dimensions**. This mirrors the
four scoring axes in [01 · The Interview
Landscape](01-interview-landscape.md).

| Dimension | The question it answers | Weak signal | Strong signal |
|-----------|-------------------------|-------------|---------------|
| **Problem solving** | Can they get from problem to correct approach? | Waits to be led; guesses | Structures it, considers options, justifies the choice |
| **Coding** | Is the implementation clean and correct? | Buggy, cramped, unreadable | Clean, well-named, correct, idiomatic |
| **Verification / testing** | Do they check their own work? | Declares "done" untested | Tests unprompted, catches own bugs |
| **Communication** | Can the interviewer follow and collaborate? | Silent; can't be led | Narrates, takes hints well, explains trade-offs |

### The hire / no-hire ladder

Most companies collapse the rubric into a recommendation on a scale like:
**strong no-hire → no-hire → leaning hire → hire → strong hire.** The
**debrief committee** (the post-loop meeting that reads written feedback) weighs
that write-up, which is why legible reasoning matters more than a silent correct
answer.

```mermaid
flowchart LR
    A["Strong<br/>no-hire"] --> B["No-hire"] --> C["Leaning<br/>hire"] --> D["Hire"] --> E["Strong<br/>hire"]
    B -.->|"solved it, but silent<br/>and untested"| C
    D -.->|"solved cleanly, narrated,<br/>tested, took a hint well"| E
```

- **"Leaning hire"** typically = *got there, but* needed hints, or was slow, or
  didn't test — a solve with rough edges.
- **"Hire"** = solved cleanly and independently, communicated well, tested.
- **"Strong hire"** = all of that *plus* the intangibles: proposed multiple
  approaches with trade-offs, drove the conversation, handled a curveball
  gracefully, wrote code you'd merge. The interviewer leaves *wanting* to work
  with you.

### What some companies add

- **Google.** Google says that it uses the same rubrics for every candidate for a role and asks open-ended questions
  ([how we hire](https://www.google.com/about/careers/applications/how-we-hire/), read on 27 December 2026). Candidates commonly
  report a separate conversation about "Googleyness and leadership": working with others, handling unclear situations,
  admitting what you do not know. In coding rounds, expect questions about *why* a solution is right.
- **Amazon.** Amazon has 16 published
  [Leadership Principles](https://www.amazon.jobs/content/en/our-workplace/leadership-principles), and candidates commonly
  report questions about them in most rounds, coding rounds included: *"tell me about a time you disagreed with a teammate on an
  approach."* One interviewer is a **Bar Raiser**, a trained person from outside the hiring team, who leads the final discussion and,
  [as Amazon describes it](https://www.aboutamazon.com/news/workplace/amazon-bar-raiser), decides together with the hiring
  manager. Prepare these stories as seriously as algorithms (see [§9](#9-behavioural-and-lp-prep)).

> ⚠️ **Rubric names vary and companies change them.** Do not treat the labels
> above as official for any specific company or year. The *shape* — problem
> solving, coding, verification, communication, plus a values/leadership axis —
> is stable; the exact wording is not.

> 📖 **Go deeper:** [Four scoring axes](01-interview-landscape.md#2-the-four-scoring-axes) ·
> [Company profiles](01-interview-landscape.md#3-company-by-company)

---

## A complete mock interview, written out and scored

So far you have seen the parts. Here is a whole round, about as well as a prepared but ordinary
candidate would do it: a good approach, one wrong start, one real bug, one silence that lasted too
long. Read it once for the story. Then cover the candidate's lines and say your own.

**What the interviewer reads out.** *"We keep app settings, and we want to know their history. Design a
small class. `set(key, value, time)` says that a setting got a value at that time. `get(key, time)`
returns the value the setting had at that time."* That is all. It is vague on purpose.

### Minutes 0–5: what is being asked?

> **Candidate:** *"Let me say it back. I store versions of each setting. When I ask for a time, I
> want the value that was in force then. Let me write an example."*

```text
set("theme", "light", 1)
set("theme", "dark", 4)
set("theme", "light", 9)
get("theme", 4) -> dark
get("theme", 5) -> ?
```

> **Candidate:** *"At time 5 nothing was set. I think it should still be dark, because the last change
> before 5 was at 4. Is that right?"*
>
> **Interviewer:** *"Yes."*
>
> **Candidate:** *"And before the first change, at time 0? I would return null."*
>
> **Interviewer:** *"Fine."*
>
> **Candidate:** *"Do the times arrive in order, or can someone report an old change later? And how
> many calls are we talking about?"*
>
> **Interviewer:** *"In order, for now. Say a few hundred thousand calls."*

*What the interviewer notes:* the question about time 5 removed the main ambiguity, with an example
instead of a general "what about edge cases?". The question about the order will decide the
data structure.

### Minutes 5–12: a wrong start, and a better one

> **Candidate:** *"My first thought is a map in a map: key to time to value. Then `get` is one lookup.
> … No. Look at my example: for time 5 there is no entry. I would have to go back 4, 3, 2 until I find
> one, and times could be far apart. A hash map finds exact matches, and I need the **nearest earlier**
> one."*
>
> **Candidate:** *"The simple version that works: for each key, a list of versions. `set` appends, `get`
> walks through the list and remembers the last version that is not later than the time. `get` costs
> the length of the list, and with a hundred thousand changes of one key and as many reads that is 10
> billion steps. Too slow."*

Then she says nothing. She looks at the screen for almost a minute.

> **Interviewer:** *"What are you thinking about?"*
>
> **Candidate:** *"Sorry. I was wondering whether I need a sorted map. But the times come in order, so my
> list is already sorted. I can use binary search on it. I look for the first version that is later
> than the time; the answer is the one before. `set` stays constant, `get` becomes logarithmic. Shall I
> write that?"*
>
> **Interviewer:** *"Go ahead."*

*Note:* a wrong idea, rejected with her own example in half a minute, is a good sign. The silence is not:
the thought behind it was fine, and nobody could hear it. She did ask before she started to type.

### Minutes 12–27: the code

She writes, and says what each part is for: *"a small class for a version; a map from key to its list;
`getOrPut` creates the list the first time."*

```kotlin
class SettingsHistory {
    private class Version(val time: Int, val value: String)
    private val history = HashMap<String, ArrayList<Version>>()

    fun set(key: String, value: String, time: Int) {
        history.getOrPut(key) { ArrayList() }.add(Version(time, value))
    }

    fun get(key: String, time: Int): String? {
        val versions = history[key] ?: return null
        var low = 0
        var high = versions.size
        while (low < high) {
            val middle = low + (high - low) / 2
            if (versions[middle].time < time) low = middle + 1 else high = middle
        }
        return versions[low].value
    }
}
```

There is a mistake in it. Find it before you read on.

### Minutes 27–36: she tests it herself

> **Candidate:** *"Before I say I am done, I will run `get("theme", 5)`. I expect dark. The times are 1,
> 4, 9."*

| `low` | `high` | `middle` | its time | earlier than 5? | then |
|---:|---:|---:|---:|---|---|
| 0 | 3 | 1 | 4 | yes | `low = 2` |
| 2 | 3 | 2 | 9 | no | `high = 2` |

> **Candidate:** *"`low` is 2, and I return version 2, light, from time 9. That is the future! I said
> 'the one before' and did not write it. So `low - 1`. And if I ask for exactly 4? With `<`, version 1 is
> not counted as earlier, `low` stops at 1, and `low - 1` gives light from time 1. Also wrong. I want
> the first version that is **later** than the time, so the test must be 'not later': `<=`."*
>
> **Candidate:** *"And when nothing is early enough, `low` is 0, and I must return null."*

```kotlin
class SettingsHistory {
    private class Version(val time: Int, val value: String)
    private val history = HashMap<String, ArrayList<Version>>()

    fun set(key: String, value: String, time: Int) {
        history.getOrPut(key) { ArrayList() }.add(Version(time, value))
    }

    /** The value in force at [time], or null if the key had none yet. */
    fun get(key: String, time: Int): String? {
        val versions = history[key] ?: return null
        var low = 0                              // versions before low are not later than time
        var high = versions.size                 // versions from high on are later
        while (low < high) {
            val middle = low + (high - low) / 2
            if (versions[middle].time <= time) low = middle + 1 else high = middle
        }
        return if (low == 0) null else versions[low - 1].value
    }
}
```

> **Candidate:** *"Again: 5 gives index 1, dark. 4 gives dark. 0 gives null. 20 gives the last one. An
> unknown key gives null in the first line."*
>
> **Interviewer:** *"What if two changes have the same time?"*
>
> **Candidate:** *"I had not thought of that. Both are in the list, in the order they came. I look for
> the first **later** one, so I land behind both and take the second. The last one wins. I think that is what
> you would want, but I would write it in the comment."*

*Note:* she found her own mistake by tracing one well-chosen input, and then looked for its neighbours
(the exact time, nothing early enough) instead of only repairing the case in front of her. Time 20, which she adds in the second round, matters too: the first version would have
crashed there, because `low` ends at 3, one past the last index, and the same `low - 1` cures it. She missed the
question of equal times, but reasoned it out from the code.

### Minutes 36–45: cost and a changed rule

> **Candidate:** *"`set` is constant time, amortised, because the list sometimes grows. `get` is one hash
> lookup and a binary search, so O(log m) for m versions of that key. Memory is one entry per `set`,
> forever."*
>
> **Interviewer:** *"Now the changes may arrive out of order."*
>
> **Candidate:** *"Then my list is no longer sorted, and that was the reason for the binary search. I could
> insert at the right place, but that moves everything behind it. A `TreeMap` from time to value for each
> key keeps itself sorted: `set` and `get` both O(log m), and `floorEntry(time)` is exactly 'the last one not
> later'. With equal times, the later call would overwrite."*
>
> **Interviewer:** *"And if the history gets too long?"*
>
> **Candidate:** *"I would ask how far back anyone needs to look. If it is 30 days, I can delete older versions,
> but must keep the last one before the limit, because it is still in force at the start of the window."*

### The score sheet

An interviewer writes something like this, usually within a day. The names of the four axes are those of
[section 7](#7-the-rubrics); real forms differ.

| Axis | Evidence that can be quoted | Practice mark (1–4) |
|---|---|---:|
| **Problem solving** | Cleared up the ambiguity with an example. Rejected her first structure for the right reason. Saw that "in order" makes the list sorted. Handled the changed rule by saying which assumption broke | **3.5** |
| **Coding** | Compact, well named, right structure. The binary search was wrong in two ways at first | **3** |
| **Verification** | Traced without being asked, found both mistakes and the missing case. Needed a prompt for equal times | **3.5** |
| **Communication** | Clear at every decision and asked before coding. One long silence; the interviewer had to ask | **3** |

**A likely summary:** *"Would hire. Solved the problem with no hints, found and fixed her own bug, adapted well
to the follow-up. Would like to hear more of the thinking when she is stuck."*

Two small changes would have made this a weaker round *with the same final code*. If she had said "done" at
minute 27 and the interviewer had found the wrong version, verification would drop to 1 or 2, and coding
with it. If she had begun with the binary search and never mentioned the slow version or the reason, nobody
could tell whether she had worked it out or remembered it.

And one change would have made it stronger: a single sentence in the silent minute. *"I am deciding between a
sorted map and my list; give me a moment."*

### Use it with a friend

Give your friend a problem from the [core set](22-study-plan-and-problem-sets.md#5-the-150-problem-core-set) that
you have not seen, and this sheet. The interviewer has only four duties: read the problem *vaguely*, answer
questions briefly, ask "what are you thinking?" after 30 seconds of silence, and write down **quotes, not
impressions**.

```text
Problem:                                   Date:
Restated it, and asked:
First idea, and why it was kept or dropped:
Slow version and its cost, said at minute:
Asked before coding?  yes / no
Mistakes in the code, and who found them:
Inputs tested without being asked:
Longest silence:
Changed rule: what did they say first?
Marks 1-4:  problem ___  coding ___  verification ___  communication ___
One thing to change next time:
```

A mark of 1 means no evidence, 2 evidence with serious gaps, 3 solid, 4 better than you would expect. Only the last
line matters for the next mock. One thing, not five.

---

## 8. Company by company

Do not memorise a fixed loop from this playbook. [01 · The Interview
Landscape](01-interview-landscape.md) owns the company-process profiles; your
recruiter owns the current process for your role, level, location, and team.

Use company information only to change **how you practise**:

| Emphasis to confirm | Preparation delta |
|---|---|
| Faster coding rounds | Rehearse shorter clarify/plan windows without dropping narration or testing |
| Deeper algorithm follow-ups | Practise proving complexity, handling changed constraints, and comparing alternatives |
| Practical/editor-based coding | Work in a real IDE and practise reading, debugging, and extending existing code |
| Leadership/values evaluation | Prepare concrete STAR stories with your actions, trade-offs, and measured results |
| Role or domain depth | Review the team's domain and be ready to explain relevant project decisions |

### May you use an AI assistant?

Ask this before every single round. The answers are opposite at different companies, and they change.
As of 27 December 2026:

- **Google:** AI tools are not permitted in interviews, says its
  [hiring page](https://www.google.com/about/careers/applications/how-we-hire/), and its
  [interview tips](https://www.google.com/about/careers/applications/interview-tips/) add Google Search. One exception has been reported: in May 2026,
  [Business Insider](https://africa.businessinsider.com/news/google-plans-to-let-software-engineers-use-ai-assistants-in-job-interviews/dwks07x)
  wrote, and a Google spokesperson confirmed, that a pilot in the second half of the year would let some software-engineering
  candidates (junior to mid-level roles, selected teams in the US at first) use Gemini in a "code comprehension" round. Unless your recruiter says that your round belongs to it, assume that both are forbidden.
- **Meta:** many interviews now include an assistant inside the CoderPad editor, and candidates are *expected* to use it. No other AI
  tool is allowed ([hiring process](https://www.metacareers.com/hiring-process/)). Kotlin is among the supported languages, and there is
  a practice session in your career profile.
- **Microsoft:** no help from AI unless it is explicitly allowed
  ([hiring tips](https://careers.microsoft.com/v2/global/en/hiring-tips)).
- **Everyone else:** ask. *"May I use an AI assistant, autocompletion or documentation in this round, and is one built into the editor?"*

**Where it is forbidden,** switch off the completion in your own editor before you share the screen, and leave notes closed. Using a
forbidden tool can end the process, whatever the code looks like.

**Where it is expected,** the clock changes more than the score sheet. Typing takes less time; reading, checking and deciding take
more. Four habits carry over:

1. Say your approach *before* you ask the assistant for anything. Otherwise nobody can tell whose idea it was.
2. Ask for one bounded piece: *"write the binary search for the last version not later than `time`"*, not *"solve this"*.
3. Read the answer aloud against your invariant. In the [mock](#a-complete-mock-interview-written-out-and-scored), generated code
   with `<` in place of `<=` would look just as convincing as the right version.
4. Run or trace your own test inputs, and correct mistakes yourself.

What an unaided round tests with "can you write this?" becomes "can you tell whether this is right?". The second question needs the
same knowledge.

> 📖 **Go deeper:** [Company by company](01-interview-landscape.md#3-company-by-company) ·
> [Levels change everything](01-interview-landscape.md#4-levels-change-everything)

---

## 9. Behavioural and LP prep

Coding gets you *considered*; **behavioural rounds** (the interviews that score
how you work with people, not your code) often decide *close calls*. Don't wing them. **LP** here means
Amazon's **leadership principles** — the values statements interviewers grade
stories against.

### STAR — the format that keeps you concrete

Answer every behavioural question as a **STAR** story (Situation, Task, Action,
Result):

| Letter | Means | Keep it… |
|--------|-------|----------|
| **S**ituation | The context, briefly | 1–2 sentences — set the scene, don't narrate the whole project |
| **T**ask | *Your* specific responsibility | Make clear what *you* owned |
| **A**ction | What *you* did (not "we") | The bulk — specific decisions, trade-offs, and *why* |
| **R**esult | The outcome, quantified | Numbers if you have them ("cut latency 40%", "shipped 2 weeks early") |

```mermaid
flowchart LR
    S["Situation<br/>(context)"] --> T["Task<br/>(your role)"] --> A["Action<br/>(what YOU did)"] --> R["Result<br/>(quantified)"]
    A -. "most of your airtime<br/>lives here" .-> A
```

> 💡 **Say "I", not "we".** The interviewer is scoring *your* contribution. "We
> shipped it" tells them nothing about you; "I proposed the caching layer and
> drove the migration" does. And always land the **Result** — a story without an
> outcome feels unfinished.

**Mini-example—disagreement:**

1. **Situation:** two designs blocked a release decision.
2. **Task:** I owned choosing a safe path before the deadline.
3. **Action:** I listed failure modes, measured likely load, ran a small
   experiment, and documented why we chose the simpler design.
4. **Result:** we shipped on time and avoided the retry spike the experiment
   predicted.

Expected delivery: Situation/Task under 30 seconds, Action for roughly 60–90
seconds, a measurable Result, then one specific answer to “what would you change?”

### The story bank — build ~8 reusable stories

Don't memorise an answer per question — that's brittle. Instead build a **bank of
~8 real stories** from your experience, each rich enough to be *re-angled* to
many questions. Prepare these themes:

| # | Story theme | Also answers questions about… |
|---|-------------|-------------------------------|
| 1 | **Conflict with a colleague** | disagreement, communication, empathy |
| 2 | **A failure / mistake** | ownership, learning, resilience, "are right, a lot" |
| 3 | **Leadership / driving something** | initiative, influence without authority |
| 4 | **Ambiguity** — unclear requirements | dealing with uncertainty, bias for action |
| 5 | **A data-driven decision** | analytical judgement, "dive deep" |
| 6 | **A tight deadline / crunch** | prioritisation, delivering results, working under pressure |
| 7 | **Disagreeing with your manager** | backbone, "have backbone; disagree and commit" |
| 8 | **Your biggest impact** | ownership, scope, "think big", customer obsession |

Write each as bullet-point STAR (not a script — scripts sound robotic and break
under follow-ups). Practise telling each in **~2 minutes**, then handling the
inevitable *"why did you do it that way?"* and *"what would you do differently?"*
follow-ups.

### Amazon's Leadership Principles — special handling

Expect questions about Amazon's **16 Leadership Principles** across the loop. You don't need 16 separate stories — map your ~8 bank stories onto
the LPs (one story covers several).

Prioritise the heavy hitters: **Customer Obsession, Ownership, Invent and
Simplify, Dive Deep, Have Backbone (Disagree and Commit), Deliver Results, Are
Right (A Lot), Bias for Action.** Expect the Bar Raiser to probe *depth* —
metrics, your specific decisions, what you'd change.

> ⚠️ **Prep behavioural *early*, not the night before.** Strong stories need to be
> *recalled* smoothly and survive follow-ups — that takes rehearsal. Candidates
> routinely ace the coding and lose the offer on a vague, "we"-heavy behavioural
> round.

> 📖 **Go deeper:** [STAR method (Wikipedia)](https://en.wikipedia.org/wiki/Situation,_task,_action,_result) ·
> [Amazon Leadership Principles](https://www.amazon.jobs/content/en/our-workplace/leadership-principles) ·
> [Tech Interview Handbook · behavioural](https://www.techinterviewhandbook.org/behavioral-interview/)

---

## 10. Remote and virtual specifics

Most loops are now virtual, which introduces mechanics that trip up
otherwise-prepared candidates. Practise the *environment*, not just the problems.

- **Tools and rules.** Check what is allowed ([section 8](#may-you-use-an-ai-assistant)) and set up
  your machine accordingly the day before.
- **Shared editors vary.** Some provide execution and highlighting; others are
  effectively plain text with no autocomplete or run button. Practise writing
  correct Kotlin in a **plain text editor** so you're not lost without IDE
  crutches. Know your standard-library APIs from memory.
- **Screen-share etiquette.** Close everything else. Silence notifications.
  Ask permission before opening docs: *"May I check the official Kotlin
  documentation for the exact `PriorityQueue` signature?"* Saying you are
  opening a page is not permission; if they say no, state your API assumption
  and continue.
- **Keep a scratch area.** Reserve the top of the editor (or a side pane) for
  your examples, the approach, and your dry-run table. Structure signals
  organised thinking and keeps *you* oriented.
- **Audio > everything.** Because they can only *hear* you, over-narrate slightly
  compared to in-person. Confirm you can be heard at the start. A good headset is
  worth it.
- **Have a backup.** Phone hotspot ready, recruiter's number saved. If your
  connection drops, calm recovery is a fine signal; panic is not.

> 💡 **Rehearse in the actual conditions:** open a plain, un-highlighted text
> editor, start a 25-minute timer, share your screen to a friend, and solve a
> medium out loud. The gap between "I can solve this in my IDE" and "I can solve
> this in a bare editor while narrating on a call" is exactly what this practice
> closes.

---

## 11. Failure modes and their fixes

The ways candidates lose are predictable. Find your tendencies here and drill the
fix *before* the loop. Each mode costs points for a specific reason — the fix is
a behaviour you can rehearse.

**Silent coding.**
- **What it looks like.** Long stretches of quiet typing while the interviewer
  watches the cursor.
- **Why it loses points.** They can only score spoken reasoning. Silence looks
  the same as being stuck, so the communication box stays empty even if the
  function is correct — and that written note follows you into the debrief.
- **The fix.** Narrate every decision (see [§2](#2-thinking-out-loud)). If you
  need to think, say *"give me 20 seconds"*.

**Jumping to code.**
- **What it looks like.** Coding at minute 2 with no restated contract and no
  plan.
- **Why it loses points.** The first 15 minutes are where they score "do they
  understand the problem?". Implementing the wrong contract wastes the coding
  budget on a function you then have to rewrite.
- **The fix.** Enforce the 0–15 min clock: clarify → brute → optimise →
  **buy-in** → code.

**Over-optimising early.**
- **What it looks like.** Chasing the perfect O(n) before anything runs.
- **Why it loses points.** A half-finished optimal solution is an incomplete
  program. Interviewers can score a working brute force plus a described
  improvement; they cannot score code that never returns an answer.
- **The fix.** Get a correct brute force *first*; optimise second. A running
  program scores.

**Freezing.**
- **What it looks like.** A blank screen and rising panic.
- **Why it loses points.** Five silent minutes produce no evidence on any
  rubric axis. The interviewer cannot hint at a thought they cannot hear, so
  the round stalls instead of recovering.
- **The fix.** Fall back to brute force out loud; ask a *specific* question;
  write down what you *do* know.

**Arguing with the interviewer.**
- **What it looks like.** Defending a wrong approach; treating a hint as an
  attack.
- **Why it loses points.** Collaboration is on the rubric. Digging in — even
  when you are right — reads as "hard to work with", which is a values miss
  independent of the algorithm.
- **The fix.** Treat every hint as a gift. *"Good point, let me reconsider."*

**Not testing.**
- **What it looks like.** *"I think that's it"* with no dry-run.
- **Why it loses points.** Verification is its own scored axis. Declaring done
  untested tells them you will ship unreviewed code, even if this particular
  function happens to be right.
- **The fix.** Always dry-run unprompted (see [§5](#5-testing-without-a-compiler)).

**Poor time management.**
- **What it looks like.** 30 minutes of coding and no time to test.
- **Why it loses points.** The clock in [§1](#1-the-45-minute-clock) exists
  because testing and follow-ups are scored. A correct-looking function that
  was never traced is still an unverified claim.
- **The fix.** Budget the clock; if behind, get *something* complete
  (see [§1](#when-youre-behind-schedule)).

**Mumbling complexity.**
- **What it looks like.** *"It's probably O(n)-ish?"*
- **Why it loses points.** Complexity is a claim you must justify. Hedging
  without a reason tells them you cannot see which loop dominates, which is a
  problem-solving miss even when the code is accidentally linear.
- **The fix.** State time **and** space with a one-line justification,
  confidently. Practise saying it.

> ⚠️ **Arguing with the interviewer is the most self-inflicted no-hire.** Even if
> you're *right*, digging in reads as "hard to work with". Acknowledge the point,
> reason through it, and adjust. Collaboration is on the rubric.

> 📖 **Go deeper:** [Timed mocks](22-study-plan-and-problem-sets.md#8-timed-practice-and-mock-cadence) ·
> [Thinking out loud](#2-thinking-out-loud) ·
> [Testing without a compiler](#5-testing-without-a-compiler)

---

## 12. The 24 hours before, and the day of

Cramming the night before **lowers** your score — it costs you the sleep that
your working memory and composure depend on. Treat the final day like an athlete
before a match: taper, don't train.

### The 24 hours before

- [ ] **Light review only** — skim your solve-log one-line insights and [27 ·
      Cheatsheet](27-cheatsheet.md). Reinforce, don't cram.
- [ ] **Do 1–2 *easy* problems** to feel fluent and confident — not hards that
      could rattle you.
- [ ] **Re-read your ~8 behavioural stories** as bullets, out loud once.
- [ ] **Confirm the logistics:** time zone, platform, allowed language, links,
      working camera/mic/headset, recruiter's number.
- [ ] **Sleep.** Full night. This is the single most impactful thing you can do.
- [ ] **Do not** learn a *new* topic. It won't stick and it will shake your
      confidence.
- [ ] **Do not** grind hard problems and spiral if you miss one.
- [ ] **Do not** stay up late. Tired brains freeze, forget APIs, and miss
      edge cases.

### The day-of pre-flight checklist

- [ ] Environment: quiet room, door closed, notifications **off**, water nearby.
- [ ] Tech: camera, mic, **headset** tested; stable internet; **phone hotspot**
      backup ready; recruiter's number saved.
- [ ] Tools: the interview platform open and loaded; a **plain text scratch**
      editor open; pen and paper for diagrams.
- [ ] Body: eaten something, hydrated, used the restroom, brief walk to settle
      nerves.
- [ ] Mindset: it's a **collaboration**, not an interrogation. The interviewer
      *wants* you to succeed — they need to fill the role.
- [ ] First 5 minutes plan rehearsed: **restate → clarify → examples → approach →
      buy-in → code.** Run your process on autopilot so nerves can't derail it.

```mermaid
flowchart LR
    A["Night before:<br/>sleep + light review"] --> B["Morning:<br/>pre-flight checklist"]
    B --> C["First 5 min:<br/>clarify + examples"]
    C --> D["Run the clock<br/>(section 1)"]
    D --> E["Narrate throughout<br/>(section 2)"]
    E --> F["Test unprompted<br/>(section 5)"]
```

> 💡 **The interviewer is on your side.** Open reqs cost the team time and money;
> they are hoping you're the answer. Walk in treating them as a collaborator you're
> pair-programming with, and both your composure and your score improve.

> 📖 **Go deeper:** [Ten-minute review](27-cheatsheet.md#10-ten-minute-pre-interview-review) ·
> [Readiness checklist](22-study-plan-and-problem-sets.md#the-readiness-checklist) ·
> [Timed mocks](22-study-plan-and-problem-sets.md#8-timed-practice-and-mock-cadence)

---

## Check yourself

1. It is minute 16. You have a correct O(n²) idea, and a feeling that O(n) is possible, but no plan. What do you say, and what do
   you do next?
2. The interviewer asks: *"Are you sure about that `<`?"* You are fairly sure. What is a good answer?
3. Rewrite as something an interviewer can quote: *"It's a hash map, so it's fast."*
4. In the mock, why was `get("theme", 5)` a better first test than `get("theme", 9)`?
5. Your friend's feedback after a mock is: "Good job, a bit nervous." What do you ask?
6. Tell a story of yours in STAR form in two minutes. Count how often you said "we". What was *your* decision, and what was the result?

<details>
<summary><b>Answers</b></summary>

1. Say both facts: *"I have a correct O(n²) solution. I think the repeated scan can go, but I do not see how yet. May I think about it
   for two minutes, and otherwise write the O(n²) version?"* Then keep to it. Finished and slow, with the waste named, is worth more
   than fast and unfinished.
2. Do not defend it and do not just change it. Test it: *"Let me check with an element equal to the target."* The question may be a hint,
   or the interviewer may want to see how you deal with doubt. Tracing answers both.
3. For example: *"Each lookup is O(1) on average, and I do one per element, so the whole pass is O(n) on average, with O(n) extra memory for
   the map."*
4. At 9 there is an exact match, and the wrong code returns the right value (version 2 *is* time 9). A test in which right and wrong code
   agree shows nothing. A time between two changes separates them.
5. For quotes and times: *"When did I first mention the cost? Where was I silent? Which of my sentences did you not understand?"* That is why the
   sheet asks for evidence.
6. There is no model answer. If "we" appears more than two or three times, or there is no result, tell it again. Good results have a number
   or a visible consequence, and you should be ready for "what would you do differently?".

</details>

You now know the order of a round, what to say in each part of it, and what ends up on the sheet. The next step is not a chapter but a date:
arrange one mock for this week and use the sheet above.

➡️ In the reading order: **[24 · Competitive Programming](24-competitive-programming.md)**, if you want contests for speed, or need
fast input for online assessments. Otherwise [25](25-kotlin-toolkit.md) to [28](28-resources-and-links.md) are there to look things up.

---

## 📚 References & further reading

**Coding-round craft**
- [Tech Interview Handbook · study cheatsheet](https://www.techinterviewhandbook.org/algorithms/study-cheatsheet/) — clarify/test checklists that match the 45-minute clock.
- [interviewing.io](https://interviewing.io/) — anonymous mock interviews with real engineers, plus recorded examples.
- [Pramp](https://www.pramp.com/) — free peer-to-peer mocks for the talk-out-loud habit; since July 2024 the sessions run on Aced Practice.

**Behavioural & LP**
- [Tech Interview Handbook · behavioural](https://www.techinterviewhandbook.org/behavioral-interview/) — STAR structuring for the stories interviewers score.
- [STAR method (Wikipedia)](https://en.wikipedia.org/wiki/Situation,_task,_action,_result) — the situation-task-action-result frame in one page.
- [Amazon Leadership Principles](https://www.amazon.jobs/content/en/our-workplace/leadership-principles) — the rubric Amazon behavioural rounds map to almost verbatim.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | [AlgoMonster #3](https://algo.monster/liteproblems/3) | Medium | Dry-run & debugging example (§5–§6) — window trace on `"abcabcbb"` and left-pointer clamp on `"abba"` |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | Code-quality comparison (§4) — cryptic vs readable grid flood-fill |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | [AlgoMonster #704](https://algo.monster/liteproblems/704) | Easy | Loop-invariant narration (§5) — inclusive `[low, high]` trace on `[1, 3, 5, 7]` |
| 981 | [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | [AlgoMonster #981](https://algo.monster/liteproblems/981) | Medium | 🧩 The complete mock — boundary search over sorted versions, with a `TreeMap` follow-up |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) | [README](README.md) | [24 · Competitive Programming](24-competitive-programming.md) |

