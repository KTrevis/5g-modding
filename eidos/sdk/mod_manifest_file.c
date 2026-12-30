#include "mod_manifest_file.h"
#include "lua_imports.h"
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int read_manifest_file(BwModFile *f, const char *root, const char *name)
{
    char path[1200];
    int n = snprintf(path, sizeof path, "%s/%s", root, name);
    if (n < 0 || (size_t)n >= sizeof path) return -1;
    FILE *fp = fopen(path, "rb");
    if (!fp) return errno == ENOENT ? 0 : -1;
    long len;
    if (fseek(fp, 0, SEEK_END) || (len = ftell(fp)) < 0 || len > 1024 * 1024 ||
        fseek(fp, 0, SEEK_SET) || !(f->data = malloc((size_t)len + 1))) {
        fclose(fp);
        return -1;
    }
    size_t size = fread(f->data, 1, (size_t)len, fp);
    fclose(fp);
    if (size != (size_t)len || memchr(f->data, 0, size)) return -1;
    f->data[size] = 0;
    return 1;
}

int bw_mod_file_changed(const char *root, const char *json, const char *text)
{
    BwModFile file = {0};
    int rc = read_manifest_file(&file, root, BW_MOD_JSON);
    const char *previous = json;
    if (!rc) {
        rc = read_manifest_file(&file, root, BW_MOD_TXT);
        previous = text;
    }
    if (rc <= 0) return rc ? -1 : -2;
    int changed = !previous || strcmp(previous, file.data) != 0;
    bw_mod_file_close(&file);
    return changed;
}

static int is_integer_field(const char *k)
{
    return !strcmp(k, "api") || !strcmp(k, "order") || !strcmp(k, "multiplayer") ||
           !strncmp(k, "limit.", 6);
}

static int json_field(BwModFile *f)
{
    BwJson k, v;
    for (;;) {
        if (f->array.s) {
            if (bw_json_next(f->array, &f->item, &k, &v)) {
                if (bw_json_string(v, f->value, sizeof f->value)) return -1;
                return 1;
            }
            f->array = (BwJson){0};
        }
        if (!bw_json_next(f->object, &f->cursor, &k, &v)) return 0;
        if (bw_json_string(k, f->key, sizeof f->key)) return -1;
        const char *key = f->key;
        if (!strcmp(key, "$schema")) continue;
        if (!strcmp(key, "luaImports")) {
            if (!bw_lua_imports_valid(v)) return -1;
            continue;
        }
        if (!strcmp(key, "normalSpeedScreens")) {
            if (bw_json_kind(v) != BW_JSON_ARRAY) return -1;
            continue;
        }
        if (!strcmp(key, "settings") && bw_json_kind(v) == BW_JSON_OBJECT) continue;
        if (!strcmp(key, "dependencies") || !strcmp(key, "rules") ||
            !strcmp(key, "tables") || !strcmp(key, "overrides")) {
            if (bw_json_kind(v) != BW_JSON_ARRAY) return -1;
            if (!strcmp(key, "dependencies")) strcpy(f->key, "dependency");
            else f->key[strlen(key)-1] = 0;
            f->array = v;
            f->item = NULL;
            continue;
        }
        if (is_integer_field(key)) {
            size_t len = (size_t)(v.e - v.s);
            if (bw_json_kind(v) != BW_JSON_NUMBER || len > 11) return -1;
            memcpy(f->value, v.s, len);
            f->value[len] = 0;
            if (strpbrk(f->value, ".eE")) return -1;
        } else if (bw_json_string(v, f->value, sizeof f->value)) {
            return -1;
        }
        if (!strcmp(key, "id") && !bw_json_member(f->object, "state", &v))
            strcpy(f->key, "state");
        return 1;
    }
}

static char *trim(char *s)
{
    s += strspn(s, " \t\r");
    char *end = s + strlen(s);
    while (end > s && strchr(" \t\r", end[-1])) *--end = 0;
    return s;
}

int bw_mod_file_next(BwModFile *f, const char **key, const char **value)
{
    if (f->object.s) {
        *key = f->key;
        *value = f->value;
        return json_field(f);
    }
    while (f->cursor && *f->cursor) {
        char *line = (char *)f->cursor;
        char *end = strchr(line, '\n');
        f->cursor = end ? end + 1 : NULL;
        if (end) *end = 0;
        line[strcspn(line, "#")] = 0;
        char *eq = strchr(line, '=');
        if (!eq) continue;
        *eq = 0;
        *key = trim(line);
        *value = trim(eq + 1);
        return 1;
    }
    return 0;
}

void bw_mod_file_close(BwModFile *f)
{
    free(f->data);
    *f = (BwModFile){0};
}

int bw_mod_file_open(BwModFile *f, const char *root)
{
    *f = (BwModFile){0};
    int rc = read_manifest_file(f, root, BW_MOD_JSON);
    if (!rc) {
        rc = read_manifest_file(f, root, BW_MOD_TXT);
        if (rc >= 0) { f->cursor = f->data; return rc; }
    } else if (rc > 0 && !strstr(f->data, "\\u0000") &&
               !bw_json_parse(f->data, strlen(f->data), &f->object) &&
               bw_json_kind(f->object) == BW_JSON_OBJECT) {
        /* Validate every field before any caller applies a partial manifest. */
        while ((rc = json_field(f)) > 0) {}
        f->cursor = NULL;
        if (rc == 0) return 1;
    }
    fprintf(stderr, "eidos: invalid or unreadable mod manifest in %s\n", root);
    bw_mod_file_close(f);
    return -1;
}
