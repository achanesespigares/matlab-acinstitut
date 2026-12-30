---
title: Value versus handle
subtitle: When two names are two objects, and when they are the same one
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The previous chapter ended with a firm rule: in MATLAB, a variable is its value. `b = a` behaves like a copy, and a function never changes anything outside. Copy-on-write only decides when you pay for that copy.

But in chapter 10 an exception appeared. The class `Counter` began with `< handle`, and with it `b = a` **didn't copy**: the two names were the same object, and what you did through one showed through the other. In chapter 12, graphics objects behaved the same way: `p = plot(…)` and then `p.LineWidth = 3` changed the drawing right away.

## The question

What exactly changes when a class inherits from `handle`? How do its objects behave when you assign them, pass them to a function or compare them? And, above all, when is each kind of class the better choice?

## The idea

MATLAB has two kinds of classes.

A **value class**, the usual kind, behaves like numbers and vectors: each variable has its own object, and assigning it or passing it to a function gives a copy (on write, that is).

A **handle class** is declared with `< handle`. Its objects live somewhere else, and a variable doesn't store the object: it stores a **handle** to get hold of it, like the handle of a suitcase. `b = a` copies the handle, not the object, and from that moment on there are two handles to the same object. Whatever you change through one shows through the other.

:::{important} A value is what it holds; a handle is who it is
Two value boxes with the same content are equal, and it doesn't matter which one you use. Two handle boxes with the same content can be two different objects, and changing one doesn't change the other. Use value classes for **data** (a point, a date, a grade) and handle classes for things with an **identity**, which must exist only once and whose changes must be visible from several places: a window, an open file, a connection, the scoreboard of a game.
:::

## Building it

This chapter uses two twin classes. They are called `Box` and `BoxH`, they store a number in the property `content`, and they have a method `put` that adds something to it. The only difference is the `< handle` in the second one, and what that entails in `put`:

```matlab
classdef Box
    properties
        content = 0
    end
    methods
        function c = Box(n)
            if nargin > 0, c.content = n; end
        end
        function c = put(c, n)
            c.content = c.content + n;
        end
    end
end
```

```matlab
classdef BoxH < handle
    properties
        content = 0
    end
    methods
        function c = BoxH(n)
            if nargin > 0, c.content = n; end
        end
        function put(c, n)
            c.content = c.content + n;
        end
    end
end
```

The `put` in `Box` returns the changed box, `c = put(c, n)`: with a value class, that is the only way for the change to get out of the method. The one in `BoxH` returns nothing, because it changes the object in place.

### 1 · Two boxes, two behaviors

:::{tip} Predict
The two halves of the program do the same thing with a `Box` and with a `BoxH`. What are `a.content` and `h.content` at the end?
:::

```matlab
a = Box(1);
b = a;
b.content = 9;
a.content
h = BoxH(1);
g = h;
g.content = 9;
h.content
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-value-and-handle-1.json","config":{"etiqueta":"value class · handle class","idea":"With the value Box, b = a gives another box: changing b doesn't touch a. With BoxH, g = h gives another handle to the same box: changing g is changing h.","titulo":"The same operation, two results"}}
```

With `Box`, `b = a` gives another box, and `b.content = 9` changes only the one in `b`: `a.content` is still 1. It is the usual behavior, the same as with vectors and structures.

With `BoxH`, `g = h` doesn't create any box: it gives `g` another handle to the same one. The viewer marks it with “the same object as h”. That is why `g.content = 9` also shows through `h`: 9.

### 2 · The method that returns and the method that changes

```matlab
a = Box(1);
a.put(5);
a.content
a = a.put(5);
h = BoxH(1);
h.put(5);
h.content
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-value-and-handle-2.json","config":{"etiqueta":"methods · returning or changing","idea":"The put of Box returns a new box: if you don't store it, it gets lost in ans. The put of BoxH changes the object in place, and there is nothing to store.","titulo":"To store or not to store"}}
```

`a.put(5);` looks as if it puts 5 into the box, but it doesn't: the method of a value class works on a copy of `a` and **returns** it. Since the line doesn't store it under any name, it goes to `ans`, and `a` still has 1. This is the most common mistake with value classes, and you already saw it in chapter 10. For the change to be kept you have to write `a = a.put(5)`.

With `BoxH` you don't need to: `h.put(5)` changes the object in place, and `h.content` is 6. The two calls look almost the same and do very different things. That is why, when you read a program, it helps to know the class of each object.

### 3 · What a function can change

:::{tip} Predict
The function `fillUp` sets the content to 10. Does the box outside change in both cases?
:::

