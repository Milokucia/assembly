;Milo Kucia
;Nov 29 2026
;AToI Project for assembly class
;main calls atoi(), which reads a string from the console with ReadConsole,
;converts it to an integer, adds 23, and saves the result in answer.

.386P
.model flat
extern _GetStdHandle@4: near
extern _ReadConsoleA@20: near
extern _ExitProcess@4: near

.data
buffer byte 1024 dup(0)    ;input string (at most 1023 characters)
answer dd 0                 ;integer value of the string + 23

.code

main Proc near
_main:
    call atoi           ;answer = atoi(string from console) + 23

    push answer         ;exit code = answer (see it with echo $?)
    call _ExitProcess@4
main ENDP

;void atoi()
;Reads a string such as "  -42" from the console. Leading spaces/tabs and
;one '+' or '-' sign are allowed. Conversion stops at the first character
;that is not a digit (the Enter key's CR/LF ends the number).
atoi Proc near
    push ebp
    mov ebp, esp
    sub esp, 4          ;[ebp-4] = charsRead
    push ebx
    push esi
    push edi

    ;handle = GetStdHandle(-10)    -10 = console input
    push -10
    call _GetStdHandle@4

    ;ReadConsole(handle, buffer, 1023, &charsRead, 0)
    push 0
    lea edx, [ebp-4]
    push edx
    push 1023
    push offset buffer
    push eax
    call _ReadConsoleA@20

    mov esi, offset buffer  ;esi = current character
    mov ecx, [ebp-4]        ;ecx = characters left
    xor ebx, ebx            ;ebx = number
    xor edi, edi            ;edi = 1 if negative

    ;skip leading spaces and tabs
skipTop:
    jecxz convertEnd
    mov al, [esi]
    cmp al, ' '
    je skipChar
    cmp al, 9           ;tab
    jne checkSign
skipChar:
    inc esi
    dec ecx
    jmp skipTop

    ;optional sign
checkSign:
    cmp al, '-'
    jne checkPlus
    mov edi, 1
    jmp signChar
checkPlus:
    cmp al, '+'
    jne digitTop
signChar:
    inc esi
    dec ecx

    ;number = number * 10 + digit
digitTop:
    jecxz convertEnd
    movzx eax, byte ptr [esi]
    sub eax, '0'        ;'0'..'9' -> 0..9
    cmp eax, 9
    ja convertEnd       ;not a digit (unsigned compare also catches < '0')
    imul ebx, ebx, 10
    add ebx, eax
    inc esi
    dec ecx
    jmp digitTop

convertEnd:
    test edi, edi
    jz positive
    neg ebx             ;apply the '-' sign
positive:
    add ebx, 23
    mov answer, ebx     ;save result

    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret
atoi ENDP
end main
