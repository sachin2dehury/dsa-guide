# 09 · Stacks, Queues & Monotonic Structures

> **A stack is the "undo" of algorithms and a queue is its "fair queue" sibling —
> but the real interview payoff is the *monotonic* stack and deque.** They turn a
> whole class of O(n²) "for each element, look left/right until…" problems into a
> single O(n) pass. Next-greater-element, histogram rectangles, trapping rain water,
> sliding-window maximum: all the same trick wearing different clothes. Master the
> invariant once and you unlock a dozen "hard" problems.

> 🧠 **Reframe:** Stacks and queues are not about storage — they are about **who waits and in what order**. A stack remembers nested obligations (*most-recent-first*), a queue preserves fair arrival order (*oldest-first*), and a **monotonic** structure evicts any waiting candidate the moment a newer arrival permanently dominates it, turning quadratic lookaheads into `O(n)` single passes.

**In this chapter:**
[Question decoding](#-question-decoding--what-ordering-must-be-remembered) ·
[Stack](#-stack--lifo) ·
[Queue & Deque](#-queue--deque--fifo) ·
[Stack↔Queue designs](#-designing-one-from-the-other) ·
[Min-Stack](#-min-stack--o1-minimum) ·
[Classic stack apps](#-classic-stack-applications) ·
[Monotonic stack](#-the-monotonic-stack--the-centrepiece) ·
[Monotonic deque](#-the-monotonic-deque--sliding-window-maximum) ·
[Recursion & the call stack](#-the-call-stack--recursion-as-an-explicit-stack) ·
[Problem set](#-problem-set--stacks-queues--monotonic-structures) ·
[Problem index](#-problem-index)

---

## 🧭 Question decoding — what ordering must be remembered?

Stack and queue questions become much easier when you stop asking *"Which data
structure is this?"* and ask *"Which unresolved item must be revisited first?"*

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

Prompt: *For every temperature, return how many positions later the first
strictly warmer temperature occurs; return zero if none exists.*

1. **Expected output shape:** an array aligned with the input, so store indices,
   not only temperatures.
2. **Relationship direction:** each day asks about the future/right side.
3. **Baseline:** scan right from every index, `O(n²)`.
4. **Repeated work:** many earlier days wait for the same newly warmer day.
5. **Safe discard rule:** when day `i` is warmer than the stack top, it is the
   first warmer day for that top because every index between them was processed
   and failed to pop it.
6. **Invariant:** temperatures at stack indices are non-increasing from bottom to
   top; each index is pushed and popped at most once, so total time is `O(n)`.

That final invariant is the difference between recognising a memorised title and
being able to derive the algorithm from an unfamiliar prompt.

---

## 📚 Stack — LIFO

### In one line
A **last-in, first-out (LIFO)** abstract data type (ADT): you can only touch the
**top**. Push adds a top, pop removes the top, peek reads it.

### 🌍 Real-world analogy
A stack of cafeteria trays on a spring-loaded dispenser. You set a clean tray on top
and visitors take from the top. The tray placed down most recently is always the
first one picked up, while the bottom tray waits until everything above it is cleared.

### 🧠 Why it works — the ordering guarantee
The single invariant — **only the most recently added, not-yet-removed element is
accessible** — is precisely what you need to "remember to come back to something
later, most-recent-first." That's why it models nested structure (brackets, recursion,
DOM). All operations are **O(1)** because they touch one end.

```mermaid
flowchart TD
    subgraph "Stack (top = last in)"
    topItem["30  ← top (peek/pop here)"]
    middleItem["20"]
    bottomItem["10  ← bottom"]
    end
    topItem --- middleItem --- bottomItem
    Push["push(40) → 40 on top"] -.-> topItem
    Pop["pop() → returns 30"] -.-> topItem
```

### ⚠ In Kotlin: use `ArrayDeque`, **never** `java.util.Stack`

`java.util.Stack` still exists, but it is a legacy class you should avoid:

- It **extends `Vector`**, so **every operation is `synchronized`** — you pay for
  thread-safety you don't need on a single thread.
- **It iterates in the *wrong* order.** Iterating a `Stack` (or `Vector`) yields
  elements **bottom-to-top** (insertion order), which is the opposite of what "walk
  the stack" implies. This causes real, subtle bugs.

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
> 💡 `java.util.ArrayDeque` also **forbids `null`** (it uses `null` as its empty
> sentinel — a dummy marker value used to signal that the container is empty). If you
> must store nulls, use a different structure.

### ⏱ Complexity
push / pop / peek / isEmpty: **O(1)** amortised (array-backed deque may resize, but
amortised O(1)). Space O(n).

### Array vs linked implementation

| | Array-backed (`ArrayDeque`) | Linked-list-backed |
|---|---|---|
| Access pattern | contiguous → **cache-friendly** | pointer-chasing → cache-hostile |
| Resize | occasional O(n) doubling (amortised O(1)) | never resizes |
| Memory | one array, low overhead | a node + pointer per element |
| Verdict | **default choice** | only if you need node-splicing (see [linked lists](10-linked-lists.md)) |

> 🏭 **Where this is actually used.** Text editors use stacks for undo/redo buffers,
while web browsers maintain them for back/forward page navigation. Compilers and
language runtimes use call stacks to manage subroutine scopes and evaluate nested
arithmetic expressions.

> 📖 **Go deeper:** [Stack (Wikipedia)](https://en.wikipedia.org/wiki/Stack_%28abstract_data_type%29) · [USFCA · Stack visualiser](https://www.cs.usfca.edu/~galles/visualization/StackArray.html) · [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/)

---

## 🎫 Queue & Deque — FIFO

### In one line
A **first-in, first-out (FIFO)** line: enqueue at the back, dequeue from the front. A
**deque** (double-ended queue, pronounced "deck") lets you add/remove at **both** ends.

### 🌍 Real-world analogy
A single-file cinema ticket line where newcomers join at the back and the person at
the front is served first. A deque is an open train boarding platform where passengers
can embark or disembark from either the front or the rear doors independently.

### 🧠 Why it works
FIFO preserves **arrival order**, which is exactly what you need for
breadth-first search ([BFS](13-graphs-fundamentals.md)), scheduling, and
buffering. A deque generalises both stack and queue: use one end → stack; use both
ends → queue. `ArrayDeque` implements *all* of these in O(1).

```kotlin
fun demoQueueAndDeque() {
    val queue = ArrayDeque<Int>()
    queue.addLast(1); queue.addLast(2)       // enqueue at back
    val front = queue.first()                // peek front → 1
    val output = queue.removeFirst()         // dequeue    → 1
    // As a deque, all four ends are O(1):
    queue.addFirst(0); queue.removeLast()
    // Java note: java.util.ArrayDeque uses offer/poll (queue) or push/pop (stack).
}
```

### The circular buffer — and the full/empty ambiguity

A fixed-size array queue wraps `head`/`tail` around with modular arithmetic. This is
how ring buffers, bounded producer/consumer queues, and **Design Circular Queue**
(LC 622) work.

```mermaid
flowchart LR
    subgraph "Ring buffer, capacity 6"
    S0["idx0"] --- S1["idx1: head→"] --- S2["idx2"] --- S3["idx3"] --- S4["idx4: ←tail"] --- S5["idx5"]
    end
    S5 -. "wraps to" .-> S0
```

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
All ends O(1). Ring buffer is O(1) time and **O(capacity) fixed space** — no garbage
collection (GC) churn, which is why real-time systems love it.

> 🏭 **Where this is actually used.** Operating system schedulers use FIFO queues to dispatch
threads fairly, and web servers use bounded request queues to absorb traffic spikes.
Real-time media pipelines and network drivers use circular ring buffers to stream audio
and network packets without garbage collection pauses.

> 📖 **Go deeper:** [Queue (Wikipedia)](https://en.wikipedia.org/wiki/Queue_%28abstract_data_type%29) · [USFCA · Queue visualiser](https://www.cs.usfca.edu/~galles/visualization/QueueArray.html) · [Java · ArrayDeque](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/ArrayDeque.html)

---

## 🔄 Designing one from the other

### Queue using two stacks — the amortised O(1) classic

#### In one line
Use an **`inStack`** for pushes and an **`outStack`** for pops; pour `inStack → outStack`
(which reverses order) only when `outStack` runs empty.

#### 🌍 Real-world analogy
Two vertical Pringles tubes standing side by side. When you drop chips into the intake
tube, the newest chip sits on top. To retrieve the oldest chip from the bottom, you pour
the entire intake tube upside-down into the output tube: the oldest chip now sits on top,
ready to be taken first.

#### 🧠 Why it works — the accounting (amortised) argument
Pushing onto a stack then popping it **reverses** order — do it twice and you get FIFO.
The subtlety is cost: a single `dequeue` can trigger a full transfer of `k` elements,
appearing to take O(n) time.

However, **each element performs at most four primitive stack operations** across its
whole life: push onto `inStack`, pop from `inStack`, push onto `outStack`, and final
pop from `outStack`. Summed over `m` operations this is still O(m) total work,
yielding **amortised O(1) per operation** (cost is prepaid across many calls).

Formally, use potential **`Φ = 2 · size(inStack)`**. A push has real cost 1 and raises
potential by 2, so its amortised cost is 3. A dequeue that transfers `k` elements
has real cost `2k + 1` (pop/push each transferred item, then pop the answer) and
drops potential by `2k`, so its amortised cost is 1. A dequeue from a non-empty
`outStack` also costs 1. The expensive transfer is pre-paid by earlier pushes.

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

Symmetric but less pretty: either make **push** O(n) (enqueue, then rotate the queue so
the newest is at the front) or make **pop** O(n). There's no amortised-O(1) trick here
the way there is for the two-stack queue — mention that asymmetry if asked.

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
Okasaki's banker's queue — two singly-linked stacks — for amortised constant-time FIFO;
Clojure's `PersistentQueue` is built on a front/rear pair of this kind.

> 📖 **Go deeper:** [Queue using Stacks (LC 232)](https://leetcode.com/problems/implement-queue-using-stacks/) · [Stack using Queues (LC 225)](https://leetcode.com/problems/implement-stack-using-queues/) · [Amortised analysis](06-two-pointers-and-sliding-window.md#-amortised-analysis-why-a-nested-while-is-still-on)

---

## 📉 Min-Stack — O(1) minimum

### In one line
A stack that also returns its **current minimum in O(1)** at any time, surviving pushes
and pops.

### 🌍 Real-world analogy
A stack of heavy storage crates where each crate receives a sticky note stating the
minimum weight seen up to that layer. When inspecting the stack, the note on the top crate
instantly reveals the minimum weight of all crates below it. Lifting crates off the top
automatically exposes the prior level's note without re-weighing anything.

### 🧠 Why it works — two encodings

**Encoding A — pair each value with the running min (O(n) extra metadata):** every entry stores
`(value, minSoFar)`. Because the min at any depth was frozen when that element was
pushed, popping restores the previous min for free. Dead simple, always correct.

**Encoding B — the arithmetic trick (O(1) extra metadata):** keep a single `min`. When
pushing `x < min`, push an **encoded** value `2x − min` (which is `< x < min`) and set
`min = x`. On pop, if the popped encoded value `< min`, you know it *was* a
new-minimum marker, so the value returned is `min` and you **restore `min = 2·min −
encoded`**.

Clever, O(1) metadata beyond the required stack entries, but the encoding can
**overflow** — use `Long`. Both designs still store O(n) entries in total.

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
- *"Make a max-stack too."* → symmetric; or store both min and max per entry.
- *"Support `popMax` in O(log n)?"* → that's **Max Stack** (LC 716), needs a balanced
  tree / two heaps — a different structure.

> 🏭 **Where this is actually used.** A min-tracking stack fits any nested-scope structure
that must report the extreme over the currently open frames in O(1) — resource or limit
stacks in interpreters, for instance — rather than rescanning the whole stack each query.

> 📖 **Go deeper:** [Min-Stack / Min-Queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) · [Min Stack (LC 155)](https://leetcode.com/problems/min-stack/) · [Max Stack (LC 716)](https://leetcode.com/problems/max-stack/)

---

## 🧮 Classic stack applications

The stack's superpower is **matching nested structure** and **deferring work until you
see a closing signal**.

### Balanced parentheses

#### 🌍 Real-world analogy
Russian nesting dolls (matryoshka) or nested cardboard boxes. Every box you open
creates an obligation to close it, and the innermost box must be sealed before you can
close the outer box holding it. Finding an outer lid before the inner box is closed
immediately breaks the nesting contract.

#### 🧠 Why it works
Every opening bracket is an obligation; the stack holds the **unclosed** ones in the
exact order they must close. A closer must match the **most recent** opener (the top) —
LIFO is literally the definition of correct nesting. Empty stack at the end ⇔ balanced.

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

Evaluating arithmetic is the stack's showcase. Know the three shapes:

| Problem | Operators | Technique |
|---------|-----------|-----------|
| Evaluate RPN (LC 150) | already postfix | push operands, pop two per operator |
| [Basic Calculator](https://leetcode.com/problems/basic-calculator/) (LC 224) | `+ - ( )` | **sign stack**: push (result, sign) on `(` |
| [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) (LC 227) | `+ - * /` | stack of terms; apply `* /` immediately, defer `+ -` |
| [Basic Calculator III](https://leetcode.com/problems/basic-calculator-iii/) (LC 772) | all + `( )` | combine II with recursion/stack on parentheses |

**Reverse Polish Notation** is the cleanest — no precedence, no parentheses, just a
stack:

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

With only `+`, `-`, and parentheses, keep a running `result` and `sign`. On `(`,
save the outer `(result, sign)` and start a fresh inner expression. On `)`, fold
the inner result back into the saved outer expression.

For `1-(2-3)`, the expected answer is `2`:

| Input event | Action | `result`, `sign` | Saved stack |
|---|---|---|---|
| `1-` | add `+1`; next sign is `-1` | `1, -1` | `[]` |
| `(` | save outer result and sign; reset | `0, +1` | `[1,-1]` |
| `2-3` | evaluate inner expression | `-1, -1` | `[1,-1]` |
| `)` | `outerResult + outerSign * inner` | `1 + (-1 * -1) = 2 ✓` | `[]` |

**Which calculator shape?**

| Prompt features | Use | Main pitfall |
|---|---|---|
| Postfix tokens | operand stack | reversed operands for `-` and `/` |
| `+ - * /`, no parentheses | term stack | apply precedence when a number ends |
| `+ -` with parentheses | sign/context stack | unary minus and nested signs |
| all operators + parentheses | recursive parser or operator/value stacks | precedence and matching `)` |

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

> 🏭 **Where this is actually used.** Editors, linters and parsers track delimiter pairs
with a stack, which is how an unbalanced bracket is reported at the point it goes wrong.
Expression and formula evaluators use operator stacks via Dijkstra's shunting-yard
algorithm to turn infix arithmetic into a tree or postfix form.

> 📖 **Go deeper:** [Evaluate RPN (LC 150)](https://leetcode.com/problems/evaluate-reverse-polish-notation/) · [Basic Calculator II (LC 227)](https://leetcode.com/problems/basic-calculator-ii/) · [Decode String (LC 394)](https://leetcode.com/problems/decode-string/)

> 🔗 **From matching pairs to resolving dominance:** In bracket and expression problems, one closing token resolves *one* opening token. What if a single new arrival could resolve *dozens* of waiting elements at once — and prove that those elements never need to be checked again?

---

## 🔺 The monotonic stack — the centrepiece

### In one line
A stack whose values remain **monotonic — non-increasing or non-decreasing** by
discarding candidates that can never be an answer again. It computes the **next
greater element** (the first strictly larger value to the right) or previous
greater/smaller for *every* element in a single **O(n)** pass.

### 🌍 Real-world analogy
A row of spectators watching for approaching parade floats. When a taller float arrives,
it completely blocks the view of every shorter float that arrived before it, so those
shorter floats are hidden and can never be the tallest barrier again. Spectators
discard all shorter entries and record the new taller arrival as their boundary.

### 🧠 Why it works — the invariant and the O(n) argument

> **Invariant:** the stack holds **indices whose values are monotonic** (strict or
> non-strict depending on whether equal elements are popped; see table below). When a new
> element `numbers[index]` breaks the monotonic order, **every index it evicts has
> just found its answer — and that answer is `index`.**

The time complexity is **amortised O(n)**: even though the inner `while` loop can
pop multiple elements in a single step, **each index is pushed onto the stack
exactly once and popped at most once** across the entire scan. Total pops cannot
exceed total pushes (at most `n`), so the inner loop performs at most `n`
operations across all iterations combined.

The four canonical queries map to a *direction* and a *pop rule*:

```mermaid
flowchart TD
    queryChoice["What do you need for each element?"] --> nextGreaterChoice["Next GREATER →<br/>non-increasing stack<br/>pop while numbers(stack.last()) < numbers(index)"]
    queryChoice --> nextSmallerChoice["Next SMALLER →<br/>non-decreasing stack<br/>pop while numbers(stack.last()) > numbers(index)"]
    queryChoice --> previousGreaterChoice["Prev GREATER →<br/>decreasing stack<br/>pop while numbers(stack.last()) ≤ numbers(index), then stack.last() is answer"]
    queryChoice --> previousSmallerChoice["Prev SMALLER →<br/>increasing stack<br/>pop while numbers(stack.last()) ≥ numbers(index), then stack.last() is answer"]
```

> 🤔 **In plain English — the four-way table**

| You want, for each value | Stack (bottom→top) | While pushing `index`, pop while | Answer is computed… |
|------------------------|--------------------|------------------------------|---------------------|
| **Next greater** | non-increasing (equals may remain) | `numbers[stack.last()] < numbers[index]` | …**on pop**: popped's next-greater = `numbers[index]` |
| **Next smaller** | non-decreasing (equals may remain) | `numbers[stack.last()] > numbers[index]` | …**on pop**: popped's next-smaller = `numbers[index]` |
| **Previous greater** | strictly decreasing | `numbers[stack.last()] ≤ numbers[index]` | …**on push**: new stack top (after popping) = prev-greater of `numbers[index]` |
| **Previous smaller** | strictly increasing | `numbers[stack.last()] ≥ numbers[index]` | …**on push**: new stack top (after popping) = prev-smaller of `numbers[index]` |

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
  calculates a price's **span** (the number of consecutive preceding days with price
  `<= today`). Pop while `stackTopPrice <= today`, so equal or smaller prices are
  absorbed and extend the span. ⚠️ Check the strictness: for prices `[70, 70]` the
  day-1 span is **2**, not 1.

### 🧩 Largest Rectangle in Histogram — the hard one, explained properly

#### In one line
The biggest rectangle under a **histogram** (a bar chart of contiguous vertical bars
of width 1), in O(n), using a monotonic **non-decreasing** stack of indices plus a
**sentinel** (a zero-height boundary bar) to flush.

#### 🧠 Why it works — and the careful width derivation
For each bar, the maximal rectangle *using that bar's full height* extends left until a
**shorter** bar and right until a **shorter** bar. A monotonic increasing stack finds
both boundaries at the moment we pop.

When we reach the current `index` with `heights[index]` **shorter** than the stack
top, the top bar can't extend any further right — `index` is its **right boundary
(exclusive)**. Pop it as `height = heights[stack.removeLast()]`. With the code below, the
new stack top is the nearest earlier bar whose height is `≤ height`; everything
between it and `index` is `≥ height`. Therefore:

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
drains every waiting bar.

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

**Dry run** on `[2,1,5,6,2,3]` (`length=6`, sentinel at `index=6`):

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
Element `numbers[index]` is the minimum of exactly `(left) × (right)` subarrays,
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

> 💡 The **two-pointer** solution does the same in **O(1) space**: converge from both
> ends, always advancing the side with the smaller wall, accumulating `wall − height`.
> Mention both — the interviewer often asks for O(1) extra space as the follow-up.

> 🏭 **Where this is actually used.** Financial trading platforms use monotonic stacks
to calculate rolling stock span and technical breakout indicators in real time. CAD
layout engines and geographic elevation models use them to construct 2D skyline
silhouettes and maximal unobstructed surface rectangles.

> 📖 **Go deeper:** [Monotonic stacks (USACO Guide)](https://usaco.guide/gold/stacks) · [Largest Rectangle in Histogram (LC 84)](https://leetcode.com/problems/largest-rectangle-in-histogram/) · [Trapping Rain Water (LC 42)](https://leetcode.com/problems/trapping-rain-water/)

> 🔗 **What if old candidates also expire by age?** A monotonic stack only ever pops from the top. When a sliding window of fixed width `k` moves across the array, the oldest maximum eventually falls out of the left side of the window — requiring a structure that prunes dominated values from the *back* and evicts expired indices from the *front*.

---

## 🪟 The monotonic deque — sliding-window maximum

### In one line
A **deque of indices** whose values remain decreasing gives the **maximum of every
window of size `windowSize`** in O(n) — each element enters and leaves the deque at
most once.

### 🌍 Real-world analogy
A rotating hourly award display in a gallery that only exhibits winning entries. When a
newer, superior piece arrives, any older, lesser piece beside it is removed immediately
because it is both older and worse, so it can never be the gallery highlight again.
The current best piece always sits directly at the main entrance.

### 🧠 Why it works — remove from *both* ends
The deque maintains two guarantees simultaneously, which is why it needs both ends:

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
    if (numbers.isEmpty() || windowSize <= 0) return intArrayOf()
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

Result: `result = [3, 3, 5, 5] ✓`. **⏱️** O(n) time, O(windowSize) space — beats the O(n log k) heap
approach and the O(nk) brute force.

### 🎯 How to recognise a monotonic structure
- "**Next/previous greater/smaller**", "**span**", "**warmer/cooler day**" → monotonic
  stack.
- "**Largest rectangle**", "**maximal rectangle**", "**trapping water**",
  "**subarray min/max sum**" → monotonic stack with contribution/area.
- "**Maximum/minimum of every window of size windowSize**", "sliding window extremum" →
  monotonic deque.
- Any "for each element, scan left/right until a condition" that *looks* O(n²) → suspect
  a monotonic pass collapses it to O(n).

> 🏭 **Where this is actually used.** Monotonic deques are the standard way to keep a
sliding-window maximum or minimum — rolling peak latency or packet loss over a recent
window — in O(1) amortised time per event, without retaining the raw events.

> 📖 **Go deeper:** [Sliding Window Maximum (LC 239)](https://leetcode.com/problems/sliding-window-maximum/) · [Monotonic queue (CP-Algorithms)](https://cp-algorithms.com/data_structures/stack_queue_modification.html) · [Sliding window patterns](06-two-pointers-and-sliding-window.md#fixed-size-sliding-window)

---

## 🧵 The call stack — recursion as an explicit stack

### 🌍 Real-world analogy
A mechanic repairing an engine who encounters nested dependencies: fixing the alternator
requires removing the drive belt, which in turn requires loosening a tensioner bolt.
She places an index card for each pending task onto a job pile, completing and removing
the top card before resuming the interrupted task underneath.

### 🧠 Why it works
Every function call pushes a **stack frame** (a chunk of memory containing a function's
parameters, local variables, and return address) onto the **call stack** (the runtime
execution stack); returning pops it.

**Recursion is just an implicit stack.** Any recursive algorithm can be rewritten
with an **explicit `ArrayDeque`** — which is exactly what you do to **avoid stack
overflow** on deep inputs (iterative depth-first search
[[DFS](13-graphs-fundamentals.md)], iterative tree traversal).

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
The JVM gives each thread a bounded stack (typically 512 KB–1 MB, tunable with `-Xss`).
Depending on frame size that's roughly **~10⁴ frames** of ordinary recursion before a
**`StackOverflowError`**. This *matters* when constraints say `n = 10⁵`:

- A naive recursive DFS over a 100,000-node **skewed** tree or a linked list **will
  overflow the stack**. Convert to an **explicit stack** loop.
- Kotlin has no guaranteed tail-call elimination for ordinary functions, but a
  self-tail-recursive function marked **`tailrec`** is compiled to a loop — no frame
  growth. Use it when the recursion is a true tail call.

```kotlin
// Recursive DFS that can overflow on deep graphs → rewrite with an explicit stack:
fun dfsIterative(start: Int, adjacency: List<List<Int>>): List<Int> {
    val visited = BooleanArray(adjacency.size)
    val order = ArrayList<Int>()
    val stack = ArrayDeque<Int>()
    stack.addLast(start)
    while (stack.isNotEmpty()) {
        val node = stack.removeLast()
        if (visited[node]) continue
        visited[node] = true; order.add(node)
        for (neighbour in adjacency[node]) if (!visited[neighbour]) stack.addLast(neighbour)
    }
    return order
}
```

> 🎤 *"Your recursion works but crashes at n = 10⁵ — why, and fix it?"* → **Stack
> overflow from recursion depth; convert to an explicit-stack iterative version**
> (or `tailrec` if it's a tail call). A very common Google/Meta follow-up.

> 🏭 **Where this is actually used.** Production garbage collectors (like the JVM's ZGC
and V8) use explicit-stack depth-first traversal to mark reachable object graphs without
crashing on deep recursive object structures. CPU profilers sample thread call stacks to
generate execution flame graphs for performance tuning.

> 📖 **Go deeper:** [Python Tutor call-stack visualiser](https://pythontutor.com/) · [Graph DFS fundamentals](13-graphs-fundamentals.md) · [Recursion & Backtracking](15-recursion-and-backtracking.md)

---

## 📋 Problem set — Stacks, Queues & Monotonic Structures

Order: easy → hard. ⭐ = must-do.

### 🧩 Worked: 1. Valid Parentheses ⭐

🔗 **[LeetCode 20 · Valid Parentheses](https://leetcode.com/problems/valid-parentheses/)** — *Easy*

**Easy · the canonical "stack matches nesting" problem — the gateway to all the rest.**

> 🌍 **Real-world framing:** Linter delimiter checking — verifying that every opened
> bracket or tag in source code or JSON closes properly before the file ends.

- **Restate:** decide if every bracket in a string is correctly opened and closed in
  order.
- **Expected answer:** a boolean. `"([{}])"` returns `true`; `"([)]"` returns
  `false` because nesting order matters.
- **Trigger:** "matching/nested brackets", "well-formed."
- **Brute force:** repeatedly delete adjacent matching pairs `()`, `[]`, `{}` until
  stable — O(n²).
- **Key insight:** a closer must match the **most recent** opener → push openers, pop
  on closers. Empty at end ⇔ valid.
- **Solution / complexity:** see [Balanced parentheses](#balanced-parentheses). O(n)
  time, O(n) space.

**Dry run** on `"([{}])"`:

| char | action | stack |
|------|--------|-------|
| `(` | push | `(` |
| `[` | push | `( [` |
| `{` | push | `( [ {` |
| `}` | pop, matches `{` | `( [` |
| `]` | pop, matches `[` | `(` |
| `)` | pop, matches `(` | *empty* → **valid** ✓ |

- **Variants:** **Min Add to Make Parentheses Valid** (921: counts unmatched opening
  and closing brackets rather than validating true/false), **Remove Invalid
  Parentheses** (301: uses BFS or backtracking with validity checks to find all
  minimal bracket removals), **Longest Valid Parentheses** (32: stores bracket
  indices in a stack to measure the maximum contiguous length of valid substrings).

---

### 🧩 Worked: 2. Min Stack ⭐

🔗 **[LeetCode 155 · Min Stack](https://leetcode.com/problems/min-stack/)** — *Medium*

**Medium · the "augment a stack with O(1) aggregate" pattern.**

> 🌍 **Real-world framing:** Portfolio drawdown monitor — querying the lowest asset
> valuation seen so far in constant time as price updates arrive or bad ticks are rolled back.

- **Restate:** stack with `push/pop/top` **and** `getMin`, all O(1).
- **Expected answer:** implement the operations so each call returns the same
  value as a normal stack plus constant-time minimum queries. After
  `push(-2), push(0), push(-3)`, `getMin()` returns `-3`; after `pop()`, it returns
  `-2`.
- **Trigger:** "retrieve the minimum in constant time" alongside stack ops.
- **Brute force:** scan the whole stack for the min on each `getMin` — O(n).
- **Key insight:** store the running min *alongside* each element (or in a parallel
  min-stack); popping restores the previous min for free.
- **Solution / complexity:** see [Min-Stack](#-min-stack--o1-minimum). O(1) all ops.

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

> 🌍 **Real-world framing:** Meteorological heatwave alerting — computing how many days an
> agricultural station must wait before the first day with a strictly higher temperature.

- **Restate:** for each day, how many days until a warmer temperature (0 if none).
- **Expected answer:** one wait distance per input day. For
  `[73,74,75,71,69,72,76,73]`, return `[1,1,4,2,1,1,0,0]`.
- **Trigger:** "days until warmer", "next greater to the right", "how far until…".
- **Brute force:** for each day scan forward to the next warmer day — O(n²).
- **Key insight:** a **decreasing** monotonic stack of **indices**; when today is
  warmer than the stack top, that day's wait = `today − earlierDay`.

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
| 3 | 71 | `75 > 71` false → push `3` | `[2,3]` | `[1,1,0,0,0,0,0,0]` |
| 4 | 69 | `71 > 69` false → push `4` | `[2,3,4]` | `[1,1,0,0,0,0,0,0]` |
| 5 | 72 | pop `4`: wait=`1`; pop `3`: wait=`2`; push `5` | `[2,5]` | `[1,1,0,2,1,0,0,0]` |
| 6 | 76 | pop `5`: wait=`1`; pop `2`: wait=`4`; push `6` | `[6]` | `[1,1,4,2,1,1,0,0]` |
| 7 | 73 | `76 > 73` false → push `7` | `[6,7]` | `[1,1,4,2,1,1,0,0]` |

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

> 🌍 **Real-world framing:** Architectural solar layout — identifying the largest
> contiguous rectangular surface that fits under uneven skyline or roof profiles.

- **Restate:** largest axis-aligned rectangle fitting under a bar chart.
- **Expected answer:** the maximum **area**. For heights `[2,1,5,6,2,3]`, return
  `10` from height `5` spanning the two bars `[5,6]`.
- **Trigger:** "largest rectangle", "maximal area under bars", and the 2-D cousin
  "maximal rectangle."
- **Brute force:** for each pair `(i, j)` take the min height × width — O(n³) naively, O(n²)
  with a running min; still too slow at scale.
- **Key insight:** each bar's maximal rectangle is bounded by the nearest **shorter**
  bar on each side; an increasing monotonic stack finds both boundaries at pop time.
  The **sentinel** flushes the tail.
- **Solution / dry run / complexity:** see
  [Largest Rectangle in Histogram](#-largest-rectangle-in-histogram--the-hard-one-explained-properly).
  O(n).

**Key pop trace** for `[2,1,5,6,2,3]`:

| Incoming height | Popped bar | Width discovered | Area |
|---:|---:|---:|---:|
| 1 | height 2 at index 0 | 1 | 2 |
| 2 | height 6 at index 3 | 1 | 6 |
| 2 | height 5 at index 2 | 2 | **10** |
| sentinel 0 | remaining bars | to the array end | no larger result |

When a shorter bar arrives, the popped bar has just found its first shorter
boundary on the right; the new stack top gives its left boundary (a shorter bar,
or an equal bar whose own later pop covers the full plateau). That guarantees the
full width of every maximal rectangle is captured when the leftmost bar of its
minimum-height plateau pops. Max area = `10 ✓`.

- **Variants:** **Maximal Rectangle** (85: accumulates consecutive 1s down each
  column and applies LC 84 row-by-row), **Maximal Square** (221: finds the largest
  square of 1s using 2D dynamic programming rather than histogram stacks),
  **Trapping Rain Water** (42: computes water trapped between boundary walls using a
  decreasing monotonic stack or two pointers).

---

### 🧩 Worked: 5. Sliding Window Maximum ⭐

🔗 **[LeetCode 239 · Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/)** — *Hard*

**Hard · the monotonic *deque* archetype; beats heap and brute force.**

> 🌍 **Real-world framing:** High-frequency trading traffic watchdog — tracking peak
> transaction volumes across rolling 15-minute windows in real-time order streams.

- **Restate:** the maximum of every contiguous window of size `k`.
- **Expected answer:** one maximum per window. For
  `[1,3,-1,-3,5,3,6,7]` with `k=3`, return `[3,3,5,5,6,7]`.
- **Trigger:** "maximum/minimum of each window", "sliding window extremum."
- **Brute force:** re-scan each window — O(n·k). A max-heap gets O(n log k) but must
  lazily discard stale entries.
- **Key insight:** a **decreasing deque of indices** — evict stale front indices and
  dominated back indices; the front is always the window max. O(n).
- **Solution / dry run / complexity:** see
  [monotonic deque](#-the-monotonic-deque--sliding-window-maximum). O(n) time, O(k)
  space.
- **Variants:** **Sliding Window Minimum** (mirror problem: maintain an increasing
  deque where smaller elements dominate), **Shortest Subarray with Sum ≥ K** (862:
  maintains a monotonic deque over prefix sums to find shortest valid intervals),
  **Constrained Subsequence Sum** (1425: monotonic deque tracks optimal DP transitions
  within `k` steps), **Jump Game VI** (1696: slides a window of size `k` over DP scores).

---

### 🧩 Worked: 6. Implement Queue using Stacks

🔗 **[LeetCode 232 · Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/)** — *Easy*

**Easy · the amortised-analysis teaching problem.**

> 🌍 **Real-world framing:** Asymmetric hardware interface — routing streaming sensor data
> through two LIFO hardware registers without allocating external queue RAM.

- **Restate:** build a FIFO queue using only stack operations.
- **Expected answer:** a queue API whose observable order is FIFO. After
  `push(1), push(2)`, `peek()` and then `pop()` both return `1`, and `empty()`
  returns `false`.
- **Trigger:** "queue from stacks", "using only push/pop/peek."
- **Brute force:** move everything between two stacks on *every* operation — O(n) per
  op.
- **Key insight:** two stacks (`inStack`, `outStack`); transfer **only when `outStack`
  is empty** → each element is transferred at most once and performs ≤ 4 primitive stack
  operations overall → **amortised O(1)**.
- **Solution / complexity:** see
  [Queue using two stacks](#queue-using-two-stacks--the-amortised-o1-classic).
  Amortised O(1).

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
- **Complexity.** `O(output length)` time and space.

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
- **Complexity.** `O(logs)` time, `O(n)` space for function times and call stack.

**⭐ Must-do core:** Valid Parentheses (20) → Min Stack (155) → Daily Temperatures (739) → Largest Rectangle in Histogram (84) → Sliding Window Maximum (239). That sequence takes you from basic LIFO matching to augmented stacks, monotonic stacks, histogram boundaries, and monotonic deques.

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
