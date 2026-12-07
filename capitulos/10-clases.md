---
title: Clases propias
subtitle: Datos que traen sus propias funciones
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Una cuenta del banco no es solo un número, su saldo. Tiene un titular, y se le pueden hacer cosas: ingresar dinero, retirarlo. Y tiene reglas. No se puede retirar más de lo que hay, y el saldo no cambia porque sí, sino solo a través de esas operaciones. Los datos y lo que se puede hacer con ellos van juntos.

## La pregunta

¿Cómo se crea en MATLAB una clase de datos nueva, con sus propios campos, sus propias funciones y sus propias reglas?

## La idea

Una **clase** es un molde. Dice qué datos tiene cada **objeto** de esa clase, sus **propiedades**, y qué se puede hacer con él, sus **métodos**. Cada objeto que se crea con el molde es una **instancia**: dos cuentas son dos objetos de la misma clase, cada una con su titular y su saldo.

En MATLAB, una clase se escribe en su propio archivo, que se llama como ella, con `classdef`:

```matlab
classdef Cuenta
    properties
        titular
        saldo = 0
    end
    methods
        function c = Cuenta(titular, saldo)
            c.titular = titular;
            c.saldo = saldo;
        end
        function c = ingresa(c, x)
            c.saldo = c.saldo + x;
        end
        function c = retira(c, x)
            if x > c.saldo
                error('Cuenta:sinSaldo', 'No hay saldo suficiente.');
            end
            c.saldo = c.saldo - x;
        end
    end
end
```

Este archivo es `Cuenta.m`. El bloque `properties` dice qué datos tiene cada cuenta, y `saldo = 0` le da un valor de partida. El bloque `methods` tiene las funciones de la clase. La que se llama como la clase, `Cuenta`, es el **constructor**: crea el objeto. Las demás reciben el objeto como primer argumento.

Todas las clases de MATLAB funcionan así: `double`, `string` o `table` también son clases, con sus métodos. Ahora puedes escribir las tuyas.

:::{important} Un objeto de valor se copia, como todo lo demás
Las clases como `Cuenta` son **de valor**: se comportan como un número o una estructura. Un método que la cambia recibe una copia, la cambia y la devuelve, y hay que guardar el resultado: `a = a.ingresa(50)`. Si no, el cambio se pierde. Los visualizadores dibujan cada objeto como una ficha con sus propiedades, como las estructuras, y con el nombre de su clase.
:::

## Construcción

### 1 · Crear un objeto

```matlab
a = Cuenta("Ana", 100)
s = a.saldo
tipo = class(a)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-clases-1.json","config":{"etiqueta":"constructor · propiedades · class","idea":"Cuenta(\"Ana\", 100) llama al constructor, que crea un objeto de la clase Cuenta. Sus propiedades se leen con un punto, como los campos de una estructura. Y su clase es Cuenta.","titulo":"La cuenta de Ana"}}
```

`Cuenta("Ana", 100)` llama al constructor, que crea una cuenta con esos datos. La ventana de comandos la enseña con sus propiedades, como una estructura. Las propiedades se leen con un punto: `a.saldo` es 100. Y la clase de `a` ya no es `struct`, sino `Cuenta`: es un tipo de dato nuevo, que no existía hasta que lo escribimos.

### 2 · Los métodos y el resultado que hay que guardar

:::{tip} Predice
Tras `a.ingresa(50);`, sin guardar el resultado, ¿cuánto vale `a.saldo`?
:::

```matlab
a = Cuenta("Ana", 100);
a.ingresa(50);
a.saldo
a = a.ingresa(50);
a.saldo
a = retira(a, 30)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-clases-2.json","config":{"etiqueta":"métodos · guardar el resultado","idea":"Un método de una clase de valor no cambia el objeto: devuelve uno nuevo. Si la línea no lo guarda, va a ans y a sigue igual. Con a = a.ingresa(50), el cambio se queda.","titulo":"Ingresar sin guardar"}}
```

Sigue en **100**. `a.ingresa(50)` devuelve una cuenta nueva, con 150, pero la línea no la guarda: va a `ans`, y `a` no cambia. Es lo mismo que pasaba con `sube(notas)` en el capítulo *Scripts y funciones*: el método recibe una copia del objeto. Con `a = a.ingresa(50)`, la cuenta nueva se guarda encima de la vieja, y el saldo pasa a 150.

Un método se puede llamar de dos maneras, que hacen lo mismo: con un punto, `a.ingresa(50)`, o como una función, con el objeto delante, `retira(a, 30)`. La cuenta se queda en 120.

### 3 · Las reglas de la clase

```matlab
a = Cuenta("Ana", 100);
a = a.retira(500)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-clases-3.json","config":{"etiqueta":"error con identificador","idea":"retira comprueba la regla antes de tocar el saldo. Si no hay bastante, para con un error que tiene su propio identificador, Cuenta:sinSaldo. La cuenta no cambia.","titulo":"No se puede retirar lo que no hay"}}
```

