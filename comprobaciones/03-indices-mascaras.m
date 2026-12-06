% Capítulo 3 · Índices, máscaras y find: cada dato del texto, comprobado.
notas = [6.5 8 4 9.5 3];
notas([1 3]), notas(2:4), notas(end-1:end), notas([5 1]), notas(1:3)
aprobado = notas >= 5
notas(aprobado), sum(aprobado), notas(notas < 5), any(notas == 10), all(notas >= 3)
notable = notas >= 7 & notas < 9
extremos = notas < 4 | notas >= 9
isequal(~(notas < 5), notas >= 5)
notas(notable)
try, notas >= 5 && notas < 7, catch e, disp(e.identifier), disp(e.message), end
find(notas < 5), find(notas > 7, 1)
[mejor, quien] = max(notas)
nada = find(notas > 10), size(nada), isempty(nada)
mejor2 = max(notas)
w = notas; w(w < 5) = 5
w([1 2]) = 0
w(w == 0) = []
v = [10 20 30];
m = logical([1 0 1]); v(m)
try, v([1 0 1]), catch e, disp(e.identifier), disp(e.message), end
s1 = whos('m'); s1.bytes
d = [1 0 1]; s2 = whos('d'); s2.bytes
nnz(m), sum(m)
A = [1 7; 9 3]; [fila, columna] = find(A > 5)
% ejercicios
t = [12 15 9 20 18 7];
t([2 4]), t(3:end), t(end:-1:1), t([1 1 1])
sum(t > 10), t(t > 10)
t >= 10 & t <= 15
t(t < 10 | t > 18)
find(t > 14), find(t > 14, 1), size(find(t > 100))
v5 = [3 -1 4 -1 5]; v5(v5 < 0) = 0
v5(v5 == 0) = []
temp = [14 17 21 19 12 15 18];
[maxima, dia] = max(temp)
[minima, dia2] = min(temp)
v(logical([0 1 1]))
try, v([0 1 1]), catch e, disp(e.identifier), disp(e.message), end
v(logical([1 0]))
x = 0; x > 0 && 1/x > 1
x > 0 & 1/x > 1
1/x
