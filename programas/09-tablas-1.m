nombre = ["Ana"; "Luis"; "Marta"];
nota = [7; 9; 6];
edad = [17; 18; 17];
T = table(nombre, nota, edad)
tam = size(T)
vars = T.Properties.VariableNames
