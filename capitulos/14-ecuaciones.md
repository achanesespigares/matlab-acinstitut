---
title: Ecuaciones y optimización
subtitle: Buscar el número que cumple una condición
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

¿Qué número multiplicado por sí mismo da 2? La respuesta es √2, y la calculadora la da. Pero ¿qué número es igual a su propio coseno? Ahí no hay tecla, ni fórmula: `cos(x) = x` no se puede despejar.

Muchas preguntas de ingeniería son así. ¿Qué radio debe tener una lata de un litro para gastar la menor cantidad de chapa? ¿A qué temperatura se equilibra un circuito? No se despejan: se **buscan**. MATLAB tiene funciones que buscan, y en este capítulo se usan las de MATLAB base: `fzero`, `fminbnd`, `fminsearch` y `roots`.

## La pregunta

¿Cómo encuentra MATLAB el número que cumple una ecuación que no se puede despejar? ¿Y el que hace mínima una cantidad?

## La idea

Toda ecuación se puede escribir como `f(x) = 0`: `cos(x) = x` es lo mismo que `cos(x) − x = 0`. Resolverla es encontrar un **cero** de `f`, un punto donde su gráfica corta el eje horizontal. Y buscar un mínimo es encontrar el punto más bajo de la gráfica.

Para pasarle la función a `fzero` o a `fminbnd`, hace falta guardarla en una variable. Eso es una **función anónima**:

```
f = @(x) cos(x) - x
```

`@(x)` dice que recibe un número, `x`, y lo que sigue es lo que devuelve. `f` no calcula nada al crearse: guarda la fórmula, y la calcula cada vez que se la llama, `f(0.5)`, o cada vez que `fzero` la prueba.

:::{important} Buscar es probar con método
`fzero` y `fminbnd` no despejan nada: prueban valores de `x`, miran cuánto vale `f`, y eligen el siguiente valor de forma cada vez más afinada, hasta que el error es menor que una tolerancia. Por eso el resultado es un número aproximado, con unas 15 cifras buenas, y por eso hay que darles un punto de partida o un intervalo donde buscar.
:::

## Construcción

### 1 · Una función que se guarda

:::{tip} Predice
`f` guarda la fórmula de x² − 2. ¿Qué devolverá `f(3)`? ¿Y `f([1 2 3])`?
:::

```matlab
f = @(x) x.^2 - 2;
y = f(3)
v = f([1 2 3])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-1.json","config":{"etiqueta":"@(x) · función anónima","idea":"f guarda la fórmula x.^2 - 2, sin calcular nada. Cada llamada la calcula con el x que se le da: con un número, da un número; con un vector, uno por casilla.","titulo":"Guardar una fórmula"}}
```

`f` es de la clase `function_handle`: no guarda un número, guarda una **fórmula**. `f(3)` la calcula con `x = 3`: 9 − 2 = 7.

`f([1 2 3])` la calcula con un vector, y como la fórmula usa `.^`, elemento a elemento, da un resultado por casilla: `[-1 2 7]`. Por eso las funciones anónimas se escriben con `.^`, `.*` y `./`: así sirven igual para un número que para un vector entero, que es lo que necesitan `plot` y `fplot`.

### 2 · Un cero: fzero

```matlab
f = @(x) x.^2 - 2;
r = fzero(f, 1)
comprueba = f(r)
r2 = fzero(f, -1)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-2.json","config":{"etiqueta":"fzero","idea":"fzero busca un x donde f vale 0, empezando cerca del número que se le da. Desde 1 encuentra √2; desde −1, −√2: cada punto de partida lleva a su cero.","titulo":"Buscar donde f vale 0"}}
```

`fzero(f, 1)` busca un cero de `f` empezando cerca de 1, y encuentra 1.4142, que es √2: el mismo número, cifra a cifra, que da `sqrt(2)`. Aun así, `f(r)` no da 0, sino 4.4409e-16. √2 tiene infinitas cifras y un `double` guarda unas 16, así que ningún `double` elevado al cuadrado da 2 justo. El cero que se encuentra es el mejor posible, pero no es exacto.

x² − 2 tiene **dos** ceros, √2 y −√2. Desde −1, `fzero` encuentra el otro. Es la primera lección de buscar: el punto de partida decide qué se encuentra.

