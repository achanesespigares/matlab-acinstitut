"""graba.py · las trazas de los programas en inglés, a partir de lo que grabó MATLAB con los programas en español.

    python3 en/graba.py DESTINO        escribe DESTINO/trazas/*.json y DESTINO/figuras/*.png
    python3 en/graba.py --lista        además, enseña cada línea de la consola que cambia, para revisarla

Aquí no hay MATLAB (solo lo hay en GitHub, cuando se publica el libro en español). Pero un programa en inglés es el mismo
que en español, pieza a pieza: solo cambian los nombres, los textos y los comentarios, y programas.py y matlab.py lo comprueban
en cada construcción. Así que lo que contesta MATLAB también es lo mismo, y aquí se cambian en su grabación esos nombres
y esos textos: en las variables, los campos, las columnas y la consola, con las columnas vueltas a alinear como las alinea MATLAB.
Los textos que el programa calcula (sol y luna → sun & moon) están en en/textos/programas.txt, y comprobaciones/octave.py
los comprueba ejecutando los programas en inglés en GNU Octave.

La grabación en español se vuelve a dibujar entera con las mismas reglas antes de usarla: si algo no sale idéntico, se para.
"""
import json, pathlib, re, shutil, sys
from collections import defaultdict

EN = pathlib.Path(__file__).resolve().parent
RAIZ = EN.parent
sys.path.insert(0, str(EN))
sys.dont_write_bytecode = True
import matlab, programas

SEP = "⟹"
FUERTE = re.compile(r"</?strong>")
NOMBRE = re.compile(r"[A-Za-z_]\w*")


def tablas():
    """en/textos/programas.txt: los textos que calcula cada programa. Una línea «[programa]» y debajo sus «español⟹inglés»."""
    por, actual = defaultdict(dict), None
    for n, l in enumerate((EN / "textos" / "programas.txt").read_text(encoding="utf-8").split("\n"), 1):
        if not l.strip() or l.startswith("# "):
            continue
        if m := re.fullmatch(r"\[([\w-]+)\]", l):
            actual = m[1]
            continue
        if l.count(SEP) != 1 or actual is None:
            raise SystemExit(f"en/textos/programas.txt:{n}: hace falta un «{SEP}» y solo uno, dentro de un [programa]")
        a, b = l.split(SEP)
        por[actual][a] = b
    return por


