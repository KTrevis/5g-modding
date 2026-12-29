#include "input.h"

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

static void big(u8 *p, u32 v) {
    for (int i=3; i>=0; --i, v>>=8) p[i] = v;
}

static u8 *chunk(u8 *p, const char *name, const u8 *data, u32 n) {
    big(p, n);
    memcpy(p+4, name, 4);
    if (n) memcpy(p+8, data, n);
    u32 crc = ~0u;
    for (u32 i=4; i<n+8; i++) {
        crc ^= p[i];
        for (int b=0; b<8; b++) crc = (crc>>1) ^ ((crc&1) ? 0xedb88320u : 0);
    }
    big(p+8+n, ~crc);
    return p+12+n;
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
    if (cap < 8+25+36+13+12+bytes+11+12) return 0;
    u8 rgb[24], block[bytes+11] = {0x78,1,1,bytes&255,bytes>>8,(~bytes)&255,255-(bytes>>8)};
    for (int i=0; i<8; i++) {
        unsigned c = palette[2*i] | (palette[2*i+1]<<8);
        for (int j=0; j<3; j++) rgb[3*i+j] = ((c>>(5*j))&31)*255/31;
    }
    for (int y=0; y<128; y++) for (int x=0; x<96; x++) {
        int u = x%32, v = y%32, frame = (y/32)%2;
        block[8+y*97+x] = (pixels[frame*512+v*16+u/2] >> (4*(u%2))) & 15;
    }
    u32 a=1, b=0;
    for (int i=7; i<bytes+7; i++) {
        a=(a+block[i])%65521;
        b=(b+a)%65521;
    }
    big(block+bytes+7, (b<<16)|a);
    memcpy(out,"\211PNG\r\n\032\n",8);
    const u8 header[13] = {0,0,0,96,0,0,0,128,8,3,0,0,0};
    u8 *q=chunk(out+8,"IHDR",header,sizeof header);
    q=chunk(q,"PLTE",rgb,sizeof rgb);
    q=chunk(q,"tRNS",(const u8 *)"\0",1);
    q=chunk(q,"IDAT",block,sizeof block);
    return chunk(q,"IEND",NULL,0)-out;
}