### 3 · Lo que no se despeja

```matlab
g = @(x) cos(x) - x;
fplot(g, [0 2])
yline(0)
r = fzero(g, [0 1])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-3.json","config":{"etiqueta":"fplot · fzero con intervalo","idea":"La gráfica de cos(x) − x corta el eje una vez, entre 0 y 1. Con un intervalo, fzero busca dentro de él; necesita que la función cambie de signo entre los extremos.","titulo":"El número igual a su coseno"}}
```

`fplot` dibuja una función anónima en un intervalo; elige él los puntos. La gráfica corta el eje horizontal una vez, un poco antes de 0.75.

Con un intervalo, `[0 1]`, `fzero` busca dentro de él, y es más seguro que con un solo punto: en 0 la función vale 1 y en 1 vale cos(1) − 1 < 0. Ha cambiado de signo, así que en medio hay un cero, por fuerza. El número igual a su coseno es 0.7391.

### 4 · Polinomios: roots

```matlab
p = [1 0 -2 -1];
r = roots(p)
comprueba = polyval(p, r)
p2 = poly(r)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-4.json","config":{"etiqueta":"roots · polyval · poly","idea":"Un polinomio se guarda como el vector de sus coeficientes, del grado mayor al menor. roots da todas sus raíces a la vez, polyval lo evalúa, y poly recupera los coeficientes desde las raíces.","titulo":"Todas las raíces a la vez"}}
```

En MATLAB, un polinomio es el vector de sus coeficientes, del grado mayor al menor: `[1 0 -2 -1]` es x³ − 2x − 1. Hay que poner el 0 del término que falta, el de x².

Con polinomios no hace falta buscar: `roots` da **todas** las raíces a la vez, sin punto de partida. Aquí son 1.6180, −1 y −0.6180: el número de oro y su pareja, porque x³ − 2x − 1 = (x + 1)(x² − x − 1). `polyval` evalúa el polinomio en las tres y da ceros, o casi. Y `poly` hace el camino de vuelta, de las raíces a los coeficientes: `[1 7.7716e-16 -2.0000 -1]`. Donde iba el 0 sale un número diminuto: el redondeo de las raíces se arrastra hasta los coeficientes.

### 5 · Un mínimo: fminbnd

:::{tip} Predice
Una lata de un litro, 1000 cm³, puede ser alta y estrecha o baja y ancha. ¿Cuál gasta menos chapa? ¿Qué relación crees que habrá entre su altura y su radio?
:::

```matlab
A = @(r) 2*pi*r.^2 + 2000 ./ r;
fplot(A, [2 12])
[r, Amin] = fminbnd(A, 2, 12)
h = 1000 / (pi * r^2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-5.json","config":{"etiqueta":"fminbnd · optimizar","idea":"A(r) es la chapa de una lata de un litro: las dos tapas más el lateral. fminbnd busca el radio que la hace mínima entre 2 y 12 cm. La altura que sale es el doble del radio.","titulo":"La lata que gasta menos"}}
```

La chapa de una lata es el área de las dos tapas, 2πr², más la del lateral, 2πrh. Con un litro, la altura es h = 1000/(πr²), y el lateral queda en 2000/r. Eso es `A(r)`.

La gráfica tiene forma de U: con un radio pequeño, la lata es muy alta y el lateral se dispara; con uno grande, las tapas crecen. `fminbnd` busca el mínimo entre 2 y 12 cm: r = 5.4193 cm, con 553.58 cm² de chapa. Y la altura sale 10.8385 cm, **el doble del radio**: la lata óptima es tan alta como ancha. Las latas de refresco no lo son, porque la chapa de las tapas es más gruesa y cara.

### 6 · Varias variables: fminsearch

```matlab
f = @(v) (1 - v(1)).^2 + 100 * (v(2) - v(1).^2).^2;
f([0 0])
[v, fv] = fminsearch(f, [-1 2])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-6.json","config":{"etiqueta":"fminsearch · varias variables","idea":"Con varias variables, la función recibe un vector: v(1) es x y v(2) es y. fminsearch empieza en (−1, 2) y llega al mínimo, (1, 1), donde la función vale 0.","titulo":"El valle de la banana"}}
```

