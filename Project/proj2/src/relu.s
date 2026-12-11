.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
# 	a0 (int*) is the pointer to the array
#	a1 (int)  is the # of elements in the array
# Returns:
#	None
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 78.
# ==============================================================================
relu:
    addi t0, x0, 1
    blt a1, t0, error

    # Prologue
    addi sp, sp, -4
    sw s0, 0(sp)
    
    add t0, x0, x0      # counter = 0

loop_start:
    beq t0, a1, loop_end

    lw s0, 0(a0)
    bge s0, x0, loop_continue
    sw x0, 0(a0)

loop_continue:
    addi t0, t0, 1
    addi a0, a0, 4
    j loop_start

loop_end:


    # Epilogue
    lw s0, 0(sp)
    addi sp, sp, 4
    
	ret
error:
    li a0, 17
    li a1, 78
    ecall