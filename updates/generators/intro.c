// Pack the backdrops of HeartGold's opening speech (a/1/2/0) for Black's intro.
// Each screen becomes a 16-color palette, its distinct tiles and a 32 x 32 map.
// The layout matches sdk/new_game_professor.c.
#include "input.h"

enum { MAIN_TILES = 8, SUB_TILES = 160, MAP = 32*32 };

static u32 word(const u8 *p) { return p[0]|p[1]<<8|p[2]<<16|(u32)p[3]<<24; }
static u32 half(const u8 *p) { return p[0]|p[1]<<8; }
static void put(u8 *p, u32 v) { p[0]=v; p[1]=v>>8; }

static const u8 *member(const u8 *narc, u32 size, u32 index, u32 least) {
    if (size<28 || memcmp(narc,"NARC",4) || index>=word(narc+24)) return NULL;
    u32 names=16+word(narc+20);
    if (names>size-8 || names<28+8*(index+1)) return NULL;
    u32 length=word(narc+names+4);
    if (length>size-8-names) return NULL;
    u32 files=names+length+8;
    u32 start=word(narc+28+8*index),end=word(narc+32+8*index);
    if (start>end || end>size-files || end-start<least) return NULL;
    return narc+files+start;
}

// The screen is 32 x 24. Its last row fills the eight rows below the display.
static int layer(const u8 *tiles, u32 ntiles, const u8 *colors, const u8 *screen, u8 *out, u32 room) {
    u8 *set=out+32,*map=set+32*room;
    u32 count=1,used=0;
    // Color 0 shows wherever nothing covers it. Give it the screen's last color.
    for (u32 i=0;i<MAP;i++) {
        u32 cell=half(screen+36+2*(i<768?i:736+i%32)),tile=cell&1023,bank=cell>>12;
        u8 made[32]={0};
        if (tile>=ntiles) return 0;
        for (u32 k=0;k<64;k++) {
            u32 from=((k>>3)^(cell&2048?7:0))*8+((k&7)^(cell&1024?7:0));
            u32 c=tiles[48+32*tile+from/2]>>(4*(from&1))&15,index=0;
            if (c) {
                u32 rgb=half(colors+40+32*bank+2*c);
                for (index=1;index<count && half(out+2*index)!=rgb;index++);
                if (index==16) return 0;
                if (index==count) put(out+2*count++,rgb);
                if (i==20*32) put(out,rgb);
            }
            made[k/2]|=index<<(4*(k&1));
        }
        u32 n=0;
        while (n<used && memcmp(set+32*n,made,32)) n++;
        if (n==room) return 0;
        if (n==used) memcpy(set+32*used++,made,32);
        put(map+2*i,n);
    }
    return 1;
}

int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 n,main=32+32*MAIN_TILES+2*MAP,sub=32+32*SUB_TILES+2*MAP;
    const u8 *narc=take(&p,p+size,&n);
    if (!narc || cap<main+sub) return 0;
    const u8 *tiles=member(narc,n,0,4144),*colors=member(narc,n,1,552),*screen=member(narc,n,3,1572);
    const u8 *tiles2=member(narc,n,32,5168),*colors2=member(narc,n,30,552),*screen2=member(narc,n,44,1572);
    if (!tiles || !colors || !screen || !tiles2 || !colors2 || !screen2) return 0;
    memset(out,0,main+sub);
    return layer(tiles,128,colors,screen,out,MAIN_TILES)
        && layer(tiles2,160,colors2,screen2,out+main,SUB_TILES) ? main+sub : 0;
}
