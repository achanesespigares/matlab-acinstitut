fid = fopen('notas.csv', 'w');
fprintf(fid, 'nombre,nota\nAna,7\nLuis,9\nMarta,6\n');
fclose(fid);
T = readtable('notas.csv')
clase = class(T.nombre)
delete('notas.csv')
