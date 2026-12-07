h = CajaH(1);
f = @() h.contenido;
f()
h.contenido = 7;
f()
a = Caja(1);
g = @() a.contenido;
a.contenido = 7;
g()
