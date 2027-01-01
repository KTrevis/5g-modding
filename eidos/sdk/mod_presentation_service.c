#ifdef EIDOS_LUA
#include "badge_cutin.h"
#include "bw_limits.h"
#include "dsmem.h"
#include "input.h"
#include "lua/reward.h"
#include "mod_domains.h"
#include "mod_message.h"
#include "mod_scene.h"
#include "mod_state.h"
#include "move_anims.h"
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

const char *bw_lua_pause_view(u32 slot)
{
    BwPresentationService *m = bw_mod_presentation_at(slot);
    return m ? m->pause_view : NULL;
}

static void lua_choice_done(void *user, u32 ticket, u32 tag, int answer)
{
    BwPresentationService *m = user;
    (void)tag;
    if (m->choice_ticket == ticket) m->choice_result = answer;
}

int bw_service_presentation(BwPresentationService *m, const char *ns, int id, BwLuaRequest *r, char *bytes)
{
    switch (id) {
    case LUA_CHOOSE:
        if (!bw_lua_field_ready() || (u64)r->args[0] > LUA_TEXT_CAP ||
            (u64)r->args[1] > 32 ||
            bw_mod_message_choose(ns, bytes, (u32)r->args[0], (u32)r->args[1],
                                  lua_choice_done, m, &m->choice_ticket)) return 0;
        m->choice_result = -1;
        r->result = m->choice_ticket;
        return 1;
    case LUA_TAKE_CHOICE:
        if (!m->choice_ticket || m->choice_ticket != r->args[0] || m->choice_result < 0) return 0;
        r->result = m->choice_result;
        m->choice_ticket = 0;
        return 1;
    case LUA_PAUSE_VIEW: {
        /* Eight header fields, five per row and a final empty group sentinel. */
        size_t n = (size_t)r->args[0], fields = 0;
        if (!n) {
            free(m->pause_view);
            m->pause_view = NULL;
            return 1;
        }
        if (!bytes || n > LUA_TRANSFER_LIMIT || bytes[n - 1]) return 0;
        for (size_t i = 0; i < n; ++i) fields += bytes[i] == 0;
        if (fields < 8 || (fields - 8) % 5) return 0;
        char *data = malloc(n + 1);
        if (!data) return 0;
        memcpy(data, bytes, n);
        data[n] = 0;
        free(m->pause_view);
        m->pause_view = data;
        return 1;
    }
    case LUA_SHOW_REWARD:
        r->result = bw_lua_show_reward(bytes, (size_t)r->args[0]);
        return 1;
    case LUA_PLAY_CRY: {
        extern void eidos_ui_cry(u32) __attribute__((weak));
        if (!eidos_ui_cry || r->args[0] < 1 || r->args[0] > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST)) return 0;
        eidos_ui_cry((u32)r->args[0]);
        r->result = 1;
        return 1;
    }
    case LUA_FIELD_OVERLAY: {
        extern void eidos_ui_field_overlay(const char *, unsigned, int) __attribute__((weak));
        if (!eidos_ui_field_overlay || !bytes || (u64)r->args[0] > 512*12 || r->args[0] % 12) return 0;
        eidos_ui_field_overlay(bytes, (unsigned)r->args[0], r->args[1]);
        r->result = 1;
        return 1;
    }
    case LUA_FIELD_PANEL: {
        extern int eidos_ui_field_panel(const char *, unsigned, u32, int[6]) __attribute__((weak));
        int out[6];
        if (!eidos_ui_field_panel || !bytes || (u64)r->args[0] > PANEL_LIMIT ||
            !eidos_ui_field_panel(bytes, (unsigned)r->args[0], (u32)r->args[1] & BW_KEY_GAME, out)) return 0;
        r->result = out[0];
        for (int i = 1; i < 4; i++) r->args[i] = out[i];
        r->position[0] = (s16)out[4];
        r->position[1] = (s16)out[5];
        return 1;
    }
    case LUA_CLOCK_HOUR: {
        extern int bw_arm7_rtc_hour(void) __attribute__((weak));
        if (!bw_arm7_rtc_hour) return 0;
        r->result = bw_arm7_rtc_hour();
        return 1;
    }
    case LUA_CLOCK_WEEKDAY: {
        extern int bw_arm7_rtc_weekday(void) __attribute__((weak));
        if (!bw_arm7_rtc_weekday) return 0;
        r->result = bw_arm7_rtc_weekday();
        return 1;
    }
    case LUA_CLOCK_DAY: {
        extern int bw_arm7_rtc_day(void) __attribute__((weak));
        if (!bw_arm7_rtc_day) return 0;
        r->result = bw_arm7_rtc_day();
        return 1;
    }
    case LUA_FIELD_TIMER: {
        extern void eidos_ui_field_timer(u32, int, int) __attribute__((weak));
        if (!eidos_ui_field_timer || (u64)r->args[0] > 0xffffffffu ||
            (u64)r->args[2] > 255 || !r->args[2] || (u64)r->args[1] > (u64)r->args[2]) return 0;
        eidos_ui_field_timer(r->args[0], r->args[1], r->args[2]);
        r->result = 1;
        return 1;
    }
    case LUA_RECORD_BOARD: {
        extern int eidos_ui_record_board(const BwLuaRecordBoard *) __attribute__((weak));
        BwLuaRecordBoard board;
        if (!eidos_ui_record_board || !bytes || r->args[0] != sizeof board) return 0;
        memcpy(&board, bytes, sizeof board);
        if (!board.count || board.count > 4) return 0;
        for (int i = 0; i < board.count; i++)
            if (board.rows[i].item > bw_limit_get(BW_PORT_LIMIT_ITEM_LAST) ||
                board.rows[i].bonusItem > bw_limit_get(BW_PORT_LIMIT_ITEM_LAST)) return 0;
        r->result = eidos_ui_record_board(&board);
        return 1;
    }
    case LUA_PIXEL_SCREEN: {
        extern int eidos_ui_pixels(const char *, unsigned, unsigned, unsigned, s16 *) __attribute__((weak));
        if (!eidos_ui_pixels || !bytes || !lua_screen_valid(r->args[0], r->args[1], r->args[2])) return 0;
        r->result = eidos_ui_pixels(bytes, r->args[0], r->args[1], r->args[2], r->position);
        return (int)r->result >= 0;
    }
    case LUA_PLAY_SE:
    case LUA_CHANGE_MUSIC:
    case LUA_FIELD_MUSIC:
    case LUA_MUSIC_BUSY:
        if ((id == LUA_PLAY_SE || id == LUA_CHANGE_MUSIC) && r->args[3]) {
            if (!bytes || r->args[0] < 2 || r->args[0] > 128 ||
                bytes[r->args[0] - 1] || memchr(bytes, 0, r->args[0] - 1)) return 0;
            r->args[0] = bw_anim_sound_id(bytes);
        }
        for (int i = 0; i < 3; ++i)
            if ((u64)r->args[i] > 65535) return 0;
        r->result = bw_lua_field_audio(id, (u16)r->args[0], (u16)r->args[1], (u16)r->args[2]);
        return r->result >= 0;
    default: return 0;
    }
}

