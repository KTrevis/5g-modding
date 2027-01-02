/* Exercise the orbit hook without a ROM. The camera follows a copy of the
 * player's position, not the position pointer owned by the actor. */
#include <stdio.h>
#include <string.h>
#include "../stubs/ov/patch_ov021_field_camera.c"

const short FX_SinCosTable_[8192] = {
    [1] = 4096, [2048] = 4096, [4097] = -4096, [6144] = -4096,
};
static unsigned keys;
unsigned KEY_GetCont(void) { return keys; }

static int settings[4], applied_pitch, applied_yaw, applied_distance;
int bw_mod_table_overlay(const char *name, int key, int fallback)
{
    return !strcmp(name, "field_camera") && key > 0 && key < 4 && settings[key]
        ? settings[key] : fallback;
}

static int custom_door;
int bw_mod_table_export(const char *name, int key, int *out)
{
    if (!custom_door || strcmp(name, "door_travel")) return 0;
    if (custom_door == -2) {
        *out = key >= 640 ? 0 : key <= 256 ? 1536 : (640 - key) * 4;
        return 1;
    }
    if (key != 384) return 0;
    *out = custom_door;
    return 1;
}

static OrbitCamera camera;
static int player, spectator;
static int trace[3], position[3];
static StairConnect connection;

void *FIELDMAP_GetGameSystem(void *map) { return map; }
void *GAMESYSTEM_GetGameData(void *system) { return system; }
void *GAME_DATA_GetEventData(void *data) { return data; }
static unsigned facing = 3;
unsigned FLDMMDL_GetDirDisp(void *actor) { (void)actor; return facing; }
void FLDMMDL_GetPos(void *actor, int *out) { (void)actor; memcpy(out, position, sizeof(position)); }
const StairConnect *EVENTDATA_SYSTEM_GetConnectData(void *events, unsigned i)
{
    (void)events;
    return i ? NULL : &connection;
}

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
void eidos_lua_camera_target(struct FieldCamera *c, int *target) { (void)c; (void)target; }
void FIELD_CAMERA_SolveTargetMode(struct FieldCamera *c) { (void)c; }
void FIELD_CAMERA_ApplyToG3d(struct FieldCamera *c) {
    OrbitCamera *view = (OrbitCamera *)c;
    applied_pitch = view->pitch;
    applied_yaw = view->yaw;
    applied_distance = view->distance;
}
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
    CHECK(eidos_orbit_facing(&player) == -1);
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
            CHECK(eidos_orbit_facing(&player) == (sign > 0 ? 3 : 2));
            CHECK(eidos_orbit_facing(&spectator) == -1);
            /* Strictly monotone angular progress and <0.01% radial error. */
            CHECK(sign * ((long long)x * last_z - (long long)z * last_x) > 0);
            CHECK(squared(x, z) > radius2 - radius2 / 10000);
            CHECK(squared(x, z) < radius2 + radius2 / 10000);
        }
        CHECK(++steps < 220);
    } while (trace[0] != x0 || trace[2] != z0);
    for (int i = 0; i < 8; ++i)
        FIELD_CAMERA_UpdateTargetMode(c, 0);
    CHECK(eidos_orbit_facing(&player) == -1);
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

static int flight_visibility(void)
{
    enum { steps = 72, directory = 5 + steps * (7*14 + 3) };
    unsigned block[directory + 8] = {0x34257, 20, sizeof block};
    unsigned *tread[steps], *cursor = block + 5;
    for (int i = 0; i < steps; i++) {
        tread[i] = cursor;
        *cursor++ = 0x00402941;
        *cursor++ = 0x001f8081;
        *cursor++ = 1;
        for (int j = 0; j < (i%2 ? 12 : 16); j++, cursor += 7) {
            cursor[0] = 0x23222322;
            cursor[2] = cursor[5] = 0x0800d604;
            cursor[3] = cursor[6] = 0x0800fc08;
        }
    }
    const unsigned record[] = {20, steps, 1, 104*4096, 216*4096, 1, 1, 0x324c4548};
    memcpy(block + directory, record, sizeof record);
    eidos_slide_doors((unsigned char *)block, sizeof block, 88*4096, 216*4096);
    CHECK(tread[0][5] == 0x0800d604 && tread[1][5] == 0x9000d604);
    eidos_slide_doors((unsigned char *)block, sizeof block, 96*4096, 216*4096);
    CHECK(tread[1][5] == 0x0800d604 && tread[62][1] == 0x00108081);
    CHECK(tread[68][5] == 0x9000d604);
    eidos_slide_doors((unsigned char *)block, sizeof block, 104*4096, 216*4096);
    CHECK(tread[71][5] == 0x0800d604 && tread[62][1] == 0x001f8081);
    eidos_slide_doors((unsigned char *)block, sizeof block, 200*4096, 215*4096);
    CHECK(tread[24][1] == 0x001f8081 && tread[30][1] == 0x00108081);
    CHECK(tread[36][5] == 0x9000d604);
    block[directory + 1] = steps + 2;
    eidos_slide_doors((unsigned char *)block, sizeof block, 104*4096, 216*4096);
    CHECK(tread[36][5] == 0x9000d604);
    return 0;
}

