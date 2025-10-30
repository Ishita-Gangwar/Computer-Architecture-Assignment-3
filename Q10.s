@ ARM7 Assembly Program to Copy a Block of Memory
@
@ This program demonstrates a byte-by-byte memory copy,
@ similar to the C standard library function memcpy.

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ memcpy function
@ Copies N bytes of memory from a source to a destination.
@
@ Input:
@   r0 = Pointer to the destination
@   r1 = Pointer to the source
@   r2 = Number of bytes to copy (N)
@
@ Output:
@   r0 = Pointer to the destination (unchanged)
@
@ Clobbers: r1, r2, r3, r4 (all restored except r0)
@-------------------------------------------------
memcpy:
    @ --- Function Prologue ---
    @ Save worker registers, original dest (r0), and link register
    @ r4 will hold the original destination pointer for the return value
    STMFD sp!, {r1, r2, r3, r4, lr}
    MOV r4, r0          @ Save original destination pointer

memcpy_loop:
    @ Check if we have copied all bytes
    CMP r2, #0
    BEQ memcpy_done     @ If counter == 0, we're done

    @ Load 1 byte from source and post-increment source pointer
    LDRB r3, [r1], #1

    @ Store 1 byte to destination and post-increment dest pointer
    STRB r3, [r0], #1

    @ Decrement the byte counter
    SUB r2, r2, #1
    B memcpy_loop       @ Branch back to the loop

memcpy_done:
    @ Restore original destination pointer to r0 (return value)
    MOV r0, r4

    @ --- Function Epilogue ---
    @ Pop saved registers and return
    LDMFD sp!, {r1, r2, r3, r4, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@-------------------------------------------------
_start:
    @ In a real system, SP (r13) would be initialized.

    @ --- Setup and Call memcpy ---
    
    @ Load destination address into r0
    LDR r0, =dst_data

    @ Load source address into r1
    LDR r1, =src_data

    @ Load number of bytes to copy (12 bytes)
    LDR r2, =DATA_LEN

    @ Call the memory copy function
    BL memcpy

    @ After this call, the 12 bytes from src_data will
    @ have been copied into dst_data.

@ Halt the processor
stop:
    B stop


@-------------------------------------------------
@ .data - Data Section
@-------------------------------------------------
    .data
    .align 4            @ Ensure data is word-aligned

@ Source data block (3 words = 12 bytes)
src_data:
    .word 0x11111111
    .word 0x22222222
    .word 0x33333333

@ Define a constant for the data length
.equ DATA_LEN, 12

@ Destination data block
@ .space reserves 12 bytes, initialized to 0
dst_data:
    .space DATA_LEN

.end
