// traza-m.mjs · Visualizador de trazas de MATLAB (AC Institut · anywidget para MyST / Jupyter Book 2)
// Un programa de MATLAB ejecutándose paso a paso: la línea, las variables del espacio de trabajo con
// su clase y su tamaño (en MATLAB todo es una matriz: un número suelto es 1×1), la consola tal como
// la escribe MATLAB y la tabla de traza. La traza la escribe herramientas/trazar.m en datos/trazas/,
// y la del libro es la de MATLAB R2026b (el flujo matlab.yml la comprueba en cada push).

const ESTILOS = `
.tz{ --acento:#7A1F36; --suave:#F6F0EE; --oscuro:#5A1628; --banda:#6B6B6B; --filete:#9A9A9A; --fila:#D4D4D4;
  --fondo:#F4F4F4; --sub:#333; --tinta:#111; --si:#2D5A48;
  --titulo:"Montserrat","Helvetica Neue",Arial,sans-serif; --texto:"Arimo","Liberation Sans",Arial,sans-serif;
  --mono:"IBM Plex Mono",ui-monospace,Menlo,monospace;
  font:400 15px/1.55 var(--texto); color:var(--tinta); background:#fff; display:flex; flex-direction:column; gap:16px;
  padding:16px; border:1px solid var(--fila); border-radius:10px; margin:1.25rem 0; }
.tz *{ box-sizing:border-box; min-width:0; }
.tz p{ margin:0; }
.tz-cab{ display:flex; justify-content:space-between; align-items:baseline; gap:10px; flex-wrap:wrap; }
.tz-tit{ font:700 18px/1.2 var(--titulo); }
.tz-etq{ font:600 10.5px/1 var(--titulo); letter-spacing:.1em; text-transform:uppercase; color:var(--acento);
  border:1.5px solid var(--acento); border-radius:6px; padding:5px 8px; }
.tz-idea{ border-left:4px solid var(--acento); padding:2px 0 2px 12px; color:var(--sub); }
.tz-escena{ display:grid; grid-template-columns:minmax(0,1fr) minmax(0,1fr); gap:16px; align-items:start; }
.tz-col{ display:flex; flex-direction:column; gap:12px; }
.tz.amplio .tz-escena{ grid-template-columns:minmax(0,1fr); }   /* tuberías y gráficos: una sola columna, más ancha */
.tz-caja{ border:2px solid var(--tinta); background:#fff; }
.tz-barra{ background:var(--acento); color:#fff; padding:6px 12px; font:600 10.5px/1.2 var(--titulo); letter-spacing:.12em;
  text-transform:uppercase; display:flex; justify-content:space-between; gap:2px 8px; flex-wrap:wrap; }
.tz-barra > *{ white-space:nowrap; }
.tz-barra.negro{ background:var(--tinta); }
pre.tz-codigo{ margin:0; font:400 14px/1.85 var(--mono); overflow-x:auto; background:var(--fondo); padding:6px 0; border:0; }
.tz .ln{ display:flex; align-items:center; white-space:pre; padding-right:12px; border-left:4px solid transparent; min-width:max-content; }
.tz .ln > span{ flex:none; min-width:auto; }   /* que el coloreado no se encoja si la línea no cabe: el código se desplaza */
.tz .ln .fl{ width:20px; flex:none; text-align:center; font-size:11px; color:transparent; }
.tz .ln .no{ width:2.4ch; flex:none; text-align:right; color:var(--filete); margin-right:12px; }
.tz .ln.hecha{ border-left-color:var(--acento); background:var(--suave); }
.tz .ln.hecha .fl{ color:var(--acento); }
.tz .ln.error{ background:#F3E3E6; }
.tz .ln.espera{ border-left:4px dashed var(--acento); }
.tz .ln.espera .fl{ color:var(--acento); opacity:.45; }
.tz-ambito{ font:600 10px/1 var(--titulo); letter-spacing:.1em; text-transform:uppercase; color:var(--banda); }
.tz .marco{ border:2px solid var(--filete); border-left:5px solid var(--filete); padding:8px 10px 10px; display:flex; flex-direction:column; gap:10px; background:#fff; }
.tz .marco.activo{ border-color:var(--acento); background:var(--suave); }
.tz .marco-cab{ display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap; font:600 13.5px/1.3 var(--mono); }
.tz .marco-cab .que{ font:600 9.5px/1 var(--titulo); letter-spacing:.08em; text-transform:uppercase; color:var(--banda); }
.tz .marco.activo .marco-cab .que{ color:var(--acento); }
.tz .marco-padre{ font:500 12px/1.35 var(--texto); color:var(--banda); margin-top:-4px; }
.tz .marco-padre b{ font:600 12px/1.35 var(--mono); color:var(--tinta); }
.tz .cierre{ border:1.5px dashed var(--filete); padding:6px 8px 8px; display:flex; flex-direction:column; gap:8px; }
.tz .cierre .que{ font:600 9.5px/1.3 var(--titulo); letter-spacing:.08em; text-transform:uppercase; color:var(--banda); }
.tz .arbol{ background:var(--fondo); padding:8px 12px; font:500 14px/1.55 var(--mono); overflow-x:auto; }
.tz .arama{ white-space:pre; color:var(--banda); }
.tz .arbol .af{ color:var(--acento); font-weight:700; }
.tz .arbol .as{ color:var(--tinta); font-weight:600; }
.tz .arbol .ac{ color:#2D5A48; }
.tz .arbol .anom{ color:var(--banda); font-style:italic; }
.tz span.tipo.clase{ background:var(--acento); color:#fff; border-color:var(--acento); text-transform:none; letter-spacing:0; font-family:var(--mono); }
.tz .cierre .que b{ font:600 11.5px/1.3 var(--mono); letter-spacing:0; text-transform:none; color:var(--tinta); }
.tz .otro .ent{ display:block; margin-top:4px; font:italic 500 12px/1.3 var(--texto); color:var(--banda); }
.tz .devuelve{ align-self:flex-start; font:600 13.5px/1 var(--mono); color:#fff; background:var(--acento); border-radius:5px; padding:6px 9px; }
.tz .kw{ color:var(--acento); font-weight:600; } .tz .str{ color:#4A5A2A; } .tz .num{ color:#1E4A6B; } .tz .com{ color:var(--filete); font-style:italic; }
.tz-narr{ min-height:4.4em; padding:10px 12px; background:var(--suave); border-left:4px solid var(--acento); }
.tz-narr code,.tz-cond code{ font:500 13px/1 var(--mono); background:#fff; padding:2px 5px; border-radius:4px; }
.tz-mandos{ display:flex; gap:8px; flex-wrap:wrap; align-items:center; }
.tz-mandos button{ font:600 14px/1 var(--titulo); min-height:40px; padding:0 14px; border:2px solid var(--tinta); background:#fff; color:var(--tinta); border-radius:6px; cursor:pointer; }
.tz-mandos button.pri{ background:var(--acento); border-color:var(--acento); color:#fff; }
.tz-mandos button:disabled{ opacity:.4; cursor:default; }
.tz-mandos button:focus-visible{ outline:3px solid var(--acento); outline-offset:2px; }
.tz-cuenta{ font:500 12.5px/1 var(--mono); color:var(--banda); margin-left:auto; }
.tz-mem{ padding:12px; display:flex; flex-direction:column; gap:14px; }
.tz-vacio{ font-size:14px; color:var(--banda); font-style:italic; }
.tz .vec{ display:flex; flex-direction:column; gap:4px; }
.tz .vec-cab{ display:flex; gap:8px; align-items:baseline; flex-wrap:wrap; font:600 14px/1.2 var(--mono); }
.tz .vec-cab .tipo{ font:600 9.5px/1 var(--titulo); letter-spacing:.06em; text-transform:uppercase; color:var(--acento); border:1px solid var(--acento); border-radius:3px; padding:2px 4px; }
.tz .vec-cab .lon{ font:400 12px/1 var(--texto); color:var(--banda); }
.tz .vec.cambia .vec-cab .nom{ color:var(--acento); }
.tz .fila-cas{ display:flex; overflow-x:auto; position:relative; padding-bottom:2px; }
.tz .cas{ display:flex; flex-direction:column; align-items:center; gap:4px; flex:none; }
.tz .cas .v{ min-width:44px; height:40px; padding:0 6px; border:2px solid var(--tinta); margin-left:-2px; display:flex; align-items:center;
  justify-content:center; font:600 16px/1 var(--mono); background:#fff; transition:background .25s; }
.tz .cas:first-child .v{ margin-left:0; }
.tz table.dic{ border-collapse:collapse; font:500 14px/1.3 var(--mono); background:#fff; border:2px solid var(--tinta); max-width:100%; }   /* un Dict */
.tz table.dic th{ font:600 9.5px/1 var(--titulo); letter-spacing:.06em; text-transform:uppercase; color:var(--banda); text-align:left; padding:5px 8px; border-bottom:1px solid var(--filete); }
.tz table.dic td{ padding:5px 8px; border-top:1px solid var(--fila); white-space:pre; }
.tz table.dic td.flecha{ color:var(--banda); padding:5px 2px; }
.tz table.dic td:last-child{ white-space:pre-wrap; overflow-wrap:anywhere; }      /* un valor largo (un vector de versiones) parte la línea en el móvil */
.tz table.dic tr.nueva td, .tz table.dic tr.cambia td{ background:var(--suave); }
.tz table.dic tr.nueva td:first-child, .tz table.dic tr.cambia td:last-child{ color:var(--acento); font-weight:700; }
.tz .fila-letras{ display:flex; flex-wrap:wrap; row-gap:8px; }   /* un texto: sus letras, con el índice (de byte) de cada una */
.tz .letra{ display:flex; flex-direction:column; gap:4px; flex:none; }
.tz .letra .v{ height:40px; border:2px solid var(--tinta); margin-left:-2px; display:flex; align-items:center; justify-content:center;
  font:600 16px/1 var(--mono); background:#fff; transition:background .25s; }
.tz .letra:first-child .v{ margin-left:0; }
.tz .letra.multi .v{ color:var(--acento); }
.tz .letra.cambia .v{ background:var(--suave); border-color:var(--acento); }
.tz .letra .esp{ color:var(--filete); font-weight:500; }
.tz .letra .idx{ display:flex; justify-content:space-around; font:500 11.5px/1 var(--mono); color:var(--banda); }
.tz .letra .idx .no{ color:var(--filete); text-decoration:line-through; }
.tz .letra .bytes{ font:600 9px/1 var(--titulo); letter-spacing:.05em; text-transform:uppercase; color:var(--acento); text-align:center; }
.tz .codigo{ margin-left:8px; font:500 12px/1 var(--mono); color:var(--banda); }
.tz .fila-cas.bool{ flex-wrap:wrap; row-gap:6px; overflow-x:visible; }   /* una máscara se ve entera: sus true, en color */
.tz .fila-cas.bool .cas .v{ min-width:0; padding:0 6px; font-size:13.5px; }
.tz .fila-cas.bool .cas.si .v{ color:var(--acento); font-weight:700; }
.tz .fila-cas.bool .cas.no .v{ color:var(--filete); font-weight:500; }
.tz .cas .idx{ font:500 11.5px/1 var(--mono); color:var(--banda); }
.tz .cas .v{ position:relative; white-space:pre; }
.tz .cas.mas .v{ border-style:dashed; color:var(--banda); font:italic 500 13px/1 var(--mono); padding:0 10px; margin-left:6px; }
.tz .cas.mas::after{ content:""; height:11.5px; }
.tz .fila-vert{ display:flex; flex-direction:column; border:2px solid var(--tinta); overflow-x:auto; }
.tz .cas-v{ display:flex; gap:10px; align-items:baseline; padding:6px 8px; border-top:1px solid var(--filete); background:#fff; }
.tz .cas-v:first-child{ border-top:0; }
.tz .cas-v .idx{ font:500 11.5px/1 var(--mono); color:var(--banda); flex:none; min-width:2.6em; }
.tz .cas-v .v{ font:600 13.5px/1.35 var(--mono); white-space:pre-wrap; word-break:break-all; }
.tz .cas-v.cambia{ background:var(--suave); }   /* los espacios de un texto se ven, como en R */
.tz .cas .cod{ position:absolute; top:2px; left:3px; font:600 9.5px/1 var(--mono); color:var(--acento); }
.tz .cas.na .v{ color:var(--banda); font-style:italic; }
.tz .niveles{ display:flex; flex-wrap:wrap; align-items:center; gap:4px 6px; font:500 12.5px/1.2 var(--mono); color:var(--sub); margin-top:2px; }
.tz .niveles .que{ font:600 9.5px/1 var(--titulo); letter-spacing:.08em; text-transform:uppercase; color:var(--banda); }
.tz .niveles .nv{ border:1.5px solid var(--acento); border-radius:4px; padding:3px 6px; background:#fff; }
.tz .niveles .nv b{ color:var(--acento); margin-right:4px; }
.tz .niveles .menor{ color:var(--acento); font-weight:700; }
.tz .lista{ display:flex; flex-direction:column; gap:8px; border-left:3px solid var(--tinta); padding:2px 0 2px 10px; }
.tz .elem{ display:flex; flex-direction:column; gap:4px; }
.tz .elem-cab{ display:flex; gap:8px; align-items:baseline; flex-wrap:wrap; font:600 13.5px/1.2 var(--mono); }
.tz .elem-cab .tipo{ font:600 9.5px/1 var(--titulo); letter-spacing:.06em; text-transform:uppercase; color:var(--acento); border:1px solid var(--acento); border-radius:3px; padding:2px 4px; }
.tz .elem-cab .lon{ font:400 12px/1 var(--texto); color:var(--banda); }
.tz .elem.cambia > .elem-cab .nom{ color:var(--acento); }
.tz .elem .lista{ border-left-color:var(--filete); }
.tz .rejilla{ overflow-x:auto; padding-bottom:2px; }
.tz table.tdf{ border-collapse:collapse; font:500 12.5px/1.25 var(--mono); background:#fff; border:2px solid var(--tinta); }   /* un DataFrame */
.tz table.tdf th{ font:600 12px/1.2 var(--mono); text-align:left; padding:5px 7px 1px; color:var(--tinta); white-space:nowrap; }
.tz table.tdf th.tipo{ font:500 9.5px/1.2 var(--titulo); letter-spacing:.04em; color:var(--banda); padding:0 7px 5px; border-bottom:2px solid var(--tinta); }
.tz table.tdf th.fila{ color:var(--banda); font-weight:500; text-align:right; padding:4px 7px; border-right:1px solid var(--filete); }
.tz table.tdf td{ padding:3px 7px; border-top:1px solid var(--fila); white-space:pre; }
.tz table.tdf td.num{ text-align:right; }
.tz table.tdf td.cambia, .tz table.tdf .nueva{ background:var(--suave); }
.tz table.tdf td.cambia{ color:var(--acento); font-weight:700; }
.tz table.mat{ border-collapse:collapse; font:600 15px/1 var(--mono); }
.tz table.mat td{ border:2px solid var(--tinta); min-width:46px; height:36px; padding:0 7px; text-align:center; background:#fff; transition:background .25s; }
.tz table.mat th{ font:500 11.5px/1 var(--mono); color:var(--banda); padding:3px 6px; white-space:nowrap; }
.tz table.mat thead th{ text-align:center; }
.tz table.mat tbody th{ text-align:right; }
.tz table.mat td.cambia{ background:var(--suave); border-color:var(--acento); }
.tz table.mat td.foco{ outline:3px solid var(--acento); outline-offset:-3px; background:var(--suave); }
.tz table.mat th.foco{ color:var(--acento); font-weight:700; }
.tz table.df{ border-collapse:collapse; font:500 13.5px/1.2 var(--mono); }
.tz table.df th, .tz table.df td{ border-bottom:1px solid var(--filete); padding:6px 7px; text-align:left; white-space:nowrap; }
.tz table.df thead th{ border-bottom:2px solid var(--tinta); vertical-align:bottom; font-weight:700; }
.tz table.df thead th .tipo{ display:block; margin-top:3px; font:600 9px/1 var(--titulo); letter-spacing:.06em; text-transform:uppercase; color:var(--acento); }
.tz table.df tbody th{ color:var(--banda); font-weight:500; font-size:12px; text-align:right; }
.tz table.df td.dcha{ text-align:right; }
.tz table.df td.na{ color:var(--banda); font-style:italic; }
.tz table.df .nueva{ background:var(--suave); }
.tz table.df td.cambia{ background:var(--suave); color:var(--acento); font-weight:700; }
.tz table.df tr.foco th, .tz table.df tr.foco td{ background:var(--suave); }
.tz table.df tr.foco th{ color:var(--acento); font-weight:700; box-shadow:inset 4px 0 0 var(--acento); }
.tz .grupos{ font:600 10px/1 var(--titulo); letter-spacing:.06em; text-transform:uppercase; color:#fff; background:var(--acento); border-radius:3px; padding:3px 6px; }
.tz .tuberia{ border:2px solid var(--tinta); background:#fff; padding:10px; display:flex; flex-direction:column; gap:8px; }
.tz .tub-cab{ font:600 10px/1 var(--titulo); letter-spacing:.1em; text-transform:uppercase; color:var(--banda); }
.tz .tub-etapas{ display:flex; flex-wrap:wrap; align-items:center; gap:4px 6px; font:500 12.5px/1.3 var(--mono); }
.tz .tub-etapas .et{ border:1.5px solid var(--filete); border-radius:5px; padding:4px 7px; background:var(--fondo); color:var(--sub); }
.tz .tub-etapas .et.hecha{ border-color:var(--tinta); color:var(--tinta); background:#fff; }
.tz .tub-etapas .et.ahora{ border-color:var(--acento); background:var(--suave); color:var(--acento); font-weight:700; }
.tz .tub-etapas .flecha-t{ color:var(--banda); font-weight:700; }
.tz .tub-sale{ font:600 10px/1 var(--titulo); letter-spacing:.08em; text-transform:uppercase; color:var(--acento); margin-top:2px; }
.tz .grafico{ border:2px solid var(--tinta); background:#fff; padding:6px; }
.tz .grafico img{ display:block; width:100%; height:auto; }
.tz table.df tr.mas td{ color:var(--banda); font-style:italic; text-align:left; border-bottom:0; }
.tz .capa{ font:600 11.5px/1 var(--mono); color:var(--banda); margin:6px 0 3px; }
.tz .cas.cambia .v{ background:var(--suave); border-color:var(--acento); position:relative; z-index:1; }
.tz .cas.foco .v{ border:3px solid var(--acento); background:var(--suave); position:relative; z-index:2; }
.tz .cas.foco .idx{ color:var(--acento); font-weight:600; }
.tz .grande .cas .v{ min-width:54px; height:52px; font-size:19px; }
.tz .grande{ padding-top:34px; }
.tz .grande.largo .cas .v{ min-width:40px; font-size:14px; padding:0 3px; }
.tz .puntero{ position:absolute; top:0; display:flex; flex-direction:column; align-items:center; gap:2px; transition:left .35s ease; pointer-events:none; transform:translateX(-50%); }
.tz .puntero .et{ font:600 12.5px/1 var(--mono); color:#fff; background:var(--acento); padding:4px 7px; border-radius:4px; white-space:nowrap; }
.tz .puntero .flecha{ width:0; height:0; border-left:6px solid transparent; border-right:6px solid transparent; border-top:8px solid var(--acento); }
.tz .otro{ font:500 13.5px/1.4 var(--mono); white-space:pre-wrap; background:var(--fondo); padding:6px 8px; }
.tz .ex{ display:flex; flex-direction:column; gap:6px; }      /* una expresión (Expr): su texto y su árbol */
.tz .ex-r{ font:600 13.5px/1.35 var(--mono); white-space:pre-wrap; overflow-wrap:anywhere; background:var(--fondo); padding:5px 8px; }
.tz .arbol{ overflow-x:auto; padding:2px 2px 4px; }
.tz .arbol ul{ display:flex; justify-content:center; margin:0; padding:14px 0 0; position:relative; }
.tz .arbol > ul{ padding-top:0; justify-content:flex-start; }
.tz .arbol li{ list-style:none; position:relative; padding:14px 3px 0; display:flex; flex-direction:column; align-items:center; }
.tz .arbol > ul > li{ padding-top:0; }
.tz .arbol li::before, .tz .arbol li::after{ content:""; position:absolute; top:0; right:50%; width:50%; height:14px; border-top:1.5px solid var(--banda); }
.tz .arbol li::after{ right:auto; left:50%; border-left:1.5px solid var(--banda); }
.tz .arbol li:first-child::before, .tz .arbol li:last-child::after{ border:0 none; }
.tz .arbol li:last-child::before{ border-right:1.5px solid var(--banda); border-radius:0 6px 0 0; }
.tz .arbol li:first-child::after{ border-radius:6px 0 0 0; }
.tz .arbol li:only-child::before{ border-top:0; border-radius:0; }
.tz .arbol li:only-child::after{ display:none; }
.tz .arbol > ul > li::before, .tz .arbol > ul > li::after{ display:none; }
.tz .arbol ul ul::before{ content:""; position:absolute; top:0; left:50%; height:14px; border-left:1.5px solid var(--banda); }
.tz .arbol .ai{ font:500 10px/1 var(--mono); color:var(--banda); margin-bottom:2px; }
.tz .arbol .cz{ font:700 12px/1 var(--mono); color:#fff; background:var(--tinta); border-radius:4px; padding:4px 7px; white-space:nowrap; }
.tz .arbol .hj{ font:600 13px/1 var(--mono); border:1.5px solid var(--tinta); background:#fff; border-radius:4px; padding:4px 7px; white-space:pre; }
.tz .arbol .hj.sym{ color:var(--acento); border-color:var(--acento); }
.tz .arbol .cambia{ background:var(--suave); box-shadow:0 0 0 2px var(--acento); }
.tz .arbol .cz.cambia{ background:var(--acento); }
.tz-cond{ border:1.5px dashed var(--filete); border-radius:8px; padding:10px 12px; display:flex; flex-direction:column; gap:6px; font:500 15px/1.35 var(--mono); }
.tz-cond .res{ align-self:flex-start; font:700 13px/1 var(--titulo); padding:5px 9px; border-radius:999px; color:#fff; }
.tz-cond .res.si{ background:var(--si); } .tz-cond .res.no{ background:var(--acento); }
.tz-aviso{ border:2px solid #8A5A00; background:#FBF3E2; color:#4A3000; border-radius:8px; padding:8px 12px; font-size:14px; }
.tz-aviso b{ font-family:var(--titulo); }
.tz-aviso .origen, .tz-error .origen{ font-family:var(--mono, ui-monospace, monospace); font-size:12.5px; opacity:.8; }
.tz-error{ border:2px solid var(--acento); background:var(--suave); border-radius:8px; padding:8px 12px; font-size:14px; }
.tz-error .txt{ white-space:pre-line; overflow-wrap:anywhere; }
.tz .modulo{ border-left:3px solid var(--acento); padding:2px 0 2px 10px; display:flex; flex-direction:column; gap:8px; }   /* capítulo 23 */
.tz .modulo .exp{ font:600 9.5px/1 var(--titulo); letter-spacing:.06em; text-transform:uppercase; color:#fff; background:var(--acento); border-radius:3px; padding:2px 4px; }
.tz .modulo .noexp{ font:400 11.5px/1 var(--texto); color:var(--banda); }
.tz-error.atrapado{ border-style:dashed; background:#fff; }      /* capítulo 22: un error que atrapa un catch */
.tz-error.atrapado b{ color:var(--acento); }
.tz .ln.salta{ border-left:4px dashed var(--acento); }
.tz-consola{ background:var(--tinta); color:#EDEDED; font:400 14px/1.6 var(--mono); padding:10px 12px; min-height:2.6em; white-space:pre; overflow-x:auto; margin:0; }   /* como la consola: las columnas no se parten */
.tz-tabla{ border-collapse:collapse; font:500 14px/1.2 var(--mono); width:100%; }
.tz-tabla th{ font:600 10.5px/1.2 var(--titulo); letter-spacing:.06em; text-align:left; color:var(--banda); padding:6px 10px; border-bottom:1.5px solid var(--tinta); }
.tz-tabla td{ padding:6px 10px; border-bottom:1px solid var(--fila); }
.tz-tabla tr.nueva td{ background:var(--suave); }
.tz-nota{ font-size:12.5px; color:var(--banda); padding:8px 12px 10px; }
.tz-teclas{ display:none; font:500 12.5px/1.3 var(--mono); color:var(--banda); flex-basis:100%; }
.tz:fullscreen{ overflow:auto; padding:24px 4vw; border:0; border-radius:0; margin:0; }
.tz:fullscreen > *{ zoom:1.25; }
.tz:fullscreen .tz-teclas{ display:block; }
.tz:focus{ outline:none; }
@media (max-width:760px){ .tz-escena{ grid-template-columns:minmax(0,1fr); } }
@media (prefers-reduced-motion:reduce){ .tz *{ transition:none !important; } }
`;


