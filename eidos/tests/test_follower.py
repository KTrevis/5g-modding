#!/usr/bin/env python3
"""The follower's place after a load, its pace and its hops over ledges."""
import pathlib
import struct
import sys
import subprocess
import tempfile
import unittest

SDK = pathlib.Path(__file__).resolve().parents[1] / "sdk"

HARNESS = r"""
#include <assert.h>
#include <string.h>
#include <stdlib.h>
typedef unsigned char u8; typedef signed char s8; typedef unsigned short u16;
typedef short s16; typedef unsigned u32; typedef int fx32; typedef long long s64;
#define BW_PORT_WEAK __attribute__((weak))
typedef struct { u32 id; } BwMonRef;
typedef struct { int (*party_ref)(int, BwMonRef *); int (*party_get)(BwMonRef, int, u32 *); } BwModState;
enum { BW_MON_FIELD_SPECIES, BW_MON_FIELD_IS_EGG, BW_MON_FIELD_PERSONALITY, BW_MON_FIELD_OT_ID };
struct BwPortVecFx32 { fx32 x, y, z; };
struct MmdlSys { int x; }; struct Mmdl { int x; };
#define BW_MOD_AVATAR_OBJ_ID_PLAYER 0xFFu
#define BW_MOD_AVATAR_ACMD_WALK 0x0Cu
#define BW_MOD_AVATAR_ACMD_STAND 0x00u
#define BW_MOD_AVATAR_ACMD_RUN 0x10u
typedef struct { u8 dir, moving, acmd_base; int linked; s16 target_x, target_z, cell_x, cell_y, cell_z;
                 fx32 pos_x, pos_z; } BwModAvatar;
static BwModAvatar av; static int live; static fx32 hop; static struct BwPortVecFx32 drawn;
static s16 px, pz; static fx32 fx, fz; static u16 facing, command; static u32 gap = 1;
static u8 wall[16][16];
static struct MmdlSys sys; static struct Mmdl mm, fm;
static fx32 cell_fx32(s16 c) { return ((fx32)c << 16) + 0x8000; }
static fx32 fx_abs(fx32 v) { return v < 0 ? -v : v; }
static struct MmdlSys *pool(void) { return &sys; }
static BwModAvatar *avatar_of(u32 h) { return h && live ? &av : NULL; }
static u32 bw_mod_avatar_create(u32 c, s16 x, s16 z, u8 d)
{ (void)c; memset(&av, 0, sizeof av); av.target_x = x; av.target_z = z; av.dir = d;
  av.pos_x = cell_fx32(x); av.pos_z = cell_fx32(z); live = 1; return 1; }
static struct Mmdl *avatar_record(BwModAvatar *a) { (void)a; return &fm; }
static void bw_mod_avatar_delete(u32 h) { (void)h; live = 0; }
void FLDMMDL_SetAcmd(struct Mmdl *m, u16 c) { (void)m; (void)c; }
int FLDMMDL_ACMD_ConvertCodeByDir(int d, int c) { return d + c; }
int FLDMMDL_CheckEndAcmd(struct Mmdl *m) { (void)m; return 1; }
void FLDMMDL_SetPos(struct Mmdl *m, const struct BwPortVecFx32 *p) { (void)m; drawn = *p; }
void FLDMMDL_SetGridNowX(struct Mmdl *m, short x) { (void)m; (void)x; }
void FLDMMDL_SetGridNowZ(struct Mmdl *m, int z) { (void)m; (void)z; }
int ov010_FLDMMDL_MOVE_UpdateHeight(struct Mmdl *m) { (void)m; return 1; }
void ov010_FLDMMDL_SetDrawOffset(struct Mmdl *m, const struct BwPortVecFx32 *p) { (void)m; hop = p->y; }
static void bw_mod_avatar_set_game_data(void *g) { (void)g; }
static int quiet = 1; static void *system_ = &sys, *bw_dsref__GameSystemGlobal = &system_;
void *bw_mod_state_quiet_field(void) { return quiet ? &sys : NULL; }
void *bw_mod_state_game_data(void) { return &sys; }
void *GAMESYSTEM_GetFieldMap(void *g) { return g; }
struct Mmdl *FLDMMDL_SysSearchObjId(struct MmdlSys *s, u32 i) { (void)s; (void)i; return &mm; }
void FLDMMDL_GetPos(struct Mmdl *m, struct BwPortVecFx32 *p) { if (m == &mm) { p->x = fx; p->y = 0; p->z = fz; } else *p = drawn; }
s16 ov010_FLDMMDL_GetGridNowX(struct Mmdl *m) { (void)m; return px; }
s16 ov010_FLDMMDL_GetGridNowY(struct Mmdl *m) { (void)m; return 0; }
s16 ov010_FLDMMDL_GetGridNowZ(struct Mmdl *m) { (void)m; return pz; }
u16 ov010_FLDMMDL_GetDirDisp(struct Mmdl *m) { (void)m; return facing; }
u16 ov010_FLDMMDL_GetAcmdCode(struct Mmdl *m) { (void)m; return command; }
u32 ov010_FLDMMDL_MOVE_HitCheckMoveCurrent(struct Mmdl *m, s16 x, s16 y, int z, u16 d)
{ (void)m; (void)y; (void)d; return wall[z][x] ? 2 : 1; }
#include "follower_body.inc"
void *ov021_FIELDMAP_GetFieldPlayer(void *m) { return m; }
u32 ov021_FIELD_PLAYER_GetFormCode(void *p) { (void)p; return 0; }
u32 ov021_FIELD_PLAYER_GetRideEffect(void *p) { (void)p; return 0; }
u32 POKE_TOOL_IsShinyOtIdPersonality(u32 o, u32 p) { (void)o; (void)p; return 0; }
u32 bw_ow_follower(u32 s, int shiny) { (void)s; (void)shiny; return 0x3819; }
u32 bw_ow_follower_gap(u32 c) { (void)c; return gap; }
static int ref(int i, BwMonRef *r) { (void)i; r->id = 0; return 0; }
static int get(BwMonRef r, int f, u32 *v) { (void)r; *v = f == BW_MON_FIELD_SPECIES ? 25 : 0; return 0; }
static const BwModState state = {ref, get};
const BwModState *bw_mod_state_table(void) { return &state; }

static void stand(int x, int z, int dir)
{
    follower_clear();
    memset(wall, 0, sizeof wall);
    px = x; pz = z; fx = cell_fx32(px); fz = cell_fx32(pz); facing = dir;
}
static void update(void)
{
    eidos_follower_begin();
    if (live) eidos_follower_end();
    follower_frame();
}

static void move(int x, int z, u16 code, fx32 dx, fx32 dz)
{
    px = x; pz = z; fx += dx; fz += dz; command = code;
    update();
}

static void at(int x, int z, int dir) { assert(live && av.target_x == x && av.target_z == z && av.dir == dir); }

int main(void)
{
    /* Loaded facing right: behind, looking at the player. */
    stand(8, 8, 3); bw_mod_avatar_loaded(); follower_frame(); at(7, 8, 3);
    int shiny; s16 x, y, z; u8 dir;
    assert(bw_mod_follower_position(&shiny, &x, &y, &z, &dir) == 25);
    assert(!shiny && x == 7 && y == 0 && z == 8 && dir == 3);
    /* Already there while the screen hides the map, but not after a warp. */
    quiet = 0;
    stand(8, 8, 3); bw_mod_avatar_loaded(); eidos_follower_load(); at(7, 8, 3);
    stand(8, 8, 3); eidos_follower_load(); assert(!live);
    assert(!bw_mod_follower_position(&shiny, &x, &y, &z, &dir));
    /* No room yet, as before the ground is in: tried again later. */
    bw_mod_avatar_loaded(); memset(wall, 1, sizeof wall); eidos_follower_load(); assert(!live);
    memset(wall, 0, sizeof wall); quiet = 1; follower_frame(); at(7, 8, 3);
    /* Behind is a wall: beside. */
    stand(8, 8, 3); wall[8][7] = 1; bw_mod_avatar_loaded(); follower_frame(); at(8, 9, 0);
    /* Nowhere to stand, or only in front: wait for a step. */
    stand(8, 8, 3); wall[8][7] = wall[7][8] = wall[9][8] = 1;
    bw_mod_avatar_loaded(); follower_frame(); assert(!live);
    move(9, 8, 0x0F, 0x1000, 0); at(8, 8, 3);
    /* A tall follower stands further back when there is room. */
    gap = 2; stand(8, 8, 1); bw_mod_avatar_loaded(); follower_frame(); at(8, 6, 1);
    stand(8, 8, 1); wall[6][8] = 1; bw_mod_avatar_loaded(); follower_frame(); at(8, 7, 1);
    gap = 1;
    /* After a warp it stays hidden until the first step. */
    stand(8, 8, 3); follower_loaded = 0; follower_frame(); assert(!live);

    /* Same cell time and gait as the player, one cell behind, on every frame. */
    static const struct { u16 command; int frames; u32 gait; } gait[] = {
        {0x0F, 16, 0x0C}, {0xAA, 16, 0x0C}, {0x13, 8, 0x10}, {0x5B, 8, 0x10}, {0x17, 4, 0x14}};
    for (unsigned g = 0; g < sizeof gait / sizeof *gait; g++) {
        stand(4, 8, 3); bw_mod_avatar_loaded(); follower_frame();
        for (int cell = 5; cell < 8; cell++)
            for (int f = 0; f < gait[g].frames; f++) {
                move(cell, 8, gait[g].command, 0x10000 / gait[g].frames, 0);
                assert(fx - av.pos_x == 0x10000 && drawn.x == av.pos_x && av.pos_z == fz);
                assert(av.acmd_base == gait[g].gait && av.dir == 3 && !hop);
            }
        update(); assert(av.acmd_base == BW_MOD_AVATAR_ACMD_STAND);
    }

    /* A ledge: to the edge while the player jumps, then over it in one step. */
    stand(8, 4, 1); bw_mod_avatar_loaded(); follower_frame(); at(8, 3, 1);
    for (int f = 0; f < 16; f++) {
        move(8, f < 8 ? 5 : 6, 0x39, 0, 0x2000);
        assert(av.pos_z == cell_fx32(3) + (f + 1) * 0x1000 && av.acmd_base == 0x0C && !hop);
    }
    at(8, 4, 1);
    for (int f = 0; f < 16; f++) {
        move(8, 7, 0x0D, 0, 0x1000);
        assert(av.pos_z == cell_fx32(4) + (f + 1) * 0x2000 && av.acmd_base == 0x10);
        assert(f == 7 ? hop == 0xC000 : f == 15 ? hop == 0 : hop > 0);
    }
    at(8, 6, 1);

    /* A teleport on the same map hides it. */
    px = 2; fx = cell_fx32(2); update(); assert(!live);
    return 0;
}
"""


