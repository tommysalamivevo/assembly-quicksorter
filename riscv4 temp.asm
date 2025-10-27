# NOTES: 
# This is RISC-V version; 2020
# If unsure about an instruction or system-call (i.e., environment-call), always check:
# [instructions]  https://github.com/TheThirdOne/rars/wiki/Supported-Instructions 
# [system calls]  https://github.com/TheThirdOne/rars/wiki/Environment-Calls 
# Author: Tommy Butler
# Class: COEN2710
# Description: A quicksort algorithm rewritten from Java to RISC-V assembly 
.data
lenY1: .word 14
Y1: .word 13, 101, 79, 23, 154, 4, 11, 38, 88, 45, 17, 94, 62, 1
space: .asciz " "
enter: .asciz "\n"

.text
.global main
# ============================================================================
# 
# quicksort - Main Procedure
# 
# ============================================================================
main:
# a0 = Y1
# a1 = lenY1
# t0 = Y1
# t3 = i
	# Java: quickSort(Y1, lenY1);
	la a0, Y1		# Load array Y1
	lw a1, lenY1		# Load int lenY1
	la t0, Y1		# Load Y1 into temporary
	jal ra, quicksort	# Call quickSort
	
	#after the return from the quick sort
	lw t1, lenY1		# Load lenY1 into temporary
	mv t4, x0		# i = 0, used for incrementing
	
printLoop:
# a0 = Y1, space
# a7 = Used for print
# a1 = lenY1
# t0 = Y1
# t3 = i
	# Java: (for int i = 0; i < lenY1)
	bge t4, t1, exit	# if i >= lenY1, goto exit

	# Java: System.out.print(Y1[i]);
	lw a0, 0(t0) 		# LOAD Y1
	li a7, 1		# Setup print
	ecall 			# Print

	# Java: System.out.print(" ");
	lw a0, space 		# LOAD space
	li a7, 11		# Setup print
	ecall			# Print
	
	# Java: Y1[i++];
	addi t0, t0, 4 		# Increment array separate from i

	# Java: i++
	addi t4, t4, 1 		# Increment index separate from array
	j printLoop 		# Recursive call

exit:
# a0 = \n
# a7 = Used for print
	# Java: System.out.print("\n");
	la a0, enter		# LOAD \n
	li a7, 4		# Setup print
	ecall 			# Print

	# End of main
	li a7, 10		# Setup exit
	ecall			# Exit

# ============================================================================
# 
# quicksort - process
# 
# ============================================================================
quicksort:
# a1 = left
# a2 = right

	# Store return address and length
    	addi sp, sp, -8		# Move Pointer
	sw ra, 4(sp)		# PUSH return address
	sw a1, 0(sp)		# PUSH lenY1
	
	 # Java: qsort(x, 0, n-1);
	addi a2, a1, -1 	# right = a1 - 1 = lenY1 - 1
	li a1, 0		# left = 0
	jal ra, qsort		# jump to qsort

	# Load after jump
	lw ra, 4(sp)		# LOAD return address
	lw a1, 0(sp)		# LOAD left
    	addi sp, sp, 8		# Move Pointer

    	jalr x0, 0(ra)		# Jump back

