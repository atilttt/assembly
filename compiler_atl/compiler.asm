global _start


section .bss
    Commands resd 1
    Params resd 1                    
    FileStart resd 1         ; Адрес файла сюда положим. Читать будем несколько раз, потому и делаем такую переменную аля
    PrevToken resd 1         ; Тип последнего прочитанного токена (а название токена у нас - это адрес строки-название, они описаны ниже)
    TempCreated resb 1       ; 
    AstMode resb 1           ; Флаг для работы либо парсера, либо лексера (--ast)
    FreeNode resd 1          ; Ну под node мы тут будем понимать адрес под узел дерева -> freenode адрес некс свободного места под хранение узла
    NodesEnd resd 1          ; конец памяти фринод догнал енднод тада гг усе
    FlowLabel resd 1         ; Счётчик меток для if/else/while
    Vars resd 1              ; Список уже объявленных переменных (чтобы не дублировать section .bss)
    InFunction resb 1        ; Флаг: сейчас разбираем тело функции (там можно return)


section .rodata
    AsmHeader db "global _start", 10
              db "section .bss", 10, 0
    AsmText   db "section .text", 10
              db "print_int:", 10
              db "            sub esp, 16", 10
              db "            lea ecx, [esp + 15]", 10
              db "            mov byte [ecx], 10", 10
              db "            mov esi, eax", 10
              db "            test eax, eax", 10
              db "            jns .digits", 10
              db "            neg eax", 10
              db "        .digits:", 10
              db "            mov ebx, 10", 10
              db "        .next:", 10
              db "            xor edx, edx", 10
              db "            div ebx", 10
              db "            add dl, '0'", 10
              db "            dec ecx", 10
              db "            mov [ecx], dl", 10
              db "            test eax, eax", 10
              db "            jnz .next", 10
              db "            test esi, esi", 10
              db "            jns .write", 10
              db "            dec ecx", 10
              db "            mov byte [ecx], '-'", 10
              db "        .write:", 10
              db "            lea edx, [esp + 16]", 10
              db "            sub edx, ecx", 10
              db "            mov ebx, 1", 10
              db "            mov eax, 4", 10
              db "            int 0x80", 10
              db "            add esp, 16", 10
              db "            ret", 10, 0
    ; read_int: один знаковый int32 из stdin, результат в eax.
    AsmReadInt db 'read_int:', 10
               db '    sub esp, 4', 10
               db '    mov ecx, esp', 10
               db '    xor edi, edi', 10
               db '    xor esi, esi', 10
               db '.skip:', 10
               db '    call .byte', 10
               db '    test eax, eax', 10
               db '    jz .bad', 10
               db "    cmp al, ' '", 10
               db '    je .skip', 10
               db '    cmp al, 9', 10
               db '    jb .sign', 10
               db '    cmp al, 13', 10
               db '    jbe .skip', 10
               db '.sign:', 10
               db "    cmp al, '-'", 10
               db '    jne .plus', 10
               db '    inc esi', 10
               db '    jmp .after_sign', 10
               db '.plus:', 10
               db "    cmp al, '+'", 10
               db '    jne .digit', 10
               db '.after_sign:', 10
               db '    call .byte', 10
               db '.digit:', 10
               db "    sub eax, '0'", 10
               db '    cmp eax, 9', 10
               db '    ja .bad', 10
               db '    imul edi, edi, 10', 10
               db '    jo .bad', 10
               db '    sub edi, eax', 10     ; накапливаем отрицательное: допустим и INT_MIN
               db '    jo .bad', 10
               db '    call .byte', 10
               db '    test eax, eax', 10
               db '    jz .done', 10
               db "    cmp al, ' '", 10
               db '    je .done', 10
               db '    cmp al, 9', 10
               db '    jb .digit', 10
               db '    cmp al, 13', 10
               db '    ja .digit', 10
               db '.done:', 10
               db '    mov eax, edi', 10
               db '    test esi, esi', 10
               db '    jnz .return', 10
               db '    neg eax', 10
               db '    jo .bad', 10
               db '.return:', 10
               db '    add esp, 4', 10
               db '    ret', 10
               db '.byte:', 10
               db '    mov eax, 3', 10
               db '    xor ebx, ebx', 10
               db '    mov edx, 1', 10
               db '    int 0x80', 10
               db '    cmp eax, -4', 10
               db '    je .byte', 10
               db '    test eax, eax', 10
               db '    js .bad', 10
               db '    jz .eof', 10
               db '    movzx eax, byte [ecx]', 10
               db '    test eax, eax', 10
               db '    jz .bad', 10
               db '.eof:', 10
               db '    ret', 10
               db '.bad:', 10
               db '    mov eax, 1', 10
               db '    mov ebx, 1', 10
               db '    int 0x80', 10, 0
    AsmRead db 'call read_int', 10, 0
    AsmPrintText db 'print_text:', 10
                 db '    mov eax, 4', 10
                 db '    mov ebx, 1', 10
                 db '    int 0x80', 10
                 db '    ret', 10, 0
    AsmRodataSection db 'section .rodata', 10, 0
    PromptDbPrefix db ': db "', 0
    PromptDbSuffix db '"', 10, 0
    AsmPromptAddress db 'mov ecx, ', 0
    AsmPromptLength db 10, 'mov edx, ', 0
    AsmPrintTextCall db 10, 'call print_text', 10, 0
    AsmFrame db ':', 10, 'push ebp', 10, 'mov ebp, esp', 10, 0
    AsmReturn db 'pop ebp', 10, 'ret', 10, 0
    AsmVariable db 'v_', 0
    AsmReserve db ' resd 1', 10, 0
    AsmParam db 'mov eax, [ebp + 8', 0
    AsmFour db ' + 4', 0
    AsmFunction db 'f_', 0
    AsmStart db '_start:', 10, 0
    AsmPrint db 'call print_int', 10, 0
    AsmStore db 'mov [v_', 0
    AsmStoreEnd db '], eax', 10, 0
    AsmExit db 'mov eax, 1', 10, 'xor ebx, ebx', 10, 'int 0x80', 10, 0
    AsmSuffix db '_', 0
    AsmLiteral db 'mov eax, ', 0
    AsmLoad db 'mov eax, [v_', 0
    AsmClose db ']', 10, 0
    AsmPush db 'push eax', 10, 0
    AsmOperands db 'mov ecx, eax', 10, 'pop eax', 10, 0
    AsmDivide db 'cdq', 10, 'idiv ecx', 10, 0
    AsmAdd db 'add eax, ecx', 10, 0
    AsmSubtract db 'sub eax, ecx', 10, 0
    AsmMultiply db 'imul eax, ecx', 10, 0
    AsmCall db 'call f_', 0
    AsmDrop db 'pop ecx', 10, 0
    AsmJumpZero db 'test eax, eax', 10, 'jz ', 0
    AsmJump db 'jmp ', 0
    AsmLabelColon db ':', 10, 0
    AsmStoreParam db 'mov [ebp + 8', 0
    AsmStoreParamEnd db '], eax', 10, 0
    AsmLess db 'xor edx, edx', 10, 'cmp eax, ecx', 10, 'setl dl', 10, 'mov eax, edx', 10, 0
    AsmLessEqual db 'xor edx, edx', 10, 'cmp eax, ecx', 10, 'setle dl', 10, 'mov eax, edx', 10, 0
    AsmGreater db 'xor edx, edx', 10, 'cmp eax, ecx', 10, 'setg dl', 10, 'mov eax, edx', 10, 0
    AsmGreaterEqual db 'xor edx, edx', 10, 'cmp eax, ecx', 10, 'setge dl', 10, 'mov eax, edx', 10, 0
    AsmEqual db 'xor edx, edx', 10, 'cmp eax, ecx', 10, 'sete dl', 10, 'mov eax, edx', 10, 0
    AsmNotEqual db 'xor edx, edx', 10, 'cmp eax, ecx', 10, 'setne dl', 10, 'mov eax, edx', 10, 0

    
    ; ================================ ТОКЕЕЕЕННННЫЫЫ ================================
    ; Все токены языка, к каждому привел по коментарию, поэтому будет видно кто за что отвечает
    ; все по байту, боше не нада
    ; везде завершающие нолики
        
    MyFile db "my_hello_world.atl", 0   ;  Если файл не передали, то в тупую даем my_hello_world.atl, не умею и не хочу крит ошибку ему ложить
    
    ; типы слов 
    NameToken db "IDENTIFIER ", 0       ;  Identifier - это имя перменной (токен отвечающий за имя переменной)
    IntToken db "INT_LITERAL ", 0       ;  INT_LITERAL - это само число (интовое) ну типа циферка
    TypeIntToken db "TYPE_INT ", 0      ;  TYPE_INT - это int (токен отвечающий за определения слово int)
    ReturnToken db "RETURN ", 0         ;  RETURN - это return (токен отв за return)
    IfToken db "IF ", 0                 ;  IF - ключевое слово if
    ElseToken db "ELSE ", 0             ;  ELSE - ключевое слово else
    WhileToken db "WHILE ", 0           ;  WHILE - ключевое слово while
    ; типы слов

    ; стрелка и арифм знаки
    ArrowToken db "ARROW ", 0           ;  ARROW - arrow - это стрелки
    PlusToken db "PLUS ", 0             ;  PLUS - токены сложения 
    MinusToken db "MINUS ", 0           ;  MINUS - токены вычитания
    StarToken db "STAR ", 0             ;  STAR -  умножение
    SlashToken db "SLASH ", 0           ;  SLASH - деление 
    ; стрелка и арифм знаки

    ; сравнения
    LessToken db "LESS ", 0
    GreaterToken db "GREATER ", 0
    LessEqualToken db "LESS_EQUAL ", 0
    GreaterEqualToken db "GREATER_EQUAL ", 0
    EqualToken db "EQUAL ", 0
    NotEqualToken db "NOT_EQUAL ", 0
    ; сравнения

    ;
    LeftParenToken db "LPAREN ", 0      ;  LPAREN - скобки там ниже круглые йоу
    RightParenToken db "RPAREN ", 0     ;  
    CommaToken db "COMMA ", 0           ;  COMMA - это запятульки
    LeftBraceToken db "LBRACE ", 0      ;  фигурные скибки
    RightBraceToken db "RBRACE ", 0     
    ;  
    
    SemicolonToken db "SEMICOLON ", 0   ;  запятульки и точки с запятульками
    StdinToken db "STDIN ", 0
    StdoutToken db "STDOUT ", 0
    StringToken db "STRING ", 0         ;  STDOUT - это stdout токен
    EndLine db "EOL", 0                 ;  конец строчечьки в конец строки вставлять будем
    EndFile db "EOF", 0                 ;  конец файличьки в конец файлика бахнем
    NewLine db 10, 0                    ;  и перевод строки

    ; Все токены языка, к каждому привел по коментарию, поэтому будет видно кто за что отвечает
    ; ================================ ТОКЕЕЕЕННННЫЫЫ ================================

    ; ================================ Все что связано с AST и тд ==========================
    ; здесь все просто, переменных нет (ну формально), короче обьясню преподу, а кто будет читать сами разберетесь)
    ; ну лан чуть чуть вам дам

    AstFlag db "--ast", 0 ; Строка --ast с нулём на конце. С ней в _start сравнивают первый аргумент.
    NodeKind   equ 0      ; адрес строки  
    NodeText   equ 4      ; адрес текста в памяти
    NodeLength equ 8      ; длина его соответственно 
    NodeChild  equ 12     ; адрес детины
    NodeNext   equ 16     ; как пел макан БРАТ
    NodeSize   equ 20     ; сами понимать должны

    ; А тут сосбственно дерево друзья (оно так описывается, так интернет глаголит)
    ; пример чтоб не плакали: x -> 5 eto: (assing x (int 5))
    ;                         x -> stdout eto: (stdout (name x)))

    ProgramKind db "program", 0
    DeclKind    db "declare", 0
    FuncKind    db "function", 0
    ParamKind   db "param", 0
    ReturnKind  db "return", 0
    AssignKind  db "assign", 0
    InputKind   db "stdin", 0
    PrintKind   db "stdout", 0
    BinaryKind  db "binary", 0
    CallKind    db "call", 0
    NameKind    db "name", 0
    NumberKind  db "int", 0
    IfKind      db "if", 0
    WhileKind   db "while", 0
    BlockKind   db "block", 0
    PromptKind  db "prompt", 0
    ExpectedMsg db "Ожидалось: ", 0
    FoundMsg    db ", получено: ", 0
    ValueMsg    db "число или имя", 0
    NoNodeSpace db "Не хватило памяти для AST", 10, 0
    AstOpen     db "(", 0
    AstClose    db ")", 0
    AstSpace    db " ", 0

    Signs db "+*/(),{};"                ;    
    SignCount equ $ - Signs             ;  
    SignTokens dd PlusToken, StarToken, SlashToken, LeftParenToken, RightParenToken
               dd CommaToken, LeftBraceToken, RightBraceToken, SemicolonToken       

    ; эт все для джейсона (не стетхема)
    ArrayName db "tokens.json", 0       ;  че куда выводим (токены сюда лезут, парсер от туда читает, ну почти)
    ArrayStart db '[', 10, 0            ;  
    ItemStart db '  "', 0               ;  
    ItemEnd db '",', 10, 0              ;  
    ArrayEnd db '"', 10, ']', 10, 0     ;  япоследний токен обрамляется так
    HexDigits db "0123456789abcdef"     ;  
    
    ;ERROR message
    BadName db "файл .atl иначе не канает", 10, 0         
    BadFile db "не любит читать компьютер (не получилось у него)", 10, 0                  
    BadChar db "Це шо: ", 0                             
    BadArray db "tokens.json error", 10, 0         
    BadWrite db "Не получилось напечатать токены", 10, 0            

