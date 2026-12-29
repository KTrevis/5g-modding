//! Rebuild a Nitro texture set. Preserve native pixels, formats and palette flags.
use super::*;
use kenon_core::g3d::{RawPalette, RawTexture, Tex0};

fn paint(palette: &mut RawPalette, colors: &[u32]) {
    for (pair, &rgb) in palette.data.chunks_exact_mut(2).zip(colors) {
        let bgr = ((rgb >> 19) & 31) | ((rgb >> 6) & 992) | ((rgb << 7) & 31744);
        pair.copy_from_slice(&(bgr as u16).to_le_bytes());
    }
}

#[derive(Default)]
pub struct Pack {
    images: BTreeMap<String, RawTexture>,
    colors: BTreeMap<String, RawPalette>,
}

fn put16(b: &mut [u8], i: usize, n: usize) -> Result<()> {
    b[i..i + 2].copy_from_slice(&u16::try_from(n)?.to_le_bytes());
    Ok(())
}
fn put32(b: &mut [u8], i: usize, n: usize) {
    b[i..i + 4].copy_from_slice(&(n as u32).to_le_bytes());
}

// Nitro switches from linear search to a Patricia tree at 16 entries.
// Each node branches on the highest differing bit of a padded 128-bit name.
pub fn dictionary(records: Vec<(&str, Vec<u8>)>, stride: usize) -> Result<Vec<u8>> {
    let n = records.len();
    if n > 255 {
        return Err("Texture dictionary exceeds 255 entries".into());
    }
    let sub = 12 + 4 * n;
    let size = sub + 4 + n * (stride + 16);
    let mut out = vec![0; size];
    out[1] = n as u8;
    put16(&mut out, 2, size)?;
    put16(&mut out, 4, 8)?;
    put16(&mut out, 6, sub)?;
    put16(&mut out, sub, stride)?;
    put16(&mut out, sub + 2, 4 + n * stride)?;
    let mut keys = vec![0u128];
    let mut tree = vec![[127, 0, 0, 0]];
    for (i, (name, record)) in records.into_iter().enumerate() {
        if !name.is_ascii() || name.len() > 16 || name.is_empty() {
            return Err(format!("Invalid Nitro name {name}").into());
        }
        let mut bytes = [0; 16];
        bytes[..name.len()].copy_from_slice(name.as_bytes());
        let at = sub + 4 + i * stride;
        out[at..at + stride].copy_from_slice(&record);
        let at = sub + 4 + n * stride + i * 16;
        out[at..at + 16].copy_from_slice(&bytes);
        let key = u128::from_le_bytes(bytes);
        let branch = |bit: u8| 1 + ((key >> bit) & 1) as usize;
        let mut parent = 0;
        let mut child = tree[0][1] as usize;
        while tree[parent][0] > tree[child][0] {
            parent = child;
            child = tree[parent][branch(tree[parent][0])] as usize;
        }
        let bit = (key ^ keys[child])
            .checked_ilog2()
            .ok_or("Duplicate Nitro name")? as u8;
        parent = 0;
        child = tree[0][1] as usize;
        while tree[parent][0] > tree[child][0] && tree[child][0] > bit {
            parent = child;
            child = tree[parent][branch(tree[parent][0])] as usize;
        }
        let mut node = [bit, child as u8, child as u8, i as u8];
        node[branch(bit)] = (i + 1) as u8;
        let dir = branch(tree[parent][0]);
        tree[parent][dir] = (i + 1) as u8;
        tree.push(node);
        keys.push(key);
    }
    for (i, node) in tree.into_iter().enumerate() {
        out[8 + i * 4..12 + i * 4].copy_from_slice(&node);
    }
    Ok(out)
}

fn section<'a, const N: usize>(
    items: impl Iterator<Item = (&'a String, &'a [u8; N], &'a Vec<u8>)>,
) -> Result<(Vec<u8>, Vec<u8>)> {
    let mut records = vec![];
    let mut data = vec![];
    let mut offsets = BTreeMap::new();
    for (name, params, bytes) in items {
        let offset = *offsets.entry(bytes).or_insert_with(|| {
            let offset = data.len() / 8;
            data.extend_from_slice(bytes);
            data.resize(data.len().next_multiple_of(8), 0);
            offset
        });
        let mut rec = u16::try_from(offset)?.to_le_bytes().to_vec();
        rec.extend_from_slice(params);
        records.push((name.as_str(), rec));
    }
    Ok((dictionary(records, N + 2)?, data))
}
/// Change only pairing names. Keep the lists of target material indices intact.
pub fn rebind(data: &mut [u8], mut bind: impl FnMut(&str) -> Result<String>) -> Result<()> {
    let count = data[1] as usize;
    let sub = 12 + count * 4;
    let stride = u16::from_le_bytes(
        data.get(sub..sub + 2)
            .ok_or("Invalid binding table")?
            .try_into()?,
    ) as usize;
    if data.len() != sub + 4 + count * (stride + 16) {
        return Err("Invalid binding size".into());
    }
    let mut names = vec![];
    for raw in data[sub + 4 + count * stride..].chunks_exact(16) {
        names.push(bind(std::str::from_utf8(raw)?.trim_end_matches('\0'))?);
    }
    let entries = names
        .iter()
        .enumerate()
        .map(|(i, name)| {
            let at = sub + 4 + i * stride;
            (name.as_str(), data[at..at + stride].to_vec())
        })
        .collect();
    data.copy_from_slice(&dictionary(entries, stride)?);
    Ok(())
}

pub const PANELS: &str = "km_panels";

pub const PIPE: &str = "km_pipe";
pub const LIFT_FRAME: &str = "hg_ele_ent";
pub const LIFT: &str = "km_lift";
pub const MALL: &str = "km_mall";
pub const GRAVES: &str = "km_graves";
pub const ICE: &str = "km_ice";
pub const FROST: &str = "km_frost";
// The same sheet over the brown floor of the volcanic palette.
pub const DIRT_SAND: &str = "km_dirt_sand";
pub const SLATE_SAND: &str = "km_slate_sand";
pub const ICE_SAND: &str = "km_ice_sand";
pub const BLUE_SAND: &str = "km_blue_sand";
// Town lawn over a pavement that has no curb in its own sheet.
pub const LAWN_EDGE: &str = "hg_ve_dirt";
pub const CAVE_SAND: &str = "km_cavesand";
pub const SAFFRON_FENCE: &str = "hg_sa_fence";
pub const POKEDEX: &str = "km_pokedex";
pub const OPTICS: &str = "km254_056hof";
pub const ARCADE: &str = "km_arcade";
pub const TOWER: &str = "km_tower";
pub const POOL: &str = "km_pool";

