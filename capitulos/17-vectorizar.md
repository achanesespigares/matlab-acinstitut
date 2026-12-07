---
title: Vectorizar
subtitle: Del bucle a la operación con el vector entero, y cuánto se gana
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En el capítulo 4, para sumar unas notas, había que escribir un bucle: una variable que empieza en 0, un `for` que recorre las casillas y una suma en cada vuelta. En el capítulo anterior, en cambio, la transformada de Fourier de cien muestras, la media móvil de doscientos puntos y el ajuste de una parábola se hicieron sin un solo bucle. Las funciones recibían el vector entero y devolvían el resultado entero.

Las dos formas dan el mismo resultado. Pero en MATLAB se oye a menudo un consejo: «evita los bucles, que son lentos». ¿Es verdad? ¿Lo sigue siendo?

## La pregunta

¿Cómo se pasa de un bucle a una operación con el vector entero? ¿Se puede siempre? ¿Y cuánto se gana, medido de verdad?

## La idea

**Vectorizar** es escribir una operación sobre el vector entero, en lugar de recorrerlo casilla a casilla. `sum(precios * 1.21)` en vez de un acumulador; `sum(notas >= 5)` en vez de un contador con un `if` dentro.

Cuando MATLAB recibe el vector entero, el recorrido lo hace por dentro, en código compilado: un bucle escrito en C, que el procesador ejecuta sin interpretar nada línea a línea. Durante años, eso hacía que un bucle de MATLAB fuera muchísimo más lento que la operación vectorizada. Desde la versión R2015b, MATLAB compila también tus bucles mientras los ejecuta (compilación JIT, *just in time*), y la diferencia se ha reducido mucho.

:::{important} Vectorizar es, sobre todo, decir qué quieres
`sum(notas >= 5)` se lee como lo que es: cuántas notas son de 5 o más. El bucle equivalente necesita cinco líneas y una variable auxiliar. La velocidad importa a veces; la claridad, siempre. Y cuando la velocidad importe, no se adivina: **se mide**.
:::

## Construcción

### 1 · Del acumulador a sum

```matlab
precios = [12 8.5 20 3];
total = 0;
for k = 1:numel(precios)
    total = total + precios(k) * 1.21;
end
total
total2 = sum(precios * 1.21)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizar-1.json","config":{"columnas":["k","total"],"etiqueta":"for · acumulador · sum","fila_en":3,"idea":"El bucle aplica el IVA a cada precio y lo suma, vuelta a vuelta. La última línea hace lo mismo de una vez: multiplica el vector entero por 1.21 y lo suma con sum.","titulo":"Sumar sin bucle"}}
```

El bucle hace dos cosas en cada vuelta: aplica el 21 % de IVA a un precio y lo añade al total. La tabla de traza enseña el total vuelta a vuelta, hasta 52.6350.

La última línea dice lo mismo en una: `precios * 1.21` multiplica las cuatro casillas a la vez (un número por un vector, capítulo 2), y `sum` las suma. Mismo resultado, 52.6350, sin variable auxiliar ni índice `k`.

### 2 · El if dentro del bucle es una máscara

:::{tip} Predice
¿Cuántas de estas notas son de 5 o más? ¿Cómo lo contarías sin bucle?
:::

```matlab
notas = [4 7 5.5 9 3 6];
aprobados = 0;
for k = 1:numel(notas)
    if notas(k) >= 5
        aprobados = aprobados + 1;
    end
end
aprobados
n = sum(notas >= 5)
media = mean(notas(notas >= 5))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizar-2.json","config":{"columnas":["k","aprobados"],"etiqueta":"if dentro del for · máscara","fila_en":3,"idea":"Un if que decide casilla a casilla se convierte en una máscara: notas >= 5 da un 1 donde se cumple. Sumar la máscara cuenta; usarla como índice filtra.","titulo":"Contar y filtrar sin bucle"}}
```

El bucle pregunta casilla a casilla y cuenta las que cumplen: 4. La versión vectorizada hace la pregunta a todas a la vez. `notas >= 5` es una **máscara** (capítulo 3), un vector de unos y ceros, y sumarla cuenta los unos.

La máscara sirve también de índice: `notas(notas >= 5)` se queda con las notas aprobadas, y `mean` da su media, 6.8750. Un `if` dentro de un bucle casi siempre es una máscara esperando a que la escriban.

### 3 · Cuando cada paso usa el anterior: cumsum y diff

