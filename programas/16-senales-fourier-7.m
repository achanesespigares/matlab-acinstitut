f = @(t, y) [y(2); -9.81 * sin(y(1))];
o = odeset("RelTol", 1e-10, "AbsTol", 1e-10);
fs = 20;
[t, Y] = ode45(f, (0:1199) / fs, [2.5; 0], o);
n = numel(t);
A = 2 * abs(fft(Y(:, 1))) / n;
fr = (0:n-1) * fs / n;
stem(fr(1:61), A(1:61))
[~, k] = max(A(2:n/2));
frecuencia = fr(k + 1)
periodo = 1 / frecuencia
