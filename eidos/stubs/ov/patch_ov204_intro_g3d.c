/*
 * patches: src/game/ov204/intro_g3d.c INTRO_G3D_SetSlotAlpha
 * keeps declarations
 *
 * The fade of a picture in the new game's intro. A mod's own professor
 * (sdk/new_game_professor.h) shows two friends as pictures on the band, which
 * is plane 2: the picture then blends with that plane too. Without such a mod
 * this is the game's own function.
 *
 * symbols:
 *   G2x_SetBlendAlpha_ 0x0207D63C arm
 *   MCSS_SetAlpha 0x02015FBC thumb
 */
typedef unsigned char u8;
typedef unsigned int u32;

/* sdk/new_game_professor.h, spelled out (docs/hooks.md). */
extern u32 bw_professor_class(void);

extern void G2x_SetBlendAlpha_(u32 *reg, int plane1, int plane2, int ev1, int ev2);
extern void MCSS_SetAlpha(void *object, u8 alpha);

#define BLDCNT    ((u32 *)0x04000050)
#define PLANE_3D  1
#define PLANES    9                 /* the game's: planes 0 and 3 */
#define BAND      4

/* src/game/ov204/intro_types.h, IntroMcssWork */
typedef struct IntroPictures {
    u32 heapId;
    void *sys;
    struct { void *object; u32 animFinished; u32 loopAnim; } slots[8];
} IntroPictures;

void INTRO_G3D_SetSlotAlpha(u8 *p, u8 index, u32 alpha)
{
    IntroPictures *work = (IntroPictures *)p;

    G2x_SetBlendAlpha_(BLDCNT, PLANE_3D, bw_professor_class() != 0 ? PLANES | BAND : PLANES, 0, 0);
    if (alpha > 31)
        alpha = 31;
    MCSS_SetAlpha(work->slots[index].object, (u8)alpha);
}
