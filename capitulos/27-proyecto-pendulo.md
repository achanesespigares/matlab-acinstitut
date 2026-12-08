---
title: "Proyecto 2 · Un péndulo con control"
subtitle: Medir, decidir y empujar cien veces por segundo para que un péndulo no se caiga
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Pon un palo de escoba de pie sobre la palma de la mano. Si no haces nada, se cae. Si miras hacia dónde se inclina y mueves la mano hacia ese lado, lo mantienes arriba. Sin pensarlo, haces lo mismo que un robot que se mantiene de pie, un dron que no deriva con el viento o el control de crucero de un coche: **medir** dónde está, **decidir** cuánto corregir y **empujar**, una y otra vez.

Nuestro péndulo es una barra ligera de 1 metro con 1 kilo en la punta, que gira alrededor de un eje. En el eje hay un motor que puede empujar con un par de, como mucho, 5 N·m. Queremos que se quede de pie, hacia arriba, que es justo donde no se queda solo.

En este proyecto vuelven las ecuaciones diferenciales del capítulo 15, las funciones y las estructuras, los bucles, las pruebas, los proyectos y los Live Scripts. Y una idea nueva: un programa que no calcula un resultado y termina, sino que **actúa**, una vez cada centésima de segundo, sobre algo que se mueve.

## La pregunta

¿Se puede mantener de pie un péndulo invertido con una regla sencilla, que solo mira el ángulo y la velocidad? ¿Qué parte de la regla hace qué? ¿Y hasta dónde llega: cuánto viento aguanta, desde qué inclinación ya no lo salva, cada cuánto tiene que decidir?

## El plan

```text
pendulo/
├── matlab.toml          el proyecto: src y pruebas en la ruta
├── src/
│   ├── parametros.m     los números del péndulo y del motor
│   ├── dinamica.m       cómo cambia el estado con un par en el eje
│   ├── pid.m            el controlador: cuánto empujar
│   └── simula.m         medir, decidir y empujar, una y otra vez
├── pruebas/
│   └── PenduloTest.m    las pruebas
└── informe.m            un Live Script que lo cuenta
```

Se avanza en cinco pasos: dejar caer el péndulo **sin control** (capítulo 15), cerrar **un ciclo** de medir, decidir y empujar (capítulo 4), probar con una regla **proporcional**, completarla con las partes **derivativa e integral**, y ver los **límites** del motor y comprobarlo todo (capítulos 22 a 24).

:::{important} Un bucle que no termina en un resultado
Hasta ahora, un programa calculaba algo y acababa. Un controlador es un bucle que, cada pocos milisegundos, mira el estado de algo real, decide y actúa, y lo que hace cambia lo que verá la próxima vez. Cada parte de la regla tiene una tarea: la proporcional corrige el ángulo, la derivativa frena, y la integral quita el error que queda.
:::

