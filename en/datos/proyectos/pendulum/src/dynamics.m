function dx = dynamics(x, u, p)
% DYNAMICS  How the state x = [theta; omega] of the pendulum changes with a torque u at the pivot.
%   theta is the angle from the vertical pointing up (0 = standing), in radians;
%   omega, its angular velocity, in rad/s.
theta = x(1);
omega = x(2);
acc = (p.g / p.L) * sin(theta) - p.b / (p.m * p.L^2) * omega + u / (p.m * p.L^2);
dx = [omega; acc];
end
