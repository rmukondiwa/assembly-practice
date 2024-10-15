.data
   _input_error: .asciiz "Input invalid \n"
   _golferName_input: .asciiz "Player name: "
   _golferPar_message: .asciiz "Enter par: "
   _golferPar_input: .word 0
   _positive_sign: .asciiz "+"
   _golferSwings_input: .asciiz "Player's swings: "
   newline: .asciiz "\n"
   head: .word 0
   _golfer_size: .word 72
   lastLine: .asciiz "DONE"
   _tempName_space: .space 64
   _golferName_space: .space 64


.text
main:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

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

getGolferInfo:
#loop for multiple inputs
golferInputLoop:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    li $v0, 4
    la $a0, _golferName_input
    syscall

    #reading golfer name input
    li $v0, 8
    la $a0, _tempName_space
    li $a1, 64
    syscall

    # Printint the golfer name to make it's being read correctly
    li $v0, 4
    la $a0, _tempName_space        # Print the golfer name to ensure input is correct
    syscall

    #checking if input is DOne
    la $a0, _tempName_space
    la $a1, lastLine

    addi $sp, $sp, -4
    sw $ra, 0($sp)

    jal strcmp

    lw $ra, 0($sp)
    addi $sp, $sp, 4

    beqz $v0, endList

    #clear buffer
    li $v0, 4
    la $a0, newline
    syscall

    #get shots
    li $v0, 4
    la $a0, _golferSwings_input
    syscall

    #reading shots
    li $v0, 5
    syscall
    move $t0, $v0

        # Debug: Print the swings (shots) input
    li $v0, 1
    move $a0, $t0                  # Print the number of swings
    syscall

    #storing memory for golf size
    li $v0, 9
    li $a0, 76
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
    la $t3, _tempName_space
    move $t4, $t1 

copyName:
   addi $sp, $sp, -4
    sw $ra, 0($sp)
    lb $t5, 0($t3)
    sb $t5, 0($t4)
    addi $t3, $t3, 1
    addi $t4, $t4, 1
    bnez $t5, copyName

#insertGolfer
    lw $a0, head
    move $a1, $t1
    jal insertGolfer

    lw $ra, 0($sp)
    addi $sp, $sp, 4

    sw $v0, head
    j golferInputLoop
    
endList:
    lw $a0, head
    addi $sp, $sp, -4
    sw $ra, 0($sp)

#sorting list
    jal sort

    lw $ra, 0($sp)
    addi $sp, $sp, 4

    addi $sp, $sp, -4
    sw $ra, 0($sp)
#printing list
    lw $a0, head
    jal printList

    lw $ra, 0($sp)
    addi $sp, $sp, 4

    #free List
    lw $a0, head

    addi $sp, $sp, -4
    sw $ra, 0($sp)

    jal freeList

    # Restore $ra 
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    #exiting
    jr $ra

strcmp:
    addi $sp, $sp, -8
    sw $s0, 0($sp)
    sw $s1, 4($sp)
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
doneStrcmp:
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    addi $sp, $sp, 8
    jr $ra

insertGolfer:
    addi $sp, $sp, -8
    sw $s0, 0($sp)
    sw $s1, 4($sp)

    beqz $a0, addToFront

    #compare and insert
    move $t0, $a0
    move $t1, $a1

    addi $sp, $sp, -4
    sw $ra, 0($sp)
    jal compare

    lw $ra, 0($sp)
    addi $sp, $sp, 4

    beqz $v0, searchList

    lw $s0, 0($sp)
    lw $s1, 4($sp)
    addi $sp, $sp, 8
    jr $ra
addToFront:
    sw $a0, 68($a1)
    move $v0, $a1
    jr $ra

searchList:
    lw $t2, 68($t0)
    beqz $t2, addToEnd
    move $a0, $t2
    move $a1, $a1
    jal compare
    bnez $v0, insert
    move $t0, $t2
    j searchList

insert:
    sw $t2, 68($a1)
    sw $a1, 68($t0)
    move $v0, $a0
    jr $ra

addToEnd:
    sw $a1, 68($t0)
    sw $zero, 68($a1)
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
    lw $a0, 68($a0)
    j printGolfers

finish:
    jr $ra

freeList: 
    beqz $a0, finishFree
    lw $t1, 68($a0)
    jal freeList

finishFree:
    jr $ra

sort:
    move $t0, $a0
    beqz $t0, finishSort
sortLoop:
    move $t1, $t0 #outer loop
    lw $t2, 68($t0) #$t2 = current -> next

    beqz $t2, finishOuterLoop

    move $a0, $t1
    move $a1, $t2
    jal compare

    bnez $v0, swap

    move $t0, $t2
    j sortLoop

swap: 
    #swapping t1 and t2 in list
    lw $t3, 68($t2)
    sw $t2, 68($t1)
    sw $t1, 68($t2)
    sw $t3, 68($t0)

    j sortLoop

finishOuterLoop:
    jr $ra

finishSort:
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