#include "png.h"

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

// HeartGold IPKJ a/1/0/3, member 10. Two 32x32 surprise frames.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 n;
    const u8 *arc = take(&p, p+size, &n);
    if (!arc || n!=145000 || memcmp(arc,"NARC",4)) return 0;
    u32 names = 16 + word(arc+20);
    if (names<16 || names>n-8 || word(arc+names+4)>n-names-8) return 0;
    u32 bank = names + word(arc+names+4) + 8;
    const u8 *entry = arc+28+8*10;
    u32 start = word(entry);
    if (start>n-bank || n-bank-start<1248 || word(entry+4)-start!=1248) return 0;
    const u8 *sheet = arc+bank+start;
    if (memcmp(sheet,"BTX0",4) || memcmp(sheet+20,"TEX0",4) ||
        memcmp(sheet+120,"fuki_bikkuri.1",14) || memcmp(sheet+136,"fuki_bikkuri.2",14)) return 0;
    const u8 *pixels = sheet+192, *palette = sheet+1216;

    // Use facing to select the reaction frame, independent of the walk cycle.
    enum { bytes = (96+1)*128 };
    u8 rgb[24], block[bytes+11] = {0};
    for (int i=0; i<8; i++) {
        unsigned c = palette[2*i] | (palette[2*i+1]<<8);
        for (int j=0; j<3; j++) rgb[3*i+j] = ((c>>(5*j))&31)*255/31;
    }
    for (int y=0; y<128; y++) for (int x=0; x<96; x++) {
        int u = x%32, v = y%32, frame = (y/32)%2;
        block[8+y*97+x] = (pixels[frame*512+v*16+u/2] >> (4*(u%2))) & 15;
    }
    return png(out, cap, 96, 128, 8, rgb, 8, block, bytes);
}
