/* Raise a continuable exception in a Windows DLL. The first application
 * caller must survive even though the exception PC is outside the exe. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdint.h>
#include "../host/fault_win.h"
#undef NDEBUG
#include <assert.h>

#define TEST_EXCEPTION 0xe0000035u
static void *frames[49];
static int count;

static LONG WINAPI capture(EXCEPTION_POINTERS *ep)
{
    if (ep->ExceptionRecord->ExceptionCode != TEST_EXCEPTION) return EXCEPTION_CONTINUE_SEARCH;
    CONTEXT before = *ep->ContextRecord;
    count = fault_frames(ep->ContextRecord, frames, 49);
    assert(before.Rip == ep->ContextRecord->Rip && before.Rsp == ep->ContextRecord->Rsp);
    assert(frames[0] == (void *)(uintptr_t)before.Rip);
    return EXCEPTION_CONTINUE_EXECUTION;
}

static __declspec(noinline) void trigger(void)
{
    RaiseException(TEST_EXCEPTION, 0, 0, NULL);
    assert(count > 0);
}

int main(void)
{
    PVOID handler = AddVectoredExceptionHandler(1, capture);
    assert(handler);
    trigger();
    RemoveVectoredExceptionHandler(handler);

    DWORD64 self = (DWORD64)(uintptr_t)GetModuleHandleW(NULL);
    assert(fault_base(NULL, (DWORD64)(uintptr_t)frames[0]) != self);
    PVOID expected = fault_function(NULL, (DWORD64)(uintptr_t)trigger);
    assert(expected);
    for (int i = 1; i < count; ++i) {
        DWORD64 pc = (DWORD64)(uintptr_t)frames[i] - 1;
        if (fault_base(NULL, pc) == self) {
            assert(fault_function(NULL, pc) == expected);
            return 0;
        }
    }
    return 1;
}
