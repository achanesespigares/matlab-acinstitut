---
title: Matrices
subtitle: Data in rows and columns
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A teacher's gradebook is a grid: one row per student and one column per exam. To find Ana's grade on the second exam, you look for her row and go down the column. For Ana's average, you go along her row; to see how the second exam went, you go down its column.

## The question

How does MATLAB store a table of numbers? How do you read a box, a row or a column, and how do you calculate with them?

## The idea

A **matrix** is a grid of numbers, with rows and columns. In MATLAB you write it in square brackets, like a vector, with a **semicolon** to start each new row: `[7 5 9; 6 8 4]` has 2 rows and 3 columns, and its size is 2×3.

You name each box with **two indices**, first the row and then the column: `grades(2, 3)` is the box in row 2 and column 3. And the colon, `:`, means “all of them”: `grades(1, :)` is all of row 1, and `grades(:, 2)` is all of column 2.

Actually, none of this is new. A single number is a 1×1 matrix, and a vector is a matrix with just one row or just one column. That is why MATLAB has the name it has: *MATrix LABoratory*, the matrix laboratory.

:::{important} First the row, then the column
`A(r, c)`: the first index goes down the rows, the second goes across the columns. With `:` in one of the two places, you take the whole row or the whole column. The viewers draw each matrix as a grid, with `(1, :)` in front of each row and `(:, 1)` above each column.
:::

## Building it

### 1 · Creating a matrix and reading it

:::{tip} Predict
In `grades = [7 5 9; 6 8 4]`, what grade does student 2 have on exam 3? And what does `grades(:, 2)` give?
:::

```matlab
grades = [7 5 9; 6 8 4]
[r, c] = size(grades)
x = grades(2, 3)
row = grades(1, :)
column = grades(:, 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-1.json","config":{"etiqueta":"[a b; c d] · (r, c) · :","idea":"A matrix is a grid. You read a box with its row and its column; with the colon, you take a whole row or a whole column. A row is a row vector, and a column is a column vector.","titulo":"The gradebook"}}
```

Student 2 has a **4** on exam 3. `size` returns two numbers, the rows and the columns: `r = 2` and `c = 3`. `grades(1, :)` is student 1's row, `[7 5 9]`, a 1×3 row vector. And `grades(:, 2)` is the column for exam 2, a 2×1 **column** vector, with the 5 and the 8 one on top of the other.

Notice how each slice keeps its shape: a row comes back lying down, and a column comes back standing up.

### 2 · Inside the matrix: one column after another

:::{tip} Predict
With a single index, `A(4)`, which box of `A = [1 2 3; 4 5 6]` do you read?
:::

```matlab
A = [1 2 3; 4 5 6];
A(4)
whole = A(:)
[r, c] = ind2sub(size(A), 4)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-2.json","config":{"etiqueta":"linear index · by columns","idea":"In memory, a matrix is a single row of boxes, laid out column after column. A single index counts in that order. A(:) puts them all in one column vector.","titulo":"Column after column"}}
```

`A(4)` is **5**, not 4. In the computer's memory, a matrix is stored as a single strip of boxes, and MATLAB lays them out **column after column**: first the 1 and the 4, then the 2 and the 5, and finally the 3 and the 6. A single index counts in that order, and the fourth box is the 5. `A(:)` shows the whole strip, as a 6×1 column vector. And `ind2sub` translates index 4 into a row and a column: box `(2, 2)`.

This is called **column-major** order, and MATLAB, Julia and Fortran share it. NumPy, in Python, stores its arrays by rows.

### 3 · Calculating with rows and columns

```matlab
grades = [7 5 9; 6 8 4];
perExam = sum(grades)
perStudent = sum(grades, 2)
average = mean(grades, 2)
t = grades'
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-3.json","config":{"etiqueta":"sum · mean · dimension · '","idea":"sum adds up each column, and gives a row. With a 2 after the matrix, it adds up each row, and gives a column. The apostrophe transposes: the rows become columns.","titulo":"By exam or by student"}}
```

With a matrix, `sum` adds up each **column** and gives a row with the results: `[13 13 13]`, the sum for each exam. To add up each **row**, you tell it the dimension: `sum(grades, 2)` gives a column, `[21; 18]`, the total for each student. Dimension 1 is the rows, which you go through moving down, and 2 is the columns, which you go through moving sideways. `mean` works the same way. With `max` and `min`, the dimension is the third argument, after an empty `[]`, because the second argument is for something else.

The apostrophe, `grades'`, **transposes** the matrix: the rows become columns. `t` is 3×2, with one student in each column.

### 4 · Changing, growing and deleting

