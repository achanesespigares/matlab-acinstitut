[x, fs] = audioread("datos/grabacion.wav");
n = numel(x)
duracion = n / fs
pico = max(abs(x))
t = (0:n-1) / fs;
plot(t, x)
xlabel("tiempo (s)")
