# 01 · The Interview Landscape

> **How interview processes commonly differ—and how to prepare.** The algorithms
> overlap; the *emphasis* may not. Recruiter-confirmed details should change how
> you practise, pace yourself, and prioritise weaknesses.

> 🧠 **Reframe:** Candidates often treat "FAANG interviews" as one uniform exam. In
> reality, an interview loop is a **multi-axis scorecard**: a silent optimal code dump
> can fail on verification and communication, while a narrated, well-tested progression
> from brute force to optimal passes comfortably.

**Where this fits:** Read after [00 · How to Use This Guide](00-how-to-use-this-guide.md) to map out your target company's rounds, then move to [02 · The Problem-Solving Framework](02-problem-solving-framework.md) to learn the step-by-step routine for each coding round.

> ⚠️ **Read this with appropriate scepticism.** Two words you will meet throughout: a
> **loop** is the full set of rounds one candidate goes through, and a **rubric** is the
> scoring sheet an interviewer fills in afterwards. Loop structure, round counts and
> rubric names vary by **team, level, location, req (job requisition) type and year** —
> and all of the big companies change their process.
>
> Everything below is a **preparation model**, assembled from public company guidance
> and recurring candidate reports—not a promise about your loop. **Your recruiter is
> the authoritative source**: ask for the exact rounds, allowed languages, platform,
> timing, and evaluation focus.
>
> Company-specific notes with official links were rechecked in **September 2026**;
> they can still change after that date.

