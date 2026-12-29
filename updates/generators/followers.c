#include "input.h"

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, 4);
    return value;
}

// IPKJ a/0/8/1. Keep the default form, eight poses and both BGR555 palettes.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    static const uint16_t variants[] = {
        300,323,453,472,530,537,544,717,718,719,746,747,749,750,
        753,761,763,784,786,788,793,795,838,844
    };
    u32 n, pos = 494*4, species = 0, skip = 0;
    const u8 *arc = take(&p, p+size, &n);
    if (!arc || n != 4637368 || cap < pos || memcmp(arc,"NARC",4)) return 0;
    u32 bank = 16 + word(arc+20);
    if (bank > n-8 || word(arc+bank+4) > n-bank-8) return 0;
    bank += word(arc+bank+4) + 8;
    for (u32 id=297; id<=845; id++) {
        if ((id>=502 && id<=528) || (id>=825 && id<=829)) continue;
        if (skip < sizeof variants/sizeof *variants && id == variants[skip]) {
            skip++;
            continue;
        }
        const u8 *entry = arc+28+8*id;
        u32 offset = word(entry), len = word(entry+4)-offset;
        if ((len!=4544 && len!=16832) || offset>n-bank || len>n-bank-offset ||
            len-384>cap-pos || species>=493) return 0;
        const u8 *file = arc+bank+offset;
        if (memcmp(file,"BTX0",4) || word(file+16)!=20 ||
            word(file+40)!=364 || word(file+76)!=len-84) return 0;
        memcpy(out+species++*4, &pos, 4);
        memcpy(out+pos, file+384, len-384);
        pos += len-384;
    }
    memcpy(out+species*4, &pos, 4);
    return species==493 ? (int)pos : 0;
}
