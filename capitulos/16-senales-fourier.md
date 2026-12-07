---
title: Datos, señales y Fourier
subtitle: Escuchar las frecuencias que esconde una lista de números
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Un micrófono no graba «un la»: graba la presión del aire 44 100 veces por segundo, una lista de números. Un sismógrafo, un electrocardiograma o el péndulo del capítulo anterior dan lo mismo, listas de valores en el tiempo. Son **señales**.

Mirando la gráfica de una señal se ve si sube o baja. Lo que no se ve es de qué está **hecha**: qué frecuencias la componen y con qué fuerza. Una nota de piano y la misma nota de violín se parecen en la gráfica y suenan distinto, porque mezclan frecuencias distintas. Para verlas hace falta otra herramienta.

## La pregunta

¿Cómo se descompone una señal en sus frecuencias? ¿Y qué más se hace con datos medidos: suavizar el ruido, ajustar una curva, estimar lo que pasa entre dos medidas?

## La idea

Joseph Fourier descubrió, hace dos siglos, que cualquier señal razonable es una **suma de sinusoides**: senos y cosenos de distintas frecuencias, cada uno con su amplitud. La **transformada de Fourier** hace el camino de vuelta: de la señal, saca cuánto hay de cada frecuencia. Es el **espectro**.

En MATLAB, `fft(x)` lo calcula con la *transformada rápida de Fourier*, el algoritmo de Cooley y Tukey de 1965. Para n muestras hace del orden de n·log n operaciones en vez de n², y eso es lo que permitió analizar señales enteras en tiempo real.

:::{important} Una señal muestreada solo ve hasta la mitad
Si se toman `fs` muestras por segundo, la frecuencia de muestreo, solo se pueden distinguir frecuencias hasta `fs/2`, la **frecuencia de Nyquist**. Una frecuencia más alta no desaparece: se disfraza de otra más baja. Por eso el audio se graba a 44 100 Hz: el oído humano llega hasta unos 20 000.
:::

## Construcción

### 1 · Una señal muestreada

```matlab
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
plot(t, x)
xlabel("t (s)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-1.json","config":{"etiqueta":"muestreo · suma de senos","idea":"Cien muestras en un segundo: una cada centésima. La señal suma un seno de 5 Hz y otro de 12 Hz, la mitad de fuerte.","titulo":"Dos notas a la vez"}}
```

`fs` es la frecuencia de muestreo: 100 muestras por segundo, una cada centésima. `t` son los 100 instantes de un segundo, de 0 a 0.99.

La señal suma dos sinusoides: una de 5 Hz (cinco vueltas por segundo) y amplitud 1, y otra de 12 Hz y amplitud 0.5. En la gráfica se ve una onda con cinco jorobas y un temblor encima, pero no se lee que sean exactamente 5 y 12 Hz.

### 2 · El espectro: fft

:::{tip} Predice
La señal es la suma de dos sinusoides. ¿Cuántos picos tendrá su espectro? ¿Dónde, y de qué altura?
:::

```matlab
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
X = fft(x);
A = 2 * abs(X(1:50)) / 100;
f = 0:49;
stem(f, A)
[~, k] = maxk(A, 2);
picos = f(k)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-2.json","config":{"etiqueta":"fft · abs · stem","idea":"fft da un número complejo por frecuencia. Su módulo, escalado, es la amplitud de cada sinusoide. Salen dos picos: 1 en 5 Hz y 0.5 en 12 Hz.","titulo":"De qué está hecha la señal"}}
```

`fft(x)` da 100 números **complejos**, uno por frecuencia: 0, 1, 2… Hz, porque la resolución es fs/n = 100/100 = 1 Hz. Cada uno guarda dos cosas, la amplitud (su módulo, `abs`) y la fase (su ángulo).

Solo sirve la primera mitad, hasta Nyquist, 50 Hz: la otra mitad es su reflejo. Multiplicada por 2 y dividida entre n, el módulo da la amplitud de cada sinusoide. `stem` dibuja una línea por frecuencia, y salen **dos picos**: **1** en 5 Hz y **0.5** en 12 Hz. Todas las demás frecuencias valen del orden de 10⁻¹⁶: cero, salvo redondeos. Son las frecuencias y las amplitudes de la receta, leídas de la señal. `maxk` da los dos valores mayores, y `picos`, sus frecuencias: `[5 12]`.

### 3 · Con ruido

