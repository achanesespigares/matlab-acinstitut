rng(6)
fechas = randi(365, 23, 2000);
ordenadas = sort(fechas);
repetida = any(diff(ordenadas) == 0);
simulada = mean(repetida)
exacta = 1 - prod((365:-1:343) / 365)
