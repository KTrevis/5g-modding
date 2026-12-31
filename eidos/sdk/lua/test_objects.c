/* Exercise both Lua layers against a deterministic SDK host. */
#include "runtime.h"
#include "map_regions.h"
#include "access.h"
#include "reward.h"
#include "battle_profile.h"
#include <stddef.h>
#include "mod_loader.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(x) do { if (!(x)) { fprintf(stderr, "line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
static u32 pp_up, pid = 123, hp = 42, level = 8, money = 300, quantity = 1;
static int sent, asked, released, done, holds, recovery_prompts, failed_saves;
static u32 one(void) { return 1; }
static int party(u32 slot, BwMonRef *out)
{
    *out = (BwMonRef){.place = BW_MON_PARTY};
    return slot != 0;
}
static int box(u32 n, u32 slot, BwMonRef *out)
{
    *out = (BwMonRef){.place = BW_MON_BOX, .slot = 2};
    return n || slot != 2;
}
static int battle(u32 side, u32 slot, BwMonRef *out)
{
    *out = (BwMonRef){.place = BW_MON_BATTLE, .side = 1};
    return side != 1 || slot != 0;
}
static int get(BwMonRef ref, u32 field, u32 *out)
{
    switch (field) {
    case BW_MON_FIELD_PERSONALITY: *out = pid; break;
    case BW_MON_FIELD_HP: *out = hp; break;
    case BW_MON_FIELD_MAX_HP: *out = 45; break;
    case 0x3e: *out = pp_up; break; /* PP Ups of move 1 */
    case BW_MON_FIELD_LEVEL: *out = level; break;
    case BW_MON_FIELD_SPECIES: *out = 25 + ref.place; break;
    default: return -1;
    }
    return 0;
}
static int set(BwMonRef ref, u32 field, u32 value)
{
    if (ref.place != BW_MON_PARTY) return -1;
    if (field == 0x3e) pp_up = value;
    else if (field == BW_MON_FIELD_LEVEL) level = value;
    else if (field == BW_MON_FIELD_HP) hp = value;
    else return -1;
    return 0;
}
static int release(BwMonRef ref) { CHECK(ref.place == BW_MON_PARTY); released++; return 0; }
static u32 cash(void) { return money; }
static int pay(u32 value) { money = value; return 0; }
static int pos(s16 *x, s16 *y, s16 *z) { *x = -2; *y = 3; *z = 4; return 0; }
static int name(char *buf, u32 size) { return snprintf(buf, size, "Sam"); }
static void message(const char *text) { CHECK(!strcmp(text, "Hello")); sent++; }
static int ask(const char *text, u32 tag, u32 *ticket)
{
    if (tag == 1 && strstr(text, "Progress paused")) {
        *ticket = 94;
        recovery_prompts++;
        return 0;
    }
    CHECK(!strcmp(text, "Yes?") && tag == 7);
    *ticket = 31;
    asked++;
    return 0;
}
static int text_input(const char *title, u32 limit, u32 kind, u32 *ticket)
{
    CHECK(!strcmp(title, "Name?") && limit == 10 && kind == 0);
    *ticket = 32;
    return 0;
}
static s32 count(u16 id) { CHECK(id == 4); return (s32)quantity; }
static int add(u16 id, u16 n) { CHECK(id == 4); quantity += n; return 0; }
static int data(u16 id, u32 field, u32 *out) { *out = id + field; return 0; }
u32 bw_limit_get(int id) { (void)id; return 700; }

static u16 map = 391;
static int field_busy, empty_zone, step_attempts, path_open;
static u16 zone(void) { return map; }
static int frames, stops, once, active, native;
static char storage[80];
static size_t stored;
static struct Actor { int live, x, z, dir, moving; } actors[4];
static const BwModState state = {
    .zone = zone,
    .party_count = one, .party_ref = party, .party_get = get, .party_set = set,
    .box_count = one, .box_ref = box, .box_get = get, .battle_ref = battle, .battle_get = get,
    .mon_release = release, .money = cash, .money_set = pay, .player_pos = pos,
    .item_count = count, .item_add = add, .species_value = data, .move_value = data, .item_value = data
};
static const BwModServices services = {.player_name = name, .message = message, .confirm_ask = ask, .text_input = text_input};

