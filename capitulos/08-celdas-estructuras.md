---
title: Celdas y estructuras
subtitle: Guardar juntos datos distintos
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

La ficha de un alumno en secretaría tiene un nombre, que es texto; unas notas, que son una lista de números; y una edad, que es un número suelto. Son datos de clases y tamaños distintos, y sin embargo van juntos, en la misma ficha. Y la secretaría guarda muchas fichas, una detrás de otra.

## La pregunta

Una matriz solo guarda números, todos iguales, en una rejilla. ¿Cómo se guardan juntos un texto, un vector y un número? ¿Y cómo se les pone nombre a las piezas?

## La idea

MATLAB tiene dos contenedores para mezclar datos:

- Una **celda** es como una matriz de **cajas**. Cada casilla es una caja que guarda cualquier cosa: un texto, un vector, otra celda. Se escribe con llaves, `{'Ana', [7 5 9], 17}`, y a cada caja se llega por su número.
- Una **estructura** es como una **ficha**: tiene **campos**, cada uno con su nombre y su valor. `alumno.nombre` es el campo `nombre` de la estructura `alumno`. A cada pieza se llega por su nombre.

Una celda es buena para una lista de cosas distintas, y una estructura, para describir **una** cosa con varias propiedades. Y se combinan: un vector de estructuras es una lista de fichas, todas con los mismos campos.

:::{important} Llaves para el contenido, paréntesis para la caja
Con una celda, `c{2}` saca lo que hay **dentro** de la casilla 2. En cambio, `c(2)` toma la casilla **con su caja**: el resultado sigue siendo una celda, de 1×1. Es la confusión más frecuente con las celdas. Los visualizadores dibujan cada casilla de una celda como una caja de borde discontinuo, con su número entre llaves, y cada estructura como una ficha con sus campos.
:::

## Construcción

### 1 · Una celda guarda cosas distintas

:::{tip} Predice
`ficha = {'Ana', [7 5 9], 17}`. ¿Qué clase tiene `ficha{1}`? ¿Y `ficha(1)`?
:::

```matlab
ficha = {'Ana', [7 5 9], 17};
n = numel(ficha)
nombre = ficha{1}
caja = ficha(1)
notas = ficha{2};
ficha{4} = true
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-1.json","config":{"etiqueta":"{ } · llaves frente a paréntesis","idea":"Una celda es una fila de cajas, y cada caja guarda un valor de cualquier clase. Con llaves se saca lo que hay dentro; con paréntesis se toma la caja entera, que sigue siendo una celda.","titulo":"Cajas con cosas distintas"}}
```

`ficha` tiene **3** casillas, y cada una guarda una cosa distinta: un `char`, un vector y un número. `ficha{1}`, con llaves, saca el contenido de la primera caja: `nombre` es el `char` `'Ana'`. `ficha(1)`, con paréntesis, toma la caja entera: `caja` es otra **celda**, de 1×1, con `'Ana'` dentro. Para trabajar con el nombre, hacen falta las llaves.

Una celda crece como un vector: `ficha{4} = true` añade una cuarta caja, con un `logical` dentro.

### 2 · Recorrer una celda de textos

Una lista de nombres de largos distintos no cabe en un vector de `char`, pero sí en una celda: cada nombre en su caja.

```matlab
nombres = {'Ana', 'Luis', 'Marta'};
largos = zeros(1, 3);
for k = 1:numel(nombres)
    largos(k) = numel(nombres{k});
end
largos
otra = cellfun(@numel, nombres)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-2.json","config":{"columnas":["k","largos"],"etiqueta":"for sobre una celda · cellfun","fila_en":3,"idea":"En cada vuelta, nombres{k} saca un nombre de su caja, y numel cuenta sus letras. cellfun hace lo mismo con todas las casillas a la vez.","titulo":"Caja por caja"}}
```

