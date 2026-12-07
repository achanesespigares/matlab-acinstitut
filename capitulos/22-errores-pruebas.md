---
title: Errores y pruebas
subtitle: Qué hacer cuando algo falla, y cómo saber que tu código sigue haciendo lo que debe
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Hasta ahora, un error detenía el programa. En el capítulo 5, el bloque `arguments` rechazaba un argumento negativo; en el 10, la clase `Cuenta` se negaba a dejar el saldo en números rojos con su propio error, `Cuenta:sinSaldo`. En los dos casos, MATLAB escribía el mensaje en rojo, y lo que quedaba debajo no se ejecutaba.

Y en el capítulo anterior, comprobar un resultado dejó de ser mirar si era igual al esperado: había que mirar si estaba cerca. Hasta ahora, esas comprobaciones las hacíamos a mano, una vez, al escribir el capítulo.

## La pregunta

¿Puede un programa seguir adelante cuando una línea falla? ¿Cómo se lanza un error propio, con un mensaje que explique qué ha pasado? ¿Y cómo se comprueba, sin hacerlo a mano cada vez, que una función sigue dando lo que debe después de cambiarla?

## La idea

Un **error** en MATLAB es un objeto, de la clase `MException`. Lleva un **identificador**, como `MATLAB:badsubscript`, que dice qué clase de error es, y un **mensaje** para las personas. `error(...)` lo lanza; `try` y `catch` lo capturan: si una línea del `try` falla, el programa no se detiene, sino que salta al `catch`, con el error guardado en una variable.

Una **prueba** es código que comprueba código. Llama a una función con datos cuyo resultado ya se conoce, y avisa si no sale. Escritas en un archivo, las pruebas se ejecutan todas con una orden, `runtests`, cada vez que cambias algo.

:::{important} Un error es un dato, y una prueba es una pregunta que se repite
Con `try` y `catch`, un error deja de ser el final del programa: es un objeto con nombre y mensaje, y el programa decide qué hacer con él. Captura solo los errores que sabes tratar; los demás, deja que detengan el programa. Y lo que compruebes a mano una vez, escríbelo como prueba: así se comprobará solo, siempre.
:::

## Construcción

### 1 · Un error es un objeto

:::{tip} Predice
`v` tiene 3 casillas y se pide la quinta. ¿Llega el programa a escribir «El programa sigue»?
:::

```matlab
v = [3 5 7];
try
    x = v(5);
catch e
    id = e.identifier
    msg = e.message
end
disp("El programa sigue")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errores-pruebas-1.json","config":{"etiqueta":"try · catch · MException","idea":"v(5) da un error, pero está dentro de un try: el programa no se detiene, salta al catch. e es el error, un objeto MException, con su identificador y su mensaje. Después del end, el programa sigue.","titulo":"Un error que no detiene nada"}}
```

`v(5)` da el error de siempre: *Index exceeds the number of array elements*. Pero está dentro de un `try`. MATLAB no se detiene: abandona el `try` en esa línea, sin crear `x`, y salta al `catch`. Allí, `e` guarda el error.

`e` es un objeto de la clase `MException`, con dos propiedades que importan. `e.identifier` es `'MATLAB:badsubscript'`: el nombre del error, pensado para que lo lea un programa. `e.message` es el texto que MATLAB habría escrito en rojo, pensado para las personas. Después del `end`, el programa sigue: la última línea escribe «El programa sigue».

Si el `try` no da ningún error, el `catch` no se ejecuta.

### 2 · Lanzar tus propios errores

```matlab
r1 = raiz(9)
try
    r2 = raiz(-4)
catch e
    disp(e.identifier)
    disp(e.message)
end

function r = raiz(x)
    if x < 0
        error("raiz:negativo", "No hay raíz real de %g.", x)
    end
    r = sqrt(x);
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errores-pruebas-2.json","config":{"etiqueta":"error con identificador","idea":"raiz comprueba su argumento y, si es negativo, lanza su propio error. El error sale de la función, que no termina, y llega al catch del programa principal. r2 no llega a crearse.","titulo":"Una función que se niega"}}
```

`raiz` comprueba su argumento antes de calcular. Con 9, devuelve 3. Con −4, llama a `error`, que lanza un error y termina la función en ese momento: no llega a `sqrt`, ni a su `end`, ni devuelve nada. Por eso `r2` no llega a crearse.

`error` recibe un **identificador**, `"raiz:negativo"`, y un mensaje, que puede llevar huecos como los de `fprintf`: `%g` se cambia por el valor de `x`, y el mensaje queda «No hay raíz real de -4.». El identificador tiene dos partes separadas por dos puntos: de dónde viene el error y qué ha pasado. Es el que MATLAB pone a sus propios errores, como `MATLAB:badsubscript`.

