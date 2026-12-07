function T__f(n, nombre)
% T__F  Entra en la función NOMBRE (su cabecera es la línea N): abre su marco, con los argumentos
% que ha recibido, y apunta desde qué línea se la ha llamado y cuántas salidas se le piden.
global TRAZA__
% (nargout se guarda en la función con un nombre __: leído directamente, Octave lo dejaría en ans)
evalin('caller', 'nargout__ = nargout;');
m = struct('nombre', nombre, 'linea', n, 'desde', TRAZA__.actual, ...
    'nargout', evalin('caller', 'nargout__'), 'vars', struct(), 'orden', {{}}, 'todos', {{}});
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
