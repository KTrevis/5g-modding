#ifndef BW_LUA_IMPORTS_H
#define BW_LUA_IMPORTS_H

#include "json_read.h"
#include <string.h>

/* A minimum compatible release has exactly three decimal components.
 * Bound each component so comparison needs no allocation or overflow. */
static inline int bw_lua_release(const char *s, unsigned parts[3])
{
    for (int i = 0; i < 3; ++i) {
        if (*s < '0' || *s > '9' || (*s == '0' && s[1] >= '0' && s[1] <= '9')) return 0;
        unsigned n = 0;
        do {
            n = n * 10 + (*s++ - '0');
            if (n > 65535) return 0;
        } while (*s >= '0' && *s <= '9');
        parts[i] = n;
        if (i < 2 && *s++ != '.') return 0;
    }
    return !*s;
}

static inline int bw_lua_imports_valid(BwJson imports)
{
    if (bw_json_kind(imports) != BW_JSON_OBJECT) return 0;
    BwJson k, v;
    const char *cursor = NULL;
    while (bw_json_next(imports, &cursor, &k, &v)) {
        char id[65], version[20];
        unsigned parts[3];
        if (bw_json_string(k, id, sizeof id) || !*id || id[0] == '.' ||
            id[strspn(id, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-")] ||
            bw_json_string(v, version, sizeof version) ||
            (strcmp(version, "*") && !bw_lua_release(version, parts))) return 0;
    }
    return 1;
}
#endif
