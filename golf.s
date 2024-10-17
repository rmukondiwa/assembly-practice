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

    li $t0, 0               # Set head pointer to null
    sw $t0, head                  # Initialize the head of the linked list to null
    # user input for the player's par
    li $v0, 4              # syscall string
    la $a0, _golferPar_message      # Load address of par input prompt
    syscall          # "Enter par: "

    # getting par user input
    li $v0, 5     # syscall 5  integer
    syscall    # Read inputted par value
    move $t0, $v0   # Move the read value to $t0
    sw $t0, _golferPar_input   # Store par value in memory

golferInputLoop:
    addi $sp, $sp, -4    
    sw $ra, 0($sp)                              

    li $v0, 4                                   
    la $a0, _golferName_input                   
    syscall      # Print "Player name: "

    # reading golfer name input
    li $v0, 8             # syscall 8 (read string)
    la $a0, _tempName_space       # Load address of temp space for golfer name
    li $a1, 64       # Maximum 64 bytes for golfer name input
    syscall       # Read golfer name input

    # Printing the golfer name to ensure it's being read correctly
    li $v0, 4            # syscall 4 (print string)
    la $a0, _tempName_space   # Load address of golfer name space
    syscall      # Print the golfer name for verification

    # checking if input is "DONE"
    la $a0, _tempName_space   # Load inputted name address into $a0
    la $a1, lastLine     # Load "DONE" address into $a1

    addi $sp, $sp, -4     
    sw $ra, 0($sp)        

    jal strcmp                                  # Call strcmp to compare golfer name with "DONE"

    lw $ra, 0($sp)                              # Restore return address
    addi $sp, $sp, 4                            # Adjust stack back

    beqz $v0, endList                           # If golfer name is "DONE", jump to endList

    # clear buffer
    li $v0, 4                                   # syscall 4 (print string)
    la $a0, newline                             # Load newline string
    syscall                                     # Print newline

    # get shots
    li $v0, 4                              
    la $a0, _golferSwings_input                 
    syscall    # Print "Player's swings: "

    # reading shots
    li $v0, 5    # syscall integer
    syscall        # Read the number of shots
    move $t0, $v0      # Store shots in $t0

    # Print the swings (shots) input
    li $v0, 1   # syscall 1 (print integer)
    move $a0, $t0   # Move shots to $a0
    syscall   # Print the number of swings

    # storing memory for golfer size
    li $v0, 9     # syscall 9 (allocate memory)
    li $a0, 76              # Allocate 76 bytes for golfer size
    syscall        
    move $t1, $v0       # Store the address of allocated memory in $t1

    # finding relToPar (shots - par)
    lw $t2, _golferPar_input      # Load stored par into $t2
    sub $t3, $t0, $t2     # Calculate relToPar (shots - par)

    # storing relToPar and the shots
    sw $t3, 64($t1)      # Store relToPar at offset 64
    sw $t0, 68($t1)            # Store shots at offset 68
    li $t4, 0                # Initialize next pointer to null
    sw $t4, 72($t1)       # Store null pointer at offset 72 (next golfer)

    # copying golfer name into allocated space
    la $t3, _tempName_space     # Load golfer name into $t3
    move $t4, $t1       # Move allocated memory address to $t4

copyName:
    addi $sp, $sp, -4         # Adjust stack for saving return address
    sw $ra, 0($sp)               # Save return address
    lb $t5, 0($t3)                     # Load byte from golfer name
    sb $t5, 0($t4)                              # Store byte in allocated memory
    addi $t3, $t3, 1         # Increment name pointer
    addi $t4, $t4, 1       # Increment allocated memory pointer
    bnez $t5, copyName       # Repeat until null terminator

# insertGolfer
    lw $a0, head         # Load head of linked list
    move $a1, $t1           # Move new golfer address to $a1
    jal insertGolfer          # Insert golfer into the list

    lw $ra, 0($sp)                             
    addi $sp, $sp, 4                           

    sw $v0, head   # Update head of linked list
    j golferInputLoop         # Repeat for the next golfer
    
endList:
    lw $a0, head        # Load head of linked list
    addi $sp, $sp, -4                # Adjust stack for saving return address
    sw $ra, 0($sp)        # Save return address

# sorting list
    jal sort         # Sort golfers by relation to par

    lw $ra, 0($sp)             # Restore return address
    addi $sp, $sp, 4             # Adjust stack back

    addi $sp, $sp, -4       # Adjust stack for saving return address
    sw $ra, 0($sp)           # Save return address
#printing list
    lw $a0, head           # Load head of linked list
    jal printList             # Print golfers list

    lw $ra, 0($sp)            # Restore return address
    addi $sp, $sp, 4       # Adjust stack back

    # free List
    lw $a0, head        # Load head of linked list

    addi $sp, $sp, -4         # Adjust stack for saving return address
    sw $ra, 0($sp)     # Save return address

    jal freeList       # Free the linked list

    # Restore $ra 
    lw $ra, 0($sp)            # Restore return address
    addi $sp, $sp, 4            # Adjust stack back
    # exiting
    jr $ra   

strcmp:
    addi $sp, $sp, -8      
    sw $s0, 0($sp)                              
    sw $s1, 4($sp)                              
    li $t0, 0   #index counter to 0

strcmpLoop:
    lb $t1, 0($a0)                              
    lb $t2, 0($a1)                              
    beqz $t1, finish_strcmp     # If end of string 1, strings match
    beqz $t2, finish_strcmp      # If end of string 2, strings match
    bne $t1, $t2, branchNotEqual      # If bytes don't match, branch to not equal
    addi $a0, $a0, 1     # Increment pointer for string 1
    addi $a1, $a1, 1    # Increment pointer for string 2
    j strcmpLoop        # Repeat the loop

