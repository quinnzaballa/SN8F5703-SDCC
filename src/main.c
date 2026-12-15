#include "sn8f5703.h"

void v_main(void)
{
    // The program should always start as v_main! as this is using a custom boot and start configuration,
    // Check the code samples I made for the SN85703 (NOTE: This only tackles the SN8F570320SG chip, which I currently have.) 
    // Good amount of C programming and knowledge of reading documentation is a must!!!

    // PROGRAM STARTS AT 0x00B0 on IROM, if anything helps. otherwise check ./build/sn8f5703_fw.bin 

    // Take a note that this v_main will loop, which I did not intend. But if you ever forget to add while loop, the sboot will reset the chip for safety purposes.
    // So its advisable to use while loops for looped functions, otherwise, put one at the end of the code in this function.

    // This example will show the v_main tries to jump/return out, and will reset.

    uint8_t src = SRST;
    P00 = 0;    // pull line low.
    P0M = 1;

    if (src & 0x1)
    {
        P00 = 0;    // Pulls line low if reset was detected.
        while(1);   // make it stuck here
    }

    // make soft pwm 8c@50%dc
    for (uint8_t i = 0; i < 8; i++)
    {
        P00 = 1;
        for (volatile uint32_t j = 0; j < 100000; j++);
        P00 = 0;
        for (volatile uint32_t k = 0; k < 100000; k++);
    }

    // no while loop here so it will run the on compile ret instruction causing a software reset.
}