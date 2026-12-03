; GR-DOS MEM /CLASSIFY test fixture (issue #124). Built with Open Watcom
; wasm and wlink, independently of the DOS source tree, as the smoke
; test's HELLO.COM is. scripts/mem-classify-test copies it under several
; names, as DOS names a program's memory after its file.
;
;   MEMFIX T nnnn      stay resident, in nnnn (hex) paragraphs
;   MEMFIX E nnnn      the same, after freeing the environment
;   MEMFIX F           stay resident in 20h paragraphs, with a block of
;                      80h paragraphs of its own above a free block of
;                      100h: the free memory is in two pieces
;   MEMFIX O           leave a block of 40h paragraphs whose owner is not
;                      a program, and end
;   MEMFIX K nnnn      set the BIOS's memory size (0040:0013, which INT 12h
;                      returns) to nnnn (hex) KB, and end: memory DOS's
;                      chain does not reach
;   MEMFIX U           stay resident in 20h paragraphs, with upper memory
;                      as MS-DOS 5 lays it out, in the memory a machine
;                      booted with less than 640 KB (LOWMEM.COM) has above
;                      INT 12h's size: the last paragraph below it becomes
;                      the header of a block of DOS's start-up, named SC,
;                      of 100h paragraphs above it; then a block of DOS's
;                      start-up of 3Fh paragraphs named SCSI, which is
;                      memory; a block of 1BFh paragraphs of this
;                      program's; and a free one up to segment 9F00h
;   MEMFIX Z           stay resident in 40h paragraphs, and give each
;                      program run after it a free block of no paragraphs
;                      just below its own memory: when the program calls
;                      INT 12h, as MEM and MCBDUMP do before they read the
;                      chain, the last paragraph of this program's block
;                      becomes that free block's header; when the program
;                      ends (INT 21h functions 4Ch, 00h and 31h) it is
;                      this program's again
;
; Prints MEMFIX-OK, or MEMFIX-FAILED and ends with errorlevel 1.

        .8086
        .model  tiny
        .code
        org     100h

start:
        mov     sp, 400h                ; a stack below what shrink keeps
        mov     si, 81h
skip:
        lodsb
        cmp     al, ' '
        je      skip
        and     al, 0DFh                ; upper case
        mov     cmd, al
        call    gethex                  ; BX: the number, if any
        mov     number, bx

        mov     al, cmd
        cmp     al, 'T'
        je      do_t
        cmp     al, 'E'
        je      do_e
        cmp     al, 'F'
        je      do_f
        cmp     al, 'O'
        je      do_o
        cmp     al, 'K'
        je      do_k
        cmp     al, 'Z'
        jne     not_z
        jmp     do_z
not_z:
        cmp     al, 'U'
        jne     failed
        jmp     do_u

failed:
        mov     dx, offset s_failed
        mov     ah, 09h
        int     21h
        mov     ax, 4C01h
        int     21h

do_e:
        mov     es, ds:[2Ch]            ; free the environment
        mov     ah, 49h
        int     21h
        jc      failed
do_t:
        mov     dx, number
resident:                               ; DX: paragraphs
        push    dx
        mov     dx, offset s_ok
        mov     ah, 09h
        int     21h
        pop     dx
        mov     ax, 3100h
        int     21h

do_k:
        xor     ax, ax
        mov     es, ax
        mov     ax, number
        mov     es:[413h], ax
        jmp     short ended

do_o:
        call    shrink
        mov     bx, 40h
        mov     ah, 48h
        int     21h
        jc      failed
        mov     es, ax                  ; zero it: no header before its "owner"
        xor     di, di
        mov     cx, 200h
        xor     ax, ax
        cld
        rep     stosw
        mov     ax, es
        mov     bx, ax
        dec     ax
        mov     es, ax                  ; its header
        add     bx, 2
        mov     es:[1], bx              ; owned by a segment inside it
ended:
        mov     dx, offset s_ok
        mov     ah, 09h
        int     21h
        mov     ax, 4C00h
        int     21h

do_f:
        call    shrink
        mov     bx, 100h
        mov     ah, 48h
        int     21h
        jc      failed
        push    ax
        mov     bx, 80h
        mov     ah, 48h
        int     21h
        pop     es
        jc      failed
        mov     ah, 49h                 ; free the first: a hole below the second
        int     21h
        jc      failed
        mov     dx, 20h
        jmp     resident