static int spiral(void)
{
    memset(&camera, 0, sizeof camera);
    camera.areaCount = camera.areasEnabled = 1;
    camera.areas[0].kind = 0x4c525053;
    camera.areas[0].x = 104 * 4096;
    camera.areas[0].reserved[0] = 360 * 4096;
    camera.areas[0].z = camera.areas[0].reserved[1] = 216 * 4096;
    camera.trace = trace;
    camera.pitch = 9688;
    camera.distance = 237 * 4096;
    connection = (StairConnect){ .type = 2, .width = 1, .dir = 3,
        .tag = 0x53, .x = 104, .z = 216 };
    for (int i = 0; i <= 256; ++i) {
        int frame = i <= 128 ? i : 256 - i;
        int x = position[0] = 88*4096 + frame*512;
        int y = position[1] = 0;
        int z = position[2] = 216*4096;
        if (!frame) {
            keys = 2;
            CHECK(eidos_stair_walk(&player, 3) == 128);
            keys = 0;
            CHECK(eidos_stair_walk(&player, 3) == 256);
        }
        memcpy(trace, position, sizeof trace);
        eidos_stair_draw(&player, &x, &y, &z);
        FIELD_CAMERA_UpdateTargetMode((struct FieldCamera *)&camera, 0);
        CHECK(x == camera.target[0] && y == camera.target[1] && z == camera.target[2]);
        CHECK(!camera.yaw && camera.pitch == 9688 && camera.distance == 237 * 4096);
        CHECK(y == 10 * frame * 512);
        if (frame == 1) CHECK((short)applied_yaw < 0 && (short)applied_yaw > -128);
        if (frame > 0) {
            facing = 3;
            CHECK(eidos_orbit_facing(&player) == (frame < 43 ? 0 : 2));
            facing = 2;
            CHECK(eidos_orbit_facing(&player) == (frame < 43 ? 1 : 3));
            facing = 3;
        }
        if (frame == 128) {
            CHECK(applied_yaw == 49152);
            CHECK(applied_pitch == 7068 && applied_distance == 236 * 4096);
            CHECK(x == 7*TILE && z == 216*4096);
            CHECK(eidos_orbit_facing(&player) == 2);
            CHECK(eidos_orbit_facing(&spectator) == -1);
        }
        if (!frame) CHECK(!applied_yaw && x == position[0] && z == position[2]);
    }
    // Check both side approaches and the south landing independently
    // of the camera's wrapped 16-bit yaw.
    for (int side = -1; side <= 1; ++side) {
        camera.areas[0].x = (side < 0 ? 104 : side ? 360 : 200) * 4096;
        trace[2] = camera.areas[0].z = (side ? 216 : 296) * 4096;
        int previous = 0;
        for (int frame = 1; frame <= 128; frame++) {
            trace[0] = camera.areas[0].x - TILE + frame * 512;
            Flight f = flight_at(&camera, trace);
            int angle = room_yaw(f) * f.side;
            CHECK(angle > previous && angle - previous < 900);
            previous = angle;
            if (frame == 1 || frame == 128) {
                int back = side && frame == 1;
                facing = 3;
                CHECK(eidos_orbit_facing(&player) == (back ? 0 : side < 0 ? 2 : 3));
                facing = 2;
                CHECK(eidos_orbit_facing(&player) == (back ? 1 : side < 0 ? 3 : 2));
            }
        }
    }
    facing = 3;
    camera.areas[0].kind = STWL;
    for (int i = 0; i <= 22; ++i) {
        int x = position[0] = (88+i*16)*4096;
        int y = position[1] = 0;
        int z = position[2] = 264*4096;
        memcpy(trace, position, sizeof trace);
        eidos_stair_draw(&player, &x, &y, &z);
        FIELD_CAMERA_UpdateTargetMode((struct FieldCamera *)&camera, 0);
        CHECK(x == camera.target[0] && y == camera.target[1] && z == camera.target[2]);
        CHECK(y == 9 * (i*TILE/22));
        if (!i) CHECK(x == 16*TILE && z == 22*TILE);
        if (i == 22) CHECK(x == 10*TILE && z == 16*TILE);
    }
    return 0;
}

