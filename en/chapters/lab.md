---
title: Lab
subtitle: Your own MATLAB, step by step, in the browser (under construction)
---

In the other books in the collection, the lab runs your code right in the browser and draws it step by step, like the viewers in the chapters. MATLAB is a paid program, and there is no MATLAB for the browser that can be put inside a page. So we are going to build it ourselves: an **interpreter of our own** that reads your program, runs it following MATLAB's rules and shows it to you step by step. This lab has **as much as is possible today**, and it will grow with the book.

:::{important} Where things stand today
| | What it is | Status |
|---|---|---|
| **MATLAB in the browser** | Your program, run and drawn right here, as in the chapters | Under construction: it will grow with each chapter |
| **MATLAB Online** | Real MATLAB, the complete program, on the MathWorks website | Works, with a MathWorks account |
| **GNU Octave** | A free, open-source program that understands almost all of the MATLAB language | Works, with the differences pointed out in each chapter |
:::

## 1 · MATLAB in the browser

The interpreter will go here. We are building it chapter by chapter: each time the book grows, the lab will understand what has been taught. So that it never strays from MATLAB by even a hair, every program in the book will run both in the interpreter and in real MATLAB, and the two runs will be compared step by step: variables, classes, sizes, console and errors. When there is something it can't do, **it will say so** and send you to MATLAB Online, instead of making up a result.

## 2 · MATLAB Online

[MATLAB Online](https://matlab.mathworks.com) is the complete MATLAB inside the browser, running on MathWorks' computers. You need a MathWorks account. If your school or university has a campus license, sign in with your school email address and you will have everything.

You can copy the programs in the book and paste them into the Command Window exactly as they are. In the chapters, there will also be a button to open each program directly in MATLAB Online.

## 3 · GNU Octave

[GNU Octave](https://octave.org) is a free, open-source program that understands almost all of the MATLAB language. You can install it on Windows, macOS and Linux from its [download page](https://octave.org/download), and with it you can follow most of the book without a license.

It isn't MATLAB, and there are differences. The most important ones for this book:

- Octave doesn't have the `string` type or tables (`table`), which appear in chapters 6 and 9.
- Some functions accept fewer options: in Octave, `round(3.14159, 2)` is an error, because its `round` only rounds to the nearest integer.
- In Octave, `"hello"` is a piece of text of class `char`; in MATLAB it is a `string`.
- The console shows results in a different format: where MATLAB writes `x =`, a blank line and the value, Octave writes `x = 5` on a single line.

Each chapter points out whatever doesn't work the same way in Octave.
