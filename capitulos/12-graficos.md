---
title: Gráficos
subtitle: Ver los datos con plot, figuras y ejes
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En el capítulo anterior, la barra invertida dio la recta que mejor se ajusta a cuatro medidas: `y = 1.09 + 1.94 t`. Pero un par de números convence poco. Lo que convence es **verlo**: los cuatro puntos, la recta, y lo cerca que pasa de cada uno.

MATLAB es famoso por sus gráficos desde el principio. Con una línea se dibuja una curva, y con unas pocas más, una figura lista para un informe.

## La pregunta

¿Cómo se dibujan datos en MATLAB? ¿Qué es exactamente una figura, y qué hay dentro de ella?

## La idea

`plot(x, y)` no dibuja funciones: dibuja **puntos**. Toma el primer valor de `x` con el primero de `y`, el segundo con el segundo, y así hasta el final, y une cada punto con el siguiente con un segmento recto. Una curva, para MATLAB, es una lista de puntos lo bastante juntos como para parecer lisa.

Lo que se dibuja vive dentro de una jerarquía de objetos:

- la **figura**, la ventana;
- dentro, los **ejes**, con sus marcas, su título y su leyenda;
- y dentro de los ejes, las **líneas**, las barras o las superficies.

:::{important} Puntos, no funciones; objetos, no dibujos
`plot(x, sin(x))` no sabe que existe el seno: recibe dos vectores de números y une sus puntos. Y cada cosa que aparece en la figura es un **objeto** de tipo `handle`, como los del capítulo *Clases propias*: si cambias una de sus propiedades, el dibujo cambia en el momento.
:::

Los visualizadores de este capítulo tienen una caja más, **Figura**: la imagen que MATLAB tiene dibujada después de cada línea.

## Construcción

### 1 · Los puntos y la recta

:::{tip} Predice
El programa dibuja primero los cuatro puntos y después la recta. ¿Qué crees que pasaría sin la línea `hold on`?
:::

```matlab
t = [0; 1; 2; 3];
y = [1.1; 2.9; 5.2; 6.8];
c = [ones(4, 1) t] \ y;
plot(t, y, "o")
hold on
plot(t, c(1) + c(2) * t)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-1.json","config":{"etiqueta":"plot · \"o\" · hold on","idea":"El primer plot marca los cuatro puntos con círculos. hold on sujeta los ejes, y el segundo plot añade la recta encima, sin borrar los puntos.","titulo":"Ver el ajuste"}}
```

El primer `plot` abre una figura y marca cada medida con un círculo: el tercer argumento, `"o"`, dice cómo dibujar. Sin él, `plot` uniría los puntos con segmentos.

`hold on` «sujeta» los ejes. Sin esa línea, el segundo `plot` **borraría** los puntos y dibujaría solo la recta: cada `plot` empieza en limpio, salvo que se le diga lo contrario. Con ella, la recta se añade encima, con otro color, y se ve de un vistazo lo cerca que pasa de cada medida.

### 2 · Una curva es una lista de puntos

```matlab
x = linspace(0, 2*pi, 7);
plot(x, sin(x))
x = linspace(0, 2*pi, 100);
plot(x, sin(x))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-2.json","config":{"etiqueta":"linspace · plot","idea":"Con 7 puntos, la curva se ve hecha de trozos rectos. Con 100, los trozos son tan cortos que parece lisa. El segundo plot borra el primero, porque no hay hold on.","titulo":"De 7 puntos a 100"}}
```

Con 7 puntos, el seno sale hecho de seis trozos rectos: se ven las esquinas. Con 100, los trozos son tan cortos que la curva parece lisa. Pero sigue siendo lo mismo: puntos unidos por segmentos.

Aquí no hay `hold on`, así que el segundo `plot` borra el primero. Es lo que se quiere: la curva buena sustituye a la tosca.

### 3 · Títulos, ejes y leyenda

