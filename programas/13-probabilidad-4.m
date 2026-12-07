rng(3)
n = 2000;
d = randi(6, 1, n);
media = cumsum(d) ./ (1:n);
plot(media)
yline(3.5, "--")
final = media(end)
