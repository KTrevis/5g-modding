/* Mod-defined start location and optional field-camera opening. */
#include "port.h"
#include <stdio.h>
#include <stdlib.h>

typedef struct { int x, y, z; } Position;
/* arm9/zonedata_types.h. Only direct, non-rail locations are filmed. */
typedef struct {
    u32 type;
    u16 zone;
    short exit, direction;
    u16 offset;
    u32 pos_type;
    Position pos;
} Location;

extern void __real_ZONEDATA_SetGameStartLocation(Location *);
extern void ZONEDATA_SetZoneStartLocation(Location *, int);

static int valid_zone(unsigned zone)
{
    BwArcFile arc;
    if (zone >= 65535 || bw_arc_open(&arc, "a/0/1/2") != 0)
        return 0;
    long size = bw_arc_member_size(&arc, 0);
    u8 *rows = size > 0 && size <= 65536 * 48 ? malloc((size_t)size) : NULL;
    int valid = rows && size % 48 == 0 && zone < (unsigned)size / 48 &&
                bw_arc_read_member(&arc, 0, rows, (u32)size) == size &&
                (rows[zone * 48 + 4] != 255 || rows[zone * 48 + 5] != 255);
    free(rows);
    bw_arc_close(&arc);
    return valid;
}

static FILE *open_mod_file(const char *name)
{
    char path[1024];
    return bw_data_path(path, sizeof path, name) == 0 ? fopen(path, "rb") : NULL;
}

static int start_zone(void)
{
    FILE *f = open_mod_file("new-game.txt");
    if (!f)
        return -1;
    unsigned zone;
    char extra;
    int valid = fscanf(f, "%5u %c", &zone, &extra) == 1;
    fclose(f);
    if (valid && valid_zone(zone))
        return (int)zone;
    fprintf(stderr, "eidos: invalid new-game.txt, using the original start\n");
    return -1;
}

void __wrap_ZONEDATA_SetGameStartLocation(Location *loc)
{
    int zone = start_zone();
    if (zone < 0) {
        __real_ZONEDATA_SetGameStartLocation(loc);
        return;
    }
    fprintf(stderr, "eidos: new-game.txt: starting in zone %d\n", zone);
    ZONEDATA_SetZoneStartLocation(loc, zone);
    /* Kenon stores tile indices in the zone header. Match the tile centres
     * used by its warp events so walking onto a stair triggers the exit. */
    if (!loc->pos_type) {
        loc->pos.x += 8 * 4096;
        loc->pos.z += 8 * 4096;
    }
}

#ifdef EIDOS_NEW_GAME_FLYOVER
#include "new_game_camera.h"

typedef struct GameEvent Event;
typedef int (*Step)(Event *, int *, void *);
extern Event *__real_ov020_EVENT_MAPCHANGE_CreateByMode(void *, void *);
extern Event *GAME_EVENT_Create(void *, Event *, Step, unsigned);
extern void *GAME_EVENT_GetWork(Event *);
extern int *GAME_EVENT_GetSeq(Event *);
extern void GAME_EVENT_CallEvent(Event *, Event *);
extern void GAME_EVENT_ChangeEvent(Event *, Event *);
extern int ov020_EVENT_MAPCHANGE_FirstStartEvent(Event *, int *, void *);
extern Event *ov020_EVENT_MAPCHANGE_CreateNewGameStartEvent(void *);
extern int ov020_EVENT_MAPCHANGE_NewGameStartEvent(Event *, int *, void *);
extern void ov020_EVENT_MAPCHANGE_UpdateFieldStateForZone(void *, u16);
extern void ov020_EVENT_MAPCHANGE_ApplyLocation(void *, Location *);
extern void *GAMESYSTEM_GetFieldMap(void *);
extern Event *FIELD_STATUS_CreateFieldCloseNoSoundWaitEvent(void *, void *);
extern Event *ov021_EVENT_FIELDMAP_CONTROL_StartFadeIn(void *, void *, int, int, int, u8, u8);
extern Event *ov021_EVENT_FIELDMAP_CONTROL_StartFadeOut(void *, void *, int, int);
extern void *ov021_FIELDMAP_GetCamera(void *);
extern void *ov021_FIELDMAP_GetFieldPlayer(void *);
extern void *ov021_FIELD_PLAYER_GetMmdl(void *);
extern void ov010_FLDMMDL_SetStatusBitVanish(void *, int);
extern void ov021_FIELD_CAMERA_StopTargetTrace(void *);
extern void ov021_FIELD_CAMERA_SetTarget(void *, const Position *);
extern unsigned ov021_FIELD_CAMERA_GetDistance(void *);
extern void ov021_FIELD_CAMERA_SetDistance(void *, unsigned);
extern u16 ov021_FIELD_CAMERA_GetYaw(void *);
extern void ov021_FIELD_CAMERA_SetYaw(void *, unsigned);
extern u16 ov021_FIELD_CAMERA_GetPitch(void *);
extern void ov021_FIELD_CAMERA_SetPitch(void *, u16);