; а вы смотрели мистер робот?
section .data
    AsmFlag db "--asm", 0
    TempName db ".tokens-"          ;   
    TempPid db "00000000.tmp", 0    ;   



section .text

;main(int argc[], char *argv[])

    _start:
        mov eax, [esp]
        dec eax                             
    
        
        test eax, eax

        jz .source

        lea ecx, [esp + 8]
        mov esi, [ecx]
        mov edi, AstFlag
        mov byte [AstMode], 1

    .check_flag:
        mov dl, [esi]
        cmp dl, [edi]

        jne .other_flag
        test dl, dl 

        jz .ast
        inc esi
        inc edi

        jmp .check_flag ; цунгцванг

    .other_flag:
        cmp byte [AstMode], 2

        je .no_flag
        mov byte [AstMode], 2
        mov esi, [ecx]
        mov edi, AsmFlag

        jmp .check_flag

    .no_flag:
        mov byte [AstMode], 0

        jmp .source

    .ast:
        add ecx, 4 ; find file .atl
        dec eax

    .source:
        call SOURCE_NAME            
        call MAP_FILE               
        cmp byte [AstMode], 0

        je .lexer
        call PARSE_PROGRAM          
        cmp byte [AstMode], 2

        jne .tree
        call GENERATE

        jmp .exit

    .tree:
        call PRINT_AST

        jmp .exit

    .lexer:
        call PRINT_TOKENS
        call SAVE_ARRAY

    .exit:
        mov eax, 1
        xor ebx, ebx
        int 0x80
