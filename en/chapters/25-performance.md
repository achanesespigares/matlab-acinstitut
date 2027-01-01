---
title: Performance and parallelism
subtitle: Where a program's time goes, how to measure it without guessing, and what parallelism can really do
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In chapter 17, vectorizing made a sum 35 times faster, and in chapter 18 we saw that copying 80 MB takes tens of milliseconds. We measured with `timeit` and with `tic` and `toc`, but always something we already suspected was slow.

In the previous one, a Live Script ran a section again every time a slider moved. If that section takes ten seconds, the slider is useless.

## The question

Where does a program's time go, and how do you know without guessing? What should you change first: the algorithm, the code or the machine? And the computer has several cores: how much do you gain by dividing the work among them, and what do you need to do it in MATLAB?

## The idea

Before changing anything to make it go faster, you have to **measure**. The time almost always goes into a few lines, and they usually aren't the ones you think. MATLAB's **profiler** tells you which ones they are.

And there is an order for tackling them. First, the **algorithm**: doing less work gains more than doing it fast. Then, the **code**: vectorizing, preallocating memory and not repeating calculations inside a loop. And finally, **parallelism**, which has a ceiling: the part of the program that can't be divided.

:::{important} Measure, change what weighs most and measure again
An optimization that hasn't been measured is an assumption. Measure with `timeit` or with the profiler, change the algorithm first, and leave dividing the work among cores for last: it only speeds up the part that can be divided, and never beyond what the other part allows.
:::

## Building it

### 1 · Doing less work

:::{tip} Predict
Are there any repeated numbers in `v`? How many pairs does the double loop compare?
:::

```matlab
v = [7 3 9 3 5 9];
comparisons = 0;
found = false;
for i = 1:numel(v)
    for j = i+1:numel(v)
        comparisons = comparisons + 1;
        if v(i) == v(j)
            found = true;
        end
    end
end
found, comparisons
s = sort(v)
repeated = any(diff(s) == 0)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/25-performance-1.json","config":{"columnas":["i","j","comparisons","found"],"etiqueta":"counting the work","idea":"The double loop compares each number with all the ones after it: 15 pairs with 6 numbers. Once sorted, the repeated ones end up together, and you only have to look at each number and the next one: 5 comparisons.","titulo":"Looking for repeats in two ways"}}
```

The double loop compares each number with all the ones after it: the first with 5, the second with 4… In total, 5 + 4 + 3 + 2 + 1 = 15 pairs. With *n* numbers it is *n*(*n* − 1)/2: with 1000, that is already 499,500.

Once sorted, the repeated ones end up next to each other: `s` is `[3 3 5 7 9 9]`. You only have to look at each number and the next one. `diff(s)` gives the 5 differences, and a repeat is a difference of 0. Sorting costs something too, but much less: the work `sort` does grows like *n* log *n*, and the work the double loop does grows like *n*².

With 6 numbers you don't notice the difference. With 5000 random numbers, on a GitHub computer, the double loop took 22.4 ms, and `sort` with `diff` took 0.258 ms: 87 times less. No vectorizing and no extra core gets the double loop anywhere near that. The algorithm comes first.

### 2 · Not repeating what doesn't change

:::{tip} Predict
How many times is `mean(x)` calculated? Does its value change from one pass to the next?
:::

```matlab
x = [2 4 4 4 5 5 7 9];
calls = 0;
total = 0;
for k = 1:numel(x)
    m = mean(x);
    calls = calls + 1;
    total = total + (x(k) - m)^2;
end
calls
dev = sqrt(total / numel(x))
m = mean(x);
dev2 = sqrt(sum((x - m).^2) / numel(x))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/25-performance-2.json","config":{"columnas":["k","m","total"],"etiqueta":"out of the loop","idea":"mean(x) gives 5 on every pass, because x doesn't change: the loop calculates it 8 times for nothing. Calculated once, outside, the result is the same.","titulo":"An average that is calculated eight times"}}
```

To find how far the grades stray from their average, you need the average. Inside the loop, `mean(x)` is calculated on each pass, 8 times, and it always gives 5: `x` doesn't change. Each time it goes through the 8 numbers. In total, the loop does about 8 × 8 = 64 additions to calculate an average that only had to be calculated once.

Outside the loop, it is calculated once. And the rest can be written without a loop, as in chapter 17: `dev2` also gives 2.

With 20,000 numbers, the loop with the average inside took 67.6 ms, and the one with the average outside took 0.033 ms. It is the same thing as the double loop in section 1: work that grows like *n*², hidden inside a single innocent-looking line.

### 3 · The ceiling of parallelism

:::{tip} Predict
90% of a program can be divided among cores; 10% can't. With 1024 cores, how many times faster does it go?
:::

