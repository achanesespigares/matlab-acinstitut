---
title: Data, signals and Fourier
subtitle: Hearing the frequencies hidden in a list of numbers
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A microphone doesn't record “an A”: it records the air pressure 44,100 times per second, a list of numbers. A seismograph, an electrocardiogram or the pendulum in the previous chapter give you the same thing, lists of values over time. These are **signals**.

Looking at the graph of a signal, you can see whether it goes up or down. What you can't see is what it is **made of**: which frequencies make it up and how strong each one is. A note on a piano and the same note on a violin look alike on the graph and sound different, because they mix different frequencies. To see them you need another tool.

## The question

How do you break a signal down into its frequencies? And what else can you do with measured data: smooth out the noise, fit a curve, estimate what happens between two measurements?

## The idea

Joseph Fourier discovered, two centuries ago, that any reasonable signal is a **sum of sinusoids**: sines and cosines of different frequencies, each with its own amplitude. The **Fourier transform** goes the other way: it takes the signal and tells you how much of each frequency there is in it. The result is the **spectrum**.

In MATLAB, `fft(x)` calculates it with the *fast Fourier transform*, the algorithm published by Cooley and Tukey in 1965. For n samples it does on the order of n·log n operations instead of n², and that is what made it possible to analyze entire signals in real time.

:::{important} A sampled signal only sees up to half
If you take `fs` samples per second, the sampling rate, you can only tell apart frequencies up to `fs/2`, the **Nyquist frequency**. A higher frequency doesn't disappear: it disguises itself as a lower one. That is why audio is recorded at 44,100 Hz: the human ear can hear up to about 20,000 Hz.
:::

## Building it

### 1 · A sampled signal

```matlab
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
plot(t, x)
xlabel("t (s)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-1.json","config":{"etiqueta":"sampling · sum of sines","idea":"A hundred samples in one second: one every hundredth. The signal is the sum of a 5 Hz sine and a 12 Hz one, half as strong.","titulo":"Two notes at once"}}
```

`fs` is the sampling rate: 100 samples per second, one every hundredth. `t` holds the 100 instants of one second, from 0 to 0.99.

The signal is the sum of two sinusoids: one of 5 Hz (five cycles per second) and amplitude 1, and another of 12 Hz and amplitude 0.5. On the graph you see a wave with five humps and a ripple on top, but you can't tell that the frequencies are exactly 5 and 12 Hz.

### 2 · The spectrum: fft

:::{tip} Predict
The signal is the sum of two sinusoids. How many peaks will its spectrum have? Where, and how tall?
:::

```matlab
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
X = fft(x);
A = 2 * abs(X(1:50)) / 100;
f = 0:49;
stem(f, A)
[~, k] = maxk(A, 2);
top_two = f(k)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-2.json","config":{"etiqueta":"fft · abs · stem","idea":"fft gives one complex number per frequency. Its magnitude, scaled, is the amplitude of each sinusoid. You get two peaks: 1 at 5 Hz and 0.5 at 12 Hz.","titulo":"What the signal is made of"}}
```

`fft(x)` gives 100 **complex** numbers, one per frequency: 0, 1, 2… Hz, because the resolution is fs/n = 100/100 = 1 Hz. Each one stores two things, the amplitude (its magnitude, `abs`) and the phase (its angle).

Only the first half is useful, up to Nyquist, 50 Hz: the other half is its reflection. Multiplied by 2 and divided by n, the magnitude gives the amplitude of each sinusoid. `stem` draws one line per frequency, and you get **two peaks**: **1** at 5 Hz and **0.5** at 12 Hz. All the other values are on the order of 10⁻¹⁶: zero, except for rounding. The two peaks give back the frequencies and the amplitudes in the recipe, read from the signal. `maxk` gives the two largest values, and `top_two` holds their frequencies: `[5 12]`.

### 3 · With noise

