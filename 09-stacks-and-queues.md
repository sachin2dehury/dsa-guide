# 09 · Stacks, Queues & Monotonic Structures

> **Containers that decide which item you may take next.** A stack gives back the newest item, a queue the oldest. That sounds like a restriction, and it is; the skill
> is spotting problems where the item you need next is always at the end you are allowed to touch.

You press Undo in an editor. It must reverse your *latest* change, then the one before it. A printer does the opposite: the document that has waited longest goes first. Undo needs a stack, the printer
needs a queue. With an array you could reach any item at any time, but in both cases you never need to.

The later half of the chapter is where these simple containers become powerful. Questions like "for each day, when is the next warmer one?" seem to need a scan for every day, and a stack answers all of them in one pass.

You need O(1), O(n) and [amortised cost](03-complexity-analysis.md#6-amortised-analysis) from chapter 03, and arrays from chapter 04.

**First reading:** stack, queue, queue from two stacks, min-stack, balanced brackets, reverse Polish notation, the monotonic stack up to "next greater element", the monotonic deque, then worked problems 1–3, 5 and 6. **Second reading:** the calculators,
the histogram, subarray minimums, rain water, and the call stack (best read with [chapter 15](15-recursion-and-backtracking.md)).

**In this chapter:**
[Stack](#-stack--lifo) ·
[Queue & Deque](#-queue--deque--fifo) ·
[Stack↔Queue designs](#-designing-one-from-the-other) ·
[Min-Stack](#-min-stack--o1-minimum) ·
[Classic stack apps](#-classic-stack-applications) ·
[Monotonic stack](#-the-monotonic-stack--the-centrepiece) ·
[Monotonic deque](#-the-monotonic-deque--sliding-window-maximum) ·
[Recursion & the call stack](#-the-call-stack--recursion-as-an-explicit-stack) ·
[Question decoding](#-question-decoding--what-ordering-must-be-remembered) ·
[Problem set](#-problem-set--stacks-queues--monotonic-structures) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## 📚 Stack — LIFO

### In one line
A **last-in, first-out (LIFO)** container: you may only touch the **top**. *Push* puts an item on top, *pop* takes the top item off, *peek* looks at it without taking it.

### 🧠 Why it works — the ordering guarantee

Here is an editor's undo list. You type a title, make it bold, then delete a paragraph:

```text
push "type title"    push "make bold"     push "delete para"     pop (Undo)
                                          delete para  <- top
                     make bold  <- top    make bold              make bold  <- top
type title  <- top   type title           type title             type title
```

Undo takes back the deletion, which is right. It could not sensibly take back the bold first.

The pattern to recognise is *unfinished business where the most recent must be finished first*. An opened bracket must be closed before the brackets around it. A function called by another must return before its caller can. All operations are
**O(1)** because they touch only one end, however many items are below.

(A stack is described by its operations, not by how it is stored; such a description is called an **abstract data type**. You can build one from an array or from linked nodes.)

### ⚠ In Kotlin: use `ArrayDeque`, **never** `java.util.Stack`

`java.util.Stack` still exists, but it is a legacy class you should avoid:

- It **extends `Vector`**, so **every operation is `synchronized`** — you pay for
  thread-safety you don't need on a single thread.
- **It iterates in the *wrong* order.** Iterating a `Stack` (or `Vector`) yields
  elements **bottom-to-top** (insertion order), which is the opposite of what "walk
  the stack" implies. This causes real, subtle bugs. (Kotlin's `ArrayDeque` with the
  top at the end, version A below, iterates bottom-to-top as well. To walk it from the
  top, use `stack.asReversed()`. Version B iterates from the top.)

Use one of these instead:

```kotlin
fun demoStacks() {
    // (A) Kotlin stdlib ArrayDeque — top is the LAST element:
    val stack = ArrayDeque<Int>()
    stack.addLast(10); stack.addLast(20)     // push
    val top = stack.last()                   // peek  → 20
    val popped = stack.removeLast()          // pop   → 20
    val empty = stack.isEmpty()

    // (B) java.util.ArrayDeque — classic push/pop/peek (operate on the HEAD):
    val javaStack = java.util.ArrayDeque<Int>()
    javaStack.push(10); javaStack.push(20)   // push → addFirst
    val javaTop = javaStack.peek()           // peek → 20
    val javaPopped = javaStack.pop()         // pop  → 20
}
```

> ⚠️ **Don't mix the two mental models.** Kotlin's `ArrayDeque` puts the stack top at
> `last()` (`addLast`/`removeLast`). `java.util.ArrayDeque`'s `push`/`pop`/`peek` work
> at the *first* element. Pick one style per solution. Both are O(1) amortised
> (the rare cost of resizing the underlying array is spread across all insertions)
> and unsynchronised — either is the correct answer to *"what do you use for a stack
> in Kotlin?"*
>
> 💡 `java.util.ArrayDeque` also **forbids `null`**, because its `peek` and `poll` return `null` to say "I am empty". Kotlin's version allows it.
>
> ⚠️ On Android, a plain `MutableList` used as a stack has a trap. Code compiled against SDK 35 binds `list.removeLast()` to a newer Java method that does not exist before Android 15, and crashes on Android 14 and older with `NoSuchMethodError` ([Android documentation](https://developer.android.com/about/versions/15/behavior-changes-15#openjdk-api-changes)). `ArrayDeque` has its own `removeLast` and is not
> affected; for a list, write `list.removeAt(list.lastIndex)`.

### ⏱ Complexity
push / pop / peek / isEmpty: **O(1)**, with push being *amortised* O(1) because the array underneath occasionally has to grow, as in [chapter 04](04-arrays-and-strings.md#dynamic-array-growth--amortised-o1-append). Space O(n).

### Array vs linked implementation

| | Array-backed (`ArrayDeque`) | Linked-list-backed |
|---|---|---|
| Access pattern | contiguous → **cache-friendly** | pointer-chasing → cache-hostile |
| Resize | occasional O(n) doubling (amortised O(1)) | never resizes |
| Memory | one array, low overhead | a node + pointer per element |
| Verdict | **default choice** | only if you need node-splicing (see [linked lists](10-linked-lists.md)) |

> 🏭 **Where this is actually used.** Undo and redo; the back button (Android calls its screens a *back stack*); and the call stack that every running program has, which is the last section of this chapter.

> 📖 **Go deeper:** [Stack (Wikipedia)](https://en.wikipedia.org/wiki/Stack_%28abstract_data_type%29) · [USFCA · Stack visualiser](https://www.cs.usfca.edu/~galles/visualization/StackArray.html) · [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/)

---

## 🎫 Queue & Deque — FIFO

### In one line
A **first-in, first-out (FIFO)** line: enqueue at the back, dequeue from the front. A
**deque** (double-ended queue, pronounced "deck") lets you add/remove at **both** ends.

### 🧠 Why it works
A queue keeps **arrival order**, so nothing can be overtaken and nothing waits for ever. That is what fair scheduling needs, and it is also what makes a search explore near places before far ones (breadth-first search, [chapter 13](13-graphs-fundamentals.md)).

A deque covers both: use one end and it is a stack; add at one end and remove from the other and it is a queue. Kotlin's `ArrayDeque` does all of it in O(1), so it is the only class you need for this chapter.

How can removing from the *front* be O(1), when chapter 04 showed that removing the first item of an array shifts all the others? By not shifting. The next section shows the trick.

```kotlin
fun demoQueueAndDeque() {
    val queue = ArrayDeque<Int>()
    queue.addLast(1); queue.addLast(2)       // enqueue at back
    val front = queue.first()                // peek front → 1
    val output = queue.removeFirst()         // dequeue    → 1
    // As a deque, adding and removing are O(1) at both ends:
    queue.addFirst(0); queue.removeLast()
    // Java note: java.util.ArrayDeque uses offer/poll (queue) or push/pop (stack).
}
```

### The circular buffer — and the full/empty ambiguity

Instead of moving the items, move the *place where the queue begins*. Keep the position of the first item in `head`. Removing the first item is then just `head + 1`. When the end of the array is reached, continue at position 0, where slots have become free. The array is treated as
a ring. With room for four:

```text
                      slot:  0   1   2   3
add A, B, C, D              [A] [B] [C] [D]     head = 0, size = 4 (full)
remove (gives A)             .  [B] [C] [D]     head = 1, size = 3
remove (gives B)             .   .  [C] [D]     head = 2, size = 2
add E                       [E]  .  [C] [D]     goes to slot (2 + 2) % 4 = 0
add F                       [E] [F] [C] [D]     goes to slot (2 + 3) % 4 = 1; order is C D E F
```

`%` gives the remainder, so `(head + size) % capacity` is "one past the last item, wrapping round". This is called a **ring buffer** or circular buffer. LeetCode 622, *Design Circular Queue*, asks you to build it.

> ⚠️ **The classic ambiguity:** with only `head` and `tail`, **`head == tail` means
> both *empty* and *full*** — you can't tell which. Three standard fixes:
>
> 1. **Keep a `size` (count) field** — cleanest; `full = size == capacity`,
>    `empty = size == 0`.
> 2. **Waste one slot** — declare full when `(tail + 1) % capacity == head`; capacity is
>    effectively `capacity − 1`. No extra field, one slot lost.
> 3. **A boolean `full` flag** flipped on the operations that could fill/empty it.

```kotlin
// LC 622 — Design Circular Queue, using an explicit size (fix #1)
class MyCircularQueue(private val capacity: Int) {
    private val buffer = IntArray(capacity)
    private var head = 0
    private var size = 0
    fun enQueue(value: Int): Boolean {
        if (isFull()) return false
        buffer[(head + size) % capacity] = value   // tail = (head + size) mod capacity
        size++; return true
    }
    fun deQueue(): Boolean {
        if (isEmpty()) return false
        head = (head + 1) % capacity; size--; return true
    }
    fun Front() = if (isEmpty()) -1 else buffer[head]
    fun Rear()  = if (isEmpty()) -1 else buffer[(head + size - 1) % capacity]
    fun isEmpty() = size == 0
    fun isFull()  = size == capacity
}
```

### ⏱ Complexity
All operations O(1), in a fixed amount of space. (`ArrayDeque` works the same way, but moves to a bigger ring when full.)

What should happen when a fixed queue is full is a design decision, not a detail. Refusing the new item, as here, tells the sender to slow down. Overwriting the oldest keeps the latest data. Blocking makes the sender wait. A queue that simply grows hides the problem until memory runs out.

> 🏭 **Where this is actually used.** Audio playback: one thread writes samples into a ring and another reads them, with no memory allocated while the sound is playing. "Last 1,000 log lines" buffers are rings that overwrite.

> 📖 **Go deeper:** [Queue (Wikipedia)](https://en.wikipedia.org/wiki/Queue_%28abstract_data_type%29) · [USFCA · Queue visualiser](https://www.cs.usfca.edu/~galles/visualization/QueueArray.html) · [Java · ArrayDeque](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/ArrayDeque.html)

---

## 🔄 Designing one from the other

### Queue using two stacks — the amortised O(1) classic

#### In one line
Use an **`inStack`** for pushes and an **`outStack`** for pops; pour `inStack → outStack`
(which reverses order) only when `outStack` runs empty.

#### 🧠 Why it works — the accounting (amortised) argument

**The slow way.** Items 1, 2, 3 are on a stack with 3 on top, and we must hand out 1. Pour everything onto a second stack: 3 goes first and ends at the bottom, 1 ends on top. Take the 1. Then pour everything back so that the next push works. Each removal moves all the items twice: O(n).

**What is wasted?** Pouring back. After the first pour, the second stack holds 2 and 3 in exactly the order in which we will want them. Turning them back undoes useful work, only to redo it at the next removal.

**The better idea.** Leave them. New items go on `inStack`, removals come from `outStack`, and only when `outStack` is empty do we pour again. Everything in `outStack` is older than everything in `inStack`, so the oldest item is always on top of `outStack`.

**What does it cost?** One removal can still be expensive, if it has to pour 1,000 items. But then the next 999 removals are free of pouring. Follow a single item through its life: pushed onto `inStack`, popped from it, pushed onto `outStack`, popped from it. Four operations and it is
gone. So `m` queue operations cause at most `4m` stack operations, an average of O(1) each. That is what **amortised O(1)** means.

<details>
<summary>The same argument with a potential function (for interviews that ask for a formal proof)</summary>

Use potential **`Φ = 2 · size(inStack)`**: think of it as two coins saved for each waiting item. A push costs 1 and saves 2 coins, so its amortised cost is 3. A removal that transfers `k` items
costs `2k + 1` (pop and push each, then pop the answer) and spends the `2k` coins, so its amortised cost is 1. A removal from a non-empty `outStack` also costs 1.

</details>

```mermaid
flowchart LR
    pushStep["push first,second,third"] --> inStackState["inStack: (first,second,third) — third on top"]
    inStackState -->|"outStack is empty → pour"| outStackState["outStack: (third,second,first) — first on top"]
    outStackState --> popStep["pop → first  (FIFO!)"]
```

```kotlin
// LC 232 — Implement Queue using Stacks
class MyQueue {
    private val inStack = ArrayDeque<Int>()
    private val outStack = ArrayDeque<Int>()
    fun push(value: Int) = inStack.addLast(value)
    fun pop(): Int { shift(); return outStack.removeLast() }
    fun peek(): Int { shift(); return outStack.last() }
    fun empty() = inStack.isEmpty() && outStack.isEmpty()
    private fun shift() {                       // pour ONLY when outStack is drained
        if (outStack.isEmpty())
            while (inStack.isNotEmpty()) outStack.addLast(inStack.removeLast())
    }
}
```

> ⚠️ **The bug:** pouring on *every* pop (transferring back and forth) makes it O(n)
> per op. Transfer **only when `outStack` is empty** — that's what makes it amortised O(1).

<a id="stack-using-two-queues"></a>

### Stack using queues (one queue suffices)

The reverse is less pretty. Pouring one queue into another does not reverse anything, so the trick above has nothing to work with. Instead, after adding an item at the back, move all the older ones behind it:

```text
queue (front first): 2 1     push 3 -> 2 1 3 -> move 2 -> 1 3 2 -> move 1 -> 3 2 1
```

The front is now always the newest, so pop is O(1) and push is O(n). (You can shift the cost to pop instead, but every simple solution has one O(n) operation.)

```kotlin
// LC 225 — Implement Stack using Queues (push-heavy: O(n) push, O(1) pop)
class MyStack {
    private val queue = ArrayDeque<Int>()
    fun push(value: Int) {
        queue.addLast(value)
        repeat(queue.size - 1) { queue.addLast(queue.removeFirst()) }  // rotate newest to front
    }
    fun pop() = queue.removeFirst()
    fun top() = queue.first()
    fun empty() = queue.isEmpty()
}
```

> 🏭 **Where this is actually used.** Persistent collections in functional languages use
a front list and a rear list in the same way for amortised constant-time FIFO. (Okasaki's
*banker's queue* evaluates the reversal lazily, so that the bound still holds when an old version is reused.)
Clojure's `PersistentQueue` is also built from a front part and a rear part.

> 📖 **Go deeper:** [Queue using Stacks (LC 232)](https://leetcode.com/problems/implement-queue-using-stacks/) · [Stack using Queues (LC 225)](https://leetcode.com/problems/implement-stack-using-queues/) · [Amortised analysis](06-two-pointers-and-sliding-window.md#-amortised-analysis-why-a-nested-while-is-still-on)

---

## 📉 Min-Stack — O(1) minimum

### In one line
A stack that also returns its **current minimum in O(1)** at any time, surviving pushes
and pops.

### 🧠 Why it works — two encodings

**First try.** Keep one variable `min` and lower it when a smaller value is pushed. After pushing 5, 3, 7 it says 3. Now pop twice, removing 7 and 3. The minimum is 5 again, but `min` still says 3, and we have forgotten that it was ever 5. We could rescan the stack, but that is O(n) per pop.

**What do we need to remember?** The minimum *as it was before* each push. And here the stack order helps: while an item is on the stack, everything below it stays exactly as it was when the item arrived. So the minimum at that moment stays valid for as long as the item is there. Write it beside
the item, once, and it never needs updating.

**Encoding A — store the minimum so far with each value:**

| Operation | Stack as `(value, minimum so far)`, top last | `getMin` |
|---|---|---:|
| push 5 | `(5,5)` | 5 |
| push 3 | `(5,5) (3,3)` | 3 |
| push 7 | `(5,5) (3,3) (7,3)` | 3 |
| pop | `(5,5) (3,3)` | 3 |
| pop | `(5,5)` | 5 |

**Encoding B — one extra variable (a second-reading trick).** Keep only `min`, but when a new minimum `x` arrives, push the disguised value `2x − min` instead of `x`, then set `min = x`. Since `x < min`, the disguised value is smaller than `x`, so it is smaller than the *new* minimum. No genuine entry can be. So on a pop, an
entry below `min` is recognised as a disguise: the real value was `min`, and the previous minimum was `2·min − entry`.

With 5 then 3: push 5, `min = 5`; push `2·3 − 5 = 1`, `min = 3`. Pop sees 1 < 3, returns 3, and restores `min = 2·3 − 1 = 5`. ✓ The disguised value can leave the `Int` range, so store `Long`. Both encodings still use O(n) for the entries themselves.

```kotlin
// LC 155 — Min Stack, Encoding A (clear, interview-safe)
class MinStack {
    private val stack = ArrayDeque<Pair<Int, Int>>()      // (value, minSoFar)
    fun push(value: Int) {
        val min = if (stack.isEmpty()) value else minOf(value, stack.last().second)
        stack.addLast(value to min)
    }
    fun pop() { stack.removeLast() }
    fun top(): Int = stack.last().first
    fun getMin(): Int = stack.last().second               // O(1)
}
```

| Encoding | Extra metadata beyond O(n) stack storage | Risk | When to use |
|----------|-------------|------|-------------|
| A: pair (value, min) | O(n) | none | **default** — clearest, always correct |
| A′: second "min stack" (push when ≤ min) | ≤ O(n) | tie handling (`<=` not `<`) | slightly less memory with many non-mins |
| B: arithmetic `2x − min` | **O(1)** | **overflow** → use `Long` | when the interviewer pushes on metadata |

> 🐛 **Edge case for A′:** push onto the min-stack when the new value is `<=` the
> current min (not `<`), or duplicate minima break on pop.

### 🎤 How interviewers probe it
- *"Now do it in O(1) extra space."* → Encoding B, and mention the overflow guard.
- *"Can you do it for a queue?"* → Yes: build the queue from two min-stacks as above; the minimum is the smaller of the two `getMin()` results, leaving out a stack that is empty.
- *"Make a max-stack too."* → symmetric; or store both min and max per entry.
- *"Support `popMax` in O(log n)?"* → that's **Max Stack** (LC 716), needs a balanced
  tree / two heaps — a different structure.

> 📖 **Go deeper:** [Min-Stack / Min-Queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) · [Min Stack (LC 155)](https://leetcode.com/problems/min-stack/) · [Max Stack (LC 716)](https://leetcode.com/problems/max-stack/)

---

## 🧮 Classic stack applications

### Balanced parentheses

**The question.** Is every bracket in a string closed by the right kind, in the right order? `([{}])` is fine; `([)]` is not.

**First guess: count.** As many `)` as `(`, and so on. But `([)]` passes that test, and so does `)(`. Order matters.

**The slow way.** Remove any adjacent pair `()`, `[]` or `{}` and repeat until nothing changes: `([{}])` → `([])` → `()` → empty, so it is balanced. Correct, but each round rereads the whole string: O(n²).

**What is wasted?** Look at where a pair can appear. Reading from the left, the first closing bracket you meet must match the bracket *just before it*. If it does, both disappear, and the next closing bracket must match whatever is now last. All you ever need is the last bracket still open.

#### 🧠 Why it works
Keep the open brackets on a stack. An opener is pushed. A closer must match the top, the most recent opener, because the inner bracket has to close first. At the end the stack must be empty, or something was never closed. The code needs three checks, and each catches a different mistake: `(]` fails the comparison, `)` finds the stack empty, and `((` leaves
something over.

```kotlin
// LC 20 — Valid Parentheses
fun isValid(brackets: String): Boolean {
    val stack = ArrayDeque<Char>()
    val pairs = mapOf(')' to '(', ']' to '[', '}' to '{')
    for (character in brackets) {
        if (character in pairs.values) stack.addLast(character)     // opener
        else if (stack.isEmpty() || stack.removeLast() != pairs[character]) return false
    }
    return stack.isEmpty()                                          // nothing left open
}
```

### Expression evaluation — the calculator family & the sign-stack

Why is `3 + 2 * 2` awkward for a program? Reading left to right, on seeing `3 + 2` you may not add yet, because a `*` might follow. Something must wait, and what waits longest is dealt with last: a stack. The variants differ in what makes things wait.

| Problem | Operators | Technique |
|---------|-----------|-----------|
| Evaluate reverse Polish (LC 150) | written after their numbers | push operands, pop two per operator |
| [Basic Calculator](https://leetcode.com/problems/basic-calculator/) (LC 224) | `+ - ( )` | **sign stack**: push (result, sign) on `(` |
| [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) (LC 227) | `+ - * /` | stack of terms; apply `* /` immediately, defer `+ -` |
| [Basic Calculator III](https://leetcode.com/problems/basic-calculator-iii/) (LC 772) | all + `( )` | combine II with recursion/stack on parentheses |

**Reverse Polish Notation** (RPN, also *postfix*) writes the operator after its two numbers: `2 1 +` means 2 + 1. Then nothing is ever ambiguous. `(2 + 1) * 3` becomes `2 1 + 3 *`, with no brackets. When an operator appears, its operands are the last two results, so keep results on a stack:

```kotlin
// LC 150 — Evaluate Reverse Polish Notation
fun evalRPN(tokens: Array<String>): Int {
    val stack = ArrayDeque<Int>()
    for (token in tokens) when (token) {
        "+", "-", "*", "/" -> {
            val rightOperand = stack.removeLast(); val leftOperand = stack.removeLast()
            stack.addLast(when (token) {
                "+" -> leftOperand + rightOperand
                "-" -> leftOperand - rightOperand
                "*" -> leftOperand * rightOperand
                else -> leftOperand / rightOperand
            })
        }
        else -> stack.addLast(token.toInt())
    }
    return stack.last()
}
```

**RPN walkthrough:** `["2","1","+","3","*"]` should return `9`.

| Token | Action | Operand stack |
|---|---|---|
| `2` | push number | `[2]` |
| `1` | push number | `[2,1]` |
| `+` | pop `rightOperand=1`, `leftOperand=2`; push `leftOperand+rightOperand=3` | `[3]` |
| `3` | push number | `[3,3]` |
| `*` | pop `rightOperand=3`, `leftOperand=3`; push `9` | `[9]` |

Final result: `9 ✓`. For subtraction and division, operand order matters: the first pop
is the **right** operand `rightOperand`, so compute
`leftOperand - rightOperand` or `leftOperand / rightOperand`. Kotlin integer
division truncates toward zero.

**Basic Calculator II** — the "defer `+ -`, apply `* /` now" pattern. Keep the last
signed number on a stack; multiplication/division combine with the top immediately;
addition/subtraction just push a signed value. The answer is the sum of the stack.

The one confusing point in the code: when we *finish reading a number*, the operator to apply is the one that came **before** it. That is `pendingOperator`. The operator just reached is saved for the next number. Starting with `+` treats `3 …` as `+3 …`.

```kotlin
// LC 227 — Basic Calculator II  (+ - * /, no parentheses)
fun calculate(expression: String): Int {
    val stack = ArrayDeque<Int>()
    var currentNumber = 0
    var pendingOperator = '+'                    // starts as '+'
    for (index in expression.indices) {
        val character = expression[index]
        if (character.isDigit()) currentNumber = currentNumber * 10 + (character - '0')
        if ((!character.isDigit() && character != ' ') || index == expression.lastIndex) {
            when (pendingOperator) {
                '+' -> stack.addLast(currentNumber)
                '-' -> stack.addLast(-currentNumber)
                '*' -> stack.addLast(stack.removeLast() * currentNumber)   // combine now: precedence
                else -> stack.addLast(stack.removeLast() / currentNumber)
            }
            if (character != ' ') pendingOperator = character
            currentNumber = 0
        }
    }
    return stack.sum()
}
```

For `"3+2*2"`, the stack changes as follows:

| Completed number | Pending operator | Action | Stack |
|---:|---|---|---|
| 3 | `+` | push `3` | `[3]` |
| 2 | `+` | push `2` | `[3,2]` |
| 2 | `*` | replace top with `2*2` | `[3,4]` |
| end | — | sum terms | `7 ✓` |

#### Sign-stack walkthrough — Basic Calculator I

With only `+`, `-` and brackets, no operator has to wait for another; you could add as you go. Only a bracket interrupts. When `(` appears, put the current total and the sign in front of the bracket aside, and start again from zero. When `)` appears, the inner total is an ordinary number: take the saved total back and add it with the saved sign.
Brackets inside brackets are why the saved pairs go on a stack.

```kotlin
// LC 224 — Basic Calculator  (+ - and parentheses)
fun calculateWithBrackets(expression: String): Int {
    val saved = ArrayDeque<Int>()                // outer total, outer sign, outer total, ...
    var result = 0; var sign = 1; var number = 0
    for (character in expression) when {
        character.isDigit() -> number = number * 10 + (character - '0')
        character == '+' || character == '-' -> {
            result += sign * number; number = 0
            sign = if (character == '+') 1 else -1
        }
        character == '(' -> { saved.addLast(result); saved.addLast(sign); result = 0; sign = 1 }
        character == ')' -> {
            result += sign * number; number = 0          // finish the inner expression
            val outerSign = saved.removeLast(); val outerResult = saved.removeLast()
            result = outerResult + outerSign * result
        }                                                // spaces fall through: nothing to do
    }
    return result + sign * number                        // the last number has no operator after it
}
```

For `1-(2-3)`, the expected answer is `2`:

| Input event | Action | `result`, `sign`, `number` | Saved stack |
|---|---|---|---|
| `1-` | add `+1`; next sign is `-1` | `1, -1, 0` | `[]` |
| `(` | save outer result and sign; reset | `0, +1, 0` | `[1,-1]` |
| `2-` | add `+2`; next sign is `-1` | `2, -1, 0` | `[1,-1]` |
| `3` | read the number; not added yet | `2, -1, 3` | `[1,-1]` |
| `)` | finish the inside: `2 - 3 = -1`; then `1 + (-1 * -1)` | `2, -1, 0` ✓ | `[]` |

**Which calculator shape?**

| Prompt features | Use | Main pitfall |
|---|---|---|
| Postfix tokens | operand stack | reversed operands for `-` and `/` |
| `+ - * /`, no parentheses | term stack | apply precedence when a number ends |
| `+ -` with parentheses | sign/context stack | unary minus and nested signs |
| all operators + parentheses | recursive parser or operator/value stacks | precedence and matching `)` |

For the last row, the shortest route uses recursion. Take the Calculator II code, and when it meets `(`, call the same function on the inside and treat the answer as the number just read. The non-recursive route is Edsger Dijkstra's **shunting-yard** algorithm: keep one stack of values and one of operators; before pushing an operator, first apply every
waiting operator that binds at least as tightly; `(` is a barrier that only `)` removes. For `3 + 2 * 2`, the `*` binds tighter than the waiting `+`, so it is pushed on top and applied first.

### The rest of the classic-stack family

| Problem | LC | The stack move |
|---------|-----|----------------|
| [Decode String](https://leetcode.com/problems/decode-string/) | 394 | Two stacks (count, partial string); `[` pushes context, `]` repeats & folds |
| [Simplify Path](https://leetcode.com/problems/simplify-path/) | 71 | Split on `/`; `..` pops, `.`/`""` skip, else push a segment |
| [Backspace String Compare](https://leetcode.com/problems/backspace-string-compare/) | 844 | Build each string via a stack (or two-pointer from the back) |
| [Asteroid Collision](https://leetcode.com/problems/asteroid-collision/) | 735 | Positive pushes; a negative collides with positive tops until it dies/survives |
| [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) | 402 | **Monotonic** stack: pop larger preceding digits while `k > 0` (greedy) |
| [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | 678 | Track a **range** `[minOpen, maxOpen]` of possible open counts with `*` as wildcard |
| [Minimum Add to Make Parentheses Valid](https://leetcode.com/problems/minimum-add-to-make-parentheses-valid/) | 921 | Count unmatched openers/closers |
| [Remove All Adjacent Duplicates In String](https://leetcode.com/problems/remove-all-adjacent-duplicates-in-string/) | 1047 | Push; if top equals current, pop instead |

> 📖 **Go deeper:** [Evaluate RPN (LC 150)](https://leetcode.com/problems/evaluate-reverse-polish-notation/) · [Basic Calculator II (LC 227)](https://leetcode.com/problems/basic-calculator-ii/) · [Decode String (LC 394)](https://leetcode.com/problems/decode-string/)

In bracket problems one closing token settles one waiting item. In the next family, a single new item can settle many at once.

---

## 🔺 The monotonic stack — the centrepiece

### In one line
A stack of items *still waiting for an answer*, whose values turn out to be always in order. It finds the **next greater element**, the first strictly larger value to the right, for every position in one O(n) pass.

### 🧠 Why it works — the invariant and the O(n) argument

**The question.** For each value in `[2, 1, 2, 4, 3]`, what is the first larger value to its right? The answers are `4, 2, 4, none, none`.

**The slow way.** From each position, scan right until something larger appears. On a falling array such as `[5, 4, 3, 2, 1]` every scan runs to the end: O(n²).

**What is wasted?** The first 2 (position 0) scans past 1 and 2 to reach 4. The other 2 (position 2) scans to the same 4. Several positions are waiting for the same value and each goes looking for it separately. Turn it round: walk through the array once, and let each *new* value announce itself to everyone still waiting.

Who is waiting? Follow it:

```text
read 2:   waiting: 2
read 1:   waiting: 2 1        1 is not larger than anyone
read 2:   waiting: 2 2        2 is larger than the 1, so the 1 is answered and leaves
read 4:   waiting: 4          4 answers both 2s
read 3:   waiting: 4 3        the end: 4 and 3 never get an answer
```

It looks as if each new value must be compared with everyone waiting, which would be slow again. But look at the waiting list: `2 1`, `2 2`, `4 3`. **It never rises.** It cannot, because a larger value arriving after a smaller one would have answered the smaller one and sent it away. So the smallest waiting values are at the end. Compare with the
last one: if the new value does not beat it, it beats nobody. If it does, that one leaves and you look at the new last one.

A list where you only add, look and remove at the end is a stack. One whose values are always in order is called a **monotonic stack**. Here "in order" means non-increasing: going down, with equal values allowed.

> **Invariant:** after each step the stack holds exactly the positions that have no answer yet, and their values never increase from bottom to top.

**Why is it correct?** When a value arrives, everyone smaller than it leaves, since they are all at the top end of the stack. So a position that is still waiting has met nothing larger so far, and the value that makes it leave is the first larger one. A position that never leaves has no larger value to its right.

**Why O(n), with a loop inside a loop?** Count removals over the whole run, not per step. Each position is pushed once and can be popped only once, so there are at most `n` pops in total.

The same machine answers four questions. You choose what to pop and when to read the answer:

| You want, for each value | Stack (bottom→top) | While pushing `index`, pop while | Answer is computed… |
|------------------------|--------------------|------------------------------|---------------------|
| **Next greater** | non-increasing (equals may remain) | `numbers[stack.last()] < numbers[index]` | …**on pop**: popped's next-greater = `numbers[index]` |
| **Next smaller** | non-decreasing (equals may remain) | `numbers[stack.last()] > numbers[index]` | …**on pop**: popped's next-smaller = `numbers[index]` |
| **Previous greater** | strictly decreasing | `numbers[stack.last()] ≤ numbers[index]` | …**on push**: new stack top (after popping) = prev-greater of `numbers[index]` |
| **Previous smaller** | strictly increasing | `numbers[stack.last()] ≥ numbers[index]` | …**on push**: new stack top (after popping) = prev-smaller of `numbers[index]` |

Look at the "previous" rows. After the pops, whatever is on top is the nearest earlier value that beats the new one, and everything popped was closer but not good enough.

Two rules of thumb collapse the table: **"next" answers are found when an element is
*popped*; "previous" answers are found when an element is *pushed*.** And **greater ⇒
decreasing stack; smaller ⇒ increasing stack.** Strictness (`<` vs `≤`) is your knob
for handling duplicates.

### Kotlin template — next greater element

```kotlin
// Generic "next greater to the right" for every index. -1 if none.
fun nextGreater(numbers: IntArray): IntArray {
    val result = IntArray(numbers.size) { -1 }
    val stack = ArrayDeque<Int>()               // holds INDICES, values non-increasing
    for (index in numbers.indices) {
        while (stack.isNotEmpty() && numbers[stack.last()] < numbers[index]) {
            result[stack.removeLast()] = numbers[index]   // popped index found its answer
        }
        stack.addLast(index)
    }
    return result
}
```

**Dry run** on `numbers = [2, 1, 2, 4, 3]`:

| index | numbers[index] | Action (pop while `numbers[stack.last()] < numbers[index]`, push `index`) | stack (indices [values]) | result so far |
|---|---|---|---|---|
| 0 | 2 | stack empty → push `0` | `[0]` `([2])` | `[-1, -1, -1, -1, -1]` |
| 1 | 1 | `2 < 1` false → push `1` | `[0, 1]` `([2, 1])` | `[-1, -1, -1, -1, -1]` |
| 2 | 2 | pop `1` (`result[1] = 2`); `2 < 2` false → push `2` | `[0, 2]` `([2, 2])` | `[-1, 2, -1, -1, -1]` |
| 3 | 4 | pop `2` (`result[2] = 4`); pop `0` (`result[0] = 4`); push `3` | `[3]` `([4])` | `[4, 2, 4, -1, -1]` |
| 4 | 3 | `4 < 3` false → push `4` | `[3, 4]` `([4, 3])` | `[4, 2, 4, -1, -1]` |

Result: `result = [4, 2, 4, -1, -1] ✓`. Indices `3` and `4` remain `-1` because no strictly
larger value appeared to their right.

**Worked variants** (all the same skeleton):

- **Next Greater Element I** (LC 496) — precompute next-greater for `nums2`, then look
  up each `nums1[i]` via a map.
- **Next Greater Element II** (LC 503) — array is **circular**; iterate `i` over
  `0 until 2n` and index with `i % n` so wrap-around answers are found.
- **Daily Temperatures** (LC 739) — "days until a warmer temperature" is literally
  *next greater*, but store the **index distance** between today and the popped earlier day.
- **Online Stock Span** (LC 901) — *previous **strictly** greater*, computed on push:
  calculates a price's **span** (today plus the number of consecutive days just before it with price
  `<= today`). Pop while `stackTopPrice <= today`, so equal or smaller prices are
  absorbed and extend the span. ⚠️ Check the strictness: for prices `[70, 70]` the
  day-1 span is **2**, not 1.

### 🧩 Largest Rectangle in Histogram — the hard one, explained properly

#### In one line
The biggest rectangle under a **histogram** (a bar chart of contiguous vertical bars
of width 1), in O(n), using a monotonic **non-decreasing** stack of indices plus a
**sentinel** (a zero-height boundary bar) to flush.

#### 🧠 Why it works — and the careful width derivation

```text
                 #
              #  #
              #  #
              #  #     #
        #     #  #  #  #
        #  #  #  #  #  #
height  2  1  5  6  2  3        best: 5 high, 2 wide = 10
```

**The slow way.** The best rectangle is as tall as the shortest bar in it; otherwise it could be made taller. So for each bar, ask how wide a rectangle of *that* height can be. Walk left and right from the bar until a shorter one blocks you, and multiply. The 5 is blocked by the 1 on its left and the 2 on its right, so its width is 2. That is O(n) per bar, O(n²) in total.

**What is wasted?** Each bar searches for its *nearest shorter bar on each side*. That is "next smaller" and "previous smaller", which a monotonic stack answers for all bars in one pass. This time bars wait while the heights rise, so the stack is non-decreasing.

When a bar shorter than the top arrives at `index`, the top bar has met its blocker on the right. Pop it, with height `height`. On the left, look at what is now on top of the stack. The bars between the two are at least as tall as this one, or they would not have been popped already. The bar on top is shorter, or *equal*; the equal case is dealt with below.

The rectangle lies strictly between the two blockers. If they are at positions 1 and 4, the bars between are 2 and 3, and there are `4 − 1 − 1 = 2` of them. In general:

- If the stack is **empty** after popping → `height` extends all the way to index 0,
  so **`width = index`**.
- Otherwise → **`width = index − stack.last() − 1`** (everything strictly between the new
  top and `index` is `≥ height`).

Equal heights form a plateau because the loop pops only on `>`. A later equal bar
may first receive a narrower candidate, but the earliest surviving equal bar
eventually receives the full plateau width, so the maximum area is still found.

The **sentinel trick**: append a virtual bar of height `0` at index `n` as a sentinel
(a dummy boundary value that forces the stack to fully flush without needing special
empty-check cleanup code). Because `0` is shorter than every positive height, it
drains every waiting bar that could matter; bars of height 0 may stay, and their area is 0.

```kotlin
// LC 84 — Largest Rectangle in Histogram
fun largestRectangleArea(heights: IntArray): Int {
    val length = heights.size
    val stack = ArrayDeque<Int>()               // indices, heights non-decreasing
    var best = 0
    for (index in 0..length) {                  // index == length is the height-0 sentinel
        val currentHeight = if (index < length) heights[index] else 0
        while (stack.isNotEmpty() && heights[stack.last()] > currentHeight) {
            val height = heights[stack.removeLast()]
            val width = if (stack.isEmpty()) index else index - stack.last() - 1
            best = maxOf(best, height * width)
        }
        stack.addLast(index)
    }
    return best
}
```

**Dry run** on `[2,1,5,6,2,3]` (`length=6`, sentinel at `index=6`). The drawing below is the moment at `index = 4`, where the answer appears:

```text
stack before: 1 (h1), 2 (h5), 3 (h6)      arriving: position 4, height 2
pop 3 (h6): blockers 2 and 4, width 1, area 6
pop 2 (h5): blockers 1 and 4, width 2, area 10
h1 is not taller than 2: stop, push 4
stack after:  1 (h1), 4 (h2)
```


| index | currentHeight | pops (height, width, area) | stack after (indices) |
|---|-----|-----------------------|-----------------------|
| 0 | 2 | — | `[0]` |
| 1 | 1 | pop 0: height=2, width=1, area=2 | `[1]` |
| 2 | 5 | — | `[1,2]` |
| 3 | 6 | — | `[1,2,3]` |
| 4 | 2 | pop 3: height=6, width=`4−2−1=1`, area=6; pop 2: height=5, width=`4−1−1=2`, **area=10** | `[1,4]` |
| 5 | 3 | — | `[1,4,5]` |
| 6 | 0 | pop 5: height=3, width=1, area=3; pop 4: height=2, width=`6−1−1=4`, area=8; pop 1: height=1, width=6 (empty), area=6 | `[6]` |

**Max area = 10** (bars at indices 2 and 3 → height 5 × width 2) ✓. **⏱️** O(n): each
index is pushed and popped at most once.

- **Maximal Rectangle** (LC 85) reduces to this: treat each matrix row as the base of a
  histogram (heights = consecutive 1s above), and run LC 84 per row → O(rows × cols).

### 🧩 Sum of Subarray Minimums — the contribution technique

#### In one line
Instead of enumerating subarrays, ask **for each element, in how many subarrays is it
the minimum?** — and multiply by its value.

#### 🧠 Why it works — and the duplicate tie-break
**The slow way** lists every subarray and finds its minimum. For `[3, 1, 2, 4]` there are 10 subarrays, about `n²/2` in general. **What is wasted?** The value 1 is the minimum of six of them, and we discover that six separate times.

**Turn the sum round.** Instead of "for each subarray, which value?", ask "for each value, how many subarrays?". The 1 is at position 1. A subarray whose minimum it is may start at position 0 or 1 (2 choices) and end at 1, 2 or 3 (3 choices): 2 × 3 = 6. This move, counting how much each item contributes to a total, is the **contribution technique**, and it works for many "sum over all subarrays" questions.

How far may a subarray extend? Until a smaller value, on each side. Those are the previous and next smaller elements again.

Ignoring equal values for a moment, element `numbers[index]` is the minimum of exactly `(left) × (right)` subarrays,
where `left` = distance to the **previous** smaller element and `right` = distance
to the **next** smaller element. Total contribution is
`numbers[index] × left × right`, summed over `index`.

> ⚠️ **The subtle part — duplicates.** If two equal values bound a subarray, you'd
> **double-count** it (both claim to be "the minimum"). Fix by breaking ties
> asymmetrically: use **strictly less** on one side and **less-than-or-equal** on the
> other. Below: previous **strictly** smaller (`<`), next smaller-**or-equal** (`≤`).
> Each subarray is then credited to exactly one representative.

```kotlin
// LC 907 — Sum of Subarray Minimums (contribution + monotonic stacks)
fun sumSubarrayMins(numbers: IntArray): Int {
    val modulus = 1_000_000_007L
    val length = numbers.size
    val left = IntArray(length)   // # extending left to previous strictly-smaller boundary
    val right = IntArray(length)  // # extending right (ties go right to avoid double count)
    val stack = ArrayDeque<Int>()
    for (index in 0 until length) {              // previous STRICTLY smaller
        while (stack.isNotEmpty() && numbers[stack.last()] >= numbers[index]) stack.removeLast()
        left[index] = if (stack.isEmpty()) index + 1 else index - stack.last()
        stack.addLast(index)
    }
    stack.clear()
    for (index in length - 1 downTo 0) {         // next smaller-OR-EQUAL (ties here)
        while (stack.isNotEmpty() && numbers[stack.last()] > numbers[index]) stack.removeLast()
        right[index] = if (stack.isEmpty()) length - index else stack.last() - index
        stack.addLast(index)
    }
    var result = 0L
    for (index in 0 until length) {
        result = (result + numbers[index].toLong() * left[index] % modulus * right[index]) % modulus
    }
    return result.toInt()
}
```

**Dry run** on `numbers = [3, 1, 2, 4]`:

| index | numbers[index] | `left[index]` (strict `<`) | `right[index]` (`<=`) | Contribution (`numbers[index] * left * right`) |
|---|---|---|---|---|
| 0 | 3 | 1 (extends to `[3]`) | 1 (stopped by `1`) | `3 * 1 * 1 = 3` |
| 1 | 1 | 2 (extends to index 0) | 3 (extends to index 3) | `1 * 2 * 3 = 6` |
| 2 | 2 | 1 (stopped by `1`) | 2 (extends to index 3) | `2 * 1 * 2 = 4` |
| 3 | 4 | 1 (stopped by `2`) | 1 (extends to index 3) | `4 * 1 * 1 = 4` |

Total sum = `3 + 6 + 4 + 4 = 17 ✓`. **⏱️** O(n) time, O(n) space. The mirror problem
**Sum of Subarray Ranges** (LC 2104) subtracts a min-version from a max-version.

### 🧩 Trapping Rain Water — via monotonic stack

#### 🧠 Why it works
[Chapter 06](06-two-pointers-and-sliding-window.md#-worked-3-trapping-rain-water-) solved this one column at a time: the water above a bar reaches up to the lower of the tallest bars on either side. That version is simpler and, with two pointers, needs only O(1) space, so use it in an interview. The stack version is worth knowing because it computes the water in
**layers** as walls are found, which some variants need.

Water sits in **horizontal layers** bounded by a left and right wall. A decreasing
stack holds "walls waiting for a taller wall on the right." When `height[index]` is taller
than the top, the popped bar is a **basin floor**; the water above it is
`(min(height[leftWallIndex], height[index]) − floor) × width`.

```kotlin
// LC 42 — Trapping Rain Water (stack; there is also an O(1)-space two-pointer version)
fun trap(height: IntArray): Int {
    val stack = ArrayDeque<Int>()                // indices, heights decreasing
    var water = 0
    for (index in height.indices) {
        while (stack.isNotEmpty() && height[index] > height[stack.last()]) {
            val floor = height[stack.removeLast()]
            if (stack.isEmpty()) break           // no left wall → nothing traps
            val leftWallIndex = stack.last()
            val width = index - leftWallIndex - 1
            val boundedHeight = minOf(height[leftWallIndex], height[index]) - floor
            water += width * boundedHeight
        }
        stack.addLast(index)
    }
    return water
}
```

**Dry run** on `[3, 1, 0, 2]`. The bar of height 2 arrives with 3, 1 and 0 waiting:

```text
#
#        #        pop floor 0: walls 1 and 2, layer 1 high, 1 wide  -> 1
#  #     #        pop floor 1: walls 3 and 2, layer 1 high, 2 wide  -> 2
3  1  0  2        total 3
```

Check by columns: above the 1 there is room for 1, above the 0 for 2. Total 3 ✓.

> 📖 **Go deeper:** [Monotonic stacks (USACO Guide)](https://usaco.guide/gold/stacks) · [Largest Rectangle in Histogram (LC 84)](https://leetcode.com/problems/largest-rectangle-in-histogram/) · [Trapping Rain Water (LC 42)](https://leetcode.com/problems/trapping-rain-water/)

So far, items left the stack only because something better arrived. If they can also become too *old*, we need to remove from the other end as well.

---

## 🪟 The monotonic deque — sliding-window maximum

### In one line
A **deque of indices** whose values remain decreasing gives the **maximum of every
window of size `windowSize`** in O(n) — each element enters and leaves the deque at
most once.

### 🧠 Why it works — remove from *both* ends

**The question.** A server reports its load every minute. For every stretch of three minutes, what was the highest load? For `[1, 3, −1, −3, 5, 3]` the answers are `3, 3, 5, 5`.

**The slow way** scans each window: O(n · k) for windows of `k`. **What is wasted?** Neighbouring windows share all but one value on each side, and we read the shared part again.

[Chapter 02](02-problem-solving-framework.md) derived the idea: **a value is useless once a newer one at least as large has arrived**, because the newer one stays in the window longer. In the first window, the 1 can be forgotten as soon as the 3 appears. The −1 cannot: it may be the largest once the 3 has expired.

What remains is a list, oldest first, whose values only go down. The maximum is at the front. New values enter at the back, first pushing out those they make useless. Old values expire at the front. We remove from both ends, so we need a deque, and this one is called a **monotonic deque**.

- **Front = window max.** We keep values **decreasing front→back**, so the front is
  always the largest. **Eviction from the front** discards indices that have fallen
  out of the active window (`<= index - windowSize`).
- **Back is pruned.** Before pushing `index`, **remove from the back** every index whose
  value is `≤ numbers[index]` — they are dominated: `numbers[index]` is newer *and* not smaller,
  so they can never be the window maximum again.

Each index is added once and removed once → **O(n)** total, O(windowSize) space.

```mermaid
flowchart LR
    windowSlides["window slides →"] --> pushIndex["push index: pop back while numbers(deque.last()) ≤ numbers(index)"]
    pushIndex --> decreasingDeque["deque stays DECREASING"]
    decreasingDeque --> evictFront["front out of window? removeFirst"]
    evictFront --> currentMaximum["front = current window max"]
```

```kotlin
// LC 239 — Sliding Window Maximum
fun maxSlidingWindow(numbers: IntArray, windowSize: Int): IntArray {
    require(windowSize in 1..numbers.size) { "the window must fit in the array" }
    val deque = ArrayDeque<Int>()                // INDICES, values decreasing front→back
    val result = IntArray(numbers.size - windowSize + 1)
    for (index in numbers.indices) {
        // 1) drop indices that dropped out of the window on the left
        if (deque.isNotEmpty() && deque.first() <= index - windowSize) deque.removeFirst()
        // 2) prune the back: anything ≤ numbers[index] can never win again
        while (deque.isNotEmpty() && numbers[deque.last()] <= numbers[index]) deque.removeLast()
        deque.addLast(index)
        // 3) once the first full window forms, the front is its max
        if (index >= windowSize - 1) result[index - windowSize + 1] = numbers[deque.first()]
    }
    return result
}
```

**Dry run** on `numbers = [1, 3, -1, -3, 5, 3]`, `windowSize = 3`:

| index | numbers[index] | Action (evict front / prune back / push index) | deque (indices [values]) | result so far |
|---|---|---|---|---|
| 0 | 1 | push `0` | `[0]` `([1])` | `[]` |
| 1 | 3 | prune `0` (`1 <= 3`); push `1` | `[1]` `([3])` | `[]` |
| 2 | −1 | push `2` (`3 <= -1` false) | `[1, 2]` `([3, -1])` | `[3]` |
| 3 | −3 | push `3` (`-1 <= -3` false) | `[1, 2, 3]` `([3, -1, -3])` | `[3, 3]` |
| 4 | 5 | evict `1` (`1 <= 4-3`); prune `3` & `2`; push `4` | `[4]` `([5])` | `[3, 3, 5]` |
| 5 | 3 | push `5` (`5 <= 3` false) | `[4, 5]` `([5, 3])` | `[3, 3, 5, 5]` |

Result: `result = [3, 3, 5, 5] ✓`. **⏱️** O(n) time, O(windowSize) space.

### 🎯 How to recognise a monotonic structure
- "**Next/previous greater/smaller**", "**span**", "**warmer/cooler day**" → monotonic
  stack.
- "**Largest rectangle**", "**maximal rectangle**", "**trapping water**",
  "**subarray min/max sum**" → monotonic stack with contribution/area.
- "**Maximum/minimum of every window of size windowSize**", "sliding window extremum" →
  monotonic deque.
- Any "for each element, scan left/right until a condition" that *looks* O(n²) → suspect
  a monotonic pass collapses it to O(n).

> 🏭 **Where this is actually used.** "Highest response time in the last five minutes", updated on every request, without keeping every request or rescanning. Store the time with each value and expire by time instead of by position.

> 📖 **Go deeper:** [Sliding Window Maximum (LC 239)](https://leetcode.com/problems/sliding-window-maximum/) · [Monotonic queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) · [Sliding window patterns](06-two-pointers-and-sliding-window.md#fixed-size-sliding-window)

---

## 🧵 The call stack — recursion as an explicit stack

### 🧠 Why it works
When a function calls another, the first must wait, and it must remember where it was and what its variables held. That note is a **stack frame**. The most recent call finishes first, so the notes are kept on a stack, the **call stack**. Every running thread has one.

So a function that calls itself is already using a stack; the language manages it for you. Here is `fact(3)`, computing 3 × 2 × 1 by asking for `fact(2)`:

```mermaid
sequenceDiagram
    participant mainProcess as main
    participant factThree as fact(3)
    participant factTwo as fact(2)
    participant factOne as fact(1)
    mainProcess->>factThree: call
    factThree->>factTwo: call fact(2)
    factTwo->>factOne: call fact(1)
    factOne-->>factTwo: return 1
    factTwo-->>factThree: return 2
    factThree-->>mainProcess: return 6
    Note over mainProcess,factOne: each call is one frame PUSHED then POPPED
```

### ⚠ JVM stack-depth limits — a real interview constraint
The call stack has a fixed size, commonly around 1 MB per thread on a desktop JVM (`-Xss` changes it). Simple recursion usually survives something like ten thousand calls deep, more or less depending on how much each frame holds, and then fails with a **`StackOverflowError`**. This matters when a problem says `n = 10⁵`:

- Recursion that goes one call deeper per item, for example along a linked list of 100,000 nodes, is likely to crash. Convert it to a loop with your **own stack**, which lives in ordinary memory and can grow.
- Kotlin has no guaranteed tail-call elimination for ordinary functions, but a
  self-tail-recursive function marked **`tailrec`** is compiled to a loop — no frame
  growth. Use it when the recursion is a true tail call.

**How to convert.** Ask what each waiting call would still have to do, and push *that* onto a stack. Take the total size of a folder, where folders contain folders:

```kotlin
class Folder(val ownBytes: Long, val subfolders: List<Folder> = emptyList())

fun totalRecursive(folder: Folder): Long =
    folder.ownBytes + folder.subfolders.sumOf { totalRecursive(it) }

// Same answer, but the "folders still to visit" are on our own stack.
fun totalIterative(root: Folder): Long {
    val toVisit = ArrayDeque<Folder>()
    toVisit.addLast(root)
    var total = 0L
    while (toVisit.isNotEmpty()) {
        val folder = toVisit.removeLast()
        total += folder.ownBytes
        for (subfolder in folder.subfolders) toVisit.addLast(subfolder)
    }
    return total
}
```

With folder A (10 bytes) containing B (5) and C (7), and C containing D (1):

| Visit | `total` | `toVisit` afterwards, top last |
|---|---:|---|
| start | 0 | A |
| A | 10 | B, C |
| C | 17 | B, D |
| D | 18 | B |
| B | 23 | empty ✓ |

This is easy because the order of visits does not matter for a sum. If work remains *after* the inner calls return, the stack entry must also record how far you had got; chapter 11 meets that in [iterative postorder](11-trees-and-bst.md#iterative-postorder--the-genuinely-tricky-one).

> 🎤 *"Your recursion works but crashes at n = 10⁵ — why, and fix it?"* → **Stack
> overflow from recursion depth; convert to an explicit-stack iterative version**
> (or `tailrec` if it's a tail call). A very common Google/Meta follow-up.

> 🏭 **Where this is actually used.** The stack trace in a crash report is a printout of the call stack, most recent call first. A profiler reads the call stack many times a second to find out where the time goes.

> 📖 **Go deeper:** [Python Tutor call-stack visualiser](https://pythontutor.com/) · [Graph DFS fundamentals](13-graphs-fundamentals.md) · [Recursion & Backtracking](15-recursion-and-backtracking.md)

---

## 🧭 Question decoding — what ordering must be remembered?

On a new problem, do not start with "which data structure is this?". Ask "which unfinished item must I come back to first?"

| Extract from the question | Diagnostic question | Likely tool |
|---|---|---|
| Nested delimiters, undo, path, expression | Must the most recent unfinished item finish first? | Stack |
| Level order, arrival order, shortest unweighted path | Must the oldest waiting item run first? | Queue |
| Both ends matter | Do I expire old items at the front and add/remove candidates at the back? | Deque |
| Next greater/smaller | Can a new value resolve several earlier indices at once? | Monotonic stack |
| Maximum/minimum for every window | Can dominated candidates be discarded permanently? | Monotonic deque |
| Required output | Value, index, distance, boolean, or whole sequence? | Decides what the structure must store. |

```mermaid
flowchart TD
    newItem["New item arrives"] --> resolvesNewest{"Does it resolve<br/>the newest pending item?"}
    resolvesNewest -- yes --> stackChoice["Stack: pop resolved items"]
    resolvesNewest -- no --> expiresOld{"Must old items expire<br/>by age/index?"}
    expiresOld -- yes --> dequeChoice["Deque: evict stale front"]
    expiresOld -- no --> preservesOrder{"Must processing preserve<br/>arrival order?"}
    preservesOrder -- yes --> queueChoice["Queue"]
    preservesOrder -- no --> otherTool["Ordinary stack or another tool"]
    stackChoice --> storedOutput["Store what output needs:<br/>value, index, or aggregate"]
    dequeChoice --> storedOutput
```

### Walkthrough: from wording to a monotonic stack

Say the prompt is: *a list of temperatures is given; for each day, how many days until a strictly warmer one? Zero if never.*

1. **What must be stored?** The answer is a distance, so store positions, not only temperatures.
2. **Which direction?** Each day asks about its future.
3. **Slow way:** scan right from each day, O(n²).
4. **Repeated work:** many earlier days wait for the same warm day.
5. **When may a day be forgotten?** When a warmer day arrives. It was the first, because every day in between came by and was not warm enough.
6. **Invariant:** the days still waiting have temperatures that never rise from oldest to newest, so only the newest needs checking.

Those six answers are the whole solution, reached without recognising the title.

---

## 📋 Problem set — Stacks, Queues & Monotonic Structures

Order: easy → hard. ⭐ = must-do.

### 🧩 Worked: 1. Valid Parentheses ⭐

🔗 **[LeetCode 20 · Valid Parentheses](https://leetcode.com/problems/valid-parentheses/)** — *Easy*

**Easy · the canonical "stack matches nesting" problem — the gateway to all the rest.**

**The question.** Given a string of brackets of three kinds, return `true` if each one is closed by its own kind and in the right order. `"([{}])"` gives `true`, `"([)]"` gives `false`.

The derivation and code are in [Balanced parentheses](#balanced-parentheses). Write it from memory, then check it on two inputs, one that succeeds and one that fails. O(n) time, O(n) space.

**Dry run** on `"([{}])"`:

| char | action | stack |
|------|--------|-------|
| `(` | push | `(` |
| `[` | push | `( [` |
| `{` | push | `( [ {` |
| `}` | pop, matches `{` | `( [` |
| `]` | pop, matches `[` | `(` |
| `)` | pop, matches `(` | *empty* → **valid** ✓ |

And on `"([)]"`: push `(`, push `[`, then `)` arrives and the top is `[`. That is not its partner, so return `false` at once ✓. Also try `"]"` and `"(("`, which reach the other two checks. A quick shortcut before the loop: a string of odd length can never be valid.

- **Variants:** **Min Add to Make Parentheses Valid** (921: counts unmatched opening
  and closing brackets rather than validating true/false), **Remove Invalid
  Parentheses** (301: uses BFS or backtracking with validity checks to find all
  minimal bracket removals), **Longest Valid Parentheses** (32: stores bracket
  indices in a stack to measure the maximum contiguous length of valid substrings).

---

### 🧩 Worked: 2. Min Stack ⭐

🔗 **[LeetCode 155 · Min Stack](https://leetcode.com/problems/min-stack/)** — *Medium*

**Medium · the "augment a stack with O(1) aggregate" pattern.**

**The question.** Build a stack that also answers "what is the smallest value in here now?", with every operation in O(1).

The failed first try, the idea and the code are in [Min-Stack](#-min-stack--o1-minimum). The trace below keeps the minimums on a second stack beside the values instead of in pairs. It is the same information, arranged differently, and some people find it easier to draw:

**State walkthrough:**

| Operation | Value stack | Min stack | Result |
|---|---|---|---|
| `push(-2)` | `[-2]` | `[-2]` | — |
| `push(0)` | `[-2,0]` | `[-2,-2]` | — |
| `push(-3)` | `[-2,0,-3]` | `[-2,-2,-3]` | — |
| `getMin()` | unchanged | unchanged | `-3` |
| `pop()` | `[-2,0]` | `[-2,-2]` | removes `-3` |
| `getMin()` | unchanged | unchanged | `-2 ✓` |

Storing one minimum per depth uses `O(n)` extra space but makes every operation
straightforward. The arithmetic-encoding variant uses one stack but is easier to
overflow and harder to explain, so prefer the paired-state design in interviews.

- **Variants:** **Max Stack** (716: `popMax` requires an O(log n) balanced tree or
  two heaps with lazy deletion rather than a single stack), **Min Queue** (LC 239
  pattern: tracks running extrema over a FIFO queue using a monotonic deque),
  **Arithmetic Encoding** (stores `2x - min` to achieve O(1) extra space at the risk
  of integer overflow).

---

### 🧩 Worked: 3. Daily Temperatures ⭐

🔗 **[LeetCode 739 · Daily Temperatures](https://leetcode.com/problems/daily-temperatures/)** — *Medium*

**Medium · the friendliest monotonic-stack problem — "next greater" in disguise.**

**The question.** For each day, how many days until a strictly warmer one, or 0 if none comes? For `[73,74,75,71,69,72,76,73]` the answer is `[1,1,4,2,1,1,0,0]`.

**The slow way.** From each day, look forward until it gets warmer: O(n²) for a long cooling spell.

**What is wasted?** The 71 and the 69 are both waiting for the 72, and each searches for it alone. This is [next greater element](#-the-monotonic-stack--the-centrepiece) with one change: the answer is a distance, so subtract positions instead of storing the value.

```kotlin
// LC 739 — Daily Temperatures
fun dailyTemperatures(temperatures: IntArray): IntArray {
    val result = IntArray(temperatures.size)
    val stack = ArrayDeque<Int>()                // indices, temps decreasing
    for (today in temperatures.indices) {
        while (stack.isNotEmpty() && temperatures[today] > temperatures[stack.last()]) {
            val earlierDay = stack.removeLast()
            result[earlierDay] = today - earlierDay   // distance, not value
        }
        stack.addLast(today)
    }
    return result
}
```

**Dry run** on `temperatures = [73, 74, 75, 71, 69, 72, 76, 73]`:

| today | temperatures[today] | Action & pops (earlierDay → wait) | stack (indices) | result so far |
|---|---|---|---|---|
| 0 | 73 | stack empty → push `0` | `[0]` | `[0,0,0,0,0,0,0,0]` |
| 1 | 74 | pop `0`: wait=`1-0=1`; push `1` | `[1]` | `[1,0,0,0,0,0,0,0]` |
| 2 | 75 | pop `1`: wait=`2-1=1`; push `2` | `[2]` | `[1,1,0,0,0,0,0,0]` |
| 3 | 71 | `71 > 75` false → push `3` | `[2,3]` | `[1,1,0,0,0,0,0,0]` |
| 4 | 69 | `69 > 71` false → push `4` | `[2,3,4]` | `[1,1,0,0,0,0,0,0]` |
| 5 | 72 | pop `4`: wait=`1`; pop `3`: wait=`2`; push `5` | `[2,5]` | `[1,1,0,2,1,0,0,0]` |
| 6 | 76 | pop `5`: wait=`1`; pop `2`: wait=`4`; push `6` | `[6]` | `[1,1,4,2,1,1,0,0]` |
| 7 | 73 | `73 > 76` false → push `7` | `[6,7]` | `[1,1,4,2,1,1,0,0]` |

Result: `result = [1, 1, 4, 2, 1, 1, 0, 0] ✓`. **⏱️** O(n): each index is pushed and
popped at most once.

- **Variants:** **Next Greater Element I** (496: precomputes next greater for all
  elements with a monotonic stack, then maps queries with a hash table), **Next
  Greater Element II** (503: scans a virtual `2n` range modulo `n` to find next
  greater elements in a circular array), **Online Stock Span** (901: computes
    the previous strictly greater element on push by popping smaller-or-equal
    elements and accumulating their span weights).

---

### 🧩 Worked: 4. Largest Rectangle in Histogram ⭐

🔗 **[LeetCode 84 · Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/)** — *Hard*

**Hard · the monotonic-stack problem interviewers use to separate the field.**

**The question.** Bars of width 1 stand side by side. What is the area of the largest rectangle that fits inside them? For `[2,1,5,6,2,3]` it is 10, from the bars 5 and 6.

The full derivation is in [the section above](#-largest-rectangle-in-histogram--the-hard-one-explained-properly): try each bar as the shortest in the rectangle, and find its nearest shorter bar on each side with a stack. In an interview, say the O(n²) version first and name the repeated search; the stack then has a reason to exist.

Now test the case people doubt, **equal heights**: `[2, 2, 2]`, where the answer must be 6. The loop pops only strictly taller bars, so all three wait until the final 0 arrives.

| Popped | New top (left blocker) | Width | Area |
|---|---|---:|---:|
| position 2, height 2 | position 1, which is *equal*, not shorter | `3 − 1 − 1 = 1` | 2, too small |
| position 1, height 2 | position 0 | `3 − 0 − 1 = 2` | 4, too small |
| position 0, height 2 | none | 3 | **6** ✓ |

The first two results are wrong for those bars, and it does not matter. The leftmost of the equal bars is popped last and sees the full width, and we keep the maximum.

**Complexity.** O(n) time and space: each bar is pushed and popped once.

- **Variants:** **Maximal Rectangle** (85: accumulates consecutive 1s down each
  column and applies LC 84 row-by-row), **Maximal Square** (221: finds the largest
  square of 1s using 2D dynamic programming rather than histogram stacks),
  **Trapping Rain Water** (42: computes water trapped between boundary walls using a
  decreasing monotonic stack or two pointers).

---

### 🧩 Worked: 5. Sliding Window Maximum ⭐

🔗 **[LeetCode 239 · Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/)** — *Hard*

**Hard · the monotonic *deque* archetype; beats heap and brute force.**

**The question.** Return the maximum of every window of `k` neighbouring values. For `[1,3,-1,-3,5,3,6,7]` and `k = 3` the answer is `[3,3,5,5,6,7]`.

The code and a trace are in [the monotonic deque](#-the-monotonic-deque--sliding-window-maximum). Try these three questions before moving on:

- *Why store positions and not values?* Because the front must be removed when it leaves the window, and only its position tells you when that is.
- *Why `if` for the front but `while` for the back?* The window moves one step at a time, so at most one position expires per step. A large new value can make many old ones useless.
- *What happens on `[5,4,3,2,1]` with `k = 3`?* Nothing is ever useless on arrival, so the deque grows to 3 and then loses one at the front each step. The answer is `[5,4,3]`.

**Complexity.** O(n) time, O(k) space. A max-heap that skips expired entries when they reach the top is O(n log n), since expired entries deeper down can pile up; an ordered map with counts gives O(n log k).

- **Variants:** **Sliding Window Minimum** (mirror problem: maintain an increasing
  deque where smaller elements dominate), **Shortest Subarray with Sum ≥ K** (862:
  maintains a monotonic deque over prefix sums to find shortest valid intervals),
  **Constrained Subsequence Sum** (1425: monotonic deque tracks optimal DP transitions
  within `k` steps), **Jump Game VI** (1696: slides a window of size `k` over DP scores).

---

### 🧩 Worked: 6. Implement Queue using Stacks

🔗 **[LeetCode 232 · Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/)** — *Easy*

**Easy · the amortised-analysis teaching problem.**

**The question.** Build a first-in, first-out queue using only stacks. After `push(1)`, `push(2)`, both `peek()` and `pop()` give 1.

The derivation is in [Queue using two stacks](#queue-using-two-stacks--the-amortised-o1-classic): pouring reverses the order, and pouring *back* is the wasted work.

**Operation walkthrough:**

| Operation | `inStack` | `outStack` | Returned |
|---|---|---|---|
| `push(1)` | `[1]` | `[]` | — |
| `push(2)` | `[1,2]` | `[]` | — |
| `peek()` | `[]` after transfer | `[2,1]` (top is 1) | `1` |
| `pop()` | `[]` | `[2]` | `1` |
| `empty()` | `[]` | `[2]` | `false ✓` |

Do not transfer while `outStack` still has elements: those elements are already in
the correct FIFO order. Waiting until `outStack` is empty is what gives amortised
`O(1)` rather than `O(n)` on every operation.

- **Variants:** **Implement Stack using Queues** (225: lacks an amortised O(1)
  trick, requiring either O(n) push rotation or O(n) pop transfer), **Design Circular
  Queue** (622: uses a fixed-capacity ring buffer with modular arithmetic and an
  explicit size field), **Design Circular Deque** (641: supports double-ended push
  and pop on a circular array buffer in O(1) time).

---

### The rest — drill these

#### [844 · Backspace String Compare](https://leetcode.com/problems/backspace-string-compare/) — Easy

- **What it asks.** Given two strings `s` and `t` containing letters and `'#'`, return `true` if they are equal after typing both into text editors where `'#'` acts as a backspace.
- **Signal.** "Backspace character deletes previous", recent character cancellation.
- **Approach.** Each backspace cancels the most recently typed uncancelled character, which follows LIFO order. Iterate through each string using a stack: push ordinary characters, and pop the top character whenever `'#'` is seen. Comparing the two final stacks determines equality. Alternatively, scan backwards from the ends of both strings with two pointers, tracking accumulated `'#'` counts to skip deleted characters without allocating extra space.
- **Complexity.** `O(n + m)` time, `O(n + m)` space with stacks (or `O(1)` extra space backwards).
- **Watch out.** A `'#'` on an empty editor deletes nothing; do not pop an empty stack or move backwards past index zero.

#### [496 · Next Greater Element I](https://leetcode.com/problems/next-greater-element-i/) ⭐ — Easy

- **What it asks.** Given two integer arrays `nums1` and `nums2` where `nums1` is a subset of `nums2`, return an array of the next greater element in `nums2` for each element in `nums1`.
- **Signal.** "Next greater element" for elements in an array, queried by subset.
- **Approach.** Find the next greater element for *every* value in `nums2` in a single pass using a monotonic decreasing stack of values. When `nums2[i]` exceeds the stack top, `nums2[i]` is the first greater element to that top's right. The top is popped because its query is permanently answered, and `nums2[i]` dominates it for any future element further right. Record each `popped -> nums2[i]` match in a hash map, then look up each query in `nums1`.
- **Complexity.** `O(n + m)` time, `O(n)` space where `n = nums2.size` and `m = nums1.size`.

#### [150 · Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) ⭐ — Medium

- **What it asks.** Given an array of strings representing an arithmetic expression in Reverse Polish Notation (postfix), evaluate and return its integer value.
- **Signal.** Postfix arithmetic tokens where operators follow their operands.
- **Approach.** In postfix notation, every operator applies to the two most recently resolved operands. Scan tokens left to right: push numeric values onto an operand stack. When an operator arrives, pop the right operand `b`, then pop the left operand `a`, compute `a op b`, and push the result back. Because operands evaluate before their operators, the stack top always provides the exact subexpression values needed next.
- **Complexity.** `O(n)` time, `O(n)` space for the operand stack.
- **Watch out.** Operand order matters for non-commutative operators: the first popped element is the right operand `b`, so compute `a - b` and `a / b`, not `b - a` or `b / a`.

#### [394 · Decode String](https://leetcode.com/problems/decode-string/) ⭐ — Medium

- **What it asks.** Given an encoded string where `k[encoded_string]` repeats the inner string `k` times, return its fully decoded representation.
- **Signal.** Nested repetitions with brackets like `3[a2[c]]`.
- **Approach.** Brackets represent nested scopes where inner repetitions must resolve before their enclosing string can finish. Maintain two stacks: one for repeat counts `k` and one for the partial string built before the current `'['`. When `'['` arrives, push the current count and string, then reset both. When `']'` arrives, pop the previous string and repeat count, append the inner string repeated `k` times, and resume building the outer level.
- **Complexity.** Usually quoted as `O(input length + output length)`. That holds if text is appended to a `StringBuilder`. Rebuilding the outer string at every `]` copies it again, which can add a factor of the nesting depth.

#### [735 · Asteroid Collision](https://leetcode.com/problems/asteroid-collision/) — Medium

- **What it asks.** Given an array of integers representing asteroids where the sign indicates direction (positive right, negative left) and absolute value indicates size, return the state of the asteroids after all collisions.
- **Signal.** Moving objects in a row that collide only when moving toward each other.
- **Approach.** Asteroids moving right (positive) only collide if met by a subsequent asteroid moving left (negative). Push positive asteroids onto a stack. When a negative asteroid arrives, it collides with positive stack tops one by one: if the top is smaller, it explodes and pops; if equal, both explode; if larger, the incoming asteroid explodes. If all positive asteroids explode or the stack top is negative (moving left ahead of it), push the negative asteroid.
- **Complexity.** `O(n)` time, `O(n)` space. Each asteroid is pushed at most once and destroyed at most once.

#### [71 · Simplify Path](https://leetcode.com/problems/simplify-path/) — Medium

- **What it asks.** Given an absolute Unix-style file path string, transform it into its simplified, canonical path.
- **Signal.** Path resolution with directory traversal tokens `.` and `..`.
- **Approach.** Split the path by `/` into directory segments. An empty token or `.` represents the current directory and changes nothing. A `..` represents moving up one directory level, which undoes the most recent directory choice—modelled by popping the stack if non-empty. Any valid directory name pushes onto the stack. Finally, join the surviving directory names with `/` prefixed by a root `/`.
- **Complexity.** `O(n)` time, `O(n)` space where `n` is the path length.

#### [402 · Remove K Digits](https://leetcode.com/problems/remove-k-digits/) ⭐ — Medium

- **What it asks.** Given a non-negative integer represented as a string `num` and an integer `k`, return the smallest possible integer after removing `k` digits.
- **Signal.** "Smallest number after removing k digits", greedy place-value reduction.
- **Approach.** To minimise a number, smaller digits must appear at the highest place values (leftmost positions). Iterate through digits using a monotonic increasing stack. When the current digit is smaller than the stack top and removals remain (`k > 0`), pop the larger top: replacing a larger digit with a smaller digit at that position always produces a smaller overall number. After the loop, drop any remaining `k` digits from the stack top, strip leading zeros, and return `"0"` if empty.
- **Complexity.** `O(n)` time, `O(n)` space.
- **Watch out.** All-zero results or empty stacks after stripping leading zeros must return `"0"`, not an empty string.

#### [503 · Next Greater Element II](https://leetcode.com/problems/next-greater-element-ii/) — Medium

- **What it asks.** Given a circular integer array `nums`, return the next greater number for every element, wrapping around to the front if necessary.
- **Signal.** "Next greater element" in a circular or wrap-around array.
- **Approach.** Simulate wrapping around the array by scanning a doubled range of `2n` elements, indexing into the array with `i % n`. Maintain a monotonic decreasing stack of indices. Any index whose value is smaller than `nums[i % n]` pops and records `nums[i % n]` as its answer. Because every element gets a second chance to look past the array boundary, wrap-around candidates are found naturally without duplicating array memory.
- **Complexity.** `O(n)` time, `O(n)` space.
- **Watch out.** Only push indices during the first pass (`i < n`) to avoid pushing duplicate indices into the stack.

#### [227 · Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) ⭐ — Medium

- **What it asks.** Given a string `s` representing an expression with non-negative integers and operators `+`, `-`, `*`, `/` without parentheses, evaluate and return its integer value.
- **Signal.** Arithmetic string with mixed operator precedence and no brackets.
- **Approach.** Multiplication and division have higher precedence and must evaluate immediately, while addition and subtraction can be deferred. Scan characters tracking the current number and pending operator. When an operator or string end is reached, apply the pending operator: push signed numbers `+num` or `-num` for addition/subtraction; for `*` or `/`, pop the previous term, immediately multiply or divide by `num`, and push the product/quotient. The final answer is simply the sum of all terms in the stack.
- **Complexity.** `O(n)` time, `O(n)` space.
- **Watch out.** In integer division, Kotlin truncates toward zero; evaluate `stack.removeLast() / num` directly.

#### [907 · Sum of Subarray Minimums](https://leetcode.com/problems/sum-of-subarray-minimums/) — Medium

- **What it asks.** Given an array of integers `arr`, return the sum of the minimums of every contiguous subarray, modulo `10^9 + 7`.
- **Signal.** "Sum of subarray minimums", counting how many subarrays share an extremum.
- **Approach.** Instead of scanning every subarray, count how many subarrays have `arr[i]` as their minimum. Using monotonic stacks, find the distance `left[i]` to the previous smaller element and `right[i]` to the next smaller element. Element `arr[i]` remains the minimum for any subarray starting in its left window and ending in its right window, giving `left[i] * right[i]` subarrays. Break ties asymmetrically (strict `<` on left, `<=` on right) so duplicate values never claim the same subarray twice.
- **Complexity.** `O(n)` time, `O(n)` space.

#### [42 · Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) ⭐ — Hard

- **What it asks.** Given `n` non-negative integers representing an elevation map where the width of each bar is 1, compute how much water it can trap after raining.
- **Signal.** Water trapped between vertical elevation bars.
- **Approach.** Water collects in horizontal layers bounded between a left wall and a right wall. Maintain a monotonic decreasing stack of bar indices. When incoming bar `i` is taller than the stack top, the top bar forms the floor of a puddle. Pop it as `floor`; if the stack is now empty, no left wall exists to trap water. Otherwise, the new top is the left wall, and water added is `(min(height[left], height[i]) - floor) * (i - left - 1)`. Repeat until the stack invariant is restored.
- **Complexity.** `O(n)` time, `O(n)` space with stack (or `O(1)` space using two pointers).

#### [224 · Basic Calculator](https://leetcode.com/problems/basic-calculator/) — Hard

- **What it asks.** Given a string `s` representing a valid arithmetic expression containing integers, `+`, `-`, parentheses `(`, `)`, and spaces, evaluate and return its value.
- **Signal.** Arithmetic expression with nested parentheses and unary/binary signs, but no multiplication.
- **Approach.** Because only addition and subtraction exist, every number contributes positively or negatively based on preceding signs and enclosing parentheses. Maintain a running `result`, the current `sign` (`+1` or `-1`), and a stack of outer `(result, sign)` contexts. On `'('`, push the accumulated `result` and `sign` onto the stack, then reset both for the inner expression. On `')'`, pop the outer context and fold the inner result into it: `outerResult + outerSign * innerResult`.
- **Complexity.** `O(n)` time, `O(n)` space for the context stack.
- **Watch out.** Unary minuses like `-(2 + 3)` or `-5` require treating the sign as an operator attached to the next incoming number.

#### [85 · Maximal Rectangle](https://leetcode.com/problems/maximal-rectangle/) — Hard

- **What it asks.** Given a rows-by-cols binary matrix filled with `'0'`s and `'1'`s, find the largest rectangle containing only `'1'`s and return its area.
- **Signal.** "Maximal rectangle of 1s in a 2D grid."
- **Approach.** Treat each row of the matrix as the base of a histogram. Maintain an array `heights` of column size: for each row, if `matrix[r][c] == '1'`, increment `heights[c]` by 1; if `'0'`, reset `heights[c] = 0`. Each row's consecutive ones now form a histogram. Run the monotonic stack algorithm for Largest Rectangle in Histogram (LC 84) on each row's heights, tracking the maximum area found across all rows.
- **Complexity.** `O(rows * cols)` time, `O(cols)` space for the heights array and stack.

#### [636 · Exclusive Time of Functions](https://leetcode.com/problems/exclusive-time-of-functions/) — Medium

- **What it asks.** Given an integer `n` and a list of execution log strings from a single-threaded CPU, return the exclusive execution time of each function.
- **Signal.** Execution logs with `"start"` and `"end"` timestamps representing nested function calls.
- **Approach.** Functions execute on a single thread and form a call stack. Maintain a stack of active function IDs and a `prevTime` marker. On a `"start"` log at `timestamp`, if a function is already on the stack, credit `timestamp - prevTime` to that running function, then push the new function ID and set `prevTime = timestamp`. On an `"end"` log at `timestamp`, pop the finished function, credit `timestamp - prevTime + 1` to it, and set `prevTime = timestamp + 1` so resumed callers are not charged for child execution.
- **Complexity.** `O(logs)` time; `O(n + depth)` space, where `depth` is the deepest nesting of calls. A recursive function can be on the stack many times.

### Check your understanding

1. A browser has Back and Forward buttons. Which containers does it need, and what happens to Forward when you follow a new link?
2. For `[3, 1, 4, 1, 5]`, write the stack after each step of `nextGreater` and the result.
3. You need the *previous smaller* value for every position. Which values do you pop, and when do you read the answer?
4. In the two-stack queue, someone pours `inStack` onto `outStack` whenever `inStack` is not empty. Give a short sequence of operations that then returns the wrong item.
5. A monotonic deque keeps the maximum of the last 5 minutes of readings. No reading has arrived for 10 minutes. What does the front say, and what should the code do?

<details>
<summary>Answers</summary>

1. Two stacks. Back moves the current page to the Forward stack and pops the Back stack; Forward does the reverse. Following a new link pushes the current page onto Back and *empties* Forward, since those pages no longer follow from where you are.
2. Values on the stack: `3`; `3 1`; `4` (answers both 3 and 1 with 4); `4 1`; `5` (answers 1 and 4 with 5). Result `[4, 4, 5, 5, −1]`.
3. Pop while the top is greater than or equal to the new value. Then the top, if any, is the answer for the new value; read it before pushing. (Equal values are popped because an equal value is not smaller.)
4. `push 1`, `push 2`, `pop` (gives 1, leaving 2 in `outStack`), `push 3`, `pop`. Pouring now puts 3 on top of 2, and the pop gives 3 instead of 2.
5. It still shows an expired maximum, because expiry only happens when something arrives. Remove expired items from the front when the maximum is *read* as well, using the current time. Here that empties the deque, and an empty window has no maximum, so return `null` or "no data", not an old value.

</details>

**⭐ Must-do core:** Valid Parentheses (20) → Min Stack (155) → Daily Temperatures (739) → Largest Rectangle in Histogram (84) → Sliding Window Maximum (239). They go from plain matching to storing extra information, then to monotonic structures.

**What you can do now.** You can choose between a stack, a queue and a deque by asking which waiting item comes next, and turn "for each item, find the next one that…" into a single pass. Next, [10 · Linked Lists](10-linked-lists.md) looks at a different way of storing a sequence, in which every item knows where the next one is.

---

## 📚 References & further reading

**Deep dives**
- [Stack (Wikipedia)](https://en.wikipedia.org/wiki/Stack_%28abstract_data_type%29) — LIFO semantics and the classic applications.
- [Queue (Wikipedia)](https://en.wikipedia.org/wiki/Queue_%28abstract_data_type%29) — FIFO and circular-buffer implementations.
- [Minimum stack / minimum queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) — monotonic stack/deque for O(n) range extremes.
- [Monotonic stacks (USACO Guide)](https://usaco.guide/gold/stacks) — the "next greater element" pattern with problems.

**Visualise it**
- [USFCA · Stack (array)](https://www.cs.usfca.edu/~galles/visualization/StackArray.html) — push/pop animated on a fixed buffer.
- [USFCA · Queue (array)](https://www.cs.usfca.edu/~galles/visualization/QueueArray.html) — enqueue/dequeue with wraparound.

**Kotlin/JVM docs**
- [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/) — one type for stack, queue and deque (`addLast` / `removeLast` / `removeFirst`).
- [Java · ArrayDeque](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/ArrayDeque.html) — why it beats `Stack` and `LinkedList` on the JVM.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 20 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | [AlgoMonster #20](https://algo.monster/liteproblems/20) | Easy | ⭐ 🧩 Worked — stack bracket matching |
| 32 | [Longest Valid Parentheses](https://leetcode.com/problems/longest-valid-parentheses/) | [AlgoMonster #32](https://algo.monster/liteproblems/32) | Hard | Variant of 20 — index stack measuring longest valid substring |
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | [AlgoMonster #42](https://algo.monster/liteproblems/42) | Hard | ⭐ 🧩 Worked pattern + drill — horizontal water layers via decreasing index stack |
| 71 | [Simplify Path](https://leetcode.com/problems/simplify-path/) | [AlgoMonster #71](https://algo.monster/liteproblems/71) | Medium | Drill — directory-segment stack (`..` pops) |
| 84 | [Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/) | [AlgoMonster #84](https://algo.monster/liteproblems/84) | Hard | ⭐ 🧩 Worked — non-decreasing height stack + sentinel flush |
| 85 | [Maximal Rectangle](https://leetcode.com/problems/maximal-rectangle/) | [AlgoMonster #85](https://algo.monster/liteproblems/85) | Hard | Drill — row-by-row histogram heights into LC 84 |
| 150 | [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | [AlgoMonster #150](https://algo.monster/liteproblems/150) | Medium | ⭐ Drill + template — postfix operand stack |
| 155 | [Min Stack](https://leetcode.com/problems/min-stack/) | [AlgoMonster #155](https://algo.monster/liteproblems/155) | Medium | ⭐ 🧩 Worked — paired `(value, runningMin)` stack in O(1) |
| 221 | [Maximal Square](https://leetcode.com/problems/maximal-square/) | [AlgoMonster #221](https://algo.monster/liteproblems/221) | Medium | Variant of 84 — 2D DP contrast when side lengths must match |
| 224 | [Basic Calculator](https://leetcode.com/problems/basic-calculator/) | [AlgoMonster #224](https://algo.monster/liteproblems/224) | Hard | Drill + walkthrough — `(result, sign)` context stack on parentheses |
| 225 | [Implement Stack using Queues](https://leetcode.com/problems/implement-stack-using-queues/) | [AlgoMonster #225](https://algo.monster/liteproblems/225) | Easy | Stack↔Queue template + variant — single-queue O(n) push rotation |
| 227 | [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) | [AlgoMonster #227](https://algo.monster/liteproblems/227) | Medium | ⭐ Drill + template — signed-term stack applying `*` and `/` immediately |
| 232 | [Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/) | [AlgoMonster #232](https://algo.monster/liteproblems/232) | Easy | 🧩 Worked — lazy `inStack` → `outStack` transfer in amortised O(1) |
| 239 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | [AlgoMonster #239](https://algo.monster/liteproblems/239) | Hard | ⭐ 🧩 Worked — decreasing index deque in O(n) |
| 301 | [Remove Invalid Parentheses](https://leetcode.com/problems/remove-invalid-parentheses/) | [AlgoMonster #301](https://algo.monster/liteproblems/301) | Hard | Variant of 20 — BFS / backtracking for minimal bracket removals |
| 394 | [Decode String](https://leetcode.com/problems/decode-string/) | [AlgoMonster #394](https://algo.monster/liteproblems/394) | Medium | ⭐ Drill — count + prefix-string stacks for nested `k[...]` scopes |
| 402 | [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) | [AlgoMonster #402](https://algo.monster/liteproblems/402) | Medium | ⭐ Drill — greedy monotonic increasing digit stack |
| 496 | [Next Greater Element I](https://leetcode.com/problems/next-greater-element-i/) | [AlgoMonster #496](https://algo.monster/liteproblems/496) | Easy | ⭐ Drill — decreasing stack precomputation + query HashMap |
| 503 | [Next Greater Element II](https://leetcode.com/problems/next-greater-element-ii/) | [AlgoMonster #503](https://algo.monster/liteproblems/503) | Medium | Drill — decreasing index stack over a `2n` circular scan |
| 622 | [Design Circular Queue](https://leetcode.com/problems/design-circular-queue/) | [AlgoMonster #622](https://algo.monster/liteproblems/622) | Medium | Queue template + variant — fixed-array ring buffer with explicit `size` |
| 636 | [Exclusive Time of Functions](https://leetcode.com/problems/exclusive-time-of-functions/) | [AlgoMonster #636](https://algo.monster/liteproblems/636) | Medium | Drill — active call-ID stack crediting exclusive time deltas |
| 641 | [Design Circular Deque](https://leetcode.com/problems/design-circular-deque/) | [AlgoMonster #641](https://algo.monster/liteproblems/641) | Medium | Variant of 232 — double-ended operations on a circular buffer |
| 678 | [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | [AlgoMonster #678](https://algo.monster/liteproblems/678) | Medium | Classic-stack table — `[minOpen, maxOpen]` interval tracking with `*` |
| 716 | [Max Stack](https://leetcode.com/problems/max-stack/) 🔒 | [AlgoMonster #716](https://algo.monster/liteproblems/716) | Hard | Variant of 155 — `popMax` needs balanced tree or lazy heaps |
| 735 | [Asteroid Collision](https://leetcode.com/problems/asteroid-collision/) | [AlgoMonster #735](https://algo.monster/liteproblems/735) | Medium | Drill — right-moving stack colliding against incoming negatives |
| 739 | [Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | [AlgoMonster #739](https://algo.monster/liteproblems/739) | Medium | ⭐ 🧩 Worked — decreasing index stack recording wait distances |
| 772 | [Basic Calculator III](https://leetcode.com/problems/basic-calculator-iii/) 🔒 | [AlgoMonster #772](https://algo.monster/liteproblems/772) | Hard | Calculator table — precedence term stack + recursive/parenthesis frames |
| 844 | [Backspace String Compare](https://leetcode.com/problems/backspace-string-compare/) | [AlgoMonster #844](https://algo.monster/liteproblems/844) | Easy | Drill — character stack popping on `#` (or reverse two-pointer) |
| 862 | [Shortest Subarray with Sum at Least K](https://leetcode.com/problems/shortest-subarray-with-sum-at-least-k/) | [AlgoMonster #862](https://algo.monster/liteproblems/862) | Hard | Variant of 239 — monotonic increasing deque over prefix sums |
| 901 | [Online Stock Span](https://leetcode.com/problems/online-stock-span/) | [AlgoMonster #901](https://algo.monster/liteproblems/901) | Medium | Variant of 739 — previous strictly greater via `(price, span)` stack |
| 907 | [Sum of Subarray Minimums](https://leetcode.com/problems/sum-of-subarray-minimums/) | [AlgoMonster #907](https://algo.monster/liteproblems/907) | Medium | 🧩 Worked pattern + drill — asymmetric `<` / `<=` monotonic boundary contribution |
| 921 | [Minimum Add to Make Parentheses Valid](https://leetcode.com/problems/minimum-add-to-make-parentheses-valid/) | [AlgoMonster #921](https://algo.monster/liteproblems/921) | Medium | Classic-stack table + variant of 20 — count unmatched openers and closers |
| 1047 | [Remove All Adjacent Duplicates In String](https://leetcode.com/problems/remove-all-adjacent-duplicates-in-string/) | [AlgoMonster #1047](https://algo.monster/liteproblems/1047) | Easy | Classic-stack table — push character, or pop when equal to stack top |
| 1425 | [Constrained Subsequence Sum](https://leetcode.com/problems/constrained-subsequence-sum/) | [AlgoMonster #1425](https://algo.monster/liteproblems/1425) | Hard | Variant of 239 — monotonic deque over DP states within window `k` |
| 1696 | [Jump Game VI](https://leetcode.com/problems/jump-game-vi/) | [AlgoMonster #1696](https://algo.monster/liteproblems/1696) | Medium | Variant of 239 — sliding-window maximum over reachable DP scores |
| 2104 | [Sum of Subarray Ranges](https://leetcode.com/problems/sum-of-subarray-ranges/) | [AlgoMonster #2104](https://algo.monster/liteproblems/2104) | Medium | Variant of 907 — subarray max-contribution sum minus min-contribution sum |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [08 · Sorting & Intervals](08-sorting-and-intervals.md) | [README](README.md) | [10 · Linked Lists](10-linked-lists.md) |
