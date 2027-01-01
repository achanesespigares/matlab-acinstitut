---
title: Projects, packages and the path
subtitle: How MATLAB finds what you call, and how to organize your code so that others can use it
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Since chapter 5 you have been writing functions in files and calling them by name. That worked, and you didn't have to do anything else, because the files were in the folder you were working in.

In the previous chapter, `runtests("StatisticsTest")` found the test class, and the class found `Statistics`, without anybody telling either of them where the other was. And in chapter 20 we saw that each function has its own workspace: the names inside don't get mixed up with the ones outside.

## The question

When you type `mean(v)`, which `mean` runs, and where does MATLAB look for it? What happens if a variable, or a file of yours, has the same name as a MATLAB function? And how do you divide code into folders so that names don't clash and others can install it?

## The idea

In MATLAB, a name is always looked up in the **same order**, and the first match wins. Variables come first. Next come the functions in the file itself, then the ones in a `private` folder, then the ones in the **current folder** and, last of all, the ones on the **search path**, or just **path**: an ordered list of folders that MATLAB goes through from first to last.

So that names don't clash, functions are grouped into **namespaces**, folders whose name starts with `+`: `geo.area` and `land.area` are two different functions. And for sharing code, MATLAB has **packages**, which are installed with one command, and **projects**, which are described in a text file.

:::{important} The first one found wins
MATLAB doesn't warn you when one name hides another: it runs the first one it finds. `which` tells you which one it is. Don't give a variable or a file the same name as a function you use, keep your functions in folders with a name of their own, and add to the path only what you need.
:::

## Building it

### 1 · A variable hides a function

:::{tip} Predict
`max` is 3. What does `max(1)` give? What about `max([4 9 2])`?
:::

```matlab
max = 3;
a = max(1)
try
    m = max([4 9 2])
catch e
    disp(e.message)
end
clear max
m = max([4 9 2])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-projects-and-path-1.json","config":{"etiqueta":"variable · function · clear","idea":"max = 3 creates a variable with the same name as the function max. From that moment on, max(...) isn't a call, it is an index. clear max deletes the variable, and the name belongs to the function again.","titulo":"A variable called max"}}
```

`max = 3` creates a variable with the same name as the function `max`. Variables come first in the search order, so from that moment on `max(...)` is no longer a call: it is an index.

`max(1)` is the first box of the variable, 3. There is no error or warning: the result is wrong and nothing says so. `max([4 9 2])` asks for boxes 4, 9 and 2 of a variable that has only one, and the error is *Index exceeds the number of array elements. Index must not exceed 1.*. It says nothing about maximums.

`clear max` deletes the variable, and the name belongs to the function again: `m` is 9.

That is why it's a bad idea to call a variable `max`, `sum`, `length` or `image`. If it happens to you, `clear` removes the variable, and the name goes back to the function.

### 2 · A local function beats MATLAB's

:::{tip} Predict
This file defines its own function `mean`. What is `m`?
:::

```matlab
v = [1 2 9];
m = mean(v)

function r = mean(x)
    r = median(x);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-projects-and-path-2.json","config":{"etiqueta":"local function","idea":"A local function comes before all the ones on the path. Here, somebody has written a mean that actually gives the median, and mean(v) calls that one, not MATLAB's.","titulo":"A mean that isn't MATLAB's"}}
```

Local functions, the ones at the end of the file, are looked up before the ones on the path. Here, somebody has written a `mean` that actually gives the median, and `mean(v)` calls that one: `m` is 2, not 4. Inside this file, MATLAB's `mean` can no longer be called by its name.

What a local function hides stays inside its file. Outside, in the Command Window or in another file, `mean` is MATLAB's again.

### 3 · The path: a list of folders

:::{tip} Predict
The program writes a function, `twice.m`, in a new folder. Does MATLAB find it before the `addpath`?
:::

