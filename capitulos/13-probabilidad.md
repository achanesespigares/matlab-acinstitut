---
title: Probabilidad y simulación
subtitle: El azar en un ordenador que hace siempre lo mismo
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Lanza un dado 6000 veces. ¿Cuántos seises saldrán? Unos mil, pero no exactamente mil. ¿Y si son 23 personas en una clase: qué probabilidad hay de que dos cumplan años el mismo día? Hay preguntas de probabilidad que se resuelven con una fórmula, otras con mucho trabajo, y casi todas, de forma aproximada, **probando**: se repite el experimento muchas veces y se cuenta.

Repetir un experimento diez mil veces a mano es imposible. Al ordenador le cuesta una fracción de segundo, siempre que sepa tirar dados.

## La pregunta

¿Cómo saca números al azar un ordenador, que hace siempre lo mismo? ¿Y cómo se usan esos números para responder preguntas de probabilidad?

## La idea

Los números «al azar» de MATLAB no son azar de verdad: salen de una fórmula. Cada número se calcula a partir del anterior, y la sucesión entera parte de un número inicial, la **semilla**. Con la misma semilla, sale la misma sucesión. Se llaman números **pseudoaleatorios**: parecen azar, pasan las pruebas del azar, y se pueden repetir.

Que se puedan repetir es una ventaja. Un experimento que da otros resultados cada vez que lo ejecutas no se puede comprobar. Por eso los programas de este capítulo empiezan con `rng(n)`, que fija la semilla: así las trazas salen iguales en tu MATLAB y en el de este libro.

:::{important} Simular es contar
Para estimar una probabilidad, se repite el experimento muchas veces y se cuenta en cuántas ocurre lo que se busca. La proporción se acerca a la probabilidad cuanto más se repite: es la **ley de los grandes números**. Y en MATLAB, repetir no exige un bucle: una matriz de números al azar son miles de experimentos a la vez.
:::

Las funciones de este capítulo son todas de MATLAB base:

- `rand`, números decimales entre 0 y 1, todos igual de probables;
- `randi`, enteros, como un dado;
- `randn`, números de la campana de Gauss;
- `rng`, la semilla.

## Construcción

### 1 · La semilla

:::{tip} Predice
`a` y `c` se calculan con la misma semilla, 42. `b` sale justo después de `a`. ¿Cuáles serán iguales?
:::

```matlab
rng(42)
a = rand(1, 3)
b = rand(1, 3)
rng(42)
c = rand(1, 3)
iguales = isequal(a, c)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-1.json","config":{"etiqueta":"rng · rand","idea":"rng(42) fija la semilla. rand da tres números entre 0 y 1; el siguiente rand sigue la sucesión, y da otros. Con la misma semilla otra vez, la sucesión vuelve a empezar: c es igual que a.","titulo":"Azar que se repite"}}
```

`rand(1, 3)` da tres números entre 0 y 1: `0.3745 0.9507 0.7320`. El siguiente `rand` sigue la sucesión donde se quedó, y da otros tres: `0.5987 0.1560 0.1560`. Los dos últimos parecen iguales, pero no lo son: lo guardado es 0.15601864… y 0.15599452…, que coinciden en las cuatro cifras que enseña la ventana de comandos.

Después, `rng(42)` vuelve a poner la semilla, y la sucesión empieza de nuevo: `c` sale **igual** que `a`, número a número. `isequal` lo confirma con un 1.

Al abrir MATLAB, la semilla es 0 y el generador es el *Mersenne Twister*. Si no fijas la semilla, cada sesión empieza igual; si quieres números distintos cada vez, `rng("shuffle")` toma la semilla del reloj.

### 2 · Tirar un dado

```matlab
rng(1)
d = randi(6, 1, 10)
seises = sum(d == 6)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-2.json","config":{"etiqueta":"randi · contar con una máscara","idea":"randi(6, 1, 10) da diez enteros del 1 al 6, como diez tiradas de un dado. d == 6 marca los seises, y sum los cuenta.","titulo":"Diez tiradas"}}
```

