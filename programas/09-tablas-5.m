grupo = ["A"; "B"; "A"; "B"; "A"];
nota = [7; 5; 9; 6; 8];
T = table(grupo, nota);
R = groupsummary(T, "grupo", "mean", "nota")