// Shared UV layout for the indexed League sheets (see mesh/league.rs).
pub fn league_sheet(id: &str) -> Option<&'static [u8]> {
    Some(match id {
        "km_lg_ice" => include_bytes!("league/ice.png"),
        "km244_040king" => include_bytes!("league/crown.png"),
        "km254_056hof" => include_bytes!("league/laurel.png"),
        "km_dojo" => include_bytes!("league/dojo.png"),
        "km_ghost" => include_bytes!("league/ghost.png"),
        "km_dragon" => include_bytes!("league/dragon.png"),
        _ => return None,
    })
}

// Town sheets use 16 texels per tile. The first 32 rows hold the
// repeating pavement. Bordered streets reserve rows 32–47 for the curb.
pub fn town_sheet(id: &str) -> Option<&'static [u8]> {
    // Room floors repeat at 16 texels per tile. Wall panels use 16 × 32.
    if id.starts_with("hg_i_") {
        macro_rules! room {
            ($($name:literal),+ $(,)?) => {
                match id {
                    $($name => Some(rom_asset!(concat!("kenon/core/src/bin/kenon-map/hgss/room/", $name, ".png")).as_slice())),+,
                    _ => None,
                }
            };
        }
        return room!(
            "hg_i_gamead", "hg_i_games", "hg_i_gamew", "hg_i_wood", "hg_i_oak", "hg_i_warm", "hg_i_straw", "hg_i_pine",
            "hg_i_sand", "hg_i_lilac", "hg_i_sea", "hg_i_lab", "hg_i_mart",
            "hg_i_mall", "hg_i_lobby", "hg_i_office", "hg_i_gate", "hg_i_diner",
            "hg_i_dojo", "hg_i_hide", "hg_i_tower", "hg_i_casino", "hg_i_ship",
            "hg_i_gym", "hg_i_plant", "hg_i_power", "hg_i_cream", "hg_i_blue",
            "hg_i_paper", "hg_i_panel", "hg_i_maple", "hg_i_steel", "hg_i_tile",
            "hg_i_shipw", "hg_i_shopw", "hg_i_labw", "hg_i_gatew", "hg_i_hidew",
            "hg_i_dark", "hg_i_rugred", "hg_i_rugblu", "hg_i_ruggrn", "hg_i_rugpur",
            "hg_i_dep1", "hg_i_dep2", "hg_i_dep3", "hg_i_depw", "hg_i_depgr",
            "hg_i_deppu", "hg_i_depbl", "hg_i_gaz", "hg_i_gfu",
            "hg_i_gve", "hg_i_gvi", "hg_i_mft",
            "hg_i_muse", "hg_i_club",
        );
    }
    match id {
        "hg_ce_path" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_ce_path.png")),
        "hg_ce_walk" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_ce_walk.png")),
        "hg_fu_path" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_fu_path.png")),
        "hg_grass" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_grass.png")),
        "hg_lavbrick" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_lavbrick.png")),
        "hg_lavender" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_lavender.png")),
        "hg_pave" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_pave.png")),
        "hg_pewter" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_pewter.png")),
        "hg_cy_gate" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_cy_gate.png")),
        SAFFRON_FENCE => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_sa_fence.png")),
        "hg_sa_cover" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_sa_cover.png")),
        "hg_sa_path" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_sa_path.png")),
        "hg_sa_tile" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_sa_tile.png")),
        "hg_sa_walk" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_sa_walk.png")),
        "hg_ve_dirt" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_ve_dirt.png")),
        "hg_ve_ew" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_ve_ew.png")),
        "hg_ve_ns" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_ve_ns.png")),
        "hg_ve_sand" => Some(rom_asset!("kenon/core/src/bin/kenon-map/hgss/hg_ve_sand.png")),
        _ => None,
    }
}

fn indexed_png(id: &str) -> Option<&'static [u8]> {
    match id {
        POKEDEX => Some(include_bytes!("league/pokedex.png")),
        "km_sky" => Some(include_bytes!("league/sky.png")),
        "km_basalt" => Some(include_bytes!("league/basalt.png")),
        "km_magma" => Some(include_bytes!("league/magma.png")),
        "km_fossil" => Some(include_bytes!("league/fossil.png")),
        _ => league_sheet(id).or_else(|| town_sheet(id)),
    }
}

// HeartGold paints its town lawns mint. Give them the green of the meadows
// around them (michi03b), from the open lawn to the shade along a curb.
fn lawn(rgb: u32) -> u32 {
    match rgb {
        0x73deac => 0xb1f68b,
        0x73d5ac => 0xa4ee83,
        0x6acda4 => 0x94de7b,
        0x62bd9c => 0x7bc56a,
        0x73a48b => 0x7ba473,
        0x739784 | 0x739483 | 0x6a9483 => 0x73946a,
        0x6a8b73 => 0x6a8b62,
        _ => rgb,
    }
}

pub fn is_generated(id: &str) -> bool {
    matches!(id, "km_rail" | "km_farlight") || indexed_png(id).is_some()
        || matches!(id, TOWER | ARCADE | PANELS | POOL | ICE | FROST | CAVE_SAND | DIRT_SAND | SLATE_SAND | ICE_SAND | BLUE_SAND |  PIPE | MALL | LIFT | LIFT_FRAME | GRAVES)
}

pub fn preview(id: &str) -> Result<kenon_core::image::Rgba> {
    let mut pack = Pack::default();
    pack.generated(id)?;
    let bytes = pack.encode()?;
    Tex0::parse(&bytes[20..])
        .and_then(|set| set.decode(0))
        .ok_or_else(|| "Cannot read tile texture".into())
}

