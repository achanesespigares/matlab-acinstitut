function T__cap(n, fname, var)
% T__CAP  Una línea del try ha dado un error, y el programa salta al catch de la línea N (en la
% función FNAME, o en el programa principal si FNAME está vacío). Si el error salió de funciones
% llamadas dentro del try, sus llamadas ya no siguen: se cierran sus marcos. VAR es el nombre de la
% variable del catch (catch e), si la hay: de ella salen el mensaje y el identificador.
global TRAZA__
extra = struct('desde', TRAZA__.actual, 'en', '');
antes = numel(TRAZA__.marcos);
if ~isempty(TRAZA__.marcos), dentro = TRAZA__.marcos{end}.nombre; else, dentro = ''; end
if isempty(fname)
    TRAZA__.marcos = {};
else
    while ~isempty(TRAZA__.marcos) && ~strcmp(TRAZA__.marcos{end}.nombre, fname)
        TRAZA__.marcos(end) = [];
    end
end
if numel(TRAZA__.marcos) < antes, extra.en = dentro; end
if ~isempty(var)
    E = evalin('caller', var);
    extra.error = E.message;
    extra.id = E.identifier;
end
TRAZA__.actual = n;
evalin('caller', 'nombres__ = who;');
nombres__ = evalin('caller', 'nombres__');
nombres__ = nombres__(cellfun(@isempty, regexp(nombres__, '__$', 'once')));
valores__ = cell(size(nombres__));
for i__ = 1:numel(nombres__)
    valores__{i__} = evalin('caller', nombres__{i__});
end
paso__('captura', n, nombres__, valores__, extra);
end
