---
title: Decidir y repetir
subtitle: if, switch, for y while
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Una receta de cocina no es una lista de pasos que se hacen siempre igual. Dice «**si** la masa está muy seca, añade un poco de agua», «bate **cinco veces** cada huevo» o «remueve **hasta que** espese». Decide según lo que encuentra, y repite.

## La pregunta

¿Cómo hace un programa algo distinto según los datos? ¿Y cómo repite unas líneas un número de veces, o hasta que se cumpla una condición?

## La idea

Hasta ahora, MATLAB ejecutaba las líneas una detrás de otra, de arriba abajo, cada una una sola vez. Las **estructuras de control** cambian ese camino:

- `if` ejecuta unas líneas **solo si** se cumple una condición. Con `elseif` y `else` se elige entre varios caminos.
- `for` **repite** unas líneas una vez por cada valor de un vector: `for k = 1:5` da cinco vueltas, con `k` valiendo 1, 2, 3, 4 y 5.
- `while` repite **mientras** se cumpla una condición, sin saber de antemano cuántas vueltas dará.

Todas se cierran con `end`. Lo que hay entre la primera línea y su `end` es el **cuerpo**, y se escribe con sangría para que se vea qué está dentro. A MATLAB la sangría le da igual, pero a quien lee el programa no.

:::{important} Una condición es un 1 o un 0
`if nota >= 5` pregunta lo mismo que las máscaras del capítulo anterior, pero de un solo valor. Si da 1, se ejecuta el cuerpo; si da 0, se salta. Los visualizadores enseñan cada condición en tres tiempos: la expresión, la expresión con los valores de ese momento y el resultado.
:::

## Construcción

### 1 · Decidir con if

:::{tip} Predice
La nota es 7,5. ¿Cuántas condiciones llega a comprobar MATLAB antes de decidir?
:::

```matlab
nota = 7.5;
if nota >= 9
    calificacion = 'sobresaliente';
elseif nota >= 7
    calificacion = 'notable';
elseif nota >= 5
    calificacion = 'aprobado';
else
    calificacion = 'suspenso';
end
disp(calificacion)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-1.json","config":{"etiqueta":"if · elseif · else","idea":"Las condiciones se comprueban de arriba abajo. En cuanto una es verdadera, se ejecuta su rama y las demás ya no se miran. El else recoge todo lo que no ha cumplido ninguna.","titulo":"Un solo camino"}}
```

MATLAB comprueba **dos** condiciones. La primera, `nota >= 9`, es falsa, y pasa a la siguiente. La segunda, `nota >= 7`, es verdadera, así que se ejecuta su rama y salta al `end`. La tercera condición ni se mira, aunque también sería verdadera: solo se ejecuta **una** rama, la primera que se cumple. Por eso el orden importa. Si `nota >= 5` estuviera arriba, un 7,5 sería solo «aprobado».

El `else` es opcional, y los `elseif` también. Un `if` solo, con su `end`, ejecuta su cuerpo o no hace nada.

### 2 · Repetir con for

Un `for` recorre un vector: en cada vuelta, la variable del `for` toma el valor siguiente, y se ejecuta el cuerpo. Es la forma de ir acumulando un resultado, como una suma.

```matlab
notas = [6.5 8 4 9.5 3];
suma = 0;
for k = 1:numel(notas)
    suma = suma + notas(k);
end
media = suma / numel(notas)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-2.json","config":{"columnas":["k","suma"],"etiqueta":"for · acumulador","fila_en":3,"idea":"suma empieza en 0, y en cada vuelta se le añade una nota. Al terminar el bucle, guarda la suma de todas. La tabla de traza tiene una fila por vuelta.","titulo":"Una vuelta por cada nota"}}
```

`suma` es un **acumulador**: empieza en 0, fuera del bucle, y en cada vuelta crece con la nota `k`. Mira la tabla de traza: 6,5, 14,5, 18,5, 28 y 31. Al salir, la media es `6.2000`. Es lo mismo que `mean(notas)`, y en MATLAB se escribiría así, en una línea. Pero el acumulador es la idea que hay detrás de `sum` y `mean`, y la necesitarás cuando el cálculo no tenga una función hecha.

El `for` no necesita números de casilla. Puede recorrer los **valores** directamente, y dentro del bucle puede haber un `if`:

```matlab
aprobados = 0;
for n = [6.5 8 4 9.5 3]
    if n >= 5
        aprobados = aprobados + 1;
    end
end
aprobados
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-3.json","config":{"columnas":["n","aprobados"],"etiqueta":"for sobre valores · if dentro","fila_en":2,"idea":"n toma uno a uno los valores del vector. El if decide en cada vuelta si cuenta o no. Las vueltas en que la condición es falsa no cambian aprobados.","titulo":"Contar con un bucle"}}
```

Cinco vueltas, y en tres de ellas la condición es verdadera: `aprobados` acaba valiendo `3`. Es lo que daba `sum(notas >= 5)` en el capítulo anterior, ahora casilla a casilla.

### 3 · Repetir con while

:::{tip} Predice
Un capital de 1000 € crece un 7 % cada año. ¿Cuántos años tarda en doblarse: 7, 10, 11 o 14?
:::

