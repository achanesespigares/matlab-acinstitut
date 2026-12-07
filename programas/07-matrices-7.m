v = 1:6;
R = reshape(v, 2, 3)
centrado = R - mean(R)
J = [R; 7 8 9]
K = [R, [10; 20]]
E = [R, [1 2 3]]
