#include "kanto_update.h"

typedef struct {
    KantoSync *sync;
    const char *root, *channel;
    char *mods;
    size_t capacity;
    SDL_AtomicInt updating, finished;
} ChannelJob;

static void updating(void *context)
{
    ChannelJob *job = context;
    SDL_SetAtomicInt(&job->updating, 1);
}

static int SDLCALL refresh(void *context)
{
    ChannelJob *job = context;
    int result = job->sync(job->root, job->channel, job->mods, job->capacity, updating, job);
    SDL_SetAtomicInt(&job->finished, 1);
    return result;
}

static int check_release(KantoUI *ui, KantoSync *sync, const char *root, const char *channel,
                  char *mods, size_t capacity)
{
    if (!ui) return sync(root, channel, mods, capacity, NULL, NULL);
    ChannelJob job = {.sync = sync, .root = root, .channel = channel, .mods = mods, .capacity = capacity};
    SDL_Thread *thread = SDL_CreateThread(refresh, "Kanto update", &job);
    if (!thread) {
        SDL_strlcpy(mods, "Could not start the update check.", capacity);
        return 1;
    }
    bool ready = ui->ready;
    Uint64 until = 0;
    for (;;) {
        bool done = SDL_GetAtomicInt(&job.finished);
        if (!ui->updating && SDL_GetAtomicInt(&job.updating)) {
            ui->updating = true;
            ui->ready = true;
            until = SDL_GetTicks() + 700; /* Keep short downloads readable. */
        }
        ui->busy = ui->ready ? PLAY : -1;
        kanto_frame(ui);
        if (ui->closing || (done && SDL_GetTicks() >= until)) break;
        SDL_Delay(24);
    }
    /* Closing the window must not interrupt an install or a rollback. */
    if (ui->closing) SDL_HideWindow(ui->window);
    int status;
    SDL_WaitThread(thread, &status);
    ui->updating = false;
    ui->busy = 0;
    ui->ready = ready;
    return ui->closing ? 2 : status;
}

int kanto_refresh(KantoUI *ui, KantoSync *sync, const char *root, const char *channel,
                  char *mods, size_t capacity)
{
    for (;;) {
        int status = check_release(ui, sync, root, channel, mods, capacity);
        if (!status && ui) kanto_notes(ui, root);
        if (status != KANTO_NEEDS_ROM) return status;
        status = kanto_require_rom(ui, root, mods, capacity);
        if (status) return status;
    }
}
