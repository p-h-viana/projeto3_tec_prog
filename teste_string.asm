global _start

section .data
    nome_teste  db "saida_teste.txt", 0

section .bss
    descritor   resq 1

section .text
%include "tarefa3-Grupo14.asm"

_start:
    mov  rax, 2
    lea  rdi, [nome_teste]
    mov  rsi, 577
    mov  rdx, 438
    syscall
    mov  [descritor], rax

    mov  rax, 3
    mov  rdi, [descritor]
    syscall
    mov  rax, 60
    xor  rdi, rdi
    syscall