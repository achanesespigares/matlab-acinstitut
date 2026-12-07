---
title: Tablas
subtitle: Datos en columnas con nombre
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Una hoja de cálculo con las notas de una clase tiene una fila por alumno y una columna por dato: nombre, nota, edad. Cada columna tiene un título, y es de una sola clase: los nombres son textos, y las notas, números. Con ella se filtra («solo los aprobados»), se ordena («de mayor a menor») y se calcula («la media por grupo») sin pensar en índices.

## La pregunta

Una matriz solo guarda números, y un vector de estructuras es incómodo de filtrar. ¿Cómo se trabaja en MATLAB con datos como los de una hoja de cálculo?

## La idea

Una **tabla** (`table`) guarda datos en **columnas con nombre**. Cada columna se llama **variable** y es un vector columna, de la clase que haga falta: un `string`, un `double`, un `logical`. Todas las columnas tienen el mismo número de filas, y cada fila es una **observación**: un alumno, una medida, un día.

A una columna se llega por su nombre, con un punto: `T.nota` es la columna de las notas, un vector de números. Y una tabla se indexa como una matriz, con dos índices, fila y columna, que también pueden ser nombres: `T(2, "nota")`.

Las tablas llegaron en la versión R2013b, y son la forma habitual de trabajar con datos en MATLAB: `readtable` lee un archivo CSV o una hoja de Excel y la devuelve como tabla.

:::{important} Paréntesis para la tabla, llaves o punto para el contenido
Como con las celdas: `T(2, :)`, con paréntesis, da otra **tabla**, de una fila, con los nombres de las columnas. `T{2, "nota"}`, con llaves, saca el **contenido**, un número. Y `T.nota`, con punto, saca una columna entera. Los visualizadores dibujan cada tabla como en una hoja de cálculo: los nombres de las variables arriba, en negro, y el número de cada fila a la izquierda.
:::

## Construcción

### 1 · Crear una tabla

:::{tip} Predice
Con tres columnas de tres alumnos, ¿qué da `size(T)`?
:::

```matlab
nombre = ["Ana"; "Luis"; "Marta"];
nota = [7; 9; 6];
edad = [17; 18; 17];
T = table(nombre, nota, edad)
tam = size(T)
vars = T.Properties.VariableNames
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-1.json","config":{"etiqueta":"table · variables · Properties","idea":"table junta varias columnas, del mismo alto, en una tabla. Cada columna toma el nombre de su variable. size cuenta filas y columnas, y Properties.VariableNames da los nombres.","titulo":"La hoja de la clase"}}
```

`table` junta las tres columnas, que tienen que ser del mismo alto, y cada una toma el **nombre** de la variable que se le pasa: `nombre`, `nota` y `edad`. `size(T)` da `[3 3]`: 3 filas, una por alumno, y 3 variables. Los nombres de las columnas se guardan en `T.Properties.VariableNames`, una celda de textos.

Fíjate en que las columnas son **vectores columna**, escritos con punto y coma. Con vectores fila, `table` crearía una tabla de una sola fila.

### 2 · Leer columnas, filas y casillas

```matlab
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], 'VariableNames', ["nombre" "nota"]);
notas = T.nota
media = mean(T.nota)
fila = T(2, :)
x = T{2, "nota"}
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-2.json","config":{"etiqueta":"T.var · T(f, :) · T{f, \"var\"}","idea":"T.nota saca la columna, un vector de números. T(2, :) toma la fila 2 y da otra tabla, de 1×2. T{2, \"nota\"} saca el contenido, el número 9.","titulo":"Tres formas de leer"}}
```

`'VariableNames'` pone los nombres a mano, cuando las columnas no vienen de variables con nombre. `T.nota` es la columna entera, un vector de 3×1, y con él se calcula como con cualquier vector: la media es `7.3333`.

