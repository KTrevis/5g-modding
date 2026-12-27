/*
 * patches: src/game/ov010/event_shortcut_menu.c EVENT_SHORTCUT_MENU_ProcEventMain EVENT_SHORTCUT_MENU_CreateProcEvent
 *
 * The field menu's OPTIONS opens the port's settings screen (hook
 * "ingame_settings", docs/hooks.md, docs/archive/settings-design.md).
 *
 * The field menu and the registered shortcuts start every screen of theirs
 * through one table (d_021712CC: the overlay, the process, and the functions
 * that make its argument and read its answer) in one place, state 11 below.
 * The record of the game's Options screen (overlay 68) keeps its argument and
 * its answer (EVENT_FIELD_PROCLINK_CreateConfigParam, _ReturnConfig); with the
 * hook on, the process started for it is the port's settings screen
 * (engine/platform/mod_options_proc.c), which runs on no overlay.  All the rest
 * is the game's own: the field closes before and opens after, and the menu
 * comes back with its cursor on OPTIONS.
 *
 * So the settings are one screen, the title menu's, from inside the game too:
 * the key and pad bindings, and every setting the game's five-row pages had no
 * room for.  With the hook off the game's Options screen opens, with the
 * port's pages on it (stubs/ov/patch_ov068_option_menu.c).
 *
 * The party list goes on to one screen more: the move relearner, for
 * REMEMBER in its menu (sdk/party_commands.h).  Its record is the port's,
 * past the game's table (PROC_RELEARN), and it returns to the party list.
 *
 * The function is the game's own code otherwise.  EVENT_SHORTCUT_MENU_CreateProcEvent is here with it, unchanged:
 * it names the function as the event's, and the unit's copy has no declaration of a function cut out of it.
 *
 * symbols:
 *   GAME_EVENT_Create 0x020122C0 thumb
 *   GAME_EVENT_GetWork 0x020124E8 thumb
 *   MI_CpuFill8    0x02082BCC  arm
 *   FIELD_SKILL_CHECK_FillUseFlags  0x02164480  thumb  ov010
 *   MOVE_POKEMON_InitSkillInfo  0x0215E840  thumb  ov010
 *   GAME_EVENT_CallEvent  0x02012374  thumb
 *   GAMESYSTEM_CallProc  0x020120B4  thumb
 *   GAMESYSTEM_GetProcStatus  0x020120F0  thumb
 *   GAMESYSTEM_GetFieldMap  0x0201210C  thumb
 *   GFL_HEAP_Free  0x020307B0  arm
 *   EVENT_FIELDMAP_CONTROL_StartFadeOut  0x021BE8D4  thumb  ov021
 *   EVENT_FIELDMAP_CONTROL_StartFadeIn  0x021BE92C  thumb  ov021
 *   FIELD_STATUS_CreateFieldCloseEvent  0x020144DC  thumb
 *   FIELD_STATUS_CreateFieldOpenEvent  0x020145CC  thumb
 *   FIELDMAP_SetBgMode  0x02188DA0  thumb  ov021
 *   FIELDMAP_ResetBgAffineShowMsg  0x02188DB0  thumb  ov021
 *   d_021712CC     0x021712CC  data
 *   GAMESYSTEM_GetGameData  0x020120F4  thumb
 *   GAME_DATA_GetMyParty  0x02012934  thumb
 *   GAME_DATA_GetMyStatus  0x02012944  thumb
 *   POKEPARTY_GetMember  0x0201AB28  thumb
 *   WAZA_OSHIE_Create  0x0216F918  thumb  ov010
 *   WAZA_OSHIE_Delete  0x0216F940  thumb  ov010
 *   WAZA_OSHIE_CreateMoveList  0x0216F948  thumb  ov010
 *   gMoveRelearnProcData  0x021B81D0  data  ov173
 */

#include "ov010/field_event_types.h"
extern void bw_fishing_select(unsigned int item);
typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

struct GameSystem;
struct GameEvent;
struct FieldMap;
struct ShortcutLink;
struct ShortcutMenuWork;
struct ShortcutProcTask;

