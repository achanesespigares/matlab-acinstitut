x = [2 4 4 4 5 5 7 9];
llamadas = 0;
suma = 0;
for k = 1:numel(x)
    m = mean(x);
    llamadas = llamadas + 1;
    suma = suma + (x(k) - m)^2;
end
llamadas
desv = sqrt(suma / numel(x))
m = mean(x);
desv2 = sqrt(sum((x - m).^2) / numel(x))