# ============================================================================
# 
# qsort - process
#
# ============================================================================ 
qsort:
# al = left
# a2 = right
# a3 = middle
	# Store return address
    	addi sp, sp, -4		# Move Pointer
    	sw ra, 0(sp)		# PUSH return address

	bge a1, a2, qSortEnd 	# If left >= right, goto qSortEnd
	
	# Java: middle = partition(x, left, right);
	addi sp, sp, -12 	# Move Pointer
	sw ra, 8(sp)		# PUSH return address
	sw a1, 4(sp)		# PUSH left 
	sw a2, 0(sp)		# PUSH right
	jal ra, partition 	# Call partition

	# Load after jump
	lw ra, 8(sp) 		# LOAD return address
	lw a1, 4(sp)		# LOAD left
	lw a2, 0(sp)		# LOAD right
	addi sp, sp, 12		# Move Pointer
	
	# Java: qSort(x, left, middle);
	addi sp, sp, -16	# Move Pointer
	sw ra, 12(sp)		# PUSH return address
	sw a1, 8(sp)		# PUSH left 
	sw a2, 4(sp)		# PUSH right
	sw a3, 0(sp)		# PUSH middle
	mv a2, a3		# right = middle
	jal ra, qsort		# Calling qsort for 1st Partition

	# Load after jump
	lw ra, 12(sp)		# LOAD return address
	lw a1, 8(sp)		# LOAD left 
	lw a2, 4(sp)		# LOAD right
	lw a3, 0(sp)		# LOAD middle
	addi sp, sp, 16		# Move Pointer
	
	# Java: qSort(x, middle+1, right);
	addi sp, sp, -16	# Move Pointer
	sw ra, 12(sp)		# PUSH return address
	sw a1, 8(sp)		# PUSH left 
	sw a2, 4(sp)		# PUSH right
	sw a3, 0(sp)		# PUSH middle
	mv a1, a3		# left = middle
	addi a1, a1, 1		# left++
	jal ra, qsort 		# Calling qsort for 2nd Partition

	# Load after jump
	lw ra, 12(sp)		# LOAD return address
	lw a1, 8(sp)		# LOAD left 
	lw a2, 4(sp)		# LOAD right
	lw a3, 0(sp)		# LOAD middle
	addi sp, sp, 16 	# Move Pointer

qSortEnd:
	# Exit qSort to quicksort
	lw ra, 0(sp)		# LOAD return address
	addi sp, sp, 4		# Move Pointer
	jalr x0, 0(ra)		# Jump Back to quicksort

# ============================================================================
# 
# partition - process
# 
# ============================================================================
partition:
# a1 = left		
# a2 = right		
# t1 = address of x[l]	
# s0 = pivot		
# s1 = l		
# s2 = r		

	# Java: pivot = x[left];
	mv t1, a1		# t1 = left
	slli t1, t1, 2		# t1 = l * 4, holds index of x[l]
	add t1, a0, t1		# t1 = address of x[l]
	lw s0, 0(t1)		# pivot = x[1]
	
        # Initialize l & r
	addi s1, a1, -1		# l = left - 1
	addi s2, a2, 1		# r = right + 1

partitionLoop1:
# s0 = pivot
# s2 = r
# s4 = x[r]
# a0 = Y1
# t2 = address of x[r]

	# Java: do(r--;)
    	addi s2, s2, -1		# r = r - 1
    	
	# Java: while( x[r] > pivot);
	mv t2, s2		# t2 = s2 = r
	slli t2, t2, 2 		# t2 = r * 4, holds index of x[r]
	add t2, a0, t2 		# t2 = address of x[r]
	lw s4, 0(t2)		# load x[r] into s4
	bge s0, s4, partitionLoop2# if pivot >= x[r], goto loop 2
	j partitionLoop1	# recursive call

partitionLoop2:
# s0 = pivot
# s1 = l
# s5 = x[l]
# a0 = Y1
# t3 = address of x[l]

	# Java: do(l++;)
	addi s1, s1, 1  	# s1 = l - 1
	
	# Java: while( x[l] < pivot);
	mv t3, s1		# t3 = s1
	slli t3, t3, 2		# t3 = l * 4, holds index of x[l]
	add t3, a0, t3  	# t3 = address of x[l]
	lw s5, 0(t3)		# load x[l] into s5
	
	bge s1, s2, partitionEnd # Jump to end if l > r
	
	bge s5, s0, partitionSwap# if x[l] >= pivot, goto swap
	
	j partitionLoop2	# recursive call

partitionSwap:
# s1 = l
# s2 = r
# s4 = x[r]
# s5 = x[l]
# s8 = s5 = x[l] (temp in Java)
# t2 = address of x[r]
# t3 = address of x[1]

	# Java: temp = x[l];
	mv s8, s5		# s8 = s5
	
	# Java: x[l] = x[r];
	#       x[r] = temp; 
	sw s4, 0(t3)  		# PUSH x[r] = s4 
	sw s8, 0(t2)		# PUSH x[l] = s8
	lw s5, 0(t3)		# LOAD temp = x[l]
	lw s4, 0(t2)		# LOAD s4 = x[r]
	
    	j partitionLoop1	# Jump back to the partition loop

partitionEnd:
	# Java: return r;
	mv a3, s2		# middle = partition(x, left, right);
	jalr x0, 0(ra)		# Jump Back to line 95
# ====================================================================================
#
# Prints the final result and terminates code  
# 
# ====================================================================================