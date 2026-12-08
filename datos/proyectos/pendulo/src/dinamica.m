function dx = dinamica(x, u, p)
% DINAMICA  Cómo cambia el estado x = [theta; omega] del péndulo con un par u en el eje.
%   theta es el ángulo desde la vertical hacia arriba (0 = de pie), en radianes;
%   omega, su velocidad angular, en rad/s.
theta = x(1);
omega = x(2);
alfa = (p.g / p.L) * sin(theta) - p.b / (p.m * p.L^2) * omega + u / (p.m * p.L^2);
dx = [omega; alfa];
end
