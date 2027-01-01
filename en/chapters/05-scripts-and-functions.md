---
title: Scripts and functions
subtitle: Giving a piece of a program a name
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In a cookbook, the lasagna recipe doesn't explain all over again how to make béchamel. It says “make a béchamel”, and béchamel has its own page. The cook puts in milk, flour and butter, and gets the sauce back. What happens inside that saucepan doesn't touch the lasagna dish.

## The question

How do you store a piece of a program under a name, to use it again and again with different data? And why is it that what happens inside that piece doesn't mess up the variables outside?

## The idea

MATLAB stores programs in `.m` files, and there are two kinds:

- A **script** is a list of lines, nothing more. Running it is like typing them one by one in the Command Window: it uses the variables in the workspace and leaves its own there. All the programs in the previous chapters were scripts.
- A **function** starts with a line that says what it is called, what it receives and what it returns: `function m = average(v)`. You **call** it by its name with some data, `average(grades)`, and it returns a result.

The difference is in the memory. A script works in the workspace of whoever runs it. A function has **its own**, which starts out empty when the function is called and disappears when it finishes.

:::{important} Each call, its own workspace
When you call a function, MATLAB opens a new workspace for it and copies the **arguments** into it. The function does its calculations with its own variables. When it finishes, the only thing that comes back from all that is what the function **returns**. The viewers in this chapter show the call as a separate box, below the main program, for as long as it lasts.
:::

## Building it

### 1 · Your first function

:::{tip} Predict
The program calculates the average of four grades with a function. When it finishes, which variables will there be in the workspace: only `grades` and `m`, or `v` and `total` as well?
:::

```matlab
grades = [7 5 9 8];
m = average(grades)

function m = average(v)
    total = sum(v);
    m = total / numel(v);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-and-functions-1.json","config":{"etiqueta":"function · call · returns","idea":"Line 2 calls average and waits. The function works in its own box, with v and total. When it reaches its end, it returns m, and the box disappears.","titulo":"A function with a name"}}
```

Only `grades` and `m` are left. The first line of the function is its **header**, and it reads from right to left: the function `average` receives a value, which it calls `v`, and returns whatever `m` is when it finishes. When you call it with `average(grades)`, `v` receives a copy of `[7 5 9 8]`. Inside, `total` is 29 and `m` is 7.25. On reaching the `end`, the function returns `m` and its workspace disappears, with `v` and `total` in it.

The names inside don't have to match the ones outside. The function doesn't know that the vector is called `grades` in the main program: to the function, it is `v`. And the `m` inside and the `m` outside are two different variables, even though they have the same name. The `m = average(grades)` on line 2 stores what the function returns in the `m` outside.

You can write a function in two places:

- **At the end of a script**, as here. It is a **local function**: only that file can use it. Each local function closes with its own `end`, and the script has to have at least one line outside the functions. MATLAB has allowed this since version R2016b. Up to R2023b, local functions had to go at the end of the file; starting with R2024a, they can go anywhere, but in this book they will always go at the end.
- **In its own file**, `average.m`, which starts with the header. That way any program can use it. MATLAB finds the function by the name of the **file**, not the one in the header, so it's best for the two to match. The chapter *Projects, packages and the path* explains where MATLAB looks for those files.

### 2 · What happens inside stays inside

:::{tip} Predict
The main program has a variable `total` equal to 100, and the function uses another one with the same name. After the call, what is the main program's `total`: 100 or 6?
:::

```matlab
total = 100;
d = twice(3)
total

function r = twice(x)
    total = 2 * x;
    r = total;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-and-functions-2.json","config":{"etiqueta":"scope · local variables","idea":"There are two total variables: the main program's, which is 100, and the function's, which is 6. They live in different workspaces and never touch each other.","titulo":"Two totals that have never met"}}
```

It is **100**. The function's `total` is a **local** variable: it is created in the call, has the value 6 and disappears when the call ends. The main program's `total` never notices a thing. In the viewer you see both at the same time, each in its own box.

This is what makes functions useful. You can use `twice` without knowing which names it uses internally, and write it without fear of messing up the variables of whoever calls it. The function communicates with the outside only through its arguments, which come in, and its outputs, which go out.

### 3 · Several outputs

A function can return several results. In the header, the outputs go in square brackets:

```matlab
temps = [14 19 11 23 17];
[high, low] = extremes(temps)
only = extremes(temps)

function [high, low] = extremes(v)
    high = max(v);
    low = min(v);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-and-functions-3.json","config":{"etiqueta":"[a, b] = f(x) · nargout","idea":"With two names in square brackets, the function returns its two outputs. With just one, it returns only the first: the second is calculated, but it is lost.","titulo":"The highest and the lowest"}}
```

