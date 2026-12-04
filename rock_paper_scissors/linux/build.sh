#!/bin/sh
# Build Rock-Paper-Scissors on Linux for testing (JWasm + gcc).
# irvine_shim.asm stands in for Irvine32.lib, win32shim.asm for kernel32.lib.
# Output: build/rps (the game) and build/test_winner (the 9-pair test).
set -e
cd "$(dirname "$0")"
SRC=../RockPaperScissors
mkdir -p build

for f in main player computer winner score; do
    jwasm -q -elf -I$SRC -Fobuild/$f.o $SRC/$f.asm
done
jwasm -q -elf -I$SRC -Fobuild/test_winner.o test_winner.asm
jwasm -q -elf -Fobuild/irvine_shim.o irvine_shim.asm
jwasm -q -elf -Fobuild/win32shim.o win32shim.asm

LINK="gcc -m32 -nostdlib -static -e main"
$LINK -o build/rps build/main.o build/player.o build/computer.o \
      build/winner.o build/score.o build/irvine_shim.o build/win32shim.o
$LINK -o build/test_winner build/test_winner.o build/winner.o \
      build/irvine_shim.o build/win32shim.o
echo "built build/rps and build/test_winner"
