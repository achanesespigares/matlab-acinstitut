function [f, A] = getSpectrum(x, fs)
% GETSPECTRUM  Amplitude of each frequency in the signal x, sampled at fs Hz.
%   f goes from 0 to fs/2; A(k) is the amplitude of the wave with frequency f(k).
n = numel(x);
X = fft(x);
m = floor(n / 2) + 1;
f = (0:m - 1)' * fs / n;
A = 2 * abs(X(1:m)) / n;
A(1) = A(1) / 2;
end
