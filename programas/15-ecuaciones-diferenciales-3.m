f = @(t, y) [y(2); -y(1)];
[t, Y] = ode45(f, [0 4*pi], [1; 0]);
plot(t, Y(:, 1), t, Y(:, 2), "--")
legend("posición", "velocidad")
fin = Y(end, :)
