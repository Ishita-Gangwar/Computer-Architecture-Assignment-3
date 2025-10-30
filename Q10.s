.global _start     
.text              
.arm               


memcpy:
    @ --- Function Prologue ---
    @ Save worker registers, original dest (r0), and link register
    @ r4 will hold the original destination pointer for the return value
    STMFD sp!, {r1, r2, r3, r4, lr}
    MOV r4, r0          @ Save original destination pointer

memcpy_loop:
    CMP r2, #0
    BEQ memcpy_done     @ If counter == 0, we're done
    LDRB r3, [r1], #1
    STRB r3, [r0], #1
    SUB r2, r2, #1
    B memcpy_loop       @ Branch back to the loop

memcpy_done:
    MOV r0, r4
    LDMFD sp!, {r1, r2, r3, r4, pc}
_start:
    LDR r0, =dst_data
    LDR r1, =src_data
    LDR r2, =DATA_LEN
BL memcpy
halt:
B halt
src_data:
    .word 0x11111111
    .word 0x22222222
    .word 0x33333333
.equ DATA_LEN, 12

dst_data:
    .space DATA_LEN

.end

