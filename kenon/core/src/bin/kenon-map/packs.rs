//! Build native seasonal packs shared by every zone in a seamless matrix.
use super::btx::Pack;
use super::*;
use kenon_core::{
    g3d::{self, Tex0},
    nsbmd,
};
use std::collections::BTreeSet;

fn set(bytes: &[u8]) -> Result<Tex0<'_>> {
    Ok(
        Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("Missing BTX0")?)
            .ok_or("Invalid TEX0")?,
    )
}
// Black paints its summer meadows turquoise. The spring sheets hold the same
// patterns, under the same names, in plain green.
const SPRING: usize = 0;

fn ground(b: &Bridge, season: usize, ids: &BTreeSet<&str>, group: &[&Plan]) -> Result<Vec<u8>> {
    // A HeartGold ground only uses its own sheet. Leave the rest of the
    // texture memory to the actors.
    if let Some(land) = group.iter().find_map(|p| p.hgss_land.as_ref()) {
        let mut pack = Pack::default();
        if matches!(land.bank, 13 | 27 | 49) {
            return Ok(nitro3d::bank(land.bank).ok_or("Missing HGSS sheet")?.to_vec());
        }
        if land.bank == kenon_core::station::BANK {
            return kenon_core::station::bank(nitro3d::bank(land.bank).ok_or("Missing station sheet")?,
                                            nitro3d::boarding_scene().ok_or("Missing train")?);
        }
        land::textures(b, &mut pack, land)?;
        return pack.encode();
    }
    let base = maprender::ground_textures(b, 2, season)?;
    let template = set(&base)?;
    let mut pack = Pack::default();
    for (i, t) in template.textures.iter().enumerate() {
        pack.texture(&template, i, &t.name)?;
    }
    for (i, p) in template.palettes.iter().enumerate() {
        pack.palette(&template, i, &p.name)?;
    }
    let mut add_sheet = |bytes: &[u8]| -> Result<()> {
        let sheet = set(bytes)?;
        for (i, t) in sheet.textures.iter().enumerate() {
            pack.texture(&sheet, i, &t.name)?;
        }
        for (i, p) in sheet.palettes.iter().enumerate() {
            pack.palette(&sheet, i, &p.name)?;
        }
        Ok(())
    };
    if group.iter().any(|p| p.cycling_road) {
        add_sheet(rom_asset!("assets/models/hgss/cycling/route-17.nsbtx"))?;
    }
    if group.iter().any(|p| p.pewter_gym()) {
        add_sheet(rom_asset!("assets/models/hgss/pewter/54.nsbtx"))?;
    }
    if group.iter().any(|p| p.saffron_gym()) {
        add_sheet(rom_asset!("assets/models/hgss/saffron/50.nsbtx"))?;
    }
    if group.iter().any(|p| p.celadon_gym()) {
        add_sheet(rom_asset!("assets/models/hgss/celadon/52.nsbtx"))?;
    }
    if group.iter().any(|p| p.league_entrance()) {
        let lobby = set(rom_asset!("assets/models/hgss/league/26.nsbtx"))?;
        let surround = set(rom_asset!("assets/models/hgss/name-rater/27.nsbtx"))?;
        pack.league_lobby(&lobby, &surround)?;
    }
    if group.iter().any(|p| p.league_land().is_some()) {
        pack.league_bank(&set(rom_asset!("assets/models/hgss/league/41.nsbtx"))?)?;
    }
    if group.iter().any(|p| p.silph_lobby()) {
        // Bank 39 also contains unrelated rooms. Bind only the lobby materials.
        let bank = set(rom_asset!("assets/models/hgss/silph/39.nsbtx"))?;
        for (i, t) in bank.textures.iter().enumerate() {
            if t.name.starts_with("slf01_") || matches!(t.name.as_str(), "ele_ent" | "chikayuka_f") {
                pack.texture(&bank, i, &t.name)?;
                let j = bank.palette_index(i).ok_or("Missing Silph palette")?;
                pack.palette(&bank, j, &bank.palettes[j].name)?;
            }
        }
    }
    if group.iter().any(|p| p.hgss_elevator()) {
        let bank = set(rom_asset!("assets/models/hgss/elevator/44.nsbtx"))?;
        for (i,t) in bank.textures.iter().enumerate().filter(|(_,t)| t.name.starts_with("elev_")) {
            pack.texture(&bank, i, &t.name)?;
            let j = bank.palette_index(i).ok_or("Missing elevator palette")?;
            pack.palette(&bank, j, &bank.palettes[j].name)?;
        }
        let surround = set(rom_asset!("assets/models/hgss/name-rater/27.nsbtx"))?;
        let i = surround.textures.iter().position(|t| t.name == "bike_02_2").ok_or("Missing surround")?;
        let j = surround.palettes.iter().position(|t| t.name == "bike_02_2").ok_or("Missing surround palette")?;
        pack.texture(&surround, i, "bike_02_2")?;
        pack.palette(&surround, j, "bike_02_2_pl")?;
    }
    if group.iter().any(|p| p.name_rater()) {
        // Only the black surround uses bank 27. The floor shares bike_02's
        // palette in bank 42. The rest of both banks belongs to other rooms.
        let house = set(rom_asset!("assets/models/hgss/name-rater/42.nsbtx"))?;
        let surround = set(rom_asset!("assets/models/hgss/name-rater/27.nsbtx"))?;
        for name in [
            "bike_02_2", "book02", "h_kage", "nake_nuno", "nake_nuno2", "name_dai",
            "name_en", "name_gaku", "name_isu", "name_kage2", "name_mark", "name_yuka",
        ] {
            let bank = if name == "bike_02_2" { &surround } else { &house };
            let target = format!("{name}_pl");
            let palette = match name {
                "name_yuka" => "bike_02",
                "bike_02_2" | "book02" => name,
                _ => &target,
            };
            let i = bank.textures.iter().position(|t| t.name == name).ok_or("Missing house texture")?;
            let j = bank.palettes.iter().position(|p| p.name == palette).ok_or("Missing house palette")?;
            pack.texture(bank, i, name)?;
            pack.palette(bank, j, &target)?;
        }
    }
    for &id in ids {
        if btx::is_generated(id) {
            pack.generated(id)?;
            continue;
        }
        if let Some((index, slot)) = nitro3d::terrain(id) {
            let bank = nitro3d::bank(index).ok_or("Missing IPKJ terrain bank")?;
            pack.hgss_terrain(&set(bank)?, slot, id)?;
            continue;
        }
        let (index, slot) = maprender::ground_slot(id).ok_or("Invalid texture ID")?;
        let bytes = b.member(Member { arc: 14, index })?;
        let src = set(&bytes)?;
        pack.texture(&src, slot, id)?;
        if let Some(i) = src.palette_index(slot) {
            pack.palette(&src, i, &format!("{id}_pl"))?;
        }
    }
    pack.encode()
}

fn offset(data: &[u8], slot: usize) -> Result<usize> {
    let i = 4 + slot * 4;
    Ok(u32::from_le_bytes(
        data.get(i..i + 4)
            .ok_or("Truncated model table")?
            .try_into()?,
    ) as usize)
}

// mat01 maps a mirrored 16x16 texture across 38x14 world units. Its U axis
// runs front to back. Preserve the two ends and repeat only the inner bands.
// VTX_10 coordinates below are sixteenths of a world unit (posScale 4).
fn doormat_list() -> Vec<u8> {
    let mut bytes = Vec::new();
    let mut word = |value: u32| bytes.extend(value.to_le_bytes());
    word(0x2040); // BEGIN quads, COLOR white
    word(1);
    word(0x7fff);
    let mut strip = |left: i32, right: i32, v0: u32, v1: u32| {
        for (x, v, ends) in [(left, v0, [0, 32]), (right, v1, [32, 0])] {
            word(0x24222422); // two TEXCOORD / VTX_10 pairs
            for u in ends {
                word((u | (v << 16)) * 16);
                let z = if u == 0 { -8 } else { 6 };
                word((x as u32 & 1023) | (32 << 10) | (((z * 16) as u32 & 1023) << 20));
            }
        }
    };
    // Five texels high at 14/32 units per texel, rounded to 2.25 units.
    strip(-304, -230, 32, 27);
    for i in 0..9 {
        let x = -230 + i * 53;
        let (start, end) = if i % 2 == 0 { (7, 5) } else { (11, 8) };
        strip(x, x + 36, start, end);
        if i < 8 {
            strip(x + 36, x + 53, 8, 7);
        }
    }
    strip(230, 304, 5, 0);
    word(0x41); // END
    bytes
}

// in39_hiko shares shape 0 between the wings, engines and suspension arm.
// The three arm strips and both end caps sample a single blue texel.
// Repack the remaining triangles because the strips share GX command words.
fn aircraft_wings(list: &[u8]) -> Result<Vec<u8>> {
    let mut triangles = nsbmd::decode_list(list);
    let original = triangles.len();
    triangles.retain(|t| !t.iter().all(|v| v.uv == [-4.3125, 2.875]));
    if original != 64 || triangles.len() != 44 {
        return Err("Unexpected aircraft suspension geometry".into());
    }
    Ok(rigid_triangles(triangles))
}

// Keep the bow in the visible half of this 32-tile field. The stern and
// wheelhouse are behind the player and would intersect the low camera.
fn liner_bow(file: &[u8]) -> Result<Vec<u8>> {
    let model = nsbmd::parse(file).ok_or("Missing liner")?;
    if model.name != "c03_ship_01" || model.pos_scale != 64. {
        return Err("Unexpected liner geometry".into());
    }
    // The hull hides its foam from the deck, but the battle view draws that
    // flat sheet upright. The harbour keeps it.
    let foam: BTreeSet<_> = model.draws.iter()
        .filter(|d| model.materials[d.material].texture.as_deref() == Some("C3Ship_wa")).map(|d| d.shape).collect();
    let lists: Vec<_> = model.shapes.into_iter().enumerate().map(|(shape, mut tris)| {
        if foam.contains(&shape) {
            return vec![0; 4];
        }
        tris.retain(|t| t.iter().any(|v| v.pos[2] < -1.75));
        for v in tris.iter_mut().flatten() {
            // Keep the pivot in view even from the tip of the bow. Vertices
            // stop at 8 units and would wrap round past that.
            v.pos[2] = (v.pos[2] + 24. / 6.75).min(7.99);
            v.pos[1] = v.pos[1].min(0.59);
        }
        rigid_triangles(tris)
    }).collect();
    nsbmd::replace_map_lists(file, &lists).ok_or_else(|| "Cannot isolate bow".into())
}

fn rigid_triangles(triangles: Vec<nsbmd::Triangle>) -> Vec<u8> {
    let mut bytes = Vec::new();
    let mut word = |value: u32| bytes.extend(value.to_le_bytes());
    let fixed = |v: f32, scale: f32| (v * scale).round() as i16 as u16 as u32;
    word(0x40); // BEGIN triangles
    word(0);
    for v in triangles.into_iter().flatten() {
        let [r, g, b] = v.color.map(|c| fixed(c, 31.));
        let [u, t] = v.uv.map(|n| fixed(n, 16.));
        let [x, y, z] = v.pos.map(|n| fixed(n, 4096.));
        word(0x00232220); // COLOR, TEXCOORD, VTX_16, NOP
        word(r | g << 5 | b << 10);
        word(u | t << 16);
        word(x | y << 16);
        word(z);
    }
    word(0x41);
    bytes
}

