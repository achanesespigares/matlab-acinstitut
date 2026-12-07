---
title: Índices, máscaras y find
subtitle: Elegir casillas por su número o por lo que contienen
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En un concurso de televisión, el presentador no dice «los concursantes 2, 4 y 5 pasan a la final». Dice «pasan los que han sacado más de 80 puntos». La lista de los que pasan sale de una **condición**, no de unos números escritos de antemano. Y si hace falta, después se pregunta: ¿quiénes son?, ¿cuántos?, ¿quién ha sacado más?

## La pregunta

¿Cómo se eligen las casillas de un vector por lo que contienen? ¿Y cómo se sabe dónde están las que cumplen una condición?

## La idea

Entre los paréntesis de `notas( )` no tiene por qué ir un solo número. Pueden ir **varios**: `notas([1 3])` lee la primera y la tercera, y `notas(2:4)`, de la segunda a la cuarta.

Y puede ir algo más potente: una **máscara**, un vector `logical` del mismo tamaño que `notas`, con un 1 en las casillas que quieres y un 0 en las que no. `notas >= 5` es justamente eso: un 1 donde la nota es un aprobado. Así que `notas(notas >= 5)` se lee tal cual suena: «las notas que son mayores o iguales que 5».

Cuando lo que interesa no son los valores sino **dónde** están, la función `find` convierte la máscara en números de casilla: `find(notas < 5)` dice qué exámenes están suspendidos.

:::{important} Una máscara es una pregunta hecha a todas las casillas
`notas >= 5` no da una respuesta, sino una por casilla: un vector de unos y ceros. Ese vector se puede guardar, contar con `sum`, combinar con otras condiciones y usar para elegir casillas.
:::

## Construcción

### 1 · Varias casillas a la vez

```matlab
notas = [6.5 8 4 9.5 3];
notas([1 3])
notas(2:4)
notas(end-1:end)
notas([5 1])
primeras = notas(1:3)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-mascaras-1.json","config":{"etiqueta":"índices · varias casillas","idea":"Entre paréntesis puede ir un vector de números de casilla. El resultado es otro vector con esas casillas, en el orden en que las pides.","titulo":"Varias casillas a la vez"}}
```

Cada línea da un vector nuevo con las casillas pedidas. `notas(end-1:end)` son las dos últimas, sea cual sea la longitud del vector. Y el orden lo decides tú: `notas([5 1])` da primero la quinta y después la primera. El vector original no cambia: leer no es modificar.

### 2 · Las máscaras

:::{tip} Predice
`aprobado` es una máscara con unos y ceros. ¿Qué dará `sum(aprobado)`?
:::

```matlab
notas = [6.5 8 4 9.5 3];
aprobado = notas >= 5
notas(aprobado)
cuantos = sum(aprobado)
suspensos = notas(notas < 5)
alguno = any(notas == 10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-mascaras-2.json","config":{"etiqueta":"máscara · logical","idea":"Una comparación da un 1 o un 0 por casilla. Usada como índice, se queda con las casillas que tienen un 1. Y sumar la máscara cuenta los unos.","titulo":"Elegir por lo que contienen"}}
```

`aprobado` tiene un 1 en las casillas 1, 2 y 4. Por eso `notas(aprobado)` da `[6.5 8 9.5]`, las tres notas aprobadas, y `sum(aprobado)` da `3`: los unos son 1 y los ceros son 0, así que sumar la máscara es **contar** las casillas que cumplen la condición.

`suspensos` hace lo mismo en una sola línea, sin guardar la máscara. Y `any` contesta a la pregunta «¿hay alguna?»: da `1` si al menos una casilla de la máscara es 1. Aquí nadie ha sacado un 10, así que da `0`. Su pareja es `all`: «¿lo cumplen todas?».

### 3 · Dos condiciones

Las condiciones se combinan con `&` («y»), `|` («o») y `~` («no»). Funcionan casilla a casilla, como las comparaciones.

:::{tip} Predice
La última línea usa `&&` en lugar de `&`. ¿Dará lo mismo que `notable`?
:::

```matlab
notas = [6.5 8 4 9.5 3];
notable = notas >= 7 & notas < 9
extremos = notas < 4 | notas >= 9
nosuspenso = ~(notas < 5)
notas(notable)
notas >= 5 && notas < 7
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-mascaras-3.json","config":{"etiqueta":"& · | · ~","idea":"& y | combinan dos máscaras casilla a casilla; ~ cambia los unos por ceros. && y || son otra cosa: solo admiten un valor a cada lado, y con vectores dan un error.","titulo":"Dos condiciones a la vez"}}
```

`notable` tiene un 1 solo donde se cumplen **las dos** condiciones: en la segunda casilla, el 8. `extremos` tiene un 1 donde se cumple **alguna**: el 9,5 y el 3. Y `~` da la vuelta a una máscara, así que `nosuspenso` es lo mismo que `notas >= 5`.