```matlab
p = 0.9;
cores = [1 2 4 8 16 64 1024];
speedup = 1 ./ ((1 - p) + p ./ cores)
ceiling = 1 / (1 - p)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/25-performance-3.json","config":{"etiqueta":"Amdahl's law","idea":"If the program took 1 unit of time, the part that isn't divided still takes 1 − p, and the part that is divided takes p divided by the number of cores. With p = 0.9, no matter how many cores there are, it never goes below 0.1: it goes at most 10 times faster.","titulo":"What can't be divided"}}
```

If the program took 1 unit of time, with *N* cores the part that is divided takes *p*/*N*, and the part that isn't still takes 1 − *p*. The speedup is 1 / ((1 − *p*) + *p*/*N*). This is **Amdahl's law**.

With 2 cores, the program goes 1.82 times faster; with 4, 3.08; with 1024, 9.91. It never gets to 10: the 10% that isn't divided still takes the same time. (`ceiling` comes back as `10.0000`, and not `10`, because 1 − 0.9 isn't exactly 0.1: that is what chapter 21 was about.) If only half can be divided, the ceiling is 2, and with 4 cores you get to 1.6.

And that is assuming that dividing the work is free. It isn't: you have to get the workers ready, send them the data and collect the results. With little work, dividing it costs more than you gain.

### 4 · Measuring

`tic` and `toc` measure the time between the two commands: they are good for getting an idea. But a single measurement is misleading. The first time you call a function, MATLAB has to read it and prepare it, and it takes longer: on GitHub, with a small function, 0.100 ms for the first call and 0.068 ms for the second. And times change a little from one run to another. `timeit(@() f(x))` calls the function several times, discards the first ones and gives a typical time.

To find out **where** the time goes, use the profiler:

```matlab
profile on
report(y);
profile off
profile viewer
```

`profile viewer` opens a report with each function that has run, how many times it was called and how much time was spent inside it, line by line. `profile("info")` gives the same thing as a structure, to read it from code.

Here, `report` calls three functions: `clean`, `arrange` and `summarize`, once each. Which one is slow? The profiler tells you: `arrange`. On GitHub, `report` took 10.8 ms in total, because its time includes the time of the other three; of those, `arrange` took 8.1 ms, `summarize` 2.2 and `clean` 0.3. `arrange` is the one to look at: even if the other two took no time at all, the report would only gain 23%.

### 5 · The cores you already use

Many MATLAB functions already use all the cores without you asking: multiplying large matrices, solving systems with `\` or the Fourier transform, for example. This is **implicit multithreading**. `maxNumCompThreads` tells you how many computational threads MATLAB can use.

On GitHub, this book starts MATLAB with a single thread, so that the results are the same on every machine: `maxNumCompThreads` gives 1. And started that way, MATLAB doesn't let you change it: `maxNumCompThreads("automatic")` gives the error *MATLAB has computational multithreading disabled*. That is why the gain isn't measured here. With one thread, the product of two 2000 × 2000 matrices took 184 ms. On your computer, measure it with `timeit(@() M * M)` after `maxNumCompThreads(1)` and after `maxNumCompThreads("automatic")`.

A loop in which each pass needs the result of the previous one has nothing to divide: it is just as fast with one thread as with many.

That is why vectorizing doesn't just remove the loop: it also gives MATLAB large operations, which it can divide among the cores on its own.

::::{div}
:class: afondo
### 6 · Parallelism by hand

**`parfor`.** A `parfor` is a `for` whose passes can be done in any order, and that is why they can be divided among workers:

```matlab
c = zeros(1, 6);
parfor k = 1:6
    c(k) = k^2;
