//! Compile maps into one Kenon project, without editing the ROM.
// Kanto builds share one immutable extraction for the life of this CLI.
// Resolve at run time so distributing the compiler does not distribute HGSS.
macro_rules! rom_asset {
    ($path:expr) => {{
        static DATA: std::sync::OnceLock<Vec<u8>> = std::sync::OnceLock::new();
        DATA.get_or_init(|| {
            let root = std::env::var_os("KENON_ROM_ASSETS").map(std::path::PathBuf::from)
                .unwrap_or_else(|| std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../.."));
            let path = root.join($path);
            std::fs::read(&path).unwrap_or_else(|e| panic!("{}: {e}. Run ./scripts/assets/game-assets prepare", path.display()))
        })
    }};
}
mod arcade;
mod assets;
mod btx;
mod details;
mod events;
mod land;
mod mesh;
mod nitro3d;
mod packs;
mod panorama;
mod relief;
mod scenery;
mod textures;
mod tile;
mod uv;
mod wind;
use kenon_core::{
    bridge::{Bridge, Member},
    data_root, maprender,
    project::{map_mod_dir, Project},
    props, region, source, zonemap,
};
use serde::{Deserialize, Serialize};
use std::{
    collections::BTreeMap,
    env, fs,
    io::Write,
    path::{Path, PathBuf},
    sync::Arc,
};
use textures::Atlas;
use tile::{
    Cell, Row,
    Terrain::{
        Blocked, BowNorth, BowSouth, Bridge as BridgeTile, BridgeEw, Cave, CaveFloor,
        CaveLadderDown, CaveLadderUp, CavePit, CavePlateau, CaveRim, CaveRock, CaveSwitch,
        CaveWall, Cliff, CliffEntrance, Climb, Deckhouse, EastLedge, Fence, Flowers, ForestTree, Grass,
        Hedge, LadderDown, LadderUp, LeagueArch, LeagueWall, Ledge, Path as PathTile, PathLedge,
        Plateau, PlateauEdge, SeaRock, Shrub, Snow, Stairs, StairsNorth, StonePost, TallGrass, Terrace, Tree, UpperCliff,
        Water, Waterfall, WestLedge,
    },
};
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

const TEMPLATE: usize = 389;
const ZONE: usize = 428;
const CHUNK: usize = 649;
const MATRIX: usize = 255;
const HELP: &str = "kenon-map new PLAN.json
kenon-map dev [PROJECT|PLAN.json]
kenon-map sync [PROJECT]
kenon-map watch [PROJECT]
kenon-map catalog
kenon-map assets NEW_DIRECTORY
kenon-map nitro-assets RAW_DIRECTORY NEW_DIRECTORY
kenon-map textures [NEW_DIRECTORY]
kenon-map geography PROJECT [--check]
kenon-map check PLAN.json|PLANS
kenon-map build PLANS NEW_DIRECTORY
kenon-map heights PLAN.json|PLANS NEW_FILE.json
kenon-map stretch BLOCKS [--all]
kenon-map render MOD [ZONE] OUTPUT.png
DATA = An .nds ROM or extracted Eidos data. See maps/README.md.";

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
#[serde(rename_all = "snake_case")]
enum FieldCamera {
    Orbit([usize; 2]),
    Platform([usize; 2]),
    Tilt([usize; 4]),
}

impl FieldCamera {
    fn area(&self, x: usize, z: usize) -> Result<Vec<u8>> {
        // FieldCameraAreaSet (archive 108). Shape zero and custom tags are inert
        // on the stock engine. Eidos uses the matrix-space focus in 20.12.
        let axis = |origin: usize, offset: usize| -> Result<i32> {
            let tile = origin.checked_add(offset).ok_or("Coordinate too large")?;
            Ok(i32::try_from(tile)?
                .checked_mul(16 * 4096)
                .ok_or("Camera target out of bounds")?)
        };
        let (tag, cx, cz, right, bottom) = match *self {
            Self::Platform([cx, cz]) => (*b"PLAT", cx, cz, 0, 0),
            Self::Orbit([cx, cz]) => (*b"ORBT", cx, cz, 0, 0),
            Self::Tilt([left, top, right, bottom]) => {
                if left >= right || top >= bottom {
                    return Err("Invalid camera tilt rectangle".into());
                }
                (*b"TILT", left, top, axis(x, right)?, axis(z, bottom)?)
            }
        };
        let words = [
            1,
            0,
            i32::from_le_bytes(tag),
            axis(x, cx)?,
            axis(z, cz)?,
            right,
            bottom,
        ];
        Ok(words.map(i32::to_le_bytes).concat())
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct RingRoad {
    center: [usize; 2],
    radii: [u16; 4],
    crossing_half_width: u16,
    materials: [String; 5],
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
#[serde(bound(
    serialize = "[(u16, u8, u8); N]: Serialize",
    deserialize = "[(u16, u8, u8); N]: Deserialize<'de>"
))]
struct Encounters<const N: usize> {
    rate: u8,
    slots: [(u16, u8, u8); N],
}

impl<const N: usize> Encounters<N> {
    fn write(&self, row: &mut [u8; 232], method: usize, offset: usize) -> Result<()> {
        if !(1..=100).contains(&self.rate) {
            return Err("Encounter rate outside the range 1–100".into());
        }
        row[method] = self.rate;
        for (slot, (species, min, max)) in row[offset..].chunks_exact_mut(4).zip(self.slots) {
            if !(1..=649).contains(&species) || min == 0 || min > max || max > 100 {
                return Err(
                    format!("Invalid encounter: species {species}, levels {min} to {max}").into(),
                );
            }
            slot[..2].copy_from_slice(&species.to_le_bytes());
            slot[2..].copy_from_slice(&[min, max]);
        }
        Ok(())
    }
}

const SUPER_ROD: u16 = 447;

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Fishing {
    rate: u8,
    slots: [(u16, u8, u8); 5],
    #[serde(default, skip_serializing_if = "Option::is_none")]
    weights: Option<[u8; 5]>,
}

impl Fishing {
    fn write(&self, row: &mut [u8; 232]) -> Result<()> {
        if let Some(weights) = self.weights {
            if weights.into_iter().map(u16::from).sum::<u16>() != 100 {
                return Err("Fishing weights must sum to 100".into());
            }
        }
        let table = Encounters {
            rate: self.rate,
            slots: self.slots,
        };
        table.write(row, 5, 192)?;
        table.write(row, 6, 212)
    }

    // The last probability is the remainder to 100.
    fn packed_weights(&self) -> Option<u32> {
        self.weights.map(|w| {
            w[..4]
                .iter()
                .rev()
                .fold(0, |bits, &weight| (bits << 7) | u32::from(weight))
        })
    }
}

// Append alternate rods after all native zone rows, sharing identical records
// even when their selection weights differ. Eidos looks up weights separately.
fn write_fishing(
    plans: &BTreeMap<usize, Plan>,
    project: &Project,
    dir: &Path,
    first: usize,
) -> Result<()> {
    let mut records = BTreeMap::new();
    let mut rods = BTreeMap::new();
    let mut weights = BTreeMap::new();
    for (&zone, plan) in plans {
        let native = plan
            .fishing_encounters
            .iter()
            .map(|table| (SUPER_ROD, table));
        for (item, table) in plan
            .rod_encounters
            .iter()
            .map(|(&id, t)| (id, t))
            .chain(native)
        {
            let prefix = u32::from(item) << 16;
            let key = prefix | u32::from(u16::try_from(zone)?);
            if let Some(packed) = table.packed_weights() {
                weights.insert(key, packed);
            }
            if item != SUPER_ROD {
                let mut row = [0; 232];
                table.write(&mut row)?;
                let next = first + records.len();
                let index = *records.entry(row).or_insert(next);
                rods.insert(prefix | 0xffff, 1);
                rods.insert(key, u32::from(u16::try_from(index)?));
            }
        }
    }
    for (row, index) in records {
        project.write_member(126, index, &row)?;
    }
    for (file, values) in [("fishing_rods.txt", rods), ("fishing_weights.txt", weights)] {
        let mut output = fs::File::create(dir.join(file))?;
        for (key, value) in values {
            writeln!(output, "{key} = {value}")?;
        }
    }
    Ok(())
}

impl Plan {
    // One EncountRow for all seasons. Three ground groups precede Surf.
    fn encounters(&self) -> Result<Option<[u8; 232]>> {
        if self.floor_encounters && self.grass_encounters.is_none() {
            return Err("Floor encounters require a ground table".into());
        }
        if self.bridge_shadows && self.spot_encounters.is_none() {
            return Err("Bridge shadows require a spot table".into());
        }
        if self.grass_encounters.is_none()
            && self.surf_encounters.is_none()
            && self.fishing_encounters.is_none()
            && self.rod_encounters.is_empty()
            && self.spot_encounters.is_none()
            && self.ripple_encounters.is_none()
            && self.ripple_fishing.is_none()
        {
            return Ok(None);
        }
        let mut row = [0; 232];
        if let Some(grass) = &self.grass_encounters {
            grass.write(&mut row, 0, 8)?;
        }
        if let Some(surf) = &self.surf_encounters {
            surf.write(&mut row, 3, 152)?;
        }
        if let Some(fishing) = &self.fishing_encounters {
            fishing.write(&mut row)?;
        }
        // Black's phenomena. A spot always gives its battle, so the rate only
        // tells an empty table apart. Black uses 1 for the first two.
        if let Some(slots) = self.spot_encounters {
            Encounters { rate: 1, slots }.write(&mut row, 2, 104)?;
            row[7] = u8::from(self.floor_encounters); // 1 is Black's own cave kind
        }
        if let Some(slots) = self.ripple_encounters {
            Encounters { rate: 1, slots }.write(&mut row, 4, 172)?;
        }
        if let Some(slots) = self.ripple_fishing {
            let Some(fishing) = &self.fishing_encounters else {
                return Err("Ripple fishing requires a fishing table".into());
            };
            Encounters { rate: fishing.rate, slots }.write(&mut row, 6, 212)?;
        }
        for (&item, table) in &self.rod_encounters {
            if item == 0 || item == SUPER_ROD {
                return Err(format!("Invalid alternate rod ID {item}").into());
            }
            table.write(&mut [0; 232])?;
        }
        Ok(Some(row))
    }
}

#[derive(Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(untagged, deny_unknown_fields)]
enum ActorSheet {
    File(String),
    /// A texture of the WebAssembly generators, laid out like this native sprite.
    /// It has no round shadow and does not bounce. The offset moves it east and south, in 1/16 tile.
    Generated { generated: u16, offset: [i8; 2] },
}

#[derive(Clone, Copy, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
enum PassMargin {
    North,
    South,
}

// Native Black cave textures, ordered as floor, crest and vertical face.
#[derive(Clone, Copy, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
enum CavePalette {
    Slate,
    DarkSlate,
    Crystal,
    Volcanic,
}

impl CavePalette {
    fn materials(self) -> [&'static str; 3] {
        match self {
            Self::Slate | Self::DarkSlate => ["km222_029", "km222_027", "km222_020"],
            Self::Crystal => ["km221_044", "km221_047", "km221_031"],
            Self::Volcanic => ["km222_026", "km224_018", "km224_008"],
        }
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Plan {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    trees: Option<mesh::TreeKind>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    grass_encounters: Option<Encounters<12>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    surf_encounters: Option<Encounters<5>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    fishing_encounters: Option<Fishing>,
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    rod_encounters: BTreeMap<u16, Fishing>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    floor_encounters: bool,
    // Rustling grass, dust clouds and bridge shadows share this native table.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    spot_encounters: Option<[(u16, u8, u8); 12]>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    ripple_encounters: Option<[(u16, u8, u8); 5]>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    ripple_fishing: Option<[(u16, u8, u8); 5]>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    bridge_shadows: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    nugget_bridge: bool,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    ring_road: Option<RingRoad>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    camera: Option<FieldCamera>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    music: Option<u16>,
    zone: usize,
    chunks: Vec<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    north: Option<usize>,
    // Eastward displacement of the southern plan's right edge in blocks.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    north_offset: Option<i32>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    west: Option<usize>,
    // Signed displacement of the eastern plan's top edge in 32-tile blocks.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    west_offset: Option<i32>,
    // Local rows of trees straddling a sealed western boundary.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    west_trees: Vec<usize>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    forest_edges: bool,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pass_margin: Option<PassMargin>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    scenery: Vec<scenery::Patch>,
    // Native decals scattered over the open grass.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    details: Vec<details::Detail>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    cycling_road: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    surfable: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    ice_cave: bool,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    cave_palette: Option<CavePalette>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    south: Option<usize>,
    // Optional approach built on the fully blocked margin of the northern plan.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    #[serde(deserialize_with = "tile::rows")]
    north_approach: Vec<Row>,
    name: String,
    spawn: [usize; 2],
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    surfable_water: bool,
    // Optional interior channel for an island. Other shores stay sealed.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    surf_channel: Option<[usize; 4]>,
    // Independent routes onto dry land from navigable water.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    shore_landings: Vec<[usize; 2]>,
    // Optional native walkable grass cells with both movement flag bytes clear.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    neutral_grass: Vec<[usize; 2]>,
    // Tiles closed by the WASM generator after the HeartGold import.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    closed_after_import: Vec<[usize; 2]>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    mall: Option<[usize; 2]>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    double_gate: Option<[usize; 2]>,
    // Rows of successive northbound flights, starting one level above the south neighbour's ground.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    north_flights: Vec<usize>,
    // Overrides for the levels solved from `stairs` cells.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    relief: Option<relief::Spec>,
    // Ground models taken from HeartGold instead of generated terrain.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    hgss_land: Option<land::Land>,
    #[serde(skip)]
    ground: Option<relief::Relief>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    room: Option<Room>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pokemon_center: bool,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    warps: Vec<events::Warp>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    npcs: Vec<events::Npc>,
    // Lua places these actors at runtime, without a static map event.
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    actor_sheets: BTreeMap<u16, ActorSheet>,
    // Looping animation members from a/1/0/6, keyed by HGSS prop code.
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    hgss_animations: BTreeMap<u16, Vec<u16>>,
    #[serde(default, deserialize_with = "tile::rows")]
    rows: Vec<Row>,
    props: Vec<Building>,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Building {
    model: u16,
    at: [f32; 2],
    // Top-left corner, width and depth of the collision rectangle.
    bounds: [usize; 4],
    #[serde(default, skip_serializing_if = "Option::is_none")]
    rotation: Option<f32>,
    #[serde(default)]
    elevation: f32,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    passable: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    static_pose: bool,
    // Opt in because some rooms use the unrotated stair as scenery.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    mirrored_stair: bool,
}

// Black's loose rocks are single sloping pictures: drock01 and 02, rock_01
// and 02, searock_01 and 02. They face the camera, so they can only flip.
const FLAT_ROCKS: [u16; 6] = [32790, 32791, 40962, 40984, 40967, 40968];

impl Building {
    fn rotation(&self) -> f32 {
        self.rotation.unwrap_or(0.)
    }

    // The high end otherwise covers the head of a player passing in front.
    // Keep the collision row fixed and align the animation with the treads.
    fn draw_z(&self) -> f32 {
        if self.side_stair() && self.model == 32771 {
            self.at[1] - 0.375
        } else {
            self.at[1]
        }
    }

    fn side_stair(&self) -> bool {
        self.mirrored_stair
            || matches!(self.model, 32771 | 32772) && self.rotation().rem_euclid(360.) == 180.
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Partitions {
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pillars: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    tall: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    inset: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    railings: bool,
    side: String,
    trim: String,
    cap: String,
    bounds: Vec<[usize; 4]>,
}

impl Partitions {
    fn south_setback(&self) -> f32 {
        if self.tall {
            0.5
        } else if self.inset {
            0.125
        } else {
            0.
        }
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Grave {
    at: [usize; 2],
    #[serde(default)]
    gold: bool,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct FloorRegion {
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    stretch: bool,
    bounds: [usize; 4],
    texture: String,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Tomb {
    lava: Vec<[usize; 4]>,
    // Mirror each pair about the central passage.
    ribs: Vec<[usize; 3]>,
    braziers: Vec<[usize; 2]>,
}

#[derive(Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
enum Arcade {
    Slots([usize; 2]),
    Poster([usize; 2]),
    Cashier([usize; 2]),
    Counter([usize; 2]),
}

impl Arcade {
    fn bounds(&self) -> [usize; 4] {
        match *self {
            Self::Poster([x, z]) => [x, z, 1, 0],
            Self::Slots([x, z]) => [x, z, 2, 4],
            Self::Cashier([x, z]) => [x, z, 6, 1],
            Self::Counter([x, z]) => [x, z, 4, 1],
        }
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Decor {
    kind: DecorKind,
    at: [usize; 2],
}

#[derive(Clone, Copy, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
enum DecorKind {
    Books,
    FloorBooks,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Room {
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pewter_gym: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    league_land: Option<usize>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    league_entrance: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    saffron_gym: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    silph_lobby: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    hgss_elevator: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    name_rater: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    celadon_gym: bool,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    decor: Vec<Decor>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    arcade: Vec<Arcade>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    binoculars: Vec<[usize; 2]>,
    #[serde(skip_serializing_if = "Option::is_none")]
    tomb: Option<Tomb>,
    // Center column of the north passage and first row of the west passage.
    #[serde(skip_serializing_if = "Option::is_none")]
    gate_openings: Option<[usize; 2]>,
    // Collision only. Keep the continuous floor under the gym maze.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    invisible_walls: Vec<[usize; 2]>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    graves: Vec<Grave>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    rubble: Vec<[usize; 2]>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    shrubs: Vec<[usize; 2]>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    stepped_walls: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    spiral_stairs: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    stairwell: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    tiled_carpet: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    full_carpet: bool,
    // Unbuilt parts of the floor plan, distinct from solid partitions.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    cutouts: Vec<[usize; 4]>,
    // Left and right endpoint columns, then row, in room coordinates.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pipes: Vec<[usize; 3]>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pools: Vec<[usize; 4]>,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    sea_backdrop: bool,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pool_ladders: Vec<[usize; 2]>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    panels: Vec<Panel>,
    #[serde(skip_serializing_if = "Option::is_none")]
    partitions: Option<Partitions>,
    bounds: [usize; 4],
    #[serde(skip_serializing_if = "Option::is_none")]
    rug: Option<[usize; 4]>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    floor_regions: Vec<FloorRegion>,
    floor: String,
    wall: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    carpet: Option<String>,
}

#[derive(Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
enum PanelKind {
    Right,
    Down,
    Left,
    Up,
    Stop,
    Floor(u8),
    WallFloor(u8),
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct Panel {
    at: [usize; 2],
    kind: PanelKind,
}

impl Room {
    fn book_height(&self, [x, z]: [usize; 2], props: &[Building]) -> Option<f32> {
        let covers = |[a, b, w, h]: [usize; 4]| {
            x >= a && z >= b && x - a < w && z - b < h
        };
        if let Some(p) = self.partitions.as_ref().filter(|p| !p.pillars && !p.railings && p.bounds.iter().copied().any(covers)) {
            return Some(if p.tall { 2.03125 } else { 1.03125 });
        }
        props.iter().filter(|p| covers(p.bounds)).find_map(|p| {
            let height = match p.model {
                32773 => 0.75,
                32787 => 0.59375,
                32792 => 0.625,
                53340 | 53341 => 0.796875,
                53342 => 0.8125,
                _ => return None,
            };
            Some(p.elevation + height)
        })
    }

    fn back_row(&self, x: usize) -> Option<usize> {
        let [_, top, _, depth] = self.bounds;
        (top..top + depth).find(|&z| !self.cut(x, z))
    }

    fn cut(&self, x: usize, z: usize) -> bool {
        self.cutouts
            .iter()
            .any(|&[a, b, w, h]| (a..a + w).contains(&x) && (b..b + h).contains(&z))
    }

    fn has_floor(&self, x: usize, z: usize) -> bool {
        let [left, top, w, h] = self.bounds;
        (left..left + w).contains(&x) && (top..top + h).contains(&z) && !self.cut(x, z)
    }
}

/// Lifts the top of the cabin door leaf (39847) just behind its frame, in tiles.
const LEAF_RISE: f32 = 0.125;

impl Plan {
    /// Whether a one-tile door leaf hangs on the back or west wall of the room.
    /// Like Black's own doors, its tile and warp are inside that wall.
    fn wall_door(&self, p: &Building) -> bool {
        let [x, z, w, d] = p.bounds;
        !p.passable
            && [w, d] == [1, 1]
            && matches!(p.model, 39847 | 40985)
            && (self.side_door([x, z])
                || p.rotation() == 0.
                    && !self.hgss_interior()
                    && self.room.as_ref().is_some_and(|r| r.back_row(x) == Some(z + 1)))
    }

    /// Black builds the frame of its cabin doors into the map of the ship.
    fn framed_door(&self, p: &Building) -> bool {
        p.model == 39847 && self.wall_door(p)
    }

    /// Plans place a door on the first floor tile. Move its tile and warp back
    /// into the wall so the player can reach the leaf and walk past it.
    fn recess_doors(&mut self) {
        let Some(room) = &self.room else { return };
        if self.hgss_interior() {
            return;
        }
        for p in &mut self.props {
            let [x, z, w, d] = p.bounds;
            if p.passable || [w, d] != [1, 1] || !matches!(p.model, 39847 | 40985) {
                continue;
            }
            let (axis, dx, dz) = match p.rotation() {
                0. if z > 0 && room.back_row(x) == Some(z) => (1, 0, 1),
                90. if p.model == 39847 && x > 0 && room.bounds[0] == x => (0, 1, 0),
                _ => continue,
            };
            let wall = [x - dx, z - dz];
            for warp in self.warps.iter_mut().filter(|w| w.at == [x, z]) {
                warp.at = wall;
            }
            p.bounds = [wall[0], wall[1], 1, 1];
            // The game opens the leaf when the player goes through.
            p.static_pose = false;
            p.at[axis] = wall[axis] as f32 + 0.5;
        }
    }

    /// Whether a south exit stands in the wall below the last floor tile, like
    /// the cabin doors on the near side of HeartGold's S.S. Aqua.
    fn notch(&self, w: &events::Warp) -> bool {
        let [x, z] = w.at;
        w.kind == events::Kind::PadDown
            && w.width == 1
            && self.room.as_ref().is_some_and(|r| z > 0 && !r.has_floor(x, z) && r.has_floor(x, z - 1))
    }

    // Align the mesh with the same wall plane as the floor builder. Keep the
    // logical anchor and collision on the first tile in front of it, except
    // for the doors `recess_doors` moved into the wall.
    fn prop_position(&self, p: &Building) -> [f32; 3] {
        let [x, z, _, _] = p.bounds;
        let y = p.elevation + self.level(x, z);
        // The descending rail stops a quarter tile short of the east wall.
        let draw_x = if p.mirrored_stair && p.model == 32772 { p.at[0] + 0.25 } else { p.at[0] };
        let original = [draw_x, y, p.draw_z()];
        let Some(room) = &self.room else { return original };
        // The Rocket basements have a second rear edge after a void.
        if p.model == 53311 && p.rotation() == 0. && !self.league_entrance() {
            let wall = if self.silph_lobby() { 2.5 } else { z as f32 - mesh::WALL_INSET };
            return [p.at[0], y, wall + 0.125];
        }
        if self.side_door([x, z]) && p.model == 39847 {
            // The same leaf turned a quarter, its hinge to the north.
            return [x as f32 + 1.03125, y + LEAF_RISE, z as f32 - 0.0625];
        }
        let row = z + usize::from(self.wall_door(p));
        if self.hgss_interior() || p.rotation() != 0. || room.back_row(x) != Some(row) {
            return original;
        }
        let wall = row as f32 - mesh::WALL_INSET;
        match p.model {
            33709 => [p.at[0] - 0.5, y, wall - 0.25],
            // Black supplies the right-hand hinge as the origin of each leaf.
            // Its foot is below the origin. Raised, its top reaches the frame.
            39847 => [x as f32 + 1.0625, y + LEAF_RISE, wall + 0.03125],
            // Without a frame, its face is level with the wall. Further out,
            // the opening would show above the leaf.
            40985 => [x as f32 + 1., y - 0.375, wall - 0.109375],
            // The pane is 2/16 behind the curtain rod.
            53253 | 53254 => [p.at[0], y, wall + 0.1875],
            _ => original,
        }
    }

    /// Whether a cabin door hangs on the west wall of the room at this tile.
    fn side_door(&self, at: [usize; 2]) -> bool {
        self.room.as_ref().is_some_and(|room| room.bounds[0] == at[0] + 1)
            && self.props.iter().any(|p| {
                p.model == 39847 && p.rotation() == 90. && p.bounds == [at[0], at[1], 1, 1]
            })
    }

    fn width(&self) -> usize {
        self.rows.first().map_or(0, Vec::len)
    }

    fn can_surf(&self, x: usize, z: usize) -> bool {
        // A docked ship keeps the player out of the water below it.
        !self.moored(x, z)
            && !self.center_wing(x, z)
            && (self.surfable
                || self.surfable_water
                || self.surf_channel.is_some_and(|[left, top, w, h]| {
                    x >= left && z >= top && x - left < w && z - top < h
                }))
    }

    /// A Pokémon Center is seven tiles wide behind its entrance, as in Black.
    /// Plans only bound the five tiles around the door.
    fn center_wing(&self, x: usize, z: usize) -> bool {
        self.props.iter().filter(|p| p.model == 0 && !p.passable).any(|p| {
            let (left, top) = (p.at[0] as usize, p.at[1] as usize);
            x.abs_diff(left) == 3 && z + 2 >= top && z < top + 2
        })
    }

    fn moored(&self, x: usize, z: usize) -> bool {
        self.props.iter().any(|p| {
            let [left, top, w, d] = p.bounds;
            !p.passable && x >= left && z >= top && x - left < w && z - top < d
        })
    }

    fn block_origin(&self, index: usize, origin_z: usize) -> [usize; 2] {
        let columns = self.width() / 32;
        [index % columns * 32, origin_z + index / columns * 32]
    }

    fn block_flags(&self, flags: &[bool], index: usize) -> Vec<bool> {
        let [x, z] = self.block_origin(index, 0);
        flags
            .chunks_exact(self.width())
            .skip(z)
            .take(32)
            .flat_map(|row| row[x..x + 32].iter().copied())
            .collect()
    }

    fn spiral_stairs(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.spiral_stairs || room.stairwell)
    }

    // Keep the side stair footprints for collision and warp validation.
    // The ascending flight is part of the block. Keep the upper opening.
    // Half of the flat rocks show a mirrored picture, always the same ones. A
    // rotation written in the plan keeps the native picture.
    fn shape(&self, p: &Building) -> packs::Shape {
        let [x, z, _, _] = p.bounds;
        if self.zone == 650 && p.model == 46879 {
            packs::Shape::Moored
        } else if self.zone == 675 && p.model == 46879 {
            packs::Shape::Promenade
        } else if p.side_stair() {
            packs::Shape::Narrow
        } else if FLAT_ROCKS.contains(&p.model)
            && p.rotation.is_none()
            && !p.static_pose
            && details::heading(self.zone, x, z) < 180.
        {
            packs::Shape::Mirrored
        } else {
            packs::Shape::Native
        }
    }

    fn placed_props(&self) -> impl Iterator<Item = &Building> {
        self.props.iter().filter(|p| !self.spiral_stairs() || !p.side_stair() || p.model != 32771)
    }

    fn spiral_area(&self, x: usize, z: usize) -> Result<Vec<u8>> {
        let kind = if self.room.as_ref().is_some_and(|r| r.stairwell) { *b"STWL" } else { *b"SPRL" };
        let mut words = [1, 0, i32::from_le_bytes(kind), 0, 0, 0, 0];
        for p in self.props.iter().filter(|p| p.side_stair()) {
            let down = p.model == 32772;
            let index = if down { 5 } else { 3 };
            if words[index] != 0 {
                return Err("Only one spiral flight per direction is supported".into());
            }
            // Center of the warp tile in 20.12, same as the field trace.
            words[index] = ((x + p.bounds[0] + usize::from(down)) * 16 + 8) as i32 * 4096;
            words[index + 1] = ((z + p.bounds[1]) * 16 + 8) as i32 * 4096;
        }
        Ok(words.map(i32::to_le_bytes).concat())
    }

    fn sand_material(&self) -> &'static str {
        // Altering Cave has blue walls around a brown floor.
        if self.rows.iter().flatten().any(|c| c.texture() == Some("km218_024")) {
            return btx::CAVE_SAND;
        }
        match self.cave_palette {
            Some(CavePalette::Slate | CavePalette::DarkSlate) => btx::SLATE_SAND,
            Some(CavePalette::Crystal) => btx::BLUE_SAND,
            Some(CavePalette::Volcanic) => btx::DIRT_SAND,
            _ if self.ice_cave => btx::ICE_SAND,
            _ => btx::CAVE_SAND,
        }
    }

    fn textures(&self) -> impl Iterator<Item = &str> {
        self.rows
            .iter()
            .chain(&self.north_approach)
            .flatten()
            .filter_map(Cell::texture)
            .chain(self.details.iter().map(|d| d.texture.as_str()))
            .chain(self.props.iter().any(|m| self.shape(m) == packs::Shape::Promenade).then_some("km_rail"))
            .chain(self.rows.iter().flatten()
                .any(|c| matches!(c.texture(), Some("hg_ve_sand" | "hg_sa_walk")))
                .then_some(btx::LAWN_EDGE))
            .chain((!self.hgss_interior() && self.props.iter().any(|p| p.model == 53311))
                .then_some(btx::LIFT_FRAME))
            .chain(self.rows.iter().flatten().any(|c| c.texture() == Some(btx::CAVE_SAND))
                .then_some(self.sand_material()))
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| {
                        matches!(
                            c.terrain(),
                            Plateau
                                | PlateauEdge
                                | StairsNorth
                                | CavePlateau
                                | CaveLadderDown
                                | CaveLadderUp
                        )
                    })
                    .then_some([mesh::PLATEAU_TOP, mesh::PLATEAU_ROCK, mesh::STAIR_STONE])
                    .into_iter()
                    .flatten(),
            )
            .chain(self.rows.iter().flatten().any(|c| c.terrain() == Stairs).then_some(mesh::STEP))
            .chain(self.rows.iter().flatten().any(|c| c.terrain() == Stairs)
                .then(|| if self.rows.iter().flatten().any(|c| matches!(c.terrain(), CaveWall | CaveRim | CaveFloor)) {
                    mesh::ROCK_FACE
                } else {
                    mesh::CLIFF_FACE
                }))
            .chain(self.rows.iter().flatten().any(|c| c.terrain() == CavePit)
                .then_some(mesh::PIT_WALL))
            .chain(self.rows.iter().flatten().any(|c| c.terrain() == CaveSwitch)
                .then_some(mesh::CAVE_SWITCH))
            .chain(
                self.ring_road
                    .iter()
                    .flat_map(|road| road.materials.iter().map(String::as_str)),
            )
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| matches!(c.terrain(), Cave | CliffEntrance | CavePit))
                    .then_some(mesh::BACKDROP),
            )
            .chain(
                (self.rows.iter().flatten().any(|c| {
                    matches!(c.terrain(), Cliff | UpperCliff | CliffEntrance)
                }) || self.scenery.iter().any(|p| p.terrain.is_rock()))
                    .then_some([mesh::CLIFF_TOP, mesh::CLIFF_FACE])
                    .into_iter()
                    .flatten(),
            )
            .chain(self.cave_palette.map(CavePalette::materials).into_iter().flatten())
            .chain(self.warps.iter().any(|w| w.daylight(self)).then_some(mesh::DAYLIGHT))
            .chain(
                self.ice_cave
                    .then_some([btx::ICE, btx::FROST, mesh::BACKDROP])
                    .into_iter()
                    .flatten(),
            )
            .chain(
                (!self.ice_cave
                    && self.rows.iter().flatten().any(|c| {
                        matches!(
                            c.terrain(),
                            CaveWall
                                | CaveRim
                                | CaveRock
                                | CaveFloor
                                | CavePlateau
                                | CaveLadderUp
                                | CaveLadderDown
                                | CaveSwitch
                                | CavePit
                        )
                    }))
                .then_some([
                    mesh::ROCK,
                    mesh::ROCK_FACE,
                    mesh::CAVE_FLOOR,
                    mesh::BACKDROP,
                ])
                .into_iter()
                .flatten(),
            )
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| {
                        matches!(
                            c.terrain(),
                            LadderUp | LadderDown | CaveLadderUp | CaveLadderDown
                        )
                    })
                    .then_some([
                        mesh::LADDER,
                        mesh::BACKDROP,
                        if self.ice_cave {
                            btx::FROST
                        } else {
                            mesh::CAVE_FLOOR
                        },
                    ])
                    .into_iter()
                    .flatten(),
            )
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| matches!(c.terrain(), LeagueWall | LeagueArch | StonePost))
                    .then_some(mesh::LEAGUE_MATERIALS)
                    .into_iter()
                    .flatten(),
            )
            .chain(
                self.double_gate
                    .into_iter()
                    .flat_map(|_| mesh::GATE_MATERIALS),
            )
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| c.terrain() == SeaRock)
                    .then_some(mesh::SEA_ROCK),
            )
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| c.terrain() == Deckhouse)
                    .then_some([mesh::CABIN_WALL, mesh::CABIN_ROOF])
                    .into_iter()
                    .flatten(),
            )
            .chain(
                self.rows
                    .iter()
                    .flatten()
                    .any(|c| matches!(c.terrain(), BowNorth | BowSouth))
                    .then_some(mesh::DECK_PLANKS),
            )
            .chain(self.rows.iter().flatten().any(|c| {
                c.terrain() == Fence && c.texture() == Some("hg_sa_walk")
            }).then_some(btx::SAFFRON_FENCE))
            .chain(self.mall.map(|_| btx::MALL))
            .chain(self.room.iter().flat_map(|r| {
                [r.floor.as_str(), r.wall.as_str(), mesh::BACKDROP]
                    .into_iter()
                    .chain(self.props.iter().any(|p| self.framed_door(p)).then_some(mesh::DOOR_FRAME))
                    .chain(r.carpet.as_deref())
                    .chain(r.gate_openings.iter().flat_map(|_| mesh::GATE_FRAME))
                    .chain(r.decor.iter().flat_map(|_| mesh::BOOKS))
                    .chain((!r.binoculars.is_empty()).then_some(btx::OPTICS))
                    .chain((!r.arcade.is_empty()).then_some(btx::ARCADE))
                    .chain(r.arcade.iter().filter(|f| matches!(f, Arcade::Poster(_))).map(|_| "hg_i_gamead"))
                    .chain(r.tomb.iter().flat_map(|_| ["km_fossil", "km_magma"]))
                    .chain(
                        (!r.rubble.is_empty())
                            .then_some([mesh::ROCK, mesh::ROCK_FACE])
                            .into_iter()
                            .flatten(),
                    )
                    .chain((r.spiral_stairs || r.stairwell || !r.graves.is_empty()).then_some(btx::GRAVES))
                    .chain((!r.pipes.is_empty()).then_some(btx::PIPE))
                    .chain(r.panels.iter().map(|panel| {
                        if matches!(panel.kind, PanelKind::Floor(_) | PanelKind::WallFloor(_)) {
                            btx::LIFT
                        } else {
                            btx::PANELS
                        }
                    }))
                    .chain(
                        r.partitions
                            .iter()
                            .flat_map(|p| [p.side.as_str(), p.trim.as_str(), p.cap.as_str()]),
                    )
            }))
            // An HGSS ground brings its whole texture set along.
            .filter(|_| self.hgss_land.is_none())
    }

    fn expand_room(&mut self) -> Result<()> {
        let Some(r) = &mut self.room else {
            return Ok(());
        };
        // Older League rooms named the indexed sheet like the generated
        // cave material. Keep the alias local to room textures.
        if r.floor == btx::ICE {
            let partitions = r
                .partitions
                .iter_mut()
                .flat_map(|p| [&mut p.side, &mut p.trim, &mut p.cap]);
            for id in [&mut r.floor, &mut r.wall]
                .into_iter()
                .chain(r.carpet.iter_mut())
                .chain(r.floor_regions.iter_mut().map(|region| &mut region.texture))
                .chain(partitions)
            {
                if id == btx::ICE {
                    *id = "km_lg_ice".into();
                }
            }
        }
        let [x, z, w, h] = r.bounds;
        if let Some([north, west]) = r.gate_openings {
            let pad = |at, kind| self.warps.iter().any(|w| w.at == at && w.kind == kind);
            if w < 3 || h < 3 || north <= x || north >= x + w - 1 || west <= z || west >= z + h - 1
                || !pad([north, z], events::Kind::PadUp)
                || !pad([x, west], events::Kind::PadLeft)
                || !pad([x, west + 1], events::Kind::PadLeft)
            {
                return Err("Gate openings must align with the north and west pads".into());
            }
        }
        let invalid_rug = match (r.rug, &r.carpet) {
            (None, None) => r.tiled_carpet || r.full_carpet,
            (Some([a, b, c, d]), Some(_)) => {
                c == 0
                    || d == 0
                    || c > w
                    || d > h
                    || a < x
                    || b < z
                    || a - x > w - c
                    || b - z > h - d
            }
            _ => true,
        };
        let (stride, height) = match self.chunks.len() {
            1 => (32, 32),
            2 if r.celadon_gym => (32, 64),
            2 => (64, 32),
            4 => (64, 64),
            _ => return Err("Invalid room block count".into()),
        };
        if !self.rows.is_empty()
            || self.north.is_some()
            || self.west.is_some()
            || self.south.is_some()
            || w > stride
            || h > height
            || x > stride - w
            || z > height - h
            || (r.sea_backdrop && (self.chunks.len() != 1 || z + h > 10))
            || (r.tiled_carpet && r.full_carpet)
            || invalid_rug
        {
            return Err("Invalid room or rug dimensions".into());
        }
        self.rows = vec![vec![Cell::Auto(Blocked); stride]; height];
        for row in &mut self.rows[z..z + h] {
            row[x..x + w].fill(Cell::Auto(Grass));
        }
        if r.league_entrance {
            if self.zone != 755 || r.bounds != [1, 7, 21, 19] || self.chunks.len() != 1 {
                return Err("Invalid HeartGold League lobby".into());
            }
            for (start, left, right) in [(11, 10, 13), (17, 10, 13), (21, 1, 3)] {
                for row in &mut self.rows[start..start + 3] {
                    row[left..right].fill(Cell::Auto(StairsNorth));
                }
            }
        }
        if let Some(land) = r.league_land {
            if !(291..=mesh::CHAMPION).contains(&land) || r.bounds != [2, 3, 9, 18] || self.chunks.len() != 1 {
                return Err("Invalid HeartGold League room".into());
            }
            for row in &mut self.rows[6..8] {
                row[5..8].fill(Cell::Auto(StairsNorth));
            }
        }
        if r.pewter_gym {
            // Land 318 rises from level 1 to 3 through the center staircase.
            if self.zone != 446 || r.bounds != [2, 4, 11, 24] || self.north_flights != [8, 9]
                || self.chunks.len() != 1
            {
                return Err("Pewter Gym needs the HeartGold block and its two steps".into());
            }
            for &row in &self.north_flights {
                self.rows[row][7] = Cell::Auto(StairsNorth);
            }
        }
        if r.celadon_gym {
            if self.zone != 576 || r.bounds != [1, 4, 13, 43] || self.chunks.len() != 2
                || !self.north_flights.is_empty()
            {
                return Err("Celadon Gym needs HeartGold lands 316 and 374".into());
            }
            self.rows[5][7] = Cell::Auto(StairsNorth);
        }
        if r.hgss_elevator && (r.bounds != [1, 3, 5, 4] || self.chunks.len() != 1
            || self.warps.len() != 1 || self.warps[0].at != [3, 6] || !self.warps[0].dynamic_exit)
        {
            return Err("HeartGold elevator needs land 372 and a shared south exit".into());
        }
        if r.name_rater && (self.zone != 499 || r.bounds != [1, 3, 9, 6]
            || self.chunks.len() != 1 || !self.north_flights.is_empty())
        {
            return Err("Name Rater's House needs HeartGold land 280".into());
        }
        if r.silph_lobby && (self.zone != 481 || r.bounds != [1, 2, 23, 13]
            || self.chunks.len() != 2 || !self.north_flights.is_empty())
        {
            return Err("Silph lobby needs HeartGold land 303".into());
        }
        if r.saffron_gym {
            if self.zone != 477 || r.bounds != [1, 3, 29, 26] || self.chunks.len() != 1
                || !self.north_flights.is_empty()
            {
                return Err("Saffron Gym needs HeartGold land 314".into());
            }
            self.rows[16][15] = Cell::Auto(StairsNorth);
        }
        if let Some(walls) = &r.partitions {
            if walls.inset && (walls.railings || walls.tall || walls.pillars) {
                return Err("Only low solid partitions support inset".into());
            }
            if walls.railings && (walls.tall || walls.pillars || walls.bounds.iter().any(|b| b[2] != 1)) {
                return Err("Railings require single-column runs without pillars".into());
            }
            for &[a, b, width, depth] in &walls.bounds {
                if width == 0
                    || depth == 0
                    || width > w
                    || depth > h
                    || a < x
                    || b < z
                    || a - x > w - width
                    || b - z > h - depth
                {
                    return Err("Low wall outside the room or empty".into());
                }
                for row in &mut self.rows[b..b + depth] {
                    row[a..a + width].fill(Cell::Auto(Blocked));
                }
            }
        }
        for &[a, b, width, depth] in &r.cutouts {
            if width == 0
                || depth == 0
                || a < x
                || b < z
                || a.saturating_add(width) > x + w
                || b.saturating_add(depth) > z + h
            {
                return Err("Cutout outside the room or empty".into());
            }
            for row in &mut self.rows[b..b + depth] {
                for cell in &mut row[a..a + width] {
                    if cell.terrain() != Grass {
                        return Err("Cutout overlaps a partition".into());
                    }
                    *cell = Cell::Auto(Blocked);
                }
            }
        }
        if let Some(tomb) = &r.tomb {
            if r.floor != "km_basalt"
                || !matches!(r.wall.as_str(), "km_basalt" | "hg_i_dark")
                || r.partitions.is_some()
            {
                return Err("The tomb requires a basalt room without partitions".into());
            }
            for &[a, b, width, depth] in &tomb.lava {
                if width == 0
                    || depth == 0
                    || a < x
                    || b < z
                    || a.saturating_add(width) > x + w
                    || b.saturating_add(depth) > z + h
                {
                    return Err("Lava flow outside the room".into());
                }
                for row in &mut self.rows[b..b + depth] {
                    for cell in &mut row[a..a + width] {
                        if cell.terrain() != Grass {
                            return Err("Lava flows overlap or extend beyond the floor".into());
                        }
                        *cell = Cell::Painted {
                            terrain: Blocked,
                            texture: r.floor.clone(),
                        };
                    }
                }
            }
            for &[left, right, row] in &tomb.ribs {
                if right.saturating_sub(left) < 6 {
                    return Err("Passage between the ribs is too narrow".into());
                }
                for col in [left, right] {
                    if self
                        .rows
                        .get(row)
                        .and_then(|r| r.get(col))
                        .and_then(Cell::texture)
                        != Some("km_basalt")
                    {
                        return Err("The ribs must rise above the lava".into());
                    }
                }
            }
            for &[a, b] in &tomb.braziers {
                if self.rows.get(b).and_then(|r| r.get(a)).map(Cell::terrain) != Some(Grass) {
                    return Err("Brazier outside the open floor".into());
                }
                self.rows[b][a] = Cell::Auto(Blocked);
            }
        }
        for &[left, right, row] in &r.pipes {
            if left < x
                || right >= x + w
                || right <= left
                || right - left < 3
                || !(z..z + h).contains(&row)
            {
                return Err("Pipe outside the room or too short for fittings".into());
            }
        }
        for &[a, b, width, depth] in &r.pools {
            if width == 0
                || depth == 0
                || a < x
                || b < z
                || a.saturating_add(width) > x + w
                || b.saturating_add(depth) > z + h
            {
                return Err("Pool outside the room or empty".into());
            }
            for row in &mut self.rows[b..b + depth] {
                for cell in &mut row[a..a + width] {
                    if cell.terrain() != Grass {
                        return Err("Overlapping pools".into());
                    }
                    *cell = Cell::Auto(Water);
                }
            }
        }
        for &[a, b] in &r.pool_ladders {
            if r.floor != btx::POOL
                || b <= z
                || b >= z + h - 1
                || a < x
                || a >= x + w
                || self.rows[b][a].terrain() != Water
                || !matches!(
                    (self.rows[b - 1][a].terrain(), self.rows[b + 1][a].terrain()),
                    (Water, Grass) | (Grass, Water)
                )
            {
                return Err("Ladder outside the pool edge".into());
            }
        }
        let mut positions = std::collections::BTreeSet::new();
        for &[a, b] in &r.shrubs {
            if a >= stride || b >= height || self.rows[b][a].terrain() != Grass {
                return Err(format!("Invalid or overlapping bush at ({a}, {b})").into());
            }
            self.rows[b][a] = Cell::Auto(Shrub);
        }
        for item in &r.decor {
            use DecorKind::*;
            let [a, b] = item.at;
            let supported = match item.kind {
                FloorBooks => a < stride && b < height && self.rows[b][a].terrain() != Blocked,
                Books => r.book_height(item.at, &self.props).is_some(),
            };
            if !supported || !positions.insert(item.at) {
                return Err(format!("Missing support or overlapping decor at ({a}, {b})").into());
            }
        }
        for &[a, b] in &r.binoculars {
            if a >= stride
                || b >= height
                || self.rows[b][a].terrain() != Grass
                || !positions.insert([a, b])
            {
                return Err(format!("Invalid or overlapping binoculars at ({a}, {b})").into());
            }
        }
        for grave in &r.graves {
            let [a, b] = grave.at;
            if a >= stride
                || b >= height
                || self.rows[b][a].terrain() != Grass
                || !positions.insert(grave.at)
            {
                return Err(format!("Invalid or overlapping grave at ({a}, {b})").into());
            }
        }
        for panel in &r.panels {
            let [a, b] = panel.at;
            if a >= stride
                || b >= height
                || self.rows[b][a].terrain() != Grass
                || matches!(panel.kind, PanelKind::Floor(11..) | PanelKind::WallFloor(11..))
                || (matches!(panel.kind, PanelKind::WallFloor(_)) && r.back_row(a) != Some(b))
                || !positions.insert(panel.at)
            {
                return Err(format!("Invalid or overlapping tile at ({a}, {b})").into());
            }
        }
        // Paint the existing floor cells. Solid partitions, cutouts and water
        // keep their own geometry. No second surface or collision is added.
        for region in &r.floor_regions {
            let [a, b, width, depth] = region.bounds;
            if width == 0
                || depth == 0
                || a < x
                || b < z
                || a.saturating_add(width) > x + w
                || b.saturating_add(depth) > z + h
                || r.floor == btx::POOL
            {
                return Err("Invalid floor area or conflict with pool".into());
            }
            for row in &mut self.rows[b..b + depth] {
                for cell in &mut row[a..a + width] {
                    let terrain = cell.terrain();
                    if !matches!(terrain, Blocked | Water) {
                        *cell = Cell::Painted {
                            terrain,
                            texture: region.texture.clone(),
                        };
                    }
                }
            }
        }
        Ok(())
    }

    fn blank() -> Self {
        let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
        for row in &mut rows {
            row[0] = Cell::Auto(Blocked);
            row[31] = Cell::Auto(Blocked);
        }
        rows[0].fill(Cell::Auto(Blocked));
        rows[31].fill(Cell::Auto(Blocked));
        Self {
            trees: None,
            grass_encounters: None,
            surf_encounters: None,
            spot_encounters: None,
            ripple_encounters: None,
            ripple_fishing: None,
            bridge_shadows: false,
            nugget_bridge: false,
            fishing_encounters: None,
            rod_encounters: BTreeMap::new(),
            floor_encounters: false,
            camera: None,
            music: None,
            ring_road: None,
            mall: None,
            double_gate: None,
            north_flights: vec![],
            relief: None,
            hgss_land: None,
            ground: None,
            zone: ZONE,
            chunks: vec![CHUNK],
            north: None,
            north_offset: None,
            west: None,
            west_offset: None,
            west_trees: Vec::new(),
            forest_edges: false,
            pass_margin: None,
            scenery: Vec::new(),
            details: vec![],
            cycling_road: false,
            surfable: false,
            ice_cave: false,
            cave_palette: None,
            south: None,
            north_approach: Vec::new(),
            room: None,
            pokemon_center: false,
            warps: vec![],
            npcs: vec![],
            actor_sheets: BTreeMap::new(),
            hgss_animations: BTreeMap::new(),
            name: "Village".into(),
            spawn: [16, 16],
            surfable_water: false,
            surf_channel: None,
            shore_landings: Vec::new(),
            neutral_grass: Vec::new(),
            closed_after_import: Vec::new(),
            rows,
            props: Vec::new(),
        }
    }

    fn pewter_gym(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.pewter_gym)
    }

    fn saffron_gym(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.saffron_gym)
    }

    fn hgss_elevator(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.hgss_elevator)
    }

    fn silph_lobby(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.silph_lobby)
    }

    fn name_rater(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.name_rater)
    }

    fn celadon_gym(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.celadon_gym)
    }

    fn league_entrance(&self) -> bool {
        self.room.as_ref().is_some_and(|room| room.league_entrance)
    }

    fn league_land(&self) -> Option<usize> {
        self.room.as_ref()?.league_land
    }

    fn hgss_interior(&self) -> bool {
        self.hgss_elevator() || self.pewter_gym() || self.saffron_gym() || self.silph_lobby() || self.name_rater()
            || self.league_entrance() || self.celadon_gym() || self.league_land().is_some()
    }

    /// Ground height at the centre of a tile, once the relief is solved.
    fn level(&self, x: usize, z: usize) -> f32 {
        match &self.ground {
            Some(ground) => ground.level(x, z),
            None => self.tile_height(x, z) as f32,
        }
    }

    fn tile_height(&self, x: usize, z: usize) -> usize {
        if self.league_entrance() {
            // Land 241: two central flights and a lower landing west of the infirmary.
            return match z {
                0..=10 => 6,
                11..=13 if (10..13).contains(&x) => 16 - z,
                11..=16 => 3,
                17..=23 if x <= 2 => (23 - z).min(3),
                17..=19 if (10..13).contains(&x) => 19 - z,
                _ => 0,
            };
        }
        if self.league_land().is_some() {
            return 8usize.saturating_sub(z + 1).min(2);
        }
        if self.celadon_gym() {
            return if z < 5 { 2 } else { 1 };
        }
        if self.name_rater() {
            return 1;
        }
        if self.saffron_gym() {
            // The dais rises only within the middle chamber.
            return 1 + usize::from(x == 15 && matches!(z, 14 | 15));
        }
        if self.silph_lobby() {
            // The circular atrium sits one floor below the reception gallery.
            return if matches!((x, z), (8..=14, 8) | (6..=16, 9..=14) | (4..=18, 11..=12)) {
                1
            } else {
                2
            };
        }
        self.terrace_height(z)
    }

    fn terrace_height(&self, z: usize) -> usize {
        if self.north_flights.is_empty() {
            return 0;
        }
        1 + self.north_flights.iter().filter(|&&row| row > z).count()
    }

    fn validate(&self) -> Result<Vec<bool>> {
        for (&code, clips) in &self.hgss_animations {
            if !self.props.iter().any(|p| p.model == code) || packs::hgss(code).is_none() {
                return Err(format!("Missing HGSS prop {code} for animation").into());
            }
            nitro3d::clips(clips)?;
        }
        if self.cave_palette.is_some() && (self.ice_cave || self.room.is_some()) {
            return Err("cave_palette requires a non-ice cave".into());
        }
        if !self.north_flights.is_empty()
            && (self.rows.len() != 32
                || (self.room.is_some() && !self.pewter_gym())
                || self.north_flights.len() > 3
                || self.north_flights.windows(2).any(|p| p[0] >= p[1])
                || self
                    .north_flights
                    .iter()
                    .any(|&z| z >= 32 || z + self.terrace_height(z) > 32)
                || self.rows.iter().enumerate().any(|(z, row)| {
                    row.iter().any(|c| c.terrain() == StairsNorth)
                        != self.north_flights.contains(&z)
                }))
        {
            return Err("North stairs conflict with height maps".into());
        }
        scenery::validate(self)?;
        land::validate(self)?;
        if self.cycling_road && (self.zone != 539 || self.width() != 64 || self.rows.len() != 128) {
            return Err("Cycling Road needs the four paired HeartGold blocks".into());
        }
        self.encounters()?;
        if self.forest_edges
            && (self.room.is_some()
                || self.rows.len() != 32
                || self.rows.iter().any(|row| {
                    row.len() != 32 || row[0].terrain() != Blocked || row[31].terrain() != Blocked
                }))
        {
            return Err("Forest edges require a 32 × 32 outdoor map with blocked sides".into());
        }
        if let Some(road) = &self.ring_road {
            let [x, z] = road.center;
            let radius = road.radii[3] as usize;
            if self.room.is_some()
                || self.pokemon_center
                || road.radii.windows(2).any(|p| p[0] >= p[1])
                || road.crossing_half_width >= road.radii[0]
                || x < radius
                || z < radius
                || x.saturating_add(radius) > self.width()
                || z.saturating_add(radius) > self.rows.len()
            {
                return Err("Ring road out of bounds or invalid radii".into());
            }
        }
        if let Some([x, z]) = self.double_gate {
            if self.room.is_some()
                || x.saturating_add(6) > self.width()
                || z.saturating_add(11) > self.rows.len()
                || x % 32 + 6 > 32
                || z % 32 + 11 > 32
                || self.rows[z..z + 11].iter().any(|row| {
                    row.get(x..x + 6)
                        .is_none_or(|cells| cells.iter().any(|c| c.terrain() != Blocked))
                })
            {
                return Err(
                    "The double gate requires 6 × 11 blocked tiles in a single block".into(),
                );
            }
        }
        if let Some([x, z]) = self.mall {
            if self.room.is_some()
                || x < 17
                || z < 17
                || x.saturating_add(17) > self.width()
                || z.saturating_add(17) > self.rows.len()
            {
                return Err("Department store out of bounds".into());
            }
        }
        if let Some(camera) = &self.camera {
            camera.area(0, 0)?;
            let [x, z] = match *camera {
                FieldCamera::Orbit(center) | FieldCamera::Platform(center) => center,
                FieldCamera::Tilt([_, _, right, bottom]) => [right - 1, bottom - 1],
            };
            if z >= self.rows.len() || x >= self.width() {
                return Err("Camera target outside the map".into());
            }
            if self.pokemon_center || (self.room.is_some() && !matches!(camera, FieldCamera::Platform(_))) {
                return Err("Unsupported camera for this interior".into());
            }
        }
        if self.name.is_empty()
            || self.name.trim() != self.name
            || self.name.chars().any(char::is_control)
            || self.name.chars().count() > 32
        {
            return Err("Invalid name (1 to 32 characters)".into());
        }
        let height = self.rows.len();
        let stride = self.width();
        if stride == 0
            || !stride.is_multiple_of(32)
            || !height.is_multiple_of(32)
            || !(1..=30).contains(&self.chunks.len())
            || (height / 32) * (stride / 32) != self.chunks.len()
            || self.rows.iter().any(|r| r.len() != stride)
        {
            return Err("Each block must have 32 rows of 32 tiles".into());
        }
        if self.north_offset.is_some() && self.north.is_none() {
            return Err("Offset without a northern neighbor".into());
        }
        // Zero reserves a hole for a neighbouring zone in a non-rectangular plan.
        for (i, &id) in self.chunks.iter().enumerate() {
            if id != 0 {
                continue;
            }
            let [x, z] = self.block_origin(i, 0);
            if self.rows[z..z + 32]
                .iter()
                .any(|row| row[x..x + 32].iter().any(|c| *c != Cell::Auto(Blocked)))
            {
                return Err("A missing block must be fully blocked".into());
            }
        }
        let mut blocked = vec![false; height * stride];
        let mut mark = |x: usize, z: usize| -> Result<()> {
            if x >= stride || z >= height {
                return Err(format!("Outside the map at ({x}, {z})").into());
            }
            if std::mem::replace(&mut blocked[z * stride + x], true) {
                return Err(format!("Overlap at ({x}, {z})").into());
            }
            Ok(())
        };
        for (z, row) in self.rows.iter().enumerate() {
            for (x, tile) in row.iter().enumerate() {
                if tile.terrain() == LeagueArch
                    && (x + 4 >= stride
                        || row[x + 4].terrain() != LeagueWall
                        || row[x + 1..x + 4]
                            .iter()
                            .any(|c| !matches!(c.terrain(), Grass | PathTile | Water)))
                {
                    return Err(format!("Arch without a three-tile passage at ({x}, {z})").into());
                }
                match tile.terrain() {
                    BridgeEw | Grass | BridgeTile | PathTile | Flowers | TallGrass | CaveFloor
                    | Plateau | Stairs | StairsNorth | CavePlateau | CaveSwitch | CavePit | Snow
                    | Climb => {}
                    Water if self.surfable => {}
                    LeagueWall | LeagueArch | StonePost | SeaRock | BowNorth | BowSouth
                    | Deckhouse | Water | Waterfall | Fence | Hedge | Shrub | WestLedge | EastLedge | Cliff
                    | UpperCliff | Terrace | CliffEntrance | CaveWall | CaveRim | CaveRock | LadderUp
                    | LadderDown | CaveLadderDown | CaveLadderUp | Blocked | PlateauEdge
                    | Ledge | PathLedge => mark(x, z)?,
                    Tree | ForestTree | Cave => {
                        let (width, depth) = match tile.terrain() {
                            Cave => (8, 6),
                            ForestTree => (3, 2),
                            _ => (2, 2),
                        };
                        for dz in 0..depth {
                            for dx in 0..width {
                                mark(x + dx, z + dz)?
                            }
                        }
                    }
                }
            }
        }
        if let Some(room) = &self.room {
            for item in &room.decor {
                if matches!(item.kind, DecorKind::FloorBooks) {
                    mark(item.at[0], item.at[1])?;
                }
            }
            for fixture in &room.arcade {
                let [x, z, w, h] = fixture.bounds();
                if x >= stride || z >= height {
                    return Err("Arcade fixture outside the map".into());
                }
                if matches!(fixture, Arcade::Poster(_)) {
                    let [left, back, width, _] = room.bounds;
                    if z + 1 != back || x <= left || x + 1 >= left + width {
                        return Err("Casino poster must fit on the north wall".into());
                    }
                }
                for row in z..z + h {
                    for col in x..x + w {
                        mark(col, row)?;
                    }
                }
            }
            for &[x, z] in room.invisible_walls.iter().chain(&room.binoculars) {
                mark(x, z)?;
            }
            for &[x, z] in &room.rubble {
                mark(x, z)?;
            }
            for grave in &room.graves {
                mark(grave.at[0], grave.at[1])?;
            }
            for panel in &room.panels {
                if matches!(panel.kind, PanelKind::Floor(_)) {
                    mark(panel.at[0], panel.at[1])?;
                }
            }
        }
        for p in &self.props {
            let [x, z, w, d] = p.bounds;
            // Side stairs occupy two tiles along the flight, one across.
            // Keep the passage and the mesh on that same row.
            if p.mirrored_stair && (!matches!(p.model, 32771 | 32772) || p.rotation().rem_euclid(360.) != 0.) {
                return Err(format!("Invalid mirrored staircase at ({x}, {z})").into());
            }
            if p.side_stair() {
                let east = (p.model == 32771) != p.mirrored_stair;
                if [w, d] != [2, 1]
                    || p.at[1] != z as f32 + 0.5
                    || !self.warps.iter().any(|warp| {
                        use events::Kind::*;
                        warp.at == [x + usize::from(!east), z]
                            && match (p.model, p.mirrored_stair) {
                                (32771, true) => warp.kind == PadLeft,
                                (32772, true) => warp.kind == DownEast,
                                (32771, false) => matches!(warp.kind, Up | PadRight),
                                _ => matches!(warp.kind, Down | PadLeft),
                            }
                    })
                {
                    return Err(format!("Misaligned side stairs at ({x}, {z})").into());
                }
            }
            // A wall-mounted prop can sit behind the first collision row.
            let min_z = if self.room.as_ref().is_some_and(|r| r.back_row(p.at[0] as usize) == Some(z)) {
                (z as f32 - mesh::WALL_INSET).max(0.)
            } else {
                z as f32
            };
            // A distant view belongs to the nearest block of its map.
            if p.passable && self.hgss_land.is_some() && x < stride && z < height {
                continue;
            }
            if w == 0
                || d == 0
                || w > stride
                || d > height
                || x > stride - w
                || z > height - d
                || !(x as f32..(x + w) as f32).contains(&p.at[0])
                || !(min_z..(z + d) as f32).contains(&p.at[1])
            {
                return Err(format!("Invalid footprint for model {}", p.model).into());
            }
            // The wall already closes the tile of a recessed door.
            if p.passable || self.wall_door(p) {
                continue;
            }
            for row in z..z + d {
                for col in x..x + w {
                    // Only the museum portico projects two tiles beyond the wings.
                    if p.model == 0xc000 + 293 && row + 2 >= z + d
                        && col.abs_diff(x + w / 2) > 1
                    {
                        continue;
                    }
                    // Water is already closed to walkers in this mode.
                    if self.surfable_water
                        && self.rows.get(row).and_then(|r| r.get(col)).is_some_and(|c| c.terrain() == Water)
                    {
                        continue;
                    }
                    mark(col, row)?
                }
            }
        }
        // The wings may stand against scenery that already closes these tiles.
        for row in 0..height {
            for col in 0..stride {
                blocked[row * stride + col] |= self.center_wing(col, row);
            }
        }
        let [x, z] = self.spawn;
        if x >= stride || z >= height || blocked[z * stride + x] {
            return Err("Spawn point blocked or outside the map".into());
        }
        // Count inaccessible pockets without rejecting intentionally enclosed gardens.
        if let Some([x, z, w, h]) = self.surf_channel {
            if self.surfable
                || self.surfable_water
                || x == 0
                || z == 0
                || w == 0
                || h == 0
                || w >= stride.saturating_sub(x)
                || h >= height.saturating_sub(z)
                || (z..z + h).any(|b| (x..x + w).any(|a| self.rows[b][a].terrain() != Water))
            {
                return Err("The Surf channel must stay inside a body of water.".into());
            }
        }
        for &[x, z] in &self.neutral_grass {
            if x >= stride
                || z >= height
                || blocked[z * stride + x]
                || self.rows[z][x].terrain() != Grass
            {
                return Err(format!("Neutral flags outside open grass at ({x}, {z})").into());
            }
        }
        let mut visited = blocked.clone();
        let mut occupied = std::collections::BTreeSet::new();
        for n in &self.npcs {
            let [x, z] = n.at;
            let on_furniture = n.elevation > 0.
                && self.props.iter().any(|p| {
                    let [a, b, w, d] = p.bounds;
                    !p.passable && (a..a + w).contains(&x) && (b..b + d).contains(&z)
                });
            if (n.sprite >= 799 && !packs::added_sprite(n.sprite))
                || x >= stride
                || z >= height
                || !(0.0..32768.0).contains(&n.elevation)
                || (n.elevation > 0. && !on_furniture)
                || (n.on_blocked && !blocked[z * stride + x])
                || (n.elevation == 0.
                    && !n.on_blocked
                    && blocked[z * stride + x]
                    && !(matches!(n.sprite, 40 | 41 | 12577 | 12578) && self.rows[z][x].terrain() == Water))
                || n.at == self.spawn
                || !occupied.insert(n.at)
            {
                return Err(format!("Invalid NPC at ({x}, {z})").into());
            }
            visited[z * stride + x] = true;
        }
        let mut stack = vec![(x, z)];
        for &[a, b] in &self.shore_landings {
            if a >= stride
                || b >= height
                || visited[b * stride + a]
                || ![
                    (a.wrapping_sub(1), b),
                    (a + 1, b),
                    (a, b.wrapping_sub(1)),
                    (a, b + 1),
                ]
                .iter()
                .any(|&(u, v)| u < stride && v < height && self.rows[v][u].terrain() == Water)
            {
                return Err(format!("Invalid dock at ({a}, {b})").into());
            }
            stack.push((a, b));
        }
        // A southern connection can lead into a separate section of a route.
        if self.south.is_some() {
            stack.extend((0..stride).map(|x| (x, height - 1)));
        }
        // Route 28 holds a sector that only Mt. Silver opens onto.
        if self.hgss_land.is_some() && self.west.is_some() {
            stack.extend((0..height).map(|z| (0, z)));
        }
        // Separate wings and enclosed gardens can have independent entrances.
        for w in self.warps.iter().filter(|w| w.kind == events::Kind::Exit) {
            let [left, row] = w.at;
            if row > 0
                && row < height
                && w.width <= stride
                && left < stride
                && left <= stride - w.width
            {
                stack.push((left + w.width / 2, row - 1));
            }
        }
        // Each gallery can be entered independently from a different floor.
        for w in &self.warps {
            let [x, z] = w.at;
            if x < stride && z < height {
                // An isolated wing may only be reachable by elevator.
                let lift = w.kind == events::Kind::Door && self.props.iter().any(|p| {
                    p.model == 53311 && p.bounds == [x, z, 1, 1]
                });
                if self.room.is_some()
                    && w.to[0] != self.zone
                    && (lift || matches!(
                        w.kind,
                        events::Kind::Up
                            | events::Kind::Down
                            | events::Kind::DownEast
                            | events::Kind::StairsNorth
                            | events::Kind::StairsSouth
                    ))
                {
                    let (dx, dz) = w.kind.approach();
                    let a = x.wrapping_add_signed(dx);
                    let b = z.wrapping_add_signed(dz);
                    if a < stride && b < height {
                        stack.push((a, b));
                    }
                }
                match (self.rows[z][x].terrain(), w.kind) {
                    (
                        LadderUp | CaveLadderDown | CaveLadderUp | LadderDown,
                        events::Kind::Ladder | events::Kind::LadderExit,
                    ) => {
                        // Reserve the ladder against overlapping props, then open it for walking.
                        if ![(1, 0), (-1, 0), (0, 1), (0, -1)]
                            .into_iter()
                            .any(|(dx, dz)| {
                                let a = x.wrapping_add_signed(dx);
                                let b = z.wrapping_add_signed(dz);
                                a < stride
                                    && b < height
                                    && !blocked[b * stride + a]
                                    && !occupied.contains(&[a, b])
                            })
                        {
                            return Err(format!("Unreachable ladder at ({x}, {z})").into());
                        }
                        blocked[z * stride + x] = false;
                        visited[z * stride + x] = false;
                        stack.push((x, z));
                    }
                    // A cave can be the only way into a separate outdoor sector.
                    (CliffEntrance, events::Kind::Door) if z + 1 < height => stack.push((x, z + 1)),
                    (CaveFloor | Grass, events::Kind::Landing) => stack.push((x, z)),
                    (LadderUp | LadderDown | CaveLadderUp | CaveLadderDown, _) => {
                        return Err(format!("The ladder at ({x}, {z}) needs a `ladder` or `ladder_exit` warp").into())
                    }
                    _ => {}
                }
            }
        }
        for w in &self.warps {
            let [x, z] = w.at;
            if w.kind.is_mat() && x < stride && z < height {
                stack.push((x, z));
            }
        }
        // A pad uses a directional field transition without a stairwell in the floor.
        let landing = |w: &events::Warp| {
            let [x, z] = w.at;
            match w.kind {
                events::Kind::PadDown if x < stride && z > 0 && z < height => Some((x, z - 1)),
                events::Kind::PadUp if x < stride && z < height - 1 => Some((x, z + 1)),
                events::Kind::PadRight if x > 0 && x < stride && z < height => Some((x - 1, z)),
                events::Kind::PadLeft if x < stride - 1 && z < height => Some((x + 1, z)),
                _ => None,
            }
        };
        let mut pads = std::collections::BTreeMap::<_, Vec<_>>::new();
        for w in &self.warps {
            if let Some(from) = landing(w) {
                if w.to[0] != self.zone {
                    stack.push(from);
                } else if let Some(to) = self.warps.get(w.to[1]).and_then(landing) {
                    pads.entry(from).or_default().push(to);
                }
            }
        }
        let flood = |visited: &mut [bool], stack: &mut Vec<(usize, usize)>| {
            while let Some((x, z)) = stack.pop() {
                if std::mem::replace(&mut visited[z * stride + x], true) {
                    continue;
                }
                if let Some(destinations) = pads.get(&(x, z)) {
                    stack.extend(destinations);
                }
                if x > 0 {
                    stack.push((x - 1, z))
                }
                if x + 1 < stride {
                    stack.push((x + 1, z))
                }
                if z > 0 {
                    stack.push((x, z - 1))
                }
                if x >= 2 && self.rows[z][x - 1].terrain() == WestLedge {
                    stack.push((x - 2, z));
                }
                if x + 2 < stride && self.rows[z][x + 1].terrain() == EastLedge {
                    stack.push((x + 2, z));
                }
                if z + 2 < height && matches!(self.rows[z + 1][x].terrain(), Ledge | PathLedge) {
                    stack.push((x, z + 2));
                }
                if z + 1 < height {
                    stack.push((x, z + 1))
                }
            }
        };
        flood(&mut visited, &mut stack);
        for w in &self.warps {
            use events::Kind::*;
            let [left, z] = w.at;
            if w.width == 0
                || w.width > stride
                || left > stride - w.width
                || match w.kind {
                    StairsNorth | StairsSouth => w.width != 2,
                    Door | Exit => false,
                    _ => w.width != 1,
                }
            {
                return Err("Invalid warp width".into());
            }
            for x in left..left + w.width {
                // A doorstep stays open and can also be entered from its sides.
                let (dx, dz) = if w.kind.is_mat() { (0, 0) } else { w.kind.approach() };
                let (a, b) = (
                    x.checked_add_signed(dx).unwrap_or(stride),
                    z.checked_add_signed(dz).unwrap_or(height),
                );
                if x >= stride
                    || z >= height
                    || a >= stride
                    || b >= height
                    || blocked[z * stride + x]
                        == matches!(w.kind, Exit | Ladder | LadderExit | Fall | Landing | MatNorth | MatSouth | MatEast | MatWest)
                    || blocked[b * stride + a]
                    || !visited[b * stride + a]
                    || occupied.contains(&[a, b])
                    || !occupied.insert([x, z])
                {
                    return Err(format!("Unreachable warp at ({x}, {z})").into());
                }
            }
        }
        let unreachable = visited.iter().filter(|v| !**v).count();
        if self.pokemon_center {
            // The native floor has isolated staff positions behind the counters.
            for (x, z) in [(7, 12), (9, 16), (9, 18)] {
                if blocked[z * stride + x] || !visited[z * stride + x] {
                    return Err("Unreachable Pokémon Center counter".into());
                }
            }
        } else if unreachable > 0 {
            // Open allowed water in a separate pass for diagnostics.
            // Legacy surfable plans already include navigable water there.
            let mut travel = visited.clone();
            if self.surfable_water || self.surf_channel.is_some() {
                for (i, cell) in self.rows.iter().flatten().enumerate() {
                    if cell.terrain() == Water
                        && self.can_surf(i % stride, i / stride)
                        && !occupied.contains(&[i % stride, i / stride])
                    {
                        travel[i] = false;
                    } else if visited[i]
                        && !blocked[i]
                        && !occupied.contains(&[i % stride, i / stride])
                    {
                        travel[i] = false;
                        stack.push((i % stride, i / stride));
                    }
                }
                flood(&mut travel, &mut stack);
            }
            // Stable component IDs let the atlas check detect a new isolated
            // tile even when another disconnected patch disappears.
            let mut isolated = vec![false; visited.len()];
            let mut surf = 0;
            for (i, &seen) in visited.iter().enumerate() {
                if !seen && travel[i] {
                    surf += 1;
                }
                isolated[i] = !seen && !travel[i];
            }
            if surf > 0 {
                eprintln!(
                    "Surf · zone {} · {} open tiles reachable by water",
                    self.zone, surf
                );
            }
            for start in 0..isolated.len() {
                if !isolated[start] {
                    continue;
                }
                let mut component = Vec::new();
                stack.push((start % stride, start / stride));
                while let Some((x, z)) = stack.pop() {
                    if x >= stride || z >= height || !std::mem::take(&mut isolated[z * stride + x])
                    {
                        continue;
                    }
                    component.push([x, z]);
                    stack.extend([
                        (x.wrapping_sub(1), z),
                        (x + 1, z),
                        (x, z.wrapping_sub(1)),
                        (x, z + 1),
                    ]);
                }
                component.sort_unstable();
                use sha2::{Digest, Sha256};
                let hash = format!("{:x}", Sha256::digest(serde_json::to_vec(&component)?));
                let water = component
                    .iter()
                    .filter(|&&[x, z]| self.rows[z][x].terrain() == Water)
                    .count();
                eprintln!(
                    "Island · zone {} · land {} · water {} · ({},{}) · {}",
                    self.zone,
                    component.len() - water,
                    water,
                    start % stride,
                    start / stride,
                    &hash[..12]
                );
            }
        }
        Ok(blocked)
    }
}

