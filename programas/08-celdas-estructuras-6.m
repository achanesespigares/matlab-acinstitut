punto.x = 1;
punto.y = 2;
otro = punto;
otro.x = 100;
punto.x
p2 = mueve(punto, 5)

function p = mueve(p, d)
    p.x = p.x + d;
    p.y = p.y + d;
end
