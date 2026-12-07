precios = [12 8.5 20 3];
total = 0;
for k = 1:numel(precios)
    total = total + precios(k) * 1.21;
end
total
total2 = sum(precios * 1.21)