/* Prefixes from ov020/event_mapchange.c. The normal start event keeps
 * the destination while its first three steps open a temporary field. */
typedef struct { void *system, *data; Location location; } Start;
typedef struct {
    void *system, *init;
    Event *destination;
    Start exterior;
    int path[6];
    unsigned frame;
    unsigned distance, yaw, pitch;
} Flyover;

static CameraTrack track;

/* The game system while the flyover shows its temporary field, else NULL.
 * The flyover is a field event, so the field never counts as quiet. Mod
 * actors use this to appear in the shots (sdk/lua/actors.inc). */
static void *filmed;

void *eidos_flyover_field(void)
{
    return filmed;
}

/* A zone of a region with the season cycle off (sdk/mod_regions.c). */
extern int bw_region_seasonless(int zone);

/* The opening's first two steps: the game's own setup, then its season card,
 * which a new game starting in a seasonless region leaves out. */
static int opening(Event *event, int *seq, void *work)
{
    int zone = start_zone();
    if (*seq == 1 && zone >= 0 && bw_region_seasonless(zone)) {
        *seq = 2; /* the flyover takes over from here, so run no further step */
        return 0;
    }
    return ov020_EVENT_MAPCHANGE_FirstStartEvent(event, seq, work);
}

typedef struct { void *system, *init; } Opening; /* FirstStartWork */

/* The game's own opening, without the season card where there is none. */
static Event *create_opening(void *system, void *init)
{
    int zone = *(int *)init == 0 ? start_zone() : -1;
    if (zone < 0 || !bw_region_seasonless(zone))
        return __real_ov020_EVENT_MAPCHANGE_CreateByMode(system, init);
    Event *event = GAME_EVENT_Create(system, NULL, opening, sizeof(Opening));
    Opening *w = GAME_EVENT_GetWork(event);
    w->system = system;
    w->init = init;
    return event;
}

static int load_camera_track(void)
{
    FILE *f = open_mod_file("new-game-camera.txt");
    if (!f)
        return 0;
    int valid = read_camera_track(f, &track);
    fclose(f);
    if (!valid)
        fprintf(stderr, "eidos: invalid new-game-camera.txt, skipping the flyover\n");
    return valid;
}

static void move_camera(Flyover *w, void *camera)
{
    const CameraSample *sample = &track.samples[w->frame];
    Position pos = w->exterior.location.pos;
    pos.x = coordinate(pos.x, w->path, sample);
    pos.z = coordinate(pos.z, w->path + 1, sample);
    ov021_FIELD_CAMERA_SetTarget(camera, &pos);
    ov021_FIELD_CAMERA_SetDistance(camera, (unsigned)(w->distance * sample->zoom));
    ov021_FIELD_CAMERA_SetYaw(camera, camera_yaw(w->yaw, sample));
    ov021_FIELD_CAMERA_SetPitch(camera, camera_pitch(w->pitch, sample));
}

