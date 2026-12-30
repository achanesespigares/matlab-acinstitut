---
title: "Project 1 · Filtering an audio signal"
subtitle: Removing the hum and the hiss from a recording, from the spectrum to the report
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Anyone who has recorded with a cheap microphone knows these two noises. One is a low, constant **hum**: the current in the power lines, which in Europe goes back and forth 50 times a second, leaks into the microphone cables. The other is a **hiss**, a “shhh” in the background that comes from the device itself.

Our recording lasts two seconds: a melody of four notes, C, E, G and the C above, with the two noises on top. We made it ourselves, with one of the project's programs, so that we know exactly what is in it and can measure how well we clean it.

In this project we bring together a good part of the book: vectors and functions, the Fourier transform from chapter 16, the precision of numbers, tests, the path and projects, and a Live Script that explains it all.

## The question

Can you remove the hum without touching the melody? What about the hiss, which doesn't have one frequency, but all of them? How much better does the recording get, as a number?

## The plan

The project is a folder with its `matlab.toml` (chapter 23):

```text
audio/
├── matlab.toml            the project: src and tests on the path
├── create_recording.m     how the recording was made
├── data/
│   ├── recording.wav      the melody with hum and hiss
│   └── melody.wav         the melody alone, to measure against
├── src/
│   ├── getSpectrum.m      amplitude of each frequency
│   ├── notch.m            a filter that removes one frequency
│   ├── removeAbove.m      removes everything above a frequency
│   ├── snrDb.m            signal versus noise, in decibels
│   └── cleanAudio.m       all of it together
├── tests/
│   └── AudioTest.m        the tests
└── report.m               a Live Script that explains it
```

The project has five steps: **look** at the signal (chapters 2 and 12), see its **spectrum** (chapter 16), remove the **hum** with a notch filter, remove the **hiss** with a low-pass filter and measure the improvement (chapters 16 and 17), and **check it and explain it** (chapters 22 to 24).

:::{important} Separating by frequency
The melody, the hum and the hiss are mixed together in time, and there is no way to separate them there. By frequency, there is: the hum is at 50 and 150 Hz, the notes are between 262 and 523, and the hiss is spread over every frequency. A filter lets some frequencies through and holds back others. The trick is to choose the right ones.
:::

