---
title: Ecuaciones diferenciales
subtitle: Cuando la ley dice cómo cambia algo, y no cuánto vale
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Un café recién hecho está a 90 °C en una habitación a 20 °C. La física no dice a qué temperatura estará dentro de diez minutos. Dice otra cosa: que se enfría **más deprisa cuanto más caliente está**. Es la ley de enfriamiento de Newton, y es una ley sobre el ritmo de cambio:

$$
\frac{dT}{dt} = -k\,(T - 20)
$$

Casi todas las leyes de la física tienen esta forma. La segunda ley de Newton dice cómo cambia la velocidad; las de un circuito, cómo cambia la corriente; las de una población, cómo cambia el número de individuos. Son **ecuaciones diferenciales**: la incógnita no es un número, es una función entera, la temperatura en cada instante.

## La pregunta

¿Cómo se pasa de saber cómo cambia algo a saber cuánto vale en cada momento? ¿Y cómo lo hace MATLAB?

## La idea

Si sabes cuánto vale algo ahora y a qué ritmo cambia, puedes estimar cuánto valdrá un poco después: el valor de ahora, más el ritmo por el tiempo que pasa. Y desde ahí, otro poco. Paso a paso, se construye la función entera. Eso es **integrar numéricamente** una ecuación diferencial.

MATLAB lo hace con `ode45` (*ordinary differential equation*, con métodos de órdenes 4 y 5). Hay que darle tres cosas:

- la **ley**, una función `f(t, y)` que dice cuánto vale dy/dt en cada instante y estado;
- el **intervalo** de tiempo;
- el **valor inicial**, y(0).

:::{important} Paso a paso, y con el paso justo
`ode45` no da una fórmula: da una tabla, los instantes `t` y el valor de `y` en cada uno. Elige él los pasos: largos donde la solución cambia despacio y cortos donde cambia deprisa, para que el error se quede por debajo de una tolerancia. Una función `f` y un valor inicial bastan para conocer el futuro entero.
:::

## Construcción

### 1 · Paso a paso, a mano: el método de Euler

:::{tip} Predice
En cada paso, el café pierde un 10 % de lo que le sobra por encima de 20 °C. ¿A qué temperatura llegará en 10 minutos? ¿Más o menos que la temperatura exacta?
:::

```matlab
k = 0.1;
dt = 1;
T = 90;
for n = 1:10
    T = T + dt * (-k * (T - 20));
end
exacta = 20 + 70 * exp(-k * 10)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-ecuaciones-diferenciales-1.json","config":{"columnas":["n","T"],"etiqueta":"Euler · for","fila_en":4,"idea":"En cada vuelta pasa un minuto: la temperatura nueva es la de ahora más el ritmo de cambio por el tiempo. El ritmo se calcula con la temperatura del principio del minuto.","titulo":"Un minuto cada vez"}}
```

Cada vuelta del bucle avanza un minuto con la regla de **Euler**: lo de ahora, más el ritmo de ahora por el paso, `dt`. El café pasa de 90 °C a 83, a 76.7, a 71.03…, y tras diez vueltas está a 44.41 °C.

La solución exacta de esta ecuación se conoce, 20 + 70 e^(−kt), y a los 10 minutos da 45.75 °C. Euler se queda corto, y siempre por el mismo lado: en cada minuto usa el ritmo del principio, el más rápido, cuando el café ya se está enfriando más despacio. Con pasos más cortos el error baja (ejercicio 1), pero hacen falta muchos más pasos.

### 2 · ode45

```matlab
f = @(t, T) -0.1 * (T - 20);
[t, T] = ode45(f, [0 30], 90);
plot(t, T, "o-")
pasos = numel(t)
final = T(end)
exacta = 20 + 70 * exp(-3)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-ecuaciones-diferenciales-2.json","config":{"etiqueta":"ode45","idea":"La ley va en una función de t y de T. ode45 la integra desde T = 90 entre t = 0 y t = 30, y devuelve los instantes que ha elegido y la temperatura en cada uno.","titulo":"La curva de enfriamiento"}}
```

La ley se escribe como función anónima de **dos** argumentos, `t` y `T`, aunque aquí no use `t`: `ode45` siempre llama a `f(t, y)`. Las dos salidas son dos columnas: los instantes `t` y la temperatura `T` en cada uno.

La figura marca cada punto con un círculo: 45 instantes para media hora. No son 45 pasos: `ode45` da 11 pasos y, dentro de cada uno, calcula tres puntos más para que la curva se vea lisa. A los 30 minutos da 23.4851 °C, y la exacta también es 23.4851: se diferencian en una cienmilésima, 1.08·10⁻⁵.

