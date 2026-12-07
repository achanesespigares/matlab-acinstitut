a = 2;
f = @(x) a * x;
f(3)
a = 5;
f(3)
g = @(x) a * x;
g(3)
s = functions(f);
w = s.workspace{1}
