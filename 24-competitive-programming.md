# 24 · Competitive Programming

> **The optional accelerator.** Competitive programming (CP) is *not* required for
> a FAANG offer — plenty of strong hires have never touched Codeforces. But a few
> months of contests sharpens the exact muscles interviews reward: pattern
> recognition, implementation speed, and complexity intuition. This chapter is an
> honest guide to what CP is, what transfers to interviews and what doesn't, the
> platforms, contest strategy, **Kotlin tuned for CP**, and the topic ladder that
> lives beyond interview DSA.

> ⚠️ **Read this as an accelerator, not a prerequisite.** If your interview is in
> eight weeks and your fundamentals are rusty, spend that time on the core set and
> mocks in [22 · Study Plan](22-study-plan-and-problem-sets.md), **not** on CP. CP
> pays off over *months*, and its returns are indirect. Do it because it helps
> speed — or because you enjoy it — not out of guilt.

**In this chapter:**
[CP vs interview prep](#1-cp-vs-interview-prep) ·
[The platforms](#2-the-platforms) ·
[Contest strategy](#3-contest-strategy) ·
[Kotlin for CP](#4-kotlin-for-cp) ·
[The topic ladder](#5-the-cp-topic-ladder) ·
[A rating roadmap](#6-a-rating-roadmap) ·
[Upsolving & stress-testing](#7-upsolving-and-stress-testing) ·
[Converting CP skill to interviews](#8-converting-cp-skill-to-interview-performance)

---

## 1. CP vs interview prep

They look similar — both involve solving algorithmic problems against a clock —
but they optimise for different things. Understanding the overlap tells you
exactly how much CP is worth to *you*.

```mermaid
flowchart TB
    subgraph "Transfers to interviews ✅"
        A["Pattern recognition<br/>(see structure fast)"]
        B["Implementation speed<br/>+ accuracy"]
        C["Complexity intuition<br/>(n=1e5 -> O(n log n))"]
        D["Composure under a clock"]
    end
    subgraph "Does NOT transfer ❌"
        E["Heavy paste-in templates"]
        F["Obscure structures<br/>(suffix automaton, LCT)"]
        G["Silent, solo solving<br/>(no communication)"]
        H["Speed over readability"]
    end
```

### What transfers

| Skill CP builds | Why it helps in interviews |
|-----------------|----------------------------|
| **Pattern recognition** | You've seen 500 problems; you recognise "this is a sliding window" in seconds |
| **Implementation speed & accuracy** | You write correct code fast, with fewer bugs, leaving time to test and talk |
| **Complexity intuition** | You instantly know `n = 10⁵` rules out O(n²); you pick the right target complexity without thinking |
| **Composure under pressure** | A ticking clock stops rattling you — you've done hundreds of timed contests |
| **Math & data-structure fluency** | Modular arithmetic, graph traversal, DP recurrences are second nature |

### What does *not* transfer

| CP habit | Why it hurts (or is useless) in interviews |
|----------|--------------------------------------------|
| **Paste-in templates** | Interviews want you to *derive and explain*, not paste a 200-line segment tree |
| **Obscure data structures** | Suffix automata, link-cut trees, heavy-light decomposition ≈ **never** asked |
| **Silent solving** | CP is solo and wordless; interviews grade **communication** — the opposite habit |
| **Speed over clarity** | CP rewards `int a,b,c;` cryptic code; interviews reward clean, named, readable code |
| **No design / behavioural** | CP trains none of system design, behavioural, or collaboration |

### Who should — and shouldn't — invest

**Invest in CP if you:**
- **enjoy it** (by far the best reason — you'll do more of it and burn out less);
- are targeting **speed-heavy loops** (e.g. Meta's two-questions-in-40-minutes) and
  want raw implementation velocity;
- are aiming for **Google-level algorithmic depth** and have months of runway;
- are a **student** with time before recruiting season.

**Skip CP (for now) if you:**
- have a **near-term interview** and rusty fundamentals — the core set + mocks pay
  off faster;
- **don't enjoy it** and are only doing it from FOMO — the marginal hour is better
  spent on communication and system design;
- are already solving mediums cleanly and just need **interview polish**, not more
  raw speed.

> 💡 **The honest summary:** CP is a *force multiplier* on skills you also build
> through interview prep — it is not a shortcut and not a requirement. A
> Codeforces Specialist/Expert has plenty of raw horsepower for any coding loop;
> beyond that, CP's marginal returns to *interviewing* flatten fast, and
> communication/design become the binding constraint.

---

## 2. The platforms

The CP world is a handful of platforms with different flavours. You do **not**
need all of them — pick one main platform (Codeforces for most) and add others by
taste.

| Platform | Format | Cadence | Best for |
|----------|--------|---------|----------|
| **Codeforces** | Short contests (2–3 h), Div 1/2/3/4 by rating | ~2–3 per week | The default. Huge problem bank, fast editorials, the standard rating |
| **AtCoder** | ABC / ARC / AGC / AHC, clean problem statements | Weekly | Excellent problem quality; ABC is the best beginner on-ramp |
| **CodeChef** | Weekly **Starters** (Div 1–4 run in parallel); star rating | Weekly | Good for a different problem pool; strong in India. ⚠️ Cook-Off and Lunchtime were retired in 2022 |
| **LeetCode contests** | 4 problems, 90 min, own rating | Weekly + biweekly | **Closest to interview style**; least "CP-esoteric" |
| **Meta Hacker Cup** | Online rounds → finals, annual | Yearly | A prestige individual contest; download-input format |
| **ICPC** | Teams of 3, one computer, 5 h | Yearly (collegiate) | Students; teamwork + breadth |

### Codeforces divisions and rating tiers

Codeforces splits contests by division so you compete near your level. The exact
eligibility shifts, but broadly: **Div 4** (rated below ~1400), **Div 3** (below
~1600), **Div 2** (below ~2100), **Div 1** (~1900+). The rating tiers and their
handle colours (verified current):

| Tier | Rating range | Colour |
|------|--------------|--------|
| Newbie | below 1200 | gray |
| Pupil | 1200–1399 | green |
| Specialist | 1400–1599 | cyan |
| Expert | 1600–1899 | blue |
| Candidate Master | 1900–2099 | purple |
| Master | 2100–2299 | orange |
| International Master | 2300–2399 | orange |
| Grandmaster | 2400–2599 | red |
| International Grandmaster | 2600–2999 | red |
| Legendary Grandmaster | 3000+ | red (black first letter) |

> 📊 **Calibration:** reaching **Specialist/Expert (1400–1899)** already means
> your raw problem-solving comfortably exceeds what most coding interviews demand.
> **Pupil (~1200+)** roughly correlates with "can handle typical interview
> mediums". You do not need to be a Grandmaster to ace a FAANG loop — nowhere
> close.

### AtCoder contest types

| Contest | Full name | Level | Notes |
|---------|-----------|-------|-------|
| **ABC** | AtCoder Beginner Contest | Beginner → intermediate | ~7 tasks (A–G), 100 min; the best on-ramp. Rated for roughly < 2000 |
| **ARC** | AtCoder Regular Contest | Intermediate → advanced | Fewer, harder, more ad-hoc tasks |
| **AGC** | AtCoder Grand Contest | Advanced → expert | Genuinely hard, original problems |
| **AHC** | AtCoder Heuristic Contest | Optimisation / heuristic | Separate rating; long-running; approximate-answer scoring |

AtCoder uses its own colour tiers (gray/brown/green/cyan/blue/yellow/orange/red)
on a different scale from Codeforces — don't compare the numbers directly.

### On Google's contests (discontinued)

**Google discontinued Code Jam, Kick Start, and Hash Code in 2023.** There is **no
direct replacement** — the community absorbed the gap into existing platforms
(Codeforces, AtCoder, LeetCode contests), with **Meta Hacker Cup** and **ICPC**
remaining the prestige events, and the **Reply Code Challenge** filling some of
the team/marathon niche Hash Code left. Google's old problem archive remains
available on GitHub for practice. If a resource points you at Kick Start as a
current contest, it's out of date.

---

## 3. Contest strategy

Rating is won as much by *strategy* as by knowledge. Two people with identical
skill can differ 300 rating points on tactics alone.

```mermaid
flowchart TD
    A["Contest starts"] --> B["Read ALL problems first<br/>(2-4 min skim)"]
    B --> C["Sort mentally by difficulty,<br/>not by problem order"]
    C --> D["Solve easiest first"]
    D --> E{"Stuck &gt; ~10-15 min<br/>past your expected time?"}
    E -->|Yes| F["SKIP. Move to next solvable.<br/>Come back if time remains"]
    E -->|No| G["Solve, test locally, submit"]
    G --> H{"Verdict?"}
    H -->|Accepted| D
    H -->|"WA / TLE / MLE"| I["Diagnose (see table),<br/>fix, resubmit"]
    F --> D
```

### The core tactics

- **Read all problems first.** Spend the first 2–4 minutes skimming every problem.
  The problems are *not* sorted perfectly by difficulty for you — sometimes E is
  easier for you than C. Solving in *your* difficulty order is free rating.
- **Solve easiest-for-you first.** Lock in the cheap points before time pressure
  mounts. Confidence and clock both compound.
- **Know the penalty model.** Most ICPC-style scoring adds a **time penalty per
  wrong submission** (commonly +20 min). Codeforces's default (points-decay)
  scoring also penalises wrong tries. So **test locally before submitting** — a
  reckless submit costs you.
- **Skip decisively.** If you're stuck well past your expected time on a problem,
  *leave it* and come back. Sunk-cost stubbornness is the #1 rating killer. A
  problem you can't crack in 15 minutes won't magically yield at minute 40.
- **Stress-test before submitting** anything you're unsure of (see [§7](#7-upsolving-and-stress-testing)).

### Diagnosing a rejected verdict

| Verdict | Means | First things to check |
|---------|-------|-----------------------|
| **WA** (Wrong Answer) | Output differs on some test | Edge cases (n=0, n=1, all-same, negatives); integer **overflow** (use `Long`); a logic bug — **stress-test it** |
| **TLE** (Time Limit Exceeded) | Too slow | Complexity too high; slow **I/O** (see [§4](#4-kotlin-for-cp)); an accidental O(n²); unnecessary allocation in a hot loop |
| **MLE** (Memory Limit Exceeded) | Too much memory | Boxed collections (`List<Int>` vs `IntArray`); storing what you could stream; a memory leak in recursion depth |
| **RE** (Runtime Error) | Crash | Array out of bounds; stack overflow from deep recursion; division by zero; null |

> ⚠️ **On Kotlin/JVM specifically, a "TLE" is often really a slow-I/O problem, not
> a slow-algorithm problem.** Before you rewrite your algorithm, make sure you're
> not reading `10⁶` integers with `readLine()!!.split(" ")`. Fix I/O first — it's
> the most common false alarm (see next section).

---

## 4. Kotlin for CP

Kotlin is a perfectly viable CP language up to a high level, but the JVM has two
traps that cost beginners silent TLEs: **slow default I/O** and **boxing**. Fix
those and Kotlin flies.

### ⚠ Fast input — never tokenise `readLine()` for large input

`readLine()!!` itself is buffered, but `.split(" ").map { it.toInt() }` over `10⁶`
numbers allocates a huge amount and is slow. Use a manual tokenizer or
`StreamTokenizer`.

**Token reader (handles strings and mixed input):**

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.StringTokenizer

private val br = BufferedReader(InputStreamReader(System.`in`))
private var st = StringTokenizer("")

private fun next(): String {
    while (!st.hasMoreTokens()) st = StringTokenizer(br.readLine())
    return st.nextToken()
}
private fun nextInt() = next().toInt()
private fun nextLong() = next().toLong()
```

**`StreamTokenizer` (fastest for purely numeric input):**

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.StreamTokenizer

val input = StreamTokenizer(BufferedReader(InputStreamReader(System.`in`)))
input.nextToken(); val n = input.nval.toInt()   // nval is a Double
```

> ⚠️ **`StreamTokenizer` caveat:** it parses every number as a `Double`, so it
> **loses precision above 2⁵³** — do *not* use it to read large `Long` values
> (e.g. up to 10¹⁸). For big longs, use the token reader above.

### ⚠ Fast output — never `println` in a big loop

Each `println` can flush; doing that `10⁶` times is brutally slow. **Buffer
everything into a `StringBuilder` and print once.**

```kotlin
val sb = StringBuilder()
for (x in answers) sb.append(x).append('\n')
print(sb)                        // one write

// For very large output, go through a BufferedWriter explicitly:
// val bw = System.out.bufferedWriter(); bw.write(sb.toString()); bw.flush()
```

### Avoid boxing — primitives, not wrapper collections

`List<Int>` and `Array<Int>` store **boxed** `Integer` objects — extra memory,
pointer chasing, and GC pressure. In hot paths always use **primitive arrays**.

```kotlin
val a = IntArray(n)              // ✅ primitive, contiguous, fast
// val a = Array(n) { 0 }        // ❌ Array<Int> = boxed Integer[]
// val a = ArrayList<Int>()      // ❌ boxes on every add in hot loops

val dp = LongArray(n)            // ✅ for sums that overflow Int
val grid = Array(rows) { IntArray(cols) }   // ✅ 2-D primitive
```

### JVM warm-up and the C++ gap — the honest note

- The JVM has **startup + JIT warm-up** cost: the first executions of a loop run
  interpreted before the JIT compiles hot code to native. For short programs this
  overhead is a fixed tax; for long loops the JIT eventually makes them fast.
- Because of warm-up, GC, boxing, and array **bounds checks**, Kotlin/JVM is often
  **2–3× slower than C++** on the same algorithm. Some judges (including
  Codeforces) grant Java/Kotlin extra time, but not always enough — you will
  occasionally TLE where an *identical* C++ solution passes.
- **`fun main()` as a top-level function is fine** — no class needed. If you ever
  put `main` inside an `object`, mark it `@JvmStatic` (or just keep it top-level).
  Keep hot state in local variables / primitive arrays, not object fields.

> 💡 **C++ remains the CP default**, and honestly so: no warm-up, no GC, a faster
> constant factor, and the STL (`sort`, `set`, `priority_queue`,
> `__gcd`, `next_permutation`) plus the fact that ~everyone's editorials and
> reference code are in C++. If you're chasing high rating (Master+), learn C++.
> If you want CP as a **Kotlin-friendly interview accelerator**, Kotlin is
> comfortably good enough to Expert-ish — just respect I/O and boxing.

### A complete competitive Kotlin template

Copy this as your starting file. It wires fast I/O, a buffered writer, and a
multi-test-case skeleton.

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.StringTokenizer

private val br = BufferedReader(InputStreamReader(System.`in`))
private var st = StringTokenizer("")
private val out = StringBuilder()

private fun next(): String {
    while (!st.hasMoreTokens()) st = StringTokenizer(br.readLine())
    return st.nextToken()
}
private fun nextInt() = next().toInt()
private fun nextLong() = next().toLong()
private fun nextDouble() = next().toDouble()
private fun nextIntArray(n: Int) = IntArray(n) { nextInt() }

fun main() {
    val t = nextInt()                 // number of test cases; use 1 if single-case
    repeat(t) {
        solve()
    }
    print(out)                        // single flush at the end
}

private fun solve() {
    val n = nextInt()
    val a = nextIntArray(n)

    // ---- your logic here ----
    var sum = 0L                      // Long: guard against Int overflow
    for (x in a) sum += x

    out.append(sum).append('\n')
}
```

---

## 5. The CP topic ladder

Beyond interview DSA lies a deep ladder of topics. You do **not** need most of
these for interviews — this map is for the CP path. The "appears around" ratings
are **rough and hedged**: exact difficulty varies wildly by problem, and strong
contestants meet these ideas earlier.

| Area | Topic | One-line what-it-is | Appears around (Codeforces, ~hedged) |
|------|-------|---------------------|--------------------------------------|
| **Number theory** | Sieve of Eratosthenes | Precompute all primes up to n | ~1200+ |
| | Modular arithmetic & modular inverse | Divide under a prime modulus via Fermat/ext-gcd | ~1500+ |
| | CRT (Chinese Remainder Theorem) | Combine congruences with coprime moduli | ~1900+ |
| **Combinatorics** | nCr with modular factorials | Fast binomials under a modulus | ~1500+ |
| | Inclusion–exclusion | Count by adding/removing overlapping sets | ~1900+ |
| **Advanced graphs** | Dijkstra / MST (Prim, Kruskal) | Shortest paths / minimum spanning tree | ~1600+ |
| | SCC + condensation (Tarjan/Kosaraju) | Collapse strongly-connected components to a DAG | ~2000+ |
| | Max flow / bipartite matching | Push flow through a network; match two sides | ~2100+ |
| | 2-SAT | Solve boolean constraints via implication SCCs | ~2300+ |
| **Advanced DP** | Bitmask DP | State is a subset encoded in an int | ~1900+ |
| | Digit DP | Count numbers with digit constraints | ~2000+ |
| | SOS DP (sum over subsets) | Aggregate over all subsets efficiently | ~2200+ |
| | Divide-and-conquer / convex hull trick / Knuth | Optimisations that drop a DP's complexity | ~2400+ |
| **Strings** | KMP / Z-function | Linear pattern matching / prefix structure | ~1600+ |
| | Hashing (rolling / polynomial) | Compare substrings in O(1) after O(n) prep | ~1600+ |
| | Suffix array / Aho–Corasick | Sorted suffixes / multi-pattern automaton | ~2200+ |
| **Geometry** | Cross product, convex hull | Orientation tests; the outer boundary of points | ~1900+ |
| | Line sweep | Process events sorted by a coordinate | ~2100+ |
| **Game theory** | Sprague–Grundy / Nim | Grundy numbers decide impartial-game winners | ~1800+ |
| **Range / offline** | Sqrt decomposition | Bucket the array to answer range queries | ~1900+ |
| | Mo's algorithm | Reorder queries to move endpoints cheaply | ~2100+ |
| **Persistent** | Persistent segment tree | Keep every historical version of the structure | ~2300+ |

Note how little of this appears in interviews: **KMP/Z, tries, Dijkstra/MST,
union-find, and basic bitmask/interval DP** occasionally show up in *hard* loops;
essentially everything rated ~2000+ above is **CP-only**. That's the honest line
between "worth it for interviews" and "worth it only if you love CP".

---

## 6. A rating roadmap

Improvement in CP is not mysterious. Two rules produce almost all of it:

> 💡 **The two rules of climbing:**
> 1. **Practise ~200 rating above your current level** — hard enough to stretch,
>    not so hard you stall. (This is deliberate practice, exactly as in
>    [22 · Study Plan](22-study-plan-and-problem-sets.md#1-how-to-actually-learn-dsa).)
> 2. **Upsolve every contest** — after each contest, solve the problems you
>    *couldn't* during it. That's where the biggest gains hide (see [§7](#7-upsolving-and-stress-testing)).

```mermaid
flowchart LR
    A["Newbie<br/>&lt;1200"] --> B["Pupil<br/>1200-1399"]
    B --> C["Specialist<br/>1400-1599"]
    C --> D["Expert<br/>1600-1899"]
    D --> E["Candidate Master<br/>1900-2099"]
```

| Band | What's blocking you | What to drill | Rough "solve up to" |
|------|---------------------|---------------|---------------------|
| **Newbie (<1200)** | Implementation speed and reading carefully | Basic loops, arrays, strings, simple math, ad-hoc; **just finish A/B fast and correctly** | Problems A–B of a Div 2/3 |
| **Pupil (1200–1399)** | Standard techniques | Sorting, greedy, prefix sums, two pointers, basic binary search, simple number theory | up to C |
| **Specialist (1400–1599)** | Core algorithms | Binary search on the answer, DSU/union-find, BFS/DFS, basic DP, sieve/gcd, fluency with collections | C–D |
| **Expert (1600–1899)** | Data structures + richer DP | Segment tree / Fenwick, Dijkstra, knapsack & tree DP, combinatorics with modulus, intro bitmask DP | D–E |
| **Candidate Master (1900–2099)** | Breadth + speed of hard ideas | Strings (KMP/Z/hashing), SCC, harder/constructive greedy, matrix exponentiation, intro flows, advanced DP | E–F |

For **interview purposes specifically**, you can stop worrying about rating once
you're a comfortable **Specialist/Expert** — past that, the returns to
*interviewing* are near zero and your time belongs in mocks, system design, and
behavioural prep.

---

## 7. Upsolving and stress-testing

Two disciplines separate people who *improve* from people who just *participate*.

### Upsolving — the highest-ROI habit in CP

**Upsolving** = after a contest ends, solving the problems you couldn't finish
during it. This is where most rating comes from, because it forces you to learn
the ideas that are *just* beyond your reach — exactly the growth edge.

The workflow:

1. **Right after the contest**, revisit the first problem you *didn't* solve.
2. Try it for **another 30–60 minutes** cold — no editorial yet. Contest pressure
   is off; you'll often crack it now.
3. Only then read the **editorial**, and only far enough to get the key idea.
4. **Close it and implement from scratch.** (Same rule as interview prep — reading
   the solution isn't learning; reproducing it is.)
5. **Log it** in a review list and re-solve in a week. If it used a technique you
   didn't know, add that technique to your study queue.

### Stress-testing — how to catch a WA you can't see

When your solution gets **Wrong Answer** and you can't find the bug by staring,
don't guess. **Stress-test**: pit your solution against a slow-but-obviously-correct
brute force on thousands of random small inputs until they disagree, then inspect
the tiny failing case.

```mermaid
flowchart TD
    A["gen: random small input"] --> B["run fast solution -> out_fast"]
    A --> C["run brute force -> out_brute"]
    B --> D{"out_fast == out_brute?"}
    C --> D
    D -->|Yes| A
    D -->|"No!"| E["STOP. Print this input.<br/>It's your minimal failing case"]
    E --> F["Debug on the tiny case by hand"]
```

The four pieces you write:

- **`brute.kt`** — the naive, obviously-correct solution (e.g. O(n³) — doesn't
  matter, it only runs on tiny inputs).
- **`sol.kt`** — your fast solution under test.
- **`gen`** — a generator that prints a *small random* valid input (small `n`,
  small values → failures are easy to read).
- **a driver loop** that runs both and diffs.

A minimal generator (Python, because it's terse) and a bash driver:

```python
# gen.py — prints one small random test
import random, sys
seed = int(sys.argv[1]); random.seed(seed)
n = random.randint(1, 6)
print(n)
print(*[random.randint(1, 9) for _ in range(n)])
```

```bash
# driver: loop until outputs differ
for i in $(seq 1 10000); do
  python gen.py $i > in.txt
  kotlin BruteKt < in.txt > b.txt      # compiled from brute.kt
  kotlin SolKt   < in.txt > s.txt      # compiled from sol.kt
  if ! diff -q b.txt s.txt > /dev/null; then
    echo "MISMATCH on seed $i"; cat in.txt; echo "brute:"; cat b.txt; echo "sol:"; cat s.txt
    break
  fi
done
```

On Windows/PowerShell the same loop is a `for ($i=1; $i -le 10000; $i++) { ... }`
with `Compare-Object (Get-Content b.txt) (Get-Content s.txt)`. The *technique* is
identical: **generate → run both → diff → stop on first mismatch → debug the tiny
case.** Once you've stress-tested a few WAs to ground, you'll trust it more than
your own eyes — because a 4-element counterexample is trivial to debug, while the
judge's hidden `n=10⁵` case is not.

> 💡 **Stress-testing is also an interview-transferable mindset**, minus the
> scripts: "compare my optimised solution against the brute force on small
> inputs" is exactly how you *verify* an optimisation is correct when you can't
> prove it on the spot.

---

## 8. Converting CP skill to interview performance

Here's the trap: strong CP habits, applied unchanged, can *lower* your interview
score. CP trains speed and silence; interviews reward communication and clarity.
If you come from CP, **deliberately reverse four habits** — this is the whole
translation guide.

| CP habit (fast & solo) | Interview habit (clear & collaborative) |
|------------------------|------------------------------------------|
| **Race the clock** — 5 problems in 2 hours | **Slow down** — one problem in 45 min; there's time to clarify, plan, test |
| **Solve in silence** | **Narrate everything** — the interviewer scores what they hear ([23 §2](23-mock-interview-playbook.md#2-thinking-out-loud)) |
| **Cryptic code** — `int a,b,c; ll s=0;` | **Readable code** — full names, helpers, guard clauses ([23 §4](23-mock-interview-playbook.md#4-writing-interview-quality-code)) |
| **Trust the judge** to test you | **Test yourself** — dry-run out loud; the judge isn't there ([23 §5](23-mock-interview-playbook.md#5-testing-without-a-compiler)) |
| **Reach for the heavy structure** | **Simplest correct solution** — don't pull a segment tree when a prefix sum works |
| **Guess-and-submit** on a hunch | **Explain *why* it's correct** — interviews probe correctness; state the invariant |

```mermaid
flowchart LR
    A["CP strength:<br/>fast, accurate,<br/>pattern-rich"] --> B["+ Slow down<br/>+ Narrate<br/>+ Readable code<br/>+ Test aloud"]
    B --> C["Interview:<br/>strong-hire<br/>signal"]
```

The good news: the *hard* part — the raw problem-solving — is already done. A CPer
who consciously **slows down, explains, writes clean code, and tests out loud**
turns their biggest asset (speed and correctness) into the interviewer's favourite
experience: a candidate who solves it cleanly, talks them through every step, and
verifies their own work with time to spare.

> ⚠️ **Don't let CP make you *over*-engineer.** The most common CP-to-interview
> mistake is reaching for a fancy data structure when the interviewer wanted the
> obvious O(n) hash-map answer. Interviews reward the **simplest solution that
> meets the constraints**, explained well — not the most impressive one.

---

➡️ Next: **[25 · Kotlin Toolkit](25-kotlin-toolkit.md)** — the language reference
(APIs, gotchas, idioms) behind every solution in this guide.

---

## 📚 References & further reading

**Learn the craft**
- [Competitive Programmer's Handbook (Laaksonen)](https://cses.fi/book/book.pdf) — the free, canonical CP textbook.
- [CP-Algorithms](https://cp-algorithms.com/) — implementation-ready writeups for every topic beyond interview DSA.
- [Codeforces EDU](https://codeforces.com/edu/courses) — interactive courses (ITMO Academy) on binary search, segment trees, and more.

**Practice ladders**
- [CSES Problem Set](https://cses.fi/problemset/) — the structured 300-problem ladder toward ~1600 rating.
- [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp) — the DP rite of passage.
- [USACO Guide](https://usaco.guide/) — a Bronze→Platinum syllabus with problems and editorials.

**Reference**
- [MIT 6.046 · Design and Analysis of Algorithms](https://ocw.mit.edu/courses/6-046j-design-and-analysis-of-algorithms-spring-2015/) — advanced-algorithms lectures for the theory under CP topics.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [23 · The Interview Playbook](23-mock-interview-playbook.md) | [README](README.md) | [25 · Kotlin Toolkit](25-kotlin-toolkit.md) |