const ESTILOS_M = `
.tz .vec-cab .tipo{ text-transform:none; letter-spacing:0; font:600 11.5px/1 var(--mono); padding:2px 5px; }
.tz .vec-cab .tam{ font:500 11.5px/1 var(--mono); color:var(--banda); }
.tz .escalar{ display:inline-flex; align-items:center; min-width:52px; min-height:40px; max-width:100%; box-sizing:border-box; padding:6px 10px; border:2px solid var(--tinta);
  font:600 16px/1.25 var(--mono); background:#fff; white-space:pre-wrap; overflow-wrap:anywhere; align-self:flex-start; transition:background .25s; }
.tz .vec.cambia > .escalar{ background:var(--suave); border-color:var(--acento); }
.tz .exacto{ display:block; margin-top:5px; font:500 12px/1.3 var(--texto); color:var(--banda); }
.tz .exacto code{ font:600 12px/1 var(--mono); color:var(--tinta); }
.tz .tz-consola{ line-height:1.3; }
.tz .fila-cas.letras .cas .v{ min-width:30px; padding:0 4px; justify-content:center; }   /* un char: una casilla por carácter */
.tz .cas .v .esp{ color:var(--filete); }                                                /* un espacio, como ␣ */
.tz table.mat.letras td{ min-width:24px; text-align:center; }
/* una celda: casillas con su contenido dentro, numeradas con llaves; una estructura: una ficha de campos */
.tz .celda{ display:flex; flex-wrap:wrap; gap:8px; align-items:flex-start; }
.tz .celda.mat{ display:grid; }
.tz .caja{ border:2px dashed var(--banda); padding:7px 8px 6px; display:flex; flex-direction:column; gap:5px; background:#fff; min-width:44px; max-width:100%; box-sizing:border-box; }
.tz .caja.cambia{ border-color:var(--acento); background:var(--suave); }
.tz .caja > .idx{ font:500 11.5px/1 var(--mono); color:var(--banda); align-self:center; }
.tz .ficha{ border:2px solid var(--tinta); border-left:5px solid var(--tinta); padding:6px 9px 8px; display:flex; flex-direction:column; gap:7px; background:#fff; max-width:100%; box-sizing:border-box; }
.tz .ficha.cambia{ border-color:var(--acento); }
.tz .ficha > .idx{ font:500 11.5px/1 var(--mono); color:var(--banda); }
.tz .campo{ display:flex; flex-direction:column; gap:4px; }
.tz .campo > .nomc{ font:600 12.5px/1.2 var(--mono); color:var(--tinta); }
.tz .campo > .nomc::before{ content:"."; color:var(--banda); }
.tz .mapa .campo > .nomc::before{ content:'"'; }
.tz .mapa .campo > .nomc::after{ content:'"'; color:var(--banda); }
.tz .campo.cambia > .nomc{ color:var(--acento); }
.tz .fichas{ display:flex; flex-wrap:wrap; gap:8px; align-items:flex-start; }
.tz .ficha.obj{ border-left-color:var(--acento); }
.tz .ficha.obj > .clase{ font:600 11px/1 var(--mono); letter-spacing:.06em; text-transform:uppercase; color:var(--acento); }
.tz .ficha.obj.handle{ border-style:solid; border-left-style:double; border-left-width:7px; }
.tz .comparte{ display:inline-block; width:fit-content; align-self:flex-start; font:600 12px/1.3 var(--mono); color:var(--acento); border:1.5px dashed var(--acento); padding:2px 8px; margin:2px 0 6px; }
.tz .mismo{ font:600 12px/1.3 var(--mono); color:#fff; background:var(--acento); padding:3px 8px; align-self:flex-start; }
/* una tabla: cabecera con el nombre de cada variable, una fila por observación */
.tz .tabla-m{ overflow-x:auto; max-width:100%; }
.tz table.tm{ border-collapse:collapse; font:500 13.5px/1.25 var(--mono); }
.tz table.tm th{ font:600 12.5px/1.2 var(--mono); color:#fff; background:var(--tinta); padding:5px 9px; text-align:left; white-space:nowrap; }
.tz table.tm th.fila{ background:transparent; color:var(--banda); font-weight:500; padding:4px 7px 4px 0; text-align:right; }
.tz table.tm td{ border:1.5px solid var(--tinta); padding:5px 9px; white-space:nowrap; background:#fff; }
.tz table.tm td.cambia, .tz table.tm th.cambia{ background:var(--suave); color:var(--acento); font-weight:700; }
.tz table.tm th.cambia{ color:#fff; background:var(--acento); }
.tz .fila-cas.bool .cas .v{ min-width:32px; justify-content:center; }   /* una máscara: casillas estrechas, pero con sitio para su índice (1) */   /* la ventana de comandos de MATLAB deja líneas en blanco: más juntas */
.tz .tz-consola .err{ color:#FF8A80; white-space:pre-wrap; overflow-wrap:anywhere; }   /* sobre negro: un rojo claro, legible */
.tz .tz-fig-cuerpo{ background:#fff; padding:8px; }
.tz .tz-img{ display:block; width:100%; max-width:480px; height:auto; margin:0 auto; }
.tz .tz-fig-vacia{ margin:0; padding:10px 4px; font:500 13px/1.4 var(--titulo, sans-serif); color:var(--banda); }
.tz .tz-fig.cambia{ outline:2px solid var(--acento); outline-offset:-2px; }
.tz .escalar.largo{ white-space:normal; overflow-wrap:anywhere; max-width:100%; }
.tz .tz-consola .aviso{ color:#FFD180; white-space:pre-wrap; overflow-wrap:anywhere; }   /* un aviso: ámbar claro sobre negro, y parte la línea */
`;

const PLANTILLA = `
<div class="tz-cab"><span class="tz-tit"></span><span class="tz-etq"></span></div>
<p class="tz-idea"></p>
<div class="tz-escena">
  <div class="tz-col">
    <div class="tz-caja"><div class="tz-barra"><span>Código</span><span class="tz-lin"></span></div><pre class="tz-codigo"></pre></div>
    <div class="tz-narr" aria-live="polite"></div>
    <div class="tz-mandos">
      <button class="tz-ant" aria-label="Paso anterior">◀</button>
      <button class="tz-sig pri">Paso ▶</button>
      <button class="tz-salta" title="Ir directamente a lo que devuelve esta llamada (tecla S)">Saltar la llamada</button>
      <button class="tz-play">Reproducir</button>
      <button class="tz-reset">Reiniciar</button>
      <button class="tz-proy" aria-pressed="false" title="Pantalla completa para proyectar en clase (tecla F)">Proyectar</button>
      <span class="tz-cuenta"></span>
      <span class="tz-teclas"></span>
    </div>
  </div>
  <div class="tz-col">
    <div class="tz-caja"><div class="tz-barra negro"><span>Espacio de trabajo</span><span>clase y tamaño de cada variable</span></div><div class="tz-mem"></div></div>
    <div class="tz-caja"><div class="tz-barra negro"><span>Ventana de comandos</span></div><pre class="tz-consola"></pre></div>
    <div class="tz-caja tz-fig" hidden><div class="tz-barra negro"><span>Figura</span><span class="tz-fig-sub"></span></div><div class="tz-fig-cuerpo"><img class="tz-img" alt=""><p class="tz-fig-vacia">Todavía no hay ninguna figura abierta.</p></div></div>
  </div>
</div>
<div class="tz-caja tz-tabla-bloque"><div class="tz-barra"><span>Tabla de traza</span><span class="tz-tabla-sub"></span></div>
  <div style="overflow-x:auto"><table class="tz-tabla"><thead></thead><tbody></tbody></table></div><p class="tz-nota"></p></div>`;

const esc = s => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const code = s => "<code>" + esc(s) + "</code>";

// ── Colorear una línea de MATLAB: textos '…' y "…", números, palabras clave y comentarios ──
const PALABRAS = /\b(for|while|if|elseif|else|end|function|return|continue|break|switch|case|otherwise|try|catch|global|persistent|classdef|properties|methods|true|false)\b/g;
function partes(linea) {
  // trozos: [texto, clase] con clase "str", "com" o ""
  const out = []; let i = 0, ini = 0;
  const empuja = (fin, cl) => { if (fin > ini) out.push([linea.slice(ini, fin), cl]); ini = fin; };
  while (i < linea.length) {
    const c = linea[i];
    if (c === "%") { empuja(i, ""); empuja(linea.length, "com"); return out; }
    if (c === '"' || (c === "'" && !/[\w)\]}'.]$/.test(linea.slice(0, i).trimEnd()))) {
      empuja(i, ""); let j = i + 1;
      while (j < linea.length) { if (linea[j] === c) { if (linea[j + 1] === c) { j += 2; continue; } break; } j++; }
      i = Math.min(j + 1, linea.length); empuja(i, "str"); continue;
    }
    i++;
  }
  empuja(linea.length, ""); return out;
}
function colorea(linea) {
  return partes(linea).map(([t, cl]) => cl ? '<span class="' + cl + '">' + esc(t) + "</span>"
    : esc(t).replace(/\b(\d+(?:\.\d+)?(?:e[-+]?\d+)?i?)\b/g, '<span class="num">$1</span>').replace(PALABRAS, '<span class="kw">$1</span>')).join("");
}
// la línea sin su comentario, para leerla
const sinCom = l => partes(l).filter(([, c]) => c !== "com").map(([t]) => t).join("").trim();

// ── Cómo se dice cada valor ──
const tamTxt = v => v.tam.join("×");
const esEscalar = v => v.tam.every(n => n === 1);
const numel = v => v.tam.reduce((a, b) => a * b, 1);
const CLASES = {
  double: "un número decimal de doble precisión, la clase de todos los números de MATLAB si no dices otra cosa",
  single: "un número decimal de precisión simple",
  logical: "un valor lógico: 1 es verdadero y 0 es falso",
  char: "un texto entre comillas simples: una fila de caracteres",
  string: "un texto entre comillas dobles",
  table: "una tabla: datos en columnas con nombre, una fila por observación, y cada columna de su propia clase",
  categorical: "un valor de una lista fija de categorías",
  cell: "una celda: un contenedor de casillas, y cada casilla guarda un valor de cualquier clase y tamaño",
  struct: "una estructura: un valor con campos, cada uno con su nombre y su propio valor",
  function_handle: "guarda una fórmula, sin calcular nada; se calcula cada vez que se la llama",
  int8: "un entero de 8 bits", int16: "un entero de 16 bits", int32: "un entero de 32 bits", int64: "un entero de 64 bits",
  uint8: "un entero sin signo de 8 bits", uint16: "un entero sin signo de 16 bits", uint32: "un entero sin signo de 32 bits", uint64: "un entero sin signo de 64 bits",
};
// el valor tal como lo enseña la ventana de comandos (formato short)
const corto = v => v.c === "char" ? (v.tam[0] === 1 ? "'" + (v.v[0] || "") + "'" : v.texto.trimEnd())
  : v.c === "string" && esEscalar(v) ? '"' + v.v[0] + '"'
  : v.vc && esEscalar(v) ? v.vc[0] : v.texto.trim();
// ¿el número guardado tiene más cifras de las que enseña el formato short?
// (0.15 se enseña 0.1500, que es el mismo número; 0.30000000000000004 se enseña 0.3000, que no lo es)
const masCifras = v => v.vc && esEscalar(v) && v.c === "double" && isFinite(Number(v.v[0])) && Number(v.vc[0]) !== Number(v.v[0]);