### 3 · Dos ecuaciones a la vez: el oscilador

Un muelle sin rozamiento cumple y″ = −y: la aceleración empuja siempre hacia el centro. Es de **segundo orden**, y `ode45` solo integra derivadas primeras. El truco es meter la velocidad en el estado: con y₁ = y (posición) e y₂ = y′ (velocidad),

$$
y_1' = y_2, \qquad y_2' = -y_1 .
$$

```matlab
f = @(t, y) [y(2); -y(1)];
[t, Y] = ode45(f, [0 4*pi], [1; 0]);
plot(t, Y(:, 1), t, Y(:, 2), "--")
legend("posición", "velocidad")
fin = Y(end, :)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-ecuaciones-diferenciales-3.json","config":{"etiqueta":"sistema · vector de estado","idea":"El estado es un vector columna, [posición; velocidad], y f devuelve su derivada, otro vector columna. Y tiene una columna por variable y una fila por instante.","titulo":"Un muelle"}}
```

Ahora el estado es un **vector columna**, `[1; 0]`: empieza en la posición 1, parado. `f` devuelve otra columna, su derivada. Y la salida `Y` es una matriz: una **fila por instante** y una **columna por variable**. `Y(:, 1)` es la posición; `Y(:, 2)`, la velocidad.

La posición es un coseno, y la velocidad, un seno con el signo cambiado: la solución exacta. Tras dos vueltas, en t = 4π, el muelle debería estar otra vez en `[1 0]`, y `ode45` lo deja en `[0.9996 -0.0013]`: cerca, pero no exacto.

### 4 · El péndulo

Un péndulo de longitud L cumple θ″ = −(g/L) sin θ. Con ángulos pequeños, sin θ ≈ θ y es el muelle de antes, con un periodo de 2π√(L/g), unos 2 segundos para un metro. Pero con ángulos grandes, el seno no se puede quitar, y la ecuación ya no tiene una solución con funciones elementales. Ahí es donde `ode45` es imprescindible.

```matlab
g = 9.81;
L = 1;
f = @(t, y) [y(2); -(g / L) * sin(y(1))];
[t1, Y1] = ode45(f, [0 10], [0.2; 0]);
[t2, Y2] = ode45(f, [0 10], [2.5; 0]);
plot(t1, Y1(:, 1), t2, Y2(:, 1))
legend("0.2 rad", "2.5 rad")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-ecuaciones-diferenciales-4.json","config":{"etiqueta":"no lineal · dos valores iniciales","idea":"La misma ley con dos valores iniciales: soltado desde 0.2 rad, el péndulo oscila como un muelle; desde 2.5 rad, casi boca abajo, cada oscilación tarda mucho más.","titulo":"Pequeño y grande"}}
```

`f` usa `g` y `L`, que existían cuando se creó: la función anónima se los guarda, como en el ejercicio 6 del capítulo anterior.

Con la misma ley y la misma longitud, el péndulo soltado desde 0.2 rad (11°) oscila con un periodo de unos 2.01 s, casi el de ángulos pequeños. Soltado desde 2.5 rad (143°, casi boca abajo), cada oscilación dura unos 3.30 s, más de un 60 % más: en la figura, en 10 segundos hace tres oscilaciones donde el pequeño hace cinco. El periodo de un péndulo **depende de la amplitud**: solo es constante para ángulos pequeños.

### 5 · Conejos y zorros

```matlab
f = @(t, y) [0.5*y(1) - 0.02*y(1)*y(2); -0.8*y(2) + 0.01*y(1)*y(2)];
[t, Y] = ode45(f, [0 40], [40; 20]);
tiledlayout(2, 1)
nexttile
plot(t, Y)
legend("conejos", "zorros")
nexttile
plot(Y(:, 1), Y(:, 2))
xlabel("conejos")
ylabel("zorros")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-ecuaciones-diferenciales-5.json","config":{"etiqueta":"Lotka-Volterra · plano de fases","idea":"Los conejos crecen solos y los zorros se los comen; los zorros mueren solos y crecen comiendo conejos. Arriba, las dos poblaciones en el tiempo; abajo, una contra otra: un ciclo cerrado.","titulo":"Depredador y presa"}}
```

Es el modelo de **Lotka-Volterra**. Los conejos, y₁, crecen al 50 % si están solos, pero cada encuentro con un zorro resta. Los zorros, y₂, mueren si no comen, y crecen con cada conejo que cazan.

