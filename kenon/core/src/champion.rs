//! The Champion's room of the Kanto mod. Kenon and the players' WebAssembly
//! generator (`updates/generators/champion`) both build it with this code.
use crate::{
    g3d::{self, Tex0},
    nsbmd, texset,
};
use std::collections::BTreeMap;

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
pub type Point = [f32; 3];
type Quad = ([Point; 4], [[f32; 2]; 4]);

/// This land in a plan selects the room: the Elite Four's walkway (291) with
/// the columns of HeartGold's land 295 over a pool.
pub const LAND: usize = 295;
/// Bank of Black's pond in its archive `a/0/1/4`.
pub const WATER: usize = 98;
/// Bank of Black's Royal Unova in the same archive, and the wood around its
/// cabin doors.
pub const LINER: usize = 265;
/// Imported bank of the S.S. Anne, which gets that wood.
pub const DOOR_BANK: usize = 282;
pub const DOOR_FRAME: &str = "km265_027";

const NAMES: [(&str, &str); 11] = [
    ("gof_f01", "lgc_f01"),
    ("gof_grid2", "lgc_grid2"),
    ("gof_kabe1", "lgc_kabe1"),
    ("gof_kabe2", "lgc_kabe2"),
    ("gof_mark", "lgc_mark"),
    ("gof_mon1", "lgc_mon1"),
    ("gof_mon2", "lgc_mon2"),
    ("gof_mon3", "lgc_mon3"),
    ("gof_w01", "lgc_water"),
    ("gof_1_yobi1", "lgc_hasira"),
    ("gof_1_yobi2", "lgc_dai"),
];

/// Draw quads as one display list. The first word selects the GX COLOR or
/// NORMAL command, the second holds its value.
pub fn quads([command, value]: [u32; 2], faces: &[Quad]) -> Vec<u8> {
    let mut bytes = Vec::new();
    let mut word = |v: u32| bytes.extend(v.to_le_bytes());
    word(command);
    word(1); // BEGIN quads
    word(value);
    for (points, uv) in faces {
        for i in [0, 2] {
            word(0x23222322);
            for k in [i, i + 1] {
                let [x, y, z] = vtx16(points[k]);
                word(half_words(uv[k][0] * 16., uv[k][1] * 16.));
                word(x | y << 16);
                word(z);
            }
        }
    }
    word(0x41);
    bytes
}

pub fn half_words(a: f32, b: f32) -> u32 {
    (a.round() as i16 as u16 as u32) | ((b.round() as i16 as u16 as u32) << 16)
}

pub fn vtx16([x, y, z]: Point) -> [u32; 3] {
    [x - 16., y, z - 16.].map(|v| (v * 1024.).round() as i16 as u16 as u32)
}

/// Black surround of the League rooms. HGSS clears to black. Black's wider
/// camera would show the sky outside the shell.
pub fn backdrop() -> Vec<u8> {
    let uv = [[0., 16.], [16., 16.], [16., 0.], [0., 0.]];
    let mut faces = vec![(
        [[-12., -4., 36.], [36., -4., 36.], [36., -4., -12.], [-12., -4., -12.]],
        uv.map(|p| p.map(|v| v * 48.)),
    )];
    // Seal the horizon behind the ribs and spires for low battle angles.
    for edge in [[-3., 25.], [-3., -2.], [16., -2.], [16., 25.]].windows(2) {
        let [[x, z], [u, v]] = [edge[0], edge[1]];
        faces.push(([[x, -4., z], [u, -4., v], [u, 12., v], [x, 12., z]], uv));
    }
    quads([0x2040, 0], &faces)
}

/// Preserve the native colour and UV on each retained triangle.
pub fn keep_shape(
    list: &mut Vec<u8>,
    triangles: &[nsbmd::Triangle],
    remove: impl Fn(&nsbmd::Triangle) -> bool,
) {
    list.clear();
    list.extend([0x40, 0, 0, 0, 0, 0, 0, 0]);
    for tri in triangles {
        if remove(tri) {
            continue;
        }
        for v in tri {
            list.extend([0x20, 0x22, 0x23, 0]); // COLOR, TEXCOORD, VTX_16
            let [r, g, b] = v.color.map(|c| (c * 31.).round() as u32);
            list.extend((r | g << 5 | b << 10).to_le_bytes());
            for t in v.uv {
                list.extend(((t * 16.) as i16).to_le_bytes());
            }
            for c in v.pos {
                list.extend(((c * 4096.) as i16).to_le_bytes());
            }
            list.extend([0; 2]);
        }
    }
    list.extend([0x41, 0, 0, 0]);
}