// The original sink01 is open on its right. Close that side
// with two copies of the opposite cabinet panel and countertop trim.
// Coordinates are world units (posScale 4), UVs are in sixteenths of a texel.
fn sink_right_side() -> Vec<u8> {
    let mut bytes = Vec::new();
    let mut word = |value: u32| bytes.extend(value.to_le_bytes());
    word(0x40); // BEGIN quads
    word(1);
    let shade = |r: u32, g: u32, b: u32| r | (g << 5) | (b << 10);
    for front in [-4i32, 8] {
        for (low, high, uv) in [
            (2, 11, [(256, 512), (768, 512), (768, 288), (256, 288)]),
            (11, 14, [(219, 272), (219, 249), (146, 249), (146, 272)]),
        ] {
            let corners = [
                (low, front),
                (low, front - 12),
                (high, front - 12),
                (high, front),
            ];
            for ((y, z), (u, v)) in corners.into_iter().zip(uv) {
                word(0x00232220); // COLOR, TEXCOORD, VTX_16, NOP
                word(if y == 2 {
                    shade(18, 17, 19)
                } else {
                    shade(21, 20, 22)
                });
                word(u | (v << 16));
                word((16 * 1024) | ((y * 1024) << 16));
                word((z * 1024) as u16 as u32);
            }
        }
    }
    word(0x41); // END
    bytes
}

// A building can switch textures without referencing them in its base model.
// PAT0 stores fixed-width names, not the pairing dictionaries used by BMD0.
fn pattern_names(def: &[u8]) -> Result<[Vec<usize>; 2]> {
    let mut names = [Vec::new(), Vec::new()];
    let header = def.get(16..).ok_or("Truncated model header")?;
    for slot in 0..4 {
        let at = offset(header, slot)?;
        if at == u32::MAX as usize {
            continue;
        }
        let clip = header.get(at..).ok_or("Truncated model animation")?;
        if !clip.starts_with(b"BTP0") {
            continue;
        }
        let block = g3d::container_block(clip, b"PAT0").ok_or("Missing PAT0")?;
        let start = block.as_ptr() as usize - def.as_ptr() as usize;
        for pair in g3d::pattern_tables(block).ok_or("Invalid PAT0 tables")? {
            for (list, range) in names.iter_mut().zip(pair) {
                list.extend(range.step_by(16).map(|pos| start + pos));
            }
        }
    }
    Ok(names)
}

fn bind_names(
    model: &mut [u8],
    def: &mut [u8],
    names: Vec<usize>,
    mut bind: impl FnMut(&str) -> Result<String>,
) -> Result<()> {
    btx::rebind(model, &mut bind)?;
    for pos in names {
        let raw = &mut def[pos..pos + 16];
        let name = std::str::from_utf8(raw)?.trim_end_matches('\0');
        let alias = bind(name)?;
        if alias.len() > raw.len() {
            return Err("Animated texture name too long".into());
        }
        raw.fill(0);
        raw[..alias.len()].copy_from_slice(alias.as_bytes());
    }
    Ok(())
}

// Both gym rigs use the Center's recessed hinges. Copy only its animation
// header and groups, leaving the gym model and attachment IDs intact.
fn center_door_motion(b: &Bridge) -> Result<Vec<u8>> {
    let pack = b.game_member(Member { arc: 229, index: 32 })?;
    let (slot, _, _) = props::model_files(&pack)
        .find(|r| r.1 == 93)
        .ok_or("Missing Center door in a/2/2/9/32")?;
    let motion = pack.get(offset(&pack, slot)?..offset(&pack, slot + 1)?)
        .and_then(|def| def.get(16..))
        .filter(|data| data.starts_with(&[2, 0, 1, 2]))
        .ok_or("Invalid Center door animation groups")?;
    for (i, name) in [b"door_pc_op", b"door_pc_cl"].iter().enumerate() {
        let clip = motion.get(offset(motion, i)?..).ok_or("Missing Center door clip")?;
        if g3d::container_block(clip, b"JNT0").and_then(|jnt| jnt.get(32..42)) != Some(&name[..]) {
            return Err("Unexpected Center door animation".into());
        }
    }
    Ok(motion.to_vec())
}

fn hgss_door_motion(code: u16) -> Option<(u8, [&'static [u8]; 2])> {
    macro_rules! clip {
        ($member:tt) => {
            rom_asset!(concat!(
                "assets/models/hgss/field/", stringify!($member), ".nsbca"
            )).as_slice()
        };
    }
    if code == 53311 {
        return Some((2, [
            rom_asset!("assets/models/hgss/elevator/200.nsbtp"),
            rom_asset!("assets/models/hgss/elevator/201.nsbtp"),
        ]));
    }
    match code.checked_sub(0xc000)? {
        // Single leaf with the origin on its right hinge.
        24 | 94 | 133 | 221 | 225 | 259 | 260 | 286 | 288 | 301 | 306 | 307 | 310 | 311 | 1288 =>
            Some((1, [clip!(1), clip!(2)])),
        // Single-panel shutters.
        15 | 1015 => Some((2, [clip!(35), clip!(36)])),
        // The League checkpoint has two hinged panels.
        151 => Some((2, [clip!(100), clip!(101)])),
        // Silph has two independently sliding leaves under a common root.
        261 => Some((2, [clip!(110), clip!(111)])),
        _ => None,
    }
}

// Generated furniture. Borrow only the single-shape container of poster02.
pub const POKEDEX_MODEL: u16 = 0xe000;
// Kanto copies of Black's plant (catalogue 42142): the facade with its painted
// door cut out, and that door as a separate leaf that scripts can slide.
pub const DEPOT_MODEL: u16 = 0xe010;
pub const DEPOT_DOOR_MODEL: u16 = 0xe011;
const PLANT: u16 = 42142;

pub fn depot(code: u16) -> bool {
    matches!(code, DEPOT_MODEL | DEPOT_DOOR_MODEL)
}

// The plant draws its door as one textured quad (shape 4) on the front wall.
// Coordinates are tiles. U is in texels, with 32.25 across the 1.5-tile quad.
fn depot_door_list(leaf: bool) -> Vec<u8> {
    const FRONT: f32 = 2.5;
    // The leaf pivot sits two tiles south of the building pivot.
    const PIVOT: f32 = 2.;
    let x = |u: f32| u / 32.25 * 1.5 - 0.75;
    let y = |v: f32| (32. - v) / 30.875 * 2.;
    let mut bytes = Vec::new();
    let mut word = |value: u32| bytes.extend(value.to_le_bytes());
    let fixed = |v: f32, scale: f32| (v * scale).round() as i16 as u16 as u32;
    word(0x40); // BEGIN quads
    word(1);
    let mut quad = |[left, right]: [f32; 2], [top, bottom]: [f32; 2], z: f32, dark: bool| {
        for (u, v) in [(left, top), (left, bottom), (right, bottom), (right, top)] {
            word(if dark { 0x00232220 } else { 0x00232221 }); // COLOR or NORMAL, TEXCOORD, VTX_16
            word(if dark { 2 | 2 << 5 | 3 << 10 } else { 511 << 20 });
            word(fixed(u, 16.) | fixed(v, 16.) << 16);
            word(fixed(x(u), 4096.) | fixed(y(v), 4096.) << 16);
            word(fixed(z, 4096.));
        }
    };
    // Opening inside the painted frame.
    let (left, right, top) = (10., 21., 14.);
    if leaf {
        quad([left, right], [top, 32.], FRONT - 0.03125 - PIVOT, false);
    } else {
        quad([0., left], [1.125, 32.], FRONT, false);
        quad([right, 32.25], [1.125, 32.], FRONT, false);
        quad([left, right], [1.125, top], FRONT, false);
        quad([left, right], [top, 32.], FRONT - 0.0625, true);
    }
    word(0x41); // END
    bytes
}
// Room 208 with the reverse motion. Leave the unrelated room 209 available.
const LIFT_DOWN: u16 = 0xe001;

// HeartGold field and room models use separate ranges above Black's catalog.
pub fn hgss(code: u16) -> Option<&'static [u8]> {
    if code == panorama::MODEL {
        return Some(panorama::model());
    }
    // Preserve Kanto's edited facades and hand-tuned variants.
    curated(code).or_else(|| nitro3d::prop(code))
}

fn curated(code: u16) -> Option<&'static [u8]> {
    macro_rules! catalog {
        ($folder:literal, $base:literal, $($member:literal),+ $(,)?) => {
            match code.checked_sub($base)? {
                $($member => Some(rom_asset!(concat!(
                    "assets/models/hgss/", $folder, "/", stringify!($member), ".nsbmd"
                )).as_slice())),+,
                _ => None,
            }
        };
    }
    if code == POKEDEX_MODEL {
        return hgss(0xd000 + 139);
    }
    if code == LIFT_DOWN {
        return hgss(0xd000 + 208);
    }
    if code >= 0xd000 {
        return catalog!("room", 0xd000,
            1, 3, 5, 6, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 27, 28, 30,
            39, 40, 41, 45, 48, 49, 60, 61, 62, 63, 64, 65, 66, 67,
            68, 69, 70, 71, 74, 75, 78, 79, 80, 85, 86, 88, 89, 90, 91, 92,
            93, 94, 95, 99, 101, 102, 103, 104, 107, 108, 109, 129, 130, 134, 135, 136, 137, 139, 143, 150, 159,
            160, 177, 199, 200, 202, 204, 208, 211, 212, 218,
        );
    }
    // Field numbers + 1000 identify scaled variants.
    catalog!("field", 0xc000,
        15, 16, 24, 29, 31, 32, 33, 42, 87, 94, 133, 151, 215, 216, 217, 219, 220, 221, 225, 237, 238, 240, 241, 243, 245,
        250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 276, 277, 278, 280, 284, 286, 288, 292, 293, 294, 297, 299, 300,
        301, 302, 303, 306, 307, 308, 310, 311, 313, 314, 315, 316, 317, 318, 319, 320, 321, 329, 330, 1015, 1280, 1288
    )
}

#[derive(Default)]
struct Buildings {
    clips: BTreeMap<u16, Vec<u16>>,
    entries: Vec<(Vec<u8>, Vec<u8>)>,
    ids: BTreeMap<(u16, usize, u16, bool, Shape), u16>,
    textures: Pack,
    // Preserve the published Black model slots of the communication
    // rooms even when furniture in unrelated interiors changes.
    link_room_slots: &'static [(u16, bool, u16)],
}
impl Buildings {
    fn for_area(area: usize) -> Self {
        // (catalog model, side stair, local model ID)
        let link_room_slots: &[_] = match area {
            282 => &[
                (32768, false, 304), (32772, true, 308), (32773, false, 309),
                (32774, false, 310), (32775, false, 311), (32782, false, 314),
                (32939, false, 329), (32941, false, 331),
            ],
            284 => &[
                (32768, false, 304), (32772, false, 308), (32772, true, 309),
                (32782, false, 318), (32939, false, 334), (32940, false, 335),
                (32941, false, 336), (32946, false, 338),
            ],
            _ => &[],
        };
        Self { link_room_slots, ..Self::default() }
    }

