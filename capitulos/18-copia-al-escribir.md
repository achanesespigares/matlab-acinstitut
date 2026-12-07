---
title: Copia al escribir
subtitle: Por qué b = a no copia nada, hasta que hace falta
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Desde el capítulo 2, una regla ha acompañado todo el libro: en MATLAB, `b = a` hace una **copia**. Si luego cambias `b`, `a` no se entera. Y lo mismo con las funciones (capítulo 5): reciben una copia de sus argumentos, y lo que hagan con ella no toca la variable de fuera.

Es una regla cómoda, porque nadie te cambia los datos por la espalda. Pero en el capítulo anterior, al hacer crecer un vector, se vio lo que cuesta copiar. Si cada `b = a` copiara de verdad, pasar un vector de un millón de casillas a una función costaría una copia de 8 MB en cada llamada. Y no cuesta eso.

## La pregunta

¿Copia MATLAB los datos cada vez que escribes `b = a`, o cada vez que llamas a una función? Si no lo hace, ¿cómo consigue que `a` no cambie cuando cambias `b`?

## La idea

MATLAB hace una trampa bien hecha. Cuando escribes `b = a`, **no copia** las casillas: apunta `b` a la misma memoria que `a` y anota que esa memoria tiene dos dueños. Mientras los dos solo lean, no hace falta más.

En el momento en que uno de los dos va a **escribir** en una casilla, MATLAB hace por fin la copia, y escribe en ella. Es la **copia al escribir**, *copy-on-write*: la copia se aplaza hasta el último momento, y si nadie escribe, no se hace nunca.

:::{important} Para ti, todo pasa como si se copiara
La copia al escribir no cambia lo que hace tu programa: `b = a` se sigue comportando como una copia, y lo que hagas a `b` nunca se verá en `a`. Lo que cambia es **cuándo** se paga la copia, y si se paga. Por eso puedes pasar un vector enorme a una función sin miedo, siempre que la función solo lo lea.
:::

## Construcción

### 1 · Dos nombres, una memoria

:::{tip} Predice
Después de `b = a` y `c = a`, ¿cuántas veces están guardadas en memoria las cuatro casillas? ¿Y después de `b(2) = 0`?
:::

```matlab
a = [10 20 30 40];
b = a;
c = a;
b(2) = 0;
a
b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copia-al-escribir-1.json","config":{"compartir":true,"etiqueta":"b = a · copia al escribir","idea":"b = a y c = a no copian nada: los tres nombres comparten las mismas casillas. Al escribir en b, MATLAB copia las casillas de b, y solo las de b.","titulo":"Tres nombres, una memoria"}}
```

Después de `b = a` y `c = a`, las cuatro casillas están guardadas **una sola vez**, y tres nombres apuntan a ellas. El visualizador lo marca con «comparte memoria con…».

`b(2) = 0` va a escribir en `b`. Si escribiera en la memoria compartida, `a` y `c` cambiarían también, y eso no puede pasar. Así que MATLAB copia primero las casillas, le da la copia a `b` y escribe en ella. `a` y `c` siguen compartiendo la memoria de antes, que nadie ha tocado: `a` y `c` valen `[10 20 30 40]`, y `b`, `[10 0 30 40]`.

### 2 · Las funciones leen sin copiar

```matlab
notas = [4 7 5.5 9];
m = media(notas)
nuevas = aprueba(notas)
notas

function m = media(v)
    m = sum(v) / numel(v);
end

function v = aprueba(v)
    v(v < 5) = 5;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copia-al-escribir-2.json","config":{"compartir":true,"etiqueta":"argumentos · copia al escribir","idea":"Pasar un argumento no copia nada: v comparte la memoria de notas. media solo lee, y nunca copia. aprueba escribe en v, y en ese momento sí se copia; notas, fuera, no cambia.","titulo":"Leer no cuesta; escribir, sí"}}
```

Cuando la línea 2 llama a `media`, la `v` de dentro comparte la memoria de `notas`, la de fuera. `media` solo lee: suma y cuenta. Así que no se copia nada en toda la llamada, y la media sale 6.3750.