;main(int argc[], char *argv[])



;source_name_function

    SOURCE_NAME:
            mov ebx, MyFile             ; --help  
            test eax, eax

            jz .done 
            cmp eax, 1

            jne .bad_name
            mov ebx, [ecx]
            mov ecx, ebx

        .find_end:
            cmp byte [ecx], 0

            je .check
            inc ecx 

            jmp .find_end ; цунгцванг
    
        .check:
            sub ecx, ebx
            cmp ecx, 4

            jb .bad_name
            cmp dword [ebx + ecx - 4], '.atl'

            jne .bad_name
            ret
    
        .bad_name:
            mov ecx, BadName

            jmp ERROR
    
        .done:
            ret 
;source_name_function

;map_file_function

    MAP_FILE:
            ;open
            mov eax, 5                  
            xor ecx, ecx
            int 0x80
            
            test eax, eax

            js .bad_file
            ;open

            mov edi, eax
                                   
            ;lseek
            mov eax, 19
            mov ebx, edi
            mov edx, 2
            xor ecx, ecx
            int 0x80
            test eax, eax

            js .bad_file
            ;lseek

            mov esi, eax
            mov ebp, eax

            jz .ready ; тут еще c test тянется                  
         
            mov ecx, eax  
	    
            ;mmap2(NULL, length, PROT_READ, MAP_PRIVATE, fd, 0) 
            mov eax, 192 
            xor ebx, ebx  ; а судьи кто?             
            mov edx, 1                 
            mov esi, 2                 
            xor ebp, ebp               
            int 0x80
            ;mmap2

            cmp eax, -4095

            jae .bad_file

            mov esi, eax
            lea ebp, [esi + ecx]                
        
        .ready:
            mov [FileStart], esi
            mov eax, 6                  ; mmap останется, дескриптор уже можно закрыть
            mov ebx, edi
            int 0x80

            ret

        .bad_file:
            mov ecx, BadFile

            jmp ERROR
;map_file_function



;reset_scan_function

    RESET_SCAN:
            mov esi, [FileStart]
            mov dword [PrevToken], EndLine
            ret
;reset_scan_function

;next_token_function

    NEXT_TOKEN:

        .skip:
            cmp esi, ebp

            je .eof
            mov edi, esi
            mov al, [esi]
            inc esi
            
	    cmp al, ' '

            je .skip
            
            cmp al, 9                   ; таб

            je .skip
            
            cmp al, 13                  ; \r 

            je .skip
            
            cmp al, 10

            je .newline
            
            cmp al, '-'

            je .dash

            cmp al, '"'

            je .string
            
            cmp al, '0'                 ; 48

            jb .sign
            
            cmp al, '9'

            jbe .number
            
            cmp al, 'a'

            jb .sign
            
            cmp al, 'z'

            ja .sign
            
            call READ_WORD

            jmp .done

        .number:
            call READ_NUMBER

            jmp .done

        .string:
            call READ_STRING

            jmp .done

        .dash:
            call READ_DASH

            jmp .done

        .sign:
            call READ_SIGN

            jmp .done

        .newline:
            cmp dword [PrevToken], EndLine

            je .skip                    ;цунгцванг
            mov ecx, EndLine

            jmp .marker

        .eof:
            mov ecx, EndFile

        .marker:
            mov edi, esi                

        .done:
            mov [PrevToken], ecx
            ret
;next_token_function

;read_word_function

    READ_WORD:

        .next:
            cmp esi, ebp

            je .classify
            
	    mov al, [esi]
            cmp al, 'a'

            jb .digit
            
            cmp al, 'z'

            ja .classify

            jmp .take

        .digit:
            cmp al, '0'

            jb .classify
            
            cmp al, '9'

            ja .classify

        .take:
            inc esi

            jmp .next

        .classify:
            mov ecx, NameToken
            mov edx, esi
            sub edx, edi
            cmp edx, 2

            je .check_if

            cmp edx, 3

            je .check_int

            cmp edx, 4

            je .check_else

            cmp edx, 5

            je .check_while
            
            cmp edx, 6                  ; кто назвал переменную stdout2, тот умен)

            jne .done
            
            cmp dword [edi], 'retu'

            je .check_return
            
            cmp dword [edi], 'stdo'

            jne .done
            
            cmp word [edi + 4], 'ut'

            jne .done
            mov ecx, StdoutToken
            ret

        .check_if:
            cmp word [edi], 'if'

            jne .done
            mov ecx, IfToken
            ret

        .check_else:
            cmp dword [edi], 'else'

            jne .done
            mov ecx, ElseToken
            ret

        .check_while:
            cmp dword [edi], 'stdi'
            jne .while_word
            cmp byte [edi + 4], 'n'
            jne .done
            mov ecx, StdinToken
            ret

        .while_word:
            cmp dword [edi], 'whil'

            jne .done
            cmp byte [edi + 4], 'e'

            jne .done
            mov ecx, WhileToken
            ret

        .check_int:
            cmp word [edi], 'in'

            jne .done
            
            cmp byte [edi + 2], 't'

            jne .done
            
            mov ecx, TypeIntToken
            ret

        .check_return:
            cmp word [edi + 4], 'rn'

            jne .done
            mov ecx, ReturnToken

        .done:
            ret
;read_word_function

;read_number_function

    READ_NUMBER:
            mov ecx, IntToken

        .next:
            cmp esi, ebp

            je .done
            
            mov al, [esi]
            cmp al, '0'

            jb .done
            
            cmp al, '9'

            ja .done
            
            inc esi

            jmp .next
        
	.done:
            ret
