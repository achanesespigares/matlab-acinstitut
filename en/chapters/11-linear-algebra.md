---
title: Linear algebra and the backslash
subtitle: Solving systems of equations with a single sign
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Two movie tickets and some popcorn cost 5 euros; one ticket costs one euro more than the popcorn. How much is each thing? It is a system of two equations with two unknowns, the kind you solve in high school by isolating one unknown and substituting. With two unknowns you do it by hand. With a thousand, which is normal in engineering, in physics or in a power grid, you don't.

## The question

How do you solve a system of linear equations in MATLAB? And what happens when it has no solution, or has many, or there are more equations than unknowns?

## The idea

A system of linear equations is written with matrices. The coefficients go in a matrix `A`, the unknowns in a column vector `x`, and the constant terms in another one, `b`:

$$
\begin{aligned} 2x_1 + x_2 &= 5 \\ x_1 - x_2 &= 1 \end{aligned}
\qquad\Longleftrightarrow\qquad
\underbrace{\begin{pmatrix} 2 & 1 \\ 1 & -1 \end{pmatrix}}_{A}
\underbrace{\begin{pmatrix} x_1 \\ x_2 \end{pmatrix}}_{x}
=
\underbrace{\begin{pmatrix} 5 \\ 1 \end{pmatrix}}_{b}
$$

Solving the system means finding the `x` that satisfies `A * x = b`. With numbers, you would divide: if `3x = 6`, then `x = 6 / 3`. With matrices, MATLAB has an operator that does exactly that, the **backslash**: `x = A \ b`. It reads “`A` divides `b` from the left”, because `A` is on the left of `x` in the equation.

The backslash is the heart of MATLAB. Cleve Moler created MATLAB in the late seventies so that his students could use LINPACK and EISPACK without writing Fortran, and those two libraries were precisely about linear algebra: solving systems and calculating eigenvalues.

:::{important} Solving, not inverting
`A \ b` doesn't calculate the inverse of `A`. It looks at what kind of matrix `A` is and chooses the method that suits it best: for a general square matrix, Gaussian elimination with row exchanges (the LU factorization); for a rectangular one, least squares. It is faster and more accurate than `inv(A) * b`. And if a square system doesn't have a unique solution, it warns you.
:::

## Building it

### 1 · A system of two equations

:::{tip} Predict
Solve the system above by hand. What `x` will MATLAB give?
:::

```matlab
A = [2 1; 1 -1];
b = [5; 1];
x = A \ b
check = A * x
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-1.json","config":{"etiqueta":"A \\ b","idea":"A stores the coefficients and b the constant terms, in a column. A \\ b gives the vector x that satisfies A * x = b. Multiplying A by x returns b: that is the check.","titulo":"Two equations, two unknowns"}}
```

The solution is `x = [2; 1]`: the first unknown is 2 and the second is 1. At the movies, each ticket costs 2 euros and the popcorn costs 1. And `A * x` returns `[5; 1]`, which is `b`: the solution satisfies both equations.

Notice that `b` is a **column** vector, like `x`. With a row, `A \ [5 1]` gives an error, *Matrix dimensions must agree*, because `A` has 2 rows and the row vector has 1.

### 2 · The inverse, and why you don't need it

```matlab
A = [2 1; 1 -1];
b = [5; 1];
d = det(A)
Ai = inv(A)
x1 = Ai * b
x2 = A \ b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-2.json","config":{"etiqueta":"det · inv","idea":"The determinant isn't zero, so A has an inverse and the system has exactly one solution. inv(A) * b gives the same as A \\ b, but with more work.","titulo":"Two paths to the same place"}}
```

The **determinant** of `A` is −3, not zero: `A` has an inverse, and the system has exactly one solution. `inv(A)` calculates that inverse, and `inv(A) * b` gives the same solution as before.

