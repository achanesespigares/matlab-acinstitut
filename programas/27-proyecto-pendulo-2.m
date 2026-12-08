p = parametros();
x = [0.1; 0];
dt = 0.01;
Kp = 40;
for k = 1:5
    u = -Kp * x(1);
    [~, xs] = ode45(@(t, y) dinamica(y, u, p), [0 dt], x);
    x = xs(end, :)';
end
x
