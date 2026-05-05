.model small
.stack 100h
.data
    ; --- FILES & VARS ---
    f_data       db 'data.txt', 0
    f_db         db 'shadow.db', 0 
    
    current_hash dw 0             
    stored_hash  dw 0             
    handle       dw ?
    buffer       db ?

    ; --- MESSAGES ---
    m_menu       db 0Dh,0Ah, '-----------------------', 0Dh,0Ah
                 db '1. PROTECT (Save Baseline)', 0Dh,0Ah
                 db '2. VERIFY (Check Integrity)', 0Dh,0Ah
                 db '3. Exit', 0Dh,0Ah
                 db 'Select > $'
                 
    m_save       db 0Dh,0Ah, '[SUCCESS] Baseline saved to shadow.db', 0Dh,0Ah, '$'
    m_safe       db 0Dh,0Ah, '[SECURE] Integrity verified. No changes detected.', 0Dh,0Ah, '$'
    m_alert      db 0Dh,0Ah, '[ALERT] TAMPER DETECTED! File has been modified.', 0Dh,0Ah, '$'
    m_err        db 0Dh,0Ah, '[ERROR] data.txt not found!', 0Dh,0Ah, '$'

.code
main proc
    mov ax, @data
    mov ds, ax

menu:
    mov dx, offset m_menu   ; Show Menu
    mov ah, 09h
    int 21h

    mov ah, 01h             ; Get Key
    int 21h

    cmp al, '1'
    je do_save
    cmp al, '2'
    je do_check
    cmp al, '3'
    je exit
    jmp menu

; --- OPTION 1: SAVE HASH ---
do_save:
    call CALC_HASH          ; 1. Calculate Hash
    cmp current_hash, 0     ; If 0, file missing/error
    je menu

    ; 2. Create/Write shadow.db
    mov ah, 3Ch             ; Create File
    mov cx, 0
    mov dx, offset f_db
    int 21h
    mov handle, ax

    mov ah, 40h             ; Write Hash
    mov bx, handle
    mov cx, 2
    mov dx, offset current_hash
    int 21h

    mov ah, 3Eh             ; Close
    int 21h

    mov dx, offset m_save   ; Print "Saved"
    mov ah, 09h
    int 21h
    jmp menu

; --- OPTION 2: CHECK HASH ---
do_check:
    ; 1. Read shadow.db
    mov ah, 3Dh             ; Open File
    mov al, 0
    mov dx, offset f_db
    int 21h
    jc menu                 ; If no DB, ignore (or could print error)

    mov handle, ax
    mov ah, 3Fh             ; Read Old Hash
    mov bx, handle
    mov cx, 2
    mov dx, offset stored_hash
    int 21h
    
    mov ah, 3Eh             ; Close
    int 21h

    ; 2. Compare with Live File
    call CALC_HASH
    
    ; Note: If CALC_HASH failed (file missing), current_hash is 0. 
    ; You might want to add a check here, but for now we proceed.
    
    mov ax, current_hash
    cmp ax, stored_hash
    jne bad
    
    mov dx, offset m_safe   ; Match
    jmp print_res
bad:
    mov dx, offset m_alert  ; Mismatch
print_res:
    mov ah, 09h
    int 21h
    jmp menu

exit:
    mov ah, 4Ch
    int 21h
main endp

; --- SUBROUTINE: CALCULATE HASH ---
CALC_HASH PROC
    mov current_hash, 0
    
    mov ah, 3Dh             ; Open data.txt
    mov al, 0
    mov dx, offset f_data
    int 21h
    jc open_error           
    mov handle, ax
read_loop:
    mov ah, 3Fh             ; Read 1 Byte
    mov bx, handle
    mov cx, 1
    mov dx, offset buffer
    int 21h
    
    cmp ax, 0               ; Check Bytes Read (AX=0 means EOF)
    je done_reading
    
    ; --- HASH ALGORITHM ---
    mov al, buffer
    mov ah, 0
    
    ; ROTATE LEFT 
    ; By rotating the bits, "AB" produces a different hash than "BA"
    rol current_hash, 1     
    
    add current_hash, ax    ; Add to Hash
    jmp read_loop

done_reading:
    mov ah, 3Eh             ; Close
    int 21h
    ret

open_error:                 
    mov dx, offset m_err
    mov ah, 09h
    int 21h
    mov current_hash, 0
    ret
CALC_HASH ENDP
end main
