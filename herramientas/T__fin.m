function T__fin(n, salidas)
% T__FIN  La función sale (por su «end» de la línea N o por un return): apunta sus variables al
% salir y qué salidas devuelve, cierra su marco y vuelve a la línea desde la que se la llamó.
global TRAZA__
TRAZA__.actual = n;
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
paso__('devuelve', n, nombres__, valores__, struct('salidas', {salidas}));
TRAZA__.actual = TRAZA__.marcos{end}.desde;
TRAZA__.marcos(end) = [];
end
