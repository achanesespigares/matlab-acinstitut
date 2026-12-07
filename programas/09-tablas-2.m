T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], 'VariableNames', ["nombre" "nota"]);
notas = T.nota
media = mean(T.nota)
fila = T(2, :)
x = T{2, "nota"}
