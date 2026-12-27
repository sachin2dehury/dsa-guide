# 17 · Dynamic Programming

> **Never answer the same question twice.** Some problems can be solved by trying every choice, but the search keeps meeting the same smaller problem again. Store each answer the first time, and an impossible search becomes a short loop.

This is the chapter most people give up on. The usual reason is that they are shown a finished table and asked to believe it. Here the table comes last. You start with a plain recursion that tries everything, which you can already write after [chapter 15](15-recursion-and-backtracking.md). You notice what it repeats, and the rest follows step by step.

You need recursion and the call stack from [chapter 15](15-recursion-and-backtracking.md), the idea from [chapter 16](16-greedy.md) that a greedy choice needs a proof, and [topological order](13-graphs-fundamentals.md#topological-sort) from chapter 13 for one remark.

**First reading:** one problem in four forms, the recipe, how to find the state, the two diagnostic questions and the cost; then Families 1 (linear), 2 (knapsack), 3 (grids) and 4 (two sequences), with worked problems 1–5. That is most of what interviews ask. **Second reading:** Families 5, 6, 8 and 10, reconstructing solutions, and worked problem 6. **Third, or when you need them:** Family 7 (after [chapter 18](18-bit-manipulation.md)) and Family 9.

**In this chapter:**
[One problem, four forms](#top-down-vs-bottom-up-one-problem-four-forms) ·
[The universal 5-step recipe](#the-universal-5-step-recipe) ·
[How to find the state](#how-to-find-the-state) ·
[Two diagnostic questions](#two-diagnostic-questions) ·
[Complexity of DP](#complexity-of-dp--states--work-per-state) ·
[Decode the question](#decoding-a-dp-question) ·
[Family 1 · Linear / 1-D](#family-1--linear--1-d-dp) ·
[Family 2 · Knapsack](#family-2--the-knapsack-family) ·
[Family 3 · 2-D grid](#family-3--2-d-grid-dp) ·
[Family 4 · Two-sequence / string](#family-4--two-sequence--string-dp) ·
[Family 5 · Palindrome](#family-5--palindrome-dp) ·
[Family 6 · Interval / matrix chain](#family-6--interval--mcm-style-dp) ·
[Family 7 · Bitmask](#family-7--bitmask-dp) ·
[Family 8 · Tree](#family-8--tree-dp) ·
[Family 9 · Digit](#family-9--digit-dp) ·
[Family 10 · State machine / stocks](#family-10--dp-on-state-machines--the-stock-family) ·
[Space optimisation](#space-optimisation-as-a-technique) ·
[Reconstructing the solution](#reconstructing-the-actual-solution) ·
[When DP is wrong](#when-dp-is-the-wrong-tool) ·
[Kotlin specifics](#-kotlin-specifics-for-dp) ·
[Debugging checklist](#-a-dp-debugging-checklist) ·
[Check yourself](#check-yourself) ·
[Problem set](#-problem-set--dynamic-programming) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## Top-down vs bottom-up: one problem, four forms

Five houses stand in a row, and a thief knows how much money is in each: `[2, 7, 9, 3, 1]`. If he robs two neighbouring houses, the alarm goes off. What is the most he can take? (This is *House Robber*, LC 198.)

**Can greed do it?** Take the richest house, then the richest that is still allowed: 9, then 2 and 1, together 12. That happens to be right. On `[5, 6, 5]` the same rule takes 6, while the two outer houses give 10. So no single choice is safe, and we must compare.

### Form A: try everything

Stand in front of house 0. There are two choices. *Skip* it, and then do as well as possible from house 1 on. Or *rob* it, and then house 1 is forbidden, so do as well as possible from house 2 on. Call "the most money from house `index` to the end" `robFrom(index)`. The sentence is already the program:

```kotlin
fun rob(nums: IntArray): Int {
    fun robFrom(index: Int): Int {
        if (index >= nums.size) return 0             // no houses left
        return maxOf(robFrom(index + 1),             // skip this house
                     nums[index] + robFrom(index + 2)) // rob this house
    }
    return robFrom(0)
}
```

It is correct: every allowed set of houses is one sequence of skip and rob decisions, and we take the better of the two at every step. It is also slow. Here is what happens for five houses. Each box is a call, with only its index shown:

```mermaid
flowchart TD
    A0["0"] -->|skip| B1["1"]
    A0 -->|rob| B2["2"]
    B1 -->|skip| C2["2"]
    B1 -->|rob| C3["3"]
    B2 -->|skip| D3["3"]
    B2 -->|rob| D4["4"]
    C2 -->|skip| E3["3"]
    C2 -->|rob| E4["4"]
    C3 -->|skip| F4["4"]
    D3 -->|skip| G4["4"]
    E3 -->|skip| H4["4"]
```

(The calls past the last house are left out.) "From house 4" is asked five times, "from house 3" three times, "from house 2" twice. Altogether there are 25 calls for five houses. For 40 houses there are 535,828,591.

**What is repeated?** Look at two routes to house 3: skip 0, 1 and 2; or skip 0, rob 1. They have collected different amounts. But the question from there on is the same: *what is the most from house 3 to the end?* The answer does not depend on how the thief got there. So there are only five different questions in the whole tree.

### Form B: remember the answers

Keep an array `memo` with one place for each question. Before working something out, look whether it is there. Afterwards, write it down. Nothing else changes:

```kotlin
fun rob(nums: IntArray): Int {
    val memo = IntArray(nums.size) { -1 }            // -1 = "not computed"
    fun robFrom(index: Int): Int {
        if (index >= nums.size) return 0
        if (memo[index] != -1) return memo[index]    // cache hit
        val best = maxOf(robFrom(index + 1), nums[index] + robFrom(index + 2))
        memo[index] = best                           // cache store
        return best
    }
    return robFrom(0)
}
```

Storing answers like this is called **memoisation** (from *memo*, a note). Because the function still starts from the big question and works down, this style is also called **top-down**. Follow it on `[2, 7, 9, 3, 1]`. The calls dive to the end first, so the answers are written from right to left:

| Written | Skip gives | Rob gives | Stored |
|---|---|---|---:|
| `memo[4]` | 0 | 1 + 0 | 1 |
| `memo[3]` | `memo[4]` = 1 | 3 + 0 | 3 |
| `memo[2]` | `memo[3]` = 3 | 9 + `memo[4]` = 10 | 10 |
| `memo[1]` | `memo[2]` = 10 | 7 + `memo[3]` = 10 | 10 |
| `memo[0]` | `memo[1]` = 10 | 2 + `memo[2]` = 12 | **12** |

Five answers, each found with two look-ups. For 40 houses that is 40 answers instead of half a billion calls.

⚠️ The value that means "not worked out yet" must be impossible as a real answer. Money is never negative, so −1 is safe here. If you use 0 instead, a real answer of 0 looks like an empty place, and it is worked out again each time. That is still correct, but it can be as slow as before. When any number may be an answer, use a separate `BooleanArray`.

### Form C: fill the table without recursion

Look at the table above. `memo[4]` was written first, and every later row needed only rows above it. The recursion did nothing but find that order. If we know the order, a loop can do it:

```kotlin
fun rob(nums: IntArray): Int {
    val houseCount = nums.size
    if (houseCount == 0) return 0
    val bestFrom = IntArray(houseCount + 2)          // bestFrom[houseCount] = 0 (base)
    for (house in houseCount - 1 downTo 0) {         // Step-4 order: decreasing
        bestFrom[house] = maxOf(bestFrom[house + 1], nums[house] + bestFrom[house + 2])
    }
    return bestFrom[0]
}
```

This is called **tabulation**, or **bottom-up**: begin with the smallest questions, and build up to the one you want. The array has two extra places, so that "from house 5" and "from house 6", both 0, need no special case. Cell by cell:

```text
index        0    1    2    3    4    5    6
money        2    7    9    3    1
start                                 0    0     nothing left to rob
house 4                          1    0    0     max(0, 1 + 0)
house 3                     3    1    0    0     max(1, 3 + 0)
house 2               10    3    1    0    0     max(3, 9 + 1)
house 1         10    10    3    1    0    0     max(10, 7 + 3)
house 0    12   10    10    3    1    0    0     max(10, 2 + 10)
```

What did we gain? No recursion, so no danger of a stack overflow with 100,000 houses, and a plain loop is faster than calls. What did we pay? We had to find the order ourselves.

### Form D: keep only what is still needed

Each cell reads the next two and nothing further away. When house 1 is computed, the values for houses 4, 5 and 6 are dead. So keep two numbers instead of an array:

```kotlin
fun rob(nums: IntArray): Int {
    var ahead1 = 0                                   // bestFrom[house+1]
    var ahead2 = 0                                   // bestFrom[house+2]
    for (house in nums.indices.reversed()) {
        val current = maxOf(ahead1, nums[house] + ahead2) // bestFrom[house]
        ahead2 = ahead1
        ahead1 = current
    }
    return ahead1                                    // bestFrom[0]
}
```

| `house`, value | `ahead1` | `ahead2` | skip | rob | `current` |
|---|---:|---:|---:|---:|---:|
| 4, 1 | 0 | 0 | 0 | 1 | 1 |
| 3, 3 | 1 | 0 | 1 | 3 | 3 |
| 2, 9 | 3 | 1 | 3 | 10 | 10 |
| 1, 7 | 10 | 3 | 10 | 10 | 10 |
| 0, 2 | 10 | 10 | 10 | 12 | **12** |

The price: the table is gone, so you can no longer look back and see *which* houses were robbed. If the question asks for them, stay with Form C ([more on this](#reconstructing-the-actual-solution)).

### 🤔 The four forms in plain English

| Form | What changed from the one before | Time | Space |
|---|---|---|---|
| **A. Recursion** | tries every choice | `O(2ⁿ)` | `O(n)` stack |
| **B. + Memo** | each question is answered once | `O(n)` | `O(n)` |
| **C. Table** | a loop in the right order replaces the calls | `O(n)` | `O(n)`, no stack |
| **D. Rolling** | old cells are thrown away | `O(n)` | `O(1)` |

**Only Form A needs thought.** B, C and D are routine changes to it. So when you meet a new problem, do not try to imagine the table. Write the recursion. If you can write it, you have solved the problem.

### Which form should you use?

| Aspect | Top-down (B) | Bottom-up (C, D) |
|---|---|---|
| Finding it | straight from the recursion | you must work out the order |
| Which questions are answered | only those that are really reached | all of them |
| Speed | calls, sometimes hashing | tight loops, usually faster |
| Saving memory | hard | easy |
| Deep recursion | ⚠️ `StackOverflowError` for a chain of about 10⁵ | no danger |

### 💡 The single most useful piece of DP advice

> **Write the brute-force recursion first, then add the memo.** In an interview, a clean memoised solution is a complete answer. Turn it into a table only if you are asked for less memory, or if the recursion could get too deep.

> 📖 **Go deeper:** [Memoization (Wikipedia)](https://en.wikipedia.org/wiki/Memoization) ·
> [26 · Templates — DP section](26-templates.md#12-dynamic-programming) ·
> [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp)

> 🏭 **Where this is actually used.** Gradle's build cache stores the result of a task under a key made from its inputs, which is memoisation. A spreadsheet recalculates its cells in the order in which they depend on each other, which is tabulation.

---

## The universal 5-step recipe

Now give names to what we just did. **Dynamic programming (DP)** means solving a problem by way of smaller problems of the same kind, and storing their answers. (The name says nothing useful; its inventor, Richard Bellman, chose it in the 1950s partly because it sounded good.) Five decisions define any DP, and we made all of them for the houses:

| Step | The question | For the houses |
|---|---|---|
| **1. State** | What does one stored answer *mean*? | `bestFrom[i]` = the most money from house `i` to the end |
| **2. Recurrence** | How do you get it from smaller ones? | `max(bestFrom[i+1], money[i] + bestFrom[i+2])` |
| **3. Base cases** | Which answers are known at once? | no houses left: 0 |
| **4. Iteration order** | In what order are the needed answers ready? | from the last house to the first |
| **5. Answer** | Which stored answer is the result? | `bestFrom[0]` |
| **6. Optimise space** *(optional)* | Which stored answers are still needed? | the last two |

The **state** is the description of one smaller problem, here just a house number. The **recurrence**, also called the **transition**, is the formula that leads from one state to smaller ones. Every solution in this chapter goes through these steps in this order.

### Step 1 — Define the state (the hardest step)

Write it as an English sentence with the word "the": "`dp[i]` is **the** largest amount from house `i` to the end." If you cannot finish the sentence, you do not have a state yet. If the sentence contains "it depends", something is missing from the state. The [next section](#how-to-find-the-state) is about nothing else.

### Step 2 — Write the recurrence

List the choices at one state. For each, say which smaller problem is left. Then combine them, according to what the question asks for:

- **the best value:** the minimum or maximum over the choices, each with its own cost;
- **how many ways:** the *sum* over the choices. They must not overlap, or something is counted twice;
- **is it possible:** true if *any* choice works.

The usual way in is to look at **the last decision** (or the first): the last coin, the last step, the last letter. There are only a few possibilities for it, and whatever came before is a smaller problem of the same kind.

### Step 3 — Base cases

Put the smallest input into your sentence from step 1, and answer it. "The most money from no houses" is 0. "The number of ways to climb zero stairs" is 1: do nothing. "Can the empty text be cut into words?" is yes. Do not copy base cases from another problem. A wrong base case is a very common DP bug, because everything is built on it.

### Step 4 — Iteration order (derive it, don't guess)

When you compute a cell, all the cells it reads must already be there. So read the recurrence:

> If a cell reads **smaller** indices, let that index go **up**. If it reads **larger** ones, let it go **down**. If it reads ranges *inside* its own range, go by **increasing length**.

The houses read `i + 1` and `i + 2`, so the loop went down. Draw an arrow from every state to the states that *use* it, and you have a directed graph without cycles. The order you are looking for is a [topological order](13-graphs-fundamentals.md#topological-sort) of it: everything needed comes first. If there *is* a cycle, states wait for each other, and no filling order exists. Then look again at the state, or use a method made for cycles, such as a shortest-path algorithm.

### Step 5 — Read off the answer

It follows from the sentence in step 1. "…of the first `i` items": the answer is the last cell. "…that *ends exactly at* `i`": the best one may end anywhere, so take the maximum over all cells. Mixing up these two is a common mistake.

### Step 6 — Optimise space (only after it works)

Do it last, and not at all if you still need to say *which* choices were made. See [Space optimisation](#space-optimisation-as-a-technique).

---

## How to find the state

Writing the recursion is easy when you know what its parameters should be. Those parameters *are* the state. So how do you find them?

### Start with a wrong state

You plan a week of training. Each day you run, swim or rest. Each activity gives points that depend on the day, and you may not do the same activity on two days in a row (resting twice is allowed and gives 0). Get as many points as you can.

| Day | Run | Swim | Rest |
|---|---:|---:|---:|
| 1 | 10 | 9 | 0 |
| 2 | 10 | 1 | 0 |
| 3 | 4 | 8 | 0 |

**First try.** "`best[day]` is the most points up to that day." After day 1 that is 10, by running. For day 2, running is now forbidden, so add swimming: 11. But swimming first and then running gives 9 + 10 = **19**. The state said "10 points", and hid the fact that decides everything: *what did you do yesterday?*

**The test that finds this.** Take two different pasts that your state considers equal, and ask: *can they have different futures?* "10 points by running" and "9 points by swimming" are both "after day 1", and one of them may run tomorrow while the other may not. So the state is too small.

**The repair.** Put the missing fact into the state: "`best[day][last]` is the most points up to that day if the activity on that day was `last`." Now the transition is clear. If today's activity is `last`, yesterday's was a different one, or a rest:

```text
best[day][run]  = points[day][run]  + max(best[day-1][swim], best[day-1][rest])
best[day][swim] = points[day][swim] + max(best[day-1][run],  best[day-1][rest])
best[day][rest] =                     max(all three of day-1)
```

Fill it by hand:

| After day | last = run | last = swim | last = rest |
|---:|---:|---:|---:|
| 1 | 10 | 9 | 0 |
| 2 | 10 + max(9, 0) = **19** | 1 + max(10, 0) = 11 | max(10, 9, 0) = 10 |
| 3 | 4 + max(11, 10) = 15 | 8 + max(19, 10) = **27** | max(19, 11, 10) = 19 |

The answer is the largest value in the last row, 27: swim, run, swim. On day 1 the best total was 10, and the winning plan needed the 9. "The best up to that day" would have thrown the 9 away.

```kotlin
// points[day] = [run, swim, rest]
fun bestTraining(points: Array<IntArray>): Int {
    val rest = 2
    var best = IntArray(3)                                  // before day 1: zero points, whatever comes next
    for (today in points) {
        best = IntArray(3) { last ->
            val allowed = (0..2).filter { it != last || last == rest }
            today[last] + allowed.maxOf { best[it] }
        }
    }
    return best.max()
}
```

### A state can also be too large

Suppose we had stored the *whole* list of past activities. Correct, but there are 3⁷ = 2,187 lists for a week, and no two calls are ever alike, so nothing is saved. We are back at brute force. The past matters only through what it *forbids or allows* later. Drop everything else.

So a good state is **the smallest description of the past that is enough to decide the future**. Too little gives wrong answers. Too much gives slow ones. If in doubt, begin with too much, get a correct program, and then ask of each parameter whether it is really needed.

### Heuristic 1 — "What varies as I recurse?"

Write the plain recursion. Every parameter that changes from call to call is part of the state; anything that stays the same is not. For the houses, only the index changed. For a bag with a weight limit, the index changes and so does the space left, so the state is `(index, space left)`.

### Heuristic 2 — "What would I need to know to finish the job from here?"

Imagine that a colleague has done half the work and gone home. What must the note on your desk say, so that you can finish without calling him?

- Buying and selling a share: *which day it is, and whether we own one now*. Not when it was bought.
- Placing queens: *which columns and diagonals are taken*.
- Cutting a text into words: *how far we have got*. Not which words were used.

The note is the state.

### Heuristic 3 — the "index + resource remaining" shape

Very many problems say "at most `k`", "within a budget of", "using no more than". Then the state is usually `(items considered so far, amount of the resource left)`.

### Heuristic 4 — add a dimension when a constraint is carried

| The rule says | Add to the state | Example |
|---|---|---|
| at most **k** transactions | how many are used | Best Time to Buy and Sell Stock IV |
| wait **one day** after selling | whether you are waiting | Stock with Cooldown |
| a weight limit | space left | 0/1 knapsack |
| each item once, in any order | the set of used items | shortest round trip, [Family 7](#family-7--bitmask-dp) |
| numbers up to `N` | whether the digits so far equal those of `N` | [Family 9](#family-9--digit-dp) |
| not the same as before | what the last one was | the training plan above |

### Then find the transition

With the state fixed, complete this sentence: "*To be in this state, the last thing that happened was … or … or …*" Each "or" is one term of the recurrence. Two checks:

1. **Nothing missing:** can you be in the state in a way that you did not list? For the training plan: could yesterday have been a rest day? Yes, so it must be in the formula.
2. **Nothing twice** (only for counting): can the same solution be counted under two of the cases?

Then test the formula on the smallest input that is not a base case, by hand, before you write any code.

### 🧠 Why minimality matters

The number of states decides the running time. Each fact you add multiplies it: 100 indices are 100 states; with a budget up to 1,000 they become 100,000; with a set of 20 used items, over a hundred million. So before you add a dimension, look for a way to *compute* it from the others. In [Partition to K Equal Sum Subsets](#partition-to-k-equal-sum-subsets-lc-698), "how full is the current group?" seems necessary, but it follows from the set of used numbers.

### Practise naming states

For each: what is the state, and what was the last decision? Do not solve the problem.

1. A frog jumps along stones and may jump 1, 2 or 3 stones forward. In how many ways can it reach stone `n`?
2. You paint a row of houses red, blue or green. Neighbours must differ. Each house and colour has its own price. What is the cheapest total?
3. How many strings of length `n` over the letters a and b have no two b's next to each other?
4. You climb stairs that cost energy, and you may skip two stairs at once *at most once* on the whole way. What is the least energy?
5. Two people share a list of presents as evenly in value as possible.

<details>
<summary><b>Answers</b></summary>

1. State: the stone `i`. Last jump: from `i−1`, `i−2` or `i−3`. The ways add.
2. State: `(house, its colour)`. The last decision is this house's colour; the house before had one of the other two. It is the training plan with a minimum.
3. State: `(length, was the last letter a b?)`. A string that ends in `b` comes from one that ends in `a`; one that ends in `a` comes from either. (Or only the length, if you argue with the last *two* letters: it ends in `a`, or in `ab`. That gives the Fibonacci numbers.)
4. State: `(stair, has the long jump been used?)`. "At most once" is a budget of 1.
5. State: `(presents considered, value given to person 1)`. The last decision is who gets the last present. You need only know *whether* a value can be reached; then take the reachable value closest to half.
</details>

---

## Two diagnostic questions

Before starting a DP, check that it is one. Two questions are enough, and it helps to ask them aloud.

### Requirement 1 — a valid state recurrence

*If I fix one decision, is the rest the same kind of problem, only smaller, and is its best solution what I want?*

Plan the cheapest drive from Pune to Goa. If the cheapest route passes through Kolhapur, then its second half must be the cheapest way from Kolhapur to Goa. Otherwise you could replace that half by a cheaper one and save money. This property, that a best solution is made of best solutions to its parts, is called **optimal substructure**.

### 🧠 Why it works — the cut-and-paste argument

The replacement is the proof. Assume that a best solution contains a part that is not best for its own smaller problem. Cut it out and paste in a better one. The total improves, so the solution was not best after all. Contradiction.

The argument has one condition: after the exchange, the whole must still be *allowed*. Here is a case where it is not. Look for the **longest** route from A to D that visits no town twice. Its last part need not be the longest route from its middle town, because that one might pass through towns that the first part has already used. The parts are not independent, so "the longest from this town" is not a valid state. You must also store which towns were used. That repairs the recurrence, but there are 2ⁿ sets of towns.

This resembles the exchange argument of [chapter 16](16-greedy.md#proof-technique-1-the-exchange-argument), but it asks for less. Greedy must know *which* first choice is safe. DP tries them all. For counting, "best" is replaced by "complete": every solution must be counted in exactly one case.

### Requirement 2 — do states overlap?

*Does the plain recursion ask the same question more than once?*

If yes, storing the answers pays off. This is called **overlapping subproblems**. If every question is asked only once, as in merge sort, where the pieces are all different, a memo saves nothing.

It is not strictly required. In a tree, each node is asked once, and computing an answer for each from its children is still called DP, because the thinking is the same. And repetition does not promise that the result is *fast*: with 2ⁿ different states, it stays exponential.

### One property without the other

| Problem | Parts of a best solution are best? | Same question repeated? | Result |
|---|---|---|---|
| Fibonacci numbers | yes, trivially | yes | DP |
| 0/1 knapsack | yes | yes, `(item, space left)` | DP |
| Merge sort | yes | no, every piece is different | divide and conquer |
| Paths in a graph without cycles; trees | yes | not needed | DP, each node once |
| Longest route without repeats, state = town | **no** | — | the state is wrong |
| The same, state = (used towns, town) | yes | yes | DP, but about 2ⁿ · n² steps |

The last problem is *NP-hard*: nobody knows a method that is fast for all large inputs. An exact DP for small `n` is still possible.

### How to check the recurrence and state graph (out loud)

1. "Suppose I fix the last decision. What is left is … which is the same problem with a smaller …"
2. "Two different pasts that lead to the same state have the same possible futures, because …"
3. "The number of different states is about …, and each looks at … choices."

Wording that often points to DP: *how many ways*, *the least or the most*, *is it possible*, *longest subsequence*, together with small limits on some number (an index, a budget, a count).

```mermaid
flowchart TD
    A["New problem"] --> B{"Fix the last<br/>decision — is the<br/>rest the SAME<br/>problem, smaller?"}
    B -- no --> C["Enlarge the state,<br/>or it is not DP: try greedy, a graph<br/>method, or plain search"]
    B -- yes --> D{"Are questions<br/>REPEATED in the<br/>recursion tree?"}
    D -- no --> E["A memo saves nothing.<br/>Divide and conquer, or a DP<br/>over a tree or DAG"]
    D -- yes --> F["Memoise or tabulate.<br/>Apply the 5-step recipe"]
```

> 📖 **Go deeper:** [Dynamic programming (Wikipedia)](https://en.wikipedia.org/wiki/Dynamic_programming) ·
> [Brilliant · DP intuition](https://brilliant.org/wiki/dynamic-programming/) ·
> [16 · Greedy — the exchange argument](16-greedy.md#proof-technique-1-the-exchange-argument)

---

## Complexity of DP = states × work per state

After storing the answers, each state is worked out once. So:

> **Time = number of different states × work for one state.**
> **Space = number of states you must keep.**

For the houses: `n` states, two look-ups each, so O(n). For the training plan: 3 states for each day, at most 3 look-ups each, so at most 9 steps a day. In an interview, count the states aloud, then the choices in each.

DP does not always mean "fast". For a bag with a limit of `W` grams, there are `n · W` states. If `W` is 1,000, fine. If it is 10¹², hopeless, although the number 10¹² takes only 13 digits to write. A running time that is modest in the *value* of a number, but grows exponentially with the number of *digits* you need to write it, is called **pseudo-polynomial**.

The table shows some examples from later in the chapter. *LCS* is the longest common subsequence, *MCM* is matrix chain multiplication, and *TSP* is the travelling salesman's shortest round trip.

| Problem | #states | work / state | Time | Space (naive → optimised) |
|---|---|---|---|---|
| [House Robber](https://leetcode.com/problems/house-robber/) | `n` | `O(1)` (2 choices) | `O(n)` | `O(n)` → `O(1)` |
| 0/1 Knapsack | `n·W` | `O(1)` | `O(nW)` | `O(nW)` → `O(W)` |
| [Coin Change](https://leetcode.com/problems/coin-change/) | `amount` | `O(coins)` | `O(amount·coins)` | `O(amount)` |
| LCS | `n·m` | `O(1)` | `O(nm)` | `O(nm)` → `O(min(n,m))` |
| [Edit Distance](https://leetcode.com/problems/edit-distance/) | `n·m` | `O(1)` | `O(nm)` | `O(nm)` → `O(m)` |
| Interval DP (MCM, Burst Balloons) | `n²` | `O(n)` (split point) | `O(n³)` | `O(n²)` |
| Bitmask (TSP) | `2ⁿ·n` | `O(n)` | `O(2ⁿ·n²)` | `O(2ⁿ·n)` |
| Digit DP | `digits·states·2` | `O(10)` | `O(digits·states·10)` | small |

💡 "Can you do better?" has two possible answers, and the formula shows them: **fewer states**, or **less work in each**. For the second, look at what the choices have in common. If a state takes the sum over a range of earlier cells, keep a [prefix sum](04-arrays-and-strings.md#prefix-sums-1d). If it takes the maximum over a sliding range, keep a [monotonic deque](09-stacks-and-queues.md#-the-monotonic-deque--sliding-window-maximum). If the earlier values are sorted, use binary search. The longest increasing subsequence goes from O(n²) to O(n log n) in that last way.

> 📖 **Go deeper:** [03 · Complexity — the complexity zoo](03-complexity-analysis.md#4-the-complexity-zoo-with-a-feel-for-scale) ·
> [27 · Cheatsheet — DP complexities](27-cheatsheet.md#dynamic-programming)

## Decoding a DP question

Use this table after the first reading, when you have met some of the families. It leads from the wording of a question to a first guess for the state. Then test the guess with the two-pasts question.

| Inputs → output | Clues in the wording and constraints | State that usually works | Target cost → first move |
|---|---|---|---|
| indexable sequence, local moves → count of ways | “how many ways”; choices partition by the last move; answers fit the stated type | one state per prefix/index; combine predecessors with `+` | `O(n · choices)`; write the recursive “last move” equation, then cache it |
| items + capacity/budget → min/max/feasible subset | “at most W”, “choose items”, “minimum coins”; each item once or reusable | `(item, remaining)`; reuse decides loop direction | `O(nW)`, pseudo-polynomial; 2-D memo first, roll to 1-D only after proving direction |
| grid + allowed moves → paths or best path value | “right/down”, “reach bottom-right”; obstacles and costs given | the cell itself; incoming edges reveal the fill order | `O(rows · cols)`; cache `(r,c)`, then fill in dependency order |
| two strings/sequences → length, count or edit cost | “subsequence”, “transform”, “match prefixes”; order preserved | two prefix lengths `(i,j)` | `O(nm)`; define exactly what prefixes `i,j` mean before coding |
| interval / choose a split → min/max over an ordering | “parenthesise”, “burst/cut last”; neighbours interact; `n` small enough for cubic work | `O(n²)` ranges, often `O(n)` split choices each | `O(n³)`; recursion on `(left,right)`, enumerating the final split |
| bounded flags/resources → count/optimise under rules | “at most k”, “which used”, “cannot act tomorrow”; small `k`, a mask, a holding state | every fact that changes future legality becomes a dimension | states × transitions; cached state machine, compress only once invariants are clear |

```mermaid
flowchart TD
    A["Read the contract"] --> B["List choices at one decision"]
    B --> C["Record only facts that affect future choices"]
    C --> D["State sentence: dp(state) means ..."]
    D --> E["Write recurrence and bases"]
    E --> F{"Dependencies point where?"}
    F -->|"smaller indices"| G["tabulate forward"]
    F -->|"larger indices"| H["tabulate backward"]
    F -->|"shorter ranges"| I["tabulate by increasing length"]
    G --> J["read answer, then consider rolling space"]
    H --> J
    I --> J
```

### How this chapter is built

The ten families that follow differ in what the state looks like: an index, an index with a budget, a cell in a grid, two positions in two texts, a range, a set, a node of a tree, a position in a number, or a day with a status. The method is the same each time. Read the first four in order; the others can be read when you need them. After the families come saving memory, recovering the actual solution, and when *not* to use DP.

---

## Family 1 · Linear / 1-D DP

You move along a row, and the state is one number: how far you have got. The houses were of this kind. What changes from problem to problem is how far back a cell must look.

```mermaid
flowchart LR
    D0["dp(0)"] --> D1["dp(1)"] --> D2["dp(i-2)"] --> D3["dp(i-1)"] --> D4["dp(i)"]
    D2 -. "also feeds" .-> D4
    D3 -. feeds .-> D4
```

The picture shows a problem that looks two cells back. Every arrow points forward, so one pass from left to right is enough.

### Climbing Stairs (LC 70)

You climb `n` stairs, one or two at a time. In how many ways? [Worked problem 1](#-worked-1-climbing-stairs-lc-70) derives it slowly. In short: the last move was one stair or two, so you came from stair `n − 1` or `n − 2`. No way of climbing belongs to both groups, so add them: `ways[n] = ways[n-1] + ways[n-2]`, with `ways[0] = ways[1] = 1`.

```kotlin
fun climbStairs(stepCount: Int): Int {
    var twoBack = 1; var oneBack = 1     // ways[step-2], ways[step-1]
    repeat(stepCount - 1) { val next = twoBack + oneBack; twoBack = oneBack; oneBack = next }
    return oneBack
}
```
**⏱️** `O(n)` time, `O(1)` space. **Variant:** *Min Cost Climbing Stairs (LC 746)*: each stair has a price that you pay when you stand on it. The same two cells, but you take the cheaper one: `dp[i] = cost[i] + min(dp[i-1], dp[i-2])`. The top lies *beyond* the last stair and can be reached from either of the last two, so the answer is `min(dp[n-1], dp[n-2])`. **Variant:** steps of up to `k` stairs: add the last `k` cells. Keep their sum in a variable (add the new one, subtract the one that falls out), and it is still O(n).

### House Robber I & II (LC 198, 213)

The first is the example from the start of the chapter. In the second, the houses stand **in a circle**, so the first and the last are neighbours and cannot both be robbed.

### 🧠 Why it works — the circular trick

One pass along the row cannot see this rule: at the last house, the state no longer knows whether the first was robbed. We could add that fact to the state. There is an easier way. In any allowed choice, at least one of the two ends is *not* robbed. So solve two ordinary rows, one without the first house and one without the last, and take the better result. Every allowed choice fits into at least one of the two, and neither can contain both ends.

Splitting a difficult rule into cases, each of which is a problem you already know, works for many circular problems.

**State.** Inside `robLine`, `ahead1` is `best[house+1]` and `ahead2` is `best[house+2]`, where
`best[house]` = the most money robbable from `nums[house..high]`.

```kotlin
fun rob(nums: IntArray): Int {
    val houseCount = nums.size
    if (houseCount == 1) return nums[0]
    fun robLine(low: Int, high: Int): Int {        // inclusive line rob
        var ahead1 = 0; var ahead2 = 0
        for (house in high downTo low) {
            val current = maxOf(ahead1, nums[house] + ahead2)
            ahead2 = ahead1; ahead1 = current
        }
        return ahead1
    }
    return maxOf(robLine(0, houseCount - 2), robLine(1, houseCount - 1))
}
```
**⏱️** `O(n)` time, `O(1)` space. ⚠️ Handle `n == 1` separately or the two ranges
become empty/negative. **Variant:** *House Robber III (LC 337)* is the same idea on
a **tree** → see [Family 8 · Tree DP](#family-8--tree-dp).

### Decode Ways (LC 91)

Letters are written as numbers: A is 1, B is 2, up to Z, 26. A message `"12"` could mean `AB` or `L`. In how many ways can a string of digits be read?

**The slow way** tries both ways to cut off the first piece, one digit or two, and goes on with the rest, which doubles at each step. **What is repeated?** "In how many ways can the rest from position 5 be read?" is asked for every way of reading the first five digits.

This is climbing stairs with conditions: one digit is a small step, two digits a large one, and some steps are not allowed.

**Recipe.** (1) `ways[end]` = number of ways to decode the **first `end` characters**
`digits[0..end-1]`. (2) The last piece is either **one digit** `digits[end-1]` (valid if it is
`1..9`, i.e. not `'0'`) contributing `ways[end-1]`, or **two digits** `digits[end-2..end-1]`
(valid if it forms `10..26`) contributing `ways[end-2]`. (3) `ways[0] = 1` (the empty
string has one decoding — the empty one). (4) increasing. (5) `ways[length]`.

```kotlin
fun numDecodings(digits: String): Int {
    val length = digits.length
    if (digits[0] == '0') return 0
    var twoBack = 1                   // ways[end-2]
    var oneBack = 1                   // ways[end-1]
    for (end in 2..length) {
        var current = 0
        if (digits[end - 1] != '0') current += oneBack            // one-digit
        val twoDigit = (digits[end - 2] - '0') * 10 + (digits[end - 1] - '0')
        if (twoDigit in 10..26) current += twoBack                // two-digit
        twoBack = oneBack; oneBack = current
    }
    return oneBack
}
```
**⏱️** `O(n)` time, `O(1)` space. 🐛 The `'0'` cases are the whole difficulty:
`"0"`, `"06"` (leading zero in a pair → invalid), `"100"`. A `'0'` is only legal as
the second digit of `10` or `20`.

### 🤔 Decode Ways dry run — `s = "226"`

| `end` | last 1 digit | last 2 digits | `ways[end-1]` used? | `ways[end-2]` used? | `ways[end]` |
|-----|------|------|------|------|-----|
| 0 | — | — | — | — | `1` |
| 1 | `2` ✓ | — | +1 | — | `1` |
| 2 | `2` ✓ | `22`∈[10,26] ✓ | +1 | +1 | `2` |
| 3 | `6` ✓ | `26`∈[10,26] ✓ | +2 | +1 | `3` |

Answer `ways[3] = 3` → `"BBF"`, `"BZ"`, `"VF"`.

### Word Break (LC 139)

Can a text be cut into words from a given list? You met the recursion and its cache in [chapter 15](15-recursion-and-backtracking.md#backtracking--memo--top-down-dp). Here is the same problem as a table. Look at the *last* word: if the text up to `end` can be cut, some last word starts at `start`, and the text up to `start` can be cut as well.

**Recipe.** (1) `canSegment[end]` = *is the prefix `text[0..end-1]` fully segmentable?* (boolean).
(2) `canSegment[end] = OR over start<end of ( canSegment[start] AND text[start..end-1] ∈ words )`.
(3) `canSegment[0] = true` (empty prefix). (4) increasing. (5) `canSegment[length]`.

```kotlin
fun wordBreak(text: String, wordDict: List<String>): Boolean {
    val words = wordDict.toHashSet()
    val maxLen = wordDict.maxOfOrNull { word -> word.length } ?: 0
    val length = text.length
    val canSegment = BooleanArray(length + 1); canSegment[0] = true
    for (end in 1..length) {
        // only look back up to the longest word — a real optimisation
        var start = end - 1
        while (start >= 0 && end - start <= maxLen) {
            if (canSegment[start] && text.substring(start, end) in words) {
                canSegment[end] = true
                break
            }
            start--
        }
    }
    return canSegment[length]
}
```
**⏱️** The shown code tries at most `L = maxLen` cuts for each endpoint, and each
`substring` creation/hash can cost `O(L)`, so its worst case is **`O(n·L²)`**
time and `O(n + dictionary size)` space. **Trie/index optimisation:**
storing words in a **trie** lets you extend one character at a time from `start`,
finding all dictionary words starting at `start` in `O(reach)` and avoiding repeated
`substring` allocation, giving `O(nL)` character visits. **Variant:**
*Word Break II (LC 140)* asks for **all** segmentations → memoised backtracking
returning `List<String>`; beware exponential output.

### Jump Game (LC 55) — DP vs greedy

`nums[index]` says how far you may jump from there. Can you reach the last place? You know the greedy answer from [chapter 16](16-greedy.md#jump-game-i--ii). Here is what it looks like as a DP:

- **DP view.** `reachable[index]` = *is index `index` reachable?*
  `reachable[index] = OR over earlier<index of ( reachable[earlier] AND earlier + nums[earlier] >= index )`.
  That is `O(n²)`.
- **Greedy view.** Track the **farthest reachable index** in one pass; if `index` ever
  exceeds `farthest`, fail; else the answer is `farthest >= nums.lastIndex`. That is `O(n)`.

```kotlin
fun canJump(nums: IntArray): Boolean {
    var farthest = 0
    for (index in nums.indices) {
        if (index > farthest) return false        // stuck before reaching index
        farthest = maxOf(farthest, index + nums[index])
    }
    return true
}
```

### 💡 When DP is *not* the best tool

Jump Game **has** valid DP, but a greedy pass dominates it (`O(n)` vs `O(n²)`,
`O(1)` vs `O(n)` space). This is the canonical "DP works but greedy is better" case
— see [16 · Greedy](16-greedy.md#jump-game-i--ii) for the proof. The reason: the reachable indices always form one unbroken stretch, so a whole row of true/false cells can be replaced by its right end. When you have a working DP, look at the table and ask whether it has such a simple shape. *Jump Game II (LC 45)*, the fewest jumps, works in the same way.

### Maximum Subarray / Kadane (LC 53)

Find the unbroken stretch of a list with the largest sum. The slow way adds up every stretch, O(n²) of them. *Kadane* is the
statistician Joseph "Jay" Kadane, who devised this one-pass scan; Jon Bentley
popularised it in his 1984 *Programming Pearls* column.

### 🧠 Why it works — deriving Kadane as DP

Try the obvious state first: `best[i]` is the largest sum of a stretch *somewhere* in the first `i` numbers. Now add number `i`. Can it be joined to that best stretch? Only if the stretch ends directly before it, and the state does not say where it ends. Two pasts with the same `best` have different futures. The state is too small.

So make the missing fact part of the sentence: `endingHere[i]` is the largest sum of a stretch that **ends exactly at** `i`. Then there are two cases. Either the stretch continues the best one that ends at `i − 1`, or it starts new at `i`:

`endingHere[i] = max(nums[i], endingHere[i-1] + nums[i])`

For `[4, -6, 3, 2, -1]`:

| Number | 4 | −6 | 3 | 2 | −1 |
|---|--:|--:|--:|--:|--:|
| `endingHere` | 4 | −2 | 3 | 5 | 4 |

At 3 it is better to start again than to drag −2 along. The best stretch may end anywhere, so the answer is the largest number in the row, 5, not the last one. Only the previous cell is used, so one variable is enough.

"Ending exactly here" is a trick worth remembering. It is used whenever something must be *connected* to what came before.

```kotlin
fun maxSubArray(nums: IntArray): Int {
    var endingHere = nums[0]      // best subarray ending at this index
    var best = nums[0]            // max over all endings
    for (index in 1 until nums.size) {
        endingHere = maxOf(nums[index], endingHere + nums[index])
        best = maxOf(best, endingHere)
    }
    return best
}
```
**⏱️** `O(n)` time, `O(1)` space. 🐛 Initialise `best` to `nums[0]`, **not** `0` —
an all-negative array like `[-3,-1,-2]` must return `-1`. **Variant:** *Maximum
Product Subarray (LC 152)* carries **two** states (max and min ending here) because
a negative flips min↔max. **Variant:** to return the indices, remember where the
current run started whenever you "start fresh".

### Longest Increasing Subsequence (LC 300) — two algorithms

Cross out numbers so that the rest is strictly increasing. How long can the rest be?

**Algorithm A, O(n²).** As with the largest sum, the state must say where the subsequence ends, because the next number has to be compared with its last one. `longestEndingAt[end]` is the length of the longest increasing subsequence whose last element is `nums[end]`. The element before it can be any earlier, smaller number; take the one with the longest chain, and add 1. If there is none, the length is 1. The answer is the largest cell. A trace is in [worked problem 3](#-worked-3-longest-increasing-subsequence-lc-300).

```kotlin
fun lengthOfLIS(nums: IntArray): Int {
    val longestEndingAt = IntArray(nums.size) { 1 }
    var best = 0                                // 0 so an empty array answers 0
    for (end in nums.indices) {
        for (start in 0 until end)
            if (nums[start] < nums[end])
                longestEndingAt[end] = maxOf(longestEndingAt[end], longestEndingAt[start] + 1)
        best = maxOf(best, longestEndingAt[end])
    }
    return best
}
```

**Algorithm B, O(n log n)** *(second reading)*. **What does A waste?** For each number it looks at *all* earlier ones. But suppose two earlier chains both have length 3, one ending in 5 and the other in 9. Whatever can follow the 9 can also follow the 5. The one ending in 9 is useless, so for every length it is enough to remember the **smallest last value**. Call this list `tails`: `tails[0]` for length 1, `tails[1]` for length 2, and so on.

These values increase from left to right, so a new number can be placed with binary search. Find the first tail that is not smaller than it. The new number gives a chain of that length with a smaller or equal end, so it replaces that tail. If all tails are smaller, the number extends the longest chain, and the list grows by one. (The method is also called *patience sorting*, after a card game with piles.)

```kotlin
fun lengthOfLIS(nums: IntArray): Int {
    val tails = ArrayList<Int>()
    for (value in nums) {
        var low = 0; var high = tails.size
        while (low < high) {                    // lower_bound: first tail >= value
            val middle = (low + high) ushr 1
            if (tails[middle] < value) low = middle + 1 else high = middle
        }
        if (low == tails.size) tails.add(value) else tails[low] = value
    }
    return tails.size
}
```

### ⚠ The `tails` array is **not** the LIS — but its length is correct

Take `[4, 5, 1]`. After 4 and 5, `tails` is `[4, 5]`. Then 1 replaces the 4: `[1, 5]`. But 1 comes *after* 5 in the input, so `1, 5` is not a subsequence. Its length, 2, is right.

Why is the length always right? Each `tails[k]` is the end of some real chain of length `k + 1`; it is just that different entries may belong to different chains. The list grows only when a number really extends a chain, and it can always do so when a longer chain exists, because the smallest possible end is stored.

For a strictly increasing subsequence, search the first tail `>= value`. If equal neighbours are allowed, search the first tail `> value` ([both searches](07-binary-search.md#lowerbound--upperbound)). To return the subsequence itself, store for every element which element came before it; [worked problem 3](#-worked-3-longest-increasing-subsequence-lc-300) does that.

### 🤔 LIS `O(n log n)` dry run — `nums = [10, 9, 2, 5, 3, 7, 101, 18]`

| `value` | binary-search slot | action | `tails` after |
|-----|-----|-----|-----|
| 10 | 0 (empty) | append | `[10]` |
| 9 | 0 (`10>=9`) | overwrite | `[9]` |
| 2 | 0 (`9>=2`) | overwrite | `[2]` |
| 5 | 1 (past `2`) | append | `[2,5]` |
| 3 | 1 (`5>=3`) | overwrite | `[2,3]` |
| 7 | 2 (past `3`) | append | `[2,3,7]` |
| 101 | 3 | append | `[2,3,7,101]` |
| 18 | 3 (`101>=18`) | overwrite | `[2,3,7,18]` |

`tails.size = 4` → LIS length is 4 (e.g. `2,3,7,101`). Note the final `tails`
`[2,3,7,18]` is itself a valid LIS here, but that is not guaranteed in general.

### Number of LIS (LC 673) & Russian Doll Envelopes (LC 354)

- **Number of LIS.** Carry a second array `count[end]` alongside `longestEndingAt[end]`, with every
  cell starting at 1 (the number alone): when
  `longestEndingAt[start]+1 > longestEndingAt[end]` reset `count[end] = count[start]`; when
  `longestEndingAt[start]+1 == longestEndingAt[end]` add
  `count[end] += count[start]`. Answer = sum of `count[end]` over all `end` with maximal
  `longestEndingAt[end]`. `O(n²)`.
- **Russian Doll Envelopes.** Sort by width **ascending**, and for equal widths by
  height **descending** (so two same-width envelopes never nest), then run LIS on
  the **heights**. The descending tie-break is the trick — it forbids stacking
  equal widths while letting the `O(n log n)` LIS do the rest. `O(n log n)`.

### Linear DP recap

| Problem | State `dp[i]` means | Transition | Space opt |
|---|---|---|---|
| Climbing Stairs 70 | #ways to reach step `i` | `dp[i-1]+dp[i-2]` | 2 vars |
| House Robber 198 | best rob of prefix/suffix | `max(dp[i-1], nums[i]+dp[i-2])` | 2 vars |
| Min Cost Climb 746 | min cost to reach `i` | `cost[i]+min(dp[i-1],dp[i-2])` | 2 vars |
| Decode Ways 91 | #decodings of first `i` | `[digit ok]dp[i-1]+[pair ok]dp[i-2]` | 2 vars |
| Word Break 139 | prefix `i` segmentable? | OR over cuts `j` | full array |
| Max Subarray 53 | best sum ending at `i` | `nums[i]+max(0,dp[i-1])` | 1 var |
| LIS 300 | longest inc. subseq ending at `i` | `1+max(dp[j])` / patience | `tails` array |

> 📖 **Go deeper:** [LIS (CP-Algorithms)](https://cp-algorithms.com/sequences/longest_increasing_subsequence.html) ·
> [26 · Templates — LIS](26-templates.md#longest-increasing-subsequence) ·
> [16 · Greedy — Jump Game](16-greedy.md#jump-game-i--ii)

> 🏭 **Where this is actually used.** Streaming analytics keep "best run so far"
statistics with exactly this one-pass recurrence, and typesetting engines such as
TeX choose where to break each paragraph with a linear DP over break positions.

## Family 2 · The Knapsack family

You have a bag that can carry a limited weight, and a pile of items. Each is either packed whole or left. Which should you take? [Chapter 16](16-greedy.md#counterexample-2--01-knapsack-by-value-density) showed that "best value per kilogram first" fails. Many questions that never mention a bag have the same form: choose some of the numbers so that they add up to a target.

Two features tell the members of the family apart:

| Question to ask | Possible answers | What it changes in the code |
|---|---|---|
| May an item be used again? | once (**0/1**) or without limit (**unbounded**) | the direction of the inner loop |
| What is wanted? | the best value, how many ways, or whether it is possible | `max`/`min`, `+`, or `or` |

### The 0/1 knapsack, from recursion to table

Three items and a bag for 4 kg:

| Item | Weight | Value |
|---|---:|---:|
| 1 guitar | 1 | 15 |
| 2 laptop | 3 | 20 |
| 3 speaker | 4 | 30 |

**The slow way.** Go through the items; for each, leave it or take it: 2ⁿ sets. As a recursion, `best(items, space)` is the largest value using only the first `items` items and at most `space` kilograms:

```text
best(items, space) = max( best(items-1, space),                              leave the last item
                          value + best(items-1, space - weight) )            take it, if it fits
best(0, space)     = 0
```

**What is repeated?** Two sets with the same weight, made from the same first items, leave the same space for the rest. With whole kilograms there are only `items × (capacity + 1)` different questions, however many sets there are.

**The table.** One row for "using the first 0, 1, 2, 3 items", one column for each amount of space. A cell reads the row above, twice: the cell directly above (leave), and the cell above and `weight` places to the left (take). So fill it row by row.

| Space | 0 | 1 | 2 | 3 | 4 |
|---|--:|--:|--:|--:|--:|
| no items | 0 | 0 | 0 | 0 | 0 |
| + guitar (1 kg, 15) | 0 | 15 | 15 | 15 | 15 |
| + laptop (3 kg, 20) | 0 | 15 | 15 | 20 | **35** |
| + speaker (4 kg, 30) | 0 | 15 | 15 | 20 | **35** |

Work out a few cells yourself, and compare:

- *Guitar row, space 1:* leave it: 0 (above). Take it: 15 + (row above, space 0) = 15. The larger is 15.
- *Laptop row, space 2:* it weighs 3 and does not fit. Copy the cell above: 15.
- *Laptop row, space 3:* leave: 15. Take: 20 + (row above, space 0) = 20. So 20: with 3 kg, the laptop alone beats the guitar alone.
- *Laptop row, space 4:* leave: 15. Take: 20 + (row above, space **1**) = 20 + 15 = 35. Both fit.
- *Speaker row, space 4:* leave: 35. Take: 30 + (row above, space 0) = 30. So leave it.

The answer is in the last cell, 35: guitar and laptop. To see *which* items, walk back. The last cell equals the one above it, so the speaker was left. The cell above that differs from the one above *it* (15), so the laptop was taken; go to space 4 − 3 = 1. There the 15 differs from the 0 above, so the guitar was taken.

```kotlin
fun knapsack01(weights: IntArray, values: IntArray, capacity: Int): Int {
    val itemCount = weights.size
    val bestValue = Array(itemCount + 1) { IntArray(capacity + 1) }
    for (item in 1..itemCount) for (cap in 0..capacity) {
        bestValue[item][cap] = bestValue[item - 1][cap]       // skip item-1
        if (weights[item - 1] <= cap)
            bestValue[item][cap] = maxOf(
                bestValue[item][cap],
                values[item - 1] + bestValue[item - 1][cap - weights[item - 1]]
            )
    }
    return bestValue[itemCount][capacity]
}
```
**⏱️** `O(nW)` time and space for `n` items and capacity `W`. This is [pseudo-polynomial](#complexity-of-dp--states--work-per-state): fine for a capacity of 10,000, hopeless for 10¹².

```mermaid
flowchart TD
    current["bestValue(item, cap)"] --> skip["bestValue(item-1, cap)  (skip)"]
    current --> take["bestValue(item-1, cap - weights(item-1))  (take)"]
    skip --> note["needs previous ROW only"]
    take --> note
```

### The 1-D rolling array — and the reverse-iteration rule

Every cell reads only the row directly above. So keep a single row and overwrite it for each item. But careful: *take* needs the **old** value at `cap − weight`, a cell to the left. If we go from left to right, that cell has already been overwritten. Going from right to left, it is still old.

```kotlin
// 0/1 knapsack, 1-D: iterate capacity DOWNWARD
fun knapsack01(weights: IntArray, values: IntArray, capacity: Int): Int {
    val bestValue = IntArray(capacity + 1)         // bestValue[cap] = best value at capacity cap
    for (item in weights.indices)
        for (cap in capacity downTo weights[item]) // ⬅ reverse
            bestValue[cap] = maxOf(bestValue[cap], values[item] + bestValue[cap - weights[item]])
    return bestValue[capacity]
}
```

### 🧠 Why reverse for 0/1, forward for unbounded

Take one item of weight 1 and value 15, and a row of zeros for the spaces 0 to 4.

- **From right to left:** space 4 reads space 3, still 0, and becomes 15. Space 3 reads space 2, still 0: 15. And so on. The row ends as `0 15 15 15 15`: the item was used at most once.
- **From left to right:** space 1 reads space 0 and becomes 15. Space 2 reads space 1, which is *already 15*, and becomes 30. Then 45, then 60. The row is `0 15 30 45 60`: the item was used again and again.

For the 0/1 problem the second is a bug. If every item may be used without limit, it is exactly what you want. So the direction of the inner loop decides whether an item can be reused: **down for once, up for without limit.**

```kotlin
// Unbounded knapsack, 1-D: iterate capacity UPWARD
fun knapsackUnbounded(weights: IntArray, values: IntArray, capacity: Int): Int {
    val bestValue = IntArray(capacity + 1)         // same bestValue[cap] meaning as above
    for (item in weights.indices)
        for (cap in weights[item]..capacity)       // ➡ forward
            bestValue[cap] = maxOf(bestValue[cap], values[item] + bestValue[cap - weights[item]])
    return bestValue[capacity]
}
```

### Subset Sum / Partition Equal Subset Sum (LC 416)

Can the numbers in a list be divided into two groups with the same sum? `[1,5,11,5]` can: 11 on one side, 1 + 5 + 5 on the other.

**The step that opens the problem:** you do not have to build two groups. If the total is `T`, each group must have `T/2`. Find *one* set with that sum, and the rest makes the other. (If `T` is odd, the answer is no.) That is a bag of capacity `T/2` that must be filled *exactly*, and we only ask whether it is possible.

**Recipe.** (1) `reachable[cap]` = *is a subset sum of exactly `cap` achievable?* (boolean).
(2) `reachable[cap] = reachable[cap] OR reachable[cap - num]`. (3) `reachable[0] = true`
(empty subset). (4) 0/1 → `cap` **downward**. (5) `reachable[target]`.

```kotlin
fun canPartition(nums: IntArray): Boolean {
    val total = nums.sum()
    if (total % 2 != 0) return false
    val target = total / 2
    val reachable = BooleanArray(target + 1); reachable[0] = true
    for (num in nums)
        for (cap in target downTo num)                // 0/1 → reverse
            reachable[cap] = reachable[cap] || reachable[cap - num]
    return reachable[target]
}
```
For `[1,5,11,5]` the target is 11. The reachable sums grow like this: {0}; with 1: {0, 1}; with 5: {0, 1, 5, 6}; with 11: also 11. Yes ✓.

**⏱️** `O(n · sum)` time, `O(sum)` space.

### Target Sum (LC 494) — the +/− → subset-sum reduction

Put a plus or a minus before every number so that the result is `target`. In how many ways? For `[1,1,1,1,1]` and target 3 there are five: one of the numbers gets the minus.

### 🧠 Why it reduces to subset sum

Let `P` = sum of the `+` group, `N` = sum of the `−` group. Then `P − N = target`
and `P + N = total`. Add them: `2P = target + total`, so `P = (target + total) / 2`.
**Counting sign assignments becomes counting subsets that sum to `P`.** If
`target + total` is odd or negative, the answer is `0`.

**State.** `ways[cap]` = the **number of subsets** of the numbers processed so far that
sum to exactly `cap`.

```kotlin
fun findTargetSumWays(nums: IntArray, target: Int): Int {
    val total = nums.sum()
    val shifted = target + total
    if (shifted < 0 || shifted % 2 != 0) return 0
    val plusSum = shifted / 2
    val ways = IntArray(plusSum + 1); ways[0] = 1    // counting → start at 1
    for (num in nums)
        for (cap in plusSum downTo num)              // 0/1 → reverse
            ways[cap] += ways[cap - num]
    return ways[plusSum]
}
```
**⏱️** `O(n·P)`. **Variant:** *Last Stone Weight II (LC 1049)* is the same
partition — smash stones = split into two groups minimising `|P − N|`; find the
achievable subset sum closest to `total/2`, answer `total − 2·best`. **Variant:**
*Ones and Zeroes (LC 474)* is knapsack with a **2-D capacity** `(zeros, ones)` — the
"weight" of a string is a pair, so you get `dp[z][o]` and iterate both **downward**.

### Coin Change (LC 322) vs Coin Change II (LC 518) — the loop-order gotcha

Two questions about coins that you may use as often as you like. They look alike, and the difference between their loops is a favourite interview question:

- **Coin Change (322)** asks the **minimum number of coins** to make `amount`.
- **Coin Change II (518)** asks the **number of combinations** that make `amount`
  (`{1,2,2}` and `{2,1,2}` are the **same** combination).

**Coin Change (min coins).** `minCoins[sum]` = fewest coins summing to `sum`;
`minCoins[sum] = min over coins of ( 1 + minCoins[sum - coin] )`; `minCoins[0] = 0`, else `∞`.

```kotlin
fun coinChange(coins: IntArray, amount: Int): Int {
    val minCoins = IntArray(amount + 1) { amount + 1 } // "∞" sentinel
    minCoins[0] = 0
    for (coin in coins)
        for (sum in coin..amount)                    // unbounded → forward
            minCoins[sum] = minOf(minCoins[sum], minCoins[sum - coin] + 1)
    return if (minCoins[amount] > amount) -1 else minCoins[amount]
}
```

**Coin Change II (count combinations).** `ways[sum]` = the number of distinct
**combinations** of the coins processed so far that sum to exactly `sum`.

```kotlin
fun change(amount: Int, coins: IntArray): Int {
    val ways = IntArray(amount + 1); ways[0] = 1
    for (coin in coins)                              // OUTER: coin
        for (sum in coin..amount)                    // INNER: amount
            ways[sum] += ways[sum - coin]
    return ways[amount]
}
```

### 🧠 Why outer-item = combinations, outer-amount = permutations

The rule first, then the reason:

> **Outer loop over items, inner loop over amount → counts COMBINATIONS**
> (order-insensitive).
> **Outer loop over amount, inner loop over items → counts PERMUTATIONS**
> (order-sensitive).

**The mechanism.** When the **coin loop is outermost**, each coin is fully processed
before the next coin ever appears. So any counted way lists coins in the **fixed order
they were introduced** — you can never form both `1 then 2` and `2 then 1`, because
by the time you use coin `2`, coin `1`'s contributions are frozen. That collapses
`{1,2}` and `{2,1}` into one → **combinations**.

When the **amount loop is outermost**, at each amount you re-consider **all** coins,
so `ways[3]` counts "reach 3 by last adding a 1 (from `ways[2]`)" **and** "by last
adding a 2 (from `ways[1]`)" independently — every *ordering* of coins is a distinct
path → **permutations** (this is exactly *Combination Sum IV, LC 377*, whose title
is a misnomer: it counts ordered sequences).

### 🤔 Dry run — combinations vs permutations, `coins=[1,2]`, `amount=3`

**Combinations (outer coin):**

| after processing | `ways[0]` | `ways[1]` | `ways[2]` | `ways[3]` |
|---|---|---|---|---|
| init | 1 | 0 | 0 | 0 |
| coin **1** (`sum`: 1→3) | 1 | 1 | 1 | 1 |
| coin **2** (`sum`: 2→3) | 1 | 1 | 2 | 2 |

Result `ways[3] = 2`: `{1,1,1}` and `{1,2}`. Order ignored. ✅

**Permutations (outer amount), `ways[sum] += ways[sum - coin]` for both coins each `sum`:**

| `sum` | contributions | `ways[sum]` |
|---|---|---|
| 0 | — | 1 |
| 1 | `ways[0]` (coin 1) | 1 |
| 2 | `ways[1]`(c1) + `ways[0]`(c2) | 2 |
| 3 | `ways[2]`(c1) + `ways[1]`(c2) | 3 |

Result `3`: `1+1+1`, `1+2`, `2+1`. Order matters. ✅ Same recurrence, **swapped loop
nesting**, different meaning. ⚠️ If you ever get "too many" ways in a combination
problem, you almost certainly nested the loops the permutation way.

### Knapsack family recap

| Problem | Reuse | Objective | Loop dir | Init |
|---|---|---|---|---|
| 0/1 Knapsack | once | max value | reverse | `dp[0]=0` |
| Partition Equal Subset 416 | once | feasible | reverse | `dp[0]=true` |
| Target Sum 494 | once | count | reverse | `dp[0]=1` |
| Last Stone Weight II 1049 | once | min diff | reverse | `dp[0]=true` |
| Ones and Zeroes 474 | once | max count (2-D cap) | reverse×2 | `dp[0][0]=0` |
| Coin Change 322 | unlimited | min coins | forward | `dp[0]=0`, rest ∞ |
| Coin Change II 518 | unlimited | count combos | forward, **outer coin** | `dp[0]=1` |
| Combination Sum IV 377 | unlimited | count perms | forward, **outer amount** | `dp[0]=1` |

> 📖 **Go deeper:** [Knapsack (CP-Algorithms)](https://cp-algorithms.com/dynamic_programming/knapsack.html) ·
> [26 · Templates — 0/1 knapsack](26-templates.md#zero-one-knapsack) ·
> [26 · Templates — unbounded knapsack](26-templates.md#unbounded-knapsack)

> 🏭 **Where this is actually used.** Resource allocation runs on this shape:
fitting jobs into a fixed compute or budget quota, loading cargo under a weight
cap, and cutting-stock planning in manufacturing are all knapsack variants.

## Family 3 · 2-D grid DP

A robot stands in the top left corner of a grid and may move only right or down. How many different ways lead to the bottom right corner?

**The slow way** follows every route. In a 3 × 3 grid there are 6; in a 17 × 17 grid, over 600 million. **What is repeated?** Many routes pass through the same cell, and from there on they have the same possibilities. So the state is the cell.

**The last move** into a cell came from above or from the left. No route does both, so the numbers add.

```mermaid
flowchart LR
    subgraph "dependency of ways(row, col) when moving right/down"
      fromAbove["ways(row-1, col)  (from above)"] --> here["ways(row, col)"]
      fromLeft["ways(row, col-1)  (from left)"] --> here
    end
```

### Unique Paths I / II (LC 62, 63)

`ways[row][col]` is the number of routes to that cell. In the first row you can only have come from the left, and in the first column only from above, so those cells are 1. Fill the rest row by row:

```text
1  1  1
1  2  3        2 = 1 + 1,   3 = 1 (above) + 2 (left)
1  3  6        3 = 2 + 1,   6 = 3 + 3
```

A cell reads the one above and the one to the left. With a single row, `ways[col]` still holds the value from above until you overwrite it, and `ways[col-1]` has just been written and is the left one. So the whole step is `ways[col] += ways[col-1]`:

```kotlin
fun uniquePaths(rowCount: Int, colCount: Int): Int {
    val ways = IntArray(colCount) { 1 }         // first row
    for (row in 1 until rowCount)
        for (col in 1 until colCount)
            ways[col] += ways[col - 1]          // ways[col] is "above", ways[col-1] is "left"
    return ways[colCount - 1]
}
```
**⏱️** `O(mn)` time, `O(n)` space (rolling row). **Unique Paths II (63)** adds
obstacles: an obstacle cell gets `ways = 0` (unreachable), and the first row/column
stop propagating once blocked. 🐛 On an obstacle, set `ways[col] = 0` *instead of* adding. If you set it to 0 and then still add `ways[col-1]`, the blocked cell counts routes again. [Worked problem 4](#-worked-4-unique-paths-ii-lc-63) has the code.

### Minimum Path Sum (LC 64)

Each cell now has a price, and you want the cheapest route. The same two ways lead into a cell, but you take the cheaper one instead of adding:
`dp[row][col] = grid[row][col] + min(dp[row-1][col], dp[row][col-1])`.
The first row and column are running sums, since there is only one way in. **Variant:** *Triangle
(LC 120)* — a triangular grid where `dp[i][j] = tri[i][j] + min(dp[i+1][j],
dp[i+1][j+1])`; iterate rows **bottom-up** so each cell reads the row below, answer
`dp[0][0]`, `O(n)` space. **Variant:** *Minimum Falling Path Sum (LC 931)* allows a
diagonal step so three predecessors.

### Dungeon Game (LC 174) — why you MUST iterate backwards

*Second reading.* A knight walks from the top left to the bottom right, moving right or down. Each cell adds to his health or takes some away. If it ever falls below 1, he dies. With how much health must he start, at least?

### 🧠 Why forward DP fails and backward DP works

Try the usual state: the best route *up to* a cell. What does "best" mean? The route with the most health now? Or the one whose lowest point was least bad? Take two routes to the same cell. Route A has gained 5 in total, but needed a start of 4 to survive a bad cell on the way. Route B has gained 2, and a start of 1 was enough. If the next cell costs 4, B is better: a start of 3 will do, against 4 for A. If it costs 10, A is better: 6 against 9. So neither number alone is enough, and what you need depends on what lies ahead.

Look from the other end. "How much health do I need when I *enter* this cell, to survive from here on?" depends only on the cells ahead. The past does not matter at all. So let the state describe the future, and start at the goal:

- **State.** `minHealth[row][col]` = *the minimum health needed **upon entering** `(row, col)` to
  survive to the goal.*
- **Recurrence.** You will next go to the cheaper of below/right, needing
  `need = min(minHealth[row+1][col], minHealth[row][col+1])`. Entering `(row, col)` you have `need -
  dungeon[row][col]` before this cell's effect, but health must never drop below `1`,
  so `minHealth[row][col] = max(1, need - dungeon[row][col])`.
- **Iteration order.** `minHealth[row][col]` reads `minHealth[row+1][col]` and `minHealth[row][col+1]` — **larger**
  indices → iterate `row` and `col` **decreasing** (bottom-right → top-left). This is
  the Step-4 rule doing its job: larger-index dependency ⇒ reverse sweep.

```kotlin
fun calculateMinimumHP(dungeon: Array<IntArray>): Int {
    val rowCount = dungeon.size; val colCount = dungeon[0].size
    val minHealth = Array(rowCount + 1) { IntArray(colCount + 1) { Int.MAX_VALUE } }
    minHealth[rowCount][colCount - 1] = 1
    minHealth[rowCount - 1][colCount] = 1               // just past the goal
    for (row in rowCount - 1 downTo 0) for (col in colCount - 1 downTo 0) {
        val need = minOf(minHealth[row + 1][col], minHealth[row][col + 1]) - dungeon[row][col]
        minHealth[row][col] = maxOf(1, need)
    }
    return minHealth[0][0]
}
```
**⏱️** `O(mn)`. 💡 The lesson generalises: **when a constraint is "never violate a
running threshold to reach the end", define the state at the end and iterate
backward.**

### Maximal Square (LC 221)

A grid contains zeros and ones. What is the area of the largest square that contains only ones?

### 🧠 Why the min-of-three neighbours works

**The slow way** tries every corner and every size, and checks all the cells inside. **What is repeated?** A 3 × 3 square contains 2 × 2 squares that were checked before.

Which state lets us reuse them? Fix the square's **bottom right corner**: `side[row][col]` is the side of the largest all-1 square that ends there. For a square of side 3 to end at a cell, a square of side 2 must end directly above it, one directly to the left, and one diagonally above-left. Together these three and the cell itself cover the whole 3 × 3 square. If one of the three is smaller, there is a hole. So the smallest of the three decides:

`side = 1 + min(above, left, above-left)`, or 0 if the cell itself is 0.

```kotlin
fun maximalSquare(matrix: Array<CharArray>): Int {
    val rowCount = matrix.size; val colCount = matrix[0].size
    val side = Array(rowCount + 1) { IntArray(colCount + 1) }
    var best = 0
    for (row in 1..rowCount) for (col in 1..colCount)
        if (matrix[row - 1][col - 1] == '1') {
            side[row][col] = 1 + minOf(side[row - 1][col], side[row][col - 1], side[row - 1][col - 1])
            best = maxOf(best, side[row][col])
        }
    return best * best
}
```
**⏱️** `O(mn)` time, `O(n)` space if rolled.

**Dry run** on the grid below. `side` is padded with a zero row and column, so
`side[row][col]` corresponds to `matrix[row-1][col-1]`. Fill order is **left to right, top to
bottom**; every cell reads the three neighbours already written (`↑`, `←`, `↖`).

| matrix | col=1 | col=2 | col=3 |
|---|---|---|---|
| **row=1** | 1 | 0 | 1 |
| **row=2** | 1 | 1 | 1 |
| **row=3** | 1 | 1 | 1 |

| `side[row][col]` | col=1 | col=2 | col=3 |
|---|---|---|---|
| **row=1** | 1 | 0 | 1 |
| **row=2** | 1 | 1 | 1 |
| **row=3** | 1 | **2** | **2** |

The only cells that reach `2` are in the last row, because the `0` at `(1,2)`
caps `side[2][2]` at `1`, and `side[3][2] = 1 + min(side[2][2]=1, side[3][1]=1,
side[2][1]=1) = 2` only once all three of its neighbours have reached `1`. Answer
`best = 2` → area `4` ✓.

**Variant:** *Maximal Rectangle
(LC 85)* is harder — reduce each row to a histogram and run "largest rectangle in
histogram" (a monotonic-stack problem, see
[9 · Stacks](09-stacks-and-queues.md#-the-monotonic-stack--the-centrepiece)).

### Cherry Pickup (LC 741 / 1463) — two agents share a state

*Second reading.* Two robots start in the two top corners of a field and walk down one row at a time, straight or diagonally. Each picks the cherries in its cells; if both stand on the same cell, they are counted once. How many can they pick together? (LC 1463)

### 🧠 Why you walk both robots simultaneously, not one then the other

Send the first robot along its best route and then the second along the best of what is left, and the result can be poor: the first may take cherries that it did not need and that were the second's only chance. The two must be planned together. Move them **at the same time, row by row**. Then they are always in the same row, so the state needs one row and two columns, and "the same cell" is simply `colA == colB`. Each robot has 3 moves, so there are 9 combinations.

- **State.** `dp[row][colA][colB]` = the most cherries the two can still pick from row `row`
  downwards, when robot 1 stands at `(row, colA)` and robot 2 at `(row, colB)`. Fill from the last row up; the answer is `dp[0][0][columns - 1]`.
- **Recurrence.** `grid[row][colA] (+ grid[row][colB] if colA≠colB)` plus the best of the 9
  next-row column pairs.
- **Complexity.** `rows · columns²` states with 9 moves each: `O(rows · columns²)` time, and `O(columns²)` space if you keep one row. For a square grid that is `O(n³)`.
- **LC 741 vs LC 1463.** In *Cherry Pickup (LC 741)*, you reverse the return trip so two walkers move **right or down** from `(0, 0)` to `(n - 1, n - 1)` simultaneously, sharing step count `t = r1 + c1 = r2 + c2` with state `(t, r1, r2)` and **2 × 2 = 4** transition pairs `(down/right) × (down/right)` — whereas *Cherry Pickup II (LC 1463)* above shares the same row `row` and has `3 × 3 = 9` moves.

This "run two/more pointers in lock-step and let the state hold all their positions"
is useful in other problems too.

### 2-D grid recap

| Problem | `dp[row][col]` means | Transition | Sweep |
|---|---|---|---|
| Unique Paths 62 | #paths to `(row, col)` | `dp[row-1][col]+dp[row][col-1]` | forward |
| Min Path Sum 64 | min cost to `(row, col)` | `grid + min(up,left)` | forward |
| Triangle 120 | min sum from `(row, col)` down | `tri + min(below, below+1)` | backward |
| Dungeon Game 174 | min HP entering `(row, col)` | `max(1, min(down,right)-cell)` | **backward** |
| Maximal Square 221 | square side ending at `(row, col)` | `1+min(3 neighbours)` | forward |
| Cherry Pickup 1463 | best with 2 agents on row `row` | best of 9 moves | backward |

> 📖 **Go deeper:** [DP ladder (USACO Guide)](https://usaco.guide/gold/intro-dp) ·
> [26 · Templates — grid traversal](26-templates.md#grid-traversal)

> 🏭 **Where this is actually used.** Seam carving — the content-aware image resize
in photo editors — finds its lowest-energy seam with exactly this per-cell
recurrence, and tile-based games score grid paths the same way.

## Family 4 · Two-sequence / string DP

Two texts are compared: how much do they share, or how many changes lead from one to the other? You walk through both, and at any moment you are at some place in the first and some place in the second. So the state is two numbers.

One convention prevents most off-by-one errors in this family. **The two numbers are lengths, not positions.** `table[a][b]` is about the first `a` letters of one text and the first `b` letters of the other. Row 0 and column 0 are for the empty text, and "the current letter" is `first[a - 1]`.

### Longest Common Subsequence (LC 1143) — the archetype

A subsequence keeps the order of the letters but may skip some. `abcde` and `ace` share `ace`. How long is the longest one that two texts share?

**The slow way:** list all subsequences of the first text, 2ⁿ of them, and look for each in the second.

**Look at the last letters** of the two texts.

- *They are equal*, as in `abcde` and `ace`. Then match them, and continue with `abcd` and `ac`. Could it be better not to match them? No. Take any best solution that does not pair the two last letters with each other. Exchange its last pair for them, or add them if neither is used. It stays valid and is no shorter.
- *They differ*, as in `abcd` and `ac`. Then they cannot both be the end of the common subsequence, so at least one of them is unused. Try without the first, try without the second, and take the better.

**What is repeated?** The texts only get shorter at the end, so every question is about a beginning of the first text and a beginning of the second. There are `(n + 1)(m + 1)` such pairs. If one of the two is empty, the answer is 0.

```text
both end in the same letter:   lcs[a][b] = 1 + lcs[a-1][b-1]
otherwise:                     lcs[a][b] = max(lcs[a-1][b], lcs[a][b-1])
```

A cell reads above, left, and diagonally above-left, so fill row by row.

```kotlin
fun longestCommonSubsequence(first: String, second: String): Int {
    val firstLen = first.length; val secondLen = second.length
    // Indices are PREFIX LENGTHS: lcsLength[prefixA][prefixB] covers first[0..prefixA-1].
    val lcsLength = Array(firstLen + 1) { IntArray(secondLen + 1) }
    for (prefixA in 1..firstLen) for (prefixB in 1..secondLen)
        lcsLength[prefixA][prefixB] =
            if (first[prefixA - 1] == second[prefixB - 1]) 1 + lcsLength[prefixA - 1][prefixB - 1]
            else maxOf(lcsLength[prefixA - 1][prefixB], lcsLength[prefixA][prefixB - 1])
    return lcsLength[firstLen][secondLen]
}
```
**⏱️** `O(nm)` time, `O(nm)` space (`O(min(n,m))` if rolled, but then you lose
reconstruction).

### 🤔 LCS full table dry run — `A="abcde"`, `B="ace"`

Rows are beginnings of `abcde`, columns are beginnings of `ace`, and ∅ is the empty text. `↖` marks a match.

|       | ∅ | a | c | e |
|-------|---|---|---|---|
| **∅** | 0 | 0 | 0 | 0 |
| **a** | 0 | **1↖** | 1 | 1 |
| **b** | 0 | 1 | 1 | 1 |
| **c** | 0 | 1 | **2↖** | 2 |
| **d** | 0 | 1 | 2 | 2 |
| **e** | 0 | 1 | 2 | **3↖** |

Three cells in detail:

- *Row c, column a* (`abc` against `a`): `c` and `a` differ. Above is 1, left is 0. So 1: the `a` is still matched.
- *Row c, column c* (`abc` against `ac`): equal. Diagonally above-left is the cell for `ab` against `a`, which is 1. So 1 + 1 = 2.
- *Row d, column e* (`abcd` against `ace`): differ. Above is 2, left is 2. So 2.

The answer is in the last cell: 3, the subsequence `ace`.

### Reconstructing the LCS (not just its length)

The table contains the solution, not only its length. Start in the last cell and ask how its value came about. If the two letters are equal, the pair was matched: write the letter down and go diagonally. If not, go to the larger of the two neighbours. In the table above: `e` matches, go to (d, c); go up to (c, c); `c` matches, go to (b, a); go up to (a, a); `a` matches. Read backwards: `ace`.

```kotlin
fun lcsString(first: String, second: String): String {
    val firstLen = first.length; val secondLen = second.length
    val lcsLength = Array(firstLen + 1) { IntArray(secondLen + 1) }
    for (prefixA in 1..firstLen) for (prefixB in 1..secondLen)
        lcsLength[prefixA][prefixB] =
            if (first[prefixA - 1] == second[prefixB - 1]) 1 + lcsLength[prefixA - 1][prefixB - 1]
            else maxOf(lcsLength[prefixA - 1][prefixB], lcsLength[prefixA][prefixB - 1])
    val builder = StringBuilder()
    var prefixA = firstLen; var prefixB = secondLen
    while (prefixA > 0 && prefixB > 0) {
        when {
            first[prefixA - 1] == second[prefixB - 1] -> {
                builder.append(first[prefixA - 1]); prefixA--; prefixB--
            }                                                                        // ↖ match
            lcsLength[prefixA - 1][prefixB] >= lcsLength[prefixA][prefixB - 1] -> prefixA-- // ↑
            else -> prefixB--                                                        // ←
        }
    }
    return builder.reverse().toString()
}
```
💡 **This simple backward walk needs the full table**, because each step compares
neighbouring cells from earlier rows. That is the usual interview trade-off, not a
universal lower bound: **Hirschberg's algorithm** (Dan Hirschberg, 1975)
reconstructs an LCS in
`O(nm)` time and `O(min(n,m))` space by divide-and-conquer, and recomputing missing
rows can trade extra time for less stored history. **Variant:** *Longest Common
**Substring*** (contiguous) uses
`dp[i][j] = if match 1+dp[i-1][j-1] else 0` (reset on mismatch), answer = table max;
on arrays that is *Maximum Length of Repeated Subarray (LC 718)*. **Variant:**
*Shortest Common Supersequence (LC 1092)* = `n + m − LCS` in length; reconstruct by
weaving in the non-LCS chars. **Variant:** *Delete Operation for Two Strings
(LC 583)* = `n + m − 2·LCS` deletions.

### Edit Distance (LC 72) — three operations, three transitions

How many single-letter changes turn one word into another, if you may insert, delete or replace a letter? From `horse` to `ros`, three: replace `h` by `r`, delete the second `r`, delete `e`. The number is also called the *Levenshtein distance*. A full trace is in [worked problem 5](#-worked-5-edit-distance-lc-72).

### 🧠 Why exactly three transitions

Look at the last characters. If `first[prefixA-1] == second[prefixB-1]`, they already agree → free,
`minCost[prefixA][prefixB] = minCost[prefixA-1][prefixB-1]`. Otherwise you must spend one operation, and there are
exactly three ways to make progress:

```mermaid
flowchart TD
    cell["minCost(prefixA, prefixB)  (align prefixes)"]
    cell -->|"replace"| replaceCost["1 + minCost(prefixA-1, prefixB-1)"]
    cell -->|"delete"| deleteCost["1 + minCost(prefixA-1, prefixB)"]
    cell -->|"insert"| insertCost["1 + minCost(prefixA, prefixB-1)"]
```

- **Replace** consumes both current chars → `1 + minCost[prefixA-1][prefixB-1]`.
- **Delete** `first[prefixA-1]` consumes `first` only → `1 + minCost[prefixA-1][prefixB]`.
- **Insert** `second[prefixB-1]` consumes `second` only → `1 + minCost[prefixA][prefixB-1]`.

Take the min. Base cases: turning a length-`prefixA` string into empty costs `prefixA` deletes
(`minCost[prefixA][0] = prefixA`); from empty costs `prefixB` inserts (`minCost[0][prefixB] = prefixB`).

```kotlin
fun minDistance(first: String, second: String): Int {
    val firstLen = first.length; val secondLen = second.length
    val minCost = Array(firstLen + 1) { IntArray(secondLen + 1) }
    for (prefixA in 0..firstLen) minCost[prefixA][0] = prefixA
    for (prefixB in 0..secondLen) minCost[0][prefixB] = prefixB
    for (prefixA in 1..firstLen) for (prefixB in 1..secondLen)
        minCost[prefixA][prefixB] =
            if (first[prefixA - 1] == second[prefixB - 1]) minCost[prefixA - 1][prefixB - 1]
            else 1 + minOf(minCost[prefixA - 1][prefixB - 1], minCost[prefixA - 1][prefixB], minCost[prefixA][prefixB - 1])
    return minCost[firstLen][secondLen]
}
```
**⏱️** `O(nm)` time, `O(m)` space if rolled. **Variant:** *Distinct Subsequences
(LC 115)* counts how many times `B` appears as a subsequence of `A`:
`dp[i][j] = dp[i-1][j] + (if match) dp[i-1][j-1]` — "skip `A[i-1]`, plus if it
matches, use it". **Variant:** *Interleaving String (LC 97)* asks if `C` is an
interleaving of `A` and `B`: `dp[i][j]` = can `A[0..i-1]` + `B[0..j-1]` interleave
to `C[0..i+j-1]`; step from the char that matches `C[i+j-1]`.

### Regular Expression Matching (LC 10) — the `*` cases, slowly

*Second reading.* A small pattern language: `.` stands for any single letter, and `x*` stands for any number of `x`, including none. Does the pattern match the whole text? `a*b` matches `b`, `ab` and `aaab`; `.*` matches everything. The difficulty is that `x*` can swallow any number of letters, so trying each number separately is slow.

**State.** `matches[textEnd][patternEnd]` = *does pattern prefix `pattern[0..patternEnd-1]` match text prefix
`text[0..textEnd-1]`?* (boolean). Base `matches[0][0] = true`.

**The transitions, case by case:**

1. **`pattern[patternEnd-1]` is a normal char or `.`** — it must consume one text char, and that
   char must match: `matches[textEnd][patternEnd] = matches[textEnd-1][patternEnd-1] AND ( pattern[patternEnd-1]=='.' OR pattern[patternEnd-1]==text[textEnd-1] )`.
2. **`pattern[patternEnd-1] == '*'`** — the `*` and its preceding element `pattern[patternEnd-2]` form one unit
   `x*`, with **two sub-cases**:
   - **Use `x*` as ZERO copies** — skip the whole `x*` in the pattern:
     `matches[textEnd][patternEnd] = matches[textEnd][patternEnd-2]`. *(This alone handles `"a*"` matching `""`.)*
   - **Use `x*` as ONE MORE copy** — only if `x` matches the current text char
     `text[textEnd-1]` (i.e. `pattern[patternEnd-2]=='.'` or `pattern[patternEnd-2]==text[textEnd-1]`): then consume that text char
     and *stay* on the same `*` for possibly more: `matches[textEnd][patternEnd] = matches[textEnd][patternEnd] OR
     matches[textEnd-1][patternEnd]`.

<a id="-why-one-more-copy-stays-on-dpi-1j-same-j"></a>
### 🧠 Why "one more copy" stays on `matches[textEnd - 1][patternEnd]` (`dp[i-1][j]`, same `j`)

The subtle line is `matches[textEnd - 1][patternEnd]` (`dp[i-1][j]`), **not** `matches[textEnd - 1][patternEnd - 2]`. Because `x*` can match
*many* characters, after consuming `text[textEnd-1]` we must allow it to consume **still
more** — so we remain at pattern position `patternEnd` (the `*`), only shrinking the text by
one. That is how one `x*` swallows a run like `"aaaa"`. The zero-copy branch
(`matches[textEnd][patternEnd-2]`) is the *exit*: it lets us finally move past `x*` in the pattern.

```kotlin
fun isMatch(text: String, pattern: String): Boolean {
    val textLen = text.length; val patternLen = pattern.length
    val matches = Array(textLen + 1) { BooleanArray(patternLen + 1) }
    matches[0][0] = true
    // empty text vs patterns like a*, a*b*, a*b*c* (each * erases its pair).
    // patternEnd starts at 2 because a '*' always has a preceding element.
    for (patternEnd in 2..patternLen)
        if (pattern[patternEnd - 1] == '*') matches[0][patternEnd] = matches[0][patternEnd - 2]
    for (textEnd in 1..textLen) for (patternEnd in 1..patternLen) {
        if (patternEnd >= 2 && pattern[patternEnd - 1] == '*') {
            matches[textEnd][patternEnd] = matches[textEnd][patternEnd - 2] // zero copies
            if (pattern[patternEnd - 2] == '.' || pattern[patternEnd - 2] == text[textEnd - 1])
                matches[textEnd][patternEnd] =
                    matches[textEnd][patternEnd] || matches[textEnd - 1][patternEnd]
        } else if (pattern[patternEnd - 1] == '.' || pattern[patternEnd - 1] == text[textEnd - 1]) {
            matches[textEnd][patternEnd] = matches[textEnd - 1][patternEnd - 1]
        }
    }
    return matches[textLen][patternLen]
}
```
**⏱️** `O(nm)`. 🐛 Do **not** forget the `matches[0][patternEnd]` warm-up loop — patterns like
`"a*b*"` must match the empty string. **Variant:** *Wildcard Matching (LC 44)* has
`*` mean "any sequence" (independent of a preceding char), so its `*` transition is
`dp[i][j] = dp[i][j-1] (star = empty) OR dp[i-1][j] (star eats one more char)` — no
pairing, which makes it a touch simpler and also greedy-solvable.

### Two-sequence recap

| Problem | `dp[i][j]` means | Match rule | Mismatch rule |
|---|---|---|---|
| LCS 1143 | LCS of prefixes | `1+dp[i-1][j-1]` | `max(up, left)` |
| Longest Common Substring / 718 | common suffix ending here | `1+dp[i-1][j-1]` | `0` |
| Edit Distance 72 | min edits | `dp[i-1][j-1]` | `1+min(3)` |
| Distinct Subseq 115 | #times B in A | `dp[i-1][j]+dp[i-1][j-1]` | `dp[i-1][j]` |
| Interleaving 97 | interleave to C? | step from matching side | — |
| Regex Match 10 | full match? | see cases | `*` two branches |
| Wildcard 44 | full match? | `dp[i-1][j-1]` | `*`: `dp[i][j-1] \|\| dp[i-1][j]` |

> 📖 **Go deeper:** [26 · Templates — LCS](26-templates.md#longest-common-subsequence) ·
> [26 · Templates — edit distance](26-templates.md#edit-distance) ·
> [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp)

> 🏭 **Where this is actually used.** Edit distance underlies spell-checker suggestion
ranking and DNA sequence alignment in bioinformatics. Textual diffing solves the same
problem, but Git's algorithms (Myers, patience, histogram, minimal) search an edit graph
rather than filling this table.

## Family 5 · Palindrome DP

*Second reading.* A palindrome reads the same forwards and backwards, like `level`. Whether a piece of a text is one depends on its two ends and on what is between them, so the state is a **range** with a left and a right end, and its answer comes from the smaller range inside.

### Longest Palindromic Substring (LC 5) — DP vs expand-around-centre

Find the longest unbroken piece of a text that is a palindrome. In `babad` it is `bab` or `aba`. **The slow way** takes each of the about n²/2 pieces and compares its letters from the outside in: O(n³). **What is repeated?** To check `abcba` you check `bcb` inside it, which is a piece of its own and is checked again.

**DP view.** (1) `isPalindrome[left][right]` = *is `text[left..right]` a palindrome?* (2) `text[left..right]` is a
palindrome iff the ends match **and** the inside is a palindrome:
`isPalindrome[left][right] = (text[left]==text[right]) AND (right-left < 2 OR isPalindrome[left+1][right-1])`. (3) length-1 ranges are
palindromes. (4) `isPalindrome[left][right]` reads `isPalindrome[left+1][right-1]` → **`left` decreasing, `right`
increasing** (or iterate by increasing length). (5) track the longest true range.

```kotlin
fun longestPalindrome(text: String): String {
    val length = text.length
    if (length < 2) return text
    val isPalindrome = Array(length) { BooleanArray(length) }
    var start = 0; var maxLen = 1
    for (left in length - 1 downTo 0) {         // left decreasing
        isPalindrome[left][left] = true
        for (right in left + 1 until length) {  // right increasing
            if (text[left] == text[right] && (right - left < 2 || isPalindrome[left + 1][right - 1])) {
                isPalindrome[left][right] = true
                if (right - left + 1 > maxLen) { start = left; maxLen = right - left + 1 }
            }
        }
    }
    return text.substring(start, start + maxLen)
}
```
**⏱️** `O(n²)` time, `O(n²)` space.

**Dry run** on `text = "babad"` (`0:b 1:a 2:b 3:a 4:d`). Only `left ≤ right` is used, so the
table is upper-triangular. Rows are filled **bottom to top**, and within a row
`right` runs **left to right**; every `isPalindrome[left][right]` reads
`isPalindrome[left+1][right-1]`, one row *below*
and one column *left*, which is therefore already written.

| `isPalindrome[left][right]` | right=0 | right=1 | right=2 | right=3 | right=4 |
|---|---|---|---|---|---|
| **left=0** (5th filled) | T | F | **T** | F | F |
| **left=1** (4th filled) | — | T | F | **T** | F |
| **left=2** (3rd filled) | — | — | T | F | F |
| **left=3** (2nd filled) | — | — | — | T | F |
| **left=4** (1st filled) | — | — | — | — | T |

`isPalindrome[1][3]` is the interesting cell: `text[1] == text[3] == 'a'` and the inside
`isPalindrome[2][2]` is already `T`, so the range `"aba"` is a palindrome and `maxLen`
becomes `3`. Answer `"aba"` ✓ (`"bab"` from `isPalindrome[0][2]` is equally long but found
later, so it does not replace it).

### 🧠 Expand-around-centre — same idea, less memory

A palindrome is defined by its **centre**, and there are `2n-1` centres (`n` single
chars + `n-1` gaps between chars). From each centre, expand outward while the two
sides match. This computes the same information without a table:

```kotlin
fun longestPalindrome(text: String): String {
    if (text.length < 2) return text
    var bestLeft = 0; var bestRight = 0
    fun expand(centreLeft: Int, centreRight: Int) {
        var left = centreLeft; var right = centreRight
        while (left >= 0 && right < text.length && text[left] == text[right]) { left--; right++ }
        // the loop overshoots by one on each side, hence -2 and the +1/-1 below
        if (right - left - 2 > bestRight - bestLeft) { bestLeft = left + 1; bestRight = right - 1 }
    }
    for (centre in text.indices) { expand(centre, centre); expand(centre, centre + 1) }
    return text.substring(bestLeft, bestRight + 1)
}
```
**⏱️** `O(n²)` time but **`O(1)` space** — usually the preferred interview answer
because it is shorter and space-cheap. 💡 A `O(n)` algorithm exists —
**Manacher's** (Glenn Manacher, 1975) — but it is rarely expected; *know its
name* and that it transforms the string with separators to unify odd/even
centres, and reuses mirror information.
Mentioning it and then coding expand-around-centre is the ideal interview move.

### Longest Palindromic Subsequence (LC 516) — LCS with the reverse

Now letters may be skipped: how long is the longest palindrome you can get by crossing out letters? In `bbbab` it is `bbbb`, 4.

### 🧠 Why its length equals `LCS(s, reverse(s))`

A palindromic subsequence reads the same backwards, so it is also a subsequence of the reversed text. So the longest common subsequence of the two is at least as long.

Why is it never longer? Take a common subsequence with `L` letters. In the text itself you find its letters from left to right, at places `i₁ < i₂ < …`. In the reversed text you also find them from left to right, which means in the original from *right to left*, at places `j₁ > j₂ > …`. The two walks start at opposite sides and must cross. Let `L` be even and look at letter number `L/2`:

- If the two walks have not met there (`i < j`), the first half of the letters stands on the left, and the same half, mirrored, on the right. Together they are a palindrome with `L` letters.
- If they have met or crossed (`i ≥ j`), take the second half instead. Its letters stand mirrored on the left of the meeting point and in order on the right: again `L` letters.

For an odd `L`, look at the middle letter and include it in the half you use; if both walks stand on the same place, it is the centre. So every common subsequence gives a palindrome that is at least as long, and the *lengths* are equal. But not every common subsequence of a text and its reverse is a palindrome, so if you need the palindrome itself, use the range recurrence:
`dp[i][j] = if s[i]==s[j] then 2 + dp[i+1][j-1] else max(dp[i+1][j], dp[i][j-1])`.

```kotlin
// Self-contained range DP — and the one to reach for when you must rebuild the
// palindrome itself. The Family 4 reduction
// `longestCommonSubsequence(s, s.reversed())` returns the same number.
fun longestPalindromeSubseq(text: String): Int {
    val length = text.length
    if (length == 0) return 0
    val longest = Array(length) { IntArray(length) }
    for (left in length - 1 downTo 0) {
        longest[left][left] = 1
        for (right in left + 1 until length) {
            longest[left][right] =
                if (text[left] == text[right])
                    2 + (if (left + 1 <= right - 1) longest[left + 1][right - 1] else 0)
                else maxOf(longest[left + 1][right], longest[left][right - 1])
        }
    }
    return longest[0][length - 1]
}
```
**⏱️** `O(n²)`. This "compare a structure with its own reverse/mirror" reduction is
worth internalising.

### Palindrome Partitioning I / II (LC 131, 132)

- **I (131)** — return **all** ways to cut `s` into palindromic pieces. This is
  **backtracking**, not DP (you enumerate solutions), but a palindrome-precompute
  table `isPalindrome[left][right]` (the Family-5 DP above) makes the "is this piece a palindrome?"
  check `O(1)` and prunes hard. See
  [15 · Backtracking](15-recursion-and-backtracking.md).
- **II (132)** — **minimum** cuts so every piece is a palindrome. This *is* DP.

**Recipe (132).** (1) `cut[end]` = min cuts for the prefix `text[0..end-1]`. (2)
`cut[end] = min over start of ( cut[start] + 1 )` for every `start` where `text[start..end-1]` is a
palindrome. (3) `cut[0] = -1`, which makes a whole-string palindrome come out as `0` cuts.
(4) increasing. (5) `cut[length]`. Precompute palindrome-ness with the range DP.

```kotlin
fun minCut(text: String): Int {
    val length = text.length
    val isPalindrome = Array(length) { BooleanArray(length) }
    for (left in length - 1 downTo 0) for (right in left until length)
        if (text[left] == text[right] && (right - left < 2 || isPalindrome[left + 1][right - 1]))
            isPalindrome[left][right] = true
    val cut = IntArray(length + 1)
    for (end in 0..length) cut[end] = end - 1         // cut[0] = -1 makes the math work
    for (end in 1..length) for (start in 0 until end)
        if (isPalindrome[start][end - 1]) cut[end] = minOf(cut[end], cut[start] + 1)
    return cut[length]
}
```
**⏱️** `O(n²)`. 💡 The `cut[0] = -1` seed makes "the whole prefix is a palindrome"
yield `0` cuts automatically (`cut[start] + 1` with `start = 0` and `cut[0] = -1`).

### Palindrome recap

| Problem | State | Transition | Space |
|---|---|---|---|
| Longest Palindromic Substring 5 | `dp[i][j]` palindrome? | ends match ∧ inside palindrome | `O(n²)` / `O(1)` expand |
| Longest Palindromic Subseq 516 | `LCS(s, reverse)` | `2+dp[i+1][j-1]` or max | `O(n²)` |
| Palindrome Partitioning II 132 | `cut[i]` min cuts | `min(cut[j]+1)` over palindromic tails | `O(n²)` |

> 📖 **Go deeper:** [04 · Arrays & Strings — expand around centre](04-arrays-and-strings.md#expand-around-centre-for-palindromic-substrings) ·
> [26 · Templates — Manacher](26-templates.md#manacher-longest-palindromic-substring)

> 🏭 **Where this is actually used.** The palindrome itself is mostly an interview
device, but the machinery is not: molecular biology searches DNA for palindromic
reverse-complement sequences, which mark the sites where restriction enzymes cut.

## Family 6 · Interval / MCM-style DP

*Second reading.* Some problems ask in which *order* to do things that stand in a row, when each step joins or splits neighbours. The oldest example gave the family its name, **matrix chain multiplication (MCM)**.

A matrix is a table of numbers. All you need to know here is the price: multiplying a `10 × 100` matrix by a `100 × 5` one takes 10 · 100 · 5 = 5,000 multiplications and gives a `10 × 5` matrix. For three matrices A (10 × 100), B (100 × 5) and C (5 × 50), the result is the same in either order, but the price is not:

- first A·B (5,000), then the result by C (10 · 5 · 50 = 2,500): **7,500**;
- first B·C (100 · 5 · 50 = 25,000), then A by the result (10 · 100 · 50 = 50,000): **75,000**.

**The slow way** tries every order. Their number grows like 4ⁿ. **What is repeated?** The best way to multiply matrices 3 to 6 is needed again and again, whatever happens to the others.

**Look at the last multiplication.** It joins a left part and a right part, and each part was computed earlier, independently of the other. So try every place for the last join. The state is a range, `best[left][right]`, and each range needs only *shorter* ranges. That decides the order: first all ranges of length 1, then length 2, and so on.

```mermaid
flowchart TD
    rangeCell["best(left, right)  (range left..right)"] -->|"pick split"| leftPart["best(left, split)"]
    rangeCell --> rightPart["best(split+1, right)"]
    leftPart --> shorter["both are SHORTER ranges → fill by length"]
    rightPart --> shorter
```

**The universal interval-DP skeleton:**

```kotlin
// Skeleton: best[left][right] = the best answer for the closed range [left..right].
// Supply your own cost(left, split, right); size must be at least 1.
fun intervalDp(size: Int, cost: (Int, Int, Int) -> Int): Int {
    val best = Array(size) { IntArray(size) }
    for (span in 2..size)                   // ⬅ increasing length is the whole trick
        for (left in 0..size - span) {
            val right = left + span - 1
            best[left][right] = Int.MAX_VALUE // "no split tried yet"
            for (split in left until right)
                best[left][right] = minOf(
                    best[left][right],
                    best[left][split] + best[split + 1][right] + cost(left, split, right)
                )
        }
    return best[0][size - 1]
}
```

### Matrix Chain Multiplication (classic)

The sizes are given in one list `p`: matrix `i` is `p[i-1] × p[i]`. For the example, `p = [10, 100, 5, 50]`. (Here the matrices are numbered from 1. The skeleton above counts from 0, so there the cost is `p[left] * p[split + 1] * p[right + 1]`, and with it `intervalDp(3, …)` returns 7,500 ✓. For large sizes use `Long`.)

**Recipe.** (1) `dp[i][j]` = min cost to multiply matrices `i..j`. (2) Pick the
**last** multiplication `k`: cost of left block `dp[i][k]` + right block
`dp[k+1][j]` + `p[i-1]·p[k]·p[j]` (multiplying the two resulting matrices). (3)
`dp[i][i] = 0` (a single matrix). (4) increasing length. (5) `dp[1][n]`.
**⏱️** states `O(n²)` × split `O(n)` = **`O(n³)`**.

### Burst Balloons (LC 312) — think about which balloon bursts LAST

Balloons with numbers hang in a row. When you burst one, you win its number times the numbers of its two *current* neighbours, and then those two become neighbours of each other. At the ends, a missing neighbour counts as 1. In which order do you win most? For `[3,1,5]` the best is 35: burst the 1 (3 · 1 · 5 = 15), then the 3 (1 · 3 · 5 = 15), then the 5 (5).

**The slow way** tries all `n!` orders. For a DP, we need smaller problems that do not disturb each other, and here that is the whole difficulty.

### 🧠 Why "first to burst" fails and "last to burst" works — the whole trick

**The natural idea:** choose which balloon to burst *first*. Then its left and right neighbours come together, and from now on what happens on the left changes the winnings on the right. The two sides are not separate problems, and no recurrence comes out.

**Turn it round:** choose which balloon is burst *last*. While all the others are being burst, this one is still hanging, like a wall between the left group and the right group. So the two groups never touch, and they are separate problems. And when the last balloon bursts, everything between the two outer walls is gone, so its neighbours are exactly those walls, whatever the order was before.

So let a state be the stretch between two walls that are still standing:

- **State.** `best[left][right]` = max coins from bursting all balloons **strictly between**
  `left` and `right` (open interval), with `left` and `right` still intact as walls. Pad the
  array with `1` at both ends.
- **Recurrence.**
  `best[left][right] = max over left<last<right of ( best[left][last] + nums[left]·nums[last]·nums[right] + best[last][right] )`.
- **Base.** `best[left][left+1] = 0` (no balloons between adjacent walls).
- **Order.** by increasing range length. **Answer** `best[0][balloonCount+1]`.

```kotlin
fun maxCoins(input: IntArray): Int {
    val balloonCount = input.size
    val nums = IntArray(balloonCount + 2)
    nums[0] = 1; nums[balloonCount + 1] = 1
    for (index in 0 until balloonCount) nums[index + 1] = input[index]
    val best = Array(balloonCount + 2) { IntArray(balloonCount + 2) }
    for (span in 2..balloonCount + 1)                 // gap between the two walls
        for (left in 0..balloonCount + 1 - span) {
            val right = left + span
            for (last in left + 1 until right)        // last balloon to burst
                best[left][right] = maxOf(
                    best[left][right],
                    best[left][last] + nums[left] * nums[last] * nums[right] + best[last][right]
                )
        }
    return best[0][balloonCount + 1]
}
```
**⏱️** `O(n³)` time, `O(n²)` space.

**Dry run** on `input = [3,1,5]`, padded to `nums = [1,3,1,5,1]`. Cells are filled
in order of **increasing gap `span = right - left`**, because
`best[left][right]` reads `best[left][last]` and `best[last][right]` — both strictly narrower gaps. (Going down with `left` and up with `right` would also work.)

| fill order | gap | cell | best split `last` (last to burst) | value |
|---|---|---|---|---|
| 1 | 2 | `best[0][2]` | `last=1`: `0 + 1·3·1 + 0` | 3 |
| 2 | 2 | `best[1][3]` | `last=2`: `0 + 3·1·5 + 0` | 15 |
| 3 | 2 | `best[2][4]` | `last=3`: `0 + 1·5·1 + 0` | 5 |
| 4 | 3 | `best[0][3]` | `last=1`: `best[0][1]=0 + 1·3·5 + best[1][3]=15` | 30 |
| 5 | 3 | `best[1][4]` | `last=3`: `best[1][3]=15 + 3·5·1 + best[3][4]=0` | 30 |
| 6 | 4 | `best[0][4]` | `last=3`: `best[0][3]=30 + 1·5·1 + best[3][4]=0` | **35** |

In the last row, choosing `last=3` (balloon `5`) as the **last**
burst means the `3` and the `1` are cleared first — worth `best[0][3] = 30` — and
`5` then sits between the two padded `1` walls, worth `1·5·1 = 5`. Answer `35` ✓
(burst `1`, then `3`, then `5`). Alternative splits lose: `last=1` gives `33` and
`last=2` gives only `9`.

💡 The "reverse the timeline / think about the
last event" reframing recurs across hard DP (also *Remove Boxes*, *Strange
Printer*). When the first move tangles the two sides, try the **last move**.

### More interval DPs

- **Minimum Cost to Cut a Stick (LC 1547).** Add the two stick ends `0` and `L` to
  the cut positions and sort. `dp[i][j]` = min cost to make all cuts strictly
  between positions `i` and `j`; cutting at `k` first costs `(pos[j]-pos[i])` plus
  the two sub-ranges. Same open-interval shape as Burst Balloons. `O(m³)` in the
  number of cuts.
- **Strange Printer (LC 664).** `dp[i][j]` = min prints for `s[i..j]` (`dp[i][i] = 1`). Either
  `s[i]` gets its own print (`1 + dp[i+1][j]`), or the print that lays down
  `s[i]` also lays down some later `s[k]==s[i]`, so `s[i]` rides along for free:
  `dp[i][j] = min(1 + dp[i+1][j], min over i<k≤j with s[k]==s[i] of dp[i+1][k-1] + dp[k][j])`,
  treating an empty range (`i + 1 > k - 1`, e.g. via a guard or `(n+1)`-sized table) as `0`. `O(n³)`.
- **Remove Boxes (LC 546)** *(mention)* — needs a **third** state dimension `k` =
  "number of extra boxes equal to the right boundary colour `boxes[j]` already
  attached immediately to the right of `j`", giving
  `dp[i][j][k]`. A notorious `O(n⁴)` hard; recognise that the extra dimension
  carries context the 2-D range cannot.
- **Stone Game (LC 877) / Predict the Winner (LC 486).** Two players alternately
  take stones from the ends; `dp[i][j]` = the best *score difference* (current
  player minus opponent) achievable on `[i..j]`, with base case `dp[i][i] = a[i]`:
  `dp[i][j] = max(a[i] - dp[i+1][j], a[j] - dp[i][j-1])`. The "difference" trick
  turns a two-player game into one clean range DP; player 1 wins iff `dp[0][n-1] > 0`
  (`>= 0` in LC 486, where a tie counts as a win for player 1).

### Interval DP recap

| Problem | `dp[i][j]` means | Split choice | Time |
|---|---|---|---|
| Matrix Chain | min multiplies for `i..j` | last multiplication `k` | `O(n³)` |
| Burst Balloons 312 | coins inside open `(i,j)` | **last** balloon `k` | `O(n³)` |
| Cut a Stick 1547 | min cost between cuts `i..j` | first cut `k` | `O(m³)` |
| Strange Printer 664 | min prints `i..j` | merge equal `s[k]==s[i]` | `O(n³)` |
| Stone Game 877 | best score diff on `i..j` | take left or right end | `O(n²)` |

> 📖 **Go deeper:** [26 · Templates — interval DP](26-templates.md#interval-dp) ·
> [27 · Cheatsheet — constraints to complexity](27-cheatsheet.md#3-constraints-to-complexity)

> 🏭 **Where this is actually used.** Database query optimisers choose a join order
with a dynamic program of the same flavour — joining a chain of tables costs
different amounts depending on the order — and numerical libraries use the same
"best parenthesisation" reasoning to pick a contraction order for chained tensor
operations.

## Family 7 · Bitmask DP

*Read this after [chapter 18](18-bit-manipulation.md#bitmask-as-a-set), or accept the five lines in the table below for now.*

A courier must visit every city once and come home. When she stands in city 5 with some cities behind her, what must her note say, so that somebody else could finish the trip? *Where she is now*, and *which* cities have been visited. The order in which she visited them no longer matters. So the state contains a **set**.

Storing a set as a key is awkward and slow. For up to about 20 items there is a neat way: a whole number, written in binary, is a row of switches. Switch `i` is 1 if item `i` is in the set. The set {0, 2} is `101` in binary, which is the number 5. So every set is a number from 0 to 2ⁿ − 1, and can be an array index. Such a number is called a **bitmask**, or mask.

| Trick | Kotlin | Meaning |
|---|---|---|
| is item `i` in the set? | `(mask shr i) and 1 == 1` | membership test |
| add item `i` | `mask or (1 shl i)` | set the bit |
| full set of `n` items | `(1 shl n) - 1` | all bits `1` |
| iterate all subsets | `for (mask in 0 until (1 shl n))` | `2ⁿ` masks |
| popcount (set size) | `Integer.bitCount(mask)` | how many used |

### Travelling Salesman (bitmask, Held–Karp)

**The slow way** tries every order: for 15 cities, counting the start, about 87 billion. **What is repeated?** The trips 0→1→2→3 and 0→2→1→3 have visited the same cities and stand in the same one. For the rest of the journey only the cheaper of the two matters. That leaves 2ⁿ sets times `n` cities: about half a million places in the table for 15 cities. (Michael Held and Richard Karp published this method in 1962.)

**Recipe.** (1) `minCost[mask][atCity]` = min cost of a path that starts at `0`, visits
**exactly** the cities in `mask`, and **ends at city `atCity`** (`atCity ∈ mask`). (2) to be
at `atCity` we came from some `previous ∈ mask\{atCity}`:
`minCost[mask][atCity] = min over previous of ( minCost[mask without atCity][previous] + dist[previous][atCity] )`. (3)
`minCost[1][0] = 0` (mask `{0}`, at city `0`). (4) masks **increasing** (a superset has more bits → larger
integer, so ascending mask order respects "subset computed first"). (5)
`min over endCity of ( minCost[FULL][endCity] + dist[endCity][0] )`.

```kotlin
fun tsp(dist: Array<LongArray>): Long {
    val cityCount = dist.size
    require(cityCount in 1..20) { "Held-Karp needs a small non-empty city set" }

    val INF = Long.MAX_VALUE / 4
    require(dist.all { row ->
        row.size == cityCount && row.all { edge -> edge >= 0L && edge <= INF }
    })
    if (cityCount == 1) return 0L

    val FULL = (1 shl cityCount) - 1
    val minCost = Array(1 shl cityCount) { LongArray(cityCount) { INF } }
    minCost[1][0] = 0L                                   // mask {0}, at city 0

    for (mask in 1..FULL) for (atCity in 0 until cityCount) {
        val current = minCost[mask][atCity]
        if (current == INF) continue                      // never add to unreachable
        if ((mask shr atCity) and 1 == 0) continue        // atCity must be in mask

        for (nextCity in 0 until cityCount) if ((mask shr nextCity) and 1 == 0) {
            val edge = dist[atCity][nextCity]
            if (edge == INF) continue                     // missing edge
            if (current > INF - edge) continue            // avoid overflowing/saturating
            val nextMask = mask or (1 shl nextCity)
            minCost[nextMask][nextCity] = minOf(minCost[nextMask][nextCity], current + edge)
        }
    }

    var answer = INF
    for (endCity in 0 until cityCount) {
        val path = minCost[FULL][endCity]
        val back = dist[endCity][0]
        if (path != INF && back != INF && path <= INF - back)
            answer = minOf(answer, path + back)
    }
    return answer
}
```

The contract uses non-negative distances below `INF`, with the value `INF`
reserved to mean a missing edge. If the function returns `INF`, no representable
tour was found.
Skipping unreachable and unsafe additions is essential: `INF + edge` must never
be allowed to wrap into an apparently cheap path.
**⏱️** states `2ⁿ·n`, work `O(n)` → **`O(2ⁿ·n²)`** time, `O(2ⁿ·n)` space. This is
*exponential but tractable* to `n ≈ 18` — far better than `O(n!)` brute force. Real
LeetCode instances: *Shortest Path Visiting All Nodes (LC 847)* (BFS over
`(node, mask)` states), *Find the Shortest Superstring (LC 943)*, *Campus Bikes II*.

### Partition to K Equal Sum Subsets (LC 698)

Can the numbers (all positive, at most about 16 of them) be divided into `k` groups with equal sums?

Each group must have the sum `target = total / k`. Fill the groups one after another, and never begin a new one before the current one is full. What must the note say? *Which numbers are used*, and *how full the current group is*. The second follows from the first: all finished groups have the sum `target`, so the current one holds (sum of used numbers) mod `target`. So the mask alone is enough. `reachable[mask]` says whether these numbers can be placed in this way, and `remainder[mask]` stores the filling of the current group.

```kotlin
fun canPartitionKSubsets(nums: IntArray, groupCount: Int): Boolean {
    val total = nums.sum()
    if (total % groupCount != 0) return false
    val target = total / groupCount
    if (nums.any { value -> value > target }) return false
    val itemCount = nums.size
    val FULL = (1 shl itemCount) - 1
    val reachable = arrayOfNulls<Boolean>(1 shl itemCount)
    val remainder = IntArray(1 shl itemCount)            // running group remainder
    reachable[0] = true
    for (mask in 0..FULL) {
        if (reachable[mask] != true) continue
        for (item in 0 until itemCount) if ((mask shr item) and 1 == 0) {
            if (remainder[mask] + nums[item] <= target) {
                val nextMask = mask or (1 shl item)
                if (reachable[nextMask] != true) {
                    reachable[nextMask] = true
                    remainder[nextMask] = (remainder[mask] + nums[item]) % target
                }
            }
        }
    }
    return reachable[FULL] == true
}
```
**⏱️** `O(2ⁿ·n)`. 💡 The `remainder` array captures "how full the current bucket is"
*without* a separate dimension — a neat encoding. (Backtracking with pruning also
solves 698 and is often faster in practice for small `groupCount`.)

### Submask enumeration — the `O(3ⁿ)` trick

Sometimes a transition must consider **every subset of the current mask** (e.g.
"partition this set into two groups", "assign this exact set to one worker"). Enumerate
all submasks of `mask` like this:

```kotlin
// Every submask of `mask`, largest first, INCLUDING the empty submask 0.
fun forEachSubmask(mask: Int, use: (submask: Int, complement: Int) -> Unit) {
    var submask = mask
    while (true) {
        use(submask, mask xor submask)    // `submask` and the rest of `mask`
        if (submask == 0) break           // 0 is a real submask: use it, then stop
        submask = (submask - 1) and mask  // magic: jumps to the next lower submask
    }
}

// Non-empty submasks only — the variant most transitions want.
fun forEachNonEmptySubmask(mask: Int, use: (Int) -> Unit) {
    var submask = mask
    while (submask != 0) {                // `!= 0`, never `> 0` — see the warning below
        use(submask)
        submask = (submask - 1) and mask
    }
}
```

<a id="-write-sub--0-never-sub--0"></a>
### ⚠ Write `submask != 0`, never `submask > 0`

Two separate bugs hide in `while (submask > 0)`. An `Int` mask with signed bit 31 set is
**negative**, so `submask > 0` fails immediately and the loop body never runs at
all, whereas `submask != 0` is safe across the full 32-bit range.

Both loops also *stop before* visiting the empty submask `0` inside the `while (submask != 0)` body — if your transition needs the
"assign nothing to this group" case, either handle `0` after the loop or use the `while (true)` form in `forEachSubmask` above, which visits `0` and only then breaks.

### 🧠 Why `(submask - 1) and mask` walks the submasks, and why the total is `O(3ⁿ)`

`submask - 1` borrows through the low zero bits of `submask`, turning the lowest set bit off
and all bits below it on. **AND-ing with `mask`** immediately discards any of those
newly-on bits that are **not** part of `mask`, landing exactly on the next-smaller
subset of `mask`. Repeating enumerates every submask, in strictly decreasing order
(compare the masks as **unsigned** if bit 31 is in play), down to `0`.

**Total cost across all masks:** a bit is either *not in `mask`*, *in `mask` and in
`submask`*, or *in `mask` but not in `submask`* — **three** independent possibilities per
bit → `3ⁿ` `(mask, submask)` pairs overall. So "for every mask, enumerate its
submasks" is `O(3ⁿ)`, **not** `O(4ⁿ)`. This bound is a classic interview flex —
state it with the "3 choices per bit" argument.

### Bitmask DP recap

| Problem | State | Note |
|---|---|---|
| TSP / Held–Karp | `dp[mask][end]` | `O(2ⁿ·n²)`, `n ≤ 18` |
| Shortest Path Visiting All Nodes 847 | BFS on `(node, mask)` | unit edges → BFS |
| Partition to K Equal Subsets 698 | `dp[mask]` + running remainder | `O(2ⁿ·n)` |
| Assignment / submask splits | submask enumeration | `O(3ⁿ)` total |

> 📖 **Go deeper:** [VisuAlgo · Bitmask](https://visualgo.net/en/bitmask) ·
> [18 · Bit Manipulation — bitmask as a set](18-bit-manipulation.md#bitmask-as-a-set) ·
> [26 · Templates — bitmask DP](26-templates.md#bitmask-dp)

> 🏭 **Where this is actually used.** Held–Karp solves small travelling-salesman
instances exactly, so routing planners reach for it only on tiny subproblems and use
heuristics at realistic sizes; chess engines store
board occupancy as 64-bit masks, and permission systems pack access flags the same
way.

## Family 8 · Tree DP

*Second reading.* In [chapter 11](11-trees-and-bst.md#in-a-general-binary-tree--the-post-order-return), each node asked its children for an answer and passed one up to its parent. That *is* dynamic programming: the state is a node, and the order is children before parents (post-order). No table is needed, because every node is asked only once. The design question is always the same: **what must a node report, so that its parent never has to look below it?**

Every tree-DP snippet in this family uses the standard node from
[11 · Trees & BST](11-trees-and-bst.md):

```kotlin
class TreeNode(var `val`: Int) {
    var left: TreeNode? = null
    var right: TreeNode? = null
}
```

### The `(take, skip)` pattern — House Robber III (LC 337)

The houses are now the nodes of a tree, and a house and its direct child may not both be robbed.

### 🧠 Why return a pair instead of a single number

If each node returned just "best loot in my subtree", the parent could not tell
whether the child's best *used the child* (which would forbid robbing the parent).
So each node returns **two** numbers — the best loot for its subtree **when this
node is robbed** and **when it is not**:

- `` robThis = node.`val` + lSkip + rSkip `` (rob me → children must be
  skipped).
- `skipThis = max(lRob, lSkip) + max(rRob, rSkip)` (skip me →
  each child independently does its best).

The parent then picks per-branch. This "return `(take, skip)`" tuple is the single
most reusable tree-DP idea.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun rob(root: TreeNode?): Int {
    // returns Pair(robThis, skipThis)
    fun dfs(node: TreeNode?): Pair<Int, Int> {
        if (node == null) return 0 to 0
        val (lRob, lSkip) = dfs(node.left)
        val (rRob, rSkip) = dfs(node.right)
        val robThis = node.`val` + lSkip + rSkip
        val skipThis = maxOf(lRob, lSkip) + maxOf(rRob, rSkip)
        return robThis to skipThis
    }
    val (robRoot, skipRoot) = dfs(root)
    return maxOf(robRoot, skipRoot)
}
```
**⏱️** `O(n)` time (each node once), `O(h)` recursion depth. 💡 `Pair`/`IntArray(2)`
returns keep it clean; for hot paths a small `IntArray` avoids boxing (see
[Kotlin specifics](#-kotlin-specifics-for-dp)).

**Dry run** on `[3,2,3,null,3,null,1]`:

```text
        3            ← root
       / \
      2   3
       \    \
        3    1
```

The "fill order" of a tree DP is the **post-order** itself: a node is computed
only after both children have reported. Each row shows what one node returns.

| order | node | `lSkip`, `rSkip` used | `robThis` | `skipThis` |
|---|---|---|---|---|
| 1 | leaf `3` (under `2`) | 0, 0 | `3 + 0 + 0 = 3` | `0 + 0 = 0` |
| 2 | `2` | 0 (null), 0 (from row 1) | `2 + 0 + 0 = 2` | `0 + max(3,0) = 3` |
| 3 | leaf `1` | 0, 0 | `1 + 0 + 0 = 1` | `0 + 0 = 0` |
| 4 | right `3` | 0 (null), 0 (from row 3) | `3 + 0 + 0 = 3` | `0 + max(1,0) = 1` |
| 5 | root `3` | 3 (row 2), 1 (row 4) | `3 + 3 + 1 = 7` | `max(2,3) + max(3,1) = 6` |

Answer `max(7, 6) = 7` ✓ — rob the root and both grandchildren. Notice row 5 uses
the children's **`skipThis`** values, never their `robThis`: that is the adjacency
rule, enforced by which half of the tuple the parent reads.

### Diameter of Binary Tree (LC 543) as DP

How many edges has the longest path between any two nodes of a tree?

**The DP.** Each node returns its **height** (longest downward chain). The best path
*through* a node is `leftHeight + rightHeight`; the global answer is the max of that
over all nodes — computed as a side effect during the height post-order. This is
"return one value (height), update a global with a combined value" — a common
tree-DP variant.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun diameterOfBinaryTree(root: TreeNode?): Int {
    var best = 0
    fun height(node: TreeNode?): Int {
        if (node == null) return 0
        val leftHeight = height(node.left)
        val rightHeight = height(node.right)
        best = maxOf(best, leftHeight + rightHeight)   // path through this node (edges)
        return 1 + maxOf(leftHeight, rightHeight)      // height reported upward
    }
    height(root)
    return best
}
```
**⏱️** `O(n)`. **Variant:** *Binary Tree Maximum Path Sum (LC 124)* is the same
shape with values: return the best *downward* sum (clamped at `0` to drop negative
branches), update a global with `node + leftGain + rightGain`.

### Binary Tree Cameras (LC 968) — states as an enum

A camera on a node sees that node, its parent and its children. How few cameras are needed to see everything?

**The DP.** Each node returns one of **three states**: `0` = not covered, `1` =
covered but has no camera, `2` = has a camera. A parent decides based on children:
if any child is *uncovered* it **must** place a camera; if any child *has a camera*
it is covered for free. So a camera is placed only when a child needs it, and then on the parent. That is a greedy choice, and it is safe. When a child reports "not covered", everything below that child is already covered. A camera on the child itself would add only the child and this parent; a camera on the parent covers both of these and more. Only the root has no parent, so if it is left uncovered, it gets a camera of its own.

```kotlin
class TreeNode(var `val`: Int, var left: TreeNode? = null, var right: TreeNode? = null)

fun minCameraCover(root: TreeNode?): Int {
    var cameras = 0
    // 0 = uncovered, 1 = covered (no camera), 2 = has camera
    fun dfs(node: TreeNode?): Int {
        if (node == null) return 1                // null is "covered", needs nothing
        val left = dfs(node.left); val right = dfs(node.right)
        if (left == 0 || right == 0) { cameras++; return 2 }  // a child is uncovered → cover now
        return if (left == 2 || right == 2) 1 else 0          // saw a camera → covered, else not
    }
    if (dfs(root) == 0) cameras++                 // root ended uncovered
    return cameras
}
```
**⏱️** `O(n)`. 💡 Tree DPs frequently reduce to **"what does each node report to its
parent"**; enumerating the small set of reportable states is the design step.

### Tree DP recap

| Problem | Each node returns | Combine at parent |
|---|---|---|
| House Robber III 337 | `(robThis, skipThis)` | pick per branch |
| Diameter 543 | height | update global with `l+r` |
| Max Path Sum 124 | best downward sum (≥0) | update global with `node+l+r` |
| Binary Tree Cameras 968 | state ∈ {uncovered, covered, camera} | place camera if child uncovered |

> 📖 **Go deeper:** [11 · Trees — the post-order return](11-trees-and-bst.md#in-a-general-binary-tree--the-post-order-return) ·
> [26 · Templates — trees](26-templates.md#7-trees)

> 🏭 **Where this is actually used.** `du` computes directory sizes with exactly
this post-order roll-up, compilers cost expression trees bottom-up, and UI
frameworks lay out nested components by combining each child's measurement at its
parent.

## Family 9 · Digit DP

*Third reading; asked occasionally.* How many numbers from 0 to 247,815 have no two equal digits next to each other? You could test them all. For an upper limit of 10¹⁸ you cannot.

Build the number digit by digit from the left, and ask what the note must say after a few digits. For this rule, the **last digit**, because the next must differ from it. And one more thing, which has to do with the limit:

- If you have written `23`, the number is already below 247,815. The remaining digits are **free**, 0 to 9.
- If you have written `24`, you are still level with the limit. The next digit may be at most 7. The prefix is called **tight**.

As soon as one digit is smaller than the limit's digit, everything after it is free, and stays free. Those free situations repeat all the time: "four digits to go, last digit 3, free" has the same answer after `13` as after `23`. That is what we store. (The answer to the opening question is 150,117; the function below returns it, and a plain loop over all the numbers agrees.)

### The `(position, lastDigit, tight, started)` template

- **`position`** — index of the digit we are choosing (0 = most significant).
- **`tight`** — are we still equal to `limit`'s prefix? If `tight`, the current digit
  may not exceed `digits[position]` (going higher would exceed `limit`); if not tight, digits
  `0..9` are all free.
- **`started`** — have we placed a non-zero digit yet? Handles **leading zeros**,
  which matter when the property counts digits (e.g. "no two equal adjacent
  digits").
- **`lastDigit`** — the problem-specific carry: last digit, running remainder mod `m`,
  a bitmask of used digits, a count so far, etc.

Answer = count of full assignments of length = `digits.size` satisfying the property.
For the example below, **zero is included**: the all-leading-zero assignment is
the number `0`, counted exactly once. Memoise on `(position, lastDigit)` only for the
`!tight && started` branch. You may cache `tight` and `started` if both are part
of the key, but it adds little because there are very few tight states; the compact
memo below deliberately stores only reusable free-prefix states.

```kotlin
// Count integers in [0, limit] whose usual decimal representation has no equal
// adjacent digits. Zero is valid and is counted once.
fun countNoAdjacentEqual(limit: Long): Long {
    if (limit < 0L) return 0L                   // makes f(R) - f(L-1) safe for L = 0
    val digits = limit.toString().map { ch -> ch - '0' }
    val digitCount = digits.size
    // memo[position][lastDigit+1] for the free (!tight, started) region; -1 = unset
    val memo = Array(digitCount) { LongArray(11) { -1L } }
    fun dfs(position: Int, lastDigit: Int, tight: Boolean, started: Boolean): Long {
        if (position == digitCount) return 1L   // all-leading-zero path represents 0
        if (!tight && started && memo[position][lastDigit + 1] != -1L)
            return memo[position][lastDigit + 1]
        val highDigit = if (tight) digits[position] else 9
        var count = 0L
        for (digit in 0..highDigit) {
            if (started && digit == lastDigit) continue        // property: no repeat
            val nowStarted = started || digit != 0
            count += dfs(position + 1,
                         if (nowStarted) digit else -1,
                         tight && digit == digits[position],
                         nowStarted)
        }
        if (!tight && started) memo[position][lastDigit + 1] = count
        return count
    }
    return dfs(0, -1, true, false)
}
```

`Long` is required here for both the bound and the count. An `Int` version is
fine only for an explicitly `Int`-sized teaching input; it cannot represent the
advertised `N` near `10^18` or an answer of similar size.

#### Beginner contract and range semantics

| Question | Answer for this template |
|---|---|
| **What is counted?** | Integers in the inclusive range `[0, limit]` whose normal decimal form has no equal neighbouring digits. Leading padding zeros are not digits of the number. |
| **What does `started` mean?** | `false` means every chosen digit so far is padding. Choosing another `0` keeps it false; choosing `1..9` starts the number. |
| **What does `tight` mean?** | The chosen prefix still equals `limit`'s prefix, so the next digit is capped by `digits[position]`. Choosing a smaller digit makes all later positions free. |
| **Why is zero special?** | The path that chooses padding zero at every position represents the single integer `0`; therefore the base returns `1`, not `0`. |
| **How is `[L,R]` handled?** | `count(R) - count(L-1)`. The `limit < 0` guard makes `L=0` work: `count(-1)=0`. |
| **Pitfall** | If a problem excludes zero, change only the terminal rule to `if (started) 1 else 0` and document the contract as `[1, limit]`. |

**Trace for `limit = 20`.** The valid answer is **20**: every number in `[0,20]`
except `11`. The first chosen digit explains both flags:

| position / choice | flags after the choice | remaining choices | numbers represented | count |
|---|---|---|---|---:|
| `position` 0 chooses `0` | `tight=false` (`0 < 2`), `started=false` | `position` 1 may be `0..9` | all-zero path is `0`; non-zero last digit gives `1..9` | 10 |
| `position` 0 chooses `1` | `tight=false` (`1 < 2`), `started=true`, `lastDigit=1` | `position` 1 may be `0..9` except `1` | `10,12,13,...,19` | 9 |
| `position` 0 chooses `2` | `tight=true` (`2 == 2`), `started=true`, `lastDigit=2` | bound forces `position` 1 to `0` | `20` | 1 |
| **total** |  |  | every value in `[0,20]` except `11` | **20** |

Notice why leading zeros need `started`: the padded digits `00`, `01`, ..., `09`
must represent `0..9`, not invalid two-digit numbers with repeated or meaningful
leading zeros.

**⏱️** States are `O(len · propertyStates)` and each tries at most 10 digits; this
example has at most `len · 10` free started states, so time is
`O(len · 10 · 10)` and space is `O(len · 10)` plus recursion depth `O(len)`.
🐛 The classic bugs are: omitting the `limit < 0` range guard; letting leading zeros
change the property; mixing `[0, limit]` code with a `[1, limit]` description; or caching a
state without including every flag that affects its future. **Alternative:** for
small `limit`, brute-force enumeration is simpler and useful as a test oracle.
**Real problems:** *Numbers At Most N Given Digit Set (LC 902)*,
*Non-negative Integers without Consecutive Ones (LC 600)*, *Count of Integers
(LC 2719)*, *Numbers With Repeated Digits (LC 1012)*. For a range `[L, R]`, compute
`f(R) - f(L-1)`. The sample accepts and returns `Long`, so bounds near `10¹⁸`
and similarly sized counts remain representable. If a bound can exceed `Long`, accept
the decimal digits as a `String`; if the answer itself can exceed `Long`, return it
modulo the value requested by the problem or use an arbitrary-precision type.

> 📖 **Go deeper:** [26 · Templates — digit DP](26-templates.md#digit-dp) ·
> [19 · Math — working with digits directly](19-math-and-number-theory.md#working-with-digits-directly-no-strings)

> 🏭 **Where this is actually used.** This is the tool for counting over ranges far
too large to enumerate — how many identifiers in a huge numeric key space satisfy
a rule — and it is a competitive-programming staple.

## Family 10 · DP on state machines — the stock family

*Second reading.* You know the price of a share for each day, and may buy and sell, owning at most one share at a time. How much can you earn? There are six well-known versions: one purchase only, any number, at most two, at most `k`, with a fee, with a waiting day after each sale. Learned separately they are six tricks. They are really one problem with small changes.

**What must the note say** at the end of a day, so that somebody else can go on? Not when you bought, nor at what price, because that money is already gone. Only two things: how much money you have, and **whether you own a share**. So each day has two states, and for each we keep the most money possible.

### The universal stock state machine

A drawing of states and the moves between them is called a *state machine*. Here it is; call the two states `hold` (you own a share) and `cash` (you do not):

```mermaid
stateDiagram-v2
    [*] --> cash
    cash --> cash: rest (do nothing)
    cash --> hold: BUY (pay price, uses one transaction)
    hold --> hold: rest (keep holding)
    hold --> cash: SELL (gain price)
```

- **State.** `cash[day]` = max profit on day `day` **not** holding; `hold[day]` = max
  profit on day `day` **holding** a share.
- **Transitions.**
  `cash[day] = max( cash[day-1], hold[day-1] + prices[day] )` (rest, or sell today)
  `hold[day] = max( hold[day-1], cash[day-1] - prices[day] )` (rest, or buy today)
- **Base.** `cash[-1] = 0`, `hold[-1] = -∞` (can't hold before day 0).
- **Answer.** `cash[prices.lastIndex]` (end in cash — never advantageous to end holding).

#### Base machine, day by day

Use **old** `cash` and `hold` to compute both new states. For unlimited
transactions and `prices = [3,1,4]`:

| day | price | previous `cash`, `hold` | new `cash = max(rest, sell)` | new `hold = max(rest, buy)` |
|---:|---:|---:|---:|---:|
| before day 0 | — | `0`, `-∞` | — | — |
| 0 | 3 | `0`, `-∞` | `max(0,-∞+3)=0` | `max(-∞,0-3)=-3` |
| 1 | 1 | `0`, `-3` | `max(0,-3+1)=0` | `max(-3,0-1)=-1` |
| 2 | 4 | `0`, `-1` | `max(0,-1+4)=3` | `max(-1,0-4)=-1` |

Read the rows as a story: before day 0 no trade has happened; on day 0 you either
rest or buy at 3; on day 1 the cheaper price replaces the expensive buy; on day 2
you sell the share bought at 1.

The answer is `cash = 3`. The invariant is: after processing each day, `cash` and
`hold` are the best profits among **all** legal histories ending in those states.
We keep a negative `hold` because it includes the money paid for the share.

That is **Stock II (unlimited transactions, LC 122)** verbatim. Every other variant
is this machine with a tweak:

| Variant | Change to the machine | Extra state |
|---|---|---|
| **I — one transaction (121)** | buying resets from `0`, not `cash[day-1]`: `hold = max(hold, -price)` | none (k=1) |
| **II — unlimited (122)** | the base machine above | none |
| **III — at most 2 (123)** | add a transaction-count dimension `k ∈ {0,1,2}` | `k` |
| **IV — at most k (188)** | general `k`; if `k ≥ n/2` it degenerates to unlimited | `k` |
| **with cooldown (309)** | after selling you must rest one day → buy reads `cash[day-2]` | a `prevCash` |
| **with fee (714)** | subtract `fee` on each sell (or buy) | none |

#### How the transition changes by variant

Start from the unlimited base:
`newCash = max(oldCash, oldHold + p)` and
`newHold = max(oldHold, oldCash - p)`.

| Rule | Changed transition | Why that enforces the rule | Example → result, cost | Main pitfall |
|---|---|---|---|---|
| **fee** | `newCash = max(oldCash, oldHold + p - fee)` | every completed buy/sell pair pays exactly one fee | `[1,3,2,8,4,9]`, fee `2` → `8`; `O(n)` / `O(1)` | subtracting the fee on both buy and sell |
| **cooldown** | `hold = max(hold, prevCash - price)` | a buy today cannot use profit from a sale yesterday | `[1,2,3,0,2]` → `3`; `O(n)` / `O(1)` | reading `cash[day-1]`, which permits sell-then-buy on adjacent days |
| **at most `k`** | `hold[transaction] = max(hold[transaction], cash[transaction-1] - price)`; sell stays within `transaction` | opening the `transaction`-th position consumes one transaction budget | `k=2`, `[3,3,5,0,0,3,1,4]` → `6`; `O(nk)` / `O(k)` | reading `cash[transaction]` instead of `cash[transaction-1]` when buying, which never spends the budget |
| **one transaction** | `newHold = max(oldHold, -p)` | every buy starts from zero profit, so a completed trade cannot fund another buy | `[7,1,5,3,6,4]` → `5`; `O(n)` / `O(1)` | using `oldCash-p`, which silently becomes Stock II |

**Alternative view.** Three explicit states—`hold`, `sold`, `rest`—make cooldown
easier to derive; the two-variable code below is the rolled form. For `k`, a
top-down state `(day, holding, transactionsLeft)` is often safer to derive first,
then convert to arrays once the transaction-count convention is fixed.

### Stock I, II, with fee — `O(1)` space

```kotlin
fun maxProfitI(prices: IntArray): Int {          // at most ONE transaction (121)
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    for (day in 1 until prices.size) {
        val price = prices[day]
        cash = maxOf(cash, hold + price)         // sell
        hold = maxOf(hold, -price)               // buy resets from 0 → single txn
    }
    return cash
}

fun maxProfitII(prices: IntArray): Int {         // UNLIMITED transactions (122)
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    for (day in 1 until prices.size) {
        val price = prices[day]
        val prevCash = cash
        cash = maxOf(cash, hold + price)
        hold = maxOf(hold, prevCash - price)     // buy from accumulated cash
    }
    return cash
}

fun maxProfitWithFee(prices: IntArray, fee: Int): Int {   // (714)
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    for (day in 1 until prices.size) {
        val price = prices[day]
        val prevCash = cash
        cash = maxOf(cash, hold + price - fee)   // pay fee on sell
        hold = maxOf(hold, prevCash - price)
    }
    return cash
}
```

The mathematical base still uses `hold[-1] = -∞`; the rolled code materialises
day 0 directly as `hold = -prices[0]`. This avoids evaluating arithmetic such as
`Int.MIN_VALUE + price - fee`, which can wrap below `Int.MIN_VALUE` when the fee
exceeds the first price.

### Stock with Cooldown (LC 309)

After a **sell**, the next day is a forced rest. So a **buy today** must come from
cash **two days ago** (not yesterday), because yesterday might have been the
mandatory cooldown:

```kotlin
fun maxProfitCooldown(prices: IntArray): Int {
    if (prices.isEmpty()) return 0
    var cash = 0
    var hold = -prices[0]
    var prevCash = 0                                  // after day 0: cash[-1]
    for (day in 1 until prices.size) {
        val price = prices[day]
        val cashBefore = cash
        cash = maxOf(cash, hold + price)         // sell today
        hold = maxOf(hold, prevCash - price)     // buy uses cash from 2 days ago
        prevCash = cashBefore
    }
    return cash
}
```

### Stock III & IV — the `k`-transaction dimension

**Recipe (IV, LC 188).** (1) `hold[transaction]` / `cash[transaction]` = best profit using **at most `transaction`
transactions**, currently holding / not. A transaction is counted on **buy**. (2)
`cash[transaction] = max(cash[transaction], hold[transaction] + price)`; `hold[transaction] = max(hold[transaction], cash[transaction-1] - price)` (the
`transaction-1` is where a new transaction is "spent"). (3) all `cash = 0`, `hold = -∞`. (4)
day outer, `transaction` **descending**, so that when `hold[transaction]` is updated,
`cash[transaction-1]` is still yesterday's value, exactly as the recurrence says.
(In this problem the ascending order happens to give the same answer: it only adds the possibility of
selling and buying again on the same day at the same price, which gains nothing. Do not rely on that
when the rules change, as with a cooldown. A copy of both arrays from the day before makes any order safe.) (5) `cash[maxTransactions]`.

```kotlin
fun maxProfitIV(maxTransactions: Int, prices: IntArray): Int {
    if (prices.isEmpty() || maxTransactions == 0) return 0
    if (maxTransactions >= prices.size / 2) {              // unlimited regime
        var profit = 0                                     // same answer as maxProfitII
        for (day in 1 until prices.size)
            profit += maxOf(0, prices[day] - prices[day - 1])
        return profit
    }
    val cash = IntArray(maxTransactions + 1)
    val hold = IntArray(maxTransactions + 1) { Int.MIN_VALUE }
    for (price in prices)
        for (transaction in maxTransactions downTo 1) {
            cash[transaction] = maxOf(cash[transaction], hold[transaction] + price) // sell
            // cash[transaction-1] is still from yesterday because smaller
            // transaction is not updated yet.
            hold[transaction] = maxOf(hold[transaction], cash[transaction - 1] - price)
        }
    return cash[maxTransactions]
}
```
**⏱️** `O(n·k)` time, `O(k)` space. **Stock III (123)** is just `k = 2`. 💡 The
`k ≥ n/2` short-circuit matters: with that many allowed transactions the cap is
irrelevant (you can't make more than `n/2` profitable trades), so fall back to the
`O(n)` unlimited machine and avoid a huge `k`.

### 🧠 Why "end in cash" and why buy consumes the transaction

- **End in cash.** Holding a share at the end means you spent money you never
  recovered; selling (or never buying) always dominates → the answer is a `cash`
  state.
- **Count the transaction on buy (or sell — pick one).** A round trip is one
  transaction; charging it at the buy step and reading `cash[transaction-1]` cleanly enforces
  "you may open at most `k` positions". Charging on sell also works; just be
  consistent, or you double-count.

### Stock family recap

| Problem | k | Special rule | Space |
|---|---|---|---|
| Stock I 121 | 1 | buy resets from 0 | `O(1)` |
| Stock II 122 | ∞ | base machine | `O(1)` |
| Stock III 123 | 2 | `k`-dimension, k=2 | `O(1)` |
| Stock IV 188 | k | degenerate if `k≥n/2` | `O(k)` |
| Cooldown 309 | ∞ | buy from `cash[day-2]` | `O(1)` |
| Fee 714 | ∞ | subtract fee on sell | `O(1)` |

> 📖 **Go deeper:** [04 · Arrays & Strings — Buy and Sell Stock worked](04-arrays-and-strings.md#-worked-2-best-time-to-buy-and-sell-stock-) ·
> [NeetCode · practice sets](https://neetcode.io/practice)

> 🏭 **Where this is actually used.** Speech recognition and part-of-speech tagging
run the same shape at scale: the Viterbi algorithm carries one best score per hidden
state per time step and picks the best transition into each, exactly like `cash` and
`hold` per day.

## Space optimisation as a technique

When the table works, look at which cells are still read. Everything else can go. Do this last, and only if memory matters: a table of 5,000 × 5,000 `Int`s takes 100 MB, one row takes 20 KB.

### The rolling-array rule

> **If `dp[i]` depends only on rows `i-1` (and maybe `i-2`), you never need rows
> older than that.** Keep a window: one array for "previous row", one for "current"
> (or two/three variables for 1-D).

| Table dependency | Reduce to | Example |
|---|---|---|
| `dp[i]` reads `dp[i-1]`, `dp[i-2]` | **2 variables** | Fibonacci, House Robber |
| previous-row up `dp[i-1][j]` + current-row left `dp[i][j-1]` | one array: `dp[j]` is old/up before writing; `dp[j-1]` is new/left | Unique Paths and similar grids |
| previous-row up + current-row left + previous diagonal | one array + saved `prevDiag` | Edit Distance, LCS |
| previous-row `dp[i-1][c]` and `dp[i-1][c-w]` | one array, capacity **descending** so `dp[c-w]` is still old | 0/1 knapsack |
| current-row `dp[i][c-w]` for a reusable item | one array, capacity **ascending** so `dp[c-w]` is already new | unbounded knapsack |

### The two-variable / saved-corner trick (2-D → 1-D)

When collapsing `dp[i][j]` to a single row and the recurrence needs the **diagonal**
`dp[i-1][j-1]`, that cell gets overwritten before you read it. Save it in a
`prevDiag` variable *before* the write:

```kotlin
// Edit Distance in O(m) space.
// State: mid-sweep, minCost[prefixB] still holds previous row until it is written.
fun minDistance(first: String, second: String): Int {
    val firstLen = first.length; val secondLen = second.length
    val minCost = IntArray(secondLen + 1) { index -> index } // first row = inserts
    for (prefixA in 1..firstLen) {
        var prevDiag = minCost[0]                    // previous row, column 0
        minCost[0] = prefixA                            // deletes to empty second
        for (prefixB in 1..secondLen) {
            val above = minCost[prefixB]                // previous row, about to be overwritten
            minCost[prefixB] =
                if (first[prefixA - 1] == second[prefixB - 1]) prevDiag
                else 1 + minOf(prevDiag, minCost[prefixB], minCost[prefixB - 1])
            prevDiag = above                         // becomes the next diagonal
        }
    }
    return minCost[secondLen]
}
```

### ⚠ When you CANNOT optimise space

**If you use the simple backward walk**, you generally need the whole table (or
parent pointers), because rolling arrays discard earlier decisions. That is the
best default interview answer, but alternatives exist: Hirschberg reconstructs an
LCS with linear space, and recomputation/checkpointing can exchange more time for
less memory. So: **value only → roll aggressively; solution required → keep
history unless you deliberately choose a reconstruction trade-off.**

> 📖 **Go deeper:** [Knapsack rolling array (CP-Algorithms)](https://cp-algorithms.com/dynamic_programming/knapsack.html) ·
> [03 · Complexity — space complexity](03-complexity-analysis.md#7-space-complexity-including-the-part-everyone-forgets)

---

## Reconstructing the actual solution

The table gives you a number: 35, or 3, or 27. Usually you want to know *which* items, letters or days produced it, and interviewers often ask. There are two ways.

### Method A — walk the table backward

Keep the full `dp` table and, starting from the answer cell, **re-derive which
choice was taken** by checking which predecessor the value came from. You saw this
in [LCS reconstruction](#reconstructing-the-lcs-not-just-its-length): at each cell,
match ⇒ diagonal, else move toward the neighbour whose value you used. No extra
storage beyond the table.

### Method B — parent pointers

Store, per state, **which choice produced it** (`from[i]`, `pick[i]`), then follow
the chain from the answer back to the base case.

```kotlin
// 0/1 knapsack: report WHICH items are taken.
// bestValue[item][cap] = best value using the first `item` items with capacity `cap`.
fun knapsackItems(weights: IntArray, values: IntArray, capacity: Int): List<Int> {
    val itemCount = weights.size
    val bestValue = Array(itemCount + 1) { IntArray(capacity + 1) }
    for (item in 1..itemCount) for (cap in 0..capacity) {
        bestValue[item][cap] = bestValue[item - 1][cap]
        if (weights[item - 1] <= cap)
            bestValue[item][cap] = maxOf(
                bestValue[item][cap],
                values[item - 1] + bestValue[item - 1][cap - weights[item - 1]]
            )
    }
    val taken = ArrayList<Int>()
    var cap = capacity
    for (item in itemCount downTo 1) {
        if (bestValue[item][cap] != bestValue[item - 1][cap]) { // value changed ⇒ item-1 was taken
            taken.add(item - 1); cap -= weights[item - 1]
        }
    }
    return taken.reversed()
}
```
💡 The trick: `bestValue[item][cap] != bestValue[item-1][cap]` means item `item-1` **must** have been used to
achieve `bestValue[item][cap]`; subtract its weight and continue. This is why reconstruction
needs the **full 2-D table**, not the rolled 1-D one.

---

## When DP is the wrong tool

Once you know DP, it is tempting to use it everywhere. Use something else when:

| Symptom | Better tool |
|---|---|
| A **local greedy choice is provably optimal** (exchange argument holds) | **Greedy**: Jump Game in `O(n)`, interval scheduling in `O(n log n)` with the sort. See [16 · Greedy](16-greedy.md). |
| The state space is **exponential and irreducible** (e.g. `n > 20` but you need subsets) | Approximation, meet-in-the-middle, branch & bound, or accept NP-hardness |
| It is really a **shortest path**, and states can be revisited | BFS if every step costs the same, Dijkstra for costs that are never negative, Bellman–Ford if some are. Only in a graph without cycles is it plain DP. See [13 · Graphs](13-graphs-fundamentals.md) & [14 · Graphs Advanced](14-graphs-advanced.md). |
| Recursive partitions are independent (merge sort, quickselect) | Memoisation adds nothing; use divide & conquer. Tree/DAG DP can still evaluate each distinct state once even without repeated recursion. |
| A proposed state loses needed history (for example, vertex-only longest simple path) | Enlarge the state if feasible. Exact `(visitedMask, vertex)` DP exists for small graphs but costs `O(2ⁿ·n²)`; no polynomial-size state is known in general. |
| You need **all** solutions, not an optimum/count | Backtracking. See [15 · Backtracking](15-recursion-and-backtracking.md). |

💡 **The greedy-vs-DP decision** is the one most often tested. If you can prove the
greedy choice never needs to be undone (exchange argument / matroid), greedy wins.
If a locally-suboptimal choice can lead to a globally-better outcome, you need DP's
"try all choices" breadth.

> 📖 **Go deeper:** [16 · Greedy — greedy choice vs optimal substructure](16-greedy.md#greedy-choice-property-optimal-substructure-and-greedy-vs-dp) ·
> [Matroid (Wikipedia)](https://en.wikipedia.org/wiki/Matroid)

---

## ⚠ Kotlin specifics for DP

Kotlin details that bite in interviews and on the JVM:

- **Allocate 2-D arrays correctly.** `Array(n) { IntArray(m) }` gives `n` **distinct**
  int rows (zero-filled). ⚠️ Never write `val sharedRow = IntArray(m); Array(n) { sharedRow }`,
  which aliases every row to the same array; always allocate a fresh row inside the lambda with
  `Array(n) { IntArray(m) }` (or `Array(n) { IntArray(m) { -1 } }` for a fill value).
- **Memo sentinels.** `IntArray(n) { -1 }` when the real answer is always `≥ 0`. If
  `0`/`-1` can be legitimate answers, use `Array<Int?>(n) { null }` or a parallel
  `BooleanArray` "computed" flag. Sentinel `Int.MAX_VALUE/2` (not `MAX_VALUE`) as
  "∞" so `∞ + cost` doesn't **overflow**.
- **Sparse states → `HashMap` with an encoded key.** When the state is huge but few
  states are reachable (digit DP, big coordinates), memoise in a
  `HashMap<Long, Int>` with a **packed key**: `val key = i.toLong() * M + j`. Prefer
  `Long` keys over `Pair<Int,Int>` to avoid object allocation and boxing.
- **Avoid boxing in hot loops.** `IntArray`/`LongArray` are primitive-backed;
  `Array<Int>`/`List<Int>` **box** every element. In tight DP always use the
  primitive arrays. Returning `Pair<Int,Int>` boxes twice per call — for very hot
  tree DP, return an `IntArray(2)` or encode two ints into a `Long`.
- **Deep recursion → `StackOverflowError`.** The JVM default thread stack holds
  only **thousands to low tens of thousands** of frames (the limit depends on
  frame size and `-Xss`). Top-down DP on a chain of `n = 10⁵` (e.g. a degenerate
  linked-list-shaped input) will usually crash. Fixes: convert to **bottom-up**, or raise
  the stack by running the work on a `Thread(null, { ... }, "dp", stackSize)` with a
  bigger stack.
- **`ushr` for midpoints**, and Kotlin's bitwise ops are the **named** infix
  functions `and`, `or`, `xor`, `shl`, `shr`, `ushr`, `inv()` — **not** `&`, `|`,
  `>>` (see [18 · Bit Manipulation](18-bit-manipulation.md)). `1 shl n` builds a
  bitmask; mind operator precedence — parenthesise `(1 shl n) - 1`.
- **`Long` for products / counts.** Counting DPs (paths, decodings) can exceed
  `Int`; either take everything **mod `1_000_000_007`** as the problem asks, or use
  `Long`. `MOD` arithmetic: keep values reduced each step.

```kotlin
// Packed-key sparse memo pattern
val memo = HashMap<Long, Int>()
fun key(first: Int, second: Int) = first.toLong() * 100_000L + second // base > max second
fun solve(first: Int, second: Int): Int =
    memo.getOrPut(key(first, second)) { /* compute from smaller states */ 0 }
```

> 📖 **Go deeper:** [Kotlin · Numbers and overflow](https://kotlinlang.org/docs/numbers.html) ·
> [Kotlin stdlib API reference](https://kotlinlang.org/api/latest/jvm/stdlib/)

---

## 📝 A DP debugging checklist

When the result is wrong, go through this list in order. And before you do, write the plain recursion without a memo: it is short, slow and easy to get right, and on small random inputs it shows you at once *which* input fails.

1. **Print the table.** For 1-D/2-D, dump `dp` and eyeball it against a hand-worked
   tiny input. Most bugs are visible instantly.
2. **Check the base cases.** Plug the smallest input into your Step-1 sentence. Is
   `dp[0]` (empty) `0`, `1`, or `true`? Counting DPs almost always seed `dp[0] = 1`
   (one way to do nothing); feasibility seeds `dp[0] = true`.
3. **Check the iteration order** against the recurrence (Step 4). Reads smaller
   indices ⇒ ascending; larger ⇒ descending; both ⇒ by length. A wrong direction
   reads *unfilled* cells (silently zero) → wrong answers.
4. **Off-by-one: lengths vs indices.** Adopt the convention **`dp[i]` = "first `i`
   items/characters"**, so `dp` has size `n+1`, `dp[0]` is the empty case, and the
   current element is `arr[i-1]`. Be consistent; mixing "first `i`" with "ending at
   `i`" is the #1 cause of confusion.
5. **Sentinel sanity.** Is your "not computed" / "∞" value impossible as a real
   answer? Does `∞ + cost` overflow? (Use `Int.MAX_VALUE / 2`.)
6. **Transition completeness.** Did you enumerate **every** choice at a state? A
   missing branch (forgot the "skip" option, forgot the two-digit decode) silently
   undercounts.
7. **Answer cell.** Is the answer `dp[n]`, `max(dp)`, or a reconstruction? "Ending
   at `i`" states aggregate with `max`; "first `i`" states read `dp[n]`.
8. **Overlap actually happening?** If it's slow, confirm the memo key captures the
   *whole* state — a missing dimension means cache hits return stale answers (wrong)
   or never hit (slow).

---

## Check yourself

1. Explain in one sentence why storing the answers makes House Robber fast. Then: why does it *not* make "list all allowed sets of houses" fast?
2. Someone defines `dp[i]` = "the most money from the first `i` houses" and writes `dp[i] = nums[i-1] + dp[i-2]`. What is missing?
3. Fill the table for the fewest coins with coins 1, 3, 4 and all amounts from 0 to 6. Which coin was used last for 6?
4. For the bag with items (weight, value) = (2, 3), (3, 4), (4, 5) and capacity 5, fill the table. What is the best value, and which items give it?
5. In the 1-D version of the 0/1 bag, the inner loop accidentally goes upwards. What does it return for one item (2, 3) and capacity 5?
6. How many ways are there from the top left to the bottom right of a 3 × 3 grid if the middle cell is blocked?
7. You want the longest stretch of days in a list of temperatures on which each day is warmer than the one before. State, transition, base case, answer? How does this differ from the longest increasing *subsequence*?
8. **Harder.** Meetings have a start, an end and a payment. Choose non-overlapping ones with the largest total payment. Greedy fails. Find the state and the transition. How do you get below O(n²)?

<details>
<summary><b>Answers</b></summary>

1. There are only `n` different questions, "the most from house `i` on", and each is answered once. Listing all sets needs one line for each set, and there are exponentially many. A memo saves repeated thinking, not output.
2. The choice to skip house `i`: `dp[i] = max(dp[i-1], nums[i-1] + dp[i-2])`. Without it, the formula says that every second house *must* be robbed.
3. Amounts 0 to 6: 0, 1, 2, 1, 1, 2, 2. For 6: with a last coin of 1 it is 1 + 2 = 3; with 3 it is 1 + 1 = 2; with 4 it is 1 + 2 = 3. So 3 was last, and 3 before it.
4. Rows for spaces 0 to 5. No items: 0 0 0 0 0 0. After (2, 3): 0 0 3 3 3 3. After (3, 4): 0 0 3 4 4 **7**. After (4, 5): 0 0 3 4 5 7. The best is 7, with the first two items: the last row's 7 equals the one above, so item 3 was left.
5. Space 2 becomes 3, space 3 becomes 3, space 4 reads the new value at 2 and becomes 6, and space 5 reads space 3 and becomes 6. The item was packed twice.
6. Two: around the block along the top and right, or along the left and bottom. As a table: 1 1 1 / 1 0 1 / 1 1 2.
7. State: `run[i]` = the length of the longest warming stretch that ends exactly at day `i`. Transition: `run[i-1] + 1` if day `i` is warmer than day `i-1`, otherwise 1. Base: 1 for the first day. Answer: the largest cell. A stretch may not skip days, so only the previous day counts: O(n). For the subsequence, *any* earlier and colder day may come before, so in the simple method each cell looks at all of them.
8. Sort by end. `best[i]` = the largest payment using only the first `i` meetings. The last decision is meeting `i`: leave it, `best[i-1]`; or take it, its payment plus `best[p]`, where `p` is the number of meetings that end no later than it starts. Because the meetings are sorted by end, `p` is found with [binary search](07-binary-search.md#lowerbound--upperbound): O(n log n) altogether. Here it is as code:

```kotlin
// meetings: [start, end, payment]
fun maxPayment(meetings: List<IntArray>): Long {
    val sorted = meetings.sortedBy { it[1] }
    val best = LongArray(sorted.size + 1)              // best[0] = 0: no meetings
    for (i in 1..sorted.size) {
        val (start, _, payment) = sorted[i - 1]
        var low = 0; var high = i - 1                  // how many earlier meetings end by `start`?
        while (low < high) {
            val middle = (low + high) / 2
            if (sorted[middle][1] <= start) low = middle + 1 else high = middle
        }
        best[i] = maxOf(best[i - 1], payment + best[low])
    }
    return best[sorted.size]
}
```
</details>

---

## 📋 Problem set — dynamic programming

Six problems are worked in full, followed by 52 cards from easy to hard. They cover every family except digit DP, whose problems are named at the end of [Family 9](#family-9--digit-dp); ⭐ marks those to do first.

**How to practise.** Before you read a solution, write four lines: the plain recursion in words, what it repeats, the state as one sentence, and the last decision. If you have those, the code is routine. If your sentence for the state is wrong, find two pasts that it cannot tell apart.

### 🧩 Worked: 1. Climbing Stairs (LC 70)

🔗 **[LeetCode 70 · Climbing Stairs](https://leetcode.com/problems/climbing-stairs/)** — *Easy*

**The question.** You climb `n` stairs, one or two at a time. In how many different ways? For `n = 3`: 1+1+1, 1+2, 2+1, so three.

**The slow way.** From each stair, try both moves: `ways(n) = ways(n-1) + ways(n-2)`. For `n = 5`:

```text
ways(5)
├── ways(4)
│   ├── ways(3)
│   │   ├── ways(2)
│   │   └── ways(1)
│   └── ways(2)
└── ways(3)
    ├── ways(2)
    └── ways(1)
```

(Each `ways(2)` still calls `ways(1)` and `ways(0)`, which are left out.) `ways(3)` appears twice and `ways(2)` three times, and it gets worse quickly.

**The five steps.** *State:* `ways[i]` is the number of ways to reach stair `i`. *Recurrence:* the last move came from `i-1` or from `i-2`; no way belongs to both, and there is no third case, so add. *Base:* `ways[0] = 1` (stand still) and `ways[1] = 1`. *Order:* upwards. *Answer:* `ways[n]`.

| Stair | 0 | 1 | 2 | 3 | 4 | 5 |
|---|--:|--:|--:|--:|--:|--:|
| Ways | 1 | 1 | 2 | 3 | 5 | 8 |

Each cell needs only the two before it, so two variables are enough. The code is [in Family 1](#climbing-stairs-lc-70).

- **Complexity:** O(n) time, O(1) space, against about 1.6ⁿ calls for the plain recursion.
- **Why is `ways[0]` 1 and not 0?** Check with stair 2: there are two ways, 1+1 and one double step. The double step comes from stair 0, so `ways[0]` must count as one.
- **Variants:** steps of 1 to `k` (add the last `k` cells); *Min Cost Climbing Stairs* (746); *Fibonacci* (509), the same row with other starting values; *Tribonacci* (1137), which adds the last three. (There is also a closed formula for Fibonacci numbers with √5, but with `Double` it is rounded wrongly from about the 71st on.) For huge `n` there is a method with O(log n) steps, [matrix powers](19-math-and-number-theory.md#matrix-exponentiation--linear-recurrences-in-olog-n).

### 🧩 Worked: 2. Coin Change (LC 322)

🔗 **[LeetCode 322 · Coin Change](https://leetcode.com/problems/coin-change/)** — *Medium*

**The question.** With coins of given positive values, each available without limit, pay an `amount` with as few coins as possible, or return −1. Coins 1, 2, 5 and amount 6 → 2 (5 + 1).

**A tempting rule** is "largest coin first". [Chapter 16](16-greedy.md#counterexample-1--coin-change-with-1-3-4-amount-6) broke it with coins 1, 3, 4 and amount 6. So compare all choices.

**Form A, the recursion.** The last coin was one of the coins. Whichever it was, the rest had to be paid as cheaply as possible:

```kotlin
fun fewestCoinsSlow(coins: IntArray, amount: Int): Int {
    val impossible = amount + 1                     // no payment needs more than `amount` coins
    fun fewest(rest: Int): Int {
        if (rest == 0) return 0                     // nothing to pay
        var best = impossible
        for (coin in coins)
            if (coin <= rest) best = minOf(best, 1 + fewest(rest - coin))
        return best
    }
    val result = fewest(amount)
    return if (result >= impossible) -1 else result
}
```

**What is repeated?** For amount 6: 6 − 5 = 1, and also 6 − 1 − 2 − 2 = 1, and 6 − 2 − 1 − 2 = 1. The amount 1 is asked about for every order of coins that leads to it. But the only thing that varies is the amount, so there are just 7 different questions, 0 to 6.

**Form B, with a memo.** Three lines are new:

```kotlin
fun fewestCoinsMemo(coins: IntArray, amount: Int): Int {
    val impossible = amount + 1
    val memo = IntArray(amount + 1) { -1 }          // new: -1 = not worked out yet
    fun fewest(rest: Int): Int {
        if (rest == 0) return 0
        if (memo[rest] != -1) return memo[rest]     // new
        var best = impossible
        for (coin in coins)
            if (coin <= rest) best = minOf(best, 1 + fewest(rest - coin))
        memo[rest] = best                           // new
        return best
    }
    val result = fewest(amount)
    return if (result >= impossible) -1 else result
}
```

With coins 1 and an amount of 10,000, this recursion would be 10,000 calls deep, which is close to the limit. So here the table is worth having.

**Form C, the table.** A cell reads smaller amounts, so go upwards. The loops may be nested either way. Here the coins are outside, so after each round the row means "the fewest coins, using only the kinds seen so far":

```kotlin
fun coinChange(coins: IntArray, amount: Int): Int {
    val minCoins = IntArray(amount + 1) { amount + 1 } // amount+1 acts as ∞
    minCoins[0] = 0
    for (coin in coins)
        for (sum in coin..amount)
            minCoins[sum] = minOf(minCoins[sum], minCoins[sum - coin] + 1)
    return if (minCoins[amount] > amount) -1 else minCoins[amount]
}
```

**Dry run** with coins 1, 2, 5 and amount 6. Each row shows the array after one more kind of coin is allowed:

| Amount | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| start | 0 | ∞ | ∞ | ∞ | ∞ | ∞ | ∞ |
| coin **1** | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
| coin **2** | 0 | 1 | 1 | 2 | 2 | 3 | 3 |
| coin **5** | 0 | 1 | 1 | 2 | 2 | **1** | **2** |

In the last row, amount 6 compares the old 3 (2+2+2) with one 5 plus the cell for amount 1: 1 + 1 = 2 ✓.

- **Why it is correct:** every best payment has a last coin, and without it, it is a best payment of a smaller amount (otherwise replace that part by a better one). The recursion tries every last coin. In the table, a best payment with the kinds seen so far either contains the newest coin, and then the cell one coin further left, in the same row, is one less; or it does not, and then the old value stands.
- **Form D?** With this loop order, no: each new kind of coin starts again from the left. With the amounts outside, a cell reads back only as far as the largest coin, so that many cells would be enough.
- **Complexity:** O(amount · number of coins) time, O(amount) space.
- **Another view:** amounts are places, and each coin is a step to a smaller amount. The fewest steps is a [breadth-first search](13-graphs-fundamentals.md#breadth-first-search-bfs), at the same cost.
- **Variants:** *Coin Change II* (518) counts the combinations, so the order of the loops matters. *Perfect Squares* (279) uses 1, 4, 9, … as coins. *Combination Sum IV* (377) counts orders.

### 🧩 Worked: 3. Longest Increasing Subsequence (LC 300)

🔗 **[LeetCode 300 · Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/)** — *Medium*

**The question.** Cross out numbers in a list so that the rest, in the same order, is strictly increasing. How long can the rest be? For `[10,9,2,5,3,7,101,18]`: 4, for example 2, 3, 7, 18.

**The slow way** tries every set of numbers: 2ⁿ. As a recursion: go through the list, and for each number leave it, or take it if it is larger than the last one taken. **What is repeated?** The future depends only on *which number was taken last*. Whether we came to 7 by `2, 5` or by `2, 3` makes no difference to what may follow.

**The state.** `longest[i]` is the length of the longest increasing subsequence that *ends at* number `i`. The number before it was any earlier, smaller one; take the best and add 1. The answer is the largest cell, because the best one may end anywhere.

| Number | 10 | 9 | 2 | 5 | 3 | 7 | 101 | 18 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| Can follow | – | – | – | 2 | 2 | 2, 5, 3 | all six | all but 101 |
| `longest` | 1 | 1 | 1 | 2 | 2 | 3 | 4 | 4 |

For 7: the candidates 2, 5 and 3 have lengths 1, 2 and 2, so 7 gets 3 ✓.

**And which numbers?** Remember for each number the one it followed. Then start at the best end and walk back:

```kotlin
fun longestIncreasing(nums: IntArray): List<Int> {
    if (nums.isEmpty()) return emptyList()
    val longest = IntArray(nums.size) { 1 }
    val before = IntArray(nums.size) { -1 }                  // -1 = the chain starts here
    var bestEnd = 0
    for (end in nums.indices) {
        for (start in 0 until end)
            if (nums[start] < nums[end] && longest[start] + 1 > longest[end]) {
                longest[end] = longest[start] + 1
                before[end] = start
            }
        if (longest[end] > longest[bestEnd]) bestEnd = end
    }
    val chain = ArrayList<Int>()
    var index = bestEnd
    while (index != -1) { chain.add(nums[index]); index = before[index] }
    return chain.reversed()
}
```

It returns `[2, 5, 7, 101]`, one of several of length 4.

- **Complexity:** O(n²) time, O(n) space. For `n` up to about 5,000 that is fine. For 100,000, use the O(n log n) method [in Family 1](#longest-increasing-subsequence-lc-300--two-algorithms), whose trace on the same input is [there too](#-lis-on-log-n-dry-run--nums--10-9-2-5-3-7-101-18).
- **Why it is correct:** remove the last number from the longest chain that ends at `i`, and you have a longest chain ending at some earlier, smaller number; if that one were not the longest, a longer one could take its place.
- **Variants:** *Number of LIS* (673) also counts them. *Russian Doll Envelopes* (354) sorts first and then uses this. *Longest String Chain* (1048) and *Maximum Length of Pair Chain* (646) have the same shape with another rule for "may follow".

### 🧩 Worked: 4. Unique Paths II (LC 63)

🔗 **[LeetCode 63 · Unique Paths II](https://leetcode.com/problems/unique-paths-ii/)** — *Medium*

**The question.** A robot goes from the top left to the bottom right of a grid, only right or down. Some cells are blocked (1). How many routes are there?

**The slow way** follows each route and gives up at a blocked cell. The number of routes grows roughly like 2 to the power of rows + columns. **What is repeated?** Every route that enters a cell faces the same remaining grid, so one number for each cell is enough.

**The five steps.** *State:* `ways[row][col]`, the number of routes to that cell. *Recurrence:* from above plus from the left; 0 if the cell is blocked. *Base:* 1 in the start cell, unless it is blocked. *Order:* row by row. *Answer:* the last cell. A single row is enough: before it is overwritten, `ways[col]` is the value from above.

```kotlin
fun uniquePathsWithObstacles(grid: Array<IntArray>): Int {
    val colCount = grid[0].size
    val ways = IntArray(colCount)
    ways[0] = if (grid[0][0] == 1) 0 else 1
    for (row in grid.indices) for (col in 0 until colCount) {
        if (grid[row][col] == 1) ways[col] = 0               // obstacle → unreachable
        else if (col > 0) ways[col] += ways[col - 1]         // ways[col] is "up", ways[col-1] "left"
    }
    return ways[colCount - 1]
}
```

**Dry run** on a 3 × 3 grid whose middle cell is blocked. The row array after each row:

| After row | col 0 | col 1 | col 2 |
|---|---|---|---|
| 0 | 1 | 1 | 1 |
| 1 | 1 | **0** (blocked) | 0 + 1 = 1 |
| 2 | 1 | 0 + 1 = 1 | 1 + 1 = 2 |

Two routes ✓: along the top and right edge, or along the left and bottom edge.

- **A frequent slip:** filling the whole first row with 1. Behind a blocked cell in the first row nothing can be reached. The code avoids the special case: there, `ways[col]` stays 0 until something is added from the left.
- **Why it is correct:** each route into a cell made its last step from above or from the left, never both, so the sum counts each route once. A blocked cell contributes nothing to its neighbours.
- **Complexity:** O(rows · columns) time, O(columns) space.
- **Without blocked cells** there is a formula. Every route consists of `m − 1` steps down and `n − 1` right, in some order, so there are C(m + n − 2, m − 1). For 3 × 3: C(4, 2) = 6 ✓. One blocked cell destroys it, and then DP is the simple way.
- **Variants:** *Unique Paths* (62), *Minimum Path Sum* (64), and *Cherry Pickup* (741) with two walkers.

### 🧩 Worked: 5. Edit Distance (LC 72)

🔗 **[LeetCode 72 · Edit Distance](https://leetcode.com/problems/edit-distance/)** — *Medium*

**The question.** Turn one word into another with as few changes as possible, where a change inserts, deletes or replaces one letter. `horse` → `ros` takes 3.

**The slow way.** Work from the ends of the words. If the last letters are equal, nothing needs to be done with them. Otherwise, one of three changes deals with the last place:

| Change | What is left to solve | In the table |
|---|---|---|
| replace the last letter of the first word by the second's | both without their last letter | diagonal |
| delete the last letter of the first word | first word shorter, second as it was | above |
| insert the second word's last letter at the end | first word as it was, second shorter | left |

Three branches at each step give about 3 to the power of the total length. **What is repeated?** Only the lengths of the two beginnings change, and there are `(n + 1)(m + 1)` pairs.

```kotlin
fun editDistanceMemo(first: String, second: String): Int {
    val memo = Array(first.length + 1) { IntArray(second.length + 1) { -1 } }
    fun distance(a: Int, b: Int): Int {                      // first a letters → first b letters
        if (a == 0) return b                                 // insert the b letters
        if (b == 0) return a                                 // delete the a letters
        if (memo[a][b] != -1) return memo[a][b]
        memo[a][b] =
            if (first[a - 1] == second[b - 1]) distance(a - 1, b - 1)
            else 1 + minOf(distance(a - 1, b - 1), distance(a - 1, b), distance(a, b - 1))
        return memo[a][b]
    }
    return distance(first.length, second.length)
}
```

The table version is [in Family 4](#edit-distance-lc-72--three-operations-three-transitions), and the one with a single row is under [space optimisation](#the-two-variable--saved-corner-trick-2-d--1-d). Here is the table for `horse` (rows) and `ros` (columns):

|       | ∅ | r | o | s |
|-------|---|---|---|---|
| **∅** | 0 | 1 | 2 | 3 |
| **h** | 1 | 1 | 2 | 3 |
| **o** | 2 | 2 | 1 | 2 |
| **r** | 3 | 2 | 2 | 2 |
| **s** | 4 | 3 | 3 | 2 |
| **e** | 5 | 4 | 4 | 3 |

- *Row h, column r* (`h` → `r`): different. Diagonal 0, above 1, left 1. The smallest is 0, plus 1 is **1**: replace.
- *Row o, column o* (`ho` → `ro`): equal, so copy the diagonal, **1**. Replacing the `h` is still all that is needed.
- *Row r, column o* (`hor` → `ro`): different. Diagonal 2, above 1, left 2. So 1 + 1 = **2**: delete the `r`.

The answer is in the last cell, 3. Walking back from there gives the changes: delete `e`, keep `s`, delete `r`, keep `o`, replace `h` by `r`.

- **Why it is correct:** any way of turning one word into the other does *something* with the last place, and the three cases cover everything. The rest must then be done in the cheapest way. When the last letters are equal, leaving them alone is never worse. Suppose a solution pairs one of them with some other letter, or deletes or inserts it. Pair the two equal letters with each other instead: at most one other letter loses its partner and must now be inserted or deleted, which costs 1, and the change that the solution made at the end, which cost at least 1, is no longer needed.
- **Complexity:** O(n · m) time and space; O(m) space with one row, but then the changes themselves can no longer be read off.
- **Variants:** *Distinct Subsequences* (115); *Delete Operation for Two Strings* (583), only deletions, `n + m − 2 · LCS`; *One Edit Distance* (161).
- **Why not a search over whole words?** You could look for the shortest path from `horse` to `ros` with [BFS](13-graphs-fundamentals.md#breadth-first-search-bfs), one change per step. It is correct, but the number of possible words explodes after a few steps. The table needs only pairs of beginnings.

### 🧩 Worked: 6. Maximum Product Subarray (LC 152)

🔗 **[LeetCode 152 · Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/)** — *Medium*

**The question.** Find the unbroken stretch of a list whose *product* is largest. `[2,3,-2,4]` → 6, from 2 · 3.

**The slow way** takes every start and extends it to the right, keeping a running product: O(n²).

**First idea:** copy the solution for the largest sum. Keep the best product that ends at each number, and either extend it or start again. Try it on `[2, -5, -3]`:

| Number | Best ending here |
|---|---:|
| 2 | 2 |
| −5 | max(−5, 2 · −5) = −5 |
| −3 | max(−3, −5 · −3) = 15 |

But 2 · (−5) · (−3) = 30. At −5 we threw away the −10 because it looked bad, and one step later it would have become the best. **The state was too small:** it hid the fact that the *worst* product can turn into the best when the next number is negative.

**The repair:** keep both, the largest and the smallest product ending here. Each new one is the largest or smallest of three candidates: the number alone, the number times the old largest, the number times the old smallest.

```kotlin
fun maxProduct(nums: IntArray): Int {
    var maxEnd = nums[0]; var minEnd = nums[0]; var best = nums[0]
    for (index in 1 until nums.size) {
        val value = nums[index]
        val byMax = value * maxEnd        // extend the best run ending at index-1
        val byMin = value * minEnd        // extend the worst run — a negative flips it
        maxEnd = maxOf(value, byMax, byMin)
        minEnd = minOf(value, byMax, byMin)
        best = maxOf(best, maxEnd)
    }
    return best
}
```

**Dry run** on `[2, -5, -3]`:

| Number | Candidates | Largest | Smallest | Best so far |
|---|---|---:|---:|---:|
| 2 | 2 | 2 | 2 | 2 |
| −5 | −5, −10, −10 | −5 | −10 | 2 |
| −3 | −3, 15, 30 | **30** | −3 | **30** |

And on `[2,3,-2,4]` the largest values are 2, 6, −2, 4, so the best is 6 ✓.

- **Why it is correct:** multiplying by a positive number keeps the order of all products that end at the previous place, and multiplying by a negative one reverses it. In both cases the new extremes come from the old extremes. The ones in between can never win.
- **A frequent slip:** updating the largest and then using the *new* value for the smallest. Compute both products first.
- **Complexity:** O(n) time, O(1) space. A zero needs no special treatment: "the number alone" starts again after it. For long inputs, watch for overflow.
- **Variants:** *Maximum Subarray* (53) needs only one state. *Subarray Product Less Than K* (713) is a sliding window, not DP.

### The drill set — 52 more DP problems

Each card names what the problem asks, the phrase in the prompt that gives the
family away, and — the part that matters — **why** the recurrence is what it is.
`dp[i]` uses the "first `i`" convention throughout, unless the card states "ending at `i`" (as in LIS and Kadane). Read the *Approach* bullet,
close the page, then derive the recurrence yourself before coding.

**Easy / warm-up**

#### [70 · Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) ⭐ — Easy

- **What it asks.** Given `n` stairs climbed one or two at a time, return how many
  distinct move sequences reach the top.
- **Signal.** "How many ways" plus a tiny fixed set of local moves.
- **Approach.** Whatever else happens, the *last* move was a 1-step or a 2-step, so
  every route to step `i` came from step `i-1` or step `i-2`. Those two sets are
  disjoint and together cover everything, so their counts add: `dp[i] = dp[i-1] +
  dp[i-2]`. That is Fibonacci; only the seeds differ. Fully worked above.
- **Complexity.** `O(n)` time, `O(1)` space with two rolling variables.

#### [746 · Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) — Easy

- **What it asks.** Given `cost[i]` for each step, starting from step `0` or step
  `1` and moving one or two steps at a time, return the cheapest way past the top.
- **Signal.** The same 1/2-step move set as Climbing Stairs, but with a **min**
  objective instead of a count.
- **Approach.** Counting becomes minimising, so the `+` in the stairs recurrence
  becomes a `min`. You pay for a step only when you stand on it, so reaching step
  `i` costs `cost[i]` plus the cheaper of the two ways in:
  `dp[i] = cost[i] + min(dp[i-1], dp[i-2])`. The top is *past* the last step and
  can be entered from either of the final two, so the answer is
  `min(dp[n-1], dp[n-2])`, not `dp[n-1]`.
- **Complexity.** `O(n)` time, `O(1)` space.
- **Watch out.** Reading `dp[n-1]` is the standard wrong answer here.

#### [121 · Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) ⭐ — Easy

- **What it asks.** Given daily prices, buy on one day and sell on a strictly later
  day; return the maximum profit, or `0` if no trade is profitable.
- **Signal.** "One transaction" — a single buy paired with a single later sell.
- **Approach.** Fix the *sell* day. Then the best profit is today's price minus the
  cheapest price seen before today, because any earlier buy is strictly worse than
  the cheapest earlier buy. So one pass carries a running `minPrice` and a running
  best spread — no table needed. In the state-machine language of
  [Family 10](#family-10--dp-on-state-machines--the-stock-family) this is
  `hold = max(hold, -price)`: a buy always restarts from zero profit, which is
  exactly what "only one transaction" means.
- **Complexity.** `O(n)` time, `O(1)` space.

#### [53 · Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) ⭐ — Medium

- **What it asks.** Return the largest sum of any contiguous non-empty subarray.
- **Signal.** "Maximum contiguous sum" over a single array.
- **Approach.** The trick is choosing a state that *forces* locality: let `dp[i]`
  be the best sum of a subarray **ending exactly at `i`**. Then there are only two
  candidates — extend the best run ending at `i-1`, or throw it away and start
  fresh at `i` — and extending is worth it precisely when `dp[i-1] > 0`. Hence
  `dp[i] = nums[i] + max(0, dp[i-1])`. Because the winning subarray may end
  anywhere, the answer is `max(dp)`, not `dp[n-1]`.
- **Complexity.** `O(n)` time, `O(1)` space.
- **Watch out.** Seed the running best with `nums[0]`, not `0`, or an all-negative
  array wrongly returns `0`.

#### [509 · Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) — Easy

- **What it asks.** Return `F(n)`, where `F(0)=0`, `F(1)=1` and each later term is
  the sum of the previous two.
- **Signal.** The recurrence is handed to you; the only question is how to evaluate
  it without exponential recomputation.
- **Approach.** Plain recursion recomputes `F(n-2)` on both branches, so the call
  tree is exponential while the number of *distinct* states is only `n`. Since each
  term reads a window of exactly two predecessors, you never need the array at all
  — two variables slid forward once per step suffice. *Tribonacci (1137)* is the
  same shape with a window of three.
- **Complexity.** `O(n)` time, `O(1)` space.

**Medium**

#### [198 · House Robber](https://leetcode.com/problems/house-robber/) ⭐ — Medium

- **What it asks.** Given money in each house along a street, return the most you
  can take without robbing two adjacent houses.
- **Signal.** "No two adjacent" over a fixed linear order.
- **Approach.** At house `i` there are exactly two futures. Skip it and the answer
  is whatever the rest of the street gives; take it and you must jump the
  neighbour, so you add `nums[i]` to the answer two houses along. Nothing else
  about the past can change those futures, which is why one index is a sufficient
  state: `dp[i] = max(dp[i-1], nums[i] + dp[i-2])`. Derived in full as the running
  example of [Top-down vs bottom-up](#top-down-vs-bottom-up-one-problem-four-forms).
- **Complexity.** `O(n)` time, `O(1)` space.

#### [322 · Coin Change](https://leetcode.com/problems/coin-change/) ⭐ — Medium

- **What it asks.** Given coin denominations in unlimited supply and an `amount`,
  return the fewest coins that sum to it, or `-1` if it cannot be made.
- **Signal.** "Fewest / minimum count to reach a target" with reuse allowed.
- **Approach.** Every optimal way to make `a` ends with *some* coin; strip it
  off and what remains is an optimal way to make `a - coin`. Taking the minimum over
  all coins therefore explores every optimum. Fully worked above.
- **Complexity.** `O(amount · coins)` time, `O(amount)` space.

#### [518 · Coin Change II](https://leetcode.com/problems/coin-change-ii/) ⭐ — Medium

- **What it asks.** With the same unlimited coins, return how many distinct
  **combinations** sum to `amount` — `{1,2,2}` and `{2,1,2}` count once.
- **Signal.** "Number of combinations", i.e. order must **not** matter.
- **Approach.** The recurrence `dp[a] += dp[a - coin]` is the easy half; the loop
  nesting is the whole problem. Put the **coin loop outermost** and each coin is
  fully processed before the next coin exists, so every counted way lists its coins
  in the fixed order they were introduced — `1 then 2` is countable, `2 then 1` is
  not, which is exactly what "combination" means. Derived in full in
  [Family 2](#-why-outer-item--combinations-outer-amount--permutations).
- **Complexity.** `O(amount · coins)` time, `O(amount)` space.
- **Watch out.** Getting "too many" ways always means you nested the loops the
  permutation way round.

#### [377 · Combination Sum IV](https://leetcode.com/problems/combination-sum-iv/) — Medium

- **What it asks.** Given distinct positive integers and a target, return how many
  **ordered** sequences of them add up to the target.
- **Signal.** Despite the title, the examples count `1+2` and `2+1` separately —
  order matters.
- **Approach.** Same recurrence as Coin Change II, loops swapped. With the
  **amount loop outermost**, every amount reconsiders every number, so `dp[3]`
  counts "reached 3 by last adding a 1" and "by last adding a 2" as separate paths
  — which is precisely counting orderings. The last-element split is what makes
  those paths disjoint.
- **Complexity.** `O(target · n)` time, `O(target)` space.
- **Watch out.** Counts for amounts below the target can exceed `Int` even when the
  problem promises that the answer fits. Kotlin's additions wrap round silently, and
  since this recurrence only adds, a final answer that fits still comes out right. In
  C++, signed overflow is undefined, so a wider or unsigned type is needed there.

#### [300 · Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) ⭐ — Medium

- **What it asks.** Return the length of the longest strictly increasing
  subsequence (gaps allowed, order preserved).
- **Signal.** "Longest … subsequence" with an ordering constraint between elements.
- **Approach.** Anchor the state at an endpoint — `dp[i]` is the best chain
  **ending at `i`** — so a chain extends only from some earlier smaller element.
  The `O(n log n)` upgrade keeps `tails[k]`, the smallest possible tail of a chain
  of length `k+1`; smaller tails can only make future extensions easier, so
  overwriting is safe and `tails.size` is the answer. Fully worked above.
- **Complexity.** `O(n²)` naive, `O(n log n)` with binary search.

#### [673 · Number of Longest Increasing Subsequence](https://leetcode.com/problems/number-of-longest-increasing-subsequence/) — Medium

- **What it asks.** Return how many of the increasing subsequences are of maximum
  length.
- **Signal.** "Count the optimal solutions", not just measure them.
- **Approach.** Optimisation plus counting needs two parallel tables: `dp[i]` for
  the best length ending at `i` and `count[i]` for how many chains achieve it. When
  an earlier `j` gives a strictly longer chain you have found a better optimum, so
  **replace**: `count[i] = count[j]`. When it ties the current best you have found
  more ways to the same optimum, so **add**: `count[i] += count[j]`. The answer sums
  `count[i]` over every `i` whose `dp[i]` equals the maximum.
- **Complexity.** `O(n²)` time, `O(n)` space.
- **Watch out.** Reset-versus-add is the whole problem; blending them double-counts.

#### [91 · Decode Ways](https://leetcode.com/problems/decode-ways/) ⭐ — Medium

- **What it asks.** Given a digit string where `1..26` map to `A..Z`, count the
  possible decodings.
- **Signal.** "How many ways" over a string with pieces of length 1 or 2.
- **Approach.** The last letter consumed either one digit or two, so the counts of
  those two disjoint cases add — Climbing Stairs with validity tests bolted on. One
  digit is legal unless it is `'0'`; two digits are legal only in `10..26`. Taught
  in [Family 1](#decode-ways-lc-91).
- **Complexity.** `O(n)` time, `O(1)` space.
- **Watch out.** `'0'` is the entire difficulty: it is only ever legal as the
  second digit of `10` or `20`, so `"0"`, `"06"` and `"100"` are the tests to run.

#### [139 · Word Break](https://leetcode.com/problems/word-break/) ⭐ — Medium

- **What it asks.** Given a string and a dictionary, decide whether the string can
  be cut into a sequence of dictionary words (words may repeat).
- **Signal.** "Segment into dictionary words" — a feasibility question over cuts.
- **Approach.** If the string is breakable, some final word occupies a suffix
  `s[j..i-1]`, leaving the prefix `s[0..j-1]` — the same question, smaller. So
  `dp[i]` is true when *any* cut `j` has `dp[j]` true and `s[j..i-1]` in the
  dictionary. `dp[0] = true` because the empty prefix is trivially segmented. You
  only need to look back as far as the longest dictionary word.
- **Complexity.** `O(n·L²)` for the substring-based version, `O(nL)` with a trie.

#### [152 · Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) ⭐ — Medium

- **What it asks.** Return the largest product of any contiguous non-empty
  subarray.
- **Signal.** Kadane's shape, but with multiplication — so signs matter.
- **Approach.** A single running maximum is not enough, because a negative element
  turns the most *negative* product into the largest one. Carry both extremes
  ending at `i` and let them swap. Fully worked above.
- **Complexity.** `O(n)` time, `O(1)` space.

#### [62 · Unique Paths](https://leetcode.com/problems/unique-paths/) ⭐ — Medium

- **What it asks.** On an `m × n` grid moving only right or down, count the paths
  from the top-left cell to the bottom-right one.
- **Signal.** "Grid" plus "count paths" plus a fixed direction of travel.
- **Approach.** Every path into a cell made its final move from above or from the
  left, and no path does both, so the two counts simply add:
  `dp[row][col] = dp[row-1][col] + dp[row][col-1]`. The first row and column have exactly one
  path each. Because a cell only reads the row above and the cell to its left, one
  rolling row is enough.
- **Complexity.** `O(mn)` time, `O(n)` space.

#### [64 · Minimum Path Sum](https://leetcode.com/problems/minimum-path-sum/) ⭐ — Medium

- **What it asks.** On a grid of non-negative costs, moving only right or down,
  return the smallest total along a top-left to bottom-right path.
- **Signal.** Identical movement rules to Unique Paths, but a **min** objective.
- **Approach.** Same lattice, `+` swapped for `min`: the cheapest way into a cell
  is its own cost plus the cheaper of the two ways in,
  `dp[row][col] = grid[row][col] + min(dp[row-1][col], dp[row][col-1])`. The first row and column
  accumulate running prefix sums because they have only one way in.
- **Complexity.** `O(mn)` time, `O(n)` space rolled.

#### [931 · Minimum Falling Path Sum](https://leetcode.com/problems/minimum-falling-path-sum/) — Medium

- **What it asks.** Choose one element from each row of a square matrix so
  consecutive choices are in the same column or an adjacent one; return the
  smallest total.
- **Signal.** Row-by-row movement with a *widened* set of predecessors.
- **Approach.** Only the move set changes from Minimum Path Sum: a cell can be
  entered from directly above or from either diagonal, so it takes the minimum of
  **three** predecessors instead of two. Fill row by row and read the minimum of
  the final row, because the path may end in any column.
- **Complexity.** `O(n²)` time, `O(n)` space.
- **Watch out.** Guard the first and last columns — they have only two
  predecessors, not three.

#### [416 · Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) ⭐ — Medium

- **What it asks.** Decide whether an array of positive integers can be split into
  two subsets with equal sums.
- **Signal.** "Split into equal halves" — really a hidden capacity constraint.
- **Approach.** Both halves sum to `total/2`, so if `total` is odd the answer is
  immediately `false`; otherwise you only have to find *one* subset summing to
  `total/2`, and its complement follows for free. That is 0/1 subset-sum
  feasibility: `dp[cap]` is true when some subset hits exactly `cap`, and each number
  is offered once by sweeping capacity **downward**.
- **Complexity.** `O(n · sum)` time, `O(sum)` space.

#### [494 · Target Sum](https://leetcode.com/problems/target-sum/) — Medium

- **What it asks.** Put a `+` or `−` in front of every number so the signed total
  equals `target`; count the assignments.
- **Signal.** A sign choice per element — take/skip in disguise.
- **Approach.** Let `P` be the sum of the plus group and `N` the minus group. Then
  `P − N = target` and `P + N = total`, so adding the two gives
  `P = (target + total) / 2`. Choosing signs is therefore exactly choosing which
  numbers land in a subset of sum `P` — a counting 0/1 knapsack seeded with
  `dp[0] = 1` (one way to pick nothing).
- **Complexity.** `O(n · P)` time, `O(P)` space.
- **Watch out.** If `target + total` is odd or negative, no such subset exists;
  return `0` before building the table.

#### [1049 · Last Stone Weight II](https://leetcode.com/problems/last-stone-weight-ii/) — Medium

- **What it asks.** Repeatedly smash two stones together, leaving their weight
  difference; return the smallest possible final weight.
- **Signal.** "Minimise what remains" over a sequence of pairwise cancellations.
- **Approach.** Any sequence of smashes assigns each stone a `+` or a `−`, so the
  result is `|P − N|` for some split into two groups. Since `P + N = total`,
  minimising `|P − N|` means pushing `P` as close to `total/2` as possible — the
  same subset-sum table as 416, then answer `total − 2·P`.
- **Complexity.** `O(n · sum)` time, `O(sum)` space.

#### [279 · Perfect Squares](https://leetcode.com/problems/perfect-squares/) — Medium

- **What it asks.** Return the fewest perfect squares (`1, 4, 9, …`) that sum to
  `n`.
- **Signal.** "Fewest items summing to a target", with items reusable.
- **Approach.** It is Coin Change with the coin set fixed to the squares up to `n`.
  The last square used is `k²` for some `k`, leaving `n - k²` of the same problem,
  so `dp[a] = 1 + min over k of dp[a - k²]`. Reuse is unlimited, so sweep the
  amount **upward**.
- **Complexity.** `O(n√n)` time, `O(n)` space.

#### [5 · Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) ⭐ — Medium

- **What it asks.** Return the longest **contiguous** palindromic substring.
- **Signal.** "Palindrome" plus "substring" — a question about both ends of a
  range at once.
- **Approach.** A range is a palindrome exactly when its two ends match *and* the
  range inside them is a palindrome, which gives the `O(n²)` range table. The
  cheaper reading is that every palindrome is determined by its centre, and there
  are `2n-1` centres (each character, plus each gap for even lengths); expanding
  outward from each costs the same time but no memory. Taught in
  [Family 5](#-expand-around-centre--same-idea-less-memory).
- **Complexity.** `O(n²)` time, `O(1)` space with centre expansion.

#### [516 · Longest Palindromic Subsequence](https://leetcode.com/problems/longest-palindromic-subsequence/) — Medium

- **What it asks.** Return the length of the longest palindromic **subsequence**
  (order preserved, gaps allowed).
- **Signal.** "Palindrome" plus "subsequence" — gaps are legal, so contiguity
  reasoning does not apply.
- **Approach.** Two derivations agree. Directly: if the two ends of `s[i..j]`
  match they both belong to some longest palindrome, worth `2 + dp[i+1][j-1]`;
  otherwise drop one end and take the better side. Or reuse Family 4: a palindrome is
  also a subsequence of the reversed text, and no common subsequence of
  `s` and its reverse is longer ([proof](#-why-its-length-equals-lcss-reverses)).
- **Complexity.** `O(n²)` time, `O(n²)` space.
- **Watch out.** The reversal trick matches only the *length*; for the actual
  palindrome use the range recurrence, which reconstructs cleanly.

#### [1143 · Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) ⭐ — Medium

- **What it asks.** Return the length of the longest subsequence present in both
  strings.
- **Signal.** Two sequences compared with order preserved — the two-prefix state.
- **Approach.** Look at the last character of each prefix. If they are equal,
  pairing them can never hurt, so the answer is `1 +` the answer for both prefixes
  shortened; if not, at least one of them is unused, so try dropping each and keep
  the better. Taught in [Family 4](#longest-common-subsequence-lc-1143--the-archetype).
- **Complexity.** `O(nm)` time, `O(min(n,m))` space if you only need the length.

#### [718 · Maximum Length of Repeated Subarray](https://leetcode.com/problems/maximum-length-of-repeated-subarray/) — Medium

- **What it asks.** Return the length of the longest subarray (contiguous) that
  appears in both input arrays.
- **Signal.** "Repeated **subarray**", not subsequence — contiguity is required.
- **Approach.** One character of slack is the whole difference from LCS. Define
  `dp[i][j]` as the longest common run **ending exactly at** `i` and `j`; equal
  elements extend it by one, and unequal elements **reset it to `0`** rather than
  inheriting a neighbour, because a gap breaks contiguity. Since a run can end
  anywhere, the answer is the table's maximum, not its corner.
- **Complexity.** `O(nm)` time, `O(m)` space rolled.

#### [213 · House Robber II](https://leetcode.com/problems/house-robber-ii/) — Medium

- **What it asks.** Same no-adjacent robbery rule, but the houses form a circle, so
  the first and last are neighbours.
- **Signal.** A linear DP you already know, wrapped into a ring.
- **Approach.** The circular constraint resists a single sweep, so remove it by
  case-splitting on one house. Either house `0` is skipped — solve the plain line
  `1..n-1` — or house `n-1` is skipped — solve the line `0..n-2`. Both ends can
  never be taken together in either case, and every valid selection appears in at
  least one, so the maximum of the two runs is the answer.
- **Complexity.** `O(n)` time, `O(1)` space.
- **Watch out.** `n == 1` must be special-cased; both ranges are otherwise empty.

#### [337 · House Robber III](https://leetcode.com/problems/house-robber-iii/) — Medium

- **What it asks.** The houses now form a binary tree; you cannot rob a node and
  its direct child. Maximise the loot.
- **Signal.** "No two adjacent" on a tree instead of a line.
- **Approach.** A single "best in my subtree" number is not enough, because the
  parent needs to know whether that best *used the child*. So each node reports a
  pair: its best total if it is robbed (children must then be skipped) and its best
  if it is not (each child independently does whichever is better). Post-order
  traversal means every child has reported before its parent combines. Traced in
  [Family 8](#the-take-skip-pattern--house-robber-iii-lc-337).
- **Complexity.** `O(n)` time, `O(h)` recursion depth.

#### [96 · Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) — Medium

- **What it asks.** Count the structurally distinct binary search trees holding the
  values `1..n`.
- **Signal.** "How many distinct structures" built from an ordered set.
- **Approach.** Fix the root. If it is the `j`-th smallest value, the binary-search
  ordering forces the `j-1` smaller values into the left subtree and the `n-j`
  larger ones into the right, and the two shapes are chosen independently — so
  multiply, then sum over every possible root: `dp[n] = Σ dp[j-1]·dp[n-j]`. Only
  the *sizes* matter, not the values, which is why one dimension suffices. These
  are the Catalan numbers, named after Eugène Catalan.
- **Complexity.** `O(n²)` time, `O(n)` space.

#### [221 · Maximal Square](https://leetcode.com/problems/maximal-square/) ⭐ — Medium

- **What it asks.** In a binary matrix, return the area of the largest square made
  entirely of `1`s.
- **Signal.** "Largest square" in a grid — anchor the shape at one corner.
- **Approach.** Let `dp[row][col]` be the side of the largest all-`1` square whose
  **bottom-right corner** is `(row, col)`. To grow a square of side `k+1` you need the
  squares ending just above, just left, and diagonally above-left to *all* reach
  `k`, so the weakest of the three caps you: `1 + min(up, left, diagonal)`. Traced
  in [Family 3](#-why-the-min-of-three-neighbours-works).
- **Complexity.** `O(mn)` time, `O(n)` space rolled.
- **Watch out.** The answer is `side²`, not `side`.

#### [309 · Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) ⭐ — Medium

- **What it asks.** Unlimited transactions, but the day after any sale is a forced
  rest day. Maximise the profit.
- **Signal.** "Cannot act tomorrow" — a rule about the recent past, so the state
  needs to remember it.
- **Approach.** Start from the two-state machine (`cash`, `hold`) and ask what the
  cooldown forbids: buying with money that was only freed by yesterday's sale. Fix
  it by sourcing a buy from `cash` as it stood **two** days ago, which is precisely
  the value that cannot include a sale on day `i-1`. Everything else is unchanged.
- **Complexity.** `O(n)` time, `O(1)` space with one extra saved variable.
- **Watch out.** Reading `cash[i-1]` silently re-permits sell-then-buy on
  consecutive days.

#### [714 · Best Time to Buy and Sell Stock with Transaction Fee](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-transaction-fee/) — Medium

- **What it asks.** Unlimited transactions, each completed trade charged a fixed
  `fee`. Maximise the profit.
- **Signal.** A per-transaction cost bolted onto the unlimited machine.
- **Approach.** A fee is charged once per round trip, so charge it at exactly one
  of the two edges of the machine — conventionally on the sell:
  `cash = max(cash, hold + price - fee)`. No new state is needed because the fee
  depends on the transition, not on anything you must remember.
- **Complexity.** `O(n)` time, `O(1)` space.
- **Watch out.** Subtracting the fee on both buy *and* sell double-charges every
  trade.

#### [343 · Integer Break](https://leetcode.com/problems/integer-break/) — Medium

- **What it asks.** Break `n` into at least two positive integers and return the
  largest product those parts can have.
- **Signal.** "Maximise a product over a partition" of a single small number.
- **Approach.** Peel off one part `j`. What is left, `i - j`, can either be kept
  whole — giving `j · (i - j)` — or broken up further, giving `j · dp[i - j]`. You
  must consider both because the "at least two parts" rule makes `dp` itself always
  split, so the un-split option would otherwise be lost. Maximise over both for
  every `j`.
- **Complexity.** `O(n²)` time, `O(n)` space.
- **Watch out.** `n = 2` and `n = 3` are forced splits (`1+1`, `1+2`) and give
  products smaller than `n` itself.

#### [72 · Edit Distance](https://leetcode.com/problems/edit-distance/) ⭐ — Medium

- **What it asks.** Return the fewest single-character inserts, deletes and
  replacements that turn one string into another.
- **Signal.** "Transform one string into another", character by character.
- **Approach.** Align the two last characters. If they already agree the operation
  is free; if not, every way of making progress shortens *some* prefix by one —
  replace shortens both, delete shortens the first, insert shortens the second —
  so you pay `1` and take the cheapest of three. Fully worked above.
- **Complexity.** `O(nm)` time, `O(m)` space rolled.

#### [97 · Interleaving String](https://leetcode.com/problems/interleaving-string/) — Medium

- **What it asks.** Decide whether `c` can be formed by interleaving `a` and `b`
  while preserving the internal order of each.
- **Signal.** Two sources merged into one output with order preserved.
- **Approach.** The positions are not independent: after consuming `i` characters
  of `a` and `j` of `b` you have necessarily produced `i + j` characters of `c`, so
  two indices determine the third and the state stays 2-D. The last character of
  `c` came from `a` or from `b`, so step back from whichever side actually matches
  it — and if neither matches, this state is unreachable.
- **Complexity.** `O(nm)` time, `O(m)` space rolled.
- **Watch out.** If `a.length + b.length != c.length` the answer is `false`
  immediately.

#### [698 · Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) — Medium

- **What it asks.** Decide whether an array can be split into `k` groups of equal
  sum.
- **Signal.** "Which items are used" with a small `n` — the bitmask fingerprint.
- **Approach.** Each group must sum to `total/k`, so fill the groups one element at
  a time, in order, and never start a new group before the current one is full.
  Then the only thing the future needs to know is **which elements are already
  used** and **how full the current group is** — and the second is redundant,
  because it equals the sum of the used elements modulo the target. That collapses
  the state to a single mask.
- **Complexity.** `O(2ⁿ·n)` time; backtracking with pruning is often faster in
  practice.

**Hard**

#### [10 · Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) ⭐ — Hard

- **What it asks.** Decide whether a pattern with `.` (any single character) and
  `*` (zero or more of the **preceding** element) matches the *entire* text.
- **Signal.** Full-string matching with a quantifier that can consume any number of
  characters.
- **Approach.** `*` always belongs to the pair `x*`, and that pair has exactly two
  behaviours. It can vanish — skip both pattern characters and keep the text
  untouched, `dp[i][j-2]` — or it can eat one more character, which is legal only
  when `x` matches the current text character. The second branch reads
  `dp[i-1][j]`, staying on the same `*`, and that is what lets one `x*` swallow a
  whole run; the vanish branch is the only exit. Taught in
  [Family 4](#-why-one-more-copy-stays-on-matchestextend---1patternend-dpi-1j-same-j).
- **Complexity.** `O(nm)` time and space.
- **Watch out.** Warm up `dp[0][j]` first, or patterns like `"a*b*"` fail to match
  the empty string.

#### [44 · Wildcard Matching](https://leetcode.com/problems/wildcard-matching/) — Hard

- **What it asks.** The same full-match question with `?` for exactly one character
  and `*` for **any sequence**, including the empty one.
- **Signal.** Glob syntax — the `*` stands alone rather than modifying a preceding
  element.
- **Approach.** Because `*` is unattached, its two branches get simpler than in
  regex: treat it as empty and move past it in the pattern (`dp[i][j-1]`), or let
  it absorb one more text character and stay put (`dp[i-1][j]`). No pairing means
  no `j-2` bookkeeping, which is why this version is the easier of the two.
- **Complexity.** `O(nm)` time; a two-pointer greedy with backtracking also solves
  it in `O(1)` extra space.

#### [115 · Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) — Hard

- **What it asks.** Count how many distinct subsequences of `s` equal the string
  `t`.
- **Signal.** "How many ways" layered on top of a two-sequence alignment.
- **Approach.** Consider the last character of `s`. You may always ignore it, which
  contributes `dp[i-1][j]`. If it happens to equal the last character of `t` you
  may additionally use it to cover that character, contributing `dp[i-1][j-1]`. The
  two cases are disjoint — one uses `s[i-1]`, the other does not — so they add.
  Seed `dp[i][0] = 1` for *every* `i`: there is exactly one way to match the empty
  target, namely to use no letter. All other cells of row 0 are 0.
- **Complexity.** `O(nm)` time, `O(m)` space rolled.
- **Watch out.** Sweep the rolled row **right to left** so `dp[j-1]` is still the
  previous row.

#### [132 · Palindrome Partitioning II](https://leetcode.com/problems/palindrome-partitioning-ii/) — Hard

- **What it asks.** Return the minimum number of cuts so that every piece of the
  string is a palindrome.
- **Signal.** "Minimum cuts" — an optimisation, unlike *Palindrome Partitioning I*,
  which enumerates all of them and is backtracking.
- **Approach.** Two DPs stacked. First precompute a range table saying whether
  `s[i..j]` is a palindrome, using "ends match and the inside is a palindrome".
  Then the last piece of any partition of the prefix `s[0..i-1]` is some
  palindromic tail `s[j..i-1]`, so `cut[i] = min(cut[j] + 1)` over those tails. The
  precomputation is what makes each tail test `O(1)`.
- **Complexity.** `O(n²)` time and space.
- **Watch out.** Seeding `cut[0] = -1` makes a whole-string palindrome come out as
  `0` cuts without a special case.

#### [312 · Burst Balloons](https://leetcode.com/problems/burst-balloons/) ⭐ — Hard

- **What it asks.** Bursting balloon `i` earns `nums[left]·nums[i]·nums[right]` for
  its *current* neighbours, which then become adjacent. Maximise the total.
- **Signal.** Choices that mutate the structure the next choice depends on.
- **Approach.** Asking which balloon bursts **first** fails, because the two sides
  re-close and keep interacting. Ask which bursts **last** instead: at that moment
  everything else in the range is gone, so its neighbours are exactly the two fixed
  range walls and its payout is a constant. It also stands between the two halves
  the whole time, so they never interact. Traced in
  [Family 6](#burst-balloons-lc-312--think-about-which-balloon-bursts-last).
- **Complexity.** `O(n³)` time, `O(n²)` space.

#### [1547 · Minimum Cost to Cut a Stick](https://leetcode.com/problems/minimum-cost-to-cut-a-stick/) — Hard

- **What it asks.** Given a stick of length `n` and the positions at which it must
  be cut, return the minimum total cost, where each cut costs the length of the
  piece being cut.
- **Signal.** The cost of a step depends on the piece you are holding, so the order
  of the cuts matters.
- **Approach.** Add `0` and `n` to the cut list and sort it; now every state is a
  piece bounded by two known cut positions. Whichever cut you make **first** inside
  `(i, j)` costs the full current length `pos[j] - pos[i]` regardless of which it
  is, and it splits the piece into two independent sub-pieces. That independence is
  the same open-interval structure as Burst Balloons.
- **Complexity.** `O(m³)` in the number of cuts.

#### [664 · Strange Printer](https://leetcode.com/problems/strange-printer/) — Hard

- **What it asks.** A printer prints a run of one character at a time, overwriting
  whatever is there; return the fewest turns needed to print the target string.
- **Signal.** Overlapping paint operations on a range — later prints can cover
  earlier ones.
- **Approach.** Focus on `s[i]`. Either it gets a print of its own — one turn
  plus `dp[i+1][j]` for the rest — or the single print that lays down `s[i]` also
  lays down some later `s[k] == s[i]`, so `s[i]` costs nothing extra. In that
  case the gap `s[i+1..k-1]` is overprinted independently and the print continues
  as part of `s[k..j]`:
  `dp[i][j] = min(1 + dp[i+1][j], min over matching k of dp[i+1][k-1] + dp[k][j])`,
  with an empty gap costing `0`.
- **Complexity.** `O(n³)` time, `O(n²)` space.

#### [123 · Best Time to Buy and Sell Stock III](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iii/) — Hard

- **What it asks.** Maximise profit with **at most two** transactions, holding at
  most one share at a time.
- **Signal.** A hard cap on the number of trades — a bounded resource.
- **Approach.** "At most `k`" is a budget, and a budget is a state dimension. Track
  `cash[transaction]` and `hold[transaction]` for `transaction` in `0..2`, and charge the budget at the buy:
  opening the `transaction`-th position must read `cash[transaction-1]`, the best profit using one
  fewer transaction. Everything else is the unlimited machine, run in parallel for
  each `transaction`.
- **Complexity.** `O(n)` time, `O(1)` space (six scalars).

#### [188 · Best Time to Buy and Sell Stock IV](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iv/) ⭐ — Hard

- **What it asks.** The same question for a general `k`.
- **Signal.** The same budget, now unbounded in size relative to the prices.
- **Approach.** Identical recurrence to Stock III with `transaction` running to `k`, plus one
  observation that keeps it fast: you can never complete more than `n/2`
  profitable trades, so once `k ≥ n/2` the cap is irrelevant and you fall back to
  the `O(n)` unlimited machine. Iterate `transaction` **descending** so `cash[transaction-1]` is still
  yesterday's value when `hold[transaction]` reads it. Taught in
  [Family 10](#stock-iii--iv--the-k-transaction-dimension).
- **Complexity.** `O(nk)` time, `O(k)` space.

#### [354 · Russian Doll Envelopes](https://leetcode.com/problems/russian-doll-envelopes/) ⭐ — Hard

- **What it asks.** An envelope fits inside another only if **both** its width and
  height are strictly smaller; return the longest nesting chain.
- **Signal.** Longest increasing chain, but in two dimensions at once.
- **Approach.** Sort by width ascending to fix one dimension, then the problem
  reduces to a longest increasing subsequence on the heights. The subtlety is
  equal widths, which must never nest: sorting equal widths by height
  **descending** guarantees a later same-width envelope has a smaller height and
  so can never extend the chain. The tie-break does all the work.
- **Complexity.** `O(n log n)` with the patience version of LIS.

#### [174 · Dungeon Game](https://leetcode.com/problems/dungeon-game/) ⭐ — Hard

- **What it asks.** Walking right/down through a grid of health deltas, return the
  smallest starting health that keeps you at `1` or more at every step.
- **Signal.** A running threshold that must never be violated *anywhere* on the
  path.
- **Approach.** A forward "health so far" state is not sufficient, because whether
  today's health is enough depends on costs that are still ahead. Flip the
  direction: define `dp[row][col]` as the health you need **on entering** that cell to
  survive to the goal. You will move to the cheaper of below/right, so you need
  that requirement minus this cell's delta — clamped at `1`, since health may never
  fall below it. Reading larger indices forces a backward sweep.
- **Complexity.** `O(mn)` time.

#### [741 · Cherry Pickup](https://leetcode.com/problems/cherry-pickup/) — Hard

- **What it asks.** Walk to the bottom-right collecting cherries and return,
  maximising the total; each cell yields its cherry only once.
- **Signal.** Two traversals that compete for the same resource.
- **Approach.** Optimising the two trips one after the other fails, because the
  first can strip cells the second needed. Reverse the return trip and it becomes
  two walkers moving right or down from `(0, 0)` to `(n - 1, n - 1)` simultaneously,
  sharing step count `t = r1 + c1 = r2 + c2` so "same cell counts once" (`r1 == r2`)
  is a local test. The state is `(t, r1, r2)` (with `c1 = t - r1` and `c2 = t - r2`),
  and each step considers **2 × 2 = 4** transition pairs `(down/right) × (down/right)`
  (whereas LC 1463 Cherry Pickup II shares the same row and has `3 × 3 = 9` moves).
- **Complexity.** `O(n³)` time and `O(n²)` space rolled.

#### [968 · Binary Tree Cameras](https://leetcode.com/problems/binary-tree-cameras/) — Hard

- **What it asks.** Place the fewest cameras so every node is watched; a camera
  watches its own node, its parent and its children.
- **Signal.** A covering constraint that reaches one edge in each direction.
- **Approach.** Ask what a node must tell its parent, and the answer is only three
  things: *I am uncovered*, *I am covered but have no camera*, or *I have a
  camera*. A parent must install a camera whenever a child reports uncovered
  (of the nodes above, only the direct parent can still see that child), gets covered for free if a child has one,
  and otherwise reports uncovered so its own parent decides. That naturally pushes
  cameras upward, where they cover more.
- **Complexity.** `O(n)` time, `O(h)` recursion depth.
- **Watch out.** After the traversal, the root itself may still be uncovered — add
  one final camera.

#### [887 · Super Egg Drop](https://leetcode.com/problems/super-egg-drop/) — Hard

- **What it asks.** With `k` identical eggs and `n` floors, where eggs break above
  some unknown floor, return the minimum number of drops that identifies it in the
  worst case.
- **Signal.** A minimax question — you choose drops, an adversary chooses outcomes.
- **Approach.** Asking "how few moves for `n` floors" gives an awkward `O(k·n²)`
  recurrence. Invert the question: let `dp[k][m]` be the **most floors** you can
  distinguish with `k` eggs and `m` drops. One drop partitions those floors into
  the ones below it, resolved with `k-1` eggs and `m-1` drops if the egg breaks,
  the ones above, resolved with `k` eggs and `m-1` drops if it survives, plus the
  floor you dropped from: `dp[k][m] = dp[k-1][m-1] + dp[k][m-1] + 1`. Increase `m`
  until it reaches `n`.
- **Complexity.** `O(kn)` time in this formulation.

#### [847 · Shortest Path Visiting All Nodes](https://leetcode.com/problems/shortest-path-visiting-all-nodes/) — Hard

- **What it asks.** In a connected undirected graph you may start anywhere, revisit
  nodes and reuse edges; return the length of the shortest walk covering every
  node.
- **Signal.** "Visit every node" with a small node count — a subset state.
- **Approach.** The node alone is not a valid state, since two walks ending at the
  same node may have covered different sets and so have different futures. Add the
  visited set as a bitmask and the state `(node, mask)` becomes self-contained.
  Every edge has length `1`, so a breadth-first search over those states finds the
  shortest walk; seed the queue with all `n` starting states at once and stop when
  a mask is full.
- **Complexity.** `O(2ⁿ·n²)` time, `O(2ⁿ·n)` space.

#### [943 · Find the Shortest Superstring](https://leetcode.com/problems/find-the-shortest-superstring/) — Hard

- **What it asks.** Return a shortest string that contains every given word as a
  substring.
- **Signal.** Choosing an **order** over a small set — a travelling-salesman shape
  in disguise.
- **Approach.** Only two facts matter when appending the next word: which words are
  already placed, and which one is currently last, because the saving from the next
  word is the overlap with that one alone. Precompute `overlap(a,b)`, the longest
  suffix of `a` that is a prefix of `b`; then `dp[mask][i]` is the shortest length
  using exactly `mask` and ending at word `i`, extended by `len(j) - overlap(i,j)`.
  Keep parent pointers to rebuild the string.
- **Complexity.** `O(2ⁿ·n²)` time, `O(2ⁿ·n)` space.

#### [546 · Remove Boxes](https://leetcode.com/problems/remove-boxes/) — Hard

- **What it asks.** Repeatedly remove a contiguous run of `k` same-coloured boxes
  for `k²` points; maximise the score.
- **Signal.** A reward that is *superlinear* in run length, so merging distant runs
  pays off.
- **Approach.** A plain range state `dp[i][j]` is not enough: clearing boxes inside
  the range can join boxes just outside it, and `k²` means the score depends on how
  many identical boxes have accumulated. So carry a third coordinate `k` — the
  number of boxes equal to `boxes[j]` already attached to the right of `j` — and
  either cash the run in now for `(k+1)²` or postpone it to merge with an earlier
  box of the same colour. Recognising that the 2-D range simply cannot hold that
  context is the point of the problem.
- **Complexity.** `O(n⁴)` time, `O(n³)` space.

**⭐ Must-do core:** 70, 198, 121, 53, 322, 518, 300, 91, 139, 152, 62, 64, 416,
5, 1143, 221, 309, 72, 10, 312, 188, 354, 174.

### 🎤 How interviewers probe DP (typical follow-ups)

| Probe | What they're testing | One-line answer |
|---|---|---|
| *"What does your `dp` cell mean?"* | Do you understand or memorised? | State the one-sentence definition (Step 1). |
| *"Can you do it bottom-up?"* | Table fluency | Flip recursion → loop in dependency order (Step 4). |
| *"Reduce the space."* | Rolling-array insight | Depends only on last 1–2 rows → array/vars. |
| *"Reconstruct the actual answer, not the count."* | Parent-pointer walk | Keep the full table; backtrack the decisions. |
| *"Complexity?"* | The core formula | **states × work/state**, then the space. |
| *"Why not greedy here?"* | Greedy-vs-DP judgement | A locally-suboptimal choice can win globally → need DP. |
| *"What if `n` is 10⁵ and you recurse?"* | Stack-depth awareness | Risk of `StackOverflowError` → go bottom-up. |
| *"The array is huge but the answer small — better bound?"* | State reduction | Find a smaller state or prune unreachable ones. |

💡 **The meta-skill this chapter builds:** given an unseen problem, you (1) test the
two preconditions, (2) name the **family** from the trigger, (3) run the 5-step
recipe, (4) write brute-force recursion, (5) add a memo, (6) tabulate and optimise
space if pushed. That pipeline — not memorised solutions — is what passes the loop.

**What you can do now.** You can turn a search that repeats itself into a table: say what one cell means, find the last decision, fill the cells in an order that works, and say what it costs. **Next:** [18 · Bit Manipulation](18-bit-manipulation.md) shows how a whole set fits into one number. When you have read it, come back for [Family 7](#family-7--bitmask-dp), where such a number is part of the state and says what has been used so far.

---

## 📚 References & further reading

**Deep dives**
- [Dynamic programming (Wikipedia)](https://en.wikipedia.org/wiki/Dynamic_programming) — optimal substructure and overlapping subproblems, defined.
- [Memoization (Wikipedia)](https://en.wikipedia.org/wiki/Memoization) — the top-down cache that turns plain recursion into DP.
- [Knapsack (CP-Algorithms)](https://cp-algorithms.com/dynamic_programming/knapsack.html) — 0/1 and unbounded with the rolling-array space trick.
- [Longest increasing subsequence (CP-Algorithms)](https://cp-algorithms.com/sequences/longest_increasing_subsequence.html) — the `O(n log n)` patience-sorting upgrade.
- [DP (USACO Guide · Gold)](https://usaco.guide/gold/intro-dp) — a structured ladder from 1-D DP to bitmask and tree DP.

**Practice & drills**
- [AtCoder · Educational DP Contest](https://atcoder.jp/contests/dp) — 26 problems, one per DP archetype; the standard rite of passage.
- [NeetCode · 1-D & 2-D DP](https://neetcode.io/practice) — the interview-frequency DP set.
- [Brilliant · Dynamic programming](https://brilliant.org/wiki/dynamic-programming/) — gentle intuition when the recurrences feel opaque.

**Videos**
- [MIT 6.006 · DP lectures](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/) — the 2020 course teaches the same recipe under the name SRT BOT: subproblems, relation, topological order, base cases, original problem, time.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | [AlgoMonster #5](https://algo.monster/liteproblems/5) | Medium | ⭐ Drill & Family 5 example — palindrome substring range DP vs expand-around-centre |
| 10 | [Regular Expression Matching](https://leetcode.com/problems/regular-expression-matching/) | [AlgoMonster #10](https://algo.monster/liteproblems/10) | Hard | ⭐ Drill & Family 4 example — two-sequence DP splitting `*` into zero-use and consume-one branches |
| 44 | [Wildcard Matching](https://leetcode.com/problems/wildcard-matching/) | [AlgoMonster #44](https://algo.monster/liteproblems/44) | Hard | Drill & Family 4 variant — wildcard `*` transitions over prefix pairs |
| 45 | [Jump Game II](https://leetcode.com/problems/jump-game-ii/) | [AlgoMonster #45](https://algo.monster/liteproblems/45) | Medium | Greedy-beats-DP contrast — frontier greedy `O(n)` vs `O(n²)` jump DP |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | [AlgoMonster #53](https://algo.monster/liteproblems/53) | Medium | ⭐ Drill & Family 1 example — one-variable linear rolling DP (Kadane) |
| 55 | [Jump Game](https://leetcode.com/problems/jump-game/) | [AlgoMonster #55](https://algo.monster/liteproblems/55) | Medium | Family 1 DP-vs-greedy contrast — reachability where `O(n)` greedy dominates `O(n²)` DP |
| 62 | [Unique Paths](https://leetcode.com/problems/unique-paths/) | [AlgoMonster #62](https://algo.monster/liteproblems/62) | Medium | ⭐ Drill & Family 3 example — 2-D grid path counting with `O(n)` rolling row |
| 63 | [Unique Paths II](https://leetcode.com/problems/unique-paths-ii/) | [AlgoMonster #63](https://algo.monster/liteproblems/63) | Medium | 🧩 Worked — 2-D obstacle-grid path counting zeroing blocked cells |
| 64 | [Minimum Path Sum](https://leetcode.com/problems/minimum-path-sum/) | [AlgoMonster #64](https://algo.monster/liteproblems/64) | Medium | ⭐ Drill & Family 3 example — forward 2-D grid minimum path sum |
| 70 | [Climbing Stairs](https://leetcode.com/problems/climbing-stairs/) | [AlgoMonster #70](https://algo.monster/liteproblems/70) | Easy | ⭐ 🧩 Worked — canonical 2-variable linear Fibonacci-style recurrence |
| 72 | [Edit Distance](https://leetcode.com/problems/edit-distance/) | [AlgoMonster #72](https://algo.monster/liteproblems/72) | Medium | ⭐ 🧩 Worked — two-string edit distance over insert, delete, and replace |
| 85 | [Maximal Rectangle](https://leetcode.com/problems/maximal-rectangle/) | [AlgoMonster #85](https://algo.monster/liteproblems/85) | Hard | Family 3 variant — row-by-row histogram heights reduced to largest rectangle |
| 91 | [Decode Ways](https://leetcode.com/problems/decode-ways/) | [AlgoMonster #91](https://algo.monster/liteproblems/91) | Medium | ⭐ Drill & Family 1 example — 1- and 2-digit prefix decoding ways with `'0'` guards |
| 96 | [Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) | [AlgoMonster #96](https://algo.monster/liteproblems/96) | Medium | Drill — Catalan split-by-root structural DP count |
| 97 | [Interleaving String](https://leetcode.com/problems/interleaving-string/) | [AlgoMonster #97](https://algo.monster/liteproblems/97) | Medium | Drill & Family 4 variant — 2-D prefix reachability matching interleaved characters |
| 115 | [Distinct Subsequences](https://leetcode.com/problems/distinct-subsequences/) | [AlgoMonster #115](https://algo.monster/liteproblems/115) | Hard | Drill & Family 4 variant — count target occurrences as subsequences of source |
| 120 | [Triangle](https://leetcode.com/problems/triangle/) | [AlgoMonster #120](https://algo.monster/liteproblems/120) | Medium | Family 3 variant — bottom-up triangular grid minimum path sum |
| 121 | [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | [AlgoMonster #121](https://algo.monster/liteproblems/121) | Easy | ⭐ Drill & Family 10 example — one-transaction stock state machine (`buy` resets from `0`) |
| 122 | [Best Time to Buy and Sell Stock II](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/) | [AlgoMonster #122](https://algo.monster/liteproblems/122) | Medium | Family 10 base machine — unlimited-transaction `hold`/`cash` state machine |
| 123 | [Best Time to Buy and Sell Stock III](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iii/) | [AlgoMonster #123](https://algo.monster/liteproblems/123) | Hard | Drill & Family 10 example — stock state machine with transaction budget `k = 2` |
| 124 | [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) | [AlgoMonster #124](https://algo.monster/liteproblems/124) | Hard | Family 8 variant — post-order downward gain updating global split-path maximum |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | [AlgoMonster #131](https://algo.monster/liteproblems/131) | Medium | Family 5 contrast — enumerate all palindromic cuts via backtracking + palindrome table |
| 132 | [Palindrome Partitioning II](https://leetcode.com/problems/palindrome-partitioning-ii/) | [AlgoMonster #132](https://algo.monster/liteproblems/132) | Hard | Drill & Family 5 example — minimum palindrome cuts combining range table and prefix DP |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) | [AlgoMonster #139](https://algo.monster/liteproblems/139) | Medium | ⭐ Drill & Family 1 example — boolean prefix segmentation over dictionary words |
| 140 | [Word Break II](https://leetcode.com/problems/word-break-ii/) | [AlgoMonster #140](https://algo.monster/liteproblems/140) | Hard | Family 1 variant — memoised DFS reconstructing all valid word segmentations |
| 152 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | [AlgoMonster #152](https://algo.monster/liteproblems/152) | Medium | ⭐ 🧩 Worked — linear DP tracking both max and min product for sign flips |
| 161 | [One Edit Distance](https://leetcode.com/problems/one-edit-distance/) 🔒 | [AlgoMonster #161](https://algo.monster/liteproblems/161) | Medium | Variant of 72 — linear single-edit check without the full `O(nm)` table |
| 174 | [Dungeon Game](https://leetcode.com/problems/dungeon-game/) | [AlgoMonster #174](https://algo.monster/liteproblems/174) | Hard | ⭐ Drill & Family 3 example — reverse bottom-right-to-top-left health threshold DP |
| 188 | [Best Time to Buy and Sell Stock IV](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iv/) | [AlgoMonster #188](https://algo.monster/liteproblems/188) | Hard | ⭐ Drill & Family 10 example — general `k`-transaction stock DP (`O(nk)` with `k ≥ n/2` shortcut) |
| 198 | [House Robber](https://leetcode.com/problems/house-robber/) | [AlgoMonster #198](https://algo.monster/liteproblems/198) | Medium | ⭐ Drill & 5-step recipe archetype — non-adjacent selection from recursion to `O(1)` space |
| 213 | [House Robber II](https://leetcode.com/problems/house-robber-ii/) | [AlgoMonster #213](https://algo.monster/liteproblems/213) | Medium | Drill & Family 1 example — circular House Robber via two linear passes (`0..n-2` and `1..n-1`) |
| 221 | [Maximal Square](https://leetcode.com/problems/maximal-square/) | [AlgoMonster #221](https://algo.monster/liteproblems/221) | Medium | ⭐ Drill & Family 3 example — largest all-`1` square side via `1 + min(up, left, diag)` |
| 279 | [Perfect Squares](https://leetcode.com/problems/perfect-squares/) | [AlgoMonster #279](https://algo.monster/liteproblems/279) | Medium | Drill & Variant of 322 — unbounded minimum-coin DP over square denominations |
| 300 | [Longest Increasing Subsequence](https://leetcode.com/problems/longest-increasing-subsequence/) | [AlgoMonster #300](https://algo.monster/liteproblems/300) | Medium | ⭐ 🧩 Worked — `O(n²)` prefix DP and `O(n log n)` patience-sorting `tails` array |
| 309 | [Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) | [AlgoMonster #309](https://algo.monster/liteproblems/309) | Medium | ⭐ Drill & Family 10 example — stock state machine with 1-day post-sale cooldown |
| 312 | [Burst Balloons](https://leetcode.com/problems/burst-balloons/) | [AlgoMonster #312](https://algo.monster/liteproblems/312) | Hard | ⭐ 🧩 Worked in Family 6 + drill — open-interval DP choosing which balloon bursts *last* |
| 322 | [Coin Change](https://leetcode.com/problems/coin-change/) | [AlgoMonster #322](https://algo.monster/liteproblems/322) | Medium | ⭐ 🧩 Worked — unbounded minimum-coin knapsack over target amounts |
| 337 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | [AlgoMonster #337](https://algo.monster/liteproblems/337) | Medium | Drill & Family 8 example — post-order `(robThis, skipThis)` pair per subtree |
| 343 | [Integer Break](https://leetcode.com/problems/integer-break/) | [AlgoMonster #343](https://algo.monster/liteproblems/343) | Medium | Drill — integer split product maximisation |
| 354 | [Russian Doll Envelopes](https://leetcode.com/problems/russian-doll-envelopes/) | [AlgoMonster #354](https://algo.monster/liteproblems/354) | Hard | ⭐ Drill & Family 1 example — sort `(width ↑, height ↓)` to reduce 2-D nesting to LIS |
| 377 | [Combination Sum IV](https://leetcode.com/problems/combination-sum-iv/) | [AlgoMonster #377](https://algo.monster/liteproblems/377) | Medium | Drill & Family 2 loop-order contrast — outer-amount loop counts ordered permutations |
| 416 | [Partition Equal Subset Sum](https://leetcode.com/problems/partition-equal-subset-sum/) | [AlgoMonster #416](https://algo.monster/liteproblems/416) | Medium | ⭐ Drill & Family 2 example — 0/1 subset-sum feasibility sweeping capacity downward |
| 474 | [Ones and Zeroes](https://leetcode.com/problems/ones-and-zeroes/) | [AlgoMonster #474](https://algo.monster/liteproblems/474) | Medium | Family 2 example — 0/1 knapsack with 2-D `(zeros, ones)` capacity swept downward |
| 486 | [Predict the Winner](https://leetcode.com/problems/predict-the-winner/) | [AlgoMonster #486](https://algo.monster/liteproblems/486) | Medium | Family 6 game-DP example — minimax score-difference DP over subarray ends |
| 494 | [Target Sum](https://leetcode.com/problems/target-sum/) | [AlgoMonster #494](https://algo.monster/liteproblems/494) | Medium | Drill & Family 2 example — algebraic `(total + target) / 2` reduction to 0/1 subset count |
| 509 | [Fibonacci Number](https://leetcode.com/problems/fibonacci-number/) | [AlgoMonster #509](https://algo.monster/liteproblems/509) | Easy | Drill & Variant of 70 — base two-variable linear recurrence |
| 516 | [Longest Palindromic Subsequence](https://leetcode.com/problems/longest-palindromic-subsequence/) | [AlgoMonster #516](https://algo.monster/liteproblems/516) | Medium | Drill & Family 5 example — longest palindromic subsequence via interval DP or `LCS(s, rev)` |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | [AlgoMonster #518](https://algo.monster/liteproblems/518) | Medium | ⭐ Drill & Family 2 example — outer-coin loop counts unordered coin combinations |
| 543 | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | [AlgoMonster #543](https://algo.monster/liteproblems/543) | Easy | Family 8 example — post-order subtree height updating global `left + right` diameter |
| 546 | [Remove Boxes](https://leetcode.com/problems/remove-boxes/) | [AlgoMonster #546](https://algo.monster/liteproblems/546) | Hard | Drill & Family 6 mention — interval DP augmented with trailing-equal-boxes count `k` |
| 583 | [Delete Operation for Two Strings](https://leetcode.com/problems/delete-operation-for-two-strings/) | [AlgoMonster #583](https://algo.monster/liteproblems/583) | Medium | Family 4 variant — minimum two-string deletions via `n + m − 2·LCS` |
| 600 | [Non-negative Integers without Consecutive Ones](https://leetcode.com/problems/non-negative-integers-without-consecutive-ones/) | [AlgoMonster #600](https://algo.monster/liteproblems/600) | Hard | Family 9 example — binary digit DP forbidding adjacent `1` bits under `tight` |
| 646 | [Maximum Length of Pair Chain](https://leetcode.com/problems/maximum-length-of-pair-chain/) | [AlgoMonster #646](https://algo.monster/liteproblems/646) | Medium | Variant of 300 — chain-extension DP (also solvable greedily by right endpoint) |
| 664 | [Strange Printer](https://leetcode.com/problems/strange-printer/) | [AlgoMonster #664](https://algo.monster/liteproblems/664) | Hard | Drill & Family 6 example — interval DP merging turns when `s[k] == s[i]` |
| 673 | [Number of Longest Increasing Subsequence](https://leetcode.com/problems/number-of-longest-increasing-subsequence/) | [AlgoMonster #673](https://algo.monster/liteproblems/673) | Medium | Drill & Family 1 example — carry `(length, count)` pairs alongside `O(n²)` LIS |
| 698 | [Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) | [AlgoMonster #698](https://algo.monster/liteproblems/698) | Medium | Drill & Family 7 example — `dp[mask]` running-bucket remainder over `2ⁿ` subsets |
| 713 | [Subarray Product Less Than K](https://leetcode.com/problems/subarray-product-less-than-k/) | [AlgoMonster #713](https://algo.monster/liteproblems/713) | Medium | Variant contrast of 152 — positive-array sliding window rather than DP |
| 714 | [Best Time to Buy and Sell Stock with Transaction Fee](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-transaction-fee/) | [AlgoMonster #714](https://algo.monster/liteproblems/714) | Medium | Drill & Family 10 example — stock state machine subtracting `fee` on each sale |
| 718 | [Maximum Length of Repeated Subarray](https://leetcode.com/problems/maximum-length-of-repeated-subarray/) | [AlgoMonster #718](https://algo.monster/liteproblems/718) | Medium | Drill & Family 4 example — common-suffix DP resetting to `0` on mismatch |
| 741 | [Cherry Pickup](https://leetcode.com/problems/cherry-pickup/) | [AlgoMonster #741](https://algo.monster/liteproblems/741) | Hard | Drill & Family 3 example — two simultaneous walkers sharing step `t` (`(t, r1, r2)` state) |
| 746 | [Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | [AlgoMonster #746](https://algo.monster/liteproblems/746) | Easy | Drill & Family 1 variant — minimum-cost 1/2-step climb with two rolling variables |
| 847 | [Shortest Path Visiting All Nodes](https://leetcode.com/problems/shortest-path-visiting-all-nodes/) | [AlgoMonster #847](https://algo.monster/liteproblems/847) | Hard | Drill & Family 7 example — unweighted BFS over `(node, visitedMask)` states |
| 877 | [Stone Game](https://leetcode.com/problems/stone-game/) | [AlgoMonster #877](https://algo.monster/liteproblems/877) | Medium | Family 6 game-DP example — interval score-difference DP over stone piles |
| 887 | [Super Egg Drop](https://leetcode.com/problems/super-egg-drop/) | [AlgoMonster #887](https://algo.monster/liteproblems/887) | Hard | Drill — state-flipped DP: maximum floors testable with `k` eggs and `m` moves |
| 902 | [Numbers At Most N Given Digit Set](https://leetcode.com/problems/numbers-at-most-n-given-digit-set/) | [AlgoMonster #902](https://algo.monster/liteproblems/902) | Hard | Family 9 example — digit DP counting `≤ N` values from an allowed digit set |
| 931 | [Minimum Falling Path Sum](https://leetcode.com/problems/minimum-falling-path-sum/) | [AlgoMonster #931](https://algo.monster/liteproblems/931) | Medium | Drill & Family 3 variant — grid minimum path sum with 3 downward-diagonal transitions |
| 943 | [Find the Shortest Superstring](https://leetcode.com/problems/find-the-shortest-superstring/) | [AlgoMonster #943](https://algo.monster/liteproblems/943) | Hard | Drill & Family 7 example — TSP-style `(mask, lastWord)` overlap maximisation + reconstruction |
| 968 | [Binary Tree Cameras](https://leetcode.com/problems/binary-tree-cameras/) | [AlgoMonster #968](https://algo.monster/liteproblems/968) | Hard | Drill & Family 8 example — 3-state `{uncovered, covered, camera}` post-order tree DP |
| 1012 | [Numbers With Repeated Digits](https://leetcode.com/problems/numbers-with-repeated-digits/) | [AlgoMonster #1012](https://algo.monster/liteproblems/1012) | Hard | Family 9 example — digit DP with `usedDigits` bitmask and leading-zero `started` flag |
| 1048 | [Longest String Chain](https://leetcode.com/problems/longest-string-chain/) | [AlgoMonster #1048](https://algo.monster/liteproblems/1048) | Medium | Variant of 300 — predecessor-deletion DAG longest path sorted by word length |
| 1049 | [Last Stone Weight II](https://leetcode.com/problems/last-stone-weight-ii/) | [AlgoMonster #1049](https://algo.monster/liteproblems/1049) | Medium | Drill & Family 2 variant — 0/1 subset sum minimising `total − 2·P` stone difference |
| 1066 | [Campus Bikes II](https://leetcode.com/problems/campus-bikes-ii/) 🔒 | [AlgoMonster #1066](https://algo.monster/liteproblems/1066) | Medium | Family 7 mention — minimum-cost worker-to-bike assignment via bitmask DP |
| 1092 | [Shortest Common Supersequence](https://leetcode.com/problems/shortest-common-supersequence/) | [AlgoMonster #1092](https://algo.monster/liteproblems/1092) | Hard | Family 4 variant — reconstruct shortest common supersequence from the LCS table |
| 1137 | [N-th Tribonacci Number](https://leetcode.com/problems/n-th-tribonacci-number/) | [AlgoMonster #1137](https://algo.monster/liteproblems/1137) | Easy | Variant of 70 / 509 — three-variable rolling linear recurrence |
| 1143 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | [AlgoMonster #1143](https://algo.monster/liteproblems/1143) | Medium | ⭐ Drill & Family 4 archetype — two-prefix longest common subsequence table |
| 1463 | [Cherry Pickup II](https://leetcode.com/problems/cherry-pickup-ii/) | [AlgoMonster #1463](https://algo.monster/liteproblems/1463) | Hard | Family 3 example — two robots sharing row `row` with `3 × 3 = 9` joint moves |
| 1547 | [Minimum Cost to Cut a Stick](https://leetcode.com/problems/minimum-cost-to-cut-a-stick/) | [AlgoMonster #1547](https://algo.monster/liteproblems/1547) | Hard | Drill & Family 6 example — open-interval cut ordering after sorting endpoints |
| 2719 | [Count of Integers](https://leetcode.com/problems/count-of-integers/) | [AlgoMonster #2719](https://algo.monster/liteproblems/2719) | Hard | Family 9 example — range digit DP `f(R) − f(L − 1)` with digit-sum bounds |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [16 · Greedy](16-greedy.md) | [README](README.md) | [18 · Bit Manipulation](18-bit-manipulation.md) |

