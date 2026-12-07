rng(5)
z = randn(1, 10000);
m = mean(z)
s = std(z)
histogram(z, "Normalization", "pdf")
hold on
t = linspace(-4, 4, 200);
plot(t, exp(-t.^2 / 2) / sqrt(2*pi), "LineWidth", 2)
