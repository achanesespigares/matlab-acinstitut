%[text] # Temperaturas de una semana
%[text] Las máximas de cada día, en grados.
t = [14 16 15 19 21 18 17];
%%
%[text] ## La media y el día más caluroso
media = mean(t)
[maxima, dia] = max(t)
%%
%[text] ## La gráfica
plot(t, "-o")
xlabel("Día"), ylabel("°C")
