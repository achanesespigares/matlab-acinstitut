fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
X = fft(x);
A = 2 * abs(X(1:50)) / 100;
f = 0:49;
stem(f, A)
[~, k] = maxk(A, 2);
picos = f(k)
