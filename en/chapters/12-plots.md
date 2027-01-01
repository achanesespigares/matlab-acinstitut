---
title: Plots
subtitle: Seeing the data with plot, figures and axes
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In the previous chapter, the backslash gave us the line that best fits four measurements: `y = 1.09 + 1.94 t`. But a pair of numbers isn't very convincing. What convinces you is **seeing it**: the four points, the line, and how close it passes to each one.

MATLAB has been famous for its plots from the beginning. With one line of code you draw a curve, and with a few more, you have a figure ready for a report.

## The question

How do you draw data in MATLAB? What exactly is a figure, and what is inside it?

## The idea

`plot(x, y)` doesn't draw functions: it draws **points**. It takes the first value of `x` with the first of `y`, the second with the second, and so on to the end, and joins each point to the next with a straight segment. A curve, for MATLAB, is a list of points close enough together to look smooth.

What you draw lives inside a hierarchy of objects:

- the **figure**, the window;
- inside it, the **axes**, with their tick marks, their title and their legend;
- and inside the axes, the **lines**, the bars or the surfaces.

:::{important} Points, not functions; objects, not drawings
`plot(x, sin(x))` doesn't know that the sine exists: it receives two vectors of numbers and joins their points. And each thing that appears in the figure is an **object** of type `handle`, like the ones in the chapter *Your own classes*: if you change one of its properties, the drawing changes right away.
:::

The viewers in this chapter have one more box, **Figure**: the image MATLAB has drawn after each line.

## Building it

### 1 · The points and the line

:::{tip} Predict
The program draws the four points first and then the fitted line. What do you think would happen without `hold on`?
:::

```matlab
t = [0; 1; 2; 3];
y = [1.1; 2.9; 5.2; 6.8];
c = [ones(4, 1) t] \ y;
plot(t, y, "o")
hold on
plot(t, c(1) + c(2) * t)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-1.json","config":{"etiqueta":"plot · \"o\" · hold on","idea":"The first plot marks the four points with circles. hold on holds the axes, and the second plot adds the line on top, without erasing the points.","titulo":"Seeing the fit"}}
```

The first `plot` opens a figure and marks each measurement with a circle: the third argument, `"o"`, says how to draw. Without it, `plot` would join the points with segments.

`hold on` “holds” the axes. Without that line of code, the second `plot` would **erase** the points and draw only the fitted line: each `plot` starts from scratch, unless you tell it otherwise. With it, the fitted line is added on top, in another color, and you see at a glance how close it passes to each measurement.

### 2 · A curve is a list of points

```matlab
x = linspace(0, 2*pi, 7);
plot(x, sin(x))
x = linspace(0, 2*pi, 100);
plot(x, sin(x))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-2.json","config":{"etiqueta":"linspace · plot","idea":"With 7 points, you can see that the curve is made of straight pieces. With 100, the pieces are so short that it looks smooth. The second plot erases the first, because there is no hold on.","titulo":"From 7 points to 100"}}
```

With 7 points, the sine is made of six straight pieces: you can see the corners. With 100, the pieces are so short that the curve looks smooth. But it is still the same thing: points joined by segments.

There is no `hold on` here, so the second `plot` erases the first. That is what we want: the good curve replaces the rough one.

### 3 · Titles, axes and legend

```matlab
x = linspace(0, 2*pi, 100);
plot(x, sin(x), "LineWidth", 2)
hold on
plot(x, cos(x), "--")
title("Sine and cosine")
xlabel("x (radians)")
ylabel("value")
legend("sin(x)", "cos(x)")
grid on
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-3.json","config":{"etiqueta":"title · xlabel · legend · grid","idea":"Each line of code adds one piece to the figure: the thickness, a dashed second curve, the title, the axis labels, the legend and the grid.","titulo":"A complete figure"}}
```

Each line of code adds one piece, and the **Figure** box shows it as soon as it appears:

- `"LineWidth", 2` is a **name-value** pair: the thickness of the line, which is 0.5 by default.
- `"--"` makes the second curve dashed. MATLAB automatically gives it the next color on its list, orange.
- `title`, `xlabel` and `ylabel` add the title and the axis labels.
- `legend` names the lines in the order in which they were drawn, and `grid on` adds the grid.

### 4 · Bars and a histogram, in a layout

:::{tip} Predict
There are eight numbers in `grades`. How many bars will the bar chart have? What about the histogram?
:::