`T(2, :)` toma la fila 2 con paréntesis, y el resultado sigue siendo una **tabla**, de 1×2, con sus títulos. `T{2, "nota"}`, con llaves, saca el **contenido** de esa casilla: el número 9, un `double`. Es la misma idea que en las celdas: paréntesis para el contenedor, llaves para lo de dentro.

### 3 · Filtrar y ordenar

:::{tip} Predice
¿Cuántas filas tiene `T(T.nota >= 5, :)`? ¿Quién queda primero al ordenar de mayor a menor?
:::

```matlab
T = table(["Ana"; "Luis"; "Marta"; "Pablo"], [7; 9; 4; 6], 'VariableNames', ["nombre" "nota"]);
aprobados = T(T.nota >= 5, :)
ordenada = sortrows(T, "nota", "descend")
mejor = ordenada.nombre(1)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-3.json","config":{"etiqueta":"máscara de filas · sortrows","idea":"T.nota >= 5 es una máscara, una por fila, y con ella se eligen las filas. sortrows ordena la tabla entera por una columna: cada fila se mueve con todos sus datos.","titulo":"Solo los aprobados, de mayor a menor"}}
```

`T.nota >= 5` es una máscara, un 1 o un 0 por fila, y `T(máscara, :)` se queda con las filas marcadas: `aprobados` tiene **3** filas, sin Marta. Es lo mismo que hacías con los vectores, pero cada fila se lleva todas sus columnas.

`sortrows` ordena la tabla por una columna, aquí de mayor a menor con `"descend"`. Cada fila se mueve **entera**: el nombre viaja con su nota. Primero queda **Luis**, con un 9, y `ordenada.nombre(1)` lo lee: de la columna `nombre`, la casilla 1.

### 4 · Calcular columnas nuevas

```matlab
T = table(["Ana"; "Luis"; "Marta"], [7; 9; 6], [8; 6; 9], 'VariableNames', ["nombre" "ex1" "ex2"]);
T.media = (T.ex1 + T.ex2) / 2
T.aprobado = T.media >= 7
T.ex2 = []
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-4.json","config":{"etiqueta":"T.nueva = … · borrar una columna","idea":"Asignar a T.media crea una columna nueva, calculada fila a fila con las otras. Cada columna tiene su clase: aprobado es logical. Asignar [] a una columna la borra.","titulo":"Una columna más"}}
```

Asignar a un nombre que no existe, `T.media`, **añade** una columna. La cuenta se hace con las columnas enteras, fila a fila, como con los vectores: la media de cada alumno, 7,5 los tres. `T.aprobado` es otra columna nueva, de clase `logical`: en una tabla, cada columna tiene su propia clase. Y `T.ex2 = []` **borra** una columna, como `[]` borraba casillas de un vector.

### 5 · Agrupar y resumir

:::{tip} Predice
Los alumnos del grupo A sacan 7, 9 y 8; los del B, 5 y 6. ¿Qué medias dará `groupsummary`?
:::

```matlab
grupo = ["A"; "B"; "A"; "B"; "A"];
nota = [7; 5; 9; 6; 8];
T = table(grupo, nota);
R = groupsummary(T, "grupo", "mean", "nota")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-5.json","config":{"etiqueta":"groupsummary","idea":"groupsummary reparte las filas en grupos, según el valor de una columna, y calcula algo para cada grupo. El resultado es otra tabla, con una fila por grupo y cuántas filas tenía.","titulo":"Media por grupo"}}
```

`groupsummary` reparte las filas según el valor de `grupo` y calcula la media de `nota` en cada uno. El resultado es otra tabla, con una fila por grupo: el A tiene 3 alumnos y media **8**, y el B, 2 y media **5,5**. La columna `GroupCount` dice cuántas filas había en cada grupo, y `mean_nota` es la media, con un nombre que dice qué se calculó y de qué columna.

Sin tablas, esto pediría un bucle por grupo o una función como `accumarray`. Con una tabla, es una línea.

