@ ARM7 Assembly Program to Check for Vowel or Consonant
@
@ This program checks if a character is a vowel (a,e,i,o,u)
@ in either lowercase or uppercase.
@
@ It returns 1 for a vowel and 0 for a consonant.
@ Note: This simple version assumes the input is an
@ alphabet character and doesn't check for numbers/symbols.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ check_vowel function
@ Checks if the character in r0 is a vowel.
@
@ Input:
@   r0 = The 32-bit (unsigned byte) char to check (ASCII value)
@
@ Output:
@   r0 = 1 if the char is a vowel
@   r0 = 0 if the char is a consonant
@-------------------------------------------------
check_vowel:
    @ --- Function Prologue ---
    @ We don't clobber any registers besides r0, so just save lr
    STMFD sp!, {lr}

    @ Compare against all lowercase vowels
    CMP r0, #'a'
    BEQ is_vowel
    CMP r0, #'e'
    BEQ is_vowel
    CMP r0, #'i'
    BEQ is_vowel
    CMP r0, #'o'
    BEQ is_vowel
    CMP r0, #'u'
    BEQ is_vowel

    @ Compare against all uppercase vowels
    CMP r0, #'A'
    BEQ is_vowel
    CMP r0, #'E'
    BEQ is_vowel
    CMP r0, #'I'
    BEQ is_vowel
    CMP r0, #'O'
    BEQ is_vowel
    CMP r0, #'U'
    BEQ is_vowel

is_consonant:
    @ If no match, it's a consonant
    MOV r0, #0          @ Return 0
    B done
    
is_vowel:
    @ If we branched here, it's a vowel
    MOV r0, #1          @ Return 1

done:
    @ --- Function Epilogue ---
    LDMFD sp!, {pc}     @ Pop return address into pc to return


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.
    @ We assume it's valid for this demo.

    @ --- Test 1: Lowercase vowel ---
    MOV r0, #'e'
    BL check_vowel
    @ r0 now contains 1
    MOV r1, r0              @ Copy result to r1 for inspection

    @ --- Test 2: Uppercase vowel ---
    MOV r0, #'I'
    BL check_vowel
    @ r0 now contains 1
    MOV r2, r0              @ Copy result to r2 for inspection

    @ --- Test 3: Lowercase consonant ---
    MOV r0, #'b'
    BL check_vowel
    @ r0 now contains 0
    MOV r3, r0              @ Copy result to r3 for inspection

    @ --- Test 4: Uppercase consonant ---
    MOV r0, #'Z'
    BL check_vowel
    @ r0 now contains 0
    MOV r4, r0              @ Copy result to r4 for inspection


@ Halt the processor
stop:
    B stop

.end
