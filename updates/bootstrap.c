/* Keep the game and its SDL runtime unloaded until the signed update has finished. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <wchar.h>
#include "core/kanto.h"

typedef int (*Launch)(KantoSync *, char *, size_t);

static Launch load_launcher(const wchar_t *path)
{
    HMODULE dll = LoadLibraryExW(path, NULL, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_SYSTEM32);
    if (!dll) return NULL;
    Launch launch = (Launch)GetProcAddress(dll, "kanto_launch");
    if (!launch) FreeLibrary(dll);
    return launch;
}

int WINAPI wWinMain(HINSTANCE instance, HINSTANCE previous, LPWSTR args, int show)
{
    static wchar_t path[32768], cmd[32768];
    DWORD size = GetModuleFileNameW(NULL, path, 32768);
    if (!size || size >= 32768 || !wcsrchr(path, L'\\')) goto error;
    *wcsrchr(path, L'\\') = 0;
    if (!SetCurrentDirectoryW(path)) goto error;
    HANDLE lock = CreateFileW(L"tools\\running.lock", GENERIC_WRITE, 0, NULL,
                              OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    if (lock == INVALID_HANDLE_VALUE) {
        MessageBoxW(NULL, L"Close Kanto first and check that the folder is writable.", L"Kanto", MB_ICONWARNING);
        return 1;
    }
    STARTUPINFOW startup = {0};
    PROCESS_INFORMATION process;
    startup.cb = sizeof(startup);
    static char mods[16384];
    static wchar_t wide[16384];
    size = GetFullPathNameW(L"tools\\ui\\launcher.dll", 32768, path, NULL);
    if (!size || size >= 32768) goto error;
    int trial = kanto_launcher_activate();
    if (trial < 0) goto error;
    Launch launch = load_launcher(path);
    if (trial && !launch) {
        if (kanto_launcher_finish(0)) goto error;
        trial = 0;
        launch = load_launcher(path);
    }
    if (!launch) goto error;
    int status = launch(kanto_sync, mods, sizeof mods);
    /* A failed or crashed initializer leaves the trial journal for the next
       process. Windows keeps both UI DLLs locked until this process exits. */
    if (trial && (status == 0 || status == 2) && kanto_launcher_finish(1)) goto error;
    if (status) return status == 2 ? 0 : 1;
    if (!MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, mods, -1, wide, 16384) ||
        !SetEnvironmentVariableW(L"EIDOS_KANTO_READY", L"1")) goto error;
    if (swprintf(cmd, 32768, L"tools\\game.exe --mod \"%ls\" %ls", wide, args) < 0 ||
        !CreateProcessW(L"tools\\game.exe", cmd, NULL, NULL, FALSE, CREATE_NO_WINDOW,
                        NULL, NULL, &startup, &process)) goto error;
    CloseHandle(process.hThread);
    WaitForSingleObject(process.hProcess, INFINITE);
    DWORD result = 1;
    GetExitCodeProcess(process.hProcess, &result);
    CloseHandle(process.hProcess);
    kanto_reports_finish();
    CloseHandle(lock);
    if (result == 1) goto error;
    return result;
error:
    MessageBoxW(NULL, L"Could not start Kanto. Check tools\\launcher.log, tools\\update.log.", L"Kanto", MB_ICONERROR);
    return 1;
}
