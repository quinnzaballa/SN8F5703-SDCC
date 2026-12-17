// BOOT CONF
#include "sn8f5703.h"

#pragma codeseg BOOTCONF

// Change these settings when you execute make command.
// e.g. make <commans/args> STCK_LOC=64

#ifndef CKON_DIV
#define CKON_DIV    0x00u   /* Default Setting */
#endif
#ifndef FCPU_DIV
#define FCPU_DIV    0x05u   /* 8 MHZ */
#endif
#ifndef STCK_LOC
#define STCK_LOC    128    /* Default Stack Location */
#endif

extern void v_main(void);

void BOOT(void) __naked
{
    CKCON   =   0x70u;
    CLKSEL  =   FCPU_DIV;
    CLKCMD  =   0x69u;
    CKCON   =   CKON_DIV;

    #ifndef     __INTELLISENSE__
    __asm
        ; Zero out the IRAM first
        MOV     R0,#0xFF
        CLR     A
        _BOOTLP:
        MOV     @R0,A
        DJNZ    R0,_BOOTLP
        MOV     R0,A
        MOV     SP,#STCK_LOC
    __endasm;
    #endif

    v_main();

    // RQST reset
    SRST = 0x1u;
    SRST = 0x1u;

    #ifndef     __INTELLISENSE__
    __asm
        nop
    __endasm;
    #endif
}