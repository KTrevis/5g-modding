//! Small native decals scattered over plain ground: leaves, tufts, pebbles.
//! They never change the walk, and the same plan always gives the same meadow.
use super::*;
#[cfg(test)]
use std::collections::BTreeSet;

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Detail {
    pub texture: String,
    // Share of the open ground that starts this decal, before clearings.
    pub density: f32,
    // The ground that takes the decal, as the plan writes it. Grass by default.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub on: Option<Cell>,
}

impl Detail {
    pub fn lies_on(&self, cell: &Cell) -> bool {
        *cell == *self.on.as_ref().unwrap_or(&Cell::Auto(tile::Terrain::Grass))
    }
}

// Side in tiles, at the native 16 texels per tile.
fn side(info: &textures::Surface) -> usize {
    info.width / 16
}

pub fn validate(plan: &Plan, atlas: &Atlas) -> Result<()> {
    for d in &plan.details {
        let info = atlas
            .get(&d.texture)
            .ok_or_else(|| format!("Zone {} details: unknown texture {:?}", plan.zone, d.texture))?;
        if !info.transparent || info.width != info.height || !matches!(info.width, 16 | 32) {
            return Err(format!(
                "Zone {} details: {} must be a transparent 16 or 32 texel square",
                plan.zone, d.texture
            )
            .into());
        }
        if !(d.density > 0. && d.density <= 0.5) {
            return Err(format!("Zone {} details: density must be within 0..0.5", plan.zone).into());
        }
    }
    Ok(())
}

fn hash(zone: usize, layer: usize, x: usize, z: usize) -> f32 {
    let mut h = (zone * 73_856_093 ^ layer * 19_349_663 ^ x * 83_492_791 ^ z * 50_331_653) as u32;
    for _ in 0..2 {
        h = (h ^ (h >> 16)).wrapping_mul(0x45d9_f3b);
    }
    ((h ^ (h >> 16)) & 0xffff) as f32 / 65536.
}

/// Heading of the rock on this tile of the zone, in degrees. Decals never
/// reach this layer, so the two draws stay independent.
pub fn heading(zone: usize, x: usize, z: usize) -> f32 {
    hash(zone, 1000, x, z) * 360.
}

// Smooth noise over a six-tile lattice, so decals gather and leave clearings.
fn patch(zone: usize, layer: usize, x: usize, z: usize) -> f32 {
    let at = |i, j| hash(zone, layer + 100, x / 6 + i, z / 6 + j);
    let ease = |n: usize| {
        let t = (n % 6) as f32 / 6.;
        t * t * (3. - 2. * t)
    };
    let (u, v) = (ease(x), ease(z));
    let near = at(0, 0) + (at(1, 0) - at(0, 0)) * u;
    let far = at(0, 1) + (at(1, 1) - at(0, 1)) * u;
    near + (far - near) * v
}

/// The decals of one 32 × 32 block as (layer, x, z, side) in block tiles.
pub fn scatter(
    plan: &Plan,
    atlas: &Atlas,
    [left, top]: [usize; 2],
    open: impl Fn(&Detail, usize, usize) -> bool,
) -> Vec<(usize, usize, usize, usize)> {
    let mut used = [[false; 32]; 32];
    let mut out = Vec::new();
    for (layer, d) in plan.details.iter().enumerate() {
        let n = side(&atlas[&d.texture]);
        for z in 0..=32 - n {
            for x in 0..=32 - n {
                let (a, b) = (left + x, top + z);
                if hash(plan.zone, layer, a, b) >= d.density * 2. * patch(plan.zone, layer, a, b) {
                    continue;
                }
                let cells = || (0..n * n).map(|i| (x + i % n, z + i / n));
                if cells().any(|(x, z)| used[z][x] || !open(d, x, z)) {
                    continue;
                }
                for (x, z) in cells() {
                    used[z][x] = true;
                }
                out.push((layer, x, z, n));
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn surface(side: usize, alpha: u8) -> textures::Surface {
        textures::Surface::new(kenon_core::image::Rgba {
            width: side,
            height: side,
            pixels: [0, 0, 0, alpha].repeat(side * side),
        })
    }

    #[test]
    fn decals_are_stable_and_stay_on_open_ground() {
        let atlas = Atlas::from([
            ("leaves".to_string(), surface(32, 0)),
            ("tuft".to_string(), surface(16, 0)),
            ("solid".to_string(), surface(16, 255)),
        ]);
        let mut plan = Plan::blank();
        let detail = |texture: &str, density| Detail { texture: texture.into(), density, on: None };
        plan.details = vec![detail("leaves", 0.05), detail("tuft", 0.1)];
        validate(&plan, &atlas).unwrap();
        let open = |_: &Detail, x: usize, z: usize| x != 7 && z != 9;
        let placed = scatter(&plan, &atlas, [32, 0], open);
        assert_eq!(placed, scatter(&plan, &atlas, [32, 0], open));
        assert_ne!(placed, scatter(&plan, &atlas, [0, 32], open));
        let mut used = BTreeSet::new();
        for &(layer, x, z, side) in &placed {
            assert_eq!(side, 2 - layer);
            for i in 0..side * side {
                let (x, z) = (x + i % side, z + i / side);
                assert!(x < 32 && z < 32 && open(&plan.details[layer], x, z) && used.insert((x, z)));
            }
        }
        // About a tenth of a thousand cells, give or take the clearings.
        let tufts = placed.iter().filter(|d| d.0 == 1).count();
        assert!((40..160).contains(&tufts), "{tufts}");
        for bad in [detail("solid", 0.1), detail("missing", 0.1), detail("tuft", 0.), detail("tuft", 0.6)] {
            plan.details = vec![bad];
            assert!(validate(&plan, &atlas).is_err());
        }
    }
}
