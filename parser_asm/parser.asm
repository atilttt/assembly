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


section .rodata
    AsmHeader db "bits 32", 10
              db "global _start", 10
              db "section .text", 10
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
    AsmFrame db ':', 10, 'push ebp', 10, 'mov ebp, esp', 10, 0
    AsmReturn db 'pop ebp', 10, 'ret', 10, 0
    AsmVariable db 'section .bss', 10, 'v_', 0
    AsmReserve db ' resd 1', 10, 'section .text', 10, 0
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
    ; типы слов

    ; стрелка и арифм знаки
    ArrowToken db "ARROW ", 0           ;  ARROW - arrow - это стрелки
    PlusToken db "PLUS ", 0             ;  PLUS - токены сложения 
    MinusToken db "MINUS ", 0           ;  MINUS - токены вычитания
    StarToken db "STAR ", 0             ;  STAR -  умножение
    SlashToken db "SLASH ", 0           ;  SLASH - деление 
    ; стрелка и арифм знаки

    ;
    LeftParenToken db "LPAREN ", 0      ;  LPAREN - скобки там ниже круглые йоу
    RightParenToken db "RPAREN ", 0     ;  
    CommaToken db "COMMA ", 0           ;  COMMA - это запятульки
    LeftBraceToken db "LBRACE ", 0      ;  фигурные скибки
    RightBraceToken db "RBRACE ", 0     
    ;  
    
    SemicolonToken db "SEMICOLON ", 0   ;  запятульки и точки с запятульками
    StdoutToken db "STDOUT ", 0         ;  STDOUT - это stdout токен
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
    PrintKind   db "stdout", 0
    BinaryKind  db "binary", 0
    CallKind    db "call", 0
    NameKind    db "name", 0
    NumberKind  db "int", 0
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
            cmp edx, 3
            je .check_int
            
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

;read_sign_function
    READ_SIGN:
            xor edx, edx
        .next:
            cmp al, [Signs + edx]
            je .found
            
	    inc edx
            cmp edx, SignCount
            jb .next
            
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
            cmp eax, -4
            je WRITE
            test eax, eax
            jle .failed
            add ecx, eax
            sub edx, eax
            jnz WRITE
            ret
        .failed:
            cmp ebx, 2
            je EXIT_FAILURE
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
;parse_command_function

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
            call OPTIONAL_EOL
            mov edx, ReturnToken
            call EXPECT_TOKEN
            mov edx, ReturnKind
            call NEW_NODE
            call APPEND_NODE
            push eax
            call PARSE_EXPRESSION
            pop ecx
            mov [ecx + NodeChild], eax
            mov edx, SemicolonToken
            call EXPECT_TOKEN
            call OPTIONAL_EOL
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
            mov ecx, 1
;parse_expression_function
;parse_binary_function
    PARSE_BINARY:
            push ebx
            mov ebx, ecx
            call PARSE_VALUE
        .operator:
            mov edx, [PrevToken]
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
            add ebx, 256 * NodeSize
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
            cmp dword [esi + NodeKind], ReturnKind
            je .body
            mov esi, [esi + NodeNext]
            jmp .params
        .body:
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            mov ecx, AsmReturn
            call WRITE_TEXT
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
            mov eax, [esi + NodeKind]
            cmp eax, AssignKind
            je .assign
            cmp eax, PrintKind
            jne .advance
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop esi
            mov ecx, AsmPrint
            call WRITE_TEXT
            jmp .advance
        .assign:
            mov edi, [Commands]
            mov eax, AssignKind
            call FIND_NAME
            je .store
            mov ecx, AsmVariable
            call WRITE_TEXT
            call GEN_TEXT
            mov ecx, AsmReserve
            call WRITE_TEXT
        .store:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_EXPR
            pop esi
            mov ecx, AsmStore
            call WRITE_TEXT
            call GEN_TEXT
            mov ecx, AsmStoreEnd
            call WRITE_TEXT
        .advance:
            mov esi, [esi + NodeNext]
            jmp .command
        .exit:
            mov ecx, AsmExit
            jmp WRITE_TEXT
;generate_function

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
            cmp dword [esi + NodeKind], ReturnKind
            je .end
            mov ecx, AsmSuffix
            call WRITE_TEXT
            mov esi, [esi + NodeNext]
            jmp .arg
        .end:
            pop esi
            ret
;gen_label_function

;gen_expr_function
    GEN_EXPR:
            mov eax, [esi + NodeKind]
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
        .call:
            push esi
            mov esi, [esi + NodeChild]
            call GEN_ARGS
            pop esi
            mov ecx, AsmCall
            call WRITE_TEXT
            call GEN_LABEL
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
