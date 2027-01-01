---
title: Tables
subtitle: Data in columns with names
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A spreadsheet with the grades of a class has one row per student and one column per piece of data: name, grade, age. Each column has a heading, and it holds a single class of data: the names are text, and the grades are numbers. With a spreadsheet, you filter (“only the ones who passed”), sort (“from highest to lowest”) and calculate (“the average for each group”) without thinking about indices.

## The question

A matrix stores only numbers, and a vector of structures is awkward to filter. How do you work in MATLAB with data like the kind you keep in a spreadsheet?

## The idea

A **table** (`table`) stores data in **columns with names**. Each column is called a **variable**, and it is a column vector of whatever class you need: a `string`, a `double`, a `logical`. All the columns have the same number of rows, and each row is an **observation**: a student, a measurement, a day.

You get to a column by its name, with a dot: `T.grade` is the column of grades, a vector of numbers. And you index a table like a matrix, with two indices, row and column, which can also be names: `T(2, "grade")`.

Tables arrived in version R2013b, and they are the usual way of working with data in MATLAB: `readtable` reads a CSV file or an Excel spreadsheet and returns it as a table.

:::{important} Parentheses for the table, curly braces or a dot for the contents
As with cell arrays: `T(2, :)`, with parentheses, gives another **table**, with one row, column names included. `T{2, "grade"}`, with curly braces, gets the **contents**, a number. And `T.grade`, with a dot, gets a whole column. The viewers draw each table as in a spreadsheet: the names of the variables at the top, in black, and the number of each row on the left.
:::

## Building it

### 1 · Creating a table

:::{tip} Predict
With three columns for three students, what does `size(T)` give?
:::

```matlab
name = ["Ana"; "Luis"; "Marta"];
grade = [7; 9; 6];
age = [17; 18; 17];
T = table(name, grade, age)
sz = size(T)
vars = T.Properties.VariableNames
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-1.json","config":{"etiqueta":"table · variables · Properties","idea":"table puts several columns, all of the same height, together in a table. Each column takes the name of its variable. size counts rows and columns, and Properties.VariableNames gives the names.","titulo":"The class spreadsheet"}}
```

`table` puts the three columns together (they all have to be the same height), and each one takes the **name** of the variable you pass it: `name`, `grade` and `age`. `size(T)` gives `[3 3]`: 3 rows, one per student, and 3 variables. The names of the columns are stored in `T.Properties.VariableNames`, a cell array of text.

Notice that the columns are **column vectors**, written with semicolons. With row vectors, `table` would create a table with a single row.

### 2 · Reading columns, rows and cells

```matlab
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], 'VariableNames', ["name" "grade"]);
grades = T.grade
average = mean(T.grade)
row = T(2, :)
x = T{2, "grade"}
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-2.json","config":{"etiqueta":"T.var · T(r, :) · T{r, \"var\"}","idea":"T.grade gets the column, a vector of numbers. T(2, :) takes row 2 and gives another table, 1×2. T{2, \"grade\"} gets the contents, the number 9.","titulo":"Three ways to read"}}
```

`'VariableNames'` sets the names by hand, when the columns don't come from variables with names. `T.grade` is the whole column, a 3×1 vector, and you calculate with it as with any vector: the average is `7.3333`.

`T(2, :)` takes row 2 with parentheses, and the result is still a **table**, 1×2, with its headings. `T{2, "grade"}`, with curly braces, gets the **contents** of that cell: the number 9, a `double`. It is the same idea as with cell arrays: parentheses for the container, curly braces for what's inside.

### 3 · Filtering and sorting

:::{tip} Predict
How many rows does `T(T.grade >= 5, :)` have? Who comes first when you sort from highest to lowest?
:::

```matlab
T = table(["Ana"; "Luis"; "Marta"; "Pablo"], [7; 9; 4; 6], 'VariableNames', ["name" "grade"]);
passed = T(T.grade >= 5, :)
sorted = sortrows(T, "grade", "descend")
best = sorted.name(1)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-3.json","config":{"etiqueta":"row mask · sortrows","idea":"T.grade >= 5 is a mask, with one value per row, and you use it to choose the rows. sortrows sorts the whole table by one column: each row moves with all its data.","titulo":"Only the ones who passed, from highest to lowest"}}
```

`T.grade >= 5` is a mask, a 1 or a 0 per row, and `T(mask, :)` keeps the marked rows: `passed` has **3** rows, without Marta. It is the same thing you did with vectors, but each row takes all its columns along.

