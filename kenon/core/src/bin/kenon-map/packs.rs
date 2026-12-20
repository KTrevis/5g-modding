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
        Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("BTX0 absent")?)
            .ok_or("TEX0 invalide")?,
    )
}
fn ground(b: &Bridge, season: usize, ids: &BTreeSet<&str>) -> Result<Vec<u8>> {
    let base = maprender::ground_textures(b, 2, season)?;
    let template = set(&base)?;
    let mut pack = Pack::default();
    for (i, t) in template.textures.iter().enumerate() {
        pack.texture(&template, i, &t.name)?;
    }
    for (i, p) in template.palettes.iter().enumerate() {
        pack.palette(&template, i, &p.name)?;
    }
    for &id in ids {
        if btx::is_generated(id) {
            pack.generated(id)?;
            continue;
        }
        let (index, slot) = maprender::ground_slot(id).ok_or("Identifiant de texture incorrect")?;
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
            .ok_or("Table de modèles tronquée")?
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

#[derive(Default)]
struct Buildings {
    entries: Vec<(Vec<u8>, Vec<u8>)>,
    ids: BTreeMap<(u16, usize, u16, bool, bool), u16>,
    textures: Pack,
}
impl Buildings {
    fn add(
        &mut self,
        b: &Bridge,
        arc: u16,
        index: usize,
        local: u16,
        static_pose: bool,
        narrow: bool,
    ) -> Result<u16> {
        if let Some(id) = self.ids.get(&(arc, index, local, static_pose, narrow)) {
            return Ok(*id);
        }
        let data = b.member(Member { arc, index })?;
        let (slot, _, file) = props::model_files(&data)
            .find(|r| r.1 == local)
            .ok_or_else(|| format!("Modèle {local} absent du lot {arc}/{index}"))?;
        let mut def = data
            .get(offset(&data, slot)?..offset(&data, slot + 1)?)
            .filter(|x| x.len() >= 16)
            .ok_or("Définition de modèle tronquée")?
            .to_vec();
        // Keep base IDs intact. Imported models and their doors get unused local IDs.
        let id = if arc == 229 && index == 0 && !static_pose {
            local
        } else {
            (304..400)
                .find(|x| !self.ids.values().any(|v| v == x))
                .ok_or("Trop de modèles importés dans cette matrice")?
        };
        self.ids
            .insert((arc, index, local, static_pose, narrow), id);
        def[..2].copy_from_slice(&id.to_le_bytes());
        let child = u16::from_le_bytes([def[4], def[5]]);
        if child != 0xffff {
            let other = self.add(b, arc, index, child, false, false)?;
            def[4..6].copy_from_slice(&other.to_le_bytes());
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
        if (arc, index, slot) == (230, 0, 1) {
            file = nsbmd::replace_map_lists(&file, &[doormat_list()])
                .ok_or("Impossible de réencoder le paillasson")?;
        }
        if (arc, index, slot) == (230, 0, 12) {
            // Shape 0 uses idr_sink01. Shape 1 is the floor shadow.
            file = nsbmd::extend_shape(&file, 0, &sink_right_side())
                .ok_or("Impossible de fermer le côté droit du lavabo")?;
        }
        // The frontal flight shares the source model but spans two lanes.
        if narrow {
            nsbmd::halve_depth(&mut file).ok_or("Profondeur d’escalier invalide")?;
        }
        let [textures, palettes] =
            nsbmd::binding_ranges(&file).ok_or("Liaisons de modèle illisibles")?;
        let mut aliases = BTreeMap::new();
        btx::rebind(&mut file[textures], |name| {
            let Some(i) = src.textures.iter().position(|t| t.name == name) else {
                return Ok(name.to_string());
            };
            let alias = if self.textures.conflict(&src, i)? {
                let key = format!("kp{arc}_{index}_{i}");
                aliases.insert(format!("{name}_pl"), format!("{key}_pl"));
                key
            } else {
                name.to_string()
            };
            self.textures.texture(&src, i, &alias)?;
            Ok(alias)
        })?;
        btx::rebind(&mut file[palettes], |name| {
            let alias = aliases.get(name).map_or(name, String::as_str);
            if let Some(i) = src.palettes.iter().position(|p| p.name == name) {
                self.textures.palette(&src, i, alias)?;
            }
            Ok(alias.to_string())
        })?;
        self.entries.push((def, file));
        Ok(id)
    }
    fn encode(&self) -> Result<Vec<u8>> {
        let n = self.entries.len();
        if n > 127 {
            return Err("Plus de 127 modèles et sous-modèles dans la matrice".into());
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
#[derive(Default)]
pub struct Resources {
    pub areas: BTreeMap<usize, u16>,
    pub ids: BTreeMap<(usize, u16, bool, bool), u16>,
    files: Vec<(u16, usize, Vec<u8>)>,
    records: Vec<u8>,
}
impl Resources {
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
        // Group interiors with the same flooring so a new building style
        // does not renumber the models used in existing houses.
        let key = match &plan.room {
            // Four-block interiors use the field loader and their own matrix.
            Some(room) if plan.chunks.len() < 4 => (0, room.floor.as_str()),
            _ => (layouts.get(&zone).map_or(zone, |l| l.matrix), ""),
        };
        groups.entry(key).or_default().push(plan);
    }
    let headers = b.member(Member { arc: 12, index: 0 })?;
    res.records = b.source().read("a/0/1/3")?;
    if res.records.len() != 2820 {
        return Err("Table de secteurs Noir/Blanc incompatible".into());
    }
    // Check both the seasonal terrain indices and the independently addressed
    // building archive. Non-seasonal zones can point to the same building slot.
    let mut terrain = BTreeSet::new();
    let mut buildings = BTreeSet::new();
    for h in headers.chunks_exact(48) {
        let area = u16::from_le_bytes([h[2], h[3]]) as usize;
        let n = if (2..210).contains(&area) { 4 } else { 1 };
        for a in area..area + n {
            let r = res
                .records
                .get(a * 10..a * 10 + 10)
                .ok_or("Secteur de zone hors limites")?;
            terrain.insert(u16::from_le_bytes([r[2], r[3]]) as usize);
            if r[6] != 0 {
                buildings.insert(if area >= 210 {
                    area - 210
                } else {
                    area.saturating_sub(2) / 4
                });
            }
        }
    }
    let free: Vec<_> = [94usize, 130, 138]
        .into_iter()
        .filter(|&x| {
            !buildings.contains(&((x - 2) / 4)) && (x..x + 4).all(|i| !terrain.contains(&i))
        })
        .collect();
    // Never split a seamless matrix. Additional independent matrices can
    // share a seasonal pack without consuming another native area record.
    let mut pools: BTreeMap<usize, Vec<&Plan>> = BTreeMap::new();
    let mut next = 0;
    for group in groups.into_values() {
        let custom = group.iter().any(|p| {
            p.props
                .iter()
                .any(|m| m.static_pose || props::unpack_model(m.model).is_some())
                || p.textures()
                    .any(|s| btx::is_generated(s) || maprender::ground_slot(s).is_some())
        });
        if !custom {
            continue;
        }
        let area = *free.get(next).ok_or("Aucun secteur saisonnier libre")?;
        pools.entry(area).or_default().extend(group);
        next = (next + 1) % free.len();
    }
    for (&area, group) in &pools {
        let ids: BTreeSet<_> = group
            .iter()
            .flat_map(|p| p.textures())
            .filter(|id| btx::is_generated(*id) || maprender::ground_slot(id).is_some())
            .collect();
        let models: BTreeSet<_> = group
            .iter()
            .flat_map(|p| {
                p.props
                    .iter()
                    .map(|p| (p.model, p.static_pose, p.side_stair()))
            })
            .collect();
        let member = (area - 2) / 4;
        for plan in group {
            res.areas.insert(plan.zone, area as u16);
        }
        for season in 0..4 {
            let i = area + season;
            let src = (2 + season) * 10;
            res.records.copy_within(src..src + 10, i * 10);
            res.records[i * 10 + 2..i * 10 + 4].copy_from_slice(&(i as u16).to_le_bytes());
            res.files.push((14, i, ground(b, season, &ids)?));
        }
        let mut buildings = Buildings::default();
        // The field uses entry 21 as its default for this placement table.
        for (code, static_pose, narrow) in std::iter::once((21, false, false)).chain(models) {
            let (arc, index, local) = if let Some((inner, index, slot)) = props::unpack_model(code)
            {
                let arc = if inner { 229 } else { 230 };
                let data = b.member(Member { arc, index })?;
                let (_, local, _) = props::model_files(&data)
                    .find(|r| r.0 == slot)
                    .ok_or("Modèle absent")?;
                (arc, index, local)
            } else {
                (229, 0, code)
            };
            let id = buildings.add(b, arc, index, local, static_pose, narrow)?;
            for p in group {
                res.ids.insert((p.zone, code, static_pose, narrow), id);
            }
        }
        res.files.push((229, member, buildings.encode()?));
        res.files.push((176, member, buildings.textures.encode()?));
    }
    Ok(res)
}

// ChrisX698's Blue sheet has twelve walking poses in the top-left corner.
// Ignore the battle portraits and credit line. White is the background key.
fn blue_frames(sheet: &kenon_core::image::Rgba) -> Vec<Vec<u8>> {
    let mut frames = Vec::new();
    for row in [1, 0, 3, 2] {
        // back, front, left, right
        for col in 0..3 {
            let mut frame = kenon_core::image::Rgba::new(32, 32);
            let mut pixels = Vec::new();
            for y in row * 34..row * 34 + 34 {
                for x in col * 24..col * 24 + 24 {
                    let i = (y * sheet.width + x) * 4;
                    let pixel = &sheet.pixels[i..i + 4];
                    if pixel[..3] != [255; 3] && pixel[3] != 0 {
                        pixels.push((x, y, pixel));
                    }
                }
            }
            // The source cells have uneven margins. Anchor each pose at the feet.
            let left = pixels.iter().map(|p| p.0).min().unwrap_or(0);
            let right = pixels.iter().map(|p| p.0).max().unwrap_or(0);
            let bottom = pixels.last().map_or(0, |p| p.1);
            let baseline = if col == 0 { 30 } else { 31 };
            for (x, y, pixel) in pixels {
                let dx = x + 16 - (left + right + 1) / 2;
                let Some(dy) = (y + baseline).checked_sub(bottom) else {
                    continue;
                };
                let dest = (dy * 32 + dx) * 4;
                frame.pixels[dest..dest + 4].copy_from_slice(pixel);
            }
            frames.push(maprender::encode_png_fast(&frame));
        }
    }
    frames
}

// Field sheets have four rows (front, left, right, back) of four 2x cells.
// The 12-frame walking model expects back, front, left, right, with a
// standing pose and two steps per direction. The third pose repeats idle.
fn walking_frames(png: &[u8]) -> Result<Vec<Vec<u8>>> {
    let sheet = kenon_core::import::decode_png(png)?;
    if (sheet.width, sheet.height) == (191, 254) {
        return Ok(blue_frames(&sheet));
    }
    if (sheet.width, sheet.height) != (256, 256) {
        return Err(
            "Planche attendue en 256 × 256 pixels ou au format Blue de 191 × 254 pixels".into(),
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

impl Resources {
    pub fn sprites(
        &mut self,
        b: &Bridge,
        plans: &BTreeMap<usize, Plan>,
        folder: &Path,
    ) -> Result<()> {
        let mut sheets = BTreeMap::new();
        for npc in plans.values().flat_map(|p| &p.npcs) {
            let Some(name) = npc.sheet.as_deref() else {
                continue;
            };
            let path = Path::new(name);
            if path.file_name() != Some(path.as_os_str())
                || path.extension().is_none_or(|s| s != "png")
            {
                return Err(format!("Planche invalide : {name}").into());
            }
            if sheets
                .insert(npc.sprite, name)
                .is_some_and(|old| old != name)
            {
                return Err(format!("Deux planches pour le personnage {}", npc.sprite).into());
            }
        }
        if sheets.is_empty() {
            return Ok(());
        }
        // Only codes 0..=222 address their own row directly in Black/White.
        // Leave every existing billboard and its texture untouched.
        let mut table = b.member(Member { arc: 48, index: 0 })?;
        let first = b.base_archive(49)?.len();
        const STRIDE: usize = 28;
        let start = 4 + 180 * STRIDE;
        let template = table
            .get(start..start + STRIDE)
            .ok_or("Personnage modèle absent")?
            .to_vec();
        let texture = b.member(Member {
            arc: 49,
            index: u16::from_le_bytes([template[16], template[17]]) as usize,
        })?;
        for (i, (code, name)) in sheets.into_iter().enumerate() {
            let at = 4 + code as usize * STRIDE;
            let record = table
                .get_mut(at..at + STRIDE)
                .ok_or("Code de personnage absent")?;
            if code >= 0xdf || record[..2] != code.to_le_bytes() || record[2] != 0 {
                return Err(format!("Code de personnage indisponible : {code}").into());
            }
            let frames = walking_frames(&fs::read(folder.join(name))?)?;
            let bytes = kenon_core::characters::build_texture(&texture, &frames)?;
            let index = first + i;
            record[2..].copy_from_slice(&template[2..]);
            record[16..18].copy_from_slice(&u16::try_from(index)?.to_le_bytes());
            self.files.push((49, index, bytes));
        }
        self.files.push((48, 0, table));
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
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
    fn chen_sheet_keeps_the_front_pose_and_transparency() -> Result<()> {
        let png = include_bytes!("../../../../../maps/plans/prof-chen.png");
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
    #[ignore = "requires locally extracted Black/White game data"]
    fn imported_pixels_and_buildings_survive_native_compilation() -> Result<()> {
        let path = env::var_os("DATA")
            .map(PathBuf::from)
            .or_else(data_root::eidos_default)
            .unwrap();
        let b = Bridge::new(source::open(&path).1.unwrap());
        let mut plan = Plan::blank();
        let id = "km086_087";
        plan.rows[5][4] = Cell::Texture(id.into());
        // The pillar and the default rock have incompatible rock01 bindings.
        plan.props.push(Building {
            model: 33963,
            at: [6., 6.],
            bounds: [5, 5, 2, 2],
            rotation: 0.,
            elevation: 0.,
            passable: false,
            static_pose: false,
        });
        let plans = BTreeMap::from([(ZONE, plan)]);
        let resources = prepare(&b, &plans, &BTreeMap::new())?;
        let expected = maprender::imported_ground(&b, id).unwrap();
        let mut seasons = 0;
        for (arc, _, bytes) in &resources.files {
            if *arc == 14 {
                let t = set(bytes)?;
                let slot = t.textures.iter().position(|t| t.name == id).unwrap();
                assert_eq!(t.decode(slot).unwrap().pixels, expected.pixels);
                seasons += 1;
            } else if *arc == 229 {
                let local = resources.ids[&(ZONE, 33963, false, false)];
                assert!(local < 400);
                let (_, _, file) = props::model_files(bytes).find(|r| r.1 == local).unwrap();
                assert_eq!(nsbmd::parse(file).unwrap().name, "d4pillar01");
            }
        }
        assert_eq!(seasons, 4);
        Ok(())
    }
}
