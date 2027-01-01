//! Terrain and stations imported from HeartGold. The original ground models
//! keep their shape and height. The plan lists the walkable planes, so the
//! game's grid follows the same slopes. See `maps/hgss_land.py`.
use super::*;
use kenon_core::{g3d, nsbmd, station};

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Land {
    /// Texture set of the HeartGold area, a member of a/0/4/4.
    pub bank: usize,
    /// Ground models from a/0/6/5, one per chunk of the plan.
    pub models: Vec<usize>,
    /// A building, with the field settings of the other rooms.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub indoor: bool,
    /// Ground above or below height 0, in tiles.
    pub planes: Vec<Plane>,
    /// Flat rock where HeartGold repeats one filler block around the map.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub plates: Vec<Plate>,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Plate {
    /// Block that draws the plate, by position in the plan's chunks.
    pub block: usize,
    /// Tiles from the block's corner, up to 16 past its sides.
    pub bounds: [i32; 4],
    pub height: f32,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Plane {
    pub bounds: [usize; 4],
    /// Height of the plane, or of its lowest edge when it slopes.
    pub height: f32,
    /// Slopes rise one tile per tile toward this side.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub up: Option<relief::Side>,
}

/// Each bank has its own sector after the shared ones, so that importing a
/// place leaves the textures and models of the other maps alone.
const FIRST_SECTOR: usize = 286;
const BANKS: [usize; 8] = [10, 80, 96, 102, station::BANK, 13, 27, 49];

pub fn sector(bank: usize) -> Option<usize> {
    Some(FIRST_SECTOR + BANKS.iter().position(|&b| b == bank)?)
}

pub fn bank(index: usize) -> Option<&'static [u8]> {
    macro_rules! banks {
        ($($n:literal),+) => {
            match index {
                $($n => Some(rom_asset!(concat!(
                    "assets/models/hgss/mt-silver/", stringify!($n), ".nsbtx"
                )).as_slice())),+,
                _ => None,
            }
        };
    }
    if matches!(index, station::BANK | 13 | 27 | 49) { return nitro3d::bank(index); }
    banks!(10, 80, 96, 102)
}

fn model(index: usize) -> Option<&'static [u8]> {
    macro_rules! models {
        ($($n:literal),+) => {
            match index {
                $($n => Some(rom_asset!(concat!(
                    "assets/models/hgss/mt-silver/", stringify!($n), ".nsbmd"
                )).as_slice())),+,
                _ => None,
            }
        };
    }
    if matches!(index, station::PLATFORM | station::HALL | 234 | 313 | 393 | 394) { return nitro3d::land(index); }
    models!(
        123, 124, 125, 568, 569, 570, 571, 572, 573, 574, 575, 576, 577, 578, 579, 580, 581,
        582, 583, 584, 585, 586, 587, 588, 589, 590, 591, 592, 593
    )
}

pub fn validate(plan: &Plan) -> Result<()> {
    let Some(land) = &plan.hgss_land else {
        return Ok(());
    };
    let wrong = |what: String| Err(format!("Zone {}: {what}", plan.zone).into());
    if sector(land.bank).is_none() {
        return wrong(format!("HGSS bank {} has no sector", land.bank));
    }
    if land.models.len() != plan.chunks.len() || plan.chunks.contains(&0) {
        return wrong("each block needs its own HGSS ground model".into());
    }
    if let Some(id) = land.models.iter().find(|&&id| model(id).is_none()) {
        return wrong(format!("unknown HGSS ground model {id}"));
    }
    if land.models.iter().any(|id| {
        matches!(*id, station::PLATFORM | station::HALL) != (land.bank == station::BANK)
    }) {
        return wrong("station models need the station texture bank".into());
    }
    if land.models.iter().any(|&id| {
        matches!(id, 393 | 394) != (land.bank == 13) || (id == 234) != (land.bank == 27)
    }) {
        return wrong("Mt. Moon model and texture bank do not match".into());
    }
    if land.models.iter().any(|&id| (id == 313) != (land.bank == 49)) {
        return wrong("Vermilion Gym model and texture bank do not match".into());
    }
    if plan.room.is_some() || plan.relief.is_some() || plan.pokemon_center {
        return wrong("an HGSS ground already has its own relief".into());
    }
    let drawn = |c: &Cell| {
        !matches!(c, Cell::Auto(
            Grass | PathTile | TallGrass | CaveFloor | Snow | Climb | Water | Waterfall | Blocked
                | Ledge | WestLedge | EastLedge
        ))
    };
    if plan.rows.iter().flatten().any(drawn) {
        return wrong("an HGSS ground draws its own terrain".into());
    }
    for plate in &land.plates {
        let [x, z, w, d] = plate.bounds;
        if plate.block >= plan.chunks.len() || x < -16 || z < -16 || w <= 0 || d <= 0
            || x + w > 48 || z + d > 48 || !(0. ..=31.).contains(&plate.height)
        {
            return wrong(format!("invalid HGSS plate {:?}", plate.bounds));
        }
    }
    let mut seen = std::collections::BTreeSet::new();
    for plane in &land.planes {
        let [x, z, w, d] = plane.bounds;
        if w == 0 || d == 0 || x + w > plan.width() || z + d > plan.rows.len()
            || !relief::Relief::fits(plane.height, plane.up.map(|side| match side {
                relief::Side::North | relief::Side::South => d,
                _ => w,
            }))
        {
            return wrong(format!("invalid HGSS plane {:?}", plane.bounds));
        }
        for at in (z..z + d).flat_map(|b| (x..x + w).map(move |a| (a, b))) {
            if !seen.insert(at) {
                return wrong(format!("two HGSS planes at {at:?}"));
            }
        }
    }
    Ok(())
}

