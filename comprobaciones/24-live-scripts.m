% Capítulo 24 · Live Scripts: cada dato del texto, comprobado.
% (los archivos se escriben en una carpeta temporal; su ruta se escribe como BASE)
base = tempname; mkdir(base); antes = cd(base);
% 1–2 · un Live Script en texto plano, escrito a mano, se ejecuta como un script
writelines(["%[text] # Temperaturas de una semana"
    "%[text] Las máximas de cada día, en grados."
    "t = [14 16 15 19 21 18 17];"
    "%%"
    "%[text] ## La media y el día más caluroso"
    "media = mean(t)"
    "[maxima, dia] = max(t)"
    "%%"
    "%[text] ## La gráfica"
    "plot(t, ""-o"")"
    "xlabel(""Día"")"
    "ylabel(""°C"")"
    ""
    "%[appendix]{""version"":""1.0""}"
    "%---"], "temperaturas.m")
run("temperaturas.m")
close all force
% 5 · exportar, ejecutándolo antes (Run=true)
extension = dictionary(["markdown" "html" "latex" "pdf" "docx" "m" "ipynb"], [".md" ".html" ".tex" ".pdf" ".docx" ".m" ".ipynb"]);
for fmt = keys(extension)'
    destino = "salida_" + fmt + extension(fmt);
    try
        p = export("temperaturas.m", destino, Format=fmt, Run=true);
        [~, n, e] = fileparts(p);
        fprintf("%s: %s%s\n", fmt, n, e)
        fprintf("~ %d bytes\n", dir(p).bytes)
    catch err
        fprintf("%s: %s · %s\n", fmt, err.identifier, limpia24(err.message, base))
    end
    close all force
end
if isfile("salida_markdown.md"), disp(limpia24(fileread("salida_markdown.md"), base)), end
if isfile("salida_m.m"), disp(fileread("salida_m.m")), end
if isfile("salida_latex.tex"), t = fileread("salida_latex.tex"); contains(t, "\frac"), contains(t, "\section"), end
% una fórmula en una línea %[text], exportada a Markdown
writelines(["%[text] La media es $\\bar{t} = \\frac{1}{n} \\sum t_i$."
    "n = 7"
    ""
    "%[appendix]{""version"":""1.0""}"
    "%---"], "formula.m")
p = export("formula.m", "formula.md", Format="markdown", Run=true); disp(fileread(p))
% el archivo de origen, después de exportar: ¿ha cambiado? (export no guarda las salidas en él)
disp(fileread("temperaturas.m"))
% 3 · un control: el valor es un número en el código; la anotación, un comentario
writelines(["%[text] Mueve el deslizador para cambiar la frecuencia."
    "f = 3; %[control:slider:5c1e]{""position"":[5,6]}"
    "x = linspace(0, 1, 200);"
    "y = sin(2*pi*f*x);"
    "picos = sum(islocalmax(y))"
    ""
    "%[appendix]{""version"":""1.0""}"
    "%---"
    "%[control:slider:5c1e]"
    "%   data: {""defaultValue"":3,""label"":""Frecuencia"",""max"":10,""min"":1,""run"":""Section"",""runOn"":""ValueChanged"",""step"":1}"
    "%---"], "control.m")
run("control.m")
f, picos
% ¿por qué no contar cruces por cero? el cero exacto del principio cuenta como un cambio de signo
sum(diff(sign(y)) ~= 0), sum(y(1:end-1) .* y(2:end) < 0)
try
    p = export("control.m", "control.md", Format="markdown", Run=true);
    disp(limpia24(fileread(p), base))
catch err
    err.identifier, limpia24(err.message, base)
end
% 4 · ejecutar una sección dos veces
compras = [12 30 8]; total = 0;
for c = compras, total = total + c; end
total
for c = compras, total = total + c; end
total
% ejercicio 2
mean([6.5 8 4.5 7 9 5.5])
% A fondo · publish: el informe de un script de siempre
writelines(["%% Informe clásico"
    "% Un script normal, con secciones y comentarios."
    "v = 1:5;"
    "s = sum(v)"], "clasico.m")
try
    p = publish("clasico.m", "html");
    [~, n, e] = fileparts(p); fprintf("publish: %s%s\n", n, e)
    h = fileread(p); contains(h, "Informe clásico"), contains(h, "s =") && contains(h, "15")
catch err
    err.identifier, limpia24(err.message, base)
end
cd(antes);
rmdir(base, "s");

function r = limpia24(t, base)
r = strrep(string(t), base, "BASE");
r = strrep(r, matlabroot, "MATLABROOT");
end
