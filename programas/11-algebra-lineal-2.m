A = [2 1; 1 -1];
b = [5; 1];
d = det(A)
Ai = inv(A)
x1 = Ai * b
x2 = A \ b
