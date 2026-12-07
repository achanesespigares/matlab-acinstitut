fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
plot(t, x)
xlabel("t (s)")