En cada vuelta, `nombres{k}` saca un nombre de su caja, y `numel` cuenta sus letras: 3, 4 y 5. `cellfun` hace lo mismo en una línea: aplica una función a cada casilla de la celda y junta los resultados. El `@` delante de `numel` le pasa la **función** en lugar de llamarla; lo verás a fondo en *Funciones anónimas y ámbitos*.

Antes de que existiera `string`, las listas de palabras se guardaban así, en celdas de `char`. Por eso muchas funciones de MATLAB las devuelven, como el `split` de un `char` del capítulo anterior. Hoy, para una lista de textos, es más cómodo un vector de `string`.

### 3 · Una estructura: campos con nombre

```matlab
alumno.nombre = 'Ana';
alumno.notas = [7 5 9];
alumno.edad = 17;
alumno
m = mean(alumno.notas)
alumno.edad = alumno.edad + 1;
campos = fieldnames(alumno)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-3.json","config":{"etiqueta":"struct · campos · fieldnames","idea":"Al asignar alumno.nombre, MATLAB crea la estructura con ese campo. Cada asignación nueva añade un campo. Un campo se usa como cualquier variable, y fieldnames dice cuáles hay.","titulo":"La ficha de Ana"}}
```

La primera línea **crea** la estructura: `alumno` no existía, y nace con un campo, `nombre`. Cada línea siguiente le **añade** un campo. La ventana de comandos la enseña como una ficha, un campo por línea.

Un campo se usa como una variable cualquiera: `alumno.notas` es un vector, y `mean(alumno.notas)` da su media, `7`. `alumno.edad = alumno.edad + 1` lee el campo y lo vuelve a escribir. Y `fieldnames` devuelve los nombres de los campos en una celda, en una columna de 3×1.

### 4 · Crear una estructura de una vez y campos variables

```matlab
p = struct('x', 3, 'y', 4);
d = sqrt(p.x^2 + p.y^2)
campo = 'y';
p.(campo) = 10
existe = isfield(p, 'z')
p = rmfield(p, 'x')
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-4.json","config":{"etiqueta":"struct(…) · p.(campo) · isfield · rmfield","idea":"struct crea la estructura de una vez, con parejas de nombre y valor. Con un nombre entre paréntesis, el campo puede salir de una variable. isfield pregunta si existe un campo, y rmfield lo quita.","titulo":"Un punto del plano"}}
```

`struct` crea la estructura en una línea, con parejas de nombre y valor: el punto (3, 4), que está a distancia **5** del origen. `p.(campo)`, con el nombre entre paréntesis, usa como nombre del campo lo que valga la variable `campo`: como vale `'y'`, cambia `p.y`. Se llaman **campos dinámicos**, y sirven cuando el nombre del campo no se sabe al escribir el programa, por ejemplo porque viene de un archivo.

`isfield` pregunta si existe un campo, y `rmfield` devuelve la estructura sin él. Fíjate en que hay que guardar el resultado, `p = rmfield(p, 'x')`: como con los argumentos de las funciones, `rmfield` no toca la `p` que recibe, sino que devuelve una nueva.

### 5 · Un vector de estructuras

:::{tip} Predice
Tras las cuatro primeras líneas, ¿cuántos elementos tiene `clase`? ¿Qué da `[clase.nota]`?
:::

```matlab
clase(1).nombre = 'Ana';
clase(1).nota = 7;
clase(2).nombre = 'Luis';
clase(2).nota = 9;
n = numel(clase)
todas = [clase.nota]
[~, i] = max(todas);
mejor = clase(i).nombre
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-5.json","config":{"etiqueta":"vector de estructuras · [s.campo]","idea":"Un vector de estructuras es una fila de fichas, todas con los mismos campos. clase.nota da la nota de todas las fichas, y los corchetes las juntan en un vector.","titulo":"Una fila de fichas"}}
```

