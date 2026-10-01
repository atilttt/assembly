section .bss
    var_a resd 1
    var_d resd 1
    var_c resd 1
    result_del_one resd 1
    result_del_two resd 1
    var_znam resd 1

section .text
	global _start
_start:
    mov dword [var_a], 5678901
    mov dword [var_d], 8901234
    mov dword [var_c], 7890123
    
    ; Начинаем с знаменателя, считаем проста
    mov eax, [var_a]
    mul eax ; a * a
    inc eax ; ++1
    ; Сохраняем и зануляем
    mov [result_del_two], eax
    mov [result_del_one], edx
    xor eax, eax
    xor ebx, ebx

    ; !Числитель