;read_number_function

;read_dash_function

    READ_DASH:
	    ; с минусами у нас свои приколы
            
	    mov ecx, MinusToken
            cmp esi, ebp

            je .done
            
            mov al, [esi]
            cmp al, '>'

            je .arrow
            
            cmp al, '0'

            jb .done
            
            cmp al, '9'

            ja .done
            
            mov edx, [PrevToken]       
            cmp edx, NameToken

            je .done
            
            cmp edx, IntToken

            je .done
            cmp edx, StdinToken
            je .done
            
            cmp edx, RightParenToken

            je .done
            
            cmp edx, StdoutToken

            je .done

            jmp READ_NUMBER
        
 	.arrow:
            inc esi
            mov ecx, ArrowToken

        .done:
            ret
;read_dash_function

;read_string_function

    READ_STRING:
            mov ecx, StringToken

        .next:
            cmp esi, ebp

            je .bad
            mov al, [esi]

            cmp al, 10

            je .bad

            cmp al, '"'

            je .done
            inc esi

            jmp .next

        .done:
            inc esi
            ret

        .bad:
            mov ebx, 2
            mov ecx, BadChar
            call WRITE_TEXT
            mov ecx, edi
            mov edx, 1
            call WRITE
            mov ecx, NewLine

            jmp ERROR
;read_string_function

;read_sign_function

    READ_SIGN:
            cmp al, '<'

            je .less

            cmp al, '>'

            je .greater

            cmp al, '='

            je .equal

            cmp al, '!'

            je .bang

            xor edx, edx

        .next:
            cmp al, [Signs + edx]

            je .found
            
	    inc edx
            cmp edx, SignCount

            jb .next

            jmp .bad

        .less:
            mov ecx, LessToken
            cmp esi, ebp

            je .done
            cmp byte [esi], '='

            jne .done
            inc esi
            mov ecx, LessEqualToken

            jmp .done

        .greater:
            mov ecx, GreaterToken
            cmp esi, ebp

            je .done
            cmp byte [esi], '='

            jne .done
            inc esi
            mov ecx, GreaterEqualToken

            jmp .done

        .equal:
            cmp esi, ebp

            je .bad
            cmp byte [esi], '='

            jne .bad
            inc esi
            mov ecx, EqualToken

            jmp .done

        .bang:
            cmp esi, ebp

            je .bad
            cmp byte [esi], '='

            jne .bad
            inc esi
            mov ecx, NotEqualToken

            jmp .done

        .bad:
            mov ebx, 2
            mov ecx, BadChar
            call WRITE_TEXT
            mov ecx, edi
            mov edx, 1
            call WRITE
            mov ecx, NewLine

            jmp ERROR
        
	.found:
            mov ecx, [SignTokens + edx * 4]

        .done:
            ret
;read_sign_function

;print_tokens_function

    PRINT_TOKENS:
            call RESET_SCAN
            mov ebx, 1
        
	.next:
            call NEXT_TOKEN
            call WRITE_TOKEN
            mov ecx, NewLine
            call WRITE_TEXT
            cmp dword [PrevToken], EndFile

	    jne .next

            ret
;print_tokens_function

;write_token_function

    WRITE_TOKEN:
            call WRITE_TEXT
            mov ecx, edi
            mov edx, esi
            sub edx, edi

            jnz WRITE
            ret
;write_token_function

;save_array_function

    SAVE_ARRAY:
            call OPEN_TEMP_ARRAY
            mov ecx, ArrayStart
            call WRITE_TEXT
            call RESET_SCAN

        .next:
            mov ecx, ItemStart
            call WRITE_TEXT
            call NEXT_TOKEN
            call WRITE_TOKEN
            cmp dword [PrevToken], EndFile

            je .last
            mov ecx, ItemEnd
            call WRITE_TEXT

            jmp .next

        .last:
            mov ecx, ArrayEnd
            call WRITE_TEXT
            mov eax, 6
            int 0x80
            test eax, eax

            js ARRAY_ERROR
            mov eax, 38
            mov ebx, TempName
            mov ecx, ArrayName
            int 0x80
            test eax, eax

            js ARRAY_ERROR
            mov byte [TempCreated], 0
            ret
;save_array_function

;open_temp_array_function

    OPEN_TEMP_ARRAY:
            mov eax, 20
            int 0x80
            mov edi, TempPid + 7
            mov ecx, 8

        .pid:
            mov edx, eax
            and edx, 15
            mov dl, [HexDigits + edx]
            mov [edi], dl
            shr eax, 4
            dec edi

            loop .pid
            mov eax, 5
            mov ebx, TempName
            mov ecx, 0o301
            mov edx, 0o644
            int 0x80
            test eax, eax

            js ARRAY_ERROR
            mov byte [TempCreated], 1
            mov ebx, eax
            ret
;open_temp_array_function

;write_text_function

    WRITE_TEXT:
            xor edx, edx

        .count:
            cmp byte [ecx + edx], 0

            je WRITE
            inc edx

            jmp .count
;write_text_function

;write_function

    WRITE:
            mov eax, 4
            int 0x80
            cmp eax, -4 ; прикол от прерывания, столкнулся разок

            je WRITE
            
	    test eax, eax

            jle .failed
            
	    add ecx, eax
            sub edx, eax

            jnz WRITE
            ret
	
        .failed:
            cmp ebx, 2

            je EXIT_FAILURE ; stdout 
            cmp byte [TempCreated], 1

            je ARRAY_ERROR
            mov ecx, BadWrite

            jmp ERROR
;write_function

;array_error_function

    ARRAY_ERROR:
            mov ecx, BadArray
;array_error_function

;error_function

    ERROR:
            mov ebx, 2
            call WRITE_TEXT
;error_function

;exit_failure_function

    EXIT_FAILURE:
            cmp byte [TempCreated], 0

            je .exit
            mov eax, 10
            mov ebx, TempName
            int 0x80
        
	.exit:
            mov eax, 1
            mov ebx, 1
            int 0x80
;exit_failure_function







;parse_program_function

    PARSE_PROGRAM:
            call RESET_SCAN
            call NEXT_TOKEN
            mov edx, ProgramKind
            call NEW_NODE
            push eax
            lea ebx, [eax + NodeChild]
        
	.command:
            cmp dword [PrevToken], EndFile

            je .done
            
	    call PARSE_COMMAND
            call APPEND_NODE
            cmp dword [PrevToken], EndFile

            je .done
            
	    mov edx, EndLine
            call EXPECT_TOKEN

            jmp .command
        
	.done:
            pop eax
            ret
;parse_program_function

;parse_command_function

    PARSE_COMMAND:
            cmp dword [PrevToken], TypeIntToken

            je PARSE_FUNCTION
;parse_command_function

