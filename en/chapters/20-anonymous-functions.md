---
title: Anonymous functions and scopes
subtitle: What a function stores when it is created, and where each variable lives
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In chapter 14 there was a detail that seemed minor. With `a = 2; f = @(x) a*x`, changing `a` to 5 afterward didn't change `f`: `f(3)` still gave 6. The anonymous function had kept the 2.

And in chapter 5, each function had its own workspace: the variables inside couldn't be seen outside, and the ones outside couldn't be seen inside. These are two sides of the same question: where each variable lives, and who can see it.

## The question

What exactly does an anonymous function store when it is created? Which variables can a function see, and which ones can't it see? Is there any way for a variable to survive between two calls, or for two functions to share one?

## The idea

Each function, when it runs, has its own **scope**: a workspace of its own, with its arguments and its variables. It is created with the call and disappears when the function finishes. A script, on the other hand, has no scope of its own: it uses the scope of whoever runs it.

An **anonymous function** is a function with a single expression that you create in the middle of the code, with `@(x) …`. If the expression uses a variable from outside, like `a`, MATLAB stores **a copy of its value** at that moment, together with the function. It is a photo: whatever happens to `a` later doesn't touch it.

:::{important} An anonymous function is a formula with a photo attached
`f = @(x) a*x` stores two things: the formula, `a*x`, and the value of `a` when it was created. It is the value semantics of the previous chapters, applied to functions. If you want `f` to use a different `a`, create `f` again, or pass `a` as an argument: `f = @(x, a) a*x`.
:::

## Building it

### 1 · The photo in an anonymous function

:::{tip} Predict
After `a = 5`, what will `f(3)` give? What about `g(3)`, created after the change?
:::

```matlab
a = 2;
f = @(x) a * x;
f(3)
a = 5;
f(3)
g = @(x) a * x;
g(3)
s = functions(f);
w = s.workspace{1}
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonymous-functions-1.json","config":{"etiqueta":"anonymous function · captured value","idea":"f is created when a is 2, and it keeps that 2. g is created when a is 5. Both have the same formula and give different results. functions shows what f stores internally.","titulo":"A formula with a photo"}}
```

`f` is created when `a` is 2, and it stores that 2. That is why `f(3)` gives 6 both before and after `a = 5`. `g` has exactly the same formula, but it is created when `a` is already 5: `g(3)` gives 15.

You don't see the photo when you type `f`: MATLAB shows only the formula, `@(x)a*x`. To see it, use `functions`, which returns a structure with what the function stores internally. Its field `workspace` has the captured variables: `w` is a structure with a single field, `a: 2`.

### 2 · Functions that receive functions

```matlab
square = @(x) x.^2;
apply = @(g, v) g(v);
apply(square, [1 2 3])
apply(@sqrt, [4 9])
b = 7;
r = fzero(@(x) x.^2 - b, 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonymous-functions-2.json","config":{"etiqueta":"functions as arguments","idea":"A function is just another value: you store it in a variable and pass it to another function. apply receives a function g and a vector, and calls g with the vector. fzero receives the function whose root it searches for.","titulo":"Passing a function as if it were a number"}}
```

In MATLAB, a function is a value like any other, of class `function_handle`. You store it in a variable and pass it to another function. `apply` receives a function `g` and a vector, and calls `g` with it: with `square` it gives `[1 4 9]`, and with `@sqrt` (the handle to a named function, written with `@` in front) it gives `[2 3]`.

That is what `fzero` did in chapter 14: it receives the function whose root it searches for. The anonymous function on the last line keeps `b = 7`, and `fzero` finds 2.6458, the square root of 7. That is how you pass **parameters** to a function that another one is going to call: inside the photo.

### 3 · Each function has its own space

```matlab
rate = 0.21;
p = withTax(100)
q = withTaxWrong(100)

function y = withTax(x)
    rate = 0.10;
    y = x * (1 + rate);
end

function y = withTaxWrong(x)
    y = x * (1 + rate);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonymous-functions-3.json","config":{"etiqueta":"scopes · local variables","idea":"withTax has its own rate, which isn't the one outside: creating it doesn't change the main program's. withTaxWrong tries to use the rate outside, and can't see it: each function sees only its arguments and its own variables.","titulo":"Two rates that never touch"}}
```

