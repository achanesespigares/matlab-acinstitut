---
title: "Proyecto 1 · Filtrar una señal de audio"
subtitle: Quitar el zumbido y el siseo de una grabación, del espectro al informe
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Punto de partida

Cualquiera que haya grabado con un micrófono barato conoce los dos ruidos. Uno es un **zumbido** grave y constante: la red eléctrica, que en Europa cambia de sentido 50 veces por segundo, se cuela en los cables del micrófono. El otro es un **siseo**, un «shhh» de fondo que viene del propio aparato.

Nuestra grabación dura dos segundos: una melodía de cuatro notas, do, mi, sol y el do de arriba, con los dos ruidos encima. La hemos fabricado nosotros, con un programa del proyecto, para saber exactamente qué hay en ella y poder medir lo bien que la limpiamos.

En este proyecto juntamos buena parte del libro: vectores y funciones, la transformada de Fourier del capítulo 16, la precisión de los números, las pruebas, la ruta y los proyectos, y un Live Script que lo cuenta.

## La pregunta

¿Se puede quitar el zumbido sin tocar la melodía? ¿Y el siseo, que no tiene una frecuencia, sino todas? ¿Cuánto mejora la grabación, en un número?

## El plan

El proyecto es una carpeta con su `matlab.toml` (capítulo 23):

```text
audio/
├── matlab.toml            el proyecto: src y pruebas en la ruta
├── crear_grabacion.m      cómo se ha fabricado la grabación
├── datos/
│   ├── grabacion.wav      la melodía con zumbido y siseo
│   └── melodia.wav        la melodía sola, para medir
├── src/
│   ├── espectro.m         amplitud de cada frecuencia
│   ├── ranura.m           un filtro que quita una frecuencia
│   ├── pasaBajos.m        quita lo que pasa de una frecuencia
│   ├── snrDb.m            señal frente a ruido, en decibelios
│   └── limpiaAudio.m      todo junto
├── pruebas/
│   └── AudioTest.m        las pruebas
└── informe.m              un Live Script que lo cuenta
```

Se avanza en cinco pasos: **mirar** la señal (capítulos 2 y 12), ver su **espectro** (capítulo 16), quitar el **zumbido** con un filtro de ranura, quitar el **siseo** con un pasa bajos y medir la mejora (capítulos 16 y 17), y **comprobarlo y contarlo** (capítulos 22 a 24).

:::{important} Separar en frecuencias
La melodía, el zumbido y el siseo están mezclados en el tiempo, y ahí no hay forma de separarlos. En frecuencias, no: el zumbido está en 50 y 150 Hz, las notas, entre 262 y 523, y el siseo se reparte por todas. Un filtro deja pasar unas frecuencias y frena otras. Se trata de elegir bien cuáles.
:::

