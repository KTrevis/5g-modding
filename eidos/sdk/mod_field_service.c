#ifdef EIDOS_LUA
#include "bw_limits.h"
#include "input.h"
#include "lua/actors.h"
#include "mod_domains.h"
#include "mod_loader.h"
#include "mod_scene.h"
#include "port.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Keep one sheet only for mods that use currents. Cache a missing or
 * malformed sheet until the request changes or the channel is cleared. */
static void flow_texture(BwFieldService *m, const char *root, size_t length)
{
    if (m->flow_bytes == length) return;
    free(m->flow_rgba);
    m->flow_rgba = NULL;
    m->flow_bytes = length;
    if (!length) return;
    char path[1200];
    int n = snprintf(path, sizeof path, "%s/water-current.rgba", root);
    if (n <= 0 || (size_t)n >= sizeof path) return;
    FILE *f = fopen(path, "rb");
    if (!f) return;
    u8 *rgba = malloc(length);
    if (rgba && fread(rgba, 1, length, f) == length && fgetc(f) == EOF && !ferror(f))
        m->flow_rgba = rgba;
    else free(rgba);
    fclose(f);
}

u8 *bw_lua_water_texture(u32 slot)
{
    BwFieldService *m = bw_mod_field_at(slot);
    return m ? m->flow_rgba : NULL;
}

/* Suspend map effects during battles. Expire them on a map change. */
static int field_effect_active(int *zone_plus_one)
{
    if (!*zone_plus_one) return 0;
    int zone = bw_lua_field_zone();
    if (zone < 0) return 0;
    if (*zone_plus_one != zone + 1) *zone_plus_one = 0;
    return *zone_plus_one != 0;
}

int bw_lua_water_current(int start, int out[8])
{
    for (u32 i = start; i < BW_MOD_LOADER_MAX; ++i) {
        BwFieldService *m = bw_mod_field_at(i);
        if (!m || !field_effect_active(&m->flow_zone_plus_one)) continue;
        memcpy(out, m->flow, sizeof m->flow);
        return i + 1;
    }
    return 0;
}

const u8 *bw_lua_radial_light(int out[5])
{
    const u8 *ramp = NULL;
    for (u32 i = 0; i < BW_MOD_LOADER_MAX; ++i) {
        BwFieldService *m = bw_mod_field_at(i);
        if (!m || !field_effect_active(&m->light_zone_plus_one)) continue;
        memcpy(out, m->light, sizeof m->light);
        ramp = m->light_ramp;
    }
    return ramp;
}

/* Any loaded mod turns the entry on (sdk/party_commands.c). */
int bw_lua_move_reminder(void)
{
    for (u32 i = 0; i < BW_MOD_LOADER_MAX; ++i) {
        const BwFieldService *m = bw_mod_field_at(i);
        if (m && m->move_reminder) return 1;
    }
    return 0;
}

int bw_service_field(BwFieldService *m, const char *root, int id, BwLuaRequest *r, char *bytes)
{
    switch (id) {
    case LUA_WATER_CURRENT: {
        int zone = bw_lua_field_zone();
        if (zone < 0 || (u64)r->args[0] >= 32 || (u64)r->args[1] >= 32 ||
            (u64)r->args[2] > 32 || (u64)r->args[3] >= (1u << 20)) return 0;
        int x = r->args[0], z = r->args[1], w = r->args[2], h = r->args[3] & 63;
        if (x + w > 32 || z + h > 32) return 0;
        unsigned config = r->args[3];
        int period = (config >> 8) & 255, sw = (config >> 16) & 3, sh = config >> 18;
        if (!period) return 0;
        int flow[] = { x, z, w, h, (config >> 6) & 3, period, sw, sh };
        flow_texture(m, root, w && h ? (8u << sw) * (8u << sh) * 4 : 0);
        if (!m->flow_rgba) { flow[6] = 2; flow[7] = 1; }
        memcpy(m->flow, flow, sizeof flow);
        m->flow_zone_plus_one = w && h ? zone + 1 : 0;
        r->result = 1;
        return 1;
    }
    case LUA_RADIAL_LIGHT: {
        int zone = bw_lua_field_zone();
        if (zone < 0 || (u64)r->args[1] > 255 || (u64)r->args[2] > 255 ||
            (u64)r->args[3] > 0xffffff || (r->args[2] && r->args[1] >= r->args[2])) return 0;
        if (r->args[0] != (r->args[2] ? sizeof m->light_ramp : 0)) return 0;
        if (r->args[2]) {
            if (!bytes) return 0;
            memcpy(m->light_ramp, bytes, sizeof m->light_ramp);
        }
        for (int j = 0; j < 3; j++) m->light[j] = r->args[j+1];
        m->light[3] = r->position[0];
        m->light[4] = r->position[1];
        m->light_zone_plus_one = r->args[2] ? zone + 1 : 0;
        r->result = 1;
        return 1;
    }
    case LUA_FIELD_MOVE_CUTIN:
        if ((u64)r->args[0] >= 6) return 0;
        r->result = bw_lua_field_move_cutin((u32)r->args[0]);
        return 1;
    case LUA_FIELD_READY:
        r->result = bw_lua_field_ready();
        return 1;
    case LUA_HOLD_DPAD:
        if (r->args[1]) bw_input_spin_player();
        if (r->args[0]) bw_input_guide_dpad(r->args[0] - 1);
        else bw_input_hold_dpad();
        return 1;
    case LUA_TELEPORT:
    case LUA_WARP:
        if ((u64)r->args[0] >= 65535) return 0;
        if (id == LUA_TELEPORT) {
            r->result = bw_lua_warp((u16)r->args[0], NULL, 1, 0);
        } else {
            if ((u64)r->args[1] > 3 || (u64)r->args[2] > 1 ||
                r->position[0] < 0 || r->position[2] < 0) return 0;
            r->result = bw_lua_warp((u16)r->args[0], r->position, (u16)r->args[1], (int)r->args[2]);
        }
        return 1;
    default: return 0;
    }
}