La última línea es un error, y uno muy frecuente. `&&` y `||` son las versiones «de un solo valor» de `&` y `|`: comparan **un** 1 o 0 con otro, y si la respuesta ya está clara con el primero, ni miran el segundo. Se usan en los `if`, que verás en el capítulo siguiente. Con vectores no sirven, y MATLAB lo dice: los dos lados tienen que poder convertirse en un único valor lógico.

### 4 · Dónde están: find

```matlab
notas = [6.5 8 4 9.5 3];
donde = find(notas < 5)
primero = find(notas > 7, 1)
[mejor, quien] = max(notas)
nada = find(notas > 10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-mascaras-4.json","config":{"etiqueta":"find · max con dos salidas","idea":"find da los números de las casillas que cumplen la condición. Con un segundo número, solo las primeras. max puede devolver dos cosas: el valor más alto y dónde está.","titulo":"Dónde están"}}
```

`find(notas < 5)` da `[3 5]`: los exámenes suspendidos son el tercero y el quinto. Con un segundo número, `find` se detiene después de encontrar tantas casillas: `find(notas > 7, 1)` da la primera nota por encima de 7, que está en la casilla 2.

Fíjate en la línea 4. Muchas funciones de MATLAB pueden devolver **más de un resultado**, y para recogerlos se escriben los nombres entre corchetes, a la izquierda del igual. `max` devuelve el valor más alto, `9.5000`, y la casilla donde está, `4`. Si solo escribes `mejor = max(notas)`, te quedas con el primero.

Y si ninguna casilla cumple la condición, `find` no da un error: devuelve un vector vacío, de tamaño 1×0. Para saber si está vacío se usa `isempty`.

### 5 · Asignar a varias casillas

Todo lo que sirve para leer casillas sirve también para **escribir** en ellas. Una sola línea puede cambiar todas las casillas que cumplen una condición.

:::{tip} Predice
Después de la línea 2, ¿cuántas casillas de `notas` han cambiado?
:::

```matlab
notas = [6.5 8 4 9.5 3];
notas(notas < 5) = 5
notas([1 2]) = 0
notas(notas == 0) = []
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-mascaras-5.json","config":{"etiqueta":"asignar con máscara · borrar","idea":"Asignar a una máscara cambia solo las casillas que tienen un 1. Con [], las borra. Un número se copia en todas las casillas elegidas.","titulo":"Cambiar las que cumplen la condición"}}
```

`notas(notas < 5) = 5` sube a 5 las dos notas suspendidas, la tercera y la quinta, y deja las demás como estaban. El 5 de la derecha es un solo número, y MATLAB lo copia en todas las casillas elegidas. `notas([1 2]) = 0` hace lo mismo con dos casillas dadas por su número. Y asignar `[]` a una máscara **borra** las casillas que marca: `notas(notas == 0) = []` quita los dos ceros, y `notas` se queda con tres notas.

::::{div}
:class: afondo
### 6 · Una máscara no es un vector de números

Una máscara se parece a un vector de unos y ceros, pero no es lo mismo, y MATLAB las distingue por su clase:

```matlab
v = [10 20 30];
m = logical([1 0 1])
v(m)
v([1 0 1])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/03-indices-mascaras-6.json","config":{"etiqueta":"a fondo · logical frente a double","idea":"Con un logical, el 1 significa «esta sí» y el 0, «esta no». Con un double, cada número es un número de casilla, y la casilla 0 no existe.","titulo":"logical o double"}}
```

`v(m)` da `[10 30]`: `m` es un `logical`, y MATLAB lo lee como «sí, no, sí». Pero `v([1 0 1])` es un error. `[1 0 1]` es un `double`, y MATLAB lo lee como números de casilla: la 1, la 0 y la 1. Y la casilla 0 no existe, porque se cuenta desde 1. El mensaje lo dice: los índices tienen que ser enteros positivos o valores lógicos.

La diferencia también se nota en la memoria. Un `logical` ocupa **1 byte** por casilla, y un `double`, 8. Una máscara de un millón de casillas ocupa 1 MB, en lugar de 8.

Otras dos funciones que conviene conocer:

