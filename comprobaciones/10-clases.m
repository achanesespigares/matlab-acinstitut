% Capítulo 10 · Clases propias: cada dato del texto, comprobado (las clases están en clases/).
a = Cuenta("Ana", 100)
a.saldo, class(a), isobject(a), isstruct(a)
a.ingresa(50); a.saldo
a = a.ingresa(50); a.saldo
a = retira(a, 30); a.saldo
try, a = a.retira(500), catch e, disp(e.identifier), disp(e.message), end
a.saldo
r = Rectangulo(3, 2); r.area
r.ancho = 5; r.area
try, r.alto = -1; catch e, disp(e.identifier), disp(e.message), end
try, r.area = 4; catch e, disp(e.identifier), disp(e.message), end
u = Vec2(1, 2); v = Vec2(3, 4); w = u + v; [w.x w.y], norm(v), class(w)
c = Contador; b = c; suma(c); suma(c); b.n, c == b
c2 = Contador; d2 = Contador; suma(c2); d2.n, c2 == d2
s.saldo = 100; s.saldo = -1000; s.saldo
% ejercicios
b1 = Cuenta("Luis", 40); b1.titular, b1.saldo, class(b1)
e = Cuenta("Eva", 10); e.ingresa(5); e = e.ingresa(20); e = retira(e, 3); e.saldo
pi * 2^2
