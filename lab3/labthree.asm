global _start 

section .rodata
    msglaba db "This is lab number three. I’m trying to be a programmer.", 10
    lenmsg equ $-msglaba
    massiv_strochki db "----"
    lensrt equ $-massiv_strochki
    filename dw "Array.txt", 10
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
        ; Открыть для записи, создать, очистить прежнее содержимое
        mov eax, 5
        mov ebx, filename
        mov ecx, 0o1101 ; чет в хексах он миня не понял, мб я дурак
        mov edx, 0o644
        int 0x80

        test eax, eax
        js _error
        mov [discrfile], eax

        ; Записать массив
        mov eax, 4
        mov ebx, [discrfile]
        mov ecx, data
        mov edx, 512*2
        int 0x80

        ; Закрыть файл
        mov eax, 6
        mov ebx, [discrfile]
        int 0x80

        ; gg
        mov eax, 1           
        int 0x80

    _error:
        mov eax, 1
        int 0x80