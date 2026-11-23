#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "lfsr.h"
// #include "bit_ops.h"

void lfsr_calculate(uint16_t *reg) {
    /* YOUR CODE HERE */
    // unsigned head = get_bit(*reg, 0) ^ get_bit(*reg, 2) ^
    //                 get_bit(*reg, 3) ^ get_bit(*reg, 5);
    // *reg >>= 1;
    // set_bit(reg, 15, head);
    
    // parity
    unsigned v = *reg & 0x002Du;
    v ^= v >> 8;
    v ^= v >> 4;
    v ^= v >> 2;
    v ^= v >> 1;
    unsigned head = v & 1u;

    *reg >>= 1;
    *reg = (*reg & 0x7FFFu) | (head << 15);
}