    fn add_hgss(&mut self, b: &Bridge, code: u16, data: &[u8]) -> Result<u16> {
        if let Some(&id) = self.ids.get(&(0, 0, code, false, Shape::Native)) {
            return Ok(id);
        }
        // All Black entries and their children have already been assigned.
        // In a full import range we can reuse vacant slots below 304.
        let id = self.spare_id()?;
        self.ids.insert((0, 0, code, false, Shape::Native), id);
        let src = set(data)?;
        // Black stores textures separately. Rebuild a single-block container.
        let mdl = g3d::container_block(data, b"MDL0").ok_or("Missing HGSS model")?;
        let mut file = data[..20].to_vec();
        file[8..12].copy_from_slice(&((20 + mdl.len()) as u32).to_le_bytes());
        file[14..16].copy_from_slice(&1u16.to_le_bytes());
        file[16..20].copy_from_slice(&20u32.to_le_bytes());
        file.extend(mdl);
        let mut def = vec![0; 20];
        def[..2].copy_from_slice(&id.to_le_bytes());
        // HGSS stores doors as separate placements. Attach them to the facade
        // so camera occlusion hides the complete building in Black.
        let door: Option<(u16, [i16; 3])> = match code - 0xc000 {
            42 => Some((151, [0, 2, 65])),
            87 => Some((15, [0, 0, 6])),
            215 => Some((221, [2, 0, 13])),
            217 => Some((225, [2, 0, 21])),
            219 | 245 | 250 | 284 | 294 | 300 => Some((220, [0, 0, 15])),
            240 => Some((24, [1, 2, 11])),
            241 => Some((1015, [0, 4, 22])),
            243 => Some((133, [2, -1, 9])),
            251 | 258 => Some((259, [2, 0, 12])),
            255 => Some((94, [10, 0, 20])),
            256 => Some((260, [10, 0, 32])),
            257 => Some((261, [0, 0, 51])),
            276 => Some((286, [3, 0, 10])),
            278 => Some((15, [0, 0, 12])),
            1280 => Some((1288, [2, 2, 8])),
            280 => Some((288, [3, 2, 10])),
            292 => Some((301, [2, 3, 12])),
            293 => Some((301, [10, 2, 45])),
            297 => Some((307, [2, 0, 12])),
            299 => Some((306, [3, 0, 12])),
            313 => Some((310, [-4, 2, 15])),
            314 => Some((311, [10, 3, 20])),
            315 => Some((94, [2, -1, 11])),
            316 => Some((94, [10, -1, 16])),
            317 => Some((94, [10, -2, 13])),
            318 => Some((16, [0, 0, 15])),
            _ => None,
        };
        if let Some((slot, offsets)) = door {
            let child = 0xc000 + slot;
            let door_id = self.add_hgss(b, child, hgss(child).ok_or("Missing HGSS door")?)?;
            def[4..6].copy_from_slice(&door_id.to_le_bytes());
            for (dst, value) in def[6..12].chunks_exact_mut(2).zip(offsets) {
                dst.copy_from_slice(&value.to_le_bytes());
            }
        } else {
            def[4..6].fill(0xff);
        }
        def[12..14].fill(0xff);
        def.extend([0xff; 16]);
        // A door is a separate field entry. Black selects it by kind and
        // plays group 0 on entry, group 1 on closing, per placement.
        if matches!(code - 0xc000, 16 | 220) {
            def[2] = 2;
            def.truncate(16);
            def.extend(center_door_motion(b)?);
        } else if let Some((kind, clips)) = hgss_door_motion(code) {
            def[2] = kind;
            def[16..20].copy_from_slice(&[2, 0, 1, 2]);
            for (slot, clip) in clips.iter().enumerate() {
                let relative = (def.len() - 16) as u32;
                let start = 20 + slot * 4;
                def[start..start + 4].copy_from_slice(&relative.to_le_bytes());
                def.extend_from_slice(clip);
            }
        }
        // Black stores looping clips relative to the animation header.
        let override_clips;
        let clips: &[&[u8]] = match code {
            _ if self.clips.contains_key(&code) => {
                if def[2] != 0 {
                    return Err("Cannot replace door motion with looping clips".into());
                }
                override_clips = nitro3d::clips(&self.clips[&code])?;
                &override_clips
            }
            53447 => &[
                rom_asset!("assets/models/hgss/vermilion/192.nsbta"),
                rom_asset!("assets/models/hgss/vermilion/193.nsbtp"),
                rom_asset!("assets/models/hgss/vermilion/194.nsbca"),
            ],
            53448 => &[
                rom_asset!("assets/models/hgss/vermilion/195.nsbta"),
                rom_asset!("assets/models/hgss/vermilion/196.nsbtp"),
                rom_asset!("assets/models/hgss/vermilion/197.nsbca"),
            ],
            // Both waterfalls of Mt. Silver share the same foam.
            49471 | 49472 => &[
                rom_asset!("assets/models/hgss/mt-silver/84.nsbtp"),
                rom_asset!("assets/models/hgss/mt-silver/85.nsbta"),
            ],
            53456 => &[rom_asset!("assets/models/hgss/elevator/224.nsbta")],
            LIFT_DOWN => &[rom_asset!("assets/models/hgss/elevator/225.nsbta")],
            53398 => &[rom_asset!("assets/models/hgss/name-rater/88.nsbta")],
            53425 => &[rom_asset!("assets/models/hgss/silph/181.nsbca")],
            53450 => &[rom_asset!("assets/models/hgss/celadon/199.nsbta")],
            53452 => &[rom_asset!("assets/models/hgss/saffron/206.nsbta")],
            _ => &[],
        };
        if !clips.is_empty() {
            def[16..20].copy_from_slice(&[1, 0, clips.len() as u8, 1]);
            for (slot, clip) in clips.iter().enumerate() {
                let relative = (def.len() - 16) as u32;
                let start = 20 + slot * 4;
                def[start..start + 4].copy_from_slice(&relative.to_le_bytes());
                def.extend_from_slice(clip);
            }
        }
        if code == POKEDEX_MODEL {
            file = nsbmd::replace_map_lists(&file, &[mesh::pokedex_list()])
                .ok_or("Cannot encode Pokédex")?;
            nsbmd::retarget_map_material(&mut file, 0, "poster02", btx::POKEDEX, 64, 64, false, false)
                .ok_or("Cannot bind Pokédex texture")?;
            self.textures.generated(btx::POKEDEX)?;
            self.entries.push((def, file));
        } else {
            self.bind(src, def, file, 0, code as usize)?;
        }
        Ok(id)
    }

    fn add_depot(&mut self, b: &Bridge, code: u16) -> Result<u16> {
        if let Some(&id) = self.ids.get(&(0, 0, code, false, Shape::Native)) {
            return Ok(id);
        }
        let (_, index, slot) = props::unpack_model(PLANT).ok_or("Invalid plant model")?;
        let data = b.member(Member { arc: 229, index })?;
        let (slot, _, file) = props::model_files(&data)
            .find(|r| r.0 == slot)
            .ok_or("Missing plant model")?;
        let mut def = data
            .get(offset(&data, slot)?..offset(&data, slot + 1)?)
            .filter(|x| x.len() >= 16)
            .ok_or("Truncated model definition")?
            .to_vec();
        let id = self.spare_id()?;
        self.ids.insert((0, 0, code, false, Shape::Native), id);
        def[..2].copy_from_slice(&id.to_le_bytes());
        let mut lists = nsbmd::model_lists(file).ok_or("Missing plant geometry")?;
        if lists.len() != 8 || nsbmd::decode_list(&lists[4]).len() != 2 {
            return Err("Unexpected plant door geometry".into());
        }
        let leaf = code == DEPOT_DOOR_MODEL;
        if leaf {
            lists.iter_mut().for_each(|list| *list = vec![0; 4]);
        }
        lists[4] = depot_door_list(leaf);
        let file = nsbmd::replace_map_lists(file, &lists).ok_or("Cannot cut the plant door")?;
        let tex = b.member(Member { arc: 176, index })?;
        self.bind(set(&tex)?, def, file, 229, index)?;
        Ok(id)
    }

    // A free imported slot, else a vacant one below the imported range.
    fn spare_id(&self) -> Result<u16> {
        self.free_id().or_else(|_| {
            (1..304)
                .rev()
                .find(|x| !self.ids.values().any(|v| v == x))
                .ok_or_else(|| "No unused building slot".into())
        })
    }

    fn free_id(&self) -> Result<u16> {
        (304..400)
            .filter(|x| !self.link_room_slots.iter().any(|entry| entry.2 == *x))
            .find(|x| !self.ids.values().any(|v| v == x))
            .ok_or_else(|| "Too many imported models in this matrix".into())
    }

    fn add(
        &mut self,
        b: &Bridge,
        arc: u16,
        index: usize,
        local: u16,
        static_pose: bool,
        shape: Shape,
    ) -> Result<u16> {
        if let Some(id) = self.ids.get(&(arc, index, local, static_pose, shape)) {
            return Ok(*id);
        }
        let data = b.member(Member { arc, index })?;
        let (slot, _, file) = props::model_files(&data)
            .find(|r| r.1 == local)
            .ok_or_else(|| format!("Model {local} missing from pack {arc}/{index}"))?;
        let mut def = data
            .get(offset(&data, slot)?..offset(&data, slot + 1)?)
            .filter(|x| x.len() >= 16)
            .ok_or("Truncated model definition")?
            .to_vec();
        // Keep base IDs intact. Imported models and their doors get unused local IDs.
        let barrier = static_pose && props::pack_model(arc == 229, index, slot) == Some(32790);
        let id = if barrier || shape == Shape::Mirrored {
            // These are appended after all regular imports, including HGSS.
            self.spare_id()?
        } else if arc == 229 && index == 0 && !static_pose {
            local
        } else if let Some(&(_, _, id)) = self.link_room_slots.iter().find(|&&(code, side, _)| {
            !static_pose && side == (shape == Shape::Narrow) && props::pack_model(arc == 229, index, slot) == Some(code)
        }) {
            id
        } else {
            self.free_id()?
        };
        self.ids
            .insert((arc, index, local, static_pose, shape), id);
        def[..2].copy_from_slice(&id.to_le_bytes());
        let child = u16::from_le_bytes([def[4], def[5]]);
        if child != 0xffff {
            let other = self.add(b, arc, index, child, false, Shape::Native)?;
            def[4..6].copy_from_slice(&other.to_le_bytes());
        }
        if (arc, index, local) == (230, 33, 114) && !static_pose {
            // Black's warp04 normally waits for a script. Silph uses native
            // directional warps, so loop its embedded ring animation on sight.
            def[16] = 1;
        }
        if static_pose {
            // Keep the placement and child link. Drop the motion ID, animation
            // counts, offsets and embedded clips from this copy only.
            def.truncate(16);
            def[12..14].copy_from_slice(&u16::MAX.to_le_bytes());
            def.extend([0; 4]);
            def.extend([0xff; 16]);
        }
        let tex = b.member(Member {
            arc: if arc == 229 { 176 } else { 177 },
            index,
        })?;
        let src = set(&tex)?;
        let mut file = file.to_vec();
        if static_pose && props::pack_model(arc == 229, index, slot) == Some(37671) {
            let mut lists = nsbmd::model_lists(&file).ok_or("Missing aircraft geometry")?;
            let wing = lists.first_mut().ok_or("Missing aircraft wing")?;
            *wing = aircraft_wings(wing)?;
            file = nsbmd::replace_map_lists(&file, &lists).ok_or("Cannot detach aircraft")?;
        }
        if (arc, index, slot) == (230, 0, 1) {
            file = nsbmd::replace_map_lists(&file, &[doormat_list()])
                .ok_or("Cannot re-encode the doormat")?;
        }
        if (arc, index, slot) == (230, 0, 12) {
            // Shape 0 uses idr_sink01. Shape 1 is the floor shadow.
            file = nsbmd::extend_shape(&file, 0, &sink_right_side())
                .ok_or("Cannot close the right side of the sink")?;
        }
        if props::pack_model(arc == 229, index, slot) == Some(33709) {
            // The rear of elevator01 protrudes above a room's back wall in
            // the field camera. Keep the sliding panels and control frame.
            let mut lists = nsbmd::model_lists(&file).ok_or("Missing elevator geometry")?;
            *lists.get_mut(1).ok_or("Missing elevator shaft")? = vec![0; 4];
            file = nsbmd::replace_map_lists(&file, &lists).ok_or("Cannot recess elevator")?;
        }
        // Original scale 64. Keep the pier visible and place the walkable
        // bow at height 2 * 108/64, just below the actors' feet.
        if matches!(shape, Shape::Moored | Shape::Promenade) {
            if shape == Shape::Promenade { file = liner_bow(&file)?; }
            let scale = if shape == Shape::Moored { 40 } else { 108 };
            nsbmd::set_rigid_scale(&mut file, scale).ok_or("Invalid Royal Unova model")?;
        }
        // The frontal flight shares the source model but spans two lanes.
        if shape == Shape::Narrow {
            nsbmd::halve_depth(&mut file).ok_or("Invalid stair depth")?;
        }
        if shape == Shape::Mirrored {
            nsbmd::flip_picture(&mut file, 32).ok_or("Invalid rock picture")?;
        }
        if barrier {
            // Give the barrier its own palette, leaving ordinary cave rocks intact.
            let [_, palettes] = nsbmd::binding_ranges(&file).ok_or("Missing rock palette")?;
            bind_names(&mut file[palettes], &mut def, Vec::new(), |name| {
                let i = src.palettes.iter().position(|p| p.name == name).ok_or("Missing rock colours")?;
                self.textures.palette(&src, i, "km_slate_rock")?;
                self.textures.slate_rock("km_slate_rock");
                Ok("km_slate_rock".into())
            })?;
        }
        self.bind(src, def, file, arc, index)?;
        Ok(id)
    }

