"""matlab.py · lee programas de MATLAB: los parte en piezas (nombres, textos, números, signos, comentarios).

Lo usan graba.py y las comprobaciones para poner al lado un programa en español y el mismo en inglés.
"""
import re

PALABRAS = {"if", "elseif", "else", "end", "for", "while", "function", "return", "break", "continue", "switch", "case", "otherwise",
            "try", "catch", "classdef", "properties", "methods", "arguments", "parfor", "global", "persistent", "import", "events", "enumeration"}
NUMERO = re.compile(r"0[xX][0-9a-fA-F]+(?:[us]\d+)?|0[bB][01]+(?:[us]\d+)?|(?:\d+\.?\d*|\.\d+)(?:[eEdD][-+]?\d+)?[ij]?(?![A-Za-z_0-9])")
NOMBRE = re.compile(r"[A-Za-z_]\w*")
SIGNO = re.compile(r"\.\.\.|\.\*|\./|\.\\|\.\^|\.'|==|~=|<=|>=|&&|\|\||[-+*/\\^=<>&|~,;:()\[\]{}@.!?#$]")


def piezas(codigo):
    """[(clase, texto, línea, columna)]; clase: n nombre, p palabra del lenguaje, c texto '…', s texto "…", d número, o signo, k comentario, l salto."""
    salida = []
    for n, linea in enumerate(codigo.split("\n"), 1):
        i, pila = 0, []
        while i < len(linea):
            c = linea[i]
            if c in " \t":
                i += 1
                continue
            previo = salida[-1] if salida and salida[-1][2] == n else None
            pegado = i > 0 and linea[i - 1] not in " \t"
            if c == "%":
                salida.append(("k", linea[i:], n, i)); break
            if linea.startswith("...", i):
                salida.append(("o", "...", n, i))
                if linea[i + 3:].strip():
                    salida.append(("k", linea[i + 3:], n, i + 3))
                break
            if c == '"' or c == "'" and not (previo and (previo[0] in "ndcs" or previo[1] in (")", "]", "}", "'", ".'") or previo[0] == "p" and previo[1] == "end")
                                            and (pegado or not (pila and pila[-1] in "[{"))):
                j = i + 1
                while True:
                    if j >= len(linea):
                        raise ValueError(f"línea {n}: texto sin cerrar: {linea}")
                    if linea[j] == c:
                        if linea[j + 1:j + 2] == c:
                            j += 2
                            continue
                        break
                    j += 1
                salida.append(("s" if c == '"' else "c", linea[i:j + 1], n, i)); i = j + 1
                continue
            if c == "'":
                salida.append(("o", "'", n, i)); i += 1
                continue
            if (c.isdigit() or c == "." and linea[i + 1:i + 2].isdigit()) and (m := NUMERO.match(linea, i)):
                salida.append(("d", m[0], n, i)); i = m.end()
                continue
            if m := NOMBRE.match(linea, i):
                punto = previo and previo[1] == "." and pegado
                salida.append(("p" if m[0] in PALABRAS and not punto else "n", m[0], n, i)); i = m.end()
                continue
            m = SIGNO.match(linea, i)
            if not m:
                raise ValueError(f"línea {n}: no sé leer {linea[i:]!r}")
            if m[0] in "([{": pila.append(m[0])
            elif m[0] in ")]}" and pila: pila.pop()
            salida.append(("o", m[0], n, i)); i = m.end()
        salida.append(("l", "\n", n, len(linea)))
    return salida


def interior(t):
    """Lo que vale un literal de texto, sin las comillas y con las dobladas en una."""
    return t[1:-1].replace(t[0] * 2, t[0])
