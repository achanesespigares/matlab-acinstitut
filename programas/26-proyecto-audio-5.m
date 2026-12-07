fs = 8000;
fr = 0:0.5:400;
z = exp(1i*2*pi*fr/fs);
w0 = 2*pi*50/fs;
b = [1, -2*cos(w0), 1];
radios = [0.95 0.99];
ancho = zeros(1, 2);
for k = 1:2
    r = radios(k);
    a = [1, -2*r*cos(w0), r^2];
    H = abs(polyval(b, z) ./ polyval(a, z));
    ancho(k) = 0.5 * sum(H < 1/sqrt(2));
    plot(fr, H)
    hold on
end
ancho
legend("r = 0.95", "r = 0.99")
xlabel("frecuencia (Hz)")