/// Black's plants and water, and the HeartGold materials they take over.
const PLANTS: [(&str, &str); 12] = [
    ("tree01", "ki02ax"),
    ("tree01_un", "ki02c"),
    ("egrass_ri", "ki02bx"),
    ("egrass_ro", "ki02dx"),
    ("egrass", "kusa_ec3"),
    ("egrass_u", "kusa_ec2"),
    ("egrass_v", "kusa_ec1"),
    ("flower01", "hana01.1"),
    ("fence_a", "saku01a"),
    ("pond_on", "sea_mizu1"),
    ("river", "sea_mizu1"),
    ("driver", "sea_mizu1"),
];
/// The meadow. HeartGold leaves it out under its trees.
const MEADOW: (&str, &str) = ("grass01", "grass01ax");
/// Average colours of both meadows. HeartGold's is turquoise.
const MEADOWS: [[f32; 3]; 2] = [[115., 222., 172.], [151., 228., 139.]];
/// Layers of the flat HeartGold plants and of its water that nothing replaces.
const FLAT: [&str; 7] = ["tree01_re", "flower02", "flower03", "pond_un", "pond_edge", "river_r", "driver_r"];
/// The caves. Their lakes name their material and their texture apart.
const CAVE: usize = 80;
const CAVE_WATER: [&str; 2] = ["river", "driver"];
/// The upper mountainside and the summit lie under snow.
const SNOW: usize = 96;
/// The flat rocks under the snow, by material and texture. Black's grey rock
/// covers solid ones instead. Its sheet and its place there.
const STONES: [&str; 2] = ["etcs_a", "etc_a"];
const STONE: (Member, usize) = (Member { arc: 14, index: 222 }, 20);
/// Black's winter sheet of Icirrus City, with snow on its trees and grass.
const WINTER: Member = Member { arc: 14, index: 45 };
/// Black's blocks that hold the look of these materials.
const LOOKS: [usize; 2] = [3, 50];

/// The name a material, its texture and its palette have in common.
fn key(name: &str) -> &str {
    let name = name.strip_suffix("_pl").unwrap_or(name);
    name.strip_suffix("gs").unwrap_or(name)
}

fn plant(land: &Land, name: &str) -> Option<String> {
    if key(name) == MEADOW.0 {
        return green(land).then(|| MEADOW.1.to_string());
    }
    if land.bank == SNOW && STONES.contains(&key(name)) {
        return Some(mesh::SEA_ROCK.into());
    }
    let (old, black) = PLANTS.iter().find(|(old, _)| *old == key(name))?;
    // The models list the materials of every kind of ground, drawn or not.
    if (land.bank == CAVE) != CAVE_WATER.contains(old) {
        return None;
    }
    // The round trees carry the snow. Both kinds share their shadow.
    Some(if land.bank == SNOW && *black != "ki02c" { black.replacen("ki02", "ki03", 1) } else { black.to_string() })
}

