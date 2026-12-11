.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
# 	d = matmul(m0, m1)
# Arguments:
# 	a0 (int*)  is the pointer to the start of m0 
#	a1 (int)   is the # of rows (height) of m0
#	a2 (int)   is the # of columns (width) of m0
#	a3 (int*)  is the pointer to the start of m1
# 	a4 (int)   is the # of rows (height) of m1
#	a5 (int)   is the # of columns (width) of m1
#	a6 (int*)  is the pointer to the the start of d
# Returns:
#	None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 72.
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 73.
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 74.
# =======================================================
matmul:

    # Error checks
    addi t0, x0, 1     
    blt a1, t0, error1
    blt a2, t0, error1
    blt a4, t0, error2
    blt a5, t0, error2
    bne a2, a4, error3

    # Prologue
    addi sp, sp, -24
    sw s0, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)
    sw s4, 16(sp)
    sw s5, 20(sp)

    add t0, x0, x0  # i = 0
    add t1, x0, x0  # j = 0
    mv s0, a0       # m0: m*n
    mv s1, a3       # m1: n*k
    mv s2, a1       # m
    mv s3, a2       # n
    mv s4, a5       # k
    mv s5, a6       # m2: m*k

outer_loop_start:
    beq t0, s2, outer_loop_end  # i == m; break;

inner_loop_start:
    beq t1, s4, inner_loop_end  # j == k; break;

    mul t2, s3, t0   # n * i
    slli t2, t2, 2   # offset of row[i] in m0
    add a0, s0, t2   # address of row[i] in m0

    slli t2, t1, 2   # offset of col[j] in m1
    add a1, s1, t2   # address of col[j] in m1

    mv a2, s3        # length = n
    li a3, 1         # stride for row is 1
    mv a4, s4        # stride for col is k

    # Prologue
    addi sp, sp, -16
    sw t0, 0(sp)
    sw t1, 4(sp)
    sw t2, 8(sp)
    sw ra, 12(sp)
    jal dot
    # Epilogue
    lw t0, 0(sp)
    lw t1, 4(sp)
    lw t2, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16

    mul t2, s4, t0
    add t2, t2, t1  #  i * k + j
    slli t2, t2, 2
    add t2, t2, s5
    sw a0, 0(t2)    # m2[i][j] = a0

    addi t1, t1, 1  # j++
    j inner_loop_start

inner_loop_end:
    addi t0, t0, 1  # i++
    add t1, x0, x0  # j = 0
    j outer_loop_start

outer_loop_end:


    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    lw s4, 16(sp)
    lw s5, 20(sp)
    addi sp, sp, 24
    
    ret

error1:
    li a0, 17
    li a1, 72
    ecall
error2:
    li a0, 17
    li a1, 73
    ecall
error3:
    li a0, 17
    li a1, 74
    ecall