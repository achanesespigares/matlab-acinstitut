---
title: Cells and structures
subtitle: Storing different kinds of data together
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A student's record in the school office has a name, which is text; some grades, which are a list of numbers; and an age, which is a single number. These are pieces of data of different classes and sizes, and yet they go together, in the same record. And the office keeps many records, one after another.

## The question

A matrix stores only numbers, all of the same kind, in a grid. How do you store text, a vector and a number together? And how do you give names to the pieces?

## The idea

MATLAB has two containers for mixing data:

- A **cell array** is like a matrix of **boxes**. Each box is called a cell, and it can store anything: text, a vector, another cell array. You write the whole array with curly braces, `{'Ana', [7 5 9], 17}`, and you get to each cell by its number.
- A **structure** is like a **record card**: it has **fields**, each with its name and its value. `student.name` is the field `name` of the structure `student`. You get to each piece by its name.

A cell array is good for a list of different things, and a structure is good for describing **one** thing with several properties. And you can combine them: a vector of structures is a list of records, all with the same fields.

:::{important} Curly braces for the contents, parentheses for the cell
With a cell array, `c{2}` gets what is **inside** cell 2. `c(2)`, on the other hand, takes the cell itself, **box and all**: the result is still a cell array, of size 1×1. This is the most common confusion with cell arrays. The viewers draw each cell as a box with a dashed border, with its number in curly braces, and each structure as a card with its fields.
:::

## Building it

### 1 · A cell array stores different things

:::{tip} Predict
`record = {'Ana', [7 5 9], 17}`. What class is `record{1}`? What about `record(1)`?
:::

```matlab
record = {'Ana', [7 5 9], 17};
n = numel(record)
name = record{1}
one_box = record(1)
grades = record{2};
record{4} = true
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-1.json","config":{"etiqueta":"{ } · curly braces versus parentheses","idea":"A cell array is a row of boxes, and each box stores a value of any class. With curly braces you get what is inside; with parentheses you take the whole box, which is still a cell array.","titulo":"Boxes with different things"}}
```

`record` has **3** cells, and each one stores something different: a `char`, a vector and a number. `record{1}`, with curly braces, gets the contents of the first box: `name` is the `char` `'Ana'`. `record(1)`, with parentheses, takes the whole box: `one_box` is another **cell array**, 1×1, with `'Ana'` inside. To work with the name, you need the curly braces.

A cell array grows like a vector: `record{4} = true` adds a fourth box, with a `logical` inside.

### 2 · Going through a cell array of text

A list of names of different lengths doesn't fit in a `char` vector, but it does fit in a cell array: each name in its own box.

```matlab
names = {'Ana', 'Luis', 'Marta'};
lengths = zeros(1, 3);
for k = 1:numel(names)
    lengths(k) = numel(names{k});
end
lengths
another = cellfun(@numel, names)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-2.json","config":{"columnas":["k","lengths"],"etiqueta":"for over a cell array · cellfun","fila_en":3,"idea":"On each pass, names{k} gets a name out of its box, and numel counts its letters. cellfun does the same with all the cells at once.","titulo":"Box by box"}}
```

On each pass, `names{k}` gets a name out of its box, and `numel` counts its letters: 3, 4 and 5. `cellfun` does the same in one line: it applies a function to each cell and puts the results together. The `@` in front of `numel` passes `cellfun` the **function** itself instead of calling it; you will see this in depth in *Anonymous functions and scopes*.

Before `string` existed, lists of words were stored this way, in cell arrays of `char`. That is why many MATLAB functions return them, as `split` does with a `char` in the chapter *Text: char and string*. Today, for a list of texts, a `string` vector is more convenient.

### 3 · A structure: fields with names

```matlab
student.name = 'Ana';
student.grades = [7 5 9];
student.age = 17;
student
m = mean(student.grades)
student.age = student.age + 1;
field_names = fieldnames(student)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-3.json","config":{"etiqueta":"struct · fields · fieldnames","idea":"When you assign student.name, MATLAB creates the structure with that field. Each new assignment adds a field. You use a field like any variable, and fieldnames tells you which ones there are.","titulo":"Ana's record"}}
```

The first line **creates** the structure: `student` didn't exist, and it starts out with one field, `name`. Each of the following lines **adds** a field to it. The Command Window shows it like a record card, one field per line.