static int stairs(void)
{
    CHECK(sizeof(StairConnect) == 20);
    connection = (StairConnect){ .type = 2, .width = 1, .dir = 3, .tag = 0x53, .lateral = -6 };
    position[0] = -65536;
    CHECK(eidos_stair_walk(&player, 3));
    CHECK(!eidos_stair_walk(&player, 2));
    CHECK(!eidos_stair_walk(&spectator, 3));
    for (int i = 0; i <= 16; ++i) {
        int x = 0, y = 0, z = 0;
        position[0] = (i - 16) * 4096;
        eidos_stair_draw(&player, &x, &y, &z);
        CHECK(x == i * 4096);
        CHECK(z == -6 * 4096 * (i < 4 ? i : 4) / 4);
        CHECK(y == (i <= 4 ? 0 : (i - 4) * 8192));
    }
    CHECK(eidos_stair_walk(&player, 2));
    connection.dir = 4;
    connection.tag = 0x54;
    for (int i = 0; i <= 16; ++i) {
        int x = 0, y = 0, z = 0;
        position[0] = (16 - i) * 4096;
        eidos_stair_draw(&player, &x, &y, &z);
        CHECK(x == -i * 4096);
        CHECK(z == -6 * 4096 * (i < 4 ? i : 4) / 4);
        CHECK(y == (i <= 4 ? 0 : (i - 4) * 8192));
    }
    connection.dir = 3;
    connection.lateral = 0;
    for (int i = 0; i <= 16; ++i) {
        int x = 0, y = 0, z = 0;
        position[0] = (i - 16) * 4096;
        eidos_stair_draw(&player, &x, &y, &z);
        CHECK(x == i * 2048 && z == 0);
        CHECK(y == (i * 6144 <= 32768 ? 0 : (32768 - i * 6144) / 2));
    }
    connection.dir = 4;
    connection.tag = 0x53;
    for (int i = 0; i <= 16; ++i) {
        int x = 0, y = 0, z = 0;
        position[0] = (16 - i) * 4096;
        eidos_stair_draw(&player, &x, &y, &z);
        int travel = 65536 - position[0] - x;
        CHECK(travel == i * 6144 && z == 0);
        CHECK(y == (travel <= 32768 ? 0 : (32768 - travel) / 2));
    }
    connection.dir = 1;
    connection.width = 2;
    position[0] = 65536;
    CHECK(eidos_stair_walk(&player, 0));
    position[0] *= 2;
    CHECK(!eidos_stair_walk(&player, 0));
    position[0] = 0;
    connection.posType = 1;
    CHECK(!eidos_stair_walk(&player, 0));
    connection.posType = connection.tag = 0;
    CHECK(!eidos_stair_walk(&player, 0));
    return 0;
}

