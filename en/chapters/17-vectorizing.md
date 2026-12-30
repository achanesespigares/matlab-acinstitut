---
title: Vectorizing
subtitle: From a loop to an operation on the whole vector, and how much you gain
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In chapter 4, to add up some grades, you had to write a loop: a variable that starts at 0, a `for` that goes through the boxes and an addition on each pass. In the previous chapter, on the other hand, the Fourier transform of a hundred samples, the moving average of two hundred points and the fit of a parabola were done without a single loop. The functions received the whole vector and returned the whole result.

Both ways give the same result. But in MATLAB you often hear a piece of advice: “avoid loops, they're slow”. Is it true? Is it still true?

## The question

How do you go from a loop to an operation on the whole vector? Can you always do it? And how much do you gain, when you actually measure it?

## The idea

**Vectorizing** means writing an operation on the whole vector, instead of going through it box by box. You write `sum(prices * 1.21)` instead of a running total, and `sum(grades >= 5)` instead of a counter with an `if` inside.

When MATLAB receives the whole vector, it goes through the boxes internally, in compiled code: a loop written in C, which the processor runs without interpreting anything line by line. For years, that made a MATLAB loop enormously slower than the vectorized operation. Since version R2015b, MATLAB compiles all your code, loops included, as it runs it (JIT, or *just-in-time*, compilation), and the difference has shrunk a lot.

:::{important} Vectorizing is, above all, saying what you want
`sum(grades >= 5)` reads as what it is: how many grades are 5 or higher. The equivalent loop needs five lines and an extra variable. Speed matters sometimes; clarity always does. And when speed does matter, you don't guess: **you measure**.
:::

## Building it

### 1 · From the running total to sum

```matlab
prices = [12 8.5 20 3];
total = 0;
for k = 1:numel(prices)
    total = total + prices(k) * 1.21;
end
total
total2 = sum(prices * 1.21)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizing-1.json","config":{"columnas":["k","total"],"etiqueta":"for · running total · sum","fila_en":3,"idea":"The loop applies the tax to each price and adds it, pass by pass. The last line does the same thing all at once: it multiplies the whole vector by 1.21 and adds it up with sum.","titulo":"Adding without a loop"}}
```