do_u:
        call    shrink
        mov     ax, cs                  ; the free block after this program's
        dec     ax
        mov     es, ax
        add     ax, es:[3]
        inc     ax
        mov     es, ax
        cmp     byte ptr es:[0], 'Z'
        jne     failed_j
        cmp     word ptr es:[1], 0
        jne     failed_j
        mov     bx, ax
        add     bx, es:[3]
        inc     bx                      ; BX: the top of conventional memory
        cmp     bx, 9000h
        ja      failed_j                ; no room above it
        cmp     word ptr es:[3], 2
        jb      failed_j
        dec     word ptr es:[3]
        mov     byte ptr es:[0], 'M'
        dec     bx
        mov     es, bx                  ; the bridge's header, a paragraph below the top
        mov     byte ptr es:[0], 'M'
        mov     word ptr es:[1], 8
        mov     word ptr es:[3], 100h
        mov     word ptr es:[8], 'CS'   ; "SC"
        mov     word ptr es:[10], 0
        add     bx, 101h
        mov     es, bx                  ; a block of DOS's start-up that is memory
        mov     byte ptr es:[0], 'M'
        mov     word ptr es:[1], 8
        mov     word ptr es:[3], 3Fh
        mov     word ptr es:[8], 'CS'   ; "SCSI"
        mov     word ptr es:[10], 'IS'
        mov     word ptr es:[12], 0
        mov     word ptr es:[14], 0
        inc     bx
        mov     es, bx                  ; with none of SYSINIT's entries in it
        xor     di, di
        mov     cx, 8
        xor     ax, ax
        cld
        rep     stosw
        add     bx, 3Fh
        mov     es, bx                  ; this program's upper block
        mov     byte ptr es:[0], 'M'
        mov     es:[1], cs
        mov     word ptr es:[3], 1BFh
        add     bx, 1C0h
        mov     es, bx                  ; the free upper block, to 9F00h
        mov     byte ptr es:[0], 'Z'
        mov     word ptr es:[1], 0
        mov     ax, 9F00h - 1
        sub     ax, bx
        mov     es:[3], ax
        mov     dx, 20h
        jmp     resident
failed_j:
        jmp     failed

do_z:
        mov     ax, 3512h
        int     21h
        mov     word ptr old12, bx
        mov     word ptr old12 + 2, es
        mov     ax, 3521h
        int     21h
        mov     word ptr old21, bx
        mov     word ptr old21 + 2, es
        mov     dx, offset hook12
        mov     ax, 2512h
        int     21h
        mov     dx, offset hook21
        mov     ax, 2521h
        int     21h
        mov     dx, 40h
        jmp     resident

; INT 12h: the last paragraph of this program's block becomes a free block
; of no paragraphs
hook12:
        pushf
        call    dword ptr cs:old12
        push    ax
        push    bx
        push    es
        cmp     byte ptr cs:shrunk, 0
        jne     hook12_done
        mov     ax, cs
        dec     ax
        mov     es, ax                  ; this program's header
        mov     bx, es:[3]
        cmp     bx, 40h
        jne     hook12_done
        dec     word ptr es:[3]
        add     ax, bx
        mov     es, ax                  ; its last paragraph
        mov     byte ptr es:[0], 'M'
        mov     word ptr es:[1], 0
        mov     word ptr es:[3], 0
        mov     byte ptr cs:shrunk, 1
hook12_done:
        pop     es
        pop     bx
        pop     ax
        iret

; INT 21h: when the program ends, the paragraph is this program's again,
; if it is still the free block it was made
hook21:
        cmp     ah, 4Ch
        je      hook21_undo
        cmp     ah, 31h
        je      hook21_undo
        or      ah, ah
        jne     hook21_pass
hook21_undo:
        cmp     byte ptr cs:shrunk, 0
        je      hook21_pass
        mov     byte ptr cs:shrunk, 0
        push    ax
        push    es
        mov     ax, cs
        add     ax, 3Fh                 ; its last paragraph
        mov     es, ax
        cmp     byte ptr es:[0], 'M'
        jne     hook21_kept
        cmp     word ptr es:[1], 0
        jne     hook21_kept
        cmp     word ptr es:[3], 0
        jne     hook21_kept
        mov     ax, cs
        dec     ax
        mov     es, ax
        inc     word ptr es:[3]
hook21_kept:
        pop     es
        pop     ax
hook21_pass:
        jmp     dword ptr cs:old21

old12   dd      0
old21   dd      0
shrunk  db      0

; This program's block, down to 40h paragraphs: its code and stack
shrink:
        push    cs
        pop     es
        mov     bx, 40h
        mov     ah, 4Ah
        int     21h
        jc      failed_j
        ret

; A hex number at DS:SI, after blanks, into BX
gethex:
        xor     bx, bx
gethex_skip:
        lodsb
        cmp     al, ' '
        je      gethex_skip
gethex_digit:
        cmp     al, '0'
        jb      gethex_done
        cmp     al, '9'
        jbe     gethex_add
        and     al, 0DFh
        cmp     al, 'A'
        jb      gethex_done
        cmp     al, 'F'
        ja      gethex_done
        sub     al, 7
gethex_add:
        sub     al, '0'
        mov     cl, 4
        shl     bx, cl
        or      bl, al
        lodsb
        jmp     gethex_digit
gethex_done:
        ret

cmd     db      0
number  dw      0
s_ok    db      'MEMFIX-OK', 13, 10, '$'
s_failed db     'MEMFIX-FAILED', 13, 10, '$'

        end     start
