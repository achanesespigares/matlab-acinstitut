%[text] # Filtrar una señal de audio
%[text] Una melodía de cuatro notas, grabada con el zumbido de la red eléctrica y siseo. Le quitamos las dos cosas y medimos cuánto mejora.
[x, fs] = audioread("datos/grabacion.wav");
melodia = audioread("datos/melodia.wav");
%%
%[text] ## El espectro
[f, A] = espectro(x, fs);
plot(f, A)
xlim([0 1000])
xlabel("frecuencia (Hz)")
%%
%[text] ## Limpiar
y = limpiaAudio(x, fs);
antes = snrDb(melodia, x)
despues = snrDb(melodia, y)
audiowrite("datos/filtrada.wav", y, fs)
%%
%[text] ## Escuchar
%[text] Para oírlo: `sound(x, fs)` y, después, `sound(y, fs)`.

%[appendix]{"version":"1.0"}
%---
