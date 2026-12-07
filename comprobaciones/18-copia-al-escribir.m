% Capítulo 18 · Copia al escribir: cada dato del texto, comprobado.
% Las líneas que empiezan por «~» son tiempos: cambian en cada ejecución, y coincide.py no las compara.
close all force
a = [10 20 30 40]; b = a; c = a; b(2) = 0; a, b, c
notas = [4 7 5.5 9]; m = media(notas), nuevas = aprueba(notas), notas
x = [1 2 3]; y = x; x = x * 2; y, x
s.nombre = "Ana"; s.notas = [7 5 9]; t = s; t.notas(2) = 10; s.notas, t.notas
a = [1 2 3]; a = escala(a)
% Tiempos
[tA, t1, t2] = mideEscritura(1e7);
fprintf('~ 80 MB: b = a %.3g ms, b(1) = 0 %.3g ms, b(2) = 0 %.3g ms\n', 1000 * [tA t1 t2])
[tl, te] = mideFunciones(1e7);
fprintf('~ función que lee %.3g ms, que escribe %.3g ms\n', 1000 * [tl te])
[ts, tu] = mideEstructura(1e7);
fprintf('~ estructura con dos campos de 80 MB: t.a(1) = 0 %.3g ms; un vector de 80 MB: %.3g ms\n', 1000 * [ts tu])
[tsit, tnue, psit, pnue] = mideSitio(1e7);
fprintf('~ x = x .* 1.1: a = escala(a) %.3g ms, b = escala(a) %.3g ms\n', 1000 * [tsit tnue])
fprintf('~ x(1) = 0: a = pon(a) %.3g ms, b = pon(a) %.3g ms\n', 1000 * [psit pnue])
% lo que no depende de la máquina (márgenes muy grandes)
tA < t1 / 10, t2 < t1 / 10, tl < te / 10
% Ejercicios
u = [5 6 7]; w = u; w(1) = 0; u
p = [1 2]; q = p; p = [p 3]; q, p
r = ones(1, 3); r2 = rellena(r), r
e1 = {[1 2], "x"}; e2 = e1; e2{1}(1) = 9; e1{1}, e2{1}

function m = media(v)
    m = sum(v) / numel(v);
end
function v = aprueba(v)
    v(v < 5) = 5;
end
function x = escala(x)
    x = x .* 1.1;
end
function x = pon(x)
    x(1) = 0;
end
function v = rellena(v)
    v(:) = 2;
end
function s = lee(v)
    s = v(1);
end
function escribe(v)
    v(1) = 0; %#ok<NASGU>
end
function [tA, t1, t2] = mideEscritura(n)
    r = zeros(5, 3);
    for k = 1:5
        a = rand(1, n);
        tic; b = a; r(k, 1) = toc;
        tic; b(1) = 0; r(k, 2) = toc;
        tic; b(2) = 0; r(k, 3) = toc;
        clear b
    end
    m = median(r); tA = m(1); t1 = m(2); t2 = m(3);
end
function [tl, te] = mideFunciones(n)
    r = zeros(5, 2);
    for k = 1:5
        v = rand(1, n);
        tic; lee(v); r(k, 1) = toc;
        tic; escribe(v); r(k, 2) = toc;
    end
    m = median(r); tl = m(1); te = m(2);
end
function [ts, tu] = mideEstructura(n)
    r = zeros(5, 2);
    for k = 1:5
        s.a = rand(1, n); s.b = rand(1, n);
        t = s;
        tic; t.a(1) = 0; r(k, 1) = toc;
        u = s.b;
        tic; u(1) = 0; r(k, 2) = toc;
        clear t u
    end
    m = median(r); ts = m(1); tu = m(2);
end
function [tsit, tnue, psit, pnue] = mideSitio(n)
    r = zeros(5, 4);
    for k = 1:5
        a = rand(1, n);
        tic; a = escala(a); r(k, 1) = toc;
        tic; b = escala(a); r(k, 2) = toc; clear b
        tic; a = pon(a); r(k, 3) = toc;
        tic; b = pon(a); r(k, 4) = toc; clear b
    end
    m = median(r); tsit = m(1); tnue = m(2); psit = m(3); pnue = m(4);
end
