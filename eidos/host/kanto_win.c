/* Shared by the Windows launcher and the in-game fallback for older launchers. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "picker.h"
#include "kanto_update.h"

enum { BLACK = 10, HEARTGOLD, WRONG_BLACK, WRONG_HEARTGOLD };

static int fail(const wchar_t *message)
{
    MessageBoxW(NULL, message, L"Kanto", MB_ICONERROR);
    return 1;
}

static DWORD convert(KantoUI *ui, int kind, const wchar_t *path)
{
    wchar_t cmd[32768];
    STARTUPINFOW startup = {0};
    PROCESS_INFORMATION process;
    DWORD result = 1;

    startup.cb = sizeof(startup);
    int n = swprintf(cmd, 32768, L"python.exe -B -X utf8 tools\\prepare.py %ls \"%ls\"",
                     kind == PICK_BLACK ? L"black" : kind == PICK_GOLD ? L"heartgold" : L"check", path);
    if (n < 0 || n >= 32768 ||
        !CreateProcessW(L"tools\\python\\python.exe", cmd, NULL, NULL, FALSE, CREATE_NO_WINDOW,
                        NULL, NULL, &startup, &process)) return 1;
    CloseHandle(process.hThread);
    ui->busy = kind ? kind : ui->ready ? PLAY : -1;
    while (WaitForSingleObject(process.hProcess, 40) == WAIT_TIMEOUT)
        if (!ui->closing) kanto_frame(ui);
    ui->busy = 0;
    GetExitCodeProcess(process.hProcess, &result);
    CloseHandle(process.hProcess);
    return result;
}

static int launcher(KantoSync *sync, char *mods, size_t capacity)
{
    wchar_t path[32768];
    KantoUI ui = {0};
    if (!kanto_open(&ui)) {
        kanto_close(&ui);
        return fail(L"Could not open the launcher. Check the folder tools\\ui.");
    }
    if (sync) {
        ui.ready = GetFileAttributesW(L"extract\\eidos_manifest.json") != INVALID_FILE_ATTRIBUTES &&
                   GetFileAttributesW(L"mods\\kanto\\kanto.leaders") != INVALID_FILE_ATTRIBUTES;
        int status = kanto_refresh(&ui, sync, ".", NULL, mods, capacity);
        if (status) {
            if (status == 1) SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Kanto", mods, ui.window);
            kanto_close(&ui);
            return status;
        }
    }
    HWND owner = SDL_GetPointerProperty(SDL_GetWindowProperties(ui.window),
                                        SDL_PROP_WINDOW_WIN32_HWND_POINTER, NULL);
    wchar_t queued[32768];
    DWORD state = convert(&ui, CHECK, L"");
    while (!ui.closing) {
        if (state == WRONG_BLACK || state == WRONG_HEARTGOLD) {
            MessageBoxW(owner, state == WRONG_BLACK ? L"Select an English Pokémon Black ROM (IRBO) in .nds format."
                : L"Select an unmodified Japanese Pokémon HeartGold ROM (IPKJ) in .nds format.",
                L"Incompatible ROM", MB_ICONWARNING);
            state = ui.black ? HEARTGOLD : BLACK;
        }
        if (state && state != BLACK && state != HEARTGOLD) {
            kanto_close(&ui);
            return fail(L"Import failed. Check the game folder and profile\\import.log.");
        }
        ui.ready = state == 0;
        ui.black = state == HEARTGOLD;
        if (ui.black && ui.queued) {
            ui.queued = false;
            state = convert(&ui, PICK_GOLD, queued);
            continue;
        }
        int action = kanto_frame(&ui);
        if (action == PLAY || action == CLOSE) break;
        if (!action) {
            SDL_Delay(24);
            continue;
        }
        char utf8[32768];
        int pick = bw_pick_rom(owner, action == PICK_BLACK ? "Kanto - Pokémon Black (English, IRBO)"
                                                            : "Kanto - Pokémon HeartGold (Japanese, IPKJ)",
                               utf8, sizeof(utf8));
        if (pick == BW_PICK_CANCELLED) continue;
        if (pick != BW_PICK_OK || !MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, utf8, -1, path, 32768)) {
            MessageBoxW(owner, L"Could not select the ROM.", L"Kanto", MB_ICONWARNING);
            continue;
        }
        ui.focus = 0;
        state = convert(&ui, action, path);
        if (action == PICK_GOLD && state == BLACK) {
            wcscpy(queued, path);
            ui.queued = true;
        }
    }
    kanto_close(&ui);
    if (ui.closing) return 2;
    return 0;
}

#ifdef KANTO_LAUNCHER_DLL
__declspec(dllexport) int kanto_launch(KantoSync *sync, char *mods, size_t capacity)
{
    return launcher(sync, mods, capacity);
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
    /* The same engine also receives updates on legacy root-level installs. */
    wchar_t *dir = wcsrchr(path, L'\\');
    if (dir && !_wcsicmp(dir + 1, L"tools")) *dir = 0;
    if (!SetCurrentDirectoryW(path) ||
        (!CreateDirectoryW(L"profile", NULL) && GetLastError() != ERROR_ALREADY_EXISTS))
        return fail(L"Extract the ZIP to a writable folder.");
    _putenv_s("EIDOS_HOME", ".");
    if (!getenv("EIDOS_KANTO_READY")) {
        int status = launcher(NULL, NULL, 0);
        if (status) return status;
    }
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
