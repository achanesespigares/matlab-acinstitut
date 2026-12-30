---
title: Indices, masks and find
subtitle: Choosing boxes by their number or by what they contain
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

On a TV quiz show, the host doesn't say “contestants 2, 4 and 5 move on to the final”. The host says “everyone who scored more than 80 points moves on”. The list of finalists comes from a **condition**, not from numbers written down in advance. And if need be, other questions come later: who are they? How many are there? Who scored the most?

## The question

How do you choose the boxes of a vector by what they contain? And how do you find out where the ones that meet a condition are?

## The idea

What goes between the parentheses of `grades( )` doesn't have to be a single number. There can be **several**: `grades([1 3])` reads the first and the third, and `grades(2:4)` reads from the second to the fourth.

And there can be something more powerful: a **mask**, a `logical` vector of the same size as `grades`, with a 1 in the boxes you want and a 0 in the ones you don't. `grades >= 5` is exactly that: a 1 wherever the grade is a pass. So `grades(grades >= 5)` reads just the way it sounds: “the grades that are greater than or equal to 5”.

When what matters isn't the values but **where** they are, the `find` function turns the mask into box numbers: `find(grades < 5)` tells you which exams were failed.

:::{important} A mask is a question asked of every box
`grades >= 5` doesn't give one answer, but one per box: a vector of ones and zeros. You can store that vector, count its ones with `sum`, combine it with other conditions and use it to choose boxes.
:::

## Building it

### 1 · Several boxes at once

```matlab
grades = [6.5 8 4 9.5 3];
grades([1 3])
grades(2:4)
grades(end-1:end)
grades([5 1])
first_ones = grades(1:3)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-and-masks-1.json","config":{"etiqueta":"indices · several boxes","idea":"A vector of box numbers can go inside the parentheses. The result is another vector with those boxes, in the order you ask for them.","titulo":"Several boxes at once"}}
```

Each line gives a new vector with the boxes you asked for. `grades(end-1:end)` gives the last two, whatever the length of the vector. And you decide the order: `grades([5 1])` gives the fifth first and then the first. The original vector doesn't change: reading isn't modifying.

### 2 · Masks

:::{tip} Predict
`passed` is a mask of ones and zeros. What will `sum(passed)` give?
:::

```matlab
grades = [6.5 8 4 9.5 3];
passed = grades >= 5
grades(passed)
how_many = sum(passed)
failed = grades(grades < 5)
any_ten = any(grades == 10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-and-masks-2.json","config":{"etiqueta":"mask · logical","idea":"A comparison gives a 1 or a 0 for each box. Used as an index, it keeps the boxes that have a 1. And adding up the mask counts the ones.","titulo":"Choosing by what they contain"}}
```

`passed` has a 1 in boxes 1, 2 and 4. That is why `grades(passed)` gives `[6.5 8 9.5]`, the three passing grades, and `sum(passed)` gives `3`: the ones are 1 and the zeros are 0, so adding up the mask means **counting** the boxes that meet the condition.

`failed` does the same in a single line, without storing the mask. And `any` answers the question “is there at least one?”: it gives `1` if at least one box of the mask is 1. Here nobody got a 10, so it gives `0`. Its partner is `all`: “do they all meet the condition?”.

### 3 · Two conditions

Conditions are combined with `&` (“and”), `|` (“or”) and `~` (“not”). They work box by box, like comparisons.

:::{tip} Predict
The last line uses `&&` instead of `&`. Will it work the same way as the line for `good`?
:::

```matlab
grades = [6.5 8 4 9.5 3];
good = grades >= 7 & grades < 9
extremes = grades < 4 | grades >= 9
not_failed = ~(grades < 5)
grades(good)
grades >= 5 && grades < 7
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-and-masks-3.json","config":{"etiqueta":"& · | · ~","idea":"& and | combine two masks box by box; ~ swaps ones and zeros. && and || are something else: they accept only one value on each side, and with vectors they give an error.","titulo":"Two conditions at once"}}
```

`good` has a 1 only where **both** conditions are met: in the second box, the 8. `extremes` has a 1 where **at least one** is met: the 9.5 and the 3. And `~` flips a mask, so `not_failed` is the same as `grades >= 5`.

