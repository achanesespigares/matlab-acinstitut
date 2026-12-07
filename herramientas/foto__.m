function [est, orden, todos] = foto__(nombres, valores, todos)
% FOTO__  Unas variables descritas para el visualizador y su orden: el orden en que aparecieron por
% primera vez (TODOS lo guarda entre una foto y la siguiente). Quien llama ya ha leído los nombres
% y los valores, porque solo él ve el espacio de trabajo (evalin llega un solo nivel arriba).
for i = 1:numel(nombres)
    if ~any(strcmp(todos, nombres{i}))
        todos{end + 1} = nombres{i};
    end
end
orden = todos(ismember(todos, nombres));
est = struct();
for i = 1:numel(orden)
    est.(orden{i}) = describe__(valores{strcmp(nombres, orden{i})});
end
% cada objeto handle (no gráfico) lleva un número, hid, el mismo en todos los pasos y en todos los
% ámbitos: así se ve que la variable de una función y la de fuera son el mismo objeto (capítulo 19)
for i = 1:numel(orden)
    x = valores{strcmp(nombres, orden{i})};
    if (isscalar(x) || isa(x, 'containers.Map')) && isa(x, 'handle') && ~isa(x, 'matlab.graphics.Graphics')
        est.(orden{i}).hid = registra__(x);
    end
end
% dos variables con el mismo objeto handle: la segunda apunta al nombre de la primera (mismo)
for i = 2:numel(orden)
    x = valores{strcmp(nombres, orden{i})};
    if ~(isa(x, 'handle') && (isscalar(x) || isa(x, 'containers.Map'))), continue, end
    for j = 1:i - 1
        y = valores{strcmp(nombres, orden{j})};
        if isa(y, 'handle') && (isscalar(y) || isa(y, 'containers.Map')) && strcmp(class(x), class(y)) && igual__(x, y)
            est.(orden{i}).mismo = orden{j};
            break
        end
    end
end
end
function k = registra__(x)
% el número de un objeto handle: su sitio en TRAZA__.handles (se añade la primera vez que se ve)
global TRAZA__
for k = 1:numel(TRAZA__.handles)
    y = TRAZA__.handles{k};
    if strcmp(class(x), class(y)) && igual__(x, y), return, end
end
TRAZA__.handles{end + 1} = x;
k = numel(TRAZA__.handles);
end
function r = igual__(x, y)
% ¿el mismo objeto handle? (Octave 8 no tiene eq para los handles de las clases propias)
try
    r = logical(eq(x, y));
catch
    r = false;
end
end