/// Five-bit colour of the hidden stars.
const STAR: [u16; 3] = [3, 19, 30];

impl Pack {
    pub fn slate_rock(&mut self, name: &str) {
        for pair in self.colors.get_mut(name).unwrap().data.chunks_exact_mut(2) {
            let c = u16::from_le_bytes([pair[0], pair[1]]);
            let v = c & 31; // Red carries the highlights in the brown rock palette.
            let slate = v * 4 / 5 | ((v * 9 / 10) << 5) | (v << 10);
            pair.copy_from_slice(&slate.to_le_bytes());
        }
    }

    pub fn crimson(&mut self, name: &str) {
        for pair in self.colors.get_mut(name).unwrap().data.chunks_exact_mut(2) {
            let c = u16::from_le_bytes([pair[0], pair[1]]);
            let v = (c & 31).max((c >> 5) & 31).max(c >> 10 & 31);
            let red = v | ((v * v / 64) << 5) | ((v / 4) << 10);
            pair.copy_from_slice(&red.to_le_bytes());
        }
    }

    // Keep HeartGold's indexed patterns. Only change the colour tables.
    // Restrict bank 26 to the hall. Preserve the screens, plants and shop products.
    pub fn league_lobby(&mut self, bank: &Tex0, surround: &Tex0) -> Result<()> {
        for name in [
            "bike_02_2", "fs_room4", "fs_room5", "fs_room8", "fs_room9",
            "p_lea_fs1", "p_lea_fs2", "p_lea_fs3", "p_lea_fs4", "p_lea_kabe1",
            "p_lea_kabe2", "p_lea_mark3", "p_lea_mark4", "p_lea_obj2", "p_lea_plant",
            "p_lea_slopea", "p_lea_tes1", "p_lea_tes2", "p_lea_tes3", "p_lea_yuka1",
            "p_screen", "pc_ent", "pc_fuchi1", "pc_glassa", "pc_pcbase",
            "pc_room3", "pc_room4", "pc_room5", "pc_room6",
        ] {
            let set = if name == "bike_02_2" { surround } else { bank };
            let target = format!("{name}_pl");
            let palette = if name == "bike_02_2" { name } else { &target };
            let i = set.textures.iter().position(|t| t.name == name).ok_or("Missing lobby texture")?;
            let j = set.palettes.iter().position(|p| p.name == palette).ok_or("Missing lobby palette")?;
            self.texture(set, i, name)?;
            // Mutate only this sector's copy. Match the original shading ramps
            // across the landing and staircase so the runner stays continuous.
            let mut colors = set.raw_palette(j).ok_or("Invalid lobby palette")?;
            let ramp: &[u32] = match name {
                "p_lea_yuka1" => &[0x536689, 0x455b7a, 0x304568],
                "p_lea_slopea" => &[
                    0x962445, 0x661936, 0xab3153, 0x72203d, 0x772142,
                    0xba395c, 0x872444, 0xc3465f, 0xd2526a, 0xe8757b,
                ],
                "p_lea_kabe1" => &[
                    0x101932, 0x192442, 0x1d3156, 0x29466c, 0x223960, 0x41658b,
                    0xb99057, 0xf4d690, 0x9eb7ca, 0xacc5da, 0xb5cddd,
                    0xc0d9e3, 0xcadfe8, 0xd5e9ec, 0xe2eff2, 0xfff5dd,
                ],
                "p_lea_kabe2" => &[0x859fbc],
                "p_lea_tes1" => &[0x101b31, 0x172b44, 0x233d60, 0x35557e, 0x52769a],
                "p_lea_tes2" => &[0x69402f, 0x975231, 0xba773c, 0xe0a14a, 0xffd77c],
                "p_lea_tes3" => &[0xfffdf0, 0xffce68, 0xffeba2, 0xc28b46, 0x5c3a2a, 0x99512f],
                "p_lea_mark3" | "p_lea_mark4" =>
                    &[0x223c55, 0xffffe8, 0xffedb5, 0xffce65, 0xe9b560, 0xbe894c],
                _ => &[],
            };
            paint(&mut colors, ramp);
            self.colors.insert(target, colors);
        }
        Ok(())
    }

    // Lorelei and Agatha use different palettes for the same inlay.
    pub fn league_bank(&mut self, bank: &Tex0) -> Result<()> {
        for id in ["km_lg_ice", "km_dojo", "hg_i_mft", "km_ghost", "km_fossil"] {
            self.generated(id)?;
        }
        for (i, t) in bank.textures.iter().enumerate() {
            if !t.name.starts_with("gof_") {
                continue;
            }
            self.texture(bank, i, &t.name)?;
            let index = bank.palette_index(i).ok_or("Missing League palette")?;
            let mut palette = bank.raw_palette(index).ok_or("Invalid League palette")?;
            match t.name.as_str() {
                "gof_mark" => {
                    paint(
                        &mut palette,
                        &[
                            0, 0x075488, 0x248abb, 0x96def8, 0xeaffff, 0xb6edff, 0x0080d0, 0xffffff,
                        ],
                    );
                    self.texture(bank, i, "gof_mark4")?;
                    let mut spirit = bank.raw_palette(index).ok_or("Missing spirit palette")?;
                    paint(
                        &mut spirit,
                        &[
                            0, 0x43206b, 0x8357ba, 0x42c7c6, 0xb2fff0, 0x9fe5ee, 0x692ab0, 0xffffff,
                        ],
                    );
                    self.colors.insert("gof_mark4_pl".into(), spirit);
                }
                "gof_mark2" => paint(
                    &mut palette,
                    &[
                        0x99351f, 0x451c1b, 0xc25732, 0xb54029, 0xde6030, 0xffe6af, 0x77201b,
                        0xe6a24a,
                    ],
                ),
                "gof_mark3" => paint(
                    &mut palette,
                    &[
                        0, 0xb42018, 0x570b20, 0xc03116, 0x901420, 0xffbe53, 0xd78d40, 0xffedbb,
                        0xffd768,
                    ],
                ),
                "gof_f01" | "gof_grid2" | "gof_kabe2" | "gof_4_f01" | "gof_4_grid2"
                | "gof_4_kabe2" | "gof_4_kar1" | "gof_4_kar2" | "gof_4_mon3" | "gof_4_kira" => {
                    for pair in palette.data.chunks_exact_mut(2) {
                        let c = u16::from_le_bytes([pair[0], pair[1]]);
                        let [r, g, b] = [c & 31, (c >> 5) & 31, (c >> 10) & 31];
                        let tint = if t.name.starts_with("gof_4") {
                            [r / 2, (g + b / 3).min(31), (b + g / 4).min(31)]
                        } else {
                            [g.saturating_sub((b.saturating_sub(g)) / 2), r, b]
                        };
                        pair.copy_from_slice(
                            &(tint[0] | tint[1] << 5 | tint[2] << 10).to_le_bytes(),
                        );
                    }
                }
                _ => {}
            }
            let name = &bank.palettes[index].name;
            self.colors.insert(name.clone(), palette);
            if t.name.starts_with("gof_3_") {
                self.crimson(name);
            }
        }
        Ok(())
    }

