t = [0; 1; 2; 3];
y = [1.1; 2.9; 5.2; 6.8];
c = [ones(4, 1) t] \ y;
plot(t, y, "o")
hold on
plot(t, c(1) + c(2) * t)
