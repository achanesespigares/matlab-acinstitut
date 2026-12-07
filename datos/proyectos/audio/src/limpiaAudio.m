function y = limpiaAudio(x, fs)
% LIMPIAAUDIO  Quita el zumbido (50 y 150 Hz) y el siseo (lo que pasa de 600 Hz) de x.
[b, a] = ranura(50, fs);
y = filter(b, a, x);
[b, a] = ranura(150, fs);
y = filter(b, a, y);
y = pasaBajos(y, fs, 600);
end
