.globl read_matrix

.text
# ==============================================================================
# FUNCTION: Allocates memory and reads in a binary file as a matrix of integers
#
# FILE FORMAT:
#   The first 8 bytes are two 4 byte ints representing the # of rows and columns
#   in the matrix. Every 4 bytes afterwards is an element of the matrix in
#   row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is a pointer to an integer, we will set it to the number of rows
#   a2 (int*)  is a pointer to an integer, we will set it to the number of columns
# Returns:
#   a0 (int*)  is the pointer to the matrix in memory
# Exceptions:
# - If malloc returns an error,
#   this function terminates the program with error code 88.
# - If you receive an fopen error or eof, 
#   this function terminates the program with error code 90.
# - If you receive an fread error or eof,
#   this function terminates the program with error code 91.
# - If you receive an fclose error or eof,
#   this function terminates the program with error code 92.
# ==============================================================================
read_matrix:

    # Prologue
	addi sp, sp, -16
    sw s0, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)    # fileptr
    sw s3, 12(sp)   # mat_addr

    mv s0, a1  # s0 = &rows
    mv s1, a2  # s1 = &cols

open_file:
    mv a1, a0        # a1 = filename
    add a2, x0, x0   # read mode

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fopen
    lw ra, 0(sp)
    addi sp, sp, 4

    mv s2, a0

    li t0, -1
    bne a0, t0, read_rows
    li a1, 90        # fopen error
    j exit2

read_rows:
    mv a1, s2        # a1 = fileptr
    mv a2, s0        # a2 = dest_addr = &rows
    li a3, 4

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fread
    lw ra, 0(sp)
    addi sp, sp, 4

    li t0, 4
    beq a0, t0, read_cols
    li a1, 91        # fread error
    j exit2

read_cols:
    mv a1, s2        # a1 = fileptr
    mv a2, s1        # a2 = dest_addr = &cols
    li a3, 4

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fread
    lw ra, 0(sp)
    addi sp, sp, 4

    li t0, 4
    beq a0, t0, malloc_mat
    li a1, 91        # fread error
    j exit2

malloc_mat:
    lw a0, 0(s0)     # rows
    lw t0, 0(s1)     # cols
    mul t0, a0, t0   # m * n * 4 = t0
    slli t0, t0, 2
    mv a0, t0

    addi sp, sp, -8
    sw ra, 0(sp)
    sw t0, 4(sp)
    jal malloc
    lw ra, 0(sp)
    lw t0, 4(sp)
    addi sp, sp, 8

    bne a0, x0, read_mat
    li a1, 88        # malloc error
    j exit2

read_mat:
    mv a1, s2        # a1 = fileptr
    mv s3, a0        # store addr of mat
    mv a2, a0        # addr_mat
    mv a3, t0

    addi sp, sp, -8
    sw ra, 0(sp)
    sw t0, 4(sp)
    jal fread
    lw ra, 0(sp)
    lw t0, 4(sp)
    addi sp, sp, 8

    beq a0, t0, close_file
    li a1, 91        # fread error
    j exit2

close_file:
    mv a1, s2

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fclose
    lw ra, 0(sp)
    addi sp, sp, 4

    beq a0, x0, done
    li a1, 92        # fclose error
    j exit2

done:
    mv a0, s3        # return mat_addr

    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    addi sp, sp, 16

    ret