    fn bind(
        &mut self,
        src: Tex0<'_>,
        mut def: Vec<u8>,
        mut file: Vec<u8>,
        arc: u16,
        index: usize,
    ) -> Result<()> {
        let [textures, palettes] =
            nsbmd::binding_ranges(&file).ok_or("Cannot read model bindings")?;
        let [frames, colors] = pattern_names(&def)?;
        let mut aliases = BTreeMap::new();
        bind_names(&mut file[textures], &mut def, frames, |name| {
            let Some(i) = src.textures.iter().position(|t| t.name == name) else {
                return Ok(name.to_string());
            };
            // Several HeartGold furniture textures use a bare palette
            // name. Give each such pair its own unambiguous Black binding.
            let bare = name.strip_suffix(".1").unwrap_or(name);
            let room_palette = arc == 0 && index >= 0xd000
                && src.palettes.iter().any(|p| p.name == bare);
            // The pad and the rings use separate palettes in Black. Give
            // Kenon's texture-only preview the same bindings as the model.
            if (arc, index) == (230, 33) {
                let palette = match name {
                    "warp03" => Some("gtswarp_g"),
                    "warp_g" => Some("warp_g"),
                    _ => None,
                };
                if let Some(palette) = palette {
                    aliases.insert(palette.to_string(), format!("{name}_pl"));
                }
            }
            let alias = if room_palette || self.textures.conflict(&src, i)? {
                let key = format!("kp{arc}_{index}_{i}");
                let palette = if room_palette {
                    bare.to_string()
                } else {
                    format!("{name}_pl")
                };
                aliases.insert(palette, format!("{key}_pl"));
                key
            } else {
                name.to_string()
            };
            self.textures.texture(&src, i, &alias)?;
            Ok(alias)
        })?;
        bind_names(&mut file[palettes], &mut def, colors, |name| {
            let alias = aliases.get(name).map_or(name, String::as_str);
            if let Some(i) = src.palettes.iter().position(|p| p.name == name) {
                self.textures.palette(&src, i, alias)?;
                if index == 0xd000 + 218 && name == "gof_3_doramu_pl" {
                    self.textures.crimson(alias);
                }
            }
            Ok(alias.to_string())
        })?;
        self.entries.push((def, file));
        Ok(())
    }
    fn encode(&self) -> Result<Vec<u8>> {
        let n = self.entries.len();
        if n > 127 {
            return Err("Matrix exceeds 127 models and submodels".into());
        }
        let mut out = vec![0; 8 + n * 8];
        out[..4].copy_from_slice(&[b'A', b'B', (2 * n) as u8, 0]);
        for (i, part) in self
            .entries
            .iter()
            .map(|e| &e.0)
            .chain(self.entries.iter().map(|e| &e.1))
            .enumerate()
        {
            let size = out.len() as u32;
            out[4 + i * 4..8 + i * 4].copy_from_slice(&size.to_le_bytes());
            out.extend(part);
        }
        let size = out.len() as u32;
        out[4 + n * 8..8 + n * 8].copy_from_slice(&size.to_le_bytes());
        Ok(out)
    }
}
/// How a placed copy differs from the source model.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Shape {
    Native,
    // Royal Unova at the pier and at character scale.
    Moored,
    Promenade,
    // A side stair kept within its own lane.
    Narrow,
    // A flat rock with its picture flipped left to right.
    Mirrored,
}

#[derive(Default)]
pub struct Resources {
    pub areas: BTreeMap<usize, u16>,
    pub ids: BTreeMap<(usize, u16, bool, Shape), u16>,
    files: Vec<(u16, usize, Vec<u8>)>,
    records: Vec<u8>,
}
pub fn tree_sheets(b: &Bridge) -> Result<BTreeMap<(usize, bool), Vec<u8>>> {
    use kenon_core::trees;
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../extract/black2/raw/361");
    let sequel = nds::narc::Narc::open(&path)?;
    let mut sheets = BTreeMap::new();
    for (index, _, aliases) in trees::SHEETS {
        let floccesy = aliases == trees::FLOCCESY;
        let bytes = if floccesy {
            sequel.raw(index)?.to_vec()
        } else {
            b.member(Member { arc: 14, index })?
        };
        sheets.insert((index, floccesy), bytes);
    }
    Ok(sheets)
}

impl Resources {
    /// Keep the distributed import intact. The WASM generators update the
    /// shared terrain and furniture banks after import.
    pub fn generated_banks(&mut self, b: &Bridge, plans: &BTreeMap<usize, Plan>, generated: Option<&Path>) -> Result<()> {
        use kenon_core::{champion, trees};
        let champion_area = plans.values().find(|p| p.league_land() == Some(mesh::CHAMPION))
            .map(|p| self.areas[&p.zone] as usize);
        for plan in plans.values() {
            if let Some(kind) = plan.trees {
                let area = *self.areas.get(&plan.zone).ok_or("Trees need an outdoor bank")? as usize;
                let layers = kind.layers();
                if layers != trees::GREEN && layers != trees::ROUND
                    && !trees::sheets(area).iter().any(|entry| entry.2 == layers)
                {
                    return Err(format!("Zone {}: {kind:?} trees unavailable in bank {area}", plan.zone).into());
                }
            }
        }
        for plan in plans.values().filter(|p| p.textures().any(|id| id == mesh::DOOR_FRAME)) {
            if self.areas.get(&plan.zone).map(|&a| a as usize) != Some(champion::DOOR_BANK) {
                return Err(format!("Zone {}: cabin door frames need bank {}", plan.zone, champion::DOOR_BANK).into());
            }
        }
        for plan in plans.values().filter(|p| p.nugget_bridge) {
            if self.areas.get(&plan.zone).copied().map(usize::from) != Some(champion::BRIDGE_BANK) {
                return Err(format!("Zone {}: Nugget Bridge needs bank {}", plan.zone, champion::BRIDGE_BANK).into());
            }
        }
        let sources = tree_sheets(b)?;
        for (arc, area, bank) in &mut self.files {
            if *arc == 229 && self.ids.keys().any(|(zone, code, _, _)| {
                *code == POKEDEX_MODEL && self.areas[zone] as usize == *area + 210
            }) {
                let bytes = props::unlit_quads(bank, btx::POKEDEX).ok_or("Unexpected Pokédex model")?;
                if let Some(dir) = generated {
                    fs::create_dir_all(dir.join("a/2/2/9"))?;
                    save(&dir.join(format!("a/2/2/9/{area}")), &bytes)?;
                } else {
                    *bank = bytes;
                }
                continue;
            }
            if *arc != 14 || !(282..=284).contains(area) {
                continue;
            }
            let room;
            let base = if Some(*area) == champion_area {
                room = champion::bank(
                    bank,
                    rom_asset!("assets/models/hgss/league/41.nsbtx"),
                    rom_asset!("assets/models/hgss/league/65.nsbtx"),
                    &b.member(Member { arc: 14, index: champion::WATER })?,
                )?;
                &room
            } else {
                &*bank
            };
            let mut bytes = trees::bank(base, *area, |i, sequel| sources.get(&(i, sequel)).map(Vec::as_slice))?;
            if *area == champion::BRIDGE_BANK {
                bytes = champion::nugget_bridge(&bytes, nitro3d::bank(13).ok_or("Missing Route 24 bank")?)?;
            }
            if *area == champion::DOOR_BANK {
                let liner = b.member(Member { arc: 14, index: champion::LINER })?;
                bytes = champion::door_frame(&bytes, &liner)?;
            }
            if let Some(dir) = generated {
                fs::create_dir_all(dir.join("a/0/1/4"))?;
                save(&dir.join(format!("a/0/1/4/{area}")), &bytes)?;
            } else {
                *bank = bytes;
            }
        }
        Ok(())
    }

