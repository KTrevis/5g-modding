#pragma once
#include "kit.h"

const UiImage *ui_region_badge(int slot, int earned);
int ui_badge_spin(EidosUiCtx *c, const UiImage *icon, float frame, int cx, int cy, int size);
const u8 *ui_badge_screen(void);
const UiImage *ui_case_badge(const char *key, int slot, int earned);
void ui_native_portraits(const u8 *model, u32 length);
const UiImage *ui_case_portrait(const char *key, int slot, int earned);
