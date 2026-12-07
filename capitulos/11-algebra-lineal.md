---
title: Álgebra lineal y la barra invertida
subtitle: Resolver sistemas de ecuaciones con un solo signo
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Dos entradas de cine y unas palomitas cuestan 5 euros; una entrada cuesta un euro más que las palomitas. ¿Cuánto vale cada cosa? Es un sistema de dos ecuaciones con dos incógnitas, de los que se resuelven en el instituto despejando y sustituyendo. Con dos incógnitas se hace a mano. Con mil, que es lo normal en ingeniería, en física o en una red eléctrica, no.

## La pregunta

¿Cómo se resuelve en MATLAB un sistema de ecuaciones lineales? ¿Y qué pasa cuando no tiene solución, o tiene muchas, o hay más ecuaciones que incógnitas?

## La idea

Un sistema de ecuaciones lineales se escribe con matrices. Los coeficientes van en una matriz `A`, las incógnitas en un vector columna `x`, y los términos independientes en otro, `b`:

$$
\begin{aligned} 2x_1 + x_2 &= 5 \\ x_1 - x_2 &= 1 \end{aligned}
\qquad\Longleftrightarrow\qquad
\underbrace{\begin{pmatrix} 2 & 1 \\ 1 & -1 \end{pmatrix}}_{A}
\underbrace{\begin{pmatrix} x_1 \\ x_2 \end{pmatrix}}_{x}
=
\underbrace{\begin{pmatrix} 5 \\ 1 \end{pmatrix}}_{b}
$$

Resolver el sistema es encontrar el `x` que cumple `A * x = b`. Con números sería dividir: si `3x = 6`, entonces `x = 6 / 3`. Con matrices, MATLAB tiene un operador que hace justo eso, la **barra invertida**: `x = A \ b`. Se lee «`A` divide a `b` por la izquierda», porque `A` está a la izquierda de `x` en la ecuación.

La barra invertida es el corazón de MATLAB. Cleve Moler creó MATLAB a finales de los años setenta para que sus alumnos pudieran usar LINPACK y EISPACK sin escribir Fortran, y esas dos bibliotecas eran justo de álgebra lineal: resolver sistemas y calcular autovalores.

:::{important} Resolver, no invertir
`A \ b` no calcula la inversa de `A`. Mira cómo es la matriz y elige el método que mejor la aprovecha: para una matriz cuadrada cualquiera, la eliminación de Gauss con intercambio de filas (la factorización LU); para una rectangular, mínimos cuadrados. Es más rápido y más exacto que `inv(A) * b`. Y si el sistema no tiene solución única, avisa.
:::

## Construcción

### 1 · Un sistema de dos ecuaciones

:::{tip} Predice
Resuelve a mano el sistema de arriba. ¿Qué `x` dará MATLAB?
:::

```matlab
A = [2 1; 1 -1];
b = [5; 1];
x = A \ b
comprueba = A * x
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-1.json","config":{"etiqueta":"A \\ b","idea":"A guarda los coeficientes y b los términos independientes, en una columna. A \\ b da el vector x que cumple A * x = b. Multiplicar A por x devuelve b: es la comprobación.","titulo":"Dos ecuaciones, dos incógnitas"}}
```

La solución es `x = [2; 1]`: la primera incógnita vale 2 y la segunda, 1. En el cine, cada entrada cuesta 2 euros y las palomitas, 1. Y `A * x` devuelve `[5; 1]`, que es `b`: la solución cumple las dos ecuaciones.

Fíjate en que `b` es un vector **columna**, como `x`. Con una fila, `A \ [5 1]` da un error, *Matrix dimensions must agree*, porque `A` tiene 2 filas y la fila, 1.

### 2 · La inversa, y por qué no hace falta

```matlab
A = [2 1; 1 -1];
b = [5; 1];
d = det(A)
Ai = inv(A)
x1 = Ai * b
x2 = A \ b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-2.json","config":{"etiqueta":"det · inv","idea":"El determinante no es cero, así que A tiene inversa y el sistema tiene una sola solución. inv(A) * b da lo mismo que A \\ b, pero con más trabajo.","titulo":"Dos caminos, el mismo sitio"}}
```

El **determinante** de `A` es −3, distinto de cero: `A` tiene inversa, y el sistema, una sola solución. `inv(A)` calcula esa inversa, y `inv(A) * b` da la misma solución que antes.

