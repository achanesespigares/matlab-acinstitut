function [t, x, u] = simula(x0, K, p, T, dt, perturbacion)
% SIMULA  El péndulo durante T segundos, con el controlador K decidiendo cada dt segundos.
%   Cada dt: se mide el estado, el PID decide el par, y el péndulo se mueve con ese par
%   (y con la perturbación, un par constante de fuera) hasta la siguiente medida.
arguments
    x0 (1,2) double
    K struct
    p struct
    T (1,1) double {mustBePositive}
    dt (1,1) double {mustBePositive}
    perturbacion (1,1) double = 0
end
n = round(T / dt);
t = (0:n)' * dt;
x = zeros(n + 1, 2);
u = zeros(n, 1);
x(1, :) = x0;
integral = 0;
for k = 1:n
    [u(k), integral] = pid(x(k, 1), x(k, 2), integral, K, dt, p.umax);
    [~, xs] = ode45(@(~, y) dinamica(y, u(k) + perturbacion, p), [0 dt], x(k, :)');
    x(k + 1, :) = xs(end, :);
end
end
