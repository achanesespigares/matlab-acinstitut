#!/usr/bin/env python3
"""extraer.py · saca de los capítulos los programas que llevan visualizador.

Cada visualizador de MATLAB del libro es un bloque

    ```{anywidget} ../widgets/traza-m.mjs
    {"archivo":"datos/trazas/01-calculadora-1.json", ...}
    ```

y su programa es el bloque de código MATLAB que tiene justo encima. Este script escribe ese
programa en programas/01-calculadora-1.m, con el mismo nombre que la traza. Después,
herramientas/trazar_todo.m ejecuta cada programa en MATLAB (o en Octave) y escribe la traza.

Uso:  python3 herramientas/extraer.py [capitulos/*.md]
"""
import json
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
BLOQUE = re.compile(r"^(`{3,})\s*(\{code-cell\}\s*matlab|matlab|\{anywidget\}\s*\S*traza-m\.mjs)\s*$")


def bloques(texto):
    """Los bloques de código del capítulo, en orden: (clase, contenido)."""
    lineas, i, out = texto.split("\n"), 0, []
    while i < len(lineas):
        m = BLOQUE.match(lineas[i].strip())
        if not m:
            i += 1
            continue
        valla, clase, j = m.group(1), m.group(2), i + 1
        while j < len(lineas) and lineas[j].strip() != valla:
            j += 1
        out.append(("widget" if "anywidget" in clase else "codigo", "\n".join(lineas[i + 1:j])))
        i = j + 1
    return out


def main(archivos):
    destino = RAIZ / "programas"
    destino.mkdir(exist_ok=True)
    escritos, clases = [], []
    for ruta in archivos:
        previo = None
        for clase, contenido in bloques(pathlib.Path(ruta).read_text(encoding="utf-8")):
            if clase == "codigo":
                # una clase (classdef) va a clases/Nombre.m, donde MATLAB la encuentra; no es un programa
                m = re.match(r"\s*classdef\s+(?:\([^)]*\)\s*)?(\w+)", contenido)
                if m:
                    (RAIZ / "clases").mkdir(exist_ok=True)
                    (RAIZ / "clases" / f"{m.group(1)}.m").write_text(contenido.rstrip("\n") + "\n", encoding="utf-8")
                    clases.append(m.group(1))
                    continue
                previo = contenido
                continue
            datos = json.loads(contenido or "{}")
            if "archivo" not in datos:
                continue                      # el laboratorio no tiene programa
            if previo is None:
                sys.exit(f"{ruta}: el visualizador {datos['archivo']} no tiene un programa encima")
            nombre = pathlib.Path(datos["archivo"]).stem
            (destino / f"{nombre}.m").write_text(previo.rstrip("\n") + "\n", encoding="utf-8")
            # un programa de un proyecto se ejecuta dentro de su carpeta, con el proyecto abierto
            carpeta = destino / f"{nombre}.carpeta"
            if "carpeta" in datos:
                carpeta.write_text(datos["carpeta"] + "\n", encoding="utf-8")
            elif carpeta.exists():
                carpeta.unlink()
            escritos.append(nombre)
            previo = None
    print("Programas:", ", ".join(escritos) if escritos else "ninguno")
    if clases:
        print("Clases:", ", ".join(clases))


if __name__ == "__main__":
    main(sys.argv[1:] or sorted(str(p) for p in (RAIZ / "capitulos").glob("*.md")))