/// Write the blocks that `closed_tiles.c` builds on the client.
/// The imported blocks in `mod` keep their distributed tiles.
fn generated_blocks(plans: &BTreeMap<usize, Plan>, dir: &Path) -> Result<()> {
    for plan in plans.values().filter(|p| !p.closed_after_import.is_empty()) {
        for (index, chunk) in plan.chunks.iter().enumerate() {
            let [left, top] = plan.block_origin(index, 0);
            let tiles: Vec<_> = plan.closed_after_import.iter()
                .filter(|[x, z]| x / 32 == left / 32 && z / 32 == top / 32)
                .map(|[x, z]| z % 32 * 32 + x % 32)
                .collect();
            if tiles.is_empty() {
                continue;
            }
            let name = format!("a/0/0/8/{chunk}");
            let mut block = fs::read(dir.join("mod").join(&name))?;
            let grid = u32::from_le_bytes(block[8..12].try_into()?) as usize + 4;
            for tile in tiles {
                block[grid + tile * 8 + 4..grid + tile * 8 + 8].copy_from_slice(&[0, 0, 1, 0]);
            }
            let path = dir.join("generated").join(name);
            fs::create_dir_all(path.parent().unwrap())?;
            save(&path, &block)?;
        }
    }
    Ok(())
}

