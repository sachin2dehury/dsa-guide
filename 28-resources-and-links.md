# 28 · Resources & Master Problem Index

> **Everything in this guide, cross-referenced and linked.** Part 1 is a curated
> (hand-picked, not exhaustive) set of external resources — the ones actually worth
> your time, with a note on what each is *for*. Part 2 is the **master index**: every
> LeetCode problem referenced anywhere in this guide, with a direct link, its
> difficulty, and which chapter teaches it.

> 🧠 **Reframe:** A problem index is a **training map, not a checklist to race through**.
> Every row below represents a reusable pattern contract—treat the problem title as a
> pointer to test your signal decoding, invariant proof, and spaced retrieval, rather
> than a solution to memorise.

**Where this fits:** Closing reference chapter of the guide. Use it alongside [22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) to locate where any problem is taught across chapters `04`–`20`.

**In this chapter:**
[How to use this](#how-to-use-this-chapter) ·
[Learner contract](#learner-contract-for-every-indexed-problem) ·
[Statement differences](#when-the-linked-statement-and-guide-differ) ·
[Question decoder](#question-decoding-card) ·
[Resource-use contract](#resource-use-contract) ·
[Worked index example](#worked-example-using-one-index-row) ·
[Practice platforms](#1-practice-platforms) ·
[Reference sites](#2-reference-sites) ·
[Visualisers](#3-visualisers) ·
[Courses & lectures](#4-courses--lectures) ·
[Books](#5-books) ·
[Kotlin & JVM docs](#6-kotlin--jvm-docs) ·
[Interview-specific](#7-interview-specific-resources) ·
[Master problem index](#8-master-problem-index)

---

## How to use this chapter

**Legend used in the index:**

| Symbol | Meaning |
|--------|---------|
| ⭐ | Flagged **must-do** somewhere in the guide — the highest-value problems |
| 🧩 | **Fully worked** in the guide (brute force → insight → Kotlin → dry run) |
| 🔒 | LeetCode **Premium** — you can read the problem elsewhere, but can't submit free |

### Learner contract for every indexed problem

> **The title is a pointer, not a substitute for the problem.** For every row in the
> [master index](#8-master-problem-index), first open the linked authoritative statement.
> Do not infer requirements from the title or memorise a solution detached from its
> constraints.

If a 🔒 statement is unavailable to you, use an authorised official or free equivalent
statement. Do not reconstruct the contract from the title, tags, or remembered solution.

Before solving, write this eight-line note in your solve log:

1. **One-sentence paraphrase:** restate the task in your own words without copying the
   statement.
2. **Expected return/output:** scalar, index, pair, list, path, ordering, mutation; include
   tie rules and the empty/impossible case.
3. **Constraints and guarantees:** maximum sizes, value ranges, duplicates, signs,
   sortedness, graph direction/weights, and whether mutation is allowed.
4. **Extracted clues:** phrases such as contiguous, monotone, shortest, top-k,
   dependencies, or repeated subproblems.
5. **Baseline:** the simplest correct approach and its time/space cost.
6. **Alternatives:** at least one other valid approach and why it loses or wins here.
7. **Target:** the complexity the largest constraints demand and the pattern likely to
   achieve it.
8. **Solve and verify:** implement without copying, trace a normal and boundary case,
   submit or run locally, then record the bug/invariant that mattered.

This applies to **every row**, including ⭐ and 🧩. A worked chapter may teach the
method; you still need the current statement, because platforms can clarify examples,
bounds, signatures, or edge cases. Do not mark a row complete until the note,
implementation, complexity, and at least one failed-or-boundary test are recorded.

### When the linked statement and guide differ

> **The current authoritative statement owns the contract; the guide owns the reusable
> technique.** Never force the statement to match a remembered example or chapter summary.

- [ ] Reconfirm the problem number/title and that the link opens the intended variant.
- [ ] Copy no prose; rewrite the required return/output, failure case, ordering, and tie rule.
- [ ] Replace your recorded constraints and guarantees with the statement's current values.
- [ ] Recompute clues, baseline, target complexity, and template choice from those facts.
- [ ] Record the correction and source in the solve log; if index metadata is wrong, keep
      that correction separate from solution notes so the next review can update the row.

### Question-decoding card

| Field | What to capture before solving |
|---|---|
| **Given** | Input types and shape; ordering, mutability, direction, and weights. |
| **Asked** | The exact value, witness, count, path, ordering, or modification required. |
| **Constraints / guarantees** | Size/range limits and promises such as positivity, uniqueness, sortedness, or acyclicity. |
| **Expected output shape** | Return type, index convention, tie-break, failure sentinel, and whether order matters. |
| **Algorithm clue** | Structural words that narrow the pattern shortlist. |
| **Target complexity** | Affordable time and auxiliary space at maximum input. |
| **Verification** | Normal, minimum, maximum, duplicate/tie, and impossible cases plus the key invariant. |

### Resource-use contract

Every resource below has a narrow job. Use this table as the local “how,” then follow the
linked guide chapter or external source for depth.

| Resource path | Use it for | Stop when / produce |
|---|---|---|
| Practice platform | Read the authoritative contract and submit your own solution. | A completed learner-contract note, accepted or locally checked code, and logged pitfall. |
| Reference site | Look up one definition, invariant, proof, or implementation detail. | You can explain the missing point in one sentence; return to the problem. |
| Visualiser (step-by-step animation of the structure) | Trace one small input when state movement is unclear. | Write the invariant and reproduce the trace without the animation. |
| Course or lecture | Learn one topic in sequence. | Solve two linked index problems without following a video solution. |
| Book | Deepen proof or design intuition; do not read cover-to-cover for a single interview. | Summarise the idea and connect it to a guide chapter/problem. |
| Kotlin/JVM docs | Confirm exact API, ordering, mutation, overflow, or collection behaviour. | A tiny compiling usage and the relevant pitfall in your notes. |
| Interview resource | Prepare process, communication, mocks, or company-specific context. | A timed practice plan; confirm changing company details with the recruiter. |

**Three ways to work the index:**

1. **By chapter** — read a chapter, then filter the index to its number and grind
   that block. This is the default study loop.
2. **By difficulty** — sweep all ⭐ Easy first to build fluency, then ⭐ Medium.
   Hards last; see [22 · Study Plan](22-study-plan-and-problem-sets.md).
3. **By revision** — after solving, log the problem and re-solve it at 3 days /
   1 week / 1 month. The solve-log template is in
   [22 · Study Plan](22-study-plan-and-problem-sets.md).

> ⚠️ **Don't treat the index as a checklist to rush.** 339 problems solved shallowly
> is worth less than 120 solved with the [CLEAR framework](02-problem-solving-framework.md#the-framework-clear)
> and revisited. Depth beats count — see [00 · How to Use This Guide](00-how-to-use-this-guide.md).

### Resource-selection and problem workflow

```mermaid
flowchart TD
    A["What is blocking progress?"] --> B{"Need to learn<br/>the concept?"}
    B -->|Yes| C["Guide chapter or course"]
    B -->|No| D{"Need to see state<br/>change step by step?"}
    D -->|Yes| E["Visualiser"]
    D -->|No| F{"Need an exact API,<br/>proof or implementation detail?"}
    F -->|Yes| G["Official docs / reference site"]
    F -->|No| H["Choose an index problem"]
    C --> H
    E --> H
    G --> H
    H --> I["Open authoritative statement"]
    I --> J["Write learner-contract note"]
    J --> K["Baseline -> target -> solve"]
    K --> L["Trace, submit, log, revisit"]
```

Use **one primary resource at a time**. If stuck, seek the smallest missing hint (definition,
invariant, or counterexample), close the solution, and return to your own baseline. Watching
several complete solutions feels productive but removes the retrieval practice the index is
meant to create.

### Worked example: using one index row

Suppose you choose **#1, Two Sum** because it is ⭐ and links to chapters 04, 05, and 22.
Open the authoritative statement first; then create this note:

| Contract field | Example note |
|---|---|
| One-sentence paraphrase | Find two distinct positions whose values combine to a requested total. |
| Expected result / sample I/O | Return two indices; for `[4, 1, 9, 6]` and `10`, one valid result is `[1, 2]`. |
| Constraints / guarantees | Confirm size/value bounds, whether one answer is guaranteed, index order, and whether input may be changed. |
| Extracted clues | Need a complement for each value; output needs original indices. |
| Baseline | Check every pair: O(n²) time, O(1) auxiliary space. |
| Alternatives | Sort + two pointers is O(n log n) but must preserve indices; a complement map is O(n) expected time and O(n) space. |
| Target | For large `n`, use hashing and retain each earlier value's index. |
| Verification | Trace a pair found late, duplicates that form the answer, negative values, and the platform's guaranteed/no-answer case. |

**Step-by-step workflow:**

1. Follow chapter **05** for the complement-map invariant: before processing index `i`, the
   map represents eligible earlier values.
2. For each value `x`, check whether `target - x` is already present; if so, return that
   earlier index and `i`; otherwise store `x → i`.
3. On `[4, 1, 9, 6]`, store `4`, then `1`; at `9`, complement `1` is present, so produce
   `[1, 2]`.
4. Compare with the baseline, state expected O(n) time/O(n) space, implement in Kotlin,
   submit, and log any mismatch between your assumed and authoritative output contract.

This is the expected depth for an index row. The index supplies navigation and prioritisation;
the statement supplies the contract, and the linked chapter supplies the transferable pattern.

---

## 1. Practice platforms

| Site | Best for | Note |
|------|----------|------|
| [LeetCode](https://leetcode.com/) | Interview prep, company-tagged sets | The default. Kotlin is supported |
| [LeetCode Study Plans](https://leetcode.com/studyplan/) | Structured tracks | "Top Interview 150" and the DSA plans are solid |
| [NeetCode](https://neetcode.io/) | Hand-picked problem lists with video solutions | The [roadmap](https://neetcode.io/roadmap) (a suggested order through topics) is the best free visual curriculum |
| [NeetCode Practice](https://neetcode.io/practice) | Blind 75 / NeetCode 150 / 250 | Pattern-grouped, with progress tracking |
| [CSES Problem Set](https://cses.fi/problemset/) | Clean, canonical algorithm problems | Best way to drill *technique* without interview noise |
| [Codeforces](https://codeforces.com/) | Speed, contests, rating | See [24 · Competitive Programming](24-competitive-programming.md) |
| [AtCoder](https://atcoder.jp/) | Beautifully-set problems, ABC ladder | Gentler and better-written than Codeforces for beginners |
| [HackerRank](https://www.hackerrank.com/) | Some companies' OAs run here | Worth doing a few to learn the UI |
| [Codewars](https://www.codewars.com/) | Light daily reps | Not interview-shaped; fine as a warm-up |

---

## 2. Reference sites

| Site | Best for |
|------|----------|
| [CP-Algorithms](https://cp-algorithms.com/) | **The single best free algorithm reference.** Rigorous, complete, with proofs and code |
| [USACO Guide](https://usaco.guide/) | Superbly structured explanations from beginner to advanced |
| [GeeksforGeeks](https://www.geeksforgeeks.org/) | Broad coverage; quality varies — cross-check anything surprising |
| [Wikipedia — List of algorithms](https://en.wikipedia.org/wiki/List_of_algorithms) | Use when you need a definition, history, or formal statement of a named algorithm |
| [Big-O Cheat Sheet](https://www.bigocheatsheet.com/) | One-page complexity lookup (see also [27 · Cheatsheet](27-cheatsheet.md)) |
| [OEIS](https://oeis.org/) | Use when a recurrence produced a sequence you cannot name |

---

## 3. Visualisers

A visualiser shows the structure move; that is worth an hour of reading.

| Tool | Shows |
|------|-------|
| [VisuAlgo](https://visualgo.net/en) | Sorting, BST, heap, hash table, graph traversal, [minimum spanning tree (MST)](14-graphs-advanced.md#kruskals-algorithm), shortest path, union-find, segment tree — the most complete set |
| [Algorithm Visualizer](https://algorithm-visualizer.org/) | Step-through with the code beside the animation |
| [USFCA Data Structure Visualizations](https://www.cs.usfca.edu/~galles/visualization/Algorithms.html) | Classic, fast, no-nonsense animations |
| [Python Tutor](https://pythontutor.com/) | Step through recursion and pointer state (Java/Python) — excellent for understanding the call stack |
| [Sorting Visualizer (toptal)](https://www.toptal.com/developers/sorting-algorithms) | Side-by-side sort behaviour on different input distributions |

---

## 4. Courses & lectures

| Course | Note |
|--------|------|
| [MIT 6.006 — Introduction to Algorithms](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/) | The best free university algorithms course. Watch the DP lectures specifically |
| [MIT 6.046 — Design and Analysis of Algorithms](https://ocw.mit.edu/courses/6-046j-design-and-analysis-of-algorithms-spring-2015/) | The follow-on: greedy proofs, flows, randomised algorithms |
| [Codeforces EDU](https://codeforces.com/edu/courses) | Interactive segment-tree and binary-search courses with graded problems |
| [Stanford CS161 (Roughgarden's *Algorithms Illuminated*)](https://www.algorithmsilluminated.org/) | Very approachable; free lecture videos |
| [Errichto (YouTube)](https://www.youtube.com/@Errichto) | Competitive programming technique, live problem solving |
| [NeetCode (YouTube)](https://www.youtube.com/@NeetCode) | Clear per-problem walkthroughs matched to that topic order |

---

## 5. Books

| Book | Use it for |
|------|-----------|
| **CLRS** — *Introduction to Algorithms* (Cormen et al.) | The reference. Proofs, rigour, completeness. Not a read-through |
| **Skiena** — *The Algorithm Design Manual* | The best book for *intuition* and "which algorithm should I use". Read the war stories |
| **Sedgewick & Wayne** — *Algorithms* | Clean implementations and excellent graph/string chapters |
| **Laaksonen** — [*Competitive Programmer's Handbook*](https://cses.fi/book/book.pdf) | Free PDF. Compact and superb; pairs with CSES |
| **McDowell** — *Cracking the Coding Interview* | Interview mechanics and behavioural framing |
| **Kleinberg & Tardos** — *Algorithm Design* | The best treatment of **greedy proofs** and network flow |

---

## 6. Kotlin & JVM docs

| Resource | For |
|----------|-----|
| [Kotlin documentation](https://kotlinlang.org/docs/home.html) | Language syntax when a snippet's Kotlin form is unclear |
| [Kotlin standard library API](https://kotlinlang.org/api/latest/jvm/stdlib/) | Exact `IntArray`, `ArrayDeque`, and collection signatures |
| [Kotlin collections overview](https://kotlinlang.org/docs/collections-overview.html) | Which collection type to pick for a given access pattern |
| [Java SE API docs](https://docs.oracle.com/en/java/javase/21/docs/api/index.html) | `PriorityQueue`, `TreeMap`, `ArrayDeque` semantics |
| [Kotlin Playground](https://play.kotlinlang.org/) | Test a snippet fast without an IDE |
| [25 · Kotlin Toolkit](25-kotlin-toolkit.md) | This guide's own API crib sheet — the traps are listed there |

---

## 7. Interview-specific resources

| Resource | For |
|----------|-----|
| [Tech Interview Handbook](https://www.techinterviewhandbook.org/) | End-to-end process advice; the [Grind 75](https://www.techinterviewhandbook.org/grind75/) list lives here |
| [Google — how we hire](https://www.google.com/about/careers/applications/how-we-hire/) | Google's own description of its process |
| [Meta Careers](https://www.metacareers.com/) | Meta's own role and process information (their prep pages move often — search "Meta software engineer interview prep" from here) |
| [Amazon Leadership Principles](https://www.amazon.jobs/content/en/our-workplace/leadership-principles) | Required reading before any Amazon loop |
| [Pramp](https://www.pramp.com/) / [interviewing.io](https://interviewing.io/) | Free and paid peer/professional mock interviews |
| [Levels.fyi](https://www.levels.fyi/) | Level mapping and compensation calibration |
| [23 · Interview Playbook](23-mock-interview-playbook.md) | This guide's scripts, rubrics and failure modes |

> ⚠️ Company process pages change often, and loop structure varies by team, level and
> year. Treat all of the above — and [01 · The Interview Landscape](01-interview-landscape.md) —
> as *orientation*, and confirm specifics with your recruiter.

---

## 8. Master problem index

**339 problems** referenced across the guide — 65 Easy · 198 Medium · 59 Hard.
**93** are fully worked (🧩) and **148** are flagged must-do (⭐).

Sorted by LeetCode number. The **Chapters** column tells you where in this guide the
technique is taught. Titles link directly to canonical problem pages, rows remain sorted by
problem number, and blank **Flags** cells intentionally mean “no special marker”.

**Linked chapter key for the compact number cells:**
[03](03-complexity-analysis.md) ·
[04](04-arrays-and-strings.md) ·
[05](05-hashing.md) ·
[06](06-two-pointers-and-sliding-window.md) ·
[07](07-binary-search.md) ·
[08](08-sorting-and-intervals.md) ·
[09](09-stacks-and-queues.md) ·
[10](10-linked-lists.md) ·
[11](11-trees-and-bst.md) ·
[12](12-heaps-and-priority-queues.md) ·
[13](13-graphs-fundamentals.md) ·
[14](14-graphs-advanced.md) ·
[15](15-recursion-and-backtracking.md) ·
[16](16-greedy.md) ·
[17](17-dynamic-programming.md) ·
[18](18-bit-manipulation.md) ·
[19](19-math-and-number-theory.md) ·
[20](20-advanced-data-structures.md) ·
[22](22-study-plan-and-problem-sets.md) ·
[27](27-cheatsheet.md).

| # | Problem | Difficulty | Flags | Chapters |
|---|---------|-----------|-------|----------|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | Easy | ⭐ 🧩 | 04, 05, 22 |
| 2 | [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | Medium | ⭐ | 10, 22 |
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | Medium | ⭐ 🧩 | 05, 06 |
| 4 | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | Hard | ⭐ 🧩 | 07, 22 |
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | Medium | ⭐ | 17, 22 |
| 7 | [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | Medium | 🧩 | 19, 22 |
| 9 | [Palindrome Number](https://leetcode.com/problems/palindrome-number/) | Easy | ⭐ | 19 |
| 10 | [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) | Hard | ⭐ | 17, 22 |
| 11 | [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | Medium | ⭐ 🧩 | 06, 22 |
| 13 | [Roman to Integer](https://leetcode.com/problems/roman-to-integer/) | Easy | ⭐ | 19 |
| 15 | [3Sum](https://leetcode.com/problems/3sum/) | Medium | 🧩 | 06 |
| 17 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) | Medium | ⭐ | 15, 22 |
| 19 | [Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/) | Medium | 🧩 | 10 |
| 20 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | Easy | ⭐ 🧩 | 09, 22 |
| 21 | [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) | Easy | ⭐ 🧩 | 10, 22 |
| 22 | [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | Medium | 🧩 | 15, 22 |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | Hard | ⭐ 🧩 | 10, 12, 22 |
| 24 | [Swap Nodes in Pairs](https://leetcode.com/problems/swap-nodes-in-pairs/) | Medium |  | 10 |
| 25 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | Hard | ⭐ | 10, 22 |
| 26 | [Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) | Easy | ⭐ | 04, 06 |
| 29 | [Divide Two Integers](https://leetcode.com/problems/divide-two-integers/) | Medium | 🧩 | 18 |
| 33 | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) | Medium | ⭐ | 07, 22 |
| 34 | [Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) | Medium | 🧩 | 07 |
| 35 | [Search Insert Position](https://leetcode.com/problems/search-insert-position/) | Easy | ⭐ | 07 |
| 37 | [Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) | Hard | ⭐ | 15 |
| 39 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | Medium | ⭐ 🧩 | 15, 22 |
| 40 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | Medium |  | 15, 22 |
| 41 | [First Missing Positive](https://leetcode.com/problems/first-missing-positive/) | Hard |  | 04 |
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | Hard | ⭐ 🧩 | 06, 09, 22 |
| 43 | [Multiply Strings](https://leetcode.com/problems/multiply-strings/) | Medium |  | 19, 22 |
| 44 | [Wildcard Matching](https://leetcode.com/problems/wildcard-matching/) | Hard |  | 17 |
| 45 | [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | Medium | 🧩 | 16, 22 |
| 46 | [Permutations](https://leetcode.com/problems/permutations/) | Medium | ⭐ 🧩 | 15, 22 |
| 47 | [Permutations II](https://leetcode.com/problems/permutations-ii/) | Medium |  | 15 |
| 48 | [Rotate Image](https://leetcode.com/problems/rotate-image/) | Medium | ⭐ 🧩 | 04, 22 |
| 49 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | Medium | ⭐ 🧩 | 04, 05, 22 |
| 50 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | Medium | 🧩 | 19, 22 |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | Hard | 🧩 | 03, 15, 22 |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | Medium | ⭐ 🧩 | 04, 16, 17, 22 |
| 54 | [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) | Medium | ⭐ | 22 |
| 55 | [Jump Game](https://leetcode.com/problems/jump-game/) | Medium | ⭐ | 16, 22 |
| 56 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) | Medium | ⭐ 🧩 | 08, 16, 22 |
| 57 | [Insert Interval](https://leetcode.com/problems/insert-interval/) | Medium | ⭐ | 08, 22 |
| 61 | [Rotate List](https://leetcode.com/problems/rotate-list/) | Medium |  | 10 |
| 62 | [Unique Paths](https://leetcode.com/problems/unique-paths/) | Medium | ⭐ | 17, 22 |
| 63 | [Unique Paths II](https://leetcode.com/problems/unique-paths-ii/) | Medium | 🧩 | 17 |
| 64 | [Minimum Path Sum](https://leetcode.com/problems/minimum-path-sum/) | Medium | ⭐ | 17 |
| 66 | [Plus One](https://leetcode.com/problems/plus-one/) | Easy |  | 22 |
| 69 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | Easy | ⭐ | 19 |
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | Easy | ⭐ 🧩 | 17, 22 |
| 71 | [Simplify Path](https://leetcode.com/problems/simplify-path/) | Medium |  | 09 |
| 72 | [Edit Distance](https://leetcode.com/problems/edit-distance/) | Medium | ⭐ 🧩 | 17, 22 |
| 73 | [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | Medium |  | 04, 22 |
| 74 | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | Medium | ⭐ | 07, 22 |
| 75 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | Medium | ⭐ 🧩 | 04, 06, 08 |
| 76 | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) | Hard | ⭐ 🧩 | 06, 22 |
| 77 | [Combinations](https://leetcode.com/problems/combinations/) | Medium | ⭐ | 15 |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | Medium | ⭐ | 15, 22 |
| 79 | [Word Search](https://leetcode.com/problems/word-search/) | Medium | ⭐ 🧩 | 15, 22 |
| 82 | [Remove Duplicates from Sorted List II](https://leetcode.com/problems/remove-duplicates-from-sorted-list-ii/) | Medium |  | 10 |
| 83 | [Remove Duplicates from Sorted List](https://leetcode.com/problems/remove-duplicates-from-sorted-list/) | Easy |  | 10 |
| 84 | [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) | Hard | ⭐ 🧩 | 09, 22 |
| 85 | [Maximal Rectangle](https://leetcode.com/problems/maximal-rectangle/) | Hard |  | 09 |
| 86 | [Partition List](https://leetcode.com/problems/partition-list/) | Medium |  | 10 |
| 88 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | Easy | ⭐ | 04, 06, 08 |
| 89 | [Gray Code](https://leetcode.com/problems/gray-code/) | Medium |  | 18 |
| 90 | [Subsets II](https://leetcode.com/problems/subsets-ii/) | Medium | 🧩 | 15, 22 |
| 91 | [Decode Ways](https://leetcode.com/problems/decode-ways/) | Medium | ⭐ | 17, 22 |
| 93 | [Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) | Medium |  | 15 |
| 96 | [Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) | Medium |  | 17, 19 |
| 97 | [Interleaving String](https://leetcode.com/problems/interleaving-string/) | Medium |  | 17, 22 |
| 98 | [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) | Medium | ⭐ 🧩 | 11, 22 |
| 99 | [Recover Binary Search Tree](https://leetcode.com/problems/recover-binary-search-tree/) | Medium |  | 11 |
| 100 | [Same Tree](https://leetcode.com/problems/same-tree/) | Easy |  | 11, 22 |
| 101 | [Symmetric Tree](https://leetcode.com/problems/symmetric-tree/) | Easy | ⭐ | 11 |
| 102 | [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) | Medium | ⭐ | 11, 22 |
| 103 | [Binary Tree Zigzag Level Order Traversal](https://leetcode.com/problems/binary-tree-zigzag-level-order-traversal/) | Medium |  | 11 |
| 104 | [Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) | Easy | ⭐ | 11 |
| 105 | [Construct Binary Tree from Preorder and Inorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-preorder-and-inorder-traversal/) | Medium | ⭐ | 11 |
| 106 | [Construct Binary Tree from Inorder and Postorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-inorder-and-postorder-traversal/) | Medium |  | 11 |
| 108 | [Convert Sorted Array to BST](https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/) | Easy |  | 11 |
| 110 | [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | Easy | ⭐ | 11, 22 |
| 111 | [Minimum Depth of Binary Tree](https://leetcode.com/problems/minimum-depth-of-binary-tree/) | Easy |  | 11 |
| 112 | [Path Sum](https://leetcode.com/problems/path-sum/) | Easy | ⭐ | 11 |
| 114 | [Flatten Binary Tree to Linked List](https://leetcode.com/problems/flatten-binary-tree-to-linked-list/) | Medium |  | 11 |
| 115 | [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | Hard |  | 17, 22 |
| 116 | [Populating Next Right Pointers in Each Node](https://leetcode.com/problems/populating-next-right-pointers-in-each-node/) | Medium |  | 11 |
| 117 | [Populating Next Right Pointers in Each Node II](https://leetcode.com/problems/populating-next-right-pointers-in-each-node-ii/) | Medium |  | 11 |
| 121 | [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | Easy | ⭐ 🧩 | 04, 17, 22 |
| 124 | [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) | Hard | ⭐ 🧩 | 11, 22 |
| 125 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | Easy | ⭐ | 04, 06, 22 |
| 126 | [Word Ladder II](https://leetcode.com/problems/word-ladder-ii/) | Hard |  | 13 |
| 127 | [Word Ladder](https://leetcode.com/problems/word-ladder/) | Hard | ⭐ 🧩 | 13, 14, 22 |
| 128 | [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) | Medium | ⭐ 🧩 | 05, 22 |
| 129 | [Sum Root to Leaf Numbers](https://leetcode.com/problems/sum-root-to-leaf-numbers/) | Medium |  | 11 |
| 130 | [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | Medium |  | 13, 22 |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | Medium | ⭐ | 15, 22 |
| 132 | [Palindrome Partitioning II](https://leetcode.com/problems/palindrome-partitioning-ii/) | Hard |  | 17 |
| 133 | [Clone Graph](https://leetcode.com/problems/clone-graph/) | Medium | ⭐ 🧩 | 13, 22 |
| 134 | [Gas Station](https://leetcode.com/problems/gas-station/) | Medium | 🧩 | 16, 22 |
| 136 | [Single Number](https://leetcode.com/problems/single-number/) | Easy | ⭐ 🧩 | 18, 22 |
| 137 | [Single Number II](https://leetcode.com/problems/single-number-ii/) | Medium | ⭐ | 18 |
| 138 | [Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | Medium | 🧩 | 10, 22 |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) | Medium | ⭐ | 17, 22 |
| 141 | [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) | Easy | ⭐ | 10, 22 |
| 142 | [Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/) | Medium | 🧩 | 10 |
| 143 | [Reorder List](https://leetcode.com/problems/reorder-list/) | Medium | ⭐ | 10, 22 |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) (least recently used) | Medium | ⭐ 🧩 | 05, 10, 20, 22 |
| 148 | [Sort List](https://leetcode.com/problems/sort-list/) | Medium | ⭐ | 10 |
| 149 | [Max Points on a Line](https://leetcode.com/problems/max-points-on-a-line/) | Hard | 🧩 | 19 |
| 150 | [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | Medium | ⭐ | 09, 22 |
| 152 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | Medium | ⭐ 🧩 | 04, 17, 22 |
| 153 | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) | Medium | ⭐ 🧩 | 07, 22 |
| 155 | [Min Stack](https://leetcode.com/problems/min-stack/) | Medium | 🧩 | 09, 22 |
| 160 | [Intersection of Two Linked Lists](https://leetcode.com/problems/intersection-of-two-linked-lists/) | Easy | ⭐ | 10 |
| 162 | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) | Medium |  | 07 |
| 164 | [Maximum Gap](https://leetcode.com/problems/maximum-gap/) | Medium |  | 08 |
| 166 | [Fraction to Recurring Decimal](https://leetcode.com/problems/fraction-to-recurring-decimal/) | Medium |  | 19 |
| 168 | [Excel Sheet Column Title](https://leetcode.com/problems/excel-sheet-column-title/) | Easy | 🧩 | 19 |
| 172 | [Factorial Trailing Zeroes](https://leetcode.com/problems/factorial-trailing-zeroes/) | Medium |  | 19 |
| 174 | [Dungeon Game](https://leetcode.com/problems/dungeon-game/) | Hard | ⭐ | 17 |
| 179 | [Largest Number](https://leetcode.com/problems/largest-number/) | Medium | ⭐ | 08 |
| 187 | [Repeated DNA Sequences](https://leetcode.com/problems/repeated-dna-sequences/) | Medium | 🧩 | 05 |
| 189 | [Rotate Array](https://leetcode.com/problems/rotate-array/) | Medium | ⭐ | 04 |
| 190 | [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | Easy | 🧩 | 18, 22 |
| 191 | [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | Easy | ⭐ | 18, 22 |
| 198 | [House Robber](https://leetcode.com/problems/house-robber/) | Medium | ⭐ | 17, 22 |
| 199 | [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | Medium | ⭐ | 11, 22 |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | Medium | ⭐ 🧩 | 13, 22 |
| 201 | [Bitwise AND of Numbers Range](https://leetcode.com/problems/bitwise-and-of-numbers-range/) | Medium |  | 18 |
| 202 | [Happy Number](https://leetcode.com/problems/happy-number/) | Easy | ⭐ | 19, 22 |
| 203 | [Remove Linked List Elements](https://leetcode.com/problems/remove-linked-list-elements/) | Easy |  | 10 |
| 204 | [Count Primes](https://leetcode.com/problems/count-primes/) | Medium | 🧩 | 19 |
| 206 | [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | Easy | ⭐ 🧩 | 10, 22 |
| 207 | [Course Schedule](https://leetcode.com/problems/course-schedule/) | Medium | ⭐ 🧩 | 13, 14, 22 |
| 208 | [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) | Medium | 🧩 | 20 |
| 209 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | Medium | ⭐ | 06 |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | Medium | ⭐ | 13, 14, 22 |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | Hard | ⭐ | 15, 20, 22 |
| 213 | [House Robber II](https://leetcode.com/problems/house-robber-ii/) | Medium |  | 17, 22 |
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | Medium | ⭐ 🧩 | 08, 12, 22 |
| 216 | [Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) | Medium |  | 15 |
| 217 | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | Easy | ⭐ | 04, 05, 22 |
| 218 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | Hard | 🧩 | 08, 12 |
| 220 | [Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/) | Hard |  | 20 |
| 221 | [Maximal Square](https://leetcode.com/problems/maximal-square/) | Medium | ⭐ | 17 |
| 222 | [Count Complete Tree Nodes](https://leetcode.com/problems/count-complete-tree-nodes/) | Medium |  | 11 |
| 224 | [Basic Calculator](https://leetcode.com/problems/basic-calculator/) | Hard |  | 09 |
| 225 | [Implement Stack using Queues](https://leetcode.com/problems/implement-stack-using-queues/) | Easy |  | 09 |
| 226 | [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) | Easy | ⭐ | 11, 22 |
| 227 | [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) | Medium | ⭐ | 09 |
| 230 | [Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) | Medium | 🧩 | 11 |
| 231 | [Power of Two](https://leetcode.com/problems/power-of-two/) | Easy | ⭐ | 18 |
| 232 | [Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/) | Easy | 🧩 | 09 |
| 234 | [Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) | Easy | ⭐ | 10 |
| 235 | [Lowest Common Ancestor of a BST](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) | Medium | ⭐ | 11 |
| 236 | [Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) | Medium | 🧩 | 11 |
| 238 | [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) | Medium | ⭐ 🧩 | 04, 22 |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | Hard | 🧩 | 09, 22 |
| 240 | [Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/) | Medium | ⭐ 🧩 | 07 |
| 241 | [Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) | Medium |  | 15 |
| 242 | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) | Easy | ⭐ | 04, 05, 22 |
| 252 | [Meeting Rooms](https://leetcode.com/problems/meeting-rooms/) | Easy | 🔒 | 08, 22 |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) | Medium | ⭐ 🧩 🔒 | 08, 12, 16, 22 |
| 260 | [Single Number III](https://leetcode.com/problems/single-number-iii/) | Medium |  | 18 |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) | Medium | ⭐ 🔒 | 13, 14, 22 |
| 264 | [Ugly Number II](https://leetcode.com/problems/ugly-number-ii/) | Medium | ⭐ | 19 |
| 268 | [Missing Number](https://leetcode.com/problems/missing-number/) | Easy | ⭐ | 18, 22 |
| 269 | [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) | Hard | ⭐ 🔒 | 13, 22 |
| 271 | [Encode and Decode Strings](https://leetcode.com/problems/encode-and-decode-strings/) | Medium | 🔒 | 22 |
| 274 | [H-Index](https://leetcode.com/problems/h-index/) | Medium |  | 08 |
| 278 | [First Bad Version](https://leetcode.com/problems/first-bad-version/) | Easy | ⭐ | 07 |
| 279 | [Perfect Squares](https://leetcode.com/problems/perfect-squares/) | Medium |  | 17, 19 |
| 282 | [Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) | Hard |  | 15 |
| 283 | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) | Easy | ⭐ | 04, 06 |
| 286 | [Walls and Gates](https://leetcode.com/problems/walls-and-gates/) | Medium | 🔒 | 13 |
| 287 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | Medium | ⭐ | 04, 22 |
| 295 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | Hard | ⭐ 🧩 | 12, 22 |
| 297 | [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) | Hard | ⭐ 🧩 | 11, 22 |
| 300 | [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) | Medium | ⭐ 🧩 | 17, 22 |
| 305 | [Number of Islands II](https://leetcode.com/problems/number-of-islands-ii/) | Hard | 🔒 | 20 |
| 307 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | Medium | 🧩 | 20 |
| 310 | [Minimum Height Trees](https://leetcode.com/problems/minimum-height-trees/) | Medium |  | 14 |
| 312 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | Hard | ⭐ | 17, 22 |
| 315 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | Hard | 🧩 | 08, 20 |
| 318 | [Maximum Product of Word Lengths](https://leetcode.com/problems/maximum-product-of-word-lengths/) | Medium |  | 18 |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | Medium | ⭐ 🧩 | 17, 22, 27 |
| 324 | [Wiggle Sort II](https://leetcode.com/problems/wiggle-sort-ii/) | Medium |  | 08 |
| 328 | [Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) | Medium |  | 10 |
| 329 | [Longest Increasing Path in a Matrix](https://leetcode.com/problems/longest-increasing-path-in-a-matrix/) | Hard |  | 22 |
| 332 | [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | Hard |  | 14, 22 |
| 337 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | Medium |  | 11, 17 |
| 338 | [Counting Bits](https://leetcode.com/problems/counting-bits/) | Easy | ⭐ 🧩 | 18, 22 |
| 342 | [Power of Four](https://leetcode.com/problems/power-of-four/) | Easy |  | 18 |
| 343 | [Integer Break](https://leetcode.com/problems/integer-break/) | Medium |  | 17 |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | Medium | ⭐ 🧩 | 05, 08, 12, 22 |
| 354 | [Russian Doll Envelopes](https://leetcode.com/problems/russian-doll-envelopes/) | Hard | ⭐ | 17 |
| 355 | [Design Twitter](https://leetcode.com/problems/design-twitter/) | Medium |  | 22 |
| 365 | [Water and Jug Problem](https://leetcode.com/problems/water-and-jug-problem/) | Medium |  | 19 |
| 371 | [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | Medium | 🧩 | 18, 22 |
| 376 | [Wiggle Subsequence](https://leetcode.com/problems/wiggle-subsequence/) | Medium |  | 16 |
| 377 | [Combination Sum IV](https://leetcode.com/problems/combination-sum-iv/) | Medium |  | 17 |
| 380 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | Medium | ⭐ | 05 |
| 387 | [First Unique Character in a String](https://leetcode.com/problems/first-unique-character-in-a-string/) | Easy | ⭐ | 05 |
| 394 | [Decode String](https://leetcode.com/problems/decode-string/) | Medium | ⭐ | 09 |
| 399 | [Evaluate Division](https://leetcode.com/problems/evaluate-division/) | Medium | ⭐ | 14, 20 |
| 402 | [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) | Medium | ⭐ | 09, 16 |
| 406 | [Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) | Medium | ⭐ | 08, 16 |
| 410 | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) | Hard | ⭐ 🧩 | 07 |
| 416 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | Medium | ⭐ | 17, 22 |
| 417 | [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) | Medium | ⭐ | 13, 22 |
| 421 | [Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/) | Medium | 🧩 | 18, 20 |
| 424 | [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | Medium |  | 06, 22 |
| 430 | [Flatten a Multilevel Doubly Linked List](https://leetcode.com/problems/flatten-a-multilevel-doubly-linked-list/) | Medium |  | 10 |
| 433 | [Minimum Genetic Mutation](https://leetcode.com/problems/minimum-genetic-mutation/) | Medium |  | 13 |
| 435 | [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | Medium | 🧩 | 08, 16, 22 |
| 437 | [Path Sum III](https://leetcode.com/problems/path-sum-iii/) | Medium | 🧩 | 11 |
| 438 | [Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) | Medium |  | 06 |
| 445 | [Add Two Numbers II](https://leetcode.com/problems/add-two-numbers-ii/) | Medium |  | 10 |
| 448 | [Find All Numbers Disappeared in an Array](https://leetcode.com/problems/find-all-numbers-disappeared-in-an-array/) | Easy | ⭐ | 04 |
| 450 | [Delete Node in a BST](https://leetcode.com/problems/delete-node-in-a-bst/) | Medium |  | 11 |
| 451 | [Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) | Medium |  | 08, 12 |
| 454 | [4Sum II](https://leetcode.com/problems/4sum-ii/) | Medium | ⭐ 🧩 | 05 |
| 455 | [Assign Cookies](https://leetcode.com/problems/assign-cookies/) | Easy | 🧩 | 16 |
| 460 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) (least frequently used) | Hard |  | 05, 20 |
| 461 | [Hamming Distance](https://leetcode.com/problems/hamming-distance/) | Easy |  | 18 |
| 463 | [Island Perimeter](https://leetcode.com/problems/island-perimeter/) | Easy |  | 13 |
| 470 | [Implement Rand10() Using Rand7()](https://leetcode.com/problems/implement-rand10-using-rand7/) | Medium |  | 19 |
| 473 | [Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) | Medium |  | 15 |
| 477 | [Total Hamming Distance](https://leetcode.com/problems/total-hamming-distance/) | Medium |  | 18 |
| 480 | [Sliding Window Median](https://leetcode.com/problems/sliding-window-median/) | Hard |  | 12 |
| 493 | [Reverse Pairs](https://leetcode.com/problems/reverse-pairs/) | Hard |  | 08 |
| 494 | [Target Sum](https://leetcode.com/problems/target-sum/) | Medium |  | 17, 22 |
| 496 | [Next Greater Element I](https://leetcode.com/problems/next-greater-element-i/) | Easy | ⭐ | 09 |
| 503 | [Next Greater Element II](https://leetcode.com/problems/next-greater-element-ii/) | Medium |  | 09 |
| 505 | [The Maze II](https://leetcode.com/problems/the-maze-ii/) | Medium | 🔒 | 14 |
| 509 | [Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) | Easy |  | 17 |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | Medium | ⭐ | 17, 22 |
| 528 | [Random Pick with Weight](https://leetcode.com/problems/random-pick-with-weight/) | Medium | 🧩 | 19 |
| 542 | [01 Matrix](https://leetcode.com/problems/01-matrix/) | Medium | ⭐ | 13 |
| 543 | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | Easy | ⭐ | 11, 22 |
| 546 | [Remove Boxes](https://leetcode.com/problems/remove-boxes/) | Hard |  | 17 |
| 547 | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | Medium | ⭐ 🧩 | 13, 14, 20 |
| 560 | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) | Medium | ⭐ 🧩 | 04, 05 |
| 567 | [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | Medium |  | 22 |
| 572 | [Subtree of Another Tree](https://leetcode.com/problems/subtree-of-another-tree/) | Easy |  | 22 |
| 621 | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | Medium | ⭐ 🧩 | 12, 16, 22 |
| 636 | [Exclusive Time of Functions](https://leetcode.com/problems/exclusive-time-of-functions/) | Medium |  | 09 |
| 647 | [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | Medium |  | 22 |
| 648 | [Replace Words](https://leetcode.com/problems/replace-words/) | Medium |  | 20 |
| 662 | [Maximum Width of Binary Tree](https://leetcode.com/problems/maximum-width-of-binary-tree/) | Medium |  | 11 |
| 664 | [Strange Printer](https://leetcode.com/problems/strange-printer/) | Hard |  | 17 |
| 677 | [Map Sum Pairs](https://leetcode.com/problems/map-sum-pairs/) | Medium |  | 20 |
| 678 | [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | Medium |  | 09, 22 |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | Medium | ⭐ | 13, 14, 20, 22 |
| 685 | [Redundant Connection II](https://leetcode.com/problems/redundant-connection-ii/) | Hard |  | 20 |
| 692 | [Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) | Medium |  | 12 |
| 695 | [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | Medium | ⭐ | 13, 22 |
| 698 | [Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) | Medium | ⭐ | 15, 17 |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | Easy | ⭐ | 07, 22 |
| 706 | [Design HashMap](https://leetcode.com/problems/design-hashmap/) | Easy |  | 05 |
| 715 | [Range Module](https://leetcode.com/problems/range-module/) | Hard |  | 20 |
| 716 | [Max Stack](https://leetcode.com/problems/max-stack/) | Hard |  | 09 |
| 720 | [Longest Word in Dictionary](https://leetcode.com/problems/longest-word-in-dictionary/) | Medium |  | 20 |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | Medium | ⭐ | 14, 20 |
| 729 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | Medium | ⭐ | 20 |
| 731 | [My Calendar II](https://leetcode.com/problems/my-calendar-ii/) | Medium |  | 20 |
| 733 | [Flood Fill](https://leetcode.com/problems/flood-fill/) | Easy | ⭐ | 13 |
| 735 | [Asteroid Collision](https://leetcode.com/problems/asteroid-collision/) | Medium |  | 09 |
| 739 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | Medium | ⭐ 🧩 | 09, 22 |
| 741 | [Cherry Pickup](https://leetcode.com/problems/cherry-pickup/) | Hard |  | 17 |
| 743 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | Medium | ⭐ 🧩 | 12, 14, 22 |
| 746 | [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | Easy |  | 17, 22 |
| 752 | [Open the Lock](https://leetcode.com/problems/open-the-lock/) | Medium |  | 13 |
| 763 | [Partition Labels](https://leetcode.com/problems/partition-labels/) | Medium | ⭐ 🧩 | 16, 22 |
| 767 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | Medium | ⭐ | 12, 16 |
| 772 | [Basic Calculator III](https://leetcode.com/problems/basic-calculator-iii/) | Hard | 🔒 | 09 |
| 773 | [Sliding Puzzle](https://leetcode.com/problems/sliding-puzzle/) | Hard |  | 13 |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | Hard | ⭐ | 14, 20, 22 |
| 785 | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | Medium | ⭐ 🧩 | 13 |
| 787 | [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) | Medium | ⭐ 🧩 | 14, 22 |
| 797 | [All Paths From Source to Target](https://leetcode.com/problems/all-paths-from-source-to-target/) | Medium |  | 13 |
| 802 | [Find Eventual Safe States](https://leetcode.com/problems/find-eventual-safe-states/) | Medium |  | 13 |
| 815 | [Bus Routes](https://leetcode.com/problems/bus-routes/) | Hard |  | 14 |
| 841 | [Keys and Rooms](https://leetcode.com/problems/keys-and-rooms/) | Medium |  | 13 |
| 842 | [Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) | Medium |  | 15 |
| 844 | [Backspace String Compare](https://leetcode.com/problems/backspace-string-compare/) | Easy |  | 09 |
| 846 | [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | Medium |  | 16, 22 |
| 847 | [Shortest Path Visiting All Nodes](https://leetcode.com/problems/shortest-path-visiting-all-nodes/) | Hard |  | 17 |
| 853 | [Car Fleet](https://leetcode.com/problems/car-fleet/) | Medium |  | 22 |
| 860 | [Lemonade Change](https://leetcode.com/problems/lemonade-change/) | Easy | ⭐ | 16 |
| 863 | [All Nodes Distance K in Binary Tree](https://leetcode.com/problems/all-nodes-distance-k-in-binary-tree/) | Medium |  | 11 |
| 870 | [Advantage Shuffle](https://leetcode.com/problems/advantage-shuffle/) | Medium |  | 16 |
| 875 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | Medium | ⭐ 🧩 | 07, 22 |
| 876 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | Easy | ⭐ | 10 |
| 881 | [Boats to Save People](https://leetcode.com/problems/boats-to-save-people/) | Medium | ⭐ | 16 |
| 886 | [Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) | Medium |  | 13 |
| 887 | [Super Egg Drop](https://leetcode.com/problems/super-egg-drop/) | Hard |  | 17 |
| 905 | [Sort Array By Parity](https://leetcode.com/problems/sort-array-by-parity/) | Easy |  | 08 |
| 907 | [Sum of Subarray Minimums](https://leetcode.com/problems/sum-of-subarray-minimums/) | Medium |  | 09 |
| 909 | [Snakes and Ladders](https://leetcode.com/problems/snakes-and-ladders/) | Medium |  | 13 |
| 931 | [Minimum Falling Path Sum](https://leetcode.com/problems/minimum-falling-path-sum/) | Medium |  | 17 |
| 932 | [Beautiful Array](https://leetcode.com/problems/beautiful-array/) | Medium |  | 15 |
| 943 | [Find the Shortest Superstring](https://leetcode.com/problems/find-the-shortest-superstring/) | Hard |  | 17 |
| 968 | [Binary Tree Cameras](https://leetcode.com/problems/binary-tree-cameras/) | Hard |  | 17 |
| 973 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | ⭐ | 12, 19, 22 |
| 981 | [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | Medium |  | 22 |
| 987 | [Vertical Order Traversal of a Binary Tree](https://leetcode.com/problems/vertical-order-traversal-of-a-binary-tree/) | Hard |  | 11 |
| 990 | [Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) | Medium |  | 14 |
| 992 | [Subarrays with K Different Integers](https://leetcode.com/problems/subarrays-with-k-different-integers/) | Hard | 🧩 | 06 |
| 994 | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | Medium | ⭐ 🧩 | 13, 22 |
| 1009 | [Complement of Base 10 Integer](https://leetcode.com/problems/complement-of-base-10-integer/) | Easy |  | 18 |
| 1029 | [Two City Scheduling](https://leetcode.com/problems/two-city-scheduling/) | Medium |  | 16 |
| 1046 | [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | Easy | ⭐ | 12, 22 |
| 1049 | [Last Stone Weight II](https://leetcode.com/problems/last-stone-weight-ii/) | Medium |  | 17 |
| 1071 | [Greatest Common Divisor of Strings](https://leetcode.com/problems/greatest-common-divisor-of-strings/) | Easy |  | 19 |
| 1091 | [Shortest Path in Binary Matrix](https://leetcode.com/problems/shortest-path-in-binary-matrix/) | Medium |  | 13 |
| 1094 | [Car Pooling](https://leetcode.com/problems/car-pooling/) | Medium |  | 08 |
| 1122 | [Relative Sort Array](https://leetcode.com/problems/relative-sort-array/) | Easy |  | 08 |
| 1135 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) | Medium | 🔒 | 14 |
| 1143 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | Medium | ⭐ | 17, 22 |
| 1167 | [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | Medium | 🔒 | 12, 16 |
| 1168 | [Optimize Water Distribution in a Village](https://leetcode.com/problems/optimize-water-distribution-in-a-village/) | Hard | 🔒 | 14 |
| 1192 | [Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/) | Hard | 🧩 | 14 |
| 1206 | [Design Skiplist](https://leetcode.com/problems/design-skiplist/) | Hard |  | 20 |
| 1306 | [Jump Game III](https://leetcode.com/problems/jump-game-iii/) | Medium |  | 13 |
| 1310 | [XOR Queries of a Subarray](https://leetcode.com/problems/xor-queries-of-a-subarray/) | Medium |  | 18 |
| 1318 | [Minimum Flips to Make a OR b Equal to c](https://leetcode.com/problems/minimum-flips-to-make-a-or-b-equal-to-c/) | Medium |  | 18 |
| 1319 | [Number of Operations to Make Network Connected](https://leetcode.com/problems/number-of-operations-to-make-network-connected/) | Medium |  | 14 |
| 1448 | [Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | Medium |  | 11 |
| 1483 | [Kth Ancestor of a Tree Node](https://leetcode.com/problems/kth-ancestor-of-a-tree-node/) | Hard |  | 20 |
| 1514 | [Path with Maximum Probability](https://leetcode.com/problems/path-with-maximum-probability/) | Medium | ⭐ | 14 |
| 1584 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | Medium | 🧩 | 14, 22 |
| 1631 | [Path With Minimum Effort](https://leetcode.com/problems/path-with-minimum-effort/) | Medium | 🧩 | 14 |
| 1642 | [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | Medium |  | 12 |
| 1653 | [Minimum Deletions to Make String Balanced](https://leetcode.com/problems/minimum-deletions-to-make-string-balanced/) | Medium |  | 16 |
| 1834 | [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | Medium |  | 12 |
| 1851 | [Minimum Interval to Include Each Query](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | Hard |  | 22 |
| 1971 | [Find if Path Exists in Graph](https://leetcode.com/problems/find-if-path-exists-in-graph/) | Easy |  | 13 |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [27 · Cheatsheet](27-cheatsheet.md) | [README](README.md) | — |