    /// A copy of a 16-colour sky with stars in its blue. By day their colour
    /// melts into it. At night they shine (ambiances.lua).
    pub fn starry(&mut self, set: &Tex0, i: usize, name: &str) -> Result<()> {
        let mut sky = set.raw_texture(i).ok_or("Missing sky")?;
        let mut palette = set.raw_palette(set.palette_index(i).ok_or("Missing sky colours")?).ok_or("Missing sky colours")?;
        let format = u16::from_le_bytes([sky.params[0], sky.params[1]]);
        let wide = 8usize << (format >> 4 & 7);
        if format >> 10 & 7 != 3 {
            return Err("The sky needs 16 colours".into());
        }
        let texel = |data: &[u8], at: usize| data[at / 2] >> (at % 2 * 4) & 15;
        let used: Vec<u8> = (0..sky.data.len() * 2).map(|at| texel(&sky.data, at)).collect();
        let free = (1..16u8).rev().find(|c| !used.contains(c)).ok_or("No free sky colour")?;
        palette.data.resize(palette.data.len().max(32), 0);
        palette.data[free as usize * 2..][..2].copy_from_slice(&(STAR[0] | STAR[1] << 5 | STAR[2] << 10).to_le_bytes());
        let mut seed = 77u32;
        for _ in 0..48 {
            seed = seed.wrapping_mul(1_103_515_245).wrapping_add(12_345);
            let (x, y) = ((seed >> 8) as usize % wide, (seed >> 18) as usize % (used.len() / wide));
            // The first column of the picture is all sky.
            let clear = x > 1 && x + 2 < wide && y > 1 && (y + 2) * wide < used.len()
                && (y - 2..y + 3).all(|v| (x - 2..x + 3).all(|u| used[v * wide + u] == used[y * wide]));
            if clear {
                let at = y * wide + x;
                sky.data[at / 2] = sky.data[at / 2] & !(15 << (at % 2 * 4)) | free << (at % 2 * 4);
            }
        }
        self.images.insert(name.into(), sky);
        self.colors.insert(format!("{name}_pl"), palette);
        Ok(())
    }

    pub fn generated(&mut self, id: &str) -> Result<()> {
        if id == "km_rail" {
            // One flat band per shade. The rails only pick a colour.
            let mut px = [0; 4096];
            for i in 0..8 { px[i*512..(i+1)*512].fill(8 + i as u8); }
            self.pal16(id, px, [0,0,0,0,0,0,0,0,
                0x203759,0x405e7a,0x6a929b,0xb6e5ca,0xffefb5,0xd36539,0x278781,0xf5faf0]);
            return Ok(());
        }
        if id == "km_farlight" {
            // Windows of the far coast, the wood and Celadon, then the road lights. They shine at night (ambiances.lua).
            let px = std::array::from_fn(|i| (i % 64 / 8) as u8);
            let mut colors = [0; 16];
            colors[..4].copy_from_slice(&[0x346f72, 0x4a7321, 0xa8c8d8, 0xbdc5c5]);
            self.pal16(id, px, colors);
            return Ok(());
        }
        if let Some(bytes) = indexed_png(id) {
            let mut reader = png::Decoder::new(std::io::Cursor::new(bytes)).read_info()?;
            let info = reader.info();
            if (info.width, info.height) != (64, 64)
                || info.color_type != png::ColorType::Indexed
                || info.bit_depth != png::BitDepth::Eight
                || info.trns.as_deref() != matches!(id, POKEDEX | SAFFRON_FENCE).then_some(&[0][..])
            {
                return Err(format!("Invalid indexed sheet: {id}").into());
            }
            let mut colors = [0; 16];
            let palette = info.palette.as_deref().ok_or("Missing palette")?;
            if palette.len() != 48 {
                return Err("Expected a 16-color palette".into());
            }
            for (dest, c) in colors.iter_mut().zip(palette.chunks_exact(3)) {
                *dest = u32::from_be_bytes([0, c[0], c[1], c[2]]);
                if town_sheet(id).is_some() && !id.starts_with("hg_i_") {
                    *dest = lawn(*dest);
                }
            }
            let mut pixels = [0; 4096];
            reader.next_frame(&mut pixels)?;
            if pixels.iter().any(|&v| v >= 16) {
                return Err("Palette index out of bounds".into());
            }
            self.pal16(id, pixels, colors);
            return Ok(());
        }
        match id {
            TOWER => {
                // Extend the two-tone, two-pixel stripes at the edge of km258_032.
                let mut colors = [0; 16];
                colors[..2].copy_from_slice(&[0x4a525a, 0x414a52]);
                self.pal16(id, std::array::from_fn(|i| ((i / 128) % 2) as u8), colors);
            }
            ARCADE => self.pal16(id, super::arcade::pixels(), super::arcade::COLORS),
            PANELS => self.panels(),
            MALL => self.mall(),
            LIFT => self.lift(),
            LIFT_FRAME => {
                let bytes = rom_asset!("assets/models/hgss/silph/39.nsbtx");
                let bank = Tex0::parse(&bytes[20..]).ok_or("Missing Silph textures")?;
                let i = bank.textures.iter().position(|t| t.name == "ele_ent").ok_or("Missing lift frame")?;
                let j = bank.palette_index(i).ok_or("Missing lift frame palette")?;
                self.texture(&bank, i, id)?;
                self.palette(&bank, j, &format!("{id}_pl"))?;
            }
            POOL => self.pool(),
            ICE => self.ice(),
            FROST => self.frost(),
            CAVE_SAND | DIRT_SAND | SLATE_SAND | ICE_SAND | BLUE_SAND => self.cave_sand(id),
            GRAVES => self.graves(),
            PIPE => self.pipe(),
            _ => unreachable!(),
        }
        Ok(())
    }

