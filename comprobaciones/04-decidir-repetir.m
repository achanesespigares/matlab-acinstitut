% Capítulo 4 · Decidir y repetir: cada dato del texto, comprobado.
notas = [6.5 8 4 9.5 3];
s = 0; acum = zeros(1, 5);
for k = 1:numel(notas), s = s + notas(k); acum(k) = s; end
acum, s / numel(notas), mean(notas)
capital = 1000; anios = 0;
while capital < 2000, capital = capital * 1.07; anios = anios + 1; end
anios, capital
1000 * 1.07^10
fprintf('%.2f\n', 1000 * 1.07^10)
% for sin vueltas y su variable
for j = 1:0, disp('no'), end
j, size(j), class(j)
% for sobre una matriz: columnas
for c = [1 2; 3 4], c, end
% if con vectores
if [1 1 0], disp('sí [1 1 0]'), else, disp('no [1 1 0]'), end
if [2 0 5], disp('sí [2 0 5]'), else, disp('no [2 0 5]'), end
if any([2 0 5]), disp('sí any'), end
if [], disp('sí []'), else, disp('no []'), end
if [1 2 3], disp('sí [1 2 3]'), end
% switch distingue mayúsculas
switch 'Sábado', case {'sábado', 'domingo'}, disp('fin de semana'), otherwise, disp('laborable'), end
% continue en lugar de break
notas2 = [6.5 8 -1 4 9.5];
for k = 1:numel(notas2), if notas2(k) < 0, continue, end, fprintf('Examen %d: %.1f\n', k, notas2(k)), end
% ejercicios
n = 7; if mod(n, 2) == 0, disp('par'), else, disp('impar'), end
x = 4; if x > 5, disp('grande'), elseif x > 2, disp('mediano'), elseif x > 0, disp('pequeño'), end
for k = 1:10, fprintf('7 x %d = %d\n', k, 7 * k), end
10:-2:1, numel(10:-2:1), size(5:1)
f = 1; for k = 1:6, f = f * k; end, f, factorial(6)
s = 0; n = 0; while s <= 100, n = n + 1; s = s + n; end, n, s, sum(1:13)
fprintf('%.2f\n', capital)
capital
