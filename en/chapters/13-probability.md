---
title: Probability and simulation
subtitle: Chance on a computer that always does the same thing
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Roll a die 6000 times. How many sixes will you get? About a thousand, but not exactly a thousand. And with 23 people in a class, what is the probability that two of them have the same birthday? Some probability questions are solved with a formula, others with a lot of work, and almost all of them can be solved approximately by **trying**: you repeat the experiment many times and count.

Repeating an experiment ten thousand times by hand is impossible. A computer does it in a fraction of a second, as long as it knows how to roll dice.

## The question

How does a computer, which always does the same thing, come up with random numbers? And how do you use those numbers to answer questions about probability?

## The idea

MATLAB's “random” numbers aren't truly random: they come from a formula. Each number is calculated from the previous one, and the whole sequence starts from an initial number, the **seed**. With the same seed, you get the same sequence. They are called **pseudorandom** numbers: they look random, they pass the tests for randomness, and they can be repeated.

Being able to repeat them is an advantage. You can't check an experiment that gives different results every time you run it. That is why the programs in this chapter start with `rng(n)`, which sets the seed: that way the traces are the same in your MATLAB and in the one used for this book.

:::{important} Simulating is counting
To estimate a probability, you repeat the experiment many times and count how often the result you are looking for comes up. The more you repeat, the closer the proportion gets to the probability: this is the **law of large numbers**. And in MATLAB, repeating doesn't require a loop: a matrix of random numbers is thousands of experiments at once.
:::

The functions in this chapter are all part of base MATLAB:

- `rand`, decimal numbers between 0 and 1, all equally likely;
- `randi`, integers, like a die;
- `randn`, numbers from the bell curve;
- `rng`, the seed.

## Building it

### 1 · The seed

:::{tip} Predict
`a` and `c` are calculated with the same seed, 42. `b` comes right after `a`. Which ones will be equal?
:::

```matlab
rng(42)
a = rand(1, 3)
b = rand(1, 3)
rng(42)
c = rand(1, 3)
same = isequal(a, c)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-1.json","config":{"etiqueta":"rng · rand","idea":"rng(42) sets the seed. rand gives three numbers between 0 and 1; the next rand continues the sequence and gives different ones. With the same seed again, the sequence starts over: c is equal to a.","titulo":"Chance that repeats itself"}}
```

`rand(1, 3)` gives three numbers between 0 and 1: `0.3745 0.9507 0.7320`. The next `rand` picks up the sequence where it left off and gives three more: `0.5987 0.1560 0.1560`. The last two look equal, but they aren't: what is stored is 0.15601864… and 0.15599452…, which round to the same four digits in the Command Window.

Then `rng(42)` sets the seed again, and the sequence starts over: `c` is **equal** to `a`, number by number. `isequal` confirms it with a 1.

When you open MATLAB, the seed is 0 and the generator is the *Mersenne Twister*. If you don't set the seed, every session starts the same way; if you want different numbers each time, `rng("shuffle")` takes the seed from the clock.

### 2 · Rolling a die

```matlab
rng(1)
d = randi(6, 1, 10)
sixes = sum(d == 6)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-2.json","config":{"etiqueta":"randi · counting with a mask","idea":"randi(6, 1, 10) gives ten integers from 1 to 6, like ten rolls of a die. d == 6 marks the sixes, and sum counts them.","titulo":"Ten rolls"}}
```

`randi(6, 1, 10)` gives a row of ten integers between 1 and 6, all equally likely: ten rolls of a die. We got `3 5 1 2 1 1 2 3 3 4`.

You don't need a loop to count the sixes: `d == 6` is a mask, as in the chapter *Indices, masks and find*, and `sum` counts its ones. Here there isn't a **single** six: `sixes` is 0. With ten rolls, that says nothing about the die; we expected one or two, and getting none happens in about one out of every six rounds of ten rolls.

### 3 · Six thousand rolls

```matlab
rng(2)
d = randi(6, 1, 6000);
counts = histcounts(d, 0.5:1:6.5)
histogram(d, 0.5:1:6.5)
proportion = counts / 6000
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-3.json","config":{"etiqueta":"histcounts · histogram","idea":"With 6000 rolls, each face comes up about a thousand times, but none of them exactly a thousand. histcounts gives the counts; histogram draws them.","titulo":"The law of large numbers"}}
```

`histcounts` counts how many rolls fall in each interval, without drawing anything, and `histogram` draws the same thing. The counts are `1013 1039 1031 974 965 978`: all close to a thousand, none exactly a thousand.

Divided by 6000, they are the **relative frequencies**: `0.1688 0.1732 0.1718 0.1623 0.1608 0.1630`. All of them are around 1/6 = 0.1667. With more rolls they would get closer.

### 4 · The average settles down

