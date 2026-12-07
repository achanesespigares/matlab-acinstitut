---
title: Scripts y funciones
subtitle: Dar nombre a un trozo de programa
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

En un libro de cocina, la receta de la lasaña no explica otra vez cómo se hace la bechamel. Dice «prepara una bechamel», y la bechamel tiene su propia página. Quien cocina le da leche, harina y mantequilla, y recibe la salsa. Lo que pasa dentro de ese cazo no toca la bandeja de la lasaña.

## La pregunta

¿Cómo se guarda un trozo de programa con un nombre, para usarlo una y otra vez con datos distintos? ¿Y por qué lo que pasa dentro de ese trozo no estropea las variables de fuera?

## La idea

MATLAB guarda los programas en archivos `.m`, y hay dos clases:

- Un **script** es una lista de líneas, sin más. Ejecutarlo es como escribirlas una a una en la ventana de comandos: usa las variables del espacio de trabajo y deja allí las suyas. Todos los programas de los capítulos anteriores eran scripts.
- Una **función** empieza con una línea que dice cómo se llama, qué recibe y qué devuelve: `function m = media(v)`. Se la **llama** por su nombre con unos datos, `media(notas)`, y devuelve un resultado.

La diferencia está en la memoria. Un script trabaja en el espacio de trabajo de quien lo ejecuta. Una función tiene **el suyo**, que nace vacío cuando se la llama y desaparece cuando termina.

:::{important} Cada llamada, su propio espacio de trabajo
Al llamar a una función, MATLAB le abre un espacio de trabajo nuevo y copia en él los **argumentos**. La función hace sus cálculos con sus propias variables. Cuando termina, de todo eso solo vuelve lo que la función **devuelve**. Los visualizadores de este capítulo enseñan la llamada como una caja aparte, debajo del programa principal, mientras dura.
:::

## Construcción

### 1 · Tu primera función

:::{tip} Predice
El programa calcula la media de cuatro notas con una función. Cuando termine, ¿qué variables habrá en el espacio de trabajo: solo `notas` y `m`, o también `v` y `total`?
:::

```matlab
notas = [7 5 9 8];
m = media(notas)

function m = media(v)
    total = sum(v);
    m = total / numel(v);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-funciones-1.json","config":{"etiqueta":"function · llamada · devuelve","idea":"La línea 2 llama a media y se queda esperando. La función trabaja en su propia caja, con v y total. Al llegar a su end, devuelve m, y la caja desaparece.","titulo":"Una función con nombre"}}
```

Solo quedan `notas` y `m`. La primera línea de la función es su **cabecera**, y se lee de derecha a izquierda: la función `media` recibe un valor, al que llama `v`, y devuelve lo que valga `m` cuando termine. Al llamarla con `media(notas)`, `v` recibe una copia de `[7 5 9 8]`. Dentro, `total` vale 29 y `m` vale 7,25. Al llegar al `end`, la función devuelve `m` y su espacio de trabajo desaparece, con `v` y `total` dentro.

Los nombres de dentro no tienen que coincidir con los de fuera. La función no sabe que el vector se llama `notas` en el programa principal: para ella es `v`. Y el `m` de dentro y el `m` de fuera son dos variables distintas, aunque se llamen igual. El `m = media(notas)` de la línea 2 guarda en el `m` de fuera lo que devuelve la función.

Una función se puede escribir en dos sitios:

- **Al final de un script**, como aquí. Es una **función local**: solo la puede usar ese archivo. Cada función local se cierra con su `end`, y el script tiene que tener al menos una línea fuera de las funciones. Esto se puede hacer desde la versión R2016b de MATLAB. Hasta la R2023b, las funciones locales tenían que ir al final del archivo; desde la R2024a pueden ir en cualquier sitio, pero en este libro irán siempre al final.
- **En su propio archivo**, `media.m`, que empieza por la cabecera. Así la puede usar cualquier programa. MATLAB encuentra la función por el nombre del **archivo**, no por el de la cabecera, así que conviene que los dos coincidan. El capítulo *Proyectos, paquetes y la ruta* explica dónde busca MATLAB esos archivos.

### 2 · Lo que pasa dentro se queda dentro

