---
title: Matrices
subtitle: Datos en filas y columnas
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

El cuaderno de notas de un profesor es una cuadrícula: una fila por alumno y una columna por examen. Para saber la nota de Ana en el segundo examen, se busca su fila y se baja por la columna. Para la media de Ana, se recorre su fila; para ver cómo fue el segundo examen, su columna.

## La pregunta

¿Cómo guarda MATLAB una tabla de números? ¿Cómo se lee una casilla, una fila o una columna, y cómo se opera con ellas?

## La idea

Una **matriz** es una cuadrícula de números, con filas y columnas. En MATLAB se escribe entre corchetes, como un vector, con un **punto y coma** para empezar cada fila nueva: `[7 5 9; 6 8 4]` tiene 2 filas y 3 columnas, y su tamaño es 2×3.

Cada casilla se nombra con **dos índices**, primero la fila y después la columna: `notas(2, 3)` es la casilla de la fila 2 y la columna 3. Y los dos puntos, `:`, quieren decir «todas»: `notas(1, :)` es la fila 1 entera, y `notas(:, 2)`, la columna 2.

En realidad, nada de esto es nuevo. Un número suelto es una matriz de 1×1, y un vector, una matriz de una sola fila o una sola columna. Por eso MATLAB se llama así: *MATrix LABoratory*, el laboratorio de matrices.

:::{important} Primero la fila, después la columna
`A(f, c)`: el primer índice baja por las filas, el segundo avanza por las columnas. Con `:` en un sitio, se toma la fila o la columna entera. Los visualizadores dibujan cada matriz como una rejilla, con `(1, :)` delante de cada fila y `(:, 1)` encima de cada columna.
:::

## Construcción

### 1 · Crear una matriz y leerla

:::{tip} Predice
En `notas = [7 5 9; 6 8 4]`, ¿qué nota tiene el alumno 2 en el examen 3? ¿Y qué da `notas(:, 2)`?
:::

```matlab
notas = [7 5 9; 6 8 4]
[f, c] = size(notas)
x = notas(2, 3)
fila = notas(1, :)
columna = notas(:, 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-1.json","config":{"etiqueta":"[a b; c d] · (f, c) · :","idea":"Una matriz es una rejilla. Una casilla se lee con su fila y su columna; con los dos puntos, se toma una fila o una columna entera. Una fila es un vector fila, y una columna, un vector columna.","titulo":"El cuaderno de notas"}}
```

El alumno 2 tiene un **4** en el examen 3. `size` devuelve dos números, las filas y las columnas: `f = 2` y `c = 3`. `notas(1, :)` es la fila del alumno 1, `[7 5 9]`, un vector fila de 1×3. Y `notas(:, 2)` es la columna del examen 2, un vector **columna** de 2×1, con el 5 y el 8 uno encima del otro.

Fíjate en cómo cada trozo conserva su forma: una fila sale tumbada, y una columna, de pie.

### 2 · La matriz por dentro: una columna detrás de otra

:::{tip} Predice
Con un solo índice, `A(4)`, ¿qué casilla de `A = [1 2 3; 4 5 6]` se lee?
:::

```matlab
A = [1 2 3; 4 5 6];
A(4)
todo = A(:)
[f, c] = ind2sub(size(A), 4)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-2.json","config":{"etiqueta":"índice lineal · por columnas","idea":"En la memoria, una matriz es una sola fila de casillas, puestas columna tras columna. Un solo índice cuenta en ese orden. A(:) las pone todas en un vector columna.","titulo":"Columna tras columna"}}
```

`A(4)` es **5**, no 4. En la memoria del ordenador, una matriz se guarda como una sola tira de casillas, y MATLAB las pone **columna tras columna**: primero el 1 y el 4, después el 2 y el 5, y al final el 3 y el 6. Un solo índice cuenta en ese orden, y la cuarta casilla es el 5. `A(:)` enseña la tira entera, como un vector columna de 6×1. Y `ind2sub` traduce el índice 4 a fila y columna: la casilla `(2, 2)`.