`aprueba` sí escribe: `v(v < 5) = 5` cambia la primera nota. En ese momento, y no antes, MATLAB copia las casillas de `v`. La función devuelve `[5 7 5.5 9]`, y `notas`, fuera, sigue igual. Es la regla del capítulo 5, «las funciones reciben una copia», pero con la copia hecha solo cuando hace falta.

### 3 · Reasignar no es escribir

:::{tip} Predice
Aquí `x` cambia de valor después de `y = x`. ¿Se hace alguna copia?
:::

```matlab
x = [1 2 3];
y = x;
x = x * 2;
y
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copia-al-escribir-3.json","config":{"compartir":true,"etiqueta":"reasignar · memoria nueva","idea":"x = x * 2 no escribe en las casillas de x: calcula un vector nuevo, en memoria nueva, y le da a x ese nombre. y se queda sola con la memoria de antes. No hay copia al escribir.","titulo":"Un valor nuevo no es una copia"}}
```

`x * 2` no toca las casillas de `x`: calcula un vector **nuevo**, `[2 4 6]`, en memoria nueva. Después, `x = …` le da ese nombre al vector nuevo. La memoria de antes no ha cambiado, y ahora es solo de `y`, que sigue valiendo `[1 2 3]`.

Aquí no hay copia al escribir, porque nadie escribe dentro de una memoria compartida. La copia se dispara al cambiar **una parte** de una variable compartida (una casilla, un campo, el contenido de una celda), no al darle un valor entero nuevo.

### 4 · Estructuras: se copia lo que cambia

```matlab
s.nombre = "Ana";
s.notas = [7 5 9];
t = s;
t.notas(2) = 10;
s.notas
t.notas
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copia-al-escribir-4.json","config":{"compartir":true,"etiqueta":"estructuras · copia al escribir","idea":"t = s comparte la estructura entera. Al cambiar una nota de t, MATLAB copia lo necesario para que s no cambie: s.notas sigue siendo [7 5 9].","titulo":"Una ficha copiada a medias"}}
```

`t = s` no copia la estructura: `t` y `s` comparten todo. `t.notas(2) = 10` escribe en una parte de `t`, y MATLAB hace la copia. Pero no la copia entera. Por dentro, cada campo de una estructura es un valor aparte, con su propia memoria, y solo se copia lo que hace falta para escribir: el campo `notas`. El nombre `"Ana"` sigue guardado una sola vez para las dos.

El resultado es el de siempre: `s.notas` sigue siendo `[7 5 9]`, y `t.notas` es `[7 10 9]`. Que solo se copie el campo que cambia no se ve en los valores; se ve en el tiempo, y se mide en la sección siguiente.

### 5 · Medir la copia

La copia al escribir no se ve en los valores, que es justo lo que se busca. Se ve en el **tiempo**. Con un vector de diez millones de casillas, 80 MB, se puede medir cuánto tarda cada paso:

```matlab
a = rand(1, 1e7);
tic; b = a; toc        % ¿copia?
tic; b(1) = 0; toc     % la primera escritura
tic; b(2) = 0; toc     % la segunda
```

Este programa no lleva visualizador, porque los tiempos cambian de un ordenador a otro y de una ejecución a otra. Los de la tabla los dio MATLAB R2026b en un ordenador de GitHub, con un solo núcleo; cada uno es la mediana de cinco medidas, hechas dentro de funciones.

| Paso | Tiempo |
|---|---|
| `b = a` | 0.02 ms |
| `b(1) = 0`, la primera escritura | 42 ms |
| `b(2) = 0`, la segunda | 0.02 ms |
| Llamar a una función que solo **lee** el vector | 0.1 ms |
| Llamar a una función que **escribe** en él | 46 ms |
| `t.a(1) = 0`, con `t = s` y dos campos de 80 MB | 42 ms |
| Lo mismo con un vector suelto de 80 MB | 43 ms |

`b = a` con 80 MB es instantáneo: no se copia nada. La **primera** escritura tarda unas dos mil veces más, 42 ms: ahí está la copia. La segunda vuelve a ser instantánea, porque `b` ya tiene su memoria propia.

