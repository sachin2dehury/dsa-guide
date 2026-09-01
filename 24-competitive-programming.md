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
| **Codeforces** | Short rated/unrated contests with divisions | Frequent | Large problem bank, fast editorials, widely used rating |
| **AtCoder** | ABC / ARC / AGC / AHC | Regular | Clean statements and a strong beginner on-ramp |
| **CodeChef** | Starters and rating divisions | Regular | A different problem pool with a large Indian community |
| **LeetCode contests** | Short four-problem format, own rating | Regular | **Closest to interview style**; less CP-esoteric |
| **Meta Hacker Cup** | Online rounds → finals, annual | Yearly | A prestige individual contest; download-input format |
| **ICPC** | Teams of 3, one computer, 5 h | Yearly (collegiate) | Students; teamwork + breadth |

### Codeforces divisions and rating tiers

Codeforces splits many contests by division so you compete near your level. The
eligibility, duration, and rated range can change by event; read the contest
announcement. The commonly used rating tiers are:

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

> 📊 **Calibration:** ratings are practice signals, not interview predictors.
> Specialist/Expert usually means substantial timed-problem exposure, but a
> lower-rated candidate may interview well and a higher-rated one may still need
> communication, testing, and design practice.

### AtCoder contest types

| Contest | Full name | Level | Notes |
|---------|-----------|-------|-------|
| **ABC** | AtCoder Beginner Contest | Beginner → intermediate | Often several tasks from direct implementation to harder reasoning; a good on-ramp |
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

Contest results depend on strategy as well as knowledge. Good triage and
submission discipline can separate two people with similar technical skill.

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

### Decode a contest problem into an acceptance plan

In an interview, you can ask the interviewer to resolve ambiguity. In a contest,
the statement, samples, and constraints are the entire contract. Before coding,
write a compact acceptance plan:

| Decode field | Contest question | Artifact before code |
|---|---|---|
| **Given** | What is one test case? Are totals bounded across test cases? | A one-line input model |
| **Asked** | One value, a construction, any valid answer, or an optimum? | Exact output shape and tie rules |
| **Constraints** | What are `n`, value bounds, total tokens, time, memory? | Feasible time/space budget |
| **Hidden signals** | Sorted, contiguous, online, many queries, bounded alphabet/values? | Candidate technique/data structure |
| **Target complexity** | What can pass with Kotlin's constants and allocation profile? | A defended bound per test and overall |
| **Verification artifact** | Which sample, edge, invariant, or brute solver will expose mistakes? | A pre-submit checklist or stress test |

Use that plan as a contest loop:

1. Record the duration, scoring/penalty rule, test-case format, and output rule.
2. Spend a few minutes scanning all problems; mark each **sure**, **maybe**, or
   **unknown**.
3. Start with the cheapest sure solve.
4. Before coding, write the target complexity and one adversarial test.
5. If you are past the expected solve time and have no new concrete hypothesis,
   save your notes and switch problems.
6. Before submitting, run the sample, smallest legal case, a structure-breaking
   case (duplicates/negatives/order), and an overflow or maximum-shape case.
7. If rejected, classify the verdict before changing code.

Example: if A looks like a 5-minute implementation, B a known 20-minute graph
problem, and C is unclear, solve A then B. Spending 30 minutes proving that C
*might* work has a real opportunity cost. The opening scan costs a few minutes
but reduces sunk-cost mistakes and avoidable penalties.

```mermaid
flowchart TD
    R["Read statement + constraints"] --> O["Write exact output contract"]
    O --> N{"Largest total n / q?"}
    N -->|"small"| B["Use simplest brute or simulation"]
    N -->|"large"| S["Extract structure:<br/>sorted? bounded? monotone? online?"]
    S --> D{"Data-path decision"}
    D -->|"bounded keys"| P["Primitive frequency / direct-address array"]
    D -->|"wide keys"| M["HashMap or sort"]
    D -->|"repeated min/max"| H["PriorityQueue"]
    D -->|"range queries"| Q["Prefix / Fenwick / segment tree"]
    B --> V["Verify sample + adversarial edge"]
    P --> V
    M --> V
    H --> V
    Q --> V
    V --> I{"Many input/output tokens?"}
    I -->|Yes| F["Fast scanner + buffered output"]
    I -->|No| C["Simple buffered reader is enough"]
    F --> U["Submit; diagnose verdict"]
    C --> U
```

