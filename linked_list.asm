; linked_list.asm
; Operaciones sobre una linked list de nodos
; Funciones:
;   ll_insert(head, key, value) -> rax (nuevo head)
;   ll_lookup(head, key)        -> rax (puntero a value o 0)
;   ll_update(head, key, value) -> rax (1 si actualizo, 0 si no encontro)
;   ll_delete(head, key)        -> rax (nuevo head)

%include "node.asm"

section .text
    extern malloc
    extern free

;--------------------------------------------------
; ll_insert(head, key, value) -> rax
; rdi = head (puede ser 0)
; rsi = key  (puntero a string)
; rdx = value (puntero a string)
; return: rax = nuevo head
;--------------------------------------------------
global ll_insert
ll_insert:
    push rbp
    mov rbp, rsp
    push r12                    ; head
    push r13                    ; key
    push r14                    ; value

    mov r12, rdi
    mov r13, rsi
    mov r14, rdx

    mov rdi, NODE_SIZE
    call malloc
    test rax, rax
    jz .fail

    mov [rax + NODE_KEY],   r13
    mov [rax + NODE_VALUE], r14
    mov [rax + NODE_NEXT],  r12
    jmp .done

.fail:
    xor rax, rax

.done:
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

;--------------------------------------------------
; ll_lookup(head, key) -> rax
; rdi = head
; rsi = key
; return: rax = puntero a value, 0 si no existe
;--------------------------------------------------
global ll_lookup
ll_lookup:
    push rbp
    mov rbp, rsp
    push r12                    ; key buscada
    push r13                    ; nodo actual

    mov r12, rsi
    mov r13, rdi

.loop:
    test r13, r13
    jz .notfound

    mov rdi, [r13 + NODE_KEY]
    mov rsi, r12
    call strcmp_manual
    test rax, rax
    jz .found

    mov r13, [r13 + NODE_NEXT]
    jmp .loop

.found:
    mov rax, [r13 + NODE_VALUE]
    jmp .done

.notfound:
    xor rax, rax

.done:
    pop r13
    pop r12
    pop rbp
    ret

;--------------------------------------------------
; ll_update(head, key, value) -> rax
; rdi = head
; rsi = key
; rdx = value (nuevo)
; return: rax = 1 si actualizo, 0 si key no existe
;--------------------------------------------------
global ll_update
ll_update:
    push rbp
    mov rbp, rsp
    push r12                    ; key
    push r13                    ; value nuevo
    push r14                    ; nodo actual

    mov r14, rdi
    mov r12, rsi
    mov r13, rdx

.loop:
    test r14, r14
    jz .notfound

    mov rdi, [r14 + NODE_KEY]
    mov rsi, r12
    call strcmp_manual
    test rax, rax
    jz .found

    mov r14, [r14 + NODE_NEXT]
    jmp .loop

.found:
    mov [r14 + NODE_VALUE], r13
    mov rax, 1
    jmp .done

.notfound:
    xor rax, rax

.done:
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

;--------------------------------------------------
; ll_delete(head, key) -> rax
; rdi = head
; rsi = key
; return: rax = nuevo head
;--------------------------------------------------
global ll_delete
ll_delete:
    push rbp
    mov rbp, rsp
    push r12                    ; key
    push r13                    ; nodo actual
    push r14                    ; nodo anterior (prev)
    push r15                    ; head original

    mov r15, rdi                ; guardar head original ANTES de todo
    mov r13, rdi                ; actual = head
    mov r12, rsi                ; key
    xor r14, r14                ; prev = NULL

.loop:
    test r13, r13
    jz .notfound

    mov rdi, [r13 + NODE_KEY]
    mov rsi, r12
    call strcmp_manual
    test rax, rax
    jz .found

    mov r14, r13                ; prev = actual
    mov r13, [r13 + NODE_NEXT] ; actual = actual->next
    jmp .loop

.found:
    test r14, r14
    jz .delete_head             ; prev es NULL → borramos el head

    ; --- borrar nodo del medio o del final ---
    mov rax, [r13 + NODE_NEXT]
    mov [r14 + NODE_NEXT], rax  ; prev->next = actual->next

    mov rdi, r13
    call free                   ; free(actual) — destruye rdi pero no importa

    mov rax, r15                ; retorna head original (guardado en r15)
    jmp .done

.delete_head:
    ; --- borrar el head ---
    mov rax, [r13 + NODE_NEXT] ; nuevo head = actual->next
    push rax                    ; lo guardamos porque free destruye registros
    mov rdi, r13
    call free
    pop rax                     ; recuperamos nuevo head
    jmp .done

.notfound:
    mov rax, r15                ; retorna head sin cambios

.done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

;--------------------------------------------------
; strcmp_manual(s1, s2) -> rax
; rdi = s1, rsi = s2
; return: 0 si iguales, 1 si diferentes
;--------------------------------------------------
global strcmp_manual
strcmp_manual:
    push rbx

.loop:
    movzx rax, byte [rdi]
    movzx rbx, byte [rsi]
    cmp rax, rbx
    jne .notequal
    test rax, rax
    jz .equal
    inc rdi
    inc rsi
    jmp .loop

.equal:
    xor rax, rax
    jmp .done

.notequal:
    mov rax, 1

.done:
    pop rbx
    ret