`randi(6, 1, 10)` da una fila de diez enteros entre 1 y 6, todos igual de probables: diez tiradas de un dado. Han salido `3 5 1 2 1 1 2 3 3 4`.

Para contar los seises no hace falta un bucle: `d == 6` es una máscara, como en el capítulo *Índices, máscaras y find*, y `sum` cuenta sus unos. Aquí no ha salido **ningún** seis: `seises` vale 0. Con diez tiradas, eso no dice nada del dado; se esperaban uno o dos, y que no salga ninguno pasa en una de cada seis rondas de diez tiradas, más o menos.

### 3 · Seis mil tiradas

```matlab
rng(2)
d = randi(6, 1, 6000);
cuenta = histcounts(d, 0.5:1:6.5)
histogram(d, 0.5:1:6.5)
proporcion = cuenta / 6000
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-3.json","config":{"etiqueta":"histcounts · histogram","idea":"Con 6000 tiradas, cada cara sale unas mil veces, pero ninguna exactamente mil. histcounts da las cuentas; histogram las dibuja.","titulo":"La ley de los grandes números"}}
```

`histcounts` cuenta cuántas tiradas caen en cada intervalo, sin dibujar nada, y `histogram` dibuja lo mismo. Las cuentas son `1013 1039 1031 974 965 978`: todas cerca de mil, ninguna exactamente mil.

Divididas entre 6000, son las **frecuencias relativas**: `0.1688 0.1732 0.1718 0.1623 0.1608 0.1630`. Todas rondan 1/6 = 0.1667. Con más tiradas se acercarían más.

### 4 · La media se estabiliza

```matlab
rng(3)
n = 2000;
d = randi(6, 1, n);
media = cumsum(d) ./ (1:n);
plot(media)
yline(3.5, "--")
final = media(end)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-4.json","config":{"etiqueta":"cumsum · yline","idea":"cumsum suma las tiradas una a una: la casilla k es la suma de las k primeras. Dividida entre k, es la media tras k tiradas. Al principio salta; después se queda cerca de 3.5.","titulo":"La media tras cada tirada"}}
```

`cumsum(d)` es la **suma acumulada**: su casilla k es la suma de las k primeras tiradas. Dividida, casilla a casilla, entre `1:n`, da la media después de cada tirada, sin un bucle.

La figura lo cuenta todo. Al principio, la media salta: tras una tirada, es lo que haya salido. Después se calma y se queda pegada a la línea discontinua, 3.5, la media teórica de un dado: (1 + 2 + 3 + 4 + 5 + 6) / 6. Tras 2000 tiradas, vale 3.5290.

### 5 · Calcular π tirando puntos

:::{tip} Predice
Se tiran puntos al azar en un cuadrado de lado 1. ¿Qué parte caerá dentro del cuarto de círculo de radio 1?
:::

```matlab
rng(4)
n = 3000;
x = rand(n, 1);
y = rand(n, 1);
dentro = x.^2 + y.^2 <= 1;
scatter(x(dentro), y(dentro), 6, "filled")
hold on
scatter(x(~dentro), y(~dentro), 6, "filled")
axis equal
piAprox = 4 * mean(dentro)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-5.json","config":{"etiqueta":"Monte Carlo · máscara","idea":"Cada punto (x, y) cae dentro del cuarto de círculo si x² + y² ≤ 1. La proporción de puntos dentro se acerca al área, π/4; por cuatro, a π.","titulo":"El método de Monte Carlo"}}
```

El cuarto de círculo ocupa π/4 del cuadrado, un 78,5 %. Así que la proporción de puntos que caen dentro se acerca a π/4, y por cuatro, a π.

`dentro` es una máscara de 3000 casillas: 1 si el punto cumple x² + y² ≤ 1. Su media es la proporción. Con 3000 puntos sale `piAprox` = 3.1227. Es el **método de Monte Carlo**: calcular un número con el azar. Se usa cuando la cuenta exacta es imposible, desde integrales en muchas dimensiones hasta el riesgo de una cartera de inversiones.

### 6 · La campana de Gauss

