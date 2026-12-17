/* Exercise the orbit hook without a ROM. The camera follows a copy of the
 * player's position, not the position pointer owned by the actor. */
#include <stdio.h>
#include <string.h>
#include "../stubs/ov/patch_ov021_field_camera.c"

static OrbitCamera camera;
static int player, spectator;
static int trace[3];

struct FieldCamera *FIELDMAP_GetCamera(void *map) { return (struct FieldCamera *)map; }
void *FLDMMDL_GetMmdlSys(void *actor) { (void)actor; return &camera; }
void *FLDMMDL_SysGetFieldMap(void *sys) { return sys; }
void *FIELDMAP_GetFieldPlayer(void *map) { (void)map; return &player; }
void *FIELD_PLAYER_GetMmdl(void *p) { return p; }
void FIELD_CAMERA_PullTargetFromTrace(struct FieldCamera *c)
{
    (void)c;
    memcpy(camera.target, trace, sizeof(trace));
}
void FIELD_CAMERA_SolveTargetMode(struct FieldCamera *c) { (void)c; }
void FIELD_CAMERA_ApplyToG3d(struct FieldCamera *c) { (void)c; }
unsigned short FX_Atan2Idx(int x, int z) { (void)x; (void)z; return 0; }

#define CHECK(expr) do { if (!(expr)) { fprintf(stderr, "line %d: %s\n", __LINE__, #expr); return 1; } } while (0)

static long long squared(int x, int z)
{
    return (long long)x * x + (long long)z * z;
}

static int lap(int lane, int sign)
{
    int x0 = 32768, z0 = lane * 65536 + 32768;
    int x = x0, z = z0, steps = 0;
    unsigned key = sign > 0 ? 0x10 : 0x20;
    long long radius2 = squared(x, z);
    struct FieldCamera *c = (struct FieldCamera *)&camera;
    memset(&camera, 0, sizeof(camera));
    camera.trace = trace;
    trace[0] = x;
    trace[2] = z;
    camera.areaCount = camera.areasEnabled = 1;
    CHECK(eidos_orbit_keys(&camera, key) == key);
    CHECK(eidos_orbit_facing(&player) == 0);
    camera.areas[0].kind = 0x5442524f;
    do {
        unsigned dir = eidos_orbit_keys(&camera, key);
        for (int i = 0; i < 8; ++i) {
            int last_x = x, last_z = z;
            trace[0] += 8192 * ((dir == 16) - (dir == 32));
            trace[2] += 8192 * ((dir == 128) - (dir == 64));
            FIELD_CAMERA_UpdateTargetMode(c, key);
            x = trace[0];
            z = trace[2];
            eidos_orbit_draw(&player, &x, &z);
            CHECK(x == camera.target[0] && z == camera.target[2]);
            CHECK(eidos_orbit_facing(&player) * sign > 0);
            CHECK(eidos_orbit_facing(&spectator) == 0);
            /* Strictly monotone angular progress and <0.01% radial error. */
            CHECK(sign * ((long long)x * last_z - (long long)z * last_x) > 0);
            CHECK(squared(x, z) > radius2 - radius2 / 10000);
            CHECK(squared(x, z) < radius2 + radius2 / 10000);
        }
        CHECK(++steps < 220);
    } while (trace[0] != x0 || trace[2] != z0);
    for (int i = 0; i < 8; ++i)
        FIELD_CAMERA_UpdateTargetMode(c, 0);
    CHECK(eidos_orbit_facing(&player) == 0);
    CHECK(camera.target[0] == x0 && camera.target[2] == z0);
    return 0;
}

/* Minimal WB block with one panel, a direction and two closed endpoints. */
static int sliding_panel(int direction)
{
    unsigned block[28] = {0x00034257, 20, sizeof(block)};
    unsigned *quad = block + 5;
    unsigned *leaf = block + 20;
    unsigned axis = direction == 2 || direction == -2;
    int sign = direction < 0 ? -1 : 1;
    quad[0] = quad[7] = 0x23222322;
    leaf[0] = 20;
    leaf[1] = 32;
    leaf[2] = 48;
    leaf[3] = (unsigned)direction;
    leaf[4] = 2000;
    leaf[5] = 3536;
    block[26] = 1;
    block[27] = 0x44494c53;
    /* Move towards the door and back. No offset accumulates. */
    for (int i = -10; i <= 10; ++i) {
        int distance = i < 0 ? -i : i;
        int travel = distance >= 10 ? 0 : distance <= 4 ? 1536 : (10 - distance) * 256;
        int x = 32 * 65536 + (axis ? distance * 16384 : 0);
        int z = 48 * 65536 + (axis ? 0 : distance * 16384);
        eidos_slide_doors((unsigned char *)block, sizeof(block), x, z);
        CHECK(quad[2 + axis] == (unsigned)(2000 + sign * travel));
        CHECK(quad[5 + axis] == (unsigned)(3536 + sign * travel));
        CHECK(quad[9 + axis] == quad[5 + axis]);
        CHECK(quad[12 + axis] == quad[2 + axis]);
    }
    block[27] = 0;
    eidos_slide_doors((unsigned char *)block, sizeof(block), 32 * 65536, 48 * 65536);
    CHECK(quad[2 + axis] == 2000);
    return 0;
}

int main(void)
{
    for (int axis = 1; axis <= 2; ++axis)
        if (sliding_panel(axis) || sliding_panel(-axis))
            return 1;
    for (int lane = 20; lane <= 23; ++lane)
        if (lap(lane, 1) || lap(lane, -1))
            return 1;
    return 0;
}
