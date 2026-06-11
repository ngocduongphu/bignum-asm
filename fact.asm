; ============================================================
; fact.asm — Giai Thua so lon
; ============================================================

%include "bignum.inc"

global _bignum_factorial

extern _digits_a
extern _digits_b
extern _digits_r
extern _len_a
extern _len_b
extern _len_r
extern _bignum_mul

section .text

; ─────────────────────────────────────────────────────────
; _bignum_factorial : tinh n!
; Tham so: push n / call _bignum_factorial / add esp,4
; [ebp-4] = i (bien dem vong lap)
; ─────────────────────────────────────────────────────────
_bignum_factorial:
    push    ebp
    mov     ebp, esp
    sub     esp, 4
    push    ebx
    push    esi
    push    edi

    ; Khoi tao _digits_r = 1
    xor     edx, edx
.init_clr:
    mov     byte [_digits_r + edx], 0
    inc     edx
    cmp     edx, RESULT_SIZE
    jl      .init_clr
    mov     byte [_digits_r], 1
    mov     dword [_len_r], 1

    mov     eax, [ebp+8]        ; n
    cmp     eax, 1
    jle     .fact_done

    mov     dword [ebp-4], 2    ; i = 2

.fact_loop:
    mov     eax, [ebp-4]
    cmp     eax, [ebp+8]
    jg      .fact_done

    ; Xoa _digits_a
    xor     edx, edx
.clr_a:
    mov     byte [_digits_a + edx], 0
    inc     edx
    cmp     edx, RESULT_SIZE
    jl      .clr_a

    ; Copy _digits_r -> _digits_a
    mov     ecx, [_len_r]
    mov     [_len_a], ecx
    xor     edx, edx
.copy_ra:
    cmp     edx, ecx
    jge     .copy_done
    mov     al, [_digits_r + edx]
    mov     [_digits_a + edx], al
    inc     edx
    jmp     .copy_ra
.copy_done:

    ; Xoa _digits_b
    xor     edx, edx
.clr_b:
    mov     byte [_digits_b + edx], 0
    inc     edx
    cmp     edx, RESULT_SIZE
    jl      .clr_b

    ; Doi i -> _digits_b
    mov     eax, [ebp-4]
    xor     ecx, ecx
.split:
    xor     edx, edx
    mov     esi, 10
    div     esi
    mov     [_digits_b + ecx], dl
    inc     ecx
    test    eax, eax
    jnz     .split
    mov     [_len_b], ecx

    ; Xoa _digits_r truoc khi nhan
    xor     edx, edx
.clr_r:
    mov     byte [_digits_r + edx], 0
    inc     edx
    cmp     edx, RESULT_SIZE
    jl      .clr_r

    call    _bignum_mul

    inc     dword [ebp-4]
    jmp     .fact_loop

.fact_done:
    pop     edi
    pop     esi
    pop     ebx
    mov     esp, ebp
    pop     ebp
    ret