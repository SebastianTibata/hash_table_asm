; node.asm
; Layout del nodo en memoria (24 bytes)
; [+0]  key   → puntero a string (8 bytes)
; [+8]  value → puntero a string (8 bytes)
; [+16] next  → puntero al siguiente nodo (8 bytes)

%ifndef NODE_ASM
%define NODE_ASM

%define NODE_SIZE  24
%define NODE_KEY   0
%define NODE_VALUE 8
%define NODE_NEXT  16

%endif
