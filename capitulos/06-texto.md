---
title: Texto char y string
subtitle: Dos formas de guardar palabras
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Una palabra se puede guardar de dos maneras. Como las fichas del Scrabble, una letra en cada ficha, puestas en fila: se puede quitar una, cambiarla o leerlas al revés. O como una etiqueta escrita de una vez: el texto entero es una sola cosa, que se pega, se compara o se cambia por otra.

## La pregunta

¿Cómo guarda MATLAB un nombre o una frase? ¿Y por qué hay dos clases de texto, que se escriben casi igual y no se comportan igual?

## La idea

MATLAB tiene dos clases para el texto:

- Un **`char`** se escribe entre comillas simples, `'Lucía'`, y es un **vector de caracteres**: una fila con una casilla por letra. Todo lo que sabes de los vectores vale para él. `numel` cuenta las letras, `nombre(1)` es la primera, y `[a b]` junta dos textos.
- Un **`string`** se escribe entre comillas dobles, `"Lucía"`, y guarda el texto entero como **un solo elemento**: es de 1×1, tenga las letras que tenga. Se juntan con `+`, se comparan con `==` y se agrupan en vectores de textos, `["lunes" "martes"]`, una casilla por palabra.

El `char` es el original, el de toda la vida, y lo usa la mayoría de las funciones antiguas. El `string` llegó en la versión R2016b, y desde la R2017a se puede escribir con comillas dobles. Las funciones de texto de MATLAB aceptan las dos clases, y las nuevas trabajan sobre todo con `string`.

:::{important} Mira el tamaño
`'sol'` es de 1×3, y `"sol"` es de 1×1. Esa es toda la diferencia, y de ella salen las demás. Con un `char`, las operaciones van **letra a letra**, como con cualquier vector. Con un `string`, van **texto a texto**. Los visualizadores enseñan un `char` como una fila de casillas, una por carácter, y un `string` como una sola caja.
:::

## Construcción

### 1 · Un char es una fila de letras

:::{tip} Predice
`nombre` es `'Lucía'`. ¿Qué da `nombre(end:-1:1)`? ¿Y `double(nombre)`?
:::

```matlab
nombre = 'Lucía';
n = numel(nombre)
inicial = nombre(1)
al_reves = nombre(end:-1:1)
codigos = double(nombre)
nombre(1) = 'l'
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-1.json","config":{"etiqueta":"char · casillas · códigos","idea":"Un char es un vector: cada carácter tiene su casilla, con su número. Se lee, se recorre al revés y se cambia como cualquier vector. Por dentro, cada carácter es un número, su código.","titulo":"Lucía, letra a letra"}}
```

`nombre` tiene **5** casillas, una por letra, también la `í` con tilde. `nombre(1)` es `'L'`, otro `char`, de 1×1. `nombre(end:-1:1)` recorre las casillas del final al principio y da `'aícuL'`: es el mismo índice que usabas con los vectores de números.

`double(nombre)` enseña lo que hay por dentro. Cada carácter se guarda como un número, su **código**: la `L` es el 76, la `u` el 117 y la `í` el 237. Son los códigos de Unicode, la tabla que comparten casi todos los ordenadores del mundo. Y como un `char` es un vector, se puede cambiar una sola casilla: `nombre(1) = 'l'` deja `'lucía'`.

### 2 · Juntar y comparar char

:::{tip} Predice
¿Qué da `'sol' == 'sal'`? ¿Y `'sol' == 'luna'`?
:::

```matlab
a = 'sol';
b = 'luna';
juntos = [a ' y ' b]
iguales = strcmp(a, b)
letra = a == 'sal'
a == b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-2.json","config":{"etiqueta":"[a b] · strcmp · == letra a letra","idea":"Los corchetes juntan dos char en uno más largo. strcmp compara los textos enteros. == compara letra a letra, como con los vectores, y por eso falla con textos de largos distintos.","titulo":"Comparar letra a letra"}}
```

