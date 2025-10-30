.global _start     
.text               
.arm                

factorial:
    STMFD sp!, {r1, r2, lr}
    CMP r0, #1         
    MOVLE r0, #1       
    BLE fact_return    
    MOV r1, r0         
    MOV r2, #1        
fact_loop:
    
    MUL r2, r1, r2
    SUB r1, r1, #1
    CMP r1, #1
    BGT fact_loop
    MOV r0, r2

fact_return:
    LDMFD sp!, {r1, r2, pc}
_start:
    MOV r0, #5          
    BL factorial
    MOV r1, r0          @ r1 now holds the result.

halt:
 B halt
