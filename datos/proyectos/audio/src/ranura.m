function [b, a] = ranura(f0, fs, r)
% RANURA  Coeficientes de un filtro que quita la frecuencia f0 (Hz) y deja pasar las demás.
%   r, entre 0 y 1, dice lo estrecha que es la ranura: cuanto más cerca de 1, más estrecha.
arguments
    f0 (1,1) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    r (1,1) double {mustBeInRange(r, 0, 1, "exclude-upper")} = 0.99
end
w0 = 2*pi*f0/fs;
b = [1, -2*cos(w0), 1];
a = [1, -2*r*cos(w0), r^2];
end
