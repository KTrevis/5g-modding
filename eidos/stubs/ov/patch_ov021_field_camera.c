/*
 * patches: src/game/ov021/field_camera.c FIELD_CAMERA_UpdateTargetMode
 * keeps declarations
 *
 * Optional orbit for a pedestrian ring. Kenon stores its focus in an
 * otherwise inert area record (shape zero, neither target nor eye).
 * Keep the normal follow delay, projection and view yaw for field models.
 *
 * symbols:
 *   EVENTDATA_SYSTEM_GetConnectData  0x021625CC  thumb  ov010
 *   FIELDMAP_GetGameSystem  0x02188C80  thumb  ov021
 *   FLDMMDL_GetPos  0x0216D88C  thumb  ov010
 *   GAMESYSTEM_GetGameData  0x020120F4  thumb
 *   GAME_DATA_GetEventData  0x02012844  thumb
 *   FIELD_CAMERA_PullTargetFromTrace  0x0218E284  thumb  ov021
 *   FIELD_CAMERA_SolveTargetMode  0x0218E358  thumb  ov021
 *   FIELD_CAMERA_ApplyToG3d  0x0218E540  thumb  ov021
 *   FIELDMAP_GetCamera  0x02188C58  thumb  ov021
 *   FLDMMDL_GetMmdlSys  0x0216D67C  thumb  ov010
 *   FLDMMDL_SysGetFieldMap  0x0216D534  thumb  ov010
 *   FIELDMAP_GetFieldPlayer  0x02188CB4  thumb  ov021
 *   FIELD_PLAYER_GetMmdl  0x021A3074  thumb  ov021
 *   FX_Atan2Idx  0x0207CFB8  arm
 */

struct FieldCamera;
extern void FIELD_CAMERA_PullTargetFromTrace(struct FieldCamera *);
extern void FIELD_CAMERA_SolveTargetMode(struct FieldCamera *);
extern void FIELD_CAMERA_ApplyToG3d(struct FieldCamera *);
extern unsigned short FX_Atan2Idx(int y, int x);

/* FieldCamera prefix, ov021/field_camera_types.h. Coordinates are 20.12. */
typedef struct {
    unsigned char beforeTrace[0x1c];
    const int *trace;
    unsigned char beforeTarget[0x48 - 0x20];
    int target[3];
    unsigned char beforePitch[0x78 - 0x54];
    unsigned short pitch, yaw;
    int distance;
    unsigned short fov, viewYaw, viewPitch, pad;
    struct { unsigned shape, kind; int x, z, reserved[2]; } areas[4];
    unsigned char areaCount, areasEnabled;
} OrbitCamera;

extern struct FieldCamera *FIELDMAP_GetCamera(void *fieldMap);

extern int bw_mod_table_overlay(const char *, int, int);

static int camera_setting(int key, int limit)
{
    int value = bw_mod_table_overlay("field_camera", key, 0);
    return value > 0 && value <= limit ? value : 0;
}

static int orbit_duration(const OrbitCamera *c)
{
    return c && c->areasEnabled && c->areaCount == 1 && c->areas[0].shape == 0 &&
           c->areas[0].kind == 0x5442524f ? camera_setting(1, 120) : 0; /* ORBT */
}

/* Up approaches the focus. For lateral movement choose the grid step
 * nearest the initial radius, so that holding Right traces a circle.
 * Use sixteenths of a tile rather than 20.12 for squared distances. */
