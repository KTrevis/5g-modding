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
#[derive(Default)]
struct Buildings {
    entries: Vec<(Vec<u8>, Vec<u8>)>,
    ids: BTreeMap<(u16, usize, u16), u16>,
    textures: Pack,
}
impl Buildings {
    fn add(&mut self, b: &Bridge, arc: u16, index: usize, local: u16) -> Result<u16> {
        if let Some(id) = self.ids.get(&(arc, index, local)) {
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
        let id = if arc == 229 && index == 0 {
            local
        } else {
            (304..400)
                .find(|x| !self.ids.values().any(|v| v == x))
                .ok_or("Trop de modèles importés dans cette matrice")?
        };
        self.ids.insert((arc, index, local), id);
        def[..2].copy_from_slice(&id.to_le_bytes());
        let child = u16::from_le_bytes([def[4], def[5]]);
        if child != 0xffff {
            let other = self.add(b, arc, index, child)?;
            def[4..6].copy_from_slice(&other.to_le_bytes());
        }
        let tex = b.member(Member {
            arc: if arc == 229 { 176 } else { 177 },
            index,
        })?;
        let src = set(&tex)?;
        let mut file = file.to_vec();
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
    pub ids: BTreeMap<(usize, u16), u16>,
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
    let mut groups: BTreeMap<usize, Vec<&Plan>> = BTreeMap::new();
    for (&zone, plan) in plans {
        groups
            .entry(layouts.get(&zone).map_or(zone, |l| l.matrix))
            .or_default()
            .push(plan);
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
                .any(|m| props::unpack_model(m.model).is_some())
                || p.rows
                    .iter()
                    .chain(&p.north_approach)
                    .flatten()
                    .filter_map(Cell::texture)
                    .any(|s| maprender::ground_slot(s).is_some())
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
            .flat_map(|p| p.rows.iter().chain(&p.north_approach).flatten())
            .filter_map(Cell::texture)
            .filter(|id| maprender::ground_slot(id).is_some())
            .collect();
        let models: BTreeSet<_> = group
            .iter()
            .flat_map(|p| p.props.iter().map(|p| p.model))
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
        for code in std::iter::once(21).chain(models) {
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
            let id = buildings.add(b, arc, index, local)?;
            for p in group {
                res.ids.insert((p.zone, code), id);
            }
        }
        res.files.push((229, member, buildings.encode()?));
        res.files.push((176, member, buildings.textures.encode()?));
    }
    Ok(res)
}

#[cfg(test)]
mod tests {
    use super::*;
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
                let local = resources.ids[&(ZONE, 33963)];
                assert!(local < 400);
                let (_, _, file) = props::model_files(bytes).find(|r| r.1 == local).unwrap();
                assert_eq!(nsbmd::parse(file).unwrap().name, "d4pillar01");
            }
        }
        assert_eq!(seasons, 4);
        Ok(())
    }
}
