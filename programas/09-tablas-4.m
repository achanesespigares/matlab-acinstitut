T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], [8; 6; 9], 'VariableNames', ["nombre" "ex1" "ex2"]);
T.media = (T.ex1 + T.ex2) / 2
T.aprobado = T.media >= 7
T.ex2 = []
