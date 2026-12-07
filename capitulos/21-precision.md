---
title: Precisión y tipos numéricos
subtitle: Qué guarda de verdad un número, y cuánto cabe en cada clase
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En el capítulo 1, `0.1 + 0.2 == 0.3` daba `0`. MATLAB escribía `0.3000`, pero lo guardado era 0.30000000000000004. Y `int8(200)` daba 127: el entero se quedaba en su máximo.

Desde entonces han ido saliendo más pistas. En el capítulo 11, `inv(A) * b` daba `2.0000` cuando lo guardado era 2.0000000000000004. En el 14, `f(r)` valía 4.4409e-16 en una raíz «exacta». Y en el 17, la suma en bucle y `sum` no coincidían en la octava cifra.

## La pregunta

¿Qué guarda exactamente MATLAB cuando escribes `0.1`? ¿Por qué unos decimales salen exactos y otros no? ¿Hasta dónde llega la precisión de un `double`? Y, si un `double` tiene tanta, ¿para qué sirven `single`, `int32` o `uint8`?

## La idea

Un `double` ocupa 8 bytes, 64 bits: 1 para el signo, 11 para el exponente y 52 para las cifras. Guarda los números en **binario**, como m · 2ᵉ, con 53 cifras binarias en m. Es la norma IEEE 754, la misma de casi todos los lenguajes.

Eso tiene dos consecuencias. La primera: solo se guardan exactos los números que en binario tienen pocas cifras, como 0.5 o 0.75. El 0.1 en binario es periódico, como 1/3 en decimal, y se guarda **redondeado**. La segunda: entre dos `double` seguidos hay un hueco, y el hueco crece con el número. Cerca de 1 mide 2.2·10⁻¹⁶: unas 16 cifras decimales de precisión, siempre **relativa** al tamaño del número.

:::{important} Un double guarda 16 cifras, no todas las que escribes
Casi todos los decimales se guardan redondeados a 53 cifras binarias, y cada cuenta puede redondear otra vez. Por eso dos cálculos que en papel dan lo mismo pueden diferir en la última cifra. No se comparan decimales con `==`: se comparan con una tolerancia. Y las otras clases numéricas (`single`, los enteros) cambian precisión por memoria: hay que saber cuándo compensa.
:::

## Construcción

### 1 · Lo que guarda un 0.1

:::{tip} Predice
`0.1 + 0.2 == 0.3` da `0`. ¿Y `0.5 + 0.25 == 0.75`?
:::

```matlab
x = 0.1;
t = sprintf('%.20f', x)
h = num2hex(x)
y = 0.5 + 0.25;
y == 0.75
z = 0.1 + 0.2;
z == 0.3
d = z - 0.3
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-1.json","config":{"etiqueta":"double · binario","idea":"sprintf con 20 decimales enseña el 0.1 que se guarda de verdad, y num2hex sus 64 bits en hexadecimal. 0.5 y 0.25 son potencias de 2, y la cuenta sale exacta. 0.1 y 0.2 no, y la suma se pasa de 0.3 por muy poco.","titulo":"El 0.1 que se guarda"}}
```

`sprintf('%.20f', x)` pide 20 decimales, y enseña lo que se guarda de verdad: `0.10000000000000000555`. No es 0.1, sino el `double` más cercano a 0.1. Ni siquiera `format long` lo enseña: escribe `0.100000000000000`, con 15 cifras, y las que difieren empiezan en la decimoctava. `num2hex` da sus 64 bits en hexadecimal, `3fb999999999999a`: los nueves repetidos son el periodo binario de 0.1, cortado y redondeado en la última cifra, la `a`.

0.5 y 0.25 son potencias de 2: en binario tienen una sola cifra, y se guardan exactos. Su suma, 0.75, también. Por eso `y == 0.75` da `1`.

Con 0.1 y 0.2 no pasa: los dos llegan redondeados, y la suma redondea otra vez. El resultado se pasa de 0.3 en `d` = `5.5511e-17`, una diferencia del tamaño del último bit. MATLAB escribe `z` como `0.3000`, y el visualizador enseña lo guardado, con todas sus cifras.

