#include "input.h"

// Project the unrotated mesh onto the same 24-pixel grid as the card.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    u32 n;
    const u8 *m=take(&p,p+size,&n);
    if (!m || n<36 || memcmp(m,"BDG1",4) || cap!=8*24*24*4) return 0;
    u32 pos=36;
    for (int i=0;i<8;i++) {
        u8 *icon=out+i*24*24*4;
        for (int j=0;j<576;j++) memcpy(icon+j*4,"\020\100\062\000",4);
        for (u32 j=0;j<((const u32*)m)[i+1];j++) {
            if (n-pos<22) return 0;
            Face f;
            memcpy(&f,m+pos,22);
            pos+=22;
            float x[3],y[3];
            for (int k=0;k<3;k++) {
                x[k]=12+24*.47f*(f.xyz[k*3]/12000.f);
                y[k]=12-24*.47f*(f.xyz[k*3+1]/12000.f);
            }
            float ax=x[1]-x[0],ay=y[1]-y[0],bx=x[2]-x[0],by=y[2]-y[0];
            float det=ax*by-ay*bx;
            if (fabsf(det)<.00001f) continue;
            for (int v=0;v<24;v++) for (int u=0;u<24;u++) {
                float dx=u+.5f-x[0],dy=v+.5f-y[0];
                float s=(dx*by-dy*bx)/det,t=(dy*ax-dx*ay)/det;
                if (s>=0 && t>=0 && s+t<=1) icon[(v*24+u)*4+3]=255;
            }
        }
    }
    return pos==n?cap:0;
}
