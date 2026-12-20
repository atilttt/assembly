# Грамматика ATL

Квадратные скобки означают «можно пропустить», фигурные — «можно повторить сколько угодно раз».

```ebnf
program   = { command, EOL }, [ command ], EOF ;

command   = function | statement_without_return ;

function  = "int", IDENTIFIER, "(", [ parameters ], ")",
            ( ";" | [ EOL ], block ) ;

parameters = parameter, { ",", parameter } ;
parameter  = "int", IDENTIFIER ;

block     = "{", [ EOL ], { statement, EOL }, [ statement ], "}" ;

statement = return_statement | statement_without_return ;

statement_without_return =
            if_statement | while_statement | assign_statement | print_statement
          | prompt_statement ;

if_statement    = "if", "(", expression, ")", [ EOL ], block,
                  [ "else", [ EOL ], block ] ;
while_statement = "while", "(", expression, ")", [ EOL ], block ;
return_statement = "return", expression, ";" ;
assign_statement = IDENTIFIER, "->", expression ;
print_statement  = expression, "->", "stdout" ;
prompt_statement = STRING, "->", "stdin" ;

expression   = comparison ;
comparison   = sum, { comparison_op, sum } ;
sum          = term, { ("+" | "-"), term } ;
term         = value, { ("*" | "/"), value } ;
value        = INT_LITERAL
             | "stdin"
             | IDENTIFIER, [ "(", [ arguments ], ")" ] ;

arguments    = expression, { ",", expression } ;
comparison_op = "<" | ">" | "<=" | ">=" | "==" | "!=" ;
```

Приоритеты растут сверху вниз: сравнения слабее `+ -`, а `+ -` слабее `* /`. Операции одного уровня выполняются слева направо.

`return` разрешён только внутри тела функции. На верхнем уровне программы его быть не может. `else` должен идти сразу после `}` в той же строке; после самого `else` перевод строки перед `{` допустим.

`IDENTIFIER` — имя вида `temp2`. Первая буква от `a` до `z`, дальше такие же буквы или цифры. Слова `int`, `return`, `if`, `else`, `while`, `stdout` и `stdin` лексер узнаёт отдельно.

`STRING` — текст в двойных кавычках вместе с ними. Внутри не может быть перевода строки и нет экранирования: строка заканчивается на следующей `"`. Строка допустима только в `prompt_statement`, а `stdin` в выражении читает одно целое число со стандартного ввода. `prompt_statement` печатает строку без перевода строки и сам ввод не читает; чтобы прочитать число, после подсказки пишут отдельную команду вроде `x -> stdin`.

`INT_LITERAL` — одна или больше десятичных цифр. Минус перед цифрами входит в число, если перед ним не стоит значение (имя, число, `)`, `stdout` или `stdin`). Например, в `return -3;` получим число `-3`, в `x <= -2` — число `-2`, а в `5-2` или `cost(3,5)-2` минус означает вычитание. Унарного минуса как отдельной операции нет: для отрицания переменной пишут `0 - x`.

`EOL` — перевод строки, в которой были лексемы. Пустые строки, в том числе с пробелами и табами, лексер пропускает. В конце идёт `EOF`. У последней команды перевод строки по желанию. Скобок для группировки выражений нет.
