# 15 · Recursion & Backtracking

> **A function that calls itself, and a search that can change its mind.** Some problems contain smaller copies of themselves; recursion hands the smaller copy to the same function. Backtracking uses that to try a choice, see where it leads, take it back, and try the next one.

You need functions, lists, and the idea of a [stack from chapter 09](09-stacks-and-queues.md). The first part assumes nothing about trees or graphs.

**First part (before chapter 11):** from here to the end of [Recursion trees](#recursion-trees--reading-complexity-off-them) and its short self-check. Then read chapters [11](11-trees-and-bst.md) to [13](13-graphs-fundamentals.md) and come back.
**Second part, first reading:** packing a bag, the template, the three shapes, the duplicate rule, pruning, and the step to dynamic programming, with worked problems 1–4. **Second reading:** `tailrec`, divide and conquer, worked problems 5 and 6, and the drill cards.

**In this chapter:**
[A first recursion](#a-first-recursion) ·
[The call stack](#the-call-stack-and-jvm-stack-depth) ·
[Trust the recursion](#trust-the-recursion) ·
[Proving termination](#proving-termination) ·
[Recursion trees & complexity](#recursion-trees--reading-complexity-off-them) ·
[tailrec & iteration](#head-vs-tail-recursion-and-kotlins-tailrec) ·
[A first search](#a-first-search-packing-a-bag) ·
[The backtracking template](#the-universal-backtracking-template) ·
[Subsets](#shape-1-subsets) ·
[Permutations](#shape-2-permutations) ·
[Combinations & duplicates](#shape-3-combinations-and-the-duplicate-rule) ·
[Backtracking complexity](#counting-the-cost-nodes-vs-leaves) ·
[Pruning](#pruning-the-real-skill) ·
[Backtracking → DP](#backtracking--memo--top-down-dp) ·
[Divide & conquer](#recursion-without-backtracking-divide--conquer) ·
[Recursion vs backtracking vs DP](#do-not-confuse-recursion-backtracking-and-dp) ·
[Decode the question](#question-decoding-card) ·
[Check yourself](#check-yourself) ·
[Problem set](#-problem-set--recursion--backtracking) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## A first recursion

Your phone is nearly full, and you want to know how much the `photos` folder takes up, including everything inside it.

```text
photos/             3 MB of its own files
├── trip/          10 MB
│   └── edited/     4 MB
└── family/         6 MB
```

**First attempt, with loops.** Loop over the folders inside `photos`. Inside that loop, loop over the folders inside each of those. Inside that one, another. How many loops do you need? One for each level, and you do not know how many levels there are.

Now look only at `trip`. It is a folder with some files of its own and some folders inside, which is exactly what `photos` is. So one sentence describes every folder:

> The size of a folder is the size of its own files, plus the sizes of the folders inside it.

The sentence uses "size of a folder" to explain "size of a folder". It is not going round in a circle, because each folder inside contains fewer levels of folders than the one around it, and a folder without subfolders needs no further answer. In Kotlin, the sentence is the program:

```kotlin
class Folder(val name: String, val ownMb: Int, val inside: List<Folder> = emptyList())

fun totalMb(folder: Folder): Int {
    var total = folder.ownMb
    for (child in folder.inside) {
        total += totalMb(child)          // the same function, on a smaller folder
    }
    return total
}
```

```text
totalMb(edited) = 4
totalMb(trip)   = 10 + 4      = 14
totalMb(family) = 6
totalMb(photos) = 3 + 14 + 6  = 23
```

A function that calls itself is **recursive**. Every recursion that works has two kinds of input:

- the **base case**, small enough to answer at once. Here it is a folder without subfolders, such as `edited`: the loop runs zero times and the function returns `ownMb`;
- the **recursive case**, answered by asking for the answers to smaller inputs and combining them. Here, adding them up.

One question should bother you. `totalMb(photos)` starts with `total = 3` and then calls `totalMb(trip)`, which has its *own* `total`. Why does the second not overwrite the first?

---

## The call stack and JVM stack depth

Every call gets its own small block of memory for its parameters, its local variables, and the place in the code to return to. That block is a **stack frame**. When a function calls another, the new frame goes on top of the pile and the old one waits below, untouched. When a function returns, its frame is removed, and the one below carries on from exactly where it stopped. The pile is the **call stack**. The rule is last in, first out, because the most recent call is always the first to finish.

Here is the pile while `totalMb(photos)` runs, from left to right in time. Each entry shows that call's own `total`:

```text
                          edited 4
             trip 10      trip 10      trip 14                   family 6
photos 3     photos 3     photos 3     photos 3     photos 17    photos 17    photos 23
```

It grows, shrinks, grows again and shrinks. There were four calls, but never more than three frames at one time. That is the difference between the two costs of a recursion: the time is the **work of all calls** added up, and the stack memory depends on the **longest chain of unfinished calls**, called the **depth**.

A function with only one recursive call makes the simplest picture. The *factorial* of 3 is 3 · 2 · 1 = 6, and it can be written as `factorial(n) = n * factorial(n - 1)`, with `factorial(1) = 1` as the base case:

```mermaid
sequenceDiagram
    participant mainCall as main
    participant factorialThree as factorial(3)
    participant factorialTwo as factorial(2)
    participant factorialOne as factorial(1)
    mainCall->>factorialThree: call factorial(3)
    factorialThree->>factorialTwo: call factorial(2)
    factorialTwo->>factorialOne: call factorial(1)
    factorialOne-->>factorialTwo: return 1
    factorialTwo-->>factorialThree: return 2*1 = 2
    factorialThree-->>mainCall: return 3*2 = 6
```

Read it as two journeys. On the way down (solid arrows) nothing is multiplied; each call is waiting. All the multiplying happens on the way back up (dashed arrows).

| Term | Meaning |
|------|---------|
| stack frame | one function call's private space (arguments + locals + where to return) |
| push | a call starts → a frame is added on top |
| pop | a `return` → the top frame is removed, the caller resumes |
| stack depth | how many frames are stacked *right now* (max = recursion depth) |
| stack overflow | too many frames → the JVM throws `StackOverflowError` |

### How deep can you go?

The space for the pile is fixed when a thread starts, commonly 1 MB on a 64-bit desktop JVM (the option `-Xss` changes it). How many frames fit depends on how large each one is. In a small test for this chapter (OpenJDK 21, Windows, 64-bit, 1 MB stack), a function with one `Int` parameter got about 20,000 calls deep, and one with seven parameters and a few locals about 5,000. Your numbers will differ. Use **roughly 10,000** as a planning figure, and treat it as a warning sign, not a guarantee.

So if a problem says `n = 100,000` and your recursion goes one level deeper for each item, for example along a linked list, expect a `StackOverflowError` with the usual settings, even though the idea is right. Three ways out:

- **Use a loop with your own `ArrayDeque` as the stack** (shown [below](#head-vs-tail-recursion-and-kotlins-tailrec)). It lives in ordinary memory, which is far larger.
- **Keep the depth small by design.** Halving the input each time gives a depth of about 17 for 100,000 items. Quicksort, which can split badly, recurses into the smaller part and loops over the larger one.
- **Run it on a thread with a larger stack**, which is common in programming contests:
  `Thread(null, { solve() }, "big", 1L shl 26).apply { start(); join() }`. The number is the requested size in bytes (here 64 MB); the documentation calls it a hint that a JVM may ignore.

```text
// Java note: same StackOverflowError, same order of depth.
// Python note: far worse — default recursion limit is 1000
//   (sys.setrecursionlimit raises it, but you can still crash the C stack).
//   Kotlin/JVM depth is much higher than Python's default, but still finite.
```

> 🏭 **Where this is actually used.** The stack trace in a crash report is this pile, printed from the top. A recursive bug is easy to recognise there: the same line, repeated hundreds of times.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) ·
> [Python Tutor](https://pythontutor.com/), which draws the frames as your code runs ·
> [Kotlin · ArrayDeque](https://kotlinlang.org/api/latest/jvm/stdlib/)

---

## Trust the recursion

Following every frame is useful once, to believe that it works. It is a bad way to *write* recursion, because even a small input makes dozens of calls. There is an easier way: assume that the function already works for smaller inputs, and check only one level.

Take reversing a string. Suppose somebody hands you a correct reversal of everything except the first letter. For `"abc"` they hand you `"cb"`, the reversal of `"bc"`. What is left to do? Put the first letter at the end: `"cb" + 'a' = "cba"`.

```kotlin
fun reverse(text: String): String {
    if (text.length <= 1) return text               // base case: nothing to reverse
    return reverse(text.substring(1)) + text[0]     // trust the reversal of the rest, then append the first letter
}
```

```text
reverse("abc")
  = reverse("bc") + 'a'
  = (reverse("c") + 'b') + 'a'
  = ("c" + 'b') + 'a'
  = "cb" + 'a'
  = "cba"
```

### 🧠 Why it works

Is it honest to assume the thing you are writing? Yes, if the assumption is only about *smaller* inputs. Strings of length 0 and 1 are right by the base case. Strings of length 2 use length 1, which is right. Length 3 uses length 2, which we have just checked, and so on. This argument is called **induction**: check the smallest case, check that each size follows from smaller sizes, and every size is covered, like dominoes.

So a recursive function needs three things, and there is a typical failure for each:

| Ingredient | Question to ask | Failure if missing |
|------------|-----------------|--------------------|
| **Base case** | What's the smallest input I can answer directly? | it never stops → stack overflow |
| **Recursive case** | How do I build the answer from smaller answers? | wrong result |
| **Progress toward base** | Does each call get *strictly closer* to a base case? | it never stops |

The most common bug is the third: writing `reverse(text)` instead of `reverse(text.substring(1))`.

The function is correct, but is it good? `substring(1)` copies the rest of the string at every level: `n − 1` letters, then `n − 2`, and so on, about `n²/2` in all. Recursion does not change the rule that you must count the work inside each call. For real code, use `text.reversed()`. (Both versions reverse Kotlin `Char`s. An emoji often consists of two `Char`s, which would come out in the wrong order.)

> 🏭 **Where this is actually used.** Walking folders, drawing a tree of views, and turning source code into instructions are all written this way: do your own part, and trust the calls for the parts inside.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf)

---

## Proving termination

"It gets smaller" is not quite enough. Look at this one, which is supposed to count down in twos:

```text
fun countDown(n: Int) {
    if (n == 0) return
    countDown(n - 2)
}
```

`countDown(6)` goes 6, 4, 2, 0 and stops. `countDown(5)` goes 5, 3, 1, −1, −3 and never meets 0. The number shrinks every time, but it jumps over the base case. The repair is `if (n <= 0) return`.

So check two things. Find a **measure**: a whole number, never below zero for legal inputs, that gets strictly smaller with every call. And check that the base case catches *every* input from which it cannot shrink further. A whole number cannot fall for ever without passing zero, so the recursion must end.

| Recursion | Decreasing measure | Why it reaches the base case |
|-----------|------------------------|------------------|
| `factorial(n)` | `n` | `n → n−1`, stops at 1 or below |
| `reverse(text)` | `text.length` | drops by 1 each call |
| binary search | `high − low` | about halves each call |
| merge sort | array length | halves each call |
| Fibonacci `fib(n)` | `n` | both calls use a smaller `n`; stops below 2 |
| Euclid `gcd(a, b)` ([ch. 19](19-math-and-number-theory.md#euclids-algorithm)) | `b` | the new `b` is a remainder of dividing by `b`, so it is smaller |

Some recursions have two numbers, for example `(rows left, budget left)`. Then compare them like words in a dictionary: the first number decides, and the second only breaks ties. If every call moves *earlier* in that order, it ends too, even when the budget goes up while the row count goes down. (Mathematicians call an order in which nothing can go down for ever *well-founded*.)

If you cannot name the measure, you do not yet know that your recursion stops. The searches later in this chapter have different ones: positions left to fill, letters left to match, or, for sums, the amount left. The last works only because every number is positive. With a zero in the list, the amount could stay the same for ever.

> 🏭 **Where this is actually used.** No compiler checks this for you. The same argument lies behind a limited number of retries in a network client: a counter that only goes down guarantees an end.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29)

---

## Recursion trees — reading complexity off them

So far each picture was a chain. When a function calls itself *twice*, the calls branch, and the cost can surprise you.

The **Fibonacci numbers** start 0, 1, and each later one is the sum of the two before it: 0, 1, 1, 2, 3, 5, 8, … The definition can be copied straight into code:

```kotlin
fun fib(n: Int): Long {
    if (n < 2) return n.toLong()          // fib(0) = 0, fib(1) = 1
    return fib(n - 1) + fib(n - 2)
}
```

It is short, and correct as long as the result fits into a `Long` (up to `n = 92`). But try `fib(50)`, and you will wait for about a minute, or longer on a slow machine. To see why, draw every call for `fib(5)`. This is a **recursion tree**: each box is one call, and the boxes below it are the calls it makes.

```mermaid
flowchart TD
    F5["fib(5)"] --> F4["fib(4)"]
    F5 --> F3["fib(3)"]
    F4 --> F3b["fib(3)"]
    F4 --> F2["fib(2)"]
    F3 --> F2b["fib(2)"]
    F3 --> F1["fib(1)"]
    F3b --> F2c["fib(2)"]
    F3b --> F1b["fib(1)"]
    F2 --> F1c["fib(1)"]
    F2 --> F0["fib(0)"]
    F2b --> F1d["fib(1)"]
    F2b --> F0b["fib(0)"]
    F2c --> F1e["fib(1)"]
    F2c --> F0c["fib(0)"]
```

There are 15 boxes for a number you could work out in four additions. Count what is in them: `fib(3)` twice, `fib(2)` three times, `fib(1)` five times, `fib(0)` three times. The same question is asked and fully worked out again and again. It gets worse fast:

| `n` | calls made by `fib(n)` |
|---:|---:|
| 5 | 15 |
| 10 | 177 |
| 20 | 21,891 |
| 30 | 2,692,537 |
| 40 | 331,160,281 |

**Reading the cost from the tree.** The total time is the work in every box added up. If each box does the same amount, it is the number of boxes times that amount. For `fib`, each row has at most twice as many boxes as the row above and there are `n` rows, so there are at most about 2ⁿ boxes, with one addition each: **O(2ⁿ)**. (The table shows that the true growth is somewhat slower, about 1.6 times per step, because the right branches are shorter. O is an upper limit, so O(2ⁿ) is still correct.)

**And the memory?** Not the number of boxes. Only one path from the top is unfinished at any moment, so the depth is `n` frames.

In general, if every call makes `b` calls and you can go down `d` steps from the top, the bottom row has `b^d` boxes. `b` is the **branching factor**. This formula is the reason that exponential algorithms look harmless for small inputs.

The repeats have an easy cure: write down each answer the first time, and look it up afterwards. That is called **memoisation**, and `fib(40)` then takes 79 calls instead of 331 million. It returns [later in this chapter](#backtracking--memo--top-down-dp) and is the start of [chapter 17](17-dynamic-programming.md).

**When the boxes do different amounts of work,** add up row by row. Merge sort ([chapter 08](08-sorting-and-intervals.md)) splits `n` items into two halves, sorts each and merges them. The top row merges `n` items; the next row merges two halves, again `n` items; and every row comes to about `n`. There are about log₂ n rows, so the total is **O(n log n)**.

**The recursion-tree → recurrence → Master-theorem bridge.** A divide-and-conquer
recursion that splits into `a` subproblems of size `n/b` whose combine work grows like `n^d`
obeys `T(n) = a·T(n/b) + Θ(n^d)`. The [Master
Theorem](03-complexity-analysis.md#method-2--the-master-theorem) reads the answer off
`(a, b, d)`:

| Compare | Result | Example |
|---------|--------|---------|
| `d > log_b a` | `O(n^d)` — combine dominates | — |
| `d = log_b a` | `O(n^d log n)` | merge sort `a=2,b=2,d=1` → `O(n log n)` |
| `d < log_b a` | `O(n^{log_b a})` — leaves dominate | Karatsuba `a=3,b=2,d=1` → `O(n^{1.585})` |

In words: `a` is how many smaller calls each call makes, `n/b` is how large they are, and `d` describes the work of combining. If combining is the larger part, the top row dominates; if the boxes multiply faster than they shrink, the bottom row dominates; if the two balance, every row costs the same and you get the extra log. (Karatsuba is a way to multiply large numbers with three half-size multiplications instead of four.) The full treatment is in
[03 · Complexity Analysis](03-complexity-analysis.md#5-recursive-complexity-trees-and-the-master-theorem).

> 🏭 **Where this is actually used.** This is how you cost a recursive function before you write it, and how you explain to a reviewer why a harmless-looking one hangs on real data.

> 📖 **Go deeper:** [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) ·
> [Master Theorem](03-complexity-analysis.md#method-2--the-master-theorem) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf)

### Check the first part

Try these on paper before opening the answers.

1. Two functions differ in one line. What does each print for `n = 3`?

   ```text
   fun a(n: Int) { if (n == 0) return; print(n); a(n - 1) }
   fun b(n: Int) { if (n == 0) return; b(n - 1); print(n) }
   ```
2. A folder has 1,000 folders directly inside it, and none of those has anything inside. How many calls does `totalMb` make, and how deep does the stack get?
3. `fun sumTo(n: Int): Int = if (n == 1) 1 else n + sumTo(n - 1)`. Which inputs break it?
4. Write `power(base, exponent)` with one multiplication per level. Then find a version that needs only about log₂(exponent) levels. (Hint: `x⁸ = (x⁴)²`.)

<details>
<summary><b>Answers</b></summary>

1. `a` prints `321`: it prints on the way down. `b` prints `123`: it prints on the way back up, so the deepest call prints first. Moving one line across the recursive call reverses the order. This is the difference between preorder and postorder in chapter 11.
2. 1,001 calls, and a depth of only 2. The children are measured one after another, and each frame is gone before the next arrives. Many calls do not mean a deep stack.
3. Every `n` below 1. For `n = 0` the next call is −1, then −2, and 1 is never met. In addition, a large `n` such as 100,000 may overflow the stack, and from 65,536 on the sum does not fit in an `Int`.
4. The slow version uses `x^n = x · x^(n−1)`, so `n` levels. The fast one halves the exponent:

```kotlin
fun power(base: Long, exponent: Int): Long {
    require(exponent >= 0)
    if (exponent == 0) return 1L
    val half = power(base, exponent / 2)                    // one call, stored: do not call it twice
    return if (exponent % 2 == 0) half * half else half * half * base
}
```

`power(3, 5)`: `half = power(3, 2) = 9`, and 5 is odd, so 9 · 9 · 3 = 243. If you wrote `power(base, exponent / 2) * power(base, exponent / 2)`, every level would branch in two, and the tree would again have about `exponent` boxes. Large results overflow `Long`; [chapter 19](19-math-and-number-theory.md#modular-arithmetic) deals with that.
</details>

**If you came from the README's path, stop here and read [11 · Trees](11-trees-and-bst.md).** You can now write a function that trusts itself on smaller inputs, say why it stops, and estimate its cost. The rest of the chapter uses the same idea to *search*, and it assumes the words "tree" and "depth-first" from chapters 11 and 13.

---

## Head vs tail recursion, and Kotlin's `tailrec`

*Second reading.* Look again at `n * factorial(n - 1)`. The multiplication must wait for the call, so the frame has to stay. What if nothing had to wait?

Carry the product along instead of leaving it for the way back. `loop(5, 1)` calls `loop(4, 5)`, which calls `loop(3, 20)`, then `loop(2, 60)`, then `loop(1, 120)`, which returns 120. When the last call returns, every earlier one only passes the answer on. Its frame holds nothing that is still needed.

A call in that position, the very last thing a function does, is a **tail call**. If you mark the function `tailrec`, the Kotlin compiler replaces the call by "change the parameters and jump back to the top". That is a loop, and it needs one frame instead of `n`. (Recursion with work left to do afterwards is sometimes called *head* recursion, though usage varies.)

```kotlin
import java.math.BigInteger

// Long is exact only through 20!; reject negative or overflowing inputs.
fun factorialHeadRecursive(inputNumber: Int): Long {
    require(inputNumber in 0..20)
    return if (inputNumber <= 1) 1L else inputNumber.toLong() * factorialHeadRecursive(inputNumber - 1)  // multiply waits after return
}

fun factorialTailRecursive(inputNumber: Int): Long {
    require(inputNumber in 0..20)
    tailrec fun loop(currentNumber: Int, accumulator: Long): Long =
        if (currentNumber <= 1) accumulator else loop(currentNumber - 1, accumulator * currentNumber)    // final operation → compiler loops it
    return loop(inputNumber, 1L)
}

// Use arbitrary precision when the input may exceed 20.
fun factorialBigInteger(inputNumber: Int): BigInteger {
    require(inputNumber >= 0)
    var result = BigInteger.ONE
    for (factor in 2..inputNumber) result *= BigInteger.valueOf(factor.toLong())
    return result
}
```

**What `tailrec` cannot do.** The call must be the last operation, and it must call the *same* function:

- `inputNumber * factorialHeadRecursive(inputNumber - 1)` does not qualify, because the multiplication is still waiting.
- Two functions that call each other (**mutual recursion**) do not qualify.
- A call inside `try`/`catch`/`finally` does not qualify, because the handler may still have to run. Nor does a function that can be overridden (`open`).
- A function that calls itself *twice*, as in a tree walk, cannot be saved this way: only one of the calls can be last.

If the call does not qualify, you get a compiler **warning**, not an error, and ordinary recursion that can still overflow. Do not ignore that warning.

**Converting recursion to iteration with an explicit stack** is the general way out when the recursion may get too deep. Keep the unfinished work in your own list. This is depth-first search on a graph ([chapter 13](13-graphs-fundamentals.md#depth-first-search-dfs)):

```kotlin
// Iterative DFS — replaces recursion with an ArrayDeque acting as the call stack.
fun depthFirstSearchIterative(startNode: Int, adjacency: Array<MutableList<Int>>): List<Int> {
    require(startNode in adjacency.indices)
    val visited = BooleanArray(adjacency.size)
    val order = mutableListOf<Int>()
    val stack = ArrayDeque<Int>()
    stack.addLast(startNode)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()               // pop = "return into" this frame
        if (visited[node]) continue
        visited[node] = true; order.add(node)
        for (neighbour in adjacency[node].asReversed()) stack.addLast(neighbour)  // push children
    }
    return order
}
```

Any recursion can be converted, because your stack holds what the frames held. Here a node number is enough, since nothing is left to do after the children. If there *is* work after the children, as in postorder, each entry must also say how far that node has got. The memory is not saved; it moves to the heap (ordinary object memory), which is far larger than the call stack.

> 🏭 **Where this is actually used.** Garbage collectors follow references between objects with an explicit work list, because a long linked list in the program would otherwise overflow the collector's own stack.

> 📖 **Go deeper:** [Kotlin documentation](https://kotlinlang.org/docs/home.html) ·
> [Kotlin · ArrayDeque](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [13 · Graphs · DFS](13-graphs-fundamentals.md#depth-first-search-dfs)

---

## A first search: packing a bag

You are going on a day trip and may take a map, a torch and a rope: any of them, all of them, or none. List every possible bag.

**First attempt, with loops.** One loop for each item, each trying "leave it" and "take it": three nested loops, 2 · 2 · 2 = 8 bags. For five items you need five loops, and you cannot write a number of loops that is only known when the program runs. This is the folder problem again, and the answer is the same: let one *call* decide about one item, and let the next call decide about the rest.

```kotlin
fun everyBag(items: List<String>, index: Int = 0, bag: List<String> = emptyList()): List<List<String>> {
    if (index == items.size) return listOf(bag)               // every item has been decided
    return everyBag(items, index + 1, bag) +                  // leave items[index]
           everyBag(items, index + 1, bag + items[index])     // take it
}
```

With just `[map, torch]` the calls form this tree. Each level decides one item, and each path from the top to the bottom is one bag:

```text
                         []
             leave map /    \ take map
                     []      [map]
     leave torch /  \ take    /  \
               []  [torch] [map]  [map, torch]
```

The function is correct, because every bag is a unique list of take/leave decisions, and every such list is one path. **What is wasted?** `bag + items[index]` builds a new list every time, although the new bag differs from the old one by a single item.

In real life you have one bag. You put the torch in, look at everything that can follow, take the torch out, and look at everything that can follow without it. Do the same with one shared list:

```kotlin
fun everyBagOneList(items: List<String>): List<List<String>> {
    val results = mutableListOf<List<String>>()
    val bag = mutableListOf<String>()
    fun decide(index: Int) {
        if (index == items.size) {
            results.add(bag.toList())                 // a copy: the bag itself will change
            return
        }
        decide(index + 1)                             // leave the item
        bag.add(items[index])                         // take it ...
        decide(index + 1)                             // ... look at everything that can follow ...
        bag.removeAt(bag.lastIndex)                   // ... and put it back
    }
    decide(0)
    return results
}
```

Follow the one bag while the call tree is walked from left to right:

| Step | What happens | `bag` | Recorded |
|---:|---|---|---|
| 1 | leave map, leave torch | `[]` | `[]` |
| 2 | put torch in | `[torch]` | `[torch]` |
| 3 | take torch out; map is decided too, go back up | `[]` | |
| 4 | put map in, leave torch | `[map]` | `[map]` |
| 5 | put torch in | `[map, torch]` | `[map, torch]` |
| 6 | take torch out, take map out | `[]` | |

Two lines are easy to forget, and the results show which one is missing:

- **Without `removeAt`** the torch from step 2 is still there in step 4. The result is `[[], [torch], [torch, map], [torch, map, torch]]`.
- **Without `toList()`** the results hold four references to the *same* list, and at the end that list is empty: `[[], [], [], []]`.

This way of searching is **backtracking**: make a choice, explore what follows, undo the choice, and make the next one. It is depth-first search on a tree that is never stored anywhere. The recursion creates each node when it arrives and forgets it when it leaves.

(Why `removeAt(bag.lastIndex)` and not `removeLast()`? On a `MutableList`, `removeLast()` compiled against JDK 21, or against the Android 15 SDK, can resolve to a new Java method that older devices do not have, and the app crashes there. On `ArrayDeque` it is safe, because that is Kotlin's own class.)

---

## The universal backtracking template

The bag had two choices at every level. Other problems offer other choices: which person stands next, which column gets the queen, which letter comes now. The skeleton stays the same:

1. **Choose** one of the options and change the shared state.
2. **Explore** by calling the function for the next decision.
3. **Un-choose**: undo the change, so that the next option starts from the same state.

### 🧠 Why it works

Every complete candidate is a path from the root of a tree of decisions to a leaf, and the depth-first walk visits every path. The part that needs care is the shared state. The rule that keeps it right is an invariant:

> **When a call returns, the shared state is exactly as it was when the call began.**

If every call keeps this promise, each option starts from a clean state, and the branches cannot disturb each other. Note that it covers *everything* you change: the list, a `used` array, marks on a board. It also covers every way out, so an early `return true` must undo first if someone will still use the state.

```mermaid
flowchart TD
    Root["empty (nothing chosen)"] --> chooseOne["choose 1"]
    Root --> chooseTwo["choose 2"]
    Root --> chooseThree["choose 3"]
    chooseOne --> oneTwo["1,2"]
    chooseOne --> oneThree["1,3"]
    oneTwo --> oneTwoThree["1,2,3"]
    chooseTwo --> twoThree["2,3"]
    style Root fill:#eef
```

| Template step | What it does | Concretely |
|---------------|--------------|------------|
| **choose** | apply one option to the state | `current.add(choice)` / place a queen |
| **explore** | recurse to decide the *next* position | `backtrack(next)` |
| **un-choose** | undo the option (restore the invariant) | `current.removeAt(last)` / lift the queen |
| **base case** | a complete solution (or dead end) | record a copy, or return |

**The skeleton in Kotlin.** It is a sketch, not a
compilable function: `X`, `State`, `Choice`, `Solution`, `isComplete`,
`choicesFor`, `isValid`, `advance`, and `initialState` are filled in per problem
(see the three shapes below).

```kotlin
// Sketch — placeholders, not declared types/helpers. Fill them per problem.
// fun solve(input: X): List<Solution> {
//     val results = mutableListOf<Solution>()
//     val current = mutableListOf<Choice>()       // partial solution (shared buffer)
//
//     fun backtrack(state: State) {
//         if (isComplete(state)) {                 // ── base case
//             results.add(current.toList())        //    record a COPY
//             return
//         }
//         for (choice in choicesFor(state)) {      // ── the choice set
//             if (!isValid(choice, state)) continue  // ── PRUNING (skip a hopeless option)
//             current.add(choice)                  // ── choose
//             backtrack(advance(state, choice))    // ── explore
//             current.removeAt(current.size - 1)   // ── un-choose
//         }
//     }
//
//     backtrack(initialState(input))
//     return results
// }
```

Subsets, permutations, combinations, N-Queens, Sudoku, word search and generating parentheses all fill in the same three blanks: what are the **choices** here, which of them can be **skipped**, and when is a candidate **complete**? The next three sections answer them for the three shapes from which most others are built.

> 🏭 **Where this is actually used.** Puzzle and timetable solvers, tools that generate test cases or configurations, and the matching inside many regular-expression engines, which is why a badly written pattern can hang a server.

> 📖 **Go deeper:** [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Shape 1: Subsets

**The task:** list every subset of a set of numbers. That is the bag problem, so you can already solve it with take-or-leave. The version below asks a different question at each level: *which element do I add next?* It is worth learning because combinations and sums use it as well.

From `[]` you may add 1, 2 or 3. After adding 2, you may add only 3. Looking back at 1 would build `[2, 1]`, which is the same subset as `[1, 2]`. So each call gets a `start` index and only looks forward.

```text
[]
├── [1]
│   ├── [1,2]
│   │   └── [1,2,3]
│   └── [1,3]
├── [2]
│   └── [2,3]
└── [3]
```

Every node of this tree is a subset, not only the leaves, so record on arrival. There are 8 nodes for the 8 subsets of three elements. Take-or-leave needs 15 calls for the same result, with the subsets only at the bottom.

### 🧠 Why it works

Write the elements of a subset in index order. That gives one sequence of increasing indices, and the tree has exactly one path for it. So each subset appears, and appears once. There are 2ⁿ of them, because each of the `n` elements is either in or out.

The second function below needs no recursion. It counts from 0 to 2ⁿ − 1 and reads each number in binary: bit `i` says whether element `i` is in. With three elements, 5 is `101` in binary, meaning elements 0 and 2. Bits are explained in [chapter 18](18-bit-manipulation.md); skip it until then if they are new to you.

```kotlin
// (a) Backtracking: every node on the path IS a valid subset, so record at entry.
fun subsets(numbers: IntArray): List<List<Int>> {
    val result = mutableListOf<List<Int>>()
    val current = mutableListOf<Int>()                  // partial subset (shared buffer)
    fun backtrack(start: Int) {
        result.add(current.toList())                    // record the current subset (a copy)
        for (index in start until numbers.size) {       // choose the next element to include
            current.add(numbers[index])                 // choose
            backtrack(index + 1)                        // explore (index + 1: never reuse earlier indices)
            current.removeAt(current.size - 1)          // un-choose
        }
    }
    backtrack(0)
    return result
}

// (b) Bitmask: subsetMask's bitIndex-th bit = "is numbers[bitIndex] in this subset?"  No recursion.
fun subsetsBitmask(numbers: IntArray): List<List<Int>> {
    val itemCount = numbers.size
    require(itemCount <= 30)                             // 1 shl 31 is negative, 1 shl 32 is 1 again
    return (0 until (1 shl itemCount)).map { subsetMask ->
        (0 until itemCount)
            .filter { bitIndex -> (subsetMask shr bitIndex) and 1 == 1 }
            .map { bitIndex -> numbers[bitIndex] }
    }
}
```

**Dry run** on `numbers = [1, 2]` (backtracking version — every node records `current`):

```text
backtrack(start=0)  current=[]
  record []                            → result = [[]]
  index=0: choose numbers[0]=1  current=[1]
    backtrack(start=1)  current=[1]
      record [1]                       → result = [[], [1]]
      index=1: choose numbers[1]=2  current=[1,2]
        backtrack(start=2)  current=[1,2]
          record [1,2]                 → result = [[], [1], [1,2]]
          loop empty (start == numbers.size)
        un-choose 2  current=[1]
    un-choose 1  current=[]
  index=1: choose numbers[1]=2  current=[2]
    backtrack(start=2)  current=[2]
      record [2]                       → result = [[], [1], [1,2], [2]]
      loop empty
    un-choose 2  current=[]

return [[], [1], [1,2], [2]]  ✓
```

**⏱️ Complexity** — **O(n · 2ⁿ)** time: `2ⁿ` subsets, each costing up to O(n) to
copy. **Space O(n)** for the recursion and `current`, not counting the output.

**🎯 How to recognise it** — "all subsets / the power set", "all combinations of
choices", `2ⁿ` result count, "each element in or out".

### Subsets with duplicates

For `[1, 2, 2]` the code above returns 8 lists, and two of them, `[2]` and `[1, 2]`, appear twice, once with each 2. Putting the results into a `HashSet` would repair it, after the work of building and comparing every duplicate. A single extra line avoids building them: sort the array and skip a value equal to the one *just tried at the same level*. Why that is safe is explained in [the duplicate rule](#the-duplicate-rule-and-why-it-works), and [worked problem 1](#-worked-1-subsets-ii-90-) has the code and a trace.

> 🏭 **Where this is actually used.** Testing every combination of optional feature flags. With 5 flags that is 32 test runs; with 20 it is over a million, which is why teams test pairs of flags instead.

> 📖 **Go deeper:** [78 · Subsets](https://leetcode.com/problems/subsets/) ·
> [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Shape 2: Permutations

**The task:** list every order of `n` different people for a photo.

**The slow way** fills each place with any of the `n` people and throws away the lines in which somebody stands twice. For 8 people that is 8⁸ ≈ 16.8 million lines, to keep 8! = 40,320. (`n!`, *n factorial*, is `n · (n−1) · … · 1`.) Nearly all the work is on lines that were already wrong at the second or third place.

**The idea** is not to make the wrong lines at all. Keep a note of who is already standing, and offer only the others. Then the first place has `n` options, the second `n − 1`, and so on, so exactly `n!` leaves are reached. The note is a `used` array. It is part of the shared state, so it must be undone too.

Compare this with subsets. There, looking only forward was right, because order did not matter. Here `[2, 1]` differs from `[1, 2]`, so every level must look at *all* the elements, and `used` prevents repeats.

```mermaid
flowchart TD
    emptyRoot["empty"] --> startsWithOne["1..."] --> oneTwo["1,2"] --> oneTwoThree["1,2,3"]
    startsWithOne --> oneThree["1,3"] --> oneThreeTwo["1,3,2"]
    emptyRoot --> startsWithTwo["2..."]
    emptyRoot --> startsWithThree["3..."]
```

There are two common ways to write it. The first keeps `used`. The second needs no extra array: the front of `numbers` holds the elements already placed, the back holds those still free, and placing one means swapping it into the next position.

```kotlin
// (a) used[] array — sort a copy so emitted distinct-value permutations are lexicographic.
fun permute(numbers: IntArray): List<List<Int>> {
    val values = numbers.sortedArray()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    val used = BooleanArray(values.size)
    fun backtrack() {
        if (current.size == values.size) { result.add(current.toList()); return }  // base: full length
        for (valueIndex in values.indices) {
            if (used[valueIndex]) continue                         // skip already-placed elements
            used[valueIndex] = true; current.add(values[valueIndex])  // choose
            backtrack()                                            // explore
            current.removeAt(current.size - 1); used[valueIndex] = false  // un-choose
        }
    }
    backtrack(); return result
}

// (b) Swap-in-place — no used[] or current; partition numbers into [fixed prefix | rest].
fun permuteSwap(numbers: IntArray): List<List<Int>> {
    val result = mutableListOf<List<Int>>()
    fun backtrack(fixedCount: Int) {                          // positions 0..fixedCount-1 are fixed
        if (fixedCount == numbers.size) { result.add(numbers.toList()); return }
        for (swapIndex in fixedCount until numbers.size) {
            numbers[fixedCount] = numbers[swapIndex].also { numbers[swapIndex] = numbers[fixedCount] }   // choose: swap swapIndex into position fixedCount
            backtrack(fixedCount + 1)                               // explore
            numbers[fixedCount] = numbers[swapIndex].also { numbers[swapIndex] = numbers[fixedCount] }   // un-choose: swap back
        }
    }
    backtrack(0); return result
}
```

A trace of the `used[]` version on three elements is in [worked problem 2](#-worked-2-permutations-46-).

**The two versions return different orders.** The first sorts and scans from left to right, so for `[1,2,3]` the results come out as you would list them by hand: 123, 132, 213, … The swap version disturbs the back part, and gives 321 before 312. Both contain the same `n!` permutations. If the question asks for sorted output, use the first.

**⏱️ Complexity** — **O(n · n!)** time (`n!` permutations, O(n) to copy each),
**O(n)** extra space.

**🎯 How to recognise it** — "all orderings / arrangements", "all permutations",
`n!` result count, position matters.

### Permutations with duplicates (47)

Take `[1, 1, 2]` and call the two ones `1a` and `1b`. The plain method lists six orders, but `1a 1b 2` and `1b 1a 2` look the same, and so do the others in pairs: three different results, each found twice.

To keep one of each pair, make a rule about the order of the copies: **`1b` may be placed only after `1a`.** Any result can be labelled in just one way that obeys the rule, so each result survives exactly once. In code, after sorting, a copy is skipped while its left twin is still unused:

```kotlin
fun permuteUnique(numbers: IntArray): List<List<Int>> {
    numbers.sort()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    val used = BooleanArray(numbers.size)
    fun backtrack() {
        if (current.size == numbers.size) { result.add(current.toList()); return }
        for (valueIndex in numbers.indices) {
            if (used[valueIndex]) continue
            if (valueIndex > 0 && numbers[valueIndex] == numbers[valueIndex - 1] && !used[valueIndex - 1]) continue  // ← key dedup line
            used[valueIndex] = true; current.add(numbers[valueIndex])     // choose
            backtrack()                                                   // explore
            current.removeAt(current.size - 1); used[valueIndex] = false  // un-choose
        }
    }
    backtrack(); return result
}
```

At the top level for `[1a, 1b, 2]`: `1a` is allowed; `1b` is skipped, because `1a` is unused; `2` is allowed. Below `1a`, `1b` is allowed, because its twin is already placed. The results are `[1,1,2]`, `[1,2,1]`, `[2,1,1]`.

> 🏭 **Where this is actually used.** Seating plans and the order of jobs on a machine, for small `n`. With 12 items there are 479 million orders, so real planners add pruning or settle for a good answer instead of the best.

> 📖 **Go deeper:** [46 · Permutations](https://leetcode.com/problems/permutations/) ·
> [CSES · Introductory Problems](https://cses.fi/problemset/) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Shape 3: Combinations and the duplicate rule

**The task:** choose `k` of the numbers 1 to `n`, where order does not matter. Think of choosing two toppings from a menu of three: olives and mushrooms is the same pizza as mushrooms and olives.

**The slow way** runs the permutation code for `k` places and removes the repeats. Each combination then turns up `k!` times. For 5 out of 10 that is 30,240 arrangements for 252 combinations, 120 times too many.

**The idea** is to accept each combination in one order only, the increasing one. After picking 3, look only at 4 and above. That is the `start` index from subsets, with a fixed size as the finish line.

A second saving comes for free. With `n = 3` and `k = 2`, there is no point in starting with 3, because nothing is left to go with it. If `k − current.size` more numbers are needed, the next one can be at most `n − (needed) + 1`.

```kotlin
// Combinations of combinationSize from 1..maxNumber (LeetCode 77).
fun combine(maxNumber: Int, combinationSize: Int): List<List<Int>> {
    require(maxNumber >= 0 && combinationSize in 0..maxNumber)
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(startNumber: Int) {
        if (current.size == combinationSize) { result.add(current.toList()); return }
        // Pruning: stop if not enough numbers remain to reach combinationSize.
        for (nextNumber in startNumber..maxNumber - (combinationSize - current.size) + 1) {
            current.add(nextNumber)                          // choose
            backtrack(nextNumber + 1)                        // explore
            current.removeAt(current.size - 1)               // un-choose
        }
    }
    backtrack(1); return result
}
```

**Dry run** on `maxNumber = 3`, `combinationSize = 2`:

```text
backtrack(startNumber=1)  current=[]
  current.size != 2; nextNumber in 1..3-(2-0)+1 = 1..2
  nextNumber=1: choose 1  current=[1]
    backtrack(startNumber=2)  current=[1]
      nextNumber in 2..3-(2-1)+1 = 2..3
      nextNumber=2: choose 2  current=[1,2]
        backtrack(startNumber=3)  current.size==combinationSize → record [1,2]
        un-choose 2  current=[1]
      nextNumber=3: choose 3  current=[1,3]
        backtrack(startNumber=4)  record [1,3]
        un-choose 3  current=[1]
    un-choose 1  current=[]
  nextNumber=2: choose 2  current=[2]
    backtrack(startNumber=3)  current=[2]
      nextNumber in 3..3-(2-1)+1 = 3..3
      nextNumber=3: choose 3  current=[2,3]
        backtrack(startNumber=4)  record [2,3]
        un-choose 3  current=[2]
    un-choose 2  current=[]
  nextNumber=3 is outside 1..2 — not enough numbers remain to reach combinationSize=2, so pruned

return [[1,2], [1,3], [2,3]]  ✓
```

### The duplicate rule, and *why* it works

When the input contains equal values, both subsets and combinations produce repeats. The repair, for a **sorted** array, is one line inside the loop:

> **`if (index > start && numbers[index] == numbers[index - 1]) continue`** — at one level,
> skip a value equal to the one you *just tried at this same level*.

It looks as if it could also delete good answers such as `[2, 2]`. It does not, and interviewers like to ask why.

### 🧠 Why it works

Take `numbers = [1, 2, 2]`, with 1 already chosen, so `start = 1`. Two options remain for the next place, `numbers[1] = 2` and `numbers[2] = 2`:

```mermaid
flowchart TD
    levelNode["level, start=1, candidates: numbers(1)=2, numbers(2)=2"]
    levelNode -->|"index=1: pick numbers(1)=2"| firstCopyBranch["subtree explores (..,2) then recurses into numbers(2)"]
    levelNode -->|"index=2: pick numbers(2)=2 (index>start, equal to previous)"| secondCopyBranch["outputs already covered by first subtree -> SKIP"]
    style secondCopyBranch fill:#fdd
```

- After the first 2, the call below can still use the second 2. So this branch produces `[1,2]` and `[1,2,2]`.
- After the second 2, nothing is left. This branch would produce only `[1,2]`, which we already have.

In general, the first copy has at least as many elements after it as any later copy. So everything that a later copy could start, the first copy has started already. Skipping the later ones loses nothing.

And `[1, 2, 2]` itself? There the second 2 is chosen one level *deeper*, with `start = 2` and `index = 2`. Since `index > start` is false, it is not skipped. The rule limits brothers and sisters in the tree, not parents and children.

**Two mistakes to avoid:**

- The check is `index > start`, **not** `index > 0`. With `index > 0`, the second 2 would be skipped at every level, and `[2, 2]` could never be built.
- The array must be **sorted**, so that equal values are neighbours. On `[2, 1, 2]` the comparison never sees the two 2s side by side.

This exact pattern deduplicates **Subsets II (90)**, **Combination Sum II (40)**,
and, with the `!used[valueIndex - 1]` test in place of `index > start`, **Permutations II (47)**.

> 🏭 **Where this is actually used.** Choosing which `k` of `n` servers to take out in a failure test, or which pairs of settings to test together. Wherever order does not matter, use the start index.

> 📖 **Go deeper:** [77 · Combinations](https://leetcode.com/problems/combinations/) ·
> [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [NeetCode · Backtracking](https://neetcode.io/practice)

---

## Counting the cost: nodes vs leaves

The cost is, as before, the work in all the nodes of the tree. If every inner node has two or more children, more than half of all nodes are leaves. So if an inner node does no more work than a leaf, you can count the leaves, multiply by the work at a leaf, and be right up to a constant factor. When many paths die early, or are long and thin, or the inner nodes do the hard work, count those too.

| Problem | # nodes / leaves | Work per leaf | Total |
|---------|------------------|---------------|-------|
| [Subsets](https://leetcode.com/problems/subsets/) | `2ⁿ` subsets | O(n) to copy | **O(n · 2ⁿ)** |
| [Permutations](https://leetcode.com/problems/permutations/) | `n!` permutations | O(n) to copy | **O(n · n!)** |
| **Combinations** `C(n,k)` | `C(n,k)` | O(k) to copy | O(k · C(n,k)) for `k ≥ 1` |
| [N-Queens](https://leetcode.com/problems/n-queens/) | at most about `n!` (in practice far below) | O(n²) to write one board | O(n·V + S·n²) for `V` calls and `S` solutions, since each call looks at `n` squares |
| [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | `Cₙ` (Catalan) ≈ `4ⁿ/n^1.5` | O(n) | O(n · Cₙ) |

`C(n, k)`, read "n choose k", is the number of ways to pick `k` of `n` things; C(10, 5) = 252. The **Catalan numbers** 1, 2, 5, 14, 42, … count, among other things, the correct ways to write `n` pairs of brackets. Both are explained in [chapter 19](19-math-and-number-theory.md#combinatorics).

**Where does the factor `n` come from?** From `current.toList()`. Each of the 2ⁿ results is copied, and a copy costs up to `n` steps. If you only *count* the subsets, the factor disappears. Interviewers notice when it is forgotten.

**Can it be faster?** Not if you must return the list: writing 2ⁿ results takes at least 2ⁿ steps. When an interviewer says "make it faster", they mean one of two things. Either visit fewer hopeless nodes, which is the next section, or notice that the question asks only for a number or a yes/no, so nothing needs to be listed. That is the section after it.

**Reading the limits.** If you must try all subsets, `n` up to about 20 is comfortable (a million). For all orders, `n` up to about 10 (3.6 million). A problem that says "find all" with `n = 100` does not want you to list them, or has very few answers and expects strong pruning.

> 📖 **Go deeper:** [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) ·
> [03 · Complexity Analysis](03-complexity-analysis.md#5-recursive-complexity-trees-and-the-master-theorem)

---

## Pruning: the real skill

Eight queens must stand on a chessboard so that none attacks another. (A queen attacks along her row, her column and both diagonals.) How much work is it to find every arrangement?

| Method | Boards built (complete ones; in the last row, also partial ones) |
|---|---:|
| any 8 of the 64 squares | 4,426,165,368 |
| one queen in each row, then check | 16,777,216 |
| one per row, all in different columns, then check diagonals | 40,320 |
| one per row, **checking after every queen** | 2,057 |

(In the last row, the squares that are tested and refused are not counted; each call tests eight.) The last line is the same search as the ones above it. The only difference is *when* it gives up. If the first two queens attack each other, no way of placing the other six can repair that, so the whole subtree under them is skipped with one test. That is **pruning**: cutting a branch as soon as you can prove that nothing useful is below it.

Two things decide whether a prune is good.

- **It must be sound.** It may never cut a branch that contains an answer. Before you write a prune, finish this sentence: "everything below here is useless *because* …". If you cannot, you have a guess, not a prune.
- **It should act high in the tree.** Cutting a branch at the second level removes far more than cutting at the seventh. Much of the skill lies in arranging the search so that problems show up early.

**The five pruning tools, in order of how often they matter:**

| Prune type | Idea | Example |
|-----------|------|---------|
| **Feasibility** | the partial solution already breaks a rule | N-Queens: this column or diagonal is attacked → skip |
| **Bound** | even the best possible completion is not good enough | combination sum: already above the target; or: this route is already longer than the best complete one |
| **Duplicate / symmetry** | don't explore mirror-image branches | the `index > start && numbers[index] == numbers[index - 1]` rule; N-Queens first-row halving |
| **Ordering** | make the most restricted decision first, to fail early | Sudoku: fill the cell with the fewest candidates next |
| **Precomputation** | prepare a table so that each test is cheap | palindrome partition: a table of which substrings are palindromes |

**A bound: combination sum.** List the ways to reach 7 with the numbers 2, 3, 6, 7, each as often as you like. When 1 is left and the smallest number is 2, trying 2 is pointless, and so is every number after it, because the list is sorted. So the loop can stop at the first number that is too large:

```text
if (candidates[candidateIndex] > remainingSum) break
```

Here that means 10 calls instead of 28. For the target 40 with 2, 3, 5, 7, 11, 13 it is 2,089 instead of 5,057. (The slower version makes each call and lets it discover that the remaining sum is negative.) The full code is in [worked problem 3](#-worked-3-combination-sum-39-). Why is it sound? All numbers are positive, so a sum that is too large can never come back down. With negative numbers that argument is gone: a sum above the target could still come back down. And with a zero, which may be used without limit, the search would never end.

**Symmetry and order: matchsticks.** Can these 15 sticks form a square, using all of them: 5, 5, 5, 5, 16, 4, 4, 4, 4, 4, 3, 3, 3, 3, 4? The total is 72, so each side must be 18. Put each stick into one of the four sides in turn, and measure how many calls it takes to find out that the answer is *no*:

| Prunes in use | Calls |
|---|---:|
| never let a side go above 18 | 546,505 |
| also place the longest sticks first | 437,369 |
| also skip a side whose length equals an earlier side's | 3,795 |

The last one is a **symmetry** prune. While all four sides are empty, putting the first stick into side 1 or side 3 gives the same square, turned round. The four subtrees are copies of each other, so one is enough. Placing the longest first helped only a little on this impossible set; on a set that *does* have an answer it often helps a great deal, since large pieces have few places to go. Measure rather than believe a rule.

**Hardest decision first.** Sometimes you can choose *which* decision comes next, not only which value it gets. In Sudoku, one empty cell may have seven possible digits and another only one. Fill the second: it needs no guess. A cell with *no* possible digit shows that an earlier guess was wrong, and you want to see that now, not forty cells later. The name for this is *minimum remaining values* (MRV), or most-constrained-variable.

> 🏭 **Where this is actually used.** Chess engines give up on a line of play once a better alternative is known. *SAT solvers*, programs that decide whether a set of true/false conditions can all hold, handle problems with many thousands of variables because they learn from each dead end which combinations to avoid later. For real timetables, use such a solver rather than your own search.

> 📖 **Go deeper:** [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) ·
> [37 · Sudoku Solver](https://leetcode.com/problems/sudoku-solver/)

---

## Backtracking + memo = top-down DP

Pruning helps when a branch is hopeless. There is another kind of waste: two branches that are both fine, but lead to the *same* remaining problem.

**The problem.** Given a text and a list of words, can the text be cut into words from the list? `"leetcode"` with `{leet, code}` can. Backtracking tries every first word that fits, and asks the same question about the rest of the text.

Take the text `aaab` with the words `a`, `aa` and `aaa`. No word contains `b`, so the answer is no, but look at how the search finds out. Each box is "can the text from this index on be cut?":

```mermaid
flowchart TD
    A0["from 0"] -->|a| A1["from 1"]
    A0 -->|aa| A2["from 2"]
    A0 -->|aaa| A3["from 3"]
    A1 -->|a| B2["from 2"]
    A1 -->|aa| B3["from 3"]
    A2 -->|a| C3["from 3"]
    B2 -->|a| D3["from 3"]
```

"From 3" is asked four times, and each time the whole search below it runs again. With twenty letters `a` before the `b`, it is 266,079 calls. But there are only 21 different questions, one for each starting index.

Does it matter *how* we got to index 3? Whether by `a`+`aa`, by `aa`+`a` or by `aaa`, the rest of the text is the same, so the answer is the same. Then ask once, write the answer down, and look it up later. That brings the 266,079 calls down to 21 searches.

> **The test:** does the rest of the search depend only on a small description of where you are (an index, an amount left, a set of used items), and not on the path that led there? Then store one answer for each description. The description is called the **state**, and backtracking with stored answers is **top-down dynamic programming (DP)**.

```mermaid
flowchart LR
    backtrackingNode["Backtracking<br/>(explore every path)"] -->|"states repeat?"| stateDecision{"Answer depends<br/>only on state?"}
    stateDecision -->|Yes| cacheNode["Add a cache keyed on state<br/>= TOP-DOWN DYNAMIC PROGRAMMING"]
    stateDecision -->|No| noCacheNode["Stay backtracking<br/>(need every path, e.g. list all solutions)"]
```

**Word Break with a cache.** The state is `startIndex`, and the only additions to the plain search are the lines that read and write `segmentationCache`:

```kotlin
fun wordBreak(text: String, wordDictionary: List<String>): Boolean {
    val words = wordDictionary.toHashSet()
    val segmentationCache = HashMap<Int, Boolean>()              // state = startIndex
    fun canBreak(startIndex: Int): Boolean {
        if (startIndex == text.length) return true              // consumed everything
        segmentationCache[startIndex]?.let { cachedResult -> return cachedResult }  // ← segmentationCache lookup
        for (endIndex in startIndex + 1..text.length) {
            if (text.substring(startIndex, endIndex) in words && canBreak(endIndex)) {
                segmentationCache[startIndex] = true; return true
            }
        }
        segmentationCache[startIndex] = false; return false
    }
    return canBreak(0)
}
```

**What it costs.** There are `n + 1` states. Each tries up to `n` cut positions, so there are at most about n² cuts, and `substring` copies up to `n` characters for each. That makes **O(n³)** in the worst case, down from exponential. If you stop at `minOf(text.length, startIndex + longestWord)`, most of it disappears in practice. The copying can be avoided altogether: walk through a [trie](20-advanced-data-structures.md#-trie-prefix-tree) of the words letter by letter, compare [rolling hashes](05-hashing.md), or work out beforehand which words fit at each index.

**When storing is wrong.** In [Word Search](#-worked-5-word-search-79-), the state looks like `(row, column, letters matched)`. But the search may not reuse a cell, so what is possible next also depends on *which* cells the path has used. Two paths arriving at the same cell with the same number of letters can have different futures. A cache on those three values would return wrong answers. If the true state is as large as the whole path, there is nothing to gain by storing it.

**And when you must list everything**, a cache cannot remove the cost of the output: a million solutions take a million steps to write down. It can still save the time spent in dead ends. Questions that ask for a count, a yes/no, a smallest or a largest value gain the most, because many paths collapse into one stored number. [Chapter 17](17-dynamic-programming.md) starts from here.

> 🏭 **Where this is actually used.** Splitting text written without spaces, as in Chinese or in a hashtag, into words; comparing two versions of a file; correcting spelling.

> 📖 **Go deeper:** [17 · Dynamic Programming](17-dynamic-programming.md) ·
> [139 · Word Break](https://leetcode.com/problems/word-break/) ·
> [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion)

---

## Recursion without backtracking: divide & conquer

*Second reading.* Not every recursion is a search. **Divide and conquer** cuts a problem into parts that have nothing to do with each other, solves each part, and combines the answers. The folder at the start of this chapter was one example. Nothing is ever undone, because the parts share no state.

Merge sort is the classic case. Cut `[3, 1, 2]` into `[3]` and `[1, 2]`, sort each, and merge them by repeatedly taking the smaller front item: 1, 2, 3. *Quickselect* finds the element that would be at a given index after sorting. It splits around one chosen value as quicksort does, and then continues in only the *one* side that contains the index. Both are taught in [chapter 08](08-sorting-and-intervals.md); look at them here for the shape of the recursion.

```kotlin
// Merge sort — split in half, sort each half (trust), merge. T(n)=2T(n/2)+O(n)=O(n log n).
fun mergeSort(array: IntArray): IntArray {
    if (array.size <= 1) return array
    val middle = array.size / 2
    val left = mergeSort(array.copyOfRange(0, middle))
    val right = mergeSort(array.copyOfRange(middle, array.size))
    val output = IntArray(array.size); var leftIndex = 0; var rightIndex = 0; var outputIndex = 0
    while (leftIndex < left.size && rightIndex < right.size)
        output[outputIndex++] = if (left[leftIndex] <= right[rightIndex]) left[leftIndex++] else right[rightIndex++]   // stable: <=
    while (leftIndex < left.size) output[outputIndex++] = left[leftIndex++]
    while (rightIndex < right.size) output[outputIndex++] = right[rightIndex++]
    return output
}

// Quickselect — the targetIndex-th smallest, O(n) on average for random order; one side only.
fun quickselect(array: IntArray, targetIndex: Int): Int {          // targetIndex is 0-based
    require(targetIndex in array.indices)
    var low = 0; var high = array.size - 1
    while (low < high) {
        val pivotIndex = partition(array, low, high)              // pivotIndex = pivot's final index
        when {
            pivotIndex == targetIndex -> return array[targetIndex]
            pivotIndex < targetIndex  -> low = pivotIndex + 1     // ← recurse (iteratively) into one half only
            else                      -> high = pivotIndex - 1
        }
    }
    return array[low]
}
private fun partition(array: IntArray, low: Int, high: Int): Int {
    val pivot = array[high]; var storeIndex = low
    for (scanIndex in low until high) if (array[scanIndex] < pivot) { array[storeIndex] = array[scanIndex].also { array[scanIndex] = array[storeIndex] }; storeIndex++ }
    array[storeIndex] = array[high].also { array[high] = array[storeIndex] }; return storeIndex
}
```

**Other divide & conquer classics:**

- **Different Ways to Add Parentheses (241)** — split the expression at each
  operator, recursively evaluate both sides, combine all left×right results.
- **Beautiful Array (932)** — build the array for `n` from the arrays for `⌈n/2⌉` and `⌊n/2⌋`, one turned into odd numbers and the other into even numbers.
- **Tree recursion** — most binary-tree problems (height, diameter, path sums) are
  divide & conquer on `left` and `right` subtrees; see
  [11 · Trees & BST](11-trees-and-bst.md).

Compare the costs. Merge sort does two calls on halves plus linear work: O(n log n). Quickselect goes on with only *one* part. If each split removed half, that would be n + n/2 + n/4 + … ≈ 2n. Real splits are uneven, but with a randomly chosen splitting value, half of all choices leave at most three quarters of the items, and that is enough for O(n) on average. (An unlucky choice every time makes it O(n²). The code above takes the last element, so sorted input is such a case; pick a random one in real use. If many values are *equal*, even that does not help this simple split; then divide into three parts, smaller, equal and larger.)

> 🏭 **Where this is actually used.** Sorting files larger than memory: sort pieces that fit, then merge them. Quickselect finds a median or a 95th-percentile response time without sorting all the measurements.

> 📖 **Go deeper:** [Master Theorem](03-complexity-analysis.md#method-2--the-master-theorem) ·
> [11 · Trees & BST](11-trees-and-bst.md) ·
> [241 · Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/)

---

## Do not confuse recursion, backtracking, and DP

You have now met three uses of a function that calls itself. They look alike in code, and the table shows where they differ.

| Technique | Is anything undone or repeated? | Typical output | Why it is correct | Example |
|---|---|---|---|---|
| **Plain recursion / divide & conquer** | nothing to undo; the parts are independent | one value/structure | induction: solve smaller, combine | merge sort, tree height |
| **Backtracking** | **undo** after each choice; the same state may be met on several paths | all solutions, or search until one works | every path is tried, except those proved useless | permutations, N-Queens |
| **Top-down DP** | no undo; each state is solved once and stored | count, boolean, min/max | the state holds everything the future depends on | word break, coin change |

```mermaid
flowchart TD
    stateQuestion["At a state<br/>What must the answer contain?"] --> pathDecision{"List distinct solution paths?"}
    pathDecision -->|Yes| backtrackingStep["Backtracking<br/>state = partial solution + legality sets"]
    backtrackingStep --> chooseStep["choose option<br/>mutate state"]
    chooseStep --> feasibleDecision{"feasible / promising?"}
    feasibleDecision -->|No| undoStep["undo option<br/>prune subtree"]
    feasibleDecision -->|Yes| recurseStep["recurse to next state"]
    recurseStep --> undoStep
    pathDecision -->|No| repeatDecision{"Can different histories reach<br/>the same future state key?"}
    repeatDecision -->|Yes| memoisationStep["Top-down dynamic programming<br/>cache answer(state key)"]
    repeatDecision -->|No| divideConquerStep["Plain recursion / divide-and-conquer<br/>solve smaller independent inputs"]
```

**A quick rule.** "Return **all** arrangements" means backtracking, and a very large output. "Is it possible?", "how many?" or "what is the smallest?" means: check whether the same state can be reached in two ways. If it can, store the answers.

> 📖 **Go deeper:** [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) ·
> [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) ·
> [17 · Dynamic Programming](17-dynamic-programming.md)

---

## Question-decoding card

Before writing a search, answer two questions: *what is decided at one level?* and *must I return every solution, or one number about them?* Then find your row. (An *aggregate* is one value about many solutions, such as a count or a minimum. *Output-sensitive* means that the time depends on how many answers there are.)

**Answer shape → first candidate**

| Choice / state model | Expected answer | First candidate | Target complexity |
|---|---|---|---|
| Include/skip each item | all subsets, a count, or existence | subset backtracking / bitmask | O(n·2ⁿ) to list |
| Fill positions using unused items | all permutations/orderings | permutation backtracking | O(n·n!) to list |
| Choose a forward sequence from index `start` | combinations, partitions, target sums | combination backtracking | output-sensitive exponential |
| Assign values under local constraints | one/all board placements or paths | constraint backtracking | exponential, aggressively pruned |
| Same state reached by different histories | boolean/count/min/max | top-down DP | O(number of states × transitions) |
| Split into independent smaller inputs and combine | one computed value/structure | divide and conquer | often O(n log n) |

**Guarantees, constraints, legality**

| Choice / state model | Guarantees to extract | Constraint signals | Legality preconditions |
|---|---|---|---|
| Include/skip each item | duplicates? order relevant? each item once? | `n` around the low 20s when enumerating; output may be 2ⁿ | listing all subsets takes at least 2ⁿ steps; sort before same-level duplicate skipping |
| Fill positions using unused items | values distinct or repeated; all positions required | very small `n`; output may be n! | `used[valueIndex]` must represent indices; duplicate skip needs sorted input and `!used[valueIndex - 1]` |
| Choose a forward sequence from index `start` | reuse allowed? fixed length? positives? sorted? | target small enough for bounded depth; exponential output | staying on `candidateIndex` permits reuse; `candidateIndex + 1` forbids it; overshoot pruning needs non-negative candidates |
| Assign values under local constraints | what conflicts? can cells/items be reused? | small board but huge raw search | every mutation must be undone for sibling branches; prune only on a sound impossibility test |
| Same state reached by different histories | future depends only on a compact state signature | large enough that repeated recursion times out | memoisation is legal only when the future answer is path-independent |
| Split into independent smaller inputs and combine | subproblems do not share mutable choices | balanced splits; recursion depth log n | combine step must reconstruct the parent answer from child answers |

> **Decode in this order:** answer shape → one-level choice → mutable state →
> legality/prune → repeated-state test → complexity.

## Check yourself

The table condenses the chapter; use it for revision. If a line is not clear, go back to its section.

| Idea | What must stay true | The usual mistake |
|---|---|---|
| Trust the call | the answer for the smaller input is right | following every frame instead of one level |
| Termination | a whole number falls with every call | jumping over the base case |
| Tail recursion | nothing is left to do after the call | expecting `n * f(n - 1)` to become a loop |
| Bitmask subsets | bit `i` says whether item `i` is in | `1 shl 31` is negative and `1 shl 32` is 1 again; and 2ⁿ is hopeless long before that |
| Swap permutations | positions before `fixedCount` are final | forgetting to swap back |
| Same-level duplicate skip | the first copy starts everything a later copy could | `index > 0` instead of `index > start`, or unsorted input |
| Overshoot prune | the remaining sum only falls, so too much stays too much | relying on it when numbers may be zero or negative, or using `break` on unsorted input |
| Memo | the key contains everything the future depends on | leaving out part of the state, for example the budget |
| Divide and conquer | the parts share nothing | combining in a way that costs more than the split saves |

**Questions**

1. In `everyBagOneList`, the two `decide(index + 1)` calls are swapped: take first, then leave (with add and remove around the first). Is the result still complete? What changes?
2. You want all subsets of size *at most* 2. Which one line do you add to the `subsets` function, and is it a sound prune?
3. A colleague uses the duplicate rule for combinations on `[2, 1, 2]` without sorting. What goes wrong?
4. Combination sum with candidates `[0, 2]` and target 4: what does the code from worked problem 3 do?
5. A robot may move only right or down on a grid with some blocked cells. (a) List all routes to the opposite corner. (b) Count them. Which technique for each, and why?
6. For a search over orders of 12 cities to find the shortest round trip, you keep the best length found so far. Which prune does that allow, and what must be true of the distances?

<details>
<summary><b>Answers</b></summary>

1. Yes. The same leaves are visited, in another order: `[map, torch]` comes first and `[]` last. The state is restored either way.
2. `if (current.size == 2) return`, right after recording. It is sound because sets only grow further down, so nothing below has size 2 or less. The cost falls from 2ⁿ to about n²/2 results.
3. The two 2s are not neighbours, so the comparison with the previous value never sees them. `[2]` is recorded twice, and `[1, 2]` appears together with `[2, 1]`.
4. It never stops. Choosing 0 leaves the remaining sum at 4 and the index unchanged, so the same call repeats until the stack overflows. The measure "remaining sum" does not fall. The problem promises positive numbers for this reason.
5. (a) Backtracking: every route must be written out, and there can be exponentially many. (b) Dynamic programming: the number of routes from a cell depends only on the cell, not on how you came there, so store one number for each cell. That is O(rows · columns). Chapter 17 does it in full.
6. A bound: if the length so far is already at least the best complete trip, stop. It is sound if no distance is negative, because then the length can only grow. A nearest-city-first order finds a good trip early, which makes the bound sharper.
</details>

---

## 📋 Problem set — recursion & backtracking

Easy → hard; ⭐ = must-do. Before you read a solution, write one line: "at each level I choose …, I may skip …, and I am done when …". Then compare.

### 🧩 Worked: 1. Subsets II (90) ⭐

🔗 **[LeetCode 90 · Subsets II](https://leetcode.com/problems/subsets-ii/)** — *Medium · The cleanest home for the duplicate rule you'll reuse everywhere.*

**The question.** Given an array that may contain equal numbers, return all *different* subsets. `[1,2,2]` gives `[[],[1],[1,2],[1,2,2],[2],[2,2]]`, in any order.

**The slow way.** Run plain subsets and put the results in a `HashSet`. For `[1,2,2]` that builds 8 lists to keep 6. For twenty equal numbers it builds over a million to keep 21, and hashes every one of them.

**What is wasted?** At one level, starting with the first 2 or with the second 2 leads to the same subsets. So sort, and at each level skip a value equal to the one just tried. [The duplicate rule](#the-duplicate-rule-and-why-it-works) explains why this loses nothing.

```kotlin
fun subsetsWithDup(numbers: IntArray): List<List<Int>> {
    numbers.sort()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(start: Int) {
        result.add(current.toList())
        for (index in start until numbers.size) {
            if (index > start && numbers[index] == numbers[index - 1]) continue   // skip duplicate at this level
            current.add(numbers[index])                    // choose
            backtrack(index + 1)                           // explore
            current.removeAt(current.size - 1)             // un-choose
        }
    }
    backtrack(0); return result
}
```

**Dry run** on `[1,2,2]`, already sorted. Each line is one call; the indent shows how deep it is:

```text
start=0  record []
  index 0: add 1
    start=1  record [1]
      index 1: add 2
        start=2  record [1,2]
          index 2: add 2           (index == start, so it is not skipped)
            start=3  record [1,2,2]
      index 2: 2 again, and index > start → SKIP
  index 1: add 2
    start=2  record [2]
      index 2: add 2
        start=3  record [2,2]
  index 2: 2 again, and index > start → SKIP
```

Six records, no repeats ✓. The two skips are at the levels where the *same* place would get the same value a second time.

- **Why it is correct:** nothing invalid can appear, since every list is built from increasing indices. Nothing is missing: for any subset, use the leftmost copies of each value, and the path that picks them is never skipped. Nothing repeats, because two different paths first differ at some level, and there they use different values.
- **Complexity:** at most O(n · 2ⁿ) time, when all values are different; O(n) extra space.
- **Another way:** count each value, and for each choose how many copies to take, from none to all. For `[1,2,2]` that is 2 · 3 = 6 combinations, without any skip rule.
- **Variants:** *Subsets* (78) has no duplicates. *Combination Sum II* (40) adds a target to the same rule. *Permutations II* (47) needs the `!used[valueIndex - 1]` form.

### 🧩 Worked: 2. Permutations (46) ⭐

🔗 **[LeetCode 46 · Permutations](https://leetcode.com/problems/permutations/)** — *Medium · The permutation skeleton every "all orderings" question reduces to.*

**The question.** Return every order of a list of *different* integers. `[1,2,3]` has six: `[1,2,3]`, `[1,3,2]`, `[2,1,3]`, `[2,3,1]`, `[3,1,2]`, `[3,2,1]`.

**The slow way** fills three places with any of the three numbers, 27 lists, and discards the 21 with a repeat. **The idea** is to offer only numbers that are not yet used, as explained in [Shape 2](#shape-2-permutations); the code is `permute` there.

**Dry run** on `[1,2,3]`, showing the first two results. `used` is written as three digits:

| Level | Choice | `current` | `used` | What follows |
|---:|---|---|---|---|
| 0 | 1 | `[1]` | `100` | go deeper |
| 1 | 2 | `[1,2]` | `110` | go deeper |
| 2 | 3 | `[1,2,3]` | `111` | record a copy; undo 3, then undo 2 |
| 1 | 3 | `[1,3]` | `101` | go deeper |
| 2 | 2 | `[1,3,2]` | `111` | record a copy; undo 2, 3 and 1 |

At that point `current` is `[]` and `used` is `000`, exactly as at the start, so choosing 2 at level 0 begins from a clean state. The other four results follow in the same way ✓.

- **Why it is correct:** a list is recorded only when it has `n` elements, none used twice, so it is a permutation. And any permutation is found by choosing its first element at level 0, its second at level 1, and so on; at every step that element is still unused.
- **Complexity:** O(n · n!) time, O(n) extra space. No method that returns all of them can be faster in the big-O sense, because the output has n · n! numbers.
- **Follow-up:** *"I only want the 1000th permutation."* Do not list the first 999. With `n` elements, each choice of the first element accounts for `(n−1)!` results, so a division tells you the first element, and the remainder leads to the next: *Permutation Sequence* (60).
- **Without recursion:** *Heap's algorithm* (named after B. R. Heap, not the data structure) goes through all orders with a single swap between one and the next.
- **Variants:** *Permutations II* (47) allows equal values. *Next Permutation* (31) changes one order into the next in O(n), without recursion.

### 🧩 Worked: 3. Combination Sum (39) ⭐

🔗 **[LeetCode 39 · Combination Sum](https://leetcode.com/problems/combination-sum/)** — *Medium · Teaches unlimited reuse (same `candidateIndex`, not `candidateIndex + 1`) and feasibility pruning.*

**The question.** Given *different positive* numbers and a target, list every combination that adds up to the target. Each number may be used as often as you like. `candidates = [2,3,6,7]`, `target = 7` gives `[[2,2,3],[7]]`.

**The slow way.** At every step try any of the numbers. This finds 2+2+3, 2+3+2 and 3+2+2, the same combination three times. It also keeps adding when the sum is already too large.

**Two repairs, each from an earlier section.** Accept a combination only in non-decreasing order, by passing a start index. Since a number may be used again, pass `candidateIndex` itself, not `candidateIndex + 1`. And sort, so that the loop can stop at the first number that is larger than what is left.

```kotlin
fun combinationSum(candidates: IntArray, target: Int): List<List<Int>> {
    candidates.sort()
    val result = mutableListOf<List<Int>>(); val current = mutableListOf<Int>()
    fun backtrack(startIndex: Int, remainingSum: Int) {
        if (remainingSum == 0) { result.add(current.toList()); return }
        for (candidateIndex in startIndex until candidates.size) {
            if (candidates[candidateIndex] > remainingSum) break        // prune the whole tail (sorted)
            current.add(candidates[candidateIndex])                     // choose
            backtrack(candidateIndex, remainingSum - candidates[candidateIndex])      // explore (candidateIndex: reuse candidates[candidateIndex] again)
            current.removeAt(current.size - 1)                          // un-choose
        }
    }
    backtrack(0, target); return result
}
```

**Dry run** on `[2,3,6,7]`, target 7. The number in brackets is what is left:

```text
[] (7)
├── 2 (5)
│   ├── 2,2 (3)
│   │   ├── 2,2,2 (1)      2 > 1, stop: dead end
│   │   └── 2,2,3 (0)      ✓ record
│   └── 2,3 (2)            3 > 2, stop: dead end (2 is behind the start index)
├── 3 (4)
│   └── 3,3 (1)            dead end
├── 6 (1)                  dead end
└── 7 (0)                  ✓ record
```

Result `[[2,2,3],[7]]` ✓. Look at the line `2,3 (2)`: adding 2 would reach 7, but that is `2,3,2`, already found as `2,2,3`.

- **Why it is correct:** every combination has exactly one non-decreasing order, and that order is a path in the tree, so each is found once. The `break` is sound because the numbers are positive and sorted: this one is too large, and so are all later ones.
- **Complexity:** the depth is at most `target / smallest`; call it D. There are at most `1 + n + n² + … + n^D` calls, usually far fewer, plus the cost of sorting and of copying each result. Extra space O(D).
- **If the question asks only *how many*,** do not list them. The number of ways depends only on the start index and what is left, so store it: *Coin Change II* (518), in [chapter 17](17-dynamic-programming.md#family-2--the-knapsack-family).
- **Variants:** *Combination Sum II* (40) uses each number once and has duplicates: pass `index + 1` and add the duplicate rule. *Combination Sum III* (216) wants exactly `k` numbers from 1 to 9.

### 🧩 Worked: 4. Generate Parentheses (22) ⭐

🔗 **[LeetCode 22 · Generate Parentheses](https://leetcode.com/problems/generate-parentheses/)** — *Medium · Beautiful example of building validity into the choice set so you never generate an invalid candidate.*

**The question.** List every correct way to write `n` pairs of brackets. For `n = 2`: `(())` and `()()`.

**The slow way.** There are `2n` positions with two options each, so make all 2^(2n) strings and keep the correct ones. For `n = 8`, that is 65,536 strings to find 1,430.

**What is wasted?** A string that starts with `)` is wrong already, yet thousands of its continuations are built and checked. So ask, for a *beginning* of a string: can it still be completed? It can exactly when

- it has at most `n` opening brackets, and
- it never has more closing than opening brackets.

If both hold, add the missing opening brackets and then close everything, and you have a correct string. So check these two conditions *before* adding a character, and every string you finish is correct. Nothing needs to be checked at the end.

```kotlin
fun generateParenthesis(pairCount: Int): List<String> {
    val result = mutableListOf<String>()
    val builder = StringBuilder()                         // current parenthesis prefix
    fun backtrack(open: Int, close: Int) {
        if (builder.length == 2 * pairCount) { result.add(builder.toString()); return }
        if (open < pairCount) {                      // can we open another?
            builder.append('(')                      // choose
            backtrack(open + 1, close)               // explore
            builder.deleteAt(builder.length - 1)     // un-choose
        }
        if (close < open) {                          // can we close one? (invariant)
            builder.append(')')                      // choose
            backtrack(open, close + 1)               // explore
            builder.deleteAt(builder.length - 1)     // un-choose
        }
    }
    backtrack(0, 0); return result
}
```

**Dry run** for `n = 2`; the pair shows how many are open and closed:

```text
""  (0,0)          only "(" is allowed
└── "("  (1,0)
    ├── "(("  (2,0)       no more "(": the limit is 2
    │   └── "(()"  (2,1)
    │       └── "(())"  (2,2)   ✓ record
    └── "()"  (1,1)       no ")": it would close more than was opened
        └── "()("  (2,1)
            └── "()()"  (2,2)   ✓ record
```

There is no dead end in the tree. Every path that is started leads to a result.

- **Why it is correct:** the two tests keep every beginning completable, and a completed string has equal numbers, so it is correct. And in any correct string, every beginning passes both tests, so its path is never cut.
- **Complexity:** the number of results is the `n`-th Catalan number, about `4ⁿ / (n^1.5 · √π)`, and each costs O(n) to write: O(n · Cₙ) time, O(n) extra space.
- **Variants:** *Valid Parentheses* (20) only checks one string, with a stack. *Remove Invalid Parentheses* (301) finds the fewest removals that repair a string: [breadth-first search](13-graphs-fundamentals.md#breadth-first-search-bfs) over strings, or backtracking. *Different Ways to Add Parentheses* (241) is divide and conquer.

### 🧩 Worked: 5. Word Search (79) ⭐

🔗 **[LeetCode 79 · Word Search](https://leetcode.com/problems/word-search/)** — *Medium · Grid backtracking with in-place marking as the undo.*

**The question.** Can a word be spelled on a grid of letters by moving one cell at a time up, down, left or right, using no cell twice? On `[[A,B],[C,D]]`, `"ABD"` can. `"ABA"` cannot, because the only `A` is already used.

**First attempt.** Start a depth-first search at every cell equal to the first letter, and at each step go to a neighbour that has the next letter. To avoid using a cell twice, mark it as visited, as in [Number of Islands](13-graphs-fundamentals.md#-worked-1-number-of-islands--lc-200-). That is wrong here, and the reason is the point of the problem. When counting islands, a cell once visited is finished for ever. Here, a cell that was no use on *this* path may be needed on *another* path. So the mark must be removed on the way back: choose, explore, un-choose, with the board as the shared state.

The mark can be written into the board itself, for example `#`, which matches no letter. Then "wrong letter" and "already used" are the same test.

```kotlin
fun exist(board: Array<CharArray>, word: String): Boolean {
    val rowCount = board.size
    if (rowCount == 0) return false
    val colCount = board[0].size
    fun searchFromCell(row: Int, col: Int, wordIndex: Int): Boolean {
        if (wordIndex == word.length) return true                       // matched all chars
        if (row !in 0 until rowCount || col !in 0 until colCount ||
            board[row][col] != word[wordIndex]) return false
        val savedChar = board[row][col]; board[row][col] = '#'        // choose: mark visited
        val found = searchFromCell(row + 1, col, wordIndex + 1) || searchFromCell(row - 1, col, wordIndex + 1) ||
                    searchFromCell(row, col + 1, wordIndex + 1) || searchFromCell(row, col - 1, wordIndex + 1)  // 4 directions
        board[row][col] = savedChar                                  // un-choose: restore
        return found
    }
    for (row in 0 until rowCount) for (col in 0 until colCount) if (searchFromCell(row, col, 0)) return true
    return false
}
```

**Dry run** on `[[A,B],[C,D]]`, word `"ABD"`:

| Cell | Letter wanted | Board while exploring | What happens |
|---|---|---|---|
| (0,0) | A ✓ | `# B / C D` | down is `C`, not `B`; up is off the board; right is next |
| (0,1) | B ✓ | `# # / C D` | down is next |
| (1,1) | D ✓ | `# # / C #` | all three letters matched → `true` |

On the way back each call puts its letter back, so the caller gets its board unchanged. For `"ABA"`, the call at `B` finds `#`, `D` and two edges around it, returns `false`, and restores `B`.

- **Why it is correct:** when the search is about to match letter `i`, the marked cells are exactly the `i` cells of the current path. So it moves only to legal cells, and it tries all of them, from every start.
- **Complexity:** O(R · C · 4^L) for a word of length `L`, more precisely about `4 · 3^(L−1)` for each start, because you never go back to the cell you came from. Space O(L) for the recursion.
- **Cheap prunes that help a great deal:** if the board has fewer of some letter than the word needs, return `false` at once. If the last letter of the word is rarer on the board than the first, search for the reversed word, which means fewer starts.
- **Why not store answers?** The future depends on which cells are used, not only on the position. See [when storing is wrong](#backtracking--memo--top-down-dp).
- **Variants:**
  - *Word Search II* (212) has many words. Put them in a [trie](20-advanced-data-structures.md#-trie-prefix-tree), a tree in which words with the same beginning share a path, and search the board once for all of them. With `D` characters in the word list and `L` the longest word, that is at most O(D + R · C · 4 · 3^(L−1)).
  - *Number of Islands* (200) is the same walk without the undo.

### 🧩 Worked: 6. N-Queens (51) ⭐

🔗 **[LeetCode 51 · N-Queens](https://leetcode.com/problems/n-queens/)** — *Hard · The classic constraint-satisfaction backtracker; the diagonal-index trick makes validity O(1).*

**The question.** Place `n` queens on an `n × n` board so that no two share a row, a column or a diagonal, and return every solution. For `n = 4` there are two: with the column of each row's queen, `[1,3,0,2]` and `[2,0,3,1]`.

**The slow way** and its numbers are in [Pruning](#pruning-the-real-skill): 4.4 billion ways to choose 8 squares, down to 2,057 partial boards. Two ideas make the difference.

**One queen for each row.** There are `n` queens and `n` rows, and no row may have two, so each row has exactly one. Let level `r` of the recursion decide the column for row `r`, and rows can never conflict.

**Test a square in one step.** Comparing with every earlier queen costs O(n) per square. Better to keep notes of what is attacked. For columns that is a `BooleanArray`. For diagonals, look at the numbers. On a diagonal that goes down to the right, row and column both grow by 1, so **row − column stays the same**. On one that goes down to the left, the row grows and the column falls, so **row + column stays the same**. For a 4 × 4 board:

```text
row + column          row − column
0 1 2 3               0 -1 -2 -3
1 2 3 4               1  0 -1 -2
2 3 4 5               2  1  0 -1
3 4 5 6               3  2  1  0
```

So each diagonal has a number, and there are `2n − 1` in each direction. Because `row − column` can be negative, add `n − 1` to use it as an array index.

```kotlin
fun solveNQueens(boardSize: Int): List<List<String>> {
    val result = mutableListOf<List<String>>()
    val occupiedColumns = BooleanArray(boardSize)
    val occupiedAntiDiagonals = BooleanArray(2 * boardSize - 1)  // row + col
    val occupiedMainDiagonals = BooleanArray(2 * boardSize - 1)  // row - col + boardSize - 1
    val queenColumnByRow = IntArray(boardSize)                   // queenColumnByRow[row] = column chosen for that row
    fun backtrack(row: Int) {
        if (row == boardSize) {                                  // all rows placed → build the board
            result.add((0 until boardSize).map { boardRow ->
                CharArray(boardSize) { boardColumn -> if (boardColumn == queenColumnByRow[boardRow]) 'Q' else '.' }.concatToString()
            })
            return
        }
        for (col in 0 until boardSize) {
            val antiDiagonalIndex = row + col; val mainDiagonalIndex = row - col + boardSize - 1
            if (occupiedColumns[col] || occupiedAntiDiagonals[antiDiagonalIndex] || occupiedMainDiagonals[mainDiagonalIndex]) continue  // feasibility prune
            occupiedColumns[col] = true; occupiedAntiDiagonals[antiDiagonalIndex] = true; occupiedMainDiagonals[mainDiagonalIndex] = true; queenColumnByRow[row] = col  // choose
            backtrack(row + 1)                                                    // explore
            occupiedColumns[col] = false; occupiedAntiDiagonals[antiDiagonalIndex] = false; occupiedMainDiagonals[mainDiagonalIndex] = false               // un-choose
        }
    }
    backtrack(0); return result
}
```

**Dry run** for `n = 4`:

```text
row 0: column 0
  row 1: columns 0 (same column) and 1 (diagonal) are attacked; try 2
    row 2: 0 column, 1 diagonal, 2 column, 3 diagonal → all attacked, go back
  row 1: try 3
    row 2: 0 attacked; try 1
      row 3: all attacked, go back
    row 2: 2 and 3 attacked, go back
row 0: column 1
  row 1: 0, 1, 2 attacked; try 3
    row 2: try 0
      row 3: 0 and 1 attacked; try 2
        all rows filled ✓ record [1,3,0,2]
```

Columns 2 and 3 in row 0 are the mirror images and give `[2,0,3,1]` and nothing ✓.

- **Why it is correct:** the three arrays describe exactly the lines attacked by the queens now on the board, because every placement is undone. So a queen is only put on a safe square, and every full board is a solution. In the other direction, any solution has one queen in each row, and following its columns from the top never meets an attacked square.
- **Complexity:** at most about `n!` calls and in practice far fewer (35,539 for `n = 10`, against 3.6 million). Building each solution costs O(n²). Extra space O(n).
- **Symmetry:** the mirror image of a solution is a solution. If you only need the count, try the left half of the first row and double the result, treating the middle column separately when `n` is odd.
- **The version with bits** (a common follow-up; it steps only through the free columns). Keep the attacked columns of the *current* row in three integers, one bit per column. The free squares are the zeros of `cols or diag1 or diag2`. Take the lowest free one with `free and -free`. When you move down one row, one diagonal attack moves one column to the left and the other one to the right, so shift one of the integers left by 1 and the other right by 1:

```kotlin
fun totalNQueens(boardSize: Int): Int {
    val fullRow = (1 shl boardSize) - 1                      // boardSize ones
    fun place(cols: Int, diag1: Int, diag2: Int): Int {
        if (cols == fullRow) return 1                        // every column taken: all rows filled
        var free = (cols or diag1 or diag2).inv() and fullRow
        var solutions = 0
        while (free != 0) {
            val bit = free and -free                         // lowest free column
            free = free xor bit
            solutions += place(cols or bit, (diag1 or bit) shl 1, (diag2 or bit) shr 1)
        }
        return solutions
    }
    return place(0, 0, 0)
}
```

  There is nothing to undo, because the integers are passed by value and each call has its own. The bit operations are explained in [chapter 18](18-bit-manipulation.md#the-essential-idioms).
- **Variants:** *N-Queens II* (52) asks only for the number, which is the function above. *Sudoku Solver* (37) keeps the same kind of notes for 9 rows, 9 columns and 9 boxes.

### The rest — drill these

Try each for 20 to 30 minutes before you read its approach. If you get stuck, name the shape first: subsets, permutations, combinations, cut points, or assignment under rules.

#### [78 · Subsets](https://leetcode.com/problems/subsets/) ⭐ — Medium

- **What it asks.** Given an integer array, return every subset of it (the power
  set).
- **Signal.** "all subsets / the power set", `2ⁿ` results, each element in or out.
- **Approach.** For each index, include the value or skip it. The `start` index
  only ever moves forward, so each subset is built in index order and never
  generated twice. Recording `current` at every node emits the subset that corresponds
  to "include nothing more from here". A bitmask `0 .. 2ⁿ−1` enumerates the same
  set without recursion: bit `bitIndex` means `numbers[bitIndex]` is in.
- **Complexity.** O(n·2ⁿ) time, O(n) extra space.

#### [77 · Combinations](https://leetcode.com/problems/combinations/) ⭐ — Medium

- **What it asks.** Given `n` and `k`, return every combination of `k` numbers
  chosen from `1..n`.
- **Signal.** "choose k of n", order does not matter.
- **Approach.** Recurse with `nextNumber + 1` so each combination is strictly increasing —
  `{1,3}` is generated, `{3,1}` is not. The loop bound
  `maxNumber - (combinationSize - current.size) + 1` is a feasibility prune: if too few numbers remain to
  reach size `combinationSize`, the tail is hopeless. That prune is sound because later values
  are larger and the remaining count only shrinks. See
  [Shape 3](#shape-3-combinations-and-the-duplicate-rule).
- **Complexity.** O(k·C(n,k)) time.

#### [17 · Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) ⭐ — Medium

- **What it asks.** Given a string of digits, return every letter string the
  phone keypad mapping could produce.
- **Signal.** Digit → letters mapping; cartesian product of small choice sets.
- **Approach.** One recursion level consumes one digit and appends one of its
  letters (at most four). There is no extra prune: every letter is legal, so
  every root-to-leaf path is a valid combination. Branching factor ≤ 4 and depth
  equals the number of digits, which is why the bound is O(4ⁿ·n) once you copy
  each string.
- **Complexity.** O(4ⁿ·n) time.

#### [40 · Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) — Medium

- **What it asks.** From candidates that may contain duplicates, return distinct
  combinations that sum to `target`; each index is used at most once.
- **Signal.** Target sum, no reuse of the same index, duplicate values.
- **Approach.** Sort, then recurse with `index + 1` (no index reuse). At one level skip
  `numbers[index] == numbers[index - 1]` when `index > start`: the first copy of a value already explores
  every continuation a later equal sibling could produce, so that sibling would
  only duplicate outputs. Equal values at *deeper* levels stay legal, which is
  why two copies can still form `[2,2]`. Same duplicate rule as
  [the duplicate rule](#the-duplicate-rule-and-why-it-works).
- **Complexity.** Exponential in the search tree; output-sensitive.

#### [216 · Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) — Medium

- **What it asks.** Return combinations of `k` numbers from `1..9` that sum to
  `n`.
- **Signal.** Fixed-size combinations plus a target sum, tiny universe.
- **Approach.** Same combinations template on `1..9` with size `k`. Prune when
  the running sum exceeds `n`, or when too few numbers remain to reach `k`. Both
  cuts are sound because the candidates are positive and strictly increasing, so
  overshoot and shortfall cannot be repaired later.
- **Complexity.** O(C(9,k)).

#### [47 · Permutations II](https://leetcode.com/problems/permutations-ii/) — Medium

- **What it asks.** Return all distinct permutations of an array that may contain
  duplicates.
- **Signal.** "all orderings" with repeated values.
- **Approach.** Sort, then at each position take an unused index. The extra
  `!used[valueIndex - 1]` skip means: only start a branch with `numbers[valueIndex]` if the previous
  identical copy is already placed in this permutation. That forces equal values
  to be consumed left-to-right, so the mirror-image branch that would swap two
  equal values never starts. Unsorted input hides duplicates because they are
  not adjacent. See [Shape 2](#shape-2-permutations).
- **Complexity.** O(n·n!) time.

#### [131 · Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) ⭐ — Medium

- **What it asks.** Partition a string into every possible list of palindromic
  substrings.
- **Signal.** "split into palindromes"; cut-point backtracking.
- **Approach.** At index `start`, try every cut `end` such that `s[start..end]`
  is a palindrome, then recurse on `end+1`. A non-palindrome cut cannot appear
  in any valid partition, so skipping it is a sound prune. Precompute
  `isPal[i][j]` so each check is O(1); without the table you re-test the same
  range exponentially often. Recording at `start == n` emits one full partition.
- **Complexity.** O(n·2ⁿ).

#### [93 · Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) — Medium

- **What it asks.** Insert dots into a digit string to form every valid IPv4
  address (four octets).
- **Signal.** Insert three dots; four valid octets.
- **Approach.** Backtrack exactly four segments. Each segment is 1–3 digits,
  value 0–255, and must not have a leading zero. The four-segment cap and the
  1–3 digit cap make the tree constant-size (≤ 3⁴ leaves). A partial that cannot
  fill four octets with the remaining characters is pruned: extra or missing
  digits cannot become a valid address.
- **Complexity.** O(1) (≤ 3⁴).

#### [37 · Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) ⭐ — Hard

- **What it asks.** Fill a 9×9 Sudoku board so every row, column, and 3×3 box
  stays valid.
- **Signal.** Fill a board under local constraints; 27 conflict sets.
- **Approach.** Backtrack over empty cells. Maintain row/col/box occupancy and
  skip any digit already present — a feasibility prune, because a repeated digit
  in a unit cannot become a valid board. Prefer the empty cell with the fewest
  legal digits (MRV): failing a tight cell high in the tree cuts a huge subtree,
  whereas left-to-right filling discovers the same conflict only at the leaves.
- **Complexity.** Exponential, aggressively pruned.

#### [212 · Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ — Hard

- **What it asks.** Given a board and a list of words, return every word that
  can be formed by an orthogonally adjacent path without reusing a cell.
- **Signal.** Many words in one grid — not one Word Search per word.
- **Approach.** Build a Trie of the dictionary, then DFS from every cell along
  Trie children. If the current prefix has no Trie child, the whole subtree is
  prefix-dead and can be pruned: no word starts with that prefix, so further
  letters cannot help. That is why one grid scan beats a separate search per
  word. Use the same in-place mark/restore as Word Search.
- **Complexity.** O(D + R·C·4·3^{L−1}), `D` = dictionary characters, `L` = max
  word length.

#### [282 · Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) — Hard

- **What it asks.** Insert `+`, `−`, or `×` between the digits of a numeral so
  the expression equals a target; return every such expression.
- **Signal.** Operator slots between digits; mixed precedence.
- **Approach.** Backtrack the operator slots. Multiplication binds tighter than
  `+`/`−`, so a running total is not enough: you must **carry the last operand**.
  To apply `× d`, subtract that last operand from the total, add `last * d`, and
  pass `last * d` as the new last. That undoes the previous addition of `last`
  and replaces it with the product — which is exactly × precedence. For `2 + 3 × 4`:
  the total is 5 and the last operand 3; then 5 − 3 + 12 = 14.
- **Complexity.** O(n · 4ⁿ): four options at each gap (three operators, or
  continue the number), and copying each result.
- **Watch out.** A number may have several digits, but not a leading zero (`05`).
  Use `Long` for the totals.

#### [842 · Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) — Medium

- **What it asks.** Split a digit string into a Fibonacci-like list of numbers.
- **Signal.** Split digits; later terms forced by the recurrence.
- **Approach.** Backtrack only the first two numbers; every later number is
  forced as `a+b`. If the next digits do not match `a+b`, that first-pair choice
  is dead — a sound prune, because a Fibonacci-like sequence has no freedom after
  the first two terms. Guard overflow on `a+b` so a sum that cannot be a term
  fails immediately instead of wandering.
- **Complexity.** If numbers may have any length, there are up to about n² first pairs and
  checking one costs O(n), so O(n³). The real problem limits every number to a 32-bit
  `Int`, so each of the first two has at most 10 digits: at most 100 pairs, and O(n) in all.

#### [473 · Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) — Medium

- **What it asks.** Partition matchstick lengths into four equal-length sides,
  if possible.
- **Signal.** Partition into 4 equal buckets.
- **Approach.** Backtrack each stick into one of four buckets. Sort descending
  so big sticks are placed first: they have the fewest legal buckets, so
  conflicts surface near the root. Skip a bucket whose current sum equals a
  previous bucket's — the buckets are interchangeable, so that assignment is a
  symmetry duplicate. Abandon a stick that overflows a side: positivity means
  overflow cannot be fixed later.
- **Complexity.** O(4ⁿ) without the prunes; much smaller with them.

#### [698 · Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) ⭐ — Medium

- **What it asks.** Partition an array into `k` subsets that all have the same
  sum, if possible.
- **Signal.** `k` equal-sum subsets; bitmask + memo.
- **Approach.** Fill one bucket at a time, then start the next. Completing a
  bucket reduces `k` independently of *which* items went in, so a `used` bitmask
  is a valid memo key: different histories that used the same set are the same
  future. Sort descending and skip duplicate bucket states. Each mask tries up
  to `n` next items, hence O(n·2ⁿ).
- **Complexity.** O(n·2ⁿ).

#### [241 · Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) — Medium

- **What it asks.** Given an expression of numbers and operators, return every
  value you can obtain by fully parenthesising it.
- **Signal.** All evaluations; split at operators.
- **Approach.** This is divide-and-conquer, not backtracking: there is no shared
  mutable state to undo. Split at each operator, recurse on the left and right
  fragments, and combine every left result with every right result through that
  operator. Each split point is independent, so the recursion tree is the
  Catalan parenthesisation tree.
- **Complexity.** Catalan in the number of operators.

#### [932 · Beautiful Array](https://leetcode.com/problems/beautiful-array/) — Medium

- **What it asks.** Arrange the numbers 1 to `n` so that no element is exactly
  halfway between an element on its left and one on its right: for no `i < k < j`
  is `2·a[k] = a[i] + a[j]`.
- **Signal.** Construct, not search. The condition involves *twice* a number, so
  think about odd and even.
- **Approach.** An odd number plus an even number is odd, so it is never twice
  something. If all odd numbers stand on the left and all even ones on the right,
  any bad triple must lie entirely in one half. Each half is a smaller version of
  the problem: if `b` is a good array, then so are `2x − 1` for all `x` in `b` (all
  odd) and `2x` for all `x` in `b` (all even), because stretching and shifting keep
  "halfway between" as it was. So take the good array for `⌈n/2⌉`, turn it into the
  odd numbers, and put after it the good array for `⌊n/2⌋` turned into the even
  numbers. See [divide & conquer](#recursion-without-backtracking-divide--conquer).
- **Complexity.** O(n log n).

**⭐ Must-do core:** 78, 77, 17, 131, 37, 212, 698 (plus the six worked ⭐s).

💡 Problems 473 and 698 repay careful work, because they need all three prunes from [Pruning](#pruning-the-real-skill) at once: large pieces first, skip a bucket whose sum equals an earlier bucket's, and give up as soon as a side overflows.

**What you can do now.** You can write a function that solves a problem by trusting itself on smaller ones, turn "try everything" into a clean search, cut branches with a reason, and notice when the same question is being asked twice. **Next:** [16 · Greedy](16-greedy.md) looks at the lucky case where, at each step, one choice is provably safe, so there is nothing to undo. [17 · Dynamic Programming](17-dynamic-programming.md) takes up the repeated questions.

---

## 📚 References & further reading

**Deep dives**
- [Recursion (Wikipedia)](https://en.wikipedia.org/wiki/Recursion_%28computer_science%29) — base/recursive cases and the call-stack model.
- [Backtracking (Wikipedia)](https://en.wikipedia.org/wiki/Backtracking) — the prune-on-partial-solution search skeleton.
- [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) — §5 "Complete search" for permutation/subset generation (free PDF).

**Visualise it**
- [VisuAlgo · Recursion tree](https://visualgo.net/en/recursion) — see the branching factor and depth of a recursive call.

**Practice**
- [NeetCode · Backtracking](https://neetcode.io/practice) — subsets, permutations, combination-sum and word-search.
- [CSES · Introductory Problems](https://cses.fi/problemset/) — generate permutations and grid paths by recursion.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 17 | [Letter Combinations of a Phone Number](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) | [AlgoMonster #17](https://algo.monster/liteproblems/17) | Medium | ⭐ Drill — Cartesian product of small choice sets |
| 20 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | [AlgoMonster #20](https://algo.monster/liteproblems/20) | Easy | Variant of 22 — validate with a stack, no backtracking |
| 22 | [Generate Parentheses](https://leetcode.com/problems/generate-parentheses/) | [AlgoMonster #22](https://algo.monster/liteproblems/22) | Medium | ⭐ 🧩 Worked — validity built into the choice set (`close ≤ open`) |
| 31 | [Next Permutation](https://leetcode.com/problems/next-permutation/) | [AlgoMonster #31](https://algo.monster/liteproblems/31) | Medium | Variant of 46 — O(n) in-place successor, not backtracking |
| 37 | [Sudoku Solver](https://leetcode.com/problems/sudoku-solver/) | [AlgoMonster #37](https://algo.monster/liteproblems/37) | Hard | ⭐ Drill — constraint backtracking with MRV ordering |
| 39 | [Combination Sum](https://leetcode.com/problems/combination-sum/) | [AlgoMonster #39](https://algo.monster/liteproblems/39) | Medium | ⭐ 🧩 Worked — unbounded choice backtracking with sorted-overshoot pruning |
| 40 | [Combination Sum II](https://leetcode.com/problems/combination-sum-ii/) | [AlgoMonster #40](https://algo.monster/liteproblems/40) | Medium | Drill — same-level duplicate skip plus a target |
| 46 | [Permutations](https://leetcode.com/problems/permutations/) | [AlgoMonster #46](https://algo.monster/liteproblems/46) | Medium | ⭐ 🧩 Worked — `used[]` permutation skeleton |
| 47 | [Permutations II](https://leetcode.com/problems/permutations-ii/) | [AlgoMonster #47](https://algo.monster/liteproblems/47) | Medium | Shape 2 template and drill — `!used[valueIndex - 1]` duplicate rule |
| 51 | [N-Queens](https://leetcode.com/problems/n-queens/) | [AlgoMonster #51](https://algo.monster/liteproblems/51) | Hard | ⭐ 🧩 Worked — row-by-row placement with O(1) diagonal sets |
| 52 | [N-Queens II](https://leetcode.com/problems/n-queens-ii/) | [AlgoMonster #52](https://algo.monster/liteproblems/52) | Hard | Variant of 51 — count only, ideal for bitmasks |
| 60 | [Permutation Sequence](https://leetcode.com/problems/permutation-sequence/) | [AlgoMonster #60](https://algo.monster/liteproblems/60) | Hard | Variant of 46 — k-th permutation via the factorial number system |
| 77 | [Combinations](https://leetcode.com/problems/combinations/) | [AlgoMonster #77](https://algo.monster/liteproblems/77) | Medium | ⭐ Shape 3 template and drill — forward start index with a feasibility bound |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | [AlgoMonster #78](https://algo.monster/liteproblems/78) | Medium | ⭐ Shape 1 template and drill — include/exclude and bitmask enumeration |
| 79 | [Word Search](https://leetcode.com/problems/word-search/) | [AlgoMonster #79](https://algo.monster/liteproblems/79) | Medium | ⭐ 🧩 Worked — grid backtracking with in-place mark/restore |
| 90 | [Subsets II](https://leetcode.com/problems/subsets-ii/) | [AlgoMonster #90](https://algo.monster/liteproblems/90) | Medium | ⭐ 🧩 Worked — sort + same-level duplicate skip |
| 93 | [Restore IP Addresses](https://leetcode.com/problems/restore-ip-addresses/) | [AlgoMonster #93](https://algo.monster/liteproblems/93) | Medium | Drill — four bounded segments |
| 131 | [Palindrome Partitioning](https://leetcode.com/problems/palindrome-partitioning/) | [AlgoMonster #131](https://algo.monster/liteproblems/131) | Medium | ⭐ Drill — cut-point backtracking with a palindrome table |
| 139 | [Word Break](https://leetcode.com/problems/word-break/) | [AlgoMonster #139](https://algo.monster/liteproblems/139) | Medium | Backtracking → memo example — state is `startIndex` |
| 200 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | [AlgoMonster #200](https://algo.monster/liteproblems/200) | Medium | Variant of 79 — flood fill with no undo |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | [AlgoMonster #212](https://algo.monster/liteproblems/212) | Hard | ⭐ Drill — Trie-pruned grid DFS |
| 216 | [Combination Sum III](https://leetcode.com/problems/combination-sum-iii/) | [AlgoMonster #216](https://algo.monster/liteproblems/216) | Medium | Drill — fixed-size combinations from 1–9 |
| 241 | [Different Ways to Add Parentheses](https://leetcode.com/problems/different-ways-to-add-parentheses/) | [AlgoMonster #241](https://algo.monster/liteproblems/241) | Medium | Drill — divide and conquer at each operator |
| 282 | [Expression Add Operators](https://leetcode.com/problems/expression-add-operators/) | [AlgoMonster #282](https://algo.monster/liteproblems/282) | Hard | Drill — carry the last operand for `×` precedence |
| 301 | [Remove Invalid Parentheses](https://leetcode.com/problems/remove-invalid-parentheses/) | [AlgoMonster #301](https://algo.monster/liteproblems/301) | Hard | Variant of 22 — BFS / backtracking to minimum removals |
| 473 | [Matchsticks to Square](https://leetcode.com/problems/matchsticks-to-square/) | [AlgoMonster #473](https://algo.monster/liteproblems/473) | Medium | Drill — four buckets with descending sort and symmetry pruning |
| 518 | [Coin Change II](https://leetcode.com/problems/coin-change-ii/) | [AlgoMonster #518](https://algo.monster/liteproblems/518) | Medium | Variant of 39 — count ways with DP instead of listing |
| 698 | [Partition to K Equal Sum Subsets](https://leetcode.com/problems/partition-to-k-equal-sum-subsets/) | [AlgoMonster #698](https://algo.monster/liteproblems/698) | Medium | ⭐ Drill — bucket filling with a `used`-bitmask memo |
| 842 | [Split Array into Fibonacci Sequence](https://leetcode.com/problems/split-array-into-fibonacci-sequence/) | [AlgoMonster #842](https://algo.monster/liteproblems/842) | Medium | Drill — choose the first two terms; the rest are forced |
| 932 | [Beautiful Array](https://leetcode.com/problems/beautiful-array/) | [AlgoMonster #932](https://algo.monster/liteproblems/932) | Medium | Drill — divide-and-conquer construction from odd/even halves |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [14 · Graphs — Advanced](14-graphs-advanced.md) | [README](README.md) | [16 · Greedy Algorithms](16-greedy.md) |
