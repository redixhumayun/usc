# FP program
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

bs:		.word 1
n:		.word 12

nline:  .asciiz "\n"				#Define new line string
sp:		.asciiz " "
msga: .asciiz "Matrix A is: \n"
msgb: .asciiz "Matrix B is: \n"
msgc: .asciiz "Matrix C=A*B is: \n"

		.text
		.globl main
main:

		la	$s0, bs	
		lw	$s0, 0($s0)
		la	$s1, n
		lw	$s1, 0($s1)
		la	$s2, amat
		la	$s3, bmat
		la	$s4, cmat

		la	$a0, msga
		la 	$a1, amat
		jal	PMAT 
		la	$a0, msgb
		la 	$a1, bmat
		jal	PMAT 

		add $t0,$0,$0			#$t0 = i0
LPI0:	bge	$t0,$s1,ELPI0
		add $t1,$0,$0			#$t1 = j0
LPJ0:	bge	$t1,$s1,ELPJ0
		add $t2,$0,$0			#$t2 = k0
LPK0:	bge	$t2,$s1,ELPK0
		add $t3,$t0,$0			#$t3 = i
		add $s5,$t0,$s0		#$s5 = i0+b
LPI:	bge	$t3,$s5,ELPI
		add $t4,$t1,$0			#$t4 = j
		add $s6,$t1,$s0			#$s6 = j0+b
LPJ:	bge	$t4,$s6,ELPJ
		add $t5,$t2,$0			#$t5 = k
		add $s7,$t2,$s0		#$s7 = k0+b
LPK:	bge	$t5,$s7,ELPK
INNER:	
		mul	$t6,$t3,$s1			#$t6 = 12*i
		add	$t6,$t6,$t5			#$t6 = 12*i+k
		sll	$t6,$t6,2			#$t6 = $t6*4 to make byte offset
		add	$t7,$t6,$s2
		lw	$t8,0($t7)
		
		mul	$t6,$t5,$s1			#$t6 = 12*k
		add $t6,$t6,$t4			#$t6 = 12*i+j
		sll	$t6,$t6,2			#$t6 = $t6*4 to make byte offset
		add	$t7,$t6,$s3
		lw	$t9,0($t7)

		mul	$t8,$t8,$t9

		mul	$t6,$t3,$s1			#$t6 = 12*i
		add $t6,$t6,$t4			#$t6 = 12*i+j
		sll	$t6,$t6,2			#$t6 = $t6*4 to make byte offset
		add	$t7,$t6,$s4
		lw	$t9,0($t7)

		add	$t9,$t8,$t9
		sw	$t9,0($t7)

        addi $t5,$t5,1
		b	LPK
ELPK:	addi $t4,$t4,1
		b 	LPJ
ELPJ:	addi $t3,$t3,1
		b	LPI
ELPI:	add $t2,$t2,$s0
		b 	LPK0
ELPK0:	add $t1,$t1,$s0
		b 	LPJ0
ELPJ0:	add $t0,$t0,$s0
		b	LPI0
ELPI0:	
		la	$a0, msgc
		la 	$a1, cmat
		jal	PMAT 

#   Exit
		li	 $v0,10
    	syscall


PMAT:	li	$v0,4
		syscall
		addi $a2,$0,0	
PL4:	bge	$a2,$s1,PL1
		addi $a3,$0,0
PL3:	bge	$a3,$s1,PL2

		lw	$a0,0($a1)
		li	$v0,1
		syscall
		la	$a0,sp
		li	$v0,4
		syscall
		addi $a1,$a1,4
		addi $a3,$a3,1
		b 	PL3

PL2:	addi	$a2,$a2,1
		la	$a0,nline
		li	$v0,4
		syscall
		b	PL4
PL1:	jr	$ra

