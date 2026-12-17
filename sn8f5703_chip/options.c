#pragma codeseg CONFSEG

// Watchdog Overflow Period: <0x00=> 64 ms <0x40=> 128 ms <0x80=> 256 ms <0xC0=> 512 ms
#ifndef WATCHCLK_SET
#define WATCHCLK_SET    0xC0
#endif

// External Reset / GPIO Shared Pin: <0x00=> Reset with De-bounce <0x20=> Reset without De-bounce <0x30=> GPIO
#ifndef RESETPIN_SET
#define RESETPIN_SET    0x30
#endif

// Noise Filter: <0x01=> Disable <0x00=> Enable
#ifndef NOISEFILT_SET
#define NOISEFILT_SET   0x01
#endif

// Watchdog Reset: <0x00=> Always <0x50=> Enable <0xA0=> Disable
#ifndef WATCHDOG_SET
#define WATCHDOG_SET    0xA0
#endif

// <0x0E=> IHRC 32 MHz <0x06=> IHRC 32 MHz with RTC <0x02=> X'tal 12 MHz <0x00=> X'tal 4 MHz <0x04=> External Clock
#ifndef CLOCKSRC_SET
#define CLOCKSRC_SET    0x0E
#endif

// Program Memory Security: <0x01=> Disable <0x00=> Enable
#ifndef SECURITY_SET
#define SECURITY_SET    0x01
#endif

void FSET(void) __naked
{
    #ifndef __INTELLISENSE__
        __asm
            ; .AREA   CSEG (ABS, CODE)
            ; .ORG    0x1FF6
            .DB     0xFF
            .DB     0xFF
            .DB     0xFF
            .DB     0xFF
            .DB     0xFF
            .DB     0xFF
            .DB     WATCHCLK_SET + RESETPIN_SET + 0x06 + NOISEFILT_SET
            .DB     0x5A
            .DB     0xA5
            .DB     WATCHDOG_SET + CLOCKSRC_SET + SECURITY_SET 
        __endasm;
    #endif
}