PACK_HARNESS = r"""
#include "ow_sprites.c"
#include <assert.h>

static int following;
int bw_follow_on(void) { return following; }
u32 bw_mod_count(void) { return 2; }
const char *bw_mod_root_at(u32 id) { return id ? "second" : "first"; }
int bw_mod_table_path(char *out, size_t size, const char *root, const char *name)
{
    return snprintf(out, size, "%s/eidos/tables/%s", root, name) >= (int)size ? -1 : 0;
}
int bw_data_path(char *out, size_t size, const char *path)
{
    snprintf(out, size, "generated/%s", path);
    return 0;
}

int main(void)
{
    have_followers = 1;
    assert(bw_ow_follower(0, 0));
    following = 1;
    assert(!bw_ow_follower(0, 0));
    read_lines();
    assert(g_nlines == 4);
    assert(!g_lines[1].hgss && g_lines[1].species == 494);
    for (unsigned i = 0; i < g_nlines; i++) {
        const Line *line = &g_lines[i];
        if (i == 1) continue;
        assert(line->hgss);
        FILE *pack = open_follower_pack(line);
        BwPng png;
        assert(pack && hgss_follower(pack, line, &png));
        assert(png.width == 96 && png.height == 128);
        assert(png.palette[1][0] == (i+1)*8);
        free(png.index);
        fclose(pack);
    }
    return 0;
}
"""


