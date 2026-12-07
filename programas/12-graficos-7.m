[X, Y] = meshgrid(1:3, 1:2)
[X, Y] = meshgrid(-2:0.25:2);
Z = X .* exp(-X.^2 - Y.^2);
surf(X, Y, Z)
colorbar
