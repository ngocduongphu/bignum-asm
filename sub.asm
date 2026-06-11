; ============================================================
; sub.asm — Phep Tru so lon
; ============================================================

%include "bignum.inc"

global _bignum_sub
global _compare_bignum
extern _digits_a
extern _digits_b
extern _digits_r
extern _len_a
extern _len_b
extern _len_r

section .text
; ─────────────────────────────────────────────────────────
; _compare_bignum : so sanh A va B
; Tra ve EAX: 1=A>B, -1=A<B, 0=bang nhau
; ─────────────────────────────────────────────────────────
_compare_bignum:
    push    ebp
    mov     ebp, esp
    push    ebx
    push    ecx

    mov     eax, [_len_a]
    mov     ebx, [_len_b]
    cmp     eax, ebx
    jg      .a_greater
    jl      .b_greater

    mov     ecx, eax
    dec     ecx
.cmp_loop:
    cmp     ecx, 0
    jl      .equal
    movzx   eax, byte [_digits_a + ecx]
    movzx   ebx, byte [_digits_b + ecx]
    cmp     eax, ebx
    jg      .a_greater
    jl      .b_greater
    dec     ecx
    jmp     .cmp_loop

.a_greater: mov eax, 1
    jmp     .cmp_done
.b_greater: mov eax, -1
    jmp     .cmp_done
.equal:     mov eax, 0
.cmp_done:
    pop     ecx
    pop     ebx
    pop     ebp
    ret
; ─────────────────────────────────────────────────────────
; _bignum_sub : _digits_r = _digits_a - _digits_b
; Gia su A >= B
; ─────────────────────────────────────────────────────────
_bignum_sub:
    push    ebp
    mov     ebp, esp
    sub     esp, 4          ; [ebp-4] = borrow
    push    ebx
    push    esi
    push    edi

    ; Xoa _digits_r
    xor     edi, edi
.clr:
    mov     byte [_digits_r + edi], 0
    inc     edi
    cmp     edi, RESULT_SIZE
    jl      .clr

    mov     ecx, [_len_a]
    xor     esi, esi
    mov     dword [ebp-4], 0

.sub_loop:
    cmp     esi, ecx
    jge     .sub_done

    movzx   eax, byte [_digits_a + esi]

    xor     ebx, ebx
    mov     edx, [_len_b]
    cmp     esi, edx
    jge     .skip_b
    movzx   ebx, byte [_digits_b + esi]
.skip_b:
    sub     eax, ebx
    sub     eax, [ebp-4]
    mov     dword [ebp-4], 0
    cmp     eax, 0
    jge     .store
    add     eax, 10
    mov     dword [ebp-4], 1
.store:
    mov     [_digits_r + esi], al
    inc     esi
    jmp     .sub_loop

.sub_done:
    ; Cat bot so 0 o dau
    mov     eax, ecx
    dec     eax
.trim:
    cmp     eax, 0
    jle     .trim_done
    cmp     byte [_digits_r + eax], 0
    jne     .trim_done
    dec     eax
    jmp     .trim
.trim_done:
    inc     eax
    mov     [_len_r], eax

    pop     edi
    pop     esi
    pop     ebx
    mov     esp, ebp
    pop     ebp
    ret