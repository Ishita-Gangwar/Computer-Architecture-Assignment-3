@ ARM7 Assembly Program to Count Set Bits (Population Count)
@
@ This program counts the total number of '1' bits
@ in a given 32-bit number.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ bitcount function
@ Counts the number of set bits in the 32-bit value in r0.
@
@ Input:
@   r0 = The 32-bit number to check
@
@ Output:
@   r0 = The total count of set bits (0-32)
@
@ Clobbers: r1, r2
@-------------------------------------------------
bitcount:
    @ --- Function Prologue ---
    @ Save registers we will modify (r1, r2) and the link register (lr).
    STMFD sp!, {r1, r2, lr}

    @ r1 will hold the bit count (our result)
    @ r2 will be our loop counter (32 bits to check)
    @ r0 holds the number we are checking

    MOV r1, #0          @ r1 = 0 (Initialize bit count)
    MOV r2, #32         @ r2 = 32 (We will check 32 bits)

count_loop:
    CMP r2, #0          @ Check if loop counter == 0
    BEQ count_done      @ If so, exit the loop

    @ Check the least significant bit (LSB) of r0
    @ TST performs a bitwise AND without storing the result,
    @ just setting the flags.
    @ We AND r0 with 1 (binary ...0001)
    TST r0, #1

    @ ADDNE = "Add if Not Equal (to zero)"
    @ If the TST result was not zero, it means the LSB was 1.
    @ So, we increment our bit count in r1.
    ADDNE r1, r1, #1

    @ Shift the number in r0 right by 1 bit to check the next bit
    @ in the next loop iteration.
    MOV r0, r0, LSR #1  @ LSR = Logical Shift Right

    @ Decrement loop counter
    SUB r2, r2, #1

    B count_loop        @ Branch back to the start of the loop

count_done:
    @ The loop is finished. The total count is in r1.
    @ Move the final result from r1 to r0 (the return register).
    MOV r0, r1

    @ --- Function Epilogue ---
    @ Pop the saved registers and return.
    LDMFD sp!, {r1, r2, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.
    @ We assume it's valid for this demo.

    @ Load a test value into r0.
    @ 0xF0A00F0F = 1111 0000 1010 0000 0000 1111 0000 1111
    @ Bit count = 4 + 2 + 4 + 4 = 14
    LDR r0, =0xF0A00F0F

    @ Call the bitcount function
    BL bitcount

    @ The result (14) is now in r0.
    @ We can move it to another register if we want to "keep" it.
    MOV r1, r0          @ r1 now holds the result.

@ Halt the processor
stop:
    B stop

.end
