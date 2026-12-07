function [f, A] = espectro(x, fs)
% ESPECTRO  Amplitud de cada frecuencia de la señal x, muestreada a fs Hz.
%   f va de 0 a fs/2; A(k) es la amplitud de la onda de frecuencia f(k).
n = numel(x);
X = fft(x);
m = floor(n / 2) + 1;
f = (0:m - 1)' * fs / n;
A = 2 * abs(X(1:m)) / n;
A(1) = A(1) / 2;
end
