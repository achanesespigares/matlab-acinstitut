---
title: Rendimiento y paralelismo
subtitle: Dónde se va el tiempo de un programa, cómo se mide sin adivinar, y qué puede hacer de verdad el paralelismo
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En el capítulo 17, vectorizar hizo una suma 35 veces más rápida, y en el 18 vimos que una copia de 80 MB tarda decenas de milisegundos. Medimos con `timeit` y con `tic` y `toc`, pero siempre algo que ya sospechábamos que era lento.

En el anterior, un Live Script volvía a ejecutar una sección cada vez que se movía un deslizador. Si esa sección tarda diez segundos, el deslizador no sirve de nada.

## La pregunta

¿Dónde se va el tiempo de un programa, y cómo se sabe sin adivinar? ¿Qué conviene cambiar primero: el algoritmo, el código o la máquina? Y el ordenador tiene varios núcleos: ¿cuánto se gana repartiendo el trabajo entre ellos, y qué hace falta para hacerlo en MATLAB?

## La idea

Antes de cambiar nada para que vaya más rápido, hay que **medir**. Casi siempre, el tiempo se va en unas pocas líneas, y no suelen ser las que uno cree. El **perfilador** de MATLAB dice cuáles son.

Y hay un orden para atacarlas. Primero, el **algoritmo**: hacer menos trabajo gana más que hacerlo deprisa. Después, el **código**: vectorizar, reservar la memoria y no repetir cálculos dentro de un bucle. Y al final, el **paralelismo**, que tiene un techo: la parte del programa que no se puede repartir.

:::{important} Mide, cambia lo que pesa y vuelve a medir
Una optimización que no se ha medido es una suposición. Mide con `timeit` o con el perfilador, cambia primero el algoritmo, y repartir entre núcleos, lo último: solo acelera la parte que se puede repartir, y nunca más allá de lo que deja la otra.
:::

## Construcción

### 1 · Hacer menos trabajo

:::{tip} Predice
¿Hay algún número repetido en `v`? ¿Cuántas parejas compara el doble bucle?
:::

```matlab
v = [7 3 9 3 5 9];
comparaciones = 0;
hay = false;
for i = 1:numel(v)
    for j = i+1:numel(v)
        comparaciones = comparaciones + 1;
        if v(i) == v(j)
            hay = true;
        end
    end
end
hay, comparaciones
s = sort(v)
repetidos = any(diff(s) == 0)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/25-rendimiento-1.json","config":{"columnas":["i","j","comparaciones","hay"],"etiqueta":"contar el trabajo","idea":"El doble bucle compara cada número con todos los que van detrás: 15 parejas con 6 números. Ordenados, los repetidos quedan juntos, y basta con mirar cada número y el siguiente: 5 comparaciones.","titulo":"Buscar repetidos de dos maneras"}}
```

El doble bucle compara cada número con todos los que tiene detrás: el primero, con 5; el segundo, con 4… En total, 5 + 4 + 3 + 2 + 1 = 15 parejas. Con *n* números son *n*(*n* − 1)/2: con 1000, ya son 499 500.

Ordenados, los repetidos quedan uno al lado del otro: `s` es `[3 3 5 7 9 9]`. Basta con mirar cada número y el siguiente. `diff(s)` da las 5 diferencias, y un repetido es una diferencia 0. Ordenar también cuesta, pero mucho menos: el trabajo de `sort` crece como *n* log *n*, y el del doble bucle, como *n*².

Con 6 números no se nota. Con 5000 números al azar, en un ordenador de GitHub, el doble bucle tardó 22,9 ms, y `sort` con `diff`, 0,077 ms: unas 300 veces menos. Ninguna vectorización ni ningún núcleo de más acerca el doble bucle a eso. El algoritmo va primero.

### 2 · No repetir lo que no cambia

:::{tip} Predice
¿Cuántas veces se calcula `mean(x)`? ¿Cambia su valor de una vuelta a otra?
:::

```matlab
x = [2 4 4 4 5 5 7 9];
llamadas = 0;
suma = 0;
for k = 1:numel(x)
    m = mean(x);
    llamadas = llamadas + 1;
    suma = suma + (x(k) - m)^2;
end
llamadas
desv = sqrt(suma / numel(x))
m = mean(x);
desv2 = sqrt(sum((x - m).^2) / numel(x))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/25-rendimiento-2.json","config":{"columnas":["k","m","suma"],"etiqueta":"fuera del bucle","idea":"mean(x) da 5 en todas las vueltas, porque x no cambia: el bucle la calcula 8 veces para nada. Calculada una vez, fuera, el resultado es el mismo.","titulo":"Una media que se calcula ocho veces"}}
```

