k = 0.1;
dt = 1;
T = 90;
for n = 1:10
    T = T + dt * (-k * (T - 20));
end
exacta = 20 + 70 * exp(-k * 10)
