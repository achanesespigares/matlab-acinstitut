---
title: Cómo leer este libro
---

Cada capítulo sigue el mismo recorrido, el del método genético-constructivo:

1. Un **punto de partida** cotidiano.
2. La **pregunta** que lo generaliza.
3. La **idea** mínima que lo sostiene.
4. La **construcción** con código.
5. Las **conexiones** con otros temas.
6. Una **grieta**: algo que el capítulo deja abierto y que lleva al siguiente.

## Las dos rutas

Lo que no es imprescindible va en apartados marcados **A fondo**, con su cápsula negra y un filete a la izquierda. Si sigues la ruta base, puedes ocultarlos con el interruptor que hay al principio de cada capítulo. Así lo que lees nunca da un salto.

```{anywidget} ../widgets/rutas.mjs
{}
```

:::{div}
:class: afondo
Esto es un apartado «A fondo». Si eliges la ruta base, desaparece de la página.
:::

## Los visualizadores

Debajo de los programas clave hay un visualizador. Así se usa:

- **Paso ▶** ejecuta la siguiente línea; **◀** vuelve atrás; **Reproducir** avanza solo.
- La línea marcada con **▶** es la que se acaba de ejecutar.
- En **Memoria** aparece cada variable con su **clase** y su **tamaño**: `double 1×1`, `char 1×4`, `logical 1×5`… En MATLAB todo es una matriz, también un número suelto, que es una matriz de 1 × 1. Un vector es una fila de casillas numeradas **desde 1**. Lo que acaba de cambiar se resalta en vino.
- Las variables de una **función** llevan el borde discontinuo: viven en su propio espacio de trabajo mientras dura la llamada, y después desaparecen.
- Cuando el programa evalúa una condición, la ves en tres tiempos: la expresión, la expresión con los valores de ese momento y el resultado (`1` o `0`, porque en MATLAB verdadero y falso son números lógicos).
- La **tabla de traza** se rellena sola, una fila por vuelta del bucle.

Los programas se ejecutan como en la ventana de comandos de MATLAB. Allí, una línea que **no** termina en punto y coma enseña su resultado (`x = 5`), y una que termina en punto y coma lo calla. La consola del visualizador hace lo mismo.

## Comprobado en MATLAB

Todo el código del libro se ha ejecutado en **MATLAB R2026b**. Cada vez que el libro cambia, GitHub vuelve a ejecutar todos los programas en MATLAB y comprueba que el resultado es el mismo que enseñan los visualizadores. Lo que ves en la página es lo que verás en tu ordenador.

## La misma idea en tres lenguajes

En algunos capítulos hay un recuadro con el mismo problema resuelto en MATLAB, en Python (con NumPy) y en Julia. Sirve para ver qué es propio de MATLAB y qué es común a todos los lenguajes.
