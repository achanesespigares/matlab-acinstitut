% humo.m · prueba de humo: ¿ejecuta GitHub MATLAB de verdad, sin licencia, en este repositorio público?
% Imprime la versión y unas cuantas cosas que Octave hace distinto, para fijar el formato de las trazas.
fprintf('Versión: %s\n', version);
x = 0.1 + 0.2
fprintf('%.17g\n', x);
s = "hola";
fprintf('class("hola") = %s\n', class(s));
T = table([1; 2], [3; 4]);
fprintf('class(table) = %s\n', class(T));
v = 1:5;
disp(v(v > 2))
% Cómo enseña la ventana de comandos cada cosa (el texto exacto, con sus saltos de línea)
casos = {'x = 5', 'v = 1:5', 'y = 0.1 + 0.2', 'b = v > 2', 'c = ''hola''', 's = "hola"', 'A = [1 2; 3 4]', 'e = []', 'z = 3 + 4i', 'n = int8(200)'};
for k = 1:numel(casos)
    txt = evalc(casos{k});
    fprintf('%s  →  %s\n', casos{k}, jsonencode(txt));
end
r = struct('nombre', 'x', 'clase', 'double', 'tam', [1 1], 'valor', 0.30000000000000004);
fprintf('%s\n', jsonencode(r));
try
    v(7)
catch err
    fprintf('Error: %s | %s\n', err.identifier, err.message);
end