```matlab
M = zeros(2, 3);
M(1, 2) = 5;
M(:, 1) = [1; 2];
M(3, 3) = 9
M(2, :) = []
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-4.json","config":{"etiqueta":"zeros · assign · grow · delete","idea":"zeros creates a matrix full of zeros. You can change one box or a whole column. Assigning outside the matrix makes it grow, and assigning [] to a row deletes it.","titulo":"A matrix that changes shape"}}
```

`zeros(2, 3)` creates a 2×3 matrix full of zeros, the usual starting point. `M(1, 2) = 5` changes one box, and `M(:, 1) = [1; 2]` changes a whole column: on the left, two boxes, and on the right, two numbers, in a column.

`M(3, 3) = 9` assigns to a box that didn't exist, and the matrix **grows** to 3×3: the new row is filled with zeros, except for the 9. And `M(2, :) = []` **deletes** all of row 2: the matrix has 2 rows again. You can delete a whole row or a whole column, but not a single box: a matrix with a hole would no longer be a grid.

Besides `zeros`, there are `ones(r, c)`, full of ones, and `eye(n)`, the identity matrix, with ones on the diagonal.

### 5 · Two different multiplications

:::{tip} Predict
With `A = [1 2; 3 4]`, is `A ^ 2` the same as `A .^ 2`?
:::

```matlab
A = [1 2; 3 4];
B = [0 1; 1 0];
P = A * B
Q = A .* B
C = A ^ 2
D = A .^ 2
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-5.json","config":{"etiqueta":"* versus .* · ^ versus .^","idea":"* is the matrix product of algebra: row by column. .* multiplies box by box. The same goes for powers: ^ multiplies the matrix by itself, .^ raises each box.","titulo":"Row by column, or box by box"}}
```

It isn't. In MATLAB, `*` is the **matrix product** of linear algebra: each box of the result is a row of `A` times a column of `B`. Box `(1, 1)` of `P` is 1 · 0 + 2 · 1 = 2, and `P` is `[2 1; 4 3]`. The **box-by-box** product has a dot in front, `.*`, and gives `[0 2; 3 0]`.

It's the same with powers: `A ^ 2` is `A * A`, which gives `[7 10; 15 22]`, and `A .^ 2` squares each box, `[1 4; 9 16]`. In the chapter *Vectors* you already used `.*` to multiply grades by weights. Now you can see why the dot was needed: without it, MATLAB tries the matrix product, and with two row vectors it can't do it.

### 6 · Masks and find in a matrix

```matlab
grades = [7 5 9; 6 8 4];
passed = grades >= 5
how_many = sum(passed(:))
[r, c] = find(grades < 5)
grades(grades < 5) = 5
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-6.json","config":{"etiqueta":"mask · find with row and column","idea":"A comparison gives a matrix of 1s and 0s of the same size. find, with two outputs, gives the row and the column of each marked box. You can also use a mask to change the boxes it marks.","titulo":"Searching the grid"}}
```

`grades >= 5` gives a mask of the same size, 2×3, with a 1 for each passing grade. To count them all, `sum(passed(:))` puts the mask into one column and adds it up: **5**. With `sum(passed)` you would get a row, one number per exam.

`find`, with two outputs, tells you **where** each marked box is: `r = 2` and `c = 3`, student 2 on exam 3. And you can use the mask to change boxes: `grades(grades < 5) = 5` raises the failing grades to 5, without touching the rest.

::::{div}
:class: afondo
### 7 · Joining, reshaping and subtracting from each column

```matlab
v = 1:6;
R = reshape(v, 2, 3)
centered = R - mean(R)
J = [R; 7 8 9]
K = [R, [10; 20]]
E = [R, [1 2 3]]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-7.json","config":{"etiqueta":"in depth · reshape · expansion · joining","idea":"reshape arranges the same boxes in another shape, column by column. Subtracting a row from a matrix subtracts it from every row. To join them, the sizes have to fit.","titulo":"The pieces have to fit"}}
```

`reshape` arranges the six boxes in another shape, 2×3, without changing their order in memory: that is why it lays them out **by columns**, and `R` is `[1 3 5; 2 4 6]`.

`R - mean(R)` subtracts each column's average from that column. `mean(R)` is a row, `[1.5 3.5 5.5]`, and MATLAB subtracts it from every row of `R`. This is the **implicit expansion** from the chapter *Vectors*: when you combine a row with a matrix, the row is repeated downward. The result, `[-0.5 -0.5 -0.5; 0.5 0.5 0.5]`, has an average of zero in each column. Before R2016b, this was written with `repmat` or with `bsxfun`.

