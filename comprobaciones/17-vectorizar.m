% Capítulo 17 · Vectorizar: cada dato del texto, comprobado.
% Las líneas que empiezan por «~» son tiempos: cambian en cada ejecución, y coincide.py no las compara.
close all force
precios = [12 8.5 20 3]; total = 0; for k = 1:numel(precios), total = total + precios(k) * 1.21; end
total2 = sum(precios * 1.21); fprintf('%.17g %.17g\n', total, total2), isequal(total, total2)
notas = [4 7 5.5 9 3 6]; sum(notas >= 5), mean(notas(notas >= 5))
movs = [100 -30 -20 50 -10]; cumsum(movs), diff(cumsum(movs))
(1:5).^2
x = [0 3 6]; y = [0; 4]; D2 = sqrt(x.^2 + y.^2)
D = zeros(2, 3); for i = 1:2, for j = 1:3, D(i, j) = sqrt(x(j)^2 + y(i)^2); end, end, isequal(D, D2)
r = 3.7; xl = zeros(1, 6); xl(1) = 0.2; for k = 1:5, xl(k + 1) = r * xl(k) * (1 - xl(k)); end, xl
% Tiempos (sección 6)
rng(0); v = rand(1, 1e6); n = 1e5;
t1b = timeit(@() sumaBucle(v)); t1v = timeit(@() sum(v));
t2b = timeit(@() cuentaBucle(v)); t2v = timeit(@() sum(v > 0.5));
t3c = timeit(@() crece(n)); t3r = timeit(@() reserva(n)); t3v = timeit(@() (1:n).^2);
t4a = timeit(@() arrayfun(@(z) z^2, v)); t4v = timeit(@() v.^2);
fprintf('~ suma: bucle %.3g s, sum %.3g s, %.1f veces\n', t1b, t1v, t1b / t1v)
fprintf('~ cuenta: bucle %.3g s, máscara %.3g s, %.1f veces\n', t2b, t2v, t2b / t2v)
fprintf('~ cuadrados: crece %.3g s, reserva %.3g s, vector %.3g s, %.1f y %.1f veces\n', t3c, t3r, t3v, t3c / t3v, t3r / t3v)
fprintf('~ arrayfun %.3g s, v.^2 %.3g s, %.1f veces\n', t4a, t4v, t4a / t4v)
% lo que no depende de la máquina
t1b > t1v, t3c > t3r, t4a > t4v
isequal(crece(n), reserva(n), (1:n).^2)
dsum = abs(sumaBucle(v) - sum(v)); dsum > 0, orden_dsum = floor(log10(dsum)), sum(v)
% Ejercicios
x = 0:4; 3*x.^2 + 1
v6 = [3 -1 4 -1 -5 9]; sum(v6 < 0), mean(v6(v6 > 0))
cumprod(1:6), factorial(1:6)
p = [1 4 9]; abs(p - p')
x = [1 2 3]; try, x ^ 2, catch e, disp(e.identifier), disp(e.message), end, x .^ 2
v7 = [2 5 1 8 3 9]; find(v7 > 4, 1)
v8 = [3 6 9 12 15]; (v8(1:end-2) + v8(2:end-1) + v8(3:end)) / 3, movmean(v8, 3)

function s = sumaBucle(v)
    s = 0;
    for k = 1:numel(v)
        s = s + v(k);
    end
end
function c = cuentaBucle(v)
    c = 0;
    for k = 1:numel(v)
        if v(k) > 0.5
            c = c + 1;
        end
    end
end
function y = crece(n)
    y = [];
    for k = 1:n
        y(end + 1) = k^2; %#ok<AGROW>
    end
end
function y = reserva(n)
    y = zeros(1, n);
    for k = 1:n
        y(k) = k^2;
    end
end
