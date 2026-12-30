---
title: How to read this book
---

Every chapter follows the same path, the one set out by the genetic-constructive method:

1. An everyday **starting point**.
2. The **question** that makes it general.
3. The smallest **idea** that holds it up.
4. **Building it** with code.
5. The **connections** with other topics.
6. **What is still missing**: something the chapter leaves open, which leads to the next one.

## The two routes

Whatever isn't essential goes in sections marked **In depth**, with a black label and a line down the left side. If you follow the core route, you can hide them with the switch at the beginning of each chapter. That way, what you read never skips a step.

```{anywidget} ../widgets/rutas.mjs
{}
```

:::{div}
:class: afondo
This is an “In depth” section. If you choose the core route, it disappears from the page.
:::

## The viewers

Below each key program there's a viewer. Here's how to use it:

- **Step ▶** runs the next line; **◀** goes back; **Play** moves on by itself.
- The line marked with **▶** is the one that has just run.
- In **Workspace**, each variable appears with its **class** and its **size**: `double 1×1`, `char 1×4`, `logical 1×5`… In MATLAB everything is a matrix, even a single number, which is a 1 × 1 matrix. A vector is a row of boxes numbered **from 1**. Whatever has just changed is highlighted in burgundy.
- The variables of a **function** appear in a frame of their own, with the first line of the function at the top: they live in their own workspace for as long as the call lasts, and then they disappear.
- When the program evaluates a condition, you see it in three stages: the expression, the expression with the current values filled in, and the result, true or false (in MATLAB, those are the logical values `1` and `0`).
- The **trace table** fills in by itself, one row per pass of the loop.

The programs run the way they do in the MATLAB Command Window. There, a line that does **not** end in a semicolon shows its result (`x = 5`), and one that ends in a semicolon keeps quiet. The viewer's Command Window does the same.

## Checked in MATLAB

All the code in the original book, in Spanish, has been run in **MATLAB R2026b**. Every time that book changes, GitHub runs all its programs in MATLAB again and checks that the result is the same one the viewers show. This English edition shows those same recordings, with the names and the text in the programs translated into English. What you see on the page is what you will see on your computer.

## The same idea in three languages

Some chapters have a box with the same problem solved in MATLAB, in Python (with NumPy) and in Julia. It lets you see what is particular to MATLAB and what all languages share.
