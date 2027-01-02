/* Exercise the generated menu bank mode and both message storage paths
 * with the last string ending exactly at the archive boundary. */
#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include "msgdata.c"
#include "strbuf.c"

u8 g_Byte_02146A54;
char MSGDATA_AllocSite[] = "text";
struct StrbufStatics sStrbufStatics = {0xffff};
static u32 section[1 + 2 * (MESSAGE_ID + 1) + 1], cursor, seeks, scratch;

int ARC_TOOL_SeekHandle(struct FSFile *file, u32 pos)
{
    ++seeks;
    assert(pos <= sizeof section);
    cursor = pos;
    return 1;
}

void ARC_TOOL_ReadHandle(struct ArcHandleRaw *file, u32 size, void *dest)
{
    assert(size <= sizeof section - cursor);
    memcpy(dest, (u8 *)section + cursor, size);
    cursor += size;
}

void *GFL_HEAP_Alloc(u32 id, u32 size, int clear, const char *site, u16 tag) {
    if (tag == 0xd6) ++scratch;
    return calloc(1, size);
}
u32 GFL_HEAP_Free(void *p) { free(p); return 1; }
void MI_CpuCopy8(const void *src, void *dest, u32 size) { memcpy(dest, src, size); }

int main(void)
{
    struct MsgFile file = {.langCount = 1, .count = MESSAGE_ID + 1, .size = sizeof section};
    struct MsgBank bank = {.file = &file, .stream = &file, .base = section};
    struct MsgEntry *entry = (struct MsgEntry *)(section + 1) + MESSAGE_ID;
    u16 key = (MESSAGE_ID + 3) * 0x2983u & 0xffff;
    u16 units[] = {'A' ^ key, (u16)(0xffff ^ ((key << 3) | (key >> 13)))};
    const u32 offset = sizeof section - sizeof units;
    memcpy((u8 *)section + offset, units, sizeof units);
    /* Reopening a menu must not seek or allocate a decryption buffer. */
    bank.resident = MENU_RESIDENT;
    *entry = (struct MsgEntry){.offset = offset, .length = 2};
    for (int open = 0; open < 16; ++open) {
        struct Strbuf *label = MSGDATA_AllocString(&bank, MESSAGE_ID);
        assert(label->length == 1 && label->chars[0] == 'A');
        assert(!scratch && !seeks);
        STRBUF_Delete(label);
    }
    for (bank.resident = 0; bank.resident <= 1; ++bank.resident) {
        *entry = (struct MsgEntry){.offset = offset, .length = 2};
        struct Strbuf *s = MSGDATA_AllocString(&bank, MESSAGE_ID);
        assert(s->length == 1 && s->chars[0] == 'A');
        entry->offset++;
        MSGDATA_ReadString(&bank, MESSAGE_ID, s);
        assert(!s->length);
        STRBUF_Delete(s);
        entry->offset = 0x70000000;
        s = MSGDATA_AllocString(&bank, MESSAGE_ID);
        assert(!s->length);
        STRBUF_Delete(s);
        /* Reject a truncated last entry without poisoning the next read. */
        entry->offset = offset;
        entry->length = 0xffff;
        s = MSGDATA_AllocString(&bank, MESSAGE_ID);
        assert(!s->length);
        STRBUF_Delete(s);
        entry->length = 0;
        s = MSGDATA_AllocString(&bank, MESSAGE_ID);
        assert(!s->length);
        STRBUF_Delete(s);
        entry->length = 2;
        s = MSGDATA_AllocString(&bank, MESSAGE_ID);
        assert(s->length == 1 && s->chars[0] == 'A');
        STRBUF_Delete(s);
    }
}