```matlab
capital = 1000;
anios = 0;
while capital < 2000
    capital = capital * 1.07;
    anios = anios + 1;
end
anios
capital
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-4.json","config":{"columnas":["anios","capital"],"etiqueta":"while · hasta que","fila_en":3,"idea":"Antes de cada vuelta, el while comprueba su condición. Mientras el capital no llega a 2000, da otra vuelta. Cuando la condición es falsa, el bucle termina.","titulo":"Mientras no se doble"}}
```

Hacen falta **11 años**: tras el décimo, el capital es de 1967,15 €, y todavía no llega.

Fíjate en cómo escribe MATLAB el capital en la ventana de comandos: `2.1049e+03`, que significa 2,1049 · 10³, es decir, 2104,9. Con el formato `short`, los números de 1000 en adelante que no son enteros se escriben así, con potencias de diez. No es un error ni una pérdida de precisión: lo guardado es el número entero, con todas sus cifras. Para verlo con dos decimales, como dinero, se usa `fprintf('%.2f\n', capital)`, que escribe `2104.85`. El `while` comprueba la condición **antes** de cada vuelta, así que la comprueba una vez más que las vueltas que da: la última vez, la condición es falsa y el bucle termina.

Cuidado con una trampa: si el cuerpo nunca hace falsa la condición, el bucle no termina nunca. Si olvidaras la línea `capital = capital * 1.07`, el programa se quedaría dando vueltas para siempre. En MATLAB se para con **Ctrl + C**.

### 4 · Salir antes: break y continue

Dentro de un bucle, `break` lo **termina** en ese momento, y `continue` deja la vuelta a medias y pasa a la **siguiente**.

```matlab
notas = [6.5 8 -1 4 9.5];
for k = 1:numel(notas)
    if notas(k) < 0
        disp('Nota no válida: me detengo')
        break
    end
    fprintf('Examen %d: %.1f\n', k, notas(k))
end
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-5.json","config":{"etiqueta":"break","idea":"En la vuelta 3 la nota es negativa: el if se cumple, se escribe el aviso y break termina el for. Los exámenes 4 y 5 ya no se miran.","titulo":"Parar a tiempo"}}
```

`fprintf` escribe en la ventana de comandos con un formato: `%d` pone un entero, `%.1f` un número con un decimal y `\n` salta de línea. Lo usarás mucho. En la tercera vuelta aparece el −1, y `break` acaba el bucle: el 4 y el 9,5 no llegan a escribirse. Con `continue` en lugar de `break`, el programa se saltaría solo el −1 y seguiría con el examen 4.

### 5 · Elegir entre valores: switch

Cuando la decisión depende de qué valor tiene una variable, `switch` es más claro que una cadena de `elseif`:

```matlab
dia = 'sábado';
switch dia
    case {'sábado', 'domingo'}
        tipo = 'fin de semana';
    otherwise
        tipo = 'laborable';
end
tipo
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-6.json","config":{"etiqueta":"switch · case · otherwise","idea":"switch compara el valor con cada case, de arriba abajo, y ejecuta la rama del primero que coincide. Entre llaves, un case puede aceptar varios valores. otherwise recoge el resto.","titulo":"Según el valor"}}
```

`dia` coincide con uno de los dos valores del primer `case`, así que `tipo` es `'fin de semana'`. Las llaves `{ }` permiten varios valores en un mismo `case`; lo que son las llaves lo verás en el capítulo *Celdas y estructuras*. El `switch` de MATLAB compara textos enteros, así que `'Sábado'`, con mayúscula, iría a `otherwise`. Y, a diferencia de C, solo se ejecuta la rama que coincide: no hace falta un `break` al final de cada `case`.

::::{div}
:class: afondo
### 6 · Lo que el for de MATLAB hace por dentro

El `for` de MATLAB no funciona como el de C. Antes de la primera vuelta, MATLAB calcula **una vez** el vector que va a recorrer, y en cada vuelta copia el valor siguiente en la variable. Si cambias la variable dentro del cuerpo, la vuelta siguiente la vuelve a escribir:

```matlab
for k = 1:3
    k = 10;
end
k
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/04-decidir-repetir-7.json","config":{"etiqueta":"a fondo · la variable del for","idea":"Cambiar k dentro del cuerpo no cambia las vueltas: al empezar cada una, el for vuelve a darle el valor siguiente del vector. Al salir, k se queda con lo último que se le asignó.","titulo":"El for no se deja engañar"}}
```

Las tres vueltas se dan igual, y `k` vale 1, 2 y 3 al empezar cada una. Al salir, `k` se queda con el último valor que recibió, el `10` del cuerpo. Por eso no se puede alargar ni acortar un `for` tocando su variable. Para eso está el `while`.

Otros detalles del `for` y del `if` que conviene conocer:

- Si el vector está **vacío**, como `1:0`, el `for` no da ninguna vuelta, y la variable se queda vacía: `[]`, de tamaño 0×0.
- Si el `for` recorre una **matriz**, cada vuelta toma una **columna** entera, no una casilla.
- La condición de un `if` o un `while` puede ser un vector, y entonces solo es verdadera si **todas** sus casillas lo son: `if [1 1 0]` no ejecuta su cuerpo. Y una condición vacía, `if []`, es falsa. Para que no haya dudas, usa `all` o `any`.

