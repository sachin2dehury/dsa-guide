# 00 · How to Use This Guide

> **Read this first.** It takes ten minutes and will save you months. This chapter
> explains what actually gets tested in a big-tech coding interview, why most
> preparation fails, and the specific way to work through this guide so that you
> end up *able to solve new problems* rather than able to recall old ones.

**In this chapter:**
[The real skill](#1-the-real-skill-being-tested) ·
[Why most prep fails](#2-why-most-preparation-fails) ·
[The learning loop](#3-the-learning-loop) ·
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
| **Pattern recognition** | "Sorted + pair sum → two pointers"; "n ≤ 20 → bitmask" | [21 · Pattern Recognition](21-pattern-recognition.md) |
| **Justification** | "Greedy is correct here because of this exchange argument" | Every chapter's **Why it works** section |
| **Implementation** | Clean, correct code on the first or second try | [25 · Kotlin Toolkit](25-kotlin-toolkit.md), [26 · Templates](26-templates.md) |
| **Verification** | Dry-running your own code and finding your own bug | [23 · Interview Playbook](23-mock-interview-playbook.md) |

Notice that **only one of the five is "knowing algorithms"**. That is why grinding
problem counts alone plateaus so hard.

### The uncomfortable truth about "why it works"

Most candidates can produce a sliding-window template. Very few can answer *"why is
it valid to shrink the window here — how do you know you aren't skipping the
answer?"* That question is the difference between a **Leaning Hire** and a
**Strong Hire** at a company like Google, and it is asked constantly.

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
    D -->|No| E["You'll fail the follow-up<br/>at Google/Meta"]
    D -->|Yes| F{"Can you do it while talking,<br/>in 35 minutes, with no IDE?"}
    F -->|No| G["You'll fail on delivery,<br/>not on knowledge"]
    F -->|Yes| H["Ready"]
```

| Failure mode | What it feels like | The fix |
|---|---|---|
| **Solution memorisation** | You solve a problem you've seen; you freeze on a new one | Always attempt *before* reading; re-implement from scratch a week later ([22](22-study-plan-and-problem-sets.md)) |
| **Pattern-blindness** | You know 40 algorithms but can't tell which one this problem wants | Study the *triggers*, not just the algorithms ([21](21-pattern-recognition.md)) |
| **Template-without-theory** | Your solution passes tests but you can't defend it | Read every **Why it works** section; learn exchange arguments and invariants |
| **Silent solving** | You solve it in your head and produce code from nowhere | Practise narrating from day one ([23](23-mock-interview-playbook.md)) |

> ⚠️ **The single biggest waste of time** is reading a solution before you have
> genuinely struggled with the problem. The struggle *is* the learning. Reading a
> solution feels like progress and produces almost none.

---

## 3. The learning loop

Use this loop for every problem. It is deliberately slower per problem than
"grinding" — and it is several times more effective per hour.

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
   rather *"when you need the k largest of a stream, a size-k min-heap lets you
   discard everything smaller in O(log k) without storing the stream."*
5. **Re-solve on a schedule**: 3 days, 1 week, 1 month. This is the step everyone
   skips and it is the one that makes knowledge stick.

> 💡 **Quality metric that beats problem count:** the number of problems you can
> re-solve *unaided* a month later. Track that number, not your total.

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
| 📋 **Problem set** | 12–20 problems: 5–6 fully worked (brute force → insight → code → dry run), the rest as a trigger/insight table |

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
    S["00–03<br/>Foundations"] --> T1["04 Arrays · 05 Hashing<br/>06 Two Pointers · 07 Binary Search"]
    T1 --> T2["08 Sorting · 09 Stacks<br/>10 Linked Lists"]
    T2 --> T3["11 Trees · 12 Heaps"]
    T3 --> T4["13 Graphs · 14 Advanced Graphs"]
    T4 --> T5["15 Recursion · 16 Greedy"]
    T5 --> T6["17 Dynamic Programming"]
    T6 --> T7["18 Bits · 19 Math · 20 Advanced DS"]
    T7 --> R["21 Patterns · 23 Playbook<br/>+ mock interviews"]
```

Read [22 · Study Plan](22-study-plan-and-problem-sets.md) for the week-by-week
version with problem targets.

### Path B — "I have 4 weeks"

1. [02 · Framework](02-problem-solving-framework.md) and
   [03 · Complexity](03-complexity-analysis.md) — one evening.
2. [21 · Pattern Recognition](21-pattern-recognition.md) — read it twice.
3. Drill the **⭐ must-do** problems from
   [22 · Study Plan](22-study-plan-and-problem-sets.md), reading the relevant
   chapter section *only when a problem exposes a gap*.
4. [23 · Interview Playbook](23-mock-interview-playbook.md) + 4–6 real mocks.

### Path C — "I can solve mediums, hards destroy me"

Go straight to [17 · Dynamic Programming](17-dynamic-programming.md),
[14 · Advanced Graphs](14-graphs-advanced.md),
[20 · Advanced Data Structures](20-advanced-data-structures.md), and the
**Why it works** sections everywhere. Hards are usually a *composition* of two
familiar tools plus one non-obvious observation — the composition is the skill.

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
- **Topics that are rarely asked are labelled as such.** Max-flow, suffix automata
  and Mo's algorithm are covered — with an honest note that they are largely
  competitive-programming territory, so you can skip them without anxiety.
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
