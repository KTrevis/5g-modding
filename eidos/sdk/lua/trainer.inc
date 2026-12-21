/* A scripted single battle needs its own native record before the field
 * chooses the intro. Append to this mod's in-memory VFS layer only. */
#include "port.h"
#include "vfs_msg.h"

static u8 *trainer_member(const char *path, u32 index, u32 extra, u32 *size)
{
    BwArcFile arc;
    if (bw_arc_open(&arc, path)) return NULL;
    long n = bw_arc_member_size(&arc, index);
    u8 *buf = n > 0 && n <= 1024 * 1024 ? malloc(n + extra) : NULL;
    if (buf && bw_arc_read_member(&arc, index, buf, n) != n) {
        free(buf);
        buf = NULL;
    }
    bw_arc_close(&arc);
    if (buf) *size = (u32)n;
    return buf;
}

static u8 *trainer_line(u32 bank, u32 index, const char *text, u32 limit, u32 *size)
{
    u32 len;
    u8 *base = trainer_member("a/0/0/2", bank, 0, &len), *built = NULL;
    if (!base) return NULL;
    u16 units[128];
    BwMsgLine line = { index, units, bw_mod_message_encode(text, units, limit) };
    BwMsgLines lines = { &line, 1, 1 };
    const BwMsgLines *mods[] = { &lines };
    if (line.len) bw_msg_merge(base, len, mods, 1, &built, size);
    free(base);
    return built;
}

static int lua_define_trainer(const char *root, const BwLuaTrainer *t)
{
    if (!root || !*root || !t->count || t->count > 6 || !t->type || t->type > 104 ||
        t->name[sizeof(t->name)-1] || t->defeat[sizeof(t->defeat)-1] || t->ai > 7)
        return 0;
    /* TR_TOOL_BuildParty type 1, with four move slots. Keep ability IDs
     * in the Lua battle event, the native field encodes slots instead. */
    u8 record[20] = {1, t->type, 0, t->count, [12] = t->ai, [17] = t->rate};
    u16 party[6][8] = {{0}};
    for (u32 i = 0; i < t->count; i++) {
        const u16 *mon = t->party[i];
        if (!mon[0] || mon[0] > bw_limit_get(BW_PORT_LIMIT_SPECIES_LAST) ||
            !mon[1] || mon[1] > 100 || !mon[2]) return 0;
        party[i][1] = mon[1];
        party[i][2] = mon[0];
        for (u32 k = 0; k < 4; k++) {
            if (mon[k+2] > bw_limit_get(BW_PORT_LIMIT_MOVE_LAST)) return 0;
            party[i][4+k] = mon[k+2];
        }
    }
    BwArcFile arc;
    if (bw_arc_open(&arc, "a/0/9/2")) return 0;
    u32 id = arc.count;
    bw_arc_close(&arc);
    if (id < 1 || id >= 1300 || bw_arc_open(&arc, "a/0/9/3")) return 0;
    u32 parties = arc.count;
    bw_arc_close(&arc);
    if (id != parties) return 0;

    /* Native trainer speech uses byte offsets into (trainer, kind) pairs.
     * Each pair's ordinal is its line in bank 189. Preserve all old rows. */
    u32 pos = 0, size = 0, names_size = 0, speech_size = 0;
    u8 *offsets = trainer_member("a/0/9/1", 0, 2, &size);
    u8 *pairs = trainer_member("a/0/9/0", 0, 4, &pos);
    u8 *names = NULL, *speech = NULL;
    int result = 0;
    if (!offsets || !pairs || size != id*2 || pos%4 || pos > 65531) goto done;
    offsets[size] = (u8)pos;
    offsets[size+1] = (u8)(pos >> 8);
    pairs[pos] = (u8)id;
    pairs[pos+1] = (u8)(id >> 8);
    pairs[pos+2] = 1; /* defeat */
    pairs[pos+3] = 0;
    names = trainer_line(190, id, t->name, 15, &names_size);
    speech = trainer_line(189, pos/4, t->defeat, 127, &speech_size);
    if (!names || !speech) goto done;
    const BwVfsMember members[] = {
        {"a/0/0/2", 190, names, names_size},
        {"a/0/0/2", 189, speech, speech_size},
        {"a/0/9/0", 0, pairs, pos+4},
        {"a/0/9/1", 0, offsets, size+2},
        {"a/0/9/3", id, party, t->count*sizeof(party[0])},
        {"a/0/9/2", id, record, sizeof record},
    };
    if (bw_vfs_mem_set_many(root, members, sizeof members / sizeof members[0])) goto done;
    bw_vfs_flush_path("a/0/0/2");
    bw_vfs_flush_path("a/0/9/0");
    bw_vfs_flush_path("a/0/9/1");
    bw_vfs_flush_path("a/0/9/2");
    bw_vfs_flush_path("a/0/9/3");
    result = (int)id;
done:
    free(offsets);
    free(pairs);
    free(names);
    free(speech);
    return result;
}