static BwReward reward;
static struct GameEvent *reward_event;
static u32 reward_start, reward_serial;
/* A regional badge plays the game's own cut-in instead of the showcase. */
static enum { CUTIN_NONE, CUTIN_READY, CUTIN_PLAYS, CUTIN_DONE } reward_cutin;

void bw_reward_reset(void)
{
    reward_event = NULL;
    reward_cutin = CUTIN_NONE;
    bw_badge_cutin_end();
}

struct FieldSoundSystem;
extern struct FieldSoundSystem *GAME_DATA_GetBgmInfo(const struct GameData *) __attribute__((weak));
extern u32 FIELD_SOUND_SYSTEM_IsBusy(struct FieldSoundSystem *) __attribute__((weak));
extern int FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth(struct FieldSoundSystem *) __attribute__((weak));
extern void FIELD_SOUND_SYSTEM_PostRequest(struct FieldSoundSystem *, u32, u32, u16, u16)
    __attribute__((weak));
extern int GFL_USE_IsSeqPlaying(u32) __attribute__((weak));

extern void GFL_USE_PlaySeDefaultVolume(u32) __attribute__((weak));
extern u8 *NNS_SndArcGetSeqParam(int) __attribute__((weak));
extern u32 FIELD_SOUND_SYSTEM_GetFinalValue(struct FieldSoundSystem *) __attribute__((weak));

