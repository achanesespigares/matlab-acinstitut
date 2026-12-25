# Mirar y ver · MATLAB · cómo piensa tu código

[![DOI](https://zenodo.org/badge/github/1486285781.svg)](https://doi.org/10.5281/zenodo.25641907)

Aprender MATLAB viendo cómo se ejecuta cada programa, línea a línea y con la memoria a la vista. Es el sexto libro de la colección, después de los de Python, R, Julia, SageMath y Lean 4. Está hecho con Jupyter Book 2 (motor MyST) y se publica en GitHub Pages.

## Las dos rutas

Cada capítulo tiene una **ruta base** (para el aula y el autoestudio) y apartados **A fondo** (cómo funciona MATLAB por dentro y cómo se trabaja como profesional), como los niveles SL y HL del IB. Un apartado «A fondo» se escribe así:

```markdown
:::{div}
:class: afondo
### 4 · Cómo guarda MATLAB un número
…
:::
```

Si el apartado lleva dentro otra directiva (un bloque de código, un visualizador), se abre y se cierra con `::::{div}`. El interruptor `widgets/rutas.mjs`, al principio de cada capítulo, oculta o muestra esos bloques. La elección se recuerda en el navegador.

## Comprobado en MATLAB de verdad

El libro usa solo MATLAB base, sin toolboxes. El código se escribe y se prueba con GNU Octave, y en cada push GitHub instala **MATLAB R2026b** (`matlab-actions/setup-matlab@v3`) y vuelve a ejecutar los programas (`.github/workflows/matlab.yml`). En un repositorio público, la acción de MathWorks licencia MATLAB sola; por eso este repositorio tiene que seguir siendo público.

## Estructura

```
myst.yml                  configuración e índice del libro
index.md                  portada
capitulos/                un fichero por capítulo
widgets/rutas.mjs         el interruptor de las dos rutas
herramientas/             el generador de trazas y las comprobaciones con MATLAB
datos/trazas/             las trazas de los visualizadores
estilo/ac-institut.css    piel AC Institut (vino, Montserrat, Arimo, IBM Plex Mono) y cápsulas «A fondo»
.github/workflows/        publicación en GitHub Pages y comprobación con MATLAB
```

## Trabajar con el libro

Requisitos: Node 18 o superior y, para las trazas, GNU Octave o MATLAB.

```bash
npm ci                    # instala MyST en la versión fijada
npx myst start            # vista previa local
npx myst build --html     # construye la web en _build/html
```

## Cómo citarlo

Chanes Espigares, A. (2026). *Mirar y ver · MATLAB · cómo piensa tu código* (versión 0.1.0). AC Institut. <https://doi.org/10.5281/zenodo.25641908>

Ese DOI lleva siempre a la 0.1.0. Para recomendar el libro en general, usa <https://doi.org/10.5281/zenodo.25641907>, que lleva a la última versión.

## Licencia

Texto, diagramas, diseño y laboratorio: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es) © Antonio Chanes Espigares. Además, los programas de ejemplo del libro y del laboratorio pueden copiarse, modificarse y compartirse libremente para aprender o enseñar.