You use a field like any other variable: `student.grades` is a vector, and `mean(student.grades)` gives its average, `7`. `student.age = student.age + 1` reads the field and writes it again. And `fieldnames` returns the names of the fields in a cell array, a 3×1 column.

### 4 · Creating a structure all at once, and variable fields

```matlab
p = struct('x', 3, 'y', 4);
d = sqrt(p.x^2 + p.y^2)
field = 'y';
p.(field) = 10
exists = isfield(p, 'z')
p = rmfield(p, 'x')
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-4.json","config":{"etiqueta":"struct(…) · p.(field) · isfield · rmfield","idea":"struct creates the structure all at once, with name and value pairs. With a name in parentheses, the field can come from a variable. isfield asks whether a field exists, and rmfield removes it.","titulo":"A point in the plane"}}
```

`struct` creates the structure in one line, with name and value pairs: the point (3, 4), which is at a distance of **5** from the origin. `p.(field)`, with the name in parentheses, uses whatever the variable `field` holds as the name of the field: since it is `'y'`, it changes `p.y`. These are called **dynamic field names**, and they are useful when you don't know the name of the field at the time you write the program, for example because it comes from a file.

`isfield` asks whether a field exists, and `rmfield` returns the structure without it. Notice that you have to store the result, `p = rmfield(p, 'x')`: as with the arguments of functions, `rmfield` doesn't touch the `p` it receives, but returns a new one.

### 5 · A vector of structures

:::{tip} Predict
After the first four lines, how many elements does `students` have? What does `[students.grade]` give?
:::

```matlab
students(1).name = 'Ana';
students(1).grade = 7;
students(2).name = 'Luis';
students(2).grade = 9;
n = numel(students)
all_grades = [students.grade]
[~, i] = max(all_grades);
best = students(i).name
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-5.json","config":{"etiqueta":"vector of structures · [s.field]","idea":"A vector of structures is a row of records, all with the same fields. students.grade gives the grade of every record, and the square brackets join them into a vector.","titulo":"A row of records"}}
```

`students` is a vector of **2** structures, a row of records. They all have the same fields: as soon as `students(2)` is created, it already has `name` and `grade`, although they are empty until something is assigned to them.

`students.grade`, with a vector of structures, gives the grade of **each** record, one after another, and the square brackets join them: `all_grades` is `[7 9]`. With that, `max` finds the best grade and its position, and `students(i).name` reads the name on that record: `'Luis'`.

### 6 · Structures are copied too

```matlab
point.x = 1;
point.y = 2;
other = point;
other.x = 100;
point.x
p2 = moveBy(point, 5)

function p = moveBy(p, d)
    p.x = p.x + d;
    p.y = p.y + d;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-6.json","config":{"etiqueta":"copy · structure as an argument","idea":"other = point copies the whole structure: changing other doesn't change point. When you pass it to a function, the function receives a copy, changes it and returns it.","titulo":"To each its own record"}}
```

`other = point` makes a **copy** of the whole structure, with all its fields. Changing `other.x` doesn't change `point.x`, which is still 1. It is the same thing that happened with vectors in the chapter *Vectors*.

And the same goes for calling a function: `moveBy` receives a copy of `point`, changes it and returns it, and the result goes to `p2`. `point` doesn't notice. Structures are very useful for passing a lot of data to a function together, in a single argument.

::::{div}
:class: afondo
### 7 · Some traps and one more container

```matlab
c = {1, 2, 3};
s = struct('name', {'Ana', 'Luis'})
v = cell2mat(c)
d = dictionary(["Ana" "Luis"], [7 9]);
grade = d("Luis")
c + 1
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-cells-and-structures-7.json","config":{"etiqueta":"in depth · struct with cell arrays · dictionary","idea":"If you give struct a cell array as a value, you get a vector of structures, one per cell. cell2mat joins the numbers of a cell array into a vector. A dictionary finds a value by its key. And you can't do arithmetic with a cell array.","titulo":"Containers with a surprise"}}
```

`struct('name', {'Ana', 'Luis'})` doesn't create **one** structure with a cell array inside, but **two** structures, one per cell: `s` is 1×2. That is the rule for `struct`: a cell array as a value deals its cells out among several elements. To actually store a cell array in a field, you have to put it inside another one: `struct('name', {{'Ana', 'Luis'}})`.

`cell2mat` joins the numbers of a cell array into an ordinary vector, `[1 2 3]`, if they all fit.

