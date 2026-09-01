# 00 · How to Use This Guide

> **Read this first.** It takes ten minutes and will save you months. This chapter
> explains what actually gets tested in a big-tech coding interview, why most
> preparation fails, and the specific way to work through this guide so that you
> end up *able to solve new problems* rather than able to recall old ones.

**In this chapter:**
[The real skill](#1-the-real-skill-being-tested) ·
[Why most prep fails](#2-why-most-preparation-fails) ·
[The learning loop](#3-the-learning-loop) ·
[Worked loop](#a-concrete-learning-loop-walkthrough) ·
[How this guide is built](#4-how-this-guide-is-built) ·
[Reading order](#5-reading-order) ·
[Why Kotlin](#6-why-kotlin) ·
[Honesty policy](#7-honesty-policy)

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
| **Pattern recognition** | "Sorted + pair sum → [two pointers](06-two-pointers-and-sliding-window.md)"; "`n ≤ 20` → [bitmask](18-bit-manipulation.md)" | [21 · Pattern Recognition](21-pattern-recognition.md) |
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

> ⚠️ **The single biggest waste of time** is reading a solution before you have
> genuinely struggled with the problem. The struggle *is* the learning. Reading a
> solution feels like progress and produces almost none.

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

---

## 3. The learning loop

The learning loop is a repeatable way to turn one solved problem into a skill you
can retrieve later. Use it for every new problem and every failed re-solve. It is
slower than reading many editorials, but it forces you to practise selection,
proof, implementation, and recall—not recognition alone.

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
3. **After reading a solution, close it and re-implement from a blank file.** If you
   cannot, you did not learn it — you recognised it.
4. **Write one sentence** capturing the transferable insight. Not "use a heap" —
   rather *"when you need the k largest of a stream, a
   [size-k min-heap](12-heaps-and-priority-queues.md) lets you
   discard everything smaller in O(log k) without storing the stream."*
5. **Re-solve on a [spaced-repetition schedule](22-study-plan-and-problem-sets.md)**:
   3 days, 1 week, 1 month. This is the step everyone skips and it is the one that
   makes knowledge stick.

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

#### Step 4 — verify and schedule retrieval

After implementing the two-pointer loop in Kotlin, dry-run:

- `[1, 8]`, target `9` → `[0, 1]` (smallest valid input);
- `[1, 1, 3]`, target `2` → `[0, 1]` (duplicates);
- `[-5, -2, 4]`, target `20` → no pair (exhaustion);
- the worked input → `[2, 4]`.

Record: *"For sorted pair search, compare the boundary sum; a too-small sum
eliminates the left value, and a too-large sum eliminates the right value."* Add
review dates for 3 days, 1 week, and 1 month.

**Pitfalls:** do not reuse one index; do not move both pointers after a mismatch;
use `Long` for the sum if two `Int` values may overflow; and do not apply this
two-pointer rule to an unsorted array unless sorting is allowed and original
indices are not required.

**Final checkpoint:** from a blank file, reproduce the invariant, Kotlin code, dry
run, and `O(n)` time / `O(1)` extra-space argument.

---

## 4. How this guide is built

Every algorithm/data-structure chapter uses the same template, so you can compare
techniques and know where to look.

| Section | What it gives you |
|---------|-------------------|
| **In one line** | The elevator pitch |
| 🌍 **Real-world analogy** | The idea without code |
| 🧠 **Why it works** | ⭐ The **invariant** and the proof sketch — the section that makes you interview-proof |
| **Diagram** + 🤔 **In plain English** | A mermaid diagram plus a table decoding every box |
| **Kotlin template** | Copy-pasteable, correct, commented at the decision points |
| ⏱️ **Complexity** | Time *and* space, each with a one-line justification |
| 🎯 **How to recognise it** | The literal phrases and constraints that should trigger this tool |
| 🐛 **Bugs & edge cases** | The specific mistakes people make on this technique |
| 🎤 **How interviewers probe it** | The realistic follow-up questions, with answers |
| 📋 **Problem set** | 12 or more problems; broad chapters have larger sets. Several are fully worked (brute force → insight → code → dry run), with the rest in a trigger/insight table |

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
teaching. Learn the core trie and Union-Find material in
[20 · Advanced Data Structures](20-advanced-data-structures.md), but treat
[14 · Advanced Graphs](14-graphs-advanced.md) and specialist parts of chapter 20
as target-dependent rather than default prerequisites.

### Path B — "I have 4 weeks"

1. [02 · Framework](02-problem-solving-framework.md) and
   [03 · Complexity](03-complexity-analysis.md) — one evening.
2. [21 · Pattern Recognition](21-pattern-recognition.md) — read it twice.
3. Drill the **⭐ must-do** problems from
   [22 · Study Plan](22-study-plan-and-problem-sets.md), reading the relevant
   chapter section *only when a problem exposes a gap*.
4. [23 · Interview Playbook](23-mock-interview-playbook.md) + 4–6 real mocks.

### Path C — "I can solve mediums, hards destroy me"

Start with [17 · Dynamic Programming](17-dynamic-programming.md) and use
[21 · Pattern Recognition](21-pattern-recognition.md) plus your
[solve log](22-study-plan-and-problem-sets.md) to find the actual gap. Add
[14 · Advanced Graphs](14-graphs-advanced.md) or specialist
[20 · Advanced Data Structures](20-advanced-data-structures.md) only when your
target questions point there. Hards are usually a *composition* of familiar tools
plus one non-obvious observation—the composition is the skill.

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
  language. Kotlin is accepted at the vast majority of companies — but confirm with
  your recruiter, because a small number of teams and platforms still list a fixed
  set (usually Java / C++ / Python / Go / JavaScript). Knowing enough Java to
  translate on the spot is cheap insurance, and Kotlin → Java is a mechanical
  translation.
- Kotlin's real interview advantages: `IntArray` without boxing, `ArrayDeque` in the
  stdlib, destructuring, `data class` for free `equals`/`hashCode` map keys, and
  concise collection operations.
- Kotlin's real interview traps — all covered in
  [25 · Kotlin Toolkit](25-kotlin-toolkit.md): bitwise operators are `and`/`or`/
  `xor`/`shl`/`ushr` (not `&`/`|`/`^`/`<<`/`>>>`), `%` on negative numbers returns a
  **negative** result, `Array<Int>` silently boxes, and nullability makes pointer
  code noisy.

Where an API genuinely differs, you'll see a short `// Java note:` or
`// Python note:` inline. Solutions are never duplicated in two languages.

---

## 7. Honesty policy

This guide tries hard not to lie to you, including by omission.

- **No fabricated interview questions.** Nothing here is presented as a leaked or
  confirmed question from any company. Where a question shape is genuinely common,
  it's described as *"a classic phone-screen shape"* or *"commonly reported"* —
  never as insider information.
- **Company sections are hedged.** Loop structures, round counts and rubrics change
  by team, level, location and year. [01 · Interview Landscape](01-interview-landscape.md)
  says what is broadly true and flags what varies.
- **Complexities include the awkward cases** — amortised bounds, adversarial worst
  cases, and hidden constants. Where a "well-known" fact is subtly wrong (for
  example, that `IntArray.sort()` is not the same algorithm as `sortedBy`), it is
  called out.
- **Topics that are rarely asked are labelled as such.**
  [Max-flow](14-graphs-advanced.md) and
  [advanced string/range-query structures](20-advanced-data-structures.md) are
  covered—with an honest note that they are largely competitive-programming
  territory, so you can defer them without anxiety.
- **Problem numbers are only given when reliable.** Where a number is uncertain, the
  title is used alone. A wrong number costs you more than a missing one.

---

➡️ Continue to **[01 · The Interview Landscape](01-interview-landscape.md)** to
understand what each company actually tests, or jump straight to
**[02 · The Problem-Solving Framework](02-problem-solving-framework.md)** if you
want the method right now.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| — | [README](README.md) | [01 · The Interview Landscape](01-interview-landscape.md) |
