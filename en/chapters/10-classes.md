---
title: Your own classes
subtitle: Data that comes with its own functions
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A bank account isn't just a number, its balance. It has a holder, and there are things you can do with it: deposit money, withdraw money. And it has rules. You can't withdraw more than there is, and the balance never changes on its own, only through those operations. The data and what you can do with it go together.

## The question

How do you create a new class of data in MATLAB, with its own fields, its own functions and its own rules?

## The idea

A **class** is a mold. It says what data each **object** of that class has, its **properties**, and what you can do with it, its **methods**. Each object created with the mold is an **instance**: two accounts are two objects of the same class, each with its own holder and its own balance.

In MATLAB, you write a class in its own file, which has the same name as the class, with `classdef`:

```matlab
classdef Account
    properties
        holder
        balance = 0
    end
    methods
        function c = Account(holder, balance)
            c.holder = holder;
            c.balance = balance;
        end
        function c = deposit(c, x)
            c.balance = c.balance + x;
        end
        function c = withdraw(c, x)
            if x > c.balance
                error('Account:noFunds', 'There is not enough money.');
            end
            c.balance = c.balance - x;
        end
    end
end
```

This file is `Account.m`. The `properties` block says what data each account has, and `balance = 0` gives it a starting value. The `methods` block has the functions of the class. The one with the same name as the class, `Account`, is the **constructor**: it creates the object. The others receive the object as their first argument.

All MATLAB classes work this way: `double`, `string` and `table` are classes too, with their own methods. Now you can write yours.

:::{important} A value object is copied, like everything else
Classes like `Account` are **value** classes: they behave like a number or a structure. A method that changes the object receives a copy, changes it and returns it, and you have to store the result: `a = a.deposit(50)`. If you don't, the change is lost. The viewers draw each object as a card with its properties, like structures, and with the name of its class.
:::

## Building it

### 1 · Creating an object

```matlab
a = Account("Ana", 100)
s = a.balance
kind = class(a)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-classes-1.json","config":{"etiqueta":"constructor · properties · class","idea":"Account(\"Ana\", 100) calls the constructor, which creates an object of class Account. You read its properties with a dot, like the fields of a structure. And its class is Account.","titulo":"Ana's account"}}
```

`Account("Ana", 100)` calls the constructor, which creates an account with that data. The Command Window shows it with its properties, like a structure. You read the properties with a dot: `a.balance` is 100. And the class of `a` isn't `struct` but `Account`: it is a new type of data, which didn't exist until we wrote it.

### 2 · Methods, and the result you have to store

:::{tip} Predict
After `a.deposit(50);`, without storing the result, what is `a.balance`?
:::

```matlab
a = Account("Ana", 100);
a.deposit(50);
a.balance
a = a.deposit(50);
a.balance
a = withdraw(a, 30)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-classes-2.json","config":{"etiqueta":"methods · storing the result","idea":"A method of a value class doesn't change the object: it returns a new one. If the line doesn't store it, it goes to ans and a stays the same. With a = a.deposit(50), the change is kept.","titulo":"Depositing without storing"}}
```

It is still **100**. `a.deposit(50)` returns a new account, with 150, but the line doesn't store it: it goes to `ans`, and `a` doesn't change. It is the same thing that happened with `bump(grades)` in the chapter *Scripts and functions*: the method receives a copy of the object. With `a = a.deposit(50)`, the new account is stored over the old one, and the balance becomes 150.

You can call a method in two ways, which do the same thing: with a dot, `a.deposit(50)`, or like a function, with the object first, `withdraw(a, 30)`. The account ends up with 120.

### 3 · The rules of the class

```matlab
a = Account("Ana", 100);
a = a.withdraw(500)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-classes-3.json","config":{"etiqueta":"error with an identifier","idea":"withdraw checks the rule before touching the balance. If there isn't enough, it stops with an error that has its own identifier, Account:noFunds. The account doesn't change.","titulo":"You can't withdraw what isn't there"}}
```

The `withdraw` method checks the rule before touching the balance: 500 is more than 100, so it throws an error with `error`. The first argument, `'Account:noFunds'`, is the **identifier** of the error, with the name of the class and the name of the problem. It is there so that you can recognize the error and handle it, as you will see in *Errors and testing*. The account hasn't changed: the error comes before the subtraction, and the assignment never happens.

