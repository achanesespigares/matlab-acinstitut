rng(2)
d = randi(6, 1, 6000);
cuenta = histcounts(d, 0.5:1:6.5)
histogram(d, 0.5:1:6.5)
proporcion = cuenta / 6000
