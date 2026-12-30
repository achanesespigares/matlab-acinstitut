# Erratas del libro en español, vistas al traducirlo

No se ha corregido nada en el original. Cada una dice dónde está, qué dice y qué debería decir.

- **Capítulo 7, sección 3.** «`mean`, `max` o `min` funcionan igual»: `max(notas, 2)` no es el máximo de cada fila, sino comparar cada casilla con 2. La dimensión va en tercer lugar: `max(notas, [], 2)`.
- **Capítulo 9, ejercicio 8.** Pide `T{:, ["ex1" "ex2"]}` «con la tabla de la sección 4», pero la última línea de esa sección borra `ex2`: tal como queda, daría un error. Basta con decir «antes de su última línea».
- **Capítulo 16, visualizador de la sección 3.** Dice que «los dos picos siguen destacando», pero el texto de debajo cuenta que el de 12 Hz (0.37) queda por debajo de uno del ruido, en 25 Hz. Debería decir «el pico de 5 Hz sigue destacando».
- **Capítulo 1, sección 1.** «Un detalle que no tiene ningún otro lenguaje de la colección»: en la consola de Julia, un punto y coma al final también calla el resultado. En inglés está tal cual.
- **Capítulo 5, sección 5.** La función de ejemplo se llama `area`, como la función de MATLAB que dibuja áreas: el propio libro avisa en otros sitios de no tapar nombres. En inglés, `rectArea`.
- **Capítulo 25, visualizador de la sección 1.** En la última vuelta de fuera, `j` recibe un vector vacío y la narración dice «`j` vale ahora .», sin nada. En inglés dice `[]`.
- **Capítulo 26, punto de partida.** «La red eléctrica, que en Europa cambia de sentido 50 veces por segundo»: son 50 ciclos por segundo, y en cada ciclo cambia de sentido dos veces. En inglés, «goes back and forth 50 times a second».
- **Capítulo 27, solucionario.** Los ejercicios 7 y 8 van dentro de un bloque «A fondo», pero sus respuestas, no.
