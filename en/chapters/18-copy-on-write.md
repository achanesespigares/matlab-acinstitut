---
title: Copy-on-write
subtitle: Why b = a copies nothing, until it has to
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Since chapter 2, one rule has run through the whole book: in MATLAB, `b = a` makes a **copy**. If you then change `b`, `a` doesn't notice. And the same goes for functions (chapter 5): they receive a copy of their arguments, and whatever they do with it doesn't touch the variable outside.

It is a convenient rule, because nobody changes your data behind your back. But in the previous chapter, when a vector kept growing, we saw what copying costs. If every `b = a` really copied, passing a vector of a million boxes to a function would cost an 8 MB copy on every call. But it doesn't.

## The question

Does MATLAB copy the data every time you write `b = a`, or every time you call a function? If it doesn't, how does it make sure that `a` doesn't change when you change `b`?

## The idea

MATLAB uses a clever trick. When you write `b = a`, it does **not copy** the boxes: it points `b` to the same memory as `a` and makes a note that this memory has two owners. As long as both of them only read, nothing more is needed.

The moment one of the two is about to **write** to a box, MATLAB finally makes the copy, and writes to it. This is **copy-on-write**: the copy is put off until the last moment, and if nobody writes, it is never made.

:::{important} For you, everything happens as if it were copied
Copy-on-write doesn't change what your program does: `b = a` still behaves like a copy, and whatever you do to `b` will never show in `a`. What changes is **when** you pay for the copy, and whether you pay for it at all. That is why you can pass an enormous vector to a function without fear, as long as the function only reads it.
:::

## Building it

### 1 · Two names, one memory

:::{tip} Predict
After `b = a` and `c = a`, how many times are the four boxes stored in memory? What about after `b(2) = 0`?
:::

```matlab
a = [10 20 30 40];
b = a;
c = a;
b(2) = 0;
a
b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copy-on-write-1.json","config":{"compartir":true,"etiqueta":"b = a · copy-on-write","idea":"b = a and c = a copy nothing: the three names share the same boxes. When you write to b, MATLAB copies the boxes of b, and only those.","titulo":"Three names, one memory"}}
```

After `b = a` and `c = a`, the four boxes are stored **only once**, and three names point to them. The viewer marks it with “shares memory with…”.

`b(2) = 0` is about to write to `b`. If it wrote to the shared memory, `a` and `c` would change too, and that can't happen. So MATLAB first copies the boxes, gives the copy to `b` and writes to it. `a` and `c` go on sharing the memory from before, which nobody has touched: `a` and `c` are `[10 20 30 40]`, and `b` is `[10 0 30 40]`.

### 2 · Functions read without copying

```matlab
grades = [4 7 5.5 9];
m = average(grades)
raised = passAll(grades)
grades

function m = average(v)
    m = sum(v) / numel(v);
end

function v = passAll(v)
    v(v < 5) = 5;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copy-on-write-2.json","config":{"compartir":true,"etiqueta":"arguments · copy-on-write","idea":"Passing an argument copies nothing: v shares the memory of grades. average only reads, and never copies. passAll writes to v, and at that moment there is a copy; grades, outside, doesn't change.","titulo":"Reading is free; writing isn't"}}
```

When line 2 calls `average`, the `v` inside it shares the memory of `grades`, the variable outside. `average` only reads: it adds up and counts. So nothing is copied in the whole call, and the average is 6.3750.

`passAll` does write: `v(v < 5) = 5` changes the first grade. At that moment, and not before, MATLAB copies the boxes of `v`. The function returns `[5 7 5.5 9]`, and `grades`, outside, stays the same. It is the rule from chapter 5, “functions receive a copy”, but with the copy made only when it is needed.

### 3 · Reassigning isn't writing

:::{tip} Predict
Here `x` changes value after `y = x`. Is any copy made?
:::

```matlab
x = [1 2 3];
y = x;
x = x * 2;
y
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copy-on-write-3.json","config":{"compartir":true,"etiqueta":"reassign · new memory","idea":"x = x * 2 doesn't write to the boxes of x: it calculates a new vector, in new memory, and gives it the name x. y is left alone with the memory from before. There is no copy-on-write.","titulo":"A new value isn't a copy"}}
```

`x * 2` doesn't touch the boxes of `x`: it calculates a **new** vector, `[2 4 6]`, in new memory. Then `x = …` gives that name to the new vector. The memory from before hasn't changed, and now it belongs only to `y`, which is still `[1 2 3]`.

