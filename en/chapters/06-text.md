---
title: "Text: char and string"
subtitle: Two ways of storing words
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

There are two ways to store a word. One is like Scrabble tiles, one letter on each tile, laid out in a row: you can remove one, change it or read them backward. The other is like a label written all at once: the whole text is a single thing, which you stick on, compare or swap for another.

## The question

How does MATLAB store a name or a sentence? And why are there two classes of text that are written almost the same way but don't behave the same way?

## The idea

MATLAB has two classes for text:

- A **`char`** is written between single quotes, `'Lucía'`, and it is a **vector of characters**: a row with one box per letter. Everything you know about vectors applies to it. `numel` counts the letters, `name(1)` is the first one, and `[a b]` joins two pieces of text.
- A **`string`** is written between double quotes, `"Lucía"`, and it stores the whole text as **a single element**: it is 1×1, however many letters it has. You join strings with `+`, compare them with `==` and group them into vectors of text, `["March" "August"]`, one box per word.

The `char` is the original, the one that has always been there, and most of the older functions use it. The `string` arrived in version R2016b, and since R2017a you've been able to write it with double quotes. MATLAB's text functions accept both classes, and the newer ones work mostly with `string`.

:::{important} Look at the size
`'sun'` is 1×3, and `"sun"` is 1×1. That is the whole difference, and all the others come from it. With a `char`, operations go **letter by letter**, as with any vector. With a `string`, they go **text by text**. The viewers show a `char` as a row of boxes, one per character, and a `string` as a single box.
:::

## Building it

### 1 · A char is a row of letters

:::{tip} Predict
`name` is `'Lucía'`. What does `name(end:-1:1)` give? What about `double(name)`?
:::

```matlab
name = 'Lucía';
n = numel(name)
initial = name(1)
backward = name(end:-1:1)
codes = double(name)
name(1) = 'l'
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-1.json","config":{"etiqueta":"char · boxes · codes","idea":"A char is a vector: each character has its own box, with its number. You read it, go through it backward and change it like any vector. Internally, each character is a number, its code.","titulo":"Lucía, letter by letter"}}
```

`name` has **5** boxes, one per letter, including the `í` with its accent. `name(1)` is `'L'`, which is also a `char`, of size 1×1. `name(end:-1:1)` goes through the boxes from the end to the beginning and gives `'aícuL'`: it is the same index you used with vectors of numbers.

`double(name)` shows what is inside. Each character is stored as a number, its **code**: `L` is 76, `u` is 117 and `í` is 237. These are the codes of Unicode, the table shared by almost every computer in the world. And since a `char` is a vector, you can change a single box: `name(1) = 'l'` turns it into `'lucía'`.

### 2 · Joining and comparing chars

:::{tip} Predict
What does `'sun' == 'son'` give? What about `'sun' == 'moon'`?
:::

```matlab
a = 'sun';
b = 'moon';
both = [a ' & ' b]
same = strcmp(a, b)
letter = a == 'son'
a == b
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-2.json","config":{"etiqueta":"[a b] · strcmp · == letter by letter","idea":"Square brackets join two chars into a longer one. strcmp compares the whole texts. == compares letter by letter, as with vectors, and that is why it fails with texts of different lengths.","titulo":"Comparing letter by letter"}}
```

The square brackets join the three pieces into a 1×10 `char`, `'sun & moon'`: a space is a character too, and it takes up its own box. `strcmp(a, b)` compares the **whole** texts and gives a single `logical`, 0, because they aren't equal.

`a == 'son'` does something else: it compares **letter by letter**, just as `grades >= 5` compared number by number, and gives `[1 0 1]`. The first and third letters match; the middle one doesn't. That is why `a == b` is an error: `'sun'` has 3 boxes and `'moon'` has 4, and MATLAB doesn't know how to pair them up. The message, *Arrays have incompatible sizes for this operation.*, is the same one you get with two vectors of numbers of different sizes. To ask whether two `char`s are equal, always use `strcmp`.

### 3 · A string is a whole text

```matlab
s = "sun";
t = "moon";
both = s + " & " + t
n = strlength(both)
numel(both)
same = s == t
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-3.json","config":{"etiqueta":"string · + · strlength","idea":"A string is 1×1: the whole text is a single element. + sticks texts together, == compares them whole, and strlength counts the letters, because numel counts elements and gives 1.","titulo":"One box for the whole text"}}
```

With `string`, `+` **sticks** the texts together: `both` is `"sun & moon"`. And `==` compares the whole texts, even if they have different lengths: `s == t` is 0, with no error at all.

