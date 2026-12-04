;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;score.asm - Scoreboard / PlayAgain
;The three counters live here in memory. main reads playerWins and
;compWins to see when someone reaches 3.

.386P
.model flat
include rps.inc

.data
playerWins  dword 0
compWins    dword 0
ties        dword 0

scoreMsg    byte 'Score  You: ',0
compMsg     byte '   Computer: ',0
tiesMsg     byte '   Ties: ',0
againMsg    byte 'Play again? (y/n): ',0

.code

;void ResetScore()
;sets all three counters to 0 at the start of each match
ResetScore Proc near
    mov playerWins, 0
    mov compWins, 0
    mov ties, 0
    ret
ResetScore ENDP

;void AddScore(int result)
;stdcall: callee removes the 4-byte argument with ret 4
;adds 1 to the counter that matches the round result
AddScore Proc near
    push ebp
    mov ebp, esp

    mov eax, [ebp+8]                ;eax = result
    cmp eax, RESULT_WIN
    je addWin
    cmp eax, RESULT_LOSE
    je addLose
    inc ties                        ;RESULT_TIE
    jmp addDone
addWin:
    inc playerWins
    jmp addDone
addLose:
    inc compWins
addDone:
    mov esp, ebp
    pop ebp
    ret 4
AddScore ENDP

;void ShowScore()
;prints: Score  You: x   Computer: y   Ties: z
ShowScore Proc near
    mov edx, offset scoreMsg
    call _WriteString@0
    mov eax, playerWins
    call _WriteDec@0
    mov edx, offset compMsg
    call _WriteString@0
    mov eax, compWins
    call _WriteDec@0
    mov edx, offset tiesMsg
    call _WriteString@0
    mov eax, ties
    call _WriteDec@0
    call _Crlf@0
    ret
ShowScore ENDP

;int PlayAgain()
;asks until the player presses y or n (either case)
;returns 1 in eax for yes, 0 for no
PlayAgain Proc near
askAgain:
    mov eax, COLOR_LIGHTCYAN
    call _SetTextColor@0
    mov edx, offset againMsg
    call _WriteString@0
    mov eax, COLOR_LIGHTGRAY
    call _SetTextColor@0

    call _ReadChar@0                ;al = key, ReadChar does not echo it
    call _WriteChar@0               ;so print it ourselves
    call _Crlf@0
    or al, 20h                      ;'Y' -> 'y', 'N' -> 'n' (sets the lowercase bit)
    cmp al, 'y'
    je yes
    cmp al, 'n'
    jne askAgain                    ;any other key: ask again
    xor eax, eax                    ;no
    ret
yes:
    mov eax, 1
    ret
PlayAgain ENDP
end
