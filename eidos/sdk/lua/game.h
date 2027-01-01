#pragma once
#include "mod_api.h"
#include <stddef.h>

/* Fixed-width, pointer-free messages shared by native and wasm32 builds. */
/* Indexed screens carry a 256-entry RGB palette, w*h pixels and optional
 * 12-byte icon records or 48-byte native labels (see docs/lua-quests.md). */
static inline int lua_screen_valid(u64 n, u64 w, u64 h)
{
    if (!w || !h || w > 32767 || h > 32767 || n > 262144 || n < 768 + w*h) return 0;
    u64 extra = n - 768 - w*h;
    return extra <= 256*12 && extra % 12 == 0;
}
enum { LUA_TRANSFER_LIMIT = 256 * 1024 };
enum { LUA_STORAGE_LIMIT = 65536, LUA_LOAD = -1, LUA_STORE = -2, LUA_OPCODE = -3 };
enum {
    LUA_POSITION = -4, LUA_PLAYER_NAME = -5, LUA_MESSAGE = -6, LUA_ASK = -7,
    LUA_MON_REF = -8, LUA_MON_GET = -9, LUA_MON_SET = -10, LUA_MON_RELEASE = -11,
    LUA_TAKE_ITEM = -12, LUA_TO_BOX = -13, LUA_RECALC = -14, LUA_WITHDRAW = -15,
    LUA_ACTOR = -16, LUA_ACTORS_CLEAR = -17, LUA_PARTY_ADD = -18, LUA_TELEPORT = -19,
    LUA_HOLD_DPAD = -20, LUA_STARTER_OPEN = -21, LUA_STARTER_RESULT = -22,
    LUA_TRAINER_DUEL = -23, LUA_HEAL_PARTY = -24, LUA_FIELD_READY = -25,
    LUA_GIVE_POKEDEX = -26, LUA_ITEM_REMOVE = -27, LUA_SHOW_REWARD = -28,
    LUA_PAUSE_VIEW = -29, LUA_DEX_REGIONS = -30,
    LUA_WILD_BATTLE = -31,
    LUA_TEXT_INPUT = -32, LUA_CHOOSE = -33, LUA_TAKE_CHOICE = -34, LUA_RADIAL_LIGHT = -35, LUA_WATER_CURRENT = -36,
    LUA_FIELD_MOVE_CUTIN = -37, LUA_CUSTOM_FLY = -38, LUA_TAKE_FLY = -39,
    LUA_GIFT = -40,
    LUA_WARP = -41,
    LUA_MON_NAME = -45, LUA_MON_RENAME = -46, LUA_MON_TRADE = -47,
    LUA_PLAY_SE = -50, LUA_CHANGE_MUSIC = -51, LUA_FIELD_MUSIC = -52,
    LUA_MUSIC_BUSY = -53, LUA_IN_STEP = -54, LUA_SAVE_FAILED = -55,
    LUA_OPEN_PC = -60,
    LUA_OPEN_SHOP = -63,
    LUA_DAYCARE_INFO = -66, LUA_DAYCARE_DEPOSIT = -67, LUA_DAYCARE_WITHDRAW = -68,
    LUA_PIXEL_SCREEN = -74, LUA_REGION_STATE = -73, LUA_MAP_REGIONS = -72, LUA_GAME_CLEAR = -70, LUA_DEFINE_TRAINER = -71,
    LUA_BATTLE_TURN = -75, LUA_SELECT_PARTY = -76, LUA_CATALOG = -78,
    LUA_DEX_PAGE = -79, LUA_ITEM_LABEL = -80,
    LUA_FIELD_OVERLAY = -82, LUA_PLAY_CRY = -83, LUA_ATTACH_BATTLE = -84,
    LUA_TABLE_ROWS = -86, LUA_MOVE_LABEL = -87,
    LUA_PLAYER_SEX = -88, LUA_DEX_SIGHTING = -89,
    LUA_GIFT_EGG = -90, LUA_DAYCARE_EGG = -91,
    LUA_MAP_MARKERS = -85, LUA_SEEN_SPECIES_NAME = -96,
    LUA_FIELD_TIMER = -97, LUA_RECORD_BOARD = -98,
    LUA_SEASONLESS = -99, LUA_CLOCK_HOUR = -100, LUA_LOOK = -101, LUA_LOOK_SHOWN = -102,
    LUA_REPEL = -103, LUA_MOVE_REMINDER = -104,
    LUA_WILD_TABLE = -108, LUA_WILD_SPOT = -109, LUA_ABILITY_LABEL = -105, LUA_PLACE_NAME = -106,
    LUA_FIELD_PANEL = -107, LUA_MAP_ROAMERS = -110, LUA_COPY_TRAINER = -111,
    LUA_CLOCK_WEEKDAY = -112, LUA_CLOCK_DAY = -113, LUA_ITEM_HELD = -114,
    LUA_TEXT_CAP = 513
};
enum {
    ACTOR_SPAWN, ACTOR_NATIVE, ACTOR_NEXT, ACTOR_READ, ACTOR_STEP,
    ACTOR_FACE, ACTOR_TELEPORT, ACTOR_STOP, ACTOR_DESPAWN, ACTOR_DESPAWN_NATIVE, ACTOR_PLAYER_IDLE,
    ACTOR_LOOKUP, ACTOR_SCENE, ACTOR_SIGHT, ACTOR_BARRIER, ACTOR_FACING, ACTOR_CAMERA, ACTOR_OPEN_DOOR,
    ACTOR_LEASE_SIGHT, ACTOR_ALERT, ACTOR_MOVE_PROP, ACTOR_COLLISION, ACTOR_DECORATION, ACTOR_POSE,
    ACTOR_GUEST
};
enum { ACTOR_OK, ACTOR_BLOCKED, ACTOR_BUSY, ACTOR_STALE, ACTOR_FULL, ACTOR_MOVING };
typedef struct {
    struct {
        u8 enabled, ivs[6], evs[6], nature, friendship, shiny;
    } training[6];
    u16 party[6][6]; /* species, level, four moves */
    u8 type, count, ai, rate;
    char name[49], defeat[257];
} BwLuaTrainer;
typedef struct {
    u16 source, seed;
    u8 type, count, slots[6];
    char name[49], lines[4][257]; /* speech kinds 17, 19, 20, 1 */
} BwLuaTrainerCopy;
static const u8 bw_trainer_speech_kinds[] = {17, 19, 20, 1};
typedef struct {
    char title[48], subtitle[48];
    struct {
        char label[32], value[24], status[24];
        u16 item, bonusItem;
        char bonus[24];
        u8 claimed, bonusClaimed;
    } rows[4];
    char headings[4][24];
    u16 count;
} BwLuaRecordBoard;
/* One element of a field panel (Mod.Game.FieldPanel), 22 bytes then `len`
 * bytes of text. Positions are pixels of the interface canvas. */
