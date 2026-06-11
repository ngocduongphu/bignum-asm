; ============================================================
; io.asm — Nhap/Xuat + chuyen doi chuoi <-> mang so
; ============================================================

%include "bignum.inc"

global _input_bignum
global _print_bignum
global _str_to_digits
global _digits_to_str
global _print_str

global _buf_a
global _buf_b
global _digits_a
global _digits_b
global _digits_r
global _len_a
global _len_b
global _len_r

extern _printf
extern _scanf

section .data
    fmt_str     db "%101s",  0
    fmt_int     db "%d",     0
    str_gt      db "> ",     0
    str_nl      db 10,       0
    str_err_inv db 10, "[!] Chi nhap chu so 0-9. Nhap lai:", 10, 0
    str_err_len db 10, "[!] Toi da 100 chu so. Nhap lai:", 10, 0

section .bss
    _buf_a      resb BUF_SIZE
    _buf_b      resb BUF_SIZE
    _digits_a   resb RESULT_SIZE
    _digits_b   resb RESULT_SIZE
    _digits_r   resb RESULT_SIZE
    _len_a      resd 1
    _len_b      resd 1
    _len_r      resd 1
    _tmp_out    resb RESULT_SIZE

section .text

; ─────────────────────────────────────────────────────────
; _print_str
; ─────────────────────────────────────────────────────────
_print_str:
    push    ebp
    mov     ebp, esp
    push    dword [ebp+8]
    call    _printf
    add     esp, 4
    pop     ebp
    ret

; ─────────────────────────────────────────────────────────
; _input_bignum
; [esp+4]=buf, [esp+8]=len_ptr
; ─────────────────────────────────────────────────────────
_input_bignum:
    push    ebp
    mov     ebp, esp
    push    ebx
    push    esi
    push    edi

.retry:
    push    str_gt
    call    _printf
    add     esp, 4

    push    dword [ebp+8]
    push    fmt_str
    call    _scanf
    add     esp, 8

    mov     esi, [ebp+8]
    xor     ecx, ecx
.len_loop:
    cmp     byte [esi+ecx], 0
    je      .len_done
    inc     ecx
    cmp     ecx, 101
    jae     .err_len
    jmp     .len_loop
.len_done:
    test    ecx, ecx
    jz      .retry

    xor     ebx, ebx
.val_loop:
    cmp     ebx, ecx
    jge     .val_ok
    mov     al, [esi+ebx]
    cmp     al, '0'
    jb      .err_inv
    cmp     al, '9'
    ja      .err_inv
    inc     ebx
    jmp     .val_loop

.val_ok:
    mov     edi, [ebp+12]
    mov     [edi], ecx
    jmp     .done

.err_inv:
    push    str_err_inv
    call    _printf
    add     esp, 4
    jmp     .retry

.err_len:
    push    str_err_len
    call    _printf
    add     esp, 4
    jmp     .retry

.done:
    pop     edi
    pop     esi
    pop     ebx
    pop     ebp
    ret

; ─────────────────────────────────────────────────────────
; _str_to_digits
; [esp+4]=buf, [esp+8]=len, [esp+12]=digits_out
; ─────────────────────────────────────────────────────────
_str_to_digits:
    push    ebp
    mov     ebp, esp
    push    esi
    push    edi
    push    ebx

    mov     esi, [ebp+8]
    mov     ecx, [ebp+12]
    mov     edi, [ebp+16]

    push    ecx
    push    edi
    xor     al, al
    mov     ebx, 0
.clear:
    mov     [edi+ebx], al
    inc     ebx
    cmp     ebx,RESULT_SIZE
    jl      .clear
    pop     edi
    pop     ecx

    add     esi, ecx
    dec     esi

    xor     ebx, ebx
.conv:
    cmp     ebx, ecx
    jge     .conv_done
    mov     al, [esi]
    sub     al, '0'
    mov     [edi+ebx], al
    dec     esi
    inc     ebx
    jmp     .conv
.conv_done:

    pop     ebx
    pop     edi
    pop     esi
    pop     ebp
    ret

; ─────────────────────────────────────────────────────────
; _digits_to_str
; [esp+4]=digits, [esp+8]=len, [esp+12]=str_out
; ─────────────────────────────────────────────────────────
_digits_to_str:
    push    ebp
    mov     ebp, esp
    push    esi
    push    edi
    push    ebx

    mov     esi, [ebp+8]
    mov     ecx, [ebp+12]
    mov     edi, [ebp+16]

    mov     eax, ecx
    dec     eax
.skip:
    cmp     eax, 0
    jle     .write
    cmp     byte [esi+eax], 0
    jne     .write
    dec     eax
    jmp     .skip

.write:
    mov     ebx, eax
.wloop:
    cmp     ebx, 0
    jl      .wdone
    mov     al, [esi+ebx]
    add     al, '0'
    mov     [edi], al
    inc     edi
    dec     ebx
    jmp     .wloop
.wdone:
    mov     byte [edi], 0

    pop     ebx
    pop     edi
    pop     esi
    pop     ebp
    ret

; ─────────────────────────────────────────────────────────
; _print_bignum
; [esp+4]=digits, [esp+8]=len
; ─────────────────────────────────────────────────────────
_print_bignum:
    push    ebp
    mov     ebp, esp
    push    ebx
    push    esi
    push    edi

    ; Goi _digits_to_str(digits, len, _tmp_out)
    push    _tmp_out            ; arg3: str_out
    push    dword [ebp+12]      ; arg2: len
    push    dword [ebp+8]       ; arg1: digits
    call    _digits_to_str
    add     esp, 12             ; ← don stack sau call (3 args x 4 bytes)

    ; In chuoi ra man hinh
    push    _tmp_out
    call    _printf
    add     esp, 4

    ; Xuong dong
    push    str_nl
    call    _printf
    add     esp, 4

    pop     edi
    pop     esi
    pop     ebx
    pop     ebp
    ret