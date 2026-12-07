function T__(n)
% T__  Fotografía las variables al terminar la línea N (las del programa o las de la función
% en la que está) y deja una marca en la salida.
% «who» se guarda en el propio programa (en un nombre con __, que la traza no enseña): leído
% directamente, Octave lo dejaría además en ans.
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
paso__('linea', n, nombres__, valores__, struct());
end
