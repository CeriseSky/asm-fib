%if 0
    <one line to give the program's name and a brief idea of what it does.>
    Copyright (C) 2025  Indigo Carmine (CeriseSky)

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
%endif

section .text
global _start

default rel

; %1 = opcode
%macro linux_args0 1
push rax
push rcx
mov rax, %1
%endmacro

%macro linux_clean0 0
pop rcx
pop rax
%endmacro

; %1 = opcode
; %2 = arg1
%macro linux_args1 2
push rdi
linux_args0 %1
mov rdi, %2
%endmacro

%macro linux_clean1 0
linux_clean0
pop rdi
%endmacro

; %1 = opcode
; %2 = arg1
; %3 = arg2
%macro linux_args2 3
push rsi
linux_args1 %1, %2
mov rsi, %3
%endmacro

%macro linux_clean2 0
linux_clean1
pop rsi
%endmacro

; %1 = opcode
; %2 = arg1
; %3 = arg2
; %4 = arg3
%macro linux_args3 4
push rdx
linux_args2 %1, %2, %3
mov rdx, %4
%endmacro

%macro linux_clean3 0
linux_clean2
pop rdx
%endmacro

%define LINUX_OPCODE_WRITE 1h
%define LINUX_OPCODE_EXIT 3ch

%define LINUX_FD_STDOUT 1


; %1 = file descriptor
; %2 = source buffer
; %3 = buffer size in bytes
%macro linux_write 3
linux_args3 LINUX_OPCODE_WRITE, %1, %2, %3
syscall
linux_clean3
%endmacro

; %1 = error code
%macro linux_exit 1
linux_args1 LINUX_OPCODE_EXIT, %1
syscall
linux_clean1
%endmacro

%define LIMIT 25

_start:
  mov rax, 0
  mov rbx, 1

  mov rcx, 2
  .loop:
    lea rdi, [rax + rbx]
    mov rax, rbx
    mov rbx, rdi

    inc rcx
    cmp rcx, LIMIT
    jna .loop

  push rdi

  linux_write LINUX_FD_STDOUT, msg1, msg1_len

  mov rdi, LIMIT
  mov rsi, 10
  call _print_number

  linux_write LINUX_FD_STDOUT, msg2, msg2_len

  pop rdi
  call _print_number

  linux_write LINUX_FD_STDOUT, msg3, msg3_len
  linux_exit 0

; %rdi = number
; %rsi = base
%define MAX_BUFFER_SIZE 64
_print_number:
  push rbp
  mov rbp, rsp

  sub rsp, MAX_BUFFER_SIZE

  cmp rsi, 16
  jna .start

  mov rsi, 16 ; this function only supports bases up to 16

  .start:

  push rdi
  push rcx
  xor rcx, rcx
  mov rax, rdi

  .loop:
    xor rdx, rdx
    div rsi

    mov dl, [_print_number_characters + rdx]
    mov byte [rbp - MAX_BUFFER_SIZE + rcx], dl

    test rax, rax
    jz .end
    cmp rcx, MAX_BUFFER_SIZE - 1
    jae .end
    inc rcx
    jmp .loop
  .end:

  .loop2:
    mov dl, [rbp - MAX_BUFFER_SIZE + rcx]
    mov byte [_print_number_current], dl
    linux_write LINUX_FD_STDOUT, _print_number_current, 1
    test rcx, rcx
    jz .end2
    dec rcx
    jmp .loop2
  .end2:

  pop rcx
  pop rdi
  mov rsp, rbp
  pop rbp
  ret
_print_number_characters: db "0123456789ABCDEF"

section .data
%define LF 0ah

_print_number_current: db 0
msg1: db "The "
msg1_len equ $-msg1
msg2: db "th fibonacci number is: "
msg2_len equ $-msg2
msg3: db LF
msg3_len equ $-msg3

