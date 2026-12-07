---
title: Proyectos, paquetes y la ruta
subtitle: Cómo encuentra MATLAB lo que llamas, y cómo ordenar tu código para que otros lo puedan usar
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Desde el capítulo 5 escribes funciones en archivos y las llamas por su nombre. Funcionaba sin hacer nada más, porque los archivos estaban en la carpeta en la que trabajabas.

En el capítulo anterior, `runtests("EstadisticaTest")` encontró la clase de pruebas, y la clase encontró a `Estadistica`, sin que nadie les dijera dónde estaba la otra. Y en el capítulo 20 vimos que cada función tiene su propio espacio de trabajo: los nombres de dentro no se mezclan con los de fuera.

## La pregunta

Cuando escribes `mean(v)`, ¿qué `mean` se ejecuta, y dónde la busca MATLAB? ¿Qué pasa si una variable, o un archivo tuyo, se llama igual que una función de MATLAB? ¿Y cómo se reparte el código en carpetas para que los nombres no choquen y otros lo puedan instalar?

## La idea

Un nombre, en MATLAB, se busca siempre en el **mismo orden**, y gana el primero que aparece. Primero, las variables. Después, las funciones del propio archivo. Después, las de una carpeta `private`, las de la **carpeta actual** y, por último, las de la **ruta** (*path*): una lista ordenada de carpetas que MATLAB recorre de la primera a la última.

Para que los nombres no choquen, las funciones se agrupan en **espacios de nombres**, carpetas cuyo nombre empieza por `+`: `geo.area` y `campo.area` son dos funciones distintas. Y para repartir el código, MATLAB tiene **paquetes**, que se instalan con una orden, y **proyectos**, que se describen en un archivo de texto.

:::{important} Gana el primero que se encuentra
MATLAB no avisa cuando un nombre tapa a otro: ejecuta el primero que encuentra. `which` te dice cuál es. No llames a una variable ni a un archivo como una función que uses, guarda tus funciones en carpetas con nombre propio y añade a la ruta solo lo que necesites.
:::

## Construcción

### 1 · Una variable tapa una función

:::{tip} Predice
`max` vale 3. ¿Qué da `max(1)`? ¿Y `max([4 9 2])`?
:::

```matlab
max = 3;
a = max(1)
try
    m = max([4 9 2])
catch e
    disp(e.message)
end
clear max
m = max([4 9 2])
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-proyectos-ruta-1.json","config":{"etiqueta":"variable · función · clear","idea":"max = 3 crea una variable que se llama como la función max. Desde ese momento, max(...) no es una llamada, es un índice. clear max borra la variable, y el nombre vuelve a ser de la función.","titulo":"Una variable que se llama max"}}
```

`max = 3` crea una variable que se llama como la función `max`. Las variables van las primeras en el orden de búsqueda, así que, desde ese momento, `max(...)` ya no es una llamada: es un índice.

`max(1)` es la primera casilla de la variable, 3. No hay error ni aviso: el resultado está mal y nada lo dice. `max([4 9 2])` pide las casillas 4, 9 y 2 de una variable que tiene una sola, y el error es *Index exceeds the number of array elements. Index must not exceed 1.*. No dice nada de máximos.

`clear max` borra la variable, y el nombre vuelve a ser de la función: `m` vale 9.

Por eso no conviene llamar `max`, `sum`, `length` o `image` a una variable. Si te pasa, `clear` la quita, y el nombre vuelve a ser de la función.

### 2 · Una función local gana a la de MATLAB

:::{tip} Predice
Este archivo define su propia función `mean`. ¿Cuánto vale `m`?
:::

```matlab
v = [1 2 9];
m = mean(v)

function r = mean(x)
    r = median(x);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-proyectos-ruta-2.json","config":{"etiqueta":"función local","idea":"Una función local va antes que todas las de la ruta. Aquí, alguien ha escrito una mean que en realidad da la mediana, y mean(v) la llama a ella, no a la de MATLAB.","titulo":"Una mean que no es la de MATLAB"}}
```

