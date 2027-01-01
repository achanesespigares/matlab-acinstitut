"""octave.py · ejecuta en GNU Octave los programas de los capítulos, en los dos idiomas, y compara paso a paso.

    python3 en/comprobaciones/octave.py [ORDEN DE OCTAVE]        (por omisión, «octave-cli»)

MATLAB no se puede instalar aquí. Octave entiende casi todo el lenguaje, y eso basta para comprobar la traducción:
  1. cada programa en inglés hace en Octave lo mismo que el español: los mismos pasos, líneas, variables, números y errores,
     con los nombres y los textos traducidos (los que usa graba.py para las trazas);
  2. donde Octave da el mismo valor que MATLAB, la traza en inglés que enseña el libro tiene ese valor.
Un programa que Octave no puede seguir hasta el final (tablas, dictionary, gráficos) se detiene en el mismo sitio en los dos idiomas.
"""
import json, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

EN = Path(__file__).resolve().parent.parent
RAIZ = EN.parent
sys.path.insert(0, str(EN))
sys.dont_write_bytecode = True
import graba, programas

OCTAVE = sys.argv[1] if len(sys.argv) > 1 else "octave-cli"


def sin_arguments(codigo):
    """Octave no aplica los valores por defecto de un bloque arguments: se escriben como los del libro de antes, con nargin."""
    def cambia(m):
        nombres = [re.match(r"\s*(\w+)", l)[1] for l in m[1].strip("\n").split("\n")]
        return "".join(f"if nargin < {i}, {n} = {d}; end\n" for i, (n, l) in enumerate(zip(nombres, m[1].strip("\n").split("\n")), 1)
                       for d in re.findall(r"\)\s*(?:double|struct)?\s*(?:\{[^}]*\})?\s*=\s*(.+)$", l))
    return re.sub(r"(?m)^arguments\n((?: .*\n)+)end\n", cambia, codigo)


def prepara(d, progs, clases, proyectos):
    shutil.copytree(RAIZ / "herramientas", d / "herramientas")
    (d / "programas").mkdir(parents=True), (d / "clases").mkdir(), (d / "datos" / "trazas").mkdir(parents=True)
    shutil.copytree(proyectos, d / "datos" / "proyectos")
    for f in (d / "datos" / "proyectos").glob("*/src/*.m"):
        f.write_text(sin_arguments(f.read_text(encoding="utf-8")), encoding="utf-8")
    for n, (c, carpeta) in progs.items():
        (d / "programas" / f"{n}.m").write_text(c + "\n", encoding="utf-8")
        if carpeta:
            (d / "programas" / f"{n}.carpeta").write_text(carpeta + "\n", encoding="utf-8")
    for n, c in clases.items():
        (d / "clases" / f"{n}.m").write_text(c + "\n", encoding="utf-8")


def ejecuta(d, n, carpeta):
    # cada programa, en una carpeta suya: dos que escriben «notas.csv» a la vez no se estorban
    propia = d / "sitio" / n
    propia.mkdir(parents=True)
    rutas = [d / "herramientas", d / "clases"] + ([d / carpeta / "src"] if carpeta else [])
    orden = "warning off; " + " ".join(f"addpath('{r}');" for r in rutas) + f" cd('{propia}'); trazar('{n}')"
    try:
        r = subprocess.run([OCTAVE, "--eval", orden], capture_output=True, text=True, timeout=240, errors="replace")
    except subprocess.TimeoutExpired:
        return None, "tarda demasiado"
    f = d / "datos" / "trazas" / f"{n}.json"
    return (json.loads(f.read_text(encoding="utf-8")), "") if f.exists() else (None, r.stderr.strip().split("\n")[0])


def simple(d, t):
    """Lo que vale un valor, sin cómo lo escribe la consola."""
    if not isinstance(d, dict):
        return d
    c = d.get("c")
    r = {"c": t.nombre(c), "tam": d.get("tam")}
    if "v" in d:
        v = d["v"] if isinstance(d["v"], list) else [d["v"]]
        r["v"] = [t.formula(x) if c == "function_handle" else t.texto(x) if c in ("char", "string") else x for x in v]
        if c == "char":
            r["tam"] = [len(r["v"]) if any(r["v"]) else 0, max(map(len, r["v"]), default=0)]
    if "campos" in d:
        r["campos"] = [t.nombre(x) for x in d["campos"] if x != "stack"]        # la pila de un error lleva los números de columna
    if "el" in d:
        r["el"] = [simple(x, t) for x, k in zip(d["el"], d.get("campos") or d["el"]) if k != "stack"]
    if r.get("tam") == [1, 1] and r["c"] == "char":
        r["tam"] = [1, 1]
    return r