    pub fn write(&self, project: &Project) -> Result<()> {
        for (arc, index, bytes) in &self.files {
            project.write_member(*arc, *index, bytes)?;
        }
        if !self.files.is_empty() {
            save(&project.root.join("a/0/1/3"), &self.records)?;
        }
        Ok(())
    }
}
pub fn prepare(
    b: &Bridge,
    plans: &BTreeMap<usize, Plan>,
    layouts: &BTreeMap<usize, Layout>,
) -> Result<Resources> {
    let mut res = Resources::default();
    let mut groups: BTreeMap<_, Vec<&Plan>> = BTreeMap::new();
    for (&zone, plan) in plans {
        if plan.pokemon_center {
            continue;
        }
        // A four-block room uses the field loader and its own matrix.
        let key = if plan.room.is_some() && plan.chunks.len() < 4 {
            (true, zone)
        } else {
            (false, layouts.get(&zone).map_or(zone, |l| l.matrix))
        };
        groups.entry(key).or_default().push(plan);
    }
    res.records = b.source().read("a/0/1/3")?;
    // Non-seasonal sector N reads terrain N and buildings N - 210.
    // Keep the three furniture pools in their published rotation.
    const FIRST: usize = 282;
    const POOLS: [usize; 3] = [FIRST + 2, FIRST, FIRST + 1];
    if res.records.len() != FIRST * 10 || b.base_archive(14)?.len() > FIRST
        || b.base_archive(229)?.len() > FIRST - 210 || b.base_archive(176)?.len() > FIRST - 210
    {
        return Err("Incompatible Black/White sector table".into());
    }
    let mut pools: BTreeMap<usize, Vec<&Plan>> = BTreeMap::new();
    let mut next = 0;
    for ((indoor, _), group) in groups {
        if let Some(land) = group.iter().find_map(|p| p.hgss_land.as_ref()) {
            if group.iter().any(|p| p.hgss_land.as_ref().is_none_or(|l| l.bank != land.bank)) {
                return Err(format!("Zone {}: one map needs one HGSS bank", group[0].zone).into());
            }
            let area = land::sector(land.bank).ok_or("HGSS bank without a sector")?;
            pools.entry(area).or_default().extend(group);
            continue;
        }
        let custom = group.iter().any(|p| {
            p.props.iter().any(|m| {
                m.static_pose
                    || depot(m.model)
                    || hgss(m.model).is_some()
                    || props::unpack_model(m.model).is_some()
            }) || p
                .textures()
                .any(|s| btx::is_generated(s) || nitro3d::terrain(s).is_some() || maprender::ground_slot(s).is_some())
        });
        if !custom {
            continue;
        }
        // Field packs rotate from 284 in published matrix order.
        // Keep small rooms independent of their floor texture. Balance
        // the three DS banks by sharing the largest furniture sets.
        let area = if indoor {
            match group[0].zone {
                // The League lobby needs 29 textures, more than the shared banks can spare.
                755 => 285,
                // Museum exhibits, gyms and mansion statues.
                444..=446 | 476..=477 | 735..=738 => 283,
                // Silph, Cerulean and the original Link Room bank.
                756..=760 | 464..=465 | 481..=491 | 723..=724 | 797..=803
                | 830 | 834 | 839 | 847 | 854 | 859 | 865 | 979 => 284,
                _ => 282,
            }
        } else {
            let area = POOLS[next];
            next = (next + 1) % POOLS.len();
            // Bank 284 corrupts Articuno and the port sprites. Reuse
            // Seafoam B3F and Two Island respectively. Advance the rotation
            // above to preserve unrelated matrix IDs.
            match (area, group[0].zone) {
                (284, 746) => 283,
                (284, 819..=827) => 282,
                _ => area,
            }
        };
        pools.entry(area).or_default().extend(group);
    }
    for (&area, group) in &pools {
        // Vermilion Gym used these before it had its own bank. Players already
        // hold the shared bank with them.
        let former: &[&str] = if area == FIRST {
            &["hg_i_gve", "km231_048", "km244_041", "km229_045", "km229_053", "km231_047"]
        } else {
            &[]
        };
        let mut ids: BTreeSet<_> = group
            .iter()
            .filter(|p| !p.cycling_road)
            .flat_map(|p| p.textures().filter(move |id| !p.hgss_interior() || *id == btx::TOWER))
            .chain(former.iter().copied())
            // `generated_banks` adds it to the bank players already hold.
            .filter(|id| *id != mesh::DOOR_FRAME)
            .filter(|id| btx::is_generated(*id) || nitro3d::terrain(id).is_some() || maprender::ground_slot(id).is_some())
            .collect();
        if area == FIRST {
            // The first Champion room used this sheet. Players already hold
            // the bank with it, so keep the bank as distributed.
            ids.insert("km244_040king");
        }
        let mut models: BTreeSet<_> = group
            .iter()
            .flat_map(|p| {
                p.props
                    .iter()
                    .map(|m| (m.model, m.static_pose, p.shape(m)))
            })
            .collect();
        if area == FIRST {
            // Both electric fences of Vermilion Gym, before its own bank.
            models.extend([53447, 53448].map(|code| (code, false, Shape::Native)));
        }
        // Keep the original Black slots (including attached doors) in each
        // shared pack. Other towns and rooms refer to them by local number.
        for plan in group {
            // The house doors used a still copy before they opened. Keep its
            // slot so other rooms retain their model IDs.
            if plan.props.iter().any(|p| p.model == 40985 && plan.wall_door(p)) {
                models.insert((40985, true, Shape::Native));
            }
            // The former bow door shared its slot with other maps.
            if plan.zone == 675 {
                models.insert((39846, false, Shape::Native));
            }
            if !plan.props.iter().any(|p| hgss(p.model).is_some()) {
                continue;
            }
            let previous: &[u16] = match plan.zone {
                428 => &[5, 6],
                434 => &[42146],
                443 => &[4, 5, 41247, 42028],
                // Preserve local IDs in the shared gym and mansion pack after
                // moving the museum books into the room mesh.
                444 => &[53309],
                446 => &[32790, 32791],
                458 => &[4, 5, 42028],
                473 => &[40989, 42528, 42530, 42532, 43932, 46877],
                496 => &[4, 5, 43038],
                545 => &[4, 42017, 42028],
                // Keep both old Black lift models in bank 282. Removing their
                // slots would renumber furniture throughout the islands.
                583 => &[32804, 33709],
                575 => &[41119, 41636, 42028, 43038, 43039, 43421],
                620 => &[4, 5, 42017, 42028, 43038],
                // Keep the former lab stair slot so other interiors retain their model IDs.
                731 => &[32772],
                748 => &[4],
                _ => &[],
            };
            models.extend(previous.iter().map(|&code| (code, false, Shape::Native)));
        }
        // Viridian was published first. Append new imports after its lights.
        let mut models: Vec<_> = models.into_iter().collect();
        // The cut plant takes the original's place so later local IDs stay put.
        models.sort_by_key(|&(code, fixed, shape)| (match code {
            panorama::MODEL => 12,
            _ if matches!(shape, Shape::Moored | Shape::Promenade) => 11,
            _ if shape == Shape::Mirrored => 10,
            // Append Victory Road's rock without renumbering the shared furniture.
            32790 if fixed => 9,
            DEPOT_DOOR_MODEL => 8,
            0..=0xbfff | 49467..=49470 | 49481 | DEPOT_MODEL => 0,
            // Append the station, Silph, signs, streetlights and closed buildings
            // after the existing towns so their local IDs remain unchanged.
            49181 | 49183 | 49185 | 49404..=49406 | 49408 | 49409 | 49482 => 2,
            49454 | 49455 => 3,
            49194 => 4,
            POKEDEX_MODEL => 5,
            53311 if area == 282 => 6,
            53456 | LIFT_DOWN => 6,
            53447 | 53448 => 7,
            _ => 1,
        }, if code == DEPOT_MODEL { PLANT } else { code }));
        let member = area - 210;
        for plan in group {
            res.areas.insert(plan.zone, area as u16);
        }
        let src = (2 + SPRING) * 10;
        res.records.resize((area + 1) * 10, 0);
        res.records.copy_within(src..src + 10, area * 10);
        res.records[area * 10 + 2..area * 10 + 4].copy_from_slice(&(area as u16).to_le_bytes());
        res.records[area * 10 + 4] = wind::MEMBER as u8;
        res.files.push((14, area, ground(b, SPRING, &ids, group)?));
        let mut buildings = Buildings::for_area(area);
        for plan in group {
            for (&code, clips) in &plan.hgss_animations {
                if buildings.clips.insert(code, clips.clone()).is_some_and(|old| old != *clips) {
                    return Err(format!("Conflicting clips for model {code} in area {area}").into());
                }
            }
        }
        // The field uses entry 21 as its default for this placement table.
        for (code, static_pose, shape) in std::iter::once((21, false, Shape::Native)).chain(models) {
            let id = if depot(code) {
                buildings.add_depot(b, code)?
            } else if let Some(data) = hgss(code) {
                buildings.add_hgss(b, code, data)?
            } else {
                let (arc, index, local) =
                    if let Some((inner, index, slot)) = props::unpack_model(code) {
                        let arc = if inner { 229 } else { 230 };
                        let data = b.member(Member { arc, index })?;
                        let (_, local, _) = props::model_files(&data)
                            .find(|r| r.0 == slot)
                            .ok_or("Missing model")?;
                        (arc, index, local)
                    } else {
                        (229, 0, code)
                    };
                buildings.add(b, arc, index, local, static_pose, shape)?
            };
            for p in group {
                res.ids.insert((p.zone, code, static_pose, shape), id);
            }
        }
        res.files.push((229, member, buildings.encode()?));
        res.files.push((176, member, buildings.textures.encode()?));
    }
    if !pools.is_empty() {
        // Unova keeps its own animations. Only Kanto's sectors name this one.
        if b.base_archive(wind::ARCHIVE)?.len() != wind::MEMBER {
            return Err("Unexpected number of ground animations".into());
        }
        let index = b.source().read("a/0/1/3")?[(2 + SPRING) * 10 + 4] as usize;
        let native = b.member(Member { arc: wind::ARCHIVE, index })?;
        res.files.push((wind::ARCHIVE, wind::MEMBER, wind::animation(&native)?));
    }
    Ok(res)
}

// Crop uneven cells and anchor the feet at the native model's baseline.
fn walking_cell(
    sheet: &kenon_core::image::Rgba,
    x_range: std::ops::Range<usize>,
    y_range: std::ops::Range<usize>,
    standing: bool,
    white_key: bool,
) -> Result<Vec<u8>> {
    let mut frame = kenon_core::image::Rgba::new(32, 32);
    let mut pixels = Vec::new();
    for y in y_range {
        for x in x_range.clone() {
            let [r, g, b, alpha] = sheet.get(x, y);
            if alpha >= 128 && !(white_key && [r, g, b] == [255; 3]) {
                pixels.push((x, y, [r, g, b, 255]));
            }
        }
    }
    let bottom = pixels.last().ok_or("Empty character pose")?.1;
    let left = pixels.iter().map(|p| p.0).min().unwrap();
    let right = pixels.iter().map(|p| p.0).max().unwrap();
    let baseline = if standing { 30 } else { 31 };
    for (x, y, pixel) in pixels {
        let dx = x + 16 - (left + right + 1) / 2;
        let Some(dy) = (y + baseline).checked_sub(bottom) else {
            continue;
        };
        let dest = (dy * 32 + dx) * 4;
        frame.pixels[dest..dest + 4].copy_from_slice(&pixel);
    }
    Ok(maprender::encode_png_fast(&frame))
}

// ChrisX698's sheets put the walking poses above the credit line.
fn hgss_frames(
    sheet: &kenon_core::image::Rgba,
    columns: [usize; 4],
    rows: [usize; 5],
) -> Result<Vec<Vec<u8>>> {
    let mut frames = Vec::new();
    for row in [1, 0, 3, 2] {
        for col in 0..3 {
            frames.push(walking_cell(
                sheet,
                columns[col]..columns[col + 1],
                rows[row]..rows[row + 1],
                col == 0,
                true,
            )?);
        }
    }
    Ok(frames)
}

// The model expects back, front, left, right, with idle before both steps.
fn walking_frames(png: &[u8]) -> Result<Vec<Vec<u8>>> {
    let sheet = kenon_core::import::decode_png(png)?;
    if (sheet.width, sheet.height) == (96, 128) {
        // The 3 × 4 transparent sheets mix directions within each row.
        return [0, 2, 10, 5, 8, 11, 6, 3, 9, 1, 4, 7]
            .into_iter()
            .enumerate()
            .map(|(i, cell)| {
                let (x, y) = (cell % 3 * 32, cell / 3 * 32);
                walking_cell(&sheet, x..x + 32, y..y + 32, i % 3 == 0, false)
            })
            .collect();
    }
    if (sheet.width, sheet.height) == (191, 254) {
        return hgss_frames(&sheet, [0, 24, 48, 72], [0, 34, 68, 102, 136]);
    }
    if (sheet.width, sheet.height) == (238, 228) {
        return hgss_frames(&sheet, [0, 34, 64, 91], [0, 46, 82, 117, 153]);
    }
    if (sheet.width, sheet.height) == (263, 193) {
        return hgss_frames(&sheet, [0, 29, 55, 85], [0, 44, 78, 112, 149]);
    }
    if (sheet.width, sheet.height) != (256, 256) {
        return Err(
            "Expected a 256 × 256 sheet or an HGSS sheet for Blue (191 × 254), Brock (238 × 228), Misty (263 × 193) or Lt. Surge (96 × 128)".into(),
        );
    }
    let mut frames = Vec::new();
    for row in [3, 0, 1, 2] {
        for col in [0, 1, 3] {
            let mut frame = kenon_core::image::Rgba::new(32, 32);
            // Align the feet to the native model's baseline (rows 30/31).
            for y in 0..31 {
                for x in 0..32 {
                    let src = ((row * 64 + y * 2) * 256 + col * 64 + x * 2) * 4;
                    let dest = ((y + 1) * 32 + x) * 4;
                    frame.pixels[dest..dest + 4].copy_from_slice(&sheet.pixels[src..src + 4]);
                }
            }
            frames.push(maprender::encode_png_fast(&frame));
        }
    }
    Ok(frames)
}

