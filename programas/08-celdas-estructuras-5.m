clase(1).nombre = 'Ana';
clase(1).nota = 7;
clase(2).nombre = 'Luis';
clase(2).nota = 9;
n = numel(clase)
todas = [clase.nota]
[~, i] = max(todas);
mejor = clase(i).nombre