```matlab
rng(3)
n = 2000;
d = randi(6, 1, n);
average = cumsum(d) ./ (1:n);
plot(average)
yline(3.5, "--")
final = average(end)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-4.json","config":{"etiqueta":"cumsum · yline","idea":"cumsum adds up the rolls one by one: box k is the sum of the first k. Divided by k, it is the average after k rolls. At first it jumps around; then it stays close to 3.5.","titulo":"The average after each roll"}}
```

`cumsum(d)` is the **cumulative sum**: its box k is the sum of the first k rolls. Divided, box by box, by `1:n`, it gives the average after each roll, without a loop.

The figure tells the whole story. At first, the average jumps around: after one roll, it is whatever came up. Then it settles down and stays right next to the dashed line, 3.5, the theoretical average of a die: (1 + 2 + 3 + 4 + 5 + 6) / 6. After 2000 rolls, it is 3.5290.

### 5 · Calculating π by throwing points

:::{tip} Predict
We throw points at random into a square of side 1. What fraction will fall inside the quarter circle of radius 1?
:::

```matlab
rng(4)
n = 3000;
x = rand(n, 1);
y = rand(n, 1);
inside = x.^2 + y.^2 <= 1;
scatter(x(inside), y(inside), 6, "filled")
hold on
scatter(x(~inside), y(~inside), 6, "filled")
axis equal
piApprox = 4 * mean(inside)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-5.json","config":{"etiqueta":"Monte Carlo · mask","idea":"Each point (x, y) falls inside the quarter circle if x² + y² ≤ 1. The proportion of points inside gets close to the area, π/4; four times that proportion gets close to π.","titulo":"The Monte Carlo method"}}
```

The quarter circle takes up π/4 of the square, 78.5%. So the proportion of points that fall inside gets close to π/4, and four times that proportion gets close to π.

`inside` is a mask with 3000 boxes: 1 if the point satisfies x² + y² ≤ 1. Its average is the proportion. With 3000 points you get `piApprox` = 3.1227. This is the **Monte Carlo method**: calculating a number with the help of chance. It is used when the exact calculation is impossible, from integrals in many dimensions to the risk of an investment portfolio.

### 6 · The bell curve

```matlab
rng(5)
z = randn(1, 10000);
m = mean(z)
s = std(z)
histogram(z, "Normalization", "pdf")
hold on
t = linspace(-4, 4, 200);
plot(t, exp(-t.^2 / 2) / sqrt(2*pi), "LineWidth", 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-6.json","config":{"etiqueta":"randn · std · Normalization","idea":"randn gives numbers from the standard normal: mean 0, standard deviation 1. The histogram, scaled so that its area is 1, follows the bell curve closely.","titulo":"Ten thousand normal numbers"}}
```

`randn` gives numbers from the **standard normal distribution**: most of them close to 0, few far away, and almost none beyond 3 or −3. Its theoretical mean is 0 and its standard deviation is 1. With ten thousand numbers you get `m` = 0.0063 and `s` = 1.0003.

`"Normalization", "pdf"` changes the height of the bars: it is no longer the count for each interval but the **density**, so that the total area of the bars is 1. That way you can compare the histogram with the bell curve, e^(−t²/2)/√(2π), which is drawn on top. They match closely.

::::{div}
:class: afondo
### 7 · The birthday problem

In a class of 23 people, what is the probability that two of them have the same birthday? It seems low, because the year has 365 days. The simulation says otherwise.

```matlab
rng(6)
birthdays = randi(365, 23, 2000);
sorted = sort(birthdays);
shared = any(diff(sorted) == 0);
simulated = mean(shared)
exact = 1 - prod((365:-1:343) / 365)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probability-7.json","config":{"etiqueta":"in depth · vectorized simulation","idea":"Each column of birthdays is a class of 23 people: 2000 classes at once. sort sorts each column; diff == 0 marks two equal dates in a row; any tells you whether there are any in the column.","titulo":"Two thousand classes at once"}}
```

Each **column** of `birthdays` is a class: 23 random birthdays. There are 2000 columns, so these are 2000 classes simulated at once, without a loop. It works like this:

- `sort` sorts each column, and two equal dates end up next to each other;
- `diff` subtracts each date from the next one, and a 0 is a repeated date;
- `any` looks at each column, and gives 1 if any of those differences is 0.

The average of `shared` is the proportion of classes with a shared birthday: 0.4995, about half. The exact calculation multiplies out the probability that they are all different, 365/365 · 364/365 · … · 343/365, and subtracts it from 1: 0.5073. **More than half**, with only 23 people. The simulation comes in a little below: with 2000 classes, an error of 1% is normal. Intuition fails because you are comparing every possible pair, not one person with the others: with 23 people there are 253 pairs.
::::

