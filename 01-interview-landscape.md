# 01 · The Interview Landscape

> **What each company actually tests, and why.** The algorithms are the same
> everywhere; the *emphasis* is not. Knowing that Meta rewards speed and Google
> rewards depth of reasoning changes how you prepare, how you pace yourself in the
> room, and which of your weaknesses is actually expensive.

> ⚠️ **Read this with appropriate scepticism.** Loop structure, round counts and
> rubric names vary by **team, level, location, req type and year** — and all of the
> big companies quietly change their process. Everything below is "broadly true as
> of the 2025–26 hiring cycle", assembled from public company guidance and widely
> reported candidate experience. **Your recruiter is the authoritative source** —
> ask them for the exact loop, the allowed languages, and the platform.

**In this chapter:**
[The generic loop](#1-the-generic-loop) ·
[The four scoring axes](#2-the-four-scoring-axes) ·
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

---

## 3. Company by company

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
| **Loop** | Increasingly an initial timed online assessment, then a technical screen, then an onsite: typically 2 coding rounds, 1 system/product architecture (E4/E5+), 1 behavioural ("Meta values") |
| **Question style** | **Two problems in ~35–40 minutes of coding time** is the classic shape. Medium difficulty, high volume, often from a well-known pool |
| **What they weight** | **Speed and fluency.** You are expected to reach a working, clean solution fast and to narrate continuously. Silence is explicitly penalised |
| **Distinctive** | The two-questions-per-round format means you cannot afford a slow start; the tempo *is* the test. Recent cycles have introduced AI-assisted coding rounds at some sites, where how you collaborate with the tool is also observed |
| **Prepare differently** | Timed drills: **two mediums in 35 minutes**, out loud, in a plain editor. Optimise your "time to first correct line". Know the common problem families cold |

### 🟠 Amazon

| | |
|---|---|
| **Loop** | Online assessment (coding + work-simulation/behavioural), then 4–5 rounds including coding, system design (SDE-II+), and a **Bar Raiser** |
| **Question style** | Practical, medium-difficulty DSA. Less exotic than Google; more emphasis on getting it done cleanly |
| **What they weight** | **Leadership Principles, in every round — including coding rounds.** Expect LP questions bolted onto technical interviews, and expect your technical *decisions* to be probed through an LP lens ("why did you choose readability over performance there?") |
| **Distinctive** | The **Bar Raiser** is an interviewer from outside the team with veto-like influence. Behavioural performance can sink a technically strong candidate here more than anywhere else |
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
| **Loop** | Fewer, more senior-oriented rounds; heavy emphasis on culture ("dream team", high-performance norms) |
| **Question style** | Often more practical/real-world engineering than competitive-style DSA, though this varies by org |
| **What they weight** | Seniority, judgement, autonomy, communication with adults |
| **Prepare differently** | Netflix hires senior; the bar for *impact narrative* and system-level thinking is high relative to puzzle-solving |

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
| **🧪 Tier 4 — rare in SWE loops** | Segment trees, Fenwick trees, max-flow, suffix automata, Mo's algorithm, heavy number theory | Mostly competitive programming; occasionally Google or quant. Learn *after* Tiers 1–3, not before |

> ⚠️ **Do not start with DP.** It feels like the "serious" topic, but a candidate who
> is shaky on hashing and two pointers will fail far more interviews than one who is
> shaky on interval DP. Fix Tier 1 first.

---

## 6. Online assessments and AI-assisted rounds

**Online assessments (OAs)** are increasingly the first real filter, and they are a
*different game* from an onsite:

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

**AI-assisted rounds** have started appearing at some companies in recent cycles,
where you are permitted (or expected) to use an AI assistant during the interview.
Where these exist, the evaluation shifts toward *how you direct and verify the
tool*: precise prompting, catching its mistakes, and owning the final design. This
is new and inconsistently deployed — **ask your recruiter** whether your loop
includes one, and if so, practise reviewing AI-generated code critically rather than
accepting it.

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
3. **Narrate out loud from day one.** Not "when I start mocks" — from day one.
4. **Always dry-run your own code** before saying you're done.
5. **Always state complexity** unprompted, time *and* space.

**The company-specific overlay:**

| If you're targeting… | Add this |
|---|---|
| Google | Proof/invariant fluency; escalating-constraint follow-ups; occasional Tier 3–4 exposure |
| Meta | Strict timeboxing; two-problems-per-session drills; fluency with the common problem pool |
| Amazon | A serious LP story bank; practise switching between code and behavioural mid-round |
| Microsoft/Apple | Maintainable code habits; deep, honest résumé preparation |
| Indian product cos | Contest practice for the online round; faster raw implementation |
| Quant / HFT | [19 · Math](19-math-and-number-theory.md) probability & expectation, plus performance-aware coding |

---

➡️ Next: **[02 · The Problem-Solving Framework](02-problem-solving-framework.md)** —
the method you run on every problem.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [00 · How to Use This Guide](00-how-to-use-this-guide.md) | [README](README.md) | [02 · Problem-Solving Framework](02-problem-solving-framework.md) |
