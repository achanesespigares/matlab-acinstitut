% Capítulo 15 · Ecuaciones diferenciales: cada dato del texto, comprobado.
close all force
k = 0.1; dt = 1; T = 90; for n = 1:10, T = T + dt * (-k * (T - 20)); fprintf('%d %.4f\n', n, T), end
exacta = 20 + 70 * exp(-1), T - exacta
f = @(t, T) -0.1 * (T - 20); [t, T] = ode45(f, [0 30], 90); numel(t), T(end), 20 + 70 * exp(-3), T(end) - (20 + 70 * exp(-3))
fprintf('%.10f %.10f\n', T(end), 20 + 70 * exp(-3))
max(abs(T - (20 + 70 * exp(-0.1 * t))))
f = @(t, y) [y(2); -y(1)]; [t, Y] = ode45(f, [0 4*pi], [1; 0]); Y(end, :), max(abs(Y(:, 1) - cos(t)))
g = 9.81; L = 1; f = @(t, y) [y(2); -(g / L) * sin(y(1))];
2*pi*sqrt(L/g), 4*sqrt(L/g)*ellipke(sin(0.2/2)^2), 4*sqrt(L/g)*ellipke(sin(2.5/2)^2), rad2deg([0.2 2.5])
f = @(t, y) [0.5*y(1) - 0.02*y(1)*y(2); -0.8*y(2) + 0.01*y(1)*y(2)]; f(0, [80; 25])
[t, Y] = ode45(f, [0 40], [40; 20]); [min(Y); max(Y)]
f = @(t, y) [y(2); -9.81 * sin(y(1))]; E = @(Y) 0.5 * Y(:, 2).^2 - 9.81 * cos(Y(:, 1));
[t1, Y1] = ode45(f, [0 60], [2.5; 0]); [t2, Y2] = ode45(f, [0 60], [2.5; 0], odeset("RelTol", 1e-10, "AbsTol", 1e-10));
[E(Y1(end, :)) - E(Y1(1, :)), E(Y2(end, :)) - E(Y2(1, :))], [numel(t1), numel(t2)], E(Y1(1, :))
o = odeset; o.RelTol, o.AbsTol
try, exist('ode'), F = ode(ODEFcn = @(t, y) -y, InitialValue = 1); class(F), F.SelectedSolver, catch e, disp(e.message), end
% Ejercicios
k = 0.1; dt = 0.5; T = 90; for n = 1:20, T = T + dt * (-k * (T - 20)); end, T, T - (20 + 70 * exp(-1))
[t, y] = ode45(@(t, y) 2*t, [0 3], 0); y(end)
f = @(t, y) 0.3 * y .* (1 - y / 100); [t, y] = ode45(f, [0 30], 5); t50 = fzero(@(s) interp1(t, y, s) - 50, [0 30]), log(19)/0.3
try, ode45(@(t, y) [y(2), -y(1)], [0 1], [1; 0]), catch e, disp(e.identifier), disp(e.message), end
[t, v] = ode45(@(t, v) 9.81 - 0.1 * v.^2, [0 10], 0); v(end), sqrt(98.1)
[t, y] = ode45(@(t, y) -y, 0:1:5, 1); t'
f = @(t, y) [y(2); -9.81 * sin(y(1))]; [ta, ~] = ode23(f, [0 10], [2.5; 0]); [tb, ~] = ode45(f, [0 10], [2.5; 0]); [numel(ta), numel(tb)]
s1 = ode45(@(t, T) -0.1 * (T - 20), [0 30], 90); s1.stats.nsteps
sa = ode23(f, [0 10], [2.5; 0]); sb = ode45(f, [0 10], [2.5; 0]); [sa.stats.nsteps, sb.stats.nsteps]
