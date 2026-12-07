% Capítulo 12 · Gráficos: cada dato del texto, comprobado.
close all force
t = [0; 1; 2; 3]; y = [1.1; 2.9; 5.2; 6.8]; c = [ones(4, 1) t] \ y
h1 = plot(t, y, "o"); h1.Marker, h1.LineStyle
hold on, h2 = plot(t, c(1) + c(2) * t); h2.Color, numel(gca().Children)
close all force
x = linspace(0, 2*pi, 7); numel(x), x(2)
h = plot(x, sin(x)); x = linspace(0, 2*pi, 100); h = plot(x, sin(x)); numel(gca().Children)
close all force
p1 = plot(x, sin(x), "LineWidth", 2); hold on, p2 = plot(x, cos(x), "--");
p1.LineWidth, p2.LineWidth, p2.LineStyle, p1.Color, p2.Color
lg = legend("sin(x)", "cos(x)"); lg.String
close all force
notas = [7 5 9 6 8 4 7 6];
tl = tiledlayout(2, 1); class(tl)
nexttile, b = bar(notas); numel(b.YData)
nexttile, hh = histogram(notas, 3.5:1:9.5); hh.Values, hh.BinEdges
close all force
altura = [160 172 155 181 168 175]; peso = [55 70 50 82 63 72];
[~, i] = sort(altura); peso(i)
s = scatter(altura, peso, "filled"); class(s), xlim([150 190]); gca().XLim
close all force
x = linspace(0, 2*pi, 100); p = plot(x, sin(x)); class(p), p.LineWidth
p.LineWidth = 3; p.Color = "red"; p.Color
ax = gca; class(ax), ax.YLim, ax.YLim = [-2 2]; ax.YLim
class(gcf), isa(p, 'handle'), isa(p, 'matlab.graphics.Graphics')
close all force
[X, Y] = meshgrid(1:3, 1:2)
[X, Y] = meshgrid(-2:0.25:2); size(X)
Z = X .* exp(-X.^2 - Y.^2); [max(Z(:)), min(Z(:))]
sf = surf(X, Y, Z); class(sf), cb = colorbar; class(cb)
[~, co] = contour(X, Y, Z); co.LevelList
close all force
% Ejercicios
x = linspace(-2, 2, 5)
try, plot(1:10, (1:9).^2), catch e, disp(e.identifier), disp(e.message), end
close all force
d = [3 1 4 1 5 6 2 6 5 3 5 6]; hd = histogram(d, 0.5:1:6.5); hd.Values
close all force
p = plot(1:3); p.Color, hold on, q = plot(3:-1:1); q.Color
close all force
[X, Y] = meshgrid(1:2, 1:3)
