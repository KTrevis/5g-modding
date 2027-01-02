#pragma once
#include "input.h"

static inline void big(u8 *p, u32 v) {
    for (int i=3; i>=0; --i, v>>=8) p[i] = v;
}

static inline u8 *chunk(u8 *p, const char *name, const u8 *data, u32 n) {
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

// Indexed PNG with a transparent first colour. `block` has 7 free bytes, then `size` bytes
// of rows, each after a zero filter byte, then 4 free bytes. Stored without compression.
static inline int png(u8 *out, u32 cap, u32 width, u32 height, u8 bits, const u8 *rgb, u32 colors,
                      u8 *block, u32 size) {
    if (size > 65535 || cap < 8+25+12+3*colors+13+12+size+11+12) return 0;
    const u8 start[7] = {0x78,1,1,size&255,size>>8,(~size)&255,255-(size>>8)};
    memcpy(block, start, 7);
    u32 a=1, b=0;
    for (u32 i=7; i<size+7; i++) {
        a=(a+block[i])%65521;
        b=(b+a)%65521;
    }
    big(block+size+7, (b<<16)|a);
    memcpy(out,"\211PNG\r\n\032\n",8);
    u8 header[13] = {0};
    big(header, width);
    big(header+4, height);
    header[8] = bits;
    header[9] = 3;
    u8 *q=chunk(out+8,"IHDR",header,sizeof header);
    q=chunk(q,"PLTE",rgb,3*colors);
    q=chunk(q,"tRNS",(const u8 *)"\0",1);
    q=chunk(q,"IDAT",block,size+11);
    return chunk(q,"IEND",NULL,0)-out;
}