Las funciones locales, las que van al final del archivo, se buscan antes que las de la ruta. Aquí, alguien ha escrito una `mean` que en realidad da la mediana, y `mean(v)` la llama a ella: `m` vale 2, no 4. Dentro de este archivo, la `mean` de MATLAB ya no se puede llamar por su nombre.

Lo que tapa una función local se queda dentro de su archivo. Fuera, en la ventana de comandos o en otro archivo, `mean` vuelve a ser la de MATLAB.

### 3 · La ruta: una lista de carpetas

:::{tip} Predice
El programa escribe una función, `doble.m`, en una carpeta nueva. ¿La encuentra MATLAB antes del `addpath`?
:::

```matlab
carpeta = fullfile(tempdir, "mirar23");
mkdir(carpeta);
writelines(["function y = doble(x)", "y = 2*x;", "end"], fullfile(carpeta, "doble.m"))
antes = exist("doble")
addpath(carpeta)
ahora = exist("doble")
d = doble(21)
rmpath(carpeta)
despues = exist("doble")
rmdir(carpeta, "s")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-proyectos-ruta-3.json","config":{"etiqueta":"addpath · rmpath · exist","idea":"La carpeta nueva no es la actual ni está en la ruta: MATLAB no ve doble.m. addpath la añade al principio de la ruta, y la función ya existe. rmpath la quita, y deja de existir.","titulo":"Una carpeta en la ruta"}}
```

`tempdir` es la carpeta de archivos temporales del sistema; en Linux, `/tmp/`. Dentro, el programa crea la carpeta `mirar23`, y `writelines` escribe en ella un archivo de tres líneas: una función, `doble`, como las del capítulo 5.

`exist` dice qué es un nombre para MATLAB, con un número: 0 si no lo encuentra; 1 si es una variable; 2 si es un archivo en la carpeta actual o en la ruta; 5 si es una función interna de MATLAB. Al principio, `antes` vale 0: la carpeta nueva no es la actual ni está en la ruta, y MATLAB no ve el archivo.

`addpath(carpeta)` la añade **al principio** de la ruta. Ahora `exist` da 2, y `doble(21)` da 42. `rmpath(carpeta)` la quita, y `doble` deja de existir: `despues` vuelve a ser 0. Al final, `rmdir(carpeta, "s")` borra la carpeta con lo que tiene dentro.

`path` escribe la ruta entera. En la máquina de GitHub en la que se comprueba este libro, con MATLAB solo, son 662 carpetas, casi todas de MATLAB. La carpeta actual (`pwd`) no está en la lista, pero se mira antes que ella: por eso, hasta ahora, tus funciones se encontraban solas.

Lo que hace `addpath` dura hasta que cierras MATLAB. Para que dure, `savepath` guarda la ruta, para ti y para todos tus proyectos. Mejor es que cada proyecto diga qué carpetas necesita: lo veremos en la sección 6.

### 4 · Un archivo con nombre prestado

:::{tip} Predice
Una `mean.m` que en realidad da el máximo, en una carpeta que se añade a la ruta. ¿Cuánto valen `a`, `b` y `c`?
:::

```matlab
carpeta = fullfile(tempdir, "prestado23");
mkdir(carpeta);
writelines(["function r = mean(x)", "r = max(x);", "end"], fullfile(carpeta, "mean.m"))
v = [1 2 9];
a = mean(v)
addpath(carpeta)
b = mean(v)
mia = contains(which("mean"), "prestado23")
rmpath(carpeta)
c = mean(v)
rmdir(carpeta, "s")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/23-proyectos-ruta-4.json","config":{"etiqueta":"la ruta tiene un orden","idea":"La mean de MATLAB está en una de sus carpetas de la ruta. addpath pone la carpeta nueva por delante de todas, y su mean.m se encuentra antes. which dice cuál se ejecutará. Al quitar la carpeta, vuelve la de MATLAB.","titulo":"Una mean.m por delante"}}
```

