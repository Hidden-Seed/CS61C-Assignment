.globl argmax

.text
# =================================================================
# FUNCTION: Given a int vector, return the index of the largest
#	element. If there are multiple, return the one
#	with the smallest index.
# Arguments:
# 	a0 (int*) is the pointer to the start of the vector
#	a1 (int)  is the # of elements in the vector
# Returns:
#	a0 (int)  is the first index of the largest element
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 77.
# =================================================================
argmax:

    # Prologue
    addi sp, sp, -8
    sw s0, 0(sp)
    sw s1, 4(sp)

    addi t0, x0, 1     
    blt a1, t0, error

    add t0, x0, x0      # counter = 0
    mv s0, a0           # s0 = &arr
    lw s1, 0(s0)        # tmp_max = arr[0]
    add a0, x0, x0      # tmp_max_index = 0

loop_start:
    addi t0, t0, 1
    
    beq t0, a1, loop_end
    addi s0, s0, 4     # start from a[1]
    lw t1, 0(s0)
    blt s1, t1, loop_continue
    j loop_start
    

loop_continue:
    mv s1, t1   # update max
    mv a0, t0   # update max_index
    j loop_start

loop_end:
    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    addi sp, sp, 8

    ret

error:
    li a0, 17
    li a1, 77
    ecall
