# 04 · Arrays & Strings

> **A row of values, and how much you can do with just that.** Arrays and strings are the
> simplest data structures and the ones interviews use most. This chapter explains why some
> array operations are instant and others are slow, then teaches a handful of ideas that remove
> repeated scanning without needing any extra structure.

A sensor writes one temperature reading a second into an array. Reading "the value at second
3,000" is instant. Deleting one bad reading near the start is slow. Asking for the total between
two times is slow the first way you write it, and instant the second way. All three facts follow
from how an array sits in memory, so that is where we start.

You need [03 · Complexity Analysis](03-complexity-analysis.md) up to section 4 for this
chapter: counting steps, and the notation O(1), O(n) and O(n²).

**First reading:** the memory model, Kotlin arrays and strings, integer overflow, the
write-pointer, reversal, prefix sums up to range sums, Kadane, and frequency arrays, with worked
problems 1–3. **Second reading:** difference arrays, matrices, expand-around-centre, cyclic sort, majority vote and next
permutation.

**In this chapter:**
[Memory model](#the-memory-model) ·
[Kotlin arrays & strings](#kotlin-arrays-and-strings) ·
[Integer overflow](#-integer-overflow-and-the-int-vs-long-decision) ·
[Write-pointer idiom](#the-write-pointer-stable-partition-idiom) ·
[Reversal & rotation](#reversal-and-rotate-by-k) · [Prefix sums](#prefix-sums-1d) ·
[Difference arrays](#difference-arrays-range-update) ·
[2D matrices](#2d-matrices) ·
[Kadane](#kadanes-algorithm) · [Strings](#string-specific-techniques) ·
[Cyclic sort & index-as-hash](#cyclic-sort-and-the-index-as-hash-trick) ·
[Majority vote & next permutation](#two-more-array-ideas) ·
[Question decoding](#question-decoding) ·
[Problem set](#-problem-set--arrays--strings) ·
[References](#-references--further-reading) ·
[Problem index](#-problem-index)

---

## The memory model

### Contiguous memory and O(1) access

**In one line.** An array is a single unbroken block of memory; element *index* lives
at a position you can *compute*, so reading it is one arithmetic step, not a
search.

> 🌍 **Real-world analogy.** A street of identical houses with consecutive numbers.
To visit house #47 you don't knock on every door — you know the first house's
location and each house is the same width, so you walk straight to
`start + 47 × width`. That single multiply-and-add is the whole magic.

**🧠 Why it works.** The address of element `index` is `base + index × elementSize`. If an array of 4-byte `Int`s starts at address 1000, element 3 is at 1000 + 3 × 4 = 1012. One
multiplication and one addition give the answer for any index and any length of array, which is
what **O(1)** means here. The **invariant** (a fact that stays true) is: **every element occupies
the same number of bytes and they are laid out back-to-back with no gaps.**

Break either property (variable-size elements, or gaps) and the formula dies — which is
exactly why arrays store *fixed-size* elements (an `int`, or a *reference* to an
object, never a variable-length object inline).

Two consequences fall straight out of this:

- **Random access is O(1).** Index 0 and index 1,000,000 cost the same.
- **Cache locality** means nearby data can share a fast cached memory block.
  CPUs fetch memory in ~64-byte *cache lines*. With 4-byte `Int` elements, one
  aligned line holds 16 values; loading one can bring its neighbours into cache.

  A linear scan can therefore be much faster than a linked-list walk of the same
  length even though both are O(n): fewer cache misses can improve the constant
  factor by an order of magnitude or more. **A common interview question** is
  "both are O(n), so why is the array faster?" The answer is this effect, called *spatial
  locality*. (A **linked list** stores each value in its own object with a reference to the next
  one, so consecutive values can be anywhere in memory; see [chapter 10](10-linked-lists.md).)

```mermaid
flowchart LR
    Base["base = 1000"] --> First["numbers at 0 @ 1000"]
    First --> Second["numbers at 1 @ 1004"]
    Second --> Third["numbers at 2 @ 1008"]
    Third --> Indexed["numbers at index @ 1000 + index*4"]
```

**🤔 In plain English.**

| Symbol | Meaning |
|--------|---------|
| `base` | Memory address of the first element. |
| `index * 4` | Offset in bytes (`4` = size of an `Int`). |
| `base + index*4` | Address of `numbers[index]` — computed, never searched. |
| cache line | The ~64-byte chunk the CPU loads around any access. |

> 🏭 **Where this is actually used.** Audio and image processing keep samples in
dense buffers, combining direct indexed access with cache-friendly sequential scans.

> 📖 **Go deeper:** [Kotlin arrays](https://kotlinlang.org/docs/arrays.html)

### Why insert-in-the-middle is O(n)

**🧠 Why it works (against you).** Having no gaps is what makes reading fast, and it is also
what makes inserting slow. To
insert at index `k` in an array of length `n`, every element from `k` to `n-1`
must **shift one slot right** to open a hole — that's `n - k` moves, O(n) in the
worst case (insert at front). Deletion is the mirror image: shift left to close
the gap. There is no cheaper way while keeping the elements next to each other and in order.

This is the fundamental array trade-off:

| Operation | Array | Why |
|-----------|-------|-----|
| Read/write by index | **O(1)** | Address is computed. |
| Append, for a growable list (amortised: averaged over a sequence of operations) | **O(1)** | Usually free space at the end (see below). A plain array cannot grow. |
| Insert/delete at front/middle | **O(n)** | Must shift the tail to keep contiguity. |
| Search (unsorted) | O(n) | No structure to exploit. |
| Search (sorted) | O(log n) | [Binary search](07-binary-search.md). |

### Dynamic array growth & amortised O(1) append

**In one line.** A fixed array cannot grow; a **dynamic array** wraps it with a
`size` and replaces it when full (`ArrayList`, C++ `vector`, Python `list`).

> 🌍 **Real-world analogy.** Put books into a crate until it fills, then move them
all into a much larger crate. Most new books just drop into spare space; only
occasionally must you carry every old book again. Growing by a factor leaves
room for many cheap additions before the next move.

Kotlin's `MutableList` is an interface; `mutableListOf()` commonly returns a JVM
`ArrayList`, but other implementations need not be array-backed. When an
array-backed list fills, it allocates a **bigger** backing array and copies
everything over.

**🧠 Why doubling gives amortised O(1) — the proof.** Naively a resize is O(n)
(copy everything), so append looks O(n). But if we **double** capacity on each
resize, resizes get rarer exponentially.

In the simple **doubling model**, insert `n` elements starting from capacity 1.
Copies occur at old capacities
`1, 2, 4, 8, …`, each `< n`; their sum is `< 2n`. For 9 insertions that is 1 + 2 + 4 + 8 = 15
copies, fewer than 18. So `n` writes plus all resize
copies still cost `O(n)` total → **O(1) amortised per append.**

> 💡 The key is the **geometric** series. If you grew by a *constant* (say +10
> each time) instead, resizes at 10, 20, 30, … copy `10 + 20 + … + n ≈ n²/20`
> total → **O(n) amortised**, quadratic overall. Growing by a *factor* rather than by a fixed
> *amount* is what gives amortised O(1). Java's `ArrayList` grows ~1.5×, Kotlin's
> `ArrayList` (it *is* `java.util.ArrayList`) the same; both are geometric.

```mermaid
flowchart LR
    Full["size 4 / capacity 4<br/>append!"] --> Allocate["allocate capacity 8"]
    Allocate --> Copy["copy 4 old elements"]
    Copy --> Append["write new element<br/>size 5 / capacity 8"]
    Append --> Spare["next 3 appends<br/>are free O(1)"]
```

**🤔 In plain English.**

| Step | Cost | How often |
|------|------|-----------|
| Plain append into spare capacity | O(1) | almost always |
| Grow + copy | O(n) | only when full, and *rarely* (doubling) |
| Averaged over many appends | **O(1)** | amortised |

**⏱️ Complexity.** Access O(1); append amortised O(1) (worst-case single append
O(n) during a resize); insert/delete at position O(n). Space O(n). While a doubling resize copies, the old
array and the new one exist together, about three times the old size in total.

**🎯 How to recognise it matters.** Any time you're asked "why is `ArrayList.add`
sometimes slow?", "what's the cost of building a list by appending in a loop?", or
"array vs linked list" — the doubling argument is the answer.

**Beginner procedure for any array-operation question:**

1. Ask whether the operation uses an index, scans values, or changes the layout.
2. For indexed access, compute the address directly → O(1).
3. For insert/delete, count how many later elements must shift → O(n) worst case.
4. For repeated appends, total all resize copies across the whole sequence →
   O(1) amortised per append with geometric growth.

Example: inserting `9` at index `1` in `[2,4,6,8]` must move `4,6,8`, producing
`[2,9,4,6,8]`. The expected work is three shifts plus one write. A linked list can
insert in O(1) **only after** the insertion node is already known; finding that
position is still O(n). The common pitfall is comparing operation labels without
including the search needed to reach the position.

**🐛 Bugs & edge cases.**
- Assuming append is *always* O(1) — a single append can be O(n) (a resize). Only
  the *amortised* bound is O(1). Matters for real-time/latency-sensitive code.
- `ArrayList(initialCapacity)` when you know the size avoids all resizes — free
  win, sometimes asked as "how would you optimise this hot loop?".

**🎤 How interviewers probe it.**
- *"Both array and linked list are O(n) to scan — why prefer the array?"* → cache
  locality; contiguous memory, prefetching (commonly reported at Google/Meta).
- *"Prove `add` is amortised O(1)."* → the geometric-sum argument above.
- *"What if we grew by +1 each time?"* → O(n) amortised, quadratic total.
- *"How do you get O(1) delete from the middle if order doesn't matter?"* →
  swap the target with the last element, then remove the last (no shift).

> 🏭 **Where this is actually used.** Java/Kotlin's `ArrayList` uses this growth
strategy to collect an initially unknown number of records without reallocating
on every append.

> 📖 **Go deeper:** [Amortised analysis](03-complexity-analysis.md#6-amortised-analysis) · [Kotlin arrays](https://kotlinlang.org/docs/arrays.html)

---

## Kotlin arrays and strings

### `IntArray` vs `Array<Int>` — the boxing trap

**In one line.** `IntArray` is a real primitive `int[]`; `Array<Int>` is
`Integer[]` — a box around every element, and boxes cost.

> 🌍 **Real-world analogy.** An unboxed array is a numbered tray holding coins
directly in its slots. A boxed array keeps claim tickets in those slots, with
the coins in envelopes elsewhere; reaching a coin means following its ticket first.

**🧠 Why it works (and why boxing hurts).** The JVM has primitive `int` (4 bytes,
lives inline in the array) and boxed `java.lang.Integer` (a heap object with a
header + the int, reached via a *reference*). `IntArray` stores the 4-byte ints
contiguously — perfect cache locality, no indirection.

`Array<Int>` stores *references* to `Integer` objects scattered on the heap:
each access follows a reference, which may miss the cache; each boxed value is typically a
16-byte object (small values such as −128 to 127 are shared rather than created again), and creating them gives the garbage collector more objects to track.

| | `IntArray` | `Array<Int>` |
|---|-----------|--------------|
| Backing | `int[]` (primitive) | `Integer[]` (boxed) |
| Per-element memory | 4 bytes | a 4- or 8-byte reference, plus typically 16 bytes per boxed object |
| Cache behaviour | contiguous ints | pointer chase per element |
| Create | `IntArray(size)`, `intArrayOf(1,2)` | `Array(size) { 0 }`, `arrayOf(1,2)` |
| Default value | `0` | must supply (`Array(size){0}`) |
| Use when | numbers, hot loops (**default**) | generics; use `Array<Int?>` if you need `null` |

```kotlin
val numbers = IntArray(5)                 // [0,0,0,0,0] primitive, fast
val values = intArrayOf(3, 1, 4, 1, 5)    // literal
val boxedNumbers = Array(5) { 0 }         // Integer[] — boxed, avoid for numbers
val rowCount = 2; val colCount = 3
val grid = Array(rowCount) { IntArray(colCount) }  // 2D: array of primitive rows ✅
```

> ⚠️ **Interview default: reach for `IntArray`/`LongArray`/`CharArray`.** Use a boxed array
> only for a generic type or, as `Array<Int?>`, when entries may be `null`. Also note `List<Int>` (e.g.
> from `buildList`) is boxed too — fine for clarity, but for a tight numeric inner
> loop prefer `IntArray`.

### `ArrayList`, `String`, `StringBuilder`, `CharArray`, substring cost

- **`ArrayList` is the usual Kotlin mutable-list implementation.**
  `mutableListOf()` on the JVM gives you a `java.util.ArrayList`. It grows by
  roughly 1.5× rather than doubling, but growth is still geometric: O(1)
  amortised append and O(n) middle insert. `MutableList` itself is only an
  interface, so do not assume every implementation has these constants.
- **`String` is immutable.** Backed by a private `char[]` (or byte[] + coder since
  Java 9's *compact strings*). Every "modification" (`+`, `replace`, `uppercase`)
  allocates a **new** string. Concatenating in a loop with `+` is the classic
  **O(n²)** trap.
- **`StringBuilder` is the mutable escape hatch.** It's a dynamic char buffer:
  `append` is amortised O(1), and you pay one O(n) `toString()` at the end.

```kotlin
// ❌ O(n^2): each += copies the whole accumulated string
fun buildWithConcatenation(characters: CharArray): String {
    var text = ""
    for (character in characters) text += character
    return text
}

// ✅ O(n): amortised O(1) appends, one final materialisation
fun buildWithBuilder(characters: CharArray): String {
    val builder = StringBuilder()
    for (character in characters) builder.append(character)
    return builder.toString()
}
```

- **`CharArray`** is the primitive `char[]` — use it when you need to mutate
  characters in place (e.g. reverse a string, sort characters). `String(charArray)`
  and `text.toCharArray()` convert.
- **`String.substring` is O(n), not O(1).** Historically (Java 6) substring shared
  the parent's `char[]` in O(1). **Java 7u6+ changed it to copy** (to avoid a
  memory-leak footgun where a tiny substring pinned a huge backing array). So in
  Kotlin/modern-JVM, `text.substring(start, end)` **allocates and copies `end - start` chars →
  O(n)**.

  This matters: building many substrings inside a loop (e.g. naive
  palindrome or DNA-sequence code) can be secretly O(n²) or worse.

```mermaid
flowchart TD
    Slice["text.substring(start, end)"] --> Allocate["allocate new char array of end-start"]
    Allocate --> Copy["copy chars start..end-1"]
    Copy --> Cost["O(end - start) time & space"]
```

**🤔 In plain English.**

| You wrote | Hidden cost | Fix |
|-----------|-------------|-----|
| `text += character` in a loop | O(n²) — copies each time | `StringBuilder.append` |
| `text.substring(start, end)` | O(n) copy (not O(1)) | compare indices instead of slicing |
| `Array<Int>` for numbers | boxing, cache misses | `IntArray` |
| `list.add(0, value)` in a loop | O(n) shift each time | append + reverse, or `ArrayDeque` (a deque supports adding/removing at either end) |

**⏱️ Complexity summary.** `StringBuilder.append` amortised O(1); `toString()` O(n);
`substring(start,end)` O(end−start); `IntArray` access O(1) with no boxing.

**🎯 How to recognise it.** "Build a string from pieces" → `StringBuilder`.
"Compare/scan characters" → indices into the original or `CharArray`; avoid
`substring`. "Store lots of numbers" → primitive array.

**🐛 Bugs & edge cases.**
- `'a' + 1` in Kotlin is a `Char` → `'b'`; but `'a'.code + 1` is an `Int` `98`.
  Mixing them up is a common compile/logic error. Use `character - 'a'` (an `Int` 0–25)
  for frequency indexing.
- `String.toCharArray()` copies; mutating it does **not** change the string
  (strings are immutable — there's nothing to mutate).
- Kotlin has no `char`↔`int` implicit conversion like Java; be explicit with
  `.code` and `Char(code)`. A `Char` holds one 16-bit unit, so characters outside the basic range,
  such as most emoji, take two; build those with `String(Character.toChars(codePoint))`.

**🎤 How interviewers probe it.**
- *"Is Kotlin's `substring` O(1)?"* → No, O(n) since Java 7u6; it copies.
- *"Why did your string-building loop get [time limit exceeded (TLE)](03-complexity-analysis.md#8-reading-constraints-backwards)?"* →
  `+=` is O(n²); use `StringBuilder`.
- *"`IntArray` vs `List<Int>` for a [dynamic programming (DP)](17-dynamic-programming.md#the-universal-5-step-recipe) table?"* →
  DP stores answers to smaller subproblems for reuse. `IntArray` avoids boxing
  and is cache-friendly; prefer it in hot loops.

**Numbered Kotlin choice guide:**

1. Use `IntArray`/`LongArray`/`CharArray` for dense primitive data and hot loops.
2. Use `Array<T>` when elements are objects, nullable, or generic.
3. Use `StringBuilder` when output grows piece by piece.
4. Use `CharArray` when characters must be changed in place.
5. Treat `substring`, `toCharArray`, `sorted()` and collection conversions as copies. `sort()` is different: it
   changes the array you call it on.

Example: building `"abcd"` one character at a time should use four
`StringBuilder.append` calls and one final `toString()`, for Θ(n) total work.
Repeated `text += character` copies lengths `0+1+2+3`, producing the same answer but
Θ(n²) work. Prefer the clearer high-level collection API when input is small and
performance is not binding; prefer primitive arrays in numeric inner loops.

> 🏭 **Where this is actually used.** JVM text exporters use `StringBuilder` to
assemble records incrementally. Numeric batch-processing loops use primitive
arrays to avoid boxing their input values.

> 📖 **Go deeper:** [Kotlin arrays](https://kotlinlang.org/docs/arrays.html) · [Kotlin strings](https://kotlinlang.org/docs/strings.html)

---

## ⚠ Integer overflow and the `Int` vs `Long` decision

Most techniques in this chapter add numbers up, so settle this before using them.

**The trap.** Kotlin `Int` is a 32-bit signed integer: range `−2,147,483,648 …
2,147,483,647` (`Int.MIN_VALUE`/`Int.MAX_VALUE`). It uses **two's complement**:
the top bit contributes `−2³¹`, while the other bits contribute positive powers
of two. **Arithmetic silently wraps around** on overflow — no exception, just a
wrong (often negative) answer. This bites in three classic places:

1. **Sums of many/large values.** `prefix` sums, subarray sums, "sum of the whole
   array" — 10⁵ elements each up to 10⁹ overflow `Int` (~2.1×10⁹) instantly. **Use
   `Long`.**
2. **The midpoint of two large positions**, which you will need in
   [binary search](07-binary-search.md). `(low + high) / 2` overflows when `low + high >
   Int.MAX_VALUE`. For ordinary non-negative array indices,
   `low + (high - low) / 2` or `(low + high) ushr 1` is safe. If endpoints may span the
   full signed `Int` range, widen before subtracting — see
   [binary search](07-binary-search.md#overflow-safe-midpoint).
3. **Products.** `first * second` overflows far sooner than sums (two 10⁵ values overflow).
   Cast to `Long` *before* multiplying: `first.toLong() * second`, not `(first * second).toLong()`
   (the latter overflows first, then widens the garbage).

> 💡 **Unsigned shift note:** Kotlin spells unsigned right shift `ushr`: shift bits right and fill with zeroes, unlike `shr`, which copies the sign bit. That is why the midpoint shortcut above can recover a non-negative average even if `low + high` wrapped.

**🧠 Why `Long` isn't a free default.** `Long` is 64-bit — it doubles memory in
large arrays and is marginally slower. So the decision is: **use `Int` by default;
switch to `Long` the moment accumulation or multiplication can exceed ~2.1×10⁹.**

When even `Long` (~9.2×10¹⁸) can overflow (huge products, factorials), you need
`BigInteger` or **modular arithmetic** (see
[math](19-math-and-number-theory.md#modular-arithmetic)).

**🤔 In plain English.**

| Situation | Type | Why |
|-----------|------|-----|
| Index, small count, single element | `Int` | fits easily, cheaper |
| Prefix/subarray/whole-array **sum** | `Long` | n × maxVal blows past `Int` |
| **Product** of two ints | `Long` (cast first) | products overflow fast |
| Binary-search midpoint | `Int` but `low + (high-low)/2` | avoid `low+high` overflow |
| Factorials, giant products | `BigInteger` / mod | exceeds `Long` too |

**Numbered overflow check:**

1. Estimate the largest sum as `count × maxAbsValue`.
2. Estimate products before writing the expression.
3. Widen an operand **before** multiplication.
4. Use an overflow-safe midpoint for binary search.
5. If even `Long` is too small, choose `BigInteger` or the required modulus.

```kotlin
val first = 100_000; val second = 100_000
// ❌ overflows: the multiply happens in Int, THEN the wrong result is widened
val bad: Long = (first * second).toLong()
// ✅ widen first before multiplying → the whole multiply is in Long
val good: Long = first.toLong() * second

// Safe even when signed Int endpoints are far apart:
val low = Int.MIN_VALUE; val high = Int.MAX_VALUE
val middle = (low.toLong() + (high.toLong() - low.toLong()) / 2L).toInt()
```

These declarations give `bad = 1,410,065,408`, `good = 10,000,000,000`, and
`middle = -1`. The incorrect multiplication is deliberately labelled ❌.

> 💡 **Concrete scale check:** `100,000` values of `1,000,000,000` can sum to `10¹⁴`; the expected type is `Long`, not `Int`. `LongArray` costs more memory, so `Int` remains the better choice for indices and proven-small values. The pitfall is widening after the overflow has already happened: `(first*second).toLong()` is too late.

**🎤 How interviewers probe it.** *"Constraints say `numbers.length ≤ 10⁵`,
`numbers[index] ≤ 10⁴` — does your sum fit in an `Int`?"* (10⁵ × 10⁴ = 10⁹ fits, provided the values are not below −10⁴ either; with
values up to 10⁹ it would not). Always **do the multiplication `n × maxVal` in your
head** and pick the type accordingly. Say the estimate aloud when you choose the type.

> 📖 **Go deeper:** [Kotlin numbers and overflow](25-kotlin-toolkit.md#8-numbers-overflow-modulo-and-bits) · [Safe midpoints](07-binary-search.md#overflow-safe-midpoint)

---

## The write-pointer ("stable partition") idiom

### In-place filtering with a slow/fast pointer

**The problem.** Move all the zeroes in `[0,1,0,3,12]` to the end, keeping the other values in
order: `[1,3,12,0,0]`.

**The slow way.** Walk along the array; whenever you meet a zero, remove it by shifting
everything after it one place left, and put the zero at the end. (Then look at the same position again, since a
new value has moved into it, and do not walk into the zeroes already at the end.) Each removal is the "delete from
the middle" operation from the memory section, so it moves up to `n` values. With many zeroes that
is O(n²): 10,000 zeroes at the front of 20,000 values cost over 100 million moves.

**What is repeated?** The value `12` is shifted once for every zero before it: from index 4 to 3,
then from 3 to 2. It only needed to travel once, straight to index 2. And we know where it belongs
as soon as we reach it: right after the values already kept. So keep one number, *how many values I
have kept so far*, and use it as the position to write the next one.

**In one line.** A **write pointer** is an index for "where the next kept element goes".
Keep a **read index** scanning ahead; copy kept elements to the write index.
You compact the array in place in one pass.

> 🌍 **Real-world analogy.** Lay letters in a row, with one finger inspecting them
left to right and another marking the next position to fill. Slide keepers into
that position and discard junk; advance the filling finger only for a keeper.
The filling finger never passes the inspecting finger, so unread mail stays safe.

**🧠 Why it works — the invariant.** At all times: **`numbers[0 until write]` contains
exactly the kept elements seen so far, in their original relative order, and every
index `< write` is finalised.** Each step, `read` inspects one element; if it
passes the keep-test (predicate), we write it at `write` and advance `write`.

Because `write ≤ read` whenever we are about to write, we never overwrite an unread element — that makes
the in-place move safe. When `read` reaches the end, `write` is the kept count.
The heading's **stable partition** means grouping without changing relative
order; this filtering variant preserves the kept group and discards the rest.
It needs O(1) extra space.

```mermaid
flowchart LR
    subgraph pass
      Write["write = keptCount<br/>(kept so far)"]
      Read["read = index<br/>(scanning)"]
    end
    Read -->|"keep numbers at read?"| Keep["numbers at write++ = numbers at read"]
    Read -->|skip| Skip["read++ only"]
```

**🤔 In plain English.**

| Pointer | Role | Invariant |
|---------|------|-----------|
| `write` | next slot for a kept element | everything before it is final & kept |
| `read` | current element under inspection | `write ≤ read` always |
| gap `read − write`, before each step | number of skipped elements so far | never negative |

**Numbered steps:**

1. Set `write = 0`; the final prefix is initially empty.
2. Move `read` through every element exactly once.
3. If the element should stay, copy it to `numbers[write]` and increment `write`.
4. If the output must fill the whole array, overwrite the remaining tail.
5. Return `write` when the problem asks for the new logical length.

**Kotlin template.**

Here `numbers` names the input array. Across the templates, `index`, `low`, `high`,
`left`, and `right` are positions or bounds; `size` is a size, `target` a problem parameter,
`result` a result, and `sum` a total. Kotlin's `indices` gives valid indices;
`until` excludes its end, whereas `..` includes both ends.

```kotlin
// Generic stable-keep: compact elements satisfying `keep`, return new length.
fun compact(numbers: IntArray, keep: (Int) -> Boolean): Int {
    var write = 0
    for (read in numbers.indices) {
        if (keep(numbers[read])) {
            numbers[write] = numbers[read]   // decision point: sometimes swap instead of copy
            write++
        }
    }
    return write                 // numbers[0 until write] is the compacted result
}

// Move Zeroes (LC 283): keep non-zeros stable, zero-fill the tail.
fun moveZeroes(numbers: IntArray) {
    var write = 0
    for (read in numbers.indices) if (numbers[read] != 0) numbers[write++] = numbers[read]
    while (write < numbers.size) numbers[write++] = 0
}

// Remove Duplicates from Sorted Array (LC 26): keep first of each run.
fun removeDuplicates(numbers: IntArray): Int {
    if (numbers.isEmpty()) return 0
    var write = 1
    for (read in 1 until numbers.size)
        if (numbers[read] != numbers[write - 1]) numbers[write++] = numbers[read]
    return write
}
```

**State snapshot — `moveZeroes([0,1,0,3,12])`.** The prefix before `write` is the
final stable sequence; cells at and after `write` are not meaningful until the
zero-fill pass.

| `read` / inspected value | action | `write` after | `numbers` after: final prefix \| unfinished tail |
|---|---|---:|---|
| 0 / 0 | skip | 0 | `[] \| [0,1,0,3,12]` |
| 1 / 1 | write at 0 | 1 | `[1] \| [1,0,3,12]` |
| 2 / 0 | skip | 1 | `[1] \| [1,0,3,12]` |
| 3 / 3 | write at 1 | 2 | `[1,3] \| [0,3,12]` |
| 4 / 12 | write at 2 | 3 | `[1,3,12] \| [3,12]` |
| fill / — | set indices 3..4 to 0 | 5 | `[1,3,12,0,0] \| []` |

```mermaid
flowchart LR
    Input["read prefix<br/>0, 1, 0, 3, 12"] --> Empty["write=0<br/>no kept values"]
    Empty --> First["after read=1<br/>1 | ?, ?, ?, ?<br/>write=1"]
    First --> Second["after read=3<br/>1, 3 | ?, ?, ?<br/>write=2"]
    Second --> Third["after read=4<br/>1, 3, 12 | ?, ?<br/>write=3"]
    Third --> Filled["zero-fill tail<br/>1, 3, 12, 0, 0"]
```

> 💡 **Core invariant:** The meaningful lines are the predicate and `numbers[write++] = numbers[read]`: together they say "only kept values extend the final prefix." The second loop does not discover more keepers; it overwrites stale tail cells.

The same steps deduplicate sorted input: `[1,1,2,2,3]` returns logical length `3`
with final prefix `[1,2,3]`. Sorting first would make this usable on unsorted data,
but changes the total cost to O(n log n) and may violate an order-preservation
requirement.

- **⏱️ Complexity:** Time **O(n)** — each element is read once and the array receives O(n) writes. Space **O(1)** — in place, two indices. Copy-then-fill performs one stable compaction plus a tail fill. A swap variant avoids the separate fill but can write twice per moved non-zero; if writes matter, count them for the actual input and skip self-writes.
- **🎯 How to recognise it:** "Remove/move X **in place**", "return the new length", "**do not allocate** another array", "preserve relative order" on a single array.

**🐛 Bugs & edge cases.**
- Empty array (`removeDuplicates` must guard `write = 1` start).
- In the dedup variant, compare with the **last kept** element, `numbers[write-1]`, not `numbers[write]`,
  which has not been filled yet.
- Forgetting to zero-fill the tail in "move zeroes" (the values after `write` are
  stale).
- The "keep at most 2 of each" variant (LC 80): compare against `numbers[write-2]`.

**🎤 How interviewers probe it.**
- *"Can you do it without extra space?"* → yes, that's the whole point.
- *"Reduce the number of writes."* → skip the copy when `read == write`, relevant for wear-levelling/flash storage framings.
- *"Keep at most `limit` copies of each"* (with `limit` at least 1) → keep the value if `write < limit`, or if it differs from
  `numbers[write - limit]`. That entry is `limit` places back in the kept part, so equality means `limit` copies are
  already there.

> 🏭 **Where this is actually used.** Batch-processing code compacts valid records
in reusable buffers before writing them out, avoiding a second full-sized buffer.

> 📖 **Go deeper:** [Same-direction pointers](06-two-pointers-and-sliding-window.md#same-direction--fast-slow-pointers) · [In-place algorithms](https://en.wikipedia.org/wiki/In-place_algorithm)

---

## Reversal and rotate-by-k

### The three-reversal rotation trick

**The problem.** Rotate `[1,2,3,4,5,6,7]` right by 3, giving `[5,6,7,1,2,3,4]`, without a second
array.

**The slow way.** Rotate by one, three times: save the last value, shift everything right, and put
it at the front. Each round moves `n` values, so rotating by `k` costs O(n·k), and every value is
moved again and again on its way to a place we could have calculated.

**How would you find something better?** Compare the input and the output as blocks:

```text
input:    1 2 3 4 | 5 6 7
output:   5 6 7 | 1 2 3 4
```

The blocks swap places, and inside each block the order is unchanged. Is there any cheap operation
that moves the last block to the front? Reversing the whole array does: `7 6 5 | 4 3 2 1`. The
blocks are now in the right places, but each is backwards. And we know how to fix something that is
backwards: reverse it again.

**In one line.** To rotate an array right by `rotation`, **reverse the whole thing, then
reverse the first `rotation`, then reverse the rest** — three linear reversals, O(1)
space, no temp array.

> 🌍 **Real-world analogy.** A row of books you want to cycle. Flip the *entire*
shelf end-for-end, then flip the two sections back individually. The two flips undo
the internal scrambling but keep the block-swap the full flip achieved.

**🧠 Why it works.** Right-rotating by `rotation` means the last `rotation` elements move to the
front, preserving each block's internal order: `[A | B] → [B | A]` where `B` is the
last `rotation`. Reversing the whole array gives `[reverse(B) | reverse(A)]`. Reversing
each part *individually* restores each block's order: `reverse(reverse(B)) = B` and
`reverse(reverse(A)) = A`, leaving `[B | A]` — exactly the rotation.

The algebra is the identity **`rotate(A·B) = reverse(reverse(A)·reverse(B))`**:
`(A·B)^R = B^R · A^R`, and reversing each half again yields `B·A`. That
`(XY)^R = Y^R X^R` reversal law is the whole proof.

```mermaid
flowchart TD
    Input["1 2 3 4 5 6 7, rotation=3"] --> ReverseAll["reverse all → 7 6 5 4 3 2 1"]
    ReverseAll --> ReverseFirst["reverse first rotation=3 → 5 6 7 | 4 3 2 1"]
    ReverseFirst --> ReverseRest["reverse rest → 5 6 7 | 1 2 3 4"]
    ReverseRest --> Result["result: 5 6 7 1 2 3 4 ✓"]
```

**🤔 In plain English.**

| Step | Effect |
|------|--------|
| reverse `[0, size)` | brings the last `shift` to the front, but internally backwards |
| reverse `[0, shift)` | fixes the order of the moved-to-front block |
| reverse `[shift, size)` | fixes the order of the pushed-back block |

**Numbered steps:**

1. Return immediately for an empty array.
2. Normalise `rotation` into `0 until size`; the code calls this amount `shift`.
3. Reverse the whole array.
4. Reverse the first `shift` elements.
5. Reverse the remaining `size - shift` elements.

The copy-to-new-array alternative is easier to derive and has the same O(n) time,
but it uses O(n) extra space. The
[greatest common divisor (GCD)](19-math-and-number-theory.md#euclids-algorithm) —
the largest divisor shared by two integers — determines the GCD-cycle method's
cycles. That also uses O(1) space, but its bookkeeping is easier to get wrong.

**Kotlin template.**

```kotlin
fun rotate(numbers: IntArray, rotation: Int) {
    val size = numbers.size
    if (size == 0) return
    val shift = Math.floorMod(rotation, size) // normalise safely for positive size
    if (shift == 0) return
    reverse(numbers, 0, size - 1)
    reverse(numbers, 0, shift - 1)
    reverse(numbers, shift, size - 1)
}

private fun reverse(numbers: IntArray, low: Int, high: Int) {
    var left = low; var right = high
    while (left < right) {
        val savedValue = numbers[left]
        numbers[left] = numbers[right]; numbers[right] = savedValue
        left++; right--
    }
}
```

**⏱️ Complexity.** Time **O(n)** (three reversals, each ≤ n/2 swaps). Space
**O(1)** — in place. The naive "copy each value to position `(index + shift) % size` of a new array" is also O(n) time
but **O(n) space**; the juggling/GCD-cycles method is O(n)/O(1) too but far more
error-prone — the three-reversal trick is the interview favourite.

**🎯 How to recognise it.** "Rotate array by rotation", "**in place**, O(1) extra space",
"cyclically shift". Whole-array reversal alone triggers on "reverse in place".

**🐛 Bugs & edge cases.**
- **Not normalising `rotation`.** For non-empty input, use `Math.floorMod(rotation, size)` for
  positive or negative shifts. Unlike `((rotation % size) + size) % size`, it avoids overflowing
  the intermediate addition when `size` is large.
- `rotation % size == 0` → return early. Without the early return the reversals still cancel,
  but they do two unnecessary full passes.
- Left-rotate by `rotation`: normalise first to get `shift`, then right-rotate by `size - shift`.

**🎤 How interviewers probe it.**
- *"O(1) space?"* → three-reversal or cyclic-juggle; not the copy method.
- *"Left vs right rotation?"* → adjust the split point (`size - shift`, after normalising).
- *"What if `rotation` is huge or negative?"* → normalise with `Math.floorMod(rotation, size)`.

> 🏭 **Where this is actually used.** Cyclic shifts align periodic samples or reorder
stored schedules; three reversals perform the physical rearrangement without a
second buffer. A ring buffer can instead move a logical start index.

> 📖 **Go deeper:** [Rotate Array practice](https://leetcode.com/problems/rotate-array/) · [In-place algorithms](https://en.wikipedia.org/wiki/In-place_algorithm)

---

## Prefix sums (1D)

### Range sums in O(1) after O(n) preprocessing

**The problem.** You have daily sales `[3,-1,4,2]` (a negative day is a refund) and must answer many
questions of the form "what was the total from day `left` to day `right`?".

**The slow way.** Add up the days for each question. With 100,000 days and 100,000 questions, that
is up to 10 billion additions.

**What is repeated?** The question "days 0–3" adds days 0, 1 and 2, and so does "days 0–2". Different
questions keep re-adding the same early days. Suppose you had already written the running total
after each day: 3, 2, 6, 8. Then "days 1–3" is the total up to day 3 minus the total up to day 0:
8 − 3 = 5. No adding up at all.

**In one line.** A **prefix sum** totals everything before a position. Precompute
these cumulative sums once; then **any** range sum is a single subtraction.

> 🌍 **Real-world analogy.** A running odometer. To find how far you drove between
mile-marker readings at 9am and 11am, you don't re-drive the route — you subtract
the two odometer readings. For an inclusive range, `prefix[right+1] − prefix[left]` is exactly that.

**🧠 Why it works — the invariant.** Define `prefix[0] = 0` and
`prefix[index] = numbers[0] + numbers[1] + … + numbers[index-1]` (sum of the first `index` elements). The
invariant is **`prefix[index]` = sum of everything strictly before index `index`.** Then
the sum of `numbers[left..right]` (inclusive) telescopes:
`(numbers[0]+…+numbers[right]) − (numbers[0]+…+numbers[left-1]) = prefix[right+1] − prefix[left]`.

All the shared prefix cancels — that cancellation *is* the trick. Using a
**size `n+1`** array with a leading zero removes every `left == 0` edge case.

```mermaid
flowchart LR
    BeforeRange["prefix at left = sum 0..left-1"] --- ThroughRange["prefix at right+1 = sum 0..right"]
    ThroughRange --> Range["range left..right = prefix at right+1 − prefix at left"]
```

**🤔 In plain English.**

| Term | Meaning |
|------|---------|
| `prefix[0]` | `0` — sum of nothing (a sentinel: an extra boundary value that avoids special cases) |
| `prefix[index]` | sum of `numbers[0..index-1]` |
| `prefix[right+1] − prefix[left]` | sum of `numbers[left..right]` inclusive, in **O(1)** |

**Numbered steps for immutable range sums:**

1. Allocate `prefix` with length `n+1` and set `prefix[0] = 0`.
2. Build `prefix[index+1] = prefix[index] + numbers[index]`.
3. Answer inclusive `[left,right]` with `prefix[right+1] - prefix[left]`.

Example: `[3,-1,4,2]` builds `[0,3,2,6,8]`; query `[1,3]` returns
`8-3 = 5`. Scanning each query directly uses O(1) space but O(n) time per query.
Use a Fenwick/segment tree instead when updates and queries are interleaved.

**Kotlin template.**

**Watch out.** Overflow means a result exceeds its integer type's range.
Kotlin wraps rather than throwing; this template uses `Long` to hold larger sums.

```kotlin
class RangeSum(numbers: IntArray) {
    // Long guards against Int overflow when summing many/large values.
    private val prefix = LongArray(numbers.size + 1)
    init { for (index in numbers.indices) prefix[index + 1] = prefix[index] + numbers[index] }
    // sum of numbers[left..right] inclusive
    fun query(left: Int, right: Int): Long = prefix[right + 1] - prefix[left]
}
```

> 🏭 **Where this is actually used.** Reporting tools use cumulative totals to answer
many date-range queries over unchanged transaction or sensor histories.

> 📖 **Go deeper:** [USACO prefix sums](https://usaco.guide/silver/prefix-sums)

### Subarray-sum-equals-k with a hashmap

**The problem.** Count the subarrays (runs with no gaps) of `[1,-1,1]` whose sum is exactly 1.

**The slow way.** Try every start and extend it to every end, keeping a running sum:

```kotlin
fun subarraySumSlow(numbers: IntArray, target: Int): Long {
    var count = 0L
    for (start in numbers.indices) {
        var sum = 0L
        for (end in start until numbers.size) {
            sum += numbers[end]
            if (sum == target.toLong()) count++
        }
    }
    return count
}
```

It finds `[1]`, `[1,-1,1]` and the last `[1]`, so 3. There are about `n²/2` start–end pairs, so it is
O(n²).

**What is repeated?** Fix the end of the run and ask which starts work. By the prefix-sum rule, the
sum from `start` to `end` is *(total through `end`) − (total before `start`)*. We need that to equal
`target`, so we need a start with

```text
total before start  =  total through end − target
```

The slow version searches all earlier starts for that number, again and again for each end. But "how
many earlier totals had exactly this value?" is a question we can answer in one step if we keep a
tally of the totals seen so far. A `HashMap` is such a tally: it stores a value for each key and finds
a key in about constant time however many it holds. [Chapter 05](05-hashing.md) explains how; here we
only use it.

**In one line.** Count subarrays summing to `target` in O(n), even with negative values.

> 🌍 **Real-world analogy.** Write the running total of coins earned or spent on a
paper ledger after each transaction. A stretch earning exactly `target` coins net
starts at an earlier total `target` lower than today's. Repeated earlier totals mark
different possible starting points.

**🧠 Why it works.** A subarray
`numbers[left..right]` sums to `target` **if and only if** `prefix[right+1] − prefix[left] = target`, i.e.
`prefix[left] = prefix[right+1] − target`. So as we sweep `right` and compute the running prefix
`running`, we ask "how many earlier prefixes equalled `running − target`?" — a hashmap of prefix
frequencies answers in O(1).

**Numbered steps for prefix-frequency counting:**

1. Seed the map with prefix `0` seen once.
2. Add the current value to `running`.
3. Add `seen.getOrDefault(running-target, 0)` to `count`.
4. Record the current `running` prefix for later endpoints.

Checking before recording matters when `target = 0`: the current prefix is not an
earlier boundary and must not create an empty subarray.

```kotlin
// Subarray Sum Equals K (LC 560): count subarrays with sum == target.
fun subarraySum(numbers: IntArray, target: Int): Long {
    val seen = HashMap<Long, Int>().apply { put(0L, 1) }  // empty prefix
    var running = 0L; var count = 0L
    for (value in numbers) {
        running += value
        count += seen.getOrDefault(running - target, 0)  // earlier prefixes = running-target
        seen.merge(running, 1, Int::plus)
    }
    return count
}
```

**State snapshot — `[1,-1,1]`, `target = 1`.**

```mermaid
flowchart LR
    Seed["seed<br/>running=0<br/>seen={0:1}<br/>count=0"]
    First["read 1<br/>running=1<br/>need=0<br/>count=1"] -->
    Second["read -1<br/>running=0<br/>need=-1<br/>count=1"] -->
    Third["read 1<br/>running=1<br/>need=0<br/>seen(0)=2<br/>count=3"]
    Seed --> First
```

In the diagram, `need` labels the expression `running - target`, not a stored variable.
At the last element, `seen[0] == 2` represents two earlier cut positions with
prefix sum zero, so **two** subarrays ending there sum to `1`. This is why the map
stores frequencies, not merely membership, and why `{0:1}` must exist before the
scan.

**⏱️ Complexity.** Build O(n)/O(n). Range query O(1). Subarray-sum-equals-k O(n)
time, O(n) space (the hashmap). The slow version was O(n²).

**🎯 How to recognise it.** "Sum of range `[left, right]`" asked **many times** →
precompute prefix. "Count/find subarrays with sum = target" (works with **negatives**,
unlike sliding window!) → prefix + hashmap. "Subarray divisible by divisor" → same idea
keyed on `prefix mod divisor`.

**🐛 Bugs & edge cases.**
- **Overflow.** Sums of many/large ints overflow `Int`. Use `Long` for `prefix`
  (see ⚠️ overflow section).
- **Seed the map with `{0: 1}`** — an empty prefix — or you miss subarrays that
  start at index 0. Classic off-by-one.
- Prefix array of size `n+1`, not `n`, to avoid `left == 0` branching.
- For "subarray sum = target" with **negatives**, sliding window is *wrong* — you need
  the prefix+hashmap approach (monotonicity is broken; see
  [sliding window](06-two-pointers-and-sliding-window.md#variable-size-sliding-window)).

**🎤 How interviewers probe it.**
- *"What if values can be negative?"* → prefix+hashmap still works; sliding window
  doesn't (commonly used to separate candidates who memorised vs understood).
- *"Count subarrays divisible by divisor?"* → equal prefix remainders have a difference
  divisible by `divisor`; normalise negative remainders with `((prefix % divisor) + divisor) % divisor`.
- *"Immutable vs updatable ranges?"* → prefix sums for immutable; a
  [Fenwick tree (binary indexed tree, BIT)](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree)
  or segment tree
  for point updates.

> 🏭 **Where this is actually used.** Transaction-history analysis can count
consecutive stretches with a specified net adjustment, even when refunds or
withdrawals make some entries negative.

> 📖 **Go deeper:** [USACO prefix sums](https://usaco.guide/silver/prefix-sums) · [Hash-map idioms](05-hashing.md#core-idioms-with-templates)

---

## Difference arrays (range update)

### Batch range-add in O(1) each, materialise once

**The problem.** Five hotel nights start with no guests. Booking A adds 2 guests to nights 1–3, and
booking B adds 1 guest to nights 2–4. How many guests are there each night?

**The slow way.** For each booking, add to every night it covers. With `q` bookings of up to `n`
nights that is O(q·n).

**What is repeated?** For booking A we write "+2" on nights 1, 2 and 3, although only two things
happen: two people arrive on night 1 and leave before night 4. So record just the changes, `+2` at
night 1 and `−2` at night 4, and walk through the nights once at the end keeping a running count.

**In one line.** A **difference array** stores changes between neighbouring values,
the *inverse* of prefix sums. To add a value throughout `[left, right]`, touch just **two**
cells; recover the final array with one prefix-sum pass.

> 🌍 **Real-world analogy.** Signing people into a building. Instead of marking every
minute someone is present, you stamp `+1` at their entry time and `−1` at their
exit. A running total over the day reconstructs the headcount at any minute. Entry
and exit stamps are the two cell touches.

**🧠 Why it works.** Let `differences[index] = numbers[index] − numbers[index-1]` (with `differences[0] = numbers[0]`). Adding
`value` to the *whole suffix* starting at `left` is a single `differences[left] += value`. To limit the
add to `[left, right]`, cancel it just past the end: `differences[right+1] -= value`. The invariant:
**after all updates, the prefix sum of `differences` reconstructs the final array**,
because prefix-sum and difference are inverse operations.

Each range update is **O(1)**; you pay one **O(n)** pass at the end regardless of
how many updates.

```mermaid
flowchart LR
    Update["update left..right += value"] --> Start["differences at left += value"]
    Update --> Stop["differences at right+1 -= value"]
    Start --> Prefix["prefix-sum pass"]
    Stop --> Prefix
    Prefix --> Result["final array"]
```

**🤔 In plain English.**

| Action | Cells touched | Cost |
|--------|---------------|------|
| `+value` on range `[left, right]` | `differences[left] += value`, `differences[right+1] -= value` | O(1) |
| `q` such updates | `2q` touches | O(q) |
| recover final array | one prefix-sum sweep | O(n) |

**Numbered steps:**

1. Allocate `differences` with one sentinel cell beyond the output.
2. For update `[left,right] += value`, add `value` at `left`.
3. Subtract `value` at `right+1` to stop the effect after `right`.
4. Prefix-sum `differences` once to materialise the final values.

Example: starting from five zeroes, updates `[1,3] += 2` and `[2,4] += 1` produce
`differences = [0,2,1,0,-2,-1]`, then the running totals produce the expected array
`[0,2,3,3,1]`. Updating every covered cell directly is simpler for one small
range; a difference array wins when there are many offline updates. It is the
wrong tool when answers are needed between updates.

**Kotlin template.**

Each update is `[left,right,value]`, with `0 ≤ left ≤ right < size`. `Long` storage keeps overlapping
increments from wrapping: adding `Int.MAX_VALUE` twice at one cell must produce
`4,294,967,294`, not `-2`.

```kotlin
// Apply many range-add updates, then read the final array. O(q + n).
fun rangeAdd(size: Int, updates: List<IntArray>): LongArray {
    val differences = LongArray(size + 1)  // +1 keeps the right+1 sentinel in bounds
    for (update in updates) {
        val left = update[0]
        val right = update[1]
        val value = update[2]
        differences[left] += value
        differences[right + 1] -= value    // decision point: the cancel is at right+1
    }
    val result = LongArray(size)
    var runningTotal = 0L
    for (index in 0 until size) { runningTotal += differences[index]; result[index] = runningTotal }
    return result
}
```

**⏱️ Complexity.** `q` updates + build = **O(q + n)** time, **O(n)** space. The
naive "loop `left..right` per update" is O(q·n) — the diff array collapses the `n` factor.

**🎯 How to recognise it.** "Apply many range increments then report", "flight
bookings", "car pooling / capacity over intervals", "how many intervals cover each
point". LC 1109 (Corporate Flight Bookings), LC 1094 (Car Pooling), LC 370
(Range Addition) are the canonical trio.

**🐛 Bugs & edge cases.**
- Size the differences array `size + 1` so `differences[right+1]` is always in bounds when `right = size-1`.
- Inclusive vs exclusive `right`: if the problem's range is `[left, right)` the cancel goes at
  `differences[right]`, not `differences[right+1]`.
- 2D version exists (a 2D difference array with 4 corner touches) — the natural
  follow-up.

**🎤 How interviewers probe it.**
- *"Thousands of range updates, one final read — cost?"* → O(q + n) with a diff
  array vs O(q·n) naive.
- *"What if reads are interleaved with updates?"* → then a
  [Fenwick tree / segment tree](20-advanced-data-structures.md) with range-update.
- *"2D range increments?"* → 2D difference array. To add `value` to rows `top..bottom`, columns `left..right`,
  use a table with one extra row and column, and change four corners: `+value` at `(top, left)`, `−value` at `(top, right+1)`, `−value` at `(bottom+1, left)`, and
  `+value` at `(bottom+1, right+1)`. At the end, take running totals along every row and then down every column. For a
  1 over the top-left 2×2 of a 3×3 grid: `+1` at (0,0), `−1` at (0,2), `−1` at (2,0), `+1` at (2,2).

> 🏭 **Where this is actually used.** Offline booking and capacity reports record
start/end changes, then reconstruct occupancy per time slot or journey segment.

> 📖 **Go deeper:** [USACO prefix/difference arrays](https://usaco.guide/silver/prefix-sums) · [Fenwick trees](20-advanced-data-structures.md#-fenwick-tree-binary-indexed-tree)

---

## 2D matrices

### Row-major indexing & index ↔ (r, c)

**In one line.** A truly flat row-major grid uses one `IntArray(rowCount*colCount)`; Kotlin's
common `Array<IntArray>` representation instead uses separately allocated rows.
The same `(row,col)` ↔ flat-index arithmetic still describes the **logical** order.

> 🌍 **Real-world analogy.** Think of numbered cinema seats, with the same number
of seats in every row. To locate a seat in one long numbering scheme, count all
seats in the earlier rows, then move along its own row.

**🧠 Why it works.** In a flat **row-major** allocation, element `(row, col)` of a
`rowCount × colCount` matrix sits at physical offset `row * colCount + col` — skip `row` whole rows, then
move `col` positions. Inverting: `row = index / colCount`, `col = index % colCount`. With
`Array<IntArray>`, that number is a logical position rather than one physical
address because each row is a separate object.

Row-first iteration is still usually cache-friendlier because each `IntArray`
row is contiguous; a flat `IntArray(rowCount*colCount)` gives the strongest locality guarantee.
The mapping also lets you
**binary search a logically sorted matrix as if it were one sorted array** (see
[search 2D matrix](07-binary-search.md#search-in-a-2d-matrix)).

```mermaid
flowchart LR
    Cell["(row, col)"] -->|"row*colCount + col"| FlatIndex["flat index"]
    FlatIndex -->|"index / colCount, index % colCount"| Cell
```

**🤔 In plain English.**

| Conversion | Formula | Intuition |
|------------|---------|-----------|
| `(row, col)` → index | `row * colCount + col` | skip `row` full rows, then `col` |
| index → `row` | `index / colCount` | how many full rows fit |
| index → `col` | `index % colCount` | leftover into the row |

**Numbered steps:**

1. Keep the column count `colCount`.
2. Flatten `(row,col)` as `row*colCount+col`.
3. Recover a row with integer division by `colCount`.
4. Recover a column with remainder modulo `colCount`.

```kotlin
val rowCount = 3; val colCount = 4
fun toIndex(row: Int, col: Int) = row * colCount + col   // (row,col) -> flat
fun toRowCol(index: Int) = index / colCount to index % colCount // flat -> (row,col)
```

Example: in a `3×4` matrix, `(2,1)` maps to `2*4+1 = 9`; index `9` maps back to
`(9/4, 9%4) = (2,1)`. A real array-of-rows in Kotlin is not one single flat
allocation, but the formulas still describe logical row-major order. The common
pitfall is dividing/modding by the row count instead of the column count.

> 🏭 **Where this is actually used.** Flat image buffers use this mapping to locate
pixels from row and column coordinates.

> 📖 **Go deeper:** [Matrix search](07-binary-search.md#search-in-a-2d-matrix)

### Spiral traversal

**What and when.** Spiral traversal returns matrix elements layer by layer,
clockwise from the outer top-left corner. Use it when the requested order follows
the boundary of the remaining rectangle.

> 🌍 **Real-world analogy.** Peel a rectangular sheet of stamps by taking its top
strip, then its right, bottom and left strips. Each removed strip leaves a
smaller rectangle. If only one row or column remains, take it once, not twice.

**🧠 Why it works — the shrinking-boundary invariant.** Maintain four walls:
`top, bottom, left, right`. The invariant: before each round, **the unvisited cells are exactly the
rectangle `[top..bottom] × [left..right]`, edges included.** Walk the top row L→R then `top++`; right
column T→B then `right--`; bottom row R→L then `bottom--`; left column B→T then
`left++`.

After each edge the rectangle shrinks by one line, so the un-visited
region always stays a valid rectangle. The guards `top ≤ bottom` and
`left ≤ right` before the bottom/left passes stop you re-printing a single
remaining row or column.

**Numbered steps:**

1. Read the top edge left → right, then increment `top`.
2. Read the right edge top → bottom, then decrement `right`.
3. If rows remain, read the bottom edge right → left, then decrement `bottom`.
4. If columns remain, read the left edge bottom → top, then increment `left`.
5. Repeat while both boundary intervals are non-empty.

Kotlin's `downTo` walks downwards, including both endpoints.

```kotlin
// Spiral Matrix (LC 54)
fun spiralOrder(matrix: Array<IntArray>): List<Int> {
    if (matrix.isEmpty()) return emptyList()
    var top = 0; var bottom = matrix.size - 1
    var left = 0; var right = matrix[0].size - 1
    val result = ArrayList<Int>(matrix.size * matrix[0].size)
    while (top <= bottom && left <= right) {
        for (col in left..right) result.add(matrix[top][col]); top++
        for (row in top..bottom) result.add(matrix[row][right]); right--
        if (top <= bottom) { for (col in right downTo left) result.add(matrix[bottom][col]); bottom-- }
        if (left <= right) { for (row in bottom downTo top) result.add(matrix[row][left]); left++ }
    }
    return result
}
```

Example: `[[1,2,3],[4,5,6],[7,8,9]]` returns
`[1,2,3,6,9,8,7,4,5]`. After the first four edge passes, the bounds shrink from
`top=0,bottom=2,left=0,right=2` to `top=1,bottom=1,left=1,right=1`; only `5`
remains.

**⏱️ Complexity.** O(R·C) time and O(1) auxiliary state, excluding output.
An explicit “visited” grid is easier to simulate but wastes O(R·C) space. Missing
the bottom/left guards duplicates cells in a single remaining row or column.

> 🏭 **Where this is actually used.** Grid-based inspection and coverage planning
can use a spiral scan order; this simple version assumes a rectangular work area
without obstacles.

> 📖 **Go deeper:** [Spiral Matrix practice](https://leetcode.com/problems/spiral-matrix/)

### Rotate-in-place: transpose + reflect = 90°

**The slow way** is only wasteful in memory: copy every cell `(row, col)` into a second grid at its new
position. Look at where the top row of a 3×3 grid goes when you turn it clockwise: it becomes the
right-hand *column*. Rows turning into columns is what swapping `(row, col)` with `(col, row)` does.
That swap alone puts the top row in the *left* column, so a left–right flip finishes the job.

**In one line.** To rotate an `n × n` image 90° clockwise in place, **transpose**
it (mirror across the main diagonal), then **reverse each row**.

> 🌍 **Real-world analogy.** Arrange picture tiles on a square tray. Swap each tile
above the main diagonal with its reflected partner below, then reverse the tiles
within every row. The picture makes a clockwise quarter-turn without another tray.

**🧠 Why it works — the composition proof.** Track where cell `(row, col)` must land
under a 90°-clockwise rotation: it goes to `(col, n-1-row)`. Now compose the two cheap
ops. **Transpose** sends `(row, col) → (col, row)`. **Reverse each row** sends
`(row, col) → (row, n-1-col)`.

Apply reverse *after* transpose: start at `(row, col)`, transpose
to `(col, row)`, then row-reverse to `(col, n-1-row)`. That's **exactly** the rotation
target `(col, n-1-row)`.

Two O(n²) in-place passes need no scratch matrix. (For counter-clockwise:
transpose then reverse each *column*, or reverse rows *then* transpose.)

```mermaid
flowchart LR
    Original["(row, col)"] -->|transpose| Transposed["(col, row)"]
    Transposed -->|reverse row| Reflected["(col, n-1-row)"]
    Reflected --> Result["= 90° CW target ✓"]
```

**🤔 In plain English.**

| Op | Sends `(row,col)` to | Why we chain them |
|----|------------------|-------------------|
| transpose | `(col, row)` | flips across diagonal |
| reverse row | `(row, n-1-col)` | mirrors horizontally |
| both | `(col, n-1-row)` | = one 90° clockwise turn |

**Numbered steps:**

1. Swap `matrix[row][col]` with `matrix[col][row]` only for `col > row`.
2. Reverse every row.
3. Check one coordinate: original `(row,col)` must land at `(col,n-1-row)`.

```kotlin
// Rotate Image (LC 48): 90° clockwise, in place.
fun rotate(matrix: Array<IntArray>) {
    val size = matrix.size
    // 1) transpose: swap across the main diagonal (only upper triangle)
    for (row in 0 until size) for (col in row + 1 until size) {
        val savedCell = matrix[row][col]
        matrix[row][col] = matrix[col][row]; matrix[col][row] = savedCell
    }
    // 2) reverse each row
    for (row in 0 until size) matrix[row].reverse()
}
```

Example: `[[1,2],[3,4]]` transposes to `[[1,3],[2,4]]`, then row reversal gives
the expected clockwise rotation `[[3,1],[4,2]]`. Copying into a new matrix is a
good baseline and supports non-square input, but uses O(R·C) extra space.

> 🏭 **Where this is actually used.** Rotating a square image tile or texture by a
quarter-turn can use these two passes without allocating another pixel grid.

> 📖 **Go deeper:** [Rotate Image practice](https://leetcode.com/problems/rotate-image/)

### 2D prefix sums (inclusion–exclusion)

**What and when.** A 2D prefix table answers many immutable rectangle-sum queries
in O(1) after one O(R·C) build.

> 🌍 **Real-world analogy.** Arrange crates of apples in a rectangle and label each
top-left rectangle with its apple total. To count an inner rectangle, subtract
the totals above it and to its left. Add the overlapping corner back because
those two subtractions removed it twice.

**🧠 Why it works.** Define `prefix[row][col]` = sum of the rectangle from `(0,0)` to
`(row-1,col-1)`. Build it with **inclusion–exclusion**:
`prefix[row+1][col+1] = matrix[row][col] + prefix[row][col+1] + prefix[row+1][col] − prefix[row][col]` (add the two overlapping
rectangles, subtract the doubly-counted corner).

A query for rectangle
`(top,left)..(bottom,right)` is the same principle in reverse: take the big rectangle,
subtract the strip above and the strip to the left, and **add back** the top-left
corner you subtracted twice.

**Numbered steps:**

1. Pad `prefix` with a zero row and zero column.
2. Build each cell from `value + above + left - overlap`.
3. For a query, take the large bottom-right prefix.
4. Subtract the strip above and the strip left.
5. Add back the top-left overlap, which was subtracted twice.

```kotlin
// Range Sum Query 2D - Immutable (LC 304)
class NumMatrix(matrix: Array<IntArray>) {
    private val prefix = Array(matrix.size + 1) { LongArray(matrix[0].size + 1) }
    init {
        for (row in matrix.indices) for (col in matrix[0].indices)
            prefix[row+1][col+1] = matrix[row][col] + prefix[row][col+1] +
                prefix[row+1][col] - prefix[row][col]
    }
    fun sumRegion(top: Int, left: Int, bottom: Int, right: Int): Long =
        prefix[bottom+1][right+1] - prefix[top][right+1] - prefix[bottom+1][left] + prefix[top][left]
}
```

Example: for `[[1,2],[3,4]]`, the full query `(0,0)..(1,1)` returns `10`; the
right-column query `(0,1)..(1,1)` returns `6`. A direct rectangle scan uses O(1)
extra space but O(height·width) per query. A 2D Fenwick/segment tree is the
alternative when values change.

> ⚠️ **Watch out:** Do not swap inclusive/exclusive coordinates or forget the added-back overlap. The shown constructor accesses `matrix[0]`, so it assumes non-empty input.

- **⏱️ Complexity:** Spiral O(R·C)/O(1) extra. Rotate O(n²)/O(1). 2D prefix build O(R·C), query **O(1)**, space O(R·C).
- **🎯 How to recognise it:** "Rotate the image/matrix in place" → transpose+reflect. "Sum of arbitrary sub-rectangles, many queries" → 2D prefix. "Traverse in spiral / layer order" → shrinking boundaries. "Set entire row/col to zero" (LC 73) → use first row/col as markers for O(1) space.

**🐛 Bugs & edge cases.**
- Transpose only the **upper triangle** (`col` from `row+1`) — looping all cells
  double-swaps back to the original (a very common bug).
- Empty matrix / non-square for rotation (LC 48 guarantees square; general
  rotation needs a new matrix).
- 2D prefix: use the `(R+1)×(C+1)` padded form and `Long` to dodge off-by-one and
  overflow.
- Spiral: the two `if` guards are mandatory for single-row/single-column leftovers.

**🎤 How interviewers probe it.**
- *"Rotate without extra space — prove your steps equal a rotation."* → the
  `(row,col) → (col, n-1-row)` composition above.
- *"Counter-clockwise?"* → transpose + reverse **columns** (or reverse rows then
  transpose).
- *"Millions of sub-rectangle sum queries?"* → 2D prefix, O(1) each.
- *"Set matrix zeroes in O(1) space?"* → encode row/col flags in the first
  row/column.

> 🏭 **Where this is actually used.** Image-processing summed-area tables are 2D
prefix sums: they supply fast rectangle brightness totals for box filters and
rectangle-based image features.

> 📖 **Go deeper:** [Matrix search](07-binary-search.md#search-in-a-2d-matrix) · [Kotlin arrays](https://kotlinlang.org/docs/arrays.html)

---

## Kadane's algorithm

### Maximum-sum contiguous subarray, derived as DP

**The problem.** Daily gains and losses are `[-2, 1, -3, 4, -1, 2, 1, -5, 4]`. Find the largest total
over any run of consecutive days. The answer is 6, from `[4, -1, 2, 1]`.

**The slow way.** Try every start, extend it day by day, and remember the best total. That is the same
double loop as before, O(n²).

**What is repeated?** Look at all the runs that end on day 3, where the value is 4:

```text
[-2, 1, -3, 4] = 0      [1, -3, 4] = 2      [-3, 4] = 1      [4] = 4
```

Each is "some run ending on day 2" plus 4, except the last, which starts fresh. Since every one of them
gains the same 4, the best run ending on day 3 is either the best run ending on day 2 plus 4, or 4
alone. The other runs ending on day 2 can be forgotten: they were worse before the 4 and are worse
after it. The best run ending on day 2 totals −2, so carrying it along would only hurt, and we start
fresh.

So one number is enough to carry from day to day: the best total of a run that ends *here*.

**In one line.** **Kadane's algorithm** sweeps once, tracking the **best sum ending exactly
here**; the answer is the largest of those over all positions.

> 🌍 **Real-world analogy.** Walking a trail tracking your best "recent hot streak"
of net elevation gain. At each step you decide: *extend* the current streak, or —
if the streak has gone negative and is dragging you down — *abandon it and start
fresh from here*. The best streak you ever held is the answer.

**🧠 Why it works.** (This is a small case of *dynamic programming*, or **DP**: building each answer from
the answer to a smaller version of the same question. [Chapter 17](17-dynamic-programming.md) is about
it.) Let `best[index]` = the maximum sum
of a subarray **ending at index `index`** (it must include `numbers[index]`). Any such subarray
either is just `numbers[index]` alone, or extends *some* subarray ending at `index-1`. Adding the same value to each of
those does not change which is largest, so only the best one matters. So:

```text
best[index] = max(numbers[index], best[index-1] + numbers[index])
            = numbers[index] + max(0, best[index-1])
```

The invariant is that `best[index]` is *exactly* the best sum ending at `index` — proven by
induction: it's optimal at `index-1`, and a *best* subarray ending at `index` either starts at
`index` or is (best-ending-at-`index-1`) + `numbers[index]`, and we take the better. The global answer
is `max over index of best[index]`.

We only ever need `best[index-1]`, so we collapse the DP array into one rolling
variable → **O(1) space**.

```mermaid
flowchart LR
    Current["index=2, value=-3<br/>best=-2, answer=1"] --> Choose{"next value = 4<br/>extend gives 2<br/>restart gives 4"}
    Choose -->|restart wins| Restart["index=3<br/>best=4<br/>start new subarray"]
    Restart --> ExtendNegative["next -1<br/>extend: best=3<br/>answer remains 4"]
    ExtendNegative --> ExtendTwo["next 2<br/>extend: best=5<br/>answer=5"]
    ExtendTwo --> ExtendOne["next 1<br/>extend: best=6<br/>answer=6"]
```

**🤔 In plain English.**

| Symbol | Meaning |
|--------|---------|
| `best` | best subarray sum **ending at the current index** |
| `answer` | best over *all* indices so far (the final answer) |
| restart | previous `best < 0` → dragging us down → drop it, start at `numbers[index]` |

**Numbered steps:**

1. Seed `best` and `answer` with the first real element.
2. At each next element, choose between starting here and extending the previous
   best-ending-here subarray.
3. Update the global answer from the new `best`.
4. If indices are required, record the index whenever the restart choice wins.

**Kotlin template.**

```kotlin
// Maximum Subarray (LC 53)
fun maxSubArray(numbers: IntArray): Long {
    var best = numbers[0].toLong() // best sum ending here (includes current element)
    var answer = best             // best overall — seed with a REAL element, not 0
    for (index in 1 until numbers.size) {
        best = maxOf(numbers[index].toLong(), best + numbers[index])   // extend or restart
        answer = maxOf(answer, best)
    }
    return answer
}
```

The input must be non-empty. This reusable version returns `Long`: two
`Int.MAX_VALUE` elements sum to `4,294,967,294`. Convert the result to `Int` only
when the problem's bounds prove it fits.

**Dry run** on `[-2, 1, -3, 4, -1, 2, 1, -5, 4]`:

| index | numbers[index] | `best+numbers[index]` | `best = max(numbers[index], best+numbers[index])` | `answer` |
|---|------|-------------|-------------------------------|-------|
| 0 | -2 | — | -2 | -2 |
| 1 | 1 | -1 | **1** (restart) | 1 |
| 2 | -3 | -2 | -2 | 1 |
| 3 | 4 | 2 | **4** (restart) | 4 |
| 4 | -1 | 3 | 3 | 4 |
| 5 | 2 | 5 | 5 | **5** |
| 6 | 1 | 6 | 6 | **6** |
| 7 | -5 | 1 | 1 | 6 |
| 8 | 4 | 5 | 5 | 6 |

Answer **6** = subarray `[4, -1, 2, 1]`. ✓

> ⚠️ **Handling all-negative arrays:** This is the classic trap. If you seed `answer = 0` or allow `best = 0` to represent an empty subarray, `[-3, -1, -2]` can wrongly return `0`. Since the problem wants a **non-empty** subarray, **seed with `numbers[0]`** and let `maxOf(numbers[index].toLong(), …)` keep at least one element. Then `[-3,-1,-2]` correctly returns `-1`.

- **⏱️ Complexity:** Time **O(n)** (one pass). Space **O(1)** (two scalars). Beats the O(n²) "sum every subarray with a prefix" and the O(n³) triple loop.
- **🎯 How to recognise it:** "Maximum/largest sum **contiguous** subarray", "best stock profit as running gain", "maximum sum circular subarray" (LC 918, needs a twist). Contiguity + optimise-a-sum + can-restart → Kadane.

**🐛 Bugs & edge cases.**
- **All-negative** → seed with `numbers[0]`, not `0` (empty-subarray bug).
- Single element → returns `numbers[0]`.
- To **return the indices**, track where `best` restarted (`start = index` when you
  restart) and update `bestStart/bestEnd` when `answer` improves.
- **Overflow** if the running sum uses `Int` near its limits — the template uses
  `Long` for both sums and the result.
- **Max product** subarray (LC 152) is *not* Kadane-identical: negatives flip
  sign, so track **both** running max and running min.

**🎤 How interviewers probe it.**
- *"What if all numbers are negative?"* → return the least-negative single element;
  seed with `numbers[0]` (extremely common check — Amazon/Microsoft).
- *"Return the subarray, not just the sum."* → track restart index.
- *"Circular array?"* → a wrapping subarray keeps everything except one middle
  interval, so compare `normalKadane` with `total − minSubarray`. If all values
  are negative, use the normal answer: removing everything would leave an empty
  subarray, which is not allowed.
- *"Maximum **product**?"* → carry running min too (negatives).

> 🏭 **Where this is actually used.** To find the monitoring interval with the
largest accumulated excess over a baseline, subtract that baseline from each
sample and run this maximum-subarray scan.

> 📖 **Go deeper:** [Maximum subarray](https://en.wikipedia.org/wiki/Maximum_subarray_problem) · [Kadane as DP](17-dynamic-programming.md#maximum-subarray--kadane-lc-53)

---

## String-specific techniques

### Frequency arrays of size 26, anagrams & palindromes

**The problem.** Decide whether `"listen"` and `"silent"` are **anagrams**, that is, whether they use the
same letters the same number of times.

**The slow way.** For each letter of the first word, search the second for an unused copy and cross it
out. For words of length `n` that is O(n²). The searching is repeated because we ask *where* a letter
is, when all that matters is *how many* there are. Count each word's letters instead and compare the
counts.

**In one line.** When the text contains only `a`–`z`, a **26-slot `IntArray`** indexed by
`character - 'a'` counts letters with no searching at all.

> 🌍 **Real-world analogy.** Sort letter tiles into labelled bowls, one per letter.
Two handfuls can spell the same words when their bowl counts match, regardless
of the order you picked up the tiles. A palindrome instead resembles a patterned
strip folded in half: the paired marks must line up.

**🧠 Why it works.** A count of characters is order-independent, so two strings are
**anagrams exactly when their frequency vectors are equal**. Mapping `'a'..'z'` to `0..25`
via `character - 'a'` (a `Char` minus a `Char` yields an `Int` in Kotlin) gives a dense,
index that is different for every letter.

For **palindromes**, symmetry means `text[i] == text[n-1-i]` for all `i`; two pointers from
the ends inward verify it in one pass.

These are two related but different scans:

1. **Anagram:** reject unequal lengths; increment counts for `text`; decrement for
   `candidate`; any negative count means `candidate` has an unmatched character.
2. **Palindrome:** place pointers at both ends; skip ignored characters; compare
   the normalised pair; move inward.

```kotlin
// Valid Anagram (LC 242): equal frequency vectors.
fun isAnagram(text: String, candidate: String): Boolean {
    if (text.length != candidate.length) return false
    val count = IntArray(26)
    for (character in text) count[character - 'a']++
    for (character in candidate) if (--count[character - 'a'] < 0) return false
    return true
}

// Valid Palindrome (LC 125): two pointers, skip non-alphanumerics.
fun isPalindrome(text: String): Boolean {
    var left = 0; var right = text.length - 1
    while (left < right) {
        while (left < right && !text[left].isLetterOrDigit()) left++
        while (left < right && !text[right].isLetterOrDigit()) right--
        if (text[left].lowercaseChar() != text[right].lowercaseChar()) return false
        left++; right--
    }
    return true
}
```

Examples: `"listen"` and `"silent"` are anagrams, so the expected result is
`true`; `"A man, a plan, a canal: Panama"` is a normalised palindrome, also
`true`.

Sorting characters is a simpler anagram alternative at O(n log n); a `HashMap`
supports larger alphabets at O(u) space for `u` distinct symbols. The 26-slot
method is wrong unless the input guarantee really is lowercase English letters.

> ⚠️ For **Unicode** or full ASCII, 26 slots is wrong — use `IntArray(128)` for
> ASCII. Kotlin `Char` is one UTF-16 code unit, not always one Unicode character;
> for arbitrary code points, iterate `text.codePoints()` and count the resulting
> `Int` values in a `HashMap<Int, Int>`. State your alphabet assumption out loud.

> 🏭 **Where this is actually used.** Word-game dictionaries use letter-count
signatures to group anagrams; mirrored-character scans validate palindromic
candidate words or phrases.

> 📖 **Go deeper:** [Grouping by a key](05-hashing.md#grouping-by-a-canonical-key)

### Expand-around-centre for palindromic substrings

**What and when.** Use centre expansion to find or count contiguous palindromic
substrings when O(n²) time is acceptable.

> 🌍 **Real-world analogy.** Lay a string of coloured beads on a table and put a
finger at a bead or between two beads. Move equally far left and right, checking
colours in pairs until they differ. Trying every middle finds the longest
symmetric stretch.

**🧠 Why it works:**
- **The `2n - 1` centres:** Every palindrome has a centre — either a character (odd length) or a gap between two characters (even length). There are `n` characters and `n-1` internal gaps, giving `2n-1` centres.
- **Bounding the expansion:** Expand while mirror characters match. Each successful comparison grows the known palindrome, then moves `left` and `right` just outside it. When expansion stops, the matched interval is `text[left+1..right-1]`; its length is `(right-1)-(left+1)+1 = right-left-1`. Each expansion takes O(n), so trying every centre takes **O(n²)**.
- **Interview scope:** This is the standard interview approach for *Longest Palindromic Substring*. **Manacher's algorithm**, the O(n) method that reuses mirrored palindrome lengths inside an already known palindrome, exists but is rarely required.

**Numbered steps:**

1. Treat every character as an odd-length centre.
2. Treat every gap after a character as an even-length centre.
3. Expand while both indices are valid and characters match.
4. After expansion fails, convert the exclusive `(left,right)` bounds to length
   `right-left-1`.
5. Keep the longest interval seen.

```kotlin
// Longest Palindromic Substring (LC 5)
fun longestPalindrome(text: String): String {
    if (text.length < 2) return text
    var start = 0; var maxLength = 1
    fun expand(leftStart: Int, rightStart: Int) {
        var left = leftStart; var right = rightStart
        while (left >= 0 && right < text.length && text[left] == text[right]) { left--; right++ }
        val palindromeLength = right - left - 1     // window is (left, right) exclusive after loop
        if (palindromeLength > maxLength) { maxLength = palindromeLength; start = left + 1 }
    }
    for (centre in text.indices) { expand(centre, centre); expand(centre, centre + 1) }  // odd & even centres
    return text.substring(start, start + maxLength)
}
```

Example: for `"babad"`, expanding around the first `a` finds `"bab"`; expanding
around the second `b` finds `"aba"`. Either length-3 result is valid. Dynamic
programming also takes O(n²) time but O(n²) space; Manacher's algorithm is O(n)
but much harder to implement correctly. The usual bugs are checking only odd
centres or returning `text[left..right]` after the loop has already moved one step too far.

> 🏭 **Where this is actually used.** Palindrome-search tools can enumerate
symmetric spans inside short texts with centre expansion, rather than only
checking whether a whole string is palindromic.

> 📖 **Go deeper:** [Palindrome approaches](17-dynamic-programming.md#family-5--palindrome-dp)

### Encode/decode (length-prefixing) and why substring is O(n)

**What and when.** Length-prefixing converts a list of arbitrary strings into one
unambiguous string and back, even when the data contains punctuation or empty
strings.

> 🌍 **Real-world analogy.** A stack of reports starts each report with a cover
sheet stating its page count. After reading the count, take exactly that many
following pages, even if an internal page looks like another cover. The count,
not a page's contents, identifies the next boundary.

**🧠 Why length-prefixing works.** To serialise a list of arbitrary strings into
one string (LC 271), you can't simply join with a delimiter, because any delimiter could appear in the
data. (Marking, or *escaping*, each delimiter inside the data also works; stating the length is simpler to get right.) Instead prefix each string with its **length and a separator**:
`"5#hello5#world"`. Decoding reads a number up to `#`, then takes exactly that many
characters — **unambiguous regardless of content**.

Many real network protocols frame their messages this way.

**Numbered steps:**

1. Encode each item as `length + '#' + data`.
2. During decode, scan digits until `#`.
3. Parse the length.
4. Read exactly that many following characters.
5. Continue from the first character after the payload.

```kotlin
// Encode and Decode Strings (LC 271)
fun encode(strings: List<String>): String {
    val builder = StringBuilder()
    for (text in strings) builder.append(text.length).append('#').append(text)
    return builder.toString()
}
fun decode(text: String): List<String> {
    val result = ArrayList<String>(); var offset = 0
    while (offset < text.length) {
        var separator = offset
        while (text[separator] != '#') separator++ // read the length digits
        val payloadLength = text.substring(offset, separator).toInt()
        result.add(text.substring(separator + 1, separator + 1 + payloadLength))
        offset = separator + 1 + payloadLength
    }
    return result
}
```

Example: `["a#b", ""]` encodes as `"3#a#b0#"` and decodes back to the same two
strings. Joining with `#` and splitting is simpler but fails because `#` may be
data and trailing empty strings are easy to lose. The shown decoder assumes
well-formed input; production code should validate the separator, numeric length,
and remaining payload instead of reading past the end.

Recall from [Kotlin specifics](#kotlin-arrays-and-strings) that `substring` is
**O(n)** (copies), so decoding is O(total length) overall — fine here, but be wary
of `substring` inside tight nested loops.

- **⏱️ Complexity:** Anagram O(n)/O(1) (26 slots). Palindrome check O(n)/O(1). Longest palindromic substring O(n²)/O(1). Encode/decode O(total length).
- **🎯 How to recognise it:** "lowercase letters" + "count/compare characters" → size-26 array. "Palindrome" → two pointers or expand-around-centre. "Serialise / deserialise" → length-prefix framing. "Group anagrams" → sorted-key or 26-count key (see [hashing](05-hashing.md#grouping-by-a-canonical-key)).

**🐛 Bugs & edge cases.**
- Alphabet assumption: 26 (lowercase) vs 128 (ASCII) vs full Unicode.
- Palindrome with mixed case / non-alphanumeric — normalise first (LC 125).
- Kotlin `Char` arithmetic: `character - 'a'` is `Int`; `'a' + offset` is `Char`. Don't mix.
- Empty string and single character are palindromes.
- Even vs odd centres — you must try both.

**🎤 How interviewers probe it.**
- *"Anagram with full Unicode?"* → `HashMap<Int, Int>` on code points, not 26.
- *"Longest palindromic substring faster than O(n²)?"* → Manacher's O(n) (name it;
  rarely required to code).
- *"Why not split on a comma to decode?"* → data may contain commas; with a length
  in front, nothing in the data can be mistaken for a boundary. You must still check that the stated length fits.
- *"Group anagrams — sorted key vs count key?"* → sorted key O(k log k) per word,
  count key O(k); trade simplicity vs speed.

> 🏭 **Where this is actually used.** Length-prefixed records frame messages in
network protocols and binary files. Wire formats commonly count encoded bytes;
this Kotlin example counts UTF-16 code units.

> 📖 **Go deeper:** [Kotlin strings](https://kotlinlang.org/docs/strings.html) · [Grouping by a key](05-hashing.md#grouping-by-a-canonical-key)

---

## Cyclic sort and the index-as-hash trick

### Numbers in `1..n` belong at index `value − 1`

**The problem.** An array of length 8 should contain each number from 1 to 8, but some are missing and
others repeated: `[4,3,2,7,8,2,3,1]`. Which are missing?

**The slow way.** For each number from 1 to 8, scan the whole array for it: O(n²). A separate checklist
of "seen" flags makes it O(n), but uses O(n) extra memory. Now notice that the array already has
exactly one slot per possible number. If the value `k` sat at index `k − 1`, a wrong value in a slot
would tell you immediately what is missing. The array can be its own checklist.

**In one line.** **Cyclic sort** swaps each value into its designated "home" index.
For an array containing `1..n` in some order (a permutation, or near-permutation),
placing values takes O(n); slots left wrong reveal missing/duplicate numbers.

> 🌍 **Real-world analogy.** A coat-check where ticket `k` must hang on hook `k`.
Walk the rack; whenever a coat is on the wrong hook, carry it to its correct hook
and grab whatever was already there. Repeat until the coat in hand belongs where
you're standing. Every coat gets placed with at most one net move.

**🧠 Why it works.** Any `numbers[index] ∈ 1..n` has a unique **home index `numbers[index] - 1`**. Sweep
`index` from left; while its computed `home = numbers[index] - 1` is not already occupied by the same value
(`numbers[index] != numbers[home]`), swap it home. The invariant: **each successful swap places at least one element at its
final correct index**, and an element never leaves a correct index once placed, so
total swaps ≤ n → **O(n)** despite the inner `while`.

When values are all in `1..n`, any index `index` with `numbers[index] != index + 1` reveals a missing
value (`index+1`) and a duplicate (`numbers[index]`). This is the amortised argument again:
bounded total work across a nested loop.

```mermaid
flowchart LR
    Read["at index: home = numbers at index - 1"] --> Home{"numbers at home == numbers at index?"}
    Home -->|yes: home occupied correctly| Advance["index++"]
    Home -->|no| Swap["swap numbers at index, numbers at home"]
    Swap --> Read
```

**Numbered cyclic-sort steps:**

1. At index `index`, compute `home = numbers[index] - 1`.
2. If `numbers[index]` is in range and `numbers[home]` holds a different value, swap it home.
3. Recheck the same `index`, because a new value arrived there.
4. Otherwise advance `index`.
5. Scan for positions where `numbers[index] != index+1`.

**Kotlin template.**

```kotlin
// Cyclic sort a near-permutation of 1..n in place.
fun cyclicSort(numbers: IntArray) {
    var index = 0
    while (index < numbers.size) {
        val home = numbers[index] - 1                // where numbers[index] belongs
        if (numbers[index] in 1..numbers.size && numbers[index] != numbers[home]) {
            val savedValue = numbers[index]
            numbers[index] = numbers[home]; numbers[home] = savedValue // swap it home
        } else index++                              // already placed (or out of range)
    }
}

// Find All Numbers Disappeared in an Array (LC 448) via cyclic sort:
fun findDisappeared(numbers: IntArray): List<Int> {
    cyclicSort(numbers)
    val result = ArrayList<Int>()
    for (index in numbers.indices) if (numbers[index] != index + 1) result.add(index + 1)
    return result
}
```

Example: `[3,1,2]` changes `[3,1,2] → [2,1,3] → [1,2,3]`; the expected sorted
result is `[1,2,3]`. A hash set is simpler and non-destructive but uses O(n)
space. Cyclic sort requires a tight value-to-index range and permission to mutate.

> 🏭 **Where this is actually used.** A mutable batch of IDs from a compact range
can be checked for missing or repeated IDs in place before storage.

> 📖 **Go deeper:** [First Missing Positive practice](https://leetcode.com/problems/first-missing-positive/)

### The negation ("index as hash") trick

**Index-as-hash** uses an array slot as a record for the value mapped to it,
instead of allocating a separate hash table. For "which numbers appear" in `1..n`,
**use the sign of `numbers[|value|-1]` as a visited-bit.**

> 🌍 **Real-world analogy.** Lay cards in numbered slots and, for each printed
number `k` you encounter, turn the card in slot `k` face down. Its orientation
records that `k` was seen, while its printed number remains recoverable.
Slots still face up at the end identify numbers never encountered.

Reading value `value`, negate the element at index `|value|-1`; if it's *already*
negative, `value` is a duplicate. At the end, positive slots mark missing numbers.
This encodes a boolean "seen" set **inside the array itself** — O(1) extra space,
no separate hashset.

**Numbered sign-marking steps:**

1. Read `abs(value)` because earlier visits may already have negated the cell.
2. Map value `value` to index `value-1`.
3. Negate that cell if it is positive.
4. After the scan, every positive index `index` represents missing value `index+1`.

```kotlin
// Find All Numbers Disappeared (LC 448) via sign-marking, O(1) space.
fun findDisappearedNumbers(numbers: IntArray): List<Int> {
    for (value in numbers) {
        val home = Math.abs(value) - 1
        if (numbers[home] > 0) numbers[home] = -numbers[home]   // mark 'seen'
    }
    val result = ArrayList<Int>()
    for (index in numbers.indices) if (numbers[index] > 0) result.add(index + 1) // never marked = missing
    return result
}
```

Example: on `[4,3,2,7,8,2,3,1]`, reading 4 negates index 3, reading 3 negates index 2, reading 2 negates index 1,
and so on. The second 2 and the second 3 find their cells already negative and change nothing. The array ends as
`[-4,-3,-2,-7,8,2,-3,-1]`. Indices 4 and 5 are still positive, so nobody asked for them: 5 and 6 are missing. Sign marking does less rearrangement than cyclic
sort, but it destroys signs and cannot represent “seen” by negating zero.

**🤔 In plain English.**

| Technique | Encodes "seen" as | Restores array? | Extra space |
|-----------|-------------------|-----------------|-------------|
| Cyclic sort | element sitting at its home index | **No**—values are rearranged and original order is lost | O(1) |
| Sign marking | negative value at that index | Only after a separate O(n) `abs` cleanup; shown code does not restore | O(1) |

**⏱️ Complexity.** Both **O(n)** time, **O(1)** auxiliary space, excluding the
returned list. Append missing values directly to that list: `filter().map()`
would allocate another list of indices. The naive hashset approach needs O(n)
auxiliary space — these tricks remove that separate membership structure.

**🎯 How to recognise it.** The tell is **"array of `n` integers in range `[1, n]`"**
(or `[0, n-1]`) + "find the missing / duplicate / all disappeared" + "**O(1) extra
space**". LC 41 (First Missing Positive), 268 (Missing Number), 287 (Find the
Duplicate), 442, 448 are the family.

**🐛 Bugs & edge cases.**
- Sign trick fails if `0` is a valid value (can't negate 0) — shift or use cyclic
  sort. Also fails if it must be **non-destructive** (you mutate the input).
- Out-of-range values (First Missing Positive, LC 41) — clamp/ignore values outside
  `1..n` before placing.
- **Find the Duplicate (LC 287)** with the "don't modify the array **and** O(1)
  space" constraint can't use sign-marking — it becomes **Floyd's cycle detection**:
  slow and fast pointers follow `index → numbers[index]` until they meet in a cycle.
  This treats values as links in a functional graph (one successor per position; see
  [linked lists](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts)).
- `Math.abs(Int.MIN_VALUE)` overflows — irrelevant here (values are `1..n`) but
  worth knowing.

**🎤 How interviewers probe it.**
- *"O(1) space and don't modify the array?"* → rules out sign-marking → Floyd's
  cycle detection for the single-duplicate case (LC 287 sets exactly these rules).
- *"Range is `0..n-1` not `1..n`?"* → home index becomes `numbers[index]` (no `-1`).
- *"Multiple duplicates?"* → sign trick reports each on its second visit.
- *"First **positive** missing when values are arbitrary?"* → LC 41; place only
  `1..n`, ignore the rest.

> 🏭 **Where this is actually used.** Memory-constrained import validators can mark
which expected integer IDs occurred without a separate membership set, provided
the input may be modified or later restored.

> 📖 **Go deeper:** [Cycle-entry proof](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts) · [In-place algorithms](https://en.wikipedia.org/wiki/In-place_algorithm)

---

## Two more array ideas

*Second reading.* Neither of these fits the families above, and both are hard to invent under time
pressure, so it helps to have worked through them once.

### Majority vote

**The problem.** One value fills more than half of an array. Find it using O(1) extra memory. For
`[2,2,1,1,1,2,2]` the answer is 2, which appears 4 times out of 7.

Counting each value takes O(n) memory for the counts. To do without them, imagine pairing off two
*different* values and removing both. Each pair removes at most one copy of the majority value and at least
one copy of something else. Since the majority had more copies than all the others together, the others
run out first. Whatever survives must be the majority.

You do not need to remove anything. Keep a `candidate` and a `lead`, the number of its copies not yet
paired off. An equal value raises the lead; a different one lowers it; when the lead is zero, the next
value becomes the candidate.

```kotlin
fun majorityValue(numbers: IntArray): Int {
    var candidate = 0
    var lead = 0
    for (value in numbers) {
        if (lead == 0) candidate = value
        if (value == candidate) lead++ else lead--
    }
    return candidate
}
```

| value | 2 | 2 | 1 | 1 | 1 | 2 | 2 |
|---|---:|---:|---:|---:|---:|---:|---:|
| `candidate` | 2 | 2 | 2 | 2 | 1 | 1 | 2 |
| `lead` after | 1 | 2 | 1 | 0 | 1 | 0 | 1 |

O(n) time, O(1) memory. The guarantee matters: on `[1,2,3]` the method returns 3, which is no
majority. If a majority is not promised, make a second pass and count the candidate.

### Next permutation

**The problem.** Rearrange the digits `1 3 5 4 2` into the next larger number that uses the same digits.

Listing all arrangements in order costs `n!`. Instead ask what the smallest possible increase looks
like. We want to leave as much of the front untouched as possible. The tail `5 4 2` is already in
descending order, so it is the largest arrangement of those digits, and no change inside it alone can
increase the number. The first digit that can grow is the one just before that tail: `3`.

1. Scan from the right for the first value smaller than its right neighbour: the `3` at index 1.
2. Replace it with the smallest larger value in the tail: `4`. Swap them: `1 4 5 3 2`.
3. The tail `5 3 2` is still descending. Reverse it to make it as small as possible: `1 4 2 3 5`.

```kotlin
fun nextPermutation(digits: IntArray) {
    if (digits.size < 2) return
    var pivot = digits.size - 2
    while (pivot >= 0 && digits[pivot] >= digits[pivot + 1]) pivot--
    if (pivot >= 0) {
        var larger = digits.size - 1
        while (digits[larger] <= digits[pivot]) larger--
        val saved = digits[pivot]; digits[pivot] = digits[larger]; digits[larger] = saved
    }
    digits.reverse(pivot + 1, digits.size)
}
```

If every digit is already descending there is no larger arrangement; `pivot` ends at −1 and the whole
array is reversed to the smallest one, which is what most versions of the problem ask for. O(n) time,
O(1) memory. The scan in step 2 can take the first larger value from the right because the tail never
increases from left to right, so that value is the smallest one that is larger. With repeated digits it also picks the
rightmost copy, which keeps the tail in order after the swap.

---

## Question decoding

You now have the techniques. The remaining skill is noticing which one a question wants.
Decode before picking a pattern:

| Decode field | What to record |
|---|---|
| **Given inputs** | Array/string type, sizes, order, alphabet/value range, mutable? |
| **Expected answer** | Value/index/count/transformed data, ties, tiny input → output |
| **Constraints / guarantees** | Empty? negatives? duplicates? sorted? guaranteed answer? |
| **Clues** | *contiguous* (no gaps), *in place* (reuse input storage), *many ranges*, *1..n*, *preserve order* |
| **Target complexity** | Bound from `n`, query count, memory limit |
| **First safe move** | Trace a tiny case; try a scan or nested loops |

**Subarray ≠ subsequence:** a subarray has no gaps; a subsequence may skip elements
but keeps their order. **Indices** may forbid sorting; **negatives** may rule out a
variable sliding window. Decode these facts before choosing a template.

---

## 📋 Problem set — Arrays & Strings

⭐ = do these first. Six problems are worked in full; short drill cards follow. Before reading a
solution, spend about half an hour on the problem yourself and write down at least the slow version.

### 🧩 Worked: 1. Two Sum ⭐

🔗 **[LeetCode 1 · Two Sum](https://leetcode.com/problems/two-sum/)** — *Easy* — the single most common warm-up in existence; sets up hashing.

**The question.** Given `numbers` and a `target`, return the positions of the two numbers that add up to
the target. There is exactly one answer, and you cannot use the same position twice. For
`[2,7,11,15]` and target 9 the answer is `[0,1]`. Think of finding two items that exactly use up a gift
card.

**The slow way.** For each number, look through the rest for its partner.

```kotlin
fun twoSumSlow(numbers: IntArray, target: Int): IntArray {
    for (first in numbers.indices)
        for (second in first + 1 until numbers.size)
            if (numbers[first].toLong() + numbers[second] == target.toLong()) return intArrayOf(first, second)
    return intArrayOf()
}
```

That is up to `n(n − 1)/2` checks, O(n²).

**What is repeated?** Once you stand on a number, you know exactly which partner you need: for 7 it is
`9 − 7 = 2`. The inner loop scans the array to find out whether that one value is there, and it scans the
same values again for the next number. So keep a record of what you have passed. We need positions, not
just presence, so the record maps *value → position*. A `HashMap` keeps such pairs, a *key* and the value stored for it,
and finds a key in O(1) on average. How it manages that is the subject of chapter 05.

**The better idea.** Walk once. At each number ask the map for the partner; if it is not there, add the
current number and move on. Whichever of the two answer numbers comes second will find the first one
waiting in the map.

What about sorting first and closing in from both ends, as in
[chapter 00](00-how-to-use-this-guide.md#a-concrete-learning-loop-walkthrough)? That finds the *values*
with less memory, but sorting moves the numbers, and here we must return the original positions.

| Approach | Time | Extra memory |
|---|---:|---:|
| Test every pair | O(n²) | O(1) |
| Sort + two pointers, keeping original positions | O(n log n) | O(n) |
| One pass with a map | O(n) average | O(n) |

**Algorithm steps.**

1. Scan indices from left to right.
2. Compute `need = target.toLong() - numbers[index]` without `Int` wraparound.
3. Return if `need` is already mapped to an earlier index.
4. Otherwise map the current value to `index`.

```kotlin
fun twoSum(numbers: IntArray, target: Int): IntArray {
    val seen = HashMap<Long, Int>()              // value -> index
    for (index in numbers.indices) {
        val need = target.toLong() - numbers[index]
        seen[need]?.let { return intArrayOf(it, index) }
        seen[numbers[index].toLong()] = index    // record AFTER checking (no reuse)
    }
    return intArrayOf()                            // unreachable per constraints
}
```

**Code walkthrough.** At index `index`, `need` is the only value that can complete the
pair. Looking it up **before** inserting `numbers[index]` prevents reusing the same
position. `seen` contains exactly the earlier values and their indices; once a
match appears, both indices are known and the function can return immediately.

The subtraction and map keys use `Long`. Otherwise, two `Int.MIN_VALUE` entries
could falsely appear to sum to zero after wraparound, hiding a later valid pair.

Kotlin's `?.let { ... }` runs the block only for a non-null lookup result;
inside it, `it` is the earlier index.

**Dry run** on `numbers = [2, 7, 11, 15]`, `target = 9`:

| index / numbers[index] | need = 9−numbers[index] | seen has need? | action |
|---|------------------|----------------|--------|
| 0 / 2 | 7 | no | put {2→0} |
| 1 / 7 | 2 | **yes → 0** | return `[0, 1]` ✓ |

**Complexity.** O(n) time, O(n) space. **Why it works:** the invariant is "`seen`
holds every earlier element"; checking the complement before inserting guarantees
we never pair an element with itself.

**Variants.**
- Sorted input (LC 167) → [two pointers](06-two-pointers-and-sliding-window.md#opposite-direction-two-pointers)
  use O(1) space: move the left pointer when the sum is too small, right when too large.
- Return values, not indices → sorting no longer loses required index information.
- Count pairs → store frequencies, so each earlier complement contributes one pair.
- 3Sum/4Sum → fix one/two values, then solve two-sum for the remaining target;
  skip repeated values when distinct value combinations are required.

---

### 🧩 Worked: 2. Best Time to Buy and Sell Stock ⭐

🔗 **[LeetCode 121 · Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/)** — *Easy* — teaches the "track the best-so-far while sweeping" pattern behind Kadane.

**The question.** You have a list of daily prices. Buy on one day and sell on a later day for the largest
profit, or return 0 if no profit is possible. `[7,1,5,3,6,4]` gives 5 (buy at 1, sell at 6);
`[7,6,4,3,1]` gives 0.

**The slow way.** Try every buying day with every later selling day: O(n²).

```kotlin
fun maxProfitSlow(prices: IntArray): Long {
    var best = 0L
    for (buy in prices.indices)
        for (sell in buy + 1 until prices.size)
            best = maxOf(best, prices[sell].toLong() - prices[buy])
    return best
}
```

**What is repeated?** Turn it round and fix the *selling* day. If you sell at 6 on day 4, which day should
you have bought on? The cheapest one before it. The slow version compares all four earlier days to find
that out, and for day 5 it compares the same four again plus one more. The cheapest price so far is a
single number that you can update as you walk.

**Why not just take the minimum and maximum of the whole list?** Because the minimum may come after the
maximum. In `[7,6,4,3,1]` that would "earn" 6 by selling before buying. Sorting has the same problem: it
destroys the order of the days.

**Algorithm steps.**

1. Start with no known cheap buy (`minSoFar = Int.MAX_VALUE`) and profit `0`.
2. For each day, update the cheapest price seen so far.
3. Treat today as the sell day and compare its profit with `best`.
4. Return `best`; it remains `0` when no profitable trade exists.

```kotlin
fun maxProfit(prices: IntArray): Long {
    var minSoFar = Int.MAX_VALUE
    var best = 0L
    for (price in prices) {
        minSoFar = minOf(minSoFar, price)      // cheapest buy up to today
        best = maxOf(best, price.toLong() - minSoFar)   // best if we sell today
    }
    return best
}
```

**Code walkthrough.** `minSoFar` summarises every legal buy day up to the current
position; no earlier price other than the minimum can produce a better sale
today. `best` is updated only after that summary is current, so it always means
the best completed transaction in the scanned prefix. Starting `best` at `0`
implements the “do not trade if every profit is negative” rule.

The result uses `Long`, and subtraction widens before it happens, so the reusable
function also handles differences spanning the full signed `Int` range.

**Dry run** on `[7, 1, 5, 3, 6, 4]`:

| price | minSoFar | price − minSoFar | best |
|---|----------|---------|------|
| 7 | 7 | 0 | 0 |
| 1 | 1 | 0 | 0 |
| 5 | 1 | 4 | 4 |
| 3 | 1 | 2 | 4 |
| 6 | 1 | 5 | **5** |
| 4 | 1 | 3 | 5 |

Answer **5** (buy @1, sell @6). ✓

The minimum is updated before today's sale is tried, so the code also considers buying and selling on the same
day. That earns 0, which is the same as not trading, so it does no harm here.

**Complexity.** O(n)/O(1). **Why:** invariant — `minSoFar` is the cheapest buy in
`prices[0..i]`, so `price − minSoFar` is the best sale ending today; the max over days
is optimal.

**Variants.**
- Unlimited transactions (LC 122) → add positive day-to-day gains; consecutive
  gains sum to the same profit as buying at the start and selling at the end.
- At most k transactions (LC 188) → DP must also track the transaction budget,
  because taking a small profit may consume a trade needed for a larger one.
- With cooldown (LC 309) → after selling, wait one day before buying again;
  separate holding, just-sold, and resting states enforce that restriction.

---

### 🧩 Worked: 3. Product of Array Except Self ⭐

🔗 **[LeetCode 238 · Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/)** — *Medium* — the canonical "prefix *and* suffix" problem; and "no division".

**The question.** For each position, return the product of all the *other* numbers, without using
division. `[1,2,3,4]` gives `[24,12,8,6]`, and `[1,2,0,4]` gives `[0,0,8,0]`.

**The slow way.** For each position, multiply everything else: `n` products of `n − 1` numbers, O(n²).

**What is repeated?** Write out the four products and leave a gap where the missing number was:

```text
position 0:   [ ] · 2 · 3 · 4
position 1:    1 · [ ] · 3 · 4
position 2:    1 · 2 · [ ] · 4
position 3:    1 · 2 · 3 · [ ]
```

`3 · 4` is computed for position 0 and again for position 1. `1 · 2` is computed for positions 2 and 3.
Every product is a piece on the left of the gap times a piece on the right. The left pieces are 1, 1,
1·2, 1·2·3: each is the previous one times one more number. So one pass from the left produces all the
left pieces, and one pass from the right produces all the right pieces.

(Dividing the total product by each number would also be O(n), but it is forbidden here, and it fails
when a number is zero.)

**Saving memory.** Two extra arrays would do. We can manage with none: write the left pieces straight into
the output, then sweep from the right with a single running product.

**Algorithm steps.**

1. Fill `result[index]` with the product strictly left of `index`.
2. Set `rightProduct = 1`, the empty product to the right of the last element.
3. Sweep right → left, multiply `result[index]` by `rightProduct`.
4. Include `numbers[index]` in `rightProduct` before moving to `index-1`.

```kotlin
fun productExceptSelf(numbers: IntArray): IntArray {
    val size = numbers.size
    if (size == 0) return IntArray(0)
    val result = IntArray(size)
    result[0] = 1
    for (index in 1 until size) result[index] = result[index - 1] * numbers[index - 1] // left product
    var rightProduct = 1
    for (index in size - 1 downTo 0) {                      // fold in right product
        result[index] = result[index] * rightProduct
        rightProduct *= numbers[index]
    }
    return result
}
```

**Code walkthrough.** After the first pass, `result[index]` contains only the product to
the **left** of `index`; `result[0] = 1` represents an empty product. During the reverse
pass, `rightProduct` is the product strictly to the right of `index`. Multiplying the two
completes `result[index]`, then `rightProduct *= numbers[index]` prepares the state for `index-1`.

**Dry run** on `[1, 2, 3, 4]`:

| Phase | index=0 | index=1 | index=2 | index=3 |
|-------|-----|-----|-----|-----|
| after left pass | 1 | 1 | 2 | 6 |
| `rightProduct` before processing this `index` | 24 | 12 | 4 | 1 |
| final `result` | 24 | 12 | 8 | 6 |

Right pass (index: 3→0), `rightProduct` starts 1: `result[3]=6·1=6, rightProduct=4`; `result[2]=2·4=8,
rightProduct=12`; `result[1]=1·12=12, rightProduct=24`; `result[0]=1·24=24`. Answer `[24,12,8,6]`. ✓

**Complexity.** O(n) time, O(1) extra space (excluding output). **Why:** each `result[index]`
is exactly (left product)×(right product), computed by two directional sweeps.

**Variants.**
- If division were allowed, count zeroes first: two or more make every output zero;
  with one, only its position gets the product of the non-zero values. With none,
  divide the total product by each element.
- Sum-except-self → `total − numbers[index]` removes exactly the unwanted term.
- 2D version → clarify which cells "except self" excludes before choosing row,
  column, or flattened prefix/suffix products.
- **Overflow** → products can exceed `Int` for large inputs; this problem
  constrains them to fit, but flag that assumption.

---

### 🧩 Worked: 4. Maximum Subarray (Kadane) ⭐

🔗 **[LeetCode 53 · Maximum Subarray](https://leetcode.com/problems/maximum-subarray/)** — *Medium* — see the [full derivation above](#kadanes-algorithm). The interview gold is (a) recognising it as DP and (b) the all-negative seed.

**The question.** Return the largest sum of a non-empty run of consecutive values.
`[-2,1,-3,4,-1,2,1,-5,4]` gives 6; `[-3,-1,-2]` gives −1, because the run may not be empty.

The [Kadane section](#kadanes-algorithm) derives the solution from the brute force, with code and a full
trace. Before opening it, try to rebuild it from this question alone: *what is the best run that ends
exactly here, if I already know the best run that ended one step earlier?*

| Approach | Time | Extra memory | What it wastes |
|---|---:|---:|---|
| Add up every run from scratch | O(n³) | O(1) | Re-adds the same values for each run |
| Prefix sums, then every start and end | O(n²) | O(n) | Each sum is instant, but every range is still tried |
| Extend each start one value at a time | O(n²) | O(1) | Keeps extending starts that can no longer be best |
| Best run ending here | O(n) | O(1) | Nothing: one update per value |

Two mistakes to check for in your own version. Starting `answer` at 0 returns 0 for an all-negative array.
Returning the running value instead of the best one returns 5 on the example, because the last few values
pull it down from 6.

**Variants.**
- Circular (LC 918) → a wrapping answer excludes a minimum-sum middle interval,
  giving `total − minKadane`; compare it with the normal result. For all-negative
  input, use the normal result so the chosen subarray is not empty.
- Return indices → remember each restart position and save its endpoints when
  the global answer improves.
- Max **product** (LC 152) → keep both minimum and maximum products ending here,
  because multiplying by a negative can turn the minimum into the maximum.

---

### 🧩 Worked: 5. Rotate Image ⭐

🔗 **[LeetCode 48 · Rotate Image](https://leetcode.com/problems/rotate-image/)** — *Medium* — the transpose+reflect proof is a favourite "explain why it works".

**The question.** Turn an `n × n` grid 90° clockwise without a second grid. `[[1,2,3],[4,5,6],[7,8,9]]`
becomes `[[7,4,1],[8,5,2],[9,6,3]]`.

**The slow way** is to copy each cell to its new place in a second grid. Its time, O(n²), is already the
best possible, since every cell must move except the centre of an odd-sized grid. What it wastes is O(n²) memory.

**How to get there in place.** The [section above](#rotate-in-place-transpose--reflect--90) works out
that turning rows into columns (a *transpose*) and then flipping each row left to right sends `(row, col)`
to `(col, n−1−row)`, which is a clockwise quarter-turn. The code is there too. The detail that breaks most
attempts is in the first loop: `col` starts at `row + 1`. If it started at 0, each pair would be swapped
twice and the grid would end up unchanged.

Another O(1)-memory method moves cells in groups of four around each ring of the grid. It works, but the
index arithmetic is much easier to get wrong.

**Dry run** on `[[1,2,3],[4,5,6],[7,8,9]]`:

| Stage | Matrix |
|-------|--------|
| start | `1 2 3 / 4 5 6 / 7 8 9` |
| transpose | `1 4 7 / 2 5 8 / 3 6 9` |
| reverse rows | `7 4 1 / 8 5 2 / 9 6 3` ✓ |

**Complexity.** O(n²) time, O(1) space: both passes visit O(n²) cells and need only
indices and one saved cell. **Why it works:** the two involutions (each undoes
itself if repeated) compose to the rotation mapping.

**Variants.**
- Counter-clockwise → transpose then reverse **columns**, mapping `(row,col)` to
  `(n-1-col,row)` instead.
- 180° → reverse the order of rows and each row's contents, so both coordinates
  are mirrored; rotating 90° twice has the same effect.
- Non-square → allocate a new matrix because the row and column counts exchange.

---

### 🧩 Worked: 6. Subarray Sum Equals K ⭐

🔗 **[LeetCode 560 · Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/)** — *Medium* — the prefix-sum + hashmap pattern that generalises to dozens of problems and works with negatives.

**The question.** Count the runs of consecutive values whose sum is exactly `target`. Values may be
negative. `[1,1,1]` with target 2 gives 2; `[1,-1,1]` with target 1 gives 3.

The [section above](#subarray-sum-equals-k-with-a-hashmap) derives the solution from the double loop:
keep a tally of the running totals seen so far, and at each position ask how many equal
`running − target`. Here is a second trace, on an input where the seed entry matters. The tally starts as
`{0: 1}`, standing for "before the first value the total was 0". Without it, the run starting at index 0
would be missed.

It is tempting to use two moving ends instead, as in the budget example in
[chapter 01](01-interview-landscape.md#worked-question-decoding-example). That needs every value to be
non-negative, so that a longer run never has a smaller sum. With negative values it silently gives wrong
counts.

**Dry run** on `[1, 1, 1]`, `target = 2`:

| value / running | running−target | `count` increase → total | frequency after |
|---|-----------|---------------------------|------------|
| — / 0 | — | — → 0 | {0:1} |
| 1 / 1 | −1 | +0 → 0 | {0:1, 1:1} |
| 1 / 2 | 0 | **+1 → 1** (frequency[0]=1) | {0:1,1:1,2:1} |
| 1 / 3 | 1 | **+1 → 2** (frequency[1]=1) | {0:1,1:1,2:1,3:1} |

Answer **2** (`[1,1]` twice). ✓

**Complexity.** O(n) time, O(n) space. **Why:** the map turns "how many earlier
prefixes hit this value" into O(1); the `{0:1}` seed accounts for subarrays
starting at index 0.

**Variants.**
- Sum divisible by divisor (LC 974) → equal prefix remainders differ by a multiple of
  `divisor`. For positive `divisor`, `((prefix%divisor)+divisor)%divisor` normalises negative remainders so equal
  classes share a map key.
- Longest subarray with sum target (LC 325) → store the **first** index of each prefix;
  the earliest matching boundary gives the longest interval ending here.
- Binary array, equal 0s/1s (LC 525) → treat each 0 as −1, so balanced counts sum
  to zero; matching prefix sums then locate the balanced interval.

---

<a id="the-rest--trigger-table"></a>

### The rest — drill these

#### [217 · Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) ⭐ — Easy

- **What it asks.** Given an integer array, return whether any value appears again.
- **Signal.** "Any repeats?" asks about membership, not positions or counts.
- **Approach.** Keep a hash set of values already scanned. Before adding each
  value, check whether it is present: membership means an earlier occurrence
  exists, so a duplicate has been found. If the scan ends without a repeat, every
  value was different. A set stores exactly the history this decision needs.
- **Complexity.** O(n) average time, O(n) space.

#### [242 · Valid Anagram](https://leetcode.com/problems/valid-anagram/) ⭐ — Easy

- **What it asks.** Given two strings, decide whether one is a rearrangement of
  the other's characters.
- **Signal.** Rearrangement changes order but not how many times each letter appears.
- **Approach.** Reject unequal lengths, count letters in the first string, then
  subtract counts while scanning the second. A negative count means an unmatched
  letter; otherwise equal lengths ensure all counts balance. The
  [frequency-array template](#frequency-arrays-of-size-26-anagrams--palindromes)
  uses 26 slots for lowercase English letters.
- **Complexity.** O(n) time, O(1) space for that fixed alphabet.
- **Watch out.** Do not apply 26-slot indexing to arbitrary Unicode.

#### [125 · Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) ⭐ — Easy

- **What it asks.** Given a string, decide whether it reads the same both ways
  after ignoring non-alphanumeric characters and letter case.
- **Signal.** "Same forwards and backwards" asks whether mirrored positions match.
- **Approach.** Move two pointers inward, skipping ignored characters at each
  end. Compare each remaining pair after normalising case. One mismatch disproves
  the palindrome; if all pairs match, symmetry holds throughout. The
  [two-pointer code](#frequency-arrays-of-size-26-anagrams--palindromes)
  avoids allocating a cleaned copy.
- **Complexity.** O(n) time, O(1) space.

#### [283 · Move Zeroes](https://leetcode.com/problems/move-zeroes/) ⭐ — Easy

- **What it asks.** Move all zeroes to the end in place, preserving the order of
  the non-zero values.
- **Signal.** "Keep order" plus "in place" suggests a growing kept prefix.
- **Approach.** Scan with `read` and copy each non-zero value to `write`, then
  advance `write`. Kept values arrive in original order, and `write ≤ read`
  prevents overwriting unread input. After the scan, fill the remaining tail
  with zeroes; see the [write-pointer trace](#the-write-pointer-stable-partition-idiom).
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Without the final fill, stale non-zero values remain in the tail.

#### [26 · Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) ⭐ — Easy

- **What it asks.** Compact a sorted array in place to one copy of each value,
  returning the new logical length.
- **Signal.** Sorting puts equal values into adjacent runs.
- **Approach.** Keep the first value, then compare each scanned value with the
  last kept one. Equality means it belongs to the same run; a difference begins
  a new run and earns the next output slot. The kept prefix therefore contains
  exactly one value per run; see [the template](#the-write-pointer-stable-partition-idiom).
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Guard empty input before assuming a first element exists.

#### [88 · Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) ⭐ — Easy

- **What it asks.** Merge two sorted arrays into the first array's available
  storage, leaving it sorted.
- **Signal.** "Merge into the first array" means writes must not destroy unread values.
- **Approach.** Compare the last unconsumed value of each input. The larger is
  the largest value still to place, so write it into the last free output slot.
  Moving backwards uses spare tail space before reaching unread input.
  Stop when the second input is exhausted; first-input leftovers are already placed.
  See [in-place merge](06-two-pointers-and-sliding-window.md#merging-two-sorted-arrays--intersection).
- **Complexity.** O(m+n) time, O(1) extra space.

#### [189 · Rotate Array](https://leetcode.com/problems/rotate-array/) ⭐ — Medium

- **What it asks.** Rotate an array right by `k` positions in place.
- **Signal.** A cyclic shift moves one end block to the other end without changing
  either block's internal order.
- **Approach.** Split conceptually into `[A | B]`, with `B` holding the last `k`
  values. Reversing the whole array yields `[reverse(B) | reverse(A)]`.
  Reversing each block again restores its order but keeps the exchanged
  positions, producing `[B | A]`; see [three reversals](#reversal-and-rotate-by-k).
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Handle empty input before normalising the shift by the array size.

#### [75 · Sort Colors](https://leetcode.com/problems/sort-colors/) ⭐ — Medium

- **What it asks.** Sort an array containing only 0, 1, and 2 in one pass, in place.
- **Signal.** Three possible values need three groups, not a general-purpose sort.
- **Approach.** The Dutch national flag partition keeps settled zeroes on the
  left, ones next, twos on the right, and an unknown middle. Move a scanned zero
  left, a two right, or pass over a one. Each step shrinks the unknown region;
  once it is empty, the groups are sorted. See [the invariant and code](08-sorting-and-intervals.md#sort-colors--the-dutch-national-flag).
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Recheck a value swapped in from the unknown right end.

#### [49 · Group Anagrams](https://leetcode.com/problems/group-anagrams/) ⭐ — Medium

- **What it asks.** Group words so that rearrangements of the same letters share
  a group.
- **Signal.** Many words must be bucketed by a property independent of letter order.
- **Approach.** Sorted letters form the same key exactly when two words are
  anagrams. For lowercase English, 26 letter counts give another such key:
  equal counts mean equal letters with equal multiplicities. Map each key to
  its growing group; see [grouping by a key](05-hashing.md#grouping-by-a-canonical-key).
- **Complexity.** For n words of length k: O(n·k log k) with sorting, O(n·k)
  with fixed-26 counts; O(nk) stored characters/keys.
- **Watch out.** Use a content-based key, not raw `IntArray` identity.

#### [73 · Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) — Medium

- **What it asks.** For each original zero in a matrix, set its whole row and
  column to zero in place.
- **Signal.** O(1) extra space rules out separate row and column marker arrays.
- **Approach.** Use the first cell of each row and column as its marker. Save
  whether the first row and column originally need clearing in two flags.
  Scan interior zeroes to set markers, then clear marked interiors and apply
  the saved flags last. Input cells now store the decisions that separate
  marker arrays would have held.
- **Complexity.** O(RC) time, O(1) space.
- **Watch out.** Clearing immediately would turn newly written zeroes into false signals.

#### [152 · Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) ⭐ — Medium

- **What it asks.** Given an array, return the largest product of a contiguous
  subarray.
- **Signal.** Contiguity permits an ending-here state, but negative factors reverse order.
- **Approach.** Keep both the maximum and minimum products ending at the previous
  position. At the next value, either start fresh or extend one of those two
  extremes. A negative factor can turn the old minimum into the new maximum,
  so discarding it would lose valid answers. Keep the best maximum over the scan;
  see [the DP walkthrough](17-dynamic-programming.md#-worked-6-maximum-product-subarray-lc-152).
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Compute both new extremes from the old pair.

#### [448 · Find All Numbers Disappeared in an Array](https://leetcode.com/problems/find-all-numbers-disappeared-in-an-array/) ⭐ — Easy

- **What it asks.** Given n values in `1..n`, return the numbers in that range
  that do not appear.
- **Signal.** Each possible value already has a unique array slot: `value-1`.
- **Approach.** [Cyclic sort](#cyclic-sort-and-the-index-as-hash-trick) moves values
  to their home slots; a slot still holding the wrong value identifies a missing
  number. Alternatively, mark a seen value by making its home cell negative.
  Cells still positive then identify unseen numbers. Both methods use the input
  itself to remember membership.
- **Complexity.** O(n) time, O(1) auxiliary space, excluding returned numbers.
- **Watch out.** Both methods mutate the input.

#### [287 · Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) ⭐ — Medium

- **What it asks.** Given n+1 values in `1..n` with one repeated value, find it
  without modifying the array, using O(1) extra space.
- **Signal.** The value range permits index links, but no-mutation forbids rearranging.
- **Approach.** Follow `index → numbers[index]` from index 0. A finite path must cycle;
  its entrance has incoming links from both the path and cycle, revealing the
  repeated value. Floyd's slow/fast pointers meet inside the cycle. Reset one to
  index 0, then move both one step at a time to meet at the entrance; see
  [the cycle-entry proof](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts).
- **Complexity.** O(n) time, O(1) space.

#### [41 · First Missing Positive](https://leetcode.com/problems/first-missing-positive/) — Hard

- **What it asks.** Given an integer array, find the smallest positive integer
  absent from it.
- **Signal.** Arbitrary values hide a useful bounded range: only `1..n` need home slots.
- **Approach.** Place each in-range value at `value-1` using
  [cyclic sort](#cyclic-sort-and-the-index-as-hash-trick), ignoring other values.
  The first slot not holding `index+1` reveals the smallest missing positive.
  If every slot is correct, `1..n` are present and the answer is `n+1`.
  Each successful swap fixes a home slot, bounding total swaps by n.
- **Complexity.** O(n) time, O(1) space.
- **Watch out.** Do not swap when the destination already contains the same value.

**⭐ Must-do core:** 1, 121, 238, 53, 48, 560; then 217, 242, 125, 283, 26, 88,
189, 75, 49, 152, 448, 287.

> 💡 **Pattern radar.** Whenever you see **"in place / O(1) space"** on an array,
> your first three guesses should be **write-pointer**, **two pointers**, or
> **cyclic sort / sign-marking**. Whenever you see **"sum/count of subarrays"**,
> guess **prefix sums** (+ hashmap if negatives). Whenever you see **"1..n"**, guess
> **index-as-hash**.

> 📖 **Go deeper:** [NeetCode practice](https://neetcode.io/practice) · [CSES introductory problems](https://cses.fi/problemset/)

---

## 📚 References & further reading

**Deep dives**
- [Maximum subarray problem (Wikipedia)](https://en.wikipedia.org/wiki/Maximum_subarray_problem) — Kadane's algorithm with the running-max DP derivation.
- [Prefix sums (USACO Guide)](https://usaco.guide/silver/prefix-sums) — prefix-sum and difference-array patterns with worked problems.
- [Dutch national flag problem (Wikipedia)](https://en.wikipedia.org/wiki/Dutch_national_flag_problem) — the three-way partition behind in-place "sort colours" scans.
- [In-place algorithm (Wikipedia)](https://en.wikipedia.org/wiki/In-place_algorithm) — what an "O(1) extra space" claim actually permits.

**Kotlin/JVM docs**
- [Kotlin · Arrays](https://kotlinlang.org/docs/arrays.html) — `IntArray` vs `Array<Int>` and the boxing that quietly TLEs.
- [Kotlin · Strings](https://kotlinlang.org/docs/strings.html) — `StringBuilder`, `toCharArray`, and the cost of immutability.
- [Kotlin · Collection operations](https://kotlinlang.org/docs/collection-operations.html) — `windowed` / `chunked` / `fold` that compress array boilerplate.

**Practice**
- [NeetCode · Arrays & Hashing](https://neetcode.io/practice) — the canonical warm-up set mapped to LeetCode.
- [CSES · Introductory Problems](https://cses.fi/problemset/) — clean array/string drills with no gimmicks.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | ⭐ 🧩 Worked — one-pass complement map |
| 5 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | [AlgoMonster #5](https://algo.monster/liteproblems/5) | Medium | Code example — expand-around-centre palindromic substring |
| 15 | [3Sum](https://leetcode.com/problems/3sum/) | [AlgoMonster #15](https://algo.monster/liteproblems/15) | Medium | Variant of Two Sum — fix one value, two-pointer the rest |
| 18 | [4Sum](https://leetcode.com/problems/4sum/) | [AlgoMonster #18](https://algo.monster/liteproblems/18) | Medium | Variant of Two Sum — fix two values, two-pointer the rest |
| 26 | [Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) | [AlgoMonster #26](https://algo.monster/liteproblems/26) | Easy | ⭐ Drill + code example — write-pointer deduplication on sorted input |
| 41 | [First Missing Positive](https://leetcode.com/problems/first-missing-positive/) | [AlgoMonster #41](https://algo.monster/liteproblems/41) | Hard | Drill — cyclic sort ignoring out-of-range values |
| 48 | [Rotate Image](https://leetcode.com/problems/rotate-image/) | [AlgoMonster #48](https://algo.monster/liteproblems/48) | Medium | ⭐ 🧩 Worked + code example — transpose then reverse rows in place |
| 49 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | [AlgoMonster #49](https://algo.monster/liteproblems/49) | Medium | ⭐ Drill — 26-slot character-count key grouping |
| 53 | [Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | [AlgoMonster #53](https://algo.monster/liteproblems/53) | Medium | ⭐ 🧩 Worked + code example — Kadane's rolling subarray sum |
| 54 | [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) | [AlgoMonster #54](https://algo.monster/liteproblems/54) | Medium | Code example — four-wall shrinking boundary walk |
| 73 | [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | [AlgoMonster #73](https://algo.monster/liteproblems/73) | Medium | Drill — first row and column as in-place zero markers |
| 75 | [Sort Colors](https://leetcode.com/problems/sort-colors/) | [AlgoMonster #75](https://algo.monster/liteproblems/75) | Medium | ⭐ Drill — Dutch national flag three-way partition |
| 80 | [Remove Duplicates from Sorted Array II](https://leetcode.com/problems/remove-duplicates-from-sorted-array-ii/) | [AlgoMonster #80](https://algo.monster/liteproblems/80) | Medium | Variant of 26 — write-pointer keeping at most two copies |
| 88 | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) | [AlgoMonster #88](https://algo.monster/liteproblems/88) | Easy | ⭐ Drill — three-pointer merge from the back |
| 121 | [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | [AlgoMonster #121](https://algo.monster/liteproblems/121) | Easy | ⭐ 🧩 Worked — running minimum buy price |
| 122 | [Best Time to Buy and Sell Stock II](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/) | [AlgoMonster #122](https://algo.monster/liteproblems/122) | Medium | Variant of 121 — sum every positive day-to-day gain |
| 125 | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | [AlgoMonster #125](https://algo.monster/liteproblems/125) | Easy | ⭐ Drill + code example — two-pointer alphanumeric palindrome check |
| 152 | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) | [AlgoMonster #152](https://algo.monster/liteproblems/152) | Medium | ⭐ Drill + Kadane contrast — track both min and max running products |
| 167 | [Two Sum II - Input Array Is Sorted](https://leetcode.com/problems/two-sum-ii-input-array-is-sorted/) | [AlgoMonster #167](https://algo.monster/liteproblems/167) | Medium | Variant of Two Sum — opposite-end pointers on sorted input |
| 188 | [Best Time to Buy and Sell Stock IV](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iv/) | [AlgoMonster #188](https://algo.monster/liteproblems/188) | Hard | Variant of 121 — DP with a transaction-count budget |
| 189 | [Rotate Array](https://leetcode.com/problems/rotate-array/) | [AlgoMonster #189](https://algo.monster/liteproblems/189) | Medium | ⭐ Drill + code example — three-reversal in-place rotation |
| 217 | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | [AlgoMonster #217](https://algo.monster/liteproblems/217) | Easy | ⭐ Drill — hash-set duplicate check |
| 238 | [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) | [AlgoMonster #238](https://algo.monster/liteproblems/238) | Medium | ⭐ 🧩 Worked — prefix products times rolling suffix product |
| 242 | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) | [AlgoMonster #242](https://algo.monster/liteproblems/242) | Easy | ⭐ Drill + code example — 26-slot frequency array |
| 268 | [Missing Number](https://leetcode.com/problems/missing-number/) | [AlgoMonster #268](https://algo.monster/liteproblems/268) | Easy | Index-as-hash family — missing value in `[0, n]` |
| 271 | [Encode and Decode Strings](https://leetcode.com/problems/encode-and-decode-strings/) 🔒 | [AlgoMonster #271](https://algo.monster/liteproblems/271) | Medium | Code example — length-prefix framing |
| 283 | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) | [AlgoMonster #283](https://algo.monster/liteproblems/283) | Easy | ⭐ Drill + code example — stable write-pointer compaction + zero-fill |
| 287 | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) | [AlgoMonster #287](https://algo.monster/liteproblems/287) | Medium | ⭐ Drill — Floyd's cycle finding on `index → numbers[index]` |
| 304 | [Range Sum Query 2D - Immutable](https://leetcode.com/problems/range-sum-query-2d-immutable/) | [AlgoMonster #304](https://algo.monster/liteproblems/304) | Medium | Code example — `(R+1)×(C+1)` 2D prefix-sum table |
| 309 | [Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) | [AlgoMonster #309](https://algo.monster/liteproblems/309) | Medium | Variant of 121 — state machine with post-sell cooldown |
| 325 | [Maximum Size Subarray Sum Equals k](https://leetcode.com/problems/maximum-size-subarray-sum-equals-k/) 🔒 | [AlgoMonster #325](https://algo.monster/liteproblems/325) | Medium | Variant of 560 — store earliest prefix index for longest subarray |
| 370 | [Range Addition](https://leetcode.com/problems/range-addition/) 🔒 | [AlgoMonster #370](https://algo.monster/liteproblems/370) | Medium | Difference-array trio — batch range additions in O(1) each |
| 442 | [Find All Duplicates in an Array](https://leetcode.com/problems/find-all-duplicates-in-an-array/) | [AlgoMonster #442](https://algo.monster/liteproblems/442) | Medium | Index-as-hash family — sign-marking to collect all duplicates |
| 448 | [Find All Numbers Disappeared in an Array](https://leetcode.com/problems/find-all-numbers-disappeared-in-an-array/) | [AlgoMonster #448](https://algo.monster/liteproblems/448) | Easy | ⭐ Drill + code example — cyclic sort / sign-marking for missing `1..n` |
| 525 | [Contiguous Array](https://leetcode.com/problems/contiguous-array/) | [AlgoMonster #525](https://algo.monster/liteproblems/525) | Medium | Variant of 560 — map `0 → −1` for balanced `0`/`1` prefix sums |
| 560 | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) | [AlgoMonster #560](https://algo.monster/liteproblems/560) | Medium | ⭐ 🧩 Worked + code example — prefix sum + frequency map |
| 918 | [Maximum Sum Circular Subarray](https://leetcode.com/problems/maximum-sum-circular-subarray/) | [AlgoMonster #918](https://algo.monster/liteproblems/918) | Medium | Variant of 53 — `max(maxSubarray, total − minSubarray)` |
| 974 | [Subarray Sums Divisible by K](https://leetcode.com/problems/subarray-sums-divisible-by-k/) | [AlgoMonster #974](https://algo.monster/liteproblems/974) | Medium | Variant of 560 — prefix remainders modulo `k` |
| 1094 | [Car Pooling](https://leetcode.com/problems/car-pooling/) | [AlgoMonster #1094](https://algo.monster/liteproblems/1094) | Medium | Difference-array trio — passenger capacity sweep |
| 1109 | [Corporate Flight Bookings](https://leetcode.com/problems/corporate-flight-bookings/) | [AlgoMonster #1109](https://algo.monster/liteproblems/1109) | Medium | Difference-array trio + code example — flight-seat range updates |

---

You can now recognise work that a scan repeats and remove it with a position, a running total, or the
array itself. Two Sum and Subarray Sum already needed a `HashMap`, which we used without asking how it
finds a key so quickly, or when it does not.

➡️ Next: **[05 · Hashing](05-hashing.md)** opens it up. Come back for the second-reading sections
(difference arrays, matrices, cyclic sort) after chapter 07.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [03 · Complexity Analysis](03-complexity-analysis.md) | [README](README.md) | [05 · Hashing](05-hashing.md) |
