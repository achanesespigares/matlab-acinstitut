notas = [7 5 9 6 8 4 7 6];
tiledlayout(2, 1)
nexttile
bar(notas)
title("Cada nota")
nexttile
histogram(notas, 3.5:1:9.5)
title("Cuántas hay de cada")
