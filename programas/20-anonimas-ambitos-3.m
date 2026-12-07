tasa = 0.21;
p = conIva(100)
q = conIvaMal(100)

function y = conIva(x)
    tasa = 0.10;
    y = x * (1 + tasa);
end

function y = conIvaMal(x)
    y = x * (1 + tasa);
end
