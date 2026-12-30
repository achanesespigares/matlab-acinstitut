"""programas.py · saca de los capítulos en inglés los programas con visualizador, igual que herramientas/extraer.py del español.

    python3 en/programas.py DESTINO        escribe DESTINO/programas/*.m (y .carpeta) y DESTINO/clases/*.m
"""
import importlib.util, json, pathlib, re, sys

EN = pathlib.Path(__file__).resolve().parent
RAIZ = EN.parent
_e = importlib.util.spec_from_file_location("extraer", RAIZ / "herramientas" / "extraer.py")
extraer = importlib.util.module_from_spec(_e)
sys.dont_write_bytecode = True
_e.loader.exec_module(extraer)


def saca(carpeta):
    """({nombre de la traza: (programa, carpeta o None)}, {clase: código}) de una carpeta de capítulos."""
    progs, clases = {}, {}
    for ruta in sorted(pathlib.Path(carpeta).glob("*.md")):
        previo = None
        for clase, contenido in extraer.bloques(ruta.read_text(encoding="utf-8")):
            if clase == "codigo":
                m = re.match(r"\s*classdef\s+(?:\([^)]*\)\s*)?(\w+)", contenido)
                if m:
                    clases[m[1]] = contenido.rstrip("\n")
                else:
                    previo = contenido
                continue
            datos = json.loads(contenido or "{}")
            if "archivo" not in datos:
                continue
            if previo is None:
                raise SystemExit(f"{ruta.name}: el visualizador {datos['archivo']} no tiene un programa encima")
            progs[pathlib.Path(datos["archivo"]).stem] = (previo.rstrip("\n"), datos.get("carpeta"))
            previo = None
    return progs, clases


def parejas():
    """[(nombre en español, nombre en inglés)] de los programas, por capítulo y orden; y lo mismo de las clases."""
    (pe, ce), (pi, ci) = saca(RAIZ / "capitulos"), saca(EN / "chapters")
    clave = lambda n: (n[:2], int(n.rsplit("-", 1)[1]))
    es, en = sorted(pe, key=clave), sorted(pi, key=clave)
    if [clave(a) for a in es] != [clave(b) for b in en]:
        raise SystemExit("los visualizadores de los capítulos en inglés no son los del español")
    if len(ce) != len(ci):
        raise SystemExit("no hay las mismas clases")
    return [(a, b, *pe[a], *pi[b]) for a, b in zip(es, en)], list(zip(ce.items(), ci.items()))


if __name__ == "__main__":
    destino = pathlib.Path(sys.argv[1])
    progs, clases = saca(EN / "chapters")
    (destino / "programas").mkdir(parents=True, exist_ok=True)
    (destino / "clases").mkdir(exist_ok=True)
    for n, (codigo, carpeta) in progs.items():
        (destino / "programas" / f"{n}.m").write_text(codigo + "\n", encoding="utf-8")
        if carpeta:
            (destino / "programas" / f"{n}.carpeta").write_text(carpeta + "\n", encoding="utf-8")
    for n, codigo in clases.items():
        (destino / "clases" / f"{n}.m").write_text(codigo + "\n", encoding="utf-8")
    print(len(progs), "programas y", len(clases), "clases")