/// Grounds with a meadow around their paths. The others are caves or snow.
fn green(land: &Land) -> bool {
    matches!(land.bank, 10 | 102)
}

/// HeartGold's grass in the green of Black's. The blends into a path or a
/// cliff only take a part of it.
fn meadow([r, g, b]: [u8; 3]) -> [u8; 3] {
    let old = [r, g, b].map(f32::from);
    let share = if g >= b { ((old[1] - old[0]) / 60.).clamp(0., 1.) } else { 0. };
    [0, 1, 2].map(|i| {
        let gain = MEADOWS[1][i] / MEADOWS[0][i];
        (old[i] * (1. + (gain - 1.) * share)).round().min(255.) as u8
    })
}

/// Whether a triangle lies over a point of the ground.
fn over(corners: [[f32; 3]; 3], [x, z]: [f32; 2]) -> bool {
    let sides = [0, 1, 2].map(|i| {
        let ([ax, _, az], [bx, _, bz]) = (corners[i], corners[(i + 1) % 3]);
        (bx - ax) * (z - az) - (bz - az) * (x - ax)
    });
    sides.iter().all(|s| *s >= 0.) || sides.iter().all(|s| *s <= 0.)
}

/// Where the ground model stands its plants, read from its own polygons.
fn plants(model: &nsbmd::Model) -> mesh::Plants {
    let mut out = mesh::Plants::default();
    let mut grass: BTreeMap<(i32, i32), (f32, f32)> = BTreeMap::new();
    let mut flowers = std::collections::BTreeSet::new();
    let mut water = BTreeMap::new();
    let at = |pos: [f32; 3]| {
        let [x, y, z] = pos.map(|p| p * model.pos_scale / 16.);
        [x + 16., y, z + 16.]
    };
    for draw in &model.draws {
        let name = model.materials[draw.material].name.as_str();
        // HeartGold draws these layers as quads along the grid.
        for quad in model.shapes[draw.shape].chunks(2) {
            let points = quad.iter().flatten().map(|v| at(v.pos));
            let (mut low, mut high) = ([f32::MAX; 3], [f32::MIN; 3]);
            for p in points {
                for i in 0..3 {
                    low[i] = low[i].min(p[i]);
                    high[i] = high[i].max(p[i]);
                }
            }
            let tiles = |i: usize| low[i].floor() as i32..high[i].ceil() as i32;
            match name {
                // One shadow under each tree, two tiles wide.
                "tree01_un" => {
                    for x in tiles(0).step_by(2) {
                        out.trees.extend(tiles(2).step_by(2).map(|z| [x as f32, low[1], z as f32]));
                    }
                }
                "egrass" => {
                    for (x, z) in tiles(0).flat_map(|x| tiles(2).map(move |z| (x, z))) {
                        let part = |at: i32, i: usize| high[i].min(at as f32 + 1.) - low[i].max(at as f32);
                        let cell = grass.entry((z, x)).or_insert((0., 0.));
                        cell.0 += part(x, 0) * part(z, 2);
                        cell.1 = ((low[1] - 0.125) * 2.).round() / 2.;
                    }
                }
                "flower01" | "flower02" | "flower03" => {
                    flowers.extend(tiles(0).flat_map(|x| tiles(2).map(move |z| (x, low[1].floor() as i32, z))));
                }
                "etcs_a" => out.rocks.push([low[0].round(), (low[1] - 0.146).round(), high[2].floor()]),
                "fence_a" => {
                    // Two rows of posts meet at the corner of the garden.
                    let (west, south) = (14.25, 7.625);
                    let line = if high[0] - low[0] < 1. {
                        ([west, low[2]], [west, south])
                    } else {
                        ([west, south], [high[0], south])
                    };
                    out.fences.push((line.0, line.1, low[1].floor()));
                }
                // The surface and its dark rim share the tiles of the pond.
                "pond_on" | "pond_edge" | "river" | "river_r" => {
                    for t in quad.iter().map(|t| t.each_ref().map(|v| at(v.pos))) {
                        for (x, z) in tiles(0).flat_map(|x| tiles(2).map(move |z| (x, z))) {
                            let inside = (0..32).contains(&x) && (0..32).contains(&z);
                            if inside && over(t, [x as f32 + 0.5, z as f32 + 0.5]) {
                                // An upper lake can run on above a lower one. The
                                // overlap with the next block sinks a little.
                                let level = (t[0][1] * 2.).round() as i32;
                                let y = water.entry((x, z, level)).or_insert(t[0][1]);
                                *y = y.max(t[0][1]);
                            }
                        }
                    }
                }
                _ => {}
            }
        }
    }
    out.water = water.into_iter().map(|((x, z, _), y)| [x as f32, y, z as f32]).collect();
    for ((z, x), (_, y)) in grass.into_iter().filter(|(_, (area, _))| *area > 0.5) {
        match out.grass.last_mut() {
            Some((_, end, row, level)) if (*end, *row, *level) == (x, z, y) => *end += 1,
            _ => out.grass.push((x, x + 1, z, y)),
        }
    }
    out.flowers = flowers.into_iter().map(|(x, y, z)| [x as f32, y as f32, z as f32]).collect();
    out
}

