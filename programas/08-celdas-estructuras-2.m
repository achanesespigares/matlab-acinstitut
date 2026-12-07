nombres = {'Ana', 'Luis', 'Marta'};
largos = zeros(1, 3);
for k = 1:numel(nombres)
    largos(k) = numel(nombres{k});
end
largos
otra = cellfun(@numel, nombres)
