# 🧠 Data Structures & Algorithms — The Big-Tech Interview Guide

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A **deeply detailed, Kotlin-first** guide to data structures, algorithms and
problem-solving for interviews at **Google, Meta, Amazon, Microsoft, Apple,
Netflix** and other top product companies — plus competitive programming.

This is not a template dump. Every technique here comes with the **invariant that
makes it correct**, the **signals that tell you to reach for it**, the **bugs that
kill it**, and the **follow-up questions interviewers actually ask**. Every chapter
ends with **12 or more curated problems**; broad chapters have larger sets. Several
are fully worked from brute force to optimal, with dry-run tables.

> **New here?** Start with **[00 · How to Use This Guide](00-how-to-use-this-guide.md)**,
> then **[02 · The Problem-Solving Framework](02-problem-solving-framework.md)**.
> The framework is the thing that makes the rest transferable.

---

## 🔤 Plain-English Jargon Translator (for Beginners)

If you are brand new to algorithms, interview guides can feel like a wall of buzzwords. Pin down these eight core terms in plain English first — every chapter builds on them:

| Term | Plain-English meaning | Concrete example |
|---|---|---|
| **Time complexity (`Big-O`)** | How the number of operations grows as the input size `n` grows — a step counter, not a stopwatch. | Scanning a list of `n` items once is `O(n)`; comparing every pair is `O(n²)`. |
| **Space complexity** | How much *extra* working memory your code allocates beyond the input itself (including recursive call-stack frames). | Keeping two index variables costs `O(1)` extra space; copying the array costs `O(n)`. |
| **Brute force** | The straightforward, no-tricks baseline that checks every possibility. Slow on purpose, and always your starting point. | Checking all `n(n - 1) / 2` pairs to see if any two numbers add up to `target`. |
| **Invariant** | A condition that stays true before and after every step of your loop or recursion — the safety rail that proves a shortcut never skips the real answer. | In binary search: *"if the target exists, it is still inside `[low, high]`."* |
| **Monotonicity** | Moving in one direction never reverses the trend (e.g. adding positive numbers only increases a sum; a predicate flips from `false` to `true` only once). | Because all weights are positive, expanding a window can only make its sum larger, never smaller. |
| **Amortised `O(1)`** | An operation that occasionally does a burst of work, but averages out to a small constant number of steps per item over the whole run. | Moving `left` inside a `while` loop during a sliding window: `left` can advance at most `n` times in total across all `n` steps of `right`. |
| **Subarray vs. Subsequence** | A **subarray / substring** is a contiguous slice with no gaps; a **subsequence** keeps left-to-right order but may skip elements. | In `[1, 2, 3, 4]`, `[2, 3]` is a subarray; `[1, 4]` is a subsequence (not a subarray). |
| **Dry run** | Tracing your code by hand on a tiny input (3–5 items), writing down each variable at every step to catch off-by-one bugs before running it. | Stepping through `low = 0, high = 3` row by row in a state table. |

> 🧠 **Reframe:** You do not pass coding interviews by memorising 300 solutions. You pass by spotting **what work the brute force repeats**, picking the data structure or invariant that deletes that repetition, and proving in one sentence why the shortcut is legal.

---

## 🗺️ How the guide fits together

This guide teaches each idea in a repeatable **decode → compare → walkthrough →
verify** format:

1. **Decode** the question into inputs, output, constraints, guarantees, hidden
   clues, and a target complexity.
2. **Compare** plausible approaches instead of jumping to the first familiar
   template.
3. **Walk through** the chosen invariant on a concrete input before coding.
4. **Verify** the Kotlin implementation with edge cases, a dry run, and justified
   time/space complexity.

```mermaid
flowchart TD
    S["Start: 00 How to learn"] --> R["22 Study plan<br/>driver from week one"]
    R --> F["Foundations: 01–03<br/>landscape · framework · complexity"]
    F --> C["Core tools: 04–12<br/>arrays · hashing · pointers · trees · heaps"]
    C --> G["Graph fundamentals: 13"]
    C --> A["Algorithmic tools: 15–19 + core 20<br/>backtracking · DP · bits · trie · union-find"]
    G --> P["Synthesis: 21<br/>pattern recognition"]
    A --> P
    G -.-> O["Target-dependent<br/>14 advanced graphs<br/>specialist parts of 20"]
    A -.-> O
    P --> M["Delivery: 23<br/>mock interview playbook"]
    M --> K["Kotlin fluency: 25–27<br/>toolkit · templates · cheatsheet"]
    K --> V{"Can you solve an unseen<br/>problem and explain why?"}
    R -.->|"weekly problems + reviews"| C
    R -.->|"weekly problems + reviews"| P
    V -->|Not yet| R
    V -->|Yes| X["Interview-ready baseline"]
```

