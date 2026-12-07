A = [2 1; 1 2];
lambda = eig(A)
[V, D] = eig(A)
comprueba = A * V(:, 2) - lambda(2) * V(:, 2)
