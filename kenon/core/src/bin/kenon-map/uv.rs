//! Texel density of compiled land blocks. The field draws 16 texels per tile.
//! A face much coarser than that, or much coarser along one axis, looks stretched.
use super::*;
use kenon_core::nsbmd;
use std::collections::BTreeSet;

/// A face is distorted when its coarse axis falls below this density,
pub const MIN_DENSITY: f32 = 7.5;
/// or when one axis packs this many times more texels than the other.
pub const MAX_RATIO: f32 = 2.6;
/// Smaller faces (nail heads, trims, bevels) cannot show a pattern.
const MIN_AREA: f32 = 0.05;

pub struct Sample {
    pub uv: [[f32; 2]; 3],
    /// Direction in the texture of the coarse axis.
    pub coarse: [f32; 2],
    pub texture: String,
    pub at: [f32; 3],
    pub area: f32,
    /// Texels per tile along the coarse and fine axes.
    pub density: [f32; 2],
}

impl Sample {
    pub fn distorted(&self) -> bool {
        let [low, high] = self.density;
        self.area >= MIN_AREA && (low < MIN_DENSITY || high > low * MAX_RATIO)
    }
}

/// Singular values of the map from the face plane (tiles) to texels, area,
/// and the coarse direction in the texture.
pub fn density(p: [[f32; 3]; 3], uv: [[f32; 2]; 3]) -> Option<([f32; 2], f32, [f32; 2])> {
    let sub = |a: [f32; 3], b: [f32; 3]| [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
    let dot = |a: [f32; 3], b: [f32; 3]| a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    let (e, f) = (sub(p[1], p[0]), sub(p[2], p[0]));
    let len = dot(e, e).sqrt();
    if len < 1e-4 {
        return None;
    }
    let x = dot(e, f) / len;
    let y = (dot(f, f) - x * x).max(0.).sqrt();
    let area = len * y / 2.;
    if area < 1e-4 {
        return None;
    }
    let row = |k: usize| {
        let (a, b) = (uv[1][k] - uv[0][k], uv[2][k] - uv[0][k]);
        [a / len, (b - a * x / len) / y]
    };
    let (u, v) = (row(0), row(1));
    let sum = u[0] * u[0] + u[1] * u[1] + v[0] * v[0] + v[1] * v[1];
    let det = (u[0] * v[1] - u[1] * v[0]).abs();
    let root = (sum * sum - 4. * det * det).max(0.).sqrt();
    let (uu, vv, mixed) = (
        u[0] * u[0] + u[1] * u[1],
        v[0] * v[0] + v[1] * v[1],
        u[0] * v[0] + u[1] * v[1],
    );
    let angle = 0.5 * (2. * mixed).atan2(uu - vv);
    Some((
        [
            ((sum - root) / 2.).max(0.).sqrt(),
            ((sum + root) / 2.).sqrt(),
        ],
        area,
        [-angle.sin(), angle.cos()],
    ))
}

pub fn samples(block: &[u8]) -> Option<Vec<Sample>> {
    let at = u32::from_le_bytes(block.get(4..8)?.try_into().ok()?) as usize;
    let model = nsbmd::parse(block.get(at..)?)?;
    let scale = model.pos_scale / 16.;
    let mut out = Vec::new();
    for draw in &model.draws {
        let Some(texture) = &model.materials[draw.material].texture else {
            continue;
        };
        for tri in &model.shapes[draw.shape] {
            let p = [0, 1, 2].map(|i| tri[i].pos.map(|v| v * scale));
            let uv = [0, 1, 2].map(|i| tri[i].uv);
            let Some((density, area, coarse)) = density(p, uv) else {
                continue;
            };
            let at = [0, 1, 2].map(|k| (p[0][k] + p[1][k] + p[2][k]) / 3.);
            out.push(Sample {
                uv,
                coarse,
                texture: texture.clone(),
                at: [at[0] + 16., at[1], at[2] + 16.],
                area,
                density,
            });
        }
    }
    Some(out)
}

fn surface(b: &Bridge, id: &str) -> Option<textures::Surface> {
    if btx::is_generated(id) {
        return btx::preview(id).ok().map(textures::Surface::new);
    }
    nitro3d::preview(id).or_else(|| maprender::imported_ground(b, id)).map(textures::Surface::new)
}

/// Every compiled block of a project. Fails on a distorted face.
/// HeartGold shells keep their own meshes, whose textures the compiler
/// does not know: they are the original geometry, not ours.
pub fn audit(b: &Bridge, folder: &Path, all: bool) -> Result<()> {
    // Bound existing atlas crops and decorated surfaces by block and material.
    // Never exempt an entire texture. New blocks have no allowance.
    let limits: BTreeMap<String, BTreeMap<String, f32>> =
        serde_json::from_str(include_str!("../../../../../maps/tests/uv-baseline.json"))?;
    let mut files = Vec::new();
    for entry in fs::read_dir(folder)? {
        let path = entry?.path();
        let name = path.file_name().unwrap().to_string_lossy().into_owned();
        files.push((name, path));
    }
    let mut atlas = textures::load(b)?;
    let mut found = BTreeMap::<(String, String), (f32, Sample)>::new();
    let mut spread = BTreeMap::<String, BTreeMap<String, f32>>::new();
    let mut blocks = 0;
    let mut unknown = BTreeSet::new();
    for (name, path) in files {
        let bytes = fs::read(path)?;
        let samples = samples(&bytes).ok_or_else(|| format!("Unreadable block {name}"))?;
        blocks += 1;
        for s in samples {
            if !s.distorted() || unknown.contains(&s.texture) {
                continue;
            }
            if !atlas.contains_key(&s.texture) {
                match surface(b, &s.texture) {
                    Some(image) => {
                        atlas.insert(s.texture.clone(), image);
                    }
                    None => {
                        unknown.insert(s.texture);
                        continue;
                    }
                }
            }
            if !visible(&atlas[&s.texture], &s) {
                continue;
            }
            if all {
                // Area by rounded densities, to tell a style from a lone sliver.
                let key = s.density.map(|d| format!("{:.0}", d)).join("x");
                *spread
                    .entry(s.texture.clone())
                    .or_default()
                    .entry(key)
                    .or_default() += s.area;
            }
            let entry = found.entry((name.clone(), s.texture.clone()));
            let ratio = |s: &Sample| s.density[1] / s.density[0].max(0.01);
            match entry {
                std::collections::btree_map::Entry::Vacant(v) => {
                    v.insert((s.area, s));
                }
                std::collections::btree_map::Entry::Occupied(mut o) => {
                    o.get_mut().0 += s.area;
                    if ratio(&s) > ratio(&o.get().1) {
                        o.get_mut().1 = s;
                    }
                }
            }
        }
    }
    if !all {
        found.retain(|(block, id), (area, _)| {
            let allowed = limits
                .get(id)
                .and_then(|m| m.get(block))
                .copied()
                .unwrap_or(0.);
            *area > allowed + 0.001
        });
    }
    for ((block, texture), (area, w)) in &found {
        println!(
            "{}",
            serde_json::json!({"block": block, "texture": texture, "distorted": area,
                "density": w.density, "at": w.at})
        );
    }
    for (texture, areas) in &spread {
        println!("{}", serde_json::json!({"spread": texture, "areas": areas}));
    }
    println!(
        "{}",
        serde_json::json!({"blocks": blocks, "faults": found.len(), "imported": unknown})
    );
    if blocks == 0 {
        return Err("No land blocks".into());
    }
    if all || found.is_empty() {
        Ok(())
    } else {
        Err(format!("{} stretched surfaces", found.len()).into())
    }
}

/// Does the picture change along the coarse axis? A plain colour, or bands
/// running along that axis, look the same at any density.
pub fn visible(image: &textures::Surface, sample: &Sample) -> bool {
    let (w, h) = (image.width as i32, image.height as i32);
    let texel = |[u, v]: [f32; 2]| {
        let (x, y) = (
            (u.floor() as i32).rem_euclid(w),
            (v.floor() as i32).rem_euclid(h),
        );
        let at = ((y * w + x) * 4) as usize;
        let p = &image.pixels()[at..at + 4];
        [p[0], p[1], p[2], p[3]].map(i32::from)
    };
    let [a, b, c] = sample.uv;
    let [du, dv] = sample.coarse;
    // Inset the samples: a vertex may sit exactly on the next texel.
    let mut changed = 0;
    let mut total = 0;
    const N: i32 = 12;
    for i in 0..N {
        for j in 0..N - i {
            let (s, t) = ((i as f32 + 0.3) / N as f32, (j as f32 + 0.3) / N as f32);
            let at = [0, 1].map(|k| a[k] + (b[k] - a[k]) * s + (c[k] - a[k]) * t);
            let (p, q) = (texel(at), texel([at[0] + du, at[1] + dv]));
            total += 1;
            if p.iter().zip(q).any(|(a, b)| (a - b).abs() > 12) {
                changed += 1;
            }
        }
    }
    changed * 20 > total
}

#[test]
fn detects_old_board_scale_independent_of_orientation() {
    for p in [
        [[0., 0., 0.], [2., 0., 0.], [2., 0., 0.5]],
        [[0., 0., 0.], [0., 0., 2.], [0.5, 0., 2.]],
    ] {
        let (old, _, _) = density(p, [[11., 16.], [32., 16.], [32., 0.]]).unwrap();
        assert!(old[1] > old[0] * MAX_RATIO);
        let (fixed, _, _) = density(p, [[0., 8.], [32., 8.], [32., 0.]]).unwrap();
        assert_eq!(fixed, [16., 16.]);
    }
}

#[test]
fn published_decks_and_steps_keep_their_scale() {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../mods/kanto/a/0/0/8");
    let mut seen = BTreeSet::new();
    for file in fs::read_dir(dir).unwrap() {
        let path = file.unwrap().path();
        let data = fs::read(&path).unwrap();
        for s in samples(&data).unwrap() {
            if matches!(
                s.texture.as_str(),
                "hashi01a" | mesh::STEP | mesh::STAIR_STONE
            ) {
                assert!(
                    !s.distorted(),
                    "{} at {:?}: {:?}",
                    path.display(),
                    s.at,
                    s.density
                );
                seen.insert(s.texture);
            }
        }
    }
    assert_eq!(seen.len(), 3);
}
