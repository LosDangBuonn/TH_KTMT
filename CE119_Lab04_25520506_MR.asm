.data
test_div_s:
        .word 7,          2
        .word -7,         2
        .word 7,          -2
        .word -7,         -2
        .word 0x80000000, -1
test_itoa:
        .word 0, -7, 25520506, -25520506, -2147483648
buf:    .space 16                     
.text
.globl main
main:
        # --- PHAN 1: Kiem thu div_sw va doi chieu div (Bang 16) ---
        la   $s0, test_div_s
        li   $s1, 5
loop_div_s:
        beq  $s1, $zero, start_itoa
        lw   $a0, 0($s0)
        lw   $a1, 4($s0)
        jal  div_sw
        move $a0, $v0                   
        move $a1, $v1                  
        jal  print_pair_dec
        lw   $t0, 0($s0)
        lw   $t1, 4($s0)
        div  $t0, $t1
        mflo $a0                        
        mfhi $a1                        
        jal  print_pair_dec
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j    loop_div_s
        # --- PHAN 2: Kiem thu itoa ---
start_itoa:
        la   $s0, test_itoa
        li   $s1, 5
loop_itoa:
        beq  $s1, $zero, done_mr
        lw   $s2, 0($s0)
        move $a0, $s2
        la   $a1, buf
        jal  itoa
        la   $a0, buf                  
        li   $v0, 4
        syscall
        li   $a0, 47                    
        li   $v0, 11
        syscall
        move $a0, $s2                   
        li   $v0, 1
        syscall
        li   $a0, 10                    
        li   $v0, 11
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        j    loop_itoa
done_mr:
        li   $v0, 10
        syscall
#----------------------------------------------------------------
# div_sw: Chia hai so co dau bu 2 32 bit
#   vao : $a0 = so bi chia, $a1 = so chia
#   ra  : $v0 = thuong, $v1 = so du
#   dung: $ra, $s0-$s2 (cat tren ngan xep)
#----------------------------------------------------------------
div_sw:
        bne  $a1, $zero, div_sw_start
        li   $v0, 0xFFFFFFFF           
        move $v1, $a0
        jr   $ra
div_sw_start:
        addi $sp, $sp, -16
        sw   $ra, 12($sp)
        sw   $s0, 8($sp)
        sw   $s1, 4($sp)
        sw   $s2, 0($sp)
        move $s0, $a0                   
        xor  $s1, $a0, $a1             
        bgez $a0, div_sw_chk_b
        subu $a0, $zero, $a0           
div_sw_chk_b:
        bgez $a1, div_sw_call
        subu $a1, $zero, $a1           
div_sw_call:
        jal  divu_sw                    
        bgez $s1, div_sw_rem           
        subu $v0, $zero, $v0           
div_sw_rem:
        bgez $s0, div_sw_end            
        subu $v1, $zero, $v1            
div_sw_end:
        lw   $s2, 0($sp)
        lw   $s1, 4($sp)
        lw   $s0, 8($sp)
        lw   $ra, 12($sp)
        addi $sp, $sp, 16
        jr   $ra
#----------------------------------------------------------------
# itoa: Doi so nguyen co dau 32 bit sang chuoi thap phan
#   vao : $a0 = gia tri co dau, $a1 = dia chi vung dem (>= 12 byte)
#   ra  : $v0 = do dai chuoi (khong tinh '\0')
#   dung: $ra, $s0 (cat tren ngan xep)
#----------------------------------------------------------------
itoa:
        addi $sp, $sp, -8
        sw   $ra, 4($sp)
        sw   $s0, 0($sp)
        bgez $a0, itoa_pos             
        li   $t0, 45                  
        sb   $t0, 0($a1)
        subu $a0, $zero, $a0           
        addiu $a1, $a1, 1               
        jal  utoa
        addiu $v0, $v0, 1            
        j    itoa_end
itoa_pos:
        jal  utoa

itoa_end:
        lw   $s0, 0($sp)
        lw   $ra, 4($sp)
        addi $sp, $sp, 8
        jr   $ra
#----------------------------------------------------------------
# divu_sw: Chia hai so khong dau 32 bit (33 buoc)
#   vao : $a0 = so bi chia, $a1 = so chia
#   ra  : $v0 = thuong, $v1 = so du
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
#   dung: $t0-$t3 (thu tuc la)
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
# utoa: Doi so nguyen khong dau sang chuoi thap phan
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
# print_pair_dec: In $a0 va $a1 dang thap phan co dau, cach nhau dau cach
#   vao : $a0, $a1 ; dung: $t9, $v0
#----------------------------------------------------------------
print_pair_dec:
        move $t9, $a1
        li   $v0, 1
        syscall
        li   $a0, 32
        li   $v0, 11
        syscall
        move $a0, $t9
        li   $v0, 1
        syscall
        li   $a0, 10
        li   $v0, 11
        syscall
        jr   $ra