La carpeta entera se puede descargar: [pendulo.zip](https://matlab.antonychanes.com/datos/proyectos/pendulo.zip). Para repetirlo, abre `matlab.toml` en MATLAB y ejecuta `informe`.

## Construcción

Como en el proyecto anterior, los programas de esta parte se ejecutan dentro de la carpeta del proyecto, con el proyecto abierto.

### 1 · Sin nadie que lo sujete

El estado del péndulo son dos números: el ángulo θ, desde la vertical hacia arriba (0 es de pie), y su velocidad, ω. La gravedad lo tumba con una fuerza que crece con sen θ; el rozamiento del eje lo frena un poco, y el motor empuja con un par *u*. En `src/dinamica.m`:

```matlab
function dx = dinamica(x, u, p)
theta = x(1);
omega = x(2);
alfa = (p.g / p.L) * sin(theta) - p.b / (p.m * p.L^2) * omega + u / (p.m * p.L^2);
dx = [omega; alfa];
end
```

`alfa` es la aceleración angular, y `dx`, cómo cambia el estado: el ángulo cambia con la velocidad, y la velocidad, con la aceleración. Es el mismo esquema que el muelle del capítulo 15.

:::{tip} Predice
El péndulo empieza casi de pie, inclinado 0,1 rad (menos de 6°), y quieto. ¿Cuánto tarda en pasar de la horizontal, a π/2?
:::

```matlab
p = parametros();
f = @(t, x) dinamica(x, 0, p);
[t, x] = ode45(f, [0 3], [0.1; 0]);
k = find(abs(x(:, 1)) > pi/2, 1);
tCae = t(k)
plot(t, x(:, 1))
yline(pi/2, "--")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-proyecto-pendulo-1.json","carpeta":"datos/proyectos/pendulo","config":{"etiqueta":"ode45 sin control","idea":"Con u = 0, nada lo sujeta. Arriba, cuanto más se inclina, más fuerte tira la gravedad: el ángulo crece cada vez más deprisa, y en poco más de un segundo el péndulo está tumbado.","titulo":"Un péndulo que se cae"}}
```

`find` encuentra el primer instante en el que el ángulo pasa de π/2: 1,1363 s, el paso 35 de los 61 que da `ode45`. Es el primer instante *calculado* más allá de la línea, así que el cruce de verdad está un poco antes. Para encontrarlo, se le pide a `ode45` la solución entera, que se puede evaluar en cualquier instante con `deval`, y `fzero` busca dónde vale π/2:

```matlab
sol = ode45(f, [0 3], [0.1; 0]);
tCae = fzero(@(s) abs(deval(sol, s, 1)) - pi/2, [0.5 3])
```

Da 1,1314 s. En poco más de un segundo, un péndulo casi derecho está tumbado.

Y no se queda ahí. A los 2,2 s el ángulo llega a 5,6 rad: el péndulo ha caído, ha pasado por abajo, que es π, y sube por el otro lado. Nada lo para, porque el rozamiento del eje es pequeño.

### 2 · Medir, decidir, empujar

Un controlador de verdad no ve el péndulo todo el rato: lo mide cada cierto tiempo, por ejemplo cada centésima de segundo. Con esa medida decide un par, y el motor lo mantiene hasta la siguiente. Entre medida y medida, el péndulo se mueve solo, con ese par fijo.

La regla más sencilla es la **proporcional**: empujar en contra de la inclinación, tanto más cuanto más inclinado esté, *u* = −$K_p$ θ.

:::{tip} Predice
Con $K_p$ = 40, ¿cuánto empuja el motor en el primer ciclo? ¿Y cómo cambia el ángulo en los cinco primeros?
:::

```matlab
p = parametros();
x = [0.1; 0];
dt = 0.01;
Kp = 40;
for k = 1:5
    u = -Kp * x(1);
    [~, xs] = ode45(@(t, y) dinamica(y, u, p), [0 dt], x);
    x = xs(end, :)';
end
x
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-proyecto-pendulo-2.json","carpeta":"datos/proyectos/pendulo","config":{"columnas":["k","u","x"],"etiqueta":"el bucle de control","fila_en":5,"idea":"Cada vuelta es un ciclo: con el ángulo medido se decide el par, y ode45 mueve el péndulo una centésima de segundo con ese par. El estado nuevo es la medida del ciclo siguiente.","titulo":"Cinco ciclos de control"}}
```

En el primer ciclo, el motor empuja con −40 · 0,1 = −4 N·m. La gravedad, con 0,1 rad, tira con *m g L* sen 0,1 ≈ 0,98 N·m: el motor gana, y el péndulo empieza a volver.

| Ciclo | Par *u* (N·m) | Ángulo al final (rad) |
|---|---|---|
| 1 | −4,0000 | 0,099849 |
| 2 | −3,9940 | 0,099396 |
| 3 | −3,9759 | 0,098643 |
| 4 | −3,9457 | 0,097591 |
| 5 | −3,9037 | 0,096244 |

Cada ciclo, el ángulo baja un poco más que el anterior, porque el péndulo va cogiendo velocidad hacia la vertical. Y el par baja con él: el motor empuja menos cuanto menos inclinado lo ve.

### 3 · Solo proporcional

`simula`, en `src/`, repite el ciclo durante el tiempo que se le pida, y guarda el ángulo de cada momento. Por dentro, el controlador es la función `pid`, con tres números en una estructura, `K.p`, `K.i` y `K.d`; aquí, solo el primero no es cero.

:::{tip} Predice
Con la regla proporcional sola, ¿se queda quieto de pie el péndulo?
:::

```matlab
p = parametros();
K = struct("p", 40, "i", 0, "d", 0);
[t, x] = simula([0.1 0], K, p, 5, 0.01);
maximoFinal = max(abs(x(t > 4, 1)))
plot(t, x(:, 1))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-proyecto-pendulo-3.json","carpeta":"datos/proyectos/pendulo","config":{"etiqueta":"control proporcional","idea":"La regla proporcional lo devuelve hacia arriba, pero cuando llega sigue de largo: nadie lo frena. Oscila de un lado a otro, y como el motor decide con una medida que ya tiene una centésima de segundo, la oscilación crece poco a poco.","titulo":"Solo proporcional"}}
```

No se queda quieto. Vuelve a la vertical en menos de un cuarto de segundo, pero llega con velocidad y se pasa al otro lado. Allí la regla lo devuelve, se vuelve a pasar, y así sin parar: una oscilación de unos 0,85 s de periodo.

Y crece. Entre el segundo 1 y el 2, el ángulo llega a 0,1089 rad; entre el 4 y el 5, a 0,1256; a los 20 s, ya va por 0,2350. La culpa es del retraso: el motor decide con el ángulo de hace un momento, y lo mantiene una centésima de segundo entera. Cuando el péndulo ya va de vuelta, el motor aún empuja como si siguiera inclinado, y le da un poco más de impulso del que haría falta. Si decide cada milésima de segundo en lugar de cada centésima, la oscilación ya no crece: entre el segundo 4 y el 5 se queda en 0,0852, porque el rozamiento del eje la va frenando.

### 4 · Frenar y no rendirse

Para que no oscile hace falta **frenar**: empujar también en contra de la velocidad, −$K_d$ ω. Es la parte **derivativa**, porque ω es la derivada del ángulo. Con las dos, el controlador es un **PD**.

Y queda otro problema: el viento. Un par constante de fuera, de 2 N·m, empuja el péndulo hacia un lado. El PD lo aguanta, pero inclinado: para empujar contra el viento necesita un ángulo que no sea cero. La tercera parte, la **integral**, suma el ángulo de todos los ciclos, −$K_i$ ∫θ, y mientras quede un poco de inclinación, sigue empujando cada vez más. Con las tres, el **PID**.

:::{tip} Predice
Con viento, ¿en qué ángulo se queda el péndulo con el PD? ¿Y con el PID?
:::

```matlab
p = parametros();
viento = 2;
Kpd = struct("p", 40, "i", 0, "d", 10);
[t, x1] = simula([0 0], Kpd, p, 15, 0.01, viento);
Kpid = struct("p", 40, "i", 20, "d", 10);
[~, x2] = simula([0 0], Kpid, p, 15, 0.01, viento);
finalPD = x1(end, 1)
finalPID = x2(end, 1)
plot(t, x1(:, 1), t, x2(:, 1))
legend("PD", "PID")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-proyecto-pendulo-4.json","carpeta":"datos/proyectos/pendulo","config":{"etiqueta":"PD y PID con viento","idea":"El PD se queda inclinado: para empujar contra el viento necesita un ángulo. El PID va sumando ese ángulo en su integral y empuja cada vez más, hasta devolverlo a cero.","titulo":"Un viento que no para"}}
```

Con el PD, el péndulo se queda en 0,0662 rad, casi 4°. Es justo el ángulo en el que el motor empuja lo que hace falta: $K_p$ θ = 2 + *g* θ, así que θ = 2 / (40 − 9,81) = 0,0662.

Con el PID, el ángulo final es 1,6 · 10⁻⁷ rad: cero, a efectos prácticos. En la figura se ve cómo trabaja la integral. Al principio, el viento tumba el péndulo hasta unos 0,055 rad, casi tanto como al PD. Pero la integral va sumando ese ángulo, y el motor empuja cada vez más, hasta devolverlo a la vertical en unos 5 segundos.

Sin viento, el PD basta. Empezando en 0,1 rad, en 0,98 s está a menos de una milésima de la vertical, y no oscila: la parte derivativa lo frena justo a tiempo.

### 5 · Hasta dónde llega, y comprobarlo

El motor no puede empujar sin límite: `pid` recorta su par a ±5 N·m. Y la gravedad, con el péndulo inclinado θ, tira con un par de *m g L* sen θ.  Con 5 N·m, el motor puede con la gravedad solo mientras *m g L* sen θ < 5, es decir, mientras θ < `asin(5 / 9.81)` = 0,5348 rad, unos 31°. Más allá, aunque empuje con todo, la gravedad tira más.

Con el PID, empezando quieto en distintos ángulos:

| Ángulo inicial | Ángulo a los 5 s | Par máximo |
|---|---|---|
| 0,4 rad | −0,0053 | 5,00 |
| 0,5 rad | −0,0174 | 5,00 |
| 0,6 rad | 3,3473 | 5,00 |
| 0,8 rad | 1,9694 | 5,00 |

En los cuatro casos, el motor llega a su límite. Desde 0,4 y 0,5 rad lo levanta; desde 0,6 y 0,8, por encima de los 0,5348, no puede: el péndulo se cae.

Lo que afirma este capítulo está en `pruebas/PenduloTest.m`, como en el proyecto anterior: sin control se cae; con el PD, empezando inclinado 0,1 rad, en 5 segundos queda a menos de una milésima de la vertical; el motor nunca pasa de su límite; y el PID quita el error del viento. 

```matlab
r = runtests("pruebas");
```

Las cuatro pasan. Y `informe.m` lo cuenta en un Live Script: el péndulo sin control, que se cae, y con el PID y el viento, que acaba a 9,4 · 10⁻⁸ rad de la vertical, con un par máximo de 4,02 N·m. Como en el proyecto anterior, `export("informe.m", Format="html", Run=true)` lo convierte en una página para compartir.

::::{div}
:class: afondo
### 6 · Por qué funciona: los polos

Cerca de la vertical, sen θ ≈ θ, y el péndulo se describe con una matriz, como los sistemas del capítulo 11. Con el estado `[theta; omega]`, sin motor, la derivada del estado es `A * x`, y el par entra por `B`. Un controlador PD es `u = -K * x`, con `K = [Kp Kd]`.

```matlab
g = 9.81;
b = 0.1;
A = [0 1; g -b];
B = [0; 1];
K = [40 10];
polosSin = eig(A)
polosCon = eig(A - B*K)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-proyecto-pendulo-5.json","config":{"etiqueta":"eig · polos","idea":"Los valores propios de la matriz dicen si el péndulo se aleja de la vertical (alguno con parte real positiva) o vuelve a ella (todos con parte real negativa). El controlador cambia la matriz, y con ella los valores propios.","titulo":"Los polos, sin y con control"}}
```

Sin motor, los polos son 3,0825 y −3,1825. Uno es positivo: el péndulo se aleja de la vertical como $e^{3{,}08\,t}$, unas 22 veces más cada segundo. Por eso se cae tan deprisa.

Con el PD, son −5,05 ± 2,17*i*. La parte real, negativa, dice que vuelve: el ángulo se encoge como $e^{-5{,}05\,t}$. Bajar de 0,1 a 0,001 es dividir entre 100, y eso lleva ln 100 / 5,05 ≈ 0,91 s, muy cerca de los 0,98 s de la simulación. La parte imaginaria, pequeña al lado de la real, es una oscilación que casi no da tiempo a ver.

Elegir $K_p$ y $K_d$ es, en el fondo, elegir dónde caen los polos.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Resolver la ecuación | `ode45` | `scipy.integrate.solve_ivp` | `solve` con `Tsit5()` (OrdinaryDiffEq.jl) |
| Parar al cruzar una línea | `deval` y `fzero` | `events=` | `ContinuousCallback` |
| Cuándo se cae | 1,1314 s | 1,1313 s | 1,1313 s |
| PD y PID con viento | 0,0662 y 1,6 · 10⁻⁷ rad | lo mismo | lo mismo |
| Polos | `eig` | `numpy.linalg.eig` | `eigvals` (LinearAlgebra) |

Comprobado aquí con Python 3.13 (SciPy 1.18, NumPy 2.5) y Julia 1.13 (OrdinaryDiffEqTsit5 2.1), con el mismo péndulo y el mismo bucle de control. El instante de caída cambia en la cuarta cifra decimal según la precisión con la que se resuelve la ecuación. Los ángulos finales coinciden en todas las cifras que muestra MATLAB.
:::

## Conexiones

- **Ecuaciones diferenciales** (capítulo 15): `dinamica` y `ode45`, como el muelle.
- **Bucles** (capítulo 4): el ciclo de control es un `for` que mide, decide y empuja.
- **Estructuras y funciones** (capítulos 5 y 8): `parametros` devuelve una estructura, y `K` guarda los tres números del PID.
- **Álgebra lineal** (capítulo 11): `eig` y los polos del «A fondo».
- **Pruebas, proyectos y Live Scripts** (capítulos 22 a 24): el proyecto se abre, se comprueba y se cuenta.

Y lo que dejamos fuera. Un sensor de verdad mide con ruido, y la parte derivativa lo amplifica. Un motor de verdad tarda en llegar al par que se le pide. Y el péndulo de los libros de control suele ir sobre un carrito que se mueve, no sobre un eje con motor. Son buenos siguientes pasos para el proyecto.

## Y ahora

Con estos dos proyectos se acaba el libro. Hemos ido de `1 + 1` a una grabación limpia y a un péndulo que se sostiene solo, pasando por todo lo que hay entre medias: vectores, matrices, clases, ecuaciones, la memoria, la precisión, las pruebas y los proyectos. Y en cada paso, con el visualizador, hemos mirado lo que hace MATLAB por dentro.

A partir de aquí, el camino es tuyo. Puedes mejorar los dos proyectos con los ejercicios y con lo que dejamos fuera, o empezar uno propio: unos datos que te interesen, un sistema que quieras controlar, una herramienta que te ahorre trabajo. Para escribir y ejecutar tus propios programas, el [laboratorio](laboratorio.md) sigue abierto.

## Ejercicios

1. **Sin rozamiento.** ¿Qué cambia en la caída de la sección 1 si `p.b` es 0? ¿Mucho o poco? ¿Por qué?

2. **Un Kp demasiado pequeño.** Con `K = struct("p", 8, "i", 0, "d", 10)`, ¿se sostiene el péndulo? Compara 8 con *g*/*L*.

3. **Decidir menos a menudo.** Con el PD de la sección 4 (sin viento), prueba `dt` = 0,1, 0,2, 0,3 y 0,4 s. ¿Desde cuándo deja de sostenerse?

4. **El ángulo con viento.** Sin ejecutar nada: con el PD, el par del motor tiene que igualar al del viento más el de la gravedad. ¿Qué ángulo da $K_p$ θ = 2 + *g* θ? Compáralo con `finalPD`.

5. **Un motor más fuerte.** Con `p.umax = 10`, ¿el PID levanta el péndulo desde 0,6 rad?

6. **Una prueba más.** Escribe en `PenduloTest` una prueba que compruebe que, con el PD y sin viento, el péndulo se acerca a la vertical: que el ángulo final es menor que el inicial, empezando en 0,3 rad.

::::{div}
:class: afondo
7. **Los polos del PID.** Con el integral, el estado lleva un tercer número, y la ecuación de los polos es *s*³ + 10,1 *s*² + 30,19 *s* + 20 = 0. Calcula sus raíces con `roots`. ¿Cuál es la más lenta, y qué tiene que ver con lo que tarda el PID en quitar el error del viento?

8. **Elegir los polos.** Con el PD, la ecuación es *s*² + ($K_d$ + *b*) *s* + ($K_p$ − *g*) = 0. ¿Qué $K_p$ y $K_d$ dan los dos polos en −6? Compruébalo con `eig`.
::::

## Solucionario

1. Cae en 1,1180 s en lugar de 1,1314: solo 0,013 s antes. El rozamiento es pequeño (*b* = 0,1), y además va con la velocidad, que al principio, con el péndulo casi quieto, es casi cero.

2. No. Con θ pequeño, la gravedad tira con unos 9,81 θ y el motor empuja con 8 θ: pierde. A los 3 s el ángulo ya va por 0,1660 rad, y creciendo. Los polos, `eig(A - B*[8 10])`, son 0,1761 y −10,2761: uno positivo. Para que la regla proporcional sostenga el péndulo, $K_p$ tiene que pasar de *g*/*L*.

3. Con 0,1 s se sostiene (2,8 · 10⁻²² rad entre los segundos 8 y 10); con 0,2 también, pero más despacio (3,5 · 10⁻⁵). Con 0,3 s oscila cada vez más (0,221 rad al final), y con 0,4 s se cae (3,39 rad). Cuanto más tarda en volver a medir, más tiempo empuja el motor con un dato viejo.

4. θ = 2 / (40 − 9,81) = 0,0662 rad, igual que `finalPD`: 3,79°.

5. Sí: a los 5 s está en −0,0050 rad. Con 10 N·m, el motor puede más que la gravedad en cualquier ángulo, porque *m g L* = 9,81 < 10.

6. Por ejemplo, dentro de `methods (Test)`:

   ```{code-block} matlab
   function elPDSeAcerca(prueba)
       K = struct("p", 40, "i", 0, "d", 10);
       [~, x] = simula([0.3 0], K, prueba.p, 5, 0.01);
       prueba.verifyLessThan(abs(x(end, 1)), 0.3)
   end
   ```

7. −4,5902 ± 0,8231*i* y −0,9197. La más lenta es −0,92: lo que queda de error se va encogiendo como $e^{-0{,}92\,t}$, a algo menos de la mitad cada segundo ($e^{-0{,}92} \approx 0{,}40$). Por eso, en la figura de la sección 4, el PID tarda unos 5 segundos en devolver el péndulo a la vertical.

8. Dos polos en −6 son (*s* + 6)² = *s*² + 12 *s* + 36. Así que $K_d$ + 0,1 = 12 y $K_p$ − 9,81 = 36: $K_d$ = 11,9 y $K_p$ = 45,81. `eig(A - B*[45.81 11.9])` da −6,0000 ± 0,0000*i*: la raíz doble, con una parte imaginaria que es solo redondeo.
