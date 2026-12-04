;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;main.asm - main / GameLoop
;Plays rounds until the player or the computer has 3 wins, shows the match
;winner, then asks to play again. ShowChoices prints both picks by looking
;the names up in a table of string offsets.

.386P
.model flat
include rps.inc

.data
titleMsg    byte 13,10,'==== Rock - Paper - Scissors ====',13,10
            byte 'First to 3 wins the match.',13,10,0
roundMsg    byte 13,10,'--- Round ',0
roundEnd    byte ' ---',0
youPicked   byte 'You picked:      ',0
compPicked  byte 'Computer picked: ',0
youMatch    byte 13,10,'*** YOU WIN THE MATCH! ***',13,10,0
compMatch   byte 13,10,'*** THE COMPUTER WINS THE MATCH! ***',13,10,0
byeMsg      byte 'Thanks for playing!',13,10,0

rockStr     byte 'Rock',0
paperStr    byte 'Paper',0
scissorsStr byte 'Scissors',0
;choice 1..3 -> name. Each entry is a DWORD, so entry n is at (n-1)*4.
choiceNames dword offset rockStr, offset paperStr, offset scissorsStr

round       dword 0                 ;round number in this match

.code

main Proc near
_main:
    call _Randomize@0               ;seed once, or the computer picks the same every run

matchTop:
    call ResetScore                 ;new match: all scores back to 0
    mov round, 0
    mov edx, offset titleMsg
    call _WriteString@0

roundTop:
    inc round
    mov edx, offset roundMsg        ;--- Round n ---
    call _WriteString@0
    mov eax, round
    call _WriteDec@0
    mov edx, offset roundEnd
    call _WriteString@0
    call _Crlf@0

    call GetPlayerChoice            ;eax = 1..3
    mov ebx, eax                    ;ebx = player
    call GetComputerChoice          ;eax = 1..3
    mov esi, eax                    ;esi = computer

    push esi                        ;ShowChoices(player, computer)
    push ebx
    call ShowChoices

    push esi                        ;DecideWinner(player, computer)
    push ebx
    call DecideWinner               ;eax = RESULT_TIE / WIN / LOSE
    mov edi, eax

    push edi                        ;ShowResult(result)
    call ShowResult
    push edi                        ;AddScore(result)
    call AddScore
    call ShowScore

    cmp playerWins, WIN_SCORE
    jae playerWonMatch
    cmp compWins, WIN_SCORE
    jae compWonMatch
    jmp roundTop                    ;nobody at 3 yet

playerWonMatch:
    mov eax, COLOR_LIGHTGREEN
    mov edx, offset youMatch
    jmp showMatch
compWonMatch:
    mov eax, COLOR_LIGHTRED
    mov edx, offset compMatch
showMatch:
    call _SetTextColor@0
    call _WriteString@0
    mov eax, COLOR_LIGHTGRAY
    call _SetTextColor@0

    call PlayAgain                  ;eax = 1 yes, 0 no
    test eax, eax
    jnz matchTop

    mov edx, offset byeMsg
    call _WriteString@0
    push 0
    call _ExitProcess@4
main ENDP

;void ShowChoices(int player, int computer)
;stdcall: callee removes the 8 bytes of arguments with ret 8
ShowChoices Proc near
    push ebp
    mov ebp, esp

    mov edx, offset youPicked
    call _WriteString@0
    mov eax, [ebp+8]                ;eax = player 1..3
    mov edx, choiceNames[eax*4-4]   ;edx = offset of its name
    call _WriteString@0
    call _Crlf@0

    mov edx, offset compPicked
    call _WriteString@0
    mov eax, [ebp+12]               ;eax = computer 1..3
    mov edx, choiceNames[eax*4-4]
    call _WriteString@0
    call _Crlf@0

    mov esp, ebp
    pop ebp
    ret 8
ShowChoices ENDP
end main
