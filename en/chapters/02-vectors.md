---
title: Vectors and the colon operator
subtitle: Many values under a single name
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A teacher writes down a student's exam grades: 6.5, 8, 5 and 9.5. (They run from zero to ten, as in Spain, and five is a passing grade.) In her notebook she writes them in a row, one after another. She doesn't give each one a name: they are “Lucía's grades”, and when she wants the second one, she counts.

## The question

How do you store many values under a single name, so you can handle them together? And how do you get to a particular one?

## The idea

MATLAB stores many values together in a **vector**: a row of boxes, all of the same class, numbered **from 1**. You write it in square brackets, with the values separated by spaces or commas: `grades = [6.5 8 5 9.5]`. To read a box, you put its number in **parentheses**: `grades(2)` is the second grade, 8. And `end` inside the parentheses means “the last one”.

This isn't a special case: it is what MATLAB always does. In the previous chapter, a single number was a 1×1 matrix. A vector of four grades is a 1×4 matrix: one row and four columns.

And the advantage of having them together is that operations work **on all of them at once**. `grades + 0.5` adds half a point to each grade and gives another vector. There is no need to go box by box.

:::{important} Parentheses, not square brackets
Square brackets **build** a vector: `[6.5 8 5 9.5]`. Parentheses **read** a box: `grades(2)`. If you come from Python or C, be careful: there, boxes are read with square brackets and counted from 0.
:::

## Building it

### 1 · Creating a vector and looking inside

:::{tip} Predict
`grades` has four boxes. What do you think will happen on the last line, when we ask for the fifth?
:::

```matlab
grades = [6.5 8 5 9.5]
grades(2)
grades(end)
n = numel(grades)
s = size(grades)
column = [6.5; 8; 5]
grades(5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectors-1.json","config":{"etiqueta":"vector · indices","idea":"Each box has its number, starting from 1. end is the last one. A semicolon inside the square brackets starts a new row: that is how you make a column vector. And a box that doesn't exist can't be read.","titulo":"One name, many boxes"}}
```

`grades(2)` gives `8` and `grades(end)` gives `9.5000`. `numel` counts the elements: 4. And `size` gives the size as a vector of two numbers, rows and columns: `[1 4]`.

Look at `column`. Inside the square brackets, a space separates boxes in the same row, and a **semicolon starts a new row**. That is why `[6.5; 8; 5]` is a **column** vector, of size 3×1. Rows and columns are not the same thing in MATLAB, and you will notice as soon as you multiply.

The last line is an error. `grades` has no fifth box, and MATLAB stops: *Index exceeds the number of array elements. Index must not exceed 4.* The message even tells you which box is the last valid one.

### 2 · Working with all of them at once

With a vector and a number, operations go box by box: `grades + 0.5` adds half a point to each grade and `grades * 2` doubles them all. With **two vectors** you have to be more careful, because `*` is the **matrix** product of linear algebra, not the box-by-box one. To multiply box by box, you put a dot in front: `.*`. The same goes for division, `./`, and powers, `.^`.

:::{tip} Predict
The final grade gives each exam its own weight. Will the last line, `grades * weights`, work?
:::

```matlab
grades = [6.5 8 5 9.5];
raised = grades + 0.5
doubled = grades * 2
weights = [0.2 0.2 0.3 0.3];
weighted = grades .* weights
final = sum(weighted)
passed = grades >= 5
total = grades * weights
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectors-2.json","config":{"etiqueta":"operations · .* · comparisons","idea":"With a number, each operation goes box by box. With two vectors, .* multiplies box by box; * is the matrix product, and two 1×4 rows can't be multiplied that way. A comparison gives a vector of 1s and 0s.","titulo":"All of them at once"}}
```

`weighted` is each grade times its weight, and `sum` adds them up: the final grade is `7.2500`. `grades >= 5` compares each grade with 5 and gives a `logical` vector: a 1 where it is true and a 0 where it isn't. Here, they are all passing grades.

The last line shows the most typical error in MATLAB. `*` wants to multiply matrices: the number of columns in the first one (4) has to match the number of rows in the second (1). They don't match, and MATLAB explains it, and even suggests the fix: *To operate on each element of the matrix individually, use TIMES (.\*) for elementwise multiplication.*

There are functions that reduce a whole vector to one number: `sum`, `mean`, `max`, `min` and `prod`. `mean(grades)` gives `7.2500`, the average without weights, and `max(grades)` gives `9.5000`.

### 3 · The colon operator

To write consecutive numbers, there is no need to type them one by one. `1:5` is the vector `[1 2 3 4 5]`. With three numbers, the one in the middle is the step: `start:step:stop`.

