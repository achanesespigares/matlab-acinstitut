---
title: MATLAB como calculadora
subtitle: Expresiones, variables, ans y el punto y coma
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Las calculadoras científicas tienen una tecla llamada **Ans**. Guarda el último resultado: haces una cuenta, pulsas **Ans × 2** y la calculadora sigue a partir de ahí, sin que tengas que copiar el número. Es muy cómoda, pero solo recuerda una cosa, la última. En cuanto haces otra cuenta, el resultado anterior se pierde.

## La pregunta

¿Cómo se guarda un resultado con un **nombre** que diga qué es, para usarlo más tarde? ¿Y qué clase de cosas se pueden guardar, además de números?

## La idea

MATLAB lee **expresiones** y las evalúa: escribes `3 * 4` y contesta `12`. Si no le das nombre al resultado, lo guarda en una variable llamada `ans`, como la tecla de la calculadora. Para darle nombre se usa el signo igual: `total = 3 * 4` se lee «total recibe 3 por 4». A partir de ahí, `total` vale 12 en cualquier expresión.

Hay un detalle que no tiene ningún otro lenguaje de la colección. Si la línea **no** termina en punto y coma, MATLAB enseña el resultado en la ventana de comandos. Si termina en punto y coma, lo calcula igual, pero no lo enseña.

Cada valor tiene además una **clase**, y la función `class` la dice. Un número es de la clase `double`, un texto entre comillas simples es un `char` y el resultado de una comparación es un `logical`. Y todo valor tiene un **tamaño**, porque en MATLAB todo es una matriz: un número suelto es una matriz de 1 × 1.

:::{important} El nombre guarda el valor, no la cuenta
`total = 3 * 4` guarda el **resultado**, 12, no la fórmula. Si después cambias algo de lo que se usó para calcularlo, `total` no se entera. En esto MATLAB no se parece a una hoja de cálculo.
:::

## Construcción

### 1 · Las operaciones

Los operadores son los de siempre: `+`, `-`, `*`, `/` y `^` para la potencia. MATLAB añade uno que no tiene ninguna calculadora, la **división por la izquierda**: `2 \ 6` es «6 entre 2» y da `3`. Ahora parece una rareza; en el capítulo de álgebra lineal será la forma de resolver sistemas de ecuaciones.

```matlab
7 + 2
7 / 2
7 ^ 2
2 \ 6
mod(7, 2)
2 + 3 * 4 ^ 2
```

Las respuestas son `9`, `3.5000`, `49`, `3`, `1` y `50`. La última sigue el orden de siempre: primero la potencia (`4 ^ 2` = 16), después el producto (`3 * 16` = 48) y al final la suma. Si quieres otro orden, usa paréntesis: `(2 + 3) * 4` da `20`.

Fíjate en `3.5000`. MATLAB guarda 3,5, pero lo **enseña** con cuatro decimales, porque ese es su formato de pantalla por defecto, `format short`. Cuando el resultado es entero, como `7 / 7`, enseña solo `1`. El número guardado es el mismo en los dos casos: un `double`.

Para el cociente y el resto de una división entera no hay operador, sino funciones. `mod(7, 2)` da el resto, `1`, y `floor(7 / 2)` redondea hacia abajo y da el cociente, `3`.

MATLAB trae las funciones matemáticas habituales. Se escriben con su nombre y el valor entre paréntesis:

- `sqrt(16)` da `4` y `abs(-4)` da `4`.
- `exp(1)` da `2.7183`, el número *e*.
- `log(100)` es el logaritmo neperiano, `4.6052`. Para otras bases están `log10(100)`, que da `2`, y `log2(8)`, que da `3`.
- `round(3.14159, 2)` redondea a dos decimales y da `3.1400`. (GNU Octave no admite ese segundo número: allí `round` solo redondea al entero.)
- `pi` ya viene definido, y `sin(pi / 2)` da `1`. Las funciones trigonométricas trabajan en radianes; para grados están `sind`, `cosd` y `tand`: `sind(30)` da `0.5000`.

Y una costumbre de la pizarra que MATLAB **no** admite: el producto hay que escribirlo siempre. Si `x` vale 3, `2*x + 1` da `7`, pero `2x + 1` es un error de sintaxis, y MATLAB lo explica: *Unexpected 'x'. Check for missing multiplication operator*.

### 2 · ans, el resultado sin nombre

Cuando una línea calcula algo y no le da nombre, MATLAB lo guarda en `ans`. Se puede usar en la línea siguiente, como la tecla de la calculadora.

