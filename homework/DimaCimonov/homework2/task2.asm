section .data
    filename db "output.txt", 0     ; Имя файла, 0 в конце обязателен
    msg db "Hello world", 10        ; Что будем писать в файл (10 - \n)
    msg_len equ $ - msg

    ; ANSI escape-последовательность для красного цвета: \033[31m
    ; \033 - это символ Escape (код 27 в ASCII)
    err_msg db 27, "[31mError: Failed to open or write to file!", 27, "[0m", 10
    err_len equ $ - err_msg

section .text
    global _start

_start:
    ; --- 1. Открываем файл (sys_open) ---
    mov rax, 2          ; sys_open (номер 2)
    mov rdi, filename   ; Указатель на имя файла
    ; Флаги: O_WRONLY (1) | O_CREAT (0x40) | O_TRUNC (0x200) = 0x241
    mov rsi, 0x241      
    mov rdx, 0644q      ; Права доступа (rw-r--r--) в восьмеричной системе
    syscall

    cmp rax, 0          ; Проверяем на ошибку
    jl print_error      ; Если ошибка, прыгаем на вывод ошибки

    mov r8, rax         ; Сохраняем файловый дескриптор (fd) в регистр r8

    ; --- 2. Пишем в файл (sys_write) ---
    mov rax, 1          ; sys_write
    mov rdi, r8         ; Файловый дескриптор (из r8)
    mov rsi, msg        ; Указатель на данные
    mov rdx, msg_len    ; Длина данных
    syscall

    cmp rax, 0          ; Проверяем на ошибку
    jl print_error

    ; --- 3. Закрываем файл (sys_close) ---
    mov rax, 3          ; sys_close
    mov rdi, r8         ; Файловый дескриптор
    syscall

    ; --- 4. Успешный выход ---
    mov rax, 60         ; sys_exit
    mov rdi, 0
    syscall

print_error:
    ; Выводим красное сообщение в консоль (stderr)
    mov rax, 1          ; sys_write
    mov rdi, 2          ; stderr
    mov rsi, err_msg
    mov rdx, err_len
    syscall

    ; Выход с кодом 1
    mov rax, 60         ; sys_exit
    mov rdi, 1
    syscall