**In this chapter:**
[The generic loop](#1-the-generic-loop) ·
[The four scoring axes](#2-the-four-scoring-axes) ·
[Round walkthrough](#a-scenario-based-coding-round) ·
[Decode example](#worked-question-decoding-example) ·
[Company by company](#3-company-by-company) ·
[Levels](#4-levels-change-everything) ·
[What is actually tested](#5-what-topics-actually-show-up) ·
[Online assessments](#6-online-assessments-and-ai-assisted-rounds) ·
[What this means for prep](#7-what-this-means-for-your-prep)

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
| **Domain / deep-dive** | Mobile, ML, security, language, or another specialty | Topics and depth for this exact role |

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

A useful coding-practice rubric uses these four axes. Several employer guides use
similar categories, but names and weights vary. Understanding the axes tells you
what evidence to practise showing.

> 🌍 **Real-world analogy.** A driving-test score sheet. The examiner does not record
> one overall impression; observation, control and signalling are marked separately,
> so you can drive smoothly for forty minutes and still fail because you never checked
> a mirror. A four-axis interview rubric behaves the same way: one empty column can
> sink an otherwise good drive.

| Axis | The question being answered | How you win it |
|------|------------------------------|----------------|
| **Problem solving** | Can you get from an ambiguous statement to a correct approach — and reason about trade-offs? | Clarify first. State a brute force. Name the bottleneck. Justify the optimisation. |
| **Coding** | Is the implementation correct, clean, and idiomatic? | Small functions, meaningful names, guard clauses, no half-finished code |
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

**Scenario.** The interviewer gives an array problem with one ambiguous guarantee.
You ask whether values are non-negative; they say yes. You first describe an
`O(n²)` enumeration, then explain that non-negativity makes window sums monotonic,
which permits a linear
[sliding window](06-two-pointers-and-sliding-window.md).

Halfway through the dry run you notice your code updates the answer before shrinking
an invalid window. You say so, move the update, and re-run the failing case. That
self-correction creates positive verification signal; hiding the bug or waiting for a
hint does not.

### Worked question-decoding example

**Paraphrased problem.** Given non-negative task costs
`[2, 1, 1, 3, 1]` and budget `5`, return the maximum length of a contiguous segment
whose total cost is at most `5`. The expected result is `3`: for example,
`[2, 1, 1]` totals `4`, and no length-4 segment fits. Assume up to `200_000`
elements.

#### Decode before naming a pattern

| Signal | What is known | Direction |
|---|---|---|
| **Given** | An array of non-negative values and a budget | Running sums only increase when the right edge expands |
| **Asked** | Maximum **length**, not the segment itself | Track the best length; reconstruction is unnecessary |
| **Constraint** | `n ≤ 200_000` | Reject `O(n²)`; target `O(n log n)` or `O(n)` |
| **Guarantee** | Values are non-negative | Shrinking from the left cannot increase the sum |
| **Hidden clue** | Contiguous + budget + monotonic sum | Sliding window is legal |
| **Verification target** | Empty input, one oversized value, zeros, exact-budget windows | These cases challenge update/shrink order |

If negative values were allowed, the same window rule would be unsafe: removing a
negative left value could increase the sum. The guarantee is not decoration; it is
the proof obligation.

#### Compare the plausible approaches

Open the canonical chapters when learning these methods:
[prefix sums](04-arrays-and-strings.md),
[binary search](07-binary-search.md), and
[sliding window](06-two-pointers-and-sliding-window.md).

Those chapters carry the full definitions, question signals, proofs, Kotlin
templates, complexity derivations, and failure cases; this chapter only applies them
to interview behaviour.

| Approach | Time | Space | Interview trade-off |
|---|---:|---:|---|
| Enumerate every start/end pair with a running sum | `O(n²)` | `O(1)` | Clear baseline, but too slow |
| [Prefix sums](04-arrays-and-strings.md) + [binary search](07-binary-search.md) per start | `O(n log n)` | `O(n)` | Valid because prefix sums are non-decreasing |
| [Sliding window](06-two-pointers-and-sliding-window.md) | `O(n)` | `O(1)` | Best: each boundary moves right at most `n` times |

#### Walk through the chosen invariant

Invariant: after shrinking, `[left, right]` is a valid window with sum at most `5`;
`best` is the longest valid window seen so far.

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
After coding, dry-run `[6] → 0`, `[0, 0, 0] → 3`, and the worked input `→ 3`;
then state `O(n)` time and `O(1)` extra space.

**Pitfalls:** update `best` only after the window is valid; use `Long` for `sum`
when costs may overflow `Int`; and reject this exact method if negative values are
allowed. The [two-pointers chapter](06-two-pointers-and-sliding-window.md) explains
the monotonicity requirement and alternatives.

---

## 3. Company by company

Use the profiles below as **practice overlays**, not guaranteed process
descriptions. Even within one company, two teams may use different round counts,
question styles, and tools. Recalibrate from recruiter guidance.

Read each card bottom-up if you are short of time: **Prepare differently** is the
only row you act on; the rows above it merely explain why.

### 🔵 Google

| | |
|---|---|
| **Loop** | The mix can include coding, behavioural, design, or role-specific conversations; confirm it with the recruiter |
| **Question style** | For algorithmic coding rounds, prepare for decomposition, comparison of approaches, and follow-up changes to constraints |
| **What they weight** | Clear reasoning on unfamiliar work, correct implementation, and adaptation to feedback |
| **Distinctive** | Follow-ups may change the problem—for example, a compact input but an answer range up to `10⁹`, a stream, or an `O(1)`-space requirement |
| **Prepare differently** | Practise **proofs and invariants**, then re-decode each follow-up instead of patching the first solution blindly |

> Google's rubric language around general cognitive ability (GCA) is about **learning agility** — solving
> something you have *not* rehearsed. That is precisely why this guide makes
> "Why it works" mandatory: rehearsed templates without understanding are exactly
> what this axis is designed to detect.

### 🔷 Meta

| | |
|---|---|
| **Loop** | Meta's [official SWE full-loop guide](https://d3no4ktch0fdq4.cloudfront.net/public/course/files/Meta_SWE_full_loop_guide.pdf), checked September 2026, describes **4–6 conversations** across coding, design, and behavioural areas; the recruiter confirms the exact mix |
| **Question style** | Coding details, timing, and topic guidance are role-specific. Use the current preparation material sent for your interview |
| **What they weight** | Clear problem solving, coding, and communication within the confirmed format |
| **Distinctive** | The published guide explicitly directs candidates to their recruiter for the number and type of conversations |
| **Prepare differently** | Practise the exact confirmed format. Do not treat rumours such as "Meta never asks DP" (dynamic programming) as universal; follow current role-specific recruiter material |

### 🟠 Amazon

| | |
|---|---|
| **Loop** | For SDE II, Amazon's [official online assessment (OA) preparation page](https://amazon.jobs/content/en/how-we-hire/sde-ii-oa-prep), checked September 2026, lists Coding, System Design, and Work Styles sections, plus an optional survey. Other roles can differ |
| **Question style** | Expect the component-specific instructions in the invitation to control; do not assume an online assessment is coding-only |
| **What they weight** | The SDE II material frames the assessment as a view of coding, systems thinking, and preferred ways of working |
| **Distinctive** | One assessment may combine technical and work-style components with different response formats |
| **Prepare differently** | Confirm every component, then prepare coding, design, and concise STAR (situation, task, action, result) examples as applicable. See [23 · Interview Playbook](23-mock-interview-playbook.md) |

### 🟩 Microsoft

| | |
|---|---|
| **Loop** | [Microsoft Careers guidance](https://careers.microsoft.com/v2/global/en/hiring-tips), checked September 2026, says next steps vary by role and that most interviews include **2–4 conversations** with potential teammates and cross-functional colleagues |
| **Question style** | Some roles ask candidates to write code; others may request portfolios or different work samples |
| **What they weight** | Evidence that matches the role, including examples from past work, approaches to role tasks, problem solving, and collaboration |
| **Distinctive** | The official guidance centres the role's requirements rather than one universal engineering loop |
| **Prepare differently** | Use the job description and recruiter instructions to choose between coding, domain, portfolio, and experience preparation |

### 🍎 Apple

| | |
|---|---|
| **Loop** | Highly **team- and role-dependent**; confirm whether the process includes coding, design, or a domain deep-dive |
| **Question style** | Some roles combine DSA with **domain and language depth** such as memory, concurrency, systems, or a specific platform |
| **What they weight** | Depth in the area you claim expertise in; practical engineering judgement |
| **Prepare differently** | Prepare your **résumé depth** as seriously as your algorithms. Expect to defend technical choices on past projects in detail |

### 🔴 Netflix

| | |
|---|---|
| **Loop** | Many roles skew senior and may place substantial emphasis on culture and high-performance-team expectations; the actual loop is role-dependent |
| **Question style** | Often more practical/real-world engineering than competitive-style DSA, though this varies by org |
| **What they weight** | Seniority, judgement, autonomy, and clear cross-functional communication |
| **Prepare differently** | For senior-leaning roles, make the *impact narrative* and system-level thinking as strong as the puzzle-solving |

### Others worth calibrating for

| Company/type | Shape | Note |
|---|---|---|
| **Implementation-heavy product roles** | May combine DSA with multi-stage practical coding or API-shaped tasks | Confirm whether the output is an algorithm, working program, or code change |
| **Values-led processes** | May combine technical work with structured behavioural evidence | Prepare examples for the competencies named in the role material |
| **Databricks, Snowflake, quant/HFT** | Deeper algorithmic + performance/systems focus | Quant and high-frequency-trading (HFT) shops go far deeper into math/probability — see [19 · Math](19-math-and-number-theory.md) |
| **Product roles using competitive OAs** | May emphasise fast implementation and hidden tests before interviews | Use [24 · Competitive Programming](24-competitive-programming.md) when the invitation confirms this format |
| **High-volume hiring** | May include aptitude, basic coding, projects, or role checks | Follow the invitation instead of assuming a lower or higher algorithmic bar |

> 📖 **Go deeper:** [23 · company by company](23-mock-interview-playbook.md#8-company-by-company) ·
> [Google · how we hire](https://www.google.com/about/careers/applications/how-we-hire/) ·
> [Meta Careers](https://www.metacareers.com/)

---

## 4. Levels change everything

The labels below are rough examples, not equivalent ranks across companies. Read
the job description and recruiter material before inferring the interview mix.

| Level | Google | Meta | Amazon | What changes |
|-------|--------|------|--------|--------------|
| **Entry** | L3 | E3 | SDE-I | Fundamentals and learning potential often matter; the round mix still varies |
| **Mid** | L4 | E4 | SDE-II | Coding may be joined by design, ownership, or domain evaluation |
| **Senior** | L5 | E5 | SDE-III | Architecture, judgement, and influence usually carry more weight |
| **Staff+** | L6+ | E6+ | Principal | Cross-team design and organisational impact often become central |

> 💡 **Implication for prep:** do not allocate time from a generic percentage.
> List the confirmed rounds for the exact role, then divide practice by their
> importance and by your current weaknesses.

> 📖 **Go deeper:** [22 · milestones and self-assessment](22-study-plan-and-problem-sets.md#6-milestones-and-self-assessment) ·
> [levels.fyi](https://www.levels.fyi/)

---

## 5. What topics actually show up

This is a default study order for general software-engineering (SWE) coding
preparation, not a measured frequency distribution. Recruiter materials and
role-specific guides override it. Read the tiers as a queue: finish one before
opening the next.

| Tier | Topics | Why |
|------|--------|-----|
| **🔥 Core first** | [Arrays & strings](04-arrays-and-strings.md), [hashing](05-hashing.md), [two pointers & sliding window](06-two-pointers-and-sliding-window.md), [binary search](07-binary-search.md), [trees & binary search trees (BST)](11-trees-and-bst.md), [graphs BFS/DFS](13-graphs-fundamentals.md), [heaps](12-heaps-and-priority-queues.md), [sorting & intervals](08-sorting-and-intervals.md) | These patterns support many coding questions; fix weak foundations first |
| **⚡ Learn next** | [Dynamic programming](17-dynamic-programming.md), [recursion & backtracking](15-recursion-and-backtracking.md), [monotonic stack](09-stacks-and-queues.md), [greedy](16-greedy.md), [linked lists](10-linked-lists.md), [tries & union-find](20-advanced-data-structures.md) | Add after the core or earlier when the target material calls for them |
| **📘 Target-dependent** | [Dijkstra and minimum spanning trees (MST)](14-graphs-advanced.md), [topological sort](13-graphs-fundamentals.md), [bit manipulation](18-bit-manipulation.md), [math & combinatorics](19-math-and-number-theory.md), [least-recently-used and least-frequently-used (LRU/LFU) cache design](20-advanced-data-structures.md) | Prioritise from recruiter guidance, role domain, and observed practice gaps |
| **🧪 Specialist** | [Segment/Fenwick trees](20-advanced-data-structures.md), [max-flow](14-graphs-advanced.md), [advanced string structures](20-advanced-data-structures.md), [offline range-query techniques](20-advanced-data-structures.md), [heavy number theory](19-math-and-number-theory.md) | Mostly useful for competitive programming or specialist targets; defer unless needed |

> ⚠️ **Do not start with dynamic programming (DP).** It feels like the "serious" topic,
> but a candidate who is shaky on hashing and two pointers will fail far more interviews
> than one who is shaky on [interval DP](17-dynamic-programming.md). Fix Tier 1 first.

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

**AI-assisted rounds** may appear in some processes, where you are permitted or
expected to use an AI assistant. If your recruiter confirms one, expect your
ability to direct and verify the tool to matter: prompt precisely, catch mistakes,
and own the final design. Deployment and rules are inconsistent, so ask what is
allowed and practise reviewing generated code critically rather than accepting it.

Use this beginner workflow only when the tool is explicitly allowed:

1. Restate the task and decide the approach yourself.
2. Ask for one bounded output, such as a helper or test list—not "solve everything."
3. Read every generated line and compare it with your invariant.
4. Run normal, boundary, and adversarial tests.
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

1. **Master Tier 1 topics** until they are automatic.
2. **Run the framework in [02](02-problem-solving-framework.md) on every problem**,
   so the process is muscle memory by interview day.
3. **Narrate out loud from day one** using the scripts and examples in
   [23 · Interview Playbook](23-mock-interview-playbook.md).
4. **Always dry-run your own code** with the verification workflow in
   [chapter 23](23-mock-interview-playbook.md).
5. **Always state complexity** using the derivation method in
   [03 · Complexity Analysis](03-complexity-analysis.md).

> 📖 **Go deeper:** [22 · the solve log](22-study-plan-and-problem-sets.md#2-the-solve-log) ·
> [interviewing.io](https://interviewing.io/) · [Pramp](https://www.pramp.com/)

**The company-specific overlay:**

| If you're targeting… | Add this |
|---|---|
| Google | [Proof/invariant fluency](02-problem-solving-framework.md); escalating-constraint follow-ups; occasional Tier 3–4 exposure |
| Meta | Use the confirmed coding/design/behavioural mix; practise narrated coding with [23 · Interview Playbook](23-mock-interview-playbook.md) when included |
| Amazon | Prepare the confirmed OA or interview components; use [chapter 23](23-mock-interview-playbook.md) for coding and STAR evidence |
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

➡️ Next: **[02 · The Problem-Solving Framework](02-problem-solving-framework.md)** —
the method you run on every problem.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [00 · How to Use This Guide](00-how-to-use-this-guide.md) | [README](README.md) | [02 · Problem-Solving Framework](02-problem-solving-framework.md) |