class Follower(unittest.TestCase):
    def test_mod_packs(self):
        with tempfile.TemporaryDirectory() as work:
            folder = pathlib.Path(work)
            for mod in ("first", "second"):
                (folder / mod / "eidos/tables").mkdir(parents=True)
            (folder / "first/eidos/tables/overworld.txt").write_text(
                "0x3801 = local.bin like 180 follower 1 normal hgss\n"
                "0x39EE = sheet.png like 180 follower 494 normal\n"
                "0x3802 = ../other.bin like 180 follower 2 normal hgss\n"
                "0x3803 = local.bin like 180 follower 3 normal unknown\n")
            (folder / "second/eidos/tables/overworld.txt").write_text(
                "0x3C01 = local.bin like 180 follower 1 shiny hgss\n"
                "0x3804 = old.followers like 180 follower 1 normal\n")
            # Pack the same species with distinct normal and shiny palettes in
            # two mods. The legacy archive lives only in the generated layer.
            (folder / "generated").mkdir()
            for path, normal, shiny in (("first/local.bin", 1, 0), ("second/local.bin", 0, 3),
                                        ("generated/old.followers", 4, 0)):
                data = bytearray(8 + 4160)
                struct.pack_into("<II", data, 0, 8, len(data))
                struct.pack_into("<H", data, 8 + 4096 + 2, normal)
                struct.pack_into("<H", data, 8 + 4096 + 34, shiny)
                (folder / path).write_bytes(data)
            (folder / "test.c").write_text(PACK_HARNESS)
            strip = "-Wl,-dead_strip" if sys.platform == "darwin" else "-Wl,--gc-sections"
            subprocess.run(["cc", "-std=c11", "-ffunction-sections", "-fdata-sections", strip,
                            "-I", SDK, "test.c", "-o", "test"], cwd=folder, check=True)
            subprocess.run([folder / "test"], cwd=folder, check=True)

    def test_place_and_pace(self):
        source = (SDK / "follower.inc").read_text()
        body = "\n".join(l for l in source.splitlines() if not l.startswith('#include "'))
        with tempfile.TemporaryDirectory() as folder:
            folder = pathlib.Path(folder)
            (folder / "follower_body.inc").write_text(body)
            (folder / "t.c").write_text(HARNESS)
            subprocess.run(["cc", "-std=gnu11", "-Werror=implicit-function-declaration",
                            str(folder / "t.c"), "-o", str(folder / "t")], check=True)
            subprocess.run([str(folder / "t")], check=True)


if __name__ == "__main__":
    unittest.main()