Este orden se llama **por columnas**, y lo comparten MATLAB, Julia y Fortran. NumPy, en Python, guarda por filas.

### 3 · Operar con filas y columnas

```matlab
notas = [7 5 9; 6 8 4];
porExamen = sum(notas)
porAlumno = sum(notas, 2)
media = mean(notas, 2)
t = notas'
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-3.json","config":{"etiqueta":"sum · mean · dimensión · '","idea":"sum suma cada columna, y da una fila. Con un 2 detrás, suma cada fila, y da una columna. El apóstrofo traspone: las filas pasan a ser columnas.","titulo":"Por exámenes o por alumnos"}}
```

Con una matriz, `sum` suma cada **columna** y da una fila con los resultados: `[13 13 13]`, la suma de cada examen. Para sumar cada **fila**, se le dice la dimensión: `sum(notas, 2)` da una columna, `[21; 18]`, el total de cada alumno. La dimensión 1 son las filas, que se recorren bajando, y la 2, las columnas, que se recorren de lado. `mean`, `max` o `min` funcionan igual.

El apóstrofo, `notas'`, **traspone** la matriz: las filas pasan a ser columnas. `t` es de 3×2, con un alumno en cada columna.

### 4 · Cambiar, crecer y borrar

```matlab
M = zeros(2, 3);
M(1, 2) = 5;
M(:, 1) = [1; 2];
M(3, 3) = 9
M(2, :) = []
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-4.json","config":{"etiqueta":"zeros · asignar · crecer · borrar","idea":"zeros crea una matriz llena de ceros. Se puede cambiar una casilla o una columna entera. Asignar fuera de la matriz la hace crecer, y asignar [] a una fila la borra.","titulo":"Una matriz que cambia de forma"}}
```

`zeros(2, 3)` crea una matriz de 2×3 llena de ceros, el punto de partida habitual. `M(1, 2) = 5` cambia una casilla, y `M(:, 1) = [1; 2]` una columna entera: a la izquierda, dos casillas, y a la derecha, dos números, en una columna.

`M(3, 3) = 9` asigna a una casilla que no existía, y la matriz **crece** a 3×3: la fila nueva se rellena con ceros, salvo el 9. Y `M(2, :) = []` **borra** la fila 2 entera: la matriz vuelve a tener 2 filas. Se puede borrar una fila o una columna entera, pero no una casilla suelta: una matriz con un hueco ya no sería una rejilla.

Además de `zeros`, hay `ones(f, c)`, llena de unos, y `eye(n)`, la matriz identidad, con unos en la diagonal.

### 5 · Dos multiplicaciones distintas

:::{tip} Predice
Con `A = [1 2; 3 4]`, ¿es lo mismo `A ^ 2` que `A .^ 2`?
:::

```matlab
A = [1 2; 3 4];
B = [0 1; 1 0];
P = A * B
Q = A .* B
C = A ^ 2
D = A .^ 2
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-5.json","config":{"etiqueta":"* frente a .* · ^ frente a .^","idea":"* es el producto de matrices del álgebra: fila por columna. .* multiplica casilla a casilla. Lo mismo con las potencias: ^ multiplica la matriz por sí misma, .^ eleva cada casilla.","titulo":"Fila por columna, o casilla a casilla"}}
```

No es lo mismo. En MATLAB, `*` es el **producto de matrices** del álgebra lineal: cada casilla del resultado es una fila de `A` por una columna de `B`. La casilla `(1, 1)` de `P` es 1 · 0 + 2 · 1 = 2, y `P` es `[2 1; 4 3]`. El producto **casilla a casilla** lleva un punto delante, `.*`, y da `[0 2; 3 0]`.

Con las potencias, igual: `A ^ 2` es `A * A`, que da `[7 10; 15 22]`, y `A .^ 2` eleva cada casilla al cuadrado, `[1 4; 9 16]`. En el capítulo *Vectores* ya usabas `.*` para multiplicar notas por pesos. Ahora se ve por qué hacía falta el punto: sin él, MATLAB intenta el producto de matrices, y con dos vectores fila no puede.

