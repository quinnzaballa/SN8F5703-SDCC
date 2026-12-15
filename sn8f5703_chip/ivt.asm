; This file contains Interrupt Vector Jmp placements...

    .AREA IVT  (ABS,CODE)
    ; TIMER0
    .ORG 0x0003
    ;ljmp _your_function_here