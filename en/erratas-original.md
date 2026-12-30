# Erratas del libro en español, vistas al traducirlo

No se ha corregido nada en el original. Cada una dice dónde está, qué dice y qué debería decir.

- **Capítulo 7, sección 3.** «`mean`, `max` o `min` funcionan igual»: `max(notas, 2)` no es el máximo de cada fila, sino comparar cada casilla con 2. La dimensión va en tercer lugar: `max(notas, [], 2)`.
