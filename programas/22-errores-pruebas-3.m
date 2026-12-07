datos = {"7", "x", 4};
total = 0;
for k = 1:numel(datos)
    try
        total = total + numero(datos{k});
    catch e
        if strcmp(e.identifier, "numero:noEsNumero")
            fprintf("Salto el dato %d: %s\n", k, e.message)
        else
            rethrow(e)
        end
    end
end
total

function n = numero(d)
    if isnumeric(d)
        n = d;
    else
        n = str2double(d);
        if isnan(n)
            error("numero:noEsNumero", "'%s' no es un número.", d)
        end
    end
end
