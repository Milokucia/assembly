;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;winner.asm - DecideWinner and ShowResult
;
;The choices are numbered so each one beats the one just below it, wrapping
;around: Paper(2) beats Rock(1), Scissors(3) beats Paper(2), Rock(1) beats
;Scissors(3). That makes the winner one subtraction and one division:
;   result = (player - computer + 3) mod 3
;   0 = tie, 1 = player wins, 2 = computer wins
;The +3 keeps the number positive (player - computer is -2..2) so DIV works.

.386P
.model flat
include rps.inc

.data
tieMsg      byte 'It''s a tie!',13,10,0
winMsg      byte 'You win this round!',13,10,0
loseMsg     byte 'The computer wins this round.',13,10,0
;both tables are indexed by the result 0..2
resultMsgs   dword offset tieMsg, offset winMsg, offset loseMsg
resultColors dword COLOR_YELLOW, COLOR_LIGHTGREEN, COLOR_LIGHTRED

.code

;int DecideWinner(int player, int computer)
;stdcall: callee removes the 8 bytes of arguments with ret 8
;returns RESULT_TIE, RESULT_WIN or RESULT_LOSE in eax
DecideWinner Proc near
    push ebp
    mov ebp, esp
    push ebx

    mov eax, [ebp+8]                ;eax = player
    sub eax, [ebp+12]               ;eax = player - computer  (-2..2)
    add eax, 3                      ;eax = 1..5, never negative
    xor edx, edx                    ;DIV divides edx:eax, so edx must be 0
    mov ebx, 3
    div ebx                         ;edx = eax mod 3
    mov eax, edx

    pop ebx
    mov esp, ebp
    pop ebp
    ret 8
DecideWinner ENDP

;void ShowResult(int result)
;stdcall: callee removes the 4-byte argument with ret 4
;prints the round result in its color: yellow tie, green win, red lose
ShowResult Proc near
    push ebp
    mov ebp, esp
    push ebx

    mov ebx, [ebp+8]                ;ebx = result 0..2
    mov eax, resultColors[ebx*4]
    call _SetTextColor@0
    mov edx, resultMsgs[ebx*4]
    call _WriteString@0
    mov eax, COLOR_LIGHTGRAY        ;back to normal text
    call _SetTextColor@0

    pop ebx
    mov esp, ebp
    pop ebp
    ret 4
ShowResult ENDP
end