Los corchetes juntan los tres trozos en un `char` de 1×10, `'sol y luna'`: el espacio también es un carácter, y ocupa su casilla. `strcmp(a, b)` compara los textos **enteros** y da un solo `logical`, 0, porque no son iguales.

`a == 'sal'` hace otra cosa: compara **letra a letra**, como `notas >= 5` comparaba número a número, y da `[1 0 1]`. La primera y la tercera letras coinciden; la del medio, no. Por eso `a == b` es un error: `'sol'` tiene 3 casillas y `'luna'` tiene 4, y MATLAB no sabe emparejarlas. El mensaje, *Arrays have incompatible sizes for this operation.*, es el mismo que el de dos vectores de números de tamaños distintos. Para preguntar si dos `char` son iguales, usa siempre `strcmp`.

### 3 · Un string es un texto entero

```matlab
s = "sol";
t = "luna";
juntos = s + " y " + t
n = strlength(juntos)
numel(juntos)
iguales = s == t
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-3.json","config":{"etiqueta":"string · + · strlength","idea":"Un string es de 1×1: el texto entero es un solo elemento. + pega textos, == los compara enteros, y strlength cuenta las letras, porque numel cuenta elementos y da 1.","titulo":"Una caja para todo el texto"}}
```

Con `string`, el `+` **pega** los textos: `juntos` es `"sol y luna"`. Y `==` compara los textos enteros, aunque tengan largos distintos: `s == t` es 0, sin ningún error.

Pero cuidado con contar. `numel(juntos)` es **1**, porque `juntos` es un solo elemento, un texto. Para saber cuántos caracteres tiene, se usa `strlength`, que da 10. Con un `char`, `numel` y `strlength` dan lo mismo.

### 4 · Varios textos: un vector de string

```matlab
dias = ["lunes" "martes" "miércoles"];
segundo = dias(2)
largos = strlength(dias)
cortos = dias(strlength(dias) <= 6)
grandes = upper(dias)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-4.json","config":{"etiqueta":"vector de string · máscaras","idea":"Un vector de string tiene una casilla por palabra, cada una de su largo. Se indexa y se filtra con máscaras como cualquier vector, y las funciones de texto trabajan con todas las casillas a la vez.","titulo":"Una casilla por palabra"}}
```

`dias` es de 1×3: tres casillas, una por día, aunque cada palabra tenga un largo distinto. `dias(2)` es `"martes"`, un `string` entero. `strlength(dias)` da el largo de cada una, `[5 6 9]`, y con esa máscara se quedan las palabras de 6 letras o menos: `["lunes" "martes"]`. `upper` pasa todas a mayúsculas a la vez, como `* 2` doblaba todos los números de un vector.

Con `char` no se puede hacer esto. Un vector de `char` es **una** palabra, y no hay forma de poner en fila tres palabras de largos distintos.

### 5 · Números y textos

:::{tip} Predice
¿Qué número da `str2double("3,5")`: 3,5, 35 o `NaN`?
:::

```matlab
nota = 7.25;
frase = "Tu nota es " + nota
c = ['Tu nota es ' num2str(nota)]
t = sprintf('Tu nota es %.3f', nota)
x = str2double("3.5")
y = str2double("3,5")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-5.json","config":{"etiqueta":"+ · num2str · sprintf · str2double","idea":"Con string, + convierte el número en texto y lo pega. Con char, el número se convierte antes, con num2str o sprintf. str2double hace el camino de vuelta, del texto al número.","titulo":"Del número al texto y vuelta"}}
```

Con un `string`, el `+` convierte el número en texto por su cuenta: `frase` es `"Tu nota es 7.25"`. Con un `char`, el número hay que convertirlo antes, con `num2str`. Y `sprintf` lo escribe con el formato que se le pida: `%.3f` es un número con tres decimales, así que `t` es `'Tu nota es 7.250'`. Es el mismo formato que el de `fprintf`, pero en lugar de escribir en la ventana de comandos, guarda el texto.

