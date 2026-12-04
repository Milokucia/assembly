;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;player.asm - GetPlayerChoice (input + validation)
;Shows the menu and reads a number with ReadInt. Anything that is not
;1, 2 or 3 (0, 4, -1, letters, an empty line, a huge number) is rejected
;and the player is asked again.

.386P
.model flat
include rps.inc

.data
menuMsg     byte '  1) Rock',13,10
            byte '  2) Paper',13,10
            byte '  3) Scissors',13,10
            byte 'Your choice: ',0
badMsg      byte 'Please enter 1, 2, or 3.',13,10,0

.code

;int GetPlayerChoice()
;no arguments, returns 1..3 in eax
GetPlayerChoice Proc near
askAgain:
    mov edx, offset menuMsg
    call _WriteString@0
    call _ReadInt@0                 ;eax = number typed
    jo badInput                     ;OF = 1: not a number (or too big)
    cmp eax, ROCK
    jl badInput                     ;signed compare so -1 is rejected too
    cmp eax, SCISSORS
    jg badInput
    ret                             ;eax = 1..3

badInput:
    mov edx, offset badMsg
    call _WriteString@0
    jmp askAgain
GetPlayerChoice ENDP
end
