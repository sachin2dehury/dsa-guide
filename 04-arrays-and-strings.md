# 04 · Arrays & Strings

> **Arrays are the substrate everything else is built on.** Master the memory
> model and a handful of pointer idioms and you unlock ~40% of an interview loop —
> from "move zeroes" warm-ups to "median of two sorted arrays" closers. This
> chapter is about *why* the tricks work, so you can rebuild them under pressure
> instead of recalling a template.

**In this chapter:**
[Memory model](#the-memory-model) ·
[Kotlin arrays & strings](#kotlin-arrays-and-strings) ·
[Write-pointer idiom](#the-write-pointer-stable-partition-idiom) ·
[Reversal & rotation](#reversal-and-rotate-by-k) ·
[Prefix sums](#prefix-sums-1d) ·
[Difference arrays](#difference-arrays-range-update) ·
[2D matrices](#2d-matrices) ·
[Kadane](#kadanes-algorithm) ·
[Strings](#string-specific-techniques) ·
[Cyclic sort & index-as-hash](#cyclic-sort-and-the-index-as-hash-trick) ·
[Problem set](#-problem-set--arrays--strings)

### Reusable question-decoding box

Before reaching for an array pattern, turn the wording into this compact contract:

| Decode field | What to record |
|---|---|
| **Given inputs** | Array/string type, sizes, ordering, alphabet/value range, mutability |
| **Expected answer** | Value/index/count/transformed data, tie rule, tiny input → output |
| **Constraints / guarantees** | Empty allowed? negatives? duplicates? sorted? answer guaranteed? |
| **Clues** | *contiguous*, *in place*, *many ranges*, *1..n*, *preserve order* |
| **Target complexity** | Bound implied by `n`, query count, and memory restriction |
| **First safe move** | Trace a tiny case or write the direct scan/nested-loop baseline |

The same word can change the algorithm: **subarray** means contiguous; **subsequence**
does not. **Indices** may rule out sorting. **Negatives allowed** may rule out a
variable sliding window. Decode those facts before matching a template.

---

## The memory model

### Contiguous memory and O(1) access

**In one line.** An array is a single unbroken block of memory; element *i* lives
at a position you can *compute*, so reading it is one arithmetic step, not a
search.

**🌍 Real-world analogy.** A street of identical houses with consecutive numbers.
To visit house #47 you don't knock on every door — you know the first house's
location and each house is the same width, so you walk straight to
`start + 47 × width`. That single multiply-and-add is the whole magic.

**🧠 Why it works.** The address of element `i` is `base + i × elementSize`. This
is a **constant-time formula** independent of `i` and independent of the array's
length. The invariant that makes it work: **every element occupies exactly the
same number of bytes and they are laid out back-to-back with no gaps.** Break
either property (variable-size elements, or gaps) and the formula dies — which is
exactly why arrays store *fixed-size* elements (an `int`, or a *reference* to an
object, never a variable-length object inline).

Two consequences fall straight out of this:

- **Random access is O(1).** Index 0 and index 1,000,000 cost the same.
- **Cache locality is free.** CPUs fetch memory in ~64-byte *cache lines*. Because
  array elements are adjacent, reading `a[i]` drags `a[i+1..i+15]` into cache for
  free. A linear scan of an array is dramatically faster than a linked-list walk
  of the same length even though both are "O(n)" — the constant factor from cache
  misses can be 10–100×. **Interviewers love this**: "both are O(n), so why is the
  array faster?" The answer is *spatial locality*.

```mermaid
flowchart LR
    B["base = 1000"] --> C["a[0] @ 1000"]
    C --> D["a[1] @ 1004"]
    D --> E["a[2] @ 1008"]
    E --> F["a[i] @ 1000 + i*4"]
```

**🤔 In plain English.**

| Symbol | Meaning |
|--------|---------|
| `base` | Memory address of the first element. |
| `i * 4` | Offset in bytes (`4` = size of an `Int`). |
| `base + i*4` | Address of `a[i]` — computed, never searched. |
| cache line | The ~64-byte chunk the CPU loads around any access. |

### Why insert-in-the-middle is O(n)

**🧠 Why it works (against you).** The "no gaps" invariant is a straitjacket. To
insert at index `k` in an array of length `n`, every element from `k` to `n-1`
must **shift one slot right** to open a hole — that's `n - k` moves, O(n) in the
worst case (insert at front). Deletion is the mirror image: shift left to close
the gap. **There is no cheaper way** while preserving contiguity. This is the
fundamental array trade-off:

| Operation | Array | Why |
|-----------|-------|-----|
| Read/write by index | **O(1)** | Address is computed. |
| Append (amortised) | **O(1)** | Usually free space at the end (see below). |
| Insert/delete at front/middle | **O(n)** | Must shift the tail to keep contiguity. |
| Search (unsorted) | O(n) | No structure to exploit. |
| Search (sorted) | O(log n) | [Binary search](07-binary-search.md). |

### Dynamic array growth & amortised O(1) append

A fixed array can't grow. A **dynamic array** (`ArrayList`, C++ `vector`, Python
`list`) wraps a fixed array plus a `size`. Kotlin's `MutableList` is an interface;
`mutableListOf()` commonly returns a JVM `ArrayList`, but other implementations
need not be array-backed. When an array-backed list fills, it allocates a **bigger**
backing array and copies everything over.

**🧠 Why doubling gives amortised O(1) — the proof.** Naively a resize is O(n)
(copy everything), so append looks O(n). But if we **double** capacity on each
resize, resizes get rarer exponentially. In the simple **doubling model**, insert
`n` elements starting from capacity 1. Copies occur at old capacities
`1, 2, 4, 8, …`, each `< n`; their sum is `< 2n`. So `n` writes plus all resize
copies still cost `O(n)` total → **O(1) amortised per append.**

> 💡 The key is the **geometric** series. If you grew by a *constant* (say +10
> each time) instead, resizes at 10, 20, 30, … copy `10 + 20 + … + n ≈ n²/20`
> total → **O(n) amortised**, quadratic overall. Growth *factor*, not growth
> *amount*, is what buys amortised O(1). Java's `ArrayList` grows ~1.5×, Kotlin's
> `ArrayList` (it *is* `java.util.ArrayList`) the same; both are geometric.

```mermaid
flowchart LR
    A["size 4 / cap 4<br/>append!"] --> B["alloc cap 8"]
    B --> C["copy 4 old elems"]
    C --> D["write new elem<br/>size 5 / cap 8"]
    D --> E["next 3 appends<br/>are free O(1)"]
```

**🤔 In plain English.**

| Step | Cost | How often |
|------|------|-----------|
| Plain append into spare capacity | O(1) | almost always |
| Grow + copy | O(n) | only when full, and *rarely* (doubling) |
| Averaged over many appends | **O(1)** | amortised |

**⏱️ Complexity.** Access O(1); append amortised O(1) (worst-case single append
O(n) during a resize); insert/delete at position O(n). Space O(n), with up to ~2×
transient overhead during a resize.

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

---

## Kotlin arrays and strings

### `IntArray` vs `Array<Int>` — the boxing trap

**In one line.** `IntArray` is a real primitive `int[]`; `Array<Int>` is
`Integer[]` — a box around every element, and boxes cost.

**🧠 Why it works (and why boxing hurts).** The JVM has primitive `int` (4 bytes,
lives inline in the array) and boxed `java.lang.Integer` (a heap object with a
header + the int, reached via a *reference*). `IntArray` stores the 4-byte ints
contiguously — perfect cache locality, no indirection. `Array<Int>` stores
*references* to `Integer` objects scattered on the heap: each access is a pointer
chase (cache miss), each element carries ~16 bytes of object overhead, and
creating them stresses the garbage collector.

| | `IntArray` | `Array<Int>` |
|---|-----------|--------------|
| Backing | `int[]` (primitive) | `Integer[]` (boxed) |
| Per-element memory | 4 bytes | ~16+ bytes (object) |
| Cache behaviour | contiguous ints | pointer chase per element |
| Create | `IntArray(n)`, `intArrayOf(1,2)` | `Array(n) { 0 }`, `arrayOf(1,2)` |
| Default value | `0` | must supply (`Array(n){0}`) |
| Use when | numbers, hot loops (**default**) | you truly need `null` or generics |

```kotlin
val a = IntArray(5)                 // [0,0,0,0,0] primitive, fast
val b = intArrayOf(3, 1, 4, 1, 5)   // literal
val c = Array(5) { 0 }              // Integer[] — boxed, avoid for numbers
val grid = Array(rows) { IntArray(cols) }  // 2D: array of primitive rows ✅
```

> ⚠️ **Interview default: reach for `IntArray`/`LongArray`/`CharArray`.** Only use
> `Array<Int>` when you need `null`s or a generic type. Also note `List<Int>` (e.g.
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
var s = ""
for (c in chars) s += c

// ✅ O(n): amortised O(1) appends, one final materialisation
val sb = StringBuilder()
for (c in chars) sb.append(c)
val result = sb.toString()
```

- **`CharArray`** is the primitive `char[]` — use it when you need to mutate
  characters in place (e.g. reverse a string, sort characters). `String(charArray)`
  and `str.toCharArray()` convert.
- **`String.substring` is O(n), not O(1).** Historically (Java 6) substring shared
  the parent's `char[]` in O(1). **Java 7u6+ changed it to copy** (to avoid a
  memory-leak footgun where a tiny substring pinned a huge backing array). So in
  Kotlin/modern-JVM, `s.substring(i, j)` **allocates and copies `j - i` chars →
  O(n)**. This matters: building many substrings inside a loop (e.g. naive
  palindrome or DNA-sequence code) can be secretly O(n²) or worse.

```mermaid
flowchart TD
    A["s.substring(i, j)"] --> B["allocate new char[j-i]"]
    B --> C["copy chars i..j-1"]
    C --> D["O(j - i) time & space"]
```

**🤔 In plain English.**

| You wrote | Hidden cost | Fix |
|-----------|-------------|-----|
| `s += c` in a loop | O(n²) — copies each time | `StringBuilder.append` |
| `s.substring(i, j)` | O(n) copy (not O(1)) | compare indices instead of slicing |
| `Array<Int>` for numbers | boxing, cache misses | `IntArray` |
| `list.add(0, x)` in a loop | O(n) shift each time | append + reverse, or `ArrayDeque` |

**⏱️ Complexity summary.** `StringBuilder.append` amortised O(1); `toString()` O(n);
`substring(i,j)` O(j−i); `IntArray` access O(1) with no boxing.

**🎯 How to recognise it.** "Build a string from pieces" → `StringBuilder`.
"Compare/scan characters" → indices into the original or `CharArray`; avoid
`substring`. "Store lots of numbers" → primitive array.

**🐛 Bugs & edge cases.**
- `'a' + 1` in Kotlin is a `Char` → `'b'`; but `'a'.code + 1` is an `Int` `98`.
  Mixing them up is a common compile/logic error. Use `c - 'a'` (an `Int` 0–25)
  for frequency indexing.
- `String.toCharArray()` copies; mutating it does **not** change the string
  (strings are immutable — there's nothing to mutate).
- Kotlin has no `char`↔`int` implicit conversion like Java; be explicit with
  `.code` and `Char(intVal)` / `intVal.toChar()`.

**🎤 How interviewers probe it.**
- *"Is Kotlin's `substring` O(1)?"* → No, O(n) since Java 7u6; it copies.
- *"Why did your string-building loop TLE?"* → `+=` is O(n²); use `StringBuilder`.
- *"`IntArray` vs `List<Int>` for a DP table?"* → `IntArray` avoids boxing and is
  cache-friendly; prefer it in hot loops.

**Numbered Kotlin choice guide:**

1. Use `IntArray`/`LongArray`/`CharArray` for dense primitive data and hot loops.
2. Use `Array<T>` when elements are objects, nullable, or generic.
3. Use `StringBuilder` when output grows piece by piece.
4. Use `CharArray` when characters must be changed in place.
5. Treat `substring`, `toCharArray`, sorting, and collection conversions as copies.

Example: building `"abcd"` one character at a time should use four
`StringBuilder.append` calls and one final `toString()`, for Θ(n) total work.
Repeated `result += c` copies lengths `0+1+2+3`, producing the same answer but
Θ(n²) work. Prefer the clearer high-level collection API when input is small and
performance is not binding; prefer primitive arrays in numeric inner loops.

---

## The write-pointer ("stable partition") idiom

### In-place filtering with a slow/fast pointer

**In one line.** Keep a **write index** for "where the next kept element goes" and
a **read index** scanning ahead; copy kept elements to the write index. You
compact the array in place in one pass.

**🌍 Real-world analogy.** Sorting mail into a keep-pile as you flip through a
stack. Your left hand holds the growing keep-pile (write pointer); your right hand
flips through every letter (read pointer). Junk gets skipped; keepers land on top
of the pile in original order.

**🧠 Why it works — the invariant.** At all times: **`a[0 until write]` contains
exactly the kept elements seen so far, in their original relative order, and every
index `< write` is finalised.** Each step, `read` inspects one element; if it
passes the predicate we write it at `write` and advance `write`. Because `write ≤
read` always, we never overwrite an element we haven't read yet — that's what
makes the in-place move safe. When `read` reaches the end, `write` is exactly the
count of kept elements, and the prefix is the answer. This is a **stable
partition** (relative order preserved) done with O(1) extra space.

```mermaid
flowchart LR
    subgraph pass
      W["write = k<br/>(kept so far)"]
      R["read = i<br/>(scanning)"]
    end
    R -->|"keep a[i]?"| Y["a[write++] = a[read]"]
    R -->|skip| N["read++ only"]
```

**🤔 In plain English.**

| Pointer | Role | Invariant |
|---------|------|-----------|
| `write` | next slot for a kept element | everything before it is final & kept |
| `read` | current element under inspection | `write ≤ read` always |
| gap `read − write` | number of skipped elements so far | never negative |

**Numbered steps:**

1. Set `write = 0`; the final prefix is initially empty.
2. Move `read` through every element exactly once.
3. If the element should stay, copy it to `a[write]` and increment `write`.
4. If the output must fill the whole array, overwrite the remaining tail.
5. Return `write` when the problem asks for the new logical length.

**Kotlin template.**

```kotlin
// Generic stable-keep: compact elements satisfying `keep`, return new length.
fun compact(a: IntArray, keep: (Int) -> Boolean): Int {
    var write = 0
    for (read in a.indices) {
        if (keep(a[read])) {
            a[write] = a[read]   // decision point: sometimes swap instead of copy
            write++
        }
    }
    return write                 // a[0 until write] is the compacted result
}

// Move Zeroes (LC 283): keep non-zeros stable, zero-fill the tail.
fun moveZeroes(nums: IntArray) {
    var write = 0
    for (read in nums.indices) if (nums[read] != 0) nums[write++] = nums[read]
    while (write < nums.size) nums[write++] = 0
}

// Remove Duplicates from Sorted Array (LC 26): keep first of each run.
fun removeDuplicates(nums: IntArray): Int {
    if (nums.isEmpty()) return 0
    var write = 1
    for (read in 1 until nums.size)
        if (nums[read] != nums[write - 1]) nums[write++] = nums[read]
    return write
}
```

**State snapshot — `moveZeroes([0,1,0,3,12])`.** The prefix before `write` is the
final stable sequence; cells at and after `write` are not meaningful until the
zero-fill pass.

| `read` | inspected | action | `write` after | array after action | final prefix |
|---:|---:|---|---:|---|---|
| 0 | 0 | skip | 0 | `[0,1,0,3,12]` | `[]` |
| 1 | 1 | write at 0 | 1 | `[1,1,0,3,12]` | `[1]` |
| 2 | 0 | skip | 1 | `[1,1,0,3,12]` | `[1]` |
| 3 | 3 | write at 1 | 2 | `[1,3,0,3,12]` | `[1,3]` |
| 4 | 12 | write at 2 | 3 | `[1,3,12,3,12]` | `[1,3,12]` |
| fill | — | set indices 3..4 to 0 | 5 | `[1,3,12,0,0]` | whole array |

```mermaid
flowchart LR
    A["read prefix<br/>[0,1,0,3,12]"] --> B["write=0<br/>no kept values"]
    B --> C["after read=1<br/>[1 | ?, ?, ?, ?]<br/>write=1"]
    C --> D["after read=3<br/>[1,3 | ?, ?, ?]<br/>write=2"]
    D --> E["after read=4<br/>[1,3,12 | ?, ?]<br/>write=3"]
    E --> F["zero-fill tail<br/>[1,3,12,0,0]"]
```

The meaningful lines are the predicate and `nums[write++] = nums[read]`: together
they say “only kept values extend the final prefix.” The second loop does not
discover more keepers; it overwrites stale tail cells.

The same steps deduplicate sorted input: `[1,1,2,2,3]` returns logical length `3`
with final prefix `[1,2,3]`. Sorting first would make this usable on unsorted data,
but changes the total cost to O(n log n) and may violate an order-preservation
requirement.

**⏱️ Complexity.** Time **O(n)** — each element is read once and the array receives
O(n) writes. Space **O(1)** — in place, two indices. Copy-then-fill performs one
stable compaction plus a tail fill. A swap variant avoids the separate fill but
can write twice per moved non-zero; if writes matter, count them for the actual
input and skip self-writes.

**🎯 How to recognise it.** "Remove/move X **in place**", "return the new length",
"**do not allocate** another array", "preserve relative order" on a single array.

**🐛 Bugs & edge cases.**
- Empty array (`removeDuplicates` must guard `write = 1` start).
- Using `write` vs `write-1` for the comparison in the dedup variant — compare
  against the **last kept** element (`a[write-1]`), not `a[read-1]`.
- Forgetting to zero-fill the tail in "move zeroes" (the values after `write` are
  stale).
- The "keep at most 2 of each" variant (LC 80): compare against `a[write-2]`.

**🎤 How interviewers probe it.**
- *"Can you do it without extra space?"* → yes, that's the whole point.
- *"Minimise the number of writes."* → swap only when `read != write` (skip
  self-copies), relevant for wear-levelling/flash storage framings.
- *"Keep at most k duplicates."* → compare against `a[write - k]`.

---

## Reversal and rotate-by-k

### The three-reversal rotation trick

**In one line.** To rotate an array right by `k`, **reverse the whole thing, then
reverse the first `k`, then reverse the rest** — three linear reversals, O(1)
space, no temp array.

**🌍 Real-world analogy.** A row of books you want to cycle. Flip the *entire*
shelf end-for-end, then flip the two sections back individually. The two flips undo
the internal scrambling but keep the block-swap the full flip achieved.

**🧠 Why it works.** Right-rotating by `k` means the last `k` elements move to the
front, preserving each block's internal order: `[A | B] → [B | A]` where `B` is the
last `k`. Reversing the whole array gives `[reverse(B) | reverse(A)]`. Reversing
each part *individually* restores each block's order: `reverse(reverse(B)) = B` and
`reverse(reverse(A)) = A`, leaving `[B | A]` — exactly the rotation. The algebra is
the identity **`rotate(A·B) = reverse(reverse(A)·reverse(B))`**... more precisely
`(A·B)^R = B^R · A^R`, and reversing each half again yields `B·A`. That
`(XY)^R = Y^R X^R` reversal law is the whole proof.

```mermaid
flowchart TD
    S["[1 2 3 4 5 6 7], k=3"] --> A["reverse all → [7 6 5 4 3 2 1]"]
    A --> B["reverse first k=3 → [5 6 7] [4 3 2 1]"]
    B --> C["reverse rest → [5 6 7] [1 2 3 4]"]
    C --> D["result [5 6 7 1 2 3 4] ✓"]
```

**🤔 In plain English.**

| Step | Effect |
|------|--------|
| reverse `[0, n)` | brings the last `k` to the front, but internally backwards |
| reverse `[0, k)` | fixes the order of the moved-to-front block |
| reverse `[k, n)` | fixes the order of the pushed-back block |

**Numbered steps:**

1. Return immediately for an empty array.
2. Normalise `k` into `0 until n`.
3. Reverse the whole array.
4. Reverse the first `k` elements.
5. Reverse the remaining `n-k` elements.

The copy-to-new-array alternative is easier to derive and has the same O(n) time,
but it uses O(n) extra space. The GCD-cycle method also uses O(1) space, yet its
cycle bookkeeping is easier to get wrong.

**Kotlin template.**

```kotlin
fun rotate(nums: IntArray, k: Int) {
    val n = nums.size
    if (n == 0) return
    val shift = Math.floorMod(k, n)           // normalise safely for positive n
    if (shift == 0) return
    reverse(nums, 0, n - 1)
    reverse(nums, 0, shift - 1)
    reverse(nums, shift, n - 1)
}

private fun reverse(a: IntArray, lo: Int, hi: Int) {
    var i = lo; var j = hi
    while (i < j) { val t = a[i]; a[i] = a[j]; a[j] = t; i++; j-- }
}
```

**⏱️ Complexity.** Time **O(n)** (three reversals, each ≤ n/2 swaps). Space
**O(1)** — in place. The naive "copy to a new array at `(i+k)%n`" is also O(n) time
but **O(n) space**; the juggling/GCD-cycles method is O(n)/O(1) too but far more
error-prone — the three-reversal trick is the interview favourite.

**🎯 How to recognise it.** "Rotate array by k", "**in place**, O(1) extra space",
"cyclically shift". Whole-array reversal alone triggers on "reverse in place".

**🐛 Bugs & edge cases.**
- **Not normalising `k`.** If `k ≥ n`, `k % n`; if `k` can be negative (left
  rotation), `((k % n) + n) % n`. Forgetting this is the #1 bug.
- `k % n == 0` → return early. Without the early return the reversals still cancel,
  but they do two unnecessary full passes.
- Left-rotate by `k` = right-rotate by `n - k`.

**🎤 How interviewers probe it.**
- *"O(1) space?"* → three-reversal or cyclic-juggle; not the copy method.
- *"Left vs right rotation?"* → adjust the split point (`n - k`).
- *"What if `k` is huge or negative?"* → normalise with `((k % n) + n) % n`.

---

## Prefix sums (1D)

### Range sums in O(1) after O(n) preprocessing

**In one line.** Precompute cumulative sums once; then **any** range sum is a
single subtraction.

**🌍 Real-world analogy.** A running odometer. To find how far you drove between
mile-marker readings at 9am and 11am, you don't re-drive the route — you subtract
the two odometer readings. `prefix[j] − prefix[i]` is exactly that.

**🧠 Why it works — the invariant.** Define `prefix[0] = 0` and
`prefix[i] = a[0] + a[1] + … + a[i-1]` (sum of the first `i` elements). The
invariant is **`prefix[i]` = sum of everything strictly before index `i`.** Then
the sum of `a[l..r]` (inclusive) telescopes:
`(a[0]+…+a[r]) − (a[0]+…+a[l-1]) = prefix[r+1] − prefix[l]`. All the shared prefix
cancels — that cancellation *is* the trick. Using a **size `n+1`** array with a
leading zero removes every `l == 0` edge case.

```mermaid
flowchart LR
    P["prefix[l] = sum[0..l-1]"] --- Q["prefix[r+1] = sum[0..r]"]
    Q --> R["range[l..r] = prefix[r+1] − prefix[l]"]
```

**🤔 In plain English.**

| Term | Meaning |
|------|---------|
| `prefix[0]` | `0` — sum of nothing (the sentinel that kills edge cases) |
| `prefix[i]` | sum of `a[0..i-1]` |
| `prefix[r+1] − prefix[l]` | sum of `a[l..r]` inclusive, in **O(1)** |

**Numbered steps for immutable range sums:**

1. Allocate `prefix` with length `n+1` and set `prefix[0] = 0`.
2. Build `prefix[i+1] = prefix[i] + a[i]`.
3. Answer inclusive `[l,r]` with `prefix[r+1] - prefix[l]`.

Example: `[3,-1,4,2]` builds `[0,3,2,6,8]`; query `[1,3]` returns
`8-3 = 5`. Scanning each query directly uses O(1) space but O(n) time per query.
Use a Fenwick/segment tree instead when updates and queries are interleaved.

**Kotlin template.**

```kotlin
class RangeSum(a: IntArray) {
    // Long guards against Int overflow when summing many/large values.
    private val prefix = LongArray(a.size + 1)
    init { for (i in a.indices) prefix[i + 1] = prefix[i] + a[i] }
    // sum of a[l..r] inclusive
    fun query(l: Int, r: Int): Long = prefix[r + 1] - prefix[l]
}
```

### Subarray-sum-equals-k with a hashmap

The killer application: **count subarrays summing to `k`** in O(n). A subarray
`a[l..r]` sums to `k` **iff** `prefix[r+1] − prefix[l] = k`, i.e.
`prefix[l] = prefix[r+1] − k`. So as we sweep `r` and compute the running prefix
`P`, we ask "how many earlier prefixes equalled `P − k`?" — a hashmap of prefix
frequencies answers in O(1).

**Numbered steps for prefix-frequency counting:**

1. Seed the map with prefix `0` seen once.
2. Add the current value to `running`.
3. Add `freq[running-k]` to the answer.
4. Record the current `running` prefix for later endpoints.

Checking before recording matters when `k = 0`: the current prefix is not an
earlier boundary and must not create an empty subarray.

```kotlin
// Subarray Sum Equals K (LC 560): count subarrays with sum == k.
fun subarraySum(nums: IntArray, k: Int): Long {
    val seen = HashMap<Long, Int>().apply { put(0L, 1) }  // empty prefix
    var running = 0L; var count = 0L
    for (x in nums) {
        running += x
        count += seen.getOrDefault(running - k, 0)  // earlier prefixes = running-k
        seen.merge(running, 1, Int::plus)
    }
    return count
}
```

**State snapshot — `[1,-1,1]`, `k = 1`.**

```mermaid
flowchart LR
    S["seed<br/>running=0<br/>freq={0:1}<br/>count=0"]
    A["read 1<br/>running=1<br/>need=0<br/>count=1"] -->
    B["read -1<br/>running=0<br/>need=-1<br/>count=1"] -->
    C["read 1<br/>running=1<br/>need=0<br/>freq[0]=2<br/>count=3"]
    S --> A
```

At the last element, `freq[0] == 2` represents two earlier cut positions with
prefix sum zero, so **two** subarrays ending there sum to `1`. This is why the map
stores frequencies, not merely membership, and why `{0:1}` must exist before the
scan.

**⏱️ Complexity.** Build O(n)/O(n). Range query O(1). Subarray-sum-equals-k O(n)
time, O(n) space (the hashmap). This beats the O(n²) "try every subarray" brute
force decisively.

**🎯 How to recognise it.** "Sum of range `[l, r]`" asked **many times** →
precompute prefix. "Count/find subarrays with sum = k" (works with **negatives**,
unlike sliding window!) → prefix + hashmap. "Subarray divisible by k" → same idea
keyed on `prefix mod k`.

**🐛 Bugs & edge cases.**
- **Overflow.** Sums of many/large ints overflow `Int`. Use `Long` for `prefix`
  (see ⚠️ overflow section).
- **Seed the map with `{0: 1}`** — an empty prefix — or you miss subarrays that
  start at index 0. Classic off-by-one.
- Prefix array of size `n+1`, not `n`, to avoid `l == 0` branching.
- For "subarray sum = k" with **negatives**, sliding window is *wrong* — you need
  the prefix+hashmap approach (monotonicity is broken; see
  [sliding window](06-two-pointers-and-sliding-window.md#variable-size-sliding-window)).

**🎤 How interviewers probe it.**
- *"What if values can be negative?"* → prefix+hashmap still works; sliding window
  doesn't (commonly used to separate candidates who memorised vs understood).
- *"Count subarrays divisible by k?"* → key on `((prefix % k) + k) % k`.
- *"Immutable vs updatable ranges?"* → prefix sums for immutable; a
  [Fenwick/BIT or segment tree](20-advanced-data-structures.md) for point updates.

---

## Difference arrays (range update)

### Batch range-add in O(1) each, materialise once

**In one line.** The *inverse* of prefix sums: to add `val` to every element in
`[l, r]`, touch just **two** cells of a diff array; recover the final array with
one prefix-sum pass.

**🌍 Real-world analogy.** Signing people into a building. Instead of marking every
minute someone is present, you stamp `+1` at their entry time and `−1` at their
exit. A running total over the day reconstructs the headcount at any minute. Entry
and exit stamps are the two cell touches.

**🧠 Why it works.** Let `diff[i] = a[i] − a[i-1]` (with `diff[0] = a[0]`). Adding
`v` to the *whole suffix* starting at `l` is a single `diff[l] += v`. To limit the
add to `[l, r]`, cancel it just past the end: `diff[r+1] -= v`. The invariant:
**after all updates, the prefix sum of `diff` reconstructs the final array**,
because prefix-sum and difference are inverse operations. Each range update is
**O(1)**; you pay one **O(n)** pass at the end regardless of how many updates.

```mermaid
flowchart LR
    U["update [l,r] += v"] --> A["diff[l] += v"]
    U --> B["diff[r+1] -= v"]
    A --> P["prefix-sum pass"]
    B --> P
    P --> R["final array"]
```

**🤔 In plain English.**

| Action | Cells touched | Cost |
|--------|---------------|------|
| `+v` on range `[l, r]` | `diff[l] += v`, `diff[r+1] -= v` | O(1) |
| `q` such updates | `2q` touches | O(q) |
| recover final array | one prefix-sum sweep | O(n) |

**Numbered steps:**

1. Allocate `diff` with one sentinel cell beyond the output.
2. For update `[l,r] += v`, add `v` at `l`.
3. Subtract `v` at `r+1` to stop the effect after `r`.
4. Prefix-sum `diff` once to materialise the final values.

Example: starting from five zeroes, updates `[1,3] += 2` and `[2,4] += 1` produce
`diff = [0,2,1,0,-2,-1]`, then the running totals produce the expected array
`[0,2,3,3,1]`. Updating every covered cell directly is simpler for one small
range; a difference array wins when there are many offline updates. It is the
wrong tool when answers are needed between updates.

**Kotlin template.**

```kotlin
// Apply many range-add updates, then read the final array. O(q + n).
fun rangeAdd(n: Int, updates: List<IntArray>): IntArray {
    val diff = IntArray(n + 1)              // +1 so diff[r+1] never overflows bounds
    for (update in updates) {
        val l = update[0]
        val r = update[1]
        val v = update[2]
        diff[l] += v
        diff[r + 1] -= v                    // decision point: the cancel is at r+1
    }
    val res = IntArray(n)
    var run = 0
    for (i in 0 until n) { run += diff[i]; res[i] = run }
    return res
}
```

**⏱️ Complexity.** `q` updates + build = **O(q + n)** time, **O(n)** space. The
naive "loop `l..r` per update" is O(q·n) — the diff array collapses the `n` factor.

**🎯 How to recognise it.** "Apply many range increments then report", "flight
bookings", "car pooling / capacity over intervals", "how many intervals cover each
point". LC 1109 (Corporate Flight Bookings), LC 1094 (Car Pooling), LC 370
(Range Addition) are the canonical trio.

**🐛 Bugs & edge cases.**
- Size the diff array `n + 1` so `diff[r+1]` is always in bounds when `r = n-1`.
- Inclusive vs exclusive `r`: if the problem's range is `[l, r)` the cancel goes at
  `diff[r]`, not `diff[r+1]`.
- 2D version exists (a 2D difference array with 4 corner touches) — the natural
  follow-up.

**🎤 How interviewers probe it.**
- *"Thousands of range updates, one final read — cost?"* → O(q + n) with a diff
  array vs O(q·n) naive.
- *"What if reads are interleaved with updates?"* → then a
  [Fenwick tree / segment tree](20-advanced-data-structures.md) with range-update.
- *"2D range increments?"* → 2D difference array, `+v` and `−v` at four corners.

---

## 2D matrices

### Row-major indexing & index ↔ (r, c)

**In one line.** A truly flat row-major grid uses one `IntArray(R*C)`; Kotlin's
common `Array<IntArray>` representation instead uses separately allocated rows.
The same `(r,c)` ↔ flat-index arithmetic still describes the **logical** order.

**🧠 Why it works.** In a flat **row-major** allocation, element `(r, c)` of an
`R × C` matrix sits at physical offset `r * C + c` — skip `r` whole rows, then
move `c` positions. Inverting: `r = idx / C`, `c = idx % C`. With
`Array<IntArray>`, that number is a logical position rather than one physical
address because each row is a separate object. Row-first iteration is still
usually cache-friendlier because each `IntArray` row is contiguous; a flat
`IntArray(R*C)` gives the strongest locality guarantee. The mapping also lets you
**binary search a logically sorted matrix as if it were one sorted array** (see
[search 2D matrix](07-binary-search.md#search-in-a-2d-matrix)).

```kotlin
val R = 3; val C = 4
fun toIndex(r: Int, c: Int) = r * C + c   // (r,c) -> flat
fun toRC(idx: Int) = idx / C to idx % C   // flat -> (r,c)
```

```mermaid
flowchart LR
    A["(r, c)"] -->|"r*C + c"| B["flat idx"]
    B -->|"idx / C, idx % C"| A
```

**🤔 In plain English.**

| Conversion | Formula | Intuition |
|------------|---------|-----------|
| `(r, c)` → idx | `r * C + c` | skip `r` full rows, then `c` |
| idx → `r` | `idx / C` | how many full rows fit |
| idx → `c` | `idx % C` | leftover into the row |

**Numbered steps:**

1. Keep the column count `C`.
2. Flatten `(r,c)` as `r*C+c`.
3. Recover a row with integer division by `C`.
4. Recover a column with remainder modulo `C`.

Example: in a `3×4` matrix, `(2,1)` maps to `2*4+1 = 9`; index `9` maps back to
`(9/4, 9%4) = (2,1)`. A real array-of-rows in Kotlin is not one single flat
allocation, but the formulas still describe logical row-major order. The common
pitfall is dividing/modding by the row count instead of the column count.

### Spiral traversal

**What and when.** Spiral traversal returns matrix elements layer by layer,
clockwise from the outer top-left corner. Use it when the requested order follows
the boundary of the remaining rectangle.

**🧠 Why it works — the shrinking-boundary invariant.** Maintain four walls:
`top, bottom, left, right`. The invariant: **all un-visited cells lie strictly
inside `[top..bottom] × [left..right]`.** Walk the top row L→R then `top++`; right
column T→B then `right--`; bottom row R→L then `bottom--`; left column B→T then
`left++`. After each edge the rectangle shrinks by one line, so the un-visited
region always stays a valid rectangle. The guards `top ≤ bottom` and
`left ≤ right` before the bottom/left passes stop you re-printing a single
remaining row or column.

**Numbered steps:**

1. Read the top edge left → right, then increment `top`.
2. Read the right edge top → bottom, then decrement `right`.
3. If rows remain, read the bottom edge right → left, then decrement `bottom`.
4. If columns remain, read the left edge bottom → top, then increment `left`.
5. Repeat while both boundary intervals are non-empty.

```kotlin
// Spiral Matrix (LC 54)
fun spiralOrder(m: Array<IntArray>): List<Int> {
    if (m.isEmpty()) return emptyList()
    var top = 0; var bottom = m.size - 1
    var left = 0; var right = m[0].size - 1
    val out = ArrayList<Int>(m.size * m[0].size)
    while (top <= bottom && left <= right) {
        for (c in left..right) out.add(m[top][c]); top++
        for (r in top..bottom) out.add(m[r][right]); right--
        if (top <= bottom) { for (c in right downTo left) out.add(m[bottom][c]); bottom-- }
        if (left <= right) { for (r in bottom downTo top) out.add(m[r][left]); left++ }
    }
    return out
}
```

Example: `[[1,2,3],[4,5,6],[7,8,9]]` returns
`[1,2,3,6,9,8,7,4,5]`. After the first four edge passes, the bounds shrink from
`top=0,bottom=2,left=0,right=2` to `top=1,bottom=1,left=1,right=1`; only `5`
remains. Complexity is O(R·C) time and O(1) auxiliary state, excluding output.
An explicit “visited” grid is easier to simulate but wastes O(R·C) space. Missing
the bottom/left guards duplicates cells in a single remaining row or column.

### Rotate-in-place: transpose + reflect = 90°

**In one line.** To rotate an `n × n` image 90° clockwise in place, **transpose**
it (mirror across the main diagonal), then **reverse each row**.

**🧠 Why it works — the composition proof.** Track where cell `(r, c)` must land
under a 90°-clockwise rotation: it goes to `(c, n-1-r)`. Now compose the two cheap
ops. **Transpose** sends `(r, c) → (c, r)`. **Reverse each row** sends
`(r, c) → (r, n-1-c)`. Apply reverse *after* transpose: start at `(r, c)`, transpose
to `(c, r)`, then row-reverse to `(c, n-1-r)`. That's **exactly** the rotation
target `(c, n-1-r)`. Two O(n²) in-place passes with no scratch matrix. (For
counter-clockwise: transpose then reverse each *column*, or reverse rows *then*
transpose.)

```mermaid
flowchart LR
    A["(r, c)"] -->|transpose| B["(c, r)"]
    B -->|reverse row| C["(c, n-1-r)"]
    C --> D["= 90° CW target ✓"]
```

```kotlin
// Rotate Image (LC 48): 90° clockwise, in place.
fun rotate(matrix: Array<IntArray>) {
    val n = matrix.size
    // 1) transpose: swap across the main diagonal (only upper triangle)
    for (r in 0 until n) for (c in r + 1 until n) {
        val t = matrix[r][c]; matrix[r][c] = matrix[c][r]; matrix[c][r] = t
    }
    // 2) reverse each row
    for (r in 0 until n) matrix[r].reverse()
}
```

**🤔 In plain English.**

| Op | Sends `(r,c)` to | Why we chain them |
|----|------------------|-------------------|
| transpose | `(c, r)` | flips across diagonal |
| reverse row | `(r, n-1-c)` | mirrors horizontally |
| both | `(c, n-1-r)` | = one 90° clockwise turn |

**Numbered steps:**

1. Swap `matrix[r][c]` with `matrix[c][r]` only for `c > r`.
2. Reverse every row.
3. Check one coordinate: original `(r,c)` must land at `(c,n-1-r)`.

Example: `[[1,2],[3,4]]` transposes to `[[1,3],[2,4]]`, then row reversal gives
the expected clockwise rotation `[[3,1],[4,2]]`. Copying into a new matrix is a
good baseline and supports non-square input, but uses O(R·C) extra space.

### 2D prefix sums (inclusion–exclusion)

**What and when.** A 2D prefix table answers many immutable rectangle-sum queries
in O(1) after one O(R·C) build.

**🧠 Why it works.** Define `P[r][c]` = sum of the rectangle from `(0,0)` to
`(r-1,c-1)`. Build it with **inclusion–exclusion**:
`P[r+1][c+1] = a[r][c] + P[r][c+1] + P[r+1][c] − P[r][c]` (add the two overlapping
rectangles, subtract the doubly-counted corner). A query for rectangle
`(r1,c1)..(r2,c2)` is the same principle in reverse: take the big rectangle,
subtract the strip above and the strip to the left, and **add back** the top-left
corner you subtracted twice.

**Numbered steps:**

1. Pad `P` with a zero row and zero column.
2. Build each cell from `value + above + left - overlap`.
3. For a query, take the large bottom-right prefix.
4. Subtract the strip above and the strip left.
5. Add back the top-left overlap, which was subtracted twice.

```kotlin
// Range Sum Query 2D - Immutable (LC 304)
class NumMatrix(mat: Array<IntArray>) {
    private val P = Array(mat.size + 1) { LongArray(mat[0].size + 1) }
    init {
        for (r in mat.indices) for (c in mat[0].indices)
            P[r+1][c+1] = mat[r][c] + P[r][c+1] + P[r+1][c] - P[r][c]
    }
    fun sumRegion(r1: Int, c1: Int, r2: Int, c2: Int): Long =
        P[r2+1][c2+1] - P[r1][c2+1] - P[r2+1][c1] + P[r1][c1]
}
```

Example: for `[[1,2],[3,4]]`, the full query `(0,0)..(1,1)` returns `10`; the
right-column query `(0,1)..(1,1)` returns `6`. A direct rectangle scan uses O(1)
extra space but O(height·width) per query. A 2D Fenwick/segment tree is the
alternative when values change. Pitfalls are swapping inclusive/exclusive
coordinates, forgetting the added-back overlap, and constructing `mat[0]` when
empty input is not guaranteed away.

**⏱️ Complexity.** Spiral O(R·C)/O(1) extra. Rotate O(n²)/O(1). 2D prefix build
O(R·C), query **O(1)**, space O(R·C).

**🎯 How to recognise it.** "Rotate the image/matrix in place" → transpose+reflect.
"Sum of arbitrary sub-rectangles, many queries" → 2D prefix. "Traverse in spiral /
layer order" → shrinking boundaries. "Set entire row/col to zero" (LC 73) → use
first row/col as markers for O(1) space.

**🐛 Bugs & edge cases.**
- Transpose only the **upper triangle** (`c` from `r+1`) — looping all cells
  double-swaps back to the original (a very common bug).
- Empty matrix / non-square for rotation (LC 48 guarantees square; general
  rotation needs a new matrix).
- 2D prefix: use the `(R+1)×(C+1)` padded form and `Long` to dodge off-by-one and
  overflow.
- Spiral: the two `if` guards are mandatory for single-row/single-column leftovers.

**🎤 How interviewers probe it.**
- *"Rotate without extra space — prove your steps equal a rotation."* → the
  `(r,c) → (c, n-1-r)` composition above.
- *"Counter-clockwise?"* → transpose + reverse **columns** (or reverse rows then
  transpose).
- *"Millions of sub-rectangle sum queries?"* → 2D prefix, O(1) each.
- *"Set matrix zeroes in O(1) space?"* → encode row/col flags in the first
  row/column.

---

## Kadane's algorithm

### Maximum-sum contiguous subarray, derived as DP

**In one line.** Sweep once, tracking the **best subarray sum ending exactly
here**; the answer is the max of those over all positions.

**🌍 Real-world analogy.** Walking a trail tracking your best "recent hot streak"
of net elevation gain. At each step you decide: *extend* the current streak, or —
if the streak has gone negative and is dragging you down — *abandon it and start
fresh from here*. The best streak you ever held is the answer.

**🧠 Why it works — DP with optimal substructure.** Let `best[i]` = the maximum sum
of a subarray **ending at index `i`** (it must include `a[i]`). Any such subarray
either is just `a[i]` alone, or extends the best subarray ending at `i-1`. So:

```
best[i] = max(a[i], best[i-1] + a[i]) = a[i] + max(0, best[i-1])
```

The invariant is that `best[i]` is *exactly* the best sum ending at `i` — proven by
induction: it's optimal at `i-1`, and any subarray ending at `i` either starts at
`i` or is (best-ending-at-`i-1`) + `a[i]`, and we take the better. The global answer
is `max over i of best[i]`. We only ever need `best[i-1]`, so we collapse the DP
array into one rolling variable → **O(1) space**. That collapse is the "Kadane"
packaging of a plain DP.

```mermaid
flowchart LR
    A["i=2, value=-3<br/>best=-2, ans=1"] --> B{"next value = 4<br/>extend gives 2<br/>restart gives 4"}
    B -->|restart wins| C["i=3<br/>best=4<br/>start new subarray"]
    C --> D["next -1<br/>extend: best=3<br/>ans remains 4"]
    D --> E["next 2<br/>extend: best=5<br/>ans=5"]
    E --> F["next 1<br/>extend: best=6<br/>ans=6"]
```

**🤔 In plain English.**

| Symbol | Meaning |
|--------|---------|
| `best` | best subarray sum **ending at the current index** |
| `ans` | best over *all* indices so far (the final answer) |
| restart | `best[i-1] < 0` → dragging us down → drop it, start at `a[i]` |

**Numbered steps:**

1. Seed `best` and `ans` with the first real element.
2. At each next element, choose between starting here and extending the previous
   best-ending-here subarray.
3. Update the global answer from the new `best`.
4. If indices are required, record the index whenever the restart choice wins.

**Kotlin template.**

```kotlin
// Maximum Subarray (LC 53)
fun maxSubArray(nums: IntArray): Int {
    var best = nums[0]      // best sum ending here (must include current element)
    var ans  = nums[0]      // best overall — seed with a REAL element, not 0
    for (i in 1 until nums.size) {
        best = maxOf(nums[i], best + nums[i])   // extend or restart
        ans  = maxOf(ans, best)
    }
    return ans
}
```

**Handling all-negative arrays.** This is the classic trap. If you seed `ans = 0`
or `best = 0`, an all-negative array like `[-3, -1, -2]` wrongly returns `0` (the
empty subarray). Since the problem wants a **non-empty** subarray, **seed with
`nums[0]`** and let `maxOf(nums[i], …)` keep at least one element. Then `[-3,-1,-2]`
correctly returns `-1`.

**Dry run** on `[-2, 1, -3, 4, -1, 2, 1, -5, 4]`:

| i | a[i] | `best+a[i]` | `best = max(a[i], best+a[i])` | `ans` |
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

**⏱️ Complexity.** Time **O(n)** (one pass). Space **O(1)** (two scalars). Beats
the O(n²) "sum every subarray with a prefix" and the O(n³) triple loop.

**🎯 How to recognise it.** "Maximum/largest sum **contiguous** subarray", "best
stock profit as running gain", "maximum sum circular subarray" (LC 918, needs a
twist). Contiguity + optimise-a-sum + can-restart → Kadane.

**🐛 Bugs & edge cases.**
- **All-negative** → seed with `nums[0]`, not `0` (empty-subarray bug).
- Single element → returns `nums[0]`.
- To **return the indices**, track where `best` restarted (`start = i` when you
  restart) and update `bestStart/bestEnd` when `ans` improves.
- **Overflow** if values are large and near-INT limits — consider `Long` for the
  running sum.
- **Max product** subarray (LC 152) is *not* Kadane-identical: negatives flip
  sign, so track **both** running max and running min.

**🎤 How interviewers probe it.**
- *"What if all numbers are negative?"* → return the least-negative single element;
  seed with `nums[0]` (extremely common check — Amazon/Microsoft).
- *"Return the subarray, not just the sum."* → track restart index.
- *"Circular array?"* → answer is `max(normalKadane, total − minSubarray)`, with an
  all-negative special case.
- *"Maximum **product**?"* → carry running min too (negatives).

---

## String-specific techniques

### Frequency arrays of size 26, anagrams & palindromes

**In one line.** For lowercase-ASCII problems, a **26-slot `IntArray`** indexed by
`c - 'a'` is a perfect O(1) hashmap — faster and simpler than a real `HashMap`.

**🧠 Why it works.** A count of characters is order-independent, so two strings are
**anagrams iff their frequency vectors are equal**. Mapping `'a'..'z'` to `0..25`
via `c - 'a'` (a `Char` minus a `Char` yields an `Int` in Kotlin) gives a dense,
collision-free index — a hashmap with a perfect hash and zero overhead. For
**palindromes**, symmetry means `s[i] == s[n-1-i]` for all `i`; two pointers from
the ends inward verify it in one pass.

These are two related but different scans:

1. **Anagram:** reject unequal lengths; increment counts for `s`; decrement for
   `t`; any negative count means `t` has an unmatched character.
2. **Palindrome:** place pointers at both ends; skip ignored characters; compare
   the normalised pair; move inward.

Examples: `"listen"` and `"silent"` are anagrams, so the expected result is
`true`; `"A man, a plan, a canal: Panama"` is a normalised palindrome, also
`true`. Sorting characters is a simpler anagram alternative at O(n log n);
a `HashMap` supports larger alphabets at O(u) space for `u` distinct symbols.
The 26-slot method is wrong unless the input guarantee really is lowercase
English letters.

```kotlin
// Valid Anagram (LC 242): equal frequency vectors.
fun isAnagram(s: String, t: String): Boolean {
    if (s.length != t.length) return false
    val cnt = IntArray(26)
    for (c in s) cnt[c - 'a']++
    for (c in t) if (--cnt[c - 'a'] < 0) return false   // t has a surplus char
    return true
}

// Valid Palindrome (LC 125): two pointers, skip non-alphanumerics.
fun isPalindrome(s: String): Boolean {
    var i = 0; var j = s.length - 1
    while (i < j) {
        while (i < j && !s[i].isLetterOrDigit()) i++
        while (i < j && !s[j].isLetterOrDigit()) j--
        if (s[i].lowercaseChar() != s[j].lowercaseChar()) return false
        i++; j--
    }
    return true
}
```

> ⚠️ For **Unicode** or full ASCII, 26 slots is wrong — use `IntArray(128)` for
> ASCII. Kotlin `Char` is one UTF-16 code unit, not always one Unicode character;
> for arbitrary code points, iterate `s.codePoints()` and count the resulting
> `Int` values in a `HashMap<Int, Int>`. State your alphabet assumption out loud.

### Expand-around-centre for palindromic substrings

**What and when.** Use centre expansion to find or count contiguous palindromic
substrings when O(n²) time is acceptable.

**🧠 Why it works.** Every palindrome has a centre — either a character (odd
length) or a gap between two characters (even length). There are `2n - 1` centres.
From each centre, expand outward while the mirror characters match; the invariant
is **`s[l..r]` is a palindrome at every step of a given expansion**, so we can grow
it maximally in O(n) and read off its length. Trying all `2n-1` centres gives
**O(n²)** — the standard interview answer for *Longest Palindromic Substring*
(the O(n) Manacher's algorithm exists but is rarely required).

**Numbered steps:**

1. Treat every character as an odd-length centre.
2. Treat every gap after a character as an even-length centre.
3. Expand while both indices are valid and characters match.
4. After expansion fails, convert the exclusive `(l,r)` bounds to length
   `r-l-1`.
5. Keep the longest interval seen.

```kotlin
// Longest Palindromic Substring (LC 5)
fun longestPalindrome(s: String): String {
    if (s.length < 2) return s
    var start = 0; var maxLen = 1
    fun expand(l0: Int, r0: Int) {
        var l = l0; var r = r0
        while (l >= 0 && r < s.length && s[l] == s[r]) { l--; r++ }
        val len = r - l - 1                  // window is (l, r) exclusive after loop
        if (len > maxLen) { maxLen = len; start = l + 1 }
    }
    for (c in s.indices) { expand(c, c); expand(c, c + 1) }  // odd & even centres
    return s.substring(start, start + maxLen)
}
```

Example: for `"babad"`, expanding around the first `a` finds `"bab"`; expanding
around the second `b` finds `"aba"`. Either length-3 result is valid. Dynamic
programming also takes O(n²) time but O(n²) space; Manacher's algorithm is O(n)
but much harder to implement correctly. The usual bugs are checking only odd
centres or returning `s[l..r]` after the loop has already moved one step too far.

### Encode/decode (length-prefixing) and why substring is O(n)

**What and when.** Length-prefixing converts a list of arbitrary strings into one
unambiguous string and back, even when the data contains punctuation or empty
strings.

**🧠 Why length-prefixing works.** To serialise a list of arbitrary strings into
one string (LC 271), you can't use a delimiter — any delimiter could appear in the
data. Instead prefix each string with its **length and a separator**:
`"5#hello5#world"`. Decoding reads a number up to `#`, then takes exactly that many
characters — **unambiguous regardless of content**. This "length-prefix framing" is
how real network protocols avoid delimiter injection.

**Numbered steps:**

1. Encode each item as `length + '#' + data`.
2. During decode, scan digits until `#`.
3. Parse the length.
4. Read exactly that many following characters.
5. Continue from the first character after the payload.

```kotlin
// Encode and Decode Strings (LC 271)
fun encode(strs: List<String>): String {
    val sb = StringBuilder()
    for (s in strs) sb.append(s.length).append('#').append(s)
    return sb.toString()
}
fun decode(s: String): List<String> {
    val res = ArrayList<String>(); var i = 0
    while (i < s.length) {
        var j = i
        while (s[j] != '#') j++            // read the length digits
        val len = s.substring(i, j).toInt()
        res.add(s.substring(j + 1, j + 1 + len))
        i = j + 1 + len
    }
    return res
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

**⏱️ Complexity.** Anagram O(n)/O(1) (26 slots). Palindrome check O(n)/O(1).
Longest palindromic substring O(n²)/O(1). Encode/decode O(total length).

**🎯 How to recognise it.** "lowercase letters" + "count/compare characters" →
size-26 array. "Palindrome" → two pointers or expand-around-centre. "Serialise /
deserialise" → length-prefix framing. "Group anagrams" → sorted-key or 26-count key
(see [hashing](05-hashing.md#grouping-by-a-canonical-key)).

**🐛 Bugs & edge cases.**
- Alphabet assumption: 26 (lowercase) vs 128 (ASCII) vs full Unicode.
- Palindrome with mixed case / non-alphanumeric — normalise first (LC 125).
- Kotlin `Char` arithmetic: `c - 'a'` is `Int`; `'a' + k` is `Char`. Don't mix.
- Empty string and single character are palindromes.
- Even vs odd centres — you must try both.

**🎤 How interviewers probe it.**
- *"Anagram with full Unicode?"* → `HashMap<Int, Int>` on code points, not 26.
- *"Longest palindromic substring faster than O(n²)?"* → Manacher's O(n) (name it;
  rarely required to code).
- *"Why not split on a comma to decode?"* → data may contain commas; length-prefix
  is injection-proof.
- *"Group anagrams — sorted key vs count key?"* → sorted key O(k log k) per word,
  count key O(k); trade simplicity vs speed.

---

## Cyclic sort and the index-as-hash trick

### Numbers in `1..n` belong at index `value − 1`

**In one line.** When an array is a permutation (or near-permutation) of `1..n`,
you can sort it in O(n) by **swapping each value to its home index**, and detect
missing/duplicate numbers as the slots that end up wrong.

**🌍 Real-world analogy.** A coat-check where ticket `k` must hang on hook `k`.
Walk the rack; whenever a coat is on the wrong hook, carry it to its correct hook
and grab whatever was already there. Repeat until the coat in hand belongs where
you're standing. Every coat gets placed with at most one net move.

**🧠 Why it works.** Value `v ∈ 1..n` has a unique **home index `v - 1`**. Sweep
`i` from left; while `a[i]` is not already home (`a[i] != a[a[i]-1]`), swap it to
its home. The invariant: **each successful swap places at least one element at its
final correct index**, and an element never leaves a correct index once placed, so
total swaps ≤ n → **O(n)** despite the inner `while`. After sorting, any index `i`
with `a[i] != i + 1` reveals a missing value (`i+1`) and a duplicate (`a[i]`). This
is the amortised argument again: bounded total work across a nested loop.

```mermaid
flowchart LR
    A["at i: v = a[i]"] --> B{"a[v-1] == v?"}
    B -->|yes: home occupied correctly| C["i++"]
    B -->|no| D["swap a[i], a[v-1]"]
    D --> A
```

**Kotlin template.**

```kotlin
// Cyclic sort a near-permutation of 1..n in place.
fun cyclicSort(a: IntArray) {
    var i = 0
    while (i < a.size) {
        val home = a[i] - 1                          // where a[i] belongs
        if (a[i] in 1..a.size && a[i] != a[home]) {
            val t = a[i]; a[i] = a[home]; a[home] = t // swap it home
        } else i++                                   // already placed (or out of range)
    }
}

// Find All Numbers Disappeared in an Array (LC 448) via cyclic sort:
fun findDisappeared(nums: IntArray): List<Int> {
    cyclicSort(nums)
    return (nums.indices).filter { nums[it] != it + 1 }.map { it + 1 }
}
```

**Numbered cyclic-sort steps:**

1. At index `i`, read value `v` and compute home `v-1`.
2. If `v` is in range and the home contains a different value, swap `v` home.
3. Recheck the same `i`, because a new value arrived there.
4. Otherwise advance `i`.
5. Scan for positions where `a[i] != i+1`.

Example: `[3,1,2]` changes `[3,1,2] → [2,1,3] → [1,2,3]`; the expected sorted
result is `[1,2,3]`. A hash set is simpler and non-destructive but uses O(n)
space. Cyclic sort requires a tight value-to-index range and permission to mutate.

### The negation ("index as hash") trick

An alternative for "which numbers appear" when values are in `1..n`: **use the sign
of `a[|v|-1]` as a visited-bit.** Reading value `v`, negate the element at index
`|v|-1`; if it's *already* negative, `v` is a duplicate. At the end, positive slots
mark missing numbers. This encodes a boolean "seen" set **inside the array itself**
— O(1) extra space, no separate hashset.

```kotlin
// Find All Numbers Disappeared (LC 448) via sign-marking, O(1) space.
fun findDisappearedNumbers(nums: IntArray): List<Int> {
    for (x in nums) {
        val idx = Math.abs(x) - 1
        if (nums[idx] > 0) nums[idx] = -nums[idx]   // mark 'seen'
    }
    val res = ArrayList<Int>()
    for (i in nums.indices) if (nums[i] > 0) res.add(i + 1)  // never marked = missing
    return res
}
```

**Numbered sign-marking steps:**

1. Read `abs(x)` because earlier visits may already have negated the cell.
2. Map value `v` to index `v-1`.
3. Negate that cell if it is positive.
4. After the scan, every positive index `i` represents missing value `i+1`.

Example: `[4,3,2,7,8,2,3,1]` leaves positions for values `5` and `6` positive, so
the expected answer is `[5,6]`. Sign marking does less rearrangement than cyclic
sort, but it destroys signs and cannot represent “seen” by negating zero.

**🤔 In plain English.**

| Technique | Encodes "seen" as | Restores array? | Extra space |
|-----------|-------------------|-----------------|-------------|
| Cyclic sort | element sitting at its home index | **No**—values are rearranged and original order is lost | O(1) |
| Sign marking | negative value at that index | Only after a separate O(n) `abs` cleanup; shown code does not restore | O(1) |

**⏱️ Complexity.** Both **O(n)** time, **O(1)** extra space. The naive hashset
approach is O(n) time but O(n) space — these tricks remove the space.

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
  space" constraint can't use sign-marking — it becomes **Floyd's cycle detection**
  on the value-as-pointer functional graph (a beautiful curveball; see
  [linked lists](10-linked-lists.md#detect-a-cycle--and-prove-where-it-starts)).
- `Math.abs(Int.MIN_VALUE)` overflows — irrelevant here (values are `1..n`) but
  worth knowing.

**🎤 How interviewers probe it.**
- *"O(1) space and don't modify the array?"* → rules out sign-marking → Floyd's
  cycle detection for the single-duplicate case (Google-favourite twist).
- *"Range is `0..n-1` not `1..n`?"* → home index becomes `a[i]` (no `-1`).
- *"Multiple duplicates?"* → sign trick reports each on its second visit.
- *"First **positive** missing when values are arbitrary?"* → LC 41; place only
  `1..n`, ignore the rest.

---

## ⚠ Integer overflow and the `Int` vs `Long` decision

**The trap.** Kotlin `Int` is a 32-bit signed integer: range `−2,147,483,648 …
2,147,483,647` (`Int.MIN_VALUE`/`Int.MAX_VALUE`). **Arithmetic silently wraps
around** on overflow — no exception, just a wrong (often negative) answer. This
bites in three classic places:

1. **Sums of many/large values.** `prefix` sums, subarray sums, "sum of the whole
   array" — 10⁵ elements each up to 10⁹ overflow `Int` (~2.1×10⁹) instantly. **Use
   `Long`.**
2. **Midpoint in binary search.** `(lo + hi) / 2` overflows when `lo + hi >
   Int.MAX_VALUE`. For ordinary non-negative array indices,
   `lo + (hi - lo) / 2` or `(lo + hi) ushr 1` is safe. If endpoints may span the
   full signed `Int` range, widen before subtracting — see
   [binary search](07-binary-search.md#overflow-safe-midpoint).
3. **Products.** `a * b` overflows far sooner than sums (two 10⁵ values overflow).
   Cast to `Long` *before* multiplying: `a.toLong() * b`, not `(a * b).toLong()`
   (the latter overflows first, then widens the garbage).

```kotlin
// ❌ overflows: the multiply happens in Int, THEN the wrong result is widened
val bad: Long = (a * b).toLong()
// ✅ widen a first → the whole multiply is in Long
val good: Long = a.toLong() * b

// Safe even when signed Int endpoints are far apart:
val mid = (lo.toLong() + (hi.toLong() - lo.toLong()) / 2L).toInt()
```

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
| Binary-search midpoint | `Int` but `lo + (hi-lo)/2` | avoid `lo+hi` overflow |
| Factorials, giant products | `BigInteger` / mod | exceeds `Long` too |

**Numbered overflow check:**

1. Estimate the largest sum as `count × maxAbsValue`.
2. Estimate products before writing the expression.
3. Widen an operand **before** multiplication.
4. Use an overflow-safe midpoint for binary search.
5. If even `Long` is too small, choose `BigInteger` or the required modulus.

Example: `100,000` values of `1,000,000,000` can sum to `10¹⁴`; the expected type
is `Long`, not `Int`. `LongArray` costs more memory, so `Int` remains the better
choice for indices and proven-small values. The pitfall is widening after the
overflow has already happened: `(a*b).toLong()` is too late.

**🎤 How interviewers probe it.** *"Constraints say `nums.length ≤ 10⁵`,
`nums[i] ≤ 10⁴` — does your sum fit in an `Int`?"* (10⁵ × 10⁴ = 10⁹, just fits —
but if `nums[i] ≤ 10⁹`, no). Always **do the multiplication `n × maxVal` in your
head** and pick the type accordingly. Stating this unprompted signals seniority.

---

## 📋 Problem set — Arrays & Strings

Ordered easy → hard. ⭐ = must-do (high frequency in big-tech loops). Full
worked solutions for the six most instructive; the rest are triggers to drill.

### 🧩 Worked: 1. Two Sum ⭐

🔗 **[LeetCode 1 · Two Sum](https://leetcode.com/problems/two-sum/)** — *Easy*

**Easy** — the single most common warm-up in existence; sets up hashing.

**Restate.** Given `nums` and a `target`, return the indices of the two numbers
that add to `target` (exactly one solution, can't reuse an index).

**Expected result.** `nums = [2,7,11,15]`, `target = 9` → `[0,1]` (either index
order is acceptable if the contract allows it).

**The trigger.** "Find a **pair** that sums to a target" + "return **indices**"
(so you can't sort freely) → complement lookup in a hashmap.

**Brute force.** Two nested loops testing every pair → **O(n²)** time, O(1) space.

**Key insight.** For each `x`, its partner is `target - x`. If we remember every
number we've already seen (value → index), we can check for the complement in
**O(1)** as we go — one pass.

| Approach | Time | Space | Why choose/reject it |
|---|---:|---:|---|
| Test every pair | O(n²) | O(1) | Safe baseline, too slow for large `n` |
| Sort + two pointers | O(n log n) | depends | Good for values, but original indices require extra bookkeeping |
| One-pass complement map | O(n) average | O(n) | Preserves indices and matches the target bound |

**Algorithm steps.**

1. Scan indices from left to right.
2. Compute `need = target - nums[i]`.
3. Return if `need` is already mapped to an earlier index.
4. Otherwise map the current value to `i`.

```kotlin
fun twoSum(nums: IntArray, target: Int): IntArray {
    val seen = HashMap<Int, Int>()               // value -> index
    for (i in nums.indices) {
        val need = target - nums[i]
        seen[need]?.let { return intArrayOf(it, i) }
        seen[nums[i]] = i                         // record AFTER checking (no reuse)
    }
    return intArrayOf()                            // unreachable per constraints
}
```

**Code walkthrough.** At index `i`, `need` is the only value that can complete the
pair. Looking it up **before** inserting `nums[i]` prevents reusing the same
position. `seen` contains exactly the earlier values and their indices; once a
match appears, both indices are known and the function can return immediately.

**Dry run** on `nums = [2, 7, 11, 15]`, `target = 9`:

| i | nums[i] | need = 9−nums[i] | seen has need? | action |
|---|---------|------------------|----------------|--------|
| 0 | 2 | 7 | no | put {2→0} |
| 1 | 7 | 2 | **yes → 0** | return `[0, 1]` ✓ |

**Complexity.** O(n) time, O(n) space. **Why it works:** the invariant is "`seen`
holds every earlier element"; checking the complement before inserting guarantees
we never pair an element with itself.

**Variants.** Sorted input → [two pointers](06-two-pointers-and-sliding-window.md#opposite-direction-two-pointers),
O(1) space (LC 167). Return values not indices → can sort. Count pairs → frequency
map. 3Sum/4Sum build on this.

---

### 🧩 Worked: 2. Best Time to Buy and Sell Stock ⭐

🔗 **[LeetCode 121 · Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/)** — *Easy*

**Easy** — teaches the "track the best-so-far while sweeping" pattern behind
Kadane.

**Restate.** One buy and one later sell; maximise profit, or `0` if no profit is
possible.

**Expected result.** `[7,1,5,3,6,4]` → `5`, from buying at `1` and selling later
at `6`; `[7,6,4,3,1]` → `0`.

**The trigger.** "Buy before sell", "single pass", "max difference where the
smaller index comes first".

**Brute force.** Every `(buy, sell)` pair → **O(n²)**.

**Key insight.** The best profit selling on day `i` is `price[i] − (min price
before i)`. Track the running minimum; the answer is the max of `price[i] − min`.

| Approach | Time | Space | Why choose/reject it |
|---|---:|---:|---|
| Try every buy/sell pair | O(n²) | O(1) | Correct baseline |
| Sort prices | O(n log n) | varies | Wrong: sorting destroys “buy before sell” |
| Running minimum | O(n) | O(1) | Retains order and keeps exactly the needed history |

**Algorithm steps.**

1. Start with no known cheap buy (`minSoFar = Int.MAX_VALUE`) and profit `0`.
2. For each day, update the cheapest price seen so far.
3. Treat today as the sell day and compare its profit with `best`.
4. Return `best`; it remains `0` when no profitable trade exists.

```kotlin
fun maxProfit(prices: IntArray): Int {
    var minSoFar = Int.MAX_VALUE
    var best = 0
    for (p in prices) {
        minSoFar = minOf(minSoFar, p)      // cheapest buy up to today
        best = maxOf(best, p - minSoFar)   // best if we sell today
    }
    return best
}
```

**Code walkthrough.** `minSoFar` summarises every legal buy day up to the current
position; no earlier price other than the minimum can produce a better sale
today. `best` is updated only after that summary is current, so it always means
the best completed transaction in the scanned prefix. Starting `best` at `0`
implements the “do not trade if every profit is negative” rule.

**Dry run** on `[7, 1, 5, 3, 6, 4]`:

| p | minSoFar | p − min | best |
|---|----------|---------|------|
| 7 | 7 | 0 | 0 |
| 1 | 1 | 0 | 0 |
| 5 | 1 | 4 | 4 |
| 3 | 1 | 2 | 4 |
| 6 | 1 | 5 | **5** |
| 4 | 1 | 3 | 5 |

Answer **5** (buy @1, sell @6). ✓

**Complexity.** O(n)/O(1). **Why:** invariant — `minSoFar` is the cheapest buy in
`prices[0..i]`, so `p − minSoFar` is the best sale ending today; the max over days
is optimal.

**Variants.** Unlimited transactions (LC 122) → greedy sum of positive deltas.
At most k transactions (LC 188) → DP. With cooldown (LC 309) → state machine DP.

---

### 🧩 Worked: 3. Product of Array Except Self ⭐

🔗 **[LeetCode 238 · Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/)** — *Medium*

**Medium** — the canonical "prefix *and* suffix" problem; and "no division".

**Restate.** Return `out[i]` = product of all elements **except** `nums[i]`, without
using division, in O(n).

**Expected result.** `[1,2,3,4]` → `[24,12,8,6]`; `[1,2,0,4]` →
`[0,0,8,0]`.

**The trigger.** "Product/sum of everything except me" + "no division" → prefix
from the left × suffix from the right.

**Brute force.** For each `i`, multiply all others → **O(n²)**. Division approach is
O(n) but **breaks on a zero** and is banned here.

**Key insight.** `out[i] = (product of everything left of i) × (product of
everything right of i)`. Compute the left products in one pass, then fold in the
right products in a second pass using a running variable → **O(1) extra space**
(output array doesn't count).

| Approach | Time | Extra space | Why choose/reject it |
|---|---:|---:|---|
| Multiply all other elements for each `i` | O(n²) | O(1) | Correct baseline |
| Divide total product by `nums[i]` | O(n) | O(1) | Banned and fails around zeros without case analysis |
| Left products + rolling right product | O(n) | O(1) excluding output | Handles zeros naturally and satisfies the contract |

**Algorithm steps.**

1. Fill `out[i]` with the product strictly left of `i`.
2. Set `right = 1`, the empty product to the right of the last element.
3. Sweep right → left, multiply `out[i]` by `right`.
4. Include `nums[i]` in `right` before moving to `i-1`.

```kotlin
fun productExceptSelf(nums: IntArray): IntArray {
    val n = nums.size
    if (n == 0) return IntArray(0)
    val out = IntArray(n)
    out[0] = 1
    for (i in 1 until n) out[i] = out[i - 1] * nums[i - 1]  // left product
    var right = 1
    for (i in n - 1 downTo 0) {                             // fold in right product
        out[i] = out[i] * right
        right *= nums[i]
    }
    return out
}
```

**Code walkthrough.** After the first pass, `out[i]` contains only the product to
the **left** of `i`; `out[0] = 1` represents an empty product. During the reverse
pass, `right` is the product strictly to the right of `i`. Multiplying the two
completes `out[i]`, then `right *= nums[i]` prepares the state for `i-1`.

**Dry run** on `[1, 2, 3, 4]`:

| Phase | i=0 | i=1 | i=2 | i=3 |
|-------|-----|-----|-----|-----|
| after left pass | 1 | 1 | 2 | 6 |
| `right` before processing this `i` | 24 | 12 | 4 | 1 |
| final `out` | 24 | 12 | 8 | 6 |

Right pass (i: 3→0), `right` starts 1: `out[3]=6·1=6, right=4`; `out[2]=2·4=8,
right=12`; `out[1]=1·12=12, right=24`; `out[0]=1·24=24`. Answer `[24,12,8,6]`. ✓

**Complexity.** O(n) time, O(1) extra space (excluding output). **Why:** each `out[i]`
is exactly (left product)×(right product), computed by two directional sweeps.

**Variants.** With division (LC allows discussing) → handle zeros carefully.
Sum-except-self → `total − nums[i]`. 2D version. **Overflow** → the products can
exceed `Int` for large inputs; the problem constrains them to fit, but flag it.

---

### 🧩 Worked: 4. Maximum Subarray (Kadane) ⭐

🔗 **[LeetCode 53 · Maximum Subarray](https://leetcode.com/problems/maximum-subarray/)** — *Medium*

**Medium** — see the [full derivation above](#kadanes-algorithm). The interview
gold is (a) recognising it as DP and (b) the all-negative seed.

**Restate.** Largest sum of a non-empty contiguous subarray.

**Expected result.** `[-2,1,-3,4,-1,2,1,-5,4]` → `6`, produced by
`[4,-1,2,1]`; `[-3,-1,-2]` → `-1`.

**Brute force.** All subarrays via prefix sums → **O(n²)**.

**Key insight.** `best[i] = max(nums[i], best[i-1] + nums[i])`; answer = max over
`i`. Collapse to O(1) space.

| Approach | Time | Space | Why choose/reject it |
|---|---:|---:|---|
| Re-sum every subarray | O(n³) | O(1) | Simplest baseline but repeats sums |
| Prefix sum + all `(l,r)` pairs | O(n²) | O(n) | Removes re-summing, still enumerates every range |
| Kadane rolling DP | O(n) | O(1) | Keeps only the best extendable suffix |

**Algorithm steps.**

1. Seed `best` and `ans` with `nums[0]`.
2. For each later value, restart at it or extend the previous best-ending sum.
3. Update the global answer.
4. Return `ans`.

```kotlin
fun maxSubArray(nums: IntArray): Int {
    var best = nums[0]; var ans = nums[0]
    for (i in 1 until nums.size) {
        best = maxOf(nums[i], best + nums[i])
        ans = maxOf(ans, best)
    }
    return ans
}
```

**Code/state walkthrough.** `best` is not the best answer so far; it is the best
sum that **must end at the current index**, so it remains extendable. `ans` is the
best completed answer anywhere in the prefix. When the scan reaches `4` after a
running `best = -2`, restart (`4 > -2 + 4`); the next values change `best`
`4 → 3 → 5 → 6`, and `ans` follows `4 → 4 → 5 → 6`.

**Complexity.** O(n)/O(1). **Why:** `best` is provably the max sum ending at `i`
(optimal substructure); the global max of those is the answer. Dry run is
[in the Kadane section](#kadanes-algorithm).

**Variants.** Circular (LC 918): `max(kadane, total − minKadane)` with all-negative
guard. Return indices → track restart. Max **product** (LC 152) → keep min and max.

---

### 🧩 Worked: 5. Rotate Image ⭐

🔗 **[LeetCode 48 · Rotate Image](https://leetcode.com/problems/rotate-image/)** — *Medium*

**Medium** — the transpose+reflect proof is a favourite "explain why it works".

**Restate.** Rotate an `n × n` matrix 90° clockwise **in place**.

**Expected result.** `[[1,2,3],[4,5,6],[7,8,9]]` →
`[[7,4,1],[8,5,2],[9,6,3]]`.

**The trigger.** "In place" + "square matrix" + "rotate" → transpose then reverse
rows.

**Brute force.** Copy into a new matrix mapping `(r,c) → (c, n-1-r)` → O(n²) time
**and space**.

**Key insight.** [Proved above](#rotate-in-place-transpose--reflect--90): transpose
(`(r,c)→(c,r)`) then reverse each row (`(r,c)→(r,n-1-c)`) composes to
`(r,c)→(c,n-1-r)` — the rotation — using O(1) extra space.

| Approach | Time | Extra space | Why choose/reject it |
|---|---:|---:|---|
| Write into a new matrix | O(n²) | O(n²) | Easiest mapping, violates “in place” |
| Rotate layer-by-layer in 4-way swaps | O(n²) | O(1) | Valid, but index arithmetic is easier to get wrong |
| Transpose + reverse rows | O(n²) | O(1) | Two simple, provable transformations |

**Algorithm steps.**

1. Transpose by swapping only cells above the diagonal with their mirror.
2. Reverse every row.
3. Return nothing because the input matrix now holds the answer.

```kotlin
fun rotate(matrix: Array<IntArray>) {
    val n = matrix.size
    for (r in 0 until n) for (c in r + 1 until n) {   // upper triangle only!
        val t = matrix[r][c]; matrix[r][c] = matrix[c][r]; matrix[c][r] = t
    }
    for (r in 0 until n) matrix[r].reverse()
}
```

**Code walkthrough.** The transpose loop visits only `c > r`; visiting both
triangles would swap each pair twice and undo the work. After transpose, each
original row has become a column. Reversing every row moves that column to its
clockwise destination. No extra matrix is allocated; the temporary scalar handles
one symmetric pair at a time.

**Dry run** on `[[1,2,3],[4,5,6],[7,8,9]]`:

| Stage | Matrix |
|-------|--------|
| start | `1 2 3 / 4 5 6 / 7 8 9` |
| transpose | `1 4 7 / 2 5 8 / 3 6 9` |
| reverse rows | `7 4 1 / 8 5 2 / 9 6 3` ✓ |

**Complexity.** O(n²) time, O(1) space. **Why:** the two involutions compose to the
rotation permutation.

**Variants.** Counter-clockwise → transpose + reverse **columns**. 180° → reverse
rows + reverse each row (or rotate 90° twice). Non-square → must allocate.

---

### 🧩 Worked: 6. Subarray Sum Equals K ⭐

🔗 **[LeetCode 560 · Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/)** — *Medium*

**Medium** — the prefix-sum + hashmap pattern that generalises to dozens of
problems and works with negatives.

**Restate.** Count contiguous subarrays whose sum equals `k` (values may be
negative).

**Expected result.** `[1,1,1]`, `k = 2` → `2`; `[1,-1,1]`, `k = 1` → `3`.

**The trigger.** "Count subarrays with sum = k" + **negatives allowed** → prefix
sum + hashmap (sliding window would be wrong here).

**Brute force.** All subarrays with running sums → **O(n²)**.

**Key insight.** `sum(l..r) = k` ⇔ `prefix[r+1] − prefix[l] = k` ⇔
`prefix[l] = prefix[r+1] − k`. Sweep the running prefix; count how many earlier
prefixes equal `running − k` using a frequency map seeded with `{0: 1}`.

| Approach | Time | Space | Why choose/reject it |
|---|---:|---:|---|
| Enumerate all starts/ends with a running sum | O(n²) | O(1) | Correct baseline |
| Variable sliding window | O(n) | O(1) | **Wrong with negatives**: expanding can decrease the sum |
| Prefix-frequency map | O(n) average | O(n) | Counts every valid earlier boundary, including duplicates |

**Algorithm steps.**

1. Seed frequency `0 → 1`.
2. Extend the running prefix with the current value.
3. Add the number of earlier prefixes equal to `running-k`.
4. Record the current prefix for future endpoints.

```kotlin
fun subarraySum(nums: IntArray, k: Int): Long {
    val freq = HashMap<Long, Int>().apply { put(0L, 1) }
    var running = 0L; var count = 0L
    for (x in nums) {
        running += x
        count += freq.getOrDefault(running - k, 0)
        freq.merge(running, 1, Int::plus)
    }
    return count
}
```

**Code walkthrough.** `running` is the prefix sum through the current element.
Every earlier prefix equal to `running-k` defines a different valid start, so
`count` increases by a **frequency**, not a boolean. Only after counting do we add
the current prefix to `freq`; this preserves the interpretation “earlier cut
positions” and avoids accidentally counting an empty subarray when `k = 0`.

**Dry run** on `[1, 1, 1]`, `k = 2`:

| x | running | need=running−k | count += freq[need] | freq after |
|---|---------|----------------|---------------------|------------|
| — | 0 | — | — | {0:1} |
| 1 | 1 | −1 | +0 | {0:1, 1:1} |
| 1 | 2 | 0 | **+1** (freq[0]=1) | {0:1,1:1,2:1} |
| 1 | 3 | 1 | **+1** (freq[1]=1) | {…,3:1} |

Answer **2** (`[1,1]` twice). ✓

**Complexity.** O(n) time, O(n) space. **Why:** the map turns "how many earlier
prefixes hit this value" into O(1); the `{0:1}` seed accounts for subarrays
starting at index 0.

**Variants.** Subarray sum divisible by k (LC 974) → key on `((prefix%k)+k)%k`.
Longest subarray with sum k (LC 325) → store the **first** index per prefix.
Binary array, equal 0s/1s (LC 525) → map 0→−1, find sum-0 subarray.

---

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| ⭐ | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) (217) | Easy | "any repeats?" | hashset membership | O(n)/O(n) |
| ⭐ | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) (242) | Easy | "rearrangement?" | size-26 frequency vector equality | O(n)/O(1) |
| ⭐ | [Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) (125) | Easy | "reads same both ways" | two pointers, skip non-alnum | O(n)/O(1) |
| ⭐ | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) (283) | Easy | "shift, keep order, in place" | write-pointer stable partition | O(n)/O(1) |
| ⭐ | Remove Duplicates Sorted Array (26) | Easy | "in place, sorted, unique" | write-pointer vs last kept | O(n)/O(1) |
| ⭐ | [Merge Sorted Array](https://leetcode.com/problems/merge-sorted-array/) (88) | Easy | "merge in place into A" | fill from the **back** (biggest first) | O(m+n)/O(1) |
| ⭐ | [Rotate Array](https://leetcode.com/problems/rotate-array/) (189) | Medium | "cyclic shift, O(1) space" | three-reversal trick | O(n)/O(1) |
| ⭐ | [Sort Colors](https://leetcode.com/problems/sort-colors/) (75) | Medium | "3 values, one pass, in place" | Dutch-flag 3-way partition | O(n)/O(1) |
| ⭐ | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) (49) | Medium | "bucket rearrangements" | sorted key: O(n·k log k); fixed-26 count key: O(n·k) | O(nk) stored characters/keys |
| | [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) (73) | Medium | "zero rows/cols, O(1) space" | first row/col as marker flags | O(RC)/O(1) |
| ⭐ | [Maximum Product Subarray](https://leetcode.com/problems/maximum-product-subarray/) (152) | Medium | "contiguous product" | track running **max and min** (sign flips) | O(n)/O(1) |
| ⭐ | Find All Numbers Disappeared (448) | Easy | "1..n, find missing, O(1) space" | cyclic sort / sign marking | O(n)/O(1) |
| ⭐ | [Find the Duplicate Number](https://leetcode.com/problems/find-the-duplicate-number/) (287) | Medium | "1..n, one dup, no mutate, O(1)" | Floyd cycle detection on value-graph | O(n)/O(1) |
| | [First Missing Positive](https://leetcode.com/problems/first-missing-positive/) (41) | Hard | "smallest absent positive, O(1)" | cyclic sort, ignore out-of-range | O(n)/O(1) |

> 💡 **Pattern radar.** Whenever you see **"in place / O(1) space"** on an array,
> your first three guesses should be **write-pointer**, **two pointers**, or
> **cyclic sort / sign-marking**. Whenever you see **"sum/count of subarrays"**,
> guess **prefix sums** (+ hashmap if negatives). Whenever you see **"1..n"**, guess
> **index-as-hash**.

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [03 · Complexity Analysis](03-complexity-analysis.md) | [README](README.md) | [05 · Hashing](05-hashing.md) |