En MATLAB, muchos bucles se pueden sustituir por operaciones con vectores enteros: `sum(notas)` en lugar del acumulador, `sum(notas >= 5)` en lugar del contador. Durante años, se dijo que los bucles de MATLAB eran lentos y había que evitarlos. Desde la versión R2015b, MATLAB compila todo el código a instrucciones de la máquina a medida que lo ejecuta (lo que se llama compilación JIT, *just in time*), y los bucles bien escritos son rápidos. Las operaciones con vectores siguen siendo más cortas y, muchas veces, más claras. El capítulo *Vectorizar* lo mide.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Decidir y repetir:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Varias ramas | `if … elseif … else … end` | `if … elif … else:` | `if … elseif … else … end` |
| Distinto de | `~=` | `!=` | `!=` |
| Del 1 al 5 | `for k = 1:5 … end` | `for k in range(1, 6):` | `for k in 1:5 … end` |
| Mientras | `while c … end` | `while c:` | `while c … end` |
| Según el valor | `switch … case … end` | `match … case …:` | no hay: se usan `if` y `elseif` |
| El cuerpo termina con | `end` | la sangría | `end` |

MATLAB y Julia se parecen mucho: las dos cierran los bloques con `end`. En Python, el bloque es lo que está sangrado, y la sangría es obligatoria.
:::

## Conexiones

- Los acumuladores y los contadores son la idea que hay dentro de `sum`, `mean`, `max` y `nnz`. En el capítulo *Vectorizar* compararás los dos estilos.
- El `while` con una condición de parada es el corazón de los métodos numéricos: la bisección y el método de Newton del capítulo *Ecuaciones y optimización* repiten hasta que el error es pequeño.
- `fprintf` volverá en el capítulo de textos, con todos sus formatos.

## La grieta

Los programas de este capítulo ya hacen cosas interesantes, pero son de un solo uso. Si quieres calcular la calificación de otra nota, tienes que cambiar la primera línea y volver a ejecutarlo todo. ¿Cómo se guarda un trozo de programa con un nombre, para usarlo con datos distintos cada vez? Es el capítulo siguiente, *Scripts y funciones*.

## Ejercicios

1. **Par o impar.** Escribe un `if` que, con un número `n`, escriba «par» o «impar». Pista: `mod`.

2. **Traza a mano.** ¿Qué escribe este programa?

   ```matlab
   x = 4;
   if x > 5
       disp('grande')
   elseif x > 2
       disp('mediano')
   elseif x > 0
       disp('pequeño')
   end
   ```

3. **La tabla del 7.** Escribe un `for` que escriba la tabla de multiplicar del 7, del 7 × 1 al 7 × 10, con `fprintf`.

4. **Contar hacia atrás.** ¿Cuántas vueltas da `for k = 10:-2:1`, y qué valores toma `k`? ¿Y `for k = 5:1`?

5. **El factorial.** Calcula 6! = 1 · 2 · 3 · 4 · 5 · 6 con un `for` y un acumulador que empiece en 1. Comprueba el resultado con `factorial(6)`.

6. **¿Cuántos términos?** Con un `while`, encuentra cuántos términos de la suma 1 + 2 + 3 + … hacen falta para pasar de 100.

::::{div}
:class: afondo
7. **Un for sobre una matriz.** ¿Qué valores toma `c` en `for c = [1 2; 3 4] … end`? ¿Cuántas vueltas da?

8. **Condiciones con vectores.** ¿Se ejecuta el cuerpo de `if [2 0 5]`? ¿Y el de `if any([2 0 5])`? ¿Y el de `if []`?
::::

## Solucionario

1. Por ejemplo:

   ```matlab
   if mod(n, 2) == 0
       disp('par')
   else
       disp('impar')
   end
   ```

2. Escribe `mediano`. La primera condición es falsa; la segunda es verdadera, y la tercera ya no se mira.
3. Por ejemplo:

   ```matlab
   for k = 1:10
       fprintf('7 x %d = %d\n', k, 7 * k)
   end
   ```

4. `10:-2:1` es `[10 8 6 4 2]`: cinco vueltas. `5:1` está vacío, así que el `for` no da ninguna vuelta.
5. Con `f = 1;` y `for k = 1:6, f = f * k; end`, `f` vale `720`, igual que `factorial(6)`.
6. Por ejemplo, con `s = 0; n = 0;` y `while s <= 100, n = n + 1; s = s + n; end`: hacen falta `14` términos, que suman `105`. Con 13, la suma es 91.

::::{div}
:class: afondo
7. Dos vueltas, una por columna: `c` vale primero `[1; 3]` y después `[2; 4]`, dos vectores columna.
8. `if [2 0 5]` no se ejecuta, porque no todas las casillas son distintas de cero. `if any([2 0 5])` sí, porque alguna lo es. Y `if []` no se ejecuta: una condición vacía es falsa.
::::