int bw_lua_service(u32 slot, int id, BwLuaRequest *r, char *bytes)
{
    static const struct MockMod { BwModHost host; } mod = {{.state = &state, .services = &services}};
    const struct MockMod *m = &mod;
    CHECK(slot == 0);
    switch (id) {
    case LUA_SEEN_SPECIES_NAME:
        CHECK(r->args[0] == LUA_TEXT_CAP);
        if (r->args[1] != 25) return 0;
        memcpy(bytes, "Pikachu", 7);
        r->result = 7;
        return 1;
    case LUA_MOVE_LABEL:
        CHECK(r->args[0] == LUA_TEXT_CAP);
        if (r->args[1] != 57) return 0;
        memcpy(bytes, "Surf", 4);
        r->result = 4;
        return 1;
    case LUA_GIFT_EGG:
        r->result = r->args[0] == 175;
        return 1;
    case LUA_DAYCARE_INFO:
        CHECK(r->args[2] && r->args[3] == 1);
        r->args[0] = 132;
        r->args[1] = 25;
        r->args[2] = 2;
        r->args[3] = 300;
        r->mon.personality = 101;
        r->daycare_compatibility = 20;
        r->daycare_name[0] = 'D';
        r->result = 1;
        return 1;
    case LUA_DAYCARE_WITHDRAW:
        CHECK(r->args[0] == 101 && r->args[1] == 300 && r->args[2] && r->args[3] == 1);
        r->result = 4;
        return 1;
    case LUA_DAYCARE_EGG:
        r->result = r->args[2] != 1;
        return 1;
    case LUA_PLAYER_SEX:
        r->result = 1;
        return 1;
    case LUA_DEX_SIGHTING:
        r->result = r->args[0] == 143;
        return 1;
    case LUA_PLAYER_NAME: {
        const u16 trainer[8] = {'L', 0xe9, 'o', 0xffff, 'X'};
        memcpy(bytes, trainer, sizeof trainer);
        r->result = sizeof trainer;
        return 1;
    }
    case LUA_IN_STEP: {
        static int step = -1;
        r->result = step++;
        return 1;
    }
    case LUA_FIELD_MOVE_CUTIN:
        CHECK(r->args[0] == 0 || r->args[0] == 5);
        r->result = r->args[0] == 0;
        return 1;
    case LUA_MAP_ROAMERS: {
        BwMapRoamer pin;
        CHECK(r->args[0] == sizeof pin);
        memcpy(&pin, bytes, sizeof pin);
        CHECK(pin.zone == 900 && pin.species == 243);
        return 1;
    }
    case LUA_MAP_MARKERS: {
        CHECK(!strcmp((char *)r->args, "test"));
        const u8 index[] = {132,3,7,9,133,3,44,55};
        memcpy(bytes, index, sizeof index);
        r->result = sizeof index;
        return 1;
    }
    case LUA_MAP_REGIONS: {
        if (!r->args[0]) { r->result = 1; return 1; }
        BwMapRegion maps[3];
        CHECK(r->args[0] == sizeof maps + 12);
        CHECK(r->args[1] == 12 && !memcmp(bytes + sizeof maps, "kanto\0unova", 12));
        memcpy(maps, bytes, sizeof maps);
        CHECK(!strcmp(maps[0].key, "kanto") && maps[0].fly_mask == 4);
        CHECK(!strcmp(maps[1].key, "base") && maps[1].native && !maps[0].native && !maps[1].fly_mask);
        CHECK(!strcmp(maps[2].key, "test") && maps[2].count == 2);
        CHECK(maps[2].zone_count == 2 && maps[2].zones[0] == 900 && maps[2].zones[1] == 901);
        CHECK(bw_region_index(maps, 3, 901) == 2 && bw_region_index(maps, 3, 899) == -1);
        CHECK(!maps[1].point_count && maps[2].point_count == 1);
        const BwMapPoint *point = maps[2].points;
        CHECK(point->zone == 901 && point->rank == 3 && point->focused_rank == 1);
        CHECK(point->destination == 2 && point->style == 0 && point->size == 8 && point->radius == 5);
        CHECK(maps[2].badges == 64 && maps[1].badges == 65535);
        CHECK(maps[2].towns[0][3] == 0 && maps[2].towns[1][3] == 1);
        CHECK(maps[2].towns[1][1] == 12 && maps[2].towns[1][2] == 16);
        r->result = 1;
        return 1;
    }
    case LUA_REGION_STATE:
        CHECK(r->args[0] == 2 && (r->args[1] == -1 || r->args[1] == 3));
        r->result = 65;
        return 1;
    case LUA_CUSTOM_FLY:
        r->result = r->args[0] == 1;
        return 1;
    case LUA_REPEL:
        r->result = r->args[0] == 0 ? 0 : r->args[0] == 79;
        return 1;
    case LUA_MOVE_REMINDER:
        r->result = 1;
        return 1;
    case LUA_TAKE_FLY:
        r->result = 2;
        return 1;
    case LUA_PLAY_CRY:
        r->result = r->args[0] == 144;
        return 1;
    case LUA_FIELD_TIMER:
        CHECK(r->args[0] == 17123 && r->args[1] == 2 && r->args[2] == 8);
        r->result = 1;
        return 1;
    case LUA_RECORD_BOARD: {
        const BwLuaRecordBoard *board = (const BwLuaRecordBoard *)bytes;
        CHECK(board && r->args[0] == sizeof *board && board->count == 1);
        CHECK(!strcmp(board->rows[0].value, "02:51.23") && board->rows[0].item == 252);
        if (board->headings[0][0]) {
            CHECK(!strcmp(board->headings[3], "Bonus") && board->rows[0].bonusItem == 50);
            CHECK(!strcmp(board->rows[0].bonus, "Under 15:00"));
            CHECK(board->rows[0].claimed && !board->rows[0].bonusClaimed);
        }
        r->result = 2;
        return 1;
    }
    case LUA_LOOK_SHOWN:
        r->result = 1;
        return 1;
    case LUA_CLOCK_HOUR:
        r->result = 21;
        return 1;
    case LUA_CLOCK_WEEKDAY:
        r->result = 3;
        return 1;
    case LUA_CLOCK_DAY:
        r->result = 739000;
        return 1;
    case LUA_FIELD_OVERLAY:
        CHECK(bytes && (r->args[0] == 0 || r->args[0] == 512 * 12));
        CHECK(r->args[1] == (r->args[0] != 0));
        r->result = 1;
        return 1;
    case LUA_WILD_TABLE: {
        CHECK(bytes && (r->args[0] == 0 || r->args[0] == 665));
        memset(bytes, 0, WILD_TABLE_SIZE);
        bytes[0] = 21; /* grass, then fishing */
        bytes[5] = 25;
        for (int i = 0; i < 12; i++) memcpy(bytes + 8 + i*4, i ? "\x10\x00\x02\x04" : "\x19\x10\x05\x05", 4);
        r->args[1] = r->args[0] ? 50 | 25 << 7 | 15 << 14 | 5 << 21 : 0;
        r->result = WILD_TABLE_SIZE;
        return 1;
    }
    case LUA_WILD_SPOT:
        if (r->args[0] == -3) r->position[0] = 2;
        else if (r->args[0] < 0) {
            r->position[0] = 250;
            r->position[2] = -40;
        } else {
            CHECK(r->args[0] == 3 && r->args[1] == 3 && r->args[2] == 8 && r->args[3] == 6);
            r->position[0] = 12;
            r->position[2] = 34;
            r->args[1] = 1749;
        }
        r->result = 1;
        return 1;
    case LUA_ABILITY_LABEL:
        CHECK(bytes && r->args[1] == 25 && r->args[2] == 0);
        if (r->args[3] == 2) return 0;
        memcpy(bytes, "Static", 6);
        r->result = 6;
        return 1;
    case LUA_PLACE_NAME:
        CHECK(bytes && r->args[1] == 391);
        memcpy(bytes, "Route 1", 7);
        r->result = 7;
        return 1;
    case LUA_PLAY_SE:
        if (r->args[3]) {
            CHECK(bytes && r->args[0] == sizeof "HGSS:SEQ_1500");
            r->result = !strcmp(bytes, "HGSS:SEQ_1500");
            return 1;
        }
        r->result = r->args[0] == 1351;
        return 1;
    case LUA_CHANGE_MUSIC:
        if (r->args[3]) {
            CHECK(bytes && r->args[0] == sizeof "HGSS:SEQ_1001");
            CHECK(r->args[1] == 4 && r->args[2] == 7);
            r->result = !strcmp(bytes, "HGSS:SEQ_1001");
            return 1;
        }
        CHECK(r->args[0] == 1010 && r->args[1] == 6 && r->args[2] == 6);
        r->result = 1;
        return 1;
    case LUA_FIELD_MUSIC:
        r->result = 1010;
        return 1;
    case LUA_MUSIC_BUSY:
        r->result = 0;
        return 1;
    case LUA_CHOOSE: {
        static const char data[] = "Floor?\0B1\0F1\0F2";
        CHECK(r->args[0] == sizeof data && r->args[1] == 2 && !memcmp(data, bytes, sizeof data));
        r->result = 33;
        return 1;
    }
    case LUA_TAKE_CHOICE:
        CHECK(r->args[0] == 33);
        r->result = 3;
        return 1;
    case LUA_DEX_REGIONS:
        CHECK(r->args[0] == 12 && !memcmp(bytes, "kanto\0unova", 12));
        r->result = 1;
        return 1;
    case LUA_WARP:
        CHECK(!bytes && r->position[0] == 4 && r->position[2] == 5 && r->args[1] == 3);
        CHECK(r->args[2] == (r->args[0] == 391) && (r->position[1] == (r->args[2] ? -2 : 0)));
        r->result = r->args[0] == 391 ? 1 : r->args[0] == 455 ? 0 : -1;
        return 1;
    case LUA_TELEPORT:
        r->result = r->args[0] == 473 ? 1 : r->args[0] == 455 ? 0 : -1;
        return 1;
    case LUA_PAUSE_VIEW:
        /* A provider alone never creates a pause entry. */
        CHECK(!r->args[0]);
        return 1;
    case LUA_SHOW_REWARD: {
        const BwReward *reward = (const BwReward *)bytes;
        CHECK(!strcmp(reward->title, "Gift"));
        CHECK(reward->jingle == (reward->kind == REWARD_ITEM ? 1303 :
                                 reward->kind == REWARD_RGBA ? 0 : 1302));
        if (reward->kind == REWARD_RGBA) {
            CHECK(reward->width == 2 && reward->height == 1);
            CHECK(r->args[0] == offsetof(BwReward, pixels) + 8);
            CHECK(reward->pixels[0] == 0 && reward->pixels[7] == 255);
        } else if (reward->kind == REWARD_POKEMON) CHECK(reward->id == 25);
        else if (reward->kind == REWARD_BADGE) CHECK(reward->id == 7);
        else if (reward->kind == REWARD_ITEM) CHECK(reward->id == 627);
        else CHECK(reward->kind == REWARD_POKEDEX && !strcmp(reward->subtitle, "Dex"));
        r->result = 1;
        return 1;
    }
    case LUA_ITEM_REMOVE:
        CHECK(r->args[0] == 4);
        r->result = r->args[1] > 0 && r->args[1] <= quantity;
        if (r->result) quantity -= r->args[1];
        return 1;
    case LUA_GIFT:
        CHECK(r->args[0] == 25);
        r->result = r->args[1] == 20 ? 1 : r->args[1] == 21 ? 2 : 0;
        return 1;
    case LUA_PARTY_ADD:
        CHECK(r->args[0] == 25 && r->args[1] == 20);
        r->result = 1;
        return 1;
    case LUA_SAVE_FAILED: failed_saves++; return 1;
    case LUA_LOAD:
        memcpy(bytes, storage, stored);
        r->result = stored;
        return 1;
    case LUA_STORE:
        CHECK((size_t)r->args[0] <= sizeof storage);
        stored = r->args[0];
        memcpy(storage, bytes, stored);
        return 1;
    case LUA_HOLD_DPAD:
        CHECK(r->args[0] == (holds == 0 ? 4 : 0));
        holds++;
        return 1;
    case LUA_WILD_BATTLE:
        CHECK(!bytes && r->args[0] == 649 && (r->args[1] == 100 || r->args[1] == 1));
        CHECK(r->args[2] == 0 && r->args[3] == (r->args[1] == 1 ? 1143 : 0));
        r->result = r->args[1] == 100;
        return 1;
    case LUA_COPY_TRAINER: {
        BwLuaTrainerCopy t;
        CHECK(r->args[0] == sizeof t);
        memcpy(&t, bytes, sizeof t);
        CHECK(!strcmp(t.name, "Blue") && t.source == 91 && !t.type && t.count == 5);
        CHECK(t.slots[3] == 4 && t.slots[4] == 4);
        CHECK(!strcmp(t.lines[0], "Hit!") && !*t.lines[1] && !strcmp(t.lines[2], "Wait!"));
        CHECK(!strcmp(t.lines[3], "Enough!"));
        r->result = 618;
        return 1;
    }
    case LUA_DEFINE_TRAINER: {
        BwLuaTrainer t;
        CHECK(r->args[0] == sizeof t);
        memcpy(&t, bytes, sizeof t);
        CHECK(!strcmp(t.name, "Calvin") && !strcmp(t.defeat, "Enough!"));
        CHECK(t.count == 2 && t.type == 2 && t.ai == 1 && t.rate == 4);
        CHECK(t.party[0][0] == 21 && t.party[0][1] == 14 && t.party[0][2] == 64);
        CHECK(t.party[0][5] == 43 && t.party[1][2] == 33 && t.party[1][5] == 0);
        CHECK(t.training[0].enabled == r->args[2] && !t.training[1].enabled);
        if (t.training[0].enabled) {
            CHECK(t.training[0].ivs[5] == 31 && t.training[0].evs[0] == 255);
            CHECK(t.training[0].nature == 17 && t.training[0].friendship == 201 && t.training[0].shiny);
        }
        r->result = 616 + r->args[2];
        return 1;
    }
    case LUA_TRAINER_DUEL:
        if (r->args[1] == 34) {
            BwRivalDuel duel;
            CHECK(r->args[0] == sizeof duel && r->args[2] == 39);
            memcpy(&duel, bytes, sizeof duel);
            CHECK(!strcmp(duel.name, "Grunt") && duel.allies[0].species == 3 && duel.allies[1].species == 9);
            CHECK(!strcmp(duel.vs.label[1], "Rudy") && !strcmp(duel.vs.label[4], "Petrel"));
            CHECK(duel.allies[0].level == 37 && duel.allies[1].moves[3] == 401);
        } else if (r->args[1] == 491) {
            CHECK(r->args[0] == 4 && !strcmp(bytes, "Red"));
            CHECK(r->args[2] == 100 && r->args[3] == 2158);
        } else {
            CHECK(r->args[0] == 5 && !strcmp(bytes, "Blue"));
            CHECK(r->args[1] == 1 && r->args[2] == 103 && !r->args[3]);
        }
        r->result = 1;
        return 1;
    case LUA_STARTER_RESULT: r->result = 3; return 1;
    case LUA_OPEN_SHOP: {
        static int request;
        CHECK(r->args[0] == (request++ == 2));
        r->result = 1;
        return 1;
    }
    case LUA_WATER_CURRENT:
        r->result = r->args[0] == 3 && r->args[1] == 16 && r->args[2] == 26 && r->args[3] == (129 | (4 << 8) | (2 << 16) | (1 << 18));
        return 1;
    case LUA_LOOK:
        CHECK(r->args[0] % 4 == 0 && r->args[1] >= 0 && r->args[1] <= 2);
        CHECK(r->args[0] == 0 || (bytes && bytes[r->args[0] - 1] == 'z'));
        r->result = r->args[2] == 45;
        return 1;
    case LUA_RADIAL_LIGHT:
        CHECK(!r->args[0] || (r->args[0] == 257 && bytes && bytes[256] == 123));
        if (r->args[1] == 7) CHECK(r->position[0] == 12 && r->position[1] == -17);
        else CHECK(!r->position[0] && !r->position[1]);
        r->result = 1;
        return 1;
    case LUA_OPEN_PC:
    case LUA_STARTER_OPEN:
    case LUA_FIELD_READY:
    case LUA_GIVE_POKEDEX:
    case LUA_HEAL_PARTY: r->result = 1; return 1;
    case LUA_ACTORS_CLEAR:
        memset(actors, 0, sizeof actors);
        active = native = 0;
        stops++;
        return 1;
    case LUA_ACTOR: {
        int op = r->args[0], k = r->args[1];
        if (op == ACTOR_MOVE_PROP) {
            if (k == 10*256+128) {
                CHECK(r->args[2] == 5*256+128 && r->args[3] == 0x809a0080u);
                CHECK(r->position[0] == 10 && r->position[2] == 64);
            } else {
                CHECK(k == 32*256 && r->args[2] == 18*256+166);
                CHECK(r->position[0] == 31 && r->position[2] == 19 && r->args[3] == 0x4080);
            }
            r->result = ACTOR_OK;
            return 1;
        }
        if (op == ACTOR_CAMERA) {
            CHECK(k >= 0 && k <= 2);
            if (k == 1) CHECK(r->position[0] == 9 && r->position[2] == 4 && r->args[2] == 15);
            r->result = ACTOR_OK;
            r->args[1] = 1;
            r->args[2] = 12;
            r->position[0] = 7;
            r->position[2] = 5;
            r->position[1] = (s16)0xc040;
            return 1;
        }
        if (op == ACTOR_COLLISION) {
            CHECK(k == 2 && r->position[0] == 9 && r->position[2] == 4);
            r->result = ACTOR_OK;
            r->args[1] = 6;
            return 1;
        }
        if (op == ACTOR_FACING) {
            r->result = ACTOR_OK;
            r->args[1] = 3;
            return 1;
        }
        if (op == ACTOR_SIGHT) {
            CHECK(k == 12 && r->args[2] == 6);
            CHECK(r->args[3] == 4 || r->args[3] == 2);
            r->result = r->args[3] == 2 ? ACTOR_BLOCKED : ACTOR_OK;
            r->args[1] = 6;
            return 1;
        }
        if (op == ACTOR_BARRIER) {
            CHECK(r->position[0] == 9 && r->position[2] == 4);
            r->result = k == 1 ? ACTOR_FULL : ACTOR_OK;
            return 1;
        }
        if (op == ACTOR_LOOKUP) {
            CHECK(k == 12);
            r->result = field_busy ? ACTOR_BUSY : empty_zone ? ACTOR_STALE : ACTOR_OK;
            return 1;
        }
        if (op == ACTOR_DESPAWN_NATIVE) {
            CHECK(k == 12);
            r->result = field_busy ? ACTOR_BUSY : ACTOR_OK;
            return 1;
        }
        if (op == ACTOR_NEXT) {
            if (field_busy) { r->result = ACTOR_BUSY; return 1; }
            if (k || empty_zone) { r->result = ACTOR_STALE; return 1; }
            r->args[1] = 1;
            r->args[2] = 12;
            return 1;
        }
        if (op == ACTOR_SPAWN || op == ACTOR_NATIVE) {
            if (op == ACTOR_NATIVE) { CHECK(k == 12 && !native); native++; }
            for (k = 1; k < 4 && actors[k].live; k++) {}
            CHECK(k < 4);
            actors[k] = (struct Actor){1, r->position[0], r->position[2], r->args[2], 0};
            active++;
            r->args[1] = k;
        }
        CHECK(k > 0 && k < 4);
        struct Actor *a = &actors[k];
        if (!a->live || map != 391) { r->result = ACTOR_STALE; return 1; }
        if (op == ACTOR_STOP || op == ACTOR_DESPAWN) { active--; a->live = 0; return 1; }
        if (op == ACTOR_FACE) a->dir = r->args[2];
        if (op == ACTOR_TELEPORT || op == ACTOR_STEP) {
            if (op == ACTOR_STEP) step_attempts++;
            if (!path_open && r->position[0] == 9) { r->result = ACTOR_BLOCKED; return 1; }
            a->x = r->position[0];
            a->z = r->position[2];
            if (op == ACTOR_STEP) {
                frames++;
                if (once) CHECK(a->z == frames + 6 && a->x == 3);
                a->moving = 1;
                r->result = ACTOR_MOVING;
            }
        } else if (op == ACTOR_READ && a->moving) {
            a->moving = 0;
        }
        r->args[3] = a->dir;
        r->position[0] = a->x;
        r->position[2] = a->z;
        return 1;
    }
#include "services.inc"
    default: return lua_access(&m->host, id, r, bytes);
    }
}

