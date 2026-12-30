//! Fixed tree palettes for Kanto's outdoor banks, shared with the WASM importer.
use crate::{
    g3d::{self, Tex0},
    texset,
};
use std::collections::BTreeMap;

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

// Black a/0/1/4 members. Keep the side and both crown layers together.
pub const FLOCCESY: [&str; 3] = ["ki06ax", "ki06bx", "ki06dx"];
pub const FIR: [&str; 3] = ["ki00a2", "ki00b2", "ki00d2"];
pub const AMBER: [&str; 3] = ["ki04ax", "ki04bx", "ki04dx"];
pub const BLUE: [&str; 3] = ["ki05ax", "ki05bx", "ki05dx"];
pub const GREEN: [&str; 3] = ["ki02ax", "ki02bx", "ki02dx"];
pub const ROUND: [&str; 3] = ["ki03ax", "ki03bx", "ki03dx"];

pub type Layers = [&'static str; 3];
// Source archive member, original names and names in the shared Kanto bank.
// The fourth entry comes from Black 2's spring Floccesy Town sheet.
pub const SHEETS: [(usize, Layers, Layers); 4] = [
    (106, FIR, FIR),
    (4, ROUND, AMBER),
    (5, GREEN, BLUE),
    (214, ROUND, FLOCCESY),
];

pub fn sheets(area: usize) -> &'static [(usize, Layers, Layers)] {
    match area {
        282 => &SHEETS[..1],
        283 => &SHEETS[..3],
        284 => &SHEETS,
        _ => &[],
    }
}

fn set(bytes: &[u8]) -> Result<Tex0<'_>> {
    Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("Missing tree bank")?)
        .ok_or_else(|| "Invalid tree bank".into())
}

pub fn bank<'a>(
    base: &[u8],
    area: usize,
    mut source: impl FnMut(usize, bool) -> Option<&'a [u8]>,
) -> Result<Vec<u8>> {
    let base = set(base)?;
    let mut images = BTreeMap::new();
    let mut colors = BTreeMap::new();
    for (i, t) in base.textures.iter().enumerate() {
        images.insert(
            t.name.clone(),
            base.raw_texture(i).ok_or("Missing base texture")?,
        );
    }
    for (i, p) in base.palettes.iter().enumerate() {
        colors.insert(
            p.name.clone(),
            base.raw_palette(i).ok_or("Missing base palette")?,
        );
    }
    for &(index, names, aliases) in sheets(area) {
        let sheet = set(source(index, aliases == FLOCCESY).ok_or("Missing source for tree bank")?)?;
        for (name, alias) in names.into_iter().zip(aliases) {
            let i = sheet
                .textures
                .iter()
                .position(|t| t.name == name)
                .ok_or("Missing tree texture")?;
            images.insert(
                alias.into(),
                sheet.raw_texture(i).ok_or("Missing tree pixels")?,
            );
            colors.insert(
                format!("{alias}_pl"),
                sheet.standalone_palette(i).ok_or("Missing tree palette")?,
            );
        }
    }
    texset::encode(&images, &colors, true)
}
