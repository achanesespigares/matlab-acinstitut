rng(2)
t = linspace(0, 10, 200);
y = sin(t) + 0.3 * randn(size(t));
s = movmean(y, 15);
plot(t, y, ".")
hold on
plot(t, s, "LineWidth", 2)