def error(x, t):
    """Un error de Octave dice en qué columna está el nombre, y la columna cambia con el largo de los nombres."""
    x = re.sub(r", column \d+", "", t.mensaje(x))
    return re.sub(r"^\w+(?=\()|\w+(?= class$)", lambda m: t.nombre(m[0]), x)


def pasos(d, t, matlab):
    """Los pasos de una traza de Octave, con los nombres y los textos en inglés. Solo las variables que MATLAB también tiene en ese
    paso; de un texto, solo si Octave no lo ha convertido en números (en Octave, "a" + "b" suma los códigos y ["a" "b"] los pega)."""
    salida = []
    for i, p in enumerate(d["pasos"]):
        m_ = matlab["pasos"][i] if i < len(matlab["pasos"]) else {"estado": {}}
        def ambito(e, ref=None):
            r = {}
            for k, v in (e.items() if isinstance(e, dict) else ()):
                m = ref.get(k) if ref is not None else {"c": ""}
                if m is None or m["c"] == "string" and (v.get("c") != "char" or m["tam"] != [1, 1]):
                    continue
                r[t.nombre(k)] = simple(v, t)
            return r
        if any(v["c"] == "string" and v["tam"] != [1, 1] and k in (p["estado"] or {}) for k, v in (m_["estado"] or {}).items()):
            break                                                    # un vector de string: Octave lo ha pegado en un solo texto, y ya no sigue el programa
        salida.append({"tipo": p["tipo"], "linea": p["linea"], "estado": ambito(p["estado"], m_["estado"] or {}), "valor": p.get("cumple"),
                       "marcos": [(t.nombre(m["nombre"]), m["linea"], m["desde"], ambito(m["vars"])) for m in p.get("marcos", [])],
                       "error": error(p.get("error") or "", t), "id": t.texto(p.get("id") or "")})
    return salida


# los textos que calcula MATLAB con funciones de string que Octave no tiene: la misma cuenta, escrita para Octave
CALCULADOS = {
    "06-text-2": ["['sun' ' & ' 'moon']"], "06-text-3": ["['sun' ' & ' 'moon']"],
    "06-text-4": ["upper('March')", "upper('August')", "upper('September')"],
    "06-text-5": ["['The grade: ' num2str(7.25)]"],
    "06-text-6": ["strsplit('my bird eats berries'){1}", "strsplit('my bird eats berries'){3}", "strsplit('my bird eats berries'){4}",
                  "strrep('my bird eats berries', 'bird', 'horse')", "strjoin(fliplr(strsplit('my bird eats berries')), ' ')"],
    "08-cells-and-structures-3": ["fieldnames(struct('name', 1, 'grades', 2, 'age', 3)){%d}" % i for i in (1, 2, 3)],
    "09-tables-1": ["'name'", "'grade'", "'age'"], "09-tables-6": ["'grade'"], "10-classes-1": ["'Account'"],
    "23-projects-and-path-3": ["fullfile('/tmp', 'watch23')"], "23-projects-and-path-4": ["fullfile('/tmp', 'borrowed23')"],
}


def calculados(calc):
    if set(calc) != set(CALCULADOS):
        return ["en/textos/programas.txt no tiene los programas de CALCULADOS: " + ", ".join(set(calc) ^ set(CALCULADOS))]
    orden = " ".join(f"disp({x});" for v in CALCULADOS.values() for x in v)
    sale = iter(subprocess.run([OCTAVE, "--eval", orden], capture_output=True, text=True).stdout.split("\n"))
    return [f"{n}: Octave da {a} y la tabla dice {b}" for n, v in CALCULADOS.items()
            for a, b in [([next(sale) for _ in v], list(calc[n].values()))] if sorted(a) != sorted(b)]


