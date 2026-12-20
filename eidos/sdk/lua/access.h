#pragma once
#include "game.h"
#include "mod_state.h"
#include "bw_limits.h"

/* Adapter shared by the native loader, wasm module and mock-host tests.
 * Reacquire the slot on each use. A slot handle alone survives a party
 * reorder, so also check the personality before touching the record. */
static int lua_access(const BwModHost *host, int id, BwLuaRequest *r, char *bytes)
{
    const BwModState *s = host->state;
    const BwModServices *svc = host->services;
    u32 value;
    switch (id) {
    case LUA_POSITION:
        return s->player_pos && !s->player_pos(r->position, r->position + 1, r->position + 2);
    case LUA_PLAYER_NAME:
        if (!svc->player_name) return 0;
        r->result = svc->player_name(bytes, LUA_TEXT_CAP);
        return (u64)r->result < LUA_TEXT_CAP;
    case LUA_TEXT_INPUT:
        if (!svc->text_input || !bytes || r->args[0] < 2 || r->args[0] > LUA_TEXT_CAP ||
            bytes[r->args[0]-1] || r->args[1] < 1 || r->args[1] > 10 ||
            (u64)r->args[2] > BW_TEXT_INPUT_LINK ||
            svc->text_input(bytes, (u32)r->args[1], (u32)r->args[2], &value)) return 0;
        r->result = value;
        return 1;
    case LUA_MESSAGE:
    case LUA_ASK:
        if (!bytes || r->args[0] < 2 || r->args[0] > LUA_TEXT_CAP || bytes[r->args[0]-1]) return 0;
        if (id == LUA_MESSAGE) {
            if (!svc->message) return 0;
            svc->message(bytes);
            r->result = 0;
        } else {
            if (!svc->confirm_ask || svc->confirm_ask(bytes, (u32)r->args[1], &value)) return 0;
            r->result = value;
        }
        return 1;
    }
    BwMonRef mon = r->mon.ref;
    int (*get)(BwMonRef, u32, u32 *);
    int (*set)(BwMonRef, u32, u32);
    switch (mon.place) {
    case BW_MON_PARTY:
        if (!s->party_ref || mon.slot >= 6 || s->party_ref(mon.slot, &mon)) return 0;
        get = s->party_get;
        set = s->party_set;
        break;
    case BW_MON_BOX:
        if (!s->box_ref || !s->box_count || mon.box >= s->box_count() || mon.slot >= 30 ||
            s->box_ref(mon.box, mon.slot, &mon)) return 0;
        get = s->box_get;
        set = s->box_set;
        break;
    case BW_MON_BATTLE:
        if (!s->battle_ref || mon.side > 1 || mon.slot >= 6 ||
            s->battle_ref(mon.side, mon.slot, &mon)) return 0;
        get = s->battle_get;
        set = s->battle_set;
        break;
    default:
        return 0;
    }
    if (!get || get(mon, BW_MON_FIELD_PERSONALITY, &value)) return 0;
    if (id == LUA_MON_REF) {
        r->mon = (BwLuaMon){mon, value};
        return 1;
    }
    if (value != r->mon.personality) return 0;
    u32 field = (u32)r->args[0];
    switch (id) {
    case LUA_MON_GET:
        if (get(mon, field, &value)) return 0;
        r->result = value;
        return 1;
    case LUA_MON_SET:
        if (!set) return 0;
        value = (u32)r->args[1];
        if (field == BW_MON_FIELD_ITEM && value > bw_limit_get(BW_PORT_LIMIT_ITEM_LAST)) return 0;
        if (field >= BW_MON_FIELD_MOVE1 && field <= BW_MON_FIELD_MOVE4 &&
            value > bw_limit_get(BW_PORT_LIMIT_MOVE_LAST)) return 0;
        if (field == BW_MON_FIELD_HP) {
            u32 max;
            if (get(mon, BW_MON_FIELD_MAX_HP, &max) || value > max) return 0;
        }
        r->result = set(mon, field, value);
        return 1;
    case LUA_MON_RELEASE:
        if (!s->mon_release) return 0;
        r->result = s->mon_release(mon);
        return 1;
    case LUA_TAKE_ITEM:
        if (!s->mon_take_item) return 0;
        r->result = s->mon_take_item(mon);
        return 1;
    case LUA_RECALC:
        if (!s->mon_recalc) return 0;
        r->result = s->mon_recalc(mon);
        return 1;
    case LUA_TO_BOX:
        if (r->args[0] < 0 && s->mon_to_box) r->result = s->mon_to_box(mon);
        else if (s->mon_to_box_n && s->box_count && field < s->box_count())
            r->result = s->mon_to_box_n(mon, field);
        else return 0;
        return 1;
    case LUA_WITHDRAW:
        if (mon.place != BW_MON_BOX || !s->mon_from_box) return 0;
        r->result = s->mon_from_box(mon.box, mon.slot);
        return 1;
    default:
        return 0;
    }
}