unsigned eidos_orbit_keys(void *map, unsigned keys)
{
    OrbitCamera *c = (OrbitCamera *)FIELDMAP_GetCamera(map);
    unsigned dpad = keys & 0xf0;
    int x, z, ax, az;
    unsigned dir;
    int duration = dpad ? orbit_duration(c) : 0;
    if (!duration || !c->trace)
        return keys;
    x = c->trace[0] / 4096 - c->areas[0].x / 4096;
    z = c->trace[2] / 4096 - c->areas[0].z / 4096;
    ax = x < 0 ? -x : x;
    az = z < 0 ? -z : z;
    if (dpad & 0xc0) {
        dir = ax > az ? (x > 0 ? 0x20 : 0x10) : (z > 0 ? 0x40 : 0x80);
        if (!(dpad & 0x40))
            dir = dir & 0x30 ? dir ^ 0x30 : dir ^ 0xc0;
    } else {
        int sign = (dpad & 0x10) ? 1 : -1;
        int sx = z > 0 ? sign : -sign;
        int sz = x > 0 ? -sign : sign;
        long long radius = (long long)x*x + (long long)z*z;
        long long delta, ex, ez;
        if (radius > 0x7fffffff)
            return keys;
        if (!c->areas[0].reserved[0])
            c->areas[0].reserved[0] = (int)radius;
        c->areas[0].reserved[1] = sign * duration;
        delta = radius - c->areas[0].reserved[0] + 256;
        ex = delta + 32*x*sx;
        ez = delta + 32*z*sz;
        if (ex < 0) ex = -ex;
        if (ez < 0) ez = -ez;
        if (ax < 16 || (az >= 16 && ex < ez))
            dir = sx > 0 ? 0x10 : 0x20;
        else
            dir = sz > 0 ? 0x80 : 0x40;
    }
    return (keys & ~0xf0u) | dir;
}

/* Within a quadrant each grid step advances |x| - |z| monotonically.
 * Preserve that progress and solve for |x| + |z| on the circle. This
 * removes the radial staircase without changing any collision position.
 * Coordinates here are in 1/256 world units. */
static void orbit_project(const OrbitCamera *c, int duration, int *x, int *z)
{
    int radius = c->areas[0].reserved[0];
    int weight = c->areas[0].reserved[1];
    int dx, dz, diff, sum, i;
    if (weight < 0)
        weight = -weight;
    long long square;
    if (radius <= 0 || !c->trace)
        return;
    dx = (c->trace[0] - c->areas[0].x) / 16;
    dz = (c->trace[2] - c->areas[0].z) / 16;
    diff = (dx < 0 ? -dx : dx) - (dz < 0 ? -dz : dz);
    square = 2LL * radius * 65536 - (long long)diff * diff;
    if (square <= 0)
        return;
    sum = (dx < 0 ? -dx : dx) + (dz < 0 ? -dz : dz);
    if (!sum)
        return;
    for (i = 0; i < 3; i++)
        sum = (int)((sum + square / sum) / 2);
    if (weight > duration) weight = duration;
    *x += (int)((long long)weight * ((dx < 0 ? -8LL : 8LL) * (sum + diff) - dx * 16LL) / duration);
    *z += (int)((long long)weight * ((dz < 0 ? -8LL : 8LL) * (sum - diff) - dz * 16LL) / duration);
}

extern void *FLDMMDL_GetMmdlSys(void *);
extern void *FLDMMDL_SysGetFieldMap(void *);
extern void *FIELDMAP_GetFieldPlayer(void *);
extern void *FIELD_PLAYER_GetMmdl(void *);

static OrbitCamera *orbit_player(void *model, int *duration)
{
    void *map = FLDMMDL_SysGetFieldMap(FLDMMDL_GetMmdlSys(model));
    OrbitCamera *c = map ? (OrbitCamera *)FIELDMAP_GetCamera(map) : 0;
    /* The camera traces fieldMap->nowPos, a copy of the model position. */
    *duration = orbit_duration(c);
    void *player = *duration ? FIELDMAP_GetFieldPlayer(map) : 0;
    return player && FIELD_PLAYER_GetMmdl(player) == model ? c : 0;
}

void eidos_orbit_draw(void *model, int *x, int *z)
{
    int duration;
    OrbitCamera *c = orbit_player(model, &duration);
    if (c)
        orbit_project(c, duration, x, z);
}

int eidos_orbit_facing(void *model)
{
    int duration;
    OrbitCamera *c = orbit_player(model, &duration);
    return c ? c->areas[0].reserved[1] : 0;
}

extern void eidos_lua_camera_target(struct FieldCamera *, int *);

/* TILT marks a street behind a tall model. Interpolate
 * outside the box, with no change to yaw or to the stored field preset. */