```matlab
x = linspace(0, 2*pi, 100);
plot(x, sin(x), "LineWidth", 2)
hold on
plot(x, cos(x), "--")
title("Seno y coseno")
xlabel("x (radianes)")
ylabel("valor")
legend("sin(x)", "cos(x)")
grid on
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-3.json","config":{"etiqueta":"title · xlabel · legend · grid","idea":"Cada línea añade una pieza a la figura: el grosor, una segunda curva discontinua, el título, los nombres de los ejes, la leyenda y la cuadrícula.","titulo":"Una figura completa"}}
```

Cada línea añade una pieza, y la caja **Figura** la enseña en cuanto aparece:

- `"LineWidth", 2` es una pareja de **nombre y valor**: el grosor de la línea, que de serie es 0.5.
- `"--"` dibuja la segunda curva discontinua. MATLAB le da sola el color siguiente de su lista, el naranja.
- `title`, `xlabel` e `ylabel` ponen el título y los nombres de los ejes.
- `legend` nombra las líneas en el orden en que se dibujaron, y `grid on` añade la cuadrícula.

### 4 · Barras e histograma, en una rejilla

:::{tip} Predice
En `notas` hay ocho números. ¿Cuántas barras tendrá el gráfico de barras? ¿Y el histograma?
:::

```matlab
notas = [7 5 9 6 8 4 7 6];
tiledlayout(2, 1)
nexttile
bar(notas)
title("Cada nota")
nexttile
histogram(notas, 3.5:1:9.5)
title("Cuántas hay de cada")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-4.json","config":{"etiqueta":"tiledlayout · nexttile · bar · histogram","idea":"tiledlayout parte la figura en dos casillas. En la primera, bar dibuja una barra por nota. En la segunda, histogram cuenta cuántas notas caen en cada intervalo.","titulo":"Dos gráficos, una figura"}}
```

`tiledlayout(2, 1)` parte la figura en una rejilla de 2 filas y 1 columna, y `nexttile` pasa a la casilla siguiente. Cada casilla tiene sus propios ejes.

Los dos gráficos se parecen, pero cuentan cosas distintas:

- `bar` dibuja **una barra por dato**: ocho barras, cada una tan alta como su nota.
- `histogram` **cuenta**: cuántas notas caen en cada intervalo. Los bordes `3.5:1:9.5` centran un intervalo en cada nota entera, del 4 al 9. Salen seis barras: el 6 y el 7 aparecen dos veces, y las demás notas, una.

`tiledlayout` llegó en R2019b. En programas más antiguos verás `subplot`, que hace lo mismo con menos opciones.

### 5 · Nubes de puntos

```matlab
altura = [160 172 155 181 168 175];
peso = [55 70 50 82 63 72];
scatter(altura, peso, "filled")
xlabel("altura (cm)")
ylabel("peso (kg)")
xlim([150 190])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-5.json","config":{"etiqueta":"scatter · xlim","idea":"scatter dibuja una pareja (altura, peso) por persona, sin unir los puntos. xlim fija los límites del eje horizontal.","titulo":"Una nube de puntos"}}
```

`scatter` dibuja un punto por pareja y no los une: aquí, unir a una persona con la siguiente no tendría sentido. La nube sube hacia la derecha, porque las personas más altas de la lista pesan más.

`xlim([150 190])` fija los límites del eje horizontal. Sin esa línea, MATLAB los elige solo, ajustados a los datos.

### 6 · Cada dibujo es un objeto

```matlab
x = linspace(0, 2*pi, 100);
p = plot(x, sin(x));
p.LineWidth = 3;
p.Color = "red";
ax = gca;
ax.YLim = [-2 2];
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-6.json","config":{"etiqueta":"objetos gráficos · gca","idea":"plot devuelve la línea que dibuja, y gca devuelve los ejes. Son objetos handle: cambiar p.LineWidth, p.Color o ax.YLim cambia el dibujo en el momento.","titulo":"Cambiar el dibujo por sus propiedades"}}
```

