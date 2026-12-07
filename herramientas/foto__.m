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
% dos variables con el mismo objeto handle: la segunda apunta al nombre de la primera (mismo)
for i = 2:numel(orden)
    x = valores{strcmp(nombres, orden{i})};
    if ~(isa(x, 'handle') && isscalar(x)), continue, end
    for j = 1:i - 1
        y = valores{strcmp(nombres, orden{j})};
        if isa(y, 'handle') && isscalar(y) && strcmp(class(x), class(y)) && eq(x, y)
            est.(orden{i}).mismo = orden{j};
            break
        end
    end
end
end
