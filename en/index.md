---
title: Mirar y ver · MATLAB
subtitle: how your code thinks
---

A book for learning MATLAB by watching how each program thinks: line by line, with the memory in full view. *Mirar y ver* is Spanish for “to look and to see”. This is the sixth book in the collection, after the ones on Python, R, Julia, SageMath and Lean 4, and it follows the same method. Each idea starts from an everyday situation, is built with code and is checked by watching the program run.

MATLAB was created to calculate with matrices, and it shows everywhere: a number is a 1 × 1 matrix, operations apply to whole vectors at once, and linear algebra is written almost the way it is on the board. It is the language of a good part of engineering, signals and control. This book tells you how to write it, and what MATLAB does internally when you write it.

## One book, two routes

Like the IB courses, with their standard level and their higher level, this book has **two routes** that live side by side on the same pages.

- The **core route** is the one everybody follows: the idea with a worked example, the code visualized step by step and the exercises. It works for class and for learning on your own.
- The **In depth** sections have a black label. They explain how MATLAB works internally and how professionals work with it. You can skip them without losing the thread.

Choose your route here. Your choice is remembered throughout the book, and you can change it whenever you like from any chapter.

```{anywidget} ./widgets/rutas.mjs
{}
```

## What's here now

The book is complete. You can read [How to read this book](chapters/00-how-to-read.md) and all of Part I, [MATLAB as a calculator](chapters/01-calculator.md), [Vectors and the colon operator](chapters/02-vectors.md), [Indices, masks and find](chapters/03-indices-and-masks.md), [Deciding and repeating](chapters/04-deciding-and-repeating.md) and [Scripts and functions](chapters/05-scripts-and-functions.md); all of Part II, [Text: char and string](chapters/06-text.md), [Matrices](chapters/07-matrices.md), [Cells and structures](chapters/08-cells-and-structures.md), [Tables](chapters/09-tables.md) and [Your own classes](chapters/10-classes.md); all of Part III, [Linear algebra and the backslash](chapters/11-linear-algebra.md), [Plots](chapters/12-plots.md), [Probability and simulation](chapters/13-probability.md), [Equations and optimization](chapters/14-equations.md), [Differential equations](chapters/15-differential-equations.md) and [Data, signals and Fourier](chapters/16-signals-and-fourier.md); all of Part IV, [Vectorizing](chapters/17-vectorizing.md), [Copy-on-write](chapters/18-copy-on-write.md), [Value versus handle](chapters/19-value-and-handle.md), [Anonymous functions and scopes](chapters/20-anonymous-functions.md) and [Precision and numeric types](chapters/21-precision.md); all of Part V, [Errors and testing](chapters/22-errors-and-testing.md), [Projects, packages and the path](chapters/23-projects-and-path.md), [Live Scripts](chapters/24-live-scripts.md) and [Performance and parallelism](chapters/25-performance.md); and the two projects, [Filtering an audio signal](chapters/26-audio-project.md) and [A pendulum under control](chapters/27-pendulum-project.md). You can also take a look at the [lab](chapters/lab.md), for writing and running your own programs. The complete plan (in bold, what is already written):

| Part | Chapters |
|---|---|
| I · First steps | **MATLAB as a calculator** · **Vectors and the colon operator** · **Indices, masks and `find`** · **Deciding and repeating** · **Scripts and functions** |
| II · Data structures | **Text: `char` and `string`** · **Matrices** · **Cells and structures** · **Tables** · **Your own classes** |
| III · Scientific computing | **Linear algebra and `\`** · **Plots** · **Probability and simulation** · **Equations and optimization** · **Differential equations** · **Data, signals and Fourier** |
| IV · Inside MATLAB | **Vectorizing** · **Copy-on-write** · **Value versus `handle`** · **Anonymous functions and scopes** · **Precision and numeric types** |
| V · Working like a professional | **Errors and testing** · **Projects, packages and the path** · **Live Scripts** · **Performance and parallelism** |
| Projects | **Filtering an audio signal** · **A pendulum under control** |

The book uses only base MATLAB, with no toolboxes: everything here works with any license, including the student license and MATLAB Online.

:::{note} How to cite this book
Chanes Espigares, A. (2026). *Mirar y ver · MATLAB · cómo piensa tu código* (version 0.1.0). AC Institut. [https://doi.org/10.5281/zenodo.25641908](https://zenodo.org/records/25641908)

That reference is for the original Spanish edition; you're reading its English translation. The version cited is stored on Zenodo and doesn't change. To recommend the book, use [https://doi.org/10.5281/zenodo.25641907](https://zenodo.org/records/25641907), which always leads to the latest one.
:::

:::{note} License
Text, diagrams, design and lab: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.en) © Antonio Chanes Espigares. In addition, the example programs in the book and in the lab may be freely copied, changed and shared for learning or teaching.
:::
