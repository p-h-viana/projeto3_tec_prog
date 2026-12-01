section .data
    msg_in   db "Arquivo de entrada: ", 0
    msg_out  db "Arquivo de saida: ", 0
    msg_err  db "Erro ao abrir arquivo", 10, 0

section .bss
    nome_in   resb 256
    nome_out  resb 256
    desc_in     resq 1
    desc_out    resq 1
    byte_arq    resb 1
    buf_hex     resb 16

section .text
global _start

; le_string(char* buffer, int tam_max)
; Lê uma linha da entrada padrão com sys_read, um caractere por vez, até o
; ENTER ou até encher o buffer. Termina a string com NUL (no lugar do ENTER).
; Devolve em RAX a quantidade de caracteres lidos.
le_string:
    push rbp
    mov  rbp, rsp

    mov  r8, 0                  ; quantidade de caracteres lidos
    mov  r9, [rbp + 24]
    dec  r9                     ; deixa espaco para o NUL

.loop:
    cmp  r8, r9
    jge  .fim

    mov  rax, 0
    mov  rdi, 0
    mov  rsi, [rbp + 16]
    add  rsi, r8                ; posicao do proximo caractere
    mov  rdx, 1
    syscall

    cmp  rax, 1                 ; nao leu nada: fim da entrada
    jne  .fim

    mov  rsi, [rbp + 16]
    cmp  byte [rsi + r8], 10    ; chegou no ENTER
    je   .fim

    inc  r8
    jmp  .loop

.fim:
    mov  rsi, [rbp + 16]
    mov  byte [rsi + r8], 0     ; poe NUL no final (no lugar do ENTER)
    mov  rax, r8

    pop  rbp
    ret

; escreve_string(char* buffer)
; Escreve na saída padrão (sys_write) uma string terminada em NUL.
; Primeiro conta o tamanho da string, depois escreve tudo de uma vez.
escreve_string:
    push rbp
    mov  rbp, rsp

    mov  rsi, [rbp + 16]

    xor  rdx, rdx               ; rdx = tamanho da string
.conta_loop:
    cmp  byte [rsi + rdx], 0
    je   .escreve
    inc  rdx
    jmp  .conta_loop

.escreve:
    mov  rax, 1                 ; sys_write
    mov  rdi, 1                 ; saída padrão
    syscall

    pop  rbp
    ret

; grava_string_arquivo(int descritor_arquivo, char* buffer)
; Grava no arquivo (sys_write) uma string terminada em NUL.
; O LF é gravado junto com a string, mas o NUL não.
grava_string_arquivo:
    push rbp
    mov  rbp, rsp

    mov  rdi, [rbp + 16]
    mov  rsi, [rbp + 24]

    xor  rdx, rdx               ; rdx = tamanho sem o NUL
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

; gera_string_hexadecimal(int valor, char* buffer)
; Converte o valor para hexadecimal maiúsculo com prefixo 0x e sem zeros à
; esquerda (ex.: 0x1F60E). Acrescenta LF e termina a string com NUL.
gera_string_hexadecimal:
    push rbp
    mov  rbp, rsp

    mov  rax, [rbp + 16]
    mov  rdi, [rbp + 24]

    mov  byte [rdi], '0'
    mov  byte [rdi + 1], 'x'
    add  rdi, 2

    bsr  rcx, rax               ; posição do bit 1 mais alto
    jnz  .tem_bit
    xor  rcx, rcx               ; valor 0: não tem bit 1, escreve só um dígito
.tem_bit:
    and  rcx, -4                ; shift do primeiro dígito

.proximo_digito:
    mov  rdx, rax
    shr  rdx, cl
    and  rdx, 0xF
    cmp  rdx, 9
    jbe  .eh_numero
    add  rdx, 'A' - 10
    jmp  .guarda
.eh_numero:
    add  rdx, '0'
.guarda:
    mov  [rdi], dl
    inc  rdi
    sub  rcx, 4
    jns  .proximo_digito

    mov  byte [rdi], 10
    mov  byte [rdi + 1], 0

    pop  rbp
    ret

