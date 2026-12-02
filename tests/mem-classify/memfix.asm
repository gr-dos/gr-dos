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
;                      of 100h paragraphs above it; then a block of 1FFh
;                      paragraphs of this program's, and a free one up to
;                      segment 9F00h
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
        mov     es, bx                  ; this program's upper block
        mov     byte ptr es:[0], 'M'
        mov     es:[1], cs
        mov     word ptr es:[3], 1FFh
        add     bx, 200h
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
