H = hilb(8);
c = cond(H)
x0 = ones(8, 1);
b = H * x0;
x = H \ b;
err = max(abs(x - x0))
