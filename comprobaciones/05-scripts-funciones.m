% Capítulo 5 · Scripts y funciones: cada dato del texto, comprobado.
notas = [7 5 9 8];
m = media(notas)
total = 100;
d = duplica(3)
total
temps = [14 19 11 23 17];
[alto, bajo] = extremos(temps)
solo = extremos(temps)
[valor, donde] = max(temps)
[~, donde2] = max(temps)
% nargout en cada llamada
[p1, p2] = cuantas();
q1 = cuantas();
cuantas();
texto = califica(9.5)
texto = califica(4)
notas2 = [4 6 8];
nuevas = sube(notas2)
notas2
% una salida sin valor
try, t = sin_salida(1), catch e, disp(e.identifier), disp(e.message), end
% un argumento que falta
try, d2 = duplica(), catch e, disp(e.identifier), disp(e.message), end
try, m2 = media(), catch e, disp(e.identifier), disp(e.message), disp(e.stack(1).name), disp(e.stack(1).line), end
% arguments
a = area(3, 2)
b = area(4)
try, c = area(-1, 2), catch e, disp(e.identifier), disp(e.message), end
try, c = area(2, 0), catch e, disp(e.identifier), disp(e.message), end
try, c = area([1 2]), catch e, disp(e.identifier), disp(e.message), end
% la ayuda y el nombre del archivo
carpeta = tempname; mkdir(carpeta); addpath(carpeta);
fid = fopen(fullfile(carpeta, 'cubo.m'), 'w');
fprintf(fid, 'function v = cubo(x)\n%% CUBO  El cubo de un número.\n%%   v = cubo(x) devuelve x elevado a 3.\n    v = x^3;\nend\n');
fclose(fid);
fid = fopen(fullfile(carpeta, 'distinto.m'), 'w');
fprintf(fid, 'function y = otro_nombre(x)\n    y = 10 * x;\nend\n');
fclose(fid);
rehash
cubo(2)
help cubo
distinto(2)
try, otro_nombre(2), catch e, disp(e.identifier), end
rmpath(carpeta);
% ejercicios
fahrenheit(100), fahrenheit(37)
y = triple(5)
[s, p] = sumaprod([2 3 4])
s = sumaprod([2 3 4])
espar(7), espar(8), class(espar(7))
saludo1(), saludo1('Ana'), saludo2(), saludo2('Ana')

function m = media(v)
    total = sum(v);
    m = total / numel(v);
end
function r = duplica(x)
    total = 2 * x;
    r = total;
end
function [alto, bajo] = extremos(v)
    alto = max(v);
    bajo = min(v);
end
function [a, b] = cuantas()
    fprintf('nargout = %d\n', nargout)
    a = 1; b = 2;
end
function t = califica(n)
    if n >= 9
        t = 'excelente';
        return
    end
    if n >= 5
        t = 'aprobado';
    else
        t = 'suspenso';
    end
end
function v = sube(v)
    v = v + 1;
end
function t = sin_salida(n)
    if n > 5
        t = 1;
    end
end
function A = area(base, altura)
    arguments
        base (1,1) double {mustBePositive}
        altura (1,1) double {mustBePositive} = base
    end
    A = base * altura;
end
function f = fahrenheit(c)
    f = 9/5 * c + 32;
end
function x = triple(x)
    x = 3 * x;
end
function [s, p] = sumaprod(v)
    s = sum(v);
    p = prod(v);
end
function r = espar(n)
    r = mod(n, 2) == 0;
end
function saludo1(nombre)
    if nargin < 1
        nombre = 'mundo';
    end
    fprintf('Hola, %s\n', nombre)
end
function saludo2(nombre)
    arguments
        nombre = 'mundo'
    end
    fprintf('Hola, %s\n', nombre)
end
