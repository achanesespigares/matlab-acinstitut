# Erratas del libro en español, vistas al traducirlo

No se ha corregido nada en el original. Cada una dice dónde está, qué dice y qué debería decir. En inglés ya van corregidas, salvo las que dicen lo contrario.

## Las que más importan

- **Capítulo 27, sección 3.** «Vuelve a la vertical en menos de un cuarto de segundo […] una oscilación de unos 0,85 s de periodo»: vuelve en 0,28 s, y el periodo es de 1,14 s (0,85 s es el segundo cruce por la vertical). Lo dan la simulación, la teoría, 2π/√(40 − 9,81), y la propia figura de MATLAB.
- **Capítulo 7, sección 3.** «`mean`, `max` o `min` funcionan igual»: `max(notas, 2)` no es el máximo de cada fila, sino comparar cada casilla con 2. La dimensión va en tercer lugar: `max(notas, [], 2)`.
- **Capítulo 10, sección 3.** «Con la clase, los cambios pasan por sus métodos, y los métodos ponen las reglas»: las propiedades de `Cuenta` son públicas, y `a.saldo = -1000` funciona. Para que sea verdad hace falta `properties (SetAccess = private)`, que el libro no nombra. En inglés solo está suavizado.
- **Capítulo 11, sección 3.** El rango, «el número de filas que no se pueden sacar combinando las otras», daría 0 con la matriz del ejemplo. Son las filas que quedan al quitar las que se sacan de las otras.
- **Capítulo 11, sección 7.** El error, 4·10⁻⁷, es miles de millones de veces el redondeo, no millones.
- **Capítulo 14, La idea.** «Con unas 15 cifras buenas» vale para `fzero`; `fminbnd` da unas 6 (5.4192701 en vez de 5.4192607).
- **Capítulo 17, sección 4 y La grieta.** «Cada vez que crece, MATLAB tiene que buscar sitio y copiar»: con 100 000 casillas serían 40 GB, y tarda 5 ms. «Puede tener que», como dice el capítulo 2.
- **Capítulo 19, sección 3.** Pasar un handle no es «la única manera» de que una función cambie algo de fuera: también lo hacen las funciones anidadas y `global`, del capítulo 20.
- **Capítulo 20, sección 3.** «Crear dentro una función anónima»: dentro no está la tasa; hay que crearla fuera.

## Las demás

- **Capítulo 0.** El panel del visualizador se llama «Espacio de trabajo», no «Memoria»; las variables de una función van en un marco con el borde continuo, y la condición dice «verdadera» o «falsa», no `1` o `0`.
- **Laboratorio.** Dice que cada capítulo avisa de lo que cambia en Octave, pero solo lo hace el 1. En inglés está tal cual.
- **Capítulo 1, sección 1.** «Un detalle que no tiene ningún otro lenguaje de la colección»: en la consola de Julia, un punto y coma al final también calla el resultado. Y «una costumbre de la pizarra que no admite» es dejarse el signo de multiplicar, no escribirlo.
- **Capítulo 1, sección 5.** `int8(200)` no «da la vuelta» en Julia: es un error. Lo que da la vuelta es la suma, `typemax(Int64) + 1`.
- **Capítulo 2, sección 6.** Reservar el vector se enseña en el capítulo 17, no en el de rendimiento.
- **Capítulo 3, secciones 3 y 4.** `&&` y `||` combinan, no «comparan»; `find(notas > 7, 1)` da la casilla, no la nota.
- **Capítulo 5, sección 5.** La función de ejemplo se llama `area`, como la de MATLAB que dibuja áreas, y el propio libro avisa de no tapar nombres.
- **Capítulo 8, sección 2.** «El `split` del capítulo anterior» está en el 6; el anterior es el de matrices.
- **Capítulo 9, sección 7 y ejercicio 8.** El álgebra lineal es un capítulo posterior, no anterior. Y el ejercicio pide `ex2`, que la última línea de la sección 4 ya ha borrado.
- **Capítulo 11, La idea.** La barra invertida avisa con una matriz cuadrada singular; con menos ecuaciones que incógnitas no dice nada (comprobado en Octave).
- **Capítulo 13, sección 1.** Los dos números no «coinciden en cuatro cifras»: coinciden al redondearlos.
- **Capítulo 16, sección 3 (visualizador) y tabla.** «Los dos picos siguen destacando»: el de 12 Hz queda por debajo de uno del ruido. En la tabla, la columna de Python usa pandas y no SciPy.
- **Capítulo 17, La idea y sección 7.** La compilación al vuelo es de R13 (2002); en R2015b pasó a todo el código. Y la regla de la sección 7 no es una suma ni un producto *acumulados*.
- **Capítulo 18, sección 6.** La tabla usa `pon(a)` sin decir qué hace (`x(1) = 0`). La documentación presenta la celda como un ejemplo, no como la excepción. En inglés está tal cual.
- **Capítulo 21.** Sección 4: un byte por píxel *y color*. Sección 5: fallan la novena cifra y la decimoctava, no la octava y la decimoséptima; y «a partir de 2^24, sumar 1 ya no cambia nada» solo es verdad en 2^24. Respuesta 7: los errores están medidos contra una suma de Kahan, no contra la exacta (7.3·10⁻¹³, 4.9·10⁻¹⁴ y 4.7·10⁻¹⁵).
- **Capítulo 22, sección 6.** El informe de una prueba dice cuánto es el error, no en cuánto se pasa de la tolerancia.
- **Capítulo 23, sección 6.** El `mpackage.json` no «empieza así»: son algunas de sus líneas.
- **Capítulo 24, sección 3.** El botón que ejecuta el documento entero es *Run*, no *Run All*.
- **Capítulo 25.** En el recuadro de los tres lenguajes, el «por eso» explica la frase equivocada: se usan procesos por el GIL, no por la versión sin él.
- **Capítulo 26, punto de partida.** «La red eléctrica, que en Europa cambia de sentido 50 veces por segundo»: son 50 ciclos por segundo, y en cada uno cambia de sentido dos veces.
- **Capítulo 27, solucionario.** Con `dt` = 0,3 no «oscila cada vez más»: no se calma. Y las respuestas 7 y 8 no van dentro del bloque «A fondo», como sus ejercicios (en inglés, tampoco).
- **Visualizador.** Antes de la primera vuelta, el `while` dice «una vez más»; con un índice de un solo número, «las casillas (k)»; con un vector vacío, «`j` vale ahora .» (25-1); y tras `llena(h)`, que acaba de cambiar `h`, «no crea ni cambia ninguna variable» (19-3).

## La web en español

- **La cabecera** es más ancha que la pantalla de 320 a 370 px, de 525 a 595 y de 640 a 895 (medido en Chromium, de 5 en 5): la página se puede mover hacia los lados.
- **El mapa del sitio.** `sitemap.xml` y `robots.txt` llevan `http://pre.render` en vez de la dirección de la web.
- **El idioma.** Las páginas dicen `<html lang="en">`, que lo pone el tema de MyST: en las del español debería ser `lang="es"`.
