v = [7 3 9 3 5 9];
comparaciones = 0;
hay = false;
for i = 1:numel(v)
    for j = i+1:numel(v)
        comparaciones = comparaciones + 1;
        if v(i) == v(j)
            hay = true;
        end
    end
end
hay, comparaciones
s = sort(v)
repetidos = any(diff(s) == 0)
