/*
 * patches: src/game/ov010/scrcmd_network.c SCRCMD_NETWORK_HasSituationWarpChanged SCRCMD_NETWORK_WhiteOutEventMain
 * keeps declarations
 *
 * Select the recovery script before closing the field. Older saves can
 * still reference the original game's house or a native Center.
 *
 * symbols:
 *   GAMESYSTEM_GetFieldMap  0x0201210C  thumb
 *   EVENT_FIELDMAP_CONTROL_StartFadeIn  0x021BE92C  thumb  ov021
 *   SCRIPT_SYS_CallScriptEvent  0x02158780  thumb  ov010
 *   BRIGHTNESS_Set  0x02023F60  thumb
 *   GAME_EVENT_CallProc  0x02012444  thumb
 *   d_021B9EC0     0x021B9EC0  data  a4
 *   GAME_EVENT_CallEvent  0x02012374  thumb
 *   EVENT_WIFI_PROC_LoadOv020Task 0x0215FA1C thumb ov010
 *   GAME_DATA_GetSituationWarpId 0x02012914 thumb
 *   GAME_DATA_SetWarpId 0x02012900 thumb
 *   MAP_REPLACE_GetDefaultWarpId 0x02159F80 thumb ov010
 */
struct GameData;
extern unsigned short GAME_DATA_GetSituationWarpId(const struct GameData *);
extern void GAME_DATA_SetWarpId(const struct GameData *, unsigned short);
extern int MAP_REPLACE_GetDefaultWarpId(void);
extern int bw_center_destination(int zone);

int SCRCMD_NETWORK_HasSituationWarpChanged(struct GameData *data)
{
    int id = GAME_DATA_GetSituationWarpId(data);
    int fallback = bw_center_destination(0);
    if (id > 0x8000 && bw_center_destination(id & 0x7fff)) return 1;
    if (fallback && bw_center_destination(-1) && bw_center_destination(-2) &&
        bw_center_destination(-3)) {
        /* The house is never registered by walking into it. Only a
         * blackout with no known Center selects this special location. */
        GAME_DATA_SetWarpId(data, 0x8000);
        return 2;
    }
    if (fallback && bw_center_destination(fallback)) {
        GAME_DATA_SetWarpId(data, 0x8000 | fallback);
        return 1;
    }
    return id != MAP_REPLACE_GetDefaultWarpId();
}

struct GameEvent;
struct GameSystem;
struct RecoveryWork { struct GameSystem *system; int script; void *status; };
extern unsigned char d_021B9EC0[];
extern void BRIGHTNESS_Set(unsigned, unsigned, unsigned);
extern void GAME_EVENT_CallProc(struct GameEvent *, unsigned, void *, void *);
extern void GAME_EVENT_CallEvent(struct GameEvent *, struct GameEvent *);
extern struct GameEvent *EVENT_WIFI_PROC_LoadOv020Task(struct GameSystem *);
extern void *GAMESYSTEM_GetFieldMap(struct GameSystem *);
extern struct GameEvent *EVENT_FIELDMAP_CONTROL_StartFadeIn(struct GameSystem *, void *, int, int, int, unsigned char, unsigned char);
extern void *SCRIPT_SYS_CallScriptEvent(void *, unsigned short, void *, void *, unsigned short);

/* Preserve the native blackout and field reload. A mod home runs its
 * own arrival scene instead of the Unova home or nurse script. */
int SCRCMD_NETWORK_WhiteOutEventMain(struct GameEvent *event, int *seq, void *arg)
{
    struct RecoveryWork *work = arg;
    switch (*seq) {
    case 0:
        BRIGHTNESS_Set(-16, 0x37, 1);
        BRIGHTNESS_Set(-16, 0x3f, 2);
        GAME_EVENT_CallProc(event, 0xcd, d_021B9EC0, work);
        break;
    case 1:
        BRIGHTNESS_Set(0, 0x3f, 3);
        GAME_EVENT_CallEvent(event, EVENT_WIFI_PROC_LoadOv020Task(work->system));
        break;
    case 2:
        if (work->script == 2) {
            /* The skipped script normally restores the field backgrounds. */
            GAME_EVENT_CallEvent(event, EVENT_FIELDMAP_CONTROL_StartFadeIn(
                work->system, GAMESYSTEM_GetFieldMap(work->system), 1, 0, 1, 0, 0));
        } else {
            SCRIPT_SYS_CallScriptEvent(event, work->script ? 0x7d1 : 3, 0, 0, 0x15);
        }
        break;
    default:
        return 1;
    }
    ++*seq;
    return 0;
}