```matlab
folder = fullfile(tempdir, "watch23");
mkdir(folder);
writelines(["function y = twice(x)", "y = 2*x;", "end"], fullfile(folder, "twice.m"))
before = exist("twice")
addpath(folder)
during = exist("twice")
d = twice(21)
rmpath(folder)
after = exist("twice")
rmdir(folder, "s")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-projects-and-path-3.json","config":{"etiqueta":"addpath · rmpath · exist","idea":"The new folder isn't the current one and isn't on the path: MATLAB doesn't see twice.m. addpath adds it to the beginning of the path, and now the function exists. rmpath removes it, and it no longer exists.","titulo":"A folder on the path"}}
```

`tempdir` is the system's folder for temporary files; on Linux, `/tmp/`. Inside it, the program creates the folder `watch23`, and `writelines` writes a three-line file there: a function, `twice`, like the ones in chapter 5.

`exist` tells you what a name is to MATLAB, with a number: 0 if it doesn't find it; 1 if it is a variable; 2 if it is a file in the current folder or on the path; 5 if it is a built-in MATLAB function. At first, `before` is 0: the new folder isn't the current one and isn't on the path, and MATLAB doesn't see the file.

`addpath(folder)` adds it **to the beginning** of the path. Now `exist` gives 2, and `twice(21)` gives 42. `rmpath(folder)` removes it, and `twice` no longer exists: `after` is 0 again. At the end, `rmdir(folder, "s")` deletes the folder with everything in it.

`path` prints the whole path. On the GitHub machine where this book is checked, with MATLAB alone, it has 662 folders, almost all of them MATLAB's. The current folder (`pwd`) isn't on the list, but MATLAB looks there first: that is why, until now, your functions were found without any help.

What `addpath` does lasts until you close MATLAB. If you want it to last, `savepath` saves the path, for you and for all your projects. But it's better for each project to say which folders it needs: we will see that in section 6.

### 4 · A file with a borrowed name

:::{tip} Predict
There is a `mean.m` that actually gives the maximum, in a folder that is added to the path. What are `a`, `b` and `c`?
:::

```matlab
folder = fullfile(tempdir, "borrowed23");
mkdir(folder);
writelines(["function r = mean(x)", "r = max(x);", "end"], fullfile(folder, "mean.m"))
v = [1 2 9];
a = mean(v)
addpath(folder)
b = mean(v)
mine = contains(which("mean"), "borrowed23")
rmpath(folder)
c = mean(v)
rmdir(folder, "s")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-projects-and-path-4.json","config":{"etiqueta":"the path has an order","idea":"MATLAB's mean is in one of its folders on the path. addpath puts the new folder ahead of all of them, and its mean.m is found first. which tells you which one will run. When you remove the folder, MATLAB's comes back.","titulo":"A mean.m out in front"}}
```

MATLAB's `mean` is a file, `mean.m`, in one of its folders on the path. At first, it is the only one: `a` is 4.

`addpath` puts the new folder **ahead** of all of them. Now there are two `mean.m` files, and MATLAB runs the first one it finds as it goes through the path: the new one. `b` is 9, the maximum, and nothing warns you of the change.

`which("mean")` tells you which file will run when you type `mean`. Now it is the one in the folder `borrowed23`: `mine` is true. When you remove the folder with `rmpath`, MATLAB's comes back: `c` is 4.

`which mean -all` lists all the `mean`s there are, in the order in which they are found. The first one wins, and MATLAB marks the function it hides as *Shadowed*. With the folder on the path, the list starts like this:

```text
/tmp/borrowed23/mean.m
MATLABROOT/toolbox/matlab/datafun/mean.m                       % Shadowed
MATLABROOT/toolbox/matlab/datatypes/datetime/@datetime/mean.m  % datetime method
```

`MATLABROOT` is the folder where MATLAB is installed. The second line is MATLAB's `mean`, which is now hidden. After it come five more, like the one on the third line, that aren't hidden: they are methods, the `mean` of a class, such as `datetime` or tables. MATLAB uses them when the argument is of that class, like the methods in chapter 10.

