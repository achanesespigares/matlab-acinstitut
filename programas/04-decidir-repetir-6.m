dia = 'sábado';
switch dia
    case {'sábado', 'domingo'}
        tipo = 'fin de semana';
    otherwise
        tipo = 'laborable';
end
tipo
