global _start 

section .rodata
    msglaba db "This is lab number three. I’m trying to be a programmer.", 10
    lenmsg equ $-msglaba
    massiv_strochki db "----"
    lensrt equ $-massiv_strochki
    filename db "Array.txt", 0 
    lenfile equ $-filename


section .bss
    ; енто для рандома
    timev resd 2 
    startv resd 1 
    ; енто для рандома

    data resw 512 ; массивчик (1024 байта)

    ; по таске 4 секции имеем
    count_chet resd 1 ; начиная с 0 до 127 (четные числа)
    count_nechet resd 1 ; начиная с 128 до 255 (нечентные числа)
    count_pisyat resd 1 ; начиная с 256 до 383 ( >= 50000)
    count_desyat resd 1 ; начиная с 384 до 512 (< 10000)

    discrfile resd 1 ; оказывается понадобится и файловый дескриптор
    number_buf resb 6 ; да и выводить символы надо 

section .text
    _start:
    ; месседж начальный для лабы, что я типа программист
        mov eax, 4
        mov ebx, 1
        mov ecx, msglaba
        mov edx, lenmsg
        int 0x80
    ; месседж

    ; рандом функция и инициализация под нее
        mov  eax, 78
        lea  ebx, [timev]
        xor  ecx, ecx
        int  0x80

        mov  eax, [timev+4]
        xor  eax, [timev]
        shl  eax, 7
        xor  eax, [timev]
        mov  [startv], eax
    ; рандом функция и инициализация под нее

    _generate:
        call RANDOM 

        test eax, 1
        jnz _add_nechet


    _add_chet:
        mov ecx, [count_chet]
        mov [data + ecx*2], ax
        inc dword [count_chet]
        jmp _check_bigpisyat 

    _add_nechet:
        mov ecx, [count_nechet]
        mov [data + 128*2 + ecx*2], ax
        inc dword [count_nechet]
        jmp _check_bigpisyat

    _check_bigpisyat:
        cmp eax, 50000
        jb _check_smalldesyat ; если меньше газуем 10к проверять, иначе

        mov ecx, [count_pisyat]
        mov [data + 256*2 + ecx*2], ax
        inc dword [count_pisyat]

    _check_smalldesyat:
        cmp eax, 10000
        jae _check_stop

        mov ecx, [count_desyat]
        mov [data + 768 + ecx*2], ax
        inc dword [count_desyat]

    _check_stop:
        cmp dword [count_chet], 128
        jae _done

        cmp dword [count_nechet], 128
        jae _done

        cmp dword [count_pisyat], 128
        jae _done

        cmp dword [count_desyat], 128
        jae _done

        jmp _generate

    ; рандом функция
    RANDOM:
        mov  eax, [startv]  
        imul eax, 1103515245 
        add  eax, 12345 
        shr  eax, 16 
        mov  [startv], eax  
        ret
    ; рандом функция

    ; конец программы, ну почти
    _done:
        mov eax, 5
        mov ebx, filename
        mov ecx, 0o1101 ; чет в хексах он миня не понял, мб я дурак
        mov edx, 0o644
        int 0x80

        test eax, eax
        js _error
        
        ; ваще изначально писал просто фигню, ну седня на лекции декодили код  на чтение массива и там красиво реализовано, пришлось с нейронкой покумекать, как выводить красиво числа, но основная идея вывода была нагло стырена с лекции
        mov [discrfile], eax
        mov esi, data          
        xor edi, edi            

    _print_array:
        movzx eax, word [esi] 
        call NUMBER_TO_TEXT    

        mov eax, 4            
        mov ebx, 1            
        int 0x80              

        mov eax, 4             
        mov ebx, [discrfile]   
        int 0x80               

        add esi, 2             
        inc edi                
        cmp edi, 512          
        jb _print_array        

    _error:
        mov eax, 1
        int 0x80


    NUMBER_TO_TEXT:
        lea ecx, [number_buf+5] 
        mov byte [ecx], ' '   ; пробельчик, гугл сказал так можно, не обязательно ASCII
        mov ebx, edi           
        inc ebx                
        test ebx, 15           ; до этого я бы сам ни в жизнь не догадался изначально писал глупый вывод просто в строчку, пошел гуглить ничо не нашел, пришел к великому)
        jnz _separator_ready  
        mov byte [ecx], 10     ; перевод строки


    ; тут греха таить не буду, не моя идея так выводить, ну исправлять пришлось
    _separator_ready:
        mov ebx, 10  
    _convert_digit:
        xor edx, edx ; обязательно обнулять
        div ebx                
        add dl, '0'  ; до этого тоже бы в жизни не догадался, изначально там просто был мрак       
        dec ecx                
        mov [ecx], dl        
        test eax, eax  ; частное ноль вышли
        jnz _convert_digit   

        lea edx, [number_buf+6] 
        sub edx, ecx           
        ret                    