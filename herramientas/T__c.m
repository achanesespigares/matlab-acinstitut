function v = T__c(n, v)
% T__C  Apunta la condición de un if, un elseif o un while de la línea N: su valor y si se cumple
% (como en MATLAB: todas las casillas distintas de cero, y no vacía). Devuelve el valor tal cual,
% para que el if o el while decidan exactamente como sin la traza.
global TRAZA__
TRAZA__.actual = n;
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
[est, orden] = foto__(nombres__, valores__);
cumple = ~isempty(v) && all(v(:) ~= 0);
TRAZA__.pasos{end + 1} = struct('tipo', 'condicion', 'linea', n, 'estado', est, 'orden', {orden}, 'salida', '', ...
    'valor', describe__(v), 'cumple', double(cumple));
fprintf('%c%d%c', 1, numel(TRAZA__.pasos), 2);
end