;parse_statement_function

    PARSE_STATEMENT:
            cmp dword [PrevToken], StringToken

            je PARSE_PROMPT
            cmp dword [PrevToken], IfToken

            je PARSE_IF

            cmp dword [PrevToken], WhileToken

            je PARSE_WHILE

            cmp dword [PrevToken], ReturnToken

            jne .simple
            cmp byte [InFunction], 0

            je .bad_return

            jmp PARSE_RETURN

        .bad_return:
            mov edx, ValueMsg

            jmp SYNTAX_ERROR

        .simple:
	    call PARSE_EXPRESSION
            mov edx, ArrowToken
            call EXPECT_TOKEN
            cmp dword [PrevToken], StdoutToken

            je .print
            
	    mov edx, StdoutToken
            cmp dword [eax + NodeKind], NameKind

            jne SYNTAX_ERROR
            
	    mov dword [eax + NodeKind], AssignKind
            push eax
            call PARSE_EXPRESSION
            mov ecx, eax
            pop eax
            mov [eax + NodeChild], ecx 
	    ret

        .print:
            push eax
            call ADVANCE
            mov edx, PrintKind
            call NEW_NODE
            pop dword [eax + NodeChild]
            ret
;parse_statement_function

;parse_prompt_function

    PARSE_PROMPT:
            mov edx, PromptKind
            call TOKEN_NODE
            inc dword [eax + NodeText]
            sub dword [eax + NodeLength], 2
            push eax
            mov edx, ArrowToken
            call EXPECT_TOKEN
            mov edx, StdinToken
            call EXPECT_TOKEN
            pop eax
            ret
;parse_prompt_function

;parse_return_function

    PARSE_RETURN:
            call ADVANCE
            mov edx, ReturnKind
            call NEW_NODE
            push eax
            call PARSE_EXPRESSION
            pop ecx
            mov [ecx + NodeChild], eax
            push ecx
            mov edx, SemicolonToken
            call EXPECT_TOKEN
            pop eax
            ret
;parse_return_function

;parse_if_function

    PARSE_IF:
            call ADVANCE
            mov edx, LeftParenToken
            call EXPECT_TOKEN
            push ebx
            call PARSE_EXPRESSION
            push eax
            mov edx, IfKind
            call NEW_NODE
            pop ecx
            mov [eax + NodeChild], ecx
            lea ebx, [ecx + NodeNext]
            push eax
            mov edx, RightParenToken
            call EXPECT_TOKEN
            call OPTIONAL_EOL
            call PARSE_BLOCK
            call APPEND_NODE
            cmp dword [PrevToken], ElseToken

            jne .done
            call ADVANCE
            call OPTIONAL_EOL
            call PARSE_BLOCK
            call APPEND_NODE

        .done:
            pop eax
            pop ebx
            ret
;parse_if_function

;parse_while_function

    PARSE_WHILE:
            call ADVANCE
            mov edx, LeftParenToken
            call EXPECT_TOKEN
            push ebx
            call PARSE_EXPRESSION
            push eax
            mov edx, WhileKind
            call NEW_NODE
            pop ecx
            mov [eax + NodeChild], ecx
            lea ebx, [ecx + NodeNext]
            push eax
            mov edx, RightParenToken
            call EXPECT_TOKEN
            call OPTIONAL_EOL
            call PARSE_BLOCK
            call APPEND_NODE
            pop eax
            pop ebx
            ret
;parse_while_function

;parse_block_function

    PARSE_BLOCK:
            mov edx, LeftBraceToken
            call EXPECT_TOKEN
            call OPTIONAL_EOL
            mov edx, BlockKind
            call NEW_NODE
            push eax
            push ebx
            lea ebx, [eax + NodeChild]

        .loop:
            cmp dword [PrevToken], RightBraceToken

            je .done
            call PARSE_STATEMENT
            call APPEND_NODE
            cmp dword [PrevToken], RightBraceToken

            je .done
            mov edx, EndLine
            call EXPECT_TOKEN

            jmp .loop

        .done:
            mov edx, RightBraceToken
            call EXPECT_TOKEN
            pop ebx
            pop eax
            ret
;parse_block_function

;parse_function_function

    PARSE_FUNCTION:
            call ADVANCE
            mov edx, NameToken
            cmp [PrevToken], edx

            jne SYNTAX_ERROR

            mov edx, DeclKind
            call TOKEN_NODE
            push eax
            push ebx
            lea ebx, [eax + NodeChild]
            mov edx, LeftParenToken
            call EXPECT_TOKEN
            cmp dword [PrevToken], RightParenToken

            je .end_params

        .param:
            mov edx, TypeIntToken
            call EXPECT_TOKEN
            mov edx, NameToken
            cmp [PrevToken], edx

            jne SYNTAX_ERROR
            mov edx, ParamKind
            call TOKEN_NODE
            call APPEND_NODE
            cmp dword [PrevToken], CommaToken

            jne .end_params
            call ADVANCE

            jmp .param

        .end_params:
            mov edx, RightParenToken
            call EXPECT_TOKEN
            cmp dword [PrevToken], SemicolonToken

            jne .body

            call ADVANCE

            jmp .done

        .body:
            call OPTIONAL_EOL
            mov edx, LeftBraceToken
            call EXPECT_TOKEN
            mov byte [InFunction], 1
            call OPTIONAL_EOL

        .loop:
            cmp dword [PrevToken], RightBraceToken

            je .close
            call PARSE_STATEMENT
            call APPEND_NODE
            cmp dword [PrevToken], RightBraceToken

            je .close
            mov edx, EndLine
            call EXPECT_TOKEN

            jmp .loop

        .close:
            mov byte [InFunction], 0
            mov edx, RightBraceToken
            call EXPECT_TOKEN
            mov eax, [esp + 4]
            mov dword [eax + NodeKind], FuncKind

        .done:
            pop ebx
            pop eax
            ret
;parse_function_function

;parse_expression_function

    PARSE_EXPRESSION:
            xor ecx, ecx
;parse_expression_function

;parse_binary_function

    PARSE_BINARY:
            push ebx
            mov ebx, ecx
            call PARSE_VALUE

        .operator:
            mov edx, [PrevToken]
            xor ecx, ecx
            cmp edx, LessToken

            je .priority

            cmp edx, GreaterToken

            je .priority

            cmp edx, LessEqualToken

            je .priority

            cmp edx, GreaterEqualToken

            je .priority

            cmp edx, EqualToken

            je .priority

            cmp edx, NotEqualToken

            je .priority

            mov ecx, 1
            cmp edx, PlusToken

            je .priority

            cmp edx, MinusToken

            je .priority

            inc ecx
            cmp edx, StarToken

            je .priority

            cmp edx, SlashToken

            jne .done

        .priority:
            cmp ecx, ebx

            jb .done

            push ecx
            push eax
            mov edx, BinaryKind
            call TOKEN_NODE
            pop dword [eax + NodeChild]
            pop ecx
            push eax
            inc ecx
            call PARSE_BINARY
            mov edx, eax
            pop eax
            mov ecx, [eax + NodeChild]
            mov [ecx + NodeNext], edx

            jmp .operator

        .done:
            pop ebx
            ret
