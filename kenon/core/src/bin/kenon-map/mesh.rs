//! Compile a 32 × 32 Black or White map block from terrain and room geometry.
//! Positions are in tiles, UVs in texels. The source model has one identity node.
mod arcade;
mod block;
mod bridges;
mod cliffs;
mod decor;
mod encoding;
mod interiors;
mod league;
mod margins;
mod outdoors;
mod paving;
mod pool;
mod rocks;
mod shore;
mod structures;
mod surfaces;
#[cfg(test)]
mod tests;
mod tomb;
mod vegetation;

pub use block::block;
pub use vegetation::TreeKind;
use encoding::{display_list, encode_faces, encode_terrain};
use outdoors::outdoor_geometry;
#[cfg(test)]
use outdoors::geometry;
use super::tile::Terrain;
use super::*;
use kenon_core::{
    champion::{self, half_words, keep_shape as filter_room_shape, vtx16, Point},
    nsbmd,
};
pub use champion::LAND as CHAMPION;

// Black desk_book01 and desk_book02, shared with the desks in block 506.
pub const BOOKS: [&str; 2] = ["km213_024", "km213_025"];
pub const GATE_FRAME: [&str; 3] = ["km229_045", "km229_053", "km231_047"];
// Clearance for the top of the player sprite on the northernmost tile.
pub const WALL_INSET: f32 = 0.625;
pub const BACKDROP: &str = "km090_068";
/// Black's daylight falling into a cave, clear at the top and white at the bottom.
pub const DAYLIGHT: &str = "km219_047";
/// Wood around the cabin doors of Black's Royal Unova, maq_rm02.
pub const DOOR_FRAME: &str = kenon_core::champion::DOOR_FRAME;
// Its faces in map 593: tiles along the wall from the door's tile, height,
// tiles into the room, then texture position. Black shades them at 19/31.
// Black smears one column over the edges. They follow the wood grain here.
// Left, right and top of the hole behind a leaf, in tiles from the door's tile.
const CABIN_OPENING: [f32; 3] = [-0.125, 1.125, 1.75];
// Height of the frame's posts around a doorway in the near wall.
const NOTCH_POST: f32 = 0.375;
// The part of its tile a doorway in the near wall shows.
const NOTCH_DEPTH: f32 = 0.5;
const HOUSE_OPENING: [f32; 3] = [-0.03125, 1.03125, 1.59375];
#[rustfmt::skip]
const DOOR_FRAME_FACES: [[[f32; 5]; 4]; 16] = [
    [[1.5, 2.25, 0.1875, 23.3125, 31.], [1.5, 2.25, 0., 20.3125, 31.], [0.5, 2.25, 0., 20.3125, 15.], [0.5, 2.25, 0.1875, 23.3125, 15.]],
    [[0.5, 2.25, 0.1875, 23.3125, 15.], [0.5, 2.25, 0., 20.3125, 15.], [-0.5, 2.25, 0., 20.3125, 31.], [-0.5, 2.25, 0.1875, 23.3125, 31.]],
    [[1.125, 1.75, 0.1875, 31.6875, 25.], [1.5, 2.25, 0.1875, 23.6875, 31.], [0.5, 2.25, 0.1875, 23.6875, 15.], [0.5, 1.75, 0.1875, 31.6875, 15.]],
    [[0.5, 1.75, 0.1875, 31.6875, 15.], [0.5, 2.25, 0.1875, 23.6875, 15.], [-0.5, 2.25, 0.1875, 23.6875, 31.], [-0.125, 1.75, 0.1875, 31.6875, 25.]],
    [[-0.5, 2.25, 0.1875, 18.125, 1.5], [-0.5, 2.25, 0., 21.125, 1.5], [-0.5, 1.75, 0., 21.125, 3.125], [-0.5, 1.75, 0.1875, 18.125, 3.125]],
    [[-0.5, 1.75, 0.1875, 18.125, 3.125], [-0.5, 1.75, 0., 21.125, 3.125], [-0.5, 0., 0., 21.125, 31.125], [-0.5, 0., 0.1875, 18.125, 31.125]],
    [[1.5, 2.25, 0., 21.125, 1.5], [1.5, 2.25, 0.1875, 18.125, 1.5], [1.5, 1.75, 0.1875, 18.125, 3.125], [1.5, 1.75, 0., 21.125, 3.125]],
    [[1.5, 1.75, 0., 21.125, 3.125], [1.5, 1.75, 0.1875, 18.125, 3.125], [1.5, 0., 0.1875, 18.125, 31.125], [1.5, 0., 0., 21.125, 31.125]],
    [[-0.125, 0., 0., 20.5, 31.125], [-0.125, 1.75, -0.125, 22.5, 3.125], [-0.125, 1.75, 0.1875, 17.5, 3.125], [-0.125, 0., 0.1875, 17.5, 31.125]],
    [[1.125, 1.75, -0.125, 22.5, 3.125], [1.125, 0., 0., 20.5, 31.125], [1.125, 0., 0.1875, 17.5, 31.125], [1.125, 1.75, 0.1875, 17.5, 3.125]],
    [[1.5, 0., 0.1875, 16.5625, 31.125], [1.5, 1.75, 0.1875, 16.5625, 3.125], [1.125, 1.75, 0.1875, 22.5625, 3.125], [1.125, 0., 0.1875, 22.5625, 31.125]],
    [[-0.5, 1.75, 0.1875, 16.5625, 3.125], [-0.5, 0., 0.1875, 16.5625, 31.125], [-0.125, 0., 0.1875, 22.5625, 31.125], [-0.125, 1.75, 0.1875, 22.5625, 3.125]],
    [[1.125, 1.75, -0.125, 22.5, 3.125], [1.125, 0., -0.125, 22.5, 31.125], [1.125, 0., 0., 20.5, 31.125], [1.125, 0., 0., 20.5, 31.125]],
    [[1.5, 1.75, 0.1875, 31.6875, 31.], [1.5, 2.25, 0.1875, 23.6875, 31.], [1.125, 1.75, 0.1875, 31.6875, 25.], [1.125, 1.75, 0.1875, 31.6875, 25.]],
    [[-0.125, 1.75, 0.1875, 31.6875, 25.], [-0.5, 2.25, 0.1875, 23.6875, 31.], [-0.5, 1.75, 0.1875, 31.6875, 31.], [-0.5, 1.75, 0.1875, 31.6875, 31.]],
    [[-0.125, 0., -0.125, 22.5, 31.125], [-0.125, 1.75, -0.125, 22.5, 3.125], [-0.125, 0., 0., 20.5, 31.125], [-0.125, 0., 0., 20.5, 31.125]],
];
pub const DECK_PLANKS: &str = "km223_048";
pub const CABIN_WALL: &str = "km217_043";
pub const CABIN_ROOF: &str = "km006_072";
pub const SEA_ROCK: &str = "km222_020";
pub const ROCK: &str = "km001_018";
pub const CAVE_FLOOR: &str = "km001_017";
pub const ROCK_FACE: &str = "km001_015";
pub const LADDER: &str = "km229_033";
pub const CLIFF_TOP: &str = "km058_075";
pub const CLIFF_FACE: &str = "km058_076";
// Reuse the HGSS paving on the copings to fit the water blocks’ material budget.
pub const LEAGUE_MATERIALS: [&str; 5] = [
    "km250_037",
    "km219_040",
    "km214_040",
    "km215_041",
    "hg_pave",
];
pub const GATE_MATERIALS: [&str; 4] = ["km244_043", "km258_071", "km244_045", "km215_041"];
pub const PLATEAU_TOP: &str = "km000_010";
pub const PLATEAU_ROCK: &str = "km000_003";
pub const PIT_WALL: &str = "km221_024"; // Chargestone Cave, d6_udan1
pub const CAVE_SWITCH: &str = "km230_014"; // Castelia City, c03_switch2.1
pub const STEP: &str = "km162_091"; // Black out42_step01
pub const STAIR_STONE: &str = "km000_018";
const LEDGE_HEIGHT: f32 = 0.3125;
const LEDGE_SLOPES: [(&str, f32, f32, f32); 2] =
    [("gake1_1", -0.375, 8., 0.), ("sea_gake01", 0.3125, 3., 16.)];
