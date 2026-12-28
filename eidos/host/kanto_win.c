/* Windows UI DLL and game entry point. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "picker.h"
#include "kanto_update.h"

static int fail(const wchar_t *message)
{
    MessageBoxW(NULL, message, L"Kanto", MB_ICONERROR);
    return 1;
}

#ifdef KANTO_LAUNCHER_DLL
static KantoUI ui;

static BOOL CALLBACK find_game(HWND window, LPARAM pid)
{
    DWORD owner;
    GetWindowThreadProcessId(window, &owner);
    return owner != (DWORD)pid || !IsWindowVisible(window);
}

static void wait_for_game(HANDLE process)
{
    /* Stop on the first visible game window, early exit or launch failure. */
    while (process && !ui.closing && WaitForSingleObject(process, 24) == WAIT_TIMEOUT &&
           EnumWindows(find_game, GetProcessId(process))) {
        kanto_frame(&ui);
    }
    kanto_close(&ui);
}

__declspec(dllexport) int kanto_launch_v2(KantoSync *sync, char *mods, size_t capacity,
                                         void (**loading)(HANDLE))
{
    if (!kanto_open(&ui)) {
        kanto_close(&ui);
        return fail(L"Could not open the launcher. Check the folder tools\\ui.");
    }
    int status = kanto_onboard(&ui, ".", mods, capacity);
    if (!status) {
        ui.ready = true;
        status = kanto_refresh(&ui, sync, ".", NULL, mods, capacity);
    }
    if (status == 1) SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Kanto", mods, ui.window);
    while (!status && !ui.closing && kanto_frame(&ui) != PLAY) SDL_Delay(24);
    if (!status && !ui.closing) kanto_loading(&ui);
    if (!status && !ui.closing && loading) *loading = wait_for_game;
    else kanto_close(&ui);
    return ui.closing ? 2 : status;
}

/* Older bootstraps do not call back after CreateProcess. */
__declspec(dllexport) int kanto_launch(KantoSync *sync, char *mods, size_t capacity)
{
    return kanto_launch_v2(sync, mods, capacity, NULL);
}
#else
int kanto_prepare(int *argc, char ***argv)
{
    static char *defaults[] = {
        "--window", "--windowed", "--layout", "one", "--profile-dir", "profile",
        "--data-root", "extract"
    };
    wchar_t path[32768];
    DWORD len = GetModuleFileNameW(NULL, path, 32768);
    if (!len || len >= 32768 || !wcsrchr(path, L'\\')) return fail(L"Invalid game path.");
    *wcsrchr(path, L'\\') = 0;
    wchar_t *dir = wcsrchr(path, L'\\');
    if (!dir || _wcsicmp(dir + 1, L"tools") || !getenv("EIDOS_KANTO_READY"))
        return fail(L"Start Kanto with eidos.exe.");
    *dir = 0;
    if (!SetCurrentDirectoryW(path) ||
        (!CreateDirectoryW(L"profile", NULL) && GetLastError() != ERROR_ALREADY_EXISTS))
        return fail(L"Extract the ZIP to a writable folder.");
    /* Windows keeps the previous import DLL locked until this process
       exits. Do not mix its old trainer slots with the new game. */
    if (GetFileAttributesW(L"tools\\launcher-next.zip") != INVALID_FILE_ATTRIBUTES) {
        MessageBoxW(NULL, L"Restart Kanto to finish updating the launcher and game files.",
                    L"Kanto", MB_ICONINFORMATION);
        return 2;
    }
    _putenv_s("EIDOS_HOME", ".");
    /* The game keeps its argument vector until process exit. */
    const int count = sizeof(defaults) / sizeof(defaults[0]);
    char **args = calloc(*argc + count + 1, sizeof(*args));
    if (!args) return fail(L"Out of memory.");
    args[0] = (*argv)[0];
    memcpy(args + 1, defaults, sizeof(defaults));
    memcpy(args + 1 + count, *argv + 1, (*argc - 1) * sizeof(*args));
    *argc += count;
    *argv = args;
    return 0;
}
#endif
