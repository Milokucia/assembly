;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;test_winner.asm - checks DecideWinner against the rules for all 9 pairs.
;Prints one line per pair and exits with the number of failures
;(0 = all pass, see it with echo $?). Linux testing only.

.386P
.model flat
include rps.inc

.data
;expected[player-1][computer-1]
;             vs Rock      vs Paper     vs Scissors
expected dword RESULT_TIE,  RESULT_LOSE, RESULT_WIN    ;player Rock
         dword RESULT_WIN,  RESULT_TIE,  RESULT_LOSE   ;player Paper
         dword RESULT_LOSE, RESULT_WIN,  RESULT_TIE    ;player Scissors
names    byte 'R','P','S'
lineMsg  byte '  vs  ',0
gotMsg   byte '  result ',0
okMsg    byte '  ok',0
failMsg  byte '  FAIL',0
failures dword 0

.code

main Proc near
_main:
    mov ebx, ROCK                   ;ebx = player
playerLoop:
    mov esi, ROCK                   ;esi = computer
compLoop:
    mov al, names[ebx-1]
    call _WriteChar@0
    mov edx, offset lineMsg
    call _WriteString@0
    mov al, names[esi-1]
    call _WriteChar@0

    push esi                        ;DecideWinner(player, computer)
    push ebx
    call DecideWinner
    mov edx, offset gotMsg
    call _WriteString@0
    call _WriteDec@0

    ;index = (player-1)*3 + (computer-1)
    lea ecx, [ebx-1]
    imul ecx, ecx, 3
    add ecx, esi
    dec ecx
    mov edx, offset okMsg
    cmp eax, expected[ecx*4]
    je printStatus
    inc failures
    mov edx, offset failMsg
printStatus:
    call _WriteString@0
    call _Crlf@0

    inc esi
    cmp esi, SCISSORS
    jbe compLoop
    inc ebx
    cmp ebx, SCISSORS
    jbe playerLoop

    push failures
    call _ExitProcess@4
main ENDP
end main