extern struct GameEvent *ov020_EVENT_MAPCHANGE_CreateWarpEventPlain(
    struct GameSystem *, struct FieldMap *, u16, const s32 *, short) __attribute__((weak));
extern int ZONEDATA_IsRailMap(u32 zone) __attribute__((weak));
/* A grid cell belongs to a 32x32 chunk. Mode 1 matrices also identify
 * which zone owns each chunk. Reject holes and cross-zone coordinates
 * before the map loader can read a non-existent cell. */
static int warp_cell(u16 matrix, u16 zone, u16 x, u16 z)
{
    BwArcFile arc;
    if (bw_arc_open(&arc, "a/0/0/9") != 0) return 0;
    long size = bw_arc_member_size(&arc, matrix);
    u8 *bytes = size >= 12 && size <= 8 + 8 * 1024 * 1024 ? malloc((size_t)size) : NULL;
    int valid = bytes && bw_arc_read_member(&arc, matrix, bytes, (u32)size) == size;
    bw_arc_close(&arc);
    if (valid) {
        u16 header[4];
        memcpy(header, bytes, sizeof header);
        u32 width = header[2], height = header[3], cells = width * height;
        u32 index = (z / 32u) * width + x / 32u;
        valid = x / 32u < width && z / 32u < height &&
                cells <= ((u32)size - 8) / (header[0] == 1 ? 8u : 4u);
        if (valid) {
            u32 chunk;
            memcpy(&chunk, bytes + 8 + 4 * index, sizeof chunk);
            valid = chunk != 0xffffffffu;
            if (header[0] == 1) {
                u32 owner;
                memcpy(&owner, bytes + 8 + 4 * (cells + index), sizeof owner);
                valid = valid && owner == zone;
            }
        }
    }
    free(bytes);
    return valid;
}

int bw_lua_warp(u16 zone, const s16 *position, u16 dir, int use_height)
{
    struct GameSystem *gs = position ? bw_scene_field() : bw_mod_state_quiet_field();
    if (!gs || !bw_scene_can_warp() || !GAMESYSTEM_GetFieldMap ||
        !GAMESYSTEM_SetEvent || !ov020_EVENT_MAPCHANGE_CreateWarpEventPlain || !ZONEDATA_IsRailMap)
        return 0;

    /* Validate against the merged archive before calling native zone accessors.
     * Kenon fills unassigned records with FF. 427 is the game's cache sentinel. */
    BwArcFile arc;
    if (zone == 427 || bw_arc_open(&arc, "a/0/1/2") != 0) return -1;
    long size = bw_arc_member_size(&arc, 0);
    enum { HEADER = 48 };
    u8 *rows = size > 0 && size <= 65536 * HEADER && size % HEADER == 0 &&
               zone < size / HEADER ? malloc((size_t)size) : NULL;
    int valid = rows && bw_arc_read_member(&arc, 0, rows, (u32)size) == size;
    bw_arc_close(&arc);
    s32 pos[3];
    if (valid) {
        const u8 *row = rows + zone * HEADER;
        memcpy(pos, row + 36, sizeof pos);
        valid = row[4] != 255 || row[5] != 255;
        if (valid && position) {
            pos[0] = position[0];
            pos[2] = position[2];
            if (use_height) pos[1] = position[1];
            valid = dir <= 3 && pos[0] >= 0 && pos[2] >= 0 &&
                    warp_cell((u16)(row[4] | row[5] << 8), zone, (u16)pos[0], (u16)pos[2]);
        }
    }
    free(rows);
    if (!valid || ZONEDATA_IsRailMap(zone)) return -1;
    /* Matrix cells to 20.12 map units, centered on X and Z. */
    for (int i = 0; i < 3; i++) {
        if (pos[i] < (i == 1 ? -32768 : 0) || pos[i] > 32767) return -1;
        pos[i] = pos[i] * 65536 + (i == 1 ? 0 : 32768);
    }
    struct GameEvent *event = ov020_EVENT_MAPCHANGE_CreateWarpEventPlain(
        gs, GAMESYSTEM_GetFieldMap(gs), zone, pos, (short)dir);
    if (!event) return 0;
    GAMESYSTEM_SetEvent(gs, event);
    bw_lua_props_forget();
    return 1;
}
#endif
