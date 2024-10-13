.data
   _input_error: .asciiz "Input invalid \n"
   _golferName_input: .asciiz "Player name: "
   _golferPar_message: .asciiz "Player's par: "
   _golferPar_input: .word 0
   _positive_sign: .asciiz "+"
   _golferSwings_input: .asciiz "Player's shots: "
   newline: .asciiz "\n"
   head: .word 0
   _golfer_size: .word 76
   lastLine: .asciiz "DONE"
   _tempName_space: .space 64
   _golferName_space: .space 64


.text
main:
    #user input or the player's par
    li $v0, 4
    la $a0, _golferPar_message        #Player's par: 
    syscall 

    #getting par user input
    li $v0, 5
    syscall
    move $v0, _golferPar_input

repeat_par_message:
    li $v0, 4
    la $a0, _golferPar_message
    syscall 
    j repeat_par_message

getGolferName:
    li $v0, 4
    la $a0, _golferPar_message
    syscall

    li $v0, 8
    la $a0, _tempName_space
    li $a1, 64
    syscall

    #copying golfer into tempname
    la $a0, _tempName_space
    la $a1, _golferName_input
    jal strncpy

    #checking if input is DOne
    la $a0, _golferName_input
    la $a1, lastLine
    jal strcmp
    beqz $v0, endList

    li $v0, 4
    la $a0, _golferSwings_input
    syscall

    #reading shots
    li $v0, 5
    syscall
    move $t0, $v0

    #storing memory for golf size
    li $v0, 9
    lw $a0, _golfer_size
    syscall
    move $t1, $v0

    #finding relToPar
    lw $t2, _golferPar_input
    sub $t3, $t0, $t2

    #storing relToPar and the shots
    sw $t3, 72($t1)
    sw $t0, 64($t1)
    li $t4, 0
    sw $t4, 76($t1)

    #insertGolfer
    lw $a0, head
    move $a1, $t1
    jal insertGolfer
    sw $v0, head

endList:
    lw $a0, head
    jal printList

    #free
    lw $a0, head

    j $ra

strncpy:
    li $t0, 0

copyLoop:
    lb $t1, 0($a0)
    sb $t1, 0($a1)
    beqz $t1, finish
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    addi $t0, $t0, 1
    j copyLoop

finish:
    jr $ra

insertGolfer:
    beqz $a0, addToFront

    #compare and insert
    move $t0, $a0
    move $t1, $a1
    jal compare
    beqz $v0, searchList

addToFront:
    sw $a0, 76($a1)
    move $v0, $a1
    jr $ra

searchList:
    lw $t2, 76($t0)
    beqz $t2, addToEnd
    move $a0, $t2
    move $a1, $a1
    jal compare
    bnez $v0, insert
    move $t0, $t2
    j searchList

insert:
    sw $t2, 76($a1)
    sw $a1, 76($t0)
    move $v0, $a0
    jr $ra

addToEnd:
    sw $a1, 76($t0)
    sw $zero, 76($a1)
    move $v0, $a0
    jr $ra

printList:
    beqz $a0, finish

printGolfers:
    li $v0, 4
    la $a0, 0($a0)
    syscall

    lw $t0, 72($a0)
    bgez $t0, positivePrint
    j print_relToPar

positivePrint:
    li $v0, 4
    la $a0, positivePrint
    syscall

print_relToPar:
    li $v0, 1
    move $a0, $t0
    syscall
    lw $a0, 76($a0)
    j printGolfers

freeList: 
    lw $t1, 76($a0)
    beqz $t1, finishFree
    move $a0, $t1
    jal freeList

finishFree:
    li $v0, 9
    syscall

    jr $ra

