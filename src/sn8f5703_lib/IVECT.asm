; This file contains Interrupt Vector Jmp placements...

    .area IVRT  (ABS,CODE)
    ; TIMER0
    .org 0x0003
    ;ljmp _your_function_here