// WB's 0x56 mirrors sprites below swimmers. Clear bit 6 and keep Surf.
pub const SURF_FLAGS: u16 = 0x16;
const WATER_LEVEL: f32 = -0.375;
// Material and endpoints (distance offshore, height, texture row).
type BankStrip = (&'static str, (f32, f32, f32), (f32, f32, f32));
const BEACH_PROFILE: [BankStrip; 2] = [
    (btx::CAVE_SAND, (0., 0., 0.), (0.25, -0.3125, 9.75)),
    ("sea_gake02", (0.25, -0.3125, 6.), (0.375, WATER_LEVEL, 9.)),
];

// Memory the field reserves for one land block file. A larger file overwrites
// its neighbours and crashes the game when the zone loads.
const BLOCK_BYTES: usize = 110_600;

pub type Face = ([Point; 4], [[f32; 2]; 4]);

struct DoorLeaf {
    face: Face,
    center: [i32; 2],
    // ±1 slides along X, ±2 along Z.
    direction: i32,
}

/// The hole in the wall for a door leaf, just covered by it.
fn opening(door: &Building) -> [f32; 3] {
    if door.model == 39847 { CABIN_OPENING } else { HOUSE_OPENING }
}

#[derive(Default)]
struct Mesh(BTreeMap<String, Vec<Face>>);

// Length in tiles of the nailed end of a hashi01a board, 21 texels.
const NAILED_END: f32 = 21. / 16.;

// Sheet, first and last rows, and depth in tiles of the grass over a joint.
type Kerb = (&'static str, f32, f32, f32);
const TURF_KERB: Kerb = ("michi01a", 0., 5., 3. / 16.);
// The curb of the Vermilion garden soil, which shares a block with its quays.
const LAWN_KERB: Kerb = (btx::LAWN_EDGE, 32., 40., 0.25);

fn horizontal_ledge(tile: Terrain) -> bool {
    matches!(tile, Ledge | PathLedge)
}

fn ledge_corner(rows: &[Row], x: usize, z: usize) -> Option<Terrain> {
    let row = rows.get(z)?;
    if z == 0 || !horizontal_ledge(row[x].terrain()) {
        return None;
    }
    let left = x > 0 && horizontal_ledge(row[x - 1].terrain());
    let right = row
        .get(x + 1)
        .is_some_and(|c| horizontal_ledge(c.terrain()));
    match (rows[z - 1][x].terrain(), left, right) {
        (WestLedge, false, true) => Some(WestLedge),
        (EastLedge, true, false) => Some(EastLedge),
        _ => None,
    }
}

// Outdoors, km_cavesand is beach sand. In a cave it blends with the cave floor.
pub fn open_air(rows: &[Row]) -> bool {
    !rows
        .iter()
        .flatten()
        .any(|c| matches!(c.terrain(), CaveWall | CaveRim | CaveFloor))
}

// Loose ground that continues under the walls and rocks standing on it.
pub fn spreads(id: &str, open: bool) -> bool {
    matches!(
        id,
        "michi01b" | "km218_024" | "km062_076" | "km220_032" | "km118_080" | "hg_grass"
    ) || (open && id == btx::CAVE_SAND)
}

// The painted ground of a tile. A bare wall, rock, ledge or fence takes the
// ground around it, so its rounded corners never reveal a square of grass.
fn ground_id<'a>(rows: &'a [Row], x: i32, z: i32, open: bool) -> Option<&'a str> {
    let at = |dx: i32, dz: i32| -> Option<&'a str> {
        rows.get((z + dz) as usize)
            .and_then(|r| r.get((x + dx) as usize))
            .and_then(Cell::texture)
    };
    if let Some(id) = at(0, 0) {
        return Some(id);
    }
    match rows.get(z as usize)?.get(x as usize)?.terrain() {
        Cliff | UpperCliff | CliffEntrance | CaveRock | CaveWall | CaveRim => {
            // Edges weigh more than corners. The first of two equals wins,
            // and painted ground wins over an equal share of bare ground.
            let mut votes: Vec<(&str, u32)> = Vec::new();
            let mut grass = 0;
            let mut hidden = true;
            for (dx, dz, weight) in [
                (0, 1, 2), (1, 0, 2), (0, -1, 2), (-1, 0, 2),
                (1, 1, 1), (-1, 1, 1), (1, -1, 1), (-1, -1, 1),
            ] {
                let cell = rows.get((z + dz) as usize).and_then(|r| r.get((x + dx) as usize));
                hidden &= cell.is_none_or(|c| {
                    matches!(c.terrain(), Cliff | UpperCliff | CliffEntrance | CaveWall | CaveRim)
                });
                let Some(id) = at(dx, dz).filter(|id| spreads(id, open)) else {
                    if matches!(cell, Some(Cell::Auto(Grass | TallGrass | Flowers | CaveFloor))) {
                        grass += weight;
                    }
                    continue;
                };
                match votes.iter_mut().find(|v| v.0 == id) {
                    Some(v) => v.1 += weight,
                    None => votes.push((id, weight)),
                }
            }
            // The inside of a massif shows no ground. Keep its merged strips.
            if hidden {
                return None;
            }
            // Rock with nothing but rock and water around it takes the nearest
            // ground, so a shore keeps one material along the foot of a cliff.
            if votes.is_empty() && grass == 0 && open {
                for reach in 2..=10_i32 {
                    let mut found = None;
                    for dz in -reach..=reach {
                        let step = if dz.abs() == reach { 1 } else { 2 * reach };
                        for dx in (-reach..=reach).step_by(step as usize) {
                            if let Some(id) = at(dx, dz) {
                                found = found.or(Some(id).filter(|id| spreads(id, open)));
                            } else if rows
                                .get((z + dz) as usize)
                                .and_then(|r| r.get((x + dx) as usize))
                                .is_some_and(|c| {
                                    matches!(c.terrain(), Grass | TallGrass | Flowers | Tree)
                                })
                            {
                                return None;
                            }
                        }
                    }
                    if found.is_some() {
                        return found;
                    }
                }
                return None;
            }
            let best = votes.iter().map(|v| v.1).max()?;
            // Crystals on the edge of a snow field keep the ice floor.
            let snow = rows[z as usize][x as usize].terrain() == CaveRock
                && votes[0].0 == "km220_032";
            if grass > best || (snow && best < 8) {
                return None;
            }
            votes.into_iter().find(|v| v.1 == best).map(|v| v.0)
        }
        Ledge | WestLedge | EastLedge | Fence | StonePost => [(1, 0), (0, 1)]
            .into_iter()
            .find_map(|(dx, dz)| {
                at(dx, dz).filter(|id| spreads(id, open) && at(-dx, -dz) == Some(*id))
            }),
        _ => None,
    }
}