```matlab
movs = [100 -30 -20 50 -10];
saldo = zeros(size(movs));
saldo(1) = movs(1);
for k = 2:numel(movs)
    saldo(k) = saldo(k - 1) + movs(k);
end
saldo
s2 = cumsum(movs)
cambios = diff(s2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizar-3.json","config":{"columnas":["k","saldo"],"etiqueta":"recurrencia · cumsum · diff","fila_en":4,"idea":"Cada saldo es el anterior más el movimiento. Parece que no se puede vectorizar, porque cada paso necesita el anterior, pero es una suma acumulada: cumsum. Y diff hace el camino de vuelta.","titulo":"El saldo de una cuenta"}}
```

Aquí cada casilla depende de la anterior: el saldo de hoy es el de ayer más el movimiento de hoy. Parece imposible hacerlo de una vez. Pero es una suma **acumulada**, y MATLAB la tiene hecha: `cumsum` da `[100 70 50 100 90]`.

`diff` hace el camino de vuelta: resta cada casilla de la siguiente y devuelve los cambios, `[-30 -20 50 -10]`, un elemento menos. Con `cumprod`, `cummax` y `cummin` pasa lo mismo: muchas recurrencias sencillas ya son una función.

### 4 · Crecer o reservar

:::{tip} Predice
Los tres trozos del programa dan el mismo vector. ¿En qué se diferencian, por dentro?
:::

```matlab
cuadrados = [];
for k = 1:5
    cuadrados(end + 1) = k^2;
end
c2 = zeros(1, 5);
for k = 1:5
    c2(k) = k^2;
end
c3 = (1:5).^2
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizar-4.json","config":{"etiqueta":"crecer · zeros · .^","idea":"El primer bucle hace crecer el vector una casilla en cada vuelta. El segundo lo reserva entero con zeros y luego lo rellena. La última línea no necesita bucle.","titulo":"Tres maneras de hacer cuadrados"}}
```

En el primer bucle, `cuadrados` empieza vacío y **crece** en cada vuelta: 1×1, 1×2, 1×3… Cada vez que crece, MATLAB tiene que buscar sitio para un vector más largo y copiar en él lo que ya había. Con cinco casillas no se nota. Con cien mil, sí: el editor de MATLAB lo subraya y avisa de que la variable cambia de tamaño en cada vuelta.

El segundo bucle **reserva** primero el vector entero con `zeros(1, 5)` y luego solo cambia casillas, sin mover nada. Es la forma correcta cuando el bucle hace falta. Y la tercera línea no lo necesita: `(1:5).^2` eleva al cuadrado las cinco casillas de una vez, con el punto de `.^` (capítulo 7).

### 5 · Dos bucles, una expansión

```matlab
x = [0 3 6];
y = [0; 4];
D = zeros(2, 3);
for i = 1:2
    for j = 1:3
        D(i, j) = sqrt(x(j)^2 + y(i)^2);
    end
end
D
D2 = sqrt(x.^2 + y.^2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizar-5.json","config":{"etiqueta":"dos for · expansión implícita","idea":"Dos bucles anidados recorren cada pareja (x, y). Una fila de x más una columna de y se expanden a una matriz de 2×3 con todas las parejas: es la expansión implícita.","titulo":"La distancia de cada punto al origen"}}
```

Los dos bucles recorren todas las parejas: dos valores de y por tres de x, seis vueltas. Cada vuelta calcula la distancia al origen del punto (x, y).

La última línea lo hace sin bucles gracias a la **expansión implícita** (capítulo 2): `x.^2` es una fila de 1×3 y `y.^2`, una columna de 2×1. Al sumarlas, MATLAB las extiende a 2×3 y suma cada pareja. El resultado es el mismo, `D2`, con 7.2111 en la última casilla: la distancia del punto (6, 4).

### 6 · Medir: ¿cuánto se gana?

Toca medir. La herramienta es `timeit`: ejecuta una función varias veces y da el tiempo típico de una ejecución, en segundos. Cada bucle va dentro de una función local, porque `timeit` necesita una función que llamar:

```matlab
rng(0)
v = rand(1, 1e6);
t_bucle = timeit(@() sumaBucle(v))
t_sum = timeit(@() sum(v))

function s = sumaBucle(v)
    s = 0;
    for k = 1:numel(v)
        s = s + v(k);
    end
end
```

