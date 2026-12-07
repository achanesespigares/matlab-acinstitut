x = linspace(0, 2*pi, 100);
p = plot(x, sin(x));
p.LineWidth = 3;
p.Color = "red";
ax = gca;
ax.YLim = [-2 2];