### 6 · Leer un archivo

```matlab
fid = fopen('notas.csv', 'w');
fprintf(fid, 'nombre,nota\nAna,7\nLuis,9\nMarta,6\n');
fclose(fid);
T = readtable('notas.csv')
clase = class(T.nombre)
delete('notas.csv')
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-6.json","config":{"etiqueta":"readtable · CSV","idea":"El programa escribe un archivo CSV, con una línea por fila y las columnas separadas por comas. readtable lo lee y devuelve una tabla: la primera línea da los nombres de las columnas.","titulo":"Del archivo a la tabla"}}
```

Las tres primeras líneas escriben un archivo de texto, `notas.csv`: una línea de títulos y una por alumno, con los datos separados por **comas**. Es el formato CSV, el que exporta cualquier hoja de cálculo. `readtable` lo lee y devuelve una tabla: la primera línea da los nombres de las columnas, y MATLAB deduce la clase de cada una. Los números salen como `double`.

Pero mira la clase de `T.nombre`: es `cell`, una celda de `char`, no un vector de `string`. Es lo que hace `readtable` por defecto con los textos, por compatibilidad con el código antiguo. Para tener `string`, se le pide: `readtable('notas.csv', 'TextType', 'string')`. Al final, `delete` borra el archivo.

::::{div}
:class: afondo
### 7 · Juntar tablas y pasar a una matriz

```matlab
A = table(["Ana"; "Luis"], [7; 9], 'VariableNames', ["nombre" "nota"]);
B = table(["Luis"; "Ana"], [18; 17], 'VariableNames', ["nombre" "edad"]);
C = join(A, B)
M = C{:, ["nota" "edad"]}
A.notas
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/09-tablas-7.json","config":{"etiqueta":"a fondo · join · T{:, vars}","idea":"join junta dos tablas por una columna que tienen en común, aunque las filas estén en otro orden. Con llaves y varias columnas, sale una matriz. Un nombre de columna mal escrito es un error.","titulo":"Dos hojas en una"}}
```

`join` junta dos tablas por la columna que tienen en común, `nombre`. En `B`, los alumnos están en otro orden, pero da igual: `join` empareja cada fila de `A` con la de `B` que tiene el mismo nombre. Es lo que en las bases de datos se llama un *join*.

`C{:, ["nota" "edad"]}`, con llaves y dos columnas, saca su contenido como una **matriz** de 2×2. Es la forma de pasar de una tabla a los cálculos de los capítulos anteriores, como el álgebra lineal. Las columnas tienen que poder juntarse en una matriz. Con un `string` y un `double`, como `C{:, ["nombre" "nota"]}`, MATLAB no da un error: convierte los números en texto y devuelve una matriz de `string`, que ya no sirve para calcular.

Y la última línea tiene una errata, `notas` en lugar de `nota`. MATLAB no adivina: da un error que dice que esa tabla no tiene una variable con ese nombre.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Tablas de datos:

| | MATLAB | Python (pandas) | Julia (DataFrames.jl) |
|---|---|---|---|
| La estructura | `table` | `DataFrame` | `DataFrame` |
| Una columna | `T.nota` | `df['nota']` o `df.nota` | `df.nota` |
| Filtrar filas | `T(T.nota >= 5, :)` | `df[df.nota >= 5]` | `filter(:nota => >=(5), df)` |
| Ordenar | `sortrows(T, "nota")` | `df.sort_values('nota')` | `sort(df, :nota)` |
| Agrupar | `groupsummary(T, "g", "mean", "nota")` | `df.groupby('g')['nota'].mean()` | `combine(groupby(df, :g), :nota => mean)` |
| Leer un CSV | `readtable("x.csv")` | `pd.read_csv('x.csv')` | `CSV.read("x.csv", DataFrame)` |
| Viene con el lenguaje | sí | no: se instala pandas | no: se instalan DataFrames y CSV |