// Seasonal grass or lawn: the only grounds that need a fringe against sand.
fn turf(rows: &[Row], x: i32, z: i32, open: bool) -> bool {
    let Some(cell) = rows.get(z as usize).and_then(|r| r.get(x as usize)) else {
        return false;
    };
    if cell.verge().is_some() {
        return false;
    }
    match ground_id(rows, x, z, open) {
        Some(id) => id == "michi03b",
        None => matches!(
            cell.terrain(),
            Grass | TallGrass | Flowers | Tree | ForestTree | Shrub | Hedge | Fence | Blocked
                | Ledge | WestLedge | EastLedge | StonePost
        ) || (open && cell.terrain() == CaveRock), // The meadow runs under a rock.
    }
}

fn bridge_side(row: &Row, x: usize) -> bool {
    row[x].terrain() == Fence
        && [x.wrapping_sub(1), x + 1]
            .into_iter()
            .any(|i| row.get(i).is_some_and(|cell| cell.terrain() == BridgeTile))
}

// The furniture template uses posScale 4 instead of the terrain's 64.
pub fn pokedex_list() -> Vec<u8> {
    let mut mesh = Mesh::default();
    mesh.pokedex(0., 0.);
    let faces = mesh.0.get_mut(btx::POKEDEX).unwrap();
    for (points, _) in faces.iter_mut() {
        for [x, y, z] in points {
            *x = 16. + *x * 16.;
            *y *= 16.;
            *z = 16. + *z * 16.;
        }
    }
    display_list(faces)
}