Este programa no lleva visualizador: un millón de vueltas no caben en una traza, y los tiempos cambian de un ordenador a otro, y de una ejecución a otra. Los de esta tabla los dio MATLAB R2026b en un ordenador de GitHub, con un solo núcleo. En el tuyo saldrán otros números; lo que importa son las proporciones.

| Tarea | Con bucle | Vectorizado | Proporción |
|---|---|---|---|
| Sumar un millón de números | 7.1 ms | 0.20 ms con `sum` | 35 veces |
| Contar los mayores de 0.5 | 8.7 ms | 1.1 ms con `sum(v > 0.5)` | 8 veces |
| 100 000 cuadrados, creciendo | 5.2 ms | 0.11 ms con `(1:n).^2` | 46 veces |
| 100 000 cuadrados, reservando | 0.13 ms | 0.11 ms con `(1:n).^2` | 1.2 veces |
| Un millón de cuadrados con `arrayfun` | 945 ms | 0.32 ms con `v.^2` | 3000 veces |

Tres lecciones salen de la tabla.

La primera: el bucle ya no es el desastre de antes. Con el vector reservado, los cuadrados con bucle tardan apenas un 20 % más que `(1:n).^2`. Sumar o contar con un bucle sí cuesta entre 8 y 35 veces más que hacerlo vectorizado, pero el bucle recorre el millón de casillas en menos de una centésima de segundo.

La segunda: lo que de verdad castiga a un bucle es hacer **crecer** el vector. Reservarlo antes con `zeros` lo hace unas 40 veces más rápido.

La tercera, la más sorprendente: `arrayfun` **no vectoriza**. Parece una sola operación, pero por dentro llama a la función anónima una vez por casilla, un millón de llamadas, y tarda casi un segundo: unas 3000 veces más que `v.^2`. Es un bucle disfrazado, y de los lentos.

::::{div}
:class: afondo
### 7 · Lo que no se puede vectorizar

```matlab
r = 3.7;
x = zeros(1, 6);
x(1) = 0.2;
for k = 1:5
    x(k + 1) = r * x(k) * (1 - x(k));
end
x
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/17-vectorizar-6.json","config":{"columnas":["k","x"],"etiqueta":"a fondo · recurrencia no lineal","fila_en":5,"idea":"Cada valor sale del anterior con una fórmula que no es una suma ni un producto: no hay función que haga el recorrido entero. Aquí el bucle, con el vector reservado, es la forma correcta.","titulo":"La ecuación logística"}}
```

La **ecuación logística**, x ← r·x·(1 − x), es un modelo clásico de poblaciones. Como el saldo, cada valor depende del anterior. Pero ahora la regla no es una suma ni un producto, y no hay ningún `cumsum` que la resuelva: para saber el sexto valor hay que calcular los cinco anteriores, uno detrás de otro. Sale `[0.2000 0.5920 0.8937 0.3516 0.8435 0.4885]`: sube y baja sin un patrón claro. Con r = 3.7 la logística es **caótica**: un cambio minúsculo en el valor de partida acaba dando valores completamente distintos.

Lo mismo pasaba con el método de Euler del capítulo 15. En estos casos el bucle no es una mala costumbre: es lo que el problema pide. Y con el vector reservado y la compilación JIT, es rápido.

Vectorizar tiene también un precio que no se ve: la memoria. `v.^2 + 2*v + 1` calcula primero `v.^2`, luego `2*v`, y guarda cada resultado intermedio en un vector entero. Con un millón de casillas, cada intermedio ocupa 8 MB. El bucle, en cambio, va casilla a casilla y no guarda nada más.

Y un detalle fino: la suma del bucle y `sum` no siempre dan exactamente el mismo número. Con el millón de números de la sección 6, se diferencian en algo del orden de 10⁻⁸, sobre un total de 500 032. `sum` no suma en el mismo orden que el bucle, y con números decimales el orden cambia las últimas cifras (capítulo 21).
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Vectorizar no significa lo mismo en los tres:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Sumar | `sum(v)` | `v.sum()` | `sum(v)` |
| Contar con condición | `sum(v > 0.5)` | `(v > 0.5).sum()` | `count(>(0.5), v)` |
| Suma acumulada | `cumsum(v)` | `np.cumsum(v)` | `cumsum(v)` |
| Operar casilla a casilla | `v.^2` | `v**2` | `v.^2` |
| Un bucle escrito a mano | rápido desde R2015b (JIT) | muy lento en Python puro | tan rápido como lo vectorizado |

