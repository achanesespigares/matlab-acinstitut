---
title: Vectores y el operador dos puntos
subtitle: Muchos valores con un solo nombre
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Una profesora apunta las notas de los exámenes de una alumna: 6,5, 8, 5 y 9,5. En la libreta las escribe en fila, una detrás de otra. No les pone un nombre a cada una: son «las notas de Lucía», y cuando quiere la segunda, cuenta.

## La pregunta

¿Cómo se guardan muchos valores con un solo nombre, para tratarlos juntos? ¿Y cómo se llega a uno concreto?

## La idea

MATLAB guarda muchos valores juntos en un **vector**: una fila de casillas, todas de la misma clase, numeradas **desde 1**. Se escribe entre corchetes, con los valores separados por espacios o comas: `notas = [6.5 8 5 9.5]`. Para leer una casilla se pone su número entre **paréntesis**: `notas(2)` es la segunda nota, 8. Y `end` dentro de los paréntesis significa «la última».

Esto no es un caso especial: es lo que MATLAB hace siempre. En el capítulo anterior, un número suelto era una matriz de 1×1. Un vector de cuatro notas es una matriz de 1×4: una fila y cuatro columnas.

Y la ventaja de tenerlos juntos es que las operaciones se hacen **con todos a la vez**. `notas + 0.5` suma medio punto a cada nota y da otro vector. No hace falta ir casilla a casilla.

:::{important} Paréntesis, no corchetes
Los corchetes **construyen** un vector: `[6.5 8 5 9.5]`. Los paréntesis **leen** una casilla: `notas(2)`. Si vienes de Python o de C, cuidado: allí las casillas se leen con corchetes y se cuentan desde 0.
:::

## Construcción

### 1 · Crear un vector y mirar dentro

:::{tip} Predice
`notas` tiene cuatro casillas. ¿Qué crees que pasará en la última línea, al pedir la quinta?
:::

```matlab
notas = [6.5 8 5 9.5]
notas(2)
notas(end)
n = numel(notas)
s = size(notas)
columna = [6.5; 8; 5]
notas(5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectores-1.json","config":{"etiqueta":"vector · índices","idea":"Cada casilla lleva su número, desde 1. end es la última. El punto y coma dentro de los corchetes empieza una fila nueva: así se hace un vector columna. Y una casilla que no existe no se puede leer.","titulo":"Un nombre, muchas casillas"}}
```

`notas(2)` da `8` y `notas(end)` da `9.5000`. `numel` cuenta los elementos: 4. Y `size` da el tamaño como un vector de dos números, filas y columnas: `[1 4]`.

Fíjate en `columna`. Dentro de los corchetes, el espacio separa casillas de una misma fila y el **punto y coma empieza una fila nueva**. Por eso `[6.5; 8; 5]` es un vector **columna**, de tamaño 3×1. Las filas y las columnas no son lo mismo en MATLAB, y lo notarás en cuanto multipliques.

La última línea es un error. `notas` no tiene quinta casilla, y MATLAB se detiene: *Index exceeds the number of array elements. Index must not exceed 4.* El mensaje dice incluso cuál es la última casilla válida.

### 2 · Operar con todos a la vez

Con un vector y un número, las operaciones se hacen casilla a casilla: `notas + 0.5` suma medio punto a cada nota y `notas * 2` las duplica todas. Con **dos vectores** hay que tener más cuidado, porque `*` es el producto de **matrices** del álgebra lineal, no el de casilla a casilla. Para multiplicar casilla por casilla se pone un punto delante: `.*`. Lo mismo pasa con la división, `./`, y la potencia, `.^`.

:::{tip} Predice
La nota final pondera cada examen con su peso. ¿Funcionará la última línea, `notas * pesos`?
:::

```matlab
notas = [6.5 8 5 9.5];
subidas = notas + 0.5
dobles = notas * 2
pesos = [0.2 0.2 0.3 0.3];
parciales = notas .* pesos
final = sum(parciales)
aprobado = notas >= 5
total = notas * pesos
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectores-2.json","config":{"etiqueta":"operaciones · .* · comparaciones","idea":"Con un número, cada operación se hace casilla a casilla. Entre dos vectores, .* multiplica casilla por casilla; * es el producto de matrices, y dos filas de 1×4 no se pueden multiplicar así. Una comparación da un vector de 1 y 0.","titulo":"Con todos a la vez"}}
```