end
```

Each pass must be able to stand on its own: it can't use what another one calculated. Dividing them among several workers requires the **Parallel Computing Toolbox**. [Without it, MATLAB runs the loop serially, and the order of the passes isn't guaranteed](https://www.mathworks.com/help/matlab/ref/parfor.html). On GitHub, without the toolbox installed, a `parfor` that prints the number of each pass did the passes in reverse: from 6 to 1. The result, `c`, is the same: `[1 4 9 16 25 36]`.

**`parfeval` and `backgroundPool`.** Since R2021b, MATLAB has had a group of workers that run in the background, `backgroundPool`, with no toolbox needed. `parfeval` sends it a function and immediately returns a **future**, an object that will hold the result when it is finished:

```matlab
f = parfeval(backgroundPool, @magic, 1, 3);   % 1 result, from magic(3)
% … the program goes on with other things …
r = fetchOutputs(f)                            % waits, if need be, and collects it
```

On GitHub, `f` is an object of class `parallel.FevalFuture` and `r` is the 3 × 3 magic square. But [without the toolbox, `backgroundPool` has a single worker](https://www.mathworks.com/help/matlab/ref/parallel.backgroundpool.html): `pool.NumWorkers` gives 1. Its purpose isn't to go faster, but to avoid waiting: loading data or a long calculation goes on in the background, while the program (or an app with buttons) keeps responding.

With the toolbox, `parpool` opens as many workers as there are cores, and `parfor` and `parfeval` really do divide the work. Even so, Amdahl still rules: the algorithm and the measurement always come first.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Measure once | `tic`, `toc` | `time.perf_counter()` | `@time` |
| Measure properly | `timeit(@() f(x))` | `timeit` | `@btime` (BenchmarkTools) |
| Profiler | `profile on` / `profile viewer` | `cProfile` | `@profile` (Profile) |
| Implicit multithreading | yes, in operations with large vectors and matrices | in NumPy (linear algebra) | in linear algebra (BLAS) |
| Parallel loop | `parfor` (toolbox) | `multiprocessing`, `concurrent.futures` | `Threads.@threads` |
| A task in the background | `parfeval(backgroundPool, …)` | `concurrent.futures.Executor.submit` | `Threads.@spawn` |
| Collect the result | `fetchOutputs(f)` | `f.result()` | `fetch(t)` |

Checked for this book with Python 3.13 and Julia 1.13. Julia has threads in the language itself: you start it with `julia -t 4`, and `Threads.@threads` divides up a loop with nothing else needed. In Python, for years, threads couldn't run Python code at the same time because of the GIL, and that is why processes are used to divide up calculations. Since 3.13 there has been a separate version without it, experimental at first.
:::

## Connections

- Vectorizing, `timeit`, and the cost of growing a vector, from *Vectorizing*.
- The cost of a copy, from *Copy-on-write*.
- The anonymous functions that `timeit` and `parfeval` receive, from *Anonymous functions and scopes*.
- The sections that run again with a slider, from *Live Scripts*.

## What is still missing

This chapter closes Part V, and the book has now covered the whole language: the data, the functions, how MATLAB works internally and how you work with it. What's left is to put it all together in something real: some data that arrives with noise, a model, a figure that explains it. That is what the two projects at the end do. The first is *Filtering an audio signal*.

## Exercises

1. **Counting before measuring.** How many pairs does the double loop in section 1 compare with 1000 numbers? With 10,000? How many times more, when you multiply the data by 10?

2. **A single measurement.** You measure a function with `tic` and `toc` and it gives 40 ms; you measure it again and it gives 3 ms. What happened? Which measurement would you report?

3. **Out of the loop.** What does this loop calculate more often than it needs to, and how do you fix it? `for k = 1:numel(x), y(k) = x(k) / max(abs(x)); end`

4. **Amdahl with half.** If only half of a program can be divided, how much do you gain with 4 cores? And with infinitely many?

5. **parfor without the toolbox.** You change a `for` to a `parfor` in a MATLAB without the Parallel Computing Toolbox. Does it go faster? Can the result change?

6. **The profiler.** In the profiler's report, one function takes 80% of the time and another takes 2%. If you make the second one ten times faster, how much do you gain in total?

::::{div}
:class: afondo
7. **A loop that can't be divided.** Can you turn this loop into a `parfor`? `s = zeros(1, 10); s(1) = 1; for k = 2:10, s(k) = 2*s(k-1) + 1; end`

8. **Without waiting.** An app with a button loads a huge file that takes 20 seconds. What good is `parfeval(backgroundPool, …)` here, even though it has only one worker?
::::

## Answers

1. With 1000, 1000 · 999 / 2 = 499,500. With 10,000, 49,995,000: about 100 times more. The work grows like *n*²: ten times more data, a hundred times more work.

2. The first time, MATLAB had to read and prepare the function: that measurement includes a cost that isn't repeated. A single measurement doesn't tell you much. It's better to use `timeit(@() f(x))`, which calls it several times and gives a typical time.

3. `max(abs(x))` is calculated on each pass and always gives the same thing. Calculate it once outside, `mx = max(abs(x));`, or, better still, without a loop: `y = x / max(abs(x));`.

4. With 4 cores, 1 / (0.5 + 0.5/4) = 1.6 times faster. With infinitely many, 1 / 0.5 = 2: never more than double.

5. It doesn't go faster: without the toolbox, the passes are done one after another. The result doesn't change if the passes are independent, which is what `parfor` requires. What can change is the order: if a pass prints in the Command Window, the lines may appear in a different order.

6. Almost nothing. If the second goes from 2% to 0.2%, the program takes 98.2% of the time it took: less than 2% faster. You have to tackle the one that takes 80%.

::::{div}
:class: afondo
7. No: each pass needs the result of the previous one, `s(k-1)`. `parfor` requires each pass to be able to stand on its own, and MATLAB rejects it when it reads the file, before running anything: *The parfor-loop variable 's' is indexed using the loop variable, but it is not a valid sliced output variable.* Here there is another way out: `s(k)` is 2^*k* − 1, and you calculate it without a loop, `s = 2.^(1:10) - 1`.

8. So that the app doesn't freeze: the loading goes on in the background, in the `backgroundPool` worker, and the app keeps responding to the buttons. When the future finishes, `fetchOutputs` collects the data. It doesn't finish any sooner, but nobody is left staring at a window that doesn't respond.
::::
