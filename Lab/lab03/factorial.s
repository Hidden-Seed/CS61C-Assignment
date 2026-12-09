.globl factorial

.data
n: .word 8

.text
main:
    la t0, n
    lw a0, 0(t0)
    jal ra, factorial

    addi a1, a0, 0
    addi a0, x0, 1
    ecall # Print Result

    addi a1, x0, '\n'
    addi a0, x0, 11
    ecall # Print newline

    addi a0, x0, 10
    ecall # Exit

factorial:
    # Prologue
    addi sp sp -8
    sw ra 0(sp)
    sw s0 4(sp)
    
    # Body
    mv s0 a0  # s0 = n
    li t0 1   # t0 = 1
    
    bne s0 t0 recurse  # n != 1
    
    # Base Case
    li a0 1
    j epilogue
    
recurse:
    addi a0 s0 -1     # a0 = n-1
    jal ra factorial  # a0 = fac(n-1)
    mul a0 s0 a0      # a0 = n * fac(n-1)

epilogue:
    lw ra 0(sp)
    lw s0 4(sp)
    addi sp sp 8
    jr ra