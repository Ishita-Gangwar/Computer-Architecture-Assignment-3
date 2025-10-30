@ ARM7 Assembly Program to Increment Array Elements
@
@ This program iterates through an array of 32-bit words
@ and adds 1 to each element.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ increment_array function
@ Adds 1 to each element of a 32-bit word array.
@
@ Input:
@   r0 = Pointer to the start of the array
@   r1 = Length of the array (number of 32-bit words)
@
@ Clobbers: r2
@-------------------------------------------------
increment_array:
    @ --- Function Prologue ---
    @ Save registers we will modify (r1, r2) and the link register (lr).
    @ We don't save r0 because we are *supposed* to modify it
    @ as we walk through the array.
    STMFD sp!, {r1, r2, lr}

    @ r0 = current array pointer (passed in)
    @ r1 = loop counter (passed in)
    @ r2 = temporary register for holding/incrementing the value

loop_start:
    CMP r1, #0          @ Check if loop counter == 0
    BEQ loop_done       @ If so, exit the loop

    @ Load the word from the array into r2.
    LDR r2, [r0]

    @ Increment the value in r2
    ADD r2, r2, #1

    @ Store the incremented value (r2) back into the array.
    @ Use post-indexed addressing: [r0], #4
    @ 1. Store the value in r2 at the address in r0.
    @ 2. AFTER storing, add 4 to r0 (advancing it to the next word).
    STR r2, [r0], #4

    @ Decrement loop counter
    SUB r1, r1, #1

    B loop_start        @ Branch back to the start of the loop

loop_done:
    @ --- Function Epilogue ---
    @ Pop the registers we saved and the return address (lr)
    @ back from the stack into the program counter (pc).
    LDMFD sp!, {r1, r2, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.
    @ We assume it's valid for this demo.

    @ Load the address of the array to be incremented into r0
    LDR r0, =my_array

    @ Load the length of the array into r1
    LDR r1, =ARRAY_LEN

    @ Call the increment function
    BL increment_array

    @ The array `my_array` in memory now has all elements
    @ incremented by 1.

@ Halt the processor
stop:
    B stop


@-------------------------------------------------
@ .data - Data Section
@-------------------------------------------------
    .data
    .align 4            @ Ensure data is 4-byte aligned

@ The array to be modified
my_array:
    .word 10
    .word 20
    .word 30
    .word 40
    .word 50

@ Define a constant for the array length (in words)
@ This is an assembler constant, not a value in memory.
.equ ARRAY_LEN, 5

.end