fn furnish(model: &nsbmd::Model, hall: &nsbmd::Model, lists: &mut [Vec<u8>]) {
    // Four pairs of columns, moved from HeartGold's longer hall.
    let colonnade = |material: &str| -> Vec<nsbmd::Triangle> {
        hall.draws
            .iter()
            .filter(|d| hall.materials[d.material].name == material)
            .flat_map(|d| &hall.shapes[d.shape])
            .filter(|tri| {
                // Leave the rear wall and the statues in the aisle.
                tri.iter().all(|v| {
                    !(1.1..11.9).contains(&(v.pos[0] * 4. + 16.)) && v.pos[2] * 4. + 16. > 2.9
                })
            })
            .map(|tri| {
                let middle = tri.iter().map(|v| v.pos[2] * 4. + 16.).sum::<f32>() / 3.;
                let shift = match middle {
                    z if z < 7. => 0.,
                    z if z < 13. => -1.4,
                    z if z < 20. => -2.8,
                    _ => -5.2,
                };
                tri.map(|mut v| {
                    v.pos[2] += shift / 4.;
                    if material == "dai2_2" {
                        // Carry the plinths to the far side of the columns.
                        let x = v.pos[0] * 4. + 16.;
                        if x < -0.2 {
                            v.pos[0] = (-2.1 - 16.) / 4.;
                        } else if x > 13.2 {
                            v.pos[0] = (15.1 - 16.) / 4.;
                        }
                    }
                    if v.pos[1] < 0.05 {
                        // The plinths stand in the pool.
                        v.pos[1] = -0.75;
                        v.color = [0.35, 0.4, 0.55];
                    }
                    v
                })
            })
            .collect()
    };
    for draw in &model.draws {
        let list = &mut lists[draw.shape];
        let shape = &model.shapes[draw.shape];
        match model.materials[draw.material].texture.as_deref() {
            Some("gof_1_yobi1") => keep_shape(list, &colonnade("hasira"), |_| false),
            Some("gof_1_yobi2") => keep_shape(list, &colonnade("dai2_2"), |_| false),
            // The native lamp turns the white balustrade brown.
            Some("gof_mon2") => keep_shape(list, shape, |_| false),
            // Keep the rear wall. The side vaults and gates give way to the columns.
            Some("gof_kabe1") => keep_shape(list, shape, |tri| {
                tri.iter().any(|v| !(-1.1..14.1).contains(&(v.pos[0] * 4. + 16.)))
                    || tri.iter().any(|v| v.pos[2] * 4. + 16. > 2.6)
            }),
            Some("gof_mon3") => keep_shape(list, shape, |tri| {
                tri.iter().any(|v| v.pos[2] * 4. + 16. > 5.)
            }),
            Some("gof_w01") => {
                // Fade the pool into the dark around the hall.
                let mut pool = Vec::new();
                let vertex = |x: f32, z: f32| {
                    let edge = (x + 3.).min(16. - x).min(z + 2.).min(25. - z);
                    let light = (edge / 4.).clamp(0., 1.);
                    nsbmd::Vertex {
                        pos: [(x - 16.) / 4., -1.2 / 4., (z - 16.) / 4.],
                        uv: [x * 16., z * 16.],
                        color: [light; 3],
                        normal: [0.; 3],
                    }
                };
                for xs in [-3., 1., 12., 16.].windows(2) {
                    for zs in [-2., 2., 21., 25.].windows(2) {
                        let [a, b, c, d] = [
                            vertex(xs[0], zs[1]), vertex(xs[1], zs[1]),
                            vertex(xs[1], zs[0]), vertex(xs[0], zs[0]),
                        ];
                        pool.extend([[a, b, c], [a, c, d]]);
                    }
                }
                keep_shape(list, &pool, |_| false);
            }
            _ => {}
        }
    }
}