;parse_binary_function

;parse_value_function

    PARSE_VALUE:
            cmp dword [PrevToken], StdinToken
            jne .number
            call ADVANCE
            mov edx, InputKind
            jmp NEW_NODE

        .number:
            mov edx, NumberKind
            cmp dword [PrevToken], IntToken

            je TOKEN_NODE
            mov edx, ValueMsg
            cmp dword [PrevToken], NameToken

            jne SYNTAX_ERROR
            mov edx, NameKind
            call TOKEN_NODE
            cmp dword [PrevToken], LeftParenToken

            jne .done
            mov dword [eax + NodeKind], CallKind
            push eax
            push ebx
            lea ebx, [eax + NodeChild]
            call ADVANCE
            cmp dword [PrevToken], RightParenToken

            je .close

        .arg:
            call PARSE_EXPRESSION
            call APPEND_NODE
            cmp dword [PrevToken], CommaToken

            jne .close
            call ADVANCE

            jmp .arg

        .close:
            mov edx, RightParenToken
            call EXPECT_TOKEN
            pop ebx
            pop eax

        .done:
            ret
;parse_value_function

;new_node_function

    NEW_NODE:
            mov eax, [FreeNode]
            cmp eax, [NodesEnd]

            jne .ready
            push ebx
            xor ebx, ebx
            mov eax, 45
            int 0x80
            push eax
            mov ebx, eax
            add ebx, 1024 * NodeSize

            jc .no_space
            mov eax, 45
            int 0x80
            cmp eax, ebx

            jne .no_space
            mov [NodesEnd], eax
            pop eax
            pop ebx

        .ready:
            lea ecx, [eax + NodeSize]
            mov [FreeNode], ecx
            mov [eax + NodeKind], edx
            ret

        .no_space:
            mov ecx, NoNodeSpace

            jmp ERROR
;new_node_function

;append_node_function

    APPEND_NODE:
            mov [ebx], eax
            lea ebx, [eax + NodeNext]
            ret
;append_node_function

;token_node_function

    TOKEN_NODE:
            call NEW_NODE
            mov [eax + NodeText], edi
            mov ecx, esi
            sub ecx, edi
            mov [eax + NodeLength], ecx
;token_node_function
;advance_function

    ADVANCE:
            push eax
            call NEXT_TOKEN
            pop eax
            ret
;advance_function

;optional_eol_function

    OPTIONAL_EOL:
            cmp dword [PrevToken], EndLine

            je ADVANCE
            ret
;optional_eol_function

;expect_token_function

    EXPECT_TOKEN:
            cmp [PrevToken], edx

            je ADVANCE
;expect_token_function

;syntax_error_function

    SYNTAX_ERROR:
            mov ebx, 2
            push edx
            mov ecx, ExpectedMsg
            call WRITE_TEXT
            pop ecx
            call WRITE_TEXT
            mov ecx, FoundMsg
            call WRITE_TEXT
            mov ecx, [PrevToken]
            call WRITE_TOKEN
            mov ecx, NewLine

            jmp ERROR
;syntax_error_function

;print_ast_function

    PRINT_AST:
            mov ebx, 1
            call PRINT_NODE
            mov ecx, NewLine

            jmp WRITE_TEXT
;print_ast_function

;print_node_function

    PRINT_NODE:
            push esi
            mov esi, eax
            mov ecx, AstOpen
            call WRITE_TEXT
            mov ecx, [esi + NodeKind]
            call WRITE_TEXT
            cmp dword [esi + NodeLength], 0

            je .children

            mov ecx, AstSpace
            call WRITE_TEXT
            mov ecx, [esi + NodeText]
            mov edx, [esi + NodeLength]
            call WRITE

        .children:
            mov esi, [esi + NodeChild]

        .next:
            test esi, esi

            jz .close

            mov ecx, AstSpace
            call WRITE_TEXT
            mov eax, esi
            call PRINT_NODE
            mov esi, [esi + NodeNext]

            jmp .next

        .close:
            mov ecx, AstClose
            pop esi

            jmp WRITE_TEXT
;print_node_function

;generate_function

    GENERATE:
            mov ebx, 1
            mov esi, [eax + NodeChild]
            mov [Commands], esi
            mov ecx, AsmHeader
            call WRITE_TEXT
            call GEN_VARIABLES
            mov esi, [Commands]
            call GEN_PROMPTS
            mov esi, [Commands]
            mov ecx, AsmText
            call WRITE_TEXT
            mov ecx, AsmReadInt
            call WRITE_TEXT
            mov ecx, AsmPrintText
            call WRITE_TEXT

        .functions:
            test esi, esi

            jz .main
            cmp dword [esi + NodeKind], FuncKind

            jne .next
            push esi
            mov ecx, AsmFunction
            call WRITE_TEXT
            call GEN_LABEL
            mov ecx, AsmFrame
            call WRITE_TEXT
            mov esi, [esi + NodeChild]
            mov [Params], esi

        .params:
            test esi, esi

            jz .body
            cmp dword [esi + NodeKind], ParamKind

            jne .body
            mov esi, [esi + NodeNext]

            jmp .params

        .body:
            test esi, esi

            jz .body_return

        .statement:
            push esi
            call GEN_STMT
            pop esi
            mov edx, esi
            mov esi, [esi + NodeNext]
            test esi, esi

            jnz .statement
            cmp dword [edx + NodeKind], ReturnKind

            je .body_done

        .body_return:
            mov ecx, AsmReturn
            call WRITE_TEXT

        .body_done:
            pop esi

        .next:
            mov esi, [esi + NodeNext]

            jmp .functions

        .main:
            mov dword [Params], 0
            mov esi, [Commands]
            mov ecx, AsmStart
            call WRITE_TEXT

        .command:
            test esi, esi

            jz .exit
            push esi
            call GEN_STMT
            pop esi
            mov esi, [esi + NodeNext]

            jmp .command

        .exit:
            mov ecx, AsmExit

            jmp WRITE_TEXT
;generate_function

;gen_stmt_function

    ; Печатаем все глобальные ячейки в .bss до перехода в .text.
    GEN_VARIABLES:
        .next:
            test esi, esi
            jz .done
            mov eax, [esi + NodeKind]
            cmp eax, AssignKind
            je .assign
            cmp eax, FuncKind
            je .children
            cmp eax, BlockKind
            je .children
            cmp eax, IfKind
            je .blocks
            cmp eax, WhileKind
            jne .advance
        .blocks:
            mov ecx, [esi + NodeChild]   ; условие не содержит присваиваний
            mov ecx, [ecx + NodeNext]    ; первый блок, за ним возможный else
            jmp .visit
        .children:
            mov ecx, [esi + NodeChild]
        .visit:
            push esi
            push dword [Params]
            cmp eax, FuncKind
            jne .descend
            mov [Params], ecx
        .descend:
            mov esi, ecx
            call GEN_VARIABLES
            pop dword [Params]
            pop esi
            jmp .advance
        .assign:
            mov edi, [Params]
            mov eax, ParamKind
            call FIND_NAME
            je .advance
            call FIND_VARIABLE
            je .advance
            call RECORD_VARIABLE
            mov ecx, AsmVariable
            call WRITE_TEXT
            call GEN_TEXT
            mov ecx, AsmReserve
            call WRITE_TEXT
        .advance:
            mov esi, [esi + NodeNext]
            jmp .next
        .done:
            ret

