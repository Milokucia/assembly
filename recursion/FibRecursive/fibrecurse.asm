;Milo Kucia
;Nov 29 2026
;FibRecursive Project for assembly class
;fibrecurse(n) returns the nth Fibonacci number in eax by calling itself:
;   fib(0) = 0, fib(1) = 1
;   fib(n) = fib(n-1) + fib(n-2)

.386P
.model flat
public fibrecurse           ;let main.asm call it

.code

;int fibrecurse(int n)
;stdcall: callee removes the 4-byte argument with ret 4
fibrecurse Proc near
    push ebp
    mov ebp, esp
    push ebx                ;ebx holds fib(n-1) across the second call

    mov eax, [ebp+8]        ;eax = n
    cmp eax, 1
    jbe done                ;base case: n = 0 or 1, fib(n) = n (already in eax)

    dec eax
    push eax                ;fibrecurse(n-1)
    call fibrecurse
    mov ebx, eax            ;ebx = fib(n-1)

    mov eax, [ebp+8]
    sub eax, 2
    push eax                ;fibrecurse(n-2)
    call fibrecurse         ;eax = fib(n-2)

    add eax, ebx            ;eax = fib(n-1) + fib(n-2)
done:
    pop ebx
    mov esp, ebp
    pop ebp
    ret 4
fibrecurse ENDP
end