function render({ model, el }) {
  const C = model.get("config") || {};
  const D = model.get("traza"), archivo = model.get("archivo");
  if (D && D.pasos) return dibujaTraza(el, C, D, null);
  if (!archivo) { el.textContent = "Falta la traza: ejecuta herramientas/trazar.m sobre este programa."; return; }
  el.innerHTML = '<p style="font:500 13px/1.4 sans-serif;color:#6B6B6B;margin:0;padding:12px 0">Cargando el visualizador…</p>';
  return fetch(new URL("../" + archivo, import.meta.url))
    .then(r => { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(t => { el.innerHTML = ""; return dibujaTraza(el, C, t, archivo); })
    .catch(() => { el.textContent = "No se ha podido cargar el visualizador (" + archivo + ")."; });
}

function dibujaTraza(el, C, D, archivo) {
  el.innerHTML = "<style>" + ESTILOS + ESTILOS_M + '</style><div class="tz">' + PLANTILLA + "</div>";
  const q = s => el.querySelector(s);
  const P = D.pasos, L = D.codigo.split("\n"), cols = C.columnas || [];
  // la ventana de comandos marca algunos nombres en negrita (<strong>, en un dictionary): se quitan
  const limpia = x => { if (x && typeof x === "object") { if (typeof x.texto === "string") x.texto = x.texto.replace(/<\/?strong>/g, ""); Object.values(x).forEach(limpia); } };
  P.forEach(p => { if (p.salida) p.salida = p.salida.replace(/<\/?strong>/g, ""); if (p.error) p.error = p.error.replace(/<a [^>]*>|<\/a>/g, ""); limpia(p.estado); limpia(p.marcos); limpia(p.valor); });
  const ocultas = new Set(C.ocultar || []);
  // las figuras (capítulo 12): datos/figuras/NOMBRE-k.png, junto a la carpeta de las trazas
  const figURL = n => new URL("../" + archivo.replace(/trazas\/[^/]*$/, "figuras/") + n, import.meta.url).href;
  const hayFiguras = !!archivo && P.some(p => p.figura);
  if (hayFiguras) [...new Set(P.map(p => p.figura).filter(Boolean))].forEach(n => { const im = new Image(); im.src = figURL(n); });
  let k = 0, timer = null;

  q(".tz-tit").textContent = C.titulo || "";
  q(".tz-etq").textContent = C.etiqueta || "";
  q(".tz-idea").textContent = C.idea || "";
  if (!C.idea) q(".tz-idea").style.display = "none";
  q(".tz-codigo").innerHTML = L.map((l, i) => '<span class="ln" data-n="' + (i + 1) + '"><span class="fl">▶</span><span class="no">' + (i + 1) + '</span><span class="tx">' + (colorea(l) || " ") + "</span></span>").join("");
  if (!cols.length) q(".tz-tabla-bloque").style.display = "none";
 q(".tz-tabla").querySelector("thead").innerHTML = "<tr><th>" + (typeof C.fila_en === "number" ? "vuelta" : "línea") + "</th>" + cols.map(c => "<th>" + esc(c) + "</th>").join("") + "</tr>";
  // fila_en = la línea del for o del while: una fila por vuelta, con el estado al acabar la vuelta
  const porLinea = typeof C.fila_en !== "number";
  const finDe = cab => {           // la línea del end que cierra el bloque que empieza en cab
    let nivel = 0;
    for (let i = cab - 1; i < L.length; i++) {
      const pal = (sinCom(L[i]).match(/^[a-z]+/) || [""])[0];
      if (/^(if|for|while|switch|try|function|parfor)$/.test(pal)) nivel++;
      else if (pal === "end" && sinCom(L[i]) === "end" && --nivel === 0) return i + 1;
    }
    return L.length;
  };
  const vueltas = [];
  if (!porLinea) {
    const cab = C.fila_en, fin = finDe(cab);
    let abierta = null;
    P.forEach((x, i) => {
      if (!x.linea) return;
      const esCab = x.linea === cab, dentro = x.linea > cab && x.linea <= fin;
      if (abierta && (esCab || !dentro)) { abierta.cierre = i - 1; vueltas.push(abierta); abierta = null; }
      if (esCab && (x.tipo !== "condicion" || x.cumple === 1)) abierta = { inicio: i };
    });
    if (abierta) { abierta.cierre = P.length - 1; vueltas.push(abierta); }
  }
  q(".tz-tabla-sub").textContent = porLinea ? "una fila por línea" : "una fila por vuelta";
  q(".tz-nota").textContent = porLinea ? "Cada fila es el estado justo después de ejecutar esa línea." : "La fila de cada vuelta se escribe al terminarla.";

  const igual = (a, b) => JSON.stringify(a) === JSON.stringify(b);
  // Dentro de una función, las variables que se ven son las de su llamada (la última de marcos);
  // fuera, las del programa principal. El paso anterior se compara con el mismo ámbito.
  const hayLlamadas = P.some(x => x.tipo === "llamada");
  const marcoDe = x => x && x.marcos && x.marcos.length ? x.marcos[x.marcos.length - 1] : null;
  // la vuelta de un bucle: cuántas veces se ha pasado por su cabecera desde que el programa entró en él
  // (un bucle dentro de otro vuelve a empezar en la vuelta 1 cada vez que se entra en él)
  const vueltaDe = k => {
    const p = P[k], fin = finDe(p.linea);
    let n = 0;
    for (let j = k; j >= 1; j--) {
      const x = P[j];
      if (!x.linea) continue;
      if ((x.marcos || []).length > (p.marcos || []).length) continue;   // dentro de una llamada hecha desde el bucle
      if (x.linea === p.linea) n++;
      else if (x.linea < p.linea || x.linea > fin) break;
    }
    return n;
  };
  const E = x => { const m = marcoDe(x); return m ? m.vars : (x && x.estado) || {}; };
  const O = x => { const m = marcoDe(x); return m ? m.orden : x && x.orden; };
  function antesDe(a, p) {           // las variables del ámbito de p tal como estaban en el paso a
    const m = marcoDe(p);
    if (!m) return { est: (a && a.estado) || {}, orden: a && a.orden };
    const i = p.marcos.length - 1, ma = a && a.marcos && a.marcos[i];
    const cerrada = a && a.tipo === "devuelve" && i === a.marcos.length - 1;     // esa llamada ya terminó: esta es otra
    return ma && !cerrada && ma.nombre === m.nombre && ma.desde === m.desde ? { est: ma.vars, orden: ma.orden } : { est: {}, orden: [] };
  }
  const cabecera = m => sinCom(L[m.linea - 1] || "").replace(/^function\s+/, "");
  const nombres = (est, orden) => (orden || Object.keys(est)).filter(n => est[n] && !ocultas.has(n));

  // la primera vez que aparece cada clase en la traza, se explica qué es
  const primera = {};
  P.forEach((p, i) => Object.values(E(p)).concat(Object.values(p.estado || {})).forEach(v => { if (!(v.c in primera)) primera[v.c] = i; }));
  function quees(v) {
    const dicho = CLASES[v.c] && primera[v.c] === k ? ": " + CLASES[v.c] : "";
    const deTexto = dicho ? " (" + CLASES[v.c] + ")" : "";
    if (v.c === "table") {
      const cs = (v.cols || []).map(code), lc = cs.length > 1 ? cs.slice(0, -1).join(", ") + (/^[yi]/i.test((v.cols || []).slice(-1)[0]) ? " e " : " y ") + cs[cs.length - 1] : cs[0] || "";
      return "una tabla de " + v.tam[0] + (v.tam[0] === 1 ? " fila" : " filas") + " y " + v.tam[1] + (v.tam[1] === 1 ? " variable" : " variables") + (cs.length ? ", " + lc : "") + (dicho ? " (" + CLASES.table + ")" : "");
    }
    if (v.grafico) {
      if (v.borrado) return "un objeto gráfico de la clase " + code(v.c) + " que ya no existe: su figura se ha cerrado";
      return "un <b>objeto gráfico</b>, de la clase " + code(v.c) + ", de tipo " + code("handle") + ". Tiene decenas de propiedades; aquí se ven las que dicen cómo se dibuja: " + v.campos.map((c, i) => code(c + " = " + dice(v.el[i]))).join(", ") + (v.mismo ? ". Es <b>el mismo objeto</b> que " + code(v.mismo) : "");
    }
    if (v.objeto && v.borrado) return "un objeto de la clase " + code(v.c) + " que <b>ya no existe</b>: se ha borrado con " + code("delete") + ". El nombre sigue, pero ya no lleva a ninguna parte";
    if (v.mapa) return "un " + code("containers.Map") + ", un mapa de claves y valores de tipo " + code("handle") + (v.campos.length ? ", con " + v.campos.length + (v.campos.length === 1 ? " clave: " : " claves: ") + v.campos.map((c, i) => code(c + " → " + dice(v.el[i]))).join(", ") : ", vacío") +
      (v.mismo ? ". Es <b>el mismo mapa</b> que " + code(v.mismo) + ": no se ha copiado, son dos nombres para él" : "");
    if (v.objeto) {
      const ps = (v.campos || []).map(code), lp = ps.length > 1 ? ps.slice(0, -1).join(", ") + (/^[yi]/i.test(v.campos.slice(-1)[0]) ? " e " : " y ") + ps[ps.length - 1] : ps[0] || "";
      return "un objeto de la clase " + code(v.c) + (v.handle ? ", de tipo " + code("handle") : "") + (ps.length ? ", con " + (ps.length === 1 ? "la propiedad " : "las propiedades ") + lp + ": " + v.campos.map((c, i) => code(c + " = " + dice(v.el[i]))).join(", ") : "") +
        (v.mismo ? ". Es <b>el mismo objeto</b> que " + code(v.mismo) + ": no se ha copiado, son dos nombres para él" : "");
    }
    if (v.c === "function_handle") return "una <b>función anónima</b>, " + code(formula(v)) + (dicho ? ": " + CLASES.function_handle : "");
    if (v.c === "dictionary") return "un " + code("dictionary") + ", un diccionario que guarda parejas de clave y valor: " + code(v.texto.replace(/\s+/g, " ").replace(/^.*?entries?:\s*/, "").trim());
    if (v.c === "cell") return numel(v) === 0 ? "una celda vacía, de " + tamTxt(v) + deTexto
      : "una celda de " + tamTxt(v) + ", con " + numel(v) + (numel(v) === 1 ? " casilla" : " casillas") + (numel(v) <= 6 ? ", " + code(dice(v)) : "") + deTexto;
    if (v.c === "struct") {
      const cs = (v.campos || []).map(code), y = /^[yi]/i.test((v.campos || []).slice(-1)[0] || "") ? " e " : " y ";
      const lc = cs.length > 1 ? cs.slice(0, -1).join(", ") + y + cs[cs.length - 1] : cs[0] || "";
      return esEscalar(v) ? "una estructura con " + (cs.length === 1 ? "el campo " : "los campos ") + lc + deTexto
        : "un vector de " + numel(v) + " estructuras (" + tamTxt(v) + "), todas con " + (cs.length === 1 ? "el campo " : "los campos ") + lc + deTexto;
    }
    if (v.c === "char" && numel(v) === 0) return "un " + code("char") + " vacío, sin ningún carácter, de " + tamTxt(v) + deTexto;
    if (v.c === "char" && v.tam[0] === 1) return "un " + code("char") + " de " + v.tam[1] + (v.tam[1] === 1 ? " carácter" : " caracteres") + ", " + code(corto(v)) + deTexto;
    if (v.c === "char" && v.tam.length === 2) return "una matriz de caracteres de " + v.tam[0] + " filas y " + v.tam[1] + " columnas, con un texto en cada fila: " + v.v.map(f => code("'" + f + "'")).join(", ") + deTexto;
    if (v.c === "string" && esEscalar(v)) return "un " + code("string") + ", " + code(corto(v)) + deTexto;
    if (v.c === "logical" && esEscalar(v)) return "un valor " + code("logical") + " que vale " + code(v.v[0]) + (v.v[0] === "1" ? ", verdadero" : ", falso");
    if (esEscalar(v)) return "un " + code(v.c) + ((v.v || []).some(x => /\di$/.test(x)) ? " <b>complejo</b>" : "") + " que vale " + code(corto(v)) + (masCifras(v) ? " (lo guardado, con todas sus cifras, es " + code(v.v[0]) + ")" : "") + dicho;
    const n = numel(v), de = " (" + code(v.c) + ", " + tamTxt(v) + ")" + (dicho ? ". Cada casilla es " + CLASES[v.c].replace(/^un /, "un ") : "");
    if (n === 0) return "un vector vacío, sin ningún elemento" + de;
    const l = lista(v), conLista = l ? ", " + code(l) : "";
    const cx = (v.v || []).some(x => /\di$/.test(x)) ? " <b>complejos</b>" : "";
    if (v.tam.length === 2 && v.tam[0] === 1) return "un vector fila de " + n + (n === 1 ? " elemento" : " elementos") + cx + conLista + de;
    if (v.tam.length === 2 && v.tam[1] === 1) return "un vector columna de " + n + (n === 1 ? " elemento" : " elementos") + cx + conLista + de;
    const ml = matLit(v);
    return "una matriz de " + v.tam[0] + (v.tam[0] === 1 ? " fila" : " filas") + " y " + v.tam[1] + (v.tam[1] === 1 ? " columna" : " columnas") + (ml ? ", " + code(ml) : "") + de;
  }

  // La condición de un if, un elseif o un while: la expresión, sus valores en este momento y el resultado
  function conValores(lt, est) {
    return lt.replace(/\b([A-Za-z]\w*)\b(?!\s*\()/g, (m, n) => est[n] && esEscalar(est[n]) && est[n].c !== "char" ? corto(est[n]) : m)
      .replace(/\b([A-Za-z]\w*)\(([^()]*)\)/g, (m, n, i) => est[n] && /^\d+$/.test(i) && est[n].v && est[n].v[+i - 1] !== undefined ? (est[n].vc || est[n].v)[+i - 1] : m);
  }
  const condDe = lt => lt.replace(/^(if|elseif|while)\s+/, "");
  function narraCondicion(p, lt) {
    const pal = lt.match(/^(if|elseif|while)/)[1], c = condDe(lt), si = p.cumple === 1;
    const valor = code(c) + " es " + (si ? "<b>verdadera</b>" : "<b>falsa</b>");
    if (pal === "while") {
      const vuelta = vueltaDe(k);
      return (vuelta === 1 ? "Antes de la primera vuelta, el " : "Antes de la vuelta " + vuelta + ", el ") + code("while") + " comprueba su condición: " + valor + (si ? ", así que se ejecuta el cuerpo del bucle una vez más." : ", así que el bucle <b>termina</b> y el programa sigue después de su " + code("end") + ".");
    }
    const quien = pal === "if" ? "El " + code("if") : "El " + code("elseif");
    return quien + " comprueba su condición: " + valor + (si ? ", así que se ejecuta lo que tiene debajo" + (L.slice(p.linea).some(l => /^\s*(elseif|else)\b/.test(l)) ? ", y las demás ramas se saltan." : ".") : (L.slice(p.linea).some(l => /^\s*(elseif|else)\b/.test(l)) ? ", así que se salta su rama y se pasa a la siguiente." : ", así que se salta lo que tiene debajo."))
      + (!esEscalar(p.valor) ? " Con un vector, la condición solo es verdadera si <b>todas</b> sus casillas lo son." : "");
  }
  // el primer paso que calla una asignación con punto y coma: solo ahí se explica
  const primerCalla = P.findIndex(x => x.tipo === "linea" && /^[A-Za-z]\w*\s*=(?!=).*;\s*$/.test(sinCom(L[x.linea - 1] || "")));
  // una función anónima: su fórmula y sus parámetros
  const formula = v => ((v.v || [])[0] || v.texto || "").trim();
  const parametros = v => ((formula(v).match(/^@\(([^)]*)\)/) || [])[1] || "").split(",").map(x => x.trim()).filter(Boolean);
  // las funciones que buscan ceros, mínimos o raíces: qué hacen
  function resolutor(lt) {
    const m = lt.match(/=\s*(fzero|fminbnd|fminsearch|roots|polyval|polyfit|poly|ode45|ode23|ode113|ode15s|fft|ifft|interp1|movmean|maxk|find)\s*\((.*)\)\s*;?$/);
    if (!m) return null;
    const a = argsTop(m[2]), f = a[0] || "";
    if (m[1] === "find") return a[1] === "1" && !a[2] ? code("find") + " recorre la condición " + code(f) + " casilla a casilla y se para en la <b>primera</b> que es verdadera: devuelve su índice, no su valor." : null;
    // una función anónima escrita ahí mismo: su fórmula, sin la @ ni los paréntesis
    const fa = f.match(/^@\(\s*t\s*,\s*(\w+)\s*\)\s*(.+)$/);
    if (/^ode/.test(m[1])) return code(m[1]) + " integra la ecuación diferencial y′ = " + code(fa ? fa[2].replace(new RegExp("\\b" + fa[1] + "\\b", "g"), "y") : f + "(t, y)") + ", con y = " + code(a[2] || "") + " al empezar, " + (/^\[[^\]]*\s[^\]]*\]$/.test(a[1] || "") && (a[1] || "").trim().split(/\s+/).length === 2 ? "entre t = " + code(a[1].replace(/^\[\s*|\s*\]$/g, "").split(/\s+/)[0]) + " y t = " + code(a[1].replace(/^\[\s*|\s*\]$/g, "").split(/\s+/)[1]) + ". Elige él los instantes, más juntos donde la solución cambia deprisa" : "en los instantes " + code(a[1] || "")) + (a[3] ? ", con las opciones de " + code("odeset") : "") + ". Devuelve una columna de instantes y el valor de la solución en cada uno.";
    if (m[1] === "fzero") return code("fzero") + " busca un <b>cero</b> de " + code(f) + ", un x donde vale 0, " + (/^\[/.test(a[1] || "") ? "dentro del intervalo " + code(a[1]) + ", donde la función cambia de signo." : "empezando a buscar cerca de " + code(a[1] || "") + ".");
    if (m[1] === "fminbnd") return code("fminbnd") + " busca el <b>mínimo</b> de " + code(f) + " entre " + code(a[1] || "") + " y " + code(a[2] || "") + ".";
    if (m[1] === "fminsearch") return code("fminsearch") + " busca un <b>mínimo</b> de " + code(f) + " empezando en " + code(a[1] || "") + ": prueba puntos alrededor y se mueve hacia donde la función baja.";
    if (m[1] === "roots") return code("roots") + " da las raíces del polinomio cuyos coeficientes son " + code(f) + ", del grado mayor al menor.";
    if (m[1] === "fft") return code("fft") + " calcula la <b>transformada de Fourier</b> de " + code(f) + ": un número complejo por frecuencia, 0, 1, 2… veces la resolución. Su módulo dice cuánto hay de esa frecuencia; su ángulo, la fase.";
    if (m[1] === "ifft") return code("ifft") + " hace el camino de vuelta: de las frecuencias " + code(f) + " a la señal en el tiempo.";
    if (m[1] === "polyfit") return code("polyfit") + " busca el polinomio de grado " + code(a[2] || "") + " que pasa más cerca de los puntos (" + code(a[0] || "") + ", " + code(a[1] || "") + "), por <b>mínimos cuadrados</b>, y da sus coeficientes del grado mayor al menor.";
    if (m[1] === "interp1") return code("interp1") + " <b>interpola</b>: con las medidas (" + code(a[0] || "") + ", " + code(a[1] || "") + ") estima el valor en " + code(a[2] || "") + (/spline/.test(a[3] || "") ? ", uniendo los puntos con trozos de cúbica que encajan sin esquinas (" + code('"spline"') + ")." : ", uniendo cada dos medidas vecinas con un segmento recto.");
    if (m[1] === "movmean") return code("movmean") + " cambia cada valor de " + code(f) + " por la <b>media</b> de los " + code(a[1] || "") + " que lo rodean, una ventana que se desliza por el vector. En los extremos promedia los que hay.";
    if (m[1] === "maxk") return code("maxk") + " busca los " + code(a[1] || "") + " valores más grandes de " + code(f) + ", de mayor a menor; el segundo resultado dice en qué casillas están.";
    if (m[1] === "polyval") return code("polyval") + " calcula el valor del polinomio " + code(f) + " en " + code(a[1] || "") + ".";
    return code("poly") + " hace el camino de vuelta: de las raíces " + code(f) + " saca los coeficientes del polinomio.";
  }
  // los argumentos de primer nivel de «f(a, b, …)»
  function argsTop(t) {
    const out = []; let nivel = 0, ini = 0, com = null;
    for (let i = 0; i < t.length; i++) {
      const ch = t[i];
      if (com) { if (ch === com) com = null; continue; }
      if (ch === '"' || ch === "'") { com = ch; continue; }
      if ("([{".includes(ch)) nivel++; else if (")]}".includes(ch)) nivel--;
      else if (ch === "," && nivel === 0) { out.push(t.slice(ini, i).trim()); ini = i + 1; }
    }
    if (t.trim()) out.push(t.slice(ini).trim());
    return out;
  }
  // las órdenes de dibujo (capítulo 12): qué hace cada una en la figura
  function grafico(lt, p, a) {
    const f = (lt.match(/^([A-Za-z]\w*)/) || [])[1];
    const G = ["fplot", "rng", "yline", "xline", "plot", "hold", "title", "subtitle", "xlabel", "ylabel", "legend", "grid", "xlim", "ylim", "axis", "tiledlayout", "nexttile", "bar", "histogram", "scatter", "surf", "mesh", "contour", "colorbar", "figure", "box", "stem"];
    if (!G.includes(f) || /^[A-Za-z]\w*\s*=/.test(lt)) return null;
    const dentro = (lt.match(/^\w+\s*\((.*)\)\s*;?$/) || [])[1], args = dentro !== undefined ? argsTop(dentro) : [];
    const palabra = (lt.match(/^\w+\s+(\w+)/) || [])[1] || (args[0] || "").replace(/["']/g, "");
    const abre = p.figura && !a.figura ? " No había ninguna figura abierta: MATLAB abre una, con unos ejes dentro." : "";
    // ¿hold on en vigor? La última orden hold de los pasos anteriores (unos ejes nuevos lo quitan)
    let enHold = false;
    for (let i = 1; i < k; i++) {
      if (P[i].tipo !== "linea") continue;
      const l = sinCom(L[P[i].linea - 1] || "");
      if (/^hold\s*(on\b|\(\s*["']on)/.test(l)) enHold = true;
      else if (/^hold\s*(off\b|\(\s*["']off)/.test(l) || /^(tiledlayout|nexttile|figure)\b/.test(l)) enHold = false;
    }
    const estilo = args.find(x => /^["'][-:.o*x+sdrgbcmykw^v<>ph]{1,4}["']$/.test(x) && !/^["'](on|off)["']$/.test(x));
    const marcas = { o: "un círculo", "*": "un asterisco", ".": "un punto", x: "una aspa", "+": "una cruz", s: "un cuadrado", d: "un rombo" };
    const marca = estilo && !/-|:/.test(estilo) ? Object.keys(marcas).find(m => estilo.includes(m)) : null;
    const trazo = estilo && /--/.test(estilo) ? " discontinua" : estilo && /:/.test(estilo) ? " de puntos" : "";
    let t = "";
    if (f === "rng") {
      // ¿la misma semilla que antes en el programa?
      let antes = 0;
      for (let i = 1; i < k; i++) if (P[i].tipo === "linea" && sinCom(L[P[i].linea - 1] || "").replace(/;$/, "") === lt.replace(/;$/, "")) { antes = P[i].linea; break; }
      t = /shuffle/.test(args[0] || "") ? code('rng("shuffle")') + " toma la semilla del reloj: cada ejecución dará números distintos, que no se podrán repetir."
        : args[0] === "default" || palabra === "default" ? code("rng default") + " vuelve a la semilla con la que arranca MATLAB, 0, y al generador de serie, el Mersenne Twister."
        : code(lt.replace(/;$/, "")) + " fija la <b>semilla</b> del generador en " + code(args[0] || palabra) + ": desde aquí, " + code("rand") + ", " + code("randi") + " y " + code("randn") + " sacan una sucesión fija, la misma cada vez que se ejecute el programa." +
          (antes ? " Es la misma semilla que en la línea " + antes + ": la sucesión vuelve a empezar por el principio." : "");
      return t + " No crea ninguna variable.";
    }
    if (f === "fplot") return code("fplot") + " dibuja la función " + code(args[0] || "") + (args[1] ? " entre " + code(args[1]) : "") + ": elige él los puntos, más juntos donde la curva se dobla." + (a.figura ? (enHold ? " Con " + code("hold on") + ", se añade a lo que había." : " Sin " + code("hold on") + ", borra lo que había.") : "") + abre + " No crea ninguna variable.";
    if (f === "yline" || f === "xline") return code(f) + " dibuja una recta " + (f === "yline" ? "horizontal, a la altura y = " : "vertical, en x = ") + code(args[0] || "") + ", de lado a lado de los ejes" + (args[1] && /--/.test(args[1]) ? ", discontinua" : "") + "." + abre + " No crea ninguna variable.";
    if (f === "plot") {
      // varias series en la misma llamada: x, y y su estilo, una detrás de otra
      const series = []; for (let i = 0; i < args.length;) { if (/^["']/.test(args[i])) { if (/^["'](LineWidth|Color|MarkerSize|LineStyle|Marker)["']$/.test(args[i])) i += 2; else i++; continue; } if (i + 1 < args.length && !/^["']/.test(args[i + 1])) { series.push([args[i], args[i + 1]]); i += 2; } else { series.push([args[i]]); i++; } }
      if (series.length > 1) return code("plot") + " dibuja <b>" + series.length + " series</b> en una sola llamada: " + series.map(s => "(" + s.map(code).join(", ") + ")").join(", ") + ", cada una con su estilo y un color distinto." + (a.figura && !enHold ? " Sin " + code("hold on") + ", borra antes lo que había." : "") + abre + " No crea ninguna variable.";
      t = code("plot") + (args.length >= 2 && !/^["']/.test(args[1]) ? " toma los puntos (" + code(args[0]) + ", " + code(args[1]) + "), uno por casilla, y " : args.length ? " dibuja " + code(args[0]) + " contra el número de cada casilla: el punto k es (k, " + code(args[0] + "(k)") + "). Y " : " ") +
        (marca ? "marca cada punto con " + marcas[marca] + ", <b>sin unirlos</b>." : "los une con segmentos rectos" + (trazo ? ", en una línea" + trazo : "") + ": una curva, para MATLAB, es una lista de puntos.") +
        (args.some(x => /LineWidth/.test(x)) ? " El par " + code('"LineWidth", ' + args[args.findIndex(x => /LineWidth/.test(x)) + 1]) + " hace la línea más gruesa (la de siempre mide 0.5)." : "") +
        (a.figura ? (enHold ? " Con " + code("hold on") + ", lo nuevo se <b>añade</b> a lo que ya había, con el color siguiente." : " Sin " + code("hold on") + ", " + code("plot") + " <b>borra</b> lo que había en los ejes y dibuja en limpio.") : "");
    } else if (f === "hold") t = palabra === "off" ? code("hold off") + " suelta los ejes: el próximo dibujo borrará lo que hay." : code("hold on") + " «sujeta» los ejes: lo que se dibuje a partir de ahora se añade, sin borrar lo que ya hay." + (abre ? " Como no había figura, abre una, de momento vacía." : "");
    else if (f === "title") t = code("title") + " pone el título encima de los ejes.";
    else if (f === "subtitle") t = code("subtitle") + " pone un subtítulo debajo del título.";
    else if (f === "xlabel") t = code("xlabel") + " pone el nombre del eje horizontal.";
    else if (f === "ylabel") t = code("ylabel") + " pone el nombre del eje vertical.";
    else if (f === "legend") t = code("legend") + " pone la leyenda: un nombre para cada línea, en el orden en que se dibujaron.";
    else if (f === "grid") t = palabra === "off" ? code("grid off") + " quita la cuadrícula." : code("grid on") + " dibuja la cuadrícula de fondo, que ayuda a leer los valores.";
    else if (f === "xlim" || f === "ylim") t = code(f) + " fija los límites del eje " + f[0] + " en " + code(args[0] || "") + ": ya no los elige MATLAB solo.";
    else if (f === "axis") t = palabra === "equal" ? code("axis equal") + " pone la misma escala en los dos ejes: un círculo se ve redondo." : palabra === "tight" ? code("axis tight") + " ajusta los ejes a los datos, sin margen." : code("axis") + " cambia los límites o la escala de los ejes.";
    else if (f === "tiledlayout") t = code("tiledlayout") + " divide la figura en una rejilla de " + (args[0] || "?") + " × " + (args[1] || "?") + " casillas (<i>tiles</i>), vacías de momento.";
    else if (f === "nexttile") t = code("nexttile") + " pasa a la casilla siguiente de la rejilla y pone unos ejes en ella: lo que se dibuje ahora irá ahí.";
    else if (f === "stem") t = code("stem") + " dibuja un <b>tallo</b> por cada valor de " + code(args.length >= 2 ? args[1] : args[0] || "") + (args.length >= 2 ? ", en la posición que marca " + code(args[0]) : "") + ": una línea vertical desde el eje hasta el valor, con un círculo en la punta. Es la forma de dibujar valores sueltos, como las frecuencias de un espectro." + (a.figura && !enHold ? " Sin " + code("hold on") + ", borra lo que había." : "");
    else if (f === "bar") t = code("bar") + " dibuja una barra por cada valor" + (args[0] ? " de " + code(args[0]) : "") + ", tan alta como el valor.";
    else if (f === "histogram") t = code("histogram") + " cuenta cuántos valores" + (args[0] ? " de " + code(args[0]) : "") + " caen en cada intervalo (<i>bin</i>) y dibuja una barra por intervalo." + (args[1] && !/^["']/.test(args[1]) ? " Los bordes de los intervalos son " + code(args[1]) + "." : " Los intervalos los elige MATLAB.") +
      (args.some(x => /Normalization/.test(x)) && args.some(x => /pdf/.test(x)) ? " Con " + code('"Normalization", "pdf"') + ", la altura de cada barra no es la cuenta sino la <b>densidad</b>: el área total de las barras es 1." : "");
    else if (f === "scatter") t = code("scatter") + " dibuja un punto por pareja" + (args.length >= 2 ? " (" + code(args[0]) + ", " + code(args[1]) + ")" : "") + ", sin unirlos" + (args.some(x => /filled/.test(x)) ? ", y " + code('"filled"') + " los rellena" : "") + ".";
    else if (f === "surf" || f === "mesh") t = code(f) + " dibuja una superficie: cada casilla de " + code(args[2] || "Z") + " es una altura sobre su punto (" + code(args[0] || "X") + ", " + code(args[1] || "Y") + ")" + (f === "surf" ? ", y el color sigue la altura." : ", como una malla de alambre.");
    else if (f === "contour") t = code("contour") + " dibuja las curvas de nivel: une los puntos que están a la misma altura.";
    else if (f === "colorbar") t = code("colorbar") + " añade la barra de colores: qué altura corresponde a cada color.";
    else if (f === "figure") t = code("figure") + " abre una figura nueva, vacía.";
    else if (f === "box") t = code("box") + " pone o quita el marco de los ejes.";
    return t + (f !== "hold" ? abre : "") + " No crea ninguna variable.";
  }
  // los números al azar: de dónde salen (la semilla de rng, y si siguen la sucesión de antes)
  function azar() {
    let semilla = null, previos = 0;
    for (let i = 1; i < k; i++) {
      if (P[i].tipo !== "linea") continue;
      const l = sinCom(L[P[i].linea - 1] || "");
      if (/^rng\b/.test(l)) { semilla = P[i].linea; previos = 0; }
      else if (/\b(rand|randi|randn|randperm)\s*\(/.test(l)) previos++;
    }
    if (semilla === null) return " Son números <b>pseudoaleatorios</b>: salen de una fórmula, a partir de una semilla.";
    return previos ? " La sucesión sigue donde la dejó la llamada anterior, así que estos números son otros." : " Son los primeros de la sucesión que empieza en la semilla de la línea " + semilla + ": con esa semilla, saldrán siempre estos mismos.";
  }
  // un mensaje dentro de una frase: con su punto final, sin repetirlo
  const punto = t => /[.!?…]\s*$/.test(t) ? t.replace(/\s+$/, "") : t.replace(/\s+$/, "") + ".";
  // nombres de funciones de MATLAB que se suelen tapar con una variable (capítulo 23)
  const FUNCIONES_M = new Set(["max", "min", "sum", "mean", "length", "size", "numel", "disp", "image", "input", "sort", "find", "abs", "round", "diff", "prod", "table", "string", "char", "cell", "struct", "path", "error"]);
  // funciones que no devuelven nada, y qué hacen (capítulo 23)
  const QUE_HACE = {
    addpath: lt => /"-end"|'-end'/.test(lt) ? "añade la carpeta al <b>final</b> de la ruta: MATLAB buscará allí después de en todas las demás." : "añade la carpeta al <b>principio</b> de la ruta: desde ahora, MATLAB busca allí antes que en ninguna otra.",
    rmpath: () => "quita la carpeta de la ruta: MATLAB deja de buscar allí.",
    mkdir: () => "crea la carpeta en el disco.",
    rmdir: lt => /,\s*["']s["']/.test(lt) ? "borra la carpeta del disco, con todo lo que tiene dentro." : "borra la carpeta del disco (tiene que estar vacía).",
    writelines: () => "escribe el texto en un archivo, una línea por cada elemento.",
    cd: () => "cambia la carpeta actual.",
  };
  function narra(p, a) {
    if (p.tipo === "inicio") return "El espacio de trabajo está vacío. Pulsa <b>Paso ▶</b> para ejecutar la primera línea.";
    const lt = sinCom(L[p.linea - 1] || "");
    if (p.tipo === "error") {
      const m = marcoDe(p);
      return "MATLAB se detiene en la línea " + p.linea + (m ? ", dentro de la función " + code(m.nombre) + " (llamada desde la línea " + m.desde + ")," : "") + " con un <b>error</b>: " + esc(punto(p.error)) +
        (m ? " La llamada no termina, y el programa principal tampoco sigue." : " Lo que queda debajo no se ejecuta.") +
        (/^MATLAB:validat/.test(p.id || "") && /^Error setting property/.test(p.error) ? " Es la regla de la propiedad, la del bloque " + code("properties") + " de la clase: MATLAB la comprueba en el momento de asignar, y no deja cambiar el valor."
          : /^MATLAB:validat/.test(p.id || "") ? " Es el bloque " + code("arguments") + " de la función: ha comprobado los argumentos antes de dejarla empezar."
          : /^assert\s*\(/.test(lt) ? " Es " + code("assert") + ": la condición es falsa, y lanza un error con el mensaje que se le ha dado."
          : p.id && !/^(MATLAB|Octave):/.test(p.id) ? " El error no es de MATLAB: lo lanza el propio programa, con " + code("error") + ", y su identificador es " + code(p.id) + "." : "");
    }
    if (p.tipo === "captura") {
      const v = (lt.match(/^catch\s+([A-Za-z]\w*)/) || [])[1];
      return "La línea " + p.desde + (p.en ? ", dentro de la función " + code(p.en) + "," : "") + " ha dado un <b>error</b>" + (p.error ? ": " + esc(punto(p.error)) : ".") +
        " Pero estaba dentro de un " + code("try") + ", así que MATLAB no se detiene: " + (p.en ? "abandona la llamada a " + code(p.en) + ", que no termina, y " : "deja el " + code("try") + " en esa línea y ") + "salta al " + code("catch") + "." +
        (v ? " " + code(v) + " guarda el error: un objeto " + code("MException") + (p.id ? ", con su identificador, " + code(p.id) + "," : "") + " y su mensaje." : "");
    }
    if (p.tipo === "llamada") {
      const m = marcoDe(p), args = (m.orden || []).filter(n => m.vars[n]);
      const primeraVez = P.findIndex(x => x.tipo === "llamada") === k;
      // cuántos argumentos lleva la llamada (los de nivel superior dentro de «nombre(…)»); los que faltan, por defecto
      const lc = sinCom(L[m.desde - 1] || ""), ini = lc.search(new RegExp("\\b" + m.nombre + "\\s*\\("));
      let pasados = null;
      if (ini >= 0) {
        let nivel = 0, cuenta = 0, vacio = true;
        for (const ch of lc.slice(lc.indexOf("(", ini))) {
          if ("([{".includes(ch)) { nivel++; if (nivel === 1) continue; }
          if (")]}".includes(ch)) { nivel--; if (nivel === 0) break; }
          if (nivel === 1 && ch === ",") cuenta++;
          if (nivel >= 1 && !/\s/.test(ch)) vacio = false;
        }
        pasados = vacio ? 0 : cuenta + 1;
      }
      const porDefecto = pasados !== null && pasados < args.length ? args.slice(pasados) : [];
      return "La línea " + m.desde + " llama a la función " + code(m.nombre) + ", y el programa salta a ella." +
        (FUNCIONES_M.has(m.nombre) ? " Es la función local del final del archivo, no la " + code(m.nombre) + " de MATLAB: las funciones locales se buscan antes que las de la ruta." : "") +
        " MATLAB le abre un <b>espacio de trabajo propio</b>" +
        (args.length ? (C.compartir ? " y le pasa " : " y copia en él ") + (args.length === 1 ? "el argumento" : "los argumentos") + ": " + args.map(n => code(n) + " = " + code(dice(m.vars[n]))).join(", ") + "."
          : ", vacío: la llamada no le pasa ningún argumento.") +
        (primeraVez && args.length && !C.compartir ? (args.length === 1 ? " Es una copia: lo que la función haga con él" : " Son copias: lo que la función haga con ellos") + " no toca las variables del programa principal." : "") +
        (porDefecto.length ? " La llamada no pasa " + porDefecto.map(code).join(" ni ") + ": " + (porDefecto.length === 1 ? "toma su valor" : "toman su valor") + " por defecto, el del bloque " + code("arguments") + "." : "") +
        " La línea " + m.desde + " se queda esperando el resultado.";
    }
    if (p.tipo === "devuelve") {
      const m = marcoDe(p), sal = p.salidas || [], pide = Math.max(m.nargout, 1);
      const vuelven = sal.slice(0, pide).filter(n => m.vars[n]), pierden = sal.slice(pide).filter(n => m.vars[n]);
      const porque = lt === "return" ? code("return") + " termina la función aquí mismo, sin llegar a su " + code("end") : "La función llega a su " + code("end") + " y termina";
      return porque + (vuelven.length ? ". Devuelve " + vuelven.map(n => code(n) + " = " + code(dice(m.vars[n]))).join(" y ") : ", sin devolver nada") + "." +
        (pierden.length ? " Solo se le ha pedido " + (pide === 1 ? "una salida" : pide + " salidas") + ", así que " + pierden.map(code).join(" y ") + (pierden.length === 1 ? " se pierde." : " se pierden.") : "") +
        " Su espacio de trabajo desaparece" + ((m.orden || []).length ? ", con todo lo que tenía (" + m.orden.map(code).join(", ") + ")" : "") + ".";
    }
    if (p.tipo === "condicion") return narraCondicion(p, lt);
    const pal = (lt.match(/^[a-z]+/) || [""])[0];
    if (pal === "for") {
      const m = lt.match(/^for\s+([A-Za-z]\w*)\s*=\s*(.+)$/) || [];
      const vuelta = vueltaDe(k);
      const v = E(p)[m[1]];
      return "Empieza la <b>vuelta " + vuelta + "</b> del " + code("for") + ": " + code(m[1]) + " toma " + (vuelta === 1 ? "el primer valor" : "el valor siguiente") + " de " + code(m[2] || "") + " y vale " + code(v ? dice(v) : "") + ".";
    }
    if (/^(persistent|global)\s/.test(lt)) {
      const [pal2, ...ns] = lt.replace(/;$/, "").split(/\s+/), e = E(p);
      if (pal2 === "global") return code("global") + " declara " + yLista(ns.map(code)) + " como variable <b>global</b>: la misma para todas las funciones que la declaren así.";
      return code("persistent") + " declara " + yLista(ns.map(code)) + " como variable <b>persistente</b>: se guarda con la función, entre una llamada y la siguiente. " +
        ns.map(n => e[n] && numel(e[n]) === 0 ? "Es la primera vez: " + code(n) + " nace vacía, " + code("[]") + "." : e[n] ? code(n) + " recupera el valor que dejó la llamada anterior: " + code(dice(e[n])) + "." : "").join(" ");
    }
    if (lt === "else") return "Ninguna de las condiciones de arriba se ha cumplido, así que se ejecuta la rama del " + code("else") + ".";
    if (lt === "otherwise") return "El valor no coincide con ningún " + code("case") + ", así que se ejecuta la rama " + code("otherwise") + ".";
    if (pal === "case") return "El valor del " + code("switch") + " coincide con este " + code("case") + ": se ejecuta su rama, y solo la suya.";
    if (lt === "break") return code("break") + " sale del bucle en este mismo momento: las vueltas que quedaban ya no se dan, y el programa sigue después del " + code("end") + " del bucle.";
    if (lt === "continue") return code("continue") + " deja esta vuelta a medias y salta a la siguiente: lo que queda debajo, hasta el " + code("end") + ", no se ejecuta esta vez.";
    const va = antesDe(a, p), ant = va.est, est = E(p);
    const nuevas = nombres(est, O(p)).filter(n => !ant[n]);
    const cambian = nombres(est, O(p)).filter(n => ant[n] && !igual(ant[n], est[n]));
    const asig = lt.match(/^([A-Za-z]\w*)\s*=(?!=)/);
    const asigCas = !asig && lt.match(/^([A-Za-z]\w*)\s*\((.*)\)\s*=(?!=)\s*(.*?);?$/);
    const muestra = (p.salida || "").length > (a.salida || "").length;
    const calla = /;\s*$/.test(lt);
    let txt = "", gtxt = null;
    const escribe = /^(disp|fprintf)\s*\(/.test(lt);
    // a.campo = …, a(k).campo = … y a.(nombre) = …
    const asigCampo = lt.match(/^([A-Za-z]\w*)(?:\((\d+)\))?\.(?:([A-Za-z]\w*)|\(([A-Za-z]\w*)\))\s*=(?!=)/);
    const asigLlave = !asigCampo && lt.match(/^([A-Za-z]\w*)\{(.+)\}\s*=(?!=)/);
    const leeLlave = lt.match(/^([A-Za-z]\w*)\s*=\s*([A-Za-z]\w*)\{(.+)\}\s*;?$/);
    const leeCampo = lt.match(/^([A-Za-z]\w*)\s*=\s*([A-Za-z]\w*)(?:\(([A-Za-z]\w*|\d+)\))?\.([A-Za-z]\w*)\s*;?$/);
    const campoDe = (v, k, c) => { if (!v || v.c !== "struct" || !v.el) return null; const sv = k ? (esEscalar(v) ? (k === 1 ? v : null) : v.el[k - 1]) : v; if (!sv || !sv.campos) return null; const i = sv.campos.indexOf(c); return i < 0 ? null : sv.el[i]; };
    if (escribe) {
      const nuevo = (p.salida || "").slice((a.salida || "").length).replace(/^\n+|\n+$/g, "");
      const aArchivo = /^fprintf\s*\(\s*[A-Za-z]\w*\s*,/.test(lt);
      txt = aArchivo ? code("fprintf") + ", con el identificador " + code(lt.match(/^fprintf\s*\(\s*([A-Za-z]\w*)/)[1]) + " delante, escribe en el <b>archivo</b> abierto, no en la ventana de comandos. No crea ni cambia ninguna variable."
        : code(lt.match(/^\w+/)[0]) + " escribe en la ventana de comandos" + (nuevo ? ": " + code(nuevo) + (/[.!?…]$/.test(nuevo) ? " " : ". ") : ". ") + "No crea ni cambia ninguna variable.";
    } else if (asigCampo && !asigCampo[2] && asigCampo[3] && (est[asigCampo[1]] || {}).c === "table") {
      const n = asigCampo[1], c = asigCampo[3], v = est[n], b = ant[n] || {}, j = (v.cols || []).indexOf(c), col = j >= 0 ? v.el[j] : null;
      const habia = (b.cols || []).includes(c), qc = code(n + "." + c);
      if (!col) txt = "Se borra la columna " + code(c) + " de " + code(n) + ": la tabla pasa de " + tamTxt(b) + " a " + tamTxt(v) + ".";
      else if (!habia) txt = "Se añade a " + code(n) + " una columna nueva, " + qc + ", con un valor por fila: " + code(dice(col)) + " (" + code(col.c) + "). La tabla pasa de " + tamTxt(b) + " a " + tamTxt(v) + ".";
      else txt = "Cambia la columna " + qc + ": ahora es " + code(dice(col)) + ".";
    } else if (leeCampo && !leeCampo[3] && ant[leeCampo[2]] && ant[leeCampo[2]].c === "table") {
      const v = est[leeCampo[1]];
      txt = "Se lee la columna " + code(leeCampo[4]) + " de la tabla " + code(leeCampo[2]) + ", entera, y se guarda en " + code(leeCampo[1]) + ": " + quees(v) + ". Con un punto, sale el contenido de la columna, no otra tabla.";
    } else if (asigCampo && !asigCampo[2] && asigCampo[3] && (est[asigCampo[1]] || {}).objeto) {
      const n = asigCampo[1], c = asigCampo[3], v = est[n], b = ant[n] || {};
      const i = (v.campos || []).indexOf(c), j = (b.campos || []).indexOf(c);
      const cambiadas = (v.campos || []).filter((cc, k) => cc !== c && !igual(v.el[k], (b.el || [])[(b.campos || []).indexOf(cc)]));
      txt = "Se cambia la propiedad " + code(n + "." + c) + ": valía " + code(j >= 0 ? dice(b.el[j]) : "") + " y ahora vale " + code(i >= 0 ? dice(v.el[i]) : "") + "." +
        (cambiadas.length ? " Y con ella cambia " + cambiadas.map(cc => code(n + "." + cc) + ", que ahora vale " + code(dice(v.el[v.campos.indexOf(cc)]))).join(", ") + ": es una propiedad que se calcula a partir de las otras." : "") +
        (v.grafico ? " " + code(n) + " es un objeto gráfico, y de tipo " + code("handle") + ": el dibujo cambia en el momento, sin volver a dibujar nada." : "");
    } else if (asigCampo && est[asigCampo[1]]) {
      const n = asigCampo[1], k = asigCampo[2] ? +asigCampo[2] : 0, v = est[n], b = ant[n];
      const c = asigCampo[3] || (est[asigCampo[4]] && est[asigCampo[4]].v ? est[asigCampo[4]].v[0] : asigCampo[4]);
      const nuevo = campoDe(v, k, c), viejo = campoDe(b, k, c), quien = code(n + (k ? "(" + k + ")" : "") + "." + c);
      const dinamico = asigCampo[4] ? " El nombre del campo sale de la variable " + code(asigCampo[4]) + ", que vale " + code(corto(est[asigCampo[4]])) + ": son los <b>campos dinámicos</b>, " + code(n + ".(" + asigCampo[4] + ")") + "." : "";
      if (!b) txt = "Se crea " + code(n) + ", " + (k ? "un vector de estructuras de " + tamTxt(v) : "una estructura") + ", con su primer campo: " + quien + " = " + code(nuevo ? dice(nuevo) : "") + ".";
      else if (b.c === "struct" && numel(v) > numel(b)) txt = code(n) + " crece de " + numel(b) + " a " + numel(v) + " elementos. El elemento " + code("(" + k + ")") + " es nuevo y tiene los mismos campos que los demás: " + quien + " vale " + code(nuevo ? dice(nuevo) : "") + ", y los campos que no se han asignado quedan vacíos, " + code("[]") + ".";
      else if (b.c === "struct" && !(b.campos || []).includes(c)) txt = "Se añade a " + code(n) + " el campo " + code(c) + ": " + quien + " = " + code(nuevo ? dice(nuevo) : "") + "." + (!esEscalar(v) ? " En un vector de estructuras, todos los elementos tienen los mismos campos: los demás también lo reciben, vacío." : "");
      else txt = "Cambia el campo " + quien + ": valía " + code(viejo ? dice(viejo) : "") + " y ahora vale " + code(nuevo ? dice(nuevo) : "") + ". Los demás campos siguen igual.";
      txt += dinamico;
    } else if (asigLlave && est[asigLlave[1]]) {
      const n = asigLlave[1], v = est[n], b = ant[n], i = asigLlave[2].trim();
      const dentro = /^\d+$/.test(i) && v.el ? v.el[+i - 1] : null, que = dentro ? code(dice(dentro)) : "el valor";
      if (!b) txt = "Se crea " + code(n) + ", una celda, al llenar su casilla " + code("{" + i + "}") + " con " + que + ".";
      else if (!igual(b.tam, v.tam)) txt = code(n) + " no tenía la casilla " + code("{" + i + "}") + ", así que <b>crece</b>: pasa de " + tamTxt(b) + " a " + tamTxt(v) + ", y en la casilla nueva se guarda " + que + "." + (numel(v) - numel(b) > 1 ? " Las casillas que quedan en medio se llenan con " + code("[]") + "." : "");
      else txt = "Con llaves se cambia el <b>contenido</b> de la casilla " + code("{" + i + "}") + " de " + code(n) + ": ahora guarda " + que + ".";
    } else if (leeLlave && ant[leeLlave[2]] && ant[leeLlave[2]].c === "table") {
      const v = est[leeLlave[1]], t = trozo(leeLlave[3]);
      txt = "Con llaves, se saca el <b>contenido</b> de la tabla " + code(leeLlave[2]) + (t ? " (" + t.txt + ")" : " en " + code("{" + leeLlave[3] + "}")) + ", y se guarda en " + code(leeLlave[1]) + ": " + quees(v) + ". Con paréntesis, el resultado sería otra tabla.";
    } else if (leeLlave && ant[leeLlave[2]] && ant[leeLlave[2]].c === "cell") {
      const v = est[leeLlave[1]];
      txt = "Con llaves, se saca lo que hay <b>dentro</b> de la casilla " + code("{" + leeLlave[3] + "}") + " de " + code(leeLlave[2]) + ", y se guarda en " + code(leeLlave[1]) + ": " + quees(v) + ".";
    } else if (leeCampo && ant[leeCampo[2]] && ant[leeCampo[2]].c === "struct") {
      const v = est[leeCampo[1]], ix = leeCampo[3], kk = ix ? (/^\d+$/.test(ix) ? ix : ant[ix] ? corto(ant[ix]) : ix) : null;
      txt = "Se lee el campo " + code(leeCampo[4]) + (kk ? " del elemento " + code("(" + kk + ")") : "") + " de " + code(leeCampo[2]) + (ix && !/^\d+$/.test(ix) ? " (" + code(ix) + " vale " + code(kk) + ")" : "") + ", y se guarda en " + code(leeCampo[1]) + ": " + code(dice(v)) + ".";
    } else if (/^[A-Za-z]\w*\s*=\s*\[\s*[A-Za-z]\w*\.[A-Za-z]\w*\s*\]\s*;?$/.test(lt)) {
      const [, n, s2, c] = lt.match(/^([A-Za-z]\w*)\s*=\s*\[\s*([A-Za-z]\w*)\.([A-Za-z]\w*)\s*\]/);
      txt = "Con un vector de estructuras, " + code(s2 + "." + c) + " da el campo " + code(c) + " de todos los elementos, uno detrás de otro, y los corchetes los juntan: " + code(n) + " es " + code(dice(est[n])) + ".";
    } else if (asig) {
      const n = asig[1], v = est[n], b = ant[n];
      const lee = lt.match(/^[A-Za-z]\w*\s*=\s*([A-Za-z]\w*)\((.+)\)\s*;?$/);
      const deVar = lee && equilibrado(lee[2]) && ant[lee[1]] && est[lee[1]] && lee[1] !== n;
      if (!b && deVar && ant[lee[1]].c === "table") txt = queLee(lee[1], lee[2], est) + ", y se guarda en " + code(n) + ": " + quees(v) + ". Con paréntesis, lo que sale de una tabla sigue siendo una <b>tabla</b>, con los nombres de sus columnas.";
      else if (!b && deVar && ant[lee[1]].c === "dictionary") txt = "Se busca la clave " + code(lee[2]) + " en el diccionario " + code(lee[1]) + ", y su valor se guarda en " + code(n) + ": " + code(dice(v)) + ". No hace falta recorrer la lista: el diccionario va directo a la clave.";
      else if (!b && deVar && ant[lee[1]].c === "cell") txt = "Con paréntesis, se toma la casilla " + code("(" + lee[2] + ")") + " de " + code(lee[1]) + " <b>con su caja</b>: " + code(n) + " es otra celda, de " + tamTxt(v) + (v.el && v.el[0] && numel(v) === 1 ? ", que guarda " + code(dice(v.el[0])) : "") + ". Para sacar lo que hay dentro, se usan llaves: " + code(lee[1] + "{" + lee[2] + "}") + ".";
      else if (!b && deVar && ant[lee[1]].c === "function_handle") txt = queLee(lee[1], lee[2], ant) + ". Devuelve " + code(dice(v)) + ", y se guarda en " + code(n) + ".";
      else if (!b && deVar) txt = queLee(lee[1], lee[2], est) + (/^Se lee /.test(queLee(lee[1], lee[2], est)) ? ", y se guarda en " : ", y se guardan en ") + code(n) + ": " + code(dice(v)) + ".";
      else if (!b && /^[A-Za-z]\w*\s*=\s*[A-Za-z]\w*\s*;?$/.test(lt) && ant[lt.split("=")[1].replace(";", "").trim()]) {
        const m = lt.split("=")[1].replace(";", "").trim();
        txt = v.handle && v.mismo === m ? "Se crea " + code(n) + ", pero <b>no es una copia</b>: con un objeto " + code("handle") + ", " + code(n + " = " + m) + " le da otro nombre al mismo objeto. Lo que se le haga desde " + code(m) + " se verá desde " + code(n) + ", y al revés."
          : C.compartir ? "Se crea " + code(n) + ", con el mismo valor que " + code(m) + ": " + quees(v) + ". Para MATLAB son dos variables distintas, y lo que se haga a una no se verá en la otra."
          : "Se crea " + code(n) + ", una <b>copia</b> de " + code(m) + ": " + quees(v) + ". Desde ahora son dos variables distintas, cada una con lo suyo.";
      }
      else if (!b && v.objeto && /=\s*copy\s*\(\s*[A-Za-z]\w*\s*\)\s*;?$/.test(lt)) {
        const m = lt.match(/copy\s*\(\s*([A-Za-z]\w*)/)[1];
        txt = code("copy") + " crea <b>otro objeto</b>, nuevo, con el mismo contenido que " + code(m) + ", y " + code(n) + " es un handle para él: " + quees(v) + ". Esta vez, lo que se haga a " + code(n) + " no se verá desde " + code(m) + ".";
      }
      else if (!b && v.objeto && /=\s*[A-Za-z]\w*\s*[-+*]\s*[A-Za-z]\w*\s*;?$/.test(lt)) {
        const op = lt.match(/=\s*([A-Za-z]\w*)\s*([-+*])\s*([A-Za-z]\w*)/), nom = { "+": "plus", "-": "minus", "*": "mtimes" }[op[2]];
        txt = code(op[1] + " " + op[2] + " " + op[3]) + " llama al método " + code(nom) + " de la clase " + code(v.c) + ", que dice cómo se hace esa operación con sus objetos. El resultado se guarda en " + code(n) + ": " + quees(v) + ".";
      }
      else if (!b && /=\s*[A-Za-z]\w*\s*\\/.test(lt)) {
        // la barra invertida: resolver un sistema, o mínimos cuadrados si hay más ecuaciones que incógnitas
        const op = lt.match(/=\s*([A-Za-z]\w*)\s*\\\s*(.+?)\s*;?$/), M = ant[op[1]] || {}, f = (M.tam || [0, 0])[0], c = (M.tam || [0, 0])[1];
        const nuevo = (p.salida || "").slice((a.salida || "").length), aviso = /Warning:|warning:/.test(nuevo);
        txt = (f > c ? code(op[1] + " \\ " + op[2]) + " tiene más ecuaciones (" + f + ") que incógnitas (" + c + "), y no hay una solución exacta: la barra invertida busca la de <b>mínimos cuadrados</b>, la que deja los errores más pequeños."
          : code(op[1] + " \\ " + op[2]) + " resuelve el sistema " + code(op[1] + " * " + n + " = " + op[2]) + ", sin calcular la inversa de " + code(op[1]) + ".") +
          " La solución se guarda en " + code(n) + ": " + quees(v) + "." +
          (aviso ? " Pero MATLAB escribe un <b>aviso</b> en la ventana de comandos: la matriz es singular, o casi, y el resultado no es de fiar." : "");
      }
      else if (!b && v.grafico) {
        const fn = (lt.match(/=\s*([A-Za-z]\w*)/) || [])[1] || "";
        txt = (fn === "gca" ? code("gca") + " (<i>get current axes</i>) no dibuja nada: devuelve los <b>ejes</b> en los que se está dibujando"
          : fn === "gcf" ? code("gcf") + " (<i>get current figure</i>) devuelve la <b>figura</b> abierta"
          : code(fn) + " dibuja y, además, devuelve lo que ha dibujado") + ". Se guarda en " + code(n) + ": " + quees(v) + ".";
      }
      else if (!b && /=\s*odeset\s*\(/.test(lt) && v.c === "struct") {
        const pares = argsTop((lt.match(/odeset\s*\((.*)\)\s*;?$/) || [])[1] || ""), dadas = [];
        for (let i = 0; i + 1 < pares.length; i += 2) dadas.push(code(pares[i].replace(/["']/g, "")) + " = " + code(pares[i + 1]));
        txt = code("odeset") + " prepara las <b>opciones</b> de los resolvedores. Se crea " + code(n) + ", una estructura con " + (v.campos || []).length + " campos, uno por opción" + (dadas.length ? "; aquí se dan " + dadas.join(" y ") + ", y los demás quedan vacíos: valen lo de serie." : ", todos vacíos: valen lo de serie.");
      }
      else if (!b && /=\s*fopen\s*\(/.test(lt)) txt = code("fopen") + " abre el archivo y devuelve un número que lo identifica, el <i>file identifier</i>: " + code(n) + " vale " + code(corto(v)) + ". Con él, las funciones siguientes saben a qué archivo escribir.";
      else if (!b) {
        txt = (resolutor(lt) ? resolutor(lt) + " " : "") + "Se crea " + code(n) + ": " + quees(v) + ".";
        if (/\b(rand|randi|randn|randperm)\s*\(/.test(lt)) txt += azar();
        // dentro de una función, una variable que se llama como una del programa principal es otra
        if (marcoDe(p) && p.estado[n]) txt += " Es una variable de la función: la " + code(n) + " del programa principal es otra, y sigue valiendo " + code(dice(p.estado[n])) + ".";
      }
      else if (!igual(b, v) && !esEscalar(v) && v.c !== "char" && !igual(b.tam, v.tam)) txt = code(n) + " pasa de " + tamTxt(b) + " a " + tamTxt(v) + (/^\d+×\d+$/.test(dice(v)) ? "." : ": ahora es " + code(dice(v)) + ".");
      else if (b.objeto && v.objeto && b.c === v.c) {
        const cs = (v.campos || []).filter((c, i) => !igual(v.el[i], b.el[(b.campos || []).indexOf(c)]));
        const met = lt.match(/=\s*(?:([A-Za-z]\w*)\.([A-Za-z]\w*)\s*\(|([A-Za-z]\w*)\s*\(\s*([A-Za-z]\w*)\s*[,)])/);
        const metodo = met ? (met[2] || met[3]) : null;
        txt = (metodo && metodo !== v.c ? "El método " + code(metodo) + " devuelve " + code(n) + " cambiado, y se guarda encima: " : "") +
          (cs.length ? cs.map(c => { const i = v.campos.indexOf(c), j = b.campos.indexOf(c); return "la propiedad " + code(n + "." + c) + " pasa de " + code(dice(b.el[j])) + " a " + code(dice(v.el[i])); }).join("; ") + "." : code(n) + " no cambia.");
        txt = txt.charAt(0).toUpperCase() + txt.slice(1);
      }
      else if (b.c === "struct" && v.c === "struct" && esEscalar(b) && esEscalar(v) && !igual(b.campos, v.campos)) {
        const fuera = (b.campos || []).filter(c => !(v.campos || []).includes(c)), dentro = (v.campos || []).filter(c => !(b.campos || []).includes(c));
        txt = code(n) + (fuera.length ? " pierde " + (fuera.length === 1 ? "el campo " : "los campos ") + fuera.map(code).join(", ") : "") + (fuera.length && dentro.length ? " y " : "") + (dentro.length ? " gana " + (dentro.length === 1 ? "el campo " : "los campos ") + dentro.map(code).join(", ") : "") + ": ahora es " + quees(v) + ".";
      }
      else if (!igual(b, v) && !esEscalar(v) && dice(b) === dice(v) && /^\d+×\d+$/.test(dice(v))) txt = code(n) + " cambia por dentro: sigue teniendo " + dice(v) + " casillas, pero con valores nuevos.";
      else if (!igual(b, v)) txt = code(n) + " valía " + code(dice(b)) + " y ahora vale " + code(dice(v)) + (esEscalar(v) && masCifras(v) ? " (lo guardado, con todas sus cifras, es " + code(v.v[0]) + ")" : "") + (b.c !== v.c ? ", y su clase pasa de " + code(b.c) + " a " + code(v.c) : "") + ".";
      else txt = code(n) + " recibe " + code(corto(v)) + ", el valor que ya tenía: la memoria no cambia.";
    } else if (/^\[[\w\s,~]+\]\s*=(?!=)/.test(lt)) {
      const todos = lt.match(/^\[([\w\s,~]+)\]/)[1].split(/[\s,]+/).filter(Boolean), ns = todos.filter(x => x !== "~");
      const tiradas = todos.map((x, i) => x === "~" ? i + 1 : 0).filter(Boolean), ord = ["", "primero", "segundo", "tercero", "cuarto"];
      txt = (resolutor(lt) ? resolutor(lt) + " " : "") + "Se piden " + todos.length + " resultados" + (tiradas.length ? "; " + tiradas.map(i => "el " + (ord[i] || i + "º")).join(" y ") + (tiradas.length === 1 ? " se tira" : " se tiran") + " con " + code("~") + ", y " + (ns.length === 1 ? "el otro va" : "los demás van") + " a su nombre: " : ", y cada uno va a su nombre: ") +
        ns.filter(m => est[m]).map((m, i, t) => (i && i === t.length - 1 ? (/^[yi]/i.test(m) ? " e " : " y ") : i ? ", " : "") + code(m) + " = " + code(dice(est[m]))).join("") + ".";
    } else if (asigCas && est[asigCas[1]]) {
      const n = asigCas[1], v = est[n], b = ant[n], borra = /^\[\s*\]$/.test(asigCas[3]);
      if (!b) txt = "Se crea " + code(n) + " al asignar una casilla: " + quees(v) + ".";
      else if (borra && trozo(asigCas[2])) txt = "Asignar " + code("[]") + " a " + trozo(asigCas[2]).txt + " la <b>borra</b>: " + code(n) + " pasa de " + tamTxt(b) + " a " + tamTxt(v) + (/^la fila/.test(trozo(asigCas[2]).txt) ? ", y las filas de debajo suben." : /^la columna/.test(trozo(asigCas[2]).txt) ? ", y las columnas de la derecha se corren." : ".");
      else if (borra) txt = "Asignar " + code("[]") + (esMascara(asigCas[2], ant) ? " a las casillas que marca la máscara las <b>borra</b>" : " a una casilla la <b>borra</b>") + ": " + code(n) + " pasa de " + tamTxt(b) + " a " + tamTxt(v) + ", y las de detrás se corren.";
      else if (!igual(b.tam, v.tam) && trozo(asigCas[2])) txt = code(n) + " no tenía " + trozo(asigCas[2]).txt + ", así que <b>crece</b>: pasa de " + tamTxt(b) + " a " + tamTxt(v) + "." + (numel(v) - numel(b) > 1 ? " Las casillas nuevas que no se han asignado se rellenan con ceros." : "");
      else if (!igual(b.tam, v.tam)) txt = code(n) + " no tenía la casilla " + code("(" + asigCas[2] + ")") + ", así que <b>crece</b>: pasa de " + tamTxt(b) + " a " + tamTxt(v) + "." + (numel(v) - numel(b) > 1 ? " Las casillas que quedan en medio se rellenan con ceros." : "");
      else {
        const cambiadas = (v.v || []).map((x, i) => x !== b.v[i] ? i + 1 : 0).filter(Boolean);
        const enMat = cambiadas.map(k => "(" + sub(v, k) + ")");
        const res = resuelve(asigCas[2], ant);
        if (v.mapa || v.c === "dictionary") {
          const clave = asigCas[2].trim(), nueva = v.mapa ? !(b.campos || []).includes(clave.replace(/^["']|["']$/g, "")) : !(b.texto || "").includes(clave);
          const mismos = Object.keys(est).filter(m => m !== n && est[m].mapa && (est[m].mismo === n || v.mismo === m));
          txt = (nueva ? "Se añade a " + code(n) + " la clave " + code(clave) : "Cambia el valor de la clave " + code(clave) + " de " + code(n)) + (v.mapa ? ": ahora tiene " + v.campos.length + " claves." : ".") +
            (v.mapa && mismos.length ? " Y " + yLista(mismos.map(code)) + " también: es el mismo mapa, un " + code("handle") + "." : "");
        }
        else if (res && cambiadas.length <= 1) {
          // índices con variables (k, k + 1, i, j): qué casilla es, con los valores de ahora
          const lin = res.nums.length === 1 ? res.nums[0] : res.nums.length === 2 ? (res.nums[1] - 1) * v.tam[0] + res.nums[0] : 0;
          const val = lin && v.v && v.v[lin - 1] !== undefined ? (v.v[lin - 1].length <= 7 ? v.v[lin - 1] : v.vc[lin - 1]) : null;
          txt = (cambiadas.length ? "Cambia la casilla " : "Se asigna a la casilla ") + code("(" + asigCas[2].trim() + ")") + " de " + code(n) + ", que es la " + code("(" + res.nums.join(", ") + ")") + " porque " + res.vars.map(([x, y]) => code(x) + " vale " + code(y)).join(" y ") +
            (val === null ? "" : cambiadas.length ? ": ahora vale " + code(val) : ": recibe " + code(val) + ", el valor que ya tenía, así que no cambia nada") + (cambiadas.length ? "; las demás siguen igual." : ".");
        }
        else if (!cambiadas.length && v.v) txt = "Se asigna a " + code(n + "(" + asigCas[2] + ")") + " el valor que ya tenía: " + code(n) + " no cambia.";
        else if (esMascara(asigCas[2], ant)) txt = "Se asigna a las casillas de " + code(n) + " que marca la máscara " + code(asigCas[2]) + ": " + (cambiadas.length === 1 ? "cambia la casilla " + code(enMat[0]) : "cambian las casillas " + enMat.slice(0, -1).map(code).join(", ") + " y " + code(enMat[enMat.length - 1])) + ".";
        else if (trozo(asigCas[2]) && !trozo(asigCas[2]).una) txt = "Se asigna a " + trozo(asigCas[2]).txt + " de " + code(n) + ": " + (cambiadas.length === 1 ? "cambia la casilla " + code(enMat[0]) : "cambian las casillas " + enMat.slice(0, -1).map(code).join(", ") + " y " + code(enMat[enMat.length - 1])) + "; las demás siguen igual.";
        else if (trozo(asigCas[2])) txt = "Cambia " + trozo(asigCas[2]).txt + " de " + code(n) + "; las demás siguen igual.";
        else if (cambiadas.length > 1) txt = "Cambian las casillas " + code("(" + cambiadas.join(", ") + ")") + " de " + code(n) + "; las demás siguen igual.";
        else {
          // con una variable como índice, se dice qué casilla es: «(k), la (2)»
          const iv = asigCas[2].trim(), varI = /^[A-Za-z]\w*$/.test(iv) && ant[iv] && esEscalar(ant[iv]) ? corto(ant[iv]) : null;
          const k = cambiadas[0], nuevo = v.vc && k ? (v.v[k - 1].length <= 7 ? v.v[k - 1] : v.vc[k - 1]) : null;
          txt = "Cambia la casilla " + code("(" + iv + ")") + " de " + code(n) + (varI ? ", que es la " + code("(" + varI + ")") + " porque " + code(iv) + " vale " + code(varI) : "") +
            (v.c === "char" ? ", que ahora es " + code(corto(v)) : nuevo !== null ? ": ahora vale " + code(nuevo) : "") + "; las demás siguen igual.";
        }
      }
      // ¿había otra variable con el mismo valor? Sigue como estaba: b = a había hecho una copia
      const gemelas = b ? nombres(ant, va.orden).filter(m => m !== n && igual(ant[m], b) && igual(est[m], b)) : [];
      if (gemelas.length && !C.compartir) txt += " " + gemelas.map(code).join(" y ") + (gemelas.length === 1 ? " no cambia" : " no cambian") + ": en MATLAB, asignar una variable a otra hace una <b>copia</b>, y cada una sigue su camino.";
    } else if ((nuevas.includes("ans") || cambian.includes("ans")) && /^([A-Za-z]\w*)\((.+)\)$/.test(lt) && equilibrado(lt.match(/^[A-Za-z]\w*\((.+)\)$/)[1]) && ant[lt.match(/^([A-Za-z]\w*)/)[1]]) {
      const [, n, i] = lt.match(/^([A-Za-z]\w*)\((.+)\)$/);
      txt = queLee(n, i, est) + ": " + (esEscalar(est.ans) ? "vale " : "") + code(dice(est.ans)) + ". El resultado no tiene nombre, y va a " + code("ans") + ".";
    } else if (/^fclose\s*\(/.test(lt)) {
      txt = code("fclose") + " cierra el archivo y lo deja guardado en el disco. Devuelve un 0 si todo ha ido bien, y como la línea no le da nombre, va a " + code("ans") + ".";
    } else if (nuevas.includes("ans") || cambian.includes("ans")) {
      txt = "La línea no da nombre al resultado, así que MATLAB lo guarda en " + code("ans") + " (de <i>answer</i>): " + quees(est.ans) + ".";
      const mm = lt.match(/^([A-Za-z]\w*)\.([A-Za-z]\w*)\s*\(/);
      if (mm && est[mm[1]] && est[mm[1]].objeto && !est[mm[1]].handle && est.ans.objeto)
        txt += " Ojo: " + code(mm[1]) + " <b>no cambia</b>. En una clase de valor, el método " + code(mm[2]) + " devuelve un objeto nuevo, y si no se guarda, el cambio se queda en " + code("ans") + ". Para que se quede en " + code(mm[1]) + ", hay que escribir " + code(mm[1] + " = " + lt.replace(/;\s*$/, "")) + ".";
    } else if (/^delete\s*\(\s*[A-Za-z]\w*\s*\)\s*;?$/.test(lt) && cambian.length && cambian.every(n => est[n].borrado)) {
      const obj = lt.match(/\(\s*([A-Za-z]\w*)/)[1], otros = cambian.filter(n => n !== obj);
      txt = code("delete") + " <b>destruye</b> el objeto de " + code(obj) + ". La variable sigue en el espacio de trabajo, pero ya no lleva a ninguna parte: es un handle a un objeto borrado." +
        (otros.length ? " " + yLista(otros.map(code)) + (otros.length === 1 ? ", que era el mismo objeto, se queda igual" : ", que eran el mismo objeto, se quedan igual") + ": un nombre sin objeto." : "");
    } else if (cambian.length && cambian.every(n => est[n].handle)) {
      // un método de un objeto handle lo cambia por dentro: se ve desde todos sus nombres
      const quien = lt.match(/^(?:([A-Za-z]\w*)\s*\(\s*([A-Za-z]\w*)|([A-Za-z]\w*)\.([A-Za-z]\w*)\s*\()/);
      const metodo = quien ? quien[1] || quien[4] : "el método", obj = quien ? quien[2] || quien[3] : cambian[0];
      const props = n => { const v = est[n], b = ant[n]; return (v.campos || []).filter((c, i) => !igual(v.el[i], b.el[b.campos.indexOf(c)])).map(c => code(n + "." + c) + " pasa de " + code(dice(b.el[b.campos.indexOf(c)])) + " a " + code(dice(est[n].el[est[n].campos.indexOf(c)]))); };
      const otros = cambian.filter(n => n !== obj);
      txt = code(metodo) + " cambia el objeto <b>por dentro</b>, sin devolver nada: " + props(obj).join("; ") + "." +
        (otros.length ? " Y " + otros.map(code).join(" y ") + (otros.length === 1 ? " cambia" : " cambian") + " igual, porque " + (otros.length === 1 ? "es" : "son") + " el mismo objeto: " + otros.map(n => props(n).join("; ")).join("; ") + "." : "");
    } else if ((gtxt = grafico(lt, p, a))) {
      txt = gtxt;
    } else if (/^[A-Za-z]\w*$/.test(lt) && est[lt]) {
      txt = "Escribir solo el nombre de una variable enseña su valor. La memoria no cambia.";
    } else if (nuevas.length || cambian.length) {
      txt = nuevas.concat(cambian).map(n => code(n) + " vale ahora " + code(corto(est[n]))).join("; ") + ".";
    } else if (/^delete\s*\(/.test(lt)) txt = code("delete") + " borra el archivo del disco. No crea ni cambia ninguna variable.";
    else if (est.ans && /^\s*ans =/m.test((p.salida || "").slice((a.salida || "").length))) txt = "La línea no da nombre al resultado, así que va a " + code("ans") + ": " + code(dice(est.ans)) + ", el mismo valor que ya tenía " + code("ans") + ".";
    else if (/^assert\s*\(/.test(lt)) txt = code("assert") + " comprueba que la condición es verdadera. Lo es, así que no dice nada, y el programa sigue.";
    else if (/^clear\s+[A-Za-z]/.test(lt) && Object.keys(ant).some(n => !est[n])) {
      const idas = Object.keys(ant).filter(n => !est[n]);
      txt = code("clear") + " borra " + yLista(idas.map(code)) + " del espacio de trabajo.";
      const tapaban = idas.filter(n => FUNCIONES_M.has(n));
      if (tapaban.length) txt += " El nombre vuelve a ser el de la función de MATLAB: desde ahora, " + code(tapaban[0] + "(…)") + " la llama a ella.";
    }
    else if (/^[A-Za-z]\w*\s*\(/.test(lt) && QUE_HACE[lt.match(/^\w+/)[0]]) txt = code(lt.match(/^\w+/)[0]) + " " + QUE_HACE[lt.match(/^\w+/)[0]](lt) + " Las variables no cambian.";
    else if (/^[A-Za-z]\w*\s*\(/.test(lt)) txt = code(lt.match(/^\w+/)[0]) + " hace su trabajo sin devolver nada: no crea ni cambia ninguna variable.";
    else txt = "Se ejecuta la línea " + p.linea + ".";
    if (asig && nuevas.includes(asig[1]) && FUNCIONES_M.has(asig[1]))
      txt += " Ojo: " + code(asig[1]) + " es también el nombre de una función de MATLAB. Mientras exista esta variable, " + code(asig[1] + "(…)") + " es un índice, no una llamada.";
    txt += notaEntero(lt, asig ? asig[1] : (nuevas.includes("ans") || cambian.includes("ans")) ? "ans" : null, est);
    if (a.tipo === "devuelve" && !marcoDe(p)) txt = "Ya de vuelta, la línea " + p.linea + " sigue donde se había quedado. " + txt;
    // un control de un Live Script (capítulo 24): para MATLAB, solo un comentario detrás del valor
    const ctrl = (L[p.linea - 1] || "").match(/%\[control:(\w+):/);
    if (ctrl) txt += " Lo que va detrás, " + code("%[control:" + ctrl[1] + ":…]") + ", es un comentario: MATLAB no lo ejecuta. Para el Live Editor, el valor de esta línea se ve como un control (" + ({ slider: "un deslizador", dropdown: "una lista desplegable", checkbox: "una casilla", spinner: "un selector", editfield: "un campo de texto", button: "un botón" }[ctrl[1]] || ctrl[1]) + ").";
    if (muestra && !calla && !escribe) txt += " La línea no termina en punto y coma, así que MATLAB enseña el resultado en la ventana de comandos.";
    else if (calla && asig && k === primerCalla) txt += " El punto y coma del final calla la ventana de comandos.";
    return txt;
  }

  // los paréntesis de un índice, bien cerrados: en «p(1) + p(2)» no lo están
  const equilibrado = t => { let d = 0; for (const ch of t) { if (ch === "(") d++; else if (ch === ")" && --d < 0) return false; } return d === 0; };
  // una cuenta con enteros: si el resultado está en el borde de su clase, ha saturado; si divide, redondea
  const BORDES = { int8: ["-128", "127"], uint8: ["0", "255"], int16: ["-32768", "32767"], uint16: ["0", "65535"],
    int32: ["-2147483648", "2147483647"], uint32: ["0", "4294967295"], int64: ["-9223372036854775808", "9223372036854775807"], uint64: ["0", "18446744073709551615"] };
  function notaEntero(lt, n, est) {
    const v = n && est[n];
    if (!v || !BORDES[v.c] || !esEscalar(v) || !v.v) return "";
    const der = lt.includes("=") && !/^[^=]*==/.test(lt) ? lt.slice(lt.indexOf("=") + 1) : lt;
    if (!/[+*\/^]|[^eE\s]\s*-|\s-\s/.test(der.replace(/;\s*$/, ""))) return "";
    const [lo, hi] = BORDES[v.c], borde = v.v[0] === hi ? "máximo" : v.v[0] === lo ? "mínimo" : null;
    return (borde ? " Ojo: " + code(v.v[0]) + " es el " + borde + " de un " + code(v.c) + ". Si la cuenta se pasa, MATLAB no avisa ni da la vuelta: se queda en el borde. Los enteros <b>saturan</b>." : "") +
      (/\//.test(der) ? (borde ? " Y con" : " Con") + " enteros, cada división da un entero: el resultado exacto se redondea al más cercano." : "");
  }
  // qué casillas se leen con «n(i)»: una, varias por su número, o las que marca una máscara
  const esMascara = (i, est) => (est[i] && est[i].c === "logical") || /[<>]|==|~=|&|\|/.test(i) || /^~/.test(i);
  // «r, c»: dos índices, fila y columna (separados por la coma de primer nivel)
  function dosIndices(i) {
    let nivel = 0, corte = -1;
    for (let k = 0; k < i.length; k++) {
      const ch = i[k];
      if ("([{".includes(ch)) nivel++; else if (")]}".includes(ch)) nivel--;
      else if (ch === "," && nivel === 0) { if (corte >= 0) return null; corte = k; }
    }
    return corte < 0 ? null : [i.slice(0, corte).trim(), i.slice(corte + 1).trim()];
  }
  const unNum = x => /^(\d+|end(\s*-\s*\d+)?)$/.test(x);
  const unNombre = x => /^"[^"]*"$/.test(x), variosNombres = x => /^\[\s*("[^"]*"\s*)+\]$/.test(x);
  // qué trozo de una matriz nombran «r, c»
  // un índice hecho de variables escalares y números (k, k + 1, i, j): sus valores ahora
  function resuelve(i, ant) {
    const partes = argsTop(i), nums = [], vars = [];
    for (const t of partes) {
      if (!/^[\w\s+\-*]+$/.test(t) || /\bend\b/.test(t)) return null;
      let mal = false;
      const ex = t.replace(/\b([A-Za-z]\w*)\b/g, (m, x) => {
        const w = ant[x];
        if (!w || !esEscalar(w) || !w.v || !/^-?\d+$/.test(w.v[0])) { mal = true; return "0"; }
        if (!vars.some(z => z[0] === x)) vars.push([x, w.v[0]]);
        return "(" + w.v[0] + ")";
      });
      if (mal) return null;
      const r = Function("return (" + ex + ")")();
      if (!Number.isInteger(r) || r < 1) return null;
      nums.push(r);
    }
    return vars.length && nums.length <= 2 ? { nums, vars } : null;
  }
  function trozo(i) {
    const d = dosIndices(i); if (!d) return null;
    const [r, c] = d;
    if (r === ":" && unNum(c)) return { una: false, txt: "la columna " + code(c) + " entera" };
    if (unNum(r) && unNombre(c)) return { una: true, txt: "la casilla de la fila " + code(r) + " en la columna " + code(c) };
    if (r === ":" && unNombre(c)) return { una: false, txt: "la columna " + code(c) + " entera" };
    if (r === ":" && variosNombres(c)) return { una: false, txt: "las columnas " + code(c) + " enteras" };
    if (c === ":" && /[<>]|==|~=/.test(r)) return { una: false, txt: "las filas donde " + code(r) + " es verdadera" };
    if (unNum(r) && c === ":") return { una: false, txt: "la fila " + code(r) + " entera" };
    if (unNum(r) && unNum(c)) return { una: true, txt: "la casilla de la fila " + code(r) + " y la columna " + code(c) };
    return { una: false, txt: "las casillas " + code("(" + i + ")") + ", las filas " + code(r) + " y las columnas " + code(c) };
  }
  // la casilla k (en el orden de las columnas) de una matriz, como (fila, columna)
  const sub = (v, k) => v.tam.length === 2 && v.tam[0] > 1 && v.tam[1] > 1 ? (((k - 1) % v.tam[0]) + 1) + ", " + (Math.floor((k - 1) / v.tam[0]) + 1) : String(k);
  function queLee(n, i, est) {
    if (est && est[n] && est[n].c === "function_handle") {
      const ps = parametros(est[n]), as = argsTop(i);
      return "Se llama a la función " + code(n) + ", " + code(formula(est[n])) + ", con " + (ps.length === as.length ? ps.map((x, j) => code(x + " = " + as[j])).join(" y ") : code(i));
    }
    if (i.trim() === ":") return "Se leen todas las casillas de " + code(n) + ", columna tras columna, puestas en una sola columna";
    const t = trozo(i);
    if (t && /^las filas donde /.test(t.txt)) return "Se leen las filas de " + code(n) + t.txt.slice("las filas".length);
    if (t) return (/^las /.test(t.txt) ? "Se leen " : "Se lee ") + t.txt + " de " + code(n);
    if (esMascara(i, est)) return "Se eligen con una <b>máscara</b> las casillas de " + code(n) + " donde " + code(i) + " vale 1";
    if (/^(\d+|end(\s*-\s*\d+)?)$/.test(i.trim())) return "Se lee la casilla " + code("(" + i + ")") + " de " + code(n);
    return "Se leen las casillas " + code("(" + i + ")") + " de " + code(n) + ", en ese orden";
  }
  // un vector corto, escrito como en MATLAB: [6.5 5 9.5]
  const lista = v => numel(v) <= 12 && v.tam.length === 2 && (v.tam[0] === 1 || v.tam[1] === 1) && v.v
    ? "[" + v.v.map((x, i) => v.c === "string" ? (x === "<missing>" ? x : '"' + x + '"') : x.length <= 7 ? x : (v.vc || [])[i] || x).join(v.tam[0] === 1 ? " " : "; ") + "]" : null;
  // una matriz pequeña de números, escrita como en MATLAB: [7 5 9; 6 8 4]
  const matLit = v => v.vc && v.tam.length === 2 && v.tam[0] > 1 && v.tam[1] > 1 && v.tam[0] <= 5 && v.tam[1] <= 6 && v.v
    ? "[" + Array.from({ length: v.tam[0] }, (_, i) => Array.from({ length: v.tam[1] }, (_, j) => { const k = i + j * v.tam[0]; return v.v[k].length <= 7 ? v.v[k] : v.vc[k]; }).join(" ")).join("; ") + "]" : null;
  const dice = v => v.c === "cell" ? (v.el && numel(v) <= 6 && v.el.length === numel(v) ? "{" + v.el.map(dice).join(v.tam[0] > 1 && v.tam[1] === 1 ? "; " : ", ") + "}" : "una celda de " + tamTxt(v))
    : v.objeto ? "un objeto " + v.c
    : v.c === "table" ? "una tabla de " + tamTxt(v)
    : v.c === "categorical" && v.v ? (esEscalar(v) ? v.v[0] : "[" + v.v.join(" ") + "]")
    : v.c === "struct" ? (esEscalar(v) ? "una estructura con " + (v.campos || []).length + " campos" : "un vector de " + numel(v) + " estructuras")
    : v.vc && numel(v) === 0 ? "[]"
    : esEscalar(v) || (v.c === "char" && v.tam[0] === 1) ? corto(v) : lista(v) || matLit(v) || tamTxt(v);
  function celdas(v, a) {
    // en un vector, cada casilla con su número tal cual (6.5, 8) si es corto; si no, como lo enseña MATLAB (0.3000)
    const vals = (v.vc || v.v || []).map((x, i) => v.c === "string" ? (x === "<missing>" ? x : '"' + x + '"') : v.vc && v.v[i] && v.v[i].length <= 7 && v.c !== "logical" ? v.v[i] : x);
    const cambia = i => a && a.tam && igual(a.tam, v.tam) && (a.v || [])[i] !== (v.v || [])[i];
    if (v.tam.length === 2 && v.tam[0] === 1) {          // un vector fila: casillas numeradas desde 1
      return '<div class="fila-cas' + (v.c === "logical" ? " bool" : "") + '">' + vals.map((x, i) =>
        '<span class="cas' + (v.c === "logical" ? (x === "1" ? " si" : " no") : "") + (cambia(i) ? " cambia" : "") + '"><span class="v" title="' + esc((v.v || [])[i] || x) + '">' + esc(x) + '</span><span class="idx">(' + (i + 1) + ")</span></span>").join("") +
        (v.mas ? '<span class="cas mas"><span class="v">… y ' + (v.mas - vals.length) + " más</span></span>" : "") + "</div>";
    }
    if (v.tam.length === 2) {                             // una matriz: filas y columnas, con sus índices
      const [nf, nc] = v.tam;
      // muchas filas: solo las primeras (y solo las que se conocen enteras: la traza guarda 200 casillas)
      const conocidas = nf ? Math.max(0, Math.min(nf, vals.length - (nc - 1) * nf)) : 0, vis = Math.min(nf > 12 ? 8 : nf, conocidas);
      if (!vis && nf) return '<div class="otro">' + nf + " × " + nc + ": demasiadas casillas para dibujarlas aquí.</div>";
      let h = '<div class="rejilla"><table class="mat"><thead><tr><th></th>' + Array.from({ length: nc }, (_, j) => "<th>(:, " + (j + 1) + ")</th>").join("") + "</tr></thead><tbody>";
      for (let i = 0; i < vis; i++) {
        h += "<tr><th>(" + (i + 1) + ", :)</th>";
        for (let j = 0; j < nc; j++) { const x = i + j * nf; h += '<td class="' + (cambia(x) ? "cambia" : "") + '">' + esc(vals[x] ?? "") + "</td>"; }
        h += "</tr>";
      }
      if (vis < nf) h += '<tr><th>⋮</th><td colspan="' + nc + '">… y ' + (nf - vis) + " filas más</td></tr>";
      return h + "</tbody></table></div>";
    }
    return '<div class="otro">' + esc(v.texto) + "</div>";
  }

  // Un char es una fila de caracteres: una casilla por carácter, con su número debajo; varias filas, una rejilla
  function letras(v, a) {
    const [nf, nc] = v.tam, filas = v.v || [];
    if (nf === 0 || nc === 0) return '<div class="otro">' + (nf === 0 && nc === 0 ? "'' — vacío, 0×0" : "'' — vacío, " + tamTxt(v)) + "</div>";
    if (nc > 40) return '<span class="escalar">' + esc(corto(v)) + "</span>";
    const letra = ch => ch === " " ? '<span class="esp">␣</span>' : esc(ch);
    const antes = a && a.c === "char" && igual(a.tam, v.tam) ? a.v || [] : null;
    const cambia = (i, j) => antes && (antes[i] || "")[j] !== (filas[i] || "")[j];
    if (nf === 1) return '<div class="fila-cas letras">' + [...filas[0]].map((ch, j) =>
      '<span class="cas' + (cambia(0, j) ? " cambia" : "") + '"><span class="v">' + letra(ch) + '</span><span class="idx">(' + (j + 1) + ")</span></span>").join("") + "</div>";
    let h = '<div class="rejilla"><table class="mat letras"><thead><tr><th></th>' + Array.from({ length: nc }, (_, j) => "<th>(:, " + (j + 1) + ")</th>").join("") + "</tr></thead><tbody>";
    filas.forEach((f, i) => { h += "<tr><th>(" + (i + 1) + ", :)</th>" + [...f].map((ch, j) => '<td class="' + (cambia(i, j) ? "cambia" : "") + '">' + letra(ch) + "</td>").join("") + "</tr>"; });
    return h + "</tbody></table></div>";
  }

  // Una celda: una caja por casilla, con su contenido dentro y su número entre llaves
  function celda(v, a) {
    const els = v.el || [], ant = a && a.c === "cell" && igual(a.tam, v.tam) ? a.el || [] : null;
    if (!numel(v)) return '<div class="otro">{} — una celda vacía, ' + tamTxt(v) + "</div>";
    if (!v.el) return '<div class="otro">' + esc(v.texto) + "</div>";
    const caja = (x, i, idx) => '<div class="caja' + (ant && !igual(ant[i], x) ? " cambia" : "") + '">' + valor(x, ant && ant[i]) + '<span class="idx">' + idx + "</span></div>";
    if (v.tam.length === 2 && v.tam[0] > 1 && v.tam[1] > 1) {
      let h = '<div class="celda mat" style="grid-template-columns:repeat(' + v.tam[1] + ', auto)">';
      for (let i = 0; i < v.tam[0]; i++) for (let j = 0; j < v.tam[1]; j++) { const k = i + j * v.tam[0]; h += caja(els[k], k, "{" + (i + 1) + ", " + (j + 1) + "}"); }
      return h + "</div>";
    }
    return '<div class="celda">' + els.map((x, i) => caja(x, i, "{" + (i + 1) + "}")).join("") + (v.el.length < numel(v) ? '<span class="otro">… y ' + (numel(v) - v.el.length) + " más</span>" : "") + "</div>";
  }
  // Una estructura: una ficha con cada campo y su valor; un vector de estructuras, una ficha por elemento
  function estructura(v, a) {
    if (!v.el) return '<div class="otro">' + esc(v.texto) + "</div>";
    if (!esEscalar(v)) {
      if (!numel(v)) return '<div class="otro">una estructura vacía, ' + tamTxt(v) + ", con los campos " + (v.campos || []).join(", ") + "</div>";
      const ant = a && a.c === "struct" && !esEscalar(a) ? a.el || [] : a && a.c === "struct" && esEscalar(a) ? [a] : null;
      return '<div class="fichas">' + v.el.map((x, i) => ficha(x, ant && ant[i], "(" + (i + 1) + ")", ant && !igual(ant[i], x))).join("") + "</div>";
    }
    return ficha(v, a && a.c === "struct" && esEscalar(a) ? a : null, "", false);
  }
  // Un objeto: una ficha con el nombre de su clase y sus propiedades; si es handle, se dice, y si
  // otra variable es el mismo objeto, se marca
  // un texto largo dentro de un objeto (el mensaje de un error): entre comillas, partido en líneas, no letra a letra
  const textoLargo = x => x && x.c === "char" && x.tam[0] === 1 && x.tam[1] > 12 ? '<span class="escalar largo">' + esc(corto(x)) + "</span>" : "";
  function objeto(v, a) {
    const ac = a && a.objeto && a.c === v.c ? Object.fromEntries((a.campos || []).map((c, i) => [c, a.el[i]])) : null;
    if (v.borrado) return '<div class="ficha obj handle"><span class="clase">' + esc(v.c) + ' · handle</span><div class="campo"><span class="nomc">objeto borrado</span></div></div>';
    return (v.mismo ? '<span class="mismo">el mismo objeto que ' + esc(v.mismo) + "</span>" : "") +
      '<div class="ficha obj' + (v.handle ? " handle" : "") + (v.mapa ? " mapa" : "") + '"><span class="clase">' + esc(v.c) + (v.handle ? " · handle" : "") + "</span>" +
      (v.campos || []).map((c, i) => { const x = v.el[i], b = ac && ac[c]; return '<div class="campo' + (ac && !igual(b, x) ? " cambia" : "") + '"><span class="nomc">' + esc(c) + "</span>" + textoLargo(x) || valor(x, b) + "</div>"; }).join("") + "</div>";
  }
  function ficha(v, a, idx, cambia) {
    const ac = a ? Object.fromEntries((a.campos || []).map((c, i) => [c, a.el[i]])) : null;
    return '<div class="ficha' + (cambia ? " cambia" : "") + '">' + (idx ? '<span class="idx">' + idx + "</span>" : "") +
      (v.campos || []).map((c, i) => { const x = v.el[i], b = ac && ac[c]; return '<div class="campo' + (ac && !igual(b, x) ? " cambia" : "") + '"><span class="nomc">' + esc(c) + "</span>" + valor(x, b) + "</div>"; }).join("") +
      (!(v.campos || []).length ? '<p class="tz-vacio">Sin campos.</p>' : "") + "</div>";
  }

  // el texto de la casilla i de una columna de una tabla, como lo escribe MATLAB
  function casillaTabla(col, i) {
    if (!col) return "";
    if (col.c === "string") return col.v && col.v[i] !== undefined ? (col.v[i] === "<missing>" ? "<missing>" : '"' + col.v[i] + '"') : "";
    if (col.c === "cell") return col.el && col.el[i] ? (col.el[i].c === "char" ? "{'" + (col.el[i].v[0] || "") + "'}" : "{" + dice(col.el[i]) + "}") : "";
    if (col.c === "char") return col.v && col.v[i] !== undefined ? "'" + col.v[i] + "'" : "";
    if (col.c === "logical" && col.tam[1] === 1) return col.v && col.v[i] !== undefined ? (col.v[i] === "1" ? "true" : "false") : "";   // como en la ventana de comandos
    if (col.vc && col.tam[1] > 1) {        // una variable con varias columnas: la fila entera
      const f = col.tam[0]; return Array.from({ length: col.tam[1] }, (_, j) => col.v[i + j * f]).join("  ");
    }
    if (col.vc) return col.v[i] !== undefined ? (col.v[i].length <= 7 ? col.v[i] : col.vc[i]) : "";
    return col.v && col.v[i] !== undefined ? col.v[i] : "";
  }
  function tabla(v, a) {
    const cols = v.cols || [], els = v.el || [], h = v.tam[0];
    if (!els.length && !cols.length) return '<div class="otro">' + esc(v.texto) + "</div>";
    const ac = a && a.c === "table" ? Object.fromEntries((a.cols || []).map((c, j) => [c, a.el[j]])) : null;
    const misma = a && a.c === "table" && a.tam[0] === h;
    let html = '<div class="tabla-m"><table class="tm"><thead><tr><th class="fila"></th>' +
      cols.map(c => '<th class="' + (ac && !ac[c] ? "cambia" : "") + '">' + esc(c) + "</th>").join("") + "</tr></thead><tbody>";
    const filasVis = Math.min(h, (els[0] && els[0].tam ? els[0].tam[0] : h));
    for (let i = 0; i < filasVis; i++) {
      html += '<tr><th class="fila">' + esc(v.filas ? v.filas[i] : String(i + 1)) + "</th>" + cols.map((c, j) => {
        const t = casillaTabla(els[j], i), b = misma && ac && ac[c] ? casillaTabla(ac[c], i) : null;
        return '<td class="' + (misma && ac && ac[c] && b !== t ? "cambia" : "") + '">' + esc(t) + "</td>";
      }).join("") + "</tr>";
    }
    if (filasVis < h) html += '<tr><th class="fila"></th><td colspan="' + cols.length + '">… y ' + (h - filasVis) + " filas más</td></tr>";
    return html + "</tbody></table></div>";
  }

  function valor(v, a) {
    if (v.objeto) return objeto(v, a);
    if (v.c === "table") return tabla(v, a);
    if (v.c === "cell") return celda(v, a);
    if (v.c === "struct") return estructura(v, a);
    if (v.c === "char") return letras(v, a);
    if (v.c === "string" && esEscalar(v)) return '<span class="escalar">' + esc(corto(v)) + "</span>";
    if ((v.vc || v.c === "string") && esEscalar(v))
      return '<span class="escalar" title="' + esc(v.v[0]) + '">' + esc(corto(v)) + "</span>" + (masCifras(v) ? '<span class="exacto">guardado: ' + code(v.v[0]) + "</span>" : "");
    if (v.vc && numel(v) === 0) return '<div class="otro">[] — vacío</div>';
    if (v.vc || v.c === "string") return celdas(v, a);
    return '<div class="otro">' + esc(v.texto) + "</div>";
  }

  function variables(est, orden, ant, d) {
    let html = "";
    for (const n of nombres(est, orden)) {
      const v = est[n], a = ant && ant[n];
      const cambio = ant && (!a || !igual(a, v));
      const comp = C.compartir ? companeras(k, d || 0, n).map(x => x.replace(/<[^>]+>/g, "")) : [];
      const mf = mismosFuera(k, d || 0, n).map(x => x.replace(/<[^>]+>/g, ""));
      html += '<div class="vec' + (cambio ? " cambia" : "") + '"><div class="vec-cab"><span class="nom">' + esc(n) + '</span><span class="tipo" title="' + esc(CLASES[v.c] || v.c) + '">' + esc(v.c) + '</span><span class="tam">' + tamTxt(v) + "</span></div>" +
        (comp.length ? '<span class="comparte">comparte memoria con ' + esc(yLista(comp)) + "</span>" : "") +
        (mf.length ? '<span class="mismo">el mismo objeto que ' + esc(yLista(mf)) + "</span>" : "") + valor(v, a) + "</div>";
    }
    return html;
  }

  function memoria(p, prev) {
    const est = p.estado || {}, M = p.marcos || [];
    let html = "";
    if (p.tipo === "condicion") {
      const lt = sinCom(L[p.linea - 1] || ""), c = condDe(lt), cv = conValores(c, E(p));
      html += '<div class="tz-cond"><span>' + esc(c) + "</span>" + (cv !== c ? '<span style="color:var(--banda)">' + esc(cv) + "</span>" : "") +
        '<span class="res ' + (p.cumple === 1 ? "si" : "no") + '">' + (p.cumple === 1 ? "verdadera" : "falsa") + "</span></div>";
    }
    const hay = nombres(est, p.orden).length;
    if (M.length) html += '<span class="tz-ambito">Programa principal</span>' + (hay ? "" : '<p class="tz-vacio">Sin variables.</p>');
    else if (!hay) html += '<p class="tz-vacio">Todavía no hay ninguna variable.</p>';
    html += variables(est, p.orden, prev && antesDe(prev, { estado: est }).est, 0);
    M.forEach((m, i) => {
      const activo = i === M.length - 1, ant = prev ? antesDe(prev, { marcos: M.slice(0, i + 1) }).est : null;
      html += '<div class="marco' + (activo ? " activo" : "") + '"><div class="marco-cab"><span>' + esc(cabecera(m)) + '</span><span class="que">' +
        (activo ? "llamada en curso" : "esperando a " + esc(M[i + 1].nombre)) + '</span></div><span class="marco-padre">llamada desde la línea <b>' + m.desde + "</b></span>" +
        (nombres(m.vars, m.orden).length ? variables(m.vars, m.orden, prev && prev.tipo !== "inicio" ? ant : null, i + 1) : '<p class="tz-vacio">Sin variables.</p>') +
        (activo && p.tipo === "devuelve" ? (p.salidas || []).slice(0, Math.max(m.nargout, 1)).filter(n => m.vars[n]).map(n => '<span class="devuelve">devuelve ' + esc(n) + " = " + esc(dice(m.vars[n])) + "</span>").join("") : "") + "</div>";
    });
    if (p.tipo === "error") html += '<div class="tz-error"><b>Error de MATLAB</b><br><span class="txt">' + esc(p.error) + "</span></div>";
    return html;
  }

  // Copia al escribir (capítulo 18, con "compartir": true): qué variables comparten memoria en cada paso.
  // Una clave es «ámbito:nombre» (0, el programa principal; 1, 2…, las llamadas abiertas). Dos claves con
  // el mismo número de grupo comparten las casillas: b = a, o un argumento que la función aún no ha tocado.
  const compartible = v => v && !v.handle && v.c !== "function_handle" && (numel(v) > 1 || ["struct", "cell", "table"].includes(v.c));
  const ambito = (x, d) => d === 0 ? (x.estado || {}) : ((x.marcos || [])[d - 1] || {}).vars || {};
  function argumentosDe(m) {
    const lc = sinCom(L[m.desde - 1] || ""), i = lc.search(new RegExp("\\b" + m.nombre + "\\s*\\("));
    if (i < 0) return [];
    let nivel = 0, j0 = lc.indexOf("(", i), j = j0;
    for (; j < lc.length; j++) { if ("([{".includes(lc[j])) nivel++; else if (")]}".includes(lc[j]) && --nivel === 0) break; }
    return argsTop(lc.slice(j0 + 1, j));
  }
  const GR = [new Map()];
  if (C.compartir) {
    let sig = 1;
    for (let i = 1; i < P.length; i++) {
      const p = P[i], a = P[i - 1], G = new Map(GR[i - 1]), d = (p.marcos || []).length;
      for (const key of [...G.keys()]) if (+key.split(":")[0] > d) G.delete(key);
      if (p.tipo === "llamada") {
        for (const key of [...G.keys()]) if (+key.split(":")[0] === d) G.delete(key);
        const m = p.marcos[d - 1], fuera = ambito(p, d - 1), args = argumentosDe(m);
        (m.orden || []).forEach((par, j) => {
          const t = (args[j] || "").trim();
          if (/^[A-Za-z]\w*$/.test(t) && compartible(fuera[t]) && compartible(m.vars[par])) {
            const kf = (d - 1) + ":" + t; if (!G.has(kf)) G.set(kf, sig++);
            G.set(d + ":" + par, G.get(kf));
          }
        });
      } else {
        // en cada ámbito que sigue abierto, lo que cambia deja de compartir
        for (let e = 0; e <= d; e++) {
          const ahora = ambito(p, e), antes = e === d ? antesDe(a, p).est : ambito(a, e);
          for (const n of new Set([...Object.keys(ahora), ...Object.keys(antes)])) if (!igual(ahora[n], antes[n])) G.delete(e + ":" + n);
        }
        const lt = sinCom(L[p.linea - 1] || ""), cp = lt.match(/^([A-Za-z]\w*)\s*=\s*([A-Za-z]\w*)\s*;?$/), est = ambito(p, d);
        if (p.tipo === "linea" && cp && cp[1] !== cp[2] && compartible(est[cp[1]]) && est[cp[2]] && igual(est[cp[1]], est[cp[2]])) {
          const km = d + ":" + cp[2]; if (!G.has(km)) G.set(km, sig++);
          G.set(d + ":" + cp[1], G.get(km));
        }
      }
      GR.push(G);
    }
  }
  // con quién comparte memoria una variable en el paso i (nombres, y de qué ámbito si es otro)
  function companeras(i, d, n) {
    const G = GR[i] || new Map(), g = G.get(d + ":" + n);
    if (g === undefined) return [];
    const M = P[i].marcos || [];
    return [...G].filter(([key, x]) => x === g && key !== d + ":" + n).map(([key]) => {
      const [e, m] = key.split(":");
      return +e === d ? code(m) : code(m) + (+e === 0 ? " (la del programa principal)" : " (la de dentro de " + code(M[+e - 1].nombre) + ")");
    });
  }
  const yLista = xs => xs.length < 2 ? xs.join("") : xs.slice(0, -1).join(", ") + " y " + xs[xs.length - 1];
  function narraCompartir(i) {
    if (!C.compartir || i === 0) return "";
    const p = P[i], a = P[i - 1], d = (p.marcos || []).length;
    if (p.tipo === "llamada") {
      const m = p.marcos[d - 1], dentro = (m.orden || []).filter(n => companeras(i, d, n).length);
      return dentro.length ? " Pero MATLAB <b>no copia todavía</b> las casillas: " + yLista(dentro.map(n => code(n) + " comparte la memoria de " + yLista(companeras(i, d, n)))) + ". Mientras la función solo lea, no hace falta más; la copia llegará si escribe." : "";
    }
    if (p.tipo !== "linea") return "";
    const lt = sinCom(L[p.linea - 1] || ""), ahora = E(p), antes = antesDe(a, p).est;
    let txt = "";
    for (const n of Object.keys(ahora)) {
      if (!antes[n] || igual(ahora[n], antes[n])) continue;
      const eran = companeras(i - 1, d, n), son = companeras(i, d, n);
      if (son.length && !eran.length) txt += " MATLAB <b>no copia</b> las casillas: " + code(n) + " comparte la memoria de " + yLista(son) + ".";
      if (!eran.length) continue;
      const escribe = new RegExp("^" + n + "\\s*[({.]").test(lt);
      txt += escribe
        ? " Hasta este paso, " + code(n) + " compartía la memoria de " + yLista(eran) + ". Para cambiar una parte, MATLAB tiene que hacer <b>ahora sí</b> la copia: es la <b>copia al escribir</b>. " + yLista(eran) + (eran.length === 1 ? " se queda" : " se quedan") + " con la memoria de antes, sin tocar."
        : " " + code(n) + " compartía la memoria de " + yLista(eran) + ", pero aquí <b>no se copia nada</b>: " + code(n) + " recibe un valor nuevo, en memoria nueva. " + yLista(eran) + (eran.length === 1 ? " se queda" : " se quedan") + " con la de antes.";
    }
    return txt;
  }

  // Handles (capítulo 19): el mismo objeto en dos ámbitos lleva el mismo hid
  function mismosFuera(i, d, n) {
    const x = ambito(P[i], d)[n];
    if (!x || x.hid === undefined) return [];
    const M = P[i].marcos || [], out = [];
    for (let e = 0; e <= M.length; e++) {
      if (e === d) continue;
      const est = ambito(P[i], e);
      for (const m of Object.keys(est)) if (est[m] && est[m].hid === x.hid) out.push(code(m) + (e === 0 ? " (la del programa principal)" : " (la de dentro de " + code(M[e - 1].nombre) + ")"));
    }
    return out;
  }
  function narraHandles(i) {
    if (i === 0) return "";
    const p = P[i], a = P[i - 1], d = (p.marcos || []).length;
    if (p.tipo === "llamada") {
      const m = p.marcos[d - 1], h = (m.orden || []).filter(n => mismosFuera(i, d, n).length);
      return h.length ? " Ojo: " + yLista(h.map(n => code(n) + " es un " + code("handle") + ": no es una copia, sino <b>el mismo objeto</b> que " + yLista(mismosFuera(i, d, n)))) + ". Lo que la función le haga se verá fuera." : "";
    }
    if (p.tipo !== "linea" || !d) return "";
    const ahora = E(p), antes = antesDe(a, p).est;
    const cambian = Object.keys(ahora).filter(n => antes[n] && ahora[n].hid !== undefined && !igual(ahora[n], antes[n]));
    const fuera = [...new Set(cambian.flatMap(n => mismosFuera(i, d, n)))];
    return fuera.length ? " Y " + yLista(fuera) + (fuera.length === 1 ? " cambia" : " cambian") + " a la vez: es el mismo objeto, no una copia." : "";
  }

  // Funciones anónimas (capítulo 20): la foto de las variables que usan, tomada al crearlas
  function fotoDe(i, n) {
    let j = i;
    while (j > 0 && igual(ambito(P[j], 0)[n], ambito(P[j - 1], 0)[n])) j--;
    if (j === 0 || (P[j].marcos || []).length) return null;
    const m = sinCom(L[P[j].linea - 1] || "").match(new RegExp("^" + n + "\\s*=\\s*@\\(([^)]*)\\)\\s*(.*?);?$"));
    if (!m) return null;
    const pars = m[1].split(",").map(x => x.trim()), antes = ambito(P[j - 1], 0), ids = [];
    for (const [, prev, id] of m[2].matchAll(/(\.?)\b([A-Za-z]\w*)\b/g))
      if (!prev && !pars.includes(id) && antes[id] && !ids.some(x => x[0] === id)) ids.push([id, antes[id]]);
    return { paso: j, ids };
  }
  // un valor dicho en la narración: un objeto de valor, con sus propiedades (una Caja con contenido = 1)
  const valorFoto = v => v.objeto && !v.handle && (v.campos || []).length
    ? "un objeto " + code(v.c) + " con " + v.campos.map((c, i) => code(c + " = " + dice(v.el[i]))).join(", ")
    : code(dice(v));
  function narraFoto(i) {
    if (i === 0 || P[i].tipo !== "linea" || (P[i].marcos || []).length) return "";
    const lt = sinCom(L[P[i].linea - 1] || ""), est = ambito(P[i], 0);
    const cre = lt.match(/^([A-Za-z]\w*)\s*=\s*@\(/);
    if (cre && est[cre[1]] && est[cre[1]].c === "function_handle") {
      const f = fotoDe(i, cre[1]);
      if (!f || !f.ids.length) return "";
      return " Se lleva una <b>foto</b> de " + yLista(f.ids.map(([id, v]) => code(id) + (v.handle ? ", que es un " + code("handle") + ": la foto guarda el asa, no el objeto" : (v.objeto ? ", que ahora es " : ", que ahora vale ") + valorFoto(v)))) +
        (f.ids.some(([, v]) => !v.handle) ? ". Si después cambia, " + code(cre[1]) + " no se entera." : ". Si el objeto cambia, " + code(cre[1]) + " lo verá.");
    }
    const ll = lt.match(/^(?:[A-Za-z]\w*\s*=\s*)?([A-Za-z]\w*)\s*\(/);
    if (ll && est[ll[1]] && est[ll[1]].c === "function_handle") {
      const f = fotoDe(i, ll[1]);
      if (!f) return "";
      const distintas = f.ids.filter(([id, v]) => !v.handle && est[id] && !igual(est[id], v));
      const asas = f.ids.filter(([, v]) => v.handle);
      return (distintas.length ? " " + code(ll[1]) + " usa " + yLista(distintas.map(([id, v]) => "la " + code(id) + " de su foto, que " + (v.objeto ? "es " : "vale ") + valorFoto(v) + ", aunque la " + code(id) + " de ahora " + (est[id].objeto ? "sea " : "valga ") + valorFoto(est[id]))) + "." : "") +
        (asas.length ? " Por el asa de su foto, " + code(ll[1]) + " llega " + yLista(asas.map(([id]) => "al objeto de " + code(id))) + " tal como está ahora." : "");
    }
    return "";
  }

  function pinta() {
    const p = P[k], prev = P[Math.max(0, k - 1)];
    el.querySelectorAll(".ln").forEach(n => n.classList.remove("hecha", "error", "espera"));
    (p.marcos || []).forEach(m => { const ln = el.querySelector('.ln[data-n="' + m.desde + '"]'); if (ln && m.desde !== p.linea) ln.classList.add("espera"); });
    if (p.linea) { const ln = el.querySelector('.ln[data-n="' + p.linea + '"]'); if (ln) { ln.classList.add("hecha"); if (p.tipo === "error") ln.classList.add("error"); } }
    if (p.tipo === "captura" && p.desde) { const ln = el.querySelector('.ln[data-n="' + p.desde + '"]'); if (ln) ln.classList.add("error"); }
    q(".tz-lin").textContent = p.linea ? "línea " + p.linea : "";
    q(".tz-narr").innerHTML = narra(p, prev) + narraCompartir(k) + narraHandles(k) + narraFoto(k);
    q(".tz-mem").innerHTML = memoria(p, k ? prev : null);
    const con = q(".tz-consola");
    // los avisos (Warning: …) van en su color y parten la línea, como los errores; el resto, tal cual
    con.textContent = "";
    (p.salida || "").replace(/^\n+/, "").split(/(Warning: [^\n]*(?:\n(?!\n)[^\n]*)*)/).forEach((t, i) => {
      if (!t) return;
      if (i % 2) { const s = document.createElement("span"); s.className = "aviso"; s.textContent = t; con.appendChild(s); }
      else con.appendChild(document.createTextNode(t));
    });
    if (p.tipo === "error") { const s = document.createElement("span"); s.className = "err"; s.textContent = (con.textContent ? "\n" : "") + p.error; con.appendChild(s); }
    if (hayFiguras) {
      const fg = q(".tz-fig"), img = q(".tz-img"), f = P[k].figura;
      fg.hidden = false;
      img.hidden = !f; q(".tz-fig-vacia").hidden = !!f;
      if (f && img.dataset.f !== f) { img.src = figURL(f); img.dataset.f = f; img.alt = "La figura después de la línea " + P[k].linea; }
      const cambia = f && k > 0 && P[k - 1].figura !== f;
      fg.classList.toggle("cambia", !!cambia);
      q(".tz-fig-sub").textContent = !f ? "" : cambia ? (P[k - 1].figura ? "cambia en este paso" : "se abre en este paso") : "sin cambios";
    }
    q(".tz-cuenta").textContent = "paso " + k + " de " + (P.length - 1);
    q(".tz-ant").disabled = k === 0; q(".tz-sig").disabled = k === P.length - 1;
    if (hayLlamadas) q(".tz-salta").disabled = finLlamada(k) === null;
    const filas = porLinea ? P.slice(1, k + 1).filter(x => x.tipo === "linea") : vueltas.filter(v => v.cierre <= k).map(v => P[v.cierre]);
    q(".tz-tabla").querySelector("tbody").innerHTML = filas.map((f, i) => '<tr class="' + (i === filas.length - 1 && P[k] === f ? "nueva" : "") + '"><td>' + (porLinea ? f.linea : i + 1) + "</td>" +
      cols.map(c => { const v = E(f)[c] || f.estado[c]; return "<td>" + esc(v ? corto(v) : "") + "</td>"; }).join("") + "</tr>").join("");
  }
  // «Saltar la llamada»: desde el paso en que empieza una llamada, al paso en que devuelve (o en que su marco se cierra)
  function finLlamada(i) {
    if (!P[i] || P[i].tipo !== "llamada") return null;
    const n = P[i].marcos.length;
    for (let j = i + 1; j < P.length; j++) {
      const m = (P[j].marcos || []).length;
      if (m < n || (m === n && P[j].tipo === "devuelve")) return j;
    }
    return null;
  }

  const para = () => { if (timer) { clearInterval(timer); timer = null; q(".tz-play").textContent = "Reproducir"; } };
  q(".tz-sig").addEventListener("click", () => { para(); if (k < P.length - 1) { k++; pinta(); } });
  q(".tz-ant").addEventListener("click", () => { para(); if (k > 0) { k--; pinta(); } });
  q(".tz-salta").addEventListener("click", () => { para(); const j = finLlamada(k); if (j !== null) { k = j; pinta(); } });
  q(".tz-reset").addEventListener("click", () => { para(); k = 0; pinta(); });
  if (!hayLlamadas) q(".tz-salta").remove();
  q(".tz-teclas").textContent = "→ paso · ← atrás · " + (hayLlamadas ? "S saltar la llamada · " : "") + "P reproducir · Inicio reiniciar · Esc salir";
  q(".tz-play").addEventListener("click", () => {
    if (timer) return para();
    if (k === P.length - 1) k = 0;
    q(".tz-play").textContent = "Pausa";
    timer = setInterval(() => { if (k >= P.length - 1) return para(); k++; pinta(); }, 1100);
  });
  // Proyectar: a pantalla completa con letra grande; teclado o mando de presentaciones (Av Pág / Re Pág)
  const raiz = q(".tz"), proy = q(".tz-proy");
  raiz.tabIndex = -1;
  const proyectando = () => ((raiz.getRootNode().fullscreenElement || document.fullscreenElement) === raiz);
  if (!document.fullscreenEnabled || !raiz.requestFullscreen) proy.remove();
  else proy.addEventListener("click", () => { if (proyectando()) document.exitFullscreen(); else raiz.requestFullscreen().then(() => raiz.focus()).catch(() => {}); });
  const alCambiarPantalla = () => { const on = proyectando(); proy.setAttribute("aria-pressed", on ? "true" : "false"); proy.textContent = on ? "Salir de la proyección" : "Proyectar"; };
  document.addEventListener("fullscreenchange", alCambiarPantalla);
  raiz.addEventListener("keydown", e => {
    if (e.target.matches && e.target.matches("input, textarea, select")) return;
    const acciones = { ArrowRight: ".tz-sig", PageDown: ".tz-sig", ArrowLeft: ".tz-ant", PageUp: ".tz-ant", Home: ".tz-reset", s: ".tz-salta", S: ".tz-salta", p: ".tz-play", P: ".tz-play", f: ".tz-proy", F: ".tz-proy" };
    const b = acciones[e.key] && q(acciones[e.key]);
    if (b && !e.ctrlKey && !e.metaKey && !e.altKey) { e.preventDefault(); b.click(); }
  });
  pinta();
  return () => { para(); document.removeEventListener("fullscreenchange", alCambiarPantalla); };
}

export default { render };
