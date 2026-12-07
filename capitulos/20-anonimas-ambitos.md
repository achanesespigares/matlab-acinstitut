---
title: Funciones anónimas y ámbitos
subtitle: Qué se guarda una función al nacer, y dónde vive cada variable
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En el capítulo 14 apareció un detalle que parecía menor. Con `a = 2; f = @(x) a*x`, cambiar después `a` a 5 no cambiaba `f`: `f(3)` seguía dando 6. La función anónima se había quedado con el 2.

Y en el capítulo 5, cada función tenía su propio espacio de trabajo: las variables de dentro no se veían fuera, y las de fuera no se veían dentro. Son dos caras de la misma pregunta: dónde vive cada variable, y quién puede verla.

## La pregunta

¿Qué guarda exactamente una función anónima cuando se crea? ¿Qué variables ve una función, y cuáles no? ¿Hay maneras de que una variable sobreviva entre dos llamadas, o de que dos funciones compartan una?

## La idea

Cada función, al ejecutarse, tiene su **ámbito**: un espacio de trabajo propio, con sus argumentos y sus variables. Nace con la llamada y desaparece al terminar. Un script, en cambio, no tiene ámbito propio: usa el de quien lo ejecuta.

Una **función anónima** es una función de una sola expresión que se crea en mitad del código, con `@(x) …`. Si la expresión usa una variable de fuera, como `a`, MATLAB guarda **una copia de su valor** en ese momento, junto con la función. Es una foto: lo que pase después con `a` no la toca.

:::{important} Una función anónima es una fórmula con una foto pegada
`f = @(x) a*x` guarda dos cosas: la fórmula, `a*x`, y el valor de `a` al crearla. Es la semántica de valor de los capítulos anteriores, aplicada a las funciones. Si quieres que `f` use otro `a`, crea `f` otra vez, o pasa `a` como argumento: `f = @(x, a) a*x`.
:::

## Construcción

### 1 · La foto de una función anónima

:::{tip} Predice
Después de `a = 5`, ¿qué dará `f(3)`? ¿Y `g(3)`, creada después del cambio?
:::

```matlab
a = 2;
f = @(x) a * x;
f(3)
a = 5;
f(3)
g = @(x) a * x;
g(3)
s = functions(f);
w = s.workspace{1}
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonimas-ambitos-1.json","config":{"etiqueta":"función anónima · valor capturado","idea":"f se crea cuando a vale 2, y se queda con ese 2. g se crea cuando a vale 5. Las dos tienen la misma fórmula y dan cosas distintas. functions enseña lo que guarda f por dentro.","titulo":"Una fórmula con una foto"}}
```

`f` se crea cuando `a` vale 2, y guarda ese 2. Por eso `f(3)` da 6 antes y después de `a = 5`. `g` tiene exactamente la misma fórmula, pero se crea cuando `a` ya vale 5: `g(3)` da 15.

La foto no se ve al escribir `f`: MATLAB enseña solo la fórmula, `@(x)a*x`. Para verla está `functions`, que devuelve una estructura con lo que guarda la función por dentro. Su campo `workspace` tiene las variables capturadas: `w` es una estructura con un solo campo, `a: 2`.

### 2 · Funciones que reciben funciones

```matlab
cuadrado = @(x) x.^2;
aplica = @(g, v) g(v);
aplica(cuadrado, [1 2 3])
aplica(@sqrt, [4 9])
b = 7;
r = fzero(@(x) x.^2 - b, 2)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonimas-ambitos-2.json","config":{"etiqueta":"funciones como argumentos","idea":"Una función es un valor más: se guarda en una variable y se pasa a otra función. aplica recibe una función g y un vector, y llama a g con el vector. fzero recibe la función cuya raíz busca.","titulo":"Pasar una función como si fuera un número"}}
```

En MATLAB, una función es un valor como otro cualquiera, de la clase `function_handle`. Se guarda en una variable y se pasa a otra función. `aplica` recibe una función `g` y un vector, y llama a `g` con él: con `cuadrado` da `[1 4 9]`, y con `@sqrt` (el handle de una función con nombre, que se escribe con `@` delante), `[2 3]`.

Es lo que hacía `fzero` en el capítulo 14: recibe la función cuya raíz busca. La función anónima de la última línea se queda con `b = 7`, y `fzero` encuentra 2.6458, la raíz cuadrada de 7. Así se pasan **parámetros** a una función que otra va a llamar: dentro de la foto.

### 3 · Cada función, su espacio

```matlab
tasa = 0.21;
p = conIva(100)
q = conIvaMal(100)

function y = conIva(x)
    tasa = 0.10;
    y = x * (1 + tasa);
end

function y = conIvaMal(x)
    y = x * (1 + tasa);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonimas-ambitos-3.json","config":{"etiqueta":"ámbitos · variables locales","idea":"conIva tiene su propia tasa, que no es la de fuera: crearla no cambia la del programa principal. conIvaMal intenta usar la tasa de fuera, y no puede verla: cada función solo ve sus argumentos y sus variables.","titulo":"Dos tasas que no se tocan"}}
```

