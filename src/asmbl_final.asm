.data
pts1:       .word 3          # Pontos iniciais do Player 1
pts2:       .word 3          # Pontos iniciais do Player 2
blocked1:   .word 0          # 1 = proximo feedback do Player 1 bloqueado
blocked2:   .word 0          # 1 = proximo feedback do Player 2 bloqueado

word1:      .space 6
word2:      .space 6

guesses1:   .space 30
guesses2:   .space 30

feedbacks1: .space 30
feedbacks2: .space 30

revealed1:  .asciiz "_____"  # Dica da palavra do P2 (para o P1)
revealed2:  .asciiz "_____"  # Dica da palavra do P1 (para o P2)

input:      .space 6
feedback:   .space 6

# Mensagens
msg_p1_secret: .asciiz "\nPlayer 1 - Entre sua palavra secreta: "
msg_p2_secret: .asciiz "\nPlayer 2 - Entre sua palavra secreta: "

msg_start:     .asciiz "=== ASMBL ===\n"
msg_ui_player: .asciiz "Player "
msg_ui_tries:  .asciiz " | Tentativas: "
msg_ui_pts:    .asciiz " | Pontos: "
msg_ui_hint:   .asciiz "\nDica: "
msg_ui_hist:   .asciiz "Historico:\n"
msg_ui_indent: .asciiz "  "
msg_ui_paren:  .asciiz ") "
msg_ui_arrow:  .asciiz " -> "

msg_menu:      .asciiz "\n0. Fazer tentativa\n1. Revelar letra (1pt)\n2. Bloquear feedback adversario (2pt)\nEscolha: "

msg_p1_turn:   .asciiz "\nPlayer 1 - Sua tentativa: "
msg_p2_turn:   .asciiz "\nPlayer 2 - Sua tentativa: "

msg_feedback:  .asciiz "\nFeedback: "
msg_fb_blk:    .asciiz "\nFeedback bloqueado pelo adversario: "
msg_continue:  .asciiz "\n\nPressione ENTER para continuar..."

msg_no_pts:    .asciiz "\n\nPontos insuficientes!"
msg_all_rev:   .asciiz "\n\nTodas as letras ja foram reveladas!"
msg_revealed:  .asciiz "\n\nLetra revelada! Dica: "
msg_already_b: .asciiz "\n\nO feedback do adversario ja esta bloqueado!"
msg_block_ok:  .asciiz "\n\nFeedback do adversario bloqueado na proxima tentativa!"

msg_p1_win:    .asciiz "\n\nVitoria do Player 1!\n"
msg_p2_win:    .asciiz "\n\nVitoria do Player 2!\n"
msg_draw:      .asciiz "\n\nEmpate! Ninguem adivinhou a palavra.\n"

msg_reveal1:   .asciiz "A palavra do Player 1 era: "
msg_reveal2:   .asciiz "A palavra do Player 2 era: "
msg_newline:   .asciiz "\n"

msg_invalid:   .asciiz "\nEntrada invalida! Digite exatamente 5 letras minusculas (a-z)."

.text
.globl main

main:

# Le e valida word1
p1_secret:
    jal redraw_p1_secret

    la $a0, word1
    la $a1, redraw_p1_secret
    jal read_line

    la $a0, word1
    jal validate
    beq $v0, $zero, p1_secret

    jal clear_screen

# Le e valida word2
p2_secret:
    jal redraw_p2_secret

    la $a0, word2
    la $a1, redraw_p2_secret
    jal read_line

    la $a0, word2
    jal validate
    beq $v0, $zero, p2_secret

    jal clear_screen

    # Inicializar jogo
    li $s1, 1       # Jogador atual (1 ou 2)
    li $s2, 6       # Tentativas restantes do jogador 1
    li $s3, 6       # Tentativas restantes do jogador 2


# LOOP DE TURNOS
turn_loop:
    beq $s2, $zero, only_p2
    beq $s3, $zero, only_p1

    li $t9, 1
    beq $s1, $t9, select_p1
    j select_p2

only_p2:
    beq $s3, $zero, draw
    li $s1, 2
    la $s0, word1
    j start_turn

only_p1:
    li $s1, 1
    la $s0, word2
    j start_turn

select_p1:
    la $s0, word2
    j start_turn

select_p2:
    la $s0, word1


# MENU DO TURNO
start_turn:
    jal draw_turn_ui

    la $a0, msg_menu
    jal print_string

menu_wait:
    jal read_char

    beq $v0, '0', opt_guess
    beq $v0, '1', opt_reveal
    beq $v0, '2', opt_block
    j menu_wait