:::{admonition} The same idea in three languages
:class: seealso
Random numbers:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Set the seed | `rng(42)` | `g = np.random.default_rng(42)` | `Random.seed!(42)` |
| Decimals between 0 and 1 | `rand(1, 3)` | `g.random(3)` | `rand(3)` |
| Integers from 1 to 6 | `randi(6, 1, 10)` | `g.integers(1, 7, 10)` | `rand(1:6, 10)` |
| Normal | `randn(1, 5)` | `g.standard_normal(5)` | `randn(5)` |
| Default generator | Mersenne Twister | PCG64 | Xoshiro256++ |

The same seed doesn't give the same numbers in all three: each language uses its own generator. There is one curious exception: NumPy's old style, `np.random.seed(42)` and `np.random.rand(3)`, also uses the Mersenne Twister and gives the same three numbers as MATLAB: 0.3745, 0.9507 and 0.7320. In Python, `default_rng` creates a **generator** of its own, and the numbers come from it; in Julia, `Random.seed!` needs `using Random` first.
:::

## Connections

- Counting with `sum` and `mean` on a mask is what you did in the chapter *Indices, masks and find*.
- `histogram`, `scatter`, `plot` and `hold on` are the ones in the chapter *Plots*.
- The birthday simulation does 2000 experiments with operations on whole matrices: that is *Vectorizing*, in Part IV.
- The seed is what makes the traces in this book come out the same every time GitHub calculates them again.

## What is still missing

How many people does it take for the birthday probability to go past 50%? Exercise 7 finds out by trying, number by number: 22, 23… It works because there are only a few. But many questions ask for a number that you can't find by trying one value at a time. Where does a curve cross the axis? Where is the minimum of a cost? These are equations that nobody can solve by isolating the unknown. MATLAB has tools for searching for those solutions. That is the next chapter, *Equations and optimization*.

## Exercises

1. **A coin.** With `rng(1)`, `c = randi([0 1], 1, 100)` is a hundred tosses: 1 is heads. How many heads do you get?

2. **Trace by hand.** After `rng(5); a = rand; rng(5); b = rand;`, what is `a == b`? What if you remove the second `rng(5)`?

3. **Two dice.** Simulate 10,000 rolls of two dice and add up each pair. Which sum comes up the most? How often, compared with 6/36?

4. **Shuffling.** What does `randperm(5)` give? Can it repeat a number?

5. **Another interval.** How do you get random numbers between 2 and 5, all equally likely? What will their average be?

6. **How many numbers?** How many numbers does `rand(3)` give? What about `rand(1, 3)`?

::::{div}
:class: afondo
7. **Fifty people.** Calculate the exact probability of a shared birthday in a class of 50. And how many people does it take to go past 50%?

8. **The Monte Carlo error.** Repeat the estimate of π with 100, 10,000 and 1,000,000 points (with `rng(4)` before each one). How does the error go down?
::::

## Answers

1. You get 49 heads: `sum(c)`. Close to 50, but not exactly 50.

2. `a == b` is 1 (true): with the same seed, the first `rand` gives the same number. Without the second `rng(5)`, `b` is the **next** number in the sequence, and `a == b` is 0.

3. ```matlab
   rng(7)
   s = randi(6, 1, 10000) + randi(6, 1, 10000);
   counts = histcounts(s, 1.5:1:12.5);
   [most, k] = max(counts)
   ```
   The most frequent sum is 7: it comes up 1687 times out of 10,000, a frequency of 0.1687, close to 6/36 = 0.1667. There are six pairs that add up to 7, more than for any other sum.

4. A random ordering of the numbers from 1 to 5: with `rng(1)`, `3 5 4 1 2`. It never repeats one: it is a **permutation**, like shuffling five cards.

5. `2 + 3 * rand(1, n)`: `rand` gives numbers between 0 and 1; times 3, between 0 and 3; plus 2, between 2 and 5. The theoretical average is the midpoint, 3.5.

6. `rand(3)` gives a 3 × 3 matrix: **nine** numbers. For three, you have to write `rand(1, 3)`. It is the same rule as for `zeros(3)` and `ones(3)`.

::::{div}
:class: afondo
7. `1 - prod((365:-1:316) / 365)` gives 0.9704 for 50 people. It goes past 50% with 23: with 22 it is 0.4757, and with 23, 0.5073.

8. With 100 points the error is 0.14 (you get 3.0000); with 10,000 it is 0.0032 (3.1448), and with 1,000,000 it is 0.0014 (3.1430). On average, when you multiply the number of points by 100, the error is divided by 10: it goes down like 1/√n. But each estimate is a single run, and luck plays a part: from 100 to 10,000 the error was divided by 44, and from 10,000 to 1,000,000, only by 2.3. To gain one decimal place, on average, you have to throw a hundred times as many points.
::::
