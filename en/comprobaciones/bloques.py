"""bloques.py · cada bloque de código de los capítulos y cada archivo de los proyectos es el mismo programa en los dos idiomas.

    python3 en/comprobaciones/bloques.py

Se parten en piezas: los números, los signos y las palabras del lenguaje tienen que ser los mismos y estar en el mismo orden.
Solo pueden cambiar los nombres, los textos y los comentarios, y un nombre se traduce siempre igual dentro de un capítulo
(si no, se enseña). También mira que ningún nombre nuevo tape una función de MATLAB de las que usa el libro.
"""
import re, sys
from collections import defaultdict
from pathlib import Path

EN = Path(__file__).resolve().parent.parent
RAIZ = EN.parent
sys.path.insert(0, str(EN))
sys.dont_write_bytecode = True
import matlab

PROYECTOS = {"audio": ("audio", {"src/snrDb.m": "src/snrDb.m", "src/espectro.m": "src/getSpectrum.m", "src/ranura.m": "src/notch.m",
                                 "src/limpiaAudio.m": "src/cleanAudio.m", "src/pasaBajos.m": "src/removeAbove.m", "informe.m": "report.m",
                                 "crear_grabacion.m": "create_recording.m", "pruebas/AudioTest.m": "tests/AudioTest.m",
                                 "datos/grabacion.wav": "data/recording.wav", "datos/melodia.wav": "data/melody.wav", "matlab.toml": "matlab.toml"}),
             "pendulo": ("pendulum", {"src/simula.m": "src/simulate.m", "src/dinamica.m": "src/dynamics.m", "src/pid.m": "src/pid.m",
                                      "src/parametros.m": "src/parameters.m", "informe.m": "report.m", "pruebas/PenduloTest.m": "tests/PendulumTest.m",
                                      "matlab.toml": "matlab.toml"})}


def bloques(texto):
    """[(lenguaje, código)] de un capítulo, también los que van dentro de una lista."""
    salida, lineas, i = [], texto.split("\n"), 0
    while i < len(lineas):
        if m := re.match(r"( *(?:\d+\. )?)(`{3,})\s*(\{code-block\}\s*)?(\S*).*$", lineas[i]):
            j = i + 1
            while lineas[j].strip() != m[2]:
                j += 1
            if "anywidget" not in lineas[i]:
                salida.append((m[4], "\n".join(l[len(m[1]):] for l in lineas[i + 1:j])))
            i = j
        i += 1
    return salida


def parejas_capitulos():
    extra = dict(l.split("|") for l in (EN / "parejas.txt").read_text(encoding="utf-8").split("\n") if "|" in l)
    es = {p.name[:2]: p for p in (RAIZ / "capitulos").glob("[0-9]*.md")}
    return [(RAIZ / "capitulos" / extra[p.name] if p.name in extra else es[p.name[:2]], p) for p in sorted((EN / "chapters").glob("*.md"))]


def esqueleto(codigo):
    return [(k, t if k in "pdo" else "") for k, t, _, _ in matlab.piezas(codigo)]


def main():
    fallos, avisos, n = [], [], 0
    for a, b in parejas_capitulos():
        A, B = bloques(a.read_text(encoding="utf-8")), bloques(b.read_text(encoding="utf-8"))
        if [x for x, _ in A] != [x for x, _ in B]:
            fallos.append(f"{b.name}: no hay los mismos bloques: {[x for x, _ in A]} / {[x for x, _ in B]}")
            continue
        nombres = defaultdict(lambda: defaultdict(list))
        for i, ((l, ce), (_, ci)) in enumerate(zip(A, B), 1):
            n += 1
            if l != "matlab":
                continue
            if esqueleto(ce) != esqueleto(ci):
                pares = [(x, y) for x, y in zip(matlab.piezas(ce), matlab.piezas(ci)) if x[0] != y[0] or x[0] in "pdo" and x[1] != y[1]]
                fallos.append(f"{b.name}, bloque {i}: no es el mismo programa: {pares[:1] or 'distinto largo'}")
                continue
            for (k, x, _, _), (_, y, _, _) in zip(matlab.piezas(ce), matlab.piezas(ci)):
                if k == "n":
                    nombres[x][y].append(i)
        for x, ys in nombres.items():
            if len(ys) > 1:
                avisos.append(f"{b.name}: «{x}» es " + ", ".join(f"{y} (bloque {', '.join(map(str, dict.fromkeys(z)))})" for y, z in ys.items()))
    for p, (q, archivos) in PROYECTOS.items():
        de, a = RAIZ / "datos" / "proyectos" / p, EN / "datos" / "proyectos" / q
        if {f.relative_to(de).as_posix() for f in de.rglob("*") if f.is_file()} != set(archivos) or {f.relative_to(a).as_posix() for f in a.rglob("*") if f.is_file()} != set(archivos.values()):
            fallos.append(f"proyecto {q}: no están los mismos archivos")
            continue
        for x, y in archivos.items():
            n += 1
            if x.endswith(".m"):
                ce, ci = (de / x).read_text(encoding="utf-8"), (a / y).read_text(encoding="utf-8")
                if esqueleto(ce) != esqueleto(ci):
                    fallos.append(f"proyecto {q}: {y} no es el mismo programa que {x}")
            elif x.endswith(".wav") and (de / x).read_bytes() != (a / y).read_bytes():
                fallos.append(f"proyecto {q}: {y} no es el mismo sonido")
    print("\n".join(avisos + fallos))
    print(f"{n} bloques y archivos, {len(avisos)} nombres con más de una traducción, {len(fallos)} fallos")
    return 1 if fallos else 0


if __name__ == "__main__":
    sys.exit(main())