Inside `withTax`, `rate = 0.10` creates a **local** variable, in the workspace of the call. The main program's `rate` is still 0.21: they are two different variables with the same name. `p` is 110.

`withTaxWrong` doesn't create any `rate`, and expects to use the one outside. It can't: a function sees only its arguments and what it creates itself. MATLAB stops with an error: *Unrecognized function or variable 'rate'.* The solution is to pass the rate as an argument, `withTaxWrong(100, rate)`, or to create an anonymous function that takes it along in its photo.

### 4 · Variables that survive: persistent

:::{tip} Predict
`visits` is called three times. What does each call return?
:::

```matlab
visits()
visits()
n = visits()

function n = visits()
    persistent k
    if isempty(k)
        k = 0;
    end
    k = k + 1;
    n = k;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonymous-functions-4.json","config":{"etiqueta":"persistent","idea":"The variables of a function disappear when the call ends, except the persistent ones: k stays stored with the function, and the next call finds it as the previous one left it.","titulo":"A function that counts its visits"}}
```

Normally, everything in a call disappears when it ends. A **persistent** variable is the exception: `persistent k` stores it with the function, between one call and the next. The first time it starts out empty, `[]`, and the `if isempty(k)` sets it to 0. After that, `k` gets back the value the previous call left.

So the three calls return 1, 2 and 3. The variable `k` can't be seen from outside, or from any other function: it belongs to `visits`, and only to it. It is lost when you close MATLAB. And one detail we have checked: with a local function in a script, like this one, `clear visits` doesn't reset it, and a fourth call gives 4.

### 5 · A handle inside the photo

```matlab
h = BoxH(1);
f = @() h.content;
f()
h.content = 7;
f()
a = Box(1);
g = @() a.content;
a.content = 7;
g()
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonymous-functions-5.json","config":{"etiqueta":"capturing a handle","idea":"The photo in f stores h, which is a handle: something to get hold of the box, not the box itself. When the box changes, f sees it. The photo in g stores a, a value: the box just as it was.","titulo":"The photo of a handle"}}
```

This is the answer to the question the previous chapter left open. The photo in `f` stores `h`, just as it would store a number. But `h` is a **handle** (with the classes `BoxH` and `Box` from chapter 19): what goes in the photo is the handle, not the box. When the box changes, `f` gets to it through the same handle and sees the change: the second call gives 7.

With the value `Box`, the photo stores the whole box, just as it was. Changing `a` later doesn't touch it, and `g()` still gives 1. The rule is always the same: the photo keeps the value of the variable. What differs is what that value is when the variable is a handle.

::::{div}
:class: afondo
### 6 · Nested functions: a shared scope

There is one kind of function that does share variables with another: the **nested function**, written *inside* another function, before its `end`. It sees and changes the variables of the function that contains it. And if you return a handle to it, the handle takes that scope along, live and not as a photo:

```matlab
c = newCounter();
c()
c()
d = newCounter();
d()

function f = newCounter()
    n = 0;
    f = @next;
    function r = next()
        n = n + 1;
        r = n;
    end
end
```

This program has no viewer: the book's trace generator can't go into nested functions. What MATLAB gives is in the checks for this chapter: `c()` returns 1 and then 2, and `d()` returns 1.

Each call to `newCounter` creates a new scope, with its own `n = 0`, and returns a handle to the function `next` of **that** scope. `c` and `d` are two independent counters, each with its own `n`. Unlike an anonymous function, `next` doesn't store a photo of `n`: each call changes it, and the following one sees the change. It is what other languages call a ***closure***.

There is one last way of sharing: `global` variables, which can be seen from any function that declares them. They work, but any part of the program can change them without warning, and the errors they cause are hard to find. It is almost always better to pass the data as arguments, or to store it in a handle object.
::::

