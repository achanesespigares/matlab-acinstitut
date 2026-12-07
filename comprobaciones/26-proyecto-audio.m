% Proyecto 26 · Filtrar una señal de audio: cada dato del texto, comprobado.
% Se trabaja con una copia del proyecto en una carpeta temporal (su ruta se escribe como BASE).
P = fullfile(pwd, "datos", "proyectos", "audio");
base = tempname; copyfile(P, base); antes = cd(base);
% la grabación: se crea con crear_grabacion, y sale igual cada vez
crear_grabacion
[x, fs] = audioread("datos/grabacion.wav"); melodia = audioread("datos/melodia.wav");
size(x), fs, numel(x) / fs, max(abs(x)), class(x)
if isfile(fullfile(P, "datos", "grabacion.wav"))
    isequal(audioread(fullfile(P, "datos", "grabacion.wav")), x), isequal(audioread(fullfile(P, "datos", "melodia.wav")), melodia)
else
    if ~isfolder(fullfile(P, "datos")), mkdir(fullfile(P, "datos")); end
    copyfile("datos/grabacion.wav", fullfile(P, "datos")); copyfile("datos/melodia.wav", fullfile(P, "datos"));
    disp("grabación nueva")
end
% ¿cuánto cambia guardar a 16 bits?
info = audioinfo("datos/grabacion.wav"); info.BitsPerSample, info.NumChannels
% el proyecto
proyecto = openProject(base); string(proyecto.Name)
rmsv = @(v) sqrt(mean(v.^2));   % el valor eficaz, a mano
% 2 · el espectro
[f, A] = espectro(x, fs);
numel(f), f(2), f(end)
fuertes = f(islocalmax(A) & A > 0.03)'
A(f == 50), A(f == 150), A(f == 262)
% 3 · la ranura
w0 = 2*pi*50/fs
[b, a] = ranura(50, fs)
g = @(b, a, fr) abs(polyval(b, exp(1i*2*pi*fr/fs)) / polyval(a, exp(1i*2*pi*fr/fs)));
g(b, a, 50), g(b, a, 262), g(b, a, 40), g(b, a, 60), g(b, a, 0)
roots(b), abs(roots(a))
try, ranura(50, fs, 1), catch e, e.identifier, e.message, end
% 4 · limpiar
snr0 = snrDb(melodia, x)
[b, a] = ranura(50, fs); y1 = filter(b, a, x);
[b, a] = ranura(150, fs); y2 = filter(b, a, y1);
snr1 = snrDb(melodia, y2)
y3 = pasaBajos(y2, fs, 600);
snr2 = snrDb(melodia, y3)
isequal(limpiaAudio(x, fs), y3)
[~, B] = espectro(y2, fs); B(f == 50), B(f == 150)
% cuánto ruido queda de cada clase (sobre la grabación limpiada)
zumbido = 0.2 * sin(2*pi*50*(0:2*fs-1)'/fs) + 0.1 * sin(2*pi*150*(0:2*fs-1)'/fs);
rmsv(zumbido), rmsv(x - melodia - zumbido), rmsv(y3 - melodia)
% ejercicio 5: cortar en 300 Hz; ejercicio 6: media móvil de 5
snrDb(melodia, pasaBajos(y2, fs, 300))
snrDb(melodia, filter(ones(1, 5)/5, 1, y2))
% ejercicio 3: ranura a 60 Hz
[b60, a60] = ranura(60, fs)
% ejercicios 1 y 2
3 * 44100, fs / numel(x), fs / (fs / 2)
% 6 · a fondo: ancho de la ranura y transitorio
fr = 0:0.5:400;
for r = [0.95 0.99 0.999]
    [b, a] = ranura(50, fs, r);
    H = abs(polyval(b, exp(1i*2*pi*fr/fs)) ./ polyval(a, exp(1i*2*pi*fr/fs)));
    fprintf("r = %.3f: ancho %.1f Hz, ganancia a 40 Hz %.3f\n", r, 0.5 * sum(H < 1/sqrt(2)), H(fr == 40))
    z = filter(b, a, 0.2 * sin(2*pi*50*(0:2*fs-1)'/fs));
    fprintf("   zumbido que queda: primeros 0,1 s %.4f, último 0,1 s %.6f\n", rmsv(z(1:800)), rmsv(z(end-799:end)))
end
(1 - 0.99) * fs / pi, (1 - 0.95) * fs / pi
% 5 · las pruebas y el informe
r = runtests("pruebas");
numel(r), nnz([r.Passed]), string({r.Name})'
p = export("informe.m", "informe.md", Format="markdown", Run=true);
disp(strrep(fileread(p), base, "BASE"))
isfile("datos/filtrada.wav")
close(proyecto);
cd(antes); rmdir(base, "s");