/// Flat ground around a block, in the material it is appended to.
pub fn plates(parts: &[([f32; 4], f32)]) -> Vec<u8> {
    let mut mesh = Mesh::default();
    for &([x, z, w, d], y) in parts {
        mesh.floor("", x, z, y, w, d);
    }
    encode_faces(&mesh.0[""], false, "")
}

/// Black quad for an opaque material under a whole block, reaching `margin` tiles past its sides.
/// Black walls on the chosen [west, north, east] sides hide the sky from ledges.
pub fn black_floor(y: f32, margin: f32, sides: [bool; 3]) -> Vec<u8> {
    let mut mesh = Mesh::default();
    let (near, far) = (-margin, 32. + margin);
    mesh.floor(BACKDROP, near, near, y, far - near, far - near);
    // The highest a vertex can reach. The north wall stands close to cover the top of the screen.
    let (top, north) = (31., -1.);
    let corners = [[near, far], [near, north], [far, north], [far, far]];
    for (_, side) in sides.iter().zip(corners.windows(2)).filter(|(&on, _)| on) {
        let [[x, z], [u, v]] = [side[0], side[1]];
        mesh.quad(BACKDROP, [[x, y, z], [u, y, v], [u, top, v], [x, top, z]], 16., 16.);
    }
    let mut commands = encode_faces(&mesh.0[BACKDROP], false, BACKDROP);
    commands[1] = 0x20; // GX COLOR instead of NORMAL
    commands[8..12].copy_from_slice(&0u32.to_le_bytes());
    commands
}

