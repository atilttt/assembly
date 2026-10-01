program = newlines, function, { newlines, function },
          newlines, EOF ;

function = "(", [ parameters ], ")", "=>",
           IDENTIFIER, "(", return_type, ")", "=>",
           function_body ;

parameters = parameter, { ",", parameter } ;
parameter = IDENTIFIER, "(", type, ")" ;

type = "int" | "float" | "char" | "bool" ;
return_type = type | "void" ;

function_body = "{", newlines,
                { declaration, line_end },
                { statement, line_end },
                "}" ;

declaration = IDENTIFIER, "->", expression, "(", type, ")" ;

statement = assignment
          | output
          | call
          | if_statement
          | while_statement
          | return_statement
          | "bb" ;

assignment = IDENTIFIER, "->", expression ;

output = output_item, { ",", output_item }, "->",
         ("stdout" | "stderr") ;

output_item = expression | STRING_LITERAL ;

block = "{", newlines, { statement, line_end }, "}" ;

if_statement = "if", ":", expression, "->", block,
               { newlines, "|->", expression, "->", block },
               [ newlines, "->", block ] ;

while_statement = "while", ":", expression, "=>", block ;

return_statement = "return", [ expression ] ;

expression = sum, [ comparison_operator, sum ] ;

comparison_operator = "==" | "!=" | ">>" | "<<"
                    | ">>=" | "<<=" ;

sum = product, { ("+" | "-"), product } ;

product = unary, { ("*" | "/" | "%"), unary } ;

unary = "-", unary | primary ;

primary = IDENTIFIER
        | literal
        | call
        | "(", expression, ")" ;

literal = INT_LITERAL
        | FLOAT_LITERAL
        | CHAR_LITERAL
        | "true"
        | "false" ;

call = function_name, "(", [ arguments ], ")" ;

function_name = IDENTIFIER
              | "read_int"
              | "read_float"
              | "read_char"
              | "read_bool" ;

arguments = expression, { ",", expression } ;

newlines = { EOL } ;
line_end = EOL, { EOL } ;