La desviación de las notas a su media necesita la media. Dentro del bucle, `mean(x)` se calcula en cada vuelta, 8 veces, y da siempre 5: `x` no cambia. Cada vez recorre los 8 números. En total, el bucle hace unas 8 × 8 = 64 sumas para calcular una media que bastaba calcular una vez.

Fuera del bucle, se calcula una vez. Y el resto se puede escribir sin bucle, como en el capítulo 17: `desv2` también da 2.

Con 20 000 números, el bucle con la media dentro tardó 114 ms, y con la media fuera, 0,2 ms. Es lo mismo que el doble bucle de la sección 1: un trabajo que crece como *n*², escondido dentro de una sola línea de aspecto inocente.

### 3 · El techo del paralelismo

:::{tip} Predice
El 90 % de un programa se puede repartir entre núcleos; el 10 % no. Con 1024 núcleos, ¿cuántas veces más rápido va?
:::

```matlab
p = 0.9;
nucleos = [1 2 4 8 16 64 1024];
acel = 1 ./ ((1 - p) + p ./ nucleos)
limite = 1 / (1 - p)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/25-rendimiento-3.json","config":{"etiqueta":"ley de Amdahl","idea":"Si el programa tardaba 1, la parte que no se reparte sigue tardando 1 − p, y la que se reparte tarda p dividido entre los núcleos. Con p = 0,9, por muchos núcleos que haya, nunca baja de 0,1: va como mucho 10 veces más rápido.","titulo":"Lo que no se puede repartir"}}
```

Si el programa tardaba 1, con *N* núcleos la parte que se reparte tarda *p*/*N*, y la que no, sigue tardando 1 − *p*. La aceleración es 1 / ((1 − *p*) + *p*/*N*). Es la **ley de Amdahl**.

Con 2 núcleos, 1,82 veces más rápido; con 4, 3,08; con 1024, 9,91. Nunca 10: el 10 % que no se reparte sigue tardando lo mismo. (`limite` sale `10.0000`, y no `10`, porque 1 − 0,9 no es exactamente 0,1: es lo del capítulo 21.) Si solo se reparte la mitad, el techo es 2, y con 4 núcleos se llega a 1,6.

Y eso, si repartir fuera gratis. No lo es: hay que preparar a los trabajadores, mandarles los datos y recoger los resultados. Con poco trabajo, cuesta más el reparto que lo que se gana.

### 4 · Medir

`tic` y `toc` miden el tiempo entre las dos órdenes: sirven para hacerse una idea. Pero una sola medida engaña. La primera vez que se llama a una función, MATLAB tiene que leerla y prepararla, y tarda más: en GitHub, con una función pequeña, 0,109 ms la primera llamada y 0,073 ms la segunda. Y los tiempos cambian un poco de una ejecución a otra. `timeit(@() f(x))` llama a la función varias veces, descarta las primeras y da un tiempo típico.

Para saber **dónde** se va el tiempo, el perfilador:

```matlab
profile on
informe(y);
profile off
profile viewer
```

`profile viewer` abre un informe con cada función que se ha ejecutado, cuántas veces se ha llamado y cuánto tiempo ha pasado dentro, línea a línea. `profile("info")` da lo mismo como una estructura, para leerlo desde el código.

Aquí, `informe` llama a tres funciones: `limpia`, `ordena` y `resume`, cada una una vez. ¿Cuál es la lenta? El perfilador lo dice: `ordena`. En GitHub, `informe` tardó 13,1 ms en total, porque su tiempo incluye el de las tres; de ellos, `ordena` se llevó 10,1 ms, `resume` 2,6 y `limpia` 0,3. `ordena` es la que hay que mirar: aunque las otras dos no tardaran nada, el informe solo ganaría un 22 %.

### 5 · Los núcleos que ya usas