```matlab
rng(1)
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
y = x + randn(size(t));
Y = fft(y);
tiledlayout(2, 1)
nexttile
plot(t, y)
nexttile
stem(0:49, 2 * abs(Y(1:50)) / 100)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-3.json","config":{"etiqueta":"noise · spectrum","idea":"With noise as strong as the signal itself, the graph over time is a scribble. In the spectrum, the noise is spread over all the frequencies, and the 5 Hz peak still stands out.","titulo":"The signal under the noise"}}
```

`randn` adds normal noise with a standard deviation of 1: as strong as the signal. At the top, over time, you can barely recognize the 5 Hz wave.

At the bottom, in the spectrum, you can. The noise is **spread** over all the frequencies, a little in each one, while each sinusoid concentrates its energy in just one. The 5 Hz peak stands out clearly, at 0.90. The 12 Hz one has a harder time: it is 0.37 tall, and the noise, by pure chance, raises a slightly taller peak at 25 Hz. With this much noise, a weak component can stay hidden. This is how you find a radio station, or a heartbeat in an electrocardiogram: by looking for the peak that rises above the noise.

### 4 · Smoothing: the moving average

```matlab
rng(2)
t = linspace(0, 10, 200);
y = sin(t) + 0.3 * randn(size(t));
s = movmean(y, 15);
plot(t, y, ".")
hold on
plot(t, s, "LineWidth", 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-4.json","config":{"etiqueta":"movmean","idea":"movmean replaces each point with the average of the 15 around it. The noise goes up and down, and in the average it cancels out; the slow wave survives.","titulo":"Removing the jitter"}}
```

`movmean(y, 15)` replaces each point with the average of a **window** of 15 points centered on it. The noise, which goes up and down at random, cancels out inside the window; the slow wave, which hardly changes over 15 points, survives. Before smoothing, the standard deviation of the points around the sine was 0.30; afterward, it is only 0.095.

There is a price: a wider window smooths more, but it also flattens the peaks of the signal itself. In terms of frequencies, the moving average is a **low-pass filter**: it lets slow things through and holds back fast ones. At the ends, where there is no room for 15 points, `movmean` uses the ones there are.

### 5 · Fitting a curve: polyfit

:::{tip} Predict
The temperatures go up and then down. Which polynomial will fit them better, a line or a parabola?
:::

```matlab
h = [0 1 2 3 4 5];
T = [12.1 15.3 17.0 17.2 15.9 12.8];
p = polyfit(h, T, 2)
hh = linspace(0, 5, 100);
plot(h, T, "o")
hold on
plot(hh, polyval(p, hh))
warmest = -p(2) / (2 * p(1))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-5.json","config":{"etiqueta":"polyfit · polyval","idea":"polyfit searches for the parabola that best fits the six measurements, by least squares. Its vertex is the time of the maximum.","titulo":"The parabola of the temperatures"}}
```

`polyfit(h, T, 2)` searches for the polynomial of degree 2 that passes closest to the six measurements, by **least squares**: the same as the backslash in chapter 11, but with one more column, the one for h². It gives the coefficients from the highest degree to the lowest, like `roots`: `[-0.7768 4.0411 12.0679]`, that is, T ≈ −0.7768 h² + 4.0411 h + 12.0679.

`polyval` evaluates the parabola at 100 points in time so that it looks smooth. Its vertex, −b/(2a), is at h = 2.6011, with 17.32 degrees: the warmest time, in between two measurements, which no measurement gives on its own.

### 6 · Between two measurements: interp1

```matlab
x = 0:4;
y = [0 2 1 3 2];
xx = 0:0.1:4;
linear = interp1(x, y, xx);
curved = interp1(x, y, xx, "spline");
plot(x, y, "o", xx, linear, "--", xx, curved)
legend("data", "linear", "spline")
v = interp1(x, y, 2.5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-6.json","config":{"etiqueta":"interp1 · linear and spline","idea":"Interpolating isn't fitting: the curve passes exactly through each measurement. Linear interpolation joins the points with straight lines; the spline joins them with pieces of cubics that fit together with no corners.","titulo":"Filling in the gaps"}}
```

**Interpolating** isn't fitting: the curve passes **exactly** through each measurement, and estimates what lies between them. Linear interpolation joins the points with segments, like `plot`. The *spline* uses pieces of cubics that fit together with no corners: where two pieces meet, they have the same slope and the same curvature.

