@ ARM7 Assembly Program to Reverse a Null-Terminated String
@
@ This program reverses a string in-place in memory.
@ It uses a "two-pointer" method:
@ 1. Call string_length to find the length.
@ 2. Set p_start to the beginning of the string.
@ 3. Set p_end to the end of the string (length - 1).
@ 4. Loop, swapping the bytes at p_start and p_end.
@ 5. Increment p_start and decrement p_end until they meet.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ reverse_string function
@ Reverses a null-terminated string in-place.
@
@ Input:
@   r0 = Pointer to the start of the string
@
@ Output:
@   r0 = Pointer to the start of the string (unchanged)
@
@ Clobbers: r1, r2, r3, r4, r5, r6
@ This function calls string_length, so its clobbers apply.
@-------------------------------------------------
reverse_string:
    @ --- Function Prologue ---
    @ Save worker registers and link register
    STMFD sp!, {r1-r6, lr}

    @ r4 = original string pointer (for return value)
    @ r5 = p_start (pointer to the beginning)
    @ r6 = p_end (pointer to the end)
    @ r1 = length
    @ r2, r3 = temp registers for byte swapping

    MOV r4, r0          @ Save original string pointer
    
    @ --- 1. Find the length of the string ---
    @ r0 is already set as the input for string_length
    BL string_length
    @ r0 now contains the length
    MOV r1, r0          @ Copy length to r1

    @ --- 2. Check for empty or 1-char string ---
    CMP r1, #1
    BLT done_reverse    @ Branch if length < 1 (empty)
    BEQ done_reverse    @ Branch if length == 1 (single char)

    @ --- 3. Setup p_start and p_end pointers ---
    MOV r5, r4          @ r5 = p_start = address of first char
    
    @ Calculate p_end
    ADD r6, r4, r1      @ r6 = address *after* last char
    SUB r6, r6, #1      @ r6 = p_end = address of last char

reverse_loop:
    @ --- 4. Check if pointers have met or crossed ---
    CMP r5, r6
    BHS done_reverse    @ Branch if r5 >= r6 (Higher or Same)

    @ --- 5. Swap the bytes ---
    LDRB r2, [r5]       @ Load byte from p_start
    LDRB r3, [r6]       @ Load byte from p_end
    
    STRB r3, [r5]       @ Store p_end's byte at p_start
    STRB r2, [r6]       @ Store p_start's byte at p_end

    @ --- 6. Move pointers ---
    ADD r5, r5, #1      @ p_start++
    SUB r6, r6, #1      @ p_end--

    B reverse_loop      @ Continue loop

done_reverse:
    @ Restore the original string pointer to the return register
    MOV r0, r4

    @ --- Function Epilogue ---
    @ Pop saved registers and return
    LDMFD sp!, {r1-r6, pc}


@-------------------------------------------------
@ string_length function (copied from strlen.s)
@ Calculates the length of a null-terminated string.
@
@ Input:
@   r0 = Pointer to the start of the string
@
@ Output:
@   r0 = The length of the string (excluding the null terminator)
@
@ Clobbers: r1, r2
@-------------------------------------------------
string_length:
    STMFD sp!, {r1, r2, lr}
    MOV r1, #0          @ r1 = length counter
loop_strlen:
    LDRB r2, [r0], #1   @ Load byte and advance pointer
    CMP r2, #0          @ Check for null terminator
    BEQ done_strlen
    ADD r1, r1, #1      @ Increment length
    B loop_strlen
done_strlen:
    MOV r0, r1          @ Move result to r0
    LDMFD sp!, {r1, r2, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.

    @ --- Test 1: Odd length string ---
    LDR r0, =test_string_1
    BL reverse_string
    @ "Hello" -> "olleH"

    @ --- Test 2: Even length string ---
    LDR r0, =test_string_2
    BL reverse_string
    @ "ARM7" -> "7MRA"
    
    @ --- Test 3: Empty String ---
    LDR r0, =empty_string
    BL reverse_string
    @ "" -> ""


@ Halt the processor
stop:
    B stop


@-------------------------------------------------
@ .data - Data Section
@-------------------------------------------------
    .data
    .align 4            @ Ensure data is word-aligned

@ .asciz automatically adds a null terminator (0x00)
test_string_1:
    .asciz "Hello"

test_string_2:
    .asciz "ARM7"
    
empty_string:
    .asciz ""

.end
