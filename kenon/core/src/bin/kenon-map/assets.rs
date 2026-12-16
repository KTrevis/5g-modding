//! Offline catalogue. Keep provenance separate from the deduplicated visual index.
use super::*;
use kenon_core::{g3d, image::Rgba, nsbmd, world};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};

#[derive(Serialize)]
struct Entry {
    id: Value,
    name: String,
    category: &'static str,
    size: Value,
    sources: Vec<Value>,
    #[serde(skip)]
    image: Rgba,
}
#[derive(Default)]
struct Library {
    entries: Vec<Entry>,
    hashes: BTreeMap<[u8; 32], usize>,
}
fn pixels(img: &Rgba) -> [u8; 32] {
    Sha256::new()
        .chain_update(img.width.to_le_bytes())
        .chain_update(img.height.to_le_bytes())
        .chain_update(&img.pixels)
        .finalize()
        .into()
}
impl Library {
    fn insert(
        &mut self,
        hash: [u8; 32],
        source: Value,
        build: impl FnOnce() -> Result<Entry>,
    ) -> Result<()> {
        let i = *self.hashes.entry(hash).or_insert(self.entries.len());
        if i == self.entries.len() {
            self.entries.push(build()?);
        }
        self.entries[i].sources.push(source);
        Ok(())
    }
    fn write(&self, dir: &Path) -> Result<()> {
        fs::create_dir(dir)?;
        let mut sheets: BTreeMap<&str, Vec<_>> = BTreeMap::new();
        for (i, e) in self.entries.iter().enumerate() {
            sheets.entry(e.category).or_default().push((i, &e.image));
            save(
                &dir.join(format!("{i}.png")),
                &maprender::encode_png_fast(&e.image),
            )?;
        }
        for (category, entries) in sheets {
            for (p, page) in entries.chunks(100).enumerate() {
                save(
                    &dir.join(format!("{category}-{}.png", p + 1)),
                    &maprender::encode_png_fast(&textures::contact_sheet(page)),
                )?;
            }
        }
        save(&dir.join("index.json"), &serde_json::to_vec(&self.entries)?)?;
        println!(
            "{} · {} références · {} uniques",
            dir.display(),
            self.entries.iter().map(|e| e.sources.len()).sum::<usize>(),
            self.entries.len()
        );
        Ok(())
    }
}

fn category(name: &str) -> &'static str {
    let n = name.to_ascii_lowercase();
    for (group, words) in [
        (
            "eau",
            &[
                "mizu", "kawa", "sea_", "water", "ike0", "taki", "shore", "nami",
            ][..],
        ),
        (
            "vegetation",
            &[
                "grass", "hana", "ki0", "kusa", "mori", "plant", "tree", "leaf",
            ],
        ),
        (
            "sols",
            &[
                "michi", "road", "yuka", "floor", "sand", "jimen", "saba", "tile",
            ],
        ),
        ("relief", &["gake", "iwa", "dansa", "yama", "rock", "stone"]),
        (
            "structures",
            &[
                "door", "wall", "kabe", "kaidan", "hashi", "bridge", "saku", "fence", "stair",
            ],
        ),
    ] {
        if words.iter().any(|w| n.contains(w)) {
            return group;
        }
    }
    "autres"
}

fn ground(b: &Bridge) -> Result<Library> {
    let mut lib = Library::default();
    for index in 0..b.base_archive(14)?.len() {
        let data = b.member(Member { arc: 14, index })?;
        let blocks = g3d::find_tex0(&data);
        let [block] = blocks.as_slice() else {
            return Err(format!("Lot de terrain {index} incompatible").into());
        };
        let set = g3d::Tex0::parse(block).ok_or("TEX0 terrain invalide")?;
        for (slot, t) in set.textures.iter().enumerate() {
            let id = format!("km{index:03}_{slot:03}");
            let image = set
                .decode(slot)
                .ok_or_else(|| format!("Texture illisible {id}"))?;
            lib.insert(
                pixels(&image),
                json!({"pack":format!("g{index}"),"id":id,"name":t.name}),
                || {
                    Ok(Entry {
                        id: json!(id),
                        name: t.name.clone(),
                        category: category(&t.name),
                        size: json!([t.width, t.height]),
                        sources: vec![],
                        image,
                    })
                },
            )?;
        }
    }
    Ok(lib)
}