`interp1(x, y, 2.5)` gives 2, the midpoint between 1 and 3: linear is the default. You fit (`polyfit`) when the measurements have noise and it's best not to pass through all of them; you interpolate when they are exact and only the values in between are missing.

::::{div}
:class: afondo
### 7 · The frequency of the pendulum

In the previous chapter, the pendulum released from 2.5 rad had a period of 3.2959 s, calculated with an elliptic integral. Can Fourier find it from the signal alone?

```matlab
f = @(t, y) [y(2); -9.81 * sin(y(1))];
o = odeset("RelTol", 1e-10, "AbsTol", 1e-10);
fs = 20;
[t, Y] = ode45(f, (0:1199) / fs, [2.5; 0], o);
n = numel(t);
A = 2 * abs(fft(Y(:, 1))) / n;
fr = (0:n-1) * fs / n;
stem(fr(1:61), A(1:61))
[~, k] = max(A(2:n/2));
frequency = fr(k + 1)
period = 1 / frequency
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-signals-and-fourier-7.json","config":{"etiqueta":"in depth · fft of a solution","idea":"ode45 gives the angle at 1200 evenly spaced instants, 60 seconds. The peak of the spectrum is the frequency of the pendulum; and there is another one, small, at three times that: the large pendulum isn't a pure sinusoid.","titulo":"The period, from the spectrum"}}
```

For the FFT, the samples must be **evenly spaced**. That is why we ask `ode45` for the solution at 1200 fixed instants, from 0 to 59.95 s, every 0.05 s. We also ask for fine tolerances: with the default ones, as the previous chapter showed, the energy leaks away little by little, so the pendulum swings less and less and its frequency goes up. In this spectrum, that would move the peak to 0.3167 Hz.

The highest peak falls at 0.3 Hz, a period of 3.3333 s. It isn't exactly 3.2959: the frequency resolution is fs/n = 20/1200 = 1/60 Hz, and the FFT only sees frequencies that are multiples of that. The true one, 1/3.2959 = 0.3034 Hz, falls between 0.3 and 0.3167, and the peak lands in the closest box. To do better, you have to measure for longer: with a signal of T seconds, the resolution is 1/T.

And the spectrum shows something that the graph over time hides: a second peak, a small one, at 0.9167 Hz, about three times the frequency of the pendulum. It is 0.099 tall, versus 2.46 for the main one. A pendulum with small angles would be a pure sinusoid, with a single peak. The 2.5 rad one isn't: its shape departs from the sinusoid, and that difference shows up as **harmonics**, frequencies that are multiples of the fundamental one.
::::

:::{admonition} The same idea in three languages
:class: seealso
Signals and data:

| | MATLAB | Python (NumPy, pandas) | Julia |
|---|---|---|---|
| Fourier transform | `fft(x)` | `np.fft.fft(x)` | `fft(x)` (FFTW.jl) |
| Polynomial fit | `polyfit(x, y, 2)` | `np.polyfit(x, y, 2)` | `fit(x, y, 2)` (Polynomials.jl) |
| Linear interpolation | `interp1(x, y, xx)` | `np.interp(xx, x, y)` | `linear_interpolation(x, y)` (Interpolations.jl) |
| Moving average | `movmean(y, 15)` | `pd.Series(y).rolling(15, center=True, min_periods=1).mean()` | — (by hand or with a package) |

Internally, all three FFTs use variants of the same algorithm, and MATLAB and Julia use the same library, FFTW. Watch out for the order of the arguments in `np.interp`: first the points where you want the value, the other way around from `interp1`.
:::

## Connections

- `polyfit` is least squares, like the backslash in the chapter *Linear algebra*; `polyval` already appeared in *Equations and optimization*.
- The noise in section 3 is the `randn` from *Probability and simulation*, with its seed.
- The signal in section 7 comes from `ode45`, from the chapter *Differential equations*.
- The whole chapter is a rehearsal for the final project *Filtering an audio signal*: measure, look at the spectrum and remove what doesn't belong.

## What is still missing

