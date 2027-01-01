//! Assemble Saffron Station, Route 22 Gate, Mt. Moon Square, Vermilion Gym and Kanto furniture on the player's device.
use kenon_core::{g3d, nsbmd, props, station, texset};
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
    let mut grid = Vec::new();
    for row in rows {
        for x in 0..32 {
            grid.extend([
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
    assemble(model, &grid, land, &PROPS)
}

fn assemble(model: Vec<u8>, cells: &[u8], land: &[u8], ids: &[usize]) -> Option<Vec<u8>> {
    // HGSS stores the placements after its collision table. WB counts
    // positive Z northward relative to the centre of the block.
    let first =
        20 + u16::from_le_bytes(land.get(18..20)?.try_into().ok()?) as usize + word(land, 0)?;
    // Door 301 is a child model on the facade in Black.
    let props: Vec<_> = land
        .get(first..first + word(land, 4)?)?
        .chunks_exact(48)
        .filter(|p| word(p, 0) != Some(301))
        .collect();
    let grid = 20 + model.len() as u32;
    let objects = grid + 4 + 1024 * 8;
    let mut out = b"WB\x03\0".to_vec();
    for offset in [20, grid, objects, objects + 4 + props.len() as u32 * 16] {
        out.extend(offset.to_le_bytes());
    }
    out.extend(model);
    out.extend([32, 0, 32, 0]);
    out.extend(cells);
    out.extend((props.len() as u32).to_le_bytes());
    for prop in props {
        let slot = ids.iter().position(|&n| Some(n) == word(prop, 0))?;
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
    if sheet
        .palettes
        .iter()
        .any(|p| p.name == name.strip_suffix(".1").unwrap_or(name))
    {
        format!("kp0_{}_{}", 0xd000 + id, i)
    } else {
        name.clone()
    }
}
fn sheet(file: &[u8]) -> Option<g3d::Tex0<'_>> {
    g3d::Tex0::parse(g3d::container_block(file, b"TEX0")?)
}

fn furniture(base: &[u8], rooms: &[u8], ids: &[usize], clips: Option<&[u8]>) -> Option<Vec<u8>> {
    let mut entries = vec![base.get(word(base, 4)?..word(base, 8)?)?.to_vec()];
    let mut models = vec![base.get(word(base, 8)?..word(base, 12)?)?.to_vec()];
    for (i, &id) in ids.iter().enumerate() {
        let src = member(rooms, id)?;
        let mut def = entries[0].clone();
        def[..2].copy_from_slice(&(304 + i as u16).to_le_bytes());
        if id == 301 {
            def[2] = 1;
            def[16..20].copy_from_slice(&[2, 0, 1, 2]);
            for slot in 0..2 {
                let offset = (def.len() - 16) as u32;
                def[20 + slot * 4..24 + slot * 4].copy_from_slice(&offset.to_le_bytes());
                def.extend(member(clips?, slot + 1)?);
            }
        } else if matches!(id, FENCE | BACK_FENCE) {
            // The three looping clips of each electric fence.
            let first = if id == FENCE { 192 } else { 195 };
            def[16..20].copy_from_slice(&[1, 0, 3, 1]);
            for slot in 0..3 {
                let offset = (def.len() - 16) as u32;
                def[20 + slot * 4..24 + slot * 4].copy_from_slice(&offset.to_le_bytes());
                def.extend(member(clips?, first + slot)?);
            }
        } else if id == 292 {
            def[4..12].copy_from_slice(&[49, 1, 2, 0, 3, 0, 12, 0]);
        }
        entries.push(def);
        let tex = sheet(src)?;
        let mut model = station::geometry(src).ok()?;
        // Match the Kenon facade patch: the illuminated window uses light zero.
        if id == 292 {
            let attr = model.get_mut(652)?;
            if *attr != 0x84 {
                return None;
            }
            *attr = 0x81;
        }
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
            Ok(
                match tex
                    .textures
                    .iter()
                    .position(|t| t.name.strip_suffix(".1").unwrap_or(&t.name) == name)
                {
                    Some(index) => format!("{}_pl", alias(id, &tex, index)),
                    None => name.into(),
                },
            )
        })
        .ok()?;
        models.push(model);
    }
    if ids.contains(&301) {
        // Kenon emits the door before its parent.
        entries.swap(1, 2);
        models.swap(1, 2);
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

fn furniture_bank(base: &[u8], rooms: &[u8], ids: &[usize]) -> Option<Vec<u8>> {
    let mut textures = BTreeMap::new();
    let mut palettes = BTreeMap::new();
    for id in std::iter::once(0).chain(ids.iter().copied()) {
        let tex = sheet(if id == 0 { base } else { member(rooms, id)? })?;
        for i in 0..tex.textures.len() {
            // The TV only binds its first frame in the static room.
            if id == 19 && i > 0 {
                continue;
            }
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

fn route22(lands: &[u8]) -> Option<Vec<u8>> {
    let template = model(lands, 3)?;
    let lists: Vec<_> = GATE_LISTS.iter().map(|list| list.to_vec()).collect();
    let mut body = nsbmd::replace_map_lists(template, &lists)?;
    let model = nsbmd::parse(template)?;
    for (slot, name, w, h) in [
        (3, "km217_051", 32, 32),
        (9, "km229_045", 16, 16),
        (10, "km229_053", 8, 16),
        (11, "km231_047", 32, 32),
        (14, "km090_068", 8, 8),
        (15, "km217_036", 32, 32),
        (21, "km217_043", 16, 32),
    ] {
        let old = model.materials.get(slot)?.texture.as_deref()?;
        nsbmd::retarget_map_material(&mut body, slot, old, name, w, h, false, false)?;
    }
    let grid = 20 + body.len() as u32;
    let mut out = b"WB\x03\0".to_vec();
    for at in [20, grid, grid + 4 + 32 * 32 * 8, grid + GATE_GRID.len() as u32] {
        out.extend(at.to_le_bytes());
    }
    out.extend(body);
    out.extend(GATE_GRID);
    Some(out)
}

/// Vermilion Gym: land, texture bank and the two electric fences.
const GYM_LAND: usize = 313;
const GYM_BANK: usize = 49;
const FENCE: usize = 199;
const BACK_FENCE: usize = 200;

fn run(input: &[u8]) -> Option<Vec<u8>> {
    const GYM_IDS: &[usize] = &[1, 78, FENCE, BACK_FENCE];
    const SQUARE: &[usize] = &[292, 301, 322, 31];
    const SHOP_IDS: &[usize] = &[1, 19, 22, 51];
    let moon = |lands: &[u8], id, grid, ids| {
        assemble(model(lands, id)?.to_vec(), grid, member(lands, id)?, ids)
    };
    // The recipe ABI passes only file contents. Match each room's assembled
    // block to the furniture slots before building the two pieces of its pack.
    let shop_block = |block: &[u8]| {
        block.starts_with(b"WB")
            && word(block, 12).and_then(|at| word(block, at)) == Some(SHOP_IDS.len())
    };
    // Only the archive of animations holds a texture animation at this index.
    let fence_clips = |clips: &[u8]| member(clips, 192).is_some_and(|c| c.starts_with(b"BTA0"));
    match inputs(input)?[..] {
        [id, lands] if id == 1471u32.to_le_bytes() => route22(lands),
        [base] if base.starts_with(b"AB") => props::unlit_quads(base, "km_pokedex"),
        [items] if member(items, 142).is_some_and(|i| i.len() == 36) => {
            Some(member(items, 142)?.to_vec())
        }
        [banks, clips]
            if fence_clips(clips) && member(banks, GYM_BANK).is_some_and(|b| b.starts_with(b"BTX0")) =>
        {
            Some(member(banks, GYM_BANK)?.to_vec())
        }
        [lands, clips] if fence_clips(clips) => assemble(
            station::gym(model(lands, GYM_LAND)?).ok()?,
            GYM,
            member(lands, GYM_LAND)?,
            GYM_IDS,
        ),
        [base, rooms, clips]
            if base.starts_with(b"AB") && fence_clips(clips) && member(rooms, 301).is_none() =>
        {
            furniture(base, rooms, GYM_IDS, Some(clips))
        }
        [base, rooms, clips] if base.starts_with(b"BTX0") && fence_clips(clips) => {
            furniture_bank(base, rooms, GYM_IDS)
        }
        [banks] if member(banks, 13)?.starts_with(b"BTX0") => Some(member(banks, 13)?.to_vec()),
        [banks, rooms]
            if member(banks, 27).is_some_and(|b| b.starts_with(b"BTX0"))
                && member(rooms, 221).is_some() =>
        {
            Some(member(banks, 27)?.to_vec())
        }
        [base, field, clips] if member(field, 301).is_some() => {
            furniture(base, field, SQUARE, Some(clips))
        }
        [base, rooms, block] if base.starts_with(b"AB") && shop_block(block) => {
            furniture(base, rooms, SHOP_IDS, None)
        }
        [base, rooms, block] if base.starts_with(b"BTX0") && shop_block(block) => {
            furniture_bank(base, rooms, SHOP_IDS)
        }
        [base, field] if base.starts_with(b"BTX0") && member(field, 301).is_some() => {
            furniture_bank(base, field, SQUARE)
        }
        [lands, sheet] if sheet.starts_with(b"BTX0") => moon(lands, 394, EAST, SQUARE),
        [lands, field] if member(field, 301).is_some() => moon(lands, 393, WEST, SQUARE),
        [lands, rooms] if member(rooms, 221).is_some() && member(lands, 234).is_some() => assemble(
            station::gift_shop(model(lands, 234)?).ok()?,
            SHOP,
            member(lands, 234)?,
            SHOP_IDS,
        ),
        [lands] => block(
            station::hall(model(lands, station::HALL)?).ok()?,
            HALL,
            member(lands, station::HALL)?,
        ),
        [base, rooms] if base.starts_with(b"AB") => furniture(base, rooms, &PROPS, None),
        [base, rooms] if base.starts_with(b"BTX0") => furniture_bank(base, rooms, &PROPS),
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