`clase` es un vector de **2** estructuras, una fila de fichas. Todas tienen los mismos campos: al crear `clase(2)`, ya tiene `nombre` y `nota`, aunque vacíos, hasta que se les asigna algo.

`clase.nota`, con un vector de estructuras, da la nota de **cada** ficha, una detrás de otra, y los corchetes las juntan: `todas` es `[7 9]`. Con eso, `max` encuentra la mejor nota y su posición, y `clase(i).nombre` lee el nombre de esa ficha: `'Luis'`.

### 6 · Las estructuras también se copian

```matlab
punto.x = 1;
punto.y = 2;
otro = punto;
otro.x = 100;
punto.x
p2 = mueve(punto, 5)

function p = mueve(p, d)
    p.x = p.x + d;
    p.y = p.y + d;
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-6.json","config":{"etiqueta":"copia · estructura como argumento","idea":"otro = punto copia la estructura entera: cambiar otro no cambia punto. Al pasarla a una función, la función recibe una copia, la cambia y la devuelve.","titulo":"Cada ficha, la suya"}}
```

`otro = punto` hace una **copia** de la estructura entera, con todos sus campos. Cambiar `otro.x` no cambia `punto.x`, que sigue valiendo 1. Es lo mismo que pasaba con los vectores en el capítulo *Vectores*.

Y lo mismo al llamar a una función: `mueve` recibe una copia de `punto`, la cambia y la devuelve, y el resultado va a `p2`. `punto` no se entera. Las estructuras son muy útiles para pasar a una función muchos datos juntos, con un solo argumento.

::::{div}
:class: afondo
### 7 · Trampas y un contenedor más

```matlab
c = {1, 2, 3};
s = struct('nombre', {'Ana', 'Luis'})
v = cell2mat(c)
d = dictionary(["Ana" "Luis"], [7 9]);
nota = d("Luis")
c + 1
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/08-celdas-estructuras-7.json","config":{"etiqueta":"a fondo · struct con celdas · dictionary","idea":"Si un valor de struct es una celda, crea un vector de estructuras, una por casilla. cell2mat junta los números de una celda en un vector. Un dictionary busca un valor por su clave. Y una celda no se puede sumar.","titulo":"Contenedores con sorpresa"}}
```

`struct('nombre', {'Ana', 'Luis'})` no crea **una** estructura con una celda dentro, sino **dos** estructuras, una por casilla de la celda: `s` es de 1×2. Es la regla de `struct`: una celda en un valor reparte sus casillas entre varios elementos. Para guardar de verdad una celda en un campo, hay que meterla en otra: `struct('nombre', {{'Ana', 'Luis'}})`.

`cell2mat` junta los números de una celda en un vector normal, `[1 2 3]`, si todos encajan.

Un **`dictionary`**, desde la versión R2022b, guarda parejas de **clave** y **valor**: aquí, cada nombre con su nota. `d("Luis")` busca la clave y da su valor, `9`, sin recorrer la lista. Es lo que en Python se llama un diccionario. Antes se usaba `containers.Map`, que todavía funciona.

Y la última línea es un error: una celda no es un número, aunque guarde números, y no se le puede sumar 1. Hay que sacar los números primero, con `cell2mat(c) + 1`, o trabajar con un vector desde el principio.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Contenedores para datos distintos:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Lista de cosas distintas | celda: `{'Ana', [7 5 9], 17}` | lista: `['Ana', [7, 5, 9], 17]` | vector de `Any`: `Any["Ana", [7, 5, 9], 17]` |
| Sacar el elemento 1 | `c{1}` | `c[0]` | `c[1]` |
| Ficha con campos | estructura: `s.nombre = 'Ana'` | diccionario `s['nombre']` o clase | `NamedTuple`: `(nombre = "Ana",)` o `struct` |
| Clave y valor | `dictionary` | `dict` | `Dict` |
| ¿Se copia al asignar? | sí | no: las dos variables son el mismo objeto | no, si es mutable |

