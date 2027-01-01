---
title: Differential equations
subtitle: When the law says how something changes, not what its value is
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A freshly made coffee is at 90 °C in a room at 20 °C. Physics doesn't tell you what temperature it will be in ten minutes. It tells you something else: that it cools **faster the hotter it is**. This is Newton's law of cooling, and it is a law about the rate of change:

$$
\frac{dT}{dt} = -k\,(T - 20)
$$

Almost all the laws of physics have this form. Newton's second law says how the velocity changes; the laws of circuits say how the current changes; the laws of populations say how the number of individuals changes. These are **differential equations**: the unknown isn't a number, it is a whole function, the temperature at every instant.

## The question

How do you go from knowing how something changes to knowing its value at each moment? And how does MATLAB do it?

## The idea

If you know the value of something now and the rate at which it changes, you can estimate its value a little later: the value now, plus the rate times the time that passes. And from there, you can go a little further. Step by step, you build the whole function. That is what **numerically integrating** a differential equation means.

MATLAB does it with `ode45` (*ordinary differential equation*, with methods of orders 4 and 5). You have to give it three things:

- the **law**, a function `f(t, y)` that says what dy/dt is at each instant and state;
- the **interval** of time;
- the **initial value**, y(0).

:::{important} Step by step, with steps of just the right size
`ode45` doesn't give a formula: it gives a table, the instants `t` and the value of `y` at each one. It chooses the steps itself: long ones where the solution changes slowly and short ones where it changes fast, so that the error stays below a tolerance. A function `f` and an initial value are enough to know the entire future.
:::

## Building it

### 1 · Step by step, by hand: Euler's method

:::{tip} Predict
On each step, the coffee loses 10% of whatever it has above 20 °C. What temperature will it reach in 10 minutes? Higher or lower than the exact temperature?
:::

```matlab
k = 0.1;
dt = 1;
T = 90;
for n = 1:10
    T = T + dt * (-k * (T - 20));
end
exact = 20 + 70 * exp(-k * 10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-differential-equations-1.json","config":{"columnas":["n","T"],"etiqueta":"Euler · for","fila_en":4,"idea":"On each pass one minute goes by: the new temperature is the current one plus the rate of change times the time. The rate is calculated with the temperature at the start of the minute.","titulo":"One minute at a time"}}
```

Each pass of the loop moves forward one minute with **Euler's** rule: the current value, plus the current rate times the step, `dt`. The coffee goes from 90 °C to 83, to 76.7, to 71.03…, and after ten passes it is at 44.41 °C.

The exact solution of this equation is known, 20 + 70 e^(−kt), and at 10 minutes it gives 45.75 °C. Euler comes in too low, and it always errs on the same side: for each minute it uses the rate at the start, the fastest one, when the coffee is already cooling more slowly. With shorter steps the error goes down (exercise 1), but you need many more steps.

### 2 · ode45

```matlab
f = @(t, T) -0.1 * (T - 20);
[t, T] = ode45(f, [0 30], 90);
plot(t, T, "o-")
points = numel(t)
final = T(end)
exact = 20 + 70 * exp(-3)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-differential-equations-2.json","config":{"etiqueta":"ode45","idea":"The law goes in a function of t and T. ode45 integrates it from T = 90 between t = 0 and t = 30, and returns the instants it has chosen and the temperature at each one.","titulo":"The cooling curve"}}
```

You write the law as an anonymous function of **two** arguments, `t` and `T`, even though it doesn't use `t` here: `ode45` always calls `f(t, y)`. The two outputs are two columns: the instants `t` and the temperature `T` at each one.

The figure marks each point with a circle: 45 instants for half an hour. They aren't 45 steps: `ode45` takes 11 steps and, inside each one, calculates three more points so that the curve looks smooth. At 30 minutes it gives 23.4851 °C, and the exact value is also 23.4851: they differ by about one hundred-thousandth, 1.08·10⁻⁵.

### 3 · Two equations at once: the oscillator

