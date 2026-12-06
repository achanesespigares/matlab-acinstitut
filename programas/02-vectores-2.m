notas = [6.5 8 5 9.5];
subidas = notas + 0.5
dobles = notas * 2
pesos = [0.2 0.2 0.3 0.3];
parciales = notas .* pesos
final = sum(parciales)
aprobado = notas >= 5
total = notas * pesos