/* The game's own records (src/game/ov010/event_shortcut_menu.c). */
typedef struct ShortcutAvailMask {
    u32 bits[6];
} ShortcutAvailMask;

typedef struct ShortcutFieldInfo {
    u16 zoneId;         /* 0x00 */
    u16 stateFlags;     /* 0x02 */
    u32 playerPosX;     /* 0x04 */
    u32 playerPosZ;     /* 0x08 */
    void *mapObj;       /* 0x0C */
    void *fieldMap;     /* 0x10 */
} ShortcutFieldInfo;

typedef int (*ShortcutHook)(struct ShortcutLink *link, struct ShortcutMenuWork *arg);

typedef struct ShortcutHooks {
    ShortcutHook onResume;      /* 0x00 */
    ShortcutHook onSuspend;     /* 0x04 */
    ShortcutHook onExit;        /* 0x08 */
    struct ShortcutMenuWork *arg; /* 0x0C */
    struct ShortcutLink *link;  /* 0x10 */
} ShortcutHooks;

typedef struct ShortcutLink {
    struct GameSystem *gameSystem;  /* 0x00 */
    struct FieldMap *fieldMap;      /* 0x04 */
    struct GameEvent *event;        /* 0x08 */
    u32 procIndex;                  /* 0x0C */
    u32 procArg;                    /* 0x10 */
    ShortcutHook onResume;          /* 0x14 */
    ShortcutHook onSuspend;         /* 0x18 */
    ShortcutHook onExit;            /* 0x1C */
    struct ShortcutMenuWork *hookArg; /* 0x20 */
    u32 result;                     /* 0x24: 0 done, 1 cancelled, 2 and 3 other ends */
    u32 nextEvent;                  /* 0x28 */
    u8 pad2C[0x40 - 0x2C];
} ShortcutLink;

/* One record of the proc table at 0x021712CC (24 bytes). */
typedef struct ShortcutProc {
    u32 overlayId;                                  /* 0x00 */
    void *procTemplate;                             /* 0x04 */
    void *(*init)(struct ShortcutProcTask *task, u32 procArg, u32 prevProc, void *prevWork); /* 0x08 */
    u32 (*finish)(struct ShortcutProcTask *task, void *work);  /* 0x0C */
    void (*start)(struct ShortcutProcTask *task, u32 procArg); /* 0x10 */
    void (*exit)(void *work);                       /* 0x14 */
} ShortcutProc;

/* Work of the proc task (0x74 bytes). */
typedef struct ShortcutProcTask {
    u16 id;                         /* 0x00 */
    u8 pad02[2];
    u32 proc;                       /* 0x04: index of the running proc */
    u32 prevProc;                   /* 0x08 */
    u32 nextProc;                   /* 0x0C */
    u32 procResult;                 /* 0x10: 0 done, 1 cancelled, 2, 3, 4 = run nextProc */
    struct GameEvent *event;        /* 0x14 */
    ShortcutLink *link;             /* 0x18 */
    void *procWork;                 /* 0x1C */
    ShortcutHooks hooks;            /* 0x20 */
    ShortcutAvailMask avail;        /* 0x34 */
    ShortcutFieldInfo fieldInfo;    /* 0x4C */
    u8 cursorIndex;                 /* 0x60 */
    u8 pad61;
    u16 scrollOffset;               /* 0x62 */
    u8 pad64[4];
    u32 selectedItem;               /* 0x68 */
    u8 pad6C[8];
} ShortcutProcTask;

typedef char shortcut_proc_is_24[sizeof(void *) != 4 || sizeof(ShortcutProc) == 24 ? 1 : -1];
typedef char shortcut_task_work_at_0x1c[sizeof(void *) != 4 || __builtin_offsetof(ShortcutProcTask, procWork) == 0x1C ? 1 : -1];

#define OPTIONS_OVERLAY 68u     /* the game's Options screen (ov068) */

