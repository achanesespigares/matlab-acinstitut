function y = cleanAudio(x, fs)
% CLEANAUDIO  Removes the hum (50 and 150 Hz) and the hiss (whatever is above 600 Hz) from x.
[b, a] = notch(50, fs);
y = filter(b, a, x);
[b, a] = notch(150, fs);
y = filter(b, a, y);
y = removeAbove(y, fs, 600);
end
