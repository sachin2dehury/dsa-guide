# 24 · Competitive Programming

> Timed contests with an automatic judge: what they train, what they do not, how to take part, and
> how to make Kotlin fast enough. Optional for interviews.

It is Saturday evening. A page opens with six problems, a clock starts, and some ten thousand people
begin to read. You send a program; seconds later the site answers *Accepted* or *Wrong answer on test 7*,
and nothing more. That is **competitive programming (CP)**. Nobody asks how you think. The judge runs your
code on tests you cannot see, and it is right or it is not.

That makes contests a good place to practise some things (reading precisely, choosing a method quickly,
getting the details right) and a bad place for others (explaining, readable code). You can get an
offer from a large company without ever having taken part.

**Who should read this:** you, if you enjoy such puzzles, if an online assessment is coming up (it works in
the same way), or if you want more speed and depth after the core problems in
[22 · Study Plan](22-study-plan-and-problem-sets.md). If your interview is in eight weeks and the basics are
shaky, spend the time on those and on mocks; the benefit of contests shows after months.

**First reading:** sections 1 to 4, up to the complete template, and the part on stress-testing in section 7. That covers
online assessments. **Later:** the topic ladder and the roadmap, if you decide to go on.

**In this chapter:**
[CP vs interview prep](#1-cp-vs-interview-prep) ·
[The platforms](#2-the-platforms) ·
[Contest strategy](#3-contest-strategy) ·
[Kotlin for CP](#4-kotlin-for-cp) ·
[The topic ladder](#5-the-cp-topic-ladder) ·
[A rating roadmap](#6-a-rating-roadmap) ·
[Upsolving & stress-testing](#7-upsolving-and-stress-testing) ·
[Converting CP skill to interviews](#8-converting-cp-skill-to-interview-performance) ·
[Check yourself](#check-yourself)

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
- face an **online assessment** or a round with two problems in 40 to 90 minutes and
  want to write code faster;
- want **more algorithmic depth** than most interviews need and have months for it;
- are a **student** with time before recruiting season.

**Skip CP (for now) if you:**
- have a **near-term interview** and rusty fundamentals — the core set + mocks pay
  off faster;
- **don't enjoy it** and are only doing it for fear of missing out — the marginal hour is better
  spent on communication and system design;
- are already solving mediums cleanly and just need **interview polish**, not more
  raw speed.

**🏭 Where this actually transfers outside contests.** Budgeting operations
against a constraint, keeping allocation out of a hot loop, and preferring a
primitive array to a boxed collection are exactly the habits latency-critical
code needs — query engines, routing tables, game loops, high-throughput services.

Several structures that feel "CP-only" are ordinary production tools too: Fenwick
and segment trees back range statistics over mutable data, union-find drives
clustering and connectivity checks, and bitmask state shows up in schedulers and
board engines.

> 💡 **The honest summary:** CP is a *force multiplier* on skills you also build
> through interview prep—it is not a shortcut and not a requirement. Once
> standard timed problems feel routine, communication, verification, and design
> may become more valuable interview practice than chasing a rating threshold.

---

## 2. The platforms

The CP world is a handful of platforms with different flavours. You do **not**
need all of them — pick one main platform (Codeforces for most) and add others by
taste.

Three words recur below and are worth pinning down once:

- a **rating** is a platform-maintained number that rises or falls with each
  contest result and estimates your current level on that platform's scale;
- an **editorial** is the official written solution the organisers publish after
  a contest, explaining the intended approach and why it is correct;
- an **ad hoc** problem is one with no standard technique behind it — you have to
  invent the observation from the statement itself.

| Platform | Format | Cadence | Best for |
|----------|--------|---------|----------|
| **Codeforces** | Short rated/unrated contests with divisions | Frequent | Large problem bank, fast editorials, widely used rating |
| **AtCoder** | ABC / ARC / AGC / AHC | Regular | Clean statements and a strong beginner on-ramp |
| **CodeChef** | Starters and rating divisions | Regular | A different problem pool with a large Indian community |
| **LeetCode contests** | Short four-problem format, own rating | Regular | **Closest to interview style**; less CP-esoteric |
| **Meta Hacker Cup** | Online rounds → finals | Yearly until 2025 | You download the input and send the output. No 2026 season had been announced by the end of October 2026; check the official page |
| **ICPC** | Teams of 3, one computer, 5 h | Yearly (collegiate) | Students; teamwork + breadth |

### Codeforces divisions and rating tiers

Codeforces splits many contests by division so you compete near your level. The
eligibility, duration, and rated range can change by event; read the contest
announcement. The site also assigns named/coloured rating tiers, but thresholds
and contest eligibility are platform rules—not a reliable map from rating to a
specific topic, interview level, or problem letter.

### AtCoder contest types

| Contest | Full name | Level | Notes |
|---------|-----------|-------|-------|
| **ABC** | AtCoder Beginner Contest | Beginner → intermediate | Often several tasks from direct implementation to harder reasoning; a good on-ramp |
| **ARC** | AtCoder Regular Contest | Intermediate → advanced | Fewer, harder, more ad-hoc tasks; split into Div. 1 (stronger) and Div. 2 |
| **AGC** | AtCoder Grand Contest | Advanced → expert | Genuinely hard, original problems |
| **AHC** | AtCoder Heuristic Contest | Optimisation / heuristic | Separate rating; long-running; approximate-answer scoring |

AtCoder uses its own colour tiers (gray/brown/green/cyan/blue/yellow/orange/red)
on a different scale from Codeforces — don't compare the numbers directly.

### AI tools in contests

The answer here is simple: during a contest, do not let a model think for you. Read on 27 December 2026:

- [Codeforces](https://codeforces.com/blog/entry/133941) forbids giving a problem, or a part of it, to an AI system to
  get code or a description of the solution, and forbids asking one to explain a rejected submission. Literal translation and
  completion of syntax are allowed.
- [AtCoder](https://info.atcoder.jp/entry/llm-rules-en) (rules of 14 October 2026) forbids generative AI in its ABC, ARC and AGC contests,
  including AI-based code completion, with translation of the statement as the main exception. Code that an AI wrote *before* the contest is allowed only
  if it was public on the web before the start and you put its URL in your submission; that includes a library or template you copied from someone else.
  The heuristic contest has its own rules.

Outside running contests, both leave you free to use what you like for practice. The rules follow the technology and change often, so read them
before your first contest. For *learning*, the advice of [chapter 22](22-study-plan-and-problem-sets.md#1-how-to-actually-learn-dsa)
holds: a solution you did not look for yourself teaches little, whoever wrote it.

### On Google's contests (discontinued)

**Google discontinued Code Jam, Kick Start, and Hash Code in 2023.** There is **no
direct replacement** — the community absorbed the gap into existing platforms
(Codeforces, AtCoder, LeetCode contests), and **ICPC** remains the large event for university teams.

Team and heuristic contests change from year to year, so check each organiser's
current schedule instead of treating a past event as Hash Code's replacement.
Google's old problem archive remains available on GitHub for practice. If a
resource points you at Kick Start as a current contest, it's out of date.

> 📖 **Go deeper:** [Codeforces](https://codeforces.com/) ·
> [AtCoder](https://atcoder.jp/) ·
> [CSES Problem Set](https://cses.fi/problemset/)

---

## 3. Contest strategy

Contest results depend on strategy as well as knowledge. Good triage and
submission discipline can separate two people with similar technical skill.

> 🌍 **Real-world analogy.** Contest triage is hospital triage. Patients do not
arrive in order of severity, and a doctor who works strictly front-to-back loses
people. You walk the whole queue first, treat what you can treat quickly, and
park anything that would swallow the rest of your shift.

The judge answers every submission with a short verdict. Four appear below and
recur through the chapter: **WA** (wrong answer), **TLE** (time limit exceeded),
**MLE** (memory limit exceeded), and **RE** (runtime error). Each is diagnosed in
[Diagnosing a rejected verdict](#diagnosing-a-rejected-verdict).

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

| Read `value` | Needed `target - value` | prior count | `pairs` after | update to `seen` |
|---:|---:|---:|---:|---|
| 1 | 5 | 0 | 0 | `1→1` |
| 5 | 1 | 1 | 1 | `5→1` |
| 3 | 3 | 0 | 1 | `3→1` |
| 3 | 3 | 1 | 2 | `3→2` |
| 2 | 4 | 0 | 2 | `2→1` |
| 4 | 2 | 1 | 3 | `4→1` |

The important invariant is: before inserting `value`, `seen[value]` equals the number
of earlier indices carrying `value`. Therefore adding `seen[target - value]` counts exactly the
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
- **Stress-test before submitting** anything you're unsure of — that is, run your
  solution against a slow but obviously correct one on many tiny random inputs
  until they disagree (see [§7](#7-upsolving-and-stress-testing)).

### Diagnosing a rejected verdict

| Verdict | Means | First things to check |
|---------|-------|-----------------------|
| **WA** (Wrong Answer) | Output differs on some test | Edge cases (n=0, n=1, all-same, negatives); integer **overflow** (use `Long`); a logic bug — **stress-test it** |
| **TLE** (Time Limit Exceeded) | Too slow | Complexity too high; slow **I/O** (see [§4](#4-kotlin-for-cp)); an accidental O(n²); unnecessary allocation in a hot loop; on a Java version before 14, `IntArray.sort()` against an input built to slow it down ([why](08-sorting-and-intervals.md#-the-kotlinjvm-detail-you-must-know)) |
| **MLE** (Memory Limit Exceeded) | Too much memory | Oversized DP tables; adjacency matrix for a sparse graph; boxed collections; retaining arrays from old test cases; buffering enormous output |
| **RE** (Runtime Error) | Crash | Array out of bounds; `StackOverflowError` from deep recursion; division by zero; null |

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

> 📖 **Go deeper:** [03 · Complexity Analysis](03-complexity-analysis.md) ·
> [02 · Problem-Solving Framework](02-problem-solving-framework.md) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf)

---

## 4. Kotlin for CP

Kotlin is a perfectly viable CP language up to a high level, but the JVM has two
traps that cost beginners silent TLEs: **slow default I/O** and **boxing**. Fix
those before blaming the language.

**Fast I/O** is the CP name for reading and writing through a single large buffer
rather than one call per token or per line — the same total data, far fewer
system calls and far less allocation. If a correct solution with a good complexity times out, look here
first, and at the *output* before the input.

### ⚠ Fast input — avoid tokenising `readLine()` for large input

`readLine()!!` itself is buffered, but `.split(" ").map { it.toInt() }` creates a string and an object for
every number. In the measurement in
[chapter 25](25-kotlin-toolkit.md#when-the-input-is-large), a million numbers took about 0.3 seconds that way, 0.15 with a
`StringTokenizer`, 0.1 with a `StreamTokenizer`, and 0.02 to 0.03 when reading bytes by hand. For 10⁵ numbers it does not matter. For 10⁶ and a
limit of one second, or for several million, use one of the readers below.

| Reader | Use when | Cost / pitfall |
|---|---|---|
| `readLine()` + `split` | Up to about 10⁵ numbers | Allocates a list and strings per line; double spaces break it |
| `BufferedReader` + `StringTokenizer` | Moderate mixed token input | Still line-based; judge input must contain the requested token |
| `StreamTokenizer` | Convenient numeric input within its precision range | Numbers pass through `Double` |
| Bytes by hand ([template](26-templates.md#fast-io-for-contests)) | Several million numbers | More code to get right |

**Token reader (strings, integers, and ordinary contest input):**

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.StringTokenizer

private val reader = BufferedReader(InputStreamReader(System.`in`))
private var tokenizer = StringTokenizer("")

private fun next(): String {
    // refill only when the current line is exhausted
    while (!tokenizer.hasMoreTokens()) {
        val line = reader.readLine()
            ?: throw NoSuchElementException("Unexpected end of input")
        tokenizer = StringTokenizer(line)
    }
    return tokenizer.nextToken()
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

Each `println` goes to the output separately. 200,000 of them took about 0.8 seconds in the same measurement, and
0.03 when collected first. **Buffer answers into a `StringBuilder` and print once**
when the final output comfortably fits memory; otherwise write incrementally
through a `BufferedWriter`.

```kotlin
// `out` is a StringBuilder holding the whole answer until the very end.
fun printTwoAnswers() {
    val out = StringBuilder()
    out.append(7).append('\n')       // state: "7\n"
    out.append(12).append('\n')      // state: "7\n12\n"
    print(out)                       // one final write
}
```

If total output may not fit comfortably in memory, use this **instead**:

```kotlin
fun streamTwoAnswers() {
    val writer = System.out.bufferedWriter()
    writer.append(7.toString()).append('\n')
    writer.append(12.toString()).append('\n')
    writer.flush()                   // flush once, not once per answer
}
```

`StringBuilder` uses O(total output) memory. Incremental `BufferedWriter` output
uses only its buffer, but you must flush at the end. Plain `println` is fine for
a few lines; avoid it in an output-heavy loop.

> 📖 **Go deeper:** [Kotlin standard library API](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [Java SE API docs](https://docs.oracle.com/en/java/javase/21/docs/api/index.html) ·
> [25 · Kotlin Toolkit](25-kotlin-toolkit.md)

### Avoid boxing — primitives, not wrapper collections

`List<Int>` and `Array<Int>` store **boxed** `Integer` values on the JVM—extra
memory, indirection, and possible GC pressure. Prefer primitive arrays in hot
numeric paths; boxed collections remain useful for sparse keys and dynamic size.

```kotlin
fun allocateWorkArrays(n: Int, rows: Int, cols: Int) {
    val numbers = IntArray(n)        // ✅ primitive, contiguous, fast
    // val numbers = Array(n) { 0 }  // ❌ Array<Int> = boxed Integer[]
    // val numbers = ArrayList<Int>()// ❌ boxes on every add in hot loops

    val dp = LongArray(n)            // ✅ for sums that overflow Int
    val grid = Array(rows) { IntArray(cols) }   // ✅ 2-D primitive

    val boxed = ArrayList<Int>()
    boxed.add(1)                     // the Int is boxed
    val primitive = IntArray(3)
    primitive[0] = 1                 // stored as a primitive int

    println(numbers.size + dp.size + grid.size + boxed.size + primitive.size)
}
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

**Deep recursion.** A path of 200,000 vertices visited by a recursive function needs 200,000 frames, and the usual stack of the
main thread holds perhaps [ten to twenty thousand](15-recursion-and-backtracking.md#the-call-stack-and-jvm-stack-depth). Some judges
start Java with a larger stack; Codeforces used 64 MB in the
[command lines it published](https://codeforces.com/topic/121739/en16?mobile=true) in 2023. If you do not know, run your solution in a thread of
your own and say how much stack it gets:

```kotlin
fun main() {
    Thread(null, { solve() }, "solver", 1L shl 28).start()   // 2^28 bytes = 256 MB of stack
}

fun solve() {
    fun depth(n: Int): Int = if (n == 0) 0 else 1 + depth(n - 1)
    println(depth(500_000))                                  // 500000, far too deep for the main thread
}
```

The Java documentation calls the size a suggestion that a platform may ignore, and the memory counts towards the limit. In an
interview, write the loop with your own stack instead.

> 💡 **C++ remains the CP default**, and honestly so: no warm-up, no GC, a faster
> **constant factor** (the hidden per-operation cost that big-O deliberately
> ignores — two O(n) programs can still differ tenfold), and the STL (`sort`,
> `set`, `priority_queue`, `gcd`, `next_permutation`) plus the fact that many
> editorials and reference code are in C++. If language overhead repeatedly
> becomes your bottleneck, learning C++ is pragmatic. If you want CP as a
> **Kotlin-friendly interview accelerator**, Kotlin remains viable—just respect
> I/O, allocation, recursion depth, and boxing.

### A complete competitive Kotlin template

Copy this as your starting file. It wires buffered token input, buffered output, and a
multi-test-case skeleton.

```kotlin
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.StringTokenizer

// 1. input pipeline
private val reader = BufferedReader(InputStreamReader(System.`in`))
private var tokenizer = StringTokenizer("")

private fun next(): String {
    while (!tokenizer.hasMoreTokens()) {
        val line = reader.readLine()
            ?: throw NoSuchElementException("Unexpected end of input")
        tokenizer = StringTokenizer(line)
    }
    return tokenizer.nextToken()
}
private fun nextInt() = next().toInt()
private fun nextLong() = next().toLong()
private fun nextDouble() = next().toDouble()
private fun nextIntArray(n: Int) = IntArray(n) { nextInt() }

// 2. output pipeline: every answer lands here, nothing prints until the end
private val out = StringBuilder()

// 3. orchestration
fun main() {
    val testCases = nextInt()         // only when the statement starts with t
    repeat(testCases) {
        solve()
    }
    print(out)                        // single flush at the end
}

// 4. exactly one test case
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

1. `reader` + `tokenizer` form the input pipeline. `next()` refills tokens only
   when the current line is exhausted; contest input guarantees a next token.
2. `out` — a `StringBuilder` — is the output pipeline. Every test appends its
   answer, and `main` performs one final write.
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

If the statement has **one case and no leading count**, remove the `testCases`
and `repeat` lines and call `solve()` once. `nextIntArray(n)` stores all values;
if the algorithm only needs a running sum or count, process each `nextInt()`
directly and save O(n) memory.

Two further habits: widen before multiplying (`x.toLong() * y`, not
`(x * y).toLong()`), and prefer an explicit stack or queue to recursion for deep
graph traversals, because JVM recursion depth is limited by the runtime.

For a single small interview-style call, this scanner/template would be needless
ceremony; for a token-heavy contest it is part of the acceptance plan.

> 📖 **Go deeper:** [26 · Templates](26-templates.md) ·
> [25 · Kotlin Toolkit](25-kotlin-toolkit.md) ·
> [Kotlin Playground](https://play.kotlinlang.org/)

---

## 5. The CP topic ladder

Beyond interview DSA lies a deep ladder of topics. You do **not** need most of
these for interviews—this map is for the CP path. Problem difficulty varies
widely, so the table deliberately avoids mapping topics to exact ratings.

Use this table as a **routing map**, not as teaching. Learn selection and proofs
in the canonical chapters:

| Contest need | Operational choice | Canonical chapter |
|---|---|---|
| Fast lookup/counts | Hash when keys are wide; direct-address array when keys are small and bounded | [05 · Hashing](05-hashing.md) |
| Contiguous or inward scans | Use a window only when moving an endpoint can repair the invariant | [06 · Two Pointers and Sliding Window](06-two-pointers-and-sliding-window.md) |
| Monotone answer space | Define `feasible(x)` and binary-search the first/last true value | [07 · Binary Search](07-binary-search.md) |
| Repeated min/max | Heap: O(log n) update, O(1) peek | [12 · Heaps and Priority Queues](12-heaps-and-priority-queues.md) |
| Traversal/connectivity | BFS/DFS for static reachability; **disjoint set union (DSU, also called union-find)** for repeated unions | [13 · Graphs Fundamentals](13-graphs-fundamentals.md), [14 · Graphs Advanced](14-graphs-advanced.md) |
| Best/count ways | Define state, transition, base case, and evaluation order | [17 · Dynamic Programming](17-dynamic-programming.md) |
| Modular/prime work | Check overflow and modulus assumptions before using formulas | [19 · Math and Number Theory](19-math-and-number-theory.md) |
| Point updates + range queries | Prefix sums for static data; Fenwick/segment tree when updates matter | [20 · Advanced Data Structures](20-advanced-data-structures.md) |

The cost budget behind every choice belongs in [03 · Complexity
Analysis](03-complexity-analysis.md); Kotlin implementations belong in [25 ·
Kotlin Toolkit](25-kotlin-toolkit.md) and [26 · Templates](26-templates.md).
For specialised CP-only topics without a dedicated chapter here, use
[CP-Algorithms](https://cp-algorithms.com/) and the handbook in the references.

Each row below names a topic and says **what having it unlocks** — read it as a
shopping list, not a syllabus. Where the guide already teaches the idea, the
chapter is linked; everything else lives in the references.

| Area | Topic | What it is → what it unlocks |
|------|-------|------------------------------|
| **Number theory** | Sieve of Eratosthenes | Every prime below `n` in one pass — unlocks bulk factorisation and divisor counts ([19 · Math](19-math-and-number-theory.md)) |
| | Modular arithmetic & modular inverse | Divide under a prime modulus via Fermat or the extended gcd — unlocks every "print the answer mod 10⁹+7" problem |
| | Chinese remainder theorem (CRT) | Combine congruences with coprime moduli — unlocks rebuilding one value from its remainders |
| **Combinatorics** | nCr with modular factorials | Precomputed factorials and their inverses — unlocks O(1) binomials, so counting arguments stop being the bottleneck |
| | Inclusion–exclusion | Add, then subtract the overlaps — unlocks counting "at least one of these holds" without double-counting |
| **Advanced graphs** | Dijkstra / MST (Prim, Kruskal) | Shortest paths / minimum spanning tree — unlocks cost-optimal routing and connection ([14 · Graphs Advanced](14-graphs-advanced.md)) |
| | Strongly connected component (SCC) + condensation (Tarjan/Kosaraju) | Collapse each mutually-reachable group into one node — unlocks running acyclic algorithms on a cyclic graph |
| | Max flow / bipartite matching | Push flow through a capacity network — unlocks assignment, scheduling and minimum-cut arguments |
| | 2-SAT | Solve boolean constraints via implication SCCs — unlocks "every choice is binary with pairwise rules" problems |
| **Advanced DP** | Bitmask DP | State is a subset encoded in an `Int` — unlocks exact answers over roughly 20 items ([18 · Bit Manipulation](18-bit-manipulation.md)) |
| | Digit DP | Walk the decimal digits carrying a "still tight" flag — unlocks counting numbers in a huge range by digit property |
| | SOS DP (sum over subsets) | Aggregate over all subsets in O(2ⁿ·n) — unlocks subset-indexed counting that is otherwise O(3ⁿ) |
| | Divide-and-conquer / convex hull trick / Knuth | Exploit monotone or convex transitions — unlocks reducing DP complexity by a polynomial factor (e.g. O(n³) → O(n²) with Knuth, O(n²) → O(n log n) or O(n) with D&C / convex hull trick) |
| **Strings** | KMP / Z-function | Linear pattern matching from a prefix-border table — unlocks substring search and period detection ([20 · Advanced Data Structures](20-advanced-data-structures.md)) |
| | Hashing (rolling / polynomial) | Compare substrings in O(1) after O(n) prep — unlocks cheap equality tests between arbitrary slices ([05 · Hashing](05-hashing.md)) |
| | Suffix array / Aho–Corasick | Sorted suffixes / multi-pattern automaton — unlocks repeated-substring questions and many-needle search |
| **Geometry** | Cross product, convex hull | The sign of the cross product orders three points — unlocks orientation tests and the outer boundary of a point set |
| | Line sweep | Process events sorted by one coordinate — unlocks intersection, area and interval problems in O(n log n) |
| **Game theory** | Sprague–Grundy / Nim | Give each position a Grundy number and XOR them — unlocks deciding the winner of impartial games |
| **Range / offline** | Sqrt decomposition | Bucket the array into about √n blocks — unlocks range queries with updates and almost no proof burden |
| | Mo's algorithm | Reorder offline queries so endpoints move little — unlocks range queries when no update structure exists |
| **Persistent** | Persistent segment tree | Share unchanged nodes between versions — unlocks querying the structure as it was at any earlier time |

Note how little of this appears in interviews: **KMP/Z, tries, Dijkstra/MST,
union-find, and basic bitmask/interval DP** occasionally show up in *hard* loops;
the more specialised topics above are usually lower priority for mainstream
interviews. Learn them for contests or role-specific needs, not because a rating
number guarantees interview value.

> 📖 **Go deeper:** [CP-Algorithms](https://cp-algorithms.com/) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) ·
> [USACO Guide](https://usaco.guide/)

---

## 6. A rating roadmap

Improvement in CP is not mysterious. Two rules produce almost all of it:

> 💡 **The two rules of climbing:**
> 1. **Practise slightly beyond your reliable solve range**—hard enough to need
>    a new idea, not so hard that you cannot form a hypothesis. This is
>    deliberate practice, exactly as in
>    [22 · Study Plan](22-study-plan-and-problem-sets.md#1-how-to-actually-learn-dsa).
> 2. **Upsolve every contest** — after each contest, solve the problems you
>    *couldn't* during it. That's where the biggest gains hide (see [§7](#7-upsolving-and-stress-testing)).

```mermaid
flowchart LR
    A["Foundation<br/>implement correctly"] --> B["Core patterns<br/>recognise quickly"]
    B --> C["Core algorithms<br/>prove + implement"]
    C --> D["Advanced structures<br/>choose by constraints"]
    D --> E["Specialised topics<br/>upsolve selectively"]
```

| Stage | What's blocking you | What to drill | Exit signal |
|------|---------------------|---------------|-------------|
| **Foundation** | Reading and implementation accuracy | Basic loops, arrays, strings, simple math, ad-hoc simulation | Finish straightforward tasks without avoidable WA |
| **Core patterns** | Slow recognition | Sorting, greedy, prefix sums, two pointers, binary search, basic number theory | Explain the pattern and target cost before coding |
| **Core algorithms** | Proof and implementation gaps | DSU, BFS/DFS, basic DP, sieve/gcd, collection fluency | Implement from memory and verify invariants |
| **Advanced structures** | Choosing among tools | Fenwick/segment tree, Dijkstra, richer DP, combinatorics, bitmask DP | Match update/query constraints to the simplest structure |
| **Specialised topics** | Breadth on unfamiliar tasks | String algorithms, SCC, flows, **constructive** ideas (build *any* valid answer rather than search for one), advanced DP | Upsolve selectively and record reusable signals |

For **interview purposes specifically**, rating is only a rough signal. Once
standard medium problems feel routine, additional contest time may be less
valuable than mocks, communication, system design, and behavioural prep.

> 📖 **Go deeper:** [22 · Study Plan](22-study-plan-and-problem-sets.md) ·
> [Codeforces EDU](https://codeforces.com/edu/courses) ·
> [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp)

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

`brute.kt` — the obviously-correct oracle. It reads the same input contract and
counts every pair directly, so there is nothing clever left to get wrong:

```kotlin
// brute.kt — O(n^2) per case, correct by inspection
fun main() {
    val tokens = generateSequence(::readLine).joinToString(" ").split(" ")
        .filter { it.isNotEmpty() }.iterator()
    fun nextInt() = tokens.next().toInt()

    val testCases = nextInt()
    val out = StringBuilder()
    repeat(testCases) {
        val n = nextInt()
        val target = nextInt()
        val values = IntArray(n) { nextInt() }
        var pairs = 0L
        for (i in 0 until n) {
            for (j in i + 1 until n) {
                if (values[i] + values[j] == target) pairs++
            }
        }
        out.append(pairs).append('\n')
    }
    print(out)
}
```

`sol.kt` — the same input contract wired to the fast routine from
[§3](#worked-contest-scenario-pair-counts-under-a-sum-target). Only the counting
call differs, which is exactly what you want the comparison to isolate:

```kotlin
// sol.kt — the solution under test
fun main() {
    val tokens = generateSequence(::readLine).joinToString(" ").split(" ")
        .filter { it.isNotEmpty() }.iterator()
    fun nextInt() = tokens.next().toInt()

    val testCases = nextInt()
    val out = StringBuilder()
    repeat(testCases) {
        val n = nextInt()
        val target = nextInt()
        val values = IntArray(n) { nextInt() }
        out.append(countPairsWithSum(values, target)).append('\n')
    }
    print(out)
}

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

Every round starts Python once and Java twice. On one laptop that took about half a second, so all 10,000 rounds need
about an hour and a half. Begin with 200. For many more, let `gen.py` print a few hundred cases into one file, with their number in the first line; both
programs already read several cases, and that also shows leftovers from the previous case. When the outputs differ, the first line that differs tells you
which case it is.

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

> 🏭 **Where this is actually used.** This is property-based and differential
testing under another name: production test suites compare a fast implementation
against a slow reference, and compilers, database engines and serialisation
libraries are routinely fuzzed exactly this way — random inputs, two
implementations, stop on the first disagreement.

> 📖 **Go deeper:** [23 · The Interview Playbook](23-mock-interview-playbook.md#5-testing-without-a-compiler) ·
> [02 · Problem-Solving Framework](02-problem-solving-framework.md) ·
> [Kotlin Playground](https://play.kotlinlang.org/)

---

## 8. Converting CP skill to interview performance

Here's the trap: strong CP habits, applied unchanged, can *lower* your interview
score. CP trains speed and silence; interviews reward communication and clarity.
If you come from CP, **deliberately reverse the six habits below** — this is the
whole translation guide.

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

## Check yourself

1. A problem has `t` up to 10,000 test cases, each with `n` up to 200,000, and says "the sum of `n` over all test cases is at most
   200,000". Is O(n log n) for each case fast enough? What if that sentence were missing?
2. Your program passes the samples and gets "wrong answer on test 3". What are the first four things you do?
3. In a contest with 90 minutes, you have spent 25 minutes on B without a new idea. C and D are unread. What now?
4. The stress test finds no difference in 10,000 rounds, and the judge still says "wrong answer". Name three things that your generator
   perhaps never produced.
5. Test 5 fails with "runtime error" and `n` is 200,000 there. Your solution is a recursive search on a tree. What do you suspect, and what are
   two repairs?

<details>
<summary><b>Answers</b></summary>

1. Yes: together about 200,000 · 18, some 4 million steps. Without the sentence it could be 10,000 · 200,000 · 18 = 36 billion, and you would
   need something else entirely. But note that work which does not depend on `n`, such as clearing an array of size 200,000 in each case, is
   10,000 times 200,000 even with the sentence.
2. Read the statement again, especially the output format and the limits. Try `n = 1`, equal values, negative ones and zero. Check for `Int`
   overflow. Then stress-test against a slow version. Do not change lines at random.
3. Leave B, and note what you know. Read C and D, and take the one for which you have a plan. A solved C is worth more than an unsolved B, and the
   break often helps with B too.
4. Large values (overflow), large `n` (a table that is too small, a stack that is too shallow), and special shapes: all equal, sorted, a tree that is
   one long path, a graph that is not connected. Also check that several test cases in one input work, because leftovers from the previous case never
   show when the generator writes only one.
5. A stack overflow on a path-shaped tree. Run the solution in a thread with a larger stack, or replace the recursion by a loop with your own
   stack.

</details>

You can now read a contest problem for its limits, choose the reading and writing that fits them, react to a verdict with a plan, and find a hidden
mistake with a slow twin of your program. If you enjoyed that, take one contest every week or two, and spend as much time on the problems you did *not*
solve as on the contest.

➡️ This is the end of the reading path. What follows is for looking things up, beginning with
**[25 · Kotlin Toolkit](25-kotlin-toolkit.md)**: the calls, costs and traps behind every solution in this guide.

---

## 📚 References & further reading

**Learn the craft**
- [Competitive Programmer's Handbook (Laaksonen)](https://cses.fi/book/book.pdf) — the free, canonical CP textbook.
- [CP-Algorithms](https://cp-algorithms.com/) — implementation-ready writeups for every topic beyond interview DSA.
- [Codeforces EDU](https://codeforces.com/edu/courses) — interactive courses (ITMO Academy) on binary search, segment trees, and more.

**Practice ladders**
- [CSES Problem Set](https://cses.fi/problemset/) — hundreds of structured tasks across core and advanced topics.
- [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp) — the DP rite of passage.
- [USACO Guide](https://usaco.guide/) — a Bronze→Platinum syllabus with problems and editorials.

**Reference**
- [MIT 6.046 · Design and Analysis of Algorithms](https://ocw.mit.edu/courses/6-046j-design-and-analysis-of-algorithms-spring-2015/) — advanced-algorithms lectures for the theory under CP topics.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [23 · The Interview Playbook](23-mock-interview-playbook.md) | [README](README.md) | [25 · Kotlin Toolkit](25-kotlin-toolkit.md) |

