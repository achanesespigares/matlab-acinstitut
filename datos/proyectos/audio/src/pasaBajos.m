function y = pasaBajos(x, fs, fc)
% PASABAJOS  Quita de x todas las frecuencias por encima de fc (Hz), con la transformada de Fourier.
n = numel(x);
X = fft(x);
f = (0:n - 1)' * fs / n;
X(f > fc & f < fs - fc) = 0;       % las de arriba, y sus gemelas de la segunda mitad
y = real(ifft(X));
end