There wasn't a single loop in the whole chapter: the FFT of a hundred samples, the moving average of two hundred points and the fit were all done with functions that work on whole vectors. In chapter 15, on the other hand, Euler's method needed a `for`. Is writing a loop the same as working with the whole vector? Why do people say that loops are slow in MATLAB, and is it still true? That is the question that opens Part IV, *Inside MATLAB*, in its first chapter: *Vectorizing*.

## Exercises

1. **Another note.** Sample `3 * cos(2*pi*7*t)` for one second with `fs = 50`. Where is the peak in its spectrum, and how tall is it?

2. **Trace by hand.** What does `movmean([1 2 3 4 5], 3)` give? Look closely at the ends.

3. **In disguise.** Sample `sin(2*pi*9*t)` at `fs = 10` for one second. At what frequency is the peak? Why?

4. **The line from chapter 11.** Fit a line with `polyfit` to the points t = 0, 1, 2, 3 and y = 1.1, 2.9, 5.2, 6.8. Does it match what the backslash gave?

5. **What's wrong?** With `x = 0:4` and `y = [0 2 1 3 2]`, what does `interp1(x, y, 5)` give? Why?

6. **There and back.** What does `max(abs(ifft(fft(x)) - x))` give with the signal from section 1?

::::{div}
:class: afondo
7. **A filter with Fourier.** Remove the 12 Hz component from the signal in section 1: set the 12 Hz frequencies to zero (both of them, the one in the first half and its reflection) and go back to the time domain with `ifft`. What is left?

8. **A square wave.** The wave `q = [ones(1, 50), -ones(1, 50)]` is 1 for half a second and −1 for the other half, sampled at `fs = 100`. Its spectrum has peaks at 1, 3, 5… Hz. Why only odd ones? How tall are they?
::::

## Answers

1. A single peak at 7 Hz, with height 3: the amplitude of the cosine. The phase doesn't change the height of the peak; `abs` removes it.

2. `[1.5 2 3 4 4.5]`. In the middle, each value is the average of three; at the ends there are only two, and `movmean` averages the ones there are: (1 + 2)/2 and (4 + 5)/2.

3. The peak is at **1 Hz**, not at 9. With `fs = 10`, the Nyquist frequency is 5 Hz, and 9 Hz is above it: it disguises itself as 10 − 9 = 1 Hz. Sample by sample, `sin(2*pi*9*t)` is the same as `-sin(2*pi*1*t)`. This is **aliasing**, the same effect that makes car wheels seem to turn backward in movies.

4. `polyfit(t, y, 1)` gives `[1.9400 1.0900]`: slope 1.94 and intercept 1.09, the same line as `[ones(4, 1) t] \ y`. But in the opposite order: `polyfit` starts with the highest degree.

5. `NaN`. 5 is outside the range of the measurements, from 0 to 4, and `interp1` doesn't **extrapolate** unless you ask it to with `"extrap"`. Extrapolating is much riskier than interpolating: there are no measurements to hold it in place.

6. 8.9·10⁻¹⁶: going there and back returns the signal, except for rounding on the order of 10⁻¹⁶. And `ifft` returns **real** numbers: MATLAB detects that the spectrum is symmetric and removes the imaginary part.

::::{div}
:class: afondo
7. ```matlab
   X = fft(x);
   X([13 89]) = 0;
   clean = ifft(X);
   max(abs(clean - sin(2*pi*5*t)))
   ```
   Box 13 is the frequency 12 Hz (box 1 is 0 Hz), and box 89 is its reflection, 100 − 12 = 88 Hz. Only the 5 Hz sine is left: the difference is 3.2·10⁻¹⁵. It is a perfect filter, because 12 Hz falls exactly in one box; with a real-world signal, the frequencies are spread over neighboring boxes.

8. A square wave is symmetric: its second half is the first with the sign changed, and that cancels all the even frequencies. The theory says that the odd ones are 4/(πk) tall: 1.27, 0.42, 0.25… With 100 samples you get 1.2734, 0.4250 and 0.2557, and zeros at the even ones: almost the same, always a little above the theory, because of the sampling.
::::
