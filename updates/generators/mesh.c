#include "input.h"

// Each primitive is an indexed array of xyz/rgb float pairs.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    const u8 *end=p+size;
    if (cap<36) return 0;
    memcpy(out,"BDG1",4);
    u32 pos=36;
    for (int slot=0;slot<8;slot++) {
        u32 n, start=pos;
        const u8 *q=take(&p,end,&n);
        if (!q) return 0;
        const u8 *stop=q+n;
        while (q<stop) {
            if (stop-q<12) return 0;
            u32 fields[3];
            memcpy(fields,q,12);
            q+=12;
            u32 count=fields[0], indices=fields[1];
            if (count>65536 || indices%3 || indices>49152 ||
                stop-q<24*count+2*indices || fields[2]>255) return 0;
            const u8 *ids=q+24*count;
            for (u32 i=0;i<indices;i+=3) {
                if (cap-pos<22) return 0;
                Face f={.metal=fields[2]};
                for (int j=0;j<3;j++) {
                    uint16_t id;
                    memcpy(&id,ids+2*(i+j),2);
                    if (id>=count) return 0;
                    float v[6];
                    memcpy(v,q+24*id,24);
                    for (int k=0;k<3;k++) {
                        double c=v[k+3], x=nearbyint((double)v[k]*12000);
                        if (!(x>=-32768 && x<=32767 && c>=0 && c<=1)) return 0;
                        f.xyz[j*3+k]=x;
                        if (!j) f.rgb[k]=nearbyint(255*(c<=.0031308?12.92*c:1.055*pow(c,1/2.4)-.055));
                    }
                }
                memcpy(out+pos,&f,22);
                pos+=22;
            }
            q=ids+2*indices;
        }
        if (pos==start) return 0;
        ((u32*)out)[slot+1]=(pos-start)/22;
    }
    return pos;
}
