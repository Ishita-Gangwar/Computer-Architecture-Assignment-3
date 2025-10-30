@ ARM7 Assembly Program to Reverse an Array using the Stack
@
@ This program demonstrates using the stack to reverse the
@ order of elements in an array.
@
@ 1. It pushes each element of the array onto the stack.
@ 2. It then pops each element off the stack and writes
@    it back into the array, achieving the reversal.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ reverse_array_stack function
@ Reverses an array of 32-bit words using the stack.
@
@ Input:
@   r0 = Pointer to the start of the array
@   r1 = Length of the array (number of 32-bit words)
@
@ Clobbers: r2, r3, r4
@-------------------------------------------------
reverse_array_stack:
    @ --- Function Prologue ---
    @ Save registers we will use (r0, r1 as inputs)
    @ and r2, r3, r4 as worker registers, plus the link register (lr).
    STMFD sp!, {r0, r1, r2, r3, r4, lr}

    @ r0 = array base pointer
    @ r1 = array length
    @ r2 = loop counter
    @ r3 = temporary register for holding loaded/popped values
    @ r4 = current array address pointer

    @ --- 1. PUSH elements onto the stack ---

    MOV r2, r1          @ r2 = loop counter (copy array length)
    MOV r4, r0          @ r4 = pointer to current array element
                        @ (copy array base address)

push_loop:
    CMP r2, #0          @ Check if counter == 0
    BEQ done_pushing    @ If so, exit the push loop

    @ Load the next word from the array into r3.
    @ [r4], #4 means "post-indexed addressing":
    @ 1. Load the value at the address in r4 into r3.
    @ 2. AFTER loading, add 4 to r4 (advancing it to the next word).
    LDR r3, [r4], #4

    @ Push the loaded value (r3) onto the stack.
    @ STMFD sp!, {r3} is the same as PUSH {r3}
    STMFD sp!, {r3}

    SUB r2, r2, #1      @ Decrement loop counter
    B push_loop         @ Branch back to the start of the loop

done_pushing:
    @ At this point, all array elements are on the stack.
    @ The last element (array[N-1]) is at the top of the stack.

    @ --- 2. POP elements back into the array ---

    MOV r2, r1          @ r2 = reset loop counter to array length
    MOV r4, r0          @ r4 = reset pointer to the start of the array

pop_loop:
    CMP r2, #0          @ Check if counter == 0
    BEQ done_popping    @ If so, exit the pop loop

    @ Pop the top value from the stack into r3.
    @ LDMFD sp!, {r3} is the same as POP {r3}
    LDMFD sp!, {r3}

    @ Store the value from r3 back into the array.
    @ Use post-indexed addressing to advance the pointer.
    STR r3, [r4], #4

    SUB r2, r2, #1      @ Decrement loop counter
    B pop_loop          @ Branch back to the start of the loop

done_popping:
    @ The array is now reversed in memory.

    @ --- Function Epilogue ---
    @ Pop all saved registers and return by loading PC.
    LDMFD sp!, {r0, r1, r2, r3, r4, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.
    @ We assume it's valid for this demo.

    @ Load the address of the array to be reversed into r0
    LDR r0, =my_array

    @ Load the length of the array into r1
    LDR r1, =ARRAY_LEN

    @ Call the reverse function
    BL reverse_array_stack

    @ The array `my_array` in memory is now reversed.

@ Halt the processor
stop:
    B stop


@-------------------------------------------------
@ .data - Data Section
@-------------------------------------------------
    .data
    .align 4            @ Ensure data is 4-byte aligned

@ The array to be reversed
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