El error sale de la función y sube a quien la llamó, el programa principal, donde lo espera el `catch`. Sin el `try`, habría detenido el programa entero, como en el capítulo 10.

### 3 · Capturar solo lo que sabes tratar

:::{tip} Predice
Tres datos: `"7"`, `"x"` y `4`. ¿Cuánto vale `total` al final?
:::

```matlab
datos = {"7", "x", 4};
total = 0;
for k = 1:numel(datos)
    try
        total = total + numero(datos{k});
    catch e
        if strcmp(e.identifier, "numero:noEsNumero")
            fprintf("Salto el dato %d: %s\n", k, e.message)
        else
            rethrow(e)
        end
    end
end
total

function n = numero(d)
    if isnumeric(d)
        n = d;
    else
        n = str2double(d);
        if isnan(n)
            error("numero:noEsNumero", "'%s' no es un número.", d)
        end
    end
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errores-pruebas-3.json","config":{"columnas":["k","total"],"etiqueta":"catch selectivo · rethrow","fila_en":3,"idea":"El catch mira el identificador del error. Si es el de un dato que no es un número, avisa y sigue con el siguiente. Cualquier otro error lo vuelve a lanzar con rethrow, para no esconderlo.","titulo":"Saltar los datos malos"}}
```

`numero` convierte un dato en número: el `4` ya lo es, y `"7"` se convierte con `str2double`. Con `"x"` da `NaN`, y la función lanza su error, `numero:noEsNumero`.

El `catch` no lo trata todo igual: primero mira el identificador. Si es el de un dato que no es un número, escribe un aviso y el bucle sigue con el siguiente dato. Al final, `total` vale `11`: el 7 y el 4.

Si fuera **otro** error, uno que no esperamos, `rethrow(e)` lo vuelve a lanzar tal cual, y el programa se detiene. Es la diferencia entre tratar un error y esconderlo. Un `catch` que lo captura todo y no dice nada hace que un fallo de verdad pase desapercibido.

### 4 · Comprobar con assert

:::{tip} Predice
¿Cuánto da `media([])`, la media de un vector vacío? ¿Pasa la última comprobación?
:::

```matlab
media = @(v) sum(v) / numel(v);
assert(media([2 4 6]) == 4)
assert(abs(media([0.1 0.2 0.3]) - 0.2) < 1e-12)
m = media([])
assert(m == 0, "media([]) da %g, no 0", m)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/22-errores-pruebas-4.json","config":{"etiqueta":"assert","idea":"assert comprueba que algo es verdadero. Si lo es, el programa sigue sin decir nada. Si no, lanza un error con el mensaje que le des. La media de un vector vacío es 0/0, NaN, y la última comprobación falla.","titulo":"Comprobaciones que hablan solo si fallan"}}
```

`assert` es la prueba más sencilla: comprueba que una condición es verdadera. Si lo es, no dice nada, y el programa sigue. La segunda usa una tolerancia, como en el capítulo anterior: la media de 0.1, 0.2 y 0.3 no da exactamente 0.2.

La media de un vector vacío es 0/0: `m` es `NaN`. Y `NaN == 0` es falso, así que la última comprobación falla: `assert` lanza un error con el mensaje que le hemos dado, y el programa se detiene en esa línea.

Un detalle: un `assert` con mensaje propio lanza un error **sin identificador** (`e.identifier` es un texto vacío); sin mensaje, su identificador es `MATLAB:assertion:failed`.

¿Es un fallo de `media`, o de la prueba? Depende de lo que decidamos que debe hacer `media([])`: dar `NaN`, dar 0, o dar un error claro. Escribir la prueba obliga a decidirlo. Es una de sus virtudes: las preguntas incómodas salen antes de que las encuentre otro.

### 5 · Pruebas que se ejecutan solas

Un `assert` suelto se ejecuta una vez. Para que las comprobaciones se repitan cada vez que cambias algo, se guardan en un archivo de **pruebas**. El más sencillo es un script con una sección `%%` por prueba. Por convención, su nombre empieza o acaba por `test`: así `runtests` lo reconoce como un archivo de pruebas cuando las busca en una carpeta.

```matlab
% mediaTest.m
media = @(v) sum(v) / numel(v);

%% Enteros
assert(media([2 4 6]) == 4)

%% Decimales con tolerancia
assert(abs(media([0.1 0.2 0.3]) - 0.2) < 1e-12)

%% Un solo valor
assert(media(7) == 7)

%% Sin datos
assert(media([]) == 0)
```

Lo que va antes de la primera sección se ejecuta antes de cada prueba. Después, `resultados = runtests("mediaTest")` ejecuta las cuatro, cada una por separado: que una falle no impide que se ejecuten las demás. Mientras tanto, MATLAB escribe un punto por cada prueba, el detalle de cada fallo y, al final, un resumen con las que no han pasado (*Failure Summary*). El nombre de cada prueba sale del título de su sección, sin espacios: `mediaTest/Enteros`, `mediaTest/DecimalesConTolerancia`… (MATLAB cambia por `_` las letras con acento, así que conviene titularlas sin ellas).

