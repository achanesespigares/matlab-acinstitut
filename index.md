---
title: Mirar y ver · MATLAB
subtitle: cómo piensa tu código
---

Un libro para aprender MATLAB viendo cómo piensa cada programa: línea a línea, con la memoria a la vista. Es el sexto de la colección, después de los de Python, R, Julia, SageMath y Lean 4, y está hecho con el mismo método. Cada idea parte de una situación cotidiana, se construye con código y se comprueba visualizando la ejecución.

MATLAB nació para calcular con matrices, y se nota en todo: un número es una matriz de 1 × 1, las operaciones se aplican a vectores enteros de una vez y el álgebra lineal se escribe casi como en la pizarra. Es el lenguaje de buena parte de la ingeniería, de las señales y del control. Este libro cuenta cómo se escribe y qué hace MATLAB por dentro cuando lo escribes.

## Un libro, dos rutas

Como los programas del IB con su nivel medio y su nivel superior, este libro tiene **dos rutas** que conviven en las mismas páginas.

- La **ruta base** es la que sigue todo el mundo: la idea con un ejemplo hecho, el código visualizado paso a paso y los ejercicios. Sirve para clase y para aprender solo.
- Los apartados **A fondo** llevan una cápsula negra. Cuentan cómo funciona MATLAB por dentro y cómo se trabaja con él como profesional. Se pueden saltar sin perder el hilo.

Elige aquí tu ruta. La elección se recuerda en todo el libro, y puedes cambiarla cuando quieras desde cualquier capítulo.

```{anywidget} ./widgets/rutas.mjs
{}
```

## Lo que hay ahora

El libro está completo. Puedes leer [Cómo leer este libro](capitulos/00-como-leer.md) y la parte I entera, [MATLAB como calculadora](capitulos/01-calculadora.md), [Vectores y el operador dos puntos](capitulos/02-vectores.md), [Índices, máscaras y find](capitulos/03-indices-mascaras.md), [Decidir y repetir](capitulos/04-decidir-repetir.md) y [Scripts y funciones](capitulos/05-scripts-funciones.md), la parte II entera, [Texto char y string](capitulos/06-texto.md), [Matrices](capitulos/07-matrices.md), [Celdas y estructuras](capitulos/08-celdas-estructuras.md), [Tablas](capitulos/09-tablas.md) y [Clases propias](capitulos/10-clases.md), y la parte III entera, [Álgebra lineal y la barra invertida](capitulos/11-algebra-lineal.md), [Gráficos](capitulos/12-graficos.md), [Probabilidad y simulación](capitulos/13-probabilidad.md), [Ecuaciones y optimización](capitulos/14-ecuaciones.md), [Ecuaciones diferenciales](capitulos/15-ecuaciones-diferenciales.md) y [Datos, señales y Fourier](capitulos/16-senales-fourier.md), y la parte IV entera, [Vectorizar](capitulos/17-vectorizar.md), [Copia al escribir](capitulos/18-copia-al-escribir.md), [Valor frente a handle](capitulos/19-valor-handle.md), [Funciones anónimas y ámbitos](capitulos/20-anonimas-ambitos.md) y [Precisión y tipos numéricos](capitulos/21-precision.md), y la parte V entera, [Errores y pruebas](capitulos/22-errores-pruebas.md), [Proyectos, paquetes y la ruta](capitulos/23-proyectos-ruta.md), [Live Scripts](capitulos/24-live-scripts.md) y [Rendimiento y paralelismo](capitulos/25-rendimiento.md), y los dos proyectos, [Filtrar una señal de audio](capitulos/26-proyecto-audio.md) y [Un péndulo con control](capitulos/27-proyecto-pendulo.md). También puedes ver el [laboratorio](capitulos/laboratorio.md), para escribir y ejecutar tus propios programas. El plan completo (en negrita, lo que ya está escrito):

| Parte | Capítulos |
|---|---|
| I · Primeros pasos | **MATLAB como calculadora** · **Vectores y el operador dos puntos** · **Índices, máscaras y `find`** · **Decidir y repetir** · **Scripts y funciones** |
| II · Estructuras de datos | **Texto: `char` y `string`** · **Matrices** · **Celdas y estructuras** · **Tablas** · **Clases propias** |
| III · Cálculo científico | **Álgebra lineal y `\`** · **Gráficos** · **Probabilidad y simulación** · **Ecuaciones y optimización** · **Ecuaciones diferenciales** · **Datos, señales y Fourier** |
| IV · MATLAB por dentro | **Vectorizar** · **Copia al escribir** · **Valor frente a `handle`** · **Funciones anónimas y ámbitos** · **Precisión y tipos numéricos** |
| V · Trabajar como profesional | **Errores y pruebas** · **Proyectos, paquetes y la ruta** · **Live Scripts** · **Rendimiento y paralelismo** |
| Proyectos | **Filtrar una señal de audio** · **Un péndulo con control** |

El libro usa solo MATLAB base, sin toolboxes: todo lo que hay aquí funciona con cualquier licencia, también con la de estudiante y con MATLAB Online.

:::{note} Cómo citar este libro
Chanes Espigares, A. (2026). *Mirar y ver · MATLAB · cómo piensa tu código* (versión 0.1.0). AC Institut. [https://doi.org/10.5281/zenodo.25641908](https://zenodo.org/records/25641908)

Esa versión está guardada en Zenodo y no cambia. Para recomendar el libro, usa [https://doi.org/10.5281/zenodo.25641907](https://zenodo.org/records/25641907), que lleva siempre a la última.
:::

:::{note} Licencia
Texto, diagramas, diseño y laboratorio: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es) © Antonio Chanes Espigares. Además, los programas de ejemplo del libro y del laboratorio pueden copiarse, modificarse y compartirse libremente para aprender o enseñar.
:::