### Worked contest scenario: pair counts under a sum target

> **Paraphrased prompt:** For each test case, read an integer array and a target
> `k`; output the number of index pairs `(i,j)`, `i < j`, whose values sum to
> `k`. Values may repeat and may be negative.

For `a = [1,5,3,3,2,4]` and `k = 6`, the **expected output is `3`**:
the value-pairs are `(1,5)`, `(3,3)`, and `(2,4)`.

```text
Input
1
6 6
1 5 3 3 2 4

Output
3
```

| Decode field | Evidence and consequence |
|---|---|
| **Given** | Several test cases; suppose total `n ≤ 2·10^5`; values and target within `[-10^9,10^9]` |
| **Asked** | Count index pairs, not distinct value-pairs; print one `Long` per case |
| **Constraints** | O(total `n²`) is out; the answer can reach `n(n-1)/2`, so `Int` may overflow |
| **Hidden signals** | Pair sum + duplicates suggests “count complements seen so far” |
| **Target** | Expected O(n) per case with a hash map, O(distinct values) space |
| **Verification** | Trace `seen` and `pairs`; compare with a two-loop brute on tiny random arrays |

**Strategies and trade-offs:**

- **Nested loops:** O(n²), obvious and ideal as the tiny stress-test oracle.
- **Sort + two pointers:** O(n log n), primitive-array friendly and deterministic;
  duplicate runs need careful multiplication, and sorting destroys original order
  (irrelevant here because only a count is requested).
- **Streaming hash counts:** expected O(n), simplest single pass, but
  `HashMap<Int,Int>` boxes keys/values on the JVM.
- **Direct-address `IntArray`:** low-overhead and allocation-light only when the value
  range is small enough to offset safely; signed, wide values make it impractical.

```kotlin
private fun countPairsWithSum(values: IntArray, target: Int): Long {
    val seen = HashMap<Int, Int>()
    var pairs = 0L

    for (value in values) {
        pairs += (seen[target - value] ?: 0).toLong()
        seen[value] = (seen[value] ?: 0) + 1
    }
    return pairs
}
```

The first line inside the loop reads the complement count **before** the current
value is inserted, so an index never pairs with itself. Across iterations,
`pairs` changes `0 → 0 → 1 → 1 → 2 → 2 → 3`, while `seen` accumulates the
prefix frequencies shown below.

**Step-by-step walkthrough:**

| Read `x` | Needed `k-x` | prior count | `pairs` after | update to `seen` |
|---:|---:|---:|---:|---|
| 1 | 5 | 0 | 0 | `1→1` |
| 5 | 1 | 1 | 1 | `5→1` |
| 3 | 3 | 0 | 1 | `3→1` |
| 3 | 3 | 1 | 2 | `3→2` |
| 2 | 4 | 0 | 2 | `2→1` |
| 4 | 2 | 1 | 3 | `4→1` |

The important invariant is: before inserting `x`, `seen[v]` equals the number
of earlier indices carrying `v`. Therefore adding `seen[k-x]` counts exactly the
new pairs ending at the current index—no pair is skipped or counted twice.

Two edge checks make the insertion order clear:

- `[3]`, target `6` → `0`: the current item cannot pair with itself.
- `[3,3,3]`, target `6` → `3`: the second `3` adds one prior match and the
  third adds two.

If values may span the full `Int` range, compute the complement in `Long` and
use a `HashMap<Long,Int>`; the sample contract keeps subtraction inside `Int`.
For the hashing pattern itself, see [05 · Hashing](05-hashing.md).

