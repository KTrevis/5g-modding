use super::*;
use kenon_core::{g3d, image::Rgba};

pub struct Surface {
    pub width: usize,
    pub height: usize,
    pub transparent: bool,
    preview: Rgba,
}

impl Surface {
    pub fn new(preview: Rgba) -> Self {
        Self {
            width: preview.width,
            height: preview.height,
            transparent: preview.pixels.chunks_exact(4).any(|p| p[3] < 255),
            preview,
        }
    }

    pub fn pixels(&self) -> &[u8] {
        &self.preview.pixels
    }
}

pub type Atlas = BTreeMap<String, Surface>;

// A map keeps its texture names through all seasonal changes.
pub fn load(b: &Bridge) -> Result<Atlas> {
    let headers = b.member(Member { arc: 12, index: 0 })?;
    let area = headers
        .get(TEMPLATE * 48 + 2..TEMPLATE * 48 + 4)
        .ok_or("Missing template zone")?;
    let area = u16::from_le_bytes(area.try_into()?);
    let mut atlas = Atlas::new();
    for season in 0..4 {
        let bytes = maprender::ground_textures(b, area, season)?;
        let mut current = Atlas::new();
        for block in g3d::find_tex0(&bytes) {
            let set = g3d::Tex0::parse(block).ok_or("Cannot read TEX0")?;
            for (i, t) in set.textures.iter().enumerate() {
                let name = &t.name;
                if name.is_empty()
                    || name.len() > 13
                    || !name
                        .bytes()
                        .all(|c| c.is_ascii_alphanumeric() || b"._-".contains(&c))
                    || !set.palettes.iter().any(|p| p.name == format!("{name}_pl"))
                {
                    continue;
                }
                let Some(preview) = set.decode(i) else {
                    continue;
                };
                current.insert(name.clone(), Surface::new(preview));
            }
        }
        if season == 0 {
            atlas = current;
        } else {
            atlas.retain(|name, t| {
                current.get(name).is_some_and(|other| {
                    t.transparent |= other.transparent;
                    (t.width, t.height) == (other.width, other.height)
                })
            });
        }
    }
    if atlas.is_empty() {
        return Err("No texture supports all four seasons".into());
    }
    use kenon_core::trees::*;
    let sheets = packs::tree_sheets(b)?;
    for (index, names, aliases) in SHEETS {
        let bytes = &sheets[&(index, aliases == FLOCCESY)];
        let sheet = g3d::Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("Missing tree sheet")?)
            .ok_or("Invalid tree sheet")?;
        for (name, alias) in names.into_iter().zip(aliases) {
            let slot = sheet.textures.iter().position(|t| t.name == name).ok_or("Missing tree layer")?;
            atlas.insert(alias.into(), Surface::new(sheet.decode(slot).ok_or("Invalid tree layer")?));
        }
    }
    Ok(atlas)
}

pub fn validate(plan: &Plan, atlas: &Atlas) -> Result<()> {
    details::validate(plan, atlas)?;
    if let Some(road) = &plan.ring_road {
        for id in &road.materials {
            if !atlas.get(id).is_some_and(|s| !s.transparent) {
                return Err(format!(
                    "Zone {}: unknown or transparent boulevard surface {id}",
                    plan.zone
                )
                .into());
            }
        }
    }
    for (field, rows) in [
        ("rows", &plan.rows),
        ("north_approach", &plan.north_approach),
    ] {
        for (z, row) in rows.iter().enumerate() {
            for (x, cell) in row.iter().enumerate() {
                if let Some(id) = cell.texture() {
                    if !atlas.contains_key(id) {
                        return Err(format!("Zone {} {field}[{z}][{x}]: unknown texture {id:?}. See kenon-map assets or kenon-map textures",plan.zone).into());
                    }
                }
            }
        }
    }
    Ok(())
}

pub fn catalog(b: &Bridge, dir: Option<&Path>) -> Result<()> {
    let atlas = load(b)?;
    if let Some(dir) = dir {
        fs::create_dir(dir)?;
        let index: Vec<_> = atlas.iter().map(|(id, t)| serde_json::json!({"id":id, "width":t.width, "height":t.height, "transparent":t.transparent})).collect();
        save(&dir.join("index.json"), &serde_json::to_vec_pretty(&index)?)?;
        save(
            &dir.join("atlas.png"),
            &maprender::encode_png_fast(&contact_sheet(
                &atlas
                    .values()
                    .enumerate()
                    .map(|(i, t)| (i, &t.preview))
                    .collect::<Vec<_>>(),
            )),
        )?;
    }
    for (i, (name, t)) in atlas.iter().enumerate() {
        println!(
            "{i:02}  {name:16} {:3} × {:3}  {}",
            t.width,
            t.height,
            if t.transparent { "alpha" } else { "opaque" }
        );
        if let Some(dir) = dir {
            save(
                &dir.join(format!("{name}.png")),
                &maprender::encode_png_fast(&t.preview),
            )?;
        }
    }
    Ok(())
}

// Ten columns, in the same order as the CLI listing and JSON index.
pub fn contact_sheet(atlas: &[(usize, &Rgba)]) -> Rgba {
    const WIDTH: usize = 800;
    const DIGITS: [[u8; 5]; 10] = [
        [7, 5, 5, 5, 7],
        [2, 6, 2, 2, 7],
        [7, 1, 7, 4, 7],
        [7, 1, 7, 1, 7],
        [5, 5, 7, 1, 1],
        [7, 4, 7, 1, 7],
        [7, 4, 7, 5, 7],
        [7, 1, 2, 2, 2],
        [7, 5, 7, 5, 7],
        [7, 5, 7, 1, 7],
    ];
    let mut image = Rgba::new(WIDTH, atlas.len().div_ceil(10) * 88);
    for p in image.pixels.chunks_exact_mut(4) {
        p.copy_from_slice(&[30, 34, 40, 255]);
    }
    for (i, &(number, t)) in atlas.iter().enumerate() {
        let origin = (i / 10 * 88 + 4) * WIDTH + i % 10 * 80 + 8;
        // Match the square UV mapping used for a painted tile.
        for y in 0..64 {
            for x in 0..64 {
                let src = 4 * (y * t.height / 64 * t.width + x * t.width / 64);
                let dst = 4 * (origin + y * WIDTH + x);
                let bg = if (x / 8 + y / 8) % 2 == 0 { 180 } else { 230 };
                let alpha = t.pixels[src + 3] as u32;
                for c in 0..3 {
                    image.pixels[dst + c] =
                        ((t.pixels[src + c] as u32 * alpha + bg * (255 - alpha)) / 255) as u8;
                }
            }
        }
        let label = format!("{number:02}");
        for (n, digit) in label.bytes().enumerate() {
            for y in 0..10 {
                for x in 0..6 {
                    if DIGITS[(digit - b'0') as usize][y / 2] & (4 >> (x / 2)) != 0 {
                        let dst =
                            4 * (origin + (68 + y) * WIDTH + 32 - label.len() * 4 + n * 8 + x);
                        image.pixels[dst..dst + 3].fill(255);
                    }
                }
            }
        }
    }
    image
}
