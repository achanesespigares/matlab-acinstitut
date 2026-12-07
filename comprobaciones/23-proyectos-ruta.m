% Capítulo 23 · Proyectos, paquetes y la ruta: cada dato del texto, comprobado.
% (las rutas de las carpetas temporales y de MATLAB se escriben como BASE y MATLABROOT)
base = tempname; mkdir(base);
% 1 · una variable tapa una función
max = 3;
a = max(1)
try, m = max([4 9 2]); catch e, e.identifier, e.message, end
clear max
m = max([4 9 2])
% ejercicio 1: una variable llamada sum
sum = 10;
s = sum(1)
try, sum([1 2 3]), catch e, e.identifier, e.message, end
clear sum
sum([1 2 3])
% 3 · exist y la ruta (y ejercicio 2)
tempdir
x = 1;
exist("x"), exist("pi"), exist("sum"), exist("mean"), exist("noExisteNada")
clear x
startsWith(which("sum"), "built-in")
fprintf("~ la ruta tiene %d carpetas\n", numel(strsplit(path, pathsep)))
% 4 · un archivo con nombre prestado
carpeta = fullfile(base, "prestado23"); mkdir(carpeta);
writelines(["function r = mean(x)", "r = max(x);", "end"], fullfile(carpeta, "mean.m"))
addpath(carpeta)
p = strsplit(path, pathsep); limpia23(p{1}, base)
mean([1 2 9])
limpia23(which("mean", "-all"), base)
evalc23('which mean -all', base)
rmpath(carpeta)
mean([1 2 9])
% ejercicio 5: al final de la ruta, y como carpeta actual
addpath(carpeta, "-end")
mean([1 2 9])
rmpath(carpeta)
antes = cd(carpeta);
mean([1 2 9])
cd(antes);
mean([1 2 9])
% ejercicio 3: cuadrado
mias = fullfile(base, "mias"); mkdir(mias);
writelines(["function y = cuadrado(x)", "y = x^2;", "end"], fullfile(mias, "cuadrado.m"))
exist("cuadrado"), addpath(mias), exist("cuadrado"), cuadrado(7), rmpath(mias), exist("cuadrado")
% ejercicio 4: un script llamado max.m
guiones = fullfile(base, "guiones"); mkdir(guiones);
writelines('disp("Soy un script")', fullfile(guiones, "max.m"))
addpath(guiones)
try, max([1 2]), catch e, e.identifier, e.message, end
rmpath(guiones)
max([1 2])
% 5 · espacios de nombres
raiz = fullfile(base, "mis_cosas");
mkdir(fullfile(raiz, "+geo")); mkdir(fullfile(raiz, "+campo"));
writelines(["function a = area(r)", "a = pi*r^2;", "end"], fullfile(raiz, "+geo", "area.m"))
writelines(["function p = perimetro(r)", "p = 2*pi*r;", "end"], fullfile(raiz, "+geo", "perimetro.m"))
writelines(["function a = area(largo, ancho)", "a = largo*ancho;", "end"], fullfile(raiz, "+campo", "area.m"))
% la carpeta + no va en la ruta: ¿qué pasa si se añade?
lastwarn('');
try, addpath(fullfile(raiz, "+geo")), catch e, e.identifier, limpia23(e.message, base), end
[aviso, idaviso] = lastwarn; limpia23(aviso, base), idaviso
geo.area(2)
addpath(raiz)
geo.area(2), campo.area(3, 4)
limpia23(which("geo.area"), base)
% import: en archivos que se escriben ahora (un import con nombre completo se resuelve al leer el archivo)
writelines(["