`resultados` es un vector con un elemento por prueba: su nombre, si ha pasado (`Passed`), si ha fallado (`Failed`) y cuánto ha tardado. `table(resultados)` los enseña como una tabla. Aquí pasan 3 de 4. La que no pasa es `mediaTest/SinDatos`, la misma comprobación que fallaba en la sección anterior; el resumen la marca como *Errored*, porque en un script de pruebas un `assert` que falla es un error.

El orden de trabajo de un profesional es este: antes de cambiar una función, ejecutar sus pruebas; después de cambiarla, ejecutarlas otra vez. Si alguna que pasaba ahora falla, el cambio ha roto algo, y lo sabes en segundos, no semanas después.

::::{div}
:class: afondo
### 6 · Pruebas con una clase

Para proyectos más grandes, MATLAB tiene un marco de pruebas completo, `matlab.unittest`. Cada archivo de pruebas es una clase que hereda de `matlab.unittest.TestCase`, y cada método del bloque `methods (Test)` es una prueba. En lugar de `assert`, cada prueba usa los métodos de su argumento, que dicen mejor qué se esperaba.

Aquí, la media va en una clase con un método estático, y decide qué hacer con el vector vacío: dar un error claro.

```matlab
classdef Estadistica
    methods (Static)
        function m = media(v)
            if isempty(v)
                error("Estadistica:vacio", "No hay media de un vector vacío.")
            end
            m = sum(v) / numel(v);
        end
    end
end
```

```matlab
classdef EstadisticaTest < matlab.unittest.TestCase
    methods (Test)
        function enteros(prueba)
            prueba.verifyEqual(Estadistica.media([2 4 6]), 4)
        end
        function decimales(prueba)
            prueba.verifyEqual(Estadistica.media([0.1 0.2 0.3]), 0.2, "AbsTol", 1e-12)
        end
        function vacio(prueba)
            prueba.verifyError(@() Estadistica.media([]), "Estadistica:vacio")
        end
    end
end
```

`verifyEqual(real, esperado)` compara dos valores, y con `"AbsTol"` (o `"RelTol"`) admite una tolerancia: es la comparación del capítulo anterior, ya hecha. `verifyError` comprueba lo contrario de lo habitual: que la función **sí** dé un error, y precisamente el que tiene ese identificador. Por eso los identificadores importan: con ellos, una prueba distingue el error que esperabas de cualquier otro.

`runtests("EstadisticaTest")` ejecuta los tres métodos, y los tres pasan: MATLAB escribe tres puntos y ningún resumen de fallos. Si una comparación falla, el informe dice qué valor salió, cuál se esperaba y en cuánto se pasa de la tolerancia. Y `runtests`, sin nada entre los paréntesis, ejecuta todas las pruebas de la carpeta actual: así se comprueba un proyecto entero con una sola orden.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Capturar | `try … catch e … end` | `try: … except Exception as e:` | `try … catch e … end` |
| Lanzar | `error("raiz:negativo", "…")` | `raise ValueError("…")` | `error("…")` o `throw(DomainError(x))` |
| Qué clase de error es | el identificador, un texto | la clase de la excepción | el tipo de la excepción |
| Volver a lanzar | `rethrow(e)` | `raise` | `rethrow()` |
| Hacer algo siempre al salir | `onCleanup` | `finally` | `finally` |
| Comprobación rápida | `assert(cond, "…")` | `assert cond, "…"` | `@assert cond "…"` |
| Pruebas | `matlab.unittest`, `runtests` | `pytest` (fuera del lenguaje) o `unittest` | `Test`: `@testset`, `@test` |
| Igual con tolerancia | `verifyEqual(a, b, "AbsTol", 1e-12)` | `a == pytest.approx(b)` | `@test a ≈ b atol=1e-12` |
| Esperar un error | `verifyError(f, "id")` | `pytest.raises(ValueError)` | `@test_throws DomainError f()` |

Comprobado aquí con Python 3.13, pytest y Julia 1.13. La gran diferencia es cómo se dice qué clase de error es: Python y Julia usan una **clase** o un **tipo** por cada error, y MATLAB un **texto**, el identificador. MATLAB no tiene `finally`: lo que deba hacerse siempre, falle o no, se deja a un objeto `onCleanup`, que hace su trabajo cuando desaparece.
:::

## Conexiones

- Los errores de validación del bloque `arguments` vienen de *Scripts y funciones*.
- El error con identificador `Cuenta:sinSaldo`, de *Clases propias*.
- `str2double` y su `NaN`, de *Texto char y string*.
- Las tolerancias de `verifyEqual`, de *Precisión y tipos numéricos*.