fn models(b: &Bridge) -> Result<Library> {
    let mut lib = Library::default();
    for (arc, tex, bank_229) in [(230, 177, false), (229, 176, true)] {
        for index in 0..b.base_archive(arc)?.len() {
            let data = b.member(Member { arc, index })?;
            let textures = b.member(Member { arc: tex, index })?;
            let mut hashes = BTreeMap::new();
            for block in g3d::find_tex0(&textures) {
                let set = g3d::Tex0::parse(block).ok_or("TEX0 modèle invalide")?;
                for (i, t) in set.textures.iter().enumerate() {
                    if let Some(img) = set.decode(i) {
                        hashes.insert(t.name.clone(), pixels(&img));
                    }
                }
            }
            let mut count = 0;
            for (slot, local, file) in props::model_files(&data) {
                count += 1;
                let id =
                    props::pack_model(bank_229, index, slot).ok_or("Lot de modèles trop grand")?;
                let model = nsbmd::parse(file).ok_or_else(|| format!("Modèle illisible {id}"))?;
                // Equal geometry may have different skins across sets.
                let mut key = Sha256::new().chain_update(file);
                for name in model.materials.iter().filter_map(|m| m.texture.as_ref()) {
                    key.update(hashes.get(name).unwrap_or(&[0; 32]));
                }
                lib.insert(
                    key.finalize().into(),
                    json!({"pack":format!("{arc}-{index}"),"id":id,"local":local}),
                    || {
                        let info = maprender::prop_info(b, TEMPLATE, id)?;
                        let image = maprender::render_prop(b, TEMPLATE, id, 160)?;
                        let category = if !bank_229 {
                            "interieurs"
                        } else if info.width.max(info.depth) >= 4. {
                            "grands"
                        } else {
                            "decors"
                        };
                        Ok(Entry {
                            id: json!(id),
                            name: model.name,
                            category,
                            size: json!([info.width, info.depth, info.height]),
                            sources: vec![],
                            image,
                        })
                    },
                )?;
            }
            if count != data.get(2).copied().unwrap_or(0) as usize / 2 {
                return Err(format!("Table de modèles incomplète {arc}/{index}").into());
            }
        }
    }
    Ok(lib)
}

// A zone can use four different terrain packs and a single building pack.
fn zones(b: &Bridge) -> Result<Vec<Value>> {
    let headers = b.member(Member { arc: 12, index: 0 })?;
    let areas = b.source().read("a/0/1/3")?;
    let mut out = vec![];
    for z in world::zones(b)?.iter() {
        let Some(h) = headers.get(z.id * 48..z.id * 48 + 48) else {
            continue;
        };
        let a = u16::from_le_bytes([h[2], h[3]]) as usize;
        let seasonal = (2..210).contains(&a);
        let mut packs = vec![];
        for season in 0..if seasonal { 4 } else { 1 } {
            let Some(r) = areas.get((a + season) * 10..(a + season) * 10 + 10) else {
                continue;
            };
            packs.push(format!("g{}", u16::from_le_bytes([r[2], r[3]])));
            if season == 0 {
                let arc = if r[6] != 0 { 229 } else { 230 };
                let index = if a >= 210 {
                    a - 210
                } else {
                    a.saturating_sub(2) / 4
                };
                let index = if index < b.base_archive(arc)?.len() {
                    index
                } else {
                    0
                };
                packs.push(format!("{arc}-{index}"));
            }
        }
        if !packs.is_empty() {
            out.push(json!({"zone":z.id,"name":z.place,"packs":packs}));
        }
    }
    Ok(out)
}

pub fn export(b: &Bridge, dir: &Path) -> Result<()> {
    fs::create_dir(dir)?;
    let zones = zones(b)?;
    let textures = ground(b)?;
    let models = models(b)?;
    textures.write(&dir.join("textures"))?;
    models.write(&dir.join("models"))?;
    save(&dir.join("zones.json"), &serde_json::to_vec_pretty(&zones)?)?;
    let data = json!({"zones":zones,"textures":textures.entries,"models":models.entries});
    let html =
        include_str!("assets.html").replace("/*DATA*/", &data.to_string().replace('<', "\\u003c"));
    save(&dir.join("index.html"), html.as_bytes())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn catalogue_ids_do_not_overlap_local_models() {
        for archive in [true, false] {
            for member in 0..64 {
                for slot in 0..128 {
                    let id = props::pack_model(archive, member, slot).unwrap();
                    assert!(id >= 400);
                    assert_eq!(props::unpack_model(id), Some((archive, member, slot)));
                }
            }
        }
        assert_eq!(props::unpack_model(153), None);
        assert_eq!(props::pack_model(false, 64, 0), None);
        assert_eq!(maprender::ground_slot("km086_087"), Some((86, 87)));
        assert_eq!(maprender::ground_slot("km0_12"), None);
    }
}
