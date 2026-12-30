#include "input.h"

// The local import supplies the NitroFS bytes and the original conversion
// instructions. The signed program chooses how to combine them.
static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value,p,4);
    return value;
}

int generate(const u8 *p,u32 size,u8 *out,u32 cap) {
    const u8 *end=p+size;
    u32 len,n;
    const u8 *src=take(&p,end,&len);
    const u8 *patch=take(&p,end,&n);
    if (!src || !patch) return 0;
    if (!n) {
        if (len!=cap) return 0;
        memcpy(out,src,len);
        return len;
    }
    if (n<8) return 0;
    u32 control=word(patch),diff=word(patch+4);
    if (control%24 || control>n-8 || diff>n-8-control || cap!=n-8-control) return 0;
    const u8 *row=patch+8,*delta=row+control,*extra=delta+diff;
    u32 used=0,pos=0;
    for (;row<patch+8+control;row+=24) {
        u32 a=word(row),b=word(row+8),seek=word(row+16);
        if (a>diff || b>patch+n-extra || a>cap-used || b>cap-used-a) return 0;
        for (u32 j=0;j<a;j++,pos++) out[used++]=*delta++ + (pos<len?src[pos]:0);
        diff-=a;
        memcpy(out+used,extra,b);
        used+=b;
        extra+=b;
        pos+=(row[23]&128)?-seek:seek;
    }
    return used==cap?used:0;
}
