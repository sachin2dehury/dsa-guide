# 18 · Bit Manipulation

> **A number is also a row of switches.** Inside the machine, 13 is `1101`: four switches, three of them on. Look at numbers in that way, and some problems that seemed to need a set, a counter or an extra array need one variable.

You have used this as a user of Android many times. `FLAG_ACTIVITY_NEW_TASK or FLAG_ACTIVITY_CLEAR_TASK` puts two yes/no settings into one `Int`. This chapter explains how that works, builds the small set of tricks from the reason each is needed, and then uses them on problems.

You need arrays and hashing from chapters [04](04-arrays-and-strings.md) and [05](05-hashing.md). [Chapter 17](17-dynamic-programming.md#family-7--bitmask-dp) sent you here for sets stored as numbers; that is the section [Bitmask as a set](#bitmask-as-a-set).

**First reading:** binary and negative numbers, the operators, the single-bit operations, the two lowest-bit tricks, XOR up to Missing Number, and the bitmask as a set, with worked problems 1–4. **Second reading:** Single Number II and III, submasks, arithmetic without operators, the practical idioms, and worked problems 5 and 6.

**In this chapter:**
[Binary & two's complement](#binary-and-twos-complement) ·
[Truth tables](#truth-tables-and-what-each-operator-buys-you) ·
[Kotlin's bitwise operators](#kotlins-bitwise-operators) ·
[Essential idioms](#the-essential-idioms) ·
[XOR toolkit](#xor-as-a-toolkit) ·
[Bitmask as a set](#bitmask-as-a-set) ·
[Arithmetic without operators](#arithmetic-without-operators) ·
[More idioms](#more-practical-idioms) ·
[When it matters](#where-bit-tricks-earn-their-keep) ·
[Decode the question](#decoding-a-bit-manipulation-question) ·
[Check yourself](#check-yourself) ·
[Problem set](#-problem-set--bit-manipulation) ·
[Problem index](#-problem-index)

---

## Binary and two's complement

### How integers are actually stored

In the number 352, the digits have places worth 100, 10 and 1: 3 · 100 + 5 · 10 + 2 · 1. Each place is worth ten times the one to its right, because there are ten digits. A computer has only two digits, 0 and 1, so each place is worth *twice* the one to its right: …, 16, 8, 4, 2, 1. A digit of this kind is a **bit**.

**Reading** `1101`: 8 + 4 + 0 + 1 = 13.

**Writing** 13: which is the largest place that fits? 8, leaving 5. Then 4, leaving 1. 2 does not fit. 1 fits, leaving 0. So 1, 1, 0, 1. Or from the other side: divide by 2 again and again and note the remainders. 13 is odd → 1; 6 is even → 0; 3 is odd → 1; 1 is odd → 1. Read from the last to the first: `1101`.

Bits are numbered from the right, starting at 0, so bit `i` is worth `2^i`. In 13, the bits 0, 2 and 3 are 1. We say they are **set**. The rightmost bit is the *lowest* or least significant, and the leftmost the *highest*.

A Kotlin `Int` always has 32 bits; in a small positive number most of them are zeros on the left. In Kotlin you can write a number in binary as `0b1101`, and print one with `13.toString(2)`. The code `0x` introduces hexadecimal, base 16, in which one digit stands for exactly four bits: `0xFF` is `1111_1111`, 255.

| Kotlin type | Bits | Signed? | Range |
|-------------|------|---------|-------|
| `Byte`  | 8  | yes | −128 … 127 |
| `Short` | 16 | yes | −32,768 … 32,767 |
| `Int`   | 32 | yes | −2,147,483,648 … 2,147,483,647 |
| `Long`  | 64 | yes | −2⁶³ … 2⁶³−1 |

### Two's complement: the mechanism

How can a row of switches be negative? One could use the leftmost bit as a minus sign. But then the machine would need a separate way to add when the signs differ, and there would be two zeros, +0 and −0.

Ask instead what −1 *should* be. It is the number that gives 0 when you add 1. With 8 bits, to keep the picture small:

```text
   ????_????
 + 0000_0001
 -----------
   0000_0000
```

Try all ones. 1 + 1 is 2, which is `10` in binary: write 0, carry 1. The next column is again 1 + 1, so again 0, carry 1. The carry runs through all the columns and falls off the left end, because there is no ninth switch. What remains is `0000_0000`. So `1111_1111` *is* −1. It is the same as a kilometre counter: turn it back one step from 000000, and it shows 999999.

How do we get −5? Flip every bit of 5. A number plus its flipped version has a 1 in every column, so the sum is all ones, which is −1. So (flipped 5) = −1 − 5 = −6, and one more is −5:

> **To negate `x`, flip every bit and add 1.** In Kotlin, `-x == x.inv() + 1`.

This way of storing negative numbers is called **two's complement**. Every negative number has a 1 in the leftmost bit, so that bit is called the **sign bit**. Put another way: in an `Int`, bit 31 is worth −2³¹ and all the others keep their usual positive value.

```mermaid
flowchart LR
    A["x = 0000_0101  (5)"] --> B["inv(x): flip all bits<br/>1111_1010"]
    B --> C["add 1<br/>1111_1011"]
    C --> D["result = -5"]
```

### 🧠 Why two's complement — it makes addition *uniform*

The point of the design is that **one adder does everything**. To compute 7 − 5, add 7 and the pattern for −5:

```text
   0000_0111      7
 + 1111_1011     -5
 -----------
 1 0000_0010      2      (the 1 on the left falls off)
```

The machine never looks at the signs. That is why every ordinary processor stores integers in this way. In general, with `n` bits, −b is stored as `2ⁿ − b`, so `a + (2ⁿ − b)` is `a − b` with an extra `2ⁿ`. If the result is not negative, that extra falls off as the carry. If it is negative, as in 3 − 5, nothing falls off: 3 + 251 = 254, and 254 = 2⁸ − 2 is just the pattern for −2.

**The odd one out.** There are as many patterns with a leading 1 as with a leading 0, and zero belongs to the second group. So there is one more negative number than there are positive ones: −2,147,483,648 to 2,147,483,647. The smallest `Int` has no positive partner. `-Int.MIN_VALUE` overflows and gives `Int.MIN_VALUE` again, and so does `abs(Int.MIN_VALUE)`. Remember this one case; it is behind many overflow bugs, including the one in [Divide Two Integers](#-worked-6-divide-two-integers-29).

**⚠️ Trap — overflow is silent.** Kotlin `Int` arithmetic **wraps** on overflow
(no exception), exactly like Java. `Int.MAX_VALUE + 1 == Int.MIN_VALUE`. That
wrap is usually a bug — but it is precisely what makes the operator-free adder in
[Sum of Two Integers](#-worked-3-sum-of-two-integers-371) correct.

> 🏭 **Where this is actually used.** Two's complement is the signed-integer format
of essentially every modern CPU. A counter of milliseconds in an `Int` wraps round to a negative number after about 24.9 days, a bug that has been found in real products. Use `Long` for times and sizes, or `Math.addExact`, which throws an exception instead of wrapping.

> 📖 **Go deeper:** [Two's complement (Wikipedia)](https://en.wikipedia.org/wiki/Two%27s_complement) ·
> [Kotlin · Numbers](https://kotlinlang.org/docs/numbers.html)

---

## Truth tables and what each operator buys you

Suppose an app keeps four settings in one number: bit 0 for dark mode, bit 1 for sound, bit 2 for sync, bit 3 for beta features. The value `1101` means dark mode, sync and beta. To switch one setting without disturbing the others, we need operations that treat every column by itself. There are three for two numbers and one for a single number:

| a | b | `a and b` | `a or b` | `a xor b` | `a.inv()` (of a) |
|---|---|-----------|----------|-----------|------------------|
| 0 | 0 | 0 | 0 | 0 | 1 |
| 0 | 1 | 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 1 | 1 | 0 |
| 1 | 1 | 1 | 1 | 0 | 0 |

In words: `and` gives 1 if *both* are 1; `or` if *at least one* is; `xor` ("exclusive or") if they are *different*. `inv` turns every bit into its opposite. No column influences its neighbour, and nothing is carried.

With `1101` and the pattern `0100`, which has a 1 only at sync:

```text
      1101           1101           1101
  and 0100        or 0100       xor 0100
  --------        -------       --------
      0100           1101           1001
   is sync on?    switch it on    flip it
```

A number that is built to pick out certain columns, like `0100`, is called a **mask**. `and` with a mask *keeps* those columns and clears the rest. `or` *switches them on*. `xor` *flips* them. Most tricks below consist of making the right mask.

To make a mask, **shift** a 1 to the right place: `1 shl 2` moves it two places to the left and gives `100`. Each place to the left doubles the value, so `1 shl 5` is 32. Shifting right halves it: `1101 shr 1` is `110`, and the last bit falls off. There are two right shifts, which differ only for negative numbers: `shr` fills the free places on the left with copies of the sign bit, so a negative number stays negative; `ushr` fills them with zeros and treats the number as a plain row of 32 switches.

| Operator | One-line job | Canonical use |
|----------|--------------|---------------|
| `and` | **keep / clear** bits — output 1 only where *both* are 1 | mask off unwanted bits (`x and 0xFF`), test a bit, clear a bit |
| `or` | **set** bits — output 1 where *either* is 1 | turn a bit on, merge two bit-sets (union) |
| `xor` | **toggle / compare** — output 1 where the two *differ* | flip a bit, find differences, cancel duplicates |
| `inv()` | **complement** — flip every bit | build "all bits except these", form negatives |
| `shl` | **× 2ⁿ / build masks** — slide left, zero-fill | `1 shl i` = a mask with only bit `i` set; multiply by powers of two |
| `shr` | arithmetic right shift — slide right, sign-extend | divide a **non-negative** value by `2ⁿ`; for negatives it rounds down, not toward zero |
| `ushr` | **÷ 2ⁿ (unsigned) / iterate bits** — slide right, zero-fill | walk 32 bits, average without overflow |

> 🏭 **Where this is actually used.** Masking and shifting is how binary file and
network formats get read: pulling the version, flags and TTL out of an IPv4
header, or the exponent and mantissa out of a floating-point word, is exactly
"select these bit columns". Graphics code does the same to pack and unpack the
red, green, blue and alpha channels held in a single 32-bit pixel.

---

## Kotlin's bitwise operators

### ⚠ The Kotlin-specific stumble

Most articles on bits use C or Java. **Kotlin has no `&`, `|`, `^`, `~`, `<<`, `>>` or `>>>`.** It has functions with names, written between the two numbers:

| Operation | C / Java | **Kotlin** | Kind |
|-----------|----------|------------|------|
| AND | `a & b` | `a and b` | infix fun |
| OR | `a \| b` | `a or b` | infix fun |
| XOR | `a ^ b` | `a xor b` | infix fun |
| NOT (complement) | `~a` | `a.inv()` | **member fun**, not infix |
| Left shift | `a << n` | `a shl n` | infix fun |
| Arithmetic (signed) right shift | `a >> n` | `a shr n` | infix fun |
| Logical (unsigned) right shift | `a >>> n` | `a ushr n` | infix fun |

Notes that bite:

- **`inv()` is a call, not an operator**: write `x.inv()`, never `~x` or `inv x`.
- **`shr` sign-extends** (fills the vacated top bits with copies of the sign bit),
  matching Java `>>`. **`ushr` zero-fills**, matching Java `>>>`. Use `ushr` when
  the `Int` is really a bag of 32 bits (e.g. reversing bits, hashing). For
  non-negative values, `x shr k` equals `x / 2^k`; for negative values it rounds
  toward negative infinity, unlike Kotlin integer division, which truncates
  toward zero (`-3 shr 1 == -2`, but `-3 / 2 == -1`).
- **There is no unsigned *left* shift.** `shl` is the only left shift — a left
  shift fills from the right with zeros regardless of sign, so no distinction is
  needed.
- **Of the ordinary number types, only `Int` and `Long` have all these functions.** (The unsigned types `UInt` and `ULong`, which have no negative numbers, have them too; there `shr` fills with zeros.) `Byte` and `Short` do **not**
  have `shl`/`shr`/`ushr` (and their `and`/`or`/`xor` usage is awkward); promote
  to `Int` first, e.g. `(b.toInt() and 0xFF)` to read a byte as unsigned 0–255.

```kotlin
fun main() {
    val first = 0b1100          // 12
    val second = 0b1010         // 10
    println(first and second)   // 8   (0b1000)
    println(first or second)    // 14  (0b1110)
    println(first xor second)   // 6   (0b0110)
    println(first.inv())        // -13 (all 32 bits flipped)
    println(1 shl 4)            // 16
    println(-8 shr 1)           // -4  arithmetic: sign preserved
    println(-8 ushr 28)         // 15  logical: top bits become 0
}
```

### ⚠ Precedence — the parenthesis rule

All of these functions have the same rank, below `+ - * /` and above comparisons such as `==`. Two consequences:

1. **Arithmetic binds tighter than bitwise.** So `1 shl n - 1` parses as
   `1 shl (n - 1)`, *not* `(1 shl n) - 1`. These differ a lot:
   `1 shl (3-1) = 4` vs `(1 shl 3) - 1 = 7` (the all-ones mask). If you want the
   mask, you **must** write `(1 shl n) - 1`.

2. **Bitwise ops don't have the "natural" grouping you expect** — they are just
   left-to-right among equals. `x or 1 shl i` parses as `(x or 1) shl i`, which is
   almost never what you mean. You want `x or (1 shl i)`.

> **Rule of thumb: parenthesise every shift.** In this chapter every idiom is
> written with explicit parentheses for exactly this reason.

**⚠️ Range trap.** `until`, `..`, and `step` interact with this too. In
`0 until 1 shl n`, both `until` and `shl` are infix at the same level, so it binds
as `(0 until 1) shl n` — a type error. Write `0 until (1 shl n)`.

### The shift-count is taken modulo the width

**⚠️ Trap.** For `Int`, only the **low 5 bits** of the shift amount are used
(`count and 31`); for `Long`, the low 6 bits (`count and 63`). So:

```kotlin
fun main() {
    println(1 shl 32)   // 1, NOT 0  — 32 and 31 == 0, so it shifts by 0
    println(1 shl 31)   // -2147483648  (Int.MIN_VALUE, the sign bit)
}
```

This kills the naïve "full-width mask" `(1 shl 32) - 1` for `Int` (it evaluates to
`1 - 1 = 0`). To get all 32 ones, use `-1` (every bit set) or `0.inv()`; to build a
64-bit mask, work in `Long` (`1L shl 40`). **Always append `L` when the shift can
exceed 31** — `1 shl 40` silently becomes `1 shl 8`.

> 📖 **Go deeper:** [Kotlin · Numbers](https://kotlinlang.org/docs/numbers.html) ·
> [Java · Integer](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/Integer.html) ·
> [Kotlin Playground](https://play.kotlinlang.org/) — paste a snippet and print the bits

---

## The essential idioms

You could learn these by heart. It is better to be able to rebuild each from the reason it exists, because interviewers change the details.

### Single-bit operations (test / set / clear / toggle)

Let `i` be a zero-based bit position and `x` the value.

| Goal | Kotlin | Mechanism |
|------|--------|-----------|
| **Test** bit `i` (is it 1?) | `(x shr i) and 1` | slide bit `i` down to position 0, mask off everything above |
| **Set** bit `i` to 1 | `x or (1 shl i)` | `1 shl i` is 1 only at `i`; `or` forces it on, leaves others |
| **Clear** bit `i` to 0 | `x and (1 shl i).inv()` | the mask is 1 everywhere *except* `i`; `and` keeps all but `i` |
| **Toggle** bit `i` | `x xor (1 shl i)` | `xor` with a lone 1 flips exactly that bit |
| **Test** (alternative) | `x and (1 shl i) != 0` | non-zero result ⇒ the bit was set |

```kotlin
fun testBit(x: Int, i: Int)  = (x shr i) and 1          // 0 or 1
fun setBit(x: Int, i: Int)   = x or (1 shl i)
fun clearBit(x: Int, i: Int) = x and (1 shl i).inv()
fun toggleBit(x: Int, i: Int)= x xor (1 shl i)
```

**🐛 Bugs & edge cases.** `1 shl i` for `i in 0..30` is safe; `1 shl 31` is the
*negative* sign bit (fine as a mask, surprising if printed); `i >= 32` wraps
(garbage). For 64-bit work use `1L shl i`. And remember the precedence rule: the
parentheses around `(1 shl i)` are **mandatory**. In Kotlin, named infix operators
(`and`, `or`, `xor`, `shl`, `shr`, `ushr`) have **higher** precedence than `==` and
`!=` (unlike C/Java `&`), so `x and (1 shl bit) != 0` parses as
`(x and (1 shl bit)) != 0`.

### `x and (x - 1)` clears the lowest set bit

**The need.** How many 1s does a number have? You can test all 32 places one after the other. But for `1000_0000_0000_0001`, nearly all of those steps look at zeros. It would be good to jump from one 1 to the next. For that, we need a way to *remove the lowest 1*, wherever it is.

**The idea.** What happens when you subtract 1? With decimal numbers, 5000 − 1 = 4999: the zeros at the end turn into nines, and the last digit that is not zero falls by one. In binary, `1000 − 1 = 0111`: the zeros at the end turn into ones, and the lowest 1 turns into 0. Everything to the left stays as it was. So `x` and `x − 1` agree above the lowest 1, and are opposite from there down. `and` keeps the common part and clears the rest.

**The same with symbols.** Look at where the lowest set bit lives.
Write `x` as `⟨high⟩ 1 0…0` — some high bits, then the lowest `1`, then `k` zeros.
Subtracting 1 forces a **borrow** that ripples through those `k` trailing zeros:

- each trailing `0` becomes `1` (it had to borrow), and
- the lowest `1` becomes `0` (it satisfied the borrow),
- the high bits are untouched.

So `x - 1 = ⟨high⟩ 0 1…1`. Now `and` them: the high bits match themselves, the
lowest-set position is `1 and 0 = 0`, and the trailing positions are `0 and 1 = 0`.
**Net effect: the lowest set bit is turned off and nothing else changes.**

```mermaid
flowchart TD
    A["x        = 0011_1100  (60)"] --> B["x - 1     = 0011_1011  (59)"]
    B --> C["borrow flips the lowest 1 to 0<br/>and the zeros below it to 1"]
    C --> D["x and (x-1) = 0011_1000  (56)"]
    D --> E["the lowest set bit (value 4) is gone"]
```

This one line powers **Brian Kernighan's popcount** (short for *population count*
— the number of 1 bits in a value) and the **power-of-two test**.

### `x and (-x)` isolates the lowest set bit

**The need.** Sometimes you want that lowest 1 by itself, as a mask: to split numbers into two groups, or to try the free columns of a chessboard one by one.

**🧠 Why it works.** Flip all the bits of `x`: the zeros at the end become ones, and the lowest 1 becomes 0. Add 1: the ones at the end carry over and become zeros again, and the carry stops exactly at the place of the lowest 1. So in `-x` the end looks as in `x`, and everything above is flipped. For 12 with 8 bits: `0000_1100` and `1111_0100`. Only one column has a 1 in both. With symbols: `-x == x.inv() + 1`. Take the same
`x = ⟨high⟩ 1 0…0`. Flipping gives `⟨~high⟩ 0 1…1`; adding 1 makes the trailing
`1`s carry, turning them back to `0` and flipping the lone `0` (at the lowest-set
position) to `1`: `-x = ⟨~high⟩ 1 0…0`. The high bits of `x` and `-x` are
complements (so they `and` to 0), the trailing zeros match (0), and **only the
lowest-set position is `1` in both**. Therefore `x and (-x)` is a value with a
single bit — the lowest set bit of `x`.

```kotlin
fun main() {
    val x = 60                  // 0011_1100
    println(x and (x - 1))      // 56  -> lowest set bit cleared
    println(x and (-x))         // 4   -> lowest set bit isolated
}
```

**💡** These are duals: `x and (x-1)` **removes** the lowest set bit; `x and (-x)`
**extracts** it. Together they let you iterate set bits (`x -= x and (-x)` peels
them off one at a time). Kotlin exposes the extraction directly as
`x.takeLowestOneBit()`.

### Power-of-two test

A positive power of two has **exactly one** set bit, so clearing that bit yields 0:

```kotlin
fun isPowerOfTwo(x: Int): Boolean = x > 0 && (x and (x - 1)) == 0
```

**⚠️ The `x == 0` caveat.** `0 and (0 - 1) == 0` is *true*, but `0` is **not** a
power of two. Likewise negative numbers can slip through the `and (x-1)` test.
**Guard with `x > 0`** — this is the single most common bug in this idiom, and
interviewers deliberately pass `0` and negatives to catch it.

### Counting set bits (population count)

**Brian Kernighan's algorithm** — loop, clearing the lowest set bit each time; the
number of iterations *is* the number of set bits:

> 🌍 **Real-world analogy.** Counting the lit bulbs on a long string of fairy
lights. Instead of walking the whole string and inspecting all 32 sockets, you
repeatedly switch off the *lowest* lit bulb and make a tally mark. When the string
goes dark the tally is your answer — and you did exactly as much work as there
were lit bulbs.

```kotlin
fun popcount(n: Int): Int {
    var x = n
    var count = 0
    while (x != 0) {
        x = x and (x - 1)   // drop the lowest set bit
        count++
    }
    return count
}
```

**Dry run** on `n = 13` (`1101`):

| step | `x` before | `x - 1` | `x` after `x and (x - 1)` | `count` |
|---|---|---|---|---|
| 1 | `1101` (13) | `1100` | `1100` (12) | 1 |
| 2 | `1100` (12) | `1011` | `1000` (8) | 2 |
| 3 | `1000` (8) | `0111` | `0000` (0) | 3 |

`x` is now 0, so the loop ends and the function returns **3**. ✓

**⏱️ Complexity.** One round for each 1 in the number, at most 32. For numbers with few 1s this beats looking at all 32 places. (For a fixed width, both are O(1) on paper.)

**⚠️** Use a `while (x != 0)`, not `while (x > 0)` — a negative `n` has the sign
bit set and `x > 0` would skip it. Kernighan's loop with `!= 0` handles negatives
correctly because it terminates precisely when every bit is cleared.

In practice, reach for the **stdlib** first:

| Kotlin (`Int`/`Long`) | Java | Meaning (for `Int`, returns `0..32`) |
|-----------------------|------|--------------------------------------|
| `x.countOneBits()` | `Integer.bitCount(x)` | number of 1 bits (popcount) |
| `x.countTrailingZeroBits()` | `Integer.numberOfTrailingZeros(x)` | zeros below the lowest 1 (**32 if `x == 0`**) |
| `x.countLeadingZeroBits()` | `Integer.numberOfLeadingZeros(x)` | zeros above the highest 1 (**32 if `x == 0`**) |
| `x.takeHighestOneBit()` | `Integer.highestOneBit(x)` | keep only the top set bit (0 if `x == 0`) |
| `x.takeLowestOneBit()` | `Integer.lowestOneBit(x)` | keep only the bottom set bit — same as `x and (-x)` |
| `x.rotateLeft(k)` / `x.rotateRight(k)` | `Integer.rotateLeft/Right(x, k)` | circular shift |

```kotlin
// Java note: Kotlin renamed these onto the type. There is NO Kotlin stdlib
// "reverse bits" — use java.lang.Integer.reverse(x) for LC 190, or a loop.
val ones           = 12.countOneBits()          // 2   (Java: Integer.bitCount(12))
val trailingZeros  = 8.countTrailingZeroBits()  // 3
val leadingZeros   = 1.countLeadingZeroBits()   // 31
```

**🎤 How interviewers probe.** *"Do it without the builtin"* → Kernighan's loop.
*"O(1) time?"* → the SWAR parallel-bit-count (add bits in pairs, then nibbles,
etc.) — mention it exists; `Integer.bitCount` uses exactly that. *"Count bits for
every number 0..n?"* → DP, see [Counting Bits](#-worked-2-counting-bits-338).

### XOR swap (a party trick — know it, rarely use it)

```kotlin
fun main() {
    var a = 3
    var b = 5
    a = a xor b
    b = a xor b   // (a xor b) xor b == the original a
    a = a xor b   // (a xor b) xor a == the original b  -> swapped
    println("$a $b")   // 5 3
}
```

**🧠 Why it works.** `xor` is its own inverse: `k xor b xor b == k`. **⚠️ It is
broken when both names alias the same storage** (e.g. `swap(arr, i, j)` when
`i == j`): the first XOR zeroes that slot and the value is lost. A plain temp (or
Kotlin's `a = b.also { b = a }`) is clearer, just as fast, and correct. **Reach
for the temp; the XOR swap is a trivia answer, not production code.**

> 🏭 **Where this is actually used.** Population count matters enough to be a
dedicated CPU instruction (`POPCNT` on x86, `CNT` on ARM); database bitmap indexes
use it to size a result set without materialising it, and chess engines use it to
count the pieces held in a 64-bit board mask. The power-of-two test and the
`x and (align - 1)` alignment check turn up in memory allocators and hash-table
resizing, where capacities are deliberately kept to powers of two.

> 📖 **Go deeper:** [Hamming weight (Wikipedia)](https://en.wikipedia.org/wiki/Hamming_weight) ·
> [Bit Twiddling Hacks](https://graphics.stanford.edu/~seander/bithacks.html) ·
> [Java · Integer](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/Integer.html)

---

## XOR as a toolkit

A list holds the numbers of all the people who entered and left a building: `[7, 3, 9, 3, 7]`. Whoever came in and went out appears twice. Who is still inside?

**The slow way** looks for a partner for each number: O(n²). **With a hash set,** add a number when you meet it, and remove it if it is already there. At the end only 9 is left. That is O(n) time, but the set may hold n/2 numbers.

**Do we need to store them?** All we want is that equal numbers *cancel*. An operation with which a number applied twice disappears would do. Look at XOR in one column: 1 xor 1 = 0 and 0 xor 0 = 0. So any number xor itself is 0. And a number xor 0 is itself. A light switch works in the same way: press it twice, and the lamp is as before.

| Property | Statement | Consequence |
|----------|-----------|-------------|
| Self-inverse | `a xor a == 0` | equal values annihilate (cancel to zero) |
| Identity | `a xor 0 == a` | zero is neutral |
| Commutative | `a xor b == b xor a` | order does not matter |
| Associative | `(a xor b) xor c == a xor (b xor c)` | grouping does not matter |

Because order and grouping do not matter, we may imagine the list sorted into pairs: `(7 xor 7) xor (3 xor 3) xor 9 = 0 xor 0 xor 9 = 9`. In general, **XOR-ing a whole list makes every value that appears an even number
of times vanish, leaving the XOR of the odd-count values — regardless of order.**
That single sentence — applied as an **XOR fold**, meaning one accumulator XOR-ed
with every element in turn — solves an entire family.

### Single Number (LC 136) — one lonely value

Every element appears twice except one. XOR everything; the pairs cancel:

```kotlin
fun singleNumber(nums: IntArray): Int {
    var xorSoFar = 0
    for (num in nums) xorSoFar = xorSoFar xor num   // or: nums.reduce { acc, num -> acc xor num }
    return xorSoFar
}
```

`O(n)` time, `O(1)` space — and it beats the hashset approach on memory. See the
full worked treatment [below](#-worked-1-single-number-136).

### Single Number II (LC 137) — every value thrice but one

Now duplicates come in **threes**, so plain XOR won't cancel them. Two strategies:

**(a) Bit-count mod 3.** For each of the 32 bit positions, count how many numbers
have that bit set. Every tripled number contributes 3 (or 0) to each column, so
`count % 3` leaves only the loner's bits:

```kotlin
fun singleNumberII(nums: IntArray): Int {
    var singleValue = 0
    for (bit in 0 until 32) {
        var count = 0
        for (num in nums) count += (num shr bit) and 1
        if (count % 3 != 0) singleValue = singleValue or (1 shl bit)
    }
    return singleValue
}
```

`O(32n)` time, `O(1)` space. It generalises: swap `3` for any `k` where the odd
one appears a number of times not divisible by `k`.

**(b) Two variables, one pass** *(second reading)*. For each column we only need the count *modulo 3*: 0, 1 or 2. That takes two bits. Keep the first bits of all 32 counters together in one number, `ones`, and the second bits in another, `twos`. Then a few operations update all the counters at once:

```kotlin
fun singleNumberII(nums: IntArray): Int {
    var ones = 0
    var twos = 0
    for (x in nums) {
        ones = (ones xor x) and twos.inv()   // add x into "seen once", but not if already "twice"
        twos = (twos xor x) and ones.inv()   // add x into "seen twice", but not if now "once"
    }
    return ones                              // the value seen exactly once
}
```

**🧠 Why it works.** In each column the pair (`twos`, `ones`) goes `00 → 01 → 10 → 00` when a 1 arrives, and stays the same when a 0 arrives. Read the first line as: flip `ones` if the bit is 1, but keep it 0 if the counter is already at 2. The second line does the same for `twos`, using the new `ones`. After all numbers, the columns of the lonely number stand at 1, so it is in `ones`.
**Dry run** on the single bit of value `1`, fed three `1`s then it should reset:

| step | x | new `ones` | new `twos` | state means |
|------|---|-----------|-----------|-------------|
| init | — | 0 | 0 | seen 0× |
| 1 | 1 | 1 | 0 | seen 1× |
| 2 | 1 | 0 | 1 | seen 2× |
| 3 | 1 | 0 | 0 | seen 3× → reset ✓ |

`O(n)` time, `O(1)` space, one pass — the interview-favourite answer.

### Single Number III (LC 260) — two loners

Two values appear once, the rest twice. XOR everything → you get `a xor b` (the
pairs cancel). But how to *separate* `a` and `b`? They differ in at least one bit
(else they'd be equal), and `xorOfBoth = a xor b` has a `1` exactly at each
differing bit. Pick **any** set bit of `xorOfBoth` — the lowest is easy — and use
it to split the
array into two groups: numbers with that bit set vs clear. Each loner falls in a
different group, every pair stays together, so XOR-ing each group isolates one:

```kotlin
fun singleNumberIII(nums: IntArray): IntArray {
    var xorOfBoth = 0
    for (num in nums) xorOfBoth = xorOfBoth xor num   // == firstUnique xor secondUnique
    val lowestDiffBit = xorOfBoth and (-xorOfBoth)    // isolate a lowest differing bit
    var firstUnique = 0
    for (num in nums) if ((num and lowestDiffBit) != 0) firstUnique = firstUnique xor num
    val secondUnique = xorOfBoth xor firstUnique
    return intArrayOf(firstUnique, secondUnique)
}
```

`O(n)` time, `O(1)` space. **💡** The `xorOfBoth and (-xorOfBoth)` step is the
"isolate lowest set bit" idiom doing real work — it hands you a clean 1-bit
splitter.

### Missing Number (LC 268) — the gap in 0..n

An array holds `n` distinct numbers from `0..n` (one missing). XOR the indices
`0..n-1`, the sentinel `n`, and all the values; every present number cancels
against its index, leaving the absent one:

```kotlin
fun missingNumber(nums: IntArray): Int {
    var xorSoFar = nums.size                  // start with n
    for (index in nums.indices) xorSoFar = xorSoFar xor index xor nums[index]
    return xorSoFar
}
```

`O(n)` / `O(1)`, and — unlike the Gauss-sum method `n*(n+1)/2 - sum` — it **cannot
overflow**, which is a nice thing to point out.

### XOR of a contiguous range 0..n

What is `0 xor 1 xor 2 xor … xor n`? You could loop. Work out the first few and look:

| n | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| XOR up to n | 0 | 1 | 3 | 0 | 4 | 1 | 7 | 0 | 8 |

After every fourth number it is 0 again. The reason: four numbers in a row starting at a multiple of 4 differ only in their last two bits, `00, 01, 10, 11`. Their higher bits are equal and appear four times, so they cancel; and `00 xor 01 xor 10 xor 11 = 00`. So only the numbers after the last multiple of 4 count:

```kotlin
fun xorUpTo(n: Int): Int = when (n and 3) {   // n and 3 == n % 4 for n >= 0
    0 -> n
    1 -> 1
    2 -> n + 1
    else -> 0                                  // n % 4 == 3
}
// XOR of [a..b] = xorUpTo(b) xor xorUpTo(a - 1)     (LC 1486 uses this shape)
```

**Dry run.** `xorUpTo(5)`: `5 and 3 == 1 → 1`. Check: `0^1^2^3^4^5 = 1`. ✓
`xorUpTo(7) = 0`; `xorUpTo(6) = 7`. All match a hand XOR.

### Prefix XOR — range queries in O(1)

Just as prefix sums answer range-sum queries, **prefix XOR** answers range-XOR
queries, because XOR is its own inverse (it plays the role subtraction plays for
sums):

```kotlin
// XOR Queries of a Subarray (LC 1310)
fun xorQueries(numbers: IntArray, queries: Array<IntArray>): IntArray {
    val prefix = IntArray(numbers.size + 1)             // prefix[k] = numbers[0] xor .. xor numbers[k-1]
    for (index in numbers.indices) prefix[index + 1] = prefix[index] xor numbers[index]
    return IntArray(queries.size) { queryIndex ->
        val (left, right) = queries[queryIndex]
        prefix[right + 1] xor prefix[left]              // cancels numbers[0..left-1]
    }
}
```

`O(n + q)` time. **🧠** `prefix[right+1] xor prefix[left]` cancels the shared prefix
`numbers[0..left-1]`, leaving exactly `numbers[left] xor … xor numbers[right]`.

### Maximum XOR of Two Numbers (LC 421) — the trie

Which two numbers of a list give the largest XOR? Here nothing cancels; you want two numbers that *differ* in as many high places as possible. This needs a small tree of bits, and is [worked problem 5](#-worked-5-maximum-xor-of-two-numbers-in-an-array-421).

> 🏭 **Where this is actually used.** RAID 5 stores the XOR of its data blocks as a
parity block, so any one failed drive can be rebuilt by XOR-ing the survivors back
together. The same self-inverse property underlies simple checksums and the
one-time pad, where encrypting and decrypting are the identical operation.

> 📖 **Go deeper:** [20 · Binary trie for maximum XOR](20-advanced-data-structures.md#-binary-trie--maximum-xor-of-two-numbers-lc-421) ·
> [26 · Binary trie template](26-templates.md#binary-trie-for-maximum-xor) ·
> [Bitwise operation (Wikipedia)](https://en.wikipedia.org/wiki/Bitwise_operation)

---

## Bitmask as a set

Return to the four settings in one number. They are nothing but a *set*: {dark mode, sync, beta} is `1101`. In the same way, any set of items numbered 0 to 31 fits into an `Int`, with bit `i` saying whether item `i` is in it, and up to 64 items into a `Long`.

What is gained? Compare with a `HashSet<Int>`. Joining two sets is one instruction instead of a loop. The set takes 4 bytes instead of several hundred. And it is a plain number, so it can be an **index into an array**, which is what [bitmask DP](17-dynamic-programming.md#family-7--bitmask-dp) needs.

| Set operation | Bitmask | Note |
|---------------|---------|------|
| empty set | `0` | |
| universe of `n` items | `(1 shl n) - 1` for `n in 0..30`; `Int.MAX_VALUE` for 31; `-1` for 32 | full-width and sign-bit-width masks are explicit special cases |
| add element `i` | `s or (1 shl i)` | |
| remove element `i` | `s and (1 shl i).inv()` | |
| test membership | `(s shr i) and 1 == 1` | |
| union | `a or b` | |
| intersection | `a and b` | |
| difference `a \ b` | `a and b.inv()` | |
| symmetric difference | `a xor b` | |
| size (cardinality) | `s.countOneBits()` | |
| is subset (`a ⊆ b`) | `a and b == a` | |

### Enumerating all subsets

Every integer from `0` to `2ⁿ − 1` **is** a distinct subset of an `n`-element set —
its binary digits say which elements are in. So iterating subsets is just counting:

```kotlin
fun subsets(n: Int): List<List<Int>> {
    require(n in 0..30)                    // 1 shl 31 overflows Int to Int.MIN_VALUE, so use 1L shl n
    val totalSubsets = mutableListOf<List<Int>>()
    for (mask in 0 until (1 shl n)) {      // 0,1,2,…,2ⁿ-1 — parentheses required!
        val chosen = buildList {
            for (index in 0 until n) if ((mask shr index) and 1 == 1) add(index)
        }
        totalSubsets.add(chosen)           // 'chosen' is one subset of {0..n-1}
    }
    return totalSubsets
}
// subsets(3) == [[], [0], [1], [0,1], [2], [0,2], [1,2], [0,1,2]]
```

For `n = 3` the eight masks decode like this — `mask = 0b101` picks items 0 and 2:

| `mask` | bits | `chosen` |
|---:|---|---|
| 0 | `000` | `[]` |
| 1 | `001` | `[0]` |
| 2 | `010` | `[1]` |
| 3 | `011` | `[0, 1]` |
| 4 | `100` | `[2]` |
| 5 | `101` | `[0, 2]` |
| 6 | `110` | `[1, 2]` |
| 7 | `111` | `[0, 1, 2]` |

`O(n · 2ⁿ)` to list them with contents (`2ⁿ` subsets, `O(n)` to read each). This is
the standard solution to **Subsets (LC 78)** and any "try every combination when
`n ≤ ~20`" problem.

`IntRange` cannot express the exclusive upper bound `2³¹`. If a larger mask scan
is genuinely required, use a `Long` counter:

```kotlin
fun scanLongMasks(n: Int) {
    require(n in 0..62)               // 1L shl 63 is negative; a shift of 64 wraps to 1
    var mask = 0L
    val limit = 1L shl n
    while (mask < limit) {
        // process mask
        mask++
    }
}
```

The all-32-bit `Int` universe is `-1`; the 31-low-bit universe is
`Int.MAX_VALUE`. For `Long`, use `Long.MAX_VALUE` for 63 low bits and `-1L` for
all 64. Those masks are useful for set operations, but enumerating all `2³²` or
`2⁶⁴` subsets is not practical.

### Enumerating submasks of a mask

*Second reading.* Sometimes you need every subset **of one particular set**. Say that `mask` holds the tasks still to do, and you want to try every group of them for the next worker. A subset of `mask` is called a *submask*.

**The slow way** runs through all numbers up to `mask` and skips those with a bit outside it. For `mask = 1000_0001`, which is 129, that is 129 numbers to find the three non-empty submasks. **The idea:** count *downwards*, and after each step delete the bits that do not belong to `mask`. The step `(submask - 1) and mask` jumps directly to the next submask:

```kotlin
fun submasks(mask: Int): List<Int> {
    val found = mutableListOf<Int>()
    var submask = mask
    while (submask != 0) {
        found.add(submask)             // submask is a non-empty submask of mask
        submask = (submask - 1) and mask
    }
    return found                       // add 0 yourself if you need the empty submask
}
// submasks(0b1010) == [0b1010, 0b1000, 0b0010]
```

```mermaid
flowchart TD
    A["submask = mask"] --> B{"submask != 0?"}
    B -- yes --> C["process submask"]
    C --> D["submask = (submask - 1) and mask"]
    D --> B
    B -- no --> E["done — also handle empty set 0 if needed"]
```

**🧠 Why it works.** `submask - 1` borrows through the low zero bits; `and mask`
snaps the result back onto the bits `mask` actually owns, skipping the positions
that aren't in `mask`. Every submask is visited exactly once. If `mask` is
non-negative (does not use bit 31), the numeric values decrease; with the sign bit
set, do **not** describe the sequence as signed descending order.

**Dry run** on `mask = 1010` (the set `{1, 3}`):

| step | `submask` | `submask - 1` | `(submask - 1) and mask` | `submask` as a set |
|---|---|---|---|---|
| 1 | `1010` (10) | `1001` | `1000` (8) | `{1, 3}` |
| 2 | `1000` (8) | `0111` | `0010` (2) | `{3}` |
| 3 | `0010` (2) | `0001` | `0000` (0) | `{1}` |

`submask` is now 0, so the loop ends having visited every non-empty submask exactly
once; the empty submask `{}` is the one you handle separately. ✓

**⏱️ Complexity.** Summed over all masks of an `n`-set, submask enumeration is
`O(3ⁿ)` total (each element is independently in: `mask` only, `submask` too, or
neither → 3 choices) — the classic bound behind **bitmask DP** for problems like
"assign tasks to workers" or "smallest set cover". This is the bridge to
[dynamic programming](17-dynamic-programming.md): the DP *state* is a bitmask of
"which items are used", and transitions iterate submasks or single bits.

**🎯 How to recognise a bitmask-set problem.** Constraint `n ≤ 20` (subset scan) or
`n ≤ ~22` for bitmask DP; wording like "each element used at most once", "cover all
targets", "assign every X to some Y", "count/optimise over all subsets". The tiny
`n` with exponential flavour is the tell.

> 🏭 **Where this is actually used.** Unix file permissions are a bitmask — the
`755` in `chmod 755` is three octal digits of read/write/execute bits, tested with
AND. Feature flags, CPU capability registers and the 64-bit "bitboards" inside
chess engines all pack a set of yes/no facts into one integer for the same reason.

> 📖 **Go deeper:** [VisuAlgo · Bitmask](https://visualgo.net/en/bitmask) ·
> [17 · Family 7 · Bitmask DP](17-dynamic-programming.md#family-7--bitmask-dp) ·
> [26 · Bitmask DP template](26-templates.md#bitmask-dp)

---

## Arithmetic without operators

### Sum of Two Integers (LC 371) — a software full-adder

*Second reading.* Add two numbers without using `+`. It sounds like a party game, but it shows what the machine does when *you* write `+`.

Add 2 and 3 on paper, in binary: `010` and `011`. You go column by column and carry. Now do it in two separate steps. First add each column *without* carrying: `001`. Then write down only the carries, each one place to the left: `100`. The sum of these two lines is the answer, and they add up without a carry: `101`, 5.

Two observations:
- **Add ignoring carries** is exactly XOR: `1 + 1 = 0` (carry out), `1 + 0 = 1`,
  `0 + 0 = 0` — the XOR truth table.
- **The carries** are where *both* bits are 1, shifted one position left:
  `(a and b) shl 1`.

Add the partial sum to the carries and repeat until there are no carries left:

```kotlin
fun getSum(a: Int, b: Int): Int {
    var partialSum = a                 // column sums so far, every carry ignored
    var carries = b                    // carries still waiting to be added in
    while (carries != 0) {
        val nextCarries = (partialSum and carries) shl 1  // both 1 -> carry one column left
        partialSum = partialSum xor carries               // add without carrying
        carries = nextCarries                             // adding these may create more
    }
    return partialSum
}
```

```mermaid
flowchart TD
    S["partialSum = a, carries = b"] --> Q{"carries == 0?"}
    Q -- yes --> R["return partialSum"]
    Q -- no --> C["nextCarries = (partialSum and carries) shl 1"]
    C --> U["partialSum = partialSum xor carries"]
    U --> V["carries = nextCarries"]
    V --> Q
```

**Dry run** `getSum(2, 3)` = 5:

| iter | `partialSum` | `carries` | `partialSum and carries` | `nextCarries` |
|------|--------------|-----------|--------------------------|---------------|
| 0 | `010` (2) | `011` (3) | `010` | `100` (4) |
| 1 | `001` (1) | `100` (4) | `000` | `000` (0) |
| 2 | `101` (5) | `000` — stop | — | — |

Return `partialSum = 5`. ✓

**⚠️ Why this terminates and is correct in Kotlin/Java.** Each iteration pushes the
carries strictly *leftward*; after at most 32 rounds any carry falls off the top of
the 32-bit `Int` and `carries` becomes 0. It works for **negatives** too, precisely
because Kotlin `Int` uses two's complement and **overflow wraps silently** — the
same wrap that is a bug elsewhere is the mechanism here. (In a language that traps
on overflow you'd need to mask to 32 bits each step.) Subtraction is
`getSum(a, getSum(b.inv(), 1))` — i.e. `a + (-b)`.

> 🏭 **Where this is actually used.** This *is* the adder inside a CPU's arithmetic
logic unit: ripple-carry and carry-lookahead adders compute exactly these XOR sums
and shifted-AND carries in hardware. The same shift-and-add decomposition is how
multiplication and division are implemented in software on embedded cores that
ship without multiply or divide instructions.

> 📖 **Go deeper:** [Two's complement: the mechanism](#twos-complement-the-mechanism) ·
> [Bitwise operation (Wikipedia)](https://en.wikipedia.org/wiki/Bitwise_operation) ·
> [Bit Twiddling Hacks](https://graphics.stanford.edu/~seander/bithacks.html)

---

## More practical idioms

### Counting Bits for 0..n (LC 338) — DP over bits

Two one-line recurrences, both `O(n)`:

```kotlin
// (a) strip the LOW bit: i in binary is (i shr 1) with one extra low bit
fun countBitsA(n: Int) = IntArray(n + 1).also { dp ->
    for (i in 1..n) dp[i] = dp[i shr 1] + (i and 1)
}

// (b) strip the LOWEST SET bit: i has one more set bit than i and (i-1)
fun countBitsB(n: Int) = IntArray(n + 1).also { dp ->
    for (i in 1..n) dp[i] = dp[i and (i - 1)] + 1
}
```

**🧠 Why (a).** Dropping the last binary digit (`i shr 1`) removes one bit; whether
it was a 1 is `i and 1`. So `bits(i) = bits(i/2) + (i mod 2)`.
**Why (b).** `i and (i-1)` clears exactly one set bit (proved earlier), so
`bits(i) = bits(i with lowest 1 removed) + 1`. Full worked treatment
[below](#-worked-2-counting-bits-338).

### Gray Code (LC 89) — one-bit-apart sequence

The reflected binary (Gray) code of `i` is `i xor (i shr 1)`; consecutive codes
differ in exactly one bit:

> 🌍 **Real-world analogy.** The pattern printed on a rotary position dial. If the
angle were encoded in plain binary, the step from `0111` to `1000` would flip four
tracks at once, and a sensor reading caught mid-transition could report a wildly
wrong angle. Gray code arranges the positions so each step changes exactly one
track, so a mis-timed read is off by at most one position.

```kotlin
fun grayCode(n: Int): List<Int> {
    require(n in 0..30)
    return (0 until (1 shl n)).map { it xor (it shr 1) }
}
```

The guard keeps the `Int` shift bound positive. At `n=31`,
`1 shl 31` is negative, so it cannot be the positive upper bound of `until`; at
`n=32`, JVM shift masking makes `1 shl 32 == 1`. In practice the exponential
output makes the useful `n` much smaller anyway; an application should choose a
stricter memory limit.

**Trace for `n = 2`:**

| index `i` | `i` (2 bits) | `i shr 1` | XOR result | changed bit from previous |
|---:|---|---|---|---|
| 0 | `00` | `00` | `00` (0) | — |
| 1 | `01` | `00` | `01` (1) | bit 0 |
| 2 | `10` | `01` | `11` (3) | bit 1 |
| 3 | `11` | `01` | `10` (2) | bit 0 |

Result: `[0,1,3,2]`, or `[00,01,11,10]`. `O(2ⁿ)` time and output space.
**Why it works:** binary increment flips a suffix of bits; XOR-ing adjacent binary
positions turns that whole suffix change into one Gray-code bit change.
**Alternative:** reflect the `(n-1)`-bit list and prefix the reflected half with
`1`; it produces the same order but uses more explanation/code.

### Bitwise AND of a Range (LC 201) — the common prefix

`AND` of every integer in `[m, n]` equals the **common binary prefix** of `m` and
`n`, padded with zeros. Any bit that changes somewhere in the range gets a 0 into
the AND. Shift both ends right until they agree, counting the shifts, then shift
the shared prefix back:

```kotlin
fun rangeBitwiseAnd(rangeLeft: Int, rangeRight: Int): Int {
    var left = rangeLeft
    var right = rangeRight
    var shift = 0
    while (left != right) {       // strip differing low bits
        left = left shr 1
        right = right shr 1
        shift++
    }
    return left shl shift         // common prefix, low bits zeroed
}
```

**Trace for `[5,7]`:**

| shift count | `left` | `right` | equal? |
|---:|---|---|---|
| 0 | `101` (5) | `111` (7) | no |
| 1 | `10` (2) | `11` (3) | no |
| 2 | `1` | `1` | yes |

Restore the two removed positions: `1 shl 2 = 100₂ = 4`. Directly,
`5 and 6 and 7 = 101 and 110 and 111 = 100`.

`O(log rangeRight)` time, `O(1)` space. **🧠** As you sweep from `m` to `n`, every low bit that isn't shared
takes both values 0 and 1, so its AND is 0; only the untouched high prefix
survives. **Alternative:** while `right > left`, set
`right = right and (right - 1)`; each step clears a changing low bit.
**Pitfall:** this interview contract uses non-negative endpoints. Arithmetic
`shr` is correct there; do not silently generalise numeric intervals across the
signed boundary.

### Powers of two, three, four

```kotlin
fun isPowerOfTwo(x: Int)  = x > 0 && (x and (x - 1)) == 0
fun isPowerOfFour(x: Int) = x > 0 && (x and (x - 1)) == 0 &&
                            (x and 0x5555_5555) != 0        // set bit in an EVEN position
fun isPowerOfThree(x: Int) = x > 0 && 1_162_261_467 % x == 0
```

- **Power of four (LC 342).** It is first a power of two (one set bit), *and* that
  bit sits at an even index (0, 2, 4, …). The mask `0x55555555` is
  `0101…0101` — ones only at even positions — so `x and 0x55555555 != 0` confirms
  the lone bit is even-positioned.
- **Power of three (LC 326).** 3 is **not** a power of two, so no clean bit mask
  exists. Trick: `1162261467` is `3¹⁹`, the **largest** power of three that fits in
  a signed 32-bit `Int`. Any power of three divides it, so `1162261467 % x == 0`
  (with `x > 0`) is the whole test — `O(1)`, no loop, no logs. (A `log`-based test
  risks floating-point rounding.)

| `x` | one set bit? | even-position mask hit? | divides `3^19`? | Result |
|---:|---|---|---|---|
| 0 | misleading clear-bit test, but guard fails | — | — | false for all powers |
| 8 (`1000`) | yes | no (bit 3 is odd) | no | power of 2 only |
| 16 (`1_0000`) | yes | yes (bit 4 is even) | no | power of 2 and 4 |
| 27 | no | — | yes | power of 3 |
| `Int.MIN_VALUE` | one raw set bit but negative | sign bit is outside the positive contract | no | false because `x > 0` |

All three shown predicates are `O(1)` time and space for 32-bit `Int`.
**Alternatives:** repeatedly divide by 3/4 for a width-independent proof; avoid
logarithms because rounding near integer powers can misclassify. The mask itself
is safe, but dynamically building masks needs care: `1 shl 31` sets the sign bit,
and shift counts wrap modulo 32.

### Word letter-masks (Maximum Product of Word Lengths, LC 318)

Encode each lowercase word as a 26-bit "which letters appear" mask; two words share
no letters iff their masks `and` to 0:

```kotlin
fun maxProduct(words: Array<String>): Int {
    val masks = IntArray(words.size)
    for (i in words.indices)
        for (c in words[i]) masks[i] = masks[i] or (1 shl (c - 'a'))
    var best = 0
    for (i in words.indices)
        for (j in i + 1 until words.size)
            if (masks[i] and masks[j] == 0)                 // disjoint letter sets
                best = maxOf(best, words[i].length * words[j].length)
    return best
}
```

`O(total chars + n²)`. **💡** The bitmask collapses an "are these strings
letter-disjoint?" test (naïvely `O(26)` or a set intersection) into a single `and`.

**Representation example.**

| word | letters set | 4-bit illustration |
|---|---|---|
| `"ab"` | bits 0 and 1 | `0011` |
| `"cd"` | bits 2 and 3 | `1100` |
| `"bc"` | bits 1 and 2 | `0110` |

`"ab" and "cd"` is compatible because `0011 and 1100 = 0000`, so their product
is `2·2 = 4`. `"ab" and "bc"` is rejected because the AND is `0010` (`b` is
shared). The state is **presence**, not frequency: repeated `a`s still set one bit.
Use a `Set<Char>` or a wider/multiword bitset for mixed case, Unicode, or alphabets
larger than 32 symbols. If word lengths can be enormous, widen the length product
before multiplying.

### Hamming distance (LC 461 / 477)

The number of positions at which two numbers differ is the popcount of their XOR:

```kotlin
fun hammingDistance(a: Int, b: Int): Int = (a xor b).countOneBits()
```

For **Total Hamming Distance (477)** — the sum over all pairs — don't enumerate
pairs. For each bit column, if `c` of the `n` numbers have that bit set, it
contributes `c * (n - c)` differing pairs. Sum over 32 columns → `O(32n)`.

```kotlin
fun totalHammingDistance(nums: IntArray): Long {
    var total = 0L
    for (bit in 0 until 32) {
        var ones = 0L
        for (x in nums) ones += ((x ushr bit) and 1).toLong()
        total += ones * (nums.size.toLong() - ones)
    }
    return total
}
```

**Trace for `[4,14,2]`:**

| bit | column in `0100, 1110, 0010` | ones | zeros | differing pairs |
|---:|---|---:|---:|---:|
| 0 | `0,0,0` | 0 | 3 | 0 |
| 1 | `0,1,1` | 2 | 1 | 2 |
| 2 | `1,1,0` | 2 | 1 | 2 |
| 3 | `0,1,0` | 1 | 2 | 2 |
| higher bits | all `0` | 0 | 3 | 0 |
| **total** |  |  |  | **6** |

At one bit, choosing one number from the `ones` group and one from the `zeros`
group creates each differing unordered pair exactly once. This is `O(32n)` time
and `O(1)` extra space. `Long` prevents `ones * zeros` or the accumulated answer
from overflowing on large arrays. `ushr` makes the fixed-width/raw-bit intent
clear and correctly exposes the sign bit of negative inputs. If a platform
requires an `Int` return, convert only after its constraints prove the total fits.

> 🏭 **Where this is actually used.** Gray code is the encoding printed on rotary
and linear position encoders, precisely so a sensor caught mid-transition is wrong
by at most one step. Hamming distance is the measure behind error-detecting and
error-correcting codes, and behind comparing perceptual hashes to find
near-duplicate images.

> 📖 **Go deeper:** [Bit Twiddling Hacks](https://graphics.stanford.edu/~seander/bithacks.html) ·
> [Hamming weight (Wikipedia)](https://en.wikipedia.org/wiki/Hamming_weight) ·
> [Kotlin stdlib API](https://kotlinlang.org/api/latest/jvm/stdlib/)

---

## Where bit tricks earn their keep

Some of this is engineering, and some is showmanship. It helps to know which is which.

**✅ Where bit manipulation genuinely matters:**

- **Bitmask DP state.** When `n ≤ ~20`, "which subset is used/visited" is the
  natural state and a bitmask is the only compact key. This is real, frequently
  tested, and hard to fake — see [DP](17-dynamic-programming.md).
- **Sets of ≤ 32 / 64 small items.** Union/intersection/subset in one instruction;
  a `Long` visited-set instead of a `HashSet<Int>` is dramatically faster and
  smaller in hot loops.
- **Hashing & fingerprints.** Rolling hashes, Bloom filters, and "have I seen this
  letter set" checks (LC 318) lean on masks and shifts.
- **Deduplication / parity with XOR.** Finding the unique element, the missing
  number, or a single corrupted packet — XOR cancellation is genuinely the best
  tool, `O(1)` space.
- **Low-level / systems questions.** Flags packed into an `Int`, permission bits,
  colour channels, alignment (`x and (align - 1)`), and "round up to a power of
  two" all show up in systems-heavy loops (kernels, graphics, embedded, DB
  engines).

**🎭 Where it's a party trick — reach for readable code instead:**

- **XOR swap.** A temp variable (or `a = b.also { b = a }`) is clearer, equally
  fast, and doesn't break on aliasing.
- **"Clever" one-liners** that fuse three idioms into an unreadable expression. In
  an interview, a correct `if` beats a cryptic `xor` you can't explain.
- **Multiply/divide by shifting** in application code — the compiler already does
  it; writing `x shl 3` for `x * 8` just obscures intent. (Knowing *why* they're
  equal is still worth having.)

**🎤 How interviewers actually use this topic.** Bit problems are common as
**warm-ups** (Single Number, Number of 1 Bits) and as **"can you reason about the
representation"** probes (Sum without `+`, Divide without `/`, overflow edge
cases). The signal they want is: *do you understand two's complement and can you
derive an idiom*, not *did you memorise `0x55555555`*. Explain the mechanism aloud.

---

## Decoding a bit-manipulation question

For revision, once you have read the sections above. The first question is always *what does one bit stand for here?* A place value (the number is a number), membership (the number is a set), or parity (you only care whether something occurred an odd number of times).

| Inputs → Output | Constraints and clues in the wording | What the running state is | Target complexity | First safe approach |
|---|---|---|---|---|
| values paired except one/few → missing or unique value | exact multiplicities; `O(1)` extra space; "duplicates should cancel" | XOR tracks parity independently at every bit | `O(n)` | write the XOR identities, then XOR every value into one accumulator |
| integer + bit index/mask → updated/tested bits | fixed width and valid index range; "set, clear, toggle, contains" | the candidate set is already compressed into one word | `O(1)` | build `(1 shl i)` with parentheses, then mask |
| positive integer → bit count / power-of-two decision | signedness may matter and zero is an edge case; "set bits", "exactly one 1" | repeatedly removing one set bit shrinks the representation | `O(number of 1s)` or `O(1)` width | use `x and (x - 1)` and state the `x > 0` guard |
| two integers, arithmetic operator banned → sum/division/product | two's-complement `Int` with specified overflow semantics; "without +, /, *" | carries, or binary place values — never decimal digits | `O(width)` to `O(width²)` | draw one binary column and generalise |
| non-negative array → maximum pair XOR | `O(n²)` is too large; maximise the highest differing bit first | each trie level fixes one answer bit; 31–32 levels | `O(width · n)` | binary trie or prefix-set greedy |
| small universe of choices → subsets / assignments | `n` small enough that `2^n` is intended; each bit says whether an item is chosen | the mask *is* the state; candidates are all masks/submasks | `O(2^n)` masks, `O(n · 2^n)` if each is decoded; `O(3^n)` with submasks | enumerate masks and decode each set bit |

```mermaid
flowchart TD
    A["Prompt mentions bits or banned arithmetic"] --> B{"What does one bit represent?"}
    B -->|"membership"| C["build a mask; AND/OR/XOR changes the set"]
    B -->|"parity / difference"| D["XOR values so equal contributions cancel"]
    B -->|"binary place value"| E["walk the most significant bit (MSB)<br/>down to the least significant bit (LSB),<br/>or carry to carry"]
    C --> F["show the mask before and after"]
    D --> F
    E --> F
    F --> G{"Signed value or raw bits?"}
    G -->|"signed"| H["use shr and check overflow/sign"]
    G -->|"raw bits"| I["use ushr and fixed width"]
```

**Before coding,** write one small example in binary, with the result under it. This catches a shift in the wrong direction, `shr` where `ushr` was needed, missing parentheses, and the special case 0.

---

## Check yourself

1. Write 45 in binary, and read `1001_0110` as a non-negative number.
2. With 8 bits, what is the pattern of −3? Check it by adding 3.
3. What does `1 shl 3 - 1` give in Kotlin, and what did the author probably want?
4. `x and (x - 1)` is 0 for `x = 64` and also for `x = 0`. Which of them is a power of two, and what does the test need?
5. A list contains every number exactly twice, except one that appears *three* times. What does the XOR of the whole list give? And if one number appears four times?
6. Settings are kept in `flags`. Write the expressions for: switch on bits 1 and 4; switch off bit 4; is at least one of bits 1 and 4 on? Are both?
7. How many submasks has a mask with `k` bits set? Why does that make the total over all masks 3ⁿ?
8. A colleague replaces `HashSet<Int>` by a `Long` mask "because it is faster". The values are user IDs. What do you say?

<details>
<summary><b>Answers</b></summary>

1. 45 = 32 + 8 + 4 + 1 = `10_1101`. `1001_0110` = 128 + 16 + 4 + 2 = 150.
2. 3 is `0000_0011`; flipped `1111_1100`; plus 1: `1111_1101`. Adding `0000_0011` gives `1_0000_0000`, and the 1 on the left falls off: 0 ✓.
3. Subtraction is done first, so it is `1 shl 2` = 4. The author probably wanted a mask of three ones: `(1 shl 3) - 1` = 7.
4. 64. Zero has no bit set at all, so the test must be `x > 0 && (x and (x - 1)) == 0`.
5. That number: an odd number of copies leaves one. With four copies everything cancels, and the result is 0, so XOR cannot find it.
6. With `mask = (1 shl 1) or (1 shl 4)`: `flags or mask`; `flags and (1 shl 4).inv()`; `(flags and mask) != 0`; `(flags and mask) == mask`.
7. 2ᵏ, because each of its bits is either kept or dropped. Over all masks, every one of the `n` items is in one of three situations: not in the mask; in the mask but not in the submask; in both. So there are 3 · 3 · … · 3 = 3ⁿ pairs.
8. A `Long` has room only for items numbered 0 to 63. User IDs are far larger, and `1L shl 70` silently becomes `1L shl 6`, so different users would share a bit. For larger ranges of small whole numbers there is `java.util.BitSet`, which uses an array of `Long`s. For arbitrary IDs, keep the hash set.
</details>

---

## 📋 Problem set — bit manipulation

Easy → hard; ⭐ = must-do. Six are worked in full. Before reading each, write down the slow way and what a single bit stands for.

### 🧩 Worked: 1. Single Number (136)

🔗 **[LeetCode 136 · Single Number](https://leetcode.com/problems/single-number/)** — *Easy*

**The question.** Every number in a list appears exactly twice, except one, which appears once. Find it, without extra memory that grows with the input. `[4,1,2,1,2]` → 4.

**The slow ways.** For each number, search for a partner: O(n²). Sort, and look at neighbours: O(n log n). Count in a map: O(n), but the map needs memory for n/2 numbers.

**What is more than we need?** The map knows how often each number occurred. We only need the pairs to disappear. XOR does that: `a xor a = 0`, `a xor 0 = a`, and the order does not matter. So XOR everything into one variable.

```kotlin
fun singleNumber(nums: IntArray): Int {
    var xorSoFar = 0
    for (x in nums) xorSoFar = xorSoFar xor x
    return xorSoFar
}
```

**Dry run** on `[4, 1, 2, 1, 2]`:

| step | x | `xorSoFar` before | `xorSoFar` after |
|------|---|-------------------|------------------|
| 1 | 4 | 0000 | 0100 (4) |
| 2 | 1 | 0100 | 0101 (5) |
| 3 | 2 | 0101 | 0111 (7) |
| 4 | 1 | 0111 | 0110 (6) |
| 5 | 2 | 0110 | 0100 (4) |

Result **4**. ✓ (The two `1`s and two `2`s cancel in place.)

At step 3 the variable is 7, which is no number of the list. That is fine: it is 4, 1 and 2 combined, and the two copies still to come remove the 1 and the 2.

- **Why it is correct:** the order does not matter, so think of the list as sorted into pairs. Every pair gives 0, and 0 changes nothing.
- **Complexity:** O(n) time, O(1) space.
- **What it depends on:** the others must occur an *even* number of times. If the promise is broken, for example because two numbers are single, you get a number that may not be in the list at all, without any warning.

**Variants.**

- [Single Number II (137)](#single-number-ii-lc-137--every-value-thrice-but-one):
  values repeat **three** times instead of twice, so XOR stops cancelling — count
  each bit column modulo 3 instead.
- [Single Number III (260)](#single-number-iii-lc-260--two-loners): **two** values
  appear once, so the fold hands you `a xor b` rather than an answer — split the
  array on one differing bit and fold each half separately.
- [Missing Number (268)](#missing-number-lc-268--the-gap-in-0n): nothing is
  duplicated at all, so you supply the missing partners yourself by XOR-ing in the
  indices `0..n` alongside the values.

---

### 🧩 Worked: 2. Counting Bits (338)

🔗 **[LeetCode 338 · Counting Bits](https://leetcode.com/problems/counting-bits/)** — *Easy*

**The question.** For every number from 0 to `n`, how many 1s does it have in binary? For `n = 5`: `[0,1,1,2,1,2]`.

**The slow way** counts each number separately, up to 32 steps each.

**What is repeated?** Take 13 = `1101` and 12 = `1100`. If you know that 12 has two, 13 needs no new count. In general, remove one 1 from `i`, and you have a *smaller* number, whose answer is already in the table. [`i and (i - 1)`](#x-and-x---1-clears-the-lowest-set-bit) removes exactly the lowest 1. So `count[i] = count[i and (i - 1)] + 1`. This is [dynamic programming](17-dynamic-programming.md): the state is the number, and the order is upwards.

```kotlin
fun countBits(n: Int): IntArray {
    val dp = IntArray(n + 1)
    for (i in 1..n) dp[i] = dp[i and (i - 1)] + 1   // lowest set bit removed -> one fewer 1
    return dp
}
```

**Dry run** for `n = 5`:

| i | binary | `i and (i-1)` | dp source | dp[i] |
|---|--------|---------------|-----------|-------|
| 0 | 000 | — | — | 0 |
| 1 | 001 | 000 (0) | dp[0]=0 | 1 |
| 2 | 010 | 000 (0) | dp[0]=0 | 1 |
| 3 | 011 | 010 (2) | dp[2]=1 | 2 |
| 4 | 100 | 000 (0) | dp[0]=0 | 1 |
| 5 | 101 | 100 (4) | dp[4]=1 | 2 |

Result `[0,1,1,2,1,2]`. ✓

- **Why it is correct:** `i and (i - 1)` is smaller than `i`, so its cell is filled, and it has exactly one 1 fewer.
- **Complexity:** O(n) time; the only memory is the result.
- **Another recurrence:** cut off the last digit instead: `count[i] = count[i shr 1] + (i and 1)`. 13 = `1101` is `110` followed by a 1, so count[13] = count[6] + 1 = 3.
- **In practice** `i.countOneBits()` is a single processor instruction, so the simple loop is as good. The recurrence is asked because it shows that you see one answer inside another.

---

### 🧩 Worked: 3. Sum of Two Integers (371)

🔗 **[LeetCode 371 · Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/)** — *Medium*

**The question.** Add two `Int`s without `+` or `-`.

**The slow way** walks through the 32 columns from right to left and keeps a carry, as on paper. It works, with a good deal of code.

**The idea** is to handle all columns at the same time, in two halves. A column *without* its carry is 1 if exactly one of the two bits is 1: that is `xor`. A column *produces* a carry if both are 1: that is `and`, and the carry belongs one place further left, so `shl 1`. Now the task is to add those two results, which is the same task again. But the carries move left each time, so at some point there are none.

The code is `getSum` [above](#sum-of-two-integers-lc-371--a-software-full-adder).

**Dry run** `getSum(-1, 1)` = 0 (shows negatives work):

| iter | `partialSum` (low 4 bits shown) | `carries` | `partialSum and carries` | `nextCarries` |
|------|---------------------------------|-----------|--------------------------|---------------|
| 0 | `…1111` (−1) | `…0001` (1) | `…0001` | `…0010` |
| 1 | `…1110` (−2) | `…0010` (2) | `…0010` | `…0100` |
| … | carries march left | | | |
| 32 | `…0000` (0) | `0` — stop | — | — |

The lone carry bit walks up 32 places, falls off the top (wrap), and `carries`
hits 0 → returns **0**. ✓

For small numbers it is over quickly; `getSum(2, 3)` is traced [above](#sum-of-two-integers-lc-371--a-software-full-adder) and takes two rounds.

- **Why it is correct:** in each round `partialSum + carries` stays the same (as a 32-bit sum), and only its division into two parts changes. When `carries` is 0, the sum is all in `partialSum`.
- **Why it ends:** after round `k`, the lowest `k` bits of `carries` are 0. After 32 rounds nothing is left.
- **Negative numbers** need nothing extra, because [two's complement](#twos-complement-the-mechanism) adds them like any others.
- **Variants:** `a - b` without operators is `getSum(a, getSum(b.inv(), 1))`. Multiplication is shifting and adding. In Python, whose integers have no fixed width, you must cut to 32 bits yourself.

---

### 🧩 Worked: 4. Reverse Bits (190)

🔗 **[LeetCode 190 · Reverse Bits](https://leetcode.com/problems/reverse-bits/)** — *Easy*

**The question.** Turn the 32 bits of a number round: the first becomes the last, and so on. With 8 bits, `0000_0011` becomes `1100_0000`.

**The slow way** makes a string of 32 characters, reverses it, and reads it back. It allocates objects and is awkward for negative numbers.

**The idea.** Think of a pile of 32 cards. Take the top card and lay it on a new pile, again and again, and the new pile is in reverse order. Here: read the *lowest* bit of the input, shift the result left to make room, and put the bit in. Then shift the input right to bring up the next bit.

For the input use `ushr`, because the number is just a row of switches. With `shr`, a negative number keeps filling up with ones. (Here both would give the right result, since exactly 32 bits are read before any filled-in bit arrives. But in a loop of the form `while (x != 0)`, `shr` never ends for a negative number.)

```kotlin
fun reverseBits(n: Int): Int {
    var result = 0
    var x = n
    repeat(32) {
        result = (result shl 1) or (x and 1)   // append current low bit of x
        x = x ushr 1                           // logical shift: never sign-extend
    }
    return result
}
// Java note: LC gives `int`; Kotlin has no stdlib bit-reverse, but
// java.lang.Integer.reverse(n) does exactly this in one call.
```

**Dry run** (illustrated on 8 bits) reversing `0b0000_0011`:

| step | x (low bits) | `x and 1` | result so far |
|------|--------------|-----------|---------------|
| 1 | `0000_0011` | 1 | `…1` |
| 2 | `0000_0001` | 1 | `…11` |
| 3 | `0000_0000` | 0 | `…110` |
| 4–8 | 0 | 0 | `…1100_0000` |

For the full 32-bit case the two low 1s end up at bits 31 and 30, so
`reverseBits(0x0000_0003)` returns the bit pattern `0xC000_0000`. ✓

- **Why it is correct:** after `k` steps, `result` holds the lowest `k` bits of the input in reverse order. After 32 steps, that is all of them.
- **A frequent slip:** stopping when the input is 0. The remaining zeros must still be shifted in, or the result stays too far right. That is why the loop runs exactly 32 times.
- **Complexity:** 32 steps, O(1) space.
- **If it is called millions of times:** prepare the reversal of all 256 possible bytes once, and put four look-ups together. `Integer.reverse(n)` does it with a few masks and shifts: swap neighbouring bits, then neighbouring pairs, then groups of four, and so on. (`Integer.reverseBytes` is something else: it reverses the order of the four *bytes* and leaves each byte as it is.)
- **Only the lowest `k` bits:** run the loop `k` times and put the untouched high bits back.
- **Where it is needed:** some serial connections send the lowest bit first and others the highest; and the fast Fourier transform reads its input in the order of reversed indices.

---

### 🧩 Worked: 5. Maximum XOR of Two Numbers in an Array (421)

🔗 **[LeetCode 421 · Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/)** — *Medium*

**The question.** What is the largest XOR of any two numbers in a list of non-negative numbers? For `[3,10,5,25,2,8]` it is 28, from 5 and 25: `00101 xor 11001 = 11100`. Only the value is asked for, not the pair.

**The slow way** tries all pairs: for 200,000 numbers, 20 billion.

**What decides?** The highest bit is worth more than all the lower ones together (16 > 8 + 4 + 2 + 1). So for a given number, the best partner is found from the left. If any number differs from it in the highest bit, the partner must be one of those. *Among them*, look at the next bit, and so on. This is a [greedy choice](16-greedy.md#when-is-greedy-correct), and it is safe for exactly that reason.

**What is still slow?** "Among them, which have a 1 in the next place?" We need the numbers sorted into groups by their first bit, each group into subgroups by the second, and so on. That is a tree in which every node has two children, one for 0 and one for 1, and each number is a path from the root. It is called a **binary trie**; tries are the first structure in [chapter 20](20-advanced-data-structures.md#-trie-prefix-tree). Walk down it, and at each node take the *opposite* bit if that child exists.

```kotlin
class TrieNode {
    val next = arrayOfNulls<TrieNode>(2)     // next[0], next[1]
}

fun findMaximumXOR(nums: IntArray): Int {
    val root = TrieNode()
    val maxBitIndex = 30                     // non-negative Int uses value bits 30..0

    for (num in nums) {                      // insert every number
        var node = root
        for (i in maxBitIndex downTo 0) {
            val bit = (num shr i) and 1
            if (node.next[bit] == null) node.next[bit] = TrieNode()
            node = node.next[bit]!!
        }
    }

    var best = 0
    for (num in nums) {                      // query the best partner for each
        var node = root
        var currentXor = 0
        for (i in maxBitIndex downTo 0) {
            val bit = (num shr i) and 1
            val wantedBit = 1 - bit          // opposite bit maximises this position
            if (node.next[wantedBit] != null) {
                currentXor = currentXor or (1 shl i) // we CAN differ here -> set bit i
                node = node.next[wantedBit]!!
            } else {
                node = node.next[bit]!!      // forced to follow the same bit
            }
        }
        best = maxOf(best, currentXor)
    }
    return best
}
```

**Dry run** on `[3, 10, 5, 25, 2, 8]`, showing the relevant low five levels while
querying `5 = 00101`. Once bit 4 chooses the `1` branch, only `25 = 11001` remains
under that prefix:

| bit `i` | bit of 5 | preferred trie bit | available? | XOR prefix after choice | remaining partner prefix |
|---:|---:|---:|---|---|---|
| 4 | 0 | 1 | yes | `1....` (16) | `1....` |
| 3 | 0 | 1 | yes | `11...` (24) | `11...` |
| 2 | 1 | 0 | yes | `111..` (28) | `110..` |
| 1 | 0 | 1 | no, take 0 | `1110.` (28) | `1100.` |
| 0 | 1 | 0 | no, take 1 | `11100` (**28**) | `11001` (25) |

Read the partner from the last column: `11001` is 25, and 5 xor 25 = 28 ✓.

- **Why it is correct:** at each level the walk keeps to those numbers that give the largest possible beginning of the XOR. A larger beginning beats any difference in the bits below it.
- **Complexity:** O(31 · n) time, since every number takes 31 steps to insert and 31 to ask. Memory is up to 31 · n nodes, which is the weak point of the method; for 200,000 numbers that can be several million objects.
- **With less memory:** build the answer bit by bit. Suppose the best beginning so far is known. Put the beginnings of all numbers into a `HashSet`, and test whether two of them XOR to the same beginning followed by a 1. (If `p xor q = wanted`, then `p xor wanted = q`, so one look-up for each `p` is enough.)
- **Variant:** *Maximum XOR With an Element From Array* (1707) allows only partners up to a limit. Sort the questions by their limit, and insert the numbers as they become allowed.

---

### 🧩 Worked: 6. Divide Two Integers (29)

🔗 **[LeetCode 29 · Divide Two Integers](https://leetcode.com/problems/divide-two-integers/)** — *Medium*

**The question.** Divide two `Int`s without `*`, `/` or `%`, and cut off the fraction. 43 / 5 → 8, and −43 / 5 → −8. If the result does not fit into an `Int`, return the largest one.

**The slow way** subtracts 5 from 43 until less than 5 is left, and counts: 8 times. For 2,147,483,647 / 1, that is two billion subtractions.

**The idea** is to subtract many fives at once. 5, 10, 20, 40 come from doubling, which is a shift. The largest that fits into 43 is 40, which is 8 fives. Take it off, count 8, and 3 is left. This is division as you learned it at school, in binary, where each digit of the result can only be 0 or 1.

**The trap.** `Int.MIN_VALUE / -1` should be 2,147,483,648, one more than the largest `Int`. It is the *only* case that overflows. And `abs(Int.MIN_VALUE)` overflows as well, so the code works with `Long`.

```kotlin
fun divide(dividend: Int, divisor: Int): Int {
    require(divisor != 0) { "division by zero" }
    if (dividend == Int.MIN_VALUE && divisor == -1) return Int.MAX_VALUE  // the one true overflow

    val negative = (dividend < 0) xor (divisor < 0)          // result sign
    var a = Math.abs(dividend.toLong())                       // widen to avoid MIN_VALUE abs overflow
    val b = Math.abs(divisor.toLong())
    var quotient = 0L

    while (a >= b) {
        var temp = b
        var multiple = 1L
        while (a >= (temp shl 1)) {   // double until one more doubling would overshoot
            temp = temp shl 1
            multiple = multiple shl 1
        }
        a -= temp                     // subtract the big chunk
        quotient += multiple          // and credit the quotient
    }
    return (if (negative) -quotient else quotient).toInt()
}
// Java note: kotlin.math.abs(Long) works too; the key is widening to Long BEFORE abs,
// because abs(Int.MIN_VALUE) stays negative (overflow) in both Kotlin and Java.
```

**Dry run** `divide(43, 5)` = 8:

| outer | a | inner doubles `temp` (×`multiple`) | subtract | quotient |
|-------|---|-------------------------------------|----------|----------|
| 1 | 43 | 5→10→20→40 (×1→2→4→**8**) | 43−40=3 | 8 |
| — | 3 | 3 < 5 → loop ends | — | **8** |

Sign positive → **8**. ✓

- **Why it is correct:** without the signs, at every moment, dividend = quotient · divisor + `a`. The loop ends when `a` is smaller than the divisor, and that is what "quotient" means. The sign is put on at the end.
- **Complexity:** each round starts doubling again from the divisor, so up to about 31 rounds of up to 31 doublings: O(log² n). If you go through the shifts from the largest down only once, it is O(log n).
- **Remainder:** what is left in `a` at the end is its size. Give it the sign of the dividend, and it agrees with Kotlin's `%`.
- **Variant, *Sqrt(x)* (69):** the whole square root can be built in the same way. Go from the highest useful bit down, and keep a bit if the square of the result so far does not exceed `x`. Compute the square as a `Long`.
- **Variant without `Long`:** work with negative numbers throughout. Every positive `Int` has a negative partner, but not the other way round.

---

### The rest — drill these

Each card gives you the question, the signal, and *why* the trick works — enough to
attempt the problem without being handed the code.

#### [191 · Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) ⭐ — Easy

- **What it asks.** Given a 32-bit integer, return how many of its bits are `1`.
- **Signal.** "Count set bits" about one number, with no other structure.
- **Approach.** Subtracting 1 from `x` flips its lowest `1` to `0` and turns every
  zero below it into `1`. ANDing that back with `x` therefore clears exactly the
  lowest set bit and leaves everything above untouched. Looping
  `x = x and (x - 1)` until `x` is `0` goes round once per set bit — this is
  **Brian Kernighan's** loop. Kotlin's `x.countOneBits()` does it in one call.
  See [Counting set bits](#counting-set-bits-population-count).
- **Complexity.** `O(number of set bits)` time, `O(1)` space.
- **Watch out.** Use `while (x != 0)`, not `while (x > 0)` — a negative input has
  the sign bit set and would be skipped entirely.

#### [461 · Hamming Distance](https://leetcode.com/problems/hamming-distance/) — Easy

- **What it asks.** Given two integers, return the number of bit positions at
  which they differ.
- **Signal.** "How many positions differ" between two fixed-width values.
- **Approach.** XOR emits a `1` in exactly the columns where the two inputs
  disagree, so `a xor b` *is* the difference pattern. Counting its `1`s counts the
  differing positions: `(a xor b).countOneBits()`.
- **Complexity.** `O(1)` time and space at a fixed 32-bit width.

#### [268 · Missing Number](https://leetcode.com/problems/missing-number/) ⭐ — Easy

- **What it asks.** Given `n` distinct numbers drawn from `0..n`, return the one
  value that is absent.
- **Signal.** "Exactly one value missing from a known contiguous range", usually
  with an `O(1)`-space follow-up.
- **Approach.** The indices `0..n-1` plus the extra sentinel `n` spell out the
  complete range; the array holds that range minus one value. XOR the two together
  and every present number meets its own copy and cancels (`a xor a == 0`),
  leaving only the absent one. See
  [Missing Number](#missing-number-lc-268--the-gap-in-0n).
- **Complexity.** `O(n)` time, `O(1)` space.
- **Watch out.** The Gauss-sum method `n*(n+1)/2 - sum` is equally valid but can
  overflow `Int`; the XOR version cannot.

#### [231 · Power of Two](https://leetcode.com/problems/power-of-two/) ⭐ — Easy

- **What it asks.** Given an integer, return whether it is a power of two.
- **Signal.** A question about *how many bits are set*, not about arithmetic.
- **Approach.** A positive power of two is a single `1` followed by zeros.
  Clearing the lowest set bit with `x and (x - 1)` therefore wipes out the only
  set bit and yields `0`, while any value with two or more set bits keeps at least
  one. The whole test is `x > 0 && (x and (x - 1)) == 0`.
- **Complexity.** `O(1)`.
- **Watch out.** `0 and (0 - 1)` is also `0`, and negatives slip through too, so
  the `x > 0` guard is not optional. Interviewers pass `0` on purpose.

#### [342 · Power of Four](https://leetcode.com/problems/power-of-four/) — Easy

- **What it asks.** Given an integer, return whether it is a power of four.
- **Signal.** The power-of-two shape, but with a stricter base.
- **Approach.** Powers of four are a subset of powers of two, so first demand a
  single set bit. Then note `4ᵏ == 2²ᵏ`, so that lone bit must sit at an *even*
  index. The constant `0x55555555` is `0101…0101` — a `1` in every even position
  and `0` in every odd one — so `x and 0x55555555 != 0` confirms the bit is
  even-positioned. See [Powers of two, three, four](#powers-of-two-three-four).
- **Complexity.** `O(1)`.

#### [1009 · Complement of Base 10 Integer](https://leetcode.com/problems/complement-of-base-10-integer/) — Easy

- **What it asks.** Given a non-negative integer, return the value you get by
  flipping every bit of its binary form, ignoring leading zeros.
- **Signal.** "Complement", but only across the *significant* bits — `inv()` alone
  would flip all 32 and hand back a negative number.
- **Approach.** Build a mask as wide as the number: if `num` occupies `bitLen`
  bits then `(1 shl bitLen) - 1` is exactly `bitLen` ones. XOR-ing with that mask
  flips those positions and leaves everything above them at zero, so the answer is
  `num xor mask`.
- **Complexity.** `O(1)`.
- **Watch out.** `num == 0` has no significant bits at all; its answer is `1`, so
  special-case it.

#### [137 · Single Number II](https://leetcode.com/problems/single-number-ii/) ⭐ — Medium

- **What it asks.** Given an array where every value appears three times except
  one, return the value that appears once.
- **Signal.** "Three times except one" — plain XOR no longer cancels, because
  `a xor a xor a == a`.
- **Approach.** Work one bit column at a time. Each tripled value contributes
  either `0` or `3` to a column's count, so `count % 3` leaves only the loner's
  bit there, and you rebuild the answer column by column. A one-pass alternative
  keeps two accumulators, `ones` and `twos`, which together act as a base-3
  counter per bit and reset to `00` on the third sighting. See
  [Single Number II](#single-number-ii-lc-137--every-value-thrice-but-one).
- **Complexity.** `O(32n)` or `O(n)` time, `O(1)` space.

#### [260 · Single Number III](https://leetcode.com/problems/single-number-iii/) — Medium

- **What it asks.** Given an array where exactly two values appear once and every
  other value appears twice, return those two values.
- **Signal.** "Two loners" — XOR gives you their combination but cannot split it.
- **Approach.** XOR everything: the pairs cancel and you hold
  `xorOfBoth = a xor b`. The two answers differ, so `xorOfBoth` has at least one
  `1`, and `xorOfBoth and (-xorOfBoth)` isolates the lowest of them. That bit is
  set in exactly one of `a` and `b`, so partitioning the array on it separates the
  loners while keeping every duplicate pair together. XOR each group. See
  [Single Number III](#single-number-iii-lc-260--two-loners).
- **Complexity.** `O(n)` time, `O(1)` space.

#### [89 · Gray Code](https://leetcode.com/problems/gray-code/) — Medium

- **What it asks.** Given `n`, return an ordering of all `2ⁿ` values of `n` bits
  in which each entry differs from the previous one in exactly one bit.
- **Signal.** "Consecutive values differ by one bit" — a re-encoding, not a search.
- **Approach.** Counting in plain binary from `i` to `i+1` flips a whole *suffix*
  of bits. XOR-ing a value with itself shifted down one place,
  `i xor (i shr 1)`, compares every bit against its left neighbour, which
  collapses that entire suffix flip into a single changed bit. Mapping each index
  `i` through that formula produces the sequence directly. See
  [Gray Code](#gray-code-lc-89--one-bit-apart-sequence).
- **Complexity.** `O(2ⁿ)` time and output space.

#### [201 · Bitwise AND of Numbers Range](https://leetcode.com/problems/bitwise-and-of-numbers-range/) — Medium

- **What it asks.** Given a range `[m, n]`, return the bitwise AND of every
  integer in it.
- **Signal.** A range far too large to iterate, ANDed together.
- **Approach.** AND keeps a bit only if *every* value has it. Any position that
  changes somewhere inside the range takes the value `0` at least once, so it
  dies; only the high bits `m` and `n` already share can survive. Shift both ends
  right until they agree, counting the shifts, then shift that shared prefix back
  and let the low bits stay zero. See
  [Bitwise AND of a Range](#bitwise-and-of-a-range-lc-201--the-common-prefix).
- **Complexity.** `O(log n)` time, `O(1)` space.

#### [318 · Maximum Product of Word Lengths](https://leetcode.com/problems/maximum-product-of-word-lengths/) — Medium

- **What it asks.** Given a list of lowercase words, return the largest product of
  the lengths of two words that share no letter.
- **Signal.** "No common letters" over a small, fixed alphabet.
- **Approach.** Only *which* letters appear matters, never how many, so each word
  compresses into a 26-bit mask where bit `c - 'a'` means "letter `c` occurs". Two
  words share a letter exactly when their masks have a common set bit, so
  `maskA and maskB == 0` tests disjointness in a single instruction instead of a
  set intersection. See
  [Word letter-masks](#word-letter-masks-maximum-product-of-word-lengths-lc-318).
- **Complexity.** `O(total characters + n²)`.

#### [477 · Total Hamming Distance](https://leetcode.com/problems/total-hamming-distance/) — Medium

- **What it asks.** Given an integer array, return the sum of the Hamming
  distances over all pairs of its values.
- **Signal.** "Sum over all pairs" with `n` large enough that enumerating pairs is
  hopeless.
- **Approach.** Bit columns are independent, so total each one separately. Within
  a column a pair differs exactly when one value has a `1` and the other a `0`. If
  `c` of the `n` values have that bit set, there are `c` choices for the one and
  `n - c` for the other, giving `c * (n - c)` differing pairs — each unordered
  pair counted once. Sum over all 32 columns. See
  [Hamming distance](#hamming-distance-lc-461--477).
- **Complexity.** `O(32n)` time, `O(1)` space.
- **Watch out.** Accumulate in `Long`; the running total overflows `Int` on large
  arrays.

#### [1310 · XOR Queries of a Subarray](https://leetcode.com/problems/xor-queries-of-a-subarray/) — Medium

- **What it asks.** Given an array and a list of `[left, right]` queries, return the XOR
  of each queried subarray.
- **Signal.** Many range queries over an array that never changes.
- **Approach.** XOR is its own inverse, so it plays the role subtraction plays for
  prefix *sums*. Precompute `prefix[k] = numbers[0] xor … xor numbers[k-1]`; then
  `prefix[right+1] xor prefix[left]` cancels the shared head `numbers[0..left-1]` and leaves
  exactly `numbers[left] xor … xor numbers[right]`. Each query becomes one XOR. See
  [Prefix XOR](#prefix-xor--range-queries-in-o1).
- **Complexity.** `O(n + q)` time, `O(n)` space.

#### [1318 · Minimum Flips to Make a OR b Equal to c](https://leetcode.com/problems/minimum-flips-to-make-a-or-b-equal-to-c/) — Medium

- **What it asks.** Given integers `a`, `b` and `c`, return the fewest single-bit
  flips in `a` and `b` that make `a or b == c`.
- **Signal.** A per-bit constraint plus a minimisation — the columns never
  interact, so solve each independently and add.
- **Approach.** Take one column. If `c`'s bit is `0` the OR must be `0`, so every
  `1` among `a` and `b` has to be flipped down, costing the number of set bits
  there (0, 1 or 2). If `c`'s bit is `1` the OR must be `1`, which already holds
  unless `a` and `b` are both `0` — and then a single flip fixes it. Add the 32
  column costs.
- **Complexity.** `O(1)` for fixed 32-bit inputs.

**⭐ Must-do core:** 136, 191, 268, 231, 137, 371, 338 — these cover XOR cancellation,
popcount, the power-of-two guard, the mod-`k` state machine, and operator-free
arithmetic, which between them unlock most bit questions you'll see in a loop.

**What you can do now.** You can read a number as a row of switches, set, clear and test one of them, explain why XOR makes pairs cancel, and keep a small set in one `Int`. If you skipped [bitmask DP](17-dynamic-programming.md#family-7--bitmask-dp) in chapter 17, it is within reach now. **Next:** [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md) looks at numbers as numbers again: when they overflow, what they divide by, and how to count without listing.

---

## 📚 References & further reading

**Deep dives**
- [Bitwise operation (Wikipedia)](https://en.wikipedia.org/wiki/Bitwise_operation) — AND / OR / XOR / shift semantics.
- [Two's complement (Wikipedia)](https://en.wikipedia.org/wiki/Two%27s_complement) — why `-x == ~x + 1` and how sign extension works.
- [Hamming weight (Wikipedia)](https://en.wikipedia.org/wiki/Hamming_weight) — popcount tricks, including `n & (n - 1)`.
- [Bit Twiddling Hacks (Sean Anderson, Stanford)](https://graphics.stanford.edu/~seander/bithacks.html) — the definitive branch-free bit-hack cookbook.

**Visualise it**
- [VisuAlgo · Bitmask](https://visualgo.net/en/bitmask) — subsets as integers and the standard set operations.

**Kotlin/JVM docs**
- [Kotlin · Numbers](https://kotlinlang.org/docs/numbers.html) — `shl` / `shr` / `ushr` / `and` / `or` / `xor` and `Int` vs `Long` widths.
- [Java · Integer](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/Integer.html) — `bitCount`, `highestOneBit`, `numberOfTrailingZeros`.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 29 | [Divide Two Integers](https://leetcode.com/problems/divide-two-integers/) | [AlgoMonster #29](https://algo.monster/liteproblems/29) | Medium | 🧩 Worked — `Long`-widened shift-doubling binary long division with `MIN_VALUE / -1` guard |
| 69 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | [AlgoMonster #69](https://algo.monster/liteproblems/69) | Easy | Variant of 29 — monotonic numeric construction via binary search / bit building |
| 78 | [Subsets](https://leetcode.com/problems/subsets/) | [AlgoMonster #78](https://algo.monster/liteproblems/78) | Medium | Bitmask-as-set example — iterate `mask` in `0 until (1 shl n)` to enumerate subsets |
| 89 | [Gray Code](https://leetcode.com/problems/gray-code/) | [AlgoMonster #89](https://algo.monster/liteproblems/89) | Medium | Drill & section example — `i xor (i shr 1)` single-bit-change sequence |
| 136 | [Single Number](https://leetcode.com/problems/single-number/) | [AlgoMonster #136](https://algo.monster/liteproblems/136) | Easy | ⭐ 🧩 Worked — XOR self-inverse cancellation leaving the unique value |
| 137 | [Single Number II](https://leetcode.com/problems/single-number-ii/) | [AlgoMonster #137](https://algo.monster/liteproblems/137) | Medium | ⭐ Drill & section example — per-bit mod-3 sum or `(ones, twos)` two-bit state machine |
| 190 | [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | [AlgoMonster #190](https://algo.monster/liteproblems/190) | Easy | 🧩 Worked — 32-iteration shift-in / shift-out bit reversal (`ushr` on input) |
| 191 | [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | [AlgoMonster #191](https://algo.monster/liteproblems/191) | Easy | ⭐ Drill & idiom example — Kernighan `x and (x - 1)` set-bit loop (`O(popcount)`) |
| 201 | [Bitwise AND of Numbers Range](https://leetcode.com/problems/bitwise-and-of-numbers-range/) | [AlgoMonster #201](https://algo.monster/liteproblems/201) | Medium | Drill & section example — common MSB prefix of `[left, right]` endpoints |
| 231 | [Power of Two](https://leetcode.com/problems/power-of-two/) | [AlgoMonster #231](https://algo.monster/liteproblems/231) | Easy | ⭐ Drill & idiom example — `x > 0 && (x and (x - 1)) == 0` single-bit test |
| 260 | [Single Number III](https://leetcode.com/problems/single-number-iii/) | [AlgoMonster #260](https://algo.monster/liteproblems/260) | Medium | Drill & section example — split two unique numbers using `diff and -diff` lowest set bit |
| 268 | [Missing Number](https://leetcode.com/problems/missing-number/) | [AlgoMonster #268](https://algo.monster/liteproblems/268) | Easy | ⭐ Drill & section example — XOR indices `0..n` against array entries to isolate missing value |
| 318 | [Maximum Product of Word Lengths](https://leetcode.com/problems/maximum-product-of-word-lengths/) | [AlgoMonster #318](https://algo.monster/liteproblems/318) | Medium | Drill & section example — 26-bit letter masks turning disjoint-alphabet check into `O(1)` `and` |
| 326 | [Power of Three](https://leetcode.com/problems/power-of-three/) | [AlgoMonster #326](https://algo.monster/liteproblems/326) | Easy | Idiom contrast — non-power-of-two base (`3¹⁹ % x == 0`), contrasting bitmask tests |
| 338 | [Counting Bits](https://leetcode.com/problems/counting-bits/) | [AlgoMonster #338](https://algo.monster/liteproblems/338) | Easy | ⭐ 🧩 Worked — `bits[i] = bits[i and (i - 1)] + 1` popcount DP over `0..n` |
| 342 | [Power of Four](https://leetcode.com/problems/power-of-four/) | [AlgoMonster #342](https://algo.monster/liteproblems/342) | Easy | Drill & idiom example — power-of-two guard plus `0x55555555` even-bit-position mask |
| 371 | [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | [AlgoMonster #371](https://algo.monster/liteproblems/371) | Medium | ⭐ 🧩 Worked — XOR partial sum plus shifted AND carry software full-adder |
| 421 | [Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/) | [AlgoMonster #421](https://algo.monster/liteproblems/421) | Medium | 🧩 Worked — MSB-to-LSB binary trie greedy opposite-bit walk |
| 461 | [Hamming Distance](https://leetcode.com/problems/hamming-distance/) | [AlgoMonster #461](https://algo.monster/liteproblems/461) | Easy | Drill & section example — `(x xor y).countOneBits()` differing-bit count |
| 477 | [Total Hamming Distance](https://leetcode.com/problems/total-hamming-distance/) | [AlgoMonster #477](https://algo.monster/liteproblems/477) | Medium | Drill & section example — per-bit column contribution `ones * (n - ones)` across pairs |
| 1009 | [Complement of Base 10 Integer](https://leetcode.com/problems/complement-of-base-10-integer/) | [AlgoMonster #1009](https://algo.monster/liteproblems/1009) | Easy | Drill — flip active bit width via all-ones mask `(1 shl bitLen) - 1` |
| 1310 | [XOR Queries of a Subarray](https://leetcode.com/problems/xor-queries-of-a-subarray/) | [AlgoMonster #1310](https://algo.monster/liteproblems/1310) | Medium | Drill & section example — prefix-XOR array answering subarray XOR in `O(1)` |
| 1318 | [Minimum Flips to Make a OR b Equal to c](https://leetcode.com/problems/minimum-flips-to-make-a-or-b-equal-to-c/) | [AlgoMonster #1318](https://algo.monster/liteproblems/1318) | Medium | Drill — independent 32-column case analysis on bits of `a`, `b`, and `c` |
| 1486 | [XOR Operation in an Array](https://leetcode.com/problems/xor-operation-in-an-array/) | [AlgoMonster #1486](https://algo.monster/liteproblems/1486) | Easy | Prefix-XOR note — `O(1)` consecutive-XOR periodicity mod 4 |
| 1707 | [Maximum XOR With an Element From Array](https://leetcode.com/problems/maximum-xor-with-an-element-from-array/) | [AlgoMonster #1707](https://algo.monster/liteproblems/1707) | Hard | Variant of 421 — offline sort by ceiling `m` with incremental binary-trie insertion |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [17 · Dynamic Programming](17-dynamic-programming.md) | [README](README.md) | [19 · Math, Number Theory & Geometry](19-math-and-number-theory.md) |

