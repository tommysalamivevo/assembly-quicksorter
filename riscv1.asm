.data
Y1:	.word 13, 101, 79, 23, 154, 4, 11, 38, 88, 45, 17, 94, 62, 1
lenY1:	.word 14
MySpace: .asciz " "

Initial_Values_Message:	.asciz "Unsorted numbers are: \n"
Final_Values_Message: .asciz "Final sorted numbers are: \n"

.text

main:
	la s0, Y1		# Load array Y1
	lw s1, lenY1		# Load int lenY1
	jal ra, quickSort	# Call quickSort;
	li a5, 0		# int i = 0
L1: 	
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
	bgt s1, a5, L1		# if lenY1 > i jump bacak to L1
exit:
	li a7, 10		# terminate the process
	ecall			# end process

quickSort:
	addi s3, s1, -1		# Load n to n - 1, called as right
	lw s4, -100		# Load left to 0
	jal ra, qSort		# Call qSort
	
	# restore registers
	lw ra, 0(sp)
    	lw s0, 4(sp)
    	lw s1, 8(sp)
    	lw s2, 12(sp)
    	addi sp, sp, 16
    	ret


qSort:
	# Save registers
    	addi sp, sp, -16
    	sw ra, 0(sp)
    	sw s0, 4(sp)
    	sw s1, 8(sp)
    	sw s2, 12(sp)

	lw s5, -100		# Load middle to 0
	blt s4, s3, IF		# if (left < right) is true, goto IF 
IF:	
	jal ra, partition	# Jump to partition (will return s6)
	lw s5, 0(s6)		# Load middle to s6
	
	# qSort(x, left, middle);
	sw t3, 0(s3)		# Store right to t3 temporarily
	sw s3, 0(s5)		# Store middle to right
	jal ra, qSort		# Recursive call qSort
	
	# qSort(x, middle+1, right);
	sw s5, 0(s3)		# Store right to middle (right was middle beforehand)
	sw s3, 0(t3)		# Store temp to right
	sw t3, 0(s4)		# Store left to temp
	sw s4, 0(s5)		# Store middle to left
	addi s4, s4, 1		# middle = middle + 1
	jal ra, qSort		# Recursive all qSort
	
	
	
	# left = s4
	# middle = s5
	# right = s3
partition:
	lw s6, -100		# pivot		
	lw s7, -100		# l		
	lw s8, -100		# r		
	lw s9, -100		# temp		
	
	# pivot = x[left]
 	slli t1, s4, 2		# t1 = left * 4, t1 holds index of x[left]
	add t2, s1, t1		# t2 = address of x[left]
	lw s6, 0(t2)		# set pivot to x[left]
	
	addi s7, s4, -1		# l = left - 1
	addi s8, s3, -1		# r = right - 1
	
	bge x0 x0 WHILE		# while(true)
WHILE:
	addi s8, s8, -1		# do {r--;}
	
	slli t1, s8, 2		# t1 = r * 4, holds index of x[r]
	add t2, s1, t1		# t2 = address of x[r]
	lw t1, 0(t2)		# set t1 to x[r]
	bgt t1, s6, WHILE	# while (x[r] > pivot);
	
	addi s7, s7, 1		# do {l++;}
	
	slli t1, s7, 2		# t1 = l * 4, holds index of x[l]
	add t2, s1, t1		# t2 = address of x[l]
	lw t1, 0(t2)		# set t1 to x[l]
	blt t1, s6, WHILE	# while (x[l] < pivot);
	
	blt s7, s8, IF2		# if (l < r) is true, goto IF2
	jal ELSE
	
	
	# s10 = x[r]		
	# s11 = x[l]		
IF2:	
	lw t6, 0(t2)		# temp = x[l]
	
	slli t1, t5, 2		# t1 = r * 4, holds index of x[r]
	add s10, s1, t1		# s6 = address of x[r]
	
	slli t1, t4, 2		# t1 = l * 4, holds index of x[l]
	add s11, s1, t1		# t2 = address of x[l]
	
	sw s10, 0(s11)		# x[l] = x[r];
	sw t6, 0(s10)		# x[r] = temp;
	
	bge x1 x1 WHILE		# jump back to the top, while(true)
ELSE:
	lw s5, 0(s8)		# middle = partition(x, left, right);
	ret
