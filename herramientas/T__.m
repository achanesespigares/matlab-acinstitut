function T__(n)
% T__  Fotografía las variables del programa al terminar la línea N y deja una marca en la salida.
global TRAZA__
% «who» se guarda en el propio programa (en un nombre con __, que la traza no enseña): leído
% directamente, Octave lo dejaría además en ans.
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
[est, orden] = foto__(nombres__, valores__);
TRAZA__.pasos{end + 1} = struct('tipo', 'linea', 'linea', n, 'estado', est, 'orden', {orden}, 'salida', '');
fprintf('%c%d%c', 1, numel(TRAZA__.pasos), 2);
end
