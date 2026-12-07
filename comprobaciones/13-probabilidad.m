% Capítulo 13 · Probabilidad y simulación: cada dato del texto, comprobado.
close all force
rng default, s0 = rng; s0.Type, s0.Seed
rng(42), a = rand(1, 3), b = rand(1, 3), rng(42), c = rand(1, 3), isequal(a, c)
rng(1), d = randi(6, 1, 10), sum(d == 6)
rng(2), d = randi(6, 1, 6000); cuenta = histcounts(d, 0.5:1:6.5), cuenta / 6000
rng(3), n = 2000; d = randi(6, 1, n); media = cumsum(d) ./ (1:n); media(end), media(1:5)
rng(4), n = 3000; x = rand(n, 1); y = rand(n, 1); dentro = x.^2 + y.^2 <= 1; 4 * mean(dentro)
rng(5), z = randn(1, 10000); mean(z), std(z), [min(z) max(z)], mean(abs(z) > 3)
rng(6), fechas = randi(365, 23, 2000); repetida = any(diff(sort(fechas)) == 0); mean(repetida)
1 - prod((365:-1:343) / 365), nchoosek(23, 2)
% Ejercicios
rng(1), c = randi([0 1], 1, 100); sum(c)
rng(5), a = rand; rng(5), b = rand; a == b, b2 = rand; a == b2
rng(7), s = randi(6, 1, 10000) + randi(6, 1, 10000); cuenta = histcounts(s, 1.5:1:12.5); [veces, k] = max(cuenta), k + 1, veces / 10000
rng(1), randperm(5)
size(rand(3)), size(rand(1, 3))
p = @(m) 1 - prod((365:-1:366 - m) / 365); p(50), p(22), p(23)
for n = [100 1e4 1e6], rng(4), x = rand(n, 1); y = rand(n, 1); e = abs(4 * mean(x.^2 + y.^2 <= 1) - pi); fprintf('%d %.6f %.6f\n', n, 4 * mean(x.^2 + y.^2 <= 1), e), end