Con las funciones pasa lo mismo: una que solo lee el vector tarda una décima de milisegundo, y una que escribe en **una** casilla, 46 ms. Y en la estructura, escribir en un campo de 80 MB tarda lo mismo que copiar un vector suelto de 80 MB: MATLAB copia el campo que cambia, no el otro.

::::{div}
:class: afondo
### 6 · Escribir en el sitio

A veces una función tiene que cambiar un vector grande y nadie necesita el original. Con la copia al escribir, la primera escritura dentro de la función copiaría los 80 MB, para nada.

```matlab
a = [1 2 3];
a = escala(a)

function x = escala(x)
    x = x .* 1.1;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/18-copia-al-escribir-5.json","config":{"compartir":true,"etiqueta":"a fondo · en el sitio","idea":"La salida de escala se guarda en la misma variable que entra, a. Dentro de una función, MATLAB puede aprovecharlo: como el valor viejo de a no se volverá a usar, trabaja sobre la misma memoria, sin copia.","titulo":"a = escala(a)"}}
```

Fíjate en el patrón: la función se llama `x = escala(x)`, con la misma variable a la entrada y a la salida, y se usa como `a = escala(a)`. Como el valor viejo de `a` no se va a volver a usar, MATLAB puede trabajar **en el sitio**, sobre la misma memoria. La documentación de MathWorks llama a esto *in-place optimization*.

Tiene condiciones. Según esa documentación, MATLAB no lo hace en scripts, en la línea de comandos, dentro de `eval` ni dentro de un `try`, porque si la función diera un error a medias, el valor viejo podría seguir haciendo falta. Y avisa de que algunas asignaciones con índices, como `X{i} = X{i}*1.1` en una celda, también lo impiden. Este visualizador ejecuta el programa como un script, así que aquí la optimización no se aplica. Medido dentro de una función, con 80 MB:

| Llamada | `x = x .* 1.1` | `x(1) = 0` |
|---|---|---|
| `a = escala(a)` o `a = pon(a)`, en el sitio | 5.6 ms | 0.06 ms |
| `b = escala(a)` o `b = pon(a)`, a otra variable | 40 ms | 42 ms |

Con `x = x .* 1.1`, en el sitio tarda 5.6 ms, lo que cuesta multiplicar diez millones de números; con el resultado en otra variable, 40 ms, porque hace falta reservar 80 MB nuevos. Con `x(1) = 0` la diferencia es enorme: 0.06 ms en el sitio, frente a los 42 ms de la copia al escribir.

La documentación pone como excepción una asignación con índices en una celda, `X{i} = X{i}*1.1`. Con un vector y `x(1) = 0`, R2026b sí trabaja en el sitio, como enseña la tabla. Si una función así importa en tu programa, no lo supongas: mídelo.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Qué pasa con `b = a` y un trozo de `a`:

| | MATLAB | Python (NumPy) | Julia |
|---|---|---|---|
| `b = a` | copia… al escribir | el mismo array | el mismo array |
| Cambiar `b(1)` | `a` no cambia | `a` cambia | `a` cambia |
| Copia explícita | no hace falta | `b = a.copy()` | `b = copy(a)` |
| Un trozo, `a(2:3)` | copia | **vista**: comparte memoria | copia (`@view` para compartir) |
| Una función que cambia su argumento | no lo cambia fuera | lo cambia fuera | lo cambia fuera (`f!`, por convenio) |

MATLAB es el único de los tres con **semántica de valor**: una variable es su valor, y nadie más puede cambiarlo. Python y Julia trabajan con **referencias**: dos nombres pueden ser el mismo array, y por eso Julia avisa con un `!` en el nombre de las funciones que cambian sus argumentos, como `sort!`.
:::

## Conexiones

- `b = a` y la copia, desde *Vectores y el operador dos puntos*; las funciones y sus argumentos, desde *Scripts y funciones*.
- Las estructuras y las celdas que se copian, de *Celdas y estructuras*.
- El coste de copiar al hacer crecer un vector, de *Vectorizar*.

## La grieta

