.text
main:
    #Save callee saved registers on stack
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    #getting user input
    li $v0, 5
    syscall
    move $t1, $v0

    # int recurse = FofN(n);
    # making argument user input
    move $a0, $t1 #$a0 holds n
    jal FofN
    move $t2, $v0     #recurse = FofN(n)

    #printing the integer
    li $v0, 1
    move $a0, $t2
    syscall

    #exiting main
    # Restore registers from the stack
    lw $ra, 0($sp)
    addi $sp, $sp, 8

    #return
    jr $ra

FofN:
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    sw $a0, 4($sp)          #Saving $a0 before it gets modified

    beqz $a0, _base_case

    #3*(FofN(n-1))-17;
    addi $a0, $a0, -1
    jal FofN
    lw $a0, 4($sp)          #Restoring original $a0 after recursive call

    move $t8, $v0      #FofN(n-1))-17
    li $t9, 3
    mult $t8, $t9
    mflo $t7
    addi $t7, $t7, -17

    addi $t0, $a0, 1        #(n+1)
    li $t4, 2               #$t4 = 2
    mult $t0, $t4            #2*(n+1)
    mflo $t5                #$t5 = 2*(n+1)

    add $t6, $t5, $t7      #response = $t6

    #Restoring registers
    lw $ra, 0($sp)
    addi $sp, $sp, 8

    move $v0, $t6

    #return 
    jr $ra

_base_case:
    li $v0, 2
    lw $ra, 0($sp)
    addi $sp, $sp, 8
    jr $ra