La `mean` de MATLAB es un archivo, `mean.m`, en una de sus carpetas de la ruta. Al principio, es la única: `a` vale 4.

`addpath` pone la carpeta nueva **delante** de todas. Ahora hay dos `mean.m`, y MATLAB ejecuta la primera que encuentra al recorrer la ruta: la nueva. `b` vale 9, el máximo, y nada avisa del cambio.

`which("mean")` dice qué archivo se ejecutará al escribir `mean`. Ahora es el de la carpeta `prestado23`: `mia` es verdadero. Al quitar la carpeta con `rmpath`, vuelve la de MATLAB: `c` vale 4.

`which mean -all` lista todos los `mean` que hay, en el orden en que se encuentran. El primero es el que gana, y a la función que queda detrás MATLAB la marca como tapada, *Shadowed*. Con la carpeta en la ruta, la lista empieza así:

```text
/tmp/prestado23/mean.m
MATLABROOT/toolbox/matlab/datafun/mean.m                       % Shadowed
MATLABROOT/toolbox/matlab/datatypes/datetime/@datetime/mean.m  % datetime method
```

`MATLABROOT` es la carpeta donde está instalado MATLAB. La segunda línea es la `mean` de MATLAB, tapada. Después vienen cinco más, como la tercera, que no lo están: son métodos, la `mean` de una clase, como `datetime` o las tablas. MATLAB los usa cuando el argumento es de esa clase, como los métodos del capítulo 10.

Si la carpeta se añade **al final** de la ruta, con `addpath(carpeta, "-end")`, la `mean` de MATLAB se encuentra antes, y es la que gana: da 4.

Con las funciones internas de MATLAB, como `max` o `sum`, no pasa. Un `max.m` tuyo, sea un script o una función, no las tapa, ni en la ruta ni en la carpeta actual. MATLAB avisa al añadir la carpeta a la ruta, o al entrar en ella con `cd` (*Function max has the same name as a MATLAB built-in*), y sigue usando la suya. Son las que, para `exist`, dan 5.

### 5 · Espacios de nombres

Dos funciones de dos proyectos distintos pueden llamarse igual: un `area` que calcula el área de un círculo, y otra que calcula la de un campo rectangular. Si las dos están en la ruta, solo se ejecuta la primera.

La solución es un **espacio de nombres**: una carpeta cuyo nombre empieza por `+`. Lo que hay dentro se llama con el nombre de la carpeta delante, sin el `+`, y un punto.

```text
mis_cosas/
├── +geo/
│   ├── area.m        function a = area(r)            a = pi*r^2;
│   └── perimetro.m   function p = perimetro(r)       p = 2*pi*r;
└── +campo/
    └── area.m        function a = area(largo, ancho)  a = largo*ancho;
```

```matlab
addpath("mis_cosas")
geo.area(2)
campo.area(3, 4)
```

`geo.area(2)` es el área del círculo de radio 2, 12.5664, y `campo.area(3, 4)`, la del campo de 3 por 4, 12. Las dos funciones se llaman `area`, y no chocan entre ellas, ni con `area`, la función de gráficos de MATLAB.

En la ruta va la carpeta que **contiene** a `+geo`, no `+geo`. Si se intenta añadir `+geo`, MATLAB no la añade y avisa: *Namespace directories not allowed in MATLAB path*. Y sin `mis_cosas` en la ruta, `geo.area(2)` da el error *Unable to resolve the name 'geo.area'*.

Escribir `geo.` delante de cada llamada puede cansar. `import` lo evita:

```matlab
import geo.*
perimetro(2)
area(2)
```

`import geo.*` importa todo lo que hay en `geo`: `perimetro(2)` da 12.5664, y `area(2)` es `geo.area`, 12.5664, y no la función de gráficos. Lo importado se busca justo después de las funciones locales, antes que la carpeta actual y la ruta. Con `import geo.area`, que nombra una sola función, va todavía antes: justo después de las variables.