class Programa:
    """Los nombres y los textos de un programa, en los dos idiomas."""

    def __init__(self, es, en, codigo_es, codigo_en, calculados, clases=()):
        self.es, self.en, self.codigo, self.calculados, self.usados = es, en, codigo_en, calculados, set()
        a, b = matlab.piezas(codigo_es), matlab.piezas(codigo_en)
        if [(k, t if k in "pdo" else "") for k, t, _, _ in a] != [(k, t if k in "pdo" else "") for k, t, _, _ in b]:
            for (k, t, l, _), (k2, t2, l2, _) in zip(a, b):
                if k != k2 or k in "pdo" and t != t2:
                    raise SystemExit(f"{en}: no es el mismo programa que {es}: línea {l}, {t!r} ≠ {t2!r}")
            raise SystemExit(f"{en}: no es el mismo programa que {es}")
        self.nombres, self.textos = {}, {}
        for (k, x, l, _), (_, y, _, _) in zip(a, b):
            if k not in "ncs":
                continue
            d, x, y = (self.nombres, x, y) if k == "n" else (self.textos, matlab.interior(x), matlab.interior(y))
            if d.setdefault(x, y) != y:
                raise SystemExit(f"{en}: línea {l}: «{x}» es «{d[x]}» y «{y}»")
        propios = dict(self.nombres)
        for (n_es, c_es), (n_en, c_en) in clases:                     # las clases que usa: los nombres y los textos de su archivo
            if not re.search(rf"\b{n_es}\b", codigo_es):
                continue
            for (k, x, _, _), (k2, y, _, _) in zip(matlab.piezas(c_es), matlab.piezas(c_en), strict=True):
                if k == "n":
                    self.nombres.setdefault(x, y)
                elif k in "cs":
                    self.textos.setdefault(matlab.interior(x), matlab.interior(y))
        # los textos con %d, %s…: lo que imprimen se reconoce y se escribe con el texto en inglés
        self.formatos = []
        for x, y in self.textos.items():
            huecos = r"%[-+ 0#]*[\d*]*(?:\.\d+)?[a-zA-Z]"
            if x != y and re.search(huecos, x.replace("%%", "")):
                for a_, b_ in zip(re.split(r"\\n", x), re.split(r"\\n", y)):
                    if not a_:
                        continue
                    if re.findall(huecos, a_) != re.findall(huecos, b_):
                        raise SystemExit(f"{en}: «{a_}» y «{b_}» no tienen los mismos huecos")
                    patron = "(.*?)".join(re.escape(z.replace("%%", "%")) for z in re.split(huecos, a_))
                    self.formatos.append((re.compile(patron), [z.replace("%%", "%") for z in re.split(huecos, b_)]))
        if len(set(propios.values())) != len(propios):
            raise SystemExit(f"{en}: dos nombres distintos en español son el mismo en inglés")

    def nombre(self, x):
        return self.nombres.get(x, self.textos.get(x, self.calculado(x)))

    def calculado(self, x):
        if x in self.calculados:
            self.usados.add(x)
        return self.calculados.get(x, x)

    def texto(self, x):
        """Lo que vale un texto: uno del programa, uno calculado (tabla) o el nombre de un campo."""
        if x in self.textos:
            return self.textos[x]
        if x in self.calculados:
            return self.calculado(x)
        for patron, trozos in self.formatos:
            if m := patron.fullmatch(x):
                return trozos[0] + "".join(self.texto(g) + z for g, z in zip(m.groups(), trozos[1:]))
        return x

    def mensaje(self, x):
        """Un error: el del programa o uno de MATLAB, que nombra entre comillas simples lo que no encuentra."""
        y = self.texto(x)
        return y if y != x else re.sub(r"'[^']+'", lambda m: self.formula(m[0]), x)

    def restos(self):
        """Las palabras de los nombres y los textos en español que no están en el programa en inglés."""
        palabras = lambda d: {w for x in d for w in re.findall(r"[^\W\d_]{2,}", x)}
        es = palabras([*self.nombres, *self.textos, *self.calculados])
        en = palabras([*self.nombres.values(), *self.textos.values(), *self.calculados.values()])
        return es - en

    def formula(self, x):
        return "".join(self.nombres.get(t, t) if NOMBRE.fullmatch(t) else t for t in re.split(r"([A-Za-z_]\w*)", x))


IGUAL = type("Igual", (), {"nombre": lambda s, x: x, "texto": lambda s, x: x, "formula": lambda s, x: x})()


# ───────────── cómo escribe MATLAB un valor (disp) ─────────────

def rejilla(filas, sangria="    ", entre="    "):
    """Filas de casillas, cada columna tan ancha como la mayor, a la izquierda."""
    anchos = [max(len(f[j]) for f in filas) for j in range(len(filas[0]))]
    return "".join(sangria + entre.join(c.ljust(a) for c, a in zip(f, anchos)).rstrip() + "\n" for f in filas) + "\n"


def en_linea(resto, el, t):
    """Lo que va tras «campo: » en una estructura o dentro de {…} en una celda, con los textos cambiados."""
    for v in el.get("v", []) if el["c"] in ("char", "string", "function_handle") else []:
        nuevo = t.formula(v) if el["c"] == "function_handle" else t.texto(v)
        resto = resto.replace(v, nuevo) if v else resto
    m = re.fullmatch(r"(\{?\[\d+×\d+ )([\w.]+)(.*)", resto)
    return m[1] + t.nombre(m[2]) + m[3] if m else resto


