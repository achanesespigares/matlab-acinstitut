---
title: Precision and numeric types
subtitle: What a number really stores, and how much fits in each class
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In chapter 1, `0.1 + 0.2 == 0.3` gave `0`. MATLAB displayed `0.3000`, but what was stored was 0.30000000000000004. And `int8(200)` gave 127: the integer stayed at its maximum.

Since then, more clues have been turning up. In chapter 11, `inv(A) * b` gave `2.0000` when what was stored was 2.0000000000000004. In chapter 14, `f(r)` was 4.4409e-16 at an “exact” root. And in chapter 17, the sum in a loop and `sum` disagreed in the eighth decimal place.

## The question

What exactly does MATLAB store when you type `0.1`? Why are some decimals exact and others not? How far does the precision of a `double` go? And if a `double` has so much of it, what are `single`, `int32` or `uint8` for?

## The idea

A `double` takes up 8 bytes, 64 bits: 1 for the sign, 11 for the exponent and 52 for the digits. It stores numbers in **binary**, as m · 2ᵉ, with 53 binary digits in m. This is the IEEE 754 standard, the same one used by almost every language.

That has two consequences. The first: only numbers that have few digits in binary, like 0.5 or 0.75, are stored exactly. In binary, 0.1 repeats forever, like 1/3 in decimal, and it is stored **rounded**. The second: between two consecutive `double`s there is a gap, and the gap grows with the number. Near 1 it is 2.2·10⁻¹⁶: about 16 decimal digits of precision, always **relative** to the size of the number.

:::{important} A double stores 16 digits, not all the ones you type
Almost all decimals are stored rounded to 53 binary digits, and each calculation may round again. That is why two calculations that give the same thing on paper can differ in the last digit. You don't compare decimals with `==`: you compare them with a tolerance. And the other numeric classes (`single`, the integers) trade precision for memory: you have to know when it's worth it.
:::

## Building it

### 1 · What a 0.1 stores

:::{tip} Predict
`0.1 + 0.2 == 0.3` gives `0`. What about `0.5 + 0.25 == 0.75`?
:::

```matlab
x = 0.1;
t = sprintf('%.20f', x)
h = num2hex(x)
y = 0.5 + 0.25;
y == 0.75
z = 0.1 + 0.2;
z == 0.3
d = z - 0.3
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-1.json","config":{"etiqueta":"double · binary","idea":"sprintf with 20 decimal places shows the 0.1 that is actually stored, and num2hex shows its 64 bits in hexadecimal. 0.5 and 0.25 are powers of 2, and the calculation is exact. 0.1 and 0.2 aren't, and the sum goes past 0.3 by a tiny bit.","titulo":"The 0.1 that is stored"}}
```

`sprintf('%.20f', x)` asks for 20 decimal places, and shows what is actually stored: `0.10000000000000000555`. It isn't 0.1, but the `double` closest to 0.1. Not even `format long` shows it: it displays `0.100000000000000`, with 15 digits, and the first digit that differs is the eighteenth. `num2hex` gives its 64 bits in hexadecimal, `3fb999999999999a`: the repeated nines are the repeating binary digits of 0.1, cut off and rounded at the last digit, the `a`.

0.5 and 0.25 are powers of 2: in binary they have a single digit, and they are stored exactly. So is their sum, 0.75. That is why `y == 0.75` gives `1`.

With 0.1 and 0.2 that doesn't happen: both arrive already rounded, and the sum rounds again. The result goes past 0.3 by `d` = `5.5511e-17`, a difference the size of the last bit. MATLAB displays `z` as `0.3000`, and the viewer shows what is stored, with all its digits.

### 2 · The gaps between doubles

:::{tip} Predict
A `double` stores about 16 digits. What will `1e16 + 1 == 1e16` give?
:::

```matlab
e1 = eps(1)
e2 = eps(1000)
e3 = eps(1e16)
a = 1e16;
a + 1 == a
m = flintmax
m + 1 == m
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-2.json","config":{"etiqueta":"eps · flintmax","idea":"eps(x) is the gap between x and the next double, and it grows with x: near 1e16 it is already 2. Adding 1 lands in the middle of the gap, and the result is rounded to the same number. flintmax is the integer beyond which not all of them fit anymore.","titulo":"The gap grows with the number"}}
```

`eps(x)` is the distance between `x` and the next `double`. Near 1 it is `2.2204e-16`; near 1000 it is `1.1369e-13`, 512 times as big: the gap doubles each time the number passes a power of 2. The precision isn't a fixed number of decimal places. It is **relative**: about 16 significant digits, whatever the size of the number.

