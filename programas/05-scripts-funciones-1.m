notas = [7 5 9 8];
m = media(notas)

function m = media(v)
    total = sum(v);
    m = total / numel(v);
end
