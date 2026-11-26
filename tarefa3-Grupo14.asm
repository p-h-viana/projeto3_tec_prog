le_string:
; salva rbp para nao sobrescrever 
    push rbp
    mov rbp, rsp

;coloca os parametros nos registradores certos 

    mov rsi, [rbp + 16]
    mov rdx, [rbp + 24]
    dec rdx

;le a entrada

    mov rax, 0
    mov rdi, 0
    syscall

cmp rax, 0 ; ve se tem algo 
jle .fim

cmp byte [rsi + rax - 1], 10 ; ve se tem enter 
jne .coloca_nul
dec rax

.coloca_nul:
mov byte [rsi + rax], 0 ; poe null no final 

.fim:
pop rbp
ret

escreve_string:
push rbp
mov rbp, rsp

mov rsi, [rbp + 16] 

xor rdx, rdx

.conta_loop:
cmp byte [rdx+rsi], 0 
je .escreve
inc rdx
jmp .conta_loop

.escreve:
mov rax, 1 
mov rdi, 1
syscall

pop rbp 
ret 