### The core tactics

- **Read all problems first.** Spend the first 2–4 minutes skimming every problem.
  The problems are *not* sorted perfectly by difficulty for you — sometimes E is
  easier for you than C. Solving in *your* difficulty order is free rating.
- **Solve easiest-for-you first.** Lock in the cheap points before time pressure
  mounts. Confidence and clock both compound.
- **Know the penalty model.** Many ICPC-style contests add time for wrong
  submissions; other contests decay points or use different rules. Read the
  event's rules, then decide how much local testing a risky submission deserves.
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

Use the verdict as a diagnosis, not permission to edit randomly:

1. Re-run the exact sample and save the smallest case you can reproduce.
2. For **WA**, compare output tokens, then test singleton, duplicates, negatives,
   zero, and the largest possible answer.
3. For **TLE**, check asymptotic complexity first, then total-across-tests
   constraints, I/O, and allocation inside hot loops.
4. For **MLE**, estimate the large arrays/maps and ask whether old test-case
   state is still retained.
5. For **RE**, reproduce the failing index, recursion depth, divisor, or null
   path before optimising.

On Kotlin/JVM, tokenising huge input with `split` can cause a TLE, but I/O is
only one possibility. Separate an **algorithmic TLE** from an **I/O/allocation
TLE** before rewriting the solution.

---

## 4. Kotlin for CP

Kotlin is a perfectly viable CP language up to a high level, but the JVM has two
traps that cost beginners silent TLEs: **slow default I/O** and **boxing**. Fix
those before blaming the language.

### ⚠ Fast input — avoid tokenising `readLine()` for large input

`readLine()!!` itself is buffered, but `.split(" ").map { it.toInt() }` over `10⁶`
numbers allocates a huge amount and is slow. Use a manual tokenizer or
`StreamTokenizer`.

| Reader | Use when | Cost / pitfall |
|---|---|---|
| `readLine()` + `split` | Tiny input where clarity matters most | Allocates a list and strings per line |
| `BufferedReader` + `StringTokenizer` | Moderate mixed token input | Still line-based; judge input must contain the requested token |
| `StreamTokenizer` | Convenient numeric input within its precision range | Numbers pass through `Double` |

**Token reader (strings, integers, and ordinary contest input):**

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.StringTokenizer

private val br = BufferedReader(InputStreamReader(System.`in`))
private var st = StringTokenizer("")

private fun next(): String {
    while (!st.hasMoreTokens()) {
        val line = br.readLine()
            ?: throw NoSuchElementException("Unexpected end of input")
        st = StringTokenizer(line)
    }
    return st.nextToken()
}
private fun nextInt() = next().toInt()
private fun nextLong() = next().toLong()
```

`StringTokenizer` treats spaces and tabs as separators; the refill loop also
skips blank lines. For input `2`, then `-17  4`, repeated calls return
`2`, `-17`, `4`. Parsing still assumes valid judge input: a missing token throws,
and `toInt()`/`toLong()` reject malformed or out-of-range values.

**`StreamTokenizer` (convenient and often fast for numeric input):**

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.StreamTokenizer

private val input =
    StreamTokenizer(BufferedReader(InputStreamReader(System.`in`)))

private fun nextInt(): Int {
    if (input.nextToken() == StreamTokenizer.TT_EOF) {
        throw NoSuchElementException("Unexpected end of input")
    }
    return input.nval.toInt()       // nval is a Double
}

// Input "3 -2 7" -> nextInt() returns 3, then -2, then 7.
```

> ⚠️ **`StreamTokenizer` caveat:** it parses every number as a `Double`, so it
> **loses precision above 2⁵³** — do *not* use it to read large `Long` values
> (e.g. up to 10¹⁸). For big longs, use the token reader above.

### ⚠ Fast output — avoid `println` in a big loop