/// Swap HeartGold's flat plants for Black's, on the same tiles.
fn dress(b: &Bridge, land: &Land, source: &[u8], corner: [usize; 2]) -> Result<Vec<u8>> {
    let model = nsbmd::parse(source).ok_or("Invalid HGSS ground model")?;
    let mut lists = nsbmd::model_lists(source).ok_or("Missing HGSS geometry")?;
    let mut stand = plants(&model);
    if land.bank != SNOW {
        stand.rocks.clear();
    }
    let mut fresh = stand.lists(corner, land.bank == SNOW, model.pos_scale);
    for draw in &model.draws {
        let name = &model.materials[draw.material].name;
        if key(name) == MEADOW.0 {
            lists[draw.shape].extend(fresh.remove(MEADOW.1).unwrap_or_default());
        } else if let Some(black) = plant(land, name) {
            lists[draw.shape] = fresh.remove(&black).unwrap_or_else(|| vec![0; 4]);
        } else if FLAT.contains(&name.as_str()) {
            lists[draw.shape] = vec![0; 4];
        }
    }
    if let Some(name) = fresh.keys().next() {
        return Err(format!("No HGSS material left for {name}").into());
    }
    let mut body = nsbmd::replace_map_lists(source, &lists).ok_or("Cannot plant the HGSS ground")?;
    let looks = LOOKS.iter().map(|&index| {
        let raw = b.member(Member { arc: 8, index })?;
        let bmd = raw.get(20..).ok_or("Incomplete template block")?.to_vec();
        let model = nsbmd::parse(&bmd).ok_or("Cannot read a template block")?;
        Ok((bmd, model))
    }).collect::<Result<Vec<_>>>()?;
    for (i, material) in model.materials.iter().enumerate() {
        // The rocks keep their plain material.
        let Some(black) = plant(land, &material.name).filter(|black| black != mesh::SEA_ROCK) else { continue };
        let (bmd, j) = looks.iter().find_map(|(bmd, model)| {
            let j = model.materials.iter().position(|m| m.texture.as_ref() == Some(&black))?;
            Some((bmd, j))
        }).ok_or_else(|| format!("No look for {black}"))?;
        nsbmd::copy_map_material(&mut body, i, bmd, j).ok_or("Cannot copy a plant's look")?;
    }
    let [images, palettes] = nsbmd::binding_ranges(&body).ok_or("Missing HGSS bindings")?;
    let names = nsbmd::material_range(&body).ok_or("Missing HGSS materials")?;
    for (range, suffix) in [(images, ""), (palettes, "_pl"), (names, "")] {
        btx::rebind(&mut body[range], |name| {
            Ok(plant(land, name).map_or_else(|| name.to_string(), |black| black + suffix))
        })?;
    }
    Ok(body)
}