`[high, low] = extremes(temps)` collects both outputs: 23 and 11. `only = extremes(temps)` asks for **one**, so it receives the first, the 23, and the 11 is lost. Inside the function, `nargout` tells you how many outputs were requested in each call: 2 in the first, 1 in the second. The viewer mentions it when the function returns.

Many MATLAB functions work this way. `max` returns the highest value and, if you ask it for a second output, its position: `[value, where] = max(temps)` gives `23` and `4`. To keep only the second, you throw the first away with a tilde: `[~, where] = max(temps)`.

### 4 · Deciding inside a function: return

All the control structures from the previous chapter work inside a function. And there is one more: `return`, which ends the function right then.

:::{tip} Predict
With a 9.5, does the function get to the second `if`?
:::

```matlab
label = rate(9.5)
label = rate(4)

function t = rate(n)
    if n >= 9
        t = 'excellent';
        return
    end
    if n >= 5
        t = 'pass';
    else
        t = 'fail';
    end
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-and-functions-4.json","config":{"etiqueta":"if inside · return","idea":"With 9.5, the condition of the first if is met, t is 'excellent' and return ends the function: the second if isn't even looked at. With 4, the function goes all the way to its end.","titulo":"Leaving by the back door"}}
```

It doesn't. With 9.5, `t` is `'excellent'` and `return` ends the function right there: the second `if` isn't even looked at. With a 4, the function takes the long way, through both `if`s, and leaves by its `end` with `t` equal to `'fail'`.

In MATLAB, `return` has no value after it. What the function returns is always whatever its outputs are at the moment it finishes, whether through the `end` or through a `return`. That is why, before leaving, every output that was requested has to have a value. If it doesn't, the call ends with an error.

### 5 · Arguments arrive as copies

:::{tip} Predict
The function adds 1 to each box of `v`. After calling it with `grades`, what is `grades`: `[4 6 8]` or `[5 7 9]`?
:::

```matlab
grades = [4 6 8];
raised = bump(grades)
grades

function v = bump(v)
    v = v + 1;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-and-functions-5.json","config":{"etiqueta":"arguments · copy","idea":"The function changes its v, which is a copy of grades. When it finishes, it returns the changed copy, which goes to raised. grades stays the same.","titulo":"Changing the copy"}}
```

`grades` is still `[4 6 8]`. The function receives a **copy** of `grades` in `v`, changes the copy and returns it. The result goes to `raised`, which is `[5 7 9]`. If you wanted to change `grades`, you would have to write `grades = bump(grades)`. That is how you modify a variable with a function in MATLAB: the function returns it, and you store it over the old one.

Copying a huge vector in every call would be slow, and MATLAB doesn't do it: the copy is only really made if the function changes the argument. You will see this in the chapter *Copy-on-write*. What matters now is that, for you, each argument behaves like a copy.

If you call a function with fewer arguments than it expects, MATLAB doesn't complain when you call it, but when it **uses** the missing one. If you called `twice` with no argument, the error would come on the line `total = 2 * x`: `Not enough input arguments.`

::::{div}
:class: afondo
### 6 · Validating the arguments: the arguments block

A function can declare, at the beginning, what its arguments have to be like: their size, their class, the conditions they must meet and a default value for the ones that aren't passed. This is the `arguments` block, which has existed since version R2019b.

```matlab
a = rectArea(3, 2)
b = rectArea(4)
c = rectArea(-1, 2)

function A = rectArea(base, h)
    arguments
        base (1,1) double {mustBePositive}
        h (1,1) double {mustBePositive} = base
    end
    A = base * h;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-and-functions-6.json","config":{"etiqueta":"in depth · arguments","idea":"rectArea(4) doesn't pass the height, so h is the same as the base: a square. rectArea(-1, 2) never gets into the function: the arguments block stops it at the door.","titulo":"Checking at the door"}}
```

Each line of the block describes one argument. `(1,1)` requires it to be a single number, `double` is its class, and `{mustBePositive}` requires it to be greater than zero. The `= base` for the height, `h`, is its **default value**: if the call doesn't pass a height, `h` is the same as the base. That is why `rectArea(4)` gives `16`, the area of a square. In the viewer, on entering that call, `h` is already 4: the default value is set before the first line of the body.

The third call never gets into the function. The `arguments` block checks the arguments before running anything, sees that −1 isn't positive and gives an error that says which one fails. Without the block, the function would happily calculate an area of −2.

Before R2019b, these checks were written by hand, with an `if` at the beginning of the function, and default values with `nargin`, which tells you how many arguments the call received: `if nargin < 2, h = base; end`. You will see `nargin` in a lot of MATLAB code. And a function can have, right below the header, a few comment lines: they are its **help**, which is what `help rectArea` prints.
::::