/// Black's plants, water and rocks for a ground imported from HeartGold, in
/// tiles.
#[derive(Default)]
pub struct Plants {
    /// North-west corner of each tree and the height of its ground.
    pub trees: Vec<[f32; 3]>,
    /// Tall grass by row and height: first tile, end.
    pub grass: Vec<(i32, i32, i32, f32)>,
    pub flowers: Vec<[f32; 3]>,
    pub water: Vec<[f32; 3]>,
    /// Rocks under a cap of snow.
    pub rocks: Vec<[f32; 3]>,
    pub fences: Vec<([f32; 2], [f32; 2], f32)>,
}

impl Plants {
    /// One display list per material. `corner` is the block's first tile, so
    /// that the wind runs on from one block to the next. `scale` is the
    /// position scale of the ground model.
    pub fn lists(&self, corner: [usize; 2], snowy: bool, scale: f32) -> BTreeMap<String, Vec<u8>> {
        let mut all = Mesh::default();
        let mut raised = |y: f32, draw: &dyn Fn(&mut Mesh)| {
            let mut one = Mesh::default();
            draw(&mut one);
            for (name, mut faces) in one.0 {
                faces.iter_mut().flat_map(|f| &mut f.0).for_each(|p| p[1] += y);
                all.0.entry(name).or_default().extend(faces);
            }
        };
        // HeartGold leaves out the ground under its plants. Just below the
        // rest, so that the two never fight where it is there, and a little
        // wider, so that the sky never shows through the step.
        let ground = |raised: &mut dyn FnMut(f32, &dyn Fn(&mut Mesh)), [x, z, w, h]: [f32; 4], y: f32| {
            let lap = 1. / 8.;
            let [x, z, w, h] = [x - lap, z - lap, w + 2. * lap, h + 2. * lap];
            raised(y - 1. / 64., &|m| {
                m.floor_patch("grass01ax", [x, z, w, h], 0., [x * 16., z * 16., w * 16., h * 16.]);
            });
        };
        for &[x, y, z] in &self.trees {
            ground(&mut raised, [x, z, 2., 2.], y);
            raised(y, &|m| m.tree(x, z, 2.));
        }
        for &(x, end, z, y) in &self.grass {
            // Blocks draw a little past their own sides.
            let away = |v: i32, first: usize| (v + first as i32 + 32) as usize;
            let row = [away(x, corner[0]), away(end, corner[0]), away(z, corner[1])];
            ground(&mut raised, [x as f32, z as f32, (end - x) as f32, 1.], y);
            raised(y, &|m| m.tall_grass(row[0], row[1], row[2], [x as f32, z as f32]));
        }
        for &[x, y, z] in &self.flowers {
            raised(y, &|m| m.floor("hana01.1", x, z, 0.125, 1., 1.));
        }
        for &[x, y, z] in &self.water {
            raised(y, &|m| m.ground_strip("sea_mizu1", x, x + 1., z, 0., 0.));
        }
        for &[x, y, z] in &self.rocks {
            let tile = [corner[0] as i32 + x as i32, corner[1] as i32 + z as i32];
            raised(y, &|m| m.snowy_rock([x, z], tile));
        }
        for &(from, to, y) in &self.fences {
            raised(y, &|m| m.fence(from, to));
        }
        let ratio = 64. / scale;
        all.0.into_iter().map(|(name, mut faces)| {
            for p in faces.iter_mut().flat_map(|f| &mut f.0) {
                *p = [16. + (p[0] - 16.) * ratio, p[1] * ratio, 16. + (p[2] - 16.) * ratio];
            }
            // The round trees carry the snow. Both kinds share their shadow.
            let name = if snowy && name != "ki02c" { name.replacen("ki02", "ki03", 1) } else { name };
            let list = encode_faces(&faces, false, &name);
            (name, list)
        }).collect()
    }
}