Arriba, las dos poblaciones suben y bajan con un desfase: cuando hay muchos conejos, los zorros prosperan; cuando hay muchos zorros, los conejos se hunden, y luego los zorros también. `plot(t, Y)` dibuja una línea por **columna** de `Y`.

Abajo, conejos contra zorros, sin el tiempo: el **plano de fases**. La curva se cierra sobre sí misma, porque el sistema vuelve una y otra vez al mismo estado. Da vueltas alrededor del punto de equilibrio, 80 conejos y 25 zorros, donde los dos ritmos de cambio son 0.

::::{div}
:class: afondo
### 6 · La tolerancia y la energía

Un péndulo sin rozamiento conserva la energía, E = ½θ′² − (g/L) cos θ. La solución exacta la mantiene constante para siempre. ¿Y la de `ode45`?

```matlab
f = @(t, y) [y(2); -9.81 * sin(y(1))];
E = @(Y) 0.5 * Y(:, 2).^2 - 9.81 * cos(Y(:, 1));
[t1, Y1] = ode45(f, [0 60], [2.5; 0]);
[t2, Y2] = ode45(f, [0 60], [2.5; 0], odeset("RelTol", 1e-10, "AbsTol", 1e-10));
plot(t1, E(Y1) - E(Y1(1, :)), t2, E(Y2) - E(Y2(1, :)))
legend("de serie", "RelTol 1e-10")
deriva = [E(Y1(end, :)) - E(Y1(1, :)), E(Y2(end, :)) - E(Y2(1, :))]
pasos = [numel(t1), numel(t2)]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/15-ecuaciones-diferenciales-6.json","config":{"etiqueta":"a fondo · odeset · energía","idea":"Con la tolerancia de serie, la energía del péndulo se va perdiendo poco a poco: un error que se acumula. Con una tolerancia mucho más fina, se conserva, a cambio de muchos más pasos.","titulo":"Un péndulo que se apaga solo"}}
```

Con la tolerancia de serie, una milésima relativa (`RelTol` de 10⁻³), la energía **se pierde**: baja durante los primeros veinte segundos y luego se queda oscilando por debajo de la inicial. Tras un minuto le faltan 0.2349 de 7.8592, un 3 %. El péndulo numérico se ha apagado un poco, aunque el de verdad no tenga rozamiento: cada paso comete un error pequeño, y los errores no se compensan.

`odeset` cambia las opciones: con `RelTol` y `AbsTol` de 10⁻¹⁰, la deriva baja a 1.7·10⁻⁸, a cambio de pasar de 913 instantes a 21 753. Esa es la decisión de siempre al integrar: precisión frente a tiempo de cálculo.

Para problemas que deben conservar la energía durante muchísimo tiempo, como las órbitas de los planetas, se usan métodos **simplécticos**, que la conservan por construcción. `ode45` no lo es. Y desde R2023b, MATLAB tiene además el objeto `ode`, que guarda el problema entero (la ley, el valor inicial, las opciones) y elige el método solo.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Integrar una ecuación diferencial:

| | MATLAB | Python (SciPy) | Julia (DifferentialEquations.jl) |
|---|---|---|---|
| La ley | `f = @(t, y) -0.1*(y - 20)` | `def f(t, y): return -0.1*(y - 20)` | `f(u, p, t) = -0.1*(u - 20)` |
| Integrar | `[t, y] = ode45(f, [0 30], 90)` | `s = solve_ivp(f, (0, 30), [90])` | `s = solve(ODEProblem(f, 90.0, (0.0, 30.0)))` |
| El método de serie | Dormand-Prince 4(5) | Dormand-Prince 4(5), `"RK45"` | lo elige solo |
| Tolerancia | `odeset("RelTol", 1e-10)` | `rtol=1e-10` | `reltol = 1e-10` |

Ojo con el orden de los argumentos de la ley: MATLAB y SciPy la llaman `f(t, y)`, y DifferentialEquations.jl, `f(u, p, t)`, con el estado primero y el tiempo al final.
:::

## Conexiones

- La regla de Euler es un `for` con un acumulador, como los del capítulo *Decidir y repetir*.
- La ley es una función anónima, como las del capítulo *Ecuaciones y optimización*, y las que usan `g` o `L` se los guardan al crearse: *Funciones anónimas y ámbitos*.
- Las salidas de `ode45` son columnas y matrices: una fila por instante, como en *Matrices*.
- El péndulo de la sección 4 es el punto de partida del proyecto final *Un péndulo con control*.