### 2 · Los huecos entre doubles

:::{tip} Predice
Un `double` guarda unas 16 cifras. ¿Qué dará `1e16 + 1 == 1e16`?
:::

```matlab
e1 = eps(1)
e2 = eps(1000)
e3 = eps(1e16)
a = 1e16;
a + 1 == a
m = flintmax
m + 1 == m
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-2.json","config":{"etiqueta":"eps · flintmax","idea":"eps(x) es el hueco entre x y el double siguiente, y crece con x: cerca de 1e16 ya mide 2. Sumar 1 cae en mitad del hueco, y el resultado se redondea al mismo número. flintmax es el último entero a partir del cual ya no caben todos.","titulo":"El hueco crece con el número"}}
```

`eps(x)` es la distancia entre `x` y el siguiente `double`. Cerca de 1 mide `2.2204e-16`; cerca de 1000, `1.1369e-13`, 512 veces más: el hueco se duplica cada vez que el número pasa una potencia de 2. La precisión no es fija en cifras decimales tras la coma, sino **relativa**: unas 16 cifras significativas, sea cual sea el tamaño.

Cerca de 10¹⁶, el hueco ya mide `2`. Sumar 1 cae justo en mitad del hueco, y el resultado se redondea otra vez a `a`: `a + 1 == a` da `1`. No hay error ni aviso; la cuenta simplemente se pierde.

`flintmax` es 2⁵³, 9 007 199 254 740 992 (MATLAB lo escribe `9.0072e+15`). Hasta ahí, todos los enteros caben exactos en un `double`; a partir de ahí, ya no. `m + 1 == m` da `1`: 2⁵³ + 1 no existe como `double`. Por eso, para contar con números muy grandes, hacen falta enteros de verdad, como `int64`.

### 3 · Comparar sin ==

:::{tip} Predice
Sumar 0.1 diez veces, ¿da exactamente 1?
:::

```matlab
s = 0;
for k = 1:10
    s = s + 0.1;
end
s == 1
dif = abs(s - 1)
abs(s - 1) < 1e-12
isapprox(s, 1)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-3.json","config":{"columnas":["k","s"],"etiqueta":"tolerancia · isapprox","fila_en":2,"idea":"Cada vuelta suma un 0.1 redondeado y redondea otra vez. Al final, s se queda un poco por debajo de 1, y == lo nota. Una tolerancia, o isapprox, dice si dos números están cerca.","titulo":"Diez veces 0.1"}}
```

Cada vuelta suma un 0.1 que no es 0.1, y redondea el resultado. Los errores se acumulan, y `s` acaba en 0.9999999999999999: `s == 1` da `0`. La diferencia, `dif`, es `1.1102e-16`: un solo hueco de los de la sección anterior.

La solución es preguntar otra cosa: no si son iguales, sino si están **cerca**. `abs(s - 1) < 1e-12` da `1`. Esa es una tolerancia **absoluta**: sirve para números del tamaño de 1, pero no para números de 10¹⁰, donde el hueco ya mide más que 1e-12. Para cualquier tamaño, la tolerancia debe ser **relativa**: `abs(a - b) <= 1e-12 * max(abs(a), abs(b))`.

`isapprox`, desde R2024b, hace las dos cosas a la vez. Por defecto usa una tolerancia relativa y otra absoluta de 1e-15 (5e-7 si alguno de los dos es `single`), según la documentación de MathWorks. Aquí da `1`. Con `isapprox(a, b, "loose")` o `isapprox(a, b, RelativeTolerance=1e-10)` se le da más margen.

### 4 · Enteros: poca memoria, cuentas con cuidado

:::{tip} Predice
Dos píxeles de una imagen valen 200 y 100, como `uint8`. ¿Cuánto da su media si la calculas a mano, `(p(1) + p(2)) / 2`?
:::

```matlab
p = uint8([200 100]);
s1 = p(1) + p(2)
m1 = (p(1) + p(2)) / 2
m2 = mean(p)
m3 = p(1) / 2 + p(2) / 2
r = uint8(5) - uint8(10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-4.json","config":{"etiqueta":"uint8 · saturación","idea":"Un uint8 va de 0 a 255. La suma de los dos píxeles se queda en 255 antes de dividir, y la media sale mal. mean convierte a double por dentro. Dividir antes de sumar también funciona, aquí.","titulo":"La media de dos píxeles"}}
```