struct TcbTask;
extern struct TcbTask *GFL_USE_AddMainTask(void (*)(struct TcbTask *, void *), void *, u32) __attribute__((weak));
extern u32 TCB_DeleteTask(struct TcbTask *) __attribute__((weak));

/* Loading an uncached effect can yield. From the mod tick this lets the
 * game's sound update release the new player before its command tag is
 * assigned. Load on the main task list, like a native field interaction. */
static void play_field_effect(struct TcbTask *task, void *arg)
{
    TCB_DeleteTask(task);
    /* A dialogue queued by the same Lua callback is part of the effect. */
    if (bw_scene_player_active())
        GFL_USE_PlaySeDefaultVolume((u32)(uintptr_t)arg);
}

/* Field audio only. Do not disturb the native fanfare stack or a transition. */
int bw_lua_field_audio(int id, u16 seq, u16 fade_out, u16 fade_in)
{
    if (!bw_scene_field() || !bw_mod_state_game_data() || !GAME_DATA_GetBgmInfo ||
        !FIELD_SOUND_SYSTEM_IsBusy) return -1;
    struct FieldSoundSystem *sound = GAME_DATA_GetBgmInfo(bw_mod_state_game_data());
    if (!sound) return -1;
    if (id == LUA_MUSIC_BUSY) return FIELD_SOUND_SYSTEM_IsBusy(sound) != 0;
    if (id == LUA_FIELD_MUSIC)
        return FIELD_SOUND_SYSTEM_GetFinalValue ? (int)FIELD_SOUND_SYSTEM_GetFinalValue(sound) : -1;
    if (!NNS_SndArcGetCurrent || !NNS_SndArcGetCurrent() ||
        !NNS_SndArcGetSeqInfo || !NNS_SndArcGetSeqInfo(seq)) return 0;
    if (id == LUA_PLAY_SE) {
        /* Appended effects use the same five SE slots as sdk/snd_se.c.
         * Never route music or a fanfare through the effect player. */
        if (!GFL_USE_PlaySeDefaultVolume || seq < 0x546 || seq == 0x81b) return 0;
        if (seq >= 0x81c) {
            const u8 *param = NNS_SndArcGetSeqParam ? NNS_SndArcGetSeqParam(seq) : NULL;
            if (!param || param[5] < 1 || param[5] > 5) return 0;
        }
        if (!GFL_USE_AddMainTask || !TCB_DeleteTask) return 0;
        return GFL_USE_AddMainTask(play_field_effect, (void *)(uintptr_t)seq, 0) != NULL;
    }
    /* Appended sequences share the ID range with mod effects. Only player
     * zero is music (NNSSndArcSeqParam.playerNo, as in snd_se.c). */
    if (seq >= 0x81C) {
        const u8 *param = NNS_SndArcGetSeqParam ? NNS_SndArcGetSeqParam(seq) : NULL;
        if (!param || param[5] != 0) return 0;
    } else if (seq < 1000 || seq >= 1300) {
        return 0;
    }
    if (id != LUA_CHANGE_MUSIC ||
        !FIELD_SOUND_SYSTEM_PostRequest || !FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth ||
        FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth(sound) || FIELD_SOUND_SYSTEM_IsBusy(sound)) return 0;
    enum { CHANGE = 5 };
    FIELD_SOUND_SYSTEM_PostRequest(sound, CHANGE, seq, fade_out, fade_in);
    return 1;
}

/* Same requests as the field script's PushAndPlayWait and PopAndWait.
 * IsBusy covers the transitions, not the duration of a playing sequence. */
