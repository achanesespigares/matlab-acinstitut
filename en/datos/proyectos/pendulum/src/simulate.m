function [t, x, u] = simulate(x0, K, p, T, dt, disturbance)
% SIMULATE  The pendulum for T seconds, with the controller K deciding every dt seconds.
%   Every dt: the state is measured, the PID decides the torque, and the pendulum moves with that torque
%   (and with the disturbance, a constant torque from outside) until the next measurement.
arguments
    x0 (1,2) double
    K struct
    p struct
    T (1,1) double {mustBePositive}
    dt (1,1) double {mustBePositive}
    disturbance (1,1) double = 0
end
n = round(T / dt);
t = (0:n)' * dt;
x = zeros(n + 1, 2);
u = zeros(n, 1);
x(1, :) = x0;
integral = 0;
for k = 1:n
    [u(k), integral] = pid(x(k, 1), x(k, 2), integral, K, dt, p.umax);
    [~, xs] = ode45(@(~, y) dynamics(y, u(k) + disturbance, p), [0 dt], x(k, :)');
    x(k + 1, :) = xs(end, :);
end
end
