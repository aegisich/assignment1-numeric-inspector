; first.asm
%include "io64.inc"

section .data
; Task 1 Data transfer
byte_value db 0x2A
word_value dw 0x1234
dword_value dd 0x12345678
qword_value dq 0x1122334455667788
first_number dq 125
second_number dq 8
signed_number dq -37

MULTIPLIER equ 3 
        
section .bss
    stored_byte resq 1
    stored_word resq 1
    stored_dword resq 1
    stored_qword resq 1
    stored_first resq 1
    stored_second resq 1
    
section .text
    global main
main:
    mov rbp, rsp; for correct debugging
    ;write your code here
    movzx rax,byte [byte_value]
    movzx rbx,word[word_value]
    mov ecx,[dword_value]
    mov rdx,[qword_value]
    mov rsi,[first_number]
    mov rdi,[second_number]
    
    mov [stored_byte], rax
    mov [stored_word], rbx
    mov [stored_dword], rcx
    mov [stored_qword], rdx
    mov [stored_first], rsi
    mov [stored_second], rdi
    
    PRINT_DEC 8,[stored_dword]
    xor rax, rax
    ret