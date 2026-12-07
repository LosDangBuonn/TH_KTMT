.data
pairs: 
	.word 0x7fffffff, 0x00000001    
        .word 0xffffffff, 0x00000001    
        .word 0x80000000, 0x80000000    
        .word 0x00000001, 0x00000002    
        .word 0x12345678, 0x6dcba988
.text
.globl main
main:
	la $s0, pairs
	li $s1, 5
loop: 
	beq $s1, $zero, done
	lw $a0, 0($s0)
	lw $a1, 4($s0)
	jal add_flags
	move $a0, $v0
	move $a1, $v1
	jal print_pair
	addiu $s0, $s0, 8
	addiu $s1, $s1, -1
	j loop
done:
	li $v0, 10
	syscall
add_flags:
	addu $v0, $a0, $a1
	sltu $t0, $v0, $a0
	xor $t1, $a0, $v0
	xor $t2, $a1, $v0
	and $t1, $t1, $t2
	srl $t1, $t1, 31
	sll $t1, $t1, 1
	addu $v1, $t1, $t0
	jr $ra
#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
