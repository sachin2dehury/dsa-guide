# 20 · Advanced Data Structures

> The structures in this chapter are the ones that separate "I can pass the phone screen" from "I can survive the hard on-site." Each one exists because a naive array or hash map is too slow for a specific access pattern — and each one has a signature giveaway in the problem statement that tells you to reach for it.

**In this chapter:**

- [🧭 Decode Before Choosing](#-decode-an-advanced-data-structure-question-before-naming-a-structure)
- [⚖️ Four Explicit Decisions](#-four-decisions-that-should-be-explicit)
- [🌳 Trie (Prefix Tree)](#-trie-prefix-tree)
- [🔗 Union-Find (Disjoint Set Union)](#-union-find-disjoint-set-union)
- [🌲 Segment Tree](#-segment-tree)
- [🎋 Fenwick Tree (Binary Indexed Tree)](#-fenwick-tree-binary-indexed-tree)
- [⚡ Sparse Table and Binary Lifting](#-sparse-table-and-binary-lifting)
- [🗄️ LRU and LFU Caches](#-lru-and-lfu-caches)
- [🧭 Ordered Structures on the JVM](#-ordered-structures-on-the-jvm)
- [🪜 Skip List and Balanced BSTs](#-skip-list-and-balanced-bsts)
- [🎲 Probabilistic Structures](#-probabilistic-structures)
- [🔤 String-Matching Structures](#-string-matching-structures)
- [🗺️ What to Learn, in What Order, for Which Company](#-what-to-learn-in-what-order-for-which-company)
- [📋 Problem Set — Advanced Data Structures](#-problem-set--advanced-data-structures)

Every section below follows the same beginner contract: **the problem it solves, a tiny example, the state it stores, why that state is enough, legal use, operation costs, a common alternative, and the failure mode to remember.** Implementation topics also include a diagram and Kotlin template. Awareness-only topics may link to their teaching chapter instead of repeating a full derivation. Each structure also gets a blunt **"is this worth learning for my target company?"** line, because your time is finite.

## 🧭 Decode an advanced-data-structure question before naming a structure

Do not start from a favourite template. Fill this six-row card from the prompt, then choose the *smallest* structure whose guarantees cover the workload.

| Decoder field | What to write down | Advanced-structure interpretation |
|---|---|---|
| **What is given / asked?** | Data shape, operations, and required return value | Words and prefixes? Edges and connectivity? Mutable ranges? Text and a pattern? |
| **Constraints / guarantees** | `n`, query count, alphabet, static vs mutable, online vs offline, exact vs probabilistic | `10^5` mixed operations usually needs `O(log n)` or better; lowercase letters permit 26-child trie nodes; static data permits preprocessing |
| **Extracted signals** | Repeated work in the brute force | Repeated prefix scans, repeated graph traversals, repeated range aggregation, or repeated character comparisons |
| **Legal tools** | Candidate plus the precondition that makes it sound | Trie for prefix navigation; DSU only when connectivity grows; sparse table only for static idempotent queries; rolling hash only with collision handling |
| **Target complexity** | Budget per build, update, and query | State it as a workload: for example, build `O(n log n)`, then each of `q` queries `O(1)` |
| **Next diagnostic move** | One test that separates the remaining candidates | Ask “updates?”, “need prefix enumeration or exact membership?”, “must return the path?”, “one pattern or many?”, “can collisions be tolerated?” |

```mermaid
flowchart TD
    A["Write the operations,<br/>not the topic name"] --> B{"What repeats?"}
    B -->|"prefix navigation"| C["Trie or HashMap"]
    B -->|"connectivity after merges"| D["DSU or graph traversal"]
    B -->|"range query"| E["Fenwick, segment tree,<br/>sparse table, or prefix sums"]
    B -->|"pattern/text comparison"| F["KMP, Z, or rolling hash"]
    C --> G["Check the legality condition"]
    D --> G
    E --> G
    F --> G
    G --> H["Choose the simplest legal tool<br/>that meets the complexity budget"]
```

## ⚖ Four decisions that should be explicit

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

State trace on `[5,2,7,3]`:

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
| KMP | matched length `j`: `1,2,3` at text index 2; after reporting/fallback, the border lets matching continue | starts `0` and `2` |
| Z | build `aba#ababa`; positions whose `z` value reaches `3` identify aligned copies | combined-string positions `4` and `6` → text starts `0` and `2` |
| Rolling hash | compare the pattern hash with windows `aba`, `bab`, `aba`; verify characters when hashes agree | windows starting `0` and `2` |

---

## 🌳 Trie (Prefix Tree)

**In one line.** A tree where each edge is one character, so every path from the root spells a prefix, and shared prefixes are stored exactly once.

**🌍 Real-world analogy.** A phone contact list that autocompletes. Type `An` and it narrows to `Ana, Andrew, Anthony` — it never rescans every contact, it just walks down the `A → n` branch it already built. A trie is that branch structure made explicit.

**🧠 Why it works.** The load-bearing invariant: **the node you reach after consuming characters `c₀c₁…cₖ` represents exactly the set of stored words that begin with that prefix, and nothing else.** Because each character deterministically selects one child, looking up a word of length `L` is `L` pointer hops — *independent of how many words are in the trie*. That is the entire point, so say it out loud in an interview:

> ⚠️ **The complexity of a trie is in terms of the word length `L`, not the dictionary size `N`.** `insert`, `search`, and `startsWith` are all `O(L)`. A hash set also gives `O(L)` membership (you must hash all `L` characters), but it *cannot* answer "how many stored words start with `an`" without scanning everything. The trie answers prefix questions for free — that is why it is not just a slower hash set.

**The diagram.** A trie holding `["cat", "car", "card", "dog"]`. Nodes marked `*` are word terminals.

```mermaid
graph TD
    root(("root"))
    root --> c["c"]
    root --> d["d"]
    c --> a1["a"]
    a1 --> t["t #42;"]
    a1 --> r["r #42;"]
    r --> d1["d #42;"]
    d --> o["o"]
    o --> g["g #42;"]
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `root` | Empty prefix — the entry point, holds no character itself |
| Edge `root → c` | The character `c`; following it means "words starting with c" |
| Node `a` under `c` | The prefix `ca` — shared by `cat`, `car`, `card` (stored once) |
| `#42;` marker (`*`) | `isEnd = true` — a complete word ends here |
| `t *` and `r *` siblings | `cat` and `car` diverge at the third character |
| `d *` under `r *` | `car` is a prefix of `card`; both are valid words on one path |

**Kotlin template — node design matters.** You have two choices for the children map, and interviewers will ask which you picked and why.

```kotlin
// Option A: fixed array — fastest, assumes a known small alphabet (lowercase a-z)
class TrieNode {
    val children = arrayOfNulls<TrieNode>(26)   // index = c - 'a'
    var isEnd = false
    var word: String? = null                    // optional payload for Word Search II
}

class Trie {
    private val root = TrieNode()

    fun insert(word: String) {
        var node = root
        for (ch in word) {
            val i = ch - 'a'
            if (node.children[i] == null) node.children[i] = TrieNode()
            node = node.children[i]!!
        }
        node.isEnd = true                        // mark terminal ONLY at the end
    }

    fun search(word: String): Boolean {
        val node = walk(word) ?: return false
        return node.isEnd                        // prefix present AND is a full word
    }

    fun startsWith(prefix: String): Boolean = walk(prefix) != null

    private fun walk(s: String): TrieNode? {     // shared descent for search/startsWith
        var node = root
        for (ch in s) {
            val nxt = node.children[ch - 'a'] ?: return null
            node = nxt
        }
        return node
    }
}
```

```kotlin
// Option B: hash map — flexible alphabet (unicode, mixed case, huge charset)
class TrieNode {
    val children = HashMap<Char, TrieNode>()
    var isEnd = false
}
// children.getOrPut(ch) { TrieNode() } to insert; children[ch] to descend
```

**Array vs HashMap children — the decision table:**

| Aspect | `Array(26)` | `HashMap<Char, TrieNode>` |
|---|---|---|
| Child lookup | `O(1)`, no hashing, cache-friendly | `O(1)` expected, hashing + boxing overhead |
| Memory per node | 26 references *always* (≈208 bytes on 64-bit), even for one child | Only allocated children, but map overhead per entry |
| Sparse tries (few children/node) | Wasteful — mostly nulls | Compact |
| Large/unknown alphabet | Impossible or huge arrays | Natural fit |
| Interview default | ✅ Lowercase-only problems (most LC) | ✅ When charset is unknown or huge |

> 💡 **Say this:** "I'll use a 26-slot array because the constraints say lowercase English letters, so lookups are branch-free and it fits on the whiteboard. If the alphabet were unicode I'd switch to a `HashMap` to avoid a 65k-wide array per node."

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
- **Not null-checking descent** — a missing child means "absent," return early; do not NPE.
- **Deleting words** — you must not orphan shared prefixes; either keep a `passCount` per node or leave a tombstone (`isEnd = false`). Naive subtree removal corrupts other words.

**🎤 How interviewers probe it.**

- *"Array or hash children — defend your choice."* (**Amazon, Microsoft**) — answer with the alphabet-size / sparsity trade-off above.
- *"Add a wildcard `.` that matches any letter."* (**Meta**, LC 211) — now `search` becomes a DFS that branches over all children on a `.`.
- *"Support delete."* — introduce a reference count so shared prefixes survive.
- *"The dictionary has 10⁶ words but queries are short — what dominates?"* — memory (node count), not query time; motivates a compressed trie / radix tree.

**Is this worth learning for my target company?** **Yes, universally.** Trie is a top-tier must-know: it appears at **Google, Meta, Amazon, Microsoft** regularly (autocomplete, word search, XOR problems), it is cheap to learn, and the binary-trie variant unlocks a whole class of bit problems. If you learn only one structure in this chapter, learn this one.

### 🌳 Trie variants you must recognise

The base trie is a spine. These variants are the same spine with one twist each — interviewers love them because they test whether you *understand* the structure or just memorised `insert`.

**Wildcard search — `WordDictionary` (LC 211).** `addWord` is a normal insert. `search` may contain `.`, which matches any single letter, so search becomes a **DFS**: on a concrete letter, descend one child; on `.`, recurse into *every* non-null child.

```kotlin
class WordDictionary {
    private val root = TrieNode()
    fun addWord(word: String) {
        var node = root
        for (ch in word) {
            val i = ch - 'a'
            if (node.children[i] == null) node.children[i] = TrieNode()
            node = node.children[i]!!
        }
        node.isEnd = true
    }

    fun search(word: String): Boolean = dfs(word, 0, root)

    private fun dfs(word: String, i: Int, node: TrieNode): Boolean {
        if (i == word.length) return node.isEnd
        val ch = word[i]
        if (ch == '.') {                                   // wildcard: try every child
            for (child in node.children) {
                if (child != null && dfs(word, i + 1, child)) return true
            }
            return false
        }
        val nxt = node.children[ch - 'a'] ?: return false  // concrete letter: one path
        return dfs(word, i + 1, nxt)
    }
}
```

> ⚠️ A query of all dots on a trie of `N` words costs `O(N · L)` worst case — the wildcard defeats the prefix pruning. Mention this; it is the point of the follow-up.

**Word Search II (LC 212) — trie + grid backtracking.** You are given a grid and *many* words. Testing each word with its own DFS is `O(words × cells × 4^L)`. Instead, **put all words into one trie and DFS the grid once**, advancing a trie pointer alongside the grid position; a branch dies the instant the current prefix is absent from the trie. Two optimisations turn this from "times out" to "accepted":

1. **Store the whole word at its terminal node** (instead of a boolean) so you can add it to the result without reconstructing the path.
2. **Null out the terminal after collecting a word, and prune dead leaf nodes** — once a word is found and its node has no children, remove it so later DFS branches abandon that path immediately.

```kotlin
fun buildWordTrie(words: Array<String>): TrieNode {
    val root = TrieNode()
    for (word in words) {
        var node = root
        for (ch in word) {
            val i = ch - 'a'
            if (node.children[i] == null) node.children[i] = TrieNode()
            node = node.children[i]!!
        }
        node.isEnd = true
        node.word = word
    }
    return root
}

fun findWords(board: Array<CharArray>, words: Array<String>): List<String> {
    if (board.isEmpty() || board[0].isEmpty()) return emptyList()
    val root = buildWordTrie(words)                // word payload lives at terminals
    val res = mutableListOf<String>()
    val m = board.size; val n = board[0].size
    fun dfs(r: Int, c: Int, node: TrieNode) {
        val ch = board[r][c]
        if (ch == '#') return                       // already on the current path
        val nxt = node.children[ch - 'a'] ?: return // prefix not in trie -> prune
        nxt.word?.let { res.add(it); nxt.word = null }   // collect once, then clear
        board[r][c] = '#'                           // mark visited
        if (r > 0) dfs(r - 1, c, nxt)
        if (r + 1 < m) dfs(r + 1, c, nxt)
        if (c > 0) dfs(r, c - 1, nxt)
        if (c + 1 < n) dfs(r, c + 1, nxt)
        board[r][c] = ch                            // restore (backtrack)
        if (nxt.word == null && nxt.children.all { it == null }) {
            node.children[ch - 'a'] = null          // dead prefix: prune permanently
        }
    }
    for (r in 0 until m) for (c in 0 until n) dfs(r, c, root)
    return res
}
```

**Replace Words (LC 648).** Build a trie of the dictionary *roots*; for each word in the sentence, walk the trie and replace the word with the **shortest root that is a prefix** (stop at the first `isEnd` you hit during descent). `O(total characters)`.

**Longest Word in Dictionary (LC 720).** A word is *buildable* only if **every prefix of it is also a word.** Insert all words, then DFS/BFS from the root following only `isEnd` children; the deepest reachable terminal (ties broken lexicographically) is the answer. The trie makes the "every prefix present" test structural — you literally can only step onto nodes that are words.

**Design Search Autocomplete (LC 642, premium).** A trie where each terminal stores a **frequency/hot-degree**. On each typed character you descend, then collect the **top-3 completions** in the current subtree (a small heap over the subtree's terminals, or cached top-3 per node). Typing `#` commits the sentence and bumps its count. This is a design-round favourite because it forces you to combine trie descent with a bounded heap.

**Map Sum Pairs (LC 677).** `insert(key, val)` then `sum(prefix)` = total of all
values whose key starts with `prefix`. Storing values only at terminals makes a
query `O(L + subtree size)`. For `O(L)` insert and query, keep the previous value
of every full key and add `newValue - oldValue` to a running `prefixSum` at each
node along that key's path.

### 🔢 Binary trie — maximum XOR of two numbers (LC 421)

**In one line.** Store each integer as its 32-bit path (MSB→LSB) in a trie with two children per node (`0` and `1`); then for any query number you can **greedily walk toward the opposite bit** to maximise XOR.

**🧠 Why the greedy walk is correct.** XOR of two numbers is maximised by making the **highest** bit differ, then the next, and so on — because one high bit outweighs all lower bits combined (`2^k > 2^k − 1`). At each level you *want* the child whose bit is the opposite of your current bit; if it exists, take it and set that result bit to 1; otherwise you are forced into the same-bit child and that result bit is 0. Greedy is optimal precisely because of positional weight — there is never a reason to sacrifice a higher bit for a lower one.

```mermaid
graph TD
    R(("root"))
    R -->|"bit 1 = 0"| A0["0"]
    R -->|"bit 1 = 1"| A1["1"]
    A1 -->|"want opposite of query bit"| B["greedy: prefer the 1-vs-0 split"]
    A0 --> C["fall back if opposite child absent"]
```

```kotlin
class BinaryTrie {
    private val child = arrayOfNulls<BinaryTrie>(2)   // child[0], child[1]

    fun insert(num: Int) {
        var node = this
        for (b in 31 downTo 0) {
            val bit = (num ushr b) and 1
            if (node.child[bit] == null) node.child[bit] = BinaryTrie()
            node = node.child[bit]!!
        }
    }

    fun maxXor(num: Int): Int {                       // best XOR of num with any inserted value
        var node = this; var best = 0
        for (b in 31 downTo 0) {
            val bit = (num ushr b) and 1
            val want = bit xor 1                       // we WANT the opposite bit
            if (node.child[want] != null) {
                best = best or (1 shl b)              // opposite exists -> this bit contributes
                node = node.child[want]!!
            } else {
                node = node.child[bit]!!              // forced into same bit -> contributes 0
            }
        }
        return best
    }
}

fun findMaximumXOR(nums: IntArray): Int {
    val trie = BinaryTrie()
    var ans = 0
    for (x in nums) { trie.insert(x); ans = maxOf(ans, trie.maxXor(x)) }
    return ans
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

---
## 🔗 Union-Find (Disjoint Set Union)

**In one line.** A structure that maintains a partition of `n` elements into disjoint sets and answers "are `a` and `b` in the same set?" plus "merge the sets of `a` and `b`" in near-constant time.

**🌍 Real-world analogy.** Merging friend groups at a party. Everyone starts alone. Each time two people shake hands, their whole groups fuse. To check if two people are already in the same group, you follow each person to their group's self-appointed "representative" and see if it's the same one. You never re-poll everybody — you just chase representatives.

**🧠 Why it works.** Model the partition as a **forest of trees**: each element points at a parent, and the **root of a tree is that set's representative**. Two invariants make it fast:

- **Path compression** — during `find`, re-point every node you pass **directly at the root**, so future queries on those nodes are one hop. The tree flattens itself as a side effect of being queried.
- **Union by rank/size** — always attach the **smaller/shorter** tree under the **larger/taller** one, so trees never get needlessly deep.

Individually each trick gives `O(log n)`. **Combined, they give `O(α(n))` amortised per operation**, where `α` is the *inverse Ackermann function*.

> 💡 **State this honestly, don't fake a proof.** "α(n) grows so slowly that it is below 5 for any `n` that fits in the universe, so we treat it as effectively constant. The full amortised proof (Tarjan) is not something I'd reproduce on a whiteboard, but the intuition is that compression pays down future work faster than union can rebuild depth." Interviewers respect the honesty far more than a hand-waved 'it's O(1) because compression'.

**The diagram.** Left: a tall chain before compression. Right: after `find(3)` compresses the path, every node points straight at the root.

```mermaid
graph TD
    subgraph "Before find #40;3#41;"
        a0["0 root"] --> a1["1"]
        a1 --> a2["2"]
        a2 --> a3["3"]
    end
    subgraph "After find #40;3#41; compresses"
        b0["0 root"]
        b0 --> b1["1"]
        b0 --> b2["2"]
        b0 --> b3["3"]
    end
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `0 root` | The representative of the set — `parent[0] == 0` |
| Chain `0 → 1 → 2 → 3` | A degenerate deep tree — `find(3)` would take 3 hops |
| After compression | Every visited node re-pointed at the root — next `find` is 1 hop |
| Two separate subgraphs | The *same* set before and after a query flattened it |

**Kotlin template — the one you write from memory.**

```kotlin
class UnionFind(n: Int) {
    private val parent = IntArray(n) { it }   // each element starts as its own root
    private val size = IntArray(n) { 1 }      // size[root] = number of nodes in that tree
    var components = n                        // live count of disjoint sets
        private set

    fun find(x: Int): Int {                   // path HALVING: iterative, no recursion depth risk
        var r = x
        while (parent[r] != r) {
            parent[r] = parent[parent[r]]     // point at grandparent -> halves the path
            r = parent[r]
        }
        return r
    }

    fun union(a: Int, b: Int): Boolean {
        val ra = find(a); val rb = find(b)
        if (ra == rb) return false            // already together -> no merge (useful signal!)
        val (big, small) = if (size[ra] >= size[rb]) ra to rb else rb to ra
        parent[small] = big                   // union by SIZE: small hangs under big
        size[big] += size[small]
        components--                           // one fewer disjoint set
        return true
    }

    fun connected(a: Int, b: Int): Boolean = find(a) == find(b)
    fun componentSize(x: Int): Int = size[find(x)]
}
```

> 💡 **Path halving vs full path compression.** Halving (`parent[r] = parent[parent[r]]`) is iterative, allocation-free, avoids recursion-stack overflow on adversarial inputs, and is asymptotically identical to full compression. Prefer it on a whiteboard. **`union` returning `false` when already connected is not decoration** — for cycle-detection problems (redundant connection) that return value *is* the answer.

**⏱️ Complexity.**

| Operation | Time | Notes |
|---|---|---|
| `find` / `union` / `connected` | `O(α(n))` amortised | ≈ `O(1)`; α(n) < 5 for all practical `n` |
| Build (`n` singletons) | `O(n)` | two int arrays |
| Space | `O(n)` | `parent` + `size` |

**🎯 How to recognise it.** Union-Find is the answer when the problem is about **dynamic connectivity, grouping, or merging** and you keep asking *"are these two already in the same group?"*: **"connected components", "provinces", "merge accounts", "number of groups", "detect a cycle in an undirected graph", "friend circles", "is it one connected piece"**. Signal words: **connected, groups, merge, redundant edge, equivalence.** If edges only ever get *added* (never removed), Union-Find usually beats re-running DFS.

**🐛 Bugs & edge cases.**

- **Forgetting to union roots, not elements** — `parent[find(a)] = find(b)`, never `parent[a] = b`. Unioning raw elements corrupts the forest.
- **Recursive `find` stack overflow** — a pathological chain plus recursion blows the stack; use iterative halving.
- **Off-by-one on grid problems** — mapping `(r, c)` to `r * cols + c`; get the width right.
- **Counting components wrong** — decrement only on a *successful* union (`ra != rb`).
- **Union without rank/size** — degrades to `O(n)` chains; both heuristics matter for the bound.

**🎤 How interviewers probe it.**

- *"Why is it α(n) and not O(1) exactly?"* (**Google**) — answer with the amortisation intuition above; do not claim a false O(1).
- *"Detect the redundant edge."* (**Amazon**, LC 684) — the first `union` that returns `false` is the cycle-closing edge.
- *"Now the graph is directed."* (LC 685) — genuinely harder; see the two-candidate-edge analysis below.
- *"Support deletion / rollback."* — plain DSU can't delete; you need union-by-size **with a rollback stack** (no path compression) for offline / segment-tree-on-time problems. Mention it exists.

**Is this worth learning for my target company?** **Yes — tier-1 must-know, alongside Trie.** DSU shows up constantly at **Amazon, Google, Meta, Microsoft** (provinces, accounts merge, redundant connection, islands). It is small to memorise, the template above is reusable verbatim, and it is the *correct* tool for a whole family of problems where people reach for a clumsy DFS. Learn it cold.

### 🔗 Union-Find applications — the pattern catalogue

Most DSU problems are the template above plus a **mapping** from the problem's objects to integers. Here is the catalogue, easy to hard.

**Number of Provinces (LC 547).** An adjacency matrix; `union(i, j)` whenever `isConnected[i][j] == 1`. Answer is `components`. The canonical "count connected components" problem.

**Redundant Connection (LC 684, undirected).** Add edges one by one; the **first edge whose `union` returns `false`** connects two already-connected nodes — it closes a cycle and is the answer. This is DSU's cycle-detection superpower in one line.

**Redundant Connection II (LC 685, directed) — the genuinely tricky one.** In a directed graph that was a rooted tree plus one extra edge, the added edge causes **either** a node with two parents, **or** a cycle, **or both**. The trick is a **two-candidate** analysis:

1. Scan for a node with **two incoming edges**. If found, record the two candidate edges `cand1` (earlier) and `cand2` (later).
2. Run DSU over the edges, **skipping `cand2`** if it exists.
   - If DSU completes with no cycle: the problem was the two-parent conflict → return **`cand2`**.
   - If DSU hits a cycle: 
     - if there was **no** two-parent node, the cycle-closing edge is the answer;
     - if there **was**, the culprit is **`cand1`** (the edge you didn't skip that still formed a cycle).

> ⚠️ This case analysis — *two parents, cycle, or both* — is the whole difficulty. Walk the interviewer through the three scenarios explicitly; guessing one branch is how people fail it.

**Accounts Merge (LC 721).** Emails are nodes. Union all emails within the same account, and map each email to its owner name. Then group emails by root, sort each group, prefix the name. A textbook "merge by shared attribute" DSU.

**Most Stones Removed (LC 947).** A stone can be removed if it shares a row or column with another. Union stones by shared row and by shared column; the maximum removable is `stones − components` (each component of size `k` leaves exactly one stone behind).

**Satisfiability of Equality Equations (LC 990).** Two passes: first union all `a == b` pairs, then verify every `a != b` connects **different** roots. If any `!=` pair shares a root, it's unsatisfiable. A clean equivalence-relation problem.

**Number of Islands II (LC 305, premium — the *online* version).** Land is added one cell at a time; after each addition report the island count. Each new land cell starts as its own component (`components++`), then unions with any of its 4 already-land neighbours (`components--` per successful merge). **This is why DSU beats DFS here:** DFS would re-scan the whole grid after every addition; DSU updates incrementally in `O(α)`.

**Swim in Rising Water (LC 778) / Earliest Moment Friends Connect (LC 1101).** Both admit a **"sort events by time, union as time advances"** solution that is a clean alternative to binary-search-on-the-answer:

- *Swim in Rising Water*: sort cells by elevation; raise the water level one cell at a time, unioning each newly-submerged cell with submerged neighbours; the answer is the elevation at which `top-left` and `bottom-right` first become connected.
- *Earliest Moment Friends Connect*: sort friendship events by timestamp; union the two people at each event; the answer is the timestamp at which `components` first drops to 1.

> 💡 **Recognition:** whenever a problem has a *monotone threshold* (water level, time) and connectivity that only *grows* as the threshold rises, "sort by threshold + union" is often simpler and faster than binary-searching the threshold and re-checking connectivity each time. See also [07 · Binary Search](07-binary-search.md#binary-search-on-the-answer).

**Kruskal's MST.** The minimum spanning tree algorithm *is* DSU: sort edges by weight ascending, add an edge iff its endpoints are in different components (`union` returns `true`), stop after `n − 1` edges. See [14 · Graphs — Advanced](14-graphs-advanced.md#kruskals-algorithm) for the full treatment and its comparison with Prim's. LC instances: **Min Cost to Connect All Points (1584)**, **Connecting Cities With Minimum Cost**.

### ⚖ Weighted DSU / DSU-with-parity

Sometimes you must track **a relationship to the representative**, not just membership. Store a `weight[x]` = value relative to `parent[x]`; accumulate it during `find`'s compression.

**Evaluate Division (LC 399).** Given `a / b = 2.0`, `b / c = 3.0`, answer `a / c`. Model each variable as a node with `weight[x] = value(x) / value(parent[x])`. `find` multiplies weights along the path (and compresses); if two queried variables share a root, the answer is the ratio of their accumulated weights, else `-1`.

```kotlin
class WeightedDSU {
    private val parent = HashMap<String, String>()
    private val weight = HashMap<String, Double>()   // weight[x] = value(x) / value(parent[x])

    private fun add(x: String) { parent.getOrPut(x) { x }; weight.getOrPut(x) { 1.0 } }

    fun find(x: String): String {
        val p = parent[x]!!
        if (p != x) {
            val root = find(p)
            weight[x] = weight[x]!! * weight[p]!!     // fold parent's ratio in during compression
            parent[x] = root
        }
        return parent[x]!!
    }

    fun union(a: String, b: String, value: Double) {  // a / b = value
        add(a); add(b)
        val ra = find(a); val rb = find(b)
        if (ra == rb) return
        // want: value(a)/value(b) = value  =>  set weight[ra] to satisfy it
        weight[ra] = value * weight[b]!! / weight[a]!!
        parent[ra] = rb
    }

    fun query(a: String, b: String): Double {
        if (a !in parent || b !in parent) return -1.0
        if (find(a) != find(b)) return -1.0
        return weight[a]!! / weight[b]!!              // ratio of the two accumulated weights
    }
}
```

**Bipartite checking / parity DSU.** For "can these be split into two camps?" (LC 886 Possible Bipartition, or detecting odd cycles), store `weight[x] ∈ {0, 1}` = parity relative to the root. Two nodes forced to *differ* must have different parity; if a union demands equal parity where the structure says they must differ, the graph is **not** bipartite. Same machinery as Evaluate Division with XOR instead of multiply.

> 💡 **Interview line:** "Plain DSU tracks *which* set; weighted DSU also tracks *how you relate* to the representative — a ratio for Evaluate Division, a parity bit for bipartite checks. `find` folds the relation in while it compresses."

---
## 🌲 Segment Tree

**In one line.** A binary tree over array *ranges* where each node stores an aggregate (sum/min/max/…) of its slice, giving `O(log n)` range queries **and** `O(log n)` point/range updates on mutable data.

**🌍 Real-world analogy.** A corporate org chart of sales totals. Each manager node caches the total sales of everyone beneath them. When one salesperson's number changes, you only update that person and their chain of managers up to the CEO — not the whole company. Asking "total sales for these three regions" reads a handful of manager caches instead of summing every employee.

**🧠 Why it works.** Build a balanced binary tree where each leaf is one array element and each internal node covers the **union of its two children's ranges**, storing their combined aggregate. Two facts give the `O(log n)` bound:

- **Any query range `[l, r]` decomposes into at most `O(log n)` "canonical" nodes.** As you recurse, at each level **at most 4 nodes are partially touched** (two on the left frontier, two on the right); fully-covered nodes are read in `O(1)` and not descended. So the work per level is bounded and there are `log n` levels.
- **A point update touches exactly one root-to-leaf path** (`log n` nodes), re-aggregating on the way back up. The tree's balance guarantees the path length.

> 💡 **Why size `4n`?** The array-backed tree is 1-indexed with children `2i` and `2i+1`. If `n` is not a power of two, the tree's last level is ragged and node indices can exceed `2n`. `4n` is the safe upper bound that never overflows for any `n` — it's `2 × (next power of two ≥ n)` in the worst case. Allocate `4n` and stop worrying. (An exact bound is `2 × 2^⌈log₂ n⌉`, but `4n` is what you write.)

**The diagram.** A sum segment tree over `[5, 2, 7, 3]`. Each node shows `range → sum`.

```mermaid
graph TD
    A["[0,3] sum=17"] --> B["[0,1] sum=7"]
    A --> C["[2,3] sum=10"]
    B --> D["[0,0] = 5"]
    B --> E["[1,1] = 2"]
    C --> F["[2,2] = 7"]
    C --> G["[3,3] = 3"]
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| Root `[0,3] sum=17` | Aggregate over the whole array |
| `[0,1]` and `[2,3]` | The array split in half; each caches its slice's sum |
| Leaves `[i,i]` | Individual array elements |
| Query `[1,2]` | Combines leaf `[1,1]=2` and leaf `[2,2]=7` → 9 (two nodes, not a scan) |
| Update `a[3] += 4` | Fix leaf `[3,3]`, then `[2,3]`, then root — one path up |

**Kotlin template — recursive, array-backed.**

```kotlin
class SegmentTree(private val data: IntArray) {
    private val n = data.size
    private val tree = LongArray(4 * n)                 // 4n is the safe size

    init { if (n > 0) build(1, 0, n - 1) }

    private fun build(node: Int, lo: Int, hi: Int) {
        if (lo == hi) { tree[node] = data[lo].toLong(); return }
        val mid = (lo + hi) ushr 1                       // ushr avoids overflow vs (lo+hi)/2
        build(2 * node, lo, mid)
        build(2 * node + 1, mid + 1, hi)
        tree[node] = tree[2 * node] + tree[2 * node + 1] // pull up children's aggregate
    }

    fun update(index: Int, value: Int) = update(1, 0, n - 1, index, value)

    private fun update(node: Int, lo: Int, hi: Int, idx: Int, value: Int) {
        if (lo == hi) { tree[node] = value.toLong(); return }
        val mid = (lo + hi) ushr 1
        if (idx <= mid) update(2 * node, lo, mid, idx, value)
        else            update(2 * node + 1, mid + 1, hi, idx, value)
        tree[node] = tree[2 * node] + tree[2 * node + 1] // re-aggregate on the way back up
    }

    fun query(l: Int, r: Int): Long = query(1, 0, n - 1, l, r)

    private fun query(node: Int, lo: Int, hi: Int, l: Int, r: Int): Long {
        if (r < lo || hi < l) return 0L                  // disjoint: identity for sum
        if (l <= lo && hi <= r) return tree[node]        // fully covered: use the cache
        val mid = (lo + hi) ushr 1                       // partial: split and combine
        return query(2 * node, lo, mid, l, r) +
               query(2 * node + 1, mid + 1, hi, l, r)
    }
}
```

> 💡 **To switch aggregate**, change three things consistently: the merge (`+` → `minOf`/`maxOf`), the disjoint-case identity (`0L` → `Long.MAX_VALUE` for min, `Long.MIN_VALUE` for max), and the leaf initialisation. Mixing an identity with the wrong merge is the classic segment-tree bug.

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
- **`(lo + hi) / 2` overflow** — for large indices use `(lo + hi) ushr 1`.
- **Empty array** (`n == 0`) — guard `build`.
- **Forgetting to re-aggregate after update** — the pull-up line after recursion is mandatory; skipping it leaves stale ancestors.

**🎤 How interviewers probe it.**

- *"Now support range updates, not just point."* → **lazy propagation** (below).
- *"The values are huge / coordinates are sparse."* → **coordinate compression** first, then a tree over the compressed indices (this is how LC 315 works).
- *"Can you do it iteratively?"* → the bottom-up variant (below); common in competitive programming for the constant-factor win.
- *"Segment tree or BIT here?"* (**Google**) → if you only need prefix sums + point updates, a BIT is smaller and faster; segment tree earns its keep for min/max, range-assign, or non-invertible merges. See the [decision table](#-fenwick-tree-binary-indexed-tree).

**Is this worth learning for my target company?** **Situational.** For **FAANG coding rounds it is occasionally seen — most often at Google**, and a handful of hard LC problems (307, 315, 715, 699) need it. For **Amazon/Meta/Apple/Microsoft** it is rarely required; a strong BIT + prefix-sum toolkit covers most of what they ask. It is **core for competitive programming.** Verdict: learn the recursive sum/min version and lazy propagation if you target Google or do CP; otherwise prioritise Trie/DSU/heap first and treat this as a stretch topic.

### 🌲 Lazy propagation — range updates in O(log n)

**The problem.** "Add 5 to every element in `[l, r]`" by touching each leaf is `O(n)`. Lazy propagation defers the work.

**🧠 The deferred-update invariant.** When a range update fully covers a node, **apply it to that node's aggregate immediately and park a "lazy" tag on the node meaning "my children still owe this update."** You only *push down* the tag to children when a later query/update needs to descend past that node. Invariant: **a node's stored aggregate is always correct for its range; its lazy tag is the update its children have not yet received.**

```mermaid
graph TD
    N["node [0,7] +5 applied, lazy=5"] -->|"push down when descending"| L["left child gets +5, lazy+=5"]
    N -->|"push down when descending"| R["right child gets +5, lazy+=5"]
    N2["after push: node lazy=0, children carry the debt"]
```

```kotlin
class LazySegmentTree(private val n: Int) {
    private val tree = LongArray(4 * n)
    private val lazy = LongArray(4 * n)                  // pending "add" for each node's subtree

    private fun applyAdd(node: Int, lo: Int, hi: Int, v: Long) {
        tree[node] += (hi - lo + 1) * v                 // aggregate for the whole range at once
        lazy[node] += v                                 // remember children still owe v
    }

    private fun push(node: Int, lo: Int, hi: Int) {     // hand the debt to children
        if (lazy[node] != 0L) {
            val mid = (lo + hi) ushr 1
            applyAdd(2 * node, lo, mid, lazy[node])
            applyAdd(2 * node + 1, mid + 1, hi, lazy[node])
            lazy[node] = 0L
        }
    }

    fun updateRange(l: Int, r: Int, v: Long) = updateRange(1, 0, n - 1, l, r, v)
    private fun updateRange(node: Int, lo: Int, hi: Int, l: Int, r: Int, v: Long) {
        if (r < lo || hi < l) return
        if (l <= lo && hi <= r) { applyAdd(node, lo, hi, v); return }  // defer here
        push(node, lo, hi)                               // must push before descending
        val mid = (lo + hi) ushr 1
        updateRange(2 * node, lo, mid, l, r, v)
        updateRange(2 * node + 1, mid + 1, hi, l, r, v)
        tree[node] = tree[2 * node] + tree[2 * node + 1]
    }

    fun queryRange(l: Int, r: Int): Long = queryRange(1, 0, n - 1, l, r)
    private fun queryRange(node: Int, lo: Int, hi: Int, l: Int, r: Int): Long {
        if (r < lo || hi < l) return 0L
        if (l <= lo && hi <= r) return tree[node]
        push(node, lo, hi)                               // push before reading children
        val mid = (lo + hi) ushr 1
        return queryRange(2 * node, lo, mid, l, r) +
               queryRange(2 * node + 1, mid + 1, hi, l, r)
    }
}
```

> ⚠️ **The two `push` calls are non-negotiable.** Descending past a node with a pending tag *without* pushing reads stale children. The rule: **push before you recurse into children, re-aggregate after.**

### 🌲 Iterative (bottom-up) segment tree

For competitive programming, the iterative form is shorter and has a smaller constant. Leaves live at `tree[n + i]`; internal node `i` has children `2i`, `2i+1`; you climb from the leaf.

```kotlin
class IterativeSegTree(data: IntArray) {
    private val n = data.size
    private val tree = LongArray(2 * n)
    init {
        for (i in 0 until n) tree[n + i] = data[i].toLong()
        for (i in n - 1 downTo 1) tree[i] = tree[2 * i] + tree[2 * i + 1]
    }
    fun update(i: Int, value: Int) {
        var p = i + n; tree[p] = value.toLong()
        while (p > 1) { p /= 2; tree[p] = tree[2 * p] + tree[2 * p + 1] }
    }
    fun query(l: Int, r: Int): Long {                    // half-open [l, r)
        var res = 0L; var lo = l + n; var hi = r + n
        while (lo < hi) {
            if (lo and 1 == 1) res += tree[lo++]
            if (hi and 1 == 1) res += tree[--hi]
            lo /= 2; hi /= 2
        }
        return res
    }
}
```

> 💡 The iterative version uses only `2n` space (no `4n`) and no recursion, but lazy propagation on it is fiddlier. Use recursive for lazy/range-assign; use iterative for tight point-update + range-query loops in CP.

---
## 🎋 Fenwick Tree (Binary Indexed Tree)

**In one line.** A compact array that supports **prefix-sum queries** and **point updates** in `O(log n)` using the binary representation of indices — smaller and faster than a segment tree, but less general.

**🌍 Real-world analogy.** A tiered odometer. Each digit wheel covers a different power-of-ten span. To read the total mileage you read a few wheels; to add a mile you nudge a few wheels. A BIT does this in binary: each slot is responsible for a range whose length is a power of two, determined by the lowest set bit of its index.

**🧠 Why it works.** Index `i` (1-based) is responsible for the range **`(i − lowbit(i), i]`**, where `lowbit(i) = i and (-i)` isolates the lowest set bit. This partitions any prefix `[1, i]` into `O(log n)` such ranges — one per set bit of `i`.

- **Query `prefix(i)`**: start at `i`, add `tree[i]`, then strip the lowest set bit (`i -= i and (-i)`) and repeat until `0`. Each step jumps to the range covering the next lower chunk.
- **Update `add(i, delta)`**: start at `i`, add `delta` to `tree[i]`, then *add* the lowest set bit (`i += i and (-i)`) to move to the next slot that includes position `i`, until you pass `n`.

> 💡 **Why `i and (-i)` is the lowest set bit.** In two's complement, `-i` is `~i + 1`, which flips all bits above the lowest set bit and leaves that bit set; `AND`-ing with `i` keeps exactly that one bit. This one-liner is the entire mechanical heart of a BIT — be ready to explain it.

**The diagram.** Responsibility ranges for a size-8 BIT. Slot `i` covers `lowbit(i)` elements ending at `i`.

```mermaid
graph TD
    T8["idx 8 covers [1..8]"]
    T4["idx 4 covers [1..4]"]
    T6["idx 6 covers [5..6]"]
    T7["idx 7 covers [7..7]"]
    T8 --> T4
    T8 --> T6
    T6 --> T7
    T2["idx 2 covers [1..2]"]
    T4 --> T2
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `idx 8 covers [1..8]` | `lowbit(8)=8`, so slot 8 stores the sum of 8 elements |
| `idx 6 covers [5..6]` | `lowbit(6)=2`, so slot 6 stores 2 elements |
| `idx 7 covers [7..7]` | `lowbit(7)=1`, a single element |
| Query `prefix(7)` | reads slots 7, 6, 4 → `[7]+[5..6]+[1..4]` = `[1..7]` (3 reads) |
| Update `add(5, x)` | touches slots 5, 6, 8 (climb by adding lowbit) |

**Kotlin template — the whole thing is ten lines.**

```kotlin
class FenwickTree(size: Int) {
    private val tree = LongArray(size + 1)              // 1-based; index 0 is unused

    fun update(index: Int, delta: Long) {              // add delta at 1-based position
        var i = index
        while (i < tree.size) { tree[i] += delta; i += i and (-i) }  // climb via +lowbit
    }

    fun prefixSum(index: Int): Long {                  // sum of [1..index]
        var i = index; var sum = 0L
        while (i > 0) { sum += tree[i]; i -= i and (-i) }            // descend via -lowbit
        return sum
    }

    fun rangeSum(l: Int, r: Int): Long =               // inclusive [l, r], 1-based
        prefixSum(r) - prefixSum(l - 1)                // subtract the shorter prefix
}
```

> ⚠️ **BITs are 1-indexed.** Off-by-one here is the #1 BIT bug. If your data is 0-indexed, add 1 on the way in. `rangeSum` relies on **invertibility** (subtraction) — which is exactly why a plain BIT does sums but not min/max.

**⏱️ Complexity.**

| Operation | Time | Space |
|---|---|---|
| `update` (point) | `O(log n)` | — |
| `prefixSum` / `rangeSum` | `O(log n)` | — |
| Build from array | `O(n)` (or `O(n log n)` naive) | `O(n)` |
| Whole structure | — | `O(n)` — **half a segment tree** |

**🎯 How to recognise it.** Reach for a BIT when you need **prefix sums / cumulative counts with point updates** and nothing fancier: **"count of smaller/greater elements to the left/right", "number of inversions", "running rank", "how many seen so far ≤ x".** The tell is *counting occurrences in a value range while streaming*, usually after **coordinate compression**. If you need min/max or range-assign, use a segment tree instead.

**🐛 Bugs & edge cases.**

- **0-indexed data into a 1-indexed BIT** — always shift by 1.
- **`prefixSum(0)`** must return `0` (loop doesn't execute) — relied on by `rangeSum(1, r)`.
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

A plain BIT does *point update + range query*. Flip it to **range update + point query** by storing a **difference array** in the BIT: to add `v` to `[l, r]`, do `update(l, +v)` and `update(r + 1, −v)`; then the value at position `i` is `prefixSum(i)`.

```kotlin
// add v to [l, r]:  bit.update(l, v);  bit.update(r + 1, -v)
// point value at i:  bit.prefixSum(i)
```

> 💡 With **two** BITs you can support *both* range-update and range-query in `O(log n)` — a standard trick (maintain `Σ diff` and `Σ diff·(i−1)`). Mention it exists; you rarely have to derive it live.

### 🎋 2-D BIT

For a mutable matrix with **rectangle-sum queries** and **cell updates** (LC 308), nest the structure: each BIT step in the row dimension carries a BIT over columns. Update and query are `O(log m · log n)`.

```kotlin
class BIT2D(private val rows: Int, private val cols: Int) {
    private val t = Array(rows + 1) { LongArray(cols + 1) }
    fun update(r: Int, c: Int, delta: Long) {
        var i = r
        while (i <= rows) { var j = c; while (j <= cols) { t[i][j] += delta; j += j and (-j) }; i += i and (-i) }
    }
    fun prefix(r: Int, c: Int): Long {
        var i = r; var s = 0L
        while (i > 0) { var j = c; while (j > 0) { s += t[i][j]; j -= j and (-j) }; i -= i and (-i) }
        return s
    }
    fun rect(r1: Int, c1: Int, r2: Int, c2: Int): Long =   // inclusive corners, 1-based
        prefix(r2, c2) - prefix(r1 - 1, c2) - prefix(r2, c1 - 1) + prefix(r1 - 1, c1 - 1)
}
```

### 🎋 BIT vs Segment Tree — the decision table

| Question | Fenwick / BIT | Segment Tree |
|---|---|---|
| Prefix sum + point update | ✅ ideal, tiny | ✅ works, overkill |
| Range **min / max** | ❌ (not invertible) | ✅ |
| Range **assign** / range add | ❌ (needs lazy) | ✅ with lazy propagation |
| Arbitrary associative merge (gcd, matrix) | ❌ | ✅ |
| Memory | `n` longs | `4n` longs |
| Constant factor / code length | smaller, faster, ~10 lines | larger, ~40 lines |
| 2-D | `O(log² n)`, easy | possible, heavier |
| **Pick it when** | invertible aggregate, prefix sums, counting | min/max, range updates, non-invertible merges |

> 💡 **One-sentence rule:** *If subtraction can undo the aggregate (sums, counts), a BIT is the leaner choice; if it can't (min, max, gcd, assignment), you need a segment tree.*

---
## ⚡ Sparse Table and Binary Lifting

**In one line.** Precompute answers for every power-of-two-length block so an **idempotent** range query (min, max, gcd) is answered in `O(1)` after an `O(n log n)` build — at the cost of no updates.

**🌍 Real-world analogy.** A zoom-level tile cache in a map app. You pre-render tiles at every power-of-two zoom. To show any region you overlay two overlapping pre-rendered tiles that together cover it — instantly, no re-rendering. Sparse tables cover any range with two overlapping power-of-two blocks.

**🧠 Why it works.** `st[k][i]` stores the aggregate of the block starting at `i` of length `2^k`. Build by **doubling**: a length-`2^k` block is two length-`2^(k−1)` blocks, so `st[k][i] = merge(st[k-1][i], st[k-1][i + 2^(k-1)])`. To answer `[l, r]`, pick the largest `k` with `2^k ≤ (r − l + 1)` and merge **two blocks that may overlap** — one anchored at `l`, one ending at `r`:

```
answer = merge( st[k][l], st[k][r − 2^k + 1] )
```

> 🧠 **Overlap is only safe for *idempotent* merges** — operations where `f(x, x) = x`, so double-counting the overlap doesn't change the result. **Min, max, gcd, AND, OR are idempotent; sum is not.** That's why sparse tables do range-min in `O(1)` but *cannot* do range-sum (use a prefix array for sum). And because the table is fully precomputed against fixed data, **there is no efficient update — a single change would invalidate `O(n log n)` entries.**

**The diagram.** Covering `[1, 6]` (length 6) with two overlapping length-4 blocks.

```mermaid
graph LR
    subgraph "Range [1,6], pick k=2 so block length 4"
        B1["st[2][1] covers [1..4]"]
        B2["st[2][3] covers [3..6]"]
    end
    B1 -. "overlap [3..4] is harmless for min/max" .- B2
```

**🤔 The diagram in plain English:**

| What you see | What it means |
|---|---|
| `st[2][1] covers [1..4]` | block of length `2²=4` starting at index 1 |
| `st[2][3] covers [3..6]` | block of length 4 ending at index 6 |
| Overlap `[3..4]` | counted twice — fine for min/max/gcd, wrong for sum |
| Two blocks | any range needs exactly **two** precomputed blocks → `O(1)` |

**Kotlin template — range minimum.**

```kotlin
class SparseTableMin(data: IntArray) {
    private val n = data.size
    private val LOG = IntArray(n + 1)                    // LOG[x] = floor(log2 x)
    private val st: Array<IntArray>

    init {
        for (i in 2..n) LOG[i] = LOG[i / 2] + 1
        val K = LOG[n] + 1
        st = Array(K) { IntArray(n) }
        for (i in 0 until n) st[0][i] = data[i]          // length-1 blocks = the elements
        for (k in 1 until K) {                            // build longer blocks by doubling
            val len = 1 shl k
            var i = 0
            while (i + len <= n) {
                st[k][i] = minOf(st[k - 1][i], st[k - 1][i + (1 shl (k - 1))])
                i++
            }
        }
    }

    fun queryMin(l: Int, r: Int): Int {                  // inclusive [l, r], O(1)
        val k = LOG[r - l + 1]                            // largest power-of-two block that fits
        return minOf(st[k][l], st[k][r - (1 shl k) + 1]) // two overlapping blocks
    }
}
```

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
- **`LOG` table off-by-one** — `LOG[r - l + 1]`, using the *length*, not the endpoints.
- **`K` too small** — size the first dimension `⌊log₂ n⌋ + 1`.

**🎤 How interviewers probe it.** Honestly, raw sparse tables are **rare in FAANG coding rounds** — the far more common interview appearance of "binary lifting / doubling" is **LCA and kth-ancestor on trees**, which is the same idea applied to ancestor pointers instead of array ranges.

**Is this worth learning for my target company?** **Low priority as a raw structure; the binary-lifting *idea* is worth it.** Sparse tables themselves are mostly a **competitive-programming** tool. But **binary lifting for LCA (LC 1483 Kth Ancestor, LC 236-style ancestor queries)** does appear at **Google** and in hard tree problems, so learn the doubling technique via LCA below rather than memorising the range-min table in isolation.

### ⚡ Binary lifting — LCA and kth ancestor in O(log n)

**The idea.** Precompute `up[k][v]` = the `2^k`-th ancestor of node `v`. Then any ancestor jump of length `d` is done by **binary decomposition of `d`**: jump by the powers of two set in `d`. This turns "walk up `d` steps" from `O(d)` into `O(log d)`.

```
up[0][v] = parent[v]
up[k][v] = up[k-1][ up[k-1][v] ]      // 2^k up = 2^(k-1) up, then 2^(k-1) up again
```

**Kth Ancestor of a Tree Node (LC 1483).**

```kotlin
class TreeAncestor(n: Int, parent: IntArray) {
    private val LOG = 32 - Integer.numberOfLeadingZeros(maxOf(1, n))
    private val up = Array(LOG) { IntArray(n) { -1 } }

    init {
        for (v in 0 until n) up[0][v] = parent[v]        // 2^0 = direct parent (-1 for root)
        for (k in 1 until LOG)
            for (v in 0 until n)
                up[k][v] = if (up[k - 1][v] == -1) -1     // fell off the root
                           else up[k - 1][up[k - 1][v]]   // compose two 2^(k-1) jumps
    }

    fun getKthAncestor(node: Int, k: Int): Int {
        var v = node; var rem = k
        var b = 0
        while (v != -1 && rem > 0) {                      // consume set bits of k
            if (rem and 1 == 1) {
                if (b >= LOG) return -1
                v = up[b][v]
            }
            rem = rem shr 1; b++
        }
        return v
    }
}
```

**LCA via binary lifting (cross-link [11 · Trees and BST](11-trees-and-bst.md#lowest-common-ancestor)).** Two steps:

1. **Lift the deeper node** up to the shallower node's depth using the `up` table (consume the set bits of the depth difference).
2. If they've met, that's the LCA. Otherwise **lift both together** by decreasing powers of two: for `k` from high to low, if `up[k][a] != up[k][b]`, jump both up `2^k`. After the loop, both sit just below the LCA, so `up[0][a]` is the answer.

```kotlin
fun lca(a0: Int, b0: Int, depth: IntArray, up: Array<IntArray>, LOG: Int): Int {
    var a = a0; var b = b0
    if (depth[a] < depth[b]) { val t = a; a = b; b = t }  // a is the deeper one
    var diff = depth[a] - depth[b]
    for (k in 0 until LOG) if (diff shr k and 1 == 1) a = up[k][a]  // equalise depth
    if (a == b) return a
    for (k in LOG - 1 downTo 0)                            // lift both to just below the LCA
        if (up[k][a] != up[k][b]) { a = up[k][a]; b = up[k][b] }
    return up[0][a]
}
```

**⏱️ Complexity.** Build `O(n log n)`, each LCA / kth-ancestor query `O(log n)`, space `O(n log n)`. Compare with the [Euler-tour + sparse-table LCA](11-trees-and-bst.md#lowest-common-ancestor) (`O(1)` query, heavier build) and the [Tarjan offline LCA](14-graphs-advanced.md) approaches.

> 💡 **Binary lifting generalises** beyond ancestors: any time you repeatedly apply a *deterministic* function (functional graph, "successor after k steps"), precompute `up[k]` and jump in `O(log k)`. That's the transferable insight — LCA is just the famous instance.

---
## 🗄 LRU and LFU Caches

These are **design** problems more than data-structure trivia: the whole game is composing a hash map with a linked structure so that *every* operation is `O(1)`. They are asked constantly, so get them cold.

### 🗄 LRU Cache (LC 146)

**In one line.** A fixed-capacity cache that evicts the **least-recently-used** entry, with `get` and `put` both `O(1)`.

**🌍 Real-world analogy.** A desk with room for `k` papers. Every time you read or place a paper, you move it to the top of the pile. When you need room, you toss the paper at the **bottom** — the one you haven't touched longest.

**🧠 Why it works.** You need two things in `O(1)`: **look up a key** (→ hash map) and **reorder by recency** (→ doubly-linked list). Combine them: the hash map maps `key → node`, and the node lives in a DLL ordered most-recent → least-recent. **Every access unlinks a node and re-inserts it at the front in `O(1)` (a DLL node knows its neighbours); eviction removes the tail in `O(1)`.** Sentinels (dummy head/tail) kill all the null-checking.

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

    private fun remove(n: Node) { n.prev!!.next = n.next; n.next!!.prev = n.prev }
    private fun addFront(n: Node) {                      // insert right after head
        n.next = head.next; n.prev = head
        head.next!!.prev = n; head.next = n
    }

    fun get(key: Int): Int {
        val n = map[key] ?: return -1
        remove(n); addFront(n)                           // touch -> move to MRU
        return n.value
    }

    fun put(key: Int, value: Int) {
        map[key]?.let { remove(it) }                     // overwrite: drop old position
        val n = Node(key, value)
        map[key] = n; addFront(n)
        if (map.size > capacity) {                       // over capacity -> evict LRU
            val lru = tail.prev!!
            remove(lru); map.remove(lru.key)             // remove from BOTH structures
        }
    }
}
```

> ⚠️ **The bug that fails this problem:** removing from the list but forgetting `map.remove(lru.key)` (or vice-versa). The map and list must always agree. Also: **store the key inside the node**, otherwise you can't find the map entry to delete on eviction.

**The `LinkedHashMap` shortcut.** In an interview say you *can* build it by hand (above), then mention the JVM one-liner:

```kotlin
class LRUCache(capacity: Int) : LinkedHashMap<Int, Int>(capacity, 0.75f, true) {  // accessOrder=true
    private val cap = capacity
    override fun removeEldestEntry(eldest: MutableMap.MutableEntry<Int, Int>) = size > cap
}
// get(key) / put(key, value) inherited; accessOrder=true makes get() reorder for you.
```

> 💡 `LinkedHashMap(cap, loadFactor, accessOrder = true)` maintains access order internally; overriding `removeEldestEntry` gives eviction for free. Great to *mention*, but most interviewers still want the hand-rolled DLL to prove you understand it.

**⏱️ Complexity.** `get` and `put` are `O(1)`; space `O(capacity)`.

**Is this worth learning for my target company?** **Yes — one of the single most-asked design problems, everywhere.** LRU appears at **Amazon, Meta, Microsoft, Google, Apple, Uber** — it's practically a rite of passage. Learn the hand-rolled version cold; it's non-negotiable.

### 🗄 LFU Cache (LC 460) — the genuinely hard one

**In one line.** Evict the **least-frequently-used** entry; break ties by **least-recently-used** among the minimum frequency — all in `O(1)`.

**🧠 Why it works — the frequency-bucket design.** The insight that makes it `O(1)`: **group keys by their exact use-count into buckets, where each bucket is itself an LRU list.** Maintain:

- `values: key → value`
- `freq: key → its current use count`
- `buckets: freq → LinkedHashSet<key>` (insertion-ordered ⇒ front is LRU within that frequency)
- `minFreq: the smallest non-empty frequency`

On **access**, a key moves from bucket `f` to bucket `f + 1` in `O(1)`; if bucket `minFreq` becomes empty and it was the one we left, `minFreq++`. On **eviction**, drop the **oldest** key in bucket `minFreq` (front of that `LinkedHashSet`). A `LinkedHashSet` gives `O(1)` add/remove **and** preserves insertion order for the LRU tie-break — that's why it's the perfect bucket.

```mermaid
graph TD
    MIN["minFreq = 1"]
    F1["freq 1 bucket: [A, B]  #40;A is LRU#41;"]
    F2["freq 2 bucket: [C]"]
    F3["freq 3 bucket: [D, E]"]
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
        val f = freq[key]!!
        freq[key] = f + 1
        buckets[f]!!.remove(key)                               // leave old bucket
        if (buckets[f]!!.isEmpty() && f == minFreq) minFreq++  // that level emptied -> advance
        buckets.getOrPut(f + 1) { LinkedHashSet() }.add(key)   // enter next bucket (becomes MRU)
    }

    private fun evict() {
        val lru = buckets[minFreq]!!.iterator().next()         // oldest key at min frequency
        buckets[minFreq]!!.remove(lru)
        values.remove(lru); freq.remove(lru)
    }
}
```

> ⚠️ **The three traps:** (1) resetting `minFreq = 1` on every `put` of a *new* key (correct) but not corrupting it on updates of existing keys — route updates through `touch`; (2) advancing `minFreq` **only** when the bucket you left was `minFreq` and is now empty; (3) using a `LinkedHashSet` (ordered) not a `HashSet` — you need the LRU tie-break. Miss any one and it's subtly wrong.

**⏱️ Complexity.** `get` and `put` are `O(1)`; space `O(capacity)`.

**Is this worth learning for my target company?** **Learn it if you're targeting Amazon, Meta, or any senior/L5+ loop.** LFU is a step up from LRU in difficulty and shows up as the "hard cache" follow-up. It's less universal than LRU, but because it's a favourite *senior* design question at **Amazon and Meta**, do LRU first, then LFU if you have room. Skip only if you're time-boxed and targeting new-grad loops.

---
## 🧭 Ordered Structures on the JVM

**In one line.** `TreeMap` / `TreeSet` are red-black-tree-backed sorted maps/sets that give you `O(log n)` **"nearest key" navigation** — the interview substitute for a hand-rolled balanced BST.

**🌍 Real-world analogy.** A well-organised bookshelf sorted by height. You never scan the whole shelf: you can instantly point at "the tallest book no taller than 30cm" (floor) or "the shortest book taller than 30cm" (ceiling). `TreeMap` gives you those pointers in `O(log n)`.

**🧠 Why it works.** A `TreeMap` keeps keys in a **balanced binary search tree** (red-black), so it maintains sorted order under insertion/deletion and supports **predecessor/successor navigation** in `O(log n)`. That navigation — *floor, ceiling, higher, lower* — is the whole reason you reach for it instead of a `HashMap`: a hash map answers "is `x` present?" but **not** "what's the nearest key to `x`?" The tree answers both.

> 💡 **Kotlin has no stdlib sorted map.** `kotlin.collections` gives you `HashMap`, `LinkedHashMap`, `HashSet`, `LinkedHashSet` — but **no ordered map/set**. You use `java.util.TreeMap` / `java.util.TreeSet` directly. This is expected and idiomatic in Kotlin interview code:

```kotlin
import java.util.TreeMap
val tm = TreeMap<Int, Int>()          // sorted by key
tm[5] = 1; tm[2] = 1; tm[8] = 1
tm.floorKey(6)    // 5  -> greatest key <= 6
tm.ceilingKey(6)  // 8  -> smallest key >= 6
tm.firstKey()     // 2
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
val value = x.toLong()
val candidate = window.ceiling(value - t.toLong())
if (candidate != null && candidate <= value + t.toLong()) return true
```

This avoids `Int` overflow near either endpoint. The ordered-window solution is
`O(n log k)`; a bucket approach gives expected `O(n)` and is a useful follow-up.

---
## 🪜 Skip List and Balanced BSTs

Both are answers to the same question — *"how do you keep a set sorted with `O(log n)` search/insert/delete?"* — and both are usually **conceptual** in interviews: you're asked to *explain* them, not implement them (except LC 1206).

### 🪜 Skip list

**In one line.** A stack of linked lists where higher levels skip over more nodes, giving **probabilistic** `O(log n)` search without any tree rotations.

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

### 🪜 Balanced BSTs — AVL and red-black

**In one line.** Binary search trees that **rebalance via rotations** on insert/delete to keep height `O(log n)`, guaranteeing worst-case `O(log n)` operations.

| | AVL tree | Red-black tree |
|---|---|---|
| Balance rule | strict: subtree heights differ by ≤ 1 | looser: no red-red, equal black-heights |
| Height bound | ~`1.44 log n` (shorter) | ~`2 log n` (taller) |
| Rotations | more on insert/delete | fewer — cheaper writes |
| Best for | read-heavy (faster lookups) | write-heavy (Java `TreeMap`, Linux scheduler) |
| Guarantee | worst-case `O(log n)` | worst-case `O(log n)` |

**What to say in an interview.** *"I wouldn't hand-roll a red-black tree on a whiteboard — it's error-prone and rarely the point. I'd use `TreeMap`/`TreeSet`, which are red-black trees, and explain that they guarantee worst-case `O(log n)` by rebalancing with rotations. If pressed on AVL vs red-black: AVL is more rigidly balanced so lookups are a touch faster, red-black rebalances less so writes are cheaper — which is why standard libraries pick red-black."*

**Is this worth learning for my target company?** **Conceptual only — do not memorise rotation code.** No sane FAANG interviewer asks you to implement a red-black tree from scratch; they ask you to *know what it guarantees and when to use it* (that's the `TreeMap` section above). Skip list is even rarer — worth a one-paragraph mental model for the "have you heard of…" moment and LC 1206. **Spend your implementation time on Trie/DSU/heap, not on tree rotations.**

---

## 🎲 Probabilistic Structures

**These are almost always *system-design-round* tools, not coding-round tools.** You will rarely implement one in a 45-minute coding interview; you use them when a design question hits a **space-vs-exactness** wall (dedup at scale, cardinality of a firehose, membership on a CDN edge). Their accuracy and memory are **configured**, not fixed constants: more bits, counters, or registers buy lower error.

### 🎲 Bloom filter

**What it is.** A bit array plus `k` hash functions. To add an element, set the `k` bits it hashes to. To test membership, check whether **all** `k` bits are set.

**The trade — and the crucial asymmetry.** It trades **exactness for space**. With ordinary insert-only use, it can say "**definitely not present**" or "**possibly present**": false positives are possible, false negatives are not. If any of the `k` bits is `0`, the element was never added. If all are `1`, it might have been added, or other elements collectively set those bits. No deletions (setting a bit to 0 could erase other elements) — unless you use a *counting* Bloom filter.

> 💡 **Where it shows up:** "have we seen this URL before?" on a crawler, "is this username taken?" pre-check before a DB hit, CDN cache filters, Bitcoin SPV. The pitch: *"when most queries are absent, a properly sized Bloom filter lets us skip many expensive lookups, at the cost of a configured false-positive rate and configured bits per expected element."*

### 🎲 Count-Min sketch

**What it is.** A 2-D array of counters with `d` rows, each with its own hash function. To add, increment one counter per row; to estimate a count, take the **minimum** across the rows (min reduces the effect of collisions).

**The trade.** Approximate **frequency** counts in space based on the requested error bound, not on the number of distinct keys. With non-negative updates, no counter overflow, and the usual minimum estimator, it over-estimates rather than under-estimates because collisions only add. It answers "roughly how many times has `x` appeared?" and helps find heavy hitters without storing one counter per key. Used for **streaming frequency / top-k over massive streams** (network telemetry, trending terms).

### 🎲 HyperLogLog

**What it is.** A cardinality estimator: hash each element and track the **maximum number of leading zeros** seen (bucketed). Long runs of leading zeros are rare, so seeing one implies many distinct elements.

**The trade.** Estimates **number of distinct elements** with memory fixed by the chosen precision, not by the cardinality. With `m` registers, the relative standard error is roughly `1.04 / sqrt(m)` under a good hash; for example, `m=4096` is about `1.6%`, while `m=16384` is about `0.8%`. Actual bytes depend on register width, sparse/dense encoding, and implementation overhead. Used for **unique-visitor / distinct-count** analytics (Redis `PFADD`/`PFCOUNT`, Presto `approx_distinct`).

**The probabilistic-structures beginner table:**

| Structure | Tiny example | State and operation cost | Configuration controls | Failure modes / exactness |
|---|---|---|---|---|
| **Bloom filter** | Add `cat` and `dog`. Query `owl`: one checked bit is `0`, so `owl` is definitely absent. If every bit is `1`, answer only “maybe.” | `m` bits and `k` hashes. Add/query: `O(k)` time; space `m` bits. | Expected insert count `n`, bit count `m`, and hash count `k`. Under standard independent-hash assumptions, false-positive rate is approximately `(1 - e^(-kn/m))^k`. | Too many inserts saturate the bits and drive false positives toward 100%. Poor/correlated hashes hurt the estimate. Plain deletion can create false negatives; use counting Bloom filters if deletion is required. |
| **Count-Min sketch** | Stream `a,a,b`. Exact counts are `a=2,b=1`; a collision may make the sketch report `a=2,b=2`, but not a smaller count under insert-only updates. | `d` rows × `w` counters. Update/query: `O(d)`; space `O(dw)`. | Width sets additive error; depth sets failure probability. A common parameterisation uses `w≈e/ε`, `d≈ln(1/δ)`, giving estimate at most `trueCount + εN` with probability at least `1-δ`. | Collisions over-count light keys, so it cannot prove an exact count. It also cannot enumerate heavy-hitter keys by itself; keep candidates separately. Counter overflow, negative updates, or incompatible merge/hash configuration break the simple “never under” guarantee. |
| **HyperLogLog** | Hash `cat,dog,owl`, update one register per item, then estimate a distinct count near `3`; adding `cat` again does not change the registers. | `m=2^p` small registers. Add: `O(1)` hash/register update; estimate and merge: `O(m)` in the simple form; space `O(m)`. | Precision `p` chooses `m`; relative standard error is about `1.04/sqrt(m)`. Register width and sparse/dense encoding determine actual bytes. | It is not exact, cannot list members, and ordinary HLL cannot delete. Weak or adversarial hashes bias results; very small/large cardinalities need implementation-specific corrections. Sketches can merge only when precision and hash scheme are compatible. |

> 💡 **Beginner rule:** choose the question first. Membership with one-sided error → Bloom filter. Per-key approximate frequency → Count-Min sketch. One approximate distinct count → HyperLogLog. Never quote “2%” or “1.5 KB” without also naming the precision/configuration that produced it.

**Is this worth learning for my target company?** **Yes for the *system-design* round; no for the *coding* round.** If you're interviewing at a level with a system-design loop (**most L4+/senior roles at Amazon, Google, Meta, Uber, Netflix**), you should be able to *name and justify* these in one sentence each — they're standard answers to "dedup / count uniques / track heavy hitters at scale." You almost never implement them in code. **Learn the one-line trade for each; skip the implementations.**

---
## 🔤 String-Matching Structures

The interview-relevant core is **KMP** (and its sibling the **Z-algorithm**); everything else in this section is awareness-level. The one idea worth real study is the **prefix function**, because it powers a surprising number of "palindrome / repeated pattern / shortest extension" problems that don't *look* like string matching.

### 🔤 KMP and the prefix function

**In one line.** Find a pattern in a text in `O(n + m)` by precomputing, for the pattern, **how far to fall back on a mismatch** so you never re-examine a text character.

**🧠 Why it works — what `pi[i]` actually means.** The prefix function `pi[i]` = **the length of the longest proper prefix of `s[0..i]` that is also a suffix of `s[0..i]`.** ("Proper" = not the whole string.) It answers: *"if I've matched `i+1` characters and the next one fails, what's the longest already-matched piece I can reuse without rescanning?"* On a mismatch you jump the pattern pointer to `pi[j-1]` — that prefix is guaranteed to already match the text, so you skip re-checking it.

> 🧠 **Why the two-pointer build is `O(n)`, not `O(n²)`.** In the build loop, `j` increases by at most 1 per character (so at most `n` total increments), and every `j = pi[j-1]` fallback *strictly decreases* `j`. Since `j` can't decrease more times than it increased, the total fallback work across the whole string is `≤ n`. That amortised argument — *total decreases ≤ total increases* — is the same shape as the monotonic-stack and two-pointer analyses; recognising it is worth more than the code.

```kotlin
fun prefixFunction(s: String): IntArray {
    val pi = IntArray(s.length)
    for (i in 1 until s.length) {
        var j = pi[i - 1]                        // best guess: extend previous border
        while (j > 0 && s[i] != s[j]) j = pi[j - 1]   // fall back through shorter borders
        if (s[i] == s[j]) j++                    // matched one more char -> border grows
        pi[i] = j
    }
    return pi
}

fun strStr(haystack: String, needle: String): Int {   // LC 28
    if (needle.isEmpty()) return 0
    val pi = prefixFunction(needle)
    var j = 0                                    // chars of needle matched so far
    for (i in haystack.indices) {
        while (j > 0 && haystack[i] != needle[j]) j = pi[j - 1]  // reuse the border
        if (haystack[i] == needle[j]) j++
        if (j == needle.length) return i - j + 1 // full match -> start index
    }
    return -1
}
```

**🤔 `pi` on the string `"ababa"` in plain English:**

| i | prefix `s[0..i]` | longest proper prefix = suffix | `pi[i]` |
|---|---|---|---|
| 0 | `a` | — (proper prefix must be shorter) | 0 |
| 1 | `ab` | none | 0 |
| 2 | `aba` | `a` | 1 |
| 3 | `abab` | `ab` | 2 |
| 4 | `ababa` | `aba` | 3 |

**⏱️ Complexity.** Build `O(m)`, search `O(n)`, total `O(n + m)` time, `O(m)` space. Beats naive `O(n·m)` matching.

**🎯 How to recognise it.** Substring search, **"repeated pattern"**, **"shortest prefix/suffix to add to make it a palindrome"**, **"longest border"**, periodicity questions. The giveaway is anything about **prefixes that are also suffixes** — that's `pi` by definition.

### 🔤 Z-algorithm

**In one line.** `z[i]` = length of the longest substring starting at `i` that **matches a prefix of the whole string**; computed in `O(n)` using a half-open `[l, r)` window of the rightmost match.

It's the "mirror image" of the prefix function and often more intuitive for problems phrased in terms of *"how much of the prefix reappears here?"* Concatenate `pattern + separator + text` and scan for `z[i] == pattern.length` to find matches.

```kotlin
fun zFunction(s: String): IntArray {
    val n = s.length; val z = IntArray(n)
    var l = 0; var r = 0                         // [l, r) = rightmost segment matching a prefix
    for (i in 1 until n) {
        if (i < r) z[i] = minOf(r - i, z[i - l]) // reuse mirror value inside the window
        while (i + z[i] < n && s[z[i]] == s[i + z[i]]) z[i]++   // extend past the window
        if (i + z[i] > r) { l = i; r = i + z[i] } // push the window right
    }
    return z
}
```

### 🔤 Rabin–Karp — rolling hash

**In one line.** Hash the pattern and every length-`m` window of the text with a **rolling hash** so each window's hash updates in `O(1)`; compare hashes, verify on collision.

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

**Repeated Substring Pattern (LC 459).** A string is a repetition of a block **iff** `n % (n − pi[n−1]) == 0` and `pi[n−1] != 0`. The smallest period is `n − pi[n−1]`; if it divides `n`, the string tiles. (Slick alternative: `s` is periodic iff it's a non-trivial rotation of itself, i.e. `(s + s).substring(1, 2n−1).contains(s)`.)

**Shortest Palindrome (LC 214).** Add the fewest characters **in front** to make `s` a palindrome. Build `s + "#" + reverse(s)` and take the prefix function of the whole thing: `pi[last]` is the longest palindromic **prefix** of `s`; prepend the reverse of the remaining suffix. `O(n)`.

**Longest Happy Prefix (LC 1392).** Literally *"the longest proper prefix that is also a suffix"* — that is `pi[n−1]` by definition. Return `s.substring(0, pi[n−1])`. One-liner once you see it's the prefix function.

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

Six worked problems (full reasoning), then a table of the rest. ⭐ marks must-do problems. Work the worked ones **without** reading the solution first — the goal is to *trigger* the right structure from the statement, which is exactly the skill [21 · Pattern Recognition](21-pattern-recognition.md) drills.

### 🧩 Worked: 1. Implement Trie (LC 208) ⭐

🔗 **[LeetCode 208 · Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/)** — *Medium*

**Difficulty:** Medium — but *foundational*; you should be able to write this in your sleep, because five other problems build on it.

**Restated.** Support `insert(word)`, `search(word)` (exact word present), and `startsWith(prefix)` (any word has this prefix).

**Sample / expected output.** After `insert("app")` and `insert("apple")`, the calls `search("app")`, `search("ap")`, `startsWith("ap")`, `search("apples")` must return `[true, false, true, false]`.

**Constraints and clues.** Many operations share prefixes; words contain lowercase English letters, so a 26-slot child array is legal. The key clue is that exact membership and prefix membership are separate operations.

**Trigger.** *"Prefix", "startsWith"* → trie, immediately.

**Brute force first.** Store words in a `HashSet`. `search` is `O(L)`, but `startsWith` forces you to scan **every** stored word (`O(N·L)`) — that's the weakness a trie exists to fix.

**Key insight.** A path from the root spells a prefix; a boolean `isEnd` distinguishes "a word ends here" from "just a prefix." `search` needs `isEnd`; `startsWith` doesn't.

**Competing algorithms.** A `HashSet<String>` is the simpler winner if only exact lookup is required. A sorted list can answer a prefix query with binary search in `O(L log N)` comparisons and is attractive for a static dictionary. The trie wins for a mutable dictionary with frequent prefix navigation or prefix enumeration.

**Correctness idea.** Induct on consumed characters: after reading the first `k` characters, `walk` is at exactly the node representing that length-`k` prefix. A missing edge proves no stored word has the prefix. If all edges exist, `startsWith` is true; `search` is true exactly when the final node is terminal.

**Solution.** Exactly the `Trie` class from the [Trie section](#-trie-prefix-tree) (`Array(26)` children, shared `walk` helper).

**Step-by-step state/code walkthrough** on `insert("app")`, `insert("apple")`, then queries:

| Call | Path walked | `isEnd` at end? | Result |
|---|---|---|---|
| `search("app")` | a→p→p | yes | `true` |
| `search("ap")` | a→p | no | `false` |
| `startsWith("ap")` | a→p | (ignored) | `true` |
| `search("apples")` | a→p→p→l→e→? | no child `s` | `false` |

**Complexity.** All ops `O(L)`; space `O(total characters × 26)` worst case. **Independent of `N`** — the whole point.

**Variants.** Add `delete` (reference counts); wildcard `.` (LC 211); count words with prefix (store `passCount` per node, LC 1804).

### 🧩 Worked: 2. Number of Provinces (LC 547) ⭐

🔗 **[LeetCode 547 · Number of Provinces](https://leetcode.com/problems/number-of-provinces/)** — *Medium*

**Difficulty:** Medium — the canonical Union-Find "count components" problem.

**Restated.** `isConnected[i][j] == 1` means cities `i` and `j` are directly connected. A province is a maximal connected group. Count the provinces.

**Sample / expected output.** For `[[1,1,0],[1,1,0],[0,0,1]]`, cities `0` and `1` form one group and city `2` forms another, so return `2`.

**Constraints and clues.** The matrix is square and symmetric, and diagonal entries are self-connections. Scanning only `j > i` avoids processing every undirected edge twice.

**Trigger.** *"Connected groups", "how many groups"* → Union-Find (or DFS/BFS flood fill). Because connections are given as pairs and we only ask "how many groups," DSU is the crispest.

**Brute force first.** DFS/BFS from each unvisited city, marking its whole component, incrementing a counter — perfectly valid, `O(n²)` over the matrix.

**Key insight.** `union(i, j)` for every edge; the answer is the live `components` count. No traversal, no visited array — the counter falls out of the merges.

**Competing algorithms.** DFS/BFS is equally `O(n²)` here because reading the matrix dominates, and it is preferable if we must list each province's members. DSU is preferable when the input is an edge stream or later queries ask whether arbitrary pairs are connected.

**Correctness idea.** Initially each city is its own component. Every successful union merges exactly two connected components and reduces their count by one; failed unions change nothing. After every matrix edge is processed, DSU equivalence classes are exactly the graph's connected components.

**Solution.**

```kotlin
fun findCircleNum(isConnected: Array<IntArray>): Int {
    val n = isConnected.size
    val uf = UnionFind(n)                         // the template from the DSU section
    for (i in 0 until n)
        for (j in i + 1 until n)                  // upper triangle only (symmetric matrix)
            if (isConnected[i][j] == 1) uf.union(i, j)
    return uf.components                          // merges already decremented the count
}
```

**Step-by-step state/code walkthrough** on the sample: start `parent=[0,1,2]`, `components=3`; inspect upper-triangle cell `(0,1)=1`, so `union(0,1)` attaches one root to the other and sets `components=2`; cells `(0,2)` and `(1,2)` are `0`, so no further merge occurs; return **2**.

**Complexity.** `O(n²·α(n))` to scan the matrix, effectively `O(n²)`; space `O(n)`.

**Variants.** Number of Connected Components in an Undirected Graph (LC 323, edge-list form); Graph Valid Tree (LC 261 — exactly `n−1` edges **and** one component); Redundant Connection (LC 684).

### 🧩 Worked: 3. LRU Cache (LC 146) ⭐

🔗 **[LeetCode 146 · LRU Cache](https://leetcode.com/problems/lru-cache/)** — *Medium*

**Difficulty:** Medium — but a *rite-of-passage* design problem; expect it anywhere.

**Restated.** Fixed capacity. `get(key)` returns the value or `−1` and marks it most-recent. `put(key, value)` inserts/updates and, if over capacity, evicts the least-recently-used key. Both must be `O(1)`.

**Sample / expected output.** With capacity `2`, operations `put(1,1)`, `put(2,2)`, `get(1)`, `put(3,3)`, `get(2)` produce observable get-results `[1, -1]`.

**Constraints and clues.** Both operations must be constant time, including eviction. That guarantee rules out scanning for the oldest key and rules out moving elements in an array list.

**Trigger.** *"O(1) get and put" + "evict least-recently-used"* → **hash map for lookup + doubly-linked list for recency.** No single structure does both; you compose them.

**Brute force first.** A list with timestamps: `get`/`put` scan for the min timestamp to evict — `O(n)`. The `O(1)` requirement explicitly rules this out, which is the hint to combine two structures.

**Key insight.** The DLL orders nodes by recency; the map jumps to any node in `O(1)`. Touching a node = unlink + push to front (`O(1)` because a node knows its neighbours); eviction = drop the tail. **Both structures must be kept in sync on every mutation.**

**Competing algorithms.** `LinkedHashMap(accessOrder=true)` is concise production Kotlin/JVM code, but a hand-rolled map + DLL demonstrates the invariant. A heap of timestamps leaves stale entries or needs indexed deletion and gives `O(log n)`, so it misses the required bound.

**Correctness idea.** Maintain the invariant that the list contains exactly the map's nodes in most-recent to least-recent order. `get` and overwrite move the touched node to the front; insertion adds a new front; therefore, if capacity is exceeded, `tail.prev` is exactly the key that has gone untouched longest.

**Solution.** The hand-rolled `LRUCache` from the [LRU section](#-lru-and-lfu-caches) (dummy head/tail sentinels, `remove` + `addFront`, evict `tail.prev`, `map.remove(lru.key)`).

**Step-by-step state/code walkthrough**, capacity 2: `put(1,1)`, `put(2,2)`, `get(1)`→1 (1 now MRU), `put(3,3)` evicts key 2 (LRU), `get(2)`→−1.

| Step | List (MRU→LRU) | Map keys | Note |
|---|---|---|---|
| `put(1,1)` | 1 | {1} | |
| `put(2,2)` | 2, 1 | {1,2} | |
| `get(1)` | 1, 2 | {1,2} | 1 moved to front |
| `put(3,3)` | 3, 1 | {1,3} | 2 evicted (was LRU) |
| `get(2)` | 3, 1 | {1,3} | returns −1 |

**Complexity.** `get`/`put` `O(1)`; space `O(capacity)`.

**Variants.** LFU Cache (LC 460 — frequency buckets); `LinkedHashMap(accessOrder=true)` shortcut; thread-safe variant (mention `ConcurrentHashMap` + locking or `ConcurrentLinkedDeque`).

### 🧩 Worked: 4. Range Sum Query — Mutable (LC 307) ⭐

🔗 **[LeetCode 307 · Range Sum Query - Mutable](https://leetcode.com/problems/range-sum-query-mutable/)** — *Medium*

**Difficulty:** Medium — the gateway to Fenwick / segment tree.

**Restated.** Support `update(index, val)` (set element) and `sumRange(l, r)` (inclusive sum), interleaved, many times.

**Sample / expected output.** Starting from `[1,3,5]`, `sumRange(0,2)` returns `9L`; after `update(1,2)`, the same query returns `8L`.

**Constraints and clues.** Updates and queries are both frequent. Values may be negative, and sums can exceed `Int`, so the backing structure and this teaching API return `Long`.

**Trigger.** *"Range sum" + "the array changes between queries"* → **Fenwick tree** (invertible aggregate, prefix sums) or segment tree. A prefix-sum array is `O(1)` query but `O(n)` update — the mutability kills it.

**Brute force first.** Plain array: `update` `O(1)`, `sumRange` `O(n)`. Or prefix sums: `sumRange` `O(1)`, `update` `O(n)`. Either way one operation is `O(n)`; with both frequent, that's too slow.

**Key insight.** A BIT makes **both** `O(log n)`. Since it stores *deltas*, feed it `val − old` and cache the current values to compute the delta.

**Competing algorithms.** A segment tree has the same asymptotic bounds and generalises to min/max or range assignment, but uses more code and memory. A prefix-sum array wins only when updates disappear. Square-root decomposition is a simpler fallback with roughly `O(√n)` operations.

**Correctness idea.** The BIT always represents the current array because every assignment is converted to the exact difference `new-old` and added to every responsibility range containing the index. `prefix(r)-prefix(l-1)` cancels elements before `l`, leaving exactly `[l..r]`.

**Solution.**

```kotlin
class NumArray(nums: IntArray) {
    private val n = nums.size
    private val bit = FenwickTree(n)                  // template from the Fenwick section
    private val cur = IntArray(n)
    init { for (i in 0 until n) update(i, nums[i]) }

    fun update(index: Int, value: Int) {
        val delta = value.toLong() - cur[index].toLong() // widen before subtracting
        cur[index] = value
        bit.update(index + 1, delta)                  // +1: BIT is 1-indexed
    }

    fun sumRange(l: Int, r: Int): Long =
        bit.rangeSum(l + 1, r + 1)                    // keep the full Long result
}
```

> 💡 LeetCode's required wrapper returns `Int` because that problem's contract says each answer fits in a signed 32-bit integer. Outside that contract, narrowing with `.toInt()` can silently wrap; keep `Long`, as above.

**Step-by-step state/code walkthrough**, `nums=[1,3,5]`: construction calls `update` with deltas `+1,+3,+5`; `sumRange(0,2)` computes `prefix(3)-prefix(0)=9`; assigning index `1` to `2` computes delta `−1` and updates BIT positions `2`; the next prefix is `8`.

**Complexity.** `update` and `sumRange` both `O(log n)`; space `O(n)`.

**Variants.** Range Sum Query 2D — Mutable (LC 308, 2-D BIT); Range Sum with **range** updates (difference-array BIT / lazy segment tree); My Calendar III (LC 732).

### 🧩 Worked: 5. Count of Smaller Numbers After Self (LC 315) ⭐

🔗 **[LeetCode 315 · Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/)** — *Hard*

**Difficulty:** Hard — the archetypal "BIT for counting" problem; also solvable with a merge-sort or segment tree.

**Restated.** For each `nums[i]`, count how many elements to its **right** are strictly smaller.

**Sample / expected output.** For `[5,2,6,1]`, return `[2,1,1,0]`.

**Constraints and clues.** Values may be negative or large, so they cannot be used directly as BIT indices. “To the right” suggests reversing the scan; “strictly smaller” means query `rank-1`, not `rank`.

**Trigger.** *"Count smaller/greater elements to one side"* → **BIT/segment tree over values** after coordinate compression (or merge sort counting inversions).

**Brute force first.** Nested loops: for each `i`, scan the right — `O(n²)`. Fine for `n ≤ 1000`, TLE beyond.

**Key insight.** Sweep **right-to-left**, maintaining a BIT indexed by *value rank*. Before inserting `nums[i]`, query how many already-seen values (all to its right) have a smaller rank — that's `prefixSum(rank − 1)`. Then insert `nums[i]`. Coordinate-compress values to `1..k` first so ranks fit the BIT.

**Competing algorithms.** Modified merge sort also gives `O(n log n)` and naturally counts how many right-half elements move before each original index; it avoids a BIT but has trickier index bookkeeping. A segment tree is more general but heavier. A balanced ordered multiset needs subtree sizes, which Kotlin's standard `TreeMap` does not provide.

**Correctness idea.** Before processing index `i`, the BIT contains exactly the multiset `nums[i+1..]`, counted by compressed rank. Thus the prefix through `rank(nums[i])-1` counts exactly the right-side values strictly smaller than `nums[i]`; inserting afterward preserves the invariant for `i-1`.

**Solution.**

```kotlin
fun countSmaller(nums: IntArray): List<Int> {
    val sorted = nums.toSortedSet().toIntArray()          // distinct sorted values
    fun rank(x: Int): Int {                               // 1-based compressed index
        var lo = 0; var hi = sorted.size - 1
        while (lo < hi) { val m = (lo + hi) ushr 1; if (sorted[m] < x) lo = m + 1 else hi = m }
        return lo + 1
    }
    val bit = FenwickTree(sorted.size)
    val res = IntArray(nums.size)
    for (i in nums.indices.reversed()) {                  // right-to-left
        val r = rank(nums[i])
        res[i] = bit.prefixSum(r - 1).toInt()             // seen-so-far with smaller value
        bit.update(r, 1L)                                 // record this value's occurrence
    }
    return res.toList()
}
```

**Step-by-step state/code walkthrough**, `nums=[5,2,6,1]`, ranks `{1→1,2→2,5→3,6→4}`. Right-to-left: `1`→`pre(0)=0`, insert rank 1; `6`→`pre(3)=1`, insert rank 4; `2`→`pre(1)=1`, insert rank 2; `5`→`pre(2)=2`, insert rank 3 → `[2,1,1,0]`. ✓

**Complexity.** `O(n log n)` time (compression + `n` BIT ops), `O(n)` space.

**Variants.** Count of Range Sum (LC 327); Reverse Pairs (LC 493, `nums[i] > 2·nums[j]`); Create Sorted Array through Instructions (LC 1649); classic **inversion count**.

### 🧩 Worked: 6. Maximum XOR of Two Numbers in an Array (LC 421) ⭐

🔗 **[LeetCode 421 · Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/)** — *Medium*

**Difficulty:** Medium (Hard to see) — the canonical **binary trie** problem.

**Restated.** Find the maximum `nums[i] XOR nums[j]` over all pairs.

**Sample / expected output.** For `[3,10,5,25,2,8]`, return `28`, achieved by `5 XOR 25`.

**Constraints and clues.** Inputs are non-negative integers; the fixed machine-word width makes a trie query a constant number of bit steps. XOR value is decided lexicographically from the most significant bit.

**Trigger.** *"Maximum XOR of a pair"* → **binary trie** with a greedy bit-walk (or the hash-prefix trick).

**Brute force first.** All pairs: `O(n²)`. For `n` up to 2·10⁴ that's 4·10⁸ — borderline TLE and clearly the thing to beat.

**Key insight.** Insert every number's 32-bit path into a binary trie; for each number, greedily walk toward the **opposite** bit at each level to maximise the XOR. Higher bits dominate, so greedy is optimal.

**Competing algorithms.** The prefix-set method builds the answer from high bit to low bit using the test `prefix XOR candidate` and uses `O(n)` auxiliary space without trie nodes; it is often shorter but less reusable for bounded/offline queries. All-pairs comparison is simpler but quadratic.

**Correctness idea.** At bit `b`, obtaining XOR bit `1` contributes `2^b`, which exceeds the maximum contribution of all lower bits combined. Therefore, whenever an opposite-bit branch exists, every optimal partner must prefer it over a same-bit branch; if it does not exist, the same-bit branch is forced.

**Solution.** The `BinaryTrie` + `findMaximumXOR` from the [binary-trie section](#-binary-trie--maximum-xor-of-two-numbers-lc-421) — insert each number, then query its best partner as you go.

**Step-by-step state/code walkthrough**, `nums=[3,10,5,25,2,8]`: after the earlier values are inserted, query `25 (11001₂)` from high bit to low bit. Prefer `0` against its leading `1`, then prefer opposite branches whenever present; the surviving path spells `5 (00101₂)`. The accumulated XOR bits are `11100₂ = 28`, which becomes the running maximum.

**Complexity.** `O(32n) = O(n)` time, `O(32n)` trie space — beats `O(n²)`.

**Variants.** Maximum XOR With an Element From Array (LC 1707, offline + bound); count pairs with XOR in a range; Maximum Genetic Difference Query (LC 1938, trie on a tree path).

### 📋 The rest — recognise the trigger, then drill

| # | Problem | Diff | Trigger phrase | Key insight | Complexity |
|---|---|---|---|---|---|
| 211 | Add and Search Word ⭐ | Med | `.` wildcard match | Trie + DFS branching on `.` | `O(L)` avg, `O(N·L)` all-dots |
| 212 | [Word Search II](https://leetcode.com/problems/word-search-ii/) ⭐ | Hard | grid + many words | One trie, one grid DFS; prune found leaves | `O(cells·4^L)` bounded by trie |
| 648 | [Replace Words](https://leetcode.com/problems/replace-words/) | Med | dictionary roots | Trie; stop at shortest `isEnd` root | `O(total chars)` |
| 720 | [Longest Word in Dictionary](https://leetcode.com/problems/longest-word-in-dictionary/) | Med | "every prefix is a word" | Trie; DFS only `isEnd` children | `O(total chars)` |
| 677 | [Map Sum Pairs](https://leetcode.com/problems/map-sum-pairs/) | Med | prefix sum of values | Store a running aggregate at each prefix; update by `new-old` | `O(L)` |
| 684 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) ⭐ | Med | "find the extra edge" | DSU; first `union` returning false | `O(n·α)` |
| 685 | [Redundant Connection II](https://leetcode.com/problems/redundant-connection-ii/) | Hard | directed + extra edge | Two-candidate case analysis | `O(n·α)` |
| 721 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) ⭐ | Med | "merge by shared email" | DSU over emails, group by root | `O(NK·α + sort)` |
| 990 | Satisfiability of Equations | Med | `==` / `!=` constraints | Union `==`, then verify `!=` | `O(n·α)` |
| 305 | [Number of Islands II](https://leetcode.com/problems/number-of-islands-ii/) | Hard | streamed land additions | Online DSU; `components±` per add | `O(k·α)` |
| 778 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | Hard | "minimum time to connect" | Sort cells by height + DSU (or Dijkstra) | `O(n² log n)` |
| 399 | [Evaluate Division](https://leetcode.com/problems/evaluate-division/) ⭐ | Med | ratios `a/b` transitive | Weighted DSU; multiply along path | `O(q·α)` |
| 460 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) | Hard | evict least-frequently-used | Freq buckets of LRU lists + `minFreq` | `O(1)` |
| 729 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) ⭐ | Med | "book if no overlap" | `TreeMap` floor/ceiling neighbours | `O(log n)` per booking |
| 731 | [My Calendar II](https://leetcode.com/problems/my-calendar-ii/) | Med | reject triple-booking | Sweep-line deltas in a `TreeMap` | `O(n)` per booking |
| 220 | [Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/) | Med | within value `t` and index `k` | `TreeSet` window + `ceiling` (or buckets) | `O(n log k)` |
| 715 | [Range Module](https://leetcode.com/problems/range-module/) | Hard | track/query covered ranges | `TreeMap` of intervals, merge on add | `O(log n)` amortised |
| 1483 | [Kth Ancestor of a Tree Node](https://leetcode.com/problems/kth-ancestor-of-a-tree-node/) | Hard | repeated ancestor jumps | Binary lifting `up[k][v]` | build `O(n log n)`, query `O(log n)` |
| 28 | Implement strStr() ⭐ | Easy | substring search | KMP prefix function | `O(n+m)` |
| 1206 | [Design Skiplist](https://leetcode.com/problems/design-skiplist/) | Hard | ordered set from scratch | Randomised level promotion | `O(log n)` expected |

> 💡 **How to use this table:** cover the last three columns and try to name the structure from the *trigger* alone. That reflex — statement → structure — is the entire subject of the next chapter.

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

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [19 · Math and Number Theory](19-math-and-number-theory.md) | [README](README.md) | [21 · Pattern Recognition](21-pattern-recognition.md) |