The last line is an error, and a very common one. `&&` and `||` are the “single-value” versions of `&` and `|`: they combine **one** 1 or 0 with another, and if the first one already settles the answer, they don't even look at the second. They are used in `if` statements, which you will see in the next chapter. They don't work with vectors, and MATLAB says so: both sides have to be convertible to a single logical value.

### 4 · Where they are: find

```matlab
grades = [6.5 8 4 9.5 3];
where = find(grades < 5)
first = find(grades > 7, 1)
[best, winner] = max(grades)
nothing = find(grades > 10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-and-masks-4.json","config":{"etiqueta":"find · max with two outputs","idea":"find gives the numbers of the boxes that meet the condition. With a second number, only the first ones. max can return two things: the highest value and where it is.","titulo":"Where they are"}}
```

`find(grades < 5)` gives `[3 5]`: the failed exams are the third and the fifth. With a second number, `find` stops after finding that many boxes: `find(grades > 7, 1)` finds the first grade above 7 and gives its box number, 2.

Look at line 4. Many MATLAB functions can return **more than one result**, and to collect them you write the names in square brackets, to the left of the equals sign. `max` returns the highest value, `9.5000`, and the box where it is, `4`. If you write just `best = max(grades)`, you get only the first result.

And if no box meets the condition, `find` doesn't give an error: it returns an empty vector, of size 1×0. To find out whether it is empty, use `isempty`.

### 5 · Assigning to several boxes

Everything that works for reading boxes also works for **writing** to them. A single line can change every box that meets a condition.

:::{tip} Predict
After line 2, how many boxes of `grades` have changed?
:::

```matlab
grades = [6.5 8 4 9.5 3];
grades(grades < 5) = 5
grades([1 2]) = 0
grades(grades == 0) = []
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-and-masks-5.json","config":{"etiqueta":"assigning with a mask · deleting","idea":"Assigning to a mask changes only the boxes that have a 1. With [], it deletes them. A single number is copied into every chosen box.","titulo":"Changing the ones that meet the condition"}}
```

`grades(grades < 5) = 5` raises the two failing grades, the third and the fifth, to 5, and leaves the rest as they were. The 5 on the right is a single number, and MATLAB copies it into every chosen box. `grades([1 2]) = 0` does the same with two boxes given by their number. And assigning `[]` to a mask **deletes** the boxes it marks: `grades(grades == 0) = []` removes the two zeros, and `grades` is left with three grades.

::::{div}
:class: afondo
### 6 · A mask is not a vector of numbers

A mask looks like a vector of ones and zeros, but it isn't the same thing, and MATLAB tells them apart by their class:

```matlab
v = [10 20 30];
m = logical([1 0 1])
v(m)
v([1 0 1])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-and-masks-6.json","config":{"etiqueta":"in depth · logical versus double","idea":"With a logical, 1 means “this one, yes” and 0 means “this one, no”. With a double, each number is a box number, and box 0 doesn't exist.","titulo":"logical or double"}}
```

`v(m)` gives `[10 30]`: `m` is a `logical`, and MATLAB reads it as “yes, no, yes”. But `v([1 0 1])` is an error. `[1 0 1]` is a `double`, and MATLAB reads it as box numbers: box 1, box 0 and box 1. And box 0 doesn't exist, because counting starts from 1. The message says so: indices must be positive integers or logical values.

The difference also shows in memory. A `logical` takes up **1 byte** per box, and a `double` takes up 8. A mask with a million boxes takes up 1 MB, instead of 8.

Two more functions worth knowing:

- `nnz(m)` (*number of nonzeros*) counts the boxes that aren't zero: for a mask it is the same as `sum(m)`, but it says more clearly what you are doing.
- With a matrix, `find` can return the row and the column of each box, instead of a single number: `[row, column] = find(A > 5)`. You will see it in the chapter on matrices.
::::

