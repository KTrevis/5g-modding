/* Native hosts import both cartridges locally before mod discovery.
 * Windows uses the separate bootstrap so a locked game.exe can be replaced. */
#include "kanto_update.h"
#include "kanto_channel.h"
#include <stdlib.h>
#ifdef SDL_PLATFORM_ANDROID
static int android_update(const char *cert, int version);
#endif

static int error(const char *text)
{
    SDL_Log("Kanto: %s", text);
    if (!getenv("EIDOS_WINDOW_HIDDEN"))
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Kanto", text, NULL);
    return 1;
}

static KantoUI ui;

#ifndef SDL_PLATFORM_ANDROID
/* The game has its own video reference by the time it requests a window.
 * Mobile hosts must release the launcher window before creating another. */
void kanto_release_window(void)
{
    if (!ui.window) return;
    SDL_DestroyRenderer(ui.renderer);
    SDL_DestroyWindow(ui.window);
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
    ui.window = NULL;
}
#endif

/* Only migrate an installed game. Never merge two existing data directories. */
static char *default_game_folder(const char *base)
{
    char *folder = NULL, *legacy = NULL, *state = NULL;
    if (SDL_asprintf(&folder, "%s/K5", base) < 0) return NULL;
    if (SDL_GetPathInfo(folder, NULL)) return folder;
    if (SDL_asprintf(&legacy, "%s/Kanto", base) < 0 ||
        SDL_asprintf(&state, "%s/tools/installed.json", legacy) < 0) {
        SDL_free(folder);
        SDL_free(legacy);
        return NULL;
    }
    SDL_PathInfo info;
    bool installed = SDL_GetPathInfo(state, &info) && info.type == SDL_PATHTYPE_FILE;
    SDL_free(state);
    if (installed && !SDL_RenamePath(legacy, folder)) {
        SDL_free(folder);
        SDL_free(legacy);
        return NULL;
    }
    SDL_free(legacy);
    return folder;
}

int kanto_channel_start(int *argc, char ***argv)
{
    static char mods[32768];
    const char *root = getenv("EIDOS_KANTO_DIR");
    if (!root || !*root) {
        const char *base = getenv("EIDOS_USER_DIR");
        if (!base) base = SDL_GetPrefPath("eidos", "eidos");
        if (!base) return error(SDL_GetError());
        root = default_game_folder(base);
        if (!root) return error(SDL_GetError());
    }
    if (!root || !SDL_CreateDirectory(root)) return error(SDL_GetError());
    if (kanto_import(root, 1, NULL, mods, sizeof mods)) return error(mods);
    bool visible = !getenv("EIDOS_WINDOW_HIDDEN");
    if (visible && !kanto_open_at(&ui, root)) {
        kanto_close(&ui);
        return error("Could not open the launcher.");
    }
    int status = kanto_onboard(visible ? &ui : NULL, root, mods, sizeof mods);
    if (status) {
        if (visible) kanto_close(&ui);
        return status == 2 ? 2 : error(mods);
    }
    ui.ready = true;
    status = kanto_refresh(visible ? &ui : NULL, kanto_sync, root, kanto_channel, mods, sizeof mods);
#ifdef SDL_PLATFORM_ANDROID
    if (visible && !status && !ui.closing) android_update(NULL, -1);
#endif
    if (visible && !status && !ui.closing) {
        ui.busy = 0;
        while (!ui.closing && kanto_frame(&ui) != PLAY) SDL_Delay(24);
#ifndef SDL_PLATFORM_ANDROID
        if (!ui.closing) kanto_loading(&ui);
#endif
    }
#ifdef SDL_PLATFORM_ANDROID
    /* Release the launcher surface and its landscape hint before the game
     * initializes SDL. Android then sizes the game for the current rotation. */
    if (visible) kanto_close(&ui);
#else
    if (visible && (ui.closing || status)) kanto_close(&ui);
#endif
    if (ui.closing) return 2;
    if (status) return error(mods);

    char *profile = NULL, *extract = NULL;
    SDL_asprintf(&profile, "%s/profile", root);
    SDL_asprintf(&extract, "%s/extract", root);
    char **args = SDL_calloc(*argc + 8, sizeof(*args));
    if (!args || !profile || !extract) return error("Out of memory");
    SDL_memcpy(args, *argv, *argc * sizeof(*args));
    /* --mod makes boot treat Play as a bounded tool run unless it also
     * receives --window. Leave the saved fullscreen setting alone. */
    if (visible) args[(*argc)++] = "--window";
    args[(*argc)++] = "--profile-dir";
    args[(*argc)++] = profile;
    args[(*argc)++] = "--data-root";
    args[(*argc)++] = extract;
    args[(*argc)++] = "--mod";
    args[(*argc)++] = mods;
    *argv = args;
    return 0;
}

#ifdef SDL_PLATFORM_ANDROID
#include <jni.h>

const char *kanto_android_dir(void)
{
    return SDL_GetAndroidInternalStoragePath();
}

/* Called by the sync worker. Java posts only the installer prompt to the UI thread. */
static int android_update(const char *cert, int version)
{
    JNIEnv *env = SDL_GetAndroidJNIEnv();
    jobject activity = SDL_GetAndroidActivity();
    if (!env || !activity) return 0;
    jclass cls = (*env)->GetObjectClass(env, activity);
    int result = 0;
    if (version < 0) {
        jmethodID method = (*env)->GetMethodID(env, cls, "offerKantoUpdate", "()V");
        if (method) (*env)->CallVoidMethod(env, activity, method);
    } else {
        jmethodID method = (*env)->GetMethodID(env, cls, "kantoUpdate", "(Ljava/lang/String;I)I");
        if (method) {
            jstring key = cert ? (*env)->NewStringUTF(env, cert) : NULL;
            if (!cert || key) result = (*env)->CallIntMethod(env, activity, method, key, version);
            if (key) (*env)->DeleteLocalRef(env, key);
        }
    }
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        result = 0;
    }
    (*env)->DeleteLocalRef(env, cls);
    (*env)->DeleteLocalRef(env, activity);
    return result;
}

int kanto_android_build(const char *cert) { return android_update(cert, 0); }
int kanto_android_offer(int version) { return android_update(NULL, version); }
#endif
