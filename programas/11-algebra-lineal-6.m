u = [1 0 0];
v = [1 1 0];
p = dot(u, v)
largo = norm(v)
angulo = acosd(p / (norm(u) * norm(v)))
w = cross(u, v)