`parciales` es cada nota por su peso, y `sum` las suma: la nota final es `7.2500`. `notas >= 5` compara cada nota con 5 y da un vector `logical`: un 1 donde se cumple y un 0 donde no. Aquí, todas son aprobado.

La última línea es el error más típico de MATLAB. `*` quiere multiplicar las matrices: las columnas de la primera (4) tienen que coincidir con las filas de la segunda (1). No coinciden, y MATLAB lo explica, y hasta sugiere el arreglo: *To operate on each element of the matrix individually, use TIMES (.\*) for elementwise multiplication.*

Hay funciones que resumen un vector entero en un número: `sum`, `mean`, `max`, `min` y `prod`. `mean(notas)` da `7.2500`, la media sin pesos, y `max(notas)` da `9.5000`.

### 3 · El operador dos puntos

Para escribir números seguidos no hace falta escribirlos uno a uno. `1:5` es el vector `[1 2 3 4 5]`. Con tres números, el del medio es el paso: `inicio:paso:fin`.

```matlab
a = 1:5
b = 0:0.5:2
c = 5:-1:1
d = 1:0
e = linspace(0, 1, 5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectores-3.json","config":{"etiqueta":"inicio:paso:fin · linspace","idea":"a:b va de a a b de uno en uno; a:p:b, de p en p. Si no se puede llegar, el vector sale vacío, de 1×0. linspace(a, b, n) da n números repartidos por igual, contando los dos extremos.","titulo":"Los dos puntos"}}
```

`b` va de 0 a 2 de medio en medio, y `c` cuenta hacia atrás porque el paso es negativo. `d` es un caso límite: de 1 no se puede llegar a 0 subiendo, así que el vector sale **vacío**, de tamaño 1×0. No es un error.

`linspace(0, 1, 5)` hace lo contrario que los dos puntos: en lugar del paso, le dices **cuántos** números quieres, y los reparte por igual entre los dos extremos, incluidos. Es lo que se usa para dibujar una función: cien puntos entre 0 y 2π.

### 4 · Hacer crecer y encoger un vector

Un vector de MATLAB no tiene un tamaño fijo. Si asignas una casilla que no existe, el vector crece hasta tenerla.

:::{tip} Predice
`notas` tendrá cuatro casillas cuando se ejecute `notas(7) = 10`. ¿Qué crees que habrá en las casillas 5 y 6?
:::

```matlab
notas = [6.5 8 5];
notas(end + 1) = 9.5
notas(7) = 10
notas(2) = []
notas = [notas 4]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectores-4.json","config":{"etiqueta":"crecer · borrar · juntar","idea":"Asignar más allá del final hace crecer el vector, y lo que queda en medio se rellena con ceros. Asignar [] borra casillas. Y entre corchetes se juntan vectores.","titulo":"Un vector que crece"}}
```

`notas(end + 1) = 9.5` es la forma de añadir al final: la casilla siguiente a la última. `notas(7) = 10` salta más lejos, y MATLAB rellena las casillas 5 y 6 con **ceros**. Es cómodo, pero también una fuente de errores silenciosos: si te equivocas de número, nadie te avisa.

Para borrar, se asigna el vector vacío: `notas(2) = []` quita la segunda casilla, y las de detrás se corren un puesto. Y entre corchetes se pueden juntar vectores: `[notas 4]` es `notas` con un 4 al final.

### 5 · Dos nombres, dos vectores

:::{tip} Predice
`b = a` y después se cambia `b(1)`. ¿Cambia también `a`?
:::

```matlab
a = [1 2 3];
b = a;
b(1) = 100;
a
b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectores-5.json","config":{"etiqueta":"asignación · copia","idea":"b = a da a b una copia de a. Cambiar b no toca a: cada variable tiene sus propios valores.","titulo":"b = a copia"}}
```

