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
end