Las imágenes se guardan en `uint8`: un byte por píxel, de 0 a 255, en lugar de los 8 bytes de un `double`. Una foto de 12 megapíxeles en color ocupa 36 MB así, y 288 MB en `double`.

Pero las cuentas con enteros saturan. `p(1) + p(2)` debería dar 300, y se queda en `255`. Dividir eso entre 2 da 127.5, que se redondea a `128`: una media que no es la media. `mean` no tiene el problema: convierte a `double` por dentro, y devuelve `150`, de clase `double`.

`m3` divide antes de sumar: 100 + 50 = `150`, bien, pero solo porque los dos píxeles son pares. Con 201 y 101, cada mitad se redondea por su lado, 101 y 51, y la suma da 152 en lugar de 151. La regla segura es pasar a `double` antes de calcular, con `double(p)`, y volver a `uint8` al final. Y la última línea lo confirma por abajo: `uint8(5) - uint8(10)` no da −5, sino `0`.

### 5 · single: la mitad de memoria, la mitad de cifras

```matlab
a = single(0.1)
b = double(a)
e = eps('single')
c = single(16777216) + 1
d = a + 0.2;
k = class(d)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-5.json","config":{"etiqueta":"single","idea":"Un single ocupa 4 bytes y guarda unas 7 cifras. double(a) no recupera el 0.1: enseña el 0.1 redondeado a 24 cifras binarias. A partir de 2^24, sumar 1 a un single ya no cambia nada. Un single con un double da single.","titulo":"El 0.1 en cuatro bytes"}}
```

Un `single` ocupa 4 bytes: 24 cifras binarias en vez de 53, unas 7 decimales. MATLAB escribe `a` como `0.1000`, igual que un `double`, pero lo guardado es otro número. Al pasarlo a `double`, MATLAB vuelve a escribir `0.1000`, pero el visualizador enseña lo guardado en `b`: 0.100000001490116. El error está en la octava cifra, no en la decimoséptima.

`eps('single')` es `1.1921e-07`, frente a los 2.2204e-16 del `double`. Y el último entero seguro es 2²⁴ = 16 777 216: sumarle 1 da otra vez `16777216`.

Al mezclar, gana el `single`: `a + 0.2` es de clase `single`. MATLAB elige la clase de menos precisión, igual que con los enteros, que ganan a los `double`. Los `single` se usan cuando la memoria o la velocidad importan más que las cifras: imágenes, audio, tarjetas gráficas. Para calcular, el `double`.

::::{div}
:class: afondo
### 6 · Restar dos números casi iguales

:::{tip} Predice
Para x pequeño, (1 − cos x)/x² vale casi 1/2. ¿Qué dará con x = 10⁻⁸?
:::

```matlab
x = 1e-8;
f1 = (1 - cos(x)) / x^2
f2 = 2 * sin(x/2)^2 / x^2
g1 = exp(1e-10) - 1
g2 = expm1(1e-10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/21-precision-6.json","config":{"etiqueta":"a fondo · cancelación","idea":"cos(1e-8) es tan cercano a 1 que se guarda como 1, y la resta da 0. La misma fórmula, escrita sin restar dos números casi iguales, da 0.5. expm1 calcula exp(x) - 1 sin pasar por el 1.","titulo":"Cuando restar se lo come todo"}}
```

La fórmula es correcta, y el resultado, `0`, no tiene ni una cifra buena. `cos(1e-8)` vale 1 − 5·10⁻¹⁷, y el `double` más cercano a eso es el propio 1. La resta `1 - cos(x)` da 0 exacto: las 16 cifras de los dos números eran iguales, y al restar no queda ninguna. Es la **cancelación catastrófica**.