La carpeta entera se puede descargar: [audio.zip](https://matlab.antonychanes.com/datos/proyectos/audio.zip). Para repetir el proyecto, abre `matlab.toml` en MATLAB (o escribe `openProject("audio")`) y ejecuta `informe`.

## Construcción

Todos los programas de esta parte se ejecutan dentro de la carpeta del proyecto, con el proyecto abierto: `src` está en la ruta y los datos, en `datos/`.

### 1 · Mirar la señal

:::{tip} Predice
La grabación dura 2 segundos, con 8000 muestras por segundo. ¿Cuántos números hay en `x`?
:::

```matlab
[x, fs] = audioread("datos/grabacion.wav");
n = numel(x)
duracion = n / fs
pico = max(abs(x))
t = (0:n-1) / fs;
plot(t, x)
xlabel("tiempo (s)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-proyecto-audio-1.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"audioread","idea":"Un sonido grabado es una lista de números: la presión del aire, medida muchas veces por segundo. audioread los da entre −1 y 1, con la frecuencia de muestreo, fs.","titulo":"Un sonido es un vector"}}
```

Un sonido es una onda de presión en el aire. El micrófono la mide muchas veces por segundo, y cada medida es una **muestra**. `audioread` lee el archivo y devuelve dos cosas: el vector de muestras, `x`, con valores entre −1 y 1, y la **frecuencia de muestreo**, `fs`: ⟦fs⟧ muestras por segundo. Con ⟦n⟧ muestras, la grabación dura ⟦duracion⟧ segundos.

Vista de lejos, la gráfica es una mancha. Se distinguen los cuatro tramos de las notas, cada uno de medio segundo, que crecen y se apagan; pero el zumbido y el siseo lo llenan todo. A simple vista, en el tiempo, no hay forma de separarlos.

### 2 · El espectro

`espectro`, en `src/`, hace lo del capítulo 16: la transformada de Fourier, con `fft`, y de ella, la amplitud de cada frecuencia, de 0 a `fs/2`:

```matlab
function [f, A] = espectro(x, fs)
n = numel(x);
X = fft(x);
m = floor(n / 2) + 1;
f = (0:m - 1)' * fs / n;
A = 2 * abs(X(1:m)) / n;
A(1) = A(1) / 2;
end
```

:::{tip} Predice
¿En qué frecuencias habrá picos? Piensa en las notas y en la red eléctrica.
:::

```matlab
[x, fs] = audioread("datos/grabacion.wav");
[f, A] = espectro(x, fs);
fuertes = f(islocalmax(A) & A > 0.03)'
plot(f, A)
xlim([0 1000])
xlabel("frecuencia (Hz)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-proyecto-audio-2.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"fft · islocalmax","idea":"En el espectro, cada onda de la grabación es un pico: el zumbido en 50 y 150 Hz, las cuatro notas más arriba. El siseo no hace picos: es un suelo bajo repartido por todas las frecuencias.","titulo":"La grabación, frecuencia a frecuencia"}}
```

⟦texto del espectro⟧

### 3 · Una ranura en 50 Hz

Para quitar el zumbido hace falta un filtro que frene una sola frecuencia, 50 Hz, y deje pasar las demás: un **filtro de ranura**. `filter(b, a, x)` aplica a `x` un filtro descrito por dos vectores de coeficientes. Cada muestra que sale es una mezcla de las últimas muestras que han entrado, con los pesos de `b`, y de las últimas que han salido, con los de `a`.

:::{tip} Predice
`g50` es cuánto deja pasar el filtro de la onda de 50 Hz, y `g262`, de la primera nota. ¿Qué esperas de cada una?
:::

```matlab
fs = 8000;
w0 = 2*pi*50/fs
b = [1, -2*cos(w0), 1]
a = [1, -2*0.99*cos(w0), 0.99^2]
z50 = exp(1i*w0);
g50 = abs(polyval(b, z50) / polyval(a, z50))
z262 = exp(1i*2*pi*262/fs);
g262 = abs(polyval(b, z262) / polyval(a, z262))
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-proyecto-audio-3.json","config":{"etiqueta":"filtro de ranura","idea":"b está hecho para que la onda de 50 Hz se anule; a, casi igual, para devolver todo lo demás. Lo que deja pasar el filtro de una frecuencia es el cociente de los dos polinomios en un punto del círculo de radio 1.","titulo":"Lo que deja pasar el filtro"}}
```

`w0` es la frecuencia de 50 Hz contada en radianes por muestra: cada muestra, la onda del zumbido avanza ⟦w0⟧ radianes. Con él se construyen los dos vectores.

`b` está pensado para **anular** esa onda. Si a la muestra de ahora se le suma la de hace dos y se le resta 2 cos(w0) veces la de en medio, con una onda de 50 Hz da exactamente 0: es la identidad sen(θ + w0) + sen(θ − w0) = 2 cos(w0) sen θ. Pero esa misma cuenta también estropea las demás frecuencias. `a` lo arregla: es casi el mismo vector, con un 0.99 que lo separa un poco. Lejos de 50 Hz, `b` y `a` se parecen tanto que se compensan, y la señal pasa casi intacta.

Cuánto deja pasar el filtro de una frecuencia se calcula con `polyval`, en un número complejo de módulo 1, `exp(1i*w)`. Para 50 Hz, `g50` es ⟦g50⟧: nada, salvo el redondeo del capítulo 21. Para la primera nota, `g262` es ⟦g262⟧: pasa entera. En el proyecto, estas cuentas son la función `ranura(f0, fs, r)`, y el 0.99 es su tercer argumento, `r`.

### 4 · Limpiar y medir

El zumbido tiene dos frecuencias, 50 y 150 Hz: dos ranuras, una detrás de otra. El siseo no tiene una frecuencia, sino todas. Pero la melodía no pasa de 523 Hz, así que todo lo que hay por encima de 600 Hz es ruido. `pasaBajos` lo borra con la transformada de Fourier: pone a cero esas frecuencias y vuelve al tiempo con `ifft`.

Para medir, la **relación señal/ruido**: cuánto pesa la melodía frente a lo que sobra, en decibelios. `snrDb(melodia, x)` es 10·log₁₀ de la energía de la melodía dividida por la de `x − melodia`. Cada 10 dB más, el ruido pesa diez veces menos.

:::{tip} Predice
¿Qué mejorará más la grabación: quitar el zumbido o quitar el siseo?
:::

```matlab
[x, fs] = audioread("datos/grabacion.wav");
melodia = audioread("datos/melodia.wav");
snr0 = snrDb(melodia, x)
[b, a] = ranura(50, fs);
y = filter(b, a, x);
[b, a] = ranura(150, fs);
y = filter(b, a, y);
snr1 = snrDb(melodia, y)
y = pasaBajos(y, fs, 600);
snr2 = snrDb(melodia, y)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-proyecto-audio-4.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"filter · ifft · dB","idea":"Primero, dos ranuras quitan el zumbido; después, el pasa bajos quita el siseo que hay por encima de las notas. snrDb mide cada paso: cuántos decibelios pesa la melodía sobre lo que sobra.","titulo":"De la grabación a la melodía"}}
```

⟦texto de limpiar⟧

### 5 · Comprobarlo y contarlo

Los pasos de la sección 4 son, en el proyecto, una sola función, `limpiaAudio(x, fs)`. Y como en el capítulo 22, las afirmaciones del proyecto son pruebas, en `pruebas/AudioTest.m`: la ranura anula su frecuencia, deja pasar las notas, el pasa bajos no cambia el tamaño de la señal y limpiar mejora la grabación más de 10 dB.

```{code-block} matlab
classdef AudioTest < matlab.unittest.TestCase
    methods (Test)
        function laRanuraQuitaSuFrecuencia(prueba)
            [b, a] = ranura(50, 8000);
            z = exp(1i * 2*pi*50/8000);
            prueba.verifyLessThan(abs(polyval(b, z) / polyval(a, z)), 1e-10)
        end
        function limpiarMejoraLaGrabacion(prueba)
            datos = fullfile(fileparts(mfilename("fullpath")), "..", "datos");
            [x, fs] = audioread(fullfile(datos, "grabacion.wav"));
            melodia = audioread(fullfile(datos, "melodia.wav"));
            prueba.verifyGreaterThan(snrDb(melodia, limpiaAudio(x, fs)), snrDb(melodia, x) + 10)
        end
        % … y dos más
    end
end
```

⟦runtests⟧

El informe es `informe.m`, un Live Script en texto plano (capítulo 24): lee la grabación, dibuja el espectro, limpia, mide y guarda el resultado en `datos/filtrada.wav`. Para escucharlo, `sound(x, fs)` y, después, `sound(y, fs)`. ⟦export del informe⟧

::::{div}
:class: afondo
### 6 · La ranura, a fondo

El 0.99 de la ranura no es un número cualquiera. Decide lo **ancha** que es: cuánto frena también las frecuencias cercanas a 50 Hz.

```matlab
fs = 8000;
fr = 0:0.5:400;
z = exp(1i*2*pi*fr/fs);
w0 = 2*pi*50/fs;
b = [1, -2*cos(w0), 1];
radios = [0.95 0.99];
ancho = zeros(1, 2);
for k = 1:2
    r = radios(k);
    a = [1, -2*r*cos(w0), r^2];
    H = abs(polyval(b, z) ./ polyval(a, z));
    ancho(k) = 0.5 * sum(H < 1/sqrt(2));
    plot(fr, H)
    hold on
end
ancho
legend("r = 0.95", "r = 0.99")
xlabel("frecuencia (Hz)")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-proyecto-audio-5.json","config":{"etiqueta":"ancho de la ranura","idea":"Con r = 0.95, la ranura es ancha: frena también 30 o 70 Hz. Con r = 0.99, es mucho más estrecha. ancho cuenta las frecuencias que pierden más de la mitad de su energía.","titulo":"Dos ranuras"}}
```

⟦texto del ancho⟧

Pero una ranura estrecha tiene un precio: tarda en ponerse en marcha. `filter` empieza sin pasado, y la ranura necesita unas cuantas vueltas de la onda para cancelarla. ⟦transitorio⟧

Este proyecto usa solo MATLAB base. La Signal Processing Toolbox trae funciones para diseñar filtros de muchas clases y para aplicarlos sin retraso, hacia delante y hacia atrás. Pero por dentro hacen lo mismo que `ranura` y `filter`: elegir coeficientes y mezclar muestras.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
⟦tabla tres lenguajes⟧
:::

## Conexiones

- **Vectores y funciones** (capítulos 2 y 5): la señal es un vector, y cada paso, una función de `src/`.
- **Gráficos** (capítulo 12): la señal en el tiempo y el espectro.
- **Fourier** (capítulo 16): `fft` para ver las frecuencias, `ifft` para volver al tiempo.
- **Precisión** (capítulo 21): `g50` no da 0 exacto, sino un número del tamaño del redondeo.
- **Pruebas, proyectos y Live Scripts** (capítulos 22 a 24): un proyecto que otro puede abrir, comprobar y leer.

⟦lo que el filtro no hace⟧

## La grieta

Aquí la señal ya estaba grabada, y la filtramos después, entera, con todo el tiempo del mundo. ¿Y si hubiera que actuar mientras pasa? Un péndulo que se cae no espera a que terminemos: hay que medir dónde está, decidir cuánto empujar y empujar, cien veces por segundo. Es el proyecto 2, *Un péndulo con control*.

## Ejercicios

1. **Muestras.** ¿Cuántas muestras tiene una grabación de 3 segundos en calidad de CD, a 44 100 muestras por segundo?

2. **Resolución.** En el espectro de la sección 2, ¿cuántos hercios hay entre una frecuencia y la siguiente? ¿Y si la grabación durara medio segundo?

3. **En América.** Allí la red eléctrica va a 60 Hz. ¿Qué coeficientes da `ranura(60, 8000)`?

4. **Una ranura más ancha.** Con `r = 0.95`, ¿cuánto deja pasar la ranura de 50 Hz de una onda de 40 Hz? ¿Y con 0.99?

5. **Cortar demasiado.** ¿Qué relación señal/ruido da el pasa bajos de la sección 4 si se corta en 300 Hz en lugar de 600? ¿Por qué empeora?

6. **Otra forma de quitar el siseo.** Sustituye el pasa bajos por una media de 5 muestras seguidas, `filter(ones(1, 5)/5, 1, y)`. ¿Qué relación señal/ruido da?

::::{div}
:class: afondo
7. **Una ranura muy estrecha.** Con `r = 0.999`, ¿cuánto zumbido queda en la primera décima de segundo? ¿Y en la última?

8. **Una prueba más.** Escribe en `AudioTest` una prueba que compruebe que `ranura` rechaza `r = 1`. ¿Qué identificador de error tienes que esperar con `verifyError`?
::::

## Solucionario

⟦solucionario⟧
