---
title: "Project 2 · A pendulum under control"
subtitle: Measuring, deciding and pushing a hundred times a second so that a pendulum doesn't fall over
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Stand a broomstick upright on the palm of your hand. If you do nothing, it falls. If you watch which way it leans and move your hand that way, you keep it up. Without thinking about it, you are doing the same as a robot that stays on its feet, a drone that doesn't drift with the wind or a car's cruise control: **measuring** where it is, **deciding** how much to correct and **pushing**, over and over again.

Our pendulum is a light rod 1 meter long with 1 kilogram at the tip, which turns around a pivot. At the pivot there is a motor that can push with a torque of, at most, 5 N·m. We want it to stay standing, pointing up, which is exactly where it doesn't stay on its own.

This project brings back the differential equations from chapter 15, functions and structures, loops, tests, projects and Live Scripts. And one new idea: a program that doesn't calculate a result and finish, but that **acts**, once every hundredth of a second, on something that moves.

## The question

Can you keep an inverted pendulum standing with a simple rule, one that only looks at the angle and the velocity? Which part of the rule does what? And how far does it go: how much wind can it take, how far can the pendulum tilt before it can't be saved, how often does the rule have to decide?

## The plan

```text
pendulum/
├── matlab.toml          the project: src and tests on the path
├── src/
│   ├── parameters.m     the numbers of the pendulum and the motor
│   ├── dynamics.m       how the state changes with a torque at the pivot
│   ├── pid.m            the controller: how hard to push
│   └── simulate.m       measure, decide and push, over and over again
├── tests/
│   └── PendulumTest.m   the tests
└── report.m             a Live Script that explains it
```

The project has five steps: letting the pendulum fall **without control** (chapter 15), closing **one cycle** of measuring, deciding and pushing (chapter 4), trying a **proportional** rule, completing it with the **derivative and integral** parts, and seeing the **limits** of the motor and checking everything (chapters 22 to 24).

:::{important} A loop that doesn't end in a result
Up to now, a program calculated something and ended. A controller is a loop that, every few milliseconds, looks at the state of something real, decides and acts, and what it does changes what it will see next time. Each part of the rule has a job: the proportional part corrects the angle, the derivative part brakes, and the integral part removes the error that is left.
:::

