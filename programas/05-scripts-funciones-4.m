texto = califica(9.5)
texto = califica(4)

function t = califica(n)
    if n >= 9
        t = 'excelente';
        return
    end
    if n >= 5
        t = 'aprobado';
    else
        t = 'suspenso';
    end
end