static int camera_profile(void)
{
    struct FieldCamera *c = (struct FieldCamera *)&camera;
    memset(&camera, 0, sizeof camera);
    camera.trace = trace;
    trace[0] = 8 * 4096;
    trace[2] = 0;
    camera.areaCount = camera.areasEnabled = 1;
    camera.areas[0].kind = 0x54414c50; /* PLAT */
    camera.areas[0].x = 17 * TILE;
    camera.areas[0].z = 12 * TILE;
    trace[2] = 12 * TILE + TILE / 2;
    camera.distance = 237 * 4096;
    camera.pitch = 9688;
    for (int step = -6; step <= 6; step++) {
        trace[0] = (17 + step) * TILE + TILE / 2;
        FIELD_CAMERA_UpdateTargetMode(c, 0);
        CHECK(camera.pitch == 9688 && !camera.yaw && camera.distance == 237 * 4096);
        CHECK(eidos_orbit_keys(&camera, 0x10) == 0x10);
        if (!step) {
            CHECK(applied_pitch == 2950 && applied_yaw == 65536 - 12500);
            CHECK(applied_distance == 155 * 4096);
            CHECK(camera.target[2] == trace[2] - 37 * 4096);
        } else if (step == -6 || step == 6) {
            CHECK(applied_pitch == 9688 && !applied_yaw && camera.target[2] == trace[2]);
        } else {
            CHECK(applied_pitch > 2950 && applied_pitch < 9688);
        }
    }
    memset(camera.areas, 0, sizeof camera.areas);
    trace[0] = 8 * 4096;
    trace[2] = 0;
    camera.areas[0].kind = 0x544c4954;
    camera.pitch = 8000;
    settings[2] = 16;
    FIELD_CAMERA_UpdateTargetMode(c, 0);
    CHECK(applied_pitch == 8000);
    settings[3] = 12000;
    FIELD_CAMERA_UpdateTargetMode(c, 0);
    CHECK(applied_pitch == 10000 && camera.pitch == 8000);
    settings[2] = -1;
    FIELD_CAMERA_UpdateTargetMode(c, 0);
    CHECK(applied_pitch == 8000);
    settings[2] = 16;
    settings[3] = 20000;
    FIELD_CAMERA_UpdateTargetMode(c, 0);
    CHECK(applied_pitch == 8000);
    camera.areas[0].kind = 0x5442524f;
    trace[0] = 20 * 65536;
    for (int i = 0; i <= 1; i++) {
        settings[1] = i * 121;
        CHECK(eidos_orbit_keys(&camera, 0x10) == 0x10);
        FIELD_CAMERA_UpdateTargetMode(c, 0);
        CHECK(!camera.yaw && eidos_orbit_facing(&player) == -1);
    }
    settings[1] = 3;
    eidos_orbit_keys(&camera, 0x10);
    for (int i = 3; i > 0; --i) {
        CHECK(camera.areas[0].reserved[1] == i);
        CHECK(eidos_orbit_facing(&player) == 3);
        FIELD_CAMERA_UpdateTargetMode(c, 0);
    }
    CHECK(eidos_orbit_facing(&player) == -1);
    memset(settings, 0, sizeof settings);
    return 0;
}

static int cut, tracking;
static const struct VecFx32 *loaded;
void eidos_field_camera_cut(void) { cut = 1; }
void FIELD_CAMERA_EnterMode(struct FieldCamera *c, unsigned mode)
{
    tracking = cut && c != NULL && mode == FIELD_CAMERA_MODE_TRACK_TARGET;
}
void FIELD_CAMERA_LoadSetting(struct FieldCamera *c, const struct VecFx32 *target)
{
    if (tracking && c) loaded = target;
}

int main(void)
{
    struct {
        unsigned char pad[CAMERA_BOUND_TARGET];
        const struct VecFx32 *target;
        unsigned char tail[CAMERA_AREAS_ENABLED];
    } field = { .target = (const struct VecFx32 *)position };
    CHECK(FIELD_CAMERA_ReloadSetting((struct FieldCamera *)&field) == 1);
    CHECK(loaded == field.target && ((unsigned char *)&field)[CAMERA_AREAS_ENABLED] == 1);
    custom_door = 511;
    CHECK(door_travel(384) == 511 && door_travel(385) == 0);
    custom_door = -1;
    CHECK(door_travel(384) == 0);
    custom_door = 5000;
    CHECK(door_travel(384) == 0);
    custom_door = 0;
    if (camera_profile() || stairs() || spiral() || flight_visibility())
        return 1;
    custom_door = -2;
    for (int axis = 1; axis <= 2; ++axis)
        if (sliding_panel(axis) || sliding_panel(-axis))
            return 1;
    settings[1] = 8;
    for (int lane = 20; lane <= 23; ++lane)
        if (lap(lane, 1) || lap(lane, -1))
            return 1;
    return 0;
}