static int reward_sound(int *step)
{
    enum { PUSH = 3, POP = 4, PLAY_NOW = 7 };
    if (!reward.jingle || !GAME_DATA_GetBgmInfo || !FIELD_SOUND_SYSTEM_IsBusy ||
        !FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth || !FIELD_SOUND_SYSTEM_PostRequest ||
        !GFL_USE_IsSeqPlaying || !bw_mod_state_game_data()) return 0;
    struct FieldSoundSystem *sound = GAME_DATA_GetBgmInfo(bw_mod_state_game_data());
    if (!sound) return 0;
    if (*step == 3) return 0;
    /* Audio completion can be lost. Release the field before the scene
     * watchdog fires, restoring only a track pushed by this card. */
    if (bw_input_frame_number() - reward_start >= 600u) {
        if (*step == 1 && FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth(sound))
            FIELD_SOUND_SYSTEM_PostRequest(sound, POP, 0, 0, 6);
        *step = 3;
        return 0;
    }
    if (FIELD_SOUND_SYSTEM_IsBusy(sound)) return 1;
    if (*step == 0) {
        /* The field has only one music slot. Never pop another event's music. */
        if (FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth(sound)) {
            *step = 3;
            return 0;
        }
        FIELD_SOUND_SYSTEM_PostRequest(sound, PUSH, 0, 6, 0);
        FIELD_SOUND_SYSTEM_PostRequest(sound, PLAY_NOW, reward.jingle, 0, 0);
        *step = 1;
        return 1;
    }
    if (*step == 1) {
        if (GFL_USE_IsSeqPlaying(reward.jingle)) return 1;
        if (FIELD_SOUND_SYSTEM_GetPendingBgmStackDepth(sound)) {
            FIELD_SOUND_SYSTEM_PostRequest(sound, POP, 0, 0, 6);
            *step = 2;
            return 1;
        }
    }
    *step = 3;
    return 0;
}

/* The renderer and jingle start together. Keep the final card visible
 * until the field music has resumed, even for a longer jingle. */
struct FieldMap;
extern const char *bw_region_badge_key(void) __attribute__((weak));
extern int bw_region_badges(int) __attribute__((weak));
extern u32 GFL_HEAP_IsHeapValid(u32) __attribute__((weak));
extern void GFL_HEAP_RegisterBlockHeap(void *, u32, u32) __attribute__((weak));
extern void GFL_HEAP_DeleteChecked(u32) __attribute__((weak));
extern void *ov021_FIELDMAP_GetFld3dCi(struct FieldMap *) __attribute__((weak));
extern struct GameEvent *ov021_FLD3D_CI_StartSequence(struct GameSystem *, void *, int) __attribute__((weak));

/* The case takes about 230 KB, more than a mod's map leaves in the field's heap. The game keeps to the 4 MB of a
 * DS: the port has the 16 MB of a DSi, and nothing uses this part. */
static int badge_heap(int make)
{
    enum { ROOM_AT = 0x02800000, ROOM = 0x80000 };
    void *room = bw_ds_try_ptr(ROOM_AT);
    int valid = GFL_HEAP_IsHeapValid(BW_BADGE_CUTIN_HEAP) != 0;
    if (!make) {
        if (valid) GFL_HEAP_DeleteChecked(BW_BADGE_CUTIN_HEAP);
        return 1;
    }
    if (!room || !bw_ds_try_ptr(ROOM_AT + ROOM - 4) || valid) return 0;
    GFL_HEAP_RegisterBlockHeap(room, ROOM, BW_BADGE_CUTIN_HEAP);
    return 1;
}