`a` sigue siendo `[1 2 3]`. En MATLAB, `b = a` da a `b` una **copia** de `a`, y cada una sigue su camino. Parece lo natural, pero no lo es en todos los lenguajes. En Python con NumPy, y también en Julia, `b = a` da un segundo nombre **al mismo** vector, y cambiar `b(1)` cambiaría también `a`. MATLAB funciona con **valores**: lo que guardas en una variable es suyo.

::::{div}
:class: afondo
### 6 · Copiar sin copiar, y la expansión implícita

Si cada `b = a` copiara el vector, trabajar con vectores de millones de números sería lentísimo. MATLAB tiene un truco, que su documentación llama **copia al escribir** (*copy-on-write*): `b = a` no copia nada, solo apunta `b` a los mismos datos que `a`. La copia de verdad se hace en el último momento, cuando una de las dos variables se modifica, como `b(1) = 100`. Si nunca se modifica, nunca se copia. Para ti, el efecto es el de una copia; para la memoria, solo se paga cuando hace falta. Lo verás con detalle en el capítulo *Copia al escribir*.

Hacer crecer un vector casilla a casilla tiene un coste parecido: cada vez que crece, MATLAB puede tener que buscarle un sitio más grande en la memoria y mover todo lo que ya tenía. Si sabes cuántas casillas vas a necesitar, es mejor crearlo de golpe con `zeros(1, n)`, todo ceros, y rellenarlo después. A esto se le llama **reservar memoria** (*preallocation*), y lo verás en el capítulo de rendimiento.

Y una última regla, que MATLAB tiene desde la versión R2016b: la **expansión implícita**. Las operaciones de casilla a casilla (`+`, `-`, `.*`, `./`, `.^`, las comparaciones…) aceptan dos tamaños distintos si son **compatibles**: en cada dimensión, o miden lo mismo, o una de las dos mide 1. Un número (1×1) es compatible con todo; por eso funciona `notas + 0.5`. Y una fila de 1×3 es compatible con una columna de 2×1, y la operación da una matriz de 2×3:

```matlab
fila = [1 2 3];
columna = [10; 20];
tabla = fila + columna
ceros = zeros(1, 4)
unos = ones(2, 3)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/02-vectores-6.json","config":{"etiqueta":"a fondo · expansión implícita","idea":"La fila se repite hacia abajo y la columna hacia la derecha hasta tener los dos 2×3, y entonces se suman casilla a casilla. zeros y ones crean matrices del tamaño que digas.","titulo":"Una fila más una columna"}}
```

Cada casilla de `tabla` es la suma de su columna en `fila` y su fila en `columna`: `tabla(2, 3)` es 3 + 20 = 23. Es potentísimo para construir tablas sin bucles, y también un peligro: si sumas por error una fila y una columna, MATLAB no da un error, sino una matriz que no esperabas.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Un vector de notas:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Crear | `notas = [6.5 8 5 9.5]` | `notas = np.array([6.5, 8, 5, 9.5])` | `notas = [6.5, 8, 5, 9.5]` |
| Primera casilla | `notas(1)` | `notas[0]` | `notas[1]` |
| Última casilla | `notas(end)` | `notas[-1]` | `notas[end]` |
| Del 1 al 5 | `1:5` | `np.arange(1, 6)` | `1:5` |
| Medio punto a todas | `notas + 0.5` | `notas + 0.5` | `notas .+ 0.5` |
| Después de `b = a` y `b(1) = 100`, ¿cambia `a`? | no: `b` es una copia | sí: es el mismo vector | sí: es el mismo vector |

MATLAB y Julia cuentan desde 1 y Python desde 0. Y la última fila es la diferencia de fondo: MATLAB trabaja con valores, y los otros dos, con referencias a un mismo vector.
:::

## Conexiones

- Los vectores `logical` de las comparaciones, como `notas >= 5`, servirán en el capítulo siguiente para **filtrar**: quedarse solo con las casillas que cumplen una condición.
- La diferencia entre `*` y `.*` es la frontera entre el álgebra lineal y el cálculo casilla a casilla. Volverá en el capítulo de matrices y en el de álgebra lineal.
- El operador `:` aparecerá en todos los bucles `for` del libro: `for k = 1:10` recorre los números del 1 al 10.

