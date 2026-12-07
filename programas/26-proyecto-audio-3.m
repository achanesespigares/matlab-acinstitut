fs = 8000;
w0 = 2*pi*50/fs
b = [1, -2*cos(w0), 1]
a = [1, -2*0.99*cos(w0), 0.99^2]
z50 = exp(1i*w0);
g50 = abs(polyval(b, z50) / polyval(a, z50))
z262 = exp(1i*2*pi*262/fs);
g262 = abs(polyval(b, z262) / polyval(a, z262))
