# 00 · How to Use This Guide

> **Read this first.** It works through one small problem slowly, uses it to show what
> a **data structures and algorithms (DSA)** interview actually tests, and then gives
> you a way of studying that leaves you able to solve *new* problems rather than
> recall old ones.

You need to be able to read a Kotlin function with a loop and an `if`. Nothing else is
assumed: every other term is explained where it appears.

**In this chapter:**
[Worked problem](#a-concrete-learning-loop-walkthrough) ·
[The real skill](#1-the-real-skill-being-tested) ·
[Why most prep fails](#2-why-most-preparation-fails) ·
[The learning loop](#3-the-learning-loop) ·
[How this guide is built](#4-how-this-guide-is-built) ·
[Reading order](#5-reading-order) ·
[Why Kotlin](#6-why-kotlin) ·
[Honesty policy](#7-honesty-policy) ·
[Check yourself](#check-yourself) ·
[Problem index](#-problem-index)

---

## A concrete learning-loop walkthrough

**The problem.** You have a list of numbers sorted from smallest to largest, and a
target. Find the positions of two different entries that add up to the target, or
report that there are none.

```text
index:    0   1   2   3   4   5
value:   -4  -1   2   3   7  11        target = 9
```

The answer is positions 2 and 4, because `2 + 7 = 9`. Positions count from zero, as
Kotlin arrays do. In real use the list may hold 200,000 numbers, and that size turns
out to matter.

### Step 1 — write down what you were told

Before thinking about a method, separate the facts.

| Question | Here |
|---|---|
| What goes in? | A **sorted** array of integers, and one target |
| What comes out? | Two different positions, or "no pair" |
| How big can it get? | `n` up to 200,000, where `n` is the number of entries |
| What is guaranteed? | The order. Nothing says the values are positive or all different |
| What could go wrong? | Negative numbers, repeated values, no answer, only two entries |

"Sorted" is the fact to keep an eye on. Someone bothered to tell you, and a good
solution will probably use it.

### Step 2 — start with the slow method and look at what it wastes

The method nobody can argue with is to try every pair: position 0 with 1, 2, 3, 4, 5,
then position 1 with 2, 3, 4, 5, and so on. For six entries that is
5 + 4 + 3 + 2 + 1 = 15 pairs. In general there are `n(n − 1)/2` pairs.

For 200,000 entries that is 19,999,900,000 pairs, about 20 billion. At 100 million simple
steps a second, a cautious planning figure, that is over three minutes. People write this as
**O(n²)**, read "order n squared": when the list doubles, the work goes up about four
times. [Chapter 03](03-complexity-analysis.md) teaches that notation properly; for now it
is shorthand for *how fast the work grows*.

A slow method that is certainly correct is called a **brute force**. You write it first
because it proves you understood the question, and because its waste shows you where the
better method is.

So look at the waste. The brute force begins with the pairs that contain `-4`. Suppose
you start with the most favourable of them, `-4` with the largest value, `11`:

```text
-4 + 11 = 7, and we need 9
```

That is too small, and 11 was the *largest* possible partner. So `-4` with 7, with 3,
with 2 and with -1 must all be too small too. One addition has settled five pairs. The
brute force would compute the other four anyway.

The same thing works from the other end. Drop `-4` and look at the smallest and largest
that remain: `-1 + 11 = 10`, too big. Since `-1` is now the *smallest* partner
available, 11 is too big with everybody, and it can go.

That is the whole idea: compare the two ends, and each comparison removes one number for
good. Notice that nobody had to guess it. It came from asking what the slow method was
recomputing, and from using the one guarantee we were given.

Other methods exist, and you should be able to say why you did not pick them:

| Approach | Time | Extra memory | Comment |
|---|---:|---:|---|
| Try every pair | `O(n²)` | fixed | Certain to be right, too slow at this size |
| Remember values already seen ([hashing, chapter 05](05-hashing.md)) | `O(n)` on average | grows with `n` | Fast, works even when unsorted, but uses memory |
| For each value, search for its partner by repeated halving ([chapter 07](07-binary-search.md)) | `O(n log n)` | fixed | Uses the order, but does one search per value |
| Move inwards from both ends ([two pointers, chapter 06](06-two-pointers-and-sliding-window.md)) | `O(n)` | fixed | Uses the order fully |

`O(n)` means the work grows in step with the list. `O(n log n)` is slightly more than
that: `log n` is the number of times you can halve `n` before reaching 1, about 18 for 200,000
entries.

### Step 3 — trace the decisions, then write the code

Call the left position `left` and the right position `right`.

| `left` | `right` | Values | Sum | Decision and why |
|---:|---:|---|---:|---|
| 0 | 5 | `-4, 11` | 7 | Too small even with the largest partner: `-4` is finished, move `left` |
| 1 | 5 | `-1, 11` | 10 | Too large even with the smallest partner: `11` is finished, move `right` |
| 1 | 4 | `-1, 7` | 6 | Too small: `-1` is finished, move `left` |
| 2 | 4 | `2, 7` | 9 | Found: return `[2, 4]` |

Four additions. The brute force needs eleven to reach this pair, and all fifteen when there is
no answer. The code uses the same names as the table, so you can
read them side by side.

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
    return intArrayOf(-1, -1)        // the positions met: no such pair exists
}
```

`left++` and `right--` each discard one value permanently, so the loop runs at most
`n − 1` times.

**Why is it safe?** Say it in one sentence, because this is the part an interviewer
asks about: *if any answer exists, both of its positions are still between `left` and
`right`.* It is true at the start, when that range is the whole array, and each move only
removes a number that has just been shown to have no partner. A statement like this, true
before and after every step, is called an **invariant**.

### Step 4 — test it, state the cost, and write down the lesson

Run the code by hand on the small inputs that expose careless versions:

- `[1, 8]`, target `9` → `[0, 1]` (smallest valid input);
- `[1, 1, 3]`, target `2` → `[0, 1]` (repeated values);
- `[-5, -2, 4]`, target `20` → `[-1, -1]` (no pair);
- the worked input → `[2, 4]`.

**⏱️ Complexity.** `O(n)` time: `left` only ever moves right and `right` only ever
moves left, and every step removes one position, so they meet after at most `n − 1` steps. `O(1)` extra space: the only storage is three scalar
variables — the returned array is the answer, not working memory.

Record: *"For sorted pair search, compare the boundary sum; a too-small sum
eliminates the left value, and a too-large sum eliminates the right value."* Add
review dates for 3 days, 1 week, and 1 month.

**Pitfalls:** do not reuse one index; do not move both pointers after a mismatch;
use `Long` for the sum if two `Int` values may overflow; and do not apply this
two-pointer rule to an unsorted array unless sorting is allowed and original
indices are not required.

**You are done when** you can, from a blank file, reproduce the invariant, Kotlin code, dry
run, and `O(n)` time / `O(1)` extra-space argument.

*You have now seen every part of the job once: understand, brute force, find the waste,
argue it is safe, code, test. The next section gives those parts their names.*

---

## 1. The real skill being tested

A coding interview at Google, Meta, Amazon, Microsoft, Apple or any serious product
company is **not meant to be a memory test**: nobody needs to recite the answer to a famous title such as *Trapping Rain
Water*, and a well-chosen problem is one you have not seen. What is being measured is narrower and more specific:

> **Can you take a problem you have never seen, decompose it, recognise which known
> tool applies, justify that the tool is *correct* for this problem, implement it
> without bugs, and verify it — while thinking out loud clearly enough that a
> stranger can follow you?**

Break that sentence apart, because it names five separate skills:

| Skill | What it looks like | Where this guide covers it |
|-------|--------------------|----------------------------|
| **Decomposition** | Step 1 above: turning a story into inputs, outputs, limits, and a precise question | [02 · Problem-Solving Framework](02-problem-solving-framework.md) |
| **Pattern recognition** | "Sorted list, and I need a pair with a given sum: that is the [two-pointer](06-two-pointers-and-sliding-window.md) shape" | [21 · Pattern Recognition](21-pattern-recognition.md) |
| **Justification** | "I can discard `-4`, because even its largest partner is too small" | Every chapter's **Why it works** section |
| **Implementation** | Clean, correct code on the first or second try | [25 · Kotlin Toolkit](25-kotlin-toolkit.md), [26 · Templates](26-templates.md) |
| **Verification** | Dry-running your own code and finding your own bug | [23 · Interview Playbook](23-mock-interview-playbook.md) |

Notice that **only one of the five is "knowing algorithms"**. That is why grinding
problem counts alone plateaus so hard.

### The uncomfortable truth about "why it works"

It is easy to remember the *code* of the walkthrough: two positions, one loop, move one
or the other. It is harder to answer *"how do you know that moving `left` did not skip
the answer?"* Someone who only remembers the code will also use it on an unsorted list,
where it is wrong. Someone who knows the reason will not.

So this guide makes **"why it works"** a mandatory section for every single
technique. If you are short of time in a chapter, read that part first.

### The words this guide uses precisely

Five words recur in every chapter. You have already met three of them.

| Word | What it means in this guide |
|---|---|
| **Brute force** | The obviously-correct solution that tries every possibility. Slow on purpose: it is the baseline you improve on, and the thing you say out loud first |
| **Invariant** | A statement that is true before and after every single step of your loop or recursion. It is how you *prove* a shortcut is safe instead of hoping it is |
| **Pattern** | A recurring problem *shape* paired with the tool that fits it — "sorted array + pair sum" is the shape, two pointers is the tool |
| **Template** | The 10–20 lines of skeleton code a pattern always produces. Good for speed, worthless without the invariant that justifies it |
| **Dry run** | Tracing your own code by hand on a small input, writing down each variable at each step, to find your bugs before a compiler or an interviewer does |

> 📖 **Go deeper:** [02 · Argue correctness](02-problem-solving-framework.md#step-4--argue-correctness-1-3-min) —
> invariants in practice ·
> [21 · Keyword → tool table](21-pattern-recognition.md#-the-keyword--tool-table) —
> the pattern catalogue ·
> [26 · Templates](26-templates.md) — the templates themselves

*If those are the five skills, it becomes clear why solving hundreds of problems can still leave someone stuck: most of that effort trains only one of them.*

---

## 2. Why most preparation fails

Four patterns explain much of it.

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
| **Pattern-blindness** | You know 40 algorithms but can't tell which one this problem wants | Study what in the wording and limits points to a tool, not just the tool ([21](21-pattern-recognition.md)) |
| **Template-without-theory** | Your solution passes tests but you can't defend it | Read every **Why it works** section, and practise saying the [invariant](02-problem-solving-framework.md) in one sentence |
| **Silent solving** | You solve it in your head and produce code from nowhere | Practise narrating from day one ([23](23-mock-interview-playbook.md)) |

> ⚠️ **The fluency trap.** The single biggest waste of time is reading a solution
> before you have genuinely struggled with the problem. A good solution is *easy to
> follow*, and following it feels almost exactly like understanding it. That false
> sense of fluency is the trap. The struggle is what teaches; reading a solution
> feels like progress and leaves little behind unless you then rebuild it yourself.

### Memorisation versus derivation

| When you face a variant | Memorisation mode | Derivation mode |
|---|---|---|
| First reaction | Search memory for a similar problem | Restate what is given and asked |
| Use of constraints | Often ignored | Converts `n` into a target complexity |
| Choice of tool | "This looks like two pointers" | Compares tools and checks the legality condition |
| If the variant changes | Template often breaks silently | Invariant is revised or the tool is rejected |
| Evidence of learning | You recognise the published solution (the *editorial*) | You can reproduce the insight and defend it later |

Use recognition as a **hypothesis generator**, not as proof. A familiar phrase may
suggest [two pointers](06-two-pointers-and-sliding-window.md); the constraints and
invariant must still show that moving a pointer cannot discard a valid answer. The
[walkthrough above](#a-concrete-learning-loop-walkthrough) derived the rule from the
brute force; it never needed the name.

> 📖 **Go deeper:** [22 · The solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) —
> how to record a solve so the insight survives ·
> [22 · Plateau troubleshooting](22-study-plan-and-problem-sets.md#7-plateau-troubleshooting) —
> which failure mode you are actually in ·
> [23 · Thinking out loud](23-mock-interview-playbook.md#2-thinking-out-loud) — the cure for silent solving

---

## 3. The learning loop

The walkthrough took one problem from the statement to a written lesson. The learning
loop repeats that on every problem and adds the part that makes it last: solving it again
later without looking. Use it for every new problem and every failed re-solve. It is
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
2. **If stuck, escalate gradually:** re-read the limits on the input →
   look at the topic labels the site gives the problem → read *one hint* → read the first paragraph of an editorial → read the full
   solution. Never jump straight to the end.
3. **After reading a solution, close it and re-implement from a blank file.** This
   is **active recall** — pulling an answer out of memory instead of reviewing it
   with the answer in front of you, which is what actually builds durable memory.
   If you cannot reproduce it yet, you have recognised it rather than learnt it.
4. **Write one sentence** capturing the transferable insight. Not "use a heap" —
   rather, for the walkthrough, *"in a sorted list, comparing the two ends tells you
   which end can never be part of an answer."* A sentence like that transfers to other
   problems; the name of a tool does not.
5. **Re-solve on a
   [spaced-repetition schedule](22-study-plan-and-problem-sets.md#2-the-solve-log)**:
   3 days, 1 week, 1 month. **Spaced repetition** means revisiting at widening
   gaps, so that you recall it again after it has begun to fade. The intervals are a
   starting point, not a law; what matters is that you return. This is the step most often
   skipped.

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

---

## 4. How this guide is built

Every technique chapter (04–20) moves in the same order, so you always know where you are. The
walkthrough at the start of this chapter was a small sample of it.

| Part | What it gives you |
|---------|-------------------|
| **What you need, and where a first reading may stop** | At the top. Trust it: the parts marked *second reading* are easier later |
| **A situation and the slow method** | The problem in numbers small enough to check by hand |
| **The waste, and the better idea** | Where the improvement comes from |
| 🧠 **Why it works** | ⭐ The **invariant** and a short argument, the part that lets you answer "how do you know?" |
| **A trace or a drawing, then the code** | Kotlin that was compiled, with comments where a decision is made. Most blocks stand alone; a few reuse a type such as `TreeNode` and say so |
| ⏱️ **Complexity** | Time *and* memory, each with its reason |
| **When it does not work** | The condition that must hold, what to use otherwise, and the usual mistakes (🐛, ⚠️) |
| 🎯 🎤 🏭 📖 | Where they help: how to recognise the technique, follow-up questions with answers, real systems that use it, optional links |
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

### The three "spine" chapters

Three chapters are not about any single algorithm — they are the connective tissue,
and they are the ones to re-read most often:

- **[02 · Problem-Solving Framework](02-problem-solving-framework.md)** — the method
  you run on *every* problem, from reading the statement to the final test.
- **[21 · Pattern Recognition](21-pattern-recognition.md)** — the decision engine
  that maps problem signals to tools. This is the file to reach for when you are
  staring at a problem with no idea where to start; it also shows five such problems being solved, wrong turns included.
- **[22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md)** — the
  week-by-week schedule, the curated problem list, and the spaced-repetition system.

---

## 5. Reading order

### If you are starting from zero

Follow [the one path in the README](README.md#-suggested-paths). It is the numeric order
with two changes: read the opening of
[15 · Recursion](15-recursion-and-backtracking.md) before
[11 · Trees](11-trees-and-bst.md), and leave
[14 · Advanced Graphs](14-graphs-advanced.md) until after
[20 · Advanced Data Structures](20-advanced-data-structures.md), whose Union-Find it
uses. In that order no chapter relies on one you have not read.

Start a [solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) in week one, and begin the problem
schedule in chapter 22 when you reach chapter 04; its
[24-week plan](22-study-plan-and-problem-sets.md#plan-c--24-weeks-from-zero) is this path with dates. Your first week can be this chapter, sections 1–2 of
[01](01-interview-landscape.md), the first worked example and six steps in
[02](02-problem-solving-framework.md), and sections 1–4 of
[03](03-complexity-analysis.md). Every chapter from 02 to 20 says where a first reading can stop.

If you already know the basics, one of the shorter paths below may fit better.

### Path A — "I'm rusty, I have ~3 months"

```mermaid
flowchart TD
    S["00 Orientation"] --> P["22 Study plan<br/>start in week one"]
    P --> F["01–03<br/>landscape · framework · complexity"]
    F --> T1["04 Arrays · 05 Hashing<br/>06 Two Pointers · 07 Binary Search"]
    T1 --> T2["08 Sorting · 09 Stacks<br/>10 Linked Lists"]
    T2 --> T3["15 first part: Recursion<br/>11 Trees · 12 Heaps"]
    T3 --> T4["13 Graph Fundamentals"]
    T4 --> T5["15 Backtracking · 16 Greedy"]
    T5 --> T6["17 Dynamic Programming"]
    T6 --> T7["18 Bits · 19 Math<br/>20 Trie · Union-Find"]
    T7 --> R["21 Patterns · 23 Playbook<br/>+ mock interviews"]
    T7 -.-> O["Optional by target<br/>specialist parts of 20<br/>14 Advanced Graphs"]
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
4. [23 · Interview Playbook](23-mock-interview-playbook.md) + 4 real mocks.

[Plan A in chapter 22](22-study-plan-and-problem-sets.md#plan-a--the-4-week-sprint-already-strong-interview-in-a-month) spreads this over the four weeks.

### Path C — "I can solve medium problems but not hard ones"

- **Find the gap first:** open [17 · Dynamic Programming](17-dynamic-programming.md) and use [21 · Pattern Recognition](21-pattern-recognition.md) plus your [solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) to see which part you keep missing.
- **Add advanced structures selectively:** study [14 · Advanced Graphs](14-graphs-advanced.md) or specialist [20 · Advanced Data Structures](20-advanced-data-structures.md) only when your target questions point there.
- **Practise combining tools:** a hard problem is usually two familiar tools plus one observation that is not obvious, so combining them is the skill to train.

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
  language, and Kotlin is often accepted.
- Confirm with your recruiter anyway. A small number of teams and platforms still
  list a fixed set (usually Java / C++ / Python / Go / JavaScript). Knowing enough
  Java to translate on the spot is cheap insurance.
- Kotlin's real interview advantages: `IntArray`, which stores plain numbers without
  *boxing* them (wrapping each one in an object), `ArrayDeque` in the standard library,
  destructuring, `data class` for free `equals`/`hashCode` map keys, and
  concise collection operations.
- Kotlin's real interview traps — all covered in
  [25 · Kotlin Toolkit](25-kotlin-toolkit.md): bitwise operators are spelled as
  words, `and`/`or`/`xor` (exclusive-or: `1` where the two inputs
  differ)/`shl`/`ushr`, not `&`/`|`/`^`/`<<`/`>>>`; `%` can return
  a **negative** result when the left side is negative (`-7 % 3` is `-1`); `Array<Int>` silently boxes; and nullability makes pointer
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

*Last, here is what you can and cannot rely on in the chapters that follow.*

---

## 7. Honesty policy

- **No fabricated interview questions.** Nothing here is presented as a leaked or confirmed question from any company. Where a question shape is genuinely common, it's described as *"a classic phone-screen shape"* or *"commonly reported"* — never as insider information.
- **Company sections are hedged.** A company's **loop** — the full sequence of rounds it puts you through — along with round counts and rubrics, changes by team, level, location and year. [01 · Interview Landscape](01-interview-landscape.md) says what is broadly true and flags what varies.
- **Complexities include the awkward cases** — amortised bounds (the average cost per operation across a long run, when one occasional operation is expensive), adversarial worst cases, and hidden constants. Where a common assumption is wrong (for example, that `IntArray.sort()` and `sortedBy` use the same algorithm), it is called out.
- **Topics that are rarely asked are labelled as such.** [Max-flow](14-graphs-advanced.md) and [advanced string/range-query structures](20-advanced-data-structures.md) are covered—with an honest note that they are largely competitive-programming territory, so you can defer them without anxiety.
- **Problem numbers are only given when reliable.** Where a number is uncertain, the title is used alone. A wrong number costs you more than a missing one.

---

## Check yourself

Try these on paper before opening the answers.

1. Trace the walkthrough's method on `[1, 3, 4, 6, 9]` with target `9`. Which position is
   discarded at each step, and why?
2. The array `[5, 1, 4]` is not sorted. Run the same method with target `5`. What does it
   return, and which sentence of the safety argument stopped being true?
3. The brute force on 1,000 entries checks 499,500 pairs. About how many would it check
   on 2,000 entries? What about the two-pointer method?
4. You solved a problem on Monday after reading the solution. What has to happen before
   you count it as learned?

<details>
<summary><b>Answers</b></summary>

1. `1 + 9 = 10` is too large. `1` is the smallest partner, so position 4 (`9`) goes.
   `1 + 6 = 7` is too small and `6` is now the largest partner, so position 0 goes.
   `3 + 6 = 9` is a match: return `[1, 3]`.
2. `5 + 4 = 9` is too large, so `right` moves to `1`. `5 + 1 = 6` is still too large, so
   `right` moves again and the positions meet: it returns `[-1, -1]`. But `1 + 4 = 5` is an
   answer. The step that failed is "`left` holds the smallest remaining value". In an
   unsorted array the left end is not the smallest, so discarding `4` was not justified.
3. `2000 × 1999 / 2 = 1,999,000`, about four times as many for twice the input. The
   two-pointer method goes from at most 999 steps to at most 1,999, about twice as many.
4. You re-implement it from a blank file, write the one-sentence lesson, and later solve it
   again unaided: after 3 days, a week, and a month. Recognising the solution is not
   evidence that you can produce it.

</details>

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | [AlgoMonster #42](https://algo.monster/liteproblems/42) | Hard | Named example — the kind of title nobody needs to have memorised |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | 🧩 Worked — learning-loop walkthrough (zero-based paraphrase, opposite-direction two pointers) |

---

You can now work one problem from brute force to a checked solution, and you know how to
make the lesson stick.

➡️ **Next:** read sections 1–2 of
**[01 · The Interview Landscape](01-interview-landscape.md)** to see how that work is
graded, or go straight to
**[02 · The Problem-Solving Framework](02-problem-solving-framework.md)** if you are not
interviewing soon. The rest of 01 can wait until you have an interview date.

Either way, set up the solve log from **[22 · Study Plan & Problem Sets](22-study-plan-and-problem-sets.md)**
in week one. The learning loop only works if something reminds you to come back.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| — | [README](README.md) | [01 · The Interview Landscape](01-interview-landscape.md) |

