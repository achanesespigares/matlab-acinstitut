% Capítulo 9 · Tablas: cada dato del texto, comprobado.
nombre = ["Ana"; "Luis"; "Marta"]; nota = [7; 9; 6]; edad = [17; 18; 17];
T = table(nombre, nota, edad); size(T), T.Properties.VariableNames, class(T.Properties.VariableNames)
size(table([1 2 3], [4 5 6]))
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], 'VariableNames', ["nombre" "nota"]);
size(T.nota), mean(T.nota), class(T(2, :)), size(T(2, :)), T{2, "nota"}, class(T{2, "nota"})
class(T(1, "nombre")), class(T{1, "nombre"}), T.nombre(1)
T = table(["Ana"; "Luis"; "Marta"; "Pablo"], [7; 9; 4; 6], 'VariableNames', ["nombre" "nota"]);
height(T(T.nota >= 5, :)), sortrows(T, "nota", "descend"), sum(T.nota < 5), sortrows(T, "nombre")
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], [8; 6; 9], 'VariableNames', ["nombre" "ex1" "ex2"]);
T.media = (T.ex1 + T.ex2) / 2; T.media', class(T.media >= 7)
T{:, ["ex1" "ex2"]}, mean(T{:, ["ex1" "ex2"]})
try, T{:, ["nombre" "ex1"]}, catch e, disp(e.identifier), disp(e.message), end
grupo = ["A"; "B"; "A"; "B"; "A"]; nota = [7; 5; 9; 6; 8];
R = groupsummary(table(grupo, nota), "grupo", "mean", "nota")
R.Properties.VariableNames
groupsummary(table(grupo, nota), "grupo", "min", "nota")
fid = fopen('notas_c.csv', 'w'); fprintf(fid, 'nombre,nota\nAna,7\nLuis,9\nMarta,6\n'); fclose(fid);
T2 = readtable('notas_c.csv'); class(T2.nombre), class(T2.nota)
T3 = readtable('notas_c.csv', 'TextType', 'string'); class(T3.nombre)
delete('notas_c.csv')
A = table(["Ana"; "Luis"], [7; 9], 'VariableNames', ["nombre" "nota"]);
B = table(["Luis"; "Ana"], [18; 17], 'VariableNames', ["nombre" "edad"]);
C = join(A, B), C{:, ["nota" "edad"]}
try, A.notas, catch e, disp(e.identifier), disp(e.message), end
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], 'VariableNames', ["nombre" "nota"]);
T = [T; table("Pablo", 8, 'VariableNames', ["nombre" "nota"])]; height(T)
dia = ["lun"; "mar"; "mie"]; maxima = [18; 21; 19]; minima = [9; 11; 12];
Tt = table(dia, maxima, minima); Tt.amplitud = Tt.maxima - Tt.minima; Tt.amplitud'
