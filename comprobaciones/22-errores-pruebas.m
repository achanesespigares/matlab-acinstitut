% Capítulo 22 · Errores y pruebas: cada dato del texto, comprobado.
close all force
% 1 · try/catch
v = [3 5 7];
try, x = v(5); catch e, class(e), e.identifier, e.message, end
exist('x', 'var')
% 2 · error propio
r1 = raiz22(9)
try, r2 = raiz22(-4); catch e, e.identifier, e.message, end
exist('r2', 'var')
% 3 · catch selectivo
datos = {"7", "x", 4}; total = 0;
for k = 1:numel(datos)
    try
        total = total + numero22(datos{k});
    catch e
        if strcmp(e.identifier, "numero:noEsNumero"), fprintf("Salto el dato %d: %s\n", k, e.message), else, rethrow(e), end
    end
end
total
% 4 · assert
media = @(v) sum(v) / numel(v);
assert(media([2 4 6]) == 4), assert(abs(media([0.1 0.2 0.3]) - 0.2) < 1e-12)
media([0.1 0.2 0.3]) == 0.2
m = media([])
try, assert(m == 0, "media([]) da %g, no 0", m), catch e, e.identifier, e.message, end
try, assert(m == 0), catch e, e.identifier, end
% 5 · pruebas en un script
carpeta = tempname; mkdir(carpeta); antes = cd(carpeta);
fid = fopen('mediaTest.m', 'w');
fprintf(fid, '%s\n', 'media = @(v) sum(v) / numel(v);', '', '%% Enteros', 'assert(media([2 4 6]) == 4)', '', ...
    '%% Decimales con tolerancia', 'assert(abs(media([0.1 0.2 0.3]) - 0.2) < 1e-12)', '', ...
    '%% Un solo valor', 'assert(media(7) == 7)', '', '%% Sin datos', 'assert(media([]) == 0)');
fclose(fid);
salida = evalc('r = runtests("mediaTest");');
muestra22(salida, carpeta)
numel(r), nnz([r.Passed]), nnz([r.Failed]), string({r.Name})', string({r([r.Failed]).Name})
class(r)
% 6 · pruebas con una clase (las dos clases están en clases/)
Estadistica.media([2 4 6])
try, Estadistica.media([]), catch e, e.identifier, e.message, end
salida = evalc('r6 = runtests("EstadisticaTest");');
muestra22(salida, carpeta)
string({r6.Name})', [r6.Passed]
% ejercicio 7: dos métodos más
fid = fopen('EjercicioTest.m', 'w');
fprintf(fid, '%s\n', 'classdef EjercicioTest < matlab.unittest.TestCase', 'methods (Test)', ...
    'function unNumero(prueba)', 'prueba.verifyEqual(Estadistica.media(7), 7)', 'end', ...
    'function mal(prueba)', 'prueba.verifyEqual(Estadistica.media([1 2]), 1)', 'end', 'end', 'end');
fclose(fid);
salida = evalc('r7 = runtests("EjercicioTest");');
muestra22(salida, carpeta)
string({r7.Name})', [r7.Passed]
contains(salida, 'Actual Value'), contains(salida, '1.5'), contains(salida, 'Expected Value')
lin = regexp(salida, '(Actual Value|Expected Value):\s*\n\s*([^\n]*)', 'tokens'); for i = 1:numel(lin), fprintf('%s: %s\n', lin{i}{1}, strtrim(lin{i}{2})), end
cd(antes); rmdir(carpeta, 's');
% ejercicios
try, x = 1 + 1, catch, disp("Error"), end
try, [1 2] * [3 4], catch e, e.identifier, end
try, undefinedFunction(3), catch e, e.identifier, end
try, ones(2, 3) + ones(3, 2), catch e, e.identifier, end
pideEdad22(40)
try, pideEdad22(200), catch e, e.identifier, e.message, end
mean([])
0.1 + 0.2 == 0.3, abs(0.1 + 0.2 - 0.3) < 1e-12, isapprox(0.1 + 0.2, 0.3)
% onCleanup: se ejecuta al salir de la función, aunque sea con un error
try, conLimpieza22(), catch e, e.message, end

function r = raiz22(x)
    if x < 0
        error("raiz:negativo", "No hay raíz real de %g.", x)
    end
    r = sqrt(x);
end
function n = numero22(d)
    if isnumeric(d)
        n = d;
    else
        n = str2double(d);
        if isnan(n)
            error("numero:noEsNumero", "'%s' no es un número.", d)
        end
    end
end
function edad = pideEdad22(n)
    if n < 0 || n > 130
        error("pideEdad:fueraDeRango", "La edad %g está fuera de [0, 130].", n)
    end
    edad = n;
end
function conLimpieza22()
    limpieza = onCleanup(@() disp("onCleanup: limpio al salir"));
    error("prueba:fallo", "Falla a mitad")
end
function muestra22(salida, carpeta)
    % lo que escribe runtests, sin lo que cambia en cada ejecución (la carpeta temporal, los tiempos)
    salida = regexprep(salida, '<a [^>]*>|</a>|</?strong>', '');
    salida = strrep(salida, carpeta, 'CARPETA');
    salida = regexprep(salida, '[\d.]+ seconds', 'N seconds');
    salida = regexprep(salida, '\(line \d+\)', '(line N)');
    disp(salida)
end