Near 10¹⁶, the gap is already `2`. Adding 1 lands right in the middle of the gap, and the result is rounded back to `a`: `a + 1 == a` gives `1`. There is no error or warning; the addition is simply lost.

`flintmax` is 2⁵³, 9,007,199,254,740,992 (MATLAB displays it as `9.0072e+15`). Up to there, all integers fit exactly in a `double`; beyond it, they no longer do. `m + 1 == m` gives `1`: 2⁵³ + 1 doesn't exist as a `double`. That is why, to count with very large numbers, you need actual integers, like `int64`.

### 3 · Comparing without ==

:::{tip} Predict
Does adding 0.1 ten times give exactly 1?
:::

```matlab
s = 0;
for k = 1:10
    s = s + 0.1;
end
s == 1
delta = abs(s - 1)
abs(s - 1) < 1e-12
isapprox(s, 1)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-3.json","config":{"columnas":["k","s"],"etiqueta":"tolerance · isapprox","fila_en":2,"idea":"Each pass adds a rounded 0.1 and rounds again. At the end, s is a little below 1, and == notices. A tolerance, or isapprox, says whether two numbers are close.","titulo":"Ten times 0.1"}}
```

Each pass adds a 0.1 that isn't 0.1, and rounds the result. The errors accumulate, and `s` ends up at 0.9999999999999999: `s == 1` gives `0`. The difference, `delta`, is `1.1102e-16`: just one of the gaps from the previous section.

The solution is to ask something else: not whether they are equal, but whether they are **close**. `abs(s - 1) < 1e-12` gives `1`. That is an **absolute** tolerance: it works for numbers around 1, but not for numbers around 10¹⁰, where the gap is already bigger than 1e-12. To work for any size, the tolerance has to be **relative**: `abs(a - b) <= 1e-12 * max(abs(a), abs(b))`.

`isapprox`, available since R2024b, checks both at once. By default it uses a relative and an absolute tolerance, both of 1e-15 (5e-7 if either of the two numbers is `single`), according to the MathWorks documentation. Here it gives `1`. With `isapprox(a, b, "loose")` or `isapprox(a, b, RelativeTolerance=1e-10)` you allow more margin.

### 4 · Integers: little memory, careful calculations

:::{tip} Predict
Two pixels in an image are 200 and 100, as `uint8`. What is their average if you calculate it by hand, `(p(1) + p(2)) / 2`?
:::

```matlab
p = uint8([200 100]);
s1 = p(1) + p(2)
m1 = (p(1) + p(2)) / 2
m2 = mean(p)
m3 = p(1) / 2 + p(2) / 2
r = uint8(5) - uint8(10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-4.json","config":{"etiqueta":"uint8 · saturation","idea":"A uint8 goes from 0 to 255. The sum of the two pixels stays at 255 before dividing, and the average is wrong. mean converts to double internally. Dividing before adding also works, here.","titulo":"The average of two pixels"}}
```

Images are stored as `uint8`: one byte per pixel and color, from 0 to 255, instead of the 8 bytes of a `double`. A 12-megapixel color photo takes up 36 MB this way, and 288 MB as `double`.

But calculations with integers saturate. `p(1) + p(2)` should give 300, but it stays at `255`. Dividing that by 2 gives 127.5, which is rounded to `128`: an average that isn't the average. `mean` doesn't have the problem: it converts to `double` internally, and returns `150`, of class `double`.

`m3` divides before adding: 100 + 50 = `150`, which is right, but only because both pixels are even. With 201 and 101, each half is rounded separately, to 101 and 51, and the sum gives 152 instead of 151. The safe rule is to convert to `double` before calculating, with `double(p)`, and go back to `uint8` at the end. And the last line shows the same thing at the bottom end: `uint8(5) - uint8(10)` doesn't give −5, but `0`.

### 5 · single: half the memory, half the digits

```matlab
a = single(0.1)
b = double(a)
e = eps('single')
c = single(16777216) + 1
d = a + 0.2;
k = class(d)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-5.json","config":{"etiqueta":"single","idea":"A single takes up 4 bytes and stores about 7 digits. double(a) doesn't get the 0.1 back: it shows the 0.1 rounded to 24 binary digits. At 2^24, adding 1 to a single no longer changes it. A single with a double gives a single.","titulo":"The 0.1 in four bytes"}}
```

A `single` takes up 4 bytes: 24 binary digits instead of 53, about 7 decimal ones. MATLAB displays `a` as `0.1000`, just like a `double`, but what is stored is a different number. When you convert it to `double`, MATLAB again displays `0.1000`, but the viewer shows what is stored in `b`: 0.100000001490116… The error appears after eight good digits, not after seventeen.

