% Capítulo 1 · MATLAB como calculadora: cada dato del texto, comprobado.
% La salida de MATLAB R2026b se guarda en 01-calculadora.txt (flujo matlab.yml).
7 + 2
7 / 2
7 ^ 2
2 \ 6
mod(7, 2)
rem(7, 2)
floor(7 / 2)
2 + 3 * 4 ^ 2
(2 + 3) * 4
-2 ^ 2
2 ^ -1
7 / 7
class(7 / 7)
sqrt(16)
abs(-4)
exp(1)
log(100)
log10(100)
log2(8)
round(3.14159, 2)
pi
sin(pi)
sind(30)
format long
pi
exp(1)
format short
x = 3;
try, eval('2x + 1'), catch e, disp(e.identifier), disp(e.message), end
class(17), class(1.74), class('Lucía'), class("Hola"), class(17 >= 18)
size(17)
size('Lucía')
str2double('3.5')
str2double('hola')
try, total + 1, catch e, disp(e.identifier), disp(e.message), end
17 + 'Lu'
double('L')
a = 0.1 + 0.2;
fprintf('%.17g\n', a)
a == 0.3
abs(a - 0.3) < 1e-12
eps
1 / 0
-1 / 0
0 / 0
NaN == NaN
isnan(0 / 0)
realmax
int8(200)
int8(-200)
intmax('int32')
intmax('int64') + 1
int32(7) / int32(2)
int32(7) / 2
class(int32(7) / 2)
int32(5) * 2.6
try, int32(5) + int8(1), catch e, disp(e.identifier), disp(e.message), end
mod(-7, 3)
rem(-7, 3)
sqrt(2) ^ 2 == 2
abs(sqrt(2) ^ 2 - 2) < 1e-12
fprintf('%.17g\n', sqrt(2) ^ 2)
2 ^ 64
fprintf('%.17g\n', 2 ^ 64)
uint8(250) + 10
v_kmh = 72;
v_ms = v_kmh * 1000 / 3600
class(v_ms)
round(2.5), round(-2.5), fix(-3.7), floor(-3.7), ceil(-3.2)
sin(pi / 2)
x = 3;
2*x + 1
idivide(int32(7), int32(2))
class(true)
isvarname('año'), isvarname('anio'), isvarname('Precio')
size("Hola")
class(3), class(3.0), class('3'), class("3"), class(3 > 2)
n = 8; mod(n, 2) == 0
x = 5;
y = x * 2;
x = 1
y
