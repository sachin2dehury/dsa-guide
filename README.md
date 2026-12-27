# 🧠 Data Structures & Algorithms — The Big-Tech Interview Guide

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A **Kotlin-first** guide to data structures, algorithms and problem-solving. It
starts from zero, goes to the depth expected in interviews at **Google, Meta,
Amazon, Microsoft, Apple, Netflix** and other product companies, and covers
competitive programming as well.

> **New here?** Read the short example below, then follow
> [the one path](#-suggested-paths), starting with
> **[00 · How to Use This Guide](00-how-to-use-this-guide.md)**.

---

## 🌱 What this subject is about, in one small problem

Suppose a server log holds the user IDs `[41, 7, 19, 7, 88]` and you must say
whether any user appears twice.

The most direct method compares every ID with every later ID: 41 with 7, 41 with 19,
41 with 7, 41 with 88, then 7 with 19, and so on. Five IDs make 10 pairs, so this is
instant. A log of 100,000 IDs makes about 5 **billion** pairs if nobody appears twice. At 100 million simple steps
a second, a cautious figure for planning, that is about 50 seconds.

Now look at what that method keeps doing. For each ID it walks the list again to
answer the same question: *have I seen this one?* If you write each ID in a notebook
as you meet it, and the notebook can be checked in one step, you only walk the list
once. On our example you write 41, 7, 19, then meet 7, find it in the notebook, and
stop. The 100,000-ID log now needs about 100,000 checks instead of 5 billion.

Those two paragraphs contain the whole subject:

- An **algorithm** is a precise procedure for getting from an input to an answer. The
  slow, obviously correct one you write first is called the **brute force**.
- A **data structure** is a way of arranging data so that one particular question is
  cheap. The notebook is a *hash set*, taught in [chapter 05](05-hashing.md).
- The improvement came from noticing **repeated work** and storing just enough to
  avoid it. Almost every technique in this guide is found that way.

The chapters apply the same routine to harder problems: brute force, repeated work,
better idea, a trace on a small input, and a short argument that the shortcut never
misses an answer. You are not expected to have flashes of insight, and you do not
need to memorise 300 solutions.

---

## 🚀 Suggested paths

### The one path, from zero to professional level

Read the chapters in this order and each one builds on the ones before it. Where a chapter
borrows something small from later on, it explains it on the spot or marks it for a second reading.
It is mostly the numeric order. The two exceptions are that the first part of 15
(recursion) comes before trees, and 14 comes after 20.

| Stage | Read | Why it sits here |
|---|---|---|
| **1. Method** | [00](00-how-to-use-this-guide.md) → [01](01-interview-landscape.md) sections 1–2 → [02](02-problem-solving-framework.md) → [03](03-complexity-analysis.md) | How to work, what is graded, how to attack a problem, how to count its cost |
| **2. Arrays and lookup** | [04](04-arrays-and-strings.md) → [05](05-hashing.md) → [06](06-two-pointers-and-sliding-window.md) → [07](07-binary-search.md) | Four ways to stop re-scanning a list; later chapters use all of them |
| **3. Order and links** | [08](08-sorting-and-intervals.md) → [09](09-stacks-and-queues.md) → [10](10-linked-lists.md) | Sorting, last-in-first-out and first-in-first-out storage, and nodes joined by references |
| **4. Branching data** | [15](15-recursion-and-backtracking.md) up to "Recursion trees" → [11](11-trees-and-bst.md) → [12](12-heaps-and-priority-queues.md) → [13](13-graphs-fundamentals.md) | A function calling itself is the natural way to walk a tree, and a tree is a simple graph |
| **5. Techniques** | rest of [15](15-recursion-and-backtracking.md) → [16](16-greedy.md) → [17](17-dynamic-programming.md) → [18](18-bit-manipulation.md) → [19](19-math-and-number-theory.md) | Dynamic programming avoids solving the same smaller problem twice; backtracking shows where those repeats come from |
| **6. Specialist structures** | [20](20-advanced-data-structures.md) (trie and Union-Find first) → [14](14-graphs-advanced.md) | Weighted-graph algorithms use the heap from 12 and Union-Find from 20 |
| **7. Performance** | [21](21-pattern-recognition.md) → [01](01-interview-landscape.md) in full → [23](23-mock-interview-playbook.md) → [24](24-competitive-programming.md) if you want contests | Choosing the tool on an unseen problem, then doing it aloud against a clock |

Two chapters run beside this path. [22 · Study Plan](22-study-plan-and-problem-sets.md) turns it into
weeks, with the problems to solve in each: 24 weeks at ten hours if you start from zero, 12 if you are
rusty. Set up its [solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) in your first week and read
the rest of it when you reach stage 2. [25 · Kotlin Toolkit](25-kotlin-toolkit.md) explains the Kotlin that the code uses; its
[first program](25-kotlin-toolkit.md#a-first-program) is worth ten minutes before chapter 04.
[26](26-templates.md), [27](27-cheatsheet.md) and [28](28-resources-and-links.md) are for looking things up.

You do not have to finish every page on the first pass. Every chapter from 01 to 26 says at its start
what belongs to a first reading, or when to read it, and what to come back for. Stages 1–4 with their problems are a
sound foundation; stage 5 brings you to interview level; stages 6 and 7 take you
beyond it.

### If you are not starting from zero

| You are… | Read this |
|---|---|
| **Rusty, ~3 months out** | The same path, faster: [Plan B](22-study-plan-and-problem-sets.md#plan-b--the-12-week-core-plan-rusty), from week one. It takes only Dijkstra and Bellman–Ford from 14 and only the first reading of 20; leave the rest until a target role or problem set needs it. |
| **4 weeks out, already solving mediums** | [Plan A](22-study-plan-and-problem-sets.md#plan-a--the-4-week-sprint-already-strong-interview-in-a-month): [02](02-problem-solving-framework.md) + [03](03-complexity-analysis.md) → [21](21-pattern-recognition.md) twice → the ⭐ problems in [22](22-study-plan-and-problem-sets.md) → [23](23-mock-interview-playbook.md) + mocks |
| **Fine at mediums, stuck on hards** | Use [21 · Pattern Recognition](21-pattern-recognition.md) and your [solve log](22-study-plan-and-problem-sets.md) to identify the gap. Prioritise [17 · DP](17-dynamic-programming.md); add [14 · Advanced Graphs](14-graphs-advanced.md) or specialist [20 · Advanced DS](20-advanced-data-structures.md) only when your targets require them. |
| **Interviewing tomorrow** | [27 · Cheatsheet](27-cheatsheet.md) → [26 · Templates](26-templates.md) → [23 · Playbook](23-mock-interview-playbook.md). Then sleep. |
| **Looking for problems to solve** | [28 · Master Problem Index](28-resources-and-links.md) — all 493 problems with LeetCode and AlgoMonster links side by side, listed with chapter and difficulty |
| **Doing contests / online assessments** | [24 · Competitive Programming](24-competitive-programming.md) + the fast-input section of [25 · Kotlin Toolkit](25-kotlin-toolkit.md) |
| **Staring at a problem, no idea** | The stuck protocol in [02](02-problem-solving-framework.md#the-stuck-protocol), then [21 · Pattern Recognition](21-pattern-recognition.md) |

---

## 📚 The chapters

### Part 0 — Foundations

| # | Chapter | What's inside |
|---|---------|---------------|
| 00 | [How to Use This Guide](00-how-to-use-this-guide.md) | One problem worked slowly from brute force · the real skill being tested · why most prep fails · the learning loop · reading paths · why Kotlin |
| 01 | [The Interview Landscape](01-interview-landscape.md) | Loop structures & rubrics · Google/Meta/Amazon/Microsoft/Apple/Netflix · what each weights · topic tiers · online assessments |
| 02 | [The Problem-Solving Framework](02-problem-solving-framework.md) | ⭐ A first worked example · **CLEAR + Verify** · clarify scripts · the bottleneck→upgrade table · correctness arguments · the stuck protocol · two full worked examples |
| 03 | [Complexity Analysis](03-complexity-analysis.md) | Counting steps · logarithms · Big-O/Ω/Θ · deriving bounds · recursion trees & Master Theorem · amortised analysis · space (incl. the call stack) · **constraints → algorithm** · drills |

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
| 21 | [Pattern Recognition](21-pattern-recognition.md) | ⭐ **Five unseen problems thought through aloud, wrong guesses included** · constraints → complexity · **keyword → tool** · master flowcharts · *"what must be true for this to be legal?"* · confusable pairs · brute-force upgrade paths · drills |
| 22 | [Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) | ⭐ Spaced repetition & the solve log · **4-, 12- and 24-week plans, week by week** · when to move on · what to do after falling behind · Blind 75 vs NeetCode 150 vs Grind 75 · a curated ~150-problem core set by pattern · plateau troubleshooting |
| 23 | [The Interview Playbook](23-mock-interview-playbook.md) | The 45-minute budget · **scripts** for thinking out loud · **a complete mock, written out and scored** · clarifying checklists · bad-vs-good code · testing without a compiler · AI rules by company · behavioural prep |
| 24 | [Competitive Programming](24-competitive-programming.md) | CP vs interviews (honestly) · platforms & rating tiers · AI rules in contests · strategy & stress testing · **Kotlin for CP** (fast IO, boxing, deep recursion) · the topic ladder · a rating roadmap |
| 25 | [The Kotlin Interview Toolkit](25-kotlin-toolkit.md) | A first program · containers and what they cost, measured · **reading input** · `IntArray` vs `Array<Int>` · `ArrayDeque` not `Stack` · `PriorityQueue` comparators · `TreeMap` methods · **negative modulo**, bitwise operator names, boxing traps |
| 26 | [Copy-Paste Templates](26-templates.md) | About 90 Kotlin templates, tested against slow versions, each with "use when", what must stay true, a small trace, and the lines that change |
| 27 | [Cheatsheet](27-cheatsheet.md) | Complexity tables for every structure & algorithm · n → allowed complexity · math identities · the 20 most common bugs · a 10-minute pre-interview review |
| 28 | [Resources & Master Problem Index](28-resources-and-links.md) | ⭐ Curated platforms, references, visualisers, courses and books — plus **every one of the 493 problems in this guide**, linked to LeetCode and AlgoMonster side by side, with difficulty and the chapters that reference it |

---

## 🔤 Plain-English Jargon Translator (for Beginners)

You will meet these words from chapter 02 onwards. Each chapter explains them again
where they first matter, so treat this as a list to come back to, not something to
learn before you start.

| Term | Plain-English meaning | Concrete example |
|---|---|---|
| **Time complexity (`Big-O`)** | How the number of steps grows as the input size `n` grows. It counts steps, not seconds. | Reading a list of `n` items once is `O(n)`; comparing every pair is `O(n²)`. |
| **Space complexity** | How much *extra* memory your code uses beyond the input. | Two index variables cost `O(1)`, meaning a fixed amount; a copy of the array costs `O(n)`. |
| **Brute force** | The straightforward method that checks every possibility. Slow, correct, and always your starting point. | Checking all `n(n - 1) / 2` pairs for two numbers that add up to `target`. |
| **Invariant** | A statement that is true before and after every step of a loop. It is how you show a shortcut never skips the answer. | In the log example: *"the notebook holds exactly the IDs read so far."* |
| **Monotonic** | Only ever moving in one direction. | If every number is positive, adding one more to a running total can only raise it. |
| **Amortised `O(1)`** | One step may occasionally be expensive, but the total over a long run is small enough that the average per step is constant. | A growing list occasionally copies itself to a bigger array; spread over all the additions, that is fewer than two copies each if it doubles in size. |
| **Subarray vs. subsequence** | A **subarray** (or **substring**) is a run with no gaps. A **subsequence** keeps the order but may skip items. | In `[1, 2, 3, 4]`, `[2, 3]` is a subarray; `[1, 4]` is only a subsequence. |
| **Dry run** | Tracing code by hand on a tiny input, writing down every variable at each step. | A table with one row per loop iteration. |

---

## 🗺️ How the guide fits together

Each problem, in the chapters and in your own practice, goes through the same four steps:

1. **Decode** the question into inputs, output, constraints, guarantees, hidden
   clues, and a target complexity.
2. **Compare** plausible approaches instead of jumping to the first familiar
   template.
3. **Walk through** the chosen invariant on a concrete input before coding.
4. **Verify** the Kotlin implementation with edge cases, a dry run, and justified
   time/space complexity.

```mermaid
flowchart TD
    S1["1 · Method<br/>00 · 01 · 02 · 03"] --> S2["2 · Arrays and lookup<br/>04 · 05 · 06 · 07"]
    S2 --> S3["3 · Order and links<br/>08 · 09 · 10"]
    S3 --> S4["4 · Branching data<br/>15 first part · 11 · 12 · 13"]
    S4 --> S5["5 · Techniques<br/>rest of 15 · 16 · 17 · 18 · 19"]
    S5 --> S6["6 · Specialist structures<br/>20 · 14"]
    S6 --> S7["7 · Performance<br/>21 · 01 in full · 23"]
    P["22 · Study plan<br/>problems and reviews each week"] -.-> S2
    P -.-> S7
```

### The question-decoding card

Before choosing an algorithm, write these six lines. Separating facts from assumptions
stops a familiar-looking problem from pulling you towards a method that does not apply.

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

## 🧭 The 60-second decision engine

**Come back to this after stage 2.** It names tools from every chapter, so it is a
revision aid rather than an introduction. The full version lives in
[21 · Pattern Recognition](21-pattern-recognition.md); this is the pocket edition. Use it after decoding and before coding to form a
hypothesis, never to skip the proof. Constraints remove approaches that are too
slow; structural guarantees decide which remaining approach is legal.

<details>
<summary><b>Open the pocket edition</b></summary>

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
| Huge **numeric/search range**, but compact input | `O(log range)` checks, times the cost of one check | [Binary search on the answer](07-binary-search.md) · [math](19-math-and-number-theory.md) |

A bound such as `answer ∈ [0, 10⁹]` may invite logarithmic search over the
**answer range**. It does not mean an algorithm can read one billion materialised
input items in `O(log n)`.

### Keywords tell you the tool

| The problem says… | Reach for |
|---|---|
| "sorted array" | [Two pointers](06-two-pointers-and-sliding-window.md) / [binary search](07-binary-search.md) |
| "contiguous subarray" | [Sliding window](06-two-pointers-and-sliding-window.md) / [prefix sums or Kadane](04-arrays-and-strings.md) |
| "subsequence" (may have gaps) | [DP](17-dynamic-programming.md) |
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

</details>

---

## 📐 What's inside a technique chapter

Chapters 04–20 each teach one family of techniques, in the same order:

1. **A situation and the slow method.** A small problem with real numbers, solved in the most direct way.
2. **What the slow method wastes**, and the idea that avoids it.
3. **Why the idea is safe:** the **invariant**, the sentence that stays true at every step. If you are short of time, read this part
   first. It is what survives a follow-up question.
4. **A trace or a drawing**, then the **Kotlin code**, compiled and commented where a decision is made, and its **cost**.
5. **When it does not work**, what to use instead, and the mistakes people make.
6. **Second-reading topics**, marked as such: harder variants, and what professionals add.
7. **A problem set.** Some problems are fully worked (🧩); the others are short cards that give the question, the
   signal, the approach and the cost, without code, so that you can solve them yourself.
8. **A problem index**, with the LeetCode statement and an [AlgoMonster](https://algo.monster/) walkthrough side by side.

At the top, each chapter says what you need to have read and where a first reading may stop. At the end it says what you can
do now and what comes next. In between you will meet a few fixed labels:

| Label | What it marks |
|---------|-------------------|
| 🎯 **How to recognise it** / **Use when** | Words and limits in a statement that point to this tool |
| ⏱️ **Complexity** | Time *and* memory, with the reason |
| 🐛 **Bugs** · ⚠️ | Mistakes that compile and still give a wrong answer |
| 🎤 **How interviewers probe it** | Realistic follow-up questions, with answers |
| 🏭 **Where this is actually used** | Real systems that rely on the technique |
| 📖 **Go deeper** | Optional links; nothing in the chapter depends on them |

Chapters 00–03 and 21–28 have shapes of their own.

---

## ✅ The golden rules

These are reminders. Their complete workflows, examples, alternatives, and
pitfalls live in [00 · How to Use This Guide](00-how-to-use-this-guide.md),
[02 · Problem-Solving Framework](02-problem-solving-framework.md), and
[23 · Interview Playbook](23-mock-interview-playbook.md).

1. **Never read a solution before you've genuinely struggled for 30–45 minutes.**
   Trying first is what makes the solution stick. (This is about practice problems. Following
   the worked examples while you learn a new topic is exactly what they are for.)
2. **Always state a brute force first** — in practice and in the room. The
   optimisation almost always comes from staring at what the brute force wastes.
3. **Always be able to say *why* it's correct.** One sentence naming the invariant;
   [chapter 02](02-problem-solving-framework.md) teaches how to build that argument.
4. **Always dry-run your own code** before you say you are done. Finding your own bug
   counts in your favour; having the interviewer find it does not.
5. **Always state time *and* space**, unprompted, with a justification from
   [chapter 03](03-complexity-analysis.md).
6. **Keep explaining your reasoning.** An interviewer can only grade what they can
   see, and a correct answer that arrives in silence is hard to grade.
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

