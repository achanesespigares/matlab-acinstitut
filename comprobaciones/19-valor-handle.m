% Capítulo 19 · Valor frente a handle: cada dato del texto, comprobado.
close all force
a = Caja(1); b = a; b.contenido = 9; a.contenido, b.contenido
h = CajaH(1); g = h; g.contenido = 9; h.contenido, h == g
a = Caja(1); a.meter(5); r = ans; a.contenido, r.contenido, a = a.meter(5); a.contenido
h = CajaH(1); h.meter(5); h.contenido
a = Caja(0); h = CajaH(0); llena(a); llena(h); a.contenido, h.contenido
h1 = CajaH(5); h2 = CajaH(5); h3 = h1; h1 == h2, h1 == h3, isequal(h1, h2)
a = Caja(5); try, a == Caja(5), catch e, disp(e.identifier), disp(e.message), end
m = containers.Map(["Ana" "Luis"], [7 9]); m2 = m; m2("Eva") = 8; m.Count, keys(m), class(m), isa(m, 'handle')
d = dictionary(["Ana" "Luis"], [7 9]); d2 = d; d2("Eva") = 8; numEntries(d), numEntries(d2), isa(d, 'handle')
a = CajaC(1); b = copy(a); b.contenido = 5; a.contenido
c = a; delete(a); isvalid(c), isvalid(a), exist('a', 'var')
try, c.contenido, catch e, disp(e.identifier), disp(e.message), end
superclasses('CajaC')
p = plot(1:3); isa(p, 'handle'), close all force
% Ejercicios
p = CajaH(2); q = p; q.meter(3); p.contenido
p = Caja(2); q = p; q = q.meter(3); p.contenido, q.contenido
a = Caja(0); a.meter(5); a.meter(5); a.contenido
c1 = CajaH(7); vacia(c1); c1.contenido, c2 = Caja(7); vacia(c2); c2.contenido
cajas = [CajaH(1) CajaH(2)]; for c = cajas, c.meter(10); end, [cajas.contenido]
cajas = [Caja(1) Caja(2)]; for c = cajas, c.meter(10); end, [cajas.contenido]
a = CajaC(CajaH(1)); b = copy(a); b.contenido.meter(5); a.contenido.contenido
m = containers.Map(["Ana" "Luis"], [7 9]); agrega(m); isKey(m, "Eva")
d = dictionary(["Ana" "Luis"], [7 9]); agrega(d); isKey(d, "Eva")

function llena(c)
    c.contenido = 10;
end
function vacia(c)
    c.contenido = 0;
end
function agrega(m)
    m("Eva") = 8;
end
