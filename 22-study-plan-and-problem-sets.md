# 22 · Study Plan & Problem Sets

> **A plan beats a pile of problems.** Grinding LeetCode randomly is how people
> do 400 problems and still freeze in the room. Learn how to turn each attempt
> into a reusable pattern, record it, and schedule practice with three concrete
> plans and a curated ~150-problem core set.

> 🧠 **Reframe:** Solving a problem today only proves you can hold it in short-term
> working memory. Durable interview readiness comes from **spaced retrieval**: closing
> the editorial, reconstructing from a blank editor, logging the one-line trigger, and
> re-solving unassisted 3 days, 1 week, and 1 month later.

**Where this fits:** Open this chapter in week one alongside [00 · How to Use This Guide](00-how-to-use-this-guide.md), use [21 · Pattern Recognition](21-pattern-recognition.md) when you stall on a problem, and transition to [23 · The Interview Playbook](23-mock-interview-playbook.md) once you reach timed mock interviews.

> ⚠️ **Volume is a vanity metric.** "How many have you solved?" is the wrong
> question. Optimise for **"how many unseen problems can you now solve unaided?"**

**In this chapter:**
[How to actually learn DSA](#1-how-to-actually-learn-dsa) ·
[The solve log](#2-the-solve-log) ·
[Three concrete plans](#3-three-concrete-plans) ·
[The problem lists explained](#4-the-problem-lists-explained) ·
[The ~150-problem core set](#5-the-150-problem-core-set) ·
[Milestones & self-assessment](#6-milestones-and-self-assessment) ·
[Plateau troubleshooting](#7-plateau-troubleshooting) ·
[Timed practice & mock cadence](#8-timed-practice-and-mock-cadence) ·
[References & further reading](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 1. How to actually learn DSA

Recognising a solution is easier than generating it, but a data structures and
algorithms (DSA) interview tests generation.

**In one line.** The **fluency trap** is mistaking familiar-looking material for
something you can produce unaided. **Active recall**, also called **retrieval
practice**, means trying to reconstruct an answer before looking at it.

> 🌍 **Real-world analogy.** Re-reading a map makes the route look obvious; walking
it without the map reveals which turns you actually remember. The map is the
editorial, and finding the turns unaided is reconstructing the solution.

**🧠 Why it works — the mechanism, step by step.**

1. **Attempt before looking.** Choosing an approach exposes what you cannot yet
   retrieve; merely recognising someone else's code hides that gap.
2. **Get feedback on the gap.** Read the smallest useful hint, then explain why
   the missing step is valid.
3. **Close the source and reconstruct.** A blank-page attempt checks whether you
   can generate the reasoning rather than follow it.

| What happens | What it tells you | Next action |
|---|---|---|
| The editorial looks obvious | You recognise it, not necessarily recall it | Close it and start from blank |
| You stall without it | A specific step is missing | Seek one hint, explain it, retry |
| You solve and justify it unaided | Retrieval succeeded today | Test it again after a delay |

**🤔 In plain English.** Reading gives you an explanation; trying without it
shows whether you can use that explanation yourself.

> ⚠️ Immediate reconstruction is not proof of lasting learning. The delayed
> re-solves below check whether the idea survives beyond today's session.

### The learner's question-decoding card

Before the timer starts, create this row in scratch notes. It prevents “I solved
the code but never learned how to recognise it.”

| Decoder field | What you record | Why it belongs in the study plan |
|---|---|---|
| **What is given / asked?** | Paraphrase the input, output, and tie-breaking in your own words | Proves you understood the task instead of pattern-matching the title |
| **Constraints / guarantees** | Maximum sizes and promises such as sorted, positive, tree, directed acyclic graph (DAG: no directed cycle), or immutable | Converts the prompt into a target complexity and rules tools in/out |
| **Extracted signals** | Two or three structural clues, not just keywords | Builds a reusable signal→tool memory |
| **Legal tools** | Candidate algorithms plus each one's precondition | Trains you to reject an attractive but invalid pattern |
| **Target complexity** | Required time/space before coding | Makes “too slow” quantitative |
| **Next diagnostic move** | Tiny trace, counterexample, invariant (a fact every step preserves), recurrence, or monotonicity check | Gives you an action when recognition stalls |

Use exactly the same card on re-solves. Improvement means you fill it faster
and with fewer false candidates—not merely that your remembered code appears
faster.

### 🧠 Why it works — desirable difficulties

**In one line.** Bjork's **desirable difficulties** are practice conditions that
increase useful mental effort and can improve later retention or transfer.
Difficulty alone is not the goal: you need feedback and a task within reach.

The five techniques below make different parts of practice effortful. For
**dynamic programming (DP)**, for example, choosing the state yourself matters
more than copying a completed table.

| Technique | What most people do (weak) | What you should do (strong) | Why it wins |
|-----------|----------------------------|-----------------------------|-------------|
| **Active recall** | Re-read the editorial | Close it, re-implement from a blank file | Producing the answer exercises retrieval and exposes gaps |
| **Spaced repetition** (reviews separated by increasing delays) | Solve once, move on | Re-solve after 3 days / 1 week / 1 month | The delay tests memory after immediate familiarity has faded |
| **Deliberate practice** (targeted work with feedback) | Grind easies you already know | Work on a specific step you *can't quite* do | Feedback tells you which part to repair on the next attempt |
| **Interleaving** (mixing topics) | Do 20 DP problems in a row | Mix DP, graphs, two-pointers in a session | You must choose the tool instead of relying on the topic label |
| **Elaboration** (explaining in your own words) | Read the code | Write the one-line "why" of the trick | Connects the new idea to a pattern you already understand |

> 💡 **Blocking vs interleaving is the sleeper.** Doing a big block of one topic
> feels great — your accuracy climbs within the block because you already know
> which tool to use. But the interview never tells you the topic.
>
> **Interleaving can lower practice accuracy while improving later tool
> selection.** Study in topic blocks early, then mix them once you have 3–4
> tools to choose between.

### The learning loop for a single problem

A **solve log** is a record of each attempt, the clue you needed, and when to
try again. It connects today's feedback to tomorrow's practice.

Use this timed loop for drills after learning the basic tool; first encounters
with a pattern remain untimed.

```mermaid
flowchart TD
    A["Read problem<br/>Start a timer"] --> B{"Solved in<br/>30-45 min?"}
    B -->|Yes| C["Code it fully<br/>Test it"]
    B -->|"No, stuck"| D["Read the HINT only<br/>not the solution"]
    D --> E{"Unstuck now?"}
    E -->|Yes| C
    E -->|"Still stuck"| F["Read the full solution<br/>until you understand WHY"]
    F --> G["CLOSE it.<br/>Re-implement from a blank file"]
    C --> H["Write the one-line insight<br/>in your solve log"]
    G --> H
    H --> I["Schedule re-solves:<br/>3 days / 1 week / 1 month"]
    I --> J["Re-solve from scratch<br/>on each due date"]
```

**The spaced-repetition loop, isolated.** A review is passed only when you can
reconstruct the approach and invariant from a blank page; recognising old code
does not advance the schedule.

> 🌍 **Real-world analogy.** Walk the same route again a few days later, then after
a longer gap. If you need the map at a junction, practise that turn and return
sooner; a successful unaided journey earns a longer gap.

```mermaid
flowchart LR
    A["Solve or study today"] --> B["Review in 3 days"]
    B --> C{"Blank-page solve<br/>and explanation?"}
    C -->|"yes"| D["Review in 1 week"]
    C -->|"no"| E["Read minimum hint,<br/>re-implement, reset to 3 days"]
    D --> F{"Still unaided?"}
    F -->|"yes"| G["Review in 1 month"]
    F -->|"no"| E
    G --> H{"Fast, correct,<br/>invariant explained?"}
    H -->|"yes"| I["Retire to monthly/random mix"]
    H -->|"no"| E
    E --> B
```

**Dry run — one review schedule.** These are gaps after the latest successful
attempt, not three fixed dates measured from the first solve.

| Attempt | Result | Next review |
|---|---|---|
| 1 September | Needed the solution; then reconstructed it | 4 September (+3 days) |
| 4 September | Solved and explained unaided | 11 September (+1 week) |
| 11 September | Needed a hint again | 14 September (+3 days) |
| 14 September | Solved and explained unaided | 21 September (+1 week) |

The missed recall shortens the interval rather than advancing it. ✓

🤔 **In plain English:**

| Step | What you're really doing | The trap it avoids |
|------|--------------------------|--------------------|
| Start a timer | Simulating interview pressure | Endless untimed "study" that never builds speed |
| Hint, not solution | Getting the *minimum* unblock | Learned helplessness — reaching for the answer |
| Read until you understand *why* | Extracting the transferable idea | Memorising code you can't regenerate |
| **Close it, re-implement** | The actual learning event | The fluency trap — mistaking recognition for skill |
| One-line insight | Compressing the problem to a pattern | Solving 300 problems as 300 unrelated facts |
| Re-solve on schedule | Fighting the forgetting curve | Waking up empty two weeks before the loop |

### The 40-minute timebox rule (memorise this)

This is the single most important operational rule in the chapter. Run it on
**every** problem:

1. **Attempt for 30–45 minutes once you know the basic tool.** Write brute force,
   then try to optimise. This uses the **generation effect**: attempting an
   answer before studying feedback can help you remember it. When first learning
   a pattern, work untimed; add pressure as described in section 8.
2. **Stuck? Read the _hint_, not the solution.** One nudge. Most editorials and
   NeetCode videos reveal the key idea in the first 60 seconds — stop there.
3. **Still stuck after the hint?** Read the full solution — but only until you
   understand *why* it works, not to memorise the code.
4. **Then close it and re-implement from a blank file.** Non-negotiable. If you
   cannot reproduce it without looking, you have not learned it — you have
   watched it.
5. **Re-solve after gaps of 3 days, 1 week, 1 month.** Start with a three-day gap;
   lengthen it after unaided recall, reset it after needing help. When you can
   solve it cold and explain the invariant, move it to occasional mixed review.

> ⚠️ **The most common failure is skipping step 4.** Reading a solution and
> moving on feels efficient and teaches you almost nothing. Reading fewer
> problems but *closing and re-implementing* every one is how you actually get
> ready. Ten problems learned this way beat fifty skimmed.

> 🏭 **Where this is actually used.** [Anki](https://apps.ankiweb.net/) schedules
spaced-repetition flashcards using your recall feedback. For DSA, use the prompt
to reconstruct an invariant or approach, not merely recognise a code screenshot.

> 📖 **Go deeper:** [How to attack a problem](02-problem-solving-framework.md) ·
> [Choosing between patterns](21-pattern-recognition.md) ·
> [Anki](https://apps.ankiweb.net/)

---

## 2. The solve log

If you do one new thing after reading this chapter, do this. **Keep a solve
log** — a single table (a Markdown file, a Google Sheet, a Notion table, an
Anki deck — the tool does not matter) with one row per problem attempt.

### The schema

| Column | Type | Why it's there |
|--------|------|----------------|
| **Problem** | text + LeetCode (LC) number | The identity. Number lets you re-find it |
| **Date** | date | Drives spaced repetition |
| **Pattern** | tag | Lets you audit coverage and spot weak areas |
| **Time taken** | minutes | Your speed trend over weeks is the real progress signal |
| **Solved unaided?** | ✅ / hint / solution | Honesty column. "Solution" means it's due again soon |
| **One-line insight** | text | ⭐ The single highest-value column (see below) |
| **Next review** | date | Today + 3d / +1w / +1m depending on how it went |

### 🧠 Why the "one-line insight" column is the highest-value habit

A problem you have solved is worth almost nothing. A **pattern** you have
extracted is worth dozens of future problems. The insight column is where that
extraction happens.

Forcing yourself to compress a whole problem into **one sentence** does three
things at once:

- It performs **elaboration** — you re-encode the solution in your own words,
  linked to a concept you already own. That link is what makes it retrievable
  later under stress.
- It converts a *specific* problem into a *transferable* trigger. "Two Sum →
  a hash map turns an O(n²) search-for-a-complement into O(n)" is a rule you can
  fire on a hundred other problems. "I solved Two Sum" is not.
- Your log becomes a **personal pattern dictionary**. Re-reading fifty
  one-liners the night before a loop is the highest-density revision that exists
  — far better than re-reading fifty solutions.

Good one-liners are causal and reusable:

> - *"Sorted + find-a-pair → two pointers converging; the sortedness is the
>   invariant that lets me discard a whole side."*
> - *"'Longest/at-most-K substring' → variable sliding window; shrink from the
>   left only when the window becomes invalid."*
> - *"Detect cycle in a list → fast/slow pointers; they must meet inside a
>   cycle because the gap closes by one each step."*
> - *"Number of islands → each unvisited land cell is one flood-fill; the visited
>   set stops double-counting."*

Bad one-liners just restate the problem (*"used a stack to match brackets"*) —
rewrite until it names the *reusable* idea, not the specific task.

### Ready-to-copy Markdown template

Keep attempt metadata and the learning note in separate narrow tables, joined
by problem and date. The spreadsheet version below keeps them in one record.

```markdown
### Solve Log

| Problem / date | Pattern | Time / help | Next review |
|----------------|---------|-------------|-------------|
| 1. [Two Sum](https://leetcode.com/problems/two-sum/) / 2026-09-01 | hashing | 8m / ✅ | 2026-09-04 |
| 15. 3Sum / 2026-09-01 | two-ptr | 35m / hint | 2026-09-04 |
| 76. Min Window Substring / 2026-09-01 | sliding-win | 50m / solution | 2026-09-04 |

| Problem / date | One-line insight |
|----------------|------------------|
| 1. Two Sum / 2026-09-01 | Store earlier values; a complement lookup replaces the inner search |
| 15. 3Sum / 2026-09-01 | Sort, fix one, converge the rest; skip duplicates to avoid repeated triples |
| 76. Min Window Substring / 2026-09-01 | Expand to cover `need`, then shrink while valid to find the shortest cover |
```

### Spreadsheet / CSV schema

For a Google Sheet or Excel, use these headers so you can sort by `next_review`
and filter by `pattern`. Make `unaided` a data-validation dropdown
(`solved / hint / solution`) and colour-code it.

```csv
problem,lc_number,date,pattern,minutes,unaided,insight,next_review
Two Sum,1,2026-09-01,hashing,8,solved,"Hash map stores complement -> O(n)",2026-09-04
3Sum,15,2026-09-01,two-pointer,35,hint,"Sort + fix one + two-pointer rest; skip dups",2026-09-04
Min Window Substring,76,2026-09-01,sliding-window,50,solution,"Grow to satisfy need, shrink while valid",2026-09-04
```

A date filter gives you a daily review queue: keep rows whose `next_review` is
at or before today, then sort ascending by that column. That queue *is* your
spaced-repetition schedule — you never have to think about what to revise.

### Worked solve-log example 1 — complement lookup

**Paraphrased statement.** Given an integer array and a target, return two
different indices whose values add to the target; assume one valid pair exists.

**Sample / expected output.** `[2,7,11,15]`, target `9` → `[0,1]` (index order
may vary if the platform permits it).

| Decode field | Entry |
|---|---|
| Given / asked | Array + target; return indices, not values |
| Constraints / guarantees | One answer; `n` is large enough that quadratic work is undesirable |
| Extracted signals | For each `x`, need to know whether `target-x` appeared |
| Legal tools | Hash map from value to earlier index; lookup is expected `O(1)` |
| Target complexity | `O(n)` time, `O(n)` space |
| Next diagnostic move | Trace duplicates, such as `[3,3]`, to confirm lookup happens before insertion |

**Brute force.** Try every pair: `O(n²)` time, `O(1)` space.

**Competing algorithms.** Sorting plus two pointers is `O(n log n)` and loses
original indices unless pairs `(value,index)` are retained. The map is the
cleanest one-pass method; the sort method saves hash-table worst-case concerns
but is slower asymptotically.

**Correctness idea.** Before index `i` is inserted, the map contains exactly the
values at earlier indices. If `target-nums[i]` is present, those two distinct
indices form a valid answer. When the scan reaches the valid pair's later
index, its earlier value is already in the map, so the algorithm finds it.

**State/code walkthrough.** `i` is the current index; `j` is the earlier index
returned by the lookup, or `null` if absent. `nums.indices` visits valid indices.
Keys and subtraction use `Long` so extreme `Int` values cannot wrap into a false
match. The `j != null` check makes `j` safe to return as an `Int`.

```kotlin
fun twoSum(nums: IntArray, target: Int): IntArray {
    val indexByValue = HashMap<Long, Int>()
    for (i in nums.indices) {
        val j = indexByValue[target.toLong() - nums[i]]
        if (j != null) return intArrayOf(j, i)
        indexByValue[nums[i].toLong()] = i
    }
    error("Input guarantee violated: no pair")
}
```

**Dry run** on `nums = [2,7,11,15]`, `target = 9`:

| `i`, `nums[i]` | Needed | `indexByValue` before | `j` / action |
|---|---:|---|---|
| `0`, `2` | `7` | `{}` | `null`; store `2→0` |
| `1`, `7` | `2` | `{2→0}` | `0`; return `[0,1]` ✓ |

**⏱️ Complexity.** Expected `O(n)` time: one expected-constant-time lookup and
insertion per element. `O(n)` space: at most one map entry per distinct value.

> ⚠️ With `[Int.MIN_VALUE,-1,Int.MAX_VALUE,0]` and target `Int.MAX_VALUE`,
> `Int` subtraction would falsely match indices `[0,1]`. Widening before
> subtraction correctly reaches `[2,3]`.

**Completed log row.**

| Problem | Pattern | Time / help | Next review |
|---|---|---|---|
| Two Sum | hashing | 11m / hint | +3 days |

**One-line insight:** cache earlier values so “find my complement” replaces the
inner loop. **Mistake / clue missed:** initially returned values, not indices.

### Worked solve-log example 2 — dependency ordering

**Paraphrased statement.** Given a course count and directed prerequisite pairs,
decide whether every course can be completed.

**Sample / expected output.** `2`, prerequisites `[[1,0]]` → `true`;
`2`, `[[1,0],[0,1]]` → `false`.

| Decode field | Entry |
|---|---|
| Given / asked | Directed dependencies; return feasibility, not necessarily an order |
| Constraints / guarantees | Course IDs are bounded; if duplicate prerequisites are allowed, keep adjacency and indegree counts consistent |
| Extracted signals | “Prerequisite” gives a directed graph; impossible exactly when a directed cycle exists |
| Legal tools | Kahn's prerequisite-removal algorithm or depth-first search (DFS) colours; disjoint set union (DSU, also called union-find) tracks undirected connectivity, so cannot detect directed cycles |
| Target complexity | `O(V+E)` time and space |
| Next diagnostic move | Draw the 2-node cycle and verify the chosen state detects it |

- **Brute force:** Enumerate course orders and check every prerequisite:
  factorial time.
- **Competing algorithms:** Kahn's algorithm repeatedly removes a course with no
  remaining prerequisites, making the “no available course” failure visible.
  DFS with three colours detects a return to an unfinished course. Both take
  `O(V+E)` for `V` courses and `E` prerequisite edges, but recursion depth can be
  awkward on the Java Virtual Machine (JVM). See [why union-find is different](14-graphs-advanced.md#union-find-operationally):
  it merges groups without preserving edge direction.
- **Correctness idea:** Every emitted node has indegree zero, so all its
  prerequisites were already emitted. Removing it preserves this property. A DAG
  always has an indegree-zero node; therefore, emitting fewer than `V` nodes means
  the un-emitted subgraph contains a directed cycle.
- **State walkthrough:** For `[[1,0],[0,1]]`: indegrees become `[1,1]`; the initial
  queue is empty; processed count stays `0`, which is less than `2`; return
  `false`. For `[[1,0]]`, queue starts `[0]`, removing `0` drops `indegree[1]` to
  zero, then `1` is processed; count `2` means `true`.

**Completed log row.**

| Problem | Pattern | Time / help | Next review |
|---|---|---|---|
| Course Schedule | topo / cycle | 31m / solution | +3 days |

**One-line insight:** a dependency schedule exists exactly when Kahn can remove
every node; leftovers contain a cycle, possibly with courses blocked by it.
**Mistake / clue missed:** “connected” tempted me towards DSU despite directed
edges.

> 💡 **Audit your log monthly.** Group by `pattern` and count the `solution`
> rows. The pattern with the most "I needed the solution" entries is your
> highest-leverage weak spot — spend next week there, not on the topic you
> already enjoy.

> 📖 **Go deeper:** [Complement lookup](05-hashing.md#seen-set-index-map-complement-lookup) ·
> [Topological sort](13-graphs-fundamentals.md#topological-sort)

---

## 3. Three concrete plans

Pick the plan that matches your **starting point and runway**, not your
ambition. Each week names the **chapters of this guide to read** and the
**problem categories to drill**. Milestone checks are the honest gate: if you
fail the check, repeat the week — do not advance on a schedule you haven't
earned.

```mermaid
flowchart LR
    A["Where are you?"] --> B{"Runway?"}
    B -->|"~1 month, already strong"| C["4-week sprint"]
    B -->|"~3 months, rusty"| D["12-week core plan<br/>(recommended default)"]
    B -->|"~6 months, switching in<br/>or targeting Google-depth"| E["6-month deep plan"]
    C --> F["Timed mocks + weak-area patching"]
    D --> F
    E --> F
```

### Plan A — the 4-week sprint (already strong, interview in a month)

**Premise:** you have solved DSA before, you know your language cold, you just
need to reload patterns and rebuild speed. ~2–3 hours/day.

| Week | Read (chapters) | Drill (categories) | Target problems | Milestone check |
|------|-----------------|--------------------|-----------------|-----------------|
| 1 | [04](04-arrays-and-strings.md), [05](05-hashing.md), [06](06-two-pointers-and-sliding-window.md), [07](07-binary-search.md) | Arrays, hashing, two-pointers, sliding window, binary search | ~35 (⭐ core) | Solve a random unseen easy in <15 min, medium in <30 |
| 2 | [09](09-stacks-and-queues.md), [10](10-linked-lists.md), [11](11-trees-and-bst.md), [12](12-heaps-and-priority-queues.md) | Stacks, linked lists, trees (breadth-first search (BFS) / DFS), heaps | ~35 | Code a clean level-order + a recursive tree DP without hints |
| 3 | [13](13-graphs-fundamentals.md), [15](15-recursion-and-backtracking.md), [16](16-greedy.md), [17](17-dynamic-programming.md) | Graph traversal, backtracking, greedy, 1-D DP | ~35 | Recognise BFS-vs-DFS-vs-DP on sight; state complexity instantly |
| 4 | [21](21-pattern-recognition.md), [23](23-mock-interview-playbook.md) | **Full timed mocks**, interleaved; patch weak areas from your log | ~20 + 4 mocks | Pass 3 of 4 mock mediums unaided in 25 min with clean code |

If you fail the week-4 check, you were not actually "already strong" — drop to
the relevant weeks of Plan B.

### Plan B — the 12-week core plan (the recommended default)

**Premise:** rusty but experienced; from "I forgot most of this" to
interview-ready. ~1.5–2 hours/day, 5–6 days/week. This is the plan most readers
should pick.

| Week | Read | Drill | Target | Milestone check |
|------|------|-------|--------|-----------------|
| 1 | [00](00-how-to-use-this-guide.md), [01](01-interview-landscape.md), [02](02-problem-solving-framework.md), [03](03-complexity-analysis.md) | Complexity analysis on everything you already know | ~10 | State time+space for any snippet without hesitating |
| 2 | [04](04-arrays-and-strings.md), [05](05-hashing.md) | Arrays, prefix sums, hashing, frequency maps | ~14 | Two Sum / Group Anagrams / Product-Except-Self unaided |
| 3 | [06](06-two-pointers-and-sliding-window.md) | Two pointers + fixed & variable sliding window | ~12 | Explain when a window shrinks vs grows, unprompted |
| 4 | [07](07-binary-search.md), [08](08-sorting-and-intervals.md) | Binary search (incl. on the answer), sorting, intervals | ~14 | Write bug-free binary search incl. `lo + (hi-lo)/2`, first try |
| 5 | [09](09-stacks-and-queues.md), [10](10-linked-lists.md) | Monotonic stack, dummy-node list surgery | ~14 | Reverse-in-k-group + Daily Temperatures unaided |
| 6 | [11](11-trees-and-bst.md) | Tree BFS/DFS, binary search tree (BST) ordering, recursion-returns-info | ~14 | Validate BST + Level Order + lowest common ancestor (LCA) without a peek |
| 7 | [12](12-heaps-and-priority-queues.md), [20](20-advanced-data-structures.md) | Heaps, top-K, tries, union-find | ~12 | Kth-Largest + Implement-Trie unaided; explain heapify O(n) |
| 8 | [13](13-graphs-fundamentals.md) | Grid BFS/DFS, adjacency lists, topological sort | ~14 | Number of Islands + Course Schedule cold |
| 9 | [15](15-recursion-and-backtracking.md) | Subsets/permutations/combinations template | ~12 | Derive the backtracking skeleton from scratch |
| 10 | [16](16-greedy.md), [17](17-dynamic-programming.md) (start) | Greedy + exchange argument; 1-D DP | ~14 | Coin Change + House Robber; explain the recurrence out loud |
| 11 | [17](17-dynamic-programming.md) (finish), [18](18-bit-manipulation.md), [19](19-math-and-number-theory.md) | 2-D DP, grid DP, longest common subsequence (LCS) / edit distance, bit tricks | ~14 | Edit Distance + Unique Paths; define state & transition first |
| 12 | [21](21-pattern-recognition.md), [23](23-mock-interview-playbook.md) | **Interleaved timed mocks**; re-solve every `solution`-tagged log row | ~10 + 5 mocks | Random unseen medium in 25 min, clean, unaided, 4 times in 5 |

**Milestone gate at week 8:** if you cannot yet do a graph traversal medium
unaided, you are behind — repeat weeks 6–8 before touching DP. DP built on shaky
recursion collapses.

### Plan C — the 6-month deep plan (career switcher / Google-level depth)

**Premise:** switching into software, or targeting the algorithmic depth of a
Google/hard-Meta loop. ~2 hours/day sustainable over 24 weeks. Built as **three
2-month phases**.

The advanced graph phase distinguishes a
[minimum spanning tree (MST)](14-graphs-advanced.md#mst--the-cut-and-cycle-properties)
— cheapest total connection — from a
[strongly connected component (SCC)](14-graphs-advanced.md#strongly-connected-components)
— a maximal directed group in which every vertex can reach every other.

| Phase | Weeks | Read | Drill focus | Milestone at phase end |
|-------|-------|------|-------------|------------------------|
| **1 · Foundations** | 1–8 | [00](00-how-to-use-this-guide.md)–[10](10-linked-lists.md) | Complexity, arrays, hashing, two-pointers, sliding window, binary search, sorting, stacks, linked lists — **breadth first, all easies + core mediums** | Solve any easy in <12 min; 70% of mediums in these topics unaided |
| **2 · Core algorithms** | 9–16 | [11](11-trees-and-bst.md)–[19](19-math-and-number-theory.md) | Trees, heaps, graphs (both chapters), backtracking, greedy, **DP in real depth**, bits, maths | Solve an unseen graph *or* DP medium cold; explain correctness |
| **3 · Depth & polish** | 17–24 | [14](14-graphs-advanced.md), [20](20-advanced-data-structures.md), [21](21-pattern-recognition.md), [23](23-mock-interview-playbook.md), [24](24-competitive-programming.md) | Hards, advanced graphs (Dijkstra shortest paths / MST / SCC), segment trees, **timed mocks 3×/week**, optional competitive programming (CP) contests for speed | 1 hard/day at 50% unaided; strong-hire behaviour in mocks |

The extra runway of Plan C buys two things Plan B cannot: **hard problems**
(which need a solid medium base first, or they just demoralise you) and
**contest practice** for raw implementation speed (see
[24 · Competitive Programming](24-competitive-programming.md)).

A career switcher should also budget **system-design and behavioural** prep in
phase 3 — this guide covers coding; see
[23 · The Interview Playbook](23-mock-interview-playbook.md)
for the behavioural side.

> ⚠️ **All three plans share one rule: never advance past a failed milestone.**
> The calendar is a guide, the milestone is the gate. A "week" that takes ten
> days because you actually hit the check is a week well spent; a week you
> "finished" on time but failed the check is a debt you pay later with interest.

> 📖 **Go deeper:** [Pattern selection](21-pattern-recognition.md) ·
> [Mock-interview rubric](23-mock-interview-playbook.md#7-the-rubrics)

---

## 4. The problem lists explained

**“Blind 75”-style lists** are curated selections of representative interview
problems, not rankings or readiness scores. The lists below cover overlapping
patterns at different depths; choose one rather than counting overlapping
problems as separate learning.

| List / source | Size | What it is | Coverage | Best for |
|---|---|---|---|---|
| **[Blind 75](https://neetcode.io/practice)** (mirror) | 75 | Original minimum set from teamblind.com, widely attributed to a Meta engineer | 12–14 core patterns, often one representative each | A strong dev doing a fast reload |
| **[Grind 75](https://www.techinterviewhandbook.org/grind75/)** | 75–169 | Successor by the Tech Interview Handbook author; customisable weeks/hours/topics | Same patterns, better ordering, tunable depth | A paced schedule built for you |
| **[NeetCode 150](https://neetcode.io/practice)** | 150 | Blind 75 expanded by pattern, each with a video | More tries, intervals, bits and DP | Default study spine with explanations |
| **[NeetCode 250](https://neetcode.io/practice)** | 250 | NeetCode 150 plus more variants | Broader coverage, including rarer variants | After 150, or targeted company depth |
| **[LeetCode Top Interview 150](https://leetcode.com/studyplan/top-interview-150/)** | 150 | LeetCode's own official study plan | Broad; more implementation/simulation | Native user interface and editorials |
| **Company-tagged lists** (LeetCode Premium) | varies | Per-company frequency lists, with time filters such as the last 6 months | What that company trended on recently | Final 1–2 weeks before a specific loop |

### The honest recommendation — a path, not a pile

```mermaid
flowchart TD
    A["Start"] --> B["NeetCode 150<br/>grouped by pattern<br/>(your spine)"]
    B --> C{"Weak spot in<br/>your solve log?"}
    C -->|Yes| D["Drill that pattern's<br/>extras from NeetCode 250"]
    C -->|No| E{"&lt; 2 weeks to a<br/>named company loop?"}
    D --> E
    E -->|Yes| F["That company's<br/>tagged list (Premium)"]
    E -->|No| G["Interleaved timed mocks<br/>on the core set"]
    F --> H["Interview"]
    G --> H
```

- **If you have one clear default, pick NeetCode 150** and work it *by pattern*,
  in order. It is grouped exactly the way this guide's chapters are, so read the
  chapter, then drill that pattern's problems. That alignment is deliberate.
- **If you want a schedule handed to you**, use Grind 75 — set your weeks and
  hours and it paces the same material.
- **If you are short on time and already strong**, Blind 75 is the tightest cut.
- **Add company-tagged lists only in the final stretch**, when you know where you
  are interviewing. They tell you what a company trended on *recently* — useful
  for last-mile calibration, useless as a foundation.

> ⚠️ **Do not chase all the lists.** They overlap heavily. Finishing NeetCode 150
> *properly* (every problem closed and re-implemented, logged, re-solved) beats
> half-finishing three lists. **One list, done deeply, then mocks.**

> 📎 **On reproducing the lists:** the curated sets are their authors' work —
> use the official links above rather than copies, both to respect the source and
> because the maintained versions get corrected and updated. The core set in
> §5 below is *organised by pattern with reasons*, drawn from the widely-used
> canon, so you can drill without a copy in front of you.

> 📖 **Go deeper:** [Master problem index](28-resources-and-links.md#8-master-problem-index) ·
> [NeetCode practice](https://neetcode.io/practice) ·
> [Grind 75](https://www.techinterviewhandbook.org/grind75/)

---

## 5. The ~150-problem core set

This is a **pattern-organised** working set drawn from the widely-used canon
(the Blind/NeetCode overlap plus a few high-value additions). Each group links
to the chapter that teaches the pattern. Columns tell you *why each problem earns
its place* — you are not collecting problems, you are collecting the distinct
idea each one teaches.

**⭐ marks 70 must-dos among the 147 rows below.** If you can only do a subset, do the
stars: they cover the highest-frequency shapes in real loops. Every row links to
its LeetCode statement; 🔒 marks a LeetCode Premium problem. The
[Problem Index](#-problem-index) at the end lists all of them by number with an
AlgoMonster walkthrough beside each.

### Learner contract for every list entry

The tables below are an index, **not a substitute for the maintained problem
statement**. The workflow here asks you to derive your own contract before
looking at an approach; it does not reveal the answers. Use the original
statement for constraints rather than inferring them from a title.

For **every** selected row:

1. **Retrieve the maintained statement.** Follow the row's link. Premium-only
   problems (🔒) may require an account; if unavailable, choose another row
   teaching the same pattern rather than using an unreliable copied prompt.
2. **Read all tabs that define the contract.** Capture the input/output,
   constraints, examples, return-order rules, mutation permissions, and whether
   the answer is guaranteed to exist. Do not open hints/editorial yet.
3. **Record an expected answer before solving.** In your notes, paraphrase one
   sample and manually derive its expected output. Add one edge case of your own.
   If you cannot predict the sample, you do not understand the question yet.
4. **Fill the decoding card.** Record given/asked, constraints/guarantees,
   extracted signals, legal tools, target complexity, and next diagnostic move.
5. **Attempt, then log the clue level honestly.** Use `unaided`, `hint`, or
   `solution`; record the *smallest clue* that unblocked you, such as “all values
   are positive, so window shrinkage is monotone.”
6. **Finish the worked audit.** Preserve your brute force, at least two serious
   candidates with trade-offs, a correctness invariant/argument, and a
   step-by-step trace of the final state or code on the sample.
7. **Schedule the review.** Failed or solution-assisted attempts return in
   3 days; successful recall moves to 1 week, then 1 month.

**Minimum per-problem note:**

```text
Statement source:
My paraphrase:
Sample -> expected output:
Constraints/guarantees:
Signals:
Brute force:
Candidates/trade-offs:
Chosen tool + legality:
Target complexity:
Correctness idea:
State/code trace:
Clue used (none / exact hint):
Next review:
```

> ⚠️ A title such as “Best Time to Buy and Sell Stock” is not enough context to
> solve safely. The live statement tells you whether multiple transactions,
> fees, cooldowns, short selling, or one transaction are legal—differences that
> change the algorithm completely.

### Named methods in the list are pointers, not lessons

This chapter is a **study index**. It may use a short algorithm name in a row,
but beginners should translate the name before attempting the problem and use
the linked teaching chapter for the full invariant and template.

| List label | Plain-language translation | Read before solving |
|---|---|---|
| **Floyd / fast-slow** | Follow a deterministic `next` relation with pointers moving at different speeds to detect a cycle | [10 · Linked Lists](10-linked-lists.md#-fast--slow-pointers) |
| **Quickselect** | Partition an in-memory array until one requested rank is in its final position; expected linear time, quadratic worst case | [08 · Sorting](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| **Kahn / topological sort** | Repeatedly remove directed vertices with no remaining prerequisites; leftovers contain a cycle and possibly vertices blocked by it | [13 · Graphs](13-graphs-fundamentals.md#topological-sort) |
| **Prim / Kruskal** | Grow a minimum spanning tree by the cheapest safe connection; this minimises total tree cost, not source-to-node distances | [14 · Advanced Graphs](14-graphs-advanced.md#mst--the-cut-and-cycle-properties) |
| **Dijkstra** | Repeatedly finalise the cheapest reachable frontier; legal only when edge weights are non-negative | [14 · Advanced Graphs](14-graphs-advanced.md#dijkstras-algorithm) |
| **Bellman–Ford** | Relax every edge repeatedly so negative edges are handled and a reachable negative cycle can be detected | [14 · Advanced Graphs](14-graphs-advanced.md#bellmanford) |
| **Hierholzer** | Walk unused edges and splice completed cycles to build a route that uses every edge exactly once | [14 · Advanced Graphs](14-graphs-advanced.md#eulerian-paths-and-circuits) |
| **Kadane** | Keep the best contiguous sum ending at the current index and restart when carrying the old prefix is worse | [04 · Arrays](04-arrays-and-strings.md#kadanes-algorithm) |

> 💡 Your solve log should say more than “used Dijkstra.” Write the legal-use
> sentence: “All weights are non-negative, so once the minimum-distance frontier
> is removed from the heap, no later path can improve it.”

### Arrays & Hashing → [04](04-arrays-and-strings.md), [05](05-hashing.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 1. [Two Sum](https://leetcode.com/problems/two-sum/) ⭐ | Easy | hash complement | Teaches: storing earlier values replaces the inner search with one complement lookup |
| 217. [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | Easy | hash set | Set membership gives an expected O(1) check for a value seen earlier |
| 242. [Valid Anagram](https://leetcode.com/problems/valid-anagram/) ⭐ | Easy | frequency count | Teaches: equal character counts ignore order while preserving multiplicity |
| 49. [Group Anagrams](https://leetcode.com/problems/group-anagrams/) ⭐ | Medium | hash by signature | Teaches: sorting letters or counting them gives anagrams the same grouping key |
| 347. [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | Medium | bucket / heap | Teaches: group equal frequencies into buckets and read highest counts first instead of sorting every item |
| 238. [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) ⭐ | Medium | prefix/suffix | Teaches: multiply the products before and after each position; two passes exclude the current item without division |
| 271. [Encode and Decode Strings](https://leetcode.com/problems/encode-and-decode-strings/) 🔒 | Medium | length-prefix | Teaches: storing each string's length makes its boundary unambiguous |
| 128. [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) ⭐ | Medium | hash set | Teaches: start only where no predecessor exists, so each run is walked once; expected O(n) without sorting |

### Two Pointers → [06](06-two-pointers-and-sliding-window.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 125. [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) ⭐ | Easy | converging pointers | Teaches: compare matching ends, then narrow to the unchecked middle |
| 167. [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | Medium | converging on sorted | Teaches: a sum too small moves the left pointer; too large moves the right |
| 15. [3Sum](https://leetcode.com/problems/3sum/) ⭐ | Medium | sort + two-ptr | Teaches: fixing one value leaves a sorted pair search; skipping equal choices avoids repeated triples |
| 11. [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) ⭐ | Medium | greedy two-ptr | Teaches: keeping the shorter wall while reducing width cannot improve the area |
| 42. [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) ⭐ | Hard | two-ptr / stack | Teaches: water above a bar reaches the lower of its two enclosing maxima, minus the bar's height |

### Sliding Window → [06](06-two-pointers-and-sliding-window.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 121. [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) ⭐ | Easy | running min | Teaches: compare each sale price with the cheapest earlier purchase |
| 3. [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) ⭐ | Medium | variable window | Teaches: shrink past a repeated character to restore a duplicate-free window |
| 424. [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | Medium | window + count | Teaches: window length minus its most frequent count is the number of replacements needed |
| 567. [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | Medium | fixed window | Teaches: a permutation has the same length and character counts, so compare counts in a fixed-size window |
| 76. [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) ⭐ | Hard | variable window | Teaches: expand until counts cover the target, then shrink while coverage survives |
| 239. [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | Hard | monotonic deque | Teaches: discard older, smaller candidates; each index enters and leaves once |

Here **amortised** means averaged over a whole sequence of operations, not over
random inputs: one expensive deque update is paid for by earlier insertions.

> 📖 **Go deeper:** [Hashing](05-hashing.md) ·
> [Two pointers and windows](06-two-pointers-and-sliding-window.md) ·
> [Monotonic deques](09-stacks-and-queues.md)

### Stacks → [09](09-stacks-and-queues.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 20. [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) ⭐ | Easy | stack matching | Teaches: each closer must match the most recent unmatched opener |
| 155. [Min Stack](https://leetcode.com/problems/min-stack/) | Medium | stack + auxiliary state | Teaches: save the minimum with each depth so popping also restores the old minimum |
| 150. [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | Medium | evaluation stack | Teaches: an operator combines the two latest operands; pop the right operand first |
| 22. [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | Medium | backtracking | Teaches: reject a prefix as soon as it closes more brackets than it opens |
| 739. [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) ⭐ | Medium | monotonic stack | Teaches: a warmer day resolves the waiting cooler days popped from the stack |
| 853. [Car Fleet](https://leetcode.com/problems/car-fleet/) | Medium | monotonic + sort | Teaches: position order lets you process fleet merges from the front rather than handling cars in arbitrary order |
| 84. [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) ⭐ | Hard | monotonic stack | Teaches: a shorter bar closes a taller bar's possible rectangle, fixing its width |

### Binary Search → [07](07-binary-search.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 704. [Binary Search](https://leetcode.com/problems/binary-search/) ⭐ | Easy | classic | Teaches: maintain a range containing the answer, use an overflow-safe midpoint, and discard a proven-wrong half |
| 74. [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | Medium | flattened binary search (BS) | Index maths turns a matrix into a sorted array |
| 875. [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) ⭐ | Medium | BS on answer | Teaches: faster feasible speeds stay feasible, so search for the first passing speed |
| 153. [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) ⭐ | Medium | BS on rotation | Half is always sorted — the pivot invariant |
| 33. [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) ⭐ | Medium | BS on rotation | Teaches: use the sorted half's endpoints to decide whether it can contain the target |
| 981. [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | Medium | BS on time | Teaches: keep versions in time order so binary search replaces scanning the stored history |
| 4. [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | Hard | partition BS | Teaches: balance the two partitions and require every left-side value to precede every right-side value |

### Linked Lists → [10](10-linked-lists.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 206. [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) ⭐ | Easy | pointer reversal | Teaches: save the next node before reversing a link so the unprocessed tail is not lost |
| 21. [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) ⭐ | Easy | dummy node | Teaches: a dummy head makes appending the first node work like every later append |
| 141. [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) ⭐ | Easy | fast/slow | Teaches: inside a cycle, the faster pointer gains one position per step until they meet |
| 143. [Reorder List](https://leetcode.com/problems/reorder-list/) | Medium | find mid + reverse | Teaches: find the middle, reverse the second half, then weave the halves together |
| 19. [Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/) | Medium | two-ptr gap | Teaches: a fixed gap turns the leading pointer reaching the end into a from-end position for the follower |
| 138. [Copy List With Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | Medium | hash / interleave | Teaches: map original nodes to copies so cross-references point to copies, not originals |
| 2. [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | Medium | carry sim | Digit arithmetic with a carry |
| 287. [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | Medium | Floyd on array | Teaches: under the statement's value-range guarantee, values act as next indices and expose a cycle |
| 146. [Least recently used (LRU) Cache](https://leetcode.com/problems/lru-cache/) ⭐ | Medium | hash + doubly linked list | Teaches: map keys to nodes for lookup; list order identifies the least recently accessed entry to evict |
| 23. [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) ⭐ | Hard | heap / divide | Teaches: select among current heads with a heap, or repeatedly merge pairs of lists |
| 25. [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | Hard | reverse in blocks | Teaches: reconnect reversed blocks while preserving the untouched remainder |

> 📖 **Go deeper:** [Stack invariants](09-stacks-and-queues.md) ·
> [Binary-search boundaries](07-binary-search.md) ·
> [LRU cache design](10-linked-lists.md#-lru-cache--doubly-linked-list--hashmap)

### Trees & BST → [11](11-trees-and-bst.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 226. [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) ⭐ | Easy | recursion | Teaches: swap children at each node; recursive calls handle the same task below |
| 104. [Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) ⭐ | Easy | DFS depth | Teaches: an empty tree has depth zero; a node adds one to its deeper child's depth |
| 543. [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | Easy | DFS returns info | Teaches: return one branch's height while combining both branches for the best diameter |
| 110. [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | Easy | DFS + early exit | Teaches: return height and balance information together instead of recomputing subtree heights |
| 100. [Same Tree](https://leetcode.com/problems/same-tree/) | Easy | parallel DFS | Teaches: compare both node values and corresponding child shapes, including missing children |
| 572. [Subtree of Another Tree](https://leetcode.com/problems/subtree-of-another-tree/) | Easy | DFS + match | Teaches: visit candidate roots and reuse whole-tree comparison at each |
| 235. [Lowest Common Ancestor of a Binary Search Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) | Medium | BST walk | Teaches: descend while both targets lie on one side; their split identifies the ancestor |
| 102. [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) ⭐ | Medium | BFS by level | Teaches: process the current queue size before visiting the next level |
| 199. [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | Medium | BFS last-in-level | BFS variant — the level's last node |
| 1448. [Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | Medium | DFS + carry max | Teaches: carry the path's maximum down so each node can be checked against its ancestors |
| 98. [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) ⭐ | Medium | DFS + bounds | Teaches: inherited bounds enforce every ancestor's ordering, not just the parent's |
| 230. [Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) | Medium | inorder | Inorder of a BST is sorted |
| 105. [Construct Binary Tree from Preorder and Inorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-preorder-and-inorder-traversal/) ⭐ | Medium | recursion + index | Teaches: preorder selects the root; its inorder position splits the subtrees |
| 124. [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) ⭐ | Hard | DFS returns/updates | Teaches: return one extendable branch but consider both positive branches for a complete path |
| 297. [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) ⭐ | Hard | DFS/BFS encode | Teaches: record missing children as well as values so decoding recovers the same shape |

### Tries → [20](20-advanced-data-structures.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 208. [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) ⭐ | Medium | trie build | Teaches: shared character paths reuse prefixes; an end marker distinguishes a word from a prefix |
| 211. [Design Add and Search Words Data Structure](https://leetcode.com/problems/design-add-and-search-words-data-structure/) (`.` wildcard) | Medium | trie + DFS | Wildcard search branches the trie walk |
| 212. [Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ | Hard | trie + grid DFS | Teaches: stop a grid search when its prefix is absent from the trie |

### Heaps & Priority Queues → [12](12-heaps-and-priority-queues.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 703. [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | Easy | size-K min-heap | Teaches: among the largest K values seen, the smallest is the Kth largest |
| 1046. [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | Easy | max-heap simulation | Teaches: repeated maximum extraction handles changing values without re-sorting the whole collection |
| 973. [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | size-K heap | Top-K by a computed key |
| 215. [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) ⭐ | Medium | heap / quickselect | Teaches: keep K candidates with a heap, or partition away ranks that cannot contain the answer |
| 621. [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | Medium | greedy + heap | Teaches: frequent tasks create the spacing bottleneck; schedule available high-count tasks while respecting cooldowns |
| 355. [Design Twitter](https://leetcode.com/problems/design-twitter/) | Medium | heap merge | Teaches: merge per-user timelines by repeatedly selecting the newest available entry |
| 295. [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) ⭐ | Hard | two heaps | Teaches: balance lower and upper halves so their heap roots expose the middle values |

> 📖 **Go deeper:** [Tree recursion](11-trees-and-bst.md) ·
> [Tries](20-advanced-data-structures.md) ·
> [Heap selection and merging](12-heaps-and-priority-queues.md)

### Backtracking → [15](15-recursion-and-backtracking.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 78. [Subsets](https://leetcode.com/problems/subsets/) ⭐ | Medium | include/exclude | Teaches: each element creates two branches, selected or skipped |
| 39. [Combination Sum](https://leetcode.com/problems/combination-sum/) ⭐ | Medium | reuse-allowed | Teaches: retaining the current choice index allows reuse without reordering the same combination |
| 46. [Permutations](https://leetcode.com/problems/permutations/) ⭐ | Medium | used-set | Teaches: choose any unused item at each position; undo its mark to explore other orderings |
| 90. [Subsets II](https://leetcode.com/problems/subsets-ii/) | Medium | deduplication | Teaches: after sorting, skip equal sibling choices to avoid generating the same subset |
| 40. [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | Medium | deduplication + no reuse | Teaches: advance past a used item and skip equal sibling choices |
| 79. [Word Search](https://leetcode.com/problems/word-search/) ⭐ | Medium | grid backtracking | Teaches: mark cells on the current path, then undo marks so other paths can use them |
| 131. [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | Medium | partition + check | Teaches: choose only cuts whose preceding piece is a palindrome, then solve the remaining suffix |
| 17. [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) ⭐ | Medium | choice-set product | Teaches: choose one letter per digit; each next digit extends every partial string |
| 51. [N-Queens](https://leetcode.com/problems/n-queens/) | Hard | constraint backtracking | Teaches: occupied columns and diagonals reject unsafe placements before deeper search |

### Graphs → [13](13-graphs-fundamentals.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 200. [Number of Islands](https://leetcode.com/problems/number-of-islands/) ⭐ | Medium | grid flood-fill | Teaches: mark all connected land from each new start so an island is counted once |
| 133. [Clone Graph](https://leetcode.com/problems/clone-graph/) ⭐ | Medium | DFS/BFS + map | Teaches: map each original node to one copy to preserve shared neighbours and terminate on cycles |
| 695. [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | Medium | flood-fill + count | Flood-fill returning a size |
| 417. [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) ⭐ | Medium | multi-source reverse | Teaches: reverse the flow from each ocean's border, then intersect the reachable cells |
| 130. [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | Medium | border DFS | Teaches: border-connected regions cannot be enclosed; mark those safe before flipping the rest |
| 994. [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) ⭐ | Medium | multi-source BFS | BFS "time" = wavefront distance |
| 207. [Course Schedule](https://leetcode.com/problems/course-schedule/) ⭐ | Medium | cycle detect / topo | A cycle in the directed prerequisite graph makes ordering impossible |
| 210. [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | Medium | topological sort | Teaches: recording prerequisite-free removals constructs an order rather than only testing feasibility |
| 261. [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 | Medium | union-find / DFS | Tree = connected + `n−1` edges, no cycle |
| 323. [Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) 🔒 | Medium | union-find | Teaches: begin with one component per vertex; merging two different components reduces the count |
| 684. [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | Medium | union-find | Teaches: an edge whose endpoints already share a component closes a cycle |
| 127. [Word Ladder](https://leetcode.com/problems/word-ladder/) ⭐ | Hard | BFS shortest | Implicit graph; BFS = fewest steps |

### Advanced Graphs → [14](14-graphs-advanced.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 1584. [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | Medium | MST (Prim) | Teaches: minimise the total connection cost, not the distance from one source |
| 743. [Network Delay Time](https://leetcode.com/problems/network-delay-time/) ⭐ | Medium | Dijkstra | Teaches: non-negative weights let the cheapest frontier distance become final |
| 787. [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) ⭐ | Medium | bounded Bellman–Ford / layered search | Teaches: track edges used as well as price so a cheaper route does not silently exceed the stop limit |
| 332. [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | Hard | Hierholzer | Teaches: splice walks over unused edges into a route using every edge once |
| 778. [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | Hard | Dijkstra / BS+DFS | Teaches: a path's cost is its highest cell elevation, not the sum of its steps |
| 269. [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) 🔒 ⭐ | Hard | topological sort | Teaches: derive character-order dependencies from word comparisons before ordering the characters |

> 📖 **Go deeper:** [Backtracking and undo](15-recursion-and-backtracking.md) ·
> [Graph traversal](13-graphs-fundamentals.md) ·
> [Weighted-path choices](14-graphs-advanced.md#the-shortest-path-decision-table)

### 1-D Dynamic Programming → [17](17-dynamic-programming.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 70. [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) ⭐ | Easy | Fibonacci-style DP | Teaches: the last move comes from one or two steps below, so add those two counts |
| 746. [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | Easy | DP over steps | Teaches: choose the cheaper predecessor instead of adding path counts |
| 198. [House Robber](https://leetcode.com/problems/house-robber/) ⭐ | Medium | take/skip | Teaches: taking this house excludes its neighbour; skipping preserves the previous best |
| 213. [House Robber II](https://leetcode.com/problems/house-robber-ii/) | Medium | circular DP | Teaches: the first and last cannot both be taken; compare cases excluding each endpoint |
| 5. [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) ⭐ | Medium | expand / DP | Teaches: matching outer characters extend a palindromic middle; compare centre expansion with stored intervals |
| 647. [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | Medium | expand-centre | Teaches: count every successful centre expansion rather than keeping only the longest |
| 91. [Decode Ways](https://leetcode.com/problems/decode-ways/) ⭐ | Medium | constrained DP | Teaches: count a one- or two-digit transition only when that group is a legal code |
| 322. [Coin Change](https://leetcode.com/problems/coin-change/) ⭐ | Medium | unbounded knapsack | Teaches: try each possible last coin and reuse the best answer for the remaining amount |
| 152. [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | Medium | track min+max | Negatives flip — carry both extremes |
| 139. [Word Break](https://leetcode.com/problems/word-break/) ⭐ | Medium | DP over splits | Teaches: a reachable prefix extends only when the next piece is a dictionary word |
| 300. [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) ⭐ | Medium | DP / smallest tails | Teaches: compare O(n²) predecessor DP with O(n log n) search over smallest tails; smaller tails leave more room to extend |
| 416. [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | Medium | 0/1 knapsack | Teaches: seek a subset totalling half the sum while ensuring each item is used at most once |

### 2-D Dynamic Programming → [17](17-dynamic-programming.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 62. [Unique Paths](https://leetcode.com/problems/unique-paths/) ⭐ | Medium | grid DP | Teaches: every path into a cell arrives from above or the left, so add those counts |
| 1143. [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) ⭐ | Medium | 2-D string DP | Teaches: matching characters extend both prefixes; otherwise compare skipping from either sequence |
| 309. [Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) | Medium | state machine DP | Teaches: track holding, selling and resting separately so a sale cannot permit an immediate forbidden buy |
| 518. [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | Medium | count knapsack | Teaches: processing coins outside amounts counts combinations without counting each ordering again |
| 494. [Target Sum](https://leetcode.com/problems/target-sum/) | Medium | subset-sum DP | Teaches: positive and negative groups have a fixed difference, reducing sign choices to a subset-sum count |
| 97. [Interleaving String](https://leetcode.com/problems/interleaving-string/) | Medium | 2-D grid DP | Teaches: track both consumed prefixes; the next target character must come from one source's next character |
| 72. [Edit Distance](https://leetcode.com/problems/edit-distance/) ⭐ | Medium | 2-D string DP | Teaches: insertion, deletion and replacement consume different prefixes; choose the cheapest valid transition |
| 329. [Longest Increasing Path in a Matrix](https://leetcode.com/problems/longest-increasing-path-in-a-matrix/) | Hard | DFS + memoisation | Teaches: strictly increasing moves cannot cycle, so cache the best path starting at each cell |
| 115. [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | Hard | counting DP | Teaches: add ways that skip a source character to ways that use it when it matches |
| 312. [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | Hard | interval DP | Teaches: choosing the last balloon keeps its neighbours fixed and separates the two smaller intervals |
| 10. [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) | Hard | 2-D DP | Teaches: `.` consumes one character; `x*` either uses zero copies or consumes a match while retaining the pattern position |

### Greedy → [16](16-greedy.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 53. [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) ⭐ | Medium | Kadane | Teaches: discard a negative prefix because carrying it would reduce every later extension |
| 55. [Jump Game](https://leetcode.com/problems/jump-game/) ⭐ | Medium | furthest reach | Teaches: reachable positions can extend the frontier; a position beyond it cannot help |
| 45. [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | Medium | BFS-like greedy | Teaches: finish the current reachable range before spending another jump to reach the next range |
| 134. [Gas Station](https://leetcode.com/problems/gas-station/) | Medium | greedy + proof | Teaches: a failed running balance rules out the candidate segment; a non-negative total makes a full circuit possible |
| 846. [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | Medium | greedy + counts | Teaches: the smallest remaining card must start a run because no smaller card is left |
| 1899. [Merge Triplets to Form Target Triplet](https://leetcode.com/problems/merge-triplets-to-form-target-triplet/) | Medium | greedy filter | Teaches: reject triplets exceeding any target coordinate so only compatible candidates are combined |
| 763. [Partition Labels](https://leetcode.com/problems/partition-labels/) ⭐ | Medium | last-occurrence | Teaches: include every seen character's last occurrence so none crosses a partition boundary |
| 678. [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | Medium | range greedy | Teaches: flexible symbols create several possible open counts; retain the feasible minimum and maximum |

> 📖 **Go deeper:** [Defining DP states](17-dynamic-programming.md#how-to-find-the-state) ·
> [DP transitions](17-dynamic-programming.md#the-universal-5-step-recipe) ·
> [Greedy proofs](16-greedy.md)

### Intervals → [08](08-sorting-and-intervals.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 57. [Insert Interval](https://leetcode.com/problems/insert-interval/) ⭐ | Medium | merge scan | Insert then merge in one pass |
| 56. [Merge Intervals](https://leetcode.com/problems/merge-intervals/) ⭐ | Medium | sort + merge | Teaches: sorting by start lets one active interval absorb the next overlapping interval |
| 435. [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | Medium | greedy by end | Teaches: keeping the earliest-ending compatible interval leaves the most room for later ones |
| 252. [Meeting Rooms](https://leetcode.com/problems/meeting-rooms/) 🔒 | Easy | sort + check | Teaches: sorting by start makes conflicting bookings detectable between neighbours |
| 253. [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🔒 ⭐ | Medium | sweep / heap | Teaches: simultaneous meetings need separate rooms; count the peak overlap |
| 1851. [Minimum Interval to Include Each Query](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | Hard | sort + heap | Teaches: process queries in sorted order, add eligible intervals and discard expired heap candidates |

### Bit Manipulation → [18](18-bit-manipulation.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 136. [Single Number](https://leetcode.com/problems/single-number/) ⭐ | Easy | exclusive OR (XOR) cancellation | Teaches: equal values XOR to zero, so paired values cancel and leave the unpaired value |
| 191. [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | Easy | `n and (n - 1)` | Teaches: subtracting one flips the lowest set bit and lower bits; AND with the original clears just that set bit |
| 338. [Counting Bits](https://leetcode.com/problems/counting-bits/) ⭐ | Easy | DP on bits | Teaches: `dp[i] = dp[i ushr 1] + (i and 1)` reuses the count without the last bit, then adds that bit |
| 190. [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | Easy | bit shifting | Teaches: extract bits from one end and append at the other, preserving the fixed bit width |
| 268. [Missing Number](https://leetcode.com/problems/missing-number/) ⭐ | Easy | XOR / sum | Teaches: cancel expected against present values, or subtract their sums, to isolate the missing value in O(1) space |
| 371. [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | Medium | add without + | Teaches: XOR adds without carries; AND followed by a left shift moves carry bits to their next position |
| 7. [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | Medium | overflow check | Teaches: check 32-bit bounds before multiplying and appending a digit; checking after overflow is too late |

### Math & Geometry → [19](19-math-and-number-theory.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 48. [Rotate Image](https://leetcode.com/problems/rotate-image/) ⭐ | Medium | in-place transform | Teaches: transposing swaps row/column roles; reversing each row completes a clockwise rotation |
| 54. [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) ⭐ | Medium | boundary shrink | Teaches: after traversing an outer edge, move that boundary inward to avoid revisiting it |
| 73. [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | Medium | in-place markers | Use row/col 0 as flags — O(1) space |
| 202. [Happy Number](https://leetcode.com/problems/happy-number/) | Easy | cycle detection | Teaches: a repeated value repeats all future steps, so fast/slow pointers can detect a loop |
| 66. [Plus One](https://leetcode.com/problems/plus-one/) | Easy | carry sim | Array-as-number carry |
| 50. [Pow(x, n)](https://leetcode.com/problems/powx-n/) | Medium | fast exponentiation | Teaches: square the base while halving the exponent; an odd exponent needs an extra base factor, giving logarithmically many steps |
| 43. [Multiply Strings](https://leetcode.com/problems/multiply-strings/) | Medium | grade-school mul | Digit-by-digit with carry placement |

> 💡 **Working the set:** go **down a pattern first** (blocking) until you own the
> tool, then switch to **random interleaving across patterns** for the last third
> of your prep. Log every one. Star problems get re-solved on the 3d/1w/1m
> schedule until they are automatic.

> 📖 **Go deeper:** [How to choose the pattern](21-pattern-recognition.md) ·
> [Reusable Kotlin templates](26-templates.md) ·
> [Problem-to-chapter index](28-resources-and-links.md#8-master-problem-index)

---

## 6. Milestones and self-assessment

"Ready" is not a feeling, it is a set of **observable behaviours**. Test
yourself against these honestly — ideally with a friend or a mock, because
self-grading inflates.

### What "ready" looks like

```mermaid
stateDiagram-v2
    [*] --> Recognises
    Recognises --> Solves: can implement it unaided
    Solves --> Explains: can justify correctness
    Explains --> Performs: does all of it, out loud, in 25 min
    Performs --> [*]: interview-ready
    note right of Recognises
      Sees "sorted + pair" and thinks
      "two pointers" within seconds
    end note
    note right of Performs
      Clean code, states complexity
      instantly, tests without prompting
    end note
```

The four levels are a ladder — you cannot skip a rung. Most people who "feel
ready" are stuck at **Solves** (they can do it, silently, given time) and have
never trained **Performs** (do it out loud, fast, clean). The gap between those
two is exactly what mock interviews close.

### The readiness checklist

Tick these honestly. If you cannot tick a box, that is your next week's focus.

- [ ] I can solve a **random unseen medium in ≤ 25 minutes**, unaided, with code
      that would compile.
- [ ] I state **time and space complexity instantly** for my solution and can
      justify each ("this loop is n, the inner set op is O(1) amortised").
- [ ] I can **explain *why* my approach is correct** — name the invariant, sketch
      the argument — not just that it passes tests.
- [ ] I **recognise the pattern within 2–3 minutes** of reading, and can name 2–3
      candidate approaches before committing.
- [ ] I **think out loud** continuously; an interviewer could follow my reasoning
      with their eyes closed.
- [ ] I **test my own code** without being asked — happy path, empty, single
      element, duplicates, overflow boundary.
- [ ] I can **take a hint gracefully** and incorporate it without derailing.
- [ ] I have **re-solved my `solution`-tagged problems** and they are now unaided.
- [ ] My **easy times are <12 min** and my **medium times trend downward** week
      over week in my solve log.
- [ ] I have done **at least 5 full mock interviews** with a human or realistic
      simulator (see [23 · The Interview Playbook](23-mock-interview-playbook.md)).

> ⚠️ **The single best readiness test:** hand a friend a medium you have never
> seen, share a plain text editor, and solve it in 25 minutes while narrating. If
> you can do that four times out of five with clean code, you are ready. If you
> freeze, you have a *performance* gap, not a knowledge gap — and the fix is more
> mocks, not more problems.

> 📖 **Go deeper:** [Interview rubric](23-mock-interview-playbook.md#7-the-rubrics) ·
> [Testing without a compiler](23-mock-interview-playbook.md#5-testing-without-a-compiler)

---

## 7. Plateau troubleshooting

A **plateau** is a period when performance stops improving despite continued
practice. Match the symptom to an intervention instead of automatically
responding with “grind more problems”.

| Symptom | Real cause (usually) | The intervention |
|---------|---------------------|------------------|
| Solve mediums, **fail hards** | Hards *compose* 2–3 patterns; you know each alone but not the composition | Study hards by **decomposition**: name the sub-problems, solve each, then the join. Re-solve without notes. Read editorials for the *reduction*, not the code |
| Can code, **freeze in interviews** | Untrained *performance* under observation | **Mocks, not problems.** Practise narrating out loud; record yourself; do problems with a webcam on. It is a stage-fright fix, covered in [23](23-mock-interview-playbook.md) |
| **Forget everything** after two weeks | Too little delayed recall; familiarity masked gaps | Use **3d/1w/1m re-solves** and shorten the gap when recall fails; repeated retrieval helps retention but does not make forgetting impossible |
| **Slow** even when correct | You derive from scratch every time | Drill **templates** to automaticity — sliding window, BFS, backtracking skeletons ([26 · Templates](26-templates.md)) until muscle memory |
| Stuck at one pattern (e.g. DP) | Missing the *mental model*, papering over it with memorised solutions | Go back to the **why-it-works** section of the chapter. For DP, practise *only* writing the state + recurrence (not coding) on 15 problems |
| Plateau across the board | Practising in your comfort zone | Raise difficulty deliberately — work problems you have a ~40–50% chance on. Comfort = no growth (deliberate practice) |

### The three named plateaus, in depth

- **"I can do mediums but hards destroy me."** A hard is rarely a *new* idea — it
  is two mediums stacked, or a medium with a nasty constraint. LC 212 *Word Search
  II* is "backtracking grid search" + "trie for pruning". Train the join: for each
  hard, write down "this is `X` plus `Y`", solve `X` and `Y` in isolation first,
  then combine. Your hard-solving rate climbs once you stop seeing hards as monoliths.
- **"I can code alone but freeze the moment someone watches."** This is stage
  fright, and the cure is exposure, not knowledge. You have trained *solving* and
  never trained *performing*. Do 10 problems with a webcam recording you talking.
  Do 5 mocks with real humans (a friend, [Pramp](https://www.pramp.com), or
  interviewing.io). Practising under performance conditions helps you rehearse
  recovery when you stall, rather than avoiding the situation entirely.
- **"I forget it all after two weeks off."** You never actually encoded it — you
  recognised it. Passive familiarity fades quickly; active retrieval and spaced re-solving make
  memory more durable. The 3d/1w/1m schedule is a practical starting cadence, not a
  universal biological curve—adjust it using your solve log.

> 📖 **Go deeper:** [Finding a DP state](17-dynamic-programming.md#how-to-find-the-state) ·
> [Backtracking](15-recursion-and-backtracking.md) ·
> [Tries for pruning](20-advanced-data-structures.md)

---

## 8. Timed practice and mock cadence

Knowledge gets you to "can solve". **Timed practice and mocks** get you to "can
solve, out loud, in 25 minutes, while nervous" — which is what the loop actually
grades. **Mock cadence** means how often you schedule simulated interviews and
their debriefs.

### Build the timing pressure in gradually

| Phase of prep | Timing discipline |
|---------------|-------------------|
| Early (learning a pattern) | **Untimed** — understand the mechanism first |
| Middle (drilling) | **Soft timer** — note your time in the log, don't stress it |
| Late (polish) | **Hard timebox** — 25 min medium / 40 min hard, stop when time's up |
| Final 2 weeks | **Full mocks** — 45 min, another human, plain editor, narrate throughout |

### Mock cadence

- **Start mocks at ~60% readiness**, not when you "feel ready". You mock to
  *find* weaknesses, so mocking early is the point. Waiting until you feel ready
  wastes the diagnostic.
- **2–3 mocks/week in the final 3–4 weeks.** Alternate being interviewer and
  interviewee — watching someone else flail teaches you your own tells.
- **Debrief every mock** into your solve log: what you clarified late, where you
  went silent, which complexity you fumbled. Those notes are worth more than the
  problem.
- Sources: [Pramp](https://www.pramp.com) (free, peer), interviewing.io (with
  real engineers), or a friend in the industry. A realistic simulator beats
  solo practice every time.

### Contest practice and LeetCode ratings — honestly

LeetCode runs weekly and biweekly contests (4 problems, 90 minutes) with a
rating system. They are a **useful speed-and-nerves trainer**, with caveats:

- ✅ **What contests genuinely build:** raw implementation speed, composure under
  a ticking clock, and the habit of reading a fresh problem and committing fast.
  All three transfer directly to the room.
- ⚠️ **What a LeetCode rating does *not* mean:** it is **not** a readiness score
  for interviews. Contests reward speed and breadth of tricks; interviews reward
  *communication* and *correctness under questioning*, which contests do not test
  at all. A modest contest rating with strong narration beats a high rating
  delivered in silence.
- 📈 **Use the rating as a trend, not a target.** Rising over months means your
  speed is improving. Obsessing over a number, or grinding contests instead of
  mocks, is a classic misallocation.

> 💡 **Rule of thumb:** if you can comfortably solve the first 2–3 problems of a
> LeetCode weekly contest within the hour, your *raw problem-solving speed* is
> interview-sufficient. From there, the marginal hour is better spent on **mocks
> and communication** than on chasing contest rank.
>
> For those who *enjoy* contests and want the depth/speed edge,
> [24 · Competitive Programming](24-competitive-programming.md) is the deep dive.

After a contest, do **upsolving**: return to a problem you could not finish,
learn the missing idea, then solve it without the editorial. Record that clue
and schedule a re-solve; otherwise the contest measures a gap without repairing
it.

> 📖 **Go deeper:** [The 45-minute interview clock](23-mock-interview-playbook.md#1-the-45-minute-clock) ·
> [Upsolving and stress-testing](24-competitive-programming.md#7-upsolving-and-stress-testing)

---

➡️ Next: **[23 · The Interview Playbook](23-mock-interview-playbook.md)** — how to
convert all this preparation into a hire in the 45 minutes that count.

---

## 📚 References & further reading

**Curated problem lists**
- [NeetCode 150 / Practice](https://neetcode.io/practice) — the topic-ordered core set most people should grind first.
- [NeetCode Roadmap](https://neetcode.io/roadmap) — the pattern dependency graph for sequencing what you learn.
- [Grind 75](https://techinterviewhandbook.org/grind75/) — a time-budgeted list generator (the successor to Blind 75).
- [Tech Interview Handbook · study plan](https://www.techinterviewhandbook.org/coding-interview-study-plan/) — a three-month schedule aligned with this chapter's plans.
- [CSES Problem Set](https://cses.fi/problemset/) — hundreds of tasks covering core and advanced techniques.

**Learning science**
- [Anki](https://apps.ankiweb.net/) — spaced-repetition tool for the solve-log flashcards recommended here.
- *Make It Stick* (Brown, Roediger & McDaniel) — the retrieval-practice and spacing evidence base, in plain English.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | ⭐ 🧩 Worked solve-log + Core set (Arrays & Hashing) — hash complement |
| 2 | [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | [AlgoMonster #2](https://algo.monster/liteproblems/2) | Medium | Core set (Linked Lists) — carry sim |
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | [AlgoMonster #3](https://algo.monster/liteproblems/3) | Medium | ⭐ Core set (Sliding Window) — variable window |
| 4 | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | [AlgoMonster #4](https://algo.monster/liteproblems/4) | Hard | Core set (Binary Search) — partition BS |
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | [AlgoMonster #5](https://algo.monster/liteproblems/5) | Medium | ⭐ Core set (1-D Dynamic Programming) — expand / DP |
| 7 | [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | [AlgoMonster #7](https://algo.monster/liteproblems/7) | Medium | Core set (Bit Manipulation) — overflow check |
| 10 | [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) | [AlgoMonster #10](https://algo.monster/liteproblems/10) | Hard | Core set (2-D Dynamic Programming) — 2-D DP |
| 11 | [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | [AlgoMonster #11](https://algo.monster/liteproblems/11) | Medium | ⭐ Core set (Two Pointers) — greedy two-ptr |
| 15 | [3Sum](https://leetcode.com/problems/3sum/) | [AlgoMonster #15](https://algo.monster/liteproblems/15) | Medium | ⭐ Core set (Two Pointers) — sort + two-ptr |
| 17 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) | [AlgoMonster #17](https://algo.monster/liteproblems/17) | Medium | ⭐ Core set (Backtracking) — choice-set product |
| 19 | [Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/) | [AlgoMonster #19](https://algo.monster/liteproblems/19) | Medium | Core set (Linked Lists) — two-ptr gap |
| 20 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | [AlgoMonster #20](https://algo.monster/liteproblems/20) | Easy | ⭐ Core set (Stacks) — stack matching |
| 21 | [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) | [AlgoMonster #21](https://algo.monster/liteproblems/21) | Easy | ⭐ Core set (Linked Lists) — dummy node |
| 22 | [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | [AlgoMonster #22](https://algo.monster/liteproblems/22) | Medium | Core set (Stacks) — backtracking |
| 23 | [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) | [AlgoMonster #23](https://algo.monster/liteproblems/23) | Hard | ⭐ Core set (Linked Lists) — heap / divide |
| 25 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | [AlgoMonster #25](https://algo.monster/liteproblems/25) | Hard | Core set (Linked Lists) — reverse in blocks |
| 33 | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) | [AlgoMonster #33](https://algo.monster/liteproblems/33) | Medium | ⭐ Core set (Binary Search) — BS on rotation |
| 39 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | [AlgoMonster #39](https://algo.monster/liteproblems/39) | Medium | ⭐ Core set (Backtracking) — reuse-allowed |
| 40 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | [AlgoMonster #40](https://algo.monster/liteproblems/40) | Medium | Core set (Backtracking) — deduplication + no reuse |
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | [AlgoMonster #42](https://algo.monster/liteproblems/42) | Hard | ⭐ Core set (Two Pointers) — two-ptr / stack |
| 43 | [Multiply Strings](https://leetcode.com/problems/multiply-strings/) | [AlgoMonster #43](https://algo.monster/liteproblems/43) | Medium | Core set (Math & Geometry) — grade-school mul |
| 45 | [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | [AlgoMonster #45](https://algo.monster/liteproblems/45) | Medium | Core set (Greedy) — BFS-like greedy |
| 46 | [Permutations](https://leetcode.com/problems/permutations/) | [AlgoMonster #46](https://algo.monster/liteproblems/46) | Medium | ⭐ Core set (Backtracking) — used-set |
| 48 | [Rotate Image](https://leetcode.com/problems/rotate-image/) | [AlgoMonster #48](https://algo.monster/liteproblems/48) | Medium | ⭐ Core set (Math & Geometry) — in-place transform |
| 49 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | [AlgoMonster #49](https://algo.monster/liteproblems/49) | Medium | ⭐ Core set (Arrays & Hashing) — hash by signature |
| 50 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | [AlgoMonster #50](https://algo.monster/liteproblems/50) | Medium | Core set (Math & Geometry) — fast exponentiation |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | [AlgoMonster #51](https://algo.monster/liteproblems/51) | Hard | Core set (Backtracking) — constraint backtracking |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | [AlgoMonster #53](https://algo.monster/liteproblems/53) | Medium | ⭐ Core set (Greedy) — Kadane |
| 54 | [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) | [AlgoMonster #54](https://algo.monster/liteproblems/54) | Medium | ⭐ Core set (Math & Geometry) — boundary shrink |
| 55 | [Jump Game](https://leetcode.com/problems/jump-game/) | [AlgoMonster #55](https://algo.monster/liteproblems/55) | Medium | ⭐ Core set (Greedy) — furthest reach |
| 56 | [Merge Intervals](https://leetcode.com/problems/merge-intervals/) | [AlgoMonster #56](https://algo.monster/liteproblems/56) | Medium | ⭐ Core set (Intervals) — sort + merge |
| 57 | [Insert Interval](https://leetcode.com/problems/insert-interval/) | [AlgoMonster #57](https://algo.monster/liteproblems/57) | Medium | ⭐ Core set (Intervals) — merge scan |
| 62 | [Unique Paths](https://leetcode.com/problems/unique-paths/) | [AlgoMonster #62](https://algo.monster/liteproblems/62) | Medium | ⭐ Core set (2-D Dynamic Programming) — grid DP |
| 66 | [Plus One](https://leetcode.com/problems/plus-one/) | [AlgoMonster #66](https://algo.monster/liteproblems/66) | Easy | Core set (Math & Geometry) — carry sim |
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | [AlgoMonster #70](https://algo.monster/liteproblems/70) | Easy | ⭐ Core set (1-D Dynamic Programming) — Fibonacci-style DP |
| 72 | [Edit Distance](https://leetcode.com/problems/edit-distance/) | [AlgoMonster #72](https://algo.monster/liteproblems/72) | Medium | ⭐ Core set (2-D Dynamic Programming) — 2-D string DP |
| 73 | [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | [AlgoMonster #73](https://algo.monster/liteproblems/73) | Medium | Core set (Math & Geometry) — in-place markers |
| 74 | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | [AlgoMonster #74](https://algo.monster/liteproblems/74) | Medium | Core set (Binary Search) — flattened binary search (BS) |
| 76 | [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) | [AlgoMonster #76](https://algo.monster/liteproblems/76) | Hard | ⭐ Core set (Sliding Window) — variable window |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | [AlgoMonster #78](https://algo.monster/liteproblems/78) | Medium | ⭐ Core set (Backtracking) — include/exclude |
| 79 | [Word Search](https://leetcode.com/problems/word-search/) | [AlgoMonster #79](https://algo.monster/liteproblems/79) | Medium | ⭐ Core set (Backtracking) — grid backtracking |
| 84 | [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) | [AlgoMonster #84](https://algo.monster/liteproblems/84) | Hard | ⭐ Core set (Stacks) — monotonic stack |
| 90 | [Subsets II](https://leetcode.com/problems/subsets-ii/) | [AlgoMonster #90](https://algo.monster/liteproblems/90) | Medium | Core set (Backtracking) — deduplication |
| 91 | [Decode Ways](https://leetcode.com/problems/decode-ways/) | [AlgoMonster #91](https://algo.monster/liteproblems/91) | Medium | ⭐ Core set (1-D Dynamic Programming) — constrained DP |
| 97 | [Interleaving String](https://leetcode.com/problems/interleaving-string/) | [AlgoMonster #97](https://algo.monster/liteproblems/97) | Medium | Core set (2-D Dynamic Programming) — 2-D grid DP |
| 98 | [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) | [AlgoMonster #98](https://algo.monster/liteproblems/98) | Medium | ⭐ Core set (Trees & BST) — DFS + bounds |
| 100 | [Same Tree](https://leetcode.com/problems/same-tree/) | [AlgoMonster #100](https://algo.monster/liteproblems/100) | Easy | Core set (Trees & BST) — parallel DFS |
| 102 | [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) | [AlgoMonster #102](https://algo.monster/liteproblems/102) | Medium | ⭐ Core set (Trees & BST) — BFS by level |
| 104 | [Maximum Depth of Binary Tree](https://leetcode.com/problems/maximum-depth-of-binary-tree/) | [AlgoMonster #104](https://algo.monster/liteproblems/104) | Easy | ⭐ Core set (Trees & BST) — DFS depth |
| 105 | [Construct Binary Tree from Preorder and Inorder Traversal](https://leetcode.com/problems/construct-binary-tree-from-preorder-and-inorder-traversal/) | [AlgoMonster #105](https://algo.monster/liteproblems/105) | Medium | ⭐ Core set (Trees & BST) — recursion + index |
| 110 | [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | [AlgoMonster #110](https://algo.monster/liteproblems/110) | Easy | Core set (Trees & BST) — DFS + early exit |
| 115 | [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | [AlgoMonster #115](https://algo.monster/liteproblems/115) | Hard | Core set (2-D Dynamic Programming) — counting DP |
| 121 | [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | [AlgoMonster #121](https://algo.monster/liteproblems/121) | Easy | ⭐ Core set (Sliding Window) — running min |
| 124 | [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) | [AlgoMonster #124](https://algo.monster/liteproblems/124) | Hard | ⭐ Core set (Trees & BST) — DFS returns/updates |
| 125 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | [AlgoMonster #125](https://algo.monster/liteproblems/125) | Easy | ⭐ Core set (Two Pointers) — converging pointers |
| 127 | [Word Ladder](https://leetcode.com/problems/word-ladder/) | [AlgoMonster #127](https://algo.monster/liteproblems/127) | Hard | ⭐ Core set (Graphs) — BFS shortest |
| 128 | [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) | [AlgoMonster #128](https://algo.monster/liteproblems/128) | Medium | ⭐ Core set (Arrays & Hashing) — hash set |
| 130 | [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | [AlgoMonster #130](https://algo.monster/liteproblems/130) | Medium | Core set (Graphs) — border DFS |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | [AlgoMonster #131](https://algo.monster/liteproblems/131) | Medium | Core set (Backtracking) — partition + check |
| 133 | [Clone Graph](https://leetcode.com/problems/clone-graph/) | [AlgoMonster #133](https://algo.monster/liteproblems/133) | Medium | ⭐ Core set (Graphs) — DFS/BFS + map |
| 134 | [Gas Station](https://leetcode.com/problems/gas-station/) | [AlgoMonster #134](https://algo.monster/liteproblems/134) | Medium | Core set (Greedy) — greedy + proof |
| 136 | [Single Number](https://leetcode.com/problems/single-number/) | [AlgoMonster #136](https://algo.monster/liteproblems/136) | Easy | ⭐ Core set (Bit Manipulation) — exclusive OR (XOR) cancellation |
| 138 | [Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | [AlgoMonster #138](https://algo.monster/liteproblems/138) | Medium | Core set (Linked Lists) — hash / interleave |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) | [AlgoMonster #139](https://algo.monster/liteproblems/139) | Medium | ⭐ Core set (1-D Dynamic Programming) — DP over splits |
| 141 | [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) | [AlgoMonster #141](https://algo.monster/liteproblems/141) | Easy | ⭐ Core set (Linked Lists) — fast/slow |
| 143 | [Reorder List](https://leetcode.com/problems/reorder-list/) | [AlgoMonster #143](https://algo.monster/liteproblems/143) | Medium | Core set (Linked Lists) — find mid + reverse |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | ⭐ Core set (Linked Lists) — hash + doubly linked list |
| 150 | [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | [AlgoMonster #150](https://algo.monster/liteproblems/150) | Medium | Core set (Stacks) — evaluation stack |
| 152 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | [AlgoMonster #152](https://algo.monster/liteproblems/152) | Medium | Core set (1-D Dynamic Programming) — track min+max |
| 153 | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) | [AlgoMonster #153](https://algo.monster/liteproblems/153) | Medium | ⭐ Core set (Binary Search) — BS on rotation |
| 155 | [Min Stack](https://leetcode.com/problems/min-stack/) | [AlgoMonster #155](https://algo.monster/liteproblems/155) | Medium | Core set (Stacks) — stack + auxiliary state |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | Core set (Two Pointers) — converging on sorted |
| 190 | [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | [AlgoMonster #190](https://algo.monster/liteproblems/190) | Easy | Core set (Bit Manipulation) — bit shifting |
| 191 | [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | [AlgoMonster #191](https://algo.monster/liteproblems/191) | Easy | Core set (Bit Manipulation) — `n and (n - 1)` |
| 198 | [House Robber](https://leetcode.com/problems/house-robber/) | [AlgoMonster #198](https://algo.monster/liteproblems/198) | Medium | ⭐ Core set (1-D Dynamic Programming) — take/skip |
| 199 | [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | [AlgoMonster #199](https://algo.monster/liteproblems/199) | Medium | Core set (Trees & BST) — BFS last-in-level |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | ⭐ Core set (Graphs) — grid flood-fill |
| 202 | [Happy Number](https://leetcode.com/problems/happy-number/) | [AlgoMonster #202](https://algo.monster/liteproblems/202) | Easy | Core set (Math & Geometry) — cycle detection |
| 206 | [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | [AlgoMonster #206](https://algo.monster/liteproblems/206) | Easy | ⭐ Core set (Linked Lists) — pointer reversal |
| 207 | [Course Schedule](https://leetcode.com/problems/course-schedule/) | [AlgoMonster #207](https://algo.monster/liteproblems/207) | Medium | ⭐ 🧩 Worked solve-log + Core set (Graphs) — cycle detect / topo |
| 208 | [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) | [AlgoMonster #208](https://algo.monster/liteproblems/208) | Medium | ⭐ Core set (Tries) — trie build |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | [AlgoMonster #210](https://algo.monster/liteproblems/210) | Medium | Core set (Graphs) — topological sort |
| 211 | [Design Add and Search Words Data Structure](https://leetcode.com/problems/design-add-and-search-words-data-structure/) | [AlgoMonster #211](https://algo.monster/liteproblems/211) | Medium | Core set (Tries) — trie + DFS |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | [AlgoMonster #212](https://algo.monster/liteproblems/212) | Hard | ⭐ Core set (Tries) — trie + grid DFS |
| 213 | [House Robber II](https://leetcode.com/problems/house-robber-ii/) | [AlgoMonster #213](https://algo.monster/liteproblems/213) | Medium | Core set (1-D Dynamic Programming) — circular DP |
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | [AlgoMonster #215](https://algo.monster/liteproblems/215) | Medium | ⭐ Core set (Heaps & Priority Queues) — heap / quickselect |
| 217 | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | [AlgoMonster #217](https://algo.monster/liteproblems/217) | Easy | Core set (Arrays & Hashing) — hash set |
| 226 | [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) | [AlgoMonster #226](https://algo.monster/liteproblems/226) | Easy | ⭐ Core set (Trees & BST) — recursion |
| 230 | [Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) | [AlgoMonster #230](https://algo.monster/liteproblems/230) | Medium | Core set (Trees & BST) — inorder |
| 235 | [Lowest Common Ancestor of a Binary Search Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-search-tree/) | [AlgoMonster #235](https://algo.monster/liteproblems/235) | Medium | Core set (Trees & BST) — BST walk |
| 238 | [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) | [AlgoMonster #238](https://algo.monster/liteproblems/238) | Medium | ⭐ Core set (Arrays & Hashing) — prefix/suffix |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | Core set (Sliding Window) — monotonic deque |
| 242 | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) | [AlgoMonster #242](https://algo.monster/liteproblems/242) | Easy | ⭐ Core set (Arrays & Hashing) — frequency count |
| 252 | [Meeting Rooms](https://leetcode.com/problems/meeting-rooms/) 🔒 | [AlgoMonster #252](https://algo.monster/liteproblems/252) | Easy | Core set (Intervals) — sort + check |
| 253 | [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🔒 | [AlgoMonster #253](https://algo.monster/liteproblems/253) | Medium | ⭐ Core set (Intervals) — sweep / heap |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 | [AlgoMonster #261](https://algo.monster/liteproblems/261) | Medium | Core set (Graphs) — union-find / DFS |
| 268 | [Missing Number](https://leetcode.com/problems/missing-number/) | [AlgoMonster #268](https://algo.monster/liteproblems/268) | Easy | ⭐ Core set (Bit Manipulation) — XOR / sum |
| 269 | [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) 🔒 | [AlgoMonster #269](https://algo.monster/liteproblems/269) | Hard | ⭐ Core set (Advanced Graphs) — topological sort |
| 271 | [Encode and Decode Strings](https://leetcode.com/problems/encode-and-decode-strings/) 🔒 | [AlgoMonster #271](https://algo.monster/liteproblems/271) | Medium | Core set (Arrays & Hashing) — length-prefix |
| 287 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | [AlgoMonster #287](https://algo.monster/liteproblems/287) | Medium | Core set (Linked Lists) — Floyd on array |
| 295 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | [AlgoMonster #295](https://algo.monster/liteproblems/295) | Hard | ⭐ Core set (Heaps & Priority Queues) — two heaps |
| 297 | [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) | [AlgoMonster #297](https://algo.monster/liteproblems/297) | Hard | ⭐ Core set (Trees & BST) — DFS/BFS encode |
| 300 | [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) | [AlgoMonster #300](https://algo.monster/liteproblems/300) | Medium | ⭐ Core set (1-D Dynamic Programming) — DP / smallest tails |
| 309 | [Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) | [AlgoMonster #309](https://algo.monster/liteproblems/309) | Medium | Core set (2-D Dynamic Programming) — state machine DP |
| 312 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | [AlgoMonster #312](https://algo.monster/liteproblems/312) | Hard | Core set (2-D Dynamic Programming) — interval DP |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | [AlgoMonster #322](https://algo.monster/liteproblems/322) | Medium | ⭐ Core set (1-D Dynamic Programming) — unbounded knapsack |
| 323 | [Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) 🔒 | [AlgoMonster #323](https://algo.monster/liteproblems/323) | Medium | Core set (Graphs) — union-find |
| 329 | [Longest Increasing Path in a Matrix](https://leetcode.com/problems/longest-increasing-path-in-a-matrix/) | [AlgoMonster #329](https://algo.monster/liteproblems/329) | Hard | Core set (2-D Dynamic Programming) — DFS + memoisation |
| 332 | [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | [AlgoMonster #332](https://algo.monster/liteproblems/332) | Hard | Core set (Advanced Graphs) — Hierholzer |
| 338 | [Counting Bits](https://leetcode.com/problems/counting-bits/) | [AlgoMonster #338](https://algo.monster/liteproblems/338) | Easy | ⭐ Core set (Bit Manipulation) — DP on bits |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | Core set (Arrays & Hashing) — bucket / heap |
| 355 | [Design Twitter](https://leetcode.com/problems/design-twitter/) | [AlgoMonster #355](https://algo.monster/liteproblems/355) | Medium | Core set (Heaps & Priority Queues) — heap merge |
| 371 | [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | [AlgoMonster #371](https://algo.monster/liteproblems/371) | Medium | Core set (Bit Manipulation) — add without + |
| 416 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | [AlgoMonster #416](https://algo.monster/liteproblems/416) | Medium | Core set (1-D Dynamic Programming) — 0/1 knapsack |
| 417 | [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) | [AlgoMonster #417](https://algo.monster/liteproblems/417) | Medium | ⭐ Core set (Graphs) — multi-source reverse |
| 424 | [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | [AlgoMonster #424](https://algo.monster/liteproblems/424) | Medium | Core set (Sliding Window) — window + count |
| 435 | [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | [AlgoMonster #435](https://algo.monster/liteproblems/435) | Medium | Core set (Intervals) — greedy by end |
| 494 | [Target Sum](https://leetcode.com/problems/target-sum/) | [AlgoMonster #494](https://algo.monster/liteproblems/494) | Medium | Core set (2-D Dynamic Programming) — subset-sum DP |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | [AlgoMonster #518](https://algo.monster/liteproblems/518) | Medium | Core set (2-D Dynamic Programming) — count knapsack |
| 543 | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | [AlgoMonster #543](https://algo.monster/liteproblems/543) | Easy | Core set (Trees & BST) — DFS returns info |
| 567 | [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | [AlgoMonster #567](https://algo.monster/liteproblems/567) | Medium | Core set (Sliding Window) — fixed window |
| 572 | [Subtree of Another Tree](https://leetcode.com/problems/subtree-of-another-tree/) | [AlgoMonster #572](https://algo.monster/liteproblems/572) | Easy | Core set (Trees & BST) — DFS + match |
| 621 | [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | [AlgoMonster #621](https://algo.monster/liteproblems/621) | Medium | Core set (Heaps & Priority Queues) — greedy + heap |
| 647 | [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | [AlgoMonster #647](https://algo.monster/liteproblems/647) | Medium | Core set (1-D Dynamic Programming) — expand-centre |
| 678 | [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | [AlgoMonster #678](https://algo.monster/liteproblems/678) | Medium | Core set (Greedy) — range greedy |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | [AlgoMonster #684](https://algo.monster/liteproblems/684) | Medium | Core set (Graphs) — union-find |
| 695 | [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | [AlgoMonster #695](https://algo.monster/liteproblems/695) | Medium | Core set (Graphs) — flood-fill + count |
| 703 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | [AlgoMonster #703](https://algo.monster/liteproblems/703) | Easy | Core set (Heaps & Priority Queues) — size-K min-heap |
| 704 | [Binary Search](https://leetcode.com/problems/binary-search/) | [AlgoMonster #704](https://algo.monster/liteproblems/704) | Easy | ⭐ Core set (Binary Search) — classic |
| 739 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | [AlgoMonster #739](https://algo.monster/liteproblems/739) | Medium | ⭐ Core set (Stacks) — monotonic stack |
| 743 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | [AlgoMonster #743](https://algo.monster/liteproblems/743) | Medium | ⭐ Core set (Advanced Graphs) — Dijkstra |
| 746 | [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | [AlgoMonster #746](https://algo.monster/liteproblems/746) | Easy | Core set (1-D Dynamic Programming) — DP over steps |
| 763 | [Partition Labels](https://leetcode.com/problems/partition-labels/) | [AlgoMonster #763](https://algo.monster/liteproblems/763) | Medium | ⭐ Core set (Greedy) — last-occurrence |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | [AlgoMonster #778](https://algo.monster/liteproblems/778) | Hard | Core set (Advanced Graphs) — Dijkstra / BS+DFS |
| 787 | [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) | [AlgoMonster #787](https://algo.monster/liteproblems/787) | Medium | ⭐ Core set (Advanced Graphs) — bounded Bellman–Ford / layered search |
| 846 | [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | [AlgoMonster #846](https://algo.monster/liteproblems/846) | Medium | Core set (Greedy) — greedy + counts |
| 853 | [Car Fleet](https://leetcode.com/problems/car-fleet/) | [AlgoMonster #853](https://algo.monster/liteproblems/853) | Medium | Core set (Stacks) — monotonic + sort |
| 875 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | [AlgoMonster #875](https://algo.monster/liteproblems/875) | Medium | ⭐ Core set (Binary Search) — BS on answer |
| 973 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | [AlgoMonster #973](https://algo.monster/liteproblems/973) | Medium | Core set (Heaps & Priority Queues) — size-K heap |
| 981 | [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | [AlgoMonster #981](https://algo.monster/liteproblems/981) | Medium | Core set (Binary Search) — BS on time |
| 994 | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | [AlgoMonster #994](https://algo.monster/liteproblems/994) | Medium | ⭐ Core set (Graphs) — multi-source BFS |
| 1046 | [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | [AlgoMonster #1046](https://algo.monster/liteproblems/1046) | Easy | Core set (Heaps & Priority Queues) — max-heap simulation |
| 1143 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | [AlgoMonster #1143](https://algo.monster/liteproblems/1143) | Medium | ⭐ Core set (2-D Dynamic Programming) — 2-D string DP |
| 1448 | [Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | [AlgoMonster #1448](https://algo.monster/liteproblems/1448) | Medium | Core set (Trees & BST) — DFS + carry max |
| 1584 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | [AlgoMonster #1584](https://algo.monster/liteproblems/1584) | Medium | Core set (Advanced Graphs) — MST (Prim) |
| 1851 | [Minimum Interval to Include Each Query](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | [AlgoMonster #1851](https://algo.monster/liteproblems/1851) | Hard | Core set (Intervals) — sort + heap |
| 1899 | [Merge Triplets to Form Target Triplet](https://leetcode.com/problems/merge-triplets-to-form-target-triplet/) | [AlgoMonster #1899](https://algo.monster/liteproblems/1899) | Medium | Core set (Greedy) — greedy filter |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [21 · Pattern Recognition](21-pattern-recognition.md) | [README](README.md) | [23 · The Interview Playbook](23-mock-interview-playbook.md) |

