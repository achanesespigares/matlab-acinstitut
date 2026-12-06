% Capítulo 2 · Vectores y el operador dos puntos: cada dato del texto, comprobado.
notas = [6.5 8 5 9.5];
notas(2), notas(end), numel(notas), size(notas)
size([6.5; 8; 5])
try, notas(5), catch e, disp(e.identifier), disp(e.message), end
notas + 0.5
notas * 2
pesos = [0.2 0.2 0.3 0.3];
notas .* pesos
sum(notas .* pesos)
notas >= 5
try, notas * pesos, catch e, disp(e.identifier), disp(e.message), end
mean(notas), max(notas), min(notas), prod([1 2 3 4])
1:5, 0:0.5:2, 5:-1:1
size(1:0)
linspace(0, 1, 5)
v = [6.5 8 5]; v(end + 1) = 9.5
v(7) = 10
v(2) = []
v = [v 4]
a = [1 2 3]; b = a; b(1) = 100; a, b
fila = [1 2 3]; columna = [10; 20];
tabla = fila + columna
tabla(2, 3)
zeros(1, 4), ones(2, 3)
% ejercicios
t = [12 15 9 20 18];
t(3), t(end), t(end - 1), numel(t)
size([1 2 3]), size([1; 2; 3]), size([1, 2, 3]), size(5)
2:2:10, 10:-3:1, 0:0.25:1
isequal(0:0.25:1, linspace(0, 1, 5))
x = [1 2 3];
x .^ 2, x * 2, x .* x
try, x * x, catch e, disp(e.identifier), disp(e.message), end
v = [5 6 7]
v(5) = 9
v(1) = []
v = [0 v]
n6 = [7 4.5 8 3 6.5 9];
mean(n6), max(n6), min(n6), numel(n6)
m = (1:3)' * 10 + (1:4)
size(m), m(2, 3)
try, [1 2 3] + [1 2], catch e, disp(e.identifier), disp(e.message), end
[1 2 3] + [1; 2]
