---
title: Equations and optimization
subtitle: Searching for the number that meets a condition
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

What number multiplied by itself gives 2? The answer is √2, and the calculator gives it to you. But what number is equal to its own cosine? There is no key for that, and no formula: you can't isolate `x` in `cos(x) = x`.

Many engineering questions are like this. What radius should a one-liter can have to use the least amount of sheet metal? At what temperature does a circuit settle? You can't isolate the unknown: you **search** for it. MATLAB has functions that search, and this chapter uses the ones in base MATLAB: `fzero`, `fminbnd`, `fminsearch` and `roots`.

## The question

How does MATLAB find the number that satisfies an equation you can't solve by hand? And how does it find the number that makes some quantity as small as possible?

## The idea

Any equation can be written as `f(x) = 0`: `cos(x) = x` is the same as `cos(x) − x = 0`. Solving it means finding a **zero** of `f`, a point where its graph crosses the horizontal axis. And looking for a minimum means finding the lowest point of the graph.

To pass the function to `fzero` or `fminbnd`, you need to store it in a variable. That is an **anonymous function**:

```
f = @(x) cos(x) - x
```

`@(x)` says that the function receives a number, `x`, and what follows is what it returns. `f` doesn't calculate anything when it is created: it stores the formula, and calculates it each time you call it, `f(0.5)`, or each time `fzero` tries it.

:::{important} Searching is trying things methodically
`fzero` and `fminbnd` don't isolate anything: they try values of `x`, look at the value of `f`, and choose the next value more and more precisely, until the error is smaller than a tolerance. That is why the result is an approximate number, with about 15 good digits for `fzero` and far fewer for `fminbnd`, and that is why you have to give them a starting point or an interval to search in.
:::

## Building it

### 1 · A function you can store

:::{tip} Predict
`f` stores the formula x² − 2. What will `f(3)` return? What about `f([1 2 3])`?
:::

```matlab
f = @(x) x.^2 - 2;
y = f(3)
v = f([1 2 3])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-1.json","config":{"etiqueta":"@(x) · anonymous function","idea":"f stores the formula x.^2 - 2, without calculating anything. Each call calculates it with the x you give it: with a number, it gives a number; with a vector, one per box.","titulo":"Storing a formula"}}
```

`f` is of class `function_handle`: it doesn't store a number, it stores a **formula**. `f(3)` calculates it with `x = 3`: 9 − 2 = 7.

`f([1 2 3])` calculates it with a vector, and since the formula uses `.^`, element by element, it gives one result per box: `[-1 2 7]`. That is why anonymous functions are written with `.^`, `.*` and `./`: that way they work just as well for a number as for a whole vector, which is what `plot` and `fplot` need.

### 2 · A zero: fzero

```matlab
f = @(x) x.^2 - 2;
r = fzero(f, 1)
check = f(r)
r2 = fzero(f, -1)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-2.json","config":{"etiqueta":"fzero","idea":"fzero searches for an x where f is 0, starting near the number you give it. From 1 it finds √2; from −1, −√2: each starting point leads to its own zero.","titulo":"Searching for where f is 0"}}
```

`fzero(f, 1)` searches for a zero of `f` starting near 1, and finds 1.4142, which is √2: the same number, digit by digit, that `sqrt(2)` gives. Even so, `f(r)` doesn't give 0, but 4.4409e-16. √2 has infinitely many digits and a `double` stores about 16, so no `double` squared gives exactly 2. The zero it finds is the best possible one, but it isn't exact.

x² − 2 has **two** zeros, √2 and −√2. From −1, `fzero` finds the other one. This is the first lesson about searching: the starting point decides what you find.

### 3 · What you can't solve by hand

```matlab
g = @(x) cos(x) - x;
fplot(g, [0 2])
yline(0)
r = fzero(g, [0 1])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-3.json","config":{"etiqueta":"fplot · fzero with an interval","idea":"The graph of cos(x) − x crosses the axis once, between 0 and 1. With an interval, fzero searches inside it; it needs the function to change sign between the two ends.","titulo":"The number equal to its cosine"}}
```

`fplot` draws an anonymous function over an interval; it chooses the points itself. The graph crosses the horizontal axis once, a little before 0.75.

With an interval, `[0 1]`, `fzero` searches inside it, and it is safer than with a single point: at 0 the function is 1 and at 1 it is cos(1) − 1 < 0. It has changed sign, so there must be a zero somewhere in between. The number equal to its cosine is 0.7391.

### 4 · Polynomials: roots

```matlab
p = [1 0 -2 -1];
r = roots(p)
check = polyval(p, r)
p2 = poly(r)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-4.json","config":{"etiqueta":"roots · polyval · poly","idea":"A polynomial is stored as the vector of its coefficients, from the highest degree to the lowest. roots gives all its roots at once, polyval evaluates it, and poly gets the coefficients back from the roots.","titulo":"All the roots at once"}}
```