Or almost the same. Look at how MATLAB writes the two solutions: `x2` is `2` and `1`, and `x1` is `2.0000` and `1.0000`. Those extra zeros give away that `x1` isn't exactly 2 and 1. The inverse has thirds in it, and one third doesn't fit exactly in a `double`: the rounding, tiny as it is, slips into the solution.

So why not always use the inverse? Because calculating it takes more work than solving the system, and each extra operation adds a little rounding error. With a 2×2 matrix you don't notice. With a large one, you do: the documentation for `inv` recommends the backslash for solving systems, because it is better in both time and accuracy.

### 3 · When there is no unique solution

:::{tip} Predict
In `A = [1 2; 2 4]`, the second row is twice the first. What do you think `A \ b` will do?
:::

```matlab
A = [1 2; 2 4];
r = rank(A)
d = det(A)
x = A \ [3; 6]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-3.json","config":{"etiqueta":"rank · singular matrix · warning","idea":"The two equations say the same thing, so there is really only one. The rank is 1 and the determinant 0: the matrix is singular. A \\ b gives a warning in the Command Window.","titulo":"Two equations that are one"}}
```

The second equation is the first multiplied by 2: it adds nothing. The **rank** of `A`, the number of rows left once you remove the ones you can get by combining the others, is 1, and the determinant is 0. We say that `A` is **singular**: it has no inverse, and the system has infinitely many solutions, or none, depending on `b`. This one, with `b = [3; 6]`, has infinitely many: any pair with `x₁ + 2x₂ = 3`.

MATLAB detects it and prints a *warning* in the Command Window: *Matrix is singular to working precision*. A warning doesn't stop the program, as an error would, but it says that the result can't be trusted. And it can't: `x` is `[NaN; NaN]`, *Not a Number*. If you see this warning, don't use that `x`: go back and check the equations.

### 4 · More equations than unknowns: the line of best fit

Four measurements from an experiment almost fall on a line, `y = c₁ + c₂ t`. Each point gives one equation, and there are 4 equations for 2 unknowns. No line passes through all four, but there is one that passes **as close as possible** to all of them.

```matlab
t = [0; 1; 2; 3];
y = [1.1; 2.9; 5.2; 6.8];
A = [ones(4, 1) t];
c = A \ y
residual = norm(A * c - y)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-4.json","config":{"etiqueta":"least squares","idea":"Each measurement is an equation c1 + c2·t = y. With 4 equations and 2 unknowns, A is 4×2, and A \\ y gives the line that makes the squared errors smallest.","titulo":"The closest line"}}
```

The matrix `A` has a column of ones, which multiplies `c₁`, and a column with the times, which multiplies `c₂`. It is 4×2: more rows than columns. With a matrix like that, `A \ y` doesn't look for an exact solution, which doesn't exist, but for the **least squares** one: the one that makes the sum of the squared errors smallest. The line is `y = 1.09 + 1.94 t`.

The **residual**, the length of the vector of errors, is 0.29: small, because the measurements almost fall on the line. This is the linear regression you see in statistics, in a single line of code.

### 5 · Eigenvalues and eigenvectors

There are vectors that a matrix doesn't turn: it only stretches or shrinks them. They are called **eigenvectors**, and the numbers it stretches them by are called **eigenvalues**: `A * v = λ * v`.

```matlab
A = [2 1; 1 2];
lambda = eig(A)
[V, D] = eig(A)
check = A * V(:, 2) - lambda(2) * V(:, 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-5.json","config":{"etiqueta":"eig · [V, D]","idea":"eig gives the eigenvalues. With two outputs, it also gives the eigenvectors, one per column of V, and the eigenvalues on the diagonal of D. A times an eigenvector is that eigenvector times its eigenvalue.","titulo":"Vectors that only stretch"}}
```

`eig(A)` gives the eigenvalues, 1 and 3. With two outputs, `[V, D] = eig(A)` also gives the eigenvectors, one in each **column** of `V`, and the eigenvalues on the diagonal of `D`. The second eigenvector points in the direction `(1, 1)`, normalized to length 1: `(0.7071, 0.7071)`. And `A` multiplies it by 3.

