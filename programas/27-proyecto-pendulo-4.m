p = parametros();
viento = 2;
Kpd = struct("p", 40, "i", 0, "d", 10);
[t, x1] = simula([0 0], Kpd, p, 15, 0.01, viento);
Kpid = struct("p", 40, "i", 20, "d", 10);
[~, x2] = simula([0 0], Kpid, p, 15, 0.01, viento);
finalPD = x1(end, 1)
finalPID = x2(end, 1)
plot(t, x1(:, 1), t, x2(:, 1))
legend("PD", "PID")