`sortrows` sorts the table by one column, here from highest to lowest with `"descend"`. Each row moves **as a whole**: the name travels with its grade. **Luis** comes first, with a 9, and `sorted.name(1)` reads it: from the column `name`, box 1.

### 4 · Calculating new columns

```matlab
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], [8; 6; 9], 'VariableNames', ["name" "ex1" "ex2"]);
T.average = (T.ex1 + T.ex2) / 2
T.passed = T.average >= 7
T.ex2 = []
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-4.json","config":{"etiqueta":"T.new = … · deleting a column","idea":"Assigning to T.average creates a new column, calculated row by row from the others. Each column has its own class: passed is logical. Assigning [] to a column deletes it.","titulo":"One more column"}}
```

Assigning to a name that doesn't exist, `T.average`, **adds** a column. The calculation is done with whole columns, row by row, as with vectors: each student's average, 7.5 for all three. `T.passed` is another new column, of class `logical`: in a table, each column has its own class. And `T.ex2 = []` **deletes** a column, just as `[]` deleted boxes from a vector.

### 5 · Grouping and summarizing

:::{tip} Predict
The students in group A get 7, 9 and 8; the ones in B get 5 and 6. What averages will `groupsummary` give?
:::

```matlab
group = ["A"; "B"; "A"; "B"; "A"];
grade = [7; 5; 9; 6; 8];
T = table(group, grade);
R = groupsummary(T, "group", "mean", "grade")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-5.json","config":{"etiqueta":"groupsummary","idea":"groupsummary splits the rows into groups, according to the value of one column, and calculates something for each group. The result is another table, with one row per group, which also says how many rows the group had.","titulo":"Average per group"}}
```

`groupsummary` splits the rows according to the value of `group` and calculates the average of `grade` for each group. The result is another table, with one row per group: A has 3 students and an average of **8**, and B has 2 and an average of **5.5**. The `GroupCount` column says how many rows there were in each group, and `mean_grade` is the average, with a name that says what was calculated and from which column.

Without tables, this would take a loop per group or a function like `accumarray`. With a table, it is one line.

### 6 · Reading a file

```matlab
fid = fopen('grades.csv', 'w');
fprintf(fid, 'name,grade\nAna,7\nLuis,9\nMarta,6\n');
fclose(fid);
T = readtable('grades.csv')
cls = class(T.name)
delete('grades.csv')
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-6.json","config":{"etiqueta":"readtable · CSV","idea":"The program writes a CSV file, with one line per row and the columns separated by commas. readtable reads it and returns a table: the first line gives the names of the columns.","titulo":"From the file to the table"}}
```

The first three lines write a text file, `grades.csv`: one line of headings and one per student, with the data separated by **commas**. This is the CSV format, the one every spreadsheet can export. `readtable` reads it and returns a table: the first line gives the names of the columns, and MATLAB infers the class of each one. The numbers become `double`.

But look at the class of `T.name`: it is `cell`, a cell array of `char`, not a `string` vector. That is what `readtable` does by default with text, for compatibility with older code. To get `string`, you ask for it: `readtable('grades.csv', 'TextType', 'string')`. At the end, `delete` deletes the file.

::::{div}
:class: afondo
### 7 · Joining tables and turning them into a matrix

```matlab
A = table(["Ana"; "Luis"], [7; 9], 'VariableNames', ["name" "grade"]);
B = table(["Luis"; "Ana"], [18; 17], 'VariableNames', ["name" "age"]);
C = join(A, B)
M = C{:, ["grade" "age"]}
A.grades
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tables-7.json","config":{"etiqueta":"in depth · join · T{:, vars}","idea":"join joins two tables by a column they have in common, even if the rows are in a different order. With curly braces and several columns, you get a matrix. A misspelled column name is an error.","titulo":"Two spreadsheets in one"}}
```

`join` joins two tables by the column they have in common, `name`. In `B`, the students are in a different order, but it doesn't matter: `join` pairs each row of `A` with the row of `B` that has the same name. In databases, this is also called a *join*.

`C{:, ["grade" "age"]}`, with curly braces and two columns, gets their contents as a 2×2 **matrix**. It is the way to go from a table to the calculations of the previous chapters, or to linear algebra. It must be possible to join the columns into one matrix. With a `string` and a `double`, as in `C{:, ["name" "grade"]}`, MATLAB doesn't give an error: it converts the numbers to text and returns a `string` matrix, which you can't use for calculations.

