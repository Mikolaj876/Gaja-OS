org 0x7C00
bits 16

%define ENDL 0x0D, 0X0A

start:
    jmp main


puts:
    push si
    push ax

.loop:
    lodsb
    or al, al ; Check if the next character is null

    jz .done ; if the next character is null we jump outside the loop

    mov ah, 0x0e ; register setup for print
    mov bh, 0 ; register setup for print
    int 0x10 ; interrupt

    jmp .loop




.done:
    pop ax
    pop si
    ret

main:

    ; stack setup
    mov ax, 0
    mov ds, ax
    mov es, ax

    mov ss, ax
    mov sp, 0x7C00
    ; stack setup

    ;print Hello World! and the welcome message
    mov si, welcomemessage
    call puts

    mov si, helloworld
    call puts

    hlt


.halt:
    jmp .halt


helloworld: db "Hello World!", ENDL, 0
welcomemessage: db "This is Gaja OS!", ENDL, 0

times 510-($-$$) db 0
dw 0AA55h
