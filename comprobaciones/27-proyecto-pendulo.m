% Proyecto 27 · Un péndulo con control: cada dato del texto, comprobado.
P = fullfile(pwd, "datos", "proyectos", "pendulo");
base = tempname; copyfile(P, base); antes = cd(base);
proyecto = openProject(base); string(proyecto.Name)
p = parametros()
% 1 · sin control: ¿cuándo pasa de 90°?
[t, x] = ode45(@(t, x) dinamica(x, 0, p), [0 3], [0.1; 0]);
k = find(abs(x(:, 1)) > pi/2, 1); t(k), numel(t)
sol = ode45(@(t, x) dinamica(x, 0, p), [0 3], [0.1; 0]);
tCae = fzero(@(s) abs(deval(sol, s, 1)) - pi/2, [0.5 3])
% 2 · cinco ciclos con P
x = [0.1; 0]; dt = 0.01;
for k = 1:5
    u = -40 * x(1);
    [~, xs] = ode45(@(t, y) dinamica(y, u, p), [0 dt], x);
    x = xs(end, :)'; fprintf("ciclo %d: u = %.4f, theta = %.6f\n", k, u, x(1))
end
% 3 · solo P: oscila, y la oscilación crece
K = struct("p", 40, "i", 0, "d", 0);
[t, x] = simula([0.1 0], K, p, 5, 0.01);
max(abs(x(t > 4, 1))), max(abs(x(t > 1 & t < 2, 1)))
[t, x] = simula([0.1 0], K, p, 20, 0.01); max(abs(x(t > 19, 1)))
% con decisiones mucho más seguidas (cada 0,001 s), apenas crece
[t, x] = simula([0.1 0], K, p, 5, 0.001); max(abs(x(t > 4, 1)))
% 4 · PD y PID con viento (un par constante de 2 N·m)
Kpd = struct("p", 40, "i", 0, "d", 10); Kpid = struct("p", 40, "i", 20, "d", 10);
[t, x1] = simula([0 0], Kpd, p, 15, 0.01, 2); finalPD = x1(end, 1)
2 / (40 - 9.81), rad2deg(finalPD)
[~, x2] = simula([0 0], Kpid, p, 15, 0.01, 2); finalPID = x2(end, 1)
[~, x3] = simula([0.1 0], Kpd, p, 5, 0.01); x3(end, 1)
k = find(abs(x3(:, 1)) < 0.001, 1); (k - 1) * 0.01
% 5 · el límite del motor
for th0 = [0.4 0.5 0.6 0.8]
    [~, x, u] = simula([th0 0], Kpid, p, 5, 0.01);
    fprintf("theta0 = %.1f: final %.4f, par máximo %.2f\n", th0, x(end, 1), max(abs(u)))
end
asin(p.umax / (p.m * p.g * p.L))
% el «A fondo»: polos
A = [0 1; p.g -p.b]; B = [0; 1];
polosSin = eig(A)
polosCon = eig(A - B*[40 10])
roots([1 10.1 30.19 20])
% ejercicios: menos ciclos por segundo
for dt = [0.01 0.1 0.2 0.3 0.4]
    [t, x] = simula([0.1 0], Kpd, p, 10, dt);
    fprintf("dt = %.2f: |theta| máximo en los 2 últimos segundos %.3g\n", dt, max(abs(x(t > 8, 1))))
end
% ejercicio: Kp por debajo de g
[t, x] = simula([0.1 0], struct("p", 8, "i", 0, "d", 10), p, 3, 0.01); x(end, 1)
eig(A - B*[8 10])
% ejercicio: un motor más fuerte
p2 = p; p2.umax = 10; [~, x] = simula([0.6 0], Kpid, p2, 5, 0.01); x(end, 1)
% ejercicio: sin rozamiento
p0 = p; p0.b = 0;
sol0 = ode45(@(t, x) dinamica(x, 0, p0), [0 3], [0.1; 0]);
tCae0 = fzero(@(s) abs(deval(sol0, s, 1)) - pi/2, [0.5 3])
% ejercicio: una prueba más (PD, sin viento, desde 0,3 rad)
[~, x] = simula([0.3 0], Kpd, p, 5, 0.01); abs(x(end, 1)) < 0.3
% ejercicio: los dos polos en -6
eig(A - B*[36 + p.g, 12 - p.b])
% las pruebas y el informe
r = runtests("pruebas");
numel(r), nnz([r.Passed]), string({r.Name})'
f = export("informe.m", "informe.md", Format="markdown", Run=true);
disp(fileread(f))
close(proyecto);
cd(antes); rmdir(base, "s");
