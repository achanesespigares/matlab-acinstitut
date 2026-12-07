r1 = raiz(9)
try
    r2 = raiz(-4)
catch e
    disp(e.identifier)
    disp(e.message)
end

function r = raiz(x)
    if x < 0
        error("raiz:negativo", "No hay raíz real de %g.", x)
    end
    r = sqrt(x);
end