If the folder is added **to the end** of the path, with `addpath(folder, "-end")`, MATLAB's `mean` is found first, and it is the one that wins: it gives 4.

This doesn't happen with MATLAB's built-in functions, like `max` or `sum`. A `max.m` of yours, script or function, doesn't hide them, whether it is on the path or in the current folder. MATLAB warns you when you add the folder to the path, or when you go into it with `cd` (*Function max has the same name as a MATLAB built-in*), and keeps using its own. The built-in functions are the ones that give 5 with `exist`.

### 5 · Namespaces

Two functions from two different projects can have the same name: an `area` that calculates the area of a circle, and another that calculates the area of a rectangular plot of land. If both are on the path, only the first one runs.

The solution is a **namespace**: a folder whose name starts with `+`. You call what is inside it with the name of the folder in front, without the `+`, and a dot.

```text
my_stuff/
├── +geo/
│   ├── area.m        function a = area(r)            a = pi*r^2;
│   └── perimeter.m   function p = perimeter(r)       p = 2*pi*r;
└── +land/
    └── area.m        function a = area(len, wid)     a = len*wid;
```

```matlab
addpath("my_stuff")
geo.area(2)
land.area(3, 4)
```

`geo.area(2)` is the area of the circle of radius 2, 12.5664, and `land.area(3, 4)` is the area of the 3 by 4 plot, 12. Both functions are called `area`, and they don't clash with each other, or with `area`, MATLAB's plotting function.

What goes on the path is the folder that **contains** `+geo`, not `+geo`. If you try to add `+geo`, MATLAB doesn't add it and warns you: *Namespace directories not allowed in MATLAB path*. And without `my_stuff` on the path, `geo.area(2)` gives the error *Unable to resolve the name 'geo.area'*.

Writing `geo.` in front of every call can get tiring. `import` saves you the trouble:

```matlab
import geo.*
perimeter(2)
area(2)
```

`import geo.*` imports everything in `geo`: `perimeter(2)` gives 12.5664, and `area(2)` is `geo.area`, 12.5664, and not the plotting function. Imported names are looked up right after local functions, before the current folder and the path. With `import geo.area`, which names a single function, it comes even earlier: right after the variables.

