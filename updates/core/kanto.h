#pragma once
#include <stddef.h>

/* Called from the worker after verification, before the first changed package. */
typedef void (*KantoUpdating)(void *context);
typedef int KantoSync(const char *root, const char *channel, char *out, size_t capacity,
                      KantoUpdating updating, void *context);
/* A null channel is reserved for the Windows bootstrap while the game is stopped. */
KantoSync kanto_sync;

/* Call with running.lock held, before loading the Windows launcher.
 * Return -1 on failed recovery, 0 to use installed UI, 1 for a trial load. */
int kanto_bootstrap_apply(void);
int kanto_launcher_activate(void);
int kanto_launcher_finish(int loaded);

/* Embedded native installer. Pass setup=1 for the launcher theme,
 * a ROM to convert IPKJ, or neither to check the imported files. */
int kanto_import(const char *root, int setup, const char *rom, char *error, size_t capacity);
void kanto_reports_finish(void);
