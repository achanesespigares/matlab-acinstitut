function comprobar_todo()
% COMPROBAR_TODO  Ejecuta cada comprobaciones/NOMBRE.m (los datos que da el texto de un capítulo)
% y guarda lo que escribe la ventana de comandos en comprobaciones/NOMBRE.txt.
raiz = fileparts(fileparts(mfilename('fullpath')));
f = dir(fullfile(raiz, 'comprobaciones', '*.m'));
for i = 1:numel(f)
    archivo = fullfile(f(i).folder, f(i).name);
    txt = evalc('ejecuta__(archivo)');
    txt = regexprep(txt, '<a [^>]*>|</a>', '');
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
eval(fileread(archivo__));
format short
end

function m = motor()
if exist('OCTAVE_VERSION', 'builtin'), m = ['GNU Octave ' OCTAVE_VERSION]; else, m = ['MATLAB ' version]; end
end