A spring without friction satisfies y″ = −y: the acceleration always pushes toward the center. It is a **second-order** equation, and `ode45` only integrates first derivatives. The trick is to put the velocity into the state: with y₁ = y (position) and y₂ = y′ (velocity),

$$
y_1' = y_2, \qquad y_2' = -y_1 .
$$

```matlab
f = @(t, y) [y(2); -y(1)];
[t, Y] = ode45(f, [0 4*pi], [1; 0]);
plot(t, Y(:, 1), t, Y(:, 2), "--")
legend("position", "velocity")
last = Y(end, :)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-differential-equations-3.json","config":{"etiqueta":"system · state vector","idea":"The state is a column vector, [position; velocity], and f returns its derivative, another column vector. Y has one column per variable and one row per instant.","titulo":"A spring"}}
```

Now the state is a **column vector**, `[1; 0]`: the spring starts at position 1, at rest. `f` returns another column, its derivative. And the output `Y` is a matrix: one **row per instant** and one **column per variable**. `Y(:, 1)` is the position and `Y(:, 2)` is the velocity.

The position is a cosine and the velocity is a sine with the opposite sign, as in the exact solution. After two full cycles, at t = 4π, the spring should be back at `[1 0]`, and `ode45` leaves it at `[0.9996 -0.0013]`: close, but not exact.

### 4 · The pendulum

A pendulum of length L satisfies θ″ = −(g/L) sin θ. With small angles, sin θ ≈ θ and you get the spring from before, with a period of 2π√(L/g), about 2 seconds for one meter. But with large angles, you can't get rid of the sine, and the equation no longer has a solution in terms of elementary functions. That is where you can't do without `ode45`.

```matlab
g = 9.81;
L = 1;
f = @(t, y) [y(2); -(g / L) * sin(y(1))];
[t1, Y1] = ode45(f, [0 10], [0.2; 0]);
[t2, Y2] = ode45(f, [0 10], [2.5; 0]);
plot(t1, Y1(:, 1), t2, Y2(:, 1))
legend("0.2 rad", "2.5 rad")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-differential-equations-4.json","config":{"etiqueta":"nonlinear · two initial values","idea":"The same law with two initial values: released from 0.2 rad, the pendulum swings like a spring; from 2.5 rad, almost upside down, each swing takes much longer.","titulo":"Small and large"}}
```

`f` uses `g` and `L`, which already existed when `f` was created: the anonymous function stores them, as in exercise 6 of the previous chapter.

With the same law and the same length, the pendulum released from 0.2 rad (11°) swings with a period of about 2.01 s, almost the same as for small angles. Released from 2.5 rad (143°, almost upside down), each full swing lasts about 3.30 s, over 60% longer: in the figure, in 10 seconds it makes three swings where the small one makes five. The period of a pendulum **depends on the amplitude**: it is constant only for small angles.

### 5 · Rabbits and foxes

```matlab
f = @(t, y) [0.5*y(1) - 0.02*y(1)*y(2); -0.8*y(2) + 0.01*y(1)*y(2)];
[t, Y] = ode45(f, [0 40], [40; 20]);
tiledlayout(2, 1)
nexttile
plot(t, Y)
legend("rabbits", "foxes")
nexttile
plot(Y(:, 1), Y(:, 2))
xlabel("rabbits")
ylabel("foxes")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-differential-equations-5.json","config":{"etiqueta":"Lotka–Volterra · phase plane","idea":"Rabbits grow on their own and foxes eat them; foxes die off on their own and grow by eating rabbits. At the top, the two populations over time; at the bottom, one against the other: a closed cycle.","titulo":"Predator and prey"}}
```

This is the **Lotka–Volterra** model. The rabbits, y₁, grow at a rate of 50% if they are alone, but each encounter with a fox takes some away. The foxes, y₂, die if they don't eat, and their numbers grow with each rabbit they catch.

At the top, the two populations go up and down out of step: when there are many rabbits, the foxes thrive; when there are many foxes, the rabbits collapse, and then so do the foxes. `plot(t, Y)` draws one line per **column** of `Y`.