```matlab
rng(1)
fs = 100;
t = (0:99) / fs;
x = sin(2*pi*5*t) + 0.5*sin(2*pi*12*t);
y = x + randn(size(t));
Y = fft(y);
tiledlayout(2, 1)
nexttile
plot(t, y)
nexttile
stem(0:49, 2 * abs(Y(1:50)) / 100)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-3.json","config":{"etiqueta":"ruido · espectro","idea":"Con ruido tan fuerte como la propia señal, la gráfica en el tiempo es un garabato. En el espectro, el ruido se reparte entre todas las frecuencias y los dos picos siguen destacando.","titulo":"La señal bajo el ruido"}}
```

`randn` añade ruido normal con desviación típica 1: tan fuerte como la señal. Arriba, en el tiempo, la onda de 5 Hz casi no se reconoce.

Abajo, en el espectro, sí. El ruido se **reparte** entre todas las frecuencias, un poco en cada una, mientras que cada sinusoide concentra su energía en una sola. El pico de 5 Hz destaca claramente, con 0.90. El de 12 Hz lo tiene más difícil: mide 0.37, y el ruido, por puro azar, levanta en 25 Hz un pico algo más alto. Con tanto ruido, una componente débil puede quedar escondida. Así se encuentra una emisora de radio o un latido en un electrocardiograma: buscando el pico que sobresale del ruido.

### 4 · Suavizar: la media móvil

```matlab
rng(2)
t = linspace(0, 10, 200);
y = sin(t) + 0.3 * randn(size(t));
s = movmean(y, 15);
plot(t, y, ".")
hold on
plot(t, s, "LineWidth", 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-4.json","config":{"etiqueta":"movmean","idea":"movmean cambia cada punto por la media de los 15 que lo rodean. El ruido sube y baja, y en la media se compensa; la onda lenta sobrevive.","titulo":"Quitar el temblor"}}
```

`movmean(y, 15)` cambia cada punto por la media de una **ventana** de 15 puntos centrada en él. El ruido, que sube y baja al azar, se compensa dentro de la ventana; la onda lenta, que apenas cambia en 15 puntos, sobrevive. El ruido se apartaba del seno con una desviación típica de 0.30; tras suavizar, lo que queda se aparta 0.095.

Hay un precio: una ventana más ancha suaviza más, pero también aplana los picos de la propia señal. En frecuencias, la media móvil es un **filtro paso bajo**: deja pasar lo lento y frena lo rápido. En los extremos, donde no caben 15 puntos, `movmean` usa los que hay.

### 5 · Ajustar una curva: polyfit

:::{tip} Predice
Las temperaturas suben y luego bajan. ¿Qué polinomio se les ajustará mejor, una recta o una parábola?
:::

```matlab
h = [0 1 2 3 4 5];
T = [12.1 15.3 17.0 17.2 15.9 12.8];
p = polyfit(h, T, 2)
hh = linspace(0, 5, 100);
plot(h, T, "o")
hold on
plot(hh, polyval(p, hh))
hora = -p(2) / (2 * p(1))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-5.json","config":{"etiqueta":"polyfit · polyval","idea":"polyfit busca la parábola que mejor pasa por las seis medidas, por mínimos cuadrados. Su vértice es la hora del máximo.","titulo":"La parábola de las temperaturas"}}
```

`polyfit(h, T, 2)` busca el polinomio de grado 2 que pasa más cerca de las seis medidas, por **mínimos cuadrados**: lo mismo que la barra invertida del capítulo 11, pero con una columna más, la de h². Da los coeficientes del grado mayor al menor, como `roots`: `[-0.7768 4.0411 12.0679]`, es decir, T ≈ −0.7768 h² + 4.0411 h + 12.0679.

`polyval` evalúa la parábola en 100 horas para dibujarla lisa. Su vértice, −b/(2a), está en h = 2.6011, con 17.32 grados: la hora más cálida, entre dos medidas, que ninguna medida da por sí sola.

### 6 · Entre dos medidas: interp1

```matlab
x = 0:4;
y = [0 2 1 3 2];
xx = 0:0.1:4;
lineal = interp1(x, y, xx);
suave = interp1(x, y, xx, "spline");
plot(x, y, "o", xx, lineal, "--", xx, suave)
legend("medidas", "lineal", "spline")
v = interp1(x, y, 2.5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-6.json","config":{"etiqueta":"interp1 · lineal y spline","idea":"Interpolar no ajusta: pasa exactamente por cada medida. La lineal une los puntos con rectas; la spline, con trozos de cúbica que encajan sin esquinas.","titulo":"Rellenar los huecos"}}
```

**Interpolar** no es ajustar: la curva pasa **exactamente** por cada medida, y estima lo que hay entre ellas. La interpolación lineal une los puntos con segmentos, como `plot`. La *spline* usa trozos de cúbica que encajan sin esquinas, con la misma pendiente y la misma curvatura en cada punto.

