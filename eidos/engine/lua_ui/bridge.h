#pragma once
#include <stdint.h>

/* Synchronous calls on the module thread. No native pointers cross the ABI. */
typedef struct {
    int32_t x, y, w, h, color, shadow, font, scale, icon;
    int32_t clip[4];
    char text[256];
    char root[1200];
} LuaPaint;
enum { LUA_PANEL, LUA_LABEL, LUA_IMAGE, LUA_STRING };
