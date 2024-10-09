.text
main:
    #getting user input
    li $v0, 5
    syscall
    move $t1, $v0

    # int recurse = FofN(n);
    # making argument user input
    move $a0, $t1 #$a0 holds n
    jal FofN

FofN:
    addi $sp, $sp, -8
    sw $ra, 0($sp)

    beqz $a0, _base_case

    #3*(FofN(n-1))-17;
    addi $a0, $a0, -1
    j FofN
    addi $t8, $v0, -17      #FofN(n-1))-17
    li $t9, 3
    mult $t8, $t9
    mflo $t7

    addi $t0, $a0, 1        #(n+1)
    li $t4, 2               #$t4 = 2
    mult $t2, $t4            #2*(n+1)
    mflo $t5                #$t5 = 2*(n+1)

    add $t6, $t5, $t7      #response = $t6

    #Restoring registers
    lw $ra, 0($sp)
    addi $sp, $sp, 8

    move $v0, $t6

    #return 
    jr $ra

_base_case:
    li $t3, 2
    move $v0, $t3