p = parametros();
K = struct("p", 40, "i", 0, "d", 0);
[t, x] = simula([0.1 0], K, p, 5, 0.01);
maximoFinal = max(abs(x(t > 4, 1)))
plot(t, x(:, 1))
