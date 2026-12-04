;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;irvine_shim.asm - Linux stand-ins for the Irvine32 procedures the game uses.
;FOR TESTING ON LINUX ONLY. Visual Studio links the real Irvine32.lib and
;does not use this file. Same idea as win32shim.asm: Linux system calls
;(int 80h) do the work. Like Irvine32, every procedure saves all registers
;except the ones it returns in.

.386P
.model flat

public _WriteString@0, _WriteChar@0, _WriteDec@0, _Crlf@0
public _ReadInt@0, _ReadChar@0
public _Randomize@0, _RandomRange@0, _SetTextColor@0

SYS_EXIT  equ 1
SYS_READ  equ 3
SYS_WRITE equ 4
SYS_TIME  equ 13
SYS_GETPID equ 20
LINE_MAX  equ 64

.data
nl        byte 10
oneChar   byte ?
decBuf    byte 12 dup(?)
lineBuf   byte LINE_MAX dup(?)
seed      dword 1
;Irvine color 0..7 -> ANSI color digit (Irvine: blk blu grn cyn red mag brn gry)
ansiMap   byte '0','4','2','6','1','5','3','7'
colorSeq  byte 27,'[0;37m'          ;ESC [ bold ; 3 color m
COLOR_LEN equ 7

.code

;write edx bytes at ecx to stdout (internal; changes eax)
WriteBytes Proc near
    push ebx
    mov eax, SYS_WRITE
    mov ebx, 1
    int 80h
    pop ebx
    ret
WriteBytes ENDP

;read one line from stdin into lineBuf (internal)
;returns length (without the newline) in eax. At end of input with nothing
;read the program exits, so piped test input cannot loop forever.
ReadLine Proc near
    push ebx
    push ecx
    push edx
    push esi
    xor esi, esi                    ;esi = bytes kept
readNext:
    mov eax, SYS_READ
    xor ebx, ebx                    ;fd 0
    mov ecx, offset oneChar
    mov edx, 1
    int 80h
    cmp eax, 1
    jne endOfInput
    mov al, oneChar
    cmp al, 10
    je lineDone
    cmp esi, LINE_MAX-1
    jae readNext                    ;line too long: drop the extra
    mov lineBuf[esi], al
    inc esi
    jmp readNext
endOfInput:
    test esi, esi
    jnz lineDone
    mov eax, SYS_EXIT
    xor ebx, ebx
    int 80h
lineDone:
    mov lineBuf[esi], 0
    mov eax, esi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
ReadLine ENDP

;WriteString: EDX = address of 0-terminated string
_WriteString@0 Proc near
    pushad
    mov ecx, edx
    xor edx, edx
countTop:
    cmp byte ptr [ecx+edx], 0
    je countEnd
    inc edx
    jmp countTop
countEnd:
    call WriteBytes
    popad
    ret
_WriteString@0 ENDP

;WriteChar: AL = character
_WriteChar@0 Proc near
    pushad
    mov oneChar, al
    mov ecx, offset oneChar
    mov edx, 1
    call WriteBytes
    popad
    ret
_WriteChar@0 ENDP

;WriteDec: EAX = unsigned number
_WriteDec@0 Proc near
    pushad
    mov edi, offset decBuf + 12     ;fill digits from the end backwards
    mov ebx, 10
digitTop:
    xor edx, edx
    div ebx                         ;eax = eax / 10, edx = digit
    add dl, '0'
    dec edi
    mov [edi], dl
    test eax, eax
    jnz digitTop
    mov ecx, edi
    mov edx, offset decBuf + 12
    sub edx, edi                    ;number of digits
    call WriteBytes
    popad
    ret
_WriteDec@0 ENDP

;Crlf: new line (Linux only needs 10)
_Crlf@0 Proc near
    pushad
    mov ecx, offset nl
    mov edx, 1
    call WriteBytes
    popad
    ret
_Crlf@0 ENDP

;ReadInt: reads a line, EAX = signed number, OF = 1 if it is not a number
;Accepts spaces, an optional + or -, then digits. Anything else, an empty
;line, or a number too big for 32 bits sets OF.
_ReadInt@0 Proc near
    push ebx
    push ecx
    push edx
    push esi
    call ReadLine
    mov esi, offset lineBuf
    xor ecx, ecx                    ;ecx = 1 if negative
skipLead:
    mov bl, [esi]
    cmp bl, ' '
    jne leadDone
    inc esi
    jmp skipLead
leadDone:
    cmp bl, '-'
    jne checkPlus
    mov ecx, 1
    inc esi
    jmp digitsStart
checkPlus:
    cmp bl, '+'
    jne digitsStart
    inc esi
digitsStart:
    xor eax, eax                    ;eax = value
    xor edx, edx                    ;edx = digit count
digitLoop:
    movzx ebx, byte ptr [esi]
    sub ebx, '0'
    cmp ebx, 9
    ja digitsDone                   ;not 0..9 (unsigned compare catches < '0' too)
    imul eax, eax, 10
    jo invalid
    add eax, ebx
    jo invalid
    inc edx
    inc esi
    jmp digitLoop
digitsDone:
    test edx, edx
    jz invalid                      ;no digits at all
skipTrail:
    mov bl, [esi]
    cmp bl, 0
    je valid
    cmp bl, ' '
    je trailNext
    cmp bl, 13                      ;Windows-style line end
    jne invalid
trailNext:
    inc esi
    jmp skipTrail
valid:
    test ecx, ecx
    jz positive
    neg eax
positive:
    test eax, eax                   ;TEST clears OF: valid number
    jmp readIntDone
invalid:
    mov eax, 7FFFFFFFh
    add eax, 1                      ;overflow sets OF
    mov eax, 0                      ;MOV does not change flags
readIntDone:
    pop esi                         ;POP does not change flags
    pop edx
    pop ecx
    pop ebx
    ret
_ReadInt@0 ENDP

;ReadChar: AL = first non-space character of the next line (13 if empty)
;Irvine32 reads one key with no Enter; on Linux the terminal waits for Enter.
_ReadChar@0 Proc near
    push esi
    call ReadLine
    mov esi, offset lineBuf
skipSpace:
    movzx eax, byte ptr [esi]
    cmp al, ' '
    jne gotChar
    inc esi
    jmp skipSpace
gotChar:
    test al, al
    jnz charDone
    mov al, 13                      ;empty line = Enter key
charDone:
    pop esi
    ret
_ReadChar@0 ENDP

;Randomize: seed from the clock and the process id
_Randomize@0 Proc near
    pushad
    mov eax, SYS_TIME
    xor ebx, ebx
    int 80h
    mov esi, eax
    mov eax, SYS_GETPID
    int 80h
    imul eax, eax, 9E3779B1h
    xor eax, esi
    mov seed, eax
    popad
    ret
_Randomize@0 ENDP

;RandomRange: EAX = n in, EAX = random 0..n-1 out
;same linear congruential step Irvine32 uses: seed = seed * 343FDh + 269EC3h
_RandomRange@0 Proc near
    push ebx
    push edx
    mov ebx, eax                    ;ebx = n
    mov eax, seed
    imul eax, eax, 343FDh
    add eax, 269EC3h
    mov seed, eax
    shr eax, 8                      ;low bits of an LCG repeat quickly, use high bits
    xor edx, edx
    div ebx
    mov eax, edx                    ;remainder 0..n-1
    pop edx
    pop ebx
    ret
_RandomRange@0 ENDP

;SetTextColor: EAX = color (only the foreground, low 4 bits, is used here)
;sends an ANSI escape sequence: ESC[0;3Xm normal, ESC[1;3Xm bright (8..15)
_SetTextColor@0 Proc near
    pushad
    mov ebx, eax
    and ebx, 7
    mov dl, ansiMap[ebx]
    mov colorSeq[5], dl
    mov colorSeq[2], '0'
    test eax, 8
    jz colorWrite
    mov colorSeq[2], '1'
colorWrite:
    mov ecx, offset colorSeq
    mov edx, COLOR_LEN
    call WriteBytes
    popad
    ret
_SetTextColor@0 ENDP
END
