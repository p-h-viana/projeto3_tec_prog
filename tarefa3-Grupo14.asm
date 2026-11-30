section .data
    msg_in   db "Arquivo de entrada: ", 0
    msg_out  db "Arquivo de saida: ", 0
    msg_err  db "Erro ao abrir arquivo", 10, 0
    msg_teste db "0x41", 10, 0

section .bss
    nome_in   resb 256
    nome_out  resb 256

section .text
global _start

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


grava_string_arquivo:
    push rbp
    mov  rbp, rsp

    mov  rdi, [rbp + 16]        
    mov  rsi, [rbp + 24]        

    xor  rdx, rdx               
.conta:
    cmp  byte [rsi + rdx], 0    
    je   .escreve
    inc  rdx                    
    jmp  .conta

.escreve:
    mov  rax, 1                 
    syscall                    

    pop  rbp
    ret



gera_string_hexadecimal:



_start:

    lea  rdi, [msg_in]
    call escreve_string
    lea  rdi, [nome_in]
    mov  esi, 256
    call le_string