:::{tip} Predice
¿Cuánto vale `ans` después de la línea 4? ¿Y `y` al final?
:::

```matlab
7 / 2
ans * 2
x = 3;
2 * x + 1
y = ans - 1
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculadora-1.json","config":{"etiqueta":"ans · el último resultado","idea":"Cada línea sin nombre deja su resultado en ans, y borra el anterior. Las asignaciones, como x = 3, no tocan ans.","titulo":"ans, como la tecla de la calculadora"}}
```

`ans` vale primero `3.5000` y después `7`. La línea 3 no lo cambia, porque da nombre a su resultado. La línea 4 vuelve a no dar nombre, así que `ans` pasa a valer `7` otra vez, ahora como resultado de `2 * x + 1`. Y la última línea usa ese `ans`: `y` vale `6`.

`ans` es cómodo para probar cosas en la ventana de comandos, pero en un programa es peligroso: cualquier línea sin nombre lo cambia sin avisar. Lo que vayas a necesitar después, guárdalo con un nombre.

### 3 · Dar nombre a un resultado

:::{tip} Predice
En el programa de abajo, el precio cambia de 40 a 50 en la línea 5. ¿Cuánto vale `final` en la última línea: 34 o 42.5?
:::

```matlab
precio = 40;
descuento = 0.15;
final = precio * (1 - descuento)
final
precio = 50;
final
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculadora-2.json","config":{"columnas":["precio","descuento","final"],"etiqueta":"asignación · =","idea":"final se calcula una vez, en la línea 3, con el precio de entonces. Cambiar precio después no recalcula final: MATLAB guardó el número, no la fórmula.","titulo":"El nombre guarda el valor"}}
```

`final` sigue valiendo 34. Para que use el precio nuevo hay que volver a ejecutar la línea 3.

Mira también la ventana de comandos. Las líneas 1, 2 y 5 terminan en punto y coma y no enseñan nada. La línea 3 no lo lleva y enseña `final = 34`. Y las líneas 4 y 6 son solo un nombre: escribir el nombre de una variable enseña su valor, sin cambiar nada.

:::{note} El punto y coma, en la práctica
En la ventana de comandos se suele dejar sin punto y coma lo que se quiere ver. En un programa largo, al revés: casi todas las líneas lo llevan, para que la ventana de comandos no se llene de resultados intermedios. Si un programa escribe más de lo que esperabas, busca la línea a la que le falta el punto y coma.
:::

Los nombres de las variables pueden llevar letras, números y guiones bajos, y tienen que empezar por una letra. MATLAB distingue mayúsculas de minúsculas: `Precio` y `precio` son dos variables distintas. Y las letras tienen que ser las del alfabeto inglés: `año` no es un nombre válido, así que se escribe `anio` o `anyo`.

### 4 · Las clases básicas

Todo valor tiene una clase, y `class` la dice. Las básicas son estas:

| Clase | Ejemplos | Para qué |
|---|---|---|
| `double` | `17`, `1.74`, `-0.5` | todos los números, enteros o no, si no dices otra cosa |
| `char` | `'Lucía'`, `'3'` | texto entre comillas simples |
| `string` | `"Hola"` | texto entre comillas dobles |
| `logical` | `true`, `false`, `17 >= 18` | el resultado de una comparación: 1 o 0 |

En MATLAB, `17` y `17.0` son exactamente lo mismo: un `double`. No hay una clase aparte para los enteros, salvo que la pidas, y lo verás en el apartado «A fondo». Para el texto hay dos clases, y la diferencia importará en el capítulo de textos. Por ahora basta con saber que las comillas simples hacen un `char` y las dobles, un `string`.

:::{tip} Predice
`str2double('3.5')` convierte un texto en número. ¿Qué crees que dará `str2double('hola')`: un error, un cero o algo distinto?
:::

```matlab
edad = 17;
altura = 1.74;
nombre = 'Lucía';
saludo = "Hola";
mayor = edad >= 18
n = str2double('3.5')
m = str2double('hola')
nota = total + 1
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculadora-3.json","config":{"etiqueta":"clases · conversión","idea":"Mira la clase y el tamaño de cada variable: double 1×1, char 1×5, string 1×1, logical 1×1. str2double convierte un texto en número; si no puede, da NaN. Usar una variable que no existe es un error.","titulo":"Cada valor, con su clase y su tamaño"}}
```

Fíjate en los tamaños. `edad` es un `double` de 1×1: un solo número. `nombre` es un `char` de 1×5: una fila de cinco caracteres. `saludo`, en cambio, es un `string` de 1×1, porque un `string` guarda el texto entero como un solo elemento.