static void tilt_over_roof(OrbitCamera *c)
{
    if (!c->areasEnabled || c->areaCount != 1 || c->areas[0].shape ||
        c->areas[0].kind != 0x544c4954 || !c->trace)
        return;
    int blend = camera_setting(2, 512); /* sixteenths of a tile */
    int overhead = camera_setting(3, 16384); /* quarter turn at most */
    if (!blend || c->pitch >= overhead) return;
    int distance = 0;
    for (int i = 0; i < 2; ++i) {
        int position = c->trace[i * 2] / 4096;
        int low = (i ? c->areas[0].z : c->areas[0].x) / 4096;
        int high = c->areas[0].reserved[i] / 4096;
        if (low - position > distance) distance = low - position;
        if (position - high > distance) distance = position - high;
    }
    if (distance < blend)
        c->pitch += (overhead - c->pitch) * (blend - distance) / blend;
}

void FIELD_CAMERA_UpdateTargetMode(struct FieldCamera *camera, unsigned int arg)
{
    OrbitCamera *c = (OrbitCamera *)camera;

    FIELD_CAMERA_PullTargetFromTrace(camera);
    if (c->trace) eidos_lua_camera_target(camera, c->target);
    int duration = orbit_duration(c);
    if (duration) {
        int dx, dz;
        if (!(arg & 0x30) || (arg & 0xc0)) {
            /* Ease back onto the actual tile when the lateral key is released. */
            int *weight = &c->areas[0].reserved[1];
            *weight += (*weight < 0) - (*weight > 0);
            if (!*weight || (arg & 0xc0)) {
                c->areas[0].reserved[0] = 0;
                *weight = 0;
            }
        }
        orbit_project(c, duration, &c->target[0], &c->target[2]);
        dx = c->target[0] - c->areas[0].x;
        dz = c->target[2] - c->areas[0].z;
        if (dx || dz)
            c->yaw = FX_Atan2Idx(dx, dz);
    }
    unsigned short pitch = c->pitch;
    tilt_over_roof(c);
    FIELD_CAMERA_SolveTargetMode(camera);
    FIELD_CAMERA_ApplyToG3d(camera);
    c->pitch = pitch;
}

extern int bw_mod_table_export(const char *, int, int *);

/* Distance in 1/256 tiles, aperture in model units. A campaign publishes
 * a sampled curve at load time. Missing samples leave the door closed. */
static int door_travel(int distance)
{
    int travel;
    if (distance > 4096) return 0;
    if (bw_mod_table_export("door_travel", distance, &travel) &&
        travel >= 0 && travel <= 4096)
        return travel;
    return 0;
}

/* Kenon places a SLID directory between the BMD and the collision grid.
 * Entries describe one VTX_16 quad each. Derive the aperture from the
 * player position, so reversing or returning through a warp also works. */
void eidos_slide_doors(unsigned char *buffer, unsigned size, int x, int z)
{
    unsigned *block = (unsigned *)buffer;
    unsigned grid, count, i;
    if (!buffer || size < 28 || block[0] != 0x00034257 || block[1] != 20)
        return;
    grid = block[2];
    if (grid > size || grid < 28 || (grid & 3))
        return;
    grid /= 4;
    if (block[grid - 1] != 0x44494c53) /* SLID */
        return;
    count = block[grid - 2];
    if (count > 8 || count * 6 > grid - 7)
        return;
    for (i = 0; i < count; ++i) {
        const int *leaf = (const int *)&block[grid - 2 - (i + 1) * 6];
        unsigned offset = (unsigned)leaf[0];
        unsigned *quad, axis, k;
        int dx, dz, distance, travel;
        if ((offset & 3) || offset < 20 || offset / 4 + 14 > grid - 2 - count * 6)
            continue;
        quad = &block[offset / 4];
        if (quad[0] != 0x23222322 || quad[7] != 0x23222322)
            continue;
        if (leaf[3] != 1 && leaf[3] != -1 && leaf[3] != 2 && leaf[3] != -2)
            continue;
        axis = leaf[3] == 2 || leaf[3] == -2;
        if ((unsigned)leaf[1] > 32767 || (unsigned)leaf[2] > 32767)
            continue;
        dx = x / 256 - leaf[1] * 256;
        dz = z / 256 - leaf[2] * 256;
        if (dx < 0) dx = -dx;
        if (dz < 0) dz = -dz;
        distance = dx > dz ? dx : dz;
        travel = door_travel(distance);
        if (leaf[3] < 0) travel = -travel;
        for (k = 0; k < 4; ++k) {
            unsigned *v = &quad[2 + axis + (k / 2) * 7 + (k % 2) * 3];
            unsigned closed = (unsigned)leaf[k == 0 || k == 3 ? 4 : 5];
            *v = (*v & 0xffff0000u) | ((closed + (unsigned)travel) & 0xffffu);
        }
    }
}

