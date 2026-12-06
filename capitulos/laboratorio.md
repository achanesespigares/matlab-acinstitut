---
title: Laboratorio
subtitle: Tu propio MATLAB, paso a paso, en el navegador (en construcción)
---

En los otros libros de la colección, el laboratorio ejecuta tu código en el propio navegador y lo dibuja paso a paso, como los visualizadores de los capítulos. MATLAB es un programa de pago y no hay un MATLAB para el navegador que se pueda meter en una página. Así que lo vamos a construir nosotros: un **intérprete propio** que lea tu programa, lo ejecute siguiendo las reglas de MATLAB y te lo enseñe paso a paso. Este laboratorio tiene **lo máximo que se puede tener hoy**, e irá creciendo con el libro.

:::{important} Lo que hay hoy
| | Qué es | Estado |
|---|---|---|
| **MATLAB en el navegador** | Tu programa, ejecutado y dibujado aquí mismo, como en los capítulos | En construcción: crecerá con cada capítulo |
| **MATLAB Online** | MATLAB de verdad, completo, en la web de MathWorks | Funciona, con una cuenta de MathWorks |
| **GNU Octave** | Un programa libre y gratuito que entiende casi todo el lenguaje de MATLAB | Funciona, con las diferencias que se avisan en cada capítulo |
:::

## 1 · MATLAB en el navegador

Aquí irá el intérprete. Lo construimos capítulo a capítulo: cada vez que el libro crezca, el laboratorio entenderá lo que se haya enseñado. Para que no se aparte ni un milímetro de MATLAB, cada programa del libro se ejecutará con el intérprete y con MATLAB de verdad, y las dos ejecuciones se compararán paso a paso: variables, clases, tamaños, consola y errores. Cuando algo no lo sepa hacer, **lo dirá** y te mandará a MATLAB Online, en lugar de inventarse un resultado.

## 2 · MATLAB Online

[MATLAB Online](https://matlab.mathworks.com) es MATLAB completo dentro del navegador, en los ordenadores de MathWorks. Hace falta una cuenta de MathWorks. Si tu centro de estudios tiene licencia de campus, entra con el correo del centro y lo tendrás completo.

Los programas del libro se pueden copiar y pegar tal cual en la ventana de comandos. En los capítulos, además, habrá un botón para abrir cada programa directamente en MATLAB Online.

## 3 · GNU Octave

[GNU Octave](https://octave.org) es un programa libre que entiende casi todo el lenguaje de MATLAB. Se instala en Windows, macOS y Linux desde su [página de descargas](https://octave.org/download), y sirve para seguir la mayor parte del libro sin licencia.

No es MATLAB, y hay diferencias. Las más importantes para este libro:

- Octave no tiene el tipo `string` ni las tablas (`table`), que se ven en los capítulos 6 y 9.
- Algunas funciones admiten menos opciones: en Octave, `round(3.14159, 2)` es un error, porque su `round` solo redondea al entero.
- En Octave, `"hola"` es un texto de la clase `char`; en MATLAB es un `string`.
- La consola enseña los resultados con otro formato: donde MATLAB escribe `x =`, una línea en blanco y el valor, Octave escribe `x = 5` en una sola línea.

Cada capítulo avisa de lo que no funcione igual en Octave.
