% Capítulo 14 · Ecuaciones y optimización: cada dato del texto, comprobado.
close all force
f = @(x) x.^2 - 2; class(f), f(3), f([1 2 3])
r = fzero(f, 1), f(r), r - sqrt(2), fzero(f, -1)
g = @(x) cos(x) - x; g(0), g(1), r = fzero(g, [0 1])
p = [1 0 -2 -1]; r = roots(p), polyval(p, r), poly(r)
A = @(r) 2*pi*r.^2 + 2000 ./ r; [r, Amin] = fminbnd(A, 2, 12), h = 1000 / (pi * r^2), h / r, (500/pi)^(1/3)
f = @(v) (1 - v(1)).^2 + 100 * (v(2) - v(1).^2).^2; f([0 0]), [v, fv] = fminsearch(f, [-1 2])
f = @(x) x.^2 - 2; a = 1; b = 2; n = 0;
while b - a > 0.01, m = (a + b) / 2; if f(a) * f(m) <= 0, b = m; else, a = m; end, n = n + 1; fprintf('%d %.6f %.6f\n', n, a, b), end
raiz = (a + b) / 2, ceil(log2(1 / 1e-10))
[x, fx, flag, info] = fzero(f, [1 2]); info.iterations, info.funcCount, info.algorithm
% Ejercicios
fzero(@(x) exp(x) - 3, 1), log(3), ans - fzero(@(x) exp(x) - 3, 1)
f = @(x) 2*x + 1; f(f(1))
roots([1 -5 6])
lastwarn(''); x4 = fzero(@(x) x.^2 + 1, 0)
fminbnd(@sin, 0, 2*pi), 3*pi/2
a = 2; f = @(x) a*x; a = 5; f(3)
h = @(x) x.^4 - 3*x.^2 + x; [x1, h1] = fminsearch(h, 2), [x2, h2] = fminsearch(h, -2)
x = 1; for k = 1:6, x = x - (x^2 - 2) / (2*x); fprintf('%d %.15f %g\n', k, x, x - sqrt(2)), end