There is no copy-on-write here, because nobody writes inside shared memory. The copy is triggered by changing **one part** of a shared variable (a box, a field, the contents of a cell), not by giving it a whole new value.

### 4 · Structures: only what changes is copied

```matlab
s.name = "Ana";
s.grades = [7 5 9];
t = s;
t.grades(2) = 10;
s.grades
t.grades
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copy-on-write-4.json","config":{"compartir":true,"etiqueta":"structures · copy-on-write","idea":"t = s shares the whole structure. When one of t's grades changes, MATLAB copies only what is needed to keep s from changing: s.grades is still [7 5 9].","titulo":"A half-copied record"}}
```

`t = s` doesn't copy the structure: `t` and `s` share everything. `t.grades(2) = 10` writes to one part of `t`, and MATLAB makes the copy. But it isn't a full copy. Internally, each field of a structure is a separate value, with its own memory, and only what is needed for writing gets copied: the field `grades`. The name `"Ana"` is still stored just once for both.

The result is the usual one: `s.grades` is still `[7 5 9]`, and `t.grades` is `[7 10 9]`. The values don't show that only the field that changes is copied; the time does, and the next section measures it.

### 5 · Measuring the copy

You can't see copy-on-write in the values, which is exactly the point. You can see it in the **time**. With a vector of ten million boxes, 80 MB, you can measure how long each step takes:

```matlab
a = rand(1, 1e7);
tic; b = a; toc        % a copy?
tic; b(1) = 0; toc     % the first write
tic; b(2) = 0; toc     % the second
```

This program has no viewer, because the times change from one computer to another and from one run to another. The ones in the table came from MATLAB R2026b on a GitHub computer, with a single core; each one is the median of five measurements, made inside functions.

| Step | Time |
|---|---|
| `b = a` | 0.02 ms |
| `b(1) = 0`, the first write | 42 ms |
| `b(2) = 0`, the second | 0.02 ms |
| Calling a function that only **reads** the vector | 0.1 ms |
| Calling a function that **writes** to it | 46 ms |
| `t.a(1) = 0`, with `t = s` and two fields of 80 MB | 42 ms |
| The same with a separate vector of 80 MB | 43 ms |

`b = a` with 80 MB is instantaneous: nothing is copied. The **first** write takes about two thousand times longer, 42 ms: that is the copy. The second is instantaneous again, because `b` now has its own memory.

The same thing happens with functions: one that only reads the vector takes a tenth of a millisecond, and one that writes to **one** box takes 46 ms. And in the structure, writing to an 80 MB field takes as long as copying a separate 80 MB vector: MATLAB copies the field that changes, not the other one.

::::{div}
:class: afondo
### 6 · Writing in place

Sometimes a function has to change a large vector and nobody needs the original. With copy-on-write, the first write inside the function would copy the 80 MB, for nothing.

```matlab
a = [1 2 3];
a = scale(a)

function x = scale(x)
    x = x .* 1.1;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copy-on-write-5.json","config":{"compartir":true,"etiqueta":"in depth · in place","idea":"The output of scale is stored in the same variable that goes in, a. Inside a function, MATLAB can take advantage of this: since the old value of a won't be used again, it works on the same memory, without a copy.","titulo":"a = scale(a)"}}
```

Look at the pattern: the function is `x = scale(x)`, with the same variable as input and output, and you use it as `a = scale(a)`. Since the old value of `a` isn't going to be used again, MATLAB can work **in place**, on the same memory. The MathWorks documentation calls this *in-place optimization*.

There are conditions. According to that documentation, MATLAB doesn't do it in scripts, on the command line, inside `eval` or inside a `try`, because if the function gave an error halfway through, the old value might still be needed. And it warns that some indexed assignments, like `X{i} = X{i}*1.1` in a cell array, also prevent it. This viewer runs the program as a script, so the optimization doesn't apply here. Measured inside a function, with 80 MB:

| Call | `x = x .* 1.1` | `x(1) = 0` |
|---|---|---|
| `a = scale(a)` or `a = put(a)`, in place | 5.6 ms | 0.06 ms |
| `b = scale(a)` or `b = put(a)`, to another variable | 40 ms | 42 ms |

With `x = x .* 1.1`, in place it takes 5.6 ms, which is what it costs to multiply ten million numbers; with the result in another variable it takes 40 ms, because another 80 MB has to be allocated. With `x(1) = 0` the difference is huge: 0.06 ms in place, versus the 42 ms of copy-on-write.

As an exception, the documentation gives an indexed assignment in a cell array, `X{i} = X{i}*1.1`. With a vector and `x(1) = 0`, R2026b does work in place, as the table shows. If a function like this matters in your program, don't assume it: measure it.
::::

