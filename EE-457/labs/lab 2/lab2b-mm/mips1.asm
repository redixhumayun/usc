# Unblocked Matrix Multiply program
	.data
amat:
	.word   1,  2,  3,  4,  5,  6,  7,  8,  9, 10, 11, 12
	.word  13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24
	.word  25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36
	.word  37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48
	.word  49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60
	.word  61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72
	.word  73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84
	.word  85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96
	.word  97, 98, 99,100,101,102,103,104,105,106,107,108
	.word 109,110,111,112,113,114,115,116,117,118,119,120
	.word 121,122,123,124,125,126,127,128,129,130,131,132
	.word 133,134,135,136,137,138,139,140,141,142,143,144

bmat:
	.word 133,134,135,136,137,138,139,140,141,142,143,144
	.word 121,122,123,124,125,126,127,128,129,130,131,132
	.word 109,110,111,112,113,114,115,116,117,118,119,120
	.word  97, 98, 99,100,101,102,103,104,105,106,107,108
	.word  85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96
	.word  73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84
	.word  61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72
	.word  49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60
	.word  37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48
	.word  25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36
	.word  13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24
	.word   1,  2,  3,  4,  5,  6,  7,  8,  9, 10, 11, 12

cmat:
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
	.word   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0

n:	.word 12

nline:  .asciiz "\n"				#Define new line string
sp:		.asciiz " "
msga: .asciiz "Matrix A is: \n"
msgb: .asciiz "Matrix B is: \n"
msgc: .asciiz "Matrix C=A*B is: \n"

	.text
	.globl main
main:

	la	$s1, n
	lw	$s1, 0($s1)
	la	$s2, amat
	la	$s3, bmat
	la	$s4, cmat

	la	$a0, msga
	la 	$a1, amat
	la  $a2, n
	lw  $a2, 0($a2)
	jal	PMAT 
	la	$a0, msgb
	la 	$a1, bmat
	la  $a2, n
	lw  $a2, 0($a2)
	jal	PMAT 

# YOUR CODE HERE
# Register map:
# $t0 = slt temp (all checks)
# $t1 = A row pointer (address of A[i][k], advances by 4 each k iteration)
# $t2 = i   $t3 = j   $t4 = k
# $t5 = i*N (computed once per i iteration)
# $t6 = A[i][k]   $t7 = B[k][j]   $t8 = product   $t9 = C[i][j] accumulator

addi $t2, $0, 0		# i = 0
i_loop:
	slt $t0, $t2, $s1	# i < N
	beq $t0, $0, FINISH	# if i >= N, FINISH
	mult $t2, $s1		# i * N
	mflo $t5		# $t5 = i*N, reused in j and k loops
	addi $t3, $0, 0		# j = 0

j_loop:
	slt $t0, $t3, $s1	# j < N
	beq $t0, $0, i_increment # if j >= N, go to i_increment
	addi $t4, $0, 0		# k = 0
	add $t9, $0, $0		# accumulator = 0
	sll $t1, $t5, 2		# $t1 = 4*(i*N) = byte offset of A[i][0]
	add $t1, $t1, $s2	# $t1 = A_base + 4*(i*N) = address of A[i][0]

k_loop:
	slt $t0, $t4, $s1	# k < N
	beq $t0, $0, j_increment # if k >= N, go to j_increment

	lw $t6, 0($t1)		# $t6 = A[i][k]

	mult $t4, $s1		# k * N
	mflo $t7		# $t7 = k*N
	add $t7, $t7, $t3	# k*N + j
	sll $t7, $t7, 2		# 4(k*N + j)
	add $t7, $t7, $s3	# B_base + 4(k*N + j)
	lw $t7, 0($t7)		# $t7 = B[k][j]

	mult $t6, $t7		# A[i][k] * B[k][j]
	mflo $t8		# $t8 = product
	add $t9, $t9, $t8	# accumulate into C[i][j]

	addi $t4, $t4, 1	# k++
	addi $t1, $t1, 4	# advance A pointer to A[i][k+1]
	j k_loop

j_increment:
	add $t6, $t5, $t3	# i*N + j
	sll $t6, $t6, 2		# 4(i*N + j)
	add $t6, $t6, $s4	# C_base + 4(i*N + j)
	sw $t9, 0($t6)		# C[i][j] = accumulator

	addi $t3, $t3, 1	# j++
	j j_loop

i_increment:
	addi $t2, $t2, 1	# i++
	j i_loop

# END CODE
FINISH:	
	la	$a0, msgc
	la 	$a1, cmat
	la  $a2, n
	lw  $a2, 0($a2)
	jal	PMAT 

	#   Exit
	li	 $v0,10
	syscall


# subroutine to print a matrix
# Expected arguments:
#  $a0 = pointer to message string
#  $a1 = starting address of matrix
#  $a2 = N  (dimension of the matrix)
PMAT:	li	$v0,4
	syscall
	addi $t7,$0,0	
PL4:
	bge	$t7,$a2,PL1
	addi $a3,$0,0
PL3:
	bge	$a3,$a2,PL2

	lw	$a0,0($a1)
	li	$v0,1
	syscall
	la	$a0,sp
	li	$v0,4
	syscall
	addi $a1,$a1,4
	addi $a3,$a3,1
	b 	PL3

PL2:
	addi	$t7,$t7,1
	la	$a0,nline
	li	$v0,4
	syscall
	b	PL4
PL1:
	jr	$ra
