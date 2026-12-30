---
title: Errors and testing
subtitle: What to do when something fails, and how to know your code still does what it should
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Until now, an error stopped the program. In chapter 5, the `arguments` block rejected a negative argument; in chapter 10, the class `Account` refused to let the balance go into the red, with its own error, `Account:noFunds`. In both cases, MATLAB printed the message in red, and the rest of the program didn't run.

And in the previous chapter, checking a result no longer meant seeing whether it was equal to the expected one: you had to see whether it was close. So far, we have made those checks by hand, once, when writing the chapter.

## The question

Can a program keep going when a line fails? How do you throw an error of your own, with a message that explains what happened? And how do you check, without doing it by hand every time, that a function still gives what it should after you change it?

## The idea

An **error** in MATLAB is an object, of class `MException`. It carries an **identifier**, like `MATLAB:badsubscript`, which says what kind of error it is, and a **message** for people. `error(...)` throws it; `try` and `catch` catch it: if a line in the `try` fails, the program doesn't stop, but jumps to the `catch`, with the error stored in a variable.

A **test** is code that checks code. It calls a function with data whose result is already known, and lets you know if the function doesn't return it. If you write the tests in a file, they all run with one command, `runtests`, every time you change something.

:::{important} An error is data, and a test is a question asked again and again
With `try` and `catch`, an error is no longer the end of the program: it is an object with a name and a message, and the program decides what to do with it. Catch only the errors you know how to handle; let the others stop the program. And if you check something by hand once, write it as a test: that way it will be checked automatically, every time.
:::

## Building it

### 1 · An error is an object

:::{tip} Predict
`v` has 3 boxes and we ask for the fifth. Does the program get to print “The program goes on”?
:::

```matlab
v = [3 5 7];
try
    x = v(5);
catch e
    id = e.identifier
    msg = e.message
end
disp("The program goes on")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errors-and-testing-1.json","config":{"etiqueta":"try · catch · MException","idea":"v(5) gives an error, but it is inside a try: the program doesn't stop, it jumps to the catch. e is the error, an MException object, with its identifier and its message. After the end, the program goes on.","titulo":"An error that doesn't stop anything"}}
```

`v(5)` gives the usual error: *Index exceeds the number of array elements*. But it is inside a `try`. MATLAB doesn't stop: it leaves the `try` at that line, without creating `x`, and jumps to the `catch`. There, `e` holds the error.

`e` is an object of class `MException`, with two properties that matter. `e.identifier` is `'MATLAB:badsubscript'`: the name of the error, meant for a program to read. `e.message` is the text MATLAB would have printed in red, meant for people. After the `end`, the program goes on: the last line prints “The program goes on”.

If the `try` gives no error, the `catch` doesn't run.

### 2 · Throwing your own errors

```matlab
r1 = root(9)
try
    r2 = root(-4)
catch e
    disp(e.identifier)
    disp(e.message)
end

function r = root(x)
    if x < 0
        error("root:negative", "There is no real root of %g.", x)
    end
    r = sqrt(x);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errors-and-testing-2.json","config":{"etiqueta":"error with an identifier","idea":"root checks its argument and, if it is negative, throws its own error. The error leaves the function, which doesn't finish, and reaches the catch in the main program. r2 is never created.","titulo":"A function that refuses"}}
```

`root` checks its argument before calculating. With 9, it returns 3. With −4, it calls `error`, which throws an error and ends the function right then: it never gets to `sqrt`, or to its `end`, and it returns nothing. That is why `r2` is never created.

`error` receives an **identifier**, `"root:negative"`, and a message, which can have placeholders like those of `fprintf`: `%g` is replaced with the value of `x`, and the message becomes “There is no real root of -4.”. The identifier has two parts separated by a colon: where the error comes from and what happened. MATLAB's own errors have identifiers like this too, such as `MATLAB:badsubscript`.

The error leaves the function and goes up to whoever called it, the main program, where the `catch` is waiting for it. Without the `try`, it would have stopped the whole program, as in chapter 10.

### 3 · Catching only what you know how to handle

