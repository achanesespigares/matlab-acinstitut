"""construye.py · monta el libro en inglés en en/_obra y, con --web, lo construye con MyST en /en.

    python3 en/construye.py          capítulos, visualizadores, trazas, figuras y proyectos (sin web)
    python3 en/construye.py --web    además, la web en en/_obra/_build/html, lista para copiar a /en

No hace falta MATLAB: las trazas en inglés salen de las que grabó MATLAB con los programas en español (graba.py), así que
siempre van al día con ellas. Si un programa cambia en español y no en inglés, se para. Las figuras que llevan palabras
están en en/datos/figuras (las hace figuras.py); los proyectos, en en/datos/proyectos, y aquí se empaquetan en su zip.
"""
import json, os, re, shutil, subprocess, sys, zipfile
from pathlib import Path

EN = Path(__file__).resolve().parent
RAIZ, OBRA = EN.parent, EN / "_obra"
sys.path.insert(0, str(EN))
sys.dont_write_bytecode = True
import graba

CON_TABLA = ["widgets/traza-m.mjs", "widgets/rutas.mjs"]
TITULO_A_FONDO = 'content:"A fondo"', 'content:"In depth"'


def corre(*a, **k):
    subprocess.run([str(x) for x in a], check=True, **k)


shutil.rmtree(OBRA, ignore_errors=True)
OBRA.mkdir()
shutil.copytree(EN / "chapters", OBRA / "chapters")
for f in ("index.md", "myst.yml"):
    shutil.copy(EN / f, OBRA / f)

shutil.copytree(RAIZ / "estilo", OBRA / "estilo")
css = OBRA / "estilo" / "ac-institut.css"
texto = css.read_text(encoding="utf-8")
if texto.count(TITULO_A_FONDO[0]) != 1:
    raise SystemExit("estilo/ac-institut.css: ya no está la cápsula «A fondo»")
css.write_text(texto.replace(*TITULO_A_FONDO) + (EN / "estilo-en.css").read_text(encoding="utf-8"), encoding="utf-8")
(OBRA / "node_modules").symlink_to(RAIZ / "node_modules")
shutil.copy(RAIZ / "package.json", OBRA)

corre(sys.executable, EN / "traduce.py", *[x for f in CON_TABLA for x in (RAIZ / f, EN / "textos" / f"{Path(f).name}.txt", OBRA / f)])
graba.genera(OBRA / "datos")

# los proyectos para descargar, como herramientas/empaquetar.py: con fecha fija, la misma carpeta da siempre el mismo zip
shutil.copytree(EN / "datos" / "proyectos", OBRA / "datos" / "proyectos")
for carpeta in sorted(p for p in (OBRA / "datos" / "proyectos").iterdir() if p.is_dir()):
    with zipfile.ZipFile(carpeta.with_suffix(".zip"), "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(p for p in carpeta.rglob("*") if p.is_file()):
            info = zipfile.ZipInfo(f"{carpeta.name}/{f.relative_to(carpeta).as_posix()}", (2026, 1, 1, 0, 0, 0))
            info.compress_type, info.external_attr = zipfile.ZIP_DEFLATED, 0o644 << 16
            z.writestr(info, f.read_bytes())

if "--web" in sys.argv:
    corre(RAIZ / "node_modules" / ".bin" / "myst", "build", "--html", cwd=OBRA, env={**os.environ, "BASE_URL": "/en"})
    web = OBRA / "_build" / "html"
    shutil.copytree(OBRA / "datos", web / "datos")
    # lo que piden los capítulos (trazas, carpetas y descargas) y las figuras que piden las trazas tienen que estar en la web
    pedidos = set()
    for c in (EN / "chapters").glob("*.md"):
        t = c.read_text(encoding="utf-8")
        pedidos |= {(c.name, a) for a in re.findall(r'"(?:archivo|carpeta)":"([^"]+)"', t)}
        pedidos |= {(c.name, a) for a in re.findall(r"\(https://matlab\.antonychanes\.com/en/(datos/[^)]+)\)", t)}
        if malos := re.findall(r"\(https://matlab\.antonychanes\.com/(?!en/)[^)]*\)", t):
            raise SystemExit(f"{c.name}: enlaza a la web en español: {malos}")
    for t in sorted((web / "datos" / "trazas").glob("*.json")):
        pedidos |= {(t.name, "datos/figuras/" + p["figura"]) for p in json.loads(t.read_text(encoding="utf-8"))["pasos"] if "figura" in p}
    if rotos := [f"{c}: {a}" for c, a in sorted(pedidos) if not (web / a).exists()]:
        raise SystemExit("archivos que no están en la web: " + ", ".join(rotos))