No se arregla con más cuidado en las cuentas, sino con otra fórmula. Como 1 − cos x = 2 sen²(x/2), `f2` calcula lo mismo sin restar nada, y da `0.5000`, exactamente 0.5. Para los casos más comunes, MATLAB ya trae la fórmula buena: `expm1(x)` calcula eˣ − 1 y `log1p(x)` calcula ln(1 + x) sin pasar por el 1. `g1` y `g2` se escriben igual, `1.0000e-10`, pero lo guardado no: `g1` tiene mal la octava cifra.

El orden de las sumas también cuenta. La serie 1 + 1/2 + … + 1/10⁶, sumada en un bucle de principio a fin, se equivoca en 7.4·10⁻¹³; sumada al revés, de los términos pequeños a los grandes, en 4.8·10⁻¹⁴, unas quince veces menos. Sumando primero los pequeños, estos se juntan entre sí antes de perderse en el hueco de un total grande.

Y en los extremos, los `double` tienen límites: `realmax`, `1.7977e+308`; por encima, `Inf`. `realmin`, `2.2251e-308`, es el positivo más pequeño con todas sus cifras; por debajo quedan números con menos cifras, hasta `eps(0)`, `4.9407e-324`. Incluso hay un cero con signo: `-0 == 0` da `1`, pero `1 / -0` da `-Inf`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Decimal por defecto | `double` | `float` (también 64 bits) | `Float64` |
| `0.1 + 0.2 == 0.3` | `0` | `False` | `false` |
| El hueco cerca de 1 | `eps` | `sys.float_info.epsilon` | `eps()` |
| Comparar con tolerancia | `isapprox(a, b)` | `math.isclose(a, b)` | `isapprox(a, b)` o `a ≈ b` |
| Entero que se pasa | `int8(127) + 1` da 127 (satura) | `int` no tiene límite; `np.int8` da la vuelta: −128 | `Int8(127) + Int8(1)` da −128 (da la vuelta) |
| Convertir 200 a 8 bits | `int8(200)` da 127 | `np.int8(200)`: error | `Int8(200)`: `InexactError` |
| Sumar dos `uint8`, 200 y 100 | satura: 255 | con NumPy da la vuelta: 44 | da la vuelta: 44 |
| Precisión simple | `single(0.1)` | `np.float32(0.1)` | `Float32(0.1)` o `0.1f0` |
| Más cifras | no, en MATLAB base | `fractions`, `decimal` | `big(2)^100`, `BigFloat` |

Comprobado aquí con Python 3.13, NumPy 2.5 y Julia 1.13. Los tres usan los mismos `double`, así que sus decimales dan exactamente lo mismo; donde se separan es en los enteros. MATLAB satura; NumPy y Julia dan la vuelta, como el procesador; y los `int` de Python crecen sin límite.

Un detalle: en Python, sumar 0.1 diez veces con un bucle da 0.9999999999999999, como en MATLAB, pero `sum([0.1] * 10)` da 1.0. Desde Python 3.12, `sum` usa un algoritmo de más precisión para los decimales.
:::

## Conexiones

- 0.1 + 0.2, `int8(200)` y la división de enteros vienen de *MATLAB como calculadora*.
- `inv` frente a la barra invertida, y la matriz de Hilbert, de *Álgebra lineal y la barra invertida*.
- Las tolerancias de `fzero` y de `ode45`, de *Ecuaciones y optimización* y *Ecuaciones diferenciales*.
- La suma en bucle frente a `sum`, de *Vectorizar*.

## La grieta

Con lo que acabamos de ver, comprobar un programa ya no es mirar si el resultado es igual al esperado, sino si está **cerca**. ¿Cómo se escriben esas comprobaciones para que se ejecuten solas, cada vez que cambia el código? ¿Y qué hace un programa cuando algo va mal: un dato fuera de rango, un archivo que no existe? Empieza la parte V, *Trabajar como profesional*, con *Errores y pruebas*.

## Ejercicios

1. **Exactos y no exactos.** ¿Qué dan `0.1 * 3 == 0.3` y `0.25 * 3 == 0.75`? ¿Por qué no lo mismo?

2. **El primer entero que falta.** ¿Cuál es el primer entero positivo que no se puede guardar en un `double`? Compruébalo con `flintmax`.

