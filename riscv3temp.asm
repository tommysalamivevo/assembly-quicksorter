.data
Y1: .word 13, 101, 79, 23, 154, 4, 11, 38, 88, 45, 17, 94, 62, 1
lenY1: .word 14
MySpace: .asciz " "

.text
.global main
# =============================================================================
# 
# main - Main procedure
# 
# =============================================================================
main:
	la s0, Y1		# Load array Y1
	lw s1, lenY1		# Load int lenY1
	li a5, 0		# int i = 0
	jal ra, quicksort	# Call quickSort;
printLoop: 	
	slli a4, a5, 2		# t1 = i * 4
	add a3, s0, a4		# t2 = address of array[i]
	lw a2, 0(a3)		# get next element of array[i]
	li a7, 1		# print the result
	mv a0, a2		# move s2
	ecall			# end process
	li a7, 4		# print messages involve integers
	la a0, MySpace		# print a space, points to space value in MySpace
	ecall			# end process
	addi a5, a5, 1		# i = i + 1
	bgt s1, a5, printLoop	# if lenY1 > i jump back to printLoop
exit:
	li a7, 10		# terminate the process
	ecall			# end process
# ============================================================================
# 
# quicksort - process
# 
# ============================================================================
quicksort:
# s0 = Y1
# s1 = lenY1
# s2 = right
# s3 = left
# s4 = middle

    # Save registers
    addi sp, sp, -16		# Move Pointer
    sw ra, 0(sp)		# PUSH
    sw s2, 4(sp)		# PUSH
    sw s3, 8(sp)		# PUSH
    sw s4, 12(sp)		# PUSH
    
    li s2, 0 			# left = s2
    addi s3, s1, -1 		# right = s3
    li s4, 0			# middle = s4
    jal ra, qsort		# jump to qsort

    # Restore registers
    lw ra, 0(sp)		# LOAD
    lw s2, 4(sp)		# LOAD
    lw s3, 8(sp)		# LOAD
    lw s4, 12(sp)		# LOAD
    addi sp, sp, 16		# Move pointer

    lw ra, 0(sp)		# LOAD
    addi sp, sp, 4		# Move Pointer
    jalr x0 0(ra)		# Jump back

# ============================================================================
# 
# qsort - process
#
# ============================================================================ 
qsort:
    addi sp, sp, 4		# Move Pointer
    sw ra, 0(sp)		# PUSH
    
    bge s3, s2, qsortLoop	# if right < left, goto qsortLoop
    ret				# Return
qsortLoop:
# s0 = Y1
# s1 = lenY1
# s2 = left
# s3 = right
# s4 = middle
# t5 = returned r from partition
    sw s2, 4(sp)		# PUSH
    sw s3, 8(sp)		# PUSH
    sw s4, 12(sp)		# PUSH
    addi sp, sp, 12		# Move Pointer
	
    jal ra partition		# Call partition

    #addi sp, sp, -16
    #lw ra, 0(sp)
    #lw s2, 4(sp)
    #lw s3, 8(sp)
    #lw s4, 12(sp)
    mv s4, t5			# s4 = middle
    
    sw s2, 4(sp)		# PUSH
    sw s3, 8(sp)		# PUSH
    sw s4, 12(sp)		# PUSH
    addi sp, sp, 12		# Move Pointer
    
    jal ra, qsort		# Calling qsort for 1st Partition
    
    addi sp, sp, -12		# Move Pointer
    lw s2, 4(sp)		# LOAD
    lw s3, 8(sp)		# LOAD
    lw s4, 12(sp)  		# LOAD
    #sw s2, 4(sp)
    #sw s3, 8(sp)
    #sw s4, 12(sp)
    #addi sp, sp, 12
    
    jal ra qsort		# Calling qsort for 2nd Partition
    #lw ra, 0(sp)
    #addi sp, sp, -12
    #lw s2, 4(sp)
    #lw s3, 8(sp)
    #lw s4, 12(sp)
    
    # End of loop
    jalr x0 0(ra)		# jump back

# ============================================================================
# 
# partition - process
# 
# ============================================================================
partition:
# s2 = left
# s3 = right
# s4 = middle
# s5 = pivot
# s6 = l 
# s7 = r
    addi sp, sp, -12		# Move Pointer
    #lw ra, 0(sp)
    lw s2, 4(sp)		# LOAD
    lw s3, 8(sp)		# LOAD
    lw s4, 12(sp)		# LOAD

    # Initialize:
    slli t1, s7, 2		# t1 = l * 4, holds index of x[l]
    add t0, s0, t1		# t2 = address of x[l]
    lw s5, 0(t0)		# pivot = x[l]
    addi s6, s2, -1 		# l = left - 1
    addi s7, s3, 1 		# r = right + 1
    
partitionLoop1:
# s5 = pivot
# s6 = l
# s7 = r
# t0 = x[r]
# t1 = index

    addi s7, s7, -1		# r = r - 1
    
    # Find element greater than pivot
    slli t1, s7, 2		# t1 = r * 4, holds index of x[l]
    add t0, s0, t1		# t2 = address of x[l]
    lw t0, 0(t0)		# load x[l]
    bgt t0, s5, partitionLoop1	# if x[r] > pivot, loop
    
partitionLoop2:
# s5 = pivot
# s6 = l
# s7 = r
# t0 = x[l]
# t1 = index
# t5 = returning r
    addi s6, s6, 1		# l = l + 1
    
    # Find element less than pivot
    slli t1, s6, 2		# t1 = r * 4, holds index of x[l]
    add t0, s0, t1		# t2 = address of x[l]
    lw t0, 0(t0)		# load x[l]
    bgt s5, t0, partitionLoop2	# if pivot > x[l], loop	
    
    bge s7, s6, partitionSwap	# if r > 1, goto partitionSwap    
    mv t5, s6			# return r
    jalr x0 0(ra)

partitionSwap:
# t0 = address of x[l]
# t1 = index of x[l]
# t2 = address of x[r]
# t3 = index of x[l] 
# t4 = 
# t5 = x[r]
# t6 = x[l] (temp in Java code)
# s0 = Y1
# s6 = l
# s7 = r
    slli t1, s6, 2		# t1 = l * 4, holds index of x[l]
    add t0, s0, t1		# t0 = address of x[l]
    lw t6, 0(t0)		# t6 = x[l]
	
    slli t3, s7, 2		# t1 = r * 4, holds index of x[r]
    add t2, s0, t3		# a7 = address of x[r]
    lw t5, 0(t2)		# t5 = x[r]
	
    sw t6, 0(t0)		# x[l] = x[r];
    sw t5, 0(t2)		# x[r] = temp;
    
    j partitionLoop1		# Jump back to the partition loop