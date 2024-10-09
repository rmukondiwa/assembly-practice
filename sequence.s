.text
main:
    #Save callee saved registers on stack
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    #lw $a1, 4($a0) #to save n

    #declaring the Nth Number and making the argument and integer


    # doing the atoi part of n which requires a loop, 48 is ascii value of 0
    #li $t0, 0
    #i $t2, 48 
    #move $a1, $a1
    #jal atoi_loop

    #getting user input
    li $v0, 5
    syscall
    move $t1, $v0


    # int sequence = Power(3,n)-3, sequence($t4) is $t3
    # making argument base = 3 and exponent user input
    li $a0, 3
    move $a1, $t1 #$a1 holds exponent
    jal power
    #Power(3,n)-3
    sub $t3, $v0, 3
    #sequence = the power equation
    #li $t4, $t3

    #printing the integer
    li $v0, 1
    move $a0, $t3
    syscall

    #exiting main
    # Restore registers from the stack
    lw $ra 0($sp)
    addi $sp, $sp, 8

    #return
    jr $ra

power:
    #Save callee saved registers on stack
    addi $sp, $sp, -8
    sw $ra, 0($sp)

    #setting power = 1;
    li $t0, 1
    #setting i = 1
    li $t1, 1
    jal _for_loop

    #Restoring registers
    lw $ra, 0($sp)
    addi $sp, $sp, 8

    move $v0, $t0
    #return 
    jr $ra

_for_loop:
    #setting power = power * base
    bgt $t1, $a1, _exit_for_loop
    mul $t0, $t0, $a0
    addi $t1, $t1, 1 #incrementing i
    j _for_loop

_exit_for_loop:
    jr $ra