## La grieta

Ya sabes leer una casilla si sabes su número. Pero muchas veces la pregunta es otra: ¿qué notas son aprobados?, ¿dónde está la nota más alta?, ¿cuántas hay por debajo de 5? Para eso hace falta elegir casillas **por lo que contienen**, no por su número. Es el tema del capítulo siguiente, [Índices, máscaras y find](03-indices-mascaras.md).

## Ejercicios

1. **Leer casillas.** Con `t = [12 15 9 20 18]`, ¿qué dan `t(3)`, `t(end)`, `t(end - 1)` y `numel(t)`?

2. **Filas y columnas.** ¿Qué tamaño tienen `[1 2 3]`, `[1; 2; 3]`, `[1, 2, 3]` y `5`? Compruébalo con `size`.

3. **Los dos puntos.** Escribe con `:` los vectores `[2 4 6 8 10]`, `[10 7 4 1]` y `[0 0.25 0.5 0.75 1]`. ¿Cuál de los tres escribirías mejor con `linspace`?

4. **Casilla a casilla.** Con `x = [1 2 3]`, ¿qué dan `x .^ 2`, `x * 2`, `x .* x` y `x * x`? Uno de los cuatro es un error: ¿cuál, y por qué?

5. **Traza a mano.** ¿Cómo queda `v` después de cada línea?

   ```matlab
   v = [5 6 7];
   v(5) = 9;
   v(1) = [];
   v = [0 v];
   ```

6. **La media de la clase.** Guarda en un vector las notas `7 4.5 8 3 6.5 9` y calcula, con funciones de MATLAB, la media, la nota más alta, la más baja y cuántas notas hay.

::::{div}
:class: afondo
7. **Expansión implícita.** ¿Qué tamaño tiene `(1:3)' * 10 + (1:4)`? Predice el valor de la casilla de la fila 2 y la columna 3, y compruébalo.

8. **Tamaños que no casan.** ¿Qué pasa con `[1 2 3] + [1 2]`? ¿Y con `[1 2 3] + [1; 2]`? Explica la diferencia con la regla de los tamaños compatibles.
::::

## Solucionario

1. `9`, `18`, `20` y `5`.
2. `[1 2 3]` y `[1, 2, 3]` son el mismo vector fila, de 1×3: la coma y el espacio separan casillas de una misma fila. `[1; 2; 3]` es un vector columna, de 3×1. Y `5` es de 1×1.
3. `2:2:10`, `10:-3:1` y `0:0.25:1`. El tercero se escribe mejor como `linspace(0, 1, 5)`: dices cuántos números quieres y no tienes que calcular el paso.
4. `x .^ 2` da `[1 4 9]`, `x * 2` da `[2 4 6]` y `x .* x` da `[1 4 9]`. `x * x` es un error: es el producto de matrices de una fila de 1×3 por otra de 1×3, y las columnas de la primera (3) no coinciden con las filas de la segunda (1).
5. `[5 6 7]`, después `[5 6 7 0 9]` (la casilla 4 se rellena con un cero), después `[6 7 0 9]` y al final `[0 6 7 0 9]`.
6. Con `notas = [7 4.5 8 3 6.5 9]`: `mean(notas)` da `6.3333`, `max(notas)` da `9`, `min(notas)` da `3` y `numel(notas)` da `6`.

::::{div}
:class: afondo
7. `(1:3)'` es una columna de 3×1 y `(1:4)` una fila de 1×4, así que el resultado es una matriz de 3×4. La casilla (2, 3) es 2 · 10 + 3 = `23`.
8. `[1 2 3] + [1 2]` es un error, *Arrays have incompatible sizes for this operation*: los dos son filas, y en la segunda dimensión miden 3 y 2, que ni coinciden ni son 1. `[1 2 3] + [1; 2]` sí funciona: una fila de 1×3 y una columna de 2×1 son compatibles, y el resultado es una matriz de 2×3, `[2 3 4; 3 4 5]`.
::::