const PROMENADE_SCALE: f32 = 4.;

fn promenade(m: &mut Mesh) {
    // The distance itself is a model of its own, in panorama.rs.
    let sky = "km_rail";
    // The planks of the bow lie a little below the feet.
    const DECK: f32 = -0.14;
    // Follow the turn of the bow around the walkable deck.
    for sign in [-1., 1.] {
        let points: [(f32, f32); 5] = [
            (0., 13.2),
            (0.95, 13.8),
            (5.6, 19.55),
            (8.75, 25.),
            (9.65, 30.),
        ];
        for pair in points.windows(2) {
            let [(x, z), (u, w)] = [pair[0], pair[1]];
            let (x, u) = (16.5 + sign * x, 16.5 + sign * u);
            let mut rail = |a, b, c, d, y, h, shade: usize| {
                let uv = [2., 4. + 8. * shade as f32];
                m.0.entry(sky.into()).or_default().push((
                    [[a, y, b], [c, y, d], [c, y + h, d], [a, y + h, b]],
                    [uv; 4],
                ));
            };
            for i in 0..(w - z).ceil() as usize {
                let t = i as f32 / (w - z).ceil();
                let (a, b) = (x + t * (u - x), z + t * (w - z));
                rail(a - 0.045, b, a + 0.045, b, DECK, 0.74 - DECK, 3);
            }
            let (x, z, u, w) = if sign < 0. {
                (u, w, x, z)
            } else {
                (x, z, u, w)
            };
            // A sill ties the posts to the planks.
            rail(x, z, u, w, DECK, 0.07, 7);
            rail(x, z, u, w, 0.28, 0.055, 3);
            rail(x, z, u, w, 0.68, 0.1, 7);
        }
    }
}
