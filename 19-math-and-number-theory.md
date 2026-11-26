# 19 · Math, Number Theory & Geometry

> **Math questions look easy and punish carelessness.** The bug is never the idea —
> it is a silent `Int` overflow, a division that should have come first, a `slope`
> stored as a `Double`, or a shuffle that is subtly biased. This chapter teaches the
> handful of number-theory and geometry tools that recur across big-tech loops —
> GCD, sieves, modular exponentiation, combinatorics, expectation, and integer
> geometry — and, more importantly, the *invariants* that make them correct so you
> can reconstruct them at the whiteboard instead of half-remembering a formula.

**In this chapter:**
[Decode the question](#decoding-a-math-or-number-theory-question) ·
[Overflow & safe arithmetic](#integer-overflow-and-safe-arithmetic) ·
[GCD, LCM & extended Euclid](#gcd-lcm-and-the-extended-euclidean-algorithm) ·
[Primes & sieves](#primes-sieves-and-factorisation) ·
[Modular arithmetic](#modular-arithmetic) ·
[Combinatorics](#combinatorics) ·
[Probability & expectation](#probability-and-expectation) ·
[Digit manipulation](#digit-manipulation) ·
[Fast numeric algorithms](#fast-numeric-algorithms) ·
[Geometry](#geometry-that-actually-appears) ·
[Numerical care](#numerical-care) ·
[Problem set](#-problem-set--math--number-theory) ·
[Problem index](#-problem-index)

---

## Decoding a math or number-theory question

Math prompts often hide the algorithm in a guarantee: a fixed integer width asks
for overflow control, many prime queries ask for preprocessing, and exact
collinearity rules out floating point.

| Inputs & Guarantees | Signal clues | Core invariant | Target complexity | First safe approach |
|---|---|---|---|---|
| Fixed-width integers/digits; 32-bit range | Multiply/add may overflow before check | Maintain safe-prefix invariant | `O(digits)` | Derive pre-operation bound using `MAX/base` |
| Two or more integers; exact divisibility | “Largest common”, “repeat together”, combinations | Euclid strictly shrinks remainder pair | `O(log min(a,b))` | Normalise signs, run iterative GCD |
| Bound `n` or interval `[L,R]`; query count | Repeated divisibility across a range | Marked composites stay composite in sieve | `O(n log log n)` preprocess | Trial divide for one value; sieve for range |
| Base, huge exponent, optional modulus | Exponent too large for linear loop | Binary digits select powers of two | `O(log exponent)` | Binary exponentiation with widened math |
| Weights or uniform random source | Sample with exact required probability | Equiprobable tickets map to target weights | `O(n)` build, `O(log n)` query | Prefix intervals or rejection sampling |
| Planar integer points; collinear/hull | Slope equality, orientation, ordering | Cross product avoids division and floats | `O(n²)` anchors / `O(n log n)` hull | `Long` cross products or reduced `(dx,dy)` |

```mermaid
flowchart TD
    boundsCheck["Extract bounds and exactness requirements"] --> queryChoice{"Repeated queries or one value?"}
    queryChoice -->|"one value"| singleValue["local algorithm: trial divide / Euclid / digit loop"]
    queryChoice -->|"many values"| manyValues["precompute: sieve / prefix sums / factorials"]
    singleValue --> overflowQuestion{"Can an intermediate overflow or lose precision?"}
    manyValues --> overflowQuestion
    overflowQuestion -->|"yes"| safeArithmetic["widen operands or compare before operating"]
    overflowQuestion -->|"no"| recurrenceIdentity["apply recurrence or identity"]
    safeArithmetic --> invariantCheck["maintain an exact invariant"]
    recurrenceIdentity --> invariantCheck
    invariantCheck --> boundaryTests["test boundaries: 0, 1, negatives, MAX/MIN"]
```

**Decision rule.** Prefer an integer invariant over a memorised formula: remainders
shrink in Euclid, marked composites stay composite in a sieve, accepted random
tickets are equiprobable, and reduced direction pairs are exact.

This chapter builds in three stages: how integers are bounded and guarded
against silent overflow, the core number-theory tools (Euclid, sieves, modular
arithmetic, combinatorics, and randomisation), and integer geometry.

Read it in sequence — each section relies on the invariants and safe-arithmetic
habits established by the ones before it.

> 🧠 **Reframe:** **Where this fits:** Building on fixed-width two's-complement representation from [18 · Bit Manipulation](18-bit-manipulation.md), every algorithm in this chapter replaces fragile floating-point approximations or naive linear loops with **an exact integer invariant** — shrinking remainders, prime-factor sieves, modular residues, or exact 2-D cross products.

---

## Integer overflow and safe arithmetic

### In one line
On the JVM every `Int` is 32 bits of **two's complement**; arithmetic that leaves
the range **wraps around silently** instead of throwing — so the first skill in any
math problem is knowing *when your numbers can escape the box.*

> 🌍 **Real-world analogy.** A five-digit car odometer rolls from `99999` back to
`00000` with no warning. A CPU register is the same odometer in binary — add one
past the top value and you land on the *most negative* number, not on "too big".

**🧠 Why it works (against you).** An `Int` stores values in
`[−2³¹, 2³¹−1] = [−2147483648, 2147483647]`. Addition is done modulo 2³², then the
top bit is reinterpreted as a sign, so `Int.MAX_VALUE + 1` becomes `Int.MIN_VALUE` —
**no trap, no exception.** This is the classic "passes the examples, fails a big
test case."

| Type | Bits | Range | Safe up to ~ |
|------|------|-------|--------------|
| `Int` | 32 | −2 147 483 648 … 2 147 483 647 | ~2.1 × 10⁹ |
| `Long` | 64 | −9.22 × 10¹⁸ … 9.22 × 10¹⁸ | ~9.2 × 10¹⁸ |
| `Double` | 64 | ±1.8 × 10³⁰⁸ (≈15–16 sig. digits) | exact ints to 2⁵³ |

> ⚠️ **Kotlin note.** Kotlin has **no** implicit widening and **no** overflow
> checks. `a + b` on two `Int`s wraps exactly like Java. Kotlin will *not* promote
> to `Long` for you — `val big: Long = a * b` still computes `a * b` in **`Int`**
> first and then widens the already-wrapped result. Widen the *operands*:
> `a.toLong() * b`.

### The two defences

**1 — Detect it: `Math.addExact` / `Math.multiplyExact`.** These `java.lang.Math`
helpers do the operation and **throw `ArithmeticException`** the moment the true
result leaves `Int` (or `Long`) range. Use them when a wrap must never pass silently.

```kotlin
fun overflowDemo() {
    val maximumInt = Int.MAX_VALUE
    val wrapped = maximumInt + 1            // -2147483648, silent
    println(wrapped)
    println(Math.addExact(maximumInt, 1))   // throws ArithmeticException

    Math.multiplyExact(100_000, 100_000)   // throws: 10^10 > Int range
    Math.multiplyExact(100_000L, 100_000L) // fine: 10^10 fits in Long
    Math.toIntExact(5_000_000_000L)        // throws: does not fit in Int
}
```

`addExact`, `subtractExact`, `multiplyExact`, `negateExact`, `incrementExact`,
`toIntExact` all exist for both `Int` and `Long`. `negateExact(Int.MIN_VALUE)`
throws — because `−Int.MIN_VALUE` is not representable (see Pow below).

**2 — Prevent it: widen to `Long`, or restructure the arithmetic.** The classic is
the **binary-search midpoint**. `(low + high) / 2` overflows when `low + high > Int.MAX`.
Two overflow-proof forms:

```kotlin
// (high - low) never overflows when 0 <= low <= high
fun safeMid(low: Int, high: Int): Int = low + (high - low) / 2

// unsigned shift: treats the (possibly wrapped) sum as 32 unsigned bits
fun safeMidShift(low: Int, high: Int): Int = (low + high) ushr 1
```

`ushr` (Kotlin's **unsigned** right shift, Java `>>>`) is the trick: even if
`low + high` overflows into a negative `Int`, its bit pattern is the correct value in
32 *unsigned* bits, and `ushr 1` divides that unsigned value by two. It is correct
whenever `low, high ≥ 0` and `low + high < 2³²` — always true for array indices.

> ⚠️ Kotlin bit ops are **named**: `and or xor shl shr ushr inv()`, **not**
> `& | ^ << >> >>> ~`. `(low + high) ushr 1`, not `(low + high) >>> 1`.

### Where overflow decides the problem

Two staple problems are *entirely about* catching overflow before it happens.

**Reverse Integer (LC 7).** Reverse the digits of a signed 32-bit int; return `0`
if the reversed value overflows. You cannot reverse first and check after — the
overflow already happened. Check **before** each `reversedValue = reversedValue * 10 + digit`.

```kotlin
fun reverse(value: Int): Int {
    var remaining = value
    var reversedValue = 0
    while (remaining != 0) {
        val digit = remaining % 10  // Kotlin keeps the sign: -123 % 10 == -3
        remaining /= 10
        // Would the next step exceed Int.MAX_VALUE (2147483647, last digit 7)?
        if (reversedValue > Int.MAX_VALUE / 10 || (reversedValue == Int.MAX_VALUE / 10 && digit > 7)) return 0
        // ...or fall below Int.MIN_VALUE (-2147483648, last digit -8)?
        if (reversedValue < Int.MIN_VALUE / 10 || (reversedValue == Int.MIN_VALUE / 10 && digit < -8)) return 0
        reversedValue = reversedValue * 10 + digit
    }
    return reversedValue
}
```

Because Kotlin's `%` follows the sign of the dividend, negative numbers reverse
naturally without a special case — `-123 → -321`.

**String to Integer / atoi (LC 8).** Parse an optional sign and leading digits,
**clamp** to `Int.MIN_VALUE` / `Int.MAX_VALUE` on overflow (do not throw). Same
guard, different action:

```kotlin
fun myAtoi(input: String): Int {
    var index = 0; val length = input.length
    while (index < length && input[index] == ' ') index++                 // 1. skip leading spaces
    if (index == length) return 0
    var sign = 1
    if (input[index] == '+' || input[index] == '-') { if (input[index] == '-') sign = -1; index++ }   // 2. optional sign
    var result = 0
    while (index < length && input[index].isDigit()) {                    // 3. digits, clamp on overflow
        val digit = input[index] - '0'                                    // Char - Char = Int in Kotlin
        if (result > Int.MAX_VALUE / 10 || (result == Int.MAX_VALUE / 10 && digit > 7)) {
            return if (sign == 1) Int.MAX_VALUE else Int.MIN_VALUE
        }
        result = result * 10 + digit
        index++
    }
    return sign * result
}
```

**🤔 In plain English.**

| Guard | Reads as |
|-------|----------|
| `result > MAX/10` | "even ×10 alone overflows" → clamp/return now |
| `result == MAX/10 && d > 7` | "×10 is fine but this last digit tips it over" |
| `Int.MAX_VALUE / 10 == 214748364` | the safe ceiling before the final digit |
| last digit `7` / `−8` | the final digits of `2147483647` / `−2147483648` |

**⏱️ Complexity.** Both are O(number of digits) = O(1) for fixed-width ints, O(1)
extra space.

**🎯 How to recognise it.** "32-bit signed integer", "return 0 / clamp on overflow",
"reverse the digits", "may overflow" — all scream *check the bound before you
multiply*.

**🐛 Bugs & edge cases.** `Int.MIN_VALUE` has **no positive counterpart** — `-x`
overflows; widen to `Long` or handle separately. Trailing/leading spaces and lone
`+`/`-` in atoi. Forgetting that midpoint overflow only bites when indices are large.


**🎤 How interviewers probe it.**
- *"Why does `(low+high)/2` fail but `low+(high-low)/2` not?"* — the sum can exceed `Int`;
  the difference can't when `low ≤ high`.
- *"Detect overflow without a wider type."* — compare against `MAX/10` before the
  multiply, as above.
- *"What is `Math.abs(Int.MIN_VALUE)`?"* — still `Int.MIN_VALUE` (negative!); a
  famous trap. Commonly seen in Microsoft/Amazon screens.

> 🏭 **Where this is actually used.** Money, counters and timestamps are held in 64-bit
integers or fixed-point decimals precisely because a silent 32-bit wrap corrupts data
with no error. The 1996 Ariane 5 Flight 501 failure came from exactly this class of
bug — an out-of-range numeric conversion in the inertial-reference software.

> 📖 **Go deeper:** [Kotlin standard library](https://kotlinlang.org/api/latest/jvm/stdlib/) · [18 · Bit Manipulation](18-bit-manipulation.md) · [07 · Binary Search](07-binary-search.md)

---

## GCD, LCM and the extended Euclidean algorithm

### Euclid's algorithm

**In one line.** `gcd(a, b) = gcd(b, a mod b)`, recursed until the second argument
is `0` — the standard logarithmic-time way to find the **greatest common divisor (GCD)**.
The algorithm is named after the ancient Greek mathematician **Euclid of Alexandria**
(c. 300 BC), who presented it in Book VII of his *Elements*.

> 🌍 **Real-world analogy.** You want the largest square tile that paves a
`1071 × 462` floor with no cutting. Tile along the long wall with `462`-side tiles; a
`147`-wide strip is left. Tile *that* strip the same way. The last non-zero strip
width is the biggest tile that works — that width is the GCD.

**🧠 Why it works — the proof.** Write `a = q·b + r` where `r = a mod b`. Claim:
the **set of common divisors of `(a, b)` equals the set of common divisors of
`(b, r)`.** Take any `d` dividing both `a` and `b`. Then `d | (a − q·b) = r`, so
`d` divides `b` and `r`.

Conversely take any `d` dividing both `b` and `r`; then `d | (q·b + r) = a`, so
`d` divides `a` and `b`. The common divisors are identical, hence their greatest
elements match: `gcd(a, b) = gcd(b, r)`. Each step strictly shrinks the second
argument (`0 ≤ r < b`), hitting `0` after **O(log min(a, b))** steps.

```mermaid
flowchart TD
    start["gcd(a, b)"] --> secondZero{"b == 0 ?"}
    secondZero -->|yes| answer["answer is a"]
    secondZero -->|no| remainderStep["remainder = a mod b"]
    remainderStep --> rotatePair["a becomes b, b becomes remainder"]
    rotatePair --> secondZero
```

**Kotlin — non-negative `Long` result when the magnitude fits.**

```kotlin
fun gcd(first: Long, second: Long): Long {
    require(first != Long.MIN_VALUE && second != Long.MIN_VALUE) {
        "|Long.MIN_VALUE| does not fit in Long; use gcdExact"
    }
    var left = Math.abs(first)
    var right = Math.abs(second)
    while (right != 0L) {
        val remainder = left % right
        left = right
        right = remainder
    }
    return left
}

fun gcdExact(first: Long, second: Long): java.math.BigInteger =
    java.math.BigInteger.valueOf(first).abs()
        .gcd(java.math.BigInteger.valueOf(second).abs())
```

**Dry run** on `first = 1071L, second = 462L`:

| step | `left` (start) | `right` (start) | `remainder = left % right` | next `(left, right)` |
|---|---|---|---|---|
| 1 | 1071 | 462 | 147 | `(462, 147)` |
| 2 | 462 | 147 | 21 | `(147, 21)` |
| 3 | 147 | 21 | 0 | `(21, 0)` |
| 4 | 21 | 0 | — | loop ends; return `left = 21` ✓ |

The domain contract is explicit: signs do not affect the GCD;
`gcd(a,0)=|a|`; and `gcd(0,0)=0` by convention. `Long.MIN_VALUE` is the one
magnitude that cannot be returned as a non-negative `Long`, so the checked
`Long` function rejects it and `gcdExact` handles it with `BigInteger`.

### LCM — divide *before* you multiply

The **least common multiple (LCM)** is the smallest positive integer divisible by
both `a` and `b`. By identity, `lcm(a, b) = a / gcd(a, b) * b`. Computing `a·b`
first can overflow; dividing first keeps the intermediate small:

```kotlin
tailrec fun gcd(first: Long, second: Long): Long =
    if (second == 0L) kotlin.math.abs(first) else gcd(second, first % second)

fun lcmChecked(first: Long, second: Long): Long {
    if (first == 0L || second == 0L) return 0L
    val product = Math.multiplyExact(first / gcd(first, second), second) // divide before multiply
    if (product == Long.MIN_VALUE) throw ArithmeticException("LCM does not fit Long")
    return Math.abs(product)
}

fun lcmExact(first: Long, second: Long): java.math.BigInteger {
    if (first == 0L || second == 0L) return java.math.BigInteger.ZERO
    val leftMagnitude = java.math.BigInteger.valueOf(first).abs()
    val rightMagnitude = java.math.BigInteger.valueOf(second).abs()
    return leftMagnitude.divide(leftMagnitude.gcd(rightMagnitude)).multiply(rightMagnitude)
}
```

> ⚠️ **Order and domain both matter.** Divide before multiplying, return a
> non-negative LCM, define `lcm(0,b)=0`, and still use `multiplyExact` because the
> final LCM itself may exceed `Long`. Use `lcmExact` when arbitrary magnitude is
> part of the contract.

### Extended Euclid & Bézout's identity

Euclid finds `g = gcd(a, b)`. The **extended Euclidean algorithm** also returns
integers `x, y` satisfying `a·x + b·y = g` — **Bézout's identity** (named after
French mathematician Étienne Bézout).

When `a` and `b` are **coprime** (`gcd(a, b) = 1`), this solves `a·x + b·y = 1`,
making `x` the modular multiplicative inverse of `a` modulo `b`. This is the
workhorse behind modular inverses (below) and integer puzzles.

```kotlin
// returns Triple(greatestCommonDivisor, firstCoefficient, secondCoefficient)
fun extGcd(first: Long, second: Long): Triple<Long, Long, Long> {
    require(first >= 0L && second >= 0L) {
        "this compact version accepts non-negative inputs; normalise signs first"
    }
    if (second == 0L) return Triple(first, 1L, 0L) // first*1 + second*0 == first
    val (greatestCommonDivisor, coefficientForSecond, coefficientForRemainder) = extGcd(second, first % second)
    return Triple(greatestCommonDivisor, coefficientForRemainder, coefficientForSecond - (first / second) * coefficientForRemainder)
}
```

This compact extended-Euclid version assumes the intermediate coefficients fit
in `Long`; they can overflow for unrestricted inputs. Use `BigInteger` when exact
coefficients over the full `Long` domain are required.

**Why the back-substitution is right.** The recursive call guarantees
`b·x1 + (a mod b)·y1 = g`. For these non-negative inputs, let Kotlin's
`q = a / b`; then `a % b = a − q·b`:

```text
b·x1 + (a − q·b)·y1 = a·y1 + b·(x1 − q·y1) = g
```

so for `a·x + b·y = g` we read off `x = y1`, `y = x1 − q·y1` — exactly the
returned triple.

**Bézout → the Water and Jug Problem (LC 365).** You have jugs of capacity `x` and
`y`; each move fills, empties, or pours between them. Which target amounts `z` are
reachable? After every operation, the amount of water in each jug (and their total) is an integer linear combination `a·x + b·y`, and therefore a multiple of `gcd(x, y)`. By Bézout, the
set of such combinations is exactly the **multiples of `gcd(x, y)`**. Therefore `z`
is reachable iff `z = 0`, or `z ≤ x + y` **and** `z` is divisible by `gcd(x, y)`.

```kotlin
tailrec fun gcd(first: Long, second: Long): Long =
    if (second == 0L) kotlin.math.abs(first) else gcd(second, first % second)

fun canMeasureWater(jugCapacityOne: Int, jugCapacityTwo: Int, target: Int): Boolean {
    if (target == 0) return true
    if (jugCapacityOne.toLong() + jugCapacityTwo < target) return false // can't hold more than both jugs
    val greatestCommonDivisor = gcd(jugCapacityOne.toLong(), jugCapacityTwo.toLong())
    return greatestCommonDivisor != 0L && target % greatestCommonDivisor == 0L
}
```

**⏱️ Complexity.** GCD / extended GCD: **O(log min(a, b))** time, O(1) space
(iterative) or O(log) recursion depth. LCM: same, plus one multiply.

**🎯 How to recognise it.** "largest that divides both", "smallest common multiple",
"reduce a fraction", "reachable amounts", "tile without cutting", "cycle every `a`
vs every `b`" → GCD/LCM. "Find integers `x, y` with `ax + by = …`" → extended
Euclid.

**🐛 Bugs & edge cases.** `gcd(0, 0)`; negative inputs; overflow in `a*b` for LCM
(divide first); confusing `lcm` with `gcd`. In Water-and-Jug, forgetting the
`z ≤ x + y` bound (you cannot store more than both jugs combined).

**🎤 How interviewers probe it.**
- *"Prove `gcd(a,b) = gcd(b, a mod b)`."* — the common-divisor set argument above.
- *"Reduce a fraction to lowest terms."* — divide numerator and denominator by
  their GCD.
- *"Why divide before multiplying in LCM?"* — overflow. A frequent Amazon follow-up.
- *"Which volumes can two jugs measure?"* — multiples of the GCD; explain via Bézout.

> 🏭 **Where this is actually used.** Mechanical engineers use GCD/LCM to work out gear
and pulley ratios and the period after which two rotating parts realign; schedulers
use the same maths to find when two repeating jobs collide, and rational-number
libraries reduce a fraction by dividing both terms by their GCD.

> 📖 **Go deeper:** [Euclidean algorithm (CP-Algorithms)](https://cp-algorithms.com/algebra/euclid-algorithm.html) · [CSES · Mathematics](https://cses.fi/problemset/)

---

## Primes, sieves and factorisation

### Primality by trial division — and why √n is enough

**In one line.** To test if `n` is prime, try dividing by every candidate up to
`√n`; if none divides, `n` is prime.

**🧠 Why √n suffices — the proof.** Suppose `n` is composite, `n = a·b` with
`2 ≤ a ≤ b`. If **both** `a > √n` and `b > √n`, then `a·b > √n·√n = n`, a
contradiction. So every composite `n` has a factor `≤ √n`. Contrapositive: if no
integer in `[2, √n]` divides `n`, then `n` has no non-trivial factor at all — it is
prime. Checking beyond `√n` is wasted work; each large factor is paired with a
small one you already tested.

```kotlin
fun isPrime(candidate: Int): Boolean {
    if (candidate < 2) return false
    if (candidate < 4) return true        // 2 and 3
    if (candidate % 2 == 0) return false  // even > 2
    var divisor = 3
    while (divisor.toLong() * divisor <= candidate) { // divisor*divisor can overflow Int, so widen
        if (candidate % divisor == 0) return false
        divisor += 2                      // only odd divisors remain
    }
    return true
}
```

> ⚠️ `divisor * divisor` overflows `Int` once `divisor ≈ 46341` (`46341² > Int.MAX`). For `candidate` up to
> `Int.MAX` use `divisor.toLong() * divisor` in the loop test — a bug that only triggers on
> large primes.

**⏱️** O(√n) time, O(1) space.

### Sieve of Eratosthenes — all primes up to n

When you need **every** prime up to `n` (e.g. *Count Primes*), don't test each in
isolation — cross out multiples with a sieve. A **sieve** is an algorithmic
technique that systematically filters out composite numbers by marking multiples,
named after the physical sieve that separates grains from debris. The
**Sieve of Eratosthenes** is named after the ancient Greek polymath
**Eratosthenes of Cyrene** (c. 276–194 BC), who devised it around 240 BC.

> 🌍 **Real-world analogy.** Lay the numbers `2…n` out as pebbles in a long row. Walk
the row counting in twos and flip every pebble you land on; walk it again counting in
threes, then fives, and so on. You never inspect a pebble to judge whether it is
prime — you only flip the ones that are a multiple of something. Whatever is still
face-up at the end is prime.

**🧠 Why the O(n log log n) bound.** Starting from each prime `p`, you cross out
`n/p` multiples. Total work is `Σ n/p` over primes `p ≤ n`, i.e.
`n · Σ (1/p)`. The sum of reciprocals of primes up to `n` grows like
**`ln ln n`** (Mertens' theorem — the "harmonic series of the primes" diverges, but
excruciatingly slowly). Hence total work ≈ **`n · ln ln n`**, essentially linear.
The naïve "test each number to its root" is `Σ √k ≈ n√n` — vastly worse.

```mermaid
flowchart TD
    markCandidates["mark all 2..limit as prime"] --> startCandidate["candidate = 2"]
    startCandidate --> withinRoot{"candidate*candidate <= limit ?"}
    withinRoot -->|no| primesRemain["survivors are the primes"]
    withinRoot -->|yes| stillPrime{"is candidate still marked prime ?"}
    stillPrime -->|no| nextCandidate["candidate = candidate + 1"]
    stillPrime -->|yes| crossMultiples["cross out candidate*candidate, then add candidate repeatedly"]
    crossMultiples --> nextCandidate
    nextCandidate --> withinRoot
```

```kotlin
fun sieve(limit: Int): BooleanArray {
    val composite = BooleanArray(limit + 1) // composite[index] == false && index >= 2 ⇒ prime
    var candidate = 2
    while (candidate.toLong() * candidate <= limit) { // stop at √limit (unmarked survivors are prime)
        if (!composite[candidate]) {
            var multiple = candidate * candidate       // smaller multiples were already crossed out
            while (multiple <= limit) { composite[multiple] = true; multiple += candidate }
        }
        candidate++
    }
    return composite
}
```

Two optimisations worth stating: start crossing at `p·p` (every smaller multiple of
`candidate` already has a smaller prime factor), and stop the outer loop at `√limit`.

**Count Primes (LC 204).** Count primes strictly below `n`: run the sieve and count
the unmarked entries in `[2, n)` — worked in full in the problem set below.

**Segmented sieve — note.** A plain sieve needs `O(n)` memory, impossible for
`n = 10¹²`. To find primes in a high range `[L, R]`, first sieve primes up to `√R`,
then use them to cross out composites in a window `[L, R]` of size `R − L + 1`. That
is the **segmented sieve** — same idea, O(√R + (R−L)) memory. Rarely coded in an
interview, but naming it earns credit.

### SPF sieve → O(log n) factorisation

A one-line upgrade stores, for each number, its **smallest prime factor (SPF)**.
Then any `m ≤ n` factorises in **O(log m)** by repeatedly dividing out its SPF.

```kotlin
fun smallestPrimeFactors(limit: Int): IntArray {
    val smallestPrimeFactor = IntArray(limit + 1) // smallestPrimeFactor[index] = smallest prime dividing index
    for (candidate in 2..limit) {
        if (smallestPrimeFactor[candidate] == 0) { // candidate is prime
            var multiple = candidate
            while (multiple <= limit) { if (smallestPrimeFactor[multiple] == 0) smallestPrimeFactor[multiple] = candidate; multiple += candidate }
        }
    }
    return smallestPrimeFactor
}

fun factorise(value: Int, smallestPrimeFactor: IntArray): Map<Int, Int> {
    var remaining = value
    val factorCounts = HashMap<Int, Int>()        // prime -> exponent
    while (remaining > 1) {
        val primeFactor = smallestPrimeFactor[remaining]
        while (remaining % primeFactor == 0) { factorCounts.merge(primeFactor, 1, Int::plus); remaining /= primeFactor }
    }
    return factorCounts
}
```

Each inner division removes at least a factor of `2` from `remaining`, so the number of
divisions is O(log m). Precompute smallest-prime factors once, factorise many queries cheaply.

### Divisor count and sum straight from the factorisation

If `n = p₁^e₁ · p₂^e₂ · … · p_k^e_k`, then:

- **Number of divisors** `d(n) = Π (eᵢ + 1)` — each prime independently contributes
  an exponent from `0..eᵢ`, so the choices multiply.
- **Sum of divisors** `σ(n) = Π (pᵢ^{eᵢ+1} − 1) / (pᵢ − 1)` — the product of the
  geometric series `1 + pᵢ + pᵢ² + … + pᵢ^{eᵢ}` for each prime.

```kotlin
fun divisorCountAndSum(factorisation: Map<Int, Int>): Pair<Long, Long> {
    var count = 1L
    var sum = 1L
    for ((prime, exponent) in factorisation) {
        count *= (exponent + 1)
        var term = 1L                             // accumulate 1 + p + ... + p^exponent
        var primePower = 1L
        for (exponentStep in 1..exponent) { primePower *= prime; term += primePower }
        sum *= term
    }
    return count to sum
}
```

**🎯 How to recognise it.** "count primes up to n", "is n prime", "how many
divisors", "factorise many queries", "sum of divisors", "distinct prime factors" →
sieve family. "Just one primality test" → trial division to √n.

**🐛 Bugs & edge cases.** `n < 2` (no primes; `0` and `1` are not prime); `candidate*candidate`
overflow; sieving with `Int` multiples near `Int.MAX`; off-by-one in "primes below
`n`" vs "up to `n`".

**🎤 How interviewers probe it.**
- *"Why √n?"* — the paired-factor proof.
- *"Sieve complexity and why."* — `n·Σ(1/p) ≈ n ln ln n`.
- *"Factorise a stream of numbers ≤ 10⁶ fast."* — SPF sieve, O(log) each.
- *"Count divisors of n!"* — Legendre's formula per prime (see Trailing Zeroes).
- *"Test primality for numbers too huge for O(√n) trial division."* — the
  **Miller–Rabin primality test** (developed by Gary Miller and Michael Rabin),
  a probabilistic test running in O(k log³ n) time.
- *"Factorise massive composites beyond trial division."* — **Pollard's rho
  algorithm** (invented by John Pollard), an expected O(n^(1/4)) cycle-finding method.

> 🏭 **Where this is actually used.** Cryptographic key generation (RSA, DSA) sieves out
small prime factors before spending time on an expensive probabilistic primality test,
and the difficulty of factorising a large semiprime is the security assumption RSA
rests on. Hash functions and hash-table sizes are chosen as primes for the same
divisibility reasons.

> 📖 **Go deeper:** [Sieve of Eratosthenes (CP-Algorithms)](https://cp-algorithms.com/algebra/sieve-of-eratosthenes.html) · [CSES · Mathematics](https://cses.fi/problemset/) · [05 · Hashing](05-hashing.md)

---

## Modular arithmetic

### Why problems say "answer modulo 1e9+7"

Counting problems (paths, arrangements, subsequences) explode super-exponentially —
the true answer can have thousands of digits. Reporting it **mod a fixed prime**
keeps every intermediate inside a machine word (O(1) arithmetic) yet stays uniquely
checkable.

**Why `1_000_000_007`?** It is **prime** (so Fermat division works), and sits just
above `10⁹`/below `2³⁰`. Any two reduced values (`< m`) multiply to `< 10¹⁸` —
safely inside `Long` — **provided you cast to `Long` first**.

> 🌍 **Real-world analogy.** A twelve-hour clock face. Nine hours after eight o'clock is
one o'clock; the hands never run off the dial no matter how many hours you add.
Working "mod `m`" is the same dial with `m` marks — you keep only the position on the
dial and throw away the number of complete laps, so the value can never grow.

### The distributive rules (and the negative fix)

Modulo distributes over `+`, `−`, `×`:

```text
(a + b) mod m = ((a mod m) + (b mod m)) mod m
(a − b) mod m = ((a mod m) − (b mod m) + m) mod m
(a × b) mod m = ((a mod m) × (b mod m)) mod m
```

Kotlin/Java `%` is a signed remainder, so `(-7) % 3 == -1`, not `2`. Require a
positive modulus and use `Math.floorMod` for the canonical residue:

```kotlin
fun mod(value: Long, modulus: Long): Long {
    require(modulus > 0) { "modulus must be positive" }
    return Math.floorMod(value, modulus)                // always in [0, modulus)
}
```

> ⚠️ **Modular multiplication overflow — the classic silent bug.** Two `Int`s near
> `10⁹` multiply to ~`10¹⁸` — which **overflows `Int` catastrophically** and even
> approaches the `Long` ceiling. Always cast to `Long` and reduce **after every
> multiply**; never chain three multiplies without reducing.

```kotlin
private const val MAX_SAFE_LONG_MOD = 3_037_000_499L

fun mod(value: Long, modulus: Long): Long = ((value % modulus) + modulus) % modulus

fun mulMod(left: Long, right: Long, modulus: Long): Long {
    require(modulus >= 1L && modulus <= MAX_SAFE_LONG_MOD) {
        "(modulus-1)^2 must fit Long; use BigInteger for a larger modulus"
    }
    return mod(left, modulus) * mod(right, modulus) % modulus
}

fun mulModExact(left: Long, right: Long, modulus: Long): Long {
    require(modulus > 0)
    val bigModulus = java.math.BigInteger.valueOf(modulus)
    return java.math.BigInteger.valueOf(left).mod(bigModulus)
        .multiply(java.math.BigInteger.valueOf(right).mod(bigModulus))
        .mod(bigModulus)
        .longValueExact()
}
```

The common modulus `1_000_000_007` is below the safe bound. For larger positive
`Long` moduli, use `BigInteger` (or a carefully written add-and-double
multiplication) rather than allowing `Long` multiplication to wrap.

### Binary exponentiation (fast power)

**In one line.** Compute `aⁿ` in **O(log n)** multiplies by squaring, halving the
exponent each step. In modular arithmetic, this is known as **modular exponentiation**
when performed modulo `m`.

> 🌍 **Real-world analogy.** Folding a sheet of paper. One fold makes two layers, two
folds make four, and ten folds make 1024 — you reach a thousand layers with ten
actions rather than a thousand. Squaring doubles the exponent at each step in exactly
the same way.

**🧠 The derivation.** Split on the parity of `n`:

```text
aⁿ = (a^(n/2))²          if n is even
aⁿ = a · (a^((n-1)/2))²  if n is odd
```

Reading `n` bit by bit: keep a running `base = a^(2^k)`; whenever bit `k` of `n` is
set, fold `base` into the result. `n` has `⌊log₂ n⌋ + 1` bits → O(log n) multiplies.

```mermaid
flowchart TD
    initialise["result = 1, currentPower = base, exponent = exponentValue"] --> stillBits{"exponent > 0 ?"}
    stillBits -->|no| done["answer is result"]
    stillBits -->|yes| bitSet{"lowest bit of exponent set ?"}
    bitSet -->|yes| multiplyResult["result = mulMod(result, currentPower, modulus)"]
    bitSet -->|no| keepResult["leave result"]
    multiplyResult --> squarePower["currentPower = mulMod(currentPower, currentPower, modulus)"]
    keepResult --> squarePower
    squarePower --> shiftExponent["exponent = exponent shr 1"]
    shiftExponent --> stillBits
```

```kotlin
private const val MAX_SAFE_LONG_MOD = 3_037_000_499L

fun mulMod(left: Long, right: Long, modulus: Long): Long =
    Math.floorMod(left, modulus) * Math.floorMod(right, modulus) % modulus

fun power(base: Long, exponentValue: Long, modulus: Long): Long {
    require(exponentValue >= 0) { "negative exponents need a modular inverse" }
    require(modulus >= 1L && modulus <= MAX_SAFE_LONG_MOD)
    var result = 1L % modulus                  // modulus == 1 correctly starts at 0
    var currentPower = Math.floorMod(base, modulus)
    var exponent = exponentValue
    while (exponent > 0) {
        if ((exponent and 1L) == 1L) result = mulMod(result, currentPower, modulus)
        currentPower = mulMod(currentPower, currentPower, modulus)
        exponent = exponent shr 1             // next bit
    }
    return result
}
```

**🤔 In plain English.**

| Line | Meaning |
|------|---------|
| `(exponent and 1L) == 1L` | "is the current lowest bit of the exponent a 1?" |
| `result = mulMod(result, currentPower, modulus)` | fold this power-of-two chunk into the answer safely |
| `currentPower = mulMod(currentPower, currentPower, modulus)` | advance `currentPower` from `a^(2^k)` to `a^(2^(k+1))` |
| `exponent = exponent shr 1` | drop the bit we just processed |

> 🏭 **Where this is actually used.** RSA and classical finite-field Diffie–Hellman compute
`base^exp mod m` with this square-and-multiply loop, which is why constant-time variants
matter for side-channel resistance. Modern TLS has largely moved to elliptic-curve
Diffie–Hellman, and TLS 1.3 removed RSA key exchange altogether, so the same
square-and-multiply idea now usually runs over curve points rather than integers.

> 📖 **Go deeper:** [Binary exponentiation (CP-Algorithms)](https://cp-algorithms.com/algebra/binary-exp.html) · [18 · Bit Manipulation](18-bit-manipulation.md)

### Modular inverse — dividing under a modulus

You cannot "divide" mod `m` directly because division is not closed under modular
congruence. Instead, you multiply by the **modular inverse** `a⁻¹`, defined as the
unique integer modulo `m` satisfying `a · a⁻¹ ≡ 1 (mod m)`.

A modular inverse exists if and only if `a` and `m` are **coprime** (`gcd(a, m) = 1`).
Euler's totient theorem states that `a^φ(m) ≡ 1 (mod m)`, where **Euler's totient
function** `φ(m)` (named after Swiss mathematician Leonhard Euler) counts the positive
integers up to `m` that are coprime to `m`.

**Fermat's little theorem — when `m` is prime.** Discovered by French mathematician
**Pierre de Fermat** in 1640. When `m` is prime, every `a ≢ 0 (mod m)` is coprime to
`m`, so `φ(m) = m − 1`. This yields `a^(m−1) ≡ 1 (mod m)`, which rearranges to
`a · a^(m−2) ≡ 1 (mod m)`. Therefore `a⁻¹ ≡ a^(m−2) (mod m)` — computed via a
single fast power:

```kotlin
private const val MAX_SAFE_LONG_MOD = 3_037_000_499L

fun mulMod(left: Long, right: Long, modulus: Long): Long =
    Math.floorMod(left, modulus) * Math.floorMod(right, modulus) % modulus

fun power(base: Long, exponentValue: Long, modulus: Long): Long {
    var result = 1L % modulus
    var currentPower = Math.floorMod(base, modulus)
    var exponent = exponentValue
    while (exponent > 0) {
        if ((exponent and 1L) == 1L) result = mulMod(result, currentPower, modulus)
        currentPower = mulMod(currentPower, currentPower, modulus)
        exponent = exponent shr 1
    }
    return result
}

fun modInverse(value: Long, modulus: Long): Long {
    require(modulus > 1 && modulus <= MAX_SAFE_LONG_MOD)
    require(Math.floorMod(value, modulus) != 0L) { "zero has no inverse" }
    // Caller contract: modulus is prime.
    return power(value, modulus - 2, modulus)
}
```

**Extended Euclid — general, when `gcd(a, m) = 1`.** Works for **any** modulus (not
necessarily prime), provided `a` and `m` are coprime. Solve `a·x + m·y = 1`; then
`x` is `a⁻¹`:

```kotlin
fun modInverseGeneral(value: Long, modulus: Long): Long {
    require(modulus > 1) { "modulus must be greater than 1" }
    val bigModulus = java.math.BigInteger.valueOf(modulus)
    return java.math.BigInteger.valueOf(value).mod(bigModulus)
        .modInverse(bigModulus)                    // throws if gcd(value, modulus) != 1
        .longValueExact()
}
```

| Method | Needs | Cost | Use when |
|--------|-------|------|----------|
| Fermat `a^(m−2)` | `m` prime, `a ≢ 0` | O(log m) | mod is `10⁹+7` (the usual case) |
| Extended Euclid | `gcd(a, m) = 1` | O(log m) | `m` **not** prime, or you already have `extGcd` |

**⏱️ Complexity.** Fast power and both inverses: O(log exponent) / O(log m) time,
O(1) space.

**🎯 How to recognise it.** "answer modulo …", "it may be very large", "count …
modulo", `nCr mod p`, "x^n mod m", "modular inverse". `Pow(x, n)` is the same engine
without the modulus.

**🐛 Bugs & edge cases.** `mod <= 0`; a negative exponent without an inverse;
forgetting to reduce after each multiply; assuming reduced `Long` factors can
always multiply safely; using Fermat on a **composite** modulus; and trying to
invert zero.

**🎤 How interviewers probe it.**
- *"Compute `x^n mod m` fast."* — binary exponentiation.
- *"Why `1e9+7`?"* — prime, bounded, `Long`-safe products.
- *"Divide `a/b` under a prime modulus."* — multiply by `b^(m−2)`.
- *"Modulus isn't prime — now what?"* — extended Euclid inverse (needs
  `gcd(a,m)=1`). A sharp Google-style follow-up.
- *"Solve a system of congruences across coprime moduli."* — the
  **Chinese remainder theorem (CRT)** uniquely reconstructs the solution
  modulo the product of the moduli.

> 🏭 **Where this is actually used.** Hash functions, checksums and hash-table probing
reduce modulo a large prime so that values spread evenly, and databases route a row to
a shard with `key mod shardCount`. A modular inverse is how RSA derives its private
exponent from the public one during key generation.

> 📖 **Go deeper:** [Modular inverse (CP-Algorithms)](https://cp-algorithms.com/algebra/module-inverse.html) · [Modular arithmetic (Wikipedia)](https://en.wikipedia.org/wiki/Modular_arithmetic) · [Fermat's little theorem (Wikipedia)](https://en.wikipedia.org/wiki/Fermat%27s_little_theorem)

---

## Combinatorics

**Combinatorics** is the branch of discrete mathematics concerned with counting,
arranging, and selecting items from finite sets without exhaustive enumeration.

> 🌍 **Real-world analogy.** Picking a five-a-side team from a squad of twelve. If you
only care *who* takes the pitch, that is a combination. If you also hand out numbered
shirts, the same five people now count as many different line-ups — that is a
permutation. Combinatorics counts the team sheets without writing any of them out.

### Permutations vs combinations

- **Permutations** (order matters): `P(n, r) = n! / (n − r)!`.
- **Combinations** (order irrelevant): `C(n, r) = n! / (r!·(n − r)!)`, read
  "n choose r". Symmetric: `C(n, r) = C(n, n − r)`.

### Computing `nCr` without overflow

Factorials overflow almost immediately (`21!` blows past `Long`). Three safe
techniques, pick by context:

**1 — Pascal's triangle DP** (`C(i, j) = C(i−1, j) + C(i−1, j−1)`). This checked
`Long` version is exact only while the answer fits:

```kotlin
fun binomial(itemCount: Int, chosenCount: Int): Long {
    require(itemCount >= 0)
    if (chosenCount < 0 || chosenCount > itemCount) return 0
    val smallerChosenCount = minOf(chosenCount, itemCount - chosenCount)
    val row = LongArray(smallerChosenCount + 1)
    row[0] = 1
    for (currentItemCount in 1..itemCount)
        for (selected in minOf(currentItemCount, smallerChosenCount) downTo 1) // use the OLD row[selected-1]
            row[selected] = Math.addExact(row[selected], row[selected - 1])
    return row[smallerChosenCount]
}
```

**2 — Exact multiplicative formula with `BigInteger`.** Dividing each step is
mathematically exact, but `result * numerator` can overflow `Long` **before** that
division. `BigInteger` removes the unsafe intermediate:

```kotlin
fun nCr(itemCount: Int, chosenInput: Int): java.math.BigInteger {
    require(itemCount >= 0)
    if (chosenInput < 0 || chosenInput > itemCount) return java.math.BigInteger.ZERO
    val chosenCount = minOf(chosenInput, itemCount - chosenInput) // symmetry: fewer multiplies
    var result = java.math.BigInteger.ONE
    for (step in 0 until chosenCount) {
        result = result
            .multiply(java.math.BigInteger.valueOf((itemCount - step).toLong()))
            .divide(java.math.BigInteger.valueOf((step + 1).toLong()))
    }
    return result
}
```

**Why the division is always exact.** After loop step `step`, the invariant is
`result == C(n, step + 1)`, an integer. Concretely `result·(n − step)` equals
`C(n, step)·(n − step)`, and dividing by `(step + 1)` yields `C(n, step + 1)` — the product of
`step + 1` consecutive integers is always divisible by `(step + 1)!`, so no remainder is
ever lost.

**3 — Factorials + modular inverse (for mod-p answers).** When the problem wants
`C(n, r) mod p`, precompute factorials and their inverses once, then answer each
query in O(1):

```kotlin
private const val MAX_SAFE_LONG_MOD = 3_037_000_499L

fun mulMod(left: Long, right: Long, modulus: Long): Long =
    Math.floorMod(left, modulus) * Math.floorMod(right, modulus) % modulus

fun power(base: Long, exponentValue: Long, modulus: Long): Long {
    var result = 1L % modulus
    var currentPower = Math.floorMod(base, modulus)
    var exponent = exponentValue
    while (exponent > 0) {
        if ((exponent and 1L) == 1L) result = mulMod(result, currentPower, modulus)
        currentPower = mulMod(currentPower, currentPower, modulus)
        exponent = exponent shr 1
    }
    return result
}

fun precomputeFactorials(maxCount: Int, modulus: Long): Pair<LongArray, LongArray> {
    require(maxCount >= 0)
    require(modulus >= 2L && modulus <= MAX_SAFE_LONG_MOD && maxCount.toLong() < modulus) {
        "caller must supply a prime modulus with 0 <= maxCount < modulus"
    }
    val factorials = LongArray(maxCount + 1); val inverseFactorials = LongArray(maxCount + 1)
    factorials[0] = 1
    for (value in 1..maxCount) factorials[value] = mulMod(factorials[value - 1], value.toLong(), modulus)
    inverseFactorials[maxCount] = power(factorials[maxCount], modulus - 2, modulus) // Fermat inverse of maxCount!
    for (value in maxCount downTo 1)
        inverseFactorials[value - 1] = mulMod(inverseFactorials[value], value.toLong(), modulus)
    return factorials to inverseFactorials
}
fun nCrMod(itemCount: Int, chosenCount: Int, factorials: LongArray, inverseFactorials: LongArray, modulus: Long): Long {
    require(itemCount >= 0 && itemCount.toLong() < modulus)
    require(modulus >= 2L && modulus <= MAX_SAFE_LONG_MOD)
    if (chosenCount < 0 || chosenCount > itemCount) return 0
    require(factorials.size > itemCount && inverseFactorials.size > itemCount)
    return mulMod(mulMod(factorials[itemCount], inverseFactorials[chosenCount], modulus), inverseFactorials[itemCount - chosenCount], modulus)
}
```

The factorial method requires a **prime** modulus and `0 <= n < mod`; otherwise
`n!` may be `0 mod mod` and have no Fermat inverse. The code checks the numeric
conditions, while primality remains an explicit caller guarantee. For composite
moduli or `n >= mod`, use prime-factor methods, Lucas-style methods where
applicable, or a problem-specific DP.

### The named counting tools

| Tool | Formula / statement | Answers |
|------|---------------------|---------|
| **Stars and bars** | non-neg solutions of `x₁+…+x_k = n` is `C(n + k − 1, k − 1)` | distribute `n` identical items into `k` bins |
| **Inclusion–exclusion** | `\|A∪B∪C\| = Σ\|Aᵢ\| − Σ\|Aᵢ∩Aⱼ\| + \|A₁∩A₂∩A₃\| − …` | count with "at least one forbidden" constraints |
| **Pigeonhole** | `n` items in `m < n` boxes ⇒ some box has ≥ 2 | prove a collision / duplicate must exist |
| **Catalan** | `Cₙ = C(2n, n)/(n+1)` | BSTs, balanced parens, triangulations |
| **Derangements** | `!n = (n−1)(!(n−1) + !(n−2))` | permutations with **no** fixed point |

### Catalan numbers

`Cₙ = C(2n, n)/(n + 1)`, with recurrence `C₀ = 1`,
`C_{n+1} = Σ_{i=0}^{n} Cᵢ · C_{n−i}`. The sequence is `1, 1, 2, 5, 14, 42, …`.

They count a startling number of structures — all isomorphic to "balanced things":

- **Unique BSTs with `n` keys (LC 96)** — pick a root `k`; left subtree from `k−1`
  keys, right from `n−k`; sum the products → the Catalan recurrence.
- **Valid parenthesis sequences** of `n` pairs.
- **Triangulations** of a convex `(n + 2)`-gon.
- **Monotonic lattice paths** below the diagonal (Dyck paths).

```kotlin
fun catalan(count: Int): java.math.BigInteger {
    require(count >= 0)
    val catalanNumbers = Array(count + 1) { java.math.BigInteger.ZERO }
    catalanNumbers[0] = java.math.BigInteger.ONE
    for (totalNodes in 1..count)
        for (leftSize in 0 until totalNodes)
            catalanNumbers[totalNodes] = catalanNumbers[totalNodes].add(catalanNumbers[leftSize].multiply(catalanNumbers[totalNodes - 1 - leftSize]))
    return catalanNumbers[count]
}
```

`Catalan(35)` is the last Catalan number that fits in signed `Long`; a `Long`
implementation should require `n <= 35` and use checked add/multiply. Use the
`BigInteger` version above for exact larger values, or compute modulo a stated
modulus with safe modular multiplication.

**Derangements** count permutations where nothing stays put — `!n`. Recurrence
`!0 = 1, !1 = 0, !n = (n−1)(!(n−1) + !(n−2))`; equivalently `!n = n!·Σ (−1)ᵏ/k!`,
so `!n / n! → 1/e ≈ 0.368` — roughly a third of all shuffles fix nothing.

- **⏱️ Complexity.** `nCr` multiplicative O(min(r, n−r)) big-integer operations;
  Pascal O(n·r); factorial precompute O(n) then O(1) per query; Catalan by recurrence
  O(n²) big-integer operations (or O(n) via the
  `Cₙ = Cₙ₋₁·2(2n−1)/(n+1)` closed step).
- **🎯 How to recognise it.** "how many ways", "count arrangements", "number of BSTs",
  "balanced parentheses count", "distribute identical items", "no element in its
  place" → combinatorics; match the phrasing to the table above.
- **🐛 Bugs & edge cases.** Negative `n`; `r < 0` or `r > n` (answer `0`);
  overflow in both the final answer **and intermediate products**; Pascal ascending
  `j`; composite moduli; `n >= mod`; and forgetting `C(n,r)=C(n,n-r)`.

**🎤 How interviewers probe it.**
- *"`nCr` without overflow?"* — multiplicative divide-as-you-go, or mod inverse.
- *"Number of BSTs with n nodes?"* — Catalan; derive the convolution.
- *"Count strings avoiding a pattern."* — inclusion–exclusion.
- *"Prove two people in a room share a birthday-month among 13."* — pigeonhole.

> 🏭 **Where this is actually used.** Counting arrangements is the foundation of applied
probability and statistics: A/B-test significance, lottery and card-game odds, and
error-correcting-code design all reduce to "how many ways". Test engineers use the
same counts to size combinatorial configuration matrices.

> 📖 **Go deeper:** [OEIS](https://oeis.org/) · [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) · [17 · Dynamic Programming](17-dynamic-programming.md)

---

## Probability and expectation

In probability, the **expectation** (or expected value) is the long-run average
value of a random variable, computed by weighting each possible outcome by its
probability. When analysing randomised algorithms, linearity of expectation is
one of the most powerful tools available because it holds even when variables
are dependent.

> 🌍 **Real-world analogy.** A village raffle. You do not need to know how the tickets
were drawn to work out your average winnings — multiply each prize by its chance and
add them up. That sum *is* the expectation, and linearity says you may total several
raffles separately even when entering one changes your odds in another.

### Linearity of expectation

**In one line.** `E[X + Y] = E[X] + E[Y]` **always** — even when `X` and `Y` are
dependent — so you never need the joint distribution: decompose into a **sum of
indicator variables**, compute each tiny probability, and add.

**Concrete example — fixed points of a random permutation.** Shuffle `n` distinct
cards; how many land in their original position *on average*? Let `Xᵢ = 1` if card
`i` is a fixed point. Any single card is equally likely to be in any position, so
`P(Xᵢ = 1) = 1/n`, hence `E[Xᵢ] = 1/n`. By linearity:

```text
E[fixed points] = E[Σ Xᵢ] = Σ E[Xᵢ] = n · (1/n) = 1
```

**Exactly one, on average, for every `n`** — no need to touch the (hard)
distribution of derangements. That is the trick interviewers are testing.

### Reservoir sampling — uniform pick from a stream of unknown length

**In one line.** Choose `k` items uniformly from a stream you can't rewind and whose
length `n` you don't know in advance, using **O(k)** memory.

**🧠 Why it works (k = 1, then generalise).** Keep the first item. For the `i`-th
item (`i` from `1`), replace the stored one with probability `1/i`. Claim: after
seeing `n` items every one survives with probability `1/n`.

Item `t` becomes stored at step `t` with probability `1/t`, then must **survive**
every later step `s > t`, each of which replaces it with probability `1/s` (survives
with `1 − 1/s = (s−1)/s`):

```text
P(t is final) = (1/t) · Π_{s=t+1}^{n} (s−1)/s
              = (1/t) · (t/(t+1))·((t+1)/(t+2))···((n−1)/n)
              = (1/t) · (t/n) = 1/n        ← telescoping product
```

Every item lands at exactly `1/n`. For general `k`, item `i > k` is admitted with
probability `k/i` and, if admitted, evicts a uniformly random current member; the
same telescoping gives every item a final probability of **`k/n`**.

```kotlin
fun reservoirSample(stream: Iterator<Int>, sampleSize: Int): IntArray {
    require(sampleSize >= 0)
    if (sampleSize == 0) return IntArray(0)

    val reservoir = IntArray(sampleSize)
    val random = java.util.concurrent.ThreadLocalRandom.current()
    var seen = 0L
    var filled = 0
    while (stream.hasNext()) {
        val item = stream.next()
        check(seen < Long.MAX_VALUE) { "stream count exceeds Long" }
        if (seen < sampleSize.toLong()) {
            reservoir[seen.toInt()] = item
            filled++
        } else {
            val replacementIndex = random.nextLong(seen + 1) // uniform in [0, seen]
            if (replacementIndex < sampleSize.toLong()) reservoir[replacementIndex.toInt()] = item
        }
        seen++
    }
    return reservoir.copyOf(filled)                  // short stream returns all items
}
```

Contract details: `sampleSize` must be non-negative. If the stream contains fewer than
`sampleSize` items, the result contains every item and has that shorter length; it does not
return zero-filled fake samples. A `Long` count avoids the `seen + 1` overflow that an
`Int` counter can hit on a very long stream. Time is `O(n)`, memory is
`O(min(k,n))`, and for `n >= k` every item is included with probability `k/n`.

### Random Pick with Weight (LC 528) — prefix sums + binary search

Pick an `index` with probability `weights[index] / Σweights`. Build the **prefix sums**; draw a
uniform target in `[1, total]`; the winning index is the **first prefix ≥ target** —
a textbook [binary search on the answer](07-binary-search.md).

```kotlin
class WeightedPicker(weights: IntArray) {
    private val prefix = IntArray(weights.size)
    private val total: Int
    private val random = java.util.Random()
    init {
        var sum = 0
        for (index in weights.indices) { sum += weights[index]; prefix[index] = sum }
        total = sum
    }
    fun pickIndex(): Int {
        val target = random.nextInt(total) + 1         // uniform in 1..total
        var low = 0; var high = prefix.size - 1
        while (low < high) {                           // lower-bound search
            val middle = (low + high) ushr 1
            if (prefix[middle] < target) low = middle + 1 else high = middle
        }
        return low
    }
}
```

Each `index` owns the target range `(prefix[index-1], prefix[index]]` of width exactly `weights[index]`,
so it is chosen with probability `weights[index]/total`. See
[binary search](07-binary-search.md) for the lower-bound template.

### Shuffle an Array / Fisher–Yates (LC 384) — and the bias trap

The algorithm was designed by English statistician **Ronald Fisher** and British
mathematician **Frank Yates** in 1938.

**Correct shuffle.** Walk from the end; swap each position with a random earlier-or-same index
(inclusive):

```kotlin
class Shuffler(private val original: IntArray) {
    private val currentOrder = original.copyOf()
    private val random = java.util.Random()
    fun reset(): IntArray { original.copyInto(currentOrder); return currentOrder }
    fun shuffle(): IntArray {
        for (lastUnshuffledIndex in currentOrder.size - 1 downTo 1) {
            val swapIndex = random.nextInt(lastUnshuffledIndex + 1) // inclusive upper bound
            val savedValue = currentOrder[lastUnshuffledIndex]; currentOrder[lastUnshuffledIndex] = currentOrder[swapIndex]; currentOrder[swapIndex] = savedValue
        }
        return currentOrder
    }
}
```

**⚠️ Why the naïve version is biased.** A **bias** in random permutation generation
means certain permutations appear with higher probability than others, destroying
uniformity. The tempting bug is "for each `i`, swap with a random index in `[0, n−1]`".
That makes exactly `nⁿ` equally likely swap-sequences.

However, there are only `n!` distinct permutations. For `n ≥ 3`, **`n!` does not
divide `nⁿ`** (e.g. `n = 3`: `3³ = 27`, `3! = 6`, and `27/6 = 4.5`). Since you
cannot split `27` sequences equally into `6` outcomes, some permutations are
strictly more likely than others.

Fisher–Yates picks `j ∈ [0, i]`, producing exactly `n·(n−1)···1 = n!` equally likely
sequences, one per permutation. This "why is my shuffle wrong?" question is a
frequent follow-up in interviews.

### Implement Rand10() Using Rand7() (LC 470) — rejection sampling

You have a uniform `rand7()` (1..7); build a uniform `rand10()` (1..10). Two calls
give a uniform value in `1..49`; **reject** the top `9` to keep a clean multiple of
`10`, then map:

```kotlin
// rand7() is supplied by the judge: uniform in 1..7. Stubbed here so the block runs.
fun rand7(): Int = java.util.concurrent.ThreadLocalRandom.current().nextInt(1, 8)

fun rand10(): Int {
    while (true) {
        val ticket = (rand7() - 1) * 7 + (rand7() - 1) // uniform 0..48
        if (ticket < 40) return ticket % 10 + 1        // keep 0..39 → 1..10 uniformly
    }
}
```

**Expected calls.** Each trial spends **2** `rand7()` calls and succeeds with
probability `40/49`. Expected trials `= 49/40`, so expected `rand7()` calls
`= 2 · 49/40 = 98/40 = 2.45`. Rejection wastes a little but keeps the result exactly
uniform — the accepted range `0..39` is an exact multiple of `10`.

- **⏱️ Complexity.** Reservoir O(n) time / O(k) space; weighted pick O(n) build then
  O(log n) per query; Fisher–Yates O(n) / O(1); Rand10 O(1) expected (geometric).
- **🎯 How to recognise it.** "expected value / on average", "stream too big to store",
  "pick proportional to weight", "shuffle uniformly", "build a uniform generator from
  another" → this toolbox.
- **🐛 Bugs & edge cases.** Off-by-one in `nextInt(lastUnshuffledIndex + 1)` (must be **inclusive** of
  `lastUnshuffledIndex`); swapping with `[0, n−1]` (biased); not rejecting the leftover band in Rand10
  (non-uniform); reusing one RNG object vs re-seeding each call (re-seeding destroys
  randomness).

**🎤 How interviewers probe it.**
- *"Sample one line uniformly from a huge file."* — reservoir sampling, prove `1/n`.
- *"Why is the obvious shuffle biased?"* — `nⁿ` not divisible by `n!`.
- *"Expected `rand7` calls for `rand10`?"* — `2·49/40 = 2.45`.
- *"Weighted random pick?"* — prefix sums + binary search (LC 528).

> 🏭 **Where this is actually used.** Fisher–Yates shuffling gives fair card deals, music
shuffle and randomised A/B-test assignment. Reservoir sampling is how log pipelines and
telemetry agents keep a uniform sample of an unbounded stream, and weighted picking
drives load balancing and ad selection.

> 📖 **Go deeper:** [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) · [07 · Binary Search](07-binary-search.md) · [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md)

---

## Digit manipulation

### Working with digits directly (no strings)

Peeling digits is `n % 10` (last digit) and `n / 10` (drop it). Building is
`x = x * 10 + digit`. Most "digit" problems want **no string conversion** — it is
faster and dodges allocation.

**Palindrome Number (LC 9) — reverse only half.** Negative numbers are never
palindromes; numbers ending in `0` (except `0` itself) can't be. Reverse the back
half until it meets the front half — this also sidesteps overflow (the half never
exceeds the original):

```kotlin
fun isPalindrome(value: Int): Boolean {
    if (value < 0 || (value % 10 == 0 && value != 0)) return false
    var remaining = value
    var reversedHalf = 0
    while (remaining > reversedHalf) { reversedHalf = reversedHalf * 10 + remaining % 10; remaining /= 10 }
    return remaining == reversedHalf || remaining == reversedHalf / 10 // odd length: drop the middle digit
}
```

**Count digits** — loop dividing by 10 (exact, unlike `log10` rounding):

```kotlin
fun countDigits(value: Long): Int {
    var remainingNegative = if (value > 0) -value else value // stay non-positive; Long.MIN_VALUE is safe
    var count = 1
    while (remainingNegative <= -10) {
        remainingNegative /= 10
        count++
    }
    return count
}
```

Working in negative space avoids `Math.abs(Long.MIN_VALUE)`, which remains
negative because `2^63` does not fit in signed `Long`. Examples:
`countDigits(0)=1`, `countDigits(-42)=2`, and
`countDigits(Long.MIN_VALUE)=19`.

### Digital root and the mod-9 proof

The **digital root** repeatedly sums digits until one digit remains
(`38 → 11 → 2`). Closed form for `n > 0`: `1 + (n − 1) % 9`.

**🧠 Why mod 9.** Since `10 ≡ 1 (mod 9)`, every power `10ᵏ ≡ 1`, so
`n = Σ dₖ·10ᵏ ≡ Σ dₖ (mod 9)` — **a number and its digit sum are congruent mod 9.**
Iterating the digit sum preserves the value mod 9 and shrinks to a single digit. For
`n > 0` that digit is `n mod 9`, except that a multiple of 9 has root `9` (not `0`).
The formula `1 + (n − 1) % 9` encodes exactly this: it maps `9 → 9`, `18 → 9`,
`10 → 1`, `0 → 0`.

```kotlin
fun digitalRoot(value: Int): Int = if (value == 0) 0 else 1 + (value - 1) % 9 // LC 258 "Add Digits"
```

### Base conversion (bijective and ordinary)

Ordinary base-`b`: repeatedly take `n % b` (a digit) and `n /= b`, then reverse.

```kotlin
fun toBase(value: Int, base: Int): String {
    require(base in 2..36)
    if (value == 0) return "0"
    val digits = "0123456789abcdefghijklmnopqrstuvwxyz"
    val builder = StringBuilder()
    val isNegative = value < 0
    var remaining = if (isNegative) -value.toLong() else value.toLong() // widen before magnitude
    while (remaining > 0) {
        builder.append(digits[(remaining % base).toInt()])
        remaining /= base
    }
    if (isNegative) builder.append('-')
    return builder.reverse().toString()
}
```

The base is restricted to `2..36` because the digit alphabet has 36 symbols.
Widening before negation makes `Int.MIN_VALUE` safe; `Math.abs(value)` would
overflow while still in `Int`.

**Excel Sheet Column Number (LC 171)** — a normal base-26 with `A = 1 … Z = 26`:

```kotlin
fun titleToNumber(columnTitle: String): Int {
    var result = 0
    for (letter in columnTitle) result = result * 26 + (letter - 'A' + 1)
    return result
}
```

**Excel Sheet Column Title (LC 168)** — the inverse is **bijective base-26**: there
is no "zero digit", so subtract `1` before each `% 26`:

```kotlin
fun convertToTitle(columnNumber: Int): String {
    val builder = StringBuilder()
    var remainingColumnNumber = columnNumber
    while (remainingColumnNumber > 0) {
        remainingColumnNumber-- // shift 1..26 down to 0..25 (the "off-by-one" that defines it)
        builder.append('A' + remainingColumnNumber % 26) // Char + Int = Char in Kotlin
        remainingColumnNumber /= 26
    }
    return builder.reverse().toString()
}
```

The `remainingColumnNumber--` is the whole trick: ordinary base-26 has digits `0..25`, but columns run
`1..26` (`Z` is `26`, then `AA` is `27`), so each place is offset by one. Miss it and
`Z` wrongly becomes `A0`.

### Roman numerals both directions

**Roman → Integer (LC 13).** Scan left to right; **subtract** a symbol whose value is
less than the one to its right (`IV = 4`), otherwise add:

```kotlin
fun romanToInt(roman: String): Int {
    val symbolValues = mapOf('I' to 1, 'V' to 5, 'X' to 10, 'L' to 50,
                             'C' to 100, 'D' to 500, 'M' to 1000)
    var total = 0
    for (index in roman.indices) {
        val currentValue = symbolValues.getValue(roman[index])
        if (index + 1 < roman.length && currentValue < symbolValues.getValue(roman[index + 1])) total -= currentValue else total += currentValue
    }
    return total
}
```

**Integer → Roman (LC 12).** Greedily peel the largest value, including the six
subtractive pairs, from a fixed descending table:

```kotlin
fun intToRoman(number: Int): String {
    val values = intArrayOf(1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1)
    val symbols = arrayOf("M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I")
    val builder = StringBuilder()
    var remainingNumber = number
    for (index in values.indices) while (remainingNumber >= values[index]) { builder.append(symbols[index]); remainingNumber -= values[index] }
    return builder.toString()
}
```

**🎯 How to recognise it.** "without converting to a string", "reverse the digits",
"palindrome number", "Excel column", "Roman numeral", "digit sum / digital root",
"base-k representation".

**🐛 Bugs & edge cases.** Negative numbers and trailing zeros in palindrome; the
`remainingColumnNumber--` in bijective base-26; `Int.MIN_VALUE` abs; digital-root `0`; subtractive Roman
pairs.

**🎤 How interviewers probe it.**
- *"Palindrome number without converting to a string."* — reverse half.
- *"Excel column title / number."* — 1-indexed base-26, decrement before modulo on the way out.
- *"`O(1)` digital root."* — `1 + (n−1) % 9`, and prove the mod-9 congruence.

> 📖 **Go deeper:** [Modular arithmetic (Wikipedia)](https://en.wikipedia.org/wiki/Modular_arithmetic) · [04 · Arrays & Strings](04-arrays-and-strings.md)

---

## Fast numeric algorithms

### Pow(x, n) — LC 50

Binary exponentiation on `Double`, with the `Int.MIN_VALUE` trap. `−Int.MIN_VALUE`
overflows `Int`, so **widen the exponent to `Long` before negating**:

```kotlin
fun myPow(baseValue: Double, exponentInput: Int): Double {
    var exponent = exponentInput.toLong()    // widen: -(Int.MIN_VALUE) is unrepresentable in Int
    var base = baseValue
    if (exponent < 0) { base = 1.0 / base; exponent = -exponent }
    var result = 1.0
    while (exponent > 0) {
        if ((exponent and 1L) == 1L) result *= base
        base *= base
        exponent = exponent shr 1
    }
    return result
}
```

### Matrix exponentiation — linear recurrences in O(log n)

Any linear recurrence can be written as a matrix acting on a state vector; raising
that matrix to the `n`-th power with binary exponentiation gives the `n`-th term in
**O(log n)**. Fibonacci is the canonical case:

```text
[ F(n+1) ]   [ 1  1 ]^n   [ F(1) ]          [ 1  1 ]^n   [ F(n+1)  F(n)   ]
[ F(n)   ] = [ 1  0 ]    · [ F(0) ]   and    [ 1  0 ]   = [ F(n)    F(n-1) ]
```

**Why `[[1,1],[1,0]]`.** Multiplying `[[1,1],[1,0]]` by `[F(n+1), F(n)]ᵀ` yields
`[F(n+1)+F(n), F(n+1)]ᵀ = [F(n+2), F(n+1)]ᵀ` — exactly the recurrence. So the matrix
"advances" the state by one step; its `n`-th power advances `n` steps.

```kotlin
fun fib(position: Int): Long {
    if (position == 0) return 0
    var result = arrayOf(longArrayOf(1, 0), longArrayOf(0, 1)) // identity matrix
    var base = arrayOf(longArrayOf(1, 1), longArrayOf(1, 0))   // transition matrix
    var exponent = position
    while (exponent > 0) {
        if ((exponent and 1) == 1) result = multiplyMatrices(result, base)
        base = multiplyMatrices(base, base)
        exponent = exponent shr 1
    }
    return result[0][1]                                       // = F(position)
}
private fun multiplyMatrices(leftMatrix: Array<LongArray>, rightMatrix: Array<LongArray>): Array<LongArray> {
    val product = Array(2) { LongArray(2) }
    for (row in 0..1) for (col in 0..1) for (sharedIndex in 0..1) product[row][col] += leftMatrix[row][sharedIndex] * rightMatrix[sharedIndex][col]
    return product
}
```

> ⚠️ Fibonacci overflows `Long` at `F(93)`. For large `position` do every matrix multiply **mod `m`**
> (reduce each `product[row][col]`). The O(log n) matrix trick shines when the recurrence index
> is huge (e.g. `n = 10¹⁸`) and you want the answer mod a prime.

### Newton's method for integer sqrt — LC 69

Named after **Sir Isaac Newton** and **Joseph Raphson**, the **Newton–Raphson method**
approximates roots of `f(root) = 0` via tangent lines. For integer square root, return
`⌊√x⌋` using integer-only Newton iteration on `f(root) = root² − x`. The update
`root ← root − f(root)/f'(root) = root − (root² − x)/(2·root) = (root + x/root)/2`
converges *downward* to the floor from an overshoot start:

```kotlin
fun mySqrt(value: Int): Int {
    if (value < 2) return value
    var root = value.toLong() // Long so root*root cannot overflow
    while (root * root > value) root = (root + value / root) / 2 // Newton step; decreases to ⌊√value⌋
    return root.toInt()
}
```

**Dry run** on `value = 8`:

| iteration | `root` (in) | `root² > value`? | `(root + value / root) / 2` | next `root` |
|---|---|---|---|---|
| 1 | 8 | 64 > 8 (yes) | (8 + 8/8) / 2 = 9 / 2 | 4 |
| 2 | 4 | 16 > 8 (yes) | (4 + 8/4) / 2 = 6 / 2 | 3 |
| 3 | 3 | 9 > 8 (yes) | (3 + 8/3) / 2 = 5 / 2 | 2 |
| 4 | 2 | 4 > 8 (no) | — | loop ends; return `2` ✓ |

Each iteration roughly **doubles the correct digits** (quadratic convergence), so it
finishes in a handful of steps. The `Long` start guards `root * root` from overflowing.

**🎯 How to recognise it.** "x^n", "compute quickly / large exponent", "n-th
Fibonacci for huge n", "integer square root". Any recurrence with **enormous index**
→ matrix power.

**🐛 Bugs & edge cases.** `Int.MIN_VALUE` exponent (widen); `x = 0, 1` in sqrt;
`root*root` overflow (`Long`); Fibonacci `Long` overflow (`mod`); negative base with even
exponent in `Pow`.

> 📖 **Go deeper:** [Binary exponentiation (CP-Algorithms)](https://cp-algorithms.com/algebra/binary-exp.html) · [OEIS](https://oeis.org/) · [17 · Dynamic Programming](17-dynamic-programming.md)

---

## Geometry that actually appears

Interview geometry is small, exact, and almost entirely **integer**-based. Master
three core concepts: the **cross product** (measuring signed parallelogram area
and turn direction), **collinear** points (points on the same straight line),
and the **convex hull** (the smallest convex polygon enclosing a set of points).

> 🌍 **Real-world analogy.** Stand at point `A` and face point `B`. Is point `C` to your
left or your right? The cross product answers that with a single integer — positive
for left, negative for right, zero for dead ahead. The convex hull is the shape a
rubber band snaps into when you stretch it around a board of nails.

Avoid floating-point slopes and square roots wherever possible — integer cross
products and squared distances keep every geometric decision exact.

### Points, vectors and the cross product

This implementation deliberately restricts each coordinate to
`[-10⁹,10⁹]`. Coordinate differences then fit in `[-2·10⁹,2·10⁹]`, and the
largest cross-product magnitude is at most `8·10¹⁸`, which fits `Long`. Arbitrary
`Long` coordinates do **not** have that guarantee; use `BigInteger` or checked
arithmetic for a wider domain.

```kotlin
private const val GEOMETRY_COORD_LIMIT = 1_000_000_000L

data class Point(val pointX: Long, val pointY: Long) {
    init {
        require(pointX in -GEOMETRY_COORD_LIMIT..GEOMETRY_COORD_LIMIT)
        require(pointY in -GEOMETRY_COORD_LIMIT..GEOMETRY_COORD_LIMIT)
    }
}

// (pointB − pointA) × (pointC − pointA): twice the signed area; sign = orientation.
fun cross(pointA: Point, pointB: Point, pointC: Point): Long =
    (pointB.pointX - pointA.pointX) * (pointC.pointY - pointA.pointY) - (pointB.pointY - pointA.pointY) * (pointC.pointX - pointA.pointX)
```

**🧠 Why the sign is an orientation test.** The 2-D cross product
`(pointB−pointA) × (pointC−pointA)` is the signed area of the parallelogram spanned by `pointA→pointB` and `pointA→pointC`.
Its **sign** tells you which way `pointC` bends off the ray `pointA → pointB`:

```mermaid
flowchart TD
    crossFormula["cross = (pointB-pointA) x (pointC-pointA)"] --> signCheck{"sign of cross"}
    signCheck -->|positive| counterClockwise["counter-clockwise: pointC is left of pointA to pointB"]
    signCheck -->|zero| collinearPoints["collinear: pointA, pointB, pointC on one line"]
    signCheck -->|negative| clockwise["clockwise: pointC is right of pointA to pointB"]
```

**🤔 In plain English.**

| Sign of `cross(pointA, pointB, pointC)` | Turn `pointA → pointB → pointC` | Geometric meaning |
|---|---|---|
| `> 0` | left turn | `pointC` is to the **left**, CCW |
| `= 0` | straight | `pointA, pointB, pointC` are **collinear** |
| `< 0` | right turn | `pointC` is to the **right**, CW |

> ⚠️ With coordinates in `[-10⁹,10⁹]`, vector components reach `2·10⁹`, each
> product can reach `4·10¹⁸`, and their difference can approach `8·10¹⁸`.
> That fits `Long` but obliterates `Int`; wider coordinates need `BigInteger`.

### Collinearity, area and segment intersection

**Collinearity — use the cross product, never slopes.** Three points are collinear
iff `cross(pointA, pointB, pointC) == 0`. Comparing slopes `(pointB.pointY−pointA.pointY)/(pointB.pointX−pointA.pointX)` invites
division-by-zero on vertical lines and floating-point error; the cross product is a
single exact integer expression:

```kotlin
data class Point(val pointX: Long, val pointY: Long)

fun cross(pointA: Point, pointB: Point, pointC: Point): Long =
    (pointB.pointX - pointA.pointX) * (pointC.pointY - pointA.pointY) - (pointB.pointY - pointA.pointY) * (pointC.pointX - pointA.pointX)

fun collinear(pointA: Point, pointB: Point, pointC: Point): Boolean = cross(pointA, pointB, pointC) == 0L
```

**Polygon area — the shoelace formula.** For vertices in order, twice the signed
area is `Σ (xᵢ·y_{i+1} − x_{i+1}·yᵢ)`. It literally "laces" consecutive coordinates:

```kotlin
data class Point(val pointX: Long, val pointY: Long)

fun twiceSignedArea(vertices: List<Point>): Long {
    var sum = 0L
    val vertexCount = vertices.size
    for (index in 0 until vertexCount) {
        val nextIndex = (index + 1) % vertexCount
        val forward = Math.multiplyExact(vertices[index].pointX, vertices[nextIndex].pointY)
        val backward = Math.multiplyExact(vertices[nextIndex].pointX, vertices[index].pointY)
        sum = Math.addExact(sum, Math.subtractExact(forward, backward))
    }
    return sum                       // area = abs(sum) / 2.0 ; sign encodes CW/CCW winding
}
```

The coordinate bound makes each edge term fit, but a polygon with many vertices
can still have a total doubled area outside `Long`. `addExact` reports that case
instead of wrapping. Use a `BigInteger` accumulator when the polygon-size/area
contract does not guarantee a `Long` result.

**Segment intersection.** The complete inclusive contract returns `true` for a
proper crossing, an endpoint touch, or any collinear overlap. Let:

- `orientationOne = orientation(firstStart, firstEnd, secondStart)` and `orientationTwo = orientation(firstStart, firstEnd, secondEnd)`;
- `orientationThree = orientation(secondStart, secondEnd, firstStart)` and `orientationFour = orientation(secondStart, secondEnd, firstEnd)`.

A proper crossing requires strict opposite sides in both pairs. If an orientation
is zero, the corresponding point is on the infinite line, so `onSegment` must
also check that it lies inside the segment's bounding box.

```kotlin
data class Point(val pointX: Long, val pointY: Long)

fun cross(pointA: Point, pointB: Point, pointC: Point): Long =
    (pointB.pointX - pointA.pointX) * (pointC.pointY - pointA.pointY) - (pointB.pointY - pointA.pointY) * (pointC.pointX - pointA.pointX)

private fun orientation(pointA: Point, pointB: Point, pointC: Point): Int =
    cross(pointA, pointB, pointC).compareTo(0L) // -1 clockwise, 0 straight, +1 CCW

private fun onSegment(segmentStart: Point, segmentEnd: Point, testPoint: Point): Boolean =
    testPoint.pointX in minOf(segmentStart.pointX, segmentEnd.pointX)..maxOf(segmentStart.pointX, segmentEnd.pointX) &&
    testPoint.pointY in minOf(segmentStart.pointY, segmentEnd.pointY)..maxOf(segmentStart.pointY, segmentEnd.pointY)

fun segmentsIntersect(firstStart: Point, firstEnd: Point, secondStart: Point, secondEnd: Point): Boolean {
    val orientationOne = orientation(firstStart, firstEnd, secondStart)
    val orientationTwo = orientation(firstStart, firstEnd, secondEnd)
    val orientationThree = orientation(secondStart, secondEnd, firstStart)
    val orientationFour = orientation(secondStart, secondEnd, firstEnd)

    if (orientationOne == 0 && onSegment(firstStart, firstEnd, secondStart)) return true
    if (orientationTwo == 0 && onSegment(firstStart, firstEnd, secondEnd)) return true
    if (orientationThree == 0 && onSegment(secondStart, secondEnd, firstStart)) return true
    if (orientationFour == 0 && onSegment(secondStart, secondEnd, firstEnd)) return true

    fun opposite(firstSign: Int, secondSign: Int) = (firstSign < 0 && secondSign > 0) || (firstSign > 0 && secondSign < 0)
    return opposite(orientationOne, orientationTwo) && opposite(orientationThree, orientationFour)
}
```

Do not test opposite signs by multiplying two cross products: two valid `Long` cross
products can overflow when multiplied. Comparing signs directly is safe.

| Case | Segments | `(orientationOne,orientationTwo,orientationThree,orientationFour)` | Deciding rule | Result |
|---|---|---|---|---|
| proper crossing | `(0,0)-(4,4)` and `(0,4)-(4,0)` | `(+,-,-,+)` | both orientation pairs are strict opposites | true |
| endpoint touching | `(0,0)-(4,0)` and `(4,0)-(4,3)` | `(0,+,+,0)` | `(4,0)` is collinear and inside both bounding boxes | true |
| collinear overlap | `(0,0)-(5,0)` and `(3,0)-(7,0)` | `(0,0,0,0)` | endpoint `(3,0)` lies on the first segment | true |
| collinear disjoint | `(0,0)-(2,0)` and `(3,0)-(5,0)` | `(0,0,0,0)` | no endpoint lies inside the other segment | false |

Time and extra space are `O(1)`. Solving two line equations is a poor alternative:
parallel/vertical lines and endpoint bounds add more cases. For intersections among
many segments, use a sweep-line algorithm instead of testing every pair.

### Convex hull — Andrew's monotone chain

Of the many hull algorithms, **Andrew's monotone chain** is the one worth memorising:
it is O(n log n), all-integer, and short. Sort points by `(pointX, pointY)`; sweep once
left→right building the **lower** hull, once right→left building the **upper** hull,
popping any point that would create a non-left turn.

```mermaid
flowchart LR
    sortPoints["sort points by pointX then pointY"] --> lowerScan["scan left to right building lower hull"]
    lowerScan --> upperScan["scan right to left building upper hull"]
    upperScan --> popBadTurns["pop non-left (clockwise or collinear) turns"]
    popBadTurns --> joinChains["concatenate the two chains"]
```

```kotlin
data class Point(val pointX: Long, val pointY: Long)

fun cross(pointA: Point, pointB: Point, pointC: Point): Long =
    (pointB.pointX - pointA.pointX) * (pointC.pointY - pointA.pointY) - (pointB.pointY - pointA.pointY) * (pointC.pointX - pointA.pointX)

fun convexHull(points: List<Point>): List<Point> {
    val sortedPoints = points.distinct().sortedWith(compareBy({ point -> point.pointX }, { point -> point.pointY }))
    if (sortedPoints.size <= 1) return sortedPoints

    val lower = ArrayList<Point>()
    for (candidatePoint in sortedPoints) {
        while (lower.size >= 2 &&
               cross(lower[lower.size - 2], lower[lower.size - 1], candidatePoint) <= 0)
            lower.removeAt(lower.size - 1)            // keep only strict left turns
        lower.add(candidatePoint)
    }

    val upper = ArrayList<Point>()
    for (candidatePoint in sortedPoints.asReversed()) {
        while (upper.size >= 2 &&
               cross(upper[upper.size - 2], upper[upper.size - 1], candidatePoint) <= 0)
            upper.removeAt(upper.size - 1)
        upper.add(candidatePoint)
    }

    // Each chain contains both endpoints; omit its last endpoint before joining.
    return lower.dropLast(1) + upper.dropLast(1)
}
```

**🧠 Why it is O(n log n).** The sort dominates at O(n log n). Each hull pass is
O(n) amortised: every point is **pushed once and popped at most once**, so the total
push/pop work is linear. Using `<= 0` in the pop test discards collinear points,
returning only true corners (use `< 0` to keep boundary-collinear points, e.g. for
*Erect the Fence*).

**Concrete trace.**

- **Start with:** `[(0,0), (1,1), (2,0), (1,-1), (1,0), (2,2)]`
- **After sorting by `(x,y)`:** `[(0,0), (1,-1), (1,0), (1,1), (2,0), (2,2)]`

Selected lower-hull events:

| new point | last turn before adding | action | lower after action |
|---|---:|---|---|
| `(0,0)` | — | push | `[(0,0)]` |
| `(1,-1)` | — | push | `[(0,0),(1,-1)]` |
| `(1,0)` | `+1` | left turn, keep | `[(0,0),(1,-1),(1,0)]` |
| `(1,1)` | `0` | pop `(1,0)`, then push | `[(0,0),(1,-1),(1,1)]` |
| `(2,0)` | `-2` | pop `(1,1)`, then push | `[(0,0),(1,-1),(2,0)]` |
| `(2,2)` | `+2` | left turn, keep | `[(0,0),(1,-1),(2,0),(2,2)]` |

The reverse sweep builds the upper chain `[(2,2),(0,0)]`; points `(1,1)`,
`(1,0)`, and `(1,-1)` are popped because they are collinear with or below the
upper boundary. After dropping duplicate endpoints, the expected counter-clockwise
hull is:

`[(0,0), (1,-1), (2,0), (2,2)]`.

| Pop condition | Boundary policy | Effect on the example |
|---|---|---|
| `cross <= 0` | discard collinear points between two extremes | `(1,1)` is removed from the diagonal boundary; return corners only |
| `cross < 0` | discard only clockwise turns | boundary-collinear points such as `(1,1)` are kept |

If `< 0` is used, a point can appear in both chains in an all-collinear input;
deduplicate the final concatenation when the required output is “every boundary
point”. The invariant in either version is that each partial chain contains no
forbidden turn.

### Max Points on a Line — LC 149 — gcd slopes, not doubles

For each anchor point, count how many others share the same **direction**. The trap
is representing direction as a `Double` slope.

**⚠️ Why avoid doubles.** A `Double` slope discards the exact integer structure
and needs conventions for vertical lines and signed zero. With bounded integer
coordinates, equivalent rational slopes often round the same, but relying on that
is a weaker and less portable proof than canonical reduction. Store direction as
a **reduced integer pair** `(deltaX, deltaY)` divided by `gcd`, with a canonical sign:

```kotlin
private const val GEOMETRY_COORD_LIMIT = 1_000_000_000L

fun maxPoints(points: Array<IntArray>): Int {
    require(points.all { coordinates ->
        coordinates.size >= 2 &&
        coordinates[0].toLong() in -GEOMETRY_COORD_LIMIT..GEOMETRY_COORD_LIMIT &&
        coordinates[1].toLong() in -GEOMETRY_COORD_LIMIT..GEOMETRY_COORD_LIMIT
    })
    val pointCount = points.size
    if (pointCount <= 2) return pointCount
    var best = 1
    for (anchorIndex in 0 until pointCount) {
        val directionCounts = HashMap<Pair<Int, Int>, Int>() // reduced direction -> count on that line
        var duplicates = 0
        var bestDirection = 0
        for (compareIndex in anchorIndex + 1 until pointCount) {
            var deltaX = points[compareIndex][0] - points[anchorIndex][0]
            var deltaY = points[compareIndex][1] - points[anchorIndex][1]
            if (deltaX == 0 && deltaY == 0) {
                duplicates++
                continue
            }
            val greatestCommonDivisor = gcdInt(Math.abs(deltaX), Math.abs(deltaY))
            deltaX /= greatestCommonDivisor; deltaY /= greatestCommonDivisor
            if (deltaX < 0 || (deltaX == 0 && deltaY < 0)) { deltaX = -deltaX; deltaY = -deltaY } // canonical sign
            val count = directionCounts.getOrDefault(deltaX to deltaY, 0) + 1
            directionCounts[deltaX to deltaY] = count
            bestDirection = maxOf(bestDirection, count)
        }
        best = maxOf(best, 1 + duplicates + bestDirection)
    }
    return best
}
private fun gcdInt(first: Int, second: Int): Int {
    var left = first; var right = second
    while (right != 0) { val remainder = left % right; left = right; right = remainder }
    return left
}
```

Reducing by `gcd` and forcing a canonical sign makes `(2, 4)`, `(1, 2)`, and
`(−1, −2)` all collapse to the same key `(1, 2)`. O(n²) time, O(n) space.

### K Closest Points to Origin — LC 973

Rank by **squared** distance `x² + y²` (avoid `sqrt` — it is slower and inexact) and
take the `k` smallest. Two standard routes, both in the
[heaps chapter](12-heaps-and-priority-queues.md):

```kotlin
private fun distanceSquared(point: IntArray): Long =
    Math.addExact(
        Math.multiplyExact(point[0].toLong(), point[0].toLong()),
        Math.multiplyExact(point[1].toLong(), point[1].toLong())
    )

fun kClosest(points: Array<IntArray>, resultCount: Int): Array<IntArray> {
    // max-heap of size resultCount on squared distance: O(n log resultCount), O(resultCount) space
    val heap = java.util.PriorityQueue<IntArray>(
        compareByDescending<IntArray> { point -> distanceSquared(point) }
    )
    for (point in points) { heap.offer(point); if (heap.size > resultCount) heap.poll() }
    return Array(resultCount) { heap.poll() }
}
```

The helper uses checked multiplication/addition: it supports every point whose
squared distance fits `Long` and throws instead of wrapping otherwise. Use
`BigInteger` distance keys if the coordinate contract permits a larger exact
result.

A **quickselect** partition on squared distance gives O(n) average time — the
optimal answer when `k` is close to `n`. See
[heaps & priority queues](12-heaps-and-priority-queues.md) for the heap-vs-quickselect
trade-off.

### Closest pair of points — a name to drop

Finding the two nearest of `n` points is the classic **divide-and-conquer** result:
split by median `x`, recurse, then scan a thin strip around the divide where only a
constant number of candidates can beat the best — **O(n log n)**. Rarely coded live,
but naming the strip argument signals depth.

**🎯 How to recognise it.** "orientation / turn direction", "are these collinear",
"polygon area", "convex hull / fence / rubber band", "points on a line", "k nearest
to origin", "do segments cross" → integer geometry.

**🐛 Bugs & edge cases.** `Int` overflow in cross products (use `Long`); slope-as-
double precision; duplicate/coincident points; vertical lines; `< 0` vs `<= 0` in the
hull (keep vs drop collinear); using `sqrt` where squared distance suffices.

**🎤 How interviewers probe it.**
- *"Left or right turn?"* — sign of the cross product.
- *"Collinear without division?"* — cross product `== 0`.
- *"Why not store slopes as doubles?"* — precision; use reduced gcd pairs.
- *"Convex hull in O(n log n)?"* — monotone chain; each point pushed/popped once.

> 🏭 **Where this is actually used.** Orientation and cross-product tests drive collision
detection in game and physics engines and polygon overlay in CAD and GIS packages
(area, containment, clipping). Convex hulls give cheap bounding shapes that reject
most intersection tests before any expensive check runs.

> 📖 **Go deeper:** [CP-Algorithms](https://cp-algorithms.com/) · [Competitive Programmer's Handbook](https://cses.fi/book/book.pdf) · [12 · Heaps & Priority Queues](12-heaps-and-priority-queues.md)

---

## Numerical care

A short section that saves whole submissions.

- **Epsilon comparison ($\epsilon$-comparison).** Do not use `==` for results of
  inexact floating arithmetic. Binary floating-point cannot represent most decimal
  fractions exactly, so `0.1 + 0.2 != 0.3`. Instead, use an **epsilon comparison**
  with a tolerance threshold `tolerance`, scaled to value magnitude:

  ```kotlin
  fun almostEqual(left: Double, right: Double, tolerance: Double = 1e-9): Boolean {
      require(tolerance >= 0.0 && tolerance.isFinite())
      if (left == right) return true                  // includes equal infinities
      if (!left.isFinite() || !right.isFinite()) return false // NaN or unequal infinities
      val scale = maxOf(1.0, Math.abs(left), Math.abs(right))
      return Math.abs(left - right) <= tolerance * scale
  }
  ```

  This contract returns `true` for equal finite values and equal infinities,
  `false` for every comparison involving `NaN`, and `false` for opposite or
  finite-vs-infinite values.
- **Catastrophic cancellation.** Occurs when subtracting two nearly equal
  floating-point numbers. The leading significant digits cancel, leaving only
  rounding noise and causing massive relative precision loss. Reorganise
  algebraic expressions (e.g. rewrite `√(x+1) − √x` as `1 / (√(x+1) + √x)`)
  to avoid subtracting near-equal quantities directly.
- **Prefer exact integer arithmetic.** Cross products, `gcd`-reduced slopes, and
  rational comparisons `a/b vs c/d` → `a*d vs c*b` (mind sign & overflow) keep
  geometry and number theory **exact**. Reach for `Double` only when the problem is
  inherently continuous.
- **Squared distances beat `sqrt`.** Comparing `dx² + dy²` avoids a slow, inexact
  square root and stays in integers.
- **Reduce early, widen early.** Take `mod` after every multiply; cast to `Long`
  *before* multiplying, not after.

💡 **The meta-lesson of this chapter:** most "hard math" interview bugs are not
mathematical — they are `Int` where you needed `Long`, `==` where you needed
`< tolerance`, or a divide that should have come first. Fix the arithmetic hygiene and the
algorithms are short.

---

## 📋 Problem set — math & number theory

Ordered easy → hard. ⭐ = must-do (high frequency in big-tech loops). Six worked in
full; the rest are triggers to drill.

> Before reading any solution below, write its four-line contract yourself: what you are
> given, what you must return, the brute force, and the target complexity. Then compare.

### 🧩 Worked: 1. Reverse Integer ⭐

🔗 **[LeetCode 7 · Reverse Integer](https://leetcode.com/problems/reverse-integer/)** — *Medium*

> 🌍 **Real-world framing:** Validating untrusted integer payloads before committing a multiplication — the canonical "detect overflow before it happens" problem.

- **Difficulty & archetype.** **Medium** — the canonical "detect overflow before it happens" problem; almost every loop has a variant.
- **Restate.** Reverse the decimal digits of a signed 32-bit integer; return `0` if the result would fall outside `[−2³¹, 2³¹−1]`. Sample I/O: `123 → 321`; `2147483647 → 0`.
- **The trigger.** "32-bit signed", "return 0 on overflow" → you must **check the bound before** the multiply, because after it the wrap already happened.
- **Brute force.** Reverse into a `Long`, then check the range — works, but the problem is really testing whether you can do it *within* `Int`. String conversion allocates extra memory and still requires explicit range and sign handling. The `Int`-only guard is the intended answer.
- **Key insight.** Before `reversedValue = reversedValue * 10 + digit`, compare `reversedValue` against `Int.MAX_VALUE / 10` (= 214748364) and the final digit `7` (and the negative mirror `−214748364`, digit `−8`).

```kotlin
fun reverse(value: Int): Int {
    var remaining = value
    var reversedValue = 0
    while (remaining != 0) {
        val digit = remaining % 10          // sign-preserving in Kotlin
        remaining /= 10
        if (reversedValue > Int.MAX_VALUE / 10 || (reversedValue == Int.MAX_VALUE / 10 && digit > 7)) return 0
        if (reversedValue < Int.MIN_VALUE / 10 || (reversedValue == Int.MIN_VALUE / 10 && digit < -8)) return 0
        reversedValue = reversedValue * 10 + digit
    }
    return reversedValue
}
```

**Dry run** on `value = 2147483647` (`Int.MAX`):

| step | remaining | digit | reversedValue before | guard hit? |
|------|---|-------|-----------|------------|
| 1 | 214748364 | 7 | 0 | no → reversedValue = 7 |
| 2 | 21474836 | 4 | 7 | no → reversedValue = 74 |
| … | … | … | … | … |
| 10 | 0 | 2 | 746384741 | `reversedValue > 214748364` → **return 0** ✓ |

**Complexity.** O(#digits) = O(1) time, O(1) space. **Why it works:** the guard
compares against the exact threshold `MAX/10` before multiplying, so the wrap is
caught the step *before* it would occur.

**Variants.** atoi (LC 8) — same guard, but **clamp** to `MIN/MAX` instead of
returning `0`. Palindrome Number (LC 9) — reverse half to avoid overflow entirely.

---

### 🧩 Worked: 2. Excel Sheet Column Title

🔗 **[LeetCode 168 · Excel Sheet Column Title](https://leetcode.com/problems/excel-sheet-column-title/)** — *Easy*

> 🌍 **Real-world framing:** Generating 1-indexed spreadsheet column headers (`A..Z`, `AA..ZZ`) where there is no zero digit.

- **Difficulty & archetype.** **Easy** — the cleanest example of a **bijective** number system; the pre-modulo decrement is a favourite "explain the off-by-one" moment.
- **Restate.** Map a positive integer to its spreadsheet column label: `1 → A`, `26 → Z`, `27 → AA`, `28 → AB`, …
- **The trigger.** "columns `A..Z` then `AA`", "convert number to label" → base-26 — but a base with digits `1..26` and **no zero**.
- **Brute force.** There isn't a meaningfully different one; the subtlety is the encoding, not the speed.
- **Key insight.** Ordinary base-26 uses digits `0..25`; Excel uses `1..26`. Subtract `1` **before** each `% 26` to shift into `0..25`, emit the letter, then `/= 26`.

```kotlin
fun convertToTitle(columnNumber: Int): String {
    val builder = StringBuilder()
    var remainingColumnNumber = columnNumber
    while (remainingColumnNumber > 0) {
        remainingColumnNumber--             // the bijective shift: 1..26 → 0..25
        builder.append('A' + remainingColumnNumber % 26)
        remainingColumnNumber /= 26
    }
    return builder.reverse().toString()
}
```

**Dry run** on `remainingColumnNumber = 28`:

| iteration | `remainingColumnNumber` (start) | after decrement | appended letter | next `remainingColumnNumber` |
|---|---|---|---|---|
| 1 | 28 | 27 | `B` (`'A' + 1`) | 1 |
| 2 | 1 | 0 | `A` (`'A' + 0`) | 0 |

Collected `BA`, reversed → **`AB`** ✓.

**Complexity.** O(log₂₆ n) time, O(log n) for the output, O(1) extra. **Why it
works:** the decrement makes `26` map to digit `25` (`Z`) with a carry of `1`, exactly
the bijective-base-26 rule; without it, `26` wrongly yields a `0` digit.

**Variants.** Column Number (LC 171) is the inverse — plain positional evaluate
`result = result * 26 + (letter - 'A' + 1)` without the bijective decrement because
the digits are already given.

---

### 🧩 Worked: 3. Count Primes ⭐

🔗 **[LeetCode 204 · Count Primes](https://leetcode.com/problems/count-primes/)** — *Medium*

> 🌍 **Real-world framing:** Precomputing a prime table at service start-up so cryptographic and hashing routines never run repeated trial division on the hot path.

- **Difficulty & archetype.** **Medium** — the reason to know the Sieve of Eratosthenes cold.
- **Restate.** Count the primes strictly less than `n`.
- **The trigger.** "how many primes below `n`", `n` up to millions → you need **all** primes cheaply, so sieve, don't test each number.
- **Brute force.** Trial-divide every `k < n` to `√k` → `Σ √k ≈ n√n`; times out for `n = 5·10⁶`.
- **Key insight.** Cross out multiples of each prime starting at `p·p`. Total work `n·Σ(1/p) ≈ n ln ln n` — near-linear.

```kotlin
fun countPrimes(limit: Int): Int {
    if (limit < 3) return 0
    val composite = BooleanArray(limit) // composite[index] == true ⇒ index is not prime
    var count = 0
    var candidate = 2
    while (candidate < limit) {
        if (!composite[candidate]) {
            count++
            var multiple = candidate.toLong() * candidate // start at candidate*candidate
            while (multiple < limit) { composite[multiple.toInt()] = true; multiple += candidate }
        }
        candidate++
    }
    return count
}
```

**Dry run** on `limit = 10` (count primes `< 10`):

| candidate | composite[candidate]? | action | marks | count |
|---|---------------|--------|-------|-------|
| 2 | false | prime | 4,6,8 | 1 |
| 3 | false | prime | 9 | 2 |
| 4 | true | skip | — | 2 |
| 5 | false | prime | (25 ≥ 10) | 3 |
| 6 | true | skip | — | 3 |
| 7 | false | prime | (49 ≥ 10) | 4 |
| 8,9 | true | skip | — | 4 |

Answer **4** (`2, 3, 5, 7`) ✓.

**Complexity.** O(n log log n) time, O(n) space. **Why it works:** every composite
`m` has a smallest prime factor `p ≤ √m`, so it gets crossed out when the outer loop
reaches that `p`; primes are never crossed out and are counted once.

**Variants.** Return the primes themselves: collect indices where `!composite[index]`
into an ArrayList. Smallest prime factor (SPF) sieve: record the first prime that
crosses out each integer so repeated factorisations run in O(log m). Segmented
sieve: when the interval `[L, R]` has huge upper bound `R ≤ 10¹²`, pre-sieve
primes up to `√R` and cross out candidates in a window of size `R − L + 1` to stay
within O(√R + (R − L)) memory.

---

### 🧩 Worked: 4. Pow(x, n) ⭐

🔗 **[LeetCode 50 · Pow(x, n)](https://leetcode.com/problems/powx-n/)** — *Medium*

> 🌍 **Real-world framing:** Fast exponentiation in cryptographic key exchange and compound-growth simulation — halving the exponent at each step.

- **Difficulty & archetype.** **Medium** — binary exponentiation, plus the `Int.MIN_VALUE` overflow trap.
- **Restate.** Compute `x` raised to the integer power `n` (which may be negative).
- **The trigger.** "compute `xⁿ`" with `|n|` up to ~2³¹ → linear multiplication is too slow (and would hit time limit exceeded, or TLE); square instead.
- **Brute force.** Multiply `x` by itself `|n|` times → O(n), up to 2 billion multiplications. Too slow.
- **Key insight.** `xⁿ = (x^(n/2))²`, optionally times `x` when `n` is odd — halve the exponent each step → **O(log n)**. Negative `n` → invert the base; widen to `Long` first so `−Int.MIN_VALUE` doesn't overflow.

```kotlin
fun myPow(baseValue: Double, exponentInput: Int): Double {
    var exponent = exponentInput.toLong()    // widen BEFORE negating
    var base = baseValue
    if (exponent < 0) { base = 1.0 / base; exponent = -exponent }
    var result = 1.0
    while (exponent > 0) {
        if ((exponent and 1L) == 1L) result *= base
        base *= base
        exponent = exponent shr 1
    }
    return result
}
```

**Dry run** on `x = 2.0, n = 10` (binary `1010`):

| exponent (binary) | bit set? | result | base after squaring |
|-------------------|----------|--------|---------------------|
| 1010 | no | 1 | 4 |
| 101 | yes | 4 | 16 |
| 10 | no | 4 | 256 |
| 1 | yes | 1024 | — |

Answer **1024.0** = 2¹⁰ ✓.

**Complexity.** O(log n) time, O(1) space. **Why it works:** the loop reads `n`'s
bits low-to-high; `base` holds `x^(2^k)` at bit `k`, folded into `result` exactly
when that bit is set — so `result = Π x^(2^k) = x^(Σ 2^k) = xⁿ`.

**Variants.** Modular exponentiation `xⁿ mod m` (same loop, reduce each multiply
modulo `m` after widening) — used in Super Pow (LC 372) and for computing modular
inverses. Matrix exponentiation: apply binary exponentiation to a 2×2 transition
matrix to compute the n-th Fibonacci number or other linear recurrences in
O(log n) time.

---

### 🧩 Worked: 5. Random Pick with Weight ⭐

🔗 **[LeetCode 528 · Random Pick with Weight](https://leetcode.com/problems/random-pick-with-weight/)** — *Medium*

> 🌍 **Real-world framing:** Routing traffic across backend servers or A/B-test buckets proportional to configured capacity weights.

- **Difficulty & archetype.** **Medium** — the marriage of prefix sums and binary search; a very common "design a sampler" question.
- **Restate.** Given weights `weights`, return an `index` with probability `weights[index] / Σweights`.
- **The trigger.** "pick index proportional to weight", "called many times" → precompute **prefix sums** once, then **binary-search** a random target per call.
- **Brute force.** Expand each index `weights[index]` times into a big array and pick a random slot → O(Σweights) memory; explodes for large weights.
- **Key insight.** Prefix sums carve `[1, total]` into consecutive bands; band `index` has width exactly `weights[index]`. Draw a uniform `target ∈ [1, total]`; the winner is the **first prefix ≥ target** (lower-bound binary search).

```kotlin
class Solution(weights: IntArray) {
    private val prefix = IntArray(weights.size)
    private val total: Int
    private val random = java.util.Random()
    init {
        var sum = 0
        for (index in weights.indices) { sum += weights[index]; prefix[index] = sum }
        total = sum
    }
    fun pickIndex(): Int {
        val target = random.nextInt(total) + 1
        var low = 0; var high = prefix.size - 1
        while (low < high) {
            val middle = (low + high) ushr 1 // overflow-safe midpoint
            if (prefix[middle] < target) low = middle + 1 else high = middle
        }
        return low
    }
}
```

**Dry run** on `weights = [1, 3, 2]` → `prefix = [1, 4, 6]`, `total = 6`:

| target | band it lands in | first prefix ≥ target | index |
|--------|------------------|-----------------------|-------|
| 1 | (0,1] | prefix[0]=1 | 0 |
| 2,3,4 | (1,4] | prefix[1]=4 | 1 |
| 5,6 | (4,6] | prefix[2]=6 | 2 |

Index 1 covers 3 of 6 targets → probability `3/6 = weights[1]/total` ✓.

**Complexity.** O(n) build, **O(log n)** per pick, O(n) space. **Why it works:** each
`index` owns a contiguous target range of width `weights[index]`; a uniform target hits it with
probability `weights[index]/total`; lower-bound search returns that owner. See
[binary search](07-binary-search.md).

**Variants.** Shuffle an Array (LC 384): Fisher–Yates swaps in `[0, i]` produce all
`n!` permutations with equal probability `1/n!`. Reservoir sampling (LC 382):
pick `k` items uniformly from an unbounded stream by replacing the reservoir
element at step `i` with probability `k/i`. Rand10 from Rand7 (LC 470): rejection
sampling where values in `0..39` from two 7-sided die rolls are mapped modulo 10.

---

### 🧩 Worked: 6. Max Points on a Line

🔗 **[LeetCode 149 · Max Points on a Line](https://leetcode.com/problems/max-points-on-a-line/)** — *Hard*

> 🌍 **Real-world framing:** Detecting collinear sensor hits or road-segment alignments on an integer pixel grid without floating-point rounding drift.

- **Difficulty & archetype.** **Hard** — the classic "don't use floating-point slopes" lesson.
- **Restate.** Given points on a plane, return the maximum number that lie on a single straight line.
- **The trigger.** "most points on one line" → for each anchor, group the others by **direction**; the biggest group (plus the anchor) wins.
- **Brute force.** Test every triple for collinearity via cross products → O(n³). Correct but slow.
- **Key insight.** Fix an anchor `anchorIndex`; two other points share a line through that anchor iff they share the same **reduced direction** `(deltaX, deltaY) / gcd` with a canonical sign. Count directions in a hashmap → O(n²). Crucially, use **integer** reduced directions, **not** `Double` slopes.

```kotlin
private const val GEOMETRY_COORD_LIMIT = 1_000_000_000L

fun maxPoints(points: Array<IntArray>): Int {
    require(points.all { coordinates ->
        coordinates.size >= 2 &&
        coordinates[0].toLong() in -GEOMETRY_COORD_LIMIT..GEOMETRY_COORD_LIMIT &&
        coordinates[1].toLong() in -GEOMETRY_COORD_LIMIT..GEOMETRY_COORD_LIMIT
    })
    val pointCount = points.size
    if (pointCount <= 2) return pointCount
    var best = 1
    for (anchorIndex in 0 until pointCount) {
        val directionCounts = HashMap<Pair<Int, Int>, Int>()
        var duplicates = 0
        var bestDirection = 0
        for (compareIndex in anchorIndex + 1 until pointCount) {
            var deltaX = points[compareIndex][0] - points[anchorIndex][0]
            var deltaY = points[compareIndex][1] - points[anchorIndex][1]
            if (deltaX == 0 && deltaY == 0) {
                duplicates++
                continue
            }
            val greatestCommonDivisor = gcdInt(Math.abs(deltaX), Math.abs(deltaY))
            deltaX /= greatestCommonDivisor; deltaY /= greatestCommonDivisor
            if (deltaX < 0 || (deltaX == 0 && deltaY < 0)) { deltaX = -deltaX; deltaY = -deltaY }
            val count = directionCounts.getOrDefault(deltaX to deltaY, 0) + 1
            directionCounts[deltaX to deltaY] = count
            bestDirection = maxOf(bestDirection, count)
        }
        best = maxOf(best, 1 + duplicates + bestDirection)
    }
    return best
}
private fun gcdInt(first: Int, second: Int): Int {
    var left = first; var right = second
    while (right != 0) { val remainder = left % right; left = right; right = remainder }
    return left
}
```

**Dry run** on `[[1,1],[2,2],[3,3],[1,4]]`, `anchorIndex = 0`:

| `compareIndex` | point `points[compareIndex]` | raw `(deltaX, deltaY)` | reduced direction | line total |
|---|---|---|---|---|
| 1 | (2, 2) | (1, 1) | (1, 1) | 2 |
| 2 | (3, 3) | (2, 2) | (1, 1) | 3 |
| 3 | (1, 4) | (0, 3) | (0, 1) | 2 |

Best from anchor 0 is **3** (`(1,1),(2,2),(3,3)`) ✓.

**Complexity.** O(n²) time, O(n) space. **Why it works:** reducing by `gcd` with a
canonical sign makes every collinear direction hash to one exact key — no precision
loss and no vertical-line division. **Why avoid doubles:** a slope map must
canonicalise vertical lines, signed zero, and exact equality, and floating point
throws away the integer proof available here. Under small integer bounds many
simple slope cases happen to round consistently, but the reduced pair is exact,
portable, and no harder to justify.

**Variants.** Erect the Fence (LC 587): Andrew's monotone chain convex hull, but
use `< 0` instead of `<= 0` in the cross-product check so collinear points along
the outer perimeter are preserved rather than popped. Check if three points are
collinear: evaluate `cross(p1, p2, p3) == 0L` to test collinearity without
divisions or floating-point rounding.

---

### The rest — drill these

#### [9 · Palindrome Number](https://leetcode.com/problems/palindrome-number/) ⭐ — Easy

- **What it asks.** Given an integer `x`, return `true` if `x` reads the same
  forwards and backwards, and `false` otherwise, without converting to a string.
- **Signal.** "Check if integer is palindrome without string conversion" — asks for
  digit extraction.
- **Approach.** Negative numbers cannot be palindromes because the leading minus
  has no trailing counterpart (`-121` reversed is `121-`). Numbers ending in `0`
  (except `0` itself) cannot be palindromes because integers do not have leading
  zeros. Instead of reversing the whole number (which risks `Int` overflow), reverse
  only the back half: repeatedly peel the lowest digit with `x % 10` and accumulate
  it into `reversedHalf = reversedHalf * 10 + remaining % 10` while `remaining /= 10`. Stop when `remaining <= reversedHalf`. For
  even-length numbers `remaining == reversedHalf`; for odd-length numbers `remaining == reversedHalf / 10` (dropping
  the middle digit).
- **Complexity.** `O(log₁₀ n)` time, `O(1)` space.
- **Watch out.** Check `x < 0 || (x % 10 == 0 && x != 0)` up front, otherwise `10`
  falsely matches `x = 1`.

#### [13 · Roman to Integer](https://leetcode.com/problems/roman-to-integer/) ⭐ — Easy

- **What it asks.** Given a Roman numeral string `s`, convert and return its integer
  value.
- **Signal.** "Convert Roman numeral" with standard symbols `I, V, X, L, C, D, M`.
- **Approach.** Roman numerals are written from largest to smallest from left to
  right. When a smaller symbol precedes a larger one (such as `IV = 4` or `IX = 9`),
  it denotes subtraction; otherwise, values are additive. Scan the string from left
  to right. For each symbol at `index`, compare `currentValue` with the next
  symbol's value. If `currentValue` is smaller, subtract it from the running total;
  otherwise, add `currentValue`.
- **Complexity.** `O(n)` time where `n` is string length (at most 15 for valid Roman
  numerals < 4000, so effectively `O(1)`), `O(1)` space.

#### [69 · Sqrt(x)](https://leetcode.com/problems/sqrtx/) ⭐ — Easy

- **What it asks.** Given a non-negative integer `x`, compute and return `⌊√x⌋`
  (the integer square root truncated to the floor).
- **Signal.** "Integer square root without built-in sqrt" — monotonic search space.
- **Approach.** Find the largest integer `r` with `r² ≤ x`. Using the Newton–Raphson
  method on `f(r) = r² − x`, the tangent update `r ← r − f(r)/f'(r) = (r + x / r) / 2`
  converges monotonically downward to `⌊√x⌋` when started at `r = x`. The loop
  `while (r * r > x) r = (r + x / r) / 2` terminates the moment `r² ≤ x`.
- **Complexity.** `O(log x)` time (quadratic convergence doubles correct digits each
  step), `O(1)` space.
- **Watch out.** Cast `r` to `Long` so `r * r` cannot overflow `Int.MAX_VALUE`.

#### [202 · Happy Number](https://leetcode.com/problems/happy-number/) ⭐ — Easy

- **What it asks.** Determine whether a number `n` reaches `1` when repeatedly
  replaced by the sum of the squares of its decimal digits.
- **Signal.** "Repeatedly sum squares of digits until 1 or cycle" — sequence with
  deterministic state transitions.
- **Approach.** For any number with 4 or more digits, the sum of squared digits is
  strictly smaller than the number itself (`9² × k < 10^(k-1)` for `k ≥ 4`). The
  sequence therefore cannot grow indefinitely; it must either reach `1` or enter a
  repeating cycle. Treat next-digit-sum as a pointer transition in a directed graph.
  Use Floyd's cycle-finding algorithm (tortoise and hare pointers): advance `slow`
  one step and `fast` two steps. If `fast` hits `1`, return `true`; if `slow == fast`
  before reaching `1`, a cycle is detected and the number is not happy.
- **Complexity.** `O(log n)` time per step, `O(1)` space.

#### [1071 · Greatest Common Divisor of Strings](https://leetcode.com/problems/greatest-common-divisor-of-strings/) — Easy

- **What it asks.** Given two strings `str1` and `str2`, return the largest string
  `x` that divides both (such that concatenating copies of `x` builds both strings).
- **Signal.** "Largest string dividing both" — string divisibility analog of GCD.
- **Approach.** If a common divisor string exists, both strings are periodic
  multiples of that same block. Consequently, concatenating them in either order
  must produce the same text: `str1 + str2 == str2 + str1`. If this equality fails,
  no common divisor string exists and we return `""`. If it holds, the length of
  the greatest common divisor string must equal the greatest common divisor of the
  lengths, `gcd(str1.length, str2.length)`, computed via Euclid's algorithm. Return
  the prefix of that length.
- **Complexity.** `O(m + n)` time for concatenation and equality check, `O(m + n)`
  space.

#### [172 · Factorial Trailing Zeroes](https://leetcode.com/problems/factorial-trailing-zeroes/) — Medium

- **What it asks.** Given an integer `n`, return the number of trailing zeroes in
  `n!`.
- **Signal.** "Trailing zeroes of n!" — prime factor counting of base 10.
- **Approach.** Each trailing zero is produced by a factor of `10 = 2 × 5`. Factors
  of 2 are always more plentiful than factors of 5 in consecutive products, so the
  count of trailing zeroes is determined entirely by the exponent of 5 in the prime
  factorisation of `n!`. By Legendre's formula, the number of factors of 5 in `n!`
  is `⌊n/5⌋ + ⌊n/25⌋ + ⌊n/125⌋ + …`. Each multiple of 5 supplies one factor, each
  multiple of 25 supplies a second factor, and so forth. Loop `while (n > 0)` adding
  `n / 5` to the count and setting `n /= 5`.
- **Complexity.** `O(log₅ n)` time, `O(1)` space.

#### [264 · Ugly Number II](https://leetcode.com/problems/ugly-number-ii/) ⭐ — Medium

- **What it asks.** Given an integer `n`, return the `n`-th ugly number, where ugly
  numbers have only `2, 3, 5` as prime factors.
- **Signal.** "n-th number with only 2, 3, 5 factors" — multi-pointer merge of
  generated streams.
- **Approach.** Every ugly number is `2`, `3`, or `5` times a previously generated
  ugly number. Maintain an array `ugly` of size `n` with `ugly[0] = 1`, and three
  pointers `i2, i3, i5` initialised to `0`. At each step, the next ugly number is the
  minimum of three candidates: `minOf(ugly[i2] * 2, ugly[i3] * 3, ugly[i5] * 5)`.
  Advance every pointer whose product equals that minimum. Advancing all matching
  pointers simultaneously deduplicates numbers with multiple prime factors (like
  `6 = 2 × 3 = 3 × 2`).
- **Complexity.** `O(n)` time, `O(n)` space to store the sequence.

#### [279 · Perfect Squares](https://leetcode.com/problems/perfect-squares/) — Medium

- **What it asks.** Given an integer `n`, return the fewest perfect square numbers
  that sum to `n`.
- **Signal.** "Fewest squares summing to n" — Lagrange's four-square theorem.
- **Approach.** By Lagrange's four-square theorem, every positive integer is the sum
  of at most four squares, so the answer is strictly in `{1, 2, 3, 4}`. Legendre's
  three-square theorem proves that a number requires 4 squares if and only if it is
  of the form `4ᵃ(8b + 7)`. Divide out all factors of 4 from `n`; if the remainder
  modulo 8 is 7, the answer is immediately `4`. If `n` is a square, return `1`. If
  `n = a² + b²`, return `2`. Otherwise, the answer is `3`.
- **Complexity.** `O(√n)` time to check square and two-square conditions, `O(1)`
  space.

#### [96 · Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) — Medium

- **What it asks.** Given an integer `n`, return the number of structurally unique
  Binary Search Trees (BSTs) storing keys `1..n`.
- **Signal.** "Count unique BST shapes on n keys" — Catalan recurrence.
- **Approach.** Any key `i ∈ [1, n]` can be chosen as root. Keys `1..i-1` must form
  the left subtree (size `i - 1`), and keys `i+1..n` must form the right subtree
  (size `n - i`). Left and right subtree choices are independent, so their counts
  multiply: `G(n) = Σ_{i=1}^{n} G(i - 1) × G(n - i)`. This recurrence defines the
  Catalan numbers `Cₙ = C(2n, n) / (n + 1)`. Compute in `O(n)` time using the closed
  step `Cₙ = C_{n-1} × 2(2n - 1) / (n + 1)`.
- **Complexity.** `O(n)` time, `O(1)` space.

#### [166 · Fraction to Recurring Decimal](https://leetcode.com/problems/fraction-to-recurring-decimal/) — Medium

- **What it asks.** Given numerator and denominator as integers, return the fraction
  as a string, enclosing repeating decimal parts in parentheses.
- **Signal.** "Fraction to decimal with repeating cycle in parentheses" — long division
  with remainder hashing.
- **Approach.** Simulate long division. Handle sign up front and widen to `Long` to
  guard `-Int.MIN_VALUE`. Append the integer quotient `numerator / denominator`. Take
  `rem = numerator % denominator`; if `0`, return immediately. Otherwise append a
  decimal point. In a loop, multiply `rem` by 10, append `rem / denominator`, and set
  `rem %= denominator`. A repeating sequence occurs as soon as a remainder repeats.
  Store each remainder mapped to its character position in a `HashMap`. When a
  remainder is seen again, insert `'('` at the recorded position and append `')'`.
- **Complexity.** `O(denominator)` time and space (at most `denominator` distinct
  remainders exist before repetition).
- **Watch out.** Widen operands to `Long` before taking `Math.abs`.

#### [43 · Multiply Strings](https://leetcode.com/problems/multiply-strings/) — Medium

- **What it asks.** Given two non-negative integers as strings `num1` and `num2`,
  return their product as a string without using built-in BigInteger.
- **Signal.** "Multiply big numbers as strings" — digit-by-digit simulation.
- **Approach.** An `m`-digit number times an `n`-digit number has at most `m + n`
  digits. Allocate an array `pos` of size `m + n`. In grade-school multiplication,
  multiplying digit `num1[i]` by `num2[j]` contributes to indices `i + j` and
  `i + j + 1`. Multiply each digit pair:
  `product = (num1[i] - '0') * (num2[j] - '0') + pos[i + j + 1]`. Update
  `pos[i + j + 1] = product % 10` and add carry `pos[i + j] += product / 10`. After
  processing all pairs, skip leading zeros and build the result string.
- **Complexity.** `O(m · n)` time, `O(m + n)` space.

#### [470 · Implement Rand10() Using Rand7()](https://leetcode.com/problems/implement-rand10-using-rand7/) — Medium

- **What it asks.** Given a uniform generator `rand7()` (returns `1..7`), implement
  a uniform generator `rand10()` (returns `1..10`).
- **Signal.** "Generate uniform 1..10 from uniform 1..7" — rejection sampling on
  product space.
- **Approach.** A single `rand7()` has only 7 outcomes, too few for 10 equiprobable
  outputs. Two calls produce `7 × 7 = 49` equiprobable outcomes via
  `ticket = (rand7() - 1) * 7 + (rand7() - 1)` in `[0, 48]`. To map to 10 outcomes
  without modulo bias, the sample size must be a multiple of 10. Reject values in
  `[40, 48]` (9 values) and accept values in `[0, 39]` (40 values). Map the accepted
  value via `ticket % 10 + 1`. Each outcome in `1..10` receives exactly 4 tickets,
  guaranteeing exact uniformity.
- **Complexity.** Expected `O(1)` time (success probability `40/49 ≈ 0.816`; expected
  calls `= 2 × 49/40 = 2.45`), `O(1)` space.

#### [973 · K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) ⭐ — Medium

- **What it asks.** Given an array of points in the plane and an integer `k`, return
  the `k` points closest to the origin `(0, 0)`.
- **Signal.** "k closest points to origin" — top-k selection by distance.
- **Approach.** Euclidean distance to origin is `√(x² + y²)`. Because `√z` is
  strictly increasing for `z ≥ 0`, ordering by distance is identical to ordering
  by squared distance `x² + y²`. Comparing squared distances in `Long` avoids slow,
  inexact floating-point square roots. Maintain a max-heap of capacity `k` storing
  points ordered by squared distance. For each point, push to the heap; if size
  exceeds `k`, pop the farthest point. The heap retains the `k` closest points.
  Alternatively, quickselect partitions in `O(n)` average time.
- **Complexity.** Max-heap: `O(n log k)` time, `O(k)` space. Quickselect: `O(n)`
  average time, `O(1)` auxiliary space.

#### [365 · Water and Jug Problem](https://leetcode.com/problems/water-and-jug-problem/) — Medium

- **What it asks.** Given jugs of capacity `x` and `y` litres, determine whether it
  is possible to measure exactly `target` litres.
- **Signal.** "Measure target volume using two jugs" — linear Diophantine equation
  and Bézout's identity.
- **Approach.** After every operation, the amount of water in each jug (and their
  total) is an integer linear combination `a·x + b·y`, and therefore a multiple of
  `gcd(x, y)`. By Bézout's identity, the integer combinations
  of `x` and `y` are precisely the multiples of `gcd(x, y)`. Therefore, `target` can
  be measured if and only if `target ≤ x + y` (cannot exceed total capacity) and
  `target % gcd(x, y) == 0`.
- **Complexity.** `O(log min(x, y))` time using Euclid's algorithm for GCD, `O(1)`
  space.
- **Watch out.** Handle `target == 0` immediately (always true), and reject
  `target > x + y`.

**⭐ Must-do core:** [9 · Palindrome Number](https://leetcode.com/problems/palindrome-number/), [13 · Roman to Integer](https://leetcode.com/problems/roman-to-integer/), [69 · Sqrt(x)](https://leetcode.com/problems/sqrtx/), [202 · Happy Number](https://leetcode.com/problems/happy-number/), [264 · Ugly Number II](https://leetcode.com/problems/ugly-number-ii/), [973 · K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/).

> 💡 **Pattern radar.** See **"32-bit / overflow / reverse digits"** → guard against
> `MAX/10` before multiplying. See **"modulo 1e9+7"** → reduce after every multiply,
> Fermat inverse for division. See **"count ways / arrangements"** → combinatorics
> (Pascal, Catalan, stars-and-bars). See **"expected / on average"** → linearity of
> expectation. See **"collinear / turn / hull / points on a line"** → integer cross
> products, never slopes. See **"largest/smallest common …"** → GCD/LCM.

---

## 📚 References & further reading

**Deep dives**
- [Euclidean algorithm (CP-Algorithms)](https://cp-algorithms.com/algebra/euclid-algorithm.html) — GCD and the extended version used for inverses.
- [Sieve of Eratosthenes (CP-Algorithms)](https://cp-algorithms.com/algebra/sieve-of-eratosthenes.html) — prime generation with the linear-sieve upgrade.
- [Modular inverse (CP-Algorithms)](https://cp-algorithms.com/algebra/module-inverse.html) — Fermat and extended-Euclid inverses for `MOD` arithmetic.
- [Binary exponentiation (CP-Algorithms)](https://cp-algorithms.com/algebra/binary-exp.html) — `O(log n)` power, the workhorse of modular math.

**Proofs & theory**
- [Modular arithmetic (Wikipedia)](https://en.wikipedia.org/wiki/Modular_arithmetic) — congruences and why `%` must be kept non-negative.
- [Fermat's little theorem (Wikipedia)](https://en.wikipedia.org/wiki/Fermat%27s_little_theorem) — the identity behind modular inverses.
- [Chinese remainder theorem (Wikipedia)](https://en.wikipedia.org/wiki/Chinese_remainder_theorem) — recombining residues from coprime moduli.

**Practice**
- [CSES · Mathematics](https://cses.fi/problemset/) — the standard number-theory problem set.

---

## 📇 Problem Index

Every problem referenced in this chapter, sorted by problem number, with its canonical statement and [AlgoMonster](https://algo.monster/) walkthrough side by side.

| # | Problem | AlgoMonster | Difficulty | Role in This Chapter |
|---:|---|---|---|---|
| 7 | [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | [AlgoMonster #7](https://algo.monster/liteproblems/7) | Medium | ⭐ 🧩 Worked — pre-multiply `Int.MAX_VALUE / 10` and last-digit overflow guard |
| 8 | [String to Integer (atoi)](https://leetcode.com/problems/string-to-integer-atoi/) | [AlgoMonster #8](https://algo.monster/liteproblems/8) | Medium | Overflow section & Variant of 7 — signed string parsing clamping at 32-bit bounds |
| 9 | [Palindrome Number](https://leetcode.com/problems/palindrome-number/) | [AlgoMonster #9](https://algo.monster/liteproblems/9) | Easy | ⭐ Drill & digit section — reverse only the lower half of digits to avoid overflow |
| 12 | [Integer to Roman](https://leetcode.com/problems/integer-to-roman/) | [AlgoMonster #12](https://algo.monster/liteproblems/12) | Medium | Digit section — greedy subtraction over the 13 value/subtractive-pair Roman tokens |
| 13 | [Roman to Integer](https://leetcode.com/problems/roman-to-integer/) | [AlgoMonster #13](https://algo.monster/liteproblems/13) | Easy | ⭐ Drill & digit section — left-to-right scan subtracting symbols smaller than their right neighbour |
| 43 | [Multiply Strings](https://leetcode.com/problems/multiply-strings/) | [AlgoMonster #43](https://algo.monster/liteproblems/43) | Medium | Drill — grade-school digit-array multiplication placing `d1 * d2` at `i + j` and `i + j + 1` |
| 50 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | [AlgoMonster #50](https://algo.monster/liteproblems/50) | Medium | ⭐ 🧩 Worked — `O(log n)` binary exponentiation widening `n` to `Long` for `Int.MIN_VALUE` |
| 69 | [Sqrt(x)](https://leetcode.com/problems/sqrtx/) | [AlgoMonster #69](https://algo.monster/liteproblems/69) | Easy | ⭐ Drill & fast-numeric section — integer square root via binary search or Newton iteration |
| 96 | [Unique Binary Search Trees](https://leetcode.com/problems/unique-binary-search-trees/) | [AlgoMonster #96](https://algo.monster/liteproblems/96) | Medium | Drill & combinatorics section — Catalan number recurrence / closed form counting BST shapes |
| 149 | [Max Points on a Line](https://leetcode.com/problems/max-points-on-a-line/) | [AlgoMonster #149](https://algo.monster/liteproblems/149) | Hard | 🧩 Worked — exact collinearity via GCD-reduced `(dy, dx)` canonical slope pairs |
| 166 | [Fraction to Recurring Decimal](https://leetcode.com/problems/fraction-to-recurring-decimal/) | [AlgoMonster #166](https://algo.monster/liteproblems/166) | Medium | Drill — long division tracking `remainder → position` map to parenthesise repeating cycles |
| 168 | [Excel Sheet Column Title](https://leetcode.com/problems/excel-sheet-column-title/) | [AlgoMonster #168](https://algo.monster/liteproblems/168) | Easy | 🧩 Worked — bijective base-26 (`1..26` with no zero) using `(n - 1) % 26` shift |
| 171 | [Excel Sheet Column Number](https://leetcode.com/problems/excel-sheet-column-number/) | [AlgoMonster #171](https://algo.monster/liteproblems/171) | Easy | Digit section & Variant of 168 — positional base-26 evaluation `acc * 26 + (ch - 'A' + 1)` |
| 172 | [Factorial Trailing Zeroes](https://leetcode.com/problems/factorial-trailing-zeroes/) | [AlgoMonster #172](https://algo.monster/liteproblems/172) | Medium | Drill — Legendre's formula counting factors of `5` (`n/5 + n/25 + …`) in `n!` |
| 202 | [Happy Number](https://leetcode.com/problems/happy-number/) | [AlgoMonster #202](https://algo.monster/liteproblems/202) | Easy | ⭐ Drill — digit-square cycle detection via Floyd's tortoise-and-hare or seen set |
| 204 | [Count Primes](https://leetcode.com/problems/count-primes/) | [AlgoMonster #204](https://algo.monster/liteproblems/204) | Medium | ⭐ 🧩 Worked — Sieve of Eratosthenes starting composite crossings at `p * p` |
| 258 | [Add Digits](https://leetcode.com/problems/add-digits/) | [AlgoMonster #258](https://algo.monster/liteproblems/258) | Easy | Digit section — `O(1)` digital root `1 + (n - 1) % 9` from mod-9 congruence |
| 264 | [Ugly Number II](https://leetcode.com/problems/ugly-number-ii/) | [AlgoMonster #264](https://algo.monster/liteproblems/264) | Medium | ⭐ Drill — three-pointer (`×2, ×3, ×5`) merge generating `2ᵃ3ᵇ5ᶜ` in sorted order |
| 279 | [Perfect Squares](https://leetcode.com/problems/perfect-squares/) | [AlgoMonster #279](https://algo.monster/liteproblems/279) | Medium | Drill — Lagrange's four-square / Legendre's three-square `O(√n)` classification |
| 365 | [Water and Jug Problem](https://leetcode.com/problems/water-and-jug-problem/) | [AlgoMonster #365](https://algo.monster/liteproblems/365) | Medium | Drill & Bézout section — `target <= x + y` and `target % gcd(x, y) == 0` reachability |
| 372 | [Super Pow](https://leetcode.com/problems/super-pow/) | [AlgoMonster #372](https://algo.monster/liteproblems/372) | Medium | Variant of 50 — modular binary exponentiation over an array-encoded exponent |
| 382 | [Linked List Random Node](https://leetcode.com/problems/linked-list-random-node/) | [AlgoMonster #382](https://algo.monster/liteproblems/382) | Medium | Variant of 528 — reservoir sampling keeping item `i` with probability `1 / i` |
| 384 | [Shuffle an Array](https://leetcode.com/problems/shuffle-an-array/) | [AlgoMonster #384](https://algo.monster/liteproblems/384) | Medium | Probability section & Variant of 528 — unbiased Fisher–Yates swap in `[0..i]` |
| 470 | [Implement Rand10() Using Rand7()](https://leetcode.com/problems/implement-rand10-using-rand7/) | [AlgoMonster #470](https://algo.monster/liteproblems/470) | Medium | Drill & probability section — rejection sampling `49` two-roll outcomes down to `[0..39]` |
| 528 | [Random Pick with Weight](https://leetcode.com/problems/random-pick-with-weight/) | [AlgoMonster #528](https://algo.monster/liteproblems/528) | Medium | ⭐ 🧩 Worked — cumulative-weight prefix sums queried with binary search |
| 587 | [Erect the Fence](https://leetcode.com/problems/erect-the-fence/) | [AlgoMonster #587](https://algo.monster/liteproblems/587) | Hard | Geometry section & Variant of 149 — Andrew's monotone-chain convex hull keeping collinear boundary points |
| 973 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | [AlgoMonster #973](https://algo.monster/liteproblems/973) | Medium | ⭐ Drill & geometry section — compare squared Euclidean distances `x² + y²` without `sqrt` |
| 1071 | [Greatest Common Divisor of Strings](https://leetcode.com/problems/greatest-common-divisor-of-strings/) | [AlgoMonster #1071](https://algo.monster/liteproblems/1071) | Easy | Drill — string periodicity check `s + t == t + s` plus `gcd(s.length, t.length)` prefix |

---

### Navigation

| ← Prev | Home | Next → |
|--------|------|--------|
| [18 · Bit Manipulation](18-bit-manipulation.md) | [README](README.md) | [20 · Advanced Data Structures](20-advanced-data-structures.md) |
