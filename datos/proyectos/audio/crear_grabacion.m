% CREAR_GRABACION  Escribe la grabación del proyecto: una melodía de cuatro notas,
% con el zumbido de la red eléctrica (50 Hz y su tercer armónico, 150 Hz) y siseo.
% También guarda la melodía sola, sin ruido, para poder medir lo bien que se limpia.
fs = 8000;                          % muestras por segundo
t = (0:2*fs - 1)' / fs;             % 2 segundos
notas = [262 330 392 523];          % do, mi, sol y el do de arriba, en Hz
melodia = zeros(size(t));
for k = 1:4
    tramo = t >= (k - 1) * 0.5 & t < k * 0.5;
    tk = t(tramo) - (k - 1) * 0.5;
    melodia(tramo) = 0.45 * sin(2*pi*notas(k)*tk) .* sin(pi*tk/0.5);
end
zumbido = 0.2 * sin(2*pi*50*t) + 0.1 * sin(2*pi*150*t);
rng(26)
siseo = 0.05 * randn(size(t));
x = melodia + zumbido + siseo;
if ~isfolder("datos"), mkdir("datos"); end
audiowrite("datos/grabacion.wav", x, fs);
audiowrite("datos/melodia.wav", melodia, fs);