enum { PANEL_FILL, PANEL_BOX, PANEL_TEXT, PANEL_MON, PANEL_TYPES, PANEL_KEY, PANEL_HIT, PANEL_BALL,
       PANEL_LINE, PANEL_SHADE, PANEL_ITEM, PANEL_BADGE, PANEL_PICTURE, PANEL_BLUR,
       PANEL_OPS };
enum { WILD_TABLE_SIZE = 232 }; /* EncountData, field_encount_types.h */
enum { PANEL_HEADER = 22, PANEL_LIMIT = 32768 };
/* What a wild battle asks beyond its species, packed in args[1] after the
 * level: form 8..15, shiny 16, ability 17..18 (0 rolled, 1, 2, 3 hidden),
 * IVs given 19, six 5-bit IVs from bit 32, HP first. */
enum { WILD_FORM = 8, WILD_SHINY = 16, WILD_ABILITY = 17, WILD_HAS_IVS = 19, WILD_IVS = 32 };
typedef struct {
    u16 nickname[11], trainer[8], female;
} BwLuaNames;
typedef struct {
    BwMonRef ref;
    u32 personality;
} BwLuaMon;
typedef struct {
    s64 args[4], result;
    BwLuaMon mon;
    u16 daycare_name[11];
    u8 daycare_compatibility;
    s16 position[3];
    /* A scripted turn supplies a complete command result. */
    u8 stock, ball, escape;
} BwLuaRequest;