```matlab
a = Box(0);
h = BoxH(0);
fillUp(a);
fillUp(h);
a.content
h.content

function fillUp(c)
    c.content = 10;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-value-and-handle-3.json","config":{"compartir":true,"etiqueta":"functions · value and handle","idea":"With Box, the c inside is a copy (on write): the box outside doesn't change. With BoxH, the c inside is another handle to the same object: the function changes the box outside.","titulo":"A function that fills boxes"}}
```

In the first call, the `c` inside starts out sharing the memory of `a`, as in the previous chapter. When the function writes `c.content = 10`, the box is copied, and `a` doesn't notice: `a.content` is still 0.

In the second, `c` receives another handle to `h`'s box. There is nothing to copy: `c` and `h` are the same object, and the viewer shows how the main program's `h` changes too, in the same step. When the function returns, `h.content` is 10. Apart from nested functions and `global` variables, which are in the next chapter, this is the only way, in MATLAB, for a function to change something outside without returning it.

### 4 · Equal or the same one

```matlab
h1 = BoxH(5);
h2 = BoxH(5);
h3 = h1;
h1 == h2
h1 == h3
isequal(h1, h2)
a = Box(5);
a == Box(5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-value-and-handle-4.json","config":{"etiqueta":"== · isequal · identity","idea":"With handles, == asks whether they are the same object; isequal asks whether they have the same content. A value class doesn't come with ==.","titulo":"Equal, or the same one?"}}
```

`h1` and `h2` have the same content, 5, but they are two different boxes, created with two calls to `BoxH`. With handles, `==` asks about **identity**, whether they are the same object: `h1 == h2` gives false, 0, and `h1 == h3` gives true, 1. To compare the content, use `isequal`, which gives true.

A value class doesn't come with `==`, because MATLAB doesn't know what it means for two of your objects to be equal. The last line gives an error: *Invalid data type. Argument must be numeric, char, or logical.* MATLAB doesn't find an `==` for the class `Box`, tries the one for numbers, and that one doesn't know what to do with a box. If you need it, you define a method `eq` in the class, like `plus` in chapter 10.

### 5 · The handles you already knew

```matlab
m = containers.Map(["Ana" "Luis"], [7 9]);
m2 = m;
m2("Eva") = 8;
m.Count
d = dictionary(["Ana" "Luis"], [7 9]);
d2 = d;
d2("Eva") = 8;
numEntries(d)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-value-and-handle-5.json","config":{"etiqueta":"containers.Map · dictionary","idea":"Both store key-value pairs. containers.Map is a handle: m2 = m is the same map. dictionary is a value: d2 = d is another dictionary.","titulo":"Two dictionaries, two behaviors"}}
```

MATLAB has two data structures for key-value pairs. The old one, `containers.Map`, is a **handle** class: `m2 = m` is the same map, and the key added through `m2` shows up in `m`, which now has 3 keys. The modern one, `dictionary` (since R2022b, chapter 8), is a **value** class: `d2 = d` behaves like a copy, and `d` still has 2.

The graphics objects in chapter 12 are handles too: a line, a set of axes or a figure exists only once, on the screen, and any variable that refers to it is a handle to get hold of it. That is why `p.LineWidth = 3` changes the drawing, and you don't have to store it anywhere.

::::{div}
:class: afondo
### 6 · Copying and deleting a handle

If a handle object isn't copied when you assign it, how do you make an actual copy? The class has to inherit from `matlab.mixin.Copyable`, which is a handle class with a `copy` method:

```matlab
classdef BoxC < matlab.mixin.Copyable
    properties
        content = 0
    end
    methods
        function c = BoxC(n)
            if nargin > 0, c.content = n; end
        end
    end
end
```

```matlab
a = BoxC(1);
b = copy(a);
b.content = 5;
a.content
c = a;
delete(a)
isvalid(c)
c.content
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-value-and-handle-6.json","config":{"etiqueta":"in depth · copy · delete","idea":"copy creates a new object with the same content. delete destroys the object: all its handles still exist, but they no longer lead anywhere.","titulo":"An actual copy and a deleted object"}}
```

`copy(a)` creates **another** object, with the same content: changing `b` no longer touches `a`, which still has 1. It is a shallow copy: if `content` itself stored a handle, the copy and the original would share that handle (exercise 7).

`delete(a)` destroys the object. It doesn't delete the variable: `a` and `c` are still in the workspace, but the object they pointed to no longer exists. `isvalid(c)` confirms it by giving false, and reading `c.content` gives an error: *Invalid or deleted object.* The same thing happens to a graphics object when you close its figure.

