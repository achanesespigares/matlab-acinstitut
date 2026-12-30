---
title: Deciding and repeating
subtitle: if, switch, for and while
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A recipe isn't a list of steps that you always follow in the same way. It says “**if** the dough is too dry, add a little water”, “beat each egg **five times**” or “stir **until** it thickens”. It decides depending on what it finds, and it repeats.

## The question

How does a program do something different depending on the data? And how does it repeat some lines a number of times, or until a condition is met?

## The idea

Until now, MATLAB ran the lines one after another, from top to bottom, each one just once. **Control structures** change that path:

- `if` runs some lines **only if** a condition is met. With `elseif` and `else` you choose between several paths.
- `for` **repeats** some lines once for each value of a vector: `for k = 1:5` makes five passes, with `k` equal to 1, 2, 3, 4 and 5.
- `while` repeats **as long as** a condition is met, without knowing in advance how many passes it will make.

All of them close with `end`. What lies between the first line and its `end` is the **body**, and it is indented so that you can see what is inside. MATLAB doesn't care about the indentation, but whoever reads the program does.

:::{important} A condition is a 1 or a 0
`if grade >= 5` asks the same thing as the masks in the previous chapter, but about a single value. If it gives 1, the body runs; if it gives 0, it is skipped. The viewers show each condition in three stages: the expression, the expression with the values it has at that moment, and the result.
:::

## Building it

### 1 · Deciding with if

:::{tip} Predict
The grade is 7.5. How many conditions does MATLAB get to check before it decides?
:::

```matlab
grade = 7.5;
if grade >= 9
    result = 'excellent';
elseif grade >= 7
    result = 'good';
elseif grade >= 5
    result = 'pass';
else
    result = 'fail';
end
disp(result)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-1.json","config":{"etiqueta":"if · elseif · else","idea":"Conditions are checked from top to bottom. As soon as one is true, its branch runs and MATLAB doesn't look at the others. The else collects everything that hasn't met any of them.","titulo":"A single path"}}
```

MATLAB checks **two** conditions. The first, `grade >= 9`, is false, so it moves on to the next one. The second, `grade >= 7`, is true, so its branch runs and MATLAB jumps to the `end`. It doesn't even look at the third condition, although that would be true too: only **one** branch runs, the first one whose condition is met. That is why the order matters. If `grade >= 5` were at the top, a 7.5 would be just a “pass”.

The `else` is optional, and so are the `elseif`s. An `if` on its own, with its `end`, either runs its body or does nothing.

### 2 · Repeating with for

A `for` goes through a vector: on each pass, the `for` variable takes the next value and the body runs. It is the way to build up a result little by little, such as a sum.

```matlab
grades = [6.5 8 4 9.5 3];
total = 0;
for k = 1:numel(grades)
    total = total + grades(k);
end
average = total / numel(grades)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-2.json","config":{"columnas":["k","total"],"etiqueta":"for · running total","fila_en":3,"idea":"total starts at 0, and on each pass one grade is added to it. When the loop ends, it holds the sum of them all. The trace table has one row per pass.","titulo":"One pass for each grade"}}
```

`total` is a **running total**: it starts at 0, outside the loop, and on each pass grade number `k` is added to it. Look at the trace table: 6.5, 14.5, 18.5, 28 and 31. After the loop, the average is `6.2000`. It is the same as `mean(grades)`, and in MATLAB you would write it that way, in one line. But the running total is the idea behind `sum` and `mean`, and you will need it when there is no ready-made function for the calculation.

The `for` doesn't need box numbers. It can go through the **values** directly, and there can be an `if` inside the loop:

```matlab
num_passed = 0;
for n = [6.5 8 4 9.5 3]
    if n >= 5
        num_passed = num_passed + 1;
    end
end
num_passed
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-3.json","config":{"columnas":["n","num_passed"],"etiqueta":"for over values · if inside","fila_en":2,"idea":"n takes the values of the vector one by one. On each pass, the if decides whether it counts or not. The passes where the condition is false don't change num_passed.","titulo":"Counting with a loop"}}
```

Five passes, and in three of them the condition is true: `num_passed` ends up being `3`. It is what `sum(grades >= 5)` gave in the previous chapter, now box by box.

### 3 · Repeating with while

:::{tip} Predict
Savings of €1000 grow by 7% each year. How many years do they take to double: 7, 10, 11 or 14?
:::

