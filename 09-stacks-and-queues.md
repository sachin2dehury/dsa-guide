# 09 · Stacks, Queues & Monotonic Structures

> **A stack is the "undo" of algorithms and a queue is its "fair queue" sibling —
> but the real interview payoff is the *monotonic* stack and deque.** They turn a
> whole class of O(n²) "for each element, look left/right until…" problems into a
> single O(n) pass. Next-greater-element, histogram rectangles, trapping rain water,
> sliding-window maximum: all the same trick wearing different clothes. Master the
> invariant once and you unlock a dozen "hard" problems.

**In this chapter:**
[Stack](#-stack--lifo) ·
[Queue & Deque](#-queue--deque--fifo) ·
[Stack↔Queue designs](#-designing-one-from-the-other) ·
[Min-Stack](#-min-stack--o1-minimum) ·
[Classic stack apps](#-classic-stack-applications) ·
[Monotonic stack](#-the-monotonic-stack--the-centrepiece) ·
[Monotonic deque](#-the-monotonic-deque--sliding-window-maximum) ·
[Recursion & the call stack](#-the-call-stack--recursion-as-an-explicit-stack) ·
[Problem set](#-problem-set--stacks-queues--monotonic-structures)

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
    A["A new item arrives"] --> B{"Does it resolve<br/>the newest pending item?"}
    B -- yes --> C["Stack: pop resolved items"]
    B -- no --> D{"Must old items expire<br/>by age/index?"}
    D -- yes --> E["Deque: evict stale front"]
    D -- no --> F{"Must processing preserve<br/>arrival order?"}
    F -- yes --> G["Queue"]
    F -- no --> H["Ordinary stack or another tool"]
    C --> I["Store what output needs:<br/>value, index, or aggregate"]
    E --> I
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

That final invariant is the difference between recognizing a memorized title and
being able to derive the algorithm from an unfamiliar prompt.

---

## 📚 Stack — LIFO

### In one line
A **last-in, first-out** container: you can only touch the **top**. Push adds a top,
pop removes the top, peek reads it.

### 🌍 Real-world analogy
A stack of plates. You add to the top and take from the top. The plate you put down
last is the first you pick up. Function calls, browser back-buttons, and undo history
all behave exactly this way.

### 🧠 Why it works — the ordering guarantee
The single invariant — **only the most recently added, not-yet-removed element is
accessible** — is precisely what you need to "remember to come back to something
later, most-recent-first." That's why it models nested structure (brackets, recursion,
DOM). All operations are **O(1)** because they touch one end.

```mermaid
flowchart TD
    subgraph "Stack (top = last in)"
    T["30  ← top (peek/pop here)"]
    B2["20"]
    B1["10  ← bottom"]
    end
    T --- B2 --- B1
    Push["push(40) → 40 on top"] -.-> T
    Pop["pop() → returns 30"] -.-> T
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
// (A) Kotlin stdlib ArrayDeque — top is the LAST element:
val st = ArrayDeque<Int>()
st.addLast(10); st.addLast(20)     // push
val top = st.last()                // peek  → 20
val popped = st.removeLast()       // pop   → 20
val empty = st.isEmpty()

// (B) java.util.ArrayDeque — classic push/pop/peek (operate on the HEAD):
val jst = java.util.ArrayDeque<Int>()
jst.push(10); jst.push(20)         // push → addFirst
val t2 = jst.peek()                // peek → 20
val p2 = jst.pop()                 // pop  → 20
```

> ⚠️ **Don't mix the two mental models.** Kotlin's `ArrayDeque` puts the stack top at
> `last()` (`addLast`/`removeLast`). `java.util.ArrayDeque`'s `push`/`pop`/`peek` work
> at the *first* element. Pick one style per solution. Both are O(1) amortised and
> unsynchronised — either is the correct answer to *"what do you use for a stack in
> Kotlin?"*
>
> 💡 `java.util.ArrayDeque` also **forbids `null`** (it uses `null` as its empty
> sentinel). If you must store nulls, use a different structure.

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

---

## 🎫 Queue & Deque — FIFO

### In one line
A **first-in, first-out** line: enqueue at the back, dequeue from the front. A
**deque** (double-ended queue) lets you add/remove at **both** ends.

### 🌍 Real-world analogy
A checkout line. First person in line is served first. A deque is a line where people
can also join or leave from *either* end — a printer queue where you can also cancel
the most recent job.

### 🧠 Why it works
FIFO preserves **arrival order**, which is exactly what you need for
breadth-first processing ([BFS](13-graphs-fundamentals.md)), scheduling, and
buffering. A deque generalises both stack and queue: use one end → stack; use both
ends → queue. `ArrayDeque` implements *all* of these in O(1).

```kotlin
val q = ArrayDeque<Int>()
q.addLast(1); q.addLast(2)      // enqueue at back
val front = q.first()           // peek front → 1
val out = q.removeFirst()       // dequeue    → 1
// As a deque, all four ends are O(1):
q.addFirst(0); q.removeLast()
// Java note: java.util.ArrayDeque uses offer/poll (queue) or push/pop (stack).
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
> 2. **Waste one slot** — declare full when `(tail + 1) % cap == head`; capacity is
>    effectively `cap − 1`. No extra field, one slot lost.
> 3. **A boolean `full` flag** flipped on the operations that could fill/empty it.

```kotlin
// LC 622 — Design Circular Queue, using an explicit size (fix #1)
class MyCircularQueue(private val capacity: Int) {
    private val buf = IntArray(capacity)
    private var head = 0
    private var size = 0
    fun enQueue(v: Int): Boolean {
        if (isFull()) return false
        buf[(head + size) % capacity] = v      // tail = (head + size) mod cap
        size++; return true
    }
    fun deQueue(): Boolean {
        if (isEmpty()) return false
        head = (head + 1) % capacity; size--; return true
    }
    fun Front() = if (isEmpty()) -1 else buf[head]
    fun Rear()  = if (isEmpty()) -1 else buf[(head + size - 1) % capacity]
    fun isEmpty() = size == 0
    fun isFull()  = size == capacity
}
```

### ⏱ Complexity
All ends O(1). Ring buffer is O(1) time and **O(capacity) fixed space** — no GC churn,
which is why real-time systems love it.

---

## 🔄 Designing one from the other

### Queue using two stacks — the amortised O(1) classic

#### In one line
Use an **`in`** stack for pushes and an **`out`** stack for pops; pour `in → out`
(which reverses order) only when `out` runs empty.

#### 🧠 Why it works — the accounting (amortised) argument
Pushing onto a stack then popping it **reverses** order — do it twice and you get FIFO.
The subtlety is cost. A single `dequeue` can trigger a full transfer of `k` elements,
looking O(n). But **each element performs at most four primitive stack operations**
across its whole life: push onto `in`, pop from `in`, push onto `out`, and final pop
from `out`. Summed over `m` queue operations this is still O(m) total work →
**amortised O(1) per operation.**

Formally, use potential **`Φ = 2 · size(in)`**. A push has real cost 1 and raises
potential by 2, so its amortised cost is 3. A dequeue that transfers `k` elements
has real cost `2k + 1` (pop/push each transferred item, then pop the answer) and
drops potential by `2k`, so its amortised cost is 1. A dequeue from a non-empty
`out` stack also costs 1. The expensive transfer is pre-paid by earlier pushes.

```mermaid
flowchart LR
    P["push a,b,c"] --> IN["in: [a,b,c]  (c on top)"]
    IN -->|"out is empty → pour"| OUT["out: [c,b,a]  (a on top)"]
    OUT --> D["pop → a  (FIFO!)"]
```

```kotlin
// LC 232 — Implement Queue using Stacks
class MyQueue {
    private val inStk = ArrayDeque<Int>()
    private val outStk = ArrayDeque<Int>()
    fun push(x: Int) = inStk.addLast(x)
    fun pop(): Int { shift(); return outStk.removeLast() }
    fun peek(): Int { shift(); return outStk.last() }
    fun empty() = inStk.isEmpty() && outStk.isEmpty()
    private fun shift() {                       // pour ONLY when out is drained
        if (outStk.isEmpty())
            while (inStk.isNotEmpty()) outStk.addLast(inStk.removeLast())
    }
}
```

> ⚠️ **The bug:** pouring on *every* pop (transferring back and forth) makes it O(n)
> per op. Transfer **only when `out` is empty** — that's what makes it amortised O(1).

### Stack using two queues

Symmetric but less pretty: either make **push** O(n) (enqueue, then rotate the queue so
the newest is at the front) or make **pop** O(n). There's no amortised-O(1) trick here
the way there is for the two-stack queue — mention that asymmetry if asked.

```kotlin
// LC 225 — Implement Stack using Queues (push-heavy: O(n) push, O(1) pop)
class MyStack {
    private val q = ArrayDeque<Int>()
    fun push(x: Int) {
        q.addLast(x)
        repeat(q.size - 1) { q.addLast(q.removeFirst()) }  // rotate newest to front
    }
    fun pop() = q.removeFirst()
    fun top() = q.first()
    fun empty() = q.isEmpty()
}
```

---

## 📉 Min-Stack — O(1) minimum

### In one line
A stack that also returns its **current minimum in O(1)** at any time, surviving pushes
and pops.

### 🌍 Real-world analogy
A stack of price tags where a sticky note on top always shows the cheapest tag still in
the pile. Remove tags and the note updates instantly — you never re-scan the pile.

### 🧠 Why it works — two encodings

**Encoding A — pair each value with the running min (O(n) extra metadata):** every entry stores
`(value, minSoFar)`. Because the min at any depth was frozen when that element was
pushed, popping restores the previous min for free. Dead simple, always correct.

**Encoding B — the arithmetic trick (O(1) extra metadata):** keep a single `min`. When
pushing `x < min`, push an **encoded** value `2x − min` (which is `< x < min`) and set
`min = x`. On pop, if the popped encoded value `< min`, you know it *was* a
new-minimum marker, so the value returned is `min` and you **restore `min = 2·min −
encoded`**. Clever, O(1) metadata beyond the required stack entries, but the
encoding can **overflow** — use `Long`. Both designs still store O(n) entries in total.

```kotlin
// LC 155 — Min Stack, Encoding A (clear, interview-safe)
class MinStack {
    private val stack = ArrayDeque<Pair<Int, Int>>()      // (value, minSoFar)
    fun push(v: Int) {
        val min = if (stack.isEmpty()) v else minOf(v, stack.last().second)
        stack.addLast(v to min)
    }
    fun pop() = stack.removeLast()
    fun top() = stack.last().first
    fun getMin() = stack.last().second                    // O(1)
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

---

## 🧮 Classic stack applications

The stack's superpower is **matching nested structure** and **deferring work until you
see a closing signal**.

### Balanced parentheses

#### 🧠 Why it works
Every opening bracket is an obligation; the stack holds the **unclosed** ones in the
exact order they must close. A closer must match the **most recent** opener (the top) —
LIFO is literally the definition of correct nesting. Empty stack at the end ⇔ balanced.

```kotlin
// LC 20 — Valid Parentheses
fun isValid(s: String): Boolean {
    val stack = ArrayDeque<Char>()
    val pairs = mapOf(')' to '(', ']' to '[', '}' to '{')
    for (c in s) {
        if (c in pairs.values) stack.addLast(c)                    // opener
        else if (stack.isEmpty() || stack.removeLast() != pairs[c]) return false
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
    val st = ArrayDeque<Int>()
    for (t in tokens) when (t) {
        "+", "-", "*", "/" -> {
            val b = st.removeLast(); val a = st.removeLast()       // order matters for - and /
            st.addLast(when (t) { "+" -> a + b; "-" -> a - b; "*" -> a * b; else -> a / b })
        }
        else -> st.addLast(t.toInt())
    }
    return st.last()
}
```

**RPN walkthrough:** `["2","1","+","3","*"]` should return `9`.

| Token | Action | Operand stack |
|---|---|---|
| `2` | push number | `[2]` |
| `1` | push number | `[2,1]` |
| `+` | pop `b=1`, `a=2`; push `a+b=3` | `[3]` |
| `3` | push number | `[3,3]` |
| `*` | pop `b=3`, `a=3`; push `9` | `[9]` |

For subtraction and division, operand order matters: the first pop is the
**right** operand `b`, so compute `a - b` or `a / b`. Kotlin integer division
truncates toward zero.

**Basic Calculator II** — the "defer `+ -`, apply `* /` now" pattern. Keep the last
signed number on a stack; multiplication/division combine with the top immediately;
addition/subtraction just push a signed value. The answer is the sum of the stack.

```kotlin
// LC 227 — Basic Calculator II  (+ - * /, no parentheses)
fun calculate(s: String): Int {
    val st = ArrayDeque<Int>()
    var num = 0; var op = '+'                    // pending operator, starts as '+'
    for (i in s.indices) {
        val c = s[i]
        if (c.isDigit()) num = num * 10 + (c - '0')
        if ((!c.isDigit() && c != ' ') || i == s.lastIndex) {
            when (op) {
                '+' -> st.addLast(num)
                '-' -> st.addLast(-num)
                '*' -> st.addLast(st.removeLast() * num)   // combine now: precedence
                else -> st.addLast(st.removeLast() / num)
            }
            op = c; num = 0
        }
    }
    return st.sum()
}
```

For `"3+2*2"`, the stack changes as follows:

| Completed number | Pending operator | Action | Stack |
|---:|---|---|---|
| 3 | `+` | push `3` | `[3]` |
| 2 | `+` | push `2` | `[3,2]` |
| 2 | `*` | replace top with `2*2` | `[3,4]` |
| end | — | sum terms | `7` |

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
| `)` | `outerResult + outerSign * inner` | `1 + (-1 * -1) = 2` | `[]` |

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
| [Valid Parenthesis String](https://leetcode.com/problems/valid-parenthesis-string/) | 678 | Track a **range** `[lo, hi]` of possible open counts with `*` as wildcard |
| Min Add to Make Parens Valid | 921 | Count unmatched openers/closers |
| Remove All Adjacent Duplicates | 1047 | Push; if top equals current, pop instead |

---

## 🔺 The monotonic stack — the centrepiece

### In one line
A stack kept **sorted** (increasing or decreasing) by discarding elements that can
never be an answer again — it computes **next/previous greater/smaller** for *every*
element in one **O(n)** pass.

### 🌍 Real-world analogy
A queue of people looking right for the first person **taller** than them. As a taller
person arrives, everyone shorter still waiting has just found their answer and leaves.
Nobody waits twice; each person joins once and leaves once.

### 🧠 Why it works — the invariant and the O(n) argument

> **Invariant:** the stack holds **indices whose values are monotonic**
> (strictly increasing *or* strictly decreasing, depending on the query). When a new
> element `a[i]` breaks the monotonic order, **every index it evicts has just found
> its answer — and that answer is `i`.**

The amortised bound is airtight: **each index is pushed exactly once and popped at
most once**, so total push+pop work across the whole scan is ≤ `2n` → **O(n)**, even
though any single step may pop many elements.

The four canonical queries map to a *direction* and a *pop rule*:

```mermaid
flowchart TD
    Q["What do you need for each element?"] --> A["Next GREATER →<br/>non-increasing stack<br/>pop while top < a[i]"]
    Q --> B["Next SMALLER →<br/>non-decreasing stack<br/>pop while top > a[i]"]
    Q --> C["Prev GREATER →<br/>decreasing stack<br/>pop while top ≤ a[i], then top is answer"]
    Q --> D["Prev SMALLER →<br/>increasing stack<br/>pop while top ≥ a[i], then top is answer"]
```

> 🤔 **In plain English — the four-way table**

| You want, for each `x` | Stack (bottom→top) | While pushing `i`, pop while | Answer is computed… |
|------------------------|--------------------|------------------------------|---------------------|
| **Next greater** | non-increasing (equals may remain) | `a[top] < a[i]` | …**on pop**: popped's next-greater = `a[i]` |
| **Next smaller** | non-decreasing (equals may remain) | `a[top] > a[i]` | …**on pop**: popped's next-smaller = `a[i]` |
| **Previous greater** | strictly decreasing | `a[top] ≤ a[i]` | …**on push**: new top (after popping) = prev-greater of `a[i]` |
| **Previous smaller** | strictly increasing | `a[top] ≥ a[i]` | …**on push**: new top (after popping) = prev-smaller of `a[i]` |

Two rules of thumb collapse the table: **"next" answers are found when an element is
*popped*; "previous" answers are found when an element is *pushed*.** And **greater ⇒
decreasing stack; smaller ⇒ increasing stack.** Strictness (`<` vs `≤`) is your knob
for handling duplicates.

### Kotlin template — next greater element

```kotlin
// Generic "next greater to the right" for every index. -1 if none.
fun nextGreater(a: IntArray): IntArray {
    val res = IntArray(a.size) { -1 }
    val stack = ArrayDeque<Int>()               // holds INDICES, values decreasing
    for (i in a.indices) {
        while (stack.isNotEmpty() && a[stack.last()] < a[i]) {
            res[stack.removeLast()] = a[i]       // this popped index found its answer
        }
        stack.addLast(i)
    }
    return res
}
```

**Worked variants** (all the same skeleton):

- **Next Greater Element I** (LC 496) — precompute next-greater for `nums2`, then look
  up each `nums1[i]` via a map.
- **Next Greater Element II** (LC 503) — array is **circular**; iterate `i` over
  `0 until 2n` and index with `i % n` so wrap-around answers are found.
- **Daily Temperatures** (LC 739) — "days until a warmer temperature" is literally
  *next greater*, but store the **index distance** `i − poppedIndex`.
- **Online Stock Span** (LC 901) — *previous **strictly** greater*, computed on push:
  pop while `stackTopPrice <= today`, so equal prices are absorbed and extend the
  span. ⚠️ Check the strictness: for prices `[70, 70]` the day-1 span is **2**, not 1.

### 🧩 Largest Rectangle in Histogram — the hard one, explained properly

#### In one line
The biggest rectangle under a bar chart, in O(n), using a monotonic **non-decreasing**
stack of indices plus a **sentinel** to flush.

#### 🧠 Why it works — and the careful width derivation
For each bar, the maximal rectangle *using that bar's full height* extends left until a
**shorter** bar and right until a **shorter** bar. A monotonic increasing stack finds
both boundaries at the moment we pop.

When we reach index `i` with `a[i]` **shorter** than the stack top, the top bar can't
extend any further right — index `i` is its **right boundary (exclusive)**. Pop it as
`h = a[popped]`. With the code below, the new stack top is the nearest earlier bar
whose height is `≤ h`; everything between it and `i` is `≥ h`. Therefore:

- If the stack is **empty** after popping → `h` extends all the way to index 0, so
  **`width = i`**.
- Otherwise → **`width = i − stack.top − 1`** (everything strictly between the new top
  and `i` is `≥ h`).

Equal heights form a plateau because the loop pops only on `>`. A later equal bar
may first receive a narrower candidate, but the earliest surviving equal bar
eventually receives the full plateau width, so the maximum area is still found.

The **sentinel trick**: process a virtual bar of height `0` at index `n`. Because `0`
is shorter than everything, it forces the stack to fully drain, measuring every bar
that was still waiting. (Some also push a `-1` base index to avoid the empty-stack
branch.)

```kotlin
// LC 84 — Largest Rectangle in Histogram
fun largestRectangleArea(heights: IntArray): Int {
    val n = heights.size
    val stack = ArrayDeque<Int>()               // indices, heights increasing
    var best = 0
    for (i in 0..n) {                           // i == n is the height-0 SENTINEL
        val cur = if (i < n) heights[i] else 0
        while (stack.isNotEmpty() && heights[stack.last()] > cur) {
            val h = heights[stack.removeLast()]
            val width = if (stack.isEmpty()) i else i - stack.last() - 1
            best = maxOf(best, h * width)
        }
        stack.addLast(i)
    }
    return best
}
```

**Dry run** on `[2,1,5,6,2,3]` (`n=6`, sentinel at `i=6`):

| i | cur | pops (h, width, area) | stack after (indices) |
|---|-----|-----------------------|-----------------------|
| 0 | 2 | — | `[0]` |
| 1 | 1 | pop 0: h=2, w=1, area=2 | `[1]` |
| 2 | 5 | — | `[1,2]` |
| 3 | 6 | — | `[1,2,3]` |
| 4 | 2 | pop 3: h=6, w=`4−2−1=1`, area=6; pop 2: h=5, w=`4−1−1=2`, **area=10** | `[1,4]` |
| 5 | 3 | — | `[1,4,5]` |
| 6 | 0 | pop 5: h=3, w=1, area=3; pop 4: h=2, w=`6−1−1=4`, area=8; pop 1: h=1, w=6 (empty), area=6 | `[6]` |

**Max = 10** (bars 5 and 6 → height 5 × width 2). **⏱️** O(n): each index pushed and
popped once.

- **Maximal Rectangle** (LC 85) reduces to this: treat each matrix row as the base of a
  histogram (heights = consecutive 1s above), and run LC 84 per row → O(rows × cols).

### 🧩 Sum of Subarray Minimums — the contribution technique

#### In one line
Instead of enumerating subarrays, ask **for each element, in how many subarrays is it
the minimum?** — and multiply by its value.

#### 🧠 Why it works — and the duplicate tie-break
Element `a[i]` is the minimum of exactly `(left) × (right)` subarrays, where `left` =
distance to the **previous** smaller element and `right` = distance to the **next**
smaller element. Total contribution is `a[i] × left × right`, summed over `i`.

> ⚠️ **The subtle part — duplicates.** If two equal values bound a subarray, you'd
> **double-count** it (both claim to be "the minimum"). Fix by breaking ties
> asymmetrically: use **strictly less** on one side and **less-than-or-equal** on the
> other. Below: previous **strictly** smaller (`<`), next smaller-**or-equal** (`≤`).
> Each subarray is then credited to exactly one representative.

```kotlin
// LC 907 — Sum of Subarray Minimums (contribution + monotonic stacks)
fun sumSubarrayMins(arr: IntArray): Int {
    val MOD = 1_000_000_007L
    val n = arr.size
    val left = IntArray(n)   // # subarrays extending left where arr[i] stays the strict min
    val right = IntArray(n)  // # extending right (ties go right to avoid double count)
    val st = ArrayDeque<Int>()
    for (i in 0 until n) {                       // previous STRICTLY smaller
        while (st.isNotEmpty() && arr[st.last()] >= arr[i]) st.removeLast()
        left[i] = if (st.isEmpty()) i + 1 else i - st.last()
        st.addLast(i)
    }
    st.clear()
    for (i in n - 1 downTo 0) {                  // next smaller-OR-EQUAL (ties here)
        while (st.isNotEmpty() && arr[st.last()] > arr[i]) st.removeLast()
        right[i] = if (st.isEmpty()) n - i else st.last() - i
        st.addLast(i)
    }
    var ans = 0L
    for (i in 0 until n) ans = (ans + arr[i].toLong() * left[i] % MOD * right[i]) % MOD
    return ans.toInt()
}
```

**⏱️** O(n) time, O(n) space. The mirror problem **Sum of Subarray Ranges** (LC 2104)
subtracts a max-version from this min-version.

### 🧩 Trapping Rain Water — via monotonic stack

#### 🧠 Why it works
Water sits in **horizontal layers** bounded by a left and right wall. A decreasing
stack holds "walls waiting for a taller wall on the right." When `a[i]` is taller than
the top, the popped bar is a **basin floor**; the water above it is
`(min(leftWall, a[i]) − floor) × width`.

```kotlin
// LC 42 — Trapping Rain Water (stack; there is also an O(1)-space two-pointer version)
fun trap(height: IntArray): Int {
    val st = ArrayDeque<Int>()                   // indices, heights decreasing
    var water = 0
    for (i in height.indices) {
        while (st.isNotEmpty() && height[i] > height[st.last()]) {
            val floor = height[st.removeLast()]
            if (st.isEmpty()) break              // no left wall → nothing traps
            val left = st.last()
            val width = i - left - 1
            val bounded = minOf(height[left], height[i]) - floor
            water += width * bounded
        }
        st.addLast(i)
    }
    return water
}
```

> 💡 The **two-pointer** solution does the same in **O(1) space**: converge from both
> ends, always advancing the side with the smaller wall, accumulating `wall − height`.
> Mention both — the interviewer often asks for O(1) extra space as the follow-up.

---

## 🪟 The monotonic deque — sliding-window maximum

### In one line
A **deque of indices** whose values are decreasing gives the **maximum of every window
of size `k`** in O(n) — each element enters and leaves the deque once.

### 🌍 Real-world analogy
A leaderboard for a moving time-window: someone whose score is lower than a newer
arrival can **never** lead again while that newer person is in the window, so you evict
them immediately. The current leader is always at the front.

### 🧠 Why it works — remove from *both* ends
The deque maintains two guarantees simultaneously, which is why it needs both ends:

- **Front = window max.** We keep values **decreasing front→back**, so the front is the
  largest. **Remove from the front** when its index falls out of the window (`< i −
  k + 1`).
- **Back is pruned.** Before pushing `i`, **remove from the back** every index whose
  value is `≤ a[i]` — they're dominated: `a[i]` is newer *and* not smaller, so they can
  never be the max again.

Each index is added once and removed once → **O(n)** total, O(k) space.

```mermaid
flowchart LR
    A["window slides →"] --> B["push i: pop back while a[back] ≤ a[i]"]
    B --> C["deque stays DECREASING"]
    C --> D["front out of window? removeFirst"]
    D --> E["front = current window max"]
```

```kotlin
// LC 239 — Sliding Window Maximum
fun maxSlidingWindow(nums: IntArray, k: Int): IntArray {
    val dq = ArrayDeque<Int>()                   // INDICES, values decreasing front→back
    val res = IntArray(nums.size - k + 1)
    for (i in nums.indices) {
        // 1) drop indices that dropped out of the window on the left
        if (dq.isNotEmpty() && dq.first() <= i - k) dq.removeFirst()
        // 2) prune the back: anything ≤ nums[i] can never win again
        while (dq.isNotEmpty() && nums[dq.last()] <= nums[i]) dq.removeLast()
        dq.addLast(i)
        // 3) once the first full window forms, the front is its max
        if (i >= k - 1) res[i - k + 1] = nums[dq.first()]
    }
    return res
}
```

**Dry run** on `nums=[1,3,-1,-3,5,3,6,7], k=3` (deque shown as values):

| i | nums[i] | after pruning back | front(max) | output |
|---|---------|--------------------|------------|--------|
| 0 | 1 | `[1]` | — | — |
| 1 | 3 | `[3]` (1 popped) | — | — |
| 2 | −1 | `[3,−1]` | 3 | **3** |
| 3 | −3 | `[3,−1,−3]` | 3 | **3** |
| 4 | 5 | `[5]` (all popped) | 5 | **5** |
| 5 | 3 | `[5,3]` | 5 | **5** |
| 6 | 6 | `[6]` | 6 | **6** |
| 7 | 7 | `[7]` | 7 | **7** |

→ `[3,3,5,5,6,7]`. **⏱️** O(n) time, O(k) space — beats the O(n log k) heap approach and
the O(nk) brute force.

### 🎯 How to recognise a monotonic structure
- "**Next/previous greater/smaller**", "**span**", "**warmer/cooler day**" → monotonic
  stack.
- "**Largest rectangle**", "**maximal rectangle**", "**trapping water**",
  "**subarray min/max sum**" → monotonic stack with contribution/area.
- "**Maximum/minimum of every window of size k**", "sliding window extremum" →
  monotonic deque.
- Any "for each element, scan left/right until a condition" that *looks* O(n²) → suspect
  a monotonic pass collapses it to O(n).

---

## 🧵 The call stack — recursion as an explicit stack

### 🧠 Why it works
Every function call pushes a **stack frame** (parameters, locals, return address);
returning pops it. **Recursion is just an implicit stack.** So any recursive algorithm
can be rewritten with an **explicit `ArrayDeque`** — which is exactly what you do to
**avoid stack overflow** on deep inputs (iterative DFS, iterative tree traversal).

```mermaid
sequenceDiagram
    participant M as main
    participant A as fact(3)
    participant B as fact(2)
    participant C as fact(1)
    M->>A: call
    A->>B: call fact(2)
    B->>C: call fact(1)
    C-->>B: return 1
    B-->>A: return 2
    A-->>M: return 6
    Note over M,C: each call is a frame PUSHED then POPPED
```

### ⚠ JVM stack-depth limits — a real interview constraint
The JVM gives each thread a bounded stack (commonly ~512 KB, tunable with `-Xss`).
Depending on frame size that's roughly **~10⁴ frames** of ordinary recursion before a
**`StackOverflowError`**. This *matters* when constraints say `n = 10⁵`:

- A naive recursive DFS over a 100,000-node **skewed** tree or a linked list **will
  overflow the stack**. Convert to an **explicit stack** loop.
- Kotlin has no guaranteed tail-call elimination for ordinary functions, but a
  self-tail-recursive function marked **`tailrec`** is compiled to a loop — no frame
  growth. Use it when the recursion is a true tail call.

```kotlin
// Recursive DFS that can overflow on deep graphs → rewrite with an explicit stack:
fun dfsIterative(start: Int, adj: List<List<Int>>): List<Int> {
    val visited = BooleanArray(adj.size)
    val order = ArrayList<Int>()
    val stack = ArrayDeque<Int>()
    stack.addLast(start)
    while (stack.isNotEmpty()) {
        val u = stack.removeLast()
        if (visited[u]) continue
        visited[u] = true; order.add(u)
        for (v in adj[u]) if (!visited[v]) stack.addLast(v)
    }
    return order
}
```

> 🎤 *"Your recursion works but crashes at n = 10⁵ — why, and fix it?"* → **Stack
> overflow from recursion depth; convert to an explicit-stack iterative version**
> (or `tailrec` if it's a tail call). A very common Google/Meta follow-up.

---

## 📋 Problem set — Stacks, Queues & Monotonic Structures

Order: easy → hard. ⭐ = must-do.

### 🧩 Worked: 1. Valid Parentheses ⭐

🔗 **[LeetCode 20 · Valid Parentheses](https://leetcode.com/problems/valid-parentheses/)** — *Easy*

**Easy · the canonical "stack matches nesting" problem — the gateway to all the rest.**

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
| `)` | pop, matches `(` | *empty* → **valid** |

- **Variants:** **Min Add to Make Parentheses Valid** (921), **Remove Invalid
  Parentheses** (301), **Longest Valid Parentheses** (32 — stack of indices).

---

### 🧩 Worked: 2. Min Stack ⭐

🔗 **[LeetCode 155 · Min Stack](https://leetcode.com/problems/min-stack/)** — *Medium*

**Medium · the "augment a stack with O(1) aggregate" pattern.**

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
| `getMin()` | unchanged | unchanged | `-2` |

Storing one minimum per depth uses `O(n)` extra space but makes every operation
straightforward. The arithmetic-encoding variant uses one stack but is easier to
overflow and harder to explain, so prefer the paired-state design in interviews.

- **Variants:** **Max Stack** (716 — `popMax` needs O(log n)), the O(1)-space
  arithmetic encoding, min-queue via monotonic deque.

---

### 🧩 Worked: 3. Daily Temperatures ⭐

🔗 **[LeetCode 739 · Daily Temperatures](https://leetcode.com/problems/daily-temperatures/)** — *Medium*

**Medium · the friendliest monotonic-stack problem — "next greater" in disguise.**

- **Restate:** for each day, how many days until a warmer temperature (0 if none).
- **Expected answer:** one wait distance per input day. For
  `[73,74,75,71,69,72,76,73]`, return `[1,1,4,2,1,1,0,0]`.
- **Trigger:** "days until warmer", "next greater to the right", "how far until…".
- **Brute force:** for each day scan forward to the next warmer day — O(n²).
- **Key insight:** a **decreasing** monotonic stack of **indices**; when today is
  warmer than the stack top, that day's wait = `today − poppedIndex`.

```kotlin
// LC 739 — Daily Temperatures
fun dailyTemperatures(t: IntArray): IntArray {
    val res = IntArray(t.size)
    val st = ArrayDeque<Int>()                   // indices, temps decreasing
    for (i in t.indices) {
        while (st.isNotEmpty() && t[i] > t[st.last()]) {
            val day = st.removeLast()
            res[day] = i - day                   // distance, not value
        }
        st.addLast(i)
    }
    return res
}
```

**Dry run** on `[73,74,75,71,69,72,76,73]`:

| i | temp | pops (day→wait) | stack (indices) |
|---|------|------------------|-----------------|
| 0 | 73 | — | `[0]` |
| 1 | 74 | 0→`1−0=1` | `[1]` |
| 2 | 75 | 1→`2−1=1` | `[2]` |
| 3 | 71 | — | `[2,3]` |
| 4 | 69 | — | `[2,3,4]` |
| 5 | 72 | 4→1, 3→2 | `[2,5]` |
| 6 | 76 | 5→1, 2→4 | `[6]` |
| 7 | 73 | — | `[6,7]` |

→ `[1,1,4,2,1,1,0,0]`. **⏱️** O(n): each index pushed/popped once.

- **Variants:** **Next Greater Element I/II** (496/503), **Online Stock Span** (901).

---

### 🧩 Worked: 4. Largest Rectangle in Histogram ⭐

🔗 **[LeetCode 84 · Largest Rectangle in Histogram](https://leetcode.com/problems/largest-rectangle-in-histogram/)** — *Hard*

**Hard · the monotonic-stack problem interviewers use to separate the field.**

- **Restate:** largest axis-aligned rectangle fitting under a bar chart.
- **Expected answer:** the maximum **area**. For heights `[2,1,5,6,2,3]`, return
  `10` from height `5` spanning the two bars `[5,6]`.
- **Trigger:** "largest rectangle", "maximal area under bars", and the 2-D cousin
  "maximal rectangle."
- **Brute force:** for each pair `(i, j)` take the min height × width — O(n²) (or O(n²)
  with min-so-far); still too slow at scale.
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
boundary on the right; the new stack top gives its first shorter boundary on the
left. That is why its maximum width becomes known exactly at pop time.

- **Variants:** **Maximal Rectangle** (85 — per-row histograms), **Maximal Square**
  (221 — DP variant), **Trapping Rain Water** (42).

---

### 🧩 Worked: 5. Sliding Window Maximum ⭐

🔗 **[LeetCode 239 · Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/)** — *Hard*

**Hard · the monotonic *deque* archetype; beats heap and brute force.**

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
- **Variants:** **Sliding Window Minimum** (mirror), **Shortest Subarray with Sum ≥ K**
  (862 — monotonic deque over prefix sums), **Constrained Subsequence Sum** (1425),
  **Jump Game VI** (1696).

---

### 🧩 Worked: 6. Implement Queue using Stacks

🔗 **[LeetCode 232 · Implement Queue using Stacks](https://leetcode.com/problems/implement-queue-using-stacks/)** — *Easy*

**Easy–Medium · the amortised-analysis teaching problem.**

- **Restate:** build a FIFO queue using only stack operations.
- **Expected answer:** a queue API whose observable order is FIFO. After
  `push(1), push(2)`, `peek()` and then `pop()` both return `1`, and `empty()`
  returns `false`.
- **Trigger:** "queue from stacks", "using only push/pop/peek."
- **Brute force:** move everything between two stacks on *every* operation — O(n) per
  op.
- **Key insight:** two stacks (`in`, `out`); transfer **only when `out` is empty** →
  each element is transferred at most once and performs ≤ 4 primitive stack
  operations overall → **amortised O(1)**.
- **Solution / complexity:** see
  [Queue using two stacks](#queue-using-two-stacks--the-amortised-o1-classic).
  Amortised O(1).

**Operation walkthrough:**

| Operation | `in` stack | `out` stack | Returned |
|---|---|---|---|
| `push(1)` | `[1]` | `[]` | — |
| `push(2)` | `[1,2]` | `[]` | — |
| `peek()` | `[]` after transfer | `[2,1]` (top is 1) | `1` |
| `pop()` | `[]` | `[2]` | `1` |
| `empty()` | `[]` | `[2]` | `false` |

Do not transfer while `out` still has elements: those elements are already in
the correct FIFO order. Waiting until `out` is empty is what gives amortised
`O(1)` rather than `O(n)` on every operation.

- **Variants:** **Implement Stack using Queues** (225 — no O(1)-amortised trick;
  push-heavy or pop-heavy), **Design Circular Queue/Deque** (622/641).

---

### The rest — trigger → insight table

| # | Problem | LC | Diff | Trigger | Key insight | Complexity |
|---|---------|-----|------|---------|-------------|-----------|
| 844 | [Backspace String Compare](https://leetcode.com/problems/backspace-string-compare/) | 844 | Easy | `#` deletes previous | Build via stack, or two-pointer from back | O(n) |
| 496 | [Next Greater Element I](https://leetcode.com/problems/next-greater-element-i/) | 496 | Easy ⭐ | next greater, mapped subset | Monotonic stack on nums2 + hashmap | O(n+m) |
| 150 | [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | 150 | Med ⭐ | postfix arithmetic | Push operands, pop two per operator | O(n) |
| 394 | [Decode String](https://leetcode.com/problems/decode-string/) | 394 | Med ⭐ | nested `k[...]` repetition | Two stacks (count, string); fold on `]` | O(input + output) |
| 735 | [Asteroid Collision](https://leetcode.com/problems/asteroid-collision/) | 735 | Med | signed collisions | Stack; negative collides with positive tops | O(n) |
| 71 | [Simplify Path](https://leetcode.com/problems/simplify-path/) | 71 | Med | canonical Unix path | Split on `/`; `..` pops, `.`/`""` skip | O(n) |
| 402 | [Remove K Digits](https://leetcode.com/problems/remove-k-digits/) | 402 | Med ⭐ | smallest after removing k | **Monotonic increasing** stack, greedy pop | O(n) |
| 503 | [Next Greater Element II](https://leetcode.com/problems/next-greater-element-ii/) | 503 | Med | circular next greater | Iterate `2n`, index `i % n` | O(n) |
| 227 | [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) | 227 | Med ⭐ | `+ - * /` precedence | Apply `* /` now, defer `+ -` on a stack | O(n) |
| 907 | [Sum of Subarray Minimums](https://leetcode.com/problems/sum-of-subarray-minimums/) | 907 | Med | Σ of mins over all subarrays | **Contribution**: prev-less × next-less, tie-break | O(n) |
| 42 | [Trapping Rain Water](https://leetcode.com/problems/trapping-rain-water/) | 42 | Hard ⭐ | water between bars | Monotonic stack layers, or two-pointer O(1) | O(n) |
| 224 | [Basic Calculator](https://leetcode.com/problems/basic-calculator/) | 224 | Hard | `+ - ( )` | **Sign stack**: push (result, sign) on `(` | O(n) |
| 85 | [Maximal Rectangle](https://leetcode.com/problems/maximal-rectangle/) | 85 | Hard | largest 1-rectangle in matrix | Per-row histogram + LC 84 | O(rows·cols) |
| 636 | [Exclusive Time of Functions](https://leetcode.com/problems/exclusive-time-of-functions/) | 636 | Med | nested call logs | Stack of call ids + timestamps | O(n) |

> ⭐ **Study order:** Valid Parentheses → Min Stack → Daily Temperatures → Largest
> Rectangle → Sliding Window Maximum. That path takes you from "stack as matcher" to
> "monotonic stack" to "monotonic deque" — the three ideas every other problem here
> recombines.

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [08 · Sorting & Intervals](08-sorting-and-intervals.md) | [README](README.md) | [10 · Linked Lists](10-linked-lists.md) |
