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

TRAZA__ = struct('pasos', {{}}, 'actual', 0, 'todos', {{}}, 'est', struct(), 'ordenp', {{}}, 'marcos', {{}}, ...
    'nombre', nombre, 'raiz', raiz, 'figdatos', [], 'fignombre', '', 'handles', {{}});
% las figuras: ninguna abierta al empezar, y fuera las imágenes viejas de este programa
figuras = fullfile(raiz, 'datos', 'figuras');
if exist(figuras, 'dir'), delete(fullfile(figuras, [nombre '-*.png'])); end
if ~exist('OCTAVE_VERSION', 'builtin')
    close all force
    % un tamaño pensado para el móvil: la imagen se ve a lo ancho de la pantalla y el texto se lee
    set(groot, 'defaultFigurePosition', [100 100 440 340]);
    set(groot, 'defaultAxesFontSize', 12);
end
[c, hay_funciones] = instrumenta(lineas);
% un programa de un proyecto (programas/NOMBRE.carpeta dice cuál) se ejecuta en la carpeta del
% proyecto y con el proyecto abierto, como lo ejecutaría el lector: su ruta, sus datos
antes = pwd; proyecto = [];
if exist(fullfile(raiz, 'programas', [nombre '.carpeta']), 'file')
    cd(fullfile(raiz, strtrim(fileread(fullfile(raiz, 'programas', [nombre '.carpeta'])))));
    if ~exist('OCTAVE_VERSION', 'builtin') && exist('matlab.toml', 'file'), proyecto = openProject(pwd); end
end
if hay_funciones
    % eval no puede definir funciones: el programa instrumentado se escribe en un guion con sus
    % funciones locales, en una carpeta temporal, y se ejecuta por su nombre (en el mismo sitio)
    carpeta = tempname;
    mkdir(carpeta);
    guion = ['p__' regexprep(nombre, '\W', '_')];
    fid = fopen(fullfile(carpeta, [guion '.m']), 'w', 'n', 'UTF-8');
    fprintf(fid, '%s\n', c);
    fclose(fid);
    addpath(carpeta);
    salida = correr__(guion);
    rmpath(carpeta);
    clear(guion);
    delete(fullfile(carpeta, [guion '.m']));
    rmdir(carpeta);
else
    salida = correr__(c);
end
if ~isempty(proyecto), close(proyecto); end
cd(antes);
if ~exist('OCTAVE_VERSION', 'builtin'), close all force, end
salida = regexprep(salida, '<a [^>]*>|</a>', '');      % los enlaces de ayuda de la ventana de comandos
% un aviso (warning) sale como «[\bWarning: …]\b» con la pila de llamadas de la herramienta debajo:
% se deja solo «Warning: …», como lo ve quien ejecuta el programa
salida = regexprep(salida, '\[\x08(Warning: .*?)\]\x08 *\n(\[\x08> In .*?\]\x08 *\n)?', '$1\n');
% en GitHub no hay tarjeta gráfica, y MATLAB avisa al abrir la primera figura: no es del programa
salida = regexprep(salida, 'Warning: Graphics acceleration hardware is unavailable\..*?System Requirements\.\n', '');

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

function [c, hay_funciones] = instrumenta(lineas)
% Cada línea con código: «T__a(n); código, T__(n);» (con «;» en vez de «,» si la línea ya
% acababa en punto y coma, para no cambiar lo que MATLAB enseña en la consola).
% Las líneas de control se reescriben aparte (una instrucción por línea, como en el libro):
%   if c / elseif c / while c  →  la condición pasa por T__c, que la apunta y la devuelve tal cual
%   for k = v                  →  «for k = v, T__(n);»: un paso al empezar cada vuelta
%   else / otherwise / case x  →  un paso al entrar en la rama
%   break / continue / return  →  un paso justo antes de saltar
%   end / switch x / try       →  sin paso
%   catch e                    →  un paso al entrar (T__cap), con el error que se ha capturado
% Las funciones locales (al final, como en un guion de MATLAB) se copian con dos marcas más:
%   tras la cabecera (y tras su bloque arguments, si lo tiene)  →  T__f: se entra en la función
%   antes de su «end» y de cada return                         →  T__fin: se sale de ella
principal = {};
funciones = {};
fn = [];
for n = 1:numel(lineas)
    t = strtrim(sin_comentario(lineas{n}));
    pal = regexp(t, '^[a-z]+', 'match', 'once');
    if isempty(fn)
        if strcmp(pal, 'function')
            fn = cabecera(t, n);
            funciones{end + 1} = t; %#ok<AGROW>
        else
            principal{end + 1} = instrumenta_linea(t, pal, n, []); %#ok<AGROW>
        end
        continue
    end
    if strcmp(fn.estado, 'argumentos')          % el bloque arguments va tal cual
        funciones{end + 1} = t; %#ok<AGROW>
        if strcmp(t, 'end')
            fn.estado = 'cuerpo';
            funciones{end + 1} = entrada(fn); %#ok<AGROW>
        end
        continue
    end
    if strcmp(fn.estado, 'cabecera')
        if isempty(t)
            continue
        elseif strcmp(t, 'arguments')
            fn.estado = 'argumentos';
            funciones{end + 1} = t; %#ok<AGROW>
            continue
        end
        fn.estado = 'cuerpo';
        funciones{end + 1} = entrada(fn); %#ok<AGROW>
    end
    if any(strcmp(pal, {'if', 'for', 'while', 'switch', 'try', 'parfor'}))
        fn.abiertos = fn.abiertos + 1;
    elseif any(strcmp(t, {'end', 'end;'}))
        if fn.abiertos == 0                     % el end de la función
            funciones{end + 1} = sprintf('T__fin(%d, %s);', n, celda(fn.salidas)); %#ok<AGROW>
            funciones{end + 1} = 'end'; %#ok<AGROW>
            fn = [];
            continue
        end
        fn.abiertos = fn.abiertos - 1;
    end
    funciones{end + 1} = instrumenta_linea(t, pal, n, fn); %#ok<AGROW>
