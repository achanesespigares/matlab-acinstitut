---
title: Valor frente a handle
subtitle: Cuándo dos nombres son dos objetos, y cuándo son el mismo
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

El capítulo anterior terminó con una regla firme: en MATLAB, una variable es su valor. `b = a` se comporta como una copia, y una función nunca cambia nada de fuera. La copia al escribir solo decide cuándo se paga esa copia.

Pero en el capítulo 10 apareció una excepción. La clase `Contador` empezaba con `< handle`, y con ella `b = a` **no copiaba**: los dos nombres eran el mismo objeto, y lo que se hacía desde uno se veía desde el otro. En el capítulo 12, los objetos gráficos se comportaban igual: `p = plot(…)` y luego `p.LineWidth = 3` cambiaba el dibujo en el momento.

## La pregunta

¿Qué cambia exactamente cuando una clase hereda de `handle`? ¿Cómo se comportan sus objetos al asignarlos, al pasarlos a una función o al compararlos? Y, sobre todo, ¿cuándo conviene cada tipo de clase?

## La idea

MATLAB tiene dos clases de clases.

Una **clase de valor**, la de siempre, se comporta como los números y los vectores: cada variable tiene su propio objeto, y asignarlo o pasarlo a una función da una copia (al escribir, eso sí).

Una **clase handle** se declara con `< handle`. Sus objetos viven aparte, y una variable no guarda el objeto: guarda un **asa** (*handle*, en inglés) para llegar a él. `b = a` copia el asa, no el objeto, y desde ese momento hay dos asas para el mismo objeto. Lo que se cambie desde una se ve desde la otra.

:::{important} Un valor es lo que vale; un handle es quién es
Dos cajas de valor con el mismo contenido son iguales, y da igual cuál uses. Dos cajas handle con el mismo contenido pueden ser dos objetos distintos, y cambiar una no cambia la otra. Usa clases de valor para **datos** (un punto, una fecha, una nota) y clases handle para cosas con **identidad**, que deben existir una sola vez y verse cambiar desde varios sitios: una ventana, un archivo abierto, una conexión, el marcador de una partida.
:::

## Construcción

Este capítulo usa dos clases gemelas. Se llaman `Caja` y `CajaH`, guardan un número en la propiedad `contenido`, y tienen un método `meter` que le suma algo. La única diferencia es el `< handle` de la segunda, y lo que eso arrastra en `meter`:

```matlab
classdef Caja
    properties
        contenido = 0
    end
    methods
        function c = Caja(n)
            if nargin > 0, c.contenido = n; end
        end
        function c = meter(c, n)
            c.contenido = c.contenido + n;
        end
    end
end
```

```matlab
classdef CajaH < handle
    properties
        contenido = 0
    end
    methods
        function c = CajaH(n)
            if nargin > 0, c.contenido = n; end
        end
        function meter(c, n)
            c.contenido = c.contenido + n;
        end
    end
end
```

El `meter` de `Caja` devuelve la caja cambiada, `c = meter(c, n)`: con una clase de valor, es la única manera de que el cambio salga del método. El de `CajaH` no devuelve nada, porque cambia el objeto en su sitio.

### 1 · Dos cajas, dos comportamientos

:::{tip} Predice
Las dos mitades del programa hacen lo mismo con una `Caja` y con una `CajaH`. ¿Qué valen al final `a.contenido` y `h.contenido`?
:::

```matlab
a = Caja(1);
b = a;
b.contenido = 9;
a.contenido
h = CajaH(1);
g = h;
g.contenido = 9;
h.contenido
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-valor-handle-1.json","config":{"etiqueta":"clase de valor · clase handle","idea":"Con la Caja de valor, b = a da otra caja: cambiar b no toca a. Con la CajaH, g = h da otra asa para la misma caja: cambiar g es cambiar h.","titulo":"La misma operación, dos resultados"}}
```

Con la `Caja`, `b = a` da otra caja, y `b.contenido = 9` solo cambia la de `b`: `a.contenido` sigue valiendo 1. Es lo de siempre, lo de los vectores y las estructuras.

