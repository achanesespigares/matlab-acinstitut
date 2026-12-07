function paso__(tipo, n, nombres, valores, extra, principal)
% PASO__  Apunta un paso de la traza y deja su marca en la salida.
%   Las variables (NOMBRES, VALORES) son las del programa principal o, si se está dentro de una
%   función, las de esa llamada: la última de TRAZA__.marcos. Cada paso lleva siempre el estado
%   del programa principal (el último que se vio) y, si hay llamadas abiertas, sus marcos.
%   PRINCIPAL obliga a leerlas como del programa principal (T__err: el error ya ha salido de
%   las funciones, pero sus marcos se quedan en la traza para ver dónde ocurrió).
global TRAZA__
if nargin < 6, principal = isempty(TRAZA__.marcos); end
if principal
    [TRAZA__.est, TRAZA__.ordenp, TRAZA__.todos] = foto__(nombres, valores, TRAZA__.todos);
else
    m = TRAZA__.marcos{end};
    [m.vars, m.orden, m.todos] = foto__(nombres, valores, m.todos);
    TRAZA__.marcos{end} = m;
end
% un objeto handle puede cambiar desde otro ámbito (una función que lo recibe): se vuelve a describir
% en todos los ámbitos, tal como está ahora
TRAZA__.est = refresca__(TRAZA__.est);
for i = 1:numel(TRAZA__.marcos), TRAZA__.marcos{i}.vars = refresca__(TRAZA__.marcos{i}.vars); end
p = struct('tipo', tipo, 'linea', n, 'estado', TRAZA__.est, 'orden', {TRAZA__.ordenp}, 'salida', '');
campos = fieldnames(extra);
for i = 1:numel(campos)
    p.(campos{i}) = extra.(campos{i});
end
if ~isempty(TRAZA__.marcos)
    marcos = cell(1, numel(TRAZA__.marcos));
    for i = 1:numel(marcos)
        m = TRAZA__.marcos{i};
        marcos{i} = struct('nombre', m.nombre, 'linea', m.linea, 'desde', m.desde, ...
            'nargout', m.nargout, 'vars', m.vars, 'orden', {m.orden});
    end
    p.marcos = marcos;
end
% la figura, si hay una abierta (desde el capítulo 12); sin figuras, el paso no lleva el campo
fig = figura__(numel(TRAZA__.pasos) + 2);     % + 2: el paso 1 de la traza es el de inicio
if ~isempty(fig), p.figura = fig; end
TRAZA__.pasos{end + 1} = p;
fprintf('%c%d%c', 1, numel(TRAZA__.pasos), 2);
end
function est = refresca__(est)
global TRAZA__
if ~isstruct(est), return, end
f = fieldnames(est);
for i = 1:numel(f)
    d = est.(f{i});
    if isfield(d, 'hid')
        nuevo = describe__(TRAZA__.handles{d.hid});
        nuevo.hid = d.hid;
        if isfield(d, 'mismo'), nuevo.mismo = d.mismo; end
        est.(f{i}) = nuevo;
    end
end
end
