# 20 · Advanced Data Structures

> The structures in this chapter are the ones that separate "I can pass the phone screen" from "I can survive the hard on-site." Each one exists because a naive array or hash map is too slow for a specific access pattern — and each one has a signature giveaway in the problem statement that tells you to reach for it.

**In this chapter:**

- [🧭 Decode Before Choosing](#-decode-an-advanced-data-structure-question-before-naming-a-structure)
- [🌳 Trie (Prefix Tree)](#-trie-prefix-tree)
- [🔗 Union-Find (Disjoint Set Union)](#-union-find-disjoint-set-union)
- [🌲 Segment Tree](#-segment-tree)
- [🎋 Fenwick Tree (Binary Indexed Tree, BIT)](#-fenwick-tree-binary-indexed-tree)
- [⚡ Sparse Table and Binary Lifting](#-sparse-table-and-binary-lifting)
- [🗄️ Least Recently Used (LRU) and Least Frequently Used (LFU) Caches](#-lru-and-lfu-caches)
- [🧭 Ordered Structures on the Java Virtual Machine (JVM)](#-ordered-structures-on-the-jvm)
- [🪜 Skip List and Balanced BSTs](#-skip-list-and-balanced-bsts)
- [🎲 Probabilistic Structures](#-probabilistic-structures)
- [🔤 String-Matching Structures](#-string-matching-structures)
- [⚖️ Four Explicit Decisions (recap)](#-four-decisions-that-should-be-explicit)
- [🗺️ What to Learn, in What Order, for Which Company](#-what-to-learn-in-what-order-for-which-company)
- [📋 Problem Set — Advanced Data Structures](#-problem-set--advanced-data-structures)
- [📚 References & Further Reading](#-references--further-reading)
- [📇 Problem Index](#-problem-index)

Each section moves from the problem and stored state to legal use, costs,
alternatives, and failure modes; implementation topics add a diagram and Kotlin
template. Read the core structures in order; the decision tables come afterwards.

> 🧠 **Reframe:** **Where this fits:** Chapters 03–14 covered general-purpose containers; this chapter introduces **workload-specialised structures** that trade extra book-keeping for logarithmic or constant time when a specific operation (prefix search, dynamic connectivity, mutable range query, or eviction) becomes the bottleneck.

## 🧭 Decode an advanced-data-structure question before naming a structure

Do not start from a favourite template. Fill this six-row card from the prompt, then choose the *smallest* structure whose guarantees cover the workload.

| Decoder field | What to write down | Advanced-structure interpretation |
|---|---|---|
| **What is given / asked?** | Data shape, operations, and required return value | Words and prefixes? Edges and connectivity? Mutable ranges? Text and a pattern? |
| **Constraints / guarantees** | `n`, query count, alphabet, static vs mutable, online vs offline, exact vs probabilistic (allows a controlled chance of error) | `10^5` mixed operations usually needs `O(log n)` or better; lowercase letters permit 26-child trie nodes; static data permits preprocessing. *Online* = answer each query before seeing the next; *offline* = all queries known up front, so you may reorder them |
| **Extracted signals** | Repeated work in the brute force | Repeated prefix scans, repeated graph traversals, repeated range aggregation, or repeated character comparisons |
| **Legal tools** | Candidate plus the precondition that makes it sound | Trie for prefix navigation; **disjoint set union (DSU)**, the other name for Union-Find, only when connectivity grows; sparse table only for static **idempotent** queries (an idempotent merge is one where combining a value with itself changes nothing, like `min` or `max`); rolling hash only with collision handling |
| **Target complexity** | Budget per build, update, and query | State it as a workload: for example, build `O(n log n)`, then each of `q` queries `O(1)` |
| **Next diagnostic move** | One test that separates the remaining candidates | Ask “updates?”, “need prefix enumeration or exact membership?”, “must return the path?”, “one pattern or many?”, “can collisions be tolerated?” |

```mermaid
flowchart TD
    A["Write the operations,<br/>not the topic name"] --> B{"What repeats?"}
    B -->|"prefix navigation"| C["Trie or HashMap"]
    B -->|"connectivity after merges"| D["DSU or graph traversal"]
    B -->|"range query"| E["Fenwick, segment tree,<br/>sparse table, or prefix sums"]
    B -->|"pattern/text comparison"| F["Knuth-Morris-Pratt (KMP),<br/>Z, or rolling hash"]
    C --> G["Check the legality condition"]
    D --> G
    E --> G
    F --> G
    G --> H["Choose the simplest legal tool<br/>that meets the complexity budget"]
```

---

## 🌳 Trie (Prefix Tree)

**In one line.** A tree where each edge is one character, so every path from the root spells a prefix, and shared prefixes are stored exactly once.

> 🌍 **Real-world analogy.** Picture a paper dictionary cabinet with one drawer for each
first letter, then dividers for the second letter, then the third. Opening `c`, then `a`
puts every `cat`, `car`, and `card` entry together without scanning unrelated words. Each
drawer and divider is one trie node; the route through them is the prefix.

**🧠 Why it works.** The load-bearing invariant: **the node you reach after consuming characters `c₀c₁…cₖ` represents exactly the set of stored words that begin with that prefix, and nothing else.** Because each character deterministically selects one child, looking up a word of length `L` is `L` pointer hops — *independent of how many words are in the trie*. That is the entire point, so say it out loud in an interview:

> ⚠️ **The complexity of a trie is in terms of the word length `L`, not the dictionary size `N`.** `insert`, `search`, and `startsWith` are all `O(L)`. A hash set also gives `O(L)` membership (you must hash all `L` characters), but it *cannot* answer "how many stored words start with `an`" without scanning everything. The trie answers prefix questions for free — that is why it is not just a slower hash set.

**The diagram.** A trie holding `["cat", "car", "card", "dog"]`. Nodes marked `*` are word terminals.

```mermaid
graph TD
    root("root")
    root --> letterC["c"]
    root --> letterD["d"]
    letterC --> letterA["a"]
    letterA --> letterT["t #42;"]
    letterA --> letterR["r #42;"]
    letterR --> letterD2["d #42;"]
    letterD --> letterO["o"]
    letterO --> letterG["g #42;"]
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `root` | Empty prefix — the entry point, holds no character itself |
| Edge `root → c` | The character `c`; following it means "words starting with c" |
| Node `a` under `c` | The prefix `ca` — shared by `cat`, `car`, `card` (stored once) |
| `*` marker | `isEnd = true` — a complete word ends here |
| `t *` and `r *` siblings | `cat` and `car` diverge at the third character |
| `d *` under `r *` | `car` is a prefix of `card`; both are valid words on one path |

**Kotlin template — node design matters.** You have two choices for the children map, and interviewers will ask which you picked and why.

```kotlin
// Option A: fixed array — fastest, assumes a known small alphabet (lowercase a-z)
class TrieNode {
    val children = arrayOfNulls<TrieNode>(26)   // index = letter - 'a'
    var isEnd = false
    var word: String? = null                    // optional payload for Word Search II
}

class Trie {
    private val root = TrieNode()

    fun insert(word: String) {
        var node = root
        for (letter in word) {
            val letterIndex = letter - 'a'
            if (node.children[letterIndex] == null) node.children[letterIndex] = TrieNode()
            node = node.children[letterIndex]!!
        }
        node.isEnd = true                        // mark terminal ONLY at the end
    }

    fun search(word: String): Boolean {
        val node = walk(word) ?: return false
        return node.isEnd                        // prefix present AND is a full word
    }

    fun startsWith(prefix: String): Boolean = walk(prefix) != null

    private fun walk(text: String): TrieNode? {  // shared descent for search/startsWith
        var node = root
        for (letter in text) {
            val next = node.children[letter - 'a'] ?: return null
            node = next
        }
        return node
    }
}
```

```kotlin
// Option B: hash map — flexible alphabet (unicode, mixed case, huge charset).
// Named differently from Option A's TrieNode so both can be shown; in real code you
// pick one design and call it TrieNode.
class MapTrieNode {
    val children = HashMap<Char, MapTrieNode>()
    var isEnd = false
}
// children.getOrPut(letter) { MapTrieNode() } to insert; children[letter] to descend
```

**Array vs HashMap children — the decision table:**

| Aspect | `Array(26)` | `HashMap<Char, MapTrieNode>` |
|---|---|---|
| Child lookup | `O(1)`, no hashing, cache-friendly | `O(1)` expected, hashing + boxing overhead |
| Memory per node | 26 references *always* (≈208 bytes on 64-bit), even for one child | Only allocated children, but map overhead per entry |
| Sparse tries (few children/node) | Wasteful — mostly nulls | Compact |
| Large/unknown alphabet | Impossible or huge arrays | Natural fit |
| Interview default | ✅ Lowercase-only problems (most LeetCode, abbreviated **LC** below) | ✅ When charset is unknown or huge |

*Sparse* here means the usual data sense: most slots are empty, so storing every slot
wastes space.

> 💡 **Say this:** "I'll use a 26-slot array because the constraints say lowercase English letters, so lookups are branch-free and it fits on the whiteboard. If the alphabet were unicode I'd switch to a `HashMap` to avoid a 65k-wide array per node."

**Dry run** on `insert("cat")`, `insert("car")`, `insert("dog")`, then `startsWith("ca")`.

Inserting `cat` — one row per turn of `for (letter in word)`, starting with `node = root`:

| `letter` | `letterIndex = letter - 'a'` | `node.children[letterIndex]` before | action | `node` now spells |
|---|---|---|---|---|
| `c` | 2 | `null` | allocate a `TrieNode` | `c` |
| `a` | 0 | `null` | allocate a `TrieNode` | `ca` |
| `t` | 19 | `null` | allocate a `TrieNode` | `cat` |

After the loop, `node.isEnd = true` is set on the `cat` node — and only on that node.
Inserting `car` next reuses the shared prefix instead of rebuilding it:

| `letter` | `letterIndex = letter - 'a'` | `node.children[letterIndex]` before | action | `node` now spells |
|---|---|---|---|---|
| `c` | 2 | the existing `c` node | reuse — no allocation | `c` |
| `a` | 0 | the existing `ca` node | reuse — no allocation | `ca` |
| `r` | 17 | `null` | allocate a `TrieNode` | `car` |

`insert("dog")` shares nothing with them, so it allocates three fresh nodes under `root`.
The finished trie has **eight** nodes for nine characters, because `ca` is stored once:

| node (by the prefix it spells) | `children` keys present | `isEnd` |
|---|---|---|
| `root` | `c`, `d` | `false` |
| `c` | `a` | `false` |
| `ca` | `t`, `r` | `false` |
| `cat` | — | `true` |
| `car` | — | `true` |
| `d` | `o` | `false` |
| `do` | `g` | `false` |
| `dog` | — | `true` |

Now the queries. `walk` returns the node it lands on (or `null`); `search` additionally
checks `isEnd` on that node, `startsWith` does not:

| call | nodes `walk` visits | `isEnd` there | result |
|---|---|---|---|
| `startsWith("ca")` | `root → c → ca` | not consulted | `true` ✓ |
| `search("ca")` | `root → c → ca` | `false` | `false` ✓ |
| `search("car")` | `root → c → ca → car` | `true` | `true` ✓ |
| `startsWith("cz")` | `root → c`, then `children[25] == null` | — | `false` ✓ |

Rows 1 and 2 walk the **same** two nodes and return **different** answers. That single
`isEnd` check is the whole difference between `search` and `startsWith`.

**⏱️ Complexity.**

| Operation | Time | Space |
|---|---|---|
| `insert(word)` | `O(L)` | `O(L)` new nodes worst case |
| `search(word)` | `O(L)` | `O(1)` |
| `startsWith(prefix)` | `O(L)` | `O(1)` |
| Whole structure | — | `O(total characters × alphabet)` array / `O(total characters)` map |

`L` = length of the query word. **Notice `N` (number of words) never appears.** That independence from dictionary size is the recognition trigger below.

**🎯 How to recognise it.** Reach for a trie when you see: **"prefix", "startsWith", "autocomplete", "dictionary", "spell-check", "common prefix"**, repeated lookups against a fixed word set, or a **grid word-search against many target words** (batch the words into a trie so one grid walk tests all of them at once). Also: any problem about **XOR-maximising pairs of numbers** maps to a *binary* trie (below).

**🐛 Bugs & edge cases.**

- **Empty string** — decide whether `""` is a valid word; if so, `root.isEnd = true`.
- **Marking `isEnd` on the wrong node** — set it after the loop, on the final node, not on intermediate ones.
- **Confusing `search` with `startsWith`** — `search` requires `isEnd`; `startsWith` does not. Reusing one for the other is the classic silent bug.
- **Not null-checking descent** — a missing child means "absent," return early; do not let a `NullPointerException` (NPE) escape.
- **Deleting words** — you must not orphan shared prefixes; either keep a `passCount` per node or leave a **tombstone** (set `isEnd = false` but keep the node, so the path other words need survives). Naive subtree removal corrupts other words.

**🎤 How interviewers probe it.**

- *"Array or hash children — defend your choice."* (**Amazon, Microsoft**) — answer with the alphabet-size / sparsity trade-off above.
- *"Add a wildcard `.` that matches any letter."* (**Meta**, LC 211) — now `search` becomes a **depth-first search (DFS)** that branches over all children on a `.`.
- *"Support delete."* — introduce a reference count so shared prefixes survive.
- *"The dictionary has 10⁶ words but queries are short — what dominates?"* — memory (node count), not query time; motivates a compressed trie / radix tree.

**Is this worth learning for my target company?** **Yes, universally.** Trie is a top-tier must-know: it appears at **Google, Meta, Amazon, Microsoft** regularly (autocomplete, word search, XOR problems), it is cheap to learn, and the binary-trie variant unlocks a whole class of bit problems. If you learn only one structure in this chapter, learn this one.

### 🌳 Trie variants you must recognise

The base trie is a spine. These variants are the same spine with one twist each — interviewers love them because they test whether you *understand* the structure or just memorised `insert`.

**Wildcard search — `WordDictionary` (LC 211).** `addWord` is a normal insert. `search` may contain `.`, which matches any single letter, so search becomes a **DFS**: on a concrete letter, descend one child; on `.`, recurse into *every* non-null child.

```kotlin
class TrieNode {
    val children = arrayOfNulls<TrieNode>(26)
    var isEnd = false
}

class WordDictionary {
    private val root = TrieNode()
    fun addWord(word: String) {
        var node = root
        for (letter in word) {
            val letterIndex = letter - 'a'
            if (node.children[letterIndex] == null) node.children[letterIndex] = TrieNode()
            node = node.children[letterIndex]!!
        }
        node.isEnd = true
    }

    fun search(word: String): Boolean = dfs(word, 0, root)

    private fun dfs(word: String, position: Int, node: TrieNode): Boolean {
        if (position == word.length) return node.isEnd
        val letter = word[position]
        if (letter == '.') {                               // wildcard: try every child
            for (child in node.children) {
                if (child != null && dfs(word, position + 1, child)) return true
            }
            return false
        }
        val next = node.children[letter - 'a'] ?: return false // concrete letter: one path
        return dfs(word, position + 1, next)
    }
}
```

> ⚠️ A query of all dots on a trie of `N` words costs `O(N · L)` worst case — the wildcard defeats the prefix pruning. Mention this; it is the point of the follow-up.

**Word Search II (LC 212) — trie + grid backtracking.** You are given a grid and *many* words. Testing each word with its own DFS is `O(words × cells × 4^L)`. Instead, **put all words into one trie and DFS the grid once**, advancing a trie pointer alongside the grid position; a branch dies the instant the current prefix is absent from the trie. Two optimisations turn this from "times out" to "accepted":

1. **Store the whole word at its terminal node** (instead of a boolean) so you can add it to the result without reconstructing the path.
2. **Null out the terminal after collecting a word, and prune dead leaf nodes** — once a word is found and its node has no children, remove it so later DFS branches abandon that path immediately.

```kotlin
class TrieNode {
    val children = arrayOfNulls<TrieNode>(26)
    var isEnd = false
    var word: String? = null
}

fun buildWordTrie(words: Array<String>): TrieNode {
    val root = TrieNode()
    for (word in words) {
        var node = root
        for (letter in word) {
            val letterIndex = letter - 'a'
            if (node.children[letterIndex] == null) node.children[letterIndex] = TrieNode()
            node = node.children[letterIndex]!!
        }
        node.isEnd = true
        node.word = word
    }
    return root
}

fun findWords(board: Array<CharArray>, words: Array<String>): List<String> {
    if (board.isEmpty() || board[0].isEmpty()) return emptyList()
    val root = buildWordTrie(words)                // word payload lives at terminals
    val result = mutableListOf<String>()
    val rowCount = board.size; val colCount = board[0].size
    fun dfs(row: Int, col: Int, node: TrieNode) {
        val letter = board[row][col]
        if (letter == '#') return                   // already on the current path
        val next = node.children[letter - 'a'] ?: return // prefix not in trie -> prune
        next.word?.let { found -> result.add(found); next.word = null } // collect once
        board[row][col] = '#'                       // mark visited
        if (row > 0) dfs(row - 1, col, next)
        if (row + 1 < rowCount) dfs(row + 1, col, next)
        if (col > 0) dfs(row, col - 1, next)
        if (col + 1 < colCount) dfs(row, col + 1, next)
        board[row][col] = letter                    // restore (backtrack)
        if (next.word == null && next.children.all { child -> child == null }) {
            node.children[letter - 'a'] = null      // dead prefix: prune permanently
        }
    }
    for (row in 0 until rowCount) for (col in 0 until colCount) dfs(row, col, root)
    return result
}
```

**Replace Words (LC 648).** Build a trie of the dictionary *roots*; for each word in the sentence, walk the trie and replace the word with the **shortest root that is a prefix** (stop at the first `isEnd` you hit during descent). `O(total characters)`.

**Longest Word in Dictionary (LC 720).** A word is *buildable* only if **every prefix of it is also a word.** Insert all words, then DFS or **breadth-first search (BFS)** from the root following only `isEnd` children; the deepest reachable terminal (ties broken lexicographically) is the answer. The trie makes the "every prefix present" test structural — you literally can only step onto nodes that are words.

**Design Search Autocomplete (LC 642, premium).** A trie where each terminal stores a **frequency/hot-degree**. On each typed character you descend, then collect the **top-3 completions** in the current subtree (a small heap over the subtree's terminals, or cached top-3 per node). Typing `#` commits the sentence and bumps its count. This is a design-round favourite because it forces you to combine trie descent with a bounded heap.

**Map Sum Pairs (LC 677).** `insert(key, val)` then `sum(prefix)` = total of all
values whose key starts with `prefix`. Storing values only at terminals makes a
query `O(L + subtree size)`. For `O(L)` insert and query, keep the previous value
of every full key and add `newValue - oldValue` to a running `prefixSum` at each
node along that key's path.

### 🔢 Binary trie — maximum XOR of two numbers (LC 421)

**In one line.** Store each integer as its 32-bit path from the **most significant bit (MSB)** down to the **least significant bit (LSB)** in a trie with two children per node (`0` and `1`); then for any query number you can **greedily walk toward the opposite bit** to maximise XOR.

> 🌍 **Real-world analogy.** Imagine a corridor of 32 two-way gates labelled `0` and `1`.
At each gate, taking the side opposite your current label wins a prize whose value halves
at every later gate. You always take the opposite side when it exists because no collection
of later prizes can outweigh the current one.

**🧠 Why the greedy walk is correct.** XOR of two numbers is maximised by making the **highest** bit differ, then the next, and so on — because one high bit outweighs all lower bits combined (`2^k > 2^k − 1`). At each level you *want* the child whose bit is the opposite of your current bit; if it exists, take it and set that result bit to 1; otherwise you are forced into the same-bit child and that result bit is 0. Greedy is optimal precisely because of positional weight — there is never a reason to sacrifice a higher bit for a lower one.

```mermaid
graph TD
    rootNode("root")
    rootNode -->|"bit = 0"| child0["0"]
    rootNode -->|"bit = 1"| child1["1"]
    child1 -->|"query bit = 0"| preferOpposite["prefer opposite child 1"]
    child0 -->|"if child 1 absent"| fallback["fall back to same-bit child 0"]
```

```kotlin
class BinaryTrie {
    private val child = arrayOfNulls<BinaryTrie>(2)   // child[0], child[1]

    fun insert(num: Int) {
        var node = this
        for (bitIndex in 31 downTo 0) {
            val bitValue = (num ushr bitIndex) and 1
            if (node.child[bitValue] == null) node.child[bitValue] = BinaryTrie()
            node = node.child[bitValue]!!
        }
    }

    fun maxXor(num: Int): Int {                       // best XOR of num with any inserted value
        var node = this; var best = 0
        for (bitIndex in 31 downTo 0) {
            val bitValue = (num ushr bitIndex) and 1
            val wantedBit = bitValue xor 1             // we WANT the opposite bit
            if (node.child[wantedBit] != null) {
                best = best or (1 shl bitIndex)       // opposite exists -> this bit contributes
                node = node.child[wantedBit]!!
            } else {
                node = node.child[bitValue]!!         // forced into same bit -> contributes 0
            }
        }
        return best
    }
}

fun findMaximumXOR(nums: IntArray): Int {
    val trie = BinaryTrie()
    var answer = 0
    for (number in nums) { trie.insert(number); answer = maxOf(answer, trie.maxXor(number)) }
    return answer
}
```

**⏱️ Complexity.** `O(32 · n)` = `O(n)` for `n` numbers — 32 levels per insert and per query. This beats the `O(n²)` brute force of testing all pairs, and the constant (32) is fixed. **This is the canonical "bit-by-bit greedy on a trie" pattern**; it generalises to *count pairs with XOR < k*, *maximum XOR with an upper bound*, and *XOR queries on a subtree*.

### 🗜 Compressed tries / radix trees — awareness

A standard trie wastes a node per character even along non-branching chains (`c → a → r → d` is four nodes for `card`). A **compressed trie (radix tree / PATRICIA trie)** collapses each non-branching chain into a single edge labelled with a substring, so the number of nodes is `O(number of words)` rather than `O(total characters)`.

| | Standard trie | Radix / compressed trie |
|---|---|---|
| Node count | `O(total characters)` | `O(number of keys)` |
| Edge label | one character | a substring |
| Lookup | `O(L)` hops | `O(L)` but far fewer nodes touched |
| Where it shows up | interviews, whiteboard | routing tables (IP prefixes), `etcd`, databases |

> 💡 **Interview line:** "For memory-bound tries over long, sparse keys I'd compress non-branching chains into a radix tree — same `O(L)` lookup, node count drops from total-characters to number-of-keys." You rarely have to *implement* one; knowing *when* it matters is the signal.

> 🏭 **Where this is actually used.** Tries power autocomplete, search suggestions, spell
checkers, and longest-prefix matching in IP routing tables.

> 📖 **Go deeper:** [USFCA · Trie](https://www.cs.usfca.edu/~galles/visualization/Trie.html) · [copy-paste trie template](26-templates.md#prefix-trie) · [binary trie template](26-templates.md#13-trie)

---
## 🔗 Union-Find (Disjoint Set Union)

**In one line.** A structure that maintains a partition of `n` elements into disjoint sets and answers "are `a` and `b` in the same set?" plus "merge the sets of `a` and `b`" in near-constant time.

> 🌍 **Real-world analogy.** Merging friend groups at a party. Everyone starts alone. Each time two people shake hands, their whole groups fuse. To check if two people are already in the same group, you follow each person to their group's self-appointed "representative" and see if it's the same one. You never re-poll everybody — you just chase representatives.

**🧠 Why it works.** Model the partition as a **forest of trees**: each element points at a parent, and the **root of a tree is that set's representative**. Two invariants make it fast:

- **Path compression** — during `find`, re-point visited nodes toward the root
  (directly under full compression, or to a grandparent under path halving), so
  future queries are shorter.
- **Union by rank/size** — always attach the **smaller/shorter** tree under the **larger/taller** one, so trees never get needlessly deep. (*Rank* is a cheap upper bound on a tree's height; *size* is its node count. Either works; the template below uses size because it is easier to reason about and gives you `componentSize` for free.)

Individually each trick gives `O(log n)`. **Combined, they give `O(α(n))` amortised per operation** — *amortised* meaning averaged over a long run of operations, so the occasional expensive `find` is paid for by the many cheap ones it creates. Here `α` is the *inverse Ackermann function*.

> 💡 **State this honestly, don't fake a proof.** "α(n) grows so slowly that it is below 5 for any `n` that fits in the universe, so we treat it as effectively constant. The full amortised proof (Tarjan) is not something I'd reproduce on a whiteboard, but the intuition is that compression pays down future work faster than union can rebuild depth." Interviewers respect the honesty far more than a hand-waved 'it's O(1) because compression'.

**The diagram.** Left: a tall chain before compression. Right: after `find(3)` with path halving, each visited node skips a level to point at its grandparent.

```mermaid
graph TD
    subgraph "Before find #40;3#41;"
        a0["0 root"] --> a1["1"]
        a1 --> a2["2"]
        a2 --> a3["3"]
    end
    subgraph "After find #40;3#41; halves the path"
        b0["0 root"]
        b0 --> b1["1"]
        b1 --> b2["2"]
        b1 --> b3["3"]
    end
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `0 root` | The representative of the set — `parent[0] == 0` |
| Chain `0 → 1 → 2 → 3` | A degenerate deep tree — `find(3)` would take 3 hops |
| After path halving | Visited nodes skip a level; repeated `find` calls flatten further |
| Two separate subgraphs | The *same* set before and after a query flattened it |

**Kotlin template — the one you write from memory.**

```kotlin
class UnionFind(elementCount: Int) {
    private val parent = IntArray(elementCount) { element -> element } // each element starts as its own root
    private val size = IntArray(elementCount) { 1 } // size[root] = number of nodes in that tree
    var components = elementCount             // live count of disjoint sets
        private set

    fun find(element: Int): Int {             // path HALVING: iterative, no recursion depth risk
        var root = element
        while (parent[root] != root) {
            parent[root] = parent[parent[root]] // point at grandparent -> halves the path
            root = parent[root]
        }
        return root
    }

    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA); val rootB = find(nodeB)
        if (rootA == rootB) return false      // already together -> no merge (useful signal!)
        val (big, small) = if (size[rootA] >= size[rootB]) rootA to rootB else rootB to rootA
        parent[small] = big                   // union by SIZE: small hangs under big
        size[big] += size[small]
        components--                           // one fewer disjoint set
        return true
    }

    fun connected(nodeA: Int, nodeB: Int): Boolean = find(nodeA) == find(nodeB)
    fun componentSize(element: Int): Int = size[find(element)]
}
```

> 💡 **Path halving vs full path compression.** Halving (`parent[root] = parent[parent[root]]`) is iterative, allocation-free, avoids recursion-stack overflow on adversarial inputs, and is asymptotically identical to full compression. Prefer it on a whiteboard. **`union` returning `false` when already connected is not decoration** — for cycle-detection problems (redundant connection) that return value *is* the answer.

**Dry run** on `UnionFind(6)` with the edge list `(0,1)`, `(2,3)`, `(1,3)`, `(4,5)`, then
a connectivity query and one repeat edge:

| step | call | `parent` | `size` | `components` |
|---|---|---|---|---|
| 0 | `UnionFind(6)` | `[0,1,2,3,4,5]` | `[1,1,1,1,1,1]` | 6 |
| 1 | `union(0,1)` → `true` | `[0,0,2,3,4,5]` | `[2,1,1,1,1,1]` | 5 |
| 2 | `union(2,3)` → `true` | `[0,0,2,2,4,5]` | `[2,1,2,1,1,1]` | 4 |
| 3 | `union(1,3)` → `true` | `[0,0,0,2,4,5]` | `[4,1,2,1,1,1]` | 3 |
| 4 | `union(4,5)` → `true` | `[0,0,0,2,4,4]` | `[4,1,2,1,2,1]` | 2 |
| 5 | `connected(3,1)` → `true` | `[0,0,0,0,4,4]` | unchanged | 2 |
| 6 | `union(0,3)` → `false` | unchanged | unchanged | 2 |

Read three things out of that table.

**Step 3 shows union by size choosing the winner.** `find(1)` returns root `0` with
`size[0] == 2`; `find(3)` returns root `2` with `size[2] == 2`. The sizes tie, and
`size[rootA] >= size[rootB]` breaks ties in favour of `rootA`, so `big = 0`, `small = 2`, and
`parent[2] = 0`. Node `3` is *not* touched — it still points at `2`, which now points at
`0`. That leaves a two-hop chain `3 → 2 → 0`, which sets up the next step.

**Step 5 is the path-halving step**, and it is the only row where a plain read rewrites
the forest. Walking `find(3)` line by line, with `root` as the loop variable in the code:

| line of `find` | `root` | what it computes | `parent` after the line |
|---|---|---|---|
| `var root = element` | 3 | `parent[3] == 2`, so the loop runs | `[0,0,0,2,4,4]` |
| `parent[root] = parent[parent[root]]` | 3 | `parent[2]` is `0`, so `parent[3] = 0` | `[0,0,0,0,4,4]` |
| `root = parent[root]` | 0 | hop to the new parent | `[0,0,0,0,4,4]` |
| loop test | 0 | `parent[0] == 0`, so stop | `[0,0,0,0,4,4]` |

`find(3)` returns `0`, `find(1)` returns `0`, so `connected(3,1)` is `true` ✓ — and node
`3` is permanently one hop from its root instead of two. The **partition never changed**;
only the tree's shape did. That is why reads make later reads cheaper.

**Step 6 shows the useful `false`.** `union(0,3)` finds root `0` on both sides, returns
`false`, and touches nothing. Final state: two components, `{0,1,2,3}` and `{4,5}`,
`components == 2` ✓

**⏱️ Complexity.**

| Operation | Time | Notes |
|---|---|---|
| `find` / `union` / `connected` | `O(α(n))` amortised | ≈ `O(1)`; α(n) < 5 for all practical `n` |
| Build (`n` singletons) | `O(n)` | two int arrays |
| Space | `O(n)` | `parent` + `size` |

**🎯 How to recognise it.** Union-Find is the answer when the problem is about **dynamic connectivity, grouping, or merging** and you keep asking *"are these two already in the same group?"*: **"connected components", "provinces", "merge accounts", "number of groups", "detect a cycle in an undirected graph", "friend circles", "is it one connected piece"**. Signal words: **connected, groups, merge, redundant edge, equivalence.** If edges only ever get *added* (never removed), Union-Find usually beats re-running DFS.

**🐛 Bugs & edge cases.**

- **Forgetting to union roots, not elements** — `parent[find(nodeA)] = find(nodeB)`, never `parent[nodeA] = nodeB`. Unioning raw elements corrupts the forest.
- **Recursive `find` stack overflow** — a pathological chain plus recursion blows the stack; use iterative halving.
- **Off-by-one on grid problems** — mapping `(r, c)` to `r * cols + c`; get the width right.
- **Counting components wrong** — decrement only on a *successful* union (`rootA != rootB`).
- **Skipping union by rank/size or path compression** — naive union without rank/size or compression degrades a single `find` to `O(n)`; path compression alone gives `O(log n)` amortised; combining path compression with union by rank/size gives `O(α(n))` amortised.

**🎤 How interviewers probe it.**

- *"Why is it α(n) and not O(1) exactly?"* (**Google**) — answer with the amortisation intuition above; do not claim a false O(1).
- *"Detect the redundant edge."* (**Amazon**, LC 684) — the first `union` that returns `false` is the cycle-closing edge.
- *"Now the graph is directed."* (LC 685) — genuinely harder; see the two-candidate-edge analysis below.
- *"Support deletion / rollback."* — plain DSU can't delete; you need union-by-size **with a rollback stack** (no path compression) for offline / segment-tree-on-time problems. Mention it exists.

**Is this worth learning for my target company?** **Yes — tier-1 must-know, alongside Trie.** DSU shows up constantly at **Amazon, Google, Meta, Microsoft** (provinces, accounts merge, redundant connection, islands). It is small to memorise, the template above is reusable verbatim, and it is the *correct* tool for a whole family of problems where people reach for a clumsy DFS. Learn it cold.

### 🔗 Union-Find applications — the pattern catalogue

Most DSU problems are the template above plus a **mapping** from the problem's objects to integers. Here is the catalogue, easy to hard.

**Number of Provinces (LC 547).** An adjacency matrix; `union(cityA, cityB)` whenever `isConnected[cityA][cityB] == 1`. Answer is `components`. The canonical "count connected components" problem.

**Redundant Connection (LC 684, undirected).** Add edges one by one; the **first edge whose `union` returns `false`** connects two already-connected nodes — it closes a cycle and is the answer. This is DSU's cycle-detection superpower in one line.

**Redundant Connection II (LC 685, directed) — the genuinely tricky one.** In a directed graph that was a rooted tree plus one extra edge, the added edge causes **either** a node with two parents, **or** a cycle, **or both**. The trick is a **two-candidate** analysis:

1. Scan for a node with **two incoming edges**. If found, record the two candidate edges `cand1` (earlier) and `cand2` (later).
2. Run DSU over the edges, **skipping `cand2`** if it exists.
   - If DSU completes with no cycle: the problem was the two-parent conflict → return **`cand2`**.
   - If DSU hits a cycle: 
     - if there was **no** two-parent node, the cycle-closing edge is the answer;
     - if there **was**, the culprit is **`cand1`** (the edge you didn't skip that still formed a cycle).

> ⚠️ This case analysis — *two parents, cycle, or both* — is the whole difficulty. Walk the interviewer through the three scenarios explicitly; guessing one branch is how people fail it.

- **Accounts Merge (LC 721).** Emails are nodes. Union all emails within the same account, and map each email to its owner name. Then group emails by root, sort each group, prefix the name. A textbook "merge by shared attribute" DSU.
- **Most Stones Removed (LC 947).** A stone can be removed if it shares a row or column with another. Union stones by shared row and by shared column; the maximum removable is `stones − components` (each component of size `k` leaves exactly one stone behind).
- **Satisfiability of Equality Equations (LC 990).** Two passes: first union all `a == b` pairs, then verify every `a != b` connects **different** roots. If any `!=` pair shares a root, it's unsatisfiable. A clean equivalence-relation problem.
- **Number of Islands II (LC 305, premium — the *online* version).** Land is added one cell at a time; after each addition report the island count. Each new land cell starts as its own component (`components++`), then unions with any of its 4 already-land neighbours (`components--` per successful merge). **This is why DSU beats DFS here:** DFS would re-scan the whole grid after every addition; DSU updates incrementally in `O(α)`.
- **Swim in Rising Water (LC 778) / Earliest Moment Friends Connect (LC 1101).** Both admit a **"sort events by time, union as time advances"** solution that is a clean alternative to binary-search-on-the-answer:
  - *Swim in Rising Water*: sort cells by elevation; raise the water level one cell at a time, unioning each newly-submerged cell with submerged neighbours; the answer is the elevation at which `top-left` and `bottom-right` first become connected.
  - *Earliest Moment Friends Connect*: sort friendship events by timestamp; union the two people at each event; the answer is the timestamp at which `components` first drops to 1.

> 💡 **Recognition:** whenever a problem has a *monotone threshold* (water level, time) and connectivity that only *grows* as the threshold rises, "sort by threshold + union" is often simpler and faster than binary-searching the threshold and re-checking connectivity each time. See also [07 · Binary Search](07-binary-search.md#binary-search-on-the-answer).

**Kruskal's MST.** The **minimum spanning tree (MST)** — the cheapest set of edges that still connects every vertex — *is* DSU: sort edges by weight ascending, add an edge iff its endpoints are in different components (`union` returns `true`), stop after `n − 1` edges. See [14 · Graphs — Advanced](14-graphs-advanced.md#kruskals-algorithm) for the full treatment and its comparison with Prim's. LC instances: **Min Cost to Connect All Points (1584)**, **Connecting Cities With Minimum Cost**.

### ⚖ Weighted DSU / DSU-with-parity

Sometimes you must track **a relationship to the representative**, not just membership. Store `weight[element] = value(element) / value(parent[element])`; accumulate it during `find`'s compression.

> 🌍 **Real-world analogy.** Imagine joining chains of measuring cups where each card says
how many units one cup holds relative to the next. Joining two chains must preserve every
existing ratio, and walking to the master cup lets you compare any two cups in the chain.

**Evaluate Division (LC 399).** Given `a / b = 2.0`, `b / c = 3.0`, answer `a / c`. Model each variable as a node with `weight[element] = value(element) / value(parent[element])`. `find` multiplies weights along the path (and compresses); if two queried variables share a root, the answer is the ratio of their accumulated weights, else `-1`.

```kotlin
class WeightedDSU {
    private val parent = HashMap<String, String>()
    private val weight = HashMap<String, Double>()   // weight[element] = value(element) / value(parent[element])

    private fun add(element: String) {
        parent.getOrPut(element) { element }
        weight.getOrPut(element) { 1.0 }
    }

    fun find(element: String): String {
        val parentNode = parent[element]!!
        if (parentNode != element) {
            val root = find(parentNode)
            weight[element] = weight[element]!! * weight[parentNode]!! // fold parent's ratio in
            parent[element] = root
        }
        return parent[element]!!
    }

    fun union(nodeA: String, nodeB: String, value: Double) {  // nodeA / nodeB = value
        add(nodeA); add(nodeB)
        val rootA = find(nodeA); val rootB = find(nodeB)
        if (rootA == rootB) return
        // want: value(nodeA)/value(nodeB) = value  =>  set weight[rootA] to satisfy it
        weight[rootA] = value * weight[nodeB]!! / weight[nodeA]!!
        parent[rootA] = rootB
    }

    fun query(nodeA: String, nodeB: String): Double {
        if (nodeA !in parent || nodeB !in parent) return -1.0
        if (find(nodeA) != find(nodeB)) return -1.0
        return weight[nodeA]!! / weight[nodeB]!!      // ratio of the two accumulated weights
    }
}
```

**Bipartite checking / parity DSU.** For "can these be split into two camps?" (LC 886 Possible Bipartition, or detecting odd cycles), store `weight[element] ∈ {0, 1}` = parity relative to the root. Two nodes forced to *differ* must have different parity; if a union demands equal parity where the structure says they must differ, the graph is **not** bipartite. Same machinery as Evaluate Division with XOR instead of multiply.

> 💡 **Interview line:** "Plain DSU tracks *which* set; weighted DSU also tracks *how you relate* to the representative — a ratio for Evaluate Division, a parity bit for bipartite checks. `find` folds the relation in while it compresses."

> 🏭 **Where this is actually used.** Union-Find supports Kruskal's minimum spanning tree
in network design, connected-component image segmentation, and percolation models.
Weighted variants model ratio and parity constraints between connected items.

> 📖 **Go deeper:** [Disjoint set union (CP-Algorithms)](https://cp-algorithms.com/data_structures/disjoint_set_union.html) · [VisuAlgo · Union-Find](https://visualgo.net/en/ufds) · [Kruskal's MST, where DSU pays off](14-graphs-advanced.md#kruskals-algorithm)

---
## 🌲 Segment Tree

**In one line.** A binary tree over array *ranges* where each node stores an aggregate (sum/min/max/…) of its slice, giving `O(log n)` range queries **and** `O(log n)` point/range updates on mutable data.

> 🌍 **Real-world analogy.** A corporate org chart of sales totals. Each manager node caches the total sales of everyone beneath them. When one salesperson's number changes, you only update that person and their chain of managers up to the CEO — not the whole company. Asking "total sales for these three regions" reads a handful of manager caches instead of summing every employee.

**🧠 Why it works.** Build a balanced binary tree where each leaf is one array element and each internal node covers the **union of its two children's ranges**, storing their combined aggregate. Two facts give the `O(log n)` bound:

- **Any query range `[left, right]` decomposes into at most `O(log n)` "canonical" nodes** — *canonical* meaning the handful of already-cached blocks that tile the range exactly, with no gaps and no overlap. As you recurse, at each level **at most 4 nodes are visited per level (and at most 2 are partially overlapped and recursed into)**; fully-covered nodes are read in `O(1)` and not descended. So the work per level is bounded and there are `log n` levels.
- **A point update touches exactly one root-to-leaf path** (`log n` nodes), re-aggregating on the way back up. The tree's balance guarantees the path length.

> 💡 **Why size `4n`?** The array-backed tree is 1-indexed with children `2i` and `2i+1`. If `n` is not a power of two, the tree's last level is ragged and node indices can exceed `2n`. `4n` is the safe upper bound that never overflows for any `n` — it's `2 × (next power of two ≥ n)` in the worst case. Allocate `4n` and stop worrying. (An exact bound is `2 × 2^⌈log₂ n⌉`, but `4n` is what you write.)

**The diagram.** A sum segment tree over `[5, 2, 7, 3]`. Each node shows `range → sum`.

```mermaid
graph TD
    A["range 0..3 sum=17"] --> B["range 0..1 sum=7"]
    A --> C["range 2..3 sum=10"]
    B --> D["range 0..0 = 5"]
    B --> E["range 1..1 = 2"]
    C --> F["range 2..2 = 7"]
    C --> G["range 3..3 = 3"]
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| Root `[0,3] sum=17` | Aggregate over the whole array |
| `[0,1]` and `[2,3]` | The array split in half; each caches its slice's sum |
| Leaves where `low == high` | Individual array elements |
| Query `[1,2]` | Combines leaf `[1,1]=2` and leaf `[2,2]=7` → 9 (two nodes, not a scan) |
| `update(3, 7)` | Set leaf `[3,3]` from 3 to 7, then fix `[2,3]` and the root |

**Kotlin template — recursive, array-backed.**

```kotlin
class SegmentTree(private val data: IntArray) {
    private val size = data.size
    private val tree = LongArray(4 * size)              // 4n is the safe size

    init {
        require(size > 0) { "SegmentTree requires non-empty data" }
        build(1, 0, size - 1)
    }

    private fun build(node: Int, low: Int, high: Int) {
        if (low == high) { tree[node] = data[low].toLong(); return }
        val middle = (low + high) ushr 1                 // ushr avoids overflow vs (low+high)/2
        build(2 * node, low, middle)
        build(2 * node + 1, middle + 1, high)
        tree[node] = tree[2 * node] + tree[2 * node + 1] // pull up children's aggregate
    }

    fun update(index: Int, value: Int) = update(1, 0, size - 1, index, value)

    private fun update(node: Int, low: Int, high: Int, index: Int, value: Int) {
        if (low == high) { tree[node] = value.toLong(); return }
        val middle = (low + high) ushr 1
        if (index <= middle) update(2 * node, low, middle, index, value)
        else                 update(2 * node + 1, middle + 1, high, index, value)
        tree[node] = tree[2 * node] + tree[2 * node + 1] // re-aggregate on the way back up
    }

    fun query(left: Int, right: Int): Long = query(1, 0, size - 1, left, right)

    private fun query(node: Int, low: Int, high: Int, left: Int, right: Int): Long {
        if (right < low || high < left) return 0L        // disjoint: identity for sum
        if (left <= low && high <= right) return tree[node] // fully covered: use the cache
        val middle = (low + high) ushr 1                 // partial: split and combine
        return query(2 * node, low, middle, left, right) +
               query(2 * node + 1, middle + 1, high, left, right)
    }
}
```

> 💡 **To switch aggregate**, change three things consistently: the merge (`+` → `minOf`/`maxOf`), the disjoint-case identity (`0L` → `Long.MAX_VALUE` for min, `Long.MIN_VALUE` for max), and the leaf initialisation. Mixing an identity with the wrong merge is the classic segment-tree bug.

**Dry run** on the 8-element array `data = [5, 2, 7, 3, 9, 1, 4, 6]`.

`build(1, 0, 7)` fills `tree` so that every node caches the sum of one fixed slice. Node
`1` is the root; node `node` has children `2 * node` and `2 * node + 1`:

| `node` | range `[low, high]` | `tree[node]` |
|---|---|---|
| 1 | `[0,7]` | 37 |
| 2 | `[0,3]` | 17 |
| 3 | `[4,7]` | 20 |
| 4 | `[0,1]` | 7 |
| 5 | `[2,3]` | 10 |
| 6 | `[4,5]` | 10 |
| 7 | `[6,7]` | 10 |
| 8 … 15 | `[0,0]` … `[7,7]` | 5, 2, 7, 3, 9, 1, 4, 6 |

Now `query(1, 6)`, whose answer should be `2+7+3+9+1+4 = 26`. Each row is one call to the
private `query(node, low, high, left, right)`, in the order the recursion makes them:

| `node` | range `[low, high]` | which branch fires | returns |
|---|---|---|---|
| 1 | `[0,7]` | partial → split at `middle = 3` | 26 |
| 2 | `[0,3]` | partial → split at `middle = 1` | 12 |
| 4 | `[0,1]` | partial → split at `middle = 0` | 2 |
| 8 | `[0,0]` | `high < left` → disjoint, identity | 0 |
| 9 | `[1,1]` | `left <= low && high <= right` → covered | 2 |
| 5 | `[2,3]` | covered — **not** descended | 10 |
| 3 | `[4,7]` | partial → split at `middle = 5` | 14 |
| 6 | `[4,5]` | covered — **not** descended | 10 |
| 7 | `[6,7]` | partial → split at `middle = 6` | 4 |
| 14 | `[6,6]` | covered | 4 |
| 15 | `[7,7]` | `right < low` → disjoint, identity | 0 |

Only **four** nodes actually supplied a value — `9`, `5`, `6`, `14`, contributing
`2 + 10 + 10 + 4 = 26` ✓. Those four are the *canonical* nodes of `[1,6]`: the largest
precomputed blocks that tile the range exactly. Eleven visits for a six-element sum looks
like a bad deal at `n = 8`, but the visit count grows like `log n` while the range grows
like `n`.

Then `update(5, 8)` (set `data[5]` from `1` to `8`) walks one root-to-leaf path down and
re-aggregates on the way back up:

| `node` | range `[low, high]` | `tree[node]` before | `tree[node]` after |
|---|---|---|---|
| 13 | `[5,5]` | 1 | 8 — the leaf is assigned |
| 6 | `[4,5]` | 10 | 17 |
| 3 | `[4,7]` | 20 | 27 |
| 1 | `[0,7]` | 37 | 44 |

Four nodes changed out of fifteen; every other cached sum is still correct because no
other node's range contains index `5`. Re-running `query(1, 6)` now returns `33` ✓ — the
old `26` plus the `+7` delta.

**⏱️ Complexity.**

| Operation | Time | Space |
|---|---|---|
| Build | `O(n)` | `O(4n) = O(n)` |
| Point update | `O(log n)` | `O(log n)` recursion |
| Range query | `O(log n)` | `O(log n)` recursion |
| Range update (with lazy) | `O(log n)` | — |

**🎯 How to recognise it.** Segment tree is the answer when you need **both range queries and updates on the same mutable array**: **"range sum/min/max with updates", "the array changes between queries", "count elements in a value range as you stream", "range assign / range add".** If the array is **static** (never changes), a prefix-sum array (sum) or sparse table (min/max) is simpler and faster — don't over-engineer.

**🐛 Bugs & edge cases.**

- **Wrong identity for the disjoint case** — returning `0` for a *min* query corrupts results; use `Long.MAX_VALUE`.
- **`4n` too small** — allocating `2n` or `3n` overflows for non-power-of-two `n`; always `4n`.
- **`(low + high) / 2` overflow** — for large indices use `(low + high) ushr 1`.
- **Empty array** (`size == 0`) — reject it or define empty-query behaviour; this
  template rejects it in `init`.
- **Forgetting to re-aggregate after update** — the pull-up line after recursion is mandatory; skipping it leaves stale ancestors.

**🎤 How interviewers probe it.**

- *"Now support range updates, not just point."* → **lazy propagation** (below).
- *"The values are huge / coordinates are sparse."* → **coordinate compression** first, then a tree over the compressed indices (this is how LC 315 works).
- *"Can you do it iteratively?"* → the bottom-up variant (below); common in competitive programming for the constant-factor win.
- *"Segment tree or BIT here?"* (**Google**) → the **binary indexed tree (BIT)**, also called a Fenwick tree, is the next section. If you only need prefix sums + point updates, a BIT is smaller and faster; segment tree earns its keep for min/max, range-assign, or non-invertible merges. See the [decision table](#-fenwick-tree-binary-indexed-tree).

**Is this worth learning for my target company?** **Situational.** For **FAANG coding rounds it is occasionally seen — most often at Google**, and a handful of hard LC problems (307, 315, 715, 699) need it. For **Amazon/Meta/Apple/Microsoft** it is rarely required; a strong BIT + prefix-sum toolkit covers most of what they ask. It is **core for competitive programming (CP).** Verdict: learn the recursive sum/min version and lazy propagation if you target Google or do CP; otherwise prioritise Trie/DSU/heap first and treat this as a stretch topic.

### 🌲 Lazy propagation — range updates in O(log n)

**The problem.** "Add 5 to every element in `[left, right]`" by touching each leaf is `O(n)`. Lazy propagation defers the work.

> 🌍 **Real-world analogy.** A landlord raises the rent for every flat in one wing but writes
one adjustment on the wing's noticeboard instead of replacing every tenant's card
immediately. The adjustment is copied to smaller floors only when someone asks for a
specific flat; the wing total already reflects it.

**🧠 The deferred-update invariant.** When a range update fully covers a node, **apply it to that node's aggregate immediately and park a "lazy" tag on the node meaning "my children still owe this update."** You only *push down* the tag to children when a later query/update needs to descend past that node. Invariant: **a node's stored aggregate is always correct for its range; its lazy tag is the update its children have not yet received.**

```mermaid
graph TD
    parentNode["node 0..7 +5 applied, lazy=5"] -->|"push down when descending"| leftChild["left child gets +5, lazy+=5"]
    parentNode -->|"push down when descending"| rightChild["right child gets +5, lazy+=5"]
    parentNode -.-> afterPush["after push: node lazy=0, children carry the debt"]
```

```kotlin
class LazySegmentTree(private val size: Int) {
    private val tree = LongArray(4 * size)
    private val lazy = LongArray(4 * size)               // pending "add" for each node's subtree

    init { require(size > 0) { "LazySegmentTree requires a non-empty range" } }

    private fun applyAdd(node: Int, low: Int, high: Int, value: Long) {
        tree[node] += (high - low + 1) * value           // aggregate for the whole range at once
        lazy[node] += value                             // remember children still owe value
    }

    private fun push(node: Int, low: Int, high: Int) {  // hand the debt to children
        if (lazy[node] != 0L) {
            val middle = (low + high) ushr 1
            applyAdd(2 * node, low, middle, lazy[node])
            applyAdd(2 * node + 1, middle + 1, high, lazy[node])
            lazy[node] = 0L
        }
    }

    fun updateRange(left: Int, right: Int, value: Long) =
        updateRange(1, 0, size - 1, left, right, value)
    private fun updateRange(
        node: Int, low: Int, high: Int, left: Int, right: Int, value: Long
    ) {
        if (right < low || high < left) return
        if (left <= low && high <= right) { applyAdd(node, low, high, value); return }  // defer
        push(node, low, high)                            // must push before descending
        val middle = (low + high) ushr 1
        updateRange(2 * node, low, middle, left, right, value)
        updateRange(2 * node + 1, middle + 1, high, left, right, value)
        tree[node] = tree[2 * node] + tree[2 * node + 1]
    }

    fun queryRange(left: Int, right: Int): Long = queryRange(1, 0, size - 1, left, right)
    private fun queryRange(node: Int, low: Int, high: Int, left: Int, right: Int): Long {
        if (right < low || high < left) return 0L
        if (left <= low && high <= right) return tree[node]
        push(node, low, high)                            // push before reading children
        val middle = (low + high) ushr 1
        return queryRange(2 * node, low, middle, left, right) +
               queryRange(2 * node + 1, middle + 1, high, left, right)
    }
}
```

> ⚠️ **The two `push` calls are non-negotiable.** Descending past a node with a pending tag *without* pushing reads stale children. The rule: **push before you recurse into children, re-aggregate after.**

### 🌲 Iterative (bottom-up) segment tree

For competitive programming, the iterative form is shorter and has a smaller constant. Leaves live at `tree[size + index]`; internal node `index` has children `2*index`, `2*index+1`; you climb from the leaf.

```kotlin
class IterativeSegTree(data: IntArray) {
    private val size = data.size
    private val tree = LongArray(2 * size)
    init {
        for (index in 0 until size) tree[size + index] = data[index].toLong()
        for (index in size - 1 downTo 1) tree[index] = tree[2 * index] + tree[2 * index + 1]
    }
    fun update(index: Int, value: Int) {
        var position = index + size; tree[position] = value.toLong()
        while (position > 1) {
            position /= 2
            tree[position] = tree[2 * position] + tree[2 * position + 1]
        }
    }
    fun query(left: Int, right: Int): Long {             // half-open [left, right)
        var result = 0L
        var low = left + size
        var high = right + size
        while (low < high) {
            if (low and 1 == 1) result += tree[low++]
            if (high and 1 == 1) result += tree[--high]
            low /= 2; high /= 2
        }
        return result
    }
}
```

> 💡 The iterative version uses only `2n` space (no `4n`) and no recursion, but lazy propagation on it is fiddlier. Use recursive for lazy/range-assign; use iterative for tight point-update + range-query loops in CP.

> 🏭 **Where this is actually used.** Segment and Fenwick trees maintain range statistics
over mutable data, including analytics rollups and workloads with frequent point or range
updates. They are also standard competitive-programming tools.

> 📖 **Go deeper:** [Segment tree (CP-Algorithms)](https://cp-algorithms.com/data_structures/segment_tree.html) · [VisuAlgo · Segment tree](https://visualgo.net/en/segmenttree) · [range-query templates](26-templates.md#14-range-query-structures)

---
## 🎋 Fenwick Tree (Binary Indexed Tree)

**In one line.** A compact array that supports **prefix-sum queries** and **point updates** in `O(log n)` using the binary representation of indices — smaller and faster than a segment tree, but less general.

> 🌍 **Real-world analogy.** A tiered odometer. Each digit wheel covers a different power-of-ten span. To read the total mileage you read a few wheels; to add a mile you nudge a few wheels. A BIT does this in binary: each slot is responsible for a range whose length is a power of two, determined by the lowest set bit of its index.

**🧠 Why it works.** A 1-based `index` is responsible for the range **`(index − lowbit(index), index]`**, where `lowbit(index) = index and (-index)` isolates the lowest set bit. This partitions any prefix `[1, index]` into `O(log n)` such ranges — one per set bit of `index`.

- **Query `prefixSum(index)`**: start with `cursor = index`, add `tree[cursor]`, then strip the lowest set bit (`cursor -= cursor and (-cursor)`) and repeat until `0`. Each step jumps to the range covering the next lower chunk.
- **Update `update(index, delta)`**: start with `cursor = index`, add `delta` to `tree[cursor]`, then *add* the lowest set bit (`cursor += cursor and (-cursor)`) to move to the next slot that includes `index`, until you pass the array.

> 💡 **Why `cursor and (-cursor)` is the lowest set bit.** In two's complement, `-cursor` is `~cursor + 1`, which flips all bits above the lowest set bit and leaves that bit set; `AND`-ing with `cursor` keeps exactly that one bit. This one-liner is the entire mechanical heart of a BIT — be ready to explain it.

**The diagram.** Update tree for a size-8 BIT (`i -> i + lowbit(i)`). Slot `index` covers `lowbit(index)` elements ending at `index`.

```mermaid
graph BT
    T1["1: 1..1"] --> T2["2: 1..2"]
    T3["3: 3..3"] --> T4["4: 1..4"]
    T2 --> T4
    T5["5: 5..5"] --> T6["6: 5..6"]
    T6 --> T8["8: 1..8"]
    T7["7: 7..7"] --> T8
    T4 --> T8
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `index 8 covers [1..8]` | `lowbit(8)=8`, so slot 8 stores the sum of 8 elements |
| `index 6 covers [5..6]` | `lowbit(6)=2`, so slot 6 stores 2 elements |
| `index 7 covers [7..7]` | `lowbit(7)=1`, a single element |
| `prefixSum(7)` | reads slots 7, 6, 4 → `[7]+[5..6]+[1..4]` = `[1..7]` (3 reads) |
| `update(5, delta)` | touches slots 5, 6, 8 (climb by adding lowbit) |

**Kotlin template — the whole thing is ten lines.**

```kotlin
class FenwickTree(size: Int) {
    private val tree = LongArray(size + 1)              // 1-based; index 0 is unused

    fun update(index: Int, delta: Long) {              // add delta at 1-based position
        require(index >= 1) { "Fenwick is 1-indexed; index 0 has no lowest set bit and would loop forever" }
        var cursor = index
        while (cursor < tree.size) { tree[cursor] += delta; cursor += cursor and (-cursor) } // +lowbit
    }

    fun prefixSum(index: Int): Long {                  // sum of [1..index]
        var cursor = index; var sum = 0L
        while (cursor > 0) { sum += tree[cursor]; cursor -= cursor and (-cursor) } // -lowbit
        return sum
    }

    fun rangeSum(left: Int, right: Int): Long =        // inclusive [left, right], 1-based
        prefixSum(right) - prefixSum(left - 1)         // subtract the shorter prefix
}
```

> ⚠️ **BITs are 1-indexed.** Off-by-one here is the #1 BIT bug. If your data is 0-indexed, add 1 on the way in. `rangeSum` relies on **invertibility** (subtraction) — which is exactly why a plain BIT does sums but not min/max.

**Dry run** on the 8-element array `a = [3, 2, 5, 1, 7, 4, 6, 2]` stored 1-based in
`FenwickTree(8)`, built by calling `update(index, a[index - 1])` for `index` in `1..8`.

First the shape. Slot `index` is responsible for exactly `lowbit(index)` elements ending at `index`:

| `index` | `lowbit(index) = index and (-index)` | covered range | `tree[index]` |
|---|---|---|---|
| 1 | 1 | `[1..1]` | 3 |
| 2 | 2 | `[1..2]` | 5 |
| 3 | 1 | `[3..3]` | 5 |
| 4 | 4 | `[1..4]` | 11 |
| 5 | 1 | `[5..5]` | 7 |
| 6 | 2 | `[5..6]` | 11 |
| 7 | 1 | `[7..7]` | 6 |
| 8 | 8 | `[1..8]` | 30 |

No slot holds `a[index - 1]` on its own except where `lowbit(index) == 1`. That is the whole trick:
the ranges are chosen so that **any** prefix is a disjoint union of a few of them.

`prefixSum(7)` walks down by stripping the lowest set bit. Binary `7 = 111₂`, so it takes
exactly three steps — one per set bit:

| iteration | `cursor` | slot's range | `tree[cursor]` added | running `sum` |
|---|---|---|---|---|
| 1 | 7 | `[7..7]` | 6 | 6 |
| 2 | 6 | `[5..6]` | 11 | 17 |
| 3 | 4 | `[1..4]` | 11 | 28 |
| — | 0 | loop test fails | — | returns **28** ✓ |

The three ranges `[7..7]`, `[5..6]`, `[1..4]` tile `[1..7]` with no gap and no overlap, so
the sum is exact. And `rangeSum(3, 6)` is just `prefixSum(6) − prefixSum(2) = 22 − 5 = 17`
✓, matching `5 + 1 + 7 + 4` read directly from `a`.

`update(5, 3)` (add `3` at position 5) climbs the other way, by *adding* the lowest set
bit, visiting every slot whose range contains position 5:

| iteration | `cursor` | slot's range | contains position 5? | `tree[cursor]` before → after |
|---|---|---|---|---|
| 1 | 5 | `[5..5]` | yes | 7 → 10 |
| 2 | 6 | `[5..6]` | yes | 11 → 14 |
| 3 | 8 | `[1..8]` | yes | 30 → 33 |
| — | 16 | past the array | — | loop ends |

Slots 1, 2, 3, 4 and 7 are never touched, because none of their ranges covers position 5.
Re-running `prefixSum(7)` now reads `6 + 14 + 11 = 31` ✓ — the old 28 plus the delta of 3.
Notice the symmetry worth saying out loud in an interview: **queries strip the lowest set
bit and walk left, updates add it and walk right.**

**⏱️ Complexity.**

| Operation | Time | Space |
|---|---|---|
| `update` (point) | `O(log n)` | — |
| `prefixSum` / `rangeSum` | `O(log n)` | — |
| Build from array | `O(n)` (or `O(n log n)` naive) | `O(n)` |
| Whole structure | — | `O(n)` — **a quarter of a `4n` recursive segment tree (`n` vs `4n`)** |

**🎯 How to recognise it.** Reach for a BIT when you need **prefix sums / cumulative counts with point updates** and nothing fancier: **"count of smaller/greater elements to the left/right", "number of inversions", "running rank", "how many seen so far ≤ x".** The tell is *counting occurrences in a value range while streaming*, usually after **coordinate compression** — replacing each value by its position in the sorted list of distinct values, so wild values like `−10⁹` and `10⁹` become small indices a BIT can address. If you need min/max or range-assign, use a segment tree instead.

**🐛 Bugs & edge cases.**

- **0-indexed data into a 1-indexed BIT** — always shift by 1.
- **`prefixSum(0)`** must return `0` (loop doesn't execute) — relied on by `rangeSum(1, right)`.
- **Using it for min/max** — illegal; `rangeMin` needs subtraction, which min doesn't support. (A BIT *can* do prefix-min if you only ever query `min(1..i)` and only decrease values — a niche special case.)
- **Coordinate compression off-by-one** — map values to `1..k`, not `0..k−1`.
- **Overflow** — use `Long` for sums of many large ints.

**🎤 How interviewers probe it.**

- *"Count inversions in the array."* (**Amazon, Google**) — sweep right-to-left, query `prefixSum(rank−1)`, then `update(rank)`.
- *"Now support range updates too."* → difference-array BIT (below), or two BITs for range-update-range-query.
- *"BIT or segment tree?"* → invertible + prefix-sum-only ⇒ BIT; min/max / range-assign / non-invertible ⇒ segment tree.
- *"2-D version?"* → nested BIT, `O(log² n)` (below).

**Is this worth learning for my target company?** **Worth it if you target Google or do CP; a nice-to-have elsewhere.** The BIT is tiny to memorise and it is the cleanest tool for **inversion-counting / count-of-smaller** problems (LC 315, 493, 327) that **Google and occasionally Amazon** ask. For Meta/Apple/Microsoft it's rarely required. Because it's only ~10 lines, the ROI is high: learn it right after segment tree, or *instead of* it if your time is tight and you mainly need counting.

### 🎋 Range update / point query via a difference array

A plain BIT does *point update + range query*. Flip it to **range update + point query** by storing a **difference array** in the BIT: to add `value` to `[left, right]`, do `update(left, +value)` and `update(right + 1, −value)`; then the value at position `index` is `prefixSum(index)`.

```kotlin
// add value to [left, right]:  fenwick.update(left, value);  fenwick.update(right + 1, -value)
// point value at index:  fenwick.prefixSum(index)
```

> 💡 With **two** BITs you can support *both* range-update and range-query in `O(log n)` — a standard trick (maintain `Σ diff` and `Σ diff·(index−1)`). Mention it exists; you rarely have to derive it live.

### 🎋 2-D BIT

For a mutable matrix with **rectangle-sum queries** and **cell updates** (LC 308), nest the structure: each BIT step in the row dimension carries a BIT over columns. Update and query are `O(log m · log n)`.

```kotlin
class BIT2D(private val rows: Int, private val cols: Int) {
    private val tree = Array(rows + 1) { LongArray(cols + 1) }
    fun update(row: Int, col: Int, delta: Long) {
        require(row >= 1 && col >= 1) { "BIT2D is 1-indexed on both axes; a 0 index would loop forever" }
        var rowIndex = row
        while (rowIndex <= rows) {
            var colIndex = col
            while (colIndex <= cols) {
                tree[rowIndex][colIndex] += delta
                colIndex += colIndex and (-colIndex)
            }
            rowIndex += rowIndex and (-rowIndex)
        }
    }
    fun prefix(row: Int, col: Int): Long {
        var rowIndex = row; var sum = 0L
        while (rowIndex > 0) {
            var colIndex = col
            while (colIndex > 0) {
                sum += tree[rowIndex][colIndex]
                colIndex -= colIndex and (-colIndex)
            }
            rowIndex -= rowIndex and (-rowIndex)
        }
        return sum
    }
    fun rect(row1: Int, col1: Int, row2: Int, col2: Int): Long =   // inclusive corners, 1-based
        prefix(row2, col2) - prefix(row1 - 1, col2) -
            prefix(row2, col1 - 1) + prefix(row1 - 1, col1 - 1)
}
```

### 🎋 BIT vs Segment Tree — the decision table

| Question | Fenwick / BIT | Segment Tree |
|---|---|---|
| Prefix sum + point update | ✅ ideal, tiny | ✅ works, overkill |
| Range **min / max** | ❌ (not invertible) | ✅ |
| Range **assign** / range add | ❌ (needs lazy) | ✅ with lazy propagation |
| Arbitrary associative merge (grouping does not change the result) | ❌ | ✅ |
| Memory | `n` longs | `4n` longs |
| Constant factor / code length | smaller, faster, ~10 lines | larger, ~40 lines |
| 2-D | `O(log² n)`, easy | possible, heavier |
| **Pick it when** | invertible aggregate, prefix sums, counting | min/max, range updates, non-invertible merges |

Two words in that table do the real work. A merge is **associative** when grouping does
not matter — `(a ⊕ b) ⊕ c` equals `a ⊕ (b ⊕ c)` — which is what lets a segment tree
pre-combine children in any order. It is **invertible** when a second operation can undo
it, the way subtraction undoes addition; that is what lets a BIT answer `[left, right]` as
`prefix(right) − prefix(left−1)`. Min and max are associative but *not* invertible, which is the
one-line reason a BIT cannot do them.

> 💡 **One-sentence rule:** *If subtraction can undo the aggregate (sums, counts), a BIT is the leaner choice; if it can't (min, max, gcd, assignment), you need a segment tree.*

> 🏭 **Where this is actually used.** Fenwick trees maintain mutable cumulative counts and
range statistics with small memory overhead, especially in analytics rollups and
order-statistic counting.

> 📖 **Go deeper:** [Fenwick tree (CP-Algorithms)](https://cp-algorithms.com/data_structures/fenwick.html) · [Fenwick template with bounds checks](26-templates.md#fenwick-tree-binary-indexed-tree) · [why `i and (-i)` isolates the lowest set bit](18-bit-manipulation.md)

---
## ⚡ Sparse Table and Binary Lifting

**In one line.** Precompute answers for every power-of-two-length block so an **idempotent** range query (min, max, gcd) is answered in `O(1)` after an `O(n log n)` build — at the cost of no updates.

> 🌍 **Real-world analogy.** A surveyor prepares cards recording the lowest elevation over
every 1-, 2-, 4-, and 8-metre stretch of a fixed trail. To find the lowest point in any
interval, place the two longest cards that cover its ends; their overlap is harmless
because seeing the same low point twice does not change the minimum.

**🧠 Why it works.** `table[level][index]` stores the aggregate of the block starting at `index` of length `2^level`. Build by **doubling**: a length-`2^level` block is two length-`2^(level−1)` blocks, so `table[level][index] = merge(table[level-1][index], table[level-1][index + 2^(level-1)])`. To answer `[left, right]`, pick the largest `level` with `2^level ≤ (right − left + 1)` and merge **two blocks that may overlap** — one anchored at `left`, one ending at `right`:

```text
answer = merge( table[level][left], table[level][right − 2^level + 1] )
```

> 🧠 **Overlap is only safe for *idempotent* merges** — operations where `f(x, x) = x`, so double-counting the overlap doesn't change the result. **Min, max, gcd, AND, OR are idempotent; sum is not.** That's why sparse tables do range-min in `O(1)` but *cannot* do range-sum (use a prefix array for sum). And because the table is fully precomputed against fixed data, **there is no efficient update — a single change would invalidate `O(n log n)` entries.**

**The diagram.** Covering `[1, 6]` (length 6) with two overlapping length-4 blocks. Indices
here are 1-based for readability; the Kotlin template below is 0-based.

```mermaid
graph LR
    subgraph "Range 1..6, pick level=2 so block length 4"
        B1["table(2, 1) covers 1..4"]
        B2["table(2, 3) covers 3..6"]
    end
    B1 -. "overlap 3..4 is harmless for min/max" .- B2
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `table[2][1] covers [1..4]` | block of length `2²=4` starting at index 1 |
| `table[2][3] covers [3..6]` | block of length 4 ending at index 6 |
| Overlap `[3..4]` | counted twice — fine for min/max/gcd, wrong for sum |
| Two blocks | any range needs exactly **two** precomputed blocks → `O(1)` |

**Kotlin template — range minimum.**

```kotlin
class SparseTableMin(data: IntArray) {
    private val size = data.size
    private val logTable = IntArray(size + 1)            // logTable[length] = floor(log2 length)
    private val table: Array<IntArray>

    init {
        for (length in 2..size) logTable[length] = logTable[length / 2] + 1
        val levelCount = logTable[size] + 1
        table = Array(levelCount) { IntArray(size) }
        for (index in 0 until size) table[0][index] = data[index] // length-1 blocks = the elements
        for (level in 1 until levelCount) {               // build longer blocks by doubling
            val blockLength = 1 shl level
            var index = 0
            while (index + blockLength <= size) {
                table[level][index] = minOf(
                    table[level - 1][index],
                    table[level - 1][index + (1 shl (level - 1))]
                )
                index++
            }
        }
    }

    fun queryMin(left: Int, right: Int): Int {           // inclusive [left, right], O(1)
        val level = logTable[right - left + 1]            // largest power-of-two block that fits
        return minOf(table[level][left], table[level][right - (1 shl level) + 1])
    }
}
```

**Dry run** on `data = [5, 2, 7, 3, 6]`:

| `level` | block length | filled `table[level][index]` values |
|---|---|---|
| 0 | 1 | `[5, 2, 7, 3, 6]` |
| 1 | 2 | `[2, 2, 3, 3]` |
| 2 | 4 | `[2, 2]` |

For `queryMin(0, 4)`, the length is 5, so `level = logTable[5] = 2`. The code
reads `table[2][0]` for `[0..3]` and `table[2][1]` for `[1..4]`; both are `2`.
Their overlap is harmless for `min`, so `queryMin(0, 4) == 2`. ✓

**⏱️ Complexity.**

| Operation | Time | Space |
|---|---|---|
| Build | `O(n log n)` | `O(n log n)` |
| Query (idempotent) | `O(1)` | — |
| Update | ❌ not supported | — |

**🎯 How to recognise it.** Use a sparse table when the data is **static** and you have **many range-min / range-max / range-gcd queries**: *"immutable array", "answer Q queries of range minimum", "no updates".* If there are updates, use a segment tree; if it's range-*sum* on static data, a prefix-sum array is simpler.

**🐛 Bugs & edge cases.**

- **Using it with updates** — the whole premise is a static array; a single update breaks it.
- **Using it for sum** — sum isn't idempotent; overlapping blocks double-count. Prefix sums instead.
- **`logTable` off-by-one** — `logTable[right - left + 1]`, using the *length*, not the endpoints.
- **`levelCount` too small** — size the first dimension `⌊log₂ n⌋ + 1`.

**🎤 How interviewers probe it.** Honestly, raw sparse tables are **rare in FAANG coding rounds** — the far more common interview appearance of "binary lifting / doubling" is **lowest common ancestor (LCA)** and kth-ancestor on trees, which is the same idea applied to ancestor pointers instead of array ranges.

**Is this worth learning for my target company?** **Low priority as a raw structure; the binary-lifting *idea* is worth it.** Sparse tables themselves are mostly a **competitive-programming** tool. But **binary lifting for LCA (LC 1483 Kth Ancestor, LC 236-style ancestor queries)** does appear at **Google** and in hard tree problems, so learn the doubling technique via LCA below rather than memorising the range-min table in isolation.

### ⚡ Binary lifting — LCA and kth ancestor in O(log n)

**The idea.** Precompute `ancestor[level][node]` = the `2^level`-th ancestor of `node`. Then any ancestor jump of length `steps` is done by **binary decomposition of `steps`**: jump by the powers of two set in `steps`. This turns "walk up `steps` steps" from `O(steps)` into `O(log steps)`.

> 🌍 **Real-world analogy.** A family-history chart gives every person shortcuts to their
parent, grandparent, fourth-generation ancestor, eighth-generation ancestor, and so on.
To move back 13 generations, follow the 8-, 4-, and 1-generation shortcuts instead of
climbing thirteen names one by one.

```text
ancestor[0][node] = parent[node]
ancestor[level][node] = ancestor[level-1][ ancestor[level-1][node] ]  // 2^level up = two 2^(level-1) jumps
```

**Kth Ancestor of a Tree Node (LC 1483).**

```kotlin
class TreeAncestor(nodeCount: Int, parent: IntArray) {
    private val maxLevel = 32 - Integer.numberOfLeadingZeros(maxOf(1, nodeCount))
    private val ancestor = Array(maxLevel) { IntArray(nodeCount) { -1 } }

    init {
        for (node in 0 until nodeCount) ancestor[0][node] = parent[node] // 2^0 = direct parent
        for (level in 1 until maxLevel)
            for (node in 0 until nodeCount)
                ancestor[level][node] = if (ancestor[level - 1][node] == -1) -1 // fell off the root
                           else ancestor[level - 1][ancestor[level - 1][node]] // two 2^(level-1) jumps
    }

    fun getKthAncestor(node: Int, steps: Int): Int {
        var current = node; var remaining = steps
        var bitIndex = 0
        while (current != -1 && remaining > 0) {          // consume set bits of steps
            if (remaining and 1 == 1) {
                if (bitIndex >= maxLevel) return -1
                current = ancestor[bitIndex][current]
            }
            remaining = remaining shr 1; bitIndex++
        }
        return current
    }
}
```

**Dry run** on `parent = [-1, 0, 0, 1, 1, 3]`:

| `level` | jump | `ancestor[level][node]` for `node = 0..5` |
|---|---|---|
| 0 | `2^0 = 1` parent | `[-1, 0, 0, 1, 1, 3]` |
| 1 | `2^1 = 2` parents | `[-1, -1, -1, 0, 0, 1]` |
| 2 | `2^2 = 4` parents | `[-1, -1, -1, -1, -1, -1]` |

For `getKthAncestor(node=5, steps=3)`, `remaining=3` has bits 0 and 1 set.
At `bitIndex=0`, `current = ancestor[0][5] = 3`; after shifting, `remaining=1`. At `bitIndex=1`,
`current = ancestor[1][3] = 0`; after shifting, `remaining=0`. The method returns `0`. ✓

**LCA via binary lifting (cross-link [11 · Trees and BST](11-trees-and-bst.md#lowest-common-ancestor)).** Two steps:

1. **Lift the deeper node** up to the shallower node's depth using the `ancestor` table (consume the set bits of the depth difference).
2. If they've met, that's the LCA. Otherwise **lift both together** by decreasing powers of two: for `level` from high to low, if `ancestor[level][nodeA] != ancestor[level][nodeB]`, jump both up `2^level`. After the loop, both sit just below the LCA, so `ancestor[0][nodeA]` is the answer.

```kotlin
fun lca(
    first: Int,
    second: Int,
    depth: IntArray,
    ancestor: Array<IntArray>,
    maxLevel: Int
): Int {
    var nodeA = first; var nodeB = second
    if (depth[nodeA] < depth[nodeB]) { val temp = nodeA; nodeA = nodeB; nodeB = temp } // nodeA deeper
    val diff = depth[nodeA] - depth[nodeB]
    for (level in 0 until maxLevel)
        if (diff shr level and 1 == 1) nodeA = ancestor[level][nodeA]  // equalise depth
    if (nodeA == nodeB) return nodeA
    for (level in maxLevel - 1 downTo 0)               // lift both to just below the LCA
        if (ancestor[level][nodeA] != ancestor[level][nodeB]) {
            nodeA = ancestor[level][nodeA]
            nodeB = ancestor[level][nodeB]
        }
    return ancestor[0][nodeA]
}
```

**⏱️ Complexity.** Build `O(n log n)`, each LCA / kth-ancestor query `O(log n)`, space `O(n log n)`. Compare with the [Euler-tour + sparse-table LCA](11-trees-and-bst.md#lowest-common-ancestor) (`O(1)` query, heavier build) and the [Tarjan offline LCA](14-graphs-advanced.md) approaches.

> 💡 **Binary lifting generalises** beyond ancestors: any time you repeatedly apply a *deterministic* function (functional graph, "successor after `steps` steps"), precompute `ancestor[level]` and jump in `O(log steps)`. That's the transferable insight — LCA is just the famous instance.

> 🏭 **Where this is actually used.** Sparse-table preprocessing serves static range-minimum
workloads; binary lifting accelerates repeated ancestor queries over immutable trees such
as hierarchy and version-tree indexes.

> 📖 **Go deeper:** [Sparse table (CP-Algorithms)](https://cp-algorithms.com/data_structures/sparse-table.html) · [lowest common ancestor](11-trees-and-bst.md#lowest-common-ancestor)

---
## 🗄 LRU and LFU Caches

A cache is only useful if it knows what to throw away. These two answer that question
differently: the **least recently used (LRU)** policy evicts whatever you touched longest
ago, and the **least frequently used (LFU)** policy evicts whatever you touched *fewest
times*. Both are **design** problems more than data-structure trivia: the whole game is
composing a hash map with a linked structure so that *every* operation is `O(1)`. They are
asked constantly, so get them cold.

### 🗄 LRU Cache (LC 146)

**In one line.** A fixed-capacity cache that evicts the **least-recently-used** entry, with `get` and `put` both `O(1)`.

> 🌍 **Real-world analogy.** A desk with room for `k` papers. Every time you read or place a paper, you move it to the top of the pile. When you need room, you toss the paper at the **bottom** — the one you haven't touched longest.

**🧠 Why it works.** You need two things in `O(1)`: **look up a key** (→ hash map) and **reorder by recency** (→ **doubly-linked list (DLL)**, a list where each node stores both its `prev` and its `next`). Combine them: the hash map maps `key → node`, and the node lives in a DLL ordered most-recently-used (**MRU**) at the front to least-recently-used at the back. **Every access unlinks a node and re-inserts it at the front in `O(1)` (a DLL node knows its neighbours); eviction removes the tail in `O(1)`.** *Sentinels* — permanent dummy `head` and `tail` nodes that never hold real data — kill all the null-checking, because a real node always has a neighbour on both sides.

```mermaid
graph LR
    MAP["HashMap key to node"] -.-> N2
    HEAD["head #40;dummy#41;"] --> N1["MRU"] --> N2["..."] --> N3["LRU"] --> TAIL["tail #40;dummy#41;"]
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `HashMap key to node` | `O(1)` lookup straight to the node — no list scan |
| `head → MRU` | Front = most recently used; new/accessed nodes go here |
| `LRU → tail` | Back = eviction end; `tail.prev` is the victim |
| dummy `head`/`tail` | Sentinels so insert/remove never hit null |

```kotlin
class LRUCache(private val capacity: Int) {
    private class Node(val key: Int, var value: Int) {
        var prev: Node? = null; var next: Node? = null
    }
    private val map = HashMap<Int, Node>()
    private val head = Node(0, 0)                        // dummy MRU sentinel
    private val tail = Node(0, 0)                        // dummy LRU sentinel
    init { head.next = tail; tail.prev = head }

    private fun remove(node: Node) {
        node.prev!!.next = node.next
        node.next!!.prev = node.prev
    }
    private fun addFront(node: Node) {                   // insert right after head
        node.next = head.next; node.prev = head
        head.next!!.prev = node; head.next = node
    }

    fun get(key: Int): Int {
        val node = map[key] ?: return -1
        remove(node); addFront(node)                     // touch -> move to MRU
        return node.value
    }

    fun put(key: Int, value: Int) {
        map[key]?.let { existing -> remove(existing) }   // overwrite: drop old position
        val node = Node(key, value)
        map[key] = node; addFront(node)
        if (map.size > capacity) {                       // over capacity -> evict LRU
            val leastRecent = tail.prev!!
            remove(leastRecent); map.remove(leastRecent.key) // remove from BOTH structures
        }
    }
}
```

> ⚠️ **The bug that fails this problem:** removing from the list but forgetting `map.remove(leastRecent.key)` (or vice-versa). The map and list must always agree. Also: **store the key inside the node**, otherwise you can't find the map entry to delete on eviction.

**Dry run** on `LRUCache(2)` with the operation sequence `put(1,1)`, `put(2,2)`, `get(1)`,
`put(3,3)`, `get(2)`, `put(4,4)`, `get(1)`. The list is written front-to-back, so the
leftmost key is the MRU and the rightmost is the eviction candidate `tail.prev`:

| operation | `map` keys | list (`head` → … → `tail`) | evicted | returns |
|---|---|---|---|---|
| `put(1,1)` | `{1}` | `1` | — | — |
| `put(2,2)` | `{1,2}` | `2 → 1` | — | — |
| `get(1)` | `{1,2}` | `1 → 2` | — | `1` ✓ |
| `put(3,3)` | `{1,3}` | `3 → 1` | key `2` | — |
| `get(2)` | `{1,3}` | `3 → 1` | — | `-1` ✓ |
| `put(4,4)` | `{3,4}` | `4 → 3` | key `1` | — |
| `get(1)` | `{3,4}` | `4 → 3` | — | `-1` ✓ |

The whole policy is visible in rows 3 and 4. `get(1)` does not just read a value — its
`remove(node); addFront(node)` pair moves key `1` from the back to the front, so when `put(3,3)`
overflows capacity one line later, `tail.prev` is key `2` rather than key `1`. **Delete
the reordering from `get` and this trace evicts the wrong key**, which is exactly how the
subtly-broken version of this problem fails.

Two details the table does not show. Eviction always removes from *both* structures on the
same line (`remove(leastRecent)` then `map.remove(leastRecent.key)`), which is why the `map` column and the
list column never disagree. And `put` on a key already in the map calls `remove(existing)` first,
so an overwrite re-enters at the front instead of leaving a stale node behind.

**The `LinkedHashMap` shortcut.** In an interview say you *can* build it by hand (above), then mention the one-liner the Java Virtual Machine (JVM) standard library already gives you:

```kotlin
// A separate class from the hand-rolled LRUCache above — same behaviour, JVM does the work.
class LruByLinkedHashMap(capacity: Int) : LinkedHashMap<Int, Int>(capacity, 0.75f, true) {
    private val maxSize = capacity
    override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>) = size > maxSize
}
// put(key, value) is inherited as-is, and accessOrder = true makes get() reorder for you.
// Careful: the inherited get returns Int? (null when absent), so LeetCode's "-1 on a miss"
// contract still needs one wrapper at the call site:  cache[key] ?: -1
```

> 💡 `LinkedHashMap(cap, loadFactor, accessOrder = true)` maintains access order internally; overriding `removeEldestEntry` gives eviction for free. Great to *mention*, but most interviewers still want the hand-rolled DLL to prove you understand it.

**⏱️ Complexity.** `get` and `put` are `O(1)`; space `O(capacity)`.

**Is this worth learning for my target company?** **Yes — one of the single most-asked design problems, everywhere.** LRU appears at **Amazon, Meta, Microsoft, Google, Apple, Uber** — it's practically a rite of passage. Learn the hand-rolled version cold; it's non-negotiable.

### 🗄 LFU Cache (LC 460) — the genuinely hard one

**In one line.** Evict the **least-frequently-used** entry; break ties by **least-recently-used** among the minimum frequency — all in `O(1)`.

> 🌍 **Real-world analogy.** A small workshop shelf holds only a few tools. When it is full,
the craftsperson removes the tool used least often; if several have the same count, the one
left untouched longest goes first. Each use moves a tool to a higher frequency-labelled
tray while preserving age order within that tray.

**🧠 Why it works — the frequency-bucket design.** The insight that makes it `O(1)`: **group keys by their exact use-count into buckets, where each bucket is itself an LRU list.** Maintain:

- `values: key → value`
- `freq: key → its current use count`
- `buckets: freq → LinkedHashSet<key>` (insertion-ordered ⇒ front is LRU within that frequency)
- `minFreq: the smallest non-empty frequency`

On **access**, a key moves from bucket `f` to bucket `f + 1` in `O(1)`; if bucket `minFreq` becomes empty and it was the one we left, `minFreq++`. On **eviction**, drop the **oldest** key in bucket `minFreq` (front of that `LinkedHashSet`). A `LinkedHashSet` gives `O(1)` add/remove **and** preserves insertion order for the LRU tie-break — that's why it's the perfect bucket.

```mermaid
graph TD
    MIN["minFreq = 1"]
    F1["freq 1 bucket: A, B  (A is LRU)"]
    F2["freq 2 bucket: C"]
    F3["freq 3 bucket: D, E"]
    MIN -.-> F1
    F1 -->|"access B: move up"| F2
    F2 -->|"access C: move up"| F3
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `minFreq = 1` | Eviction always targets this bucket |
| `freq 1 bucket: [A, B]` | Both used once; `A` inserted first ⇒ `A` is the LRU victim |
| `access B: move up` | `B` jumps to the freq-2 bucket; freq-1 still has `A` |
| Empty bucket | If freq-1 empties *and* we just left it, `minFreq` advances |

```kotlin
class LFUCache(private val capacity: Int) {
    private val values = HashMap<Int, Int>()                 // key -> value
    private val freq = HashMap<Int, Int>()                   // key -> use count
    private val buckets = HashMap<Int, LinkedHashSet<Int>>() // count -> keys (insertion = LRU)
    private var minFreq = 0

    fun get(key: Int): Int {
        if (key !in values) return -1
        touch(key)                                            // bump frequency
        return values[key]!!
    }

    fun put(key: Int, value: Int) {
        if (capacity == 0) return
        if (key in values) { values[key] = value; touch(key); return }
        if (values.size >= capacity) evict()                  // make room first
        values[key] = value; freq[key] = 1
        buckets.getOrPut(1) { LinkedHashSet() }.add(key)
        minFreq = 1                                            // a brand-new key has freq 1
    }

    private fun touch(key: Int) {
        val frequency = freq[key]!!
        freq[key] = frequency + 1
        buckets[frequency]!!.remove(key)                       // leave old bucket
        if (buckets[frequency]!!.isEmpty() && frequency == minFreq) minFreq++ // emptied -> advance
        buckets.getOrPut(frequency + 1) { LinkedHashSet() }.add(key) // enter next bucket (MRU)
    }

    private fun evict() {
        val leastRecentKey = buckets[minFreq]!!.iterator().next() // oldest key at min frequency
        buckets[minFreq]!!.remove(leastRecentKey)
        values.remove(leastRecentKey); freq.remove(leastRecentKey)
    }
}
```

> ⚠️ **The three traps:** (1) Set `minFreq = 1` only when inserting a brand-new key; updating an existing key must go through `touch()`; (2) advancing `minFreq` **only** when the bucket you left was `minFreq` and is now empty; (3) using a `LinkedHashSet` (ordered) not a `HashSet` — you need the LRU tie-break. Miss any one and it's subtly wrong.

**Dry run** on `LFUCache(2)` with `put(1,1)`, `put(2,2)`, `get(1)`, `put(3,3)`, `get(2)`,
`get(3)`. Keys inside a bucket are listed oldest-first, which is the eviction order:

| operation | `freq` | `buckets` (count → keys) | `minFreq` | returns |
|---|---|---|---|---|
| `put(1,1)` | `{1:1}` | `{1:[1]}` | 1 | — |
| `put(2,2)` | `{1:1, 2:1}` | `{1:[1,2]}` | 1 | — |
| `get(1)` | `{1:2, 2:1}` | `{1:[2], 2:[1]}` | 1 | `1` ✓ |
| `put(3,3)` | `{1:2, 3:1}` | `{1:[3], 2:[1]}` | 1 | evicts key `2` |
| `get(2)` | unchanged | unchanged | 1 | `-1` ✓ |
| `get(3)` | `{1:2, 3:2}` | `{1:[], 2:[1,3]}` | 2 | `3` ✓ |

Row 4 is where LFU and LRU disagree. By recency, key `1` was touched *earlier* than key
`2`, so an LRU cache would have evicted key `1`. LFU looks at counts instead: key `1` sits
at count 2 and key `2` at count 1, so `evict()` reads `buckets[minFreq]` — bucket 1, which
holds only key `2` — and drops it.

Row 6 is the `minFreq` advance in action. `touch(3)` removes key `3` from bucket 1, that
bucket is now empty, and `frequency == minFreq`, so `minFreq++` makes it 2. Had bucket 1 still
held another key, `minFreq` would have stayed at 1 — which is why the emptiness test is
part of the condition and not an unconditional increment.

**⏱️ Complexity.** `get` and `put` are `O(1)`; space `O(capacity)`.

**Is this worth learning for my target company?** **Learn it if you're targeting Amazon, Meta, or any senior/L5+ loop.** LFU is a step up from LRU in difficulty and shows up as the "hard cache" follow-up. It's less universal than LRU, but because it's a favourite *senior* design question at **Amazon and Meta**, do LRU first, then LFU if you have room. Skip only if you're time-boxed and targeting new-grad loops.

> 🏭 **Where this is actually used.** LRU-family eviction policies appear in CPU, browser,
and operating-system page caches and in systems such as Redis and Memcached — though
hardware and large-scale caches usually approximate recency (pseudo-LRU, random, or
sampled eviction) rather than maintain an exact order. LFU-style
policies suit caches where sustained popularity matters more than the latest access.

> 📖 **Go deeper:** [LRU / LFU design templates](26-templates.md#17-design-templates) · [Java SE API — `LinkedHashMap`, `LinkedHashSet`](https://docs.oracle.com/en/java/javase/21/docs/api/index.html) · [LRU Cache](https://leetcode.com/problems/lru-cache/)

---
## 🧭 Ordered Structures on the JVM

**In one line.** `TreeMap` / `TreeSet` are red-black-tree-backed sorted maps/sets that give you `O(log n)` **"nearest key" navigation** — the interview substitute for a hand-rolled balanced BST.

> 🌍 **Real-world analogy.** A well-organised bookshelf sorted by height. You never scan the whole shelf: you can instantly point at "the tallest book no taller than 30cm" (floor) or "the shortest book taller than 30cm" (ceiling). `TreeMap` gives you those pointers in `O(log n)`.

**🧠 Why it works.** A `TreeMap` keeps keys in a **balanced binary search tree** (red-black), so it maintains sorted order under insertion/deletion and supports **predecessor/successor navigation** in `O(log n)`. That navigation — *floor, ceiling, higher, lower* — is the whole reason you reach for it instead of a `HashMap`: a hash map answers "is `x` present?" but **not** "what's the nearest key to `x`?" The tree answers both.

> 💡 **Kotlin has no stdlib sorted map.** `kotlin.collections` gives you `HashMap`, `LinkedHashMap`, `HashSet`, `LinkedHashSet` — but **no ordered map/set**. You use `java.util.TreeMap` / `java.util.TreeSet` directly. This is expected and idiomatic in Kotlin interview code:

```kotlin
import java.util.TreeMap

fun treeMapExample() {
    val orderedMap = TreeMap<Int, Int>()          // sorted by key
    orderedMap[5] = 1; orderedMap[2] = 1; orderedMap[8] = 1
    orderedMap.floorKey(6)    // 5  -> greatest key <= 6
    orderedMap.ceilingKey(6)  // 8  -> smallest key >= 6
    orderedMap.firstKey()     // 2
}
```

**"What you want" → "which method" — the navigation table:**

| What you want | `TreeMap` method | `TreeSet` method | Returns |
|---|---|---|---|
| Greatest key **≤ x** | `floorKey(x)` / `floorEntry(x)` | `floor(x)` | key or `null` |
| Smallest key **≥ x** | `ceilingKey(x)` / `ceilingEntry(x)` | `ceiling(x)` | key or `null` |
| Greatest key **< x** (strict) | `lowerKey(x)` | `lower(x)` | key or `null` |
| Smallest key **> x** (strict) | `higherKey(x)` | `higher(x)` | key or `null` |
| Minimum / maximum | `firstKey()` / `lastKey()` | `first()` / `last()` | key |
| Everything in `[a, b)` | `subMap(a, b)` | `subSet(a, b)` | a live view |
| Everything `< b` | `headMap(b)` | `headSet(b)` | a live view |
| Everything `≥ a` | `tailMap(a)` | `tailSet(a)` | a live view |
| Pop min / max | `pollFirstEntry()` / `pollLastEntry()` | `pollFirst()` / `pollLast()` | removes + returns |

> ⚠️ **`floor`/`ceiling`/`higher`/`lower` return `null` when nothing qualifies** — always null-check before unboxing, or you'll NPE at the boundary. And `subMap`'s bounds are **inclusive-lower, exclusive-upper** by default; use the 4-arg overload `subMap(a, true, b, true)` when you need both ends inclusive.

**⏱️ Complexity.**

| Operation | Time |
|---|---|
| `put` / `get` / `remove` / `contains` | `O(log n)` |
| `floor` / `ceiling` / `higher` / `lower` / `first` / `last` | `O(log n)` |
| `subMap` / `headMap` / `tailMap` | `O(log n)` to create the view; iteration is `O(range)` |
| In-order traversal | `O(n)` |

**🎯 How to recognise it.** Reach for `TreeMap`/`TreeSet` when the problem needs **"the nearest value to x", "the next event after time t", "keep intervals sorted and find neighbours", "the closest number within k"**, or a **running sorted multiset**. Signal phrases: *"just larger/smaller than", "next available", "floor/ceiling", "closest", "range of keys".* If you only need presence or counts, a `HashMap` is enough — the tree earns its `log n` only when you exploit *order*.

**🐛 Bugs & edge cases.**

- **NPE on boundary** — `floorKey`/`ceilingKey` return `null` at the ends; guard them.
- **Multiset semantics** — `TreeSet` holds *distinct* keys; for duplicates use `TreeMap<value, count>` and decrement counts to zero before removing.
- **Mutating keys** — never mutate an object after using it as a key; it breaks the ordering invariant.
- **`subMap` inclusivity** — default upper bound is exclusive; be deliberate.
- **Comparator vs natural order** — a custom `Comparator` must be *consistent with equals* or you'll get surprising duplicates/removals.

**🎤 How interviewers probe it.**

- *"Book a meeting only if it doesn't overlap."* (**Google, My Calendar I, LC 729**) — `floorKey`/`ceilingKey` on interval starts to find the neighbours that could clash.
- *"Assign the seat maximising distance to the nearest person."* (Exam Room, LC 855) — a `TreeSet` of occupied seats; scan gaps between consecutive elements.
- *"Any two elements within value `t` and index `k`?"* (Contains Duplicate III,
  LC 220) — use a `TreeSet<Long>` window and widen before computing
  `ceiling(x − t) ≤ x + t`.
- *"Why not a hash map?"* — because you need *order/nearest*, which hashing destroys.

**Is this worth learning for my target company?** **Yes — high ROI, broadly useful.** `TreeMap`/`TreeSet` are the pragmatic stand-in for a balanced BST and show up across **Google, Amazon, Meta, Microsoft** (calendar/interval/stream problems). You don't implement the tree — you just need fluent command of the navigation methods above. Learn the method table cold; it converts several "hard" problems into ten-line solutions.

### 🧭 Ordered-structure problems

**My Calendar I / II / III (LC 729 / 731 / 732).** I: book if no overlap — `TreeMap<start, end>`, check `floorKey`/`ceilingKey` neighbours. II: allow double-booking, reject triple — a **sweep-line** of `+1`/`−1` deltas in a `TreeMap`, reject if any running sum hits 3. III: report the max overlap ever — same delta map, track the running max.

**Exam Room (LC 855).** A `TreeSet<Int>` of occupied seats; `seat()` scans consecutive occupied pairs for the widest gap (and handles the two ends); `leave(p)` removes in `O(log n)`.

**Data Stream as Disjoint Intervals (LC 352).** A `TreeMap<start, end>` of merged intervals; each `addNum(x)` uses `floorKey`/`ceilingKey` to find and merge adjacent/overlapping intervals in `O(log n)`.

**Contains Duplicate III (LC 220).** Maintain a `TreeSet<Long>` window of the last
`k` indices' values. For each new `Int` value `x`, widen first:

```kotlin
fun containsNearbyAlmostDuplicate(
    nums: IntArray,
    indexDiff: Int,
    valueDiff: Int
): Boolean {
    if (indexDiff <= 0 || valueDiff < 0) return false
    val window = java.util.TreeSet<Long>()
    val maxDifference = valueDiff.toLong()

    for (index in nums.indices) {
        val value = nums[index].toLong()
        val candidate = window.ceiling(value - maxDifference)
        if (candidate != null && candidate <= value + maxDifference) return true

        window.add(value)
        if (index >= indexDiff) window.remove(nums[index - indexDiff].toLong())
    }
    return false
}
```

This avoids `Int` overflow near either endpoint. The ordered-window solution is
`O(n log k)`; a bucket approach gives expected `O(n)` and is a useful follow-up.

> 🏭 **Where this is actually used.** Ordered maps and sets back standard-library sorted
collections and interval indexes that need predecessor, successor, floor, and ceiling
queries while data changes.

> 📖 **Go deeper:** [Java SE API — `TreeMap` / `TreeSet` navigation methods](https://docs.oracle.com/en/java/javase/21/docs/api/index.html) · [Kotlin collections overview](https://kotlinlang.org/docs/collections-overview.html) · [Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/)

---
## 🪜 Skip List and Balanced BSTs

Both are answers to the same question — *"how do you keep a set sorted with `O(log n)` search/insert/delete?"* — and both are usually **conceptual** in interviews: you're asked to *explain* them, not implement them (except LC 1206).

### 🪜 Skip list

**In one line.** A stack of linked lists where higher levels skip over more nodes, giving **probabilistic** `O(log n)` search without any tree rotations.

> 🌍 **Real-world analogy.** A railway has a local line stopping at every station, an express
line stopping at roughly every second station, and a super-express stopping at still fewer.
Start on the fastest line, travel until the next stop would overshoot, then drop to a
slower line to close the remaining distance.

**🧠 Why it works.** The base level is an ordinary sorted linked list. Each node is promoted to the next level up with probability ½, so level `k` has ≈ `n / 2^k` nodes — an *express lane* that skips ~`2^k` nodes per hop. Search starts top-left, moves right until the next node would overshoot, then drops a level. Because each level halves the remaining distance, expected search is `O(log n)`. **The balance is probabilistic, not guaranteed** — but the constants are good and there are no rotations, which is why concurrent structures (Java's `ConcurrentSkipListMap`) favour it.

```mermaid
graph LR
    subgraph "Level 2 express"
        H2["head"] --> A2["1"] --> C2["9"]
    end
    subgraph "Level 1 local"
        H1["head"] --> A1["1"] --> B1["5"] --> C1["9"] --> D1["12"]
    end
```

**What to say in an interview.** *"A skip list gives expected `O(log n)` search/insert/delete with a simpler implementation than a balanced tree — no rotations, just randomised level promotion. Its guarantees are probabilistic rather than worst-case, and it's cache-unfriendlier than an array, but it parallelises well, which is why the JVM ships `ConcurrentSkipListMap`."* That sentence is the whole expected answer. **Design Skiplist (LC 1206)** is the one time you implement it — `search`/`add`/`erase` with randomised levels.

The other family uses deterministic balancing; the best-known examples are
**Adelson-Velsky and Landis (AVL)** and red-black trees.

### 🪜 Balanced BSTs — AVL and red-black

**In one line.** Binary search trees that **rebalance via rotations** on insert/delete to keep height `O(log n)`, guaranteeing worst-case `O(log n)` operations. **AVL** is named for its inventors Adelson-Velsky and Landis; red-black trees colour each node red or black and keep the colours legal instead of tracking heights.

> 🌍 **Real-world analogy.** An alphabetised filing cabinet becomes slow if every new folder
is stuffed into a long chain on one side. A balanced tree periodically pivots whole folder
groups around a new centre, preserving their order while keeping every drawer only a few
steps from the front.

| | AVL tree | Red-black tree |
|---|---|---|
| Balance rule | strict: subtree heights differ by ≤ 1 | looser: no red-red, equal black-heights |
| Height bound | ~`1.44 log n` (shorter) | ~`2 log n` (taller) |
| Rotations | more on insert/delete | fewer — cheaper writes |
| Best for | read-heavy (faster lookups) | write-heavy (Java `TreeMap`, Linux scheduler) |
| Guarantee | worst-case `O(log n)` | worst-case `O(log n)` |

**What to say in an interview.** *"I wouldn't hand-roll a red-black tree on a whiteboard — it's error-prone and rarely the point. I'd use `TreeMap`/`TreeSet`, which are red-black trees, and explain that they guarantee worst-case `O(log n)` by rebalancing with rotations. If pressed on AVL vs red-black: AVL is more rigidly balanced so lookups are a touch faster, red-black rebalances less so writes are cheaper — which is why standard libraries pick red-black."*

**Is this worth learning for my target company?** **Conceptual only — do not memorise rotation code.** No sane FAANG interviewer asks you to implement a red-black tree from scratch; they ask you to *know what it guarantees and when to use it* (that's the `TreeMap` section above). Skip list is even rarer — worth a one-paragraph mental model for the "have you heard of…" moment and LC 1206. **Spend your implementation time on Trie/DSU/heap, not on tree rotations.**

> 🏭 **Where this is actually used.** Java's `ConcurrentSkipListMap` provides a concurrent
ordered map, while `TreeMap` uses a red-black tree for worst-case logarithmic operations.
Balanced trees also appear in schedulers and ordered indexes.

> 📖 **Go deeper:** [VisuAlgo · BST / AVL rotations](https://visualgo.net/en/bst) · [balanced-BST chapter](11-trees-and-bst.md) · [Design Skiplist](https://leetcode.com/problems/design-skiplist/)

---

## 🎲 Probabilistic Structures

**These are almost always *system-design-round* tools, not coding-round tools.** You will rarely implement one in a 45-minute coding interview; you use them when a design question hits a **space-vs-exactness** wall (dedup at scale, cardinality of a firehose, membership on a **content delivery network (CDN)** edge server). Their accuracy and memory are **configured**, not fixed constants: more bits, counters, or registers buy lower error.

### 🎲 Bloom filter

**What it is.** A bit array plus `k` hash functions. To add an element, set the `k` bits it hashes to. To test membership, check whether **all** `k` bits are set.

> 🌍 **Real-world analogy.** A club checks several shared stamp boards before admitting a
guest. If even one required mark is blank, the guest definitely never checked in; if all
are marked, those marks may belong to other guests, so the answer is only "possibly."

**The trade — and the crucial asymmetry.** It trades **exactness for space**. With ordinary insert-only use, it can say "**definitely not present**" or "**possibly present**". A **false positive** is the filter claiming "possibly present" for an element that was never added; a **false negative** would be claiming "definitely not present" for one that *was*. Bloom filters produce the first and never the second. If any of the `k` bits is `0`, the element was never added. If all are `1`, it might have been added, or other elements collectively set those bits. No deletions (setting a bit to 0 could erase other elements) — unless you use a *counting* Bloom filter.

> 💡 **Where it shows up:** "have we seen this URL before?" on a crawler, "is this username taken?" pre-check before a database hit, CDN cache filters, Bitcoin simplified payment verification (SPV) clients. The pitch: *"when most queries are absent, a properly sized Bloom filter lets us skip many expensive lookups, at the cost of a configured false-positive rate and configured bits per expected element."*

### 🎲 Count-Min sketch

**What it is.** A 2-D array of counters with `d` rows, each with its own hash function. To add, increment one counter per row; to estimate a count, take the **minimum** across the rows (min reduces the effect of collisions).

> 🌍 **Real-world analogy.** Several ushers count arriving teams on separate tally boards,
but each usher groups team names into buckets differently. A bucket may include strangers
and overcount a team; taking the smallest of the independent tallies limits that collision
error.

**The trade.** Approximate **frequency** counts in space based on the requested error bound, not on the number of distinct keys. With non-negative updates, no counter overflow, and the usual minimum estimator, it over-estimates rather than under-estimates because collisions only add. It answers "roughly how many times has `x` appeared?" and helps find heavy hitters without storing one counter per key. Used for **streaming frequency / top-k over massive streams** (network telemetry, trending terms).

### 🎲 HyperLogLog

**What it is.** A cardinality estimator: hash each element and track the **maximum number of leading zeros** seen (bucketed). Long runs of leading zeros are rare, so seeing one implies many distinct elements.

> 🌍 **Real-world analogy.** Ask people to flip coins until the first head and record the
longest tails streak. A very long streak is unlikely in a small crowd, so seeing one is
evidence that many independent people tried; several groups of records smooth the estimate.

**The trade.** Estimates **number of distinct elements** with memory fixed by the chosen precision, not by the cardinality. With `m` registers, the relative standard error is roughly `1.04 / sqrt(m)` under a good hash; for example, `m=4096` is about `1.6%`, while `m=16384` is about `0.8%`. Actual bytes depend on register width, sparse/dense encoding, and implementation overhead. Used for **unique-visitor / distinct-count** analytics (Redis `PFADD`/`PFCOUNT`, Presto `approx_distinct`).

**The probabilistic-structures beginner table:**

| Structure | Tiny example | State and operation cost | Configuration controls | Failure modes / exactness |
|---|---|---|---|---|
| **Bloom filter** | Add `cat` and `dog`. Query `owl`: one checked bit is `0`, so `owl` is definitely absent. If every bit is `1`, answer only “maybe.” | `m` bits and `k` hashes. Add/query: `O(k)` time; space `m` bits. | Expected insert count `n`, bit count `m`, and hash count `k`. Under standard independent-hash assumptions, false-positive rate is approximately `(1 - e^(-kn/m))^k`. | Too many inserts saturate the bits and drive false positives toward 100%. Poor/correlated hashes hurt the estimate. Plain deletion can create false negatives; use counting Bloom filters if deletion is required. |
| **Count-Min sketch** | Stream `a,a,b`. Exact counts are `a=2,b=1`; a collision may make the sketch report `a=2,b=2`, but not a smaller count under insert-only updates. | `d` rows × `w` counters. Update/query: `O(d)`; space `O(dw)`. | Width sets additive error; depth sets failure probability. A common parameterisation uses `w≈e/ε`, `d≈ln(1/δ)`, giving estimate at most `trueCount + εN` with probability at least `1-δ`. | Collisions over-count light keys, so it cannot prove an exact count. It also cannot enumerate heavy-hitter keys by itself; keep candidates separately. Counter overflow, negative updates, or incompatible merge/hash configuration break the simple “never under” guarantee. |
| **HyperLogLog (HLL)** | Hash `cat,dog,owl`, update one register per item, then estimate a distinct count near `3`; adding `cat` again does not change the registers. | `m=2^p` small registers. Add: `O(1)` hash/register update; estimate and merge: `O(m)` in the simple form; space `O(m)`. | Precision `p` chooses `m`; relative standard error is about `1.04/sqrt(m)`. Register width and sparse/dense encoding determine actual bytes. | It is not exact, cannot list members, and ordinary HLL cannot delete. Weak or adversarial hashes bias results; very small/large cardinalities need implementation-specific corrections. Sketches can merge only when precision and hash scheme are compatible. |

> 💡 **Beginner rule:** choose the question first. Membership with one-sided error → Bloom filter. Per-key approximate frequency → Count-Min sketch. One approximate distinct count → HyperLogLog. Never quote “2%” or “1.5 KB” without also naming the precision/configuration that produced it.

**Is this worth learning for my target company?** **Yes for the *system-design* round; no for the *coding* round.** If you're interviewing at a level with a system-design loop (**most L4+/senior roles at Amazon, Google, Meta, Uber, Netflix**), you should be able to *name and justify* these in one sentence each — they're standard answers to "dedup / count uniques / track heavy hitters at scale." You almost never implement them in code. **Learn the one-line trade for each; skip the implementations.**

> 🏭 **Where this is actually used.** Bloom filters skip disk reads for absent keys in
SSTable lookups (Cassandra, Bigtable), and Chrome Safe Browsing historically used one
locally before the design changed. Count-Min sketches support streaming frequency
estimates, while HyperLogLog powers distinct-count analytics such as Redis `PFCOUNT`.

> 📖 **Go deeper:** [Bloom filter (Wikipedia)](https://en.wikipedia.org/wiki/Bloom_filter)

---
## 🔤 String-Matching Structures

The interview-relevant core is **Knuth–Morris–Pratt (KMP)**, named for its three inventors, and its sibling the **Z-algorithm**; everything else in this section is awareness-level. The one idea worth real study is the **prefix function**, because it powers a surprising number of "palindrome / repeated pattern / shortest extension" problems that don't *look* like string matching.

### 🔤 KMP and the prefix function

**In one line.** Find a pattern in a text in `O(n + m)` by precomputing, for the pattern, **how far to fall back on a mismatch** so you never re-examine a text character.

> 🌍 **Real-world analogy.** Slide a cardboard motif along patterned wallpaper. After a
mismatch, do not restart with the motif's first mark under the next wall mark; align the
longest beginning of the motif that already matches the ending you just inspected. The
prefix table tells you exactly how far that safe slide is.

**🧠 Why it works — what `prefixTable[index]` actually means.** The prefix function entry `prefixTable[index]` = **the length of the longest proper prefix of `text[0..index]` that is also a suffix of `text[0..index]`.** ("Proper" = not the whole string.) It answers: *"if I've matched `matched` characters and the next one fails, what's the longest already-matched piece I can reuse without rescanning?"* On a mismatch you jump the pattern pointer to `prefixTable[matched - 1]` — that prefix is guaranteed to already match the text, so you skip re-checking it.

> 🧠 **Why the two-pointer build is `O(n)`, not `O(n²)`.** In the build loop, `border` increases by at most 1 per character (so at most `n` total increments), and every `border = prefixTable[border - 1]` fallback *strictly decreases* `border`. Since `border` can't decrease more times than it increased, the total fallback work across the whole string is `≤ n`. That amortised argument — *total decreases ≤ total increases* — is the same shape as the monotonic-stack and two-pointer analyses; recognising it is worth more than the code.

```kotlin
fun prefixFunction(text: String): IntArray {
    val prefixTable = IntArray(text.length)
    for (index in 1 until text.length) {
        var border = prefixTable[index - 1]      // best guess: extend previous border
        while (border > 0 && text[index] != text[border]) border = prefixTable[border - 1]
        if (text[index] == text[border]) border++ // matched one more char -> border grows
        prefixTable[index] = border
    }
    return prefixTable
}

fun strStr(haystack: String, needle: String): Int {   // LC 28
    if (needle.isEmpty()) return 0
    val prefixTable = prefixFunction(needle)
    var matched = 0                              // chars of needle matched so far
    for (index in haystack.indices) {
        while (matched > 0 && haystack[index] != needle[matched])
            matched = prefixTable[matched - 1]   // reuse the border
        if (haystack[index] == needle[matched]) matched++
        if (matched == needle.length) return index - matched + 1 // full match -> start
    }
    return -1
}
```

**🤔 `prefixTable` on the string `"ababa"` in plain English:**

| index | prefix `text[0..index]` | longest proper prefix = suffix | `prefixTable[index]` |
|---|---|---|---|
| 0 | `a` | — (proper prefix must be shorter) | 0 |
| 1 | `ab` | none | 0 |
| 2 | `aba` | `a` | 1 |
| 3 | `abab` | `ab` | 2 |
| 4 | `ababa` | `aba` | 3 |

**⏱️ Complexity.** Build `O(m)`, search `O(n)`, total `O(n + m)` time, `O(m)` space. Beats naive `O(n·m)` matching.

**🎯 How to recognise it.** Substring search, **"repeated pattern"**, **"shortest prefix/suffix to add to make it a palindrome"**, **"longest border"**, periodicity questions. The giveaway is anything about **prefixes that are also suffixes** — that's `prefixTable` by definition.

### 🔤 Z-algorithm

**In one line.** `matchLength[index]` = length of the longest substring starting at `index` that **matches a prefix of the whole string**; computed in `O(n)` using a half-open `[left, right)` window of the rightmost match.

> 🌍 **Real-world analogy.** Lay a transparent stencil of a ribbon's beginning over every
later point and count how many symbols line up. Once one placement matches a long stretch,
placements inside that stretch can reuse the already-aligned portion instead of checking
every symbol again.

It's the "mirror image" of the prefix function and often more intuitive for problems phrased in terms of *"how much of the prefix reappears here?"* Concatenate `pattern + separator + text` and scan for `matchLength[index] == pattern.length` to find matches.

```kotlin
fun zFunction(text: String): IntArray {
    val length = text.length
    val matchLength = IntArray(length)
    var left = 0; var right = 0                  // [left, right) = rightmost segment matching a prefix
    for (index in 1 until length) {              // matchLength[0] stays 0 by convention
        if (index < right)
            matchLength[index] = minOf(right - index, matchLength[index - left])
        while (index + matchLength[index] < length &&
            text[matchLength[index]] == text[index + matchLength[index]]) {
            matchLength[index]++                 // extend past the window
        }
        if (index + matchLength[index] > right) {
            left = index
            right = index + matchLength[index]   // push the window right
        }
    }
    return matchLength
}
```

Every successful character match inside the `while` loop advances the Z-box right boundary `right`, which never decreases and never exceeds `length` (`n`), giving `O(1)` amortised work per index and `O(n)` worst-case time overall.

### 🔤 Rabin–Karp — rolling hash

**In one line.** Hash the pattern and every length-`m` window of the text with a **rolling hash** so each window's hash updates in `O(1)`; compare hashes, verify on collision.

> 🌍 **Real-world analogy.** A fixed-length tray of numbered weights moves along a conveyor.
To score the next tray, remove the outgoing weight, shift the remaining place values, and
add the incoming weight instead of weighing everything again. Two different trays can
share a score, so a matching score still needs a direct check.

The rolling update: dropping the leftmost char and adding a new right char is `hash = (hash − old·base^(m−1))·base + new`, all mod a large prime. Average `O(n + m)`; worst case `O(n·m)` on hash collisions (or adversarial input). **Shines for multi-pattern search and 2-D pattern matching**, and for problems like **Longest Duplicate Substring (LC 1044)** (binary search the length + rolling-hash dedup).

### 🔤 Awareness tier — other named string structures

These are names you may hear. Translate each name into the job and state below;
do not memorise an implementation unless your target role or constraints require
it.

| Structure | Tiny example / job | State it stores | Cost and common failure |
|---|---|---|---|
| **Manacher's algorithm** | `"babad"` → longest palindrome `"bab"` or `"aba"` | Palindrome radius at every transformed-string centre; mirror a known radius inside the current rightmost palindrome | `O(n)` time and space. Index transforms and even/odd centres are easy to get wrong; expand-around-centre `O(n²)` is usually the safer interview choice |
| **Suffix array + LCP** | For `"banana"`, sorted suffixes place `"ana"` and `"anana"` together, exposing repeated prefix `"ana"` | Sorted starting indices of all suffixes plus adjacent longest-common-prefix lengths | Common build `O(n log n)`, space `O(n)`; useful on static text. Expensive preprocessing is wasted for one small substring query |
| **Suffix automaton** | After building on `"ababa"`, test or count properties of its distinct substrings | A compact state graph representing all substrings and their end positions | `O(n)` build with suitable transitions, but subtle cloning/link invariants make it CP-specialist material; a wrong clone corrupts many substrings |
| **Aho–Corasick** | Find `he`, `she`, `his`, and `hers` in one pass over a text | A trie of patterns plus failure links that say where to continue after a mismatch | `O(total pattern length + text length + matches)`; memory can be large for wide alphabets, and output links must preserve multiple patterns ending at one position |
| **Rope** | Insert text near the middle of a huge document without shifting one giant array | Balanced tree of string chunks with subtree lengths | Typically `O(log n + inserted length)` edits; tree/chunk overhead loses to ordinary strings for small or mostly-read text |

> 💡 For **"longest palindrome" in an interview, reach for expand-around-centre first** (`O(n²)`, ten lines) and mention Manacher as the `O(n)` upgrade only if asked. Don't burn whiteboard time on Manacher unless the constraints force it.

**Is this worth learning for my target company?** **KMP/Z: learn them, but they're second-tier. The rest: awareness only.** Explicit string-matching questions are **uncommon at FAANG coding rounds** — most "string" problems are really hash-map/two-pointer/DP problems. That said, the **prefix function** earns its keep because LC 214 / 459 / 1392 disguise it, and **Google** occasionally goes there. Suffix arrays/automata are **competitive-programming** topics — skip unless you do CP. Priority: learn KMP's prefix function well enough to recognise the disguised problems; treat everything below Z-algorithm as name-drop knowledge.

### 🔤 String-matching problems

**Implement strStr() (LC 28).** The canonical KMP application (code above). Also solvable with the built-in `haystack.indexOf(needle)` — but the interviewer wants the algorithm.

**Repeated Substring Pattern (LC 459).** If `prefixTable` is built for `s`, a string is a repetition of a block **iff** `s.length % (s.length − prefixTable[s.lastIndex]) == 0` and `prefixTable[s.lastIndex] != 0`. The smallest period is `s.length − prefixTable[s.lastIndex]`; if it divides `s.length`, the string tiles. (Slick alternative: `s` is periodic iff it's a non-trivial rotation of itself, i.e. `(s + s).substring(1, 2 * s.length − 1).contains(s)`.)

**Shortest Palindrome (LC 214).** Add the fewest characters **in front** to make `s` a palindrome. Build `s + "#" + reverse(s)` and take the prefix function of the whole thing: `prefixTable.last()` is the longest palindromic **prefix** of `s`; prepend the reverse of the remaining suffix. `O(n)`.

**Longest Happy Prefix (LC 1392).** Literally *"the longest proper prefix that is also a suffix"* — that is `prefixTable[s.lastIndex]` by definition. Return `s.substring(0, prefixTable[s.lastIndex])`. One-liner once you see it's the prefix function.

> 🏭 **Where this is actually used.** Exact string matching appears in text search,
DNA-sequence matching, and intrusion-detection signatures. Rolling hashes support rsync
delta transfer, plagiarism or duplicate detection, and content-defined chunking.

> 📖 **Go deeper:** [Aho–Corasick (CP-Algorithms)](https://cp-algorithms.com/string/aho_corasick.html) · [String hashing (CP-Algorithms)](https://cp-algorithms.com/string/string-hashing.html) · [string-algorithm templates](26-templates.md#15-string-algorithms)

---
## ⚖ Four decisions that should be explicit

You have now met every contender, so here are the four head-to-head calls an interviewer
will push on. Each table is followed by a short concrete trace, so the difference is
visible rather than merely asserted.

**Trie vs `HashMap` / `HashSet`.**

| Workload | Prefer | Why |
|---|---|---|
| Exact full-key membership or key→value lookup | `HashSet` / `HashMap` | Simpler; expected `O(L)` to hash/compare a length-`L` string |
| Prefix existence, prefix count, autocomplete, lexicographic DFS | Trie | Reaching the prefix node costs `O(P)` and exposes exactly that subtree |
| Tiny dictionary, few prefix queries | Hash collection + scan | Lower implementation and node overhead may beat a trie in practice |
| Huge sparse alphabet | Trie with map children, or radix tree | Avoid a wide mostly-null child array |

Representative trace after inserting `app` and `apple`:

| Query | Hash collection state/action | Trie state/action |
|---|---|---|
| exact `app` | hash `app`, find bucket → `true` | `root→a→p→p`, inspect `isEnd=true` |
| prefix `ap` | test stored keys until one starts with `ap` → up to `N` strings | `root→a→p`; node exists → `true` |
| prefix `az` | scan may inspect every key | `root→a`, child `z` absent → stop after 2 characters |

**DSU vs DFS/BFS.**

| Workload | Prefer | Trade-off |
|---|---|---|
| One static graph; list or inspect each component/path | DFS/BFS | `O(V+E)`, naturally visits the actual vertices and edges |
| Many edge additions plus connectivity/component-count queries | DSU | Near-constant updates/queries; does not retain a useful traversal path |
| Edge deletions | DFS/BFS, or an offline rollback technique | Plain DSU cannot split a component |
| Adjacency matrix already costs `O(n²)` to read | Either | DSU does not improve the matrix scan; choose the clearer output model |

Trace for edges `(0,1)`, `(1,2)`, then “are `0` and `2` connected?”:

| Step | DSU state | DFS state |
|---|---|---|
| start | `parent=[0,1,2,3]`, `components=4` | adjacency lists empty |
| add `(0,1)` | union → `parent=[0,0,2,3]`, `components=3` | store both adjacency entries |
| add `(1,2)` | union roots `0,2` → set represented by root `0`, `components=2` | store both adjacency entries |
| query | `find(0)==find(2)` → `true` | stack `0 → 1 → 2`; `O(V+E)` in the worst case |

**Fenwick vs segment tree vs sparse table.**

| Question about the workload | Fenwick / BIT | Segment tree | Sparse table |
|---|---|---|---|
| Data changes? | Point updates; some range-update variants | Point or range updates | **No** |
| Aggregate | Sums/counts with an inverse | Any associative merge; lazy tags for range updates | Static **idempotent** merge such as min/max/gcd |
| Query | Prefix/range sum in `O(log n)` | General range query in `O(log n)` | Range min/max/gcd in `O(1)` |
| Build / space | `O(n)`, `O(n)` | `O(n)`, `O(n)` | `O(n log n)`, `O(n log n)` |
| Decision | Leanest mutable prefix-count tool | Pay for generality only when needed | Pay preprocessing for a large static query batch |

State trace on `[5,2,7,3]` (1-based indices for BIT; 0-based for segment tree and sparse table):

- BIT `prefixSum(3)` reads slots `3` and `2`; those disjoint responsibility ranges cover `[1..3]`.
- Segment-tree `query(1,2)` combines canonical nodes `[1,1]=2` and `[2,2]=7`; after `update(2,1)`, only one leaf-to-root path changes.
- Sparse-table `min(1,3)` combines two precomputed length-2 blocks, `[1..2]` and `[2..3]`; their overlap is harmless for `min`, but an update would make the table stale.

**KMP vs Z vs rolling hash.**

| Need | Prefer | Trade-off / legality |
|---|---|---|
| One exact pattern in one text, deterministic worst-case bound | KMP | Prefix-function fallback is subtle but guarantees `O(n+m)` |
| “How much of the whole-string prefix starts here?” or many prefix-alignment queries | Z-algorithm | Often the most direct state for prefix-reappearance problems |
| Compare many equal-length windows, binary-search a length, 2-D/multi-pattern variants | Rolling hash | Excellent composition; verify equal hashes or use strong double hashing because collisions exist |
| Many dictionary patterns in one text | Aho–Corasick | Trie + failure links; do not run KMP independently for every pattern |

Trace for pattern `aba` in text `ababa`:

| Method | Representative state | Match result |
|---|---|---|
| KMP | matched length `matched`: `1,2,3` at text index 2; after reporting/fallback, the border lets matching continue | starts `0` and `2` |
| Z | build `aba#ababa`; positions whose `matchLength` value reaches `3` identify aligned copies | combined-string positions `4` and `6` → text starts `0` and `2` |
| Rolling hash | compare the pattern hash with windows `aba`, `bab`, `aba`; verify characters when hashes agree | windows starting `0` and `2` |

---
## 🗺 What to Learn, in What Order, for Which Company

You cannot master every structure above, and you don't need to. Here is the honest priority order, then the company breakdown.

**Universal learning order (do them top-to-bottom):**

| Priority | Structure | Why this rank | Time to learn |
|---|---|---|---|
| 1 ⭐ | **Trie** (incl. binary trie) | Frequent, cheap, unlocks XOR problems | Low |
| 2 ⭐ | **Union-Find** (incl. weighted) | Frequent, tiny template, correct tool for a whole family | Low |
| 3 ⭐ | **LRU cache** | Most-asked design problem, everywhere | Low |
| 4 ⭐ | **TreeMap/TreeSet fluency** | Converts hard interval/stream problems to easy ones | Low |
| 5 | **Heap** (see [12 · Heaps](12-heaps-and-priority-queues.md)) | Ubiquitous; assumed prerequisite | Low |
| 6 | **LFU cache** | Senior-loop favourite; step up from LRU | Medium |
| 7 | **Fenwick / BIT** | Cleanest tool for counting/inversions | Medium |
| 8 | **Segment tree** (+ lazy) | Needed for a handful of hard problems | High |
| 9 | **KMP / prefix function** | Disguised in palindrome/period problems | Medium |
| 10 | **Binary lifting (LCA)** | Occasional hard-tree problems | Medium |
| — | Sparse table, skip list, suffix automata, probabilistic | Conceptual / CP / system-design only | — |

**By company (hedged — panels and levels vary):**

| Company | Emphasis | What to prioritise |
|---|---|---|
| **Google** | Algorithmic depth; segment tree / BIT / LCA appear more here than anywhere | Trie, DSU, BIT, segment tree, binary lifting, KMP |
| **Meta** | Fast medium-hard throughput; graphs & tries | Trie, DSU, LRU, heap, TreeMap |
| **Amazon** | Practical, high-volume; graphs & design | DSU, Trie, LRU/LFU, TreeMap, heap |
| **Microsoft** | Fundamentals-first, clean code | Trie, DSU, LRU, TreeMap |
| **Apple** | Solid fundamentals, some design | Trie, DSU, LRU, heap |
| **Uber / Netflix** | Strong system-design loop | LRU/LFU, probabilistic (design round), DSU, heap |
| **Atlassian** | Pragmatic; product-flavoured | LRU, TreeMap, DSU, Trie |
| **Competitive programming** | Everything, deeply | Segment tree + lazy, BIT, sparse table, suffix structures, DSU-with-rollback |

> 💡 **The 80/20:** **Trie + Union-Find + LRU + TreeMap fluency + heap** covers the overwhelming majority of "advanced structure" questions across all these companies. Segment tree/BIT are the *Google-and-CP* stretch. Everything below that is conceptual insurance. Don't let a rare structure crowd out reps on the common four.

---

## 📋 Problem Set — Advanced Data Structures

Six worked problems (full reasoning), then a set of drill cards. ⭐ marks must-do problems. Work the worked ones **without** reading the solution first — the goal is to *trigger* the right structure from the statement, which is exactly the skill [21 · Pattern Recognition](21-pattern-recognition.md) drills.

### 🧩 Worked: 1. Implement Trie (LC 208) ⭐

🔗 **[LeetCode 208 · Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/)** — *Medium*

> 🌍 **Real-world framing:** This is the index behind a shopping-site search box: every keystroke must accept new terms, answer *"is this a complete product name?"*, and answer *"does any product name start with what I have typed so far?"* without rescanning the catalogue.

- **Difficulty:** Medium — but *foundational*; you should be able to write this in your sleep, because five other problems build on it.
- **Restated.** Support `insert(word)`, `search(word)` (exact word present), and `startsWith(prefix)` (any word has this prefix).
- **Sample / expected output.** After `insert("app")` and `insert("apple")`, the calls `search("app")`, `search("ap")`, `startsWith("ap")`, `search("apples")` must return `[true, false, true, false]`.
- **Constraints and clues.** Many operations share prefixes; words contain lowercase English letters, so a 26-slot child array is legal. The key clue is that exact membership and prefix membership are separate operations.
- **Trigger.** *"Prefix", "startsWith"* → trie, immediately.
- **Brute force first.** Store words in a `HashSet`. `search` is `O(L)`, but `startsWith` forces you to scan **every** stored word (`O(N·L)`) — that's the weakness a trie exists to fix.
- **Key insight.** A path from the root spells a prefix; a boolean `isEnd` distinguishes "a word ends here" from "just a prefix." `search` needs `isEnd`; `startsWith` doesn't.
- **Competing algorithms.** A `HashSet<String>` is the simpler winner if only exact lookup is required. A sorted list can answer a prefix query with binary search in `O(L log N)` comparisons and is attractive for a static dictionary. The trie wins for a mutable dictionary with frequent prefix navigation or prefix enumeration.
- **Correctness idea.** Induct on consumed characters: after reading the first `k` characters, `walk` is at exactly the node representing that length-`k` prefix. A missing edge proves no stored word has the prefix. If all edges exist, `startsWith` is true; `search` is true exactly when the final node is terminal.
- **Solution.** Exactly the `Trie` class from the [Trie section](#-trie-prefix-tree) (`Array(26)` children, shared `walk` helper).

**Dry run** on `insert("app")`, `insert("apple")`, then the four queries:

| Call | Path walked | `isEnd` at end? | Result |
|---|---|---|---|
| `search("app")` | a→p→p | yes | `true` |
| `search("ap")` | a→p | no | `false` |
| `startsWith("ap")` | a→p | (ignored) | `true` |
| `search("apples")` | a→p→p→l→e→? | no child `s` | `false` |

Result: `[true, false, true, false]`. ✓

**Complexity.** All ops `O(L)`; space `O(total characters × 26)` worst case. **Independent of `N`** — the whole point.

**Variants.**

- **Delete a word** — you cannot cut the subtree, because other words may share the path. Keep a `passCount` on every node, decrement it along the path, and only free a node once its count reaches zero.
- **Wildcard `.` search (LC 211)** — the same trie, but `search` can no longer follow a single child. A `.` forces a branch into *every* non-null child, so search becomes a DFS and the worst case rises to `O(N·L)`.
- **Count words with a given prefix (LC 1804)** — `startsWith` only answers yes/no. Store a `passCount` incremented on every node you walk through during `insert`; the count at the prefix node is then the answer in `O(L)` with no subtree walk.

### 🧩 Worked: 2. Number of Provinces (LC 547) ⭐

🔗 **[LeetCode 547 · Number of Provinces](https://leetcode.com/problems/number-of-provinces/)** — *Medium*

> 🌍 **Real-world framing:** A regional planner or network architect has pairwise direct links between offices/towns and needs to count how many disconnected service islands remain after merging every linked pair.

- **Difficulty:** Medium — the canonical Union-Find "count components" problem.
- **Restated.** `isConnected[cityA][cityB] == 1` means `cityA` and `cityB` are directly connected. A province is a maximal connected group. Count the provinces.
- **Sample / expected output.** For `[[1,1,0],[1,1,0],[0,0,1]]`, cities `0` and `1` form one group and city `2` forms another, so return `2`.
- **Constraints and clues.** The matrix is square and symmetric, and diagonal entries are self-connections. Scanning only `cityB > cityA` avoids processing every undirected edge twice.
- **Trigger.** *"Connected groups", "how many groups"* → Union-Find (or DFS/BFS flood fill). Because connections are given as pairs and we only ask "how many groups," DSU is the crispest.
- **Brute force first.** DFS/BFS from each unvisited city, marking its whole component, incrementing a counter — perfectly valid, `O(n²)` over the matrix.
- **Key insight.** `union(cityA, cityB)` for every edge; the answer is the live `components` count. No traversal, no visited array — the counter falls out of the merges.
- **Competing algorithms.** DFS/BFS is equally `O(n²)` here because reading the matrix dominates, and it is preferable if we must list each province's members. DSU is preferable when the input is an edge stream or later queries ask whether arbitrary pairs are connected.
- **Correctness idea.** Initially each city is its own component. Every successful union merges exactly two connected components and reduces their count by one; failed unions change nothing. After every matrix edge is processed, DSU equivalence classes are exactly the graph's connected components.
- **Solution.**

```kotlin
class UnionFind(elementCount: Int) {
    private val parent = IntArray(elementCount) { element -> element }
    private val size = IntArray(elementCount) { 1 }
    var components = elementCount
        private set
    fun find(element: Int): Int {
        var root = element
        while (parent[root] != root) { parent[root] = parent[parent[root]]; root = parent[root] }
        return root
    }
    fun union(nodeA: Int, nodeB: Int): Boolean {
        val rootA = find(nodeA); val rootB = find(nodeB)
        if (rootA == rootB) return false
        val (big, small) = if (size[rootA] >= size[rootB]) rootA to rootB else rootB to rootA
        parent[small] = big; size[big] += size[small]; components--
        return true
    }
}

fun findCircleNum(isConnected: Array<IntArray>): Int {
    val cityCount = isConnected.size
    val unionFind = UnionFind(cityCount)
    for (cityA in 0 until cityCount)
        for (cityB in cityA + 1 until cityCount)  // upper triangle only (symmetric matrix)
            if (isConnected[cityA][cityB] == 1) unionFind.union(cityA, cityB)
    return unionFind.components                   // merges already decremented the count
}
```

**Dry run** on `isConnected = [[1,1,0],[1,1,0],[0,0,1]]`. The nested loop visits only the
upper triangle, so it inspects `(0,1)`, `(0,2)`, `(1,2)` in that order:

| cell `(cityA, cityB)` | value | action | `parent` | `components` |
|---|---|---|---|---|
| — | — | `UnionFind(3)` | `[0,1,2]` | 3 |
| `(0,1)` | 1 | `union(0,1)` → `true` | `[0,0,2]` | 2 |
| `(0,2)` | 0 | no edge, skip | `[0,0,2]` | 2 |
| `(1,2)` | 0 | no edge, skip | `[0,0,2]` | 2 |

The diagonal `1`s are never read, so no self-union can wrongly shrink the count.

Result: `findCircleNum(isConnected) == 2`. ✓

**Complexity.** `O(n²·α(n))` to scan the matrix, effectively `O(n²)`; space `O(n)`.

**Variants.**

- **Number of Connected Components (LC 323)** — identical logic, but the input is an edge list instead of a matrix, so the scan drops from `O(n²)` to `O(E)`.
- **Graph Valid Tree (LC 261)** — counting components is not enough: a tree needs **exactly `n−1` edges *and* one component**. Check the edge count first, then confirm no `union` ever returns `false`.
- **Redundant Connection (LC 684)** — the same loop, but instead of the final count you return the *first* edge whose `union` returns `false`, because that edge closed a cycle.

### 🧩 Worked: 3. LRU Cache (LC 146) ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium*

> 🌍 **Real-world framing:** This is the page cache in a browser or operating system: memory is fixed, every lookup has to be instant, and when space runs out the page nobody has touched for the longest time is discarded.

- **Difficulty:** Medium — but a *rite-of-passage* design problem; expect it anywhere.
- **Restated.** Fixed capacity. `get(key)` returns the value or `−1` and marks it most-recent. `put(key, value)` inserts/updates and, if over capacity, evicts the least-recently-used key. Both must be `O(1)`.
- **Sample / expected output.** With capacity `2`, operations `put(1,1)`, `put(2,2)`, `get(1)`, `put(3,3)`, `get(2)` produce observable get-results `[1, -1]`.
- **Constraints and clues.** Both operations must be constant time, including eviction. That guarantee rules out scanning for the oldest key and rules out moving elements in an array list.
- **Trigger.** *"O(1) get and put" + "evict least-recently-used"* → **hash map for lookup + doubly-linked list for recency.** No single structure does both; you compose them.
- **Brute force first.** A list with timestamps: `get`/`put` scan for the min timestamp to evict — `O(n)`. The `O(1)` requirement explicitly rules this out, which is the hint to combine two structures.
- **Key insight.** The DLL orders nodes by recency; the map jumps to any node in `O(1)`. Touching a node = unlink + push to front (`O(1)` because a node knows its neighbours); eviction = drop the tail. **Both structures must be kept in sync on every mutation.**
- **Competing algorithms.** `LinkedHashMap(accessOrder=true)` is concise production Kotlin/JVM code, but a hand-rolled map + DLL demonstrates the invariant. A heap of timestamps leaves stale entries or needs indexed deletion and gives `O(log n)`, so it misses the required bound.
- **Correctness idea.** Maintain the invariant that the list contains exactly the map's nodes in most-recent to least-recent order. `get` and overwrite move the touched node to the front; insertion adds a new front; therefore, if capacity is exceeded, `tail.prev` is exactly the key that has gone untouched longest.
- **Solution.** The hand-rolled `LRUCache` from the [LRU section](#-lru-and-lfu-caches) (dummy head/tail sentinels, `remove` + `addFront`, evict `tail.prev`, `map.remove(leastRecent.key)`).

**Dry run** on capacity 2 with `put(1,1)`, `put(2,2)`, `get(1)`, `put(3,3)`, `get(2)`:

| Step | List (MRU→LRU) | Map keys | Note |
|---|---|---|---|
| `put(1,1)` | 1 | {1} | |
| `put(2,2)` | 2, 1 | {1,2} | |
| `get(1)` | 1, 2 | {1,2} | 1 moved to front |
| `put(3,3)` | 3, 1 | {1,3} | 2 evicted (was LRU) |
| `get(2)` | 3, 1 | {1,3} | returns −1 |

Result: the observable `get` values are `[1, -1]`. ✓

**Complexity.** `get`/`put` `O(1)`; space `O(capacity)`.

**Variants.**

- **LFU Cache (LC 460)** — the eviction key changes from *recency* to *use count*, so one ordered list is no longer enough; you need one LRU list per frequency plus a `minFreq` pointer.
- **`LinkedHashMap(accessOrder = true)`** — same behaviour with no hand-written list: the map reorders on `get` itself, and overriding `removeEldestEntry` supplies the eviction rule.
- **Thread-safe LRU** — the hazard is that `get`'s unlink-and-reinsert is two steps, so concurrent callers can corrupt the list. Guard the pair with a lock, or use a striped/concurrent design (`ConcurrentHashMap` plus per-entry locking) rather than assuming a concurrent collection makes it safe.

### 🧩 Worked: 4. Range Sum Query — Mutable (LC 307) ⭐

🔗 **[LeetCode 307 · Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/)** — *Medium*

> 🌍 **Real-world framing:** A live warehouse or metrics dashboard repeatedly updates individual aisle/day readings while asking for current totals across contiguous ranges, so neither writes nor reads can go linear.

- **Difficulty:** Medium — the gateway to Fenwick / segment tree.
- **Restated.** Support `update(index, val)` (set element) and `sumRange(l, r)` (inclusive sum), interleaved, many times.
- **Sample / expected output.** Starting from `[1,3,5]`, `sumRange(0,2)` returns `9L`; after `update(1,2)`, the same query returns `8L`.
- **Constraints and clues.** Updates and queries are both frequent. Values may be negative, and sums can exceed `Int`, so the backing structure and this teaching API return `Long`.
- **Trigger.** *"Range sum" + "the array changes between queries"* → **Fenwick tree** (invertible aggregate, prefix sums) or segment tree. A prefix-sum array is `O(1)` query but `O(n)` update — the mutability kills it.
- **Brute force first.** Plain array: `update` `O(1)`, `sumRange` `O(n)`. Or prefix sums: `sumRange` `O(1)`, `update` `O(n)`. Either way one operation is `O(n)`; with both frequent, that's too slow.
- **Key insight.** A BIT makes **both** `O(log n)`. Since it stores *deltas*, feed it `val − old` and cache the current values to compute the delta.
- **Competing algorithms.** A segment tree has the same asymptotic bounds and generalises to min/max or range assignment, but uses more code and memory. A prefix-sum array wins only when updates disappear. Square-root decomposition is a simpler fallback with roughly `O(√n)` operations.
- **Correctness idea.** The BIT always represents the current array because every assignment is converted to the exact difference `new-old` and added to every responsibility range containing the index. `prefix(right)-prefix(left-1)` cancels elements before `left`, leaving exactly `[left..right]`.
- **Solution.**

```kotlin
class FenwickTree(size: Int) {
    private val tree = LongArray(size + 1)
    fun update(index: Int, delta: Long) {
        var cursor = index
        while (cursor < tree.size) { tree[cursor] += delta; cursor += cursor and (-cursor) }
    }
    fun prefixSum(index: Int): Long {
        var cursor = index; var sum = 0L
        while (cursor > 0) { sum += tree[cursor]; cursor -= cursor and (-cursor) }
        return sum
    }
    fun rangeSum(left: Int, right: Int): Long = prefixSum(right) - prefixSum(left - 1)
}

class NumArray(nums: IntArray) {
    private val size = nums.size
    private val fenwick = FenwickTree(size)
    private val current = IntArray(size)
    init { for (index in 0 until size) update(index, nums[index]) }

    fun update(index: Int, value: Int) {
        val delta = value.toLong() - current[index].toLong() // widen before subtracting
        current[index] = value
        fenwick.update(index + 1, delta)              // +1: BIT is 1-indexed
    }

    fun sumRange(left: Int, right: Int): Long =
        fenwick.rangeSum(left + 1, right + 1)         // keep the full Long result
}
```

> 💡 LeetCode's required wrapper returns `Int` because that problem's contract says each answer fits in a signed 32-bit integer. Outside that contract, narrowing with `.toInt()` can silently wrap; keep `Long`, as above.

**Dry run** on `nums = [1,3,5]`. Construction runs `update(index, nums[index])` for each `index`, so
every value enters the BIT as a delta from zero. `tree` is shown 1-based, slots `1..3`:

| call | `delta` | `current` | BIT slots touched | `tree[1..3]` |
|---|---|---|---|---|
| `update(0,1)` | `+1` | `[1,0,0]` | 1, 2 | `[1,1,0]` |
| `update(1,3)` | `+3` | `[1,3,0]` | 2 | `[1,4,0]` |
| `update(2,5)` | `+5` | `[1,3,5]` | 3 | `[1,4,5]` |
| `sumRange(0,2)` | — | — | reads 3, then 2 | returns `5 + 4 = 9` ✓ |
| `update(1,2)` | `−1` | `[1,2,5]` | 2 | `[1,3,5]` |
| `sumRange(0,2)` | — | — | reads 3, then 2 | returns `5 + 3 = 8` ✓ |

Row 5 is the line people get wrong. LeetCode's `update` **assigns** a value, but a BIT only
knows how to **add**, so the wrapper must convert the assignment into `value − current[index]`
— here `2 − 3 = −1` — and keep `current` in step. Feeding it the raw `2` would leave the tree
reporting `11` instead of `8`.

Result: the two `sumRange(0,2)` calls return `9L`, then `8L`. ✓

**Complexity.** `update` and `sumRange` both `O(log n)`; space `O(n)`.

**Variants.**

- **Range Sum Query 2D — Mutable (LC 308)** — the same idea one dimension up: nest a BIT over columns inside each BIT step over rows, so a cell update and a rectangle sum both cost `O(log m · log n)`.
- **Range update, range query** — a plain BIT updates one point. To add a value across `[left, right]` you store a *difference array* in the BIT (`+value` at `left`, `−value` at `right+1`); to also query ranges you need two BITs, or a lazy segment tree.
- **My Calendar III (LC 732)** — the same "aggregate over a mutable line" shape, but the updates are interval bookings and the query is the running maximum overlap, which a sweep of `+1`/`−1` deltas answers.

### 🧩 Worked: 5. Count of Smaller Numbers After Self (LC 315) ⭐

🔗 **[LeetCode 315 · Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/)** — *Hard*

> 🌍 **Real-world framing:** For each price in a time-ordered quote list, count how many later quotes are cheaper without rescanning the entire future for every price — measuring local disorder (inversions).

- **Difficulty:** Hard — the archetypal "BIT for counting" problem; also solvable with a merge-sort or segment tree.
- **Restated.** For each `nums[index]`, count how many elements to its **right** are strictly smaller.
- **Sample / expected output.** For `[5,2,6,1]`, return `[2,1,1,0]`.
- **Constraints and clues.** Values may be negative or large, so they cannot be used directly as BIT indices. “To the right” suggests reversing the scan; “strictly smaller” means query `rank-1`, not `rank`.
- **Trigger.** *"Count smaller/greater elements to one side"* → **BIT/segment tree over values** after coordinate compression (or merge sort counting inversions).
- **Brute force first.** Nested loops: for each `index`, scan the right — `O(n²)`. Fine for `n ≤ 1000`, but likely to exceed the time limit (**TLE**) beyond that.
- **Key insight.** Sweep **right-to-left**, maintaining a BIT indexed by *value rank*. Before inserting `nums[index]`, query how many already-seen values (all to its right) have a smaller rank — that's `prefixSum(compressedRank − 1)`. Then insert `nums[index]`. Coordinate-compress values to `1..sorted.size` first so ranks fit the BIT.
- **Competing algorithms.** Modified merge sort also gives `O(n log n)` and naturally counts how many right-half elements move before each original index; it avoids a BIT but has trickier index bookkeeping. A segment tree is more general but heavier. A balanced ordered multiset needs subtree sizes, which Kotlin's standard `TreeMap` does not provide.
- **Correctness idea.** Before processing `index`, the BIT contains exactly the multiset to the right of `nums[index]`, counted by compressed rank. Thus the prefix through `compressedRank - 1` counts exactly the right-side values strictly smaller than `nums[index]`; inserting afterward preserves the invariant for the previous index.
- **Solution.**

```kotlin
class FenwickTree(size: Int) {
    private val tree = LongArray(size + 1)
    fun update(index: Int, delta: Long) {
        var cursor = index
        while (cursor < tree.size) { tree[cursor] += delta; cursor += cursor and (-cursor) }
    }
    fun prefixSum(index: Int): Long {
        var cursor = index; var sum = 0L
        while (cursor > 0) { sum += tree[cursor]; cursor -= cursor and (-cursor) }
        return sum
    }
}

fun countSmaller(nums: IntArray): List<Int> {
    val sorted = nums.toSortedSet().toIntArray()          // distinct sorted values
    fun rank(value: Int): Int {                           // 1-based compressed index
        var low = 0; var high = sorted.size - 1
        while (low < high) {
            val middle = (low + high) ushr 1
            if (sorted[middle] < value) low = middle + 1 else high = middle
        }
        return low + 1
    }
    val fenwick = FenwickTree(sorted.size)
    val result = IntArray(nums.size)
    for (index in nums.indices.reversed()) {              // right-to-left
        val compressedRank = rank(nums[index])
        result[index] = fenwick.prefixSum(compressedRank - 1).toInt()
        fenwick.update(compressedRank, 1L)                // record this value's occurrence
    }
    return result.toList()
}
```

**Dry run** on `nums = [5,2,6,1]`. Coordinate compression maps the sorted distinct values
`[1,2,5,6]` to ranks `{1→1, 2→2, 5→3, 6→4}`. The loop runs right-to-left, so when each
`index` is processed the BIT holds exactly the values to its right:

| `index` | `nums[index]` | `compressedRank` | `fenwick.prefixSum(compressedRank - 1)` | `result` so far |
|---|---|---|---|---|
| 3 | 1 | 1 | `prefixSum(0) = 0` | `[_,_,_,0]` |
| 2 | 6 | 4 | `prefixSum(3) = 1` (rank 1 seen) | `[_,_,1,0]` |
| 1 | 2 | 2 | `prefixSum(1) = 1` (rank 1 seen) | `[_,1,1,0]` |
| 0 | 5 | 3 | `prefixSum(2) = 2` (ranks 1, 2 seen) | `[2,1,1,0]` |

Each row queries **before** it inserts, which is what keeps `nums[index]` itself out of its own
count. And the query is `prefixSum(compressedRank - 1)`, not `prefixSum(compressedRank)` — the `−1` is what makes
"smaller" strict rather than "smaller or equal".

Result: `countSmaller(nums) == [2,1,1,0]`. ✓

**Complexity.** `O(n log n)` time (compression + `n` BIT ops), `O(n)` space.

**Variants.**

- **Count of Range Sum (LC 327)** — the same right-to-left BIT sweep, but the values you compress and insert are *prefix sums*, because "a subarray sum lies in `[lo, hi]`" becomes "a previous prefix lies in `[p − hi, p − lo]`".
- **Reverse Pairs (LC 493)** — identical machinery with a scaled query: instead of `rank(nums[index]) − 1` you ask how many already-seen values are below `nums[index] / 2`, so you must compress both `nums[index]` and `2·nums[index]`.
- **Create Sorted Array through Instructions (LC 1649)** — inserts arrive left-to-right and each costs `min(smaller, larger)`, so you run *two* prefix queries per step on the same BIT.
- **Inversion count** — the plain special case: total inversions is just the sum of this problem's output array.

### 🧩 Worked: 6. Maximum XOR of Two Numbers in an Array (LC 421) ⭐

🔗 **[LeetCode 421 · Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/)** — *Medium*

> 🌍 **Real-world framing:** Pair two 32-switch control panels (or 32-question yes/no forms) so their settings differ as strongly as possible, with disagreements on higher-value switches counting more than all lower switches combined.

- **Difficulty:** Medium (Hard to see) — the canonical **binary trie** problem.
- **Restated.** Find the maximum XOR over all pairs of array entries.
- **Sample / expected output.** For `[3,10,5,25,2,8]`, return `28`, achieved by `5 XOR 25`.
- **Constraints and clues.** Inputs are non-negative integers; the fixed machine-word width makes a trie query a constant number of bit steps. XOR value is decided lexicographically from the most significant bit.
- **Trigger.** *"Maximum XOR of a pair"* → **binary trie** with a greedy bit-walk (or the hash-prefix trick).
- **Brute force first.** All pairs: `O(n²)`. For `n` up to 2·10⁵ that's ~2·10¹⁰ pairs — guaranteed TLE and clearly the thing to beat.
- **Key insight.** Insert every number's 32-bit path into a binary trie; for each number, greedily walk toward the **opposite** bit at each level to maximise the XOR. Higher bits dominate, so greedy is optimal.
- **Competing algorithms.** The prefix-set method builds the answer from high bit to low bit using the test `prefix XOR candidate` and uses `O(n)` auxiliary space without trie nodes; it is often shorter but less reusable for bounded/offline queries. All-pairs comparison is simpler but quadratic.
- **Correctness idea.** At bit `b`, obtaining XOR bit `1` contributes `2^b`, which exceeds the maximum contribution of all lower bits combined. Therefore, whenever an opposite-bit branch exists, every optimal partner must prefer it over a same-bit branch; if it does not exist, the same-bit branch is forced.
- **Solution.** The `BinaryTrie` + `findMaximumXOR` from the [binary-trie section](#-binary-trie--maximum-xor-of-two-numbers-lc-421) — insert each number, then query its best partner as you go.

**Dry run** on `nums = [3,10,5,25,2,8]`, following `maxXor(25)` at the moment `25` is
processed — by then `3`, `10`, `5` and `25` are in the trie. Written in five bits,
those are `00011`, `01010`, `00101`, `11001`; the query `num = 25` is `11001`:

| `bitIndex` | `bitValue` of 25 | `wantedBit` | is `child[wantedBit]` present? | `best` |
|---|---|---|---|---|
| 31…5 | 0 | 1 | no — every stored value is 0 up here | 0 |
| 4 | 1 | 0 | yes → subtree `{3, 10, 5}` | 16 |
| 3 | 1 | 0 | yes → subtree `{3, 5}` | 24 |
| 2 | 0 | 1 | yes → subtree `{5}` | 28 |
| 1 | 0 | 1 | no — forced into the same-bit child | 28 |
| 0 | 1 | 0 | no — forced into the same-bit child | 28 |

The surviving path spells `00101`, which is `5`, and `25 xor 5 = 11100₂ = 28`. Notice that
the greedy never backtracks: taking the opposite branch at `b = 4` is worth `16`, more
than every lower bit combined (`8+4+2+1 = 15`), so no later loss can justify giving it up.

Result: `findMaximumXOR(nums) == 28`. ✓

**Complexity.** `O(32n) = O(n)` time, `O(32n)` trie space — beats `O(n²)`.

**Variants.**

- **Maximum XOR With an Element From Array (LC 1707)** — each query adds a ceiling `m`, so you cannot query a trie holding everything. Sort queries and values by `m`, insert values only as the ceiling grows, and answer offline.
- **Count Pairs With XOR in a Range (LC 1803)** — swap the greedy for a counting descent: store a subtree size on each node and, at each bit, add the whole subtree that is already guaranteed to fall below the bound instead of walking into it.
- **Maximum Genetic Difference Query (LC 1938)** — the candidate set is a root-to-node path rather than a flat array, so you insert on the way down a DFS and *remove* on the way back up, keeping the trie equal to the current path.

### 📋 The rest — recognise the trigger, then drill

Each card states the question, the phrase that should trigger the structure, and **why**
the trick is correct — enough to attempt the problem unaided, not enough to copy.

#### [211 · Design Add and Search Words Data Structure](https://leetcode.com/problems/design-add-and-search-words-data-structure/) ⭐ — Medium

- **What it asks.** Support `addWord(word)` and `search(word)`, where a `.` in the searched word matches any single letter.
- **Signal.** A word dictionary queried with a pattern rather than a literal — membership, not prefix counting.
- **Approach.** `addWord` is an ordinary trie insert. `search` can no longer be a single descent, because a `.` does not select a child. Recurse instead: on a concrete letter descend that one child; on a `.` try *every* non-null child and succeed if any branch does. This is correct because a trie node represents exactly one prefix regardless of the route taken to it, so "does the rest of the pattern match from here?" is a self-contained subproblem. Code in [Trie variants](#-trie-variants-you-must-recognise).
- **Complexity.** `O(L)` with no dots; `O(N·L)` worst case.
- **Watch out.** A query of all dots visits the whole trie — the wildcard destroys prefix pruning. Saying that out loud is the point of the follow-up.

#### [212 · Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ — Hard

- **What it asks.** Given a character grid and a word list, return every listed word that can be spelled by walking 4-directionally without reusing a cell.
- **Signal.** One grid, *many* target words.
- **Approach.** A separate search per word repeats the same grid walks over and over. Put every word into one trie and walk the grid once, carrying a trie pointer beside the grid position. A branch dies the instant the current prefix has no child, which prunes against the **whole dictionary at once** instead of one word at a time. Store the word itself at its terminal node so a hit is collected without rebuilding the path, then null it out and delete dead leaves so later branches abandon that path immediately.
- **Complexity.** `O(cells · 4^L)`, bounded in practice by the trie's depth.
- **Watch out.** Without the leaf pruning this still times out on adversarial boards.

#### [648 · Replace Words](https://leetcode.com/problems/replace-words/) — Medium

- **What it asks.** Given a list of dictionary roots and a sentence, replace each word by the shortest root that is a prefix of it, leaving it unchanged when no root matches.
- **Signal.** "Root", "shortest prefix from a dictionary", many words against many roots.
- **Approach.** Build a trie of the roots. Walking a sentence word down that trie visits its prefixes in increasing length, so the **first** node with `isEnd == true` is by construction the shortest matching root — stop descending there. That replaces a roots × words comparison with one descent per word.
- **Complexity.** `O(total characters)`.

#### [720 · Longest Word in Dictionary](https://leetcode.com/problems/longest-word-in-dictionary/) — Medium

- **What it asks.** Return the longest word that can be built one character at a time where every intermediate prefix is also in the list; break ties by taking the lexicographically smallest.
- **Signal.** "Every prefix of the answer must itself be a word."
- **Approach.** Insert all words, then search from the root stepping **only** onto children whose `isEnd` is true. The trie turns the buildability rule into structure: a path of `isEnd` nodes *is* a chain of valid words, so an unbuildable word is unreachable rather than something you must test for. Visiting children in `a..z` order makes the first deepest terminal you meet the lexicographic winner, so the tie-break costs nothing extra.
- **Complexity.** `O(total characters)`.

#### [677 · Map Sum Pairs](https://leetcode.com/problems/map-sum-pairs/) — Medium

- **What it asks.** Support `insert(key, value)` and `sum(prefix)`, returning the total of the values of all keys that start with that prefix.
- **Signal.** A prefix query returning an **aggregate** rather than a yes/no.
- **Approach.** Values stored only at terminals force a subtree walk per query. Keep a running total on *every* node instead. On `insert`, look up the key's previous value and add `newValue − oldValue` along the key's path — the delta is what makes re-inserting an existing key correct instead of double-counting it. `sum(prefix)` then reads a single node.
- **Complexity.** `O(L)` per insert and per query.

#### [684 · Redundant Connection](https://leetcode.com/problems/redundant-connection/) ⭐ — Medium

- **What it asks.** An undirected graph is a tree plus one extra edge; return that extra edge, choosing the one latest in the input if several qualify.
- **Signal.** "Remove one edge to make it a tree" — find the edge that closes a cycle.
- **Approach.** Feed the edges to a disjoint set union in input order. `union(a, b)` returns `false` exactly when `a` and `b` already share a root, which means a path between them already exists — so this edge creates a cycle. Because the edges are processed in order, the first `false` is the latest removable edge, which is precisely what the problem asks for.
- **Complexity.** `O(n·α(n))`.

#### [685 · Redundant Connection II](https://leetcode.com/problems/redundant-connection-ii/) — Hard

- **What it asks.** A directed graph was a rooted tree plus one added edge; return an edge whose removal restores a rooted tree.
- **Signal.** The same extra-edge story as 684, but **directed**.
- **Approach.** Direction adds a second failure mode: the extra edge can give a node two parents, create a cycle, or do both. Scan for a node with two incoming edges and record them as `cand1` (earlier) and `cand2` (later). Run DSU over the edges while **skipping `cand2`**. If no cycle appears, the fault was purely the two-parent conflict, so `cand2` is the answer; if a cycle does appear, the culprit is `cand1` when a two-parent node existed, and otherwise the cycle-closing edge itself. Full case analysis in [Union-Find applications](#-union-find-applications--the-pattern-catalogue).
- **Complexity.** `O(n·α(n))`.
- **Watch out.** Guessing one branch is how people fail this. Walk the interviewer through all three scenarios before coding.

#### [721 · Accounts Merge](https://leetcode.com/problems/accounts-merge/) ⭐ — Medium

- **What it asks.** Given accounts of the form `[name, email, email, …]`, merge any accounts sharing at least one email and return each merged account with its emails sorted.
- **Signal.** "Merge records that share an attribute."
- **Approach.** Sharing an email is an equivalence relation — reflexive, symmetric, transitive — which is exactly what DSU represents. Treat each email as a node, union every email in an account with that account's first email, and keep an `email → name` map on the side. Grouping emails by root then yields the merged accounts directly, because two accounts land in the same class precisely when some chain of shared emails connects them.
- **Complexity.** `O(N·K·α)` plus the per-group sort.

#### [990 · Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) — Medium

- **What it asks.** Given equations `a==b` and `a!=b` over single-letter variables, decide whether all of them can hold simultaneously. (Concretely: a set of "these two records are the same person" and "these two are definitely different people" claims — can they all be true at once?)
- **Signal.** Equality constraints that may contradict each other.
- **Approach.** Equality is transitive, so the two kinds of equation must be handled in **two ordered passes**. First union every `==` pair, which builds exactly the equivalence classes the equalities force. Then test every `!=` pair: if both sides share a root, equality has been forced and the inequality is impossible. The order matters — an inequality cannot be judged until every equality is known, because a later `==` could still merge the two sides.
- **Complexity.** `O(n·α(n))`.

#### [305 · Number of Islands II](https://leetcode.com/problems/number-of-islands-ii/) 🔒 — Hard

- **What it asks.** Land cells are added one at a time to an all-water grid; after each addition, report the current island count.
- **Signal.** Connectivity that only **grows**, queried after every change.
- **Approach.** A traversal would rescan the grid after every addition, which is quadratic in the number of additions. DSU updates incrementally instead: converting a cell to land increments `components`, and each *successful* union with an already-land 4-neighbour decrements it again. Since land is never removed, DSU's inability to split a component costs nothing here — this is the workload it is built for.
- **Complexity.** `O(k·α)` for `k` additions.

#### [778 · Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) — Hard

- **What it asks.** Return the lowest water level at which you can travel from the top-left cell to the bottom-right, where a cell becomes passable once the level reaches its elevation.
- **Signal.** A **monotone threshold** plus connectivity.
- **Approach.** Passability never reverses as the level rises, so connectivity only grows — which means you can raise the level once and never re-check. Sort the cells by elevation and union each newly submerged cell with its already-submerged neighbours; the elevation at which the two corners first share a root is the answer. This replaces binary-searching the level and re-running a connectivity check at each guess.
- **Complexity.** `O(n² log n)`, dominated by the sort. Dijkstra on "minimise the maximum elevation along a path" is the equivalent alternative.

#### [399 · Evaluate Division](https://leetcode.com/problems/evaluate-division/) ⭐ — Medium

- **What it asks.** Given equations `a / b = value` and a list of queries `x / y`, return each implied ratio, or `-1.0` when the ratio is not determined.
- **Signal.** Transitive **numeric relations** between named variables, not just grouping.
- **Approach.** Plain DSU answers "same group?", but here you need "how do these two relate?". Store `weight[element] = value(element) / value(parent[element])` and multiply the weights along the path while `find` compresses it, so afterwards `weight[element]` is the ratio of that element to its **root**. Two variables under the same root then answer in one division, `weight[nodeA] / weight[nodeB]`, because the shared root cancels out of the fraction. Different roots mean no chain of equations connects them, so the answer is `-1.0`.
- **Complexity.** `O(q·α)` after the equations are processed.

#### [460 · LFU Cache](https://leetcode.com/problems/lfu-cache/) — Hard

- **What it asks.** Design a fixed-capacity cache that evicts the least-frequently-used key, breaking ties by least-recently-used, with `O(1)` `get` and `put`.
- **Signal.** Eviction by **use count** rather than recency, still in constant time.
- **Approach.** Searching for the minimum count is `O(n)`, so the count must become an index rather than something you look for. Bucket keys by their exact use count, and make each bucket an insertion-ordered set so the oldest key in it is the LRU tie-break winner for free. An access moves a key from bucket `f` to bucket `f+1` in `O(1)`; a separate `minFreq` pointer means eviction reads exactly one bucket. Worked through with a state trace in the [LFU section](#-lru-and-lfu-caches).
- **Complexity.** `O(1)` per operation.

#### [729 · My Calendar I](https://leetcode.com/problems/my-calendar-i/) ⭐ — Medium

- **What it asks.** Book half-open intervals one at a time, accepting a booking only when it does not overlap one already accepted.
- **Signal.** "Does this interval clash?" against a growing set of intervals.
- **Approach.** Only the two nearest bookings can possibly clash, so no scan is needed. Keep a `TreeMap<start, end>` and use `floorKey(start)` and `ceilingKey(start)` to fetch the booking starting just before and just after. The new interval is legal exactly when it begins at or after the earlier booking's end and finishes at or before the later booking's start — every other booking is separated by one of those two.
- **Complexity.** `O(log n)` per booking.
- **Watch out.** `floorKey` and `ceilingKey` return `null` at the ends of the map; guard them before unboxing.

#### [731 · My Calendar II](https://leetcode.com/problems/my-calendar-ii/) — Medium

- **What it asks.** Accept bookings while ensuring no instant is ever covered by three of them.
- **Signal.** "Allow a double booking, reject a triple booking."
- **Approach.** The overlap depth at any instant is the running total of `+1` at each booking's start and `−1` at each booking's end, so store those deltas in a `TreeMap` keyed by time. Tentatively add the new booking's two deltas, sweep the map in key order accumulating the running sum, and undo the deltas if the sum ever reaches 3. Sorted key order is exactly what turns the map into a prefix sum over time.
- **Complexity.** `O(n)` per booking over the stored deltas.

#### [220 · Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/) — Hard

- **What it asks.** Decide whether two distinct indices exist that are within `k` of each other and whose values differ by at most `t`.
- **Signal.** Closeness on **two** axes at once — index *and* value.
- **Approach.** The index constraint is a sliding window of size `k`; the value constraint is a nearest-neighbour query, which hashing cannot answer because hashing destroys order. Keep the window's values in a `TreeSet` and ask for `ceiling(value − t)` — the smallest stored value that is not too far below. If that candidate is also at most `value + t`, a valid pair exists, and if it is not, nothing larger can be either.
- **Complexity.** `O(n log k)`; bucketing values by width `t+1` gives an expected `O(n)` follow-up.
- **Watch out.** Widen to `Long` before computing `value − t` and `value + t`, or the arithmetic overflows at the `Int` extremes.

#### [715 · Range Module](https://leetcode.com/problems/range-module/) — Hard

- **What it asks.** Support adding a numeric range, testing whether a range is fully covered, and removing a range from the tracked set. (Concretely: tracking which minutes of a day are already booked, and answering "is this whole slot busy?")
- **Signal.** Interval bookkeeping where all three operations are required.
- **Approach.** Store only **disjoint merged** intervals in a `TreeMap<start, end>`, maintaining the invariant that no two stored intervals touch or overlap. Locate overlapping neighbours via `floorEntry`/`ceilingEntry`: each operation deletes any fully covered intervals (amortised `O(log n)` because each inserted interval is deleted at most once) and trims or splits at most two boundary intervals (`addRange` merges everything it touches into one entry, `queryRange` succeeds only if a *single* stored interval already spans the request, and `removeRange` can split one enclosing interval into two pieces or trim up to two partially overlapping boundary intervals). The disjoint-merged invariant is what makes the single-interval test sufficient.
- **Complexity.** `O(log n)` amortised per operation.

#### [1483 · Kth Ancestor of a Tree Node](https://leetcode.com/problems/kth-ancestor-of-a-tree-node/) — Hard

- **What it asks.** Given each node's parent, answer many queries for the `k`-th ancestor of a node, returning `-1` when it does not exist.
- **Signal.** Repeated ancestor jumps of arbitrary length.
- **Approach.** Climbing one parent at a time costs `O(steps)` per query. Precompute `ancestor[level][node]`, the `2^level`-th ancestor, from `ancestor[level][node] = ancestor[level-1][ancestor[level-1][node]]` — two half-jumps compose into one full jump. Every `steps` is a sum of distinct powers of two, so a query consumes the set bits of `steps` and takes one table lookup per bit. Filled table and a worked query in [Binary lifting](#-binary-lifting--lca-and-kth-ancestor-in-olog-n).
- **Complexity.** Build `O(n log n)`, query `O(log n)`, space `O(n log n)`.
- **Watch out.** Propagate `-1` the moment a jump falls off the root, or a later lookup indexes with a negative node.

#### [28 · Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) ⭐ — Easy

- **What it asks.** Return the index of the first occurrence of `needle` in `haystack`, or `-1` when it does not occur.
- **Signal.** Plain substring search where the interviewer wants the algorithm rather than `indexOf`.
- **Approach.** Naive matching re-examines text characters after every mismatch. Knuth–Morris–Pratt precomputes `prefixTable[index]`: the length of the longest proper prefix of the pattern that is also a suffix of `pattern[0..index]`. After `matched` characters fail, setting `matched = prefixTable[matched - 1]` is safe because that shorter prefix is *already known* to match the text immediately before the current position — so the text pointer never moves backwards and the scan is linear. Code in [KMP and the prefix function](#-kmp-and-the-prefix-function).
- **Complexity.** `O(n + m)` time, `O(m)` space.

#### [1206 · Design Skiplist](https://leetcode.com/problems/design-skiplist/) — Hard

- **What it asks.** Implement `search`, `add` and `erase` for a multiset of integers without using a built-in sorted structure.
- **Signal.** "Build an ordered set from scratch."
- **Approach.** Stack sorted linked lists on top of each other. Promote each inserted node to the next level with probability ½, so level `j` holds roughly `n / 2^j` nodes and behaves as an express lane skipping about `2^j` nodes per hop. Search moves right until the next node would overshoot the target, then drops a level. Because each level halves the expected remaining distance, the expected cost is `O(log n)` — and unlike a balanced tree there are no rotations to get wrong.
- **Complexity.** `O(log n)` expected per operation.
- **Watch out.** The bound is probabilistic, not worst case. Say "expected `O(log n)`"; claiming a worst-case guarantee is the standard follow-up trap.

**⭐ Must-do core:** Add and Search Word, Word Search II, Redundant Connection,
Accounts Merge, Evaluate Division, My Calendar I, and Implement strStr().

> 💡 **How to use these cards:** read only the **What it asks** bullet, then try to name
> the structure and justify it before uncovering **Signal** and **Approach**. That
> statement → structure reflex is the entire subject of the next chapter.

---

**Read it as one sentence:** *Advanced structures aren't about memorising ten templates — they're about hearing "prefix" and thinking trie, hearing "merge groups" and thinking union-find, hearing "range query with updates" and thinking Fenwick/segment tree, and knowing which ones your target company actually asks so you spend your reps where they pay.*

---

## 📚 References & further reading

**Deep dives**
- [Segment tree (CP-Algorithms)](https://cp-algorithms.com/data_structures/segment_tree.html) — the full range-query / lazy-propagation reference.
- [Fenwick tree (CP-Algorithms)](https://cp-algorithms.com/data_structures/fenwick.html) — the terse BIT and its `lowbit` trick.
- [Disjoint set union (CP-Algorithms)](https://cp-algorithms.com/data_structures/disjoint_set_union.html) — union-by-rank + path compression and the α(n) bound.
- [Sparse table (CP-Algorithms)](https://cp-algorithms.com/data_structures/sparse-table.html) — O(1) idempotent range queries and binary lifting.
- [Aho–Corasick (CP-Algorithms)](https://cp-algorithms.com/string/aho_corasick.html) — multi-pattern matching on a trie of failure links.

**Visualise it**
- [VisuAlgo · Segment tree](https://visualgo.net/en/segmenttree) — range query and point update animated.
- [VisuAlgo · Union-Find (UFDS)](https://visualgo.net/en/ufds) — watch path compression flatten the forest.
- [USFCA · Trie](https://www.cs.usfca.edu/~galles/visualization/Trie.html) — prefix insertion and lookup.

**Reference**
- [Bloom filter (Wikipedia)](https://en.wikipedia.org/wiki/Bloom_filter) — the probabilistic membership structure and its false-positive math.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 28 | [Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) | [AlgoMonster #28](https://algo.monster/liteproblems/28) | Easy | ⭐ Drill & KMP section — linear-time substring search via the KMP `prefixTable` |
| 146 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | [AlgoMonster #146](https://algo.monster/liteproblems/146) | Medium | ⭐ 🧩 Worked — `HashMap` + sentinel doubly linked list for `O(1)` LRU `get`/`put` |
| 208 | [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) | [AlgoMonster #208](https://algo.monster/liteproblems/208) | Medium | ⭐ 🧩 Worked — 26-way prefix trie supporting `insert`, `search`, and `startsWith` |
| 211 | [Design Add and Search Words Data Structure](https://leetcode.com/problems/design-add-and-search-words-data-structure/) | [AlgoMonster #211](https://algo.monster/liteproblems/211) | Medium | ⭐ Drill & Trie variant — DFS branching across all non-null children on `.` wildcards |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | [AlgoMonster #212](https://algo.monster/liteproblems/212) | Hard | ⭐ Drill & Trie variant — shared dictionary trie pruning a single 4-directional grid DFS |
| 214 | [Shortest Palindrome](https://leetcode.com/problems/shortest-palindrome/) | [AlgoMonster #214](https://algo.monster/liteproblems/214) | Hard | KMP disguised problem — prefix function on `s + "#" + reverse(s)` for longest palindromic prefix |
| 220 | [Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/) | [AlgoMonster #220](https://algo.monster/liteproblems/220) | Hard | Drill & ordered-JVM section — sliding `TreeSet<Long>` window queried with `ceiling(v - t)` |
| 236 | [Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) | [AlgoMonster #236](https://algo.monster/liteproblems/236) | Medium | Binary-lifting contrast — repeated LCA / ancestor queries upgraded to `O(log n)` jumps |
| 261 | [Graph Valid Tree](https://leetcode.com/problems/graph-valid-tree/) 🔒 | [AlgoMonster #261](https://algo.monster/liteproblems/261) | Medium | Variant of 547 — `n - 1` edge check plus Union-Find confirming zero redundant unions |
| 305 | [Number of Islands II](https://leetcode.com/problems/number-of-islands-ii/) 🔒 | [AlgoMonster #305](https://algo.monster/liteproblems/305) | Hard | Drill & DSU application — online island count as land cells arrive incrementally |
| 307 | [Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/) | [AlgoMonster #307](https://algo.monster/liteproblems/307) | Medium | ⭐ 🧩 Worked — mutable range-sum queries and point updates via segment tree or Fenwick tree |
| 308 | [Range Sum Query 2D - Mutable](https://leetcode.com/problems/range-sum-query-2d-mutable/) 🔒 | [AlgoMonster #308](https://algo.monster/liteproblems/308) | Medium | Fenwick section & Variant of 307 — 2-D nested Fenwick tree in `O(log m · log n)` per update/query |
| 315 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | [AlgoMonster #315](https://algo.monster/liteproblems/315) | Hard | ⭐ 🧩 Worked — coordinate compression + right-to-left Fenwick frequency sweep |
| 323 | [Number of Connected Components in an Undirected Graph](https://leetcode.com/problems/number-of-connected-components-in-an-undirected-graph/) 🔒 | [AlgoMonster #323](https://algo.monster/liteproblems/323) | Medium | Variant of 547 — Union-Find component counting over an explicit edge list in `O(E · α(n))` |
| 327 | [Count of Range Sum](https://leetcode.com/problems/count-of-range-sum/) | [AlgoMonster #327](https://algo.monster/liteproblems/327) | Hard | Variant of 315 — Fenwick prefix-count sweep over coordinate-compressed prefix sums |
| 352 | [Data Stream as Disjoint Intervals](https://leetcode.com/problems/data-stream-as-disjoint-intervals/) | [AlgoMonster #352](https://algo.monster/liteproblems/352) | Hard | Ordered-JVM application — `TreeMap<start, end>` merging adjacent disjoint intervals on stream inserts |
| 399 | [Evaluate Division](https://leetcode.com/problems/evaluate-division/) | [AlgoMonster #399](https://algo.monster/liteproblems/399) | Medium | ⭐ Drill & weighted DSU section — path-compressed ratio weights `value(x) / value(root)` |
| 421 | [Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/) | [AlgoMonster #421](https://algo.monster/liteproblems/421) | Medium | ⭐ 🧩 Worked — 32-level binary trie greedily walking opposite bits from MSB to LSB |
| 459 | [Repeated Substring Pattern](https://leetcode.com/problems/repeated-substring-pattern/) | [AlgoMonster #459](https://algo.monster/liteproblems/459) | Easy | KMP disguised problem — string periodicity check `n % (n - prefixTable.last()) == 0` |
| 460 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) | [AlgoMonster #460](https://algo.monster/liteproblems/460) | Hard | Drill & LFU section — `O(1)` frequency buckets of `LinkedHashSet`s with a `minFreq` pointer |
| 493 | [Reverse Pairs](https://leetcode.com/problems/reverse-pairs/) | [AlgoMonster #493](https://algo.monster/liteproblems/493) | Hard | Variant of 315 — Fenwick inversion sweep compressing both `nums[i]` and `2L * nums[i]` |
| 547 | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | [AlgoMonster #547](https://algo.monster/liteproblems/547) | Medium | ⭐ 🧩 Worked — canonical Union-Find connected-component count over an adjacency matrix |
| 642 | [Design Search Autocomplete System](https://leetcode.com/problems/design-search-autocomplete-system/) 🔒 | [AlgoMonster #642](https://algo.monster/liteproblems/642) | Hard | Trie variant — terminal hotness counts combined with top-3 completion lookup |
| 648 | [Replace Words](https://leetcode.com/problems/replace-words/) | [AlgoMonster #648](https://algo.monster/liteproblems/648) | Medium | Drill & Trie variant — stop at the first terminal root encountered along each word's descent |
| 677 | [Map Sum Pairs](https://leetcode.com/problems/map-sum-pairs/) | [AlgoMonster #677](https://algo.monster/liteproblems/677) | Medium | Drill & Trie variant — store prefix value sums on every node using `newVal - oldVal` deltas |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | [AlgoMonster #684](https://algo.monster/liteproblems/684) | Medium | ⭐ Drill & DSU application — first undirected edge whose `union` returns `false` closes the cycle |
| 685 | [Redundant Connection II](https://leetcode.com/problems/redundant-connection-ii/) | [AlgoMonster #685](https://algo.monster/liteproblems/685) | Hard | Drill & DSU application — two-candidate incoming-edge case analysis + DSU cycle check |
| 699 | [Falling Squares](https://leetcode.com/problems/falling-squares/) | [AlgoMonster #699](https://algo.monster/liteproblems/699) | Hard | Segment-tree stretch mention — range-max query + range-assign update over compressed coordinates |
| 715 | [Range Module](https://leetcode.com/problems/range-module/) | [AlgoMonster #715](https://algo.monster/liteproblems/715) | Hard | Drill — `TreeMap` of disjoint merged intervals deleting covered spans and trimming/splitting ends |
| 720 | [Longest Word in Dictionary](https://leetcode.com/problems/longest-word-in-dictionary/) | [AlgoMonster #720](https://algo.monster/liteproblems/720) | Medium | Drill & Trie variant — traverse only `isEnd` trie edges to find the deepest buildable word |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | [AlgoMonster #721](https://algo.monster/liteproblems/721) | Medium | ⭐ Drill & DSU application — union emails within each account to form equivalence classes |
| 729 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | [AlgoMonster #729](https://algo.monster/liteproblems/729) | Medium | ⭐ Drill & ordered-JVM section — `TreeMap` `floorKey`/`ceilingKey` neighbour overlap check |
| 731 | [My Calendar II](https://leetcode.com/problems/my-calendar-ii/) | [AlgoMonster #731](https://algo.monster/liteproblems/731) | Medium | Drill & ordered-JVM section — `TreeMap` `+1`/`-1` boundary sweep rejecting depth `3` |
| 732 | [My Calendar III](https://leetcode.com/problems/my-calendar-iii/) | [AlgoMonster #732](https://algo.monster/liteproblems/732) | Hard | Ordered-JVM section & Variant of 307 — `TreeMap` boundary-delta sweep tracking max active overlap |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | [AlgoMonster #778](https://algo.monster/liteproblems/778) | Hard | Drill & DSU application — sort cells by elevation and union until corners connect |
| 855 | [Exam Room](https://leetcode.com/problems/exam-room/) | [AlgoMonster #855](https://algo.monster/liteproblems/855) | Medium | Ordered-JVM application — `TreeSet` of occupied seats scanning adjacent gaps in `seat()` |
| 886 | [Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) | [AlgoMonster #886](https://algo.monster/liteproblems/886) | Medium | Weighted DSU application — parity-2 Union-Find detecting odd-cycle conflicts |
| 947 | [Most Stones Removed with Same Row or Column](https://leetcode.com/problems/most-stones-removed-with-same-row-or-column/) | [AlgoMonster #947](https://algo.monster/liteproblems/947) | Medium | DSU application — union stones sharing row or column; removable count is `stones - components` |
| 990 | [Satisfiability of Equality Equations](https://leetcode.com/problems/satisfiability-of-equality-equations/) | [AlgoMonster #990](https://algo.monster/liteproblems/990) | Medium | Drill & DSU application — two-pass equivalence check (`==` unions first, then `!=` queries) |
| 1044 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | [AlgoMonster #1044](https://algo.monster/liteproblems/1044) | Hard | Rabin–Karp application — binary search duplicate length + rolling-hash collision check |
| 1101 | [The Earliest Moment When Everyone Become Friends](https://leetcode.com/problems/the-earliest-moment-when-everyone-become-friends/) 🔒 | [AlgoMonster #1101](https://algo.monster/liteproblems/1101) | Medium | DSU application — sort friendship logs by timestamp and union until `components == 1` |
| 1135 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) 🔒 | [AlgoMonster #1135](https://algo.monster/liteproblems/1135) | Medium | DSU / Kruskal application — sort edges by cost and union distinct components for MST |
| 1206 | [Design Skiplist](https://leetcode.com/problems/design-skiplist/) | [AlgoMonster #1206](https://algo.monster/liteproblems/1206) | Hard | Drill & skip-list section — multi-level sorted linked lists with randomised promotion |
| 1392 | [Longest Happy Prefix](https://leetcode.com/problems/longest-happy-prefix/) | [AlgoMonster #1392](https://algo.monster/liteproblems/1392) | Hard | KMP disguised problem — longest proper prefix-suffix read directly from `prefixTable.last()` |
| 1483 | [Kth Ancestor of a Tree Node](https://leetcode.com/problems/kth-ancestor-of-a-tree-node/) | [AlgoMonster #1483](https://algo.monster/liteproblems/1483) | Hard | Drill & binary-lifting section — `ancestor[level][node]` power-of-two jump table |
| 1584 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | [AlgoMonster #1584](https://algo.monster/liteproblems/1584) | Medium | DSU / Kruskal application — MST over point pairs using Union-Find cycle rejection |
| 1649 | [Create Sorted Array through Instructions](https://leetcode.com/problems/create-sorted-array-through-instructions/) | [AlgoMonster #1649](https://algo.monster/liteproblems/1649) | Hard | Variant of 315 — two Fenwick queries (`smaller` and `larger`) per online insertion |
| 1707 | [Maximum XOR With an Element From Array](https://leetcode.com/problems/maximum-xor-with-an-element-from-array/) | [AlgoMonster #1707](https://algo.monster/liteproblems/1707) | Hard | Variant of 421 — offline sort queries and array by ceiling `m` before binary-trie queries |
| 1803 | [Count Pairs With XOR in a Range](https://leetcode.com/problems/count-pairs-with-xor-in-a-range/) | [AlgoMonster #1803](https://algo.monster/liteproblems/1803) | Hard | Variant of 421 — binary-trie counting descent storing subtree sizes |
| 1804 | [Implement Trie II (Prefix Tree)](https://leetcode.com/problems/implement-trie-ii-prefix-tree/) 🔒 | [AlgoMonster #1804](https://algo.monster/liteproblems/1804) | Medium | Variant of 208 — `passCount` and `endCount` per trie node for exact and prefix counts |
| 1938 | [Maximum Genetic Difference Query](https://leetcode.com/problems/maximum-genetic-difference-query/) | [AlgoMonster #1938](https://algo.monster/liteproblems/1938) | Hard | Variant of 421 — DFS with binary-trie insert on entry and delete on exit along root paths |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [19 · Math and Number Theory](19-math-and-number-theory.md) | [README](README.md) | [21 · Pattern Recognition](21-pattern-recognition.md) |
