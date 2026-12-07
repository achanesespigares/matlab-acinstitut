% Capítulo 16 · Datos, señales y Fourier: cada dato del texto, comprobado.
close all force
fs = 100; t = (0:99) / fs; x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
t([1 2 end])
X = fft(x); A = 2 * abs(X(1:50)) / 100; f = 0:49;
fprintf('%.6f %.6f\n', A(6), A(13)), [~, k] = maxk(A, 2); f(k)
orden_resto = floor(log10(max(A(setdiff(1:50, [6 13])))))
size(X), class(X), isreal(X)
rng(1); y = x + randn(size(t)); Y = fft(y); B = 2 * abs(Y(1:50)) / 100;
fprintf('%.4f %.4f\n', B(6), B(13)), [~, orden] = sort(B, 'descend'); f(orden(1:5))
std(y - x)
rng(2); t2 = linspace(0, 10, 200); y2 = sin(t2) + 0.3 * randn(size(t2)); s = movmean(y2, 15);
fprintf('%.4f %.4f\n', std(y2 - sin(t2)), std(s - sin(t2)))
movmean([1 2 3 4 5], 3)
h = [0 1 2 3 4 5]; T = [12.1 15.3 17.0 17.2 15.9 12.8]; p = polyfit(h, T, 2)
fprintf('%.4f %.4f %.4f\n', p), hora = -p(2) / (2 * p(1)), polyval(p, hora)
xi = 0:4; yi = [0 2 1 3 2]; v = interp1(xi, yi, 2.5), interp1(xi, yi, 2.5, "spline")
interp1(xi, yi, 5), interp1(xi, yi, 5, "linear", "extrap")
f7 = @(t, y) [y(2); -9.81 * sin(y(1))]; [t7, Y7] = ode45(f7, (0:1199) / 20, [2.5; 0]);
n = numel(t7), A7 = 2 * abs(fft(Y7(:, 1))) / n; fr = (0:n-1) * 20 / n;
[~, k7] = max(A7(2:n/2)); frecuencia = fr(k7 + 1), periodo = 1 / frecuencia
fprintf('%.4f %.4f\n', A7(k7 + 1), max(A7(3*k7-1 : 3*k7+3)))
[~, k3] = max(A7(3*k7-1 : 3*k7+3)); fr(3*k7 - 2 + k3)
o = odeset("RelTol", 1e-10, "AbsTol", 1e-10); [t8, Y8] = ode45(f7, (0:1199) / 20, [2.5; 0], o);
A8 = 2 * abs(fft(Y8(:, 1))) / 1200; [~, k8] = max(A8(2:600)); fino = fr(k8 + 1), 1 / fino, A8(k8 + 1)
[m8, j8] = max(A8(50:60)); fr(49 + j8), m8, 3 * 0.3034
4 * sqrt(1 / 9.81) * ellipke(sin(2.5 / 2)^2), 1 / ans
% Ejercicios
fs = 50; t1 = (0:49) / fs; a1 = 2 * abs(fft(3 * cos(2*pi*7*t1))) / 50; [m1, k1] = max(a1(1:25)); k1 - 1, m1
t3 = (0:9) / 10; a3 = 2 * abs(fft(sin(2*pi*9*t3))) / 10; [m3, k3] = max(a3(1:5)); k3 - 1, m3
max(abs(sin(2*pi*9*t3) + sin(2*pi*1*t3)))
ta = [0 1 2 3]; ya = [1.1 2.9 5.2 6.8]; polyfit(ta, ya, 1), ([ones(4, 1) ta'] \ ya')'
e6 = max(abs(ifft(fft(x)) - x)), orden_e6 = floor(log10(e6)), isreal(ifft(fft(x)))
X = fft(x); X([13 89]) = 0; limpia = ifft(X); e7 = max(abs(limpia - sin(2*pi*5*t))), orden_e7 = floor(log10(e7))
q = [ones(1, 50), -ones(1, 50)]; aq = 2 * abs(fft(q)) / 100; fprintf('%.4f ', aq(2:8)), fprintf('\n'), max(aq(3:2:51))
fprintf('%.4f ', 4 ./ (pi * [1 3 5])), fprintf('\n')
