.data
test_div:
        .word 100,        7
        .word 0xFFFFFFFF, 10
        .word 7,          10
        .word 25520506,   10            # N : 10
        .word 12345,      0

test_utoa:
        .word 0, 7, 10, 4294967295, 25520506, 1000000006

buf:    .space 16                      
.text
.globl main
main:
        # ---Buoc 3.2---
        la   $s0, test_div
        li   $s1, 5
loop_div:
        beq  $s1, $zero, start_utoa
        lw   $a0, 0($s0)
        lw   $a1, 4($s0)
        jal  divu_sw
        move $a0, $v0                   
        move $a1, $v1                   
        jal  print_pair
        lw   $t0, 0($s0)
        lw   $t1, 4($s0)
        divu $t0, $t1                   
        mflo $a0
        mfhi $a1
        jal  print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j    loop_div
        # ---Buoc 3.3---
start_utoa:
        la   $s0, test_utoa
        li   $s1, 6
loop_utoa:
        beq  $s1, $zero, done
        lw   $s2, 0($s0)                
        move $a0, $s2
        la   $a1, buf
        jal  utoa
        la   $a0, buf                   
        li   $v0, 4
        syscall
        li   $a0, 47                    
        li   $v0, 11
        syscall
        move $a0, $s2                   
        li   $v0, 36
        syscall
        li   $a0, 10                   
        li   $v0, 11
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        j    loop_utoa
done:
        li   $v0, 10
        syscall
#----------------------------------------------------------------
# divu_sw: Chia hai so khong dau 32 bit (33 buoc)
#   vao : $a0 = so bi chia, $a1 = so chia
#   ra  : $v0 = thuong, $v1 = so du (neu $a1=0: $v0=0xFFFFFFFF, $v1=$a0)
#   dung: $t0-$t5 (thu tuc la)
#----------------------------------------------------------------
divu_sw:
        bne  $a1, $zero, div_init
        li   $v0, 0xFFFFFFFF
        move $v1, $a0
        jr   $ra

div_init:
        move $t0, $a0                  
        li   $t1, 0                    
        li   $t2, 0                    
        move $t3, $a1                   
        li   $v0, 0                    
        li   $t4, 33                  
div_loop:
        sll  $v0, $v0, 1               
        sltu $t5, $t1, $t3             
        bne  $t5, $zero, div_shift
        bne  $t1, $t3, div_sub
        sltu $t5, $t0, $t2
        bne  $t5, $zero, div_shift
div_sub:
        sltu $t5, $t0, $t2             
        subu $t0, $t0, $t2             
        subu $t1, $t1, $t3           
        subu $t1, $t1, $t5
        ori  $v0, $v0, 1                
div_shift:
        sll  $t5, $t3, 31            
        srl  $t2, $t2, 1
        or   $t2, $t2, $t5
        srl  $t3, $t3, 1
        addiu $t4, $t4, -1
        bne  $t4, $zero, div_loop
        move $v1, $t0                  
        jr   $ra
#----------------------------------------------------------------
# rev_range: Dao nguoc doan chuoi tu chi so l den r
#   vao : $a0 = dia chi chuoi, $a1 = l, $a2 = r
#----------------------------------------------------------------
rev_range:
        bge  $a1, $a2, rev_done
        addu $t0, $a0, $a1
        addu $t1, $a0, $a2
        lbu  $t2, 0($t0)
        lbu  $t3, 0($t1)
        sb   $t3, 0($t0)
        sb   $t2, 0($t1)
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        j    rev_range
rev_done:
        jr   $ra
#----------------------------------------------------------------
# utoa: Doi so nguyen khong dau sang chuoi thap phan (dung divu_sw)
#   vao : $a0 = gia tri, $a1 = dia chi vung dem
#   ra  : $v0 = so chu so
#   dung: $ra, $s0-$s2
#----------------------------------------------------------------
utoa:
        addi $sp, $sp, -16
        sw   $ra, 12($sp)
        sw   $s0, 8($sp)
        sw   $s1, 4($sp)
        sw   $s2, 0($sp)
        move $s0, $a0                 
        move $s1, $a1                  
        li   $s2, 0                    
        bne  $s0, $zero, utoa_loop
        li   $t0, 48                 
        sb   $t0, 0($s1)
        sb   $zero, 1($s1)
        li   $v0, 1
        j    utoa_end
utoa_loop:
        beq  $s0, $zero, utoa_rev
        move $a0, $s0
        li   $a1, 10
        jal  divu_sw
        move $s0, $v0
        addiu $t0, $v1, 48
        addu $t1, $s1, $s2
        sb   $t0, 0($t1)
        addiu $s2, $s2, 1
        j    utoa_loop
utoa_rev:
        addu $t1, $s1, $s2
        sb   $zero, 0($t1)
        move $a0, $s1
        li   $a1, 0
        addiu $a2, $s2, -1
        jal  rev_range
        move $v0, $s2
utoa_end:
        lw   $s2, 0($sp)
        lw   $s1, 4($sp)
        lw   $s0, 8($sp)
        lw   $ra, 12($sp)
        addi $sp, $sp, 16
        jr   $ra
#----------------------------------------------------------------
# utoa_hw: Ban sao cua utoa dung divu phan cung de do chi phi
#----------------------------------------------------------------
utoa_hw:
        addi $sp, $sp, -16
        sw   $ra, 12($sp)
        sw   $s0, 8($sp)
        sw   $s1, 4($sp)
        sw   $s2, 0($sp)
        move $s0, $a0
        move $s1, $a1
        li   $s2, 0
        bne  $s0, $zero, utoa_hw_loop
        li   $t0, 48
        sb   $t0, 0($s1)
        sb   $zero, 1($s1)
        li   $v0, 1
        j    utoa_hw_end
utoa_hw_loop:
        beq  $s0, $zero, utoa_hw_rev
        li   $t9, 10
        divu $s0, $t9
        mflo $s0
        mfhi $t0
        addiu $t0, $t0, 48
        addu $t1, $s1, $s2
        sb   $t0, 0($t1)
        addiu $s2, $s2, 1
        j    utoa_hw_loop
utoa_hw_rev:
        addu $t1, $s1, $s2
        sb   $zero, 0($t1)
        move $a0, $s1
        li   $a1, 0
        addiu $a2, $s2, -1
        jal  rev_range
        move $v0, $s2
utoa_hw_end:
        lw   $s2, 0($sp)
        lw   $s1, 4($sp)
        lw   $s0, 8($sp)
        lw   $ra, 12($sp)
        addi $sp, $sp, 16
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