int bw_mod_loader_lua(u32 slot, BwModLua *out)
{
    if (slot) return 0;
    *out = (BwModLua){1, "./main.lua", ".", "Objects", "objects", NULL, NULL};
    return 1;
}
const char *bw_catalog_language(const char *root) { (void)root; return "en"; }
const char *bw_mod_strings_get(const char *root, const char *key)
{
    (void)root;
    CHECK(!strcmp(key, "done"));
    done++;
    return key;
}

int main(void)
{
    FILE *f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("assert(not SDK and not Game and not Mod.SDK and not Mod.Game.PartyRef)\n"
          "local Game = Mod.Game\n"
          "local mon = Game.GetParty()[1]\n"
          "assert(not setmetatable and mon.species == 25 and mon.maxHp == 45)\n"
          "assert(not Game.GetPartyMember(2) and Game.GetBox(1)[3].species == 26)\n"
          "assert(not Game.GetBoxMember(1,1) and not Game.GetBox(2))\n"
          "assert(Game.GetBattler('opponent',1).species == 27)\n"
          "assert(Game.GetSpecies(25).atk == 26 and not Game.GetSpecies(701))\n"
          "assert(Game.GetMove(10).power == 13 and Game.GetItem(4).pocket == 9)\n"
          "local p = Game.GetPlayer()\n"
          "assert(p.sex == 1 and p.name == 'Léo' and p.position.x == -2 and p.position.z == 4)\n"
          "Mod.On('battle.code', function() end)\n"
          "Mod.On('save.begin', function() mon.hp = 46 end)\n"
          "Mod.On('save.done', function() mon.level = 101 end)\n"
          "Mod.On('save.load', function() mon.hp = 10 end)\n"
          "Mod.OnFrame(function(t)\n"
          " if t == 1 then\n"
          "  assert(Game.ShowReward(627, 'Gift', nil, 1303))\n"
          "  assert(Game.ShowReward('pokedex', 'Gift', 'Dex'))\n"
          "  assert(Game.ShowReward({badge=7}, 'Gift'))\n"
          "  assert(Game.ShowReward({species=25}, 'Gift'))\n"
          "  assert(Game.ShowReward({width=2,height=1,rgba=string.char(0,0,0,0,1,2,3,255)}, 'Gift', nil, 0))\n"
          "  Game.HoldDirections(3)\n"
          "  assert(Game.SetWaterCurrent(3,16,26,1,2,4,32,16))\n"
          "  assert(Game.SetRadialLight(32,68,0x293456,string.rep(string.char(123),257)) and Game.SetRadialLight(0,0,0,''))\n"
          "  assert(Game.FieldReady() and Game.OpenPC() and Game.OpenStarterCase())\n"
          "  assert(Game.TakeStarterChoice() == 3 and Game.HealParty() and Game.GivePokedex())\n"
          "  assert(Mod.Storage.InStep()==nil and Mod.Storage.InStep()==false and Mod.Storage.InStep()==true)\n"
          "  assert(Game.StartFieldMoveCutIn(1) and not Game.StartFieldMoveCutIn(6))\n"
          "  assert(not Game.SetRegions and not Game.GetRegion and not Game.SyncRegionBadges)\n"
          "  assert(Mod.Field.setMapRoamers({{zone=900,species=243}}))\n"
          "  local index = Mod.Field.mapMarkers('test')\n"
          "  assert(#index==2 and index[1].zone==900 and index[2].x==44 and index[2].y==55)\n"
          "  assert(Mod.Field.setMapRegions({{id='kanto',name='Kanto',dex='kanto',flyMask=4}, {id='base',name='Unova',dex='unova',native=true,zones={389}},"
          "    {id='test',name='Test',zones={900,901},badges=64,"
          "    points={{zone=901,rank=3,focusedRank=1,destination=2,style=0,size=8,radius=5}},towns={{zone=900,x=2,z=3},{zone=901,x=12,z=16,visited=true}}}}))\n"
          "  assert(Mod.Field.regionState(2)==65 and Mod.Field.regionState(2,3)==65)\n"
          "  assert(Mod.Field.setMapRegions({}))\n"
          "  assert(Game.SetCustomFly(true) and Game.TakeFlyRequest() == 2)\n"
          "  assert(Game.RepelSteps() == 0 and Game.UseRepel(79) and not Game.UseRepel(4))\n"
          "  assert(Game.SetMoveReminder(true) and Game.SetMoveReminder(false))\n"
          "  assert(Game.PlaySound('HGSS:SEQ_1500') and Game.ChangeMusic('HGSS:SEQ_1001',4,7))\n"
          "  assert(Game.PlaySound(1351) and not Game.PlaySound(1010))\n"
          "  assert(Game.ChangeMusic(1010) and Game.FieldMusic()==1010 and Game.MusicBusy()==false)\n"
          "  assert(Game.SetPokedexRegions({'kanto', 'unova'}))\n"
          "  local daycare = Game.GetDaycare(true,2)\n"
          "  assert(daycare.name=='D' and daycare.species==132 and daycare.compatibility==20)\n"
          "  assert(Game.WithdrawDaycare(daycare.personality,daycare.price,true,2)==4 and Game.DeclineDaycareEgg())\n"
          "  assert(Game.GiveEgg(175) and Game.DaycareEggReady() and not Game.ReceiveDaycareEgg())\n"
          "  assert(Game.SeenSpeciesName(25) == 'Pikachu' and not Game.SeenSpeciesName(1))\n"
          "  assert(Game.DexSighting(143) and not Game.DexSighting(0))\n"
          "  assert(Game.DefineTrainer('Calvin',2,{{21,14,51,64,45,31,43},{10,7,19,33}},'Enough!',1,4) == 616)\n"
          "  assert(Game.DefineTrainer('Calvin',2,{{21,14,51,64,45,31,43,training={ivs={1,2,3,4,5,31},evs={255,0,0,0,0,0},nature=17,friendship=201,shiny=true}},{10,7,19,33}},'Enough!',1,4,true) == 617)\n"
          "  assert(Game.CopyTrainer('Blue',91,{1,2,3,4,4},{[17]='Hit!',[20]='Wait!',[1]='Enough!'}) == 618)\n"
          "  assert(Game.StartTrainerDuel(1,'Blue',103))\n"
          "  assert(Game.StartTrainerDuel(34,'Grunt',39,nil,{{3,37,345,188,202,36},{9,37,352,58,44,401},names={'Red','Rudy','Ariana','Archer','Petrel'}}))\n"
          "  assert(Game.StartTrainerDuel(491,'Red',100,2158))\n"
          "  assert(Game.GivePokemon(25, 20) == 'party' and Game.GivePokemon(25, 21) == 'box')\n"
          "  assert(Game.GivePokemon(25, 22) == nil)\n"
          "  assert(Game.AddPartyMember(25, 20))\n"
          "  assert(Game.MoveName(57) == 'Surf' and not Game.MoveName(0))\n"
          "  mon.ppUp1 = 3; assert(mon.ppUp1 == 3)\n"
          "  mon.ppUp1 = 0; assert(mon.ppUp1 == 0)\n"
          "  mon.level = 50; mon.hp = 17; p.money = 5000\n"
          "  assert(mon.level == 50 and mon.hp == 17 and p.money == 5000)\n"
          "  local bag = Game.GetInventory()\n"
          "  assert(bag:Add(4, 2) and bag:Count(4) == 3)\n"
          "  assert(bag:Remove(4) and bag:Count(4) == 2)\n"
          "  assert(not bag:Remove(4, 3) and bag:Count(4) == 2)\n"
          "  assert(bag:Remove(4, 2) and bag:Count(4) == 0)\n"
          "  assert(Game.ShowMessage('Hello') and Game.Ask('Yes?',7) == 31)\n"
          "  assert(mon:Release())\n"
          " else\n"
          "  assert(not mon:IsValid() and not mon.hp and not mon:Release())\n"
          "  Mod.GetString('done')\n"
          " end\n"
          "end)", f);
    CHECK(!fclose(f));
    bw_lua_tick();
    CHECK(bw_lua_eval(0, "assert(Mod.Game.PlayCry(144) and not Mod.Game.PlayCry(0))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.FieldTimer(17123,2,8))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.FieldTimer(1,9,8)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.RecordBoard('Title','Subtitle',{})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.RecordBoard('Title','Subtitle',{{label=string.rep('x',32)}})"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.RecordBoard('Title','Subtitle',"
                         "{{label='Singles',value='02:51.23',status='Received',item=252}})==2)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.RecordBoard('Title','Subtitle',{{}}, {'Missing'})"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.RecordBoard('Title','Subtitle',"
                         "{{label='Singles',value='02:51.23',status='Up-Grade',item=252,claimed=true,"
                         "bonusItem=50,bonus='Under 15:00'}},{'Course','Best','Clear','Bonus'})==2)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.FieldOverlay(string.rep(string.char(0), 512*12), true))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.FieldOverlay(''))"));
    CHECK(bw_lua_eval(0, "local w=Mod.Game.WildEncounters(); assert(w.grass.rate==21 and #w.grass.slots==12 and not w.surf);"
        "local a,b=w.grass.slots[1],w.grass.slots[12]; assert(a.species==25 and a.form==2 and a.minLevel==5 and a.share==20);"
        "assert(b.species==16 and b.form==0 and b.minLevel==2 and b.maxLevel==4 and b.share==1);"
        "assert(w.fishing.slots[1].share==40)"));
    CHECK(bw_lua_eval(0, "local s=Mod.Game.WildEncounters(665).fishing.slots;"
        "assert(s[1].share==50 and s[2].share==25 and s[4].share==5 and s[5].share==5)"));
    CHECK(bw_lua_eval(0, "local x,z,se=Mod.Game.StartWildSpot('fishing',3,8,6); assert(x==12 and z==34 and se==1749)"));
    CHECK(bw_lua_eval(0, "local on,x,y=Mod.Game.WildSpotActive(); assert(on and x==.25 and y==-.04); Mod.Game.StopWildSpot()"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.WildGround()=='floor')"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildSpot('sky')"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.SpeciesAbility(25,0,1)=='Static' and not Mod.Game.SpeciesAbility(25,0,2))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.PlaceName(391)=='Route 1')"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.ClockHour() == 21)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.ClockDay() == 739000)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.ClockWeekday() == 3)"));
    CHECK(bw_lua_eval(0, "local p=Mod.Game.GetCameraTarget() assert(p.fineX == 7.75 and p.fineZ == 5.25)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.FieldOverlay('x')"));
    CHECK(!bw_lua_eval(0, "Mod.Game.FieldOverlay(string.rep('x', 513*12))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(649, 1, 65536)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.StartWildBattle(649, 100))"));
    CHECK(bw_lua_eval(0, "assert(not Mod.Game.StartWildBattle(649, 1, 1143))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(0, 1)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(65536, 1)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(649, 0)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(649, 101)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle('649', 1)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.StartWildBattle(649, 1.5)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.TextInput('Name?') == 32)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.TextInput('Name?', 11)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.TextInput('Name?', 10, 3)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.Choose('Floor?', {'B1','F1','F2'}, 2) == 33)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.TakeChoice(33) == 3)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Choose('Floor?', {})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Choose('Floor?', {'F1'}, 2)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Choose('Floor?', {'F1', 42})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Choose('Floor?', {'F1\\0F2'})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Choose('Floor?', {string.rep('x', 506)})"));
    CHECK(bw_lua_eval(0, "local G=Mod.Game; assert(G.OpenShop() and G.OpenShop('buy') and G.OpenShop('sell'))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.OpenShop('other')"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.Warp(391,4,5,3,-2))"));
    CHECK(bw_lua_eval(0, "local ok,why=Mod.Game.Warp(455,4,5,3); assert(not ok and why=='unavailable')"));
    CHECK(bw_lua_eval(0, "local ok,why=Mod.Game.Warp(427,4,5,3); assert(not ok and why=='destination')"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Warp(391,4,5,4)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Warp(391,4,-1,3)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.Warp(391,4,5,3,32768)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.MoveProp(32,18,-1,0)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.MoveProp(10,5,10,64,128)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.FocusCamera(-1,4)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.FocusCamera(9,4,65536)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetTileCollision(9,4,'missing')"));
    CHECK(bw_lua_eval(0, "assert(tp(473))"));
    CHECK(!bw_lua_eval(0, "tp(455)") && strstr(bw_lua_log(0)->text, "field"));
    CHECK(!bw_lua_eval(0, "tp(427)") && strstr(bw_lua_log(0)->text, "unknown"));
    CHECK(!bw_lua_eval(0, "Mod.Field.setMapRegions({{id='../outside',name='A'}})"));
    CHECK(!bw_lua_eval(0, "Mod.Field.setMapRegions({{id='a',name='A',badges=256}})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.ShowReward({badge=8}, 'Gift')"));
    CHECK(!bw_lua_eval(0, "tp(-1)"));
    CHECK(!bw_lua_eval(0, "tp(65535)"));
    CHECK(!bw_lua_eval(0, "tp(1.5)"));
    CHECK(!bw_lua_eval(0, "tp('473')"));
    CHECK(sent == 1 && asked == 1 && released == 1 && money == 5000);
    CHECK(bw_lua_event_for(BW_EVENT_BATTLE_CODE, NULL, "objects") == 1);
    CHECK(bw_lua_event_for(BW_EVENT_BATTLE_CODE, NULL, "other") == 0);
    BwSaveBegin begin = {0};
    BwSaveDone end = {0};
    BwSaveLoad load = {0};
    begin.h.size = sizeof begin;
    end.h.size = sizeof end;
    load.h.size = sizeof load;
    bw_lua_event(BW_EVENT_SAVE_BEGIN, &begin.h);
    bw_lua_event(BW_EVENT_SAVE_DONE, &end.h);
    CHECK(hp == 17 && level == 50);
    CHECK(bw_lua_error(0) && strstr(bw_lua_error(0)->title, "save.done"));
    pid++;
    bw_lua_event(BW_EVENT_SAVE_LOAD, &load.h);
    bw_lua_tick();
    CHECK(done == 1 && released == 1 && hp == 17 && level == 50);
    bw_lua_stop(0);
    stops = 0;
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local A = require('scenario_kit.patrol'); local M = A.Move\n"
          "Mod.Game.OnZoneEnter(391,function(zone)\n"
          " local a=assert(A.SpawnNPC{id='guard',zone=zone,sprite=4,x=3,z=6})\n"
          " assert(a:Play(M.loop({M.right(1),M.wait(2),M.left(1)})))\n"
          "end)", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 25; ++i) bw_lua_tick();
    CHECK(active == 1 && frames > 2);
    int before = frames;
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local M=require('scenario_kit.patrol').Move; M.loop({M.up(1)})", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 12; ++i) bw_lua_tick();
    CHECK(frames > before && active == 1 && stops == 0 && bw_lua_error(0));
    bw_lua_stop(0);
    CHECK(stops == 1 && !bw_lua_error(0));
    frames = 0;
    once = 1;
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local A = require('scenario_kit.patrol'); local M = A.Move\n"
          "Mod.Game.OnZoneEnter(391,function(zone)\n"
          " local a=assert(A.SpawnNPC{id='guard',zone=zone,sprite=4,x=3,z=6})\n"
          " Mod.Game.HoldDirections()\n"
          " assert(a:Play(M.sequence({M.down(2)})))\n"
          "end)", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 100; ++i) bw_lua_tick();
    CHECK(holds == 2 && frames == 2 && actors[1].z == 8 && !bw_lua_error(0));
    bw_lua_stop(0);
    CHECK(stops == 2);
    once = 0;
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local G = require('scenario_kit.patrol'); local M = G.Move\n"
          "local a,b,n,t,ms,ss=nil,nil,nil,0,0,0\n"
          "Mod.OnFrame(function() t=t+1\n"
          " if t==1 then\n"
          "  a=assert(G.SpawnNPC{id='a',zone=391,sprite=4,x=7,z=6})\n"
          "  b=assert(G.SpawnNPC{id='b',zone=391,sprite=1,x=2,z=4})\n"
          "  n=assert(G.ControlNPC('c',G.ListNPCs()[3].object))\n"
          "  assert(n:Face(2) and n:Inspect().dir==2 and not n:Snapshot())\n"
          "  assert(a:Run(3,2) and b:Play(M.sequence{M.down(1),M.wait(2)}))\n"
          "  assert(b:Pause() and G.GetNPC('b')==b)\n"
          "  a:On('movement.done',function(_,r) assert(r=='blocked'); ms=ms+1 end)\n"
          "  a:On('sequence.done',function(_,r) assert(r=='blocked'); ss=ss+1 end)\n"
          " elseif t==4 then\n"
          "  assert(a:Inspect().x==8 and b:Inspect().z==4 and b:Resume())\n"
          "  assert(not a:Teleport(9,4) and a:Teleport(5,5) and a:Face(3))\n"
          "  assert(Mod.Storage.Store(a:Snapshot()) and a:Stop() and not a:IsValid())\n"
          "  local restored=assert(G.RestoreNPC(Mod.Storage.Load()))\n"
          "  assert(restored:Inspect().x==5 and restored:Inspect().dir==3 and not a:Stop())\n"
          " elseif t==10 then\n"
          "  assert(ms==1 and ss==1 and b:Inspect().state=='done' and b:Inspect().z==5)\n"
          "  Mod.GetString('done')\n"
          " elseif t==11 then assert(not b:IsValid() and not n:Face(0)); Mod.GetString('done')\n"
          "  a=assert(G.RestoreNPC(Mod.Storage.Load()))\n"
          " elseif t==12 then assert(not a:IsValid()); Mod.GetString('done') end\n"
          "end)", f);
    CHECK(!fclose(f));
    for (int i = 0; i < 10; ++i) bw_lua_tick();
    CHECK(done == 2 && active == 3 && native && !bw_lua_error(0));
    CHECK(bw_lua_eval(0, "local n=Mod.Loaded['scenario_kit.patrol'].GetNPC('c'); assert(n:Despawn() and not n:IsValid() "
                         "and not Mod.Loaded['scenario_kit.patrol'].GetNPC('c') and not n:Despawn())"));
    CHECK(active == 2);
    field_busy = 1;
    CHECK(bw_lua_eval(0, "local ok,why=Mod.Loaded['scenario_kit.patrol'].DespawnNPC(12); assert(not ok and why=='busy')"));
    field_busy = 0;
    CHECK(bw_lua_eval(0, "assert(Mod.Loaded['scenario_kit.patrol'].DespawnNPC(12))"));
    CHECK(!bw_lua_eval(0, "Mod.Loaded['scenario_kit.patrol'].DespawnNPC(-1)"));
    CHECK(bw_lua_event(BW_EVENT_SAVE_LOAD, NULL));
    bw_lua_event(BW_EVENT_SAVE_LOAD, &load.h);
    CHECK(!active && !native);
    bw_lua_tick();
    CHECK(done == 3 && active == 1 && !bw_lua_error(0));
    map++;
    bw_lua_tick();
    CHECK(done == 4 && !bw_lua_error(0));
    f = fopen("main.lua", "wb");
    CHECK(f && fputs("assert(not require('scenario_kit.patrol').GetNPC('b'))", f) >= 0 && !fclose(f));
    for (int i = 0; i < 12; ++i) bw_lua_tick();
    CHECK(!active && !native && stops == 4 && !bw_lua_error(0));
    bw_lua_stop(0);
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local retry = true\n"
          "Mod.Game.OnZoneEnter(391, function(zone)\n"
          " assert(zone == 391)\n"
          " Mod.GetString('done')\n"
          " if retry then retry = false; return false end\n"
          "end)\n"
          "Mod.Game.OnZoneEnter(390, function() Mod.GetString('done') end)", f);
    CHECK(!fclose(f));
    done = 0;
    bw_lua_tick(); /* Unregistered zone 392. */
    map = 391;
    field_busy = 1;
    bw_lua_tick();
    CHECK(!done && !bw_lua_error(0));
    field_busy = 0;
    empty_zone = 1;
    for (int i = 0; i < 4; ++i) bw_lua_tick();
    CHECK(done == 2 && !bw_lua_error(0));
    field_busy = 1;
    bw_lua_tick();
    field_busy = 0;
    bw_lua_tick();
    CHECK(done == 2);
    map = 390;
    bw_lua_tick();
    CHECK(done == 3);
    map = 391;
    bw_lua_tick();
    CHECK(done == 4);
    bw_lua_event(BW_EVENT_SAVE_LOAD, &load.h);
    bw_lua_tick();
    bw_lua_tick();
    CHECK(done == 5 && !bw_lua_error(0));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.Warp(391,4,5,3,-2))"));
    field_busy = 1;
    bw_lua_tick();
    CHECK(done == 5);
    field_busy = 0;
    bw_lua_tick();
    bw_lua_tick();
    CHECK(done == 6 && !bw_lua_error(0));
    bw_lua_stop(0);
    /* Stop the loop on collision, then retry the blocked tile in a one-shot route. */
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local G = require('scenario_kit.patrol'); local M = G.Move\n"
          "Mod.Game.OnZoneEnter(391, function(zone)\n"
          " local a=assert(G.SpawnNPC{id='iris',zone=zone,sprite=4,x=7,z=6})\n"
          " local loop=M.loop{M.right(2),M.left(2)}\n"
          " local moves=0\n"
          " a:On('movement.done', function(_,result,step)\n"
          "  moves=moves+1; assert(step==1)\n"
          "  if moves==1 then assert(result=='blocked')\n"
          "  else assert(result=='done' and moves==2) end\n"
          " end)\n"
          " a:On('sequence.done', function(_,result)\n"
          "  if moves==1 then\n"
          "   assert(result=='blocked' and a:Inspect().x==8)\n"
          "   assert(a:Play(M.sequence{M.right(1)}, {onBlocked='wait'}))\n"
          "  else assert(result=='done' and a:Inspect().x==9); Mod.GetString('done') end\n"
          " end)\n"
          " assert(a:Play(loop, {onBlocked='stop'}))\n"
          "end)", f);
    CHECK(!fclose(f));
    step_attempts = done = 0;
    for (int i = 0; i < 4; ++i) bw_lua_tick();
    CHECK(step_attempts == 3 && actors[1].x == 8 && !bw_lua_error(0));
    for (int i = 0; i < 14; ++i) bw_lua_tick();
    CHECK(step_attempts == 3 && !done);
    bw_lua_tick();
    CHECK(step_attempts == 4 && !done);
    path_open = 1;
    for (int i = 0; i < 14; ++i) bw_lua_tick();
    CHECK(step_attempts == 4 && actors[1].x == 8);
    bw_lua_tick();
    CHECK(step_attempts == 5 && actors[1].x == 9);
    bw_lua_tick();
    CHECK(done == 1 && !bw_lua_error(0));
    bw_lua_stop(0);
    /* The private hooks use the same bridge as the game. A second search
     * during a conversation consumes A without queuing a second script. */
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local Q=require('scenario_kit.quest')\n"
          "assert(Q==require('scenario_kit.quest'))\n"
          "Q.state{fields={won='boolean',n='number',parcel='string'}}\n"
          "Q.define{id='survey',title='Survey',description='Go outside',start={zone=5},\n"
          " objectives={{id='walk',kind='obtainItem',item=8,count=2,text='Walk'}},\n"
          " turnIn=Q.map(5):npc(1),reward={kind='item',item=9,title='Gift'},\n"
          " read=function() end,write=function() end}\n"
          "Q.register()\n"
          "local lab=Q.map(391)\n"
          "lab:onInteract(9,4,function(e)\n"
          " assert(e.x==9 and e.y==2 and e.z==4 and e.dir==3 and e.zone==391)\n"
          " assert(lab:npc(12):sightDistance(6)==6)\n"
          " local d,why=lab:npc(12):sightDistance(6,2); assert(not d and why=='unseen')\n"
          " assert(Mod.Game.MoveProp(32,18.65,31.5,19.25))\n"
          " assert(Mod.Game.MoveProp(10.5,5.5,10.5,64,0.6))\n"
          " assert(Mod.Game.FocusCamera(9,4,15))\n"
          " local p=Mod.Game.GetCameraTarget()\n"
          " assert(p.owned and p.remaining==12 and p.x==7 and p.z==5 and Mod.Game.FollowPlayer())\n"
          " assert(Mod.Game.TileCollision(9,4,2)==6)\n"
          " assert(Mod.Game.GetPlayerFacing()==3)\n"
          " assert(Mod.Game.SetTileCollision(9,4,'open'))\n"
          " assert(Mod.Game.SetTileCollision(9,4,'default'))\n"
          " assert(Mod.Game.SetTileBlocked(9,4,false))\n"
          " local ok,err=Mod.Game.SetTileBlocked(9,4,true); assert(not ok and err=='full')\n"
          " Mod.Session.read=(Mod.Session.read or 0)+1\n"
          "end,function(e) return e.dir==3 end)\n"
          "lab:npc(12):visibleWhen(function() return false end)\n"
          "lab:npc(0):onTalk(function() Q.say('Hello'); Mod.GetString('done') end)\n"
          "Mod.OnFrame(function() Mod.Session.frames=(Mod.Session.frames or 0)+1 end)", f);
    CHECK(!fclose(f));
    stored = done = sent = 0;
    bw_lua_tick();
    CHECK(bw_lua_eval(0, "local d=Mod.Loaded['scenario_kit.quest'].data; d.won=false; d.n=3; d.parcel='a:b'"));
    bw_lua_event(BW_EVENT_SAVE_BEGIN, &begin.h);
    CHECK(stored > 2);
    CHECK(bw_lua_eval(0, "local d=Mod.Loaded['scenario_kit.quest'].data; d.won=true; d.n=nil; d.parcel=''"));
    bw_lua_event(BW_EVENT_SAVE_LOAD, &load.h);
    CHECK(bw_lua_eval(0, "local d=Mod.Loaded['scenario_kit.quest'].data; assert(d.won==false and d.n==3 and d.parcel=='a:b')"));
    BwNpcTalk talk = {.h={sizeof talk, LUA_NPC_HIDE}, .zone=391, .object_id=12};
    CHECK(bw_lua_event(LUA_NPC_HIDE, &talk.h));
    talk.object_id = 0;
    CHECK(!bw_lua_event(LUA_NPC_HIDE, &talk.h));
    talk.zone++;
    CHECK(!bw_lua_event(LUA_NPC_INTERACT, &talk.h));
    talk.zone--;
    CHECK(bw_lua_event(LUA_NPC_INTERACT, &talk.h));
    CHECK(bw_lua_event(LUA_NPC_INTERACT, &talk.h));
    bw_lua_tick();
    CHECK(sent == 1 && !done);
    BwMenuOpen menu = {.h={sizeof menu, BW_EVENT_MENU_OPEN}};
    CHECK(bw_lua_event(BW_EVENT_MENU_OPEN, &menu.h));
    bw_lua_tick();
    CHECK(sent == 1 && done == 1 && !bw_lua_error(0));
    CHECK(!bw_lua_event(BW_EVENT_MENU_OPEN, &menu.h));
    CHECK(bw_lua_eval(0, "local p=Mod.Published('quests')[1]; assert(p.source=='objects' and "
                          "p.data:sub(1,3)=='QJ1' and p.data:find('Survey'))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.frames==3 and not Mod.Loaded['scenario_kit.quest'].active())"));
    BwPlayerStep tile = {.h={sizeof tile, LUA_TILE_INTERACT}, .zone=391, .x=9, .y=2, .z=4};
    CHECK(!bw_lua_event(LUA_TILE_INTERACT, &talk.h)); /* wrong payload */
    CHECK(!bw_lua_event(LUA_TILE_INTERACT, &tile.h)); /* guard */
    tile.dir = 3;
    tile.x = 8;
    CHECK(!bw_lua_event(LUA_TILE_INTERACT, &tile.h));
    tile.x = 9;
    tile.zone++;
    CHECK(!bw_lua_event(LUA_TILE_INTERACT, &tile.h));
    tile.zone--;
    CHECK(bw_lua_event(LUA_TILE_INTERACT, &tile.h));
    CHECK(bw_lua_event(LUA_TILE_INTERACT, &tile.h));
    bw_lua_tick();
    CHECK(!bw_lua_error(0));
    CHECK(!bw_lua_eval(0, "Mod.Game.CopyTrainer('Blue',91,{1},{[17]='No defeat'})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.CopyTrainer('Blue',91,{1},{string.rep('x',257)})"));
    CHECK(!bw_lua_eval(0, "Mod.Game.DefineTrainer('Calvin',2,{{21,14,51,64}},'Enough!',1,4,true)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.SetLook(0,'abcdefgz',45) and Mod.Game.SetLook(2,'',0)==false)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.LookShown()==true)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.SetLook(1,'')==false)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetLook(3,'')"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetLook(0,'abcde')"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetLook(0,'',65536)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetRadialLight(80,40,0,string.rep('a',257))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetRadialLight(1,2,0)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetRadialLight(0,0,0,string.rep('a',257))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetWaterCurrent(1,1,1,1,1)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetRadialLight(1,2,0,'short')"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetRadialLight(1,2,0,string.rep('a',257),256)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetRadialLight(1,2,0,string.rep('a',257),0,-257)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.SetRadialLight(7,20,0,string.rep(string.char(123),257),12,-17))"));
    CHECK(bw_lua_eval(0, "assert(Mod.Game.SetRadialLight(1,2,0,string.rep(string.char(123),257)))"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetWaterCurrent(1,1,1,1,1,0)"));
    CHECK(!bw_lua_eval(0, "Mod.Game.SetWaterCurrent(1,1,1,1,1,3,12,16)"));
    CHECK(!bw_lua_eval(0, "Mod.Loaded['scenario_kit.quest'].map(391):onInteract(9,4,function() end)"));
    CHECK(!bw_lua_eval(0, "Mod.Loaded['scenario_kit.quest'].map(391):onInteract(-1,4,function() end)"));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.read==1 and not Mod.Loaded['scenario_kit.quest'].active())"));
    bw_lua_stop(0);
    CHECK(!remove("main.lua"));
    /* Exercise blocked recovery through the restricted Lua environment.
     * Save handlers must not run while decoding failed, and retrying an
     * intact file must re-enable normal frame and save callbacks. */
    f = fopen("main.lua", "wb");
    CHECK(f);
    fputs("local Q=require('scenario_kit.quest')\n"
          "Q.state{fields={n='number'}}\n"
          "Mod.OnFrame(function() Mod.Session.ran=true end)\n", f);
    CHECK(!fclose(f));
    failed_saves = 0;
    memcpy(storage, "Q1x", 3);
    stored = 3;
    bw_lua_tick();
    CHECK(recovery_prompts == 1 && !bw_lua_error(0));
    CHECK(bw_lua_eval(0, "assert(not Mod.Session.ran and not Mod.Session._questLoaded)"));
    bw_lua_event(BW_EVENT_SAVE_BEGIN, &begin.h);
    CHECK(failed_saves == 1 && stored == 3);
    memcpy(storage, "Q1\001\000n\001\0008", 8);
    stored = 8;
    BwConfirmDone answer = {.h={sizeof answer, BW_EVENT_CONFIRM_DONE}, .ticket=94, .tag=1, .answer=1};
    bw_lua_event(BW_EVENT_CONFIRM_DONE, &answer.h);
    bw_lua_tick();
    CHECK(!bw_lua_error(0));
    CHECK(bw_lua_eval(0, "assert(Mod.Session.ran and Mod.Session.n==8)"));
    bw_lua_event(BW_EVENT_SAVE_BEGIN, &begin.h);
    CHECK(failed_saves == 1 && stored == 8);
    bw_lua_stop(0);
    CHECK(!remove("main.lua"));
    return 0;
}