3. **Tres píxeles.** `p = uint8([250 240 230])`. ¿Qué dan `sum(p)`, `(p(1) + p(2) + p(3)) / 3` y `mean(p)`?

4. **Ida y vuelta.** ¿Qué da `int16(100) * 400 / 400`? ¿Y `int16(100) / 400 * 400`?

5. **Un single grande.** `x = single(1e8)`. ¿Qué da `x + 1 == x`? ¿Cuánto mide el hueco de `x`?

6. **Tolerancia absoluta y relativa.** `a = 0.1 * 3 * 1e10; b = 3e9;`. ¿Qué dan `a == b`, `abs(a - b) < 1e-12` e `isapprox(a, b)`? ¿Cuál de las tres comparaciones es la buena aquí?

::::{div}
:class: afondo
7. **El orden de los sumandos.** Suma 1/k para k de 1 a 10⁶ de dos maneras: de 1 a 10⁶ y de 10⁶ a 1. Compara las dos sumas con `sum(1 ./ (1:1e6))`. ¿Cuál se parece más? ¿Por qué?

8. **Los bordes.** ¿Qué dan `realmax * 2`, `realmax * 2 / 2`, `realmin / 2 > 0` y `x = 1e-20; (1 + x) - 1`?
::::

## Solucionario

1. `0.1 * 3 == 0.3` da `0`: 0.1 llega redondeado, y la multiplicación redondea otra vez, a 0.30000000000000004. `0.25 * 3 == 0.75` da `1`: 0.25 y 0.75 tienen pocas cifras en binario y todo es exacto.

2. 2⁵³ + 1 = 9 007 199 254 740 993. `flintmax` es 2⁵³, y `flintmax + 1 == flintmax` da `1`: el número siguiente a 2⁵³ que existe como `double` es 2⁵³ + 2.

3. `sum(p)` da `720`, de clase `double`. No satura: `sum` suma los enteros en `double` y devuelve un `double`. En cambio, `(p(1) + p(2) + p(3)) / 3` da `85`: la suma satura en 255 antes de dividir. `mean(p)` da `240`, la media de verdad, en `double`.

4. `int16(100) * 400` se queda en 32767, el máximo de un `int16`; entre 400 da 81,9, que se redondea a `82`. La otra da `0`: `int16(100) / 400` es 0,25, que se redondea a 0, y 0 por 400 es 0. Con enteros, el orden de las operaciones cambia el resultado.

5. `x + 1 == x` da `1`. El hueco de `x`, `eps(x)`, es `8`: un `single` cerca de 10⁸ salta de 8 en 8, y sumar 1 se pierde en el redondeo.

6. `a` es 3000000000.0000005, no 3e9: `a == b` da `0`, y `abs(a - b) < 1e-12` también, porque la diferencia es `4.7684e-07`, mucho mayor que 1e-12. `isapprox(a, b)` da `1`. La buena es la relativa: la diferencia es justo un hueco, porque cerca de 3·10⁹ el hueco entre dos `double` ya mide `4.7684e-07`, y ninguna cuenta puede acercarse más que eso.

::::{div}
:class: afondo
7. De 1 a 10⁶ da 14.392726722864989; de 10⁶ a 1, 14.392726722865772; `sum`, 14.392726722865719. La suma al revés es la más precisa: se equivoca en 4.8·10⁻¹⁴ frente a 7.4·10⁻¹³ (comparadas con la suma exacta, calculada con más precisión). Al empezar por los grandes, el total crece enseguida, y cada 1/k pequeño pierde sus últimas cifras en el hueco del total. Y `sum` acierta todavía más: se equivoca en 5.3·10⁻¹⁵. MathWorks no documenta en qué orden suma `sum` por dentro, pero no lo hace de uno en uno como un bucle.

8. `realmax * 2` da `Inf`, y `Inf / 2` sigue siendo `Inf`: lo que se desborda no vuelve. `realmin / 2 > 0` da `1`: por debajo de `realmin` aún hay números, con menos cifras. Y `(1 + x) - 1` da `0`, no 1e-20: 1 + 10⁻²⁰ se redondea a 1, porque el hueco cerca de 1 mide 2·10⁻¹⁶.
::::