:::{admonition} The same idea in three languages
:class: seealso
`a = 2`, a function that uses `a`, and then `a = 5`:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Anonymous function | `f = @(x) a*x` | `f = lambda x: a*x` | `f = x -> a*x` |
| `f(3)` after `a = 5` | **6**: it stores the value | **15**: it stores the variable | **15**: it stores the variable |
| Making it keep the value | (it already does) | `lambda x, a=a: a*x` | `let a = a; x -> a*x end` |
| Functions created in a loop | each one has its own value | all of them see the last value | each pass has its own variable |
| Variable that survives | `persistent` | attribute or *closure* | *closure* or `const Ref` |

Checked for this book with Python 3 and Julia: in both, `f(3)` gives 15. Python reads `a` when the function is **called**, not when it is created; that is why three `lambda: i` created in a loop all give the last `i`. MATLAB is, once again, the one with value semantics.
:::

## Connections

- Anonymous functions, `fzero` and the first `a = 2` come from *Equations and optimization*.
- The workspaces of functions, from *Scripts and functions*.
- The classes `Box` and `BoxH`, from the previous chapter.

## What is still missing

`f = @(x) a*x` stored exactly the 2 that `a` had. But what exactly is a 2 to MATLAB? In chapter 1, 0.1 + 0.2 didn't give 0.3, and in chapter 17, the sum in a loop and `sum` disagreed in the eighth decimal place. How do you store a decimal number in 8 bytes? Why does `int8(200)` give 127? When is a `single`, an `int32` or a `double` the right choice? That is the last chapter of Part IV: *Precision and numeric types*.

## Exercises

1. **The photo.** `k = 3; f = @(x) x + k; k = 10;`. What does `f(1)` give?

2. **The area.** Write an anonymous function `circArea` that calculates the area of a circle of radius `r`, and that works with a vector of radii. What does `circArea([1 2])` give?

3. **What's wrong?** A script defines `g = 9.81;` and then calls a local function `fall(t)` that calculates `0.5 * g * t^2`. It gives an error. Why? Fix it in two ways.

4. **A cell array of functions.** What does `cellfun(@(g) g(0), {@sin, @cos, @(x) x.^2})` give?

5. **A photo of a function.** `f = @(x) x.^2; g = @(x) f(x) + 1; f = @(x) 0;`. What does `g(3)` give?

6. **From text to function.** `a = 2; f = @(x) a*x; h = str2func(func2str(f));`. What happens with `h(3)`? Why?

::::{div}
:class: afondo
7. **Two counters.** With `newCounter` from section 6: `c = newCounter(); d = newCounter(); c(); c(); d();`. What do `c()` and `d()` return on the next call?

8. **How much a photo weighs.** `data = rand(1, 1e7); f = @(x) x + data(1); clear data`. Is the memory of `data` freed? What about with `g = @(x) x + 1`?
::::

## Answers

1. 4. `f` keeps the value `k` had when `f` was created, 3. The 10 comes too late.

2. `circArea = @(r) pi * r.^2`, with the dot so that it works with vectors: `circArea([1 2])` gives `[3.1416 12.5664]`.

3. The function has its own workspace and doesn't see the script's `g`: the error is *Unrecognized function or variable 'g'.* You fix it by passing `g` as an argument, `fall(t, g)`, or with an anonymous function that takes it along in its photo: `fall = @(t) 0.5 * g * t.^2`, created after `g = 9.81`.

4. `[0 1 0]`: sin(0), cos(0) and 0².

5. 10. `g` is created when `f` is `x.^2`, and its photo stores **that** `f`. Changing `f` later doesn't change the one inside `g`.

6. It gives an error: *Unrecognized function or variable 'a'.* `func2str` returns only the text of the formula, `@(x)a*x`, without the photo. `str2func` creates a new function from that text, and its photo is empty: it has no `a`.

::::{div}
:class: afondo
7. `c()` returns 3 and `d()` returns 2. Each counter has its own `n`: `c` was at 2 and `d` at 1.

8. No: the photo in `f` stores a copy of all of `data`, 80 MB, even though it only uses `data(1)`. The memory stays in use for as long as `f` exists. `g` doesn't use `data`, so it stores nothing: MATLAB captures only the variables that appear in the expression. If you only need one number, it's better to get it first: `d1 = data(1); f = @(x) x + d1`.
::::