This is the advantage of a class over a structure. With a structure, nothing stops you from writing `s.balance = -1000`. With the class, you make changes through its methods, and the methods set the rules.

### 4 · Properties that are checked and properties that are calculated

Properties can have rules too, like the arguments of functions. And there can be properties that aren't stored but **calculated** each time they are read:

```matlab
classdef Rectangle
    properties
        width (1,1) double {mustBePositive} = 1
        height (1,1) double {mustBePositive} = 1
    end
    properties (Dependent)
        area
    end
    methods
        function r = Rectangle(w, h)
            r.width = w;
            r.height = h;
        end
        function a = get.area(r)
            a = r.width * r.height;
        end
    end
end
```

```matlab
r = Rectangle(3, 2);
a1 = r.area
r.width = 5;
a2 = r.area
r.height = -1;
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-classes-4.json","config":{"etiqueta":"validation · Dependent · get.","idea":"The area isn't stored: get.area calculates it each time it is read, so it is always up to date. The properties with mustBePositive don't accept a -1: the assignment gives an error.","titulo":"An area that is always up to date"}}
```

`area` is a **dependent** property, `Dependent`: it isn't stored in the object; instead, the `get.area` method calculates it each time somebody reads it. That is why, when the width changes to 5, the area goes from 6 to **10** by itself, without anybody updating it.

The properties `width` and `height` have the same rules as the `arguments` block in the chapter *Scripts and functions*: a single number, `double` and positive. `r.height = -1` isn't allowed: MATLAB checks the rule at the moment of assigning, and gives an error.

### 5 · Teaching the class to add

```matlab
classdef Vec2
    properties
        x
        y
    end
    methods
        function v = Vec2(x, y)
            v.x = x;
            v.y = y;
        end
        function w = plus(a, b)
            w = Vec2(a.x + b.x, a.y + b.y);
        end
        function n = norm(v)
            n = sqrt(v.x^2 + v.y^2);
        end
    end
end
```

```matlab
u = Vec2(1, 2);
v = Vec2(3, 4);
w = u + v;
total = [w.x w.y]
len = norm(v)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-classes-5.json","config":{"etiqueta":"plus · operator overloading","idea":"The + sign calls a method named plus. If the class defines it, MATLAB knows how to add its objects. norm(v) calls the norm method of the class, not the usual function.","titulo":"Vectors that can be added"}}
```

When MATLAB sees `u + v`, it calls a function named `plus`. Since `Vec2` has a method with that name, MATLAB uses that one, and adding two vectors gives another vector: `(4, 6)`. This is called **overloading** an operator. Each sign has its method: `minus` for `-`, `times` for `.*`, `mtimes` for `*`, `eq` for `==`.

The same goes for `norm(v)`: since `v` is a `Vec2`, MATLAB calls the `norm` method of the class, which gives **5**. It is the same idea that makes `sum` work with a vector and with a table: the function is chosen according to the class of the argument.

::::{div}
:class: afondo
### 6 · Objects that are shared: handle

There is another kind of class. If a class inherits from **`handle`**, with `< handle`, its objects aren't copied: a variable stores only a reference to the object, like the number of a locker.

```matlab
classdef Counter < handle
    properties
        n = 0
    end
    methods
        function increment(c)
            c.n = c.n + 1;
        end
    end
end
```

```matlab
a = Counter;
b = a;
increment(a);
increment(a);
how_many = b.n
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-classes-6.json","config":{"etiqueta":"in depth · < handle","idea":"b = a doesn't copy the counter: a and b are two names for the same object. increment changes it internally, without returning anything, and the change shows under both names.","titulo":"Two names, a single counter"}}
```

`b = a` doesn't copy the counter: `a` and `b` are two names for the **same** object. The `increment` method returns nothing: it changes the object internally, and there is no result to store. After two increments, `b.n` is **2**, even though they were made with `a`.

It is exactly the opposite of value classes. `handle` classes are for things that exist only once and are shared: a window, an open file, a connection, a device. You will see how they behave, and when to choose one kind or the other, in the chapter *Value versus handle*.
::::

