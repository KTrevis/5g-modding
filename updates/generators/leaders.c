#include "input.h"

static u8 image[65536];
static int unpack(const u8 *p,u32 n) {
    if (n<4 || *p!=0x11) return 0;
    u32 len=p[1]+256*p[2]+65536*p[3],pos=0,i=4;
    if (len>sizeof image || len<4144) return 0;
    while (pos<len) {
        if (i>=n) return 0;
        int flags=p[i++];
        for (int bit=128;bit && pos<len;bit>>=1) {
            if (i>=n) return 0;
            if (!(flags&bit)) { image[pos++]=p[i++]; continue; }
            u32 a=p[i++],count=a>>4;
            if (count<2) {
                if (i+2+count>n) return 0;
                u32 v=a&15;
                if (count) v=v*256+p[i++];
                count=(count?273:17)+v*16+(p[i]>>4);
                a=p[i++];
            } else count++;
            if (i>=n) return 0;
            u32 back=(a&15)*256+p[i++]+1;
            if (back>pos || count>len-pos) return 0;
            while (count--) { image[pos]=image[pos-back]; pos++; }
        }
    }
    return 1;
}

int generate(const u8 *p,u32 size,u8 *out,u32 cap) {
    const u8 *end=p+size;
    const int centers[]={64,48,78,55,84,70,50,65};
    if (cap!=16640) return 0;
    for (int i=0;i<8;i++) {
        u32 n;
        const u8 *tile=take(&p,end,&n);
        if (!tile || !unpack(tile,n)) return 0;
        const u8 *pal=take(&p,end,&n);
        if (!pal || n<72) return 0;
        u8 *dst=out+16384+i*32;
        dst[0]=0xa2; dst[1]=0x18;
        memcpy(dst+2,pal+42,30);
        for (int y=8;y<56;y++) for (int x=8;x<56;x++) {
            int u=centers[i]+x-32,v=y-8+(i==7?10:0);
            int off=48+32*(16*(v/8)+u/8)+4*(v%8)+(u%8)/2;
            out[i*2048+y*32+x/2]|=((image[off]>>(4*(u%2)))&15)<<(4*(x%2));
        }
    }
    return cap;
}