/// The original ground model with Black's plants, closed by black below and
/// around the caves.
pub fn block(b: &Bridge, land: &Land, index: usize, columns: usize) -> Result<Vec<u8>> {
    let source = model(land.models[index]).ok_or("Unknown HGSS ground model")?;
    if land.bank == 13 { return Ok(source.to_vec()); }
    if land.bank == 27 { return station::gift_shop(source); }
    if land.bank == 49 { return station::gym(source); }
    if land.bank == station::BANK {
        if land.models[index] == station::PLATFORM {
            return station::platform(source, nitro3d::boarding_scene().ok_or("Missing train")?);
        }
        return station::hall(source);
    }
    let source = &dress(b, land, source, [index % columns * 32, index / columns * 32])?;
    let model = nsbmd::parse(source).ok_or("Invalid HGSS ground model")?;
    let mut lists = nsbmd::model_lists(source).ok_or("Missing HGSS geometry")?;
    let plates: Vec<_> = land.plates.iter().filter(|p| p.block == index)
        .map(|p| (p.bounds.map(|v| v as f32), p.height)).collect();
    if !plates.is_empty() {
        let rock = model.draws.iter()
            .find(|d| model.materials[d.material].texture.as_deref() == Some("cliff01gs"))
            .ok_or("No rock to extend on this HGSS ground")?;
        lists[rock.shape].extend(mesh::plates(&plates));
    }
    // HGSS clears caves to black. Black would show its sky instead.
    if land.bank == CAVE {
        // The black faces share a ground's texture, so it must have no hole.
        let bytes = bank(land.bank).ok_or("Missing HGSS bank")?;
        let sheet = g3d::Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("Missing BTX0")?)
            .ok_or("Invalid HGSS bank")?;
        let solid = |name: &String| {
            let i = sheet.textures.iter().position(|t| t.name == *name)?;
            Some(sheet.decode(i)?.pixels.chunks_exact(4).all(|p| p[3] == 255))
        };
        let shape = model
            .draws
            .iter()
            .find(|d| {
                let m = &model.materials[d.material];
                m.alpha == 31 && m.texture.as_ref().and_then(solid) == Some(true)
            })
            .ok_or("No opaque HGSS ground")?
            .shape;
        lists[shape].extend(mesh::black_floor(
            -4.,
            12.,
            [index % columns == 0, index < columns, index % columns == columns - 1],
        ));
    }
    nsbmd::replace_map_lists(source, &lists).ok_or_else(|| "Cannot close the HGSS cave".into())
}

