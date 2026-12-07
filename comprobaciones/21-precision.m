% Capítulo 21 · Precisión y tipos numéricos: cada dato del texto, comprobado.
close all force
% 1 · Lo que guarda un 0.1
x = 0.1; t = sprintf('%.20f', x), h = num2hex(x)
y = 0.5 + 0.25; y == 0.75
z = 0.1 + 0.2; z == 0.3, d = z - 0.3, sprintf('%.17g', z)
s = evalc('format long; disp(0.1); format short'), s = evalc('disp(0.1)')
% 2 · Los huecos
e1 = eps(1), e2 = eps(1000), e2 / e1, e3 = eps(1e16)
a = 1e16; a + 1 == a
m = flintmax, m == 2^53, m + 1 == m, m + 2 == m, sprintf('%.0f', m + 2)
eps(1e10), eps(1e10) > 1e-12
% 3 · Comparar
s = 0; for k = 1:10, s = s + 0.1; end
s == 1, sprintf('%.17g', s), dif = abs(s - 1), abs(s - 1) < 1e-12, isapprox(s, 1)
isapprox(s, 1, "loose"), isapprox(s, 1, RelativeTolerance=1e-10)
sum(0.1 * ones(1, 10)) == 1
% 4 · Enteros
p = uint8([200 100]); s1 = p(1) + p(2), m1 = (p(1) + p(2)) / 2, m2 = mean(p), class(m2)
m3 = p(1) / 2 + p(2) / 2, class(m3)
q = uint8([201 101]); q(1) / 2 + q(2) / 2, mean(q)
r = uint8(5) - uint8(10)
w = whos('p'); w.bytes, pd = double(p); w = whos('pd'); w.bytes
12e6 * 3 / 1e6, 12e6 * 3 * 8 / 1e6
% 5 · single
a = single(0.1), b = double(a), sprintf('%.15g', b), sprintf('%.17g', b)
e = eps('single'), eps('single') == eps(single(1))
c = single(16777216) + 1, flintmax('single'), class(c)
d = a + 0.2; k = class(d), class(int8(1) + 2.5), int8(1) + 2.5
w = whos('a'); w.bytes
% 6 · Cancelación
x = 1e-8; cos(x) == 1, f1 = (1 - cos(x)) / x^2, f2 = 2 * sin(x/2)^2 / x^2, sprintf('%.17g', f2)
g1 = exp(1e-10) - 1, g2 = expm1(1e-10), sprintf('%.17g', g1), sprintf('%.17g', g2)
log1p(1e-10), log(1 + 1e-10)
n = 1e6; ad = 0; for k = 1:n, ad = ad + 1/k; end
at = 0; for k = n:-1:1, at = at + 1/k; end
% suma de Kahan: casi exacta, como referencia
ks = 0; kc = 0; for k = n:-1:1, yk = 1/k - kc; tk = ks + yk; kc = (tk - ks) - yk; ks = tk; end
sv = sum(1 ./ (1:n));
fprintf('%.17g\n%.17g\n%.17g\n%.17g\n', ad, at, sv, ks)
arm1 = abs(ad - ks), arm2 = abs(at - ks), arm3 = abs(sv - ks), arm1 / arm2
realmax, realmax * 2, realmin, realmin / 2 > 0, realmin / 2, eps(0)
-0 == 0, 1 / -0
% Ejercicios
0.1 * 3 == 0.3, sprintf('%.17g', 0.1 * 3), 0.25 * 3 == 0.75
sprintf('%.0f', flintmax + 1), flintmax + 1 == flintmax
p = uint8([250 240 230]); s3a = sum(p), class(s3a), s3b = (p(1) + p(2) + p(3)) / 3, s3m = mean(p), class(s3m)
int16(100) * 400, int16(100) * 400 / 400, int16(100) / 400, int16(100) / 400 * 400
x = single(1e8); x + 1 == x, eps(x)
a = 0.1 * 3 * 1e10; b = 3e9; sprintf('%.17g', a), a == b, abs(a - b) < 1e-12, isapprox(a, b), abs(a - b), eps(b)
realmax * 2 / 2, x = 1e-20; (1 + x) - 1
