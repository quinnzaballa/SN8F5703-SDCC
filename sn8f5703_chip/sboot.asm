; This file will insert a manual boot up sequence.
; funtions:
;   Zero out the IRAM, and set SP then jmp to user code.
;   UserCode main is v_main(void), skip main(void) as its a sdcc linker ping that sdcc will insert its start code, which WE dont want!

    .GLOBL  _v_main
    .GLOBL  _boot

    .AREA   RESET   (ABS,CODE)
    .ORG    0x0000
    ljmp    _boot

    .AREA   SBOOT   (ABS,CODE)
    .ORG    0x0094
    ; Initialize the Clock first as documentation recommends
    ; Check the documentation about this to learn more about it.
    _boot:
    mov     0x8E,#0x70
    mov     0xE5,#0x5
    mov     0xE6,#0x69
    mov     0x8E,#0
    ; Zero out the IRAM first
    mov     R0,#0xFF
    clr     A
    _bootLp:
    mov     @R0,A
    DJNZ    R0,_bootLp
    mov     R0,A
    mov     SP,#128 ;; Change this if you want. its placed in the same region where the SFR is.
    ;; _v_main starts here.
    ajmp    _v_main ; a51-disable-line AM003