/// Fill a texture pack with one HeartGold bank and Black's plants.
pub fn textures(b: &Bridge, pack: &mut btx::Pack, land: &Land) -> Result<()> {
    let bytes = bank(land.bank).ok_or("Missing HGSS bank")?;
    let sheet = g3d::Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("Missing BTX0")?)
        .ok_or("Invalid HGSS bank")?;
    let replaced = |name: &str| plant(land, name).is_some() || FLAT.contains(&key(name));
    if sheet.textures.iter().any(|t| replaced(&t.name)) {
        let native = if land.bank == SNOW { b.member(WINTER)? } else { maprender::ground_textures(b, 2, 0)? };
        let black = g3d::Tex0::parse(g3d::container_block(&native, b"TEX0").ok_or("Missing BTX0")?)
            .ok_or("Invalid ground sheet")?;
        for t in sheet.textures.iter() {
            let Some(name) = plant(land, &t.name) else { continue };
            if name == mesh::SEA_ROCK {
                let native = b.member(STONE.0)?;
                let rock = g3d::Tex0::parse(g3d::container_block(&native, b"TEX0").ok_or("Missing BTX0")?)
                    .ok_or("Invalid rock sheet")?;
                pack.texture(&rock, STONE.1, &name)?;
                pack.palette(&rock, rock.palette_index(STONE.1).ok_or("Missing rock palette")?, &format!("{name}_pl"))?;
                continue;
            }
            let i = black.textures.iter().position(|t| t.name == name).ok_or_else(|| format!("No {name} in Black"))?;
            let j = black.palette_index(i).ok_or("Missing plant palette")?;
            pack.texture(&black, i, &name)?;
            pack.palette(&black, j, &format!("{name}_pl"))?;
        }
    }
    for (i, t) in sheet.textures.iter().enumerate().filter(|(_, t)| !replaced(&t.name)) {
        pack.texture(&sheet, i, &t.name)?;
    }
    for (i, p) in sheet.palettes.iter().enumerate().filter(|(_, p)| !replaced(&p.name)) {
        pack.palette(&sheet, i, &p.name)?;
    }
    // Models name their palettes. The previews expect one per texture instead.
    for t in sheet.textures.iter().filter(|t| !replaced(&t.name)) {
        let expected = format!("{}_pl", t.name);
        let source = match t.name.as_str() {
            "allpeakgs" | "allpeak_pgs" => "apeak",
            "sea_on" => "sea_f02_pl",
            name => name.strip_suffix("gs").unwrap_or(name),
        };
        let find = |name: &str| sheet.palettes.iter().position(|p| p.name == name);
        if let (None, Some(i)) = (find(&expected), find(source)) {
            pack.palette(&sheet, i, &expected)?;
        }
    }
    if green(land) {
        let native = |name: &str| name == MEADOW.1 || PLANTS.iter().any(|(_, black)| *black == name);
        pack.tint(|name| !native(name.strip_suffix("_pl").unwrap_or(name)), meadow);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn station_draws_the_train_and_canopy_without_the_cutscene_actors() {
        let scene = nitro3d::boarding_scene().unwrap();
        let data = station::platform(model(station::PLATFORM).unwrap(), scene).unwrap();
        let map = nsbmd::parse(&data).unwrap();
        let mut nose = f32::MAX;
        let mut roof = false;
        for draw in &map.draws {
            assert_eq!(draw.node, 0);
            let name = map.materials[draw.material].texture.as_deref().unwrap_or("");
            assert!(!matches!(name, "hero.1" | "kage" | "lb_light_c"));
            if name == "lb_body_a" {
                for vertex in map.shapes[draw.shape].iter().flatten() {
                    nose = nose.min(16. + vertex.pos[0] * map.pos_scale / 16.);
                }
            }
            roof |= name == "home_wall_f" && !map.shapes[draw.shape].is_empty();
        }
        assert!(roof && (17.0..18.0).contains(&nose), "roof={roof}, nose={nose}");
    }

    #[test]
    fn imported_grounds_reject_overlaps_and_unknown_assets() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plan = read_plans(&root).unwrap().remove(&977).unwrap();
        validate(&plan).unwrap();
        let land = |plan: &mut Plan| plan.hgss_land.take().unwrap();
        let mut original = land(&mut plan);
        let [x, z, ..] = original.planes[0].bounds;
        original.planes.push(Plane { bounds: [x, z, 1, 1], height: 1., up: None });
        plan.hgss_land = Some(original);
        assert!(validate(&plan).unwrap_err().to_string().contains("two HGSS planes"));
        let mut original = land(&mut plan);
        original.planes.pop();
        original.models[0] = 1;
        plan.hgss_land = Some(original);
        assert!(validate(&plan).unwrap_err().to_string().contains("unknown HGSS ground"));
        let mut original = land(&mut plan);
        original.models[0] = 313;
        plan.hgss_land = Some(original);
        assert!(validate(&plan).unwrap_err().to_string().contains("Vermilion Gym"));
        let mut original = land(&mut plan);
        original.models[0] = 590;
        original.bank = 1;
        plan.hgss_land = Some(original);
        assert!(validate(&plan).unwrap_err().to_string().contains("no sector"));
    }

    /// Each tile where the plan has tall grass or water shows Black's.
    #[test]
    fn swapped_plants_stand_on_the_tiles_of_the_plan() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let plans = read_plans(&root).unwrap();
        for (zone, ponds) in [(968, true), (969, true), (970, true), (971, false), (972, false)] {
            let plan = &plans[&zone];
            let land = plan.hgss_land.as_ref().unwrap();
            let columns = plan.width() / 32;
            let (mut grass, mut water) = (std::collections::BTreeSet::new(), std::collections::BTreeSet::new());
            for (index, &id) in land.models.iter().enumerate() {
                let found = plants(&nsbmd::parse(model(id).unwrap()).unwrap());
                let (x0, z0) = ((index % columns * 32) as i32, (index / columns * 32) as i32);
                for (x, end, z, _) in found.grass {
                    grass.extend((x..end).map(|x| (x0 + x, z0 + z)));
                }
                water.extend(found.water.iter().map(|&[x, _, z]| (x0 + x as i32, z0 + z as i32)));
            }
            let wanted = |terrain: tile::Terrain| plan.rows.iter().enumerate().flat_map(|(z, row)| {
                row.iter().enumerate().filter(|(_, c)| c.terrain() == terrain)
                    .map(move |(x, _)| (x as i32, z as i32)).collect::<Vec<_>>()
            }).collect::<std::collections::BTreeSet<_>>();
            assert_eq!(wanted(TallGrass).difference(&grass).collect::<Vec<_>>(), Vec::<&(i32, i32)>::new(), "{zone} grass");
            if ponds {
                assert_eq!(wanted(Water).difference(&water).collect::<Vec<_>>(), Vec::<&(i32, i32)>::new(), "{zone} water");
            }
        }
    }
}