# OPCAO 1: Revelar letra (1pt)
opt_reveal:
    move $a0, $v0
    jal print_char

    li $t9, 1
    beq $s1, $t9, rev_p1
    la $t0, pts2
    la $t1, revealed2
    j rev_check_pts
rev_p1:
    la $t0, pts1
    la $t1, revealed1

rev_check_pts:
    lw $t2, 0($t0)
    blt $t2, 1, err_no_pts

    # Escolhe posicao inicial aleatoria (0..4) via MARS syscall 42
    li $v0, 42
    li $a0, 0
    li $a1, 5
    syscall                 # $a0 = numero aleatorio em [0, 4]

    li $t3, 0               # contador de posicoes verificadas
rev_search:
    beq $t3, 5, rev_all_done
    addu $t4, $a0, $t3
    blt $t4, 5, rev_idx_ok
    addi $t4, $t4, -5
rev_idx_ok:
    addu $t5, $t1, $t4
    lb $t6, 0($t5)
    beq $t6, '_', rev_found

    addi $t3, $t3, 1
    j rev_search

rev_found:
    addu $t6, $s0, $t4
    lb $t7, 0($t6)
    sb $t7, 0($t5)

    addi $t2, $t2, -1
    sw $t2, 0($t0)

    la $a0, msg_revealed
    jal print_string
    move $a0, $t1
    jal print_string
    la $a0, msg_continue
    jal print_string
    jal wait_enter
    j start_turn

rev_all_done:
    la $a0, msg_all_rev
    jal print_string
    la $a0, msg_continue
    jal print_string
    jal wait_enter
    j start_turn

# OPCAO 2: Bloquear feedback adversario (2pt)
opt_block:
    move $a0, $v0
    jal print_char

    li $t9, 1
    beq $s1, $t9, blk_p1
    la $t0, pts2
    la $t1, blocked1        # P2 bloqueia P1
    j blk_check_pts
blk_p1:
    la $t0, pts1
    la $t1, blocked2        # P1 bloqueia P2

blk_check_pts:
    lw $t2, 0($t0)
    blt $t2, 2, err_no_pts

    lw $t3, 0($t1)
    bne $t3, $zero, blk_already

    addi $t2, $t2, -2
    sw $t2, 0($t0)
    li $t3, 1
    sw $t3, 0($t1)

    la $a0, msg_block_ok
    jal print_string
    la $a0, msg_continue
    jal print_string
    jal wait_enter
    j start_turn

blk_already:
    la $a0, msg_already_b
    jal print_string
    la $a0, msg_continue
    jal print_string
    jal wait_enter
    j start_turn

err_no_pts:
    la $a0, msg_no_pts
    jal print_string
    la $a0, msg_continue
    jal print_string
    jal wait_enter
    j start_turn

# OPCAO 0: Fazer tentativa
opt_guess:
    move $a0, $v0
    jal print_char

get_input:
    jal redraw_guess_ui

    la $a0, input
    la $a1, redraw_guess_ui
    jal read_line

    la $a0, input
    jal validate
    beq $v0, $zero, get_input

    beq $s1, 2, store_guess2

    la $a0, input
    la $a1, guesses1
    move $a2, $s2
    jal concat_array
    j after_storing

store_guess2:
    la $a0, input
    la $a1, guesses2
    move $a2, $s3
    jal concat_array

after_storing:
    # Primeira comparacao: Posicoes corretas
    li $t3, 0
    li $t4, 5               # $t4 = acertos exatos

loop1:
    lb $t5, input($t3)
    addu $t8, $s0, $t3
    lb $t6, 0($t8)

    beq $t5, $t6, equal

    li $t7, 'X'
    addi $t4, $t4, -1
    j cont1

equal:
    li $t7, 'O'

cont1:
    sb $t7, feedback($t3)
    addi $t3, $t3, 1
    blt $t3, 5, loop1

    sb $zero, feedback+5

    # Segunda comparacao: Letras em lugar errado
    li $t3, 0

loop2:
    lb $t5, feedback($t3)
    beq $t5, 'O', cont2

    li $t6, 0
    lb $t7, input($t3)

loop_in:
    addu $t8, $s0, $t6
    lb $t8, 0($t8)

    bne $t7, $t8, cont_in

    li $t9, '+'
    sb $t9, feedback($t3)
    j cont2

cont_in:
    addi $t6, $t6, 1
    blt $t6, 5, loop_in

