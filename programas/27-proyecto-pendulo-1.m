p = parametros();
f = @(t, x) dinamica(x, 0, p);
[t, x] = ode45(f, [0 3], [0.1; 0]);
k = find(abs(x(:, 1)) > pi/2, 1);
tCae = t(k)
plot(t, x(:, 1))
yline(pi/2, "--")