;gen_prompts_function

    GEN_PROMPTS:
        .next:
            test esi, esi
            jz .done
            mov eax, [esi + NodeKind]
            cmp eax, PromptKind
            je .prompt
            cmp eax, FuncKind
            je .children
            cmp eax, BlockKind
            je .children
            cmp eax, IfKind
            je .blocks
            cmp eax, WhileKind
            jne .advance
        .blocks:
            mov ecx, [esi + NodeChild]
            mov ecx, [ecx + NodeNext]
            jmp .visit
        .children:
            mov ecx, [esi + NodeChild]
        .visit:
            push esi
            push ecx
            mov esi, ecx
            call GEN_PROMPTS
            pop ecx
            pop esi
            jmp .advance
        .prompt:
            call NEXT_FLOW_LABEL
            mov [esi + NodeChild], eax
            push esi
            push edi
            push ebp
            mov ecx, AsmRodataSection
            call WRITE_TEXT
            mov eax, [esi + NodeChild]
            call GEN_FLOW_LABEL
            mov ecx, PromptDbPrefix
            call WRITE_TEXT
            mov edx, [esi + NodeLength]
            test edx, edx
            jnz .raw_text
            xor eax, eax
            call WRITE_UINT
            jmp .data_done
        .raw_text:
            mov ecx, [esi + NodeText]
            call WRITE
        .data_done:
            mov ecx, PromptDbSuffix
            call WRITE_TEXT
            pop ebp
            pop edi
            pop esi
        .advance:
            mov esi, [esi + NodeNext]
            jmp .next
        .done:
            ret

    WRITE_UINT:
            push esi
            push edi
            sub esp, 16
            lea edi, [esp + 15]
            mov esi, 10
        .digit:
            xor edx, edx
            div esi
            add dl, '0'
            mov [edi], dl
            dec edi
            test eax, eax
            jnz .digit
            inc edi
            mov ecx, edi
            lea edx, [esp + 16]
            sub edx, ecx
            call WRITE
            add esp, 16
            pop edi
            pop esi
            ret

    GEN_STMT:
            mov eax, [esi + NodeKind]
            cmp eax, AssignKind

            je .assign
            cmp eax, PrintKind

            je .print
            cmp eax, ReturnKind

            je .return
            cmp eax, IfKind

            je .if
            cmp eax, WhileKind

            je .while
            cmp eax, PromptKind
            je .prompt
            ret

        .return:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop esi
            mov ecx, AsmReturn

            jmp WRITE_TEXT

        .print:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop esi
            mov ecx, AsmPrint

            jmp WRITE_TEXT

        .prompt:
            mov ecx, AsmPromptAddress
            call WRITE_TEXT
            mov eax, [esi + NodeChild]
            call GEN_FLOW_LABEL
            mov ecx, AsmPromptLength
            call WRITE_TEXT
            mov eax, [esi + NodeLength]
            call WRITE_UINT
            mov ecx, AsmPrintTextCall

            jmp WRITE_TEXT

        .assign:
            mov edi, [Params]
            mov eax, ParamKind
            call FIND_NAME

            je .store_param
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop esi
            mov ecx, AsmStore
            call WRITE_TEXT
            call GEN_TEXT
            mov ecx, AsmStoreEnd

            jmp WRITE_TEXT

        .store_param:
            push esi
            push ebp
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop ebp
            pop esi
            mov ecx, AsmStoreParam
            call WRITE_TEXT
            mov edi, [Params]

        .param_offset:
            cmp edi, ebp

            je .param_close
            mov ecx, AsmFour
            call WRITE_TEXT
            mov edi, [edi + NodeNext]

            jmp .param_offset

        .param_close:
            mov ecx, AsmStoreParamEnd

            jmp WRITE_TEXT

        .if:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop esi
            mov ecx, [esi + NodeChild]
            mov ecx, [ecx + NodeNext]
            mov edx, [ecx + NodeNext]
            push ecx
            push edx
            test edx, edx

            jz .if_no_else
            call NEXT_FLOW_LABEL
            push eax
            call NEXT_FLOW_LABEL
            push eax
            mov eax, [esp + 4]
            call GEN_JZ
            mov esi, [esp + 12]
            call GEN_BLOCK
            mov eax, [esp]
            call GEN_JMP
            mov eax, [esp + 4]
            call GEN_LABEL_DEF
            mov esi, [esp + 8]
            call GEN_BLOCK
            mov eax, [esp]
            call GEN_LABEL_DEF
            add esp, 16
            ret

        .if_no_else:
            call NEXT_FLOW_LABEL
            push eax
            call GEN_JZ
            mov esi, [esp + 8]
            call GEN_BLOCK
            mov eax, [esp]
            call GEN_LABEL_DEF
            add esp, 12
            ret

        .while:
            push esi
            call NEXT_FLOW_LABEL
            push eax
            call GEN_LABEL_DEF
            call NEXT_FLOW_LABEL
            push eax
            mov eax, [esp + 8]
            mov esi, [eax + NodeChild]
            call GEN_EXPR
            mov eax, [esp]
            call GEN_JZ
            mov eax, [esp + 8]
            mov esi, [eax + NodeChild]
            mov esi, [esi + NodeNext]
            call GEN_BLOCK
            mov eax, [esp + 4]
            call GEN_JMP
            mov eax, [esp]
            call GEN_LABEL_DEF
            add esp, 12
            ret
;gen_stmt_function

;gen_block_function

    GEN_BLOCK:
            mov esi, [esi + NodeChild]

        .loop:
            test esi, esi

            jz .done
            push esi
            call GEN_STMT
            pop esi
            mov esi, [esi + NodeNext]

            jmp .loop

        .done:
            ret
;gen_block_function

;next_flow_label_function

    NEXT_FLOW_LABEL:
            mov eax, [FlowLabel]
            inc dword [FlowLabel]
            ret
;next_flow_label_function

;gen_flow_label_function

    GEN_FLOW_LABEL:
            push esi
            push edi
            sub esp, 16
            lea edi, [esp + 15]
            mov esi, 10

        .digit:
            xor edx, edx
            div esi
            add dl, '0'
            mov [edi], dl
            dec edi
            test eax, eax

            jnz .digit
            mov byte [edi], 'L'
            mov ecx, edi
            lea edx, [esp + 16]
            sub edx, ecx
            call WRITE
            add esp, 16
            pop edi
            pop esi
            ret
;gen_flow_label_function

