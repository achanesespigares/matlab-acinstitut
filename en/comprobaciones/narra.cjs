// narra.cjs · recorre cada visualizador paso a paso, en los dos idiomas, y guarda todo lo que se lee en él.
//
//   node en/comprobaciones/narra.cjs SALIDA.txt [FRASES.txt]
//
// Lee en/_obra (hay que haber pasado antes en/construye.py). Avisa de lo que parece español y de un «undefined» en pantalla, y compara con
// el español: los mismos pasos, las mismas casillas pintadas y los mismos botones. SALIDA.txt lleva todo; FRASES.txt, cada frase de la
// narración una sola vez, con los nombres y los números tapados, para leerlas sin repetir.
const { chromium } = require("playwright");
const fs = require("fs"), path = require("path"), http = require("http");
const EN = path.resolve(__dirname, ".."), RAIZ = path.dirname(EN), OBRA = path.join(EN, "_obra");
const [salida, frases] = process.argv.slice(2);
const RAROS = /[áéíóúñÁÉÍÓÚÑ¿¡«»]/, PALABRAS = /\b(el|la|los|las|del|una|unos|que|para|con|por|está|esta|este|sin|más|como|cuando|línea|fila|columna|paso|pasos|siguiente|vacío|vale|valía|casilla|casillas|vuelta|se|su|sus|también|un)\b/;
const DEJADO = [/Lucía|aícuL|lucía|\bí\b|(?<=\| )í(?= \|)/g, /\bsin\(/g];
// los textos que miden otra cosa que en español (notable → good, sábado → Saturday, Cuenta → Account…): cambian el número de letras y de casillas
const LARGOS = ["04-deciding-and-repeating-1", "04-deciding-and-repeating-6", "05-scripts-and-functions-4", "08-cells-and-structures-3", "09-tables-1", "10-classes-1"];
const NUM = s => s.replace(/\d+(\.\d+)?(e[-+]?\d+)?/g, "#");
(async () => {
  const srv = http.createServer((q, r) => {
    const u = decodeURIComponent(q.url.split("?")[0]), f = u.startsWith("/es/") ? path.join(RAIZ, u.slice(4)) : path.join(OBRA, u.slice(4));
    fs.readFile(f, (e, b) => { r.writeHead(e ? 404 : 200, { "Content-Type": f.endsWith("mjs") ? "text/javascript" : f.endsWith("json") ? "application/json" : f.endsWith("png") ? "image/png" : "text/html" }); r.end(e ? "" : b); });
  }).listen(0);
  const base = "http://127.0.0.1:" + srv.address().port;
  const nav = await chromium.launch(), pag = await nav.newPage();
  await pag.goto(base + "/en/index.md").catch(() => {});
  const lee = carpeta => fs.readdirSync(carpeta).filter(f => /^\d\d/.test(f)).sort().flatMap(cap =>
    [...fs.readFileSync(path.join(carpeta, cap), "utf8").matchAll(/```\{anywidget\} \.\.\/widgets\/traza-m\.mjs\n(.*?)\n\s*```/gs)].map(m => JSON.parse(m[1])));
  const ES = lee(path.join(RAIZ, "capitulos")), IN = lee(path.join(EN, "chapters"));
  const recorre = (raiz, d) => pag.evaluate(async ([base, d]) => {
    const { default: w } = await import(base + "/widgets/traza-m.mjs");
    const el = document.createElement("div"); document.body.innerHTML = ""; document.body.appendChild(el);
    const datos = { config: d.config, archivo: d.archivo };
    await w.render({ model: { get: k => datos[k] }, el });
    if (!el.querySelector(".tz-sig")) return { error: el.textContent };
    const q = s => el.querySelector(s), pasos = [];
    const foto = () => pasos.push({ cuenta: q(".tz-cuenta").textContent, narr: q(".tz-narr").innerText, mem: q(".tz-mem").innerText.replace(/\s*\n\s*/g, " | "), con: q(".tz-consola").textContent,
      fig: q(".tz-fig").hidden ? "" : q(".tz-fig-sub").textContent + " " + (q(".tz-img").hidden ? q(".tz-fig-vacia").textContent : "[imagen]"), tabla: q(".tz-tabla-bloque").innerText.replace(/\s*\n\s*/g, " | "),
      forma: ["cambia", "hecha", "espera", "error", "cas", "caja", "ficha", "marco", "escalar", "mismo", "comparte", "activo"].map(c => el.querySelectorAll("." + c).length).join(",") + "," + el.querySelectorAll("td").length + "," + el.querySelectorAll("button:disabled").length,
      atr: [...el.querySelectorAll("[title],[aria-label],[alt]")].flatMap(x => ["title", "aria-label", "alt"].map(a => x.getAttribute(a) || "")).filter(Boolean).join(" · ") });
    foto();
    while (!q(".tz-sig").disabled) { q(".tz-sig").click(); foto(); }
    return { cab: q(".tz-cab").innerText + " · " + q(".tz-idea").textContent + " · " + q(".tz-teclas").textContent + " · " + q(".tz-mandos").innerText, pasos };
  }, [base + raiz, d]);
  let todo = "", mal = 0, n = 0; const vistos = [], unicas = new Map();
  for (let i = 0; i < IN.length; i++) {
    const a = await recorre("/es", ES[i]), b = await recorre("/en", IN[i]), nombre = IN[i].archivo.replace(/^.*\/|\.json$/g, "");
    const aviso = t => { mal++; if (vistos.length < 80) vistos.push(nombre + ": " + t.slice(0, 420)); };
    if (b.error || a.error) { aviso("no se dibuja: " + (b.error || a.error)); continue; }
    if (a.pasos.length !== b.pasos.length) aviso(`${a.pasos.length} pasos en español y ${b.pasos.length} en inglés`);
    todo += `\n════ ${nombre}\n${b.cab}\n`;
    b.pasos.forEach((p, k) => {
      n++;
      todo += `▸ ${p.cuenta} · ${p.narr}\n   mem: ${p.mem}\n` + (p.fig ? `   fig: ${p.fig}\n` : "");
      if (!LARGOS.includes(nombre) && a.pasos[k] && a.pasos[k].forma !== p.forma) aviso(`paso ${k}: no se pinta lo mismo que en español: ${a.pasos[k].forma} / ${p.forma}`);
      const [na, nb] = [a.pasos[k].narr, p.narr].map(s => (s.match(/\d+(\.\d+)?/g) || []).sort().join(" "));
      if (!LARGOS.includes(nombre) && na !== nb) aviso(`paso ${k}: no dice los mismos números: ${na} / ${nb}: ${p.narr}`);
      for (const [que, s0] of [["narración", p.narr], ["memoria", p.mem], ["consola", p.con], ["figura", p.fig], ["tabla", p.tabla], ["etiquetas", p.atr]]) {
        let s = s0; for (const r of DEJADO) s = s.replace(r, " ");
        if (/undefined|NaN(?! is)|\[object/.test(s) && !/undefined|NaN/.test(a.pasos[k][{ narración: "narr", memoria: "mem", consola: "con", figura: "fig", tabla: "tabla", etiquetas: "atr" }[que]])) aviso(`paso ${k}, ${que}: ${s0}`);
        if (RAROS.test(s) || PALABRAS.test(s)) aviso(`paso ${k}, ${que}: ${s0}`);
      }
      for (const f of p.narr.split(/(?<=[.:]) (?=[A-Z])/)) { const c = NUM(f); if (!unicas.has(c)) unicas.set(c, nombre + "·" + k + ": " + f); }
    });
    todo += "   consola: " + b.pasos[b.pasos.length - 1].con.replace(/\n/g, "\n            ") + "\n";
  }
  fs.writeFileSync(salida, todo);
  if (frases) fs.writeFileSync(frases, [...unicas.values()].join("\n") + "\n");
  vistos.forEach(v => console.log("✗", v));
  console.log(`${IN.length} visualizadores, ${n} pasos, ${unicas.size} frases distintas, ${mal} cosas que mirar`);
  await nav.close(); srv.close();
  process.exitCode = mal ? 1 : 0;
})();