    // Four tiles per side. Keep the snow grain sparse and break up the
    // polished areas with short, stepped reflections rather than full stripes.
    fn frost(&mut self) {
        let mut pixels = [0; 4096];
        for (i, p) in pixels.iter_mut().enumerate() {
            let (x, y) = (i % 64, i / 64);
            let d = (x + y + y / 2) % 32;
            let hash = (i as u32 + 17).wrapping_mul(0x9e3779b9);
            let speck = (hash ^ (hash >> 11)).wrapping_mul(0x85ebca6b) >> 24;
            let sheen = ((x + 2 * y) / 8 + (x + y) / 16) % 4;
            *p = match (d, sheen, speck) {
                (_, _, 0..=2) => 1,
                (_, _, 253..=255) => 7,
                (5..=7 | 11, 0 | 1, _) => 6,
                (4 | 8..=10, 0 | 1, _) => 5,
                (_, _, 3..=45) => 3,
                _ => 4,
            };
        }
        for (x, y) in [(7, 21), (48, 9), (33, 54)] {
            let i = y * 64 + x;
            for k in [i - 64, i + 64, i - 1, i + 1] {
                pixels[k] = 8;
            }
            pixels[i] = 11;
        }
        self.pal16(
            FROST,
            pixels,
            [
                0x39749c, 0x528db5, 0x599bc3, 0x67a8ce, 0x71b2d5, 0x7dbfdf, 0x8bcde9, 0x97d4ed,
                0xa5dbf1, 0xbce9fa, 0xceefff, 0xe9ffff, 0x467599, 0x5184aa, 0x527999, 0x427391,
            ],
        );
    }

    // Top half: fluted ice, with a snow cornice and tapering icicles.
    // Lower left: the cap. Lower right: eight shaded crystal facets.
    fn ice(&mut self) {
        let mut pixels = [0; 4096];
        for (i, p) in pixels.iter_mut().enumerate() {
            let (x, y) = (i % 64, i / 64);
            if y < 32 {
                let col = x / 8;
                let u = (x + y / 12) % 8;
                let lip = [5, 6, 6, 7, 6, 5, 5, 4][x % 8] + col % 3;
                let length: usize = [18, 8, 13, 16, 9, 19, 12, 14][col];
                let tip = lip + length.saturating_sub((x % 8).abs_diff(3) * 5);
                *p = if y < 2 {
                    15
                } else if y < lip {
                    13 + (x % 3 == 0) as u8
                } else if y < tip {
                    [8, 10, 14, 12, 10, 8, 7, 6][x % 8]
                } else if y > 27 + u / 3 {
                    2
                } else {
                    [4, 6, 8, 7, 6, 5, 3, 3][u] + (y < 18) as u8
                };
            } else if x < 32 {
                *p = match (x * 17 + y * 11 + x * y) % 47 {
                    0..=2 => 14,
                    3..=6 => 11,
                    _ => 12,
                };
            } else {
                let facet = (x - 32) / 4;
                *p = [9, 6, 4, 8, 14, 12, 10, 15][facet] - ((y - 32) / 10) as u8;
            }
        }
        self.pal16(
            ICE,
            pixels,
            [
                0x173d67, 0x1e4c78, 0x245784, 0x276696, 0x307aa9, 0x358abb, 0x449fd0, 0x51afdb,
                0x63c1e7, 0x76ceef, 0x87daf7, 0x9bdef4, 0xb2e6f7, 0xcbf2ff, 0xe0faff, 0xf7ffff,
            ],
        );
    }

    // Each 16x16 patch spans four tile centres. Bits run NW, NE, SW, SE.
    fn cave_sand(&mut self, id: &str) {
        let mut pixels = [0; 4096];
        for (i, pixel) in pixels.iter_mut().enumerate() {
            let (x, y) = (i % 64, i / 64);
            let mask = x / 16 + 4 * (y / 16);
            let weight = |bit: usize| ((mask >> bit) & 1) as f32;
            let u = (x % 16) as f32 / 15.;
            let v = (y % 16) as f32 / 15.;
            let sand = (1. - v) * ((1. - u) * weight(0) + u * weight(1))
                + v * ((1. - u) * weight(2) + u * weight(3));
            // Keep the grain deterministic across builds and continuous at patch edges.
            let seed = ((x % 16 % 15) + 17 * (y % 16 % 15)) as u32 + 1;
            let hash = seed.wrapping_mul(0x9e3779b9);
            let grain = ((hash ^ (hash >> 16)).wrapping_mul(0x85ebca6b) >> 24) as f32 / 255. - 0.5;
            let blend = sand * sand * (3. - 2. * sand);
            *pixel = (1.5 + blend * 12. + grain * 3.).clamp(0., 15.) as u8;
        }
        let mut colors = [
            0x907568, 0x887f68, 0x987e68, 0xa18469, 0xab8969, 0xb49069, 0xba976c, 0xc49f6f,
            0xcfa874, 0xd9b077, 0xe1b979, 0xeac37d, 0xf0cd80, 0xf6d583, 0xffde83, 0xf6dc84,
        ];
        let base = match id {
            // Sampled from the floors these sheets fade into.
            CAVE_SAND => Some([0x8b7352, 0x947b5a, 0x9c8362]),
            DIRT_SAND => Some([0x7b5a39, 0x835a39, 0x8b6241]),
            SLATE_SAND => Some([0x505963, 0x59636b, 0x636b73]),
            ICE_SAND => Some([0x67a8ce, 0x71b2d5, 0x7dbfdf]),
            BLUE_SAND => Some([0x465a7b, 0x526a8b, 0x52739c]),
            _ => None,
        };
        if let Some(base) = base {
            colors[..3].copy_from_slice(&base);
            for i in 3..12 {
                let channel = |shift: u32| {
                    let a = (base[1] >> shift) & 255u32;
                    let b = (colors[12] >> shift) & 255u32;
                    ((a * (12 - i) + b * (i - 2)) / 10) << shift
                };
                colors[i as usize] = channel(16) | channel(8) | channel(0);
            }
        }
        self.pal16(id, pixels, colors);
    }