Las tres hacen lo mismo con nombres distintos. La diferencia es que en MATLAB las tablas vienen de serie.
:::

## Conexiones

- Una tabla es como un vector de estructuras puesto de lado: en lugar de una ficha por alumno, una columna por dato. Para filtrar y calcular, las columnas son mucho más cómodas.
- Las columnas son vectores, así que todo lo de los capítulos *Vectores* e *Índices, máscaras y find* vale para ellas.
- Las tablas de datos se dibujan con los gráficos del capítulo *Gráficos*, y los datos con fecha y hora tienen su propia tabla, `timetable`, que verás en *Datos, señales y Fourier*.

## La grieta

Con tablas, estructuras y celdas, MATLAB guarda casi cualquier dato. Pero los datos van por un lado y las funciones que trabajan con ellos, por otro. ¿Y si un objeto pudiera llevar sus propias funciones, como una cuenta bancaria que sabe cómo ingresar y retirar dinero, y que no deja que el saldo se quede en negativo? Es el último capítulo de esta parte, *Clases propias*.

## Ejercicios

1. **La tabla del tiempo.** Crea una tabla con tres columnas, `dia` (`["lun"; "mar"; "mie"]`), `maxima` y `minima`, con temperaturas inventadas. Añade una columna `amplitud` con la diferencia entre la máxima y la mínima.

2. **Traza a mano.** Con la tabla `T` de la sección 2, ¿qué clase tienen `T(1, "nombre")`, `T{1, "nombre"}` y `T.nombre(1)`?

3. **Los suspensos.** Con la tabla de la sección 3, ¿cómo se cuentan los suspensos en una línea?

4. **Por orden alfabético.** Ordena la tabla de la sección 3 por nombre, de la A a la Z.

5. **El más joven de cada grupo.** Con una tabla de alumnos con columnas `grupo` y `edad`, ¿qué método de `groupsummary` da la edad mínima de cada grupo?

6. **Textos como string.** ¿Qué hay que añadir a `readtable` para que la columna `nombre` de la sección 6 salga como `string`?

::::{div}
:class: afondo
7. **Una fila nueva.** ¿Cómo se añade a la tabla de la sección 2 un cuarto alumno, `"Pablo"`, con un 8? Pista: los corchetes también juntan tablas, si tienen las mismas columnas.

8. **De tabla a matriz.** Con la tabla de la sección 4, ¿qué da `T{:, ["ex1" "ex2"]}`? ¿Y `mean(T{:, ["ex1" "ex2"]})`?
::::

## Solucionario

1. Por ejemplo:

   ```matlab
   dia = ["lun"; "mar"; "mie"];
   maxima = [18; 21; 19];
   minima = [9; 11; 12];
   T = table(dia, maxima, minima);
   T.amplitud = T.maxima - T.minima
   ```

   La amplitud es `[9; 10; 7]`.

2. `T(1, "nombre")` es una `table` de 1×1. `T{1, "nombre"}` es un `string`, `"Ana"`. `T.nombre(1)` también es el `string` `"Ana"`: el punto saca la columna, y `(1)` lee su primera casilla.

3. `sum(T.nota < 5)` da `1`: solo Marta.

4. `sortrows(T, "nombre")`: Ana, Luis, Marta y Pablo.

5. `groupsummary(T, "grupo", "min", "edad")`, que crea la columna `min_edad`.

6. `readtable('notas.csv', 'TextType', 'string')`.

::::{div}
:class: afondo
7. `T = [T; table("Pablo", 8, 'VariableNames', ["nombre" "nota"])]`. Con punto y coma, los corchetes ponen la tabla nueva debajo, y la tabla pasa a tener 4 filas.

8. `T{:, ["ex1" "ex2"]}` es la matriz `[7 8; 9 6; 6 9]`, de 3×2. `mean` de esa matriz da la media de cada columna, de cada examen: `[7.3333 7.6667]`.
::::
