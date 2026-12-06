function salida__ = correr__(codigo__)
% CORRER__  Ejecuta el programa instrumentado en un espacio de trabajo limpio (el suyo),
% como si se escribiera en la ventana de comandos. Sus propias variables acaban en __ y
% la traza no las enseña.
salida__ = evalc(codigo__);
end
