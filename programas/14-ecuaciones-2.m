f = @(x) x.^2 - 2;
r = fzero(f, 1)
comprueba = f(r)
r2 = fzero(f, -1)
