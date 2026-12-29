//! Stable IPKJ IDs. Keep the original NARC member order, including empty slots.
//! Only the six archives that supply placeable props, terrain and clips are
//! needed in the compiler. Other standalone containers remain available to mods.
use super::*;
use kenon_core::{g3d, image::Rgba};
use nds::narc::Narc;
use std::sync::OnceLock;

fn archive(cache: &'static OnceLock<Option<Narc>>, path: &str) -> Option<&'static Narc> {
    cache
        .get_or_init(|| {
            let root = env::var_os("KENON_HGSS_RAW")
                .map(PathBuf::from)
                .unwrap_or_else(|| {
                    Path::new(env!("CARGO_MANIFEST_DIR")).join("../../extract/heartgold/raw")
                });
            Narc::open(&root.join(path)).ok()
        })
        .as_ref()
}

pub fn prop(code: u16) -> Option<&'static [u8]> {
    static FIELD: OnceLock<Option<Narc>> = OnceLock::new();
    static ROOM: OnceLock<Option<Narc>> = OnceLock::new();
    let (bank, id) = match code {
        0xc000..=0xcfff => (archive(&FIELD, "a/0/4/0")?, code - 0xc000),
        0xd000..=0xdfff => (archive(&ROOM, "a/1/4/8")?, code - 0xd000),
        _ => return None,
    };
    let bytes = bank.raw(id as usize).ok()?;
    // Four geometry-only entries have no embedded texture set.
    g3d::container_block(bytes, b"TEX0")?;
    Some(bytes)
}

pub fn terrain(id: &str) -> Option<(usize, usize)> {
    let (bank, slot) = id.strip_prefix("hg")?.split_once('_')?;
    if bank.len() != 3
        || slot.len() != 3
        || !bank.bytes().chain(slot.bytes()).all(|b| b.is_ascii_digit())
    {
        return None;
    }
    Some((bank.parse().ok()?, slot.parse().ok()?))
}

pub fn bank(index: usize) -> Option<&'static [u8]> {
    static GROUND: OnceLock<Option<Narc>> = OnceLock::new();
    archive(&GROUND, "a/0/4/4")?.raw(index).ok()
}

pub fn preview(id: &str) -> Option<Rgba> {
    let (index, slot) = terrain(id)?;
    let tex = g3d::Tex0::parse(g3d::container_block(bank(index)?, b"TEX0")?)?;
    tex.decode(slot)
}

pub fn clips(ids: &[u16]) -> Result<Vec<&'static [u8]>> {
    static CLIPS: OnceLock<Option<Narc>> = OnceLock::new();
    if !(1..=3).contains(&ids.len()) {
        return Err("Expected one to three looping HGSS clips".into());
    }
    let bank = archive(&CLIPS, "a/1/0/6").ok_or("Missing IPKJ animation archive")?;
    let mut kinds = std::collections::BTreeSet::new();
    ids.iter()
        .map(|&id| {
            let bytes = bank.raw(id as usize)?;
            let kind = bytes.get(..4).ok_or("Empty IPKJ clip")?;
            if !matches!(kind, b"BTA0" | b"BTP0" | b"BCA0") || !kinds.insert(kind) {
                return Err(
                    format!("Unsupported or duplicate animation type at IPKJ clip {id}").into(),
                );
            }
            Ok(bytes)
        })
        .collect()
}

/// The ground follows the tile attributes and furniture placements.
pub fn land(index: usize) -> Option<&'static [u8]> {
    static LANDS: OnceLock<Option<Narc>> = OnceLock::new();
    let data = archive(&LANDS, "a/0/6/5")?.raw(index).ok()?;
    let at = data.windows(4).step_by(4).position(|w| w == b"BMD0")? * 4;
    let size = u32::from_le_bytes(data.get(at + 8..at + 12)?.try_into().ok()?) as usize;
    data.get(at..at + size)
}

pub fn boarding_scene() -> Option<&'static [u8]> {
    static BOARDING: OnceLock<Option<Narc>> = OnceLock::new();
    archive(&BOARDING, "a/2/3/3")?.raw(0).ok()
}