You can download the whole folder: [audio.zip](https://matlab.antonychanes.com/en/datos/proyectos/audio.zip). To repeat the project, open `matlab.toml` in MATLAB (or type `openProject("audio")`) and run `report`.

## Building it

All the programs in this part run inside the project folder, with the project open: `src` is on the path and the data is in `data/`.

### 1 · Looking at the signal

:::{tip} Predict
The recording lasts 2 seconds, with 8000 samples per second. How many numbers are there in `x`?
:::

```matlab
[x, fs] = audioread("data/recording.wav");
n = numel(x)
how_long = n / fs
peak = max(abs(x))
t = (0:n-1) / fs;
plot(t, x)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-audio-project-1.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"audioread","idea":"A recorded sound is a list of numbers: the pressure of the air, measured many times a second. audioread gives them between −1 and 1, with the sampling rate, fs.","titulo":"A sound is a vector"}}
```

A sound is a pressure wave in the air. The microphone measures it many times a second, and each measurement is a **sample**. `audioread` reads the file and returns two things: the vector of samples, `x`, with values between −1 and 1, and the **sampling rate**, `fs`: 8000 samples per second. With 16,000 samples, the recording lasts 2 seconds. The largest value, `peak`, is 0.7904: it doesn't reach 1, so nothing was clipped when it was saved.

In the plot, the horizontal axis is time, `t`, in seconds. Seen from afar, it is a smudge. You can make out the four stretches of the notes, half a second each, which grow and fade; but the hum and the hiss fill everything. Just by looking at the signal in time, there is no way to separate them.

### 2 · The spectrum

`getSpectrum`, in `src/`, does what chapter 16 did: the Fourier transform, with `fft`, and from it, the amplitude of each frequency, from 0 to `fs/2`:

```matlab
function [f, A] = getSpectrum(x, fs)
n = numel(x);
X = fft(x);
m = floor(n / 2) + 1;
f = (0:m - 1)' * fs / n;
A = 2 * abs(X(1:m)) / n;
A(1) = A(1) / 2;
end
```

:::{tip} Predict
At which frequencies will there be peaks? Think of the notes and of the power line.
:::

```matlab
[x, fs] = audioread("data/recording.wav");
[f, A] = getSpectrum(x, fs);
strong = f(islocalmax(A) & A > 0.03)'
plot(f, A)
xlim([0 1000])
xlabel("frequency (Hz)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-audio-project-2.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"fft · islocalmax","idea":"In the spectrum, each wave in the recording is a peak: the hum at 50 and 150 Hz, the four notes higher up. The hiss doesn't make peaks: it is a low floor spread over all the frequencies.","titulo":"The recording, frequency by frequency"}}
```

`f` goes from 0 to 4000 Hz, in half-hertz steps: 8001 frequencies. Beyond 4000, half of `fs`, you can't see anything: with 8000 samples per second, a faster wave can't be told apart from a slower one.

The spectrum has six peaks, `strong`: 50 and 150 Hz, the hum, and 262, 330, 392 and 523 Hz, the four notes. At 50 Hz the amplitude is 0.2004, and at 150, 0.0996: the 0.2 and the 0.1 the hum was made with. The first note gives only 0.0715, even though it was recorded at 0.45: it sounds for half a second out of two, and it grows and fades.

The hiss doesn't make peaks: it is a low floor, spread over all the frequencies. `islocalmax` marks the local maximums, and `A > 0.03` keeps the ones that stand out above that floor.

### 3 · A notch at 50 Hz

To remove the hum you need a filter that holds back a single frequency, 50 Hz, and lets the others through: a **notch filter**. `filter(b, a, x)` applies to `x` a filter described by two vectors of coefficients. Each output sample is a mix of the latest input samples, with the weights in `b`, and the latest output samples, with the weights in `a`.

:::{tip} Predict
`g50` is how much of the 50 Hz wave the filter lets through, and `g262` is how much of the first note it lets through. What do you expect each one to be?
:::

```matlab
fs = 8000;
w0 = 2*pi*50/fs
b = [1, -2*cos(w0), 1]
a = [1, -2*0.99*cos(w0), 0.99^2]
z50 = exp(1i*w0);
g50 = abs(polyval(b, z50) / polyval(a, z50))
z262 = exp(1i*2*pi*262/fs);
g262 = abs(polyval(b, z262) / polyval(a, z262))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-audio-project-3.json","config":{"etiqueta":"notch filter","idea":"b is made to cancel the 50 Hz wave; a, which is almost the same, is made to give back everything else. How much of a frequency the filter lets through is the quotient of the two polynomials at a point on the circle of radius 1.","titulo":"What the filter lets through"}}
```

`w0` is the frequency of 50 Hz counted in radians per sample: with each sample, the wave of the hum moves forward 0.0393 radians. The two vectors are built from this number.

`b` is designed to **cancel** that wave. If you take the current sample, add the one from two samples ago and subtract 2 cos(w0) times the one in between, with a 50 Hz wave you get exactly 0: it is the identity sin(θ + w0) + sin(θ − w0) = 2 cos(w0) sin θ. But that same calculation also spoils the other frequencies. `a` fixes it: it is almost the same vector, with a 0.99 that sets it slightly apart. Far from 50 Hz, `b` and `a` are so alike that they balance each other out, and the signal gets through almost untouched.

How much of a frequency the filter lets through is calculated with `polyval`, at a complex number of modulus 1, `exp(1i*w)`. For 50 Hz, `g50` is 1.4096e-13: practically nothing. It isn't exactly 0 because of the rounding from chapter 21. For the first note, `g262` is 1.0074: all of it gets through, and even 0.7% louder. In the project, these calculations are the function `notch(f0, fs, r)`, and the 0.99 is its third argument, `r`.

### 4 · Cleaning and measuring

The hum has two frequencies, 50 and 150 Hz, so it takes two notches, one after the other. The hiss isn't at one frequency: it is at all of them. But the melody doesn't go above 523 Hz, so everything above 600 Hz is noise. `removeAbove` erases it with the Fourier transform: it sets those frequencies to zero and goes back to time with `ifft`. That is a **low-pass filter**.

To measure the result, we use the **signal-to-noise ratio**: how much the melody weighs compared with what doesn't belong, in decibels. `snrDb(melody, x)` is 10·log₁₀ of the energy of the melody divided by the energy of `x − melody`. For every 10 dB more, the noise weighs ten times less.

:::{tip} Predict
Which will improve the recording more: removing the hum or removing the hiss?
:::

```matlab
[x, fs] = audioread("data/recording.wav");
melody = audioread("data/melody.wav");
snr0 = snrDb(melody, x)
[b, a] = notch(50, fs);
y = filter(b, a, x);
[b, a] = notch(150, fs);
y = filter(b, a, y);
snr1 = snrDb(melody, y)
y = removeAbove(y, fs, 600);
snr2 = snrDb(melody, y)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-audio-project-4.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"filter · ifft · dB","idea":"First, two notches remove the hum; then, the low-pass filter removes the hiss above the notes. snrDb measures each step: how many decibels the melody is above what doesn't belong.","titulo":"From the recording to the melody"}}
```

Before cleaning, the ratio is 2.6376 dB: the melody weighs only 1.8 times as much as the noise. The two notches raise it to 10.7784 dB, and the low-pass filter raises it to 14.0907.

Removing the hum is what gains the most, 8 dB, because it was the loudest noise: its root mean square (RMS) value, 0.158, is three times the RMS value of the hiss, 0.051. In the spectrum, after the notches, the peak at 50 Hz goes down from 0.2004 to 0.0012, and the one at 150 goes from 0.0996 to 0.0006. The low-pass filter gains 3.3 dB more: it takes away the hiss above 600 Hz, which was most of it. But the hiss that falls among the notes, below 600 Hz, is still there.

### 5 · Checking it and explaining it

In the project, the steps in section 4 are a single function, `cleanAudio(x, fs)`. And as in chapter 22, the project's claims are tests, in `tests/AudioTest.m`: the notch cancels its frequency, it lets the notes through, the low-pass filter doesn't change the size of the signal, and cleaning improves the recording by more than 10 dB.

```{code-block} matlab
classdef AudioTest < matlab.unittest.TestCase
    methods (Test)
        function theNotchRemovesItsFrequency(testCase)
            [b, a] = notch(50, 8000);
            z = exp(1i * 2*pi*50/8000);
            testCase.verifyLessThan(abs(polyval(b, z) / polyval(a, z)), 1e-10)
        end
        function cleaningImprovesTheRecording(testCase)
            data = fullfile(fileparts(mfilename("fullpath")), "..", "data");
            [x, fs] = audioread(fullfile(data, "recording.wav"));
            melody = audioread(fullfile(data, "melody.wav"));
            testCase.verifyGreaterThan(snrDb(melody, cleanAudio(x, fs)), snrDb(melody, x) + 10)
        end
        % … and two more
    end
end
```

With the project open, `runtests("tests")` runs all four, and all four pass.

One detail that took an extra try. At first, the last test read `"data/recording.wav"`, and inside `runtests` it couldn't find the file (`MATLAB:audiovideo:audioread:fileNotFound`), even though the current folder was the project's. That is why the test looks for the data next to its own folder: `mfilename("fullpath")` is the test's file, and from there you get to `data/` without depending on where it is run from.

The report is `report.m`, a plain text Live Script (chapter 24): it reads the recording, draws the spectrum, cleans, measures and saves the result in `data/filtered.wav`. To hear the difference, run `sound(x, fs)` and then `sound(y, fs)`. On GitHub, `export("report.m", "report.md", Format="markdown", Run=true)` ran it from beginning to end: the spectrum, the two measurements (`before = 2.6376` and `after = 14.0907`) and the file `data/filtered.wav`.

::::{div}
:class: afondo
### 6 · The notch, in depth

The 0.99 in the notch isn't just any number. It decides how **wide** it is: how much it also holds back the frequencies close to 50 Hz.

```matlab
fs = 8000;
fr = 0:0.5:400;
z = exp(1i*2*pi*fr/fs);
w0 = 2*pi*50/fs;
b = [1, -2*cos(w0), 1];
radii = [0.95 0.99];
widths = zeros(1, 2);
for k = 1:2
    r = radii(k);
    a = [1, -2*r*cos(w0), r^2];
    H = abs(polyval(b, z) ./ polyval(a, z));
    widths(k) = 0.5 * sum(H < 1/sqrt(2));
    plot(fr, H)
    hold on
end
widths
legend("r = 0.95", "r = 0.99")
xlabel("frequency (Hz)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-audio-project-5.json","config":{"etiqueta":"width of the notch","idea":"With r = 0.95, the notch is wide: it also holds back waves of 30 or 70 Hz. With r = 0.99, it is much narrower. widths counts the frequencies that lose more than half of their energy.","titulo":"Two notches"}}
```

`widths` counts, in half-hertz steps, the frequencies that lose more than half of their energy. With `r = 0.95`, the notch is 118 Hz wide: it lets through only 13% of a 40 Hz wave. With 0.99, the width goes down to 25.5 Hz, and it lets through 62% of the 40 Hz wave. With 0.999, it is 2.5 Hz wide. The width is, more or less, (1 − r)·fs/π: with 0.99, 25.5 Hz. The closer to 1, the finer the cut.

But a narrow notch has a price: it takes time to get going. `filter` starts with no past, and the notch needs a few cycles of the wave to cancel it. With a 50 Hz hum on its own, with an RMS value of 0.141, in the first tenth of a second there is 0.010 left with `r = 0.95`, 0.035 with 0.99 and 0.100 with 0.999. The last one, in that time, has removed hardly anything. In the last tenth, with all three, there is nothing left that shows up in six decimal places. A narrow notch is gentler on whatever isn't hum, but it takes longer to get started. 0.99 is a compromise.

This project uses only base MATLAB. The Signal Processing Toolbox has functions for designing many kinds of filters and for applying them with no delay, forward and backward. But underneath they do the same as `notch` and `filter`: choose coefficients and mix samples.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Read a WAV | `audioread` | `scipy.io.wavfile.read` | `wavread` (WAV.jl) |
| Transform | `fft`, `ifft` | `numpy.fft.fft`, `ifft` | `fft`, `ifft` (FFTW.jl) |
| Apply a filter | `filter(b, a, x)` | `scipy.signal.lfilter(b, a, x)` | `filt(b, a, x)` (DSP.jl) |
| A ready-made notch | not in base MATLAB: by hand, like `notch` | `scipy.signal.iirnotch` | `iirnotch` (DSP.jl) |
| Signal/noise | 2.6376 → 10.7784 → 14.0907 dB | the same | the same |

Checked for this book with Python 3.13 (NumPy 2.5, SciPy 1.18) and Julia 1.13 (DSP.jl 0.8, FFTW.jl and WAV.jl), with the same files and the same notch: the three signal-to-noise ratios agree to four decimal places. In Python you have to divide by 32,768, because `wavfile.read` returns the 16-bit integers just as they are in the file. SciPy's `iirnotch` and the one in DSP.jl don't ask for our `r`, but for how wide the notch is, stated another way.
:::

## Connections

- **Vectors and functions** (chapters 2 and 5): the signal is a vector, and each step is a function in `src/`.
- **Plots** (chapter 12): the signal in time and the spectrum.
- **Fourier** (chapter 16): `fft` to see the frequencies, `ifft` to go back to time.
- **Precision** (chapter 21): `g50` isn't exactly 0, but a number the size of the rounding error.
- **Tests, projects and Live Scripts** (chapters 22 to 24): a project that somebody else can open, check and read.

There are also things the filter doesn't do. After cleaning, there is still something that doesn't belong: the hiss that falls below 600 Hz, among the notes, and the hum at the very beginning, while the notches get going. To remove that hiss you would need to know more about the signal: for example, that between one note and the next nothing should sound. And here we had an advantage: we had the melody alone to measure against. With a real recording you don't have it, and the final measurement is your ear.

## What is still missing

Here the signal was already recorded, and we filtered it afterward, all of it at once, with all the time in the world. What if you had to act while things are happening? A pendulum that is falling doesn't wait for us to finish: you have to measure where it is, decide how hard to push, and push, a hundred times a second. That is project 2, *A pendulum under control*.

## Exercises

1. **Samples.** How many samples are there in a 3-second recording at CD quality, at 44,100 samples per second?

2. **Resolution.** In the spectrum in section 2, how many hertz are there between one frequency and the next? What if the recording lasted half a second?

3. **Across the Atlantic.** In the United States and in much of the Americas, the power line runs at 60 Hz. What coefficients does `notch(60, 8000)` give?

4. **A wider notch.** With `r = 0.95`, how much of a 40 Hz wave does the 50 Hz notch let through? What about with 0.99?

5. **Cutting too much.** What signal-to-noise ratio do you get if the low-pass filter in section 4 cuts at 300 Hz instead of 600? Why does it get worse?

6. **Another way of removing the hiss.** Replace the low-pass filter with an average of 5 samples in a row, `filter(ones(1, 5)/5, 1, y)`. What signal-to-noise ratio does it give?

::::{div}
:class: afondo
7. **A very narrow notch.** With `r = 0.999`, how much hum is left in the first tenth of a second? And in the last one?

8. **One more test.** Write a test in `AudioTest` that checks that `notch` rejects `r = 1`. Which error identifier do you have to give `verifyError`?
::::

## Answers

1. 3 · 44,100 = 132,300 samples.

2. `fs / n` = 8000 / 16,000 = 0.5 Hz. With half a second, 4000 samples, it would be 2 Hz: the longer the recording lasts, the finer the spectrum.

3. `b = [1.0000 -1.9978 1.0000]` and `a = [1.0000 -1.9778 0.9801]`. Only `w0` changes, and with it, the number in the middle; the `0.9801`, which is r², doesn't.

4. With 0.95, 0.129: 13%. With 0.99, 0.616: 62%. The wide notch takes everything close to 50 Hz along with it.

5. 1.14 dB: worse than before the low-pass filter (10.78). Three of the four notes, 330, 392 and 523, are above 300 Hz, and the filter takes them away. What you remove from the melody counts as noise.

6. 6.78 dB: worse than without removing the hiss (10.78). An average of 5 samples doesn't cut at one frequency: it holds frequencies back gradually, and that includes the 523 Hz note, which loses 16%. The low-pass filter with Fourier cuts exactly where we want.

::::{div}
:class: afondo
7. In the first tenth of a second, 0.100 is left out of the hum's 0.141: almost all of it. In the last one, nothing. A very narrow notch takes a long time to get started.

8. `notch` checks its arguments with an `arguments` block (chapter 5), and `r = 1` isn't in the range it asks for:

   ```matlab
   function theNotchRejectsROne(testCase)
       testCase.verifyError(@() notch(50, 8000, 1), "MATLAB:validators:mustBeInRange")
   end
   ```

   The message is *Invalid argument at position 3. Value must be greater than or equal to 0, and less than 1.* With `r = 1`, `a` would be the same as `b`: they would balance each other out at every frequency, and the filter wouldn't remove anything.
::::
