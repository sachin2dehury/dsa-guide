# 🧠 Data Structures & Algorithms — The Big-Tech Interview Guide

A **deeply detailed, Kotlin-first** guide to data structures, algorithms and
problem-solving for interviews at **Google, Meta, Amazon, Microsoft, Apple,
Netflix** and other top product companies — plus competitive programming.

This is not a template dump. Every technique here comes with the **invariant that
makes it correct**, the **signals that tell you to reach for it**, the **bugs that
kill it**, and the **follow-up questions interviewers actually ask**. Every chapter
ends with **12–20 curated problems** — several fully worked from brute force to
optimal, with dry-run tables.

> **New here?** Start with **[00 · How to Use This Guide](00-how-to-use-this-guide.md)**,
> then **[02 · The Problem-Solving Framework](02-problem-solving-framework.md)**.
> The framework is the thing that makes the rest transferable.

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
| 10 | [Linked Lists](10-linked-lists.md) | Dummy heads · reversal (iterative & k-groups) · **Floyd's cycle detection proved** · merging · palindrome in O(1) space · LRU cache |
| 11 | [Trees & BSTs](11-trees-and-bst.md) | All traversals incl. iterative & Morris · why inorder on a BST is sorted · **the DFS return-value design pattern** · LCA · serialize · BST ops & balancing |
| 12 | [Heaps & Priority Queues](12-heaps-and-priority-queues.md) | Implicit array heap · sift up/down · **why heapify is O(n)** · top-K · two-heaps median · k-way merge · skyline |

### Part 2 — Graphs

| # | Chapter | What's inside |
|---|---------|---------------|
| 13 | [Graphs — Fundamentals](13-graphs-fundamentals.md) | Representations · **the implicit graph** · BFS (and why it gives shortest paths) · DFS colours · cycle detection · topological sort · components · bipartite · grids |
| 14 | [Graphs — Shortest Paths, MST & Beyond](14-graphs-advanced.md) | Which-algorithm decision table · **Dijkstra + why negatives break it** · 0-1 BFS · Bellman–Ford · Floyd–Warshall · MST via cut property · SCC · bridges · Euler · flow (briefly) |

### Part 3 — Algorithmic techniques

| # | Chapter | What's inside |
|---|---------|---------------|
| 15 | [Recursion & Backtracking](15-recursion-and-backtracking.md) | The call-stack model · recursion trees → complexity · **choose/explore/un-choose** · subsets, permutations, combinations · the duplicate-skip rule *proved* · pruning · N-Queens, Sudoku, word search |
| 16 | [Greedy](16-greedy.md) | ⭐ **When is greedy correct?** · exchange arguments · greedy-stays-ahead · counterexample hunting · greedy vs DP · interval scheduling · jump game · gas station · Huffman |
| 17 | [Dynamic Programming](17-dynamic-programming.md) | ⭐ The flagship. The **5-step recipe** · brute force → memo → table → space-optimised · finding the state · all 10 families: linear, knapsack, grid, two-sequence, palindrome, interval, bitmask, tree, digit, **state machines (the whole stock family unified)** |
| 18 | [Bit Manipulation](18-bit-manipulation.md) | Two's complement · Kotlin's `and`/`shl`/`ushr` · the essential idioms proved · the XOR toolkit · bitmask-as-set · subset enumeration |
| 19 | [Math, Number Theory & Geometry](19-math-and-number-theory.md) | Overflow safety · GCD & Bézout · sieves & factorisation · **modular arithmetic & fast power** · combinatorics & Catalan · probability, reservoir sampling & Fisher–Yates · geometry with cross products |
| 20 | [Advanced Data Structures](20-advanced-data-structures.md) | Trie (incl. binary trie for max-XOR) · **Union-Find** · segment tree + lazy propagation · Fenwick · sparse table & binary lifting · LRU/LFU · TreeMap/TreeSet · KMP & Z · sketches |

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
| 28 | [Resources & Master Problem Index](28-resources-and-links.md) | ⭐ Curated platforms, references, visualisers, courses and books — plus **every one of the 322 problems in this guide**, linked, with difficulty and the chapter that teaches it |