You can download the whole folder: [pendulum.zip](https://matlab.antonychanes.com/en/datos/proyectos/pendulum.zip). To repeat the project, open `matlab.toml` in MATLAB and run `report`.

## Building it

As in the previous project, the programs in this part run inside the project folder, with the project open.

### 1 · With nobody holding it

The state of the pendulum is two numbers: the angle θ, measured from the vertical pointing up (0 is standing), and its velocity, ω. Gravity pulls it over with a force that grows with sin θ; the friction at the pivot slows it down a little, and the motor pushes with a torque *u*. In `src/dynamics.m`:

```matlab
function dx = dynamics(x, u, p)
theta = x(1);
omega = x(2);
acc = (p.g / p.L) * sin(theta) - p.b / (p.m * p.L^2) * omega + u / (p.m * p.L^2);
dx = [omega; acc];
end
```

`acc` is the angular acceleration, and `dx` is how the state changes: the angle changes with the velocity, and the velocity changes with the acceleration. It is the same scheme as the spring in chapter 15.

:::{tip} Predict
The pendulum starts almost upright, tilted 0.1 rad (less than 6°), and still. How long does it take to go past the horizontal, at π/2?
:::

```matlab
p = parameters();
f = @(t, x) dynamics(x, 0, p);
[t, x] = ode45(f, [0 3], [0.1; 0]);
k = find(abs(x(:, 1)) > pi/2, 1);
tFall = t(k)
plot(t, x(:, 1))
yline(pi/2, "--")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-pendulum-project-1.json","carpeta":"datos/proyectos/pendulum","config":{"etiqueta":"ode45 without control","idea":"With u = 0, nothing holds it. At the top, the more it leans, the harder gravity pulls: the angle grows faster and faster, and in a little over a second the pendulum has fallen over.","titulo":"A pendulum that falls"}}
```

`find` finds the first moment when the angle goes past π/2: 1.1363 s, step 35 of the 61 that `ode45` gives. It is the first *calculated* moment beyond the line, so the actual crossing is a little earlier. To find it, you ask `ode45` for the whole solution, which can be evaluated at any moment with `deval`, and `fzero` looks for the moment when the angle is π/2:

```matlab
sol = ode45(f, [0 3], [0.1; 0]);
tFall = fzero(@(s) abs(deval(sol, s, 1)) - pi/2, [0.5 3])
```

It gives 1.1314 s. In a little over a second, a pendulum that was almost upright has fallen over.

And it doesn't stop there. At 2.2 s the angle reaches 5.6 rad: the pendulum has fallen, has gone through the bottom, which is π, and is going up the other side. Nothing stops it, because the friction at the pivot is small.

### 2 · Measure, decide, push

A real controller doesn't see the pendulum all the time: it measures it every so often, for example every hundredth of a second. With that measurement it decides on a torque, and the motor holds it until the next one. Between one measurement and the next, the pendulum moves on its own, with that fixed torque.

The simplest rule is the **proportional** one: push against the tilt, harder the more it is tilted, *u* = −$K_p$ θ.

:::{tip} Predict
With $K_p$ = 40, how hard does the motor push in the first cycle? And how does the angle change in the first five?
:::

```matlab
p = parameters();
x = [0.1; 0];
dt = 0.01;
Kp = 40;
for k = 1:5
    u = -Kp * x(1);
    [~, xs] = ode45(@(t, y) dynamics(y, u, p), [0 dt], x);
    x = xs(end, :)';
end
x
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-pendulum-project-2.json","carpeta":"datos/proyectos/pendulum","config":{"columnas":["k","u","x"],"etiqueta":"the control loop","fila_en":5,"idea":"Each pass is a cycle: the measured angle decides the torque, and ode45 moves the pendulum for a hundredth of a second with that torque. The new state is the measurement for the next cycle.","titulo":"Five control cycles"}}
```

In the first cycle, the motor pushes with −40 · 0.1 = −4 N·m. Gravity, at 0.1 rad, pulls with *m g L* sin 0.1 ≈ 0.98 N·m: the motor wins, and the pendulum starts to come back.

| Cycle | Torque *u* (N·m) | Angle at the end (rad) |
|---|---|---|
| 1 | −4.0000 | 0.099849 |
| 2 | −3.9940 | 0.099396 |
| 3 | −3.9759 | 0.098643 |
| 4 | −3.9457 | 0.097591 |
| 5 | −3.9037 | 0.096244 |

In each cycle, the angle goes down a little more than in the one before, because the pendulum is picking up speed toward the vertical. And the torque goes down with it: the less tilted the motor sees it, the less it pushes.

### 3 · Proportional only

`simulate`, in `src/`, repeats the cycle for as long as you ask it to, and stores the angle at each moment. Inside `simulate`, the controller is the function `pid`, with three numbers in a structure, `K.p`, `K.i` and `K.d`; here, only the first one isn't zero.

:::{tip} Predict
With the proportional rule alone, does the pendulum stay upright and still?
:::

```matlab
p = parameters();
K = struct("p", 40, "i", 0, "d", 0);
[t, x] = simulate([0.1 0], K, p, 5, 0.01);
finalMax = max(abs(x(t > 4, 1)))
plot(t, x(:, 1))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-pendulum-project-3.json","carpeta":"datos/proyectos/pendulum","config":{"etiqueta":"proportional control","idea":"The proportional rule brings it back up, but when it gets there it keeps going: nothing brakes it. It swings from side to side, and since the motor decides with a measurement that is already a hundredth of a second old, the swing grows little by little.","titulo":"Proportional only"}}
```

It doesn't stay still. It comes back to the vertical in a little over a quarter of a second, but it gets there moving and goes over to the other side. There the rule sends it back, it goes too far again, and so on without stopping: an oscillation with a period of about 1.14 s.

And it grows. Between second 1 and second 2, the angle reaches 0.1089 rad; between seconds 4 and 5, it reaches 0.1256; at 20 s, it is already up to 0.2350. The delay is to blame: the motor decides with the angle from a moment ago, and holds that torque for a whole hundredth of a second. When the pendulum is already on its way back, the motor still pushes as if it were more tilted, and gives it a little more momentum than it needs. If it decides every thousandth of a second instead of every hundredth, the oscillation no longer grows: between seconds 4 and 5 it stays at 0.0852, because the friction at the pivot gradually slows it down.

### 4 · Braking and not giving up

So that it doesn't oscillate, you have to **brake**: push against the velocity too, −$K_d$ ω. That is the **derivative** part, because ω is the derivative of the angle. With the two of them, the controller is a **PD**.

And there is another problem left: the wind. A constant torque from outside, of 2 N·m, pushes the pendulum to one side. The PD holds it, but tilted: to push against the wind it needs an angle that isn't zero. The third part, the **integral** one, adds up the angle over all the cycles, −$K_i$ ∫θ, and as long as there is a little tilt left, it keeps pushing harder and harder. With all three parts, the controller is a **PID**.

:::{tip} Predict
With wind, at what angle does the pendulum end up with the PD? What about with the PID?
:::

```matlab
p = parameters();
wind = 2;
Kpd = struct("p", 40, "i", 0, "d", 10);
[t, x1] = simulate([0 0], Kpd, p, 15, 0.01, wind);
Kpid = struct("p", 40, "i", 20, "d", 10);
[~, x2] = simulate([0 0], Kpid, p, 15, 0.01, wind);
finalPD = x1(end, 1)
finalPID = x2(end, 1)
plot(t, x1(:, 1), t, x2(:, 1))
legend("PD", "PID")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-pendulum-project-4.json","carpeta":"datos/proyectos/pendulum","config":{"etiqueta":"PD and PID with wind","idea":"The PD stays tilted: to push against the wind it needs an angle. The PID keeps adding up that angle in its integral and pushes harder and harder, until it brings it back to zero.","titulo":"A wind that doesn't stop"}}
```

With the PD, the pendulum ends up at 0.0662 rad, almost 4°. It is exactly the angle at which the motor pushes as hard as it has to: $K_p$ θ = 2 + *g* θ, so θ = 2 / (40 − 9.81) = 0.0662.

With the PID, the final angle is 1.6 · 10⁻⁷ rad: zero, for all practical purposes. In the figure you can see how the integral works. At first, the wind pushes the pendulum to about 0.055 rad, almost as far as with the PD. But the integral keeps adding up that angle, and the motor pushes harder and harder, until it brings it back to the vertical in about 5 seconds.

Without wind, the PD is enough. Starting at 0.1 rad, after 0.98 s the pendulum is within a thousandth of a radian of the vertical, and it doesn't oscillate: the derivative part brakes it just in time.

### 5 · How far it goes, and checking it

The motor can't push without limit: `pid` clips its torque to ±5 N·m. And gravity, with the pendulum tilted at θ, pulls with a torque of *m g L* sin θ. With 5 N·m, the motor can beat gravity only while *m g L* sin θ < 5, that is, while θ < `asin(5 / 9.81)` = 0.5348 rad, about 31°. Beyond that, even if it pushes with everything it has, gravity pulls harder.

With the PID, starting from rest at different angles:

| Initial angle | Angle at 5 s | Maximum torque |
|---|---|---|
| 0.4 rad | −0.0053 | 5.00 |
| 0.5 rad | −0.0174 | 5.00 |
| 0.6 rad | 3.3473 | 5.00 |
| 0.8 rad | 1.9694 | 5.00 |

In all four cases, the motor reaches its limit. From 0.4 and 0.5 rad, it lifts the pendulum back up; from 0.6 and 0.8, above 0.5348, it can't: the pendulum falls.

What this chapter claims is in `tests/PendulumTest.m`, as in the previous project: without control it falls; with the PD, starting tilted at 0.1 rad, after 5 seconds it is within a thousandth of a radian of the vertical; the motor never goes past its limit; and the PID removes the error caused by the wind.

```matlab
r = runtests("tests");
```

All four pass. And `report.m` explains it in a Live Script: the pendulum without control, which falls, and the pendulum with the PID and the wind, which ends up 9.4 · 10⁻⁸ rad from the vertical, with a maximum torque of 4.02 N·m. As in the previous project, `export("report.m", Format="html", Run=true)` turns it into a page to share.

::::{div}
:class: afondo
### 6 · Why it works: the poles

Near the vertical, sin θ ≈ θ, and the pendulum is described by a matrix, like the systems in chapter 11. With the state `[theta; omega]`, without a motor, the derivative of the state is `A * x`, and the torque comes in through `B`. A PD controller is `u = -K * x`, with `K = [Kp Kd]`.

```matlab
g = 9.81;
b = 0.1;
A = [0 1; g -b];
B = [0; 1];
K = [40 10];
polesWithout = eig(A)
polesWith = eig(A - B*K)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-pendulum-project-5.json","config":{"etiqueta":"eig · poles","idea":"The eigenvalues of the matrix say whether the pendulum moves away from the vertical (at least one with a positive real part) or comes back to it (all with a negative real part). The controller changes the matrix, and with it the eigenvalues.","titulo":"The poles, without and with control"}}
```

Without a motor, the poles are 3.0825 and −3.1825. One is positive: the pendulum moves away from the vertical like $e^{3.08\,t}$, about 22 times farther every second. That is why it falls so fast.

With the PD, they are −5.05 ± 2.17*i*. The real part, negative, says that it comes back: the angle shrinks like $e^{-5.05\,t}$. Going down from 0.1 to 0.001 is dividing by 100, and that takes ln 100 / 5.05 ≈ 0.91 s, very close to the 0.98 s of the simulation. The imaginary part, small next to the real one, is an oscillation there is hardly time to see.

Choosing $K_p$ and $K_d$ really means choosing where the poles fall.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Solve the equation | `ode45` | `scipy.integrate.solve_ivp` | `solve` with `Tsit5()` (OrdinaryDiffEq.jl) |
| Stop when crossing a line | `deval` and `fzero` | `events=` | `ContinuousCallback` |
| When it falls | 1.1314 s | 1.1313 s | 1.1313 s |
| PD and PID with wind | 0.0662 and 1.6 · 10⁻⁷ rad | the same | the same |
| Poles | `eig` | `numpy.linalg.eig` | `eigvals` (LinearAlgebra) |

Checked for this book with Python 3.13 (SciPy 1.18, NumPy 2.5) and Julia 1.13 (OrdinaryDiffEqTsit5 2.1), with the same pendulum and the same control loop. The moment of the fall changes in the fourth decimal place depending on the precision the equation is solved with. The final angles agree in all the digits MATLAB shows.
:::

## Connections

- **Differential equations** (chapter 15): `dynamics` and `ode45`, like the spring.
- **Loops** (chapter 4): the control cycle is a `for` that measures, decides and pushes.
- **Structures and functions** (chapters 5 and 8): `parameters` returns a structure, and `K` holds the three numbers of the PID.
- **Linear algebra** (chapter 11): `eig` and the poles in the “In depth” section.
- **Tests, projects and Live Scripts** (chapters 22 to 24): the project can be opened, checked and explained.

There are also things we leave out. A real sensor measures with noise, and the derivative part amplifies it. A real motor takes time to reach the torque it is asked for. And the pendulum in control textbooks usually rides on a cart that moves, not on a pivot with a motor. These are good next steps for the project.

## What's next

With these two projects the book comes to an end. We have gone from `1 + 1` to a clean recording and to a pendulum that holds itself up, by way of everything in between: vectors, matrices, classes, equations, memory, precision, tests and projects. And at each step, with the viewer, we have watched what MATLAB does internally.

From here on, it's up to you. You can improve the two projects with the exercises and with what we left out, or start one of your own: some data you care about, a system you want to control, a tool that saves you work. To write and run your own programs, the [lab](lab.md) is still open.

## Exercises

1. **Without friction.** What changes in the fall in section 1 if `p.b` is 0? A lot or a little? Why?

2. **A Kp that is too small.** With `K = struct("p", 8, "i", 0, "d", 10)`, does the pendulum stay up? Compare 8 with *g*/*L*.

3. **Deciding less often.** With the PD in section 4 (without wind), try `dt` = 0.1, 0.2, 0.3 and 0.4 s. From which value on does the pendulum no longer stay up?

4. **The angle with wind.** Without running anything: with the PD, the motor's torque has to match the wind's plus gravity's. What angle does $K_p$ θ = 2 + *g* θ give? Compare it with `finalPD`.

5. **A stronger motor.** With `p.umax = 10`, does the PID lift the pendulum from 0.6 rad?

6. **One more test.** Write a test in `PendulumTest` that checks that, with the PD and without wind, the pendulum gets closer to the vertical: that the final angle is smaller than the initial one, starting at 0.3 rad.

::::{div}
:class: afondo
7. **The poles of the PID.** With the integral part, the state has a third number, and the equation for the poles is *s*³ + 10.1 *s*² + 30.19 *s* + 20 = 0. Calculate its roots with `roots`. Which one is the slowest, and what does it have to do with how long the PID takes to remove the error caused by the wind?

8. **Choosing the poles.** With the PD, the equation is *s*² + ($K_d$ + *b*) *s* + ($K_p$ − *g*) = 0. Which $K_p$ and $K_d$ put both poles at −6? Check it with `eig`.
::::

## Answers

1. It falls in 1.1180 s instead of 1.1314: only 0.013 s earlier. The friction is small (*b* = 0.1), and besides, it is proportional to the velocity, which at first, with the pendulum almost still, is almost zero.

2. No. With a small θ, gravity pulls with about 9.81 θ and the motor pushes with 8 θ: it loses. At 3 s the angle is already at 0.1660 rad, and growing. The poles, `eig(A - B*[8 10])`, are 0.1761 and −10.2761: one is positive. For the proportional rule to hold the pendulum up, $K_p$ has to be greater than *g*/*L*.

3. With 0.1 s it stays up (2.8 · 10⁻²² rad between seconds 8 and 10); with 0.2 too, but more slowly (3.5 · 10⁻⁵). With 0.3 s it never settles: it keeps swinging, wider than at the start (0.221 rad at the end), and with 0.4 s it falls (3.39 rad). The longer it takes to measure again, the longer the motor pushes with old information.

4. θ = 2 / (40 − 9.81) = 0.0662 rad, the same as `finalPD`: 3.79°.

5. Yes: at 5 s it is at −0.0050 rad. With 10 N·m, the motor beats gravity at any angle, because *m g L* = 9.81 < 10.

6. For example, inside `methods (Test)`:

   ```{code-block} matlab
   function thePDGetsCloser(testCase)
       K = struct("p", 40, "i", 0, "d", 10);
       [~, x] = simulate([0.3 0], K, testCase.p, 5, 0.01);
       testCase.verifyLessThan(abs(x(end, 1)), 0.3)
   end
   ```

7. −4.5902 ± 0.8231*i* and −0.9197. The slowest is −0.92: the error that is left shrinks like $e^{-0.92\,t}$, to a little less than half every second ($e^{-0.92} \approx 0.40$). That is why, in the figure in section 4, the PID takes about 5 seconds to bring the pendulum back to the vertical.

8. Two poles at −6 are (*s* + 6)² = *s*² + 12 *s* + 36. So $K_d$ + 0.1 = 12 and $K_p$ − 9.81 = 36: $K_d$ = 11.9 and $K_p$ = 45.81. `eig(A - B*[45.81 11.9])` gives −6.0000 ± 0.0000*i*: the double root, with an imaginary part that is nothing but rounding.