In MATLAB, a polynomial is the vector of its coefficients, from the highest degree to the lowest: `[1 0 -2 -1]` is x³ − 2x − 1. You have to put in the 0 for the missing term, the x² one.

With polynomials there is no need to search: `roots` gives **all** the roots at once, with no starting point. Here they are 1.6180, −1 and −0.6180: the golden ratio and its partner, because x³ − 2x − 1 = (x + 1)(x² − x − 1). `polyval` evaluates the polynomial at the three of them and gives zeros, or almost. And `poly` makes the trip back, from the roots to the coefficients: `[1 7.7716e-16 -2.0000 -1]`. Where the 0 was, there is a tiny number: the rounding in the roots carries over to the coefficients.

### 5 · A minimum: fminbnd

:::{tip} Predict
A one-liter can, 1000 cm³, can be tall and narrow or short and wide. Which one uses less metal? How do you think its height and its radius will be related?
:::

```matlab
A = @(r) 2*pi*r.^2 + 2000 ./ r;
fplot(A, [2 12])
[r, Amin] = fminbnd(A, 2, 12)
h = 1000 / (pi * r^2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-5.json","config":{"etiqueta":"fminbnd · optimizing","idea":"A(r) is the metal in a one-liter can: the top and the bottom plus the side. fminbnd searches for the radius that makes it smallest between 2 and 12 cm. The height you get is twice the radius.","titulo":"The can that uses the least metal"}}
```

The metal in a can is the area of the top and the bottom, 2πr², plus the area of the side, 2πrh. With one liter, the height is h = 1000/(πr²), and the side comes to 2000/r. That is `A(r)`.

The graph is U-shaped: with a small radius, the can is very tall and the side shoots up; with a large one, the top and the bottom grow. `fminbnd` searches for the minimum between 2 and 12 cm: r = 5.4193 cm, with 553.58 cm² of metal. And the height is 10.8385 cm, **twice the radius**: the best can is as tall as it is wide. Soda cans aren't, because the metal of the top and the bottom is thicker and more expensive.

### 6 · Several variables: fminsearch

```matlab
f = @(v) (1 - v(1)).^2 + 100 * (v(2) - v(1).^2).^2;
f([0 0])
[v, fv] = fminsearch(f, [-1 2])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-6.json","config":{"etiqueta":"fminsearch · several variables","idea":"With several variables, the function receives a vector: v(1) is x and v(2) is y. fminsearch starts at (−1, 2) and reaches the minimum, (1, 1), where the function is 0.","titulo":"Banana valley"}}
```

With two variables, the function receives a **vector**, `v`, and uses `v(1)` and `v(2)`. This is the Rosenbrock function, a classic test for optimization methods: its minimum is at (1, 1), at the bottom of a long, curved, banana-shaped valley, where it is easy to get lost.

`fminsearch` starts at (−1, 2), tries points around it and keeps moving to where the function is lower. It gets to `[1.0000 1.0000]`, with a value of almost 0. It doesn't use derivatives, only values of the function: that is why it works with any formula, even though it is slow.

::::{div}
:class: afondo
### 7 · How the search works: bisection

How does `fzero` find a zero? The simplest method that always works is **bisection**. If `f` changes sign over an interval, you look at the midpoint and keep the half where it still changes sign. On each pass, the interval is cut in half.

```matlab
f = @(x) x.^2 - 2;
a = 1;
b = 2;
while b - a > 0.01
    m = (a + b) / 2;
    if f(a) * f(m) <= 0
        b = m;
    else
        a = m;
    end
end
root = (a + b) / 2
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-equations-7.json","config":{"columnas":["a","b","m"],"etiqueta":"in depth · bisection","fila_en":4,"idea":"On each pass, m is the midpoint. If f changes sign between a and m, the zero is in the left half, and b becomes m; if not, it is in the right half, and a becomes m. The interval is cut in half.","titulo":"Cutting the interval in half"}}
```

The trace table shows how the interval closes in on √2 = 1.41421…: each pass cuts it in half. After 7 passes it is 1/128 long, less than 0.01, and the midpoint, 1.4180, already has two good decimal places.

To reach 10⁻¹⁰ it would take 34 passes, because 2³⁴ is more than ten billion. `fzero`, with the same interval `[1 2]`, reaches 16 digits in 7 passes and 9 evaluations of the function: its fourth output tells you so. Call `[x, fx, flag, info] = fzero(f, [1 2])` and look at `info.iterations` and `info.funcCount`. Its secret is in `info.algorithm`: *bisection, interpolation*. It combines bisection, which never fails, with **interpolation**, which uses the shape of the curve to jump much closer to the zero (it is Dekker's algorithm, with Brent's improvements). Bisection is the safety net; interpolation provides the speed.
::::

:::{admonition} The same idea in three languages
:class: seealso
Zeros and minimums:

