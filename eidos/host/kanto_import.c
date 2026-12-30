/* Native hosts share the ROM chooser with Eidos. Only the worker touches
 * cartridge files, so the main thread can keep pumping the mobile event loop. */
#include "kanto_update.h"
#include "install.h"
#include "picker.h"
#include <stdlib.h>
#include <string.h>
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
#include "host.h"
#endif

typedef struct {
    const char *root, *rom, *request;
    int kind;
    char error[1024];
    SDL_AtomicInt done;
} Import;

static int black(Import *job)
{
    char *dir = NULL;
    if (SDL_asprintf(&dir, "%s/extract", job->root) < 0) return 1;
    BwRomInfo info;
    BwExtractResult result;
    BwExtractOptions opts = {0};
    int status = 1;
    if (bw_rom_identify(job->rom, &info, NULL, NULL, job->error, sizeof job->error)) goto finish;
    if (!bw_rom_verdict_playable(bw_rom_verdict(&info, job->error, sizeof job->error))) {
        status = 2;
        goto finish;
    }
    opts.require_gamecode = info.gamecode;
    opts.rom_sha1_hex = info.trimmed && info.verified ? info.padded_sha1_hex : info.sha1_hex;
    opts.replace = 1;
    job->error[0] = 0;
    status = bw_rom_extract(job->rom, dir, &opts, &result, NULL, NULL, job->error, sizeof job->error) != 0;
finish:
    SDL_free(dir);
    return status;
}

static int SDLCALL convert(void *context)
{
    Import *job = context;
    int status = job->request ?
        kanto_extra_import(job->root, job->rom, job->request, job->error, sizeof job->error) :
        job->kind == PICK_BLACK ? black(job) :
        kanto_import(job->root, job->kind == PICK_SEQUEL ? 2 : 0, job->rom, job->error, sizeof job->error);
    SDL_SetAtomicInt(&job->done, 1);
    return status;
}

static int run_import(KantoUI *ui, Import *job)
{
    if (!ui) return convert(job);
    SDL_Thread *worker = SDL_CreateThread(convert, "ROM import", job);
    if (!worker) {
        SDL_strlcpy(job->error, SDL_GetError(), sizeof job->error);
        return 1;
    }
    ui->busy = job->kind;
    while (!SDL_GetAtomicInt(&job->done)) {
        if (!ui->closing) kanto_frame(ui);
        SDL_Delay(24);
    }
    int status;
    SDL_WaitThread(worker, &status);
    ui->busy = ui->focus = 0;
    return status;
}

static int choose(const char *title, char *path, size_t size)
{
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    return host_pick_rom(title, path, size);
#else
    return bw_pick_rom(NULL, title, path, size);
#endif
}

int kanto_onboard(KantoUI *ui, const char *root, char *error, size_t capacity)
{
    char path[8192];
    SDL_snprintf(path, sizeof path, "%s/extract/eidos_manifest.json", root);
    bool noir = bw_path_kind_utf8(path) == BW_PATH_FILE;
    SDL_snprintf(path, sizeof path, "%s/extract/data/a", root);
    noir = noir && bw_path_kind_utf8(path) == BW_PATH_DIR;
    int result = kanto_import(root, 0, NULL, error, capacity);
    if (result == 1) return 1;
    bool gold = result == 0;
    result = kanto_import(root, 2, NULL, error, capacity);
    if (result == 1) return 1;
    bool sequel = result == 0;
    while (!noir || !gold || !sequel) {
        int kind;
        const char *input = path;
        if (ui) {
            ui->black = noir;
            ui->gold = gold;
            ui->sequel = sequel;
            kind = kanto_frame(ui);
            if (kind == CLOSE) return 2;
            if (!kind) {
                SDL_Delay(24);
                continue;
            }
            const char *title = kind == PICK_BLACK ? "Pokémon Black or White - EN, FR, DE, IT, ES (.nds)"
                : kind == PICK_GOLD ? "Pokémon HeartGold or SoulSilver - Japan (.nds)"
                : "Pokémon Black 2 or White 2 - EN, FR, DE, IT, ES (.nds)";
            path[0] = 0;
            int pick = choose(title, path, sizeof path);
            if (pick == BW_PICK_CANCELLED) continue;
            if (pick != BW_PICK_OK) {
                SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Kanto",
                    *path ? path : "Could not open the file picker.", ui->window);
                continue;
            }
        } else {
            kind = !noir ? PICK_BLACK : !gold ? PICK_GOLD : PICK_SEQUEL;
            input = getenv(!noir ? "KANTO_BLACK_ROM" : !gold ? "HEARTGOLD_JP" : "KANTO_ROM_BLACK2");
            if (!input || !*input) {
                SDL_strlcpy(error, "Run the launcher to select all three ROMs.", capacity);
                return 1;
            }
        }
        Import job = {.root = root, .rom = input, .kind = kind};
        int status = run_import(ui, &job);
#if defined(__APPLE__) && TARGET_OS_IPHONE
        /* The document picker returned a private temporary copy. */
        if (ui) remove(path);
#endif
        if (ui && ui->closing) return 2;
        if (status) {
            const char *message = status == 1 && job.error[0] ? job.error :
                kind == PICK_BLACK ? "Select Pokémon Black or White (.nds) in English, French, German, Italian or Spanish."
                : kind == PICK_GOLD ? "Select Japanese HeartGold or SoulSilver (.nds)."
                : "Select Black 2 or White 2 (.nds).";
            if (!ui) {
                SDL_strlcpy(error, message, capacity);
                return 1;
            }
            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Kanto", message, ui->window);
            continue;
        }
        if (kind == PICK_BLACK) noir = true;
        else if (kind == PICK_GOLD) gold = true;
        else sequel = true;
    }
    return 0;
}

int kanto_require_rom(KantoUI *ui, const char *root, char *request, size_t capacity)
{
    char *id = strchr(request, '\n');
    char *descriptor = id ? strchr(id + 1, '\n') : NULL;
    if (!descriptor) {
        SDL_strlcpy(request, "Invalid ROM request.", capacity);
        return 1;
    }
    *id++ = 0;
    *descriptor++ = 0;
    char title[256], variable[64], path[8192];
    SDL_snprintf(title, sizeof title, "Required ROM: %s (.nds)", request);
    SDL_snprintf(variable, sizeof variable, "KANTO_ROM_%s", id);
    SDL_strupr(variable);
    if (ui) {
        // Android's document picker ignores its title.
        char message[512];
        SDL_snprintf(message, sizeof message,
            "Select %s (.nds) to play Kanto. The game files stay on this device. "
            "Cancelling closes the launcher.", request);
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_INFORMATION, "Kanto", message, ui->window);
    }
    for (;;) {
        const char *input = path;
        if (!ui) {
            input = getenv(variable);
            if (!input || !*input) {
                SDL_snprintf(request, capacity, "%s. Set %s.", title, variable);
                return 1;
            }
        } else {
            path[0] = 0;
            int pick = choose(title, path, sizeof path);
            if (pick == BW_PICK_CANCELLED) return 2;
            if (pick != BW_PICK_OK) {
                SDL_strlcpy(request, *path ? path : "Could not open the file picker.", capacity);
                return 1;
            }
        }
        Import job = {.root = root, .rom = input, .kind = PLAY, .request = descriptor};
        int status = run_import(ui, &job);
        if (ui && ui->closing) return 2;
        if (!status) return 0;
        if (!ui) {
            SDL_strlcpy(request, job.error, capacity);
            return 1;
        }
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, title, job.error, ui->window);
    }
}