`check` is `A * v − 3 * v`, which should be zero. Here it is exactly zero, but with other matrices you may get some tiny number, around 10⁻¹⁶, because of rounding, like the `0.1 + 0.2` in chapter 1. In numerical computing, “zero” means “very small”.

### 6 · Products, lengths and angles

```matlab
u = [1 0 0];
v = [1 1 0];
p = dot(u, v)
len = norm(v)
theta = acosd(p / (norm(u) * norm(v)))
w = cross(u, v)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-6.json","config":{"etiqueta":"dot · norm · acosd · cross","idea":"dot gives the dot product, and norm gives the length. With the two of them you get the angle between the vectors. cross gives the cross product, perpendicular to both.","titulo":"The angle between two arrows"}}
```

`dot` is the dot product: 1 · 1 + 0 · 1 + 0 · 0 = 1. `norm` is the length: `v` has length √2, 1.4142. With the two of them you get the angle, from the cosine formula: `acosd` gives the arccosine in degrees, **45**. MATLAB writes `45.0000`, and not `45`: what is stored is 45.00000000000001, with some rounding in the last digit. And `cross` is the cross product, `(0, 0, 1)`: a vector perpendicular to both, which points upward.

::::{div}
:class: afondo
### 7 · Ill-conditioned matrices

Not all matrices with an inverse are equally easy. Some are so close to being singular that a small error in the data turns into an enormous error in the solution. The **condition number**, `cond`, measures how much the error can be amplified.

```matlab
H = hilb(8);
c = cond(H)
x0 = ones(8, 1);
b = H * x0;
x = H \ b;
err = max(abs(x - x0))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-linear-algebra-7.json","config":{"etiqueta":"in depth · cond · Hilbert","idea":"The Hilbert matrix has an inverse, but its condition number is enormous. We know the solution, all ones, and even so A \\ b gives it with an error billions of times larger than the rounding.","titulo":"Almost singular"}}
```

The Hilbert matrix, `hilb(8)`, has the number 1/(i + j − 1) in box `(i, j)`. It has an inverse, but its condition number is on the order of 10¹⁰. The experiment makes this visible: you choose a known solution, all ones, calculate its `b` and solve. The `x` you get isn't exactly all ones: it is off by 4 · 10⁻⁷, in the seventh decimal place, billions of times more than the rounding of a single number, which is 10⁻¹⁶.

The rule of thumb: with a condition number of 10ᵏ, you lose about `k` of the 16 digits a `double` has. So, before trusting the solution of a large system, look at its `cond`.
::::

:::{admonition} The same idea in three languages
:class: seealso
Linear algebra:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Solve `A x = b` | `A \ b` | `np.linalg.solve(A, b)` | `A \ b` |
| Least squares | `A \ b` | `np.linalg.lstsq(A, b)` | `A \ b` |
| Inverse | `inv(A)` | `np.linalg.inv(A)` | `inv(A)` |
| Determinant | `det(A)` | `np.linalg.det(A)` | `det(A)` |
| Eigenvalues | `eig(A)` | `np.linalg.eigvals(A)` | `eigvals(A)` |
| Condition number | `cond(A)` | `np.linalg.cond(A)` | `cond(A)` |

Julia copied MATLAB's backslash, with the same meaning, for least squares too; `det`, `eigvals` and `cond` need `using LinearAlgebra` first. In NumPy, each operation is a function in `np.linalg`, and the square system and the least squares one have different functions. Watch out for rounding: NumPy gives the determinant of the `A` in section 2 as −2.9999999999999996, not −3.
:::

## Connections