    // Numbered floor selectors fit within the footprint of the lift.
    fn lift(&mut self) {
        let digits = [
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
        let mut pixels = [0u8; 4096];
        for n in 0..=10 {
            let at = (n / 4) * 16 * 64 + (n % 4) * 16;
            for y in 0usize..16 {
                for x in 0usize..16 {
                    pixels[at + y * 64 + x] = match x.min(15 - x).min(y).min(15 - y) {
                        0 => 0,
                        1 => 1,
                        _ => 2,
                    };
                }
            }
            let glyphs = if n == 10 {
                vec![(1, 1), (0, 9)]
            } else {
                vec![(n, 5)]
            };
            for (digit, left) in glyphs {
                for (y, row) in digits[digit].iter().enumerate() {
                    for x in 0..6 {
                        if row & (4 >> (x / 2)) != 0 {
                            let i = at + (3 + y * 2) * 64 + left + x;
                            pixels[i] = 3;
                            pixels[i + 64] = 3;
                        }
                    }
                }
            }
        }
        let mut palette = [0u32; 16];
        palette[..4].copy_from_slice(&[0x738da0, 0x88e0f0, 0x234260, 0xffffff]);
        self.pal16(LIFT, pixels, palette);
    }

    // Glass curtain wall, sliding doors and cornice.
    fn mall(&mut self) {
        let mut pixels = [0u8; 64 * 64];
        for y in 0..64 {
            for x in 0..64 {
                let (u, v) = (x % 16, y % 16);
                pixels[y * 64 + x] = match (x, y) {
                    (_, 0..=31) if x < 32 => match (u, v) {
                        (0, _) | (_, 0..=1) => 0,
                        (1, _) | (_, 2) => 8,
                        (15, _) | (_, 15) => 2,
                        _ => 3 + (v / 5) as u8 + u8::from((x + y) % 23 < 4),
                    },
                    (_, 0..=31) => match (x, y) {
                        (32..=34 | 61..=63, _) => 10,
                        (_, 0..=2) | (_, 29..=31) => 1,
                        (_, 3..=4) | (_, 28) => 12,
                        (35..=36 | 47..=48 | 59..=60, _) => 0,
                        (_, 17..=18) => 9,
                        (45 | 50, 14..=22) => 13,
                        _ if (x + y) % 17 < 3 => 4,
                        _ => 2,
                    },
                    (_, 32..=47) => [9, 8, 7, 6, 2, 1, 0, 0, 11, 12, 13, 12, 11, 1, 2, 0][v],
                    // Anodised jamb, shadowed reveal, outer return and threshold.
                    (0..=15, _) => match v {
                        0 | 15 => 0,
                        1 | 13 => 12,
                        14 => 1,
                        _ => [0, 1, 7, 8, 9, 9, 8, 8, 10, 10, 10, 7, 7, 2, 1, 0][u],
                    },
                    (16..=31, _) => {
                        if v < 3 || v > 13 {
                            0
                        } else {
                            1
                        }
                    }
                    (32..=47, _) => {
                        if v == 13 {
                            11
                        } else {
                            2
                        }
                    }
                    _ => [0, 0, 1, 1, 2, 2, 2, 7, 7, 7, 7, 7, 1, 12, 12, 1][v],
                };
            }
        }
        let colors: [u32; 16] = [
            0x10233e, 0x16385b, 0x225176, 0x296f94, 0x338fb1, 0x52bad0, 0x82d9e3, 0x6496ad,
            0xaed8e2, 0xeaffff, 0x91b3c2, 0xc17a31, 0xffc653, 0xfff4b0, 0, 0,
        ];
        self.pal16(MALL, pixels, colors);
    }

    // One 64 × 64 Pal16 sheet. The upper right holds the walkway,
    // the tiled surround and its edges. The lower half holds wall panels.
    fn pool(&mut self) {
        let mut pixels = [0u8; 64 * 64];
        for y in 0..64 {
            for x in 0..64 {
                let grout = x % 8 == 0 || y % 8 == 0;
                let highlight = x % 8 == 1 || y % 8 == 1;
                pixels[y * 64 + x] = match (x, y) {
                    (0..32, 0..32) => 0, // Water uses the animated native material.
                    (32..48, 0..16) => {
                        if y == 15 || x == 47 {
                            9
                        } else {
                            8
                        }
                    }
                    (48..64, 0..16) => {
                        if grout {
                            6
                        } else if highlight {
                            7
                        } else {
                            5
                        }
                    }
                    (_, 16..24) => match y {
                        16 => 7,
                        17 => 9,
                        18..=19 => 10,
                        20 => 0,
                        21..=22 => 1,
                        _ => 4,
                    },
                    (_, 24..32) => match x % 8 {
                        0 | 7 => 11,
                        1 | 6 => 6,
                        2 => 7,
                        _ => 5,
                    },
                    (_, 32..64) => match y {
                        32..=34 | 56..=57 => 0,
                        35..=36 | 54..=55 => 3,
                        37..=38 => 7,
                        58..=63 => {
                            if grout {
                                0
                            } else {
                                1
                            }
                        }
                        _ => {
                            if grout {
                                6
                            } else if highlight {
                                7
                            } else {
                                5
                            }
                        }
                    },
                    _ => unreachable!(),
                }
            }
        }
        let colors: [u32; 16] = [
            0x104a97, 0x1897f7, 0x21a5ff, 0x42baff, 0x68ceff, 0xc0e5ff, 0x73a5de, 0xffffff,
            0xfffbe6, 0xf2e5bf, 0xb98052, 0x355574, 0, 0, 0, 0,
        ];
        self.pal16(POOL, pixels, colors);
    }

    // Two 16px stone faces, with plain sides and caps below them.
    fn graves(&mut self) {
        let mut pixels = [0; 4096];
        for (i, pixel) in pixels.iter_mut().enumerate() {
            let (x, y) = (i % 16, i / 64);
            let shade = match (x, y) {
                (_, 16..=31) => 1,
                (_, 32..) => 4,
                (_, 0 | 12) => 5,
                (_, 13..=15) => 2,
                (0 | 15, _) => 0,
                (1 | 14, _) => 3,
                (4..=11, 5 | 7) | (6..=9, 9) => 1,
                (_, 1..=2) => 4,
                _ => 3,
            };
            *pixel = shade + if i % 64 >= 16 { 6 } else { 0 };
        }
        self.pal16(
            GRAVES,
            pixels,
            [
                0x382951, 0x574277, 0x705593, 0x9882bf, 0xc0aedf, 0xeee4ff, 0x60381f, 0x925026,
                0xb97831, 0xe29d3f, 0xffcf68, 0xfff4bc, 0, 0, 0, 0,
            ],
        );
    }

    fn pal16(&mut self, id: &str, pixels: [u8; 4096], colors: [u32; 16]) {
        // A shared outdoor bank also needs room for the field sprites.
        // Store one exact repeat of each HGSS tile, without resampling.
        let mut width = 64usize;
        let mut height = 64usize;
        if town_sheet(id).is_some() {
            while width > 8 && pixels.chunks_exact(64).all(|row| {
                row[..width / 2] == row[width / 2..width]
            }) {
                width /= 2;
            }
            while height > 8 && pixels[..height * 32] == pixels[height * 32..height * 64] {
                height /= 2;
            }
        }
        let transparent = matches!(id, POKEDEX | SAFFRON_FENCE);
        let format = (width.ilog2() - 3) << 4 | (height.ilog2() - 3) << 7
            | 3 << 10 | (transparent as u32) << 13;
        let dims = (width as u32 | (height as u32) << 11 | 1 << 31).to_le_bytes();
        self.images.insert(
            id.into(),
            RawTexture {
                params: [format as u8, (format >> 8) as u8, dims[0], dims[1], dims[2], dims[3]],
                data: pixels.chunks_exact(64).take(height)
                    .flat_map(|row| row[..width].chunks_exact(2))
                    .map(|p| p[0] | p[1] << 4)
                    .collect(),
            },
        );
        self.colors.insert(
            format!("{id}_pl"),
            RawPalette {
                params: [0; 2],
                data: colors
                    .into_iter()
                    .flat_map(|rgb| {
                        let channel = |shift: u32| ((rgb >> shift) & 31) as u16;
                        (channel(19) | channel(11) << 5 | channel(3) << 10).to_le_bytes()
                    })
                    .collect(),
            },
        );
    }

    // Two original 16x16 motifs in a single 32x16 Nitro Pal16 texture.
    // The left half points east. Rotate its UVs for the other directions.
    pub fn panels(&mut self) {
        let mut pixels = [0u8; 32 * 16];
        for y in 1usize..15 {
            for x in 1usize..15 {
                let edge = x == 1 || y == 1 || x == 14 || y == 14;
                let delta = 7 - y.min(15 - y);
                let arrow = (3..=12).contains(&y) && matches!(x + delta, 6..=8 | 11..=13);
                pixels[y * 32 + x] = if edge {
                    1
                } else if arrow {
                    if y < 8 {
                        3
                    } else {
                        4
                    }
                } else {
                    2
                };
                let light = (3..=12).contains(&x)
                    && (3..=12).contains(&y)
                    && (x - 3) % 4 < 2
                    && (y - 3) % 4 < 2;
                pixels[y * 32 + 16 + x] = if edge {
                    5
                } else if light {
                    7
                } else {
                    6
                };
            }
        }
        let colors: [u16; 16] = [
            0x2946, 0x6f35, 0x44e7, 0x4bf6, 0x2b65, 0x1afc, 0x1b9f, 0x73ff, 0, 0, 0, 0, 0, 0, 0, 0,
        ];
        self.sheet(PANELS, pixels, colors);
    }

    // One stripe per octagonal face. The right half shades the steel couplings.
    fn pipe(&mut self) {
        let mut pixels = [0; 32 * 16];
        for (row, shade) in [1, 2, 3, 5, 6, 4, 2, 1].into_iter().enumerate() {
            for y in 2 * row..2 * row + 2 {
                pixels[y * 32..y * 32 + 16].fill(shade);
                pixels[y * 32 + 16..y * 32 + 32].fill(shade + 6);
            }
        }
        self.sheet(
            PIPE,
            pixels,
            [
                0, 0x31a3, 0x3e27, 0x4acf, 0x5773, 0x63d9, 0x77fe, 0x2525, 0x3989, 0x4a2e, 0x5ab2,
                0x6736, 0x779c, 0, 0, 0,
            ],
        );
    }

    fn sheet(&mut self, id: &str, pixels: [u8; 512], colors: [u16; 16]) {
        let data = pixels.chunks_exact(2).map(|p| p[0] | p[1] << 4).collect();
        self.images.insert(
            id.into(),
            RawTexture {
                params: [0xa0, 0x0c, 32, 0x80, 0, 0x80],
                data,
            },
        );
        self.colors.insert(
            format!("{id}_pl"),
            RawPalette {
                params: [0; 2],
                data: colors.into_iter().flat_map(u16::to_le_bytes).collect(),
            },
        );
    }

    pub fn conflict(&self, src: &Tex0, i: usize) -> Result<bool> {
        let name = &src.textures[i].name;
        let t = src.raw_texture(i).ok_or("Missing texture")?;
        if self
            .images
            .get(name)
            .is_some_and(|x| x.params != t.params || x.data != t.data)
        {
            return Ok(true);
        }
        let palette = format!("{name}_pl");
        if let Some(j) = src.palettes.iter().position(|p| p.name == palette) {
            let p = src.raw_palette(j).ok_or("Missing palette")?;
            if self
                .colors
                .get(&palette)
                .is_some_and(|x| x.params != p.params || x.data != p.data)
            {
                return Ok(true);
            }
        }
        Ok(false)
    }

    pub fn hgss_terrain(&mut self, set: &Tex0, slot: usize, id: &str) -> Result<()> {
        self.texture(set, slot, id)?;
        if let Some(palette) = set.standalone_palette(slot) {
            self.colors.insert(format!("{id}_pl"), palette);
        }
        Ok(())
    }

    pub fn texture(&mut self, set: &Tex0, i: usize, name: &str) -> Result<()> {
        let t = set.raw_texture(i).ok_or("Missing texture")?;
        if self
            .images
            .get(name)
            .is_some_and(|x| x.params != t.params || x.data != t.data)
        {
            return Err(format!("Incompatible textures share the name {name}").into());
        }
        self.images.insert(name.into(), t);
        Ok(())
    }
    pub fn palette(&mut self, set: &Tex0, i: usize, name: &str) -> Result<()> {
        let p = set.raw_palette(i).ok_or("Missing palette")?;
        if self
            .colors
            .get(name)
            .is_some_and(|x| x.params != p.params || x.data != p.data)
        {
            return Err(format!("Incompatible palettes share the name {name}").into());
        }
        self.colors.insert(name.into(), p);
        Ok(())
    }
    /// Repaint the palettes that `chosen` names.
    pub fn tint(&mut self, chosen: impl Fn(&str) -> bool, paint: impl Fn([u8; 3]) -> [u8; 3]) {
        for (_, p) in self.colors.iter_mut().filter(|(name, _)| chosen(name)) {
            for c in p.data.chunks_exact_mut(2) {
                let v = u16::from_le_bytes([c[0], c[1]]);
                let rgb = [0, 5, 10].map(|shift| ((v >> shift & 31) * 255 / 31) as u8);
                let [r, g, b] = paint(rgb).map(|x| (u16::from(x) * 31 + 127) / 255);
                c.copy_from_slice(&(v & 0x8000 | b << 10 | g << 5 | r).to_le_bytes());
            }
        }
    }
    pub fn encode(&self) -> Result<Vec<u8>> {
        let (td, tex) = section(self.images.iter().map(|(n, t)| (n, &t.params, &t.data)))?;
        let (pd, pal) = section(self.colors.iter().map(|(n, p)| (n, &p.params, &p.data)))?;
        let start = 60 + td.len() + pd.len();
        let end = start + tex.len();
        let size = end + pal.len();
        let mut block = vec![0; 60];
        block[..4].copy_from_slice(b"TEX0");
        put32(&mut block, 4, size);
        put16(&mut block, 12, tex.len() / 8)?;
        put16(&mut block, 14, 60)?;
        put32(&mut block, 20, start);
        put16(&mut block, 30, 60)?;
        put32(&mut block, 36, end);
        put32(&mut block, 40, end);
        put16(&mut block, 48, pal.len() / 8)?;
        put16(&mut block, 50, 0x8000)?;
        put32(&mut block, 52, 60 + td.len());
        put32(&mut block, 56, end);
        let mut out = b"BTX0\xff\xfe\x01\0\0\0\0\0\x10\0\x01\0\x14\0\0\0".to_vec();
        put32(&mut out, 8, size + 20);
        for part in [block, td, pd, tex, pal] {
            out.extend(part);
        }
        Ok(out)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn tower_floor_repeats_every_four_rows() -> Result<()> {
        let tile = preview(TOWER)?;
        assert_ne!(tile.get(0, 0), tile.get(0, 2));
        for y in 0..64 {
            for x in 0..64 {
                assert_eq!(tile.get(x, y), tile.get(0, y % 4 / 2 * 2));
            }
        }
        Ok(())
    }

    #[test]
    fn cycling_tiles_repeat_losslessly_within_the_field_budget() -> Result<()> {
        let mut pack = Pack::default();
        for id in [
            "hg_cy_gate", "hg_pave", "hg_grass", "hg_sa_walk", SAFFRON_FENCE,
        ] {
            pack.generated(id)?;
        }
        let bytes = pack.encode()?;
        let set = Tex0::parse(&bytes[20..]).unwrap();
        let mut size = 0;
        for (i, texture) in set.textures.iter().enumerate() {
            let png = town_sheet(&texture.name).unwrap();
            let mut reader = png::Decoder::new(std::io::Cursor::new(png)).read_info()?;
            let mut pixels = [0; 4096];
            reader.next_frame(&mut pixels)?;
            let raw = set.raw_texture(i).unwrap();
            size += raw.data.len();
            for (n, &index) in pixels.iter().enumerate() {
                let x = n % 64 % texture.width;
                let y = n / 64 % texture.height;
                let byte = raw.data[(y * texture.width + x) / 2];
                assert_eq!((byte >> (4 * (x % 2))) & 15, index, "{}", texture.name);
            }
        }
        assert!(size <= 5120);
        Ok(())
    }

    #[test]
    fn pokedex_keeps_transparent_margin_and_opaque_cover() {
        let image = preview(POKEDEX).unwrap();
        assert_eq!(image.get(0, 0)[3], 0);
        assert_eq!(image.get(15, 12)[3], 0);
        assert_eq!(image.get(8, 8)[3], 255);
    }

    #[test]
    fn native_tree_finds_each_material_after_rename() {
        let names: Vec<_> = (0..95).map(|i| format!("km012_{i:03}_pl")).collect();
        let mut d = dictionary(
            names
                .iter()
                .map(|n| (n.as_str(), vec![1, 2, 3, 4]))
                .collect(),
            4,
        )
        .unwrap();
        rebind(&mut d, |s| Ok(s.replace("km012_", "km093_"))).unwrap();
        let nodes = &d[8..];
        for (i, name) in names.iter().enumerate() {
            let mut key = [0; 16];
            key[..name.len()].copy_from_slice(name.replace("km012_", "km093_").as_bytes());
            let mut bit = 127;
            let mut node = nodes[1] as usize;
            while nodes[node * 4] < bit {
                bit = nodes[node * 4];
                node =
                    nodes[node * 4 + 1 + ((u128::from_le_bytes(key) >> bit) & 1) as usize] as usize;
            }
            assert_eq!(nodes[node * 4 + 3] as usize, i);
        }
    }
}
