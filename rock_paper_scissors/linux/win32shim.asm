; Linux replacements for Windows API functions used in class programs.
; Link this with your program instead of kernel32.lib when building on Linux.

.386P
.model flat

public _ExitProcess@4
public _GetStdHandle@4
public _WriteConsoleA@20
public _ReadConsoleA@20

.code
; ExitProcess(exitCode) - stdcall, 1 argument
_ExitProcess@4 PROC near
    mov ebx, [esp+4]    ; exit code
    mov eax, 1          ; sys_exit
    int 80h
_ExitProcess@4 ENDP

; GetStdHandle(nStdHandle) - stdcall, 1 argument
; -10 (input) -> fd 0, -11 (output) -> fd 1, -12 (error) -> fd 2
_GetStdHandle@4 PROC near
    mov eax, -10
    sub eax, [esp+4]    ; fd = -10 - nStdHandle
    ret 4
_GetStdHandle@4 ENDP

; WriteConsoleA(handle, buffer, count, written*, reserved) - stdcall, 5 arguments
; Returns 1 on success, 0 on failure.
_WriteConsoleA@20 PROC near
    push ebx            ; ebx is callee-saved
    mov ebx, [esp+8]    ; fd
    mov ecx, [esp+12]   ; buffer
    mov edx, [esp+16]   ; count
    mov eax, 4          ; sys_write
    int 80h
    mov ecx, [esp+20]   ; written*
    test eax, eax
    js failed
    test ecx, ecx
    jz done
    mov [ecx], eax
done:
    mov eax, 1
    pop ebx
    ret 20
failed:
    test ecx, ecx
    jz noWritten
    mov dword ptr [ecx], 0
noWritten:
    xor eax, eax
    pop ebx
    ret 20
_WriteConsoleA@20 ENDP

; ReadConsoleA(handle, buffer, count, read*, inputControl) - stdcall, 5 arguments
; Returns 1 on success, 0 on failure.
_ReadConsoleA@20 PROC near
    push ebx            ; ebx is callee-saved
    mov ebx, [esp+8]    ; fd
    mov ecx, [esp+12]   ; buffer
    mov edx, [esp+16]   ; count
    mov eax, 3          ; sys_read
    int 80h
    mov ecx, [esp+20]   ; read*
    test eax, eax
    js rfailed
    test ecx, ecx
    jz rdone
    mov [ecx], eax
rdone:
    mov eax, 1
    pop ebx
    ret 20
rfailed:
    test ecx, ecx
    jz noRead
    mov dword ptr [ecx], 0
noRead:
    xor eax, eax
    pop ebx
    ret 20
_ReadConsoleA@20 ENDP
END