But be careful when counting. `numel(both)` is **1**, because `both` is a single element, one text. To find out how many characters it has, use `strlength`, which gives 10. With a `char`, `numel` and `strlength` give the same thing.

### 4 · Several texts: a string vector

```matlab
words = ["March" "August" "September"];
second_one = words(2)
lengths = strlength(words)
short_ones = words(strlength(words) <= 6)
capitals = upper(words)
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-4.json","config":{"etiqueta":"string vector · masks","idea":"A string vector has one box per word, each with its own length. You index it and filter it with masks like any vector, and the text functions work on all the boxes at once.","titulo":"One box per word"}}
```

`words` is 1×3: three boxes, one per month, even though each word has a different length. `words(2)` is `"August"`, a whole `string`. `strlength(words)` gives the length of each one, `[5 6 9]`, and with that mask you keep the words with 6 letters or fewer: `["March" "August"]`. `upper` puts them all in uppercase at once, just as `* 2` doubled all the numbers in a vector.

You can't do this with `char`. A `char` vector is **one** word, and there is no way to put three words of different lengths in a row.

### 5 · Numbers and text

:::{tip} Predict
Which number does `str2double("3,5")` give: 3.5, 35 or `NaN`?
:::

```matlab
grade = 7.25;
sentence = "The grade: " + grade
c = ['The grade: ' num2str(grade)]
t = sprintf('The grade: %.3f', grade)
x = str2double("3.5")
y = str2double("3,5")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-5.json","config":{"etiqueta":"+ · num2str · sprintf · str2double","idea":"With a string, + converts the number to text and sticks it on. With a char, the number is converted first, with num2str or sprintf. str2double makes the trip back, from text to number.","titulo":"From number to text and back"}}
```

With a `string`, `+` converts the number to text automatically: `sentence` is `"The grade: 7.25"`. With a `char`, you have to convert the number first, with `num2str`. And `sprintf` writes it in whatever format you ask for: `%.3f` is a number with three decimal places, so `t` is `'The grade: 7.250'`. It is the same format as `fprintf`'s, but instead of printing in the Command Window, it stores the text.

`str2double` goes the other way: `"3.5"` gives the number 3.5. But `"3,5"` gives **35**: MATLAB uses a point for decimals, and it reads the comma as the thousands separator, as in 1,000. If your data comes from a country that writes decimals with a comma, as Spain does, you have to change the commas to decimal points first.

### 6 · Splitting, searching and replacing

```matlab
sentence = "my bird eats berries";
words = split(sentence)
n = numel(words)
has_it = contains(sentence, "bird")
new_one = replace(sentence, "bird", "horse")
another = join(flip(words), " ")
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-6.json","config":{"etiqueta":"split · contains · replace · join","idea":"split cuts the sentence at the spaces and gives a column vector, one box per word. contains searches, replace changes, and join sticks the words back together.","titulo":"The sentence, in pieces"}}
```

`split` cuts the sentence at the spaces and gives **four** words, in a **column** vector, 4×1. `contains` asks whether a piece of text appears and gives 1, `replace` changes `"bird"` to `"horse"`, and `join` sticks the pieces back together with whatever separator you give it. With `flip`, the words in reverse order make `"berries eats bird my"`.

These functions also accept a `char`, but then the result takes a different form. `split('my bird eats berries')`, with single quotes, can't return a vector of `char`, because one `char` can't store four words of different lengths: it returns the pieces in a **cell array**, the class you will meet in the chapter *Cells and structures*. That is one more reason to work with `string`.

::::{div}
:class: afondo
### 7 · The traps of char

The fact that a `char` is a vector of numbers has some surprising consequences.

```matlab
c = 'ab' + 1
s = "ab" + 1
empty_c = ''
empty_s = ""
m = ['one'; 'two']
r = ['one'; 'four']
```

```{anywidget} ../widgets/traza-m.mjs
{"archivo":"datos/trazas/06-text-7.json","config":{"etiqueta":"in depth · char is a number","idea":"Adding 1 to a char adds 1 to each code, and gives numbers. An empty char is 0×0; an empty string is 1×1. Several rows of char form a matrix, and they must all have the same length.","titulo":"When text is a number"}}
```

`'ab' + 1` doesn't stick a `1` on the end: it adds 1 to each code, 97 and 98, and gives `[98 99]`, two `double` numbers. With a `string`, `"ab" + 1` is `"ab1"`. This is the most common mistake with `char`: adding instead of joining.

An empty `char`, `''`, is 0×0: it has no boxes at all. An empty `string`, `""`, is 1×1: it is **one** text, which has no letters. That is why `isempty("")` is false, even though `strlength("")` is 0.

