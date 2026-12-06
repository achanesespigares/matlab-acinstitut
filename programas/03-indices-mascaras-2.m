notas = [6.5 8 4 9.5 3];
aprobado = notas >= 5
notas(aprobado)
cuantos = sum(aprobado)
suspensos = notas(notas < 5)
alguno = any(notas == 10)