Repeated formatted writes add call and conversion overhead and can dominate
output-heavy tasks. **Buffer answers into a `StringBuilder` and print once**
when the final output comfortably fits memory; otherwise write incrementally
through a `BufferedWriter`.

```kotlin
val sb = StringBuilder()
sb.append(7).append('\n')        // state: "7\n"
sb.append(12).append('\n')       // state: "7\n12\n"
print(sb)                        // one final write
```

If total output may not fit comfortably in memory, use this **instead**:

```kotlin
val writer = System.out.bufferedWriter()
writer.append(7.toString()).append('\n')
writer.append(12.toString()).append('\n')
writer.flush()                   // flush once, not once per answer
```

`StringBuilder` uses O(total output) memory. Incremental `BufferedWriter` output
uses only its buffer, but you must flush at the end. Plain `println` is fine for
a few lines; avoid it in an output-heavy loop.

### Avoid boxing — primitives, not wrapper collections

`List<Int>` and `Array<Int>` store **boxed** `Integer` values on the JVM—extra
memory, indirection, and possible GC pressure. Prefer primitive arrays in hot
numeric paths; boxed collections remain useful for sparse keys and dynamic size.

```kotlin
val a = IntArray(n)              // ✅ primitive, contiguous, fast
// val a = Array(n) { 0 }        // ❌ Array<Int> = boxed Integer[]
// val a = ArrayList<Int>()      // ❌ boxes on every add in hot loops

val dp = LongArray(n)            // ✅ for sums that overflow Int
val grid = Array(rows) { IntArray(cols) }   // ✅ 2-D primitive

val boxed = ArrayList<Int>()
boxed.add(1)                     // the Int is boxed
val primitive = IntArray(3)
primitive[0] = 1                 // stored as a primitive int
```

Array access is O(1). Hash-map lookup is expected O(1), but
`HashMap<Int,Int>` still boxes keys and values. `Array<IntArray>` has an object
outer array and primitive rows, which is normally the right 2-D representation.
Conversions such as `toList()`, `map`, `zip`, and `Pair` creation can allocate
even when the source is primitive.

### JVM warm-up and the C++ gap — the honest note

- The JVM has **startup + JIT warm-up** cost: the first executions of a loop run
  interpreted before the JIT compiles hot code to native. For short programs this
  overhead is a fixed tax; for long loops the JIT eventually makes them fast.
- Warm-up, GC, boxing, bounds checks, compiler version, and judge configuration
  can make Kotlin/JVM materially slower than a comparable C++ submission. The
  ratio is workload-specific, and language multipliers vary by platform and
  contest—check the actual limits instead of relying on a fixed factor.
- **`fun main()` as a top-level function is fine** — no class needed. If you ever
  put `main` inside an `object`, mark it `@JvmStatic` (or just keep it top-level).
  Keep hot state in local variables / primitive arrays, not object fields.

> 💡 **C++ remains the CP default**, and honestly so: no warm-up, no GC, a faster
> constant factor, and the STL (`sort`, `set`, `priority_queue`,
> `gcd`, `next_permutation`) plus the fact that many editorials and
> reference code are in C++. If language overhead repeatedly becomes your
> bottleneck, learning C++ is pragmatic. If you want CP as a **Kotlin-friendly
> interview accelerator**, Kotlin remains viable—just respect I/O, allocation,
> recursion depth, and boxing.

### A complete competitive Kotlin template

Copy this as your starting file. It wires buffered token input, buffered output, and a
multi-test-case skeleton.

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.StringTokenizer

private val br = BufferedReader(InputStreamReader(System.`in`))
private var st = StringTokenizer("")
private val out = StringBuilder()

private fun next(): String {
    while (!st.hasMoreTokens()) {
        val line = br.readLine()
            ?: throw NoSuchElementException("Unexpected end of input")
        st = StringTokenizer(line)
    }
    return st.nextToken()
}
private fun nextInt() = next().toInt()
private fun nextLong() = next().toLong()
private fun nextDouble() = next().toDouble()
private fun nextIntArray(n: Int) = IntArray(n) { nextInt() }

