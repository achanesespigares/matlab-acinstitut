#!/usr/bin/env python3
"""empaquetar.py · escribe datos/proyectos/NOMBRE.zip con la carpeta de cada proyecto.

El zip lleva una fecha fija en cada archivo: la misma carpeta da siempre el mismo zip, y git
solo ve un cambio cuando cambia de verdad algo del proyecto.
Uso:  python3 herramientas/empaquetar.py
"""
import pathlib
import zipfile

RAIZ = pathlib.Path(__file__).resolve().parent.parent
PROYECTOS = RAIZ / "datos" / "proyectos"
FECHA = (2026, 1, 1, 0, 0, 0)

for carpeta in sorted(p for p in PROYECTOS.iterdir() if p.is_dir()):
    destino = PROYECTOS / f"{carpeta.name}.zip"
    with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(carpeta.rglob("*")):
            if f.is_file():
                info = zipfile.ZipInfo(f"{carpeta.name}/{f.relative_to(carpeta).as_posix()}", FECHA)
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = 0o644 << 16
                z.writestr(info, f.read_bytes())
    print(destino.relative_to(RAIZ), destino.stat().st_size, "bytes")