Dentro de `conIva`, `tasa = 0.10` crea una variable **local**, en el espacio de trabajo de la llamada. La `tasa` del programa principal sigue valiendo 0.21: son dos variables distintas que se llaman igual. `p` vale 110.

`conIvaMal` no crea ninguna `tasa`, y espera usar la de fuera. No puede: una función solo ve sus argumentos y lo que crea ella misma. MATLAB se detiene con un error: *Unrecognized function or variable 'tasa'.* La solución es pasar la tasa como argumento, `conIvaMal(100, tasa)`, o crear dentro una función anónima que se la lleve en su foto.

### 4 · Variables que sobreviven: persistent

:::{tip} Predice
`visitas` se llama tres veces. ¿Qué devuelve cada una?
:::

```matlab
visitas()
visitas()
n = visitas()

function n = visitas()
    persistent k
    if isempty(k)
        k = 0;
    end
    k = k + 1;
    n = k;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonimas-ambitos-4.json","config":{"etiqueta":"persistent","idea":"Las variables de una función desaparecen al terminar la llamada, salvo las persistent: k se queda guardada con la función, y la llamada siguiente la encuentra como la dejó la anterior.","titulo":"Una función que cuenta sus visitas"}}
```

Normalmente, todo lo de una llamada desaparece al terminar. Una variable **persistente** es la excepción: `persistent k` la guarda con la función, entre una llamada y la siguiente. La primera vez nace vacía, `[]`, y el `if isempty(k)` la pone a 0. Las siguientes, `k` recupera el valor que dejó la llamada anterior.

Así, las tres llamadas devuelven 1, 2 y 3. La variable `k` no se ve desde fuera, ni desde ninguna otra función: es de `visitas`, y solo de ella. Se pierde al cerrar MATLAB. Y un detalle comprobado: con una función local de un script, como esta, `clear visitas` no la reinicia, y una cuarta llamada da 4.

### 5 · Un handle dentro de la foto

```matlab
h = CajaH(1);
f = @() h.contenido;
f()
h.contenido = 7;
f()
a = Caja(1);
g = @() a.contenido;
a.contenido = 7;
g()
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/20-anonimas-ambitos-5.json","config":{"etiqueta":"captura de un handle","idea":"La foto de f guarda h, que es un handle: una asa para la caja, no la caja. Cuando la caja cambia, f lo ve. La foto de g guarda a, un valor: la caja tal como estaba.","titulo":"La foto de un handle"}}
```

Esta es la respuesta a la grieta del capítulo anterior. La foto de `f` guarda `h`, igual que guardaría un número. Pero `h` es un **handle** (con las clases `CajaH` y `Caja` del capítulo 19): lo que se fotografía es el asa, no la caja. Cuando la caja cambia, `f` llega a ella por la misma asa y ve el cambio: la segunda llamada da 7.

Con la `Caja` de valor, la foto guarda la caja entera, tal como estaba. Cambiar `a` después no la toca, y `g()` sigue dando 1. La regla es siempre la misma, la foto se queda con lo que vale la variable; lo que cambia es qué vale una variable handle.

::::{div}
:class: afondo
### 6 · Funciones anidadas: un ámbito compartido

Hay un tipo de función que sí comparte variables con otra: la **función anidada**, escrita *dentro* de otra función, antes de su `end`. Ve y cambia las variables de la función que la contiene. Y si se devuelve un handle a ella, se lleva ese ámbito consigo, vivo, no en foto:

```matlab
c = nuevoContador();
c()
c()
d = nuevoContador();
d()

function f = nuevoContador()
    n = 0;
    f = @siguiente;
    function r = siguiente()
        n = n + 1;
        r = n;
    end
end
```

Este programa no lleva visualizador: el generador de trazas del libro no sabe entrar en funciones anidadas. Lo que da MATLAB está en la comprobación del capítulo: `c()` devuelve 1 y después 2, y `d()`, 1.

Cada llamada a `nuevoContador` crea un ámbito nuevo, con su `n = 0`, y devuelve un handle a la función `siguiente` de **ese** ámbito. `c` y `d` son dos contadores independientes, cada uno con su `n`. A diferencia de una función anónima, `siguiente` no guarda una foto de `n`: cada llamada lo cambia, y la siguiente ve el cambio. Es lo que en otros lenguajes se llama una ***closure***.

