% Capítulo 7 · Matrices: cada dato del texto, comprobado.
notas = [7 5 9; 6 8 4];
[f, c] = size(notas), notas(2, 3), notas(1, :), size(notas(1, :)), notas(:, 2), size(notas(:, 2))
A = [1 2 3; 4 5 6];
A(4), A(:)', size(A(:)), [f2, c2] = ind2sub(size(A), 4)
sum(notas), sum(notas, 2), mean(notas, 2), size(notas')
M = zeros(2, 3); M(1, 2) = 5; M(:, 1) = [1; 2]; M(3, 3) = 9
M(2, :) = []
try, M(1, 2) = [], catch e, disp(e.identifier), disp(e.message), end
ones(2, 3), eye(3)
A = [1 2; 3 4]; B = [0 1; 1 0];
A * B, A .* B, A ^ 2, A .^ 2, B * A, isequal(A .* B, B .* A)
try, [1 2 3] * [4 5 6], catch e, disp(e.message), end
aprobado = notas >= 5; sum(aprobado(:)), sum(aprobado)
[f3, c3] = find(notas < 5)
notas(notas < 5) = 5
R = reshape(1:6, 2, 3), mean(R), R - mean(R)
[R; 7 8 9], [R, [10; 20]]
try, E = [R, [1 2 3]], catch e, disp(e.identifier), disp(e.message), end
% ejercicios
Mg = magic(3); sum(Mg), sum(Mg, 2), sum(diag(Mg)), sum(diag(fliplr(Mg)))
A(end, end), A(:, end), A(3)
(1:5)' * (1:5), isequal((1:5)' * (1:5), (1:5)' .* (1:5))
N = [6 7 8 5; 9 8 7 9; 4 6 5 7]; mean(N, 2), [m, i] = max(mean(N, 2))
T = [3 -1 4; -2 5 -6]; T(T < 0) = 0
Z = reshape(1:12, 3, 4), Z(2, 3)
try, [1 2; 3], catch e, disp(e.message), end
size([eye(2), eye(2); ones(1, 4)])
