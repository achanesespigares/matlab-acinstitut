---
title: Live Scripts
subtitle: Código, texto, fórmulas y resultados en un solo archivo, que se lee como un informe y se ejecuta como un programa
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Hasta aquí, un programa de MATLAB es código con comentarios. Los resultados salen en la ventana de comandos, y las figuras, en su propia ventana. Si hay que explicar qué hace el programa, con fórmulas y gráficas, la explicación va aparte, en otro documento, y hay que copiar en él cada resultado a mano.

En el capítulo 5 aprendiste a escribir scripts, y en el anterior, a ordenarlos en carpetas y proyectos. Este libro hace algo parecido a lo que queremos: cada visualizador pone el resultado de una línea al lado de esa línea.

## La pregunta

¿Se puede tener en un solo archivo el código, el texto que lo explica, las fórmulas, los resultados y las figuras? ¿Puede el lector cambiar un dato con un deslizador y ver el resultado nuevo? ¿Y cómo se guarda todo eso para que se pueda comparar con `git` y mandar como un PDF?

## La idea

Un **Live Script** es un script de MATLAB que también es un documento. Se abre en el **Live Editor**, que enseña el texto con formato, las fórmulas y, al lado de cada línea, lo que esa línea escribe o dibuja. El código se reparte en **secciones**, separadas por `%%`, y cada sección se puede ejecutar por separado.

