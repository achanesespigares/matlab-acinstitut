x = 0:4;
y = [0 2 1 3 2];
xx = 0:0.1:4;
lineal = interp1(x, y, xx);
suave = interp1(x, y, xx, "spline");
plot(x, y, "o", xx, lineal, "--", xx, suave)
legend("medidas", "lineal", "spline")
v = interp1(x, y, 2.5)