static int flyover(Event *event, int *seq, void *work)
{
    Flyover *w = work;
    void *system = w->system;
    if (*seq < 2) { /* The original season setup and card. */
        int result = opening(event, seq, work);
        if (*seq < 2 || result)
            return result;
    }
    if (*seq == 2) {
        w->destination = ov020_EVENT_MAPCHANGE_CreateNewGameStartEvent(system);
        w->exterior.data = ((Start *)GAME_EVENT_GetWork(w->destination))->data;
    }
    if (*seq < 5) {
        int step = *seq - 2;
        ov020_EVENT_MAPCHANGE_NewGameStartEvent(event, &step, &w->exterior);
        *seq = step + 2;
        return 0;
    }
    void *map = GAMESYSTEM_GetFieldMap(system);
    switch (*seq) {
    case 5: {
        void *camera = ov021_FIELDMAP_GetCamera(map);
        if (track.hide_player) {
            void *player = ov021_FIELDMAP_GetFieldPlayer(map);
            ov010_FLDMMDL_SetStatusBitVanish(ov021_FIELD_PLAYER_GetMmdl(player), 1);
        }
        ov021_FIELD_CAMERA_StopTargetTrace(camera);
        w->distance = ov021_FIELD_CAMERA_GetDistance(camera);
        w->yaw = ov021_FIELD_CAMERA_GetYaw(camera);
        w->pitch = ov021_FIELD_CAMERA_GetPitch(camera);
        w->frame = 0;
        filmed = system;
        move_camera(w, camera);
        GAME_EVENT_CallEvent(event, ov021_EVENT_FIELDMAP_CONTROL_StartFadeIn(system, map, track.fade_in, 0, 1, 0, 0));
        break;
    }
    case 6:
        ++w->frame;
        move_camera(w, ov021_FIELDMAP_GetCamera(map));
        if (w->frame + 1 < track.count)
            return 0;
        GAME_EVENT_CallEvent(event, ov021_EVENT_FIELDMAP_CONTROL_StartFadeOut(system, map, track.fade_out, 0));
        break;
    case 7:
        filmed = NULL;
        /* The player model survives field changes. Restore it after the fade-out. */
        if (track.hide_player)
            ov010_FLDMMDL_SetStatusBitVanish(
                ov021_FIELD_PLAYER_GetMmdl(ov021_FIELDMAP_GetFieldPlayer(map)), 0);
        GAME_EVENT_CallEvent(event, FIELD_STATUS_CreateFieldCloseNoSoundWaitEvent(system, map));
        break;
    case 8: {
        Start *start = GAME_EVENT_GetWork(w->destination);
        ov020_EVENT_MAPCHANGE_UpdateFieldStateForZone(system, start->location.zone);
        ov020_EVENT_MAPCHANGE_ApplyLocation(system, &start->location);
        /* Step zero already ran the save initialization script. */
        *GAME_EVENT_GetSeq(w->destination) = 1;
        GAME_EVENT_ChangeEvent(event, w->destination);
        return 0;
    }
    }
    ++*seq;
    return 0;
}

Event *__wrap_ov020_EVENT_MAPCHANGE_CreateByMode(void *system, void *init)
{
    filmed = NULL; /* A reset can interrupt the flyover. */
    /* GameInitWork.mode == FIRST. Never intercept Continue or debug warps. */
    FILE *f = *(int *)init == 0 ? open_mod_file("new-game-flyover.txt") : NULL;
    if (f) {
        int p[6];
        unsigned destination, zone;
        char extra;
        int valid = fscanf(f, "%5u %5u %4d %4d %4d %4d %4d %4d %c", &destination, &zone,
                           p, p+1, p+2, p+3, p+4, p+5, &extra) == 8;
        fclose(f);
        for (int i = 0; valid && i < 6; ++i)
            valid = p[i] >= -31 && p[i] <= 31;
        if (valid && (int)destination == start_zone() && valid_zone(zone)) {
            Location location;
            ZONEDATA_SetZoneStartLocation(&location, zone);
            if (!location.pos_type) {
                if (!load_camera_track())
                    return create_opening(system, init);
                Event *event = GAME_EVENT_Create(system, NULL, flyover, sizeof(Flyover));
                Flyover *w = GAME_EVENT_GetWork(event);
                w->system = w->exterior.system = system;
                w->init = init;
                w->exterior.location = location;
                for (int i = 0; i < 6; ++i)
                    w->path[i] = p[i];
                fprintf(stderr, "eidos: new game flyover in zone %u\n", zone);
                return event;
            }
        }
        fprintf(stderr, "eidos: invalid new-game-flyover.txt, using the original opening\n");
    }
    return create_opening(system, init);
}
#endif
