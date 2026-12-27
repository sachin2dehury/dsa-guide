# 21 · Pattern Recognition — Reading a Problem and Knowing the Tool

> Every other chapter teaches a tool and then gives you problems for it. In an interview nobody
> tells you which chapter the problem is from. This chapter is about the minutes between reading
> a problem and choosing a method.

You have probably met this already: you finish the chapter on heaps, solve six heap problems,
and feel at home. A week later the same kind of problem turns up without its label, and nothing
comes to mind. The knowledge is there; what is missing is the way to it. That way can be
practised, and it is less mysterious than it looks. The size of the input rules out most
methods. A few words in the statement (*contiguous*, *sorted*, *prerequisites*) suggest two or
three of the rest. Then you check what each of them needs, and usually one is left.

**What you need:** the technique chapters 04–20, at least their first readings. The tables name
tools from all of them.

**First reading:** the walkthrough, the five problems thought through aloud, the constraint
table, and the drills. **Come back for** the keyword tables, the flowcharts, the conditions and
the look-alikes while you practise mixed problems from
[22 · Study Plan](22-study-plan-and-problem-sets.md). They are for looking things up, not for
learning by heart.

**In this chapter:**

- [🧭 The Thesis](#-the-thesis)
- [🧪 Raw Prompt → Algorithm Walkthrough](#-raw-prompt--algorithm-walkthrough)
- [🗣️ Five problems, thought through aloud](#-five-problems-thought-through-aloud)
- [📏 The Constraint Table](#-the-constraint-table)
- [🔑 The Keyword → Tool Table](#-the-keyword--tool-table)
- [🗺️ Decision Flowcharts](#-decision-flowcharts)
- [🔒 The Reverse Map — When Is This Tool Even Legal?](#-the-reverse-map--when-is-this-tool-even-legal)
- [⚖️ Confusable Pairs](#-confusable-pairs)
- [⬆️ From Brute Force to Optimal](#-from-brute-force-to-optimal)
- [🎓 Ten "Name the Tool" Drills](#-ten-name-the-tool-drills)
- [📚 References & further reading](#-references--further-reading)
- [📇 Problem Index](#-problem-index)

---

## 🧭 The Thesis

**Strong solvers do not memorise solutions. They memorise mappings from problem
*signals* to *tools*.**

Experienced solvers scan for **signals**: the size of `n`, words such as
*"subarray"* or *"prerequisites"*, the input shape, and the requested output.
Each signal removes candidates; the remaining tools still need a correctness
argument. This is learnable, not a memory test.

- **Rewording does not hide structure.** Constraints and required operations
  survive changes to the story.
- **Tools recur across problems.** Learning why one fits transfers to new questions.
- **Recognising the tool removes much of the uncertainty.** Once you know "this is
  a binary-search-on-the-answer problem," the implementation becomes far more
  mechanical—but legality, boundaries, and verification still decide correctness.

> 💡 **How to train this:** record a signal **and why it mattered**. "`n` was 20,
> so subset states might fit [dynamic programming (DP)](17-dynamic-programming.md)."
> "*Contiguous* means adjacent with no gaps, so a window is a candidate, not proof."

> 📖 **Go deeper:** [The problem-solving framework](02-problem-solving-framework.md).

---

## 🧪 Raw Prompt → Algorithm Walkthrough

Pattern recognition is **constraint solving**, not keyword bingo. A word such as
“substring” proposes a family; the guarantees decide whether a member is legal.

> 🌍 **Real-world analogy.** To lift the shortest qualifying run of parcels from a
shelf, you must take neighbours, not cherry-pick parcels. Positive weights mean
adding a parcel cannot lighten the run: that physical fact justifies the search.

### The question-decoding card

| Decoder field | What to extract verbatim or paraphrase | What it does to the search space |
|---|---|---|
| **What is given / asked?** | Input shape, permitted operations, exact output, tie-breaking | Separates “return a value” from “return a witness/path/configuration” |
| **Constraints / guarantees** | `n`, value range, sortedness, positivity, graph direction/weights, online/static | Establishes the target complexity and legality conditions |
| **Extracted signals** | Contiguous, order preserved, repeated queries, threshold, dependencies, nearest, top-k | Produces 2–3 candidates—not a verdict |
| **Legal tools** | Candidate + precondition and **invariant** (a fact kept true at every step) | Explaining what stays true removes attractive but unsound choices |
| **Target complexity** | Maximum acceptable time and space at the largest input | Rejects brute force quantitatively |
| **Next diagnostic move** | Tiny counterexample, check whether a quantity is **monotone** (moves only one way), draw states, or trace one operation | Tests the assumption that separates surviving candidates |

```mermaid
flowchart LR
    A["Raw prompt"] --> B["Rewrite given + asked"]
    B --> C["Read constraints<br/>and guarantees"]
    C --> D["Generate 2-3 candidates"]
    D --> E{"Can I state each<br/>legality condition?"}
    E -->|"no"| F["Reject or find a counterexample"]
    E -->|"yes"| G["Match target complexity"]
    G --> H["Trace a tiny sample"]
    H --> I["Commit to algorithm"]
```

### Concrete walkthrough: do not stop at the word “subarray”

**Paraphrased prompt.** Given up to `100,000` **positive** package weights and a
**positive** target `S`, return the minimum length of a contiguous block whose
total is at least `S`; return `0` if no block qualifies.

**Sample / expected output.** `weights=[2,3,1,2,4,3]`, `S=7` → `2`, because
`[4,3]` is the shortest qualifying block.

| Decoder field | Filled-in reasoning |
|---|---|
| **Given / asked** | Positive array; find a minimum-length **contiguous** interval satisfying a lower-bound sum |
| **Constraints / guarantees** | `n≤10^5` rules out checking all `O(n²)` intervals; positivity means removing the left item never increases the sum |
| **Extracted signals** | “contiguous” suggests window/prefix sums; “minimum satisfying” suggests shrink aggressively once valid |
| **Legal tools** | Variable sliding window is legal **because all values are positive**, so right expansion never lowers the sum and left shrinking never raises it |
| **Target complexity** | `O(n)` or `O(n log n)` time; `O(1)` extra space is available |
| **Next diagnostic move** | Ask whether negative values are allowed. If yes, this window proof collapses |

**Brute force.** Start every left endpoint, extend right until the sum reaches
`S`, and keep the minimum: `O(n²)` time. Prefix sums reduce each interval sum to
`O(1)` but still leave `O(n²)` intervals.

**Competing algorithms and trade-offs.**

- Positive values: a sliding window reuses the previous sum instead of resumming.
- Non-negative **values** give non-decreasing prefix sums. Binary-searching the
  first sufficient prefix for each left endpoint therefore works in `O(n log n)`.
- Negative values break both arguments: shrinking may increase the sum, and
  prefixes may decrease. A prefix-sum + monotonic deque handles that harder variant.

- **Correctness idea:** While the window qualifies, record its length and remove
  the leftmost weight. Positive weights make the sum decrease, so once it fails,
  further shrinking cannot help at this `right`.
- **Why discarding `left` is safe:** A discarded `left` already produced a qualifying
  window. Extending that same window later only makes it longer, so it cannot improve
  the recorded answer. The invariant is that `sum` always equals the total from `left`
  through `right`.
- **Kotlin core:** Here `weights` is the input array, `target` is `S`, and `weights.indices` visits valid
  array indices. `sum` is a `Long` so adding many `Int` weights does not overflow an
  `Int`. `left++` uses the current index and then advances it. In the validation lambda,
  `it` means each weight being checked.

```kotlin
fun minLengthAtLeast(target: Long, weights: IntArray): Int {
    require(target > 0) { "target must be positive" }
    require(weights.all { it > 0 }) { "weights must be positive" }
    var left = 0
    var sum = 0L
    var best = Int.MAX_VALUE
    for (right in weights.indices) {
        sum += weights[right]
        while (sum >= target) {
            best = minOf(best, right - left + 1)
            sum -= weights[left++]
        }
    }
    return if (best == Int.MAX_VALUE) 0 else best
}
```

**Dry run** on `weights=[2,3,1,2,4,3]`, `target=7`:

| `right` / added | `sum` before shrinking | Shrink actions | `left` after | `best` |
|---|---:|---|---:|---:|
| `0 / 2` | 2 | none | 0 | `Int.MAX_VALUE` |
| `1 / 3` | 5 | none | 0 | `Int.MAX_VALUE` |
| `2 / 1` | 6 | none | 0 | `Int.MAX_VALUE` |
| `3 / 2` | 8 | record 4; remove 2 → `sum=6` | 1 | 4 |
| `4 / 4` | 10 | record 4; remove 3 → 7; record 3; remove 1 → 6 | 3 | 3 |
| `5 / 3` | 9 | record 3; remove 2 → 7; record 2; remove 4 → 3 | 5 | **2** |

Return `2`, the length of `[4,3]`. ✓

**⏱️ Complexity.** `O(n)` time, including input validation, and `O(1)` extra
space. Each boundary advances at most `n` times; the nested loop is not quadratic.
This is **amortised** analysis: spread the work across all steps, not the
most expensive single step.

> ⚠️ **Keyword-only failure mode:** without the input guard, `weights=[1,-1,5]`,
> `target=5` records length 3, removes 1, and stops at sum 4; it misses `[5]`.
> The decisive signal was **positive weights**, not merely “subarray”.

> 📖 **Go deeper:** [Window proofs](06-two-pointers-and-sliding-window.md) ·
> [Prefix sums](04-arrays-and-strings.md#prefix-sums-1d) ·
> [Monotonic deques](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum).

---

## 🗣 Five problems, thought through aloud

The walkthrough above was tidy: the first idea was right. Real solving is not like that.
Experienced people guess wrong all the time. What they do better is to *find out quickly*. None of the
five problems below has been solved earlier in this guide, and each is told as it might really go,
with the wrong turns left in.

Try each one first. Read the problem, take five minutes, and write down your first idea and one
small input that could break it. Then read on.

### Aloud 1: clearing a debt from both ends

**The problem.** A row of positive numbers. In each step you may take away the first or the last
number of what is left. You want the numbers you took to add up to exactly `x`. What is the
smallest number of steps, or −1 if it cannot be done? Up to 100,000 numbers.

> *"I take from two ends, one at a time, and I want few steps. So I should take big numbers. My
> first idea is: always take the larger of the two ends."*

That is a greedy rule, and [chapter 16](16-greedy.md) says what to do with one: attack it before
you like it.

> *"Let me try `[1, 4, 9, 3]` with x = 5. The rule takes 3. Then the ends are 1 and 9; 9 is too
> much, so 1. Now 1 is missing and the ends are 4 and 9. Stuck. But `1 + 4` works, from the left.
> The rule is wrong."*

It took half a minute. Next comes the honest slow method.

> *"I take some amount from the left and some from the right. If I take `i` from the left, I need
> to know how many from the right. Trying all pairs is about n², 10 billion at this size. Too
> slow. I notice that I keep thinking about two separate pieces, and that is awkward. What about
> the part I do **not** take?"*

This question is the turning point. The numbers taken come from the two ends, so the numbers
*left over* are one piece without gaps.

> *"If I take a sum of x, the rest sums to `total − x`. Few steps means that the rest is long. So
> I want the **longest contiguous piece with sum exactly `total − x`**. That I know. All numbers
> are positive, so a longer window always has a larger sum, and a sliding window is allowed."*

For the example the total is 17, so the rest must sum to 12. The piece `[9, 3]` does. It has
length 2, so the answer is `4 − 2 = 2`.

```kotlin
fun fewestRemovals(numbers: IntArray, x: Int): Int {
    val target = numbers.sumOf { it.toLong() } - x
    if (target < 0) return -1
    var left = 0
    var sum = 0L
    var longest = -1
    for (right in numbers.indices) {
        sum += numbers[right]
        while (sum > target) sum -= numbers[left++]   // positive numbers: safe to shrink
        if (sum == target) longest = maxOf(longest, right - left + 1)
    }
    return if (longest < 0) -1 else numbers.size - longest
}
```

`O(n)` time, `O(1)` extra memory. If `x` equals the total, the target is 0, the window empties
at every step, and `longest` becomes 0: take everything.

**What to remember.** When the thing you choose is in awkward pieces, look at what is *left*.
And if someone now allows negative numbers, the window argument falls, and you go back to
[prefix sums with a hash map](04-arrays-and-strings.md#prefix-sums-1d).

### Aloud 2: bookings that pay

**The problem.** You rent out one camera. Each request has a start, an end and a price. Requests
that overlap cannot both be served; one may start at the moment another ends. What is the most
you can earn? Up to 50,000 requests.

> *"One thing to rent, times that must not overlap. I know this: sort by end, take whatever
> fits. That is the meeting room from chapter 16."*

The problem looks so familiar that the difference is easy to miss. Say aloud what the old
problem *asked*.

> *"The meeting room wanted as **many** as possible. Here I want the most **money**. Does the old
> proof still work? It said: replace the first booking of the best plan by the one that ends
> first, and nothing is lost. Now something can be lost: the price. Two requests, 1 to 3 for
> 10, and 2 to 9 for 100. Earliest end takes the 10. Wrong."*

The method was not refuted by luck but by going through its proof and finding the sentence that
no longer holds.

> *"Can another order save it? Highest price first? One request of 100 for the whole day against
> three of 50. Wrong as well. Price per hour? A short expensive one can block a long day. I will
> stop trying orders. For every request there are two choices, take it or leave it, and the later
> ones depend on which. That is dynamic programming."*

> *"The state. I sort by end time. `best[i]` is the most I can earn with the first `i` requests.
> For request `i` I either leave it, `best[i − 1]`, or take it: its price, plus the best with all
> requests that end no later than its start. How many are those? Looking back one by one is n² in
> the worst case, 2.5 billion. But they are sorted by end, so it is an upper bound: binary search."*

| Sorted by end | Requests ending by its start | Leave | Take | `best` |
|---|---:|---:|---:|---:|
| 1–3 for 10 | 0 | 0 | 10 | 10 |
| 4–6 for 30 | 1 | 10 | 10 + 30 | 40 |
| 2–9 for 100 | 0 | 40 | 0 + 100 | 100 |
| 9–10 for 20 | 3 | 100 | 100 + 20 | 120 |

```kotlin
class Booking(val start: Int, val end: Int, val price: Int)

fun mostMoney(bookings: List<Booking>): Long {
    val sorted = bookings.sortedBy { it.end }
    val best = LongArray(sorted.size + 1)
    for (i in 1..sorted.size) {
        val current = sorted[i - 1]
        var low = 0                         // how many bookings end by current.start?
        var high = i - 1
        while (low < high) {
            val middle = low + (high - low) / 2
            if (sorted[middle].end <= current.start) low = middle + 1 else high = middle
        }
        best[i] = maxOf(best[i - 1], best[low] + current.price)
    }
    return best[sorted.size]
}
```

`O(n log n)` for the sort and for the searches, `O(n)` memory.

**What to remember.** "I know this one" is the most dangerous thought in an interview. Before you
use a known method, ask which words of the known problem have changed, and whether its proof used
them.

### Aloud 3: walking through a few walls

**The problem.** A grid of free cells and walls. You go from the top left to the bottom right, one
cell at a time in four directions, and may break through at most `k` walls on the way. What is
the fewest steps, or −1? The grid is up to 40 by 40, and `k` up to 1,600.

> *"Fewest steps, every step costs the same. That is breadth-first search. The first time I reach a
> cell, I have reached it in the fewest steps, so I mark it and never come back."*

The tool is right and the sentence after it is wrong. How would you notice?

> *"What does the usual argument need? That arriving earlier is never worse. Is that so here? I
> will draw a case with one removal, k = 1."*

```text
S . . .        S start, E end, # wall
# # # .
x . . .        look at the cell x
# # # #
. # # #
. . . E
```

> *"Straight down through the wall, I am at x after 2 steps, with nothing left. Around the right
> side it takes 8 steps, but the removal is still unused. Below x is another wall. The early one is
> stuck there, and everywhere else two walls lie on top of each other. The late one gets through
> and reaches E after 14 steps. If I mark x at the first visit, I refuse the late one and answer
> −1. So arriving early **can** be worse."*

> *"So 'where am I' does not say enough. Two people on the same cell with a different number of
> walls left have different futures. The state must be the cell **and** the number of removals
> left. Then breadth-first search works again, on a larger graph: 40 · 40 · 1,601 (0 to 1,600 left) is 2.6 million
> states with four moves each. That is fine."*

> *"Can I make it smaller? If I have reached this cell before with at least as many removals
> left, and earlier, then the new arrival is no better in any way. So for each cell I store the
> most removals I ever had there, and skip an arrival that has no more than that."*

```kotlin
fun fewestSteps(grid: Array<IntArray>, k: Int): Int {        // 1 = wall, 0 = free
    val rows = grid.size
    val columns = grid[0].size
    val mostLeft = Array(rows) { IntArray(columns) { -1 } }  // -1: never reached
    val queue = ArrayDeque<IntArray>()                       // row, column, removals left
    val first = k - grid[0][0]
    if (first < 0) return -1
    mostLeft[0][0] = first
    queue.addLast(intArrayOf(0, 0, first))
    val directions = arrayOf(intArrayOf(1, 0), intArrayOf(-1, 0), intArrayOf(0, 1), intArrayOf(0, -1))
    var steps = 0
    while (queue.isNotEmpty()) {
        repeat(queue.size) {
            val (row, column, left) = queue.removeFirst()
            if (row == rows - 1 && column == columns - 1) return steps
            for ((rowChange, columnChange) in directions) {
                val nextRow = row + rowChange
                val nextColumn = column + columnChange
                if (nextRow !in 0 until rows || nextColumn !in 0 until columns) continue
                val nextLeft = left - grid[nextRow][nextColumn]
                if (nextLeft > mostLeft[nextRow][nextColumn]) {
                    mostLeft[nextRow][nextColumn] = nextLeft
                    queue.addLast(intArrayOf(nextRow, nextColumn, nextLeft))
                }
            }
        }
        steps++
    }
    return -1
}
```

A negative `nextLeft` is never greater than the stored value, which is at least −1, so walls that
cannot be paid for are refused by the same comparison. Time and memory are `O(rows · columns · (k + 1))`
at worst.

**What to remember.** A wrong *state* is harder to spot than a wrong tool. Ask: could two
arrivals at the same state have different futures? If yes, something is missing. The question is
the same in [dynamic programming](17-dynamic-programming.md#two-diagnostic-questions).

### Aloud 4: the closest sum

**The problem.** You have up to 40 numbers, each between −10⁷ and 10⁷, and a goal. Choose any of
them, or none, so that their sum is as close to the goal as possible. How close can you get?

> *"Choose some numbers for a sum: that is the knapsack. One cell for each possible sum."*

> *"How many cells? 40 numbers of up to 10 million: sums from −400 million to 400 million. 800
> million cells, 40 times over. No. The knapsack needs small **values**, and here they are large.
> What is small is the **count**."*

Forty is an odd number to choose as a limit, and odd limits are messages.

> *"All subsets: 2⁴⁰, about a trillion. No. If it were 20, there would be a million, no problem at
> all. So 40 is 'twice 20'. Can I split? The left 20 numbers have about a million possible sums,
> and so have the right 20. Every choice is one sum from the left plus one from the right."*

> *"But combining every left sum with every right sum is a million times a million, and I am back
> at a trillion. Unless I do not combine them all. If I fix the left sum `a`, I want the right sum
> closest to `goal − a`. Closest value in a list: sort it, and use a binary search. Or sort both
> and move two pointers."*

The pointers are the two-sum method of [chapter 06](06-two-pointers-and-sliding-window.md) with
"closest" instead of "equal": if the sum is too small, only a larger left value can help; if it is
too large, only a smaller right one.

```kotlin
import kotlin.math.abs

fun closestSum(numbers: IntArray, goal: Int): Long {
    fun allSums(from: Int, until: Int): LongArray {
        val sums = LongArray(1 shl (until - from))
        for (mask in 1 until sums.size) {
            val lowest = mask.countTrailingZeroBits()        // one number, plus a smaller mask
            sums[mask] = sums[mask and (mask - 1)] + numbers[from + lowest]
        }
        sums.sort()
        return sums
    }
    val left = allSums(0, numbers.size / 2)
    val right = allSums(numbers.size / 2, numbers.size)
    var i = 0
    var j = right.lastIndex
    var best = Long.MAX_VALUE
    while (i < left.size && j >= 0) {
        val sum = left[i] + right[j]
        best = minOf(best, abs(sum - goal))
        if (sum < goal) i++ else j--
    }
    return best
}
```

On `[5, −7, 3, 5]` with goal 6 the left half gives `−7, −2, 0, 5` and the right half `0, 3, 5, 8`.
The pointers meet `−2 + 8 = 6`: distance 0, from `5 − 7 + 3 + 5`.

Time is `O(2^(n/2) · n)` because of the sorting, here about 20 million steps for each half, and
memory is `O(2^(n/2))`. This way of splitting is called **meet in the middle**.

**What to remember.** Read *every* limit, and ask which one is small. The same question with
numbers up to 100 and a thousand of them would be a knapsack again.

### Aloud 5: a fast team with a weakest member

**The problem.** There are `n` engineers, each with a speed and an efficiency. Choose at most `k`
of them. The performance of a team is the *sum* of the speeds times the *smallest* efficiency in
it. What is the best performance? `n` is up to 100,000, all speeds and efficiencies are positive, speeds up to 100,000 and
efficiencies up to 100 million.

> *"At most k of n, best value: a heap of the k fastest? But a fast engineer with efficiency 1
> ruins the product. The k most efficient? They may be slow. Speed times efficiency for each? Try
> k = 2 and speed 10 with efficiency 5, 6 with 6, 5 with 8. The products are 50, 36, 40, so this
> rule takes the first and the third: `15 · 5 = 75`. All pairs: first and second `16 · 5 = 80`. Wrong."*

Three rules, three failures. It would be easy to go on inventing. Better to ask why the problem is
hard.

> *"Two things pull against each other: the sum wants more people, the minimum wants fewer. If I
> **knew** the minimum, it would be easy: among all engineers with at least that efficiency, take
> the k fastest. So let me try every possible minimum. There are only n of them."*

This is a method worth having: *fix the troublesome quantity, and solve the rest*.

> *"For every minimum, looking for the k fastest again is n². But if I go through the engineers from
> the most to the least efficient, the group I may choose from only grows by one each time. The k
> fastest of a growing group: that is a min-heap of size k, and I keep its sum beside it."*

> *"One doubt. When the heap throws someone out, it may be the engineer I am just looking at, and
> then the real minimum is higher than the one I multiply with. Does that give a wrong answer? No:
> it gives a value that is too **small** for that team, and the true value was already counted
> earlier, when the last member who is really in the team came in. So the maximum is right."*

| In order of efficiency | Heap of speeds after it | Sum | Performance |
|---|---|---:|---:|
| speed 5, efficiency 8 | 5 | 5 | 40 |
| speed 6, efficiency 6 | 5, 6 | 11 | 66 |
| speed 10, efficiency 5 | 6, 10 | 16 | **80** |

```kotlin
import java.util.PriorityQueue

fun bestTeam(speed: IntArray, efficiency: IntArray, k: Int): Long {
    val slowestFirst = PriorityQueue<Int>()
    var sum = 0L
    var best = 0L
    for (i in speed.indices.sortedByDescending { efficiency[it] }) {
        slowestFirst.offer(speed[i])
        sum += speed[i]
        if (slowestFirst.size > k) sum -= slowestFirst.poll()
        best = maxOf(best, sum * efficiency[i])      // efficiency[i] is the smallest so far
    }
    return best
}
```

`O(n log n)` for the sort, `O(n log k)` for the heap. The largest possible value is 10⁵ · 10⁵ · 10⁸ = 10¹⁸, which fits a `Long`. (LeetCode
asks for the remainder modulo 1,000,000,007. Take it once, at the very end; comparing remainders would be wrong.)

**What to remember.** When two quantities fight, fix one of them by going through its values in
order, and keep the other in a structure.

### How the wrong guesses were noticed

| Problem | First guess | What gave it away |
|---|---|---|
| Debt from both ends | Take the larger end | A four-number example, tried at once |
| Paid bookings | The greedy method for *counting* bookings | Going through the old proof: one sentence was no longer true |
| Walls | BFS with one mark per cell | "Can two arrivals at this state have different futures?" |
| Closest sum | Knapsack over sums | Multiplying out the size of the table |
| Team | Three different sort orders | Each failed on three engineers; then asking *why* it is hard |

None of these checks needs talent. They are four habits: do the arithmetic on the limits, try a
tiny example against every rule, say what the known method *assumes*, and ask whether the state
is complete. Give each first idea two minutes of attack before you give it twenty minutes of
typing.

Some signs that you are on the wrong track, even before you find a counterexample:

- you add a third special case;
- you cannot say in one sentence why a step is safe;
- your method never uses something the statement guarantees, such as "sorted" or "positive";
- your cost is far *better* than the limits ask for. If `n` is at most 200 and you have `O(n)`,
  you may have misread the problem.

And one sign of the opposite: the data you store answers exactly the question that the next step
asks, and nothing more.

---

## 📏 The Constraint Table

**The size of `n` is a quick filter**, not an algorithm selector. Work backwards
from the largest input to a plausible operation budget, then check memory and
the work performed inside each state or loop.

For a roughly one-second budget, `10⁸` **simple** operations is a rough upper
screening figure in a compiled language or on the **Java Virtual Machine (JVM)**.
Use the actual time limit when given, not a universal one-second assumption.

> ⚠️ **This is a heuristic, not a law.** Cache behaviour, hashing, allocation,
> `%`, JVM warmup and recursion can change costs by an order of magnitude.
> Ask "which complexity class should I aim for?", not "will 300 million pass
> while 400 million fails?" Near a boundary, choose the safer, faster target.

| `n` up to | Candidate complexity | Tools to investigate | Why this scale suggests them |
|---|---|---|---|
| **≤10** *(sometimes 11–12 with strong pruning)* | `O(n!)`, `O(2ⁿ · n)` | Backtracking over permutations; brute-force orderings | `10!` is about 3.6 million leaves; enumeration may fit, but count work per leaf too |
| **15–20** | `O(2ⁿ)`, `O(2ⁿ · n)` | **Bitmask DP**, meet-in-the-middle | About a million subsets at 20 items makes reuse of subset states plausible |
| **~40** | Roughly `O(2^(n/2))`, plus combining | **Meet-in-the-middle** | Full enumeration is too large; two 20-item halves have about a million subsets each |
| **100–500** | `O(n³)` at the smaller end; measure near 500 | Floyd–Warshall, interval DP (for example matrix chain multiplication, MCM), three-index DP | Cubic work grows from a million to 125 million; 500 is not automatic permission |
| **1,000–5,000** | `O(n²)` | Pair comparisons, two-sequence DP | One to 25 million pair states may fit; [longest common subsequence (LCS)](17-dynamic-programming.md) and edit distance reuse prefix pairs |
| **10⁵ (100k)** | `O(n log n)` | Sort, heap, binary search, segment tree, divide-and-conquer | About 1.7 million comparisons beats the 10 billion required by a pair scan |
| **10⁶ (1M)** | Aim for `O(n)` or `O(n log log n)` | Two pointers, windows, prefix sums, counting sort, sieve | Touch each item a few times; counting sort also needs a manageable value range |
| **10⁷–10⁸** | `O(n)` with a tiny constant | Counting, prefix sums, careful single pass | Input/output and allocations may dominate; even storing all prefixes may exceed memory |
| **10⁹–10¹⁸** as a numeric bound | `O(log n)` iterations or a formula | Answer binary search, closed form, matrix exponentiation, fast doubling | Scanning the numeric range is too large; count feasibility-check cost separately |

A **Fenwick tree**, also called a
[binary indexed tree (BIT)](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree),
is another log-factor option at `10⁵`: it updates and combines stored partial sums
without rebuilding every prefix.

**How to read it in an interview:**

- See `n ≤ 20`? **Subset enumeration may fit; permutation enumeration may not.**
  Estimate states × transitions rather than treating every exponential as equal.
- See `n = 10⁵`? Think **"`O(n log n)` — sort, heap, binary search, or a
  log-factor structure"**, not `O(n²)` (10¹⁰ operations).
- See a numeric bound of `10⁹`, not an array that long? You cannot afford to
  scan the answer range: investigate a formula or monotone feasibility in
  [07 · Binary Search](07-binary-search.md#binary-search-on-the-answer).
- Small `n` with "minimum cost to arrange/partition"? Try **interval DP** if an
  interval captures the remaining problem; check its quadratic/cubic budget in
  [17 · Dynamic Programming](17-dynamic-programming.md#family-6--interval--mcm-style-dp).

> 💡 **Read every dimension.** A small item count does not guarantee cheap
> permutations. A huge numeric bound is different from a huge explicit array:
> reading an array still costs linear time.

For a capacity-indexed DP, also check the capacity `W`. `O(nW)` is
**pseudo-polynomial**: polynomial in the numeric value of `W`, not the number of
digits used to write it. Small `n` alone does not make that table affordable.

**The hidden constant still matters.** At `n = 10⁵`, `n log₂ n` is about
1.7 million comparisons, but a comparison involving allocation is not a simple
integer comparison. Boxed values and tree machinery can cost much more than a
tight array loop, even within the same complexity class.

Near the limit, prefer primitive arrays, consider iteration over recursion, and
avoid unnecessary per-element hashing or allocation. See
[25 · Kotlin Toolkit](25-kotlin-toolkit.md#11-jvm-performance-traps-that-cause-tle).

> 🏭 **Where this is actually used.** Engineers sizing batch jobs and in-memory
indexes use this same triage: estimate operations and storage before selecting a
structure, then measure the real implementation.

> 📖 **Go deeper:** [Complexity analysis](03-complexity-analysis.md) ·
> [DP state costs](17-dynamic-programming.md) · [JVM costs](25-kotlin-toolkit.md).

---

## 🔑 The Keyword → Tool Table

Use the phrase to propose a tool, then read **why it fits** before following the
teaching link. A matching keyword is evidence, not a correctness proof.

**Arrays, strings, and windows:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**sorted** array" / "already sorted" | Binary search **or** two pointers | [07](07-binary-search.md), [06](06-two-pointers-and-sliding-window.md) | Order lets a comparison rule out half the values, or a pointer move rule out impossible pairs |
| "**contiguous** subarray" / "substring" | Sliding window / prefix sums / Kadane | [06](06-two-pointers-and-sliding-window.md), [04](04-arrays-and-strings.md) | Two boundaries describe a block; update its contents, subtract prefixes, or keep the best sum ending here |
| "**subsequence**" (not necessarily contiguous) | Dynamic programming | [17](17-dynamic-programming.md) | Gaps create take/skip choices; index-based states can reuse the same remaining choices |
| "maximum sum subarray" | **Kadane's** | [04](04-arrays-and-strings.md#kadanes-algorithm) | A negative prefix worsens every extension, so restart rather than carry it |
| "**next greater / smaller** element" | **Monotonic stack** | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) | Keep unresolved indices in value order; the current element resolves those it first beats |
| "**sliding window maximum**" | **Monotonic deque** | [09](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum) | A newer, larger value outlasts and beats an older smaller one; also evict expired indices |
| "**palindrome**" | Expand-around-centre / DP | [04](04-arrays-and-strings.md#string-specific-techniques), [17](17-dynamic-programming.md) | Matching outer characters extend a palindrome inside; try centres or reuse inner-interval answers |
| "**in-place** / O(1) extra space" | Pointers, exclusive OR (**XOR**), index-as-hash, cyclic sort | [04](04-arrays-and-strings.md), [18](18-bit-manipulation.md) | In-place means reusing input storage; pointers rearrange it, while XOR can cancel matching pairs without storing them |
| "**duplicates in 1..n**" / "missing number 1..n" | Cyclic sort / negation marking / Floyd cycle detection | [04](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick), [10](10-linked-lists.md#-fast--slow-pointers) | Bounded values can mark slots; no mutation suggests following value-to-index links if the duplicate contract supports a cycle |
| "**anagram** / grouping by letters" | HashMap of counts / sorted key | [05](05-hashing.md) | Equal letter multiplicities give equal keys, so rearrangements land in the same group |
| "**prefix** / autocomplete / dictionary" | **Trie** | [20](20-advanced-data-structures.md#-trie-prefix-tree) | Words with a common prefix share a path; traverse that prefix once instead of testing every word |

**Searching, ordering, and selection:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**kth largest / smallest**" | Heap **or** quickselect | [12](12-heaps-and-priority-queues.md), [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) | Keep only `k` candidates in a heap (`O(n log k)`), or partition away irrelevant ranks (expected `O(n)`) |
| "**top k frequent**" | Heap + HashMap **or** bucket sort | [12](12-heaps-and-priority-queues.md), [05](05-hashing.md) | Count occurrences first; retain the largest counts or group equal counts into frequency buckets |
| "**median** of a stream" | **Two heaps** (max-heap + min-heap) | [12](12-heaps-and-priority-queues.md#two-heaps-for-a-running-median) | Separate lower and upper halves; their heap tops expose the middle when sizes stay balanced |
| "min/max ... such that ... (monotone feasibility)" | **Binary search on the answer** | [07](07-binary-search.md#binary-search-on-the-answer) | A yes/no feasibility check can discard half the answer range when feasibility changes only once |
| "smallest/largest value that satisfies P" | Binary search on a **monotone predicate** | [07](07-binary-search.md#binary-search-on-the-answer) | A predicate is a yes/no test; `false…true` (or reverse) has one boundary to locate |
| "**intervals**" (merge / overlap / schedule) | Sort by start or end + greedy / sweep | [08](08-sorting-and-intervals.md#-intervals--a-first-class-topic) | Start order exposes overlaps; earliest-finish order leaves most room for unweighted scheduling |
| "**meeting rooms** / max overlap" | Sort endpoints + heap / sweep line | [08](08-sorting-and-intervals.md#-intervals--a-first-class-topic), [12](12-heaps-and-priority-queues.md) | Starts add active meetings and ends remove them; peak active count is the required room count |
| "nearest / floor / ceiling / just larger" | **TreeMap / TreeSet** | [20](20-advanced-data-structures.md#-ordered-structures-on-the-jvm) | A balanced ordered tree finds neighbouring keys in `O(log n)` without scanning all keys |

**Trees, graphs, and connectivity:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**shortest path**" (unweighted) | **BFS** | [13](13-graphs-fundamentals.md#breadth-first-search-bfs) | All one-hop routes are explored before two-hop routes, so first discovery uses the fewest edges |
| "**shortest path**" (non-negative weights) | **Dijkstra** | [14](14-graphs-advanced.md#dijkstras-algorithm) | The cheapest unsettled distance cannot improve via a later, no-cheaper frontier and non-negative edges |
| "shortest path with **negative** edges" | **Bellman–Ford** | [14](14-graphs-advanced.md#bellmanford) | Repeated edge relaxation allows later improvements instead of finalising a distance too early |
| "**all pairs** shortest path", `n ≤ 400` | **Floyd–Warshall** | [14](14-graphs-advanced.md#floydwarshall) | Try each vertex as an intermediate; combine the best two subpaths in `O(n³)` |
| "**prerequisites / ordering / dependencies**" | **Topological sort** | [13](13-graphs-fundamentals.md#topological-sort) | Repeatedly take tasks with no unmet prerequisites; a complete order needs a directed acyclic graph (**DAG**), meaning no directed cycles |
| "**connected / groups / merge accounts / provinces**" | **Disjoint set union (DSU, union-find)** or DFS/BFS flood | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union), [13](13-graphs-fundamentals.md) | DSU merges groups by representative under edge additions; a traversal labels all members of a static component |
| "**cycle** detection" | Fast-slow pointers (list) / DFS colours (graph) | [10](10-linked-lists.md#-fast--slow-pointers), [13](13-graphs-fundamentals.md#cycle-detection) | Pointer repetition reveals a list loop; directed DFS detects an active ancestor; undirected DSU detects already-connected endpoints |
| "**grid** / matrix of cells" | BFS / DFS / DP **by shape** | [13](13-graphs-fundamentals.md), [17](17-dynamic-programming.md) | Cells are vertices and moves are edges; traverse for reachability, use DP only with a valid dependency order |
| "**minimum spanning tree (MST)** / connect all at min cost" | Kruskal (DSU) / Prim (heap) | [14](14-graphs-advanced.md#mst--the-cut-and-cycle-properties) | A cheapest edge between components can safely join them; avoid cycles while connecting every vertex |
| "**bipartite** / two camps / two-colour" | BFS/DFS 2-colouring / parity DSU | [13](13-graphs-fundamentals.md#bipartite-check-and-graph-colouring) | Each edge requires opposite colours; an odd cycle makes that impossible, detected by colours or stored parity |
| "**lowest common ancestor (LCA)**" | Parent walk / binary lifting | [11](11-trees-and-bst.md#lowest-common-ancestor) | Parent walks find shared ancestry; stored power-of-two jumps speed repeated queries |

**Counting, optimisation, and DP:**

The **greedy-choice property** means a locally chosen best move belongs to some
global optimum. Without that proof, "minimum" or "maximum" does not justify greedy.

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**count the ways** / number of ways" | **Dynamic programming** (counting) | [17](17-dynamic-programming.md) | Split solutions into disjoint choices and add their counts; cache counts for repeated remaining states |
| "**minimum / maximum cost** to ..." | DP or greedy (check greedy-choice) | [17](17-dynamic-programming.md), [16](16-greedy.md) | DP compares alternatives sharing subproblems; greedy discards alternatives only with a safety proof |
| "**mod 1e9+7**" | Counting DP / combinatorics | [19](19-math-and-number-theory.md#modular-arithmetic) | Often the count is too large to list; compute counts directly and retain remainders |
| "**game**, both play **optimally**" | Game-state DP / **minimax** | [17](17-dynamic-programming.md), [24](24-competitive-programming.md) | Include position and turn so each player chooses their best continuation; Grundy handles a narrower impartial-game case |
| "all **permutations / combinations / subsets**" | **Backtracking** | [15](15-recursion-and-backtracking.md) | Each branch chooses the next item; undoing it lets the search enumerate the other configurations |
| "**partition** into k / equal sum" | Backtracking or bitmask DP | [15](15-recursion-and-backtracking.md), [17](17-dynamic-programming.md#family-7--bitmask-dp) | Try group assignments; for small `n`, cache repeated used-item sets when those states determine the future |
| "longest / shortest **path in a DAG**" | DP over topological order | [14](14-graphs-advanced.md#shortest-and-longest-path-in-a-dag) | Predecessors are processed first, so their final path values are ready when updating a vertex |

**Ranges, updates, and streaming:**

| You see in the statement | Reach for | Chapter | Why / note |
|---|---|---|---|
| "**range sum** with **updates**" | **BIT** or segment tree | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) | Store partial sums so a point update changes logarithmically many aggregates, not every later prefix |
| "range **min/max** with updates" | **Segment tree** | [20](20-advanced-data-structures.md#-segment-tree) | Combine disjoint interval answers; unlike sums, prefix minima cannot be subtracted to obtain a range minimum |
| "range sum, **no updates**" | **Prefix sums** | [04](04-arrays-and-strings.md#prefix-sums-1d) | Subtract the prefix before the range from the prefix through its end; the shared part cancels |
| "**count smaller / inversions**" | BIT / merge sort | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree), [08](08-sorting-and-intervals.md) | Query counts of smaller seen values, or count whole out-of-order groups while merging sorted halves |
| "**stream / online** / one pass" | Heap, ordered map, **reservoir sampling** | [12](12-heaps-and-priority-queues.md), [20](20-advanced-data-structures.md#-ordered-structures-on-the-jvm), [19](19-math-and-number-theory.md#reservoir-sampling--uniform-pick-from-a-stream-of-unknown-length) | Match retained state to the output: top-k candidates, ordered neighbours, or probability-correct random replacements |
| "**maximum XOR** of a pair" | **Binary trie** | [20](20-advanced-data-structures.md#-trie-prefix-tree) | For non-negative values, prefer opposite bits highest-first: a higher differing bit outweighs all lower bits combined |
| "dedup / count uniques **at scale**" | Bloom filter / HyperLogLog (design round) | [20](20-advanced-data-structures.md#-probabilistic-structures) | Compact summaries trade exactness for space; Bloom hits need exact verification for lossless deduplication, while HyperLogLog estimates counts |

> ⚠️ **Two traps:** a subsequence allows gaps, so window reasoning no longer
> follows. Neither that word nor “sorted” proves a tool correct: check the
> [legality conditions](#-the-reverse-map--when-is-this-tool-even-legal).

> 🏭 **Where this is actually used.** Build dependencies suggest topological order;
streaming metrics suggest windows. Senior engineers make the same choice from
required operations and guarantees, rather than a familiar data-structure name.

> 📖 **Go deeper:** [Graph dependencies](13-graphs-fundamentals.md#topological-sort) ·
> [DP choices](17-dynamic-programming.md) ·
> [Query-driven structures](20-advanced-data-structures.md).

---

### Named-tool translation for beginners

Many methods carry the name of a person or a short label. If you meet one below that you do not
recognise, open this list: it says in plain words what the method does and where it is taught.

[Breadth-first search (BFS)](13-graphs-fundamentals.md#breadth-first-search-bfs) explores one
distance layer at a time; **depth-first search (DFS)** follows a branch to its end before it
returns.

<details>
<summary><b>What the named methods do</b></summary>

| Name used here | Plain-language meaning | Use / failure check | Teaching chapter |
|---|---|---|---|
| **Kadane's algorithm** | Keep the best sum ending here; a negative prefix only makes any extension worse, so start afresh | Maximum-sum **contiguous** range; not a subsequence algorithm | [04 · Arrays](04-arrays-and-strings.md#kadanes-algorithm) |
| **Cyclic sort / index marking** | Place or mark each value in its matching slot; a collision or unmarked slot reveals a duplicate or gap | Legal only when values map safely into a known index range; mutation rules matter | [04 · Arrays](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick) |
| **Quickselect** | Partition around pivots until the wanted rank lands in place | One in-memory rank; expected `O(n)`, worst `O(n²)`, usually mutates input | [08 · Sorting](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| **Floyd's cycle detection** | Move one pointer one step and another two; inside a cycle, their gap changes until they meet | At most one successor per state; a null successor ends a list. Different from Floyd–Warshall | [10 · Linked Lists](10-linked-lists.md#-fast--slow-pointers) |
| **Floyd–Warshall** | Try each allowed intermediate vertex; join the best path into it with the best path out | `O(V³)`; useful only for fairly small graphs | [14 · Advanced Graphs](14-graphs-advanced.md#floydwarshall) |
| **Kahn's algorithm** | Remove vertices with no remaining incoming edges: none has an unmet prerequisite | Produces a topological order; leftover vertices mean a directed cycle | [13 · Graphs](13-graphs-fundamentals.md#topological-sort) |
| **Dijkstra / Bellman–Ford** | Relax (improve) distances via edges; Dijkstra finalises the cheapest frontier, while Bellman–Ford permits later improvements | Any negative edge breaks ordinary Dijkstra's guarantee | [14 · Advanced Graphs](14-graphs-advanced.md#dijkstras-algorithm) |
| **Kruskal / Prim** | Grow a minimum spanning tree by cheapest safe edge / cheapest edge leaving the built tree | Connect all vertices at minimum total edge cost; not a shortest-path tree | [14 · Advanced Graphs](14-graphs-advanced.md#mst--the-cut-and-cycle-properties) |
| **Held–Karp** | Keep only the cheapest path for each “visited set + last city”; future choices depend on those, not the earlier order | Travelling-salesman-sized inputs around `n≤18–20`; still exponential | [17 · Dynamic Programming](17-dynamic-programming.md#travelling-salesman-bitmask-heldkarp) |
| **Reservoir sampling** | For one sample, replace it at item `i` with probability `1/i`, giving every item equal final probability | One-pass unknown-length stream; needs a trustworthy random number generator (RNG) | [19 · Math and Probability](19-math-and-number-theory.md#reservoir-sampling--uniform-pick-from-a-stream-of-unknown-length) |
| **Meet-in-the-middle** | Split about 40 choices into two halves, enumerate each half, then match compatible half-results | Cuts `2^n` to roughly `2^(n/2)`, but still needs memory and a way to combine halves | Explained here; compare [17 · Bitmask DP](17-dynamic-programming.md#family-7--bitmask-dp) |
| **Matrix chain multiplication (MCM) / interval DP** | Try each final split of `[l,r]`; combine the optimal left and right subintervals with that split's cost | Only when these interval states suffice and `O(n³)` fits | [17 · Dynamic Programming](17-dynamic-programming.md#matrix-chain-multiplication-classic) |
| **Matrix exponentiation / fast doubling** | Jump through a recurrence in powers of two instead of advancing one term at a time | Useful for huge recurrence indices; arithmetic overflow or missing modulus is the common failure | [19 · Math](19-math-and-number-theory.md#matrix-exponentiation--linear-recurrences-in-olog-n) |
| **Sieve of Eratosthenes** | Mark multiples to find every prime up to `n` in one batch | Use when the whole range is bounded; memory is `O(n)` and a one-number primality test may be cheaper | [19 · Math](19-math-and-number-theory.md#sieve-of-eratosthenes--all-primes-up-to-n) |
| **Minimax / Grundy** | Minimax alternates best choices; Grundy assigns the smallest non-negative number absent from successor states, with zero meaning losing | Grundy needs finite games with both players' moves identical and no-move meaning loss; cycles need separate handling | Explained here; [24 · Competitive programming (CP)](24-competitive-programming.md) gives Grundy awareness |
| **Branch-and-bound** | Enumerate choices but stop a branch when a proven bound says it cannot beat the best answer | Can be fast on friendly inputs but keeps exponential worst-case time | [15 · Backtracking](15-recursion-and-backtracking.md) |

</details>

---

## 🗺 Decision Flowcharts

Pick the flowchart matching your input shape. These **four** charts turn the
keyword table into decisions, but deliberately omit details: they suggest a
family, not permission to skip its preconditions.

**Flowchart 1 — Arrays and strings.**

```mermaid
flowchart TD
    A["Array or string problem"] --> B{"Is the input sorted?"}
    B -->|"yes"| C{"Value or pair/partition?"}
    C -->|"value + monotone check"| D["Binary search"]
    C -->|"pair or partition"| E["Two pointers"]
    B -->|"no"| F{"Contiguous piece?"}
    F -->|"yes: subarray or substring"| G{"Fixed width, safe shrink, or range sum?"}
    G -->|"fixed width or safe boundary removal"| H["Sliding window"]
    G -->|"any range sum / removal proof fails"| I["Prefix sums or other range methods"]
    F -->|"no: subsequence, gaps allowed"| J["Dynamic programming"]
    A --> K{"Special signal?"}
    K -->|"next greater or smaller"| L["Monotonic stack"]
    K -->|"kth or top-k"| M["Heap or quickselect"]
    K -->|"values are 1..n"| N["Cyclic sort or index marking"]
    K -->|"prefix or dictionary"| O["Trie"]
```

**Flowchart 2 — Trees and graphs.**

```mermaid
flowchart TD
    A["Graph or tree problem"] --> B{"Tree or general graph?"}
    B -->|"tree"| C{"What is asked?"}
    C -->|"traverse or aggregate"| D["DFS or BFS"]
    C -->|"ancestor queries"| E["LCA, binary lifting"]
    B -->|"graph"| F{"Weighted edges?"}
    F -->|"no"| G["BFS for shortest path"]
    F -->|"yes, non-negative"| H["Dijkstra"]
    F -->|"yes, negatives"| I["Bellman-Ford"]
    A --> J{"Structural signal?"}
    J -->|"dependencies or ordering"| K["Topological sort"]
    J -->|"connected groups or merges"| L["Union-Find"]
    J -->|"all-pairs, small n"| M["Floyd-Warshall"]
    J -->|"connect all at min cost"| N["MST: Kruskal or Prim"]
    J -->|"grid of cells"| O["Grid BFS, DFS, or DP"]
```

**Flowchart 3 — Optimisation and counting.**

```mermaid
flowchart TD
    A["Optimisation or counting problem"] --> B{"What is the goal?"}
    B -->|"count number of ways"| C["Counting DP"]
    B -->|"minimise or maximise cost"| D{"Greedy-choice property holds?"}
    D -->|"yes, provably"| E["Greedy"]
    D -->|"no, choices interact"| F["Dynamic programming"]
    B -->|"list every configuration"| G["Backtracking"]
    A --> H{"Other signals?"}
    H -->|"min-max with monotone feasibility"| I["Binary search on the answer"]
    H -->|"two players, optimal"| J["Game-state DP or minimax"]
    H -->|"n <= 20, pick a subset"| K["Bitmask DP"]
    H -->|"partition or arrange, n small"| L["Backtracking"]
```

**Flowchart 4 — Design and streaming.** In cache questions,
[least recently used (LRU) and least frequently used (LFU)](20-advanced-data-structures.md)
name eviction rules: remove the stalest access or the lowest access count.
The rule determines what ordering or counters must be maintained.

```mermaid
flowchart TD
    A["Design or streaming problem"] --> B{"What is the access pattern?"}
    B -->|"O(1) get and put with eviction"| C["LRU or LFU cache"]
    B -->|"nearest, floor, ceiling"| D["TreeMap or TreeSet"]
    B -->|"kth or median as data arrives"| E["Heap, or two heaps"]
    B -->|"range query with updates"| F{"Sum or min-max?"}
    F -->|"sum, invertible"| G["Fenwick / BIT"]
    F -->|"min, max, assign"| H["Segment tree"]
    B -->|"membership at scale"| I["Bloom filter"]
    B -->|"per-key frequency at scale"| K["Count-Min Sketch"]
    B -->|"distinct-count estimate"| L["HyperLogLog"]
    B -->|"random sample from a stream"| J["Reservoir sampling"]
```

> 💡 **Use these as triage, not a verdict.** Choose a family, then check the
> [reverse map](#-the-reverse-map--when-is-this-tool-even-legal).
> Family first, legality second, implementation third.

> 📖 **Go deeper:** [Array searches](07-binary-search.md) ·
> [Graph traversal](13-graphs-fundamentals.md) ·
> [Design structures](20-advanced-data-structures.md).

---

## 🔒 The Reverse Map — When Is This Tool Even Legal?

The keyword table tells you *what to try*. The reverse map asks **why that tool
may discard work safely**. State the precondition aloud before implementing it;
an efficient algorithm for the wrong assumptions is still wrong.

For optimisation, **optimal substructure** means an optimal solution can be
assembled from optimal solutions to its remaining subproblems. A **state space**
is the set of distinct situations an algorithm must represent; a complete state
records everything that can affect future choices.

| Tool | Legal **only if…** | If the condition fails… | Chapter |
|---|---|---|---|
| **Two pointers** | Each move rules out every candidate it skips; sorted pair sums provide this directional argument | Sorting alone does not prove an arbitrary pointer rule; unjustified moves skip answers | [06](06-two-pointers-and-sliding-window.md) |
| **Fixed-size sliding window** | Every candidate has width `k`, so advancing removes one item and adds one | Varying widths need another search rule; negatives do not invalidate a fixed-width sum window | [06](06-two-pointers-and-sliding-window.md) |
| **Variable-size sliding window** | A removed boundary cannot yield a better future answer; that is why neither pointer must retreat | Try prefix sums + hashing, a monotonic deque, binary search, or another justified method—not automatically DP | [06](06-two-pointers-and-sliding-window.md) |
| **Binary search on the answer** | Feasibility changes only once (`false…true` or reverse), so one check rules out an entire half | Multiple changes can hide a valid answer in the discarded half | [07](07-binary-search.md#binary-search-on-the-answer) |
| **Plain binary search** | Sorting uses the compared key, so every item in the discarded half is too small or too large | A different ordering makes the comparison point the wrong way | [07](07-binary-search.md) |
| **Greedy** | Greedy-choice safety and optimal substructure let you fix one choice and solve what remains | A locally best move may block the global optimum; seek a counterexample | [16](16-greedy.md) |
| **Dynamic programming** | Complete states with acyclic dependencies let you reuse solved subproblems; optimisation also needs optimal substructure | Missing state merges different futures; too many states can remain exponential | [17](17-dynamic-programming.md) |
| **Dijkstra** | Non-negative edges cannot turn a later, more expensive frontier into a cheaper route to a finalised vertex | A negative edge can make that finalisation premature | [14](14-graphs-advanced.md#dijkstras-algorithm) |
| **Topological sort** | A **DAG** has a task with no unmet dependency; repeatedly removing such tasks can finish the order | A directed cycle blocks a complete order; Kahn/three-colour DFS can detect that failure | [13](13-graphs-fundamentals.md#topological-sort) |
| **BFS for shortest path** | Unweighted or equal non-negative edge costs make fewer hops mean no greater cost | Unequal costs break that equivalence; choose by weights, not automatically Dijkstra if negatives exist | [13](13-graphs-fundamentals.md#breadth-first-search-bfs) |
| **Monotonic stack / deque** | A removed candidate is resolved or can never beat a retained one; each deletion is final | If a discarded item could win later, the proof fails; keeping everything may lose the speedup | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) |
| **Prefix sums** | Data stays unchanged between queries, and subtraction cancels the prefix before the range | Updates require repairing later prefixes; min/max cannot be recovered by subtraction | [04](04-arrays-and-strings.md#prefix-sums-1d) |
| **Fenwick / BIT** | Standard arbitrary-range queries use subtractable prefix sums/counts; updates repair logarithmically many stored blocks | General min/max with arbitrary updates needs another structure; specialised restricted Fenwick variants exist | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) |
| **Sparse table** | Static data and an **idempotent** merge (repeating a value does not change the result) make overlapping blocks safe for `O(1)` queries | Sum double-counts overlaps; use disjoint blocks instead. Updates require rebuilding affected entries | [20](20-advanced-data-structures.md#-sparse-table-and-binary-lifting) |
| **Quickselect** | Only one rank is needed, so partitioning discards the side that cannot contain it | Ordinary pivots give expected `O(n)`, worst `O(n²)`; use a heap or median-of-medians if that risk is unacceptable | [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| **Fast-slow (Floyd) cycle** | Each state has at most one deterministic successor; once cyclic, both pointers follow the same loop | Check for list termination; multiple successors need graph traversal such as DFS colours | [10](10-linked-lists.md#-fast--slow-pointers) |
| **Cyclic sort / index-as-hash** | Bounded values map safely to slots and mutation is allowed, so input positions act as storage | Out-of-range values break indexing; no-mutation rules forbid swaps/marks | [04](04-arrays-and-strings.md#cyclic-sort-and-the-index-as-hash-trick) |
| **Memoisation** | The complete key determines the result, so reusing it is equivalent to recomputing the same subproblem | Hidden mutable state changes results; recursive cycles need handling, not just a cache | [17](17-dynamic-programming.md#top-down-vs-bottom-up-one-problem-four-forms) |
| **Union-Find** | Undirected connectivity is static or insert-only, so components only merge and representatives remain sufficient | Plain DSU cannot split on deletion; use offline reversal/rollback or another structure | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union) |

For the sparse-table row, minimum, maximum and
[greatest common divisor (GCD)](19-math-and-number-theory.md)
are idempotent: for example, `min(x, x) = x`. Adding the same value twice is not.

For quickselect, an **order statistic** is the value at a requested sorted rank;
median-of-medians is a pivot strategy guaranteeing balanced enough partitions.

**The three you'll be grilled on most — rehearse the justification:**

- **Binary search needs monotonicity.** Say: *"If budget `x` works, every larger
  budget works, so feasibility has one boundary."* Explain why that implication
  holds in this problem. Without it, you have not justified discarding half.
- **Greedy needs a proof.** Conjecture a rule, then try an exchange argument:
  replace an optimum's first choice with yours without making it worse.
  A counterexample rejects the rule. DP is a candidate, not an automatic fallback:
  it still needs complete states, a valid recurrence and affordable work.
- **Dijkstra needs non-negative weights.** A later negative edge may improve a
  finalised distance. Bellman–Ford handles negative edges and detects reachable
  negative cycles. A destination has no finite minimum only if such a cycle
  is reachable from the source **and can reach that destination**.

> ⚠️ **This section is the guardrail.** Before you write a line of code, state the
> legality condition for your chosen tool and check it against the problem. Many
> elegant-looking wrong solutions come from a violated precondition—a non-monotone
> predicate, an unproven greedy rule, or a negative edge. Recognising a candidate
> tool is only the start; proving it is legal prevents confident wrong answers.

> 🏭 **Where this is actually used.** The same precondition check matters in a
service design: a cache with deletions, a mutable analytics range, and an
append-only connectivity feed need different update guarantees.

> 📖 **Go deeper:** [Greedy proofs](16-greedy.md) ·
> [Shortest-path preconditions](14-graphs-advanced.md) ·
> [Structure contracts](20-advanced-data-structures.md).

---

## ⚖ Confusable Pairs

These pairs are easy to confuse under pressure. Each row gives the question
that separates them and the mechanism behind each choice.

| A vs B | Use **A** when… | Use **B** when… | The distinguishing question |
|---|---|---|---|
| **Sliding window** vs **two pointers** | A contiguous block lets you update its contents as boundaries move | Sorted pair sums let opposite ends discard impossible partners | "A maintained block or a pair search?" A window is itself a two-pointer pattern |
| **BFS** vs **DFS** | Distance layers guarantee fewest steps in an unweighted graph | Following branches suits reachability, components and backtracking; it does not guarantee shortest paths | "Do I need a shortest path or any path?" Both can find components |
| **Greedy** vs **DP** | A proof lets you discard all alternatives to the local choice | Complete states let you compare interacting choices without repeating subproblems | "Can I justify discarding this choice?" If not, investigate DP, not assume it |
| **Backtracking** vs **DP** | Listing configurations requires retaining each branch's choices | Repeated states can share a count or optimum instead of enumerating every path | "Must I list all answers?" DP can also reconstruct one witness |
| **Memoisation** (top-down) vs **tabulation** (bottom-up) | Recursion discovers only needed states; useful when few states are reachable | Known dependency order avoids recursion; discard rows only when no later state needs them | "Which states are reached, and which old states stay live?" Space need not become `O(1)` |
| **Monotonic stack** vs **monotonic deque** | One end stores unresolved nearest-greater/smaller candidates | One end removes dominated values; the other removes expired window indices | "Do old candidates expire as the window moves?" |
| **DFS colours** vs **Union-Find** for cycles | An edge to an active ancestor detects a directed cycle; parent links recover it | In an undirected graph, an added edge closes a cycle if its endpoints already share a root | "Directed, or undirected edge additions?" DSU alone does not retain the cycle path |

Three-way choices are easier to read as short cards:

- **Heap vs sorting vs quickselect.** A heap retains the current best candidates
  as data arrives. Sorting pays to order everything; quickselect discards ranks
  outside the partition containing the one requested rank. Ask: **all sorted,
  incremental top-k, or just kth?**
- **Segment tree vs BIT vs prefix sums.** Static sums cancel by prefix
  subtraction. BIT updates partial sums when values change; a segment tree
  combines disjoint blocks for min/max and supports range assignment with lazy
  propagation. Ask: **updates, subtraction available, or a different aggregate?**
- **Dijkstra vs BFS vs Bellman–Ford.** Equal non-negative costs make BFS layers
  sufficient. Unequal non-negative costs need Dijkstra's cheapest-first frontier;
  negative edges require allowing later improvements, as Bellman–Ford does.
  Ask: **weighted, and can any weight be negative?**

### ⚖ Subset vs subsequence vs subarray vs substring — define all four

**One word changes which choices are legal.** Compare these four terms on
`[a,b,c,d]`; for the string example, read the same characters as `"abcd"`.

| Term | Definition and order rule | Must be contiguous? | Example from `[a,b,c,d]` | Count for size `n` |
|---|---|---|---|---|
| **Subarray** | An adjacent block in the original order | ✅ yes | `[b,c]` ✓ · `[b,d]` ✗ | `n(n+1)/2` non-empty ranges |
| **Substring** | A subarray of string characters, in order | ✅ yes | `"bc"` ✓ · `"bd"` ✗ | `n(n+1)/2` non-empty ranges |
| **Subsequence** | Delete elements without reordering survivors | ❌ gaps allowed | `[a,c,d]` ✓ · `[c,a]` ✗ | `2ⁿ` position selections |
| **Subset** | Select elements; order is irrelevant | ❌ no | `{a,c}` = `{c,a}` | `2ⁿ` selections of distinct items |

For a non-empty range, each start has `n, n−1, …, 1` possible ends, totalling
`n(n+1)/2`. For selections, each of `n` positions is taken or skipped, giving
`2ⁿ`, **including the empty selection**. Repeated values can make several
position selections produce the same subsequence or subset of values.

**Why the distinction drives the tool:**

- **Subarray / substring (contiguous)** suggests **windows, prefix sums, Kadane
  or monotonic structures**. Adjacent boundaries let you reuse work; there are
  `O(n²)` ranges, but often the best can be found in `O(n)`.
- **Subsequence (ordered, gaps allowed)** often suggests DP: reuse choices
  over `(index, state)` rather than enumerate `2ⁿ` selections. Examples include
  [longest increasing subsequence (LIS), LCS and edit-distance alignment](17-dynamic-programming.md).
  Simpler subsequence checks may need only two pointers; tiny enumeration can fit.
- **Subset (order irrelevant)** suggests **backtracking** to enumerate, or
  **bitmask DP** for small `n`. Because order does not matter, make an
  include/exclude decision per element.

> ⚠️ **The classic trap:** longest increasing **subsequence** needs a method
> that allows gaps (for example, the `O(n log n)` tails method).
> Longest increasing **subarray** needs one scan: reset when the run stops
> increasing. **Underline the word that decides whether gaps are allowed.**

> 💡 **Memory hook:** sub**array** and sub**string** are adjacent runs.
> Sub**sequence** keeps the sequence's order but permits gaps.
> Sub**set** ignores both order and adjacency.

> 📖 **Go deeper:** [Windows and pointers](06-two-pointers-and-sliding-window.md) ·
> [DP state design](17-dynamic-programming.md) ·
> [Enumerating configurations](15-recursion-and-backtracking.md).

---

## ⬆ From Brute Force to Optimal

**Start from a correct brute force.** It clarifies the output, provides a
baseline, and exposes repeated work. The upgrade should explain exactly which
recomputation is removed: cache it, order it, or prune it.

| The brute-force smell | Upgrade to | Speedup | Why it works | Chapter |
|---|---|---|---|---|
| Nested loops checking pair sums | **HashMap** of seen values | `O(n²) → O(n)` expected | Look up `target − a[i]` among earlier values instead of scanning for its partner | [05](05-hashing.md) |
| Nested loops on **sorted** data seeking a pair/sum | **Two pointers** | `O(n²) → O(n)` | If the sum is too small, every pair using that left value and a smaller right is also too small | [06](06-two-pointers-and-sliding-window.md) |
| Recomputing `sum(a[l..r])` for many ranges | **Prefix sums** | `O(nq) → O(n + q)` | Two prefix totals share exactly the part before the range; subtract it away | [04](04-arrays-and-strings.md#prefix-sums-1d) |
| Recomputing the same recursive subproblem | **Memoisation / tabulation** | To states × work per state; polynomial **only if both are** | Cache a complete state so repeated calls reuse its answer | [17](17-dynamic-programming.md) |
| Re-scanning for a moving window's max/min | **Heap** or **monotonic deque** | `O(nk) → O(n log k)` with bounded heap, or `O(n)` with deque | Remove expired indices; discard values a newer, better value permanently dominates | [12](12-heaps-and-priority-queues.md), [09](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum) |
| Trying **every threshold/value** and testing it | **Binary search on the answer** | `O(nV) → O(n log V)` for an `O(n)` check | A monotone check rejects half the remaining `V` candidates at once | [07](07-binary-search.md#binary-search-on-the-answer) |
| Pair checks that become local after ordering | **Sort first**, then linear/two-pointer | `O(n²) → O(n log n)` | Ordering makes relevant neighbours adjacent or makes pointer-based elimination provable | [08](08-sorting-and-intervals.md) |
| Repeated "**next greater/smaller**" scans | **Monotonic stack** | `O(n²) → O(n)` | One incoming value resolves earlier pending indices; each is pushed and popped at most once | [09](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece) |
| Repeated "have I seen x?" scans | **HashSet** | `O(n²) → O(n)` expected | Store each seen key so later membership checks use expected constant-time lookup | [05](05-hashing.md) |
| Repeated string **prefix** tests against `N` words | **Trie** | `O(N·L) → O(L)` per prefix-existence query | After building shared paths, follow the query's `L` characters once | [20](20-advanced-data-structures.md#-trie-prefix-tree) |
| Re-summing/re-min over a **mutable** range | **BIT / segment tree** | `O(nq) → O(n + q log n)` with linear construction | Stored blocks cover a query range; point updates repair only logarithmically many blocks | [20](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree) |
| Trying all orderings/permutations of small `n` | **Bitmask DP** | Assignment: `O(2ⁿ·n)`; Held–Karp tour: `O(2ⁿ·n²)` | Earlier orders sharing the same used set and required extra state have the same future choices | [17](17-dynamic-programming.md#family-7--bitmask-dp) |
| Finding kth element by full sort | **Quickselect** or **heap** | `O(n log n) → O(n)` expected / `O(n log k)` | Partition away irrelevant ranks or retain only the best `k`, rather than ordering everything | [08](08-sorting-and-intervals.md#-quickselect--the-k-th-order-statistic-in-on) |
| BFS/DFS re-run after each undirected edge addition | **Union-Find** | `O(V+E)` per query → `O(α(V))` amortised after initialisation | Merge roots on additions; shared roots answer connectivity without traversing the component | [20](20-advanced-data-structures.md#-union-find-disjoint-set-union) |

Here `q` counts queries/updates; `V` is the candidate range in answer search,
but the vertex count in the graph row, where `E` counts edges. DSU's `α(V)` is
the very slowly growing inverse Ackermann function, with path compression and
union by size/rank. Initialising its singleton components costs `O(V)`.

**Watch out.** A heap with lazy expiry can retain buried stale entries and grow
to `n`, giving `O(n log n)`, not `O(n log k)`. The smaller bound needs a heap
that removes expired entries in `O(log k)` and stays size `k`; the deque avoids
this complication.

Trie construction costs the total stored characters; reporting every completion
also costs the output size. BIT handles sums here; use the segment tree for
arbitrary range minima with updates.

**The meta-pattern:** each upgrade removes repeated work by one of three moves:

1. **Cache it.** Store a result you will need again: hashmaps, prefix sums,
   memoisation and BIT all reuse earlier work.
2. **Order it.** Expose structure by sorting or keeping data ordered: two
   pointers, binary search and `TreeMap` exploit that order.
3. **Prune it.** Remove choices proved unable to win: backtracking pruning,
   monotonic-stack eviction and branch-and-bound. In Word Search II, remove
   exhausted trie branches so later searches do not revisit them.

> 💡 **Narrate the upgrade:** *"For each `i`, brute force scans for its
> complement. A set of seen values replaces that scan with an expected
> constant-time lookup, reducing total time from `O(n²)` to expected `O(n)`."*
> The reason matters more than simply naming a faster structure.

> 📖 **Go deeper:** [Hash-based reuse](05-hashing.md) ·
> [DP reuse](17-dynamic-programming.md) ·
> [Explaining an upgrade](02-problem-solving-framework.md).

---

## 🎓 Ten "Name the Tool" Drills

Active recall beats re-reading tables. **Name the tool and its decisive signal
before expanding the answer.** The reveal explains the reasoning, not just the
name; that reasoning is the skill.

The prompts are paraphrased statements. Before opening each reveal, predict a
sample output, a brute force, one competitor and the first two state transitions.
Compare those details **inside the reveal**, after making your own choice.

**Drill 1.** *"You have `n ≤ 18` cities and a distance between every pair.
Find the shortest tour that visits every city exactly once and returns home."*

<details><summary>Reveal</summary>

- **Signal / tool:** Small visited subsets suggest **Held–Karp bitmask DP**,
  with state `dp[mask][last]`.
- **Why:** Once the visited set and last city match, two partial tours have
  identical remaining choices. Keep only the cheaper one. Extend it to each
  unvisited city, then add the edge home after all cities are visited.
- **Sample / trace:** For distances
  `[[0,10,15,20],[10,0,35,25],[15,35,0,30],[20,25,30,0]]`,
  `dp[0011][1]=10` extends to `dp[1011][3]=35`.
  Tour `0→1→3→2→0` costs `10+25+30+15=80`, the minimum. ✓
- **Alternatives / cost:** Brute force tries `(n−1)!` tours; nearest-neighbour
  greedy can miss the optimum. Branch-and-bound may prune but remains
  exponential. DP has `O(2ⁿ·n)` states and up to `n` extensions per state:
  `O(2ⁿ·n²)` time, `O(2ⁿ·n)` space. At 18 cities, `2¹⁸` is about 260,000,
  not the total operation count. See [17 · DP](17-dynamic-programming.md#family-7--bitmask-dp).

</details>

**Drill 2.** *"Given `nums` and a `threshold`, find the smallest positive integer
`divisor` such that the sum of `ceil(x / divisor)` over all `x` is ≤ `threshold`."*

<details><summary>Reveal</summary>

- **Signal / tool:** "Smallest divisor" suggests **binary search on the answer**
  only after checking monotonicity.
- **Why:** For positive `nums`, increasing the divisor never increases any
  rounded-up quotient, so a feasible divisor makes every larger one feasible.
  A failed midpoint rules out every smaller divisor.
- **Contract check:** This reasoning assumes positive values. A feasible answer
  also needs `threshold ≥ nums.size`, since each positive value contributes at
  least 1; clarify infeasibility rather than return an arbitrary divisor.
- **Sample / trace:** `[1,2,5,9]`, threshold `6`: divisor `3` gives sum `7`,
  so move above 3; divisor `5` gives `5`, so keep it and test smaller values.
  Divisor `4` still gives `7`; return `5`. ✓
- **Alternatives / cost:** Test every divisor up to `max(nums)` for brute force.
  Sorting does not remove those tests; bisection does, taking
  `O(n log(max(nums)))` time and `O(1)` extra space.
  See [07 · Binary Search](07-binary-search.md#binary-search-on-the-answer).

</details>

**Drill 3.** *"Return the `k` most frequent elements in an array."*

<details><summary>Reveal</summary>

- **Signal / tool:** "Frequent" needs a **count map**; "top k" suggests a
  **size-k min-heap** or frequency buckets.
- **Why:** The heap root is the least frequent retained candidate. Insert each
  counted value and, when size exceeds `k`, remove that root; the best `k` survive.
  Alternatively, frequencies are bounded by `n`, so read buckets from high to low.
- **Sample / trace:** `[1,1,1,2,2,3]`, `k=2` gives `{1:3,2:2,3:1}`.
  Retain values 1 and 2; adding value 3 evicts **3**, whose frequency is 1.
  Return `{1,2}` in either order. ✓
- **Alternatives / cost:** Brute force recounts and repeatedly scans for maxima.
  After counting, sorting `u` unique values costs `O(u log u)`; the heap processes
  counted entries incrementally in `O(u log k)`. Buckets give `O(n)` total time
  but need `O(n)` slots. The count map needs `O(u)` space either way.
  See [12 · Heaps](12-heaps-and-priority-queues.md).

</details>

**Drill 4.** *"Numbers arrive one at a time; after each arrival, report the median
of everything seen so far."*

<details><summary>Reveal</summary>

- **Signal / tool:** An online median needs **two heaps**, not a repeatedly
  sorted copy: max-heap `lower`, min-heap `upper`.
- **Why:** Keep every `lower` value at most every `upper` value, and their sizes
  within one. The larger half's root is the middle item; equal-sized halves
  expose both middle items for averaging.
- **Sample / trace:** Stream `[1,2,3]`: after 1 and 2,
  `lower=[1]`, `upper=[2]`, median `1.5`. After 3, rebalance to
  `lower=[2,1]`, `upper=[3]`, median `2.0`.
  Report `[1.0,1.5,2.0]`. ✓
- **Alternatives / cost:** Sorting each prefix costs `O(n log n)` per report.
  Two heaps take `O(log n)` per insertion, `O(1)` per median, `O(n)` storage.
  An order-statistic tree also works but is not in Kotlin's standard library.
  See [12 · Heaps](12-heaps-and-priority-queues.md#two-heaps-for-a-running-median).

</details>

**Drill 5.** *"How many distinct ways can you climb `n` stairs taking 1 or 2 steps
at a time?"*

<details><summary>Reveal</summary>

- **Signal / tool:** Count choices with repeated remaining stair counts:
  **counting DP**, the Fibonacci recurrence.
- **Why:** Every route to step `i` ends with either 1 step from `i−1` or 2 from
  `i−2`. Those disjoint cases cover every route, so add their counts:
  `ways[i] = ways[i−1] + ways[i−2]`.
- **Sample / trace:** Set `ways[0]=1` for the empty route and `ways[1]=1`.
  Then `ways[2]=2`, `ways[3]=3`, `ways[4]=5`; return `5` for `n=4`. ✓
- **Alternatives / cost:** Enumerating step sequences repeats these subproblems.
  Memoisation and tabulation both take `O(n)` time; two rolling values reduce
  storage to `O(1)` because only the previous two counts are needed.
  Matrix exponentiation helps huge indices; choose numeric types or a modulus
  to fit the required count. See [17 · DP](17-dynamic-programming.md).

</details>

**Drill 6.** *"Given a list of courses and their prerequisites, return a valid
order to complete them, or report that none exists."*

<details><summary>Reveal</summary>

- **Signal / tool:** Required-before relationships form directed edges:
  use **topological sort**, for example Kahn's indegree queue.
- **Why:** Indegree counts unmet prerequisites. A zero-indegree course is safe
  next; taking it removes its outgoing requirements. If courses remain but none
  is ready, they depend on a cycle and no complete ordering exists.
- **Sample / trace:** For 4 courses, pairs
  `[[1,0],[2,0],[3,1],[3,2]]` mean "second course before first".
  Queue `[0]` becomes `[1,2]`; removing both unlocks `[3]`.
  Return `[0,1,2,3]` or `[0,2,1,3]`. ✓
- **Alternatives / cost:** Brute force validates every permutation. DFS postorder
  also works, but needs three-colour cycle detection. Kahn processes each vertex
  and edge once: `O(V+E)` time and `O(V+E)` storage including the graph.
  See [13 · Graphs Fundamentals](13-graphs-fundamentals.md#topological-sort).

</details>

**Drill 7.** *"Find the length of the longest substring containing at most `k`
distinct characters."*

<details><summary>Reveal</summary>

- **Signal / tool:** A contiguous block with "at most k distinct" suggests a
  **sliding window** and character counts.
- **Why:** Extending cannot reduce the distinct count. A start that already
  gives too many distinct characters cannot become valid by extending further.
  Shrink until valid, deleting zero-count entries, then record the width.
- **Sample / trace:** `"eceba"`, `k=2`: `"ece"` has counts `{e:2,c:1}` and
  length 3. Adding `b` gives 3 distinct; remove `e`, then `c`, leaving `"eb"`.
  The longest valid length remains `3` (`"ece"`). ✓
- **Alternatives / cost:** Brute force enumerates substrings and counts each.
  Last-seen maps help related no-repeat windows, but ordinary DP adds no useful
  state here. Each pointer advances at most `n` times: expected `O(n)` time with
  hashing, and space for the characters currently tracked.
  See [06 · Sliding Window](06-two-pointers-and-sliding-window.md).

</details>

**Drill 8.** *"Each account has a name and a list of emails. Merge all accounts
that share at least one email into one person."*

<details><summary>Reveal</summary>

- **Signal / tool:** Repeated group merges suggest **union-find** over emails.
- **Why:** Union each account's first email with its other emails. An email
  shared by two accounts joins their groups; following these connections also
  merges A with C when A connects to B and B to C. Finally group by root.
  Sharing a name alone is not evidence to merge.
- **Sample / trace:** `["Ana","a@x","b@x"]` joins `a@x` and `b@x`;
  `["Ana","b@x","c@x"]` joins that component to `c@x`.
  The merged account contains Ana and `{a@x,b@x,c@x}`. ✓
- **Alternatives / cost:** Brute force repeatedly compares and merges overlapping
  accounts. DFS/BFS on an email graph also labels components and suits traversal.
  DSU gives amortised `O(α(U))` per union/find for `U` distinct emails;
  output sorting, if required, is additional work.
  See [20 · Union-Find](20-advanced-data-structures.md#-union-find-disjoint-set-union).

</details>

**Drill 9.** *"For each day's temperature, output how many days you must wait for
a warmer day (0 if none)."*

<details><summary>Reveal</summary>

- **Signal / tool:** "Next warmer" means **monotonic stack**, holding unresolved
  indices with non-increasing temperatures.
- **Why:** If today is warmer than the stack top, it is that day's **first**
  warmer day: any earlier warmer day would already have popped it. Store the
  index difference, pop, and repeat. Equal temperatures do not resolve a day.
- **Sample / trace:** `[73,74,75,71,69,72,76,73]`: push index 0; at index 1,
  pop 0 and write wait `1`; at index 2, pop 1 and write wait `1`.
  Final waits are `[1,1,4,2,1,1,0,0]`. Unresolved days keep zero. ✓
- **Alternatives / cost:** A rightward scan from every day costs `O(n²)`.
  Reverse scanning with a jump table is another approach. In the stack method,
  each index is pushed and popped at most once: `O(n)` time, `O(n)` space.
  See [09 · Stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece).

</details>

**Drill 10.** *"An array of `n + 1` integers has every value in `1..n`; exactly
one value repeats. Find it **without modifying the array** and in `O(1)` extra space."*

<details><summary>Reveal</summary>

- **Signal / tool:** Bounded values suggest indices; no mutation and constant
  space leave **Floyd's fast-slow cycle detection** as a linear-time candidate.
- **Why:** Follow `i → nums[i]` from **index 0**. No value points to 0, so the
  path starts outside its eventual cycle. The cycle entrance has an incoming
  edge from the path and one from the cycle: two indices contain that value.
  With only one repeated value, that entrance must be the duplicate.
- **Sample / trace:** `[1,3,4,2,2]` gives `0→1→3→2→4→2`.
  Starting both pointers at 0 and moving before comparison, their
  `(slow,fast)` positions are `(1,3)`, `(3,4)`, `(2,4)`, `(4,4)`.
  Reset one to 0 and move both one step: `(1,2)`, `(3,4)`, `(2,2)`.
  Return `2`. ✓
- **Alternatives / cost:** Pair checks take `O(n²)`; a hash set needs `O(n)`
  space. Sorting and marking mutate the input. Binary-searching value counts
  uses `O(n log n)` time and `O(1)` space; Floyd uses `O(n)` and `O(1)`.
  The [cycle-entry proof](10-linked-lists.md#-fast--slow-pointers) explains the reset.
  Reading **all** constraints is what rules out the easy tools.

</details>

> 💡 **Build the habit:** underline `n` and the load-bearing nouns (*subarray*,
> *prerequisites*, *stream*). State a candidate **and its legality condition**,
> then code. Repetition turns recognition into a reasoned choice, not luck.

> 📖 **Go deeper:** [Mixed problem sets](22-study-plan-and-problem-sets.md) ·
> [Mock interview practice](23-mock-interview-playbook.md).

---

**What you can do now.** You can read a statement for its limits before its story, name two or
three candidates, say what each of them needs, and break your own first idea with a small
example. That is the part of the interview nobody can prepare for you.

**Where to go next.** Do ten mixed problems from [22 · Study Plan](22-study-plan-and-problem-sets.md)
in which you only *name* the method and its condition, five minutes each, then check. After
that, read [01 · The Interview Landscape](01-interview-landscape.md) in full and practise saying
all of this aloud with [23 · The Interview Playbook](23-mock-interview-playbook.md).

---

## 📚 References & further reading

**Deep dives**
- [NeetCode Roadmap](https://neetcode.io/roadmap) — a map of the
  patterns that shows which to learn before which.
- [Tech Interview Handbook · Algorithms cheatsheet](https://www.techinterviewhandbook.org/algorithms/study-cheatsheet/)
  — per-topic "when to use" cues that mirror the keyword→tool table.
- [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) — chapter 2
  shows how the input limit implies a target complexity (free PDF).

**Drill the mapping**
- [USACO Guide](https://usaco.guide/) — modules organised by technique,
  training signal→tool recall.
- [CP-Algorithms](https://cp-algorithms.com/) — browse by category to memorise
  which structure answers which query.

**Practice**
- [NeetCode · Practice](https://neetcode.io/practice) — filter by pattern and
  time yourself *naming the tool* before coding.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | [AlgoMonster #70](https://algo.monster/liteproblems/70) | Easy | Drill 5 — counting DP (`ways[i] = ways[i−1] + ways[i−2]`) |
| 209 | [Minimum Size Subarray Sum](https://leetcode.com/problems/minimum-size-subarray-sum/) | [AlgoMonster #209](https://algo.monster/liteproblems/209) | Medium | 🧩 Worked walkthrough — variable sliding window justified by positive weights |
| 210 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | [AlgoMonster #210](https://algo.monster/liteproblems/210) | Medium | Drill 6 — Kahn's topological sort and cycle failure check |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | [AlgoMonster #212](https://algo.monster/liteproblems/212) | Hard | Pruning upgrade — removing exhausted trie branches during grid search |
| 287 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | [AlgoMonster #287](https://algo.monster/liteproblems/287) | Medium | Drill 10 — Floyd's cycle detection forced by no-mutation + `O(1)` space |
| 295 | [Find Median from Data Stream](https://leetcode.com/problems/find-median-from-data-stream/) | [AlgoMonster #295](https://algo.monster/liteproblems/295) | Hard | Drill 4 — balanced max-heap and min-heap pair for online median |
| 340 | [Longest Substring with At Most K Distinct Characters](https://leetcode.com/problems/longest-substring-with-at-most-k-distinct-characters/) 🔒 | [AlgoMonster #340](https://algo.monster/liteproblems/340) | Medium | Drill 7 — variable sliding window with character-frequency map |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | Drill 3 — frequency map + size-`k` min-heap or frequency buckets |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | [AlgoMonster #721](https://algo.monster/liteproblems/721) | Medium | Drill 8 — union-find over shared emails |
| 739 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | [AlgoMonster #739](https://algo.monster/liteproblems/739) | Medium | Drill 9 — monotonic non-increasing stack of unresolved day indices |
| 1235 | [Maximum Profit in Job Scheduling](https://leetcode.com/problems/maximum-profit-in-job-scheduling/) | [AlgoMonster #1235](https://algo.monster/liteproblems/1235) | Hard | 🧩 Thought aloud 2 — greedy by finish fails once bookings have prices; sort + DP + binary search |
| 1283 | [Find the Smallest Divisor Given a Threshold](https://leetcode.com/problems/find-the-smallest-divisor-given-a-threshold/) | [AlgoMonster #1283](https://algo.monster/liteproblems/1283) | Medium | Drill 2 — binary search on the answer over monotone rounded-up sums |
| 1293 | [Shortest Path in a Grid with Obstacles Elimination](https://leetcode.com/problems/shortest-path-in-a-grid-with-obstacles-elimination/) | [AlgoMonster #1293](https://algo.monster/liteproblems/1293) | Hard | 🧩 Thought aloud 3 — BFS whose state is a cell *and* the removals left |
| 1383 | [Maximum Performance of a Team](https://leetcode.com/problems/maximum-performance-of-a-team/) | [AlgoMonster #1383](https://algo.monster/liteproblems/1383) | Hard | 🧩 Thought aloud 5 — fix the minimum by sorting, keep the best sum in a heap |
| 1658 | [Minimum Operations to Reduce X to Zero](https://leetcode.com/problems/minimum-operations-to-reduce-x-to-zero/) | [AlgoMonster #1658](https://algo.monster/liteproblems/1658) | Medium | 🧩 Thought aloud 1 — what remains is one contiguous stretch; sliding window |
| 1755 | [Closest Subsequence Sum](https://leetcode.com/problems/closest-subsequence-sum/) | [AlgoMonster #1755](https://algo.monster/liteproblems/1755) | Hard | 🧩 Thought aloud 4 — limits rule out DP and full enumeration; meet in the middle |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [20 · Advanced Data Structures](20-advanced-data-structures.md) | [README](README.md) | [22 · Study Plan and Problem Sets](22-study-plan-and-problem-sets.md) |