branchNotEqual:
    li $v0, 1         # Set return value to 1 (strings not equal)
    jr $ra     # Return

finish_strcmp:
    li $v0, 0     # Set return value to 0 (strings equal)
    jr $ra        # Return from strcmp

doneStrcmp:
    lw $s0, 0($sp)    # Restore $s0 from stack
    lw $s1, 4($sp)      # Restore $s1 from stack
    addi $sp, $sp, 8     # Adjust stack back
    jr $ra          # Return

insertGolfer:
    addi $sp, $sp, -8   
    sw $s0, 0($sp)                              
    sw $s1, 4($sp)                              

    beqz $a0, addToFront    # If head is null, insert at front

    # Compare and insert
    #move $t0, $a0     # Set $t0 to head of list
    #move $t1, $a1        # Set $t1 to new golfer
    addi $sp, $sp, -4         # Adjust stack for saving return address
    sw $ra, 0($sp)   # Save return address
    
    #move $a0, $t0
    move $a1, $t1
    jal compare      # Compare the golfers

    lw $ra, 0($sp)          # Restore return address
    addi $sp, $sp, 4       # Adjust stack back

    beqz $v0, searchList    # If golfers are equal, search further

addToFront:
    sw $a0, 68($a1)         # Link new golfer to current head
    move $v0, $a1       # Set new head as return value
    lw $s0, 0($sp)  # Restore $s0
    lw $s1, 4($sp)       # Restore $s1
    addi $sp, $sp, 8      # Adjust stack back
    jr $ra      # Return from insert

searchList:
    lw $t2, 68($t0)      # Load next golfer in list
    beqz $t2, addToEnd       # If next is null, insert at end
    move $a0, $t2             # Set $a0 to next golfer
    move $a1, $a1           # Keep $a1 as new golfer
    jal compare      # Compare golfers
    bnez $v0, insert      # If comparison result is non-zero, insert
    move $t0, $t2         # Move to next golfer in list
    j searchList      # Repeat search

insert:
    sw $t2, 68($a1)     # Link new golfer to next golfer
    sw $a1, 68($t0)      # Link previous golfer to new golfer
    move $v0, $a0        # Return the current head
    jr $ra        # Return

addToEnd:
    sw $a1, 68($t0)       # Link previous golfer to new golfer
    sw $zero, 68($a1)       # Set next of new golfer to null
    move $v0, $a0       # Return the current head
    jr $ra              # Return

printList:
    beqz $a0, finish        # If list is empty, finish
printGolfers:
    li $v0, 4          # syscall 4 (print string)
    la $a0, 0($a0)      # Load golfer name to print
    syscall         # Print golfer name

    lw $t0, 64($a0)     # Load relToPar
    bgez $t0, positivePrint  # If relToPar is non-negative, add '+'
    j print_relToPar      # Otherwise, just print relToPar

positivePrint:
    li $v0, 4          # syscall 4 (print string)
    la $a0, _positive_sign # Load positive sign string
    syscall           # Print '+'

print_relToPar:
    li $v0, 1     # syscall 1 (print integer)
    move $a0, $t0        # Move relToPar value
    syscall              # Print relToPar
    lw $a0, 68($a0)     # Move to the next golfer
    j printGolfers     # Repeat for next golfer

finish:
    jr $ra                                      # Return from printList

freeList: 
    beqz $a0, finishFree      # If head is null, finish
    lw $t1, 68($a0)       # Load next golfer in list
    jal freeList            # Recursively free the next golfer
    jr $ra              # Return from freeList

finishFree:
    jr $ra         # Return from freeList

sort:
    move $t0, $a0           # Set $t0 to head of list
    beqz $t0, finishSort        # If list is empty, finish
sortLoop:
    move $t1, $t0    # Set $t1 to outer loop pointer (current golfer)
    lw $t2, 68($t0)        # Load next golfer in list

    beqz $t2, finishOuterLoop       # If next is null, finish outer loop

    move $a0, $t1         # Set $a0 to current golfer
    move $a1, $t2     # Set $a1 to next golfer
    jal compare       # Compare current golfer with next

    bnez $v0, swap      # If comparison result is non-zero, swap golfers

    move $t0, $t2       # Move to next golfer in list
    j sortLoop            # Repeat outer loop

swap: 
    # Swapping t1 and t2 in the list
    lw $t3, 72($a1)     # Load the next pointer of t2
    sw $t2, 72($a0)     # Point t1 to t2
    sw $t1, 72($a1)      # Point t2 to t1
    sw $t3, 72($a0)      # Fix the chain for the rest of the list

    j sortLoop     # Repeat sorting

finishOuterLoop:
    jr $ra            # Return from sort

finishSort:
    jr $ra       # Return from sort

compare:
    lw $t1, 64($a0)       # Load relToPar of golfer 1
    lw $t2, 64($a1)      # Load relToPar of golfer 2
    blt $t1, $t2, branchLessThan      # If golfer 1's relToPar < golfer 2's, return -1
    bgt $t1, $t2, branchGreaterThan    # If golfer 1's relToPar > golfer 2's, return 1

    # If relToPar values are equal, compare names alphabetically
    la $a0, 0($a0)      # Load golfer 1's name
    la $a1, 0($a1)      # Load golfer 2's name
    jal strcmp      # Call strcmp to compare names
    jr $ra         # Return from compare

branchLessThan:
    li $v0, -1      # Set return value to -1 (golfer 1 < golfer 2)
    jr $ra    # Return from compare

branchGreaterThan:
    li $v0, 1       # Set return value to 1 (golfer 1 > golfer 2)
    jr $ra   