At the bottom, foxes are plotted against rabbits, with no time axis: this is the **phase plane**. The curve closes on itself, because the system comes back again and again to the same state. It goes around the equilibrium point, 80 rabbits and 25 foxes, where both rates of change are 0.

::::{div}
:class: afondo
### 6 · Tolerance and energy

A pendulum without friction conserves its energy, E = ½θ′² − (g/L) cos θ. The exact solution keeps it constant forever. What about the solution from `ode45`?

```matlab
f = @(t, y) [y(2); -9.81 * sin(y(1))];
E = @(Y) 0.5 * Y(:, 2).^2 - 9.81 * cos(Y(:, 1));
[t1, Y1] = ode45(f, [0 60], [2.5; 0]);
[t2, Y2] = ode45(f, [0 60], [2.5; 0], odeset("RelTol", 1e-10, "AbsTol", 1e-10));
plot(t1, E(Y1) - E(Y1(1, :)), t2, E(Y2) - E(Y2(1, :)))
legend("default", "RelTol 1e-10")
drift = [E(Y1(end, :)) - E(Y1(1, :)), E(Y2(end, :)) - E(Y2(1, :))]
points = [numel(t1), numel(t2)]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-differential-equations-6.json","config":{"etiqueta":"in depth · odeset · energy","idea":"With the default tolerance, the pendulum's energy is lost little by little: an error that accumulates. With a much finer tolerance, it is conserved, at the cost of many more steps.","titulo":"A pendulum that dies down by itself"}}
```

With the default tolerance, one part in a thousand (a `RelTol` of 10⁻³), the energy **is lost**: it goes down during the first twenty seconds and then keeps oscillating below the initial value. After one minute, 0.2349 of the initial 7.8592 is gone, about 3%. The numerical pendulum has died down a little, even though the ideal one has no friction: each step makes a small error, and the errors don't cancel out.

`odeset` changes the options: with `RelTol` and `AbsTol` of 10⁻¹⁰, the drift goes down to 1.7·10⁻⁸, at the cost of going from 913 instants to 21,753. This is the usual trade-off when you integrate: accuracy versus computing time.

For problems that must conserve energy for a very long time, like the orbits of the planets, there are **symplectic** methods, which conserve it by construction. `ode45` isn't one of them. And since R2023b, MATLAB also has the `ode` object, which stores the whole problem (the law, the initial value, the options) and chooses the method on its own.
::::

:::{admonition} The same idea in three languages
:class: seealso
Integrating a differential equation:

| | MATLAB | Python (SciPy) | Julia (DifferentialEquations.jl) |
|---|---|---|---|
| The law | `f = @(t, y) -0.1*(y - 20)` | `def f(t, y): return -0.1*(y - 20)` | `f(u, p, t) = -0.1*(u - 20)` |
| Integrate | `[t, y] = ode45(f, [0 30], 90)` | `s = solve_ivp(f, (0, 30), [90])` | `s = solve(ODEProblem(f, 90.0, (0.0, 30.0)))` |
| The default method | Dormand–Prince 4(5) | Dormand–Prince 4(5), `"RK45"` | it chooses one itself |
| Tolerance | `odeset("RelTol", 1e-10)` | `rtol=1e-10` | `reltol = 1e-10` |

Watch out for the order of the arguments of the law: MATLAB and SciPy call it as `f(t, y)`, while DifferentialEquations.jl calls it as `f(u, p, t)`, with the state first and the time last.
:::

## Connections

- Euler's rule is a `for` with a running total, like the ones in the chapter *Deciding and repeating*.
- The law is an anonymous function, like the ones in the chapter *Equations and optimization*, and the ones that use `g` or `L` store them when they are created, as *Anonymous functions and scopes* explains.
- The outputs of `ode45` are columns and matrices: one row per instant, as in *Matrices*.
- The pendulum in section 4 is the starting point of the final project, *A pendulum under control*.

## What is still missing

