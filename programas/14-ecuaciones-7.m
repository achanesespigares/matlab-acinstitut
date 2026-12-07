f = @(x) x.^2 - 2;
a = 1;
b = 2;
while b - a > 0.01
    m = (a + b) / 2;
    if f(a) * f(m) <= 0
        b = m;
    else
        a = m;
    end
end
raiz = (a + b) / 2
