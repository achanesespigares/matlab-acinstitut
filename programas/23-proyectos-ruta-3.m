carpeta = fullfile(tempdir, "mirar23");
mkdir(carpeta);
writelines(["function y = doble(x)", "y = 2*x;", "end"], fullfile(carpeta, "doble.m"))
antes = exist("doble")
addpath(carpeta)
ahora = exist("doble")
d = doble(21)
rmpath(carpeta)
despues = exist("doble")
rmdir(carpeta, "s")
