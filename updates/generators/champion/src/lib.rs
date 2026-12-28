//! Generator module (see updates/README.md). The host writes the inputs at
//! `__heap_base` and reserves the output after them.
use kenon_core::champion;
use std::alloc::{GlobalAlloc, Layout};

/// Allocates after the output buffer and never frees. One call per instance.
struct Bump;
static mut NEXT: usize = 0;

unsafe impl GlobalAlloc for Bump {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        let start = NEXT.next_multiple_of(layout.align());
        let end = start + layout.size();
        // Before `generate` sets NEXT, the heap would overlap the inputs.
        let pages = core::arch::wasm32::memory_size(0);
        let missing = end.div_ceil(65536).saturating_sub(pages);
        if NEXT == 0 || missing > 0 && core::arch::wasm32::memory_grow(0, missing) == usize::MAX {
            return std::ptr::null_mut();
        }
        NEXT = end;
        start as *mut u8
    }
    unsafe fn dealloc(&self, _: *mut u8, _: Layout) {}
}

#[global_allocator]
static HEAP: Bump = Bump;

fn word(data: &[u8], at: usize) -> Option<usize> {
    Some(u32::from_le_bytes(data.get(at..at + 4)?.try_into().ok()?) as usize)
}

/// One member of a NARC archive.
fn member(narc: &[u8], index: usize) -> Option<&[u8]> {
    let table = 16;
    if narc.get(..4)? != b"NARC" || index >= word(narc, table + 8)? {
        return None;
    }
    let names = table + word(narc, table + 4)?;
    let files = names + word(narc, names + 4)? + 8;
    let record = table + 12 + index * 8;
    narc.get(files + word(narc, record)?..files + word(narc, record + 4)?)
}

fn run(mut input: &[u8]) -> Option<Vec<u8>> {
    let mut files = Vec::new();
    while !input.is_empty() {
        let size = word(input, 0)?;
        files.push(input.get(4..4 + size)?);
        input = input.get(4 + size.next_multiple_of(4)..)?;
    }
    match files[..] {
        // HeartGold's lands. Each holds its model after the collisions.
        [lands] => {
            let model = |i| {
                let land = member(lands, i)?;
                let at = land.windows(4).step_by(4).position(|w| w == b"BMD0")? * 4;
                land.get(at..at + word(land, at + 8)?)
            };
            champion::block(model(291)?, model(champion::LAND)?).ok()
        }
        // The imported bank, HeartGold's banks and Black's.
        [base, banks, black] => {
            champion::bank(base, member(banks, 41)?, member(banks, 65)?, member(black, champion::WATER)?).ok()
        }
        _ => None,
    }
}

/// # Safety
/// The host passes two valid buffers that do not overlap.
#[no_mangle]
pub unsafe extern "C" fn generate(input: *const u8, size: usize, out: *mut u8, cap: usize) -> i32 {
    NEXT = out as usize + cap;
    match run(std::slice::from_raw_parts(input, size)) {
        Some(data) if data.len() <= cap => {
            std::ptr::copy_nonoverlapping(data.as_ptr(), out, data.len());
            data.len() as i32
        }
        _ => 0,
    }
}
