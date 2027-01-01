/* Exercise the native channel's Play handoff without a display or network. */
#include "kanto_update.h"
#include <stdio.h>

int kanto_channel_start(int *argc, char ***argv);

int kanto_import(const char *root, int setup, const char *rom, char *error, size_t capacity) { return 0; }
int kanto_onboard(KantoUI *ui, const char *root, char *error, size_t capacity) { return 0; }
int kanto_sync(const char *root, const char *channel, char *out, size_t capacity,
               KantoUpdating updating, void *context) { return 0; }
int kanto_refresh(KantoUI *ui, KantoSync *sync, const char *root, const char *channel,
                  char *mods, size_t capacity)
{
    SDL_strlcpy(mods, "kanto", capacity);
    return 0;
}

bool kanto_open_at(KantoUI *ui, const char *root) { return true; }
int kanto_frame(KantoUI *ui) { return PLAY; }
void kanto_loading(KantoUI *ui) {}
void kanto_close(KantoUI *ui) {}

int main(int argc, char **argv)
{
    if (kanto_channel_start(&argc, &argv) || argv[argc]) return 1;
    for (int i = 1; i < argc; ++i) puts(argv[i]);
    return 0;
}
