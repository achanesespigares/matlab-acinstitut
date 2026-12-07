notas = [6.5 8 -1 4 9.5];
for k = 1:numel(notas)
    if notas(k) < 0
        disp('Nota no válida: me detengo')
        break
    end
    fprintf('Examen %d: %.1f\n', k, notas(k))
end