cont2:
    addi $t3, $t3, 1
    blt $t3, 5, loop2

    # Se acertou a palavra inteira, nao bloqueia feedback
    li $t9, 5
    beq $t4, $t9, store_fb_normal

    # Verifica bloqueio de feedback do jogador atual
    li $t9, 1
    beq $s1, $t9, chk_blk_p1
    la $t0, blocked2
    j chk_blk_load
chk_blk_p1:
    la $t0, blocked1
chk_blk_load:
    lw $t1, 0($t0)
    beq $t1, $zero, store_fb_normal

    # Consome bloqueio e substitui feedback por "?????"
    sw $zero, 0($t0)
    li $t2, 0
    li $t3, '?'
mask_fb_loop:
    sb $t3, feedback($t2)
    addi $t2, $t2, 1
    blt $t2, 5, mask_fb_loop
    sb $zero, feedback+5

    la $a0, feedback
    beq $s1, 2, store_fb2_blk
    la $a1, feedbacks1
    move $a2, $s2
    jal concat_array
    j print_fb_blocked

store_fb2_blk:
    la $a1, feedbacks2
    move $a2, $s3
    jal concat_array

print_fb_blocked:
    la $a0, msg_fb_blk
    jal print_string
    la $a0, feedback
    jal print_string
    j after_feedback

store_fb_normal:
    la $a0, feedback
    beq $s1, 2, store_feedback2

    la $a1, feedbacks1
    move $a2, $s2
    jal concat_array
    j print_feedback

store_feedback2:
    la $a1, feedbacks2
    move $a2, $s3
    jal concat_array

print_feedback:
    la $a0, msg_feedback
    jal print_string
    la $a0, feedback
    jal print_string

after_feedback:
    la $a0, msg_continue
    jal print_string
    jal wait_enter
    jal clear_screen

    # Checa vitoria
    li $t9, 5
    beq $t4, $t9, winner

    # Diminui tentativas do jogador atual e alterna turno
    li $t9, 1
    beq $s1, $t9, after_p1

    addi $s3, $s3, -1
    li $s1, 1
    j turn_loop

after_p1:
    addi $s2, $s2, -1
    li $s1, 2
    j turn_loop


# FIM DE JOGO
winner:
    li $t9, 1
    beq $s1, $t9, p1_wins

p2_wins:
    la $a0, msg_p2_win
    jal print_string
    la $a0, msg_reveal1
    jal print_string
    la $a0, word1
    jal print_string
    j end

p1_wins:
    la $a0, msg_p1_win
    jal print_string
    la $a0, msg_reveal2
    jal print_string
    la $a0, word2
    jal print_string
    j end

draw:
    la $a0, msg_draw
    jal print_string
    la $a0, msg_reveal1
    jal print_string
    la $a0, word1
    jal print_string
    la $a0, msg_newline
    jal print_string
    la $a0, msg_reveal2
    jal print_string
    la $a0, word2
    jal print_string
    j end


# ROTINAS DE UI E REDRAW (PARA BACKSPACE)
redraw_p1_secret:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    jal clear_screen
    la $a0, msg_p1_secret
    jal print_string

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

redraw_p2_secret:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    jal clear_screen
    la $a0, msg_p2_secret
    jal print_string

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

redraw_guess_ui:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    jal draw_turn_ui

    beq $s1, 1, rgu_p1
    la $a0, msg_p2_turn
    jal print_string
    j rgu_end
rgu_p1:
    la $a0, msg_p1_turn
    jal print_string
rgu_end:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# draw_turn_ui: desenha cabecalho, status, dica e historico do jogador atual
draw_turn_ui:
    addi $sp, $sp, -24
    sw $ra, 20($sp)
    sw $s4, 16($sp)
    sw $s5, 12($sp)
    sw $s6, 8($sp)
    sw $s7, 4($sp)
    sw $t0, 0($sp)

    jal clear_screen

    la $a0, msg_start
    jal print_string

    la $a0, msg_ui_player
    jal print_string
    move $a0, $s1
    jal print_int

    la $a0, msg_ui_tries
    jal print_string

    li $t0, 1
    beq $s1, $t0, ui_p1_stats

    # Status Player 2
    move $a0, $s3
    jal print_int
    la $a0, msg_ui_pts
    jal print_string
    lw $a0, pts2
    jal print_int

    la $a0, msg_ui_hint
    jal print_string
    la $a0, revealed2
    jal print_string
    li $a0, 10
    jal print_char

    li $s4, 6
    sub $s4, $s4, $s3
    la $s5, guesses2
    la $s6, feedbacks2
    j ui_history