:::{admonition} The same idea in three languages
:class: seealso
Defining a type of your own:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Define | `classdef Account … end`, in `Account.m` | `class Account:` | `struct Account … end` |
| Constructor | method `Account(…)` | `__init__(self, …)` | automatic, or a function `Account(…)` |
| Method | `function c = deposit(c, x)` | `def deposit(self, x):` | function outside the type: `deposit(c::Account, x)` |
| Overload `+` | method `plus` | `__add__` | `Base.:+(a::Vec2, b::Vec2)` |
| Is it copied on assignment? | yes, except `< handle` | no: it is the same object | `struct` can't be changed; `mutable struct` is shared |

In Julia, methods don't go inside the type: they are separate functions that choose what to do according to the types of their arguments. It is the same idea as `norm(v)` in MATLAB, taken all the way.
:::

## Connections

- A value object is like a structure with rules: you read its properties with a dot, and it is copied when you assign it or pass it to a function, as in *Cells and structures*.
- Errors with an identifier, like `Account:noFunds`, are caught with `try` and `catch` in *Errors and testing*, where you will also write tests for a class.
- `handle` classes, and how they differ from value classes, are the subject of the chapter *Value versus handle*.

## What is still missing

After this part, you can store data of almost any shape in MATLAB: text, matrices, cell arrays, structures, tables and classes of your own. But we still haven't done what made MATLAB famous: scientific computing. We'll begin with the operation MATLAB was created for: solving systems of linear equations, with a single backslash. Part III begins with *Linear algebra and the backslash*.

## Exercises

1. **Reading an account.** With `b = Account("Luis", 40)`, what do `b.holder`, `b.balance` and `class(b)` give?

2. **Trace by hand.** What is `c.balance` at the end?

   ```matlab
   c = Account("Eva", 10);
   c.deposit(5);
   c = c.deposit(20);
   c = withdraw(c, 3);
   ```

3. **One more method.** Add a method `transfer(a, b, x)` to `Account` that moves `x` euros from account `a` to account `b`. How many outputs does it need, if accounts are value objects?

4. **A circle.** Write a class `Circle` with a property `radius` and a dependent property `area`. What is the area of a circle of radius 2?

5. **Subtracting vectors.** Add the method `minus` to `Vec2`, so that `u - v` works. What does `Vec2(1, 2) - Vec2(3, 4)` give?

6. **Structure or class?** To store a student's data without any rules, would you use a structure or a class? What about a thermostat that must not go below 5 degrees?

::::{div}
:class: afondo
7. **Two counters.** With the class `Counter`, what is `b.n` after `a = Counter; b = Counter; increment(a);`? Why isn't it the same as in section 6?

8. **A value counter.** If `Counter` didn't inherit from `handle`, what would `increment` have to return, and how would you have to call it?
::::

## Answers

1. `b.holder` is `"Luis"`, `b.balance` is `40` and `class(b)` is `'Account'`.

2. `27`. `c.deposit(5)` doesn't store its result, so that deposit is lost. The balance is 10 + 20 − 3 = 27.

3. Two outputs, the two changed accounts: `function [a, b] = transfer(a, b, x)`, with `a = a.withdraw(x);` and `b = b.deposit(x);` inside, and you call it with `[a, b] = transfer(a, b, 30)`. Since `withdraw` checks the balance, the rule still holds.

4. With `properties`, `radius`, `end`; `properties (Dependent)`, `area`, `end`; and the method `get.area(c)`, which returns `pi * c.radius^2`. For a radius of 2, the area is `12.5664`.

5. `function w = minus(a, b)` with `w = Vec2(a.x - b.x, a.y - b.y);`. `Vec2(1, 2) - Vec2(3, 4)` is the vector `(-2, -2)`.

6. A structure for the student: there are no rules to protect. A class for the thermostat: a method, or property validation, can keep the temperature from going below 5.

::::{div}
:class: afondo
7. `0`. Now there are **two** different counters, each with its own `n`: `increment(a)` changes the one in `a` and leaves the one in `b` at 0. In section 6 there was only one, with two names.

8. It would have to return the changed counter, `function c = increment(c)`, and you would have to call it storing the result: `a = increment(a)`.
::::