### 6 · Máscaras y find en una matriz

```matlab
notas = [7 5 9; 6 8 4];
aprobado = notas >= 5
cuantos = sum(aprobado(:))
[f, c] = find(notas < 5)
notas(notas < 5) = 5
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-6.json","config":{"etiqueta":"máscara · find con fila y columna","idea":"Una comparación da una matriz de 1 y 0 del mismo tamaño. find, con dos salidas, da la fila y la columna de cada casilla marcada. Una máscara también sirve para cambiar las casillas que marca.","titulo":"Buscar en la cuadrícula"}}
```

`notas >= 5` da una máscara del mismo tamaño, 2×3, con un 1 en cada aprobado. Para contarlos todos, `sum(aprobado(:))` pone la máscara en una columna y la suma: **5**. Con `sum(aprobado)` saldría una fila, un número por examen.

`find`, con dos salidas, dice **dónde** está cada casilla marcada: `f = 2` y `c = 3`, el alumno 2 en el examen 3. Y la máscara sirve para cambiar: `notas(notas < 5) = 5` sube los suspensos al 5, sin tocar el resto.

::::{div}
:class: afondo
### 7 · Juntar, cambiar de forma y restar a cada columna

```matlab
v = 1:6;
R = reshape(v, 2, 3)
centrado = R - mean(R)
J = [R; 7 8 9]
K = [R, [10; 20]]
E = [R, [1 2 3]]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/07-matrices-7.json","config":{"etiqueta":"a fondo · reshape · expansión · juntar","idea":"reshape coloca las mismas casillas en otra forma, columna a columna. Restar una fila a una matriz la resta a cada fila. Para juntar, los tamaños tienen que encajar.","titulo":"Las piezas tienen que encajar"}}
```

`reshape` coloca las seis casillas en otra forma, de 2×3, sin cambiar su orden en la memoria: por eso las va poniendo **por columnas**, y `R` es `[1 3 5; 2 4 6]`.

`R - mean(R)` resta a cada columna su media. `mean(R)` es una fila, `[1.5 3.5 5.5]`, y MATLAB la resta a cada fila de `R`. Es la **expansión implícita** del capítulo *Vectores*: una fila contra una matriz se repite hacia abajo. El resultado, `[-0.5 -0.5 -0.5; 0.5 0.5 0.5]`, tiene media cero en cada columna. Antes de la R2016b, esto se escribía con `repmat` o con `bsxfun`.

Con los corchetes se juntan matrices: con punto y coma, una debajo de otra, y con coma o espacio, una al lado de otra. Pero tienen que encajar. `[R; 7 8 9]` añade una fila de 3 a una matriz de 3 columnas, y funciona. `[R, [10; 20]]` añade una columna de 2 a una matriz de 2 filas, y también. `[R, [1 2 3]]` pone una fila de 3 al lado de una matriz de 2 filas, y da el error *Dimensions of arrays being concatenated are not consistent.*
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Una matriz:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Crear | `[7 5 9; 6 8 4]` | `np.array([[7, 5, 9], [6, 8, 4]])` | `[7 5 9; 6 8 4]` |
| Una casilla | `A(2, 3)` | `A[1, 2]` | `A[2, 3]` |
| Una fila | `A(1, :)` | `A[0, :]` | `A[1, :]` |
| Suma de cada columna | `sum(A)` | `A.sum(axis=0)` | `sum(A, dims=1)` |
| Producto de matrices | `A * B` | `A @ B` | `A * B` |
| Casilla a casilla | `A .* B` | `A * B` | `A .* B` |
| Orden en la memoria | por columnas | por filas | por columnas |

Ojo con la fila del producto: en NumPy, `*` multiplica casilla a casilla, al revés que en MATLAB y en Julia. Y NumPy cuenta los índices desde 0.
:::

## Conexiones