fun main() {
    val t = nextInt()                 // only when the statement starts with t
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

**What the meaningful blocks do:**

1. `br` + `st` form the input pipeline. `next()` refills tokens only when the
   current line is exhausted; contest input guarantees a next token.
2. `out` is the output pipeline. Every test appends its answer, and `main`
   performs one final write.
3. `main` owns test-case orchestration; `solve` owns exactly one case. This
   prevents state from leaking between cases. Any mutable arrays/maps declared
   outside `solve` must be cleared or rebuilt per case.
4. `a` is primitive (`IntArray`), while `sum` is `Long`. As the loop reads each
   `x`, only `sum` changes: `0 → a[0] → a[0]+a[1] → …`. Widening the accumulator
   protects the result even though each element is an `Int`.

```text
Input
1
4
3 1 2 4

Output
10
```

If the statement has **one case and no leading `t`**, remove the `t`/`repeat`
lines and call `solve()` once. `nextIntArray(n)` stores all values; if the
algorithm only needs a running sum/count, process each `nextInt()` directly to
save O(n) memory. Widen before multiplication (`x.toLong() * y`), not after.
For deep graph traversals, prefer an explicit stack/queue because JVM recursion
depth is limited by the runtime.

For a single small interview-style call, this scanner/template would be needless
ceremony; for a token-heavy contest it is part of the acceptance plan.

---

## 5. The CP topic ladder

Beyond interview DSA lies a deep ladder of topics. You do **not** need most of
these for interviews — this map is for the CP path. The "appears around" ratings
are **rough and hedged**: exact difficulty varies wildly by problem, and strong
contestants meet these ideas earlier.

Use this table as a **routing map**, not as teaching. Learn selection and proofs
in the canonical chapters:

| Contest need | Operational choice | Canonical chapter |
|---|---|---|
| Fast lookup/counts | Hash when keys are wide; direct-address array when keys are small and bounded | [05 · Hashing](05-hashing.md) |
| Contiguous or inward scans | Use a window only when moving an endpoint can repair the invariant | [06 · Two Pointers and Sliding Window](06-two-pointers-and-sliding-window.md) |
| Monotone answer space | Define `feasible(x)` and binary-search the first/last true value | [07 · Binary Search](07-binary-search.md) |
| Repeated min/max | Heap: O(log n) update, O(1) peek | [12 · Heaps and Priority Queues](12-heaps-and-priority-queues.md) |
| Traversal/connectivity | BFS/DFS for static reachability; DSU for repeated unions | [13 · Graphs Fundamentals](13-graphs-fundamentals.md), [14 · Graphs Advanced](14-graphs-advanced.md) |
| Best/count ways | Define state, transition, base case, and evaluation order | [17 · Dynamic Programming](17-dynamic-programming.md) |
| Modular/prime work | Check overflow and modulus assumptions before using formulas | [19 · Math and Number Theory](19-math-and-number-theory.md) |
| Point updates + range queries | Prefix sums for static data; Fenwick/segment tree when updates matter | [20 · Advanced Data Structures](20-advanced-data-structures.md) |

The cost budget behind every choice belongs in [03 · Complexity
Analysis](03-complexity-analysis.md); Kotlin implementations belong in [25 ·
Kotlin Toolkit](25-kotlin-toolkit.md) and [26 · Templates](26-templates.md).
For specialised CP-only topics without a dedicated chapter here, use
[CP-Algorithms](https://cp-algorithms.com/) and the handbook in the references.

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
the more specialised topics above are usually lower priority for mainstream
interviews. Learn them for contests or role-specific needs, not because a rating
number guarantees interview value.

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

For **interview purposes specifically**, rating is only a rough signal. Once
standard medium problems feel routine, additional contest time may be less
valuable than mocks, communication, system design, and behavioural prep.

---

## 7. Upsolving and stress-testing

Two disciplines separate people who *improve* from people who just *participate*.

### Upsolving — a high-value improvement habit

**Upsolving** = after a contest ends, solving the problems you couldn't finish
during it. It targets ideas that were just beyond your reach under contest
pressure.

The workflow:

1. **Right after the contest**, revisit the first problem you *didn't* solve.
2. Try it for **another 30–60 minutes** cold — no editorial yet. Contest pressure
   is off; you'll often crack it now.
3. Only then read the **editorial**, and only far enough to get the key idea.
4. **Close it and implement from scratch.** (Same rule as interview prep — reading
   the solution isn't learning; reproducing it is.)
5. **Log it** in a review list and re-solve in a week. If it used a technique you
   didn't know, add that technique to your study queue.

Stop the cold attempt when you can no longer form a new concrete hypothesis,
usually after the planned 30–60 minutes. A useful log entry records:

```text
Problem: ABC-X
Missed signal: feasibility was monotone
Final idea: binary-search the smallest feasible answer
Cost: O(n log V)
Bug: mid * mid overflowed Int
Retry: in 7 days
```

The expected artifact is a fresh implementation that passes the samples and one
adversarial test **without** copying the editorial code.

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
    D -->|"No!"| E["STOP. Print input + seed.<br/>It's your first failing case"]
    E --> F["Debug on the tiny case by hand"]
```

The four pieces you write:

- **`brute.kt`** — the naive, obviously-correct solution (e.g. O(n³) — doesn't
  matter, it only runs on tiny inputs).
- **`sol.kt`** — your fast solution under test.
- **`gen`** — a generator that prints a *small random* valid input (small `n`,
  small values → failures are easy to read).
- **a driver loop** that runs both and diffs.

A generator matching the pair-count input contract above:

```python
# gen.py — one small pair-count test
import random, sys
seed = int(sys.argv[1]); random.seed(seed)
n = random.randint(1, 7)
target = random.randint(-6, 6)
values = [random.randint(-5, 5) for _ in range(n)]
print(1)
print(n, target)
print(*values)
```

Compile both programs once:

```powershell
kotlinc .\brute.kt -include-runtime -d .\brute.jar
kotlinc .\sol.kt -include-runtime -d .\sol.jar
```

Then run this PowerShell driver (replace `python` with your Python launcher if
needed):

```powershell
for ($seed = 1; $seed -le 10000; $seed++) {
    python .\gen.py $seed | Set-Content -Encoding ascii .\in.txt
    $brute = (Get-Content .\in.txt | & java -jar .\brute.jar) -join "`n"
    $fast = (Get-Content .\in.txt | & java -jar .\sol.jar) -join "`n"

    $bruteTokens = ($brute -split '\s+' | Where-Object { $_ }) -join ' '
    $fastTokens = ($fast -split '\s+' | Where-Object { $_ }) -join ' '
    if ($bruteTokens -ne $fastTokens) {
        Write-Host "Mismatch on seed $seed"
        Get-Content .\in.txt
        Write-Host "brute: $brute"
        Write-Host "fast:  $fast"
        break
    }
}
```

The technique is **generate → run both → compare tokens → stop on the first
mismatch → debug the tiny case**. Use fixed seeds so failures reproduce. Bias
generation toward all-equal, sorted, negative, zero, duplicate-heavy, and
boundary values—not only uniform random data.

Stress testing finds counterexamples; it does not prove correctness. The brute
must be independently written and both programs must parse the same input
contract. Add a timeout if either program can hang. After finding a case, shrink
it manually or with a reducer; the first random failure is not necessarily the
smallest.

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

Contest experience gives you useful speed and pattern exposure, but it does not
guarantee interview correctness, communication, or design judgement. A CPer who
consciously **slows down, explains, writes clean code, and tests out loud** turns
that experience into visible interview signal.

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