fn save(path: &Path, bytes: &[u8]) -> Result<()> {
    fs::File::create_new(path)?.write_all(bytes)?;
    Ok(())
}

fn render(bridge: &Bridge, zone: usize, path: &Path) -> Result<()> {
    let opts = maprender::Options {
        px: 32,
        roofs: maprender::Roofs::All,
        ..Default::default()
    };
    let image = maprender::render(bridge, zone, &opts)?.image;
    save(path, &maprender::encode_png_fast(&image))
}

fn read_plans(path: &Path) -> Result<BTreeMap<usize, Plan>> {
    let files = if path.is_dir() {
        fs::read_dir(path)?
            .map(|entry| entry.map(|e| e.path()))
            .collect::<std::io::Result<Vec<_>>>()?
    } else {
        vec![path.to_owned()]
    };
    let mut plans = BTreeMap::new();
    let mut used = std::collections::BTreeSet::new();
    for file in files {
        if file.extension().is_none_or(|s| s != "json") {
            continue;
        }
        let mut plan: Plan = serde_json::from_slice(&fs::read(&file)?)
            .map_err(|e| format!("{} : {e}", file.display()))?;
        if plan.pokemon_center {
            if plan.room.is_some()
                || plan.north.is_some()
                || plan.west.is_some()
                || plan.south.is_some()
                || !plan.north_approach.is_empty()
                || !plan.rows.is_empty()
                || !plan.npcs.is_empty()
                || !plan.props.is_empty()
                || plan.chunks != [489]
                || !(1..=2).contains(&plan.warps.len())
                || plan.warps.get(1).is_some_and(|w| {
                    !matches!(
                        (w.kind, w.at, w.width),
                        (events::Kind::StairsNorth, [12, 6], 2) | (events::Kind::Up, [3, 8], 1)
                    )
                })
                || plan.warps[0].kind != events::Kind::Exit
                || plan.warps[0].at != [6, 19]
                || plan.warps[0].width != 3
            {
                return Err("Pokémon Center incompatible with the Black/White template".into());
            }
        }
        plan.expand_room()?;
        plan.recess_doors();
        if let Some(land) = &plan.hgss_land {
            plan.ground = Some(relief::Relief::imported(&plan.rows, &land.planes));
        }
        let zone = plan.zone;
        if zone < ZONE || zone - ZONE >= 1024 {
            return Err(format!("Invalid zone: {zone}").into());
        }
        for &id in plan
            .chunks
            .iter()
            .filter(|&&id| !plan.pokemon_center && id != 0)
        {
            if !(CHUNK..65535).contains(&id) || !used.insert(id) {
                return Err(format!("Invalid or duplicate block {id}").into());
            }
        }
        if plans.insert(zone, plan).is_some() {
            return Err(format!("Duplicate zone {zone}").into());
        }
    }
    Ok(plans)
}