:::{tip} Predict
Three items: `"7"`, `"x"` and `4`. What is `total` at the end?
:::

```matlab
items = {"7", "x", 4};
total = 0;
for k = 1:numel(items)
    try
        total = total + toNumber(items{k});
    catch e
        if strcmp(e.identifier, "toNumber:notANumber")
            fprintf("Skipping item %d: %s\n", k, e.message)
        else
            rethrow(e)
        end
    end
end
total

function n = toNumber(d)
    if isnumeric(d)
        n = d;
    else
        n = str2double(d);
        if isnan(n)
            error("toNumber:notANumber", "'%s' is not a number.", d)
        end
    end
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errors-and-testing-3.json","config":{"columnas":["k","total"],"etiqueta":"selective catch · rethrow","fila_en":3,"idea":"The catch looks at the identifier of the error. If it is the one for an item that isn't a number, it says so and goes on with the next one. Any other error is thrown again with rethrow, so as not to hide it.","titulo":"Skipping the bad data"}}
```

`toNumber` converts an item into a number: the `4` already is one, and `"7"` is converted with `str2double`. With `"x"`, that conversion gives `NaN`, and the function throws its error, `toNumber:notANumber`.

The `catch` doesn't treat everything the same way: first it looks at the identifier. If it is the one for an item that isn't a number, it prints a message and the loop goes on with the next item. At the end, `total` is `11`: the 7 and the 4.

If it is a **different** error, one we don't expect, `rethrow(e)` throws it again exactly as it was, and the program stops. That is the difference between handling an error and hiding it. A `catch` that catches everything and says nothing lets a genuine bug go unnoticed.

### 4 · Checking with assert

:::{tip} Predict
What does `average([])`, the average of an empty vector, give? Does the last check pass?
:::

```matlab
average = @(v) sum(v) / numel(v);
assert(average([2 4 6]) == 4)
assert(abs(average([0.1 0.2 0.3]) - 0.2) < 1e-12)
m = average([])
assert(m == 0, "average([]) gives %g, not 0", m)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errors-and-testing-4.json","config":{"etiqueta":"assert","idea":"assert checks that something is true. If it is, the program goes on without saying anything. If it isn't, it throws an error with the message you give it. The average of an empty vector is 0/0, NaN, and the last check fails.","titulo":"Checks that speak only if they fail"}}
```

`assert` is the simplest test: it checks that a condition is true. If it is, it says nothing, and the program goes on. The second `assert` uses a tolerance, as in the previous chapter: the average of 0.1, 0.2 and 0.3 isn't exactly 0.2.

The average of an empty vector is 0/0: `m` is `NaN`. And `NaN == 0` is false, so the last check fails: `assert` throws an error with the message we gave it, and the program stops at that line.

One detail: an `assert` with its own message throws an error **without an identifier** (`e.identifier` is empty text); without a message, its identifier is `MATLAB:assertion:failed`.

Is it a bug in `average`, or in the test? It depends on what we decide `average([])` should do: give `NaN`, give 0, or give a clear error. Writing the test forces you to decide. That is one of its virtues: the awkward questions come up before somebody else runs into them.

### 5 · Tests that run on their own

A single `assert` runs once. To repeat the checks every time you change something, you store them in a **test** file. The simplest kind is a script with one `%%` section per test. By convention, its name starts or ends with `test`: that way `runtests` recognizes it as a test file when it searches a folder for tests.

```matlab
% averageTest.m
average = @(v) sum(v) / numel(v);

%% Integers
assert(average([2 4 6]) == 4)

%% Decimals with tolerance
assert(abs(average([0.1 0.2 0.3]) - 0.2) < 1e-12)

%% A single value
assert(average(7) == 7)

%% No data
assert(average([]) == 0)
```

Whatever comes before the first section runs before each test. Then `results = runtests("averageTest")` runs all four, each one separately: if one fails, the others still run. Meanwhile, MATLAB prints a dot for each test, the details of each failure and, at the end, a summary with the ones that didn't pass (*Failure Summary*). The name of each test comes from the title of its section, without the spaces: `averageTest/Integers`, `averageTest/DecimalsWithTolerance`… (MATLAB replaces accented letters with `_`, so it's best to write the titles without them).

