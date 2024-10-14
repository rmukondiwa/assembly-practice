.data
   _input_error: .asciiz "Input invalid \n"
   _golferName_input: .asciiz "Player name: "
   _golferPar_message: .asciiz "Player's par: "
   _golferPar_input: .word 0
   _positive_sign: .asciiz "+"
   _golferSwings_input: .asciiz "Player's shots: "
   newline: .asciiz "\n"
   head: .word 0
   _golfer_size: .word 72
   lastLine: .asciiz "DONE"
   _tempName_space: .space 64
   _golferName_space: .space 64


.text
main:
    li $t0, 0        # Set head pointer to null
    sw $t0, head     # Initialize head of the linked list
    #user input or the player's par
    li $v0, 4
    la $a0, _golferPar_message        #Player's par: 
    syscall 

    #getting par user input
    li $v0, 5
    syscall
    move $t0, $v0
    sw $t0, _golferPar_input

getGolferName:
    li $v0, 4
    la $a0, _golferPar_message
    syscall

    li $v0, 8
    la $a0, _tempName_space
    li $a1, 64
    syscall

    #checking if input is DOne
    la $a0, _tempName_space
    la $a1, lastLine
    jal strcmp
    beqz $v0, endList

    #get shots
    li $v0, 4
    la $a0, _golferSwings_input
    syscall

    #reading shots
    li $v0, 5
    syscall
    move $t0, $v0

    #storing memory for golf size
    li $v0, 9
    li $a0, 72
    syscall
    move $t1, $v0

    #finding relToPar
    lw $t2, _golferPar_input
    sub $t3, $t0, $t2

    #storing relToPar and the shots
    sw $t3, 64($t1)
    sw $t0, 68($t1)
    li $t4, 0
    sw $t4, 72($t1)

    #copying golfer into tempname
    #la $t3, _tempName_space
    move $t4, $t1 
    copyName:
        lb $t5, 0($t3)
        sb $t5, 0($t4)
        addi $t3, $t3, 1
        addi $t4, $t4, 1
        bnez $t5, copyName

    #insertGolfer
    lw $a0, head
    move $a1, $t1
    jal insertGolfer
    sw $v0, head
    j getGolferName
    

endList:
#sorting list
    lw $a0, head
    jal sort
#printing list
    lw $a0, head
    jal printList

    #free List
    lw $a0, head
    jal freeList

    #exiting
    li $v0, 10
    j $ra

strcmp:
    li $t0, 0       #index counter

strcmpLoop:
    lb $t1, 0($a0)
    lb $t2, 0($a1)
    beqz $t1, finish_strcmp
    beqz $t2, finish_strcmp
    bne $t1, $t2, branchNotEqual
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j strcmpLoop

branchNotEqual:
    li $v0, 1
    jr $ra

finish_strcmp:
    li $v0, 0
    jr $ra

insertGolfer:
    beqz $a0, addToFront

    #compare and insert
    move $t0, $a0
    move $t1, $a1
    jal compare
    beqz $v0, searchList

addToFront:
    sw $a0, 72($a1)
    move $v0, $a1
    jr $ra

searchList:
    lw $t2, 72($t0)
    beqz $t2, addToEnd
    move $a0, $t2
    move $a1, $a1
    jal compare
    bnez $v0, insert
    move $t0, $t2
    j searchList

insert:
    sw $t2, 72($a1)
    sw $a1, 72($t0)
    move $v0, $a0
    jr $ra

addToEnd:
    sw $a1, 72($t0)
    sw $zero, 72($a1)
    move $v0, $a0
    jr $ra

printList:
    beqz $a0, finish

printGolfers:
#printing their name and reltopar
    li $v0, 4
    la $a0, 0($a0)
    syscall

    lw $t0, 64($a0)
    bgez $t0, positivePrint
    j print_relToPar

positivePrint:
    li $v0, 4
    la $a0, _positive_sign
    syscall

print_relToPar:
    li $v0, 1
    move $a0, $t0
    syscall
    lw $a0, 72($a0)
    j printGolfers

finish:
    jr $ra

sort:
    move $t0, $a0
    beqz $t0, finishSort
sortLoop:
    move $t1, $t0 #outer loop
    lw $t2, 72($t0) #$t2 = current -> next

    beqz $t2, finishOuterLoop

    move $a0, $t1
    move $a1, $t2
    jal compare

    bnez $v0, swap

    move $t0, $t2
    j sortLoop

swap: 
    #swapping t1 and t2 in list
    lw $t3, 72($t2)
    sw $t2, 72($t1)
    sw $t1, 72($t2)
    sw $t3, 72($t0)

    j sortLoop

finishOuterLoop:
    jr $ra

compare:
    lw $t1, 64($a0)
    lw $t2, 64($a1)
    blt $t1, $t2, branchLessThan
    bgt $t1, $t2, branchGreaterThan

    #If equal
    la $a0, 0($a0)
    la $a1, 0($a1)
    jal strcmp
    jr $ra

branchLessThan:
    li $v0, -1
    jr $ra
branchGreaterThan:
    li $v0, 1
    jr $ra
finishSort:
    jr $ra
freeList: 
    beqz $a0, finishFree
    lw $t1, 72($a0)
    jal freeList

finishFree:
    jr $ra