Con una salida, `plot` devuelve la **línea** que ha dibujado, un objeto de la clase `matlab.graphics.chart.primitive.Line`. Y `gca` (*get current axes*) devuelve los **ejes**.

Los dos son objetos `handle`, como el `Contador` del capítulo 10. Por eso `p.LineWidth = 3` no cambia una copia: cambia la línea de la figura, en el momento. `p.Color = "red"` pone la línea en rojo, y MATLAB guarda el color como tres números, rojo, verde y azul: `[1 0 0]`. `ax.YLim = [-2 2]` amplía el eje vertical, y el seno se queda en la franja del medio.

::::{div}
:class: afondo
### 7 · Superficies

Para dibujar `z = f(x, y)` hace falta una altura para cada punto de una rejilla del plano. `meshgrid` construye esa rejilla.

```matlab
[X, Y] = meshgrid(1:3, 1:2)
[X, Y] = meshgrid(-2:0.25:2);
Z = X .* exp(-X.^2 - Y.^2);
surf(X, Y, Z)
colorbar
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/12-graficos-7.json","config":{"etiqueta":"a fondo · meshgrid · surf","idea":"meshgrid repite los x en cada fila y los y en cada columna: casilla a casilla, X e Y dan las coordenadas de un punto de la rejilla. Z es la altura sobre cada punto, y surf la dibuja.","titulo":"Una superficie"}}
```

La primera línea enseña qué hace `meshgrid` con una rejilla pequeña. `X` repite los valores de x, `1 2 3`, en cada fila; `Y` repite los de y, `1` y `2`, en cada columna. Casilla a casilla, `(X(i, j), Y(i, j))` es un punto de la rejilla: los seis puntos, sin escribir un solo bucle.

Con la rejilla de verdad, de 17 × 17 puntos, `Z` se calcula con operaciones **elemento a elemento**, `.*` y `.^`, como en el capítulo *Matrices*. `surf` dibuja la superficie: una colina donde x es positiva y un valle donde es negativa. `colorbar` añade la barra que dice qué altura es cada color.

Para guardar una figura como imagen, `exportgraphics(gcf, "superficie.png")` la escribe en un archivo, recortada a su contenido. Es la que se usa para este libro, y llegó en R2020a.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Gráficos:

| | MATLAB | Python (matplotlib) | Julia (Plots.jl) |
|---|---|---|---|
| Unir puntos | `plot(x, y)` | `plt.plot(x, y)` | `plot(x, y)` |
| Añadir otra línea | `hold on` y otro `plot` | otro `plt.plot`, sin más | `plot!(x, y)` |
| Título | `title("…")` | `plt.title("…")` | `title!("…")` |
| Rejilla de gráficos | `tiledlayout(2, 1)` y `nexttile` | `plt.subplots(2, 1)` | `plot(p1, p2, layout = (2, 1))` |
| Guardar la imagen | `exportgraphics(gcf, "f.png")` | `plt.savefig("f.png")` | `savefig("f.png")` |

En MATLAB, los gráficos vienen con el lenguaje. En Python y en Julia son paquetes que hay que instalar. Y cambia el comportamiento por defecto: en matplotlib, cada `plot` se **añade** a los ejes; en MATLAB, sin `hold on`, los **borra**.
:::

## Conexiones

- La recta de la sección 1 es la de mínimos cuadrados del capítulo *Álgebra lineal y la barra invertida*.
- Las líneas y los ejes son objetos `handle`, como los del capítulo *Clases propias*, y se cambian igual, propiedad a propiedad.
- `meshgrid` y las operaciones `.*` y `.^` son las del capítulo *Matrices*.
- En *Datos, señales y Fourier* y en el proyecto *Filtrar una señal de audio*, cada resultado se entiende dibujándolo.

## La grieta

