% CREATE_RECORDING  Writes the project's recording: a melody of four notes,
% with the hum of the power line (50 Hz and its third harmonic, 150 Hz) and hiss.
% It also saves the melody alone, without noise, so that you can measure how well the recording is cleaned.
fs = 8000;                          % samples per second
t = (0:2*fs - 1)' / fs;             % 2 seconds
notes = [262 330 392 523];          % C, E, G and the C above, in Hz
melody = zeros(size(t));
for k = 1:4
    stretch = t >= (k - 1) * 0.5 & t < k * 0.5;
    tk = t(stretch) - (k - 1) * 0.5;
    melody(stretch) = 0.45 * sin(2*pi*notes(k)*tk) .* sin(pi*tk/0.5);
end
hum = 0.2 * sin(2*pi*50*t) + 0.1 * sin(2*pi*150*t);
rng(26)
hiss = 0.05 * randn(size(t));
x = melody + hum + hiss;
if ~isfolder("data"), mkdir("data"); end
audiowrite("data/recording.wav", x, fs);
audiowrite("data/melody.wav", melody, fs);