/// The room's model, from the League's land 291 and the Champion's land 295.
pub fn model(league: &[u8], hall: &[u8]) -> Result<Vec<u8>> {
    let source = nsbmd::parse(league).ok_or("Invalid League model")?;
    let hall = nsbmd::parse(hall).ok_or("Invalid Champion model")?;
    let floor = source
        .draws
        .iter()
        .find(|d| source.materials[d.material].texture.as_deref() == Some("gof_f01"))
        .ok_or("Missing League floor")?;
    let mut lists = nsbmd::model_lists(league).ok_or("Missing League geometry")?;
    furnish(&source, &hall, &mut lists);
    lists[floor.shape].extend(backdrop());
    let mut body = nsbmd::replace_map_lists(league, &lists).ok_or("Cannot edit League model")?;
    for range in nsbmd::binding_ranges(&body).ok_or("Missing League bindings")? {
        texset::rebind(&mut body[range], |name| {
            let key = name.strip_suffix("_pl").unwrap_or(name);
            Ok(match NAMES.iter().find(|(old, _)| *old == key) {
                Some((_, new)) => name.replacen(key, new, 1),
                None => name.into(),
            })
        })?;
    }
    Ok(body)
}

/// Collisions and heights of `maps/plans/champion.json`, as Kenon compiles them.
fn tiles() -> impl Iterator<Item = [u8; 8]> {
    (0..32 * 32).map(|i| {
        let (x, z) = (i % 32, i / 32);
        let open = match z {
            4 | 20 => x == 6,
            5 | 8..=12 => (2..=10).contains(&x),
            6 | 7 | 13..=19 => (5..=7).contains(&x),
            _ => false,
        };
        let plane = match z {
            6 | 7 if open => 0x003b_0008u32, // Stairs up to the arch.
            0..=5 => 35 << 16,
            6 => 14 << 16,
            _ => 0,
        };
        let mut tile = [0; 8];
        tile[..4].copy_from_slice(&plane.to_le_bytes());
        tile[6] = if open { 128 } else { 1 };
        tile
    })
}

/// The whole map block `a/0/0/8/1560`.
pub fn block(league: &[u8], hall: &[u8]) -> Result<Vec<u8>> {
    let body = model(league, hall)?;
    let grid = 20 + body.len() as u32;
    let objects = grid + 4 + 1024 * 8;
    let mut out = b"WB\x03\0".to_vec();
    for offset in [20, grid, objects, objects + 4] {
        out.extend(offset.to_le_bytes());
    }
    out.extend(body);
    out.extend([32, 0, 32, 0]);
    out.extend(tiles().flatten());
    out.extend([0; 4]);
    Ok(out)
}

fn set(bytes: &[u8]) -> Result<Tex0<'_>> {
    let block = g3d::container_block(bytes, b"TEX0").ok_or("Missing BTX0")?;
    Ok(Tex0::parse(block).ok_or("Invalid TEX0")?)
}

type Images = BTreeMap<String, g3d::RawTexture>;
type Colors = BTreeMap<String, g3d::RawPalette>;

fn contents(base: &Tex0) -> Result<(Images, Colors)> {
    let mut images = BTreeMap::new();
    let mut colors = BTreeMap::new();
    for (i, t) in base.textures.iter().enumerate() {
        images.insert(t.name.clone(), base.raw_texture(i).ok_or("Missing base texture")?);
    }
    for (i, p) in base.palettes.iter().enumerate() {
        colors.insert(p.name.clone(), base.raw_palette(i).ok_or("Missing base palette")?);
    }
    Ok((images, colors))
}

/// Add the wood around Black's cabin doors to the texture bank `base`.
pub fn door_frame(base: &[u8], liner: &[u8]) -> Result<Vec<u8>> {
    let (base, liner) = (set(base)?, set(liner)?);
    let (mut images, mut colors) = contents(&base)?;
    let i = liner.textures.iter().position(|t| t.name == "maq_rm02").ok_or("Missing door frame")?;
    images.insert(DOOR_FRAME.into(), liner.raw_texture(i).ok_or("Missing door frame pixels")?);
    let palette = liner.standalone_palette(i).ok_or("Missing door frame palette")?;
    colors.insert(format!("{DOOR_FRAME}_pl"), palette);
    texset::encode(&images, &colors, true)
}

pub const BRIDGE_BANK: usize = 283;
pub const BRIDGE_TEXTURES: [(&str, &str); 3] = [
    ("a12_gbb1", "hg013_000"),
    ("a12_gbb2", "hg013_001"),
    ("a12_gbb3", "hg013_002"),
];

