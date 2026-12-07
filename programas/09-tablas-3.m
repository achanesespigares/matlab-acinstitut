T = table(["Ana"; "Luis"; "Marta"; "Pablo"], [7; 9; 4; 6], 'VariableNames', ["nombre" "nota"]);
aprobados = T(T.nota >= 5, :)
ordenada = sortrows(T, "nota", "descend")
mejor = ordenada.nombre(1)