end
hay_funciones = ~isempty(funciones);
cuerpo = sprintf('try\n%s\ncatch E__\nT__err(E__);\nend', strjoin(principal, newline));
if ~hay_funciones
    c = cuerpo;
elseif exist('OCTAVE_VERSION', 'builtin')
    % en Octave, un guion no puede empezar por una función y las define antes de usarlas
    % (la primera instrucción no deja nada a la vista: un «1;» dejaría ans)
    c = sprintf('octave__ = 1;\n%s\n%s', strjoin(funciones, newline), cuerpo);
else
    c = sprintf('%s\n%s', cuerpo, strjoin(funciones, newline));
end
end

function fn = cabecera(t, n)
% function [a, b] = nombre(x, y)  →  el nombre y las salidas
% (en dos pasos: MATLAB no da los grupos que quedan dentro de un grupo opcional)
resto = strtrim(t(9:end));
igual = regexp(resto, '^[^(]*?=', 'match', 'once');            % «[a, b] =» o «m =», si hay salidas
salidas = regexp(igual, '\w+', 'match');
tras = resto(numel(igual) + 1:end);
nombre = regexp(tras, '\w+', 'match', 'once');
args = regexp(regexp(tras, '\((.*)\)', 'match', 'once'), '\w+', 'match');
fn = struct('nombre', nombre, 'linea', n, 'salidas', {salidas}, 'args', {args}, 'estado', 'cabecera', 'abiertos', 0);
end

function s = entrada(fn)
% nargout se pasa desde la propia función (leído con evalin, MATLAB da 0); los argumentos, en el
% orden de la cabecera, para que el visualizador los enseñe en ese orden
s = sprintf('T__f(%d, ''%s'', nargout, %s);', fn.linea, fn.nombre, celda(fn.args));
end

function s = celda(nombres)
if isempty(nombres)
    s = '{}';
else
    s = ['{' strjoin(strcat('''', nombres, ''''), ', ') '}'];
end
end

function s = instrumenta_linea(t, pal, n, fn)
if isempty(t)
    s = '';
elseif any(strcmp(pal, {'if', 'while'})) && numel(t) > numel(pal) && isspace(t(numel(pal) + 1))
    s = sprintf('T__a(%d); %s T__c(%d, %s)', n, pal, n, strtrim(t(numel(pal) + 1:end)));
elseif strcmp(pal, 'elseif')
    s = sprintf('elseif T__c(%d, %s)', n, strtrim(t(7:end)));
elseif strcmp(pal, 'for')
    s = sprintf('T__a(%d); %s, T__(%d);', n, t, n);
elseif any(strcmp(t, {'else', 'otherwise'})) || strcmp(pal, 'case')
    s = sprintf('%s, T__a(%d); T__(%d);', t, n, n);
elseif strcmp(t, 'return') && ~isempty(fn)
    s = sprintf('T__a(%d); T__fin(%d, %s); return', n, n, celda(fn.salidas));   % un solo paso: el de salir
elseif any(strcmp(t, {'break', 'continue', 'return'}))
    s = sprintf('T__a(%d); T__(%d); %s', n, n, t);
elseif any(strcmp(t, {'end', 'try'})) || strcmp(pal, 'switch')
    s = t;
elseif strcmp(pal, 'catch')
    % catch e  →  un paso al entrar: T__cap cierra las llamadas de las que salió el error
    if isempty(fn), nom = ''; else, nom = fn.nombre; end
    s = sprintf('%s, T__cap(%d, ''%s'', ''%s'');', t, n, nom, strtrim(t(6:end)));
elseif t(end) == ';'
    s = sprintf('T__a(%d); %s T__(%d);', n, t, n);
else
    s = sprintf('T__a(%d); %s, T__(%d);', n, t, n);
end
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