ui_p1_stats:
    # Status Player 1
    move $a0, $s2
    jal print_int
    la $a0, msg_ui_pts
    jal print_string
    lw $a0, pts1
    jal print_int

    la $a0, msg_ui_hint
    jal print_string
    la $a0, revealed1
    jal print_string
    li $a0, 10
    jal print_char

    li $s4, 6
    sub $s4, $s4, $s2
    la $s5, guesses1
    la $s6, feedbacks1

ui_history:
    beq $s4, $zero, ui_done

    la $a0, msg_ui_hist
    jal print_string

    li $s7, 0
ui_hist_loop:
    beq $s7, $s4, ui_done

    la $a0, msg_ui_indent
    jal print_string
    addi $a0, $s7, 1
    jal print_int
    la $a0, msg_ui_paren
    jal print_string

    mul $t0, $s7, 5
    addu $a0, $s5, $t0
    li $a1, 5
    jal print_n_chars

    la $a0, msg_ui_arrow
    jal print_string

    mul $t0, $s7, 5
    addu $a0, $s6, $t0
    li $a1, 5
    jal print_n_chars

    li $a0, 10
    jal print_char

    addi $s7, $s7, 1
    j ui_hist_loop

ui_done:
    lw $ra, 20($sp)
    lw $s4, 16($sp)
    lw $s5, 12($sp)
    lw $s6, 8($sp)
    lw $s7, 4($sp)
    lw $t0, 0($sp)
    addi $sp, $sp, 24
    jr $ra


# MMIO OUTPUT
print_string:
    addi $sp, $sp, -12
    sw $t0, 8($sp)
    sw $t1, 4($sp)
    sw $t2, 0($sp)

    move $t2, $a0

print_loop:
    lb $t1, 0($t2)
    beq $t1, $zero, print_end

wait_transmitter:
    li $t0, 0xFFFF0008
    lw $t0, 0($t0)
    andi $t0, $t0, 1
    beq $t0, $zero, wait_transmitter

    li $t0, 0xFFFF000C
    sb $t1, 0($t0)

    addi $t2, $t2, 1
    j print_loop

print_end:
    lw $t0, 8($sp)
    lw $t1, 4($sp)
    lw $t2, 0($sp)
    addi $sp, $sp, 12
    jr $ra


print_char:
    addi $sp, $sp, -8
    sw $t0, 4($sp)
    sw $t1, 0($sp)

wait_char_transmitter:
    li $t0, 0xFFFF0008
    lw $t1, 0($t0)
    andi $t1, $t1, 1
    beq $t1, $zero, wait_char_transmitter

    li $t0, 0xFFFF000C
    sb $a0, 0($t0)

    lw $t0, 4($sp)
    lw $t1, 0($sp)
    addi $sp, $sp, 8
    jr $ra


# print_n_chars: imprime exatamente $a1 bytes a partir de $a0
print_n_chars:
    addi $sp, $sp, -12
    sw $ra, 8($sp)
    sw $s4, 4($sp)
    sw $s5, 0($sp)

    move $s4, $a0
    move $s5, $a1

pnc_loop:
    beq $s5, $zero, pnc_end
    lb $a0, 0($s4)
    jal print_char
    addi $s4, $s4, 1
    addi $s5, $s5, -1
    j pnc_loop

pnc_end:
    lw $ra, 8($sp)
    lw $s4, 4($sp)
    lw $s5, 0($sp)
    addi $sp, $sp, 12
    jr $ra


# print_int: imprime inteiro nao negativo ($a0) no MMIO Display
print_int:
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $t0, 8($sp)
    sw $t1, 4($sp)
    sw $t2, 0($sp)

    move $t0, $a0
    bne $t0, $zero, pi_nonzero

    li $a0, '0'
    jal print_char
    j pi_done

pi_nonzero:
    li $t1, 0
    li $t2, 10
pi_div_loop:
    beq $t0, $zero, pi_print_loop
    div $t0, $t2
    mflo $t0
    mfhi $a0
    addi $sp, $sp, -4
    sw $a0, 0($sp)
    addi $t1, $t1, 1
    j pi_div_loop

pi_print_loop:
    beq $t1, $zero, pi_done
    lw $a0, 0($sp)
    addi $sp, $sp, 4
    addi $a0, $a0, '0'
    jal print_char
    addi $t1, $t1, -1
    j pi_print_loop

pi_done:
    lw $ra, 12($sp)
    lw $t0, 8($sp)
    lw $t1, 4($sp)
    lw $t2, 0($sp)
    addi $sp, $sp, 16
    jr $ra


