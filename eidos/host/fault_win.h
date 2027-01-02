/* Windows x64 exception stack. Use the loaded images' unwind tables without
 * loading symbols or starting a symbol server from the exception filter. */
#include <dbghelp.h>

static PVOID WINAPI fault_function(HANDLE process, DWORD64 pc)
{
    DWORD64 base;
    (void)process;
    return RtlLookupFunctionEntry(pc, &base, NULL);
}

static DWORD64 WINAPI fault_base(HANDLE process, DWORD64 pc)
{
    MEMORY_BASIC_INFORMATION mem;
    (void)process;
    return VirtualQuery((void *)(uintptr_t)pc, &mem, sizeof mem)
        ? (DWORD64)(uintptr_t)mem.AllocationBase : 0;
}

static int fault_frames(const CONTEXT *fault, void **frames, int capacity)
{
    if (capacity <= 0) return 0;
    CONTEXT ctx = *fault;
    STACKFRAME64 frame = {0};
    frame.AddrPC.Offset = ctx.Rip;
    frame.AddrStack.Offset = ctx.Rsp;
    frame.AddrFrame.Offset = ctx.Rbp;
    frame.AddrPC.Mode = frame.AddrStack.Mode = frame.AddrFrame.Mode = AddrModeFlat;

    /* Keep the exact fault PC even if the walk fails. StackWalk64 can
     * return that same frame first. Later PCs are return addresses. */
    int count = 1;
    frames[0] = (void *)(uintptr_t)ctx.Rip;
    for (int i = 0; i < capacity && count < capacity; ++i) {
        if (!StackWalk64(IMAGE_FILE_MACHINE_AMD64, GetCurrentProcess(), GetCurrentThread(),
                         &frame, &ctx, NULL, fault_function, fault_base, NULL)
                || !frame.AddrPC.Offset) break;
        if (i == 0 && frame.AddrPC.Offset == fault->Rip) continue;
        frames[count++] = (void *)(uintptr_t)frame.AddrPC.Offset;
    }
    return count;
}
