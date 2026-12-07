function d = describe__(x, nivel)
% DESCRIBE__  Un valor para el visualizador: su clase (c), su tamaño (tam), sus elementos exactos
% en orden de columnas (v), cómo los enseña la ventana de comandos uno a uno (vc) y cómo enseña
% disp el valor entero (texto). Una celda o una estructura lleva además lo que tiene dentro (el),
% descrito igual, hasta tres niveles; una estructura, sus campos (campos).
if nargin < 2, nivel = 1; end
MAX = 200;
d = struct('c', class(x), 'tam', size(x));
n = min(numel(x), MAX);
if isnumeric(x) || islogical(x)
    d.v = cell(1, n); d.vc = cell(1, n);
    for i = 1:n
        d.v{i} = exacto(x(i));
        d.vc{i} = corto(x(i));
    end
elseif ischar(x)
    % cada fila tal cual (cellstr quitaría los espacios del final)
    if size(x, 1) == 0
        d.v = {''};
    else
        d.v = cell(1, size(x, 1));
        for i = 1:size(x, 1), d.v{i} = x(i, :); end
    end
elseif isa(x, 'function_handle')
    d.v = {func2str(x)};             % la fórmula, como se escribió (sin espacios)
elseif isstring(x)
    d.v = cell(1, n);
    for i = 1:n
        if ismissing(x(i)), d.v{i} = '<missing>'; else, d.v{i} = char(x(i)); end
    end
elseif isa(x, 'categorical')
    % cada casilla, con el nombre de su categoría
    d.v = cellstr(x(1:n));
    d.v = d.v(:)';
elseif isa(x, 'datetime') || isa(x, 'duration')
    d.v = cellstr(string(x(1:n)));
    d.v = d.v(:)';
elseif isa(x, 'table') && nivel <= 3
    % una tabla: el nombre de cada variable (columna) y la columna entera, descrita (hasta 50 filas)
    d.cols = x.Properties.VariableNames;
    m = min(height(x), 50);
    d.el = cell(1, width(x));
    for j = 1:width(x)
        col = x.(j);
        d.el{j} = describe__(col(1:m, :), nivel + 1);
    end
    if ~isempty(x.Properties.RowNames), d.filas = x.Properties.RowNames(1:m)'; end
elseif isscalar(x) && isa(x, 'matlab.graphics.Graphics') && nivel <= 2
    % un objeto gráfico tiene decenas de propiedades: se describen solo las que dicen cómo se ve
    lista = {'Type', 'Color', 'LineWidth', 'LineStyle', 'Marker', 'XLim', 'YLim'};
    if isvalid(x), d.campos = lista(cellfun(@(c) isprop(x, c), lista)); else, d.campos = {}; d.borrado = 1; end
    d.el = cell(1, numel(d.campos));
    for i = 1:numel(d.campos), d.el{i} = describe__(x.(d.campos{i}), nivel + 1); end
    d.objeto = 1;
    d.handle = 1;
    d.grafico = 1;
elseif isa(x, 'containers.Map')
    % (size de un Map da el número de claves: se dice 1×1, como un objeto)
    d.tam = [1 1];
    % un containers.Map (un handle): sus claves como campos y el valor de cada una
    k = keys(x);
    d.campos = cellfun(@(c) char(string(c)), k, 'UniformOutput', false);
    d.el = cellfun(@(c) describe__(c, nivel + 1), values(x), 'UniformOutput', false);
    d.objeto = 1;
    d.handle = 1;
    d.mapa = 1;
elseif isscalar(x) && isa(x, 'handle') && ~exist('OCTAVE_VERSION', 'builtin') && ~isvalid(x)
    % un objeto handle borrado con delete: el nombre sigue, el objeto ya no
    d.campos = {};
    d.el = {};
    d.objeto = 1;
    d.handle = 1;
    d.borrado = 1;
elseif isa(x, 'MException') && isscalar(x)
    % un error capturado: su identificador y su mensaje (la pila de llamadas cambia con cada ejecución)
    d.campos = {'identifier', 'message'};
    d.el = {describe__(x.identifier, nivel + 1), describe__(x.message, nivel + 1)};
    d.objeto = 1;
    d.excepcion = 1;
elseif isobject(x) && isscalar(x) && ~isa(x, 'dictionary') && nivel <= 3 && ~isempty(properties(x))
    % un objeto de una clase: el valor de cada propiedad pública, como los campos de una estructura
    d.campos = properties(x)';
    d.el = cell(1, numel(d.campos));
    for i = 1:numel(d.campos)
        try
            d.el{i} = describe__(x.(d.campos{i}), nivel + 1);
        catch
            d.el{i} = struct('c', '?', 'tam', [0 0], 'texto', '');
        end
    end
    d.objeto = 1;
    if isa(x, 'handle'), d.handle = 1; end
elseif iscell(x) && nivel <= 3
    % cada casilla, en orden de columnas
    m = min(numel(x), 50);
    d.el = cell(1, m);
    for i = 1:m, d.el{i} = describe__(x{i}, nivel + 1); end
elseif isstruct(x) && nivel <= 3
    d.campos = fieldnames(x)';
    if isscalar(x)                       % el valor de cada campo
        d.el = cell(1, numel(d.campos));
        for i = 1:numel(d.campos), d.el{i} = describe__(x.(d.campos{i}), nivel + 1); end
    else                                 % cada elemento, como una estructura suelta
        m = min(numel(x), 50);
        d.el = cell(1, m);
        for i = 1:m, d.el{i} = describe__(x(i), nivel + 1); end
    end
end
if numel(x) > MAX, d.mas = numel(x); end
if isa(x, 'MException'), t = sprintf('  MException: %s\n  %s\n', x.identifier, x.message); else, t = evalc('disp(x)'); end
t = regexprep(t, '<a [^>]*>|</a>', '');
if numel(t) > 2000, t = [t(1:2000) '…']; end
d.texto = t;
end

function s = corto(y)
% Como enseña la ventana de comandos este único elemento (formato short).
s = strtrim(regexprep(evalc('disp(y)'), '<a [^>]*>|</a>', ''));
end

function s = exacto(y)
% El número exacto, con los dígitos justos para recuperarlo (como repr en Python).
if islogical(y)
    s = sprintf('%d', y);
elseif isinteger(y)
    s = sprintf('%d', y);
elseif ~isreal(y)
    im = imag(y);
    if im < 0 || (im == 0 && 1/im < 0), sg = '-'; else, sg = '+'; end
    s = [exacto(real(y)) sg exacto(abs(im)) 'i'];
elseif isnan(y)
    s = 'NaN';
elseif isinf(y)
    if y > 0, s = 'Inf'; else, s = '-Inf'; end
elseif y == fix(y) && abs(y) < 1e15
    s = sprintf('%d', y);
    if y == 0 && 1/y < 0, s = '-0'; end
else
    for p = 1:17
        s = sprintf('%.*g', p, y);
        if cast(str2double(s), class(y)) == y, break; end
    end
end
end