`str2double('hola')` no se detiene con un error: devuelve `NaN`, el valor de MATLAB para decir «esto no es un número». Mira `m` en la memoria. Es cómodo, pero también traicionero: el programa sigue con un `NaN` dentro, y todo lo que se calcule con él dará `NaN`.

La última línea sí es un error. `total` no existe, y MATLAB se detiene con el mensaje *Unrecognized function or variable 'total'*. Lo que hubiera debajo ya no se ejecutaría.

::::{div}
:class: afondo
### 5 · Cómo guarda MATLAB un número

MATLAB guarda los `double` en **coma flotante de doble precisión**: 64 bits por número, el estándar IEEE 754 que usan casi todos los lenguajes. Con 64 bits caben unos 15 o 16 dígitos significativos, y muchos decimales que parecen sencillos, como 0,1, no tienen representación exacta en binario. Por eso pasa esto:

```matlab
a = 0.1 + 0.2
a == 0.3
abs(a - 0.3) < 1e-12
1 / 0
0 / 0
b = int8(200)
c = int32(7) / int32(2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/01-calculadora-4.json","config":{"etiqueta":"a fondo · coma flotante y enteros","idea":"a se enseña como 0.3000, pero lo guardado es 0.30000000000000004: por eso == da 0. Los enteros de MATLAB no dan la vuelta: se quedan en su máximo, y la división redondea.","titulo":"0.1 + 0.2 no es 0.3"}}
```

La ventana de comandos enseña `a = 0.3000`, y parece que todo va bien. Pero el formato `short` redondea a cuatro decimales **para enseñarlo**. Lo guardado es `0.30000000000000004`, y por eso `a == 0.3` da `0`, es decir, falso. Para ver todas las cifras se usa `format long`, o `fprintf('%.17g\n', a)`.

La lección práctica es **no comparar decimales con `==`**. Se compara la diferencia con una tolerancia pequeña: `abs(a - 0.3) < 1e-12` da `1`. La función `eps` da la distancia entre 1 y el siguiente `double`: `2.2204e-16`.

Hay además valores especiales:

- `Inf` y `-Inf`, el infinito: `1 / 0` da `Inf`. MATLAB no se detiene con un error.
- `NaN` (*not a number*), un resultado indefinido: `0 / 0` da `NaN`. Ni siquiera es igual a sí mismo: `NaN == NaN` da `0`. Para saber si algo es `NaN` está `isnan`.
- `realmax`, el mayor `double`: `1.7977e+308`.

Si pides enteros de verdad, MATLAB tiene clases para ellos: `int8`, `int16`, `int32` e `int64`, y sus versiones sin signo, `uint8`… Se comportan distinto que en otros lenguajes en dos cosas:

- **Saturan.** Un `int8` va de −128 a 127, y `int8(200)` da `127`, el máximo, en lugar de dar la vuelta como hacen C o Julia. También `intmax('int64') + 1` se queda en `9223372036854775807`.
- **Redondean.** `int32(7) / int32(2)` no da 3, sino `4`: el resultado exacto, 3,5, se redondea al entero más cercano, y los empates se alejan del cero. Para el cociente de siempre, `idivide(int32(7), int32(2))`, que da `3`.

Y al mezclar un entero con un `double`, el resultado es entero: `int32(5) * 2.6` da `13`, de clase `int32`. Lo que no se puede es mezclar dos clases de enteros distintas: `int32(5) + int8(1)` es un error.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Guardar un resultado, dividir y comparar decimales:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Asignar | `x = 0.1 + 0.2` | `x = 0.1 + 0.2` | `x = 0.1 + 0.2` |
| ¿Es igual a 0.3? | `x == 0.3` da `0` | `x == 0.3` da `False` | `x == 0.3` da `false` |
| Comparar con tolerancia | `abs(x - 0.3) < 1e-12` | `math.isclose(x, 0.3)` | `x ≈ 0.3` |
| ¿Qué clase o tipo tiene? | `class(x)` da `double` | `type(x)` da `float` | `typeof(x)` da `Float64` |
| Cociente entero de 7 entre 2 | `floor(7 / 2)` da `3` | `7 // 2` da `3` | `div(7, 2)` da `3` |
| Redondear 2,5 | `round(2.5)` da `3` | `round(2.5)` da `2` | `round(2.5)` da `2.0` |

Los tres lenguajes guardan los decimales con el mismo estándar, así que fallan exactamente igual en la comparación directa. Donde no coinciden es al redondear un empate: MATLAB se aleja del cero, y Python y Julia van al par más cercano.
:::

