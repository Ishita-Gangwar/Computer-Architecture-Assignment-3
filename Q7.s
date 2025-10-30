@ ARM7 Assembly Program to Find the Length of a Null-Terminated String
@
@ This program calculates the number of characters in a string
@ before the first null (0x00) byte.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ string_length function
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
    @ --- Function Prologue ---
    @ Save worker registers and link register
    STMFD sp!, {r1, r2, lr}

    @ r1 = length counter
    @ r2 = temporary register for holding loaded byte
    @ r0 = pointer to the current char (passed as argument)

    MOV r1, #0          @ Initialize length counter to 0

loop:
    @ LDRB = "Load Register Byte"
    @ [r0], #1 = "Post-indexed addressing":
    @ 1. Load the byte at the address in r0 into r2.
    @ 2. AFTER loading, add 1 to r0 (advancing it to the next char).
    LDRB r2, [r0], #1

    @ Check if the loaded byte is the null terminator (0)
    CMP r2, #0
    BEQ done            @ If 0, branch to done

    @ If not 0, increment the length counter
    ADD r1, r1, #1
    B loop              @ Go back to the loop

done:
    @ Loop is finished. The total length is in r1.
    @ Move the final result from r1 to r0 (the return register).
    MOV r0, r1

    @ --- Function Epilogue ---
    @ Pop saved registers and return
    LDMFD sp!, {r1, r2, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.
    @ We assume it's valid for this demo.

    @ Load the address of the test string into r0
    LDR r0, =test_string

    @ Call the string_length function
    BL string_length

    @ The result (length of "Hello") is 5.
    @ It is now in r0.
    MOV r1, r0          @ Copy result to r1 for inspection


    @ --- Test 2: Empty String ---
    LDR r0, =empty_string
    BL string_length
    @ The result (length of "") is 0.
    @ It is now in r0.
    MOV r2, r0          @ Copy result to r2 for inspection


@ Halt the processor
stop:
    B stop


@-------------------------------------------------
@ .data - Data Section
@-------------------------------------------------
    .data
    .align 4            @ Ensure data is word-aligned

@ .asciz automatically adds a null terminator (0x00)
test_string:
    .asciz "Hello"      @ 5 chars + null terminator

empty_string:
    .asciz ""           @ 0 chars + null terminator

.end