`eps('single')` is `1.1921e-07`, versus the 2.2204e-16 of `double`. And the last safe integer is 2²⁴ = 16,777,216: adding 1 to it gives `16777216` again.

When you mix them, `single` wins: `a + 0.2` is of class `single`. MATLAB chooses the class with less precision, as it does with integers, which win over `double`s. `single`s are used when memory or speed matters more than digits: images, audio, graphics cards. For calculating, use `double`.

::::{div}
:class: afondo
### 6 · Subtracting two almost equal numbers

:::{tip} Predict
For small x, (1 − cos x)/x² is almost 1/2. What will it give with x = 10⁻⁸?
:::

```matlab
x = 1e-8;
f1 = (1 - cos(x)) / x^2
f2 = 2 * sin(x/2)^2 / x^2
g1 = exp(1e-10) - 1
g2 = expm1(1e-10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-6.json","config":{"etiqueta":"in depth · cancellation","idea":"cos(1e-8) is so close to 1 that it is stored as 1, and the subtraction gives 0. The same formula, written without subtracting two almost equal numbers, gives 0.5. expm1 calculates exp(x) - 1 without going through the 1.","titulo":"When subtracting eats everything up"}}
```

The formula is correct, and the result, `0`, doesn't have a single good digit. `cos(1e-8)` is 1 − 5·10⁻¹⁷, and the `double` closest to that is 1 itself. The subtraction `1 - cos(x)` gives exactly 0: the 16 digits of the two numbers were the same, and after subtracting there are none left. This is **catastrophic cancellation**.

You don't fix it by being more careful with the calculations, but with a different formula. Since 1 − cos x = 2 sin²(x/2), `f2` calculates the same thing without subtracting anything, and gives `0.5000`, exactly 0.5. For the most common cases, MATLAB already comes with the good formula: `expm1(x)` calculates eˣ − 1 and `log1p(x)` calculates ln(1 + x) without going through the 1. `g1` and `g2` are displayed the same way, `1.0000e-10`, but what is stored isn't the same: `g1` has only eight good digits.

The order of the additions matters too. The series 1 + 1/2 + … + 1/10⁶, added up in a loop from beginning to end, is off by 7.4·10⁻¹³; added up backward, from the small terms to the large ones, it is off by 4.8·10⁻¹⁴, about fifteen times less. When you add the small ones first, they build up together before they can get lost in the gap of a large total.

And at the extremes, `double`s have limits. The largest one is `realmax`, `1.7977e+308`; above it, you get `Inf`. `realmin`, `2.2251e-308`, is the smallest positive one with all its digits; below it there are still numbers with fewer digits, down to `eps(0)`, `4.9407e-324`. There is even a negative zero: `-0 == 0` gives `1`, but `1 / -0` gives `-Inf`.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Default decimal type | `double` | `float` (also 64 bits) | `Float64` |
| `0.1 + 0.2 == 0.3` | `0` | `False` | `false` |
| The gap near 1 | `eps` | `sys.float_info.epsilon` | `eps()` |
| Compare with a tolerance | `isapprox(a, b)` | `math.isclose(a, b)` | `isapprox(a, b)` or `a ≈ b` |
| An integer that goes over | `int8(127) + 1` gives 127 (saturates) | `int` has no limit; `np.int8` wraps around: −128 | `Int8(127) + Int8(1)` gives −128 (wraps around) |
| Convert 200 to 8 bits | `int8(200)` gives 127 | `np.int8(200)`: error | `Int8(200)`: `InexactError` |
| Add two `uint8`s, 200 and 100 | saturates: 255 | with NumPy it wraps around: 44 | wraps around: 44 |
| Single precision | `single(0.1)` | `np.float32(0.1)` | `Float32(0.1)` or `0.1f0` |
| More digits | no, not in base MATLAB | `fractions`, `decimal` | `big(2)^100`, `BigFloat` |

Checked for this book with Python 3.13, NumPy 2.5 and Julia 1.13. All three use the same `double`s, so their decimals give exactly the same results; where they differ is in the integers. MATLAB saturates; NumPy and Julia wrap around, like the processor; and Python's `int`s grow without limit.

One detail: in Python, adding 0.1 ten times with a loop gives 0.9999999999999999, as in MATLAB, but `sum([0.1] * 10)` gives 1.0. Since Python 3.12, `sum` uses a more precise algorithm for decimals.
:::

## Connections

- 0.1 + 0.2, `int8(200)` and integer division come from *MATLAB as a calculator*.
- `inv` versus the backslash, and the Hilbert matrix, from *Linear algebra and the backslash*.
- The tolerances of `fzero` and `ode45`, from *Equations and optimization* and *Differential equations*.
- The sum in a loop versus `sum`, from *Vectorizing*.

