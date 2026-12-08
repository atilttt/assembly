#!/bin/bash 

file="$1"


if [[ -z "$file" ]]; then 
    printf "Нада файл передать, типа ./asm.sh asm.asm\n"
    exit 1
fi 

fileo="${file%.asm}"

nasm -f elf32 -g -F dwarf -o "${fileo}.o" "$file" || exit 1
ld -m elf_i386 -o "$fileo" "${fileo}.o"