def disp(d, t):
    """El texto de un valor, con los nombres y los textos de t. Con IGUAL tiene que salir el de MATLAB."""
    c, x = d["c"], d["texto"]
    if not any(d.get("v", [1])):                                     # un texto vacío
        return x
    if d.get("excepcion"):
        return f"  MException: {t.texto(d['el'][0]['v'][0])}\n  {t.texto(d['el'][1]['v'][0])}\n"
    if c == "char":
        return "".join(t.texto(v) + "\n" for v in d["v"])
    if c == "function_handle":
        return f"    {t.formula(d['v'][0])}\n\n"
    if c == "string" and d["tam"] == [1, 1]:
        return t.texto(d["v"][0]) + "\n"
    if c == "string" and d["v"]:
        f = d["tam"][0]
        return rejilla([[f'"{t.texto(v)}"' for v in d["v"][i::f]] for i in range(f)])
    if c == "table":
        return tabla(d, t)
    if c == "cell" and d["el"]:
        f = d["tam"][0]
        filas = [re.findall(r"\{.*?\}(?=\s|$)", l) for l in x.strip("\n").split("\n")]
        if len(filas) != f or any(len(r) * f != len(d["el"]) for r in filas):
            raise ValueError("no sé leer esta celda: " + x)
        nuevas = [["{" + en_linea(r[j][1:-1].rstrip(), d["el"][i + j * f], t) + "}" for j in range(len(r))] for i, r in enumerate(filas)]
        anchos = [max(len(r[j]) for r in nuevas) for j in range(len(nuevas[0]))]
        return "".join("    " + "    ".join(z[:-1].ljust(a - 1) + "}" for z, a in zip(r, anchos)) + "\n" for r in nuevas) + "\n"
    if (c == "struct" or d.get("objeto")) and not d.get("borrado") and not d.get("mapa") and not d.get("grafico") and d.get("campos"):
        if c == "struct" and d["tam"] != [1, 1]:                      # un vector de estructuras: solo los nombres de los campos
            cab, campos = x.split(":\n\n")
            return cab + ":\n\n" + "".join(f"    {t.nombre(k.strip())}\n" for k in campos.strip("\n").split("\n")) + "\n"
        cab, cuerpo = "", x
        if d.get("objeto"):
            cab, cuerpo = x.split(":\n\n", 1)
            m = re.fullmatch(r"  (\w+)( with properties)", cab)
            cab = f"  {t.nombre(m[1])}{m[2]}:\n\n"
        lineas = [l.split(": ", 1) for l in cuerpo.strip("\n").split("\n")]
        if [k.strip() for k, _ in lineas] != d["campos"]:
            raise ValueError("no sé leer esta estructura: " + x)
        nombres = [t.nombre(k) for k in d["campos"]]
        ancho = max(map(len, nombres)) + 4
        return cab + "".join(f"{n.rjust(ancho)}: {en_linea(r, e, t)}\n" for n, (_, r), e in zip(nombres, lineas, d["el"])) + "\n"
    if d.get("borrado"):
        return re.sub(r"(deleted )(\w+)", lambda m: m[1] + t.nombre(m[2]), x)
    return x


