/* Link without the game allocator. Even the save animation's full layer
 * clear must work when the field heap has no free space. */
#include "port_test.h"
#include "../sdk/types.h"

void BG_SYS_InitRun(u8 layer, u32 size, u32 offset, u32 heapId);
void BG_SYS_LoadTileLayerEx(u32 layer, const void *src, u32 offset, u32 size);

static u32 next_offset;

void BG_SYS_LoadTileLayerEx(u32 layer, const void *src, u32 offset, u32 size)
{
    const u8 *bytes = src;
    u32 i;

    BW_CHECK_EQ("layer", layer, 3);
    BW_CHECK_EQ("contiguous upload", offset, next_offset);
    for (i = 0; i < size && bytes[i] == 0; ++i) {}
    BW_CHECK_EQ("zero bytes", i, size);
    next_offset += size;
}

int main(void)
{
    BG_SYS_InitRun(3, 0x8000, 0, 0x15);
    BW_CHECK_EQ("save animation", next_offset, 0x8000);
    next_offset = 32;
    BG_SYS_InitRun(3, 1056, 32, 0x15);
    BW_CHECK_EQ("partial last upload", next_offset, 1088);
    BG_SYS_InitRun(3, 0, 1088, 0x15);
    BW_CHECK_EQ("empty range", next_offset, 1088);
    BW_REPORT("test_bg_init_run");
}
