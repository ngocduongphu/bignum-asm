; ============================================================
; main.asm — Menu chinh cua chuong trinh BigNum
; ============================================================

%include "bignum.inc"

global _main

extern _input_bignum
extern _print_bignum
extern _str_to_digits
extern _print_str

extern _bignum_add
extern _bignum_sub
extern _bignum_mul
extern _bignum_factorial
extern _compare_bignum

extern _buf_a, _buf_b
extern _digits_a, _digits_b, _digits_r
extern _len_a, _len_b, _len_r

extern _printf
extern _scanf

section .data
    menu        db 10, "====== BIGNUM CALCULATOR ======", 10
                db "1. Cong  (A + B)", 10
                db "2. Tru   (A - B)", 10
                db "3. Nhan  (A * B)", 10
                db "4. Giai thua (n!)", 10
                db "5. Thoat", 10
                db "Chon: ", 0
    msg_a       db "Nhap so A (toi da 100 chu so): ", 10, 0
    msg_b       db "Nhap so B (toi da 100 chu so): ", 10, 0
    msg_n       db "Nhap n (0-100): ", 10, 0
    msg_res     db "Ket qua: ", 0
    msg_sub_err db "[!] A phai >= B trong phep tru!", 10, 0
    msg_inv     db "[!] Lua chon khong hop le!", 10, 0
    fmt_int     db "%d", 0

section .bss
    _choice     resd 1
    _n          resd 1

section .text

; ─────────────────────────────────────────────────────────
; _print_result : in "Ket qua: " roi in _digits_r
; ─────────────────────────────────────────────────────────
_print_result:
    push    ebp
    mov     ebp, esp
    push    msg_res
    call    _printf
    add     esp, 4
    push    dword [_len_r]
    push    _digits_r
    call    _print_bignum
    add     esp, 8
    pop     ebp
    ret

; ─────────────────────────────────────────────────────────
; _input_two : doc so A va B
; ─────────────────────────────────────────────────────────
_input_two:
    push    ebp
    mov     ebp, esp

    push    msg_a
    call    _printf
    add     esp, 4
    push    _len_a
    push    _buf_a
    call    _input_bignum
    add     esp, 8
    push    _digits_a
    push    dword [_len_a]
    push    _buf_a
    call    _str_to_digits
    add     esp, 12

    push    msg_b
    call    _printf
    add     esp, 4
    push    _len_b
    push    _buf_b
    call    _input_bignum
    add     esp, 8
    push    _digits_b
    push    dword [_len_b]
    push    _buf_b
    call    _str_to_digits
    add     esp, 12

    pop     ebp
    ret

; ─────────────────────────────────────────────────────────
; _main
; ─────────────────────────────────────────────────────────
_main:
    push    ebp
    mov     ebp, esp

.menu_loop:
    push    menu
    call    _printf
    add     esp, 4

    push    _choice
    push    fmt_int
    call    _scanf
    add     esp, 8

    mov     eax, [_choice]
    cmp     eax, 1
    je      .do_add
    cmp     eax, 2
    je      .do_sub
    cmp     eax, 3
    je      .do_mul
    cmp     eax, 4
    je      .do_fact
    cmp     eax, 5
    je      .quit

    push    msg_inv
    call    _printf
    add     esp, 4
    jmp     .menu_loop

.do_add:
    call    _input_two
    call    _bignum_add
    call    _print_result
    jmp     .menu_loop

.do_sub:
    call    _input_two
    call    _compare_bignum
    cmp     eax, -1
    jne     .sub_ok
    push    msg_sub_err
    call    _printf
    add     esp, 4
    jmp     .menu_loop
.sub_ok:
    call    _bignum_sub
    call    _print_result
    jmp     .menu_loop

.do_mul:
    call    _input_two
    call    _bignum_mul
    call    _print_result
    jmp     .menu_loop

.do_fact:
    push    msg_n
    call    _printf
    add     esp, 4
    push    _n
    push    fmt_int
    call    _scanf
    add     esp, 8
    push    dword [_n]
    call    _bignum_factorial
    add     esp, 4
    call    _print_result
    jmp     .menu_loop

.quit:
    mov     eax, 0
    pop     ebp
    ret