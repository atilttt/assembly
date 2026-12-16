; ((c / 4) - d * 62) / (a * a + 1)
; c = 7890123 d = 8901234 a = 5678901 
; 4294967295 - это макс число которое у нас может поместиться в 32 бита (без учета знака)

global _start

; наши переменные
section .data
    val_a dd 5678901 ; 0x804:a000
    val_c dd 7890123 ; 0x804:a004  
    val_d dd 8901234 ; 0x804:a008
    val_const4 dd 4  ; 0x804:a00c
    vall_const62 dd 62 ; 0x804:a010

section .bss
    val_chisl resd 1 ; 0x804:a014
    
section .text

    _start: 
        ; знаменатель
        mov eax, [val_a]
        mul eax
        inc eax 
        
        mov dword [val_a], eax ; пусть в а лежит младшие и в доп переменной лежит ее старшие
        mov dword [val_chisl], edx
        xor eax, eax 
        xor edx, edx 

        ;                числитель
        ; c / 4 
        mov eax, [val_c]
        div dword [val_const4] ; в edx лежит 3 в eax легло 001e1932 = 1972530 ну це тру, так и есть
        mov [val_c], eax ; целочисленное деление
        xor eax, eax
        xor edx, edx

        ; d * 62 
        mov eax, [val_d]
        mul dword [vall_const62]


        ; sub 
        sub dword [val_c], eax ; в val_c  отрицательное число
        mov dword [val_d], eax ; на место
        xor eax, eax

        ; если смотреть флаги cf = 1 sf = 1 => мы заведомо получаем число меньше, чем в знаменателе, при целочисленном делении ответ = 0. Как иначе решить я не знаю
        ; можно перевернуть дроби и так баловаться 

        ; done 
        mov eax, 1
        int 0x80