Con la `CajaH`, `g = h` no crea ninguna caja: da a `g` otra asa para la misma. El visualizador lo marca con «el mismo objeto que h». Por eso `g.contenido = 9` se ve también desde `h`: 9.

### 2 · El método que devuelve y el método que cambia

```matlab
a = Caja(1);
a.meter(5);
a.contenido
a = a.meter(5);
h = CajaH(1);
h.meter(5);
h.contenido
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-valor-handle-2.json","config":{"etiqueta":"métodos · devolver o cambiar","idea":"El meter de la Caja devuelve una caja nueva: si no se guarda, se pierde en ans. El meter de la CajaH cambia el objeto en su sitio, y no hace falta guardar nada.","titulo":"Guardar o no guardar"}}
```

`a.meter(5);` parece que mete 5 en la caja, pero no: el método de una clase de valor trabaja sobre una copia de `a` y la **devuelve**. Como la línea no la guarda en ningún nombre, va a `ans`, y `a` sigue con 1. Es el error más típico con las clases de valor, y ya salió en el capítulo 10. Para que el cambio se quede hay que escribir `a = a.meter(5)`.

Con la `CajaH` no hace falta: `h.meter(5)` cambia el objeto en su sitio, y `h.contenido` vale 6. Dos llamadas que se escriben casi igual y hacen cosas muy distintas. Por eso, al leer un programa, conviene saber de qué clase es cada objeto.

### 3 · Lo que una función puede cambiar

:::{tip} Predice
La función `llena` pone el contenido a 10. ¿Cambia la caja de fuera en los dos casos?
:::

```matlab
a = Caja(0);
h = CajaH(0);
llena(a);
llena(h);
a.contenido
h.contenido

function llena(c)
    c.contenido = 10;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-valor-handle-3.json","config":{"compartir":true,"etiqueta":"funciones · valor y handle","idea":"Con la Caja, la c de dentro es una copia (al escribir): la caja de fuera no cambia. Con la CajaH, la c de dentro es otra asa para el mismo objeto: la función cambia la caja de fuera.","titulo":"Una función que llena cajas"}}
```

En la primera llamada, la `c` de dentro empieza compartiendo la memoria de `a`, como en el capítulo anterior. Al escribir `c.contenido = 10`, se copia, y `a` no se entera: `a.contenido` sigue valiendo 0.

En la segunda, `c` recibe otra asa para la caja de `h`. No hay nada que copiar: `c` y `h` son el mismo objeto, y el visualizador enseña cómo cambia también la `h` del programa principal en el mismo paso. Al volver, `h.contenido` vale 10. Es la única manera, en MATLAB, de que una función cambie algo de fuera sin devolverlo.

### 4 · Iguales o el mismo

```matlab
h1 = CajaH(5);
h2 = CajaH(5);
h3 = h1;
h1 == h2
h1 == h3
isequal(h1, h2)
a = Caja(5);
a == Caja(5)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-valor-handle-4.json","config":{"etiqueta":"== · isequal · identidad","idea":"Con handles, == pregunta si son el mismo objeto; isequal, si tienen el mismo contenido. Una clase de valor no trae == de serie.","titulo":"¿Iguales o el mismo?"}}
```

`h1` y `h2` tienen el mismo contenido, 5, pero son dos cajas distintas, creadas con dos llamadas a `CajaH`. Con handles, `==` pregunta por la **identidad**, si son el mismo objeto: `h1 == h2` da falso, 0, y `h1 == h3` da verdadero, 1. Para comparar el contenido está `isequal`, que da verdadero.

Una clase de valor no trae `==` de serie, porque MATLAB no sabe qué significa que dos objetos tuyos sean iguales. La última línea da un error: *Invalid data type. Argument must be numeric, char, or logical.* MATLAB no encuentra un `==` para la clase `Caja`, prueba el de los números, y ese no sabe qué hacer con una caja. Si lo necesitas, defines un método `eq` en la clase, como `plus` en el capítulo 10.

### 5 · Los handles que ya conocías

