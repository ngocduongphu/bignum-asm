; ============================================================
; mul.asm — Phep Nhan so lon
; ============================================================

%include "bignum.inc"

global _bignum_mul

extern _digits_a
extern _digits_b
extern _digits_r
extern _len_a
extern _len_b
extern _len_r

section .bss
    _mul_tmp    resd RESULT_SIZE

section .text

; ─────────────────────────────────────────────────────────
; _bignum_mul : _digits_r = _digits_a * _digits_b
; ─────────────────────────────────────────────────────────
_bignum_mul:
    push    ebp
    mov     ebp, esp
    sub     esp, 8
    push    ebx
    push    esi
    push    edi

    mov     eax, [_len_a]
    mov     [ebp-4], eax        ; [ebp-4] = len_a
    mov     eax, [_len_b]
    mov     [ebp-8], eax        ; [ebp-8] = len_b

    ; Xoa _mul_tmp (DWORD)
    xor     edi, edi
.clr_tmp:
    mov     dword [_mul_tmp + edi*4], 0
    inc     edi
    cmp     edi, RESULT_SIZE
    jl      .clr_tmp

    ; Xoa _digits_r (BYTE)
    xor     edi, edi
.clr_r:
    mov     byte [_digits_r + edi], 0
    inc     edi
    cmp     edi, RESULT_SIZE
    jl      .clr_r

    ; Vong ngoai j = 0..len_b-1
    xor     edi, edi
.outer:
    mov     eax, [ebp-8]
    cmp     edi, eax
    jge     .normalize

    movzx   ebx, byte [_digits_b + edi]
    test    ebx, ebx
    jz      .next_j

    xor     esi, esi
.inner:
    mov     eax, [ebp-4]
    cmp     esi, eax
    jge     .next_j

    movzx   eax, byte [_digits_a + esi]
    imul    eax, ebx

    mov     ecx, esi
    add     ecx, edi
    add     [_mul_tmp + ecx*4], eax

    inc     esi
    movzx   ebx, byte [_digits_b + edi]
    jmp     .inner

.next_j:
    inc     edi
    jmp     .outer

.normalize:
    mov     ecx, [ebp-4]
    add     ecx, [ebp-8]
    xor     esi, esi
.norm:
    cmp     esi, ecx
    jge     .norm_done
    mov     eax, [_mul_tmp + esi*4]
    xor     edx, edx
    mov     ebx, 10
    div     ebx
    mov     byte [_digits_r + esi], dl
    cmp     esi, RESULT_SIZE-2
    jge     .norm_next
    add     [_mul_tmp + esi*4 + 4], eax
.norm_next:
    inc     esi
    jmp     .norm
.norm_done:

    ; Tinh do dai
    mov     eax, [ebp-4]
    add     eax, [ebp-8]
    cmp     eax, RESULT_SIZE
    jl      .ok_len
    mov     eax, RESULT_SIZE-1
.ok_len:
.find_len:
    cmp     eax, 1
    jle     .set_len
    dec     eax
    cmp     byte [_digits_r + eax], 0
    je      .find_len
    inc     eax
.set_len:
    mov     [_len_r], eax

    pop     edi
    pop     esi
    pop     ebx
    mov     esp, ebp
    pop     ebp
    ret