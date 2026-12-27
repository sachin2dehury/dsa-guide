# 25 · The Kotlin Interview Toolkit

> The part of Kotlin that a problem solver needs: arrays, the six containers, text, numbers, and
> reading input. For each, the calls, what they cost, and the mistakes that compile and still give a
> wrong answer.

You know Kotlin from writing apps. Solving problems uses a different corner of it. In an app you
rarely care whether a list stores numbers or references to numbers; in a loop that runs ten million
times you do. In an app the IDE completes `removeFirst`; in an interview editor nothing does. And
some lines look harmless and are not: `-7 % 3` is −1, `sum()` of three large numbers can be
negative, and two arrays with the same content are not equal.

**First reading:** the [first program](#a-first-program), sections 2 to 5, section 8, and
[reading input](#reading-input-and-writing-output). That is enough for chapters 04 to 16. **Come back
for** section 6 with [chapter 20](20-advanced-data-structures.md), section 11 when a solution is too
slow, and section 12 as a last look before an interview. Section 1 answers whether you should use
Kotlin in the interview at all.

**Java:** most sections have a column with the Java name, in case an editor offers no Kotlin.

**In this chapter:**
[A first program](#a-first-program) ·
[Should you use Kotlin?](#1-should-you-use-kotlin-in-the-interview) ·
[Arrays](#2-arrays) ·
[Collections](#3-collections) ·
[Deque / Stack / Queue](#4-deque--stack--queue) ·
[PriorityQueue](#5-priorityqueue) ·
[TreeMap / TreeSet](#6-treemap--treeset) ·
[Strings & chars](#7-strings--chars) ·
[Reading input](#reading-input-and-writing-output) ·
[Numbers, overflow, modulo, bits](#8-numbers-overflow-modulo-and-bits) ·
[Nullability discipline](#9-nullability-discipline-in-algorithm-code) ·
[Time-saving idioms](#10-kotlin-idioms-that-save-interview-time) ·
[JVM performance traps](#11-jvm-performance-traps-that-cause-tle) ·
[Choosing a container](#choosing-a-container) ·
[The one-page recall table](#12-one-page-api-recall--java-bridge) ·
[Check yourself](#check-yourself) ·
[Problem index](#-problem-index)

---

## A first program

A help desk writes down the number of the customer for each call, in order: `7, 3, 7, 9, 3, 7`. The
manager has four questions. Each needs a different container, and together they show most of what this
chapter is about.

```kotlin
import java.util.PriorityQueue

fun main() {
    val calls = intArrayOf(7, 3, 7, 9, 3, 7)

    // 1. How many different customers?  -> a set remembers what was there
    val customers = HashSet<Int>()
    for (customer in calls) customers.add(customer)
    println(customers.size)                                  // 3

    // 2. How often did each of them call?  -> a map from customer to count
    val counts = HashMap<Int, Int>()
    for (customer in calls) counts[customer] = (counts[customer] ?: 0) + 1
    println(counts[7])                                       // 3

    // 3. In which order do they get called back, first come first served?  -> a queue
    val waiting = ArrayDeque<Int>()
    for (customer in calls) waiting.addLast(customer)
    println(waiting.removeFirst())                           // 7

    // 4. Who called most often?  -> a heap that puts the largest count on top
    val byCount = PriorityQueue<Int>(compareByDescending<Int> { counts.getValue(it) })
    byCount.addAll(counts.keys)
    println(byCount.poll())                                  // 7
}
```

Three lines deserve a second look. `counts[customer]` gives back `null` when the customer is not in
the map yet, so its type is `Int?`, "an `Int` or nothing"; `?: 0` says what to use in that case.
`ArrayDeque` is a list that is fast at both ends; for a queue you add at one and take from the
other. And `PriorityQueue` comes from Java, puts the *smallest* on top unless you say otherwise, and is
the only one here that needs an import.

**What they cost.** Each step on the set, the map and the queue is O(1) on average, so those parts are O(n). Putting `d` different
customers into the heap costs O(d log d); for a single winner, one pass over the map would do. The memory behind the containers
differs a lot. For a million numbers,
measured for this chapter on one laptop (OpenJDK 21, December 2026; your numbers will differ):

| Container with 1,000,000 `Int`s | Memory | Why |
|---|---:|---|
| `IntArray` | 4 MB | 4 bytes for each number, side by side |
| `ArrayList<Int>`, `ArrayDeque<Int>`, `PriorityQueue<Int>` | 20 MB | a 4-byte reference and a 16-byte object for each number |
| `HashSet<Int>` | 56 MB | plus an entry object and a table |
| `TreeMap<Int, Int>` | 72 MB | an entry with links to parent and children, and an object for the key and one for the value |
| `HashMap<Int, Int>` | 72 MB | the same two objects, a smaller entry, and a table |

(Measured with Java's simplest memory manager, `-XX:+UseSerialGC`. The usual one reserves large arrays in whole blocks, so the two hash containers can show a few MB more.)

A collection such as `List<Int>` cannot hold plain numbers, so each number is wrapped in a small object.
That wrapping is called **boxing**. It is why this guide uses `IntArray` for numbers whenever the size is
known, and it matters for speed too: counting a million values below a million took 1.4 ms with an
`IntArray` as the table and 107 ms with a `HashMap`.

For a few thousand elements none of this matters. Then choose what is easiest to read.

---

## 1. Should you use Kotlin in the interview?

**Short answer: often yes, but verify the platform and keep enough Java in your
back pocket to switch.** Language lists, runtime versions, and whether code can
execute vary by company, team, and round.

### Where Kotlin works

| Platform / setting | Kotlin? | Notes |
|---|---|---|
| **LeetCode** | ✅ Yes | Full Kotlin support; the definitions are given in Kotlin. |
| **HackerRank** | ✅ Usually | Kotlin is a selectable language for most question types. |
| **CoderPad** | ✅ Yes | Kotlin is supported; enabled languages and runtime versions depend on the interview configuration. |
| **CodeSignal** | ✅ Usually | Kotlin available in general coding assessments. |
| **Company-internal editors** | ⚠️ Verify | Language choices and run support can differ between a screen, onsite, and specialised round. |
| **Online assessments** | ⚠️ Verify | The assessment vendor may support Kotlin while a particular test enables only a subset of languages. |
| **Other company loops** | ⚠️ Verify | Policies vary by team and can change; get the allowed-language list for your exact round. |
| **Whiteboard-only rounds** | ⚠️ You're the compiler | No autocomplete, no run. This is where API recall (this chapter) decides the outcome. |

> ⚠️ **Always ask your recruiter** which language the platform supports for *your*
> loop, and whether the editor **runs code or not**. Round type varies by team,
> level, and year. A "yes, Kotlin is fine" for the phone screen does not guarantee
> the onsite editor can execute it.

### The pragmatic advice

- **Use Kotlin if you think in Kotlin.** Fluency beats familiarity under stress. The
  wins are real: `IntArray` with no boxing, `ArrayDeque` in the stdlib, destructuring,
  `data class` for free map keys, and terse collection ops.
- **Know enough Java to translate on demand.** Kotlin → Java is mechanical. The only
  things that bite are covered in the **Java-equivalent** columns throughout this
  chapter. If a platform lists Java but not Kotlin, you translate in your head.
- **Rehearse for the no-autocomplete, no-compiler reality.** In a whiteboard or a
  no-run editor, nothing catches a typo'd method name or a wrong comparator. Practise
  writing the [templates](26-templates.md) from memory, on paper, until the API is
  muscle memory. That is the entire point of this chapter.
- **Don't fight the platform.** If the editor only offers Java/C++/Python, switch
  without ego. Losing five minutes to a language argument is a worse signal than a
  clean Java solution.

```mermaid
flowchart TD
    Scheduled["Interview scheduled"] --> Supported{"Recruiter confirms<br/>Kotlin on the platform?"}
    Supported -->|Yes, and it runs code| RunKotlin["Use Kotlin.<br/>Lean on stdlib."]
    Supported -->|Yes, but no-run editor| Rehearse["Use Kotlin, but<br/>be your own compiler:<br/>rehearse APIs"]
    Supported -->|No / unsure| KnowJava{"Comfortable in Java?"}
    KnowJava -->|Yes| WriteJava["Write Java.<br/>Mechanical translation."]
    KnowJava -->|No| Fallback["Push recruiter for a<br/>supported language;<br/>fall back to Python"]
```

> 💡 The rest of this chapter assumes Kotlin and calls out the **`// Java note:`**
> only where the API genuinely differs in a way that costs you time.

---

## 2. Arrays

### `IntArray` vs `Array<Int>` — the boxing tax

**Prefer `IntArray`/`LongArray` for large primitive numeric data and hot loops.**
`Array<Int>` stores **boxed** `Integer` values; `IntArray` is a primitive `int[]`.
**Boxing** (autoboxing when the compiler inserts it) wraps a primitive in a
heap object — a primitive vs reference-type choice.

Use a boxed list/array when an object API requires it, nullable elements matter,
or the input is small and clarity beats constants.

| | `IntArray` | `Array<Int>` |
|---|---|---|
| Backing store | primitive `int[]` | `Integer[]` (boxed) |
| Storage shape | 4-byte payload per element | reference per slot plus boxed-object storage or a cached wrapper |
| Cache behaviour | contiguous, cache-friendly | pointer-chasing, cache-hostile |
| Practical cost | baseline | more memory/allocation; slowdown is workload- and **Java Virtual Machine (JVM)**-dependent |
| Null possible? | no | yes (`Array<Int?>`) |

The boxing is *silent*: both choices keep an O(n) scan O(n), but boxed values use
more memory and indirection. **Reach for `IntArray`, `LongArray`, `BooleanArray`,
`CharArray`, and `DoubleArray` by default** when the data is primitive.

```kotlin
fun main() {
    val size = 4
    val numbers = IntArray(size)        // [0, 0, 0, 0]
    val indices = IntArray(size) { it } // [0, 1, 2, 3]  (init lambda, index = it)
    val values = intArrayOf(3, 1, 2)     // literal
    val cachedResults = IntArray(size) { -1 } // [-1, -1, -1, -1] (cache/distance sentinel)
}
```

**State/cost example:** `intArrayOf(3,1,2)` stores three primitive values.
Reading or writing `numbers[index]` is O(1); creating either array is O(n). Converting with
`numbers.toTypedArray()` allocates and boxes every element—O(n) time and space.

### 2-D arrays — and the trap

```kotlin
fun main() {
    val rowCount = 3
    val colCount = 4
    val grid = Array(rowCount) { IntArray(colCount) } // ✅ 3×4 ints, each row its own array
    val cachedResults = Array(rowCount) { IntArray(colCount) { -1 } } // ✅ 3×4, filled with -1
}
```

⚠️ **Two classic traps:**

```kotlin
fun main() {
    val rowCount = 3
    val colCount = 4
    // TRAP 1 — boxed + nullable. Compiles, but the type is Array<Array<Int?>>:
    val bad = Array(rowCount) { arrayOfNulls<Int>(colCount) } // every cell is a boxed Int?

    // TRAP 2 — aliased rows. All rows are the SAME array:
    val row = IntArray(colCount)
    val aliased = Array(rowCount) { row } // writing aliased[0][0] changes every row
}
```

The lambda form `Array(rowCount) { IntArray(colCount) }` is correct precisely because the lambda
**runs once per row**, allocating a fresh row each time. `arrayOfNulls<Int>(colCount)` gives
you boxed, nullable cells you then fight the type system to use — pick `IntArray(colCount)`.

> 💡 Debugging a 2-D array: `grid.contentDeepToString()`. For 1-D:
> `numbers.contentToString()`. Never `numbers.toString()` — that prints the object identity hash.

### The array API you actually use

Lookup of the calls that show up on a whiteboard. Half-open ranges
(`[start, end)`) are the default; `sort()` mutates and returns `Unit`;
`sortedArray()` copies; `sum()` can overflow `Int`; `max()` throws on empty.

| Call | Result | Java equivalent |
|---|---|---|
| `numbers.size` | length (`Int`) | `numbers.length` |
| `numbers.indices` | `0 until numbers.size` (`IntRange`) | `for (index = 0; index < numbers.length; index++)` |
| `numbers.lastIndex` | `numbers.size - 1` | `numbers.length - 1` |
| `numbers.copyOf()` | full copy | `Arrays.copyOf(numbers, numbers.length)` |
| `numbers.copyOf(newSize)` | resized copy (pads/truncates) | `Arrays.copyOf(numbers, newSize)` |
| `numbers.copyOfRange(start, end)` | copy of `[start, end)` | `Arrays.copyOfRange(numbers, start, end)` |
| `numbers.fill(value)` | set every element to `value` (in place) | `Arrays.fill(numbers, value)` |
| `numbers.fill(value, start, end)` | fill `[start, end)` | `Arrays.fill(numbers, start, end, value)` |
| `numbers.sort()` | in-place **ascending** | `Arrays.sort(numbers)` |
| `numbers.sort(start, end)` | in-place sort of `[start, end)` | `Arrays.sort(numbers, start, end)` |
| `numbers.sortedArray()` | sorted **copy** (leaves `numbers` alone) | manual copy + `sort` |
| `numbers.reversedArray()` | reversed copy | manual |
| `numbers.reverse()` | in-place reverse | `Collections.reverse` (on a List) |
| `numbers.withIndex()` | `(index, value)` pairs | manual index |
| `numbers.sum()` | sum as `Int` (⚠️ can overflow) | manual loop |
| `numbers.average()` | `Double` (NaN if empty) | manual |
| `numbers.max()` / `numbers.min()` | element (⚠️ throws on empty) | manual |
| `numbers.maxOrNull()` / `numbers.minOrNull()` | element or `null` | `Arrays.stream(numbers).max()` |
| `numbers.contentEquals(other)` | element-wise equality | `Arrays.equals(numbers, other)` |
| `numbers.contentToString()` | `"[1, 2, 3]"` for debugging | `Arrays.toString(numbers)` |
| `numbers.toTypedArray()` | `IntArray` → `Array<Int>` | boxing conversion |
| `list.toIntArray()` | `List<Int>` → `IntArray` | unboxing conversion |

> 💡 **Key array pitfalls to memorise:**
> - **`sort()` vs `sortedArray()`:** `sort()` mutates in place and returns `Unit`; `sortedArray()` returns a new array. Writing `val result = numbers.sort()` gives you `Unit`, not a sorted array — a genuine time-waster.
> - **`max()` availability:** in Kotlin 1.4–1.6 the non-null `max()`/`min()` were **deprecated** in favour of `maxOrNull()`/`minOrNull()`; 1.7+ reintroduced `max()` (now throwing `NoSuchElementException` on empty). **Prefer `maxOrNull()`** — it's version-stable and forces you to handle the empty case.
> - **Primitive-array sorting is not a stable sort:** equal keys need not keep their input order (irrelevant when equal primitive values are indistinguishable). On the JVM it delegates to the JDK's primitive array sort; do not make correctness depend on a particular internal algorithm. Object/list sorting preserves equal-key order on supported JVM implementations. See [sorting](08-sorting-and-intervals.md).
> - **No in-place comparator sort for primitive arrays:** `IntArray.sort()` only does natural order. To sort by a custom key, either sort an `Array<Int>` / `List<Int>` (`sortedWith(comparator)`), or sort indices. `Array<IntArray>` *can* be sorted with a comparator (`intervals.sortBy { it[0] }`) because it's an object array.

**Array operations as a beginner contract:**

1. Start with `numbers = [4,1,3,2]`.
2. `val middle = numbers.copyOfRange(1,3)` creates `[1,3]`; the end index is excluded.
3. `numbers.fill(9,0,2)` mutates `numbers` to `[9,9,3,2]`.
4. `val sortedCopy = numbers.sortedArray()` returns `[2,3,9,9]`; `numbers` stays unchanged.
5. `numbers.sort()` then mutates `numbers` to `[2,3,9,9]`.

Copies/fills cost O(n) over the affected size; sorting costs O(n log n) in the
usual complexity model. Invalid ranges throw. `numbers == other` compares array identity
(referential equality), while `numbers.contentEquals(other)` compares elements
(structural equality).

> 📖 **Go deeper:** [Kotlin · Arrays](https://kotlinlang.org/docs/arrays.html) ·
> [sorting chapter](08-sorting-and-intervals.md)

---

## 3. Collections

### Construction cheat-sheet

| You want | Kotlin | Java equivalent |
|---|---|---|
| Read-only list | `listOf(1, 2, 3)` | `List.of(...)` |
| Growable list | `mutableListOf<Int>()` / `ArrayList()` | `new ArrayList<>()` |
| Build then freeze | `buildList { add(1); add(2) }` | manual |
| Fixed-value list | `MutableList(size) { 0 }` | manual |
| Hash set | `hashSetOf<Int>()` / `HashSet()` | `new HashSet<>()` |
| Insertion-ordered set | `linkedSetOf<Int>()` / `LinkedHashSet()` | `new LinkedHashSet<>()` |
| Hash map | `hashMapOf<Int, Int>()` / `HashMap()` | `new HashMap<>()` |
| Insertion-ordered map | `LinkedHashMap()` | `new LinkedHashMap<>()` |
| General mutable map | `mutableMapOf<Int, Int>()` | `new LinkedHashMap<>()` |

> 💡 On Kotlin/JVM, `mutableListOf()` and `mutableMapOf()` commonly use
> `ArrayList` and `LinkedHashMap`, but do not make correctness depend on an
> implementation detail. Use `ArrayList()`, `HashMap()`, or `LinkedHashMap()`
> explicitly when capacity or iteration order is part of the decision.
> `listOf` returns a read-only `List` interface, not a promise of deep
> immutability: contained objects can still be mutable.

### Map power-tools (this is where interviews are won)

```kotlin
fun main() {
    val text = "aba"
    // Four alternatives — choose one; do not run all four on the same map.
    val explicit = HashMap<Char, Int>()
    for (character in text) explicit[character] = (explicit[character] ?: 0) + 1   // {a=2, b=1}

    val merged = HashMap<Char, Int>()
    for (character in text) merged.merge(character, 1) { old, add -> old + add }

    val computed = HashMap<Char, Int>()
    for (character in text) computed.compute(character) { _, old -> (old ?: 0) + 1 }

    val grouped = text.groupingBy { it }.eachCount()
}
```

`merge` and `compute` are Java/JVM map APIs. `merge(key, 1)` inserts `1` when the
key is absent; otherwise its lambda combines old and new values. `compute`
replaces the value, and returning `null` removes the key.

The explicit `(map[key] ?: 0) + 1` form is the easiest to explain and is portable
Kotlin. `?:` is the **elvis operator**: if the left side is `null`, use the
right side.

| Call | What it does | Use when / watch out | Java equivalent |
|---|---|---|---|
| `map[key]` | value or **`null`** if absent | Read. `null` means absent *or* a stored null — not a contains-test | `map.get(key)` |
| `map.getOrDefault(key, defaultValue)` | value or `defaultValue` (map unchanged) | Read a default without inserting | `map.getOrDefault(key, defaultValue)` |
| `map.getOrPut(key) { defaultValue }` | value, or insert `defaultValue` and return it | Building adjacency lists / groups. **Mutates** | `map.computeIfAbsent(key, ...)` |
| `map.getValue(key)` | value, or **throws** if absent | Present keys are fine; `NoSuchElementException` only when missing, unless `withDefault` supplies a fallback | — |
| `map.merge(key, value) { old, added -> ... }` | combine on collision | Counting: `merge(key, 1) { old, added -> old + added }` | `map.merge(key, value, ...)` |
| `map.compute(key) { key, value -> ... }` | recompute from current | Replace or **remove** (returning `null` deletes) | `map.compute(key, ...)` |
| `map.withDefault { key -> ... }` | default for `getValue` only | Does **not** change `map[key]` — that still returns `null` | — |

⚠️ **`withDefault` only affects `getValue`, not `map[key]`.** `map[key]` still returns `null`
for an absent key. This surprises people:

```kotlin
fun main() {
    val map = mutableMapOf<String, Int>().withDefault { 0 }
    val viaGetValue = map.getValue("absent") // 0   ✅
    val viaIndex = map["absent"]            // null ❗ (indexing ignores the default)
}
```

⚠️ **`getOrPut` mutates the map** (that's the point — build adjacency lists with it):

```kotlin
fun addEdge(adjacency: HashMap<Int, MutableList<Int>>, from: Int, to: Int) {
    adjacency.getOrPut(from) { mutableListOf() }.add(to)   // insert empty list on first touch, then add
}
```

**Map state trace:**

```kotlin
fun main() {
    val counts = HashMap<String, Int>()
    counts["a"] = (counts["a"] ?: 0) + 1        // {a=1}
    val missing = counts.getOrDefault("b", 0)   // 0; map is still {a=1}
    counts.getOrPut("b") { 5 }                  // returns 5; map is {a=1, b=5}
    counts.merge("a", 2) { old, add -> old + add } // {a=3, b=5}
}
```

Hash-map get/put is expected O(1), with O(n) stored entries. Use
`containsKey(key)` rather than `map[key] != null` when a nullable value could be
present. Do not structurally add/remove keys while iterating the same map unless
the API explicitly supports it.

**Three list calls beginners confuse:**

- `list.removeAt(index)` removes by **index** and shifts later elements: O(n).
- `list.remove(value)` removes the first equal **value**: O(n). For a list of numbers the two are easy to mix up:
  on `[1, 2, 3]`, `remove(1)` leaves `[2, 3]` and `removeAt(1)` leaves `[1, 3]`.
- `list.subList(from,to)` is a backed view, not an independent copy; copy it with
  `.toList()` before changing the parent list independently.

`binarySearch` requires data sorted with a compatible ordering. If found it
returns a matching index; otherwise it returns a negative insertion-point
encoding `-(insertionPoint) - 1`. For algorithmic boundary search, prefer the explicit template in
[07 · Binary Search](07-binary-search.md).

### Transformations you reach for constantly

| Call | Produces | Note |
|---|---|---|
| `groupBy { keyOf(it) }` | `Map<K, List<T>>` | buckets by key |
| `groupingBy { }.eachCount()` | `Map<K, Int>` | count per key, no intermediate lists |
| `associateWith { transform(it) }` | `Map<T, R>` | keys = elements |
| `associateBy { keyOf(it) }` | `Map<K, T>` | keys = derived |
| `partition { predicate(it) }` | `Pair<List, List>` | (matches, non-matches) |
| `zip(other)` | `List<Pair<A, B>>` | truncates to shorter |
| `windowed(windowSize)` / `windowed(windowSize, step, partialWindows)` | sliding sublists | `windowed(3)` → a new list for each stretch of 3 |
| `chunked(chunkSize)` | consecutive blocks of ≤chunkSize | last chunk may be shorter |
| `flatten()` | `List<List<T>>` → `List<T>` | one level |
| `flatMap { }` | map-then-flatten | each element → a list; flattens one level |
| `distinct()` | de-dup, keeps first | order preserved |
| `sumOf { it.toLong() }` | typed sum | pick `Long` to avoid overflow |
| `count { predicate(it) }` | number matching | when you only need the tally |
| `any/all/none { }` | `Boolean` | short-circuit; stop as soon as the answer is known |
| `firstOrNull { }` / `lastOrNull { }` | element or null | never throws — prefer over `first()` |
| `indexOfFirst { }` / `indexOfLast { }` | index or `-1` | `-1` means not found, not an error |
| `fold(initial) { total, value -> }` | single accumulate | final value only; `total` is the running total |
| `runningFold(initial) { }` / `scan(initial) { }` | list of every prefix result | prefix sums; includes the initial value |

```kotlin
fun main() {
    val prefix = listOf(1, 2, 3, 4).runningFold(0) { total, value -> total + value }
    // prefix == [0, 1, 3, 6, 10] — each slot is the sum of everything before it
    val letterCounts = "aabbbc".groupingBy { it }.eachCount() // {a=2, b=3, c=1}
    val (evens, odds) = listOf(5, 1, 4, 2).partition { it % 2 == 0 }
    // evens == [4, 2], odds == [5, 1] — order inside each side is preserved
}
```

**Choose transformations by output:**

1. Need buckets of full elements → `groupBy`; need only counts → `groupingBy`
   plus `eachCount`.
2. Need one element per key → `associateBy`; later duplicate keys overwrite
   earlier values.
3. Need two aligned lists → `zip`; output stops at the shorter input.
4. Need “does any/all match?” → `any`/`all`; they stop as soon as the answer is
   known.
5. Need adjacent/range windows → `windowed`, but remember it allocates result
   lists. By default partial final windows are omitted.

Most transformations allocate a new collection and cost O(n) plus the produced
output. `windowed(windowSize)` can copy O(k) elements per window; use index loops for hot
paths. A **sequence** (`asSequence()`) is lazy — it computes each element on
demand instead of building an intermediate **collection**. That can skip some
allocations, but the extra machinery is rarely worth it in a short interview
solution.

### Sorting collections with comparators

```kotlin
data class Person(val name: String, val age: Int)

fun main() {
    val people = listOf(Person("A", 30), Person("B", 30), Person("C", 20))
    val byAge = people.sortedBy { it.age }  // [C, A, B] — stable: A stays before B
    val byDescendingAge = people.sortedByDescending { it.age }
    val ageThenName = people.sortedWith(compareBy({ it.age }, { it.name }))
    val byDescendingAgeThenName = people.sortedWith(
        compareByDescending<Person> { it.age }.thenBy { it.name }
    )  // [A, B, C]
    val descendingNumbers = listOf(3, 1, 2).sortedDescending()  // [3, 2, 1]
}
```

`sortedBy`/`sortedWith` return **new lists**; `MutableList.sortBy`/`sortWith`
sort **in place**. Standard object/list sorting on the JVM is a **stable sort**,
meaning equal comparator keys keep their relative order. Choosing the wrong
operation and discarding the returned list is a silent no-op bug.

```kotlin
fun main() {
    val original = mutableListOf(3, 1, 2)
    val copy = original.sorted()    // copy = [1, 2, 3]; original = [3, 1, 2]
    original.sort()                 // original = [1, 2, 3]
}
```

Sorting costs O(n log n); returning a sorted copy also needs O(n) result space.
Always encode every required tie-break in the comparator. The **comparator
contract** is: return negative / zero / positive for less / equal / greater,
and the order must be consistent (`first < second` and `second < third` implies `first < third`).
Avoid subtraction comparators such as `{ first, second -> first.score - second.score }`, which
can overflow, and `sortedBy { -it }`, which puts `Int.MIN_VALUE` first because its negative does not exist; use `compareBy`, `compareValues`, or `first.score.compareTo(second.score)`.

> `// Java note:` Kotlin's `compareBy(firstKey, secondKey)` == `Comparator.comparing(firstKey).thenComparing(secondKey)`.
> `thenByDescending { it.score }` == `.thenComparing(Comparator.comparingInt(scoreSelector).reversed())`.

> 📖 **Go deeper:** [Kotlin · Collections overview](https://kotlinlang.org/docs/collections-overview.html) ·
> [Kotlin stdlib API](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [07 · Binary Search](07-binary-search.md)

---

## 4. Deque / Stack / Queue

Prefer **`kotlin.collections.ArrayDeque`** or **`java.util.ArrayDeque`** over the
legacy `java.util.Stack`. Both provide **amortised** O(1) insertion/removal at
the ends — cheap on average even though a resize is occasionally expensive.
Choose one API and use its verb set consistently.

**In one line.** One growable buffer, two ends: stack, queue, or deque without
paying O(n) to touch the front of an `ArrayList`.

> 🌍 **Real-world analogy.** A shop queue is FIFO: the person who arrived first
leaves first. A stack of plates is LIFO: you take from the top. A deque is a
ticket hall with a door at each end — you choose which door is “in” and which
is “out”.

The two `ArrayDeque`s have **different method names** — mixing them up costs real time,
so here is the mapping table you memorise.

### Kotlin `ArrayDeque` (`kotlin.collections.ArrayDeque`)

Implements `MutableList`, so it also indexes and iterates like a list.

| Operation | Call | Empty behaviour |
|---|---|---|
| Push to top (stack) | `addLast(value)` | — |
| Pop from top (stack) | `removeLast()` | throws `NoSuchElementException` |
| Peek top (stack) | `last()` | throws |
| Enqueue (queue) | `addLast(value)` | — |
| Dequeue (queue) | `removeFirst()` | throws |
| Peek front (queue) | `first()` | throws |
| Front push (deque) | `addFirst(value)` | — |
| Safe pop | `removeLastOrNull()` / `removeFirstOrNull()` | returns `null` |
| Empty check | `isEmpty()` / `isNotEmpty()` | — |
| Size | `size` | — |

```kotlin
import kotlin.collections.ArrayDeque

fun main() {
    val stack = ArrayDeque<Int>()          // kotlin.collections.ArrayDeque
    stack.addLast(1)                        // [1]
    stack.addLast(2)                        // [1, 2]; top is 2
    val stackTop = stack.last()             // 2
    stack.removeLast()                      // returns 2; state [1]

    val queue = ArrayDeque<Int>()
    queue.addLast(1)                        // [1]
    queue.addLast(2)                        // [1, 2]; front is 1
    val queueFront = queue.first()          // 1
    queue.removeFirst()                     // returns 1; state [2]
}
```

### Java `java.util.ArrayDeque`

Different verbs. `push`/`pop`/`peek` all operate on the **head** (stack semantics);
`offer`/`poll` are the queue verbs.

| Operation | Call | Empty behaviour |
|---|---|---|
| Push (stack, at head) | `push(value)` | — |
| Pop (stack, from head) | `pop()` | throws |
| Peek (head) | `peek()` | returns **`null`** |
| Enqueue (at tail) | `offer(value)` / `offerLast(value)` | — |
| Dequeue (from head) | `poll()` / `pollFirst()` | returns **`null`** |
| Both ends | `offerFirst/offerLast`, `pollFirst/pollLast`, `peekFirst/peekLast` | null on empty |

```mermaid
flowchart LR
    subgraph KotlinDeque["kotlin ArrayDeque"]
    KotlinStack["stack: addLast / removeLast / last()"]
    KotlinQueue["queue: addLast / removeFirst / first()"]
    end
    subgraph JavaDeque["java.util ArrayDeque"]
    JavaStack["stack: push / pop / peek"]
    JavaQueue["queue: offer / poll / peek"]
    end
```

> ⚠️ **Choose one and stick with it for the whole solution.** The single most common
> "I know this but my hands slipped" bug is calling `poll()` on a Kotlin `ArrayDeque`
> (doesn't exist) or `removeFirst()` on a Java one (exists, but throws instead of
> returning null). Pick the Kotlin stdlib one unless you specifically want null-on-empty.

On an empty Java deque, `pollFirst()` returns `null`, while `removeFirst()`
throws `NoSuchElementException`. On an empty Kotlin deque,
`removeFirstOrNull()` returns `null`, while `removeFirst()` throws. The
algorithmic stack/queue patterns live in [09 · Stacks and
Queues](09-stacks-and-queues.md) and [26 · Templates](26-templates.md).

> ⚠️ **Two traps with the import and with lists.** If you write `import java.util.*`, the name `ArrayDeque` means the *Java*
> class. The code still compiles, but `last()` is then Kotlin's general function that walks through all elements, O(n) for each
> look at the top of a stack. Import what you need by name. And
> on a plain `MutableList`, avoid `removeLast()` and `removeFirst()`: compiled against JDK 21 or Android SDK 35, they can
> turn into calls of new Java methods, and
> [crash on Android 14 and older](https://developer.android.com/about/versions/15/behavior-changes-15#openjdk-api-changes) with
> `NoSuchMethodError`. Write `list.removeAt(list.lastIndex)`. `kotlin.collections.ArrayDeque` is not affected.

> 💡 `removeLastOrNull()`/`pollLast()` returning null is the clean way to drain:
> `while (true) { val value = deque.removeLastOrNull() ?: break; ... }`.

> 📖 **Go deeper:** [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/) ·
> [Java · ArrayDeque](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/ArrayDeque.html) ·
> [09 · Stacks and Queues](09-stacks-and-queues.md)

> 🏭 **Where this is actually used.** BFS frontiers in crawlers and pathfinding,
editor undo stacks, and sliding-window algorithms all use a deque. Operating
systems keep process wait queues the same way.

---

## 5. PriorityQueue

There is no heap in the Kotlin stdlib — use **`java.util.PriorityQueue`**. It is a
**binary min-heap** by default.

**In one line.** Repeatedly ask “what is the current smallest (or largest)?”
without sorting the whole collection.

> 🌍 **Real-world analogy.** A hospital triage desk: arrivals go into a waiting
pool, but the next patient treated is always the current most urgent, not the
first to arrive. Inserting a new patient or finishing one reshuffles only a
few comparison slots, not the whole waiting room.

```kotlin
import java.util.PriorityQueue

fun main() {
    val minHeap = PriorityQueue<Int>()                           // smallest on top
    val maxHeap = PriorityQueue<Int>(compareByDescending { it }) // largest on top
    val byFirst = PriorityQueue<Pair<Int, Int>>(compareBy { it.first })
    val byTwo = PriorityQueue<IntArray>(compareBy({ it[0] }, { it[1] }))
}
```

| Operation | Call | Returns | Complexity |
|---|---|---|---|
| Insert | `offer(value)` / `add(value)` | `Boolean` | O(log n) |
| Remove top | `poll()` | element or **`null`** | O(log n) |
| Peek top | `peek()` | element or **`null`** | O(1) |
| Size / empty | `size` / `isEmpty()` | | O(1) |

> `// Java note:` this **is** the Java API — `PriorityQueue<Integer>()` and the
> comparator is `Comparator.reverseOrder()` for a max-heap. The Kotlin
> `compareByDescending { it }` behaves like that.

⚠️ **Traps that lose points:**

- **`remove(value)` (a specific element) is O(n)** — it linear-scans. Fine occasionally,
  catastrophic in a loop. There is **no decrease-key**; the standard workaround is
  *lazy deletion*: push the updated entry and skip stale ones on pop
  (`if (distance > distances[from]) continue` in [Dijkstra](26-templates.md#dijkstra)).
- **Iteration order is arbitrary.** `for (value in heap)` does **not** yield sorted order —
  only `poll()` does. Printing a `PriorityQueue` shows heap array order, not sorted.
- **Constructor overload trap:** `PriorityQueue<Int>(11)` is *initial capacity*, not a
  seed value. `PriorityQueue<Int>(compareByDescending { it })` is the comparator form.
  State the element type once, on the queue (`PriorityQueue<Int>(...)`) or on the comparator
  (`compareBy<Task> { ... }`); with neither, `it` has no type and the line does not compile.
- **`poll()`/`peek()` return `null` on empty**, not an exception — guard with
  `isNotEmpty()` or handle the null.
- **Comparator subtraction can overflow.** Prefer
  `compareBy<Node> { it.distance }.thenBy { it.identifier }` over
  `{ first, second -> first.distance - second.distance }`.

**Heap state example:**

1. Offer `3` → heap contains `{3}`, top `3`.
2. Offer `1` → top becomes `1`.
3. Offer `2` → top remains `1`; internal iteration order is not sorted.
4. Poll repeatedly → outputs `1, 2, 3`.

`offer`/`poll` cost O(log n), `peek` costs O(1), and storing `n` items costs
O(n). If you need a fully sorted result once, sorting may be simpler. Use a heap
when the next min/max is needed repeatedly or when keeping only top `k`. See
[12 · Heaps and Priority Queues](12-heaps-and-priority-queues.md).

```kotlin
import java.util.PriorityQueue

fun largestAtRank(numbers: IntArray, rank: Int): Int? {
    // Size-rank MIN-heap: discard anything smaller than the current rank-th.
    val heap = PriorityQueue<Int>()
    for (value in numbers) {
        heap.offer(value)
        if (heap.size > rank) heap.poll()
    }
    return heap.peek()  // rank-th largest when numbers.size >= rank
}
```

### Worked scenario: top-k frequency with deterministic ties

> **Paraphrased prompt:** Given integer observations and `limit`, return the `limit`
> values with highest frequency. Higher frequency comes first; ties use the
> smaller value first.

For `numbers = [4,4,1,1,1,2]`, `limit = 2`, the **expected output is `[1,4]`**.

| Decode field | Evidence and API decision |
|---|---|
| **Given** | Wide signed integers; duplicates; input itself is primitive |
| **Asked** | Exactly `limit` distinct values in deterministic order |
| **Constraints** | Suppose `n` is large and `limit` is much smaller than distinct count `d` |
| **Hidden signals** | “Frequency” → counts; “top k” → bounded min-heap; tie rule must appear in both comparator and final ordering |
| **Target** | O(n + d log k) time; O(d + k) extra space |
| **Verification** | Frequency map, heap-after-each-entry trace, expected `[1,4]` |

```kotlin
import java.util.PriorityQueue

private data class Frequency(val value: Int, val count: Int)

fun mostFrequentValues(numbers: IntArray, limit: Int): IntArray {
    val frequency = HashMap<Int, Int>()
    for (value in numbers) {
        frequency[value] = (frequency[value] ?: 0) + 1
    }
    require(limit in 0..frequency.size)
    if (limit == 0) return IntArray(0)

    // Heap root is the worst retained answer: lower count, then larger value.
    val best = PriorityQueue<Frequency>(
        compareBy<Frequency> { it.count }.thenByDescending { it.value }
    )
    for ((value, count) in frequency) {
        best.offer(Frequency(value, count))
        if (best.size > limit) best.poll()
    }

    val answer = ArrayList<Frequency>(limit)
    while (best.isNotEmpty()) answer.add(best.poll())
    answer.sortWith(
        compareByDescending<Frequency> { it.count }.thenBy { it.value }
    )
    return IntArray(answer.size) { answer[it].value }
}
```

The function's `require(limit in 0..frequency.size)` throws
`IllegalArgumentException` for an invalid `limit`; that is an explicit input
contract, not a universal production choice. A caller-facing API could instead
return an empty result or clamp `limit`, but only if its specification says so.

**Meaningful blocks and changing variables:**

1. The counting loop changes only `frequency[value]`. For the sample it finishes
   as `{1→3, 4→2, 2→1}`; that map is the first verification artifact.
2. `best` never grows beyond `limit`. In an illustrative iteration order where
   `(4,2)` and `(1,3)` are retained before `(2,1)` is considered, `(2,1)` becomes
   the root (the worst candidate) and is immediately removed. Correctness does
   not depend on the hash map's iteration order.
3. Polling a heap gives worst-to-best order, so the final sort applies the
   promised output contract: count descending, value ascending. The returned
   primitive array is `[1,4]`.

**Alternatives and trade-offs:** sorting all `d` entries is O(d log d) and often
the clearest interview answer. Frequency buckets can be O(n+d) but use O(n)
bucket space and more list allocation. If values lie in a small known range,
replace the boxed `HashMap<Int,Int>` with an offset `IntArray`; for wide signed
values, the readable boxed map is the appropriate API despite its overhead.

> 📖 **Go deeper:** [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) ·
> [12 · Heaps and Priority Queues](12-heaps-and-priority-queues.md)

> 🏭 **Where this is actually used.** Timers that fire at their due time (Java's `ScheduledThreadPoolExecutor` keeps its tasks in a
heap), discrete-event simulators, Dijkstra's frontier, and top-K lists.

---

## 6. TreeMap / TreeSet

When you need a **sorted** map/set with `floor`/`ceiling` queries—“largest key
≤ key,” “smallest key ≥ key”—use **`java.util.TreeMap` / `TreeSet`**. Lookup,
insertion, removal, and navigation are O(log n); iterating all entries is O(n).
There is no Kotlin stdlib equivalent.

**In one line.** Keys stay sorted so you can ask “nearest key” in O(log n), not
O(n).

> 🌍 **Real-world analogy.** A paper dictionary: words sit in sorted order, so you
can open at the page nearest a word without scanning every entry. Adding or
removing a word keeps the remaining pages ordered.

```kotlin
import java.util.TreeMap

fun main() {
    val treeMap = TreeMap<Int, Int>()
    treeMap[5] = 100; treeMap[10] = 200; treeMap[15] = 300
}
```

For this state:

```kotlin
import java.util.TreeMap

fun main() {
    val treeMap = TreeMap<Int, Int>()
    treeMap[5] = 100; treeMap[10] = 200; treeMap[15] = 300
    val floor = treeMap.floorKey(12)       // 10: largest key <= 12
    val ceiling = treeMap.ceilingKey(12)   // 15: smallest key >= 12
    val higher = treeMap.higherKey(15)     // null
    val rangeKeys = treeMap.subMap(5, 15).keys // [5, 10]; upper bound excluded
}
```

The range methods return **views** backed by the original map; traversing a view
still costs time proportional to the entries visited. Use `HashMap` when order
does not matter and `PriorityQueue` when only repeated min/max access matters.

| I want… | `TreeMap` | `TreeSet` |
|---|---|---|
| Largest key **≤ key** | `floorKey(key)` | `floor(key)` |
| Smallest key **≥ key** | `ceilingKey(key)` | `ceiling(key)` |
| Strictly greater `> key` | `higherKey(key)` | `higher(key)` |
| Strictly smaller `< key` | `lowerKey(key)` | `lower(key)` |
| Minimum | `firstKey()` | `first()` |
| Maximum | `lastKey()` | `last()` |
| Everything `< key` (view) | `headMap(key)` | `headSet(key)` |
| Everything `≥ key` (view) | `tailMap(key)` | `tailSet(key)` |
| Range `[low, high)` (view) | `subMap(low, high)` | `subSet(low, high)` |
| Pop minimum entry | `pollFirstEntry()` | `pollFirst()` |
| Pop maximum entry | `pollLastEntry()` | `pollLast()` |

⚠️ **`firstKey()`/`lastKey()` throw `NoSuchElementException` on an empty map**, whereas
**`floorKey`/`ceilingKey`/`higherKey`/`lowerKey` return `null`** when no such key
exists. Always null-check the four navigation calls.

⚠️ **`headMap`/`tailMap`/`subMap` use half-open bounds by default** (`headMap` excludes `key`,
`tailMap` includes `key`, `subMap(low, high)` is `[low, high)`). There are overloads
taking an `inclusive` boolean when you need the other end.

> 💡 `TreeMap` is the workhorse for **calendar/interval booking** ("My Calendar"),
> **stock-span-with-order**, and any "find the nearest value" problem. The `Entry`
> variants (`floorEntry`, `ceilingEntry`, `pollFirstEntry`) hand you both key and value.

```mermaid
flowchart TD
    Ordering{"What ordering do I need?"} -->|"unordered, O(1) lookup"| Hashed["HashMap / HashSet"]
    Ordering -->|"insertion order"| Linked["LinkedHashMap / LinkedHashSet"]
    Ordering -->|"sorted + floor/ceiling"| Tree["TreeMap / TreeSet<br/>O(log n)"]
    Ordering -->|"min or max only"| Heap["PriorityQueue"]
```

> 📖 **Go deeper:** [Java · TreeMap](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/TreeMap.html) ·
> [Java SE API docs](https://docs.oracle.com/en/java/javase/21/docs/api/index.html)

> 🏭 **Where this is actually used.** In-memory ordered indexes and range scans;
calendar/interval booking; any “nearest key” lookup that a hash map cannot
answer.

---

## 7. Strings & chars

**Strings are immutable.** Repeatedly growing a result with `+` can copy an
increasing amount of text and become O(n²). On modern JVMs, `substring` creates
the selected string data; repeated slicing can have the same problem. Use
`StringBuilder` for repeated appends and indices for repeated inspection.

### `StringBuilder` — your string mutator

| Call | Effect | Java equivalent |
|---|---|---|
| `append(value)` | add to end (any type) | `append` |
| `insert(index, value)` | insert at index | `insert` |
| `reverse()` | reverse in place | `reverse` |
| `deleteAt(index)` | remove one char | `deleteCharAt` |
| `builder[index] = character` / `builder.set(index, character)` | overwrite one char | `setCharAt` |
| `builder[index]` | read char at `index` | `charAt(index)` |
| `length` | current length | `length()` |
| `toString()` | materialise the `String` | `toString()` |

```kotlin
fun main() {
    val builder = StringBuilder()
    builder.append('a')                    // "a"
    builder.append('b').append('c')        // "abc"
    builder.deleteAt(1)                    // "ac"
    builder[1] = 'C'                       // "aC"
    builder.insert(1, 'B')                 // "aBC"
    val text = builder.toString()          // "aBC"
}
```

Appending is **amortised** O(1) per small item; materialising `toString()` is O(n).
Inserting/deleting away from the end shifts characters and is O(n). Use a
`CharArray` instead when the final length is fixed and positions are overwritten.

### Reading and slicing

| Call | Result | Note |
|---|---|---|
| `text[index]` | `Char` at `index` | O(1) |
| `text.substring(start, end)` | substring `[start, end)` | **O(end − start) copy** — avoid in a loop |
| `text.length` | length | property, not `length()` |
| `text.split(",")` | `List<String>` | vararg delimiters allowed |
| `text.split(Regex("\\s+"))` | split on regex | whitespace-runs |
| `text.trim()` | strip surrounding whitespace | `trimStart`/`trimEnd` too |
| `list.joinToString("")` | concatenate | default separator is `", "` |
| `text.toCharArray()` | `CharArray` | mutable working copy |
| `String(charArray)` | `CharArray` → `String` | also `charArray.concatToString()` |
| `text.compareTo(otherText)` | `<0`, `0`, `>0` lexicographic | powers sorting |

`text[index]` and `substring(start,end)` throw for invalid bounds; substring requires
`0 <= start <= end <= text.length`. Kotlin `Char` is one UTF-16 code unit, not always one
human-visible Unicode character. Ask whether the contract is ASCII/lowercase
letters before using `IntArray(26)` or `character - 'a'`.

### Char arithmetic — the interview bread-and-butter

```kotlin
fun main() {
    val character = 'c'
    val letterIndex = character - 'a'  // 2  (0..25 for lowercase a..z)
    val letter = 'a' + letterIndex     // 'c'
    val digit = '7'
    val digitValue = digit - '0'       // 7
    val fromDigitToInt = digit.digitToInt()  // 7  (Kotlin 1.5+; radix overload available)
}
```

⚠️ **Order matters:** `'a' + letterIndex` works (`Char.plus(Int): Char`) but `letterIndex + 'a'` does
**not** compile — `Int` has no `plus(Char)`. Keep the `Char` on the left.

| Char test | Call |
|---|---|
| A digit? | `character.isDigit()`; also true for digits of other scripts, such as `'५'`. For `0`–`9` only: `character in '0'..'9'` |
| Is a letter? | `character.isLetter()`; also true for `'é'`. For `a`–`z` only: `character in 'a'..'z'` |
| Letter or digit? | `character.isLetterOrDigit()` |
| Lowercase it | `character.lowercaseChar()` *(1.5+; older: `toLowerCase()` — deprecated)* |
| Uppercase it | `character.uppercaseChar()` |
| Whitespace? | `character.isWhitespace()` |

> 💡 A **fixed-size `IntArray(26)` or `IntArray(128)`** beats a `HashMap<Char, Int>`
> for letter frequencies — no boxing, no hashing, index by `character - 'a'`.

```kotlin
fun main() {
    val count = IntArray(26)
    for (character in "aba") count[character - 'a']++
    // count[0] == 2 ('a'), count[1] == 1 ('b')
}
```

Use this direct-address form only when the character/key range is known and
small; otherwise a map is safer. Both scan in O(n), but the array uses fixed
O(alphabet size) space.

### Regex basics

```kotlin
fun main() {
    val digits = Regex("\\d+")  // compile once; reuse across calls
    val matches = digits.findAll("a12b3").map { it.value }.toList() // ["12", "3"]
    val hasDigit = digits.containsMatchIn("abc7")                    // true
    val collapsed = "a   b".replace(Regex("\\s+"), " ")              // "a b"
}
```

Compile a reused regex once rather than inside a hot loop. Regex matching can
have larger constants—and pattern-dependent worst cases—than direct character
checks. For simple digit/letter scans, a loop with `isDigit()`/`isLetter()` is
usually clearer and faster.

> `// Java note:` `Regex("...")` ≈ `Pattern.compile("...")`; `matches` ≈ full-match,
> whereas Java's `Matcher.find()` ≈ Kotlin `Regex.containsMatchIn(text)`.

> 📖 **Go deeper:** [Kotlin stdlib API](https://kotlinlang.org/api/latest/jvm/stdlib/) ·
> [Kotlin Playground](https://play.kotlinlang.org/)

---

## Reading input and writing output

On LeetCode and in most interviews you get a function to fill in, and nobody asks you to read anything. In
online assessments on HackerRank and similar sites, and in contests, you write a whole program: it reads
text, and it prints text. The first time, people lose ten minutes on this.

### The basic form

Suppose the statement says: *the first line holds `n`, the second line `n` numbers; print their sum.*

```text
4
3 1 2 4
```

```kotlin
fun main() {
    val n = readln().toInt()                                 // "4" -> 4
    val numbers = readln().split(" ").map { it.toInt() }     // "3 1 2 4" -> [3, 1, 2, 4]
    println(numbers.take(n).sumOf { it.toLong() })           // 10
}
```

`readln()` reads one line, without its end, and throws an exception if there is none. (`readLine()` is the
older form and returns null instead; before Kotlin 1.6 it is the only one.) `split` cuts the line at each
space, and `map` turns the pieces into numbers. If you want an array, write
`.map { it.toInt() }.toIntArray()`.

### Four shapes that cover most statements

```kotlin
// a) Several numbers in one line:  "5 7"
fun readTwo(): Pair<Int, Int> {
    val (rows, columns) = readln().split(" ").map { it.toInt() }
    return rows to columns
}

// b) A grid of characters, one row per line:  "##.#"
fun readGrid(rows: Int): Array<CharArray> = Array(rows) { readln().toCharArray() }

// c) t test cases, each with its own lines
fun readCases(solve: () -> Unit) = repeat(readln().toInt()) { solve() }

// d) No count at all: read until the input ends
fun readRest(): List<String> = generateSequence { readLine() }.toList()
```

In c), create the arrays and maps for a case *inside* `solve`. Leftovers from the previous case are a
classic mistake: the first test passes and the second does not.

### What goes wrong

| Input or code | What happens | Do this |
|---|---|---|
| Two spaces, or one at the end: `"1  2 "` | `split(" ")` returns empty pieces, and `"".toInt()` throws `NumberFormatException` | `readln().trim().split(Regex("\\s+"))`, or a tokeniser |
| An empty line where a list of 0 numbers should be | The same exception | Check `n == 0`, but still read the line |
| `readln().toInt()` on `"5 "` | The same exception | `readln().trim().toInt()` |
| Numbers above 2,147,483,647 | `toInt()` throws | `toLong()` |
| Numbers spread over lines in a different way than you expect | Wrong data or an exception | Read *tokens* instead of lines, as below |
| You print "Answer: 10" | Wrong answer: the checker compares text | Print exactly what is asked |

### When the input is large

```kotlin
import java.util.StringTokenizer

private val reader = System.`in`.bufferedReader()
private var tokens = StringTokenizer("")

/** The next piece of text between spaces or line ends. */
private fun next(): String {
    while (!tokens.hasMoreTokens()) tokens = StringTokenizer(reader.readLine())
    return tokens.nextToken()
}

fun main() {
    val n = next().toInt()
    var sum = 0L
    repeat(n) { sum += next().toInt() }
    println(sum)
}
```

This does not care about line ends or extra spaces, so it is also the safest version. Is it worth it for the
speed? Here is what reading a million numbers took in a fresh program, on the same laptop as above:

| Method | Time |
|---|---:|
| `java.util.Scanner` | 650–730 ms |
| `split(Regex("\\s+"))` and `map` | 320–430 ms |
| `split(" ")` and `map` | 270–320 ms |
| `StringTokenizer`, as above | 140–160 ms |
| `StreamTokenizer` ([chapter 24](24-competitive-programming.md#4-kotlin-for-cp)) | 80–110 ms |
| Reading bytes yourself ([template](26-templates.md#fast-io-for-contests)) | 20–30 ms |

So up to about 100,000 numbers the simple form costs a few hundredths of a second, and you can forget the
subject. At a million with a limit of one second, choose the tokeniser. Avoid `Scanner` for large input.

**Output is the bigger trap.** `println` sends each line on its way separately. Printing 200,000 lines with
it took about 800 ms; collecting them in a `StringBuilder` and printing once took 30.

```kotlin
fun main() {
    val answer = StringBuilder()
    for (i in 1..200_000) answer.append(i).append('\n')
    print(answer)                                            // print, not println: the end is there
}
```

For one line of numbers, `println(numbers.joinToString(" "))` is all you need.

---

## 8. Numbers, overflow, modulo, and bits

### Ranges and silent overflow

| Type | Bits | Range |
|---|---|---|
| `Int` | 32 | `Int.MIN_VALUE` = −2,147,483,648 … `Int.MAX_VALUE` = 2,147,483,647 |
| `Long` | 64 | ±9.22×10¹⁸ (`Long.MIN_VALUE`/`Long.MAX_VALUE`) |

⚠️ **Overflow wraps silently — no exception.** `Int.MAX_VALUE + 1 == Int.MIN_VALUE`.
This bites in three classic places:

```kotlin
fun main() {
    val low = Int.MAX_VALUE - 2
    val high = Int.MAX_VALUE
    val overflowedMiddle = (low + high) / 2 // ❌ low + high wraps; result is wrong
    val middle = low + (high - low) / 2     // ✅ or (low + high) ushr 1 for non-negative indices
    val numbers = intArrayOf(1_000_000_000, 1_000_000_000, 1_000_000_000)
    val sum = numbers.sum()                     // ❌ Int sum wraps on this input
    val longSum = numbers.sumOf { it.toLong() }  // ✅ 3000000000
    val first = 100_000
    val second = 100_000
    val product = first * second                // ❌ 1e5 * 1e5 overflows Int
    val longProduct = first.toLong() * second   // ✅ 10000000000 — widen BEFORE multiplying
}
```

> 💡 Widen **before** the operation, not after: `first.toLong() * second` is correct;
> `(first * second).toLong()` has already overflowed in `Int` before the cast.

Narrowing is also unchecked: `someLong.toInt()` keeps only the low 32 bits.
Validate the range first when truncation is not part of the contract. For text
input, `toIntOrNull()` returns `null` instead of throwing on malformed text.

⚠️ **`abs(Int.MIN_VALUE)` is still negative** — there is no positive counterpart in
two's complement, so it wraps back to `Int.MIN_VALUE`. Watch this in problems that
negate array values as a "visited" marker.

### Integer division and the negative-modulo trap

```kotlin
fun main() {
    val positiveQuotient = 7 / 2   //  3   (truncates toward zero)
    val negativeQuotient = -7 / 2  // -3   (toward zero, not floor)
    val positiveRemainder = 7 % 3  //  1
    val negativeRemainder = -7 % 3 // -1   ⚠️ NEGATIVE — sign follows the dividend
}
```

**This is a common hashing/cycle bug.** If you index an array with
`value % modulus` and `value` can be negative, you get a negative index → crash or wrong bucket.

```kotlin
fun nonNegativeModulo(value: Int, modulus: Int): Int {
    require(modulus > 0)
    val remainder = value % modulus
    val adjusted = if (remainder < 0) remainder + modulus else remainder
    // |remainder| < modulus, so one add is enough
    // Math.floorMod(value, modulus) is the same result with clearer intent
    return adjusted
}
```

For `value = -7`, `modulus = 3`, both safe forms produce `2`. The modulus must be nonzero;
the result is in `0 until modulus` only when `modulus > 0`. `modulus == 0` throws.

> `// Python note:` Python's `%` already floors (`-7 % 3 == 2`), so ported Python
> solutions that rely on that behaviour break in Kotlin. Wrap with `floorMod`.

### The math you keep reaching for

| Call | Meaning |
|---|---|
| `abs(value)` | absolute value *(import `kotlin.math.abs`)* |
| `minOf(first, second)` / `maxOf(first, second)` | 2-arg (or vararg) min/max |
| `min(first, second)` / `max(first, second)` | `kotlin.math` two-arg |
| `value.coerceIn(low, high)` | clamp to `[low, high]` |
| `value.coerceAtLeast(low)` / `value.coerceAtMost(high)` | one-sided clamp |
| `Math.floorMod(value, modulus)` | non-negative modulo |
| `Math.floorDiv(dividend, divisor)` | floor division |

Example: `Math.floorDiv(-7,3) == -3`, while Kotlin `-7 / 3 == -2` because `/`
truncates toward zero. Choose from the mathematical contract, not convenience.

### Bit operations

Kotlin uses **named infix functions**, not C-style symbols — a frequent porting bug.

| Kotlin | C / Java | Meaning |
|---|---|---|
| `first and second` | `first & second` | bitwise AND |
| `first or second` | `first \| second` | bitwise OR |
| `first xor second` | `first ^ second` | bitwise XOR |
| `value.inv()` | `~value` | bitwise NOT |
| `value shl shift` | `value << shift` | left shift |
| `value shr shift` | `value >> shift` | **arithmetic** right shift (sign-extends) |
| `value ushr shift` | `value >>> shift` | **logical** right shift (zero-fills) |

```kotlin
fun main() {
    val mask = 0b1010  // bits 1 and 3 set; value 10
    val bitIndex = 3
    val bit    = (mask shr bitIndex) and 1       // 1 — read bit bitIndex
    val set    = mask or (1 shl bitIndex)        // set bit bitIndex
    val clear  = mask and (1 shl bitIndex).inv() // clear bit bitIndex
    val toggle = mask xor (1 shl bitIndex)       // flip bit bitIndex
    val lowest = mask and (-mask)         // 2 — isolate lowest set bit
}
```

| Utility | Kotlin (1.5+) | Java |
|---|---|---|
| Count set bits | `value.countOneBits()` | `Integer.bitCount(value)` |
| Highest set bit (as a power of two) | `value.takeHighestOneBit()` | `Integer.highestOneBit(value)` |
| Leading zeros | `value.countLeadingZeroBits()` | `Integer.numberOfLeadingZeros(value)` |
| Trailing zeros | `value.countTrailingZeroBits()` | `Integer.numberOfTrailingZeros(value)` |
| Binary string (debug) | `value.toString(2)` | `Integer.toBinaryString(value)` |

⚠️ **Operator precedence:** infix bit functions bind **tighter** than comparisons but
you should still parenthesise for readability and safety, e.g. write
`(mask and 1) == 1`. Arithmetic binds tighter still: `1 shl n - 1` means `1 shl (n - 1)`,
so the mask with the lowest `n` bits set needs its brackets, `(1 shl n) - 1`. `Int` shifts use only the low five bits of the shift count,
so `1 shl 40` behaves like `1 shl 8`, not like a 40-bit integer. Use
`1L shl 40` for a `Long` mask.

**Small state example:** starting with `mask = 0`, setting bits `1` and `3`
produces binary `1010` (`10`); testing `(mask shr 3) and 1` returns `1`; clearing
bit `1` leaves `1000` (`8`). Each primitive bit operation is O(1). Use [18 · Bit
Manipulation](18-bit-manipulation.md) for mask algorithms and subset patterns.

### Doubles — use equality intentionally

```kotlin
import kotlin.math.abs

fun roughlyEqual(first: Double, second: Double): Boolean =
    abs(first - second) < 1e-9   // epsilon comparison; 0.1 + 0.2 vs 0.3 needs this
```

Floating error makes `0.1 + 0.2 == 0.3` **false**. For results of arithmetic,
compare with a tolerance chosen from the problem's error bound and value scale;
an absolute `1e-9` is common in small examples but is not universal. Exact
equality is still appropriate for deliberate sentinels and values known to be
represented exactly.

> 📖 **Go deeper:** [Kotlin · Numbers](https://kotlinlang.org/docs/numbers.html) ·
> [18 · Bit Manipulation](18-bit-manipulation.md)

---

## 9. Nullability discipline in algorithm code

**Nullability** is whether a type may hold `null` (`T?`) or must not (`T`).
Kotlin's `?` makes linked-list and tree code noisier than Java's. The goal is
code an interviewer can read at a glance without a forest of `?.`.

The stubs below match the usual platform node shape; complete list/tree
definitions and traversals are in [26 · Templates](26-templates.md#6-linked-lists)
and [11 · Trees and BST](11-trees-and-bst.md).

**When `!!` is acceptable:** when an **invariant you just established** guarantees
non-null. Popping a non-empty stack, reading `.next` inside `while (node != null)`,
dereferencing after an explicit null check. `!!` documents "I have proven this is
non-null" — which is exactly true in tight algorithm code.

A **smart cast** is the compiler treating a nullable local as non-null after
you have checked it. It does the heavy lifting for **local `var`s**:

```kotlin
class ListNode(var value: Int, var next: ListNode? = null)

fun process(value: Int) { /* visit */ }

fun walk(head: ListNode?) {
    var node: ListNode? = head
    while (node != null) {      // inside the loop, `node` is smart-cast to non-null
        process(node.value)     // no ?. needed
        node = node.next        // reassignment is fine for a local var
    }
}
```

⚠️ **Smart casts do NOT apply to mutable *properties*** (only local vars), because the
value could change between check and use. `node.next` is a property, so after
`while (node.next != null)` you still can't treat `node.next` as non-null — capture it:

```kotlin
class ListNode(var value: Int, var next: ListNode? = null)

fun walk(head: ListNode) {
    var node = head
    while (true) {
        val nextNode = node.next ?: break  // capture to a val, then it's non-null
        node = nextNode
    }
}
```

Other tools:

```kotlin
class TreeNode(var left: TreeNode? = null)
class TrieNode

lateinit var trie: TrieNode  // file/class property: "I'll set this before first use"

fun showNullHandling(node: TreeNode, map: Map<String, Int>, key: String, default: Int) {
    val queue = ArrayDeque<TreeNode>()
    node.left?.let { queue.addLast(it) }  // act only if non-null
    val value = map[key] ?: default       // elvis for defaults
    val found = map[key] ?: return        // elvis-return to bail early
}
```

`lateinit` is only for non-null mutable reference properties/variables. It
cannot hold primitive types, and reading it before assignment throws
`UninitializedPropertyAccessException`; do not use it merely to avoid designing
a clear nullable state.

> 💡 For fast/slow pointers, the readable, compiling form is
> `while (fast != null && fast.next != null)` — the first conjunct smart-casts `fast`
> to non-null for the body; then use `fast.next!!` (property, so `!!` is required).
> See the [linked-list templates](26-templates.md#6-linked-lists).

> 📖 **Go deeper:** [26 · Templates · linked lists](26-templates.md#6-linked-lists) ·
> [11 · Trees and BST](11-trees-and-bst.md)

---

## 10. Kotlin idioms that save interview time

| Idiom | Use it for | Example |
|---|---|---|
| **Destructuring** | unpack a pair/entry/array into named locals | `val (first, second) = pair`; `for ((key, value) in map)` |
| **`data class`** | tuple keys with free `equals`/`hashCode` | `data class Cell(val row: Int, val col: Int)` as a `HashMap` key |
| **`Pair` / `Triple`** | quick tuples | `1 to 2` builds a `Pair`; `.first`/`.second` |
| **`repeat(count) { }`** | do something a fixed number of times | BFS level loop: `repeat(levelSize) { ... }` |
| **Ranges** | clean loops | `for (index in 0 until size)`, `for (index in size - 1 downTo 0)`, `for (index in 0..size step 2)` |
| **`require` / `check`** | guard clauses | `require(rank in 1..size)` |
| **Local functions** | recursion that closes over state | `fun visitDepthFirst(node: Int) { ... }` inside the solver |
| **`tailrec`** | optimise a valid self-tail-call | `tailrec fun greatestCommonDivisor(first: Long, second: Long): Long = ...` |
| **`run/let/also/apply`** | *sparingly* — scoping and chaining | `builder.apply { append(first); append(second) }` |

```kotlin
// Grid cell as a map key — data class gives structural equality for free:
data class Cell(val row: Int, val col: Int)

fun main() {
    val seen = HashSet<Cell>()
    seen.add(Cell(0, 0))
    val alreadySeen = seen.contains(Cell(0, 0))  // true — structural, not referential
    // Destructuring an IntArray (component1..component5 exist for arrays):
    val (first, second) = intArrayOf(3, 4)  // first = 3, second = 4
}
```

Operational caveats:

1. `repeat(count)` evaluates `count` once. In BFS, save `val levelSize = queue.size`;
   nodes added during the loop belong to the next level.
2. `0 until size` excludes `size`; `0..size` includes it. `size - 1 downTo 0` runs backward.
3. `require(condition)` throws `IllegalArgumentException`; `check(condition)`
   throws `IllegalStateException`.
4. `Pair`, `Triple`, and data-class instances allocate when created repeatedly.
   They are excellent for clarity, but primitive encoding can help a hot path.
5. `tailrec` works only when the recursive call is the final action. Work after
   the call, multiple recursive branches, and mutual recursion are not optimised.

```kotlin
tailrec fun greatestCommonDivisor(first: Long, second: Long): Long =
    if (second == 0L) first else greatestCommonDivisor(second, first % second)

fun main() {
    val divisor = greatestCommonDivisor(48, 18) // 6
}
```

Encoding non-negative coordinates as `row * colCount + col` avoids a `Cell` allocation,
but ensure the product fits `Int`; otherwise use `row.toLong() * colCount + col`.
Algorithmic recursion and backtracking belong in [15 · Recursion and
Backtracking](15-recursion-and-backtracking.md).

⚠️ Don't over-use scope functions. Nested `let`/`run`/`apply` in a solution is harder
for an interviewer to follow than plain code. Clarity is the deliverable.

A `data class` compares by **structural equality** (same field values) rather
than **referential equality** (the same object in memory). That is why
`Cell(0, 0)` is found in `seen` after you inserted a different instance with
the same coordinates.

> 📖 **Go deeper:** [Kotlin · Idioms](https://kotlinlang.org/docs/idioms.html) ·
> [15 · Recursion and Backtracking](15-recursion-and-backtracking.md)

---

## 11. JVM performance traps that cause TLE

These are correctness-preserving mistakes that still fail the clock. Any one
can turn an accepted solution into **time limit exceeded (TLE)**.

```mermaid
flowchart TD
    Slow["Solution is logically O(n) but TLEs"] --> Boxing["Boxing:<br/>List&lt;Int&gt; / Map&lt;Int,Int&gt;"]
    Slow --> Concatenation["Growing String + in a loop<br/>can reach O(n²)"]
    Slow --> Slicing["Repeated substring copies<br/>can reach O(n²)"]
    Slow --> FrontRemoval["removeAt(0) / front insert<br/>on ArrayList → O(n)"]
    Slow --> Recursion["Deep recursion<br/>→ StackOverflow"]
    Slow --> Allocation["Allocating inside<br/>the hot loop"]
```

| Trap | Why it's slow | Fix |
|---|---|---|
| `List<Int>`, `Map<Int, Int>`, `Set<Int>` in a hot path | every element **boxed** to `Integer`; cache-hostile, **garbage collection (GC)** pressure | `IntArray`; for maps, `IntArray` as a direct-address table when keys are bounded |
| `text += character` / `result = result + value` while the result keeps growing | repeated copies can make the total **O(n²)** | `StringBuilder().append(...)` once, `toString()` at the end |
| Repeated `substring(start, end)` over growing/overlapping ranges | repeated copies can make the total **O(n²)** | work with indices; compare via `text[index]`; use canonical string techniques when needed |
| `list.removeAt(0)` / inserting at front of `ArrayList` | shifts all elements → **O(n)** per call | use `ArrayDeque` (O(1) both ends); or iterate with an index/pointer |
| `java.util.Stack` | synchronised on every op | `ArrayDeque` |
| Deep recursion (for example a linear graph) | available stack depth varies by runtime and frame size; sufficiently deep calls throw **StackOverflowError** | convert to an explicit stack or make it iterative |
| `heap.remove(value)` in a loop | O(n) linear scan each time | lazy deletion (skip stale entries on `poll`) |
| Allocating (`IntArray`, `Pair`, boxing) **inside** the innermost loop | GC churn dominates | hoist allocations out; encode coordinates as `Int` |
| `Array<Int>` where `IntArray` would do | boxing (see §2) | `IntArray` |

> ⚠️ **Do not budget by a fixed “operations per second” number.** Judge hardware,
> JVM flags, compiler version, allocation, boxing, cache behaviour, and operation
> mix all matter. First verify the asymptotic bound, then inspect I/O and the hot
> path with the actual limits. See the
> [complexity budget](27-cheatsheet.md#3-constraints-to-complexity).

**Triage a slow Kotlin solution in this order:**

1. Recalculate the algorithmic cost over the **total** input, not one test case.
2. Check numeric width: `first * second` overflows before assignment to `Long`; write
   `first.toLong() * second`.
3. Inspect input/output only if token or output count is large.
4. Look for allocation in the innermost loop: `Pair`, `map`, `windowed`,
   `substring`, boxed collections, or new arrays.
5. Replace front-removal and specific-heap-removal with the correct structure or
   lazy deletion.
6. Check recursion depth and per-test state reset.

Small behaviour examples:

```kotlin
import java.util.PriorityQueue

fun main() {
    val list = arrayListOf(1, 2, 3)
    list.removeAt(0)                 // [2, 3]; remaining elements shifted left

    val text = StringBuilder()
    repeat(3) { text.append('x') }   // states: "x", "xx", "xxx"

    val heap = PriorityQueue<Int>()
    heap.offer(5); heap.offer(2)
    heap.poll()                      // 2; O(log n), unlike remove(5), which scans
}
```

These changes improve constants, not the mathematical algorithm. Do not replace
a clear O(n) solution with a complicated structure merely to avoid one small
allocation in an interview.

> 📖 **Go deeper:** [complexity budget](27-cheatsheet.md#3-constraints-to-complexity) ·
> [Kotlin · Arrays](https://kotlinlang.org/docs/arrays.html)

---

## Choosing a container

Kotlin gives you several ways to express the same algorithm. Choose from the
problem contract, not from habit:

| Decode field | What to write | Kotlin consequence |
|---|---|---|
| **Given** | Primitive values or objects? Bounded keys? Sorted? Mutable? | `IntArray` vs `Array<T>`; direct-address array vs map; copy vs in-place |
| **Asked** | Value, indices, stable order, any valid order, in-place result? | Return type, comparator tie-breaks, and whether iteration order matters |
| **Constraints** | `n`, value range, total tokens, recursion depth, memory | `Int` vs `Long`; simple vs fast I/O; iterative traversal; boxing budget |
| **Hidden signals** | first-in first-out (FIFO) / last-in first-out (LIFO), top-k, nearest key, frequency, contiguous range | `ArrayDeque`, `PriorityQueue`, `TreeMap`, frequency table, window |
| **Target complexity** | Time **and** auxiliary space | Reject an attractive API if it introduces sorting, copying, or front removal |
| **Verification artifact** | Sample output plus changing-state trace | Heap contents, queue frontier, pointer table, or map counts |

```mermaid
flowchart TD
    Contract["Decode input + output contract"] --> Primitive{"Values primitive<br/>and performance-sensitive?"}
    Primitive -->|Yes| Arrays["Prefer IntArray / LongArray<br/>or bounded frequency array"]
    Primitive -->|No / objects| Objects["Use Array, List, Map,<br/>or a data class"]
    Arrays --> Operation{"Required operation?"}
    Objects --> Operation
    Operation -->|"both ends / FIFO / LIFO"| Deque["ArrayDeque"]
    Operation -->|"repeated min/max or top count"| Heap["PriorityQueue"]
    Operation -->|"floor / ceiling / sorted keys"| Ordered["TreeMap / TreeSet"]
    Operation -->|"membership / counts"| Hashed["HashSet / HashMap"]
    Operation -->|"sequential scan"| Scan["Array + indices"]
    Deque --> Input{"Contest-sized token stream?"}
    Heap --> Input
    Ordered --> Input
    Hashed --> Input
    Scan --> Input
    Input -->|Yes| FastInput["Fast scanner + buffered output"]
    Input -->|No| SimpleInput["Function signature / simple I/O"]
    FastInput --> Verify["Trace changing variables<br/>and verify expected output"]
    SimpleInput --> Verify
```

### Interview Kotlin vs contest Kotlin

| Choice | Interview default | Contest / throughput default |
|---|---|---|
| **I/O** | Use the supplied function signature or simple buffered input | Use the tested scanner/output choices in [24 §4](24-competitive-programming.md#4-kotlin-for-cp) |
| **Numeric storage** | `IntArray`/`LongArray` when natural; boxed structures are fine when clarity needs them | Prefer primitive arrays and encoded states in hot paths |
| **Maps/sets** | `HashMap<Int,Int>` is readable and usually acceptable | If keys are bounded, an `IntArray` frequency table avoids key/value boxing |
| **Tuples/state** | `data class` communicates meaning | Packed `Int`/`Long` or parallel primitive arrays can reduce allocation |
| **API style** | Plain loops and named helpers are easiest to narrate | Avoid allocation-heavy transformation chains inside hot loops |
| **Recursion** | Fine when depth is visibly small and the interviewer accepts it | Convert potentially linear-depth DFS to an explicit `ArrayDeque` |
| **Verification** | Explain an invariant and hand trace | Compile, run samples, hit bounds, then stress-test against a brute |

---

## 12. One-page API recall / Java bridge

The panic-moment lookup. **Structure → make it → the three verbs you need → the Java
name** if you have to switch languages.

| I need… | Kotlin construction | Push / add | Pop / remove | Peek | Java type |
|---|---|---|---|---|---|
| Dynamic array | `ArrayList<Int>()` / `mutableListOf()` | `add(value)` | `removeAt(index)` | `list[index]` | `ArrayList<>` |
| Stack | `ArrayDeque<Int>()` | `addLast(value)` | `removeLast()` | `last()` | `ArrayDeque` (`push/pop/peek`) |
| Queue | `ArrayDeque<Int>()` | `addLast(value)` | `removeFirst()` | `first()` | `ArrayDeque` (`offer/poll/peek`) |
| Deque | `ArrayDeque<Int>()` | `addFirst/addLast` | `removeFirst/removeLast` | `first/last` | `ArrayDeque` |
| Min-heap | `PriorityQueue<Int>()` | `offer(value)` | `poll()` | `peek()` | `PriorityQueue<>` |
| Max-heap | `PriorityQueue<Int>(compareByDescending { it })` | `offer(value)` | `poll()` | `peek()` | `PriorityQueue<>(reverseOrder())` |
| Hash map | `HashMap<Int, Int>()` | `map[key] = value` | `map.remove(key)` | `map[key]` | `HashMap<>` |
| Hash set | `HashSet<Int>()` | `add(value)` | `remove(value)` | `contains(value)` | `HashSet<>` |
| Sorted map | `TreeMap<Int, Int>()` | `map[key] = value` | `pollFirstEntry()` | `firstKey()` / `floorKey(key)` | `TreeMap<>` |
| Sorted set | `TreeSet<Int>()` | `add(value)` | `pollFirst()` | `first()` / `floor(value)` / `ceiling(value)` | `TreeSet<>` |
| String builder | `StringBuilder()` | `append(value)` | `deleteAt(index)` | `builder[index]` / `builder[index] = character` | `StringBuilder` |

**The five that most often go wrong under pressure:**

1. **Max-heap** = `PriorityQueue<Int>(compareByDescending { it })` (default is *min*).
2. **Negative modulo with `modulus > 0`** → `Math.floorMod(value, modulus)`, or add `modulus` once
   only when `value % modulus` is negative.
3. **Bit ops are words**: `and`, `or`, `xor`, `shl`, `ushr`, `inv()` — not `& | ^ << >>> ~`.
4. **`ArrayDeque` not `Stack`**; know which verb-set (`addLast/removeLast` vs `push/pop`).
5. **`IntArray` not `Array<Int>`** for numbers; **`StringBuilder` not `+`** in loops.

> 💡 Pair this with the [copy-paste templates](26-templates.md) and the
> [cheatsheet](27-cheatsheet.md). This chapter is the *vocabulary*; the templates are
> the *sentences*; the cheatsheet is the *exam crib*.

---

## Check yourself

Say what each line prints or does before you open the answers.

1. `println(intArrayOf(1, 2) == intArrayOf(1, 2))` and `println(listOf(1, 2) == listOf(1, 2))`
2. `val sorted = numbers.sort()` where `numbers` is an `IntArray`. What is `sorted`?
3. `val copy = grid.copyOf()` for `grid = Array(2) { IntArray(3) }`; then `copy[0][0] = 5`. What is `grid[0][0]`?
4. You store points as `IntArray(2)` in a `HashSet`. Why does it say that `(1, 2)` was never seen?
5. `val average = (a + b) / 2` for two `Int`s near two billion. And `val total = (a * b).toLong()`?
6. You need the smallest element again and again, and sometimes remove an arbitrary one. `PriorityQueue` or `TreeSet`?
7. The input line is `"10  20"` with two spaces. What does `readln().split(" ").map { it.toInt() }` do?

<details>
<summary><b>Answers</b></summary>

1. `false`, then `true`. For arrays `==` asks whether they are the same object; use `contentEquals`. Lists compare
   their content.
2. `Unit`, Kotlin's "nothing useful". `sort()` changes the array itself. For a new array, call `sortedArray()`.
3. 5. Only the outer array was copied; both hold the same two rows. Write `Array(2) { grid[it].copyOf() }`.
4. Arrays inherit equality and hash code from the object, not from the content. Use a `data class`, a `Pair`, or one
   number such as `row * columns + column`.
5. Both are wrong. The sum overflows before the division: use `((a.toLong() + b) / 2).toInt()`. The product overflows before it is
   turned into a `Long`: use `a.toLong() * b`. (`val total: Long = a * b` does not even compile.)
6. `TreeSet`, if all values are different: `remove(x)` takes O(log n) there and O(n) in a `PriorityQueue`. With equal values, use a
   `TreeMap` from value to count, or a heap from which you remove stale entries late.
7. It throws `NumberFormatException`: there is an empty piece between the two spaces.

</details>

You can now pick a container for a reason, estimate its memory, read any usual input, and name the lines in your own
code that could go wrong without a warning. Next in this reference part:
[26 · Copy-Paste Templates](26-templates.md), where these pieces are put together.

---

## 📚 References & further reading

**Kotlin stdlib**
- [Kotlin · Collections overview](https://kotlinlang.org/docs/collections-overview.html) — List / Set / Map and mutable vs read-only.
- [Kotlin · Arrays](https://kotlinlang.org/docs/arrays.html) — primitive arrays vs `Array<T>` and the boxing trap.
- [Kotlin · Numbers](https://kotlinlang.org/docs/numbers.html) — overflow, bit ops, and `Int`/`Long` conversions.
- [Kotlin · ArrayDeque](https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.collections/-array-deque/) — the one stack/queue/deque type.
- [Kotlin · Idioms](https://kotlinlang.org/docs/idioms.html) — the terse patterns that save whiteboard time.

**Java bridge (JVM)**
- [Java · PriorityQueue](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/PriorityQueue.html) — the JVM heap.
- [Java · TreeMap](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/TreeMap.html) — sorted map with `floorKey` / `ceilingKey` for ordered queries.
- [Java · ArrayDeque](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/ArrayDeque.html) — the fast stack/queue you switch to under Java.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 215 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | [AlgoMonster #215](https://algo.monster/liteproblems/215) | Medium | §5 `largestAtRank` code — size-k min-heap |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | 🧩 Worked scenario (§5) — bounded heap with deterministic tie-break |
| 729 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | [AlgoMonster #729](https://algo.monster/liteproblems/729) | Medium | §6 `TreeMap` use case — floor/ceiling interval booking |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [24 · Competitive Programming](24-competitive-programming.md) | [README](README.md) | [26 · Copy-Paste Templates](26-templates.md) |
