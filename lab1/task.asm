global _start

section .text
	_start:

	mov eax, 0xDEADCAFE
	mov ebx, 0xDEADBEEF

	; 										32 bit
		; 1 способ
		mov edx, eax
		mov eax, ebx
		mov ebx, edx
		
		; 2 способ lea, хотя от первого мало чем отличается, кроме мнемоники
		lea edx, [eax]
		lea eax, [ebx]
		lea ebx, [edx]
		xor edx, edx 

		; 3 способ xchg
		xchg eax, ebx 
	
		; 4 способ stack
		push eax
		push ebx
		
		; тут можно что pop прос сделать, что mov, я делал изначально мувами
		mov eax, [esp]
		mov ebx, [esp + 4]

		pop eax ; после шафла все на места свои
		pop ebx 



		;  									16 bit
		; тут способы меняться не будут, только регистры
		mov cx, 0xDEAD
		mov dx, 0xCAFE
		
		; 1 способ
		push ebx 
		mov bx, cx
		mov cx, dx
		mov dx, bx
		
		; 2 способ
		; lea не умеет в 16 
		movzx ebx, bx
		movzx edx, dx
		movzx ecx, cx	
		 
		lea bx, [ecx]
		lea cx, [edx]
		lea dx, [ebx]

		pop ebx
	
		; 3 способ
		xchg cx, dx
		
		; 4 способ
		push cx
		push dx
		pop cx
		pop dx


		;  									8 bit
		; 1 способ
        push ebx
        mov bl, al
        mov al, dl
        mov dl, bl
        pop ebx

		; 2 способ
        push ebx
        push ecx
        push edx

        movzx ecx, al      
        movzx edx, dl      

        lea ebx, [edx]
        mov al, bl        

        lea ebx, [ecx]
        mov cl, bl        
        pop edx           
        mov dl, cl        

        pop ecx
        pop ebx

		; 3 способ
        xchg al, dl

		; 4 способ
        push eax
        push edx

        mov al, [esp]
        mov dl, [esp + 4]
		
		; ну тут уже не сохранишь ничо, потому так
		; done
		mov eax, 1
		int 0x80