def iguales(a, b):
    try:
        x, y = float(a), float(b)
        return x == y or abs(x - y) <= max(1e-9, 1e-6 * max(abs(x), abs(y)))
    except ValueError:
        return a == b


def confirma(m, o, cuenta):
    """¿Cuántos valores de la traza del libro (la de MATLAB, en inglés) son los que da Octave?"""
    if "v" in m and isinstance(o, dict) and "v" in o:
        ov = o["v"] if isinstance(o["v"], list) else [o["v"]]
        cuenta[len(m["v"]) == len(ov) and all(map(iguales, m["v"], ov))] += 1
    if isinstance(o, dict):
        for x, y in zip(m.get("el", []), o.get("el", [])):
            confirma(x, y, cuenta)


def main():
    pares, clases = programas.parejas()
    calc = graba.tablas()
    (pe, ce), (pi, ci) = programas.saca(RAIZ / "capitulos"), programas.saca(EN / "chapters")
    malos = calculados(calc)
    distintos, no, pasos_vistos, paran, cuenta, discrepa = [], [], 0, 0, {True: 0, False: 0}, []
    with tempfile.TemporaryDirectory() as tmp:
        es, en = Path(tmp) / "es", Path(tmp) / "en"
        prepara(es, pe, ce, RAIZ / "datos" / "proyectos")
        prepara(en, pi, ci, EN / "datos" / "proyectos")
        graba.genera(Path(tmp) / "libro")
        with ThreadPoolExecutor(4) as hilos:
            res = list(hilos.map(lambda p: (ejecuta(es, p[0], p[3]), ejecuta(en, p[1], p[5])), pares))
        for (a, b, c1, _, c2, _), ((ra, ea), (rb, eb)) in zip(pares, res):
            if ra is None or rb is None:
                no.append(f"{b}: {eb or ea}")
                if (ra is None) != (rb is None):
                    distintos.append(f"{b}: solo se ejecuta en un idioma ({ea} / {eb})")
                continue
            t = graba.Programa(a, b, c1, c2, calc.get(b, {}), clases)
            libro = json.loads((Path(tmp) / "libro" / "trazas" / f"{b}.json").read_text(encoding="utf-8"))
            original = json.loads((RAIZ / "datos" / "trazas" / f"{a}.json").read_text(encoding="utf-8"))
            A, B = pasos(ra, t, original), pasos(rb, graba.Programa(b, b, c2, c2, {}, [(y, y) for _, y in clases]), libro)
            pasos_vistos += len(B)
            paran += len(B) < len(original["pasos"])
            for i, (x, y) in enumerate(zip(A, B)):
                if x != y:
                    k = next(k for k in x if x[k] != y[k])
                    distintos.append(f"{b}, paso {i}, línea {x['linea']}: {k}: {json.dumps(x[k], ensure_ascii=False)[:300]} ≠ {json.dumps(y[k], ensure_ascii=False)[:300]}")
                    break
            else:
                if len(A) != len(B):
                    distintos.append(f"{b}: {len(A)} pasos y {len(B)}")
            for p, q in zip(libro["pasos"], rb["pasos"]):
                if p["linea"] != q["linea"] or not isinstance(q["estado"], dict):
                    break
                antes = cuenta[False]
                for k, v in p["estado"].items():
                    if k in q["estado"]:
                        confirma(v, q["estado"][k], cuenta)
                if cuenta[False] > antes:
                    discrepa.append(b)
    print(f"{len(pares) - len(no)} programas ejecutados en Octave en los dos idiomas, {pasos_vistos} pasos; {paran} se detienen antes que en MATLAB, en el mismo sitio en los dos idiomas")
    print(f"{cuenta[True]} valores de las trazas del libro, confirmados por Octave; {cuenta[False]}, no (en {len(set(discrepa))} programas: {', '.join(sorted(set(discrepa)))})")
    print("sin ejecutar:\n  " + "\n  ".join(no) if no else "")
    distintos += malos
    print(f"{sum(map(len, CALCULADOS.values()))} textos calculados, comprobados uno a uno en Octave: {len(malos)} mal")
    print("\n".join(distintos) if distintos else "ninguna diferencia entre los dos idiomas")
    return 1 if distintos else 0


if __name__ == "__main__":
    sys.exit(main())