```matlab
m = containers.Map(["Ana" "Luis"], [7 9]);
m2 = m;
m2("Eva") = 8;
m.Count
d = dictionary(["Ana" "Luis"], [7 9]);
d2 = d;
d2("Eva") = 8;
numEntries(d)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-valor-handle-5.json","config":{"etiqueta":"containers.Map · dictionary","idea":"Los dos guardan parejas clave-valor. containers.Map es un handle: m2 = m es el mismo mapa. dictionary es un valor: d2 = d es otro diccionario.","titulo":"Dos diccionarios, dos comportamientos"}}
```

MATLAB tiene dos estructuras de datos para parejas clave-valor. La antigua, `containers.Map`, es una clase **handle**: `m2 = m` es el mismo mapa, y la clave que se añade desde `m2` aparece en `m`, que pasa a tener 3 claves. La moderna, `dictionary` (desde R2022b, capítulo 8), es de **valor**: `d2 = d` se comporta como una copia, y `d` se queda con 2.

Los objetos gráficos del capítulo 12 son también handles: una línea, unos ejes o una figura existen una vez, en la pantalla, y cualquier variable que los nombre es un asa para llegar a ellos. Por eso `p.LineWidth = 3` cambia el dibujo sin tener que guardarlo en ningún sitio.

::::{div}
:class: afondo
### 6 · Copiar y borrar un handle

Si un handle no se copia al asignarlo, ¿cómo se hace una copia de verdad? La clase tiene que heredar de `matlab.mixin.Copyable`, que es un handle con un método `copy`:

```matlab
classdef CajaC < matlab.mixin.Copyable
    properties
        contenido = 0
    end
    methods
        function c = CajaC(n)
            if nargin > 0, c.contenido = n; end
        end
    end
end
```

```matlab
a = CajaC(1);
b = copy(a);
b.contenido = 5;
a.contenido
c = a;
delete(a)
isvalid(c)
c.contenido
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/19-valor-handle-6.json","config":{"etiqueta":"a fondo · copy · delete","idea":"copy crea un objeto nuevo con el mismo contenido. delete destruye el objeto: todas sus asas siguen existiendo, pero ya no llevan a ninguna parte.","titulo":"Una copia de verdad y un objeto borrado"}}
```

`copy(a)` crea **otro** objeto, con el mismo contenido: cambiar `b` ya no toca `a`, que sigue con 1. Es una copia superficial: si `contenido` guardara a su vez un handle, la copia y el original compartirían ese handle (ejercicio 7).

`delete(a)` destruye el objeto. No borra la variable: `a` y `c` siguen en el espacio de trabajo, pero el objeto al que apuntaban ya no existe. `isvalid(c)` lo confirma, falso, y leer `c.contenido` da un error: *Invalid or deleted object.* Es lo que pasa con un objeto gráfico cuando se cierra su figura.

Un handle que nadie nombra se destruye solo: MATLAB cuenta las asas, y cuando no queda ninguna, borra el objeto. `delete` sirve para destruirlo antes, aunque queden asas, por ejemplo para cerrar un archivo o una conexión en un momento preciso.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Quién se copia al asignar un objeto:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Objetos que se copian | clases de valor (por defecto) | ninguno | `struct` (inmutable) |
| Objetos compartidos | clases `< handle` | todos | `mutable struct` |
| Copia explícita | `copy` (con `Copyable`) | `copy.copy`, `copy.deepcopy` | `copy`, `deepcopy` |
| Identidad | `==` entre handles | `is` | `===` |
| Igualdad de contenido | `isequal` | `==` (si la clase lo define) | `==` (si se define) |

En Python **todos** los objetos se comportan como handles: `b = a` nunca copia. En Julia, un `struct` normal no se puede cambiar después de crearlo, y un `mutable struct` se comparte como un handle. MATLAB es el único de los tres donde lo normal es copiar, y compartir es la excepción que hay que pedir.
:::

## Conexiones

- Las clases, `classdef` y el primer handle, `Contador`, vienen de *Clases propias*.
- Los objetos gráficos como handles, de *Gráficos*; `dictionary`, de *Celdas y estructuras*.
- La copia al escribir, que hace baratas las clases de valor, del capítulo anterior.

