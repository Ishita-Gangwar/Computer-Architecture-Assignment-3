@ ARM7 Assembly Program to Convert a Lowercase Char to Uppercase
@
@ This program checks if a character is a lowercase letter
@ and converts it to uppercase if it is.
@ If it's not a lowercase letter, it's returned unchanged.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ to_upper function
@ Converts a character in r0 to uppercase if it is lowercase.
@
@ Input:
@   r0 = The 32-bit (unsigned byte) char to check (ASCII value)
@
@ Output:
@   r0 = The converted char (or original char if no conversion)
@
@ Clobbers: r1
@-------------------------------------------------
to_upper:
    @ --- Function Prologue ---
    STMFD sp!, {r1, lr}     @ Save r1 (worker) and lr (return address)

    @ r1 will be used for comparisons

    @ 1. Check if char is *less than* 'a'
    MOV r1, #'a'            @ Load ASCII value of 'a' (0x61)
    CMP r0, r1
    BLT done                @ If r0 < 'a', branch to done (return)

    @ 2. Check if char is *greater than* 'z'
    MOV r1, #'z'            @ Load ASCII value of 'z' (0x7A)
    CMP r0, r1
    BGT done                @ If r0 > 'z', branch to done (return)

    @ 3. If we are here, char is 'a' <= r0 <= 'z'
    @ Convert to uppercase by subtracting the difference
    @ between 'a' and 'A' (0x61 - 0x41 = 0x20, or 32)
    SUB r0, r0, #0x20

done:
    @ --- Function Epilogue ---
    LDMFD sp!, {r1, pc}     @ Pop r1 and return (by loading pc)


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.
    @ We assume it's valid for this demo.

    @ --- Test 1: Convert a lowercase letter ---
    MOV r0, #'c'            @ Load 'c' (0x63) into r0
    BL to_upper
    @ r0 now contains 'C' (0x43)
    MOV r1, r0              @ Copy result to r1 for inspection

    @ --- Test 2: Test an uppercase letter ---
    MOV r0, #'K'            @ Load 'K' (0x4B) into r0
    BL to_upper
    @ r0 now contains 'K' (0x4B) - unchanged
    MOV r2, r0              @ Copy result to r2 for inspection

    @ --- Test 3: Test a non-alphabet character ---
    MOV r0, #'!'            @ Load '!' (0x21) into r0
    BL to_upper
    @ r0 now contains '!' (0x21) - unchanged
    MOV r3, r0              @ Copy result to r3 for inspection


@ Halt the processor
stop:
    B stop

.end