Desde R2025a, un Live Script se puede guardar como un archivo `.m` de texto, en el que el texto y las fórmulas van en comentarios especiales, `%[text]`. Para MATLAB, al ejecutarlo, es un script como los de siempre. [Desde R2026b, es el formato que MATLAB usa de serie](https://www.mathworks.com/help/matlab/matlab_prog/live-script-file-format.html).

:::{important} Un documento que se puede volver a ejecutar
En un Live Script, los resultados salen del código, no se copian a mano: si cambian los datos, se vuelve a ejecutar y el informe se actualiza solo. Pero el Live Editor deja ejecutar las secciones en cualquier orden, y lo que ves puede no ser lo que daría el archivo de arriba abajo. Antes de compartirlo, ejecútalo entero.
:::

## Construcción

### 1 · Un script que se lee

:::{tip} Predice
Las líneas que empiezan por `%[text]` serán, en el Live Editor, títulos y párrafos. ¿Cambian en algo lo que calcula el programa?
:::

```matlab
%[text] # Temperaturas de una semana
%[text] Las máximas de cada día, en grados.
t = [14 16 15 19 21 18 17];
%%
%[text] ## La media y el día más caluroso
media = mean(t)
[maxima, dia] = max(t)
%%
%[text] ## La gráfica
plot(t, "-o")
xlabel("Día"), ylabel("°C")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/24-live-scripts-1.json","config":{"etiqueta":"%[text] · %% · salidas","idea":"Las líneas %[text] son el texto del documento: para MATLAB son comentarios, y no se ejecutan. %% separa las secciones. Cada resultado y la gráfica salen junto a la línea que los produce, como en el Live Editor.","titulo":"Un informe que se ejecuta"}}
```

Para MATLAB, las líneas `%[text]` son comentarios: no se ejecutan, y el programa calcula lo mismo que sin ellas. Para el Live Editor son el texto del documento. Una línea `%[text] # …` es un título; con `##`, un subtítulo; sin almohadillas, un párrafo. Las negritas, las cursivas y los enlaces se escriben como aquí, en Markdown.

`%%`, solo en su línea, separa las **secciones**. Aquí hay tres: los datos, los cálculos y la gráfica.

Lo demás es el script de siempre. `media` vale 17.1429, y `max` devuelve dos cosas: la temperatura más alta, 21, y el día en que se dio, el 5. En el Live Editor, cada resultado sale a la derecha de su línea, o debajo de ella, y la gráfica, debajo de su sección, dentro del documento, no en otra ventana. Es lo que hace el visualizador de este libro.

Una fórmula va entre dos `$` dentro de una línea `%[text]`, escrita en LaTeX: `$\\bar{t} = \\frac{1}{n} \\sum t_i$` se ve como la media, $\bar{t} = \frac{1}{n} \sum t_i$. En el archivo, cada `\` va doble.

### 2 · Un deslizador es un número

:::{tip} Predice
En el Live Editor, el `3` de la primera línea se ve como un deslizador que va de 1 a 10. Si lo llevas a 5, ¿qué hace MATLAB con esa línea?
:::

```matlab
f = 3; %[control:slider:5c1e]{"position":[5,6]}
x = linspace(0, 1, 200);
y = sin(2*pi*f*x);
picos = sum(islocalmax(y))
plot(x, y)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/24-live-scripts-2.json","config":{"etiqueta":"un control","idea":"Para MATLAB, el deslizador es solo el 3 de la primera línea: lo que va detrás es un comentario. Al mover el deslizador, el Live Editor escribe el número nuevo en su sitio y vuelve a ejecutar la sección.","titulo":"Un deslizador para la frecuencia"}}
```

Para MATLAB, la primera línea es `f = 3;`, y lo que va detrás es un comentario. Una onda de frecuencia 3 sube y baja 3 veces entre 0 y 1: `islocalmax` marca sus máximos, y `picos` los cuenta. Da 3.

Para el Live Editor, el comentario `%[control:slider:5c1e]` dice que el número que hay entre las columnas 5 y 6 de la línea se ve como un **deslizador**, y `5c1e` es su nombre. Cómo es el deslizador, de dónde a dónde va y qué se ejecuta al moverlo se guarda al final del archivo:

```text
%[control:slider:5c1e]
%   data: {"defaultValue":3,"label":"Frecuencia","max":10,"min":1,"run":"Section","runOn":"ValueChanged","step":1}
```

Al llevar el deslizador a 5, el Live Editor escribe `5` en el sitio del `3` y, como dice `"run":"Section"`, vuelve a ejecutar la sección. Hay controles de otras clases: casillas, listas desplegables, campos de texto y botones. Todos funcionan igual: un valor escrito en el código, que el control cambia por ti.

### 3 · Una sección ejecutada dos veces

:::{tip} Predice
Ejecutas la sección 1 y, después, la sección 2 dos veces seguidas, como si pulsaras dos veces *Run Section*. ¿Cuánto vale `total` al final?
:::

```matlab
%% Sección 1: los datos
compras = [12 30 8];
total = 0;
%% Sección 2: sumar
for c = compras
    total = total + c;
end
total
%% Sección 2, otra vez
for c = compras
    total = total + c;
end
total
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/24-live-scripts-3.json","config":{"columnas":["c","total"],"etiqueta":"secciones y estado","idea":"Todas las secciones comparten el mismo espacio de trabajo. La sección 2 suma a lo que ya haya en total: la segunda vez parte de 50, no de 0, y da 100.","titulo":"El total que crece solo"}}
```

Todas las secciones de un Live Script comparten el mismo espacio de trabajo. La sección 2 no empieza desde cero: suma a lo que ya haya en `total`. La primera vez parte de 0 y da 50; la segunda, parte de 50 y da 100.

Ejecutado entero, de arriba abajo, el archivo da 50. Pero quien ha ido ejecutando secciones sueltas, cambiando cosas y volviendo atrás, ve en la pantalla un 100. Ese resultado no sale de ninguna lectura del archivo.

Hay dos remedios. El primero, que cada sección prepare lo que necesita: si `total = 0;` va al principio de la sección 2, da 50 todas las veces. El segundo, antes de compartir el documento, *Run All*, ejecutarlo entero. Mejor todavía, con el espacio de trabajo vacío: si la sección 2 usa algo que solo creaba una sección que ya has borrado, lo sabrás entonces, y no cuando lo abra otro.

### 4 · Del Live Script al informe

Un Live Script se puede convertir en un documento para quien no tiene MATLAB. `export` lo hace desde el código, y `Run=true` lo ejecuta antes, para que el documento lleve los resultados de ahora:

```matlab
export("temperaturas.m", "temperaturas.pdf", Run=true)
export("temperaturas.m", "temperaturas.html", Run=true)
export("temperaturas.m", "temperaturas.md", Format="markdown", Run=true)
```

En la máquina de GitHub en la que se comprueba este libro, con MATLAB R2026b y sin escritorio, `export` escribió los siete formatos que admite: PDF, HTML, Word (`"docx"`), LaTeX, Markdown, un script `.m` y un cuaderno de Jupyter (`"ipynb"`).

Así empieza el Markdown que escribe `export` con el Live Script de la sección 1:

````text
# Temperaturas de una semana

Las máximas de cada día, en grados.

```matlab
t = [14 16 15 19 21 18 17];
```

# La media y el día más caluroso
```matlab
media = mean(t)
```

```matlabTextOutput
media = 17.1429
```
````

El texto sale como Markdown, y una fórmula, con sus `$`. Cada trozo de código va en un bloque `matlab`, y su resultado, debajo, en un bloque `matlabTextOutput`. La gráfica va en un archivo aparte, `figure_0.png`, en una carpeta junto al documento. Dos detalles: el subtítulo `##` sale como `#`, del mismo nivel que el título; y un deslizador sale como lo que es para MATLAB, `f = 3;`.

`export` también convierte el Live Script en un script normal, sin el texto: con `Format="m"`, los títulos pasan a ser secciones con nombre, `%% La media y el día más caluroso`, y los párrafos, comentarios. Es el formato de `publish`, del que habla la sección siguiente.

::::{div}
:class: afondo
### 5 · El archivo por dentro

**Dónde van los resultados.** El Live Editor guarda en el archivo lo último que escribió cada línea, para que al abrirlo se vea sin ejecutarlo. Cada línea con un resultado lleva al final una marca, como `%[output:3ffe5f06]`, y el resultado va al final del archivo, después de `%[appendix]{"version":"1.0"}`, en bloques separados por `%---`. Allí van también los controles y los datos de la vista. Las figuras se guardan como imágenes, escritas como texto en Base64, [lo que hace crecer mucho el archivo](https://www.mathworks.com/help/matlab/matlab_prog/plain-text-file-format-for-live-scripts.html).

Si se cambian las líneas a mano, en otro editor, hay que respetar esas marcas. Un archivo con la estructura rota puede no abrirse bien en el Live Editor.

**Para `git`.** Un `.m` de texto se compara línea a línea, como cualquier otro código. Para que las diferencias sean solo las del código y el texto, se puede pedir a MATLAB que no guarde las salidas: en *Settings*, *MATLAB › Editor/Debugger › Saving*, desmarca *Save output to file*. Así, ejecutar el archivo no lo cambia.

**El formato de antes, `.mlx`.** Hasta R2025a, los Live Scripts se guardaban como `.mlx`, que [es un archivo comprimido, una extensión del formato ZIP](https://www.mathworks.com/help/matlab/matlab_prog/live-script-file-format.html), y no un texto. `git` no puede enseñar qué ha cambiado dentro, y dos personas que cambian el mismo `.mlx` no pueden juntar sus cambios línea a línea. Un `.mlx` se pasa a texto con *Save As* y el tipo *MATLAB Live Code File (UTF-8) (\*.m)*.

**Antes de los Live Scripts, `publish`.** Un script de siempre, con secciones `%%` y comentarios, también se puede convertir en un informe: `publish("clasico.m", "html")` lo ejecuta y escribe una página con el código, los comentarios como texto y los resultados. En GitHub, `publish` escribió `clasico.html`, con el título de la sección y el resultado, `s = 15`. Para un documento nuevo, un Live Script es más cómodo: lo que ves mientras escribes es lo que exportas.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Documento que se ejecuta | Live Script | cuaderno de Jupyter | cuaderno de Pluto (o Jupyter) |
| Archivo | `.m` de texto (desde R2025a) o `.mlx` | `.ipynb` (JSON) | `.jl` de Julia (Pluto) |
| Texto con formato | `%[text]`, en Markdown | celdas de Markdown | `md"…"` |
| Partes que se ejecutan solas | secciones, `%%` | celdas | celdas |
| Si una parte cambia | se ejecuta esa sección | se ejecuta esa celda | se ejecutan **todas** las que dependen de ella |
| Controles | `%[control:slider:…]` | `ipywidgets` | `@bind` con `PlutoUI` |
| Exportar | `export`: PDF, HTML, Word, LaTeX, Markdown, Jupyter | `jupyter nbconvert` | HTML y PDF desde Pluto |

Comprobado con la documentación de cada uno. La fila que más importa es la de los cambios. En MATLAB y en Jupyter, el problema de la sección 3 existe: cada parte se ejecuta cuando tú lo dices, y el estado puede no corresponder a ningún orden del archivo. Pluto lo evita de raíz: sabe qué celdas usan cada variable y, al cambiar una, vuelve a ejecutar todas las que dependen de ella.
:::

## Conexiones

- Los scripts y las secciones `%%`, de *Scripts y funciones*.
- Las figuras que salen junto a su código, de *Gráficos*.
- Guardar el archivo como texto para compararlo y ordenarlo en un proyecto, de *Proyectos, paquetes y la ruta*.
- Ejecutar el documento entero antes de compartirlo es la misma idea que ejecutar las pruebas antes de cambiar nada, de *Errores y pruebas*.

## La grieta

Un Live Script deja ver qué hace el código. No dice cuánto tarda. Una sección que se ejecuta cada vez que mueves un deslizador tiene que ir rápido, y un análisis con millones de datos puede tardar minutos. ¿Dónde se va el tiempo de un programa? ¿Cómo se mide, sin adivinar? ¿Y se pueden repartir los cálculos entre los núcleos del ordenador? Es el siguiente capítulo: *Rendimiento y paralelismo*.

## Ejercicios

1. **Comentario o código.** En un Live Script en texto plano, ¿qué hace MATLAB con la línea `%[text] x = 5`? ¿Y con `x = 5 % [text]`?

2. **Tu primer informe.** Escribe un Live Script en texto plano con un título, un párrafo, una sección que cree un vector de notas y otra que calcule la media y dibuje las notas con `bar`. Ejecútalo.

3. **Una fórmula.** ¿Cómo se escribe, en una línea `%[text]`, la fórmula del área del círculo, $A = \pi r^2$?

4. **Lo que hay detrás del deslizador.** En la sección 2, el deslizador va de 1 a 10 de 1 en 1. ¿Qué tendrías que cambiar en el archivo para que fuera de 0.5 a 5, de 0.5 en 0.5, y empezara en 2?

5. **Arregla la sección 2.** Reescribe la sección 3 para que `total` dé 50 aunque se ejecute la sección 2 cien veces seguidas.

6. **Exportar.** ¿Qué orden convierte `temperaturas.m` en un PDF con los resultados de ahora, sin el código, para enseñárselo a alguien que solo quiere ver el informe?

::::{div}
:class: afondo
7. **Dos personas, un informe.** Ana y Luis cambian a la vez el mismo Live Script: Ana, un párrafo; Luis, una línea de código. ¿Por qué con un `.m` de texto `git` puede juntar los dos cambios, y con un `.mlx` no? ¿Y por qué conviene no guardar las salidas en el archivo?

8. **Pluto frente a MATLAB.** En Pluto, cada celda vuelve a ejecutarse cuando cambia algo de lo que depende. ¿Qué pasaría en Pluto con el programa de la sección 3? ¿Qué cuesta ese comportamiento?
::::

## Solucionario

1. `%[text] x = 5` es un comentario: MATLAB no hace nada, y el Live Editor lo enseña como un párrafo que dice «x = 5». `x = 5 % [text]` es código: crea `x`, y lo que va detrás de `%` es un comentario normal, porque la marca solo cuenta al principio de la línea.

2. Una solución:

   ```matlab
   %[text] # Notas del grupo
   %[text] Las notas del primer parcial.
   notas = [6.5 8 4.5 7 9 5.5];
   %%
   %[text] ## La media y la gráfica
   media = mean(notas)
   bar(notas)
   ```

   `media` vale 6.7500.

3. `%[text] $A = \\pi r^2$`, con la barra doble en el archivo. En el Live Editor se ve como una fórmula.

4. En el bloque del final del archivo, `"min":0.5`, `"max":5`, `"step":0.5` y `"defaultValue":2`, y en el código, `f = 2;`. Si el número cambia de ancho, también cambian las columnas de `"position"`.

5. Basta con que la sección 2 empiece desde cero:

   ```matlab
   %% Sección 2: sumar
   total = 0;
   for c = compras
       total = total + c;
   end
   total
   ```

   Ahora la sección 2 solo depende de `compras`, que no cambia, y da 50 cada vez.

6. `export("temperaturas.m", "temperaturas.pdf", Run=true, HideCode=true)`. Cuidado: los controles se guardan como código, y con `HideCode=true` tampoco salen.

::::{div}
:class: afondo
7. Un `.m` de texto se compara línea a línea: el párrafo de Ana y la línea de Luis son líneas distintas, y `git` junta los dos cambios solo. Un `.mlx` es un archivo comprimido: para `git` es un bloque de bytes, y solo puede quedarse con una de las dos versiones. Las salidas guardadas, sobre todo las figuras en Base64, cambian cada vez que alguien ejecuta el archivo: llenan cada cambio de diferencias que no son de nadie, y provocan conflictos.

8. Pluto sabe que el bucle usa `compras` y `total`, y lo vuelve a ejecutar cuando cambia alguna. Pero Pluto no deja que dos celdas asignen la misma variable, como hacen aquí las secciones 1 y 2 con `total`: habría que reescribirlo, por ejemplo con `total = sum(compras)` en una sola celda. A cambio, el resultado siempre es el que daría el archivo entero. El precio: cada cambio puede poner en marcha muchas celdas, y un cálculo lento se repite aunque no lo pidas.
::::
