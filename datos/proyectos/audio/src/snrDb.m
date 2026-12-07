function s = snrDb(limpia, sucia)
% SNRDB  Relación señal/ruido, en decibelios: cuánto pesa la señal frente a lo que le sobra.
%   Cada 10 dB más, el ruido pesa diez veces menos.
ruido = sucia - limpia;
s = 10 * log10(sum(limpia.^2) / sum(ruido.^2));
end
