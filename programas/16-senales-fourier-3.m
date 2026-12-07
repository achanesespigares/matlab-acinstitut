rng(1)
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
y = x + randn(size(t));
Y = fft(y);
tiledlayout(2, 1)
nexttile
plot(t, y)
nexttile
stem(0:49, 2 * abs(Y(1:50)) / 100)
