;Milo Kucia
;Dec 1 2026
;Rock-Paper-Scissors Project for assembly class
;rps.inc - shared by every .asm file in the project (include rps.inc).
;Holds the external procedure names and the constants for the game.

;----- Irvine32 procedures (Irvine32.lib) -----
;Irvine32 passes arguments in registers, not on the stack, so every name
;ends in @0 (zero bytes of stack arguments). They save all other registers.
;externdef only goes into the .obj if the file actually uses the name.
externdef _WriteString@0: near   ;EDX = address of 0-terminated string
externdef _WriteChar@0: near     ;AL  = character to print
externdef _WriteDec@0: near      ;EAX = unsigned number to print
externdef _Crlf@0: near          ;move to the next line
externdef _ReadInt@0: near       ;EAX = signed number typed, OF = 1 if not a number
externdef _ReadChar@0: near      ;AL  = key pressed (no Enter needed)
externdef _Randomize@0: near     ;seed the random number generator from the clock
externdef _RandomRange@0: near   ;EAX = n in, EAX = random 0..n-1 out
externdef _SetTextColor@0: near  ;EAX = foreground + (background * 16)

;----- Windows (kernel32.lib) -----
externdef _ExitProcess@4: near   ;ExitProcess(exitCode)

;----- procedures in this project -----
;externdef works both ways: public in the file that defines the name,
;extern in every other file.
externdef GetPlayerChoice: near     ;player.asm   eax = 1..3
externdef GetComputerChoice: near   ;computer.asm eax = 1..3
externdef DecideWinner: near        ;winner.asm   DecideWinner(player, computer)
externdef ShowResult: near          ;winner.asm   ShowResult(result)
externdef ResetScore: near          ;score.asm
externdef AddScore: near            ;score.asm    AddScore(result)
externdef ShowScore: near           ;score.asm
externdef PlayAgain: near           ;score.asm    eax = 1 yes, 0 no

;----- data in score.asm -----
externdef playerWins: dword
externdef compWins: dword
externdef ties: dword

;----- choices -----
ROCK        equ 1
PAPER       equ 2
SCISSORS    equ 3

;----- DecideWinner results: (player - computer + 3) mod 3 -----
RESULT_TIE  equ 0
RESULT_WIN  equ 1
RESULT_LOSE equ 2

WIN_SCORE   equ 3                   ;first to 3 wins the match

;----- Irvine32 text colors (same numbers as Irvine32.inc) -----
COLOR_LIGHTGRAY  equ 7              ;normal console text
COLOR_LIGHTGREEN equ 10
COLOR_LIGHTCYAN  equ 11
COLOR_LIGHTRED   equ 12
COLOR_YELLOW     equ 14