:::{admonition} The same idea in three languages
:class: seealso
Filtering the grades in `grades = [6.5 8 4 9.5 3]`:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| The passing ones | `grades(grades >= 5)` | `grades[grades >= 5]` | `grades[grades .>= 5]` |
| How many? | `sum(grades >= 5)` | `np.count_nonzero(grades >= 5)` | `count(>=(5), grades)` |
| Where are the failing ones? | `find(grades < 5)` gives `[3 5]` | `np.nonzero(grades < 5)[0]` gives `[2 4]` | `findall(grades .< 5)` gives `[3, 5]` |
| Two conditions | `grades >= 7 & grades < 9` | `(grades >= 7) & (grades < 9)` | `(grades .>= 7) .& (grades .< 9)` |
| The highest one, and where | `[m, i] = max(grades)` gives 9.5 and 4 | `grades.max()`, `grades.argmax()` give 9.5 and 3 | `findmax(grades)` gives `(9.5, 4)` |

All three use the same idea, the mask, with little difference in how you write it. What changes is the box numbers: NumPy counts from 0, so its positions are one less.
:::

## Connections

- Masks and `find` replace many loops. In the chapter *Vectorizing* you will see that in MATLAB it is usually clearer, and often faster, to ask all the boxes at once than to go through them one by one.
- `&&` and `||` will be back very soon, in the conditions of `if` and `while` in the next chapter.
- In the chapter on tables, filtering rows is exactly this: a mask on a column.

## What is still missing

With a mask you can change all the failing grades at once. But what if you want to do something **different** depending on the grade: print “excellent”, “good” or “fail”? Or repeat a calculation until a condition is met? The program needs to **decide** and to **repeat**. That is the next chapter, [Deciding and repeating](04-deciding-and-repeating.md).

## Exercises

1. **Reading slices.** With `t = [12 15 9 20 18 7]`, what do `t([2 4])`, `t(3:end)`, `t(end:-1:1)` and `t([1 1 1])` give?

2. **Counting.** With the same `t`, write one line that says how many values are greater than 10, and another that gives those values.

3. **Two conditions.** What does `t >= 10 & t <= 15` give? What about `t(t < 10 | t > 18)`?

4. **Where?** What do `find(t > 14)`, `find(t > 14, 1)` and `find(t > 100)` give?

5. **Trace by hand.** What does `v` look like after each line?

   ```matlab
   v = [3 -1 4 -1 5];
   v(v < 0) = 0;
   v(v == 0) = [];
   ```

6. **The best and the worst.** Store a week's temperatures, `[14 17 21 19 12 15 18]`, and write code that gives the maximum and the day of the week (1 to 7) it fell on, and the same for the minimum.

::::{div}
:class: afondo
7. **Logical and numeric indices.** With `v = [10 20 30]`, what do `v(logical([0 1 1]))` and `v([0 1 1])` give? What about `v(logical([1 0]))`, with a mask shorter than the vector?

8. **Short-circuit or not.** What does `x = 0; x > 0 && 1/x > 1` give? What about `x > 0 & 1/x > 1`? Explain why the first one never gets to calculate `1/x`.
::::

## Answers

1. `[15 20]`, `[9 20 18 7]`, `[7 18 20 9 15 12]` (the vector backward) and `[12 12 12]`: you can ask for the same box several times.
2. `sum(t > 10)` gives `4`, and `t(t > 10)` gives `[12 15 20 18]`.
3. `t >= 10 & t <= 15` gives `[1 1 0 0 0 0]`. `t(t < 10 | t > 18)` gives `[9 20 7]`.
4. `[2 4 5]`, `2` and an empty 1×0 vector: no value is greater than 100.
5. `[3 0 4 0 5]` and then `[3 4 5]`.
6. With `temp = [14 17 21 19 12 15 18]`: `[highest, when] = max(temp)` gives `21` and `3`, and `[lowest, when2] = min(temp)` gives `12` and `5`.

::::{div}
:class: afondo
7. `v(logical([0 1 1]))` gives `[20 30]`. `v([0 1 1])` is an error, because box 0 doesn't exist. And `v(logical([1 0]))` gives `10`: a shorter mask is read as if the missing boxes were 0.
8. `x > 0 && 1/x > 1` gives `0`: `x > 0` is already false, and `&&` doesn't need to look at the other side, so it doesn't calculate it. `x > 0 & 1/x > 1` calculates both sides: `1/x` is `Inf`, `Inf > 1` is 1, and the result is also `0`. Here it makes no difference, but if the second side gave an error, `&&` would avoid it.
::::