/// Insert the post, planks and edging from HeartGold terrain bank 13.
pub fn nugget_bridge(base: &[u8], source: &[u8]) -> Result<Vec<u8>> {
    let (base, sheet) = (set(base)?, set(source)?);
    let (mut images, mut colors) = contents(&base)?;
    for (name, _) in BRIDGE_TEXTURES {
        let i = sheet.textures.iter().position(|t| t.name == name).ok_or("Missing bridge texture")?;
        images.insert(name.into(), sheet.raw_texture(i).ok_or("Missing bridge pixels")?);
        colors.insert(format!("{name}_pl"), sheet.standalone_palette(i).ok_or("Missing bridge palette")?);
    }
    texset::encode(&images, &colors, true)
}

/// Add white marble and silver to the texture bank `base`. The patterns come
/// from the League (41), HeartGold's Champion (65) and Black's pond. They keep
/// their shading and get names of their own beside the other rooms.
pub fn bank(base: &[u8], league: &[u8], hall: &[u8], water: &[u8]) -> Result<Vec<u8>> {
    let [base, league, hall, water] = [set(base)?, set(league)?, set(hall)?, set(water)?];
    let (mut images, mut colors) = contents(&base)?;
    // Shadow, mid tone and highlight of each surface.
    const MARBLE: [u32; 3] = [0x39415a, 0xa4acc0, 0xffffff];
    const PAVING: [u32; 3] = [0x6a7288, 0xc0c6d4, 0xf2f4fa];
    const SILVER: [u32; 3] = [0x20283c, 0x74809c, 0xe6eefc];
    const SEAL: [u32; 3] = [0x5a6684, 0xc4d4f0, 0xffffff];
    const NIGHT: [u32; 3] = [0x101a34, 0x24365c, 0x5878a8];
    for (bank, source, id, [low, mid, high]) in [
        (&league, "gof_f01", "lgc_f01", PAVING),
        (&league, "gof_grid2", "lgc_grid2", SILVER),
        (&league, "gof_kabe1", "lgc_kabe1", MARBLE),
        (&league, "gof_kabe2", "lgc_kabe2", MARBLE),
        (&league, "gof_mark", "lgc_mark", SEAL),
        (&league, "gof_mon1", "lgc_mon1", MARBLE),
        (&league, "gof_mon2", "lgc_mon2", MARBLE),
        (&league, "gof_mon3", "lgc_mon3", MARBLE),
        (&hall, "chp_hasira1", "lgc_hasira", MARBLE),
        (&hall, "chp_dai2", "lgc_dai", MARBLE),
        (&water, "g_mizu2", "lgc_water", NIGHT),
    ] {
        let i = bank.textures.iter().position(|t| t.name == source).ok_or("Missing Champion texture")?;
        images.insert(id.into(), bank.raw_texture(i).ok_or("Missing Champion pixels")?);
        let mut palette = bank.standalone_palette(i).ok_or("Missing Champion palette")?;
        let light = |pair: &[u8]| {
            let c = u16::from_le_bytes([pair[0], pair[1]]);
            let [r, g, b] = [c & 31, (c >> 5) & 31, (c >> 10) & 31].map(f32::from);
            0.3 * r + 0.5 * g + 0.2 * b
        };
        let tones: Vec<f32> = palette.data.chunks_exact(2).map(light).collect();
        let least = tones.iter().copied().fold(f32::MAX, f32::min);
        let most = tones.iter().copied().fold(f32::MIN, f32::max);
        for (pair, tone) in palette.data.chunks_exact_mut(2).zip(tones) {
            let t = (tone - least) / (most - least).max(1.);
            let (from, to, t) = if t < 0.5 { (low, mid, t * 2.) } else { (mid, high, t * 2. - 1.) };
            let channel = |shift: u32| {
                let [a, b] = [from, to].map(|c| ((c >> shift) & 255) as f32);
                ((a + (b - a) * t) / 8.) as u16
            };
            let color = channel(16) | channel(8) << 5 | channel(0) << 10;
            pair.copy_from_slice(&color.to_le_bytes());
        }
        colors.insert(format!("{id}_pl"), palette);
    }
    texset::encode(&images, &colors, true)
}
