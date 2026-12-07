p = struct('x', 3, 'y', 4);
d = sqrt(p.x^2 + p.y^2)
campo = 'y';
p.(campo) = 10
existe = isfield(p, 'z')
p = rmfield(p, 'x')