## La grieta

`runtests("EstadisticaTest")` encontró la clase de pruebas, y la clase encontró a `Estadistica`, sin decirle a ninguna dónde estaba la otra. ¿Cómo sabe MATLAB dónde buscar un archivo? ¿Qué pasa si dos archivos se llaman igual, o si una variable se llama como una función? ¿Y cómo se reparte un proyecto en carpetas, para que otros lo puedan usar? Es el siguiente capítulo: *Proyectos, paquetes y la ruta*.

## Ejercicios

1. **El catch que no llega.** ¿Qué escribe este programa: `try, x = 1 + 1, catch, disp("Error"), end`?

2. **Cuál es cuál.** ¿Qué identificadores tienen estos errores: `[1 2] * [3 4]`, `undefinedFunction(3)` y `ones(2, 3) + ones(3, 2)`? Captúralos con `try`/`catch` y escribe `e.identifier`.

3. **Tu propio error.** Escribe una función `edad = pideEdad(n)` que lance el error `pideEdad:fueraDeRango` si `n` no está entre 0 y 130, con un mensaje que diga el valor. Pruébala con 40 y con 200.

4. **Esconder un fallo.** ¿Qué tiene de malo este código? `try, resultado = calcula(datos); catch, resultado = 0; end`

5. **Arregla media.** Decide qué debe devolver `media([])` y cambia la función anónima para que pase la última prueba de la sección 5 (o cambia la prueba). ¿Qué escoges, y por qué?

6. **Assert con tolerancia.** ¿Pasa `assert(0.1 + 0.2 == 0.3)`? Escríbelo para que pase, de dos maneras.

::::{div}
:class: afondo
7. **Una prueba que falla.** Añade a `EstadisticaTest` un método `unNumero` que compruebe que la media de `7` es `7`, y otro, `mal`, que compruebe que la media de `[1 2]` es `1`. ¿Qué dice `runtests`?

8. **Siempre al salir.** Una función abre un archivo con `fopen` y lo cierra al final con `fclose`. Si a mitad da un error, el archivo se queda abierto. ¿Cómo lo arregla `limpieza = onCleanup(@() fclose(fid))`?
::::

## Solucionario

1. Escribe `x = 2`. Si el `try` no da ningún error, el `catch` no se ejecuta.

2. `[1 2] * [3 4]` da `MATLAB:innerdim` (las dimensiones no encajan para multiplicar matrices); `undefinedFunction(3)`, `MATLAB:UndefinedFunction`; y `ones(2, 3) + ones(3, 2)`, `MATLAB:sizeDimensionsMustMatch` (los tamaños no son compatibles). Con `try, [1 2] * [3 4], catch e, disp(e.identifier), end`, uno a uno.

3. Una solución:

   ```matlab
   function edad = pideEdad(n)
       if n < 0 || n > 130
           error("pideEdad:fueraDeRango", "La edad %g está fuera de [0, 130].", n)
       end
       edad = n;
   end
   ```

   `pideEdad(40)` devuelve 40; `pideEdad(200)` se detiene con el mensaje *La edad 200 está fuera de [0, 130].*

4. Captura **cualquier** error, sin mirar cuál ni avisar: un dato mal escrito, un fallo de `calcula`, una variable que no existe… Todos acaban en un 0 que parece un resultado. Mejor capturar solo el error que se sabe tratar, por su identificador, y dejar que los demás detengan el programa (`rethrow`); o, como mínimo, avisar con `warning`.

5. Cualquiera de las tres se puede defender, si se escribe en la prueba. Dar 0 (`media = @(v) sum(v) / max(numel(v), 1)`) esconde que no había datos. Dar `NaN` es lo que hace `mean([])` en MATLAB: `NaN`. Dar un error claro, como `Estadistica.media`, obliga a quien llama a pensar en el caso vacío. Lo que no vale es no decidirlo.

6. No pasa: `0.1 + 0.2` no es exactamente 0.3. Con una tolerancia, `assert(abs(0.1 + 0.2 - 0.3) < 1e-12)`, o con `assert(isapprox(0.1 + 0.2, 0.3))`.

::::{div}
:class: afondo
7. `unNumero` pasa y `mal` no. El informe dice *Verification failed in EstadisticaTest/mal* y lo explica con una tabla: el valor real (*Actual*) es 1.5, el esperado (*Expected*), 1, y el error, 0.5. Al final, el resumen marca `mal` como *Failed by verification*: no es un error del programa, sino una comprobación que no se cumple.

8. `onCleanup` crea un objeto que, al desaparecer, ejecuta la función que se le ha dado. Las variables de una función desaparecen al salir de ella, termine bien o con un error. Así que `fclose(fid)` se ejecuta siempre, pase lo que pase. Es lo que en Python y Julia hace `finally`.
::::