## La grieta

En el capítulo 14, una función anónima `f = @(x) a*x` se guardaba el valor de `a` en el momento de crearla: si luego cambiaba `a`, `f` seguía usando el viejo. Es la semántica de valor otra vez. Pero, ¿qué pasa si lo que guarda es un handle? ¿Y dónde viven exactamente las variables de una función anónima, las de una función anidada o las de un script? Es el capítulo siguiente: *Funciones anónimas y ámbitos*.

## Ejercicios

1. **Dos asas.** `p = CajaH(2); q = p; q.meter(3);`. ¿Cuánto vale `p.contenido`?

2. **Dos cajas.** `p = Caja(2); q = p; q = q.meter(3);`. ¿Cuánto vale `p.contenido`? ¿Y `q.contenido`?

3. **El error típico.** Alguien escribe `a = Caja(0); a.meter(5); a.meter(5);` y espera que `a.contenido` valga 10. ¿Cuánto vale? ¿Dónde ha ido cada 5?

4. **Vaciar.** Escribe una función `vacia(c)` que ponga el contenido a 0. ¿Funciona con una `CajaH`? ¿Y con una `Caja`? ¿Cómo la cambiarías para que funcione con la `Caja`?

5. **Un bucle sobre cajas.** `cajas = [CajaH(1) CajaH(2)]; for c = cajas, c.meter(10); end`. ¿Qué da `[cajas.contenido]`? ¿Y si las cajas fueran de la clase `Caja`?

6. **¿Valor o handle?** Para cada caso, ¿qué tipo de clase elegirías? Un punto del plano; la cuenta del banco que varias partes del programa tienen que ver cambiar; una fecha; la conexión a una base de datos.

::::{div}
:class: afondo
7. **Copia superficial.** `a = CajaC(CajaH(1)); b = copy(a); b.contenido.meter(5);`. ¿Cuánto vale `a.contenido.contenido`? ¿Por qué?

8. **Un mapa que cambia dentro de una función.** La función `agrega(m)` hace `m("Eva") = 8` y no devuelve nada. ¿Aparece la clave fuera si `m` es un `containers.Map`? ¿Y si es un `dictionary`?
::::

## Solucionario

1. 5. `q = p` es otra asa para la misma caja, y `q.meter(3)` la cambia en su sitio.

2. `p.contenido` vale 2 y `q.contenido`, 5. `q = p` se comporta como una copia, y el `meter` de la `Caja` devuelve una caja nueva que se guarda en `q`.

3. Vale 0. Cada `a.meter(5);` devuelve una caja con 5 dentro, que va a `ans` y se pierde con la línea siguiente. Hay que escribir `a = a.meter(5);` las dos veces.

4. Con la `CajaH` funciona: `c` es otra asa para la caja de fuera. Con la `Caja`, no: `c` es una copia. Para que funcione hay que devolverla, `function c = vacia(c)`, y llamarla como `a = vacia(a)`.

5. `[11 12]`: en cada vuelta, `c` es otra asa para una de las cajas del vector, y `meter` la cambia en su sitio. Con la clase `Caja`, `c` sería una copia en cada vuelta, el `meter` devolvería una caja que no se guarda, y el vector seguiría con `[1 2]`.

6. Un punto y una fecha son datos: clase de valor. La cuenta compartida y la conexión tienen identidad, deben existir una sola vez y verse cambiar desde varios sitios: handle.

::::{div}
:class: afondo
7. 6. `copy` copia el objeto de fuera, pero su propiedad `contenido` guarda un handle, y lo que se copia es el asa, no la `CajaH`. Así que `a` y `b` comparten la caja de dentro, y el `meter` de `b` se ve desde `a`. Para una copia completa, la clase tendría que redefinir `copyElement` y copiar también lo que guarda.

8. Con un `containers.Map`, sí: la `m` de dentro es otra asa para el mismo mapa. Con un `dictionary`, no: dentro hay una copia, y el cambio se pierde al terminar la función. Habría que devolverlo, `function m = agrega(m)`, y llamar `d = agrega(d)`.
::::
