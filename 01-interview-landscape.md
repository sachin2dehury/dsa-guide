# 01 · The Interview Landscape

> **How interview processes commonly differ—and how to prepare.** The algorithms
> overlap; the *emphasis* may not. Recruiter-confirmed details should change how
> you practise, pace yourself, and prioritise weaknesses.

> ⚠️ **Read this with appropriate scepticism.** Loop structure, round counts and
> rubric names vary by **team, level, location, req type and year** — and all of the
> big companies change their process. Everything below is a **preparation model**,
> assembled from public company guidance and recurring candidate reports—not a
> promise about your loop. **Your recruiter is the authoritative source**: ask for
> the exact rounds, allowed languages, platform, timing, and evaluation focus.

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

Almost every big-tech process is a variation on this shape:

```mermaid
flowchart LR
    A["Recruiter<br/>screen"] --> B["Online assessment<br/>(optional)"]
    B --> C["Technical<br/>phone screen<br/>1–2 rounds"]
    C --> D["Onsite / virtual loop<br/>4–5 rounds"]
    D --> E["Hiring committee /<br/>debrief"]
    E --> F["Team match<br/>+ offer"]
```

A typical **onsite loop** contains:

| Round | Count | What it is |
|-------|-------|-----------|
| **Coding / DSA** | 2–3 | The subject of this guide |
| **System design** | 0–2 | Usually from mid-level (L4/E4/SDE-II) upward |
| **Behavioural / values** | 1 | Googleyness, LPs, Meta values, etc. |
| **Domain / deep-dive** | 0–1 | Language, systems, ML, mobile, security — role-dependent |

> 💡 **The debrief matters more than any single round.** Most of these companies do
> *not* let one interviewer decide. A committee reads written feedback, which is why
> **legible reasoning** beats a silently-correct answer: the interviewer has to be
> able to *write down* what you did well.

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

---

## 2. The four scoring axes

Rubric names differ, but almost every big-tech coding interview is scored on
roughly these four axes. Understanding them tells you where to spend effort.

| Axis | The question being answered | How you win it |
|------|------------------------------|----------------|
| **Problem solving** | Can you get from an ambiguous statement to a correct approach — and reason about trade-offs? | Clarify first. State a brute force. Name the bottleneck. Justify the optimisation. |
| **Coding** | Is the implementation correct, clean, and idiomatic? | Small functions, meaningful names, guard clauses, no half-finished code |
| **Verification** | Do you find your own bugs? | Dry-run on a real example, out loud, *before* being asked |
| **Communication** | Could a colleague follow your reasoning? | Narrate continuously; check in before coding; state complexity unprompted |

Two of these four are not about algorithms at all. Candidates routinely lose offers
on **verification** and **communication** while writing correct code.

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

### The hire/no-hire signal, in plain terms

| Signal | What it looks like |
|--------|--------------------|
| **Strong hire** | Optimal approach with a *justification*, clean code first try, self-caught bug, handled the follow-up, talked the whole time |
| **Hire** | Optimal or near-optimal, minor bugs found with a small nudge, clear communication |
| **Leaning no** | Needed multiple hints, code compiled-in-spirit but buggy, could not state complexity confidently |
| **No hire** | Silent, jumped to code, wrong approach not recovered, could not test |

⚠️ Notice that **"needed hints"** is not automatically fatal — *how* you take a hint
is itself a signal. Incorporating a hint gracefully and quickly reads as
coachability. Arguing with it reads badly.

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
[sliding window](06-two-pointers-and-sliding-window.md). Halfway through the dry run you notice your
code updates the answer before shrinking an invalid window. You say so, move the
update, and re-run the failing case. That self-correction creates positive
verification signal; hiding the bug or waiting for a hint does not.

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
[sliding window](06-two-pointers-and-sliding-window.md). They provide the full
definitions, question signals, proofs, Kotlin templates, complexity derivations,
and failure cases; this chapter only applies them to interview behaviour.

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

### 🔵 Google

