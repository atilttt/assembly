section .text
	global _start
_start:

mov eax, 0xffff
mov ebx, 0xfffa

;32 бита

;1 способ
mov edx, eax
mov eax, ebx
mov ebx, edx

;2 способ исправить
lea ebx, [eax] 

;3 способ
xchg eax, ebx

;4 способ
push eax
push ebx
lea ebx, [esp]
lea eax, [esp + 4]


;16 битов
mov cx, 1234h 
mov dx, 5678h

push cx

;1 способ
lea dx, [esp] 


push cx
push dx

;2 способ
pop dx
pop cx

push cx
push dx

;3 способ
mov dx, [esp]
mov cx, [esp + 2] 

;4 способ 
xchg dx, cx



;8 бит 
;1 способ
push eax
push edx

mov bl, al
mov bh, dl

mov [esp], al
mov [esp + 1], dl


;2 способ xchg

xchg al, bl 

;3 способ lea

lea bl, [al]

;4 способ 

push bl
push al

pop al
pop bl