int bw_lua_service(u32 slot, int id, BwLuaRequest *request, char *bytes);
/* Internal bridge messages are outside the public native event ID range. */
enum { LUA_NPC_HIDE = 0x10000, LUA_NPC_INTERACT, LUA_TILE_INTERACT, LUA_FISHING_SLOT, LUA_TABLE_LOOKUP,
       LUA_FIELD_ITEM, LUA_ROAMER, LUA_EGG_SHINY_ROLL };
typedef struct {
    u32 otId;
    u16 species, item;
    u8 language;
} BwLuaEggParent;
typedef struct {
    BwEvent h;
    BwLuaEggParent parents[2];
    u32 playerId;
    u8 extraRolls;
} BwLuaEggShinyRoll;
typedef struct {
    BwEvent h;
    s32 key, value;
    char name[32];
} BwLuaTableLookup;
typedef struct {
    BwEvent h;
    u32 weights;
    u16 rod, zone;
    u8 roll, slot;
} BwLuaFishingSlot;
typedef struct { BwEvent h; u16 item; } BwLuaFieldItem;
typedef struct {
    BwEvent h;
    u32 personality, ivs, status;
    u16 species, hp;
    u8 nature, finished, roaming;
} BwLuaRoamer;
/* A NULL payload queries the number of interested mods. */
int bw_lua_event(u32 kind, BwEvent *event);
/* A private battle event belongs to the mod that registered its table. */
int bw_lua_event_for(u32 kind, BwEvent *event, const char *ns);
int bw_lua_script(u32 vm, BwScriptCommand *cmd);

/* Internal game-state services shared by the loader and mod_state.c. */
struct BwBattleProfile;
int bw_lua_warp(u16 zone, const s16 *position, u16 dir, int use_height);
int bw_lua_field_ready(void);
int bw_lua_daycare(int, BwLuaRequest *);
int bw_lua_select_party(int);
int bw_lua_catalog(const char *, unsigned);
int bw_lua_open_pc(void);
int bw_lua_starter(u32 owner, int open);
int bw_lua_attach_battle(const struct BwBattleProfile *profile);
int bw_lua_wild_battle(u16 species, u8 level, u16 music, const struct BwBattleProfile *profile, u64 traits);
int bw_lua_trainer_duel(u16 id, const char *name, u8 type, u16 music);
int bw_lua_game_clear(void);
int bw_lua_field_audio(int id, u16 seq, u16 fade_out, u16 fade_in);
int bw_lua_field_move_cutin(u32 slot);
int bw_lua_show_reward(const char *, size_t);
int bw_lua_give_pokedex(void);
int bw_lua_heal_party(void);
int bw_lua_open_shop(int sell);
int bw_lua_item_remove(u16 item, u16 count);
int bw_lua_item_held(u16 item);
int bw_lua_repel_steps(void);
int bw_lua_use_repel(u16 item);
int bw_lua_player_name(char *bytes);
int bw_lua_player_sex(void);
int bw_lua_dex_sighting(u16 species);
int bw_lua_dex_seen(u16 species);
int bw_lua_party_action(int id, BwLuaRequest *r, char *bytes);
int bw_lua_gift_egg(u16 species);
int bw_lua_gift(u16 species, u16 level);
int bw_lua_party_add(u16 species, u16 level);
