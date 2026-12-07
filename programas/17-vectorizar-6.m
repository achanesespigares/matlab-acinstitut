r = 3.7;
x = zeros(1, 6);
x(1) = 0.2;
for k = 1:5
    x(k + 1) = r * x(k) * (1 - x(k));
end
x