Queda una última forma de compartir: las variables `global`, que se ven desde cualquier función que las declare. Funcionan, pero cualquier parte del programa puede cambiarlas sin avisar, y los errores que provocan son difíciles de encontrar. Casi siempre es mejor pasar los datos como argumentos, o guardarlos en un objeto handle.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
`a = 2`, una función que usa `a`, y luego `a = 5`:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Función anónima | `f = @(x) a*x` | `f = lambda x: a*x` | `f = x -> a*x` |
| `f(3)` tras `a = 5` | **6**: guarda el valor | **15**: guarda la variable | **15**: guarda la variable |
| Fijar el valor | (ya lo fija) | `lambda x, a=a: a*x` | `let a = a; x -> a*x end` |
| Funciones creadas en un bucle | cada una, su valor | todas ven el último | cada vuelta, su variable |
| Variable que sobrevive | `persistent` | atributo o *closure* | *closure* o `const Ref` |

Comprobado aquí con Python 3 y Julia: en los dos, `f(3)` da 15. Python lee `a` cuando se **llama** a la función, no cuando se crea; por eso tres `lambda: i` creadas en un bucle dan las tres el último `i`. MATLAB es, otra vez, el de la semántica de valor.
:::

## Conexiones

- Las funciones anónimas, `fzero` y el primer `a = 2` vienen de *Ecuaciones y optimización*.
- Los espacios de trabajo de las funciones, de *Scripts y funciones*.
- Las clases `Caja` y `CajaH`, del capítulo anterior.

## La grieta

`f = @(x) a*x` guardaba exactamente el 2 que valía `a`. Pero, ¿qué es exactamente un 2 para MATLAB? En el capítulo 1, 0.1 + 0.2 no daba 0.3, y en el 17, la suma en bucle y `sum` no coincidían en la octava cifra. ¿Cómo se guarda un número decimal en 8 bytes? ¿Por qué `int8(200)` da 127? ¿Cuándo conviene un `single`, un `int32` o un `double`? Es el último capítulo de la parte IV: *Precisión y tipos numéricos*.

## Ejercicios

1. **La foto.** `k = 3; f = @(x) x + k; k = 10;`. ¿Qué da `f(1)`?

2. **El área.** Escribe una función anónima `area` que calcule el área de un círculo de radio `r`, y que funcione con un vector de radios. ¿Qué da `area([1 2])`?

3. **¿Qué falla?** Un script define `g = 9.81;` y luego llama a una función local `caida(t)` que calcula `0.5 * g * t^2`. Da un error. ¿Por qué? Arréglalo de dos maneras.

4. **Una celda de funciones.** ¿Qué da `cellfun(@(g) g(0), {@sin, @cos, @(x) x.^2})`?

5. **Una foto de una función.** `f = @(x) x.^2; g = @(x) f(x) + 1; f = @(x) 0;`. ¿Qué da `g(3)`?

6. **Del texto a la función.** `a = 2; f = @(x) a*x; h = str2func(func2str(f));`. ¿Qué pasa con `h(3)`? ¿Por qué?

::::{div}
:class: afondo
7. **Dos contadores.** Con `nuevoContador` de la sección 6: `c = nuevoContador(); d = nuevoContador(); c(); c(); d();`. ¿Qué devuelven `c()` y `d()` en la llamada siguiente?

8. **Lo que pesa una foto.** `datos = rand(1, 1e7); f = @(x) x + datos(1); clear datos`. ¿Se libera la memoria de `datos`? ¿Y con `g = @(x) x + 1`?
::::

## Solucionario

1. 4. `f` se queda con el `k` que había al crearla, 3. El 10 llega tarde.

2. `area = @(r) pi * r.^2`, con el punto para que funcione con vectores: `area([1 2])` da `[3.1416 12.5664]`.

3. La función tiene su propio espacio de trabajo y no ve la `g` del script: el error es *Unrecognized function or variable 'g'.* Se arregla pasando `g` como argumento, `caida(t, g)`, o con una función anónima que se la lleve en su foto: `caida = @(t) 0.5 * g * t.^2`, creada después de `g = 9.81`.

4. `[0 1 0]`: sin(0), cos(0) y 0².

5. 10. `g` se crea cuando `f` es `x.^2`, y su foto guarda **esa** `f`. Cambiar `f` después no cambia la que lleva `g`.

6. Da un error: *Unrecognized function or variable 'a'.* `func2str` devuelve solo el texto de la fórmula, `@(x)a*x`, sin la foto. `str2func` crea una función nueva con ese texto, y su foto está vacía: no tiene ningún `a`.

::::{div}
:class: afondo
7. `c()` devuelve 3 y `d()`, 2. Cada contador tiene su propio `n`: `c` iba por 2 y `d` por 1.

8. No: la foto de `f` guarda una copia de `datos` entera, 80 MB, aunque solo use `datos(1)`. La memoria se queda mientras exista `f`. `g` no usa `datos`, así que no guarda nada: MATLAB solo captura las variables que aparecen en la expresión. Si solo hace falta un número, mejor sacarlo antes: `d1 = datos(1); f = @(x) x + d1`.
::::