### The question-decoding card

Before choosing an algorithm, write these six lines. The output is a compact
decision record—not a guess based on a keyword. It works by separating facts from
assumptions before a familiar pattern can pull you toward an illegal solution.

| Signal to extract | Question to ask | What it directs |
|---|---|---|
| **Given** | What are the input types and shape? Sorted? Graph? Stream? | Candidate data structures |
| **Asked** | Return a value, construct an answer, count ways, or optimise something? | Search, construction, counting, or optimisation family |
| **Constraints** | How large can `n`, values, and memory become? | Target time and space complexity |
| **Guarantees** | Non-negative? Unique? Connected? A solution always exists? | Which optimisations are legal |
| **Hidden clues** | Contiguous, monotonic, repeated queries, top-k, dependencies? | Likely patterns worth comparing |
| **Verification target** | What tiny, boundary, and adversarial cases could break the idea? | Dry-run and test plan |

| Stage | Expected checkpoint before moving on |
|---|---|
| **Decode** | A one-sentence restatement plus the six-line card |
| **Compare** | Brute force and at least one upgrade, with trade-offs |
| **Walkthrough** | A small input where every state change is explained |
| **Verify** | Kotlin code, dry-run table, edge cases, and justified complexity |

The chapters supply the tools; [02 · Problem-Solving Framework](02-problem-solving-framework.md)
turns this format into an interview routine, and
[22 · Study Plan](22-study-plan-and-problem-sets.md) makes it repeatable.
For a complete beginner-friendly example—with signals, alternatives, numbered
pointer moves, expected output, complexity, and pitfalls—follow the
[worked learning loop in chapter 00](00-how-to-use-this-guide.md#a-concrete-learning-loop-walkthrough).

---

## 📚 The chapters

### Part 0 — Foundations

| # | Chapter | What's inside |
|---|---------|---------------|
| 00 | [How to Use This Guide](00-how-to-use-this-guide.md) | The real skill being tested · why most prep fails · the learning loop · reading paths · why Kotlin |
| 01 | [The Interview Landscape](01-interview-landscape.md) | Loop structures & rubrics · Google/Meta/Amazon/Microsoft/Apple/Netflix · what each weights · topic tiers · online assessments |
| 02 | [The Problem-Solving Framework](02-problem-solving-framework.md) | ⭐ **CLEAR + Verify** · clarify scripts · the bottleneck→upgrade table · correctness arguments · the stuck protocol · two full worked examples |
| 03 | [Complexity Analysis](03-complexity-analysis.md) | Big-O/Ω/Θ · deriving bounds · recursion trees & Master Theorem · amortised analysis · space (incl. the call stack) · **constraints → algorithm** · drills |

### Part 1 — Core data structures

| # | Chapter | What's inside |
|---|---------|---------------|
| 04 | [Arrays & Strings](04-arrays-and-strings.md) | Memory model · in-place write-pointer · reversal & rotation · prefix sums · difference arrays · 2-D matrices · Kadane · cyclic sort · index-as-hash |
| 05 | [Hashing](05-hashing.md) | How hash tables really work · `hashCode`/`equals` · frequency & index maps · composite keys · grouping · rolling hash · when hashing is wrong |
| 06 | [Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) | Opposite & same direction · fixed and variable windows · the monotonicity requirement · frequency-map windows · at-most-k → exactly-k |
| 07 | [Binary Search](07-binary-search.md) | One invariant-first template · lower/upper bound · **binary search on the answer** · rotated arrays · 2-D search · the classic infinite-loop bugs |
| 08 | [Sorting & Intervals](08-sorting-and-intervals.md) | The Ω(n log n) lower bound · merge/quick/heap/counting/radix · quickselect · stability & comparators · **interval families** · sweep line |
| 09 | [Stacks, Queues & Monotonic Structures](09-stacks-and-queues.md) | Stack/queue/deque mechanics · min-stack · expression parsing · **monotonic stack** (next greater, histogram) · **monotonic deque** |
| 10 | [Linked Lists](10-linked-lists.md) | Dummy heads · reversal (iterative & k-groups) · **Floyd's cycle detection proved** · merging · palindrome in O(1) space · least-recently-used (LRU) cache |
| 11 | [Trees & BSTs](11-trees-and-bst.md) | All traversals incl. iterative & Morris · why inorder on a BST is sorted · **the DFS return-value design pattern** · lowest common ancestor (LCA) · serialise · BST ops & balancing |
| 12 | [Heaps & Priority Queues](12-heaps-and-priority-queues.md) | Implicit array heap · sift up/down · **why heapify is O(n)** · top-K · two-heaps median · k-way merge · skyline |

### Part 2 — Graphs

| # | Chapter | What's inside |
|---|---------|---------------|
| 13 | [Graphs — Fundamentals](13-graphs-fundamentals.md) | Representations · **the implicit graph** · BFS (and why it gives shortest paths) · DFS colours · cycle detection · topological sort · components · bipartite · grids |
| 14 | [Graphs — Shortest Paths, MST & Beyond](14-graphs-advanced.md) | Which-algorithm decision table · **Dijkstra + why negatives break it** · 0-1 BFS · Bellman–Ford · Floyd–Warshall · minimum spanning tree (MST) via cut property · strongly connected components (SCC) · bridges · Euler · flow (briefly) |

### Part 3 — Algorithmic techniques

| # | Chapter | What's inside |
|---|---------|---------------|
| 15 | [Recursion & Backtracking](15-recursion-and-backtracking.md) | The call-stack model · recursion trees → complexity · **choose/explore/un-choose** · subsets, permutations, combinations · the duplicate-skip rule *proved* · pruning · N-Queens, Sudoku, word search |
| 16 | [Greedy](16-greedy.md) | ⭐ **When is greedy correct?** · exchange arguments · greedy-stays-ahead · counterexample hunting · greedy vs DP · interval scheduling · jump game · gas station · Huffman |
| 17 | [Dynamic Programming](17-dynamic-programming.md) | ⭐ The flagship. The **5-step recipe** · brute force → memo → table → space-optimised · finding the state · all 10 families: linear, knapsack, grid, two-sequence, palindrome, interval, bitmask, tree, digit, **state machines (the whole stock family unified)** |
| 18 | [Bit Manipulation](18-bit-manipulation.md) | Two's complement · Kotlin's `and`/`shl`/`ushr` · the essential idioms proved · the XOR toolkit · bitmask-as-set · subset enumeration |
| 19 | [Math, Number Theory & Geometry](19-math-and-number-theory.md) | Overflow safety · GCD & Bézout · sieves & factorisation · **modular arithmetic & fast power** · combinatorics & Catalan · probability, reservoir sampling & Fisher–Yates · geometry with cross products |
| 20 | [Advanced Data Structures](20-advanced-data-structures.md) | Trie (incl. binary trie for max-XOR) · **Union-Find** · segment tree + lazy propagation · Fenwick · sparse table & binary lifting · least-recently-used and least-frequently-used (LRU/LFU) caches · TreeMap/TreeSet · Knuth–Morris–Pratt (KMP) & Z · sketches |

### Part 4 — Strategy & reference

| # | Chapter | What's inside |
|---|---------|---------------|
| 21 | [Pattern Recognition](21-pattern-recognition.md) | ⭐ The decision engine. **Constraints → complexity** · **keyword → tool** · master flowcharts · *"what must be true for this to be legal?"* · confusable pairs · brute-force upgrade paths · drills |
| 22 | [Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) | ⭐ Spaced repetition & the solve log · **4-week / 12-week / 6-month plans** · Blind 75 vs NeetCode 150 vs Grind 75 · a curated ~150-problem core set by pattern · plateau troubleshooting |
| 23 | [The Interview Playbook](23-mock-interview-playbook.md) | The 45-minute budget · **verbatim scripts** for thinking out loud · clarifying checklists · bad-vs-good code · testing without a compiler · rubrics · company-by-company · behavioural/LP prep |
| 24 | [Competitive Programming](24-competitive-programming.md) | CP vs interviews (honestly) · platforms & rating tiers · contest strategy & stress testing · **Kotlin for CP** (fast IO, boxing, JVM) · the topic ladder · a rating roadmap |
| 25 | [The Kotlin Interview Toolkit](25-kotlin-toolkit.md) | Every API you need · `IntArray` vs `Array<Int>` · `ArrayDeque` not `Stack` · `PriorityQueue` comparators · `TreeMap` methods · **negative modulo**, bitwise operator names, boxing traps |
| 26 | [Copy-Paste Templates](26-templates.md) | Correct, commented Kotlin templates for every technique in the guide, each with "use when" and complexity |
| 27 | [Cheatsheet](27-cheatsheet.md) | Complexity tables for every structure & algorithm · n → allowed complexity · math identities · the 20 most common bugs · a 10-minute pre-interview review |
| 28 | [Resources & Master Problem Index](28-resources-and-links.md) | ⭐ Curated platforms, references, visualisers, courses and books — plus **every one of the 489 problems in this guide**, linked to LeetCode and AlgoMonster side by side, with difficulty and the chapters that reference it |

---

## 🚀 Suggested paths

These are route summaries, not full study instructions. Chapter
[00 · Reading order](00-how-to-use-this-guide.md#5-reading-order) explains when to
choose each route; [22 · Study Plan](22-study-plan-and-problem-sets.md) supplies
the weekly steps, problem sets, review schedule, and exit checkpoints.

| You are… | Read this |
|---|---|
| **Complete beginner (*"starting from zero"*)** | Read the [Plain-English Jargon Translator](#-plain-english-jargon-translator-for-beginners) above → [00 · How to Use This Guide](00-how-to-use-this-guide.md) → [02 · Problem-Solving Framework](02-problem-solving-framework.md) → [03 · Complexity Analysis](03-complexity-analysis.md), then work through Part 1 ([04 · Arrays & Strings](04-arrays-and-strings.md) onwards) alongside [25 · Kotlin Toolkit](25-kotlin-toolkit.md). |
| **Rusty, ~3 months out** | Start [22 · Study Plan](22-study-plan-and-problem-sets.md) in week one while reading 00 → 01 → 02 → 03, then learn 04–13, 15–19, and the core parts of 20 as the schedule calls for them. Add 14 and specialist parts of 20 only when the target role or problem set needs them. |
| **4 weeks out** | [02](02-problem-solving-framework.md) + [03](03-complexity-analysis.md) → [21](21-pattern-recognition.md) twice → the ⭐ problems in [22](22-study-plan-and-problem-sets.md) → [23](23-mock-interview-playbook.md) + mocks |
| **Fine at mediums, dying on hards** | Use [21 · Pattern Recognition](21-pattern-recognition.md) and your [solve log](22-study-plan-and-problem-sets.md) to identify the gap. Prioritise [17 · DP](17-dynamic-programming.md); add [14 · Advanced Graphs](14-graphs-advanced.md) or specialist [20 · Advanced DS](20-advanced-data-structures.md) only when your targets require them. |
| **Interviewing tomorrow** | [27 · Cheatsheet](27-cheatsheet.md) → [26 · Templates](26-templates.md) → [23 · Playbook](23-mock-interview-playbook.md). Then sleep. |
| **Looking for problems to solve** | [28 · Master Problem Index](28-resources-and-links.md) — all 489 problems with LeetCode and AlgoMonster links side by side, filterable by chapter and difficulty |
| **Doing contests / OAs** | [24 · Competitive Programming](24-competitive-programming.md) + [25 · Kotlin Toolkit](25-kotlin-toolkit.md) fast-IO section |
| **Staring at a problem, no idea** | [21 · Pattern Recognition](21-pattern-recognition.md), then the stuck protocol in [02](02-problem-solving-framework.md#the-stuck-protocol) |

---

## 🧭 The 60-second decision engine

The full version lives in [21 · Pattern Recognition](21-pattern-recognition.md).
This is the pocket edition. Use it after decoding and before coding to form a
hypothesis, never to skip the proof. Constraints remove approaches that are too
slow; structural guarantees decide which remaining approach is legal.

1. Read `n` and derive the fastest complexity you likely need.
2. Extract structural clues such as **sorted**, **contiguous**, **top-k**, or
   **dependencies**.
3. Open the linked canonical chapter and check the method's required condition.
4. Compare it with the brute force, walk through a small input, then verify the
   promised complexity.

**Small example.** Suppose `n = 200_000`, values are non-negative, and the question
asks for the longest contiguous segment under a budget. The scale rules out
`O(n²)`; **contiguous + non-negative** suggests a
[sliding window](06-two-pointers-and-sliding-window.md). The expected choice is an
`O(n)` time, `O(1)` extra-space window—not merely "sliding window because the table
said so." The complete decode, alternatives, walkthrough, and pitfalls appear in
the [worked example in chapter 01](01-interview-landscape.md#worked-question-decoding-example).

**Pitfall:** a keyword is not permission. If the values can be negative, the same
window movement may be wrong. [Chapter 21](21-pattern-recognition.md) teaches the
legality checks and confusable alternatives.

### Suggestive complexity heuristics

These are starting points, not laws. Here `n` means the number of materialised
items or states the algorithm may process. Constants, pruning, repeated test cases,
and the work inside each state can move the practical boundary.

| Approximate materialised size | Sometimes plausible target | Reach for |
|---|---|---|
| `n` below about 10 | `O(n!)` can be plausible when each permutation is cheap | [Permutation backtracking](15-recursion-and-backtracking.md) |
| `n` around 10–12 | `O(n!)` only with very cheap branches and strong pruning/symmetry | [Pruned backtracking](15-recursion-and-backtracking.md); otherwise seek a smaller state space |
| `n ≤ 22` | `O(2ⁿ)` | [Subsets](15-recursion-and-backtracking.md), [bitmask DP](17-dynamic-programming.md) |
| `n ≤ 100` | `O(n³)` | [Floyd–Warshall](14-graphs-advanced.md), [interval DP](17-dynamic-programming.md) |
| `n ≤ 5,000` | `O(n²)` | [2-D DP](17-dynamic-programming.md) |
| `n ≤ 10⁵` | `O(n log n)` | [Sort](08-sorting-and-intervals.md) · [heap](12-heaps-and-priority-queues.md) · [binary search](07-binary-search.md) |
| `n ≤ 10⁶` | `O(n)` | [Two pointers](06-two-pointers-and-sliding-window.md) · [prefix sums](04-arrays-and-strings.md) · [hashing](05-hashing.md) |
| Huge **numeric/search range**, but compact input | `O(log range)` | [Binary search on the answer](07-binary-search.md) · [math](19-math-and-number-theory.md) |

A bound such as `answer ∈ [0, 10⁹]` may invite logarithmic search over the
**answer range**. It does not mean an algorithm can read one billion materialised
input items in `O(log n)`.

### Keywords tell you the tool

| The problem says… | Reach for |
|---|---|
| "sorted array" | [Two pointers](06-two-pointers-and-sliding-window.md) / [binary search](07-binary-search.md) |
| "contiguous subarray" | [Sliding window](06-two-pointers-and-sliding-window.md) / [prefix sums or Kadane](04-arrays-and-strings.md) |
| "subsequence" (non-contiguous) | [DP](17-dynamic-programming.md) |
| "kth largest / smallest" | [Heap](12-heaps-and-priority-queues.md) or [quickselect](08-sorting-and-intervals.md) |
| "all subsets / permutations" | [Backtracking](15-recursion-and-backtracking.md) |
| "count the number of ways" | [DP](17-dynamic-programming.md) / [combinatorics](19-math-and-number-theory.md) |
| "minimise the maximum" | [Binary search on the answer](07-binary-search.md) |
| "shortest path" | [BFS](13-graphs-fundamentals.md) / [Dijkstra](14-graphs-advanced.md) |
| "prerequisites / ordering" | [Topological sort](13-graphs-fundamentals.md) |
| "groups / connected / merge" | [Union-Find](20-advanced-data-structures.md) / [DFS](13-graphs-fundamentals.md) |
| "next greater / smaller" | [Monotonic stack](09-stacks-and-queues.md) |
| "window maximum" | [Monotonic deque](09-stacks-and-queues.md) |
| "prefix / autocomplete" | [Trie](20-advanced-data-structures.md) |
| "intervals" | [Sort by start or end](08-sorting-and-intervals.md) + [greedy](16-greedy.md)/[sweep line](08-sorting-and-intervals.md) |
| "cycle" | [Fast/slow pointers](10-linked-lists.md) / [DFS colours](13-graphs-fundamentals.md) |
| "O(1) extra space" | [Pointers](06-two-pointers-and-sliding-window.md) · [XOR](18-bit-manipulation.md) · [index-as-hash](04-arrays-and-strings.md) |
| "streaming / can't store it" | [Heap](12-heaps-and-priority-queues.md) · [reservoir sampling](19-math-and-number-theory.md) |
| "median" | [Two heaps](12-heaps-and-priority-queues.md) |
| "both play optimally" | [Minimax DP](17-dynamic-programming.md) |
| "modulo 10⁹+7" | [Counting DP](17-dynamic-programming.md) / [combinatorics](19-math-and-number-theory.md) |

---

## 📐 What's inside every chapter

Every technique follows the same template, so you can compare tools and know where
to look:

| Section | What it gives you |
|---------|-------------------|
| **In one line** | The elevator pitch |
| 🌍 **Real-world analogy** | The idea without code |
| 🧠 **Why it works** | ⭐ The **invariant** and proof sketch—the part that survives a correctness follow-up |
| **Diagram** + 🤔 **In plain English** | A mermaid diagram plus a table naming every box |
| **Kotlin template** | Correct, commented at the decision points, and verified to compile |
| ⏱️ **Complexity** | Time *and* space, each justified in one line |
| 🎯 **How to recognise it** | The literal phrases and constraints that trigger this tool |
| 🐛 **Bugs & edge cases** | The specific mistakes people make here |
| 🎤 **How interviewers probe it** | The realistic follow-ups, with answers |
| 📋 **Problem set** | 12 or more problems; broad chapters have larger sets. Several are fully worked (brute force → insight → code → dry run → variants), and the rest are drill cards giving what the problem asks, the signal that identifies it, why the approach works, and Complexity. **Watch out** is optional and appears only where there is a real trap |
| 📇 **Problem index** | Every problem referenced anywhere in that chapter, sorted by number, with its LeetCode statement and [AlgoMonster](https://algo.monster/) walkthrough side by side |

---

## ✅ The golden rules

These are reminders. Their complete workflows, examples, alternatives, and
pitfalls live in [00 · How to Use This Guide](00-how-to-use-this-guide.md),
[02 · Problem-Solving Framework](02-problem-solving-framework.md), and
[23 · Interview Playbook](23-mock-interview-playbook.md).

1. **Never read a solution before you've genuinely struggled for 30–45 minutes.**
   The struggle *is* the learning. Reading feels like progress and mostly isn't.
2. **Always state a brute force first** — in practice and in the room. The
   optimisation almost always comes from staring at what the brute force wastes.
3. **Always be able to say *why* it's correct.** One sentence naming the invariant;
   [chapter 02](02-problem-solving-framework.md) teaches how to build that argument.
4. **Always dry-run your own code** before declaring victory. Finding your own bug
   is a positive signal; having the interviewer find it is not.
5. **Always state time *and* space**, unprompted, with a justification from
   [chapter 03](03-complexity-analysis.md).
6. **Talk the entire time.** A correct silent solution scores worse than a
   well-narrated near-miss.
7. **Track re-solvable problems, not solved problems.** Use the solve log and review
   schedule in [chapter 22](22-study-plan-and-problem-sets.md).
8. **Fix Tier 1 topics before touching
   [segment trees or Fenwick trees](20-advanced-data-structures.md).** Breadth in
   the core patterns is usually more useful than premature specialist study.

---

## 🏷 Honesty policy

- **No fabricated or "leaked" interview questions.** Common question *shapes* are
  described as such.
- **Company details are hedged** — loops and rubrics vary by team, level and year.
  Your recruiter is the authoritative source.
- **Complexities include the awkward cases** — amortised, adversarial worst cases,
  and hidden constants — and call out where "well-known" facts are subtly wrong.
- **Rarely-asked topics are labelled**, so you can defer
  [max-flow](14-graphs-advanced.md) and
  [advanced string structures](20-advanced-data-structures.md) without anxiety.
- **Problem numbers appear only when reliable**; otherwise the title alone.

---

## 📖 External references worth your time

- **LeetCode** — <https://leetcode.com> (study plans + company tags)
- **AlgoMonster** — <https://algo.monster> (pattern decision flowchart + structured per-problem walkthroughs)
- **NeetCode** — <https://neetcode.io> (the 150 / 250 roadmaps)
- **Codeforces** — <https://codeforces.com> · **AtCoder** — <https://atcoder.jp>
- **CP-Algorithms** — <https://cp-algorithms.com> (the best free algorithm reference)
- **Kotlin docs** — <https://kotlinlang.org/docs/home.html>
- *Introduction to Algorithms* (CLRS) for proofs; *Algorithm Design Manual* (Skiena)
  for intuition; *Competitive Programmer's Handbook* (Laaksonen, free) for CP.

---

## 📄 License

This guide is released under the [MIT License](LICENSE) — free to use, share, and
adapt, with attribution.

---

➡️ **Begin: [00 · How to Use This Guide](00-how-to-use-this-guide.md)**