- The matrices, the `*` product and the transpose are the ones in the chapter *Matrices*. Here they are used for what they were designed for.
- The least squares line reappears in *Data, signals and Fourier*, with `polyfit`, which fits polynomials of any degree you like.
- The rounding errors in `check` and in the Hilbert matrix are explained in *Precision and numeric types*.
- Many problems in *Differential equations* turn out to be, internally, enormous systems of linear equations that `\` solves at each step.

## What is still missing

`A \ y` has given us the line that best fits four points: `y = 1.09 + 1.94 t`. But a pair of numbers isn't very convincing. What if you could **see** the points and the line, in a drawing, to check at a glance that the fit is good? MATLAB is also famous for its plots. That is the next chapter, *Plots*.

## Exercises

1. **Three equations.** Solve `x + y + z = 6`, `2x − y + z = 3`, `x + 2y − z = 2`. Check the solution by multiplying.

2. **Trace by hand.** What do `det([1 2; 3 4])` and `rank([1 2; 3 4])` give? Does a system with that matrix have a unique solution?

3. **The extra row.** What is the rank of `[1 2 3; 4 5 6; 7 8 9]`? How are its rows related?

4. **A parabola.** Fit the parabola `y = c₁ + c₂ t + c₃ t²` to the points `t = [0; 1; 2; 3; 4]`, `y = [1; 2; 5; 10; 17]`. Hint: add a column `t.^2` to the matrix.

5. **Eigenvalues of a diagonal matrix.** What are the eigenvalues of `diag([4 7 1])`? Why don't you need to calculate anything?

6. **Perpendicular.** What does `dot([1 2 3], [3 0 -1])` give? What is the angle between those vectors?

::::{div}
:class: afondo
7. **A harder one.** Repeat section 7 with `hilb(12)`. What happens to `cond` and to the error? Do you get a warning?

8. **The inverse with an almost singular matrix.** With `H = hilb(8)`, compare the error of `inv(H) * b` with the error of `H \ b`. Which one is smaller?
::::

## Answers

1. With `A = [1 1 1; 2 -1 1; 1 2 -1]` and `b = [6; 3; 2]`, `A \ b` gives `[1; 2; 3]` (MATLAB writes `1.0000`, `2.0000` and `3.0000`, because of rounding): `x = 1`, `y = 2`, `z = 3`. `A * [1; 2; 3]` returns `[6; 3; 2]`.

2. `det([1 2; 3 4])` is `-2` and the rank is `2`. Since the determinant isn't zero, any system with that matrix has exactly one solution.

3. The rank is `2`. The middle row is the average of the other two: `(1 + 7) / 2 = 4`, `(2 + 8) / 2 = 5`, `(3 + 9) / 2 = 6`. The third row adds no new information.

4. `A = [ones(5, 1) t t.^2]` and `A \ y` give `[1; 0; 1]`: the parabola is `y = 1 + t²`, and it passes exactly through the five points. MATLAB writes the zero as `-0.0000`: it is a tiny negative number that comes from rounding.

5. `[1; 4; 7]`, ordered from lowest to highest. In a diagonal matrix, the eigenvalues are the numbers on the diagonal: each axis is stretched by its number.

6. `0`: 1 · 3 + 2 · 0 + 3 · (−1) = 0. The angle between them is 90 degrees: they are perpendicular.

::::{div}
:class: afondo
7. `cond(hilb(12))` is on the order of 10¹⁶: all 16 digits of a `double` are lost. MATLAB warns you, *Matrix is close to singular or badly scaled*, and the error grows to a few tenths (0.36 in the MATLAB used for this book) in a solution where every number should be 1: the result can no longer be trusted.

8. The error of `H \ b` is smaller: 4 · 10⁻⁷, versus 6 or 8 · 10⁻⁷ with the inverse. Calculating the inverse adds operations and rounding, and with an ill-conditioned matrix it shows. So much so that the error of the inverse **changes from one computer to another**: on the machines that check this book it is sometimes 7.7 · 10⁻⁷ and sometimes 6.0 · 10⁻⁷, depending on the processor. With a matrix like this, the last digits depend even on the order in which the processor does the additions.
::::