```matlab
capital = 1000;
num_years = 0;
while capital < 2000
    capital = capital * 1.07;
    num_years = num_years + 1;
end
num_years
capital
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-4.json","config":{"columnas":["num_years","capital"],"etiqueta":"while · until","fila_en":3,"idea":"Before each pass, the while checks its condition. As long as the capital hasn't reached 2000, it makes another pass. When the condition is false, the loop ends.","titulo":"As long as it hasn't doubled"}}
```

It takes **11 years**: after the tenth, the capital is €1967.15, which isn't enough yet.

Look at how MATLAB writes the capital in the Command Window: `2.1049e+03`, which means 2.1049 · 10³, that is, 2104.9. In the `short` format, numbers from 1000 up that aren't whole are written like this, with powers of ten. It isn't an error or a loss of precision: what is stored is the complete number, with all its digits. To see it with two decimal places, like money, use `fprintf('%.2f\n', capital)`, which prints `2104.85`. The `while` checks the condition **before** each pass, so it checks it one more time than the number of passes it makes: the last time, the condition is false and the loop ends.

Watch out for a trap: if the body never makes the condition false, the loop never ends. If you forgot the line `capital = capital * 1.07`, the program would keep looping forever. In MATLAB you stop it with **Ctrl + C**.

### 4 · Leaving early: break and continue

Inside a loop, `break` **ends** it right then, and `continue` leaves the current pass unfinished and moves on to the **next** one.

```matlab
grades = [6.5 8 -1 4 9.5];
for k = 1:numel(grades)
    if grades(k) < 0
        disp('Invalid grade: stopping')
        break
    end
    fprintf('Exam %d: %.1f\n', k, grades(k))
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-5.json","config":{"etiqueta":"break","idea":"On pass 3 the grade is negative: the condition of the if is met, the message is printed and break ends the for. Exams 4 and 5 are never looked at.","titulo":"Stopping in time"}}
```

`fprintf` prints in the Command Window with a format: `%d` puts in an integer, `%.1f` a number with one decimal place, and `\n` starts a new line. You will use it a lot. On the third pass the −1 turns up, and `break` ends the loop: the 4 and the 9.5 never get printed. With `continue` instead of `break`, the program would skip only the −1 and go on to exam 4.

### 5 · Choosing between values: switch

When the decision depends on which value a variable has, `switch` is clearer than a chain of `elseif`s:

```matlab
day_name = 'Saturday';
switch day_name
    case {'Saturday', 'Sunday'}
        kind = 'weekend';
    otherwise
        kind = 'weekday';
end
kind
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-6.json","config":{"etiqueta":"switch · case · otherwise","idea":"switch compares the value with each case, from top to bottom, and runs the branch of the first one that matches. In curly braces, a case can accept several values. otherwise collects the rest.","titulo":"Depending on the value"}}
```

`day_name` matches one of the two values of the first `case`, so `kind` is `'weekend'`. The curly braces `{ }` allow several values in one `case`; you will see what curly braces are in the chapter *Cells and structures*. MATLAB's `switch` compares whole texts, so `'saturday'`, in lowercase, would go to `otherwise`. And, unlike in C, only the matching branch runs: there is no need for a `break` at the end of each `case`.

::::{div}
:class: afondo
### 6 · What MATLAB's for does internally

MATLAB's `for` doesn't work like C's. Before the first pass, MATLAB calculates the vector it is going to go through, just **once**, and on each pass it copies the next value into the variable. If you change the variable inside the body, the next pass writes over it:

```matlab
for k = 1:3
    k = 10;
end
k
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-deciding-and-repeating-7.json","config":{"etiqueta":"in depth · the for variable","idea":"Changing k inside the body doesn't change the passes: at the start of each one, the for gives it the next value of the vector again. After the loop, k keeps the last thing it was assigned.","titulo":"The for isn't fooled"}}
```

The three passes happen all the same, and `k` is 1, 2 and 3 at the start of each one. After the loop, `k` keeps the last value it received, the `10` from the body. That is why you can't make a `for` longer or shorter by changing its variable. For that, use `while`.

Other details of `for` and `if` worth knowing:

- If the vector is **empty**, like `1:0`, the `for` makes no passes at all, and the variable ends up empty: `[]`, of size 0×0.
- If the `for` goes through a **matrix**, each pass takes a whole **column**, not one box.
- The condition of an `if` or a `while` can be a vector, and then it is true only if **all** its boxes are: `if [1 1 0]` doesn't run its body. And an empty condition, `if []`, is false. To leave no room for doubt, use `all` or `any`.

