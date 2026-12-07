f = @(t, T) -0.1 * (T - 20);
[t, T] = ode45(f, [0 30], 90);
plot(t, T, "o-")
pasos = numel(t)
final = T(end)
exacta = 20 + 70 * exp(-3)
