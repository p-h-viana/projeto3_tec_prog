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
escreve_string(char* buffer)

mov rax 1 
