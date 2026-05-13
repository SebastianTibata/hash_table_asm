; hashtable.asm
; Funciones:
;   ht_insert(key, value)
;   ht_lookup(key) -> rax
;   ht_update(key, value) -> rax
;   ht_delete(key)

%include "node.asm"

%define NUM_BUCKETS 16

section .bss
    ht_table resq NUM_BUCKETS   ; 16 punteros = 128 bytes

section .text
    extern ll_insert
    extern ll_lookup
    extern ll_update
    extern ll_delete

;--------------------------------------------------
; hash_func(key) -> rax
; djb2
;--------------------------------------------------
global hash_func
hash_func:
    push rbx
    mov rax, 5381
    xor rbx, rbx

.loop:
    movzx rbx, byte [rdi]
    test rbx, rbx
    jz .done
    imul rax, rax, 33
    add rax, rbx
    inc rdi
    jmp .loop

.done:
    xor rdx, rdx
    mov rcx, NUM_BUCKETS
    div rcx
    mov rax, rdx                ; rax = hash % NUM_BUCKETS
    pop rbx
    ret

;--------------------------------------------------
; ht_insert(key, value)
; rdi = key, rsi = value
;--------------------------------------------------
global ht_insert
ht_insert:
    push rbp
    mov rbp, rsp
    push r12                    ; key
    push r13                    ; value
    push r14                    ; bucket index

    mov r12, rdi
    mov r13, rsi

    call hash_func
    mov r14, rax

    ; ll_insert(head, key, value)
    mov rdi, [ht_table + r14*8]
    mov rsi, r12
    mov rdx, r13
    call ll_insert

    ; actualizar head del bucket
    mov [ht_table + r14*8], rax

    pop r14
    pop r13
    pop r12
    pop rbp
    ret

;--------------------------------------------------
; ht_lookup(key) -> rax
; rdi = key
; return: rax = puntero a value, 0 si no existe
;--------------------------------------------------
global ht_lookup
ht_lookup:
    push rbp
    mov rbp, rsp
    push r12

    mov r12, rdi
    call hash_func

    mov rdi, [ht_table + rax*8]
    mov rsi, r12
    call ll_lookup

    pop r12
    pop rbp
    ret

;--------------------------------------------------
; ht_update(key, value) -> rax
; rdi = key, rsi = value
; return: rax = 1 si actualizo, 0 si no existe
;--------------------------------------------------
global ht_update
ht_update:
    push rbp
    mov rbp, rsp
    push r12
    push r13

    mov r12, rdi
    mov r13, rsi

    call hash_func

    mov rdi, [ht_table + rax*8]
    mov rsi, r12
    mov rdx, r13
    call ll_update

    pop r13
    pop r12
    pop rbp
    ret

;--------------------------------------------------
; ht_delete(key)
; rdi = key
;--------------------------------------------------
global ht_delete
ht_delete:
    push rbp
    mov rbp, rsp
    push r12
    push r14

    mov r12, rdi
    call hash_func
    mov r14, rax

    mov rdi, [ht_table + r14*8]
    mov rsi, r12
    call ll_delete

    ; actualizar head (puede haber cambiado si borramos el head)
    mov [ht_table + r14*8], rax

    pop r14
    pop r12
    pop rbp
    ret