| | |
|---|---|
| **Loop** | Phone screen(s), then typically 4–5 onsite rounds: 2–3 coding, 1 behavioural ("Googleyness & Leadership"), plus system design at senior levels |
| **Question style** | Algorithmically deep, often with a "clean" mathematical core; frequent multi-part follow-ups that escalate |
| **What they weight** | **General Cognitive Ability** — how you approach a *novel* problem. Google explicitly evaluates structured problem decomposition, generating and comparing multiple approaches, and adapting under feedback |
| **Distinctive** | Hiring-committee review of written packets; strong emphasis on *why* your solution is correct; follow-ups often push the constraint (now n = 10⁹, now it's a stream, now do it in O(1) space) |
| **Prepare differently** | Practise **proofs and invariants**, not just templates. Practise the escalating follow-up: after solving, immediately ask yourself "what if the input were 1000× bigger / arrived as a stream / had to support updates?" |

> Google's rubric language around GCA is about **learning agility** — solving
> something you have *not* rehearsed. That is precisely why this guide makes
> "Why it works" mandatory: rehearsed templates without understanding are exactly
> what this axis is designed to detect.

### 🔷 Meta

| | |
|---|---|
| **Loop** | May include a timed online assessment, technical screen, coding rounds, system/product architecture for some levels, and a behavioural round |
| **Question style** | A commonly reported practice shape is **two medium problems in roughly 35–40 minutes of coding time**; do not assume your scheduled round uses it |
| **What they weight** | **Speed and fluency** are commonly emphasised. Practise reaching a working, clean solution quickly while narrating the decisions that matter |
| **Distinctive** | If your recruiter confirms a two-question round, a slow start is expensive and tempo becomes part of the test. Some loops may use AI-assisted formats; verify whether yours does and what tools are allowed |
| **Prepare differently** | Timed drills: **two mediums in 35 minutes**, out loud, in a plain editor. Optimise your "time to first correct line". Know the common problem families cold |

### 🟠 Amazon

| | |
|---|---|
| **Loop** | Online assessment (coding + work-simulation/behavioural), then 4–5 rounds including coding, system design (SDE-II+), and a **Bar Raiser** |
| **Question style** | Practical, medium-difficulty DSA. Less exotic than Google; more emphasis on getting it done cleanly |
| **What they weight** | **Leadership Principles, in every round — including coding rounds.** Expect LP questions bolted onto technical interviews, and expect your technical *decisions* to be probed through an LP lens ("why did you choose readability over performance there?") |
| **Distinctive** | A **Bar Raiser** may provide independent calibration outside the hiring team. Exact decision mechanics vary; behavioural evidence remains important alongside technical performance |
| **Prepare differently** | Build a **story bank** of 8+ STAR stories mapped to the LPs *before* you start grinding LeetCode. Budget ~30% of your prep here. See [23 · Interview Playbook](23-mock-interview-playbook.md) |

### 🟩 Microsoft

| | |
|---|---|
| **Loop** | Phone screen(s), then 4–5 rounds, often ending with an "as-appropriate" round with a senior leader |
| **Question style** | Balanced: real DSA, but with more weight on **practical, maintainable code** and on discussing your reasoning than on exotic algorithms |
| **What they weight** | Correctness and clarity, collaboration, receptiveness to feedback. Interviewers commonly probe *how you'd extend or maintain* the code |
| **Distinctive** | Team-specific variation is large; some orgs are design-heavy, some are close to Google in algorithmic depth |
| **Prepare differently** | Practise explaining trade-offs and writing code you'd be happy to code-review. Don't neglect the "tell me about a project" depth-of-ownership questions |

### 🍎 Apple

| | |
|---|---|
| **Loop** | Highly **team-dependent** — Apple's process varies more than any other big-tech company. Typically a screen plus 4–6 rounds, often including a domain deep-dive |
| **Question style** | DSA plus substantial **domain and language depth** (memory, concurrency, systems, or the specific platform of the team) |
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
| **Uber, Lyft, DoorDash, Stripe** | DSA + practical coding; Stripe is notably **implementation-heavy** (build a working thing, multi-stage, real API-ish) | Stripe rewards clean incremental engineering more than puzzle insight |
| **Atlassian** | DSA + a strong values round; practical problems | Values round is genuinely weighted |
| **Databricks, Snowflake, quant/HFT** | Deeper algorithmic + performance/systems focus | Quant shops go far deeper into math/probability — see [19 · Math](19-math-and-number-theory.md) |
| **Top Indian product cos** (Flipkart, Swiggy, Zomato, Razorpay, PhonePe, Zeta, Sprinklr, Arcesium, Media.net) | Usually an online round with 2–3 timed problems, then 2–3 DSA rounds, then design + hiring-manager | These are frequently **harder and more CP-flavoured** at the online-round stage than FAANG onsites. [24 · Competitive Programming](24-competitive-programming.md) genuinely helps here |
| **Service companies / mass hiring** | Aptitude + basic DSA + one project round | Much lower algorithmic bar; optimise for breadth and speed |

---

## 4. Levels change everything

| Level | Google | Meta | Amazon | What changes |
|-------|--------|------|--------|--------------|
| **Entry** | L3 | E3 | SDE-I | Almost pure DSA; little or no system design |
| **Mid** | L4 | E4 | SDE-II | DSA + 1 system design; scope/ownership stories start to matter |
| **Senior** | L5 | E5 | SDE-III | 1–2 system design; DSA bar stays but weight shifts; behavioural becomes about influence |
| **Staff+** | L6+ | E6+ | Principal | Design and org-level impact dominate; coding rounds become a hygiene check |

> 💡 **Implication for prep**: at entry/mid level, DSA *is* the interview — this guide
> is ~80% of your preparation. At senior level, DSA becomes a gate you must not
> fail rather than the thing that gets you hired; budget accordingly.

---

## 5. What topics actually show up

Rough weighting of **coding rounds** across big-tech loops. Treat this as a
priority order for your study time, not as a precise measurement.

| Tier | Topics | Why |
|------|--------|-----|
| **🔥 Tier 1 — appears constantly** | [Arrays & strings](04-arrays-and-strings.md), [hashing](05-hashing.md), [two pointers & sliding window](06-two-pointers-and-sliding-window.md), [binary search](07-binary-search.md), [trees & BST](11-trees-and-bst.md), [graphs BFS/DFS](13-graphs-fundamentals.md), [heaps](12-heaps-and-priority-queues.md), [sorting & intervals](08-sorting-and-intervals.md) | These are the load-bearing 80%. Being weak in any one of them is a real risk |
| **⚡ Tier 2 — very common** | [Dynamic programming](17-dynamic-programming.md), [recursion & backtracking](15-recursion-and-backtracking.md), [monotonic stack](09-stacks-and-queues.md), [greedy](16-greedy.md), [linked lists](10-linked-lists.md), [tries & union-find](20-advanced-data-structures.md) | DP is the classic "medium→hard" separator; tries and union-find punch above their weight |
| **📘 Tier 3 — occasional** | [Advanced graphs](14-graphs-advanced.md) (Dijkstra, topological sort, MST), [bit manipulation](18-bit-manipulation.md), [math & combinatorics](19-math-and-number-theory.md), design-a-data-structure (LRU/LFU) | Dijkstra and topological sort are the two most likely of these |
| **🧪 Tier 4 — rare in SWE loops** | [Segment/Fenwick trees](20-advanced-data-structures.md), [max-flow](14-graphs-advanced.md), [advanced string structures](20-advanced-data-structures.md), [offline range-query techniques](20-advanced-data-structures.md), [heavy number theory](19-math-and-number-theory.md) | Mostly competitive programming; occasionally specialist interviews. Learn *after* Tiers 1–3, not before |

> ⚠️ **Do not start with DP.** It feels like the "serious" topic, but a candidate who
> is shaky on hashing and two pointers will fail far more interviews than one who is
> shaky on [interval DP](17-dynamic-programming.md). Fix Tier 1 first.

---

## 6. Online assessments and AI-assisted rounds

**Online assessments (OAs)** are a common first technical filter, and they are a
*different game* from an onsite when present:

| Onsite coding round | Online assessment |
|---|---|
| A human gives hints | No hints |
| Partial credit for approach | Usually pass/fail on hidden tests |
| ~35 min, one or two problems | Often 70–90 min, 2–4 problems |
| Communication is scored | Nothing is scored but the tests |
| Medium difficulty | Often harder, more CP-flavoured, with tight time limits |

**Implications:** for OAs you need raw speed, edge-case discipline, and comfort
reading constraints to infer the intended complexity ([21 · Pattern
Recognition](21-pattern-recognition.md) has that table). Contest practice —
LeetCode weeklies, Codeforces Div. 3/4 — is directly useful here in a way it is not
for onsites. See [24 · Competitive Programming](24-competitive-programming.md).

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
solutions. Unlike an interactive round, there may be no hint or partial credit for
an idea; the main pitfalls are over-investing in one problem, trusting samples, and
ignoring input/overflow details. [Chapter 24](24-competitive-programming.md)
teaches timed implementation, contest strategy, stress testing, and Kotlin I/O.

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
response. Compared with an unaided round, the algorithmic bar does not disappear;
the added pitfall is trusting output you cannot defend. The general verification
contract is in [23 · Interview Playbook](23-mock-interview-playbook.md).

---

## 7. What this means for your prep

```mermaid
flowchart TD
    A["Target company"] --> B{"Which axis do they<br/>weight hardest?"}
    B -->|Google| C["Depth of reasoning<br/>→ drill 'why it works',<br/>escalating follow-ups"]
    B -->|Meta| D["Speed & fluency<br/>→ timed 2-in-35-min drills,<br/>narrate constantly"]
    B -->|Amazon| E["Leadership Principles<br/>→ 8+ STAR stories,<br/>30% of prep time"]
    B -->|Microsoft/Apple| F["Practical judgement<br/>→ clean maintainable code,<br/>résumé depth"]
    C --> G["Everyone: Tier 1 topics<br/>+ verification + communication"]
    D --> G
    E --> G
    F --> G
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

**The company-specific overlay:**

| If you're targeting… | Add this |
|---|---|
| Google | [Proof/invariant fluency](02-problem-solving-framework.md); escalating-constraint follow-ups; occasional Tier 3–4 exposure |
| Meta | Strict timeboxing and narrated drills from [23 · Interview Playbook](23-mock-interview-playbook.md) |
| Amazon | An LP/STAR story bank and code-to-behaviour transitions from [chapter 23](23-mock-interview-playbook.md) |
| Microsoft/Apple | Maintainable [Kotlin](25-kotlin-toolkit.md) plus deep, honest résumé preparation from [chapter 23](23-mock-interview-playbook.md) |
| Indian product cos | [Contest/OA practice](24-competitive-programming.md) for faster raw implementation |
| Quant / HFT | [19 · Math](19-math-and-number-theory.md) probability & expectation, plus performance-aware coding |

### Choose the practice mode that matches the next round

The interactive DSA contract is the
[scenario in section 2](#a-scenario-based-coding-round); the OA contract and
AI-assisted contract are immediately above. Behavioural and résumé-depth workflows
live in [23 · Interview Playbook](23-mock-interview-playbook.md). System-design and
specialist domain rounds are outside this DSA guide, so use the recruiter's rubric
and role-specific preparation material rather than guessing from this table.

| Confirmed round format | Practise this way | Success checkpoint |
|---|---|---|
| One interactive coding problem | 45-minute narrated solve with clarification and follow-ups | Correct approach, complete code, self-run tests |
| Two short interactive problems | Two-medium timed set with a strict transition point | Both solutions explained and implemented without silent rushing |
| Online assessment | Plain editor, hidden-test mindset, full input parsing | Correct submission under the real time limit |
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