El método `retira` comprueba la regla antes de tocar el saldo: 500 es más que 100, así que lanza un error con `error`. El primer argumento, `'Cuenta:sinSaldo'`, es el **identificador** del error, con el nombre de la clase y el del problema. Sirve para reconocerlo y tratarlo, como verás en *Errores y pruebas*. La cuenta no ha cambiado: el error salta antes de la resta, y la asignación nunca se hace.

Esta es la ventaja de una clase frente a una estructura. Con una estructura, nada impide escribir `s.saldo = -1000`. Con la clase, los cambios pasan por sus métodos, y los métodos ponen las reglas.

### 4 · Propiedades que se comprueban y que se calculan

Las propiedades también pueden llevar reglas, como los argumentos de las funciones. Y puede haber propiedades que no se guardan, sino que se **calculan** cada vez que se leen:

```matlab
classdef Rectangulo
    properties
        ancho (1,1) double {mustBePositive} = 1
        alto (1,1) double {mustBePositive} = 1
    end
    properties (Dependent)
        area
    end
    methods
        function r = Rectangulo(ancho, alto)
            r.ancho = ancho;
            r.alto = alto;
        end
        function a = get.area(r)
            a = r.ancho * r.alto;
        end
    end
end
```

```matlab
r = Rectangulo(3, 2);
a1 = r.area
r.ancho = 5;
a2 = r.area
r.alto = -1;
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-clases-4.json","config":{"etiqueta":"validación · Dependent · get.","idea":"El área no se guarda: se calcula con get.area cada vez que se lee, así que siempre está al día. Las propiedades con mustBePositive no aceptan un -1: la asignación da un error.","titulo":"Un área siempre al día"}}
```

`area` es una propiedad **dependiente**, `Dependent`: no se guarda en el objeto, sino que el método `get.area` la calcula cada vez que alguien la lee. Por eso, al cambiar el ancho a 5, el área pasa sola de 6 a **10**, sin que nadie la actualice.

Las propiedades `ancho` y `alto` llevan las mismas reglas que el bloque `arguments` del capítulo *Scripts y funciones*: un solo número, `double` y positivo. `r.alto = -1` no se deja hacer: MATLAB comprueba la regla en el momento de asignar, y da un error.

### 5 · Enseñar a la clase a sumar

```matlab
classdef Vec2
    properties
        x
        y
    end
    methods
        function v = Vec2(x, y)
            v.x = x;
            v.y = y;
        end
        function w = plus(a, b)
            w = Vec2(a.x + b.x, a.y + b.y);
        end
        function n = norm(v)
            n = sqrt(v.x^2 + v.y^2);
        end
    end
end
```

```matlab
u = Vec2(1, 2);
v = Vec2(3, 4);
w = u + v;
suma = [w.x w.y]
largo = norm(v)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-clases-5.json","config":{"etiqueta":"plus · sobrecarga de operadores","idea":"El signo + llama a un método que se llama plus. Si la clase lo define, MATLAB sabe sumar sus objetos. norm(v) llama al método norm de la clase, no a la función de siempre.","titulo":"Vectores que se suman"}}
```

Cuando MATLAB ve `u + v`, llama a una función que se llama `plus`. Como `Vec2` tiene un método con ese nombre, MATLAB usa el suyo, y la suma de dos vectores da otro vector: `(4, 6)`. Se llama **sobrecargar** un operador. Cada signo tiene su método: `minus` para `-`, `times` para `.*`, `mtimes` para `*`, `eq` para `==`.

Lo mismo con `norm(v)`: como `v` es un `Vec2`, MATLAB llama al método `norm` de la clase, que da **5**. Es la misma idea que hace que `sum` funcione con un vector y con una tabla: la función se elige según la clase del argumento.

::::{div}
:class: afondo
### 6 · Objetos que se comparten: handle

Hay otra clase de clases. Si una clase hereda de **`handle`**, con `< handle`, sus objetos no se copian: una variable guarda solo una referencia al objeto, como el número de una taquilla.

```matlab
classdef Contador < handle
    properties
        n = 0
    end
    methods
        function suma(c)
            c.n = c.n + 1;
        end
    end
end
```

```matlab
a = Contador;
b = a;
suma(a);
suma(a);
cuantos = b.n
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/10-clases-6.json","config":{"etiqueta":"a fondo · < handle","idea":"b = a no copia el contador: a y b son dos nombres del mismo objeto. suma lo cambia por dentro, sin devolver nada, y el cambio se ve desde los dos nombres.","titulo":"Dos nombres, un solo contador"}}
```

`b = a` no copia el contador: `a` y `b` son dos nombres del **mismo** objeto. El método `suma` no devuelve nada: cambia el objeto por dentro, y no hace falta guardar ningún resultado. Después de dos sumas, `b.n` vale **2**, aunque las sumas se hicieron con `a`.

Es justo al revés que con las clases de valor. Las clases `handle` sirven para lo que existe una sola vez y se comparte: una ventana, un archivo abierto, una conexión, un aparato. Su comportamiento, y cuándo elegir una u otra, es el capítulo *Valor frente a handle*.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
Definir un tipo propio:

