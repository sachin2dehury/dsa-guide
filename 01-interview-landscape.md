# 01 · The Interview Landscape

> **What happens between applying and an offer, how coding rounds are graded, and what
> large companies say about their own process.** The algorithms are the same everywhere;
> what differs is the format, the tools you may use, and the emphasis.

Picture two candidates solving the same array problem. The first types silently for
twenty minutes, produces the fastest possible solution, and says "done". The second
starts with a slow method, explains what it wastes, improves it, finds a mistake in her
own code while tracing an example, and fixes it. The interviewer now has to fill in a
form with evidence about each candidate. For the first there is one thing to write. For
the second there are six. This chapter is about knowing what goes on that form.

Two words you will meet throughout: a **loop** is the full set of rounds one candidate
goes through, and a **rubric** is the scoring sheet an interviewer fills in afterwards.

**First reading:** sections 1 and 2. Come back for sections 3–7 when you are choosing
companies or have an interview date.

> ⚠️ **Process details change.** They vary by team, level, location and year. The notes
> with official links were read on **27 December 2026**. Statements without a link are a
> preparation model based on commonly reported experience, not a promise. **Your
> recruiter is the authoritative source** for your exact rounds, allowed languages,
> tools and timing.

**In this chapter:**
[The generic loop](#1-the-generic-loop) ·
[The four scoring axes](#2-the-four-scoring-axes) ·
[Round walkthrough](#a-scenario-based-coding-round) ·
[Decode example](#worked-question-decoding-example) ·
[Company by company](#3-company-by-company) ·
[Android roles](#if-you-are-interviewing-as-an-android-engineer) ·
[Levels](#4-levels-change-everything) ·
[What is actually tested](#5-what-topics-actually-show-up) ·
[Online assessments](#6-online-assessments-and-ai-assisted-rounds) ·
[What this means for prep](#7-what-this-means-for-your-prep) ·
[Check yourself](#check-yourself)

---

## 1. The generic loop

Many processes contain some of these stages, but the order and mix are
role-dependent:

```mermaid
flowchart LR
    A["Application or<br/>recruiter conversation"] --> B["Role-specific assessment<br/>(optional)"]
    B --> C["Interview conversations<br/>mix varies by role"]
    C --> D["Decision or<br/>panel debrief"]
    D --> E["Team placement / offer<br/>when applicable"]
```

A software-engineering process may draw from these components:

| Possible component | What it may assess | What to confirm |
|---|---|---|
| **Coding / DSA** (data structures and algorithms) | Problem solving, implementation, testing | Number, duration, language, editor, and allowed tools |
| **System or product design** | Trade-offs, scale, interfaces, judgement — how a whole service fits together, not one function | Expected scope and role level |
| **Behavioural / values** | Past evidence, collaboration, decisions — questions about how you have actually worked, not about code | Competencies or values named in recruiter material |
| **Domain / deep-dive** | Mobile, machine learning (ML), security, language, or another specialty | Topics and depth for this exact role |

**How long it takes.** Google says roughly 6–8 weeks is typical once interviews for a role have started
([How we hire](https://www.google.com/about/careers/applications/how-we-hire/)). Meta gives no
figure: it says timelines vary with the role and with everyone's availability, and that your recruiter can
tell you what to expect ([hiring process](https://www.metacareers.com/hiring-process/)).
Both were read on 27 December 2026. Two practical consequences: apply to the companies
you care about within a few weeks of each other if you want offers to overlap, and do not
wait until you feel ready before applying to a process that takes two months.

**After the last round.** Either a panel or the hiring manager reviews the written
feedback. The result can be an offer, a rejection, an extra round to settle a doubt, or an
offer at a lower level than you interviewed for. Some companies then match you to a team
separately. Ask three questions early: who decides, whether team matching comes before or
after the decision, and how long you must wait before applying again. For its mid-level engineer (SDE II)
assessment, for example, Amazon suggests re-applying in six months
([source](https://amazon.jobs/content/en/how-we-hire/sde-ii-oa-prep), read 27 December
2026).

> 💡 When interviewers submit written feedback or join a **debrief** — the meeting
> where interviewers compare notes before a decision — legible reasoning is easier to
> evaluate than a silently produced answer. Ask your recruiter how the decision
> process works instead of assuming a committee model.

Use this model in three steps:

1. Ask the recruiter which stages actually apply to your role.
2. Write one line per round: format, duration, tools, topics, and expected output.
3. Choose the matching practice mode from
   [section 7](#choose-the-practice-mode-that-matches-the-next-round).

The output is a one-page **loop map**. For example, "one 45-minute interactive
coding round in Kotlin" maps to the
[scenario below](#a-scenario-based-coding-round); the expected practice outcome is
a complete, explained solution with self-run tests. Do not prepare from the generic
diagram as if every box were guaranteed.

> 📖 **Go deeper:** [22 · three concrete plans](22-study-plan-and-problem-sets.md#3-three-concrete-plans) ·
> [23 · the 45-minute clock](23-mock-interview-playbook.md#1-the-45-minute-clock)

---

## 2. The four scoring axes

Most coding rounds are graded on something close to these four axes. Meta's published
[full-loop guide](https://d3no4ktch0fdq4.cloudfront.net/public/course/files/Meta_SWE_full_loop_guide.pdf)
(the file is dated July 2024) names exactly these: communication, problem solving,
coding, and verification. Other companies use other names and weights. Knowing the axes
tells you what evidence to show.

> 🌍 **Real-world analogy.** A driving-test score sheet. The examiner does not record
> one overall impression; observation, control and signalling are marked separately,
> so you can drive smoothly for forty minutes and still fail because you never checked
> a mirror. A four-axis interview rubric behaves the same way: one empty column can
> sink an otherwise good drive.

| Axis | The question being answered | How you win it |
|------|------------------------------|----------------|
| **Problem solving** | Can you get from an ambiguous statement to a correct approach — and reason about trade-offs? | Clarify first. State the brute force. Name the step that wastes the most work. Say why your improvement is safe. |
| **Coding** | Is the implementation correct, clean, and idiomatic? | Small functions, meaningful names, special cases handled at the top, no half-finished code |
| **Verification** | Do you find your own bugs? | Dry-run on a real example, out loud, *before* being asked |
| **Communication** | Could a colleague follow your reasoning? | Narrate continuously; check in before coding; state complexity unprompted |

Two of these four are not about algorithms at all. A correct solution can still be
hard to evaluate when **verification** and **communication** are missing.

```mermaid
flowchart TD
    A["Interview outcome"] --> B["Problem solving"]
    A --> C["Coding"]
    A --> D["Verification"]
    A --> E["Communication"]
    B --> B1["Clarify · brute force ·<br/>bottleneck · justify"]
    C --> C1["Correct · clean ·<br/>idiomatic · complete"]
    D --> D1["Own test cases ·<br/>dry run · edge cases"]
    E --> E1["Narrate · check in ·<br/>respond to hints"]
```

### Practice signals, not employer labels

A **signal** is a piece of evidence an interviewer could quote in written feedback —
"stated the invariant before coding" — rather than an overall feeling about you. The
bands below are for grading your own practice, not real employer verdicts.

| Signal | What it looks like |
|--------|--------------------|
| **Very strong evidence** | Efficient approach with a justification, complete code, self-caught bug, useful follow-up discussion, clear narration |
| **Solid evidence** | Correct or near-correct approach, minor recovery with a nudge, understandable communication |
| **Weak evidence** | Several hints needed, incomplete or buggy code, uncertain complexity |
| **Insufficient evidence** | Silent jump to code, unrecovered wrong approach, no meaningful verification |

⚠️ Notice that **"needed hints"** is not automatically fatal — *how* you take a hint
is itself a signal. Incorporating a hint gracefully and quickly reads as
coachability. Arguing with it reads badly.

> 📖 **Go deeper:** [23 · how verdicts are graded](23-mock-interview-playbook.md#7-the-rubrics) ·
> [23 · thinking out loud](23-mock-interview-playbook.md#2-thinking-out-loud) ·
> [23 · testing without a compiler](23-mock-interview-playbook.md#5-testing-without-a-compiler)

### A scenario-based coding round

This is an **illustrative 45-minute round**, not a fixed company script. A real
round may be shorter, contain two questions, emphasise debugging, or allow tools.
Confirm the format with the recruiter, then practise the same decision sequence
inside that format.

```mermaid
flowchart LR
    A["0–5 min<br/>decode"] --> B["5–10 min<br/>compare approaches"]
    B --> C["10–15 min<br/>walk through invariant"]
    C --> D["15–32 min<br/>implement in Kotlin"]
    D --> E["32–39 min<br/>dry-run + edge cases"]
    E --> F["39–45 min<br/>complexity + follow-up"]
    E -->|bug found| D
```

| Stage | Candidate action | Observable checkpoint |
|---|---|---|
| **Decode** | Restate inputs/output; ask about scale, guarantees, mutability, and invalid input | Interviewer confirms the model of the problem |
| **Compare** | Give brute force, identify its repeated work, then compare one or two upgrades | A chosen approach with explicit trade-offs |
| **Walk through** | Trace a small example and name the invariant | Both people agree pointer/state transitions are legal |
| **Implement** | Write complete Kotlin in small testable pieces while narrating decisions | No unexplained leap from idea to code |
| **Verify** | Test normal, boundary, duplicate/empty, and adversarial cases | Candidate finds mistakes before declaring done |
| **Follow-up** | Re-decode the changed constraint rather than patching blindly | Revised approach and complexity, even if code is not required |

The next example shows the middle of such a round on a real problem.

### Worked question-decoding example

**Paraphrased problem.** Given non-negative task costs
`[2, 1, 1, 3, 1]` and budget `5`, return the maximum length of a contiguous segment
whose total cost is at most `5`. The expected result is `3`: for example,
`[2, 1, 1]` totals `4`, and no length-4 segment fits. Assume up to `200_000`
elements.

#### Decode before naming a pattern

| Signal | What is known | Direction |
|---|---|---|
| **Given** | An array of non-negative values and a budget | Taking in another cost never lowers the total |
| **Asked** | Maximum **length**, not the segment itself | Track the best length; reconstruction is unnecessary |
| **Constraint** | `n ≤ 200_000` | Checking every pair of ends is too slow; aim for work that grows about in step with `n` |
| **Guarantee** | Values are non-negative | Shrinking from the left cannot increase the sum |
| **Hidden clue** | Contiguous + budget + totals that never fall as you extend | One stretch can be adjusted instead of rebuilt |
| **Verification target** | Empty input, one oversized value, zeros, exact-budget windows | These cases challenge update/shrink order |

If negative costs were allowed, the method below would be wrong: an over-budget stretch
could come back under budget by including a negative cost. That is why "non-negative" is
worth confirming aloud.

#### Start slow, then find the repeated work

The direct method fixes a starting task and keeps adding costs until the budget breaks,
then does the same from the next start:

```text
start 0:  2, 2+1=3, 3+1=4, 4+3=7 ✗     best length 3
start 1:     1,     1+1=2, 2+3=5, 5+1=6 ✗   best length 3
start 2:            1,     1+3=4, 4+1=5     length 3
...
```

It is correct, and it is `O(n²)`: 200,000 starts, each possibly walking to the end, is
about 20 billion additions.

Look at the first two rows. Row 0 already added `1 + 1 + 3` on its way to 7. Row 1 adds
the same three numbers again from nothing. All that changed is that the `2` left. So
instead of starting over, subtract the `2` from 7 and carry on from 5.

That gives a stretch of the array with two moving ends, called a **sliding window**: the
right end takes in one new task, and the left end lets go of tasks while the total is over
budget. If one task alone is over budget, the left end moves past it
and the window is empty for a moment. The right end never needs to move back. If a window starting at task 0 is
already over budget, adding more tasks cannot fix it, because no cost is negative.

| Approach | Time | Extra memory | What you would say about it |
|---|---:|---:|---|
| Every start, adding forward | `O(n²)` | fixed | "Correct baseline, too slow at 200,000" |
| Store running totals, then search them for each start ([chapters 04](04-arrays-and-strings.md) and [07](07-binary-search.md)) | `O(n log n)` | `O(n)` | "Fast enough, but uses memory I do not need" |
| Sliding window ([chapter 06](06-two-pointers-and-sliding-window.md)) | `O(n)` | fixed | "Each end moves right at most `n` times" |

#### Walk through the chosen invariant

The **invariant**, the statement that is true after every step: `left..right` is the
longest stretch ending at `right` whose total is at most `5`, and `best` is the longest
such length so far. (The budget is assumed not to be negative, so an empty window always fits.)

1. Start `left = 0`, `sum = 0`, and `best = 0`.
2. Move `right` one step and add that value to `sum`.
3. While `sum > 5`, subtract `costs[left]` and increment `left`.
4. The window is now valid; update `best` with `right - left + 1`.
5. Continue until `right` reaches the end, then return `best`.

| Add index/value | Sum before shrink | Shrink action | Valid window | `best` |
|---|---:|---|---|---:|
| `0 / 2` | 2 | None | `[2]` | 1 |
| `1 / 1` | 3 | None | `[2, 1]` | 2 |
| `2 / 1` | 4 | None | `[2, 1, 1]` | 3 |
| `3 / 3` | 7 | Remove `2` | `[1, 1, 3]`, sum 5 | 3 |
| `4 / 1` | 6 | Remove first `1` | `[1, 3, 1]`, sum 5 | 3 |

**Round checkpoint:** before coding, say why both pointers move only forward.
Then write it:

```kotlin
fun longestWithinBudget(costs: IntArray, budget: Long): Int {
    var left = 0
    var sum = 0L
    var best = 0
    for (right in costs.indices) {
        sum += costs[right]
        while (sum > budget && left <= right) sum -= costs[left++]
        best = maxOf(best, right - left + 1)
    }
    return best
}
```

After coding, dry-run `[6] → 0`, `[0, 0, 0] → 3`, and the worked input `→ 3`;
then state `O(n)` time and `O(1)` extra space.

Suppose that, during that dry run, you notice you had written the `best` line above the
`while`, so an over-budget stretch was being counted. Say so, move the line, and re-run
the failing case. Finding your own mistake is evidence for the *verification* axis;
hiding it or waiting for a hint is not.

**Pitfalls:** update `best` only after the window is valid; use `Long` for `sum`
when costs may overflow `Int`; and reject this exact method if negative values are
allowed. The [two-pointers chapter](06-two-pointers-and-sliding-window.md) explains
the monotonicity requirement and alternatives.

*If you are reading the guide in order, this is the place to stop: go on to
[02 · The Problem-Solving Framework](02-problem-solving-framework.md) and return when you have a
company in mind.*

---

## 3. Company by company

Use the profiles below as **practice overlays**, not guaranteed process
descriptions. Even within one company, two teams may use different round counts,
question styles, and tools. Recalibrate from recruiter guidance.

The biggest current difference is not about algorithms. As of 27 December 2026, **Google
says AI tools are not permitted in its interviews, while Meta says many of its interviews
include a built-in AI assistant that candidates are expected to use.** Preparing for one
in the other's style would be a mistake, so confirm the rule before every interview.

### 🔵 Google

Google's [How we hire](https://www.google.com/about/careers/applications/how-we-hire/)
page, read on 27 December 2026, says the process typically takes 6–8 weeks once interviews for a role have started. It can include
a workstyle questionnaire (the Google Hiring Assessment), a coding exercise, one or two
recruiter conversations, sometimes project work, and then a panel of interviews by video
or in person. Every candidate for a role is assessed with the same rubrics, questions are
open-ended, and brainteasers are not used. It also states that AI tools are not permitted
during interviews, and Google's
[interview tips](https://www.google.com/about/careers/applications/interview-tips/) say the same
of Google Search.

Follow-up questions commonly change the problem: the input becomes a stream, the values
may be as large as `10⁹`, or no extra memory is allowed. **Prepare differently** by
practising short correctness arguments, and by re-reading the changed problem from the
beginning instead of patching the first solution.

### 🔷 Meta

Meta describes a recruiter conversation, an initial interview, and then a series of further interviews. Its
[hiring-process page](https://www.metacareers.com/hiring-process/), read on 27 December
2026, says that many technical interviews now include an AI assistant inside the CoderPad
editor, that candidates are expected to use it, that no outside AI tools are allowed, and
that the AI coding interview supports Kotlin among other languages. Design interviews also run in CoderPad,
with diagrams written as Mermaid text. The page says elsewhere that the assistant is part of *select* roles, so
ask whether yours is one. It advises being
comfortable reading, debugging and building on existing code. Candidates get role-specific
material and a practice session in their Career Profile.

The older [full-loop guide](https://d3no4ktch0fdq4.cloudfront.net/public/course/files/Meta_SWE_full_loop_guide.pdf)
(file dated July 2024) describes 4–6 conversations of about 45 minutes across coding,
design and behavioural areas. For its traditional coding interview it says to expect about
two problems in roughly 40 minutes, that the interviewer will not compile your code, and
that Meta does not ask dynamic-programming questions. That advice is over two years old
and the format has since changed, so treat it as background and let your current material
decide. **Prepare differently** by practising both styles: two short problems without
running code, and extending an unfamiliar codebase with an assistant whose output you check.

### 🟠 Amazon

For SDE II, Amazon's
[online assessment page](https://amazon.jobs/content/en/how-we-hire/sde-ii-oa-prep), read
on 27 December 2026, says everyone completes an **online assessment (OA)** within seven days of the date it was sent. It has two coding questions in 90 minutes, a system-design section
of about 15 minutes, a work-styles section of about 10 minutes, and an optional survey.
Coding is the only timed part, answers must be real code rather than pseudocode, and the
page suggests practising in HackerRank. Other roles can differ.

Later rounds are known for asking about past work against the company's published
[Leadership Principles](https://www.amazon.jobs/content/en/our-workplace/leadership-principles).
**Prepare differently** by having concise examples ready in STAR form (situation, task,
action, result), as shown in [23 · Interview Playbook](23-mock-interview-playbook.md).

### 🟩 Microsoft

[Microsoft's interview tips](https://careers.microsoft.com/v2/global/en/hiring-tips/interview-tips.html),
read on 27 December 2026, say the steps vary by role: you may meet potential teammates and
colleagues from other functions, and some roles include coding exercises, a portfolio
review, or other work samples. Its
[candidate code of conduct](https://careers.microsoft.com/v2/global/en/hiring-tips) says to
show your own skills without outside help, including AI, unless it is explicitly allowed.
**Prepare differently** by reading the job description closely and asking the recruiter
which of those formats apply.

### 🍎 Apple and 🔴 Netflix

I did not find a current official page describing either company's engineering loop, so
these are commonly reported patterns only.

**Apple** hiring is usually described as team-driven, with questions that mix data
structures with depth in the team's area, such as memory, concurrency or a specific
platform. Prepare to defend technical decisions on your own past projects in detail.

**Netflix** is usually described as hiring mostly experienced engineers, with practical
problems and real weight on its published culture. Prepare examples that show judgement
and independence as carefully as you prepare problem-solving.

### Others worth calibrating for

| Company/type | Shape | Note |
|---|---|---|
| **Implementation-heavy product roles** | May combine DSA with multi-stage practical coding or API-shaped tasks | Confirm whether the output is an algorithm, working program, or code change |
| **Values-led processes** | May combine technical work with structured behavioural evidence | Prepare examples for the competencies named in the role material |
| **Databricks, Snowflake, quant/HFT** | Deeper algorithmic + performance/systems focus | Quant and high-frequency-trading (HFT) shops go far deeper into math/probability — see [19 · Math](19-math-and-number-theory.md) |
| **Product roles using competitive OAs** | May emphasise fast implementation and hidden tests before interviews | Use [24 · Competitive Programming](24-competitive-programming.md) when the invitation confirms this format |
| **High-volume hiring** | May include aptitude, basic coding, projects, or role checks | Follow the invitation instead of assuming a lower or higher algorithmic bar |

> 📖 **Go deeper:** [23 · company by company](23-mock-interview-playbook.md#8-company-by-company) ·
> [Levels, below](#4-levels-change-everything)

### If you are interviewing as an Android engineer

A mobile role normally keeps one or more ordinary DSA rounds, which is what this guide
prepares you for, and adds rounds this guide does not cover. Commonly reported ones are
below; ask which apply.

- **Platform knowledge.** Activity and process lifecycle, what survives a rotation or a
  process death, coroutines and cancellation, Compose recomposition, memory leaks, and
  how you would find the cause of a slow screen.
- **Mobile system design.** For example "design the feed screen of a social app". The
  interesting parts are not servers: they are paging, caching on the device, behaviour
  when offline, syncing conflicting edits, battery and data use, and rolling out a change
  to devices you cannot update instantly.
- **Practical coding**, often called *machine coding* in India: build a small working
  feature in 60–120 minutes, judged on structure and working behaviour rather than on an
  algorithm.

DSA still appears inside these. An image cache with a size limit is a variation on the
least-recently-used cache in [chapter 05](05-hashing.md), with entries weighed by bytes. "At
most 10 requests in any minute" can be a [sliding window](06-two-pointers-and-sliding-window.md)
over request times. Working out an order in which to initialise app components that depend on
each other is a [topological sort](13-graphs-fundamentals.md) of the dependency graph. Being able
to point at the structure inside a familiar feature joins the two halves of your preparation.

---

## 4. Levels change everything

Companies number their engineering levels. The labels below are rough equivalents that
candidates commonly use, not official ones. Your target level decides how much of the
loop is coding.

| Level | Google | Meta | Amazon | What changes |
|-------|--------|------|--------|--------------|
| **Entry** | L3 | E3 | SDE-I | Fundamentals and learning potential often matter; the round mix still varies |
| **Mid** | L4 | E4 | SDE-II | Coding may be joined by design, ownership, or domain evaluation |
| **Senior** | L5 | E5 | SDE-III | Architecture, judgement, and influence usually carry more weight |
| **Staff+** | L6+ | E6+ | Principal | Cross-team design and organisational impact often become central |

Coding rounds do not disappear for senior candidates. What usually changes is that a
correct solution is taken for granted, and that weak design or project-depth rounds can
lower the level you are offered even when coding went well. So list the confirmed rounds,
mark the one you would fail today, and spend most of your time there.

> 📖 **Go deeper:** [22 · milestones and self-assessment](22-study-plan-and-problem-sets.md#6-milestones-and-self-assessment) ·
> [levels.fyi](https://www.levels.fyi/)

---

## 5. What topics actually show up

This is a default study order for coding rounds, not a measured frequency table; nobody
outside the companies has reliable numbers. Read the tiers as a queue. The names are
links to later chapters, so you are not expected to recognise them yet.

| Tier | Topics | Why |
|------|--------|-----|
| **🔥 Core first** | [Arrays & strings](04-arrays-and-strings.md), [hashing](05-hashing.md), [two pointers & sliding window](06-two-pointers-and-sliding-window.md), [binary search](07-binary-search.md), [trees & binary search trees (BST)](11-trees-and-bst.md), [graphs BFS/DFS](13-graphs-fundamentals.md), [heaps](12-heaps-and-priority-queues.md), [sorting & intervals](08-sorting-and-intervals.md) | These patterns support many coding questions; fix weak foundations first |
| **⚡ Learn next** | [Dynamic programming](17-dynamic-programming.md), [recursion & backtracking](15-recursion-and-backtracking.md), [monotonic stack](09-stacks-and-queues.md), [greedy](16-greedy.md), [linked lists](10-linked-lists.md), [tries & union-find](20-advanced-data-structures.md) | Add after the core or earlier when the target material calls for them |
| **📘 Target-dependent** | [Dijkstra and minimum spanning trees (MST)](14-graphs-advanced.md), [topological sort](13-graphs-fundamentals.md), [bit manipulation](18-bit-manipulation.md), [math & combinatorics](19-math-and-number-theory.md), [least-recently-used and least-frequently-used (LRU/LFU) cache design](20-advanced-data-structures.md) | Prioritise from recruiter guidance, role domain, and observed practice gaps |
| **🧪 Specialist** | [Segment/Fenwick trees](20-advanced-data-structures.md), [max-flow](14-graphs-advanced.md), [advanced string structures](20-advanced-data-structures.md), [offline range-query techniques](20-advanced-data-structures.md), [heavy number theory](19-math-and-number-theory.md) | Mostly useful for competitive programming or specialist targets; defer unless needed |

> ⚠️ **Do not start with dynamic programming (DP).** It feels like the "serious" topic,
> but it builds on recursion and on recognising repeated work, and the core tier comes up
> in more kinds of question. Fix the first tier before opening
> [chapter 17](17-dynamic-programming.md).

> 📖 **Go deeper:** [22 · the ~150-problem core set](22-study-plan-and-problem-sets.md#5-the-150-problem-core-set) ·
> [21 · Pattern Recognition](21-pattern-recognition.md) ·
> [NeetCode roadmap](https://neetcode.io/roadmap)

---

## 6. Online assessments and AI-assisted rounds

An OA may combine coding, design, work-style, writing, or other components. Before
preparing, confirm **components, scoring, result visibility, resubmission rules,
proctoring, timing, and allowed tools**. The comparison below describes only a
**coding-only OA segment**:

| Interactive coding round | Coding-only OA segment |
|---|---|
| A human may clarify or give hints | Usually no live clarification |
| Reasoning and code may both be evaluated | Automated tests may dominate, but scoring varies |
| Timing and question count come from the invitation | Timing and question count come from the invitation |
| You can explain assumptions | You must encode assumptions correctly or follow the provided specification |
| Feedback can be conversational | Result visibility and resubmission rules vary |

**Implications:** for a coding-only OA segment you need implementation speed,
edge-case discipline, and comfort reading constraints to infer the intended
complexity ([21 · Pattern
Recognition](21-pattern-recognition.md) has that table).

Contest practice — LeetCode weeklies, Codeforces Div. 3/4 — is directly useful here
in a way it is not for **onsites** (the live, interviewer-led rounds, whether or not
they happen in a building). See
[24 · Competitive Programming](24-competitive-programming.md).

#### A simple OA execution loop

Use this only after confirming the platform, duration, input format, and whether
you may switch between questions.

1. Scan every problem and note the likely complexity from its constraints.
2. Start with the highest-confidence problem, not automatically problem 1.
3. Implement the simplest approach that meets the bound.
4. Test samples, minimum input, maximum-shaped input, duplicates, and overflow.
5. Submit, read the result carefully, and spend remaining time on the next problem
   or a targeted fix.

**Example:** suppose the confirmed assessment has two problems in 75 minutes. You
classify one as a familiar `O(n)` array problem and the other as uncertain graph
work, so you finish and test the array problem first. The expected checkpoint is
one robust submission before taking risk on the second—not two half-written
solutions.

Unlike an interactive round, there may be no hint or partial credit for an idea; the
main pitfalls are over-investing in one problem, trusting samples, and ignoring
input/overflow details. [Chapter 24](24-competitive-programming.md) teaches timed
implementation, contest strategy, stress testing, and Kotlin I/O.

> 📖 **Go deeper:** [22 · timed practice and mock cadence](22-study-plan-and-problem-sets.md#8-timed-practice-and-mock-cadence) ·
> [24 · Competitive Programming](24-competitive-programming.md) ·
> [Codeforces](https://codeforces.com/)

**AI-assisted rounds** put an AI assistant in the interview editor and may allow or require you
to use it. Meta confirms them on its own site and Google forbids AI tools ([details in section
3](#3-company-by-company)), so ask whether the tool is required, optional or forbidden, and whether you can run code.
Where a round includes an assistant, your
ability to direct and check it becomes part of what is assessed.

Use this beginner workflow only when the tool is explicitly allowed:

1. Restate the task and decide the approach yourself.
2. Ask for one bounded output, such as a helper or test list—not "solve everything."
3. Read every generated line and compare it with your invariant.
4. Run normal, boundary, and adversarial tests, or trace them by hand if running code is not possible.
5. Correct the code yourself and explain the final complexity.

**Example:** if generated Kotlin stores a potentially large running total in
`Int`, identify the overflow risk, change it to `Long`, and test near the numeric
limit. The expected outcome is owned, verified code—not a successful-looking tool
response.

Compared with an unaided round, the algorithmic bar does not disappear; the added
pitfall is trusting output you cannot defend. The general verification contract is in
[23 · Interview Playbook](23-mock-interview-playbook.md#5-testing-without-a-compiler).

---

## 7. What this means for your prep

```mermaid
flowchart TD
    A["Recruiter + role material"] --> B["Build the confirmed<br/>round/component map"]
    B --> C["Keep the universal core<br/>problem solving · code<br/>verification · communication"]
    B --> D["Add the role overlay<br/>design · domain · work style<br/>or work sample"]
    C --> E["Choose matching<br/>practice modes"]
    D --> E
    E --> F["Recheck when the<br/>schedule or instructions change"]
```

**The universal core — do this regardless of target:**

1. **Work through the core-first topics** until you can solve new problems with them.
2. **Run the framework in [02](02-problem-solving-framework.md) on every problem**,
   so the process is muscle memory by interview day.
3. **Narrate out loud from day one** using the scripts and examples in
   [23 · Interview Playbook](23-mock-interview-playbook.md).
4. **Always dry-run your own code** with the verification workflow in
   [chapter 23](23-mock-interview-playbook.md).
5. **Always state complexity** using the derivation method in
   [03 · Complexity Analysis](03-complexity-analysis.md).

> 📖 **Go deeper:** [22 · the solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) ·
> [interviewing.io](https://interviewing.io/) · [Pramp](https://www.pramp.com/) (its sessions now run on Aced Practice)

**The company-specific overlay:**

| If you're targeting… | Add this |
|---|---|
| Google | Short [correctness arguments](02-problem-solving-framework.md); follow-ups that change a constraint; no AI tools |
| Meta | Both formats: narrated coding without running it, and working in an existing codebase with the built-in assistant |
| Amazon | Two timed questions in 90 minutes for the SDE II OA; use [chapter 23](23-mock-interview-playbook.md) for coding and STAR evidence |
| Microsoft/Apple | Maintainable [Kotlin](25-kotlin-toolkit.md) plus deep, honest résumé preparation from [chapter 23](23-mock-interview-playbook.md) |
| Indian product cos | [Contest/OA practice](24-competitive-programming.md) for faster raw implementation |
| Quant / HFT | [19 · Math](19-math-and-number-theory.md) probability & expectation, plus performance-aware coding |

### Choose the practice mode that matches the next round

The interactive DSA contract is the
[scenario in section 2](#a-scenario-based-coding-round); the OA contract and
AI-assisted contract are immediately above. Behavioural and résumé-depth workflows
live in [23 · Interview Playbook](23-mock-interview-playbook.md#9-behavioural-and-lp-prep).

System-design and specialist domain rounds are outside this DSA guide, so use the
recruiter's rubric and role-specific preparation material rather than guessing from
this table.

| Confirmed round format | Practise this way | Success checkpoint |
|---|---|---|
| One interactive coding problem | 45-minute narrated solve with clarification and follow-ups | Correct approach, complete code, self-run tests |
| Two short interactive problems | Two-medium timed set with a strict transition point | Both solutions explained and implemented without silent rushing |
| Coding-only OA segment | Plain editor, hidden-test mindset, full input parsing | Correct submission under the confirmed time and scoring rules |
| [Debugging / implementation round](23-mock-interview-playbook.md) | Read unfamiliar code, reproduce failure, patch surgically | Explain root cause and verify regression cases |
| AI-assisted round, if confirmed | Prompt, inspect, test, and revise generated code | You can defend every line and catch a seeded error |
| Domain or résumé deep-dive | Trace one project decision from requirements to trade-offs and outcome | Specific evidence, not rehearsed slogans |

Do not practise a rumoured company format at the expense of the format on your
actual calendar. Recruiter-confirmed information outranks every table in this
chapter.

---

## Check yourself

1. A recruiter writes: *"You'll have a 60-minute coding interview in CoderPad with our AI
   assistant enabled, a 45-minute mobile design conversation, and a 45-minute chat with the
   hiring manager about past projects."* Write the one-line practice plan for each round,
   and two questions you would send back.
2. In a mock, your friend solved the problem optimally in 15 minutes, said nothing while
   doing it, and answered "yes" when asked whether it was tested. Which axes have evidence?
3. In the budget example, someone replaces the costs with `[4, -3, 4]` and budget `4`. What
   does the sliding window return, and what is the right answer?

<details>
<summary><b>Answers</b></summary>

1. Coding: practise extending and debugging a small multi-file project with an assistant,
   reading every line it writes and running tests. Design: practise one mobile feature aloud,
   covering paging, caching and offline use. Hiring manager: prepare two projects in depth,
   including a decision you would now make differently. Good questions: "Is Kotlin available
   in that environment, and is there a practice session?" and "Is the design round about the
   app, the backend, or both?"
2. Problem solving and coding have some evidence: the answer exists and is efficient.
   Communication has almost none, and verification has only an unsupported "yes". The
   interviewer cannot tell a derived solution from a remembered one.
3. It returns 2. Reading `4` gives total 4, length 1; adding `-3` gives 1, length 2; adding
   `4` gives 5, which is over budget, so it drops the first `4`, leaving `[-3, 4]`, total 1,
   length 2. Here 2 happens to be correct. Change the array to `[5, -3, 2]`: reading `5` is
   over budget, so the window empties, and it ends with length 2, while the whole array totals
   4 and has length 3. One example that works is not evidence; the reason for the method
   ("adding more cannot fix an over-budget window") is false once values can be negative.

</details>

---

You can now say what each round is trying to observe and ask a recruiter the right
questions. What is missing is a routine for producing that evidence on a problem you have
never seen.

➡️ Next: **[02 · The Problem-Solving Framework](02-problem-solving-framework.md)** —
the method you run on every problem.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [00 · How to Use This Guide](00-how-to-use-this-guide.md) | [README](README.md) | [02 · Problem-Solving Framework](02-problem-solving-framework.md) |

