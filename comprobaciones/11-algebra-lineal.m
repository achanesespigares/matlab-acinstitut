% Capítulo 11 · Álgebra lineal y la barra invertida: cada dato del texto, comprobado.
A = [2 1; 1 -1]; b = [5; 1];
x = A \ b, A * x
try, A \ [5 1], catch e, disp(e.identifier), disp(e.message), end
d = det(A), Ai = inv(A), x1 = Ai * b, x2 = A \ b
A = [1 2; 2 4]; rank(A), det(A)
lastwarn(''); x = A \ [3; 6], [msg, id] = lastwarn
t = [0; 1; 2; 3]; y = [1.1; 2.9; 5.2; 6.8]; A = [ones(4, 1) t];
c = A \ y, residuo = norm(A * c - y)
A = [2 1; 1 2]; lambda = eig(A), [V, D] = eig(A)
comprueba = A * V(:, 2) - lambda(2) * V(:, 2)
u = [1 0 0]; v = [1 1 0];
p = dot(u, v), largo = norm(v), angulo = acosd(p / (norm(u) * norm(v))), w = cross(u, v)
H = hilb(8); c8 = cond(H), x0 = ones(8, 1); bh = H * x0;
lastwarn(''); xh = H \ bh; err8 = max(abs(xh - x0)), [msg, id] = lastwarn
% el error con inv cambia de una máquina a otra (7.7e-07 en unas, 6.0e-07 en otras): solo su orden
err8inv = max(abs(inv(H) * bh - x0)); orden_err8inv = floor(log10(err8inv)), err8inv > err8
% Ejercicios
A = [1 1 1; 2 -1 1; 1 2 -1]; s1 = A \ [6; 3; 2], A * [1; 2; 3]
det([1 2; 3 4]), rank([1 2; 3 4])
rank([1 2 3; 4 5 6; 7 8 9])
t = (0:4)'; y = [1; 2; 5; 10; 17]; cpar = [ones(5, 1) t t.^2] \ y
eig(diag([4 7 1]))
dot([1 2 3], [3 0 -1]), acosd(dot([1 2 3], [3 0 -1]) / (norm([1 2 3]) * norm([3 0 -1])))
% con hilb(12), cond, el error y el RCOND del aviso cambian de una máquina a otra: solo su orden y el aviso
H = hilb(12); c12 = cond(H); orden_c12 = floor(log10(c12)), x0 = ones(12, 1); bh = H * x0;
aviso = evalc('xh = H \ bh;'); avisa_casi_singular = contains(aviso, 'Matrix is close to singular or badly scaled'), err12 = max(abs(xh - x0)); orden_err12 = floor(log10(err12))