```matlab
a = 1:5
b = 0:0.5:2
c = 5:-1:1
d = 1:0
e = linspace(0, 1, 5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectors-3.json","config":{"etiqueta":"start:step:stop · linspace","idea":"a:b goes from a to b in steps of one; a:p:b goes in steps of p. If there is no way to get there, the vector is empty, 1×0. linspace(a, b, n) gives n evenly spaced numbers, including both ends.","titulo":"The colon"}}
```

`b` goes from 0 to 2 in steps of one half, and `c` counts backward because the step is negative. `d` is an edge case: you can't get from 1 to 0 by going up, so the vector is **empty**, of size 1×0. It isn't an error.

`linspace(0, 1, 5)` does the opposite of the colon: instead of the step, you tell it **how many** numbers you want, and it spaces them evenly between the two ends, which are included. It is what you use to plot a function: a hundred points between 0 and 2π.

### 4 · Making a vector grow and shrink

A MATLAB vector doesn't have a fixed size. If you assign to a box that doesn't exist, the vector grows until it has it.

:::{tip} Predict
`grades` will have four boxes when `grades(7) = 10` runs. What do you think there will be in boxes 5 and 6?
:::

```matlab
grades = [6.5 8 5];
grades(end + 1) = 9.5
grades(7) = 10
grades(2) = []
grades = [grades 4]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectors-4.json","config":{"etiqueta":"grow · delete · join","idea":"Assigning past the end makes the vector grow, and whatever is left in between is filled with zeros. Assigning [] deletes boxes. And vectors are joined inside square brackets.","titulo":"A vector that grows"}}
```

`grades(end + 1) = 9.5` is the way to add at the end: the box after the last one. `grades(7) = 10` jumps farther ahead, and MATLAB fills boxes 5 and 6 with **zeros**. It is convenient, but also a source of silent errors: if you get the number wrong, nobody warns you.

To delete, you assign the empty vector: `grades(2) = []` removes the second box, and the ones after it move up one position. And you can join vectors inside square brackets: `[grades 4]` is `grades` with a 4 at the end.

### 5 · Two names, two vectors

:::{tip} Predict
First we write `b = a`, and then we change `b(1)`. Does `a` change too?
:::

```matlab
a = [1 2 3];
b = a;
b(1) = 100;
a
b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectors-5.json","config":{"etiqueta":"assignment · copy","idea":"b = a gives b a copy of a. Changing b doesn't touch a: each variable has its own values.","titulo":"b = a makes a copy"}}
```

`a` is still `[1 2 3]`. In MATLAB, `b = a` gives `b` a **copy** of `a`, and each one goes its own way. It seems natural, but not every language works like that. In Python with NumPy, and also in Julia, `b = a` gives **the same** vector a second name, and changing `b(1)` would also change `a`. MATLAB works with **values**: what you store in a variable belongs to that variable.

::::{div}
:class: afondo
### 6 · Copying without copying, and implicit expansion

If every `b = a` copied the vector, working with vectors of millions of numbers would be terribly slow. MATLAB has a trick, which its documentation calls **copy-on-write**: `b = a` doesn't copy anything, it just points `b` to the same data as `a`. The actual copy is made at the last moment, when one of the two variables is modified, as in `b(1) = 100`. If neither is ever modified, nothing is ever copied. To you, it behaves like a copy; in memory, you only pay for one when it's needed. You will see it in detail in the chapter *Copy-on-write*.

Making a vector grow box by box has a similar cost: each time it grows, MATLAB may have to find it a bigger place in memory and move everything it already had. If you know how many boxes you are going to need, it is better to create it all at once with `zeros(1, n)`, all zeros, and fill it in afterward. This is called **preallocation**, and you will see it in the chapter *Vectorizing*.

And one last rule, which MATLAB has had since version R2016b: **implicit expansion**. Box-by-box operations (`+`, `-`, `.*`, `./`, `.^`, comparisons…) accept two different sizes if they are **compatible**: in each dimension, either the two have the same size or one of them has size 1. A number (1×1) is compatible with everything; that is why `grades + 0.5` works. And a 1×3 row is compatible with a 2×1 column, and the operation gives a 2×3 matrix:

```matlab
row = [1 2 3];
column = [10; 20];
sums = row + column
all_zeros = zeros(1, 4)
all_ones = ones(2, 3)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectors-6.json","config":{"etiqueta":"in depth · implicit expansion","idea":"The row is repeated downward and the column to the right until both are 2×3, and then they are added box by box. zeros and ones create matrices of whatever size you say.","titulo":"A row plus a column"}}
```

Each box of `sums` adds the value from its column in `row` and the value from its row in `column`: `sums(2, 3)` is 3 + 20 = 23. It is extremely powerful for building tables without loops, and also a danger: if you add a row and a column by mistake, MATLAB doesn't give you an error: it gives you a matrix you weren't expecting.
::::