| | MATLAB | Python | Julia |
|---|---|---|---|
| Definir | `classdef Cuenta … end`, en `Cuenta.m` | `class Cuenta:` | `struct Cuenta … end` |
| Constructor | método `Cuenta(…)` | `__init__(self, …)` | automático, o una función `Cuenta(…)` |
| Método | `function c = ingresa(c, x)` | `def ingresa(self, x):` | función fuera del tipo: `ingresa(c::Cuenta, x)` |
| Sobrecargar `+` | método `plus` | `__add__` | `Base.:+(a::Vec2, b::Vec2)` |
| ¿Se copia al asignar? | sí, salvo `< handle` | no: es el mismo objeto | `struct` no se puede cambiar; `mutable struct` se comparte |

En Julia, los métodos no van dentro del tipo: son funciones sueltas que eligen qué hacer según la clase de sus argumentos. Es la misma idea que `norm(v)` en MATLAB, llevada hasta el final.
:::

## Conexiones

- Un objeto de valor se parece a una estructura con reglas: sus propiedades se leen con un punto, y se copia al asignarlo o pasarlo a una función, como en *Celdas y estructuras*.
- Los errores con identificador, como `Cuenta:sinSaldo`, se capturan con `try` y `catch` en *Errores y pruebas*, donde también escribirás pruebas para una clase.
- Las clases `handle` y la diferencia con las de valor son el capítulo *Valor frente a handle*.

## La grieta

Con esta parte, MATLAB guarda los datos de casi cualquier forma: texto, matrices, celdas, estructuras, tablas y clases propias. Pero todavía no hemos hecho lo que dio fama a MATLAB: cálculo científico. Para empezar, la operación que le dio el nombre: resolver sistemas de ecuaciones lineales, con una sola barra. Empieza la parte III, con *Álgebra lineal y \\*.

## Ejercicios

1. **Leer una cuenta.** Con `b = Cuenta("Luis", 40)`, ¿qué dan `b.titular`, `b.saldo` y `class(b)`?

2. **Traza a mano.** ¿Cuánto vale `c.saldo` al final?

   ```matlab
   c = Cuenta("Eva", 10);
   c.ingresa(5);
   c = c.ingresa(20);
   c = retira(c, 3);
   ```

3. **Un método más.** Añade a `Cuenta` un método `transfiere(a, b, x)` que pase `x` euros de la cuenta `a` a la `b`. ¿Cuántas salidas necesita, si las cuentas son de valor?

4. **Un círculo.** Escribe una clase `Circulo` con una propiedad `radio` y una propiedad dependiente `area`. ¿Qué área tiene un círculo de radio 2?

5. **Restar vectores.** Añade a `Vec2` el método `minus`, para que funcione `u - v`. ¿Qué da `Vec2(1, 2) - Vec2(3, 4)`?

6. **¿Estructura o clase?** Para guardar los datos de un alumno sin ninguna regla, ¿usarías una estructura o una clase? ¿Y para un termostato que no debe bajar de 5 grados?

::::{div}
:class: afondo
7. **Dos contadores.** Con la clase `Contador`, ¿qué vale `b.n` después de `a = Contador; b = Contador; suma(a);`? ¿Por qué no es lo mismo que en la sección 6?

8. **Un contador de valor.** Si `Contador` no heredara de `handle`, ¿qué tendría que devolver `suma`, y cómo habría que llamarlo?
::::

## Solucionario

1. `b.titular` es `"Luis"`, `b.saldo` es `40` y `class(b)` es `'Cuenta'`.

2. `27`. `c.ingresa(5)` no guarda su resultado, así que ese ingreso se pierde. El saldo es 10 + 20 − 3 = 27.

3. Dos salidas, las dos cuentas cambiadas: `function [a, b] = transfiere(a, b, x)`, con `a = a.retira(x);` y `b = b.ingresa(x);` dentro, y se llama con `[a, b] = transfiere(a, b, 30)`. Como `retira` comprueba el saldo, la regla sigue valiendo.

4. Con `properties`, `radio`, `end`; `properties (Dependent)`, `area`, `end`; y el método `get.area(c)`, que devuelve `pi * c.radio^2`. Para un radio de 2, el área es `12.5664`.

5. `function w = minus(a, b)` con `w = Vec2(a.x - b.x, a.y - b.y);`. `Vec2(1, 2) - Vec2(3, 4)` es el vector `(-2, -2)`.

6. Una estructura para el alumno: no hay reglas que proteger. Una clase para el termostato: su método o una validación de la propiedad puede impedir que la temperatura baje de 5.

::::{div}
:class: afondo
7. `0`. Ahora hay **dos** contadores distintos, cada uno con su `n`: `suma(a)` cambia el de `a` y deja el de `b` en 0. En la sección 6 solo había uno, con dos nombres.

8. Tendría que devolver el contador cambiado, `function c = suma(c)`, y llamarse guardando el resultado: `a = suma(a)`.
::::
