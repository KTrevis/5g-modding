#pragma once
#include "types.h"

/* Live handles expire when the field yields. Services must re-acquire
 * them before starting each event, including after any Lua callback. */
struct GameSystem;
struct GameEvent;
struct GameData;
struct MyStatus;
struct Party;
struct GameSystem *bw_scene_field(void);
struct Party *bw_scene_party(void);
void *bw_mod_state_game_data(void);
void *bw_mod_state_quiet_field(void);
int bw_scene_player_active(void);
int bw_scene_can_warp(void);
void bw_reward_reset(void);
extern void GAMESYSTEM_SetEvent(struct GameSystem *gameSystem, struct GameEvent *event)
    __attribute__((weak));
struct FieldMap;
typedef int (*BwGameEventFunc)(struct GameEvent *event, int *seq, void *work);
extern struct GameEvent *GAME_EVENT_Create(struct GameSystem *gameSystem, struct GameEvent *parent,
                                           BwGameEventFunc func, u32 workSize) __attribute__((weak));
extern void GAME_EVENT_CallEvent(struct GameEvent *parent, struct GameEvent *child) __attribute__((weak));
extern void GAME_EVENT_ChangeEvent(struct GameEvent *now, struct GameEvent *next) __attribute__((weak));
extern struct GameSystem *GAME_EVENT_GetGameSystem(struct GameEvent *event) __attribute__((weak));
extern struct FieldMap *GAMESYSTEM_GetFieldMap(struct GameSystem *gameSystem) __attribute__((weak));
extern struct MyStatus *GAME_DATA_GetMyStatus(struct GameData *gd)
    __attribute__((weak));                                    /* 0x02012944 */
extern u32 MYSTATUS_GetSex(const struct MyStatus *) __attribute__((weak));
extern u32 POKEPARTY_GetBattleReadyCount(struct Party *) __attribute__((weak));
extern void *NNS_SndArcGetCurrent(void) __attribute__((weak));
extern void *NNS_SndArcGetSeqInfo(int) __attribute__((weak));
void bw_battle_profile_clear(void);
void bw_battle_service_reset(void);