:::{admonition} The same idea in three languages
:class: seealso
A vector of grades:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Create | `grades = [6.5 8 5 9.5]` | `grades = np.array([6.5, 8, 5, 9.5])` | `grades = [6.5, 8, 5, 9.5]` |
| First box | `grades(1)` | `grades[0]` | `grades[1]` |
| Last box | `grades(end)` | `grades[-1]` | `grades[end]` |
| From 1 to 5 | `1:5` | `np.arange(1, 6)` | `1:5` |
| Half a point to each one | `grades + 0.5` | `grades + 0.5` | `grades .+ 0.5` |
| After `b = a` and `b(1) = 100`, does `a` change? | no: `b` is a copy | yes: it's the same vector | yes: it's the same vector |

MATLAB and Julia count from 1 and Python from 0. And the last row is the fundamental difference: MATLAB works with values, and the other two with references to one and the same vector.
:::

## Connections

- The `logical` vectors from comparisons, like `grades >= 5`, will be used in the next chapter to **filter**: to keep only the boxes that meet a condition.
- The difference between `*` and `.*` is the dividing line between linear algebra and box-by-box calculation. It will come back in the chapter on matrices and in the one on linear algebra.
- The `:` operator will appear in all the `for` loops in the book: `for k = 1:10` goes through the numbers from 1 to 10.

## What is still missing

You can now read a box if you know its number. But often the question is a different one: which grades are passing? Where is the highest grade? How many are below 5? For that you need to choose boxes **by what they contain**, not by their number. That is the topic of the next chapter, [Indices, masks and find](03-indices-and-masks.md).

## Exercises

1. **Reading boxes.** With `t = [12 15 9 20 18]`, what do `t(3)`, `t(end)`, `t(end - 1)` and `numel(t)` give?

2. **Rows and columns.** What size are `[1 2 3]`, `[1; 2; 3]`, `[1, 2, 3]` and `5`? Check it with `size`.

3. **The colon.** Use `:` to write the vectors `[2 4 6 8 10]`, `[10 7 4 1]` and `[0 0.25 0.5 0.75 1]`. Which of the three would be better written with `linspace`?

4. **Box by box.** With `x = [1 2 3]`, what do `x .^ 2`, `x * 2`, `x .* x` and `x * x` give? One of the four is an error: which one, and why?

5. **Trace by hand.** What does `v` look like after each line?

   ```matlab
   v = [5 6 7];
   v(5) = 9;
   v(1) = [];
   v = [0 v];
   ```

6. **The class average.** Store the grades `7 4.5 8 3 6.5 9` in a vector and calculate, with MATLAB functions, the average, the highest grade, the lowest one and how many grades there are.

::::{div}
:class: afondo
7. **Implicit expansion.** What size is `(1:3)' * 10 + (1:4)`? Predict the value in row 2, column 3, and check it.

8. **Sizes that don't fit.** What happens with `[1 2 3] + [1 2]`? What about `[1 2 3] + [1; 2]`? Explain the difference using the rule of compatible sizes.
::::

## Answers

1. `9`, `18`, `20` and `5`.
2. `[1 2 3]` and `[1, 2, 3]` are the same row vector, 1×3: the comma and the space separate boxes in the same row. `[1; 2; 3]` is a column vector, 3×1. And `5` is 1×1.
3. `2:2:10`, `10:-3:1` and `0:0.25:1`. The third is better written as `linspace(0, 1, 5)`: you say how many numbers you want and you don't have to calculate the step.
4. `x .^ 2` gives `[1 4 9]`, `x * 2` gives `[2 4 6]` and `x .* x` gives `[1 4 9]`. `x * x` is an error: it is the matrix product of a 1×3 row and another 1×3 row, and the number of columns in the first (3) doesn't match the number of rows in the second (1).
5. `[5 6 7]`, then `[5 6 7 0 9]` (box 4 is filled with a zero), then `[6 7 0 9]` and finally `[0 6 7 0 9]`.
6. With `grades = [7 4.5 8 3 6.5 9]`: `mean(grades)` gives `6.3333`, `max(grades)` gives `9`, `min(grades)` gives `3` and `numel(grades)` gives `6`.

::::{div}
:class: afondo
7. `(1:3)'` is a 3×1 column and `(1:4)` a 1×4 row, so the result is a 3×4 matrix. Box (2, 3) is 2 · 10 + 3 = `23`.
8. `[1 2 3] + [1 2]` is an error, *Arrays have incompatible sizes for this operation*: both are rows, and in the second dimension their sizes are 3 and 2: they don't match, and neither of them is 1. `[1 2 3] + [1; 2]` does work: a 1×3 row and a 2×1 column are compatible, and the result is a 2×3 matrix, `[2 3 4; 3 4 5]`.
::::
