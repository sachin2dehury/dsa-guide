# 00 · How to Use This Guide

> **Read this first.** It takes ten minutes and will save you months. This chapter
> explains what actually gets tested in a big-tech **data structures and algorithms
> (DSA)** interview, why most preparation fails, and the specific way to work
> through this guide so that you end up *able to solve new problems* rather than
> able to recall old ones.

> 🧠 **Reframe:** Most candidates think DSA prep is building a personal encyclopedia
> of 300 solved problems. Under the hood, an interview is a **live diagnostic test**:
> can you read constraints, expose the repeated work in a slow baseline, and prove a
> shortcut is safe? Train the *derivation loop*, and one solved problem teaches you ten.

**Where this fits:** Start here (`00`), pair it immediately with [22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md) to schedule your week, and then learn the method in [01 · The Interview Landscape](01-interview-landscape.md) and [02 · The Problem-Solving Framework](02-problem-solving-framework.md).

**In this chapter:**
[The real skill](#1-the-real-skill-being-tested) ·
[Why most prep fails](#2-why-most-preparation-fails) ·
[The learning loop](#3-the-learning-loop) ·
[Worked loop](#a-concrete-learning-loop-walkthrough) ·
[How this guide is built](#4-how-this-guide-is-built) ·
[Reading order](#5-reading-order) ·
[Why Kotlin](#6-why-kotlin) ·
[Honesty policy](#7-honesty-policy) ·
[Problem index](#-problem-index)

---

## 1. The real skill being tested

A coding interview at Google, Meta, Amazon, Microsoft, Apple or any serious product
company is **not a memory test**. Nobody cares whether you have seen "Trapping Rain
Water" before. What is being measured is narrower and more specific:

> **Can you take a problem you have never seen, decompose it, recognise which known
> tool applies, justify that the tool is *correct* for this problem, implement it
> without bugs, and verify it — while thinking out loud clearly enough that a
> stranger can follow you?**

Break that sentence apart, because it names five separate skills:

| Skill | What it looks like | Where this guide covers it |
|-------|--------------------|----------------------------|
| **Decomposition** | Turning a story problem into inputs, outputs, constraints, and a precise question | [02 · Problem-Solving Framework](02-problem-solving-framework.md) |
| **Pattern recognition** | "Sorted + pair sum → [two pointers](06-two-pointers-and-sliding-window.md)"; "`n ≤ 20` → [bitmask](18-bit-manipulation.md) — an integer whose bits mark which items are chosen" | [21 · Pattern Recognition](21-pattern-recognition.md) |
| **Justification** | "[Greedy](16-greedy.md) is correct here because of this exchange argument" | Every chapter's **Why it works** section |
| **Implementation** | Clean, correct code on the first or second try | [25 · Kotlin Toolkit](25-kotlin-toolkit.md), [26 · Templates](26-templates.md) |
| **Verification** | Dry-running your own code and finding your own bug | [23 · Interview Playbook](23-mock-interview-playbook.md) |

Notice that **only one of the five is "knowing algorithms"**. That is why grinding
problem counts alone plateaus so hard.

### The uncomfortable truth about "why it works"

Most candidates can produce a
[sliding-window](06-two-pointers-and-sliding-window.md) template. Very few can
answer *"why is it valid to shrink the window here—how do you know you aren't
skipping the answer?"* The exact rubric label varies, but that explanation often
separates template recall from defensible problem solving.

So this guide makes **"why it works"** a mandatory section for every single
technique. If you only ever read one part of each chapter, read that one.

### The words this guide uses precisely

Five words recur in every chapter. They are ordinary English elsewhere and technical
here, so they are worth pinning down before section 2 starts leaning on them.

| Word | What it means in this guide |
|---|---|
| **Brute force** | The obviously-correct solution that tries every possibility. Slow on purpose: it is the baseline you improve on, and the thing you say out loud first |
| **Invariant** | A statement that is true before and after every single step of your loop or recursion. It is how you *prove* a shortcut is safe instead of hoping it is |
| **Pattern** | A recurring problem *shape* paired with the tool that fits it — "sorted array + pair sum" is the shape, [two pointers](06-two-pointers-and-sliding-window.md) is the tool |
| **Template** | The 10–20 lines of skeleton code a pattern always produces. Good for speed, worthless without the invariant that justifies it |
| **Dry run** | Tracing your own code by hand on a small input, writing down each variable at each step, to find your bugs before a compiler or an interviewer does |

> 📖 **Go deeper:** [02 · Argue correctness](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min) —
> invariants in practice ·
> [21 · Keyword → tool table](21-pattern-recognition.md#-the-keyword--tool-table) —
> the pattern catalogue ·
> [26 · Templates](26-templates.md) — the templates themselves

*Knowing what the interview actually grades raises an immediate question: why do smart engineers who grind hundreds of problems still walk out without an offer?*

---

## 2. Why most preparation fails

Four failure modes account for almost all of it.

```mermaid
flowchart TD
    A["Solve 300 problems"] --> B{"Can you solve an unseen medium?"}
    B -->|No| C["You memorised solutions,<br/>not patterns"]
    B -->|Yes| D{"Can you explain WHY it's correct?"}
    D -->|No| E["A proof follow-up<br/>will expose the gap"]
    D -->|Yes| F{"Can you do it while talking,<br/>inside the required time and tools?"}
    F -->|No| G["You'll fail on delivery,<br/>not on knowledge"]
    F -->|Yes| H["Ready"]
```

| Failure mode | What it feels like | The fix |
|---|---|---|
| **Solution memorisation** | You solve a problem you've seen; you freeze on a new one | Always attempt *before* reading; re-implement from scratch a week later ([22](22-study-plan-and-problem-sets.md)) |
| **Pattern-blindness** | You know 40 algorithms but can't tell which one this problem wants | Study the *triggers*, not just the algorithms ([21](21-pattern-recognition.md)) |
| **Template-without-theory** | Your solution passes tests but you can't defend it | Read every **Why it works** section; learn [exchange arguments](16-greedy.md) and [invariants](02-problem-solving-framework.md) |
| **Silent solving** | You solve it in your head and produce code from nowhere | Practise narrating from day one ([23](23-mock-interview-playbook.md)) |

> ⚠️ **The fluency trap.** The single biggest waste of time is reading a solution
> before you have genuinely struggled with the problem. A good solution is *easy to
> follow*, and following it feels almost exactly like understanding it. That false
> sense of fluency is the trap. The struggle is what teaches; reading a solution
> feels like progress and produces almost none.

### Memorisation versus derivation

| When you face a variant | Memorisation mode | Derivation mode |
|---|---|---|
| First reaction | Search memory for a matching title | Restate what is given and asked |
| Use of constraints | Often ignored | Converts `n` into a target complexity |
| Choice of tool | "This looks like [sliding window](06-two-pointers-and-sliding-window.md)" | Compares tools and checks the legality condition |
| If the variant changes | Template often breaks silently | Invariant is revised or the tool is rejected |
| Evidence of learning | You recognise the editorial | You can reproduce the insight and defend it later |

Use recognition as a **hypothesis generator**, not as proof. A familiar phrase may
suggest [two pointers](06-two-pointers-and-sliding-window.md); the constraints and
invariant must still show that moving a pointer cannot discard a valid answer. The
[worked loop below](#a-concrete-learning-loop-walkthrough) shows the difference on
a complete example.

> 📖 **Go deeper:** [22 · The solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) —
> how to record a solve so the insight survives ·
> [22 · Plateau troubleshooting](22-study-plan-and-problem-sets.md#7-plateau-troubleshooting) —
> which failure mode you are actually in ·
> [23 · Thinking out loud](23-mock-interview-playbook.md#2-thinking-out-loud) — the cure for silent solving

---

## 3. The learning loop

The learning loop is a repeatable way to turn one solved problem into a skill you
can retrieve later. Use it for every new problem and every failed re-solve. It is
slower than reading many editorials, but it forces you to practise selection,
proof, implementation, and recall—not recognition alone.

> 🌍 **Real-world analogy.** Learning to drive. Watching an instructor take a
junction is comfortable, and every move looks obvious *while someone else is
making it*. Alone at that junction for the first time, with nobody narrating, you
discover how little of it transferred. Reading editorials is watching; the loop
below puts you in the driver's seat, repeatedly, until the moves are yours.

```mermaid
flowchart LR
    A["1. Read &<br/>restate"] --> B["2. Brute force<br/>+ complexity"]
    B --> C["3. Look for the<br/>bottleneck"]
    C --> D["4. Recognise<br/>the pattern"]
    D --> E["5. Prove it's<br/>correct"]
    E --> F["6. Code it"]
    F --> G["7. Dry-run &<br/>find your bug"]
    G --> H["8. Write the<br/>one-line insight"]
    H --> I["9. Re-solve<br/>in 3d / 1w / 1m"]
    I -.->|spaced repetition| A
```

**The rules that make it work:**

1. **Timebox to 30–45 minutes.** Real struggle, hard stop.
2. **If stuck, escalate gradually:** re-read constraints → look at the tags →
   read *one hint* → read the first paragraph of an editorial → read the full
   solution. Never jump straight to the end.
3. **After reading a solution, close it and re-implement from a blank file.** This
   is **active recall** — pulling an answer out of memory instead of reviewing it
   with the answer in front of you, which is what actually builds durable memory.
   If you cannot reproduce it, you did not learn it — you recognised it.
4. **Write one sentence** capturing the transferable insight. Not "use a heap" —
   rather *"when you need the k largest of a stream, a
   [size-k min-heap](12-heaps-and-priority-queues.md) lets you
   discard everything smaller in O(log k) without storing the stream."*
5. **Re-solve on a
   [spaced-repetition schedule](22-study-plan-and-problem-sets.md#2-the-solve-log)**:
   3 days, 1 week, 1 month. **Spaced repetition** means revisiting at widening
   gaps, so each recall lands just as the memory starts to fade — which is when
   retrieving it strengthens it most. This is the step everyone skips and it is
   the one that makes knowledge stick.

> 💡 **Quality metric that beats problem count:** the number of problems you can
> re-solve *unaided* a month later. Track that number, not your total.

### The four learning outputs

The nine-step loop produces four durable artifacts. If one is missing, the session
is not finished.

```mermaid
flowchart LR
    D["Decode<br/>problem card"] --> C["Compare<br/>approach table"]
    C --> W["Walkthrough<br/>state trace"]
    W --> V["Verify<br/>tests + complexity"]
    V --> L["Solve log<br/>insight + revisit date"]
    L -.->|"3d · 1w · 1m"| D
```

| Artifact | Minimum useful contents | Checkpoint |
|---|---|---|
| **Problem card** | Given, asked, constraints, guarantees, clues, target complexity | You can restate the problem without story language |
| **Approach table** | Brute force, upgrade(s), time/space, legality condition | You can explain why the rejected approach loses |
| **State trace** | One normal example plus the state/invariant after each move | You can predict the next state without looking at code |
| **Solve-log entry** | One-line transferable insight, bug found, next review date | You can re-solve from the insight rather than the title |

### A concrete learning-loop walkthrough

This is the loop run end to end on one small problem. You get the signals, the
alternatives considered and rejected, the numbered pointer moves, the expected
output, the Kotlin code, its justified complexity, and the pitfalls — in the order
you would produce them yourself.

**Paraphrased practice problem.** Given a sorted `IntArray`
`[-4, -1, 2, 3, 7, 11]` and target `9`, return the indices of any two distinct
values whose sum is `9`, or report that no pair exists. Use zero-based indices.
Here the expected result is `[2, 4]`, because `2 + 7 = 9`. Assume `n` can be
`200_000`.

#### Step 1 — decode the signal

| Signal | Extracted fact | Consequence |
|---|---|---|
| **Given** | Sorted integers and one target | Pointer movement can use order |
| **Asked** | Any pair of distinct indices | Stop after the first valid pair |
| **Constraint** | `n ≤ 200_000` | `O(n²)` is too slow; aim for `O(n log n)` or `O(n)` |
| **Guarantee** | Array is sorted | If a sum is too small, moving left rightward is safe |
| **Hidden clue** | Pair sum + sorted order | Compare binary search and two pointers |
| **Verification** | Negatives, duplicates, no solution, two elements | These become tests after coding |

**Checkpoint:** write the restatement: *find two positions in a sorted array; use
the order to eliminate impossible pairs without checking all pairs.*

#### Step 2 — compare approaches

The table below is enough to choose for this example. For the complete
beginner-friendly teaching contracts, including Kotlin templates and pitfalls, see
[Hashing](05-hashing.md), [Binary Search](07-binary-search.md), and
[Two Pointers](06-two-pointers-and-sliding-window.md).

| Approach | Time | Extra space | Trade-off |
|---|---:|---:|---|
| Try every pair | `O(n²)` | `O(1)` | Obvious and easy to verify, but violates the scale |
| [Hash seen values](05-hashing.md) | `O(n)` expected | `O(n)` | Fast, but throws away the useful sorted guarantee |
| [Binary-search each complement](07-binary-search.md) | `O(n log n)` | `O(1)` | Valid, but repeatedly searches overlapping ranges |
| [Two pointers](06-two-pointers-and-sliding-window.md) | `O(n)` | `O(1)` | Best here because sorted order makes each elimination safe |

**Checkpoint:** state the invariant: *before each move, every uneliminated candidate
pair has both indices inside `[left, right]`.*

#### Step 3 — walk through the decisions

Run the chosen method in this order:

1. Set `left = 0` and `right = lastIndex`.
2. Compute the sum at the two boundaries.
3. Return the indices if the sum equals the target.
4. Increment `left` when the sum is too small; otherwise decrement `right`.
5. Report no pair if the pointers cross.

| `left` | `right` | Values | Sum | Decision and why |
|---:|---:|---|---:|---|
| 0 | 5 | `-4, 11` | 7 | Too small; `-4` cannot pair with anything at or left of `11` to reach 9, so increment `left` |
| 1 | 5 | `-1, 11` | 10 | Too large; `11` cannot pair with anything at or right of `-1` to reach 9, so decrement `right` |
| 1 | 4 | `-1, 7` | 6 | Too small; increment `left` |
| 2 | 4 | `2, 7` | 9 | Return `[2, 4]` |

**Checkpoint:** explain every pointer move without saying "because that is the
template." The sorted order is the reason.

**The code those five moves describe.** Every name below — `left`, `right`, `sum` —
is the same name used in the trace table above, so you can read the two side by side.

```kotlin
fun twoSumSorted(numbers: IntArray, target: Int): IntArray {
    var left = 0
    var right = numbers.lastIndex
    while (left < right) {                   // stop the moment the pointers meet
        // Long, because two large Int values can overflow when added.
        val sum = numbers[left].toLong() + numbers[right]
        when {
            sum == target.toLong() -> return intArrayOf(left, right)
            sum < target -> left++   // too small: numbers[left] can never be used
            else -> right--          // too large: numbers[right] can never be used
        }
    }
    return intArrayOf(-1, -1)        // pointers crossed: no such pair exists
}
```

`left++` and `right--` are numbered move 4 made literal. Each one permanently
discards one value, which is exactly why the loop runs at most `n` times.

#### Step 4 — verify and schedule retrieval

Run that code on the small inputs that expose careless versions:

- `[1, 8]`, target `9` → `[0, 1]` (smallest valid input);
- `[1, 1, 3]`, target `2` → `[0, 1]` (duplicates);
- `[-5, -2, 4]`, target `20` → `[-1, -1]`, no pair (exhaustion);
- the worked input → `[2, 4]`.

**⏱️ Complexity.** `O(n)` time: `left` only ever moves right and `right` only ever
moves left, so between them they take at most `n` steps before crossing, and no
index is examined twice. `O(1)` extra space: the only storage is three scalar
variables — the returned array is the answer, not working memory.

Record: *"For sorted pair search, compare the boundary sum; a too-small sum
eliminates the left value, and a too-large sum eliminates the right value."* Add
review dates for 3 days, 1 week, and 1 month.

**Pitfalls:** do not reuse one index; do not move both pointers after a mismatch;
use `Long` for the sum if two `Int` values may overflow; and do not apply this
two-pointer rule to an unsorted array unless sorting is allowed and original
indices are not required.

**Final checkpoint:** from a blank file, reproduce the invariant, Kotlin code, dry
run, and `O(n)` time / `O(1)` extra-space argument.

> 📖 **Go deeper:** [02 · The framework: CLEAR](02-problem-solving-framework.md#the-framework-clear) —
> the same loop as a 45-minute interview routine ·
> [06 · Opposite-direction two pointers](06-two-pointers-and-sliding-window.md#opposite-direction-two-pointers) —
> the full teaching section for the technique used above ·
> [22 · How to actually learn DSA](22-study-plan-and-problem-sets.md#1-how-to-actually-learn-dsa) —
> the schedule that makes the loop a habit

---

## 4. How this guide is built

Every algorithm/data-structure chapter uses the same template, so you can compare
techniques and know where to look. Not every section carries every block — a small
idea may need only the definition, the code, and a trace — but the **order** never
changes.

| Section | What it gives you |
|---------|-------------------|
| **In one line** | The elevator pitch |
| 🌍 **Real-world analogy** | The idea without code, as a physical situation you have already lived through |
| 🧠 **Why it works** | ⭐ The **invariant** and the proof sketch — the section that makes you interview-proof |
| **Diagram** + 🤔 **In plain English** | A mermaid diagram plus a table decoding every box |
| **Kotlin template** | Correct, commented at the decision points, and verified to compile. Most are self-contained; a few reuse a shared type such as `TreeNode`/`ListNode` or a helper from earlier in the chapter, and say so in a comment on the first line |
| ⏱️ **Complexity** | Time *and* space, each with a one-line justification |
| 🏭 **Where this is actually used** | The real systems that run this technique, so you know why you are learning it |
| 📖 **Go deeper** | An inline link line at the end of the section, so the reference is beside the material rather than 2,000 lines away |
| 🎯 **How to recognise it** | The literal phrases and constraints that should trigger this tool |
| 🐛 **Bugs & edge cases** | The specific mistakes people make on this technique |
| 🎤 **How interviewers probe it** | The realistic follow-up questions, with answers |
| 📋 **Problem set** | 12 or more problems; broad chapters have larger sets |

### What a problem set looks like

A chapter's problem set has two halves, and the difference matters:

- **Fully worked problems** (usually six, marked 🧩) run the whole loop for you:
  restatement, clues, brute force, the key insight, Kotlin code, a dry run, and
  complexity with its justification.
- **Drill cards** (`### The rest — drill these`) are shorter and deliberately
  *code-free*. Each card gives the question in one plain sentence, the recognition
  signal, an **Approach** paragraph explaining *why* the trick is correct —
  never just the name of the trick — and **Complexity**. **Watch out** is optional
  and appears only where there is a real trap. That is enough to attempt the
  problem unaided.

[18 · Bit Manipulation](18-bit-manipulation.md) and
[20 · Advanced Data Structures](20-advanced-data-structures.md) are good chapters
to skim first if you want to see the format before you need it.

### The three "spine" chapters

Three chapters are not about any single algorithm — they are the connective tissue,
and they are the ones to re-read most often:

- **[02 · Problem-Solving Framework](02-problem-solving-framework.md)** — the method
  you run on *every* problem, from reading the statement to the final test.
- **[21 · Pattern Recognition](21-pattern-recognition.md)** — the decision engine
  that maps problem signals to tools. This is the file to reach for when you are
  staring at a problem with no idea where to start.
- **[22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md)** — the
  week-by-week schedule, the curated problem list, and the spaced-repetition system.

---

## 5. Reading order

**Do not read this guide cover to cover.** It is a reference with a curriculum
inside it. Follow one of these paths.

### Path A — "I'm rusty, I have ~3 months" (recommended default)

```mermaid
flowchart TD
    S["00 Orientation"] --> P["22 Study plan<br/>start in week one"]
    P --> F["01–03<br/>landscape · framework · complexity"]
    F --> T1["04 Arrays · 05 Hashing<br/>06 Two Pointers · 07 Binary Search"]
    T1 --> T2["08 Sorting · 09 Stacks<br/>10 Linked Lists"]
    T2 --> T3["11 Trees · 12 Heaps"]
    T3 --> T4["13 Graph Fundamentals"]
    T4 --> T5["15 Recursion · 16 Greedy"]
    T5 --> T6["17 Dynamic Programming"]
    T6 --> T7["18 Bits · 19 Math<br/>20 Trie · Union-Find"]
    T7 --> R["21 Patterns · 23 Playbook<br/>+ mock interviews"]
    T4 -.-> O["Optional by target<br/>14 Advanced Graphs<br/>specialist parts of 20"]
    T7 -.-> O
    P -.->|"weekly problems + reviews"| T1
    P -.->|"weekly problems + reviews"| R
```

Use [22 · Study Plan](22-study-plan-and-problem-sets.md) from week one; it chooses
the weekly problems and review dates while the chapter sequence supplies the
teaching.

Learn the core trie and Union-Find material in
[20 · Advanced Data Structures](20-advanced-data-structures.md). Treat
[14 · Advanced Graphs](14-graphs-advanced.md) and the specialist parts of chapter
20 as target-dependent, not as default prerequisites.

### Path B — "I have 4 weeks"

1. [02 · Framework](02-problem-solving-framework.md) and
   [03 · Complexity](03-complexity-analysis.md) — one evening.
2. [21 · Pattern Recognition](21-pattern-recognition.md) — read it twice.
3. Drill the **⭐ must-do** problems from
   [22 · Study Plan](22-study-plan-and-problem-sets.md), reading the relevant
   chapter section *only when a problem exposes a gap*.
4. [23 · Interview Playbook](23-mock-interview-playbook.md) + 4–6 real mocks.

### Path C — "I can solve mediums, hards destroy me"

- **Start with the composition bottleneck:** open [17 · Dynamic Programming](17-dynamic-programming.md) and use [21 · Pattern Recognition](21-pattern-recognition.md) plus your [solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) to find the actual gap.
- **Add advanced structures selectively:** study [14 · Advanced Graphs](14-graphs-advanced.md) or specialist [20 · Advanced Data Structures](20-advanced-data-structures.md) only when your target questions point there.
- **Train the join:** hards are usually a *composition* of familiar tools plus one non-obvious observation—the composition is the skill.

### Path D — "I have an interview tomorrow"

[27 · Cheatsheet](27-cheatsheet.md) → [26 · Templates](26-templates.md) →
[23 · Interview Playbook](23-mock-interview-playbook.md). Nothing else. Sleep.

---

## 6. Why Kotlin

Every solution in this guide is written in **Kotlin**, because that is the language
you already think in — and fluency beats familiarity under interview pressure.

**Practical notes:**

- LeetCode, HackerRank and most modern interview platforms support Kotlin.
- Most big-tech interviews are **language-agnostic**: you may use any mainstream
  language, and Kotlin is accepted at the vast majority of companies.
- Confirm with your recruiter anyway. A small number of teams and platforms still
  list a fixed set (usually Java / C++ / Python / Go / JavaScript). Knowing enough
  Java to translate on the spot is cheap insurance, and Kotlin → Java is a
  mechanical translation.
- Kotlin's real interview advantages: `IntArray` without boxing, `ArrayDeque` in the
  stdlib, destructuring, `data class` for free `equals`/`hashCode` map keys, and
  concise collection operations.
- Kotlin's real interview traps — all covered in
  [25 · Kotlin Toolkit](25-kotlin-toolkit.md): bitwise operators are spelled as
  words, `and`/`or`/`xor` (exclusive-or: `1` where the two inputs
  differ)/`shl`/`ushr`, not `&`/`|`/`^`/`<<`/`>>>`; `%` on negative numbers returns
  a **negative** result; `Array<Int>` silently boxes; and nullability makes pointer
  code noisy.

Where an API genuinely differs, you'll see a short `// Java note:` or
`// Python note:` inline. Solutions are never duplicated in two languages.

> 💡 **Quick Kotlin vs Java mental check:** When in doubt under pressure, stick to
> primitive arrays (`IntArray`, `LongArray`), `ArrayDeque` for stacks and queues, and
> `PriorityQueue` for heaps. Those three types cover most interview data-structure
> needs. Only the primitive arrays avoid boxing — `ArrayDeque<Int>` and
> `PriorityQueue<Int>` still box — so keep hot numeric loops on `IntArray`/`LongArray`.

> 📖 **Go deeper:** [25 · Should you use Kotlin in the interview?](25-kotlin-toolkit.md#1-should-you-use-kotlin-in-the-interview) ·
> [25 · Numbers, overflow, modulo, and bits](25-kotlin-toolkit.md#8-numbers-overflow-modulo-and-bits) ·
> [25 · JVM performance traps that cause TLE](25-kotlin-toolkit.md#11-jvm-performance-traps-that-cause-tle) —
> TLE is "time limit exceeded", the judge rejecting a correct but too-slow solution

*Before you dive into the company landscape and problem-solving framework, here is the ground-truth contract this guide follows so you know what to trust.*

---

## 7. Honesty policy

This guide tries hard not to lie to you, including by omission.

- **No fabricated interview questions.** Nothing here is presented as a leaked or confirmed question from any company. Where a question shape is genuinely common, it's described as *"a classic phone-screen shape"* or *"commonly reported"* — never as insider information.
- **Company sections are hedged.** A company's **loop** — the full sequence of rounds it puts you through — along with round counts and rubrics, changes by team, level, location and year. [01 · Interview Landscape](01-interview-landscape.md) says what is broadly true and flags what varies.
- **Complexities include the awkward cases** — amortised bounds (the average cost per operation across a long run, when one occasional operation is expensive), adversarial worst cases, and hidden constants. Where a "well-known" fact is subtly wrong (for example, that `IntArray.sort()` is not the same algorithm as `sortedBy`), it is called out.
- **Topics that are rarely asked are labelled as such.** [Max-flow](14-graphs-advanced.md) and [advanced string/range-query structures](20-advanced-data-structures.md) are covered—with an honest note that they are largely competitive-programming territory, so you can defer them without anxiety.
- **Problem numbers are only given when reliable.** Where a number is uncertain, the title is used alone. A wrong number costs you more than a missing one.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | [AlgoMonster #42](https://algo.monster/liteproblems/42) | Hard | Named example — the kind of title nobody needs to have memorised |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | 🧩 Worked — learning-loop walkthrough (zero-based paraphrase, opposite-direction two pointers) |

---

➡️ **Next:** read **[01 · The Interview Landscape](01-interview-landscape.md)** for
what each company actually tests, or go straight to
**[02 · The Problem-Solving Framework](02-problem-solving-framework.md)** if you
want the method now.

Either way, open **[22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md)**
in week one — it decides what you solve and when you revisit it, and the learning
loop above only compounds if something schedules it.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| — | [README](README.md) | [01 · The Interview Landscape](01-interview-landscape.md) |