The loop does two things on each pass: it applies a 21% sales tax (the rate in Spain, where it's called IVA) to one price and adds the result to the total. The trace table shows the total pass by pass, up to 52.6350.

The last line does the same thing in a single step: `prices * 1.21` multiplies the four boxes at once (a number times a vector, chapter 2), and `sum` adds them up. You get the same result, 52.6350, with no extra variable and no index `k`.

### 2 · The if inside the loop is a mask

:::{tip} Predict
How many of these grades are 5 or higher? How would you count them without a loop?
:::

```matlab
grades = [4 7 5.5 9 3 6];
num_passed = 0;
for k = 1:numel(grades)
    if grades(k) >= 5
        num_passed = num_passed + 1;
    end
end
num_passed
n = sum(grades >= 5)
average = mean(grades(grades >= 5))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizing-2.json","config":{"columnas":["k","num_passed"],"etiqueta":"if inside the for · mask","fila_en":3,"idea":"An if that decides box by box becomes a mask: grades >= 5 gives a 1 where it is true. Adding up the mask counts; using it as an index filters.","titulo":"Counting and filtering without a loop"}}
```

The loop checks the boxes one by one and counts the ones that meet the condition: 4. The vectorized version checks them all at once. `grades >= 5` is a **mask** (chapter 3), a vector of ones and zeros, and adding it up counts the ones.

The mask also works as an index: `grades(grades >= 5)` keeps the passing grades, and `mean` gives their average, 6.8750. An `if` inside a loop is almost always a mask waiting to be written.

### 3 · When each step uses the previous one: cumsum and diff

```matlab
moves = [100 -30 -20 50 -10];
bal = zeros(size(moves));
bal(1) = moves(1);
for k = 2:numel(moves)
    bal(k) = bal(k - 1) + moves(k);
end
bal
s2 = cumsum(moves)
changes = diff(s2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizing-3.json","config":{"columnas":["k","bal"],"etiqueta":"recurrence · cumsum · diff","fila_en":4,"idea":"Each balance is the previous one plus the transaction. It looks as if it can't be vectorized, because each step needs the previous one, but it is a cumulative sum: cumsum. And diff goes the other way.","titulo":"The balance of an account"}}
```

Here each box depends on the previous one: today's balance is yesterday's plus today's transaction. It looks impossible to do all at once. But it is a **cumulative** sum, and MATLAB has it ready-made: `cumsum` gives `[100 70 50 100 90]`.

`diff` goes the other way: it subtracts each box from the next one and returns the changes, `[-30 -20 50 -10]`, one element fewer. The same goes for `cumprod`, `cummax` and `cummin`: many simple recurrences are already a function.

### 4 · Growing or preallocating

:::{tip} Predict
The three parts of the program give the same vector. How are they different, internally?
:::

```matlab
squares = [];
for k = 1:5
    squares(end + 1) = k^2;
end
c2 = zeros(1, 5);
for k = 1:5
    c2(k) = k^2;
end
c3 = (1:5).^2
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizing-4.json","config":{"etiqueta":"growing · zeros · .^","idea":"The first loop makes the vector grow by one box on each pass. The second preallocates it all with zeros and then fills it in. The last line doesn't need a loop.","titulo":"Three ways of making squares"}}
```

In the first loop, `squares` starts out empty and **grows** on each pass: 1×1, 1×2, 1×3… Each time it grows, MATLAB may have to find room for a longer vector and copy the old boxes into it. With five boxes you don't notice. With a hundred thousand, you do. The MATLAB Editor underlines the variable and warns you that it changes size on each pass.

The second loop first **preallocates** the whole vector with `zeros(1, 5)` and then only changes boxes, without moving anything. It is the right way when you need the loop. And the third line doesn't need one: `(1:5).^2` squares the five boxes all at once, with the dot of `.^` (chapter 7).

### 5 · Two loops, one expansion

```matlab
x = [0 3 6];
y = [0; 4];
D = zeros(2, 3);
for i = 1:2
    for j = 1:3
        D(i, j) = sqrt(x(j)^2 + y(i)^2);
    end
end
D
D2 = sqrt(x.^2 + y.^2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizing-5.json","config":{"etiqueta":"two for loops · implicit expansion","idea":"Two nested loops go through each (x, y) pair. A row of x plus a column of y expands to a 2×3 matrix with all the pairs: that is implicit expansion.","titulo":"The distance from each point to the origin"}}
```

The two loops go through all the pairs: two values of y times three of x, six passes. Each pass calculates the distance from the point (x, y) to the origin.

The last line does it without loops thanks to **implicit expansion** (chapter 2): `x.^2` is a 1×3 row and `y.^2` is a 2×1 column. When it adds them, MATLAB extends them to 2×3 and adds each pair. The result, `D2`, is the same, with 7.2111 in the last box: the distance from the point (6, 4) to the origin.

### 6 · Measuring: how much do you gain?

It's time to measure. The tool is `timeit`: it runs a function several times and gives the typical time of one run, in seconds. Each loop goes inside a local function, because `timeit` needs a function to call:

```matlab
rng(0)
v = rand(1, 1e6);
t_loop = timeit(@() sumLoop(v))
t_sum = timeit(@() sum(v))

function s = sumLoop(v)
    s = 0;
    for k = 1:numel(v)
        s = s + v(k);
    end
end
```

This program has no viewer: a million passes don't fit in a trace, and the times change from one computer to another, and from one run to another. The ones in this table came from MATLAB R2026b on a GitHub computer, with a single core. On yours you will get different numbers; what matters is the ratios.

| Task | With a loop | Vectorized | Ratio |
|---|---|---|---|
| Add up a million numbers | 7.1 ms | 0.20 ms with `sum` | 35 times |
| Count the numbers greater than 0.5 | 8.7 ms | 1.1 ms with `sum(v > 0.5)` | 8 times |
| 100,000 squares, growing | 5.2 ms | 0.11 ms with `(1:n).^2` | 46 times |
| 100,000 squares, preallocated | 0.13 ms | 0.11 ms with `(1:n).^2` | 1.2 times |
| A million squares with `arrayfun` | 945 ms | 0.32 ms with `v.^2` | 3000 times |

There are three lessons in the table.

First, the loop is no longer the disaster it used to be. With the vector preallocated, the squares with a loop take barely 20% longer than `(1:n).^2`. Adding or counting with a loop does cost between 8 and 35 times more than doing it vectorized, but the loop goes through the million boxes in less than a hundredth of a second.

Second, what really slows a loop down is making the vector **grow**. Preallocating the vector with `zeros` makes the loop about 40 times faster.

Third, and most surprising, `arrayfun` does **not** vectorize. It looks like a single operation, but internally it calls the anonymous function once per box, a million calls, and it takes almost a second: about 3000 times longer than `v.^2`. It is a loop in disguise, and one of the slow ones.

::::{div}
:class: afondo
### 7 · What can't be vectorized

```matlab
r = 3.7;
x = zeros(1, 6);
x(1) = 0.2;
for k = 1:5
    x(k + 1) = r * x(k) * (1 - x(k));
end
x
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizing-6.json","config":{"columnas":["k","x"],"etiqueta":"in depth · nonlinear recurrence","fila_en":5,"idea":"Each value comes from the previous one through a formula that is neither a cumulative sum nor a cumulative product: no function goes through the whole vector for you. Here the loop, with the vector preallocated, is the right way.","titulo":"The logistic map"}}
```

The **logistic map**, x ← r·x·(1 − x), is a classic population model. As with the balance, each value depends on the previous one. But now the rule is neither a cumulative sum nor a cumulative product, and there is no `cumsum` that solves it: to know the sixth value you have to calculate the five before it, one after another. You get `[0.2000 0.5920 0.8937 0.3516 0.8435 0.4885]`: it goes up and down with no clear pattern. With r = 3.7 the logistic map is **chaotic**: a tiny change in the starting value ends up giving completely different values.

The same thing happened with Euler's method in chapter 15. In these cases the loop isn't a bad habit: it is what the problem calls for. And with the vector preallocated and JIT compilation, it is fast.

Vectorizing also has a price you don't see: memory. `v.^2 + 2*v + 1` first calculates `v.^2`, then `2*v`, and stores each intermediate result in a whole vector. With a million boxes, each of those vectors takes up 8 MB. The loop, on the other hand, goes box by box and stores nothing else.

And one fine detail: the sum from the loop and `sum` don't always give exactly the same number. With the million numbers in section 6, they differ by something on the order of 10⁻⁸, out of a total of 500,032. `sum` doesn't add in the same order as the loop, and with decimal numbers the order changes the last digits (chapter 21).
::::

:::{admonition} The same idea in three languages
:class: seealso
Vectorizing doesn't mean the same thing in all three:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Add up | `sum(v)` | `v.sum()` | `sum(v)` |
| Count with a condition | `sum(v > 0.5)` | `(v > 0.5).sum()` | `count(>(0.5), v)` |
| Cumulative sum | `cumsum(v)` | `np.cumsum(v)` | `cumsum(v)` |
| Calculate box by box | `v.^2` | `v**2` | `v.^2` |
| A loop written by hand | fast since R2015b (JIT) | very slow in pure Python | as fast as the vectorized version |

In Python, a loop over an array is much slower than the NumPy operation: there, vectorizing is almost mandatory. In Julia loops are compiled, and vectorizing is only a matter of style; the dot (`v.^2 .+ 1`) also **fuses** the operations into a single pass, with no intermediate vectors. MATLAB is somewhere in the middle.
:::

## Connections

- Masks come from the chapter *Indices, masks and find*; implicit expansion comes from *Vectors and the colon operator*.
- Loops, the running total and JIT compilation come from *Deciding and repeating*.
- `cumsum` already appeared in *Probability and simulation*, for the running average of the rolls.
- Euler's method in *Differential equations* is a recurrence, like the logistic map: a loop you need.

## What is still missing

In section 4, `squares` kept growing, and each time MATLAB may have had to copy it. Copying a vector costs time. But in chapter 2, `b = a` also copied a vector, and nobody complained that it was slow. Does MATLAB really copy a vector of a million boxes every time you write `b = a`, or every time you pass it to a function? The answer is one of the most ingenious ideas inside MATLAB, and it is the next chapter: *Copy-on-write*.

## Exercises

1. **No loop.** Write this without a loop: `for k = 1:numel(x), y(k) = 3*x(k)^2 + 1; end`. What does it give with `x = 0:4`?

2. **Negatives.** With `v = [3 -1 4 -1 -5 9]`, how many numbers are negative? Use a single line.

3. **The average of the positives.** With the same `v`, calculate the average of the positive numbers without a loop.

4. **Factorials.** What does `cumprod(1:6)` give? What are those numbers?

5. **All the distances.** With `p = [1 4 9]`, build without loops the 3×3 matrix with the distance between each pair of points, `abs(p(i) - p(j))`.

6. **What's wrong?** With `x = [1 2 3]`, what happens with `x ^ 2`? What about `x .^ 2`?

::::{div}
:class: afondo
7. **The first one that passes.** With `v = [2 5 1 8 3 9]`, a loop with `break` looks for the position of the first value greater than 4. Write it without a loop.

8. **A moving average by hand.** With `v = [3 6 9 12 15]`, calculate the average of every three neighbors with `(v(1:end-2) + v(2:end-1) + v(3:end)) / 3`. Compare it with `movmean(v, 3)` from chapter 16. Why don't they have the same size?
::::

## Answers

1. `y = 3*x.^2 + 1`, with the dot: `.^` squares each box separately. With `x = 0:4` it gives `[1 4 13 28 49]`.

2. `sum(v < 0)` gives 3: the mask `[0 1 0 1 1 0]` has three ones.

3. `mean(v(v > 0))`: the positive numbers are 3, 4 and 9, and their average is 5.3333.

4. `[1 2 6 24 120 720]`: the cumulative product of 1, 2, 3… is the factorial of each number, 1!, 2!, …, 6!.

5. `abs(p - p')`: a row minus a column expands to 3×3. It gives `[0 3 8; 3 0 5; 8 5 0]`, a symmetric matrix with zeros on the diagonal, the distance from each point to itself.

6. `x ^ 2` gives an error: *Incorrect dimensions for raising a matrix to a power. Check that the matrix is square and the power is a scalar. To operate on each element of the matrix individually, use POWER (.^) for elementwise power.* Without the dot, `^` is the **matrix** power, `x * x`, and a 1×3 row can't be multiplied by itself. `x .^ 2` gives `[1 4 9]`.

::::{div}
:class: afondo
7. `find(v > 4, 1)` gives 2: the `1` asks for only the first one, and `find` stops looking as soon as it finds it, like the `break`.

8. The formula gives `[6 9 12]`, three values: only three boxes have a neighbor on each side. `movmean(v, 3)` gives `[4.5 6 9 12 13.5]`, five: at the ends it averages the two values there are. The three in the middle match.
::::