Muchas funciones de MATLAB ya usan todos los núcleos sin que lo pidas: multiplicar matrices grandes, resolver sistemas con `\` o la transformada de Fourier, por ejemplo. Es el **multihilo implícito**. `maxNumCompThreads` dice cuántos hilos de cálculo puede usar MATLAB.

En GitHub, este libro arranca MATLAB con un solo hilo, para que los resultados salgan iguales en cada máquina: `maxNumCompThreads` da 1. Y así arrancado, MATLAB no deja cambiarlo: `maxNumCompThreads("automatic")` da el error *MATLAB has computational multithreading disabled*. Por eso, lo que se gana no se mide aquí. Con un hilo, el producto de dos matrices de 2000 × 2000 tardó 382 ms. En tu ordenador, mídelo con `timeit(@() M * M)` después de `maxNumCompThreads(1)` y después de `maxNumCompThreads("automatic")`.

Un bucle en el que cada vuelta necesita el resultado de la anterior no tiene nada que repartir: va igual con un hilo que con muchos.

Por eso vectorizar no solo quita el bucle: también da a MATLAB operaciones grandes, que puede repartir entre los núcleos por su cuenta.

::::{div}
:class: afondo
### 6 · Paralelismo a mano

**`parfor`.** Un `parfor` es un `for` cuyas vueltas se pueden hacer en cualquier orden, y por eso se pueden repartir entre trabajadores:

```matlab
c = zeros(1, 6);
parfor k = 1:6
    c(k) = k^2;
