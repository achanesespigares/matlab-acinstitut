% Capítulo 20 · Funciones anónimas y ámbitos: cada dato del texto, comprobado.
close all force
a = 2; f = @(x) a * x; f(3), a = 5; f(3), g = @(x) a * x; g(3)
f, s = functions(f); s.type, w = s.workspace{1}
cuadrado = @(x) x.^2; aplica = @(g, v) g(v); aplica(cuadrado, [1 2 3]), aplica(@sqrt, [4 9]), class(@sqrt)
b = 7; r = fzero(@(x) x.^2 - b, 2), abs(r - sqrt(7)) < 1e-12
tasa = 0.21; p = conIva(100), tasa
try, conIvaMal(100), catch e, disp(e.identifier), disp(e.message), end
v1 = visitas(), v2 = visitas(), v3 = visitas()
clear visitas, v4 = visitas()
h = CajaH(1); f = @() h.contenido; f(), h.contenido = 7; f()
a = Caja(1); g = @() a.contenido; a.contenido = 7; g()
c = nuevoContador(); c(), c(), d = nuevoContador(); d(), c()
fs = cell(1, 3); for i = 1:3, fs{i} = @() i; end, cellfun(@(q) q(), fs)
% Ejercicios
k = 3; f = @(x) x + k; k = 10; f(1)
area = @(r) pi * r.^2; area([1 2])
try, caida(2), catch e, disp(e.identifier), disp(e.message), end
cellfun(@(g) g(0), {@sin, @cos, @(x) x.^2})
f = @(x) x.^2; g = @(x) f(x) + 1; f = @(x) 0; g(3)
a = 2; f = @(x) a*x; hh = str2func(func2str(f)); func2str(hh)
try, hh(3), catch e, disp(e.identifier), disp(e.message), end
c = nuevoContador(); d = nuevoContador(); c(); c(); d(); c(), d()
datos = rand(1, 1e7); f = @(x) x + datos(1); g = @(x) x + 1; clear datos
s = functions(f); numel(s.workspace{1}.datos), s = functions(g); fieldnames(s.workspace{1})
global G__20, G__20 = 3; leeGlobal()

function y = conIva(x)
    tasa = 0.10;
    y = x * (1 + tasa);
end
function y = conIvaMal(x)
    y = x * (1 + tasa);
end
function n = visitas()
    persistent k
    if isempty(k)
        k = 0;
    end
    k = k + 1;
    n = k;
end
function f = nuevoContador()
    n = 0;
    f = @siguiente;
    function r = siguiente()
        n = n + 1;
        r = n;
    end
end
function y = caida(t)
    y = 0.5 * g * t^2;
end
function v = leeGlobal()
    global G__20
    v = G__20;
end