Con dos variables, la función recibe un **vector**, `v`, y usa `v(1)` y `v(2)`. Esta es la función de Rosenbrock, una prueba clásica para los métodos de optimización: su mínimo está en (1, 1), en el fondo de un valle largo y curvo, con forma de plátano, donde es fácil perderse.

`fminsearch` empieza en (−1, 2), prueba puntos alrededor y se va moviendo hacia donde la función baja. Llega a `[1.0000 1.0000]`, con un valor de casi 0. No usa derivadas, solo valores de la función: por eso funciona con cualquier fórmula, aunque sea lento.

::::{div}
:class: afondo
### 7 · Cómo se busca: la bisección

¿Cómo encuentra `fzero` un cero? El método más sencillo que funciona siempre es la **bisección**. Si `f` cambia de signo en un intervalo, se mira el punto medio, y se queda la mitad donde sigue cambiando de signo. Cada vuelta, el intervalo se parte por la mitad.

```matlab
f = @(x) x.^2 - 2;
a = 1;
b = 2;
while b - a > 0.01
    m = (a + b) / 2;
    if f(a) * f(m) <= 0
        b = m;
    else
        a = m;
    end
end
raiz = (a + b) / 2
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/14-ecuaciones-7.json","config":{"columnas":["a","b","m"],"etiqueta":"a fondo · bisección","fila_en":4,"idea":"En cada vuelta, m es el punto medio. Si f cambia de signo entre a y m, el cero está en la mitad izquierda, y b pasa a ser m; si no, está en la derecha, y a pasa a ser m. El intervalo se parte por la mitad.","titulo":"Partir el intervalo por la mitad"}}
```

La tabla de traza enseña cómo se cierra el intervalo alrededor de √2 = 1.41421…: en cada vuelta, la mitad. Tras 7 vueltas mide 1/128, menos de 0.01, y el punto medio, 1.4180, tiene ya dos decimales buenos.

Para llegar a 10⁻¹⁰ harían falta 34 vueltas, porque 2³⁴ pasa de diez mil millones. `fzero`, con el mismo intervalo `[1 2]`, llega a las 16 cifras en 7 vueltas y 9 evaluaciones de la función: lo dice su cuarta salida, `[x, fx, flag, info] = fzero(f, [1 2])`, en `info.iterations` e `info.funcCount`. Su secreto lo dice `info.algorithm`: *bisection, interpolation*. Combina la bisección, que no falla nunca, con la **interpolación**, que aprovecha la forma de la curva para saltar mucho más cerca del cero (es el algoritmo de Dekker, con las mejoras de Brent). La bisección es la red de seguridad; la interpolación, la velocidad.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Ceros y mínimos:

| | MATLAB | Python (SciPy) | Julia |
|---|---|---|---|
| Función anónima | `@(x) x.^2 - 2` | `lambda x: x**2 - 2` | `x -> x^2 - 2` |
| Cero en un intervalo | `fzero(f, [0 1])` | `brentq(f, 0, 1)` | `find_zero(f, (0, 1))` (Roots.jl) |
| Raíces de un polinomio | `roots([1 0 -2 -1])` | `np.roots([1, 0, -2, -1])` | `roots(Polynomial([-1, -2, 0, 1]))` (Polynomials.jl) |
| Mínimo en un intervalo | `fminbnd(f, 2, 12)` | `minimize_scalar(f, bounds=(2, 12))` | `optimize(f, 2, 12)` (Optim.jl) |
| Mínimo sin derivadas | `fminsearch(f, [-1 2])` | `minimize(f, [-1, 2], method="Nelder-Mead")` | `optimize(f, [-1.0, 2.0])` (Optim.jl) |

En Python y en Julia, todo esto vive en paquetes: SciPy en Python, y Roots.jl, Polynomials.jl y Optim.jl en Julia. Y ojo con Polynomials.jl: escribe los coeficientes **al revés**, del grado menor al mayor.
:::

## Conexiones

- `fzero`, `fminbnd` y `fminsearch` reciben **funciones** como argumento. Las funciones anónimas, y lo que guardan de su alrededor, son el tema de *Funciones anónimas y ámbitos*, en la parte IV.
- La bisección es un `while` con un `if` dentro, como los del capítulo *Decidir y repetir*.
- Un polinomio es un vector, y `polyval` lo evalúa: en *Datos, señales y Fourier*, `polyfit` hará el camino contrario, de los datos al polinomio, por mínimos cuadrados, como la recta del capítulo 11.