// Keep the source maps independent. Only a sealed, unused strip can be
// replaced, and the compiled blocks still belong to their original zones.
fn join_approaches(plans: &mut BTreeMap<usize, Plan>) -> Result<()> {
    for id in plans.keys().copied().collect::<Vec<_>>() {
        let plan = &plans[&id];
        let count = plan.north_approach.len();
        if count == 0 {
            continue;
        }
        let north = plan.north.ok_or("Connection without a northern zone")?;
        let approach = plan.north_approach.clone();
        let other = plans
            .get_mut(&north)
            .ok_or_else(|| format!("Missing northern zone {north}"))?;
        let blocked = other.validate()?;
        let start = other
            .rows
            .len()
            .checked_sub(count)
            .ok_or("Connection too long")?;
        if approach.iter().any(|row| row.len() != other.width())
            || blocked[start * other.width()..].contains(&false)
            || other
                .props
                .iter()
                .any(|p| p.bounds[1] + p.bounds[3] > start)
            || other.rows[start..].iter().any(|r| {
                r.iter()
                    .any(|t| !matches!(t, Cell::Auto(Tree | ForestTree | Grass | Blocked)))
            })
            || (start > 0
                && other.rows[start - 1]
                    .iter()
                    .any(|t| matches!(t.terrain(), Tree | ForestTree)))
            || other.rows[start.saturating_sub(5)..start]
                .iter()
                .flatten()
                .any(|t| t.terrain() == Cave)
        {
            return Err(format!("Connection from {id} overlaps zone {north}").into());
        }
        other.rows[start..].clone_from_slice(&approach);
    }
    Ok(())
}

struct Layout {
    matrix: usize,
    origin_x: usize,
    origin_z: usize,
    rows: Arc<Vec<Row>>,
    bytes: Arc<Vec<u8>>,
}

// Mode 1 gives every block an owner. The field engine changes zone as the
// player crosses the boundary, without a warp. Plans keep local coordinates.
fn layouts(
    plans: &BTreeMap<usize, Plan>,
    collisions: &BTreeMap<usize, Vec<bool>>,
) -> Result<BTreeMap<usize, Layout>> {
    // A continuous sea route can cross the boundary while the player surfs.
    let crosses = |a: &Plan, i: usize, b: &Plan, j: usize| {
        (!collisions[&a.zone][i] && !collisions[&b.zone][j])
            || (a.surfable_water
                && b.surfable_water
                && a.rows[i / a.width()][i % a.width()].terrain() == Water
                && b.rows[j / b.width()][j % b.width()].terrain() == Water)
    };
    let mut above = BTreeMap::new();
    let mut south = BTreeMap::new();
    let mut east = BTreeMap::new();
    let mut east_dz = BTreeMap::new();
    for (&id, plan) in plans {
        let vertical = match (plan.north, plan.south) {
            (Some(north), None) => Some((north, id)),
            (None, Some(south)) => Some((id, south)),
            (None, None) => None,
            _ => return Err(format!("Two vertical connections for {id}").into()),
        };
        if let Some((north, below)) = vertical {
            let neighbor = plans
                .get(&north)
                .ok_or_else(|| format!("Missing northern zone {north} for {id}"))?;
            let lower = plans
                .get(&below)
                .ok_or_else(|| format!("Missing southern zone {below} for {id}"))?;
            if [neighbor, lower]
                .iter()
                .any(|p| p.room.is_some() || p.pokemon_center)
            {
                return Err("A room requires its own matrix".into());
            }
            if above.insert(below, north).is_some() || south.insert(north, below).is_some() {
                return Err(
                    format!("Duplicate vertical connection between {north} and {below}").into(),
                );
            }
            let shift = lower.north_offset.unwrap_or(0);
            if !(-30..=30).contains(&shift) {
                return Err("Offset outside matrix".into());
            }
            let start = neighbor.width() as i32 - lower.width() as i32 + shift * 32;
            let last = (neighbor.rows.len() - 1) * neighbor.width();
            if !(0..lower.width()).any(|x| {
                let other = (start + x as i32) as usize;
                other < neighbor.width() && crosses(lower, x, neighbor, last + other)
            }) {
                return Err(format!("Blocked passage between {below} and {north}").into());
            }
        }
        if plan.west.is_none() && (plan.west_offset.is_some() || !plan.west_trees.is_empty()) {
            return Err(format!("Settings without a western neighbor for {id}").into());
        }
        if let Some(west) = plan.west {
            let neighbor = plans
                .get(&west)
                .ok_or_else(|| format!("Missing western zone {west} for {id}"))?;
            if plan.room.is_some()
                || plan.pokemon_center
                || neighbor.room.is_some()
                || neighbor.pokemon_center
                || east.insert(west, id).is_some()
            {
                return Err(format!("Invalid western connection for {id}").into());
            }
            // The eastern plan starts on the last rows of its western
            // neighbour, continuing south if it is taller.
            let offset = match plan.west_offset {
                Some(n @ -30..=30) => n * 32,
                Some(_) => return Err(format!("Offset outside matrix for {id}").into()),
                None => neighbor.rows.len().saturating_sub(plan.rows.len()) as i32,
            };
            east_dz.insert(
                id,
                offset + plan.rows.len() as i32 - neighbor.rows.len() as i32,
            );
            if !(0..plan.rows.len()).any(|row| {
                let other = (offset + row as i32) as usize;
                other < neighbor.rows.len()
                    && crosses(
                        plan,
                        row * plan.width(),
                        neighbor,
                        (other + 1) * neighbor.width() - 1,
                    )
            }) {
                return Err(format!("Blocked passage between {west} and {id}").into());
            }
        }
    }
    let mut result = BTreeMap::new();
    for top in plans.values() {
        if result.contains_key(&top.zone) {
            continue;
        }
        // Traverse each connection in both directions. Two previously
        // independent matrices can meet at a corner (Routes 9 and 10).
        let mut pending = vec![(top.zone, None, 0, 0)];
        let mut corners = Vec::new();
        let mut seen = std::collections::BTreeSet::new();
        let (mut left, mut upper, mut right, mut lower) = (0, 0, 0, 0);
        while let Some((id, parent, x, z)) = pending.pop() {
            if !seen.insert(id) {
                return Err("Cycle in connections".into());
            }
            let plan = &plans[&id];
            left = left.min(x - plan.width() as i32);
            upper = upper.min(z - plan.rows.len() as i32);
            right = right.max(x);
            lower = lower.max(z);
            corners.push((id, x, z));
            let mut visit = |next, x, z| {
                if Some(next) != parent {
                    pending.push((next, Some(id), x, z));
                }
            };
            if let Some(&next) = above.get(&id) {
                visit(
                    next,
                    x - plan.north_offset.unwrap_or(0) * 32,
                    z - plan.rows.len() as i32,
                );
            }
            if let Some(&next) = south.get(&id) {
                visit(
                    next,
                    x + plans[&next].north_offset.unwrap_or(0) * 32,
                    z + plans[&next].rows.len() as i32,
                );
            }
            if let Some(&next) = east.get(&id) {
                visit(next, x + plans[&next].width() as i32, z + east_dz[&next]);
            }
            if let Some(next) = plan.west {
                visit(next, x - plan.width() as i32, z - east_dz[&id]);
            }
        }
        let shared = corners.len() > 1;
        let width = (right - left) as usize;
        let height = (lower - upper) as usize;
        let columns = width / 32;
        if columns > 30 || height / 32 > 30 {
            return Err("Matrix exceeds 30 × 30 blocks".into());
        }
        let mut rows = vec![vec![Cell::Auto(Blocked); width]; height];
        let mut cells = vec![u32::MAX; columns * (height / 32)];
        let mut owners = cells.clone();
        let mut origins = Vec::new();
        for (id, x, z) in corners {
            let plan = &plans[&id];
            let x = (x - left) as usize - plan.width();
            let z = (z - upper) as usize - plan.rows.len();
            origins.push((id, x, z));
            let stride = plan.width() / 32;
            for (i, &chunk) in plan.chunks.iter().enumerate() {
                if chunk == 0 {
                    continue;
                }
                let dx = i % stride * 32;
                let dz = i / stride * 32;
                for row in dz..dz + 32 {
                    rows[z + row][x + dx..x + dx + 32]
                        .clone_from_slice(&plan.rows[row][dx..dx + 32]);
                }
                let at = (z / 32 + i / stride) * columns + x / 32 + i % stride;
                if owners[at] != u32::MAX {
                    return Err(format!("Overlap with zone {id}").into());
                }
                cells[at] = chunk as u32;
                owners[at] = id as u32;
            }
        }
        scenery::fill_voids(plans, &origins, &cells, &mut rows)?;
        // The shared grid can represent a tree spanning two plans. Both
        // plans must already block the trunk and both tiles under its crown.
        for &(id, x, z) in &origins {
            let plan = &plans[&id];
            let mut used = std::collections::BTreeSet::new();
            for &row in &plan.west_trees {
                if row >= plan.rows.len() - 1
                    || !(row..=row + 1).all(|r| {
                        used.insert(r)
                            && rows[z + r][x - 1] == Cell::Auto(Blocked)
                            && rows[z + r][x] == Cell::Auto(Blocked)
                    })
                {
                    return Err(format!("Invalid western tree in {id}, row {row}").into());
                }
                rows[z + row][x - 1] = Cell::Auto(Tree);
            }
        }
        let mut bytes = vec![
            shared as u8,
            0,
            0,
            0,
            columns as u8,
            0,
            (cells.len() / columns) as u8,
            0,
        ];
        bytes.extend(cells.into_iter().flat_map(u32::to_le_bytes));
        if shared {
            bytes.extend(owners.into_iter().flat_map(u32::to_le_bytes));
        }
        let matrix = MATRIX + (origins.iter().map(|p| p.0).min().unwrap() - ZONE);
        let rows = Arc::new(rows);
        let bytes = Arc::new(bytes);
        for (zone, origin_x, origin_z) in origins {
            result.insert(
                zone,
                Layout {
                    matrix,
                    origin_x,
                    origin_z,
                    rows: rows.clone(),
                    bytes: bytes.clone(),
                },
            );
        }
    }
    Ok(result)
}