The solution for the pendulum, or for the rabbits, is a list of numbers over time: a **signal**. Looking at it, you can see that it oscillates. But at exactly what frequency? And what if the signal mixed several oscillations at once, like a musical note, or had noise on top? There is a tool that breaks any signal down into its frequencies: the Fourier transform. That is the next chapter, *Data, signals and Fourier*.

## Exercises

1. **Shorter steps.** Repeat the coffee from section 1 with `dt = 0.5` (20 steps). What temperature does it reach at 10 minutes? Is it closer to the exact one?

2. **Trace by hand.** With `f = @(t, y) 2*t` and y(0) = 0, what is the exact solution? What should `ode45` give at t = 3?

3. **A population that fills up.** The logistic equation y′ = 0.3 y (1 − y/100), with y(0) = 5, describes a population with a ceiling of 100. Integrate it between 0 and 30. When does it reach 50?

4. **What's wrong?** `ode45(@(t, y) [y(2), -y(1)], [0 1], [1; 0])` gives an error. Why? What does MATLAB say?

5. **Falling through the air.** A parachutist's speed satisfies v′ = 9.81 − 0.1 v², with v(0) = 0. What value does it approach?

6. **Instants made to order.** What is `t` in `[t, y] = ode45(@(t, y) -y, 0:1:5, 1)`?

::::{div}
:class: afondo
7. **Another method.** Integrate the 2.5 rad pendulum between 0 and 10 with `ode23` and with `ode45`. How many steps does each one take? Hint: with a single output, `sol = ode45(…)`, the structure `sol.stats` tells you.

8. **The exact period.** The period of a pendulum of amplitude θ₀ is 4√(L/g) K(sin²(θ₀/2)), where K is the complete elliptic integral of the first kind, `ellipke` in MATLAB. Calculate it for 0.2 and 2.5 rad.
::::

## Answers

1. With `dt = 0.5` and 20 passes, it gets to 45.09 °C. The exact value is 45.75: the error has been cut in half, from 1.34 to 0.66, just like the step. Euler is a method of **order 1**: the error is proportional to the step.

2. The exact solution is y = t², and at t = 3 it is 9. `ode45` gives 9, exactly: with a solution that is a polynomial of degree 2, its formulas make no error.

3. ```matlab
   f = @(t, y) 0.3 * y .* (1 - y / 100);
   [t, y] = ode45(f, [0 30], 5);
   plot(t, y)
   t50 = fzero(@(s) interp1(t, y, s) - 50, [0 30])
   ```
   It reaches 50 at t ≈ 9.8146. The exact answer is ln(19)/0.3 = 9.8148. `interp1` joins the points of the table with segments, and `fzero` searches for where the curve is 50.

4. `f` returns a **row**, `[y(2), -y(1)]`, with a comma, and `ode45` needs a column, with a semicolon. MATLAB stops with `MATLAB:odearguments:FoMustReturnCol`: *@(T,Y)[Y(2),-Y(1)] must return a column vector.* Curiously, the message writes the function with its letters in uppercase.

5. The parachutist approaches the **terminal velocity**, the one that makes v′ = 0: 9.81 = 0.1 v², v = √98.1 = 9.9045 m/s. At 10 seconds, `ode45` gives 9.9045: it's already there.

6. Exactly `[0; 1; 2; 3; 4; 5]`: with a vector of more than two instants, `ode45` still chooses its own steps internally, but returns the solution at the instants you ask for.

::::{div}
:class: afondo
7. `ode23` takes 134 steps and `ode45` takes 43, a third as many. `ode23` is of lower order, and it needs shorter steps for the same tolerance. Be careful: if you counted the rows of `t` it would look the other way around, 135 versus 173, because `ode45` adds three points inside each step and `ode23` doesn't.

8. `4*sqrt(1/9.81)*ellipke(sin(0.2/2)^2)` gives 2.0111 s, and with 2.5 rad, 3.2959 s: over 60% longer. For small angles, K is almost π/2 and you are left with the usual 2π√(L/g) = 2.0061.
::::
