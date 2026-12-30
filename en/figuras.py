"""figuras.py · las figuras que llevan palabras, con las palabras en inglés.

    python3 en/figuras.py        escribe en/datos/figuras/*.png y origen.json (hace falta Pillow, NumPy, OpenCV y la letra Liberation Sans)

Las figuras son las que dibujó MATLAB en GitHub. Aquí no hay MATLAB para volver a dibujarlas, así que en las pocas que llevan
palabras del programa (un título, el nombre de un eje, una leyenda) se borra solo el rótulo en español y se escribe el inglés en
su sitio, con la misma letra, el mismo tamaño y el mismo color. Las curvas, los ejes y los números no se tocan.
El sitio y el tamaño no se ponen a mano: se busca el rótulo español dibujándolo con esa letra, y tiene que encajar.
Las demás figuras no tienen palabras y son las del español tal cual: las copia graba.py.
"""
import hashlib, json, sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

EN = Path(__file__).resolve().parent
RAIZ = EN.parent
sys.path.insert(0, str(EN))
sys.dont_write_bytecode = True
import graba

LETRA = "/usr/share/fonts/truetype/liberation/LiberationSans-{}.ttf"
# programa en inglés: (clase, español, inglés). La clase dice cómo se coloca: título, eje x y eje y, centrados; leyenda, por la izquierda
ROTULOS = {
    "12-plots-3": [("titulo", "Seno y coseno", "Sine and cosine"), ("x", "x (radianes)", "x (radians)"), ("y", "valor", "value")],
    "12-plots-4": [("titulo", "Cada nota", "Each grade"), ("titulo", "Cuántas hay de cada", "How many of each")],
    "12-plots-5": [("x", "altura (cm)", "height (cm)"), ("y", "peso (kg)", "weight (kg)")],
    "15-differential-equations-3": [("leyenda", "posición", "position"), ("leyenda", "velocidad", "velocity")],
    "15-differential-equations-5": [("leyenda", "conejos", "rabbits"), ("leyenda", "zorros", "foxes"), ("x", "conejos", "rabbits"), ("y", "zorros", "foxes")],
    "15-differential-equations-6": [("leyenda", "de serie", "default")],
    "16-signals-and-fourier-6": [("leyenda", "medidas", "data"), ("leyenda", "lineal", "linear")],
    "24-live-scripts-1": [("x", "Día", "Day")],
    "26-audio-project-2": [("x", "frecuencia (Hz)", "frequency (Hz)")],
    "26-audio-project-5": [("x", "frecuencia (Hz)", "frequency (Hz)")],
}


def dibuja(texto, tam, negrita, girado):
    """El rótulo solo, en gris (0 = papel, 1 = tinta), y cuánto sobresale por arriba de la línea de base."""
    f = ImageFont.truetype(LETRA.format("Bold" if negrita else "Regular"), tam)
    ancho, alto = int(f.getlength(texto)) + 8, int(tam * 1.6)
    im = Image.new("L", (ancho, alto), 0)
    ImageDraw.Draw(im).text((4, int(tam * 1.15)), texto, font=f, fill=255, anchor="ls")
    a = np.asarray(im, np.float32) / 255
    return np.rot90(a).copy() if girado else a


def busca(gris, texto, clase):
    """(parecido, tamaño, fila, columna) del rótulo en la figura: gris va de 0 (papel) a 1 (tinta)."""
    mejor = (0, 0, 0, 0)
    for tam in np.arange(17, 31.01, 0.25):
        t = dibuja(texto, float(tam), clase == "titulo", clase == "y")
        r = cv2.matchTemplate(gris, t, cv2.TM_CCOEFF_NORMED)
        suma = cv2.integral(gris)                                    # donde no hay tinta, el parecido no significa nada
        h, w = t.shape
        tinta = suma[h:, w:] - suma[:-h, w:] - suma[h:, :-w] + suma[:-h, :-w]
        r[(tinta < 0.7 * t.sum()) | ~np.isfinite(r)] = 0
        if clase == "x":                                             # el nombre del eje va debajo de los números; la misma palabra puede estar en la leyenda
            r[: int(gris.shape[0] * 0.8)] = 0
        if clase == "leyenda":
            r[int(gris.shape[0] * 0.5):] = 0
        _, m, _, (c, f) = cv2.minMaxLoc(r)
        if m > mejor[0]:
            mejor = (m, float(tam), f, c)
    return mejor


