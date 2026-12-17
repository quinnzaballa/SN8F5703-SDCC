#include "sn8f5703.h"

void v_main(void)
{
    EAL = 0;

    P0M = 1;
    if (SRST == 1) PCON = 1;
    P00 = 0;
}