function T__f(n, nombre, salidas_pedidas, argumentos)
% T__F  Entra en la función NOMBRE (su cabecera es la línea N): abre su marco, con los argumentos
% que ha recibido (en el orden de la cabecera, ARGUMENTOS), y apunta desde qué línea se la ha
% llamado y cuántas salidas se le piden (su nargout, que la función le pasa).
global TRAZA__
m = struct('nombre', nombre, 'linea', n, 'desde', TRAZA__.actual, ...
    'nargout', salidas_pedidas, 'vars', struct(), 'orden', {{}}, 'todos', {argumentos});
TRAZA__.marcos{end + 1} = m;
TRAZA__.actual = n;
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
paso__('llamada', n, nombres__, valores__, struct());
end
