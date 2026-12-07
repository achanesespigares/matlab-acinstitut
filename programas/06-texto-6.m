frase = "el gato come pescado";
palabras = split(frase)
n = numel(palabras)
tiene = contains(frase, "gato")
nueva = replace(frase, "gato", "perro")
otra = join(flip(palabras), " ")
