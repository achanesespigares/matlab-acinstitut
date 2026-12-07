h = [0 1 2 3 4 5];
T = [12.1 15.3 17.0 17.2 15.9 12.8];
p = polyfit(h, T, 2)
hh = linspace(0, 5, 100);
plot(h, T, "o")
hold on
plot(hh, polyval(p, hh))
hora = -p(2) / (2 * p(1))
