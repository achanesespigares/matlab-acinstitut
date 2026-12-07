A = table(["Ana"; "Luis"], [7; 9], 'VariableNames', ["nombre" "nota"]);
B = table(["Luis"; "Ana"], [18; 17], 'VariableNames', ["nombre" "edad"]);
C = join(A, B)
M = C{:, ["nota" "edad"]}
A.notas
