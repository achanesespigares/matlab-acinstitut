x = [0 3 6];
y = [0; 4];
D = zeros(2, 3);
for i = 1:2
    for j = 1:3
        D(i, j) = sqrt(x(j)^2 + y(i)^2);
    end
end
D
D2 = sqrt(x.^2 + y.^2)