## La grieta

La solución del péndulo, o la de los conejos, es una lista de números en el tiempo: una **señal**. Mirándola, se ve que oscila. Pero ¿con qué frecuencia exactamente? ¿Y si la señal mezclara varias oscilaciones a la vez, como una nota musical, o trajera ruido encima? Hay una herramienta que descompone cualquier señal en sus frecuencias: la transformada de Fourier. Es el capítulo siguiente, *Datos, señales y Fourier*.

## Ejercicios

1. **Pasos más cortos.** Repite el café de la sección 1 con `dt = 0.5` (20 pasos). ¿A cuánto llega a los 10 minutos? ¿Se acerca a la exacta?

2. **Traza a mano.** Con `f = @(t, y) 2*t` e y(0) = 0, ¿qué solución exacta tiene? ¿Qué debería dar `ode45` en t = 3?

3. **Una población que se llena.** La ecuación logística y′ = 0.3 y (1 − y/100), con y(0) = 5, describe una población con un techo de 100. Intégrala entre 0 y 30. ¿Cuándo llega a 50?

4. **¿Qué falla?** `ode45(@(t, y) [y(2), -y(1)], [0 1], [1; 0])` da un error. ¿Por qué? ¿Qué dice MATLAB?

5. **Caer con aire.** Un paracaidista cumple v′ = 9.81 − 0.1 v², con v(0) = 0. ¿A qué velocidad se acerca?

6. **Instantes a la carta.** ¿Qué da `t` en `[t, y] = ode45(@(t, y) -y, 0:1:5, 1)`?

::::{div}
:class: afondo
7. **Otro método.** Integra el péndulo de 2.5 rad entre 0 y 10 con `ode23` y con `ode45`. ¿Cuántos pasos da cada uno? Pista: con una sola salida, `sol = ode45(…)`, la estructura `sol.stats` lo dice.

8. **El periodo exacto.** El periodo de un péndulo de amplitud θ₀ es 4√(L/g) K(sin²(θ₀/2)), donde K es la integral elíptica completa de primera especie, `ellipke` en MATLAB. Calcúlalo para 0.2 y 2.5 rad.
::::

## Solucionario

1. Con `dt = 0.5` y 20 vueltas, llega a 45.09 °C. La exacta es 45.75: el error ha bajado de 1.34 a 0.66, a la mitad, como el paso. Euler es un método de **orden 1**: el error es proporcional al paso.

2. La solución exacta es y = t², y en t = 3 vale 9. `ode45` da 9, exacto: con una solución que es un polinomio de grado 2, sus fórmulas no cometen error.

3. ```matlab
   f = @(t, y) 0.3 * y .* (1 - y / 100);
   [t, y] = ode45(f, [0 30], 5);
   plot(t, y)
   t50 = fzero(@(s) interp1(t, y, s) - 50, [0 30])
   ```
   Llega a 50 en t ≈ 9.8146. La exacta es ln(19)/0.3 = 9.8148. `interp1` une los puntos de la tabla con segmentos, y `fzero` busca dónde la curva vale 50.

4. `f` devuelve una **fila**, `[y(2), -y(1)]`, con una coma, y `ode45` necesita una columna, con punto y coma. MATLAB se para con `MATLAB:odearguments:FoMustReturnCol`: *@(T,Y)[Y(2),-Y(1)] must return a column vector.* Curiosamente, el mensaje escribe la función con las letras en mayúscula.

5. Se acerca a la **velocidad límite**, la que hace v′ = 0: 9.81 = 0.1 v², v = √98.1 = 9.9045 m/s. `ode45` da, a los 10 segundos, 9.9045: ya ha llegado.

6. Exactamente `[0; 1; 2; 3; 4; 5]`: con un vector de más de dos instantes, `ode45` sigue eligiendo sus pasos por dentro, pero devuelve la solución en los instantes que se le piden.

::::{div}
:class: afondo
7. `ode23` da 134 pasos y `ode45`, 43: tres veces menos. `ode23` es de orden menor, y necesita pasos más cortos para la misma tolerancia. Ojo: contando las filas de `t` saldría al revés, 135 frente a 173, porque `ode45` añade tres puntos dentro de cada paso y `ode23` no.

8. `4*sqrt(1/9.81)*ellipke(sin(0.2/2)^2)` da 2.0111 s, y con 2.5 rad, 3.2959 s: más de un 60 % más largo. Para ángulos pequeños, K vale casi π/2 y queda el 2π√(L/g) = 2.0061 de siempre.
::::