And the last line has a typo, `grades` instead of `grade`. MATLAB doesn't guess: it gives an error saying that the table has no variable with that name.
::::

:::{admonition} The same idea in three languages
:class: seealso
Data tables:

| | MATLAB | Python (pandas) | Julia (DataFrames.jl) |
|---|---|---|---|
| The structure | `table` | `DataFrame` | `DataFrame` |
| One column | `T.grade` | `df['grade']` or `df.grade` | `df.grade` |
| Filter rows | `T(T.grade >= 5, :)` | `df[df.grade >= 5]` | `filter(:grade => >=(5), df)` |
| Sort | `sortrows(T, "grade")` | `df.sort_values('grade')` | `sort(df, :grade)` |
| Group | `groupsummary(T, "g", "mean", "grade")` | `df.groupby('g')['grade'].mean()` | `combine(groupby(df, :g), :grade => mean)` |
| Read a CSV | `readtable("x.csv")` | `pd.read_csv('x.csv')` | `CSV.read("x.csv", DataFrame)` |
| Comes with the language | yes | no: you install pandas | no: you install DataFrames and CSV |

All three do the same thing under different names. The difference is that in MATLAB tables are built in.
:::

## Connections

- A table is like a vector of structures turned on its side: instead of one record per student, one column per piece of data. For filtering and calculating, columns are much more convenient.
- The columns are vectors, so everything in the chapters *Vectors* and *Indices, masks and find* applies to them.
- You draw the data in tables with the plots in the chapter *Plots*, and data with a date and time has its own kind of table, `timetable`, which you will see in *Data, signals and Fourier*.

## What is still missing

With tables, structures and cell arrays, MATLAB stores almost any data. But the data is in one place, and the functions that work with it are in another. What if an object could carry its own functions, like a bank account that knows how to deposit and withdraw money, and that won't let its balance go negative? That is the last chapter in this part, *Your own classes*.

## Exercises

1. **The weather table.** Create a table with three columns, `day_name` (`["Mon"; "Tue"; "Wed"]`), `high` and `low`, with made-up temperatures. Add a column `spread` with the difference between the high and the low.

2. **Trace by hand.** With the table `T` from section 2, what class are `T(1, "name")`, `T{1, "name"}` and `T.name(1)`?

3. **The failing grades.** With the table from section 3, how do you count the failing grades in one line?

4. **In alphabetical order.** Sort the table from section 3 by name, from A to Z.

5. **The youngest in each group.** With a table of students with columns `group` and `age`, which `groupsummary` method gives the minimum age in each group?

6. **Text as string.** What do you have to add to `readtable` so that the `name` column in section 6 comes back as `string`?

::::{div}
:class: afondo
7. **A new row.** How do you add a fourth student, `"Pablo"`, with an 8, to the table from section 2? Hint: square brackets also join tables, if they have the same columns.

8. **From table to matrix.** With the table from section 4, before its last line, what does `T{:, ["ex1" "ex2"]}` give? What about `mean(T{:, ["ex1" "ex2"]})`?
::::

## Answers

1. For example:

   ```matlab
   day_name = ["Mon"; "Tue"; "Wed"];
   high = [18; 21; 19];
   low = [9; 11; 12];
   T = table(day_name, high, low);
   T.spread = T.high - T.low
   ```

   The spread is `[9; 10; 7]`.

2. `T(1, "name")` is a 1×1 `table`. `T{1, "name"}` is a `string`, `"Ana"`. `T.name(1)` is also the `string` `"Ana"`: the dot gets the column, and `(1)` reads its first box.

3. `sum(T.grade < 5)` gives `1`: only Marta.

4. `sortrows(T, "name")`: Ana, Luis, Marta and Pablo.

5. `groupsummary(T, "group", "min", "age")`, which creates the column `min_age`.

6. `readtable('grades.csv', 'TextType', 'string')`.

::::{div}
:class: afondo
7. `T = [T; table("Pablo", 8, 'VariableNames', ["name" "grade"])]`. With a semicolon, the square brackets put the new table below, and the table now has 4 rows.

8. `T{:, ["ex1" "ex2"]}` is the matrix `[7 8; 9 6; 6 9]`, 3×2. `mean` of that matrix gives the average of each column, that is, of each exam: `[7.3333 7.6667]`.
::::
