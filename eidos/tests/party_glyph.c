/* A sparse NFTR mapping in font 0. U+00A9 has no glyph in this run. */
#include <assert.h>
#include "gf_font.c"

static u32 cursor;
int ARC_TOOL_SeekHandle(struct FSFile *file, u32 pos)
{
    assert(pos < 3 * 48);
    cursor = pos;
    return 1;
}

void ARC_TOOL_ReadHandle(struct ArcHandleRaw *file, u32 size, void *dest)
{
    assert(size == 48);
    *(u8 *)dest = cursor / 48;
}

static void decode(const u8 *src, u32 bits, u16 *dst) {}

int main(void)
{
    struct CMap map = {.ccodeBegin = 0xa9, .ccodeEnd = 0xa9, .mappingMethod = 1, .mapInfo = {0xffff}};
    u8 scratch[48] = {0}, metrics[4];
    struct GfFont font = {.charMap = (u8 *)&map, .missingGlyphIndex = 1,
                          .readGlyph = GF_FONT_ReadStreamedGlyph, .decodeGlyph = decode,
                          .glyph = {.cellSize = sizeof scratch}, .scratch = scratch};
    GF_FONT_ReadGlyph(&font, 0xa9, 0, metrics);
    assert(metrics[0] == 1);
    map.mapInfo[0] = 2;
    GF_FONT_ReadGlyph(&font, 0xa9, 0, metrics);
    assert(metrics[0] == 2);
}
