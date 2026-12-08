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

⟦texto de la caída⟧

### 2 · Medir, decidir, empujar

Un controlador de verdad no ve el péndulo todo el rato: lo mide cada cierto tiempo, por ejemplo cada centésima de segundo. Con esa medida decide un par, y el motor lo mantiene hasta la siguiente. Entre medida y medida, el péndulo se mueve solo, con ese par fijo.

La regla más sencilla es la **proporcional**: empujar en contra de la inclinación, tanto más cuanto más inclinado esté, *u* = −*K*ₚ θ.

:::{tip} Predice
Con *K*ₚ = 40, ¿cuánto empuja el motor en el primer ciclo? ¿Y cómo cambia el ángulo en los cinco primeros?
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

⟦texto de los cinco ciclos⟧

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

⟦texto del proporcional⟧

### 4 · Frenar y no rendirse

Para que no oscile hace falta **frenar**: empujar también en contra de la velocidad, −*K*_d ω. Es la parte **derivativa**, porque ω es la derivada del ángulo. Con las dos, el controlador es un **PD**.

Y queda otro problema: el viento. Un par constante de fuera, de 2 N·m, empuja el péndulo hacia un lado. El PD lo aguanta, pero inclinado: para empujar contra el viento necesita un ángulo que no sea cero. La tercera parte, la **integral**, suma el ángulo de todos los ciclos, −*K*ᵢ ∫θ, y mientras quede un poco de inclinación, sigue empujando cada vez más. Con las tres, el **PID**.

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

⟦texto del PID⟧

### 5 · Hasta dónde llega, y comprobarlo

El motor no puede empujar sin límite: `pid` recorta su par a ±5 N·m. Y la gravedad, con el péndulo inclinado θ, tira con un par de *m g L* sen θ. ⟦texto del límite⟧

Lo que afirma este capítulo está en `pruebas/PenduloTest.m`, como en el proyecto anterior: sin control se cae; con el PD, empezando inclinado 0,1 rad, en 5 segundos queda a menos de una milésima de la vertical; el motor nunca pasa de su límite; y el PID quita el error del viento. ⟦pruebas e informe⟧

::::{div}
:class: afondo
### 6 · Por qué funciona: los polos

Cerca de la vertical, sen θ ≈ θ, y el péndulo se describe con una matriz, como los sistemas del capítulo 11. Con el estado `[theta; omega]`, sin motor, la derivada del estado es `A * x`, y el par entra por `B`. Un controlador PD es `u = -K * x`, con `K = [Kp Kd]`.

```matlab
g = 9.81; b = 0.1;
A = [0 1; g -b];
B = [0; 1];
K = [40 10];
polosSin = eig(A)
polosCon = eig(A - B*K)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/27-proyecto-pendulo-5.json","config":{"etiqueta":"eig · polos","idea":"Los valores propios de la matriz dicen si el péndulo se aleja de la vertical (alguno con parte real positiva) o vuelve a ella (todos con parte real negativa). El controlador cambia la matriz, y con ella los valores propios.","titulo":"Los polos, sin y con control"}}
```

⟦texto de los polos⟧
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
⟦tabla⟧
:::

## Conexiones

- **Ecuaciones diferenciales** (capítulo 15): `dinamica` y `ode45`, como el muelle.
- **Bucles** (capítulo 4): el ciclo de control es un `for` que mide, decide y empuja.
- **Estructuras y funciones** (capítulos 5 y 8): `parametros` devuelve una estructura, y `K` guarda los tres números del PID.
- **Álgebra lineal** (capítulo 11): `eig` y los polos del «A fondo».
- **Pruebas, proyectos y Live Scripts** (capítulos 22 a 24): el proyecto se abre, se comprueba y se cuenta.

⟦lo que el modelo no tiene⟧

## Y ahora

Con estos dos proyectos se acaba el libro. Hemos ido de `1 + 1` a una grabación limpia y a un péndulo que se sostiene solo, pasando por todo lo que hay entre medias: vectores, matrices, clases, ecuaciones, la memoria, la precisión, las pruebas y los proyectos. Y en cada paso, con el visualizador, hemos mirado lo que hace MATLAB por dentro.

A partir de aquí, el camino es tuyo. Puedes mejorar los dos proyectos con los ejercicios y con lo que dejamos fuera, o empezar uno propio: unos datos que te interesen, un sistema que quieras controlar, una herramienta que te ahorre trabajo. Para escribir y ejecutar tus propios programas, el [laboratorio](laboratorio.md) sigue abierto.

## Ejercicios

1. **Sin rozamiento.** ¿Qué cambia en la caída de la sección 1 si `p.b` es 0? ¿Mucho o poco? ¿Por qué?

2. **Un Kp demasiado pequeño.** Con `K = struct("p", 8, "i", 0, "d", 10)`, ¿se sostiene el péndulo? Compara 8 con *g*/*L*.

3. **Decidir menos a menudo.** Con el PD de la sección 4 (sin viento), prueba `dt` = 0,1, 0,2, 0,3 y 0,4 s. ¿Desde cuándo deja de sostenerse?

4. **El ángulo con viento.** Sin ejecutar nada: con el PD, el par del motor tiene que igualar al del viento más el de la gravedad. ¿Qué ángulo da *K*ₚ θ = 2 + *g* θ? Compáralo con `finalPD`.

5. **Un motor más fuerte.** Con `p.umax = 10`, ¿el PID levanta el péndulo desde 0,6 rad?

6. **Una prueba más.** Escribe en `PenduloTest` una prueba que compruebe que, con el PD y sin viento, el péndulo se acerca a la vertical: que el ángulo final es menor que el inicial, empezando en 0,3 rad.

::::{div}
:class: afondo
7. **Los polos del PID.** Con el integral, el estado lleva un tercer número, y la ecuación de los polos es *s*³ + 10,1 *s*² + 30,19 *s* + 20 = 0. Calcula sus raíces con `roots`. ¿Cuál es la más lenta, y qué tiene que ver con lo que tarda el PID en quitar el error del viento?

8. **Elegir los polos.** Con el PD, la ecuación es *s*² + (*K*_d + *b*) *s* + (*K*ₚ − *g*) = 0. ¿Qué *K*ₚ y *K*_d dan los dos polos en −6? Compruébalo con `eig`.
::::

## Solucionario

⟦solucionario⟧