In MATLAB, many loops can be replaced by operations on whole vectors: `sum(grades)` instead of the running total, `sum(grades >= 5)` instead of the counter. For years, people said that MATLAB loops were slow and had to be avoided. Since version R2015b, MATLAB compiles all the code into machine instructions as it runs it (this is called JIT, or *just-in-time*, compilation), and well-written loops are fast. Vector operations are still shorter and, very often, clearer. The chapter *Vectorizing* measures it.
::::

:::{admonition} The same idea in three languages
:class: seealso
Deciding and repeating:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Several branches | `if … elseif … else … end` | `if … elif … else:` | `if … elseif … else … end` |
| Not equal to | `~=` | `!=` | `!=` |
| From 1 to 5 | `for k = 1:5 … end` | `for k in range(1, 6):` | `for k in 1:5 … end` |
| As long as | `while c … end` | `while c:` | `while c … end` |
| Depending on the value | `switch … case … end` | `match … case …:` | there isn't one: use `if` and `elseif` |
| The body ends with | `end` | the indentation | `end` |

MATLAB and Julia are very similar: both close their blocks with `end`. In Python, the block is whatever is indented, and the indentation is required.
:::

## Connections

- Running totals and counters are the idea inside `sum`, `mean`, `max` and `nnz`. In the chapter *Vectorizing* you will compare the two styles.
- A `while` with a stopping condition is at the heart of numerical methods: the bisection method and Newton's method in the chapter *Equations and optimization* repeat until the error is small.
- `fprintf` will come back in the chapter on text, with all its formats.

## What is still missing

The programs in this chapter already do interesting things, but they are single-use. If you want to get the result for another grade, you have to change the first line and run everything again. How do you store a piece of a program under a name, to use it with different data each time? That is the next chapter, *Scripts and functions*.

## Exercises

1. **Even or odd.** Write an `if` that, given a number `n`, prints “even” or “odd”. Hint: `mod`.

2. **Trace by hand.** What does this program print?

   ```matlab
   x = 4;
   if x > 5
       disp('large')
   elseif x > 2
       disp('medium')
   elseif x > 0
       disp('small')
   end
   ```

3. **The 7 times table.** Write a `for` that prints the 7 times table, from 7 × 1 to 7 × 10, with `fprintf`.

4. **Counting backward.** How many passes does `for k = 10:-2:1` make, and what values does `k` take? What about `for k = 5:1`?

5. **The factorial.** Calculate 6! = 1 · 2 · 3 · 4 · 5 · 6 with a `for` and a running product that starts at 1. Check the result with `factorial(6)`.

6. **How many terms?** With a `while`, find out how many terms of the sum 1 + 2 + 3 + … it takes to go past 100.

::::{div}
:class: afondo
7. **A for over a matrix.** What values does `c` take in `for c = [1 2; 3 4] … end`? How many passes does it make?

8. **Conditions with vectors.** Does the body of `if [2 0 5]` run? What about `if any([2 0 5])`? And `if []`?
::::

## Answers

1. For example:

   ```matlab
   if mod(n, 2) == 0
       disp('even')
   else
       disp('odd')
   end
   ```

2. It prints `medium`. The first condition is false; the second is true, so MATLAB doesn't even look at the third.
3. For example:

   ```matlab
   for k = 1:10
       fprintf('7 x %d = %d\n', k, 7 * k)
   end
   ```

4. `10:-2:1` is `[10 8 6 4 2]`: five passes. `5:1` is empty, so the `for` makes no passes at all.
5. With `f = 1;` and `for k = 1:6, f = f * k; end`, `f` is `720`, the same as `factorial(6)`.
6. For example, with `s = 0; n = 0;` and `while s <= 100, n = n + 1; s = s + n; end`: it takes `14` terms, which add up to `105`. With 13, the sum is 91.

::::{div}
:class: afondo
7. Two passes, one per column: `c` is first `[1; 3]` and then `[2; 4]`, two column vectors.
8. The body of `if [2 0 5]` doesn't run, because not all the boxes are nonzero. The body of `if any([2 0 5])` does, because at least one is. And the body of `if []` doesn't run: an empty condition is false.
::::
