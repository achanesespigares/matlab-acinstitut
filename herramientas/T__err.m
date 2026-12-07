function T__err(E)
% T__ERR  El programa se ha detenido con un error en la línea que estaba empezando. Si ocurrió
% dentro de una función, sus marcos se quedan en el paso: se ve en qué llamada fue.
global TRAZA__
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
paso__('error', TRAZA__.actual, nombres__, valores__, struct('error', E.message, 'id', E.identifier), true);
end
