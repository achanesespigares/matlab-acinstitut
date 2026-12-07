f = @(t, y) [0.5*y(1) - 0.02*y(1)*y(2); -0.8*y(2) + 0.01*y(1)*y(2)];
[t, Y] = ode45(f, [0 40], [40; 20]);
tiledlayout(2, 1)
nexttile
plot(t, Y)
legend("conejos", "zorros")
nexttile
plot(Y(:, 1), Y(:, 2))
xlabel("conejos")
ylabel("zorros")
