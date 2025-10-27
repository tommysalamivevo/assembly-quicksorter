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
	la a0, Y1		# Load array Y1
	lw s1, lenY1		# Load int lenY1
	jal ra, quicksort	# Call quickSort;
	li a5, 0		# int i = 0
printLoop: 	
	slli a4, a5, 2		# t1 = i * 4
	add a3, a0, a4		# t2 = address of array[i]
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
# a0 = Y1
# s1 = lenY1
# s2 = right
# s3 = left
# s4 = middle
    
    # Store return address and length
    addi sp, sp, -8		# Move Pointer
    sw ra, 4(sp)		# PUSH return address
    sw s1, 0(sp)		# PUSH lenY1
    
    # Java: qSort(x, 0, n-1);
    li s2, 0 			# left = s2
    addi s3, s1, -1 		# right = s3 = lenY1 - 1
    jal ra, qsort		# jump to qsort

    # Load after jump
    lw ra, 4(sp)		# LOAD return address
    lw s3, 0(sp)		# LOAD left
    addi sp, sp, 8		# Move Pointer
    
    jalr x0, 0(ra)		# Jump back

# ============================================================================
# 
# qsort - process
#
# ============================================================================ 
qsort:
# s2 = right
# s3 = left
    
    # Store return address
    addi sp, sp, -4		# Move Pointer
    sw ra, 0(sp)		# PUSH return address
    
    bge s3, s2, qsortLoop	# if right < left, goto qsortLoop
    
    # Java: if( left < right) {qSortEnd}
    bge s2, s3, qSortEnd	# if right < left, goto end
    
    
qsortLoop:
# a0 = Y1
# s1 = lenY1
# s2 = left
# s3 = right
# s4 = middle
# t5 = returned r from partition

    # Java: middle = partition(x, left, right);
    addi sp, sp, -12		# Move Pointer
    sw ra, 8(sp)		# PUSH	return address
    sw s2, 4(sp)		# PUSH left
    sw s3, 0(sp)		# PUSH right
    jal ra, partition		# Call partition
    
    # Load after jump
    lw ra, 8(sp)		# LOAD return address
    lw s2, 4(sp)		# LOAD left
    lw s3, 0(sp)		# LOAD right
    addi sp, sp, 12		# Move Pointer

    #mv s4, t5			# s4 = middle
    
    # Java: qSort(x, left, middle);
    addi sp, sp, -16		# Move Pointer
    sw ra, 12(sp)		# PUSH return address
    sw s2, 8(sp)		# PUSH left
    sw s3, 4(sp)		# PUSH right
    sw s4, 0(sp)		# PUSH middle
    mv s3, s4			# right = middle
    jal ra, qsortLoop		# Calling qsort for 1st Partition
    
    # Load after jump
    lw ra, 12(sp)		# LOAD return address
    lw s2, 8(sp)		# LOAD left
    lw s3, 4(sp)		# LOAD right
    lw s4, 0(sp)		# LOAD middle
    addi sp, sp, 16		# Move Pointer
    
    # Java: qSort(x, middle+1, right);
    addi sp, sp, -16
    sw ra, 12(sp)		# PUSH return address
    sw s2, 8(sp)		# PUSH left
    sw s3, 4(sp)		# PUSH right
    sw s4, 0(sp)		# PUSH middle
    mv s2, s4			# left = middle
    addi s2, s2, 1		# left++
    jal ra, qsortLoop		# Calling qsort for 2nd Partition
    
    # Load after jump
    lw ra, 12(sp)		# LOAD return address
    lw s2, 8(sp)		# LOAD left
    lw s3, 4(sp)		# LOAD right
    lw s4, 0(sp)		# LOAD middle
    addi sp, sp, 16		# Move Pointer
    
    #jalr x0 0(ra)		# Jump Back to qsort
    
qSortEnd: 
	lw ra, 0(sp)		# LOAD return address
	addi sp, sp, 4		# Move Pointer
	jalr x0, 0(ra)		# Jump Back to quicksort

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
# t0 = address of x[l]
# t1 = l * 4

    # Java: pivot = x[left];
    slli t1, s7, 2		# t1 = l * 4, holds index of x[l]
    add t0, a0, t1		# t0 = address of x[l]
    lw s5, 0(t0)		# pivot = x[l]
    
    # Initialize l & r
    addi s6, s2, -1 		# l = left - 1
    addi s7, s3, 1 		# r = right + 1
    
partitionLoop1:
# s5 = pivot
# s6 = l
# s7 = r
# t0 = x[r]
# t1 = index variable for r

    # Java: do(r--;)
    addi s7, s7, -1		# r = r - 1
    
    # Java: while( x[r] > pivot);
    slli t0, s7, 2		# t0 = r * 4, holds index of x[r]
    add t0, a0, t0		# t0 = address of x[r]
    lw t1, 0(t0)		# load x[r]
    bgt t1, s5, partitionLoop1	# if x[r] >= pivot, loop
    
partitionLoop2:
# s5 = pivot
# s6 = l
# s7 = r
# t2 = adress of x[l]
# t1 = index
# t4 = x[l]

    # Java: do(l++;)
    addi s6, s6, 1		# l = l + 1
    
    # Java: while( x[l] < pivot);
    slli t2, s6, 2		# t2 = r * 4, holds index of x[l]
    add t2, a0, t2		# t2 = address of x[l]
    lw t4, 0(t2)		# load x[l]
    
    bge t4, s5, partitionSwap	# if x[l] > pivot, goto partitionSwap    
    
    #bge s5, t0, partitionLoop2	# if pivot >= x[l], loop	
    
    bge s6, s7, partitionEnd	# jump to end if l >= r
    
    j partitionLoop2		# loop

partitionSwap:
# t0 = address of x[r]
# t1 = x[r]
# t2 = address of x[l]
# t4 = x[l]
# t6 = t4
# a0 = Y1
    
    addi t6, t4, 0		# t6 = t4
    
    sw t1, 0(t0)		# PUSH x[r] = t1
    sw t6, 0(t2)		# PUSH x[l] = t3
    lw t4, 0(t0)		# LOAD 
    lw t1, 0(t2)		# LOAD 
    
    j partitionLoop1		# Jump back to the partition loop
    
partitionEnd:
	# Java: return r;
	mv s4, s7		# middle = partition(x, left, right);
	jalr x0, 0(ra)		# Jump Back to line 95