En Python, un bucle sobre un array es mucho más lento que la operación de NumPy: ahí vectorizar es casi obligatorio. En Julia los bucles se compilan, y vectorizar es solo cuestión de estilo; el punto (`v.^2 .+ 1`) además **fusiona** las operaciones en un solo recorrido, sin vectores intermedios. MATLAB queda en medio.
:::

## Conexiones

- Las máscaras vienen del capítulo *Índices, máscaras y find*; la expansión implícita, de *Vectores y el operador dos puntos*.
- Los bucles, el acumulador y la compilación JIT, de *Decidir y repetir*.
- `cumsum` ya salió en *Probabilidad y simulación*, para la media acumulada de las tiradas.
- El método de Euler de *Ecuaciones diferenciales* es una recurrencia, como la logística: un bucle necesario.

## La grieta

En la sección 4, `cuadrados` crecía y MATLAB tenía que copiarlo cada vez. Copiar un vector cuesta. Pero en el capítulo 2, `b = a` también copiaba un vector, y nadie se quejó de que fuera lento. ¿De verdad copia MATLAB un vector de un millón de casillas cada vez que se escribe `b = a`, o cada vez que se pasa a una función? La respuesta es una de las ideas más ingeniosas de MATLAB por dentro, y es el capítulo siguiente: *Copia al escribir*.

## Ejercicios

1. **Sin bucle.** Escribe sin bucle: `for k = 1:numel(x), y(k) = 3*x(k)^2 + 1; end`. ¿Qué da con `x = 0:4`?

2. **Negativos.** Con `v = [3 -1 4 -1 -5 9]`, ¿cuántos números son negativos? Una sola línea.

3. **La media de los positivos.** Con el mismo `v`, calcula la media de los positivos sin bucle.

4. **Factoriales.** ¿Qué da `cumprod(1:6)`? ¿Qué son esos números?

5. **Todas las distancias.** Con `p = [1 4 9]`, construye sin bucles la matriz de 3×3 con la distancia entre cada par de puntos, `abs(p(i) - p(j))`.

6. **¿Qué falla?** Con `x = [1 2 3]`, ¿qué pasa con `x ^ 2`? ¿Y con `x .^ 2`?

::::{div}
:class: afondo
7. **El primero que pasa.** Con `v = [2 5 1 8 3 9]`, un bucle con `break` busca la posición del primer valor mayor que 4. Escríbelo sin bucle.

8. **Media móvil a mano.** Con `v = [3 6 9 12 15]`, calcula la media de cada tres vecinos con `(v(1:end-2) + v(2:end-1) + v(3:end)) / 3`. Compáralo con `movmean(v, 3)` del capítulo 16. ¿Por qué no coinciden en tamaño?
::::

## Solucionario

1. `y = 3*x.^2 + 1`, con el punto: `.^` eleva cada casilla. Con `x = 0:4` da `[1 4 13 28 49]`.

2. `sum(v < 0)` da 3: la máscara `[0 1 0 1 1 0]` tiene tres unos.

3. `mean(v(v > 0))`: los positivos son 3, 4 y 9, y su media es 5.3333.

4. `[1 2 6 24 120 720]`: el producto acumulado de 1, 2, 3… es el factorial de cada número, 1!, 2!, …, 6!.

5. `abs(p - p')`: una fila menos una columna se expanden a 3×3. Da `[0 3 8; 3 0 5; 8 5 0]`, una matriz simétrica con ceros en la diagonal, la distancia de cada punto a sí mismo.

6. `x ^ 2` da un error: *Incorrect dimensions for raising a matrix to a power. Check that the matrix is square and the power is a scalar. To operate on each element of the matrix individually, use POWER (.^) for elementwise power.* Sin el punto, `^` es la potencia de **matrices**, `x * x`, y una fila de 1×3 no se puede multiplicar por sí misma. `x .^ 2` da `[1 4 9]`.

::::{div}
:class: afondo
7. `find(v > 4, 1)` da 2: el `1` pide solo el primero, y `find` deja de buscar en cuanto lo encuentra, como el `break`.

8. La fórmula da `[6 9 12]`, tres valores: solo hay tres casillas con dos vecinos completos. `movmean(v, 3)` da `[4.5 6 9 12 13.5]`, cinco: en los extremos promedia los dos valores que hay. Los tres del centro coinciden.
::::