void GAME_EVENT_CallEvent(struct GameEvent *event, struct GameEvent *child);
void GAMESYSTEM_CallProc(struct GameSystem *gameSystem, u32 overlayId, void *procTemplate, void *work);
u32 GAMESYSTEM_GetProcStatus(struct GameSystem *gameSystem);
struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *gameSystem);
void GFL_HEAP_Free(void *block);
struct GameEvent *EVENT_FIELDMAP_CONTROL_StartFadeOut(struct GameSystem *gameSystem, struct FieldMap *fieldMap, int a, int b);
struct GameEvent *EVENT_FIELDMAP_CONTROL_StartFadeIn(struct GameSystem *gameSystem, struct FieldMap *fieldMap, int a, int b, int c,
                                                     int d, int e);
struct GameEvent *FIELD_STATUS_CreateFieldCloseEvent(struct GameSystem *gameSystem, struct FieldMap *fieldMap);
struct GameEvent *FIELD_STATUS_CreateFieldOpenEvent(struct GameSystem *gameSystem);
void FIELDMAP_SetBgMode(void);
void FIELDMAP_ResetBgAffineShowMsg(struct FieldMap *fieldMap);
int EVENT_SHORTCUT_MENU_CallResumeHook(ShortcutHooks *hooks);
int EVENT_SHORTCUT_MENU_CallSuspendHook(ShortcutHooks *hooks);
int EVENT_SHORTCUT_MENU_CallExitHook(ShortcutHooks *hooks);

struct GameEvent *GAME_EVENT_Create(struct GameSystem *gameSystem, struct GameEvent *parent,
                                    int (*fn)(struct GameEvent *, int *, void *), u32 workSize);
void *GAME_EVENT_GetWork(struct GameEvent *event);
void MI_CpuFill8(void *dest, u8 value, u32 size);
void EVENT_SHORTCUT_MENU_InitHooks(ShortcutHooks *hooks, ShortcutLink *link, ShortcutHook onResume, ShortcutHook onSuspend,
                                   ShortcutHook onExit, struct ShortcutMenuWork *arg);
void FIELD_SKILL_CHECK_FillUseFlags(void *flags, struct GameSystem *gameSystem, struct FieldMap *fieldMap);
void MOVE_POKEMON_InitSkillInfo(struct FieldMap *fieldMap, void *info);
int EVENT_SHORTCUT_MENU_ProcEventMain(struct GameEvent *event, int *seq, void *workPtr);

extern ShortcutProc d_021712CC[];

/* sdk/mod_title.c */
extern int bw_ingame_settings_on(void);
extern void bw_ingame_settings_begin(void);
/* engine/platform/mod_options_proc.c: the settings screen's process table */
extern const void *eidos_opt_proc_table(void);

/* sdk/party_commands.c: the field menu's party list is up */
extern void bw_party_commands_field(int open);

#define PARTY_OVERLAY   91u
#define PROC_PARTY      0u      /* the party list's record */
#define PROC_RELEARN    0x40u   /* the port's record (patch_ov010_fly_menu.c asks for it) */
#define RELEARN_OVERLAY 173u
#define HEAP_FIELD      4u

struct GameData;
struct Party;
extern struct GameData *GAMESYSTEM_GetGameData(struct GameSystem *gameSystem);
extern struct Party *GAME_DATA_GetMyParty(struct GameData *gameData);
extern void *GAME_DATA_GetMyStatus(struct GameData *gameData);
extern void *POKEPARTY_GetMember(struct Party *party, u32 slot);
void *WAZA_OSHIE_Create(u32 heapId);
u32 WAZA_OSHIE_Delete(void *work);
u16 *WAZA_OSHIE_CreateMoveList(void *mon, u32 heap);
extern const u8 gMoveRelearnProcData[];

/* MoveRelearnParam (src/game/ov010/scrcmd_proc.c) */
typedef struct RelearnParam {
    void *mon;                      /* 0x00 */
    void *myStatus;                 /* 0x04 */
    u32 flags;                      /* 0x08 */
    struct GameSystem *gameSystem;  /* 0x0C */
    u16 *moves;                     /* 0x10 */
    u8 reserved14[5];
    u8 enabled;                     /* 0x19 */
} RelearnParam;