```matlab
grades = [7 5 9 6 8 4 7 6];
tiledlayout(2, 1)
nexttile
bar(grades)
title("Each grade")
nexttile
histogram(grades, 3.5:1:9.5)
title("How many of each")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-4.json","config":{"etiqueta":"tiledlayout · nexttile · bar · histogram","idea":"tiledlayout splits the figure into two tiles. In the first, bar draws one bar per grade. In the second, histogram counts how many grades fall in each interval.","titulo":"Two plots, one figure"}}
```

`tiledlayout(2, 1)` splits the figure into a layout of 2 rows and 1 column, and `nexttile` moves on to the next tile. Each tile has its own axes.

The two plots look alike, but they tell you different things:

- `bar` draws **one bar per piece of data**: eight bars, each as tall as its grade.
- `histogram` **counts** how many grades fall in each interval, or *bin*. The edges `3.5:1:9.5` center one interval on each whole grade, from 4 to 9. You get six bars: 6 and 7 appear twice, and the other grades appear once.

`tiledlayout` arrived in R2019b. In older programs you will see `subplot`, which does the same with fewer options.

### 5 · Scatter plots

```matlab
heights = [160 172 155 181 168 175];
weights = [55 70 50 82 63 72];
scatter(heights, weights, "filled")
xlabel("height (cm)")
ylabel("weight (kg)")
xlim([150 190])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-5.json","config":{"etiqueta":"scatter · xlim","idea":"scatter draws one (height, weight) pair per person, without joining the points. xlim sets the limits of the horizontal axis.","titulo":"A cloud of points"}}
```

`scatter` draws one point per pair and doesn't join them: here, joining one person to the next would make no sense. The cloud goes up to the right, because the taller people on the list weigh more.

`xlim([150 190])` sets the limits of the horizontal axis. Without that line, MATLAB chooses them on its own, to fit the data.

### 6 · Each drawing is an object

```matlab
x = linspace(0, 2*pi, 100);
p = plot(x, sin(x));
p.LineWidth = 3;
p.Color = "red";
ax = gca;
ax.YLim = [-2 2];
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-6.json","config":{"etiqueta":"graphics objects · gca","idea":"plot returns the line it draws, and gca returns the axes. They are handle objects: changing p.LineWidth, p.Color or ax.YLim changes the drawing right away.","titulo":"Changing the drawing through its properties"}}
```

With an output, `plot` returns the **line** it has drawn, an object of class `matlab.graphics.chart.primitive.Line`. And `gca` (*get current axes*) returns the **axes**.

Both are `handle` objects, like the `Counter` in chapter 10. That is why `p.LineWidth = 3` doesn't change a copy: it changes the line in the figure, right away. `p.Color = "red"` turns the line red, and MATLAB stores the color as three numbers, red, green and blue: `[1 0 0]`. `ax.YLim = [-2 2]` widens the vertical axis, and the sine ends up in the strip in the middle.

::::{div}
:class: afondo
### 7 · Surfaces

To draw `z = f(x, y)` you need a height for each point on a grid in the plane. `meshgrid` builds that grid.

```matlab
[X, Y] = meshgrid(1:3, 1:2)
[X, Y] = meshgrid(-2:0.25:2);
Z = X .* exp(-X.^2 - Y.^2);
surf(X, Y, Z)
colorbar
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-plots-7.json","config":{"etiqueta":"in depth · meshgrid · surf","idea":"meshgrid repeats the x values in every row and the y values in every column: box by box, X and Y give the coordinates of a point on the grid. Z is the height above each point, and surf draws it.","titulo":"A surface"}}
```

The first line shows what `meshgrid` does with a small grid. `X` repeats the x values, `1 2 3`, in every row; `Y` repeats the y values, `1` and `2`, in every column. Box by box, `(X(i, j), Y(i, j))` is a point on the grid: all six points, without writing a single loop.

With the full grid, of 17 × 17 points, `Z` is calculated with **element-by-element** operations, `.*` and `.^`, as in the chapter *Matrices*. `surf` draws the surface: a hill where x is positive and a valley where it is negative. `colorbar` adds the bar that shows which height each color stands for.

To save a figure as an image, `exportgraphics(gcf, "surface.png")` writes it to a file, cropped to its contents. It is the function used for this book, and it arrived in R2020a.
::::

:::{admonition} The same idea in three languages
:class: seealso
Plots:

| | MATLAB | Python (matplotlib) | Julia (Plots.jl) |
|---|---|---|---|
| Join points | `plot(x, y)` | `plt.plot(x, y)` | `plot(x, y)` |
| Add another line | `hold on` and another `plot` | just another `plt.plot` | `plot!(x, y)` |
| Title | `title("…")` | `plt.title("…")` | `title!("…")` |
| Layout of several plots | `tiledlayout(2, 1)` and `nexttile` | `plt.subplots(2, 1)` | `plot(p1, p2, layout = (2, 1))` |
| Save the image | `exportgraphics(gcf, "f.png")` | `plt.savefig("f.png")` | `savefig("f.png")` |

