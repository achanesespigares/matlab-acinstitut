% Capítulo 6 · Texto char y string: cada dato del texto, comprobado.
nombre = 'Lucía';
numel(nombre), size(nombre), class(nombre(1)), size(nombre(1))
nombre(end:-1:1), double(nombre)
nombre(1) = 'l'
size("Lucía"), size('sol'), size("sol")
a = 'sol'; b = 'luna';
juntos = [a ' y ' b], size(juntos)
strcmp(a, b), class(strcmp(a, b))
a == 'sal'
try, a == b, catch e, disp(e.identifier), disp(e.message), end
try, [1 2 3] == [1 2 3 4], catch e, disp(e.message), end
s = "sol"; t = "luna";
j = s + " y " + t, strlength(j), numel(j), s == t, numel(a), strlength(a)
dias = ["lunes" "martes" "miércoles"];
size(dias), dias(2), strlength(dias), dias(strlength(dias) <= 6), upper(dias)
nota = 7.25;
"Tu nota es " + nota
['Tu nota es ' num2str(nota)]
sprintf('Tu nota es %.3f', nota)
sprintf('%.1f', 7.25)
str2double("3.5"), str2double("3,5"), str2double('1,000'), str2double("abc")
frase = "el gato come pescado";
p = split(frase), size(p), class(p)
contains(frase, "gato"), replace(frase, "gato", "perro"), join(flip(p), " ")
q = split('el gato come pescado'); class(q)
'ab' + 1, class('ab' + 1), "ab" + 1
size(''), size(""), isempty(''), isempty(""), strlength("")
m = ['uno'; 'dos'], size(m)
try, r = ['uno'; 'tres'], catch e, disp(e.identifier), disp(e.message), end
% ejercicios
n2 = 'Ada Lovelace'; n2([1 5])
x1 = ['ab' 'cd'], size(x1), x2 = ["ab" "cd"], size(x2), class(x2)
espalindromo('reconocer'), espalindromo('reconocido')
c = 'murcielago'; sum(c == 'a' | c == 'e' | c == 'i' | c == 'o' | c == 'u')
sprintf('El %d %% de %d es %d', 25, 80, 20)
pal = split("el veloz murciélago hindú"); [nl, il] = max(strlength(pal)), pal(il)
'5' + 1, "5" + 1, str2double('5') + 1, double('5')

function r = espalindromo(c)
    r = strcmp(c, c(end:-1:1));
end