:::{admonition} The same idea in three languages
:class: seealso
What happens with `b = a` and a slice of `a`:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| `b = a` | copies… on write | the same array | the same array |
| Changing `b(1)` | `a` doesn't change | `a` changes | `a` changes |
| Explicit copy | not needed | `b = a.copy()` | `b = copy(a)` |
| A slice, `a(2:3)` | copies | **view**: shares memory | copies (`@view` to share) |
| A function that changes its argument | doesn't change it outside | changes it outside | changes it outside (`f!`, by convention) |

MATLAB is the only one of the three with **value semantics**: a variable is its value, and nobody else can change it. Python and Julia work with **references**: two names can be the same array, and that is why Julia puts a `!` in the name of functions that change their arguments, like `sort!`, as a warning.
:::

## Connections

- `b = a` and the copy come from *Vectors and the colon operator*; functions and their arguments come from *Scripts and functions*.
- Structures and cell arrays, which are copied too, come from *Cells and structures*.
- The cost of copying when a vector grows comes from *Vectorizing*.

## What is still missing

With value semantics, a function can't change anything outside: if it wants to give back a change, it has to return it, and whoever calls it has to store it, as in `a = scale(a)`. But in chapter 10, a `Counter` object changed from inside a method, and `b = a` didn't copy it: the two names were **the same object**. How does that fit with everything in this chapter? When is a value the better choice, and when is a shared object? That is the next chapter: *Value versus handle*.

## Exercises

1. **How many copies.** `u = [5 6 7]; w = u; w(1) = 0;`. How many times are the boxes copied? What is `u` at the end?

2. **Joining.** `p = [1 2]; q = p; p = [p 3];`. Is there copy-on-write? What are `q` and `p`?

3. **A function that fills in.** The function `fillIn(v)` does `v(:) = 2` and returns `v`. With `r = ones(1, 3)`, what do `r2 = fillIn(r)` and `r` give? When is there a copy?

4. **Cell arrays.** `e1 = {[1 2], "x"}; e2 = e1; e2{1}(1) = 9;`. What is `e1{1}`?

5. **The chain.** `a = rand(1, 1e6); b = a; c = b; c(1) = 0; b(1) = 0;`. How many copies are made, and on which lines? Is `a` ever copied?

6. **Rescaling.** The function `toMax(v)` does `v = v / max(v)` and returns `v`. If you call it with `w = toMax(data)`, is there copy-on-write of `data`?

::::{div}
:class: afondo
7. **In place.** You have a function `data = clean(data)` that works on 500 MB, and you call it from a script as `data = clean(data)`. Does the in-place optimization apply? What would you do to make it apply?

8. **Why not in a try.** Explain in your own words why MATLAB doesn't work in place inside a `try` block.
::::

## Answers

1. Once, at `w(1) = 0`: up to that point, `w` and `u` share the memory. `u` is still `[5 6 7]`, and `w` is `[0 6 7]`.

2. There is no copy-on-write: `[p 3]` builds a **new** vector, with three boxes, and then gives it the name `p`. `q` is left alone with the memory from before: `q` = `[1 2]`, `p` = `[1 2 3]`.

3. `r2` = `[2 2 2]` and `r` = `[1 1 1]`. The `v` inside shares the memory of `r` until `v(:) = 2`, which writes: that is when it is copied, and `r` doesn't notice.

4. `e1{1}` is still `[1 2]`; `e2{1}` is `[9 2]`. As with structures, MATLAB copies whatever it takes to write to `e2`, and `e1` doesn't change.

5. Two copies. After `c = b`, all three share the memory. `c(1) = 0` copies the boxes for `c`; `a` and `b` go on sharing. `b(1) = 0` copies them again, for `b`. And `a` is never copied: it keeps the original memory.

6. No. `v / max(v)` doesn't write to the boxes of `v`: it calculates a new vector, like `x * 2` in section 3. `data` is never copied; what gets allocated is the memory for the result.

::::{div}
:class: afondo
7. No: in a script, MATLAB doesn't apply the optimization. You have to put the work inside a function, for example `function main()`, that creates `data` and calls `data = clean(data)`. And it's a good idea to measure it with `tic` and `toc`: the documentation warns that some indexed assignments prevent the optimization.

8. If the function gave an error halfway through, the `catch` could go on using the variable. Working in place, the variable would already be half changed; with the copy, it is still intact. That is why, inside a `try`, MATLAB prefers to pay for the copy.
::::
