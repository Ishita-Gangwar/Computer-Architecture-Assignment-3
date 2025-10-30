@ ARM7 Assembly Program to Find the Maximum Element in an Array
@
@ This program iterates through an array of 32-bit integers
@ to find the largest value.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ find_max function
@ Finds the maximum value in an array of 32-bit integers.
@
@ Input:
@   r0 = Pointer to the start of the array
@   r1 = Length of the array (number of 32-bit words)
@
@ Output:
@   r0 = The maximum value found in the array.
@        (Returns 0 if the array length is 0)
@
@ Clobbers: r2, r3
@-------------------------------------------------
find_max:
    @ --- Function Prologue ---
    @ Save worker registers and link register
    STMFD sp!, {r1, r2, r3, lr}

    @ r1 = loop counter (from input)
    @ r2 = current maximum value
    @ r3 = temporary register for holding loaded element
    @ r0 = pointer to current array element (from input)

    @ Check for empty array
    CMP r1, #0
    BEQ empty_array

    @ Load the first element to be the initial maximum
    @ Use post-indexing to load [r0] and then advance r0
    LDR r2, [r0], #4
    
    @ Decrement length by 1, since we've loaded the first element
    SUB r1, r1, #1

find_loop:
    @ Check if we are done (counter == 0)
    CMP r1, #0
    BEQ done

    @ Load the next element and advance the pointer
    LDR r3, [r0], #4

    @ Compare the new element (r3) with the current max (r2)
    CMP r2, r3
    
    @ BGT = Branch if Greater Than (r2 > r3)
    @ BLT = Branch if Less Than (r2 < r3)
    @ If r2 is already greater or equal, skip the update
    BGE skip_update

    @ If we are here, r3 > r2, so update the max
    MOV r2, r3          @ current_max = new_element

skip_update:
    @ Decrement loop counter
    SUB r1, r1, #1
    B find_loop

empty_array:
    @ If array was empty, set return value to 0
    MOV r2, #0

done:
    @ Move the final result (in r2) to the return register (r0)
    MOV r0, r2

    @ --- Function Epilogue ---
    @ Pop saved registers and return
    LDMFD sp!, {r1, r2, r3, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.

    @ --- Test 1: Standard array ---
    LDR r0, =test_array_1
    LDR r1, =ARRAY_1_LEN
    BL find_max
    @ r0 will contain 95 (the max)
    MOV r5, r0          @ Copy result to r5 for inspection

    @ --- Test 2: Array with negative numbers ---
    LDR r0, =test_array_2
    LDR r1, =ARRAY_2_LEN
    BL find_max
    @ r0 will contain 10 (the max)
    MOV r6, r0          @ Copy result to r6 for inspection

@ Halt the processor
stop:
    B stop


@-------------------------------------------------
@ .data - Data Section
@-------------------------------------------------
    .data
    .align 4            @ Ensure data is word-aligned

test_array_1:
    .word 10
    .word 50
    .word 95
    .word 30
    .word 2
.equ ARRAY_1_LEN, 5

test_array_2:
    .word -5
    .word -100
    .word -2
    .word 10
    .word -50
.equ ARRAY_2_LEN, 5

.end
