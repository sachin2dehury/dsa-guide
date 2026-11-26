# 28 · Resources & Master Problem Index

> **Everything in this guide, cross-referenced and linked.** Part 1 is a curated
> (hand-picked, not exhaustive) set of external resources — the ones actually worth
> your time, with a note on what each is *for*. Part 2 is the **master index**: every
> LeetCode problem referenced anywhere in this guide, with its canonical statement and
> [AlgoMonster](https://algo.monster/) walkthrough side by side, its difficulty, and which chapters reference it.

> 🧠 **Reframe:** A problem index is a **training map, not a checklist to race through**.
> Every row below represents a reusable pattern contract—treat the problem title as a
> pointer to test your signal decoding, invariant proof, and spaced retrieval, rather
> than a solution to memorise.

**Where this fits:** Closing reference chapter of the guide. Use it alongside [22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) to locate where any problem is taught across chapters `00`–`27`.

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
| 🔒 | LeetCode **Premium** — LeetCode submission requires a subscription, while the paired AlgoMonster link provides a readable walkthrough |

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

> ⚠️ **Don't treat the index as a checklist to rush.** 489 problems solved shallowly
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

Suppose you choose **#1, Two Sum** because it is ⭐ and links to chapters 02, 03, 04, 05, and 22.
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
| [AlgoMonster](https://algo.monster/) | Pattern-first curriculum, decision flowchart, per-problem walkthroughs | Paired side by side with every problem row across this guide |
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

**489 problems** referenced across the guide — 87 Easy · 295 Medium · 107 Hard.
**99** are fully worked (🧩), **188** are flagged must-do (⭐), and **35** are LeetCode Premium (🔒).

Sorted by LeetCode number. Every row pairs the canonical LeetCode problem statement with its
[AlgoMonster](https://algo.monster/) walkthrough side by side. The **Chapters** column lists
every chapter whose `Problem Index` references that problem, and blank **Flags** cells
intentionally mean "no special marker".

**Linked chapter key for the compact number cells:**
[00](00-how-to-use-this-guide.md) ·
[02](02-problem-solving-framework.md) ·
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
[21](21-pattern-recognition.md) ·
[22](22-study-plan-and-problem-sets.md) ·
[23](23-mock-interview-playbook.md) ·
[25](25-kotlin-toolkit.md) ·
[26](26-templates.md) ·
[27](27-cheatsheet.md).

| # | Problem | AlgoMonster | Difficulty | Flags | Chapters |
|---:|---------|-------------|------------|-------|----------|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | ⭐ 🧩 | 02, 03, 04, 05, 22 |
| 2 | [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | [AlgoMonster #2](https://algo.monster/liteproblems/2) | Medium | ⭐ | 10, 22 |
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | [AlgoMonster #3](https://algo.monster/liteproblems/3) | Medium | ⭐ 🧩 | 05, 06, 22, 23, 26 |
| 4 | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | [AlgoMonster #4](https://algo.monster/liteproblems/4) | Hard | ⭐ 🧩 | 04, 07, 22 |
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | [AlgoMonster #5](https://algo.monster/liteproblems/5) | Medium | ⭐ | 04, 17, 22, 26 |
| 7 | [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | [AlgoMonster #7](https://algo.monster/liteproblems/7) | Medium | ⭐ 🧩 | 19, 22 |
| 8 | [String to Integer (atoi)](https://leetcode.com/problems/string-to-integer-atoi/) | [AlgoMonster #8](https://algo.monster/liteproblems/8) | Medium |  | 19 |
| 9 | [Palindrome Number](https://leetcode.com/problems/palindrome-number/) | [AlgoMonster #9](https://algo.monster/liteproblems/9) | Easy | ⭐ | 19 |
| 10 | [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) | [AlgoMonster #10](https://algo.monster/liteproblems/10) | Hard | ⭐ | 17, 22 |
| 11 | [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | [AlgoMonster #11](https://algo.monster/liteproblems/11) | Medium | ⭐ 🧩 | 06, 22, 26 |
| 12 | [Integer to Roman](https://leetcode.com/problems/integer-to-roman/) | [AlgoMonster #12](https://algo.monster/liteproblems/12) | Medium |  | 19 |
| 13 | [Roman to Integer](https://leetcode.com/problems/roman-to-integer/) | [AlgoMonster #13](https://algo.monster/liteproblems/13) | Easy | ⭐ | 19 |
| 15 | [3Sum](https://leetcode.com/problems/3sum/) | [AlgoMonster #15](https://algo.monster/liteproblems/15) | Medium | ⭐ 🧩 | 04, 06, 22 |
| 16 | [3Sum Closest](https://leetcode.com/problems/3sum-closest/) | [AlgoMonster #16](https://algo.monster/liteproblems/16) | Medium |  | 06 |
| 17 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) | [AlgoMonster #17](https://algo.monster/liteproblems/17) | Medium | ⭐ | 15, 22 |
| 18 | [4Sum](https://leetcode.com/problems/4sum/) | [AlgoMonster #18](https://algo.monster/liteproblems/18) | Medium |  | 04, 05, 06 |
| 19 | [Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/) | [AlgoMonster #19](https://algo.monster/liteproblems/19) | Medium | ⭐ 🧩 | 10, 22 |
| 20 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | [AlgoMonster #20](https://algo.monster/liteproblems/20) | Easy | ⭐ 🧩 | 09, 15, 22 |
| 21 | [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) | [AlgoMonster #21](https://algo.monster/liteproblems/21) | Easy | ⭐ 🧩 | 10, 22, 26 |
| 22 | [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | [AlgoMonster #22](https://algo.monster/liteproblems/22) | Medium | ⭐ 🧩 | 15, 22 |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | [AlgoMonster #23](https://algo.monster/liteproblems/23) | Hard | ⭐ 🧩 | 06, 10, 12, 22, 26 |
| 24 | [Swap Nodes in Pairs](https://leetcode.com/problems/swap-nodes-in-pairs/) | [AlgoMonster #24](https://algo.monster/liteproblems/24) | Medium |  | 10 |
| 25 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | [AlgoMonster #25](https://algo.monster/liteproblems/25) | Hard | ⭐ | 10, 22, 26 |
| 26 | [Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) | [AlgoMonster #26](https://algo.monster/liteproblems/26) | Easy | ⭐ | 04, 06, 26 |
| 27 | [Remove Element](https://leetcode.com/problems/remove-element/) | [AlgoMonster #27](https://algo.monster/liteproblems/27) | Easy |  | 26 |
| 28 | [Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) | [AlgoMonster #28](https://algo.monster/liteproblems/28) | Easy | ⭐ | 20, 26 |
| 29 | [Divide Two Integers](https://leetcode.com/problems/divide-two-integers/) | [AlgoMonster #29](https://algo.monster/liteproblems/29) | Medium | 🧩 | 18 |
| 30 | [Substring with Concatenation of All Words](https://leetcode.com/problems/substring-with-concatenation-of-all-words/) | [AlgoMonster #30](https://algo.monster/liteproblems/30) | Hard |  | 05 |
| 31 | [Next Permutation](https://leetcode.com/problems/next-permutation/) | [AlgoMonster #31](https://algo.monster/liteproblems/31) | Medium |  | 15 |
| 32 | [Longest Valid Parentheses](https://leetcode.com/problems/longest-valid-parentheses/) | [AlgoMonster #32](https://algo.monster/liteproblems/32) | Hard |  | 09 |
| 33 | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) | [AlgoMonster #33](https://algo.monster/liteproblems/33) | Medium | ⭐ | 07, 22 |
| 34 | [Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) | [AlgoMonster #34](https://algo.monster/liteproblems/34) | Medium | ⭐ 🧩 | 07, 26 |
| 35 | [Search Insert Position](https://leetcode.com/problems/search-insert-position/) | [AlgoMonster #35](https://algo.monster/liteproblems/35) | Easy | ⭐ | 07 |
| 37 | [Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) | [AlgoMonster #37](https://algo.monster/liteproblems/37) | Hard | ⭐ | 15 |
| 39 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | [AlgoMonster #39](https://algo.monster/liteproblems/39) | Medium | ⭐ 🧩 | 15, 22 |
| 40 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | [AlgoMonster #40](https://algo.monster/liteproblems/40) | Medium |  | 15, 22 |
| 41 | [First Missing Positive](https://leetcode.com/problems/first-missing-positive/) | [AlgoMonster #41](https://algo.monster/liteproblems/41) | Hard |  | 04 |
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | [AlgoMonster #42](https://algo.monster/liteproblems/42) | Hard | ⭐ 🧩 | 00, 06, 09, 22 |
| 43 | [Multiply Strings](https://leetcode.com/problems/multiply-strings/) | [AlgoMonster #43](https://algo.monster/liteproblems/43) | Medium |  | 19, 22 |
| 44 | [Wildcard Matching](https://leetcode.com/problems/wildcard-matching/) | [AlgoMonster #44](https://algo.monster/liteproblems/44) | Hard |  | 17 |
| 45 | [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | [AlgoMonster #45](https://algo.monster/liteproblems/45) | Medium | ⭐ 🧩 | 16, 17, 22 |
| 46 | [Permutations](https://leetcode.com/problems/permutations/) | [AlgoMonster #46](https://algo.monster/liteproblems/46) | Medium | ⭐ 🧩 | 15, 22, 26 |
| 47 | [Permutations II](https://leetcode.com/problems/permutations-ii/) | [AlgoMonster #47](https://algo.monster/liteproblems/47) | Medium |  | 15 |
| 48 | [Rotate Image](https://leetcode.com/problems/rotate-image/) | [AlgoMonster #48](https://algo.monster/liteproblems/48) | Medium | ⭐ 🧩 | 04, 22 |
| 49 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | [AlgoMonster #49](https://algo.monster/liteproblems/49) | Medium | ⭐ 🧩 | 03, 04, 05, 22 |
| 50 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | [AlgoMonster #50](https://algo.monster/liteproblems/50) | Medium | ⭐ 🧩 | 19, 22 |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | [AlgoMonster #51](https://algo.monster/liteproblems/51) | Hard | ⭐ 🧩 | 03, 15, 22, 26 |
| 52 | [N-Queens II](https://leetcode.com/problems/n-queens-ii/) | [AlgoMonster #52](https://algo.monster/liteproblems/52) | Hard |  | 15, 26 |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | [AlgoMonster #53](https://algo.monster/liteproblems/53) | Medium | ⭐ 🧩 | 04, 16, 17, 22 |
| 54 | [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) | [AlgoMonster #54](https://algo.monster/liteproblems/54) | Medium | ⭐ | 04, 22 |
| 55 | [Jump Game](https://leetcode.com/problems/jump-game/) | [AlgoMonster #55](https://algo.monster/liteproblems/55) | Medium | ⭐ | 16, 17, 22 |
| 56 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) | [AlgoMonster #56](https://algo.monster/liteproblems/56) | Medium | ⭐ 🧩 | 08, 16, 22 |
| 57 | [Insert Interval](https://leetcode.com/problems/insert-interval/) | [AlgoMonster #57](https://algo.monster/liteproblems/57) | Medium | ⭐ | 08, 22 |
| 60 | [Permutation Sequence](https://leetcode.com/problems/permutation-sequence/) | [AlgoMonster #60](https://algo.monster/liteproblems/60) | Hard |  | 15 |
| 61 | [Rotate List](https://leetcode.com/problems/rotate-list/) | [AlgoMonster #61](https://algo.monster/liteproblems/61) | Medium |  | 10 |
| 62 | [Unique Paths](https://leetcode.com/problems/unique-paths/) | [AlgoMonster #62](https://algo.monster/liteproblems/62) | Medium | ⭐ | 17, 22 |
| 63 | [Unique Paths II](https://leetcode.com/problems/unique-paths-ii/) | [AlgoMonster #63](https://algo.monster/liteproblems/63) | Medium | 🧩 | 17 |
| 64 | [Minimum Path Sum](https://leetcode.com/problems/minimum-path-sum/) | [AlgoMonster #64](https://algo.monster/liteproblems/64) | Medium | ⭐ | 17 |
| 66 | [Plus One](https://leetcode.com/problems/plus-one/) | [AlgoMonster #66](https://algo.monster/liteproblems/66) | Easy |  | 22 |
| 69 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | [AlgoMonster #69](https://algo.monster/liteproblems/69) | Easy | ⭐ | 07, 18, 19 |
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | [AlgoMonster #70](https://algo.monster/liteproblems/70) | Easy | ⭐ 🧩 | 17, 21, 22, 26 |
| 71 | [Simplify Path](https://leetcode.com/problems/simplify-path/) | [AlgoMonster #71](https://algo.monster/liteproblems/71) | Medium |  | 09 |
| 72 | [Edit Distance](https://leetcode.com/problems/edit-distance/) | [AlgoMonster #72](https://algo.monster/liteproblems/72) | Medium | ⭐ 🧩 | 17, 22, 26 |
| 73 | [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | [AlgoMonster #73](https://algo.monster/liteproblems/73) | Medium |  | 04, 22 |
| 74 | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | [AlgoMonster #74](https://algo.monster/liteproblems/74) | Medium | ⭐ | 07, 22 |
| 75 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | [AlgoMonster #75](https://algo.monster/liteproblems/75) | Medium | ⭐ 🧩 | 04, 06, 08, 26 |
| 76 | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) | [AlgoMonster #76](https://algo.monster/liteproblems/76) | Hard | ⭐ 🧩 | 06, 22, 26 |
| 77 | [Combinations](https://leetcode.com/problems/combinations/) | [AlgoMonster #77](https://algo.monster/liteproblems/77) | Medium | ⭐ | 15, 26 |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | [AlgoMonster #78](https://algo.monster/liteproblems/78) | Medium | ⭐ | 15, 18, 22, 26 |
| 79 | [Word Search](https://leetcode.com/problems/word-search/) | [AlgoMonster #79](https://algo.monster/liteproblems/79) | Medium | ⭐ 🧩 | 15, 22, 26 |
| 80 | [Remove Duplicates from Sorted Array II](https://leetcode.com/problems/remove-duplicates-from-sorted-array-ii/) | [AlgoMonster #80](https://algo.monster/liteproblems/80) | Medium |  | 04 |
| 81 | [Search in Rotated Sorted Array II](https://leetcode.com/problems/search-in-rotated-sorted-array-ii/) | [AlgoMonster #81](https://algo.monster/liteproblems/81) | Medium |  | 07 |
| 82 | [Remove Duplicates from Sorted List II](https://leetcode.com/problems/remove-duplicates-from-sorted-list-ii/) | [AlgoMonster #82](https://algo.monster/liteproblems/82) | Medium |  | 10 |
| 83 | [Remove Duplicates from Sorted List](https://leetcode.com/problems/remove-duplicates-from-sorted-list/) | [AlgoMonster #83](https://algo.monster/liteproblems/83) | Easy |  | 10 |
| 84 | [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) | [AlgoMonster #84](https://algo.monster/liteproblems/84) | Hard | ⭐ 🧩 | 09, 22, 26 |
| 85 | [Maximal Rectangle](https://leetcode.com/problems/maximal-rectangle/) | [AlgoMonster #85](https://algo.monster/liteproblems/85) | Hard |  | 09, 17 |
| 86 | [Partition List](https://leetcode.com/problems/partition-list/) | [AlgoMonster #86](https://algo.monster/liteproblems/86) | Medium |  | 10 |
| 88 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | [AlgoMonster #88](https://algo.monster/liteproblems/88) | Easy | ⭐ | 04, 06, 08, 10 |
| 89 | [Gray Code](https://leetcode.com/problems/gray-code/) | [AlgoMonster #89](https://algo.monster/liteproblems/89) | Medium |  | 18 |
| 90 | [Subsets II](https://leetcode.com/problems/subsets-ii/) | [AlgoMonster #90](https://algo.monster/liteproblems/90) | Medium | ⭐ 🧩 | 15, 22, 26 |
| 91 | [Decode Ways](https://leetcode.com/problems/decode-ways/) | [AlgoMonster #91](https://algo.monster/liteproblems/91) | Medium | ⭐ | 17, 22 |
| 92 | [Reverse Linked List II](https://leetcode.com/problems/reverse-linked-list-ii/) | [AlgoMonster #92](https://algo.monster/liteproblems/92) | Medium |  | 10 |
| 93 | [Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) | [AlgoMonster #93](https://algo.monster/liteproblems/93) | Medium |  | 15 |
| 94 | [Binary Tree Inorder Traversal](https://leetcode.com/problems/binary-tree-inorder-traversal/) | [AlgoMonster #94](https://algo.monster/liteproblems/94) | Easy |  | 26 |
| 96 | [Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) | [AlgoMonster #96](https://algo.monster/liteproblems/96) | Medium |  | 17, 19 |
| 97 | [Interleaving String](https://leetcode.com/problems/interleaving-string/) | [AlgoMonster #97](https://algo.monster/liteproblems/97) | Medium |  | 17, 22 |
| 98 | [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) | [AlgoMonster #98](https://algo.monster/liteproblems/98) | Medium | ⭐ 🧩 | 11, 22 |
| 99 | [Recover Binary Search Tree](https://leetcode.com/problems/recover-binary-search-tree/) | [AlgoMonster #99](https://algo.monster/liteproblems/99) | Medium |  | 11 |
| 100 | [Same Tree](https://leetcode.com/problems/same-tree/) | [AlgoMonster #100](https://algo.monster/liteproblems/100) | Easy |  | 11, 22 |
| 101 | [Symmetric Tree](https://leetcode.com/problems/symmetric-tree/) | [AlgoMonster #101](https://algo.monster/liteproblems/101) | Easy | ⭐ | 11 |
| 102 | [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) | [AlgoMonster #102](https://algo.monster/liteproblems/102) | Medium | ⭐ | 11, 22, 26 |
| 103 | [Binary Tree Zigzag Level Order Traversal](https://leetcode.com/problems/binary-tree-zigzag-level-order-traversal/) | [AlgoMonster #103](https://algo.monster/liteproblems/103) | Medium |  | 11, 26 |
| 104 | [Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) | [AlgoMonster #104](https://algo.monster/liteproblems/104) | Easy | ⭐ | 11, 22 |
| 105 | [Construct Binary Tree from Preorder and Inorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-preorder-and-inorder-traversal/) | [AlgoMonster #105](https://algo.monster/liteproblems/105) | Medium | ⭐ | 11, 22 |
| 106 | [Construct Binary Tree from Inorder and Postorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-inorder-and-postorder-traversal/) | [AlgoMonster #106](https://algo.monster/liteproblems/106) | Medium |  | 11 |
| 108 | [Convert Sorted Array to Binary Search Tree](https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/) | [AlgoMonster #108](https://algo.monster/liteproblems/108) | Easy |  | 11 |
| 110 | [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | [AlgoMonster #110](https://algo.monster/liteproblems/110) | Easy | ⭐ | 11, 22 |
| 111 | [Minimum Depth of Binary Tree](https://leetcode.com/problems/minimum-depth-of-binary-tree/) | [AlgoMonster #111](https://algo.monster/liteproblems/111) | Easy |  | 11, 26 |
| 112 | [Path Sum](https://leetcode.com/problems/path-sum/) | [AlgoMonster #112](https://algo.monster/liteproblems/112) | Easy | ⭐ | 11 |
| 113 | [Path Sum II](https://leetcode.com/problems/path-sum-ii/) | [AlgoMonster #113](https://algo.monster/liteproblems/113) | Medium |  | 11 |
| 114 | [Flatten Binary Tree to Linked List](https://leetcode.com/problems/flatten-binary-tree-to-linked-list/) | [AlgoMonster #114](https://algo.monster/liteproblems/114) | Medium |  | 11 |
| 115 | [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | [AlgoMonster #115](https://algo.monster/liteproblems/115) | Hard |  | 17, 22 |
| 116 | [Populating Next Right Pointers in Each Node](https://leetcode.com/problems/populating-next-right-pointers-in-each-node/) | [AlgoMonster #116](https://algo.monster/liteproblems/116) | Medium |  | 11 |
| 117 | [Populating Next Right Pointers in Each Node II](https://leetcode.com/problems/populating-next-right-pointers-in-each-node-ii/) | [AlgoMonster #117](https://algo.monster/liteproblems/117) | Medium |  | 11 |
| 120 | [Triangle](https://leetcode.com/problems/triangle/) | [AlgoMonster #120](https://algo.monster/liteproblems/120) | Medium |  | 17 |
| 121 | [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | [AlgoMonster #121](https://algo.monster/liteproblems/121) | Easy | ⭐ 🧩 | 04, 17, 22 |
| 122 | [Best Time to Buy and Sell Stock II](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/) | [AlgoMonster #122](https://algo.monster/liteproblems/122) | Medium | ⭐ | 04, 16, 17 |
| 123 | [Best Time to Buy and Sell Stock III](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iii/) | [AlgoMonster #123](https://algo.monster/liteproblems/123) | Hard |  | 17 |
| 124 | [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) | [AlgoMonster #124](https://algo.monster/liteproblems/124) | Hard | ⭐ 🧩 | 11, 17, 22 |
| 125 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | [AlgoMonster #125](https://algo.monster/liteproblems/125) | Easy | ⭐ | 04, 06, 22, 26 |
| 126 | [Word Ladder II](https://leetcode.com/problems/word-ladder-ii/) | [AlgoMonster #126](https://algo.monster/liteproblems/126) | Hard |  | 13 |
| 127 | [Word Ladder](https://leetcode.com/problems/word-ladder/) | [AlgoMonster #127](https://algo.monster/liteproblems/127) | Hard | ⭐ 🧩 | 13, 14, 22 |
| 128 | [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) | [AlgoMonster #128](https://algo.monster/liteproblems/128) | Medium | ⭐ 🧩 | 05, 22 |
| 129 | [Sum Root to Leaf Numbers](https://leetcode.com/problems/sum-root-to-leaf-numbers/) | [AlgoMonster #129](https://algo.monster/liteproblems/129) | Medium |  | 11 |
| 130 | [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | [AlgoMonster #130](https://algo.monster/liteproblems/130) | Medium |  | 13, 22 |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | [AlgoMonster #131](https://algo.monster/liteproblems/131) | Medium | ⭐ | 15, 17, 22 |
| 132 | [Palindrome Partitioning II](https://leetcode.com/problems/palindrome-partitioning-ii/) | [AlgoMonster #132](https://algo.monster/liteproblems/132) | Hard |  | 17 |
| 133 | [Clone Graph](https://leetcode.com/problems/clone-graph/) | [AlgoMonster #133](https://algo.monster/liteproblems/133) | Medium | ⭐ 🧩 | 10, 13, 22 |
| 134 | [Gas Station](https://leetcode.com/problems/gas-station/) | [AlgoMonster #134](https://algo.monster/liteproblems/134) | Medium | ⭐ 🧩 | 16, 22 |
| 135 | [Candy](https://leetcode.com/problems/candy/) | [AlgoMonster #135](https://algo.monster/liteproblems/135) | Hard | ⭐ | 16 |
| 136 | [Single Number](https://leetcode.com/problems/single-number/) | [AlgoMonster #136](https://algo.monster/liteproblems/136) | Easy | ⭐ 🧩 | 18, 22, 27 |
| 137 | [Single Number II](https://leetcode.com/problems/single-number-ii/) | [AlgoMonster #137](https://algo.monster/liteproblems/137) | Medium | ⭐ | 18 |
| 138 | [Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | [AlgoMonster #138](https://algo.monster/liteproblems/138) | Medium | 🧩 | 10, 13, 22 |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) | [AlgoMonster #139](https://algo.monster/liteproblems/139) | Medium | ⭐ | 15, 17, 22 |
| 140 | [Word Break II](https://leetcode.com/problems/word-break-ii/) | [AlgoMonster #140](https://algo.monster/liteproblems/140) | Hard |  | 17 |
| 141 | [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) | [AlgoMonster #141](https://algo.monster/liteproblems/141) | Easy | ⭐ | 10, 22, 26 |
| 142 | [Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/) | [AlgoMonster #142](https://algo.monster/liteproblems/142) | Medium | ⭐ 🧩 | 06, 10, 26 |
| 143 | [Reorder List](https://leetcode.com/problems/reorder-list/) | [AlgoMonster #143](https://algo.monster/liteproblems/143) | Medium | ⭐ | 10, 22 |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) (least recently used) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | ⭐ 🧩 | 05, 10, 20, 22, 26, 27 |
| 148 | [Sort List](https://leetcode.com/problems/sort-list/) | [AlgoMonster #148](https://algo.monster/liteproblems/148) | Medium | ⭐ | 10 |
| 149 | [Max Points on a Line](https://leetcode.com/problems/max-points-on-a-line/) | [AlgoMonster #149](https://algo.monster/liteproblems/149) | Hard | 🧩 | 19 |
| 150 | [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | [AlgoMonster #150](https://algo.monster/liteproblems/150) | Medium | ⭐ | 09, 22 |
| 152 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | [AlgoMonster #152](https://algo.monster/liteproblems/152) | Medium | ⭐ 🧩 | 04, 17, 22 |
| 153 | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) | [AlgoMonster #153](https://algo.monster/liteproblems/153) | Medium | ⭐ 🧩 | 07, 22 |
| 154 | [Find Minimum in Rotated Sorted Array II](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array-ii/) | [AlgoMonster #154](https://algo.monster/liteproblems/154) | Hard |  | 07 |
| 155 | [Min Stack](https://leetcode.com/problems/min-stack/) | [AlgoMonster #155](https://algo.monster/liteproblems/155) | Medium | ⭐ 🧩 | 09, 22 |
| 159 | [Longest Substring with At Most Two Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-two-distinct-characters/) | [AlgoMonster #159](https://algo.monster/liteproblems/159) | Medium | 🔒 | 06 |
| 160 | [Intersection of Two Linked Lists](https://leetcode.com/problems/intersection-of-two-linked-lists/) | [AlgoMonster #160](https://algo.monster/liteproblems/160) | Easy | ⭐ | 10 |
| 161 | [One Edit Distance](https://leetcode.com/problems/one-edit-distance/) | [AlgoMonster #161](https://algo.monster/liteproblems/161) | Medium | 🔒 | 17 |
| 162 | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) | [AlgoMonster #162](https://algo.monster/liteproblems/162) | Medium |  | 07 |
| 164 | [Maximum Gap](https://leetcode.com/problems/maximum-gap/) | [AlgoMonster #164](https://algo.monster/liteproblems/164) | Medium |  | 08 |
| 166 | [Fraction to Recurring Decimal](https://leetcode.com/problems/fraction-to-recurring-decimal/) | [AlgoMonster #166](https://algo.monster/liteproblems/166) | Medium |  | 19 |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | ⭐ 🧩 | 00, 04, 06, 22, 26 |
| 168 | [Excel Sheet Column Title](https://leetcode.com/problems/excel-sheet-column-title/) | [AlgoMonster #168](https://algo.monster/liteproblems/168) | Easy | 🧩 | 19 |
| 171 | [Excel Sheet Column Number](https://leetcode.com/problems/excel-sheet-column-number/) | [AlgoMonster #171](https://algo.monster/liteproblems/171) | Easy |  | 19 |
| 172 | [Factorial Trailing Zeroes](https://leetcode.com/problems/factorial-trailing-zeroes/) | [AlgoMonster #172](https://algo.monster/liteproblems/172) | Medium |  | 19 |
| 174 | [Dungeon Game](https://leetcode.com/problems/dungeon-game/) | [AlgoMonster #174](https://algo.monster/liteproblems/174) | Hard | ⭐ | 17 |
| 179 | [Largest Number](https://leetcode.com/problems/largest-number/) | [AlgoMonster #179](https://algo.monster/liteproblems/179) | Medium | ⭐ | 08 |
| 187 | [Repeated DNA Sequences](https://leetcode.com/problems/repeated-dna-sequences/) | [AlgoMonster #187](https://algo.monster/liteproblems/187) | Medium | ⭐ 🧩 | 05 |
| 188 | [Best Time to Buy and Sell Stock IV](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iv/) | [AlgoMonster #188](https://algo.monster/liteproblems/188) | Hard | ⭐ | 04, 17 |
| 189 | [Rotate Array](https://leetcode.com/problems/rotate-array/) | [AlgoMonster #189](https://algo.monster/liteproblems/189) | Medium | ⭐ | 04 |
| 190 | [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | [AlgoMonster #190](https://algo.monster/liteproblems/190) | Easy | 🧩 | 18, 22 |
| 191 | [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | [AlgoMonster #191](https://algo.monster/liteproblems/191) | Easy | ⭐ | 18, 22 |
| 198 | [House Robber](https://leetcode.com/problems/house-robber/) | [AlgoMonster #198](https://algo.monster/liteproblems/198) | Medium | ⭐ | 17, 22, 26 |
| 199 | [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | [AlgoMonster #199](https://algo.monster/liteproblems/199) | Medium | ⭐ | 11, 22, 26 |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | ⭐ 🧩 | 03, 13, 15, 22, 23, 26 |
| 201 | [Bitwise AND of Numbers Range](https://leetcode.com/problems/bitwise-and-of-numbers-range/) | [AlgoMonster #201](https://algo.monster/liteproblems/201) | Medium |  | 18 |
| 202 | [Happy Number](https://leetcode.com/problems/happy-number/) | [AlgoMonster #202](https://algo.monster/liteproblems/202) | Easy | ⭐ | 19, 22 |
| 203 | [Remove Linked List Elements](https://leetcode.com/problems/remove-linked-list-elements/) | [AlgoMonster #203](https://algo.monster/liteproblems/203) | Easy |  | 10 |
| 204 | [Count Primes](https://leetcode.com/problems/count-primes/) | [AlgoMonster #204](https://algo.monster/liteproblems/204) | Medium | ⭐ 🧩 | 19 |
| 206 | [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | [AlgoMonster #206](https://algo.monster/liteproblems/206) | Easy | ⭐ 🧩 | 10, 22, 26 |
| 207 | [Course Schedule](https://leetcode.com/problems/course-schedule/) | [AlgoMonster #207](https://algo.monster/liteproblems/207) | Medium | ⭐ 🧩 | 13, 14, 22 |
| 208 | [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) | [AlgoMonster #208](https://algo.monster/liteproblems/208) | Medium | ⭐ 🧩 | 20, 22, 26 |
| 209 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | [AlgoMonster #209](https://algo.monster/liteproblems/209) | Medium | ⭐ 🧩 | 06, 21, 23, 27 |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | [AlgoMonster #210](https://algo.monster/liteproblems/210) | Medium | ⭐ | 13, 14, 21, 22 |
| 211 | [Design Add and Search Words Data Structure](https://leetcode.com/problems/design-add-and-search-words-data-structure/) | [AlgoMonster #211](https://algo.monster/liteproblems/211) | Medium | ⭐ | 20, 22 |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | [AlgoMonster #212](https://algo.monster/liteproblems/212) | Hard | ⭐ | 15, 20, 21, 22 |
| 213 | [House Robber II](https://leetcode.com/problems/house-robber-ii/) | [AlgoMonster #213](https://algo.monster/liteproblems/213) | Medium |  | 17, 22 |
| 214 | [Shortest Palindrome](https://leetcode.com/problems/shortest-palindrome/) | [AlgoMonster #214](https://algo.monster/liteproblems/214) | Hard |  | 20 |
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | [AlgoMonster #215](https://algo.monster/liteproblems/215) | Medium | ⭐ 🧩 | 08, 12, 22, 25, 26 |
| 216 | [Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) | [AlgoMonster #216](https://algo.monster/liteproblems/216) | Medium |  | 15 |
| 217 | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | [AlgoMonster #217](https://algo.monster/liteproblems/217) | Easy | ⭐ | 04, 05, 22 |
| 218 | [The Skyline Problem](https://leetcode.com/problems/the-skyline-problem/) | [AlgoMonster #218](https://algo.monster/liteproblems/218) | Hard | 🧩 | 08, 12 |
| 220 | [Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/) | [AlgoMonster #220](https://algo.monster/liteproblems/220) | Hard |  | 20 |
| 221 | [Maximal Square](https://leetcode.com/problems/maximal-square/) | [AlgoMonster #221](https://algo.monster/liteproblems/221) | Medium | ⭐ | 09, 17 |
| 222 | [Count Complete Tree Nodes](https://leetcode.com/problems/count-complete-tree-nodes/) | [AlgoMonster #222](https://algo.monster/liteproblems/222) | Medium |  | 11 |
| 224 | [Basic Calculator](https://leetcode.com/problems/basic-calculator/) | [AlgoMonster #224](https://algo.monster/liteproblems/224) | Hard |  | 09 |
| 225 | [Implement Stack using Queues](https://leetcode.com/problems/implement-stack-using-queues/) | [AlgoMonster #225](https://algo.monster/liteproblems/225) | Easy |  | 09 |
| 226 | [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) | [AlgoMonster #226](https://algo.monster/liteproblems/226) | Easy | ⭐ | 11, 22 |
| 227 | [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) | [AlgoMonster #227](https://algo.monster/liteproblems/227) | Medium | ⭐ | 09 |
| 230 | [Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) | [AlgoMonster #230](https://algo.monster/liteproblems/230) | Medium | ⭐ 🧩 | 11, 22 |
| 231 | [Power of Two](https://leetcode.com/problems/power-of-two/) | [AlgoMonster #231](https://algo.monster/liteproblems/231) | Easy | ⭐ | 18 |
| 232 | [Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/) | [AlgoMonster #232](https://algo.monster/liteproblems/232) | Easy | 🧩 | 03, 09 |
| 234 | [Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) | [AlgoMonster #234](https://algo.monster/liteproblems/234) | Easy | ⭐ | 10, 26 |
| 235 | [Lowest Common Ancestor of a Binary Search Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) | [AlgoMonster #235](https://algo.monster/liteproblems/235) | Medium | ⭐ | 11, 22, 26 |
| 236 | [Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) | [AlgoMonster #236](https://algo.monster/liteproblems/236) | Medium | ⭐ 🧩 | 11, 20, 26 |
| 237 | [Delete Node in a Linked List](https://leetcode.com/problems/delete-node-in-a-linked-list/) | [AlgoMonster #237](https://algo.monster/liteproblems/237) | Medium |  | 10 |
| 238 | [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) | [AlgoMonster #238](https://algo.monster/liteproblems/238) | Medium | ⭐ 🧩 | 04, 22 |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | ⭐ 🧩 | 02, 06, 09, 22, 26 |
| 240 | [Search a 2D Matrix II](https://leetcode.com/problems/search-a-2d-matrix-ii/) | [AlgoMonster #240](https://algo.monster/liteproblems/240) | Medium | ⭐ 🧩 | 07 |
| 241 | [Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) | [AlgoMonster #241](https://algo.monster/liteproblems/241) | Medium |  | 15 |
| 242 | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) | [AlgoMonster #242](https://algo.monster/liteproblems/242) | Easy | ⭐ | 04, 05, 22 |
| 249 | [Group Shifted Strings](https://leetcode.com/problems/group-shifted-strings/) | [AlgoMonster #249](https://algo.monster/liteproblems/249) | Medium | 🔒 | 05 |
| 252 | [Meeting Rooms](https://leetcode.com/problems/meeting-rooms/) | [AlgoMonster #252](https://algo.monster/liteproblems/252) | Easy | 🔒 | 08, 22 |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) | [AlgoMonster #253](https://algo.monster/liteproblems/253) | Medium | ⭐ 🧩 🔒 | 08, 12, 16, 22 |
| 258 | [Add Digits](https://leetcode.com/problems/add-digits/) | [AlgoMonster #258](https://algo.monster/liteproblems/258) | Easy |  | 19 |
| 259 | [3Sum Smaller](https://leetcode.com/problems/3sum-smaller/) | [AlgoMonster #259](https://algo.monster/liteproblems/259) | Medium | 🔒 | 06 |
| 260 | [Single Number III](https://leetcode.com/problems/single-number-iii/) | [AlgoMonster #260](https://algo.monster/liteproblems/260) | Medium |  | 18 |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) | [AlgoMonster #261](https://algo.monster/liteproblems/261) | Medium | ⭐ 🔒 | 11, 13, 14, 20, 22 |
| 264 | [Ugly Number II](https://leetcode.com/problems/ugly-number-ii/) | [AlgoMonster #264](https://algo.monster/liteproblems/264) | Medium | ⭐ | 19 |
| 268 | [Missing Number](https://leetcode.com/problems/missing-number/) | [AlgoMonster #268](https://algo.monster/liteproblems/268) | Easy | ⭐ | 04, 18, 22 |
| 269 | [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) | [AlgoMonster #269](https://algo.monster/liteproblems/269) | Hard | ⭐ 🔒 | 13, 22 |
| 271 | [Encode and Decode Strings](https://leetcode.com/problems/encode-and-decode-strings/) | [AlgoMonster #271](https://algo.monster/liteproblems/271) | Medium | 🔒 | 04, 22 |
| 274 | [H-Index](https://leetcode.com/problems/h-index/) | [AlgoMonster #274](https://algo.monster/liteproblems/274) | Medium |  | 08 |
| 278 | [First Bad Version](https://leetcode.com/problems/first-bad-version/) | [AlgoMonster #278](https://algo.monster/liteproblems/278) | Easy | ⭐ | 07 |
| 279 | [Perfect Squares](https://leetcode.com/problems/perfect-squares/) | [AlgoMonster #279](https://algo.monster/liteproblems/279) | Medium |  | 17, 19 |
| 282 | [Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) | [AlgoMonster #282](https://algo.monster/liteproblems/282) | Hard |  | 15 |
| 283 | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) | [AlgoMonster #283](https://algo.monster/liteproblems/283) | Easy | ⭐ | 04, 06, 26 |
| 286 | [Walls and Gates](https://leetcode.com/problems/walls-and-gates/) | [AlgoMonster #286](https://algo.monster/liteproblems/286) | Medium | 🔒 | 13, 26 |
| 287 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | [AlgoMonster #287](https://algo.monster/liteproblems/287) | Medium | ⭐ | 04, 10, 21, 22 |
| 295 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | [AlgoMonster #295](https://algo.monster/liteproblems/295) | Hard | ⭐ 🧩 | 12, 21, 22, 26 |
| 297 | [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) | [AlgoMonster #297](https://algo.monster/liteproblems/297) | Hard | ⭐ 🧩 | 11, 22, 26 |
| 298 | [Binary Tree Longest Consecutive Sequence](https://leetcode.com/problems/binary-tree-longest-consecutive-sequence/) | [AlgoMonster #298](https://algo.monster/liteproblems/298) | Medium | 🔒 | 05 |
| 300 | [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) | [AlgoMonster #300](https://algo.monster/liteproblems/300) | Medium | ⭐ 🧩 | 17, 22, 26 |
| 301 | [Remove Invalid Parentheses](https://leetcode.com/problems/remove-invalid-parentheses/) | [AlgoMonster #301](https://algo.monster/liteproblems/301) | Hard |  | 09, 15 |
| 303 | [Range Sum Query - Immutable](https://leetcode.com/problems/range-sum-query-immutable/) | [AlgoMonster #303](https://algo.monster/liteproblems/303) | Easy | 🧩 | 03 |
| 304 | [Range Sum Query 2D - Immutable](https://leetcode.com/problems/range-sum-query-2d-immutable/) | [AlgoMonster #304](https://algo.monster/liteproblems/304) | Medium |  | 04 |
| 305 | [Number of Islands II](https://leetcode.com/problems/number-of-islands-ii/) | [AlgoMonster #305](https://algo.monster/liteproblems/305) | Hard | 🔒 | 20 |
| 307 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | [AlgoMonster #307](https://algo.monster/liteproblems/307) | Medium | ⭐ 🧩 | 20 |
| 308 | [Range Sum Query 2D - Mutable](https://leetcode.com/problems/range-sum-query-2d-mutable/) | [AlgoMonster #308](https://algo.monster/liteproblems/308) | Medium | 🔒 | 20 |
| 309 | [Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) | [AlgoMonster #309](https://algo.monster/liteproblems/309) | Medium | ⭐ | 04, 17, 22 |
| 310 | [Minimum Height Trees](https://leetcode.com/problems/minimum-height-trees/) | [AlgoMonster #310](https://algo.monster/liteproblems/310) | Medium |  | 14 |
| 312 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | [AlgoMonster #312](https://algo.monster/liteproblems/312) | Hard | ⭐ 🧩 | 17, 22, 26 |
| 315 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | [AlgoMonster #315](https://algo.monster/liteproblems/315) | Hard | ⭐ 🧩 | 08, 20, 26 |
| 318 | [Maximum Product of Word Lengths](https://leetcode.com/problems/maximum-product-of-word-lengths/) | [AlgoMonster #318](https://algo.monster/liteproblems/318) | Medium |  | 18 |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | [AlgoMonster #322](https://algo.monster/liteproblems/322) | Medium | ⭐ 🧩 | 16, 17, 22, 26, 27 |
| 323 | [Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) | [AlgoMonster #323](https://algo.monster/liteproblems/323) | Medium | 🔒 | 13, 14, 20, 22 |
| 324 | [Wiggle Sort II](https://leetcode.com/problems/wiggle-sort-ii/) | [AlgoMonster #324](https://algo.monster/liteproblems/324) | Medium |  | 08 |
| 325 | [Maximum Size Subarray Sum Equals k](https://leetcode.com/problems/maximum-size-subarray-sum-equals-k/) | [AlgoMonster #325](https://algo.monster/liteproblems/325) | Medium | 🔒 | 04 |
| 326 | [Power of Three](https://leetcode.com/problems/power-of-three/) | [AlgoMonster #326](https://algo.monster/liteproblems/326) | Easy |  | 18 |
| 327 | [Count of Range Sum](https://leetcode.com/problems/count-of-range-sum/) | [AlgoMonster #327](https://algo.monster/liteproblems/327) | Hard |  | 08, 20 |
| 328 | [Odd Even Linked List](https://leetcode.com/problems/odd-even-linked-list/) | [AlgoMonster #328](https://algo.monster/liteproblems/328) | Medium |  | 10 |
| 329 | [Longest Increasing Path in a Matrix](https://leetcode.com/problems/longest-increasing-path-in-a-matrix/) | [AlgoMonster #329](https://algo.monster/liteproblems/329) | Hard |  | 14, 22 |
| 332 | [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | [AlgoMonster #332](https://algo.monster/liteproblems/332) | Hard |  | 14, 22 |
| 333 | [Largest BST Subtree](https://leetcode.com/problems/largest-bst-subtree/) | [AlgoMonster #333](https://algo.monster/liteproblems/333) | Medium | 🔒 | 11 |
| 337 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | [AlgoMonster #337](https://algo.monster/liteproblems/337) | Medium |  | 11, 17 |
| 338 | [Counting Bits](https://leetcode.com/problems/counting-bits/) | [AlgoMonster #338](https://algo.monster/liteproblems/338) | Easy | ⭐ 🧩 | 18, 22 |
| 340 | [Longest Substring with At Most K Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-k-distinct-characters/) | [AlgoMonster #340](https://algo.monster/liteproblems/340) | Medium | 🔒 | 02, 06, 21 |
| 342 | [Power of Four](https://leetcode.com/problems/power-of-four/) | [AlgoMonster #342](https://algo.monster/liteproblems/342) | Easy |  | 18 |
| 343 | [Integer Break](https://leetcode.com/problems/integer-break/) | [AlgoMonster #343](https://algo.monster/liteproblems/343) | Medium |  | 17 |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | ⭐ 🧩 | 05, 08, 12, 21, 22, 25 |
| 349 | [Intersection of Two Arrays](https://leetcode.com/problems/intersection-of-two-arrays/) | [AlgoMonster #349](https://algo.monster/liteproblems/349) | Easy |  | 06 |
| 350 | [Intersection of Two Arrays II](https://leetcode.com/problems/intersection-of-two-arrays-ii/) | [AlgoMonster #350](https://algo.monster/liteproblems/350) | Easy |  | 06 |
| 352 | [Data Stream as Disjoint Intervals](https://leetcode.com/problems/data-stream-as-disjoint-intervals/) | [AlgoMonster #352](https://algo.monster/liteproblems/352) | Hard |  | 20 |
| 354 | [Russian Doll Envelopes](https://leetcode.com/problems/russian-doll-envelopes/) | [AlgoMonster #354](https://algo.monster/liteproblems/354) | Hard | ⭐ | 17 |
| 355 | [Design Twitter](https://leetcode.com/problems/design-twitter/) | [AlgoMonster #355](https://algo.monster/liteproblems/355) | Medium |  | 22 |
| 358 | [Rearrange String k Distance Apart](https://leetcode.com/problems/rearrange-string-k-distance-apart/) | [AlgoMonster #358](https://algo.monster/liteproblems/358) | Hard | 🔒 | 16 |
| 365 | [Water and Jug Problem](https://leetcode.com/problems/water-and-jug-problem/) | [AlgoMonster #365](https://algo.monster/liteproblems/365) | Medium |  | 13, 19 |
| 370 | [Range Addition](https://leetcode.com/problems/range-addition/) | [AlgoMonster #370](https://algo.monster/liteproblems/370) | Medium | 🔒 | 04 |
| 371 | [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | [AlgoMonster #371](https://algo.monster/liteproblems/371) | Medium | ⭐ 🧩 | 18, 22 |
| 372 | [Super Pow](https://leetcode.com/problems/super-pow/) | [AlgoMonster #372](https://algo.monster/liteproblems/372) | Medium |  | 19 |
| 373 | [Find K Pairs with Smallest Sums](https://leetcode.com/problems/find-k-pairs-with-smallest-sums/) | [AlgoMonster #373](https://algo.monster/liteproblems/373) | Medium |  | 12 |
| 376 | [Wiggle Subsequence](https://leetcode.com/problems/wiggle-subsequence/) | [AlgoMonster #376](https://algo.monster/liteproblems/376) | Medium |  | 16 |
| 377 | [Combination Sum IV](https://leetcode.com/problems/combination-sum-iv/) | [AlgoMonster #377](https://algo.monster/liteproblems/377) | Medium |  | 17 |
| 378 | [Kth Smallest Element in a Sorted Matrix](https://leetcode.com/problems/kth-smallest-element-in-a-sorted-matrix/) | [AlgoMonster #378](https://algo.monster/liteproblems/378) | Medium | ⭐ | 07, 12 |
| 380 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | [AlgoMonster #380](https://algo.monster/liteproblems/380) | Medium | ⭐ | 05, 26, 27 |
| 382 | [Linked List Random Node](https://leetcode.com/problems/linked-list-random-node/) | [AlgoMonster #382](https://algo.monster/liteproblems/382) | Medium |  | 19 |
| 384 | [Shuffle an Array](https://leetcode.com/problems/shuffle-an-array/) | [AlgoMonster #384](https://algo.monster/liteproblems/384) | Medium |  | 19 |
| 387 | [First Unique Character in a String](https://leetcode.com/problems/first-unique-character-in-a-string/) | [AlgoMonster #387](https://algo.monster/liteproblems/387) | Easy | ⭐ | 05 |
| 394 | [Decode String](https://leetcode.com/problems/decode-string/) | [AlgoMonster #394](https://algo.monster/liteproblems/394) | Medium | ⭐ | 09 |
| 399 | [Evaluate Division](https://leetcode.com/problems/evaluate-division/) | [AlgoMonster #399](https://algo.monster/liteproblems/399) | Medium | ⭐ | 14, 20 |
| 402 | [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) | [AlgoMonster #402](https://algo.monster/liteproblems/402) | Medium | ⭐ | 09, 16 |
| 406 | [Queue Reconstruction by Height](https://leetcode.com/problems/queue-reconstruction-by-height/) | [AlgoMonster #406](https://algo.monster/liteproblems/406) | Medium | ⭐ | 08, 16 |
| 407 | [Trapping Rain Water II](https://leetcode.com/problems/trapping-rain-water-ii/) | [AlgoMonster #407](https://algo.monster/liteproblems/407) | Hard |  | 06 |
| 410 | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) | [AlgoMonster #410](https://algo.monster/liteproblems/410) | Hard | ⭐ 🧩 | 07, 16 |
| 416 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | [AlgoMonster #416](https://algo.monster/liteproblems/416) | Medium | ⭐ | 17, 22 |
| 417 | [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) | [AlgoMonster #417](https://algo.monster/liteproblems/417) | Medium | ⭐ | 13, 22 |
| 421 | [Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/) | [AlgoMonster #421](https://algo.monster/liteproblems/421) | Medium | ⭐ 🧩 | 18, 20, 26 |
| 424 | [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | [AlgoMonster #424](https://algo.monster/liteproblems/424) | Medium |  | 06, 22 |
| 428 | [Serialize and Deserialize N-ary Tree](https://leetcode.com/problems/serialize-and-deserialize-n-ary-tree/) | [AlgoMonster #428](https://algo.monster/liteproblems/428) | Hard | 🔒 | 11 |
| 429 | [N-ary Tree Level Order Traversal](https://leetcode.com/problems/n-ary-tree-level-order-traversal/) | [AlgoMonster #429](https://algo.monster/liteproblems/429) | Medium |  | 11 |
| 430 | [Flatten a Multilevel Doubly Linked List](https://leetcode.com/problems/flatten-a-multilevel-doubly-linked-list/) | [AlgoMonster #430](https://algo.monster/liteproblems/430) | Medium |  | 10 |
| 433 | [Minimum Genetic Mutation](https://leetcode.com/problems/minimum-genetic-mutation/) | [AlgoMonster #433](https://algo.monster/liteproblems/433) | Medium |  | 13 |
| 435 | [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | [AlgoMonster #435](https://algo.monster/liteproblems/435) | Medium | ⭐ 🧩 | 08, 16, 22 |
| 437 | [Path Sum III](https://leetcode.com/problems/path-sum-iii/) | [AlgoMonster #437](https://algo.monster/liteproblems/437) | Medium | ⭐ 🧩 | 11 |
| 438 | [Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) | [AlgoMonster #438](https://algo.monster/liteproblems/438) | Medium |  | 05, 06 |
| 442 | [Find All Duplicates in an Array](https://leetcode.com/problems/find-all-duplicates-in-an-array/) | [AlgoMonster #442](https://algo.monster/liteproblems/442) | Medium |  | 04 |
| 445 | [Add Two Numbers II](https://leetcode.com/problems/add-two-numbers-ii/) | [AlgoMonster #445](https://algo.monster/liteproblems/445) | Medium |  | 10 |
| 448 | [Find All Numbers Disappeared in an Array](https://leetcode.com/problems/find-all-numbers-disappeared-in-an-array/) | [AlgoMonster #448](https://algo.monster/liteproblems/448) | Easy | ⭐ | 04 |
| 449 | [Serialize and Deserialize BST](https://leetcode.com/problems/serialize-and-deserialize-bst/) | [AlgoMonster #449](https://algo.monster/liteproblems/449) | Medium |  | 11 |
| 450 | [Delete Node in a BST](https://leetcode.com/problems/delete-node-in-a-bst/) | [AlgoMonster #450](https://algo.monster/liteproblems/450) | Medium |  | 11 |
| 451 | [Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) | [AlgoMonster #451](https://algo.monster/liteproblems/451) | Medium |  | 08, 12 |
| 452 | [Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) | [AlgoMonster #452](https://algo.monster/liteproblems/452) | Medium | ⭐ | 08, 16 |
| 454 | [4Sum II](https://leetcode.com/problems/4sum-ii/) | [AlgoMonster #454](https://algo.monster/liteproblems/454) | Medium | ⭐ 🧩 | 05 |
| 455 | [Assign Cookies](https://leetcode.com/problems/assign-cookies/) | [AlgoMonster #455](https://algo.monster/liteproblems/455) | Easy | ⭐ 🧩 | 16 |
| 459 | [Repeated Substring Pattern](https://leetcode.com/problems/repeated-substring-pattern/) | [AlgoMonster #459](https://algo.monster/liteproblems/459) | Easy |  | 20 |
| 460 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) (least frequently used) | [AlgoMonster #460](https://algo.monster/liteproblems/460) | Hard |  | 05, 10, 20 |
| 461 | [Hamming Distance](https://leetcode.com/problems/hamming-distance/) | [AlgoMonster #461](https://algo.monster/liteproblems/461) | Easy |  | 18 |
| 463 | [Island Perimeter](https://leetcode.com/problems/island-perimeter/) | [AlgoMonster #463](https://algo.monster/liteproblems/463) | Easy |  | 13 |
| 470 | [Implement Rand10() Using Rand7()](https://leetcode.com/problems/implement-rand10-using-rand7/) | [AlgoMonster #470](https://algo.monster/liteproblems/470) | Medium |  | 19 |
| 473 | [Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) | [AlgoMonster #473](https://algo.monster/liteproblems/473) | Medium |  | 15 |
| 474 | [Ones and Zeroes](https://leetcode.com/problems/ones-and-zeroes/) | [AlgoMonster #474](https://algo.monster/liteproblems/474) | Medium |  | 17 |
| 477 | [Total Hamming Distance](https://leetcode.com/problems/total-hamming-distance/) | [AlgoMonster #477](https://algo.monster/liteproblems/477) | Medium |  | 18 |
| 480 | [Sliding Window Median](https://leetcode.com/problems/sliding-window-median/) | [AlgoMonster #480](https://algo.monster/liteproblems/480) | Hard |  | 12 |
| 486 | [Predict the Winner](https://leetcode.com/problems/predict-the-winner/) | [AlgoMonster #486](https://algo.monster/liteproblems/486) | Medium |  | 17 |
| 493 | [Reverse Pairs](https://leetcode.com/problems/reverse-pairs/) | [AlgoMonster #493](https://algo.monster/liteproblems/493) | Hard |  | 08, 20 |
| 494 | [Target Sum](https://leetcode.com/problems/target-sum/) | [AlgoMonster #494](https://algo.monster/liteproblems/494) | Medium |  | 17, 22 |
| 496 | [Next Greater Element I](https://leetcode.com/problems/next-greater-element-i/) | [AlgoMonster #496](https://algo.monster/liteproblems/496) | Easy | ⭐ | 09 |
| 502 | [IPO](https://leetcode.com/problems/ipo/) | [AlgoMonster #502](https://algo.monster/liteproblems/502) | Hard |  | 12, 16 |
| 503 | [Next Greater Element II](https://leetcode.com/problems/next-greater-element-ii/) | [AlgoMonster #503](https://algo.monster/liteproblems/503) | Medium |  | 09 |
| 505 | [The Maze II](https://leetcode.com/problems/the-maze-ii/) | [AlgoMonster #505](https://algo.monster/liteproblems/505) | Medium | 🔒 | 14 |
| 509 | [Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) | [AlgoMonster #509](https://algo.monster/liteproblems/509) | Easy |  | 17, 26 |
| 516 | [Longest Palindromic Subsequence](https://leetcode.com/problems/longest-palindromic-subsequence/) | [AlgoMonster #516](https://algo.monster/liteproblems/516) | Medium |  | 17 |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | [AlgoMonster #518](https://algo.monster/liteproblems/518) | Medium | ⭐ | 15, 17, 22, 26 |
| 525 | [Contiguous Array](https://leetcode.com/problems/contiguous-array/) | [AlgoMonster #525](https://algo.monster/liteproblems/525) | Medium |  | 04 |
| 528 | [Random Pick with Weight](https://leetcode.com/problems/random-pick-with-weight/) | [AlgoMonster #528](https://algo.monster/liteproblems/528) | Medium | ⭐ 🧩 | 19 |
| 530 | [Minimum Absolute Difference in BST](https://leetcode.com/problems/minimum-absolute-difference-in-bst/) | [AlgoMonster #530](https://algo.monster/liteproblems/530) | Easy |  | 11 |
| 542 | [01 Matrix](https://leetcode.com/problems/01-matrix/) | [AlgoMonster #542](https://algo.monster/liteproblems/542) | Medium | ⭐ | 13, 26 |
| 543 | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | [AlgoMonster #543](https://algo.monster/liteproblems/543) | Easy | ⭐ | 11, 17, 22 |
| 546 | [Remove Boxes](https://leetcode.com/problems/remove-boxes/) | [AlgoMonster #546](https://algo.monster/liteproblems/546) | Hard |  | 17 |
| 547 | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | [AlgoMonster #547](https://algo.monster/liteproblems/547) | Medium | ⭐ 🧩 | 13, 14, 20 |
| 559 | [Maximum Depth of N-ary Tree](https://leetcode.com/problems/maximum-depth-of-n-ary-tree/) | [AlgoMonster #559](https://algo.monster/liteproblems/559) | Easy |  | 11 |
| 560 | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) | [AlgoMonster #560](https://algo.monster/liteproblems/560) | Medium | ⭐ 🧩 | 04, 05, 06 |
| 567 | [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | [AlgoMonster #567](https://algo.monster/liteproblems/567) | Medium |  | 06, 22 |
| 572 | [Subtree of Another Tree](https://leetcode.com/problems/subtree-of-another-tree/) | [AlgoMonster #572](https://algo.monster/liteproblems/572) | Easy |  | 22 |
| 583 | [Delete Operation for Two Strings](https://leetcode.com/problems/delete-operation-for-two-strings/) | [AlgoMonster #583](https://algo.monster/liteproblems/583) | Medium |  | 17 |
| 587 | [Erect the Fence](https://leetcode.com/problems/erect-the-fence/) | [AlgoMonster #587](https://algo.monster/liteproblems/587) | Hard |  | 19 |
| 589 | [N-ary Tree Preorder Traversal](https://leetcode.com/problems/n-ary-tree-preorder-traversal/) | [AlgoMonster #589](https://algo.monster/liteproblems/589) | Easy |  | 11 |
| 590 | [N-ary Tree Postorder Traversal](https://leetcode.com/problems/n-ary-tree-postorder-traversal/) | [AlgoMonster #590](https://algo.monster/liteproblems/590) | Easy |  | 11 |
| 600 | [Non-negative Integers without Consecutive Ones](https://leetcode.com/problems/non-negative-integers-without-consecutive-ones/) | [AlgoMonster #600](https://algo.monster/liteproblems/600) | Hard |  | 17 |
| 621 | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | [AlgoMonster #621](https://algo.monster/liteproblems/621) | Medium | ⭐ 🧩 | 12, 16, 22 |
| 622 | [Design Circular Queue](https://leetcode.com/problems/design-circular-queue/) | [AlgoMonster #622](https://algo.monster/liteproblems/622) | Medium |  | 09 |
| 632 | [Smallest Range Covering Elements from K Lists](https://leetcode.com/problems/smallest-range-covering-elements-from-k-lists/) | [AlgoMonster #632](https://algo.monster/liteproblems/632) | Hard |  | 12, 26 |
| 636 | [Exclusive Time of Functions](https://leetcode.com/problems/exclusive-time-of-functions/) | [AlgoMonster #636](https://algo.monster/liteproblems/636) | Medium |  | 09 |
| 637 | [Average of Levels in Binary Tree](https://leetcode.com/problems/average-of-levels-in-binary-tree/) | [AlgoMonster #637](https://algo.monster/liteproblems/637) | Easy |  | 26 |
| 641 | [Design Circular Deque](https://leetcode.com/problems/design-circular-deque/) | [AlgoMonster #641](https://algo.monster/liteproblems/641) | Medium |  | 09 |
| 642 | [Design Search Autocomplete System](https://leetcode.com/problems/design-search-autocomplete-system/) | [AlgoMonster #642](https://algo.monster/liteproblems/642) | Hard | 🔒 | 20 |
| 646 | [Maximum Length of Pair Chain](https://leetcode.com/problems/maximum-length-of-pair-chain/) | [AlgoMonster #646](https://algo.monster/liteproblems/646) | Medium |  | 08, 17 |
| 647 | [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | [AlgoMonster #647](https://algo.monster/liteproblems/647) | Medium |  | 22, 26 |
| 648 | [Replace Words](https://leetcode.com/problems/replace-words/) | [AlgoMonster #648](https://algo.monster/liteproblems/648) | Medium |  | 20 |
| 653 | [Two Sum IV - Input is a BST](https://leetcode.com/problems/two-sum-iv-input-is-a-bst/) | [AlgoMonster #653](https://algo.monster/liteproblems/653) | Easy |  | 11 |
| 662 | [Maximum Width of Binary Tree](https://leetcode.com/problems/maximum-width-of-binary-tree/) | [AlgoMonster #662](https://algo.monster/liteproblems/662) | Medium |  | 11 |
| 664 | [Strange Printer](https://leetcode.com/problems/strange-printer/) | [AlgoMonster #664](https://algo.monster/liteproblems/664) | Hard |  | 17 |
| 673 | [Number of Longest Increasing Subsequence](https://leetcode.com/problems/number-of-longest-increasing-subsequence/) | [AlgoMonster #673](https://algo.monster/liteproblems/673) | Medium |  | 17 |
| 677 | [Map Sum Pairs](https://leetcode.com/problems/map-sum-pairs/) | [AlgoMonster #677](https://algo.monster/liteproblems/677) | Medium |  | 20 |
| 678 | [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | [AlgoMonster #678](https://algo.monster/liteproblems/678) | Medium |  | 09, 22 |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | [AlgoMonster #684](https://algo.monster/liteproblems/684) | Medium | ⭐ | 13, 14, 20, 22 |
| 685 | [Redundant Connection II](https://leetcode.com/problems/redundant-connection-ii/) | [AlgoMonster #685](https://algo.monster/liteproblems/685) | Hard |  | 20 |
| 692 | [Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) | [AlgoMonster #692](https://algo.monster/liteproblems/692) | Medium |  | 05, 12 |
| 695 | [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | [AlgoMonster #695](https://algo.monster/liteproblems/695) | Medium | ⭐ | 13, 22 |
| 698 | [Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) | [AlgoMonster #698](https://algo.monster/liteproblems/698) | Medium | ⭐ | 15, 17 |
| 699 | [Falling Squares](https://leetcode.com/problems/falling-squares/) | [AlgoMonster #699](https://algo.monster/liteproblems/699) | Hard |  | 20 |
| 703 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | [AlgoMonster #703](https://algo.monster/liteproblems/703) | Easy |  | 05, 08, 12, 22 |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | [AlgoMonster #704](https://algo.monster/liteproblems/704) | Easy | ⭐ | 07, 22, 23 |
| 706 | [Design HashMap](https://leetcode.com/problems/design-hashmap/) | [AlgoMonster #706](https://algo.monster/liteproblems/706) | Easy |  | 05 |
| 713 | [Subarray Product Less Than K](https://leetcode.com/problems/subarray-product-less-than-k/) | [AlgoMonster #713](https://algo.monster/liteproblems/713) | Medium |  | 06, 17 |
| 714 | [Best Time to Buy and Sell Stock with Transaction Fee](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-transaction-fee/) | [AlgoMonster #714](https://algo.monster/liteproblems/714) | Medium |  | 17 |
| 715 | [Range Module](https://leetcode.com/problems/range-module/) | [AlgoMonster #715](https://algo.monster/liteproblems/715) | Hard |  | 20 |
| 716 | [Max Stack](https://leetcode.com/problems/max-stack/) | [AlgoMonster #716](https://algo.monster/liteproblems/716) | Hard | 🔒 | 09 |
| 718 | [Maximum Length of Repeated Subarray](https://leetcode.com/problems/maximum-length-of-repeated-subarray/) | [AlgoMonster #718](https://algo.monster/liteproblems/718) | Medium |  | 17 |
| 720 | [Longest Word in Dictionary](https://leetcode.com/problems/longest-word-in-dictionary/) | [AlgoMonster #720](https://algo.monster/liteproblems/720) | Medium |  | 20 |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | [AlgoMonster #721](https://algo.monster/liteproblems/721) | Medium | ⭐ | 13, 14, 20, 21, 26 |
| 727 | [Minimum Window Subsequence](https://leetcode.com/problems/minimum-window-subsequence/) | [AlgoMonster #727](https://algo.monster/liteproblems/727) | Hard | 🔒 | 06 |
| 729 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | [AlgoMonster #729](https://algo.monster/liteproblems/729) | Medium | ⭐ | 08, 20, 25 |
| 731 | [My Calendar II](https://leetcode.com/problems/my-calendar-ii/) | [AlgoMonster #731](https://algo.monster/liteproblems/731) | Medium |  | 08, 20 |
| 732 | [My Calendar III](https://leetcode.com/problems/my-calendar-iii/) | [AlgoMonster #732](https://algo.monster/liteproblems/732) | Hard |  | 08, 20 |
| 733 | [Flood Fill](https://leetcode.com/problems/flood-fill/) | [AlgoMonster #733](https://algo.monster/liteproblems/733) | Easy | ⭐ | 13 |
| 735 | [Asteroid Collision](https://leetcode.com/problems/asteroid-collision/) | [AlgoMonster #735](https://algo.monster/liteproblems/735) | Medium |  | 09 |
| 739 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | [AlgoMonster #739](https://algo.monster/liteproblems/739) | Medium | ⭐ 🧩 | 09, 21, 22, 26 |
| 741 | [Cherry Pickup](https://leetcode.com/problems/cherry-pickup/) | [AlgoMonster #741](https://algo.monster/liteproblems/741) | Hard |  | 17 |
| 743 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | [AlgoMonster #743](https://algo.monster/liteproblems/743) | Medium | ⭐ 🧩 | 12, 14, 22 |
| 746 | [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | [AlgoMonster #746](https://algo.monster/liteproblems/746) | Easy |  | 17, 22 |
| 752 | [Open the Lock](https://leetcode.com/problems/open-the-lock/) | [AlgoMonster #752](https://algo.monster/liteproblems/752) | Medium |  | 13 |
| 759 | [Employee Free Time](https://leetcode.com/problems/employee-free-time/) | [AlgoMonster #759](https://algo.monster/liteproblems/759) | Hard | 🔒 | 08 |
| 763 | [Partition Labels](https://leetcode.com/problems/partition-labels/) | [AlgoMonster #763](https://algo.monster/liteproblems/763) | Medium | ⭐ 🧩 | 16, 22 |
| 767 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | [AlgoMonster #767](https://algo.monster/liteproblems/767) | Medium | ⭐ | 12, 16 |
| 772 | [Basic Calculator III](https://leetcode.com/problems/basic-calculator-iii/) | [AlgoMonster #772](https://algo.monster/liteproblems/772) | Hard | 🔒 | 09 |
| 773 | [Sliding Puzzle](https://leetcode.com/problems/sliding-puzzle/) | [AlgoMonster #773](https://algo.monster/liteproblems/773) | Hard |  | 13 |
| 774 | [Minimize Max Distance to Gas Station](https://leetcode.com/problems/minimize-max-distance-to-gas-station/) | [AlgoMonster #774](https://algo.monster/liteproblems/774) | Hard | 🔒 | 07 |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | [AlgoMonster #778](https://algo.monster/liteproblems/778) | Hard | ⭐ | 14, 20, 22 |
| 783 | [Minimum Distance Between BST Nodes](https://leetcode.com/problems/minimum-distance-between-bst-nodes/) | [AlgoMonster #783](https://algo.monster/liteproblems/783) | Easy |  | 11 |
| 785 | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | [AlgoMonster #785](https://algo.monster/liteproblems/785) | Medium | ⭐ 🧩 | 13, 26 |
| 787 | [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) | [AlgoMonster #787](https://algo.monster/liteproblems/787) | Medium | ⭐ 🧩 | 14, 22 |
| 797 | [All Paths From Source to Target](https://leetcode.com/problems/all-paths-from-source-to-target/) | [AlgoMonster #797](https://algo.monster/liteproblems/797) | Medium |  | 13 |
| 802 | [Find Eventual Safe States](https://leetcode.com/problems/find-eventual-safe-states/) | [AlgoMonster #802](https://algo.monster/liteproblems/802) | Medium |  | 13 |
| 815 | [Bus Routes](https://leetcode.com/problems/bus-routes/) | [AlgoMonster #815](https://algo.monster/liteproblems/815) | Hard |  | 14 |
| 841 | [Keys and Rooms](https://leetcode.com/problems/keys-and-rooms/) | [AlgoMonster #841](https://algo.monster/liteproblems/841) | Medium |  | 13 |
| 842 | [Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) | [AlgoMonster #842](https://algo.monster/liteproblems/842) | Medium |  | 15 |
| 844 | [Backspace String Compare](https://leetcode.com/problems/backspace-string-compare/) | [AlgoMonster #844](https://algo.monster/liteproblems/844) | Easy |  | 09 |
| 846 | [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | [AlgoMonster #846](https://algo.monster/liteproblems/846) | Medium |  | 16, 22 |
| 847 | [Shortest Path Visiting All Nodes](https://leetcode.com/problems/shortest-path-visiting-all-nodes/) | [AlgoMonster #847](https://algo.monster/liteproblems/847) | Hard |  | 17 |
| 853 | [Car Fleet](https://leetcode.com/problems/car-fleet/) | [AlgoMonster #853](https://algo.monster/liteproblems/853) | Medium |  | 22 |
| 855 | [Exam Room](https://leetcode.com/problems/exam-room/) | [AlgoMonster #855](https://algo.monster/liteproblems/855) | Medium |  | 20 |
| 857 | [Minimum Cost to Hire K Workers](https://leetcode.com/problems/minimum-cost-to-hire-k-workers/) | [AlgoMonster #857](https://algo.monster/liteproblems/857) | Hard |  | 16 |
| 860 | [Lemonade Change](https://leetcode.com/problems/lemonade-change/) | [AlgoMonster #860](https://algo.monster/liteproblems/860) | Easy | ⭐ | 16 |
| 862 | [Shortest Subarray with Sum at Least K](https://leetcode.com/problems/shortest-subarray-with-sum-at-least-k/) | [AlgoMonster #862](https://algo.monster/liteproblems/862) | Hard |  | 06, 09 |
| 863 | [All Nodes Distance K in Binary Tree](https://leetcode.com/problems/all-nodes-distance-k-in-binary-tree/) | [AlgoMonster #863](https://algo.monster/liteproblems/863) | Medium |  | 11 |
| 864 | [Shortest Path to Get All Keys](https://leetcode.com/problems/shortest-path-to-get-all-keys/) | [AlgoMonster #864](https://algo.monster/liteproblems/864) | Hard |  | 13 |
| 870 | [Advantage Shuffle](https://leetcode.com/problems/advantage-shuffle/) | [AlgoMonster #870](https://algo.monster/liteproblems/870) | Medium |  | 16 |
| 875 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | [AlgoMonster #875](https://algo.monster/liteproblems/875) | Medium | ⭐ 🧩 | 07, 16, 22 |
| 876 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | [AlgoMonster #876](https://algo.monster/liteproblems/876) | Easy | ⭐ | 06, 10, 26 |
| 877 | [Stone Game](https://leetcode.com/problems/stone-game/) | [AlgoMonster #877](https://algo.monster/liteproblems/877) | Medium |  | 17 |
| 881 | [Boats to Save People](https://leetcode.com/problems/boats-to-save-people/) | [AlgoMonster #881](https://algo.monster/liteproblems/881) | Medium | ⭐ | 16 |
| 886 | [Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) | [AlgoMonster #886](https://algo.monster/liteproblems/886) | Medium |  | 13, 20 |
| 887 | [Super Egg Drop](https://leetcode.com/problems/super-egg-drop/) | [AlgoMonster #887](https://algo.monster/liteproblems/887) | Hard |  | 17 |
| 901 | [Online Stock Span](https://leetcode.com/problems/online-stock-span/) | [AlgoMonster #901](https://algo.monster/liteproblems/901) | Medium |  | 09, 26, 27 |
| 902 | [Numbers At Most N Given Digit Set](https://leetcode.com/problems/numbers-at-most-n-given-digit-set/) | [AlgoMonster #902](https://algo.monster/liteproblems/902) | Hard |  | 17 |
| 905 | [Sort Array By Parity](https://leetcode.com/problems/sort-array-by-parity/) | [AlgoMonster #905](https://algo.monster/liteproblems/905) | Easy |  | 08 |
| 907 | [Sum of Subarray Minimums](https://leetcode.com/problems/sum-of-subarray-minimums/) | [AlgoMonster #907](https://algo.monster/liteproblems/907) | Medium | 🧩 | 09 |
| 909 | [Snakes and Ladders](https://leetcode.com/problems/snakes-and-ladders/) | [AlgoMonster #909](https://algo.monster/liteproblems/909) | Medium |  | 13 |
| 918 | [Maximum Sum Circular Subarray](https://leetcode.com/problems/maximum-sum-circular-subarray/) | [AlgoMonster #918](https://algo.monster/liteproblems/918) | Medium |  | 04 |
| 921 | [Minimum Add to Make Parentheses Valid](https://leetcode.com/problems/minimum-add-to-make-parentheses-valid/) | [AlgoMonster #921](https://algo.monster/liteproblems/921) | Medium |  | 09 |
| 931 | [Minimum Falling Path Sum](https://leetcode.com/problems/minimum-falling-path-sum/) | [AlgoMonster #931](https://algo.monster/liteproblems/931) | Medium |  | 17 |
| 932 | [Beautiful Array](https://leetcode.com/problems/beautiful-array/) | [AlgoMonster #932](https://algo.monster/liteproblems/932) | Medium |  | 15 |
| 943 | [Find the Shortest Superstring](https://leetcode.com/problems/find-the-shortest-superstring/) | [AlgoMonster #943](https://algo.monster/liteproblems/943) | Hard |  | 17 |
| 947 | [Most Stones Removed with Same Row or Column](https://leetcode.com/problems/most-stones-removed-with-same-row-or-column/) | [AlgoMonster #947](https://algo.monster/liteproblems/947) | Medium |  | 14, 20 |
| 968 | [Binary Tree Cameras](https://leetcode.com/problems/binary-tree-cameras/) | [AlgoMonster #968](https://algo.monster/liteproblems/968) | Hard |  | 17 |
| 973 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | [AlgoMonster #973](https://algo.monster/liteproblems/973) | Medium | ⭐ | 08, 12, 19, 22 |
| 974 | [Subarray Sums Divisible by K](https://leetcode.com/problems/subarray-sums-divisible-by-k/) | [AlgoMonster #974](https://algo.monster/liteproblems/974) | Medium |  | 04 |
| 981 | [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | [AlgoMonster #981](https://algo.monster/liteproblems/981) | Medium |  | 22 |
| 986 | [Interval List Intersections](https://leetcode.com/problems/interval-list-intersections/) | [AlgoMonster #986](https://algo.monster/liteproblems/986) | Medium |  | 08 |
| 987 | [Vertical Order Traversal of a Binary Tree](https://leetcode.com/problems/vertical-order-traversal-of-a-binary-tree/) | [AlgoMonster #987](https://algo.monster/liteproblems/987) | Hard |  | 11 |
| 990 | [Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) | [AlgoMonster #990](https://algo.monster/liteproblems/990) | Medium |  | 14, 20 |
| 992 | [Subarrays with K Different Integers](https://leetcode.com/problems/subarrays-with-k-different-integers/) | [AlgoMonster #992](https://algo.monster/liteproblems/992) | Hard | ⭐ 🧩 | 06, 26 |
| 994 | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | [AlgoMonster #994](https://algo.monster/liteproblems/994) | Medium | ⭐ 🧩 | 13, 22, 26 |
| 1004 | [Max Consecutive Ones III](https://leetcode.com/problems/max-consecutive-ones-iii/) | [AlgoMonster #1004](https://algo.monster/liteproblems/1004) | Medium |  | 05 |
| 1009 | [Complement of Base 10 Integer](https://leetcode.com/problems/complement-of-base-10-integer/) | [AlgoMonster #1009](https://algo.monster/liteproblems/1009) | Easy |  | 18 |
| 1011 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | [AlgoMonster #1011](https://algo.monster/liteproblems/1011) | Medium | ⭐ 🧩 | 02, 07, 16 |
| 1012 | [Numbers With Repeated Digits](https://leetcode.com/problems/numbers-with-repeated-digits/) | [AlgoMonster #1012](https://algo.monster/liteproblems/1012) | Hard |  | 17 |
| 1024 | [Video Stitching](https://leetcode.com/problems/video-stitching/) | [AlgoMonster #1024](https://algo.monster/liteproblems/1024) | Medium |  | 16 |
| 1029 | [Two City Scheduling](https://leetcode.com/problems/two-city-scheduling/) | [AlgoMonster #1029](https://algo.monster/liteproblems/1029) | Medium |  | 16 |
| 1042 | [Flower Planting With No Adjacent](https://leetcode.com/problems/flower-planting-with-no-adjacent/) | [AlgoMonster #1042](https://algo.monster/liteproblems/1042) | Medium |  | 13 |
| 1044 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | [AlgoMonster #1044](https://algo.monster/liteproblems/1044) | Hard |  | 05, 20 |
| 1046 | [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | [AlgoMonster #1046](https://algo.monster/liteproblems/1046) | Easy | ⭐ | 12, 22 |
| 1047 | [Remove All Adjacent Duplicates In String](https://leetcode.com/problems/remove-all-adjacent-duplicates-in-string/) | [AlgoMonster #1047](https://algo.monster/liteproblems/1047) | Easy |  | 09 |
| 1048 | [Longest String Chain](https://leetcode.com/problems/longest-string-chain/) | [AlgoMonster #1048](https://algo.monster/liteproblems/1048) | Medium |  | 17 |
| 1049 | [Last Stone Weight II](https://leetcode.com/problems/last-stone-weight-ii/) | [AlgoMonster #1049](https://algo.monster/liteproblems/1049) | Medium |  | 17 |
| 1054 | [Distant Barcodes](https://leetcode.com/problems/distant-barcodes/) | [AlgoMonster #1054](https://algo.monster/liteproblems/1054) | Medium |  | 16 |
| 1066 | [Campus Bikes II](https://leetcode.com/problems/campus-bikes-ii/) | [AlgoMonster #1066](https://algo.monster/liteproblems/1066) | Medium | 🔒 | 17 |
| 1071 | [Greatest Common Divisor of Strings](https://leetcode.com/problems/greatest-common-divisor-of-strings/) | [AlgoMonster #1071](https://algo.monster/liteproblems/1071) | Easy |  | 19 |
| 1091 | [Shortest Path in Binary Matrix](https://leetcode.com/problems/shortest-path-in-binary-matrix/) | [AlgoMonster #1091](https://algo.monster/liteproblems/1091) | Medium |  | 13 |
| 1092 | [Shortest Common Supersequence](https://leetcode.com/problems/shortest-common-supersequence/) | [AlgoMonster #1092](https://algo.monster/liteproblems/1092) | Hard |  | 17, 26 |
| 1094 | [Car Pooling](https://leetcode.com/problems/car-pooling/) | [AlgoMonster #1094](https://algo.monster/liteproblems/1094) | Medium |  | 04, 08 |
| 1101 | [The Earliest Moment When Everyone Become Friends](https://leetcode.com/problems/the-earliest-moment-when-everyone-become-friends/) | [AlgoMonster #1101](https://algo.monster/liteproblems/1101) | Medium | 🔒 | 20 |
| 1102 | [Path With Maximum Minimum Value](https://leetcode.com/problems/path-with-maximum-minimum-value/) | [AlgoMonster #1102](https://algo.monster/liteproblems/1102) | Medium | 🔒 | 14 |
| 1109 | [Corporate Flight Bookings](https://leetcode.com/problems/corporate-flight-bookings/) | [AlgoMonster #1109](https://algo.monster/liteproblems/1109) | Medium |  | 04 |
| 1122 | [Relative Sort Array](https://leetcode.com/problems/relative-sort-array/) | [AlgoMonster #1122](https://algo.monster/liteproblems/1122) | Easy |  | 08 |
| 1135 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) | [AlgoMonster #1135](https://algo.monster/liteproblems/1135) | Medium | 🔒 | 14, 20 |
| 1136 | [Parallel Courses](https://leetcode.com/problems/parallel-courses/) | [AlgoMonster #1136](https://algo.monster/liteproblems/1136) | Medium | 🔒 | 14 |
| 1137 | [N-th Tribonacci Number](https://leetcode.com/problems/n-th-tribonacci-number/) | [AlgoMonster #1137](https://algo.monster/liteproblems/1137) | Easy |  | 17 |
| 1143 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | [AlgoMonster #1143](https://algo.monster/liteproblems/1143) | Medium | ⭐ | 17, 22, 26 |
| 1167 | [Minimum Cost to Connect Sticks](https://leetcode.com/problems/minimum-cost-to-connect-sticks/) | [AlgoMonster #1167](https://algo.monster/liteproblems/1167) | Medium | 🔒 | 12, 16 |
| 1168 | [Optimize Water Distribution in a Village](https://leetcode.com/problems/optimize-water-distribution-in-a-village/) | [AlgoMonster #1168](https://algo.monster/liteproblems/1168) | Hard | 🔒 | 14 |
| 1192 | [Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/) | [AlgoMonster #1192](https://algo.monster/liteproblems/1192) | Hard | ⭐ 🧩 | 14 |
| 1206 | [Design Skiplist](https://leetcode.com/problems/design-skiplist/) | [AlgoMonster #1206](https://algo.monster/liteproblems/1206) | Hard |  | 20 |
| 1248 | [Count Number of Nice Subarrays](https://leetcode.com/problems/count-number-of-nice-subarrays/) | [AlgoMonster #1248](https://algo.monster/liteproblems/1248) | Medium |  | 06 |
| 1254 | [Number of Closed Islands](https://leetcode.com/problems/number-of-closed-islands/) | [AlgoMonster #1254](https://algo.monster/liteproblems/1254) | Medium |  | 13 |
| 1283 | [Find the Smallest Divisor Given a Threshold](https://leetcode.com/problems/find-the-smallest-divisor-given-a-threshold/) | [AlgoMonster #1283](https://algo.monster/liteproblems/1283) | Medium |  | 07, 21 |
| 1288 | [Remove Covered Intervals](https://leetcode.com/problems/remove-covered-intervals/) | [AlgoMonster #1288](https://algo.monster/liteproblems/1288) | Medium |  | 08 |
| 1306 | [Jump Game III](https://leetcode.com/problems/jump-game-iii/) | [AlgoMonster #1306](https://algo.monster/liteproblems/1306) | Medium |  | 13, 16 |
| 1310 | [XOR Queries of a Subarray](https://leetcode.com/problems/xor-queries-of-a-subarray/) | [AlgoMonster #1310](https://algo.monster/liteproblems/1310) | Medium |  | 18 |
| 1318 | [Minimum Flips to Make a OR b Equal to c](https://leetcode.com/problems/minimum-flips-to-make-a-or-b-equal-to-c/) | [AlgoMonster #1318](https://algo.monster/liteproblems/1318) | Medium |  | 18 |
| 1319 | [Number of Operations to Make Network Connected](https://leetcode.com/problems/number-of-operations-to-make-network-connected/) | [AlgoMonster #1319](https://algo.monster/liteproblems/1319) | Medium |  | 14 |
| 1334 | [Find the City With the Smallest Number of Neighbors at a Threshold Distance](https://leetcode.com/problems/find-the-city-with-the-smallest-number-of-neighbors-at-a-threshold-distance/) | [AlgoMonster #1334](https://algo.monster/liteproblems/1334) | Medium |  | 14 |
| 1337 | [The K Weakest Rows in a Matrix](https://leetcode.com/problems/the-k-weakest-rows-in-a-matrix/) | [AlgoMonster #1337](https://algo.monster/liteproblems/1337) | Easy |  | 12 |
| 1345 | [Jump Game IV](https://leetcode.com/problems/jump-game-iv/) | [AlgoMonster #1345](https://algo.monster/liteproblems/1345) | Hard |  | 16 |
| 1368 | [Minimum Cost to Make at Least One Valid Path in a Grid](https://leetcode.com/problems/minimum-cost-to-make-at-least-one-valid-path-in-a-grid/) | [AlgoMonster #1368](https://algo.monster/liteproblems/1368) | Hard |  | 14 |
| 1392 | [Longest Happy Prefix](https://leetcode.com/problems/longest-happy-prefix/) | [AlgoMonster #1392](https://algo.monster/liteproblems/1392) | Hard |  | 20 |
| 1425 | [Constrained Subsequence Sum](https://leetcode.com/problems/constrained-subsequence-sum/) | [AlgoMonster #1425](https://algo.monster/liteproblems/1425) | Hard |  | 09 |
| 1448 | [Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | [AlgoMonster #1448](https://algo.monster/liteproblems/1448) | Medium |  | 11, 22 |
| 1463 | [Cherry Pickup II](https://leetcode.com/problems/cherry-pickup-ii/) | [AlgoMonster #1463](https://algo.monster/liteproblems/1463) | Hard |  | 17 |
| 1472 | [Design Browser History](https://leetcode.com/problems/design-browser-history/) | [AlgoMonster #1472](https://algo.monster/liteproblems/1472) | Medium |  | 10 |
| 1482 | [Minimum Number of Days to Make m Bouquets](https://leetcode.com/problems/minimum-number-of-days-to-make-m-bouquets/) | [AlgoMonster #1482](https://algo.monster/liteproblems/1482) | Medium |  | 07, 16 |
| 1483 | [Kth Ancestor of a Tree Node](https://leetcode.com/problems/kth-ancestor-of-a-tree-node/) | [AlgoMonster #1483](https://algo.monster/liteproblems/1483) | Hard |  | 20 |
| 1486 | [XOR Operation in an Array](https://leetcode.com/problems/xor-operation-in-an-array/) | [AlgoMonster #1486](https://algo.monster/liteproblems/1486) | Easy |  | 18 |
| 1489 | [Find Critical and Pseudo-Critical Edges in Minimum Spanning Tree](https://leetcode.com/problems/find-critical-and-pseudo-critical-edges-in-minimum-spanning-tree/) | [AlgoMonster #1489](https://algo.monster/liteproblems/1489) | Hard |  | 14 |
| 1514 | [Path with Maximum Probability](https://leetcode.com/problems/path-with-maximum-probability/) | [AlgoMonster #1514](https://algo.monster/liteproblems/1514) | Medium | ⭐ | 14 |
| 1547 | [Minimum Cost to Cut a Stick](https://leetcode.com/problems/minimum-cost-to-cut-a-stick/) | [AlgoMonster #1547](https://algo.monster/liteproblems/1547) | Hard |  | 17 |
| 1552 | [Magnetic Force Between Two Balls](https://leetcode.com/problems/magnetic-force-between-two-balls/) | [AlgoMonster #1552](https://algo.monster/liteproblems/1552) | Medium |  | 07 |
| 1584 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | [AlgoMonster #1584](https://algo.monster/liteproblems/1584) | Medium | ⭐ 🧩 | 14, 20, 22 |
| 1631 | [Path With Minimum Effort](https://leetcode.com/problems/path-with-minimum-effort/) | [AlgoMonster #1631](https://algo.monster/liteproblems/1631) | Medium | ⭐ 🧩 | 14 |
| 1642 | [Furthest Building You Can Reach](https://leetcode.com/problems/furthest-building-you-can-reach/) | [AlgoMonster #1642](https://algo.monster/liteproblems/1642) | Medium |  | 12 |
| 1649 | [Create Sorted Array through Instructions](https://leetcode.com/problems/create-sorted-array-through-instructions/) | [AlgoMonster #1649](https://algo.monster/liteproblems/1649) | Hard |  | 20 |
| 1653 | [Minimum Deletions to Make String Balanced](https://leetcode.com/problems/minimum-deletions-to-make-string-balanced/) | [AlgoMonster #1653](https://algo.monster/liteproblems/1653) | Medium |  | 16 |
| 1696 | [Jump Game VI](https://leetcode.com/problems/jump-game-vi/) | [AlgoMonster #1696](https://algo.monster/liteproblems/1696) | Medium |  | 09 |
| 1707 | [Maximum XOR With an Element From Array](https://leetcode.com/problems/maximum-xor-with-an-element-from-array/) | [AlgoMonster #1707](https://algo.monster/liteproblems/1707) | Hard |  | 18, 20 |
| 1755 | [Closest Subsequence Sum](https://leetcode.com/problems/closest-subsequence-sum/) | [AlgoMonster #1755](https://algo.monster/liteproblems/1755) | Hard |  | 05 |
| 1803 | [Count Pairs With XOR in a Range](https://leetcode.com/problems/count-pairs-with-xor-in-a-range/) | [AlgoMonster #1803](https://algo.monster/liteproblems/1803) | Hard |  | 20 |
| 1804 | [Implement Trie II (Prefix Tree)](https://leetcode.com/problems/implement-trie-ii-prefix-tree/) | [AlgoMonster #1804](https://algo.monster/liteproblems/1804) | Medium | 🔒 | 20 |
| 1834 | [Single-Threaded CPU](https://leetcode.com/problems/single-threaded-cpu/) | [AlgoMonster #1834](https://algo.monster/liteproblems/1834) | Medium |  | 12 |
| 1851 | [Minimum Interval to Include Each Query](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | [AlgoMonster #1851](https://algo.monster/liteproblems/1851) | Hard |  | 22 |
| 1899 | [Merge Triplets to Form Target Triplet](https://leetcode.com/problems/merge-triplets-to-form-target-triplet/) | [AlgoMonster #1899](https://algo.monster/liteproblems/1899) | Medium |  | 22 |
| 1928 | [Minimum Cost to Reach Destination in Time](https://leetcode.com/problems/minimum-cost-to-reach-destination-in-time/) | [AlgoMonster #1928](https://algo.monster/liteproblems/1928) | Hard |  | 14 |
| 1938 | [Maximum Genetic Difference Query](https://leetcode.com/problems/maximum-genetic-difference-query/) | [AlgoMonster #1938](https://algo.monster/liteproblems/1938) | Hard |  | 20 |
| 1971 | [Find if Path Exists in Graph](https://leetcode.com/problems/find-if-path-exists-in-graph/) | [AlgoMonster #1971](https://algo.monster/liteproblems/1971) | Easy |  | 13 |
| 2095 | [Delete the Middle Node of a Linked List](https://leetcode.com/problems/delete-the-middle-node-of-a-linked-list/) | [AlgoMonster #2095](https://algo.monster/liteproblems/2095) | Medium |  | 10 |
| 2104 | [Sum of Subarray Ranges](https://leetcode.com/problems/sum-of-subarray-ranges/) | [AlgoMonster #2104](https://algo.monster/liteproblems/2104) | Medium |  | 09 |
| 2290 | [Minimum Obstacle Removal to Reach Corner](https://leetcode.com/problems/minimum-obstacle-removal-to-reach-corner/) | [AlgoMonster #2290](https://algo.monster/liteproblems/2290) | Hard |  | 14 |
| 2719 | [Count of Integers](https://leetcode.com/problems/count-of-integers/) | [AlgoMonster #2719](https://algo.monster/liteproblems/2719) | Hard |  | 17 |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [27 · Cheatsheet](27-cheatsheet.md) | [README](README.md) | — |

