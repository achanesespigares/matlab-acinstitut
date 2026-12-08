%[text] # Un péndulo con control
%[text] Un péndulo de pie se cae. Un motor en el eje, que cien veces por segundo mide el ángulo y decide cuánto empujar, lo mantiene arriba.
p = parametros();
%%
%[text] ## Sin control
K0 = struct("p", 0, "i", 0, "d", 0);
[t, x] = simula([0.1 0], K0, p, 3, 0.01);
plot(t, x(:, 1))
yline(pi/2, "--")
%%
%[text] ## Con un PID, y un viento constante
K = struct("p", 40, "i", 20, "d", 10);
[t, x, u] = simula([0.1 0], K, p, 15, 0.01, 2);
plot(t, x(:, 1))
anguloFinal = x(end, 1)
parMaximo = max(abs(u))

%[appendix]{"version":"1.0"}
%---
