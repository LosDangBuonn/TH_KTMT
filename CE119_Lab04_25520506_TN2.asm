.data
test_mult:
        .word 0xFFFFFFFF, 0xFFFFFFFF    # Cap 1
        .word 0x80000000, 0x80000000    # Cap 2
        .word 0x7FFFFFFF, 0x80000000    # Cap 3
        .word 25520506,   25520506      # Cap 4: N x N
        .word -25520506,  25520506      # Cap 5: (-N) x N

.text
.globl main
main:
        la   $s0, test_mult             
        li   $s1, 5                     
loop:
        beq  $s1, $zero, done
        lw   $a0, 0($s0)
        lw   $a1, 4($s0)
        jal  multu_sw
        move $a0, $v1                   
        move $a1, $v0                   
        jal  print_pair
        lw   $t0, 0($s0)
        lw   $t1, 4($s0)
        multu $t0, $t1
        mfhi $a0
        mflo $a1
        jal  print_pair
        lw   $a0, 0($s0)
        lw   $a1, 4($s0)
        jal  mult_sw
        move $a0, $v1                   
        move $a1, $v0                   
        jal  print_pair
        lw   $t0, 0($s0)
        lw   $t1, 4($s0)
        mult $t0, $t1
        mfhi $a0
        mflo $a1
        jal  print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j    loop

done:
        li   $v0, 10
        syscall

#----------------------------------------------------------------
# multu_sw: Nhan hai so khong dau 32 bit -> tich 64 bit (32 vong)
#   vao : $a0 = so bi nhan, $a1 = so nhan
#   ra  : $v0 = 32 bit thap, $v1 = 32 bit cao
#   dung: $t0-$t5 (thu tuc la)
#----------------------------------------------------------------
multu_sw:
        move $t0, $a0                   
        li   $t1, 0                     
        move $t2, $a1                   
        li   $v0, 0                     
        li   $v1, 0                     
        li   $t3, 32                    
multu_loop:
        andi $t4, $t2, 1               
        beq  $t4, $zero, multu_shift
        addu $v0, $v0, $t0              
        sltu $t5, $v0, $t0             
        addu $v1, $v1, $t1              
        addu $v1, $v1, $t5              
multu_shift:
        srl  $t4, $t0, 31               
        sll  $t1, $t1, 1               
        or   $t1, $t1, $t4              
        sll  $t0, $t0, 1               
        srl  $t2, $t2, 1                
        addiu $t3, $t3, -1
        bne  $t3, $zero, multu_loop
        jr   $ra

#----------------------------------------------------------------
# mult_sw: Nhan hai so co dau bu 2 32 bit -> tich 64 bit
#   vao : $a0, $a1 (co dau)
#   ra  : $v0 = 32 bit thap, $v1 = 32 bit cao
#   dung: $ra, $s0 (cat tren ngan xep), $t0
#----------------------------------------------------------------
mult_sw:
        addi $sp, $sp, -8
        sw   $ra, 4($sp)
        sw   $s0, 0($sp)
        xor  $s0, $a0, $a1              
        bgez $a0, mult_chk_b
        subu $a0, $zero, $a0            
mult_chk_b:
        bgez $a1, mult_do
        subu $a1, $zero, $a1           
mult_do:
        jal  multu_sw                   
        bgez $s0, mult_end              
        nor  $v0, $v0, $zero            
        nor  $v1, $v1, $zero
        addiu $v0, $v0, 1
        sltiu $t0, $v0, 1               
        addu $v1, $v1, $t0
mult_end:
        lw   $s0, 0($sp)
        lw   $ra, 4($sp)
        addi $sp, $sp, 8
        jr   $ra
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
