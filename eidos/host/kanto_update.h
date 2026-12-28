#pragma once
#include "kanto.h"
#include "kanto_ui.h"

int kanto_refresh(KantoUI *ui, KantoSync *sync, const char *root, const char *channel,
                  char *mods, size_t capacity);

int kanto_onboard(KantoUI *ui, const char *root, char *error, size_t capacity);

int kanto_require_rom(KantoUI *ui, const char *root, char *request, size_t capacity);
