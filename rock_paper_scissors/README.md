# Rock-Paper-Scissors (x86 MASM, Irvine32)

Milo Kucia, team Jump If Not Zero

Pick 1 = Rock, 2 = Paper, 3 = Scissors. The computer picks at random.
First to 3 round wins takes the match, then you can play again.

## Files

| File | Module |
|------|--------|
| `RockPaperScissors/main.asm` | main / GameLoop, ShowChoices (string-offset table) |
| `RockPaperScissors/player.asm` | GetPlayerChoice: ReadInt + 1-3 check |
| `RockPaperScissors/computer.asm` | GetComputerChoice: RandomRange(3) + 1 |
| `RockPaperScissors/winner.asm` | DecideWinner `(player - computer + 3) mod 3`, ShowResult in color |
| `RockPaperScissors/score.asm` | scores in memory, ResetScore, AddScore, ShowScore, PlayAgain |
| `RockPaperScissors/rps.inc` | shared constants and EXTERNDEFs |
| `linux/` | Linux test build only (not part of the Visual Studio project) |

## Visual Studio (Windows)

Open `RockPaperScissors.sln`. The project links `Irvine32.lib` from `C:\Irvine`;
change *Linker > General > Additional Library Directories* if yours is elsewhere.

## Linux (testing)

```
linux/build.sh
linux/build/test_winner; echo $?   # all 9 pairs, 0 = pass
linux/build/rps                    # play
```

`linux/irvine_shim.asm` stands in for Irvine32.lib using `int 80h`, the same way
`win32shim.asm` stands in for kernel32.lib.
