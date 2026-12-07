nota = 7.5;
if nota >= 9
    calificacion = 'sobresaliente';
elseif nota >= 7
    calificacion = 'notable';
elseif nota >= 5
    calificacion = 'aprobado';
else
    calificacion = 'suspenso';
end
disp(calificacion)