`interp1(x, y, 2.5)` da 2, el punto medio entre 1 y 3: la lineal es la de serie. Ajustar (`polyfit`) se usa cuando las medidas tienen ruido y no conviene pasar por todas; interpolar, cuando son exactas y solo faltan valores intermedios.

::::{div}
:class: afondo
### 7 · La frecuencia del péndulo

En el capítulo anterior, el péndulo soltado desde 2.5 rad tenía un periodo de 3.2959 s, calculado con una integral elíptica. ¿Lo puede encontrar Fourier solo a partir de la señal?

```matlab
f = @(t, y) [y(2); -9.81 * sin(y(1))];
o = odeset("RelTol", 1e-10, "AbsTol", 1e-10);
fs = 20;
[t, Y] = ode45(f, (0:1199) / fs, [2.5; 0], o);
n = numel(t);
A = 2 * abs(fft(Y(:, 1))) / n;
fr = (0:n-1) * fs / n;
stem(fr(1:61), A(1:61))
[~, k] = max(A(2:n/2));
frecuencia = fr(k + 1)
periodo = 1 / frecuencia
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/16-senales-fourier-7.json","config":{"etiqueta":"a fondo · fft de una solución","idea":"ode45 da el ángulo en 1200 instantes equiespaciados, 60 segundos. El pico del espectro es la frecuencia del péndulo; y aparece otro, pequeño, al triple: el péndulo grande no es una sinusoide pura.","titulo":"El periodo, desde el espectro"}}
```

Para la FFT, las muestras deben estar **equiespaciadas**. Por eso se le pide a `ode45` la solución en 1200 instantes fijos, de 0 a 59.95 s, cada 0.05 s. Y con tolerancias finas: con las de serie, el capítulo anterior vio que la energía se escapa poco a poco, el péndulo oscila cada vez menos y su frecuencia sube. En este espectro, eso movería el pico a 0.3167 Hz.

El pico más alto cae en 0.3 Hz, un periodo de 3.3333 s. No es exactamente 3.2959: la resolución en frecuencia es fs/n = 20/1200 = 1/60 Hz, y la FFT solo ve frecuencias múltiplos de eso. La de verdad, 1/3.2959 = 0.3034 Hz, cae entre 0.3 y 0.3167, y el pico se queda en la casilla más cercana. Para afinar, hay que medir más tiempo: con una señal de T segundos, la resolución es 1/T.

Y el espectro enseña algo que la gráfica en el tiempo esconde: un segundo pico, pequeño, en 0.9167 Hz, cerca de tres veces la frecuencia del péndulo. Mide 0.099, frente a los 2.46 del principal. Un péndulo de ángulos pequeños sería una sinusoide pura, con un solo pico. El de 2.5 rad no lo es: su forma se aparta de la sinusoide, y esa diferencia aparece como **armónicos**, frecuencias múltiplo de la fundamental.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Señales y datos:

| | MATLAB | Python (NumPy, SciPy) | Julia |
|---|---|---|---|
| Transformada de Fourier | `fft(x)` | `np.fft.fft(x)` | `fft(x)` (FFTW.jl) |
| Ajuste polinómico | `polyfit(x, y, 2)` | `np.polyfit(x, y, 2)` | `fit(x, y, 2)` (Polynomials.jl) |
| Interpolación lineal | `interp1(x, y, xx)` | `np.interp(xx, x, y)` | `linear_interpolation(x, y)` (Interpolations.jl) |
| Media móvil | `movmean(y, 15)` | `pd.Series(y).rolling(15, center=True, min_periods=1).mean()` | — (a mano o con un paquete) |

Las tres FFT usan por dentro variantes del mismo algoritmo, y las de MATLAB y Julia, la misma biblioteca: FFTW. Ojo con el orden de los argumentos de `np.interp`: primero los puntos donde se quiere el valor, al revés que `interp1`.
:::

## Conexiones

- `polyfit` es mínimos cuadrados, como la barra invertida del capítulo *Álgebra lineal*; `polyval`, como en *Ecuaciones y optimización*.
- El ruido de la sección 3 es el `randn` de *Probabilidad y simulación*, con su semilla.
- La señal de la sección 7 sale de `ode45`, del capítulo *Ecuaciones diferenciales*.
- Todo el capítulo es un ensayo del proyecto final *Filtrar una señal de audio*: medir, ver el espectro y quitar lo que sobra.

## La grieta