fn compile(
    b: &Bridge,
    plans: &BTreeMap<usize, Plan>,
    collisions: &BTreeMap<usize, Vec<bool>>,
    layouts: &BTreeMap<usize, Layout>,
    atlas: &Atlas,
    resources: &packs::Resources,
    dir: &Path,
    previews: bool,
) -> Result<()> {
    let project = Arc::new(Project::create(&dir.join("mod"), "Kanto", None)?);
    let mut headers = b.member(Member { arc: 12, index: 0 })?;
    if headers.len() != 427 * 48
        || b.base_archive(8)?.len() != CHUNK
        || b.base_archive(9)?.len() != MATRIX
        || b.base_archive(125)?.len() != ZONE
        || b.base_archive(57)?.len() != 899
    {
        return Err("Archive layout incompatible with the Black/White profile".into());
    }
    let bank = b.member(Member { arc: 2, index: 89 })?;
    let first_name = u16::from_le_bytes(bank[2..4].try_into()?) as usize;
    let mut names = BTreeMap::new();
    let mut zones = Vec::new();
    let mut next_encounter = b.base_archive(126)?.len();
    let mut next_camera = b.base_archive(108)?.len();
    let mut next_spiral = next_camera + plans.values().filter(|p| p.camera.is_some()).count();
    let mut orbit_setting = 0;
    let mut bow_setting = None;
    let mut settings = b.member(Member { arc: 60, index: 0 })?;
    if plans.values().any(|p| p.props.iter().any(|m| p.shape(m) == packs::Shape::Promenade)) {
        let slot = settings.len() / 44;
        if slot == 0 || slot >= 128 || settings.len() % 44 != 0 { return Err("Invalid camera bank".into()); }
        let mut view = settings[..44].to_vec();
        bow_setting = Some(slot as u16);
        view[..4].copy_from_slice(&158i32.to_le_bytes());
        view[4..8].copy_from_slice(&2430i32.to_le_bytes());
        view[18..20].copy_from_slice(&3500u16.to_le_bytes());
        view[24..28].copy_from_slice(&(3000i32 * 4096).to_le_bytes());
        view[36..40].copy_from_slice(&(22i32 * 4096).to_le_bytes());
        settings.extend(view);
    }
    if plans
        .values()
        .any(|plan| matches!(plan.camera, Some(FieldCamera::Orbit(_))))
    {
        // Append one perspective preset. Keep all original camera IDs intact.
        let size = 44;
        if settings.len() % size != 0 || !(1..128).contains(&(settings.len() / size)) {
            return Err("Incompatible camera bank".into());
        }
        orbit_setting = (settings.len() / size) as u16;
        let mut record = settings[..size].to_vec();
        record[0..4].copy_from_slice(&390i32.to_le_bytes());
        record[4..8].copy_from_slice(&5461i32.to_le_bytes()); // 30 degrees down
        record[18..20].copy_from_slice(&2900u16.to_le_bytes()); // 32 degree field of view
        record[36..40].copy_from_slice(&(52i32 * 4096).to_le_bytes());
        settings.extend(record);
    }
    if bow_setting.is_some() || orbit_setting != 0 {
        project.write_member(60, 0, &settings)?;
    }
    let template = headers[TEMPLATE * 48..(TEMPLATE + 1) * 48].to_vec();
    for (&zone, plan) in plans {
        // IDs derive from the stable zone, never filename or directory order.
        let slot = zone - ZONE;
        let layout = &layouts[&zone];
        let (matrix, script, name_id) = (layout.matrix, 899 + 2 * slot, first_name + slot);
        if name_id >= 1024 {
            return Err("Name bank full".into());
        }

        let mut header = template.clone();
        if plan.pokemon_center {
            // Keep the native camera, area, text bank and service scripts.
            header.copy_from_slice(&headers[48..96]);
        } else if plan.room.is_some() || plan.hgss_land.as_ref().is_some_and(|l| l.indoor) {
            // The starter home's indoor camera and field settings.
            header.copy_from_slice(&headers[390 * 48..391 * 48]);
            // The starter home's loader crashes when binding the four-block
            // model set. Use the field loader but retain the indoor camera.
            if plan.chunks.len() == 4 {
                header[0] = template[0];
            }
            // Large rooms extend beyond the starter home's camera bounds.
            if plan
                .room
                .as_ref()
                .is_none_or(|r| r.bounds[2] > 16 || r.bounds[3] > 12)
            {
                header[32..34].copy_from_slice(&u16::MAX.to_le_bytes());
            }
        } else {
            header[30..32].copy_from_slice(&0xcc40u16.to_le_bytes());
        }
        if let Some(row) = plan.encounters()? {
            header[20..22].copy_from_slice(&u16::try_from(next_encounter)?.to_le_bytes());
            project.write_member(126, next_encounter, &row)?;
            next_encounter += 1;
        }
        if plan.props.iter().any(|m| plan.shape(m) == packs::Shape::Promenade) {
            let flags = u16::from_le_bytes([header[28], header[29]]) & 0x1ff;
            header[28..30].copy_from_slice(&(flags | (bow_setting.unwrap() << 9)).to_le_bytes());
        }
        if let Some(camera) = &plan.camera {
            if matches!(camera, FieldCamera::Platform(_)) {
                // Use the perspective field preset even when the platform is an interior.
                let flags = u16::from_le_bytes([header[28], header[29]]) & 0x1ff;
                header[28..30].copy_from_slice(&flags.to_le_bytes());
            }
            if matches!(camera, FieldCamera::Orbit(_)) {
                let flags = u16::from_le_bytes([header[28], header[29]]) & 0x1ff;
                header[28..30].copy_from_slice(&(flags | (orbit_setting << 9)).to_le_bytes());
            }
            header[32..34].copy_from_slice(&u16::try_from(next_camera)?.to_le_bytes());
            let bytes = camera.area(layout.origin_x, layout.origin_z)?;
            project.write_member(108, next_camera, &bytes)?;
            next_camera += 1;
        } else if plan.spiral_stairs() {
            header[32..34].copy_from_slice(&u16::try_from(next_spiral)?.to_le_bytes());
            let bytes = plan.spiral_area(layout.origin_x, layout.origin_z)?;
            project.write_member(108, next_spiral, &bytes)?;
            next_spiral += 1;
        }
        if let Some(area) = resources.areas.get(&zone) {
            header[2..4].copy_from_slice(&area.to_le_bytes());
        }
        if let Some(sequence) = plan.music {
            for season in header[12..20].chunks_exact_mut(2) {
                season.copy_from_slice(&sequence.to_le_bytes());
            }
        }
        let [x, z] = plan.spawn;
        let x = x + layout.origin_x;
        let z = z + layout.origin_z;
        for (offset, value) in [
            (4, matrix as u16),
            (6, script as u16),
            (8, script as u16 + 1),
            (22, zone as u16),
            (24, zone as u16),
            (26, 0x400 | name_id as u16),
            (36, x as u16),
            (44, z as u16),
        ] {
            if plan.pokemon_center && matches!(offset, 6 | 8) {
                continue;
            }
            header[offset..offset + 2].copy_from_slice(&value.to_le_bytes());
        }
        headers.resize(zone * 48, 0xff);
        headers.extend(header);

        for (index, &chunk) in plan
            .chunks
            .iter()
            .enumerate()
            .filter(|&(_, &id)| !plan.pokemon_center && id != 0)
        {
            let [x, z] = plan.block_origin(index, layout.origin_z);
            let body = mesh::block(
                b,
                &layout.rows,
                &plan.block_flags(&collisions[&zone], index),
                [x + layout.origin_x, z],
                index,
                atlas,
                plan,
            )?;
            project.write_member(8, chunk, &body)?;
        }
        // Keep reserved archive slots contiguous when zones share a matrix.
        if matrix == MATRIX + slot {
            project.write_member(9, matrix, &layout.bytes)?;
        } else {
            project.write_member(
                9,
                MATRIX + slot,
                &[0, 0, 0, 0, 1, 0, 1, 0, 255, 255, 255, 255],
            )?;
        }
        let mut events = events::encode(plan, [layout.origin_x, layout.origin_z])?;
        if plan.pokemon_center {
            let mut native = b.member(Member { arc: 125, index: 1 })?;
            events::redirect_center(zone, &mut native, &events)?;
            events = native;
        }
        project.write_member(125, zone, &events)?;
        project.write_member(57, script, &[0x13, 0xfd, 0, 0])?;
        project.write_member(57, script + 1, &[0; 4])?;
        names.insert(name_id, plan.name.clone());
        let warp = format!(
            "{zone} {} {} {} 1",
            x * 16 + 8,
            (plan.level(plan.spawn[0], plan.spawn[1]) * 16.).round(),
            z * 16 + 8
        );
        zones.push(serde_json::json!({"name":plan.name,"zone":zone,"chunks":plan.chunks,"matrix":matrix,"spawn":plan.spawn,"origin_x":layout.origin_x,"origin_z":layout.origin_z,"debug_warp":warp}));
    }
    write_fishing(plans, &project, &dir.join("mod"), next_encounter)?;
    if plans.contains_key(&984) {
        // Heart Mail uses a new ID with Black's Like Mail behavior.
        project.write_member(24, 678, &b.member(Member { arc: 24, index: 142 })?)?;
    }
    project.write_member(12, 0, &headers)?;
    project.write_msg_lines(2, 89, &names)?;
    resources.write(&project)?;
    let writer = Bridge::new(b.source().clone()).with_project(Some(project));
    for (&zone, plan) in plans {
        for p in plan.placed_props() {
            let [x, y, z] = plan.prop_position(p);
            props::add_prop(
                &writer,
                zone,
                *resources
                    .ids
                    .get(&(zone, p.model, p.static_pose, plan.shape(p)))
                    .unwrap_or(&p.model),
                x,
                z,
                y,
                p.rotation(),
            )?;
        }
    }
    // Reload from disk, including the mod's metadata and overridden archives.
    let loaded = Bridge::new(b.source().clone())
        .with_project(Some(Arc::new(Project::open(&dir.join("mod"))?)));
    for (&zone, plan) in plans {
        let blocked = &collisions[&zone];
        let map = zonemap::zone_map(&loaded, zone)?;
        if map.width != plan.width()
            || map.height != plan.rows.len()
            || map.origin_x != layouts[&zone].origin_x as i32
            || map.origin_z != layouts[&zone].origin_z as i32
            || map.zone.place != plan.name
            || map
                .flags
                .iter()
                .zip(blocked)
                .enumerate()
                .any(|(i, (f, b))| {
                    let block = (i / map.width / 32) * (map.width / 32) + i % map.width / 32;
                    if plan.chunks[block] == 0 {
                        return map.terrain[i] != -1;
                    }
                    if plan.can_surf(i % map.width, i / map.width)
                        && plan.rows[i / map.width][i % map.width].terrain() == Water
                    {
                        *f != mesh::SURF_FLAGS
                    } else {
                        (f & 1 != 0) != *b
                    }
                })
            || (!plan.pokemon_center && props::props(&loaded, zone)?.len() != plan.placed_props().count())
        {
            return Err(format!("Kenon readback does not match plan {zone}").into());
        }
        if !previews {
            continue;
        }
        let dir = dir.join(zone.to_string());
        fs::create_dir(&dir)?;
        let [x, z] = plan.spawn;
        render(&loaded, zone, &dir.join("map.png"))?;
        save(
            &dir.join("overview.png"),
            &maprender::encode_png_fast(&maprender::render_block_overview(&loaded, zone)?),
        )?;
        let camera = maprender::CameraOptions {
            x: x as f32,
            z: z as f32,
            width: 768,
            height: 576,
            ..Default::default()
        };
        save(
            &dir.join("camera.png"),
            &maprender::encode_png_fast(&maprender::render_camera(&loaded, zone, &camera)?),
        )?;
    }
    save(&dir.join("zones.json"), &serde_json::to_vec_pretty(&zones)?)?;
    Ok(())
}

