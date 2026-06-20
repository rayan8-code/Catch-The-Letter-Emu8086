org 100h

.data
    msg_title    db 'CATCH THE LETTERS - EMU8086 VERSION', '$'
    msg_score    db 'Score: ', '$'
    msg_level    db 'Level: ', '$'
    msg_catches  db '  Catch: ', '$'
    msg_slash    db '/10', '$'

    msg_gameover db 'GAME OVER! Wrong key pressed!', 0Dh, 0Ah
                 db 'Final Score: ', '$'
    msg_youwin   db 'YOU WIN! Congratulations!', 0Dh, 0Ah
                 db 'Final Score: ', '$'
    msg_press    db 0Dh, 0Ah, 'Press any key to exit...', '$'

    char         db ?
    row          db 0
    col          db 0

    score        dw 0
    level        dw 1
    catches      dw 0

    random_seed  dw 1234h

.code
start:
    mov ax, 0003h
    int 10h

    mov dh, 0
    mov dl, 20
    call set_cursor
    mov dx, offset msg_title
    mov ah, 09h
    int 21h

game_loop:
    call update_stats
    call generate_letter
    mov row, 2

fall_loop:
    mov dh, row
    mov dl, col
    call set_cursor
    mov al, ' '
    call print_char

    inc row
    cmp row, 24
    jae game_over

    mov dh, row
    mov dl, col
    call set_cursor
    mov al, char
    call print_char

    call wait_a_bit

    cmp ax, 1
    je caught_it
    cmp ax, 0FFFFh
    je game_over

    jmp fall_loop

caught_it:
    mov dh, row
    mov dl, col
    call set_cursor
    mov al, ' '
    call print_char

    inc score

    inc catches
    cmp catches, 10
    jb not_level_up

    mov catches, 0

    mov ax, level
    cmp ax, 10
    je you_win

    inc level

not_level_up:
    call update_stats
    jmp game_loop

game_over:
    mov ax, 0003h
    int 10h

    mov dh, 10
    mov dl, 15
    call set_cursor
    mov dx, offset msg_gameover
    mov ah, 09h
    int 21h

    mov ax, score
    call print_word

    mov dx, offset msg_press
    mov ah, 09h
    int 21h

    mov ah, 00h
    int 16h
    ret

you_win:
    mov ax, 0003h
    int 10h

    mov dh, 10
    mov dl, 15
    call set_cursor
    mov dx, offset msg_youwin
    mov ah, 09h
    int 21h

    mov ax, score
    call print_word

    mov dx, offset msg_press
    mov ah, 09h
    int 21h

    mov ah, 00h
    int 16h
    ret

set_cursor:
    mov ah, 02h
    mov bh, 0
    int 10h
    ret

print_char:
    mov ah, 0Eh
    mov bh, 0
    int 10h
    ret

generate_letter:
    call get_random
    xor dx, dx
    mov bx, 61
    div bx
    add dl, 10
    mov col, dl

    call get_random
    xor dx, dx
    mov bx, 26
    div bx
    add dl, 65
    mov char, dl
    ret

get_random:
    mov ax, [random_seed]
    mov bx, 25173
    mul bx
    add ax, 13849
    mov [random_seed], ax
    ret

update_stats:
    mov dh, 1
    mov dl, 0
    call set_cursor
    mov dx, offset msg_score
    mov ah, 09h
    int 21h
    mov ax, score
    call print_word

    mov dh, 1
    mov dl, 60
    call set_cursor
    mov dx, offset msg_level
    mov ah, 09h
    int 21h
    mov ax, level
    call print_word

    mov dh, 1
    mov dl, 30
    call set_cursor
    mov dx, offset msg_catches
    mov ah, 09h
    int 21h
    mov ax, catches
    call print_word
    mov dx, offset msg_slash
    mov ah, 09h
    int 21h
    ret

print_word:
    push ax
    push bx
    push cx
    push dx

    mov cx, 0
    mov bx, 10
pw_div_loop:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz pw_div_loop

pw_print_loop:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop pw_print_loop

    pop dx
    pop cx
    pop bx
    pop ax
    ret

wait_a_bit:
    push bx
    push cx
    push dx

    mov ax, level
    cmp ax, 10
    jbe wab_ok_level
    mov ax, 10
wab_ok_level:
    mov cx, 10
    sub cx, ax
    cmp cx, 3
    jge wab_do_show
    mov cx, 3
wab_do_show:

    mov ah, 00h
    int 1Ah
    mov bx, dx

show_poll_loop:
    mov ah, 01h
    int 16h
    jnz wab_got_key_show

    mov ah, 00h
    int 1Ah
    sub dx, bx
    cmp dx, cx
    jb show_poll_loop

    jmp wab_do_hide

wab_got_key_show:
    mov ah, 00h
    int 16h
    call normalize_key
    cmp al, char
    je wab_return_caught
    jmp wab_return_wrong

wab_do_hide:
    mov dh, row
    mov dl, col
    call set_cursor
    mov al, ' '
    call print_char

    mov ax, level
    cmp ax, 5
    jbe wab_hide_slow
    mov cx, 1
    jmp wab_hide_go
wab_hide_slow:
    mov cx, 3
wab_hide_go:
    mov ah, 00h
    int 1Ah
    mov bx, dx

hide_poll_loop:
    mov ah, 01h
    int 16h
    jnz wab_got_key_hide

    mov ah, 00h
    int 1Ah
    sub dx, bx
    cmp dx, cx
    jb hide_poll_loop

    jmp wab_return_normal

wab_got_key_hide:
    mov ah, 00h
    int 16h
    call normalize_key
    cmp al, char
    je wab_return_caught
    jmp wab_return_wrong

wab_return_normal:
    mov ax, 0
    jmp wab_exit

wab_return_caught:
    mov ax, 1
    jmp wab_exit

wab_return_wrong:
    mov ax, 0FFFFh

wab_exit:
    pop dx
    pop cx
    pop bx
    ret

normalize_key:
    cmp al, 'a'
    jb nk_done
    cmp al, 'z'
    ja nk_done
    sub al, 32
nk_done:
    ret

ret