`str2double` hace el camino contrario: `"3.5"` da el número 3,5. Pero `"3,5"` da **35**: MATLAB usa el punto para los decimales, y lee la coma como el separador de los miles, como en 1,000. Con datos escritos a la española, antes hay que cambiar las comas por puntos.

### 6 · Partir, buscar y reemplazar

```matlab
frase = "el gato come pescado";
palabras = split(frase)
n = numel(palabras)
tiene = contains(frase, "gato")
nueva = replace(frase, "gato", "perro")
otra = join(flip(palabras), " ")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-6.json","config":{"etiqueta":"split · contains · replace · join","idea":"split parte la frase por los espacios y da un vector columna, una casilla por palabra. contains busca, replace cambia, y join vuelve a pegar las palabras.","titulo":"La frase, en piezas"}}
```

`split` corta la frase por los espacios y da **cuatro** palabras, en un vector **columna**, de 4×1. `contains` pregunta si aparece un trozo de texto y da 1, `replace` cambia `"gato"` por `"perro"`, y `join` pega otra vez las piezas con el separador que se le dé. Con `flip`, las palabras dadas la vuelta forman `"pescado come gato el"`.

Estas funciones también aceptan un `char`, pero entonces el resultado cambia de forma. `split('el gato come pescado')`, con comillas simples, no puede devolver un vector de `char`, porque un `char` no guarda cuatro palabras de largos distintos: devuelve las piezas en una **celda**, la clase del capítulo *Celdas y estructuras*. Es otra razón para trabajar con `string`.

::::{div}
:class: afondo
### 7 · Las trampas de char

Que un `char` sea un vector de números tiene consecuencias que sorprenden.

```matlab
c = 'ab' + 1
s = "ab" + 1
vacio_c = ''
vacio_s = ""
m = ['uno'; 'dos']
r = ['uno'; 'tres']
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-texto-7.json","config":{"etiqueta":"a fondo · char es un número","idea":"Sumar 1 a un char suma 1 a cada código, y da números. Un char vacío es de 0×0; un string vacío es de 1×1. Varias filas de char forman una matriz, y todas tienen que tener el mismo largo.","titulo":"Cuando el texto es un número"}}
```

`'ab' + 1` no pega un `1`: suma 1 a cada código, 97 y 98, y da `[98 99]`, dos números `double`. Con un `string`, `"ab" + 1` es `"ab1"`. Este es el error más típico con `char`: sumar en lugar de juntar.

Un `char` vacío, `''`, es de 0×0: no tiene ninguna casilla. Un `string` vacío, `""`, es de 1×1: es **un** texto, que no tiene letras. Por eso `isempty("")` es falso, aunque `strlength("")` sea 0.

Con punto y coma, varios `char` forman una **matriz** de caracteres, una palabra por fila: `m` es de 2×3. Pero todas las filas tienen que tener el mismo largo, y `['uno'; 'tres']` da el error *Dimensions of arrays being concatenated are not consistent.* Antes de que existiera `string`, las listas de palabras se guardaban así, rellenando las cortas con espacios, o en las celdas del capítulo *Celdas y estructuras*. Hoy se usa un vector de `string`.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
El texto:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Un texto | `'sol'` (`char`) o `"sol"` (`string`) | `'sol'` o `"sol"`, los dos `str` | `"sol"` (`String`); `'s'` es un solo carácter, `Char` |
| Juntar | `[a b]` o `s + t` | `s + t` | `s * t` |
| Cuántas letras | `numel(c)` o `strlength(s)` | `len(s)` | `length(s)` |
| ¿Iguales? | `strcmp(a, b)` o `s == t` | `s == t` | `s == t` |
| Partir por los espacios | `split(s)` | `s.split()` | `split(s)` |
| Cambiar una letra | `c(1) = 'L'` funciona | error: no se puede | error: no se puede |

En Python y en Julia, un texto no se puede cambiar por dentro: para cambiar una letra se construye un texto nuevo. Un `char` de MATLAB sí se puede cambiar, porque es un vector como cualquier otro.
:::

## Conexiones

