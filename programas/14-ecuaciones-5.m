A = @(r) 2*pi*r.^2 + 2000 ./ r;
fplot(A, [2 12])
[r, Amin] = fminbnd(A, 2, 12)
h = 1000 / (pi * r^2)
