org 0x7C00
bits 16

%define ENDL 0x0D, 0X0A

; FAT12 header  
              
bdb_oem:                    db 'MSWIN4.1s'
bdb_bytes_per_sector:       dw 512
bdb_sectors_per_cluster:    db 1
bdb_reserved_sectors:       dw 1
bdb_fat_count:              db 2
bdb_dir_entries_count:      dw 0E0h
bdb_total_sectors:          dw 2880              
bdb_media_descriptor_type:  db 0F0h              
bdb_sectors_per_fat:        dw 9                 
bdb_sectors_per_track:      dw 18
bdb_heads:                  dw 2
bdb_hidden_sectors:         dd 0
bdb_large_sector_count:     dd 0

; extended boot record
ebr_drive_number:           db 0                  
                            db 0                  
ebr_signature:              db 29h
ebr_volume_id:              db 12h, 34h, 56h, 78h 
ebr_volume_label:           db 'Gaja OS    '      
ebr_system_id:              db 'FAT12   '

; FAT12 header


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

    jmp .loop ; jump back to .loop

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

    ; Read something from the disk 
    mov [ebr_drive_number], dl
    mov ax, 1
    mov cl, 1
    mov bx, 0x7E00
    call disk_read
    ; Read something from the disk 

    cli ; Dissable interupts
    hlt

floppy_error:
    mov si, read_failed
    call puts
    jmp wait_key_and_reboot

wait_key_and_reboot:
    mov ah, 0
    int 16h
    jmp 0FFFFh:0

    hlt


.halt:
    cli
    jmp .halt

; Disk routines

; Converting an LBA addres to a CHS addres
; Params:
;   -ax: LBA addres
; Returns:
;   -cx, [bits 0-5]: sector number
;   -cx, [bits 6-15]: head number (cylinder)

lba_to_chs:

    push ax
    push dx

    xor dx, dx
    div word [bdb_sectors_per_track]

    inc dx
    mov cx, dx

    div word [bdb_heads]

    mov dh, dl
    mov ch, al
    shl ah, 6
    or cl, ah

    pop ax
    mov dl, al
    pop ax
    ret


; Read from the disk
;   -ax: LBA addres
;   -cl: number of sectors to read (up to 128)
;   -dl: drive number
;   -es:bx: memory addres pointing to where store the data

disk_read:
    push ax
    push bx
    push cx
    push dx
    push di

    push cx
    call lba_to_chs
    pop ax

    mov ah, 02h
    mov di, 3

.retry:
    pusha
    stc

    int 13h
    jnc .done

    ; Read from disk failed:

    popa
    call disk_reset

    dec di
    test di, di
    jnz .retry


.fail:
    jmp floppy_error



.done:
    popa

    pop di   
    pop dx
    pop cx
    pop bx
    pop ax
    ret

disk_reset:
    pusha
    mov ah, 0
    stc
    int 13h
    jc floppy_error
    popa
    ret


helloworld: db "Hello World!", ENDL, 0
welcomemessage: db "This is Gaja OS!", ENDL, 0
read_failed: db "Read from disk failed!", ENDL, 0

times 510-($-$$) db 0
dw 0AA55h