---

## 🚀 Suggested paths

| You are… | Read this |
|---|---|
| **Rusty, ~3 months out** | 00 → 01 → 02 → 03, then Part 1 → Part 2 → Part 3, with [22 · Study Plan](22-study-plan-and-problem-sets.md) driving the schedule |
| **4 weeks out** | [02](02-problem-solving-framework.md) + [03](03-complexity-analysis.md) → [21](21-pattern-recognition.md) twice → the ⭐ problems in [22](22-study-plan-and-problem-sets.md) → [23](23-mock-interview-playbook.md) + mocks |
| **Fine at mediums, dying on hards** | [17 · DP](17-dynamic-programming.md), [14 · Advanced Graphs](14-graphs-advanced.md), [20 · Advanced DS](20-advanced-data-structures.md), and every **Why it works** section |
| **Interviewing tomorrow** | [27 · Cheatsheet](27-cheatsheet.md) → [26 · Templates](26-templates.md) → [23 · Playbook](23-mock-interview-playbook.md). Then sleep. |
| **Looking for problems to solve** | [28 · Master Problem Index](28-resources-and-links.md) — all 322 problems, linked, filterable by chapter and difficulty |
| **Doing contests / OAs** | [24 · Competitive Programming](24-competitive-programming.md) + [25 · Kotlin Toolkit](25-kotlin-toolkit.md) fast-IO section |
| **Staring at a problem, no idea** | [21 · Pattern Recognition](21-pattern-recognition.md), then the stuck protocol in [02](02-problem-solving-framework.md#7-the-stuck-protocol) |

---

## 🧭 The 60-second decision engine

The full version lives in [21 · Pattern Recognition](21-pattern-recognition.md).
This is the pocket edition.

### Constraints tell you the answer

| n | Target | Reach for |
|---|--------|-----------|
| ≤ 12 | O(n!) | [Backtracking](15-recursion-and-backtracking.md) |
| ≤ 22 | O(2ⁿ) | Subsets, [bitmask DP](17-dynamic-programming.md) |
| ≤ 100 | O(n³) | [Floyd–Warshall](14-graphs-advanced.md), interval DP |
| ≤ 5,000 | O(n²) | [2-D DP](17-dynamic-programming.md) |
| ≤ 10⁵ | **O(n log n)** | [Sort](08-sorting-and-intervals.md) · [heap](12-heaps-and-priority-queues.md) · [binary search](07-binary-search.md) |
| ≤ 10⁶ | **O(n)** | [Two pointers](06-two-pointers-and-sliding-window.md) · [prefix sums](04-arrays-and-strings.md) · [hashing](05-hashing.md) |
| ≥ 10⁹ | O(log n) | [Binary search on the answer](07-binary-search.md) · [math](19-math-and-number-theory.md) |

### Keywords tell you the tool

| The problem says… | Reach for |
|---|---|
| "sorted array" | [Two pointers](06-two-pointers-and-sliding-window.md) / [binary search](07-binary-search.md) |
| "contiguous subarray" | [Sliding window](06-two-pointers-and-sliding-window.md) / [prefix sums](04-arrays-and-strings.md) / Kadane |
| "subsequence" (non-contiguous) | [DP](17-dynamic-programming.md) |
| "kth largest / smallest" | [Heap](12-heaps-and-priority-queues.md) or quickselect |
| "all subsets / permutations" | [Backtracking](15-recursion-and-backtracking.md) |
| "count the number of ways" | [DP](17-dynamic-programming.md) / [combinatorics](19-math-and-number-theory.md) |
| "minimise the maximum" | [Binary search on the answer](07-binary-search.md) |
| "shortest path" | [BFS](13-graphs-fundamentals.md) / [Dijkstra](14-graphs-advanced.md) |
| "prerequisites / ordering" | [Topological sort](13-graphs-fundamentals.md) |
| "groups / connected / merge" | [Union-Find](20-advanced-data-structures.md) / [DFS](13-graphs-fundamentals.md) |
| "next greater / smaller" | [Monotonic stack](09-stacks-and-queues.md) |
| "window maximum" | [Monotonic deque](09-stacks-and-queues.md) |
| "prefix / autocomplete" | [Trie](20-advanced-data-structures.md) |
| "intervals" | [Sort by start or end](08-sorting-and-intervals.md) + greedy/sweep |
| "cycle" | [Fast/slow pointers](10-linked-lists.md) / [DFS colours](13-graphs-fundamentals.md) |
| "O(1) extra space" | Pointers · [XOR](18-bit-manipulation.md) · [index-as-hash](04-arrays-and-strings.md) |
| "streaming / can't store it" | [Heap](12-heaps-and-priority-queues.md) · reservoir sampling |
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
| 🧠 **Why it works** | ⭐ The **invariant** and the proof sketch — the section that survives a Google follow-up |
| **Diagram** + 🤔 **In plain English** | A mermaid diagram plus a table naming every box |
| **Kotlin template** | Copy-pasteable, correct, commented at the decision points |
| ⏱️ **Complexity** | Time *and* space, each justified in one line |
| 🎯 **How to recognise it** | The literal phrases and constraints that trigger this tool |
| 🐛 **Bugs & edge cases** | The specific mistakes people make here |
| 🎤 **How interviewers probe it** | The realistic follow-ups, with answers |
| 📋 **Problem set** | 12–20 problems — several fully worked (brute force → insight → code → dry run → variants), the rest as a trigger/insight table |

---

## ✅ The golden rules

1. **Never read a solution before you've genuinely struggled for 30–45 minutes.**
   The struggle *is* the learning. Reading feels like progress and mostly isn't.
2. **Always state a brute force first** — in practice and in the room. The
   optimisation almost always comes from staring at what the brute force wastes.
3. **Always be able to say *why* it's correct.** One sentence naming the invariant.
   This is the single biggest differentiator at Google-tier companies.
4. **Always dry-run your own code** before declaring victory. Finding your own bug
   is a positive signal; having the interviewer find it is not.
5. **Always state time *and* space**, unprompted, with a justification.
6. **Talk the entire time.** A correct silent solution scores worse than a
   well-narrated near-miss.
7. **Track re-solvable problems, not solved problems.** The number that matters is
   how many you can redo unaided a month later.
8. **Fix Tier 1 topics before touching segment trees.** Being shaky on hashing loses
   more offers than not knowing Fenwick trees.

---

## 🏷 Honesty policy

- **No fabricated or "leaked" interview questions.** Common question *shapes* are
  described as such.
- **Company details are hedged** — loops and rubrics vary by team, level and year.
  Your recruiter is the authoritative source.
- **Complexities include the awkward cases** — amortised, adversarial worst cases,
  and hidden constants — and call out where "well-known" facts are subtly wrong.
- **Rarely-asked topics are labelled**, so you can skip max-flow and suffix automata
  without anxiety.
- **Problem numbers appear only when reliable**; otherwise the title alone.

---

## 📖 External references worth your time

- **LeetCode** — <https://leetcode.com> (study plans + company tags)
- **NeetCode** — <https://neetcode.io> (the 150 / 250 roadmaps)
- **Codeforces** — <https://codeforces.com> · **AtCoder** — <https://atcoder.jp>
- **CP-Algorithms** — <https://cp-algorithms.com> (the best free algorithm reference)
- **Kotlin docs** — <https://kotlinlang.org/docs/home.html>
- *Introduction to Algorithms* (CLRS) for proofs; *Algorithm Design Manual* (Skiena)
  for intuition; *Competitive Programmer's Handbook* (Laaksonen, free) for CP.

---

➡️ **Begin: [00 · How to Use This Guide](00-how-to-use-this-guide.md)**
