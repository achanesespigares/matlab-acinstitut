---
title: MATLAB as a calculator
subtitle: Expressions, variables, ans and the semicolon
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Scientific calculators have a key called **Ans**. It stores the last result: you do a calculation, press **Ans × 2** and the calculator goes on from there, without you having to copy the number. It is very handy, but it only remembers one thing, the last one. As soon as you do another calculation, the previous result is lost.

## The question

How do you store a result under a **name** that says what it is, so you can use it later? And what kinds of things can you store, besides numbers?

## The idea

MATLAB reads **expressions** and evaluates them: you type `3 * 4` and it answers `12`. If you don't give the result a name, it stores it in a variable called `ans`, like the key on the calculator. To give it a name, you use the equals sign: `total = 3 * 4` reads “total gets 3 times 4”. From then on, `total` is 12 in any expression.

There is one detail that almost no other language in the collection has. If the line does **not** end in a semicolon, MATLAB shows the result in the Command Window. If it ends in a semicolon, MATLAB calculates it all the same, but doesn't show it.

Every value also has a **class**, and the `class` function tells you what it is. A number is of class `double`, text between single quotes is a `char` and the result of a comparison is a `logical`. And every value has a **size**, because in MATLAB everything is a matrix: a single number is a 1 × 1 matrix.

:::{important} The name stores the value, not the calculation
`total = 3 * 4` stores the **result**, 12, not the formula. If you later change something that was used to calculate it, `total` doesn't notice. In this, MATLAB is nothing like a spreadsheet.
:::

## Building it

### 1 · The operations

The operators are the usual ones: `+`, `-`, `*`, `/` and `^` for powers. MATLAB adds one that no calculator has, **left division**: `2 \ 6` is “6 divided by 2” and gives `3`. For now it looks like an oddity; in the chapter on linear algebra it will be the way to solve systems of equations.

```matlab
7 + 2
7 / 2
7 ^ 2
2 \ 6
mod(7, 2)
2 + 3 * 4 ^ 2
```

The answers are `9`, `3.5000`, `49`, `3`, `1` and `50`. The last one follows the usual order: first the power (`4 ^ 2` = 16), then the product (`3 * 16` = 48) and finally the addition. If you want a different order, use parentheses: `(2 + 3) * 4` gives `20`.

Look at `3.5000`. MATLAB stores 3.5, but it **shows** it with four decimal places, because that is its default display format, `format short`. When the result is an integer, as in `7 / 7`, it shows just `1`. The stored number is the same kind in both cases: a `double`.

For the quotient and the remainder of an integer division there is no operator; there are functions. `mod(7, 2)` gives the remainder, `1`, and `floor(7 / 2)` rounds down and gives the quotient, `3`.

MATLAB comes with the usual mathematical functions. You write their name, with the value in parentheses:

- `sqrt(16)` gives `4` and `abs(-4)` gives `4`.
- `exp(1)` gives `2.7183`, the number *e*.
- `log(100)` is the natural logarithm, `4.6052`. For other bases there are `log10(100)`, which gives `2`, and `log2(8)`, which gives `3`.
- `round(3.14159, 2)` rounds to two decimal places and gives `3.1400`. (GNU Octave doesn't accept that second number: there, `round` only rounds to the nearest integer.)
- `pi` is already defined, and `sin(pi / 2)` gives `1`. The trigonometric functions work in radians; for degrees there are `sind`, `cosd` and `tand`: `sind(30)` gives `0.5000`.

And there is one habit from the board that MATLAB does **not** accept, leaving out the multiplication sign: you always have to write it. If `x` is 3, `2*x + 1` gives `7`, but `2x + 1` is a syntax error, and MATLAB explains it: *Unexpected 'x'. Check for missing multiplication operator*.

### 2 · ans, the result with no name

When a line calculates something and doesn't give it a name, MATLAB stores it in `ans`. You can use it on the next line, like the key on the calculator.

:::{tip} Predict
What is `ans` after line 4? And what is `y` at the end?
:::

```matlab
7 / 2
ans * 2
x = 3;
2 * x + 1
y = ans - 1
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculator-1.json","config":{"etiqueta":"ans · the last result","idea":"Each line that doesn't name its result leaves it in ans, and wipes out the previous one. Assignments, like x = 3, don't touch ans.","titulo":"ans, like the key on the calculator"}}
```

`ans` is first `3.5000` and then `7`. Line 3 doesn't change it, because it gives its result a name. Line 4 doesn't name its result, so `ans` becomes `7` once more, this time as the result of `2 * x + 1`. And the last line uses that `ans`: `y` is `6`.

`ans` is handy for trying things out in the Command Window, but in a program it is dangerous: any line that doesn't name its result changes it without warning. If you are going to need a result later, store it under a name.

### 3 · Giving a result a name

:::{tip} Predict
In the program below, the price changes from 40 to 50 on line 5. What is `final` on the last line: 34 or 42.5?
:::

```matlab
price = 40;
discount = 0.15;
final = price * (1 - discount)
final
price = 50;
final
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculator-2.json","config":{"columnas":["price","discount","final"],"etiqueta":"assignment · =","idea":"final is calculated once, on line 3, with the price at that moment. Changing price later doesn't recalculate final: MATLAB stored the number, not the formula.","titulo":"The name stores the value"}}
```

`final` is still 34. For it to use the new price, you have to run line 3 again.

Look at the Command Window too. Lines 1, 2 and 5 end in a semicolon and show nothing. Line 3 doesn't have one, and it shows `final = 34`. And lines 4 and 6 contain just a name: typing the name of a variable shows its value, without changing anything.

:::{note} The semicolon, in practice
In the Command Window, people usually leave the semicolon off whatever they want to see. In a long program, it's the other way around: almost every line has one, so that the Command Window doesn't fill up with intermediate results. If a program prints more than you expected, look for the line that is missing its semicolon.
:::

Variable names can have letters, numbers and underscores, and they have to start with a letter. MATLAB distinguishes uppercase from lowercase: `Price` and `price` are two different variables. And the letters have to come from the English alphabet, with no accents: `café` isn't a valid name, so you write `cafe`.

### 4 · The basic classes

Every value has a class, and `class` tells you what it is. The basic ones are these:

| Class | Examples | What it's for |
|---|---|---|
| `double` | `17`, `1.74`, `-0.5` | all numbers, whole or not, unless you say otherwise |
| `char` | `'Lucía'`, `'3'` | text between single quotes |
| `string` | `"Hello"` | text between double quotes |
| `logical` | `true`, `false`, `17 >= 18` | the result of a comparison: 1 or 0 |

In MATLAB, `17` and `17.0` are exactly the same thing: a `double`. There is no separate class for integers unless you ask for one, as you will see in the “In depth” section. For text there are two classes, and the difference will matter in the chapter on text. For now, all you need to know is that single quotes make a `char` and double quotes make a `string`.

:::{tip} Predict
`str2double('3.5')` converts a piece of text into a number. What do you think `str2double('hello')` will give: an error, a zero or something else?
:::

```matlab
age = 17;
height_m = 1.74;
name = 'Lucía';
greeting = "Hello";
adult = age >= 18
n = str2double('3.5')
m = str2double('hello')
grade = total + 1
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculator-3.json","config":{"etiqueta":"classes · conversion","idea":"Look at the class and the size of each variable: double 1×1, char 1×5, string 1×1, logical 1×1. str2double converts text into a number; if it can't, it gives NaN. Using a variable that doesn't exist is an error.","titulo":"Each value, with its class and its size"}}
```

Look at the sizes. `age` is a 1×1 `double`: a single number. `name` is a 1×5 `char`: a row of five characters. `greeting`, on the other hand, is a 1×1 `string`, because a `string` stores the whole text as a single element.

`str2double('hello')` doesn't stop with an error: it returns `NaN`, MATLAB's value for saying “this is not a number”. Look at `m` in the workspace. This is convenient, but also treacherous: the program goes on with a `NaN` inside it, and everything calculated with it will give `NaN`.

The last line, though, is an error. `total` doesn't exist, and MATLAB stops with the message *Unrecognized function or variable 'total'*. Anything below that line would no longer run.

::::{div}
:class: afondo
### 5 · How MATLAB stores a number

MATLAB stores `double`s in **double-precision floating point**: 64 bits per number, the IEEE 754 standard that almost every language uses. 64 bits have room for about 15 or 16 significant digits, and many decimals that look simple, such as 0.1, have no exact representation in binary. That is why this happens:

```matlab
a = 0.1 + 0.2
a == 0.3
abs(a - 0.3) < 1e-12
1 / 0
0 / 0
b = int8(200)
c = int32(7) / int32(2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculator-4.json","config":{"etiqueta":"in depth · floating point and integers","idea":"a is shown as 0.3000, but what is stored is 0.30000000000000004: that is why == gives 0. MATLAB's integers don't wrap around: they stay at their maximum, and division rounds.","titulo":"0.1 + 0.2 is not 0.3"}}
```

The Command Window shows `a = 0.3000`, and everything seems fine. But the `short` format rounds to four decimal places **only to show it**. What is stored is `0.30000000000000004`, and that is why `a == 0.3` gives `0`, that is, false. To see all the digits, use `format long`, or `fprintf('%.17g\n', a)`.

The practical lesson is **don't compare decimals with `==`**. You compare the difference with a small tolerance: `abs(a - 0.3) < 1e-12` gives `1`. The `eps` function gives the distance between 1 and the next `double`: `2.2204e-16`.

There are also some special values:

- `Inf` and `-Inf`, infinity: `1 / 0` gives `Inf`. MATLAB doesn't stop with an error.
- `NaN` (*not a number*), an undefined result: `0 / 0` gives `NaN`. It isn't even equal to itself: `NaN == NaN` gives `0`. To find out whether something is `NaN`, there is `isnan`.
- `realmax`, the largest `double`: `1.7977e+308`.

If you ask for actual integers, MATLAB has classes for them: `int8`, `int16`, `int32` and `int64`, and their unsigned versions, `uint8`… They behave differently from the integers of other languages in two ways:

- **They saturate.** An `int8` goes from −128 to 127, and `int8(200)` gives `127`, the maximum. In the same way, `intmax('int64') + 1` stays at `9223372036854775807`, instead of wrapping around to a negative number, as it does in Julia and usually in C.
- **They round.** `int32(7) / int32(2)` doesn't give 3 but `4`: the exact result, 3.5, is rounded to the nearest integer, and ties move away from zero. For the usual quotient, use `idivide(int32(7), int32(2))`, which gives `3`.

And when you mix an integer with a `double`, the result is an integer: `int32(5) * 2.6` gives `13`, of class `int32`. What you can't do is mix two different integer classes: `int32(5) + int8(1)` is an error.
::::

:::{admonition} The same idea in three languages
:class: seealso
Storing a result, dividing and comparing decimals:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Assign | `x = 0.1 + 0.2` | `x = 0.1 + 0.2` | `x = 0.1 + 0.2` |
| Is it equal to 0.3? | `x == 0.3` gives `0` | `x == 0.3` gives `False` | `x == 0.3` gives `false` |
| Compare with a tolerance | `abs(x - 0.3) < 1e-12` | `math.isclose(x, 0.3)` | `x ≈ 0.3` |
| What class or type is it? | `class(x)` gives `double` | `type(x)` gives `float` | `typeof(x)` gives `Float64` |
| Integer quotient of 7 divided by 2 | `floor(7 / 2)` gives `3` | `7 // 2` gives `3` | `div(7, 2)` gives `3` |
| Round 2.5 | `round(2.5)` gives `3` | `round(2.5)` gives `2` | `round(2.5)` gives `2.0` |

The three languages store decimals with the same standard, so they fail in exactly the same way in the direct comparison. Where they differ is in rounding a tie: MATLAB rounds away from zero, while Python and Julia round to the nearest even number.
:::

## Connections

- The fact that **everything is a matrix** is MATLAB's central idea. Here you have only seen 1 × 1 matrices; from the next chapter on, variables will store whole rows of numbers, and operations will work on all of them at once.
- The **logical** values from comparisons will be the basis of filters and of decisions with `if`.
- **Left division**, `\`, will come back in the chapter on linear algebra: `A \ b` solves the system of equations `A x = b`.

## What is still missing

So far, each name stores a single value. But a class's grades, a month's temperatures or a store's prices are many values of the same kind. Do you have to make up a name for each one? In the next chapter, [Vectors and the colon operator](02-vectors.md), the answer is no: in MATLAB, one name can store a whole row of numbers.

## Exercises

1. **Quotient and remainder.** What do `floor(7 / 2)` and `mod(7, 2)` give? How would you use `mod` to find out whether a number is even?

2. **The order of operations.** Predict and then check: `2 + 3 * 4 ^ 2`, `(2 + 3) * 4` and `-2 ^ 2`.

3. **Trace by hand.** What does this program print in the Command Window?

   ```matlab
   x = 5;
   y = x * 2;
   x = 1
   y
   ```

4. **The classes.** What does `class` return for each of these values: `3`, `3.0`, `'3'`, `"3"` and `3 > 2`?

5. **From km/h to m/s.** Store a speed of 72 km/h in one variable and calculate, in another, its value in meters per second. Why does MATLAB print `20` and not `20.0000`, if the calculation includes a division?

6. **Four ways of rounding.** What do `round(-2.5)`, `fix(-3.7)`, `floor(-3.7)` and `ceil(-3.2)` give? Describe in your own words what each function does.

::::{div}
:class: afondo
7. **The root that doesn't come back.** What does `sqrt(2) ^ 2 == 2` give? Write a comparison that does say they are equal, and use `fprintf('%.17g\n', sqrt(2) ^ 2)` to find out what number was stored.

8. **The limits of integers.** What do `uint8(250) + 10` and `int8(-200)` give? What about `int32(5) + int8(1)`? Explain what happens in each case.
::::

## Answers

1. `3` and `1`. A number `n` is even when the remainder of dividing it by 2 is 0: `mod(n, 2) == 0` gives `1` if it is even and `0` if it isn't.
2. `50` (first the power, then the product, finally the addition), `20` and `-4`. In `-2 ^ 2` the power goes before the minus sign: it is `-(2 ^ 2)`.
3. It prints `x = 1` and then `y = 10`. The first two lines end in a semicolon and show nothing. `y` was calculated with the value `x` had on the second line; changing `x` later doesn't recalculate it.
4. `double`, `double`, `char`, `string` and `logical`. `3` and `3.0` are the same value, a `double`.
5. For example, `v_kmh = 72;` and `v_ms = v_kmh * 1000 / 3600`, which prints `v_ms = 20`. The division gives a `double`, as always in MATLAB, but the result is a whole number and the `short` format doesn't add decimal places. There is no difference at all between an “integer” 20 and a “decimal” 20.
6. `-3`, `-3`, `-4` and `-3`. `round` goes to the nearest integer and, in a tie, moves away from zero. `fix` cuts off the decimals (it goes toward zero). `floor` always goes down and `ceil` always goes up.

::::{div}
:class: afondo
7. `0`, false, because `sqrt(2)` isn't stored exactly and squaring it gives `2.0000000000000004`. The comparison with a tolerance is `abs(sqrt(2) ^ 2 - 2) < 1e-12`, which gives `1`.
8. `uint8(250) + 10` gives `255`: a `uint8` goes from 0 to 255 and the sum stays at the maximum. `int8(-200)` gives `-128`, the minimum of an `int8`. And `int32(5) + int8(1)` is an error: MATLAB doesn't add integers of two different classes, because it wouldn't know which one to give the result in.
::::
