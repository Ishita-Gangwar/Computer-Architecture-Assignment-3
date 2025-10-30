@ ARM7 Assembly Program to Calculate Factorial
@
@ This program calculates the factorial of a number N.
@ The number N is loaded into register r0 in the _start section.
@ The factorial function is called, and the result is returned in r0.
@
@ Note: Factorial grows very quickly. This program uses 32-bit registers,
@ so it will overflow for N > 12.
@ (12! = 479,001,600, which fits in 32 bits)
@ (13! = 6,227,020,800, which overflows a 32-bit unsigned integer)

.global _start      @ Make _start visible to the linker

.text               @ Start of the code section
.arm                @ Use ARM instructions (not Thumb)

@-------------------------------------------------
@ factorial function
@ Calculates the factorial of the number in r0.
@ Input:  r0 = Number N
@ Output: r0 = N!
@ Clobbers: r1, r2
@
@ This implementation uses the standard ARM EABI (Embedded Application Binary Interface)
@ function prologue and epilogue to save and restore registers.
@-------------------------------------------------
factorial:
    @ --- Function Prologue ---
    @ Push registers we will modify (r1, r2) and the link register (lr)
    @ onto the stack. lr holds the return address.
    STMFD sp!, {r1, r2, lr}

    @ --- Base Case Check ---
    CMP r0, #1          @ Compare N with 1
    @ If N is 0 or 1, the factorial is 1.
    MOVLE r0, #1        @ Set r0 = 1 if N <= 1
    BLE fact_return     @ Branch to the return sequence if N <= 1

    @ --- Iterative Calculation ---
    MOV r1, r0          @ r1 = N (use r1 as the loop counter)
    MOV r2, #1          @ r2 = 1 (use r2 as the result accumulator)

fact_loop:
    @ result = counter * result
    @ Note: ARM7-TDMI (ARMv4T) has the MUL instruction.
    MUL r2, r1, r2

    @ Decrement the loop counter
    SUB r1, r1, #1

    @ Loop if counter > 1
    CMP r1, #1
    BGT fact_loop

    @ Move the final result from r2 to r0 (the return register)
    MOV r0, r2

fact_return:
    @ --- Function Epilogue ---
    @ Pop the registers we saved (r1, r2) and the return address (lr)
    @ back from the stack.
    @ By loading the saved lr value directly into pc (r15), we return.
    LDMFD sp!, {r1, r2, pc}


@-------------------------------------------------
@ _start - Program Entry Point
@
@ This is where the program begins execution.
@ It sets up a test value and calls the factorial function.
@-------------------------------------------------
_start:
    @ We need a stack to use BL (Branch with Link)
    @ In a real system, the stack pointer (sp, r13) would be
    @ initialized by a bootloader or startup code.
    @ For this example, we'll just assume sp is valid.

    @ Set the input value N for factorial.
    @ Change this value to test other factorials.
    MOV r0, #5          @ Load N = 5 into r0

    @ Call the factorial function
    @ BL (Branch with Link) saves the address of the next
    @ instruction (stop) into the link register (lr, r14).
    BL factorial

    @ The result (5! = 120) is now in r0.
    @ We can move it to another register if we want to "keep" it.
    MOV r1, r0          @ r1 now holds the result.

@ Halt the processor by branching to the same instruction infinitely.
@ In a real application, you would return to an OS or a supervisor.
stop:
    B stop

.end                @ End of the assembly file