def tabla(d, t):
    """Una tabla: cada columna, tan ancha como lo mayor que tiene; el título y el bloque de los datos, centrados."""
    lineas = d["texto"].rstrip("\n").split("\n")
    raya = re.sub(r"</?strong>", "", lineas[1])
    tramos = [m.span() for m in re.finditer(r"_+", raya)]
    datos = [l.ljust(len(raya)) for l in lineas[3:]]
    columnas = []
    for (a, b), col, el in zip(tramos, d["cols"], d["el"]):
        casillas = [l[a:b] for l in datos]
        izq = min(len(z) - len(z.lstrip()) for z in casillas)
        der = min(len(z) - len(z.rstrip()) for z in casillas)
        casillas = [z[izq:len(z) - der] for z in casillas]
        if el["c"] == "string":
            casillas = [f'"{t.texto(v)}"' for v in el["v"]]
        elif el["c"] == "cell":
            textos = ["'" + t.texto(e["v"][0]) + "'" for e in el["el"]]
            casillas = ["{" + z.ljust(max(map(len, textos))) + "}" for z in textos]
        elif el["c"] == "logical":                                   # true y false van en un hueco de 5, aunque no haya ningún false
            casillas = ["true" if v == "1" else "false" for v in el["v"]]
        ancho = max(map(len, casillas)) if el["c"] != "logical" else 5
        casillas = [z.ljust(ancho) for z in casillas]
        nombre = t.nombre(col) if not (m := re.fullmatch(r"(mean|sum|max|min)_(\w+)", col)) else m[1] + "_" + t.nombre(m[2])
        columnas.append((nombre, casillas, max(len(nombre), ancho), ancho))
    if len(columnas[-1][0]) < columnas[-1][2]:
        raise ValueError("la última columna tiene un título más estrecho que sus datos: no se ha visto cómo lo escribe MATLAB")
    titulo = "    ".join(" " * ((a - len(n)) // 2) + f"<strong>{n}</strong>" + " " * (a - len(n) - (a - len(n)) // 2) for n, _, a, _ in columnas)
    rayas = "    ".join(f"<strong>{'_' * a}</strong>" for _, _, a, _ in columnas)
    filas = ["    ".join(" " * ((a - w) // 2) + z[i] + " " * (a - w - (a - w) // 2) for _, z, a, w in columnas) for i in range(len(datos))]
    return "    " + titulo + "\n    " + rayas + "\n\n" + "".join("    " + f + "\n" for f in filas) + "\n"


# ───────────── un valor, un paso, una traza ─────────────

def valor(d, t, cambios):
    """Un valor descrito por describe__.m, con los nombres y los textos en inglés."""
    r = dict(d)
    if "texto" in d and disp(d, IGUAL) != d["texto"]:
        raise SystemExit(f"{t.es}: las reglas no reproducen lo que escribe MATLAB:\n{d['texto']!r}\n{disp(d, IGUAL)!r}")
    r["c"] = t.nombre(d["c"])
    if d["c"] in ("char", "string"):
        r["v"] = [t.texto(v) for v in d["v"]]
        if d["c"] == "char" and r["v"] != d["v"]:
            if len({len(v) for v in r["v"]}) != 1:
                raise SystemExit(f"{t.en}: filas de distinto largo: {r['v']}")
            r["tam"] = [d["tam"][0], len(r["v"][0])]
    elif d["c"] == "function_handle":
        r["v"] = [t.formula(v) for v in d["v"]]
    for k in ("campos", "cols"):
        if k in d:
            r[k] = [m[1] + "_" + t.nombre(m[2]) if k == "cols" and (m := re.fullmatch(r"(mean|sum|max|min)_(\w+)", x)) else t.nombre(x) for x in d[k]]
    if "el" in d:
        r["el"] = [valor(e, t, cambios) for e in d["el"]]
    if "mismo" in d:
        r["mismo"] = t.nombre(d["mismo"])
    if "texto" in d:
        r["texto"] = disp(d, t)
        if r["texto"] != d["texto"]:
            cambios[d["texto"]] = r["texto"]
            if d["c"] == "char" or d["c"] == "string" and d["tam"] == [1, 1]:
                q = "'" if d["c"] == "char" else '"'
                for v, w in zip(d["v"], r["v"]):
                    cambios[q + v + q] = q + w + q
    return r


def who(nombres):
    """El orden de who: el de los códigos de las letras."""
    return sorted(nombres)


class Ambito:
    """El orden en que se enseñan las variables: el de aparición; las que aparecen en un mismo paso, en el orden de who."""

    def __init__(self, t, primero=()):
        self.t, self.es, self.en = t, list(primero), [t.nombre(x) for x in primero]

    def orden(self, orden_es):
        nuevas = [x for x in who(orden_es) if x not in self.es]
        self.es += nuevas
        if [x for x in self.es if x in orden_es] != orden_es:
            raise SystemExit(f"{self.t.es}: no sé de dónde sale el orden {orden_es}")
        self.en += who(self.t.nombre(x) for x in nuevas)
        dentro = {self.t.nombre(x) for x in orden_es}
        return [x for x in self.en if x in dentro]


# las claves de la traza y los tipos de paso están en español en los dos idiomas: las lee el visualizador
CLAVES = {"tipo", "inicio", "linea", "estado", "orden", "salida", "texto", "tam", "campos", "cols", "el", "vc", "mas", "objeto", "mismo", "hid", "handle", "filas",
          "marcos", "nombre", "desde", "vars", "nargout", "valor", "cumple", "condicion", "llamada", "devuelve", "captura", "error", "salidas", "figura",
          "codigo", "pasos", "motor", "en", "id", "borrado", "mapa", "grafico", "excepcion"}


def traza(d, t, figuras, lista):
    r = {"codigo": t.codigo, "motor": d["motor"], "pasos": []}
    general, marcos, antes_es, antes_en = Ambito(t), [], "", ""
    cabeceras = {}
    for l in d["codigo"].split("\n"):
        if m := re.match(r"\s*function\s+(?:.*?=\s*)?(\w+)\s*(?:\((.*?)\))?", l):
            cabeceras[m[1]] = re.findall(r"\w+", m[2] or "")
    for i, p in enumerate(d["pasos"]):
        q, cambios = dict(p), {}
        q["orden"] = general.orden(p["orden"]) if p["orden"] else []
        inverso = {t.nombre(x): x for x in p["orden"]}
        q["estado"] = {x: valor(p["estado"][inverso[x]], t, cambios) for x in q["orden"]}
        if "marcos" in p:
            q["marcos"] = []
            del marcos[len(p["marcos"]):]
            for j, m in enumerate(p["marcos"]):
                if j >= len(marcos) or p["tipo"] == "llamada" and j == len(p["marcos"]) - 1:
                    del marcos[j:]
                    marcos.append(Ambito(t, cabeceras[m["nombre"]]))
                o = marcos[j].orden(m["orden"]) if m["orden"] else []
                inv = {t.nombre(x): x for x in m["orden"]}
                q["marcos"].append({**m, "nombre": t.nombre(m["nombre"]), "vars": {x: valor(m["vars"][inv[x]], t, cambios) for x in o}, "orden": o})
        else:
            marcos.clear()
        for k in ("salidas",):
            if k in p:
                q[k] = [t.nombre(x) for x in p[k]]
        if p.get("en"):
            q["en"] = t.nombre(p["en"])
        for k in ("error", "id"):
            if k in p:
                q[k] = t.mensaje(p[k])
        # la consola: lo que añade este paso
        if not p["salida"].startswith(antes_es):
            raise SystemExit(f"{t.es}: la consola del paso {i} no sigue a la anterior")
        es = p["salida"][len(antes_es):]
        en = consola(es, t, cambios)
        if lista and es != en:
            linea = t.codigo.split("\n")[p["linea"] - 1] if p["linea"] else ""
            print(f"── {t.en} · {linea.strip()}\n{es.strip(chr(10))}\n   ⟹\n{en.strip(chr(10))}")
        antes_es, antes_en = p["salida"], antes_en + en
        q["salida"] = antes_en
        if "figura" in p:
            q["figura"] = t.en + p["figura"][len(t.es):]
            figuras[q["figura"]] = p["figura"]
        r["pasos"].append(q)
    # que no quede ninguna palabra del programa en español
    entero, malas = json.dumps({**r, "motor": ""}, ensure_ascii=False), t.restos()
    quedan = sorted({w for w in re.findall(r"[^\W\d_]{2,}", re.sub(r"\\n", " ", entero)) if w in malas} - CLAVES)
    if quedan:
        donde = re.search(r"(?<![^\W\d_])" + quedan[0] + r"(?![^\W\d_])", entero[entero.index('"pasos"'):])
        raise SystemExit(f"{t.en}: quedan palabras en español en la traza: {', '.join(quedan)}: …{entero[entero.index(chr(34) + 'pasos'):][max(0, donde.start() - 80):donde.end() + 40] if donde else 'en el código'}…")
    if falta := set(t.calculados) - t.usados:
        raise SystemExit(f"en/textos/programas.txt [{t.en}]: ya no hace falta: {', '.join(sorted(falta))}")
    return r


def consola(es, t, cambios):
    """Lo que un paso escribe en la ventana de comandos."""
    if not es.strip():
        return es
    trozos, hechos = [es], {}
    def cambia(viejo, nuevo):
        nonlocal trozos
        k = f"\x00{len(hechos)}\x01"
        hechos[k] = nuevo
        trozos = [x.replace(viejo, k) for x in trozos]
    for viejo in sorted(cambios, key=len, reverse=True):              # los valores, del texto más largo al más corto
        if len(viejo.strip()) > 1:
            cambia(viejo, cambios[viejo])
    x = trozos[0]
    x = re.sub(r"(?m)^(\w+)( ?= ?)$", lambda m: t.nombre(m[1]) + m[2], x)
    # una línea entera escrita con disp o fprintf
    lineas = []
    for l in x.split("\n"):
        lineas.append(t.texto(l) if l.strip() else l)
    x = "\n".join(lineas)
    while "\x00" in x:
        x = re.sub(r"\x00\d+\x01", lambda m: hechos[m.group()], x)
    return x


def genera(destino, lista=False):
    destino = pathlib.Path(destino)
    calc = tablas()
    (destino / "trazas").mkdir(parents=True, exist_ok=True)
    (destino / "figuras").mkdir(exist_ok=True)
    pares, clases = programas.parejas()
    nombres = {b for _, b, *_ in pares}
    if raros := set(calc) - nombres:
        raise SystemExit("en/textos/programas.txt: no hay ningún programa " + ", ".join(sorted(raros)))
    figuras = {}
    for es, en, codigo_es, _, codigo_en, _ in pares:
        d = json.loads((RAIZ / "datos" / "trazas" / f"{es}.json").read_text(encoding="utf-8"))
        if d["codigo"].rstrip("\n") != codigo_es:
            raise SystemExit(f"{es}: lo grabado no es el programa del capítulo")
        t = Programa(es, en, codigo_es, codigo_en, calc.get(en, {}), clases)
        r = traza(d, t, figuras, lista)
        (destino / "trazas" / f"{en}.json").write_text(json.dumps(r, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    propias = EN / "datos" / "figuras"                                # las que llevan palabras: ver figuras.py
    origen = json.loads((propias / "origen.json").read_text(encoding="utf-8")) if (propias / "origen.json").exists() else {}
    for f, vieja in figuras.items():
        if (propias / f).exists():
            import hashlib
            if origen.get(f, {}).get("sha256") != hashlib.sha256((RAIZ / "datos" / "figuras" / vieja).read_bytes()).hexdigest():
                raise SystemExit(f"la figura {vieja} ha cambiado: hay que volver a pasar en/figuras.py")
            shutil.copy(propias / f, destino / "figuras" / f)
        else:
            shutil.copy(RAIZ / "datos" / "figuras" / vieja, destino / "figuras" / f)
    print(f"{len(pares)} trazas y {len(figuras)} figuras ({sum((propias / f).exists() for f in figuras)} con las palabras en inglés)")
    return figuras


if __name__ == "__main__":
    import tempfile
    lista = "--lista" in sys.argv
    resto = [a for a in sys.argv[1:] if not a.startswith("--")]
    genera(resto[0] if resto else tempfile.mkdtemp(), lista)
