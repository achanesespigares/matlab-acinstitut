function T__err(E)
% T__ERR  El programa se ha detenido con un error en la línea que estaba empezando.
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
TRAZA__.pasos{end + 1} = struct('tipo', 'error', 'linea', TRAZA__.actual, 'estado', est, 'orden', {orden}, ...
    'salida', '', 'error', E.message, 'id', E.identifier);
fprintf('%c%d%c', 1, numel(TRAZA__.pasos), 2);
end
