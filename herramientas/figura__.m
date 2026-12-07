function nombre = figura__(k)
% FIGURA__  La figura del paso K, si hay una abierta: el nombre de su imagen en datos/figuras.
%   Cada paso exporta la figura actual a PNG. Si la imagen es igual a la del paso anterior, el
%   paso lleva el mismo nombre y no se escribe otra; si ha cambiado, se guarda como
%   NOMBRE-K.png. Sin figuras abiertas (o en Octave sin gráficos), devuelve ''.
global TRAZA__
nombre = '';
if exist('OCTAVE_VERSION', 'builtin'), return, end
f = get(groot, 'CurrentFigure');
if isempty(f), return, end
tmp = [tempname '.png'];
exportgraphics(f, tmp, 'Resolution', 150, 'BackgroundColor', 'white');
A = imread(tmp);
delete(tmp);
if isequal(A, TRAZA__.figdatos)
    nombre = TRAZA__.fignombre;
    return
end
nombre = sprintf('%s-%d.png', TRAZA__.nombre, k);
carpeta = fullfile(TRAZA__.raiz, 'datos', 'figuras');
if ~exist(carpeta, 'dir'), mkdir(carpeta); end
% con una fecha fija dentro (imwrite pone la de ahora): la misma imagen da el mismo archivo
imwrite(A, fullfile(carpeta, nombre), 'ImageModTime', datenum(2026, 1, 1));
TRAZA__.figdatos = A;
TRAZA__.fignombre = nombre;
end