- Todo lo de los vectores vale para las matrices: `end`, `:`, las máscaras, crecer y borrar. Un vector es una matriz de una fila o una columna.
- El producto de matrices y el operador `\`, que resuelve sistemas de ecuaciones, son el capítulo *Álgebra lineal y \\*.
- Una imagen en blanco y negro es una matriz de brillos, y un sonido estéreo, una matriz de dos columnas: lo verás en *Datos, señales y Fourier* y en el proyecto del audio.
- Recorrer una matriz por columnas es más rápido que por filas, por el orden de la memoria. Lo medirás en *Rendimiento y paralelismo*.

## La grieta

Una matriz guarda números, todos de la misma clase, en una rejilla perfecta. Pero la ficha de un alumno tiene un nombre, que es texto, unas notas, que son un vector, y una fecha. ¿Cómo se guardan juntos datos de clases y tamaños distintos? Es el capítulo siguiente, *Celdas y estructuras*.

## Ejercicios

1. **El cuadrado mágico.** `M = magic(3)` es un cuadrado mágico. Comprueba que suman lo mismo sus filas, sus columnas y su diagonal, con `sum` y `diag`.

2. **Traza a mano.** Con `A = [1 2; 3 4]`, ¿qué dan `A(end, end)`, `A(:, end)` y `A(3)`?

3. **La tabla de multiplicar.** Construye la tabla del 1 al 5, una matriz de 5×5, sin bucles. Pista: una columna por una fila.

4. **El mejor alumno.** `N = [6 7 8 5; 9 8 7 9; 4 6 5 7]` tiene un alumno por fila y un examen por columna. ¿Qué alumno tiene la media más alta, y cuánto vale?

5. **¿Conmutan?** Con `A = [1 2; 3 4]` y `B = [0 1; 1 0]`, calcula `A * B` y `B * A`. ¿Son iguales? ¿Y `A .* B` y `B .* A`?

6. **Sin negativos.** Con `T = [3 -1 4; -2 5 -6]`, cambia los negativos por cero con una sola línea.

::::{div}
:class: afondo
7. **Por columnas.** Sin ejecutarlo, ¿qué número está en la casilla `(2, 3)` de `reshape(1:12, 3, 4)`?

8. **Encajar piezas.** ¿Por qué `[1 2; 3]` da un error? ¿Qué tamaño tiene `[eye(2), eye(2); ones(1, 4)]`?
::::

## Solucionario

1. `sum(M)` da `[15 15 15]`, `sum(M, 2)` da `[15; 15; 15]` y `sum(diag(M))` da `15`. La otra diagonal, `sum(diag(fliplr(M)))`, también.

2. `A(end, end)` es `4`. `A(:, end)` es la columna `[2; 4]`. `A(3)` es `2`: por columnas, las casillas van 1, 3, 2, 4.

3. `(1:5)' * (1:5)`: una columna de 5×1 por una fila de 1×5 da una matriz de 5×5, con `i · j` en la casilla `(i, j)`. También vale `(1:5)' .* (1:5)`, por la expansión implícita.

4. `[m, i] = max(mean(N, 2))` da `m = 8.2500` e `i = 2`: el alumno 2.

5. `A * B` es `[2 1; 4 3]` y `B * A` es `[3 4; 1 2]`: el producto de matrices no conmuta. `A .* B` y `B .* A` sí son iguales, `[0 2; 3 0]`, porque multiplican casilla a casilla.

6. `T(T < 0) = 0` deja `[3 0 4; 0 5 0]`.

::::{div}
:class: afondo
7. `8`. `reshape` llena por columnas: la columna 1 es 1, 2, 3; la 2, 4, 5, 6; y la 3, 7, 8, 9. La fila 2 de la columna 3 es el 8.

8. Porque las dos filas tienen largos distintos, 2 y 1, y una matriz tiene que ser una rejilla completa. `[eye(2), eye(2); ones(1, 4)]` es de 3×4: arriba, dos identidades de 2×2 juntas, de 2×4; debajo, una fila de 4 unos.
::::
