# Грамматика ATL

Квадратные скобки означают «можно пропустить», фигурные — «можно повторить сколько угодно раз».

```ebnf
program    = { command, EOL }, [ command ], EOF ;
command    = function | IDENTIFIER, "->", expression | expression, "->", "stdout" ;
function   = "int", IDENTIFIER, "(", [ parameters ], ")", (";" | [ EOL ], body) ;
parameters = parameter, { ",", parameter } ;
parameter  = "int", IDENTIFIER ;
body       = "{", [ EOL ], "return", expression, ";", [ EOL ], "}" ;
expression = product, { ("+" | "-"), product } ;
product    = value, { ("*" | "/"), value } ;
value      = INT_LITERAL | IDENTIFIER, [ "(", [ arguments ], ")" ] ;
arguments  = expression, { ",", expression } ;
```

`IDENTIFIER` — имя вида `temp2`. Первая буква от `a` до `z`, дальше такие же буквы или цифры. Слова `int`, `return` и `stdout` лексер узнаёт отдельно.

`INT_LITERAL` — одна или больше десятичных цифр. Минус перед цифрами входит в число в начале строки, после `return`, стрелки, знака операции, `(` или запятой. Например, в `return -3;` получим число `-3`, а в `return cost(3,5)-2;` минус означает вычитание.

`EOL` — перевод строки, в которой были лексемы. Пустые строки, в том числе с пробелами и табами, лексер пропускает. В конце идёт `EOF`. У последней команды перевод строки по желанию.
