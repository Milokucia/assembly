;Milo Kucia
;Nov 29 2026
;FibRecursive Project for assembly class
;main reads n from memory and calls fibrecurse(n), which is in fibrecurse.asm.
;The nth Fibonacci number is left in eax.

.386P
.model flat
extern _ExitProcess@4: near
extern fibrecurse: near     ;defined in fibrecurse.asm

.data
n dd 10                     ;term to find (fib(10) = 55)

.code

main Proc near
_main:
    push n                  ;fibrecurse(n)
    call fibrecurse         ;eax = fib(n)

    push eax                ;exit code = answer (see it with echo $?)
    call _ExitProcess@4
main ENDP
end main