; abre_arquivo(char* nome_arquivo, int modo_abertura)
; Abre um arquivo com sys_open. Devolve o descritor em RAX.
; modo 0 = leitura, modo 577 = escrita + criação + truncamento
abre_arquivo:
    push rbp
    mov  rbp, rsp
    push rdi
    push rsi
    push rdx

    mov  rax, 2
    mov  rdi, [rbp + 16]
    mov  rsi, [rbp + 24]
    mov  rdx, 438
    syscall

    pop  rdx
    pop  rsi
    pop  rdi
    pop  rbp
    ret

; fecha_arquivo(int descritor_arquivo)
; Fecha um arquivo aberto com sys_close.
fecha_arquivo:
    push rbp
    mov  rbp, rsp
    push rdi

    mov  rax, 3
    mov  rdi, [rbp + 16]
    syscall

    pop  rdi
    pop  rbp
    ret

; le_byte_arquivo(int descritor_arquivo, char* byte_arq)
; Lê 1 byte do arquivo. Devolve em RAX quantos bytes leu (0 = fim do arquivo).
le_byte_arquivo:
    push rbp
    mov  rbp, rsp
    push rdi
    push rsi
    push rdx

    mov  rax, 0
    mov  rdi, [rbp + 16]
    mov  rsi, [rbp + 24]
    mov  rdx, 1
    syscall

    pop  rdx
    pop  rsi
    pop  rdi
    pop  rbp
    ret

%ifndef TESTE
_start:
    ; pede e abre o arquivo de entrada
    push msg_in
    call escreve_string
    add  rsp, 8

    push 256
    push nome_in
    call le_string
    add  rsp, 16

    push 0                  ; modo leitura
    push nome_in
    call abre_arquivo
    add  rsp, 16
    test rax, rax
    js   erro
    mov  [desc_in], rax

    ; pede e abre o arquivo de saída
    push msg_out
    call escreve_string
    add  rsp, 8

    push 256
    push nome_out
    call le_string
    add  rsp, 16

    push 577                ; escrita + criação + truncamento
    push nome_out
    call abre_arquivo
    add  rsp, 16
    test rax, rax
    js   erro
    mov  [desc_out], rax

loop_principal:
    push byte_arq
    push qword [desc_in]
    call le_byte_arquivo
    add  rsp, 16
    test rax, rax
    jz   fim                ; fim do arquivo

    movzx ebx, byte [byte_arq]

    cmp  ebx, 0x80          ; 0xxxxxxx -> 1 byte
    jb   .um

    mov  eax, ebx
    and  eax, 0xE0
    cmp  eax, 0xC0          ; 110xxxxx -> 2 bytes
    je   .dois

    mov  eax, ebx
    and  eax, 0xF0
    cmp  eax, 0xE0          ; 1110xxxx -> 3 bytes
    je   .tres

    mov  r12d, ebx          ; 11110xxx -> 4 bytes
    and  r12d, 0x07
    mov  r13d, 3
    jmp  .continuacao

.um:
    mov  r12d, ebx
    xor  r13d, r13d
    jmp  .continuacao
.dois:
    mov  r12d, ebx
    and  r12d, 0x1F
    mov  r13d, 1
    jmp  .continuacao
.tres:
    mov  r12d, ebx
    and  r12d, 0x0F
    mov  r13d, 2

.continuacao:               ; r12 = code point parcial, r13 = bytes que faltam
    test r13d, r13d
    jz   .grava
    push byte_arq
    push qword [desc_in]
    call le_byte_arquivo
    add  rsp, 16
    movzx eax, byte [byte_arq]
    and  eax, 0x3F          ; 10xxxxxx -> pega os 6 bits de dados
    shl  r12d, 6
    or   r12d, eax
    dec  r13d
    jmp  .continuacao

.grava:
    push buf_hex
    push r12
    call gera_string_hexadecimal
    add  rsp, 16

    push buf_hex
    push qword [desc_out]
    call grava_string_arquivo
    add  rsp, 16
    jmp  loop_principal

fim:
    push qword [desc_in]
    call fecha_arquivo
    add  rsp, 8
    push qword [desc_out]
    call fecha_arquivo
    add  rsp, 8

    mov  rax, 60            ; sys_exit
    xor  rdi, rdi
    syscall

erro:
    push msg_err
    call escreve_string
    add  rsp, 8
    mov  rax, 60
    mov  rdi, 1
    syscall
%endif
