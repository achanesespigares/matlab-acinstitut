g = 9.81; b = 0.1;
A = [0 1; g -b];
B = [0; 1];
K = [40 10];
polosSin = eig(A)
polosCon = eig(A - B*K)