/* Kenon marks the spare halfword of grid connections only. Rail connections
 * use those bytes for flipMode. See kenon-map/events.rs. */
typedef struct {
    unsigned short zone, exit;
    unsigned char dir, type;
    unsigned short posType;
    short x, y, z;
    unsigned short width, depth;
    signed char lateral;
    unsigned char tag;
} StairConnect;

extern void *FIELDMAP_GetGameSystem(void *);
extern void *GAMESYSTEM_GetGameData(void *);
extern void *GAME_DATA_GetEventData(void *);
extern const StairConnect *EVENTDATA_SYSTEM_GetConnectData(void *, unsigned);
extern void FLDMMDL_GetPos(void *, int *);

/* Measure the native step from the landing towards the warp. On arrival
 * it runs backwards. Keep collision, camera and the saved position intact. */
static int stair_step(void *model, int dir, int *x, int *y, int *z)
{
    void *map = FLDMMDL_SysGetFieldMap(FLDMMDL_GetMmdlSys(model));
    void *player = map ? FIELDMAP_GetFieldPlayer(map) : 0;
    if (!player || FIELD_PLAYER_GetMmdl(player) != model)
        return 0;
    void *system = FIELDMAP_GetGameSystem(map);
    void *data = system ? GAMESYSTEM_GetGameData(system) : 0;
    void *events = data ? GAME_DATA_GetEventData(data) : 0;
    if (!events)
        return 0;
    int pos[3];
    FLDMMDL_GetPos(model, pos);
    const StairConnect *w;
    for (unsigned i = 0; (w = EVENTDATA_SYSTEM_GetConnectData(events, i)); ++i) {
        if (w->posType || w->tag != 0x53 || w->type != 2 || pos[1] != w->y * 4096)
            continue;
        int dx = w->dir == 3 ? 1 : w->dir == 4 ? -1 : 0;
        int dz = w->dir == 1 ? 1 : w->dir == 2 ? -1 : 0;
        int rx = pos[0] - w->x * 4096, rz = pos[2] - w->z * 4096;
        if (dx ? rz != 0 : (!dz || rx < 0 || rx % 65536 || rx / 65536 >= w->width))
            continue;
        int step = 65536 + dx * rx + dz * rz;
        if (dir >= 0) {
            int move = dir == 3 ? dx : dir == 2 ? -dx : dir == 1 ? dz : -dz;
            if ((step == 0 && move == 1) || (step == 65536 && move == -1))
                return 1;
            continue;
        }
        if (step <= 0 || step > 65536)
            continue;
        enum { tile = 65536, lip = tile / 4 };
        if (dx < 0) {
            /* The upper opening ends 3/8 tile before the far wall.
             * Stop at its last tread, keeping the sprite clear of the rim.
             * The first half tile is still level with the upper floor. */
            int travel = step + step / 2;
            *x -= step / 2;
            *z += w->lateral * step / 16;
            if (travel > tile / 2)
                *y -= (travel - tile / 2) / 2;
        } else {
            /* Line up with the lower flight before leaving the landing.
             * On the return trip stay centered until both feet are off it. */
            int align = step;
            if (dx)
                align = step < lip ? 4 * step : tile;
            int rise = step > lip ? step - lip : 0;
            *x += dx * step;
            *z += dz * step + w->lateral * align / 16;
            *y += dx || dz < 0 ? 2 * rise : -rise;
        }
        return 1;
    }
    return 0;
}

int eidos_stair_walk(void *model, unsigned dir)
{
    return stair_step(model, (int)dir, 0, 0, 0);
}

void eidos_stair_draw(void *model, int *x, int *y, int *z)
{
    stair_step(model, -1, x, y, z);
}
