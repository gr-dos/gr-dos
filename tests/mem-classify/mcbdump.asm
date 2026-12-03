; GR-DOS MEM /CLASSIFY test program (issue #124). Built with Open Watcom
; wasm and wlink, independently of the DOS source tree, as the smoke
; test's HELLO.COM is.
;
; Writes DOS's memory control blocks to standard output as they are, for
; scripts/mem-classify-test to classify itself and compare with MEM's
; lines. All numbers are hex:
;
;   MCBDUMP PSP pppp KB kkkk SYSVARS ssss FIRST ffff
;   M ssss 4D 08 00 FE 02 ...     a block's header, at ssss:0, 16 bytes
;   E ssss 44 6D 0B ...           in a block owner 8 has: the 16 bytes at
;                                 each place SYSINIT's entries would be
;   O ssss 4D 3C 12 ...           after a block another owner has: the 16
;                                 bytes before the owner's segment
;   MCBDUMP END
;
; PSP is this program's segment, KB INT 12h's memory size, SYSVARS the
; segment of DOS's list of lists and FIRST the first block's segment. The
; walk ends at a 'Z' block, at a header that is neither 'M' nor 'Z' (which
; is still written), or after 512 blocks.

        .8086
        .model  tiny
        .code
        org     100h

start:
        mov     dx, offset s_head
        call    puts
        mov     ax, cs
        call    hex16
        mov     dx, offset s_kb
        call    puts
        int     12h
        call    hex16
        mov     dx, offset s_sysvars
        call    puts
        mov     ah, 52h
        int     21h                     ; ES:BX: the list of lists
        mov     ax, es
        call    hex16
        mov     dx, offset s_first
        call    puts
        mov     ax, es:[bx - 2]
        mov     first, ax
        call    hex16
        call    newline

        mov     ax, first
        mov     cx, 512
block:
        mov     es, ax
        mov     dl, 'M'
        call    line                    ; the header
        mov     al, es:[0]
        cmp     al, 'M'
        je      valid
        cmp     al, 'Z'
        jne     done
valid:
        mov     ax, es:[1]              ; the owner
        or      ax, ax
        jz      next
        cmp     ax, 8
        je      entries
        push    es
        dec     ax
        mov     es, ax
        mov     dl, 'O'
        call    line
        pop     es
        jmp     short next

entries:                                ; SI: the entry, DI: the block's end
        push    es
        push    cx
        mov     si, es
        mov     di, si
        add     di, es:[3]
        inc     di
        inc     si
        mov     cx, 64
entry:
        cmp     si, di
        jae     entries_done
        mov     es, si
        mov     dl, 'E'
        call    line
        mov     ax, es:[3]
        inc     ax
        add     si, ax
        jc      entries_done
        loop    entry
entries_done:
        pop     cx
        pop     es

next:
        cmp     byte ptr es:[0], 'Z'
        je      done
        mov     ax, es
        add     ax, es:[3]
        inc     ax
        loop    block
done:
        mov     dx, offset s_end
        call    puts
        mov     ax, 4C00h
        int     21h

; "c ssss b0 b1 ... b15": DL the letter, ES the segment
line:
        push    cx
        push    si
        call    putc
        mov     dl, ' '
        call    putc
        mov     ax, es
        call    hex16
        xor     si, si
        mov     cx, 16
line_byte:
        mov     dl, ' '
        call    putc
        mov     al, es:[si]
        call    hex8
        inc     si
        loop    line_byte
        call    newline
        pop     si
        pop     cx
        ret

hex16:
        push    ax
        mov     al, ah
        call    hex8
        pop     ax
hex8:
        push    ax
        push    cx
        mov     cl, 4
        shr     al, cl
        call    hex4
        pop     cx
        pop     ax
hex4:
        push    ax
        push    dx
        and     al, 0Fh
        add     al, '0'
        cmp     al, '9'
        jbe     hex4_put
        add     al, 7
hex4_put:
        mov     dl, al
        call    putc
        pop     dx
        pop     ax
        ret

newline:
        mov     dl, 13
        call    putc
        mov     dl, 10
putc:
        push    ax
        mov     ah, 02h
        int     21h
        pop     ax
        ret

puts:
        push    ax
        mov     ah, 09h
        int     21h
        pop     ax
        ret

first   dw      0
s_head  db      'MCBDUMP PSP $'
s_kb    db      ' KB $'
s_sysvars db    ' SYSVARS $'
s_first db      ' FIRST $'
s_end   db      'MCBDUMP END', 13, 10, '$'

        end     start
