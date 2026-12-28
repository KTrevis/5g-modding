/* Flat-shaded, depth-tested badge meshes, for the interface's icons and the badge case of the game's cut-in. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "badge_mesh.h"
#include "region_assets.h"

_Static_assert(sizeof(BwBadgeFace) == 22, "BDG1 triangle");

int bw_badge_load(const char *key, BwBadgeFace *faces, u32 first[BW_REGION_BADGES + 1])
{
    char magic[4];
    u32 count[BW_REGION_BADGES];
    FILE *f = bw_region_open(key, "badges");
    if (!f) return 0;
    int ok = fread(magic,1,4,f)==4 && !memcmp(magic,"BDG1",4) && fread(count,4,BW_REGION_BADGES,f)==BW_REGION_BADGES;
    first[0] = 0;
    for (int i=0; ok && i<BW_REGION_BADGES; ++i) {
        ok = count[i] && count[i]<=BW_BADGE_FACES-first[i];
        if (ok) first[i+1]=first[i]+count[i];
    }
    ok = ok && fread(faces,sizeof *faces,first[BW_REGION_BADGES],f)==first[BW_REGION_BADGES] && fgetc(f)==EOF;
    fclose(f);
    return ok;
}

void bw_badge_raster(const BwBadgeFace *faces, u32 count, int n, float scale, float cx, float cy,
                     float angle, float tilt, u8 *out, float *depth)
{
    float co = cosf(angle), si = sinf(angle), ct = cosf(tilt), st = sinf(tilt);
    float mid = n*.5f;
    memset(out, 0, n*n*4);
    for (int i = 0; i < n*n; ++i) depth[i] = -10;
    for (u32 j = 0; j < count; ++j) {
        const BwBadgeFace *f = &faces[j];
        float x[3], y[3], z[3];
        int left=n, right=0, top=n, bottom=0;
        for (int k = 0; k < 3; ++k) {
            float a=(f->xyz[3*k]-cx)/12000.f, b=(f->xyz[3*k+1]-cy)/12000.f, c=f->xyz[3*k+2]/12000.f;
            float d = c*co-a*si;
            x[k] = mid+scale*(a*co+c*si);
            y[k] = mid-scale*(b*ct-d*st);
            z[k] = b*st+d*ct;
            if (x[k]<left) left=(int)x[k];
            if (x[k]>right) right=(int)x[k];
            if (y[k]<top) top=(int)y[k];
            if (y[k]>bottom) bottom=(int)y[k];
        }
        float ax=x[1]-x[0], ay=y[1]-y[0], bx=x[2]-x[0], by=y[2]-y[0];
        float det=ax*by-ay*bx;
        if (fabsf(det)<.00001f) continue;
        for (int v=top<0?0:top; v<=bottom && v<n; ++v) {
            for (int u=left<0?0:left; u<=right && u<n; ++u) {
                float dx=u+.5f-x[0], dy=v+.5f-y[0];
                float s=(dx*by-dy*bx)/det, t=(dy*ax-dx*ay)/det;
                if (s<0 || t<0 || s+t>1) continue;
                float h=z[0]+s*(z[1]-z[0])+t*(z[2]-z[0]);
                int i=v*n+u;
                if (h<=depth[i]) continue;
                depth[i]=h;
                float light=cosf((u-mid-(v-mid)*.8f)/scale*1.6f+angle*5-1.6f);
                float shine=light>0 ? powf(light,80.f)*(f->metal?.5f:.32f) : 0;
                for (int k=0;k<3;++k) out[4*i+k]=(u8)(f->rgb[k]+(255-f->rgb[k])*shine);
                out[4*i+3]=255;
            }
        }
    }
}
