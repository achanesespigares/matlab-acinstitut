f = 3; %[control:slider:5c1e]{"position":[5,6]}
x = linspace(0, 1, 200);
y = sin(2*pi*f*x);
cortes = sum(diff(sign(y)) ~= 0)
plot(x, y)