```matlab
rng(5)
z = randn(1, 10000);
m = mean(z)
s = std(z)
histogram(z, "Normalization", "pdf")
hold on
t = linspace(-4, 4, 200);
plot(t, exp(-t.^2 / 2) / sqrt(2*pi), "LineWidth", 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-6.json","config":{"etiqueta":"randn · std · Normalization","idea":"randn da números de la normal estándar: media 0, desviación típica 1. El histograma, escalado para que su área sea 1, se pega a la curva de la campana.","titulo":"Diez mil números normales"}}
```

`randn` da números de la **distribución normal estándar**: la mayoría cerca de 0, pocos lejos, y casi ninguno más allá de 3 o −3. Su media teórica es 0 y su desviación típica, 1. Con diez mil números salen `m` = 0.0063 y `s` = 1.0003.

`"Normalization", "pdf"` cambia la altura de las barras: ya no es la cuenta de cada intervalo, sino la **densidad**, de forma que el área total de las barras es 1. Así el histograma se puede comparar con la curva de la campana, e^(−t²/2)/√(2π), que se dibuja encima. Se pegan.

::::{div}
:class: afondo
### 7 · El problema del cumpleaños

En una clase de 23 personas, ¿qué probabilidad hay de que dos cumplan años el mismo día? Parece poca, porque el año tiene 365 días. La simulación dice otra cosa.

```matlab
rng(6)
fechas = randi(365, 23, 2000);
ordenadas = sort(fechas);
repetida = any(diff(ordenadas) == 0);
simulada = mean(repetida)
exacta = 1 - prod((365:-1:343) / 365)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/13-probabilidad-7.json","config":{"etiqueta":"a fondo · simulación vectorizada","idea":"Cada columna de fechas es una clase de 23 personas: 2000 clases a la vez. sort ordena cada columna; diff == 0 marca dos fechas iguales seguidas; any dice si en la columna hay alguna.","titulo":"Dos mil clases a la vez"}}
```

Cada **columna** de `fechas` es una clase: 23 cumpleaños al azar. Hay 2000 columnas, así que son 2000 clases simuladas a la vez, sin un bucle. La cadena es esta:

- `sort` ordena cada columna, y dos fechas iguales quedan juntas;
- `diff` resta cada fecha de la siguiente, y un 0 es una fecha repetida;
- `any` mira cada columna, y da 1 si tiene algún 0.

La media de `repetida` es la proporción de clases con un cumpleaños compartido: 0.4995, la mitad. La cuenta exacta multiplica la probabilidad de que todos sean distintos, 365/365 · 364/365 · … · 343/365, y la resta de 1: 0.5073. **Más de la mitad**, con solo 23 personas. La simulación se queda un poco por debajo: con 2000 clases, un error de un 1 % es lo normal. La intuición falla porque no se compara a una persona con las demás, sino a todas las parejas: con 23 personas hay 253 parejas.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Números al azar:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Fijar la semilla | `rng(42)` | `g = np.random.default_rng(42)` | `Random.seed!(42)` |
| Decimales en [0, 1) | `rand(1, 3)` | `g.random(3)` | `rand(3)` |
| Enteros del 1 al 6 | `randi(6, 1, 10)` | `g.integers(1, 7, 10)` | `rand(1:6, 10)` |
| Normales | `randn(1, 5)` | `g.standard_normal(5)` | `randn(5)` |
| Generador de serie | Mersenne Twister | PCG64 | Xoshiro256++ |

La misma semilla no da los mismos números en los tres: cada lenguaje usa su propio generador. Con una excepción curiosa: la forma antigua de NumPy, `np.random.seed(42)` y `np.random.rand(3)`, usa también el Mersenne Twister, y da los mismos tres números que MATLAB, 0.3745, 0.9507 y 0.7320. En Python, `default_rng` crea un **generador** propio, y los números salen de él; en Julia, `Random.seed!` pide antes `using Random`.
:::

## Conexiones

- Contar con `sum` y `mean` sobre una máscara es lo del capítulo *Índices, máscaras y find*.
- `histogram`, `scatter`, `plot` y `hold on` son los del capítulo *Gráficos*.
- La simulación del cumpleaños hace 2000 experimentos con operaciones sobre matrices enteras: es *Vectorizar*, en la parte IV.
- La semilla es lo que hace que las trazas de este libro salgan iguales cada vez que GitHub las vuelve a calcular.

