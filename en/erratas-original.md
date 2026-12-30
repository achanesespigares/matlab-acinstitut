# Erratas del libro en español, vistas al traducirlo

No se ha corregido nada en el original. Cada una dice dónde está, qué dice y qué debería decir.

- **Capítulo 7, sección 3.** «`mean`, `max` o `min` funcionan igual»: `max(notas, 2)` no es el máximo de cada fila, sino comparar cada casilla con 2. La dimensión va en tercer lugar: `max(notas, [], 2)`.
- **Capítulo 9, ejercicio 8.** Pide `T{:, ["ex1" "ex2"]}` «con la tabla de la sección 4», pero la última línea de esa sección borra `ex2`: tal como queda, daría un error. Basta con decir «antes de su última línea».
