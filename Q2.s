.global _start      @ Make _start visible to the linker
.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)
reverse_array_stack:
    MOV r2, r1          @ r2 = loop counter (copy array length)
    MOV r4, r0          @ r4 = pointer to current array element
                        @ (copy array base address)

push_loop:
    CMP r2, #0          @ Check if counter == 0
    BEQ done_pushing    @ If so, exit the push loop
    LDR r3, [r4], #4
STMFD sp!, {r3}

    SUB r2, r2, #1      @ Decrement loop counter
    B push_loop         @ Branch back to the start of the loop

done_pushing:
    -

    MOV r2, r1          @ r2 = reset loop counter to array length
    MOV r4, r0          @ r4 = reset pointer to the start of the array

pop_loop:
    CMP r2, #0          @ Check if counter == 0
    BEQ done_popping    @ If so, exit the pop loop

   
    LDMFD sp!, {r3}

    
    STR r3, [r4], #4

    SUB r2, r2, #1      @ Decrement loop counter
    B pop_loop          @ Branch back to the start of the loop

done_popping:
   
    LDMFD sp!, {r0, r1, r2, r3, r4, pc}



_start:
  
    LDR r1, =ARRAY_LEN

   
    BL reverse_array_stack

    
halt:
B halt
    .data
    .align 4            @ Ensure data is 4-byte aligned

my_array:
    .word 10
    .word 20
    .word 30
    .word 40
    .word 50


.equ ARRAY_LEN, 5

.end

