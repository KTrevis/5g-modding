//! Static Magnet Train platform, shared by Kenon and the update generator.
use crate::{champion, g3d, nsbmd, texset};
use std::collections::BTreeMap;

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

pub const BANK: usize = 48;
pub const HALL: usize = 301;
pub const PLATFORM: usize = 264;

/// Split the model from its embedded texture block, as Black does.
pub fn geometry(file: &[u8]) -> Result<Vec<u8>> {
    let mdl = g3d::container_block(file, b"MDL0").ok_or("Missing station geometry")?;
    let mut out = file[..20].to_vec();
    out[8..12].copy_from_slice(&((20 + mdl.len()) as u32).to_le_bytes());
    out[14..16].copy_from_slice(&1u16.to_le_bytes());
    out[16..20].copy_from_slice(&20u32.to_le_bytes());
    out.extend(mdl);
    Ok(out)
}

/// The field model stops at the spring of the arch. The boarding scene
/// contains the glass, steel ribs and end window. Give its static scenery
/// the field model's closed train, leaving the cutscene actors out.
pub fn platform(field: &[u8], scene: &[u8]) -> Result<Vec<u8>> {
    let map = nsbmd::parse(field).ok_or("Invalid platform")?;
    let cinema = nsbmd::parse(scene).ok_or("Invalid boarding scene")?;
    if cinema.name != "kld_s01_m_m" || cinema.pos_scale != 128. || map.pos_scale != 128. {
        return Err("Unexpected Magnet Train model".into());
    }
    let mut body = geometry(scene)?;
    let mut lists = nsbmd::model_lists(&body).ok_or("Missing boarding geometry")?;
    let mut commands = vec![0x26, 0, 0, 0, 0, 2, 0, 1, 0x0b]; // Root node, visible, position scale.
    for draw in &cinema.draws {
        let name = cinema.materials[draw.material]
            .texture
            .as_deref()
            .unwrap_or("");
        let list = &mut lists[draw.shape];
        match draw.node {
            11 if name == "home_base" => {
                // Extend the south edge beyond the wide field camera. The model
                // scale is twice that of the standard four-tile quad encoder.
                let floor = [[0., 1., 36.], [64., 1., 36.], [64., 1., 20.], [0., 1., 20.]];
                let uv = floor.map(|[x, _, z]| [(x - 14.) * 16., (z - 14.) * 16.]);
                let points = floor.map(|[x, y, z]| [8. + x * 0.5, y * 0.5, 8. + z * 0.5]);
                list.extend(champion::quads([0x2040, 0x7fff], &[(points, uv)]));
                list.extend(border(-6., 44., -3., 29.));
            }
            11 => {} // Platform and canopy at their original coordinates.
            3 => {
                let src = map
                    .draws
                    .iter()
                    .find(|d| map.materials[d.material].texture.as_deref() == Some(name))
                    .ok_or("Missing train surface")?;
                let mut train = map.shapes[src.shape].clone();
                for v in train.iter_mut().flatten() {
                    v.pos[0] += 13. / 8.;
                }
                champion::keep_shape(list, &train, |_| false);
            }
            10 => {
                let mut sky = cinema.shapes[draw.shape].clone();
                for v in sky.iter_mut().flatten() {
                    // Extend the far light panel past the widescreen field of view.
                    v.pos[0] = 6.01;
                    v.pos[1] = if v.pos[1] < 0. { -5. } else { 6. };
                    v.pos[2] = if v.pos[2] < 0. { -4. } else { 6. };
                }
                champion::keep_shape(list, &sky, |_| false);
            }
            _ => {
                *list = vec![0; 4];
                continue;
            }
        }
        commands.extend([4, draw.material as u8, 5, draw.shape as u8]);
    }
    commands.extend([0x2b, 1]);
    nsbmd::replace_model_commands(&mut body, &commands).ok_or("Station command list too long")?;
    Ok(nsbmd::replace_map_lists(&body, &lists).ok_or("Cannot assemble platform")?)
}

pub fn bank(ground: &[u8], scene: &[u8]) -> Result<Vec<u8>> {
    let mut textures = BTreeMap::new();
    let mut palettes = BTreeMap::new();
    for file in [ground, scene] {
        let sheet =
            g3d::Tex0::parse(g3d::container_block(file, b"TEX0").ok_or("Missing station sheet")?)
                .ok_or("Invalid station sheet")?;
        for (i, t) in sheet.textures.iter().enumerate() {
            textures.insert(
                t.name.clone(),
                sheet.raw_texture(i).ok_or("Missing station image")?,
            );
        }
        for (i, p) in sheet.palettes.iter().enumerate() {
            palettes.insert(
                p.name.clone(),
                sheet.raw_palette(i).ok_or("Missing station palette")?,
            );
        }
    }
    texset::encode(&textures, &palettes, true)
}

/// Match the black clear colour around the original hall, even on wide screens.
pub fn hall(field: &[u8]) -> Result<Vec<u8>> {
    interior(field, "yst_fl01", [-6., 28., -6., 34.])
}

/// The original HGSS camera never shows the space outside the room.
pub fn gift_shop(field: &[u8]) -> Result<Vec<u8>> {
    interior(field, "kusu_fl03", [-8., 21., -8., 25.])
}

/// Vermilion Gym. The corridor to Lt. Surge leaves a wide gap on both sides.
pub fn gym(field: &[u8]) -> Result<Vec<u8>> {
    interior(field, "mg09_r01", [-12., 25., -8., 34.])
}

fn interior(field: &[u8], texture: &str, bounds: [f32; 4]) -> Result<Vec<u8>> {
    let model = nsbmd::parse(field).ok_or("Invalid HGSS interior")?;
    let floor = model
        .draws
        .iter()
        .find(|d| model.materials[d.material].texture.as_deref() == Some(texture))
        .ok_or("Missing interior floor")?;
    let border = border(bounds[0], bounds[1], bounds[2], bounds[3]);
    Ok(nsbmd::extend_shape(field, floor.shape, &border).ok_or("Cannot seal interior")?)
}

/// Seal the floor and three edges, leaving the camera side open.
fn border(left: f32, right: f32, north: f32, south: f32) -> Vec<u8> {
    let uv = [[0., 0.]; 4];
    let mut faces = vec![(
        [
            [left, -3., south],
            [right, -3., south],
            [right, -3., north],
            [left, -3., north],
        ],
        uv,
    )];
    let edges = [[left, south], [left, north], [right, north], [right, south]];
    for edge in edges.windows(2) {
        let [[x, z], [u, v]] = [edge[0], edge[1]];
        faces.push(([[x, -3., z], [u, -3., v], [u, 16., v], [x, 16., z]], uv));
    }
    champion::quads([0x2040, 0], &faces)
}
