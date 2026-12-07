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
% que acabe de dibujar antes de exportar: la leyenda se coloca después, y sin esto la imagen de un paso
% podía salir sin ella y la del paso siguiente con ella (una figura «nueva» sin que el programa la cambie)
drawnow
tmp = [tempname '.png'];
% la figura entera, sin recortar: el recorte «ajustado» de exportgraphics cambiaba 2 píxeles de
% alto de una máquina a otra con la misma figura (proyecto 26)
exportgraphics(f, tmp, 'Resolution', 150, 'BackgroundColor', 'white', 'Padding', 'figure');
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
