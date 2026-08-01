# 25 · The Kotlin Interview Toolkit

> You will not lose an interview because your algorithm was wrong. You will lose it
> because you spent four minutes remembering how to make a max-heap, or because
> `Array<Int>` silently boxed and your solution TLE'd, or because `%` returned a
> negative number and your hash bucket index went out of bounds. This chapter is the
> **API layer** — every Kotlin call you need under pressure, with the traps flagged
> and a **Java-equivalent column** so you can switch languages mid-interview if the
> platform forces you to.

**In this chapter:**
[Should you use Kotlin?](#1-should-you-use-kotlin-in-the-interview) ·
[Arrays](#2-arrays) ·
[Collections](#3-collections) ·
[Deque / Stack / Queue](#4-deque--stack--queue) ·
[PriorityQueue](#5-priorityqueue) ·
[TreeMap / TreeSet](#6-treemap--treeset) ·
[Strings & chars](#7-strings--chars) ·
[Numbers, overflow, modulo, bits](#8-numbers-overflow-modulo-and-bits) ·
[Nullability discipline](#9-nullability-discipline-in-algorithm-code) ·
[Time-saving idioms](#10-kotlin-idioms-that-save-interview-time) ·
[JVM performance traps](#11-jvm-performance-traps-that-cause-tle) ·
[The one-page recall table](#12-one-page-api-recall--java-bridge)

---

## 1. Should you use Kotlin in the interview?

**Short answer: yes at most companies, but verify the platform and keep enough Java
in your back pocket to switch.** Kotlin is a first-class interview language almost
everywhere that matters, but "almost" is load-bearing.

### Where Kotlin works

| Platform / setting | Kotlin? | Notes |
|---|---|---|
| **LeetCode** | ✅ Yes | Full Kotlin support; the definitions are given in Kotlin. |
| **HackerRank** | ✅ Usually | Kotlin is a selectable language for most question types. |
| **CoderPad** (used by Meta, Stripe, many others) | ✅ Yes | Kotlin is supported and runnable. Meta's phone screens and onsites run on CoderPad. |
| **CodeSignal** | ✅ Usually | Kotlin available in general coding assessments. |
| **Google's internal editor** | ⚠️ Verify | Google is language-agnostic on the whiteboard/Chromebook editor; Kotlin/JVM is accepted, but the editor is often **no-run** — you write, you don't compile. |
| **Amazon** (Chime + a shared editor / HackerRank OA) | ✅ Usually | Kotlin generally accepted; OAs are typically HackerRank. |
| **Microsoft / Apple / Netflix / Uber** | ✅ Usually | Language-agnostic loops; confirm with your recruiter for the specific round. |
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
    A["Interview scheduled"] --> B{"Recruiter confirms<br/>Kotlin on the platform?"}
    B -->|Yes, and it runs code| C["Use Kotlin.<br/>Lean on stdlib."]
    B -->|Yes, but no-run editor| D["Use Kotlin, but<br/>be your own compiler:<br/>rehearse APIs"]
    B -->|No / unsure| E{"Comfortable in Java?"}
    E -->|Yes| F["Write Java.<br/>Mechanical translation."]
    E -->|No| G["Push recruiter for a<br/>supported language;<br/>fall back to Python"]
```

> 💡 The rest of this chapter assumes Kotlin and calls out the **`// Java note:`**
> only where the API genuinely differs in a way that costs you time.

---

## 2. Arrays

### `IntArray` vs `Array<Int>` — the boxing tax

**Use `IntArray` for numeric data. Always.** `Array<Int>` stores **boxed** `Integer`
objects on the heap; `IntArray` is a contiguous primitive `int[]`.

| | `IntArray` | `Array<Int>` |
|---|---|---|
| Backing store | primitive `int[]` | `Integer[]` (boxed) |
| Bytes per element | 4 | ~16 for the object **+** 8 for the reference |
| Cache behaviour | contiguous, cache-friendly | pointer-chasing, cache-hostile |
| Rough cost | baseline | **~4–5× memory, often 2–10× slower** in tight loops |
| Null possible? | no | yes (`Array<Int?>`) |

The boxing is *silent* — `Array<Int>` compiles fine and produces correct answers. It
just quietly turns an O(n) scan into a cache-miss festival that can TLE on a `10^7`
input. **Reach for `IntArray`, `LongArray`, `BooleanArray`, `CharArray`, `DoubleArray`
by default;** use `Array<T>` only for genuine objects.

```kotlin
val a = IntArray(n)                 // size n, all zeros
val b = IntArray(n) { it }          // 0,1,2,...,n-1  (init lambda, index = it)
val c = intArrayOf(3, 1, 2)         // literal
val d = IntArray(n) { -1 }          // sentinel-filled (common for memo/dist)
```

### 2-D arrays — and the trap

```kotlin
val grid = Array(n) { IntArray(m) }             // ✅ n×m ints, each row its own array
val dp   = Array(n) { IntArray(m) { -1 } }      // ✅ n×m, filled with -1
```

⚠️ **Two classic traps:**

```kotlin
// TRAP 1 — boxed + nullable. This compiles but gives Array<Array<Int?>>:
val bad = Array(n) { arrayOfNulls<Int>(m) }     // every cell is a boxed Int?, ugh

// TRAP 2 — aliased rows. All rows are the SAME array:
val row = IntArray(m)
val aliased = Array(n) { row }                  // writing aliased[0][0] changes EVERY row
```

The lambda form `Array(n) { IntArray(m) }` is correct precisely because the lambda
**runs once per row**, allocating a fresh row each time. `arrayOfNulls<Int>(m)` gives
you boxed, nullable cells you then fight the type system to use — pick `IntArray(m)`.

> 💡 Debugging a 2-D array: `grid.contentDeepToString()`. For 1-D:
> `a.contentToString()`. Never `a.toString()` — that prints the object identity hash.

### The array API you actually use

| Call | Result | Java equivalent |
|---|---|---|
| `a.size` | length (`Int`) | `a.length` |
| `a.indices` | `0 until a.size` (`IntRange`) | `for (i = 0; i < a.length; i++)` |
| `a.lastIndex` | `a.size - 1` | `a.length - 1` |
| `a.copyOf()` | full copy | `Arrays.copyOf(a, a.length)` |
| `a.copyOf(k)` | resized copy (pads/truncates) | `Arrays.copyOf(a, k)` |
| `a.copyOfRange(i, j)` | copy of `[i, j)` | `Arrays.copyOfRange(a, i, j)` |
| `a.fill(v)` | set every element to `v` (in place) | `Arrays.fill(a, v)` |
| `a.fill(v, i, j)` | fill `[i, j)` | `Arrays.fill(a, i, j, v)` |
| `a.sort()` | in-place **ascending** | `Arrays.sort(a)` |
| `a.sort(i, j)` | in-place sort of `[i, j)` | `Arrays.sort(a, i, j)` |
| `a.sortedArray()` | sorted **copy** (leaves `a` alone) | manual copy + `sort` |
| `a.reversedArray()` | reversed copy | manual |
| `a.reverse()` | in-place reverse | `Collections.reverse` (on a List) |
| `a.withIndex()` | `(index, value)` pairs | manual index |
| `a.sum()` | sum as `Int` (⚠️ can overflow) | manual loop |
| `a.average()` | `Double` (NaN if empty) | manual |
| `a.max()` / `a.min()` | element (⚠️ throws on empty) | manual |
| `a.maxOrNull()` / `a.minOrNull()` | element or `null` | `Arrays.stream(a).max()` |
| `a.contentEquals(b)` | element-wise equality | `Arrays.equals(a, b)` |
| `a.contentToString()` | `"[1, 2, 3]"` for debugging | `Arrays.toString(a)` |
| `a.toTypedArray()` | `IntArray` → `Array<Int>` | boxing conversion |
| `list.toIntArray()` | `List<Int>` → `IntArray` | unboxing conversion |

⚠️ **`sort()` vs `sortedArray()`:** `sort()` mutates in place and returns `Unit`;
`sortedArray()` returns a new array. Writing `val s = a.sort()` gives you `Unit`, not
a sorted array — a genuine time-waster.

⚠️ **`max()` availability:** in Kotlin 1.4–1.6 the non-null `max()`/`min()` were
**deprecated** in favour of `maxOrNull()`/`minOrNull()`; 1.7+ reintroduced `max()`
(now throwing `NoSuchElementException` on empty). **Prefer `maxOrNull()`** — it's
version-stable and forces you to handle the empty case.

⚠️ **`IntArray.sort()` is dual-pivot quicksort** → O(n²) on adversarial input, and it
is **not stable** (irrelevant for primitives, relevant when you switch to objects).
`list.sortedBy { }` on objects is stable **TimSort**. See [sorting](08-sorting-and-intervals.md).

⚠️ There is **no in-place comparator sort for primitive arrays.** `IntArray.sort()`
only does natural order. To sort by a custom key, either sort an `Array<Int>` /
`List<Int>` (`sortedWith(comparator)`), or sort indices. `Array<IntArray>` *can* be
sorted with a comparator (`intervals.sortBy { it[0] }`) because it's an object array.

---

## 3. Collections

### Construction cheat-sheet

| You want | Kotlin | Java equivalent |
|---|---|---|
| Immutable list | `listOf(1, 2, 3)` | `List.of(...)` |
| Growable list | `mutableListOf<Int>()` / `ArrayList()` | `new ArrayList<>()` |
| Build then freeze | `buildList { add(1); add(2) }` | manual |
| Fixed-value list | `MutableList(n) { 0 }` | manual |
| Hash set | `hashSetOf<Int>()` / `HashSet()` | `new HashSet<>()` |
| Insertion-ordered set | `linkedSetOf<Int>()` / `LinkedHashSet()` | `new LinkedHashSet<>()` |
| Hash map | `hashMapOf<Int, Int>()` / `HashMap()` | `new HashMap<>()` |
| Insertion-ordered map | `LinkedHashMap()` | `new LinkedHashMap<>()` |
| General mutable map | `mutableMapOf<Int, Int>()` | `new HashMap<>()` |

> 💡 `mutableListOf()` returns an `ArrayList` under the hood; `mutableMapOf()` returns
> a `LinkedHashMap` (so default iteration order is insertion order — occasionally
> useful, occasionally a crutch you shouldn't rely on). If you need raw speed and
> don't care about order, `HashMap()` avoids the linked-list bookkeeping.

### Map power-tools (this is where interviews are won)

```kotlin
// Frequency count — four equivalent idioms, pick one and know it cold:
val freq = HashMap<Char, Int>()
for (c in s) freq[c] = (freq[c] ?: 0) + 1              // explicit, always correct
for (c in s) freq.merge(c, 1) { old, _ -> old + 1 }    // JVM Map.merge
for (c in s) freq.compute(c) { _, v -> (v ?: 0) + 1 }  // JVM Map.compute
val f2 = s.groupingBy { it }.eachCount()               // one-liner, returns Map<Char,Int>
```

| Call | What it does | Java equivalent |
|---|---|---|
| `m[k]` | value or **`null`** if absent | `m.get(k)` |
| `m.getOrDefault(k, d)` | value or `d` (map unchanged) | `m.getOrDefault(k, d)` |
| `m.getOrPut(k) { d }` | value, or insert `d` and return it | `m.computeIfAbsent(k, ...)` |
| `m.getValue(k)` | value or **throws** (use with `withDefault`) | — |
| `m.merge(k, v) { a, b -> ... }` | combine on collision | `m.merge(k, v, ...)` |
| `m.compute(k) { k, v -> ... }` | recompute from current | `m.compute(k, ...)` |
| `m.withDefault { k -> ... }` | default for `getValue` only | — |

⚠️ **`withDefault` only affects `getValue`, not `m[k]`.** `m[k]` still returns `null`
for an absent key. This surprises people:

```kotlin
val m = mutableMapOf<String, Int>().withDefault { 0 }
m.getValue("absent")   // 0   ✅
m["absent"]            // null ❗ (indexing ignores the default)
```

⚠️ **`getOrPut` mutates the map** (that's the point — build adjacency lists with it):

```kotlin
val adj = HashMap<Int, MutableList<Int>>()
adj.getOrPut(u) { mutableListOf() }.add(v)   // insert empty list on first touch, then add
```

### Transformations you reach for constantly

| Call | Produces | Note |
|---|---|---|
| `groupBy { keyOf(it) }` | `Map<K, List<T>>` | buckets by key |
| `groupingBy { }.eachCount()` | `Map<K, Int>` | count per key, no intermediate lists |
| `associateWith { f(it) }` | `Map<T, R>` | keys = elements |
| `associateBy { keyOf(it) }` | `Map<K, T>` | keys = derived |
| `partition { pred(it) }` | `Pair<List, List>` | (matches, non-matches) |
| `zip(other)` | `List<Pair<A, B>>` | truncates to shorter |
| `windowed(k)` / `windowed(k, step, partial)` | sliding sublists | `windowed(3)` → each length-3 view |
| `chunked(k)` | consecutive blocks of ≤k | last chunk may be shorter |
| `flatten()` | `List<List<T>>` → `List<T>` | one level |
| `flatMap { }` | map-then-flatten | |
| `distinct()` | de-dup, keeps first | order preserved |
| `sumOf { it.toLong() }` | typed sum | pick `Long` to avoid overflow |
| `count { pred(it) }` | number matching | |
| `any/all/none { }` | `Boolean` | short-circuit |
| `firstOrNull { }` / `lastOrNull { }` | element or null | never throws |
| `indexOfFirst { }` / `indexOfLast { }` | index or `-1` | |
| `fold(init) { acc, x -> }` | single accumulate | |
| `runningFold(init) { }` / `scan(init) { }` | list of every prefix result | great for prefix sums |

```kotlin
listOf(1, 2, 3, 4).runningFold(0) { acc, x -> acc + x }  // [0, 1, 3, 6, 10] — prefix sums
"aabbbc".groupingBy { it }.eachCount()                    // {a=2, b=3, c=1}
listOf(5, 1, 4, 2).partition { it % 2 == 0 }              // ([4, 2], [5, 1])
```

### Sorting collections with comparators

```kotlin
data class P(val name: String, val age: Int)
val ps = listOf(P("A", 30), P("B", 30), P("C", 20))

ps.sortedBy { it.age }                                  // ascending by age (stable)
ps.sortedByDescending { it.age }                        // descending
ps.sortedWith(compareBy({ it.age }, { it.name }))       // age, then name
ps.sortedWith(compareByDescending<P> { it.age }.thenBy { it.name })  // age desc, name asc
ps.sorted().reversed()                                  // when the type is Comparable
```

⚠️ `sortedBy`/`sortedWith` return **new lists** (stable TimSort). `MutableList.sortBy`/
`sortWith` sort **in place**. Choosing the wrong one and discarding the result is a
silent no-op bug.

> `// Java note:` Kotlin's `compareBy(a, b)` == `Comparator.comparing(a).thenComparing(b)`.
> `thenByDescending { it.x }` == `.thenComparing(Comparator.comparingInt(x).reversed())`.

---

## 4. Deque / Stack / Queue

**Never use `java.util.Stack`.** It is synchronised (slow), legacy, and iterates
bottom-to-top which trips people up. Use **`kotlin.collections.ArrayDeque`** (stdlib)
or **`java.util.ArrayDeque`**. Both are array-backed and O(1) at both ends.

The two `ArrayDeque`s have **different method names** — mixing them up costs real time,
so here is the mapping table you memorise.

### Kotlin `ArrayDeque` (`kotlin.collections.ArrayDeque`)

Implements `MutableList`, so it also indexes and iterates like a list.

| Operation | Call | Empty behaviour |
|---|---|---|
| Push to top (stack) | `addLast(x)` | — |
| Pop from top (stack) | `removeLast()` | throws `NoSuchElementException` |
| Peek top (stack) | `last()` | throws |
| Enqueue (queue) | `addLast(x)` | — |
| Dequeue (queue) | `removeFirst()` | throws |
| Peek front (queue) | `first()` | throws |
| Front push (deque) | `addFirst(x)` | — |
| Safe pop | `removeLastOrNull()` / `removeFirstOrNull()` | returns `null` |
| Empty check | `isEmpty()` / `isNotEmpty()` | — |
| Size | `size` | — |

```kotlin
val stack = ArrayDeque<Int>()          // kotlin.collections.ArrayDeque
stack.addLast(1); stack.addLast(2)
stack.last()                            // 2  (peek)
stack.removeLast()                      // 2  (pop)

val queue = ArrayDeque<Int>()
queue.addLast(1); queue.addLast(2)
queue.first()                           // 1  (peek front)
queue.removeFirst()                     // 1  (dequeue)
```

### Java `java.util.ArrayDeque`

Different verbs. `push`/`pop`/`peek` all operate on the **head** (stack semantics);
`offer`/`poll` are the queue verbs.

| Operation | Call | Empty behaviour |
|---|---|---|
| Push (stack, at head) | `push(x)` | — |
| Pop (stack, from head) | `pop()` | throws |
| Peek (head) | `peek()` | returns **`null`** |
| Enqueue (at tail) | `offer(x)` / `offerLast(x)` | — |
| Dequeue (from head) | `poll()` / `pollFirst()` | returns **`null`** |
| Both ends | `offerFirst/offerLast`, `pollFirst/pollLast`, `peekFirst/peekLast` | null on empty |

```mermaid
flowchart LR
    subgraph K["kotlin ArrayDeque"]
    KS["stack: addLast / removeLast / last()"]
    KQ["queue: addLast / removeFirst / first()"]
    end
    subgraph J["java.util ArrayDeque"]
    JS["stack: push / pop / peek"]
    JQ["queue: offer / poll / peek"]
    end
```

> ⚠️ **Choose one and stick with it for the whole solution.** The single most common
> "I know this but my hands slipped" bug is calling `poll()` on a Kotlin `ArrayDeque`
> (doesn't exist) or `removeFirst()` on a Java one (exists, but throws instead of
> returning null). Pick the Kotlin stdlib one unless you specifically want null-on-empty.

> 💡 `removeLastOrNull()`/`pollLast()` returning null is the clean way to drain:
> `while (true) { val x = dq.removeLastOrNull() ?: break; ... }`.

---

## 5. PriorityQueue

There is no heap in the Kotlin stdlib — use **`java.util.PriorityQueue`**. It is a
**binary min-heap** by default.

```kotlin
import java.util.PriorityQueue

val minHeap = PriorityQueue<Int>()                                   // smallest on top
val maxHeap = PriorityQueue<Int>(compareByDescending { it })         // largest on top
val byFirst = PriorityQueue<Pair<Int, Int>>(compareBy { it.first })  // order by .first
val byTwo   = PriorityQueue<IntArray>(compareBy({ it[0] }, { it[1] }))// tuple order
```

| Operation | Call | Returns | Complexity |
|---|---|---|---|
| Insert | `offer(x)` / `add(x)` | `Boolean` | O(log n) |
| Remove top | `poll()` | element or **`null`** | O(log n) |
| Peek top | `peek()` | element or **`null`** | O(1) |
| Size / empty | `size` / `isEmpty()` | | O(1) |

> `// Java note:` this **is** the Java API — `PriorityQueue<Integer>()` and the
> comparator is `Comparator.reverseOrder()` for a max-heap. The Kotlin
> `compareByDescending { it }` compiles to exactly that.

⚠️ **Traps that lose points:**

- **`remove(x)` (a specific element) is O(n)** — it linear-scans. Fine occasionally,
  catastrophic in a loop. There is **no decrease-key**; the standard workaround is
  *lazy deletion*: push the updated entry and skip stale ones on pop
  (`if (d > dist[u]) continue` in [Dijkstra](26-templates.md#dijkstra)).
- **Iteration order is arbitrary.** `for (x in pq)` does **not** yield sorted order —
  only `poll()` does. Printing a `PriorityQueue` shows heap array order, not sorted.
- **Constructor overload trap:** `PriorityQueue<Int>(11)` is *initial capacity*, not a
  seed value. `PriorityQueue<Int>(compareByDescending { it })` is the comparator form.
  Always annotate the generic (`PriorityQueue<Int>(...)`) so the comparator's `it` is
  typed.
- **`poll()`/`peek()` return `null` on empty**, not an exception — guard with
  `isNotEmpty()` or handle the null.

```kotlin
// Top-k largest with a size-k MIN-heap (discard anything smaller than the kth):
val pq = PriorityQueue<Int>()
for (x in nums) { pq.offer(x); if (pq.size > k) pq.poll() }
// pq now holds the k largest; pq.peek() is the k-th largest.
```

---

## 6. TreeMap / TreeSet

When you need a **sorted** map/set with `floor`/`ceiling` queries — "largest key ≤ x",
"smallest key > x" — use **`java.util.TreeMap` / `TreeSet`** (red-black tree, all ops
O(log n)). There is no Kotlin stdlib equivalent.

```kotlin
import java.util.TreeMap
val tm = TreeMap<Int, Int>()
tm[5] = 100; tm[10] = 200; tm[15] = 300
```

| I want… | `TreeMap` | `TreeSet` |
|---|---|---|
| Largest key **≤ x** | `floorKey(x)` | `floor(x)` |
| Smallest key **≥ x** | `ceilingKey(x)` | `ceiling(x)` |
| Strictly greater `> x` | `higherKey(x)` | `higher(x)` |
| Strictly smaller `< x` | `lowerKey(x)` | `lower(x)` |
| Minimum | `firstKey()` | `first()` |
| Maximum | `lastKey()` | `last()` |
| Everything `< x` (view) | `headMap(x)` | `headSet(x)` |
| Everything `≥ x` (view) | `tailMap(x)` | `tailSet(x)` |
| Range `[lo, hi)` (view) | `subMap(lo, hi)` | `subSet(lo, hi)` |
| Pop minimum entry | `pollFirstEntry()` | `pollFirst()` |
| Pop maximum entry | `pollLastEntry()` | `pollLast()` |

⚠️ **`firstKey()`/`lastKey()` throw `NoSuchElementException` on an empty map**, whereas
**`floorKey`/`ceilingKey`/`higherKey`/`lowerKey` return `null`** when no such key
exists. Always null-check the four navigation calls.

⚠️ **`headMap`/`tailMap`/`subMap` are boundary-exclusive by default** (`headMap(x)` is
`< x`, `tailMap(x)` is `≥ x`, `subMap(lo, hi)` is `[lo, hi)`). There are overloads
taking an `inclusive` boolean when you need the other end.

> 💡 `TreeMap` is the workhorse for **calendar/interval booking** ("My Calendar"),
> **stock-span-with-order**, and any "find the nearest value" problem. The `Entry`
> variants (`floorEntry`, `ceilingEntry`, `pollFirstEntry`) hand you both key and value.

```mermaid
flowchart TD
    Q{"What ordering do I need?"} -->|"unordered, O(1) lookup"| H["HashMap / HashSet"]
    Q -->|"insertion order"| L["LinkedHashMap / LinkedHashSet"]
    Q -->|"sorted + floor/ceiling"| T["TreeMap / TreeSet<br/>O(log n)"]
    Q -->|"min or max only"| P["PriorityQueue"]
```

---

## 7. Strings & chars

**Strings are immutable.** Every `+` on a `String` allocates a new object; every
`substring` copies. In a loop that means accidental O(n²). Build with `StringBuilder`.

### `StringBuilder` — your string mutator

| Call | Effect | Java equivalent |
|---|---|---|
| `append(x)` | add to end (any type) | `append` |
| `insert(i, x)` | insert at index | `insert` |
| `reverse()` | reverse in place | `reverse` |
| `deleteCharAt(i)` | remove one char | `deleteCharAt` |
| `setCharAt(i, c)` | overwrite one char | `setCharAt` |
| `sb[i]` | read char at `i` | `charAt(i)` |
| `length` | current length | `length()` |
| `toString()` | materialise the `String` | `toString()` |

```kotlin
val sb = StringBuilder()
for (c in "abc") sb.append(c).append('-')     // chainable
sb.toString()                                  // "a-b-c-"
sb.reverse().toString()                        // "-c-b-a"
```

### Reading and slicing

| Call | Result | Note |
|---|---|---|
| `s[i]` | `Char` at `i` | O(1) |
| `s.substring(i, j)` | substring `[i, j)` | **O(j − i) copy** — avoid in a loop |
| `s.length` | length | property, not `length()` |
| `s.split(",")` | `List<String>` | vararg delimiters allowed |
| `s.split(Regex("\\s+"))` | split on regex | whitespace-runs |
| `s.trim()` | strip surrounding whitespace | `trimStart`/`trimEnd` too |
| `s.joinToString("")` (on a list) | concatenate | default separator is `", "` |
| `s.toCharArray()` | `CharArray` | mutable working copy |
| `String(charArray)` | `CharArray` → `String` | also `charArray.concatToString()` |
| `s.compareTo(t)` | `<0`, `0`, `>0` lexicographic | powers sorting |

### Char arithmetic — the interview bread-and-butter

```kotlin
val idx = c - 'a'          // Char - Char = Int   → 0..25 for lowercase
val ch  = 'a' + idx        // Char + Int  = Char  → back to a letter
val dig = c - '0'          // '7' → 7
val d2  = c.digitToInt()   // '7' → 7  (Kotlin 1.5+; radix overload available)
```

⚠️ **Order matters:** `'a' + i` works (`Char.plus(Int): Char`) but `i + 'a'` does
**not** compile — `Int` has no `plus(Char)`. Keep the `Char` on the left.

| Char test | Call |
|---|---|
| Is `0`–`9`? | `c.isDigit()` |
| Is a letter? | `c.isLetter()` |
| Letter or digit? | `c.isLetterOrDigit()` |
| Lowercase it | `c.lowercaseChar()` *(1.5+; older: `toLowerCase()` — deprecated)* |
| Uppercase it | `c.uppercaseChar()` |
| Whitespace? | `c.isWhitespace()` |

> 💡 A **fixed-size `IntArray(26)` or `IntArray(128)`** beats a `HashMap<Char, Int>`
> for letter frequencies — no boxing, no hashing, index by `c - 'a'`.

### Regex basics

```kotlin
Regex("\\d+").findAll(s).map { it.value }        // all digit runs
s.matches(Regex("[a-z]+"))                        // whole-string match → Boolean
s.replace(Regex("\\s+"), " ")                     // collapse whitespace
"a1b2".split(Regex("\\d")).filter { it.isNotEmpty() }  // ["a", "b"]
```

> `// Java note:` `Regex("...")` ≈ `Pattern.compile("...")`; `matches` ≈ full-match,
> whereas Java's `Matcher.find()` ≈ Kotlin `Regex.containsMatchIn(s)`.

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
val mid = (lo + hi) / 2            // ❌ lo + hi can overflow Int
val ok  = lo + (hi - lo) / 2       // ✅ or (lo + hi) ushr 1 for non-negative indices
val sum = a.sum()                  // ❌ Int sum overflows on large arrays
val s2  = a.sumOf { it.toLong() }  // ✅ accumulate in Long
val prod = x * y                   // ❌ if x, y ~1e5 → overflows Int (~1e10)
val p2  = x.toLong() * y           // ✅ widen BEFORE multiplying
```

> 💡 Widen **before** the operation, not after: `x.toLong() * y` is correct;
> `(x * y).toLong()` has already overflowed in `Int` before the cast.

⚠️ **`abs(Int.MIN_VALUE)` is still negative** — there is no positive counterpart in
two's complement, so it wraps back to `Int.MIN_VALUE`. Watch this in problems that
negate array values as a "visited" marker.

### Integer division and the negative-modulo trap

```kotlin
7 / 2        //  3   (truncates toward zero)
-7 / 2       // -3   (toward zero, not floor)
7 % 3        //  1
-7 % 3       // -1   ⚠️ NEGATIVE — Kotlin follows the sign of the dividend
```

**This is the single most common hashing/cycle bug.** If you index an array with
`x % m` and `x` can be negative, you get a negative index → crash or wrong bucket.

```kotlin
val r = ((x % m) + m) % m     // ✅ always in 0 until m
val r2 = Math.floorMod(x, m)  // ✅ same result, clearer intent (Int and Long overloads)
```

> `// Python note:` Python's `%` already floors (`-7 % 3 == 2`), so ported Python
> solutions that rely on that behaviour break in Kotlin. Wrap with `floorMod`.

### The math you keep reaching for

| Call | Meaning |
|---|---|
| `abs(x)` | absolute value *(import `kotlin.math.abs`)* |
| `minOf(a, b)` / `maxOf(a, b)` | 2-arg (or vararg) min/max |
| `min(a, b)` / `max(a, b)` | `kotlin.math` two-arg |
| `x.coerceIn(lo, hi)` | clamp to `[lo, hi]` |
| `x.coerceAtLeast(lo)` / `x.coerceAtMost(hi)` | one-sided clamp |
| `Math.floorMod(a, m)` | non-negative modulo |
| `Math.floorDiv(a, m)` | floor division |

### Bit operations

Kotlin uses **named infix functions**, not C-style symbols — a frequent porting bug.

| Kotlin | C / Java | Meaning |
|---|---|---|
| `a and b` | `a & b` | bitwise AND |
| `a or b` | `a \| b` | bitwise OR |
| `a xor b` | `a ^ b` | bitwise XOR |
| `a.inv()` | `~a` | bitwise NOT |
| `a shl n` | `a << n` | left shift |
| `a shr n` | `a >> n` | **arithmetic** right shift (sign-extends) |
| `a ushr n` | `a >>> n` | **logical** right shift (zero-fills) |

```kotlin
val bit   = (mask shr i) and 1          // read bit i
val set   = mask or (1 shl i)           // set bit i
val clear = mask and (1 shl i).inv()    // clear bit i
val toggle= mask xor (1 shl i)          // flip bit i
val lowest= mask and (-mask)            // isolate lowest set bit
```

| Utility | Kotlin (1.5+) | Java |
|---|---|---|
| Count set bits | `x.countOneBits()` | `Integer.bitCount(x)` |
| Highest set bit (as a power of two) | `x.takeHighestOneBit()` | `Integer.highestOneBit(x)` |
| Leading zeros | `x.countLeadingZeroBits()` | `Integer.numberOfLeadingZeros(x)` |
| Trailing zeros | `x.countTrailingZeroBits()` | `Integer.numberOfTrailingZeros(x)` |
| Binary string (debug) | `x.toString(2)` | `Integer.toBinaryString(x)` |

⚠️ **Operator precedence:** infix bit functions bind **tighter** than comparisons but
you should still parenthesise for readability and safety, e.g. write
`(mask and 1) == 1`, and note `1 shl 40` overflows `Int` — use `1L shl 40` for `Long`
masks (bitmask-DP over > 31 items).

### Doubles — never use `==`

```kotlin
if (abs(a - b) < 1e-9) { /* treat as equal */ }   // epsilon comparison
```

Floating error makes `0.1 + 0.2 == 0.3` **false**. Compare with an epsilon
(`1e-9` is a safe default for interview-scale inputs).

---

## 9. Nullability discipline in algorithm code

Kotlin's `?` makes linked-list and tree code noisier than Java's. The goal is code an
interviewer can read at a glance without a forest of `?.`.

**When `!!` is acceptable:** when an **invariant you just established** guarantees
non-null. Popping a non-empty stack, reading `.next` inside `while (node != null)`,
dereferencing after an explicit null check. `!!` documents "I have proven this is
non-null" — which is exactly true in tight algorithm code.

**Smart casts do the heavy lifting** for **local `var`s**:

```kotlin
var node: ListNode? = head
while (node != null) {          // inside the loop, `node` is smart-cast to non-null
    process(node.value)         // no ?. needed
    node = node.next            // reassignment is fine for a local var
}
```

⚠️ **Smart casts do NOT apply to mutable *properties*** (only local vars), because the
value could change between check and use. `node.next` is a property, so after
`while (node.next != null)` you still can't treat `node.next` as non-null — capture it:

```kotlin
val nxt = node.next ?: break    // capture to a val, then it's non-null
```

Other tools:

```kotlin
node.left?.let { queue.addLast(it) }        // act only if non-null
val v = map[key] ?: default                 // elvis for defaults
val head = map[key] ?: return               // elvis-return to bail early
lateinit var trie: TrieNode                 // "I'll set this before first use"
```

> 💡 For fast/slow pointers, the readable, compiling form is
> `while (fast != null && fast.next != null)` — the first conjunct smart-casts `fast`
> to non-null for the body; then use `fast.next!!` (property, so `!!` is required).
> See the [linked-list templates](26-templates.md#6-linked-lists).

---

## 10. Kotlin idioms that save interview time

| Idiom | Use it for | Example |
|---|---|---|
| **Destructuring** | unpack pairs/entries/arrays | `val (a, b) = pair`; `for ((k, v) in map)` |
| **`data class`** | tuple keys with free `equals`/`hashCode` | `data class Cell(val r: Int, val c: Int)` as a `HashMap` key |
| **`Pair` / `Triple`** | quick tuples | `1 to 2` builds a `Pair`; `.first`/`.second` |
| **`repeat(n) { }`** | do something n times | BFS level loop: `repeat(q.size) { ... }` |
| **Ranges** | clean loops | `for (i in 0 until n)`, `for (i in n - 1 downTo 0)`, `for (i in 0..n step 2)` |
| **`require` / `check`** | guard clauses | `require(k in 1..n)` |
| **Local functions** | recursion that closes over state | `fun dfs(u: Int) { ... }` inside the solver |
| **`tailrec`** | turn tail recursion into a loop (no stack growth) | `tailrec fun gcd(a, b) = ...` |
| **`run/let/also/apply`** | *sparingly* — scoping and chaining | `sb.apply { append(x); append(y) }` |

```kotlin
// Grid cell as a map key — data class gives structural equality for free:
data class Cell(val r: Int, val c: Int)
val seen = HashSet<Cell>()
seen.add(Cell(0, 0))
seen.contains(Cell(0, 0))     // true — value equality, not identity

// Destructuring an IntArray (component1..component5 exist for arrays):
val (x, y) = intArrayOf(3, 4)  // x = 3, y = 4
```

⚠️ **Encoding coordinates as an `Int`** (`r * cols + c`) is even cheaper than a `Cell`
and avoids allocation entirely in hot BFS/DFS loops — a common performance upgrade.

⚠️ Don't over-use scope functions. Nested `let`/`run`/`apply` in a solution is harder
for an interviewer to follow than plain code. Clarity is the deliverable.

---

## 11. JVM performance traps that cause TLE

These are correctness-preserving mistakes that still fail the clock. Any one can turn
an accepted solution into "Time Limit Exceeded".

```mermaid
flowchart TD
    T["Solution is logically O(n) but TLEs"] --> A["Boxing:<br/>List&lt;Int&gt; / Map&lt;Int,Int&gt;"]
    T --> B["String + in a loop<br/>→ O(n²)"]
    T --> C["substring in a loop<br/>→ O(n²)"]
    T --> D["removeAt(0) / front insert<br/>on ArrayList → O(n)"]
    T --> E["Deep recursion<br/>→ StackOverflow"]
    T --> F["Allocating inside<br/>the hot loop"]
```

| Trap | Why it's slow | Fix |
|---|---|---|
| `List<Int>`, `Map<Int, Int>`, `Set<Int>` in a hot path | every element **boxed** to `Integer`; cache-hostile, GC pressure | `IntArray`; for maps, `IntArray` as a direct-address table when keys are bounded |
| `s += c` / `result = result + x` in a loop | each `+` copies the whole string → **O(n²)** total | `StringBuilder().append(...)` once, `toString()` at the end |
| `s.substring(i, j)` inside a loop | each call copies → **O(n²)** | work with indices; compare via `s[i]`; hash rolling |
| `list.removeAt(0)` / inserting at front of `ArrayList` | shifts all elements → **O(n)** per call | use `ArrayDeque` (O(1) both ends); or iterate with an index/pointer |
| `java.util.Stack` | synchronised on every op | `ArrayDeque` |
| Deep recursion (n ~ 10⁵ linear chain) | JVM stack ~ a few thousand frames → **StackOverflowError** | convert to an explicit stack, or raise depth, or make it iterative |
| `pq.remove(x)` in a loop | O(n) linear scan each time | lazy deletion (skip stale entries on `poll`) |
| Allocating (`IntArray`, `Pair`, boxing) **inside** the innermost loop | GC churn dominates | hoist allocations out; encode coordinates as `Int` |
| `Array<Int>` where `IntArray` would do | boxing (see §2) | `IntArray` |

> ⚠️ **The rule of thumb:** the JVM does very roughly **10⁸ simple operations per
> second** in this setting — but boxing, cache misses, and allocation can quietly cost
> 5–20× per "operation", which is exactly why a "correct" O(n log n) can still TLE.
> When it does, look here first, not at your asymptotics. See the
> [complexity budget](27-cheatsheet.md#3-constraints-to-complexity).

---

## 12. One-page API recall / Java bridge

The panic-moment lookup. **Structure → make it → the three verbs you need → the Java
name** if you have to switch languages.

| I need… | Kotlin construction | Push / add | Pop / remove | Peek | Java type |
|---|---|---|---|---|---|
| Dynamic array | `ArrayList<Int>()` / `mutableListOf()` | `add(x)` | `removeAt(i)` | `a[i]` | `ArrayList<>` |
| Stack | `ArrayDeque<Int>()` | `addLast(x)` | `removeLast()` | `last()` | `ArrayDeque` (`push/pop/peek`) |
| Queue | `ArrayDeque<Int>()` | `addLast(x)` | `removeFirst()` | `first()` | `ArrayDeque` (`offer/poll/peek`) |
| Deque | `ArrayDeque<Int>()` | `addFirst/addLast` | `removeFirst/removeLast` | `first/last` | `ArrayDeque` |
| Min-heap | `PriorityQueue<Int>()` | `offer(x)` | `poll()` | `peek()` | `PriorityQueue<>` |
| Max-heap | `PriorityQueue<Int>(compareByDescending { it })` | `offer(x)` | `poll()` | `peek()` | `PriorityQueue<>(reverseOrder())` |
| Hash map | `HashMap<Int, Int>()` | `m[k] = v` | `m.remove(k)` | `m[k]` | `HashMap<>` |
| Hash set | `HashSet<Int>()` | `add(x)` | `remove(x)` | `contains(x)` | `HashSet<>` |
| Sorted map | `TreeMap<Int, Int>()` | `m[k] = v` | `pollFirstEntry()` | `firstKey`/`floorKey` | `TreeMap<>` |
| Sorted set | `TreeSet<Int>()` | `add(x)` | `pollFirst()` | `first`/`floor`/`ceiling` | `TreeSet<>` |
| String builder | `StringBuilder()` | `append(x)` | `deleteCharAt(i)` | `sb[i]` | `StringBuilder` |

**The five that most often go wrong under pressure:**

1. **Max-heap** = `PriorityQueue<Int>(compareByDescending { it })` (default is *min*).
2. **Negative modulo** → `((x % m) + m) % m` or `Math.floorMod(x, m)`.
3. **Bit ops are words**: `and`, `or`, `xor`, `shl`, `ushr`, `inv()` — not `& | ^ << >>> ~`.
4. **`ArrayDeque` not `Stack`**; know which verb-set (`addLast/removeLast` vs `push/pop`).
5. **`IntArray` not `Array<Int>`** for numbers; **`StringBuilder` not `+`** in loops.

> 💡 Pair this with the [copy-paste templates](26-templates.md) and the
> [cheatsheet](27-cheatsheet.md). This chapter is the *vocabulary*; the templates are
> the *sentences*; the cheatsheet is the *exam crib*.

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [24 · Competitive Programming](24-competitive-programming.md) | [README](README.md) | [26 · Copy-Paste Templates](26-templates.md) |
