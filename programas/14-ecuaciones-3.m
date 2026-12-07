g = @(x) cos(x) - x;
fplot(g, [0 2])
yline(0)
r = fzero(g, [0 1])
