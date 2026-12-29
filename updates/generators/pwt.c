#include "input.h"

static u32 word(const u8 *p) {
    u32 value;
    memcpy(&value, p, sizeof(value));
    return value;
}

// Black 2 / White 2, NitroFS 418 (a/0/7/1). A trainer has eight
// consecutive members. Sizes repeat, so select by the signed member ID.
int generate(const u8 *p, u32 size, u8 *out, u32 cap) {
    const u8 *end = p + size;
    u32 len, n;
    const u8 *selector = take(&p, end, &len);
    if (!selector || len != 4) return 0;
    u32 i = word(selector);
    const u8 *bank = take(&p, end, &n);
    if (!bank || i >= 1504 || n < 28 + 1504 * 8 + 16 ||
        memcmp(bank, "NARC", 4) || memcmp(bank + 16, "BTAF", 4) ||
        word(bank + 24) != 1504) return 0;
    u32 fat = word(bank + 20);
    if (fat < 12 + 1504 * 8 || fat > n - 32 ||
        memcmp(bank + 16 + fat, "BTNF", 4)) return 0;
    u32 names = word(bank + 20 + fat);
    if (names < 8 || names > n - 24 - fat ||
        memcmp(bank + 16 + fat + names, "GMIF", 4)) return 0;
    u32 data = 24 + fat + names;
    u32 start = word(bank + 28 + i * 8), stop = word(bank + 32 + i * 8);
    if (start >= stop || stop > n - data || stop - start != cap) return 0;
    memcpy(out, bank + data + start, cap);
    return cap;
}
