notas = [4 7 5.5 9];
m = media(notas)
nuevas = aprueba(notas)
notas

function m = media(v)
    m = sum(v) / numel(v);
end

function v = aprueba(v)
    v(v < 5) = 5;
end
