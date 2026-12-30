function y = removeAbove(x, fs, fc)
% REMOVEABOVE  Removes from x all the frequencies above fc (Hz), with the Fourier transform: a low-pass filter.
n = numel(x);
X = fft(x);
f = (0:n - 1)' * fs / n;
X(f > fc & f < fs - fc) = 0;       % the high ones, and their twins in the second half
y = real(ifft(X));
end
