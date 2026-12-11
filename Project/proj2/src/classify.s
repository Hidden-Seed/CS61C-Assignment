.globl classify

.text
classify:
    # =====================================
    # COMMAND LINE ARGUMENTS
    # =====================================
    # Args:
    #   a0 (int)    argc
    #   a1 (char**) argv
    #   a2 (int)    print_classification, if this is zero, 
    #               you should print the classification. Otherwise,
    #               this function should not print ANYTHING.
    # Returns:
    #   a0 (int)    Classification
    # Exceptions:
    # - If there are an incorrect number of command line args,
    #   this function terminates the program with exit code 89.
    # - If malloc fails, this function terminats the program with exit code 88.
    #
    # Usage:
    #   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>

    li t0, 5
    beq a0, t0, prolouge
    li a1, 89
    j exit2

prolouge:
    addi sp, sp, -24
    sw s0, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)
    sw s4, 16(sp)
    sw s5, 20(sp)    # hidden_layer addr

    mv s0, a2        # print flag
    lw s1, 4(a1)     # m0_path
    lw s2, 8(a1)     # m1_path
    lw s3, 12(a1)    # input_path
    lw s4, 16(a1)    # output_path

	# =====================================
    # LOAD MATRICES
    # =====================================

    # Load pretrained m0
    addi sp, sp, -8

    mv a0, s1
    addi a1, sp, 0   # m0_row addr
    addi a2, sp, 4   # m0_col addr

    addi sp, sp, -4
    sw ra, 0(sp)
    jal read_matrix
    lw ra, 0(sp)
    addi sp, sp, 4

    mv s1, a0        # s1 = m0_addr

    # Load pretrained m1
    addi sp, sp, -8

    mv a0, s2
    addi a1, sp, 0   # m1_row addr
    addi a2, sp, 4   # m1_col addr

    addi sp, sp, -4
    sw ra, 0(sp)
    jal read_matrix
    lw ra, 0(sp)
    addi sp, sp, 4

    mv s2, a0        # s2 = m1_addr

    # Load input matrix
    addi sp, sp, -8
    
    mv a0, s3
    addi a1, sp, 0   # input_row addr
    addi a2, sp, 4   # input_col addr

    addi sp, sp, -4
    sw ra, 0(sp)
    jal read_matrix
    lw ra, 0(sp)
    addi sp, sp, 4

    mv s3, a0        # s3 = input_addr

    # stack
    # 20 m0_cols
    # 16 m0_rows
    # 12 m1_cols
    # 8  m1_rows
    # 4  input_cols
    # 0  input_rows

    # =====================================
    # RUN LAYERS
    # =====================================
    # 1. LINEAR LAYER:    m0 * input
    # malloc for hidden_layer
    lw t0, 16(sp)    # m0 rows
    lw t1, 4(sp)     # input cols

    mul a0, t0, t1
    slli a0, a0, 2

    addi sp, sp, -4
    sw ra, 0(sp)
    jal malloc
    lw ra, 0(sp)
    addi sp, sp, 4
    
    bne a0, x0, mal_m0_input
    li a1, 88        # malloc error
    j exit2

mal_m0_input:
    mv s5, a0        # store hidden_layer addr

    mv a0, s1        # m0
    lw a1, 16(sp)    # m0 rows
    lw a2, 20(sp)    # m0 cols
    mv a3, s3        # input
    lw a4, 0(sp)     # input rows
    lw a5, 4(sp)     # input cols
    mv a6, s5        # hl_addr

    addi sp, sp, -4
    sw ra, 0(sp)
    jal matmul
    lw ra, 0(sp)
    addi sp, sp, 4

    # free m0 and input
    mv a0, s1
    addi sp, sp, -4
    sw ra, 0(sp)
    jal free
    lw ra, 0(sp)
    addi sp, sp, 4

    mv a0, s3
    addi sp, sp, -4
    sw ra, 0(sp)
    jal free
    lw ra, 0(sp)
    addi sp, sp, 4

    # 2. NONLINEAR LAYER: ReLU(m0 * input)
    mv a0, s5        # hidden_layer addr
    lw t0, 16(sp)    # m0 rows
    lw t1, 4(sp)     # input cols
    mul a1, t0, t1

    addi sp, sp, -4
    sw ra, 0(sp)
    jal relu
    lw ra, 0(sp)
    addi sp, sp, 4

    # 3. LINEAR LAYER:    m1 * ReLU(m0 * input)
    # malloc for output
    lw t0, 8(sp)    # m1_rows
    lw t1, 4(sp)     # input cols

    mul a0, t0, t1
    slli a0, a0, 2

    addi sp, sp, -4
    sw ra, 0(sp)
    jal malloc
    lw ra, 0(sp)
    addi sp, sp, 4
    
    bne a0, x0, mal_m1_hl
    li a1, 88        # malloc error
    j exit2

mal_m1_hl:
    mv s1, a0        # no longer need s1 = m0_addr, store output addr

    mv a0, s2        # m1
    lw a1, 8(sp)     # m1 rows
    lw a2, 12(sp)    # m1 cols
    mv a3, s5        # hidden_layer
    lw a4, 16(sp)    # hl_rows = m0_rows
    lw a5, 4(sp)     # hl_cols = input_cols
    mv a6, s1

    addi sp, sp, -4
    sw ra, 0(sp)
    jal matmul
    lw ra, 0(sp)
    addi sp, sp, 4

    # free m1 and hd
    mv a0, s2
    addi sp, sp, -4
    sw ra, 0(sp)
    jal free
    lw ra, 0(sp)
    addi sp, sp, 4

    mv a0, s5
    addi sp, sp, -4
    sw ra, 0(sp)
    jal free
    lw ra, 0(sp)
    addi sp, sp, 4

    # =====================================
    # WRITE OUTPUT
    # =====================================
    # Write output matrix
    mv a0, s4        # output file path
    mv a1, s1        # output
    lw a2, 8(sp)     # m1_rows
    lw a3, 4(sp)     # hl_cols = input_cols

    addi sp, sp, -4
    sw ra, 0(sp)
    jal write_matrix
    lw ra, 0(sp)
    addi sp, sp, 4

    # =====================================
    # CALCULATE CLASSIFICATION/LABEL
    # =====================================
    # Call argmax
    mv a0, s1
    lw t0, 8(sp)     # m1_rows
    lw t1, 4(sp)     # hl_cols = input_cols
    mul a1, t0, t1
    
    addi sp, sp, -4
    sw ra, 0(sp)
    jal argmax
    lw ra, 0(sp)
    addi sp, sp, 4

    mv s3, a0        # input no longer need
    slli s3, s3, 2
    add s3, s3, s1
    lw s3, 0(s3)

    bne s0, x0, done
    # Print classification
    mv a1, a0

    addi sp, sp, -4
    sw ra, 0(sp)
    jal print_int
    lw ra, 0(sp)
    addi sp, sp, 4

    # Print newline afterwards for clarity
    li a1, '\n'

    addi sp, sp, -4
    sw ra, 0(sp)
    jal print_char
    lw ra, 0(sp)
    addi sp, sp, 4

done:
    # free output
    mv a0, s1
    addi sp, sp, -4
    sw ra, 0(sp)
    jal free
    lw ra, 0(sp)
    addi sp, sp, 4
    
    # free tmp vars
    addi sp, sp, 24

    mv a0, s3        # return classification

    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    lw s4, 16(sp)
    lw s5, 20(sp)
    addi sp, sp, 24

    ret
