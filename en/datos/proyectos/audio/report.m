%[text] # Filtering an audio signal
%[text] A melody of four notes, recorded with the hum of the power line and hiss. We remove both and measure how much better it gets.
[x, fs] = audioread("data/recording.wav");
melody = audioread("data/melody.wav");
%%
%[text] ## The spectrum
[f, A] = getSpectrum(x, fs);
plot(f, A)
xlim([0 1000])
xlabel("frequency (Hz)")
%%
%[text] ## Cleaning
y = cleanAudio(x, fs);
before = snrDb(melody, x)
after = snrDb(melody, y)
audiowrite("data/filtered.wav", y, fs)
%%
%[text] ## Listening
%[text] To hear the difference, run `sound(x, fs)` and then `sound(y, fs)`.

%[appendix]{"version":"1.0"}
%---
