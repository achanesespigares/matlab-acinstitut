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
% ¿y una función max.m en la ruta, o el script en la carpeta actual?
funcs = fullfile(base, "funcs"); mkdir(funcs);
writelines(["function r = max(x)", "r = -1;", "end"], fullfile(funcs, "max.m"))
addpath(funcs)
max([1 2])
rmpath(funcs)
antes = cd(guiones);
try, max([1 2]), catch e, e.identifier, e.message, end
cd(antes);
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
try, geo.area(2), catch e, e.identifier, e.message, end
addpath(raiz)
geo.area(2), campo.area(3, 4)
limpia23(which("geo.area"), base)
% import: en archivos que se escriben ahora (un import con nombre completo se resuelve al leer el archivo)
writelines(["function usaImport23()", "import geo.*", "perimetro(2)", "area(2)", "end"], fullfile(base, "usaImport23.m"))
addpath(base)
try, usaImport23(), catch e, e.message, end
% ejercicio 6: conv.kmAMillas
mkdir(fullfile(raiz, "+conv"));
writelines(["function m = kmAMillas(km)", "m = km / 1.609344;", "end"], fullfile(raiz, "+conv", "kmAMillas.m"))
try, conv.kmAMillas(42.195), catch e, e.message, end
rehash   % una carpeta + nueva en una carpeta que ya estaba en la ruta: MATLAB la ve al volver a leer la ruta
conv.kmAMillas(42.195)
writelines(["function importaUna23()", "import conv.kmAMillas", "kmAMillas(42.195)", "end"], fullfile(base, "importaUna23.m"))
try, importaUna23(), catch e, e.message, end
rmpath(raiz), rmpath(base)
% 6 · carpetas private
util = fullfile(base, "utilidades"); mkdir(fullfile(util, "private"));
writelines(["function y = principal(x)", "y = ayuda(x) + 1;", "end"], fullfile(util, "principal.m"))
writelines(["function y = ayuda(x)", "y = 10*x;", "end"], fullfile(util, "private", "ayuda.m"))
addpath(util)
try, principal(3), catch e, e.message, end
exist("ayuda")
try, ayuda(3), catch e, e.identifier, e.message, end
rmpath(util)
% 6 · paquetes (mpmcreate, mpmlist, mpmuninstall)
paq = fullfile(base, "Saludos"); mkdir(paq);
writelines(["function s = saluda(nombre)", "s = ""Hola, "" + nombre + ""."";", "end"], fullfile(paq, "saluda.m"))
try
    pkg = mpmcreate("Saludos", paq, Version="1.0.0");
    class(pkg)
    string(pkg.Name), string(pkg.Version), pkg.Installed
    isfile(fullfile(paq, "resources", "mpackage.json"))
    json = fileread(fullfile(paq, "resources", "mpackage.json"));
    disp(regexprep(json, '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', 'UUID'))
    saluda("Ana")
    limpia23(which("saluda"), base)
    l = mpmlist;
    any([l.Name] == "Saludos")
    mpmuninstall("Saludos", Prompt=false);
    exist("saluda")
    isfolder(paq)
catch e
    e.identifier, limpia23(e.message, base)
end
% 6 · proyectos: un matlab.toml escrito a mano
proy = fullfile(base, "Mirar"); mkdir(fullfile(proy, "src"));
writelines(["function y = triple(x)", "y = 3*x;", "end"], fullfile(proy, "src", "triple.m"))
writelines(["name = ""Mirar""", "", "[folders]", "path = [""src""]"], fullfile(proy, "matlab.toml"))
exist("triple")
try
    pr = openProject(proy);
    class(pr)
    string(pr.Name)
    triple(5)
    close(pr)
    exist("triple")
catch e
    e.identifier, limpia23(e.message, base)
end
rmdir(base, "s");

function r = limpia23(t, base)
% las rutas, sin lo que cambia de una máquina a otra
r = strrep(string(t), base, "BASE");
r = strrep(r, matlabroot, "MATLABROOT");
end
function evalc23(orden, base)
disp(limpia23(evalc(orden), base))
end