O casi la misma. Fíjate en cómo las escribe MATLAB: `x2` sale `2` y `1`, y `x1`, `2.0000` y `1.0000`. Esos ceros de más delatan que `x1` no es exactamente 2 y 1. La inversa tiene tercios, y un tercio no cabe exacto en un `double`: el redondeo, diminuto, se cuela en la solución.

Entonces, ¿por qué no usar siempre la inversa? Porque calcularla cuesta más trabajo que resolver el sistema, y cada operación de más añade un poco de error de redondeo. Con una matriz de 2×2 no se nota. Con una grande, sí: la documentación de `inv` recomienda la barra invertida para resolver sistemas, porque es mejor en tiempo y en exactitud.

### 3 · Cuando no hay una solución única

:::{tip} Predice
En `A = [1 2; 2 4]`, la segunda fila es el doble de la primera. ¿Qué crees que hará `A \ b`?
:::

```matlab
A = [1 2; 2 4];
r = rank(A)
d = det(A)
x = A \ [3; 6]
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-3.json","config":{"etiqueta":"rank · matriz singular · aviso","idea":"Las dos ecuaciones dicen lo mismo, así que en realidad solo hay una. El rango es 1 y el determinante 0: la matriz es singular. A \\ b avisa en la ventana de comandos.","titulo":"Dos ecuaciones que son una"}}
```

La segunda ecuación es la primera multiplicada por 2: no añade nada. El **rango** de `A`, el número de filas que no se pueden sacar combinando las otras, es 1, y el determinante es 0. Se dice que `A` es **singular**: no tiene inversa, y el sistema tiene infinitas soluciones, o ninguna, según sea `b`. Este, con `b = [3; 6]`, tiene infinitas: cualquier par con `x₁ + 2x₂ = 3`.

MATLAB lo detecta y escribe un aviso, un *warning*, en la ventana de comandos: *Matrix is singular to working precision*. Un aviso no para el programa, como haría un error, pero dice que el resultado no es de fiar. Y no lo es: `x` sale `[NaN; NaN]`, *Not a Number*, que no es ningún número. Si ves este aviso, no uses la `x`: revisa las ecuaciones.

### 4 · Más ecuaciones que incógnitas: la recta que mejor se ajusta

Cuatro medidas de un experimento casi caen en una recta, `y = c₁ + c₂ t`. Cada punto da una ecuación, y hay 4 ecuaciones para 2 incógnitas. No hay ninguna recta que pase por los cuatro, pero sí una que pasa **lo más cerca posible** de todos.

```matlab
t = [0; 1; 2; 3];
y = [1.1; 2.9; 5.2; 6.8];
A = [ones(4, 1) t];
c = A \ y
residuo = norm(A * c - y)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-4.json","config":{"etiqueta":"mínimos cuadrados","idea":"Cada medida es una ecuación c1 + c2·t = y. Con 4 ecuaciones y 2 incógnitas, A es de 4×2, y A \\ y da la recta que hace más pequeños los errores al cuadrado.","titulo":"La recta más cercana"}}
```

La matriz `A` tiene una columna de unos, que multiplica a `c₁`, y una columna con los tiempos, que multiplica a `c₂`. Es de 4×2: más filas que columnas. Con una matriz así, `A \ y` no busca una solución exacta, que no existe, sino la de **mínimos cuadrados**: la que hace más pequeña la suma de los errores al cuadrado. La recta es `y = 1.09 + 1.94 t`.

El **residuo**, la longitud del vector de errores, es 0,29: pequeño, porque las medidas casi caen en la recta. Es la regresión lineal de estadística, en una sola línea.

### 5 · Autovalores y autovectores

Hay vectores que una matriz no gira: solo los estira o los encoge. Se llaman **autovectores**, y lo que los estira, **autovalores**: `A * v = λ * v`.

```matlab
A = [2 1; 1 2];
lambda = eig(A)
[V, D] = eig(A)
comprueba = A * V(:, 2) - lambda(2) * V(:, 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-5.json","config":{"etiqueta":"eig · [V, D]","idea":"eig da los autovalores. Con dos salidas, da además los autovectores, uno por columna de V, y los autovalores en la diagonal de D. A por un autovector es ese autovector por su autovalor.","titulo":"Vectores que solo se estiran"}}
```

`eig(A)` da los autovalores, 1 y 3. Con dos salidas, `[V, D] = eig(A)` da también los autovectores, uno en cada **columna** de `V`, y los autovalores en la diagonal de `D`. El segundo autovector apunta en la dirección `(1, 1)`, normalizado a longitud 1: `(0.7071, 0.7071)`. Y `A` lo multiplica por 3.