- `nnz(m)` (*number of nonzeros*) cuenta las casillas distintas de cero: es lo mismo que `sum(m)` para una máscara, pero dice mejor lo que haces.
- Con una matriz, `find` puede devolver la fila y la columna de cada casilla, en lugar de un solo número: `[fila, columna] = find(A > 5)`. Lo verás en el capítulo de matrices.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Filtrar las notas de `notas = [6.5 8 4 9.5 3]`:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Las aprobadas | `notas(notas >= 5)` | `notas[notas >= 5]` | `notas[notas .>= 5]` |
| ¿Cuántas? | `sum(notas >= 5)` | `np.count_nonzero(notas >= 5)` | `count(>=(5), notas)` |
| ¿Dónde están las suspendidas? | `find(notas < 5)` da `[3 5]` | `np.nonzero(notas < 5)[0]` da `[2 4]` | `findall(notas .< 5)` da `[3, 5]` |
| Dos condiciones | `notas >= 7 & notas < 9` | `(notas >= 7) & (notas < 9)` | `(notas .>= 7) .& (notas .< 9)` |
| La más alta y dónde | `[m, i] = max(notas)` da 9.5 y 4 | `notas.max()`, `notas.argmax()` dan 9.5 y 3 | `findmax(notas)` da `(9.5, 4)` |

Las tres usan la misma idea, la máscara, con poca diferencia al escribirla. Lo que cambia son los números de casilla: NumPy cuenta desde 0, así que sus posiciones son una menos.
:::

## Conexiones

- Las máscaras y `find` sustituyen a muchos bucles. En el capítulo *Vectorizar* verás que en MATLAB suele ser más claro, y a menudo más rápido, preguntar a todas las casillas a la vez que recorrerlas una a una.
- `&&` y `||` volverán enseguida, en las condiciones de los `if` y los `while` del capítulo siguiente.
- En el capítulo de tablas, filtrar filas es exactamente esto: una máscara sobre una columna.

## La grieta

Con una máscara puedes cambiar todas las notas suspendidas de golpe. Pero ¿y si quieres hacer algo **distinto** según la nota: escribir «sobresaliente», «notable» o «suspenso»? ¿O repetir un cálculo hasta que se cumpla una condición? Hace falta que el programa **decida** y **repita**. Es el capítulo siguiente, [Decidir y repetir](04-decidir-repetir.md).

## Ejercicios

1. **Leer trozos.** Con `t = [12 15 9 20 18 7]`, ¿qué dan `t([2 4])`, `t(3:end)`, `t(end:-1:1)` y `t([1 1 1])`?

2. **Contar.** Con el mismo `t`, escribe una línea que diga cuántos valores son mayores que 10, y otra que dé esos valores.

3. **Dos condiciones.** ¿Qué da `t >= 10 & t <= 15`? ¿Y `t(t < 10 | t > 18)`?

4. **¿Dónde?** ¿Qué dan `find(t > 14)`, `find(t > 14, 1)` y `find(t > 100)`?

5. **Traza a mano.** ¿Cómo queda `v` después de cada línea?

   ```matlab
   v = [3 -1 4 -1 5];
   v(v < 0) = 0;
   v(v == 0) = [];
   ```

6. **El mejor y el peor.** Guarda las temperaturas de una semana, `[14 17 21 19 12 15 18]`, y escribe el código que diga cuál fue la máxima y qué día de la semana (1 a 7) se dio, y lo mismo con la mínima.

::::{div}
:class: afondo
7. **Índices lógicos y numéricos.** Con `v = [10 20 30]`, ¿qué dan `v(logical([0 1 1]))` y `v([0 1 1])`? ¿Y `v(logical([1 0]))`, con una máscara más corta que el vector?

8. **Corto o largo.** ¿Qué da `x = 0; x > 0 && 1/x > 1`? ¿Y `x > 0 & 1/x > 1`? Explica por qué el primero no llega a calcular `1/x`.
::::

## Solucionario

1. `[15 20]`, `[9 20 18 7]`, `[7 18 20 9 15 12]` (el vector al revés) y `[12 12 12]`: se puede pedir la misma casilla varias veces.
2. `sum(t > 10)` da `4`, y `t(t > 10)` da `[12 15 20 18]`.
3. `t >= 10 & t <= 15` da `[1 1 0 0 0 0]`. `t(t < 10 | t > 18)` da `[9 20 7]`.
4. `[2 4 5]`, `2` y un vector vacío de 1×0: ningún valor es mayor que 100.
5. `[3 0 4 0 5]` y después `[3 4 5]`.
6. Con `temp = [14 17 21 19 12 15 18]`: `[maxima, dia] = max(temp)` da `21` y `3`, y `[minima, dia2] = min(temp)` da `12` y `5`.

::::{div}
:class: afondo
7. `v(logical([0 1 1]))` da `[20 30]`. `v([0 1 1])` es un error, porque la casilla 0 no existe. Y `v(logical([1 0]))` da `10`: una máscara más corta se lee como si las casillas que faltan fueran 0.
8. `x > 0 && 1/x > 1` da `0`: `x > 0` ya es falso, y `&&` no necesita mirar el segundo lado, así que no lo calcula. `x > 0 & 1/x > 1` calcula los dos lados: `1/x` es `Inf`, `Inf > 1` es 1, y el resultado también es `0`. Aquí da lo mismo, pero si el segundo lado diera un error, `&&` lo evitaría.
::::