In MATLAB, plots come with the language. In Python and in Julia they are packages you have to install. And the default behavior is different: in matplotlib, each `plot` is **added** to the axes; in MATLAB, without `hold on`, it **erases** them.
:::

## Connections

- The line in section 1 is the least squares line from the chapter *Linear algebra and the backslash*.
- Lines and axes are `handle` objects, like the ones in the chapter *Your own classes*, and you change them the same way, property by property.
- `meshgrid` and the operations `.*` and `.^` are the ones in the chapter *Matrices*.
- In *Data, signals and Fourier* and in the project *Filtering an audio signal*, you understand each result by drawing it.

## What is still missing

You typed all the data in this chapter by hand: the grades, the heights, the measurements. But a lot of data comes from **chance**: a thousand rolls of a die, the noise in a measurement, the line at a supermarket. How do you make random numbers on a computer, which always does the same thing? And what shape is their histogram? That is the next chapter, *Probability and simulation*.

## Exercises

1. **A parabola.** Draw `y = x.^2` for `x` between −2 and 2 with 50 points. Do it again with 5 points. What changes?

2. **Trace by hand.** Which points does `plot(1:3, [2 4 1])` join, and in what order?

3. **What's wrong?** With `x = 1:10` and `y = x(1:9).^2`, `plot(x, y)` gives an error. Why? What does MATLAB say?

4. **Two tiles.** Draw the sine and the cosine between 0 and 2π in a layout of 1 row and 2 columns, each with its own title.

5. **A die.** The rolls are `d = [3 1 4 1 5 6 2 6 5 3 5 6]`. Make their histogram with one interval centered on each face. How many times did each one come up?

6. **The default color.** After `p = plot(1:3)`, what is `p.Color`? With `hold on` and `q = plot(3:-1:1)`, what is `q.Color`?

::::{div}
:class: afondo
7. **The grid by hand.** What does `[X, Y] = meshgrid(1:2, 1:3)` give? What size are `X` and `Y`?

8. **Contour lines.** With the `Z` from section 7, `contour(X, Y, Z)` draws the contour lines. What are they? Why do almost all of them come in pairs?
::::

## Answers

1. `x = linspace(-2, 2, 50); plot(x, x.^2)`. With 5 points, `x` is −2, −1, 0, 1 and 2: the parabola turns into four straight segments, with a sharp corner at 0, instead of a smooth curve.

2. It joins (1, 2) to (2, 4), and (2, 4) to (3, 1): two segments, one going up and the other going down.

3. `x` has 10 elements and `y` has 9: they can't be paired up. MATLAB stops with the error `MATLAB:samelen`: *Specify the coordinates as vectors or matrices of the same size, or as a vector and a matrix that share the same length in at least one dimension.*

4. ```matlab
   x = linspace(0, 2*pi, 100);
   tiledlayout(1, 2)
   nexttile
   plot(x, sin(x))
   title("Sine")
   nexttile
   plot(x, cos(x))
   title("Cosine")
   ```

5. `histogram(d, 0.5:1:6.5)`. The 1 came up 2 times, the 2 came up 1 time, the 3 came up 2 times, the 4 came up 1 time, the 5 came up 3 times and the 6 came up 3 times. With `h = histogram(d, 0.5:1:6.5)`, `h.Values` gives you the counts: `[2 1 2 1 3 3]`.

6. `p.Color` is `[0.0660 0.4430 0.7450]`, blue, the first color in the *gem* palette, the default one with the light theme. `q.Color` is `[0.8660 0.3290 0]`, orange, the second. Since R2025a, figures follow MATLAB's light or dark theme; with the dark one, the palette is different, *glow*, and the numbers change.

::::{div}
:class: afondo
7. `X` is `[1 2; 1 2; 1 2]` and `Y` is `[1 1; 2 2; 3 3]`. Both are 3 × 2: as many rows as there are y values, and as many columns as there are x values.

8. A contour line joins the points that are at the same height, as on a topographic map. MATLAB chooses nine heights, from −0.4 to 0.4 in steps of 0.1 (`LevelList` tells you). They come in pairs because the surface is symmetric: for each contour on the hill, at a positive height, there is another in the valley, at the same height with a minus sign. The one at height 0 is on its own: it is the line x = 0, where `Z` is 0.
::::