`comprueba` es `A * v − 3 * v`, que debería ser cero. Aquí sale cero exacto, pero con otras matrices puede salir algún número diminuto, de 10⁻¹⁶, por el redondeo, como el `0.1 + 0.2` del capítulo 1. En cálculo numérico, «cero» quiere decir «muy pequeño».

### 6 · Productos, longitudes y ángulos

```matlab
u = [1 0 0];
v = [1 1 0];
p = dot(u, v)
largo = norm(v)
angulo = acosd(p / (norm(u) * norm(v)))
w = cross(u, v)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-6.json","config":{"etiqueta":"dot · norm · acosd · cross","idea":"dot es el producto escalar; norm, la longitud. Con los dos sale el ángulo entre los vectores. cross da el producto vectorial, perpendicular a los dos.","titulo":"El ángulo entre dos flechas"}}
```

`dot` es el producto escalar: 1 · 1 + 0 · 1 + 0 · 0 = 1. `norm` es la longitud: la de `v` es √2, 1.4142. Con los dos sale el ángulo, por la fórmula del coseno: `acosd` da el arcocoseno en grados, **45**. MATLAB lo escribe `45.0000`, y no `45`: lo guardado es 45,00000000000001, con un redondeo en la última cifra. Y `cross` es el producto vectorial, `(0, 0, 1)`: un vector perpendicular a los dos, que apunta hacia arriba.

::::{div}
:class: afondo
### 7 · Matrices mal condicionadas

No todas las matrices con inversa son igual de fáciles. Algunas están tan cerca de ser singulares que un error pequeño en los datos se convierte en un error enorme en la solución. El **número de condición**, `cond`, mide cuánto se puede amplificar el error.

```matlab
H = hilb(8);
c = cond(H)
x0 = ones(8, 1);
b = H * x0;
x = H \ b;
err = max(abs(x - x0))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/11-algebra-lineal-7.json","config":{"etiqueta":"a fondo · cond · Hilbert","idea":"La matriz de Hilbert tiene inversa, pero su número de condición es enorme. Se sabe la solución, todo unos, y aun así A \\ b la da con un error de muchos millones de veces el redondeo.","titulo":"Casi singular"}}
```

La matriz de Hilbert, `hilb(8)`, tiene en la casilla `(i, j)` el número 1/(i + j − 1). Tiene inversa, pero su número de condición es del orden de 10¹⁰. El experimento lo hace visible: se elige una solución conocida, todo unos, se calcula su `b` y se resuelve. La `x` que sale no es exactamente todo unos: se equivoca en 4 · 10⁻⁷, en la séptima cifra decimal, millones de veces más que el redondeo de un solo número, que es de 10⁻¹⁶.

La regla práctica: con un número de condición de 10ᵏ, se pierden unas `k` cifras de las 16 que tiene un `double`. Por eso, antes de fiarte de la solución de un sistema grande, mira su `cond`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Álgebra lineal:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| Resolver `A x = b` | `A \ b` | `np.linalg.solve(A, b)` | `A \ b` |
| Mínimos cuadrados | `A \ b` | `np.linalg.lstsq(A, b)` | `A \ b` |
| Inversa | `inv(A)` | `np.linalg.inv(A)` | `inv(A)` |
| Determinante | `det(A)` | `np.linalg.det(A)` | `det(A)` |
| Autovalores | `eig(A)` | `np.linalg.eigvals(A)` | `eigvals(A)` |
| Número de condición | `cond(A)` | `np.linalg.cond(A)` | `cond(A)` |

Julia copió la barra invertida de MATLAB, con el mismo significado, también para mínimos cuadrados; `det`, `eigvals` y `cond` piden antes `using LinearAlgebra`. En NumPy, cada operación es una función de `np.linalg`, y el sistema cuadrado y el de mínimos cuadrados tienen funciones distintas. Ojo con el redondeo: NumPy da el determinante de la `A` de la sección 2 como −2,9999999999999996, no −3.
:::

## Conexiones

