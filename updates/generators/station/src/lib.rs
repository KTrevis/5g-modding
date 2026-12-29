//! Assemble Saffron Station on the player's device.
use kenon_core::{g3d, nsbmd, station, texset};
use std::collections::BTreeMap;
include!("../../wasm.rs");
include!(concat!(env!("OUT_DIR"), "/walk.rs"));

fn model(lands: &[u8], id: usize) -> Option<&[u8]> {
    let land = member(lands, id)?;
    let at = land.windows(4).step_by(4).position(|w| w == b"BMD0")? * 4;
    land.get(at..at + word(land, at + 8)?)
}

/// One WB block. Both floors sit at one tile (distance table entry 14).
fn block(model: Vec<u8>, rows: [u32; 32], land: &[u8]) -> Option<Vec<u8>> {
    // HGSS stores the placements after its collision table. WB counts
    // positive Z northward relative to the centre of the block.
    let first =
        20 + u16::from_le_bytes(land.get(18..20)?.try_into().ok()?) as usize + word(land, 0)?;
    let props = land.get(first..first + word(land, 4)?)?.chunks_exact(48);
    let grid = 20 + model.len() as u32;
    let objects = grid + 4 + 1024 * 8;
    let mut out = b"WB\x03\0".to_vec();
    for offset in [20, grid, objects, objects + 4 + props.len() as u32 * 16] {
        out.extend(offset.to_le_bytes());
    }
    out.extend(model);
    out.extend([32, 0, 32, 0]);
    for row in rows {
        for x in 0..32 {
            out.extend([
                0,
                0,
                14,
                0,
                0,
                0,
                if row & (1 << x) != 0 { 128 } else { 1 },
                0,
            ]);
        }
    }
    out.extend((props.len() as u32).to_le_bytes());
    for prop in props {
        let slot = PROPS.iter().position(|&n| Some(n) == word(prop, 0))?;
        out.extend(&prop[4..12]);
        out.extend((word(prop, 12)? as i32).wrapping_neg().to_le_bytes());
        out.extend([0, 0, 1, 48 + slot as u8]);
    }
    Some(out)
}

/// The same default field entry as the published Route 28 bank, then the
/// seven static room objects in Kenon's sorted placement order.
const PROPS: [usize; 7] = [1, 4, 15, 23, 53, 59, 132];
fn alias(id: usize, sheet: &g3d::Tex0, i: usize) -> String {
    let name = &sheet.textures[i].name;
    if sheet.palettes.iter().any(|p| p.name == *name) {
        format!("kp0_{}_{}", 0xd000 + id, i)
    } else {
        name.clone()
    }
}
fn sheet(file: &[u8]) -> Option<g3d::Tex0<'_>> {
    g3d::Tex0::parse(g3d::container_block(file, b"TEX0")?)
}

fn furniture(base: &[u8], rooms: &[u8]) -> Option<Vec<u8>> {
    let mut entries = vec![base.get(word(base, 4)?..word(base, 8)?)?.to_vec()];
    let mut models = vec![base.get(word(base, 8)?..word(base, 12)?)?.to_vec()];
    for (i, id) in PROPS.into_iter().enumerate() {
        let src = member(rooms, id)?;
        let mut def = entries[0].clone();
        def[..2].copy_from_slice(&(304 + i as u16).to_le_bytes());
        entries.push(def);
        let tex = sheet(src)?;
        let mut model = station::geometry(src).ok()?;
        let [textures, palettes] = nsbmd::binding_ranges(&model)?;
        texset::rebind(&mut model[textures], |name| {
            let index = tex
                .textures
                .iter()
                .position(|t| t.name == name)
                .ok_or("Missing room texture")?;
            Ok(alias(id, &tex, index))
        })
        .ok()?;
        texset::rebind(&mut model[palettes], |name| {
            Ok(match tex.textures.iter().position(|t| t.name == name) {
                Some(index) => format!("{}_pl", alias(id, &tex, index)),
                None => name.into(),
            })
        })
        .ok()?;
        models.push(model);
    }
    entries.extend(models);
    let mut out = vec![b'A', b'B', entries.len() as u8, 0];
    let mut next = 8 + entries.len() as u32 * 4;
    for part in &entries {
        out.extend(next.to_le_bytes());
        next += part.len() as u32;
    }
    out.extend(next.to_le_bytes());
    out.extend(entries.into_iter().flatten());
    Some(out)
}

fn furniture_bank(base: &[u8], rooms: &[u8]) -> Option<Vec<u8>> {
    let mut textures = BTreeMap::new();
    let mut palettes = BTreeMap::new();
    for id in std::iter::once(0).chain(PROPS) {
        let tex = sheet(if id == 0 { base } else { member(rooms, id)? })?;
        for i in 0..tex.textures.len() {
            let name = alias(id, &tex, i);
            textures.insert(name.clone(), tex.raw_texture(i)?);
            palettes.insert(
                format!("{name}_pl"),
                tex.raw_palette(
                    tex.palettes
                        .iter()
                        .position(|p| p.name == tex.textures[i].name)
                        .or_else(|| tex.palette_index(i))?,
                )?,
            );
        }
    }
    texset::encode(&textures, &palettes, false).ok()
}

fn run(input: &[u8]) -> Option<Vec<u8>> {
    match inputs(input)?[..] {
        [lands] => block(
            station::hall(model(lands, station::HALL)?).ok()?,
            HALL,
            member(lands, station::HALL)?,
        ),
        [base, rooms] if base.starts_with(b"AB") => furniture(base, rooms),
        [base, rooms] if base.starts_with(b"BTX0") => furniture_bank(base, rooms),
        [banks, scenes] if member(banks, station::BANK)?.starts_with(b"BTX0") => {
            station::bank(member(banks, station::BANK)?, member(scenes, 0)?).ok()
        }
        [lands, scenes] => block(
            station::platform(model(lands, station::PLATFORM)?, member(scenes, 0)?).ok()?,
            PLATFORM,
            member(lands, station::PLATFORM)?,
        ),
        _ => None,
    }
}