MATLAB usa espacios de nombres para sus propias herramientas. En el capítulo anterior, `matlab.unittest.TestCase` era la clase `TestCase` del espacio `unittest`, dentro del espacio `matlab`. Hasta R2023b, estas carpetas `+` se llamaban «paquetes». [En R2024a pasaron a llamarse espacios de nombres](https://www.mathworks.com/matlabcentral/answers/2173198-are-namespaces-packages), porque la palabra «paquete» se reservó para otra cosa: la de la sección siguiente.

::::{div}
:class: afondo
### 6 · Carpetas privadas, paquetes y proyectos

**Carpetas `private`.** Una carpeta que se llama `private` no se añade a la ruta. Sus funciones solo las pueden llamar los archivos de la carpeta que la contiene. Sirve para las funciones auxiliares que nadie más debe usar.

```text
utilidades/
├── principal.m       function y = principal(x)   y = ayuda(x) + 1;
└── private/
    └── ayuda.m       function y = ayuda(x)       y = 10*x;
```

Con `utilidades` en la ruta, `principal(3)` da 31: `principal` encuentra a `ayuda` en su carpeta `private`. Pero, desde la ventana de comandos, `exist("ayuda")` da 0, y `ayuda(3)` da el error `MATLAB:UndefinedFunction`: *Undefined function 'ayuda' for input arguments of type 'double'*. La función existe, pero no para quien está fuera.

**Paquetes.** Desde R2024b, un paquete es una carpeta con código y un archivo que lo describe: `resources/mpackage.json`, con su nombre, su versión y los paquetes que necesita. `mpmcreate` crea uno a partir de una carpeta:

```text
Saludos/
└── saluda.m          function s = saluda(nombre)   s = "Hola, " + nombre + ".";
```

```matlab
pkg = mpmcreate("Saludos", "Saludos", Version="1.0.0");
```

`mpmcreate` escribe el archivo que describe el paquete, en una carpeta nueva, `resources`, dentro de `Saludos`. Empieza así:

```json
{
    "name": "Saludos",
    "version": "1.0.0",
    "id": "…",
    "displayName": "Saludos",
    "dependencies": [],
```

Además, lo instala en su sitio: la carpeta `Saludos` entra en la ruta, y `saluda("Ana")` da `"Hola, Ana."`. `pkg` es un objeto de la clase `matlab.mpm.Package`, con el nombre, la versión y si está instalado: `pkg.Installed` es verdadero. Comprobado en GitHub con MATLAB R2026b. El `id` es un identificador único, distinto cada vez.

Para usar el paquete de otro, `mpminstall` lo copia en la carpeta de complementos de MATLAB y lo añade a la ruta, con todos los paquetes de los que depende. Puede instalarlo desde una carpeta, `mpminstall("Saludos")`, o buscarlo por su nombre y su versión, `mpminstall("Saludos@1.0.0")`. `mpmlist` lista los instalados, y `mpmuninstall("Saludos")` lo quita de la ruta: escribe *Uninstallation complete*, y `saluda` deja de existir. Un paquete instalado en su sitio, como este, sigue en su carpeta: MATLAB no la borra. Desde R2026b, [los paquetes se comparten y se instalan a través de File Exchange](https://www.mathworks.com/products/new_products/release-highlights.html), la web de código de la comunidad de MATLAB.

**Proyectos.** Un proyecto es una carpeta que sabe qué necesita: qué carpetas van en la ruta mientras está abierto, qué paquetes usa y qué se ejecuta al abrirlo y al cerrarlo. Desde R2026b, todo eso puede ir en un solo archivo de texto, [`matlab.toml`](https://www.mathworks.com/help/matlab/ref/matlab.toml.html), en la carpeta del proyecto:

```toml
name = "Mirar"

[folders]
path = ["src"]

[dependencies]
Saludos = ">=1.0"
```

`proyecto = openProject("Mirar")` abre el proyecto. Comprobado en GitHub con un `matlab.toml` como este, sin la parte `[dependencies]`, y una función `triple` en `src`: mientras el proyecto estaba abierto, `triple(5)` dio 15. Al cerrarlo, con `close(proyecto)`, `src` salió de la ruta, y `exist("triple")` volvió a dar 0.

Así, quien recibe tu proyecto no tiene que saber qué carpetas añadir a la ruta ni qué instalar: abre el proyecto, y MATLAB lo prepara. Y la ruta de cada proyecto se queda en el suyo, sin mezclarse con la de los demás.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Dónde se busca | la carpeta actual y la ruta, `path` | `sys.path` | `LOAD_PATH` |
| Añadir una carpeta | `addpath(carpeta)` | `sys.path.insert(0, carpeta)` | `push!(LOAD_PATH, carpeta)` |
| ¿De dónde viene? | `which mean` | `modulo.__file__` | `@which sum([1, 2])` |
| Espacio de nombres | una carpeta `+geo`: `geo.area(2)` | un módulo: `geo.area(2)` | `module Geo … end`: `Geo.area(2)` |
| Importarlo todo | `import geo.*` | `from geo import *` | `using .Geo` |
| Solo para dentro | carpeta `private` | `_nombre` (por convención) | lo que no se exporta |
| Instalar un paquete | `mpminstall` (File Exchange) | `pip install` (PyPI) | `Pkg.add` (registro General) |
| Describir el proyecto | `matlab.toml` | `pyproject.toml` | `Project.toml` |

Comprobado aquí con Python 3.13 y Julia 1.13. Los tres describen hoy un proyecto en un archivo TOML. Y en los tres, un archivo tuyo puede tapar a uno del lenguaje: en Python, un `random.py` en tu carpeta tapa el módulo `random`. Con `python3 -c`, `random.randint(1, 6)` llamó a la función del archivo nuevo, que devolvía siempre 4.
:::

## Conexiones

- Las funciones en archivos y las funciones locales vienen de *Scripts y funciones*.
- El espacio de trabajo de cada función, de *Funciones anónimas y ámbitos*.
- `runtests` y `matlab.unittest.TestCase`, de *Errores y pruebas*.
- Las clases en su propio archivo, de *Clases propias*.

## La grieta

Hasta aquí, un programa de MATLAB es código y comentarios. El texto que explica qué hace, las fórmulas, los resultados y las figuras van por separado: en la ventana de comandos, en otra ventana o en un documento aparte. ¿Se puede tenerlo todo en un solo archivo, que se lee como un informe y se ejecuta como un programa? Es el siguiente capítulo: *Live Scripts*.

## Ejercicios

1. **Una variable llamada sum.** ¿Qué dan `sum = 10; s = sum(1)` y, después, `sum([1 2 3])`? ¿Cómo recuperas la función?

2. **Qué es cada nombre.** Sin ejecutarlo, ¿qué número da `exist` para `"pi"`, `"sum"`, `"mean"`, `"noExisteNada"` y, después de `x = 1`, para `"x"`? Compruébalo.

3. **Tu primera carpeta.** Escribe una función `cuadrado.m` en una carpeta nueva, añádela a la ruta, calcula `cuadrado(7)` y quítala de la ruta. ¿Qué da `exist("cuadrado")` antes, durante y después?

4. **Un script con nombre de función.** Guardas un script en un archivo `max.m` y añades su carpeta al principio de la ruta. ¿Qué pasa al añadirla, y al escribir `max([1 2])`? ¿Pasaría lo mismo con un `mean.m`?

5. **Delante o detrás.** Con la `mean.m` de la sección 4, ¿qué da `mean([1 2 9])` si la carpeta se añade con `addpath(carpeta, "-end")`? ¿Y si, sin añadirla a la ruta, haces `cd(carpeta)`?

6. **Un espacio de nombres propio.** Crea un espacio `conv` con una función `kmAMillas` (una milla son 1,609344 km). ¿Cuántas millas tiene un maratón, 42,195 km? ¿Cómo la llamas sin escribir `conv.` delante?

::::{div}
:class: afondo
7. **Lo privado.** Con la carpeta `utilidades` de la sección 6 en la ruta, ¿por qué `principal(3)` funciona y `ayuda(3)` no? ¿Qué tendrías que cambiar para poder llamar a `ayuda` desde fuera, y por qué quizá no deberías?

8. **Tu matlab.toml.** Escribe el `matlab.toml` de un proyecto que se llama `Analisis`, pone en la ruta las carpetas `src` y `utilidades`, y necesita el paquete `Saludos` en una versión 1.2 o posterior.
::::

## Solucionario

1. `s` vale 10: `sum(1)` es la primera casilla de la variable `sum`. `sum([1 2 3])` da el error *Index exceeds the number of array elements. Index must not exceed 1.*: pide tres casillas de una variable que tiene una. `clear sum` borra la variable, y `sum([1 2 3])` vuelve a dar 6.

2. `pi` da 5 y `sum`, 5: son funciones internas de MATLAB. `mean` da 2, porque es un archivo, `mean.m`, en la ruta. `noExisteNada` da 0, y `x`, después de `x = 1`, da 1: es una variable.

3. Como en la sección 3:

   ```matlab
   carpeta = fullfile(tempdir, "mias");
   mkdir(carpeta);
   writelines(["function y = cuadrado(x)", "y = x^2;", "end"], fullfile(carpeta, "cuadrado.m"))
   exist("cuadrado")       % 0
   addpath(carpeta)
   exist("cuadrado")       % 2
   cuadrado(7)             % 49
   rmpath(carpeta)
   exist("cuadrado")       % 0
   ```

4. Al añadir la carpeta, MATLAB avisa: *Function max has the same name as a MATLAB built-in. We suggest you rename the function to avoid a potential name conflict.* Y `max([1 2])` sigue dando 2: `max` es una función interna, y a esas no las tapa un archivo. Con un `mean.m` sí pasaría: `mean` es un archivo de MATLAB, y el tuyo se encontraría antes, como en la sección 4. Por eso un script no debe llamarse como una función: si no tapa a la de MATLAB, MATLAB no lo ejecuta por su nombre; y si la tapa, rompe todo lo que la usa.

5. Con `"-end"`, la carpeta va al final de la ruta, y la `mean` de MATLAB se encuentra antes: da 4. Con `cd(carpeta)`, la carpeta actual se mira antes que la ruta, y gana la `mean.m` de la carpeta: da 9. Al volver a la carpeta de antes, vuelve la de MATLAB.

6. Una carpeta `+conv`, dentro de una carpeta que está en la ruta, con el archivo `kmAMillas.m`:

   ```matlab
   function m = kmAMillas(km)
       m = km / 1.609344;
   end
   ```

   `conv.kmAMillas(42.195)` da 26.2188 millas. Si creas la carpeta `+conv` desde un programa en marcha, y su carpeta ya estaba en la ruta, puede que MATLAB no la vea hasta que le pidas que vuelva a leer la ruta, con `rehash`. Para llamarla sin el prefijo, `import conv.kmAMillas` (o `import conv.*`) y después `kmAMillas(42.195)`.

::::{div}
:class: afondo
7. `principal` está en `utilidades`, que está en la ruta, y busca a `ayuda` en su propia carpeta `private`. La ventana de comandos no tiene carpeta `private`: para ella, `ayuda` no existe. Para llamarla desde fuera, habría que sacar `ayuda.m` de `private` y dejarla en `utilidades`. Pero entonces cualquiera podría usarla, y cambiarla más adelante rompería el código de otros. Lo que está en `private` se puede cambiar sin preguntar a nadie.

8. Una solución, con los nombres de las tablas de la documentación de `matlab.toml`:

   ```toml
   name = "Analisis"

   [folders]
   path = ["src", "utilidades"]

   [dependencies]
   Saludos = ">=1.2"
   ```
::::
