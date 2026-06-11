; ============================================================
; add.asm — Phep Cong so lon
; ============================================================

%include "bignum.inc"

global _bignum_add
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
; _bignum_add : _digits_r = _digits_a + _digits_b
;
; Y tuong (theo phong cach code cua ban):
;   esi = _digits_a, edi = _digits_b, ebx = _digits_r
;   ecx = chi so dang xet (index)
;   [ebp-4] = carry
;
;   Tai moi chi so ecx:
;     - Neu A va B deu con chu so -> tong = A[ecx] + B[ecx] + carry
;     - Neu A da het, B con       -> tong = B[ecx] + carry
;     - Neu B da het, A con       -> tong = A[ecx] + carry
;     - Neu ca hai het            -> neu carry=1 thi ghi them chu so 1
;
;     Neu tong >= 10 -> ghi (tong-10), carry = 1
;     Nguoc lai      -> ghi tong,      carry = 0
; ─────────────────────────────────────────────────────────
_bignum_add:
    push    ebp
    mov     ebp, esp
    sub     esp, 4              ; [ebp-4] = carry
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

    mov     esi, _digits_a
    mov     edi, _digits_b
    mov     ebx, _digits_r

    mov     dword [ebp-4], 0    ; carry = 0
    xor     ecx, ecx            ; index = 0

.add_loop:
    ; --- kiem tra A con chu so khong ---
    mov     eax, [_len_a]
    cmp     ecx, eax
    jge     .digit_1_zero

    ; --- A con, kiem tra B ---
    mov     eax, [_len_b]
    cmp     ecx, eax
    jge     .digit_2_zero

    ; ── Ca A va B deu con chu so ─────────────────────────
    movzx   eax, byte [esi + ecx]      ; eax = digitA
    movzx   edx, byte [edi + ecx]      ; edx = digitB
    add     eax, edx
    add     eax, [ebp-4]
    jmp     .store_digit

.digit_1_zero:
    ; A da het chu so, kiem tra B
    mov     eax, [_len_b]
    cmp     ecx, eax
    jge     .check_last_carry

    ; B con, A het -> chi cong digitB + carry
    movzx   eax, byte [edi + ecx]      ; digitB
    add     eax, [ebp-4]
    jmp     .store_digit

.digit_2_zero:
    ; B da het chu so, A con -> chi cong digitA + carry
    movzx   eax, byte [esi + ecx]      ; digitA
    add     eax, [ebp-4]
    ; roi xuong .store_digit

.store_digit:
    cmp     eax, 10
    jge     .has_carry

    mov     dword [ebp-4], 0
    mov     [ebx + ecx], al
    inc     ecx
    jmp     .add_loop

.has_carry:
    sub     eax, 10
    mov     dword [ebp-4], 1
    mov     [ebx + ecx], al
    inc     ecx
    jmp     .add_loop

.check_last_carry:
    cmp     dword [ebp-4], 0
    je      .add_done

    mov     byte [ebx + ecx], 1
    inc     ecx

.add_done:
    mov     [_len_r], ecx

    pop     edi
    pop     esi
    pop     ebx
    mov     esp, ebp
    pop     ebp
    ret