:::{tip} Predice
El programa principal tiene una variable `total` que vale 100, y la función usa otra que se llama igual. Después de la llamada, ¿cuánto vale el `total` del programa principal: 100 o 6?
:::

```matlab
total = 100;
d = duplica(3)
total

function r = duplica(x)
    total = 2 * x;
    r = total;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-funciones-2.json","config":{"etiqueta":"ámbito · variables locales","idea":"Hay dos variables total: la del programa principal, que vale 100, y la de la función, que vale 6. Viven en espacios de trabajo distintos y nunca se tocan.","titulo":"Dos total que no se conocen"}}
```

Vale **100**. El `total` de la función es una variable **local**: nace en la llamada, vale 6 y desaparece con ella. El del programa principal no se entera de nada. En el visualizador se ven a la vez, cada uno en su caja.

Esto es lo que hace útiles a las funciones. Puedes usar `duplica` sin saber qué nombres usa por dentro, y escribirla sin miedo a estropear las variables de quien la llame. La función solo se comunica con el exterior por sus argumentos, que entran, y sus salidas, que salen.

### 3 · Varias salidas

Una función puede devolver varios resultados. En la cabecera, las salidas van entre corchetes:

```matlab
temps = [14 19 11 23 17];
[alto, bajo] = extremos(temps)
solo = extremos(temps)

function [alto, bajo] = extremos(v)
    alto = max(v);
    bajo = min(v);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-funciones-3.json","config":{"etiqueta":"[a, b] = f(x) · nargout","idea":"Con dos nombres entre corchetes, la función devuelve sus dos salidas. Con uno solo, devuelve solo la primera: la segunda se calcula, pero se pierde.","titulo":"Lo más alto y lo más bajo"}}
```

`[alto, bajo] = extremos(temps)` recoge las dos salidas: 23 y 11. `solo = extremos(temps)` pide **una**, así que recibe la primera, el 23, y el 11 se pierde. Dentro de la función, `nargout` dice cuántas salidas se han pedido en cada llamada: 2 en la primera, 1 en la segunda. El visualizador lo cuenta al devolver.

Muchas funciones de MATLAB trabajan así. `max` devuelve el valor más alto y, si se le pide una segunda salida, su posición: `[valor, donde] = max(temps)` da `23` y `4`. Para quedarse solo con la segunda, la primera se tira con una tilde: `[~, donde] = max(temps)`.

### 4 · Decidir dentro de una función: return

Dentro de una función caben todas las estructuras de control del capítulo anterior. Y una más: `return`, que termina la función en ese momento.

:::{tip} Predice
Con un 9,5, ¿llega la función al segundo `if`?
:::

```matlab
texto = califica(9.5)
texto = califica(4)

function t = califica(n)
    if n >= 9
        t = 'excelente';
        return
    end
    if n >= 5
        t = 'aprobado';
    else
        t = 'suspenso';
    end
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-funciones-4.json","config":{"etiqueta":"if dentro · return","idea":"Con 9,5, el primer if se cumple, t vale 'excelente' y return termina la función: el segundo if ni se mira. Con 4, la función llega hasta su end.","titulo":"Salir por la puerta de atrás"}}
```

No llega. Con 9,5, `t` vale `'excelente'` y `return` termina la función allí mismo: el segundo `if` ni se mira. Con un 4, la función hace el camino largo, por los dos `if`, y sale por su `end` con `t` valiendo `'suspenso'`.

En MATLAB, `return` no lleva ningún valor detrás. Lo que la función devuelve es siempre lo que valgan sus salidas en el momento de terminar, por el `end` o por un `return`. Por eso, antes de salir, cada salida que se haya pedido tiene que tener un valor. Si no, la llamada termina con un error.

### 5 · Los argumentos llegan copiados

:::{tip} Predice
La función suma 1 a cada casilla de `v`. Después de llamarla con `notas`, ¿cuánto vale `notas`: `[4 6 8]` o `[5 7 9]`?
:::

```matlab
notas = [4 6 8];
nuevas = sube(notas)
notas

function v = sube(v)
    v = v + 1;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-funciones-5.json","config":{"etiqueta":"argumentos · copia","idea":"La función cambia su v, que es una copia de notas. Al terminar, devuelve la copia cambiada, que va a nuevas. notas sigue igual.","titulo":"Cambiar la copia"}}
```

