notas = [7 5 9; 6 8 4];
aprobado = notas >= 5
cuantos = sum(aprobado(:))
[f, c] = find(notas < 5)
notas(notas < 5) = 5
