.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int vectors
# Arguments:
#   a0 (int*) is the pointer to the start of v0
#   a1 (int*) is the pointer to the start of v1
#   a2 (int)  is the length of the vectors
#   a3 (int)  is the stride of v0
#   a4 (int)  is the stride of v1
# Returns:
#   a0 (int)  is the dot product of v0 and v1
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 75.
# - If the stride of either vector is less than 1,
#   this function terminates the program with error code 76.
# =======================================================
dot:

    # Prologue
    addi sp, sp, -8
    sw s0, 0(sp)
    sw s1, 4(sp)

    addi t0, x0, 1     
    blt a2, t0, error1
    blt a3, t0, error2
    blt a4, t0, error2

    add t0, x0, x0      # counter = 0
    mv s0, a0           # s0 = &arr_1
    mv s1, a0           # s1 = &arr_2
    add a0, x0, x0      # a0 = 0
    slli a3, a3, 2
    slli a4, a4, 2
loop_start:
    beq t0, a2, loop_end

    lw t1, 0(s0)
    lw t2, 0(s1)
    mul t1, t1, t2
    add a0, a0, t1

    add s0, s0, a3
    add s1, s1, a4
    addi t0, t0, 1
    j loop_start

loop_end:
    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    addi sp, sp, 8
    
    ret

error1:
    li a0, 17
    li a1, 75
    ecall
error2:
    li a0, 17
    li a1, 76
    ecall
