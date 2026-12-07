% Capítulo 25 · Rendimiento y paralelismo: cada dato del texto, comprobado.
% Las líneas que empiezan por «~» son tiempos de una máquina de GitHub: cambian en cada ejecución.
rng(25)
% 1 · contar comparaciones: el doble bucle hace n(n-1)/2
n = 6; n*(n-1)/2
n = 1000; n*(n-1)/2
% 1 · y medido: doble bucle frente a sort con n = 5000
v = randi(1e9, 1, 5000);
t1 = timeit(@() repetidosBucle25(v)); t2 = timeit(@() any(diff(sort(v)) == 0));
repetidosBucle25(v) == any(diff(sort(v)) == 0)
fprintf("~ doble bucle %.1f ms, sort %.3f ms, %.0f veces\n", 1e3*t1, 1e3*t2, t1/t2)
% 2 · sacar del bucle lo que no cambia
x = [2 4 4 4 5 5 7 9];
mean(x), sum((x - mean(x)).^2), sqrt(sum((x - mean(x)).^2) / numel(x)), std(x, 1)
y = rand(1, 2e4);
t1 = timeit(@() desvDentro25(y)); t2 = timeit(@() desvFuera25(y));
abs(desvDentro25(y) - desvFuera25(y)) < 1e-12
fprintf("~ mean dentro del bucle %.1f ms, fuera %.3f ms\n", 1e3*t1, 1e3*t2)
% 3 · Amdahl
p = 0.9; nucleos = [1 2 4 8 16 64 1024];
acel = 1 ./ ((1 - p) + p ./ nucleos)
limite = 1 / (1 - p)
1 / ((1 - 0.5) + 0.5 / 4), 1 / (1 - 0.5)
% 4 · medir: tic/toc y timeit
A = rand(300);
tic; B = A * A; t = toc;
fprintf("~ tic/toc de A*A: %.2f ms; timeit: %.2f ms\n", 1e3*t, 1e3*timeit(@() A * A))
% la primera llamada a una función cuesta más (MATLAB la lee y la prepara)
clear desvFuera25
tic; desvFuera25(y); t1 = toc; tic; desvFuera25(y); t2 = toc;
fprintf("~ primera llamada %.3f ms, segunda %.3f ms\n", 1e3*t1, 1e3*t2)
% 4 · el perfilador: cuántas veces se llama cada función (eso no cambia) y dónde se va el tiempo
profile clear
profile on
informe25(y);
profile off
info = profile("info");
nombres = string({info.FunctionTable.FunctionName});
llamadas = [info.FunctionTable.NumCalls];
tiempos = [info.FunctionTable.TotalTime];
mias = contains(nombres, ">") & endsWith(nombres, "25");
nombresMias = regexprep(nombres(mias), "^.*>", "")
llamadas(mias)
[~, i] = max(tiempos .* mias); fprintf("la más lenta: %s\n", regexprep(nombres(i), "^.*>", ""))
fprintf("~ %s\n", join(compose("%s %.1f ms", regexprep(nombres(mias), "^.*>", "")', 1e3*tiempos(mias)'), ", "))
% 5 · los núcleos que ya usas (en GitHub, MATLAB empieza con -singleCompThread)
maxNumCompThreads
M = rand(2000);
t1 = timeit(@() M * M);
antes = maxNumCompThreads("automatic");
hilos = maxNumCompThreads;
t2 = timeit(@() M * M);
s = rand(1, 1e6); t3 = timeit(@() bucleEscalar25(s));
maxNumCompThreads(1);
t4 = timeit(@() bucleEscalar25(s));
fprintf("~ %d hilos disponibles; M*M con 1 hilo %.0f ms, con %d hilos %.0f ms; bucle escalar %.1f ms y %.1f ms\n", hilos, 1e3*t1, hilos, 1e3*t2, 1e3*t3, 1e3*t4)
maxNumCompThreads
% 6 · paralelismo en MATLAB base
license("test", "Distrib_Computing_Toolbox"), isempty(ver("parallel"))
pool = backgroundPool;
class(pool), pool.NumWorkers
f = parfeval(pool, @magic, 1, 3);
class(f)
r = fetchOutputs(f)
f.State
f2 = parfeval(pool, @sum, 1, 1:100);
wait(f2); f2.State, fetchOutputs(f2)
% parfor sin la toolbox: en serie, en el orden que quiera
ordenParfor25()
c = zeros(1, 6);
parfor k = 1:6
    c(k) = k^2;
end
c
% ejercicio 7: un parfor que depende de la vuelta anterior (en un archivo aparte: MATLAB lo revisa al leerlo)
carpeta = tempname; mkdir(carpeta);
writelines(["function s = dependiente25()", "s = zeros(1, 10); s(1) = 1;", "parfor k = 2:10", "    s(k) = 2*s(k-1) + 1;", "end", "end"], fullfile(carpeta, "dependiente25.m"))
addpath(carpeta)
try, dependiente25(), catch e, e.identifier, e.message, end
rmpath(carpeta); rmdir(carpeta, "s");
2.^(1:10) - 1

function hay = repetidosBucle25(v)
hay = false;
for i = 1:numel(v)
    for j = i+1:numel(v)
        if v(i) == v(j), hay = true; end
    end
end
end
function d = desvDentro25(x)
suma = 0;
for k = 1:numel(x)
    m = mean(x);
    suma = suma + (x(k) - m)^2;
end
d = sqrt(suma / numel(x));
end
function d = desvFuera25(x)
m = mean(x);
suma = 0;
for k = 1:numel(x)
    suma = suma + (x(k) - m)^2;
end
d = sqrt(suma / numel(x));
end
function r = informe25(y)
a = limpia25(y); b = ordena25(a); r = resume25(b);
end
function a = limpia25(y)
a = y(y > 0.01);
end
function b = ordena25(a)
b = a;
for k = 1:30, b = sort(b, "descend"); b = sort(b); end
end
function r = resume25(b)
r = [min(b) mean(b) max(b)];
end
function s = bucleEscalar25(v)
s = 0;
for k = 1:numel(v), s = s + v(k)^2; end
end
function ordenParfor25()
parfor k = 1:6
    fprintf("vuelta %d\n", k)
end
end
