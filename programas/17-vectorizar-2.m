notas = [4 7 5.5 9 3 6];
aprobados = 0;
for k = 1:numel(notas)
    if notas(k) >= 5
        aprobados = aprobados + 1;
    end
end
aprobados
n = sum(notas >= 5)
media = mean(notas(notas >= 5))
