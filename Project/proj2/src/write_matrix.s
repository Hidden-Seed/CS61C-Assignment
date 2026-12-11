.globl write_matrix

.text
# ==============================================================================
# FUNCTION: Writes a matrix of integers into a binary file
# FILE FORMAT:
#   The first 8 bytes of the file will be two 4 byte ints representing the
#   numbers of rows and columns respectively. Every 4 bytes thereafter is an
#   element of the matrix in row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is the pointer to the start of the matrix in memory
#   a2 (int)   is the number of rows in the matrix
#   a3 (int)   is the number of columns in the matrix
# Returns:
#   None
# Exceptions:
# - If you receive an fopen error or eof,
#   this function terminates the program with error code 93.
# - If you receive an fwrite error or eof,
#   this function terminates the program with error code 94.
# - If you receive an fclose error or eof,
#   this function terminates the program with error code 95.
# ==============================================================================
write_matrix:

    # Prologue
	addi sp, sp, -24
    sw s0, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)   # fileptr
    sw a2, 16(sp)   # store rows in stack
    sw a3, 20(sp)   # store cols in stack

    mv s0, a2  # s0 = &rows
    mv s1, a3  # s1 = &cols
    mv s2, a1  # s2 = mat_addr

open_file:
    mv a1, a0        # a1 = filename
    addi a2, x0, 1   # write mode

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fopen
    lw ra, 0(sp)
    addi sp, sp, 4

    mv s3, a0        # store fileptr

    li t0, -1
    bne a0, t0, write_rows_cols
    li a1, 93        # fopen error
    j exit2

write_rows_cols:
    mv a1, s3        # a1 = fileptr
    addi a2, sp, 16  # start ptr of rows & cols
    li a3, 2         # 2 ints
    li a4, 4         # 4 bytes for each int

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fwrite
    lw ra, 0(sp)
    addi sp, sp, 4

    li t0, 2
    beq a0, t0, write_mat
    li a1, 94        # fwrite error
    j exit2

write_mat:
    mv a1, s3        # a1 = fileptr
    mv a2, s2        # a2 = mat_addr
    mul a3, s0, s1   # rows * cols
    li a4, 4         # 4 bytes for each int

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fwrite
    lw ra, 0(sp)
    addi sp, sp, 4

    mul t0, s0, s1
    beq a0, t0, close_file
    li a1, 94        # fwrite error
    j exit2

close_file:
    mv a1, s3

    addi sp, sp, -4
    sw ra, 0(sp)
    jal fclose
    lw ra, 0(sp)
    addi sp, sp, 4

    beq a0, x0, done
    li a1, 95        # fclose error
    j exit2

done:
    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    addi sp, sp, 24

    ret