;gen_jz_function

    GEN_JZ:
            push eax
            mov ecx, AsmJumpZero
            call WRITE_TEXT
            pop eax
            call GEN_FLOW_LABEL
            mov ecx, NewLine

            jmp WRITE_TEXT
;gen_jz_function

;gen_jmp_function

    GEN_JMP:
            push eax
            mov ecx, AsmJump
            call WRITE_TEXT
            pop eax
            call GEN_FLOW_LABEL
            mov ecx, NewLine

            jmp WRITE_TEXT
;gen_jmp_function

;gen_label_def_function

    GEN_LABEL_DEF:
            push eax
            call GEN_FLOW_LABEL
            pop eax
            mov ecx, AsmLabelColon

            jmp WRITE_TEXT
;gen_label_def_function

;gen_text_function

    GEN_TEXT:
            mov ecx, [esi + NodeText]
            mov edx, [esi + NodeLength]

            jmp WRITE
;gen_text_function

;gen_label_function

    GEN_LABEL:
            call GEN_TEXT
            push esi
            mov esi, [esi + NodeChild]

        .arg:
            test esi, esi

            jz .end
            cmp dword [esi + NodeKind], ParamKind

            jne .end
            mov ecx, AsmSuffix
            call WRITE_TEXT
            mov esi, [esi + NodeNext]

            jmp .arg

        .end:
            pop esi
            ret
;gen_label_function

;gen_call_label_function

    GEN_CALL_LABEL:
            call GEN_TEXT
            push esi
            mov esi, [esi + NodeChild]

        .arg:
            test esi, esi

            jz .end
            mov ecx, AsmSuffix
            call WRITE_TEXT
            mov esi, [esi + NodeNext]

            jmp .arg

        .end:
            pop esi
            ret
;gen_call_label_function

;gen_expr_function

    GEN_EXPR:
            mov eax, [esi + NodeKind]
            cmp eax, InputKind
            jne .check_binary
            mov ecx, AsmRead
            jmp WRITE_TEXT

        .check_binary:
            cmp eax, BinaryKind

            je .binary
            cmp eax, CallKind

            je .call
            cmp eax, NameKind

            je .name
            mov ecx, AsmLiteral
            call WRITE_TEXT
            call GEN_TEXT
            mov ecx, NewLine

            jmp WRITE_TEXT

        .name:
            mov edi, [Params]
            mov eax, ParamKind
            call FIND_NAME

            jne .global
            mov ecx, AsmParam
            call WRITE_TEXT
            mov edi, [Params]

        .offset:
            cmp edi, ebp

            je .close
            mov ecx, AsmFour
            call WRITE_TEXT
            mov edi, [edi + NodeNext]

            jmp .offset

        .global:
            mov ecx, AsmLoad
            call WRITE_TEXT
            call GEN_TEXT

        .close:
            mov ecx, AsmClose

            jmp WRITE_TEXT

        .binary:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            mov ecx, AsmPush
            call WRITE_TEXT
            mov esi, [esi + NodeNext]
            call GEN_EXPR
            mov ecx, AsmOperands
            call WRITE_TEXT
            pop esi
            mov eax, [esi + NodeText]
            cmp byte [eax], '+'

            je .add
            cmp byte [eax], '-'

            je .sub
            cmp byte [eax], '*'

            je .mul
            cmp byte [eax], '<'

            je .less
            cmp byte [eax], '>'

            je .greater
            cmp byte [eax], '='

            je .equal
            cmp byte [eax], '!'

            je .not_equal
            mov ecx, AsmDivide

            jmp WRITE_TEXT

        .add:
            mov ecx, AsmAdd

            jmp WRITE_TEXT

        .sub:
            mov ecx, AsmSubtract

            jmp WRITE_TEXT

        .mul:
            mov ecx, AsmMultiply

            jmp WRITE_TEXT

        .less:
            cmp dword [esi + NodeLength], 2

            je .less_equal
            mov ecx, AsmLess

            jmp WRITE_TEXT

        .less_equal:
            mov ecx, AsmLessEqual

            jmp WRITE_TEXT

        .greater:
            cmp dword [esi + NodeLength], 2

            je .greater_equal
            mov ecx, AsmGreater

            jmp WRITE_TEXT

        .greater_equal:
            mov ecx, AsmGreaterEqual

            jmp WRITE_TEXT

        .equal:
            mov ecx, AsmEqual

            jmp WRITE_TEXT

        .not_equal:
            mov ecx, AsmNotEqual

            jmp WRITE_TEXT

        .call:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_ARGS
            pop esi
            mov ecx, AsmCall
            call WRITE_TEXT
            call GEN_CALL_LABEL
            mov ecx, NewLine
            call WRITE_TEXT
            push esi
            mov esi, [esi + NodeChild]

        .clean:
            test esi, esi

            jz .done
            mov ecx, AsmDrop
            call WRITE_TEXT
            mov esi, [esi + NodeNext]

            jmp .clean

        .done:
            pop esi
            ret
;gen_expr_function

;gen_args_function

    GEN_ARGS:
            test esi, esi

            jz .done
            push esi
            mov esi, [esi + NodeNext]
            call GEN_ARGS
            pop esi
            call GEN_EXPR
            mov ecx, AsmPush
            call WRITE_TEXT

        .done:
            ret
;gen_args_function

;find_name_function

    FIND_NAME:
            mov ebp, edi

        .next:
            test ebp, ebp

            jz .missing
            cmp ebp, esi

            je .missing
            cmp [ebp + NodeKind], eax

            jne .advance
            mov ecx, [esi + NodeLength]
            cmp ecx, [ebp + NodeLength]

            jne .advance
            push esi
            mov esi, [esi + NodeText]
            mov edi, [ebp + NodeText]
            repe cmpsb
            pop esi

            je .done

        .advance:
            mov ebp, [ebp + NodeNext]

            jmp .next

        .missing:
            or ecx, 1

        .done:
            ret
;find_name_function

;find_variable_function

    FIND_VARIABLE:
            mov ebp, [Vars]

        .next:
            test ebp, ebp

            jz .missing
            mov ecx, [esi + NodeLength]
            cmp ecx, [ebp + NodeLength]

            jne .advance
            push esi
            push ebp
            mov esi, [esi + NodeText]
            mov edi, [ebp + NodeText]
            repe cmpsb
            pop ebp
            pop esi

            je .done

        .advance:
            mov ebp, [ebp + NodeNext]

            jmp .next

        .missing:
            or ecx, 1

        .done:
            ret
;find_variable_function

;record_variable_function

    RECORD_VARIABLE:
            push esi
            mov edx, NameKind
            call NEW_NODE
            pop esi
            mov ecx, [esi + NodeText]
            mov [eax + NodeText], ecx
            mov ecx, [esi + NodeLength]
            mov [eax + NodeLength], ecx
            mov ecx, [Vars]
            mov [eax + NodeNext], ecx
            mov [Vars], eax
            ret
;record_variable_function