`notas` sigue valiendo `[4 6 8]`. La función recibe en `v` una **copia** de `notas`, cambia la copia y la devuelve. El resultado va a `nuevas`, que vale `[5 7 9]`. Si quisieras cambiar `notas`, tendrías que escribir `notas = sube(notas)`: es la forma de MATLAB de modificar una variable con una función, devolverla y guardarla encima.

Copiar un vector enorme en cada llamada sería lento, y MATLAB no lo hace: la copia solo se hace de verdad si la función cambia el argumento. Lo verás en el capítulo *Copia al escribir*. Lo que importa ahora es que, para ti, cada argumento se comporta como una copia.

Si una función se llama con menos argumentos de los que espera, MATLAB no se queja al llamarla, sino al **usar** el que falta. Con una `duplica` sin argumento, el error llegaría en la línea `total = 2 * x`: `Not enough input arguments.`

::::{div}
:class: afondo
### 6 · Validar los argumentos: el bloque arguments

Una función puede declarar, al principio, cómo tienen que ser sus argumentos: su tamaño, su clase, las condiciones que deben cumplir y un valor por defecto para los que no se le pasen. Es el bloque `arguments`, que existe desde la versión R2019b.

```matlab
a = area(3, 2)
b = area(4)
c = area(-1, 2)

function A = area(base, altura)
    arguments
        base (1,1) double {mustBePositive}
        altura (1,1) double {mustBePositive} = base
    end
    A = base * altura;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/05-scripts-funciones-6.json","config":{"etiqueta":"a fondo · arguments","idea":"area(4) no pasa la altura, así que vale lo mismo que la base: un cuadrado. area(-1, 2) no llega a entrar en la función: el bloque arguments la para en la puerta.","titulo":"Comprobar en la puerta"}}
```

Cada línea del bloque describe un argumento. `(1,1)` exige que sea un solo número, `double` su clase, y `{mustBePositive}` que sea mayor que cero. El `= base` de la altura es su **valor por defecto**: si la llamada no la pasa, vale lo mismo que la base. Por eso `area(4)` da `16`, el área de un cuadrado. En el visualizador, al entrar en esa llamada, `altura` ya vale 4: el valor por defecto se pone antes de la primera línea del cuerpo.

La tercera llamada no llega a entrar en la función. El bloque `arguments` comprueba los argumentos antes de ejecutar nada, ve que −1 no es positivo y da un error que dice cuál falla. Sin el bloque, la función calcularía tan tranquila un área de −2.

Antes de la R2019b, estas comprobaciones se escribían a mano, con `if` al principio de la función, y los valores por defecto con `nargin`, que dice cuántos argumentos ha recibido la llamada: `if nargin < 2, altura = base; end`. Lo verás en mucho código de MATLAB. Y una función puede llevar, justo debajo de la cabecera, unas líneas de comentario: son su **ayuda**, la que escribe `help area`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Definir y llamar a una función:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Definir | `function m = media(v) … end` | `def media(v): … return m` | `function media(v) … return m end` |
| Varias salidas | `function [a, b] = f(x)` | `return a, b` | `return a, b` |
| Recogerlas | `[a, b] = f(x)` | `a, b = f(x)` | `a, b = f(x)` |
| Valor por defecto | bloque `arguments` o `nargin` | `def f(a, b=1):` | `f(a, b=1)` |
| Si la función cambia un vector recibido | cambia su copia | cambia el de fuera | cambia el de fuera |

La última fila es la gran diferencia. En Python y en Julia, una función que recibe una lista o un vector trabaja con **el mismo**, y si lo modifica por dentro, el cambio se ve fuera. En MATLAB, cada argumento se comporta como una copia: para cambiar una variable con una función, se devuelve y se guarda encima.
:::

## Conexiones

- Las funciones de MATLAB que has usado hasta ahora, `sum`, `max` o `numel`, son funciones como las tuyas: reciben argumentos y devuelven salidas. Algunas, como `max`, devuelven más si se les pide.
- Las funciones anónimas, de una sola línea, como `f = @(x) x.^2`, y las reglas de qué variables ve cada función, llegan en el capítulo *Funciones anónimas y ámbitos*.
- Por qué copiar un argumento no cuesta nada hasta que se cambia es el tema de *Copia al escribir*. Y en *Valor frente a handle* verás los objetos que sí se comparten.
- Comprobar que una función hace lo que debe, con pruebas automáticas, es el capítulo *Errores y pruebas*.