`results` is a vector with one element per test: its name, whether it passed (`Passed`), whether it failed (`Failed`) and how long it took. `table(results)` shows them as a table. Here 3 out of 4 pass. The one that doesn't is `averageTest/NoData`, the same check that failed in the previous section; the summary marks it as *Errored*, because in a test script an `assert` that fails is an error.

This is how a professional works: before changing a function, run its tests; after changing it, run them again. If one that used to pass now fails, the change has broken something, and you know it within seconds, not weeks later.

::::{div}
:class: afondo
### 6 · Tests with a class

For larger projects, MATLAB has a complete testing framework, `matlab.unittest`. Each test file is a class that inherits from `matlab.unittest.TestCase`, and each method in the `methods (Test)` block is a test. Instead of `assert`, each test uses the methods of its argument, which say more clearly what was expected.

Here, the average goes in a class with a static method, and it decides what to do with the empty vector: give a clear error.

```matlab
classdef Statistics
    methods (Static)
        function m = average(v)
            if isempty(v)
                error("Statistics:empty", "An empty vector has no average.")
            end
            m = sum(v) / numel(v);
        end
    end
end
```

```matlab
classdef StatisticsTest < matlab.unittest.TestCase
    methods (Test)
        function integers(testCase)
            testCase.verifyEqual(Statistics.average([2 4 6]), 4)
        end
        function decimals(testCase)
            testCase.verifyEqual(Statistics.average([0.1 0.2 0.3]), 0.2, "AbsTol", 1e-12)
        end
        function emptyVector(testCase)
            testCase.verifyError(@() Statistics.average([]), "Statistics:empty")
        end
    end
end
```

`verifyEqual(actual, expected)` compares two values, and with `"AbsTol"` (or `"RelTol"`) it allows a tolerance: it is the comparison from the previous chapter, ready-made. `verifyError` checks the opposite of what you usually check: that the function **does** give an error, and precisely the one with that identifier. That is why identifiers matter: with them, a test tells the error you expected apart from any other.

`runtests("StatisticsTest")` runs the three methods, and all three pass: MATLAB prints three dots and no failure summary. If a comparison fails, the report says which value came back, which one was expected and how big the error is. And `runtests`, with nothing between the parentheses, runs all the tests in the current folder: that is how you check a whole project with a single command.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Catch | `try … catch e … end` | `try: … except Exception as e:` | `try … catch e … end` |
| Throw | `error("root:negative", "…")` | `raise ValueError("…")` | `error("…")` or `throw(DomainError(x))` |
| What kind of error it is | the identifier, a piece of text | the class of the exception | the type of the exception |
| Throw it again | `rethrow(e)` | `raise` | `rethrow()` |
| Always do something on the way out | `onCleanup` | `finally` | `finally` |
| Quick check | `assert(cond, "…")` | `assert cond, "…"` | `@assert cond "…"` |
| Tests | `matlab.unittest`, `runtests` | `pytest` (not part of the language) or `unittest` | `Test`: `@testset`, `@test` |
| Equal with a tolerance | `verifyEqual(a, b, "AbsTol", 1e-12)` | `a == pytest.approx(b)` | `@test a ≈ b atol=1e-12` |
| Expect an error | `verifyError(f, "id")` | `pytest.raises(ValueError)` | `@test_throws DomainError f()` |

Checked for this book with Python 3.13, pytest and Julia 1.13. The big difference is how you say what kind of error it is: Python and Julia use a **class** or a **type** for each error, and MATLAB uses a **piece of text**, the identifier. MATLAB has no `finally`: whatever must always be done, whether or not there is an error, is left to an `onCleanup` object, which does its job when it disappears.
:::

## Connections

- The validation errors of the `arguments` block come from *Scripts and functions*.
- The error with an identifier, `Account:noFunds`, from *Your own classes*.
- `str2double` and its `NaN`, from *Text: char and string*.
- The tolerances of `verifyEqual`, from *Precision and numeric types*.

## What is still missing