:::{admonition} The same idea in three languages
:class: seealso
Defining and calling a function:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Define | `function m = average(v) … end` | `def average(v): … return m` | `function average(v) … return m end` |
| Several outputs | `function [a, b] = f(x)` | `return a, b` | `return a, b` |
| Collect them | `[a, b] = f(x)` | `a, b = f(x)` | `a, b = f(x)` |
| Default value | `arguments` block or `nargin` | `def f(a, b=1):` | `f(a, b=1)` |
| If the function changes a vector it received | it changes its copy | it changes the one outside | it changes the one outside |

The last row is the big difference. In Python and in Julia, a function that receives a list or a vector works with **the very same one**, and if the function modifies it, the change shows outside. In MATLAB, each argument behaves like a copy: to change a variable with a function, you return it and store it over the old one.
:::

## Connections

- The MATLAB functions you have used so far, such as `sum`, `max` and `numel`, are functions like yours: they receive arguments and return outputs. Some, like `max`, return more if you ask them to.
- Anonymous functions, which fit on one line, like `f = @(x) x.^2`, and the rules about which variables each function sees, come in the chapter *Anonymous functions and scopes*.
- Why copying an argument costs nothing until you change it is the topic of *Copy-on-write*. And in *Value versus handle* you will see the objects that really are shared.
- Checking that a function does what it should, with automated tests, is the topic of the chapter *Errors and testing*.

## What is still missing

With functions, you can now organize your programs into pieces with names. But all the pieces work with numbers: vectors of grades, temperatures, areas. What if the data is a name, a sentence or the contents of a text file? You have already seen text between single quotes, like `'excellent'`, but MATLAB has two ways of storing text, and they don't behave the same way. That is the beginning of Part II, *Text: char and string*.

## Exercises

1. **From Celsius to Fahrenheit.** Write a function `f = fahrenheit(c)` that converts degrees Celsius to Fahrenheit with F = 9/5 · C + 32. Check that `fahrenheit(100)` gives 212 and `fahrenheit(37)` gives 98.6.

2. **Trace by hand.** What does this program print?

   ```matlab
   x = 5;
   y = triple(x)
   x

   function x = triple(x)
       x = 3 * x;
   end
   ```

3. **Sum and product.** Write a function with two outputs, `[s, p] = sumprod(v)`, that returns the sum and the product of a vector. What does `[s, p] = sumprod([2 3 4])` give? What about `s = sumprod([2 3 4])`?

4. **Is it even?** Write a function `r = isEven(n)` that returns 1 if `n` is even and 0 if it isn't. What class is the result if you write `r = mod(n, 2) == 0`?

5. **The variables that are left.** After running the program in section 3, which variables are in the workspace? Where was the function's `v`?

6. **An error in time.** What happens when you type `m = average()`, with the function from section 1? On which line does MATLAB stop?

::::{div}
:class: afondo
7. **A default greeting.** Write a function `greet(name)` that prints `Hello, ` and the name with `fprintf`. If it is called with no argument, `greet()`, it should greet `world`. Do it twice: with `nargin` and with an `arguments` block.

8. **The closed door.** What does `rectArea(2, 0)` do, with the function from section 6? What about `rectArea([1 2])`?
::::

## Answers

1. For example:

   ```matlab
   function f = fahrenheit(c)
       f = 9/5 * c + 32;
   end
   ```

   `fahrenheit(100)` gives `212` and `fahrenheit(37)` gives `98.6000`.

2. It prints `y = 15` and then `x = 5`. The function's `x` is a copy: the function triples it and returns it, and the result goes to `y`. The main program's `x` doesn't change.

3. With `s = sum(v);` and `p = prod(v);` inside the function, `[s, p] = sumprod([2 3 4])` gives `s = 9` and `p = 24`. `s = sumprod([2 3 4])` asks for a single output and gives only `s = 9`.

4. For example, `r = mod(n, 2) == 0;`. The result is of class `logical`: `isEven(7)` gives `0` and `isEven(8)` gives `1`.

5. `temps`, `high`, `low` and `only`. The `v` lived in the workspace of each call to `extremes`, and it disappeared along with the call.

6. MATLAB enters the function without complaining, and stops on the line `total = sum(v);`, the first one that uses `v`, with the error `Not enough input arguments.`

::::{div}
:class: afondo
7. With `nargin`:

   ```matlab
   function greet(name)
       if nargin < 1
           name = 'world';
       end
       fprintf('Hello, %s\n', name)
   end
   ```

   With `arguments`, the block `arguments`, `name = 'world'`, `end` replaces the `if`. Both print `Hello, world` with `greet()` and `Hello, Ana` with `greet('Ana')`. The function has no outputs, so its header has no `=`.

8. `rectArea(2, 0)` gives an error: 0 isn't positive, and the `arguments` block says so about the argument in position 2. `rectArea([1 2])` gives an error too, because the base has to be a single number, of size 1×1.
::::