def rotula(imagen, rotulos):
    a = np.asarray(imagen).copy()
    hechos = []
    for clase, es, en in rotulos:
        gris = (255 - a.min(axis=2).astype(np.float32)) / 222
        parecido, tam, f, c = busca(gris, es, clase)
        if parecido < 0.7:                                           # todavía no está dibujado en este paso
            if parecido > 0.5:
                raise SystemExit(f"«{es}» casi encaja ({parecido:.2f}): hay que mirarlo")
            continue
        viejo = dibuja(es, tam, clase == "titulo", clase == "y")
        h, w = viejo.shape
        filas, cols = np.where(viejo > 0.02)
        zona = a[f:f + h, c:c + w]
        tinta = zona[viejo > 0.95]
        color = np.median(tinta, axis=0) if len(tinta) else np.array([33, 33, 33])
        # el rectángulo del rótulo, con un margen; por su borde no puede pasar nada (ni un eje ni una curva). MATLAB separa las letras
        # un poco más que Pillow, y un rótulo largo acaba unos píxeles más a la derecha: el margen crece hasta que el borde queda limpio
        for margen in range(2, 10):
            y0, y1, x0, x1 = f + filas.min() - 3, f + filas.max() + 4, c + cols.min() - margen, c + cols.max() + 1 + margen
            while clase == "titulo" and a[y1 - 1, x0:x1].min() < 250 and y1 > f + filas.max() - 1:  # un título casi toca el eje de arriba
                y1 -= 1
            # el borde de la leyenda puede cruzar el rótulo de arriba abajo: en un paso intermedio, MATLAB aún no la ha ensanchado
            cruza = np.where((a[y0, x0:x1].min(axis=1) < 250) & (a[y1 - 1, x0:x1].min(axis=1) < 250))[0] + x0 if clase == "leyenda" else np.array([], int)
            linea = a[y0, cruza].copy()
            limpio = a[y0:y1, x0:x1].copy()
            limpio[:, cruza - x0] = 255
            if min(limpio[0].min(), limpio[-1].min(), limpio[:, 0].min(), limpio[:, -1].min()) >= 250:
                break
        else:
            raise SystemExit(f"«{es}»: algo cruza el rectángulo del rótulo")
        a[y0:y1, x0:x1] = 255
        a[y0:y1, cruza] = linea
        lados = a[y0:y1, max(0, x0 - 12):x1 + 12]                    # a los lados no puede quedar un trozo de letra
        if clase != "y" and lados.min() < 250 and clase != "leyenda":
            raise SystemExit(f"«{es}»: queda tinta al lado del rótulo")
        nuevo = dibuja(en, tam, clase == "titulo", clase == "y")
        nh, nw = nuevo.shape
        if clase == "leyenda":
            f2, c2 = f, c
        elif clase == "y":
            f2, c2 = f + round((h - nh) / 2), c
        else:
            f2, c2 = f, c + round((w - nw) / 2)
        dest = a[f2:f2 + nh, c2:c2 + nw]
        alfa = nuevo[..., None]
        if dest[nuevo > 0.02].min() < 200 and not len(cruza):
            raise SystemExit(f"«{en}» pisa el dibujo")
        a[f2:f2 + nh, c2:c2 + nw] = np.round(dest * (1 - alfa) + color * alfa).astype(np.uint8)
        hechos.append((clase, es, round(parecido, 3), tam))
    return Image.fromarray(a), hechos


def main():
    import tempfile
    destino = EN / "datos" / "figuras"
    destino.mkdir(parents=True, exist_ok=True)
    for f in destino.glob("*"):
        f.unlink()
    figuras = graba.genera(tempfile.mkdtemp())
    origen, vistos = {}, {p: set() for p in ROTULOS}
    for nueva, vieja in sorted(figuras.items()):
        programa = nueva.rsplit("-", 1)[0]
        if programa not in ROTULOS:
            continue
        ruta = RAIZ / "datos" / "figuras" / vieja
        im, hechos = rotula(Image.open(ruta).convert("RGB"), ROTULOS[programa])
        print(nueva, hechos)
        vistos[programa] |= {(c, e) for c, e, *_ in hechos}
        if hechos:
            im.save(destino / nueva, optimize=True)
            origen[nueva] = {"de": vieja, "sha256": hashlib.sha256(ruta.read_bytes()).hexdigest()}
    for p, r in ROTULOS.items():
        if falta := {(c, e) for c, e, _ in r} - vistos[p]:
            raise SystemExit(f"{p}: no se ha encontrado {falta}")
    (destino / "origen.json").write_text(json.dumps(origen, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(len(origen), "figuras con las palabras en inglés")


if __name__ == "__main__":
    main()
