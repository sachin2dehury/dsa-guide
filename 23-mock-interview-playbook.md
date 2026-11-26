# 23 · The Interview Playbook

> **The algorithm is half the score.** Two candidates write the same correct
> function; one gets a strong-hire (hire enthusiastically) and one gets a
> no-hire (do not hire). The difference is everything *around* the code — how
> they clarified, narrated, tested, and recovered. This chapter is the playbook
> for the 45 minutes that decide the offer: a minute-by-minute clock, verbatim
> scripts you can say out loud, clarifying checklists, interview-quality coding,
> compiler-free testing, the real scoring rubrics (the score sheets interviewers
> fill in), and how to prepare differently for each company.

> 🧠 **Reframe:** An interviewer cannot score thoughts that stay inside your head.
> Treat the 45-minute coding round as **collaborative pair-programming with an explicit
> audit trail**: your spoken restatement, complexity check, buy-in question, and manual
> dry run are the exact quotes the interviewer pastes into the hiring packet.

**Where this fits:** Read after [01 · The Interview Landscape](01-interview-landscape.md) and [02 · The Problem-Solving Framework](02-problem-solving-framework.md). Rehearse these scripts during the timed mocks scheduled in [22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md).

> ⚠️ **Read [01 · The Interview Landscape](01-interview-landscape.md) first** if
> you haven't — it covers *what each company tests*. This chapter is about *how to
> perform*. Loop shapes and rubric names vary by team, level, location and year;
> company-specific notes below summarise recently reported patterns, not a
> guaranteed 2026 process. **Your recruiter is the authoritative source.**