Con la semántica de valor, una función no puede cambiar nada de fuera: si quiere devolver un cambio, tiene que devolverlo, y quien la llama tiene que guardarlo, como en `a = escala(a)`. Pero en el capítulo 10, un objeto `Contador` cambiaba desde dentro de un método, y `b = a` no lo copiaba: los dos nombres eran **el mismo objeto**. ¿Cómo encaja eso con todo lo de este capítulo? ¿Cuándo conviene un valor y cuándo un objeto compartido? Es el capítulo siguiente: *Valor frente a handle*.

## Ejercicios

1. **Cuántas copias.** `u = [5 6 7]; w = u; w(1) = 0;`. ¿Cuántas veces se copian las casillas? ¿Qué vale `u` al final?

2. **Juntar.** `p = [1 2]; q = p; p = [p 3];`. ¿Hay copia al escribir? ¿Qué valen `q` y `p`?

3. **Una función que rellena.** La función `rellena(v)` hace `v(:) = 2` y devuelve `v`. Con `r = ones(1, 3)`, ¿qué dan `r2 = rellena(r)` y `r`? ¿Cuándo se copia?

4. **Celdas.** `e1 = {[1 2], "x"}; e2 = e1; e2{1}(1) = 9;`. ¿Qué vale `e1{1}`?

5. **La cadena.** `a = rand(1, 1e6); b = a; c = b; c(1) = 0; b(1) = 0;`. ¿Cuántas copias se hacen, y en qué líneas? ¿Se copia `a` alguna vez?

6. **Normalizar.** La función `normaliza(v)` hace `v = v / max(v)` y devuelve `v`. Si la llamas `w = normaliza(datos)`, ¿hay copia al escribir de `datos`?

::::{div}
:class: afondo
7. **En el sitio.** Tienes una función `datos = limpia(datos)` que trabaja sobre 500 MB, y la llamas desde un script como `datos = limpia(datos)`. ¿Se aplica la optimización en el sitio? ¿Qué harías para que se aplique?

8. **Por qué no en un try.** Explica con tus palabras por qué MATLAB no trabaja en el sitio dentro de un bloque `try`.
::::

## Solucionario

1. Una vez, en `w(1) = 0`: hasta ahí, `w` y `u` comparten la memoria. `u` sigue valiendo `[5 6 7]`, y `w`, `[0 6 7]`.

2. No hay copia al escribir: `[p 3]` construye un vector **nuevo**, de tres casillas, y luego `p` recibe ese nombre. `q` se queda sola con la memoria de antes: `q` = `[1 2]`, `p` = `[1 2 3]`.

3. `r2` = `[2 2 2]` y `r` = `[1 1 1]`. La `v` de dentro comparte la memoria de `r` hasta `v(:) = 2`, que escribe: ahí se copia, y `r` no se entera.

4. `e1{1}` sigue siendo `[1 2]`; `e2{1}` es `[9 2]`. Como con las estructuras, MATLAB copia lo que hace falta para escribir en `e2`, y `e1` no cambia.

5. Dos copias. Tras `c = b`, los tres comparten la memoria. `c(1) = 0` copia las casillas para `c`; `a` y `b` siguen compartiendo. `b(1) = 0` copia otra vez, para `b`. Y `a` no se copia nunca: se queda con la memoria original.

6. No. `v / max(v)` no escribe en las casillas de `v`: calcula un vector nuevo, como `x * 2` en la sección 3. `datos` no se copia nunca; lo que se reserva es la memoria del resultado.

::::{div}
:class: afondo
7. No: en un script, MATLAB no aplica la optimización. Hay que poner el trabajo dentro de una función, por ejemplo `function principal()`, que cree `datos` y llame a `datos = limpia(datos)`. Y conviene medirlo con `tic` y `toc`: la documentación avisa de que algunas asignaciones con índices impiden la optimización.

8. Si la función diera un error a medias, el `catch` podría seguir usando la variable. Trabajando en el sitio, la variable estaría ya medio cambiada; con la copia, sigue intacta. Por eso, dentro de un `try`, MATLAB prefiere pagar la copia.
::::