end
```

Cada vuelta tiene que poder hacerse sola: no puede usar lo que calculó otra. Repartirlas entre varios trabajadores necesita la **Parallel Computing Toolbox**. [Sin ella, MATLAB ejecuta el bucle en serie, y el orden de las vueltas no está garantizado](https://www.mathworks.com/help/matlab/ref/parfor.html). En GitHub, sin la toolbox instalada, un `parfor` que escribe el número de cada vuelta hizo las vueltas al revés: de la 6 a la 1. El resultado, `c`, es el mismo: `[1 4 9 16 25 36]`.

**`parfeval` y `backgroundPool`.** Desde R2021b, MATLAB tiene, sin toolbox, un grupo de trabajadores que trabajan en segundo plano, `backgroundPool`. `parfeval` le manda una función y devuelve enseguida un **futuro**, un objeto que tendrá el resultado cuando acabe:

```matlab
f = parfeval(backgroundPool, @magic, 1, 3);   % 1 resultado, de magic(3)
% … el programa sigue con otras cosas …
r = fetchOutputs(f)                            % espera, si hace falta, y lo recoge
```

En GitHub, `f` es un objeto `parallel.FevalFuture` y `r`, el cuadrado mágico de 3 × 3. Pero [sin la toolbox, `backgroundPool` tiene un solo trabajador](https://www.mathworks.com/help/matlab/ref/parallel.backgroundpool.html): `pool.NumWorkers` da 1. No sirve para ir más rápido, sino para no esperar: una carga de datos o un cálculo largo van por detrás, mientras el programa (o una aplicación con botones) sigue respondiendo.

Con la toolbox, `parpool` abre tantos trabajadores como núcleos, y `parfor` y `parfeval` reparten de verdad. Aun así, Amdahl sigue mandando: lo primero, siempre, el algoritmo y la medida.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Medir una vez | `tic`, `toc` | `time.perf_counter()` | `@time` |
| Medir bien | `timeit(@() f(x))` | `timeit` | `@btime` (BenchmarkTools) |
| Perfilador | `profile on` / `profile viewer` | `cProfile` | `@profile` (Profile) |
| Multihilo implícito | sí, en operaciones con vectores y matrices grandes | en NumPy (álgebra lineal) | en el álgebra lineal (BLAS) |
| Bucle en paralelo | `parfor` (toolbox) | `multiprocessing`, `concurrent.futures` | `Threads.@threads` |
| Una tarea en segundo plano | `parfeval(backgroundPool, …)` | `concurrent.futures.Executor.submit` | `Threads.@spawn` |
| Recoger el resultado | `fetchOutputs(f)` | `f.result()` | `fetch(t)` |

Comprobado aquí con Python 3.13 y Julia 1.13. Julia trae hilos en el propio lenguaje: se arranca con `julia -t 4` y `Threads.@threads` reparte un bucle sin nada más. En Python, durante años, los hilos no podían ejecutar código de Python a la vez por el GIL. Desde 3.13 hay una versión experimental sin él, y por eso para repartir cálculos se usan procesos.
:::

## Conexiones

- Vectorizar, `timeit`, y el coste de crecer un vector, de *Vectorizar*.
- El coste de una copia, de *Copia al escribir*.
- Las funciones anónimas que reciben `timeit` y `parfeval`, de *Funciones anónimas y ámbitos*.
- Las secciones que se vuelven a ejecutar con un deslizador, de *Live Scripts*.

## La grieta

Con este capítulo se cierra la parte V, y el libro ha recorrido el lenguaje entero: los datos, las funciones, cómo trabaja MATLAB por dentro y cómo se trabaja con él. Falta juntarlo todo en algo de verdad: unos datos que llegan con ruido, un modelo, una figura que lo explica. Es lo que hacen los dos proyectos del final. El primero, *Filtrar una señal de audio*.

## Ejercicios

1. **Contar antes de medir.** ¿Cuántas parejas compara el doble bucle de la sección 1 con 1000 números? ¿Y con 10 000? ¿Cuántas veces más, al multiplicar los datos por 10?

2. **Una sola medida.** Mides una función con `tic` y `toc` y da 40 ms; la mides otra vez y da 3 ms. ¿Qué ha pasado? ¿Qué medida darías?

3. **Fuera del bucle.** ¿Qué se calcula de más en este bucle, y cómo lo arreglas? `for k = 1:numel(x), y(k) = x(k) / max(abs(x)); end`

4. **Amdahl con la mitad.** Si solo la mitad de un programa se puede repartir, ¿cuánto se gana con 4 núcleos? ¿Y con infinitos?

5. **parfor sin toolbox.** Cambias un `for` por un `parfor` en un MATLAB sin Parallel Computing Toolbox. ¿Va más rápido? ¿Puede cambiar el resultado?

6. **El perfilador.** En el informe del perfilador, una función tarda el 80 % del tiempo y otra, el 2 %. Si haces la segunda diez veces más rápida, ¿cuánto ganas en total?

::::{div}
:class: afondo
7. **Un bucle que no se reparte.** ¿Se puede convertir en `parfor` este bucle? `s = zeros(1, 10); s(1) = 1; for k = 2:10, s(k) = 2*s(k-1) + 1; end`

8. **Sin esperar.** Una aplicación con un botón carga un archivo enorme que tarda 20 segundos. ¿Para qué sirve aquí `parfeval(backgroundPool, …)`, aunque solo tenga un trabajador?
::::

## Solucionario

1. Con 1000, 1000 · 999 / 2 = 499 500. Con 10 000, 49 995 000: unas 100 veces más. El trabajo crece como *n*²: diez veces más datos, cien veces más trabajo.

2. La primera vez, MATLAB tenía que leer y preparar la función: esa medida lleva un coste que no se repite. Una sola medida no dice mucho. Mejor `timeit(@() f(x))`, que la llama varias veces y da un tiempo típico.

3. `max(abs(x))` se calcula en cada vuelta y siempre da lo mismo. Se calcula una vez fuera, `mx = max(abs(x));`, y, mejor todavía, sin bucle: `y = x / max(abs(x));`.

4. Con 4 núcleos, 1 / (0,5 + 0,5/4) = 1,6 veces más rápido. Con infinitos, 1 / 0,5 = 2: nunca más del doble.

5. No va más rápido: sin la toolbox, las vueltas se hacen una tras otra. El resultado no cambia si las vueltas son independientes, que es lo que exige `parfor`. Lo que sí puede cambiar es el orden: si una vuelta escribe en la ventana de comandos, las líneas pueden salir en otro orden.

6. Casi nada. Si la segunda pasa del 2 % al 0,2 %, el programa tarda un 98,2 % de lo que tardaba: menos de un 2 % más rápido. Hay que atacar la que tarda el 80 %.

::::{div}
:class: afondo
7. No: cada vuelta necesita el resultado de la anterior, `s(k-1)`. `parfor` exige que cada vuelta pueda hacerse sola, y MATLAB lo rechaza al leer el archivo, antes de ejecutar nada: *The parfor-loop variable 's' is indexed using the loop variable, but it is not a valid sliced output variable.* Aquí hay otra salida: `s(k)` es 2^*k* − 1, y se calcula sin bucle, `s = 2.^(1:10) - 1`.

8. Para que la aplicación no se quede congelada: la carga va por detrás, en el trabajador de `backgroundPool`, y la aplicación sigue respondiendo a los botones. Cuando el futuro termina, `fetchOutputs` recoge los datos. No acaba antes, pero nadie se queda mirando una ventana que no responde.
::::
