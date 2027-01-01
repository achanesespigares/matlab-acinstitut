---
title: Live Scripts
subtitle: Code, text, formulas and results in a single file, which you read like a report and run like a program
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

So far, a MATLAB program is code with comments. The results appear in the Command Window, and the figures open in their own window. If you have to explain what the program does, with formulas and plots, the explanation goes somewhere else, in another document, and you have to copy each result into it by hand.

In chapter 5 you learned to write scripts, and in the previous one, to organize them into folders and projects. This book does something similar to what we want: each viewer puts the result of a line next to that line.

## The question

Can you have the code, the text that explains it, the formulas, the results and the figures in a single file? Can the reader change a value with a slider and see the new result? And how do you save all that so that you can compare it with `git` and send it as a PDF?

## The idea

A **Live Script** is a MATLAB script that is also a document. You open it in the **Live Editor**, which shows the formatted text, the formulas and, next to each line, what that line prints or draws. The code is divided into **sections**, separated by `%%`, and you can run each section separately.

Starting in R2025a, you can save a Live Script as a plain text `.m` file, in which the text and the formulas go in special comments, `%[text]`. When MATLAB runs the file, it is a script like any other. [Starting in R2026b, this is the format MATLAB uses by default](https://www.mathworks.com/help/matlab/matlab_prog/live-script-file-format.html).

:::{important} A document you can run again
In a Live Script, the results come from the code; you don't copy them by hand: if the data changes, you run it again and the report updates itself. But the Live Editor lets you run the sections in any order, and what you see may not be what the file would give from top to bottom. Before you share it, run the whole thing.
:::

## Building it

### 1 · A script you can read

:::{tip} Predict
The lines that start with `%[text]` will be headings and paragraphs in the Live Editor. Do they change what the program calculates in any way?
:::

```matlab
%[text] # A week of temperatures
%[text] The high for each day, in degrees.
t = [14 16 15 19 21 18 17];
%%
%[text] ## The average and the hottest day
average = mean(t)
[highest, when] = max(t)
%%
%[text] ## The plot
plot(t, "-o")
xlabel("Day")
ylabel("°C")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/24-live-scripts-1.json","config":{"etiqueta":"%[text] · %% · outputs","idea":"The %[text] lines are the text of the document: for MATLAB they are comments, and they don't run. %% separates the sections. Each result and the plot appear next to the line that produces them, as in the Live Editor.","titulo":"A report that runs"}}
```

For MATLAB, the `%[text]` lines are comments: they don't run, and the program calculates the same thing as without them. For the Live Editor they are the text of the document. A line `%[text] # …` is a heading; with `##`, a subheading; with no hash marks, a paragraph. Bold, italics and links are written as they are here, in Markdown.

`%%`, alone on its line, separates the **sections**. There are three here: the data, the calculations and the plot.

The rest is an ordinary script. `average` is 17.1429, and `max` returns two things: the highest temperature, 21, and the day it happened, day 5. In the Live Editor, each result appears to the right of its line, or below it, and the plot appears below its section, inside the document, not in another window. That is what the viewer in this book does.

A formula goes between two `$` signs inside a `%[text]` line, written in LaTeX: `$\\bar{t} = \\frac{1}{n} \\sum t_i$` is displayed as the average, $\bar{t} = \frac{1}{n} \sum t_i$. In the file, each `\` is doubled.

### 2 · A slider is a number

:::{tip} Predict
In the Live Editor, the `3` on the first line appears as a slider that goes from 1 to 10. If you move it to 5, what does MATLAB do with that line?
:::

```matlab
f = 3; %[control:slider:5c1e]{"position":[5,6]}
x = linspace(0, 1, 200);
y = sin(2*pi*f*x);
num_peaks = sum(islocalmax(y))
plot(x, y)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/24-live-scripts-2.json","config":{"etiqueta":"a control","idea":"For MATLAB, the slider is just the 3 on the first line: what comes after it is a comment. When you move the slider, the Live Editor writes the new number in its place and runs the section again.","titulo":"A slider for the frequency"}}
```

For MATLAB, the first line is `f = 3;`, and what comes after it is a comment. A wave of frequency 3 goes up and down 3 times between 0 and 1: `islocalmax` marks its maximums, and `num_peaks` counts them. It gives 3.

For the Live Editor, the comment `%[control:slider:5c1e]` says that the number between columns 5 and 6 of the line is shown as a **slider**, and `5c1e` is its name. What the slider looks like, the range it covers and what runs when you move it are all stored at the end of the file:

```text
%[control:slider:5c1e]
%   data: {"defaultValue":3,"label":"Frequency","max":10,"min":1,"run":"Section","runOn":"ValueChanged","step":1}
```

When you move the slider to 5, the Live Editor writes `5` in place of the `3` and, as `"run":"Section"` says, runs the section again. There are other kinds of controls: check boxes, drop-down lists, edit fields and buttons. They all work the same way: a value written in the code, which the control changes for you.

### 3 · A section run twice

:::{tip} Predict
You run section 1 and then section 2 twice in a row, as if you pressed *Run Section* twice. What is `total` at the end?
:::

```matlab
%% Section 1: the data
purchases = [12 30 8];
total = 0;
%% Section 2: adding up
for c = purchases
    total = total + c;
end
total
%% Section 2, again
for c = purchases
    total = total + c;
end
total
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/24-live-scripts-3.json","config":{"columnas":["c","total"],"etiqueta":"sections and state","idea":"All the sections share the same workspace. Section 2 adds to whatever is already in total: the second time it starts from 50, not from 0, and gives 100.","titulo":"The total that grows by itself"}}
```

All the sections of a Live Script share the same workspace. Section 2 doesn't start from scratch: it adds to whatever is already in `total`. The first time, it starts from 0 and gives 50; the second time, it starts from 50 and gives 100.

Run as a whole, from top to bottom, the file gives 50. But somebody who has been running sections one at a time, changing things and going back, sees a 100 on the screen. No reading of the file explains that result.

There are two remedies. The first is for each section to prepare what it needs: if `total = 0;` goes at the beginning of section 2, it gives 50 every time. The second is to click *Run*, which runs the whole thing, before you share the document. Better still, do it with an empty workspace: if section 2 uses something that was only created by a section you have already deleted, you will find out then, and not when somebody else opens it.

### 4 · From Live Script to report

You can turn a Live Script into a document for people who don't have MATLAB. `export` does it from code, and `Run=true` runs it first, so that the document has the current results:

```matlab
export("temperatures.m", "temperatures.pdf", Run=true)
export("temperatures.m", "temperatures.html", Run=true)
export("temperatures.m", "temperatures.md", Format="markdown", Run=true)
```

On the GitHub machine where this book is checked, with MATLAB R2026b and no desktop, `export` wrote all seven formats it accepts: PDF, HTML, Word (`"docx"`), LaTeX, Markdown, an `.m` script and a Jupyter notebook (`"ipynb"`).

The Markdown that `export` writes for the Live Script in section 1 begins like this:

````text
# A week of temperatures

The high for each day, in degrees.

```matlab
t = [14 16 15 19 21 18 17];
```

# The average and the hottest day
```matlab
average = mean(t)
```

```matlabTextOutput
average = 17.1429
```
````

The text comes out as Markdown, and a formula keeps its `$` signs. Each piece of code goes in a `matlab` block, and its result goes below it, in a `matlabTextOutput` block. The plot goes in a separate file, `figure_0.png`, in a folder next to the document. Two details: the `##` subheading becomes `#`, at the same level as the title; and a slider comes out as what it is to MATLAB, `f = 3;`.

`export` also turns the Live Script into an ordinary script, without the text: with `Format="m"`, the headings become sections with names, `%% The average and the hottest day`, and the paragraphs become comments. This is the format `publish` uses, and the next section talks about it.

::::{div}
:class: afondo
### 5 · Inside the file

**Where the results go.** The Live Editor stores in the file the last thing each line printed, so that you can see the results when you open the file, without running it. Each line with a result has a marker at the end, like `%[output:3ffe5f06]`, and the result goes at the end of the file, after `%[appendix]{"version":"1.0"}`, in blocks separated by `%---`. The controls and the view settings go there too. Figures are stored as images, written as text in Base64, [which makes the file grow a lot](https://www.mathworks.com/help/matlab/matlab_prog/plain-text-file-format-for-live-scripts.html).

If you change the lines by hand, in another editor, you have to respect those markers. A file with a broken structure may not open correctly in the Live Editor.

**For `git`.** A plain text `.m` file is compared line by line, like any other code. So that the differences show only changes to the code and the text, you can ask MATLAB not to save the outputs: in *Settings*, *MATLAB › Editor/Debugger › Saving*, clear *Save output to file*. That way, running the file doesn't change it.

**The older format, `.mlx`.** Until R2025a, Live Scripts were saved as `.mlx`, which [is a compressed file, an extension of the ZIP format](https://www.mathworks.com/help/matlab/matlab_prog/live-script-file-format.html), and not text. `git` can't show what has changed inside, and two people who change the same `.mlx` can't merge their changes line by line. You convert an `.mlx` to text with *Save As* and the type *MATLAB Live Code File (UTF-8) (\*.m)*.

**Before Live Scripts, `publish`.** An ordinary script, with `%%` sections and comments, can also be turned into a report: `publish("classic.m", "html")` runs it and writes a page with the code, the comments as text and the results. On GitHub, `publish` wrote `classic.html`, with the title of the section and the result, `s = 15`. For a new document, a Live Script is more convenient: what you see while you write is what you export.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| A document that runs | Live Script | Jupyter notebook | Pluto notebook (or Jupyter) |
| File | plain text `.m` (since R2025a) or `.mlx` | `.ipynb` (JSON) | Julia `.jl` (Pluto) |
| Formatted text | `%[text]`, in Markdown | Markdown cells | `md"…"` |
| Parts that run on their own | sections, `%%` | cells | cells |
| If a part changes | that section runs | that cell runs | **all** the ones that depend on it run |
| Controls | `%[control:slider:…]` | `ipywidgets` | `@bind` with `PlutoUI` |
| Export | `export`: PDF, HTML, Word, LaTeX, Markdown, Jupyter | `jupyter nbconvert` | HTML and PDF from Pluto |

Checked against the documentation of each one. The row that matters most is the one about changes. In MATLAB and in Jupyter, the problem in section 3 exists: each part runs when you say so, and the state may not match any order of the file. Pluto avoids the problem altogether: it knows which cells use each variable and, when one changes, it reruns every cell that depends on it.
:::

## Connections

- Scripts and `%%` sections, from *Scripts and functions*.
- Figures that appear next to their code, from *Plots*.
- Saving the file as text to compare it and organize it in a project, from *Projects, packages and the path*.
- Running the whole document before sharing it is the same idea as running the tests before changing anything, from *Errors and testing*.

## What is still missing

A Live Script lets you see what the code does. It doesn't say how long it takes. A section that runs every time you move a slider has to be fast, and an analysis with millions of values can take minutes. Where does a program's time go? How do you measure it, without guessing? And can you divide the calculations among the cores of the computer? That is the next chapter: *Performance and parallelism*.

## Exercises

1. **Comment or code.** In a plain text Live Script, what does MATLAB do with the line `%[text] x = 5`? What about `x = 5 % [text]`?

2. **Your first report.** Write a plain text Live Script with a heading, a paragraph, a section that creates a vector of grades and another that calculates the average and draws the grades with `bar`. Run it.

3. **A formula.** How do you write, in a `%[text]` line, the formula for the area of a circle, $A = \pi r^2$?

4. **What's behind the slider.** In section 2, the slider goes from 1 to 10 in steps of 1. What would you have to change in the file for it to go from 0.5 to 5, in steps of 0.5, and start at 2?

5. **Fix section 2.** Rewrite the program in section 3 so that `total` is 50 even if section 2 is run a hundred times in a row.

6. **Exporting.** Which command turns `temperatures.m` into a PDF with the current results, without the code, to show it to somebody who only wants to see the report?

::::{div}
:class: afondo
7. **Two people, one report.** Ana and Luis change the same Live Script at the same time: Ana edits a paragraph, and Luis edits a line of code. Why can `git` merge the two changes with a plain text `.m`, and not with an `.mlx`? And why is it a good idea not to save the outputs in the file?

8. **Pluto versus MATLAB.** In Pluto, each cell runs again when something it depends on changes. What would happen in Pluto with the program in section 3? What does that behavior cost?
::::

## Answers

1. `%[text] x = 5` is a comment: MATLAB does nothing, and the Live Editor shows it as a paragraph that says “x = 5”. `x = 5 % [text]` is code: it creates `x`, and what comes after `%` is an ordinary comment, because the marker only counts at the beginning of the line.

2. One solution:

   ```matlab
   %[text] # Class grades
   %[text] The grades from the first midterm.
   grades = [6.5 8 4.5 7 9 5.5];
   %%
   %[text] ## The average and the plot
   average = mean(grades)
   bar(grades)
   ```

   `average` is 6.7500.

3. `%[text] $A = \\pi r^2$`, with the double backslash in the file. In the Live Editor it appears as a formula.

4. In the block at the end of the file, `"min":0.5`, `"max":5`, `"step":0.5` and `"defaultValue":2`, and in the code, `f = 2;`. If the number changes width, the columns in `"position"` change too.

5. All it takes is for section 2 to start from scratch:

   ```matlab
   %% Section 2: adding up
   total = 0;
   for c = purchases
       total = total + c;
   end
   total
   ```

   Now section 2 depends only on `purchases`, which doesn't change, and it gives 50 every time.

6. `export("temperatures.m", "temperatures.pdf", Run=true, HideCode=true)`. Be careful: controls are stored as code, so with `HideCode=true` they don't appear either.

::::{div}
:class: afondo
7. A plain text `.m` is compared line by line: Ana's paragraph and Luis's line are different lines, and `git` merges the two changes on its own. An `.mlx` is a compressed file: to `git` it is a block of bytes, and it can only keep one of the two versions. The saved outputs, especially the figures in Base64, change every time somebody runs the file: they fill each change with differences that nobody made, and they cause conflicts.

8. Pluto knows that the loop uses `purchases` and `total`, and runs it again when either one changes. But Pluto doesn't let two cells assign the same variable, as sections 1 and 2 do here with `total`: you would have to rewrite it, for example with `total = sum(purchases)` in a single cell. In exchange, the result is always the one the whole file would give. The price: each change can trigger many cells, and a slow calculation is repeated even if you don't ask for it.
::::