fn sprite_record(table: &[u8], code: u16) -> Result<&[u8]> {
    table.get(4..).ok_or("Truncated character table")?
        .chunks_exact(28)
        .find(|row| row[..2] == code.to_le_bytes() && row[2] == 1)
        .ok_or_else(|| format!("2D sprite not found: {code}").into())
}

pub(super) fn added_sprite(code: u16) -> bool {
    (0x3000..=0x3eff).contains(&code)
}

impl Resources {
    pub fn sprites(
        &mut self,
        b: &Bridge,
        plans: &BTreeMap<usize, Plan>,
        folder: &Path,
        rom_only: bool,
    ) -> Result<()> {
        let mut sheets = BTreeMap::new();
        let sources = plans.values().flat_map(|plan| {
            plan.npcs
                .iter()
                .filter_map(|npc| Some((npc.sprite, ActorSheet::File(npc.sheet.clone()?))))
                .chain(plan.actor_sheets.iter().map(|(&id, sheet)| (id, sheet.clone())))
        });
        for (code, sheet) in sources {
            if let ActorSheet::File(name) = &sheet {
                let path = Path::new(name);
                if path.file_name() != Some(path.as_os_str())
                    || path.extension().is_none_or(|s| s != "png")
                {
                    return Err(format!("Invalid sprite sheet: {name}").into());
                }
            }
            if sheets.insert(code, sheet.clone()).is_some_and(|old| old != sheet) {
                return Err(format!("Two sheets for character {code}").into());
            }
        }
        if sheets.is_empty() {
            return Ok(());
        }
        if let Some(code) = sheets.keys().find(|&&id| !added_sprite(id)) {
            return Err(format!("Custom sprites require a new code in 0x3000..0x3eff: {code}").into());
        }
        let mut table = b.member(Member { arc: 48, index: 0 })?;
        let first = b.base_archive(49)?.len();
        const STRIDE: usize = 28;
        let native = table.clone();
        let texture = |row: &[u8]| b.member(Member {
            arc: 49,
            index: u16::from_le_bytes([row[16], row[17]]) as usize,
        });
        let trainer = sprite_record(&native, 180)?;
        let trainer_texture = texture(trainer)?;
        // Codes in ascending order keep the texture member order stable.
        let rows = u32::from_le_bytes(native[..4].try_into()?) as usize;
        if native.len() != 4 + rows * STRIDE {
            return Err("Invalid character table".into());
        }
        for (i, (code, sheet)) in sheets.into_iter().enumerate() {
            // The players' import runs before their generators.
            if rom_only && match &sheet {
                ActorSheet::File(name) => name == "elite-four-lorelei.png" || name == "elite-four-agatha.png",
                ActorSheet::Generated { .. } => true,
            } {
                continue;
            }
            if native[4..].chunks_exact(STRIDE).any(|row| row[..2] == code.to_le_bytes()) {
                return Err(format!("Occupied character code: {code}").into());
            }
            let mut lying = None;
            let (template, bytes) = match sheet {
                ActorSheet::File(name) => {
                    let frames = walking_frames(&fs::read(folder.join(name))?)?;
                    (trainer, kenon_core::characters::build_texture(&trainer_texture, &frames)?)
                }
                ActorSheet::Generated { generated, offset } => {
                    lying = Some(offset);
                    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
                        .join(format!("../../extract/heartgold/kanto/generated/a/0/4/9/{}", first + i));
                    let bytes = fs::read(&path).map_err(|e|
                        format!("{}: {e}. Run ./scripts/assets/game-assets prepare", path.display()))?;
                    (sprite_record(&native, generated)?, bytes)
                }
            };
            let index = first + i;
            let at = table.len();
            table.extend_from_slice(template);
            let record = &mut table[at..];
            record[..2].copy_from_slice(&code.to_le_bytes());
            record[16..18].copy_from_slice(&u16::try_from(index)?.to_le_bytes());
            if let Some([x, z]) = lying {
                // Drawn like a person. Pokémon bounce in place after a conversation.
                record[3] = 2;
                record[4] = 0;
                record[13] = x as u8;
                record[15] = z as u8;
            }
            self.files.push((49, index, bytes));
        }
        let count = u32::try_from((table.len() - 4) / STRIDE)?;
        table[..4].copy_from_slice(&count.to_le_bytes());
        self.files.push((48, 0, table));
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn black() -> Bridge {
        let path = env::var_os("DATA").map(PathBuf::from).or_else(data_root::eidos_default).unwrap();
        Bridge::new(source::open(&path).1.unwrap())
    }

    #[test]
    #[ignore = "requires the local IPKJ extraction"]
    fn nitro3d_portable_library() -> Result<()> {
        let b = black();
        let mut count = 0;
        for code in (0xc000..0xc000+340).chain(0xd000..0xd000+222) {
            let Some(data) = hgss(code) else {
                assert!(matches!(code, 49423 | 53286 | 53375 | 53461), "{code}");
                continue;
            };
            let mut buildings = Buildings::default();
            buildings.add_hgss(&b, code, data).map_err(|e| format!("prop {code}: {e}"))?;
            buildings.encode()?;
            buildings.textures.encode()?;
            count += 1;
        }
        assert_eq!(count, 558);
        assert!(hgss(0xc000 + 340).is_none());
        assert!(hgss(0xd000 + 222).is_none());
        assert!(nitro3d::bank(106).is_none());
        assert!(nitro3d::terrain("hg0_1").is_none());
        let mut textures = 0;
        for index in 0..106 {
            let src = set(nitro3d::bank(index).unwrap())?;
            for slot in 0..src.textures.len() {
                let key = format!("hg{index:03}_{slot:03}");
                let mut pack = Pack::default();
                pack.hgss_terrain(&src, slot, &key)?;
                let preview = nitro3d::preview(&key).ok_or_else(|| format!("Invalid {key}"))?;
                let output = pack.encode()?;
                assert!(set(&output)?.decode(0).unwrap().pixels == preview.pixels, "{key}");
                textures += 1;
            }
        }
        assert_eq!(textures, 3658);
        assert!(nitro3d::clips(&[192, 192]).is_err());
        assert!(nitro3d::clips(&[65535]).is_err());
        let mut animated = Buildings::default();
        animated.clips.insert(53447, vec![192, 193, 194]);
        animated.add_hgss(&b, 53447, hgss(53447).unwrap())?;
        let mut reference = Buildings::default();
        reference.add_hgss(&b, 53447, hgss(53447).unwrap())?;
        assert_eq!(animated.encode()?, reference.encode()?);
        Ok(())
    }

    #[test]
    fn vermilion_fences_loop_surface_pattern_and_joint_clips() -> Result<()> {
        let b = black();
        let mut buildings = Buildings::default();
        for code in [53447, 53448] {
            buildings.add_hgss(&b, code, hgss(code).unwrap())?;
            let def = &buildings.entries.last().unwrap().0;
            let header = &def[16..];
            assert_eq!(&header[..4], &[1, 0, 3, 1]);
            for (slot, kind) in [b"BTA0", b"BTP0", b"BCA0"].iter().enumerate() {
                let start = offset(header, slot)?;
                assert_eq!(&header[start..start + 4], *kind);
            }
            assert_eq!(offset(header, 3)?, u32::MAX as usize);
            let surface = nsbmd::SrtAnim::parse(&header[offset(header, 0)?..], 0).unwrap();
            assert_eq!(surface.frames, 120);
            assert_eq!(surface.names(), ["lambert19"]);
            let [frames, palettes] = pattern_names(def)?;
            assert_eq!((frames.len(), palettes.len()), (9, 9));
        }
        Ok(())
    }

    #[test]
    fn celadon_greenhouse_animates_all_three_materials() -> Result<()> {
        let b = black();
        let mut buildings = Buildings::default();
        let code = 0xd000 + 202;
        buildings.add_hgss(&b, code, hgss(code).unwrap())?;
        let header = &buildings.entries[0].0[16..];
        assert_eq!(&header[..4], &[1, 0, 1, 1]);
        let clip = nsbmd::SrtAnim::parse(&header[offset(header, 0)?..], 0).unwrap();
        assert_eq!(clip.frames, 31);
        assert_eq!(clip.names(), ["anime_w", "anime_w1", "anime_w2"]);
        for i in 0..3 {
            assert!((1..clip.frames).any(|frame| clip.at(i, frame) != clip.at(i, 0)));
        }
        Ok(())
    }

    #[test]
    fn saffron_warp_uses_the_looping_texture_animation() -> Result<()> {
        let b = black();
        let mut buildings = Buildings::default();
        let code = 0xd000 + 204;
        buildings.add_hgss(&b, code, hgss(code).unwrap())?;
        let header = &buildings.entries[0].0[16..];
        assert_eq!(&header[..4], &[1, 0, 1, 1]);
        let clip = nsbmd::SrtAnim::parse(&header[offset(header, 0)?..], 0).unwrap();
        assert_eq!(clip.frames, 81);
        assert_eq!(clip.names(), ["yuka2", "maruk", "lambert3", "hikari2"]);
        for i in 0..4 {
            assert!((1..clip.frames).any(|frame| clip.at(i, frame) != clip.at(i, 0)));
        }
        Ok(())
    }

    #[test]
    fn lab_pokedex_uses_texture_colours_without_a_light() -> Result<()> {
        let b = black();
        let mut buildings = Buildings::for_area(282);
        buildings.add_hgss(&b, 0xd000 + 139, hgss(0xd000 + 139).unwrap())?;
        let device = buildings.add_hgss(&b, POKEDEX_MODEL, hgss(POKEDEX_MODEL).unwrap())?;
        let base = buildings.encode()?;
        let lit = props::unlit_quads(&base, btx::POKEDEX).unwrap();
        assert_eq!(base.len(), lit.len());
        let mut found = false;
        for ((_, id, before), (_, after_id, after)) in props::model_files(&base).zip(props::model_files(&lit)) {
            assert_eq!(id, after_id);
            if id != device {
                assert_eq!(before, after);
                continue;
            }
            found = true;
            let model = nsbmd::parse(after).unwrap();
            assert_eq!(model.materials[0].light_mask, 0);
            let old = nsbmd::model_lists(before).unwrap();
            let new = nsbmd::model_lists(after).unwrap();
            assert_eq!(&new[0][12..], &old[0][12..]);
            assert_eq!(new[0][1], 0x20);
            assert_eq!(&new[0][8..12], &0x7fffu32.to_le_bytes());
        }
        assert!(found);
        Ok(())
    }

    #[test]
    fn room_models_bind_palettes_and_leave_link_room_slots_free() -> Result<()> {
        let b = black();
        for area in [282, 284] {
            let mut buildings = Buildings::for_area(area);
            for code in (0xd000..0xd100).chain([POKEDEX_MODEL, LIFT_DOWN]) {
                if let Some(data) = curated(code) {
                    let id = buildings.add_hgss(&b, code, data)?;
                    assert!(!buildings.link_room_slots.iter().any(|entry| entry.2 == id));
                }
            }
            let bytes = buildings.textures.encode()?;
            let bank = set(&bytes)?;
            assert!(!bank.textures.is_empty());
            for (i, texture) in bank.textures.iter().enumerate() {
                let palette = &bank.palettes[bank.palette_index(i).unwrap()];
                assert_eq!(palette.name, format!("{}_pl", texture.name));
                assert!(bank.decode(i).is_some());
            }
        }
        Ok(())
    }

    #[test]
    fn cycling_road_preview_resolves_each_material_palette() -> Result<()> {
        let bike = set(rom_asset!(
            "assets/models/hgss/cycling/route-17.nsbtx"
        ))?;
        assert_eq!(bike.textures.len(), 30);
        for (i, t) in bike.textures.iter().enumerate() {
            let palette = &bike.palettes[bike.palette_index(i).unwrap()];
            let base = palette.name.trim_end_matches("_pl");
            assert!(
                t.name.trim_end_matches("gs") == base
                    || (t.name == "sea_on" && base == "sea_f02"),
                "{} uses {}", t.name, palette.name
            );
            assert!(bike.decode(i).is_some());
        }
        Ok(())
    }

    #[test]
    fn gym_doors_rotate_like_the_pokemon_center() -> Result<()> {
        let b = black();
        for member in [16, 220] {
            let mut buildings = Buildings::default();
            let code = 0xc000 + member;
            buildings.add_hgss(&b, code, hgss(code).unwrap())?;
            let motion = &buildings.entries[0].0[16..];
            for (i, name) in [b"door_pc_op", b"door_pc_cl"].into_iter().enumerate() {
                let clip = &motion[offset(motion, i)?..];
                let jnt = g3d::container_block(clip, b"JNT0").unwrap();
                assert_eq!(&jnt[32..42], name);
                assert_eq!(&jnt[52..56], &[8, 0, 3, 0]); // eight frames, three nodes
            }
            let model = nsbmd::parse(hgss(0xc000 + member).unwrap()).unwrap();
            assert_eq!(model.nodes.len(), 3);
            assert_eq!(model.draws.len(), 2);
            for (node, sign) in [(1, -1.0), (2, 1.0)] {
                let draw = model.draws.iter().find(|d| d.node == node).unwrap();
                let leaf = &model.shapes[draw.shape];
                assert_eq!(leaf.len(), 4);
                // The center seam must sweep an arc around the recessed pivot.
                assert!(leaf.iter().flatten().all(|v| v.pos[2] > 0.0));
                let mut xs = leaf.iter().flatten().map(|v| sign * v.pos[0]);
                assert!(xs.clone().any(|x| x == 0.0));
                assert!(xs.clone().any(|x| x > 0.0));
                assert!(xs.all(|x| x >= 0.0));
            }
        }
        Ok(())
    }

    #[test]
    fn every_hgss_front_door_has_two_playable_groups() -> Result<()> {
        let b = black();
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let plans = read_plans(&root)?;
        let mut count = 0;
        for plan in plans.values().filter(|p| p.room.is_none()) {
            for warp in plan.warps.iter().filter(|w| w.kind == events::Kind::Door) {
                let [x, z] = warp.at;
                let Some(facade) = plan.props.iter().find(|p| {
                    let [a, b, w, h] = p.bounds;
                    (0xc000..0xd000).contains(&p.model) && !p.passable
                        && (a..a + w).contains(&x) && b + h == z + 1
                }) else {
                    continue;
                };
                let mut pack = Buildings::default();
                pack.add_hgss(&b, facade.model, hgss(facade.model).unwrap())?;
                // Pewter annex places the door itself. Other buildings add it first.
                let (def, file) = &pack.entries[0];
                assert!(matches!(def[2], 1 | 2), "{} at {x},{z}", plan.name);
                let header = &def[16..];
                assert_eq!(&header[..4], &[2, 0, 1, 2]);
                let model = nsbmd::parse(file).unwrap();
                for slot in 0..2 {
                    let clip = &header[offset(header, slot)?..];
                    let jnt = g3d::container_block(clip, b"JNT0").unwrap();
                    let track = &jnt[48..];
                    assert!(u16::from_le_bytes([track[4], track[5]]) > 1);
                    assert_eq!(u16::from_le_bytes([track[6], track[7]]) as usize, model.nodes.len());
                }
                count += 1;
            }
        }
        assert_eq!(count, 52);
        Ok(())
    }

    #[test]
    fn kanto_imports_keep_native_slots_and_resolve_attached_doors() -> Result<()> {
        let b = black();
        let mut buildings = Buildings::default();
        for id in 303..400 {
            buildings.ids.insert((229, 0, id, false, Shape::Native), id);
        }
        let mut imported = BTreeSet::new();
        for member in [
            29, 31, 33, 42, 87, 215, 216, 217, 219, 237, 238, 240, 241, 243, 245, 250, 251, 252, 253, 254, 255, 256, 257, 258, 276, 277,
            278, 280, 284, 292, 293, 294, 297, 299, 300, 301, 302, 303, 313, 314, 330, 1280,
        ] {
            let code = 0xc000 + member;
            let id = buildings.add_hgss(&b, code, hgss(code).unwrap())?;
            assert!(id < 303 && imported.insert(id));
        }
        let models = buildings.encode()?;
        let atlas_bytes = buildings.textures.encode()?;
        let atlas = set(&atlas_bytes)?;
        let mut slots = BTreeSet::new();
        for (slot, id, file) in props::model_files(&models) {
            assert!(slots.insert(id));
            let start = offset(&models, slot)?;
            let child = u16::from_le_bytes([models[start + 4], models[start + 5]]);
            assert!(child == u16::MAX || slots.contains(&child));
            for material in nsbmd::parse(file).unwrap().materials {
                if let Some(name) = material.texture {
                    assert!(atlas.textures.iter().any(|t| t.name == name), "{name}");
                }
            }
        }
        assert_eq!(slots.len(), buildings.entries.len());
        Ok(())
    }

    #[test]
    fn viridian_facades_share_doors_and_keep_their_textures() -> Result<()> {
        let b = black();
        let mut buildings = Buildings::default();
        for code in (49467..=49470).chain([49481]) {
            let data = hgss(code).unwrap();
            let id = buildings.add_hgss(&b, code, data)?;
            assert_eq!(buildings.add_hgss(&b, code, data)?, id);
        }
        let models = buildings.encode()?;
        let textures = buildings.textures.encode()?;
        let atlas = set(&textures)?;
        let mut doors = BTreeMap::new();
        for (slot, _, file) in props::model_files(&models) {
            let model = nsbmd::parse(file).unwrap();
            let start = offset(&models, slot)?;
            let child = u16::from_le_bytes([models[start + 4], models[start + 5]]);
            if child != u16::MAX {
                let (_, _, door) = props::model_files(&models).find(|r| r.1 == child).unwrap();
                doors.insert(model.name, nsbmd::parse(door).unwrap().name);
            }
            for material in model.materials {
                if let Some(name) = material.texture {
                    assert!(atlas.textures.iter().any(|t| t.name == name));
                }
            }
        }
        assert_eq!(buildings.entries.len(), 7);
        assert_eq!(doors["to_trainer"], "ko_door1");
        assert_eq!(doors["to_h01"], "ko_door1");
        assert_eq!(doors["to_h02"], "ko_door1");
        assert_eq!(doors["to_gym"], "gym_door");
        Ok(())
    }

    #[test]
    fn attached_doors_open_on_a_recess() -> Result<()> {
        let b = black();
        // Look north through the middle of each closed door, at three heights.
        let mut checked = 0;
        for member in [42, 215, 217, 219, 243, 245, 250, 251, 255, 256, 257, 258, 276, 280, 284, 292, 294, 297, 299, 300, 313, 314, 315, 317, 318, 1280] {
            let mut buildings = Buildings::default();
            let code = 0xc000 + member;
            let id = buildings.add_hgss(&b, code, hgss(code).unwrap())?;
            let models = buildings.encode()?;
            let (slot, _, file) = props::model_files(&models).find(|r| r.1 == id).unwrap();
            let def = &models[offset(&models, slot)?..];
            let word = |at: usize| i16::from_le_bytes([def[at], def[at + 1]]);
            let shift = [word(6), word(8), word(10)].map(f32::from);
            let (_, _, door) = props::model_files(&models).find(|r| r.1 == word(4) as u16).unwrap();
            let triangles = |file: &[u8], shift: [f32; 3]| {
                let m = nsbmd::parse(file).unwrap();
                m.draws.iter().filter(|d| m.materials[d.material].alpha == 31).flat_map(|d| {
                    m.shapes[d.shape].iter().map(|t| t.map(|v| {
                        let p = m.nodes[d.node].apply(v.pos.map(|c| c * m.pos_scale));
                        [p[0] + shift[0], p[1] + shift[1], p[2] + shift[2]]
                    }))
                }).collect::<Vec<_>>()
            };
            let leaf = triangles(door, shift);
            let span = |k: usize| leaf.iter().flatten().map(|p| p[k])
                .fold([f32::MAX, f32::MIN], |[a, b], v| [a.min(v), b.max(v)]);
            let ([x0, x1], [y0, y1], [z0, _]) = (span(0), span(1), span(2));
            let x = (x0 + x1) / 2. + 0.37;
            for part in [0.15, 0.3, 0.5] {
                let y = y0 + (y1 - y0) * part;
                let depth = triangles(file, [0.; 3]).iter().filter_map(|[a, b, c]| {
                    let area = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1]);
                    let l = ((b[1] - c[1]) * (x - c[0]) + (c[0] - b[0]) * (y - c[1])) / area;
                    let n = ((c[1] - a[1]) * (x - c[0]) + (a[0] - c[0]) * (y - c[1])) / area;
                    (area.abs() > 1e-5 && l >= 0. && n >= 0. && l + n <= 1.)
                        .then(|| l * a[2] + n * b[2] + (1. - l - n) * c[2])
                }).fold(f32::MIN, f32::max);
                assert!(z0 - depth > 5., "{member}: wall {depth} behind door {z0}");
            }
            checked += 1;
        }
        assert_eq!(checked, 26);
        Ok(())
    }

    #[test]
    fn doormat_keeps_its_edges_and_square_checks() {
        let triangles = nsbmd::decode_list(&doormat_list());
        let mut left = -19.;
        let mut checks = 0;
        for pair in triangles.chunks_exact(2) {
            let [a, b, c] = pair[0];
            let right = c.pos[0] * 4.;
            assert_eq!(a.pos.map(|x| x * 4.), [left, 2., -8.]);
            assert_eq!(b.pos.map(|x| x * 4.), [left, 2., 6.]);
            assert_eq!(pair[1][2].pos.map(|x| x * 4.), [right, 2., -8.]);
            assert!(right > left);
            if left == -19. || right == 19. {
                assert_eq!(a.uv[1] - c.uv[1], 5.);
            } else if a.uv[1] - c.uv[1] > 1. {
                let height = 14. * 5. / (b.uv[0] - a.uv[0]);
                assert!((right - left - height).abs() <= 1. / 16.);
                checks += 1;
            }
            left = right;
        }
        assert_eq!(left, 19.);
        assert_eq!(checks, 9);
    }

    #[test]
    fn sink_side_covers_the_cabinet_and_trim_facing_right() {
        let triangles = nsbmd::decode_list(&sink_right_side());
        assert_eq!(triangles.len(), 8);
        let mut area = 0.;
        for tri in triangles {
            let [a, b, c] = tri.map(|v| v.pos.map(|x| x * 4.));
            for [x, y, z] in [a, b, c] {
                assert_eq!(x, 16.);
                assert!((2.0..=14.0).contains(&y) && (-16.0..=8.0).contains(&z));
            }
            let twice = (b[1] - a[1]) * (c[2] - a[2]) - (c[1] - a[1]) * (b[2] - a[2]);
            assert!(twice > 0.);
            assert_ne!(tri[0].uv, tri[1].uv);
            area += twice / 2.;
        }
        assert_eq!(area, 24. * 12.);
    }

    #[test]
    fn blue_walk_cycle_keeps_all_twelve_poses_without_the_white_background() -> Result<()> {
        let png = include_bytes!("../../../../../maps/plans/rival-blue.png");
        let frames = walking_frames(png)?;
        let counts = [331, 328, 328, 345, 342, 342, 291, 308, 312, 291, 308, 312];
        assert_eq!(frames.len(), counts.len());
        for (i, png) in frames.iter().enumerate() {
            let frame = kenon_core::import::decode_png(png)?;
            assert_eq!((frame.width, frame.height), (32, 32));
            let opaque: Vec<_> = frame
                .pixels
                .chunks_exact(4)
                .enumerate()
                .filter(|(_, p)| p[3] != 0)
                .collect();
            assert_eq!(opaque.len(), counts[i]);
            assert_eq!(
                opaque.last().unwrap().0 / 32,
                if i % 3 == 0 { 30 } else { 31 }
            );
            assert!(opaque.iter().all(|(_, p)| p[..3] != [255; 3]));
        }
        Ok(())
    }

    #[test]
    fn custom_sprites_stay_out_of_native_and_engine_ranges() {
        for code in [0, 107, 185, 0x2009, 0x2fff, 0x3f00, 0x4000] {
            assert!(!added_sprite(code));
        }
        assert!(added_sprite(0x3100) && added_sprite(0x3eff));
    }

    #[test]
    fn trainer_walk_cycles_keep_the_twelve_poses_separate() -> Result<()> {
        for png in [
            include_bytes!("../../../../../maps/plans/brock-hgss.png").as_slice(),
            include_bytes!("../../../../../maps/plans/koga.png").as_slice(),
            include_bytes!("../../../../../maps/plans/misty.png").as_slice(),
            include_bytes!("../../../../../maps/plans/lt-surge.png").as_slice(),
            include_bytes!("../../../../../maps/plans/rocket-male.png").as_slice(),
            include_bytes!("../../../../../maps/plans/rocket-female.png").as_slice(),
            include_bytes!("../../../../../maps/plans/captain.png").as_slice(),
            include_bytes!("../../../../../maps/plans/bill.png").as_slice(),
        ] {
            check_trainer_poses(png, 25)?;
        }
        check_trainer_poses(include_bytes!("../../../../../maps/plans/gym-guide.png"), 24)?;
        check_trainer_poses(include_bytes!("../../../../../maps/plans/sabrina.png"), 24)?;
        check_trainer_poses(include_bytes!("../../../../../maps/plans/erika.png"), 24)?;
        check_trainer_poses(include_bytes!("../../../../../maps/plans/giovanni.png"), 25)?;
        Ok(())
    }

    fn check_trainer_poses(png: &[u8], min_height: usize) -> Result<()> {
        let frames = walking_frames(png)?;
        assert_eq!(frames.iter().collect::<BTreeSet<_>>().len(), 12);
        for (i, png) in frames.iter().enumerate() {
            let frame = kenon_core::import::decode_png(png)?;
            let visible: Vec<_> = frame
                .pixels
                .chunks_exact(4)
                .enumerate()
                .filter(|(_, p)| p[3] != 0)
                .collect();
            assert!(visible.iter().all(|(_, p)| p[..3] != [255; 3]));
            let bottom = visible.last().unwrap().0 / 32;
            assert_eq!(bottom, if i % 3 == 0 { 30 } else { 31 });
            assert!((min_height..=29).contains(&(bottom + 1 - visible[0].0 / 32)));
        }
        Ok(())
    }

    #[test]
    fn chen_sheet_keeps_the_front_pose_and_transparency() -> Result<()> {
        let png = include_bytes!("../../../../../maps/plans/prof-oak.png");
        let frames = walking_frames(png)?;
        assert_eq!(frames.len(), 12);
        let front = kenon_core::import::decode_png(&frames[3])?;
        let source = kenon_core::import::decode_png(png)?;
        assert_eq!((front.width, front.height), (32, 32));
        assert_eq!(front.pixels[3], 0);
        for y in 0..31 {
            for x in 0..32 {
                let src = (y * 2 * 256 + x * 2) * 4;
                let dst = ((y + 1) * 32 + x) * 4;
                assert_eq!(&front.pixels[dst..dst + 4], &source.pixels[src..src + 4]);
            }
        }
        Ok(())
    }

    #[test]
    fn animated_building_keeps_all_four_frames_and_palettes() -> Result<()> {
        // One BTP0 clip, one PAT0 dictionary entry, four pairs of names.
        let mut def = vec![0; 36 + 20 + 48 + 12 + 128];
        def[20..24].copy_from_slice(&20u32.to_le_bytes());
        def[24..36].fill(0xff);
        let clip = &mut def[36..];
        clip[..4].copy_from_slice(b"BTP0");
        clip[14] = 1;
        clip[16] = 20;
        let pat = &mut clip[20..];
        pat[..4].copy_from_slice(b"PAT0");
        pat[8..16].copy_from_slice(&[0, 1, 40, 0, 8, 0, 16, 0]);
        pat[24] = 4;
        pat[28] = 48;
        pat[48..60].copy_from_slice(b"M\0PT\x78\0\x04\x04\x0c\0\x4c\0");
        let [frames, palettes] = pattern_names(&def)?;
        assert_eq!(frames, [116, 132, 148, 164]);
        assert_eq!(palettes, [180, 196, 212, 228]);
        def.pop();
        assert!(pattern_names(&def).is_err());
        Ok(())
    }

    #[test]
    #[ignore = "requires locally extracted Black/White game data"]
    fn sleeping_snorlax_preserves_native_pokemon() -> Result<()> {
        let path = env::var_os("DATA")
            .map(PathBuf::from)
            .or_else(data_root::eidos_default)
            .unwrap();
        let b = Bridge::new(source::open(&path).1.unwrap());
        // The position among every sheet gives the member the generator writes.
        let folder = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut resources = Resources::default();
        resources.sprites(&b, &read_plans(&folder)?, &folder, false)?;
        let table = &resources.files.iter().find(|f| f.0 == 48).unwrap().2;
        let native = b.member(Member { arc: 48, index: 0 })?;
        for code in [123, 4240, 4450] {
            assert_eq!(sprite_record(table, code)?, sprite_record(&native, code)?);
        }
        let row = sprite_record(table, 0x3116)?;
        let member = u16::from_le_bytes([row[16], row[17]]) as usize;
        assert!(member >= b.base_archive(49)?.len());
        let bytes = &resources.files.iter().find(|f| (f.0, f.1) == (49, member)).unwrap().2;
        let wide = set(bytes)?;
        assert_eq!(wide.textures.len(), 6);
        for i in 0..6 {
            let frame = wide.decode(i).unwrap();
            assert_eq!((frame.width, frame.height), (64, 64));
            let xs: Vec<_> = (0..4096).filter(|p| frame.pixels[p * 4 + 3] != 0)
                .map(|p| p % 64).collect();
            let left = *xs.iter().min().unwrap();
            let right = *xs.iter().max().unwrap();
            // Centred, so that the mirrored side poses stay in place.
            assert!((60..=66).contains(&(left + right)), "pose {i}: {left}..{right}");
            if i < 4 {
                assert!(right - left + 1 >= 32);
            }
        }
        Ok(())
    }

    #[test]
    #[ignore = "requires locally extracted Black/White game data"]
    fn aircraft_keeps_the_wings_and_engines_without_the_suspension_arm() -> Result<()> {
        let path = env::var_os("DATA").map(PathBuf::from).or_else(data_root::eidos_default).unwrap();
        let b = Bridge::new(source::open(&path).1.unwrap());
        let (_, index, slot) = props::unpack_model(37671).unwrap();
        let data = b.member(Member { arc: 230, index })?;
        let (_, _, file) = props::model_files(&data).nth(slot).unwrap();
        let lists = nsbmd::model_lists(file).unwrap();
        let original = nsbmd::decode_list(&lists[0]);
        let wings = nsbmd::decode_list(&aircraft_wings(&lists[0])?);
        let expected: Vec<_> = original.iter().filter(|t| t.iter().all(|v| v.pos[1] < 2.35)).collect();
        assert_eq!(wings.len(), expected.len());
        for (tri, source) in wings.iter().zip(expected) {
            for (v, src) in tri.iter().zip(source) {
                assert_eq!((v.pos, v.uv, v.color), (src.pos, src.uv, src.color));
            }
        }
        Ok(())
    }

    #[test]
    #[ignore = "requires locally extracted Black/White game data"]
    fn imported_pixels_and_buildings_survive_native_compilation() -> Result<()> {
        let path = env::var_os("DATA")
            .map(PathBuf::from)
            .or_else(data_root::eidos_default)
            .unwrap();
        let b = Bridge::new(source::open(&path).1.unwrap());
        let mut buildings = Buildings::default();
        buildings.add(&b, 229, 0, 55, false, Shape::Native)?;
        let encoded = buildings.textures.encode()?;
        let pack = set(&encoded)?;
        for i in 1..=4 {
            assert!(pack.textures.iter().any(|t| t.name == format!("searock1.{i}")));
            assert!(pack.palettes.iter().any(|p| p.name == format!("searock1.{i}_pl")));
        }
        let mut plan = Plan::blank();
        let id = "km086_087";
        plan.rows[5][4] = Cell::Texture(id.into());
        // The pillar and the default rock have incompatible rock01 bindings.
        plan.props.push(Building {
            model: 33963,
            at: [6., 6.],
            bounds: [5, 5, 2, 2],
            rotation: None,
            elevation: 0.,
            passable: false,
            static_pose: false,
            mirrored_stair: false,
        });
        let plans = BTreeMap::from([(ZONE, plan)]);
        let resources = prepare(&b, &plans, &BTreeMap::new())?;
        let expected = maprender::imported_ground(&b, id).unwrap();
        let mut packs = 0;
        for (arc, _, bytes) in &resources.files {
            if *arc == 14 {
                let t = set(bytes)?;
                let slot = t.textures.iter().position(|t| t.name == id).unwrap();
                assert_eq!(t.decode(slot).unwrap().pixels, expected.pixels);
                packs += 1;
            } else if *arc == 229 {
                let local = resources.ids[&(ZONE, 33963, false, Shape::Native)];
                assert!(local < 400);
                let (_, _, file) = props::model_files(bytes).find(|r| r.1 == local).unwrap();
                assert_eq!(nsbmd::parse(file).unwrap().name, "d4pillar01");
            }
        }
        assert_eq!(packs, 1);
        Ok(())
    }
}