## Conexiones

- Que **todo sea una matriz** es la idea central de MATLAB. Aquí solo has visto matrices de 1 × 1; desde el capítulo siguiente, las variables guardarán filas enteras de números, y las operaciones se harán sobre todas a la vez.
- Los valores **lógicos** de las comparaciones serán la base de los filtros y de las decisiones con `if`.
- La **división por la izquierda**, `\`, volverá en el capítulo de álgebra lineal: `A \ b` resuelve el sistema de ecuaciones `A x = b`.

## La grieta

Hasta ahora cada nombre guarda un único valor. Pero las notas de una clase, las temperaturas de un mes o los precios de una tienda son muchos valores de la misma clase. ¿Hay que inventar un nombre para cada uno? En el capítulo siguiente, [Vectores y el operador dos puntos](02-vectores.md), la respuesta es que no: en MATLAB, un nombre puede guardar una fila entera de números.

## Ejercicios

1. **El cociente y el resto.** ¿Qué dan `floor(7 / 2)` y `mod(7, 2)`? ¿Cómo usarías `mod` para saber si un número es par?

2. **El orden de las operaciones.** Predice y después comprueba: `2 + 3 * 4 ^ 2`, `(2 + 3) * 4` y `-2 ^ 2`.

3. **Traza a mano.** ¿Qué escribe la ventana de comandos con este programa?

   ```matlab
   x = 5;
   y = x * 2;
   x = 1
   y
   ```

4. **Las clases.** ¿Qué devuelve `class` con cada uno de estos valores: `3`, `3.0`, `'3'`, `"3"` y `3 > 2`?

5. **De km/h a m/s.** Guarda una velocidad de 72 km/h en una variable y calcula, en otra, su valor en metros por segundo. ¿Por qué MATLAB escribe `20` y no `20.0000`, si la cuenta lleva una división?

6. **Redondear de cuatro maneras.** ¿Qué dan `round(-2.5)`, `fix(-3.7)`, `floor(-3.7)` y `ceil(-3.2)`? Describe con tus palabras qué hace cada función.

::::{div}
:class: afondo
7. **La raíz que no vuelve.** ¿Qué da `sqrt(2) ^ 2 == 2`? Escribe una comparación que sí diga que son iguales, y averigua con `fprintf('%.17g\n', sqrt(2) ^ 2)` qué número se ha guardado.

8. **Los límites de los enteros.** ¿Qué dan `uint8(250) + 10` e `int8(-200)`? ¿Y `int32(5) + int8(1)`? Explica qué pasa en cada caso.
::::

## Solucionario

1. `3` y `1`. Un número `n` es par cuando el resto al dividirlo entre 2 es 0: `mod(n, 2) == 0` da `1` si es par y `0` si no lo es.
2. `50` (primero la potencia, después el producto, al final la suma), `20` y `-4`. En `-2 ^ 2` la potencia va antes que el signo menos: es `-(2 ^ 2)`.
3. Escribe `x = 1` y después `y = 10`. Las dos primeras líneas terminan en punto y coma y no enseñan nada. `y` se calculó con el valor que tenía `x` en la segunda línea; cambiar `x` después no la recalcula.
4. `double`, `double`, `char`, `string` y `logical`. `3` y `3.0` son el mismo valor, un `double`.
5. Por ejemplo, `v_kmh = 72;` y `v_ms = v_kmh * 1000 / 3600`, que escribe `v_ms = 20`. La división da un `double`, como siempre en MATLAB, pero el resultado es entero y el formato `short` no le pone decimales. No hay ninguna diferencia entre un 20 «entero» y un 20 «decimal».
6. `-3`, `-3`, `-4` y `-3`. `round` va al entero más cercano y, en un empate, se aleja del cero. `fix` corta los decimales (va hacia el cero). `floor` va siempre hacia abajo y `ceil` siempre hacia arriba.

::::{div}
:class: afondo
7. `0`, falso, porque `sqrt(2)` no se guarda exacto y al elevarlo al cuadrado sale `2.0000000000000004`. La comparación con tolerancia es `abs(sqrt(2) ^ 2 - 2) < 1e-12`, que da `1`.
8. `uint8(250) + 10` da `255`: un `uint8` va de 0 a 255 y la suma se queda en el máximo. `int8(-200)` da `-128`, el mínimo de un `int8`. Y `int32(5) + int8(1)` es un error: MATLAB no suma enteros de dos clases distintas, porque no sabría en cuál dar el resultado.
::::
