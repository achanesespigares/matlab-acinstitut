f = @(t, y) [y(2); -9.81 * sin(y(1))];
E = @(Y) 0.5 * Y(:, 2).^2 - 9.81 * cos(Y(:, 1));
[t1, Y1] = ode45(f, [0 60], [2.5; 0]);
[t2, Y2] = ode45(f, [0 60], [2.5; 0], odeset("RelTol", 1e-10, "AbsTol", 1e-10));
plot(t1, E(Y1) - E(Y1(1, :)), t2, E(Y2) - E(Y2(1, :)))
legend("de serie", "RelTol 1e-10")
deriva = [E(Y1(end, :)) - E(Y1(1, :)), E(Y2(end, :)) - E(Y2(1, :))]
pasos = [numel(t1), numel(t2)]
