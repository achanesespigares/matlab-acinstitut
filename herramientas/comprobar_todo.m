function comprobar_todo()
% COMPROBAR_TODO  Ejecuta cada comprobaciones/NOMBRE.m (los datos que da el texto de un capítulo)
% y guarda lo que escribe la ventana de comandos en comprobaciones/NOMBRE.txt.
raiz = fileparts(fileparts(mfilename('fullpath')));
f = dir(fullfile(raiz, 'comprobaciones', '*.m'));
for i = 1:numel(f)
    archivo = fullfile(f(i).folder, f(i).name);
    txt = evalc('ejecuta__(archivo)');
    txt = regexprep(txt, '<a [^>]*>|</a>', '');
    % un aviso: solo «Warning: …», sin la pila de llamadas, que cambia en cada ejecución
    txt = regexprep(txt, '\[\x08(Warning: .*?)\]\x08 *\n(\[\x08> In .*?\]\x08 *\n)?', '$1\n');
    % en GitHub no hay tarjeta gráfica, y MATLAB avisa al abrir la primera figura: no es del programa
    txt = regexprep(txt, 'Warning: Graphics acceleration hardware is unavailable\..*?System Requirements\.\n', '');
    fid = fopen([archivo(1:end-2) '.txt'], 'w', 'n', 'UTF-8');
    fprintf(fid, '%% %s\n%s', motor(), txt);
    fclose(fid);
    fprintf('%s comprobado\n', f(i).name);
end
end

function ejecuta__(archivo__)
% en su propio espacio de trabajo, con el formato de siempre. (run no sirve: el nombre del
% archivo empieza por un número, y MATLAB no lo acepta como nombre de un programa)
format short
texto__ = fileread(archivo__);
if isempty(regexp(texto__, '(^|\n)\s*function\s', 'once'))
    eval(texto__);
else
    % eval no puede definir funciones: con funciones locales, se copia como guion con un nombre
    % válido en una carpeta temporal y se ejecuta por su nombre (en este mismo espacio de trabajo)
    carpeta__ = tempname;
    mkdir(carpeta__);
    [~, guion__] = fileparts(archivo__);
    guion__ = ['c__' regexprep(guion__, '\W', '_')];
    if exist('OCTAVE_VERSION', 'builtin')       % Octave: las funciones, antes de usarlas
        i__ = regexp(texto__, '(^|\n)\s*function\s', 'once');
        texto__ = sprintf('octave__ = 1;\n%s\n%s', texto__(i__:end), texto__(1:i__ - 1));
    end
    fid__ = fopen(fullfile(carpeta__, [guion__ '.m']), 'w', 'n', 'UTF-8');
    fprintf(fid__, '%s', texto__);
    fclose(fid__);
    addpath(carpeta__);
    eval(guion__);
    rmpath(carpeta__);
    clear(guion__);
    delete(fullfile(carpeta__, [guion__ '.m']));
    rmdir(carpeta__);
end
format short
end

function m = motor()
if exist('OCTAVE_VERSION', 'builtin'), m = ['GNU Octave ' OCTAVE_VERSION]; else, m = ['MATLAB ' version]; end
end