typedef char relearn_enabled_at_0x19[sizeof(void *) != 4 || __builtin_offsetof(RelearnParam, enabled) == 0x19 ? 1 : -1];

/* The same parameter SCRCMD_PROC_CallMoveRelearn makes, for the member the party list closed on. */
static void *relearn_init(ShortcutProcTask *task, u32 procArg, u32 prevProc, void *prevWork)
{
    struct GameData *data = GAMESYSTEM_GetGameData(task->link->gameSystem);
    RelearnParam *param = WAZA_OSHIE_Create(HEAP_FIELD);

    (void)procArg;
    (void)prevProc;
    param->mon = POKEPARTY_GetMember(GAME_DATA_GetMyParty(data), ((PokeListParam *)prevWork)->selectedSlot);
    param->myStatus = GAME_DATA_GetMyStatus(data);
    param->flags = 0;
    param->gameSystem = task->link->gameSystem;
    param->moves = WAZA_OSHIE_CreateMoveList(param->mon, HEAP_FIELD);
    param->enabled = 1;
    return param;
}

static u32 relearn_finish(ShortcutProcTask *task, void *work)
{
    (void)work;
    task->nextProc = PROC_PARTY;
    return 4;
}

static void relearn_exit(void *work)
{
    GFL_HEAP_Free(((RelearnParam *)work)->moves);
    WAZA_OSHIE_Delete(work);
}

static const ShortcutProc *proc_record(u32 proc)
{
    static ShortcutProc relearn;

    if (proc != PROC_RELEARN)
        return &d_021712CC[proc];
    relearn.overlayId = RELEARN_OVERLAY;
    relearn.procTemplate = (void *)gMoveRelearnProcData;
    relearn.init = relearn_init;
    relearn.finish = relearn_finish;
    relearn.exit = relearn_exit;
    return &relearn;
}

struct GameEvent *EVENT_SHORTCUT_MENU_CreateProcEvent(ShortcutLink *link, u16 id)
{
    struct GameEvent *event;
    ShortcutProcTask *task;

    event = GAME_EVENT_Create(link->gameSystem, link->event, EVENT_SHORTCUT_MENU_ProcEventMain, sizeof(ShortcutProcTask));
    task = GAME_EVENT_GetWork(event);
    MI_CpuFill8(task, 0, sizeof(ShortcutProcTask));
    task->id = id;
    task->link = link;
    task->procResult = 4;
    task->event = event;
    task->proc = link->procIndex;
    task->prevProc = link->procIndex;
    task->nextProc = link->procIndex;
    task->cursorIndex = 0;
    task->scrollOffset = 0;
    task->selectedItem = 0;
    EVENT_SHORTCUT_MENU_InitHooks(&task->hooks, task->link, task->link->onResume, task->link->onSuspend, task->link->onExit, task->link->hookArg);
    FIELD_SKILL_CHECK_FillUseFlags(&task->avail, task->link->gameSystem, task->link->fieldMap);
    MOVE_POKEMON_InitSkillInfo(task->link->fieldMap, &task->fieldInfo);
    return event;
}