# MMIO INPUT
# read_char: le 1 caractere do MMIO Keyboard em $v0
read_char:
    addi $sp, $sp, -8
    sw $t0, 4($sp)
    sw $t1, 0($sp)

rc_wait:
    li $t0, 0xFFFF0000
    lw $t1, 0($t0)
    andi $t1, $t1, 1
    beq $t1, $zero, rc_wait

    li $t0, 0xFFFF0004
    lb $v0, 0($t0)

    lw $t0, 4($sp)
    lw $t1, 0($sp)
    addi $sp, $sp, 8
    jr $ra


# read_line
# Entrada: $a0 = endereco do buffer (6 bytes), $a1 = funcao de redraw
# Le ate ENTER, maximo de 5 caracteres, backspace visual via redraw
read_line:
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $s4, 8($sp)
    sw $s5, 4($sp)
    sw $s6, 0($sp)

    move $s4, $a0       # Ponteiro do buffer
    move $s5, $a1       # Funcao de redraw
    li $s6, 0           # Quantidade de caracteres
    sb $zero, 0($s4)    # Mantem buffer sempre terminado em '\0'

read_loop:
    jal read_char
    move $t0, $v0

    # ENTER
    beq $t0, 10, read_end
    beq $t0, 13, read_loop

    # BACKSPACE (8 ou 127)
    beq $t0, 8, backspace
    beq $t0, 127, backspace

    # Ignora outros caracteres de controle
    blt $t0, 32, read_loop

    # Limite de 5 caracteres
    bge $s6, 5, read_loop

    # Armazena caractere e null terminator
    addu $t1, $s4, $s6
    sb $t0, 0($t1)
    addi $s6, $s6, 1
    addu $t1, $s4, $s6
    sb $zero, 0($t1)

    # Mostra caractere digitado
    move $a0, $t0
    jal print_char

    j read_loop

backspace:
    beq $s6, $zero, read_loop

    addi $s6, $s6, -1
    addu $t1, $s4, $s6
    sb $zero, 0($t1)

    # Redesenha a tela + texto restante no buffer
    jalr $s5
    move $a0, $s4
    jal print_string

    j read_loop

read_end:
    lw $ra, 12($sp)
    lw $s4, 8($sp)
    lw $s5, 4($sp)
    lw $s6, 0($sp)
    addi $sp, $sp, 16
    jr $ra


# WAIT FOR ENTER & CLEAR SCREEN
wait_enter:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

wait_enter_loop:
    jal read_char
    beq $v0, 10, wait_enter_end
    j wait_enter_loop

wait_enter_end:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


clear_screen:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    li $a0, 12
    jal print_char

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# VALIDACAO
validate:
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $t2, 8($sp)
    sw $t1, 4($sp)
    sw $t0, 0($sp)

    move $t0, $a0
    li $t1, 0

validate_loop:
    lb $t2, 0($t0)

    blt $t2, 'a', invalid
    bgt $t2, 'z', invalid

    addi $t0, $t0, 1
    addi $t1, $t1, 1

    blt $t1, 5, validate_loop

    lb $t2, 0($t0)
    beq $t2, 10, valid_newline
    beq $t2, $zero, valid_end
    j invalid

valid_newline:
    sb $zero, 0($t0)

valid_end:
    li $v0, 1
    j validate_restore

invalid:
    la $a0, msg_invalid
    jal print_string
    la $a0, msg_continue
    jal print_string
    jal wait_enter

    li $v0, 0

validate_restore:
    lw $ra, 12($sp)
    lw $t2, 8($sp)
    lw $t1, 4($sp)
    lw $t0, 0($sp)
    addi $sp, $sp, 16
    jr $ra


# CONCAT ARRAY
concat_array:
    addi $sp, $sp, -16
    sw $t3, 12($sp)
    sw $t2, 8($sp)
    sw $t1, 4($sp)
    sw $t0, 0($sp)

    li $t0, 6
    sub $t0, $t0, $a2
    mul $t0, $t0, 5

    addu $t1, $a1, $t0
    move $t2, $a0
    li $t3, 5

concat_loop:
    beq $t3, $zero, concat_end

    lb $t0, 0($t2)
    sb $t0, 0($t1)

    addi $t1, $t1, 1
    addi $t2, $t2, 1
    addi $t3, $t3, -1
    j concat_loop

concat_end:
    lw $t0, 0($sp)
    lw $t1, 4($sp)
    lw $t2, 8($sp)
    lw $t3, 12($sp)
    addi $sp, $sp, 16
    jr $ra


# FIM
end:
    li $v0, 10
    syscall