**In this chapter:**
[The 45-minute clock](#1-the-45-minute-clock) ·
[Thinking out loud](#2-thinking-out-loud) ·
[Clarifying checklist](#3-the-clarifying-question-checklist) ·
[Interview-quality code](#4-writing-interview-quality-code) ·
[Testing without a compiler](#5-testing-without-a-compiler) ·
[Debugging under pressure](#6-debugging-under-pressure) ·
[The rubrics](#7-the-rubrics) ·
[Company by company](#8-company-by-company) ·
[Behavioural & LP prep](#9-behavioural-and-lp-prep) ·
[Remote specifics](#10-remote-and-virtual-specifics) ·
[Failure modes](#11-failure-modes-and-their-fixes) ·
[24 hours before](#12-the-24-hours-before-and-the-day-of) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 1. The 45-minute clock

The single biggest avoidable mistake is **poor time management** — coding for 30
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

#### A decoded example

> **Paraphrased prompt:** Given a list of non-negative request costs and a target,
> return the length of the shortest contiguous block whose sum reaches the target;
> return `0` if no block does.

| Field | Candidate's note |
|---|---|
| **Given** | `costs: IntArray`, all values non-negative; `target > 0` |
| **Asked** | Minimum **length**, not the block itself; `0` means impossible |
| **Constraints** | Assume up to roughly `10^5` values; sum in `Long` if bounds permit overflow |
| **Hidden signals** | “Contiguous” + non-negative values means expanding only increases the sum and shrinking only decreases it |
| **Target** | O(n) time, O(1) extra space |
| **Verification** | Invariant: before advancing `right`, every removable left prefix has already been removed; trace `[2,3,1,2,4,3]`, target `7` |

**Expected outcome:** the sample returns `2`, for the block `[4,3]`.

**Alternatives and trade-offs:** checking every start/end pair is O(n²) and is a
useful baseline. Prefix sums plus binary search can reach O(n log n) **because
non-negative values make the prefix sums non-decreasing**. The same condition
permits the simpler O(n) sliding window. If negatives are allowed, neither this
binary-search variant nor the simple window is valid; route to the prefix-sum
techniques in [06 · Two Pointers and Sliding
Window](06-two-pointers-and-sliding-window.md).

**Operational steps:**

1. Start `left = 0`, `windowSum = 0L`, and `best = infinity`.
2. Move `right` forward and add the new value.
3. While `windowSum >= target`, record the current length.
4. Remove `costs[left]` and advance `left`; repeat while the window stays valid.
5. Return `0` if `best` never changed.

**Why/cost/pitfall:** non-negative values make pointer movement safe. Both
pointers move only forward, at most `n` times each, so the nested `while` is
**O(n) amortised** (total inner-loop steps across the whole run, not per
outer iteration), not O(n²); extra space is O(1). Updating `best` after
removing the left value is the common off-by-one bug.

### A concrete 45-minute mock: what a strong candidate produces

Use the decoded example above. The checkpoints are deliberately observable:
each phase ends with something the interviewer can score.

| Clock | Candidate says / does | Artifact produced |
|---|---|---|
| **00:00–02:00** | “Let me restate it: I need the shortest contiguous block meeting the threshold, or zero. Are all costs non-negative, and can the total exceed `Int`?” | Correct contract and assumptions |
| **02:00–05:00** | Writes the sample and two edges: `[] → 0`, `[8], 7 → 1`; confirms whether empty input is valid | Expected outputs, not just inputs |
| **05:00–08:00** | “The baseline tries every start and extends right: O(n²) time, O(1) space.” | Correct fallback |
| **08:00–12:00** | “Non-negativity makes the sum monotone. I can expand right and shrink left while valid, visiting each index at most twice: O(n), O(1). If negatives existed, I would need a different approach.” | Evidence, trade-off, complexity |
| **12:00–13:00** | “Does that approach match what you want me to implement?” | Explicit buy-in |
| **13:00–27:00** | Codes a guard, `left`, `windowSum: Long`, and `best`; narrates why shrinking cannot skip a shorter valid block | Readable implementation plus invariant |
| **27:00–33:00** | Dry-runs the changing state below; notices that `best` must update **before** removing `costs[left]` | Trace and self-correction |
| **33:00–38:00** | Runs impossible, one-element, exact-target, and overflow-oriented cases | Targeted edge evidence |
| **38:00–42:00** | States O(n) time because each pointer moves at most `n` times; O(1) auxiliary space | Defended complexity |
| **42:00–45:00** | Handles follow-up: “To return indices, store the best `(left,right)` when `best` changes.” | Adaptability without rewriting |

The core trace should be visible in the scratch area. First the running
state, then which windows you actually recorded.

| `right` | added | sum before shrink | `left` after | `best` |
|---:|---:|---:|---:|---:|
| 0 | 2 | 2 | 0 | ∞ |
| 1 | 3 | 5 | 0 | ∞ |
| 2 | 1 | 6 | 0 | ∞ |
| 3 | 2 | 8 | 1 | 4 |
| 4 | 4 | 10 | 3 | 3 |
| 5 | 3 | 9 | 5 | 2 |

Windows recorded while shrinking (same `right` values as above):

| `right` | valid windows recorded | removed | sum after |
|---:|---|---|---:|
| 0 | none | none | 2 |
| 1 | none | none | 5 |
| 2 | none | none | 6 |
| 3 | `[2,3,1,2] → 4` | 2 | 6 |
| 4 | `[3,1,2,4] → 4`; `[1,2,4] → 3` | 3, 1 | 6 |
| 5 | `[2,4,3] → 3`; `[4,3] → 2` | 2, 4 | 3 |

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
for its own sake. This is **the single most under-rated skill** and the one that
most separates a hire from a no-hire at equal coding ability. The interviewer is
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

The recovery *is* the signal. Handling a mistake calmly scores *higher* than
never making one, because real engineering is full of wrong turns.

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
> [Pramp](https://www.pramp.com/)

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

Big-tech interviewers don't score on vibes — they fill out a structured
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

### The two intangibles companies name explicitly

- **Google — "Googleyness & leadership" and general cognitive ability (GCA).**
  Google publicly frames its hiring around GCA (structured thinking, not
  trivia), role-related knowledge, and "Googleyness" (comfort with ambiguity,
  collaboration, intellectual humility). Expect a behavioural/Googleyness round,
  and expect coding rounds to probe your *reasoning*, not just the final answer.
- **Amazon — Leadership Principles in *every* round.** Amazon's 16 Leadership
  Principles are graded across the loop, *including* coding rounds — an
  interviewer may pivot from your solution to *"tell me about a time you
  disagreed with a teammate on an approach."* The Bar Raiser (a trained
  interviewer outside the hiring team) can veto an otherwise-positive loop. Prep
  LP (leadership-principle) stories as seriously as algorithms
  (see [§9](#9-behavioural-and-lp-prep)).

> ⚠️ **Rubric names vary and companies change them.** Do not treat the labels
> above as official for any specific company or year. The *shape* — problem
> solving, coding, verification, communication, plus a values/leadership axis —
> is stable; the exact wording is not.

> 📖 **Go deeper:** [Four scoring axes](01-interview-landscape.md#2-the-four-scoring-axes) ·
> [Company profiles](01-interview-landscape.md#3-company-by-company)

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

**Meta-specific caveat:** the process is recruiter-dependent. As of **September
2026**, Meta's official preparation guide describes **typically 4–6
conversations** spanning coding, design, and behavioural evaluation; it does not
establish a universal “design starts at E5” cutoff. Confirm the exact mix and
timing for your loop.

> 📖 **Go deeper:** [Company by company](01-interview-landscape.md#3-company-by-company) ·
> [Levels change everything](01-interview-landscape.md#4-levels-change-everything)

---

## 9. Behavioural and LP prep

Coding gets you *considered*; **behavioural rounds** (the interviews that score
how you work with people, not your code) frequently decide *close calls* — and
at Amazon they're graded in **every** round. Don't wing them. **LP** here means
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

Amazon grades its **16 Leadership Principles** across the loop, including in
coding rounds. You don't need 16 separate stories — map your ~8 bank stories onto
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

➡️ Next: **[24 · Competitive Programming](24-competitive-programming.md)** — the
optional accelerator: contests, speed, and the topic ladder beyond interview DSA.

---

## 📚 References & further reading

**Coding-round craft**
- [Tech Interview Handbook · study cheatsheet](https://www.techinterviewhandbook.org/algorithms/study-cheatsheet/) — clarify/test checklists that match the 45-minute clock.
- [interviewing.io](https://interviewing.io/) — anonymous mock interviews with real engineers, plus recorded examples.
- [Pramp](https://www.pramp.com/) — free peer-to-peer mocks for the talk-out-loud habit.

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
| 209 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | [AlgoMonster #209](https://algo.monster/liteproblems/209) | Medium | 45-minute mock walkthrough (§1) — question decode, buy-in, and shrinking-window trace |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | [AlgoMonster #704](https://algo.monster/liteproblems/704) | Easy | Loop-invariant narration (§5) — inclusive `[low, high]` trace on `[1, 3, 5, 7]` |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) | [README](README.md) | [24 · Competitive Programming](24-competitive-programming.md) |

