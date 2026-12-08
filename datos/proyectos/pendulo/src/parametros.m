function p = parametros()
% PARAMETROS  Los números del péndulo: una barra ligera de 1 m con 1 kg en la punta,
% movida desde el eje por un motor que da, como mucho, 5 N·m.
p.g = 9.81;     % gravedad, m/s²
p.L = 1;        % largo, m
p.m = 1;        % masa de la punta, kg
p.b = 0.1;      % rozamiento en el eje, N·m·s
p.umax = 5;     % el par más grande que da el motor, N·m
end