static struct GameEvent *badge_cutin(struct GameEvent *parent)
{
    const char *key = bw_region_badge_key ? bw_region_badge_key() : NULL;
    if (!key || !bw_region_badges || !GAME_EVENT_CallEvent || !GAME_EVENT_GetGameSystem || !GAME_DATA_GetMyStatus ||
        !MYSTATUS_GetSex || !GFL_HEAP_IsHeapValid || !GFL_HEAP_RegisterBlockHeap || !GFL_HEAP_DeleteChecked || !ov021_FIELDMAP_GetFld3dCi ||
        !ov021_FLD3D_CI_StartSequence) return NULL;
    struct GameSystem *gs = GAME_EVENT_GetGameSystem(parent);
    void *ci = ov021_FIELDMAP_GetFld3dCi(GAMESYSTEM_GetFieldMap(gs));
    int owned = bw_region_badges(-1), female = MYSTATUS_GetSex(GAME_DATA_GetMyStatus(bw_mod_state_game_data())) == 1;
    int sequence = ci && owned >= 0 ? bw_badge_cutin_begin(key, reward.id, (u32)owned, female) : -1;
    struct GameEvent *ev = sequence >= 0 && badge_heap(1) ? ov021_FLD3D_CI_StartSequence(gs, ci, sequence) : NULL;
    if (!ev) bw_badge_cutin_end();
    return ev;
}

static int run_reward(struct GameEvent *ev, int *step, void *work)
{
    (void)work;
    if (reward_cutin == CUTIN_READY) {
        /* The badge's music begins under the white flash, as in the game's scripts. */
        if (reward_sound(step) && !*step) return 0;
        struct GameEvent *cutin = badge_cutin(ev);
        reward_start = bw_input_frame_number();
        reward_cutin = cutin ? CUTIN_PLAYS : CUTIN_NONE;
        if (cutin) GAME_EVENT_CallEvent(ev, cutin);
        return 0;
    }
    if (reward_cutin == CUTIN_PLAYS) {
        bw_badge_cutin_end();
        badge_heap(0);
        reward_cutin = CUTIN_DONE;
    }
    if (reward_sound(step) || bw_input_frame_number() - reward_start < 180u) return 0;
    reward_event = NULL;
    return 1;
}

const BwReward *bw_lua_reward_current(void *event, u32 *frame, u32 *serial)
{
    if (!reward_event || event != reward_event || reward_cutin) return NULL;
    *frame = bw_input_frame_number() - reward_start;
    *serial = reward_serial;
    return &reward;
}

const BwReward *bw_active_badge(u32 *frame)
{
    u32 serial;
    if (!reward_event || reward.kind != REWARD_BADGE) return NULL;
    return bw_lua_reward_current(reward_event, frame, &serial);
}

/* The name a region gave its last badge, for the card over the message. */
const char *bw_badge_card_title(int badge)
{
    const char *key = bw_region_badge_key ? bw_region_badge_key() : NULL;
    return key && reward.kind == REWARD_BADGE && reward.id == badge ? reward.title : NULL;
}

int bw_lua_show_reward(const char *data, size_t size)
{
    struct GameSystem *gs = bw_scene_field();
    if (!gs || !GAME_EVENT_Create || !data || size < offsetof(BwReward, pixels) ||
        size > sizeof reward) return 0;
    memcpy(&reward, data, size);
    if (!reward.title[0] || reward.title[sizeof reward.title - 1] ||
        reward.subtitle[sizeof reward.subtitle - 1]) return 0;
    if (reward.jingle && (reward.jingle < 1300 || reward.jingle > 1330)) return 0;
    switch (reward.kind) {
    case REWARD_ITEM:
        if (!reward.id || reward.id > bw_limit_get(BW_PORT_LIMIT_ITEM_LAST)) return 0;
        break;
    case REWARD_POKEMON:
        if (!reward.id || reward.id > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST)) return 0;
        break;
    case REWARD_POKEDEX: break;
    case REWARD_BADGE:
        if (reward.id >= 8) return 0;
        break;
    case REWARD_RGBA:
        if (!reward.width || !reward.height || reward.width > REWARD_SIDE ||
            reward.height > REWARD_SIDE ||
            size != offsetof(BwReward, pixels) + 4u * reward.width * reward.height) return 0;
        break;
    default: return 0;
    }
    reward_event = GAME_EVENT_Create(gs, NULL, run_reward, 4);
    if (!reward_event) return 0;
    reward_cutin = reward.kind == REWARD_BADGE ? CUTIN_READY : CUTIN_NONE;
    reward_start = bw_input_frame_number();
    reward_serial++;
    GAMESYSTEM_SetEvent(gs, reward_event);
    return 1;
}
#endif
