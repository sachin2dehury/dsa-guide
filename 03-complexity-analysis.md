# 03 · Complexity Analysis

> **How to say, before you run it, whether a piece of code is fast enough.** The chapter
> starts by counting steps with ordinary arithmetic, explains logarithms from halving, and
> only then introduces the notation. After that it covers the cases that need more care:
> recursion, costs that average out, and memory.

You write a function that finds duplicate contacts. On your phone, with 200 contacts, it
is instant. A customer with 50,000 contacts reports that the app freezes. Nothing is broken;
the function simply does far more work on a bigger list, and it was possible to know that
on the day you wrote it. This chapter is how.

**First reading:** from here to the end of section 4, then the short opening of section 5 ("First, what
a function calling itself does"), then section 7 up to "Space of common sorts", then section 8. That is enough for chapters 04–07. Read section 6 when chapter 04
talks about growing lists, and section 5 with
[15 · Recursion](15-recursion-and-backtracking.md) or before merge sort in
[08](08-sorting-and-intervals.md). Section 9 is a lookup table.

**In this chapter:**
[Counting steps](#start-by-counting-steps) ·
[Logarithms](#logarithms-how-many-times-can-you-halve-it) ·
[Why it matters](#1-why-it-actually-matters) ·
[The notations](#2-the-notations-o-omega-theta) ·
[Deriving a bound](#3-deriving-a-bound-mechanically) ·
[The complexity zoo](#4-the-complexity-zoo-with-a-feel-for-scale) ·
[Recursive complexity](#5-recursive-complexity-trees-and-the-master-theorem) ·
[Amortised analysis](#6-amortised-analysis) ·
[Space complexity](#7-space-complexity-including-the-part-everyone-forgets) ·
[Constraints → algorithm](#8-reading-constraints-backwards) ·
[Operation reference](#9-complexity-of-every-operation-you-will-use) ·
[Mistakes](#10-the-mistakes-that-cost-points) ·
[Drills](#11-drills) ·
[How interviewers probe](#-how-interviewers-probe-complexity) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Start by counting steps

Take the simplest loop there is, adding up a list:

```kotlin
fun sum(values: IntArray): Long {
    var total = 0L                      // 1 step
    for (value in values) {
        total += value                  // 1 step for each value
    }
    return total                        // 1 step
}
```

For 5 values that is 1 + 5 + 1 = 7 steps. For 1,000 values it is 1,002. For `n` values it
is `n + 2`. What counts as "one step" is a choice; you could also charge for moving to the
next value and get `2n + 2`. Hold on to that thought, because it is the reason the notation
in section 2 looks the way it does.

Now a loop inside a loop. This counts pairs of equal values:

```kotlin
fun equalPairs(values: IntArray): Long {
    var pairs = 0L
    for (first in values.indices) {
        for (second in first + 1 until values.size) {
            if (values[first] == values[second]) pairs++      // how often does this run?
        }
    }
    return pairs
}
```

With 5 values, the first is compared with 4 others, the next with 3, then 2, 1 and 0:
4 + 3 + 2 + 1 = 10 comparisons. To get a formula for any `n`, write the sum forwards and
backwards and add the columns:

```text
     4  +  3  +  2  +  1
  +  1  +  2  +  3  +  4
  =  5  +  5  +  5  +  5   =  4 × 5 = 20,  which is the sum twice, so the sum is 10
```

There are `n − 1` columns, each adding to `n`, so the number of comparisons is
`n(n − 1)/2`. This sum appears everywhere, so it is worth being able to rebuild it.

Now compare two step counts, one for a method with a fixed start-up cost and one for the pair loop:

| `n` | `3n + 100` | `n(n − 1)/2` |
|---:|---:|---:|
| 10 | 130 | **45** |
| 100 | **400** | 4,950 |
| 1,000 | **3,100** | 499,500 |
| 100,000 | **300,100** | 4,999,950,000 |

At `n = 10` the pair loop is the cheaper one. At 100,000 it does more than ten thousand
times as much work. The 3 and the 100 made a difference only while the input was small;
after that the *shape* of the formula decided everything. When `n` doubles, the first
formula roughly doubles and the second roughly quadruples.

That is the idea behind all of complexity analysis: ignore the details that stop mattering
and describe how the count grows.

**Quick check.** How many times does `work++` run?
(a) `for (i in 0 until n) for (j in 0 until 5) work++`
(b) `for (i in 0 until n) work++` followed by `for (j in 0 until n) work++`
(c) `for (i in 0 until n) for (j in 0 until n) work++`

<details>
<summary><b>Answers</b></summary>

(a) `5n`: five times for each of `n`. Two loops, but it only doubles when `n` doubles.
(b) `2n`: one loop finishes before the other begins, so the counts add.
(c) `n²`: the inner loop runs in full for every value of the outer one, so they multiply.

</details>

### Logarithms: how many times can you halve it?

Someone picks a number from 1 to 16 and tells you "higher" or "lower" after each guess.
Guess the middle and half the numbers are gone: 16 → 8 → 4 → 2 → 1. After four halvings one
number is left.

That count, *how many times can I halve `n` before reaching 1*, is the **logarithm** of `n`
in base 2, written `log₂ n`. So `log₂ 16 = 4`. Read the other way, it says that four 2s
multiplied together make 16: `2 × 2 × 2 × 2 = 2⁴ = 16`. If a number is not a power of two, you
get a fraction: `log₂ 10 ≈ 3.32`. When counting steps we round, because you cannot do a third
of a halving.

What makes logarithms useful is how slowly they grow:

| `n` | Halvings, about | Because |
|---:|---:|---|
| 16 | 4 | 2⁴ = 16 |
| 1,000 | 10 | 2¹⁰ = 1,024 |
| 1,000,000 | 20 | 2²⁰ = 1,048,576 |
| 1,000,000,000 | 30 | 2³⁰ = 1,073,741,824 |

Multiplying the input by a thousand adds only ten steps. If a method halves what is left at
each step, a billion items is not much harder than a thousand. Remember "a thousand is ten
halvings" and you can estimate the rest: 200,000 is a bit under 2¹⁸ = 262,144, so about 18.

Two more facts cover nearly every use:

- **It works for doubling too.** Starting from 1 and doubling, you pass `n` after about
  `log₂ n` steps, because doubling is halving played backwards.
- **`n log n` means doing about `log n` work for each of `n` items.** For a million items
  that is 1,000,000 × 20 = 20 million: closer to one pass over the data than to
  comparing all pairs, which would be 500 billion. Good sorting algorithms cost this much.

You may have met logarithms in base 10, which count divisions by ten. They differ only by a
fixed factor: `log₂ n` is always about 3.32 times `log₁₀ n`. Since we are about to ignore fixed
factors, we just write `log n`.

---

## 1. Why it actually matters

Counting steps gives you three things:

1. **You can judge an idea before coding it.** Fifteen minutes of typing is a high price for
   discovering that a method is too slow.
2. **You can say what is wrong.** "This grows with the square of the input, because I
   re-scan the list for every item" is a diagnosis that already contains the fix.
3. **In an interview, people ask.** An answer with a reason ("each item is added once and
   removed once") carries weight that "it's fast, I think" does not.

> 💡 You will also use it *backwards*. If a problem says there may be 100,000 items, then
> 5 billion pairs is too many, so the intended solution does not compare all pairs. You know
> that before having any idea what the solution is. See
> [§8](#8-reading-constraints-backwards).

> 🏭 **Where this is actually used.** "Requests will grow 10× next quarter; does this stay
> inside the 200 ms budget?" is a growth question. A log parser that takes `n²` steps feels
> fine on a developer's 5,000-line file and falls over on a 5,000,000-line one: a thousand
> times the input, a million times the work.

---

## 2. The notations: O, Omega, Theta

We want a short way to write "grows like `n`" or "grows like `n²`" that does not depend on
how fast the machine is or on whether we charged one step or two for something. That is all
this notation does. It describes the shape of the curve for large inputs (the word is
**asymptotic**) and never a number of milliseconds.

So `n + 2`, `2n + 2` and `3n + 100` are all written **O(n)**, read "order n" or "big O of n".
The pair count `n(n − 1)/2 = n²/2 − n/2` is **O(n²)**. A fixed number of steps, whatever the
input, is **O(1)**.

> 🌍 **Real-world analogy.** Three ways to describe your commute. *"It never takes
more than an hour"* is an upper bound: **O**. *"It always takes at least twenty
minutes"* is a lower bound: **Ω**. *"It takes about forty minutes"* pins both ends
at once — a **tight bound**, written **Θ**. All three statements are true; only the
last one is actually useful to someone planning their day.

| Notation | Means | Plain English | Interview usage |
|----------|-------|---------------|-----------------|
| **O(f)** ("big O") | Upper bound | "grows *no faster than* f" | What you almost always say |
| **Ω(f)** ("omega") | Lower bound | "grows *at least as fast as* f" | Used for "you can't do better than…" arguments |
| **Θ(f)** ("theta") | Tight bound | "grows *exactly like* f" | The precise thing you usually mean by O |

Here is the exact definition, with `T(n)` standing for the step count. `T(n) = O(f(n))` means
you can find a fixed multiplier `c` and a starting size `n₀` such that `T(n) ≤ c·f(n)` for
every `n` from `n₀` onwards.

Try it on `3n + 100`, claiming it is O(n). Choose `c = 4`. We need `3n + 100 ≤ 4n`, which is
the same as `100 ≤ n`. So from `n₀ = 100` onwards it holds, and the claim is proved. Now try to
claim that `n²` is O(n): we would need `n² ≤ c·n`, that is `n ≤ c`, for *every* large `n`. No
fixed `c` can manage that, so the claim is false. That is precisely the sense in which a
square is a different kind of thing from a straight line.

Two consequences:

- **Constants are dropped**, because `c` can absorb them. *(On a real machine they still
  matter; see the warning in §10.)*
- **Only the dominant term survives.** The **dominant term** is the one that grows
  fastest, so past some input size it dwarfs everything else: `n² + 1000n + 10⁶` is
  O(n²), because at `n = 10⁶` the `n²` part is about a thousand times the rest.

```mermaid
flowchart LR
    A["T(n) = 3n² + 50n + 200"] --> B["drop constants:<br/>n² + n + 1"]
    B --> C["keep dominant term:<br/>Θ(n²)"]
```

⚠️ **Technically**, saying "bubble sort is O(n³)" is *true* (O is only an upper
bound) but it is a bad answer. Interviewers expect the **tight** bound. When they
ask "what's the complexity?", answer with Θ even though you'll say the letter O.

### Best / average / worst — and "expected"

| Case | Meaning | Where it matters |
|------|---------|------------------|
| **Best** | Luckiest input | Almost never useful; don't lead with it |
| **Average** | Averaged over *inputs*, assuming they are typical | Hash tables: looking up a key takes a fixed number of steps on average |
| **Worst** | Adversarial input | What you should default to quoting |
| **Expected** | Averaged over the algorithm's *own randomness* | Randomised quicksort, quickselect, skip lists |

The last two are easy to confuse. *Average* trusts the input to be ordinary; *expected*
trusts only the algorithm's own dice. Quickselect, which finds the k-th smallest value by
picking an element at random and discarding everything on the wrong side of it, is the usual
example ([chapter 08](08-sorting-and-intervals.md)):

> *"Randomised quickselect is **expected** O(n) — the expectation is over my random
> pivot choices, not over the input, so no adversary can force the bad case by
> choosing the input. Its worst case is still O(n²), which is why median-of-medians
> exists if you need a worst-case guarantee."*

**Beginner contract — reporting a bound.**

1. Name the input sizes: “`n` numbers and `m` queries.”
2. Choose the case: default to **worst case** unless you explicitly mean average,
   expected, or amortised.
3. Count the dominant work and state the tight growth class.
4. Report auxiliary space separately, including recursion.
5. Give one reason, not just a label.

Example: two full scans of an `n`-element array perform about `2n` visits. The
expected report is: **Θ(n) time and Θ(1) extra space, because the scans are
sequential, not nested.** Saying only “O(n)” is less useful because it hides both
the tightness and the reason.

Use **O** for a safe upper bound, **Ω** for a lower-bound argument, and **Θ** when
the upper and lower growth rates match. The common pitfall is mixing cases:
“hash lookup is O(1)” normally means average/expected behaviour, not an
unqualified worst-case guarantee.

> 📖 **Go deeper:** [Big-O notation (Wikipedia)](https://en.wikipedia.org/wiki/Big_O_notation) ·
> [Best, worst and average case (Wikipedia)](https://en.wikipedia.org/wiki/Best,_worst_and_average_case)

---

## 3. Deriving a bound mechanically

Four rules cover code without recursion. Each is a tidier form of the counting you did above.

### Rule 1 — Sequential code adds (so the max wins)

```kotlin
fun twoScans(numbers: IntArray): Int {
    var sum = 0
    for (value in numbers) sum += value          // O(n)
    var max = Int.MIN_VALUE
    for (value in numbers) max = maxOf(max, value) // O(n)
    // total: O(n) + O(n) = O(2n) = O(n)
    return sum + max
}

fun sortThenScan(numbers: IntArray): Int {
    val sorted = numbers.sorted()                // O(n log n)
    var sum = 0
    for (value in sorted) sum += value           // O(n)
    // total: O(n log n) + O(n) = O(n log n)  ← the larger term dominates
    return sum
}
```

### Rule 2 — Nested loops multiply

```kotlin
fun rectangularWork(n: Int, m: Int): Int {
    var work = 0
    for (i in 0 until n)           // n iterations
        for (j in 0 until m)       // × m iterations
            work++                 // × O(1)
    return work                    // O(n · m)
}
```

⚠️ **But count the *actual* iterations, not the loop nesting depth.** The next two both have
a loop inside a loop. The first is the pair loop again. In the second the inner loop
continues from where it last stopped, and that changes everything:

```kotlin
fun triangularWork(n: Int): Int {
    var work = 0
    for (i in 0 until n)
        for (j in i until n)       // n, then n-1, then n-2, ...
            work++
    // total = n + (n-1) + ... + 1 = n(n+1)/2 = O(n²)   ← still quadratic
    return work
}
```

```kotlin
// `shouldAdvance` stands in for whatever the window's own test is. The bound does
// not depend on how often it says yes, as long as each test is one step.
fun totalInnerSteps(n: Int, shouldAdvance: (Int) -> Boolean): Int {
    var j = 0                                   // declared OUTSIDE the outer loop
    for (i in 0 until n) {
        while (j < n && shouldAdvance(j)) j++   // j NEVER resets to i
    }
    return j   // ≤ n, whatever shouldAdvance does
}
// O(n) total, NOT O(n²) — j advances at most n times across the whole run.
// This is the two-pointer / sliding-window argument. Say it out loud.
```

Suppose `n = 4`. If the test says yes every time, the inner loop runs 4 times when `i` is 0 and never
again: 4 inner steps in all, not 16. If the test depends on something else in the program that changes as
`i` moves, the steps may be spread out, say 3, then 0, then 1, then 0. The total still cannot pass 4,
because `j` climbs from 0 to `n` once and nothing sends it back.

> 🎯 **What to look for**: if an inner pointer never resets, the nested loop is **linear**,
> not quadratic. This one insight is why [sliding window](06-two-pointers-and-sliding-window.md)
> and [monotonic stack](09-stacks-and-queues.md) are O(n) despite looking O(n²).

### Rule 3 — Halving gives a log

```kotlin
fun halvingSteps(n: Int): Int {
    var remaining = n
    var steps = 0
    while (remaining > 0) { remaining /= 2; steps++ }
    return steps      // O(log n) — n → n/2 → n/4 → … → 1 → 0
}
```

For `n = 10` the values are 10, 5, 2, 1, 0: four steps. Any process that divides the
remaining work by a fixed factor each time runs about `log n` times, whether the factor is
2 or 10.

Compare that with subtracting: `remaining -= 2` would take `n/2` steps, which is O(n).
Dividing gives a logarithm; subtracting a fixed amount does not.

### Rule 4 — The cost of the body counts

A line of code is not always one step. Library calls hide loops:

```kotlin
// 👎 Looks O(n). Is O(n²).
fun allPrefixes(text: String): List<String> {
    val result = mutableListOf<String>()
    for (i in 0..text.length) {
        result.add(text.substring(0, i))   // substring COPIES i chars — O(i), not O(1)
    }
    return result                          // 0 + 1 + … + n chars copied = O(n²)
}
```

```kotlin
// 👎 Looks O(n). Is O(n²).
fun copyByConcat(text: String): String {
    var out = ""
    for (character in text) { out += character } // `+=` builds a NEW string, copying all of `out`
    return out
}
```

```kotlin
// 👍 O(n)
fun copyByBuilder(text: String): String {
    val builder = StringBuilder()
    for (character in text) { builder.append(character) } // amortised O(1) per append — see §6
    return builder.toString()
}
```

To see how much this costs, build a 5-character string with `+=`. Java and Kotlin strings
cannot be changed, so each `+=` makes a new one and copies the old characters into it: 0,
then 1, 2, 3, 4 characters copied, 10 in all, which is the `n(n − 1)/2` sum again. A
`StringBuilder` keeps spare room and usually just writes the new character.

Other library calls that are not one step: `list.removeAt(0)` (O(n)),
`list.contains(x)` (O(n)), `set.toList()` (O(n)), copying an array into a result
(O(n)), `PriorityQueue.remove(obj)` (O(n)), comparing two strings (O(L)).

### The general procedure

```mermaid
flowchart TD
    A["Read the code"] --> B["For each loop:<br/>how many iterations,<br/>as a function of n?"]
    B --> C["For the body:<br/>is it really O(1)?<br/>check hidden copies"]
    C --> D["Multiply nested,<br/>add sequential"]
    D --> E["Recursive?<br/>→ recurrence + tree §5"]
    E --> F["Any structure that<br/>resizes/pops-once?<br/>→ amortised §6"]
    F --> G["Drop constants,<br/>keep dominant term"]
```

For a nested-looking two-pointer loop, make the **movement budget** visible:

```mermaid
flowchart LR
    S["start<br/>i=0, j=0"] --> O["outer advances i<br/>at most n times"]
    O --> I["inner advances j<br/>at most n times TOTAL<br/>because j never resets"]
    I --> L["operation ledger<br/>n outer + n inner + O(1) each"]
    L --> T["T(n) ≤ c1*n + c2*n + c3"]
    T --> R["Θ(n), not Θ(n²)"]
```

The diagram is a proof obligation: if `j` can move backwards or reset for every
`i`, the `n`-movement budget is false and the linear conclusion no longer follows.

**Numbered procedure for non-recursive code:**

1. Give every independent input its own symbol (`n`, `m`, `L`).
2. Count each loop's actual iterations. Do not infer the answer from indentation.
3. Multiply work that is truly nested; add work that runs one phase after another.
4. Multiply by the cost of the body, including copies, hashing, sorting, and
   output construction.
5. Simplify only at the end: remove constants and lower-order terms.

Small trace: if phase A scans `n` items, phase B sorts them, and phase C scans
again, the ledger is `n + n log n + n`. The expected result is **Θ(n log n)**.
An alternative implementation that uses counting sort may be Θ(n+k), but only
when keys lie in a small range of size `k`. The pitfall is replacing a real body
cost with O(1) because the source line looks short.

### Checking your answer by doubling the input

Sometimes you cannot read the code, or you want to confirm that you counted correctly. Run it
at size `n`, then `2n`, then `4n`, and look at the **ratio** of consecutive times:

| Time multiplies by about | Growth |
|---:|---|
| 1 | O(1) or O(log n) |
| 2 | O(n), or O(n log n) (slightly above 2) |
| 4 | O(n²) |
| 8 | O(n³) |

The reason is simple arithmetic: `(2n)² = 4n²`, whatever constant is in front. This harness
measures the pair loop and the library sort:

```kotlin
import kotlin.random.Random
import kotlin.system.measureNanoTime

// Safe for the values used below (0 to 999,999, few close pairs); widen to Long for arbitrary input.
fun closePairs(values: IntArray): Int {
    var close = 0
    for (i in values.indices)
        for (j in i + 1 until values.size)
            if (values[i] - values[j] in -1..1) close++
    return close
}

var checksum = 0        // using every result stops the JVM from skipping the work as pointless

fun bestMillis(size: Int, work: (IntArray) -> Int): Double {
    val random = Random(size)
    val input = IntArray(size) { random.nextInt(1_000_000) }
    repeat(3) { checksum += work(input.copyOf()) }     // warm-up: let the JVM compile the code
    return (1..5).minOf {
        val copy = input.copyOf()
        measureNanoTime { checksum += work(copy) }
    } / 1e6
}

fun main() {
    for (size in listOf(20_000, 40_000, 80_000)) println("pairs $size: ${bestMillis(size) { closePairs(it) }} ms")
    for (size in listOf(2_000_000, 4_000_000, 8_000_000)) println("sort $size: ${bestMillis(size) { it.sort(); it[0] }} ms")
    println("(checksum $checksum)")
}
```

One run on a desktop JVM gave these times. Yours will differ; the ratios should not differ
much.

| Pair loop | ms | Ratio | | `IntArray.sort()` | ms | Ratio |
|---:|---:|---:|---|---:|---:|---:|
| 20,000 | 47 | | | 2,000,000 | 101 | |
| 40,000 | 198 | 4.2 | | 4,000,000 | 208 | 2.1 |
| 80,000 | 765 | 3.9 | | 8,000,000 | 437 | 2.1 |

Another run of the same program took 117 ms for the first row, giving a ratio of 1.6: the JVM had not finished optimising
the loop. So never trust a single run. The ratios wobble around 4 and 2, because other programs, processor caches and the
JVM's compiler all interfere. Three habits keep such measurements honest: warm the code up
first, take the best of several runs, and use sizes large enough to take tens of
milliseconds. For decisions that matter at work, use a benchmarking library (JMH on the JVM,
Jetpack Microbenchmark on Android), which handles these problems and others for you.

> 📖 **Go deeper:** [Sedgewick · Analysis of Algorithms](https://algs4.cs.princeton.edu/14analysis/) ·
> [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md)

---

## 4. The complexity zoo, with a feel for scale

These are the growth classes you will meet, from slowest-growing to fastest-growing. The
numbers are step counts, ignoring constants. The "typical source" column names things from
later chapters; the part to absorb now is how the right-hand columns explode.

| Class | Typical source | n = 10 | n = 1,000 | n = 10⁶ |
|-------|----------------|--------|-----------|---------|
| **O(1)** constant | hash lookup, array index, math formula | 1 | 1 | 1 |
| **O(log n)** logarithmic | binary search, heap push, balanced-BST op | 3 | 10 | 20 |
| **O(√n)** root | trial division to √n, sqrt decomposition | 3 | 32 | 1,000 |
| **O(n)** linear | one scan, two pointers, BFS/DFS | 10 | 10³ | 10⁶ |
| **O(n log n)** linearithmic | sorting, heap-based sweeps, divide & conquer | 33 | 10⁴ | 2×10⁷ |
| **O(n²)** quadratic | all pairs, simple 2-D DP | 100 | 10⁶ | **10¹²** ❌ |
| **O(n³)** cubic | Floyd–Warshall, interval DP, matrix multiply | 1,000 | **10⁹** ❌ | ❌ |
| **O(2ⁿ)** exponential | all subsets, naive recursion | 1,024 | ❌ | ❌ |
| **O(n!)** factorial | all permutations, brute-force travelling salesman (TSP) | 3.6×10⁶ | ❌ | ❌ |

```mermaid
flowchart LR
    A["O(1)"] --> B["O(log n)"] --> C["O(√n)"] --> D["O(n)"] --> E["O(n log n)"] --> F["O(n²)"] --> G["O(n³)"] --> H["O(2ⁿ)"] --> I["O(n!)"]
```

> 💡 **The rule of thumb**: plan for about **10⁸ simple operations per second**. It is
> deliberately cautious. The pair loop measured above did 3.2 billion comparisons in 0.8
> seconds, because it is a tight loop over an `IntArray`. Code that follows references,
> allocates objects or hashes keys can be far slower per step. Use 10⁸ to rule ideas out,
> not to predict a time.

### Making it visceral

For **n = 10⁶**:

| Complexity | Operations | Feels like |
|---|---|---|
| O(log n) | 20 | instant |
| O(n) | 10⁶ | ~10 ms — instant |
| O(n log n) | 2×10⁷ | ~0.2 s — fine |
| O(n √n) | 10⁹ | ~10 s — too slow |
| O(n²) | 10¹² | ~3 hours — hopeless |

Going from O(n²) to O(n log n) turns three hours into a fifth of a second. No faster
computer does that for you.

---

## 5. Recursive complexity: trees and the Master Theorem

### First, what a function calling itself does

**Recursion** means a function calls itself on a smaller input. Here is a sum written that way:

```kotlin
fun sumTo(n: Int): Int {
    if (n == 0) return 0          // the base case: small enough to answer directly
    return n + sumTo(n - 1)       // solve a smaller problem, then use its answer
}
```

`sumTo(3)` cannot finish until `sumTo(2)` has an answer, which waits for `sumTo(1)`, which
waits for `sumTo(0)`:

```text
sumTo(3)
  waits for sumTo(2)
    waits for sumTo(1)
      waits for sumTo(0) → 0
    1 + 0 → 1
  2 + 1 → 3
3 + 3 → 6
```

Two things can be counted. The **number of calls** is `n + 1`, and each does a fixed amount of
work, so the time is O(n). The **number of calls waiting at once** also reaches `n + 1`. Each
waiting call occupies some memory, so this uses O(n) memory even though the code creates no
list. Section 7 returns to that.

*(On a first pass, go to
[section 7](#7-space-complexity-including-the-part-everyone-forgets) from here. The rest of this section is
for merge sort in chapter 08 and recursion in chapter 15.)*

### Writing the cost as an equation

Counting loops stops working when a function calls itself, because the number
of repetitions is no longer written in the code. Instead you write a
**recurrence** — an equation defining the cost at size `n` in terms of the cost of
the smaller sizes the call delegates to, plus the work the call does itself.

For `sumTo` it is `T(n) = T(n − 1) + 1`: the cost at `n` is the cost at `n − 1` plus one step.

**Merge sort** is the standard example of a function that calls itself twice. To sort a list,
it sorts the left half, sorts the right half, and then merges the two sorted halves by
repeatedly taking the smaller front item. Its recurrence `T(n) = 2T(n/2) + O(n)` reads: *"sorting n
items costs two sorts of half the items, plus O(n) to merge the two halves back
together."* Solving a recurrence means turning that self-reference into a plain
growth class.

### Method 1 — Draw the recursion tree (use this in interviews)

**In one line.** Draw the calls as a tree, total the work on each level, then
multiply by the number of levels.

> 🌍 **Real-world analogy.** You have 8 exam papers to mark. You hand 4 to each of two
assistants, who each hand 2 to two of theirs, and so on. At every layer of that
hierarchy the *whole* pile of 8 papers is still being handled — just by more people
holding fewer each. Work per layer is therefore constant, and the only remaining
question is how many layers deep the hierarchy goes.

Use this four-step method:

1. Write `T(n)` as **recursive calls + non-recursive work**.
2. Draw two or three levels and total the work on each level.
3. Count the number of levels until the base case.
4. Sum the level costs, then separately report maximum recursion depth for space.

**Merge sort:** `T(n) = 2T(n/2) + O(n)`

```mermaid
flowchart TD
    A["n"] --> B["n/2"]
    A --> C["n/2"]
    B --> D["n/4"]
    B --> E["n/4"]
    C --> F["n/4"]
    C --> G["n/4"]
```

| Level | Nodes | Work per node | Work at level |
|-------|-------|---------------|---------------|
| 0 | 1 | n | n |
| 1 | 2 | n/2 | n |
| 2 | 4 | n/4 | n |
| … | … | … | n |
| log₂n | n | 1 | n |

**About log n levels × n work each = O(n log n).** ✅ (Exactly, `log₂ n` halvings make
`log₂ n + 1` levels, counting the bottom one.)

**Now draw it concretely for `n = 8`.** Each box is one call; the number inside is
how many elements that call is responsible for. The right-hand column is the level's
total.

```text
level 0:                [ 8 ]                     merge 8          →  8
                       /     \
level 1:           [ 4 ]     [ 4 ]                merge 4 + 4      →  8
                   /   \     /   \
level 2:       [ 2 ] [ 2 ] [ 2 ] [ 2 ]            merge 2+2+2+2    →  8
               /  \  /  \  /  \  /  \
level 3:      [1] [1] [1] [1] [1] [1] [1] [1]     base case, O(1)  →  8
                                                  ───────────────────────
                                                  4 levels × 8    =  32
```

Read that right-hand column downwards. **Every level totals 8**, because splitting
never creates or destroys elements — it only redistributes the same 8 across more,
smaller calls. The levels stop when pieces reach size 1, and halving 8 reaches 1
after `log₂ 8 = 3` halvings, so there are `3 + 1 = 4` levels.

Generalising that drawing: `(log₂ n + 1)` levels × `n` work per level = **Θ(n log n)**. ✓
The constant in front changes nothing — 32 for `n = 8` is still `c · n log n`.

The recursion stack, by contrast, follows only **one** branch at a time: the left
call must finish before the right one starts, so at most one root-to-leaf path is
live. Depth is therefore Θ(log n), not Θ(n).

**Naive Fibonacci:** `T(n) = T(n−1) + T(n−2) + O(1)`. Draw it and the shape is
completely different — the tree is *unbalanced* and its subproblems *repeat*:

```text
                        fib(5)
                   /              \
              fib(4)              fib(3)   ← already computed under fib(4)
             /      \            /      \
        fib(3)     fib(2)    fib(2)    fib(1)
        /    \     /   \     /   \
   fib(2) fib(1) fib(1) fib(0) ...
```

The left edge subtracts 1 each time, so the tree is about `n` calls deep. Each call makes two more, so the
number of calls is certainly no more than about `2ⁿ`. The true number is smaller, because the right-hand child
shrinks by 2: it grows like `φⁿ`, where `φ ≈ 1.618` is the *golden ratio*. That is Θ(φⁿ). It is still hopeless,
just less so: for `n = 40` it is hundreds of millions of calls rather than a trillion.

The drawing also shows the fix: `fib(3)` is computed twice, `fib(2)` three times.
Remembering each result collapses the tree to **O(n)** because only `n + 1` distinct
subproblems exist, `fib(0)` to `fib(n)` — this is the entire idea of
[dynamic programming](17-dynamic-programming.md).

### Method 2 — The Master Theorem

*This is second-reading material: the tree method above is enough for almost every interview
question.*

**In one line.** The **Master Theorem** is a lookup table that solves the recursion
tree for you, for the one shape that keeps recurring: a problem split into `a` equal
subproblems of size `n/b`, plus `f(n)` work to split and recombine.

For `T(n) = a·T(n/b) + f(n)` with `a ≥ 1`, `b > 1`, compare `f(n)` against
`n^(log_b a)`. Here `log_b a` is "how many times you multiply `b` by itself to get `a`", so
`log₂ 8 = 3`. In the table, `ε` stands for any small positive number: it means the difference
must be a real power of `n`, not merely a logarithm.

1. Read `a` as the number of recursive calls and `b` as the shrink factor.
2. Compute the leaf-growth term `n^(log_b a)`.
3. Compare `f(n)` with that term.
4. Use the matching case only if the recurrence has the required form.

**Where `n^(log_b a)` comes from.** Dividing by `b` takes `log_b n` steps to reach size 1, and level `k`
holds `a^k` nodes. The bottom level therefore holds `a^(log_b n)` leaves, which
rearranges to exactly `n^(log_b a)`. So that term is simply **the work done at the
leaves**. The whole theorem is one comparison: do the leaves outweigh the root's
`f(n)`, does the root outweigh the leaves, or is it a tie?

| Case | Condition | Result | Intuition |
|------|-----------|--------|-----------|
| **1** | `f(n) = O(n^(log_b a − ε))` | `Θ(n^(log_b a))` | Leaves dominate |
| **2** | `f(n) = Θ(n^(log_b a))` | `Θ(n^(log_b a) · log n)` | Every level costs the same |
| **3** | `f(n) = Ω(n^(log_b a + ε))` and regularity holds | `Θ(f(n))` | The root dominates |

**Case 1 worked — leaves dominate: `T(n) = 8T(n/2) + O(n²)`** (naive matrix
multiply). Here `a = 8`, `b = 2`, so `log₂ 8 = 3` and the leaf term is `n³`. The
root only does `n²` work, polynomially less. Going down one level multiplies the
node count by 8 but divides the work per node by only 4, so each level costs **twice
the level above it**: `n²`, `2n²`, `4n²`, … The bottom level swamps everything, and
the answer is the leaf term: **Θ(n³)**.

**Case 2 worked — every level ties: `T(n) = 2T(n/2) + Θ(n)`** (merge sort). `a = 2`,
`b = 2`, `log₂ 2 = 1`, so the leaf term is `n`. The root's `f(n) = n` matches it
exactly — which is precisely what the `n = 8` drawing above showed: 8 units of work
on *every* level. Multiply the shared level cost by the number of levels:
**Θ(n log n)**.

**Case 3 worked — the root dominates: `T(n) = 2T(n/2) + Θ(n²)`.** `a = 2`, `b = 2`,
leaf term `n`. The root does `n²`, polynomially more. Level 1 does
`2 · (n/2)² = n²/2`; level 2 does `4 · (n/4)² = n²/4`. Each level is **half** the one
above, so the total is a geometric series `n²(1 + ½ + ¼ + …) < 2n²`, dominated by its
first term: **Θ(n²)**. That steady shrinking is what the "regularity condition"
requires: for some fixed `c < 1`, the work one level down, `a·f(n/b)`, is at most `c·f(n)`. It stops the
lower levels from ever catching up.

| Recurrence | log_b a | Case | Result | Example |
|---|---|---|---|---|
| `T(n) = 2T(n/2) + Θ(n)` | 1 | 2 | **O(n log n)** | Merge sort |
| `T(n) = 2T(n/2) + O(1)` | 1 | 1 | **O(n)** | Tree traversal |
| `T(n) = T(n/2) + Θ(1)` | 0 | 2 | **O(log n)** | Binary search |
| `T(n) = T(n/2) + Θ(n)` | 0 | 3 | **O(n)** | Quickselect (best case) |
| `T(n) = 2T(n/2) + Θ(n log n)` | 1 | — | **O(n log² n)** | *(gap case — Master Theorem doesn't apply)* |
| `T(n) = 8T(n/2) + O(n²)` | 3 | 1 | **O(n³)** | Naive matrix multiply |
| `T(n) = 7T(n/2) + O(n²)` | log₂ 7 ≈ 2.807 | 1 | **O(n^(log₂ 7))** | Strassen |

> 🎤 **Interview reality:** you will rarely be asked to *apply* the Master Theorem by
> name, but you will often be asked "why is merge sort n log n?" The **recursion
> tree** answer — "log n levels, n work per level" — is the one that lands. Know the
> theorem so you're not surprised; use the tree to explain.

**When to use which method.** Prefer a recursion tree when you can see level
costs; use the Master Theorem for standard equal-size divide-and-conquer; use
unrolling when the input shrinks by one or the recurrence does not fit the
theorem. A common pitfall is forcing `T(n-1)` into the Master Theorem—it requires
subproblems of size `n/b`, not `n-1`.

### Method 3 — Substitution / unrolling

For non-standard recurrences, unroll a few terms and find the pattern:

`T(n) = T(n−1) + n` → `n + (n−1) + (n−2) + … + 1` = **O(n²)**
`T(n) = T(n−1) + 1` → **O(n)** *(and note: O(n) stack depth too)*
`T(n) = 2T(n−1) + 1` → **O(2ⁿ)** *(Towers of Hanoi, subsets)*
`T(n) = n·T(n−1)` → **O(n!)** *(permutations)*

The steps are: expand two or three times, identify the resulting sum/product,
stop at the base case, then bound the expression. For
`T(n)=T(n-1)+n`, expansion gives `n+(n-1)+...+1`; the expected result is
`n(n+1)/2 = Θ(n²)`. Unrolling is slower than the Master Theorem on standard
divide-and-conquer, but it works on more recurrence shapes.

### Complexity of backtracking

Count the **leaves** of the decision tree, then multiply by the work per leaf:

| Problem | Decision tree | Complexity |
|---|---|---|
| All subsets of n items | 2 choices per item | **O(n · 2ⁿ)** — 2ⁿ subsets, O(n) to copy each |
| All permutations of n items | n! orderings | **O(n · n!)** |
| Combinations C(n, k) | C(n,k) leaves | **O(k · C(n,k))** |
| [N-Queens](https://leetcode.com/problems/n-queens/) | n choices per row, heavily pruned | **O(n!)** upper bound; far better in practice |

Beginner procedure:

1. Count choices at each depth.
2. Count the maximum depth.
3. Bound the number of leaves.
4. Add work done at each node and the cost of copying each completed answer.
5. Report stack/path space separately from the size of the returned answers.

For subsets of `[a,b]`, the decision trace has two choices per item
(exclude/include), so it returns `[ ], [a], [b], [a,b]`: `2² = 4` leaves.
Generating the choices is Θ(2ⁿ); materialising every length-up-to-`n` list costs
Θ(n·2ⁿ). Memoisation is an alternative only when different branches reach the
same reusable state. Pruning helps runtime in practice but does not improve the
worst-case bound unless you can prove how many branches it removes.

⚠️ **Don't forget the copy cost.** `result.add(current.toList())` inside a backtracker
is O(n) per solution, not O(1) — which is exactly why subsets is `n · 2ⁿ` and not
`2ⁿ`.

> 🏭 **Where this is actually used.** Divide-and-conquer recurrences are what a
database or query engine is reasoning about when it costs a merge join against a
nested-loop join, and what makes external merge sort the standard way to sort a file
larger than memory. The exponential-tree shape is the one to recognise in the wild:
a recursive config or dependency resolver that re-derives the same subresult on
thousands of branches is the production version of naive Fibonacci, and caching
those subresults is the same fix.

> 📖 **Go deeper:** [Master theorem (Wikipedia)](https://en.wikipedia.org/wiki/Master_theorem_%28analysis_of_algorithms%29) ·
> [MIT 6.006 · Introduction to Algorithms](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/) ·
> [17 · Dynamic Programming](17-dynamic-programming.md)

---

## 6. Amortised analysis

You add 100,000 items to a list one at a time. Most additions are instant. Now and then the
list is full, and has to move everything to a bigger array first. Is adding to a list fast or
slow? Quoting the slowest addition would be misleading, because it is so rare.

**Amortised** cost is the total for a long sequence of operations, divided by the number of
operations, in the *worst* such sequence. No luck or typical input is assumed, so it is
a guarantee about the total, not an average over cases.

> 🌍 **Real-world analogy.** You pay your car insurance once a year, not per journey.
The day the bill lands is expensive, but nobody says "driving costs £600 per trip" —
they divide the bill across the year's driving. Amortised analysis is that division,
with one extra guarantee: the big bill provably cannot arrive more often than the
schedule allows, no matter how you drive.

This matters because several structures you use constantly have an occasional
expensive operation that is *paid for* by many cheap ones.

### The canonical proof: dynamic array append

Use a hypothetical growable array that **doubles** its capacity when full. The
doubling copy is O(n). So is `add()` O(n)? Java/Kotlin JVM `ArrayList` actually
grows by roughly 1.5×, but that is still geometric and has the same amortised proof.
`MutableList` itself is an interface; this section is specifically about an
array-backed implementation such as `ArrayList`.

**No — it's amortised O(1).** Here's the aggregate argument:

Starting from capacity 1, inserting `n` elements triggers copies of the old
capacities `1, 2, 4, 8, …`, each strictly smaller than `n`. The total copy work is:

```text
1 + 2 + 4 + … + c  =  2c − 1  <  2n      (c = largest old capacity, and c < n)
```

That's a geometric series, so **total work for n appends is O(n)**, giving
**O(1) amortised per append**. ✅

```mermaid
flowchart LR
    A["full at 1<br/>copy 1"] --> B["full at 2<br/>copy 2"] --> C["full at 4<br/>copy 4"] --> D["full at 8<br/>copy 8"] --> E["… all copies<br/>together &lt; 2n"]
```

**Don't take that on trust — count it.** Charge 1 unit per element written and 1 unit
per element copied during a resize, starting from capacity 1.

| Append | Capacity before → after | Cost of this append | Running total | Average so far |
|---|---|---|---|---|
| 1 | 1 → 1 | 1 write = **1** | 1 | 1.00 |
| 2 | 1 → 2 | 1 copy + 1 write = **2** | 3 | 1.50 |
| 3 | 2 → 4 | 2 copies + 1 write = **3** | 6 | 2.00 |
| 4 | 4 → 4 | 1 write = **1** | 7 | 1.75 |
| 5 | 4 → 8 | 4 copies + 1 write = **5** | 12 | 2.40 |
| 6 | 8 → 8 | 1 write = **1** | 13 | 2.17 |
| 7 | 8 → 8 | 1 write = **1** | 14 | 2.00 |
| 8 | 8 → 8 | 1 write = **1** | 15 | 1.88 |
| 9 | 8 → 16 | 8 copies + 1 write = **9** | 24 | 2.67 |

Read the last column, not the third. Individual appends cost 1, 2, 3, 1, 5, 1, 1, 1,
9 — spiky and unbounded. But the **average never escapes 3**, and it never will.

**Why it can't.** The resize that copies `c` elements only happens when the array is
full at capacity `c`, and the previous resize left it half full at `c/2`. So `c/2` items have been
added since then, counting the one that triggered that resize. If each of them sets aside 2 units,
that pays for the `c` copies. Every expensive append
arrives pre-paid.

⚠️ The worst case for *one* append is still Θ(n): append 9 above really did cost 9
units. Amortised O(1) is a promise about the total, not about any single call. Say
both halves in an interview: **Θ(1) amortised, Θ(n) for one unlucky append.**

To prove an amortised bound:

1. Choose a whole sequence of operations, not a random input.
2. Count how many times one item can cause expensive work.
3. Sum that work across the sequence.
4. Divide by the number of operations.

Aggregate counting is usually simplest. The accounting method below is an
alternative proof of the same guarantee. The pitfall is calling amortised
analysis “average case”; no probability assumption is involved.

> 💡 **Why *doubling* specifically?** Growing by a constant amount (say +10) gives
> resizes at 10, 20, 30, … and total copy work `10 + 20 + … + n = O(n²)` — an
> arithmetic series, so **O(n) amortised per append**. Multiplicative growth is what
> makes the series geometric and therefore bounded. This is a genuinely common
> follow-up; the answer is "doubling sizes add up to less than twice the
> last one; evenly spaced sizes add up to something quadratic."

### The accounting (banker's) method

Charge each cheap operation slightly more than it costs and save the surplus as
"credit" to pay for the rare expensive one.

**Two-stack queue** ([09 · Stacks & Queues](09-stacks-and-queues.md)): `push` onto
stack A; `pop` moves everything from A to B when B is empty, then pops from B. A
single `pop` can be O(n) — but **each element is moved from A to B at most once in
its lifetime**. Charge 4 units at push: push to A, later pop from A, push to B, and
the final pop from B. Every unit of work is then prepaid. **O(1) amortised.**

### Where amortised bounds show up

| Structure / technique | Operation | Amortised | Why |
|---|---|---|---|
| Dynamic array | append | O(1) | Doubling → geometric series |
| Hash map | insert | O(1) on average | Rehashing is amortised; the bucket lookup is an average, given well-spread keys |
| Two-stack queue | pop | O(1) | Each element transferred once |
| [Monotonic stack](09-stacks-and-queues.md) | per element | O(1) | Pushed once, popped once |
| [Sliding window](06-two-pointers-and-sliding-window.md) | per element | O(1) | Each pointer only moves right |
| [Union-Find](20-advanced-data-structures.md) | find/union | O(α(n)) ≈ O(1) | Path compression + union by rank |
| [Binary heap](12-heaps-and-priority-queues.md) | build (heapify) | O(n) total | Most nodes sit near the bottom and move very little |

The last row deserves its arithmetic, because "`n` items, each moving up to `log n` levels" suggests
O(n log n). A heap is a tree filled level by level, so only the last level can be incomplete. With 15 items every level is
full: 8 are at the bottom
and cannot move down at all, 4 can move 1 level, 2 can move 2, and 1 can move 3:
`8×0 + 4×1 + 2×2 + 1×3 = 11` moves, fewer than 15. In general half the items move 0 levels, a
quarter at most 1, an eighth at most 2, and those fractions add up to less than 1 move per
item. (Strictly this is a careful total for one operation rather than an amortised bound, but
the lesson is the same: add up what really happens instead of multiplying the worst step.)

> 🎤 **The follow-up:** *"Is that worst case?"* The honest answer for a monotonic
> stack is: *"a single step can be O(n) if it pops everything, but across the whole
> run each index is pushed once and popped at most once, so the total is O(n) and
> the amortised per-element cost is O(1)."* Say **both halves** of that sentence.

> 🏭 **Where this is actually used.** Growable buffers rely on this proof: `ArrayList`,
Go slices, C++ `std::vector`, and the resizing of a `HashMap`'s bucket table. It is
also why latency dashboards report p99 as well as a
mean. (*p99* is the time that 99% of requests beat.) An amortised-O(1) structure still has a
slow step now and then, and the request that triggers the resize is the one that lands there.

> 📖 **Go deeper:** [Amortized analysis (Wikipedia)](https://en.wikipedia.org/wiki/Amortized_analysis) ·
> [09 · Stacks & Queues](09-stacks-and-queues.md) ·
> [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md)

---

## 7. Space complexity, including the part everyone forgets

**Space complexity** is counted the same way as time, but for memory. In interviews it
usually means **auxiliary space**: the extra memory your algorithm uses beyond its input.
Reversing an array by swapping its ends needs three variables whatever the length, so it is
O(1) extra. Building a reversed copy needs a second array, so it is O(n) extra.

Audit it in this order:

1. Fixed scalars and indices.
2. Containers whose size grows with input.
3. Temporary copies made by library calls.
4. Maximum recursion depth × per-call state.
5. Required output, stated separately by convention.

The step people miss is number 4. `sumTo(n)` from section 5 creates no collection, yet it
keeps `n + 1` calls waiting, so it uses O(n) memory.

| Source | Counts? | Note |
|--------|---------|------|
| Input array | ❌ usually not | You didn't allocate it — but say so explicitly |
| Output array | ⚠️ by convention often excluded | State your convention: *"O(1) auxiliary, excluding the O(n) output"* |
| Extra arrays/maps/sets | ✅ | The obvious part |
| **Recursion call stack** | ✅ **and it's the one people forget** | Depth × frame size |
| Sorting | ✅ | Depends on the algorithm — see below |

### The recursion stack is real memory

The **call stack** is the region of memory the runtime uses to remember where each
in-progress function call must return to, along with its parameters and locals. One
*frame* per live call. Recursion allocates frames just as surely as
`mutableListOf()` allocates a list — you simply never see the allocation written
down, which is exactly why people forget to count it.

Here is a function that visits a **tree**: items called nodes, each with up to two children
below it ([chapter 11](11-trees-and-bst.md)). The height `h` is the length of the longest path
from the top to the bottom.

```kotlin
class TreeNode(val value: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun dfs(node: TreeNode?) {
    if (node == null) return
    dfs(node.left)
    dfs(node.right)
}
```

This is **O(h)** space where `h` is the tree height — **O(log n)** for a balanced
tree, **O(n)** for a degenerate chain. Saying "O(1) space, it's just recursion" is
wrong and interviewers catch it.

⚠️ **Practical JVM consequence:** each thread has a stack of fixed size, often around 1 MB
or less, so recursion that goes some tens of thousands of calls deep can fail with
`StackOverflowError`. The exact depth depends on the device and on how much each call stores.
With `n = 10⁵`, recursion whose depth grows with `n` is a real risk. The safe fix is to keep
your own stack in an `ArrayDeque` and loop. That uses the same *amount* of memory in O terms,
but takes it from the much larger heap.

### Space of common sorts

| Sort | Auxiliary space | Note |
|---|---|---|
| Merge sort (array) | O(n) | The merge buffer |
| Merge sort (linked list) | O(log n) | Recursion only — no buffer needed |
| Quicksort | O(log n) | Recursion depth, if you recurse on the smaller side |
| Heapsort | O(1) | Fully in place |
| Counting sort | O(k), or O(n + k) when it must keep equal items in order | k = value range |
| Kotlin `IntArray.sort()` | O(log n) typical (may allocate O(n) on run-merge paths) | Dual-pivot quicksort |
| Kotlin `sortedBy` / `Array<T>.sort()` | O(n) | TimSort |

### The time–space trade-off, stated well

> *"I can do this in O(n) time with O(n) space using a hash set, or in O(n log n)
> time with O(1) extra space using an in-place sort such as heapsort. Which do you prefer? If memory is
> the binding constraint I'd sort; otherwise the hash set is better."*

That sentence is worth real points. It shows you know there *is* a trade-off and
that the right answer depends on context. ("**In place**" means the algorithm
rearranges the input rather than building a copy. Check the sort you actually call: the table above
shows that Kotlin's own sorts may use O(log n) or O(n) extra memory.)

> 📖 **Go deeper:** [08 · Sorting & Intervals](08-sorting-and-intervals.md) ·
> [Big-O Cheat Sheet](https://www.bigocheatsheet.com/)

---

## 8. Reading constraints backwards

Problem statements include limits such as "at most 100,000 items". They are there because the
author has a particular growth class in mind, so you can read them as a hint.

> 🎯 **The decision rule, in one line.** Divide your operation budget (≈10⁸ simple
> operations per second) by `n`, and whatever is left over is how much work you are
> allowed to do *per element*. If `n = 10⁵`, that is roughly a thousand operations
> each — plenty for a `log n` lookup, nowhere near enough for another full scan.

### Reusable question-decoding box

Complexity analysis starts with the contract, not the loops. Use this before
choosing an algorithm:

| Decode field | What to record |
|---|---|
| **Given inputs** | Independent sizes (`n`, `m`, `V`, `E`, value range), data shape, mutability |
| **Expected answer** | Value/index/count/collection, plus one tiny input → output |
| **Constraints / guarantees** | Maximum sizes, sortedness, uniqueness, value bounds, number of queries |
| **Clues** | *all pairs*, *contiguous*, *many queries*, *stream*, *minimum feasible* |
| **Target complexity** | Candidate bounds that fit the largest case, including body and I/O costs |
| **First safe move** | Write the obvious correct method and count its operations before optimising |

> Keep sizes separate until the end. A loop over `n` items nested inside a loop
> over `m` items is O(n·m), not automatically O(n²).

### From a limit to a list of candidates

Use constraints as an elimination process:

1. Multiply the largest independent sizes.
2. Reject candidates that clearly exceed the operation budget.
3. Use value/alphabet/order guarantees to identify cheaper operations.
4. Compare remaining algorithms on memory, worst-case guarantees, and constants.
5. Recheck hidden costs such as output size and string length.

Example: with `n = 100,000`, all pairs mean about `5 × 10⁹` checks, so Θ(n²) is out.
Sorting at about `n log₂n ≈ 1.7×10⁶` comparisons remains plausible, and a hash
scan is even cheaper if extra memory and average-case hashing are acceptable.

The table lists common pairings. The right-hand column names techniques you will meet later;
for now, use the first two. At the top of the smallest ranges the raw count is already high
(`12!` is 479 million), so those rows assume cheap steps or that many branches are cut short.

| Constraint on n | Target complexity | Likely technique |
|---|---|---|
| n ≤ 10–12 | O(n!) | Permutations, brute-force TSP, [backtracking](15-recursion-and-backtracking.md) |
| n ≤ 20–25 | O(2ⁿ) or O(2ⁿ·n) | Subsets, [bitmask DP](17-dynamic-programming.md), meet-in-the-middle |
| n ≤ 100 | O(n³) or O(n⁴) | [Floyd–Warshall](14-graphs-advanced.md), interval DP, matrix chain multiplication (MCM) |
| n ≤ 500 | O(n³) | 3 nested loops, DP on pairs with an inner loop |
| n ≤ 2,000–5,000 | O(n²) | 2-D DP, all pairs, longest common subsequence (LCS) / edit distance |
| n ≤ 10⁵ | **O(n log n)** | [Sort](08-sorting-and-intervals.md), [heap](12-heaps-and-priority-queues.md), [binary search](07-binary-search.md), [segment tree](20-advanced-data-structures.md), [Dijkstra](14-graphs-advanced.md) |
| n ≤ 10⁶ | **O(n)** or O(n log n) | [Two pointers](06-two-pointers-and-sliding-window.md), [prefix sums](04-arrays-and-strings.md), counting, [hashing](05-hashing.md), sieve |
| n ≤ 10⁷–10⁸ | O(n) with a small constant | Single tight pass, `IntArray` only, no boxing |
| Huge numeric/search range supplied compactly—not 10⁹ materialised items | O(log range) checks, times the cost of one check; or O(1) | [Binary search on the answer](07-binary-search.md), math/closed form, matrix exponentiation |

**Other coded messages in constraints:**

| You see | It probably means |
|---|---|
| `1 ≤ nums[i] ≤ n` | Cyclic sort, index-as-hash, or negation marking ([04](04-arrays-and-strings.md)) |
| "answer modulo 10⁹+7" | Counting DP or combinatorics — the count is huge ([19](19-math-and-number-theory.md)) |
| "lowercase English letters" | A 26-slot array beats a HashMap; or a 26-bit bitmask ([18](18-bit-manipulation.md)) |
| "the array is sorted" | [Two pointers](06-two-pointers-and-sliding-window.md) or [binary search](07-binary-search.md) — the sortedness is *given* for a reason |
| "in-place" / "O(1) extra space" | Pointer manipulation, XOR, index marking, in-place reversal |
| "return any valid answer" | No tie-breaking/optimisation may be needed, but greedy still requires a proof; backtracking may still be necessary |
| "the graph may contain cycles" | Use visited/visiting state for traversal or cycle detection; topological sorting applies only after establishing a DAG (or to detect that no order exists) |
| "weights can be negative" | Not Dijkstra → [Bellman–Ford](14-graphs-advanced.md) |
| "stream" / "you cannot store all input" | [Heap](12-heaps-and-priority-queues.md), reservoir sampling, or a sketch structure |
| very large `k` but small `n` | The answer likely cycles — find the period |

> 🎯 **Use this in the room.** *"n is up to 10⁵ and I need to consider pairs, so an
> O(n²) approach is out. That points me at sorting, a hash map, or binary search."*
> You have just narrowed the search space out loud, which is exactly the behaviour
> the problem-solving axis rewards.

Here is that elimination as a decision trace for `n = 100,000`:

```mermaid
flowchart TD
    C["n = 100,000<br/>budget roughly 10^7–10^8 simple ops"] --> A{"candidate"}
    A -->|"all pairs: ~5*10^9"| N["reject O(n²)"]
    A -->|"sort: ~1.7*10^6 comparisons"| S["keep O(n log n)"]
    A -->|"one scan / hash / pointers: ~10^5"| L["prefer O(n) when valid"]
    A -->|"binary search × scan: n log R"| B["keep if feasibility is monotone"]
    N --> Q["ask what repeated pair work<br/>can be indexed or ordered"]
    S --> V["verify constants + space"]
    L --> V
    B --> V
```

### Worked constraint decode: many immutable range sums

**Problem (paraphrased).** Given an integer array and many inclusive `[l, r]`
queries, return the sum for every requested range. The array never changes.

**Expected result.** For `a = [3,-1,4,2]` and queries `[[0,2],[1,3]]`, return
`[6,5]`.

| Question decoding | Extracted information |
|---|---|
| **Given inputs** | `n` integers and `q` index ranges |
| **Expected answer** | One sum per query, preserving query order |
| **Constraints / guarantees** | Suppose `n,q ≤ 200,000`; queries are valid; no updates |
| **Clues** | *many queries*, same immutable array, overlapping ranges |
| **Target complexity** | Near O(n+q); O(n·q) can reach `4×10¹⁰` additions |
| **First safe move** | Sum `a[l..r]` separately for each query |

**Approach comparison.**

| Approach | Time | Space | Decision |
|---|---:|---:|---|
| Scan each queried range | O(n·q) worst case | O(1) extra | Correct baseline; eliminated by constraints |
| Build a prefix sum once | O(n+q) | O(n) | Best fit for immutable data |
| Fenwick/segment tree | O((n+q) log n) | O(n) | Unnecessary unless updates are interleaved |

**Algorithm steps.**

1. Build a leading-zero prefix array.
2. For each query `[l,r]`, subtract `prefix[l]` from `prefix[r+1]`.
3. Store each result in the same order as the queries.

The repeated work is summing the same prefixes. Store
`prefix[i] = a[0] + ... + a[i-1]`; then every shared prefix cancels:
`sum(l..r) = prefix[r+1] - prefix[l]`.

```kotlin
fun rangeSums(a: IntArray, queries: Array<IntArray>): LongArray {
    val prefix = LongArray(a.size + 1)
    for (i in a.indices) {
        prefix[i + 1] = prefix[i] + a[i]
    }

    return LongArray(queries.size) { queryIndex ->
        val l = queries[queryIndex][0]
        val r = queries[queryIndex][1]
        prefix[r + 1] - prefix[l]
    }
}
```

**Correctness idea.** `prefix[r+1]` contains every value through `r`;
`prefix[l]` contains exactly the values before `l`. Subtracting removes those
earlier values and leaves precisely `a[l..r]`.

**Code/state walkthrough.** Building from `[3,-1,4,2]` changes `prefix` as
`[0] → [0,3] → [0,3,2] → [0,3,2,6] → [0,3,2,6,8]`. Query `[1,3]`
reads `prefix[4] - prefix[1] = 8 - 3 = 5`. `LongArray` protects the accumulated
sum even though each input element is an `Int`.

**Complexity.** O(n+q) time and O(n) auxiliary space, plus O(q) required output.
No method can beat this in the worst case, Ω(n+q): it must read every query, and queries that
together cover the array force it to read every value.

> 🏭 **Where this is actually used.** This is the reading that capacity planning runs
on: "peak traffic triples at Christmas" is a constraint, and the question of whether
your current design survives it is a growth-rate question with a fixed budget. It is
also how a database decides between an index descent and a full table scan — the
planner's row-count estimate is the `n` in exactly this arithmetic — and how a
service-level-objective budget gets defended in a design review before the code
exists.

> 📖 **Go deeper:** [07 · Binary Search](07-binary-search.md) ·
> [21 · Pattern Recognition](21-pattern-recognition.md) ·
> [Big-O Cheat Sheet](https://www.bigocheatsheet.com/)

---

## 9. Complexity of every operation you will use

These tables are for looking things up. Each chapter derives its own rows, so do not try to
memorise them here.

<details>
<summary><b>Data structures and algorithms: time and space</b></summary>

### Data structures

**Operation costs.**

| Structure | Access | Search | Insert | Delete |
|---|---|---|---|---|
| Array | O(1) | O(n) | O(n) | O(n) |
| Dynamic array | O(1) | O(n) | O(1)* at the end, O(n) elsewhere | O(1) at the end, O(n) elsewhere |
| Singly linked list | O(n) | O(n) | O(1)† | O(1)¶ |
| Doubly linked list | O(n) | O(n) | O(1)† | O(1)† |
| Stack / Deque | O(1) ends | O(n) | O(1)* | O(1)* |
| Hash map / set | — | O(1) avg, O(n) worst‡ | O(1) avg | O(1) avg |
| Balanced BST | O(log n) | O(log n) | O(log n) | O(log n) |
| Binary heap | O(1) peek | O(n) | O(log n) | O(log n) pop |
| Trie | — | O(L) | O(L) | O(L) |
| Union-Find | — | O(α(n)) | — | — |
| Segment tree | — | O(log n) | O(log n) | O(log n) |
| Fenwick tree / binary indexed tree (BIT) | — | O(log n) | O(log n) | — |
| Sparse table | — | O(1)§ | — | — |

**Memory, and what to reach for in Kotlin.**

| Structure | Space | Kotlin/JVM type |
|---|---|---|
| Array | O(n) | `IntArray`, `Array<T>` |
| Dynamic array | O(n) | `ArrayList`, `MutableList` |
| Singly linked list | O(n) | custom `ListNode` |
| Doubly linked list | O(n) | `LinkedList` |
| Stack / Deque | O(n) | `ArrayDeque` |
| Hash map / set | O(n) | `HashMap`, `HashSet` |
| Balanced BST | O(n) | `TreeMap`, `TreeSet` |
| Binary heap | O(n) | `PriorityQueue` |
| Trie | O(Σ·N·L) | custom |
| Union-Find | O(n) | custom |
| Segment tree | O(n) | custom |
| Fenwick tree / binary indexed tree (BIT) | O(n) | custom |
| Sparse table | O(n log n) | custom |

\* amortised · † given a pointer to the node · ‡ O(log n) in Java 8+ once a bucket becomes a tree, if the keys can be ordered · § idempotent operations only (min/max/gcd), no updates ·
¶ **singly**-linked delete is O(1) only at the head or given the *predecessor* —
deleting an arbitrary node you hold a pointer to is O(n), because you must find
the node before it · L = key length · Σ = alphabet size · N = number of keys ·
α = inverse Ackermann (≤ 4 for any realistic n)

### Algorithms

| Algorithm | Time | Space | Note |
|---|---|---|---|
| Linear search | O(n) | O(1) | |
| [Binary search](07-binary-search.md) | O(log n) | O(1) | Requires sorted / monotone |
| [Merge sort](08-sorting-and-intervals.md) | O(n log n) | O(n) | Stable, guaranteed |
| Quicksort | O(n log n) avg, **O(n²) worst** | O(log n) expected, O(n) worst | O(log n) worst only with smaller-side recursion + larger-side iteration |
| Heapsort | O(n log n) | O(1) | Unstable |
| Counting sort | O(n + k) | O(k) | Small integer range only |
| Radix sort | O(d(n + k)) | O(n + k) | Fixed-width keys |
| Quickselect | **O(n) expected**, O(n²) worst | O(1) | k-th element |
| Heapify (build heap) | **O(n)** | O(1) | Not O(n log n) — see §6 |
| [BFS / DFS](13-graphs-fundamentals.md) | O(V + E) | O(V) | |
| [Topological sort](13-graphs-fundamentals.md) | O(V + E) | O(V) | DAG only |
| [Dijkstra](14-graphs-advanced.md) (lazy binary heap) | O((V + E) log V) | O(V + E) | Non-negative weights; stale heap entries |
| Bellman–Ford | O(V·E) | O(V) | Handles negative edges |
| Floyd–Warshall | O(V³) | O(V²) | All pairs |
| Kruskal | O(E log E) | O(V) | Sort + union-find |
| Prim (lazy heap) | O(E log V) | O(V + E) | Stale/candidate heap entries |
| [Knuth–Morris–Pratt (KMP)](20-advanced-data-structures.md) | O(n + m) | O(m) | String matching |
| [Sieve of Eratosthenes](19-math-and-number-theory.md) | O(n log log n) | O(n) | |
| Fast exponentiation | O(log n) | O(1) | |
| [0/1 knapsack DP](17-dynamic-programming.md) | O(n·W) | O(W) | **Pseudo-polynomial** |
| [Longest common subsequence (LCS) / edit distance](17-dynamic-programming.md) | O(n·m) | O(min(n,m)) | |
| [Longest increasing subsequence (LIS)](17-dynamic-programming.md) | O(n log n) | O(n) | Patience/binary-search version |

</details>

**One entry needs a warning: O(n·W) for the knapsack problem.** You have `n` items and a bag
that holds weight `W`; the standard method fills a table with `n × W` cells. That looks as
harmless as O(n·m), but `W` is not a count of anything in the input. It is a single number, and
writing one more zero on the end of it makes the table ten times bigger while the input grew by
one character. A cost that is polynomial in the *value* of a number but exponential in the
number of *digits* needed to write it is called **pseudo-polynomial**. This is why knapsack can
have a table method and still be classed among the problems with no known fast algorithm in
general (NP-hard). In practice: check the size of `W` before choosing that method.

> 📖 **Go deeper:** [Big-O Cheat Sheet](https://www.bigocheatsheet.com/) ·
> [26 · Templates](26-templates.md) ·
> [27 · Cheatsheet](27-cheatsheet.md)

---

## 10. The mistakes that cost points

| # | Mistake | Reality |
|---|---------|---------|
| 1 | "Two nested loops ⇒ O(n²)" | Not if the inner pointer never resets — that's O(n) |
| 2 | Forgetting the recursion stack in space | O(h) minimum; O(n) for a skewed tree |
| 3 | Ignoring the cost of the loop body | `substring`, `+=` on strings, `removeAt(0)`, `contains` on a list |
| 4 | Quoting hash map as O(1) worst case | It's O(1) **average**; worst is O(n) (O(log n) in Java 8+ when keys can be ordered) |
| 5 | Saying heapify is O(n log n) | It's **O(n)** — most nodes are near the bottom ([counted in §6](#6-amortised-analysis)) |
| 6 | Forgetting the copy in backtracking | Subsets is O(n·2ⁿ), not O(2ⁿ) |
| 7 | Saying quicksort is O(n log n) flatly | Average/expected; worst case is O(n²) |
| 8 | Confusing average-case with expected | Average is over inputs; expected is over the algorithm's randomness |
| 9 | Ignoring constants that matter | For `n = 10⁶`, `log n` is about 20, so an O(n) method with 64 slow steps per item loses to an O(n log n) one with 1 |
| 10 | Not counting the output space | Say your convention explicitly |
| 11 | Using n for two different things | In graphs, be explicit: **V** and **E**, not "n" |
| 12 | Forgetting the input-reading cost | If you must read all input, you cannot beat O(n) |
| 13 | Sorting inside a loop | O(n² log n) sneaks in easily |
| 14 | Assuming `k` is small | If k can equal n, "O(n log k)" is "O(n log n)" |
| 15 | Ignoring string length | Comparing strings is O(L); a `HashSet<String>` hashes in O(L) |

> ⚠️ **Mistake 9 deserves emphasis.** Big-O deliberately hides constants, and on
> LeetCode/Codeforces those constants sometimes decide a **time limit exceeded
> (TLE)** verdict. A `HashMap<Int, Int>`
> boxes every key and value and can be several times slower than an `IntArray` of the same
> asymptotic complexity. When an interviewer asks *"would this pass?"*, the answer
> may be about constants rather than growth.

---

## 11. Drills

Work out time and extra space for each before opening the answers. A and B need only section
3. C, D, E and H test hidden costs. F and G need section 5.

```kotlin
// A
fun a(n: Int): Int {
    var count = 0
    var i = 1L
    while (i < n.toLong()) { count++; i *= 2 }
    return count
}

// B
fun b(nums: IntArray): Int {
    var total = 0
    for (i in nums.indices)
        for (j in i until nums.size)
            total += nums[j]
    return total
}

// C
fun c(s: String): List<String> {
    val out = mutableListOf<String>()
    for (i in s.indices)
        for (j in i + 1..s.length)
            out.add(s.substring(i, j))
    return out
}

// D
fun d(nums: IntArray, target: Int): Boolean {
    val seen = HashSet<Long>()
    for (x in nums) { if (target.toLong() - x in seen) return true; seen.add(x.toLong()) }
    return false
}

// E — nums holds no negative values
fun e(nums: IntArray): Int {
    var left = 0; var best = 0; var sum = 0L
    for (right in nums.indices) {
        sum += nums[right]
        while (sum > 100) { sum -= nums[left]; left++ }
        best = maxOf(best, right - left + 1)
    }
    return best
}

// F
fun f(n: Int): Int = if (n <= 1) n else f(n - 1) + f(n - 2)

// G — the standard grid flood fill (see 13 · Graphs Fundamentals). It sinks one
// island in place by overwriting every connected 1 with 0, so the outer scan in
// `g` never re-counts a cell it has already claimed.
fun dfsFlood(grid: Array<IntArray>, r: Int, c: Int) {
    if (r !in grid.indices || c !in grid[0].indices || grid[r][c] != 1) return
    grid[r][c] = 0
    dfsFlood(grid, r + 1, c); dfsFlood(grid, r - 1, c)
    dfsFlood(grid, r, c + 1); dfsFlood(grid, r, c - 1)
}

fun g(grid: Array<IntArray>): Int {
    var count = 0
    for (r in grid.indices)
        for (c in grid[0].indices)
            if (grid[r][c] == 1) { count++; dfsFlood(grid, r, c) }
    return count
}

// H — words are lowercase English
fun h(words: List<String>): Map<String, List<String>> =
    words.groupBy { String(it.toCharArray().sortedArray()) }
```

<details>
<summary><b>Answers</b></summary>

- **A — Θ(log n) time, Θ(1) space.**
  `i` starts at 1 and doubles: 1, 2, 4, 8, … After `k` steps `i = 2^k`, and the loop
  stops as soon as `2^k ≥ n`, which happens at `k = ⌈log₂ n⌉`. The body allocates
  nothing beyond two scalars.
- **B — Θ(n²) time, Θ(1) space.**
  The inner loop runs `n − i` times, so the total is `n + (n−1) + … + 1`. That
  arithmetic series equals `n(n+1)/2 = n²/2 + n/2`; drop the constant ½ and the
  lower-order `n/2` and `n²` is what remains. The body really is one O(1) `+=`.
- **C — Θ(n³) time, Θ(n³) space.** ⚠️ the classic trap.
  There are about `n²/2` valid `(i, j)` pairs, and `s.substring(i, j)` **copies**
  `j − i` characters rather than aliasing them — averaged over all pairs that is about
  `n/3` characters each. So `n² × n = n³` characters are copied, and because every one
  is retained in `out`, the output itself is Θ(n³) characters. The body is not O(1),
  which is the entire lesson of §3 Rule 4.
- **D — Θ(n) average time, Θ(n) space.**
  One pass, with one lookup and one insert per element. Both are O(1) *on average*
  because a good hash spreads keys evenly across buckets. Worst case depends on the
  implementation: the JVM's `HashSet` treeifies an overloaded bucket, so a pessimistic
  total is O(n log n), whereas a textbook chained hash table degrades to O(n²) when
  every key collides. The set can hold all `n` keys.
- **E — Θ(n) time, Θ(1) space.**
  It *looks* quadratic — a `while` nested in a `for` — but `left` is declared outside
  the loop and only ever increases. Over the whole run it can advance at most `n`
  times **in total**, so the inner `while` contributes `n` steps overall rather than
  `n` per iteration. Total `n + n = Θ(n)`. This is the exception from §3 Rule 2.
- **F — Θ(φⁿ) time with φ ≈ 1.618, Θ(n) space.**
  Each call spawns two more, so `2ⁿ` is certainly an upper bound, but a loose one, because the right
  child shrinks by 2 rather than 1. The node
  count obeys the Fibonacci recurrence itself, whose growth rate is the golden ratio
  `φ = (1 + √5)/2 ≈ 1.618`. Space is the deepest single live path,
  `f(n) → f(n−1) → … → f(1)`, so `n` stack frames. Memoising leaves only `n + 1` distinct
  subproblems: Θ(n) time and Θ(n) space.
- **G — Θ(R·C) time, Θ(R·C) space.**
  The double loop touches each of the `R·C` cells once. `dfsFlood` looks like extra
  work nested inside that loop, but it overwrites each `1` with `0`, so no cell is
  ever flooded twice — across the whole run the flood fills total `R·C` visits, not
  `R·C` apiece. Space is the recursion stack, which in the worst case (every cell is
  land) holds one frame per cell.
- **H — Θ(N·L log L) time, Θ(N·L) space.** ⚠️ hidden cost in the body.
  `N` words, and for each one `sortedArray()` sorts its `L` characters in `O(L log L)`.
  The `log L` is easy to miss because it hides inside a library call on a short-looking
  line. Space is one key per word (the groups refer to the original words). A comparison sort is assumed; the JVM may
  sort a long `CharArray` by counting instead. Counting the 26 letters instead of
  sorting produces the same grouping key in `O(L)`, improving the total to Θ(N·L).

</details>

---

## 🎤 How interviewers probe complexity

| Question | What to say |
|---|---|
| *"What's the time complexity?"* | The bound **plus the reason**: *"O(n) — each index enters and leaves the stack at most once."* |
| *"And space?"* | Every allocation, **including the recursion stack**, and your convention on output space |
| *"Is that the worst case?"* | Distinguish worst / average / amortised / expected explicitly |
| *"Can you do better?"* | Either the next upgrade, or a lower-bound argument: *"we must examine every element, so Ω(n) is a floor."* |
| *"Why is heapify O(n)?"* | Most nodes are near the bottom and can move only a level or two; the total is `Σ (n/2^(h+1))·h`, summed over heights `h`, which stays below `n` |
| *"Why does the dynamic array double?"* | Geometric series → O(1) amortised; constant growth gives an arithmetic series → O(n) amortised |
| *"Would this pass with n = 10⁶?"* | Do the arithmetic out loud against the ~10⁸ ops/sec heuristic, and mention constants (boxing, allocation) if relevant |

---

You can now count the steps in a piece of code, name how they grow, check your answer by
doubling the input, and read a limit such as `n ≤ 10⁵` as a hint about which methods are worth
considering.

➡️ Next: **[04 · Arrays & Strings](04-arrays-and-strings.md)** puts this to work on the
simplest data structure there is, and shows how much repeated work you can remove without
using anything more complicated than an array.

---

## 📚 References & further reading

**Deep dives**
- [Big-O notation (Wikipedia)](https://en.wikipedia.org/wiki/Big_O_notation) — the formal O / Θ / Ω definitions behind the intuition used here.
- [Master theorem (Wikipedia)](https://en.wikipedia.org/wiki/Master_theorem_%28analysis_of_algorithms%29) — closed-form solver for divide-and-conquer recurrences `T(n) = aT(n/b) + f(n)`.
- [Amortized analysis (Wikipedia)](https://en.wikipedia.org/wiki/Amortized_analysis) — aggregate, accounting and potential methods behind every "O(1) amortised" claim.
- [Best, worst and average case (Wikipedia)](https://en.wikipedia.org/wiki/Best,_worst_and_average_case) — the distinctions interviewers push on right after you state a bound.

**Lectures & proofs**
- [MIT 6.006 · Introduction to Algorithms](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/) — full lectures on computation models and asymptotic analysis.
- [Sedgewick · Analysis of Algorithms](https://algs4.cs.princeton.edu/14analysis/) — the empirical doubling method for measuring order of growth in practice.
- *CLRS*, ch. 3–4 — the canonical asymptotics + recurrence reference (the substitution method in full).

**Quick reference**
- [Big-O Cheat Sheet](https://www.bigocheatsheet.com/) — one-glance table of time/space for every structure in this guide.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | Drill D — one-pass hash-set complement check, average vs worst case |
| 49 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | [AlgoMonster #49](https://algo.monster/liteproblems/49) | Medium | Drill H — hidden `O(L log L)` sort inside the grouping key |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | [AlgoMonster #51](https://algo.monster/liteproblems/51) | Hard | Backtracking complexity — `O(n!)` pruned upper bound |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | Drill G — flood fill is `Θ(R·C)` total, not per cell |
| 232 | [Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/) | [AlgoMonster #232](https://algo.monster/liteproblems/232) | Easy | Amortised analysis — accounting-method proof for the two-stack queue |
| 303 | [Range Sum Query - Immutable](https://leetcode.com/problems/range-sum-query-immutable/) | [AlgoMonster #303](https://algo.monster/liteproblems/303) | Easy | 🧩 Worked — constraint decode, prefix sums in `O(n + q)` |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [02 · Problem-Solving Framework](02-problem-solving-framework.md) | [README](README.md) | [04 · Arrays & Strings](04-arrays-and-strings.md) |

