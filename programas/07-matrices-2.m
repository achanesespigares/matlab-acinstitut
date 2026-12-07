A = [1 2 3; 4 5 6];
A(4)
todo = A(:)
[f, c] = ind2sub(size(A), 4)