MATLAB uses namespaces for its own tools. In the previous chapter, `matlab.unittest.TestCase` was the class `TestCase` in the namespace `unittest`, inside the namespace `matlab`. Up to R2023b, these `+` folders were called “packages”. [In R2024a they were renamed namespaces](https://www.mathworks.com/matlabcentral/answers/2173198-are-namespaces-packages), because the word “package” was reserved for something else: the topic of the next section.

::::{div}
:class: afondo
### 6 · Private folders, packages and projects

**`private` folders.** A folder called `private` isn't added to the path. Its functions can be called only by the files in the folder that contains it. It is for helper functions that nobody else should use.

```text
utilities/
├── main.m            function y = main(x)        y = helper(x) + 1;
└── private/
    └── helper.m      function y = helper(x)      y = 10*x;
```

With `utilities` on the path, `main(3)` gives 31: `main` finds `helper` in its `private` folder. But from the Command Window, `exist("helper")` gives 0, and `helper(3)` gives the error `MATLAB:UndefinedFunction`: *Undefined function 'helper' for input arguments of type 'double'*. The function exists, but not for anybody outside.

**Packages.** Since R2024b, a package is a folder with code and a file that describes it: `resources/mpackage.json`, with its name, its version and the packages it needs. `mpmcreate` creates one from a folder:

```text
Greetings/
└── greet.m           function s = greet(name)      s = "Hello, " + name + ".";
```

```matlab
pkg = mpmcreate("Greetings", "Greetings", Version="1.0.0");
```

`mpmcreate` writes the file that describes the package, in a new folder, `resources`, inside `Greetings`. These are some of its lines:

```json
{
    "name": "Greetings",
    "version": "1.0.0",
    "id": "…",
    "displayName": "Greetings",
    "dependencies": [],
```

`mpmcreate` also installs the package in place: the folder `Greetings` goes on the path, and `greet("Ana")` gives `"Hello, Ana."`. `pkg` is an object of class `matlab.mpm.Package`, with the name, the version and whether it is installed: `pkg.Installed` is true. Checked on GitHub with MATLAB R2026b. The `id` is a unique identifier, different every time.

To use somebody else's package, `mpminstall` copies it to MATLAB's add-ons folder and adds it to the path, along with all the packages it depends on. It can install a package from a folder, `mpminstall("Greetings")`, or look for it by name and version, `mpminstall("Greetings@1.0.0")`. `mpmlist` lists the ones installed, and `mpmuninstall("Greetings")` takes it off the path: it prints *Uninstallation complete*, and `greet` no longer exists. A package installed in place, like this one, stays in its folder: MATLAB doesn't delete it. Since R2026b, [packages are shared and installed through File Exchange](https://www.mathworks.com/products/new_products/release-highlights.html), the MATLAB community's website for code.

**Projects.** A project is a folder that knows what it needs: which folders go on the path while it is open, which packages it uses and what runs when you open or close it. Since R2026b, all of that can go in a single text file, [`matlab.toml`](https://www.mathworks.com/help/matlab/ref/matlab.toml.html), in the project's folder:

```toml
name = "Watch"

[folders]
path = ["src"]

[dependencies]
Greetings = ">=1.0"
```

`project = openProject("Watch")` opens the project. Checked on GitHub with a `matlab.toml` like this one, without the `[dependencies]` part, and a function `triple` in `src`: while the project was open, `triple(5)` gave 15. When it was closed, with `close(project)`, `src` came off the path, and `exist("triple")` gave 0 again.

This way, whoever receives your project doesn't have to know which folders to add to the path or what to install: they open the project, and MATLAB sets it up. And the path of each project stays with that project, without getting mixed up with the others'.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Where names are looked up | the current folder and the path, `path` | `sys.path` | `LOAD_PATH` |
| Add a folder | `addpath(folder)` | `sys.path.insert(0, folder)` | `push!(LOAD_PATH, folder)` |
| Where does it come from? | `which mean` | `module.__file__` | `@which sum([1, 2])` |
| Namespace | a `+geo` folder: `geo.area(2)` | a module: `geo.area(2)` | `module Geo … end`: `Geo.area(2)` |
| Import everything | `import geo.*` | `from geo import *` | `using .Geo` |
| For internal use only | `private` folder | `_name` (by convention) | whatever isn't exported |
| Install a package | `mpminstall` (File Exchange) | `pip install` (PyPI) | `Pkg.add` (General registry) |
| Describe the project | `matlab.toml` | `pyproject.toml` | `Project.toml` |

Checked for this book with Python 3.13 and Julia 1.13. All three now describe a project in a TOML file. And in all three, a file of yours can hide one that belongs to the language: in Python, a `random.py` in your folder hides the `random` module. With `python3 -c`, `random.randint(1, 6)` called the function in the new file, which always returned 4.
:::

## Connections

- Functions in files and local functions come from *Scripts and functions*.
- The workspace of each function, from *Anonymous functions and scopes*.
- `runtests` and `matlab.unittest.TestCase`, from *Errors and testing*.
- Classes in their own file, from *Your own classes*.

## What is still missing

So far, a MATLAB program is code and comments. The text that explains what it does, the formulas, the results and the figures go separately: in the Command Window, in another window or in a separate document. Can you have it all in a single file, which you read like a report and run like a program? That is the next chapter: *Live Scripts*.

## Exercises

1. **A variable called sum.** What do `sum = 10; s = sum(1)` and then `sum([1 2 3])` give? How do you get the function back?

2. **What each name is.** Without running it, what number does `exist` give for `"pi"`, `"sum"`, `"mean"`, `"noSuchThing"` and, after `x = 1`, for `"x"`? Check it.

3. **Your first folder.** Write a function `squared.m` in a new folder, add it to the path, calculate `squared(7)` and take it off the path. What does `exist("squared")` give before, during and after?

4. **A script with the name of a function.** You save a script in a file `max.m` and add its folder to the beginning of the path. What happens when you add it, and when you type `max([1 2])`? Would the same thing happen with a `mean.m`?

5. **In front or behind.** With the `mean.m` from section 4, what does `mean([1 2 9])` give if the folder is added with `addpath(folder, "-end")`? What if you don't add it to the path, but do `cd(folder)` instead?

6. **A namespace of your own.** Create a namespace `conv` with a function `kmToMiles` (one mile is 1.609344 km). How many miles is a marathon, 42.195 km? How do you call it without writing `conv.` in front?

::::{div}
:class: afondo
7. **Private things.** With the folder `utilities` from section 6 on the path, why does `main(3)` work when `helper(3)` doesn't? What would you have to change to be able to call `helper` from outside, and why might that be a bad idea?

8. **Your matlab.toml.** Write the `matlab.toml` of a project called `Analysis`, which puts the folders `src` and `utilities` on the path, and needs the package `Greetings` in version 1.2 or later.
::::

## Answers

1. `s` is 10: `sum(1)` is the first box of the variable `sum`. `sum([1 2 3])` gives the error *Index exceeds the number of array elements. Index must not exceed 1.*: it asks for three boxes of a variable that has one. `clear sum` deletes the variable, and `sum([1 2 3])` gives 6 again.

2. `pi` gives 5 and `sum` gives 5: they are built-in MATLAB functions. `mean` gives 2, because it is a file, `mean.m`, on the path. `noSuchThing` gives 0, and `x`, after `x = 1`, gives 1: it is a variable.

3. As in section 3:

   ```matlab
   folder = fullfile(tempdir, "mine");
   mkdir(folder);
   writelines(["function y = squared(x)", "y = x^2;", "end"], fullfile(folder, "squared.m"))
   exist("squared")         % 0
   addpath(folder)
   exist("squared")         % 2
   squared(7)               % 49
   rmpath(folder)
   exist("squared")         % 0
   ```

4. When you add the folder, MATLAB warns you: *Function max has the same name as a MATLAB built-in. We suggest you rename the function to avoid a potential name conflict.* And `max([1 2])` still gives 2: `max` is a built-in function, and a file doesn't hide those. With a `mean.m`, MATLAB's function would be hidden: `mean` is a MATLAB file, and yours would be found first, as in section 4. That is why a script shouldn't have the same name as a function: if it doesn't hide MATLAB's function, MATLAB won't run your script by its name; and if it does, everything that uses that function breaks.

5. With `"-end"`, the folder goes at the end of the path, and MATLAB's `mean` is found first: it gives 4. With `cd(folder)`, the current folder is looked at before the path, and the folder's `mean.m` wins: it gives 9. When you go back to the folder you were in, MATLAB's comes back.

6. A folder `+conv`, inside a folder that is on the path, with the file `kmToMiles.m`:

   ```matlab
   function m = kmToMiles(km)
       m = km / 1.609344;
   end
   ```

   `conv.kmToMiles(42.195)` gives 26.2188 miles. If you create the folder `+conv` from a program that is already running, and its parent folder was already on the path, MATLAB may not see it until you ask it to read the path again, with `rehash`. To call it without the prefix, use `import conv.kmToMiles` (or `import conv.*`) and then `kmToMiles(42.195)`.

::::{div}
:class: afondo
7. `main` is in `utilities`, which is on the path, and it looks for `helper` in its own `private` folder. The Command Window has no `private` folder: as far as it knows, `helper` doesn't exist. To call it from outside, you would have to move `helper.m` out of `private` and into `utilities`. But then anybody could use it, and changing it later would break other people's code. What is in `private` can be changed without asking anybody.

8. One solution, with the table names from the `matlab.toml` documentation:

   ```toml
   name = "Analysis"

   [folders]
   path = ["src", "utilities"]

   [dependencies]
   Greetings = ">=1.2"
   ```
::::