Otra vez la última fila. En MATLAB, `b = a` copia la celda o la estructura. En Python, `b = a` hace que los dos nombres apunten a la misma lista: cambiar `b` cambia `a`.
:::

## Conexiones

- Las celdas y las estructuras pueden guardar cualquier cosa, también otras celdas y estructuras. Así se representan datos anidados, como los que llegan de un archivo JSON: `jsondecode` los convierte en estructuras.
- Un `dictionary` y una tabla buscan por nombre. Las tablas del capítulo siguiente son como un vector de estructuras puesto en columnas, más cómodo de filtrar y de ordenar.
- Las clases del capítulo *Clases propias* son estructuras con reglas: sus campos se llaman propiedades, y llevan funciones propias.

## La grieta

Un vector de estructuras guarda una fila de fichas, pero ver las notas de todos, filtrarlas o ordenar por nombre es incómodo: hay que juntar los campos con corchetes cada vez. Los datos de verdad, como los de una hoja de cálculo, vienen en filas y columnas con nombre. ¿Tiene MATLAB algo así? Es el capítulo siguiente, *Tablas*.

## Ejercicios

1. **La caja o lo de dentro.** Con `c = {10, 'hola', [1 2 3]}`, ¿qué clase tienen `c{3}` y `c(3)`? ¿Qué da `c{3}(2)`?

2. **Traza a mano.** ¿Qué tamaño tiene `c` después de `c = {}; c{3} = 'x';`? ¿Qué hay en `c{1}`?

3. **La ficha de un libro.** Crea una estructura `libro` con los campos `titulo`, `autor` y `anio`, primero campo a campo y después con `struct` en una línea.

4. **La media de la clase.** Con el vector de estructuras `clase` de la sección 5, calcula la media de las notas en una línea.

5. **Contar letras.** Con `palabras = {'sol', 'luna', 'estrella'}`, usa `cellfun` para saber cuántas tienen más de 4 letras.

6. **¿Se cambia?** Después de `a.v = [1 2]; b = a; b.v(1) = 9;`, ¿cuánto vale `a.v`?

::::{div}
:class: afondo
7. **Una celda dentro de un campo.** ¿Qué tamaño tiene `struct('x', {1, 2, 3})`? ¿Y `struct('x', {{1, 2, 3}})`?

8. **Notas por nombre.** Crea un `dictionary` con tres alumnos y sus notas. ¿Cómo se añade un cuarto alumno? ¿Y cómo se sabe si un nombre está?
::::

## Solucionario

1. `c{3}` es un `double`, el vector `[1 2 3]`. `c(3)` es una `cell` de 1×1. `c{3}(2)` saca el vector de su caja y después lee su casilla 2: `2`.

2. `c` es de 1×3: crece hasta la casilla 3, y las dos primeras quedan con `[]`, una matriz vacía de 0×0.

3. Campo a campo: `libro.titulo = 'Niebla'; libro.autor = 'Unamuno'; libro.anio = 1914;`. En una línea: `libro = struct('titulo', 'Niebla', 'autor', 'Unamuno', 'anio', 1914)`.

4. `mean([clase.nota])` da `8`.

5. `sum(cellfun(@numel, palabras) > 4)` da `1`: solo `'estrella'`, con 8 letras.

6. `a.v` sigue valiendo `[1 2]`: `b = a` hizo una copia de la estructura.

::::{div}
:class: afondo
7. `struct('x', {1, 2, 3})` es un vector de 1×3 estructuras, con `x` valiendo 1, 2 y 3. `struct('x', {{1, 2, 3}})` es una sola estructura, de 1×1, cuyo campo `x` es la celda `{1, 2, 3}`.

8. `d = dictionary(["Ana" "Luis" "Marta"], [7 9 6]);` crea el diccionario. `d("Pablo") = 8;` añade una entrada, y `isKey(d, "Pablo")` da `1`.
::::