Ni un solo bucle en todo el capítulo: la FFT de cien muestras, la media móvil de doscientos puntos y el ajuste se han hecho con funciones que operan sobre vectores enteros. En el capítulo 15, en cambio, el método de Euler necesitaba un `for`. ¿Es lo mismo escribir un bucle que operar con el vector entero? ¿Por qué se dice que en MATLAB los bucles son lentos, y es verdad todavía? Es la pregunta con la que empieza la parte IV, *MATLAB por dentro*, en su primer capítulo: *Vectorizar*.

## Ejercicios

1. **Otra nota.** Muestrea `3 * cos(2*pi*7*t)` durante un segundo con `fs = 50`. ¿Dónde está el pico de su espectro, y de qué altura?

2. **Traza a mano.** ¿Qué da `movmean([1 2 3 4 5], 3)`? Fíjate en los extremos.

3. **Disfrazada.** Muestrea `sin(2*pi*9*t)` a `fs = 10` durante un segundo. ¿En qué frecuencia sale el pico? ¿Por qué?

4. **La recta del capítulo 11.** Ajusta una recta con `polyfit` a los puntos t = 0, 1, 2, 3 e y = 1.1, 2.9, 5.2, 6.8. ¿Coincide con lo que dio la barra invertida?

5. **¿Qué falla?** Con `x = 0:4` e `y = [0 2 1 3 2]`, ¿qué da `interp1(x, y, 5)`? ¿Por qué?

6. **Ida y vuelta.** ¿Qué da `max(abs(ifft(fft(x)) - x))` con la señal de la sección 1?

::::{div}
:class: afondo
7. **Un filtro con Fourier.** Quita la componente de 12 Hz de la señal de la sección 1: pon a cero las frecuencias de 12 Hz (las dos, la de la primera mitad y su reflejo) y vuelve al tiempo con `ifft`. ¿Qué queda?

8. **Una onda cuadrada.** La onda `q = [ones(1, 50), -ones(1, 50)]` vale 1 medio segundo y −1 el otro medio, muestreada a `fs = 100`. Su espectro tiene picos en 1, 3, 5… Hz. ¿Por qué solo impares? ¿Qué alturas tienen?
::::

## Solucionario

1. Un solo pico en 7 Hz, de altura 3: la amplitud del coseno. La fase no cambia la altura del pico; `abs` la quita.

2. `[1.5 2 3 4 4.5]`. En el centro, cada valor es la media de tres; en los extremos solo hay dos, y `movmean` promedia los que hay: (1 + 2)/2 y (4 + 5)/2.

3. Sale en **1 Hz**, no en 9. Con `fs = 10`, Nyquist es 5 Hz, y 9 Hz está por encima: se disfraza de 10 − 9 = 1 Hz. Muestra a muestra, `sin(2*pi*9*t)` vale lo mismo que `-sin(2*pi*1*t)`. Es el **aliasing**, el mismo efecto que hace girar al revés las ruedas de los coches en las películas.

4. `polyfit(t, y, 1)` da `[1.9400 1.0900]`: pendiente 1.94 y ordenada 1.09, la misma recta que `[ones(4, 1) t] \ y`. Pero en el orden contrario: `polyfit` empieza por el grado mayor.

5. `NaN`. 5 está fuera del rango de las medidas, de 0 a 4, e `interp1` no **extrapola** salvo que se le pida con `"extrap"`. Extrapolar es mucho más arriesgado que interpolar: no hay medidas que lo sujeten.

6. 8.9·10⁻¹⁶: la ida y la vuelta devuelven la señal, salvo redondeos del orden de 10⁻¹⁶. Y `ifft` devuelve números **reales**: MATLAB detecta que el espectro es simétrico y quita la parte imaginaria.

::::{div}
:class: afondo
7. ```matlab
   X = fft(x);
   X([13 89]) = 0;
   limpia = ifft(X);
   max(abs(limpia - sin(2*pi*5*t)))
   ```
   La casilla 13 es la frecuencia 12 Hz (la casilla 1 es 0 Hz), y la 89, su reflejo, 100 − 12 = 88 Hz. Queda el seno de 5 Hz solo: la diferencia es 3.2·10⁻¹⁵. Es un filtro perfecto, porque 12 Hz cae justo en una casilla; con una señal de verdad, las frecuencias se reparten entre casillas vecinas.

8. Una onda cuadrada es simétrica: su segunda mitad es la primera con el signo cambiado, y eso anula todas las frecuencias pares. La teoría dice que las impares miden 4/(πk): 1.27, 0.42, 0.25… Con 100 muestras salen 1.2734, 0.4250 y 0.2557, y ceros en las pares: casi lo mismo, cada vez un poco por encima de la teoría, por el muestreo.
::::
