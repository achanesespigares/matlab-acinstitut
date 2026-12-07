t = [0; 1; 2; 3];
y = [1.1; 2.9; 5.2; 6.8];
A = [ones(4, 1) t];
c = A \ y
residuo = norm(A * c - y)
