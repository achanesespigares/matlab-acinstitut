rng(4)
n = 3000;
x = rand(n, 1);
y = rand(n, 1);
dentro = x.^2 + y.^2 <= 1;
scatter(x(dentro), y(dentro), 6, "filled")
hold on
scatter(x(~dentro), y(~dentro), 6, "filled")
axis equal
piAprox = 4 * mean(dentro)
