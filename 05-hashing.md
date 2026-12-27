# 05 · Hashing

> **How to answer "have I seen this before?" in one step.** This chapter starts with the problem that
> makes the question expensive, builds a hash table from an ordinary array to solve it, and then covers
> what you need in order to trust one: which objects are safe as keys, which kind of map to choose, and
> when hashing is the wrong tool.

**First reading:** the opening example, how a hash table works, the `hashCode`/`equals` contract, the core
idioms, and worked problems 1–4. **Second reading:** the other map types, hash-flooding, rolling hash, and
worked problems 5–6. The cache in worked problem 5 uses a doubly linked list, which
[chapter 10](10-linked-lists.md) teaches in full.

**In this chapter:**
[The problem hashing solves](#the-problem-hashing-solves) ·
[How a hash table works](#how-a-hash-table-actually-works) ·
[hashCode / equals contract](#the-hashcode--equals-contract) ·
[Core idioms](#core-idioms-with-templates) ·
[Map & set variants](#hashmap-vs-linkedhashmap-vs-treemap-vs-hashset) ·
[HashMap vs sort vs count array](#hashmap-vs-sorting-vs-count-arrays) ·
[When hashing is wrong](#-when-hashing-is-the-wrong-answer) ·
[Rolling hash](#rolling-hash--rabin-karp) ·
[Question decoding](#question-decoding) ·
[Problem set](#-problem-set--hashing) ·
[Problem index](#-problem-index)

---

## The problem hashing solves

A form must reject an email address that is already registered. You have the registered addresses in a
list, in the order people signed up.

**The slow way** is to compare the new address with every address in the list. One check on a million
addresses is up to a million comparisons. (We count comparing two short addresses as one step; for long texts the
length matters too, as we will see.) If you are importing a file and must check every new address against all
the earlier ones, that is the pair loop from [chapter 03](03-complexity-analysis.md#start-by-counting-steps):
`n(n − 1)/2` comparisons, O(n²).

```kotlin
fun hasDuplicateSlow(emails: List<String>): Boolean {
    for (second in emails.indices)
        for (first in 0 until second)
            if (emails[first] == emails[second]) return true
    return false
}
```

**What is repeated?** Every new address starts a fresh walk past the same old ones. The list knows the
*order* people signed up in, which nobody asked about, and knows nothing about *where* a given address would
be, which is the only thing we want.

Chapter 04 showed that an array answers "what is at position 47?" instantly. So here is the idea: **turn the
address itself into a position.** Take a rule that converts any address to a number between 0 and 7, make an
array with 8 slots, and store each address in the slot its number names. To check an address, compute its
number and look in that one slot. For illustration, let the rule be "length of the whole address, remainder after dividing by 8":

| Address | Length | Slot |
|---|---:|---:|
| `ann@x.in` | 8 | 0 |
| `ravi@x.in` | 9 | 1 |
| `meera@x.in` | 10 | 2 |
| new: `ann@x.in` | 8 | 0 → already there, duplicate |
| new: `bob@x.in` | 8 | 0 → occupied, but by a *different* address |

The last row is the catch. Different addresses can get the same number, so the slot has to hold more than one
item, and we must still compare the real addresses at the end. But we compare with one or two items rather than
a million. If the rule spreads addresses evenly and there are enough slots, almost every slot holds at most a
few.

That is a **hash table**. The rule is a **hash function**, the slots are **buckets**, and two keys in one
bucket is a **collision**. Kotlin's `HashSet` stores keys only; `HashMap` stores a value with each key. The
import becomes one pass:

```kotlin
fun hasDuplicate(emails: List<String>): Boolean {
    val seen = HashSet<String>()
    for (email in emails)
        if (!seen.add(email)) return true     // add() returns false if it was already there
    return false
}
```

It is right because of what `seen` contains: before each check, exactly the addresses read so far. Its cost is
O(n) *on average*, using O(n) extra memory. The rest of the chapter is about that phrase "on average", and about
what a good rule needs.

---

## How a hash table actually works

### Hash function → bucket index → collision handling

**In one line.** A hash table is an **array of buckets**; a hash function maps a key
to a bucket in O(1), and a collision-handling scheme deals with two keys landing in
the same bucket (a **collision** occurs when two distinct keys produce the same bucket index).

> 🌍 **Real-world analogy.** A cloakroom with 16 numbered racks. Instead of searching
every coat, the attendant computes a rack number from your ticket
(`ticket mod 16`) and walks straight there. Usually your coat is alone on the rack
(O(1)); occasionally two tickets map to the same rack and a few coats hang together
(a short scan). If the cloakroom gets crowded, they add more racks and re-hang
everything.

**🧠 Why it works — the mechanism, step by step.**

1. **Hash the key.** `key.hashCode()` produces a 32-bit `Int`. For the text `"ab"` it is
   `97 × 31 + 98 = 3105`: each character's code is added after multiplying the total so far by 31.
   `HashMap` then *spreads* the number, combining its upper 16 bits with its lower 16
   (`h xor (h ushr 16)`, where `ushr` shifts the binary digits right and `xor` combines two numbers digit by digit), because the next step looks only at the lowest bits and some keys differ only in
   the upper ones.
2. **Map to a bucket.** We need a number from 0 to `n − 1`. A remainder would do: `Math.floorMod(hash, n)`,
   not `hash % n`, because a hash code can be negative and `%` would then give a negative position. Java's `HashMap`
   always has a power of two buckets, which allows a shortcut. In binary 3105 is `110000100001`, and 16 buckets need only
   its last four digits, `0001`, which is 1. The operation `and` with `n − 1` (15, or `1111`) keeps exactly those digits. It is
   faster than dividing and never negative.
3. **Handle collisions.** Two distinct keys can hash to the same bucket. The two
   strategies:
   - **Separate chaining** (Java/Kotlin HashMap): each bucket is a linked list (or
     tree). Collisions append to the list.
   - **Open addressing** (e.g. Python's `dict`, Java's `IdentityHashMap`, and Rust's `HashMap`): no lists.
     If the slot is taken, look in another slot by a fixed rule, such as "the next one along" (*linear
     probing*), until you find the key or an empty slot.
4. **Lookup.** Hash → bucket → scan the (short) chain comparing with `equals`. If
   the hash is good and the table isn't overloaded, the chain has ~1 element →
   **O(1) average**.

```mermaid
flowchart LR
    keyObject["key"] -->|hashCode| rawHash["32-bit hash"]
    rawHash -->|"spread: h ^ (h >>> 16)"| spreadHash["spread hash"]
    spreadHash -->|"(n-1) & hash"| bucketIndex["bucket index"]
    bucketIndex --> bucketContents["bucket: chain or tree"]
    bucketContents -->|"equals scan"| storedValue["value"]
```

**🤔 In plain English.**

| Stage | What happens | Cost |
|-------|--------------|------|
| `hashCode()` | key → 32-bit int | O(1) (O(k) for a length-k string) |
| spread + mask | int → bucket index | O(1) |
| bucket scan | compare with `equals` | O(1) avg, O(chain) worst |

**Small state example.** Use a toy table of 4 buckets with `bucket = key mod 4`.
Insert keys `2` and `6`:

| operation | bucket | bucket state | result |
|-----------|--------|--------------|--------|
| `put(2, "A")` | 2 | `(2,A)` | inserted |
| `put(6, "B")` | 2 | `(2,A) → (6,B)` | collision handled by a short chain |
| `get(6)` | 2 | compare key 2, then key 6 | returns `"B"` |

The example uses a simple hash only to show movement. Real `HashMap` also spreads
the hash before choosing a bucket.

### Load factor, resize/rehash

**🧠 Why resizing keeps it O(1).** If the table kept 16 buckets while you added a million keys, each bucket
would hold about 62,500 of them and we would be back to scanning. The **load factor** (the ratio of stored elements
to total bucket capacity: `α = size / capacity`) measures crowding. Java's default
threshold is **0.75**: when `size > capacity × 0.75`, the table **doubles** and every
entry is **rehashed** into the bigger table. Keeping `α` bounded keeps the average
chain length bounded by a constant, which is *why* average lookup stays O(1).
Resizing is O(n) but rare (geometric growth — same
[amortisation argument as dynamic arrays](04-arrays-and-strings.md#dynamic-array-growth--amortised-o1-append)),
so it amortises to O(1) per insert (averaging the occasional O(n) table copy over all the cheap O(1) operations).

> 💡 If you know roughly how many entries you will add, say so at the start and avoid the resizes. The number you pass is
> the number of *buckets*, so divide by the load factor and round up:
> `HashMap<String, Int>(kotlin.math.ceil(expectedSize / 0.75).toInt())`. Passing just `expectedSize` may cause one resize near the
> end.

**Resize state change.** With capacity `4` and threshold `4 × 0.75 = 3`, inserting
the fourth entry crosses the threshold. The table grows to capacity `8`, then each
existing key is placed into a bucket again. The one resize costs O(n), but many
ordinary inserts happen between resizes.

**What the load factor does to speed.** Assume each key is equally likely to land in any bucket, independently of the others.
Then these are the textbook estimates. With chaining, a successful lookup compares
about `1 + α/2` keys: 1.4 at `α = 0.75`, and only 1.5 at `α = 1`, so chaining degrades gently. With linear
probing, occupied slots clump together, and a lookup for an *absent* key examines about
`½(1 + 1/(1 − α)²)` slots: 2.5 at half full, 8.5 at 0.75, and 50.5 at 0.9. That is why open-addressing tables
must resize before they are nearly full. In return they avoid a separate object per entry and keep neighbours
in the same cache line, so at sensible loads they are often faster and smaller. The choice between the two is
memory layout against tolerance of crowding, not a difference in O notation.

### Average O(1), worst O(n), and Java 8's treeify to O(log n)

**🧠 Why worst case is O(n) — and how Java 8 softens it.** If *every* key hashes to
the *same* bucket (a terrible hash, or an **adversarial input** crafted to
collide — input deliberately chosen by an attacker or contest judge to exploit a known hash function),
all `n` entries pile into one chain and lookup degrades to **O(n)** — a
linear scan. Java 8 added a safety net: when a bucket crosses the implementation's
**treeification threshold** *and* the table capacity is **≥ 64**, that bucket converts ("treeifies":
a tree arranged so that each comparison rules out about half of what is left, as in the halving game of
chapter 03) from a linked list into a **red-black tree**.
(Below capacity 64 it resizes instead.) For mutually `Comparable` keys, this can reduce lookup in that
bucket to O(log n). It is not an unconditional guarantee: if many non-`Comparable` keys also have the
same hash, lookup may still inspect many nodes and approach O(n).

```mermaid
stateDiagram-v2
    [*] --> Chain: few collisions
    Chain --> Tree: adding to a chain of 8 or more AND capacity >= 64
    Tree --> Chain: 6 or fewer left after a resize
    note right of Chain
        O(1) average lookup
        O(n) if all collide
    end note
    note right of Tree
        red-black tree
        O(log n) when keys are orderable
    end note
```

**⏱️ Complexity.**

| Operation | Average | Tree bin with orderable keys | Same-hash non-orderable keys |
|-----------|---------|------------------------------|------------------------------|
| `get` / `put` / `contains` | **O(1)** | O(log n) | O(n) |
| iterate all | O(n + capacity) | — | — |
| resize | O(n) amortised into inserts | — | — |

Space **O(n)** entries + unused bucket slots (so ≥ `n / 0.75` array slots).

**🎯 How to recognise it matters.** "Why is HashMap average O(1) but sometimes
slow?", "what happens on a collision?", "can a HashMap be O(n)?" — all answered by
buckets + load factor + treeify.

**🐛 Bugs & edge cases.**
- A `hashCode` that returns a constant (e.g. `return 0`) is *correct* but makes the
  map O(n) — every key collides. Legal, catastrophic.
- Iteration order is **unspecified** and changes across resizes — never rely on it.

**🎤 How interviewers probe it.**
- *"Walk me through what `map.get(key)` does internally."* → hash → spread → mask →
  bucket → equals scan.
- *"Chaining vs open addressing?"* → lists per bucket vs probing; open addressing
  is cache-friendlier but degrades badly at high load factor. Deleting also needs care: a search stops at an empty
  slot, so simply emptying one can hide keys that were pushed past it. Either leave a "deleted" marker (a *tombstone*) or move
  the later keys back.
- *"Worst-case complexity of HashMap on the JVM?"* → O(log n) per bucket since Java
  8 treeify (for `Comparable` keys), else O(n).
- *"How does it stay O(1) as it grows?"* → load factor 0.75 + doubling + rehash.

**Three traps at work rather than in interviews.**

- *Changing a map while looping over it.* Calling `map.remove(key)` inside `for ((key, value) in map)` usually
  throws `ConcurrentModificationException`, even on one thread. Use `map.entries.removeIf { … }` or collect the
  keys first.
- *Sharing a map between threads.* `HashMap` has no protection: two simultaneous inserts can lose one of them.
  Use `ConcurrentHashMap`, and use its `merge` or `compute` for updates, because "read, add one, write back" is
  still three separate steps.
- *Small maps on Android.* [`SparseArray`](https://developer.android.com/reference/android/util/SparseArray) keeps `Int` keys in
  a sorted array and finds them by halving, which avoids wrapping each key in an object.
  [`ArrayMap`](https://developer.android.com/reference/android/util/ArrayMap) does the same with the keys' hash codes. Both use less
  memory than `HashMap`, but inserting may shift many entries, and the documentation says they are generally slower and are not
  meant for large collections.

> 🏭 **Where this is actually used.** Language runtime symbol tables (variable and function lookups in Python, JavaScript, and Kotlin/JVM), database query engines (hash joins when joining large relational tables), and in-memory key-value caches (Memcached, Redis).
> 📖 **Go deeper:** [Hash table (Wikipedia)](https://en.wikipedia.org/wiki/Hash_table) · [VisuAlgo · Hash Table](https://visualgo.net/en/hashtable) · [Java · HashMap](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/HashMap.html)

---

## The `hashCode` / `equals` contract

### The contract and why mutable keys are a bug

**In one line.** `equals` decides whether two keys count as the same; `hashCode` decides the bucket — and they
**must agree**, or the map loses your entries.

> 🌍 **Real-world analogy.** A library catalogue card with a call number. The call number
(`hashCode`) directs the librarian to a specific shelf; the title and author (`equals`)
distinguish the exact book from others on that shelf. If someone rewrites the call number
on the card after the book is shelved, you will search the wrong shelf and conclude the book
is missing.

**🧠 Why it works — the three laws.** For a hash table to function, three rules bind
`equals` and `hashCode`:

1. **If `a.equals(b)` then `a.hashCode() == b.hashCode()`.** (Equal objects → same
   bucket, or lookup would search the wrong bucket and miss.)
2. **`hashCode` must be consistent** — the same object returns the same value while
   it's in the map.
3. (The converse is *not* required: unequal objects *may* share a hash code — that's
   just a collision, handled by the chain.)

Break law 1 and `map.get(equalKey)` looks in a different bucket than where the value
was stored → **silent miss**. Break law 2 (a **mutable key** whose `hashCode`
changes after insertion) and the entry is now "filed" under its old bucket but
computes a new bucket on lookup → **`get` and `remove` no longer find it**, although it still appears when you loop
over the map and still takes up memory.

```kotlin
fun demoLostKey() {
    val key = mutableListOf(1, 2)
    val names = HashMap<List<Int>, String>()
    names[key] = "first"
    key.add(3)                       // the key's hash code has changed
    println(names[key])              // null: the stored hash no longer matches the key's
    println(names[listOf(1, 2)])     // null: right bucket, but the stored key is no longer equal
    println(names.size)              // 1: the entry is still there
}
```

```mermaid
flowchart TD
    insertKey["put(key, value)<br/>hash → bucket 3"] --> mutateKey["mutate key's fields"]
    mutateKey --> changedHash["hashCode now → bucket 7"]
    changedHash --> lookupKey["get(key) searches bucket 7"]
    lookupKey --> missingEntry["entry is in bucket 3 → NOT FOUND ❌"]
```

**🤔 In plain English.**

| Rule | If you break it | Symptom |
|------|-----------------|---------|
| equal ⇒ same hashCode | put in one bucket, seek in another | `get` returns null for a present key |
| hashCode stable while in map | mutable key relocates | entry cannot be found or removed by key |
| override `equals` ⇒ override `hashCode` | default identity hashCode | logically-equal keys don't match |

**⚠️ The classic bug:** override `equals` but forget `hashCode`. Now two "equal"
objects have different (identity-based) hash codes, land in different buckets, and
the map treats them as distinct. Always override **both** together.

### Kotlin `data class` gives you both for free

A Kotlin `data class` **auto-generates
`equals`, `hashCode`, `toString`, `copy`, and `componentN`** from the properties in
the primary constructor. So a correct, contract-abiding composite key is one line:

```kotlin
data class Cell(val row: Int, val col: Int)     // equals + hashCode: free & correct

fun demoCellSet() {
    val visited = HashSet<Cell>()
    visited.add(Cell(1, 2))
    println(Cell(1, 2) in visited)              // true — value equality works
}
```

A plain `class` compares by identity: two separate `Cell(1,2)` objects would *not* be equal, so the lookup above would
return false. (That is right for keys that really are individual objects, such as open connections.) One limit: a `data class`
compares each property with that property's own `equals`, so a property that is an array is still compared by identity. Furthermore, set insertion is **idempotent**
(repeating `visited.add(Cell(1, 2))` leaves the set in the exact same state and returns `false`).

**Safe-key procedure.**

1. Choose the fields that define when two keys mean the same thing.
2. Keep those fields unchanged while the key is stored in the map.
3. Prefer a `data class`, which generates matching `equals` and `hashCode`.
4. Check the contract with two separate but equal objects, as the `Cell` example
   does.

### `Pair` / `Triple` / data class as composite keys — and the cost

`Pair` and `Triple` are data classes too, so they work as keys out of the box:

```kotlin
fun demoPairKey() {
    val memo = HashMap<Pair<Int, Int>, Long>()  // memoise on (row, col)
    memo[1 to 2] = 42L
}
```

**The cost.** Every composite key creates an object in heap memory, and
its `hashCode` must read each component. In a loop that creates millions of keys,
this adds work and gives the garbage collector more objects to clean up. Two faster
alternatives when the ranges are small:

- **Encode into a single number:** `val key = row.toLong() * colCount + col` (or
  `(row shl 16) or col` when both are non-negative and fit in 16 bits) — one number instead of an object with two fields. A
  `HashMap<Long, …>` still wraps each key in a `Long` object, but hashing and comparing it is simpler.
- **Use a 2D array** `Array(rowCount) { LongArray(colCount) }` when indices are dense.

**🤔 In plain English.**

| Composite key | Correctness | Speed | Use when |
|---------------|-------------|-------|----------|
| `data class` / `Pair` | ✅ free & correct | allocates per key | clarity, sparse keys |
| encoded `Long` (`row*colCount+col`) | ✅ if no collisions in encoding | one boxed number per key | ranges small enough to combine |
| 2D primitive array | ✅ | fastest | dense `0..n` indices |

**⏱️ Complexity.** `hashCode`/`equals` on a `data class` costs the sum of its fields' costs; on a `String`
it's O(length) (`String.hashCode` is cached after its first computation; `equals` is not). Composite-key map ops are O(1)
average *plus* the per-key hashing/allocation constant.

**🎯 How to recognise it.** "Memoise on two indices", "visited set of coordinates",
"group by a tuple" → composite key (data class / `Pair` / encoded int).

**🐛 Bugs & edge cases.**
- Overriding `equals` without `hashCode` (or vice versa) — the #1 real-world hash
  bug. Data classes prevent it.
- Using a **mutable** object (e.g. a `MutableList`, or a `var`-heavy class) as a key,
  then mutating it — lost entry.
- `Array<T>` uses **identity** hashCode/equals (not content!) — never use a raw
  `IntArray`/`Array` as a map key; convert to a `List` or encode it.
- Encoding collision: `r * C + c` needs `C` to exceed the max column, or distinct
  `(r,c)` can collide.

**🎤 How interviewers probe it.**
- *"You override `equals`; what else must you do?"* → override `hashCode`
  consistently (Google/Amazon staple).
- *"Why is a mutable key dangerous?"* → hashCode changes → entry unreachable.
- *"How do you key a map on a pair of ints efficiently?"* → encode to a `Long`, or
  `data class`; discuss the allocation trade-off.
- *"Is `IntArray` a valid HashMap key?"* → no, identity semantics; wrap or encode.

> 🏭 **Where this is actually used.** Content-addressed storage (Git commit SHAs and IPFS content identifiers), distributed caches where hash keys route requests across cluster nodes, and the hash indexes and hash joins of databases, which need equal keys to produce equal hashes.
> 📖 **Go deeper:** [Sedgewick · Hash tables](https://algs4.cs.princeton.edu/34hash/) · [Kotlin · Data classes](https://kotlinlang.org/docs/data-classes.html)

---

## Core idioms with templates

Most hashing solutions are one of four small patterns. They differ only in what an entry *means*, so decide
that first and say it in a sentence: "`count[word]` is how often `word` appeared in what I have read".

**Shared procedure.**

1. Say what one map entry means.
2. For each input item, ask the map the question needed for the answer.
3. Update the answer from that lookup.
4. Insert or update the current item so the invariant is ready for the next step.

### Frequency counting

**🧠 Why it works.** A `Map<T, Int>` (or size-26 array for letters) records "how many
of each" in one O(n) pass — the foundation of anagrams, top-k, majority element,
and more. Kotlin gives three idioms:

```kotlin
fun demoFrequencyCounting(words: List<String> = listOf("a", "b", "a", "c", "b", "a")) {
    // 1) getOrDefault — explicit and clear
    val getOrDefaultCounts = HashMap<String, Int>()
    for (word in words) getOrDefaultCounts[word] = getOrDefaultCounts.getOrDefault(word, 0) + 1

    // 2) merge — one-call "insert or combine" (HashMap is still not thread-safe)
    val mergeCounts = HashMap<String, Int>()
    for (word in words) mergeCounts.merge(word, 1, Int::plus)    // mergeCounts[word] = (old ?: 0) + 1

    // 3) groupingBy().eachCount() — the one-liner (returns Map<String,Int>)
    val groupedCounts = words.groupingBy { word -> word }.eachCount()        // {a=3, b=2, c=1}
    println(groupedCounts)
}

// For letters, a primitive array beats a map:
fun letterCounts(text: String) =
    IntArray(26).also { counts -> for (character in text) counts[character - 'a']++ }
```

> `getOrPut(key) { default }` is the other workhorse — returns the existing value or
> inserts and returns the default. Perfect for "map to a list": `groups.getOrPut(key)
> { mutableListOf() }.add(value)`.

### Seen-set, index map, complement lookup

```kotlin
// Seen-set: detect a repeat (Contains Duplicate, LC 217)
fun hasDuplicate(numbers: IntArray): Boolean {
    val seen = HashSet<Int>()
    for (number in numbers) if (!seen.add(number)) return true       // add returns false if present
    return false
}

// Index map + complement: Two Sum (LC 1) — see the arrays chapter for the full walk
fun twoSum(numbers: IntArray, target: Int): IntArray {
    val indexByNumber = HashMap<Long, Int>()
    for (index in numbers.indices) {
        val number = numbers[index].toLong()
        indexByNumber[target.toLong() - number]?.let { previousIndex -> return intArrayOf(previousIndex, index) }
        indexByNumber[number] = index
    }
    return intArrayOf()
}
```

**Two Sum state change** for `numbers = [2,7,11,15]`, `target = 9`:

| `index` / value | needed value | earlier index map before insert | action |
|-------------|--------------|---------------------------------|--------|
| `0 / 2` | 7 | `{}` | not found; store `2→0` |
| `1 / 7` | 2 | `{2→0}` | found index 0; return `[0,1]` |

Looking up before inserting is important. It prevents the current element from
using itself unless an earlier copy really exists.

> 💡 `HashSet.add` returns `false` if the element was already present — a clean way
> to detect duplicates without a separate `contains` call (one hash, not two).

### Grouping by a canonical key

**🧠 The core idea.** Two items belong in the same group exactly when they share a
**canonical key** — a normalised form that's identical for all members (a standard
representative format that strips away superficial differences such as letter order). For anagrams
the canonical form is "the multiset of letters", which you can represent two ways:

| Canonical key | Build cost per word (length k) | Trade-off |
|---------------|-------------------------------|-----------|
| **sorted string** (`"eat"→"aet"`) | O(k log k) sort | simplest, a bit slower |
| **26-count signature** (`"#1#0#1…"`) | O(k) count | faster, more code |

```kotlin
// Group Anagrams (LC 49) — sorted-string key (simplest)
fun groupAnagrams(words: Array<String>): List<List<String>> {
    val groups = HashMap<String, MutableList<String>>()
    for (word in words) {
        val key = word.toCharArray().also { characters -> characters.sort() }.concatToString()  // canonical
        groups.getOrPut(key) { mutableListOf() }.add(word)
    }
    return groups.values.toList()
}
```

### Prefix-sum + hashmap for subarray problems

Covered in depth in [arrays](04-arrays-and-strings.md#subarray-sum-equals-k-with-a-hashmap):
map running prefix sums to their frequency so "subarray with sum k" (with
negatives) becomes O(n). This is *the* place hashing beats
[sliding window](06-two-pointers-and-sliding-window.md#the-monotonicity-requirement-the-crux).

In short: keep a running total, and for each position ask how many earlier totals equal
`running − target`. The map means *total → number of earlier positions with that total*, and it starts as
`{0: 1}` for the empty stretch before the first element. Chapter 04 has the brute force it comes from, the
code, and two traces.

**The four patterns side by side.**

| Pattern | What it stores | Question signals and legal conditions | Invariant and example output |
|---------|----------------|----------------------------------------|------------------------------|
| **Frequency map** | `value → count` | "how many?", "most common"; use a count array if the key range is small | After `i` items, every stored count equals its count in the first `i` items. `["a","b","a"] → {a=2,b=1}` |
| **Seen set / index map** | presence or `value → earlier index` | "seen before?", "return pair indices"; query before inserting when one item cannot pair with itself | The state contains exactly the earlier items. `[2,7], target=9 → [0,1]` |
| **Canonical grouping** | `standard key → group` | "group equivalent items"; the key must be equal exactly when the items belong together | Each group contains exactly the items that mean the same thing for this problem. `["eat","tea","bat"] → [[eat,tea],[bat]]` |
| **Prefix sum + map** | `prefix sum → number of earlier positions` | exact subarray sum, especially with negatives | Before processing the current prefix, the map counts all earlier prefixes. `[1,1,1], k=2 → 2` |

**⏱️ Complexity.** Counting, seen-sets, index maps and running totals are **O(n)** average time and **O(n)** space,
or O(1) space when counting over a fixed alphabet. That treats hashing one key as one step; for text keys, multiply by their length. Grouping by sorted key is O(n·k log k); by count-signature O(n·k).

**🎯 How to recognise them.** "count occurrences / most frequent" → frequency map.
"seen before?" → hashset. "pair summing to X / complement" → index map. "bucket
rearrangements together" → canonical key. "subarray sum/count with negatives" →
prefix + map.

**🐛 Bugs & edge cases.**
- `merge` needs a non-null remapping; `Int::plus` is fine. With nullable values,
  guard.
- Frequency `Map<Char,Int>` vs `IntArray(26)` — the array is faster and sidesteps
  boxing; use it whenever the alphabet is fixed.
- `groupingBy{}.eachCount()` returns a **read-only** `Map` type. Build a `HashMap` yourself if you need to change
  the counts afterwards.

**🎤 How interviewers probe it.**
- *"Anagram grouping — sorted key vs count key, which and why?"* → count key O(k)
  beats sort O(k log k) for long words; sorted key is simpler to write.
- *"Top K frequent — better than sorting all counts?"* → bucket sort by frequency or
  a size-k heap → O(n) / O(n log k). (LC 347, worked below.)

> 🏭 **Where this is actually used.** Web analytics aggregators (frequency maps for top requested endpoints), security audit logging (canonical key grouping for stack traces), and streaming transaction monitors (prefix-sum complement lookups for anomaly detection).
> 📖 **Go deeper:** [Kotlin · Map operations](https://kotlinlang.org/docs/map-operations.html) · [NeetCode · Arrays & Hashing](https://neetcode.io/practice)

---

## HashMap vs LinkedHashMap vs TreeMap vs HashSet

### Choosing the right map

**In one line.** Pick by what you need *besides* lookup: nothing → `HashMap`;
insertion/access order → `LinkedHashMap`; sorted order & range queries → `TreeMap`;
membership only → `HashSet`.

> 🌍 **Real-world analogy.** A phone contacts app (`HashMap` — instantaneous direct lookup by name),
a recent-calls log (`LinkedHashMap` — maintains the chronological order of interactions for quick eviction),
a volume of an encyclopedia (`TreeMap` — ordered alphabetically so you can find the nearest topic or scan
a range), and a VIP party guest list (`HashSet` — only answers whether someone is on the list).

**🧠 Why they differ.** All store key→value, but the *ordering structure* they
maintain changes the cost and the powers:

- **`HashMap`** — bucket array, **no order**, O(1) average. The default.
- **`LinkedHashMap`** — a HashMap **plus a doubly-linked list** threading entries in
  **insertion order** (or **access order** if constructed with `accessOrder = true`).
  Still O(1); the linked list makes iteration predictable and enables **Least Recently Used (LRU)**
  eviction (`removeEldestEntry`).
- **`TreeMap`** — a **red-black tree**, which is a balanced binary search tree keyed
  by sort order. O(log n) per op, but gives you **navigation**: `firstKey`,
  `lastKey`, `floorKey` (largest ≤ x), `ceilingKey`
  (smallest ≥ x), `headMap`/`tailMap`/`subMap` **range queries**. This is the tool
  when hashing *can't* help (order/range).
- **`HashSet`** — a `HashMap` with dummy values; membership in O(1). (`TreeSet` and
  `LinkedHashSet` mirror the map variants.)

```mermaid
flowchart TD
    chooseStructure{"What do you need<br/>beyond lookup?"} -->|nothing| hashStructure["HashMap / HashSet<br/>O(1), no order"]
    chooseStructure -->|"keep insertion/access order"| linkedStructure["LinkedHashMap<br/>O(1) + linked list → LRU"]
    chooseStructure -->|"sorted order / range / floor-ceil"| treeStructure["TreeMap / TreeSet<br/>O(log n), navigable"]
```

**🤔 In plain English (complexity & powers table).**

| Structure | get/put | Order | Extra powers | When it wins |
|-----------|---------|-------|--------------|--------------|
| `HashMap` | O(1) avg | none | — | default lookup |
| `LinkedHashMap` | O(1) avg | insertion or **access** | LRU eviction | caches, dedup-preserving-order |
| `TreeMap` | O(log n) | **sorted** | floor/ceil, range, min/max | order & range queries |
| `HashSet` | O(1) avg | none | — | membership / dedup |
| `TreeSet` | O(log n) | sorted | floor/ceil, range | sorted unique set |

**Choice procedure.**

1. If you only need "is this key present?", choose a set.
2. If reads must update most-recent order, choose access-order `LinkedHashMap`.
3. If you need sorted keys, nearest keys, or ranges, choose `TreeMap`/`TreeSet`.
4. Otherwise choose `HashMap`/`HashSet`.

```kotlin
fun demoOrderedMaps() {
    // LinkedHashMap in access-order mode = a ready-made LRU cache:
    val capacity = 3
    val leastRecentlyUsedCache = object : java.util.LinkedHashMap<Int, Int>(16, 0.75f, /* accessOrder = */ true) {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>) = size > capacity
    }
    leastRecentlyUsedCache[1] = 10

    // TreeMap navigation the HashMap can't do:
    val treeMap = java.util.TreeMap<Int, String>()
    treeMap[10] = "a"; treeMap[20] = "b"; treeMap[30] = "c"
    treeMap.floorKey(25)     // 20  (largest key <= 25)
    treeMap.ceilingKey(25)   // 30  (smallest key >= 25)
    treeMap.headMap(25)      // {10,20}  range query
}
```

**🎯 How to recognise which.** "Most recent / evict oldest" → `LinkedHashMap`
(access-order). "Next greater/smaller key", "keys in a range", "iterate sorted" →
`TreeMap`. "Preserve first-seen order while deduping" → `LinkedHashSet`. Otherwise
`HashMap`/`HashSet`.

**🐛 Bugs & edge cases.**
- Kotlin's `mutableMapOf()` returns a **`LinkedHashMap`** (predictable iteration!),
  while `HashMap()` explicitly does not guarantee order. If you *rely* on order, be
  explicit; if you *test* order accidentally, know why it passes.
- `TreeMap` needs `Comparable` keys or a `Comparator`. With natural ordering, a
  `null` key throws; a custom comparator would have to handle `null` explicitly.
  `HashMap` allows one `null` key.
- Access-order `LinkedHashMap` mutates order on `get` — iterating during reads can
  surprise you.

**🎤 How interviewers probe it.**
- *"Design an LRU cache."* → `LinkedHashMap` access-order, or HashMap + doubly
  linked list by hand (LC 146; they often want the by-hand version).
- *"Find the smallest key ≥ x among a dynamic set."* → `TreeMap.ceilingKey`
  (HashMap can't).
- *"Dedup a stream but keep first-seen order."* → `LinkedHashSet`.
- *"Why is TreeMap O(log n) not O(1)?"* → it's a balanced binary search tree (BST), ordering costs.

> 🏭 **Where this is actually used.** `LinkedHashMap` access-order powers in-memory caches like Android's `LruCache` and OkHttp's disk response cache. Ordered maps such as `TreeMap` back range queries and indexes that need floor, ceiling and successor lookups rather than plain key equality.
> 📖 **Go deeper:** [Java · LinkedHashMap](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/LinkedHashMap.html) · [Java · TreeMap](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/TreeMap.html)

---

## HashMap vs sorting vs count arrays

These choices solve many of the same count, group, and duplicate problems. They
work under different conditions.

| Choice | Wins when | Loses when | Typical complexity |
|--------|-----------|------------|--------------------|
| **`HashMap` / `HashSet`** | Keys are large, strings, pairs, or spread across a large range; input order must stay unchanged | You need sorted/range queries, guaranteed worst-case time, or very low memory overhead | O(n) expected time, O(u) space, where `u` is the number of distinct keys |
| **Sort then scan** | Reordering is allowed; equal or consecutive values become easy to scan when adjacent | Original indices/order must stay unchanged, or the target is strict O(n) time | O(n log n) time, O(1)–O(n) extra depending on the sort |
| **Count array** | Keys are from a small known range (`'a'..'z'`, `0..1000`) | Values are unbounded, spread out, or made from several fields | O(n + range), O(range) space; usually the smallest constants |

**Decision rule.**

1. If the key range is fixed and small, start with an `IntArray` of counts.
2. Otherwise, if exact membership/frequency is enough and order is irrelevant, use
   hashing.
3. If you need related values next to each other, range queries, or guaranteed
   worst-case time, sort static data or use a tree for changing data.

> A count array is not simply a faster map. It works only when every key becomes a
> safe array index. Sorting is not simply a slower map. It places related values
> next to each other and avoids hash collisions.

---

## ⚠ When hashing is the WRONG answer

Once hashing works for you it becomes the first thing you try. Four requirements make it the wrong tool,
and hostile input makes it dangerous.

**🧠 Why hashing fails these.** A hash table deliberately **destroys order** to buy
O(1) lookup. So anything that *needs* order or *needs* a guarantee is out:

| You need… | Why HashMap fails | Use instead |
|-----------|-------------------|-------------|
| **Sorted iteration / min / max** | buckets have no order | `TreeMap`/`TreeSet` (O(log n)), or sort |
| **Range queries** ("keys in [a,b]", floor/ceil, next-greater) | can't scan a hash by value | `TreeMap`, Fenwick/segment tree |
| **Worst-case guarantee** (real-time, adversarial) | O(n) if collisions pile up | balanced binary search tree (BST) (`TreeMap`), guaranteed O(log n) |
| **Order of insertion preserved** | unspecified iteration order | `LinkedHashMap`/`LinkedHashSet` |

### Adversarial hash collisions (and the fix)

**🧠 The attack.** Competitive-programming judges (and real attackers — the 2011
"hash-flooding" denial-of-service attack) exploit that Java's `String.hashCode` is
a **fixed, public formula**. `"Aa"` and `"BB"` both hash to 2112, so any string built from those two blocks
collides with every other one of the same length: ten blocks give 1,024 colliding strings. With such keys you
can put everything in the **same bucket**, collapsing a
`HashMap<String, …>` to a single chain and turning an O(n) algorithm into
**O(n²)** (Java 8's tree buckets soften this to about O(n log n) for strings, because strings can be
ordered) — a Time-Limit-Exceeded (TLE) verdict, or a server denial of service. (This is why you
sometimes see an otherwise-correct `HashMap` solution hit a time limit exceeded (TLE) failure on Codeforces but a
`TreeMap` or sorted approach pass.)

**The fixes:**

- **Use a secret keyed mixer over the original key.** Merely XORing every existing
  hash with one salt does **not** break collisions: equal hashes remain equal after
  the same XOR. For integer keys, mix the original bits with a non-linear
  SplitMix-style function and a runtime seed. For arbitrary objects/strings, use a
  proper keyed hash or choose the guaranteed `TreeMap` fallback.
- **Use a `TreeMap`/`TreeSet`** — O(log n) guaranteed, immune to hash flooding
  (order-based, not hash-based).
- **Custom hash for integer keys** (the "splitmix"/multiply-shift trick) when using
  `HashMap<Long, …>` on adversarial numeric inputs.

**Defence procedure.**

1. If guaranteed worst-case time is required, use `TreeMap`/`TreeSet`.
2. If expected O(1) is acceptable, choose a random secret seed when the program
   starts.
3. Feed the **original key bits**, not only its already-colliding `hashCode`, through
   a non-linear keyed mixer consistently on both `put` and `get`.
4. Keep logical behaviour unchanged: inserting key `5` and then getting key `5`
   must still return the stored value.

Salting does not make collisions impossible. It makes a useful collision pattern
hard for an outside input generator to predict.

```kotlin
// Salted integer hashing to defeat crafted collisions on HashMap<Long, …>
class SafeMap {
    private val salt = java.security.SecureRandom().nextLong() // secret per process
    private fun mix(keyBits: Long): Long {              // splitmix64-style avalanche
        var mixedBits = keyBits + salt + -0x61c8864680b583ebL
        mixedBits = (mixedBits xor (mixedBits ushr 30)) * -0x40a7b892e31b1a47L
        mixedBits = (mixedBits xor (mixedBits ushr 27)) * -0x6b2fb644ecceee15L
        return mixedBits xor (mixedBits ushr 31)
    }
    private val map = HashMap<Long, Int>()
    fun put(key: Long, value: Int) = map.put(mix(key), value)
    fun get(key: Long) = map[mix(key)]
}
```

**🎯 How to recognise the trap.** "Must be sorted / next-greater / range" → not
hashing. "Guaranteed worst case" / "real-time" → not plain HashMap. "Competitive
judge, `HashMap` solution TLEs mysteriously" → adversarial collisions → salt or
`TreeMap`.

**🐛 Bugs & edge cases.**
- Reaching for a HashMap when the problem *is* ordered — e.g. "find the k-th
  smallest" or "elements between x and y" — you'll pay O(n) scanning.
- Relying on `HashMap` iteration order for output (undefined) — tests may pass
  locally and fail on the grader.

**🎤 How interviewers probe it.**
- *"Your HashMap solution TLEs on this judge — why, and how do you fix it?"* →
  hash-flooding; salt the hash or switch to `TreeMap`.
- *"You need the next key greater than x, updated dynamically."* → `TreeMap.higherKey`,
  not a HashMap.
- *"Guarantee O(log n) worst case for lookups."* → balanced binary search tree (BST), not hashing.

> 🏭 **Where this is actually used.** Rust's default `HashMap` and Python's strings use a keyed hash from the SipHash family with a random seed, and the Linux kernel uses it in network and hash-table code. Other runtimes randomise their hashing differently, but the goal is the same: block algorithmic-complexity (hash-flooding) denial-of-service attacks.
> 📖 **Go deeper:** [SipHash: a fast short-input PRF](https://www.131002.net/siphash/) · [Hash-flooding DoS (Wikipedia)](https://en.wikipedia.org/wiki/Collision_attack)

---

## Rolling hash / Rabin-Karp

### Hashing a sliding window of a string in O(1) per step

*Second reading.* This section uses remainders (`%`) heavily; [chapter 19](19-math-and-number-theory.md)
explains why they behave as they do.

**The problem.** Find where a pattern of length `k` first appears in a text of length `n`.

**The slow way.** At each of the `n − k + 1` starting points, compare up to `k` characters: O(n·k). Usually the
first character differs and it is quick, but text like `aaaa…a` with pattern `aaa…ab` compares almost the whole
pattern every time.

**What is repeated?** The windows starting at 0 and at 1 share `k − 1` characters, exactly as the runs of days did
in [chapter 02](02-problem-solving-framework.md#a-first-worked-example). There we kept a *sum* and adjusted it. A
plain sum of character codes would be a poor fingerprint, since `"ab"` and `"ba"` have the same one. So give each
position a different weight, as decimal digits have: 352 and 253 use the same digits and are different numbers.

**In one line.** Treat a substring as a number in some base; sliding the window one
character updates the hash in **O(1)** (drop the leading digit, shift, add the new
digit) instead of re-hashing `O(patternLength)` characters.

> 🌍 **Real-world analogy.** An odometer with a fixed number of wheels. Moving one
character forward is like the odometer rolling: the leftmost wheel drops off, every
wheel shifts up a place, and a new digit clicks in on the right. You don't re-read
the whole number — you adjust it.

**🧠 Why it works.** Encode the window
`text[windowStart .. windowStart + patternLength - 1]` as a base-`base` number:
`windowHash = text[windowStart]·base^(patternLength-1) + … + text[windowStart + patternLength - 1]`,
all modulo a large prime `modulus`
(a **polynomial hash**, where characters act as coefficients of a polynomial evaluated
at base `base`; the prime `modulus` is the divisor whose remainder keeps
arithmetic within `Long` bounds). Sliding one place right:

```text
windowHash = ( (windowHash − text[windowStart]·base^(patternLength-1)) · base
               + text[windowStart + patternLength] )  mod modulus
```

Subtract the outgoing character's contribution, multiply by `base` to shift all places
up, add the incoming character. Each step is a constant number of arithmetic ops →
**O(1) per slide**, O(n) to scan all windows. This powers **Rabin–Karp** substring
search and duplicate-substring detection.

```mermaid
flowchart LR
    currentWindowHash["hash of text windowStart..windowStart+patternLength-1"] -->|"− text at windowStart * base^(patternLength-1)"| dropLeadingCharacter["drop leading char"]
    dropLeadingCharacter -->|"× base"| shiftPlaces["shift places up"]
    shiftPlaces -->|"+ text at windowStart+patternLength"| addIncomingCharacter["add new char"]
    addIncomingCharacter --> nextWindowHash["hash of the next window  (mod modulus)"]
```

**Kotlin template.**

```kotlin
// Rabin–Karp: find first index of `pattern` in `text`, or -1.
fun rabinKarp(text: String, pattern: String): Int {
    val textLength = text.length; val patternLength = pattern.length
    if (patternLength == 0 || patternLength > textLength) return if (patternLength == 0) 0 else -1
    val base = 256L; val modulus = 1_000_000_007L
    var highestPlacePower = 1L                   // base^(patternLength-1) mod modulus
    repeat(patternLength - 1) { highestPlacePower = highestPlacePower * base % modulus }

    var patternHash = 0L; var windowHash = 0L
    for (offset in 0 until patternLength) {       // hash pattern & first window
        patternHash = (patternHash * base + pattern[offset].code) % modulus
        windowHash = (windowHash * base + text[offset].code) % modulus
    }
    for (windowStart in 0..textLength - patternLength) {
        if (windowHash == patternHash && text.regionMatches(windowStart, pattern, 0, patternLength)) return windowStart  // verify!
        if (windowStart < textLength - patternLength) {      // roll the window forward
            windowHash = (
                (windowHash - text[windowStart].code * highestPlacePower % modulus + modulus) %
                    modulus * base + text[windowStart + patternLength].code
                ) % modulus
        }
    }
    return -1
}
```

**Question signals and legal conditions.** Use rolling hash when many
same-length substrings must be compared, or when every window must be checked.
Rolling requires a fixed window length. A hash match must be verified unless the
encoding is known to be collision-free.

**Numbered procedure.**

1. Compute `base^(patternLength-1) mod modulus`; this is the weight of the outgoing first character.
2. Build the hash of the pattern and the first length-`patternLength` text window.
3. If the hashes match, compare the actual characters before returning.
4. To slide, remove the outgoing character, multiply by `base`, add the incoming
   character, and take the modulus.

**State trace** for `text = "xabcy"`, `pattern = "abc"` (`base = 256`, `modulus = 1_000_000_007`, `patternLength = 3`):

- **Precomputed:** `highestPlacePower = base^(patternLength-1) mod modulus = 256² = 65,536`.
- **Target hash:** `patternHash = H("abc") = ('a'·65536 + 'b'·256 + 'c') mod modulus = (97·65536 + 98·256 + 99) = 6,382,179`.

| window start | window | `windowHash` computation | hash comparison | verification / action |
|---|---|---|---|---|
| 0 | `"xab"` | `(120·65536 + 97·256 + 98) = 7,889,250` | `7,889,250 != 6,382,179` | drop `'x'`, shift `×256`, add `'c'` |
| 1 | `"abc"` | `((7889250 - 120·65536)·256 + 99) = 6,382,179` | `6,382,179 == 6,382,179` | characters match; return `1` |

Roll calculation detail for window 1:
1. Drop outgoing `'x'` (code 120): `7,889,250 - (120 × 65,536) = 7,889,250 - 7,864,320 = 24,930` (hash for `"ab"`).
2. Shift places up: `24,930 × 256 = 6,382,080`.
3. Add incoming `'c'` (code 99): `6,382,080 + 99 = 6,382,179`.
Matched substring `"abc"` at index 1. ✓

Expected output: `1`.

### ⚠ The collision caveat

**A hash match is not a guarantee.** Two different substrings can share a hash (a
**spurious collision**, where hash values match by coincidence despite different text),
so on a hash hit you **must verify** with an actual character comparison (`regionMatches`
above) — unless you accept a tiny false-positive probability. Consequences:

- With verification, worst case is **O(n·k)** (adversarial inputs that force
  constant verification), average **O(n + k)**.
- Skipping verification risks a wrong answer; an adversary who knows your base/modulus
  can *engineer* collisions. Mitigate with a **large random prime modulus** and/or
  **two independent hashes** that must both match, which makes a collision very unlikely. (This is
  sometimes called double hashing; it is unrelated to the open-addressing scheme of the same name.)
  Choosing the base at random when the program starts is the simplest defence against prepared inputs.

**Alternatives and differences.**

| Method | Strength | Weakness |
|--------|----------|----------|
| Direct comparison at every start | simplest | O(n·k) in the worst case |
| Knuth-Morris-Pratt (KMP) prefix matching | guaranteed O(n+k), no hash collisions | more preprocessing and a different invariant |
| Rolling hash | O(1) hash update per window; useful for duplicate-substring checks | collisions require verification or two hashes |

**⏱️ Complexity.** Preprocess O(k); scan O(n) hash rolls; verification O(k) per hit.
Average **O(n + k)**; worst **O(n·k)** with adversarial collisions. Space O(1).

**🎯 How to recognise it.** "Find a substring / all occurrences", "longest duplicated
substring", "repeated k-length sequences" (LC 187), "compare many substrings for
equality". Rolling hash also underlies **binary-search-on-length + hashing** for
"longest repeated substring" (LC 1044).

**🐛 Bugs & edge cases.**
- **Modular subtraction can go negative** — add `modulus` before the final `% modulus` (see
  `+ modulus` in the template).
- Forgetting to **verify** on a hash match → false positives.
- `int` overflow: do arithmetic in `Long` with a prime `modulus ≤ ~10⁹` so
  `windowHash * base` stays within `Long`.
- Off-by-one in the roll bound (`if (windowStart < textLength - patternLength)`), or re-rolling past the last window.

**🎤 How interviewers probe it.**
- *"What if two substrings hash the same?"* → verify, or double-hash; state the
  false-positive risk (Google likes this).
- *"Worst-case complexity?"* → O(n·k) if verification always triggers.
- *"How would an adversary break it?"* → craft collisions against a known modulus;
  fix with a random prime/salt.
- *"Longest duplicate substring?"* → binary search on length + rolling-hash set
  (LC 1044).

> 🏭 **Where this is actually used.** The `rsync` file synchronisation algorithm (computes rolling checksums over blocks to transfer only modified segments across networks), duplicate-content detection in search engines, and content-defined chunking in deduplicating storage systems (BorgBackup, restic).
> 📖 **Go deeper:** [Rolling hash (Wikipedia)](https://en.wikipedia.org/wiki/Rolling_hash) · [String hashing (CP-Algorithms)](https://cp-algorithms.com/string/string-hashing.html)

---

## Question decoding

You now have the tool. These questions help you notice when a problem wants it. Hashing wins
when you need exact equality or **membership** ("is this value present?") and do
**not** need sorted order.

| Decode | Questions to ask | Hashing-specific consequence |
|--------|------------------|------------------------------|
| **Inputs** | Array, string, stream, graph states, or pairs? Do values come from a small fixed range? | Use a map for large or spread-out keys. Use a count array when every key maps to a safe small index. |
| **Expected return/output** | Boolean, count, indices, groups, top-k values, or a designed data structure? | Store only what the answer needs: presence, count, first index, group members, or a node. |
| **Guarantees** | Fixed alphabet? Unique answer? Lowercase only? Non-empty input? | A guarantee may let you use `IntArray`, ignore ties, or encode a key in one integer. |
| **Constraint clues** | Is `n` too large for O(n²) pair/group comparison? Is O(n) requested? | The intended plan is often one pass with O(1)-average lookups. |
| **Legality conditions** | Does equality mean an exact match? Can a key change after insertion? Does output order matter? | Keys must stay unchanged and obey `equals`/`hashCode`. If order matters, sort or use an ordered map such as `TreeMap`. |
| **Target complexity** | O(n), O(n·k), O(n log k), or guaranteed O(log n) per update? | Include the time to build the key. Hashing a length-`k` string still costs O(k). |
| **Initial candidates** | Seen set, frequency map (`value → count`), opposite-sum lookup, grouping by one standard key, running-prefix map, sort, count array? | Choose the simplest state that answers the repeated question. |

```mermaid
flowchart TD
    readItem["Read one item"] --> chooseQuestion{"What must later items ask?"}
    chooseQuestion -->|"seen this item?"| seenSet["seen set"]
    chooseQuestion -->|"how many of this item?"| frequencyMap["frequency map or count array"]
    chooseQuestion -->|"where was this item?"| indexMap["value to index map"]
    chooseQuestion -->|"which group?"| groupMap["one standard key to one group"]
    seenSet --> updateState["update state with the item"]
    frequencyMap --> updateState
    indexMap --> updateState
    groupMap --> updateState
    updateState --> nextItem["advance to next item"]
    nextItem --> readItem
```

The visual shows how state changes. For each input item, first ask the map or set a
question. Then update it. A clear solution says what the map contains after the
first `processedCount` items.

---

## 📋 Problem set — Hashing

⭐ = do these first. Six problems are worked in full; short drill cards follow. Try each one before reading
on, and write down at least the slow version.

### 🧩 Worked: 1. Group Anagrams ⭐

🔗 **[LeetCode 49 · Group Anagrams](https://leetcode.com/problems/group-anagrams/)** — *Medium* — the standard "group by one normalised key" problem.

**The question.** Put words that use the same letters into the same group.
`["eat","tea","tan","ate","nat","bat"]` gives `[["eat","tea","ate"],["tan","nat"],["bat"]]`, in any order. All
words are lowercase English.

**The slow way.** Take each word and compare it with one representative of every existing group, checking
whether the letters match. With `n` words of length `k` and few matches, that is O(n²·k).

**What is repeated?** Each comparison works out again which letters a word contains, for both words. And
"which group does this belong to?" is a search through the groups. Both problems disappear if every group has
a *name* that you can compute from any one of its members. Then you compute the name once per word and look the
group up.

**Finding the name.** It must be the same for `eat`, `tea` and `ate`, and different for any word with other letters. Two
candidates come to mind: the letters in sorted order (`aet`), or the count of each letter (`a1 e1 t1`).
Something like "sum of the letter codes" would not do, because `"ad"` and `"bc"` have the same sum. A name that
is equal exactly when the items belong together is called a **canonical key**.

Sorting costs O(k log k) per word and is the easiest to write. Counting costs O(k) and suits lowercase
letters. One trap: an `IntArray` of counts cannot itself be the key, because on the JVM two arrays are equal only
if they are the same object. Turn it into text first.

```kotlin
fun groupAnagrams(words: Array<String>): List<List<String>> {
    val groups = HashMap<String, MutableList<String>>()
    for (word in words) {
        val letterCounts = IntArray(26)              // count-signature key: O(k), no sort
        for (character in word) letterCounts[character - 'a']++
        val key = letterCounts.joinToString(",")     // canonical, e.g. "1,0,0,...,1"
        groups.getOrPut(key) { mutableListOf() }.add(word)
    }
    return groups.values.toList()
}
```

**Correctness invariant.** After processing any prefix of the input, each map group contains exactly
the processed words with that letter-count key. Two words have the same key exactly
when every letter appears the same number of times, so they are anagrams.

**Kotlin/state walkthrough.**
1. Create a fresh `IntArray(26)` for the current word and count each letter.
2. Join all 26 counts with separators. The separators stop different count lists
   from producing the same text key.
3. `getOrPut` obtains the unique bucket for that signature and appends the original
   word; `values.toList()` returns all completed groups.

**Dry run** on `["eat","tea","tan","ate","nat","bat"]`:

| word | count key (abbrev) | bucket |
|------|--------------------|--------|
| eat | a1 e1 t1 | new → [eat] |
| tea | a1 e1 t1 | → [eat, tea] |
| tan | a1 n1 t1 | new → [tan] |
| ate | a1 e1 t1 | → [eat, tea, ate] |
| nat | a1 n1 t1 | → [tan, nat] |
| bat | a1 b1 t1 | new → [bat] |

Groups: `[[eat,tea,ate], [tan,nat], [bat]]`. ✓

**Complexity.** O(n·k) with the count-signature key (n words, length k), O(n·k log k)
with a sorted-string key. Space O(n·k). **Why:** items with equal canonical keys are
exactly the anagram classes.

**Variants.** Group Shifted Strings (LC 249): strings belong together if successive character differences match modulo 26 rather than exact letter counts; encode the relative step differences as the canonical key. Find All Anagrams in a String (LC 438): instead of grouping full words, maintain a fixed-size sliding window of letter counts over a longer text to detect anagram matches in O(n) (see [two pointers](06-two-pointers-and-sliding-window.md)).

---

### 🧩 Worked: 2. Top K Frequent Elements ⭐

🔗 **[LeetCode 347 · Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/)** — *Medium* — frequency map + selection; the "don't fully sort" insight.

**The question.** Return the `topCount` values that appear most often. `[1,1,1,2,2,3]` with `topCount = 2`
gives `[1,2]`, in any order. `topCount` is between 1 and the number of different values, and the answer is
promised to be unique, so ties at the cut-off do not arise.

**The slow way.** For each different value, scan the array to count it, then pick the largest counts:
O(n²). A frequency map removes the repeated counting, leaving `{1:3, 2:2, 3:1}` after one pass. Then sort those
entries by count and take the first two. With `u` different values that is O(n + u log u), which is a perfectly
good answer to give first.

**What is still wasted?** Sorting puts *all* the values in order, although nobody asked which is third or
tenth. Two ways to avoid it:

- **Keep only the best few.** Hold `topCount` entries and throw out the smallest whenever a better one arrives. A
  *heap* finds the smallest quickly, giving O(n + u log topCount). [Chapter 12](12-heaps-and-priority-queues.md)
  covers it, and it is the choice when `topCount` is small compared with the
  number of different values.
- **Use the count as a position.** A count is a whole number from 1 to `n`. That is a small known range, so make an
  array where slot `c` lists the values that appear exactly `c` times, and read it from the top. No comparing is
  needed, so the total is O(n).

The code below does the second, because it needs nothing beyond this chapter. A third route, *quickselect*, is
O(u) on average, worse in unlucky cases, and is covered in [chapter 08](08-sorting-and-intervals.md).

```kotlin
// Bucket-sort approach: O(n)
fun topKFrequent(numbers: IntArray, topCount: Int): IntArray {
    val frequencyByValue = HashMap<Int, Int>()
    for (number in numbers) frequencyByValue.merge(number, 1, Int::plus)
    val buckets = Array(numbers.size + 1) { mutableListOf<Int>() }   // index = frequency
    for ((value, frequency) in frequencyByValue) buckets[frequency].add(value)
    val result = ArrayList<Int>(topCount)
    var frequency = numbers.size
    while (frequency >= 1 && result.size < topCount) {
        result.addAll(buckets[frequency])
        frequency--
    }
    return result.take(topCount).toIntArray()
}
```

**Correctness invariant.** After counting, `frequencyByValue[value]` is the exact number of times
`value` appears. After bucketing, every distinct value appears in exactly
`buckets[frequencyByValue[value]]`. Scanning frequency indices downward therefore encounters
values in non-increasing frequency order.

**Kotlin/state walkthrough.**
1. `merge(number, 1, Int::plus)` builds exact counts in one pass.
2. Place each distinct value into the list indexed by its count.
3. Walk `frequency` from `numbers.size` down, append whole buckets, and stop after at
   least `topCount` results; `take(topCount)` handles a final bucket that crosses the limit.

**Dry run** on `numbers = [1,1,1,2,2,3]`, `topCount = 2`:

| step | state |
|------|-------|
| `frequencyByValue` | {1→3, 2→2, 3→1} |
| `buckets` | idx3→[1], idx2→[2], idx1→[3] |
| read `frequency` = 6, 5, 4, 3, 2 | 3→add 1; 2→add 2 → size 2, stop |

Answer `[1, 2]`. ✓

**Complexity.** Bucket sort **O(n)** time, O(n) space. Heap variant O(n log k). **Why
bucket sort is O(n):** frequencies are bounded by `n`, so bucketing avoids the
`log` of sorting/heaps.

**Variants.** Top K Frequent Words (LC 692): ties in frequency must be broken by alphabetical order, so bucket sort requires sorting each bucket; a size-k min-heap with a custom comparator (`compareBy<WordCount> { it.count }.thenByDescending { it.word }`) solves it in O(n log k). Kth Largest Element in a Stream (LC 703): values arrive continuously, so static frequency bucketing is impossible; maintain a size-k min-heap that evicts values smaller than the current kth largest.

---

### 🧩 Worked: 3. Longest Consecutive Sequence ⭐

🔗 **[LeetCode 128 · Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/)** — *Medium* — the "O(n) with a hashset, not O(n log n) by sorting" classic.

**The question.** Given numbers in any order, find the length of the longest run of consecutive integers among
them. `[100,4,200,1,3,2]` contains 1, 2, 3, 4, so the answer is 4. You are asked for O(n). (Think of the longest
unbroken streak of days when log entries arrive out of order.)

**The slow way.** Start from each number and look for the next one, and the next, scanning the array each time.
Every "is 5 here?" costs O(n), and there may be `n` starts with long runs: O(n³) in the worst case. A `HashSet` makes
each question O(1), which leaves O(n²):

```kotlin
fun longestConsecutiveSlow(numbers: IntArray): Int {
    val present = numbers.map { it.toLong() }.toHashSet()
    var best = 0
    for (start in present) {
        var next = start
        while (next in present) next++          // walk the run from here
        best = maxOf(best, (next - start).toInt())
    }
    return best
}
```

**What is repeated?** On our example, starting at 1 walks 1, 2, 3, 4. Starting at 2 walks 2, 3, 4 again.
Starting at 3 walks 3, 4 again. The walks from 2 and 3 can never win, because the walk from 1 contains them. The only
start worth trying is the *first* number of a run. And there is a cheap test for that: a number begins a run exactly
when the number before it is missing.

Adding that one test makes the total O(n): each run is walked once, from its beginning, so all the walks
together visit each number once. Sorting and then scanning is also correct, at O(n log n); it is the simpler choice
when the O(n) requirement is not there. If numbers *arrive one at a time* and you must know the longest run after each one, use a map from every number seen
to a length that is kept correct at the two *ends* of each run. Ignore a number already in the map. Otherwise it joins the run ending
just before it to the run starting just after it: store the number, then write the combined length at both outer ends.

```kotlin
fun longestConsecutive(numbers: IntArray): Int {
    val numberSet = numbers.mapTo(HashSet<Long>()) { number -> number.toLong() } // Long avoids number±1 overflow
    var bestLength = 0
    for (number in numberSet) {
        if (number - 1 in numberSet) continue          // not a run start — skip
        var length = 1; var currentNumber = number
        while (currentNumber + 1 in numberSet) {
            currentNumber++
            length++
        }   // walk the run once
        bestLength = maxOf(bestLength, length)
    }
    return bestLength
}
```

**Correctness invariant.** Walk a run only when its previous value is absent.
Therefore each full consecutive run is walked once, starting at its smallest
value. `bestLength` stores the longest completed run.

**Kotlin/state walkthrough.**
1. Convert to a `HashSet<Long>` to remove duplicates and make `number - 1` / `number + 1`
   safe even for `Int.MIN_VALUE` and `Int.MAX_VALUE`.
2. Skip any `number` with a predecessor; such a `number` cannot start a full run.
3. From each start, advance `currentNumber` while the next value exists, then update
   `bestLength = maxOf(bestLength, length)`.

**Dry run** on `[100, 4, 200, 1, 3, 2]`, set = {1,2,3,4,100,200}:

| number | number−1 in set? | action | length |
|---|-------------|--------|---------|
| 1 | 0? no | walk 1→2→3→4 | 4 → `bestLength = 4` |
| 2 | 1? yes | skip | — |
| 3 | 2? yes | skip | — |
| 4 | 3? yes | skip | — |
| 100 | 99? no | walk 100 | 1 |
| 200 | 199? no | walk 200 | 1 |

Answer **4**. ✓

**Complexity.** O(n) time, O(n) space. **Why O(n) despite the inner `while`:**
The `number - 1 in numberSet` guard means each run is walked from its start *once only* — the total
work across all walks is ≤ n.

**Variants.** Binary Tree Longest Consecutive Sequence (LC 298): consecutive values must form a parent-to-child path in a tree rather than an arbitrary subset; solve with DFS carrying the current sequence length down the tree. Max Consecutive Ones III (LC 1004): requires contiguous array positions rather than value order, allowing up to k zero-flips; solve with a sliding window tracking zero counts.

---

### 🧩 Worked: 4. 4Sum II ⭐

🔗 **[LeetCode 454 · 4Sum II](https://leetcode.com/problems/4sum-ii/)** — *Medium* — the "split into halves and hash the complement" trick that turns O(n⁴) into O(n²).

**The question.** Four arrays have `n` numbers each. Count the ways to pick one position from each so that the four
values add to zero. For `[1,2]`, `[-2,-1]`, `[-1,2]`, `[0,2]` the answer is 2.

**The slow way.** Four nested loops: O(n⁴). For `n = 200` that is 1.6 billion combinations.

**What is repeated?** First apply the Two Sum idea: with three values chosen, the fourth is forced, so look it up in
a map. That gives O(n³). Now look at the two outer loops. For each pair from the first two arrays, the inner part
only ever uses their *sum*. If ten different pairs sum to 5, the inner work is done ten times with the same number.

So split the job in half. List every sum of one value from the first array and one from the second, together with
*how many* pairs produce it. For each pair from the other two arrays, look up the opposite sum and add its count.
Each half is an n × n loop, so the whole is O(n²). Counts matter here, not just presence, because different positions
with the same sum are different answers.

Splitting a search into two halves and matching them up is called **meet in the middle**. It trades memory for
time: the map can hold up to `n²` sums. (Sorting both lists of pair sums and walking them from opposite ends also works, at
O(n² log n). It is slower on average, but its time does not depend on good hashing.) The original problem promises at most 200 numbers per array, so the count is at most
1.6 billion, and values small enough for sums to fit in an `Int`. Without those promises use `Long` for both the sums and the count.

```kotlin
fun fourSumCount(
    firstNumbers: IntArray,
    secondNumbers: IntArray,
    thirdNumbers: IntArray,
    fourthNumbers: IntArray
): Int {
    val firstPairSumCounts = HashMap<Int, Int>()
    for (firstValue in firstNumbers) {
        for (secondValue in secondNumbers) {
            firstPairSumCounts.merge(firstValue + secondValue, 1, Int::plus)   // all first+second sums
        }
    }
    var count = 0
    for (thirdValue in thirdNumbers) {
        for (fourthValue in fourthNumbers) {
            count += firstPairSumCounts.getOrDefault(-(thirdValue + fourthValue), 0)
        }
    }
    return count
}
```

**Correctness invariant.** After the first two loops, `firstPairSumCounts[sum]` is the number of
`first + second` index pairs whose total is `sum`. For one `third + fourth` pair, only the
opposite sum can make zero. Adding its stored count includes every valid first pair and no
invalid one.

**Kotlin/state walkthrough.**
1. Enumerate all `first + second` index pairs. `merge` increases the count when several pairs
   make the same sum.
2. Enumerate all `third + fourth` pairs and compute the one required opposite sum.
3. Add the stored frequency because each matching first-half pair forms a distinct
   quadruple with the current second-half pair.

**Dry run** on `firstNumbers=[1,2]`, `secondNumbers=[-2,-1]`, `thirdNumbers=[-1,2]`, `fourthNumbers=[0,2]`:

`firstPairSumCounts` (first+second sums): 1+(−2)=−1, 1+(−1)=0, 2+(−2)=0, 2+(−1)=1 → {−1:1, 0:2, 1:1}.

| thirdValue | fourthValue | need = −(thirdValue+fourthValue) | firstPairSumCounts[need] | count |
|---|---|---------------|-------------------|-------|
| −1 | 0 | 1 | 1 | 1 |
| −1 | 2 | −1 | 1 | 2 |
| 2 | 0 | −2 | 0 | 2 |
| 2 | 2 | −4 | 0 | 2 |

Answer **2**. ✓

**Complexity.** O(n²) time, O(n²) space (the map can hold up to n² distinct sums).
**Why:** hashing the first half's sums lets the second half look up complements in
O(1), collapsing two of the four loops.

**Variants.** 4Sum (LC 18): four numbers come from a single array and must use distinct indices with no duplicate quadruples; the halving hash map cannot cleanly prevent using the same index twice or suppress duplicate combinations, so sort first and use two nested loops with two pointers. Closest Subsequence Sum (LC 1755): generalises halving (meet-in-the-middle) to subset sums by generating all 2^(n/2) sums for each half and using binary search to find the closest complement in O(2^(n/2) · n).

---

### 🧩 Worked: 5. LRU Cache ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium* — the flagship "HashMap + ordering structure" design problem.

**The question.** Build a cache that holds at most `capacity` entries. `get(key)` returns the value or −1.
`put(key, value)` stores it. When the cache is full, storing a new key throws out the one that was used **longest
ago**; both reading and writing count as use. Both operations must be O(1). With capacity 2:
`put(1,1)`, `put(2,2)`, `get(1)` → 1, `put(3,3)`, `get(2)` → −1, because key 2 was the least recently used.

**The slow way.** Keep a list of entries in order of use, most recent first. `get` searches the list and moves the
entry to the front; when full, drop the last. Evicting is easy, but searching costs O(n).

**First fix.** A map from key to entry removes the search. But now moving the entry to the front is the problem: in an
array-backed list, removing something from the middle shifts everything after it.

**What do we need?** An ordered sequence where, *given an item we already hold*, we can take it out and put it at the
front without moving the others. That is what a **doubly linked list** offers. Each entry is an object, a *node*,
holding a reference to the one before it and the one after it. To take a node out, tell its two neighbours to point at
each other. Nothing else moves.

```text
before:   [3] ⇄ [1] ⇄ [2]          take out 1:   [3] ⇄ [2]          put it first:   [1] ⇄ [3] ⇄ [2]
```

A linked list is poor at finding things and good at rearranging them; a hash map is the other way round. Letting the
map point straight at the list's nodes gives you both.

A tempting alternative is to stamp each entry with the time it was used and keep the entries in a heap. If the heap can
update an entry in place, each operation costs O(log n). If it cannot, every use adds a new record, and old ones pile up and must be
skipped when evicting. Either way it misses the O(1) target.

Java's `LinkedHashMap` is exactly this combination, so the short version is a few lines:

```kotlin
class LRUCache(private val capacity: Int) {
    private val valuesByKey = object : LinkedHashMap<Int, Int>(16, 0.75f, true) {  // accessOrder=true
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>) = size > capacity
    }
    fun get(key: Int): Int = valuesByKey.getOrDefault(key, -1)        // access reorders to most recent
    fun put(key: Int, value: Int) { valuesByKey[key] = value }        // eviction is automatic
}
```

Interviewers often want the **by-hand** version to prove you understand it:

```kotlin
class LRUCacheManual(private val capacity: Int) {
    private class Node(val key: Int, var value: Int) { var previous: Node? = null; var next: Node? = null }
    private val nodesByKey = HashMap<Int, Node>()
    private val head = Node(0, 0); private val tail = Node(0, 0)   // sentinels: dummy boundary nodes that eliminate null checks
    init { head.next = tail; tail.previous = head }

    private fun remove(node: Node) { node.previous!!.next = node.next; node.next!!.previous = node.previous }
    private fun addFront(node: Node) { node.next = head.next; node.previous = head; head.next!!.previous = node; head.next = node }

    fun get(key: Int): Int {
        val node = nodesByKey[key] ?: return -1
        remove(node); addFront(node)                       // mark most-recently-used
        return node.value
    }
    fun put(key: Int, value: Int) {
        nodesByKey[key]?.let { existingNode -> remove(existingNode) }
        val node = Node(key, value); addFront(node); nodesByKey[key] = node
        if (nodesByKey.size > capacity) {                        // evict LRU at the tail
            val leastRecentlyUsed = tail.previous!!; remove(leastRecentlyUsed); nodesByKey.remove(leastRecentlyUsed.key)
        }
    }
}
```

**Correctness invariant.** The map and list contain the same live keys. Each map
entry points to one list node. The most recently used node is next to `head`; the
least recently used node is next to `tail`. Every successful access moves its node
to the front and restores this order.

**Kotlin/state walkthrough.**
1. Sentinel nodes (`head` and `tail`) eliminate boundary null-checks when adding to the front or removing from the end.
2. `get` finds the node through the map, removes it from its current list position,
   moves it to the most-recently-used end, and returns its value.
3. `put` removes an old node for the key if present, creates the new MRU node, and
   updates the map reference.
4. If size exceeds capacity, remove `tail.previous` in O(1) and delete the same key
   from the map.

**Dry run** (capacity 2): `put(1,1), put(2,2), get(1)→1, put(3,3) [evicts 2],
get(2)→-1`.

| op | list (MRU→LRU) | map keys | returns |
|----|----------------|----------|---------|
| put(1,1) | 1 | {1} | — |
| put(2,2) | 2,1 | {1,2} | — |
| get(1) | 1,2 | {1,2} | 1 |
| put(3,3) | 3,1 (2 evicted) | {1,3} | — |
| get(2) | 3,1 (unchanged) | {1,3} | −1 |

Key 2 successfully evicted; correct cache values returned. ✓

**Complexity.** O(1) average `get` and `put`; O(capacity) space. **Why O(1):** the map finds
a node directly. The doubly linked list removes a node, adds it at the front, or
removes the tail without scanning.

**Variants.** Least Frequently Used (LFU) Cache (LC 460): evicts the key with the lowest access count (breaking ties by least recently used), requiring frequency buckets paired with doubly linked lists and a `minFreq` pointer in O(1). Time-To-Live (TTL) Cache: entries expire after a duration. Storing an expiry time with each value and checking it on `get` is enough for correctness; add a priority queue or a list ordered by expiry only if expired entries must be freed promptly. Thread-Safe LRU: even `get` changes the order, so readers must lock too; the simple answer is one lock around both methods, and busy servers use a library such as Caffeine, which records uses in buffers and applies them in batches.

---

### 🧩 Worked: 6. Repeated DNA Sequences (rolling hash) ⭐

🔗 **[LeetCode 187 · Repeated DNA Sequences](https://leetcode.com/problems/repeated-dna-sequences/)** — *Medium* — showcases rolling hash / a fixed-window seen-set.

**The question.** A DNA string uses only the letters A, C, G and T. Return every 10-letter sequence that occurs more
than once, each listed once. `"AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"` gives `["AAAAACCCCC","CCCCCAAAAA"]`.

**The simple way.** Cut out each 10-letter piece, put it in a set, and report the pieces already there. Because 10 is
fixed, that is O(n), and it is a fine answer. What it wastes is memory and copying: each of the `n − 9` pieces is a new
string that shares nine letters with its neighbour.

**Doing better.** This is the sliding fingerprint from [the rolling hash section](#rolling-hash--rabin-karp), and here
it can be made exact. There are only four letters, so number them 0 to 3; each needs two binary digits (**bits**): A =
00, C = 01, G = 10, T = 11. Ten letters fit in 20 bits, inside one `Int`, and different sequences always give different
numbers. So there are no collisions to verify. With a larger alphabet or a longer window the number would not
fit, and you would need the general rolling hash, remainder and verification included.

To slide by one letter: shift the number two bits to the left (`shl 2`), which makes room at the right; put the new
letter's code there (`or`); and keep only the lowest 20 bits (`and mask`), which drops the letter that left. For
two-letter windows of `ACG`: `AC` is 00 01; shifting and adding G gives 00 01 10; keeping the lowest four bits leaves
01 10, which is `CG`. [Chapter 18](18-bit-manipulation.md) covers these operations.

```kotlin
fun findRepeatedDnaSequences(dna: String): List<String> {
    if (dna.length < 10) return emptyList()
    val nucleotideCode = IntArray(26).also { codes ->
        codes['C'.code - 'A'.code] = 1; codes['G'.code - 'A'.code] = 2; codes['T'.code - 'A'.code] = 3
    }
    val seenCodes = HashSet<Int>(); val reportedCodes = HashSet<Int>(); val result = ArrayList<String>()
    var rollingCode = 0; val mask = (1 shl 20) - 1                 // keep low 20 bits (10 bases)
    for (index in dna.indices) {
        rollingCode = ((rollingCode shl 2) or nucleotideCode[dna[index].code - 'A'.code]) and mask
        if (index >= 9) {                                          // first full window at index=9
            if (!seenCodes.add(rollingCode) && reportedCodes.add(rollingCode)) {
                result.add(dna.substring(index - 9, index + 1))
            }
        }
    }
    return result
}
```

**Correctness invariant.** Once index `index ≥ 9` is processed, `rollingCode` is exactly the
20-bit encoding of `dna[index-9..index]`, two bits per letter; `seenCodes` contains every completed window code so far,
and `reportedCodes` contains exactly the codes already emitted. Therefore a result is added
once, on its second occurrence.

**Kotlin/state walkthrough.**
1. Map `A/C/G/T` to `0/1/2/3`; shift the prior code left two bits and append the
   incoming base.
2. `and mask` discards bits belonging to the base that just left, preserving
   exactly ten bases.
3. Starting at `index = 9`, `seenCodes.add(rollingCode)` distinguishes first from later
   sightings; `reportedCodes.add(rollingCode)` suppresses the third and later copies.

**Dry run** on `"AAAAACCCCCAAAAACCCCC..."` (codes abbreviated):

| completed window | rolling action | `seenCodes.add(rollingCode)` | `reportedCodes.add(rollingCode)` | output |
|------------------|----------------|------------------|-------------------|--------|
| first `AAAAACCCCC` | build first 20-bit code | `true` | — | `[]` |
| next windows | shift 2, append base, mask | `true` for new codes | — | `[]` |
| second `AAAAACCCCC` | same exact 20-bit code returns | `false` | `true` | add once |
| any later copy | same code returns again | `false` | `false` | unchanged |

That covers the first 11 windows and reports `"AAAAACCCCC"`. Continuing to the end of the string finds
`"CCCCCAAAAA"` the same way, so the result is `["AAAAACCCCC", "CCCCCAAAAA"]`. ✓

**Complexity.** O(n) time, O(n) space. **Why:** the 20-bit code is an O(1) rolling
hash with no collisions (exact encoding), so each window is processed in O(1).

**Variants.** Longest Duplicate Substring (LC 1044): window length is not fixed to 10, so binary-search over candidate lengths `1..n-1` and use a polynomial rolling hash, comparing characters when two hashes match. That is O(n log n) on average. Keep the modulus near 10⁹ so that products fit in a `Long`; a 64-bit modulus needs wider multiplication. Substring with Concatenation of All Words (LC 30): word chunks instead of single characters; slide a window in increments of word length while tracking word frequencies in a hash map.

---

### The rest — drill these

**Already met in [chapter 04](04-arrays-and-strings.md).** Solve these again from a blank file before the new ones:
[Two Sum](https://leetcode.com/problems/two-sum/) (1; look up the partner *before* storing the current value, or a
number can pair with itself), [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) (217; the opening
example of this chapter), [Valid Anagram](https://leetcode.com/problems/valid-anagram/) (242; a 26-slot count array), and
[Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) (560; running totals in a map, because
negative values rule out a sliding window).

#### [387 · First Unique Character in a String](https://leetcode.com/problems/first-unique-character-in-a-string/) ⭐ — Easy

- **What it asks.** Given a string `s`, return the index of the first non-repeating character,
  or `-1` if no unique character exists.
- **Signal.** "First unique / non-repeating item" preserving initial string order.
- **Approach.** Two linear passes. In the first pass, count the frequency of each character
  using an `IntArray(26)` (or a map). In the second pass, iterate through `s` by index
  `0 until s.length` and return the first index `i` where `counts[s[i] - 'a'] == 1`. If no character
  has count 1, return `-1`.
- **Complexity.** `O(n)` time, `O(1)` space (fixed 26-character alphabet).

#### [3 · Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) ⭐ — Medium

- **What it asks.** Given a string `s`, find the length of the longest substring without duplicate
  characters.
- **Signal.** "Longest contiguous substring with all unique characters".
- **Approach.** Maintain a sliding window `[left..right]` and a map `lastSeen` recording the most
  recent index of each character. When scanning character `c = s[right]`, if `c` was seen at an
  index `≥ left`, jump `left = lastSeen[c] + 1` to exclude the previous occurrence from the window.
  Update `lastSeen[c] = right` and record `maxLen = maxOf(maxLen, right - left + 1)`.
- **Complexity.** `O(n)` time, `O(min(n, alphabet))` space.
- **Watch out.** Ensure `left` only moves forward: `left = maxOf(left, (lastSeen[c] ?: -1) + 1)`.
  If an earlier copy appeared before the current `left`, ignore it.

#### [380 · Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) ⭐ — Medium

- **What it asks.** Design a data structure supporting `insert(val)`, `remove(val)`, and `getRandom()`
  in average `O(1)` time.
- **Signal.** "Dynamic set with O(1) insertion, deletion, and uniform random selection".
- **Approach.** An `ArrayList` provides `O(1)` append and `O(1)` random indexing via `Random.nextInt(size)`,
  but deleting an arbitrary element is `O(n)`. Pair the list with a `HashMap<Int, Int>` mapping
  `value -> listIndex`. To delete `val`, look up its index, copy the last element of the list into that
  index, update the map for the moved element, pop the last element from the list, and finally remove `val` from the map.
- **Complexity.** `O(1)` average time per operation, `O(n)` space.
- **Watch out.** Do the steps in that order. When `val` is itself the last element, the update rewrites its own entry and
  the final removal deletes it, so no special case is needed.

#### [706 · Design HashMap](https://leetcode.com/problems/design-hashmap/) — Easy

- **What it asks.** Implement a hash map without using built-in hash table libraries, supporting
  `put(key, value)`, `get(key)`, and `remove(key)`.
- **Signal.** "Build a hash table from scratch" demonstrating bucket mapping and collision resolution.
- **Approach.** Allocate a fixed array of buckets (e.g. 1000 buckets, or a prime like 1009). Each
  bucket holds a `MutableList<Pair<Int, Int>>` (or a singly linked list of nodes) representing a separate
  chain. Hash the key with `key % numBuckets` to find the bucket index. Scan the chain with `equals`
  to update an existing key on `put`, retrieve its value on `get`, or remove the entry on `remove`.
- **Complexity.** `O(1 + n / numBuckets)` average time per operation, `O(n + numBuckets)` space. With a fixed number of
  buckets that grows with `n`; a real table doubles the buckets to keep the ratio bounded.
- **Watch out.** Handle key updates properly: iterating over the bucket must replace the existing
  value rather than appending duplicate keys to the chain.

#### [460 · LFU Cache](https://leetcode.com/problems/lfu-cache/) — Hard

- **What it asks.** Design a Least Frequently Used (LFU) cache that evicts the key with the lowest
  access frequency, breaking frequency ties by evicting the least recently used key, in `O(1)` time
  per operation.
- **Signal.** "O(1) cache eviction by minimum access count, tie-breaking by recency".
- **Approach.** Maintain three structures: `keyToValFreq` mapping `key -> (value, frequency)`,
  `freqToKeys` mapping `frequency -> LinkedHashSet<Int>` (preserving insertion/access order for LRU tie-breaking),
  and an integer `minFreq`. When a key is accessed, remove it from `freqToKeys[freq]`, increment its
  frequency, and add it to `freqToKeys[freq + 1]`. If the key's old frequency was `minFreq` and `freqToKeys[minFreq]` is now empty, increment `minFreq`.
  When the cache is full and a *new* key arrives, evict `freqToKeys[minFreq].first()` **before** adding
  the new key; otherwise the new key, with frequency 1, could evict itself. Remove frequency sets that become empty.
- **Complexity.** `O(1)` time for `get` and `put`, `O(capacity)` space.
- **Watch out.** Set `minFreq = 1` after inserting a brand-new key, and do nothing at all if the capacity is 0.

**⭐ Must-do core:** [Two Sum](https://leetcode.com/problems/two-sum/) (1), [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) (217), [Valid Anagram](https://leetcode.com/problems/valid-anagram/) (242), [Group Anagrams](https://leetcode.com/problems/group-anagrams/) (49), [Top K Frequent](https://leetcode.com/problems/top-k-frequent-elements/) (347), [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) (560), [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) (128), [Longest Substring Without Repeating](https://leetcode.com/problems/longest-substring-without-repeating-characters/) (3), [4Sum II](https://leetcode.com/problems/4sum-ii/) (454), [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) (380), [LRU Cache](https://leetcode.com/problems/lru-cache/) (146).

> 💡 **Pattern radar.** "count / most frequent" → frequency map. "seen before?" →
> hashset. "pair/complement to a target" → index map. "group like items" → canonical
> key. "subarray/substring with a sum/target and negatives" → prefix + map. "O(1)
> get/put with eviction or random" → hashmap + a second structure (linked list or
> array). And if you need **order or range** — stop, use a `TreeMap` instead.

---

## 📚 References & further reading

**Deep dives**
- [Hash table (Wikipedia)](https://en.wikipedia.org/wiki/Hash_table) — load factor, open addressing vs chaining, and resizing.
- [Sedgewick · Hash tables](https://algs4.cs.princeton.edu/34hash/) — the `hashCode` contract and collision resolution with full Java code.
- [String hashing (CP-Algorithms)](https://cp-algorithms.com/string/string-hashing.html) — polynomial rolling hashes for O(1) substring comparison.
- [Rolling hash (Wikipedia)](https://en.wikipedia.org/wiki/Rolling_hash) — the sliding-hash idea powering Rabin–Karp.

**Visualise it**
- [VisuAlgo · Hash Table](https://visualgo.net/en/hashtable) — watch probing and chaining resolve collisions step by step.
- [USFCA · Open hashing](https://www.cs.usfca.edu/~galles/visualization/OpenHash.html) — a separate-chaining animation you can single-step.

**Kotlin/JVM docs**
- [Java · HashMap](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/util/HashMap.html) — the treeify threshold and the `equals` / `hashCode` contract you must honour.
- [Kotlin · Map operations](https://kotlinlang.org/docs/map-operations.html) — `getOrPut`, `groupBy`, `withDefault` idioms that shrink counting code.

**Practice**
- [NeetCode · Arrays & Hashing](https://neetcode.io/practice) — the hashing-pattern problem set.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 1 | [Two Sum](https://leetcode.com/problems/two-sum/) | [AlgoMonster #1](https://algo.monster/liteproblems/1) | Easy | ⭐ Idiom trace — value-to-index complement map |
| 3 | [Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | [AlgoMonster #3](https://algo.monster/liteproblems/3) | Medium | ⭐ Drill — last-seen index map inside a sliding window |
| 18 | [4Sum](https://leetcode.com/problems/4sum/) | [AlgoMonster #18](https://algo.monster/liteproblems/18) | Medium | Variant of 4Sum II — single array needs sort + two pointers |
| 30 | [Substring with Concatenation of All Words](https://leetcode.com/problems/substring-with-concatenation-of-all-words/) | [AlgoMonster #30](https://algo.monster/liteproblems/30) | Hard | Variant of Repeated DNA — word-sized window + frequency map |
| 49 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | [AlgoMonster #49](https://algo.monster/liteproblems/49) | Medium | ⭐ 🧩 Worked — canonical-key grouping |
| 128 | [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) | [AlgoMonster #128](https://algo.monster/liteproblems/128) | Medium | ⭐ 🧩 Worked — hash-set run starts in O(n) |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | ⭐ 🧩 Worked — HashMap + doubly linked list |
| 187 | [Repeated DNA Sequences](https://leetcode.com/problems/repeated-dna-sequences/) | [AlgoMonster #187](https://algo.monster/liteproblems/187) | Medium | ⭐ 🧩 Worked — exact 20-bit rolling code |
| 217 | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) | [AlgoMonster #217](https://algo.monster/liteproblems/217) | Easy | ⭐ Opening example + idiom — seen-set |
| 242 | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) | [AlgoMonster #242](https://algo.monster/liteproblems/242) | Easy | ⭐ Revisit from chapter 04 — 26-slot count array |
| 249 | [Group Shifted Strings](https://leetcode.com/problems/group-shifted-strings/) 🔒 | [AlgoMonster #249](https://algo.monster/liteproblems/249) | Medium | Variant of Group Anagrams — step-difference key |
| 298 | [Binary Tree Longest Consecutive Sequence](https://leetcode.com/problems/binary-tree-longest-consecutive-sequence/) 🔒 | [AlgoMonster #298](https://algo.monster/liteproblems/298) | Medium | Variant of Longest Consecutive Sequence — DFS on a tree path |
| 347 | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) | [AlgoMonster #347](https://algo.monster/liteproblems/347) | Medium | ⭐ 🧩 Worked — frequency map + bucket sort |
| 380 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | [AlgoMonster #380](https://algo.monster/liteproblems/380) | Medium | ⭐ Drill — HashMap + array swap-remove |
| 387 | [First Unique Character in a String](https://leetcode.com/problems/first-unique-character-in-a-string/) | [AlgoMonster #387](https://algo.monster/liteproblems/387) | Easy | ⭐ Drill — two-pass frequency count |
| 438 | [Find All Anagrams in a String](https://leetcode.com/problems/find-all-anagrams-in-a-string/) | [AlgoMonster #438](https://algo.monster/liteproblems/438) | Medium | Variant of Group Anagrams — fixed window of counts |
| 454 | [4Sum II](https://leetcode.com/problems/4sum-ii/) | [AlgoMonster #454](https://algo.monster/liteproblems/454) | Medium | ⭐ 🧩 Worked — meet-in-the-middle pair-sum map |
| 460 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) | [AlgoMonster #460](https://algo.monster/liteproblems/460) | Hard | Drill + LRU variant — frequency buckets + `minFreq` |
| 560 | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) | [AlgoMonster #560](https://algo.monster/liteproblems/560) | Medium | ⭐ Revisit from chapter 04 — running totals in a map |
| 692 | [Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) | [AlgoMonster #692](https://algo.monster/liteproblems/692) | Medium | Variant of Top K — tie-break by word in a size-k heap |
| 703 | [Kth Largest Element in a Stream](https://leetcode.com/problems/kth-largest-element-in-a-stream/) | [AlgoMonster #703](https://algo.monster/liteproblems/703) | Easy | Variant of Top K — streaming size-k min-heap |
| 706 | [Design HashMap](https://leetcode.com/problems/design-hashmap/) | [AlgoMonster #706](https://algo.monster/liteproblems/706) | Easy | Drill — buckets + separate chaining from scratch |
| 1004 | [Max Consecutive Ones III](https://leetcode.com/problems/max-consecutive-ones-iii/) | [AlgoMonster #1004](https://algo.monster/liteproblems/1004) | Medium | Variant of Longest Consecutive Sequence — contiguous window instead |
| 1044 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | [AlgoMonster #1044](https://algo.monster/liteproblems/1044) | Hard | Rolling hash + binary search on length |
| 1755 | [Closest Subsequence Sum](https://leetcode.com/problems/closest-subsequence-sum/) | [AlgoMonster #1755](https://algo.monster/liteproblems/1755) | Hard | Variant of 4Sum II — meet-in-the-middle on subset sums |

---

You can now trade memory for a one-step answer to "seen before?", "how many?", "where?" and "which group?", and you can
say when that trade is wrong. Some problems do not need the extra memory at all, because the data is already in a helpful
order or because the answer is a stretch whose two ends can simply slide.

➡️ Next: **[06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md)**.

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [04 · Arrays & Strings](04-arrays-and-strings.md) | [README](README.md) | [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) |