## La grieta

Con funciones, los programas ya se pueden ordenar en piezas con nombre. Pero todas las piezas trabajan con números: vectores de notas, temperaturas, áreas. ¿Y si el dato es un nombre, una frase o el contenido de un archivo de texto? Ya has visto textos entre comillas simples, como `'excelente'`, pero MATLAB tiene dos formas de guardar texto, y no se comportan igual. Es el comienzo de la parte II, *Texto char y string*.

## Ejercicios

1. **De Celsius a Fahrenheit.** Escribe una función `f = fahrenheit(c)` que pase de grados Celsius a Fahrenheit con F = 9/5 · C + 32. Comprueba que `fahrenheit(100)` da 212 y `fahrenheit(37)` da 98,6.

2. **Traza a mano.** ¿Qué escribe este programa?

   ```matlab
   x = 5;
   y = triple(x)
   x

   function x = triple(x)
       x = 3 * x;
   end
   ```

3. **Suma y producto.** Escribe una función con dos salidas, `[s, p] = sumaprod(v)`, que devuelva la suma y el producto de un vector. ¿Qué da `[s, p] = sumaprod([2 3 4])`? ¿Y `s = sumaprod([2 3 4])`?

4. **¿Es par?** Escribe una función `r = espar(n)` que devuelva 1 si `n` es par y 0 si no. ¿De qué clase es el resultado si escribes `r = mod(n, 2) == 0`?

5. **Las variables que quedan.** Después de ejecutar el programa de la sección 3, ¿qué variables hay en el espacio de trabajo? ¿Dónde estaba la `v` de la función?

6. **El error a tiempo.** ¿Qué pasa al escribir `m = media()`, con la función de la sección 1? ¿En qué línea se detiene MATLAB?

::::{div}
:class: afondo
7. **Un saludo por defecto.** Escribe una función `saludo(nombre)` que escriba `Hola, ` y el nombre con `fprintf`. Si se llama sin argumento, `saludo()`, debe saludar a `mundo`. Hazlo dos veces: con `nargin` y con un bloque `arguments`.

8. **La puerta cerrada.** ¿Qué hace `area(2, 0)`, con la función de la sección 6? ¿Y `area([1 2])`?
::::

## Solucionario

1. Por ejemplo:

   ```matlab
   function f = fahrenheit(c)
       f = 9/5 * c + 32;
   end
   ```

   `fahrenheit(100)` da `212` y `fahrenheit(37)` da `98.6000`.

2. Escribe `y = 15` y después `x = 5`. La `x` de la función es una copia: la función la triplica y la devuelve, y el resultado va a `y`. La `x` del programa principal no cambia.

3. Con `s = sum(v);` y `p = prod(v);` dentro de la función, `[s, p] = sumaprod([2 3 4])` da `s = 9` y `p = 24`. `s = sumaprod([2 3 4])` pide una sola salida y da solo `s = 9`.

4. Por ejemplo, `r = mod(n, 2) == 0;`. El resultado es de clase `logical`: `espar(7)` da `0` y `espar(8)` da `1`.

5. `temps`, `alto`, `bajo` y `solo`. La `v` vivía en el espacio de trabajo de cada llamada a `extremos`, y desapareció con ella.

6. MATLAB entra en la función sin quejarse, y se detiene en la línea `total = sum(v);`, la primera que usa `v`, con el error `Not enough input arguments.`

::::{div}
:class: afondo
7. Con `nargin`:

   ```matlab
   function saludo(nombre)
       if nargin < 1
           nombre = 'mundo';
       end
       fprintf('Hola, %s\n', nombre)
   end
   ```

   Con `arguments`, el bloque `arguments`, `nombre = 'mundo'`, `end` sustituye al `if`. Las dos escriben `Hola, mundo` con `saludo()` y `Hola, Ana` con `saludo('Ana')`. La función no tiene salidas, así que su cabecera no lleva `=`.

8. `area(2, 0)` da un error: el 0 no es positivo, y el bloque `arguments` lo dice del argumento en la posición 2. `area([1 2])` también da error, porque la base tiene que ser un solo número, de tamaño 1×1.
::::
