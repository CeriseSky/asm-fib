#!/bin/sh

nasm -f elf64 fib.asm -o fib.o
ld fib.o -o fib