| | MATLAB | Python (SciPy) | Julia |
|---|---|---|---|
| Anonymous function | `@(x) x.^2 - 2` | `lambda x: x**2 - 2` | `x -> x^2 - 2` |
| Zero in an interval | `fzero(f, [0 1])` | `brentq(f, 0, 1)` | `find_zero(f, (0, 1))` (Roots.jl) |
| Roots of a polynomial | `roots([1 0 -2 -1])` | `np.roots([1, 0, -2, -1])` | `roots(Polynomial([-1, -2, 0, 1]))` (Polynomials.jl) |
| Minimum in an interval | `fminbnd(f, 2, 12)` | `minimize_scalar(f, bounds=(2, 12))` | `optimize(f, 2, 12)` (Optim.jl) |
| Minimum without derivatives | `fminsearch(f, [-1 2])` | `minimize(f, [-1, 2], method="Nelder-Mead")` | `optimize(f, [-1.0, 2.0])` (Optim.jl) |

In Python and in Julia, all this lives in packages: SciPy in Python, and Roots.jl, Polynomials.jl and Optim.jl in Julia. And watch out for Polynomials.jl: it writes the coefficients **in reverse order**, from the lowest degree to the highest.
:::

## Connections

- `fzero`, `fminbnd` and `fminsearch` receive **functions** as arguments. Anonymous functions, and what they store from their surroundings, are the topic of *Anonymous functions and scopes*, in Part IV.
- Bisection is a `while` with an `if` inside, like the ones in the chapter *Deciding and repeating*.
- A polynomial is a vector, and `polyval` evaluates it: in *Data, signals and Fourier*, `polyfit` will go the other way, from the data to the polynomial, by least squares, like the line in chapter 11.

## What is still missing

Here the unknown was always a **number**: a radius, a point where the function is 0. But many laws of physics give you a **rate of change**, not a number: how fast coffee cools down, the acceleration of a pendulum. The unknown is then a whole function, the temperature or the angle at every instant. These are differential equations, and MATLAB solves them with `ode45`. That is the next chapter, *Differential equations*.

## Exercises

1. **A logarithm without logarithms.** Solve eˣ = 3 with `fzero`. Compare the result with `log(3)`.

2. **Trace by hand.** With `f = @(x) 2*x + 1`, what does `f(f(1))` give?

3. **A polynomial of degree 2.** What does `roots([1 -5 6])` give? Check it with the quadratic formula.

4. **What's wrong?** `fzero(@(x) x.^2 + 1, 0)` doesn't find anything. Why? What does it return?

5. **The minimum of the sine.** Where does `sin(x)` have its minimum between 0 and 2π? Use `fminbnd`.

6. **What gets stored.** After `a = 2; f = @(x) a*x; a = 5;`, what does `f(3)` give: 6 or 15?

::::{div}
:class: afondo
7. **Two valleys.** `h = @(x) x.^4 - 3*x.^2 + x` has two minimums. Search for them with `fminsearch` starting at 2 and at −2. Which one is lower?

8. **Newton's method.** Repeat x = x − f(x)/f′(x) with f(x) = x² − 2, starting at 1. How many passes does it take to get √2 with 15 digits?
::::

## Answers

1. `fzero(@(x) exp(x) - 3, 1)` gives 1.0986, and it is exactly the same `double` as `log(3)`: subtracting one from the other gives 0.

2. `f(1)` is 3, and `f(3)` is 7.

3. `[3; 2]`, in a column. With the formula: x = (5 ± √(25 − 24)) / 2 = (5 ± 1) / 2, that is, 3 and 2.

4. x² + 1 is always positive: it has no real zero. `fzero` looks for a change of sign farther and farther away, doesn't find one, and gives up when the numbers go off to infinity: it prints *Exiting fzero: aborting search for an interval containing a sign change because NaN or Inf function value encountered during search*, says at which point it reached `Inf` (−1.7162e+154) and returns `NaN`. It isn't an error that stops the program: you have to look at the result.

5. `fminbnd(@sin, 0, 2*pi)` gives 4.7124, which is 3π/2. `@sin` is the short way to pass a function that already exists, without writing `@(x) sin(x)`.

6. **6**. An anonymous function copies the value `a` has at the moment it is created, 2, and stores it along with the formula. Changing `a` later doesn't affect it.

::::{div}
:class: afondo
7. From 2, `fminsearch` gets to x = 1.1309, where h is −1.0702. From −2, it gets to x = −1.3009, where h is −3.5139: that is the lowest point of all, the **global** minimum. The first one is a **local** minimum: the bottom of a valley, but not of the deepest one. No search method guarantees the global one; that is why you try from several points.

8. With f′(x) = 2x, each pass is `x = x - (x^2 - 2) / (2*x)`. From 1: 1.5; 1.416666…; 1.414215686…; 1.414213562374690, and on the fifth pass 1.414213562373095, which is `sqrt(2)` with all its digits: **5 passes**. The errors are 0.086, 0.0025, 2·10⁻⁶, 1.6·10⁻¹² and 0: the number of good digits roughly doubles on each pass, which is much faster than bisection, which gains one digit every three passes or so.
::::
