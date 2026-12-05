section .data
    ; Строка для вывода. 10 - это код символа перевода строки (\n)
    msg db "Hello, World!", 10  
    ; Вычисляем длину строки (размер памяти минус адрес начала)
    len equ $ - msg             
    
    ; Сообщение об ошибке (на случай, если syscall вернет отрицательное значение)
    err_msg db "Error: sys_write failed!", 10
    err_len equ $ - err_msg

section .text
    global _start

_start:
    ; ПОДГОТОВКА К СИСТЕМНОМУ ВЫЗОВУ sys_write (код 1)
    mov rax, 1          ; Загружаем в rax номер вызова sys_write (1)
    mov rdi, 1          ; Загружаем в rdi файловый дескриптор: 1 = stdout (консоль)
    mov rsi, msg        ; Загружаем в rsi адрес начала нашей строки
    mov rdx, len        ; Загружаем в rdx длину строки
    syscall             ; Вызываем ядро ОС (выполняем вывод)

    ; ИСПРАВЛЕНИЕ НЕДОСТАТКА: проверка на ошибку
    ; Ядро возвращает результат в rax. Если rax < 0, значит была ошибка.
    cmp rax, 0          ; Сравниваем регистр rax (результат) с нулем
    jl error_handler    ; Если rax < 0 (jl = jump if less), прыгаем на error_handler

    ; СИСТЕМНЫЙ ВЫЗОВ sys_exit (код 60) - успешный выход
    mov rax, 60         ; Загружаем номер вызова sys_exit (60)
    xor rdi, rdi        ; Обнуляем rdi (код возврата 0). xor быстрее и короче, чем mov rdi, 0
    syscall             ; Вызываем ядро ОС (завершаем программу)

error_handler:
    ; Если мы здесь, значит sys_write вернул ошибку
    ; Выводим сообщение об ошибке в поток stderr (дескриптор 2)
    mov rax, 1          ; sys_write
    mov rdi, 2          ; 2 = stderr (поток ошибок)
    mov rsi, err_msg    ; адрес сообщения об ошибке
    mov rdx, err_len    ; длина сообщения
    syscall

    ; Завершаем работу программы с кодом ошибки 1
    mov rax, 60         ; sys_exit
    mov rdi, 1          ; код возврата 1
    syscall