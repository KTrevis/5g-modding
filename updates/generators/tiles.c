#include "input.h"

typedef struct { u8 c[4]; } Pixel;
typedef struct { int first, n; } Group;
static Pixel pixels[2048], sorted[2048];

static int quantize(const Pixel *src,u8 *tiles,u8 *pal) {
    int count=0;
    for (int i=0;i<2048;i++) if (src[i].c[3]>=128) pixels[count++]=src[i];
    if (!count) return 0;
    Group groups[15]={{0,count}};
    int ng=1;
    while (ng<15) {
        int best=0,axis=0,index=0;
        for (int j=0;j<ng;j++) {
            Group g=groups[j];
            for (int k=2;k>=0;k--) {
                int lo=255,hi=0;
                for (int i=g.first;i<g.first+g.n;i++) {
                    int c=pixels[i].c[k];
                    if (c<lo) lo=c;
                    if (c>hi) hi=c;
                }
                int score=(hi-lo)*(hi-lo)*g.n;
                if (score>best) { best=score; index=j; axis=k; }
            }
        }
        if (!best) break;
        Group g=groups[index];
        int offsets[257]={0};
        for (int i=g.first;i<g.first+g.n;i++) offsets[pixels[i].c[axis]+1]++;
        for (int i=1;i<257;i++) offsets[i]+=offsets[i-1];
        for (int i=g.first;i<g.first+g.n;i++) sorted[offsets[pixels[i].c[axis]]++]=pixels[i];
        memcpy(pixels+g.first,sorted,g.n*sizeof(Pixel));
        for (int i=index;i<ng-1;i++) groups[i]=groups[i+1];
        groups[ng-1]=(Group){g.first,g.n/2};
        groups[ng++]=(Group){g.first+g.n/2,g.n-g.n/2};
    }
    int colors[15][3]={0};
    for (int j=0;j<ng;j++) {
        Group g=groups[j];
        uint16_t rgb=0;
        for (int k=0;k<3;k++) {
            int sum=0;
            for (int i=g.first;i<g.first+g.n;i++) sum+=pixels[i].c[k];
            colors[j][k]=nearbyint((double)sum/g.n);
            rgb|=(colors[j][k]>>3)<<(5*k);
        }
        memcpy(pal+2*(j+1),&rgb,2);
    }
    for (int i=0;i<2048;i++) {
        if (src[i].c[3]<128) continue;
        int best=200000,idx=0;
        for (int j=0;j<ng;j++) {
            int score=0;
            for (int k=0;k<3;k++) {
                int d=src[i].c[k]-colors[j][k];
                score+=d*d;
            }
            if (score<best) { best=score; idx=j+1; }
        }
        int x=i%32,y=i/32;
        tiles[32*(4*(y/8)+x/8)+4*(y%8)+(x%8)/2]|=idx<<(4*(x%2));
    }
    return 1;
}

int generate(const u8 *p,u32 size,u8 *out,u32 cap) {
    const u8 *end=p+size;
    if (cap!=8448) return 0;
    for (int i=0;i<8;i++) {
        u32 n;
        const u8 *data=take(&p,end,&n);
        if (!data || n!=8192 || !quantize((const Pixel*)data,out+i*1024,out+8192+32*i)) return 0;
    }
    return cap;
}
