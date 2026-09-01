# 22 · Study Plan & Problem Sets

> **A plan beats a pile of problems.** Grinding LeetCode randomly is how people
> do 400 problems and still freeze in the room. This chapter gives you the
> *learning science* that actually moves the needle, a solve-log habit that turns
> problems into transferable patterns, three concrete week-by-week plans, and a
> curated ~150-problem core set organised so every problem earns its place.

> ⚠️ **Volume is a vanity metric.** "How many have you solved?" is the wrong
> question. The right one is **"how many unseen problems can you now solve
> unaided?"** Everything below optimises for the second number.

**In this chapter:**
[How to actually learn DSA](#1-how-to-actually-learn-dsa) ·
[The solve log](#2-the-solve-log) ·
[Three concrete plans](#3-three-concrete-plans) ·
[The problem lists explained](#4-the-problem-lists-explained) ·
[The ~150-problem core set](#5-the-150-problem-core-set) ·
[Milestones & self-assessment](#6-milestones-and-self-assessment) ·
[Plateau troubleshooting](#7-plateau-troubleshooting) ·
[Timed practice & mock cadence](#8-timed-practice-and-mock-cadence)

---

## 1. How to actually learn DSA

Most people study DSA the way they crammed for exams: re-read the solution,
nod, feel productive, forget it in a week. That feeling of fluency while
*reading* is an illusion — cognitive scientists call it the **fluency trap**.
Recognising a solution is a hundred times easier than *generating* it, and the
interview only tests generation.

Everything in this section is one idea applied five ways: **learning happens at
the moment of effortful retrieval, not at the moment of exposure.**

### The learner's question-decoding card

Before the timer starts, create this row in scratch notes. It prevents “I solved
the code but never learned how to recognise it.”

| Decoder field | What you record | Why it belongs in the study plan |
|---|---|---|
| **What is given / asked?** | Paraphrase the input, output, and tie-breaking in your own words | Proves you understood the task instead of pattern-matching the title |
| **Constraints / guarantees** | Maximum sizes and structural promises such as sorted, positive, tree, DAG, or immutable | Converts the prompt into a target complexity and rules tools in/out |
| **Extracted signals** | Two or three structural clues, not just keywords | Builds a reusable signal→tool memory |
| **Legal tools** | Candidate algorithms plus each one's precondition | Trains you to reject an attractive but invalid pattern |
| **Target complexity** | Required time/space before coding | Makes “too slow” quantitative |
| **Next diagnostic move** | Tiny trace, counterexample, invariant, recurrence, or monotonicity check | Gives you an action when recognition stalls |

Use exactly the same card on re-solves. Improvement means you fill it faster
and with fewer false candidates—not merely that your remembered code appears
faster.

### 🧠 Why it works — desirable difficulties

The counter-intuitive result from memory research (Bjork's *desirable
difficulties*) is that **conditions that make practice feel harder and slower
usually make the memory more durable and more transferable.** Easy, fluent
practice produces knowledge that evaporates. The five techniques below are all
ways of deliberately making practice harder in the *right* way.

| Technique | What most people do (weak) | What you should do (strong) | Why it wins |
|-----------|----------------------------|-----------------------------|-------------|
| **Active recall** | Re-read the editorial | Close it, re-implement from a blank file | Retrieval *is* the learning event, not exposure |
| **Spaced repetition** | Solve once, move on | Re-solve at 3 days / 1 week / 1 month | Each recall near the point of forgetting resets the decay curve |
| **Deliberate practice** | Grind easies you already know | Work at the edge — the problem you *can't quite* do | Skill grows only where you struggle and get feedback |
| **Interleaving** | Do 20 DP problems in a row | Mix DP, graphs, two-pointers in a session | Forces you to *choose* the tool, which is the real interview skill |
| **Elaboration** | Read the code | Write the one-line "why" of the trick | Ties the new idea to a pattern you already own |

> 💡 **Blocking vs interleaving is the sleeper.** Doing a big block of one topic
> feels great — your accuracy climbs within the block because you already know
> which tool to use. But the interview never tells you the topic. **Interleaving
> tanks your in-session accuracy and roughly doubles your retained, transferable
> skill.** Study in topic blocks early (to build the tool), then interleave
> aggressively once you have 3–4 tools to confuse.

### The learning loop for a single problem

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
```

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

1. **Attempt for 30–45 minutes.** Genuinely struggle. Write brute force,
   then try to optimise. The struggle is not wasted time — it is what makes the
   eventual solution *stick*, even if you fail. (This is the "generation effect":
   trying and failing before seeing the answer beats seeing the answer cold.)
2. **Stuck? Read the _hint_, not the solution.** One nudge. Most editorials and
   NeetCode videos reveal the key idea in the first 60 seconds — stop there.
3. **Still stuck after the hint?** Read the full solution — but only until you
   understand *why* it works, not to memorise the code.
4. **Then close it and re-implement from a blank file.** Non-negotiable. If you
   cannot reproduce it without looking, you have not learned it — you have
   watched it.
5. **Re-solve it at 3 days, 1 week, 1 month.** From scratch, timed. When you can
   solve it cold and explain the invariant, retire it.

> ⚠️ **The most common failure is skipping step 4.** Reading a solution and
> moving on feels efficient and teaches you almost nothing. Reading fewer
> problems but *closing and re-implementing* every one is how you actually get
> ready. Ten problems learned this way beat fifty skimmed.

The framework for *how* to attack the problem inside that 30–45 minutes —
clarify, brute force, optimise, code, test — lives in
[02 · Problem-Solving Framework](02-problem-solving-framework.md). This chapter
is about *what* to practise and *how to schedule* it.

---

## 2. The solve log

If you do one new thing after reading this chapter, do this. **Keep a solve
log** — a single table (a Markdown file, a Google Sheet, a Notion table, an
Anki deck — the tool does not matter) with one row per problem attempt.

### The schema

| Column | Type | Why it's there |
|--------|------|----------------|
| **Problem** | text + LC number | The identity. Number lets you re-find it |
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

```markdown
## Solve Log

| Problem | Date | Pattern | Time | Unaided? | One-line insight | Next review |
|---------|------|---------|------|----------|------------------|-------------|
| 1. [Two Sum](https://leetcode.com/problems/two-sum/) | 2026-09-01 | hashing | 8m | ✅ | Hash map stores complement → O(n) instead of O(n²) | 2026-09-04 |
| 15. 3Sum | 2026-09-01 | two-ptr | 35m | hint | Sort, fix one, two-pointer the rest; skip dups on all three | 2026-09-04 |
| 76. Min Window Substring | 2026-09-01 | sliding-win | 50m | solution | Expand to satisfy `need`, then shrink while valid, track min | 2026-09-04 |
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

A one-cell formula gives you a daily review queue: sort ascending by
`next_review` and everything at or before today is due. That queue *is* your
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
indices form a valid answer. If the valid pair's later index is `j`, its earlier
value is already in the map when `j` is processed, so the algorithm finds it.

**State/code walkthrough.**

| `i`, value | Needed | Map before | Action |
|---|---:|---|---|
| `0`, `2` | `7` | `{}` | absent; store `2→0` |
| `1`, `7` | `2` | `{2→0}` | found; return `[0,1]` |

```kotlin
fun twoSum(nums: IntArray, target: Int): IntArray {
    val indexByValue = HashMap<Int, Int>()
    for (i in nums.indices) {
        val j = indexByValue[target - nums[i]]
        if (j != null) return intArrayOf(j, i)
        indexByValue[nums[i]] = i
    }
    error("Input guarantee violated: no pair")
}
```

**Completed log row.**

| Problem | Pattern | Time | Unaided? | One-line insight | Mistake / clue missed | Next review |
|---|---|---:|---|---|---|---|
| Two Sum | hashing | 11m | hint | Cache earlier values so “find my complement” replaces the inner loop | Initially returned values, not indices | +3 days |

### Worked solve-log example 2 — dependency ordering

**Paraphrased statement.** Given a course count and directed prerequisite pairs,
decide whether every course can be completed.

**Sample / expected output.** `2`, prerequisites `[[1,0]]` → `true`;
`2`, `[[1,0],[0,1]]` → `false`.

| Decode field | Entry |
|---|---|
| Given / asked | Directed dependencies; return feasibility, not necessarily an order |
| Constraints / guarantees | Course IDs are bounded; duplicate edges should not be double-counted unless the input rules exclude them |
| Extracted signals | “Prerequisite” gives a directed graph; impossible exactly when a directed cycle exists |
| Legal tools | Kahn topological sort or DFS colours; DSU is not legal for directed-cycle detection |
| Target complexity | `O(V+E)` time and space |
| Next diagnostic move | Draw the 2-node cycle and verify the chosen state detects it |

**Brute force.** Enumerate course orders and check every prerequisite:
factorial time.

**Competing algorithms.** Kahn's algorithm makes the “no available course”
failure visible and can return an order. DFS with three colours is equally
`O(V+E)` and often shorter for pure cycle detection, but recursion depth can be
awkward on the JVM.

**Correctness idea.** Every emitted node has indegree zero, so all its
prerequisites were already emitted. Removing it preserves this property. A DAG
always has an indegree-zero node; therefore, emitting fewer than `V` nodes means
the un-emitted subgraph contains a directed cycle.

**State walkthrough** for `[[1,0],[0,1]]`: indegrees become `[1,1]`; the initial
queue is empty; processed count stays `0`, which is less than `2`; return
`false`. For `[[1,0]]`, queue starts `[0]`, removing `0` drops `indegree[1]` to
zero, then `1` is processed; count `2` means `true`.

**Completed log row.**

| Problem | Pattern | Time | Unaided? | One-line insight | Mistake / clue missed | Next review |
|---|---|---:|---|---|---|---|
| Course Schedule | topo / cycle | 31m | solution | A dependency schedule exists iff Kahn can remove every node; leftovers are a cycle | Keyword “connected” tempted me toward DSU despite directed edges | +3 days |

> 💡 **Audit your log monthly.** Group by `pattern` and count the `solution`
> rows. The pattern with the most "I needed the solution" entries is your
> highest-leverage weak spot — spend next week there, not on the topic you
> already enjoy.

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
| 2 | [09](09-stacks-and-queues.md), [10](10-linked-lists.md), [11](11-trees-and-bst.md), [12](12-heaps-and-priority-queues.md) | Stacks, linked lists, trees (BFS/DFS), heaps | ~35 | Code a clean level-order + a recursive tree DP without hints |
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
| 6 | [11](11-trees-and-bst.md) | Tree BFS/DFS, BST invariant, recursion-returns-info | ~14 | Validate BST + Level Order + LCA without a peek |
| 7 | [12](12-heaps-and-priority-queues.md), [20](20-advanced-data-structures.md) | Heaps, top-K, tries, union-find | ~12 | Kth-Largest + Implement-Trie unaided; explain heapify O(n) |
| 8 | [13](13-graphs-fundamentals.md) | Grid BFS/DFS, adjacency lists, topological sort | ~14 | Number of Islands + Course Schedule cold |
| 9 | [15](15-recursion-and-backtracking.md) | Subsets/permutations/combinations template | ~12 | Derive the backtracking skeleton from scratch |
| 10 | [16](16-greedy.md), [17](17-dynamic-programming.md) (start) | Greedy + exchange argument; 1-D DP | ~14 | Coin Change + House Robber; explain the recurrence out loud |
| 11 | [17](17-dynamic-programming.md) (finish), [18](18-bit-manipulation.md), [19](19-math-and-number-theory.md) | 2-D DP, grid DP, LCS/edit distance, bit tricks | ~14 | Edit Distance + Unique Paths; define state & transition first |
| 12 | [21](21-pattern-recognition.md), [23](23-mock-interview-playbook.md) | **Interleaved timed mocks**; re-solve every `solution`-tagged log row | ~10 + 5 mocks | Random unseen medium in 25 min, clean, unaided, 4 times in 5 |

**Milestone gate at week 8:** if you cannot yet do a graph traversal medium
unaided, you are behind — repeat weeks 6–8 before touching DP. DP built on shaky
recursion collapses.

### Plan C — the 6-month deep plan (career switcher / Google-level depth)

**Premise:** switching into software, or targeting the algorithmic depth of a
Google/hard-Meta loop. ~2 hours/day sustainable over 24 weeks. Built as **three
2-month phases**.

| Phase | Weeks | Read | Drill focus | Milestone at phase end |
|-------|-------|------|-------------|------------------------|
| **1 · Foundations** | 1–8 | [00](00-how-to-use-this-guide.md)–[10](10-linked-lists.md) | Complexity, arrays, hashing, two-pointers, sliding window, binary search, sorting, stacks, linked lists — **breadth first, all easies + core mediums** | Solve any easy in <12 min; 70% of mediums in these topics unaided |
| **2 · Core algorithms** | 9–16 | [11](11-trees-and-bst.md)–[19](19-math-and-number-theory.md) | Trees, heaps, graphs (both chapters), backtracking, greedy, **DP in real depth**, bit, math | Solve an unseen graph *or* DP medium cold; explain correctness |
| **3 · Depth & polish** | 17–24 | [14](14-graphs-advanced.md), [20](20-advanced-data-structures.md), [21](21-pattern-recognition.md), [23](23-mock-interview-playbook.md), [24](24-competitive-programming.md) | Hards, advanced graphs (Dijkstra/MST/SCC), segment trees, **timed mocks 3×/week**, optional CP contests for speed | 1 hard/day at 50% unaided; strong-hire behaviour in mocks |

The extra runway of Plan C buys two things Plan B cannot: **hard problems**
(which need a solid medium base first, or they just demoralise you) and
**contest practice** for raw implementation speed (see
[24 · Competitive Programming](24-competitive-programming.md)). A career switcher
should also budget **system-design and behavioural** prep in phase 3 — this guide
covers coding; see [23 · The Interview Playbook](23-mock-interview-playbook.md)
for the behavioural side.

> ⚠️ **All three plans share one rule: never advance past a failed milestone.**
> The calendar is a guide, the milestone is the gate. A "week" that takes ten
> days because you actually hit the check is a week well spent; a week you
> "finished" on time but failed the check is a debt you pay later with interest.

---

## 4. The problem lists explained

You will hear five or six famous list names thrown around. They are not
competitors so much as **different-sized cuts of the same underlying set of
patterns**. Here is the honest comparison.

| List | Size | What it is | Coverage | Best for | Source |
|------|------|-----------|----------|----------|--------|
| **Blind 75** | 75 | The original curated minimum set; originated on the teamblind.com forum, widely attributed to a Meta engineer | 12–14 core patterns, often **one representative each** | A strong dev doing a fast reload; the "minimum effective dose" | mirrored on neetcode.io |
| **Grind 75** | 75–169 | Successor to Blind 75 by the author of the Tech Interview Handbook; **customisable** by weeks/hours/topics | Same patterns, better ordering, tunable depth | Anyone who wants a *paced schedule* built for them | [techinterviewhandbook.org/grind75](https://www.techinterviewhandbook.org/grind75/) |
| **NeetCode 150** | 150 | Blind 75 expanded, **grouped by pattern**, each with a video | Fills Blind's thin spots: tries, intervals, bit, more DP | The default study spine — depth + explanations | [neetcode.io/practice](https://neetcode.io/practice) |
| **NeetCode 250** | 250 | NeetCode 150 plus extra variants per pattern | Every useful pattern incl. rarer variants | After 150, or targeted company depth | [neetcode.io/practice](https://neetcode.io/practice) |
| **LeetCode Top Interview 150** | 150 | LeetCode's own official curated study plan | Broad, includes more implementation/simulation | People who prefer LeetCode's native UI + editorials | [leetcode.com/studyplan/top-interview-150](https://leetcode.com/studyplan/top-interview-150/) |
| **Company-tagged lists** | varies | LeetCode Premium's per-company frequency lists (last 6 months) | Whatever *that* company trended on recently | **Final 1–2 weeks** before a specific loop | LeetCode Premium |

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

> ⚠️ **Do not chase all the lists.** They overlap ~70%. Finishing NeetCode 150
> *properly* (every problem closed and re-implemented, logged, re-solved) beats
> half-finishing three lists. **One list, done deeply, then mocks.**

> 📎 **On reproducing the lists:** the curated sets are their authors' work —
> use the official links above rather than copies, both to respect the source and
> because the maintained versions get corrected and updated. The core set in
> §5 below is *organised by pattern with reasons*, drawn from the widely-used
> canon, so you can drill without a copy in front of you.

---

## 5. The ~150-problem core set

This is a **pattern-organised** working set drawn from the widely-used canon
(the Blind/NeetCode overlap plus a few high-value additions). Each group links
to the chapter that teaches the pattern. Columns tell you *why each problem earns
its place* — you are not collecting problems, you are collecting the distinct
idea each one teaches.

**⭐ marks the ~40–45 absolute must-dos.** If you can only do a subset, do the
stars: they cover the highest-frequency shapes in real loops. Use real LeetCode
numbers to find them; where you are unsure of a number, search the title.

### Learner contract for every list entry

The tables below are an index, **not a substitute for the live problem
statement**. Many rows intentionally contain only a number/title and the lesson
it teaches. Do not infer hidden constraints from the title and do not ask this
chapter to reproduce 150 copyrighted statements.

For **every** selected row:

1. **Retrieve the maintained statement.** Follow the row's link. If the title is
   unlinked, search LeetCode by the exact number and title (for example,
   `167 Two Sum II`). Premium-only problems may require an account; if
   unavailable, choose another row teaching the same pattern rather than using
   an unreliable copied prompt.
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
| **Kahn / topo sort** | Repeatedly remove directed vertices with no remaining prerequisites; leftovers form a cycle | [13 · Graphs](13-graphs-fundamentals.md#topological-sort) |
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
| 1. [Two Sum](https://leetcode.com/problems/two-sum/) ⭐ | Easy | hash complement | The canonical "hash map removes a nested loop" |
| 217. [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | Easy | hash set | Set-membership as an O(1) existence check |
| 242. [Valid Anagram](https://leetcode.com/problems/valid-anagram/) ⭐ | Easy | frequency count | Count vector as a fingerprint |
| 49. [Group Anagrams](https://leetcode.com/problems/group-anagrams/) ⭐ | Medium | hash by signature | Canonical key (sorted string / count) groups items |
| 347. [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | Medium | bucket / heap | Bucket sort by frequency beats a full sort |
| 238. [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) ⭐ | Medium | prefix/suffix | Two directional passes replace division |
| 271. [Encode and Decode Strings](https://leetcode.com/problems/encode-and-decode-strings/) | Medium | length-prefix | Framing ambiguous data — a real design touch |
| 128. [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) ⭐ | Medium | hash set | Start-of-run trick gives O(n) without sorting |

### Two Pointers → [06](06-two-pointers-and-sliding-window.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 125. [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) ⭐ | Easy | converging ptrs | The base two-pointer template |
| 167. Two Sum II | Medium | converging on sorted | Sortedness is the invariant that guides the move |
| 15. 3Sum ⭐ | Medium | sort + two-ptr | Fix one, converge the rest; dedup discipline |
| 11. [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) ⭐ | Medium | greedy two-ptr | Move the limiting side — a mini exchange argument |
| 42. [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) ⭐ | Hard | two-ptr / stack | Water = min(maxL, maxR) − h; two ways to see it |

### Sliding Window → [06](06-two-pointers-and-sliding-window.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 121. [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) ⭐ | Easy | running min | The simplest one-pass window/greedy |
| 3. Longest Substring Without Repeating ⭐ | Medium | variable window | The canonical grow/shrink-on-invalid window |
| 424. [Longest Repeating Character Replacement](https://leetcode.com/problems/longest-repeating-character-replacement/) | Medium | window + count | "At most K changes" → window on max-freq |
| 567. [Permutation in String](https://leetcode.com/problems/permutation-in-string/) | Medium | fixed window | Fixed-size window + count match |
| 76. [Minimum Window Substring](https://leetcode.com/problems/minimum-window-substring/) ⭐ | Hard | variable window | The hardest-worked window template; `need`/`have` |
| 239. [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | Hard | monotonic deque | Deque keeps the max in amortised O(1) |

### Stacks → [09](09-stacks-and-queues.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 20. [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) ⭐ | Easy | stack matching | The archetypal stack problem |
| 155. [Min Stack](https://leetcode.com/problems/min-stack/) | Medium | stack + aux | Carry auxiliary state alongside the stack |
| 150. [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | Medium | eval stack | Stack as an evaluator |
| 22. [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | Medium | backtrack + stack | Bridges stacks and recursion |
| 739. [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) ⭐ | Medium | monotonic stack | The "next greater element" workhorse |
| 853. [Car Fleet](https://leetcode.com/problems/car-fleet/) | Medium | monotonic + sort | Sort by position, collapse from the front |
| 84. [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) ⭐ | Hard | monotonic stack | The hardest monotonic-stack idea; underlies many |

### Binary Search → [07](07-binary-search.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 704. [Binary Search](https://leetcode.com/problems/binary-search/) ⭐ | Easy | classic | Get the template + overflow-safe mid right |
| 74. [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | Medium | flattened BS | Index math turns a matrix into a sorted array |
| 875. [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) ⭐ | Medium | BS on answer | The template for "minimise a feasible value" |
| 153. [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) ⭐ | Medium | BS on rotation | Half is always sorted — the pivot invariant |
| 33. [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) ⭐ | Medium | BS on rotation | Decide which half is sorted, then recurse |
| 981. [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | Medium | BS on time | BS over versioned data — a design flavour |
| 4. [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | Hard | partition BS | BS on the partition, not the values |

### Linked Lists → [10](10-linked-lists.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 206. [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) ⭐ | Easy | pointer reversal | The move every list problem reuses |
| 21. [Merge Two Sorted Lists](https://leetcode.com/problems/merge-two-sorted-lists/) ⭐ | Easy | dummy node | Dummy-head pattern eliminates edge cases |
| 141. [Linked List Cycle](https://leetcode.com/problems/linked-list-cycle/) ⭐ | Easy | fast/slow | Floyd's — why the pointers must meet |
| 143. [Reorder List](https://leetcode.com/problems/reorder-list/) | Medium | find mid + reverse | Composes three sub-techniques |
| 19. Remove Nth Node From End | Medium | two-ptr gap | Fixed offset finds from-end in one pass |
| 138. [Copy List With Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | Medium | hash / interleave | Clone with cross-references |
| 2. [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | Medium | carry sim | Digit arithmetic with a carry |
| 287. [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | Medium | Floyd on array | Cycle detection where you least expect it |
| 146. [LRU Cache](https://leetcode.com/problems/lru-cache/) ⭐ | Medium | hash + DLL | The #1 design-flavoured list problem |
| 23. [Merge k Sorted Lists](https://leetcode.com/problems/merge-k-sorted-lists/) ⭐ | Hard | heap / divide | k-way merge, two ways |
| 25. [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | Hard | reverse in blocks | Precise pointer surgery under constraints |

### Trees & BST → [11](11-trees-and-bst.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 226. [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) ⭐ | Easy | recursion | The "hello world" of tree recursion |
| 104. Maximum Depth ⭐ | Easy | DFS depth | Base case + combine — the recursion shape |
| 543. [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | Easy | DFS returns info | Return one thing, update a global — key trick |
| 110. [Balanced Binary Tree](https://leetcode.com/problems/balanced-binary-tree/) | Easy | DFS + early exit | Height and balance in one pass |
| 100. [Same Tree](https://leetcode.com/problems/same-tree/) | Easy | parallel DFS | Structural comparison |
| 572. [Subtree of Another Tree](https://leetcode.com/problems/subtree-of-another-tree/) | Easy | DFS + match | Composes traversal and comparison |
| 235. Lowest Common Ancestor of a BST | Medium | BST walk | Use the BST invariant to descend |
| 102. [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) ⭐ | Medium | BFS by level | The queue-by-level template |
| 199. [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | Medium | BFS last-in-level | BFS variant — the level's last node |
| 1448. Count Good Nodes | Medium | DFS + carry max | Pass a running value down |
| 98. [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) ⭐ | Medium | DFS + bounds | Carry (min,max) — the classic BST bug source |
| 230. Kth Smallest in a BST | Medium | inorder | Inorder of a BST is sorted |
| 105. Construct Tree from Preorder+Inorder ⭐ | Medium | recursion + index | Rebuild from traversals |
| 124. [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) ⭐ | Hard | DFS returns/updates | "Gain to return vs answer to record" split |
| 297. [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) ⭐ | Hard | DFS/BFS encode | Encode structure + values reversibly |

### Tries → [20](20-advanced-data-structures.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 208. Implement Trie ⭐ | Medium | trie build | The prefix-tree data structure itself |
| 211. Add and Search Words (`.` wildcard) | Medium | trie + DFS | Wildcard search branches the trie walk |
| 212. [Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ | Hard | trie + grid DFS | Trie prunes a backtracking search — the payoff |

### Heaps & Priority Queues → [12](12-heaps-and-priority-queues.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 703. Kth Largest in a Stream | Easy | size-K min-heap | Streaming top-K with a bounded heap |
| 1046. [Last Stone Weight](https://leetcode.com/problems/last-stone-weight/) | Easy | max-heap sim | Repeated extract-max |
| 973. [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | size-K heap | Top-K by a computed key |
| 215. [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) ⭐ | Medium | heap / quickselect | Heap vs quickselect trade-off |
| 621. [Task Scheduler](https://leetcode.com/problems/task-scheduler/) | Medium | greedy + heap | Most-frequent-first scheduling |
| 355. [Design Twitter](https://leetcode.com/problems/design-twitter/) | Medium | heap merge | k-way merge inside a design |
| 295. [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) ⭐ | Hard | two heaps | Balanced max/min heaps straddle the median |

### Backtracking → [15](15-recursion-and-backtracking.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 78. [Subsets](https://leetcode.com/problems/subsets/) ⭐ | Medium | include/exclude | The base backtracking tree |
| 39. [Combination Sum](https://leetcode.com/problems/combination-sum/) ⭐ | Medium | reuse-allowed | Choices with repetition; index control |
| 46. [Permutations](https://leetcode.com/problems/permutations/) ⭐ | Medium | used-set | Ordering matters — the `used[]` variant |
| 90. [Subsets II](https://leetcode.com/problems/subsets-ii/) | Medium | dedup | Sort + skip-duplicate branch |
| 40. [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | Medium | dedup + no reuse | Combines dedup with no-reuse |
| 79. [Word Search](https://leetcode.com/problems/word-search/) ⭐ | Medium | grid backtrack | DFS with visited-marking and undo |
| 131. [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | Medium | partition + check | Backtrack over cut positions |
| 17. [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) ⭐ | Medium | cartesian | Build strings across choice sets |
| 51. [N-Queens](https://leetcode.com/problems/n-queens/) | Hard | constraint backtrack | Pruning with column/diagonal sets |

### Graphs → [13](13-graphs-fundamentals.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 200. [Number of Islands](https://leetcode.com/problems/number-of-islands/) ⭐ | Medium | grid flood-fill | The archetypal grid-as-graph |
| 133. [Clone Graph](https://leetcode.com/problems/clone-graph/) ⭐ | Medium | DFS/BFS + map | Traverse while building a copy |
| 695. [Max Area of Island](https://leetcode.com/problems/max-area-of-island/) | Medium | flood-fill + count | Flood-fill returning a size |
| 417. [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) ⭐ | Medium | multi-source reverse | Search *from* the borders inward |
| 130. [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | Medium | border DFS | Mark-from-border then flip |
| 994. [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) ⭐ | Medium | multi-source BFS | BFS "time" = wavefront distance |
| 207. [Course Schedule](https://leetcode.com/problems/course-schedule/) ⭐ | Medium | cycle detect / topo | Cycle in a DAG = impossible ordering |
| 210. [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | Medium | topo sort | Kahn's algorithm produces the order |
| 261. [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) | Medium | union-find / DFS | Tree = connected + `n−1` edges, no cycle |
| 323. Connected Components | Medium | union-find | Counting components |
| 684. [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | Medium | union-find | The edge that first closes a cycle |
| 127. [Word Ladder](https://leetcode.com/problems/word-ladder/) ⭐ | Hard | BFS shortest | Implicit graph; BFS = fewest steps |

### Advanced Graphs → [14](14-graphs-advanced.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 1584. [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | Medium | MST (Prim) | Minimum spanning tree in disguise |
| 743. [Network Delay Time](https://leetcode.com/problems/network-delay-time/) ⭐ | Medium | Dijkstra | Single-source shortest path with weights |
| 787. [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) ⭐ | Medium | Bellman-Ford / BFS | Shortest path with a hop constraint |
| 332. [Reconstruct Itinerary](https://leetcode.com/problems/reconstruct-itinerary/) | Hard | Hierholzer | Eulerian path construction |
| 778. [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | Hard | Dijkstra / BS+DFS | Minimax path — minimise the max edge |
| 269. [Alien Dictionary](https://leetcode.com/problems/alien-dictionary/) ⭐ | Hard | topo sort | Derive a DAG from ordering constraints |

### 1-D Dynamic Programming → [17](17-dynamic-programming.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 70. [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) ⭐ | Easy | Fibonacci DP | The gateway recurrence |
| 746. [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | Easy | DP over steps | Cost-carrying variant |
| 198. [House Robber](https://leetcode.com/problems/house-robber/) ⭐ | Medium | take/skip | The canonical "adjacent-exclusion" DP |
| 213. [House Robber II](https://leetcode.com/problems/house-robber-ii/) | Medium | circular DP | Handle the wraparound by splitting cases |
| 5. [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) ⭐ | Medium | expand / DP | Expand-around-center vs interval DP |
| 647. [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | Medium | expand-center | Counting variant of the above |
| 91. [Decode Ways](https://leetcode.com/problems/decode-ways/) ⭐ | Medium | constrained DP | Transitions gated by validity |
| 322. [Coin Change](https://leetcode.com/problems/coin-change/) ⭐ | Medium | unbounded knap | Min-coins — the classic DP |
| 152. [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | Medium | track min+max | Negatives flip — carry both extremes |
| 139. [Word Break](https://leetcode.com/problems/word-break/) ⭐ | Medium | DP over splits | Reachability over string positions |
| 300. [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) ⭐ | Medium | DP / patience | O(n²) DP and the O(n log n) BS trick |
| 416. [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | Medium | 0/1 knapsack | Subset-sum framed as knapsack |

### 2-D Dynamic Programming → [17](17-dynamic-programming.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 62. [Unique Paths](https://leetcode.com/problems/unique-paths/) ⭐ | Medium | grid DP | The base grid recurrence |
| 1143. [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) ⭐ | Medium | 2-D string DP | The template for two-sequence DP |
| 309. Best Time to Buy/Sell with Cooldown | Medium | state machine DP | DP over explicit states |
| 518. [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | Medium | count knapsack | Counting (not minimising) combinations |
| 494. [Target Sum](https://leetcode.com/problems/target-sum/) | Medium | subset-sum DP | Signs ↔ partition transformation |
| 97. [Interleaving String](https://leetcode.com/problems/interleaving-string/) | Medium | 2-D grid DP | Two-pointer DP over both strings |
| 72. [Edit Distance](https://leetcode.com/problems/edit-distance/) ⭐ | Hard | 2-D string DP | The must-know three-way transition |
| 329. [Longest Increasing Path in a Matrix](https://leetcode.com/problems/longest-increasing-path-in-a-matrix/) | Hard | DFS + memo | DP on a DAG of grid cells |
| 115. [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | Hard | counting DP | Subtle include/exclude counting |
| 312. [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | Hard | interval DP | "Last to burst" reframing |
| 10. [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) | Hard | 2-D DP | `*` and `.` transitions — a classic hard |

### Greedy → [16](16-greedy.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 53. [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) ⭐ | Medium | Kadane | Reset-when-negative; the greedy invariant |
| 55. [Jump Game](https://leetcode.com/problems/jump-game/) ⭐ | Medium | furthest reach | Track the farthest reachable index |
| 45. [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | Medium | BFS-like greedy | Level-by-level minimum jumps |
| 134. [Gas Station](https://leetcode.com/problems/gas-station/) | Medium | greedy + proof | If total ≥ 0, a start exists — nice argument |
| 846. [Hand of Straights](https://leetcode.com/problems/hand-of-straights/) | Medium | greedy + counts | Always start a run at the smallest card |
| 1899. Merge Triplets to Form Target | Medium | greedy filter | Keep only non-exceeding triplets |
| 763. [Partition Labels](https://leetcode.com/problems/partition-labels/) ⭐ | Medium | last-occurrence | Extend the partition to each char's last index |
| 678. [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | Medium | range greedy | Track a range of possible open counts |

### Intervals → [08](08-sorting-and-intervals.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 57. [Insert Interval](https://leetcode.com/problems/insert-interval/) ⭐ | Medium | merge scan | Insert then merge in one pass |
| 56. [Merge Intervals](https://leetcode.com/problems/merge-intervals/) ⭐ | Medium | sort + merge | The base interval technique |
| 435. [Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | Medium | greedy by end | Keep earliest-ending — classic greedy |
| 252. [Meeting Rooms](https://leetcode.com/problems/meeting-rooms/) | Easy | sort + check | Any overlap detection |
| 253. [Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) ⭐ | Medium | sweep / heap | Max concurrency = min rooms |
| 1851. [Minimum Interval to Include Each Query](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | Hard | sort + heap | Offline queries with a heap |

### Bit Manipulation → [18](18-bit-manipulation.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 136. [Single Number](https://leetcode.com/problems/single-number/) ⭐ | Easy | XOR cancel | XOR self-cancellation — the trick to know |
| 191. [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | Easy | `n & (n-1)` | Clears the lowest set bit |
| 338. [Counting Bits](https://leetcode.com/problems/counting-bits/) ⭐ | Easy | DP on bits | `dp[i] = dp[i>>1] + (i&1)` |
| 190. [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | Easy | bit shifting | Careful shift/mask mechanics |
| 268. [Missing Number](https://leetcode.com/problems/missing-number/) ⭐ | Easy | XOR / sum | Two O(1)-space derivations |
| 371. [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | Medium | add without + | Carry via XOR and AND-shift |
| 7. [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | Medium | overflow check | The 32-bit overflow guard |

### Math & Geometry → [19](19-math-and-number-theory.md)

| Problem | Diff | Pattern | Why it earns its place |
|---------|------|---------|------------------------|
| 48. [Rotate Image](https://leetcode.com/problems/rotate-image/) ⭐ | Medium | in-place transform | Transpose + reverse = rotate |
| 54. [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) ⭐ | Medium | boundary shrink | Four-boundary simulation done cleanly |
| 73. [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | Medium | in-place markers | Use row/col 0 as flags — O(1) space |
| 202. [Happy Number](https://leetcode.com/problems/happy-number/) | Easy | cycle detect | Floyd's outside of lists |
| 66. [Plus One](https://leetcode.com/problems/plus-one/) | Easy | carry sim | Array-as-number carry |
| 50. [Pow(x, n)](https://leetcode.com/problems/powx-n/) | Medium | fast exponent | Binary exponentiation, O(log n) |
| 43. [Multiply Strings](https://leetcode.com/problems/multiply-strings/) | Medium | grade-school mul | Digit-by-digit with carry placement |

> 💡 **Working the set:** go **down a pattern first** (blocking) until you own the
> tool, then switch to **random interleaving across patterns** for the last third
> of your prep. Log every one. Star problems get re-solved on the 3d/1w/1m
> schedule until they are automatic.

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

---

## 7. Plateau troubleshooting

Plateaus are specific and diagnosable. Match your symptom to the intervention —
do **not** respond to every plateau with "grind more problems", which is the
default and usually wrong.

| Symptom | Real cause (usually) | The intervention |
|---------|---------------------|------------------|
| Solve mediums, **fail hards** | Hards *compose* 2–3 patterns; you know each alone but not the composition | Study hards by **decomposition**: name the sub-problems, solve each, then the join. Re-solve without notes. Read editorials for the *reduction*, not the code |
| Can code, **freeze in interviews** | Untrained *performance* under observation | **Mocks, not problems.** Practise narrating out loud; record yourself; do problems with a webcam on. It is a stage-fright fix, covered in [23](23-mock-interview-playbook.md) |
| **Forget everything** after two weeks | No spaced repetition; you learned by recognition | Enforce the **3d/1w/1m re-solve** on every logged problem. Re-solving is the fix — you cannot forget what you keep retrieving |
| **Slow** even when correct | You derive from scratch every time | Drill **templates** to automaticity — sliding window, BFS, backtracking skeletons ([26 · Templates](26-templates.md)) until muscle memory |
| Stuck at one pattern (e.g. DP) | Missing the *mental model*, papering over it with memorised solutions | Go back to the **why-it-works** section of the chapter. For DP, practise *only* writing the state + recurrence (not coding) on 15 problems |
| Plateau across the board | Practising in your comfort zone | Raise difficulty deliberately — work problems you have a ~40–50% chance on. Comfort = no growth (deliberate practice) |

### The three named plateaus, in depth

**"I can do mediums but hards destroy me."** A hard is rarely a *new* idea — it
is two mediums stacked, or a medium with a nasty constraint. LC 212 *Word Search
II* is "backtracking grid search" + "trie for pruning". Train the join: for each
hard, write down "this is `X` plus `Y`", solve `X` and `Y` in isolation first,
then combine. Your hard-solving rate climbs once you stop seeing hards as
monoliths.

**"I can code alone but freeze the moment someone watches."** This is stage
fright, and the cure is exposure, not knowledge. You have trained *solving* and
never trained *performing*. Do 10 problems with a webcam recording you talking.
Do 5 mocks with real humans (a friend, [Pramp](https://www.pramp.com), or
interviewing.io). The freeze fades with reps — every performer, athlete, and
musician trains under performance conditions, and so must you.

**"I forget it all after two weeks off."** You never actually encoded it — you
recognised it. The forgetting curve is brutal for passively-acquired knowledge
and nearly flat for actively-retrieved knowledge. The 3d/1w/1m re-solve schedule
*is* the antidote; skipping it is why the knowledge evaporated. Trust the
schedule and your retention transforms.

---

## 8. Timed practice and mock cadence

Knowledge gets you to "can solve". **Timed practice and mocks** get you to "can
solve, out loud, in 25 minutes, while nervous" — which is what the loop actually
grades.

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
> and communication** than on chasing contest rank. For those who *enjoy*
> contests and want the depth/speed edge, [24 · Competitive
> Programming](24-competitive-programming.md) is the deep dive.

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
- [CSES Problem Set](https://cses.fi/problemset/) — 300 problems that cover every core technique at least once.

**Learning science**
- [Anki](https://apps.ankiweb.net/) — spaced-repetition tool for the solve-log flashcards recommended here.
- *Make It Stick* (Brown, Roediger & McDaniel) — the retrieval-practice and spacing evidence base, in plain English.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [21 · Pattern Recognition](21-pattern-recognition.md) | [README](README.md) | [23 · The Interview Playbook](23-mock-interview-playbook.md) |