## La grieta

Aquí la incógnita era siempre un **número**: un radio, un punto donde la función vale 0. Pero muchas leyes de la física no dan un número, sino un **ritmo de cambio**: la velocidad a la que se enfría el café, la aceleración de un péndulo. La incógnita es entonces una función entera, la temperatura o el ángulo en cada instante. Son las ecuaciones diferenciales, y MATLAB las resuelve con `ode45`. Es el capítulo siguiente, *Ecuaciones diferenciales*.

## Ejercicios

1. **Un logaritmo sin logaritmos.** Resuelve eˣ = 3 con `fzero`. Compara con `log(3)`.

2. **Traza a mano.** Con `f = @(x) 2*x + 1`, ¿qué da `f(f(1))`?

3. **Un polinomio de grado 2.** ¿Qué da `roots([1 -5 6])`? Comprueba con la fórmula de la ecuación de segundo grado.

4. **¿Qué falla?** `fzero(@(x) x.^2 + 1, 0)` no encuentra nada. ¿Por qué? ¿Qué devuelve?

5. **El mínimo del seno.** ¿Dónde tiene `sin(x)` su mínimo entre 0 y 2π? Usa `fminbnd`.

6. **Lo que se queda guardado.** Tras `a = 2; f = @(x) a*x; a = 5;`, ¿qué da `f(3)`: 6 o 15?

::::{div}
:class: afondo
7. **Dos valles.** `h = @(x) x.^4 - 3*x.^2 + x` tiene dos mínimos. Búscalos con `fminsearch` empezando en 2 y en −2. ¿Cuál es el más bajo?

8. **El método de Newton.** Repite x = x − f(x)/f′(x) con f(x) = x² − 2, empezando en 1. ¿Cuántas vueltas hacen falta para tener √2 con 15 cifras?
::::

## Solucionario

1. `fzero(@(x) exp(x) - 3, 1)` da 1.0986, y es exactamente el mismo `double` que `log(3)`: la resta de los dos da 0.

2. `f(1)` es 3, y `f(3)` es 7.

3. `[3; 2]`, en columna. Con la fórmula: x = (5 ± √(25 − 24)) / 2 = (5 ± 1) / 2, es decir, 3 y 2.

4. x² + 1 es siempre positiva: no tiene ningún cero real. `fzero` busca un cambio de signo cada vez más lejos, no lo encuentra, y se rinde cuando los números se le van al infinito: escribe *Exiting fzero: aborting search for an interval containing a sign change because NaN or Inf function value encountered during search*, dice en qué punto ha llegado a `Inf` (−1.7162e+154) y devuelve `NaN`. No es un error que pare el programa: hay que mirar el resultado.

5. `fminbnd(@sin, 0, 2*pi)` da 4.7124, que es 3π/2. `@sin` es la forma corta de pasar una función que ya existe, sin escribir `@(x) sin(x)`.

6. **6**. Una función anónima copia el valor de `a` en el momento de crearse, 2, y lo guarda con ella. Cambiar `a` después no la afecta.

::::{div}
:class: afondo
7. Desde 2, `fminsearch` llega a x = 1.1309, donde h vale −1.0702. Desde −2, llega a x = −1.3009, donde vale −3.5139: ese es el mínimo de verdad, el **global**. El primero es un mínimo **local**: el fondo de un valle, pero no del más hondo. Ningún buscador garantiza el global; por eso se prueba desde varios puntos.

8. Con f′(x) = 2x, la vuelta es `x = x - (x^2 - 2) / (2*x)`. Desde 1: 1.5; 1.416666…; 1.414215686…; 1.414213562374690, y en la quinta vuelta 1.414213562373095, que es `sqrt(2)` con todas sus cifras: **5 vueltas**. Los errores son 0.086, 0.0025, 2·10⁻⁶, 1.6·10⁻¹² y 0: el número de cifras buenas se duplica, más o menos, en cada vuelta: es mucho más rápido que la bisección, que gana una cifra cada tres vueltas y pico.
::::
