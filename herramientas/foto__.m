function [est, orden] = foto__(nombres, valores)
% FOTO__  Las variables del programa, descritas para el visualizador, y su orden: el orden en que
% aparecieron por primera vez. T__ y T__err le pasan los nombres y los valores, porque solo ellos
% ven el espacio de trabajo del programa (evalin llega un solo nivel arriba).
global TRAZA__
for i = 1:numel(nombres)
    if ~any(strcmp(TRAZA__.orden, nombres{i}))
        TRAZA__.orden{end + 1} = nombres{i};
    end
end
orden = TRAZA__.orden(ismember(TRAZA__.orden, nombres));
est = struct();
for i = 1:numel(orden)
    est.(orden{i}) = describe__(valores{strcmp(nombres, orden{i})});
end
end