Todos los datos de este capítulo los has escrito a mano: las notas, las alturas, las medidas. Pero muchos datos salen del **azar**: mil tiradas de un dado, el ruido de una medida, la cola de un supermercado. ¿Cómo se fabrican números al azar en un ordenador, que hace siempre lo mismo? ¿Y qué forma tiene su histograma? Es el capítulo siguiente, *Probabilidad y simulación*.

## Ejercicios

1. **Una parábola.** Dibuja `y = x.^2` para `x` entre −2 y 2 con 50 puntos. Repítelo con 5 puntos. ¿Qué cambia?

2. **Traza a mano.** ¿Qué puntos une `plot(1:3, [2 4 1])`, y en qué orden?

3. **¿Qué falla?** Con `x = 1:10` y `y = x(1:9).^2`, `plot(x, y)` da un error. ¿Por qué? ¿Qué dice MATLAB?

4. **Dos casillas.** Dibuja el seno y el coseno entre 0 y 2π en una rejilla de 1 fila y 2 columnas, cada uno con su título.

5. **Un dado.** Las tiradas son `d = [3 1 4 1 5 6 2 6 5 3 5 6]`. Haz su histograma con un intervalo centrado en cada cara. ¿Cuántas veces salió cada una?

6. **El color de serie.** Tras `p = plot(1:3)`, ¿qué vale `p.Color`? Con `hold on` y `q = plot(3:-1:1)`, ¿qué vale `q.Color`?

::::{div}
:class: afondo
7. **La rejilla a mano.** ¿Qué dan `[X, Y] = meshgrid(1:2, 1:3)`? ¿De qué tamaño son `X` e `Y`?

8. **Curvas de nivel.** Con la `Z` de la sección 7, `contour(X, Y, Z)` dibuja las curvas de nivel. ¿Qué son? ¿Por qué casi todas salen de dos en dos?
::::

## Solucionario

1. `x = linspace(-2, 2, 50); plot(x, x.^2)`. Con 5 puntos, `x` vale −2, −1, 0, 1 y 2: la parábola sale como cuatro segmentos rectos, con un pico en el 0, en vez de una curva lisa.

2. Une (1, 2) con (2, 4), y (2, 4) con (3, 1): dos segmentos, uno que sube y otro que baja.

3. `x` tiene 10 elementos e `y`, 9: no se pueden emparejar. MATLAB se para con el error `MATLAB:samelen`: *Specify the coordinates as vectors or matrices of the same size, or as a vector and a matrix that share the same length in at least one dimension.*

4. ```matlab
   x = linspace(0, 2*pi, 100);
   tiledlayout(1, 2)
   nexttile
   plot(x, sin(x))
   title("Seno")
   nexttile
   plot(x, cos(x))
   title("Coseno")
   ```

5. `histogram(d, 0.5:1:6.5)`. El 1 salió 2 veces; el 2, 1; el 3, 2; el 4, 1; el 5, 3, y el 6, 3. Lo da `h.Values` con `h = histogram(d, 0.5:1:6.5)`: `[2 1 2 1 3 3]`.

6. `p.Color` es `[0.0660 0.4430 0.7450]`, el azul, primer color de la paleta *gem*, la de serie con el tema claro. `q.Color` es `[0.8660 0.3290 0]`, el naranja, el segundo. Con el tema oscuro, que las figuras siguen desde R2025a, la paleta es otra, *glow*, y los números cambian.

::::{div}
:class: afondo
7. `X` es `[1 2; 1 2; 1 2]` e `Y`, `[1 1; 2 2; 3 3]`. Las dos son de 3 × 2: tantas filas como valores de y, y tantas columnas como valores de x.

8. Una curva de nivel une los puntos que están a la misma altura, como en un mapa topográfico. MATLAB elige nueve alturas, de −0.4 a 0.4 de 0.1 en 0.1 (lo dice `LevelList`). Salen de dos en dos porque la superficie es simétrica: por cada curva de la colina, a una altura positiva, hay otra en el valle, a la misma altura con signo menos. La de altura 0 va sola: es la recta x = 0, donde `Z` vale 0.
::::