A **`dictionary`**, available since version R2022b, stores pairs, each with a **key** and a **value**: here, each name with its grade. `d("Luis")` looks up the key and gives its value, `9`, without going through the list. It is what Python calls a dictionary. Before that, people used `containers.Map`, which still works.

And the last line is an error: a cell array isn't a number, even if it stores numbers, and you can't add 1 to it. You have to get the numbers out first, with `cell2mat(c) + 1`, or work with a vector from the start.
::::

:::{admonition} The same idea in three languages
:class: seealso
Containers for different kinds of data:

| | MATLAB | Python | Julia |
|---|---|---|---|
| List of different things | cell array: `{'Ana', [7 5 9], 17}` | list: `['Ana', [7, 5, 9], 17]` | vector of `Any`: `Any["Ana", [7, 5, 9], 17]` |
| Get element 1 | `c{1}` | `c[0]` | `c[1]` |
| Record with fields | structure: `s.name = 'Ana'` | dictionary `s['name']` or class | `NamedTuple`: `(name = "Ana",)` or `struct` |
| Key and value | `dictionary` | `dict` | `Dict` |
| Is it copied on assignment? | yes | no: the two variables are the same object | not if it is mutable |

Once again, look at the last row. In MATLAB, `b = a` copies the cell array or the structure. In Python, `b = a` makes the two names point to the same list: changing `b` changes `a`.
:::

## Connections

- Cell arrays and structures can store anything, including other cell arrays and structures. That is how nested data is represented, like the data that comes from a JSON file: `jsondecode` turns it into structures.
- A `dictionary` and a table both look things up by name. The tables in the next chapter are like a vector of structures laid out in columns, and they are easier to filter and to sort.
- The classes in the chapter *Your own classes* are structures with rules: their fields are called properties, and they come with functions of their own.

## What is still missing

A vector of structures stores a row of records, but looking at everybody's grades, filtering them or sorting by name is awkward: you have to join the fields with square brackets every time. Real-world data, like the data in a spreadsheet, comes in rows and in columns with names. Does MATLAB have something like that? That is the next chapter, *Tables*.

## Exercises

1. **The box or what's inside.** With `c = {10, 'hello', [1 2 3]}`, what class are `c{3}` and `c(3)`? What does `c{3}(2)` give?

2. **Trace by hand.** What size is `c` after `c = {}; c{3} = 'x';`? What is in `c{1}`?

3. **A book's record.** Create a structure `book` with the fields `title`, `author` and `year`, first field by field and then with `struct` in one line.

4. **The class average.** With the vector of structures `students` from section 5, calculate the average of the grades in one line.

5. **Counting letters.** With `words = {'sun', 'moon', 'universe'}`, use `cellfun` to find out how many have more than 4 letters.

6. **Does it change?** After `a.v = [1 2]; b = a; b.v(1) = 9;`, what is `a.v`?

::::{div}
:class: afondo
7. **A cell array inside a field.** What size is `struct('x', {1, 2, 3})`? What about `struct('x', {{1, 2, 3}})`?

8. **Grades by name.** Create a `dictionary` with three students and their grades. How do you add a fourth student? And how do you find out whether a name is in it?
::::

## Answers

1. `c{3}` is a `double`, the vector `[1 2 3]`. `c(3)` is a 1×1 `cell`. `c{3}(2)` gets the vector out of its box and then reads its box 2: `2`.

2. `c` is 1×3: it grows up to cell 3, and the first two are left with `[]`, an empty 0×0 matrix.

3. Field by field: `book.title = 'Dubliners'; book.author = 'Joyce'; book.year = 1914;`. In one line: `book = struct('title', 'Dubliners', 'author', 'Joyce', 'year', 1914)`.

4. `mean([students.grade])` gives `8`.

5. `sum(cellfun(@numel, words) > 4)` gives `1`: only `'universe'`, with 8 letters.

6. `a.v` is still `[1 2]`: `b = a` made a copy of the structure.

::::{div}
:class: afondo
7. `struct('x', {1, 2, 3})` is a 1×3 vector of structures, with `x` equal to 1, 2 and 3. `struct('x', {{1, 2, 3}})` is a single structure, 1×1, whose field `x` is the cell array `{1, 2, 3}`.

8. `d = dictionary(["Ana" "Luis" "Marta"], [7 9 6]);` creates the dictionary. `d("Pablo") = 8;` adds an entry, and `isKey(d, "Pablo")` gives `1`.
::::