## La grieta

¿Con cuántas personas pasa del 50 % la probabilidad del cumpleaños? El ejercicio 7 lo averigua probando, número a número: 22, 23… Funciona porque son pocos. Pero muchas preguntas piden un número que no se puede probar uno a uno: ¿dónde corta una curva al eje?, ¿dónde está el mínimo de un coste? Son ecuaciones que nadie resuelve despejando. MATLAB tiene herramientas para buscar esas soluciones. Es el capítulo siguiente, *Ecuaciones y optimización*.

## Ejercicios

1. **Una moneda.** Con `rng(1)`, `c = randi([0 1], 1, 100)` son cien lanzamientos: 1 es cara. ¿Cuántas caras salen?

2. **Traza a mano.** Tras `rng(5); a = rand; rng(5); b = rand;`, ¿qué vale `a == b`? ¿Y si se quita el segundo `rng(5)`?

3. **Dos dados.** Simula 10 000 tiradas de dos dados y suma cada pareja. ¿Qué suma sale más? ¿Con qué frecuencia, comparada con 6/36?

4. **Barajar.** ¿Qué da `randperm(5)`? ¿Puede repetir un número?

5. **Otro intervalo.** ¿Cómo se obtienen números al azar entre 2 y 5, todos igual de probables? ¿Cuál será su media?

6. **¿Cuántos números?** ¿Cuántos números da `rand(3)`? ¿Y `rand(1, 3)`?

::::{div}
:class: afondo
7. **Cincuenta personas.** Calcula la probabilidad exacta de un cumpleaños compartido en una clase de 50. ¿Y a partir de cuántas personas pasa del 50 %?

8. **El error de Monte Carlo.** Repite la estimación de π con 100, 10 000 y 1 000 000 de puntos (con `rng(4)` antes de cada una). ¿Cómo baja el error?
::::

## Solucionario

1. Salen 49 caras: `sum(c)`. Cerca de 50, pero no 50 justas.

2. `a == b` es 1 (verdadero): con la misma semilla, el primer `rand` da el mismo número. Sin el segundo `rng(5)`, `b` es el número **siguiente** de la sucesión, y `a == b` es 0.

3. ```matlab
   rng(7)
   s = randi(6, 1, 10000) + randi(6, 1, 10000);
   cuenta = histcounts(s, 1.5:1:12.5);
   [veces, k] = max(cuenta)
   ```
   La suma más frecuente es el 7: sale 1687 veces de 10 000, una frecuencia de 0.1687, cerca de 6/36 = 0.1667. Hay seis parejas que suman 7, más que cualquier otra suma.

4. Una ordenación al azar de los números del 1 al 5: con `rng(1)`, `3 5 4 1 2`. No repite nunca: es una **permutación**, como barajar cinco cartas.

5. `2 + 3 * rand(1, n)`: `rand` da números entre 0 y 1; por 3, entre 0 y 3; más 2, entre 2 y 5. La media teórica es el punto medio, 3.5.

6. `rand(3)` da una matriz de 3 × 3: **nueve** números. Para tres, hay que escribir `rand(1, 3)`. Es la misma regla que `zeros(3)` y `ones(3)`.

::::{div}
:class: afondo
7. `1 - prod((365:-1:316) / 365)` da 0.9704 para 50 personas. Pasa del 50 % con 23: con 22 es 0.4757, y con 23, 0.5073.

8. Con 100 puntos el error es 0.14 (sale 3.0000); con 10 000, 0.0032 (3.1448), y con 1 000 000, 0.0014 (3.1430). En promedio, al multiplicar los puntos por 100 el error se divide entre 10: baja como 1/√n. Pero cada estimación es una sola tirada, y la suerte se nota: de 100 a 10 000 el error se ha dividido entre 44, y de 10 000 a 1 000 000, solo entre 2,3. Para ganar una cifra decimal, de media, hay que tirar cien veces más puntos.
::::
