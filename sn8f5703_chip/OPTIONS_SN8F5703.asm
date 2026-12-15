;------------------------------------------------------------------------------
;
;  Copyright (c) 2015 SONiX Technology Co., Ltd.
;  Version 2.0 - SN8F5703, SN8F57031, SN8F57032
;  Version 2.1 - Add code option address for MP5
;  Version 2.2 - Remove LVD option
;  Version 2.3 - Repair an error, omission, etc.
;  SDAS8051 (SDCC) Conversion
;------------------------------------------------------------------------------
;
;  This preference, such as watchdog, external reset pin, and clock source, is preloaded 
;  during the microcontroller's power-on.
;
;------------------------------------------------------------------------------
ROM_SIZE        .EQU    0x2000

;   Program Memory Security: <0x01=> Disable <0x00=> Enable
    SECURITY_SET    .EQU    0x01        ; {0x1FFF}

;   CPU Clock Source:
;   <0x0E=> IHRC 32 MHz <0x06=> IHRC 32 MHz with RTC <0x02=> X'tal 12 MHz <0x00=> X'tal 4 MHz <0x04=> External Clock
    CLOCKSRC_SET    .EQU    0x0E       ; {0x1FFF}

;   Noise Filter: <0x01=> Disable <0x00=> Enable
    NOISEFILT_SET   .EQU    0x01        ; {0x1FFC}

;   Reset Sources:
;   External Reset / GPIO Shared Pin: <0x00=> Reset with De-bounce <0x20=> Reset without De-bounce <0x30=> GPIO
    RESETPIN_SET    .EQU    0x30        ; {0x1FFC}

;   Watchdog Reset: <0x00=> Always <0x50=> Enable <0xA0=> Disable
    WATCHDOG_SET    .EQU    0xA0        ; {0x1FFF}

;   Watchdog Overflow Period: <0x00=> 64 ms <0x40=> 128 ms <0x80=> 256 ms <0xC0=> 512 ms
    WATCHCLK_SET    .EQU    0xC0        ; {0x1FFC}


    .AREA   CSEG (ABS, CODE)
    .ORG    0x1FF6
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