- Un `char` es un vector, así que todo lo de los capítulos *Vectores* e *Índices, máscaras y find* vale para él: `end`, `:`, las máscaras y `find`. Un vector de `string` también lo es, de palabras en lugar de letras.
- `sprintf` y `fprintf` comparten los formatos: `%d`, `%.2f`, `%s` y `\n`. Los usarás para escribir resultados en todo el libro.
- Las tablas del capítulo *Tablas* guardan las columnas de texto como vectores de `string`, y leer un archivo de datos empieza muchas veces con `split` y `str2double`.

## La grieta

Un vector de `string` guarda varias palabras en fila. Pero los datos de verdad no vienen en fila: una clase tiene alumnos y exámenes, una imagen tiene filas y columnas de píxeles, un sistema de ecuaciones tiene coeficientes en una tabla. ¿Cómo se trabaja en MATLAB con datos de dos dimensiones? Al fin y al cabo, MATLAB se llama así por *MATrix LABoratory*. Es el capítulo siguiente, *Matrices*.

## Ejercicios

1. **Las iniciales.** Con `nombre = 'Ada Lovelace'`, saca las iniciales, `'AL'`, con un solo índice.

2. **Traza a mano.** ¿Qué dan `['ab' 'cd']` y `["ab" "cd"]`? ¿De qué clase y tamaño es cada resultado?

3. **Palíndromos.** Escribe una función `r = espalindromo(c)` que diga si un `char` se lee igual al derecho y al revés. Pruébala con `'reconocer'` y con `'reconocido'`.

4. **Contar vocales.** ¿Cuántas vocales tiene `'murcielago'`? Cuéntalas con una máscara y `sum`, sin bucles.

5. **El tanto por ciento.** Con `sprintf`, escribe el texto `El 25 % de 80 es 20`, con los tres números como argumentos. Pista: el `%` tiene un significado especial en el formato.

6. **La palabra más larga.** ¿Cuál es la palabra más larga de `"el veloz murciélago hindú"`, y cuántas letras tiene? Usa `split`, `strlength` y `max`.

::::{div}
:class: afondo
7. **Cinco más uno.** ¿Qué da `'5' + 1`? ¿Y `"5" + 1`? ¿Y `str2double('5') + 1`?

8. **¿Vacío o no?** ¿Qué dan `isempty('')`, `isempty("")` y `strlength("")`? Explica por qué los dos primeros no coinciden.
::::

## Solucionario

1. `nombre([1 5])`: la `A` está en la casilla 1 y la `L` en la 5, detrás del espacio.

2. `['ab' 'cd']` es `'abcd'`, un `char` de 1×4: los corchetes juntan las letras en una sola fila. `["ab" "cd"]` es un vector de dos `string`, de 1×2: cada texto va en su casilla.

3. Por ejemplo:

   ```matlab
   function r = espalindromo(c)
       r = strcmp(c, c(end:-1:1));
   end
   ```

   `espalindromo('reconocer')` da `1`, y `espalindromo('reconocido')`, `0`.

4. Con `c = 'murcielago'`, `sum(c == 'a' | c == 'e' | c == 'i' | c == 'o' | c == 'u')` da `5`: u, i, e, a y o.

5. `sprintf('El %d %% de %d es %d', 25, 80, 20)`. En un formato, `%%` escribe un `%`, porque un `%` solo empieza un hueco para un valor.

6. `palabras = split("el veloz murciélago hindú")` y `[n, i] = max(strlength(palabras))` dan `n = 10` e `i = 3`: la palabra es `"murciélago"`, con 10 letras.

::::{div}
:class: afondo
7. `'5' + 1` da `54`: el código del carácter `5` es el 53, y se le suma 1. `"5" + 1` da `"51"`, el texto pegado. Y `str2double('5') + 1` da `6`, que es lo que se quería: primero se convierte el texto en número.

8. `isempty('')` es `1`, porque `''` es de 0×0, sin casillas. `isempty("")` es `0`, porque `""` es de 1×1: tiene un elemento, un texto sin letras. `strlength("")` es `0`.
::::
