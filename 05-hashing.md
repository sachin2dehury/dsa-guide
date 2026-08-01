# 05 · Hashing

> **Hashing turns "search" into "look up".** It's the difference between O(n)
> scanning and O(1) answering — the single highest-leverage data structure in an
> interview. But it has sharp edges: a broken `hashCode`, a mutable key, or an
> adversarial input can silently turn your O(1) into O(n²). This chapter teaches
> the *mechanism* so you know exactly when the map is your friend and when it will
> betray you.

**In this chapter:**
[How a hash table works](#how-a-hash-table-actually-works) ·
[hashCode / equals contract](#the-hashcode--equals-contract) ·
[Map & set variants](#hashmap-vs-linkedhashmap-vs-treemap-vs-hashset) ·
[Core idioms](#core-idioms-with-templates) ·
[Rolling hash](#rolling-hash--rabin-karp) ·
[When hashing is wrong](#-when-hashing-is-the-wrong-answer) ·
[Problem set](#-problem-set--hashing)

---

## How a hash table actually works

### Hash function → bucket index → collision handling

**In one line.** A hash table is an **array of buckets**; a hash function maps a key
to a bucket in O(1), and a collision-handling scheme deals with two keys landing in
the same bucket.

**🌍 Real-world analogy.** A cloakroom with 16 numbered racks. Instead of searching
every coat, the attendant computes a rack number from your ticket
(`ticket mod 16`) and walks straight there. Usually your coat is alone on the rack
(O(1)); occasionally two tickets map to the same rack and a few coats hang together
(a short scan). If the cloakroom gets crowded, they add more racks and re-hang
everything.

**🧠 Why it works — the mechanism, step by step.**

1. **Hash the key.** `key.hashCode()` produces a 32-bit `Int`. The JVM then
   *spreads* it — `h ^ (h >>> 16)` — so the high bits influence the low bits (many
   `hashCode`s differ only in high bits; without spreading they'd all collide).
2. **Map to a bucket.** With a power-of-two table of size `n`, the index is
   `(n - 1) & hash` — a fast bitwise AND that keeps the low bits. This is why
   Java's HashMap capacity is always a power of two.
3. **Handle collisions.** Two distinct keys can hash to the same bucket. The two
   strategies:
   - **Separate chaining** (Java/Kotlin HashMap): each bucket is a linked list (or
     tree). Collisions append to the list.
   - **Open addressing** (e.g. Python dict, `ArrayMap`): no lists — on collision,
     probe the next slot (linear/quadratic probing, or double hashing) until an
     empty one is found.
4. **Lookup.** Hash → bucket → scan the (short) chain comparing with `equals`. If
   the hash is good and the table isn't overloaded, the chain has ~1 element →
   **O(1) average**.

```mermaid
flowchart LR
    K["key"] -->|hashCode| H["32-bit hash"]
    H -->|"spread: h ^ (h >>> 16)"| S["spread hash"]
    S -->|"(n-1) & hash"| B["bucket index"]
    B --> C["bucket: chain or tree"]
    C -->|"equals scan"| V["value"]
```

**🤔 In plain English.**

| Stage | What happens | Cost |
|-------|--------------|------|
| `hashCode()` | key → 32-bit int | O(1) (O(k) for a length-k string) |
| spread + mask | int → bucket index | O(1) |
| bucket scan | compare with `equals` | O(1) avg, O(chain) worst |

### Load factor, resize/rehash

**🧠 Why resizing keeps it O(1).** The **load factor** `α = size / capacity`
measures crowding. Java's default threshold is **0.75**: when `size > capacity ×
0.75`, the table **doubles** and every entry is **rehashed** into the bigger table.
Keeping `α` bounded keeps the average chain length bounded by a constant, which is
*why* average lookup stays O(1). Resizing is O(n) but rare (geometric growth — same
[amortisation argument as dynamic arrays](04-arrays-and-strings.md#dynamic-array-growth--amortised-o1-append)),
so it amortises to O(1) per insert.

> 💡 If you know the final size, presize: `HashMap(expectedSize / 0.75 + 1)` avoids
> every resize. A common "optimise this hot loop" answer.

### Average O(1), worst O(n), and Java 8's treeify to O(log n)

**🧠 Why worst case is O(n) — and how Java 8 softens it.** If *every* key hashes to
the *same* bucket (a terrible hash, or an **adversarial** input crafted to
collide), all `n` entries pile into one chain and lookup degrades to **O(n)** — a
linear scan. Java 8 added a safety net: when a single bucket's chain length reaches
**8** *and* the table capacity is **≥ 64**, that bucket converts ("treeifies") from
a linked list into a **red-black tree**, making worst-case lookup within that
bucket **O(log n)** instead of O(n). (Below capacity 64 it resizes instead of
treeifying.) So on the JVM the true worst case for a pathological bucket is
**O(log n)**, not O(n) — but that O(log n) guarantee only holds when the keys are
mutually `Comparable`. Non-`Comparable` keys still treeify, but the tree can only
order by hash with an identity tie-break, so lookup among colliding
non-`Comparable` keys is not guaranteed O(log n).

```mermaid
stateDiagram-v2
    [*] --> Chain: few collisions
    Chain --> Tree: chain length >= 8 AND capacity >= 64
    Tree --> Chain: shrinks below 6 on resize
    note right of Chain
        O(1) avg lookup
        O(n) if all collide
    end note
    note right of Tree
        red-black tree
        O(log n) worst per bucket
    end note
```

**⏱️ Complexity.**

| Operation | Average | Worst (JVM, treeified) | Worst (naive chaining) |
|-----------|---------|------------------------|------------------------|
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
  is cache-friendlier but degrades badly at high load factor and needs tombstones
  for deletion.
- *"Worst-case complexity of HashMap on the JVM?"* → O(log n) per bucket since Java
  8 treeify (for `Comparable` keys), else O(n).
- *"How does it stay O(1) as it grows?"* → load factor 0.75 + doubling + rehash.

---

## The `hashCode` / `equals` contract

### The contract and why mutable keys are a bug

**In one line.** `equals` decides identity; `hashCode` decides the bucket — and they
**must agree**, or the map loses your entries.

**🧠 Why it works — the three laws.** For a hash table to function, two rules bind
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
computes a new bucket on lookup → **you can never retrieve it, and it leaks**.

```mermaid
flowchart TD
    A["put(key, v)<br/>hash → bucket 3"] --> B["mutate key's fields"]
    B --> C["hashCode now → bucket 7"]
    C --> D["get(key) searches bucket 7"]
    D --> E["entry is in bucket 3 → NOT FOUND ❌"]
```

**🤔 In plain English.**

| Rule | If you break it | Symptom |
|------|-----------------|---------|
| equal ⇒ same hashCode | put in one bucket, seek in another | `get` returns null for a present key |
| hashCode stable while in map | mutable key relocates | entry lost + memory leak |
| override `equals` ⇒ override `hashCode` | default identity hashCode | logically-equal keys don't match |

**⚠️ The classic bug:** override `equals` but forget `hashCode`. Now two "equal"
objects have different (identity-based) hash codes, land in different buckets, and
the map treats them as distinct. Always override **both** together.

### Kotlin `data class` gives you both for free

**🧠 Why this is the Kotlin superpower here.** A Kotlin `data class` **auto-generates
`equals`, `hashCode`, `toString`, `copy`, and `componentN`** from the properties in
the primary constructor. So a correct, contract-abiding composite key is one line:

```kotlin
data class Cell(val r: Int, val c: Int)         // equals + hashCode: free & correct

val visited = HashSet<Cell>()
visited.add(Cell(1, 2))
println(Cell(1, 2) in visited)                  // true — value equality works
```

Contrast a plain `class` (identity equality — two `Cell(1,2)` are *not* equal),
which silently breaks as a map key.

### `Pair` / `Triple` / data class as composite keys — and the cost

`Pair` and `Triple` are data classes too, so they work as keys out of the box:

```kotlin
val dp = HashMap<Pair<Int, Int>, Long>()        // memoise on (i, j)
dp[1 to 2] = 42L
```

**The cost, honestly.** Every composite key is a **heap allocation** (the `Pair`
object) plus a `hashCode` that recurses into each component. In a hot DP loop that's
real overhead and GC pressure. Two faster alternatives when the ranges are small:

- **Encode into a single `Long`/`Int`:** `val key = r.toLong() * COLS + c` (or
  `(r shl 16) or c` when both fit in 16 bits) — no allocation, integer hashing.
- **Use a 2D array** `Array(n) { LongArray(m) }` when indices are dense `0..n`.

**🤔 In plain English.**

| Composite key | Correctness | Speed | Use when |
|---------------|-------------|-------|----------|
| `data class` / `Pair` | ✅ free & correct | allocates per key | clarity, sparse keys |
| encoded `Long` (`r*C+c`) | ✅ if no collisions in encoding | fastest, no alloc | small dense ranges |
| 2D primitive array | ✅ | fastest | dense `0..n` indices |

**⏱️ Complexity.** `hashCode`/`equals` on a `data class` is O(fields); on a `String`
it's O(length) (cached after first computation). Composite-key map ops are O(1)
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

---

## HashMap vs LinkedHashMap vs TreeMap vs HashSet

### Choosing the right map

**In one line.** Pick by what you need *besides* lookup: nothing → `HashMap`;
insertion/access order → `LinkedHashMap`; sorted order & range queries → `TreeMap`;
membership only → `HashSet`.

**🧠 Why they differ.** All store key→value, but the *ordering structure* they
maintain changes the cost and the powers:

- **`HashMap`** — bucket array, **no order**, O(1) average. The default.
- **`LinkedHashMap`** — a HashMap **plus a doubly-linked list** threading entries in
  **insertion order** (or **access order** if constructed with `accessOrder = true`).
  Still O(1); the linked list makes iteration predictable and enables **LRU**
  eviction (`removeEldestEntry`).
- **`TreeMap`** — a **red-black BST** keyed by sort order. O(log n) per op, but gives
  you **navigation**: `firstKey`, `lastKey`, `floorKey` (largest ≤ x), `ceilingKey`
  (smallest ≥ x), `headMap`/`tailMap`/`subMap` **range queries**. This is the tool
  when hashing *can't* help (order/range).
- **`HashSet`** — a `HashMap` with dummy values; membership in O(1). (`TreeSet` and
  `LinkedHashSet` mirror the map variants.)

```mermaid
flowchart TD
    Q{"What do you need<br/>beyond lookup?"} -->|nothing| HM["HashMap / HashSet<br/>O(1), no order"]
    Q -->|"keep insertion/access order"| LHM["LinkedHashMap<br/>O(1) + linked list → LRU"]
    Q -->|"sorted order / range / floor-ceil"| TM["TreeMap / TreeSet<br/>O(log n), navigable"]
```

**🤔 In plain English (complexity & powers table).**

| Structure | get/put | Order | Extra powers | When it wins |
|-----------|---------|-------|--------------|--------------|
| `HashMap` | O(1) avg | none | — | default lookup |
| `LinkedHashMap` | O(1) avg | insertion or **access** | LRU eviction | caches, dedup-preserving-order |
| `TreeMap` | O(log n) | **sorted** | floor/ceil, range, min/max | order & range queries |
| `HashSet` | O(1) avg | none | — | membership / dedup |
| `TreeSet` | O(log n) | sorted | floor/ceil, range | sorted unique set |

```kotlin
// LinkedHashMap in access-order mode = a ready-made LRU cache:
val lru = object : LinkedHashMap<Int, Int>(16, 0.75f, /* accessOrder = */ true) {
    override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>) = size > CAPACITY
}

// TreeMap navigation the HashMap can't do:
val tm = java.util.TreeMap<Int, String>()
tm[10] = "a"; tm[20] = "b"; tm[30] = "c"
tm.floorKey(25)     // 20  (largest key <= 25)
tm.ceilingKey(25)   // 30  (smallest key >= 25)
tm.headMap(25)      // {10,20}  range query
```

**🎯 How to recognise which.** "Most recent / evict oldest" → `LinkedHashMap`
(access-order). "Next greater/smaller key", "keys in a range", "iterate sorted" →
`TreeMap`. "Preserve first-seen order while deduping" → `LinkedHashSet`. Otherwise
`HashMap`/`HashSet`.

**🐛 Bugs & edge cases.**
- Kotlin's `mutableMapOf()` returns a **`LinkedHashMap`** (predictable iteration!),
  while `HashMap()` explicitly does not guarantee order. If you *rely* on order, be
  explicit; if you *test* order accidentally, know why it passes.
- `TreeMap` needs `Comparable` keys or a `Comparator`; a `null` key throws (unlike
  `HashMap`, which allows one `null` key).
- Access-order `LinkedHashMap` mutates order on `get` — iterating during reads can
  surprise you.

**🎤 How interviewers probe it.**
- *"Design an LRU cache."* → `LinkedHashMap` access-order, or HashMap + doubly
  linked list by hand (LC 146; they often want the by-hand version).
- *"Find the smallest key ≥ x among a dynamic set."* → `TreeMap.ceilingKey`
  (HashMap can't).
- *"Dedup a stream but keep first-seen order."* → `LinkedHashSet`.
- *"Why is TreeMap O(log n) not O(1)?"* → it's a balanced BST, ordering costs.

---

## Core idioms with templates

The bread-and-butter patterns. Each is a few lines, but knowing the exact Kotlin API
saves you fumbling in the interview.

### Frequency counting

**🧠 Why it works.** A `Map<T, Int>` (or size-26 array for letters) records "how many
of each" in one O(n) pass — the foundation of anagrams, top-k, majority element,
and more. Kotlin gives three idioms:

```kotlin
val words = listOf("a", "b", "a", "c", "b", "a")

// 1) getOrDefault — explicit and clear
val f1 = HashMap<String, Int>()
for (w in words) f1[w] = f1.getOrDefault(w, 0) + 1

// 2) merge — atomic "insert or combine"
val f2 = HashMap<String, Int>()
for (w in words) f2.merge(w, 1, Int::plus)          // f2[w] = (old ?: 0) + 1

// 3) groupingBy().eachCount() — the one-liner (returns Map<String,Int>)
val f3 = words.groupingBy { it }.eachCount()        // {a=3, b=2, c=1}

// For letters, a primitive array beats a map:
fun letterCounts(s: String) = IntArray(26).also { for (c in s) it[c - 'a']++ }
```

> `getOrPut(key) { default }` is the other workhorse — returns the existing value or
> inserts and returns the default. Perfect for "map to a list": `groups.getOrPut(k)
> { mutableListOf() }.add(v)`.

### Seen-set, index map, complement lookup

```kotlin
// Seen-set: detect a repeat (Contains Duplicate, LC 217)
fun hasDuplicate(a: IntArray): Boolean {
    val seen = HashSet<Int>()
    for (x in a) if (!seen.add(x)) return true       // add returns false if present
    return false
}

// Index map + complement: Two Sum (LC 1) — see the arrays chapter for the full walk
fun twoSum(nums: IntArray, target: Int): IntArray {
    val idx = HashMap<Int, Int>()
    for (i in nums.indices) {
        idx[target - nums[i]]?.let { return intArrayOf(it, i) }
        idx[nums[i]] = i
    }
    return intArrayOf()
}
```

> 💡 `HashSet.add` returns `false` if the element was already present — a clean way
> to detect duplicates without a separate `contains` call (one hash, not two).

### Grouping by a canonical key

**🧠 The core idea.** Two items belong in the same group iff they share a
**canonical key** — a normalised form that's identical for all members. For anagrams
the canonical form is "the multiset of letters", which you can represent two ways:

| Canonical key | Build cost per word (length k) | Trade-off |
|---------------|-------------------------------|-----------|
| **sorted string** (`"eat"→"aet"`) | O(k log k) sort | simplest, a bit slower |
| **26-count signature** (`"#1#0#1…"`) | O(k) count | faster, more code |

```kotlin
// Group Anagrams (LC 49) — sorted-string key (simplest)
fun groupAnagrams(strs: Array<String>): List<List<String>> {
    val groups = HashMap<String, MutableList<String>>()
    for (s in strs) {
        val key = s.toCharArray().also { it.sort() }.concatToString()  // canonical
        groups.getOrPut(key) { mutableListOf() }.add(s)
    }
    return groups.values.toList()
}
```

### Prefix-sum + hashmap for subarray problems

Covered in depth in [arrays](04-arrays-and-strings.md#subarray-sum-equals-k-with-a-hashmap):
map running prefix sums to their frequency so "subarray with sum k" (with
negatives) becomes O(n). This is *the* place hashing beats
[sliding window](06-two-pointers-and-sliding-window.md#the-monotonicity-requirement-the-crux).

```kotlin
fun subarraySum(nums: IntArray, k: Int): Int {
    val freq = HashMap<Long, Int>().apply { put(0L, 1) }
    var running = 0L; var count = 0
    for (x in nums) { running += x; count += freq.getOrDefault(running - k, 0); freq.merge(running, 1, Int::plus) }
    return count
}
```

**⏱️ Complexity.** All these idioms are **O(n)** time, **O(n)** space (or O(1) for a
fixed alphabet). Grouping by sorted key is O(n·k log k); by count-signature O(n·k).

**🎯 How to recognise them.** "count occurrences / most frequent" → frequency map.
"seen before?" → hashset. "pair summing to X / complement" → index map. "bucket
rearrangements together" → canonical key. "subarray sum/count with negatives" →
prefix + map.

**🐛 Bugs & edge cases.**
- `merge` needs a non-null remapping; `Int::plus` is fine. With nullable values,
  guard.
- Frequency `Map<Char,Int>` vs `IntArray(26)` — the array is faster and sidesteps
  boxing; use it whenever the alphabet is fixed.
- `groupingBy{}.eachCount()` returns an **immutable** `Map` — don't try to mutate it.

**🎤 How interviewers probe it.**
- *"Anagram grouping — sorted key vs count key, which and why?"* → count key O(k)
  beats sort O(k log k) for long words; sorted key is simpler to write.
- *"Top K frequent — better than sorting all counts?"* → bucket sort by frequency or
  a size-k heap → O(n) / O(n log k). (LC 347, worked below.)

---

## Rolling hash / Rabin-Karp

### Hashing a sliding window of a string in O(1) per step

**In one line.** Treat a substring as a number in some base; sliding the window one
character updates the hash in **O(1)** (drop the leading digit, shift, add the new
digit) instead of re-hashing O(k) characters.

**🌍 Real-world analogy.** An odometer with a fixed number of wheels. Moving one
character forward is like the odometer rolling: the leftmost wheel drops off, every
wheel shifts up a place, and a new digit clicks in on the right. You don't re-read
the whole number — you adjust it.

**🧠 Why it works.** Encode window `s[i..i+k-1]` as a base-`B` number:
`hash = s[i]·B^(k-1) + s[i+1]·B^(k-2) + … + s[i+k-1]`, all modulo a large prime `M`
(to keep it in `Long` range). Sliding to `s[i+1..i+k]`:

```
newHash = ( (hash − s[i]·B^(k-1)) · B + s[i+k] )  mod M
```

Subtract the outgoing character's contribution, multiply by `B` to shift all places
up, add the incoming character. Each step is a constant number of arithmetic ops →
**O(1) per slide**, O(n) to scan all windows. This powers **Rabin–Karp** substring
search and duplicate-substring detection.

```mermaid
flowchart LR
    A["hash of s[i..i+k-1]"] -->|"− s[i]·B^(k-1)"| B["drop leading char"]
    B -->|"× B"| C["shift places up"]
    C -->|"+ s[i+k]"| D["add new char"]
    D --> E["hash of s[i+1..i+k]  (mod M)"]
```

**Kotlin template.**

```kotlin
// Rabin–Karp: find first index of `pat` in `text`, or -1.
fun rabinKarp(text: String, pat: String): Int {
    val n = text.length; val k = pat.length
    if (k == 0 || k > n) return if (k == 0) 0 else -1
    val B = 256L; val M = 1_000_000_007L
    var highPow = 1L                            // B^(k-1) mod M
    repeat(k - 1) { highPow = highPow * B % M }

    var patHash = 0L; var winHash = 0L
    for (i in 0 until k) {                       // hash pattern & first window
        patHash = (patHash * B + pat[i].code) % M
        winHash = (winHash * B + text[i].code) % M
    }
    for (i in 0..n - k) {
        if (winHash == patHash && text.regionMatches(i, pat, 0, k)) return i  // verify!
        if (i < n - k) {                          // roll the window forward
            winHash = ((winHash - text[i].code * highPow % M + M) % M * B + text[i + k].code) % M
        }
    }
    return -1
}
```

### ⚠ The collision caveat

**A hash match is not a guarantee.** Two different substrings can share a hash (a
**collision**), so on a hash hit you **must verify** with an actual character
comparison (`regionMatches` above) — unless you accept a tiny false-positive
probability. Consequences:

- With verification, worst case is **O(n·k)** (adversarial inputs that force
  constant verification), average **O(n + k)**.
- Skipping verification risks a wrong answer; an adversary who knows your base/modulus
  can *engineer* collisions. Mitigate with a **large random prime modulus** and/or
  **double hashing** (two independent hashes — collision odds become negligibly
  small).

**⏱️ Complexity.** Preprocess O(k); scan O(n) hash rolls; verification O(k) per hit.
Average **O(n + k)**; worst **O(n·k)** with adversarial collisions. Space O(1).

**🎯 How to recognise it.** "Find a substring / all occurrences", "longest duplicated
substring", "repeated k-length sequences" (LC 187), "compare many substrings for
equality". Rolling hash also underlies **binary-search-on-length + hashing** for
"longest repeated substring" (LC 1044).

**🐛 Bugs & edge cases.**
- **Modular subtraction can go negative** — add `M` before the final `% M` (see
  `+ M` in the template).
- Forgetting to **verify** on a hash match → false positives.
- `int` overflow: do arithmetic in `Long` with a prime `M ≤ ~10⁹` so
  `winHash * B` stays within `Long`.
- Off-by-one in the roll bound (`if (i < n - k)`), or re-rolling past the last window.

**🎤 How interviewers probe it.**
- *"What if two substrings hash the same?"* → verify, or double-hash; state the
  false-positive risk (Google likes this).
- *"Worst-case complexity?"* → O(n·k) if verification always triggers.
- *"How would an adversary break it?"* → craft collisions against a known modulus;
  fix with a random prime/salt.
- *"Longest duplicate substring?"* → binary search on length + rolling-hash set
  (LC 1044).

---

## ⚠ When hashing is the WRONG answer

Hashing is a reflex — but three requirements make it the wrong tool, and a fourth
makes it *dangerous*. Knowing these is what separates strong candidates.

**🧠 Why hashing fails these.** A hash table deliberately **destroys order** to buy
O(1) lookup. So anything that *needs* order or *needs* a guarantee is out:

| You need… | Why HashMap fails | Use instead |
|-----------|-------------------|-------------|
| **Sorted iteration / min / max** | buckets have no order | `TreeMap`/`TreeSet` (O(log n)), or sort |
| **Range queries** ("keys in [a,b]", floor/ceil, next-greater) | can't scan a hash by value | `TreeMap`, Fenwick/segment tree |
| **Worst-case guarantee** (real-time, adversarial) | O(n) if collisions pile up | balanced BST (`TreeMap`), guaranteed O(log n) |
| **Order of insertion preserved** | unspecified iteration order | `LinkedHashMap`/`LinkedHashSet` |

### Adversarial hash collisions (and the fix)

**🧠 The attack.** Competitive-programming judges (and real attackers — the 2011
"hash-flooding" DoS) exploit that Java's `String.hashCode` is a **fixed, public
formula**. Given the formula, you can generate thousands of distinct strings that
all hash to the **same bucket**, collapsing a `HashMap<String, …>` to a single O(n)
chain and turning an O(n) algorithm into **O(n²)** — a Time-Limit-Exceeded, or a
server DoS. (This is why you sometimes see an otherwise-correct `HashMap` solution
TLE on Codeforces but a `TreeMap` or sorted approach pass.)

**The fixes:**

- **Randomise / salt the key.** XOR keys with a random 64-bit constant chosen at
  runtime, or wrap in a custom key type with a salted `hashCode`. The adversary can't
  precompute collisions against a seed they don't know.
- **Use a `TreeMap`/`TreeSet`** — O(log n) guaranteed, immune to hash flooding
  (order-based, not hash-based).
- **Custom hash for integer keys** (the "splitmix"/multiply-shift trick) when using
  `HashMap<Long, …>` on adversarial numeric inputs.

```kotlin
// Salted integer hashing to defeat crafted collisions on HashMap<Long, …>
class SafeMap {
    private val salt = System.nanoTime()               // unknown to the adversary
    private fun mix(x: Long): Long {                    // splitmix64-style avalanche
        var z = x + salt + -0x61c8864680b583ebL
        z = (z xor (z ushr 30)) * -0x40a7b892e31b1a47L
        z = (z xor (z ushr 27)) * -0x6b2fb644ecceee15L
        return z xor (z ushr 31)
    }
    private val map = HashMap<Long, Int>()
    fun put(k: Long, v: Int) = map.put(mix(k), v)
    fun get(k: Long) = map[mix(k)]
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
- *"Guarantee O(log n) worst case for lookups."* → balanced BST, not hashing.

---

## 📋 Problem set — Hashing

Ordered easy → hard. ⭐ = must-do. Six worked in full; the rest are triggers.

### 🧩 Worked: 1. Group Anagrams ⭐

🔗 **[LeetCode 49 · Group Anagrams](https://leetcode.com/problems/group-anagrams/)** — *Medium*

**Medium** — the canonical "group by a canonical key" problem.

**Restate.** Partition a list of words so that words which are anagrams of each other
land in the same group.

**The trigger.** "Group items that are rearrangements of each other" → map from a
**normalised key** to the bucket of members.

**Brute force.** Compare every pair for anagram-ness → **O(n²·k)**.

**Key insight.** All anagrams share the same **sorted letters** (or the same
26-letter count vector). Use that as a `HashMap` key; each word appends to its
bucket in O(1) → one pass.

```kotlin
fun groupAnagrams(strs: Array<String>): List<List<String>> {
    val groups = HashMap<String, MutableList<String>>()
    for (s in strs) {
        val cnt = IntArray(26)                       // count-signature key: O(k), no sort
        for (c in s) cnt[c - 'a']++
        val key = cnt.joinToString(",")              // canonical, e.g. "1,0,0,...,1"
        groups.getOrPut(key) { mutableListOf() }.add(s)
    }
    return groups.values.toList()
}
```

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

**Variants.** Sorted-key version (simpler, slower). Group by shifted-pattern
(LC 249). Anagram *substrings* → sliding window (LC 438,
[two pointers](06-two-pointers-and-sliding-window.md)).

---

### 🧩 Worked: 2. Top K Frequent Elements ⭐

🔗 **[LeetCode 347 · Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/)** — *Medium*

**Medium** — frequency map + selection; the "don't fully sort" insight.

**Restate.** Return the `k` most frequent values in an array.

**The trigger.** "k most frequent / common" → frequency map, then pick the top k.

**Brute force.** Count, then **sort** all distinct counts descending, take k →
**O(n log n)**.

**Key insight.** You don't need a full sort. Two better options: (a) a **size-k
min-heap** of (count, value) → O(n log k); or (b) **bucket sort** by frequency —
frequencies are in `1..n`, so index an array `buckets[freq]` and read from the top →
**O(n)**.

```kotlin
// Bucket-sort approach: O(n)
fun topKFrequent(nums: IntArray, k: Int): IntArray {
    val freq = HashMap<Int, Int>()
    for (x in nums) freq.merge(x, 1, Int::plus)
    val buckets = Array(nums.size + 1) { mutableListOf<Int>() }   // index = frequency
    for ((value, f) in freq) buckets[f].add(value)
    val res = ArrayList<Int>(k)
    var f = nums.size
    while (f >= 1 && res.size < k) { res.addAll(buckets[f]); f-- }
    return res.take(k).toIntArray()
}
```

**Dry run** on `nums = [1,1,1,2,2,3]`, `k = 2`:

| step | state |
|------|-------|
| freq | {1→3, 2→2, 3→1} |
| buckets | idx3→[1], idx2→[2], idx1→[3] |
| read f=6..1 | f=3→add 1; f=2→add 2 → size 2, stop |

Answer `[1, 2]`. ✓

**Complexity.** Bucket sort **O(n)** time, O(n) space. Heap variant O(n log k). **Why
bucket sort is O(n):** frequencies are bounded by `n`, so bucketing avoids the
`log` of sorting/heaps.

**Variants.** Top K frequent **words** with tie-break by lexicographic order
(LC 692) → heap with a custom comparator. K most frequent as a stream → heap.

---

### 🧩 Worked: 3. Longest Consecutive Sequence ⭐

🔗 **[LeetCode 128 · Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/)** — *Medium*

**Medium** — the "O(n) with a hashset, not O(n log n) by sorting" classic.

**Restate.** Given an unsorted array, find the length of the longest run of
consecutive integers (e.g. `[100,4,200,1,3,2]` → `1,2,3,4` → 4).

**The trigger.** "Consecutive integers" + "**O(n)**" (so sorting's O(n log n) is too
slow) → hashset membership.

**Brute force.** Sort, then scan runs → **O(n log n)**. Correct but not optimal.

**Key insight.** Put everything in a hashset. A number `x` is the **start** of a run
iff `x - 1` is **not** in the set. Only from those starts do you walk forward
(`x, x+1, x+2, …`) counting. Each number is visited at most twice (once as a
candidate, once during a walk) → **O(n)**.

```kotlin
fun longestConsecutive(nums: IntArray): Int {
    val set = nums.toHashSet()
    var best = 0
    for (x in set) {
        if (x - 1 in set) continue          // not a run start — skip
        var len = 1; var cur = x
        while (cur + 1 in set) { cur++; len++ }   // walk the run once
        best = maxOf(best, len)
    }
    return best
}
```

**Dry run** on `[100, 4, 200, 1, 3, 2]`, set = {1,2,3,4,100,200}:

| x | x−1 in set? | action | run len |
|---|-------------|--------|---------|
| 1 | 0? no | walk 1→2→3→4 | 4 → best 4 |
| 2 | 1? yes | skip | — |
| 3 | 2? yes | skip | — |
| 4 | 3? yes | skip | — |
| 100 | 99? no | walk 100 | 1 |
| 200 | 199? no | walk 200 | 1 |

Answer **4**. ✓

**Complexity.** O(n) time, O(n) space. **Why O(n) despite the inner `while`:** the
`x-1 in set` guard means each run is walked from its start *once only* — the total
work across all walks is ≤ n.

**Variants.** Longest consecutive with duplicates ignored (same). Binary-tree
version (LC 298). "Longest consecutive sequence you can form after k changes" →
sliding-window variant.

---

### 🧩 Worked: 4. 4Sum II ⭐

🔗 **[LeetCode 454 · 4Sum II](https://leetcode.com/problems/4sum-ii/)** — *Medium*

**Medium** — the "split into halves and hash the complement" trick that turns O(n⁴)
into O(n²).

**Restate.** Given four arrays A, B, C, D of length n, count tuples `(i,j,k,l)` with
`A[i] + B[j] + C[k] + D[l] == 0`.

**The trigger.** "Count quadruples summing to a target across separate arrays" →
split into two pairs and use a complement map.

**Brute force.** Four nested loops → **O(n⁴)**.

**Key insight.** Precompute **all pair sums of A and B** into a frequency map
(`sumAB → count`). Then for each pair of C and D, the needed complement is
`-(C[k] + D[l])`; add its stored frequency. Two O(n²) passes → **O(n²)** total.

```kotlin
fun fourSumCount(A: IntArray, B: IntArray, C: IntArray, D: IntArray): Int {
    val ab = HashMap<Int, Int>()
    for (a in A) for (b in B) ab.merge(a + b, 1, Int::plus)   // all A+B sums
    var count = 0
    for (c in C) for (d in D) count += ab.getOrDefault(-(c + d), 0)
    return count
}
```

**Dry run** on `A=[1,2], B=[-2,-1], C=[-1,2], D=[0,2]`:

`ab` (A+B sums): 1+(−2)=−1, 1+(−1)=0, 2+(−2)=0, 2+(−1)=1 → {−1:1, 0:2, 1:1}.

| c | d | need = −(c+d) | ab[need] | count |
|---|---|---------------|----------|-------|
| −1 | 0 | 1 | 1 | 1 |
| −1 | 2 | −1 | 1 | 2 |
| 2 | 0 | −2 | 0 | 2 |
| 2 | 2 | −4 | 0 | 2 |

Answer **2**. ✓

**Complexity.** O(n²) time, O(n²) space (the map can hold up to n² distinct sums).
**Why:** hashing the first half's sums lets the second half look up complements in
O(1), collapsing two of the four loops.

**Variants.** 4Sum on a single array with distinct-quadruple constraints (LC 18) →
sort + two pointers, *not* this (dedup matters there). Meet-in-the-middle for subset
sums generalises this halving idea.

---

### 🧩 Worked: 5. LRU Cache ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium*

**Medium** — the flagship "HashMap + ordering structure" design problem.

**Restate.** Build a cache with `get(key)` and `put(key, value)` both **O(1)** that
evicts the **least-recently-used** entry when it exceeds a fixed capacity.

**The trigger.** "O(1) get and put" + "evict least recently used" → hashmap for
lookup + a structure that tracks recency order in O(1).

**Brute force.** A list with timestamps → finding the LRU is O(n) per eviction.

**Key insight.** Combine two structures: a **HashMap** `key → node` for O(1) lookup,
and a **doubly linked list** ordered most-recent → least-recent for O(1) move-to-front
and O(1) tail eviction. (Java's `LinkedHashMap` in access-order mode does exactly
this internally.) On the JVM you can lean on it directly:

```kotlin
class LRUCache(private val capacity: Int) {
    private val map = object : LinkedHashMap<Int, Int>(16, 0.75f, true) {  // accessOrder=true
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>) = size > capacity
    }
    fun get(key: Int): Int = map.getOrDefault(key, -1)        // access reorders to MRU
    fun put(key: Int, value: Int) { map[key] = value }        // eviction is automatic
}
```

Interviewers often want the **by-hand** version to prove you understand it:

```kotlin
class LRUCacheManual(private val cap: Int) {
    private class Node(val key: Int, var value: Int) { var prev: Node? = null; var next: Node? = null }
    private val map = HashMap<Int, Node>()
    private val head = Node(0, 0); private val tail = Node(0, 0)   // sentinels
    init { head.next = tail; tail.prev = head }

    private fun remove(n: Node) { n.prev!!.next = n.next; n.next!!.prev = n.prev }
    private fun addFront(n: Node) { n.next = head.next; n.prev = head; head.next!!.prev = n; head.next = n }

    fun get(key: Int): Int {
        val n = map[key] ?: return -1
        remove(n); addFront(n)                       // mark most-recently-used
        return n.value
    }
    fun put(key: Int, value: Int) {
        map[key]?.let { remove(it) }
        val n = Node(key, value); addFront(n); map[key] = n
        if (map.size > cap) {                        // evict LRU at the tail
            val lru = tail.prev!!; remove(lru); map.remove(lru.key)
        }
    }
}
```

**Dry run** (capacity 2): `put(1,1), put(2,2), get(1)→1, put(3,3) [evicts 2],
get(2)→-1`.

| op | list (MRU→LRU) | map keys | returns |
|----|----------------|----------|---------|
| put(1,1) | 1 | {1} | — |
| put(2,2) | 2,1 | {1,2} | — |
| get(1) | 1,2 | {1,2} | 1 |
| put(3,3) | 3,1 (2 evicted) | {1,3} | — |
| get(2) | — | {1,3} | −1 |

**Complexity.** O(1) `get` and `put`; O(capacity) space. **Why O(1):** map gives O(1)
find; the doubly linked list gives O(1) unlink + push-front + tail-pop.

**Variants.** LFU cache (LC 460) → frequency buckets, harder. TTL/expiry caches.
Thread-safe LRU → concurrency concerns.

---

### 🧩 Worked: 6. Repeated DNA Sequences (rolling hash) ⭐

🔗 **[LeetCode 187 · Repeated DNA Sequences](https://leetcode.com/problems/repeated-dna-sequences/)** — *Medium*

**Medium** — showcases rolling hash / a fixed-window seen-set.

**Restate.** Return all length-10 substrings that appear **more than once** in a DNA
string over the alphabet `{A, C, G, T}`.

**The trigger.** "All repeated fixed-length substrings" → hash each window; a
seen-set (or rolling hash) finds repeats in one pass.

**Brute force.** Take every length-10 `substring` (O(n) of them, each O(10) to build
and hash) into a set — actually O(n) here since the window is constant, but general
readers should note `substring` copies. The instructive version uses a **rolling
2-bit encoding**.

**Key insight.** Each base fits in **2 bits** (A=0, C=1, G=2, T=3), so a length-10
window is a **20-bit integer** — a perfect, collision-free rolling hash. Slide by
masking off the top 2 bits and shifting in the new base. Track seen encodings; on the
second sighting, record the substring.

```kotlin
fun findRepeatedDnaSequences(s: String): List<String> {
    if (s.length < 10) return emptyList()
    val code = IntArray(26).also { it['C'.code - 'A'.code] = 1; it['G'.code - 'A'.code] = 2; it['T'.code - 'A'.code] = 3 }
    val seen = HashSet<Int>(); val added = HashSet<Int>(); val res = ArrayList<String>()
    var hash = 0; val mask = (1 shl 20) - 1                 // keep low 20 bits (10 bases)
    for (i in s.indices) {
        hash = ((hash shl 2) or code[s[i].code - 'A'.code]) and mask
        if (i >= 9) {                                       // first full window at i=9
            if (!seen.add(hash) && added.add(hash)) res.add(s.substring(i - 9, i + 1))
        }
    }
    return res
}
```

**Dry run** (conceptual) on `"AAAAACCCCCAAAAACCCCC..."`: the encoding of the first
`AAAAACCCCC` window recurs later; `seen.add` returns false on the repeat, `added`
guards against reporting it twice.

**Complexity.** O(n) time, O(n) space. **Why:** the 20-bit code is an O(1) rolling
hash with no collisions (exact encoding), so each window is processed in O(1).

**Variants.** General alphabet → polynomial rolling hash + verification (collisions
possible). Longest duplicated substring (LC 1044) → binary search on length +
rolling hash.

---

### The rest — trigger table

| # | Problem | Diff | Trigger | Key insight | Complexity |
|---|---------|------|---------|-------------|------------|
| ⭐ | [Two Sum](https://leetcode.com/problems/two-sum/) (1) | Easy | "pair sums to target, indices" | complement in an index map | O(n)/O(n) |
| ⭐ | [Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) (217) | Easy | "any repeats?" | hashset `add` returns false on dup | O(n)/O(n) |
| ⭐ | [Valid Anagram](https://leetcode.com/problems/valid-anagram/) (242) | Easy | "same letters rearranged" | size-26 count vectors equal | O(n)/O(1) |
| ⭐ | First Unique Character (387) | Easy | "first non-repeating char" | frequency pass, then index scan | O(n)/O(1) |
| ⭐ | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) (49) | Medium | "bucket rearrangements" | canonical key (sorted / 26-count) | O(nk)/O(nk) |
| ⭐ | [Top K Frequent Elements](https://leetcode.com/problems/top-k-frequent-elements/) (347) | Medium | "k most common" | freq map + bucket sort / heap | O(n)/O(n) |
| ⭐ | [Subarray Sum Equals K](https://leetcode.com/problems/subarray-sum-equals-k/) (560) | Medium | "count subarrays sum = k, negatives" | prefix sum + freq map, seed {0:1} | O(n)/O(n) |
| ⭐ | [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) (128) | Medium | "consecutive run, O(n)" | hashset; only walk from run starts | O(n)/O(n) |
| ⭐ | Longest Substring Without Repeating (3) | Medium | "no repeats window" | sliding window + last-seen map | O(n)/O(min(n,Σ)) |
| ⭐ | [4Sum II](https://leetcode.com/problems/4sum-ii/) (454) | Medium | "quadruple sum = 0, 4 arrays" | hash A+B sums, look up complements | O(n²)/O(n²) |
| ⭐ | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) (380) | Medium | "O(1) insert/delete/**random**" | array + value→index map, swap-remove | O(1)/O(n) |
| ⭐ | [LRU Cache](https://leetcode.com/problems/lru-cache/) (146) | Medium | "O(1) get/put, evict oldest" | hashmap + doubly linked list | O(1)/O(cap) |
| | [Design HashMap](https://leetcode.com/problems/design-hashmap/) (706) | Easy | "build a map from scratch" | array of buckets + chaining | O(1) avg |
| | [LFU Cache](https://leetcode.com/problems/lfu-cache/) (460) | Hard | "evict least **frequently** used" | freq buckets + linked lists + min-freq | O(1)/O(cap) |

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [04 · Arrays & Strings](04-arrays-and-strings.md) | [README](README.md) | [06 · Two Pointers & Sliding Window](06-two-pointers-and-sliding-window.md) |