A handle object that no variable refers to anymore is destroyed automatically: MATLAB counts the handles, and when there are none left, it deletes the object. `delete` is for destroying it earlier, even if there are handles left, for example to close a file or a connection at a precise moment.
::::

:::{admonition} The same idea in three languages
:class: seealso
What gets copied when you assign an object:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Objects that are copied | value classes (by default) | none | `struct` (immutable) |
| Shared objects | `< handle` classes | all | `mutable struct` |
| Explicit copy | `copy` (with `Copyable`) | `copy.copy`, `copy.deepcopy` | `copy`, `deepcopy` |
| Identity | `==` between handles | `is` | `===` |
| Equality of content | `isequal` | `==` (if the class defines it) | `==` (if it is defined) |

In Python, **all** objects behave like handles: `b = a` never copies. In Julia, a normal `struct` can't be changed after you create it, and a `mutable struct` is shared like a handle. MATLAB is the only one of the three where copying is the norm, and sharing is the exception you have to ask for.
:::

## Connections

- Classes, `classdef` and the first handle, `Counter`, come from *Your own classes*.
- Graphics objects as handles, from *Plots*; `dictionary`, from *Cells and structures*.
- Copy-on-write, which makes value classes cheap, from the previous chapter.

## What is still missing

In chapter 14, an anonymous function `f = @(x) a*x` stored the value `a` had when you created it: if `a` changed later, `f` kept using the old one. That is value semantics again. But what happens if what it stores is a handle? And where exactly do the variables of an anonymous function live, or those of a nested function or of a script? That is the next chapter: *Anonymous functions and scopes*.

## Exercises

1. **Two handles.** `p = BoxH(2); q = p; q.put(3);`. What is `p.content`?

2. **Two boxes.** `p = Box(2); q = p; q = q.put(3);`. What is `p.content`? What about `q.content`?

3. **The most common mistake.** Somebody writes `a = Box(0); a.put(5); a.put(5);` and expects `a.content` to be 10. What is it? Where did each 5 go?

4. **Emptying.** Write a function `emptyOut(c)` that sets the content to 0. Does it work with a `BoxH`? What about with a `Box`? How would you change it so that it works with `Box`?

5. **A loop over boxes.** `boxes = [BoxH(1) BoxH(2)]; for c = boxes, c.put(10); end`. What does `[boxes.content]` give? What if the boxes were of class `Box`?

6. **Value or handle?** For each case, which kind of class would you choose? A point in the plane; the bank account whose changes several parts of the program have to see; a date; the connection to a database.

::::{div}
:class: afondo
7. **Shallow copy.** `a = BoxC(BoxH(1)); b = copy(a); b.content.put(5);`. What is `a.content.content`? Why?

8. **A map that changes inside a function.** The function `addKey(m)` does `m("Eva") = 8` and returns nothing. Does the key appear outside if `m` is a `containers.Map`? What if it is a `dictionary`?
::::

## Answers

1. 5. `q = p` is another handle to the same box, and `q.put(3)` changes it in place.

2. `p.content` is 2 and `q.content` is 5. `q = p` behaves like a copy, and the `put` of `Box` returns a new box that is stored in `q`.

3. It is 0. Each `a.put(5);` returns a box with 5 inside, which goes to `ans`; the first one is lost with the next line, and the second one stays there. You have to write `a = a.put(5);` both times.

4. With `BoxH` it works: `c` is another handle to the box outside. With `Box`, it doesn't: `c` is a copy. To make it work you have to return it, `function c = emptyOut(c)`, and call it as `a = emptyOut(a)`.

5. `[11 12]`: on each pass, `c` is another handle to one of the boxes in the vector, and `put` changes it in place. With the class `Box`, `c` would be a copy on each pass, `put` would return a box that nobody stores, and the vector would still have `[1 2]`.

6. A point and a date are data, so use a value class. The shared account and the connection have an identity: they must exist only once and their changes must be visible from several places, so use a handle class.

::::{div}
:class: afondo
7. 6. `copy` copies the outer object, but its property `content` stores a handle, and what is copied is the handle, not the `BoxH`. So `a` and `b` share the box inside, and the `put` through `b` shows through `a`. For a full copy, the class would have to override `copyElement` and also copy what it stores.

8. With a `containers.Map`, yes: the `m` inside is another handle to the same map. With a `dictionary`, no: inside there is a copy, and the change is lost when the function ends. You would have to return it, `function m = addKey(m)`, and call `d = addKey(d)`.
::::
