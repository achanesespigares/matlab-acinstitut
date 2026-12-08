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
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/26-proyecto-audio-1.json","carpeta":"datos/proyectos/audio","config":{"etiqueta":"audioread","idea":"Un sonido grabado es una lista de números: la presión del aire, medida muchas veces por segundo. audioread los da entre −1 y 1, con la frecuencia de muestreo, fs.","titulo":"Un sonido es un vector"}}
```

Un sonido es una onda de presión en el aire. El micrófono la mide muchas veces por segundo, y cada medida es una **muestra**. `audioread` lee el archivo y devuelve dos cosas: el vector de muestras, `x`, con valores entre −1 y 1, y la **frecuencia de muestreo**, `fs`: 8000 muestras por segundo. Con 16 000 muestras, la grabación dura 2 segundos. El valor más grande, `pico`, es 0.7904: no llega a 1, así que nada se ha recortado al guardar.

En la gráfica, el eje horizontal es el tiempo, `t`, en segundos. Vista de lejos, es una mancha. Se distinguen los cuatro tramos de las notas, cada uno de medio segundo, que crecen y se apagan; pero el zumbido y el siseo lo llenan todo. A simple vista, en el tiempo, no hay forma de separarlos.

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

`f` va de 0 a 4000 Hz, de medio en medio hercio: 8001 frecuencias. Más allá de 4000, la mitad de `fs`, no se puede ver nada: con 8000 muestras por segundo, una onda más rápida no se distingue de otra más lenta.

El espectro tiene seis picos, `fuertes`: 50 y 150 Hz, el zumbido, y 262, 330, 392 y 523 Hz, las cuatro notas. En 50 Hz la amplitud es 0.2004, y en 150, 0.0996: el 0,2 y el 0,1 con que se fabricó el zumbido. La primera nota da solo 0.0715, aunque se grabó con 0,45: suena medio segundo de los dos, y crece y se apaga.

El siseo no hace picos: es un suelo bajo, repartido por todas las frecuencias. `islocalmax` marca los máximos locales, y `A > 0.03` se queda con los que destacan sobre ese suelo.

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

`w0` es la frecuencia de 50 Hz contada en radianes por muestra: cada muestra, la onda del zumbido avanza 0.0393 radianes. Con él se construyen los dos vectores.

`b` está pensado para **anular** esa onda. Si a la muestra de ahora se le suma la de hace dos y se le resta 2 cos(w0) veces la de en medio, con una onda de 50 Hz da exactamente 0: es la identidad sen(θ + w0) + sen(θ − w0) = 2 cos(w0) sen θ. Pero esa misma cuenta también estropea las demás frecuencias. `a` lo arregla: es casi el mismo vector, con un 0.99 que lo separa un poco. Lejos de 50 Hz, `b` y `a` se parecen tanto que se compensan, y la señal pasa casi intacta.

Cuánto deja pasar el filtro de una frecuencia se calcula con `polyval`, en un número complejo de módulo 1, `exp(1i*w)`. Para 50 Hz, `g50` es 1.4096e-13: prácticamente nada. No da 0 exacto por el redondeo del capítulo 21. Para la primera nota, `g262` es 1.0074: pasa entera, e incluso un 0,7 % más fuerte. En el proyecto, estas cuentas son la función `ranura(f0, fs, r)`, y el 0.99 es su tercer argumento, `r`.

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

Sin limpiar, la relación es 2.6376 dB: la melodía pesa solo 1,8 veces más que el ruido. Las dos ranuras la suben a 10.7784 dB, y el pasa bajos, a 14.0907.

Quitar el zumbido es lo que más gana, 8 dB, porque era el ruido más fuerte: su valor eficaz, 0,158, es el triple que el del siseo, 0,051. En el espectro, después de las ranuras, el pico de 50 Hz baja de 0,2004 a 0,0012, y el de 150, de 0,0996 a 0,0006. El pasa bajos gana 3,3 dB más: se lleva el siseo de encima de 600 Hz, que era la mayor parte. Pero el que cae entre las notas, por debajo de 600 Hz, sigue ahí.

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

Con el proyecto abierto, `runtests("pruebas")` ejecuta las cuatro, y pasan las cuatro.

Un detalle que costó un intento. Al principio, la última prueba leía `"datos/grabacion.wav"`, y dentro de `runtests` no lo encontró (`MATLAB:audiovideo:audioread:fileNotFound`), aunque la carpeta actual era la del proyecto. Por eso la prueba busca los datos junto a su propia carpeta: `mfilename("fullpath")` es el archivo de la prueba, y desde él se llega a `datos/` sin depender de dónde se ejecute.

El informe es `informe.m`, un Live Script en texto plano (capítulo 24): lee la grabación, dibuja el espectro, limpia, mide y guarda el resultado en `datos/filtrada.wav`. Para escucharlo, `sound(x, fs)` y, después, `sound(y, fs)`. En GitHub, `export("informe.m", "informe.md", Format="markdown", Run=true)` lo ejecutó entero: el espectro, las dos medidas (`antes = 2.6376` y `despues = 14.0907`) y el archivo `datos/filtrada.wav`.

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

`ancho` cuenta, de medio en medio hercio, las frecuencias que pierden más de la mitad de su energía. Con `r = 0.95`, la ranura tiene 118 Hz de ancho: de una onda de 40 Hz deja pasar solo el 13 %. Con 0.99, el ancho baja a 25,5 Hz, y de 40 Hz deja pasar el 62 %. Con 0.999, 2,5 Hz. El ancho es, más o menos, (1 − r)·fs/π: con 0.99, 25,5 Hz. Cuanto más cerca de 1, más fino el corte.

Pero una ranura estrecha tiene un precio: tarda en ponerse en marcha. `filter` empieza sin pasado, y la ranura necesita unas cuantas vueltas de la onda para cancelarla. Con un zumbido de 50 Hz solo, de valor eficaz 0,141, en la primera décima de segundo quedan 0,010 con `r = 0.95`, 0,035 con 0.99 y 0,100 con 0.999. Esta última, en ese rato, casi no ha quitado nada. En la última décima, con las tres, no queda nada que se vea con seis decimales. Una ranura estrecha respeta más lo que no es zumbido, pero tarda más en arrancar. 0.99 es un término medio.

Este proyecto usa solo MATLAB base. La Signal Processing Toolbox trae funciones para diseñar filtros de muchas clases y para aplicarlos sin retraso, hacia delante y hacia atrás. Pero por dentro hacen lo mismo que `ranura` y `filter`: elegir coeficientes y mezclar muestras.
::::

:::{admonition} La misma idea en tres lenguajes
:class: seealso
| | MATLAB | Python | Julia |
|---|---|---|---|
| Leer un WAV | `audioread` | `scipy.io.wavfile.read` | `wavread` (WAV.jl) |
| Transformada | `fft`, `ifft` | `numpy.fft.fft`, `ifft` | `fft`, `ifft` (FFTW.jl) |
| Aplicar un filtro | `filter(b, a, x)` | `scipy.signal.lfilter(b, a, x)` | `filt(b, a, x)` (DSP.jl) |
| Una ranura ya hecha | no en MATLAB base: a mano, como `ranura` | `scipy.signal.iirnotch` | `iirnotch` (DSP.jl) |
| Señal/ruido | 2,6376 → 10,7784 → 14,0907 dB | lo mismo | lo mismo |

Comprobado aquí con Python 3.13 (NumPy 2.5, SciPy 1.18) y Julia 1.13 (DSP.jl 0.8, FFTW.jl y WAV.jl), con los mismos archivos y la misma ranura: las tres relaciones señal/ruido coinciden en cuatro decimales. En Python hay que dividir entre 32 768, porque `wavfile.read` devuelve los enteros de 16 bits tal como están en el archivo. El `iirnotch` de SciPy y el de DSP.jl no piden nuestro `r`, sino lo ancha que es la ranura, dicho de otra manera.
:::

## Conexiones

- **Vectores y funciones** (capítulos 2 y 5): la señal es un vector, y cada paso, una función de `src/`.
- **Gráficos** (capítulo 12): la señal en el tiempo y el espectro.
- **Fourier** (capítulo 16): `fft` para ver las frecuencias, `ifft` para volver al tiempo.
- **Precisión** (capítulo 21): `g50` no da 0 exacto, sino un número del tamaño del redondeo.
- **Pruebas, proyectos y Live Scripts** (capítulos 22 a 24): un proyecto que otro puede abrir, comprobar y leer.

Y lo que el filtro no hace. Después de limpiar, aún sobra algo: el siseo que cae por debajo de 600 Hz, entre las notas, y el zumbido del primer momento, mientras las ranuras arrancan. Para quitar ese siseo haría falta saber más de la señal: por ejemplo, que entre nota y nota no debería sonar nada. Y aquí jugábamos con ventaja: teníamos la melodía sola para medir. En una grabación de verdad no la hay, y la medida final es el oído.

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

1. 3 · 44 100 = 132 300 muestras.

2. `fs / n` = 8000 / 16 000 = 0,5 Hz. Con medio segundo, 4000 muestras, serían 2 Hz: cuanto más dura la grabación, más fino es el espectro.

3. `b = [1.0000 -1.9978 1.0000]` y `a = [1.0000 -1.9778 0.9801]`. Solo cambia `w0`, y con él, el número del medio; el `0.9801`, que es r², no.

4. Con 0.95, 0,129: el 13 %. Con 0.99, 0,616: el 62 %. La ranura ancha se lleva por delante todo lo que hay cerca de 50 Hz.

5. 1,14 dB: peor que antes del pasa bajos (10,78). Por encima de 300 Hz están tres de las cuatro notas, 330, 392 y 523, y el filtro se las lleva. Lo que se quita de la melodía cuenta como ruido.

6. 6,78 dB: peor que sin quitar el siseo (10,78). Una media de 5 muestras no corta en una frecuencia: va frenando poco a poco, y frena también la nota de 523 Hz, un 16 %. El pasa bajos con Fourier corta justo donde queremos.

::::{div}
:class: afondo
7. En la primera décima de segundo quedan 0,100 de los 0,141 del zumbido: casi todo. En la última, nada. Una ranura muy estrecha tarda mucho en arrancar.

8. `ranura` comprueba sus argumentos con un bloque `arguments` (capítulo 5), y `r = 1` no está en el rango que pide:

   ```matlab
   function laRanuraRechazaRUno(prueba)
       prueba.verifyError(@() ranura(50, 8000, 1), "MATLAB:validators:mustBeInRange")
   end
   ```

   El mensaje es *Invalid argument at position 3. Value must be greater than or equal to 0, and less than 1.* Con `r = 1`, `a` sería igual que `b`: se compensarían en todas las frecuencias, y el filtro no quitaría nada.
::::
