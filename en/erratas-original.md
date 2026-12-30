# Erratas del libro en español, vistas al traducirlo

No se ha corregido nada en el original. Cada una dice dónde está, qué dice y qué debería decir.

- **Capítulo 7, sección 3.** «`mean`, `max` o `min` funcionan igual»: `max(notas, 2)` no es el máximo de cada fila, sino comparar cada casilla con 2. La dimensión va en tercer lugar: `max(notas, [], 2)`.
- **Capítulo 9, ejercicio 8.** Pide `T{:, ["ex1" "ex2"]}` «con la tabla de la sección 4», pero la última línea de esa sección borra `ex2`: tal como queda, daría un error. Basta con decir «antes de su última línea».
- **Capítulo 16, visualizador de la sección 3.** Dice que «los dos picos siguen destacando», pero el texto de debajo cuenta que el de 12 Hz (0.37) queda por debajo de uno del ruido, en 25 Hz. Debería decir «el pico de 5 Hz sigue destacando».
