function trazar(nombre)
% TRAZAR  Ejecuta programas/NOMBRE.m paso a paso y escribe la traza en datos/trazas/NOMBRE.json.
%   Funciona en MATLAB y en GNU Octave, pero las trazas del libro son las de MATLAB: el flujo
%   .github/workflows/matlab.yml las vuelve a generar con MATLAB R2026b en cada push y falla
%   si no coinciden con las guardadas.
%
%   Cómo: cada línea del programa se reescribe como «T__a(n); línea, T__(n);». T__a apunta la
%   línea que empieza; T__ fotografía las variables al terminarla y deja una marca en la salida.
%   Todo se ejecuta dentro de evalc, en el espacio de trabajo limpio de correr__, como en la
%   ventana de comandos; después la salida se corta por las marcas: la consola de cada paso.
global TRAZA__
raiz = fileparts(fileparts(mfilename('fullpath')));
codigo = fileread(fullfile(raiz, 'programas', [nombre '.m']));
codigo = regexprep(codigo, '\r', '');
codigo = regexprep(codigo, '\n+$', '');
lineas = regexp(codigo, '\n', 'split');

TRAZA__ = struct('pasos', {{}}, 'actual', 0, 'orden', {{}});
salida = correr__(instrumenta(lineas));
salida = regexprep(salida, '<a [^>]*>|</a>', '');      % los enlaces de ayuda de la ventana de comandos

% la consola de cada paso: todo lo escrito hasta su marca
marcas = regexp(salida, [char(1) '(\d+)' char(2)], 'tokenExtents');
limpia = @(s) regexprep(s, [char(1) '\d+' char(2)], '');
pasos = cell(1, numel(TRAZA__.pasos) + 1);
pasos{1} = struct('tipo', 'inicio', 'linea', [], 'estado', struct(), 'orden', {{}}, 'salida', '');
fin = 0;
for k = 1:numel(TRAZA__.pasos)
    p = TRAZA__.pasos{k};
    if k <= numel(marcas)
        fin = marcas{k}(1) - 2;          % justo antes de la marca
    else
        fin = numel(salida);
    end
    p.salida = limpia(salida(1:max(fin, 0)));
    pasos{k + 1} = p;
end
D = struct('codigo', codigo, 'motor', motor(), 'pasos', {pasos});
txt = jsonencode(D, 'PrettyPrint', true);
carpeta = fullfile(raiz, 'datos', 'trazas');
if ~exist(carpeta, 'dir'), mkdir(carpeta); end
fid = fopen(fullfile(carpeta, [nombre '.json']), 'w', 'n', 'UTF-8');
fprintf(fid, '%s\n', txt);
fclose(fid);
fprintf('%s: %d pasos\n', nombre, numel(pasos));
end

function m = motor()
if exist('OCTAVE_VERSION', 'builtin')
    m = ['GNU Octave ' OCTAVE_VERSION];
else
    m = ['MATLAB ' version];
end
end

function c = instrumenta(lineas)
% Cada línea con código: «T__a(n); código, T__(n);» (con «;» en vez de «,» si la línea ya
% acababa en punto y coma, para no cambiar lo que MATLAB enseña en la consola).
cuerpo = cell(1, numel(lineas));
for n = 1:numel(lineas)
    t = strtrim(sin_comentario(lineas{n}));
    if isempty(t)
        cuerpo{n} = '';
    elseif t(end) == ';'
        cuerpo{n} = sprintf('T__a(%d); %s T__(%d);', n, t, n);
    else
        cuerpo{n} = sprintf('T__a(%d); %s, T__(%d);', n, t, n);
    end
end
c = sprintf('try\n%s\ncatch E__\nT__err(E__);\nend', strjoin(cuerpo, newline));
end

function s = sin_comentario(s)
% Quita el comentario del final de la línea (el % que no está dentro de un texto).
dentro = '';
for i = 1:numel(s)
    ch = s(i);
    if isempty(dentro)
        if ch == '%'
            s = s(1:i-1);
            return
        elseif ch == '"'
            dentro = '"';
        elseif ch == ''''
            prev = strtrim(s(1:i-1));
            % tras un nombre, un número o un cierre, la comilla es la traspuesta
            if isempty(prev) || isempty(regexp(prev(end), '[\w\)\]\}''\.]', 'once'))
                dentro = '''';
            end
        end
    elseif ch == dentro
        dentro = '';
    end
end
end
