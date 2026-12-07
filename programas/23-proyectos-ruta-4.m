carpeta = fullfile(tempdir, "prestado23");
mkdir(carpeta);
writelines(["function r = mean(x)", "r = max(x);", "end"], fullfile(carpeta, "mean.m"))
v = [1 2 9];
a = mean(v)
addpath(carpeta)
b = mean(v)
mia = contains(which("mean"), "prestado23")
rmpath(carpeta)
c = mean(v)
rmdir(carpeta, "s")