fn run() -> Result<()> {
    let args: Vec<_> = env::args().skip(1).collect();
    let args: Vec<_> = args.iter().map(String::as_str).collect();
    match args.as_slice() {
        [] | ["help" | "--help" | "-h"] => {
            println!("{HELP}");
            return Ok(());
        }
        ["nitro-assets", raw, dir] => return assets::nitro(Path::new(raw), Path::new(dir)),
        ["geography", dir] | ["geography", dir, "--check"] => {
            let project = Path::new(dir);
            let config: region::Region =
                serde_json::from_slice(&fs::read(project.join("region.json"))?)?;
            let zones = region::published_zones(project)?;
            return config
                .compile(project, &zones)?
                .publish(&map_mod_dir(project)?, args.len() == 3);
        }
        ["new", file] => {
            let path = Path::new(file);
            if path.extension().is_none_or(|s| s != "json") {
                return Err("Plan must have a .json extension".into());
            }
            let dir = path
                .parent()
                .filter(|p| !p.as_os_str().is_empty())
                .unwrap_or(Path::new("."));
            fs::create_dir_all(dir)?;
            let mut plan = Plan::blank();
            let existing = read_plans(dir)?;
            plan.chunks = vec![existing
                .values()
                .flat_map(|p| &p.chunks)
                .max()
                .map_or(CHUNK, |n| n + 1)];
            plan.zone = existing.keys().next_back().map_or(ZONE, |last| last + 1);
            plan.name = path
                .file_stem()
                .ok_or("Missing plan name")?
                .to_string_lossy()
                .into_owned();
            plan.validate()?;
            return save(path, &serde_json::to_vec_pretty(&plan)?);
        }
        _ => {}
    }
    let data = env::var_os("DATA")
        .map(PathBuf::from)
        .or_else(data_root::eidos_default)
        .ok_or("Set DATA")?;
    let (check, source) = source::open(&data);
    let b = Bridge::new(source.ok_or_else(|| format!("{check:?}"))?);
    match args.as_slice() {
        // Texel density of every block in a compiled project's a/0/0/8.
        ["stretch", folder] => uv::audit(&b, Path::new(folder), false)?,
        ["stretch", folder, "--all"] => uv::audit(&b, Path::new(folder), true)?,
        ["assets", dir] => assets::export(&b, Path::new(dir))?,
        ["textures"] | ["textures", _] => {
            textures::catalog(&b, args.get(1).map(Path::new))?;
        }
        ["catalog"] => {
            for (id, name) in props::prop_model_names(&b, TEMPLATE)? {
                let info = maprender::prop_info(&b, TEMPLATE, id)?;
                println!("{id:3} {name:22} {:.2} × {:.2}", info.width, info.depth);
            }
        }
        ["render", project, path] | ["render", project, _, path] => {
            let zone = if args.len() == 4 {
                args[2].parse()?
            } else {
                ZONE
            };
            let p = Project::open(Path::new(project))?;
            render(&b.with_project(Some(Arc::new(p))), zone, Path::new(path))?;
        }
        ["check", file] | ["heights" | "build" | "compile" | "rom-compile", file, _] => {
            let path = Path::new(file);
            if args.len() == 3 && args[0] != "heights" && !path.is_dir() {
                return Err("Specify the directory containing all plans".into());
            }
            let mut plans = read_plans(path)?;
            if plans.is_empty() {
                return Err("No plans found".into());
            }
            for plan in plans.values_mut() {
                for [x, z] in plan.closed_after_import.clone() {
                    let cell = plan.rows.get_mut(z).and_then(|row| row.get_mut(x))
                        .ok_or_else(|| format!("Closed tile outside the map at ({x}, {z})"))?;
                    if args[0] != "rom-compile" {
                        *cell = Cell::Auto(Blocked);
                    }
                }
            }
            for plan in plans.values_mut().filter(|p| p.pokemon_center) {
                // Use the original walkable floor, including counters and stairs.
                let map = zonemap::zone_map(&b, 1)?;
                plan.rows = map
                    .flags
                    .chunks_exact(32)
                    .map(|row| {
                        row.iter()
                            .map(|f| Cell::Auto(if f & 1 == 0 { Grass } else { Blocked }))
                            .collect()
                    })
                    .collect();
            }
            let mut atlas = textures::load(&b)?;
            if plans.values().any(|p| p.nugget_bridge) {
                for (name, id) in kenon_core::champion::BRIDGE_TEXTURES {
                    let img = nitro3d::preview(id).ok_or("Missing Nugget Bridge texture")?;
                    atlas.insert(name.into(), textures::Surface::new(img));
                }
            }
            for plan in plans.values() {
                for id in plan.textures() {
                    if !atlas.contains_key(id) {
                        if btx::is_generated(id) {
                            atlas.insert(id.to_string(), textures::Surface::new(btx::preview(id)?));
                        } else if let Some(img) = nitro3d::preview(id).or_else(|| maprender::imported_ground(&b, id)) {
                            atlas.insert(id.to_string(), textures::Surface::new(img));
                        }
                    }
                }
                textures::validate(plan, &atlas)?;
            }
            if path.is_dir() {
                events::validate(&plans)?;
                join_approaches(&mut plans)?;
            }
            let models = props::prop_models(&b, TEMPLATE)?;
            let mut collisions = BTreeMap::new();
            for (&zone, plan) in &mut plans {
                let blocked = plan.validate()?;
                for p in &plan.props {
                    if !models.contains(&p.model)
                        && !packs::depot(p.model)
                        && packs::hgss(p.model).is_none()
                        && props::imported_model(&b, p.model).is_none()
                    {
                        return Err(format!("Unknown model: {}", p.model).into());
                    }
                }
                println!(
                    "{} · zone {zone} · {} objects · {} open tiles",
                    plan.name,
                    plan.props.len(),
                    blocked.iter().filter(|v| !**v).count()
                );
                collisions.insert(zone, blocked);
            }
            let mut layouts = if path.is_dir() {
                layouts(&plans, &collisions)?
            } else {
                // Checking one plan does not require the neighbouring files.
                BTreeMap::new()
            };
            let mut grounds = BTreeMap::new();
            let mut solved = std::collections::BTreeSet::new();
            let mut shared: Vec<(usize, Arc<Vec<Row>>)> = Vec::new();
            for (zone, plan) in &plans {
                let Some(layout) = layouts.get(zone) else {
                    if let Some(ground) = relief::solve(plan, &collisions[zone])? {
                        grounds.insert(*zone, ground);
                    }
                    continue;
                };
                if !solved.insert(layout.matrix) {
                    continue;
                }
                let parts: Vec<relief::Part> = layouts
                    .iter()
                    .filter(|(_, l)| l.matrix == layout.matrix)
                    .map(|(id, l)| (&plans[id], &collisions[id][..], [l.origin_x, l.origin_z]))
                    .collect();
                if let Some(field) = relief::solve_map(&layout.rows, &parts)? {
                    let mut rows = layout.rows.to_vec();
                    field.mark(&mut rows, [0, 0]);
                    shared.push((layout.matrix, Arc::new(rows)));
                    for (plan, _, origin) in parts {
                        if let Some(ground) = field.zone(plan, origin) {
                            grounds.insert(plan.zone, ground);
                        }
                    }
                }
            }
            for (matrix, rows) in shared {
                for layout in layouts.values_mut().filter(|l| l.matrix == matrix) {
                    layout.rows = rows.clone();
                }
            }
            for (zone, ground) in grounds {
                let plan = plans.get_mut(&zone).unwrap();
                ground.mark(&mut plan.rows);
                relief::validate(plan)?;
                let [low, high] = ground.range();
                let banks = ground.high_banks();
                // The field refuses a step of 1.25 tiles, in or out of the water.
                if let Some((at, _)) = banks.iter().find(|(at, gap)| *gap > 1. && plan.shore_landings.contains(at)) {
                    return Err(format!("Zone {zone}: landing {at:?} is above water level").into());
                }
                println!("{} · relief {low} to {high}, {} elevated bank edges", plan.name, banks.len());
                plan.ground = Some(ground);
            }
            // Use this compilation's actual matrix origins, never an old zones.json.
            let workspace = path
                .canonicalize()?
                .parent()
                .ok_or("Missing map project")?
                .to_owned();
            let config = workspace.join("region.json");
            let regional = if path.is_dir() && config.is_file() {
                let region: region::Region = serde_json::from_slice(&fs::read(config)?)?;
                let zones = plans
                    .iter()
                    .map(|(&zone, plan)| region::Zone {
                        zone,
                        name: plan.name.clone(),
                        origin_x: layouts[&zone].origin_x,
                        origin_z: layouts[&zone].origin_z,
                        doors: plan
                            .warps
                            .iter()
                            .filter(|w| w.kind == events::Kind::Door)
                            .map(|w| (w.to[0], w.at[0] + w.width / 2, w.at[1]))
                            .collect(),
                    })
                    .collect::<Vec<_>>();
                Some(region.compile(&workspace, &zones)?)
            } else {
                None
            };
            let mut resources = packs::prepare(&b, &plans, &layouts)?;
            let folder = if path.is_dir() {
                path
            } else {
                path.parent().unwrap_or(Path::new("."))
            };
            let rom_only = args[0] == "rom-compile";
            resources.sprites(&b, &plans, folder, rom_only)?;
            if !rom_only {
                resources.generated_banks(&b, &plans, None)?;
            }
            if args[0] == "check" {
                for (&zone, plan) in &plans {
                    let (rows, offset, origin) = layouts
                        .get(&zone)
                        .map(|l| (l.rows.as_slice(), l.origin_x, l.origin_z))
                        .unwrap_or((&plan.rows, 0, 0));
                    for i in 0..plan.chunks.len() {
                        if plan.chunks[i] == 0 {
                            continue;
                        }
                        let [x, z] = plan.block_origin(i, origin);
                        if plan.room.is_some()
                            || !plan.scenery.is_empty()
                            || plan.forest_edges
                            || plan.pass_margin.is_some()
                            || plan.double_gate.is_some()
                            || plan.width() > 32
                            || rows[z..z + 32].iter().flatten().any(|c| {
                                c.texture().is_some()
                                    || matches!(
                                        c.terrain(),
                                        Plateau
                                            | PlateauEdge
                                            | StairsNorth
                                            | Stairs
                                            | LeagueWall
                                            | LeagueArch
                                            | StonePost
                                            | Cave
                                            | CaveWall
                                            | CaveRim
                                            | CavePlateau
                                            | CaveLadderDown
                                            | CaveLadderUp
                                            | CaveSwitch
                                            | CavePit
                                            | CaveFloor
                                            | CaveRock
                                            | LadderUp
                                            | LadderDown
                                            | Cliff
                                            | UpperCliff
                                            | CliffEntrance
                                    )
                            })
                        {
                            mesh::block(
                                &b,
                                rows,
                                &plan.block_flags(&collisions[&zone], i),
                                [x + offset, z],
                                i,
                                &atlas,
                                plan,
                            )
                            .map_err(|e| format!("Zone {zone}, block {}: {e}", plan.chunks[i]))?;
                        }
                    }
                }
            }
            if args[0] == "heights" {
                return relief::export(&plans, Path::new(args[2]));
            }
            if let Some(output) = args.get(2) {
                let dir = Path::new(output);
                fs::create_dir(dir)?;
                compile(
                    &b,
                    &plans,
                    &collisions,
                    &layouts,
                    &atlas,
                    &resources,
                    dir,
                    args[0] == "build",
                )?;
                if rom_only {
                    resources.generated_banks(&b, &plans, Some(&dir.join("generated")))?;
                    generated_blocks(&plans, dir)?;
                }
                if let Some(output) = &regional {
                    output.publish(&dir.join("mod"), false)?;
                }
                // Export legacy regional files only when no source region is available.
                if args[0] == "build" {
                    let source = map_mod_dir(&workspace)?;
                    if source.join("new-game.txt").is_file() {
                        let start = fs::read_to_string(source.join("new-game.txt"))?;
                        if !plans.contains_key(&start.trim().parse::<usize>()?) {
                            return Err("Starting zone missing from plans".into());
                        }
                    }
                    for name in [
                        "kanto.txt",
                        "kanto.rgba",
                        "new-game.txt",
                        "new-game-flyover.txt",
                    ] {
                        if source.join(name).is_file() && !dir.join("mod").join(name).exists() {
                            fs::copy(source.join(name), dir.join("mod").join(name))?;
                        }
                    }
                    if dir.join("mod/kanto.rgba").is_file() {
                        let project = Project::open(&dir.join("mod"))?;
                        let loaded = b.with_project(Some(Arc::new(project)));
                        save(&dir.join("kanto.png"), &loaded.serve("kanto")?.bytes)?;
                    }
                }
                println!("Kenon project: {}/mod", dir.display());
            }
        }
        _ => return Err(HELP.into()),
    }
    Ok(())
}
fn main() {
    if let Err(err) = run() {
        eprintln!("kenon-map: {err}");
        std::process::exit(1)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn named_rows_preserve_legacy_terrain() {
        let named: Row = serde_json::from_str(r#"["grass","path","flowers","tall_grass","water","fence","blocked","ledge","path_ledge","tree"]"#).unwrap();
        assert_eq!(named, tile::legacy(".:fg~=#vVT").unwrap());
        let mut json = serde_json::to_value(Plan::blank()).unwrap();
        json["rows"][1] = serde_json::json!("#..............................#");
        let plan: Plan = serde_json::from_value(json).unwrap();
        assert_eq!(plan.rows, Plan::blank().rows);
    }

    #[test]
    fn texture_and_collision_are_independent() {
        let mut plan = Plan::blank();
        plan.rows[1][1] = serde_json::from_str(r#""michi_isi""#).unwrap();
        plan.rows[1][2] =
            serde_json::from_str(r#"{"terrain":"blocked","texture":"michi_isi"}"#).unwrap();
        assert_eq!(plan.rows[1][1].texture(), plan.rows[1][2].texture());
        let blocked = plan.validate().unwrap();
        assert!(!blocked[33] && blocked[34]);
        let error = textures::validate(&plan, &Atlas::new())
            .unwrap_err()
            .to_string();
        assert!(error.contains("rows[1][1]") && error.contains("michi_isi"));
    }

    #[test]
    fn fuchsia_maze_keeps_its_floor_and_openings() {
        let source = include_str!("../../../../../maps/plans/fuchsia-gym.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert_eq!(plan.rows[17][9].terrain(), Grass);
        assert!(blocked[17 * 32 + 9]);
        assert!(!blocked[18 * 32 + 9]);
        assert!(!blocked[17 * 32 + 14]);

        // Follow the same route as the player in Eidos, including the back row.
        let mut occupied = blocked;
        for (x, z) in [
            (9, 14),
            (13, 20),
            (14, 18),
            (4, 9),
            (16, 13),
            (15, 6),
            (6, 8),
            (4, 18),
        ] {
            assert!(!std::mem::replace(&mut occupied[z * 32 + x], true));
        }
        let [mut x, mut z] = plan.spawn;
        for (tx, tz) in [
            (16, 21),
            (16, 15),
            (14, 15),
            (14, 3),
            (11, 3),
            (11, 11),
            (4, 11),
            (4, 13),
            (8, 13),
            (8, 15),
            (9, 15),
        ] {
            assert!(x == tx || z == tz);
            while (x, z) != (tx, tz) {
                x = x + usize::from(x < tx) - usize::from(x > tx);
                z = z + usize::from(z < tz) - usize::from(z > tz);
                assert!(!occupied[z * 32 + x], "blocked at ({x}, {z})");
            }
        }
    }

    #[test]
    fn celadon_gym_has_two_vertical_blocks_and_a_raised_stage() {
        let mut plan: Plan = serde_json::from_str(include_str!("../../../../../maps/plans/celadon-gym.json")).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert_eq!((plan.width(), plan.rows.len()), (32, 64));
        assert_eq!(plan.tile_height(7, 4), 2);
        assert_eq!(plan.rows[5][7].terrain(), StairsNorth);
        for z in [12, 25, 36] {
            assert!(blocked[z * 32 + 6] && !blocked[z * 32 + 7] && blocked[z * 32 + 8]);
        }
    }

    #[test]
    fn floor_regions_preserve_collisions() {
        let source = r#"{"zone":576,"chunks":[972],"name":"Test","props":[],"warps":[],"spawn":[8,19],
            "room":{"bounds":[2,4,13,17],"floor":"hg_i_gym","wall":"hg_i_tile",
            "shrubs":[[6,11]],"floor_regions":[{"texture":"km000_040","bounds":[7,11,3,10]}]}}"#;
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        let room = plan.room.as_ref().unwrap();
        assert_eq!(
            plan.rows
                .iter()
                .flatten()
                .filter(|cell| cell.texture() == Some("km000_040"))
                .count(),
            30
        );
        assert_eq!(plan.rows[11][7].texture(), Some("km000_040"));
        assert_eq!(plan.rows[11][6].texture(), None);
        for &[x, z] in &room.shrubs {
            assert_eq!(plan.rows[z][x].terrain(), Shrub);
            assert!(blocked[z * 32 + x]);
        }
        let mut duplicate: Plan = serde_json::from_str(source).unwrap();
        duplicate.room.as_mut().unwrap().shrubs.push(room.shrubs[0]);
        assert!(duplicate.expand_room().is_err());
        let mut bare: Plan = serde_json::from_str(source).unwrap();
        bare.room.as_mut().unwrap().floor_regions.clear();
        bare.expand_room().unwrap();
        assert_eq!(blocked, bare.validate().unwrap());
        for rect in [[0, 0, 1, 1], [4, 12, 0, 1], [14, 12, 2, 1]] {
            let mut bad: Plan = serde_json::from_str(source).unwrap();
            bad.room.as_mut().unwrap().floor_regions[0].bounds = rect;
            assert!(bad.expand_room().is_err());
        }
    }

    #[test]
    fn ferry_sea_stays_outside_the_playable_room() {
        let source = include_str!("../../../../../maps/plans/sevii-ferry.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        assert!(plan.room.as_ref().unwrap().sea_backdrop);
        let mut bad: Plan = serde_json::from_str(source).unwrap();
        bad.room.as_mut().unwrap().bounds[3] += 1;
        assert!(bad.expand_room().is_err());
        plan.expand_room().unwrap();
        assert_eq!(plan.rows[25][29].terrain(), Blocked);
    }

    #[test]
    fn vermilion_fences_fill_the_only_passage_to_surge() {
        let source = include_str!("../../../../../maps/plans/vermilion-gym.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        for (code, z) in [(53447, 10), (53448, 8)] {
            let fence = plan.props.iter().find(|p| p.model == code).unwrap();
            assert_eq!(plan.prop_position(fence), [6.5, 1., z as f32 + 0.25]);
            for x in 0..32 {
                assert_eq!(!blocked[z * 32 + x], (5..=7).contains(&x));
            }
        }
        // The niche between both fences leads nowhere.
        assert!(!blocked[9 * 32 + 4] && blocked[9 * 32 + 3] && blocked[9 * 32 + 9]);
    }

    #[test]
    fn cerulean_pool_leaves_a_walkable_loop() {
        let source = include_str!("../../../../../maps/plans/cerulean-gym.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert_eq!(plan.rows[11][6].terrain(), Water);
        assert!(blocked[11 * 32 + 6]);
        for (x, z) in [(9, 15), (9, 10), (4, 10), (12, 7), (9, 7)] {
            assert!(!blocked[z * 32 + x]);
        }
        for rect in [[6, 11, 1, 1], [0, 0, 1, 1], [2, 3, 0, 1]] {
            let mut bad: Plan = serde_json::from_str(source).unwrap();
            bad.room.as_mut().unwrap().pools.push(rect);
            assert!(bad.expand_room().is_err());
        }
    }

    #[test]
    fn school_props_match_the_lua_interactions() {
        let source = include_str!("../../../../../maps/plans/viridian-school.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        for (model, bounds) in [(53310, [6, 3, 2, 1]), (53336, [5, 7, 1, 1])] {
            let prop = plan.props.iter().find(|p| p.model == model).unwrap();
            assert!(prop.passable);
            assert_eq!(prop.bounds, bounds);
            let [x, z, width, _] = bounds;
            for col in x..x + width {
                assert!(!blocked[(z + 1) * plan.width() + col]);
            }
        }
        assert!(blocked[7 * plan.width() + 5]); // The desk still blocks movement.
    }

    #[test]
    fn fuji_magazine_is_on_the_table_and_readable_from_the_entrance() {
        let mut plan: Plan = serde_json::from_str(include_str!(
            "../../../../../maps/plans/lavender-rest-house.json"
        )).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        let book = plan.props.iter().find(|p| p.model == 0xd000 + 88).unwrap();
        let table = plan.props.iter().find(|p| p.model == 32773).unwrap();
        let [x, z, width, depth] = table.bounds;
        assert!(book.passable);
        assert!((x as f32..(x + width) as f32).contains(&book.at[0]));
        assert!((z as f32..(z + depth) as f32).contains(&book.at[1]));
        // book02 has its page surface 0.25 tiles above its pivot.
        assert!((book.elevation + 0.25 - 0.875).abs() < 0.02);
        assert_eq!([x, z + depth - 1], [7, 7]);
        assert!(!blocked[8 * plan.width() + 7]);
    }

    #[test]
    fn celadon_vending_machines_keep_both_interaction_tiles_without_signs() {
        let source = include_str!("../../../../../maps/plans/celadon-store-6.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert!(plan.room.as_ref().unwrap().decor.is_empty());
        for left in [9, 11, 13] {
            assert!(plan.props.iter().any(|p| p.model == 40979 && p.bounds == [left, 5, 2, 1]));
            for x in left..left + 2 {
                assert!(blocked[5 * plan.width() + x]);
                assert!(!blocked[6 * plan.width() + x]);
            }
        }
    }

    #[test]
    fn oak_desk_keeps_its_collision_when_both_devices_move() {
        let mut plan: Plan = serde_json::from_str(include_str!(
            "../../../../../maps/plans/oaks-lab.json"
        )).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert!(plan.room.as_ref().unwrap().decor.is_empty());
        // MoveProp in parcel.lua requires one unique model at each pivot.
        for at in [[7., 2.5], [8., 2.5]] {
            let mut props = plan.props.iter().filter(|p| p.at == at);
            let device = props.next().unwrap();
            assert_eq!(device.model, packs::POKEDEX_MODEL);
            assert!(device.passable && props.next().is_none());
        }
        plan.props.retain(|p| p.model != packs::POKEDEX_MODEL);
        assert_eq!(blocked, plan.validate().unwrap());
        for x in 6..=8 {
            assert!(blocked[2 * plan.width() + x]);
            assert!(!blocked[3 * plan.width() + x]);
        }
    }

    #[test]
    fn museum_books_rest_on_two_counters_and_a_table() {
        let mut plan: Plan = serde_json::from_str(include_str!(
            "../../../../../maps/plans/pewter-museum.json"
        )).unwrap();
        plan.expand_room().unwrap();
        let room = plan.room.as_ref().unwrap();
        for (at, height) in [([14, 7], 1.03125), ([18, 9], 1.03125), ([23, 7], 0.8125)] {
            assert!(room.decor.iter().any(|d| d.at == at && matches!(d.kind, DecorKind::Books)));
            assert_eq!(room.book_height(at, &plan.props), Some(height));
        }
        plan.rows.clear();
        plan.room.as_mut().unwrap().decor[0].at = [15, 7];
        assert!(plan.expand_room().is_err());
    }

    #[test]
    fn mansion_diaries_use_the_open_book_on_each_desk() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        for (zone, count) in [(736, 2), (737, 1), (738, 1)] {
            let path = root.join(format!("pokemon-mansion-{zone}.json"));
            let mut plan: Plan = serde_json::from_slice(&std::fs::read(path).unwrap()).unwrap();
            plan.expand_room().unwrap();
            let blocked = plan.validate().unwrap();
            let books: Vec<_> = plan.props.iter().filter(|p| p.model == 53336).collect();
            assert_eq!(books.len(), count);
            for book in books {
                let [x, z, _, _] = book.bounds;
                assert!(book.passable && book.elevation > 0.);
                assert!(plan.props.iter().any(|p| p.model == 32787 && p.bounds == [x-1, z, 3, 1]));
                assert!(blocked[z * plan.width() + x]);
                assert!(!blocked[(z + 1) * plan.width() + x]);
            }
        }
    }

    #[test]
    fn saffron_reading_spots_have_accessible_desks() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        for (name, x, z) in [
            ("saffron-copycat-upper-floor", 4, 3),
            ("saffron-house-east", 8, 6),
        ] {
            let path = root.join(format!("{name}.json"));
            let mut plan: Plan = serde_json::from_slice(&std::fs::read(path).unwrap()).unwrap();
            plan.expand_room().unwrap();
            let blocked = plan.validate().unwrap();
            assert!(plan.props.iter().any(|p| {
                p.model == 53336 && p.bounds == [x, z, 1, 1] && p.passable && p.elevation > 0.
            }));
            assert!(blocked[z * plan.width() + x]);
            assert!(!blocked[(z + 1) * plan.width() + x]);
        }
    }

    #[test]
    fn binoculars_block_only_the_stand_and_leave_room_to_look() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        for route in [11, 12, 15, 16, 18] {
            let path = root.join(format!("route-{route}-gate-upper-floor.json"));
            let mut plan: Plan = serde_json::from_slice(&std::fs::read(path).unwrap()).unwrap();
            plan.expand_room().unwrap();
            let blocked = plan.validate().unwrap();
            let stands = &plan.room.as_ref().unwrap().binoculars;
            assert_eq!(stands.len(), 2);
            for &[x, z] in stands {
                assert!(blocked[z * plan.width() + x]);
                assert!(!blocked[(z + 1) * plan.width() + x]);
            }
        }
    }

    #[test]
    fn gym_arrows_lead_to_clear_stop_panels() {
        let mut plan: Plan =
            serde_json::from_str(include_str!("../../../../../maps/plans/viridian-gym.json"))
                .unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        let panels = &plan.room.as_ref().unwrap().panels;
        assert_eq!(panels.len(), 24);
        for panel in panels {
            let (dx, dz) = match panel.kind {
                PanelKind::Up => (0, -1),
                PanelKind::Down => (0, 1),
                PanelKind::Left => (-1, 0),
                PanelKind::Right => (1, 0),
                PanelKind::Stop | PanelKind::Floor(_) | PanelKind::WallFloor(_) => continue,
            };
            let [mut x, mut z] = panel.at;
            loop {
                assert!(!blocked[z * 32 + x]);
                assert!(!plan.npcs.iter().any(|n| n.at == [x, z]));
                if panels
                    .iter()
                    .any(|p| p.at == [x, z] && matches!(p.kind, PanelKind::Stop))
                {
                    break;
                }
                x = x.checked_add_signed(dx).unwrap();
                z = z.checked_add_signed(dz).unwrap();
                assert!(x < 32 && z < 32);
            }
        }
        let image = btx::preview(btx::PANELS).unwrap();
        assert_eq!((image.width, image.height), (32, 16));
        assert_ne!(image.get(7, 7), image.get(23, 7));
    }

    #[test]
    fn gym_north_corridor_requires_a_panel_on_both_sides() {
        let mut plan: Plan =
            serde_json::from_str(include_str!("../../../../../maps/plans/viridian-gym.json"))
                .unwrap();
        plan.expand_room().unwrap();
        let mut blocked = plan.validate().unwrap();
        // The entire northern wall must block walking, independently of panels.
        assert!(blocked[2 * 32 + 1..2 * 32 + 20].iter().all(|&solid| solid));
        for panel in &plan.room.as_ref().unwrap().panels {
            let [x, z] = panel.at;
            blocked[z * 32 + x] = true;
        }
        // Without stepping on a panel, the only reachable tiles are
        // the seven upper and five lower tiles between the two pairs.
        let mut stack = vec![(12usize, 4usize)];
        let mut count = 0;
        while let Some((x, z)) = stack.pop() {
            if std::mem::replace(&mut blocked[z * 32 + x], true) {
                continue;
            }
            assert!((z == 3 && (12..=18).contains(&x)) || (z == 4 && (12..=16).contains(&x)));
            count += 1;
            stack.extend([(x - 1, z), (x + 1, z), (x, z - 1), (x, z + 1)]);
        }
        assert_eq!(count, 12);
    }

    #[test]
    fn league_lobby_keeps_the_animated_door_and_the_rivals_path_clear() {
        let mut plan: Plan = serde_json::from_str(include_str!(
            "../../../../../maps/plans/indigo-plateau-hall.json"
        )).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert!(plan.room.as_ref().unwrap().league_entrance);
        assert!(plan.props.iter().any(|p| {
            p.model == 53311 && !p.static_pose && p.bounds == [11, 7, 1, 1]
        }));
        assert!((8..=18).all(|z| !blocked[z * plan.width() + 12]));
        assert!((8..=24).all(|z| !blocked[z * plan.width() + 11]));
    }

    #[test]
    fn league_walk_reaches_the_high_door_through_the_native_mark() {
        for (src, land, z) in [
            (include_str!("../../../../../maps/plans/elite-four-lorelei.json"), 291, 10),
            (include_str!("../../../../../maps/plans/elite-four-bruno.json"), 292, 11),
            (include_str!("../../../../../maps/plans/elite-four-agatha.json"), 294, 10),
            (include_str!("../../../../../maps/plans/elite-four-lance.json"), 293, 10),
            (include_str!("../../../../../maps/plans/champion.json"), mesh::CHAMPION, 10),
        ] {
            let mut plan: Plan = serde_json::from_str(src).unwrap();
            plan.expand_room().unwrap();
            let blocked = plan.validate().unwrap();
            assert_eq!(plan.league_land(), Some(land));
            assert!((4..=20).all(|row| !blocked[row * 32 + 6]));
            assert!((5..=7).all(|x| !blocked[z * 32 + x]));
            assert_eq!([8, 7, 6, 5].map(|row| plan.tile_height(6, row)), [0, 0, 1, 2]);
            assert!(blocked[18 * 32 + 4] && blocked[18 * 32 + 8]);
        }
    }

    #[test]
    fn legacy_league_sheet_is_distinct_from_seafoam_ice() {
        let room = include_str!("league/legacy-test.json");
        let mut old: Plan = serde_json::from_str(&room.replace("km_lg_ice", "km_ice")).unwrap();
        let mut current: Plan = serde_json::from_str(room).unwrap();
        old.expand_room().unwrap();
        current.expand_room().unwrap();
        assert!(old.textures().eq(current.textures()));
        assert!(old.textures().any(|id| id == "km_lg_ice"));
        assert!(!old.textures().any(|id| id == btx::ICE));
    }

    #[test]
    fn pewter_gym_has_a_clear_route_to_the_raised_platform() {
        let source = include_str!("../../../../../maps/plans/pewter-gym.json");
        let mut plan: Plan = serde_json::from_str(source).unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        assert_eq!(plan.npcs[0].at, [7, 4]);
        assert_eq!(plan.npcs[1].at, [5, 22]);
        assert_eq!(plan.spawn, [7, 26]);
        for z in 5..=27 {
            assert!(!blocked[z * 32 + 7]);
        }
        for z in [8, 9] {
            assert_eq!(plan.rows[z][7].terrain(), StairsNorth);
            assert!(blocked[z * 32 + 6] && blocked[z * 32 + 8]);
        }
        assert_eq!(plan.terrace_height(4), 3);
        assert_eq!(plan.terrace_height(22), 1);
        assert!(!blocked[22 * 32 + 6]);
        // The entire tiled lobby is walkable except for the two statue bases.
        for z in 24..=27 {
            for x in 1..=13 {
                let wall = x == 1 || x == 13;
                let statue = z == 25 && matches!(x, 4 | 10);
                assert_eq!(blocked[z * 32 + x], wall || statue, "lobby ({x}, {z})");
            }
        }
    }

    #[test]
    fn flights_align_the_southern_edge_with_the_upper_landing() {
        let mut plan = Plan::blank();
        plan.north_flights = vec![27, 29, 31];
        for &z in &plan.north_flights {
            plan.rows[z][8] = Cell::Auto(StairsNorth);
        }
        plan.validate().unwrap();
        assert_eq!(
            [26, 27, 29, 31].map(|z| plan.terrace_height(z)),
            [4, 3, 2, 1]
        );
        plan.rows[29][8] = Cell::Auto(Grass);
        assert!(plan.validate().is_err());
    }

    #[test]
    fn tower_numbers_match_the_landings_and_leave_both_gates_scriptable() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let plans = read_plans(&root).unwrap();
        for zone in 957..=964 {
            let arena = &plans[&zone];
            let room = arena.room.as_ref().unwrap();
            assert!(matches!(room.panels.as_slice(),
                [Panel { at: [9, 6], kind: PanelKind::WallFloor(n) }] if *n as usize == zone - 955));
            assert!(room.partitions.as_ref().unwrap().railings);
            assert!(arena.props.iter().all(|p| !matches!(p.model, 32943 | 40970)));
            let blocked = arena.validate().unwrap();
            for x in [5, 13] {
                for z in 6..16 {
                    assert_eq!(blocked[z * arena.width() + x], z != 11);
                }
            }
            for x in 4..=15 {
                assert!(!blocked[11 * arena.width() + x]);
            }
        }
    }

    #[test]
    fn silph_readers_are_on_solid_walls_with_a_clear_approach() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let plans = read_plans(&root).unwrap();
        let mut count = 0;
        for zone in 482..=491 {
            let plan = &plans[&zone];
            let blocked = plan.validate().unwrap();
            let walls = plan.room.as_ref().unwrap().partitions.as_ref().unwrap();
            assert!(walls.tall);
            for reader in plan.props.iter().filter(|prop| prop.model == 53383) {
                let [x, z, _, _] = reader.bounds;
                assert!(blocked[z * plan.width() + x]);
                assert!(!blocked[(z + 1) * plan.width() + x], "{zone}: {x},{z}");
                assert_eq!(reader.at, [x as f32 + 0.5, z as f32 + 0.4375]);
                assert_eq!(reader.elevation, 1.1875);
                count += 1;
            }
        }
        assert_eq!(count, 20);
    }

    #[test]
    fn gym_walls_join_and_leave_the_west_passage_open() {
        let mut plan: Plan =
            serde_json::from_str(include_str!("../../../../../maps/plans/viridian-gym.json"))
                .unwrap();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        for z in 12..=13 {
            assert!(blocked[z * 32 + 4] && blocked[z * 32 + 6]);
            assert!(!blocked[z * 32 + 5]);
        }
        assert!(blocked[16 * 32 + 8]);
        plan.rows.clear();
        let walls = plan.room.as_mut().unwrap().partitions.as_mut().unwrap();
        walls.bounds.push([19, 22, 2, 1]);
        assert!(plan.expand_room().is_err());
    }

    #[test]
    fn canal_fences_close_both_banks_up_to_the_trees() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plans = read_plans(&root).unwrap();
        let town = plans.get_mut(&428).unwrap();
        let blocked = town.validate().unwrap();
        for x in 0..32 {
            assert_eq!(blocked[18 * 32 + x], !(12..16).contains(&x));
        }
        town.surfable = false;
        assert!(town.validate().unwrap()[18 * 32..19 * 32]
            .iter()
            .all(|&b| b));
        for x in 9..25 {
            let expected = if (12..16).contains(&x) { Water } else { Fence };
            assert_eq!(town.rows[18][x].terrain(), expected);
        }
    }

    #[test]
    fn safari_walks_connect_every_door_and_leave_only_the_island_isolated() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plans = read_plans(&root).unwrap();
        events::validate(&plans).unwrap();
        assert_eq!(plans[&623].warps[1].to, [680, 0]);
        plans.retain(|id, _| (680..=683).contains(id));
        let collisions = plans
            .iter()
            .map(|(&id, p)| (id, p.validate().unwrap()))
            .collect();
        let world = layouts(&plans, &collisions).unwrap();
        let mut free = std::collections::BTreeSet::new();
        let mut doors = Vec::new();
        for (&id, plan) in &plans {
            let layout = &world[&id];
            assert_eq!(layout.matrix, world[&680].matrix);
            let global = |x, z| (layout.origin_x + x, layout.origin_z + z);
            for (i, &blocked) in collisions[&id].iter().enumerate() {
                if !blocked {
                    free.insert(global(i % plan.width(), i / plan.width()));
                }
            }
            for w in &plan.warps {
                let [x, z] = w.at;
                doors.push(global(
                    x,
                    if w.kind == events::Kind::Exit {
                        z - 1
                    } else {
                        z + 1
                    },
                ));
            }
        }
        // Cross the six two-tile paths, including the two separate western entrances.
        for (x, z) in [(52, 63), (62, 63), (72, 63)] {
            for dx in 0..2 {
                assert!(free.contains(&(x + dx, z)) && free.contains(&(x + dx, z + 1)));
            }
        }
        for (x, z) in [(63, 88), (95, 86), (95, 60)] {
            for dz in 0..2 {
                assert!(free.contains(&(x, z + dz)) && free.contains(&(x + 1, z + dz)));
            }
        }
        let mut stack = vec![doors[0]];
        while let Some((x, z)) = stack.pop() {
            if free.remove(&(x, z)) {
                stack.extend([(x - 1, z), (x + 1, z), (x, z - 1), (x, z + 1)]);
            }
        }
        assert_eq!(doors.len(), 6);
        assert!(doors.iter().all(|d| !free.contains(d)));
        let island = (76..84).flat_map(|x| (86..88).map(move |z| (x, z)));
        assert!(free.into_iter().eq(island));
    }

    #[test]
    fn kanto_and_sevii_routes_work_in_both_directions() {
        use events::Kind::*;
        use std::collections::{HashMap, HashSet};
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plans = read_plans(&root).unwrap();
        events::validate(&plans).unwrap();
        join_approaches(&mut plans).unwrap();

        // Centre lobbies use the original ROM collision map. Check their
        // links separately, including the communication room on each floor.
        let mut native = HashSet::new();
        for p in plans.values().filter(|p| p.pokemon_center) {
            assert_eq!(p.warps.len(), 2, "{}", p.name);
            native.insert(p.zone);
            native.insert(p.warps[1].to[0]);
        }
        plans.retain(|id, _| !native.contains(id));
        let collisions = plans
            .iter()
            .map(|(&id, p)| (id, p.validate().unwrap()))
            .collect();
        let world = layouts(&plans, &collisions).unwrap();
        let point = |id, [x, z]: [usize; 2]| {
            let l = &world[&id];
            (l.matrix, (l.origin_x + x) as i32, (l.origin_z + z) as i32)
        };
        let approach = |id, w: &events::Warp| {
            let (m, x, z) = point(id, w.at);
            // A mat is entered from any open side, then left on its own tile.
            let (dx, dz) = if w.kind.is_mat() { (0, 0) } else { w.kind.approach() };
            (m, x + dx as i32, z + dz as i32)
        };
        let mut tiles = HashMap::new();
        let mut sea = HashMap::new();
        let mut links = HashMap::<_, Vec<_>>::new();
        for (&id, p) in &plans {
            let width = p.width();
            for (i, &solid) in collisions[&id].iter().enumerate() {
                if !solid {
                    tiles.insert(point(id, [i % width, i / width]), id);
                }
                let (m, x, z) = point(id, [i % width, i / width]);
                if p.surfable_water
                    && matches!(p.rows[i / width][i % width].terrain(), Water | Waterfall)
                {
                    sea.insert((m, x, z), id);
                }
                let (dx, dz) = match p.rows[i / width][i % width].terrain() {
                    WestLedge => (-1, 0),
                    EastLedge => (1, 0),
                    Ledge | PathLedge => (0, 1),
                    _ => continue,
                };
                links
                    .entry((m, x - dx, z - dz))
                    .or_default()
                    .push((m, x + dx, z + dz));
            }
            for npc in &p.npcs {
                let at = point(id, npc.at);
                tiles.remove(&at);
                sea.remove(&at);
            }
            for w in &p.warps {
                let [to, i] = w.to;
                if w.kind == Landing || !plans.contains_key(&to) {
                    continue;
                }
                links
                    .entry(approach(id, w))
                    .or_default()
                    .push(approach(to, &plans[&to].warps[i]));
            }
        }
        // The old pier maps 804 and 819 to 827 only receive old saves.
        // Restrict each search to one itinerary so a detour cannot hide a broken crossing.
        let islands: Vec<_> = [650, 828]
            .into_iter()
            .chain(plans.keys().copied().filter(|z| (810..968).contains(z) && !(819..=828).contains(z)))
            .collect();
        let mut errors = vec![];
        for path in [
            &[
                473, 710, 515, 545, 521, 522, 524, 714, 527, 530, 533, 716, 620,
            ][..],
            &[496, 524, 714, 527, 530, 533, 716, 620],
            &[473, 712, 518, 575, 536, 538, 539, 542, 543, 620],
            &[521, 642, 641, 640, 440],
            &[440, 442],
            &[795, 473, 796, 495],
            &[545, 650, 828, 726],
            &[726, 728, 729, 730, 731, 732, 739, 772],
            // Return via Cerulean to reach the top of Route 5’s one-way ledges.
            &[471, 458, 700, 701, 702, 515],
            &[518, 704, 706, 705, 495],
            &[
                545, 650, 651, 652, 653, 654, 655, 656, 657, 658, 659, 660, 661, 662, 663, 664,
                665, 666, 667, 668, 669, 670, 671, 672, 673, 674, 675,
            ],
            &[620, 623, 680, 681, 682, 683, 684, 685, 686, 687, 688],
            &[428, 725, 726, 747, 742, 743, 744, 745, 746, 741, 740, 620],
            &[458, 468, 763, 764, 765],
            &[509, 511],
            &[
                748, 749, 969, 980, 968, 970, 971, 972, 973, 974, 975, 976, 977,
            ],
            islands.as_slice(),
        ] {
            let surf = path.iter().any(|id| plans[id].surfable_water);
            for &start in [path[0], *path.last().unwrap()].iter() {
                let mut todo = vec![point(start, plans[&start].spawn)];
                let mut seen = HashSet::new();
                while let Some(pos @ (m, x, z)) = todo.pop() {
                    if !tiles
                        .get(&pos)
                        .or_else(|| if surf { sea.get(&pos) } else { None })
                        .is_some_and(|id| path.contains(id))
                        || !seen.insert(pos)
                    {
                        continue;
                    }
                    todo.extend([(m, x - 1, z), (m, x + 1, z), (m, x, z - 1), (m, x, z + 1)]);
                    if let Some(dest) = links.get(&pos) {
                        todo.extend(dest);
                    }
                }
                let missing: Vec<_> = path
                    .iter()
                    .filter(|&&id| !seen.contains(&point(id, plans[&id].spawn)))
                    .collect();
                if !missing.is_empty() {
                    errors.push(format!("from {start} missing {missing:?}"));
                }
            }
        }
        assert!(errors.is_empty(), "{errors:?}");
    }

    #[test]
    fn kanto_towns_and_route_share_walkable_boundaries() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plans = read_plans(&root).unwrap();
        plans.retain(|_, p| !p.pokemon_center);
        let original = plans[&429].rows.clone();
        join_approaches(&mut plans).unwrap();
        assert_eq!(&plans[&429].rows[..56], &original[..56]);
        assert_eq!(plans[&429].spawn, [16, 48]);
        let collisions = plans
            .iter()
            .map(|(&id, p)| (id, p.validate().unwrap()))
            .collect();
        let world = layouts(&plans, &collisions).unwrap();
        let port = &world[&650];
        assert_eq!(port.matrix, world[&545].matrix);
        assert_eq!((port.origin_x, port.origin_z), (96, 288));
        // The gym shore on the west side is reached from town, not from the pier.
        for x in 27..=38 {
            assert!(!collisions[&545][31 * 64 + x] && !collisions[&650][x]);
        }
        let cols = port.bytes[4] as usize;
        let count = cols * port.bytes[6] as usize;
        let owner = |x: usize, z: usize| {
            let at = 8 + (count + z * cols + x) * 4;
            u32::from_le_bytes(port.bytes[at..at + 4].try_into().unwrap())
        };
        assert_eq!(owner(3, 10), 620); // Fuchsia owns the missing southwest block.
        assert_eq!(owner(4, 10), 650);
        assert_eq!(owner(5, 10), 650);
        let invalid = plans.get_mut(&650).unwrap();
        invalid.rows[32][0] = Cell::Auto(Grass);
        assert!(invalid.validate().is_err());
        invalid.rows[32][0] = Cell::Auto(Blocked);
        let town = &world[&428];
        let road = &world[&429];
        assert_eq!(town.matrix, road.matrix);
        let city = &world[&434];
        assert_eq!(city.matrix, road.matrix);
        assert_eq!(
            (city.origin_z, road.origin_z, town.origin_z),
            (160, 192, 256)
        );
        assert_eq!(&town.bytes[..8], &[1, 0, 0, 0, 5, 0, 14, 0]);
        let cells: Vec<_> = town.bytes[8..]
            .chunks_exact(4)
            .map(|w| u32::from_le_bytes(w.try_into().unwrap()))
            .collect();
        let empty = u32::MAX;
        assert_eq!(
            &cells[..10],
            &[671, 672, empty, empty, 684, 673, 674, 681, 682, 683]
        );
        assert_eq!((world[&452].origin_x, world[&452].origin_z), (128, 0));
        let owners = &cells[70..];
        assert_eq!(owners[4], 452);
        assert_eq!(&owners[61..64], &[726, 747, 747]);
        assert_eq!((world[&725].origin_x, world[&725].origin_z), (32, 288));
        assert_eq!((world[&726].origin_x, world[&726].origin_z), (32, 384));
        for x in 12..16 {
            assert!(!collisions[&428][31 * 32 + x] && !collisions[&725][x]);
            assert!(!collisions[&725][95 * 32 + x] && !collisions[&726][x]);
        }
        for z in 13..17 {
            assert!(!collisions[&726][32 * z + 31] && !collisions[&747][64 * z]);
        }
        // The ledge ends at x=14 and the southern cliff starts at x=20.
        for x in 15..20 {
            assert!(!collisions[&452][31 * 32 + x] && !collisions[&451][64 + x]);
        }
        assert_eq!(&owners[7..10], &[451; 3]);
        assert_eq!((world[&451].origin_x, world[&451].origin_z), (64, 32));
        for z in 46..48 {
            assert!(!collisions[&443][z * 64 + 63] && !collisions[&451][(z - 32) * 96]);
        }
        assert_eq!(&owners[..2], &[443; 2]);
        for (i, (chunk, owner)) in [
            (661, 440),
            (662, 440),
            (663, 440),
            (656, 434),
            (650, 429),
            (651, 429),
            (649, 428),
            (1373, 725),
            (1374, 725),
            (1375, 725),
            (1376, 726),
        ]
        .into_iter()
        .enumerate()
        {
            let at = 10 + 5 * i;
            // Route 22 fills the block immediately west of Viridian City.
            let west = if owner == 434 {
                (1470, 748)
            } else {
                (empty, empty)
            };
            assert_eq!(&cells[at..at + 2], &[west.0, chunk]);
            assert_eq!(&owners[at..at + 2], &[west.1, owner]);
        }
        let north = &world[&443];
        let south = &world[&440];
        assert_eq!(
            (north.origin_x, south.origin_x, south.origin_z),
            (0, 32, 64)
        );
        for x in 11..14 {
            assert!(!collisions[&443][63 * 64 + 32 + x] && !collisions[&440][x]);
            for row in &south.rows[62..74] {
                assert_eq!(row[32 + x].terrain(), PathTile);
            }
        }
        assert_eq!(world[&440].matrix, city.matrix);
        for x in 10..14 {
            assert!(!collisions[&440][95 * 32 + x] && !collisions[&434][x]);
        }
        for x in 14..18 {
            for z in 28..32 {
                assert!(!collisions[&434][z * 32 + x]);
                assert_eq!(
                    city.rows[city.origin_z + z][city.origin_x + x].terrain(),
                    PathTile
                );
            }
            assert!(!collisions[&429][x]);
            assert_eq!(
                road.rows[road.origin_z][road.origin_x + x].terrain(),
                PathTile
            );
        }
        for x in 16..18 {
            assert!(!collisions[&429][63 * 32 + x] && !collisions[&428][x]);
            for z in 56..64 {
                assert_eq!(
                    road.rows[road.origin_z + z][road.origin_x + x].terrain(),
                    PathTile
                );
            }
        }
    }

    #[test]
    fn approach_cannot_overwrite_playable_tiles() {
        let mut plans =
            read_plans(&Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans")).unwrap();
        plans
            .get_mut(&428)
            .unwrap()
            .north_approach
            .push(vec![Cell::Auto(Grass); 32]);
        assert!(join_approaches(&mut plans).is_err());
    }

    #[test]
    fn tilt_box_moves_with_the_matrix_and_rejects_empty_bounds() {
        let camera = FieldCamera::Tilt([1, 2, 8, 9]);
        let expected = [1i32, 0, 0x544c4954, 33 << 16, 66 << 16, 40 << 16, 73 << 16];
        assert_eq!(
            camera.area(32, 64).unwrap(),
            expected.map(i32::to_le_bytes).concat()
        );
        assert!(FieldCamera::Tilt([1, 2, 1, 3]).area(0, 0).is_err());
        assert!(FieldCamera::Tilt([1, 2, 3, 0]).area(0, 0).is_err());
        assert!(camera.area(0, usize::MAX - 4).is_err());
    }

    #[test]
    fn platform_focus_moves_with_the_matrix() {
        let camera = FieldCamera::Platform([14, 12]);
        let expected = [1i32, 0, 0x54414c50, 46 << 16, 76 << 16, 0, 0];
        assert_eq!(camera.area(32, 64).unwrap(), expected.map(i32::to_le_bytes).concat());
        assert!(camera.area(usize::MAX, 0).is_err());
    }

    #[test]
    fn orbit_focus_moves_with_the_matrix() {
        let camera = FieldCamera::Orbit([32, 32]);
        let expected = [1i32, 0, 0x5442524f, 64 << 16, 96 << 16, 0, 0];
        assert_eq!(
            camera.area(32, 64).unwrap(),
            expected.map(i32::to_le_bytes).concat()
        );
        assert!(camera.area(usize::MAX, 0).is_err());
        let mut plan = Plan::blank();
        plan.camera = Some(camera);
        assert!(plan.validate().is_err());
    }

    #[test]
    fn reject_invalid_connections() {
        let mut plans = BTreeMap::new();
        for id in 428..431 {
            let mut plan = Plan {
                zone: id,
                ..Plan::blank()
            };
            for z in [0, 31] {
                plan.rows[z][16] = Cell::Auto(PathTile);
            }
            plans.insert(id, plan);
        }
        let mut collisions: BTreeMap<_, _> = plans
            .iter()
            .map(|(&id, p)| (id, p.validate().unwrap()))
            .collect();
        plans.get_mut(&428).unwrap().north = Some(999);
        assert!(layouts(&plans, &collisions).is_err());
        plans.get_mut(&428).unwrap().north = Some(429);
        plans.get_mut(&430).unwrap().north = Some(429);
        assert!(layouts(&plans, &collisions).is_err());
        plans.get_mut(&430).unwrap().north = None;
        plans.get_mut(&429).unwrap().north = Some(428);
        assert!(layouts(&plans, &collisions).is_err());
        plans.get_mut(&429).unwrap().north = None;
        assert!(layouts(&plans, &collisions).is_ok());
        collisions.get_mut(&428).unwrap()[16] = true;
        assert!(layouts(&plans, &collisions).is_err());
    }

    #[test]
    fn route_nine_connects_cerulean_and_rock_tunnel_in_both_directions() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plans = read_plans(&root).unwrap();
        plans.retain(|id, _| matches!(*id, 454 | 458 | 514 | 509 | 496 | 495));
        let collisions = plans
            .iter()
            .map(|(&id, p)| (id, p.validate().unwrap()))
            .collect();
        let world = layouts(&plans, &collisions).unwrap();
        let road = &world[&514];
        let mut walkable = std::collections::BTreeSet::new();
        for (&id, layout) in &world {
            assert_eq!(layout.matrix, road.matrix);
            let width = plans[&id].width();
            for (i, &solid) in collisions[&id].iter().enumerate() {
                if !solid {
                    walkable.insert((layout.origin_x + i % width, layout.origin_z + i / width));
                }
            }
        }
        let (x, z) = (road.origin_x, road.origin_z);
        assert_eq!(road.rows[z + 13][x - 1].terrain(), Tree);
        assert_eq!(plans[&458].rows[13][63].terrain(), Blocked);
        let town = (x - 2, z + 17);
        let tunnel = (world[&509].origin_x + 17, world[&509].origin_z + 29);
        for (start, goal) in [(town, tunnel), (tunnel, town)] {
            let mut seen = std::collections::BTreeSet::new();
            let mut stack = vec![start];
            while let Some((a, b)) = stack.pop() {
                if !walkable.contains(&(a, b)) || !seen.insert((a, b)) {
                    continue;
                }
                stack.extend([
                    (a.wrapping_sub(1), b),
                    (a + 1, b),
                    (a, b.wrapping_sub(1)),
                    (a, b + 1),
                ]);
                if matches!(road.rows[b + 1][a].terrain(), Ledge | PathLedge) {
                    stack.push((a, b + 2));
                }
            }
            assert!(seen.contains(&goal));
            // These pockets can only be reached by crossing the block boundary.
            assert!(seen.contains(&(x + 60, z + 19)));
            assert!(seen.contains(&(x + 65, z + 11)));
        }
        plans.get_mut(&514).unwrap().west_trees.push(17);
        assert!(layouts(&plans, &collisions).is_err());
    }

    #[test]
    fn route_one_has_only_normal_grass_encounters() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let plans = read_plans(&root).unwrap();
        let grass = plans[&429].grass_encounters.as_ref().unwrap();
        let mut row = plans[&429].encounters().unwrap().unwrap();
        assert_eq!(row[2], 1);
        row[2] = 0; // rustling grass has its own test
        row[104..152].fill(0);
        assert_eq!(&row[..8], &[10, 0, 0, 0, 0, 0, 0, 0]);
        for pair in row[8..56].chunks_exact(8) {
            assert_eq!(pair[0..2], [16, 0]);
            assert_eq!(pair[4..6], [19, 0]);
            assert_eq!(pair[2..4], pair[6..8]);
        }
        assert!(row[56..].iter().all(|&b| b == 0));
        let mut invalid = Encounters {
            rate: 10,
            slots: grass.slots,
        };
        invalid.slots[0] = (16, 5, 2);
        assert!(invalid.write(&mut [0; 232], 0, 8).is_err());
    }

    #[test]
    fn ground_and_surf_tables_are_independent() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let mut plans = read_plans(&root).unwrap();
        let sea = plans[&740].encounters().unwrap().unwrap();
        assert_eq!(&sea[..8], &[0, 0, 0, 2, 1, 50, 50, 0]);
        assert!(sea[8..152].iter().all(|&b| b == 0));
        assert_eq!(&sea[152..156], &[72, 0, 5, 15]);
        let coast = plans[&725].encounters().unwrap().unwrap();
        assert_eq!(coast[0], 10);
        assert_eq!(&coast[152..], &sea[152..]);
        let plan = plans.get_mut(&740).unwrap();
        plan.floor_encounters = true;
        assert!(plan.encounters().is_err());
        plan.floor_encounters = false;
        plan.surf_encounters.as_mut().unwrap().slots[4].0 = 0;
        assert!(plan.encounters().is_err());
    }

    #[test]
    fn phenomena_use_their_own_tables() {
        let mut plan = Plan::blank();
        plan.bridge_shadows = true;
        assert!(plan.encounters().is_err());
        plan.spot_encounters = Some([(83, 14, 16); 12]);
        plan.ripple_encounters = Some([(131, 25, 35); 5]);
        let row = plan.encounters().unwrap().unwrap();
        assert_eq!(&row[..8], &[0, 0, 1, 0, 1, 0, 0, 0]);
        assert_eq!(&row[104..108], &[83, 0, 14, 16]);
        assert_eq!(&row[172..176], &[131, 0, 25, 35]);
        plan.ripple_fishing = Some([(147, 20, 30); 5]);
        assert!(plan.encounters().is_err());
        plan.fishing_encounters = Some(Fishing {
            rate: 33,
            slots: [(118, 10, 10); 5],
            weights: None,
        });
        let row = plan.encounters().unwrap().unwrap();
        assert_eq!(&row[4..7], &[1, 33, 33]);
        assert_eq!(&row[192..196], &[118, 0, 10, 10]);
        assert_eq!(&row[212..216], &[147, 0, 20, 30]);
    }

    #[test]
    fn fishing_encodes_both_methods_and_validates_alternate_rods() {
        let mut plan = Plan::blank();
        let table = Fishing {
            rate: 33,
            slots: [(118, 10, 10); 5],
            weights: Some([40, 30, 20, 9, 1]),
        };
        assert_eq!(
            table.packed_weights(),
            Some(40 | 30 << 7 | 20 << 14 | 9 << 21)
        );
        plan.rod_encounters.insert(666, table);
        assert_eq!(plan.encounters().unwrap().unwrap(), [0; 232]);
        plan.fishing_encounters = plan.rod_encounters.remove(&666);
        let row = plan.encounters().unwrap().unwrap();
        assert_eq!(&row[5..7], &[33, 33]);
        assert_eq!(&row[192..212], &row[212..]);
        assert_eq!(&row[192..196], &[118, 0, 10, 10]);
        let mut bad = plan.fishing_encounters.take().unwrap();
        bad.weights = Some([40, 30, 20, 9, 0]);
        plan.rod_encounters.insert(666, bad);
        assert!(plan.encounters().is_err());
        let mut bad = plan.rod_encounters.remove(&666).unwrap();
        bad.weights = None;
        plan.rod_encounters.insert(SUPER_ROD, bad);
        assert!(plan.encounters().is_err());
    }

    #[test]
    fn forest_blocks_keep_row_major_order_and_passages() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
        let plans = read_plans(&root).unwrap();
        events::validate(&plans).unwrap();
        let forest = &plans[&442];
        assert_eq!((forest.width(), forest.rows.len()), (64, 96));
        let flags = forest.validate().unwrap();
        for index in 0..6 {
            let block = forest.block_flags(&flags, index);
            for (i, &solid) in block.iter().enumerate() {
                let x = index % 2 * 32 + i % 32;
                let z = index / 2 * 32 + i / 32;
                assert_eq!(solid, flags[z * 64 + x]);
            }
        }
        // Both approaches are reachable from the spawn (checked by validate).
        assert_eq!(forest.warps[0].at, [33, 76]);
        assert_eq!(forest.warps[1].at, [9, 21]);
        assert_eq!(forest.rows[41][44].terrain(), TallGrass);
        assert!(!flags[41 * 64 + 44]);
    }

    #[test]
    fn wide_tree_spans_four_blocks_without_opening_a_gap() {
        let mut plan = Plan::blank();
        plan.chunks = vec![665, 666, 667, 668];
        plan.rows = vec![vec![Cell::Auto(Grass); 64]; 64];
        plan.rows[31][31] = Cell::Auto(ForestTree);
        let flags = plan.validate().unwrap();
        assert_eq!(flags.iter().filter(|&&b| b).count(), 6);
        for (index, count) in [1, 2, 1, 2].into_iter().enumerate() {
            assert_eq!(
                plan.block_flags(&flags, index)
                    .iter()
                    .filter(|&&b| b)
                    .count(),
                count
            );
        }
        plan.rows[32][33] = Cell::Auto(Fence);
        assert!(plan.validate().is_err());
    }

    #[test]
    fn regional_map_matches_plans() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps");
        let plans = read_plans(&root.join("plans")).unwrap();
        let data = map_mod_dir(&root).unwrap();
        assert_eq!(
            fs::metadata(data.join("kanto.rgba")).unwrap().len(),
            256 * 168 * 4
        );
        let start = fs::read_to_string(data.join("new-game.txt")).unwrap();
        let zone = start.trim().parse::<usize>().unwrap();
        assert_eq!(plans[&zone].name, "Player's Bedroom");
        let flyover = fs::read_to_string(data.join("new-game-flyover.txt")).unwrap();
        let fields: Vec<i32> = flyover
            .split_whitespace()
            .map(|s| s.parse().unwrap())
            .collect();
        assert_eq!(fields.len(), 8);
        assert_eq!(fields[0], zone as i32);
        let exterior = fields[1] as usize;
        let village = &plans[&exterior];
        assert_eq!(village.name, "Pallet Town");
        let [x, z] = village.spawn.map(|n| n as i32);
        assert_eq!(
            village.rows[(z + fields[3]) as usize][(x + fields[2]) as usize].terrain(),
            Water
        );
        assert_eq!([x + fields[6], z + fields[7]], [12, 3]);
        let mut positions = BTreeMap::new();
        for row in fs::read_to_string(data.join("kanto.txt")).unwrap().lines() {
            let mut fields = row.splitn(4, ' ');
            let id = fields.next().unwrap().parse::<usize>().unwrap();
            let x = fields.next().unwrap().parse::<u8>().unwrap();
            let y = fields.next().unwrap().parse::<u8>().unwrap();
            assert!(y < 168 && positions.insert(id, (x, y)).is_none());
            assert_eq!(fields.next().unwrap(), plans[&id].name);
        }
        assert!(positions.contains_key(&exterior));
    }

    #[test]
    fn route_has_two_connected_blocks() {
        let mut plan: Plan =
            serde_json::from_str(include_str!("../../../../../maps/plans/route-1.json")).unwrap();
        let blocked = plan.validate().unwrap();
        assert_eq!(blocked.len(), 2048);
        assert!(blocked[39 * 32 + 23]);
        assert!(!blocked[40 * 32 + 23]);
        assert!(!blocked[31 * 32 + 13] && !blocked[32 * 32 + 13]);
        plan.chunks.pop();
        assert!(plan.validate().is_err());
    }

    #[test]
    fn stable_zones_and_duplicate_detection() {
        let dir = tempfile::tempdir().unwrap();
        let write = |name: &str, zone| {
            let plan = Plan {
                zone,
                chunks: vec![CHUNK + zone - ZONE],
                ..Plan::blank()
            };
            fs::write(dir.path().join(name), serde_json::to_vec(&plan).unwrap()).unwrap();
        };
        write("z.json", ZONE);
        write("a.json", ZONE + 1);
        let plans = read_plans(dir.path()).unwrap();
        assert_eq!(plans.keys().copied().collect::<Vec<_>>(), [ZONE, ZONE + 1]);
        write("a.json", ZONE);
        assert!(read_plans(dir.path()).is_err());
        write("a.json", ZONE - 1);
        assert!(read_plans(dir.path()).is_err());
    }

    #[test]
    fn local_ground_flags_never_open_a_wall_or_a_map_edge() {
        let mut plan = Plan::blank();
        plan.neutral_grass = vec![[0, 0]];
        assert!(plan.validate().is_err());
        plan.neutral_grass = vec![[10, 17]];
        plan.rows[8][7] = Cell::Auto(Water);
        for channel in [
            [0, 0, 1, 1],
            [7, 8, 2, 1],
            [7, 8, 0, 1],
            [7, 8, usize::MAX, 1],
        ] {
            plan.surf_channel = Some(channel);
            assert!(plan.validate().is_err());
        }
        plan.surf_channel = Some([7, 8, 1, 1]);
        assert!(plan.validate().unwrap()[8 * 32 + 7]); // Still blocked on foot.
        assert!(plan.can_surf(7, 8));
        assert!(!plan.can_surf(8, 8));
        plan.surfable_water = true;
        assert!(plan.validate().is_err());

        // A ship moored on open water closes the tiles below its hull.
        plan.surf_channel = None;
        plan.neutral_grass.clear();
        plan.rows[8][8] = Cell::Auto(Water);
        plan.props.push(Building {
            model: 43680,
            at: [7.5, 8.5],
            bounds: [7, 8, 1, 1],
            rotation: None,
            elevation: 0.,
            passable: false,
            static_pose: false,
            mirrored_stair: false,
        });
        assert!(plan.validate().unwrap()[8 * 32 + 7]);
        assert!(!plan.can_surf(7, 8) && plan.can_surf(8, 8));
        plan.props[0].passable = true;
        assert!(plan.can_surf(7, 8));
    }

    #[test]
    fn pokemon_center_wings_close_land_and_water() {
        let mut plan: Plan =
            serde_json::from_str(include_str!("../../../../../maps/plans/sevii-island-4.json")).unwrap();
        let blocked = plan.validate().unwrap();
        for z in 31..35 {
            assert!(blocked[z * plan.width() + 23] && blocked[z * plan.width() + 29]);
            assert!(!plan.can_surf(29, z));
        }
        // The tiles beside the door and the open water stay free.
        assert!(!blocked[35 * plan.width() + 23]);
        assert!(plan.can_surf(29, 35) && plan.can_surf(30, 33));
        plan.props.iter_mut().find(|p| p.model == 0).unwrap().passable = true;
        assert!(plan.can_surf(29, 33));
    }

    #[test]
    fn flat_rocks_flip_by_tile_unless_the_plan_turns_them() {
        let mut plan = Plan::blank();
        let rock = |x: usize| Building {
            model: 32791,
            at: [x as f32 + 0.5, 8.5],
            bounds: [x, 8, 1, 1],
            rotation: None,
            elevation: 0.,
            passable: false,
            static_pose: false,
            mirrored_stair: false,
        };
        plan.props = (4..24).map(rock).collect();
        let shapes = |plan: &Plan| plan.props.iter().map(|p| plan.shape(p)).collect::<Vec<_>>();
        let drawn = shapes(&plan);
        assert_eq!(drawn, shapes(&plan));
        for shape in [packs::Shape::Native, packs::Shape::Mirrored] {
            assert!(drawn.iter().filter(|s| **s == shape).count() > 4);
        }
        let blocked = plan.validate().unwrap();
        for p in &mut plan.props {
            assert_eq!(p.rotation(), 0.);
            p.rotation = Some(90.);
        }
        // A written rotation wins, and neither one moves the collisions.
        assert!(shapes(&plan).iter().all(|s| *s == packs::Shape::Native));
        assert!(plan.props.iter().all(|p| p.rotation() == 90.));
        assert_eq!(blocked, plan.validate().unwrap());
        let text = serde_json::to_string(&plan).unwrap();
        let read: Plan = serde_json::from_str(&text).unwrap();
        assert!(read.props.iter().all(|p| p.rotation == Some(90.)));
    }

    #[test]
    fn border_and_spawn() {
        let mut plan = Plan::blank();
        assert_eq!(
            plan.validate().unwrap().iter().filter(|v| !**v).count(),
            900
        );
        for spawn in [[0, 0], [32, 16], [16, 32]] {
            plan.spawn = spawn;
            assert!(plan.validate().is_err());
        }
    }

    #[test]
    fn unknown_tiles_and_tree_overlap() {
        let mut plan = Plan::blank();
        assert!(tile::legacy("?.").is_err());
        for pattern in ["TT", "T~", "T="] {
            plan.rows[5][5..7].clone_from_slice(&tile::legacy(pattern).unwrap());
            assert!(plan.validate().is_err());
        }
    }

    #[test]
    fn example_and_overlapping_props() {
        let mut plan: Plan =
            serde_json::from_str(include_str!("../../../../../maps/plans/pallet-town.json"))
                .unwrap();
        assert!(plan.validate().is_ok());
        plan.props[1].at = plan.props[0].at;
        plan.props[1].bounds = plan.props[0].bounds;
        assert!(plan.validate().is_err());
    }
}
