p = 0.9;
nucleos = [1 2 4 8 16 64 1024];
acel = 1 ./ ((1 - p) + p ./ nucleos)
limite = 1 / (1 - p)
