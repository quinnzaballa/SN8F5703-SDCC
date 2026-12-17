; This file will insert a manual boot up sequence.
; funtions:
;   Zero out the IRAM, and set SP then jmp to user code.
;   UserCode main is v_main(void), skip main(void) as its a sdcc linker ping that sdcc will insert its start code, which WE dont want!

    .GLOBL  _BOOT

    .AREA   RESET   (ABS,CODE)
    .ORG    0x0000
    LJMP    _BOOT ; a51-disable-line AM003

    ; Move to new design, for frequency change, etc.

    ; .AREA   SBOOT   (ABS,CODE)
    ; .ORG    0x0094
    ; ; Initialize the Clock first as documentation recommends
    ; ; Check the documentation about this to learn more about it.
    ; _BOOT:
    ; MOV     0x8E,#0x70
    ; MOV     0xE5,#0x5
    ; MOV     0xE6,#0x69
    ; MOV     0x8E,#0
    ; ; Zero out the IRAM first
    ; MOV     R0,#0xFF
    ; CLR     A
    ; _BOOTLP:
    ; MOV     @R0,A
    ; DJNZ    R0,_BOOTLP
    ; MOV     R0,A
    ; MOV     SP,#128 ;; Change this if you want. its placed in the same region where the SFR is.
    ; ;; _v_main starts here.
    ; ACALL   _v_main ; a51-disable-line AM003
    ; _WRAPPER:
    ; ; Initiate a reset if it ever did. spam it.
    ; MOV     0xF7,#1
    ; MOV     0xF7,#1
    ; SJMP    _WRAPPER ; stop the v_main from trying to sneak out. without this, it might jump to different places, and might kill a component if it goes rogue. last line of defense
    