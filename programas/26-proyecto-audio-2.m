[x, fs] = audioread("datos/grabacion.wav");
[f, A] = espectro(x, fs);
fuertes = f(islocalmax(A) & A > 0.03)'
plot(f, A)
xlim([0 1000])
xlabel("frecuencia (Hz)")