With semicolons, several `char`s form a **matrix** of characters, one word per row: `m` is 2×3. But all the rows have to have the same length, and `['one'; 'four']` gives the error *Dimensions of arrays being concatenated are not consistent.* Before `string` existed, lists of words were stored this way, padding the short ones with spaces, or in cell arrays, which come in the chapter *Cells and structures*. Today you use a `string` vector.
::::

:::{admonition} The same idea in three languages
:class: seealso
Text:

| | MATLAB | Python | Julia |
|---|---|---|---|
| A piece of text | `'sun'` (`char`) or `"sun"` (`string`) | `'sun'` or `"sun"`, both `str` | `"sun"` (`String`); `'s'` is a single character, `Char` |
| Join | `[a b]` or `s + t` | `s + t` | `s * t` |
| How many letters | `numel(c)` or `strlength(s)` | `len(s)` | `length(s)` |
| Equal? | `strcmp(a, b)` or `s == t` | `s == t` | `s == t` |
| Split at the spaces | `split(s)` | `s.split()` | `split(s)` |
| Change one letter | `c(1) = 'S'` works | error: you can't | error: you can't |

In Python and in Julia, you can't change a string in place: to change one letter, you build a new string. A MATLAB `char`, on the other hand, can be changed, because it is a vector like any other.
:::

## Connections

- A `char` is a vector, so everything in the chapters *Vectors* and *Indices, masks and find* applies to it: `end`, `:`, masks and `find`. A `string` vector is one too, made of words instead of letters.
- `sprintf` and `fprintf` share their formats: `%d`, `%.2f`, `%s` and `\n`. You will use them to print results throughout the book.
- The tables in the chapter *Tables* store their text columns as `string` vectors, and reading a data file very often starts with `split` and `str2double`.

## What is still missing

A `string` vector stores several words in a row. But real-world data doesn't come in a row: a class has students and exams, an image has rows and columns of pixels, a system of equations has coefficients in a table. How do you work with two-dimensional data in MATLAB? After all, MATLAB's name comes from *MATrix LABoratory*. That is the next chapter, *Matrices*.

## Exercises

1. **The initials.** With `name = 'Ada Lovelace'`, get the initials, `'AL'`, with a single index.

2. **Trace by hand.** What do `['ab' 'cd']` and `["ab" "cd"]` give? What class and size is each result?

3. **Palindromes.** Write a function `r = isPalindrome(c)` that says whether a `char` reads the same forward and backward. Try it with `'racecar'` and with `'raceway'`.

4. **Counting vowels.** How many vowels does `'education'` have? Count them with a mask and `sum`, without loops.

5. **The percent sign.** With `sprintf`, write the text `25% of 80 is 20`, with the three numbers as arguments. Hint: `%` has a special meaning in the format.

6. **The longest word.** What is the longest word in `"the sweet strawberry pie"`, and how many letters does it have? Use `split`, `strlength` and `max`.

::::{div}
:class: afondo
7. **Five plus one.** What does `'5' + 1` give? What about `"5" + 1`? And `str2double('5') + 1`?

8. **Empty or not?** What do `isempty('')`, `isempty("")` and `strlength("")` give? Explain why the first two don't agree.
::::

## Answers

1. `name([1 5])`: the `A` is in box 1 and the `L` in box 5, after the space.

2. `['ab' 'cd']` is `'abcd'`, a 1×4 `char`: the square brackets join the letters into a single row. `["ab" "cd"]` is a vector of two `string`s, 1×2: each text goes in its own box.

3. For example:

   ```matlab
   function r = isPalindrome(c)
       r = strcmp(c, c(end:-1:1));
   end
   ```

   `isPalindrome('racecar')` gives `1`, and `isPalindrome('raceway')` gives `0`.

4. With `c = 'education'`, `sum(c == 'a' | c == 'e' | c == 'i' | c == 'o' | c == 'u')` gives `5`: e, u, a, i and o.

5. `sprintf('%d%% of %d is %d', 25, 80, 20)`. In a format, `%%` writes one `%`, because a single `%` starts a placeholder for a value.

6. `words = split("the sweet strawberry pie")` and `[n, i] = max(strlength(words))` give `n = 10` and `i = 3`: the word is `"strawberry"`, with 10 letters.

::::{div}
:class: afondo
7. `'5' + 1` gives `54`: the code of the character `5` is 53, and 1 is added to it. `"5" + 1` gives `"51"`, the text stuck together. And `str2double('5') + 1` gives `6`, which is what we wanted: the text is converted into a number first.

8. `isempty('')` is `1`, because `''` is 0×0, with no boxes. `isempty("")` is `0`, because `""` is 1×1: it has one element, a text with no letters. `strlength("")` is `0`.
::::
