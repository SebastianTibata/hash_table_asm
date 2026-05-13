; main.asm - prueba de todas las operaciones

section .text
    extern ht_insert
    extern ht_lookup
    extern ht_update
    extern ht_delete
    extern printf
    global main

main:
    push rbp
    mov rbp, rsp

    ; --- INSERT ---
    mov rdi, key1
    mov rsi, val1
    call ht_insert

    mov rdi, key2
    mov rsi, val2
    call ht_insert

    ; --- LOOKUP ---
    mov rdi, key1
    call ht_lookup
    test rax, rax
    jz .skip1
    mov rdi, fmt_found
    mov rsi, key1
    mov rdx, rax
    xor rax, rax
    call printf
.skip1:

    ; --- UPDATE ---
    mov rdi, key1
    mov rsi, val1_new
    call ht_update

    ; verificar update
    mov rdi, key1
    call ht_lookup
    test rax, rax
    jz .skip2
    mov rdi, fmt_updated
    mov rsi, key1
    mov rdx, rax
    xor rax, rax
    call printf
.skip2:

    ; --- DELETE ---
    mov rdi, key2
    call ht_delete

    ; verificar delete
    mov rdi, key2
    call ht_lookup
    test rax, rax
    jnz .skip3
    mov rdi, fmt_deleted
    mov rsi, key2
    xor rax, rax
    call printf

.skip3:

    mov rax, 60         ; syscall exit
    xor rdi, rdi        ; código 0 = éxito
    syscall

section .data
    key1     db "nombre", 0
    val1     db "Juan", 0
    val1_new db "Carlos", 0
    key2     db "edad", 0
    val2     db "25", 0

    fmt_found   db "LOOKUP  -> %s : %s", 0x0A, 0
    fmt_updated db "UPDATED -> %s : %s", 0x0A, 0
    fmt_deleted db "DELETED -> %s eliminado", 0x0A, 0