`runtests("StatisticsTest")` found the test class, and the class found `Statistics`, without either being told where the other was. How does MATLAB know where to look for a file? What happens if two files have the same name, or if a variable has the same name as a function? And how do you divide a project into folders, so that others can use it? That is the next chapter: *Projects, packages and the path*.

## Exercises

1. **The catch that never runs.** What does this program print: `try, x = 1 + 1, catch, disp("Error"), end`?

2. **Which is which.** What identifiers do these errors have: `[1 2] * [3 4]`, `undefinedFunction(3)` and `ones(2, 3) + ones(3, 2)`? Catch them with `try`/`catch` and print `e.identifier`.

3. **Your own error.** Write a function `age = askAge(n)` that throws the error `askAge:outOfRange` if `n` isn't between 0 and 130, with a message that includes the value. Try it with 40 and with 200.

4. **Hiding a bug.** What is wrong with this code? `try, result = compute(data); catch, result = 0; end`

5. **Fix average.** Decide what `average([])` should return and change the anonymous function so that the last test in section 5 passes (or change the test). What do you choose, and why?

6. **Assert with a tolerance.** Does `assert(0.1 + 0.2 == 0.3)` pass? Rewrite it in two ways so that it does.

::::{div}
:class: afondo
7. **A test that fails.** Add to `StatisticsTest` a method `oneNumber` that checks that the average of `7` is `7`, and another, `wrong`, that checks that the average of `[1 2]` is `1`. What does `runtests` say?

8. **Always on the way out.** A function opens a file with `fopen` and closes it at the end with `fclose`. If it gives an error halfway through, the file stays open. How does `cleanup = onCleanup(@() fclose(fid))` fix it?
::::

## Answers

1. It prints `x = 2`. If the `try` gives no error, the `catch` doesn't run.

2. `[1 2] * [3 4]` gives `MATLAB:innerdim` (the dimensions don't match for matrix multiplication); `undefinedFunction(3)` gives `MATLAB:UndefinedFunction`; and `ones(2, 3) + ones(3, 2)` gives `MATLAB:sizeDimensionsMustMatch` (the sizes aren't compatible). To see them, catch them one by one, with `try, [1 2] * [3 4], catch e, disp(e.identifier), end`.

3. One solution:

   ```matlab
   function age = askAge(n)
       if n < 0 || n > 130
           error("askAge:outOfRange", "Age %g is outside [0, 130].", n)
       end
       age = n;
   end
   ```

   `askAge(40)` returns 40; `askAge(200)` stops with the message *Age 200 is outside [0, 130].*

4. It catches **any** error, without looking at which one it is or saying anything: a badly typed value, a bug in `compute`, a variable that doesn't exist… They all end up as a 0 that looks like a result. It's better to catch only the error you know how to handle, by its identifier, and let the others stop the program (`rethrow`); or, at the very least, give a `warning`.

5. You can defend any of the three, as long as you write it down in the test. Giving 0 (`average = @(v) sum(v) / max(numel(v), 1)`) hides the fact that there was no data. Giving `NaN` is what MATLAB's own `mean([])` does. Giving a clear error, like `Statistics.average`, forces the caller to think about the empty case. The one thing you can't do is leave it undecided.

6. It doesn't pass: `0.1 + 0.2` isn't exactly 0.3. It does pass with a tolerance, `assert(abs(0.1 + 0.2 - 0.3) < 1e-12)`, or with `isapprox`, `assert(isapprox(0.1 + 0.2, 0.3))`.

::::{div}
:class: afondo
7. `oneNumber` passes and `wrong` doesn't. The report says *Verification failed in StatisticsTest/wrong* and explains it with a table: the actual value (*Actual*) is 1.5, the expected one (*Expected*) is 1, and the error is 0.5. At the end, the summary marks `wrong` as *Failed by verification*: it isn't an error in the program, but a check that isn't met.

8. `onCleanup` creates an object that, when it disappears, runs the function it was given. The variables of a function disappear when you leave it, whether it ends well or with an error. So `fclose(fid)` always runs, no matter what. It is what `finally` does in Python and Julia.
::::
