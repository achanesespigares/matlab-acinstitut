x = linspace(0, 2*pi, 100);
plot(x, sin(x), "LineWidth", 2)
hold on
plot(x, cos(x), "--")
title("Seno y coseno")
xlabel("x (radianes)")
ylabel("valor")
legend("sin(x)", "cos(x)")
grid on