int EVENT_SHORTCUT_MENU_ProcEventMain(struct GameEvent *event, int *seq, void *workPtr)
{
    ShortcutProcTask *task = workPtr;
    u32 result;
    void *procWork;

    switch (*seq) {
    case 0:
        *seq = 1;
        break;
    case 1:
        result = task->procResult;
        if (result <= 1) {
            *seq = 2;
        } else if (result == 4) {
            if (proc_record(task->proc)->start == 0)
                *seq = 6;
            else
                *seq = 3;
        } else if (result == 3) {
            task->link->result = 3;
            *seq = 2;
        } else if (result == 2) {
            task->link->result = 2;
            *seq = 2;
        }
        break;
    case 2:
        result = task->procResult;
        if (result == 0)
            task->link->result = 0;
        else if (result == 1)
            task->link->result = 1;
        return 1;
    case 3:
        if (EVENT_SHORTCUT_MENU_CallSuspendHook(&task->hooks) == 0)
            break;
        proc_record(task->proc)->start(task, task->link->procArg);
        *seq = 4;
        break;
    case 4:
        *seq = 5;
        break;
    case 5:
        if (task->procResult == 0) {
            if (EVENT_SHORTCUT_MENU_CallResumeHook(&task->hooks) == 0)
                break;
            *seq = 1;
        } else {
            *seq = 1;
        }
        break;
    case 6:
        GAME_EVENT_CallEvent(event, EVENT_FIELDMAP_CONTROL_StartFadeOut(task->link->gameSystem, task->link->fieldMap, 0, 0));
        *seq = 7;
        break;
    case 7:
        if (EVENT_SHORTCUT_MENU_CallSuspendHook(&task->hooks) == 0)
            break;
        GAME_EVENT_CallEvent(event, FIELD_STATUS_CreateFieldCloseEvent(task->link->gameSystem, task->link->fieldMap));
        *seq = 11;
        break;
    case 8:
        EVENT_SHORTCUT_MENU_CallExitHook(&task->hooks);
        GAME_EVENT_CallEvent(event, FIELD_STATUS_CreateFieldOpenEvent(task->link->gameSystem));
        *seq = 9;
        break;
    case 9:
        task->link->fieldMap = GAMESYSTEM_GetFieldMap(task->link->gameSystem);
        FIELDMAP_SetBgMode();
        FIELDMAP_ResetBgAffineShowMsg(task->link->fieldMap);
        *seq = 10;
        break;
    case 10:
        if (EVENT_SHORTCUT_MENU_CallResumeHook(&task->hooks) == 0)
            break;
        GAME_EVENT_CallEvent(event, EVENT_FIELDMAP_CONTROL_StartFadeIn(task->link->gameSystem, task->link->fieldMap, 0, 0, 0, 0, 0));
        *seq = 1;
        break;
    case 11:
        procWork = proc_record(task->proc)->init(task, task->link->procArg, task->prevProc, task->procWork);
        if (task->procWork != 0) {
            proc_record(task->prevProc)->exit(task->procWork);
            task->procWork = 0;
        }
        task->procWork = procWork;
        if (proc_record(task->proc)->procTemplate == 0)
            break;
        bw_party_commands_field(proc_record(task->proc)->overlayId == PARTY_OVERLAY);
        if (proc_record(task->proc)->overlayId == OPTIONS_OVERLAY && bw_ingame_settings_on()) {
            /* the port's settings screen in place of the game's Options screen: no overlay, the same argument
             * (its answer is read from it at state 13) */
            bw_ingame_settings_begin();
            GAMESYSTEM_CallProc(task->link->gameSystem, (u32)-1, (void *)eidos_opt_proc_table(), procWork);
        } else {
            GAMESYSTEM_CallProc(task->link->gameSystem, proc_record(task->proc)->overlayId, proc_record(task->proc)->procTemplate, procWork);
        }
        *seq = 12;
        break;
    case 12:
        if (GAMESYSTEM_GetProcStatus(task->link->gameSystem) != 0)
            break;
        *seq = 13;
        break;
    case 13:
        bw_party_commands_field(0);
        task->procResult = proc_record(task->proc)->finish(task, task->procWork);
        result = task->procResult;
        /* ReturnBag hands a field command (3) to the field menu. Preserve
         * its item only after the native use and terrain checks succeeded. */
        if (result == 3 && proc_record(task->proc)->overlayId == 70)
            bw_fishing_select(((PokeListParam *)task->procWork)->listArg);
        if (result == 0)
            task->link->result = 0;
        else if (result == 1)
            task->link->result = 1;
        else if (result == 3)
            task->link->result = 3;
        else if (result == 2)
            task->link->result = 2;
        if (task->procResult == 4) {
            task->prevProc = task->proc;
            task->proc = task->nextProc;
            *seq = 11;
        } else {
            if (task->procWork != 0) {
                GFL_HEAP_Free(task->procWork);
                task->procWork = 0;
            }
            *seq = 8;
        }
        break;
    }
    return 0;
}
