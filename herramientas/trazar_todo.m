function trazar_todo()
% TRAZAR_TODO  Traza todos los programas de programas/ (los saca de los capítulos herramientas/extraer.py).
raiz = fileparts(fileparts(mfilename('fullpath')));
f = dir(fullfile(raiz, 'programas', '*.m'));
for i = 1:numel(f)
    trazar(f(i).name(1:end-2));
end
end
