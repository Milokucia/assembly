;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;computer.asm - GetComputerChoice (RandomRange)
;RandomRange(n) gives 0..n-1, so ask for 0..2 and add 1 to get 1..3.
;main calls Randomize once at the start so each run is different.

.386P
.model flat
include rps.inc

.code

;int GetComputerChoice()
;no arguments, returns 1..3 in eax
GetComputerChoice Proc near
    mov eax, SCISSORS               ;n = 3
    call _RandomRange@0             ;eax = 0..2
    inc eax                         ;eax = 1..3
    ret
GetComputerChoice ENDP
end
