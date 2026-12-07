cuadrado = @(x) x.^2;
aplica = @(g, v) g(v);
aplica(cuadrado, [1 2 3])
aplica(@sqrt, [4 9])
b = 7;
r = fzero(@(x) x.^2 - b, 2)
