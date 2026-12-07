% Capítulo 8 · Celdas y estructuras: cada dato del texto, comprobado.
ficha = {'Ana', [7 5 9], 17};
numel(ficha), class(ficha{1}), class(ficha(1)), size(ficha(1))
ficha{4} = true; size(ficha), class(ficha{4})
nombres = {'Ana', 'Luis', 'Marta'}; cellfun(@numel, nombres)
alumno.nombre = 'Ana'; alumno.notas = [7 5 9]; alumno.edad = 17;
alumno
mean(alumno.notas)
alumno.edad = alumno.edad + 1; alumno.edad
f = fieldnames(alumno), class(f), size(f)
p = struct('x', 3, 'y', 4); sqrt(p.x^2 + p.y^2)
campo = 'y'; p.(campo) = 10
isfield(p, 'z'), isfield(p, 'x')
rmfield(p, 'x')
clase(1).nombre = 'Ana'; clase(1).nota = 7;
clase(2).nombre = 'Luis';
clase(2).nota
isempty(clase(2).nota)
clase(2).nota = 9;
numel(clase), [clase.nota], [~, i] = max([clase.nota]); clase(i).nombre
punto.x = 1; punto.y = 2; otro = punto; otro.x = 100; punto.x
s = struct('nombre', {'Ana', 'Luis'}), size(s)
s2 = struct('nombre', {{'Ana', 'Luis'}}); size(s2), class(s2.nombre)
cell2mat({1, 2, 3})
d = dictionary(["Ana" "Luis"], [7 9]); d("Luis")
try, {1, 2, 3} + 1, catch e, disp(e.identifier), disp(e.message), end
cell2mat({1, 2, 3}) + 1
% ejercicios
c = {10, 'hola', [1 2 3]}; class(c{3}), class(c(3)), c{3}(2)
c = {}; c{3} = 'x'; size(c), c{1}, size(c{1}), class(c{1})
libro = struct('titulo', 'Niebla', 'autor', 'Unamuno', 'anio', 1914)
mean([clase.nota])
palabras = {'sol', 'luna', 'estrella'}; sum(cellfun(@numel, palabras) > 4)
a.v = [1 2]; b = a; b.v(1) = 9; a.v
size(struct('x', {1, 2, 3})), size(struct('x', {{1, 2, 3}}))
d = dictionary(["Ana" "Luis" "Marta"], [7 9 6]); d("Pablo") = 8; isKey(d, "Pablo"), numEntries(d)