Square brackets join matrices: with a semicolon, one below another, and with a comma or a space, side by side. But they have to fit. `[R; 7 8 9]` adds a row of 3 numbers to a matrix with 3 columns, and it works. `[R, [10; 20]]` adds a column of 2 numbers to a matrix with 2 rows, and that works too. `[R, [1 2 3]]` puts a row of 3 numbers next to a matrix with 2 rows, and gives the error *Dimensions of arrays being concatenated are not consistent.*
::::

:::{admonition} The same idea in three languages
:class: seealso
A matrix:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Create | `[7 5 9; 6 8 4]` | `np.array([[7, 5, 9], [6, 8, 4]])` | `[7 5 9; 6 8 4]` |
| One box | `A(2, 3)` | `A[1, 2]` | `A[2, 3]` |
| One row | `A(1, :)` | `A[0, :]` | `A[1, :]` |
| Sum of each column | `sum(A)` | `A.sum(axis=0)` | `sum(A, dims=1)` |
| Matrix product | `A * B` | `A @ B` | `A * B` |
| Box by box | `A .* B` | `A * B` | `A .* B` |
| Order in memory | by columns | by rows | by columns |

Watch out for the matrix product row: in NumPy, `*` multiplies box by box, the opposite of MATLAB and Julia. And NumPy counts its indices from 0.
:::

## Connections

- Everything about vectors applies to matrices: `end`, `:`, masks, growing and deleting. A vector is a matrix with one row or one column.
- The matrix product and the `\` operator, which solves systems of equations, are the topic of the chapter *Linear algebra and the backslash*.
- A black-and-white image is a matrix of brightness values, and a stereo sound is a matrix with two columns: you will see this in *Data, signals and Fourier* and in the audio project.
- Going through a matrix by columns is faster than by rows, because of the order in memory. You will measure it in *Performance and parallelism*.

## What is still missing

A matrix stores numbers, all of the same class, in a perfect grid. But a student's record has a name, which is text, some grades, which are a vector, and a date. How do you store data of different classes and sizes together? That is the next chapter, *Cells and structures*.

## Exercises

1. **The magic square.** `M = magic(3)` is a magic square. Check that its rows, its columns and its diagonal all add up to the same number, with `sum` and `diag`.

2. **Trace by hand.** With `A = [1 2; 3 4]`, what do `A(end, end)`, `A(:, end)` and `A(3)` give?

3. **The multiplication table.** Build the table from 1 to 5, a 5×5 matrix, without loops. Hint: a column times a row.

4. **The best student.** `N = [6 7 8 5; 9 8 7 9; 4 6 5 7]` has one student per row and one exam per column. Which student has the highest average, and what is it?

5. **Do they commute?** With `A = [1 2; 3 4]` and `B = [0 1; 1 0]`, calculate `A * B` and `B * A`. Are they equal? What about `A .* B` and `B .* A`?

6. **No negatives.** With `T = [3 -1 4; -2 5 -6]`, change the negative numbers to zero with a single line.

::::{div}
:class: afondo
7. **By columns.** Without running it, which number is in box `(2, 3)` of `reshape(1:12, 3, 4)`?

8. **Fitting the pieces.** Why does `[1 2; 3]` give an error? What size is `[eye(2), eye(2); ones(1, 4)]`?
::::

## Answers

1. `sum(M)` gives `[15 15 15]`, `sum(M, 2)` gives `[15; 15; 15]` and `sum(diag(M))` gives `15`. So does the other diagonal, `sum(diag(fliplr(M)))`.

2. `A(end, end)` is `4`. `A(:, end)` is the column `[2; 4]`. `A(3)` is `2`: by columns, the boxes go 1, 3, 2, 4.

3. `(1:5)' * (1:5)`: a 5×1 column times a 1×5 row gives a 5×5 matrix, with `i · j` in box `(i, j)`. `(1:5)' .* (1:5)` works too, because of implicit expansion.

4. `[m, i] = max(mean(N, 2))` gives `m = 8.2500` and `i = 2`: student 2.

5. `A * B` is `[2 1; 4 3]` and `B * A` is `[3 4; 1 2]`: the matrix product is not commutative. `A .* B` and `B .* A` are equal, `[0 2; 3 0]`, because they multiply box by box.

6. `T(T < 0) = 0` turns `T` into `[3 0 4; 0 5 0]`.

::::{div}
:class: afondo
7. `8`. `reshape` fills by columns: column 1 is 1, 2, 3; column 2 is 4, 5, 6; and column 3 is 7, 8, 9. Row 2 of column 3 is the 8.

8. Because the two rows have different lengths, 2 and 1, and a matrix has to be a complete grid. `[eye(2), eye(2); ones(1, 4)]` is 3×4: at the top, two 2×2 identity matrices side by side, which make a 2×4 block; below, a row of 4 ones.
::::
