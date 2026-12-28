#pragma once
#include "json_read.h"

#define BW_MOD_JSON "eidos_mod.json"
#define BW_MOD_TXT "eidos_mod.txt"

/* Both formats feed the same field consumers. Pointers returned by next
 * remain valid until the next call. JSON strings are not line-parsed. */
typedef struct {
    char *data;
    BwJson object, array;
    const char *cursor, *item;
    char key[96], value[1024];
} BwModFile;

/* 1 changed, 0 unchanged, -1 unreadable, -2 removed. */
int bw_mod_file_changed(const char *root, const char *json, const char *text);
int bw_mod_file_open(BwModFile *file, const char *root);
int bw_mod_file_next(BwModFile *file, const char **key, const char **value);
void bw_mod_file_close(BwModFile *file);
