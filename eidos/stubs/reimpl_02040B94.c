/*
 * BG_SYS_InitRun (arm9/bg_sys.c) uploads zeroes, then immediately frees
 * its temporary buffer. A full BG clear during FIELD_SAVEANIME_Start
 * would need 32 KiB contiguous in the same heap as the loaded map.
 * GX/GXS uploads are synchronous. Reuse an aligned zero page for all
 * layers and keep the original byte offsets, including a partial tail.
 */
#include "stubs.h"

void BG_SYS_LoadTileLayerEx(u32 layer, const void *src, u32 offset, u32 size);
void BG_SYS_InitRun(u8 layer, u32 size, u32 offset, u32 heapId);

void BG_SYS_InitRun(u8 layer, u32 size, u32 offset, u32 heapId)
{
    static const u32 zeros[256] = {0};

    (void)heapId;
    while (size != 0) {
        u32 n = size < sizeof(zeros) ? size : sizeof(zeros);
        BG_SYS_LoadTileLayerEx(layer, zeros, offset, n);
        offset += n;
        size -= n;
    }
}