## What is still missing

After what we have just seen, checking a program no longer means looking at whether the result is equal to the expected one, but whether it is **close**. How do you write those checks so that they run automatically, every time the code changes? And what does a program do when something goes wrong: a value out of range, a file that doesn't exist? Part V, *Working like a professional*, begins with *Errors and testing*.

## Exercises

1. **Exact and not exact.** What do `0.1 * 3 == 0.3` and `0.25 * 3 == 0.75` give? Why aren't the two answers the same?

2. **The first missing integer.** What is the first positive integer that can't be stored in a `double`? Check it with `flintmax`.

3. **Three pixels.** `p = uint8([250 240 230])`. What do `sum(p)`, `(p(1) + p(2) + p(3)) / 3` and `mean(p)` give?

4. **There and back.** What does `int16(100) * 400 / 400` give? What about `int16(100) / 400 * 400`?

5. **A large single.** `x = single(1e8)`. What does `x + 1 == x` give? How big is the gap at `x`?

6. **Absolute and relative tolerance.** `a = 0.1 * 3 * 1e10; b = 3e9;`. What do `a == b`, `abs(a - b) < 1e-12` and `isapprox(a, b)` give? Which of the three comparisons is the right one here?

::::{div}
:class: afondo
7. **The order of the terms.** Add up 1/k for k from 1 to 10⁶ in two ways: from 1 to 10⁶ and from 10⁶ to 1. Compare the two sums with `sum(1 ./ (1:1e6))`. Which one is closer? Why?

8. **The edges.** What do `realmax * 2`, `realmax * 2 / 2`, `realmin / 2 > 0` and `x = 1e-20; (1 + x) - 1` give?
::::

## Answers

1. `0.1 * 3 == 0.3` gives `0`: 0.1 arrives already rounded, and the multiplication rounds again, to 0.30000000000000004. `0.25 * 3 == 0.75` gives `1`: 0.25 and 0.75 have few digits in binary and everything is exact.

2. 2⁵³ + 1 = 9,007,199,254,740,993. `flintmax` is 2⁵³, and `flintmax + 1 == flintmax` gives `1`: the next number after 2⁵³ that exists as a `double` is 2⁵³ + 2.

3. `sum(p)` gives `720`, of class `double`. It doesn't saturate: `sum` adds integers in `double` and returns a `double`. On the other hand, `(p(1) + p(2) + p(3)) / 3` gives `85`: the sum saturates at 255 before dividing. `mean(p)` gives `240`, the correct average, in `double`.

4. `int16(100) * 400` stays at 32767, the maximum of an `int16`; divided by 400 it gives 81.9, which is rounded to `82`. The other one gives `0`: `int16(100) / 400` is 0.25, which is rounded to 0, and 0 times 400 is 0. With integers, the order of the operations changes the result.

5. `x + 1 == x` gives `1`. The gap at `x`, `eps(x)`, is `8`: a `single` near 10⁸ goes from one multiple of 8 to the next, and adding 1, which is less than half of 8, gets lost in the rounding.

6. `a` is 3000000000.0000005, not 3e9: `a == b` gives `0`, and so does `abs(a - b) < 1e-12`, because the difference is `4.7684e-07`, much bigger than 1e-12. `isapprox(a, b)` gives `1`. The right one is the relative one: the difference is exactly one gap, because near 3·10⁹ the gap between two `double`s is already `4.7684e-07`, and no calculation can get closer than that.

::::{div}
:class: afondo
7. From 1 to 10⁶ you get 14.392726722864989; from 10⁶ to 1 you get 14.392726722865772; and `sum` gives 14.392726722865719. Of the two loops, the backward one is more precise: it is off by 4.8·10⁻¹⁴ versus 7.4·10⁻¹³ (compared with a reference sum, calculated with a more precise method). When you start with the large ones, the total grows quickly, and each small 1/k loses its last digits in the gap of the total. And `sum` does even better: it is off by 5.3·10⁻¹⁵. MathWorks doesn't document the order in which `sum` adds internally, but it doesn't go one by one like a loop.

8. `realmax * 2` gives `Inf`, and `Inf / 2` is still `Inf`: what overflows doesn't come back. `realmin / 2 > 0` gives `1`: below `realmin` there are still numbers, with fewer digits. And `(1 + x) - 1` gives `0`, not 1e-20: 1 + 10⁻²⁰ is rounded to 1, because the gap near 1 is 2·10⁻¹⁶.
::::