- Las matrices, el producto `*` y la traspuesta son los del capítulo *Matrices*. Aquí se usan para lo que fueron pensadas.
- La recta de mínimos cuadrados reaparece en *Datos, señales y Fourier*, con `polyfit`, que ajusta polinomios del grado que se quiera.
- Los errores de redondeo de `comprueba` y de la matriz de Hilbert se explican en *Precisión y tipos numéricos*.
- Muchos problemas de *Ecuaciones diferenciales* acaban siendo, por dentro, sistemas de ecuaciones lineales enormes que `\` resuelve en cada paso.

## La grieta

`A \ y` ha dado la recta que mejor se ajusta a cuatro puntos: `y = 1.09 + 1.94 t`. Pero un número suelto convence poco. ¿Y si pudieras **ver** los puntos y la recta, en un dibujo, para comprobar de un vistazo que el ajuste es bueno? MATLAB es famoso también por sus gráficos. Es el capítulo siguiente, *Gráficos*.

## Ejercicios

1. **Tres ecuaciones.** Resuelve `x + y + z = 6`, `2x − y + z = 3`, `x + 2y − z = 2`. Comprueba la solución multiplicando.

2. **Traza a mano.** ¿Qué dan `det([1 2; 3 4])` y `rank([1 2; 3 4])`? ¿Tiene solución única un sistema con esa matriz?

3. **La fila que sobra.** ¿Qué rango tiene `[1 2 3; 4 5 6; 7 8 9]`? ¿Qué relación hay entre sus filas?

4. **Una parábola.** Ajusta la parábola `y = c₁ + c₂ t + c₃ t²` a los puntos `t = [0; 1; 2; 3; 4]`, `y = [1; 2; 5; 10; 17]`. Pista: añade una columna `t.^2` a la matriz.

5. **Autovalores de una diagonal.** ¿Qué autovalores tiene `diag([4 7 1])`? ¿Por qué no hace falta calcular nada?

6. **Perpendiculares.** ¿Qué da `dot([1 2 3], [3 0 -1])`? ¿Qué ángulo forman esos vectores?

::::{div}
:class: afondo
7. **Una más difícil.** Repite la sección 7 con `hilb(12)`. ¿Qué pasa con `cond` y con el error? ¿Sale algún aviso?

8. **La inversa en una matriz casi singular.** Con `H = hilb(8)`, compara el error de `inv(H) * b` con el de `H \ b`. ¿Cuál es más pequeño?
::::

## Solucionario

1. Con `A = [1 1 1; 2 -1 1; 1 2 -1]` y `b = [6; 3; 2]`, `A \ b` da `[1; 2; 3]` (MATLAB escribe `1.0000`, `2.0000` y `3.0000`, por el redondeo): `x = 1`, `y = 2`, `z = 3`. `A * [1; 2; 3]` devuelve `[6; 3; 2]`.

2. `det([1 2; 3 4])` es `-2` y el rango es `2`. Como el determinante no es cero, cualquier sistema con esa matriz tiene una sola solución.

3. Rango `2`. La fila del medio es la media de las otras dos: `(1 + 7) / 2 = 4`, `(2 + 8) / 2 = 5`, `(3 + 9) / 2 = 6`. La tercera fila no añade información nueva.

4. `A = [ones(5, 1) t t.^2]` y `A \ y` dan `[1; 0; 1]`: la parábola es `y = 1 + t²`, y pasa exactamente por los cinco puntos. MATLAB escribe el cero como `-0.0000`: es un número diminuto, negativo, que sale del redondeo.

5. `[1; 4; 7]`, ordenados de menor a mayor. En una matriz diagonal, los autovalores son los números de la diagonal: cada eje se estira por su número.

6. `0`: 1 · 3 + 2 · 0 + 3 · (−1) = 0. Forman un ángulo de 90 grados, son perpendiculares.

::::{div}
:class: afondo
7. `cond(hilb(12))` es del orden de 10¹⁶: se pierden las 16 cifras de un `double`. MATLAB avisa, *Matrix is close to singular or badly scaled*, y el error llega a décimas (0,36 en el MATLAB de este libro) en una solución que vale 1: el resultado ya no es de fiar.

8. El de `H \ b` es más pequeño: 4 · 10⁻⁷, frente a 6 u 8 · 10⁻⁷ con la inversa. Calcular la inversa añade operaciones y redondeos, y con una matriz mal condicionada se nota. Tanto, que el error de la inversa **cambia de un ordenador a otro**: en las máquinas que comprueban este libro sale unas veces 7.7 · 10⁻⁷ y otras 6.0 · 10⁻⁷, según el procesador. Con una matriz así, las últimas cifras dependen hasta del orden en que el procesador hace las sumas.
::::
