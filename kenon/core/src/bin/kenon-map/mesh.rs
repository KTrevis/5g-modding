//! Compile a 32 x 32 WB block with the outdoor materials of Route 1.
//! Positions are in tiles, UVs in texels. The source model has one identity node.
mod arcade;
mod decor;
mod league;
mod margins;
mod tomb;
use super::tile::Terrain;
use super::*;
use kenon_core::{
    champion::{self, half_words, keep_shape as filter_room_shape, vtx16, Point},
    nsbmd,
};
pub use champion::LAND as CHAMPION;

// Black desk_book01 and desk_book02, shared with the desks in block 506.
pub const BOOKS: [&str; 2] = ["km213_024", "km213_025"];
// Clearance for the top of the player sprite on the northernmost tile.
pub const WALL_INSET: f32 = 0.625;
pub const BACKDROP: &str = "km090_068";
/// Black's daylight falling into a cave, clear at the top and white at the bottom.
pub const DAYLIGHT: &str = "km219_047";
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

#[derive(Default)]
struct Mesh(BTreeMap<String, Vec<Face>>);

impl Mesh {
    // A single gatehouse with two independent east-west passages.
    fn double_gate(&mut self, x: f32, z: f32) {
        let [roof, brick, glass, trim] = GATE_MATERIALS;
        let east = x + 6.;
        let south = z + 11.;
        // The two roof bays meet on the central flashing.
        for i in 0..6 {
            let left = x + i as f32;
            for j in 0..11 {
                let row = z + j as f32;
                let seam = j == 4 || j == 10;
                let end = if seam { row + 0.75 } else { row + 1. };
                self.floor(roof, left, row, 3., 1., end - row);
                if seam {
                    self.floor(trim, left, end, 3., 1., 0.25);
                }
            }
        }
        for (a, b, c) in [(x, east, south), (east, x, z)] {
            for (mat, base, top, w, h) in [
                (brick, 0., 2., 96., 32.),
                (glass, 2., 2.75, 32., 16.),
                (trim, 2.75, 3., 16., 4.),
            ] {
                self.quad(
                    mat,
                    [[a, base, c], [b, base, c], [b, top, c], [a, top, c]],
                    w,
                    h,
                );
            }
        }
        for (side, dir) in [(x, -1.), (east, 1.)] {
            for (a, b, entry) in [
                (0., 1., false),
                (1., 4., true),
                (4., 8., false),
                (8., 11., true),
            ] {
                let (u, v) = if dir < 0. {
                    (z + a, z + b)
                } else {
                    (z + b, z + a)
                };
                self.quad(
                    if entry { trim } else { brick },
                    [[side, 0., u], [side, 0., v], [side, 3., v], [side, 3., u]],
                    if entry { 16. } else { 32. },
                    if entry { 16. } else { 48. },
                );
                if entry {
                    let edge = side + dir * 0.5;
                    self.quad(
                        roof,
                        [
                            [edge, 2.5, u],
                            [edge, 2.5, v],
                            [side, 2.75, v],
                            [side, 2.75, u],
                        ],
                        16.,
                        8.,
                    );
                }
            }
        }
    }

    // Red bands run across the rug, purple bands down it. Repeat only the
    // central motif along the bordered axis. Across it, split at the 64-texel
    // sheet boundary unless the plan requests a stretched motif.
    fn bordered_rug(&mut self, id: &str, [x, z, w, h]: [usize; 4], stretch: bool) {
        let red = id == "hg_i_rugred";
        let (length, span) = if red { (h, w) } else { (w, h) };
        let step = if stretch { span } else { 4 };
        for i in 0..length {
            let last = i + 1 == length;
            // Mirror the first red band at the far end. The purple sheet
            // already contains the opposite edge at columns 24..40.
            let (start, delta) = match (red, i, last) {
                (_, 0, _) => (0., 16.),
                (true, _, true) => (16., -16.),
                (true, _, false) => (16., 16.),
                (false, _, true) => (24., 16.),
                (false, _, false) => (8., 16.),
            };
            for j in (0..span).step_by(step) {
                let n = step.min(span - j);
                let texels = if stretch { 64. } else { (n * 16) as f32 };
                let (bounds, uv) = if red {
                    ([x + j, z + i, n, 1], [0., start, texels, delta])
                } else {
                    ([x + i, z + j, 1, n], [start, 0., delta, texels])
                };
                self.floor_patch(id, bounds.map(|v| v as f32), 0.025, uv);
            }
        }
    }

    fn tiled_carpet(&mut self, id: &str, [x, z, w, h]: [usize; 4], size: [usize; 2]) {
        // Imported textures may clamp. Split at each repeat, clipping the last tile.
        let [tw, th] = size.map(|n| n as f32 / 16.);
        for row in 0..(h * 16).div_ceil(size[1]) {
            for col in 0..(w * 16).div_ceil(size[0]) {
                let (u, v) = (col as f32 * tw, row as f32 * th);
                self.floor(
                    id,
                    x as f32 + u,
                    z as f32 + v,
                    0.02,
                    tw.min(w as f32 - u),
                    th.min(h as f32 - v),
                );
            }
        }
    }

    // One continuous octagonal tower. Assign each panel to its nearest
    // chunk so the field renderer can stream the four quadrants independently.
    fn mall(&mut self, [cx, cz]: [usize; 2], first: usize, start: usize) -> Vec<DoorLeaf> {
        let mut doors = Vec::new();
        let glass = [0., 0., 32., 32.];
        let trim = [0., 32., 64., 16.];
        let roof = [2., 33., 5., 2.];
        for side in 0..4 {
            let point = |mut x: f32, y: f32, mut z: f32| {
                for _ in 0..side {
                    (x, z) = (-z, x);
                }
                [
                    cx as f32 - first as f32 + x,
                    y,
                    cz as f32 - start as f32 + z,
                ]
            };
            let mut face = |p: [Point; 4], [u, v, w, h]: [f32; 4]| {
                if [0, 2]
                    .iter()
                    .any(|&axis| !(0.0..128.0).contains(&p.iter().map(|q| q[axis]).sum::<f32>()))
                {
                    return;
                }
                let (a, b, c, d) = (u + 0.25, v + 0.25, u + w - 0.25, v + h - 0.25);
                self.0
                    .entry(btx::MALL.into())
                    .or_default()
                    .push((p, [[a, d], [c, d], [c, b], [a, b]]));
            };
            // Each tier shares its edge with the diagonal return and terrace.
            for (r, half, base, levels) in [(9., 5., 0., 5), (8., 4., 15., 4), (6., 3., 27., 1)] {
                for n in 0..levels {
                    let y = base + n as f32 * 3.;
                    for (bottom, top, tex) in [(y, y + 2.6, glass), (y + 2.6, y + 3., trim)] {
                        for i in -2..2 {
                            let a = i as f32 * half / 2.;
                            let b = a + half / 2.;
                            face(
                                [
                                    point(a, bottom, r),
                                    point(b, bottom, r),
                                    point(b, top, r),
                                    point(a, top, r),
                                ],
                                tex,
                            );
                        }
                        face(
                            [
                                point(half, bottom, r),
                                point(r, bottom, half),
                                point(r, top, half),
                                point(half, top, r),
                            ],
                            tex,
                        );
                    }
                }
                let y = base + levels as f32 * 3.;
                // One eighth per triangle. Do not overlap the roof at the diagonals.
                for (a, b) in [((-half, r), (half, r)), ((half, r), (r, half))] {
                    face(
                        [
                            point(a.0, y, a.1),
                            point(b.0, y, b.1),
                            point(0., y, 0.),
                            point(0., y, 0.),
                        ],
                        roof,
                    );
                }
            }
            // Raised glass skylight with a brass rim.
            for (a, b) in [((-2., 4.), (2., 4.)), ((2., 4.), (4., 2.))] {
                let edge = |(x, z): (f32, f32), y: f32, k: f32| point(x * k, y, z * k);
                face(
                    [
                        edge(a, 30., 1.),
                        edge(b, 30., 1.),
                        edge(b, 30.5, 1.),
                        edge(a, 30.5, 1.),
                    ],
                    trim,
                );
                face(
                    [
                        edge(a, 30.5, 1.),
                        edge(b, 30.5, 1.),
                        edge(b, 31.75, 0.25),
                        edge(a, 31.75, 0.25),
                    ],
                    glass,
                );
                face(
                    [
                        edge(a, 31.75, 0.25),
                        edge(b, 31.75, 0.25),
                        point(0., 31.75, 0.),
                        point(0., 31.75, 0.),
                    ],
                    trim,
                );
            }
            // Recessed portal under a projecting marquee, built from the
            // same mullions and brass bands as the tower above.
            for (y, top, tex) in [
                (0., 3., glass),
                (3., 3.5, trim),
                (3.5, 6.5, glass),
                (6.5, 7., trim),
                (7., 10., glass),
                (10., 10.5, trim),
            ] {
                for (a, b) in [(-4., -1.5), (-1.5, 1.5), (1.5, 4.)] {
                    if y == 0. && a < 0. && b > 0. {
                        continue; // Leave the opening clear for the recessed doors.
                    }
                    face(
                        [
                            point(a, y, 16.),
                            point(b, y, 16.),
                            point(b, top, 16.),
                            point(a, top, 16.),
                        ],
                        tex,
                    );
                }
                for x in [-4., 4.] {
                    let (a, b) = if x < 0. { (9., 16.) } else { (16., 9.) };
                    face(
                        [
                            point(x, y, a),
                            point(x, y, b),
                            point(x, top, b),
                            point(x, top, a),
                        ],
                        tex,
                    );
                }
            }
            face(
                [
                    point(-4., 10.5, 16.),
                    point(4., 10.5, 16.),
                    point(4., 10.5, 9.),
                    point(-4., 10.5, 9.),
                ],
                roof,
            );
            // The door sits behind the facade. Wrap the reveals around
            // the two projecting metal jambs, with a raised sill below.
            let recess = 15.375;
            let front = 16.4375;
            let mut wall = |(a, za), (b, zb), material| {
                face(
                    [
                        point(a, 0., za),
                        point(b, 0., zb),
                        point(b, 3., zb),
                        point(a, 3., za),
                    ],
                    material,
                );
            };
            // The dark vestibule remains behind the moving glass.
            wall(
                (-1.5, recess - 0.125),
                (1.5, recess - 0.125),
                [16., 48., 16., 16.],
            );
            for (a, b, u, sign) in [(-1.5, 0., 32., -1), (0., 1.5, 48., 1)] {
                let p = [
                    point(a, 0., recess),
                    point(b, 0., recess),
                    point(b, 3., recess),
                    point(a, 3., recess),
                ];
                let [x, _, z] = point((a + b) * 0.5, 0., recess);
                if !(0.0..32.).contains(&x) || !(0.0..32.).contains(&z) {
                    continue;
                }
                let [x, _, z] = point(0., 0., 16.);
                let uv = [
                    [u + 0.25, 31.75],
                    [u + 15.75, 31.75],
                    [u + 15.75, 0.25],
                    [u + 0.25, 0.25],
                ];
                doors.push(DoorLeaf {
                    face: (p, uv),
                    center: [first as i32 + x as i32, start as i32 + z as i32],
                    direction: [1, 2, -1, -2][side] * sign,
                });
            }
            for sign in [-1., 1.] {
                let x = sign * 1.5;
                let outer = sign * 1.875;
                for (a, b, material) in [
                    ((x, recess - 0.125), (x, front), [16., 48., 16., 16.]),
                    ((x, front), (outer, front), [0., 48., 16., 16.]),
                    ((outer, front), (outer, 16.), [32., 48., 16., 16.]),
                ] {
                    if sign > 0. {
                        wall(a, b, material);
                    } else {
                        wall(b, a, material);
                    }
                }
            }
            face(
                [
                    point(-1.5, 0.0625, front),
                    point(1.5, 0.0625, front),
                    point(1.5, 0.0625, recess),
                    point(-1.5, 0.0625, recess),
                ],
                [48., 48., 16., 16.],
            );
            face(
                [
                    point(-1.5, 0., front),
                    point(1.5, 0., front),
                    point(1.5, 0.0625, front),
                    point(-1.5, 0.0625, front),
                ],
                [0., 38., 8., 2.],
            );
            let (y, top, z) = (3., 3.5, 17.);
            face(
                [
                    point(-3., y, z),
                    point(3., y, z),
                    point(3., top, z),
                    point(-3., top, z),
                ],
                trim,
            );
            face(
                [
                    point(-3., top, z),
                    point(3., top, z),
                    point(3., top, 16.),
                    point(-3., top, 16.),
                ],
                roof,
            );
            for x in [-3., 3.] {
                let (a, b) = if x < 0. { (16., z) } else { (z, 16.) };
                face(
                    [
                        point(x, y, a),
                        point(x, y, b),
                        point(x, top, b),
                        point(x, top, a),
                    ],
                    trim,
                );
            }
        }
        doors
    }

    fn quad(&mut self, material: &str, p: [Point; 4], w: f32, h: f32) {
        self.0
            .entry(material.into())
            .or_default()
            .push((p, [[0., h], [w, h], [w, 0.], [0., 0.]]));
    }

    fn floor(&mut self, name: &str, x: f32, z: f32, y: f32, w: f32, h: f32) {
        self.quad(
            name,
            [[x, y, z + h], [x + w, y, z + h], [x + w, y, z], [x, y, z]],
            w * 16.,
            h * 16.,
        );
    }

    fn room_backdrop(&mut self, [x, _, width, _]: [usize; 4], first: usize) {
        // The wide field camera can see 15 tiles past the player. Keep
        // coordinates below 48 to fit signed VTX_16 relative to (16,16).
        if x + width > first + 21 || x < first + 2 {
            self.floor(BACKDROP, -15., -15., -2., 62., 62.);
        } else {
            self.floor(BACKDROP, -12., -12., -2., 48., 48.);
        }
    }

    // Imported textures may clamp. Use one complete source image per cell,
    // cropping the UVs with the geometry at stair openings and wall insets.
    fn surface_tile(
        &mut self,
        id: &str,
        info: &textures::Surface,
        [x, y, z]: Point,
        w: f32,
        h: f32,
    ) {
        debug_assert!(w <= 1. && h <= 1.);
        self.quad(
            id,
            [[x, y, z + h], [x + w, y, z + h], [x + w, y, z], [x, y, z]],
            w * info.width as f32,
            h * info.height as f32,
        );
    }

    fn pool_quad(&mut self, points: [Point; 4], [u, v, w, h]: [f32; 4]) {
        self.0
            .entry(btx::POOL.into())
            .or_default()
            .push((points, [[u, v + h], [u + w, v + h], [u + w, v], [u, v]]));
    }

    // Keep the walkable surface and actors at the field's native height.
    // Recess the water and close only the exposed sides of each platform.
    fn pool_tile(&mut self, rows: &[Row], room: &Room, a: usize, b: usize) {
        let [left, top, w, h] = room.bounds;
        let (x, z) = (a as f32, b as f32);
        if rows[b][a].terrain() != Water {
            let surround = a == left || a + 1 == left + w || b < top + 2 || b + 1 == top + h;
            let u = if surround { 48. } else { 32. };
            self.pool_quad(
                [
                    [x, 0., z + 1.],
                    [x + 1., 0., z + 1.],
                    [x + 1., 0., z],
                    [x, 0., z],
                ],
                [u, 0., 16., 16.],
            );
            return;
        }
        // The native area animation scrolls sea_mizu1 by material name.
        // Keep the coping, ladders and shadows on the static pool sheet.
        let y = WATER_LEVEL;
        self.ground_strip("sea_mizu1", x, x + 1., z, y, 0.);
        for (dx, dz) in [(0, -1), (1, 0), (0, 1), (-1, 0)] {
            let Some(tile) = rows
                .get(b.wrapping_add_signed(dz))
                .and_then(|row| row.get(a.wrapping_add_signed(dx)))
            else {
                continue;
            };
            if tile.terrain() == Water {
                continue;
            }
            let (dx, dz) = (dx as f32, dz as f32);
            let edge = |t: f32, y: f32, inset: f32| {
                [
                    x + 0.5 + dx * (0.5 - inset) - dz * t,
                    y,
                    z + 0.5 + dz * (0.5 - inset) + dx * t,
                ]
            };
            self.pool_quad(
                [
                    edge(-0.5, y, 0.),
                    edge(0.5, y, 0.),
                    edge(0.5, 0., 0.),
                    edge(-0.5, 0., 0.),
                ],
                [32., 16., 16., 8.],
            );
            // Narrow shadow on the water just below the rim.
            self.pool_quad(
                [
                    edge(-0.5, y + 0.015625, 0.125),
                    edge(0.5, y + 0.015625, 0.125),
                    edge(0.5, y + 0.015625, 0.),
                    edge(-0.5, y + 0.015625, 0.),
                ],
                [32., 20., 16., 2.],
            );
        }
    }

    fn pool_ladder(&mut self, x: f32, z: f32, direction: f32) {
        // Tubular rails curve over the coping and descend into the water.
        for u in [x + 0.16, x + 0.84] {
            let profile = [
                (-0.27, 0.),
                (-0.27, 0.42),
                (-0.2, 0.53),
                (-0.08, 0.59),
                (0.08, 0.59),
                (0.2, 0.53),
                (0.27, 0.42),
                (0.27, WATER_LEVEL),
            ];
            for pair in profile.windows(2) {
                let [a, b] = [pair[0], pair[1]];
                let point = |(d, y): (f32, f32), s: f32| [u + s, y, z + d * direction];
                let mut face = [
                    point(a, -0.0625),
                    point(a, 0.0625),
                    point(b, 0.0625),
                    point(b, -0.0625),
                ];
                self.pool_quad(face, [32., 24., 8., 8.]);
                face.reverse();
                self.pool_quad(face, [32., 24., 8., 8.]);
            }
        }
        for y in [0.125, -0.125] {
            let z = z + direction * 0.27;
            self.pool_quad(
                [
                    [x + 0.16, y, z],
                    [x + 0.84, y, z],
                    [x + 0.84, y + 0.09, z],
                    [x + 0.16, y + 0.09, z],
                ],
                [34., 25., 3., 5.],
            );
        }
    }

    // Turn a rock around the middle of its tile, given its shape at the
    // origin. Shrink it where a corner would reach a neighbour, so rocks side
    // by side never overlap and nothing leaves the blocked tile.
    fn set_rock(&mut self, rock: Mesh, [x, z]: [usize; 2], heading: f32) {
        let (sin, cos) = heading.to_radians().sin_cos();
        let turn = |[a, y, b]: Point| {
            let (a, b) = (a - 0.5, b - 0.5);
            [a * cos + b * sin, y, b * cos - a * sin]
        };
        let reach = rock.0.values().flatten().flat_map(|(points, _)| points)
            .map(|&p| turn(p))
            .fold(0.5f32, |far, [a, _, b]| far.max(a.abs()).max(b.abs()));
        let scale = 0.5 / reach;
        let side = |a: Point, b: Point| (0..3).map(|i| (a[i] - b[i]).powi(2)).sum::<f32>().sqrt();
        for (material, faces) in rock.0 {
            // Reefs and crystals join their faces into strips by equal UVs.
            let joined = !matches!(material.as_str(), ROCK | ROCK_FACE);
            self.0.entry(material).or_default().extend(faces.into_iter().map(|(from, uv)| {
                let points = from.map(|p| {
                    let [a, y, b] = turn(p);
                    [x as f32 + 0.5 + a * scale, y, z as f32 + 0.5 + b * scale]
                });
                // A smaller side shows less of its picture, not a squeezed one.
                let height = if joined { 1. } else { side(points[3], points[0]) / side(from[3], from[0]) };
                let left = uv.iter().map(|t| t[0]).fold(f32::MAX, f32::min);
                (points, uv.map(|[u, v]| [left + (u - left) * scale, v * height]))
            }));
        }
    }

    // Taper the outcrop into the water. Use the light part of the rock
    // texture at the summit and the dark edge at the waterline.
    fn sea_rock(&mut self, x: usize, z: usize, heading: f32) {
        let mut rock = Mesh::default();
        let h = 0.375 + ((x + 3 * z) % 4) as f32 / 16.;
        let rim = [
            [0.2, 0.95],
            [0.75, 1.],
            [1., 0.7],
            [0.9, 0.25],
            [0.65, 0.],
            [0.25, 0.1],
            [0., 0.35],
            [0.05, 0.75],
        ];
        let base = rim.map(|[u, v]| [u, WATER_LEVEL, v]);
        let peak = rim.map(|[u, v]| [0.28 + u * 0.4, h - v * 0.15, 0.25 + v * 0.4]);
        for i in 0..8 {
            let j = (i + 1) % 8;
            // Mirror every other side. The ring then has no seam and packs as
            // one strip, which keeps reefs within the block budget.
            let [u, v] = if i % 2 == 0 { [0., 12.] } else { [12., 0.] };
            rock.0.entry(SEA_ROCK.into()).or_default().push((
                [base[i], base[j], peak[j], peak[i]],
                [[u, 32.], [v, 32.], [v, 0.], [u, 0.]],
            ));
        }
        for i in [1, 3, 5] {
            rock.quad(
                SEA_ROCK,
                [peak[0], peak[i], peak[i + 1], peak[i + 2]],
                12.,
                6.,
            );
        }
        self.set_rock(rock, [x, z], heading);
    }

    // Three unequal prisms on one blocked tile. Each face has its own
    // highlight so the points stay distinct under the field camera.
    fn crystals(&mut self, x: usize, z: usize, heading: f32) {
        let mut rock = Mesh::default();
        let flip = (x + z) % 2 == 0;
        // The cluster takes the full turn. Each prism only turns a little, so
        // its lit facets and its missing rear faces stay on the same side.
        let twist = ((heading + 45.) % 90. - 45.) * 0.5;
        let (sin, cos) = (twist - heading).to_radians().sin_cos();
        for (cx, cz, r, h) in [
            (0.46, 0.39, 0.34, 1.15 + (x % 3) as f32 * 0.12),
            (0.78, 0.64, 0.21, 0.77),
            (0.26, 0.75, 0.20, 0.52),
        ] {
            let center = if flip { 1. - cx } else { cx };
            let tilt = (center - 0.5) * 0.38;
            let ring = |scale: f32, rise: f32| {
                [[-1., 0.], [0., 1.], [1., 0.], [0., -1.]].map(|[a, b]: [f32; 2]| {
                    [
                        center + (a * cos + b * sin) * r * scale + tilt * rise,
                        h * rise,
                        cz + (b * cos - a * sin) * r * scale,
                    ]
                })
            };
            let base = ring(1., 0.);
            let rim = ring(0.82, 0.66);
            let tip = ring(0., 1.);
            for i in 0..4 {
                let j = (i + 1) % 4;
                for (a, b, u) in [(base, rim, 33.), (rim, tip, 49.)] {
                    // The rear vertical faces are hidden from the field camera.
                    // Keep all four sloping facets of the pointed cap.
                    if i >= 2 && u == 33. {
                        continue;
                    }
                    let u = u + i as f32 * 4.;
                    rock.0.entry(btx::ICE.into()).or_default().push((
                        [a[i], a[j], b[j], b[i]],
                        [[u, 63.], [u + 1., 63.], [u + 1., 32.], [u, 32.]],
                    ));
                }
            }
        }
        self.set_rock(rock, [x, z], heading);
    }

    fn cave_palette(&mut self, palette: CavePalette) {
        for (src, dst) in [CAVE_FLOOR, ROCK, ROCK_FACE].into_iter().zip(palette.materials()) {
            if src == dst {
                continue;
            }
            let Some(mut faces) = self.0.remove(src) else { continue };
            if src == ROCK && matches!(palette, CavePalette::Crystal) {
                // Sample all four quadrants of Black's 32 px rock sheet.
                for (points, uv) in &mut faces {
                    let [x, _, z] = points[3];
                    for [u, v] in uv {
                        *u += x.round().rem_euclid(2.) * 16.;
                        *v += z.round().rem_euclid(2.) * 16.;
                    }
                }
            }
            if src == ROCK && matches!(palette, CavePalette::Slate | CavePalette::DarkSlate) {
                // Skip the bright ledge and its fringe when tiling the crest.
                for (_, uv) in &mut faces {
                    for [_, v] in uv {
                        *v = 6. + 0.625 * *v;
                    }
                }
            }
            if src == ROCK_FACE {
                let crystal = matches!(palette, CavePalette::Crystal);
                let columns = if crystal { 4. } else { 2. };
                for (points, uv) in &mut faces {
                    let offset = (points[0][0] + points[0][2]).round().rem_euclid(columns) * 16.;
                    for [u, v] in uv {
                        *u += offset;
                        if crystal || matches!(palette, CavePalette::Slate | CavePalette::DarkSlate) {
                            *v *= 2.;
                        }
                    }
                }
            }
            self.0.entry(dst.into()).or_default().extend(faces);
        }
    }

    // Keep the walk plane intact. Offset the opening towards the viewer
    // to expose more of the far wall, even at the field camera's low angle.
    fn cave_pit(&mut self, x: f32, z: f32, ice: bool) {
        const OUTLINE: [(f32, f32); 9] = [
            (-4., -7.), (3., -7.), (7., -4.), (8., 1.), (5., 6.),
            (0., 8.), (-6., 6.), (-8., 2.), (-7., -3.),
        ];
        let point = |(a, b): (f32, f32), scale: f32, drop: f32| {
            [x + 0.5 + a * scale / 16., 0.03125, z + 0.5 + b * scale / 16. + drop]
        };
        let uv = |(a, b): (f32, f32), scale: f32| {
            [32. + a * 3.65 * scale, 32. + b * 3.55 * scale]
        };
        let center = point((0., 0.), 0., 0.125);
        for (i, &a) in OUTLINE.iter().enumerate() {
            let b = OUTLINE[(i + 1) % OUTLINE.len()];
            let f = point(a, 0.79, 0.06);
            let g = point(b, 0.79, 0.06);
            let inner_a = point(a, 0.56, 0.125);
            let inner_b = point(b, 0.56, 0.125);
            self.quad(BACKDROP, [inner_b, inner_a, center, center], 8., 8.);
            self.0.entry(PIT_WALL.into()).or_default().push((
                [inner_a, inner_b, g, f],
                [uv(a, 0.53), uv(b, 0.53), uv(b, 1.), uv(a, 1.)],
            ));
            // The rock face follows the plan's palette. Ice uses the same
            // four strips as the surrounding frozen cliffs.
            let rim = [f, g, point(b, 1., 0.), point(a, 1., 0.)];
            if ice {
                let u = (i % 4) as f32 * 16.;
                self.0.entry(btx::ICE.into()).or_default().push((
                    rim,
                    [[u, 30.], [u + 16., 30.], [u + 16., 0.], [u, 0.]],
                ));
            } else {
                self.quad(ROCK_FACE, rim, 16., 15.);
            }
        }
    }

    fn freeze_cave(&mut self) {
        if let Some(floor) = self.0.remove(CAVE_FLOOR) {
            self.0.insert(btx::FROST.into(), floor);
        }
        for material in [ROCK, ROCK_FACE, "sea_gake01"] {
            let Some(mut faces) = self.0.remove(material) else {
                continue;
            };
            for (p, uv) in &mut faces {
                let shift = (p[0][0] + p[0][2]).round().rem_euclid(4.) * 16.;
                for [u, v] in uv {
                    if material == ROCK {
                        *u = *u * 1.94;
                        *v = 32. + *v * 1.94;
                    } else {
                        *u = shift + *u * 0.98;
                        *v *= 1.95;
                    }
                }
            }
            self.0.entry(btx::ICE.into()).or_default().extend(faces);
        }
    }

    fn league_wall(&mut self, rows: &[Row], x: usize, z: usize) {
        let [roof, stone, gold, trim, cap] = LEAGUE_MATERIALS;
        let wall = |dx: isize, dz: isize| {
            rows.get(z.wrapping_add_signed(dz))
                .and_then(|r| r.get(x.wrapping_add_signed(dx)))
                .is_some_and(|c| matches!(c.terrain(), LeagueWall | LeagueArch))
        };
        let (a, b) = (x as f32, z as f32);
        let height = 1.75;
        self.floor(roof, a, b, height, 1., 1.);
        if x % 3 == 0 || !wall(-1, 0) || !wall(1, 0) {
            self.floor(cap, a + 0.25, b, height + 0.0625, 0.5, 1.);
        }
        for (dx, dz, u, v, s, t) in [
            (0, 1, a, b + 1., a + 1., b + 1.),
            (0, -1, a + 1., b, a, b),
            (-1, 0, a, b, a, b + 1.),
            (1, 0, a + 1., b + 1., a + 1., b),
        ] {
            if wall(dx, dz) {
                continue;
            }
            let pier = if dx == 0 {
                x % 3 == 0 || !wall(-1, 0) || !wall(1, 0)
            } else {
                z % 3 == 0
            };
            for (mat, low, high) in [
                (if pier { gold } else { stone }, 0., 1.5),
                (trim, 1.5, height),
            ] {
                self.quad(
                    mat,
                    [[u, low, v], [s, low, t], [s, high, t], [u, high, v]],
                    16.,
                    (high - low) * 16.,
                );
            }
            if dz == 1 || dx != 0 {
                self.floor(
                    cap,
                    a + if dx == 1 { 0.8 } else { 0. },
                    b + if dz == 1 { 0.8 } else { 0. },
                    height + 0.04,
                    if dx == 0 { 1. } else { 0.2 },
                    if dx == 0 { 0.2 } else { 1. },
                );
            }
        }
        if rows[z][x].terrain() == LeagueArch {
            for i in 0..5 {
                let left = a + i as f32;
                let right = left + 1.;
                let rise = |j: usize| {
                    if j == 0 || j == 5 {
                        height
                    } else {
                        height + 0.75
                    }
                };
                let (l, r) = (rise(i), rise(i + 1));
                self.quad(
                    roof,
                    [
                        [left, l + 0.25, b + 1.],
                        [right, r + 0.25, b + 1.],
                        [right, r + 0.25, b],
                        [left, l + 0.25, b],
                    ],
                    16.,
                    16.,
                );
                for (mat, lo, hi) in [(gold, 0., 0.1), (stone, 0.1, 0.25)] {
                    // Project onto the facade so the rising ends keep the same
                    // texel density as the horizontal lintel.
                    let front = [
                        [left, l + lo, b + 1.],
                        [right, r + lo, b + 1.],
                        [right, r + hi, b + 1.],
                        [left, l + hi, b + 1.],
                    ];
                    let uv = front.map(|[x, y, _]| [(x - left) * 16., (height + 1. - y) * 16.]);
                    self.0.entry(mat.into()).or_default().push((front, uv));
                }
            }
        }
    }

    fn stone_post(&mut self, x: f32, z: f32) {
        // A single tapered shaft and cap keep the northern maze within
        // the field map buffer. The camera never sees the north face.
        // Dressed stone: the plain cap texture reads as a missing one outdoors.
        let [_, stone, ..] = LEAGUE_MATERIALS;
        let ring = |i: f32, y| {
            [
                [x + i, y, z + i],
                [x + i, y, z + 1. - i],
                [x + 1. - i, y, z + 1. - i],
                [x + 1. - i, y, z + i],
            ]
        };
        let base = ring(0.06, 0.);
        let top = ring(0.16, 0.9);
        for i in 0..3 {
            self.quad(stone, [base[i], base[i + 1], top[i + 1], top[i]], 16., 16.);
        }
        self.floor(stone, x + 0.1, z + 0.1, 0.9, 0.8, 0.8);
    }

    // Bake rubble into the floor to keep dense rooms within the field object budget.
    fn rubble(&mut self, [x, z]: [usize; 2], heading: f32) {
        let mut rock = Mesh::default();
        let h = 0.5 + ((x + 3 * z) % 4) as f32 * 0.0625;
        let base = [[0., 0., 0.9], [0.9, 0., 1.], [1., 0., 0.12], [0.1, 0., 0.]];
        let top = [
            [0.23, h, 0.72],
            [0.76, h - 0.1, 0.8],
            [0.82, h, 0.3],
            [0.34, h + 0.1, 0.16],
        ];
        for i in 0..4 {
            let j = (i + 1) % 4;
            rock.quad(ROCK_FACE, [base[i], base[j], top[j], top[i]], 16., 11.);
        }
        rock.quad(ROCK, top, 16., 16.);
        self.set_rock(rock, [x, z], heading);
    }

    // Eight uneven sides of bare rock, and snow that overhangs them a little.
    // Each tile turns and stretches its own.
    fn snowy_rock(&mut self, [x, z]: [f32; 2], tile: [i32; 2]) {
        let seed = (tile[0] * 7 + tile[1] * 13).rem_euclid(16);
        let tall = 0.85 + (seed % 4) as f32 * 0.1;
        let ring = |radius: f32, y: f32| -> [Point; 8] {
            std::array::from_fn(|i| {
                let angle = (i as f32 + seed as f32 / 16.) * std::f32::consts::FRAC_PI_4;
                let radius = radius * (1. - ((i as i32 * 5 + seed) % 3) as f32 * 0.07);
                [x + 0.5 - angle.cos() * radius, y * tall, z + 0.5 + angle.sin() * radius]
            })
        };
        let (foot, shoulder) = (ring(0.49, 0.), ring(0.4, 0.52));
        let (brim, crown) = (ring(0.43, 0.49), ring(0.22, 0.72));
        let snow = |p: Point| [p[0] * 16., p[2] * 16.];
        for i in 0..8 {
            let j = (i + 1) % 8;
            let u = (i % 4) as f32 * 8.;
            self.0.entry(SEA_ROCK.into()).or_default().push((
                [foot[i], foot[j], shoulder[j], shoulder[i]],
                [[u, 14.], [u + 6., 14.], [u + 5., 5.], [u, 5.]],
            ));
            let cap = [brim[i], brim[j], crown[j], crown[i]];
            self.0.entry("grass01ax".into()).or_default().push((cap, cap.map(snow)));
        }
        for i in [0, 2, 4] {
            let top = [crown[0], crown[i + 1], crown[i + 2], crown[(i + 3) % 8]];
            self.0.entry("grass01ax".into()).or_default().push((top, top.map(snow)));
        }
    }

    fn spiral(&mut self, landing: Option<&super::Building>) -> usize {
        use std::f32::consts::PI;
        // Match flight_at in patch_ov021_field_camera.c, in tile units.
        let (cx, cz, side, radius, steps, rise) = match landing {
            None => (16., 16., 0., 6., 48, 9.),
            Some(p) => {
                let [left, row, _, _] = p.bounds;
                let side = if row >= 16 { 0. } else if left > 14 { 1. } else { -1. };
                (left as f32 - 0.5 - side * 7.5,
                 row as f32 + 0.5 - if side == 0. { 7.5 } else { 0. },
                 side, 7.5, 64, 10.)
            }
        };
        let sign = if side < 0. { -1. } else { 1. };
        let point = |i: usize, r: f32, h| {
            let a = side * PI / 2. + sign * i as f32 * PI / 32.;
            let t = if landing.is_some() { (i as f32 / 16.).min(1.) } else { 0. };
            [cx + (14.5 - cx) * t + r * a.sin(), h, cz + (13.5 - cz) * t + r * a.cos()]
        };
        let faces = self.0.entry(btx::GRAVES.into()).or_default();
        let tile = |u, v, w, h| [[u, v+h], [u+w, v+h], [u+w, v], [u, v]];
        let stone = tile(2., 0., 12., 4.);
        let dark = tile(2., 17., 12., 12.);
        let gold = tile(18., 0., 12., 4.);
        let width = if landing.is_some() { 0.92 } else { 1.5 };
        let (inner, outer) = (radius-width, radius+width);
        let height = |i: usize| rise * i as f32 / steps as f32;
        // Continue just beyond the warp so the last tread stays out of view.
        let drawn = if landing.is_some() { steps + 8 } else { steps };
        for i in 0..drawn {
            let y = height(i);
            let top = height(i+1);
            let panel = |r, low, high| [point(i, r, y+low), point(i+1, r, top+low),
                                       point(i+1, r, top+high), point(i, r, y+high)];
            faces.push(([point(i, outer, top), point(i+1, outer, top),
                         point(i+1, inner, top), point(i, inner, top)], stone));
            faces.push(([point(i, inner, y), point(i, outer, y),
                         point(i, outer, top), point(i, inner, top)], dark));
            faces.push((panel(outer, -0.5, 0.2), dark));
            faces.push((panel(outer, 0.7, 0.82), gold));
            if i % 2 == 0 {
                faces.push(([point(i, outer, y), point(i, outer-0.18, y),
                             point(i, outer-0.18, y+0.8), point(i, outer, y+0.8)], dark));
                faces.push((panel(outer-0.02, 0., 0.74), tile(1., 16., 3., 12.)));
            }
            if landing.is_some() {
                let mut inside = panel(inner, -0.5, 0.2);
                inside.reverse();
                faces.push((inside, dark));
                faces.push((panel(inner, 0.2, 0.32), gold));
            }
        }
        if landing.is_none() {
            for i in 0..64 {
                let column = |r, low, high| [point(i, r, low), point(i+1, r, low),
                                              point(i+1, r, high), point(i, r, high)];
                faces.push((column(inner, -20., 22.), dark));
                if i % 4 == 0 {
                    faces.push((column(inner+0.08, -20., 22.), tile(2., 3., 12., 9.)));
                    let y = height(i);
                    faces.push((column(inner+0.12, y+1.5, y+2.9), tile(16., 0., 16., 16.)));
                }
            }
        }
        if sign < 0. {
            for (points, _) in faces { points.reverse(); }
        }
        drawn
    }

    fn grave(&mut self, [x, z]: [usize; 2], gold: bool) {
        let (x, z) = (x as f32, z as f32);
        let u = if gold { 16. } else { 0. };
        let mut face = |points, v: f32| {
            self.0.entry(btx::GRAVES.into()).or_default().push((
                points,
                [[u, v + 16.], [u + 16., v + 16.], [u + 16., v], [u, v]],
            ))
        };
        let ring = |d: f32, y| {
            [
                [x + d, y, z + 0.8 - d],
                [x + 1. - d, y, z + 0.8 - d],
                [x + 1. - d, y, z + 0.2 + d],
                [x + d, y, z + 0.2 + d],
            ]
        };
        let bottom = ring(0.06, 0.);
        let top = ring(0.14, 0.875);
        for i in 0..4 {
            let j = (i + 1) % 4;
            face(
                [bottom[i], bottom[j], top[j], top[i]],
                if i == 0 { 0. } else { 16. },
            );
        }
        face(top, 32.);
    }

    // Join neighbouring sections of a recessed back wall, facing the room.
    fn lift_frame(&mut self, x: f32, z: f32) -> Result<()> {
        let source = rom_asset!("assets/models/hgss/silph/303.nsbmd");
        let model = nsbmd::parse(source).ok_or("Invalid lobby model")?;
        let draw = model.draws.iter()
            .find(|d| model.materials[d.material].texture.as_deref() == Some("ele_ent"))
            .ok_or("Missing elevator entrance")?;
        let faces = self.0.entry(btx::LIFT_FRAME.into()).or_default();
        for tri in &model.shapes[draw.shape] {
            let verts = [tri[0], tri[1], tri[2], tri[2]];
            // Original entry is centred at x=3.5, z=2.5 on the upper gallery.
            let points = verts.map(|v| [
                x + v.pos[0] * 4. + 12.5,
                v.pos[1] * 4. - 1.8125,
                z + v.pos[2] * 4. + 13.5,
            ]);
            let offset = if tri[0].uv[1] < 0. { 32. } else { 0. };
            faces.push((points, verts.map(|v| [v.uv[0], v.uv[1] + offset])));
        }
        let front = z + 0.0625;
        self.quad(BACKDROP, [
            [x - 0.875, 0., front], [x + 0.875, 0., front],
            [x + 0.875, 1.8125, front], [x - 0.875, 1.8125, front],
        ], 16., 16.);
        Ok(())
    }

    /// The dark opening behind a door leaf, one tile along `[dx, dz]`.
    fn doorway(&mut self, [x, z]: [f32; 2], [dx, dz]: [f32; 2]) {
        let point = |u: f32, h: f32| [x + dx * u, h, z + dz * u];
        self.quad(
            BACKDROP,
            [point(0.06, 0.), point(0.94, 0.), point(0.94, 1.5625), point(0.06, 1.5625)],
            12.,
            12.,
        );
    }

    fn wall_step(&mut self, material: &str, x: f32, from: usize, to: usize) {
        for row in from.min(to)..from.max(to) {
            let z = row as f32 - WALL_INSET;
            let (a, b) = if from < to { (z, z + 1.) } else { (z + 1., z) };
            self.wall_panel(material, [x, a], [x, b]);
        }
    }

    fn wall_panel(&mut self, material: &str, [x, z]: [f32; 2], [u, v]: [f32; 2]) {
        let points = [[x, 0., z], [u, 0., v], [u, 3.25, v], [x, 3.25, z]];
        if material == btx::POOL {
            self.pool_quad(points, [0., 32., 16., 32.]);
        } else {
            self.quad(material, points, 16., 32.);
        }
    }

    // Use the same union of rectangles for collisions and visible edges.
    fn partition(&mut self, p: &Partitions, x: f32, z: f32, neighbours: [bool; 4], south_corners: [bool; 2]) {
        let [north, east, south, west] = neighbours;
        if p.railings {
            let (left, right) = (x + 0.4375, x + 0.5625);
            self.floor(&p.cap, left, z, 0.75, right - left, 1.);
            for (a, b) in [(left, z), (right, z + 1.)] {
                let end = if a == left { z + 1. } else { z };
                self.quad(&p.side, [[a, 0., b], [a, 0., end], [a, 0.75, end], [a, 0.75, b]], 16., 32.);
            }
            for (joined, a, b, end) in [(north, right, left, z), (south, left, right, z + 1.)] {
                if !joined {
                    self.quad(&p.trim, [[a, 0., end], [b, 0., end], [b, 0.75, end], [a, 0.75, end]], 2., 12.);
                }
            }
            return;
        }
        // Leave clearance for field sprites in the row facing a high wall.
        let depth = if p.tall && !south { 0.5 } else { 1. };
        let end = z + depth;
        let edge = |joined| if joined { 0. } else { 0.0625 };
        let (left, right) = (x + edge(west), x + 1. - edge(east));
        let (back, front) = (z + edge(north), end - edge(south));
        let height = if p.tall || (p.pillars && !neighbours.contains(&true)) {
            2.
        } else {
            1.
        };
        self.floor(&p.trim, x, z, height, 1., depth);
        // Sample inside the slab so its bevel does not repeat at each join.
        let y = height + 0.03125;
        self.0.entry(p.cap.clone()).or_default().push((
            [
                [left, y, front],
                [right, y, front],
                [right, y, back],
                [left, y, back],
            ],
            [[3., 13.], [13., 13.], [13., 3.], [3., 3.]],
        ));
        // At an inside corner the last half of the adjoining side
        // becomes visible where the neighbouring facade steps back.
        let [se, sw] = south_corners;
        let side_start = |joined| if joined { z + 0.5 } else { z };
        for (joined, [a, b], [c, d]) in [
            (south, [x, end], [x + 1., end]),
            (east && (!p.tall || !south || se), [x + 1., end], [x + 1., side_start(east)]),
            (north, [x + 1., z], [x, z]),
            (west && (!p.tall || !south || sw), [x, side_start(west)], [x, end]),
        ] {
            if joined {
                continue;
            }
            for (mat, low, high) in [
                (&p.side, 0., height - 0.25),
                (&p.trim, height - 0.25, height),
            ] {
                self.quad(
                    mat,
                    [[a, low, b], [c, low, d], [c, high, d], [a, high, b]],
                    16.,
                    (high - low) * 16.,
                );
            }
        }
    }

    // Octagonal contours keep the ledge continuous around the clipped corners.
    fn cave(&mut self, x: f32, z: f32) {
        let contour = |inset: f32, y: f32, cut: f32| {
            let (l, r) = (x + inset, x + 8. - inset);
            let (n, s) = (z + inset, z + 6. - inset);
            [
                [l + cut, y, s],
                [r - cut, y, s],
                [r, y, s - cut],
                [r, y, n + cut],
                [r - cut, y, n],
                [l + cut, y, n],
                [l, y, n + cut],
                [l, y, s - cut],
            ]
        };
        let base = contour(0., 0., 0.5);
        let ledge = contour(0.375, 1.875, 0.375);
        let upper = contour(1.125, 1.875, 0.375);
        let summit = contour(1.5, 3.125, 0.375);
        for (lower, higher, material, height, start) in [
            (base, ledge, "yamagake01", 32., 1),
            (ledge, upper, "gake_futa", 12., 0),
            (upper, summit, "yamagake01", 24., 0),
        ] {
            for i in start..8 {
                let j = (i + 1) % 8;
                let [a, b] = [lower[i], lower[j]];
                let width = (b[0] - a[0]).hypot(b[2] - a[2]);
                self.quad(material, [a, b, higher[j], higher[i]], width * 16., height);
            }
        }

        // Leave the opening in the south wall and recess the shadow behind it.
        // Lift the threshold above the grass plane to avoid depth fighting.
        let left = [x + 3.875, 0.03125, z + 6.];
        let right = [x + 5.125, 0.03125, z + 6.];
        let lintel_l = [x + 3.875, 1.875, z + 5.625];
        let lintel_r = [x + 5.125, 1.875, z + 5.625];
        self.quad("yamagake01", [base[0], left, lintel_l, ledge[0]], 54., 32.);
        self.quad("yamagake01", [right, base[1], ledge[1], lintel_r], 38., 32.);
        let mouth = [
            left,
            right,
            [x + 5.125, 1.25, z + 5.75],
            [x + 4.875, 1.625, z + 5.675],
            [x + 4.125, 1.625, z + 5.675],
            [x + 3.875, 1.25, z + 5.75],
        ];
        let arch_l = [x + 4.125, 1.875, z + 5.625];
        let arch_r = [x + 4.875, 1.875, z + 5.625];
        self.quad(
            "yamagake01",
            [mouth[5], mouth[4], arch_l, lintel_l],
            4.,
            10.,
        );
        self.quad("yamagake01", [mouth[4], mouth[3], arch_r, arch_l], 12., 4.);
        self.quad(
            "yamagake01",
            [mouth[3], mouth[2], lintel_r, arch_r],
            4.,
            10.,
        );
        self.floor("gake01a2", x + 3.875, z + 5.8125, 0.0625, 1.25, 0.1875);
        let back = mouth.map(|[u, y, _]| [u, y, z + 5.25]);
        for i in 0..6 {
            let j = (i + 1) % 6;
            self.quad(BACKDROP, [mouth[i], mouth[j], back[j], back[i]], 16., 12.);
        }
        self.quad(BACKDROP, [back[0], back[1], back[2], back[5]], 16., 16.);
        self.quad(BACKDROP, [back[5], back[2], back[3], back[4]], 16., 16.);

        self.floor("gake_futa", x + 1.5, z + 1.875, 3.125, 5., 2.25);
        for [a, b, c, d] in [[0, 1, 2, 7], [6, 3, 4, 5]] {
            self.quad(
                "gake_futa",
                [summit[a], summit[b], summit[c], summit[d]],
                80.,
                6.,
            );
        }
    }

    fn pipe(&mut self, [left, right, row]: [usize; 3]) {
        let (l, r, z) = (left as f32 + 0.5, right as f32 + 0.5, row as f32);
        // Taper the collars into the tube. Both ends terminate inside the machines.
        let profile = [
            (l, 0.31),
            (l + 1., 0.31),
            (l + 1.0625, 0.375),
            (l + 1.25, 0.375),
            (l + 1.3125, 0.25),
            (r - 1.3125, 0.25),
            (r - 1.25, 0.375),
            (r - 1.0625, 0.375),
            (r - 1., 0.31),
            (r, 0.31),
        ];
        for i in 0..8 {
            let point = |(x, radius): (f32, f32), side: usize| {
                let angle = (side as f32 - 2.) * std::f32::consts::FRAC_PI_4;
                [x, 2.25 + radius * angle.sin(), z + radius * angle.cos()]
            };
            let v = (i * 2) as f32;
            for (j, pair) in profile.windows(2).enumerate() {
                let u = if j == 4 { 0. } else { 16. };
                self.0.entry(btx::PIPE.into()).or_default().push((
                    [
                        point(pair[0], i),
                        point(pair[1], i),
                        point(pair[1], i + 1),
                        point(pair[0], i + 1),
                    ],
                    [[u, v], [u + 16., v], [u + 16., v + 2.], [u, v + 2.]],
                ));
            }
        }
    }

    fn hedge(&mut self, rows: &[Row], x: usize, z: usize) {
        let joined = |x: usize, z: usize| {
            rows.get(z)
                .and_then(|row| row.get(x))
                .is_some_and(|t| t.terrain() == Hedge)
        };
        // Every tile sharing a vertex must compute the same bevel, even at a bend
        // or across a block boundary. Pull the crown towards the occupied cells.
        let crown = |[x, z]: [usize; 2]| {
            let west = x.wrapping_sub(1);
            let north = z.wrapping_sub(1);
            let [nw, ne, sw, se] = [
                joined(west, north),
                joined(x, north),
                joined(west, z),
                joined(x, z),
            ]
            .map(i32::from);
            let inset = |v: i32| v.signum() as f32 * 0.1875;
            [
                x as f32 + inset(ne + se - nw - sw),
                0.875,
                z as f32 + inset(sw + se - nw - ne),
            ]
        };
        let corners = [[x, z + 1], [x + 1, z + 1], [x + 1, z], [x, z]];
        let top = corners.map(crown);
        self.0
            .entry("ki02bx".into())
            .or_default()
            .push((top, [[8., 24.], [24., 24.], [24., 8.], [8., 8.]]));
        for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
            if joined(x.wrapping_add_signed(dx), z.wrapping_add_signed(dz)) {
                continue;
            }
            let j = (i + 1) % 4;
            let [l, t] = corners[i].map(|v| v as f32);
            let [r, u] = corners[j].map(|v| v as f32);
            let edge = [[l, 0.625, t], [r, 0.625, u]];
            self.quad(
                "mori01a",
                [[l, 0., t], [r, 0., u], edge[1], edge[0]],
                16.,
                10.,
            );
            self.quad("mori01a", [edge[0], edge[1], top[j], top[i]], 16., 5.);
        }
    }

    // The sheet holds the flowered top on its left and the side, lying down, on
    // its right. Both repeat once per tile along the hedge.
    fn flower_hedge(&mut self, rows: &[Row], x: usize, z: usize) {
        const TOP: f32 = 0.75;
        // The top overhangs the sides, so its scalloped rim never shows a gap.
        const INSET: f32 = 0.125;
        let joined = |dx: isize, dz: isize| {
            rows.get(z.wrapping_add_signed(dz))
                .and_then(|row| row.get(x.wrapping_add_signed(dx)))
                .is_some_and(|t| t.terrain() == FlowerHedge)
        };
        let (l, t) = (x as f32, z as f32);
        let (r, b) = (l + 1., t + 1.);
        let crown = [[l, TOP, b], [r, TOP, b], [r, TOP, t], [l, TOP, t]];
        let uv = if joined(-1, 0) || joined(1, 0) {
            [[18., 0.], [18., 16.], [0., 16.], [0., 0.]]
        } else {
            [[0., 16.], [18., 16.], [18., 0.], [0., 0.]]
        };
        let sheet = self.0.entry("plant01".into()).or_default();
        sheet.push((crown, uv));
        for (dx, dz) in [(0, 1), (1, 0), (0, -1), (-1, 0)] {
            if joined(dx, dz) {
                continue;
            }
            let (nx, nz) = (dx as f32, dz as f32);
            // Left and right ends of the side seen from outside, pulled in where
            // the hedge stops so that two sides meet at the corner.
            let end = |side: isize, y: f32| {
                let (sx, sz) = (dz * side, -dx * side);
                let along = if joined(sx, sz) { 0.5 } else { 0.5 - INSET };
                [
                    l + 0.5 + nx * (0.5 - INSET) + sx as f32 * along,
                    y,
                    t + 0.5 + nz * (0.5 - INSET) + sz as f32 * along,
                ]
            };
            sheet.push((
                [end(-1, 0.), end(1, 0.), end(1, TOP), end(-1, TOP)],
                [[31., 0.], [31., 16.], [20., 16.], [20., 0.]],
            ));
        }
    }

    // Continue the forest beyond the playable block, including the corners
    // visible when looking north. The northern approach owns its full width.
    fn forest_edges(&mut self) {
        for x in [-12., 32.] {
            self.floor("grass01ax", x, -10., 0., 12., 42.);
        }
        for z in (-8..24).step_by(2) {
            let west = if z < 0 { -2 } else { -1 };
            for offset in [0, 2, 4, 6] {
                let x = west - offset;
                self.tree(x as f32, z as f32, 2.);
                self.tree((30 - x) as f32, z as f32, 2.);
            }
        }
    }

    /// A run of one row, drawn from `corner`.
    fn tall_grass(&mut self, x: usize, end: usize, z: usize, [left, top]: [f32; 2]) {
        // Route 1 layers leaf textures at three different heights.
        for (texture, y) in [("kusa_ec3", 0.125), ("kusa_ec2", 0.375), ("kusa_ec1", 0.5)] {
            if !wind::sways(texture) {
                self.floor(texture, left, top, y, (end - x) as f32, 1.);
                continue;
            }
            // Whole repeats of the picture tell the wind when each
            // patch moves. They do not show when it is still.
            for (from, to, repeats) in wind::runs(x, end, z) {
                self.floor(texture, left + (from - x) as f32, top, y, (to - from) as f32, 1.);
                for uv in &mut self.0.get_mut(texture).unwrap().last_mut().unwrap().1 {
                    uv[0] += repeats[0] as f32 * 16.;
                    uv[1] += repeats[1] as f32 * 16.;
                }
            }
        }
    }

    fn tree(&mut self, x: f32, z: f32, width: f32) {
        let depth = width.min(2.);
        let scale = if width == 1. { 0.3 } else { 1. };
        // Crossed vertical sheets and horizontal crowns, like ki02 on Route 1.
        for (mat, y) in [("ki02c", 0.0625), ("ki02bx", 1.375), ("ki02dx", 2.90625)] {
            self.quad(
                mat,
                [
                    [x, y * scale, z + depth],
                    [x + width, y * scale, z + depth],
                    [x + width, y * scale, z],
                    [x, y * scale, z],
                ],
                32.,
                32.,
            );
        }
        self.quad(
            "ki02ax",
            [
                [x, 0., z + depth / 2.],
                [x + width, 0., z + depth / 2.],
                [x + width, 3.5 * scale, z + depth / 2.],
                [x, 3.5 * scale, z + depth / 2.],
            ],
            32.,
            64.,
        );
        self.quad(
            "ki02ax",
            [
                [x + width / 2., 0., z],
                [x + width / 2., 0., z + depth],
                [x + width / 2., 3.5 * scale, z + depth],
                [x + width / 2., 3.5 * scale, z],
            ],
            32.,
            64.,
        );
    }

    // hashi01a contains a post cap, a dark beam and a board with a nail at the left.
    fn timber(&mut self, points: [Point; 4], [u, v, w, h]: [f32; 4]) {
        self.0
            .entry("hashi01a".into())
            .or_default()
            .push((points, [[u, v + h], [u + w, v + h], [u + w, v], [u, v]]));
    }

    fn bridge_deck(&mut self, row: &Row, x: usize, end: usize, z: f32) {
        let rail = |i| row.get(i).is_some_and(|c: &Cell| c.terrain() == Fence);
        let left = x as f32 - if rail(x.wrapping_sub(1)) { 0.5 } else { 0. };
        let right = end as f32 + if rail(end) { 0.5 } else { 0. };
        // A stock board spans at most four tiles including rail overhangs.
        // Measure from the real bank, not from the current block boundary.
        let mut bank = x;
        while bank > 0 && row[bank - 1].terrain() == BridgeTile {
            bank -= 1;
        }
        let origin = bank as f32 - if rail(bank.wrapping_sub(1)) { 0.5 } else { 0. };
        let mut far = end;
        while row.get(far).is_some_and(|c| c.terrain() == BridgeTile) {
            far += 1;
        }
        let limit = far as f32 + if rail(far) { 0.5 } else { 0. };
        let half = ((limit - origin) / 2.).min(2.);
        let y = 0.03125;
        let mut a = left;
        while a < right {
            let index = ((a - origin) / half).floor();
            let start = origin + index * half;
            // Nails sit at the outer end of each pair of boards. Past the 21
            // texels of the nailed end, the grain runs back on itself.
            let (nail, away) = if index as usize % 2 == 0 {
                (start, 1.)
            } else {
                (start + half, -1.)
            };
            let fold = nail + away * NAILED_END;
            let mut b = (start + half).min(right);
            if fold > a + 0.001 && fold < b - 0.001 {
                b = fold;
            }
            let grain = |x: f32| {
                let t = (x - nail).abs();
                11. + 16. * if t > NAILED_END { 2. * NAILED_END - t } else { t }
            };
            let (from, to) = (grain(a), grain(b));
            self.timber(
                [[a, y, z + 1.], [b, y, z + 1.], [b, y, z], [a, y, z]],
                [from, 0., to - from, 16.],
            );
            a = b;
        }
    }

    // Rotate the boards of a two-tile deck by 90 degrees.
    // Read the neighbouring row across chunk boundaries to keep nails outside.
    fn bridge_ew(&mut self, rows: &[Row], x: usize, z: usize) {
        let south = z > 0 && rows[z - 1][x].terrain() == BridgeEw;
        let middle = south
            && rows
                .get(z + 1)
                .is_some_and(|row| row[x].terrain() == BridgeEw);
        let (u, w) = if middle {
            // The centre board of a wide pier has no nail on either end.
            (16., 16.)
        } else if south {
            (27., -16.)
        } else {
            (11., 16.)
        };
        let y = 0.03125;
        let (left, top) = (x as f32, z as f32);
        let (right, bottom) = (left + 1., top + 1.);
        self.timber(
            [
                [left, y, top],
                [left, y, bottom],
                [right, y, bottom],
                [right, y, top],
            ],
            [u, 0., w, 16.],
        );
    }

    fn bridge_rail(&mut self, rows: &[Row], x: usize, z: usize) {
        let mid = x as f32 + 0.5;
        let back = z as f32;
        let front = back + 1.;
        let (l, r) = (mid - 0.09375, mid + 0.09375);
        let y = 11. / 16.;
        // The beam runs to the cell edge, at the same height as the bank fence.
        self.timber(
            [[l, y, front], [r, y, front], [r, y, back], [l, y, back]],
            [7., 0., 4., 16.],
        );
        for (a, b, c) in [(l, back, front), (r, front, back)] {
            self.timber(
                [[a, y - 0.1875, b], [a, y - 0.1875, c], [a, y, c], [a, y, b]],
                [11., 0., 16., 3.],
            );
        }
        let continues = |row: usize| rows.get(row).is_some_and(|r| bridge_side(r, x));
        let mut post = |start: f32| {
            let (l, r) = (mid - 0.125, mid + 0.125);
            let stop = start + 0.25;
            let corners = [[l, stop], [r, stop], [r, start], [l, start]];
            self.timber(corners.map(|[x, z]| [x, 0.875, z]), [0., 0., 6., 6.]);
            for i in 0..4 {
                let [a, b] = corners[i];
                let [c, d] = corners[(i + 1) % 4];
                self.timber(
                    [[a, 0., b], [c, 0., d], [c, 0.875, d], [a, 0.875, b]],
                    [6., 0., 5., 16.],
                );
            }
        };
        if z % 2 == 0 || !continues(z.wrapping_sub(1)) {
            post(back);
        }
        if !continues(z + 1) {
            post(front - 0.25);
        }
    }

    fn fence(&mut self, [x, z]: [f32; 2], [u, v]: [f32; 2]) {
        // saku01a is sideways. Columns 7..11 form the crossbar, 11..15
        // the pointed tips. The cap must meet the bar, not float above them.
        let faces = self.0.entry("saku01a".into()).or_default();
        let width = (u - x).hypot(v - z);
        let (dx, dz) = if x == u { (-0.0625, 0.) } else { (0., 0.0625) };
        let rail = 11. / 16.;
        faces.push((
            [[x, 0., z], [u, 0., v], [u, 1., v], [x, 1., z]],
            [[0., 0.], [0., width * 32.], [16., width * 32.], [16., 0.]],
        ));
        // Only columns 27 and 28 contain the top of the rail.
        faces.push((
            [
                [x + dx, rail, z + dz],
                [u + dx, rail, v + dz],
                [u - dx, rail, v - dz],
                [x - dx, rail, z - dz],
            ],
            [[27., 0.], [27., width * 32.], [29., width * 32.], [29., 0.]],
        ));
    }

    // A one-tile rise. Compute the inset from all four cells meeting at a
    // corner so neighbouring blocks share exactly the same crest.
    fn plateau(&mut self, rows: &[Row], x: i32, z: i32, atlas: &Atlas) {
        let tile = |a: i32, b: i32| {
            rows.get(b as usize)
                .and_then(|row| row.get(a as usize))
                .map(Cell::terrain)
        };
        let raised = |a, b| {
            matches!(
                tile(a, b),
                Some(Plateau | PlateauEdge | CavePlateau | CaveLadderDown | CaveLadderUp)
            )
        };
        let corners = [[x, z + 1], [x + 1, z + 1], [x + 1, z], [x, z]];
        let crest = corners.map(|[u, v]| {
            let mut dx = 0;
            let mut dz = 0;
            for a in [-1, 1] {
                for b in [-1, 1] {
                    // The landing and the side walls meet the steps without a bevel.
                    if tile(u + (a - 1) / 2, v + (b - 1) / 2) == Some(StairsNorth) {
                        return [u as f32, 1., v as f32];
                    }
                    if raised(u + (a - 1) / 2, v + (b - 1) / 2) {
                        dx += a;
                        dz += b;
                    }
                }
            }
            [
                u as f32 + dx as f32 * 0.1875,
                1.,
                v as f32 + dz as f32 * 0.1875,
            ]
        });
        let cave = matches!(
            tile(x, z),
            Some(CavePlateau | CaveLadderDown | CaveLadderUp)
        );
        if cave {
            self.quad(CAVE_FLOOR, crest, 16., 16.);
        } else {
            if let Some(texture) = rows[z as usize][x as usize].texture() {
                let info = &atlas[texture];
                self.quad(texture, crest, info.width as f32, info.height as f32);
            } else {
                self.quad(PLATEAU_TOP, crest, 64., 64.);
            }
        }
        for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
            if dz == 1 && tile(x, z + 1) == Some(StairsNorth) {
                continue;
            }
            if !raised(x + dx, z + dz) {
                let j = (i + 1) % 4;
                let foot = |k: usize| [corners[k][0] as f32, 0., corners[k][1] as f32];
                self.quad(
                    if cave { ROCK_FACE } else { PLATEAU_ROCK },
                    [foot(i), foot(j), crest[j], crest[i]],
                    16.,
                    16.,
                );
            }
        }
    }

    fn stairs_north(&mut self, x: f32, z: f32, width: f32) {
        // Both treads and risers use the stone strip between the side trims.
        let faces = self.0.entry(STAIR_STONE.into()).or_default();
        for column in 0..width as usize {
            let x = x + column as f32;
            let right = x + 1.;
            for step in 0..8 {
                let low = step as f32 / 8.;
                let high = low + 0.125;
                let front = z + 1. - low;
                let back = front - 0.125;
                faces.push((
                    [
                        [x, low, front],
                        [right, low, front],
                        [right, high, front],
                        [x, high, front],
                    ],
                    [[5., 8.], [21., 8.], [21., 6.], [5., 6.]],
                ));
                faces.push((
                    [
                        [x, high, front],
                        [right, high, front],
                        [right, high, back],
                        [x, high, back],
                    ],
                    [[5., 6.], [21., 6.], [21., 4.], [5., 4.]],
                ));
            }
        }
    }

    // Evaluate each shared corner in matrix space, including across chunk seams.
    fn cliff(&mut self, rows: &[Row], x: i32, z: i32) {
        let terrain = rows[z as usize][x as usize].terrain();
        let underground = matches!(terrain, CaveWall | CaveRim);
        let level = |u: i32, v: i32| {
            rows.get(v as usize)
                .and_then(|r| r.get(u as usize))
                .map_or(0, |c| match c.terrain() {
                    UpperCliff | CaveWall => 2,
                    CaveRim => 1,
                    Cliff | CliffEntrance => 1,
                    _ => 0,
                })
        };
        let height_level = level(x, z);
        let corners = [[x, z + 1], [x + 1, z + 1], [x + 1, z], [x, z]];
        let mut previous = None;
        for tier in 1..=height_level {
            let profile = |[u, v]: [i32; 2]| {
                let mut dx = 0;
                let mut dz = 0;
                for a in [-1, 1] {
                    for b in [-1, 1] {
                        if level(u + (a - 1) / 2, v + (b - 1) / 2) >= tier {
                            dx += a;
                            dz += b;
                        }
                    }
                }
                // Round exposed corners and slope the face away from the trail.
                let corner = dx != 0 && dz != 0;
                let inset = if corner { 0.4375 } else { 0.125 };
                let base = if corner { 0.25 } else { 0. };
                let ridge = (u as f32 * 0.52 + v as f32 * 0.32).sin()
                    + (v as f32 * 0.81 - u as f32 * 0.19).cos();
                let height = if dx == 0 && dz == 0 { 2.125 } else { 1.5 };
                let foot = [u as f32 + dx as f32 * base, 0., v as f32 + dz as f32 * base];
                let rim = [
                    u as f32 + dx as f32 * inset,
                    if underground {
                        // Keep the near lip below the player and ladder on the last row.
                        let rise = if dz > 0 { 0.25 } else { 0.875 };
                        0.375 + ridge * 0.06 + (tier - 1) as f32 * rise
                    } else {
                        height + ridge * 0.18 + (tier - 1) as f32 * 1.875
                    },
                    v as f32 + dz as f32 * inset,
                ];
                (foot, rim)
            };
            let points = corners.map(profile);
            let crest = points.map(|(_, rim)| rim);
            // The lower rim is also the exact base of the next wall.
            let feet = previous.unwrap_or_else(|| points.map(|(foot, _)| foot));
            previous = Some(crest);
            if tier == height_level {
                let uv = if underground {
                    [[0., 16.], [16., 16.], [16., 0.], [0., 0.]]
                } else {
                    corners
                        .map(|[u, v]| [(u - x / 2 * 2) as f32 * 16., (v - z / 2 * 2) as f32 * 16.])
                };
                self.0
                    .entry(if underground { ROCK } else { CLIFF_TOP }.into())
                    .or_default()
                    .push((crest, uv));
            }
            for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
                if level(x + dx, z + dz) >= tier {
                    continue;
                }
                let j = (i + 1) % 4;
                let u = if underground {
                    0.
                } else {
                    ((if dx == 0 { x } else { z }) % 2) as f32 * 16.
                };
                let bottom = if underground { 15. } else { 63. };
                self.0
                    .entry(if underground { ROCK_FACE } else { CLIFF_FACE }.into())
                    .or_default()
                    .push((
                        [feet[i], feet[j], crest[j], crest[i]],
                        [[u, bottom], [u + 16., bottom], [u + 16., 0.], [u, 0.]],
                    ));
            }
        }
    }

    fn cliff_entrance(&mut self, x: f32, z: f32) {
        self.wall_opening(x, z, (0, 1));
    }

    fn wall_opening(&mut self, x: f32, z: f32, (dx, dz): (isize, isize)) {
        // Rotate the dark arch toward the landing, just ahead of the rock face.
        let (dx, dz) = (dx as f32, dz as f32);
        let point = |u: f32, h: f32| {
            [
                x + 0.5 + (u - 0.5) * dz + dx * 0.53125,
                h,
                z + 0.5 - (u - 0.5) * dx + dz * 0.53125,
            ]
        };
        self.quad(
            BACKDROP,
            [
                point(0.06, 0.),
                point(0.94, 0.),
                point(0.94, 0.875),
                point(0.06, 0.875),
            ],
            12.,
            12.,
        );
        self.quad(
            BACKDROP,
            [
                point(0.06, 0.875),
                point(0.94, 0.875),
                point(0.73, 1.1875),
                point(0.27, 1.1875),
            ],
            12.,
            4.,
        );
    }

    fn side_ledge(&mut self, x: f32, z: f32, east: bool, caps: [bool; 2]) {
        let mut strip = Mesh::default();
        strip.ledge(0., 0., 1., if east { [caps[1], caps[0]] } else { caps });
        for (mat, faces) in strip.0 {
            self.0
                .entry(mat)
                .or_default()
                .extend(faces.into_iter().map(|(p, uv)| {
                    (
                        p.map(|[u, h, v]| {
                            if east {
                                [x + v, h, z + 1. - u]
                            } else {
                                [x + 1. - v, h, z + u]
                            }
                        }),
                        uv,
                    )
                }));
        }
    }

    // Sweep the same crest and slopes as a straight ledge through a quarter
    // circle. The horizontal tile owns the bend, even across a block seam.
    fn ledge_bend(&mut self, x: f32, z: f32, east: bool) {
        let center = if east { x } else { x + 1. };
        for (mat, depth, crest_v, foot_v) in LEDGE_SLOPES {
            let faces = self.0.entry(mat.into()).or_default();
            let point = |i: usize, d: f32, h: f32| {
                let angle = i as f32 * std::f32::consts::FRAC_PI_8;
                let (sin, cos) = angle.sin_cos();
                let radius = 0.5 + d;
                [
                    center + if east { radius * sin } else { -radius * cos },
                    h,
                    z + if east { radius * cos } else { radius * sin },
                ]
            };
            for i in 0..4 {
                let mut strip = [
                    point(i, depth, 0.),
                    point(i + 1, depth, 0.),
                    point(i + 1, 0., LEDGE_HEIGHT),
                    point(i, 0., LEDGE_HEIGHT),
                ];
                let u = i as f32 * 4.;
                let mut uv = [
                    [u, foot_v],
                    [u + 4., foot_v],
                    [u + 4., crest_v],
                    [u, crest_v],
                ];
                if depth < 0. {
                    strip.reverse();
                    uv.reverse();
                }
                faces.push((strip, uv));
            }
        }
    }

    fn ledge(&mut self, x: f32, z: f32, width: f32, caps: [bool; 2]) {
        const RADIUS: f32 = 0.375;

        let (left, right, center) = (
            x + if caps[0] { RADIUS } else { 0. },
            x + width - if caps[1] { RADIUS } else { 0. },
            z + 0.5,
        );
        let u = (right - left) * 16.;
        // The first two rows of sea_gake01 are cut out for the shoreline.
        // Leave a texel of margin so the crest stays opaque at every angle.
        for (mat, depth, crest_v, foot_v) in LEDGE_SLOPES {
            let faces = self.0.entry(mat.into()).or_default();
            let crest = |cx| [cx, LEDGE_HEIGHT, center];
            let mut strip = [
                [left, 0., center + depth],
                [right, 0., center + depth],
                crest(right),
                crest(left),
            ];
            let mut uv = [[0., foot_v], [u, foot_v], [u, crest_v], [0., crest_v]];
            if depth < 0. {
                strip.reverse();
                uv.reverse();
            }
            faces.push((strip, uv));

            // Close each end with two quarter ellipses. Two arc segments
            // per GX quad keep the split diagonal running from crest to foot.
            for ((cx, side, base_u), cap) in [(left, -1., 0.), (right, 1., u)].into_iter().zip(caps)
            {
                if !cap {
                    continue;
                }
                for start in [0, 2] {
                    let mut points = [crest(cx); 4];
                    let mut tex = [[base_u, crest_v]; 4];
                    for i in 0..3 {
                        let angle = (start + i) as f32 * std::f32::consts::FRAC_PI_8;
                        let (sin, cos) = angle.sin_cos();
                        points[i + 1] = [cx + side * RADIUS * sin, 0., center + depth * cos];
                        tex[i + 1] = [base_u + side * RADIUS * angle * 16., foot_v];
                    }
                    if side * depth < 0. {
                        points.swap(1, 3);
                        tex.swap(1, 3);
                    }
                    faces.push((points, tex));
                }
            }
        }
    }

    // A water tile owns only its shores against land. The outside of
    // the block is open, so a canal can continue into the next block.
    fn banks(&mut self, rows: &[Row], x: i32, z: i32, open: bool) {
        let water = |dx: i32, dz: i32| {
            rows.get((z + dz) as usize)
                .and_then(|row| row.get((x + dx) as usize))
                .map(|tile| matches!(tile.terrain(), Water | SeaRock | BowNorth | BowSouth))
        };
        for (nx, nz) in [(0, -1), (1, 0), (0, 1), (-1, 0)] {
            if water(nx, nz) != Some(false) {
                continue;
            }
            // Traverse clockwise. Miter both ends, shortening at an
            // inside corner and extending around a projecting land tile.
            let (tx, tz) = (-nz, nx);
            // A beach slides under the foam. Its sheet darkens from sand to wet
            // ground across the third patch of the first row.
            let sandy = |dx, dz| {
                open && ground_id(rows, x + dx, z + dz, open) == Some(btx::CAVE_SAND)
            };
            let beach = sandy(nx, nz);
            // Two beaches meeting around the water share a rounded cove. A
            // one-tile inlet leaves less room for the arcs.
            let cove = |side: i32| {
                let (dx, dz) = (side * tx, side * tz);
                (beach && water(dx, dz) == Some(false) && sandy(dx, dz)).then(|| {
                    if water(-dx, -dz) == Some(false) || water(-nx, -nz) == Some(false) {
                        0.5
                    } else {
                        0.65
                    }
                })
            };
            let end = |side: i32, inset: f32, height: f32| {
                let (dx, dz) = (side * tx, side * tz);
                let length = match water(dx, dz) {
                    _ if cove(side).is_some() => 0.5 - cove(side).unwrap_or(inset),
                    // The rounded headland closes this end.
                    Some(true) if beach && water(dx + nx, dz + nz) == Some(true) => 0.5,
                    Some(false) => 0.5 - inset,
                    Some(true) if water(dx + nx, dz + nz) == Some(true) => 0.5 + inset,
                    _ => 0.5,
                };
                [
                    x as f32 + 0.5 + nx as f32 * (0.5 - inset) + dx as f32 * length,
                    height,
                    z as f32 + 0.5 + nz as f32 * (0.5 - inset) + dz as f32 * length,
                ]
            };
            // The straight edge and its rounded ends must use the same
            // cross-section. An extra flat lip on the straight edge opens
            // a triangular gap where it meets the sloping arc.
            let rock = [
                ("sea_gake01", (0., 0., 3.), (0.125, 0., 6.)),
                ("sea_gake01", (0.125, 0., 6.), (0.25, -0.3125, 16.)),
                ("sea_gake02", (0.25, -0.3125, 5.), (0.3125, WATER_LEVEL, 11.)),
            ];
            let profile = if beach { &BEACH_PROFILE[..] } else { &rock[..] };
            for &(material, (a, y, v), (b, h, w)) in profile {
                let [u, t] = if material == btx::CAVE_SAND { [48.5, 63.5] } else { [0., 16.] };
                self.0.entry(material.into()).or_default().push((
                    [end(-1, b, h), end(1, b, h), end(1, a, y), end(-1, a, y)],
                    [[u, w], [t, w], [t, v], [u, v]],
                ));
            }
            if beach {
                self.beach_turn([x, z], [nx, nz], [tx, tz], &water, cove(1));
            }
        }
    }

    // Close the clockwise end of a beach with quarter rings: around the corner
    // of a headland, or inside a cove whose sand fills the square corner.
    fn beach_turn(
        &mut self,
        [x, z]: [i32; 2],
        [nx, nz]: [i32; 2],
        [tx, tz]: [i32; 2],
        water: &impl Fn(i32, i32) -> Option<bool>,
        cove: Option<f32>,
    ) {
        const ARCS: usize = 4;
        let headland = water(tx, tz) == Some(true) && water(tx + nx, tz + nz) == Some(true);
        if cove.is_none() && !headland {
            return;
        }
        // The corner shared by the two beaches, on the edge of this tile.
        let corner = [
            x as f32 + 0.5 + (nx + tx) as f32 * 0.5,
            z as f32 + 0.5 + (nz + tz) as f32 * 0.5,
        ];
        let reach = cove.unwrap_or(0.);
        let center = [
            corner[0] - (nx + tx) as f32 * reach,
            corner[1] - (nz + tz) as f32 * reach,
        ];
        // A cove runs from this shore to the next one, a headland around the land.
        let (from, to) = if headland {
            ([-nx as f32, -nz as f32], [tx as f32, tz as f32])
        } else {
            ([nx as f32, nz as f32], [tx as f32, tz as f32])
        };
        let point = |step: usize, inset: f32, height: f32| {
            let (sin, cos) =
                (step as f32 / ARCS as f32 * std::f32::consts::FRAC_PI_2).sin_cos();
            let radius = if headland { inset } else { reach - inset };
            [
                center[0] + radius * (from[0] * cos + to[0] * sin),
                height,
                center[1] + radius * (from[1] * cos + to[1] * sin),
            ]
        };
        for (material, (a, y, v), (b, h, w)) in BEACH_PROFILE {
            let faces = self.0.entry(material.into()).or_default();
            let origin = if material == btx::CAVE_SAND { 49. } else { 0. };
            for step in 0..ARCS {
                let u = [step, step + 1].map(|i| origin + i as f32 * 3.5);
                faces.push((
                    [
                        point(step, b, h),
                        point(step + 1, b, h),
                        point(step + 1, a, y),
                        point(step, a, y),
                    ],
                    [[u[0], w], [u[1], w], [u[1], v], [u[0], v]],
                ));
            }
        }
        if cove.is_some() {
            let faces = self.0.entry(btx::CAVE_SAND.into()).or_default();
            for step in 0..ARCS {
                let points = [
                    point(step, 0., 0.),
                    point(step + 1, 0., 0.),
                    [corner[0], 0., corner[1]],
                    [corner[0], 0., corner[1]],
                ];
                // Pure sand, in the last patch of the sheet.
                let uv = points.map(|[px, _, pz]| {
                    [
                        48.5 + (px - x as f32) * 15.,
                        48.5 + (pz - z as f32) * 15.,
                    ]
                });
                faces.push((points, uv));
            }
        }
    }

    // Cut only the tiles crossed by a kerb. Interpolate squared distance
    // on each edge so both neighbours emit the same vertex. Keep the
    // original tile UVs, including across splits and chunk boundaries.
    fn road_tile(&mut self, road: &RingRoad, x: f32, z: f32, atlas: &Atlas) -> bool {
        let [cx, cz] = road.center.map(|a| a as f32);
        if (x + 0.5 - cx).abs().min((z + 0.5 - cz).abs()) < road.crossing_half_width as f32 {
            return false;
        }
        let corners = [[0., 1.], [1., 1.], [1., 0.], [0., 0.]].map(|[u, v]| {
            let (dx, dz) = (x + u - cx, z + v - cz);
            [u, v, dx * dx + dz * dz]
        });
        let cuts = road.radii.map(|r| (r as f32).powi(2));
        if !cuts
            .iter()
            .any(|&r| corners.iter().any(|p| p[2] < r) && corners.iter().any(|p| p[2] > r))
        {
            return false;
        }
        let mut outer = corners.to_vec();
        for (id, cut) in road
            .materials
            .iter()
            .zip(cuts.into_iter().chain([f32::INFINITY]))
        {
            let mut inside = Vec::new();
            let mut outside = Vec::new();
            for (&a, &b) in outer.iter().zip(outer.iter().cycle().skip(1)) {
                if a[2] <= cut {
                    inside.push(a);
                }
                if a[2] >= cut {
                    outside.push(a);
                }
                if (a[2] - cut) * (b[2] - cut) < 0. {
                    let t = (cut - a[2]) / (b[2] - a[2]);
                    let p = [a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]), cut];
                    inside.push(p);
                    outside.push(p);
                }
            }
            // GX takes quads. Fan a pentagon into a quad and one triangle.
            let info = &atlas[id];
            for i in (2..inside.len()).step_by(2) {
                let poly = [
                    inside[0],
                    inside[i - 1],
                    inside[i],
                    inside[(i + 1).min(inside.len() - 1)],
                ];
                let pos = poly.map(|[u, v, _]| [x + u, 0., z + v]);
                let uv = poly.map(|[u, v, _]| [u * info.width as f32, v * info.height as f32]);
                self.0.entry(id.clone()).or_default().push((pos, uv));
            }
            outer = outside;
            if outer.len() < 3 {
                break;
            }
        }
        true
    }

    fn ground_strip(&mut self, texture: &str, x: f32, right: f32, z: f32, y: f32, first: f32) {
        let pos = [[x, y, z + 1.], [right, y, z + 1.], [right, y, z], [x, y, z]];
        // Keep both ends of a quad in the same UV period.
        // GX texture coordinates are signed 12.4 fixed point.
        let origin = (z / 32.).floor() * 32.;
        let uv = pos.map(|[x, _, z]| [(x - first) * 16., (z - origin) * 16.]);
        self.0.entry(texture.into()).or_default().push((pos, uv));
    }

    fn verge(&mut self, rows: &[Row], col: i32, row: usize, road: &str) {
        let cell = &rows[row][col as usize];
        let is_road = |x: i32| {
            rows[row].get(x as usize).is_some_and(|c| {
                c.texture() == Some(road) || road == "michi01b" && c.terrain() == PathTile
            })
        };
        let west = is_road(col - 1);
        for (from, inner) in [(0., west), (0.5, !west)] {
            let id = if inner { road } else { cell.texture().unwrap_or("grass01ax") };
            let uv = [[from, 1.], [from + 0.5, 1.], [from + 0.5, 0.], [from, 0.]];
            let town = btx::town_sheet(id).is_some();
            self.0.entry(id.into()).or_default().push((
                uv.map(|[u, v]| [col as f32 + u, 0., row as f32 + v]),
                uv.map(|[u, v]| {
                    if town {
                        [((col & 1) as f32 + u) * 16., ((row & 1) as f32 + v) * 16.]
                    } else {
                        [u * 16., v * 16.]
                    }
                }),
            ));
        }
    }

    // Map a quarter of each surrounding four-centre patch onto this tile.
    fn cave_sand(&mut self, rows: &[Row], x: usize, z: usize) {
        for dz in 0..=1 {
            for dx in 0..=1 {
                let mut mask = 0;
                let mut walls = 0;
                for bit in 0..4 {
                    let col = (x + dx + bit % 2).saturating_sub(1).min(rows[0].len() - 1);
                    let row = (z + dz + bit / 2).saturating_sub(1).min(rows.len() - 1);
                    let cell = &rows[row][col];
                    if cell.texture() == Some(btx::CAVE_SAND) {
                        mask |= 1 << bit;
                    } else if matches!(cell.terrain(), CaveWall | CaveRim) {
                        walls |= 1 << bit;
                    }
                }
                // Extend the nearest ground across a wall, without seeding new sand.
                for bit in 0..4 {
                    if walls & (1 << bit) != 0 {
                        if let Some(other) = [bit ^ 1, bit ^ 2, bit ^ 3]
                            .into_iter()
                            .find(|i| walls & (1 << i) == 0)
                        {
                            mask |= ((mask >> other) & 1) << bit;
                        }
                    }
                }
                let left = x as f32 + dx as f32 * 0.5;
                let top = z as f32 + dz as f32 * 0.5;
                let u = (mask % 4 * 16 + (1 - dx) * 8) as f32;
                let v = (mask / 4 * 16 + (1 - dz) * 8) as f32;
                let corners = [(0., 1.), (1., 1.), (1., 0.), (0., 0.)];
                self.0.entry(btx::CAVE_SAND.into()).or_default().push((
                    corners.map(|(a, b)| [left + a * 0.5, 0., top + b * 0.5]),
                    corners.map(|(a, b)| [u + a * 8., v + b * 8.]),
                ));
            }
        }
    }

    // A convex corner is a quarter disk centred on the inner vertex.
    // Keep the original texture coordinates instead of squeezing the image.
    fn rounded_corner(
        &mut self,
        rows: &[Row],
        x: usize,
        z: usize,
        id: &str,
        info: &textures::Surface,
    ) -> bool {
        let same = |dx: isize, dz: isize| {
            rows.get(z.wrapping_add_signed(dz))
                .and_then(|row| row.get(x.wrapping_add_signed(dx)))
                .and_then(Cell::texture)
                == Some(id)
        };
        let axis = |a, b| match (a, b) {
            (true, false) => Some(0.),
            (false, true) => Some(1.),
            _ => None,
        };
        let (Some(cx), Some(cz)) = (axis(same(-1, 0), same(1, 0)), axis(same(0, -1), same(0, 1)))
        else {
            return false;
        };
        let (x, z) = (x as f32, z as f32);
        self.floor("grass01ax", x, z, 0., 1., 1.);
        let quads = self.0.entry(id.into()).or_default();
        let edge = |v: f32| (1. - (v - cz) * (v - cz)).sqrt();
        let span = |v| {
            if cx == 0. {
                [0., edge(v)]
            } else {
                [1. - edge(v), 1.]
            }
        };
        for i in 0..4 {
            let v = i as f32 / 4.;
            let [l, r] = span(v);
            let [a, b] = span(v + 0.25);
            let points = [[a, v + 0.25], [b, v + 0.25], [r, v], [l, v]];
            quads.push((
                points.map(|[u, v]| [x + u, 1. / 32., z + v]),
                points.map(|[u, v]| [u * info.width as f32, v * info.height as f32]),
            ));
        }
        true
    }

    // Clip the paving to its original UVs. The first rows of the seasonal
    // dirt path contain grass and shadow, before the sand starts.
    fn pavement(
        &mut self,
        x: i32,
        z: i32,
        id: &str,
        info: &textures::Surface,
        path: impl Fn(i32, i32) -> bool,
    ) {
        let kerb = if btx::town_sheet(id).is_some() {
            (id, 32., 48., 5. / 16.)
        } else {
            TURF_KERB
        };
        self.kerbed(x, z, id, info, kerb, path);
    }

    fn kerbed(
        &mut self,
        x: i32,
        z: i32,
        id: &str,
        info: &textures::Surface,
        (edge, v0, v1, depth): (&str, f32, f32, f32),
        path: impl Fn(i32, i32) -> bool,
    ) {
        // HGSS curbs share a sheet with their pavement. Sample the fill
        // in world coordinates, so the two-tile pattern survives block seams.
        let town = btx::town_sheet(id).is_some();
        let inset = |dx, dz| if path(x + dx, z + dz) { 0. } else { depth };
        let (l, r) = (inset(-1, 0), 1. - inset(1, 0));
        let (t, b) = (inset(0, -1), 1. - inset(0, 1));
        let outer = [[0., 1.], [1., 1.], [1., 0.], [0., 0.]];
        let inner = [[l, b], [r, b], [r, t], [l, t]];
        let world = |[u, v]: [f32; 2]| [x as f32 + u, 0., z as f32 + v];
        // A diagonal patch of grass needs a return even when both sides
        // are paved. Cut its square out of the slab before folding the edge.
        let corner = |dx, dz| inset(dx, 0) == 0. && inset(0, dz) == 0. && !path(x + dx, z + dz);
        let (nw, ne) = (corner(-1, -1), corner(1, -1));
        let (sw, se) = (corner(-1, 1), corner(1, 1));
        let top = if nw || ne { depth } else { t };
        let bottom = if sw || se { 1. - depth } else { b };
        let slabs = self.0.entry(id.into()).or_default();
        for (start, end, left, right) in [
            (t, top, nw, ne),
            (top, bottom, false, false),
            (bottom, b, sw, se),
        ] {
            if start == end {
                continue;
            }
            let a = if left { depth } else { l };
            let c = if right { 1. - depth } else { r };
            let rect = [[a, end], [c, end], [c, start], [a, start]];
            slabs.push((
                rect.map(world),
                rect.map(|[u, v]| {
                    if town {
                        [((x & 1) as f32 + u) * 16., ((z & 1) as f32 + v) * 16.]
                    } else {
                        [u * info.width as f32, v * info.height as f32]
                    }
                }),
            ));
        }
        for (i, turn) in [sw, se, ne, nw].into_iter().enumerate() {
            if turn {
                let [u, v] = outer[i];
                let mut square = outer.map(|[a, b]| [u + (a - u) * depth, v + (b - v) * depth]);
                square.rotate_left(i);
                let uv = [[0., v0], [0., v1], [5., v1], [0., v1]];
                self.0
                    .entry(edge.into())
                    .or_default()
                    .push((square.map(world), uv));
            }
        }
        // Adjacent strips share their diagonal at each exposed corner.
        for (i, exposed) in [b < 1., r < 1., t > 0., l > 0.].into_iter().enumerate() {
            if exposed {
                let j = (i + 1) % 4;
                let strip = [outer[i], outer[j], inner[j], inner[i]];
                self.0
                    .entry(edge.into())
                    .or_default()
                    .push((strip.map(world), [[0., v0], [32., v0], [32., v1], [0., v1]]));
            }
        }
    }

    // Partition a row into disjoint grass, water, sand and border surfaces. Use
    // world-aligned UVs so splitting a run never restarts the texture.
    fn ground_row(
        &mut self,
        rows: &[Row],
        row: usize,
        first: usize,
        atlas: &Atlas,
        road: Option<&RingRoad>,
    ) {
        let path = |x: i32, z: i32| {
            rows.get(z as usize)
                .and_then(|r| r.get(x as usize))
                .is_some_and(|t| matches!(t.terrain(), PathTile | PathLedge) || t.verge() == Some("michi01b"))
        };
        let open = open_air(rows);
        let sand = |col: i32| {
            if open {
                return false;
            }
            let cell = &rows[row][col as usize];
            cell.texture() == Some(btx::CAVE_SAND)
                // The rounded corner of a wall reveals the ground under it.
                || ((cell == &Cell::Auto(CaveFloor)
                    || cell.texture() == Some(CAVE_FLOOR)
                    || cell.texture() == Some("km218_024")
                    || matches!(cell, Cell::Auto(CaveWall | CaveRim)))
                    && (-1..=1).any(|dz| {
                        (-1..=1).any(|dx| {
                            rows.get((row as i32 + dz) as usize)
                                .and_then(|r| r.get((col + dx) as usize))
                                .and_then(Cell::texture)
                                == Some(btx::CAVE_SAND)
                        })
                    }))
        };
        let surface = |col: i32| {
            let cell = &rows[row][col as usize];
            if cell.verge().is_some() || ground_id(rows, col, row as i32, open).is_some() || sand(col) {
                None
            } else if (!open && cell.terrain() == CaveRock) || matches!(
                cell.terrain(),
                CaveWall
                    | CaveRim
                    | CaveFloor
                    | CavePlateau
                    | CaveLadderDown
                    | CaveLadderUp
                    | CaveSwitch
                    | CavePit
                    | LadderUp
                    | LadderDown
            ) {
                Some(CAVE_FLOOR)
            } else if matches!(cell.terrain(), Water | SeaRock | BowNorth | BowSouth) {
                Some("sea_mizu1")
            } else if !path(col, row as i32) {
                Some("grass01ax")
            } else if (-1..=1).all(|dx| (-1..=1).all(|dz| path(col + dx, row as i32 + dz))) {
                Some("michi01b")
            } else {
                None
            }
        };
        let first = first as i32;
        let mut col = first;
        while col < first + 32 {
            let cell = &rows[row][col as usize];
            if let Some(road) = cell.verge() {
                self.verge(rows, col, row, road);
                col += 1;
            } else if sand(col) {
                self.cave_sand(rows, col as usize, row);
                col += 1;
            } else if let Some(id) = ground_id(rows, col, row as i32, open)
                .filter(|&id| open && matches!(id, btx::CAVE_SAND | "michi01b"))
            {
                // Sand and dirt fade into the seasonal grass. They stay flush
                // against cliffs, water, stairs and other paving. The last
                // patch of the cave sheet holds pure sand.
                let origin = if id == btx::CAVE_SAND { 48. } else { 0. };
                if (-1..=1).all(|dx| {
                    (-1..=1).all(|dz| !turf(rows, col + dx, row as i32 + dz, open))
                }) {
                    let (x, z, far) = (col as f32, row as f32, origin + 16.);
                    self.0.entry(id.into()).or_default().push((
                        [[x, 0., z + 1.], [x + 1., 0., z + 1.], [x + 1., 0., z], [x, 0., z]],
                        [[origin, far], [far, far], [far, origin], [origin, origin]],
                    ));
                    col += 1;
                    continue;
                }
                self.path_border(col, row as i32, ["michi01a", id], origin, |dx, dz| {
                    !turf(rows, col + dx, row as i32 + dz, open)
                });
                col += 1;
            } else if cell.texture() == Some("michi03b") && cell.terrain() == Grass {
                // Use the seasonal grass-to-lawn strip, including across block edges.
                self.path_border(col, row as i32, ["michi03a", "michi03b"], 0., |dx, dz| {
                    rows.get((row as i32 + dz) as usize)
                        .and_then(|r| r.get((col + dx) as usize))
                        .is_some_and(|c| c.texture() == Some("michi03b") && c.terrain() == Grass)
                });
                col += 1;
            } else if let Some(id) = ground_id(rows, col, row as i32, open) {
                let info = &atlas[id];
                // Outdoor quays and slabs get the same grass kerb as town paving.
                if open && matches!(id, "km219_041" | "km010_068" | "km220_029" | "km222_029") {
                    self.pavement(col, row as i32, id, info, |x, z| !turf(rows, x, z, open));
                    col += 1;
                    continue;
                }
                if btx::town_sheet(id).is_some() {
                    if matches!(id, "hg_cy_gate" | "hg_grass" | "hg_ve_sand" | "hg_sa_walk" | "hg_sa_tile" | "hg_sa_cover") {
                        // These sheets have no curb of their own. Tufts of the
                        // meadow outside, or of the town lawn, cover the joint.
                        let joint = |col: i32| {
                            let near = |test: &dyn Fn(i32, i32) -> bool| {
                                (-1..=1).any(|dz| {
                                    (-1..=1).any(|dx| test(col + dx, row as i32 + dz))
                                })
                            };
                            if near(&|x, z| turf(rows, x, z, open)) {
                                Some(TURF_KERB)
                            } else if matches!(id, "hg_ve_sand" | "hg_sa_walk")
                                && near(&|x, z| ground_id(rows, x, z, open) == Some("hg_grass"))
                            {
                                Some(LAWN_KERB)
                            } else {
                                None
                            }
                        };
                        if let Some(kerb) = joint(col) {
                            self.kerbed(col, row as i32, id, info, kerb, |x, z| {
                                if kerb == TURF_KERB {
                                    !turf(rows, x, z, open)
                                } else {
                                    ground_id(rows, x, z, open) != Some("hg_grass")
                                }
                            });
                            col += 1;
                            continue;
                        }
                        let mut end = col + 1;
                        while end < first + 32
                            && ground_id(rows, end, row as i32, open) == Some(id)
                            && rows[row][end as usize].verge().is_none()
                            && joint(end).is_none()
                        {
                            end += 1;
                        }
                        self.ground_strip(id, col as f32, end as f32, row as f32, 0., first as f32);
                        col = end;
                    } else {
                        self.pavement(col, row as i32, id, info, |x, z| {
                            let Some(neighbor) = rows.get(z as usize).and_then(|r| r.get(x as usize)) else {
                                return true;
                            };
                            let other = neighbor.verge().or(neighbor.texture()).unwrap_or("");
                            other == id || match id {
                                "hg_ve_ns" | "hg_ve_ew" => matches!(other, "hg_ve_ns" | "hg_ve_ew"),
                                "hg_sa_path" => other == "hg_sa_cover",
                                "hg_lavender" | "hg_lavbrick" => other != "hg_grass",
                                "hg_ce_path" | "hg_ce_walk" | "hg_pave" => {
                                    other != "hg_grass" && !turf(rows, x, z, open)
                                }
                                _ => false,
                            }
                        });
                        col += 1;
                    }
                    continue;
                }
                if matches!(cell, Cell::Pavement { .. }) && !info.transparent {
                    self.pavement(col, row as i32, id, info, path);
                    col += 1;
                    continue;
                }
                if matches!(cell, Cell::Rounded { .. })
                    && self.rounded_corner(rows, col as usize, row, id, info)
                {
                    col += 1;
                    continue;
                }
                let (x, z) = (col as f32, row as f32);
                if road.is_some_and(|r| {
                    r.materials.iter().any(|m| m == id) && self.road_tile(r, x, z, atlas)
                }) {
                    col += 1;
                    continue;
                }
                let mut y = if matches!(cell.terrain(), Water | SeaRock | BowNorth | BowSouth) {
                    WATER_LEVEL
                } else {
                    0.
                };
                // Transparent texels reveal the underlying ground, never the void.
                if info.transparent {
                    match cell.terrain() {
                        Water => self.ground_strip("sea_mizu1", x, x + 1., z, y, first as f32),
                        CaveFloor => self.floor(CAVE_FLOOR, x, z, y, 1., 1.),
                        // Keep the meadow in phase, or the tile shows as a pale square.
                        _ => self.ground_strip("grass01ax", x, x + 1., z, y, first as f32),
                    }
                    y += 1. / 32.;
                }
                self.surface_tile(id, info, [x, y, z], 1., 1.);
                col += 1;
            } else if let Some(texture) = surface(col) {
                let mut end = col + 1;
                while end < first + 32 && surface(end) == Some(texture) {
                    end += 1;
                }
                let (x, right, z) = (col as f32, end as f32, row as f32);
                let y = if texture == "sea_mizu1" {
                    WATER_LEVEL
                } else {
                    0.
                };
                self.ground_strip(texture, x, right, z, y, first as f32);
                col = end;
            } else {
                self.path_border(col, row as i32, ["michi01a", "michi01b"], 0., |dx, dz| {
                    path(col + dx, row as i32 + dz)
                });
                col += 1;
            }
        }
    }

    // Each quarter has two incident edges and one diagonal neighbour.
    // Split along corner -> centre so both triangles share the same UV seam.
    fn path_border(
        &mut self,
        col: i32,
        row: i32,
        [edge, fill]: [&str; 2],
        origin: f32,
        path: impl Fn(i32, i32) -> bool,
    ) {
        let (x, z) = (col as f32, row as f32);
        for (dx, dz) in [(-1, -1), (1, -1), (1, 1), (-1, 1)] {
            let (u, v) = (dx as f32 * 0.5, dz as f32 * 0.5);
            let points = [(u, v), (u, 0.), (0., 0.), (0., v)];
            let mut pos = points.map(|(a, b)| [x + 0.5 + a, 0., z + 0.5 + b]);
            // The edge strip repeats along U (32 texels). V goes from grass
            // to the fill across half a tile. Fold the strip at 90° turns.
            let (texture, mut uv) = match (path(dx, 0), path(0, dz)) {
                (false, false) => (edge, [[0., 0.], [16., 0.], [16., 16.], [16., 0.]]),
                (true, false) => (
                    edge,
                    points.map(|(a, b)| [16. + a * 32., 16. - b.abs() * 32.]),
                ),
                (false, true) => (
                    edge,
                    points.map(|(a, b)| [16. + b * 32., 16. - a.abs() * 32.]),
                ),
                (true, true) if !path(dx, dz) => {
                    (edge, [[0., 0.], [0., 16.], [16., 16.], [0., 16.]])
                }
                (true, true) => (fill, points.map(|(a, b)| [origin + 8. + a * 16., origin + 8. + b * 16.])),
            };
            if dx != dz {
                pos.swap(1, 3);
                uv.swap(1, 3);
            }
            self.0.entry(texture.into()).or_default().push((pos, uv));
        }
    }
}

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
            Grass | TallGrass | Flowers | Tree | ForestTree | Shrub | Hedge | FlowerHedge | Fence | Blocked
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

#[cfg(test)]
fn geometry(rows: &[Row], origin: [usize; 2], atlas: &Atlas) -> Mesh {
    outdoor_geometry(rows, origin, atlas, None, false, None, &|x, z| details::heading(super::ZONE, x, z))
}

fn outdoor_geometry(
    rows: &[Row],
    [first, start]: [usize; 2],
    atlas: &Atlas,
    road: Option<&RingRoad>,
    ice_cave: bool,
    margin: Option<PassMargin>,
    // Heading of the rock on a tile, counted from the corner of the block.
    heading: &dyn Fn(usize, usize) -> f32,
) -> Mesh {
    let mut m = Mesh::default();

    // Continue the pass behind the warp without adding any walkable cells.
    // Keep the extra rows in the cliff neighbourhood so the rim stays open.
    let north = matches!(margin, Some(PassMargin::North)) && start == 0;
    let south = matches!(margin, Some(PassMargin::South)) && start + 32 == rows.len();
    let mut padded = Vec::new();
    let extra = if north || south { 6 } else { 0 };
    let rows = if extra > 0 {
        if north {
            padded.resize(extra, rows[0].clone());
        }
        padded.extend_from_slice(rows);
        if south {
            padded.resize(rows.len() + extra, rows[rows.len() - 1].clone());
        }
        padded.as_slice()
    } else {
        rows
    };
    let open = open_air(rows);
    let north_rows = if north { extra } else { 0 };
    let heading = |x: usize, z: usize| heading(x - first, (z - start).saturating_sub(north_rows));
    for (z, row) in rows.iter().enumerate().skip(start).take(32 + extra) {
        m.ground_row(rows, z, first, atlas, road);
        let mut x = first;
        while x < first + 32 {
            let tile = row[x].terrain();
            let mut end = x + 1;
            // The substrate may change along a single continuous ledge.
            let ledge = horizontal_ledge;
            while end < first + 32
                && (row[end].terrain() == tile || ledge(tile) && ledge(row[end].terrain()))
            {
                end += 1;
            }
            let (left, top, w) = (x as f32, z as f32, (end - x) as f32);
            match tile {
                Water | SeaRock => {
                    for col in x..end {
                        if tile == SeaRock {
                            m.sea_rock(col, z, heading(col, z));
                        }
                        m.banks(rows, col as i32, z as i32, open);
                    }
                }
                BowNorth | BowSouth => {
                    // Interpolate across the entire run, even at a block boundary.
                    let start = row[..x]
                        .iter()
                        .rposition(|c| c.terrain() != tile)
                        .map_or(0, |i| i + 1);
                    let stop = end
                        + row[end..]
                            .iter()
                            .take_while(|c| c.terrain() == tile)
                            .count();
                    let edge = |i| {
                        let t = (i - start) as f32 / (stop - start) as f32;
                        top + if tile == BowNorth { 1. - t } else { t }
                    };
                    let inside = if tile == BowNorth { top + 1. } else { top };
                    for i in x..end {
                        let (a, b) = (i as f32, (i + 1) as f32);
                        let (l, r) = (edge(i), edge(i + 1));
                        let (near, far) = if tile == BowNorth {
                            ([inside, inside], [l, r])
                        } else {
                            ([l, r], [inside, inside])
                        };
                        m.quad(
                            DECK_PLANKS,
                            [
                                [a, 0., near[0]],
                                [b, 0., near[1]],
                                [b, 0., far[1]],
                                [a, 0., far[0]],
                            ],
                            16.,
                            16.,
                        );
                        m.quad(
                            DECK_PLANKS,
                            [
                                [a, WATER_LEVEL, l],
                                [b, WATER_LEVEL, r],
                                [b, 0., r],
                                [a, 0., l],
                            ],
                            16.,
                            6.,
                        );
                        m.fence([a, l], [b, r]);
                    }
                }
                Deckhouse => {
                    for col in x..end {
                        let a = col as f32;
                        m.floor(CABIN_ROOF, a, top, 3.25, 1., 1.);
                        let corners = [[a, top], [a, top + 1.], [a + 1., top + 1.], [a + 1., top]];
                        for (i, (u, v)) in [
                            (col.wrapping_sub(1), z),
                            (col, z + 1),
                            (col + 1, z),
                            (col, z.wrapping_sub(1)),
                        ]
                        .into_iter()
                        .enumerate()
                        {
                            if !rows
                                .get(v)
                                .and_then(|r| r.get(u))
                                .is_some_and(|c| c.terrain() == Deckhouse)
                            {
                                m.wall_panel(CABIN_WALL, corners[i], corners[(i + 1) % 4]);
                            }
                        }
                    }
                }
                TallGrass => {
                    m.tall_grass(x, end, z, [left, top]);
                }
                EastLedge | WestLedge => {
                    for col in x..end {
                        m.side_ledge(
                            col as f32,
                            top,
                            tile == EastLedge,
                            [
                                z == 0 || rows[z - 1][col].terrain() != tile,
                                !rows.get(z + 1).is_some_and(|r| r[col].terrain() == tile)
                                    && ledge_corner(rows, col, z + 1) != Some(tile),
                            ],
                        );
                    }
                }
                Ledge | PathLedge => {
                    let bend_left = ledge_corner(rows, x, z) == Some(WestLedge);
                    let bend_right = ledge_corner(rows, end - 1, z) == Some(EastLedge);
                    if bend_left {
                        m.ledge_bend(left, top, false);
                    }
                    if bend_right {
                        m.ledge_bend((end - 1) as f32, top, true);
                    }
                    let begin = x + usize::from(bend_left);
                    let stop = end - usize::from(bend_right);
                    if stop > begin {
                        m.ledge(
                            begin as f32,
                            top,
                            (stop - begin) as f32,
                            [
                                !bend_left && (x == 0 || !ledge(row[x - 1].terrain())),
                                !bend_right && !row.get(end).is_some_and(|c| ledge(c.terrain())),
                            ],
                        );
                    }
                }
                BridgeTile => m.bridge_deck(row, x, end, top),
                BridgeEw => {
                    for col in x..end {
                        m.bridge_ew(rows, col, z);
                    }
                }
                Fence if end == x + 1 && bridge_side(row, x) => m.bridge_rail(rows, x, z),
                Fence => {
                    let fence = |m: &mut Mesh, from: [f32; 2], to: [f32; 2]| {
                        if row[x].texture() == Some("hg_sa_walk") {
                            let [a, b] = from;
                            let [c, d] = to;
                            let u = (a - c).hypot(b - d) * 32.;
                            m.0.entry(btx::SAFFRON_FENCE.into()).or_default().push((
                                [[a, 0., b], [c, 0., d], [c, 1., d], [a, 1., b]],
                                [[0., 0.], [0., u], [16., u], [16., 0.]],
                            ));
                        } else {
                            m.fence(from, to);
                        }
                    };
                    let adjacent = |col: usize| {
                        let north = z > 0 && rows[z - 1][col].terrain() == Fence;
                        let south = rows.get(z + 1).is_some_and(|r| r[col].terrain() == Fence);
                        (north, south)
                    };
                    // The run is clipped to this block. Only inset a true endpoint,
                    // never a rail continuing into the neighbouring block.
                    let before = x.checked_sub(1).map(|i| row[i].terrain());
                    let after = row.get(end).map(Cell::terrain);
                    let (north, south) = adjacent(x);
                    let bank = end == x + 1
                        && north != south
                        && bridge_side(&rows[if north { z - 1 } else { z + 1 }], x);
                    let continues = |tile| tile == Some(Fence) || (bank && tile == Some(Water));
                    let west = continues(before);
                    let east = continues(after);
                    let horizontal = end - x > 1 || west || east;
                    if horizontal || (!north && !south) {
                        let inset = |col, connected: bool| {
                            if connected || adjacent(col) == (false, false) {
                                0.
                            } else {
                                0.5
                            }
                        };
                        fence(&mut m,
                            [left + inset(x, west), top + 0.5],
                            [left + w - inset(end - 1, east), top + 0.5],
                        );
                    }
                    for col in x..end {
                        let (north, south) = adjacent(col);
                        if north || south {
                            let mid = col as f32 + 0.5;
                            let from = if horizontal && !north { top + 0.5 } else { top };
                            let to = if horizontal && !south {
                                top + 0.5
                            } else {
                                top + 1.
                            };
                            fence(&mut m, [mid, from], [mid, to]);
                        }
                    }
                }
                Flowers => m.floor("hana01.1", left, top, 0.125, w, 1.),
                CaveSwitch => {
                    // The transparent corners reveal the cave floor underneath.
                    for col in x..end {
                        m.floor(CAVE_SWITCH, col as f32, top, 0.03125, 1., 1.);
                    }
                }
                CavePit => {
                    for col in x..end {
                        m.cave_pit(col as f32, top, ice_cave);
                    }
                }
                LadderUp | LadderDown | CaveLadderDown | CaveLadderUp => {
                    for col in x..end {
                        let x = col as f32;
                        let base = if matches!(tile, CaveLadderUp | CaveLadderDown) {
                            m.plateau(rows, col as i32, z as i32, atlas);
                            1.
                        } else {
                            0.
                        };
                        let down = matches!(tile, LadderDown | CaveLadderDown);
                        if down {
                            m.floor(BACKDROP, x, top, base + 0.03125, 1., 1.);
                        }
                        let h = base + if down { 0.625 } else { 1.875 };
                        let z = top + 0.625;
                        m.quad(
                            LADDER,
                            [
                                [x, base + 0.0625, z],
                                [x + 1., base + 0.0625, z],
                                [x + 1., h, z - 0.25],
                                [x, h, z - 0.25],
                            ],
                            32.,
                            if down { 24. } else { 64. },
                        );
                    }
                }
                CaveWall | CaveRim | Cliff | UpperCliff | CliffEntrance => {
                    for col in x..end {
                        m.cliff(rows, col as i32, z as i32);
                        if tile == CliffEntrance {
                            m.cliff_entrance(col as f32, top);
                        }
                    }
                }
                LeagueWall | LeagueArch => {
                    for col in x..end {
                        m.league_wall(rows, col, z);
                    }
                }
                StonePost => {
                    for col in x..end {
                        m.stone_post(col as f32, top);
                    }
                }
                CaveRock => {
                    for col in x..end {
                        if ice_cave {
                            m.crystals(col, z, heading(col, z));
                        } else {
                            m.rubble([col, z], heading(col, z));
                        }
                    }
                }
                Plateau | PlateauEdge | CavePlateau => {
                    for col in x..end {
                        m.plateau(rows, col as i32, z as i32, atlas);
                    }
                }
                StairsNorth => m.stairs_north(left, top, w),
                Cave => m.cave(left, top),
                Hedge => {
                    for col in x..end {
                        m.hedge(rows, col, z);
                    }
                }
                FlowerHedge => {
                    for col in x..end {
                        m.flower_hedge(rows, col, z);
                    }
                }
                Shrub => {
                    for col in x..end {
                        m.tree(col as f32, top, 1.);
                    }
                }
                Tree | ForestTree => {
                    for col in x..end {
                        m.tree(col as f32, top, if tile == ForestTree { 3. } else { 2. })
                    }
                }
                _ => {}
            }
            x = end;
        }
    }
    if ice_cave {
        m.freeze_cave();
    }
    // Resolve neighbours across the seam before converting to block coordinates.
    for (points, _) in m.0.values_mut().flatten() {
        for p in points {
            p[0] -= first as f32;
            p[2] -= (start + north_rows) as f32;
        }
    }
    m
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

// Pack four GX commands before their arguments. The template's position
// scale is 64 world units, so one tile is 1024 in VTX_16 fixed point.
fn display_list(faces: &[Face]) -> Vec<u8> {
    encode_faces(faces, false, "")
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

fn encode_faces(faces: &[Face], compact: bool, material: &str) -> Vec<u8> {
    encode_terrain(faces, compact, material, None)
}

fn encode_terrain(faces: &[Face], compact: bool, material: &str, palette: Option<CavePalette>) -> Vec<u8> {
    // GX COLOR bakes the shade into these surfaces. Other materials keep
    // the native lighting, including the walkable gravel and sand.
    let color = match palette {
        _ if material == PIT_WALL => Some(14 * 0x421),
        _ if matches!(material, btx::ICE | btx::FROST | btx::ICE_SAND) => Some(0x7f9b),
        Some(p @ CavePalette::DarkSlate) if material == p.materials()[1] => Some(19 * 0x421),
        Some(p @ CavePalette::DarkSlate) if material == p.materials()[2] => Some(24 * 0x421),
        _ => None,
    };
    if compact {
        return pack_terrain(faces, color);
    }
    let color = color.map_or([0x2140, 511 << 10], |c| [0x2040, c]);
    champion::quads(color, faces)
}

// Shortest lossless list for the same quads. Neighbours sharing an edge and
// its UVs are chained into quad strips. VTX_10 covers the 1/16-tile grid. Off
// the grid, a vertex sharing an axis with the previous one keeps it with
// VTX_XY, VTX_XZ or VTX_YZ, and a close one uses VTX_DIFF. An unchanged TEXCOORD stays in effect.
fn pack_terrain(faces: &[Face], color: Option<u32>) -> Vec<u8> {
    type Corner = ([u32; 3], u32);
    let quads: Vec<[Corner; 4]> = faces
        .iter()
        .map(|(points, uv)| {
            std::array::from_fn(|k| {
                (vtx16(points[k]), half_words(uv[k][0] * 16., uv[k][1] * 16.))
            })
        })
        .collect();
    // A strip may split a quad along its other diagonal. Keep the turned
    // corners of a path, whose texture folds along the first one, on their own.
    let folded = |(points, uv): &Face| {
        let gap = |v: [f32; 4]| (v[0] - v[1] + v[2] - v[3]).abs() > 0.01;
        (0..2).any(|n| gap(std::array::from_fn(|k| uv[k][n])))
            && !(0..3).any(|n| gap(std::array::from_fn(|k| points[k][n])))
    };
    let folded: Vec<bool> = faces.iter().map(folded).collect();
    let mut edges: BTreeMap<[Corner; 2], Vec<(usize, usize)>> = BTreeMap::new();
    for (i, quad) in quads.iter().enumerate().filter(|(i, _)| !folded[*i]) {
        for k in 0..4 {
            edges.entry([quad[k], quad[(k + 1) % 4]]).or_default().push((i, k));
        }
    }
    // Leave a quad by the side opposite its entry. The winding is preserved.
    let follow = |used: &[bool], first: usize, side: usize| {
        let mut chain = vec![(first, side)];
        loop {
            let (i, k) = chain[chain.len() - 1];
            let (a, b) = (quads[i][(k + 2) % 4], quads[i][(k + 3) % 4]);
            let next = edges.get(&[b, a]).into_iter().flatten().find(|(j, _)| {
                !used[*j] && !chain.iter().any(|(seen, _)| seen == j)
            });
            match next {
                Some(&next) => chain.push(next),
                None => return chain,
            }
        }
    };
    let mut used = vec![false; quads.len()];
    let (mut strips, mut single) = (Vec::new(), Vec::new());
    for i in 0..quads.len() {
        if used[i] || folded[i] {
            continue;
        }
        // Walk back to the start of the row, then forward from there.
        let chain = [0, 1]
            .map(|side| {
                let &(start, entry) = follow(&used, i, side + 2).last().unwrap();
                follow(&used, start, (entry + 2) % 4)
            })
            .into_iter()
            .max_by_key(Vec::len)
            .unwrap();
        if chain.len() == 1 {
            continue;
        }
        for (j, _) in &chain {
            used[*j] = true;
        }
        strips.push(chain);
    }
    single.extend((0..quads.len()).filter(|i| !used[*i]));

    let mut commands: Vec<(u8, Vec<u32>)> =
        vec![color.map_or((0x21, vec![511 << 10]), |c| (0x20, vec![c]))];
    let (mut last, mut last_uv) = (None::<[u32; 3]>, None);
    // VTX_DIFF reaches half a tile from the previous vertex.
    let step = |from: [u32; 3], to: [u32; 3]| {
        let delta: [i16; 3] =
            std::array::from_fn(|i| (to[i] as u16).wrapping_sub(from[i] as u16) as i16);
        delta
            .iter()
            .all(|d| (-512..512).contains(d))
            .then(|| delta.map(|d| d as u16 as u32 & 1023))
    };
    let mut emit = |commands: &mut Vec<(u8, Vec<u32>)>, (v, uv): Corner| {
        if last_uv.replace(uv) != Some(uv) {
            commands.push((0x22, vec![uv]));
        }
        let [x, y, z] = v;
        let same = |axis: usize| last.is_some_and(|l| l[axis] == v[axis]);
        commands.push(if v.iter().all(|c| c % 64 == 0) {
            let [a, b, c] = v.map(|c| c >> 6);
            (0x24, vec![a | b << 10 | c << 20])
        } else if same(1) {
            (0x26, vec![x | z << 16])
        } else if same(2) {
            (0x25, vec![x | y << 16])
        } else if same(0) {
            (0x27, vec![y | z << 16])
        } else if let Some([a, b, c]) = last.and_then(|l| step(l, v)) {
            (0x28, vec![a | b << 10 | c << 20])
        } else {
            (0x23, vec![x | y << 16, z])
        });
        last = Some(v);
    };
    for chain in strips {
        commands.push((0x40, vec![3])); // BEGIN quad strip
        let (first, side) = chain[0];
        emit(&mut commands, quads[first][side]);
        emit(&mut commands, quads[first][(side + 1) % 4]);
        for (i, k) in chain {
            emit(&mut commands, quads[i][(k + 3) % 4]);
            emit(&mut commands, quads[i][(k + 2) % 4]);
        }
    }
    // Plain quads come last: the sliding doors extend them.
    commands.push((0x40, vec![1]));
    for i in single {
        for corner in quads[i] {
            emit(&mut commands, corner);
        }
    }
    let mut bytes = Vec::new();
    for group in commands.chunks(4) {
        let mut ops = [0; 4];
        for (op, (command, _)) in ops.iter_mut().zip(group) {
            *op = *command;
        }
        bytes.extend(ops);
        for word in group.iter().flat_map(|(_, params)| params) {
            bytes.extend(word.to_le_bytes());
        }
    }
    bytes.extend(0x41u32.to_le_bytes());
    bytes
}

// WB tile planes index overlay 21's normal and distance tables. Normal 2
// gives y = 16 * (row - 15) - z in block-centred map units. Each local row
// therefore needs its own distance, even for an identical staircase.
fn walk_plane(terrain: Terrain, row: usize) -> [u8; 4] {
    const NORTH_DIST: [u16; 33] = [
        504, 3, 122, 60, 63, 103, 56, 59, 115, 75, 104, 71, 12, 47, 96, 0, 9, 2, 73, 69, 7, 6, 76,
        72, 68, 10, 118, 54, 119, 58, 57, 53, 290,
    ];
    let (normal, dist): (u16, u16) = match terrain {
        Plateau | PlateauEdge | CavePlateau | CaveLadderDown | CaveLadderUp => (0, 14), // horizontal at +16 map units
        StairsNorth => (2, NORTH_DIST[row]),
        _ => (0, 0),
    };
    (u32::from(normal) << 2 | u32::from(dist) << 16).to_le_bytes()
}

// Native blocks that serve as templates, by number of materials: 21, 25 and 26.
const TEMPLATES: [usize; 3] = [3, 43, 50];

/// A block with too many materials for the usual template takes a larger one.
/// Details are optional: if it still lacks room, in materials or in bytes, it
/// gives up the last ones its plan lists.
pub fn block(
    b: &Bridge,
    rows: &[Row],
    blocked: &[bool],
    origin: [usize; 2],
    index: usize,
    atlas: &Atlas,
    plan: &Plan,
) -> Result<Vec<u8>> {
    let build =
        |n, template| block_with(b, rows, blocked, origin, index, atlas, plan, n, template);
    let all = plan.details.len();
    let first = build(all, TEMPLATES[0]);
    if first.is_ok() {
        return first;
    }
    (0..=all)
        .rev()
        .flat_map(|n| TEMPLATES.map(|template| (n, template)))
        .skip(1)
        .find_map(|(n, template)| build(n, template).ok())
        .map_or(first, Ok)
}

#[allow(clippy::too_many_arguments)]
fn block_with(
    b: &Bridge,
    rows: &[Row],
    blocked: &[bool],
    [first, start]: [usize; 2],
    index: usize,
    atlas: &Atlas,
    plan: &Plan,
    details: usize,
    template: usize,
) -> Result<Vec<u8>> {
    if let Some(land) = &plan.hgss_land {
        return wrap_block(&land::block(b, land, index, plan.width() / 32)?, plan, rows, blocked, [first, start], index);
    }
    if plan.league_land() == Some(CHAMPION) {
        let body = champion::model(
            rom_asset!("assets/models/hgss/league/291.nsbmd"),
            rom_asset!("assets/models/hgss/league/295.nsbmd"),
        )?;
        return wrap_block(&body, plan, rows, blocked, [first, start], index);
    }
    if plan.hgss_interior() {
        // HGSS clears to black. Black's wider camera exposes the sky outside
        // the shell, so extend the opaque path with a black quad underneath.
        let source: &[u8] = if plan.league_entrance() {
            rom_asset!("assets/models/hgss/league/241.nsbmd")
        } else if let Some(land) = plan.league_land() {
            match land {
                291 => rom_asset!("assets/models/hgss/league/291.nsbmd"),
                292 => rom_asset!("assets/models/hgss/league/292.nsbmd"),
                293 => rom_asset!("assets/models/hgss/league/293.nsbmd"),
                294 => rom_asset!("assets/models/hgss/league/294.nsbmd"),
                _ => return Err("Unknown League land".into()),
            }
        } else if plan.celadon_gym() {
            if index == 0 {
                rom_asset!("assets/models/hgss/celadon/316.nsbmd")
            } else {
                rom_asset!("assets/models/hgss/celadon/374.nsbmd")
            }
        } else if plan.name_rater() {
            rom_asset!("assets/models/hgss/name-rater/280.nsbmd")
        } else if plan.hgss_elevator() {
            rom_asset!("assets/models/hgss/elevator/372.nsbmd")
        } else if plan.silph_lobby() {
            rom_asset!("assets/models/hgss/silph/303.nsbmd")
        } else if plan.saffron_gym() {
            rom_asset!("assets/models/hgss/saffron/314.nsbmd")
        } else {
            rom_asset!("assets/models/hgss/pewter/318.nsbmd")
        };
        let room = plan.room.as_ref().unwrap();
        let model = nsbmd::parse(source).ok_or("Invalid HGSS interior model")?;
        let tower_lift = plan.hgss_elevator() && room.floor == btx::TOWER;
        let floor = if tower_lift { "elev_a" } else { &room.floor };
        let path = model
            .draws
            .iter()
            .find(|d| model.materials[d.material].texture.as_deref() == Some(floor))
            .ok_or("Missing HGSS interior floor")?;
        let commands = if plan.league_land().is_some() {
            champion::backdrop()
        } else {
            let mut backdrop = Mesh::default();
            backdrop.room_backdrop(room.bounds, 0);
            champion::quads([0x2040, 0], &backdrop.0[BACKDROP])
        };
        let mut lists = nsbmd::model_lists(source).ok_or("Missing interior geometry")?;
        if plan.silph_lobby() && index == 0 {
            // HGSS leaves the side walls open below their caps. Continue
            // the two bands of the rear wall behind the lateral doors.
            for (shape, bottom, top, v) in [(2, 1.8125, 3.375, 32.), (3, 3.375, 4.875, 24.)] {
                let mut faces = Vec::new();
                for (x, a, b) in [(1., 14.9375, 2.5), (24., 2.5, 14.9375)] {
                    faces.push((
                        [[x, bottom, a], [x, bottom, b], [x, top, b], [x, top, a]],
                        [[0., v], [199., v], [199., v - 24.], [0., v - 24.]],
                    ));
                }
                let mut wall = encode_faces(&faces, false, "");
                wall[1] = 0x20;
                wall[8..12].copy_from_slice(&0x7fffu32.to_le_bytes());
                lists[shape].extend(wall);
            }
        }
        // Preserve the second block of the old lobby as sealed black space.
        if plan.silph_lobby() && index == 1 {
            lists.fill(vec![0; 4]);
        }
        if plan.saffron_gym() {
            // Black's lower camera looks through the lintel and suspended cables.
            // Keep the doorway posts, walls and cable anchors in land 314.
            lists[5] = vec![0; 4];
            filter_room_shape(&mut lists[1], &model.shapes[1], |tri| {
                tri.iter()
                    .all(|v| v.pos[2] * 4. + 16. > 27. && v.pos[1] * 4. > 3.)
            });
        }
        let mut aliases = Vec::new();
        if tower_lift {
            aliases.push(("elev_a", btx::TOWER));
        }
        if let Some(land) = plan.league_land() {
            // The side vault and the two gate frames share the mon3 mesh.
            let (wall, gate, material) = match land {
                291 => ("gof_kabe1", "gof_mon3", "km_lg_ice"),
                292 => ("gof_kabe1", "gof_mon3", "km_dojo"),
                293 => ("gof_3_kabe2", "gof_3_mon3", "km_fossil"),
                294 => ("gof_4_kabe1", "gof_4_mon3", "km_ghost"),
                _ => unreachable!(),
            };
            let mut sides = Mesh::default();
            sides.league_sides(land, material);
            aliases.push((wall, material));
            let white = |faces: &[Face]| {
                let mut bytes = encode_faces(faces, false, "");
                bytes[1] = 0x20;
                bytes[8..12].copy_from_slice(&0x7fffu32.to_le_bytes());
                bytes
            };
            for draw in &model.draws {
                let Some(tex) = model.materials[draw.material].texture.as_deref() else {
                    continue;
                };
                let list = &mut lists[draw.shape];
                // HGSS stores spare geometry outside the room. It becomes
                // visible on a wide screen once the vaults are removed.
                if tex.contains("_yobi") {
                    *list = vec![0; 4];
                } else if land == 292 && tex == "gof_mon2" {
                    // Only the centre bar fits between the corridor walls.
                    filter_room_shape(list, &model.shapes[draw.shape], |tri| {
                        tri.iter().any(|v| (v.pos[0] * 4. + 9.5).abs() > 1.5)
                    });
                } else if tex == gate {
                    filter_room_shape(list, &model.shapes[draw.shape], |tri| {
                        tri.iter().all(|v| {
                            let z = v.pos[2] * 4. + 16.;
                            (5.0..19.5).contains(&z) || (land == 292 && z >= 19.5)
                                || (v.pos[0] * 4. + 9.5).abs() > 5.
                        })
                    });
                } else if tex == wall {
                    *list = white(&sides.0[material]);
                } else if land == 292 {
                    match tex {
                        "gof_2_ki1" | "gof_2_ki4" | "gof_2_ha" | "gof_2_ne1"
                        | "gof_2_yuka3" | "gof_2_miti1" | "gof_2_miti2" | "gof_2_yuka1"
                        | "gof_2_yuka2" => *list = vec![0; 4],
                        "gof_2_f01" => {
                            let mut mat = Mesh::default();
                            for x in 1..12 {
                                for z in 8..16 {
                                    mat.floor_patch(
                                        "hg_i_mft",
                                        [x as f32, z as f32, 1., 1.],
                                        0.07,
                                        [0., 0., 16., 16.],
                                    );
                                }
                            }
                            *list = white(&mat.0["hg_i_mft"]);
                            aliases.push((tex, "hg_i_mft"));
                        }
                        _ => {}
                    }
                }
            }
            if land == 294 {
                aliases.push(("gof_mark", "gof_mark4"));
            }
        }
        lists[path.shape].extend(commands);
        let mut body =
            nsbmd::replace_map_lists(source, &lists).ok_or("Cannot add HGSS interior backdrop")?;
        if !aliases.is_empty() {
            for range in nsbmd::binding_ranges(&body).ok_or("Missing League bindings")? {
                btx::rebind(&mut body[range], |name| {
                    let key = name.strip_suffix("_pl").unwrap_or(name);
                    let alias = aliases.iter().find(|(old, _)| *old == key);
                    Ok(alias
                        .map_or_else(|| name.to_string(), |(_, new)| name.replacen(key, new, 1)))
                })?;
            }
        }
        if plan.name_rater() || plan.hgss_elevator() || plan.league_entrance() {
            // Keep the material bindings in sync with Black's palette names.
            let [_, palettes] = nsbmd::binding_ranges(&body).ok_or("Missing house palettes")?;
            btx::rebind(&mut body[palettes], |name| {
                Ok(match name {
                    "bike_02" => "name_yuka_pl".into(),
                    "bike_02_2" | "book02" => format!("{name}_pl"),
                    other => other.to_string(),
                })
            })?;
        }
        return wrap_block(&body, plan, rows, blocked, [first, start], index);
    }
    if plan.cycling_road {
        macro_rules! land {
            ($($file:literal),*) => {
                [$(rom_asset!(concat!("assets/models/hgss/cycling/", $file, ".nsbmd")).as_slice()),*]
            };
        }
        let models = land!("176w", "176e", "177w", "177e", "178w", "178e", "179w", "179e");
        return wrap_block(models[index], plan, rows, blocked, [first, start], index);
    }
    let raw = b.member(Member { arc: 8, index: template })?;
    let bmd = raw.get(20..).ok_or("Incomplete template block")?;
    let model = nsbmd::parse(bmd).ok_or("Cannot read the model in block 3")?;
    if model.pos_scale != 64. || model.nodes != [nsbmd::Affine::IDENTITY] {
        return Err("Unsupported model scale or transform".into());
    }
    let mut mesh = if let Some(deck) = plan.props.iter().find(|p| plan.shape(p) == packs::Shape::Promenade) {
        // The liner supplies the deck. Plan rows describe foot collisions only.
        let mut sea = Mesh::default();
        // One animated sea up to the horizon of the panorama. A second water
        // beyond the block would show its edge in the battle light.
        let (y, side) = (deck.elevation, panorama::SIDE);
        for left in [16.5 - side, 16.5] {
            for near in (0..10).map(|i| 48. - 16. * i as f32) {
                let far = (near - 16.).max(16. + panorama::HORIZON);
                let u = left.rem_euclid(2.) * 16.;
                let v = far.rem_euclid(2.) * 16.;
                sea.0.entry("sea_mizu1".into()).or_default().push((
                    [[left, y, near], [left + side, y, near], [left + side, y, far], [left, y, far]],
                    [[u, v + (near - far) * 16.], [u + side * 16., v + (near - far) * 16.], [u + side * 16., v], [u, v]],
                ));
            }
        }
        promenade(&mut sea);
        // The encoder stops 32 tiles from the centre. Shrink the mesh here
        // and give the scale back to the finished model.
        for [x, h, z] in sea.0.values_mut().flatten().flat_map(|(points, _)| points) {
            *x = 16. + (*x - 16.) / PROMENADE_SCALE;
            *h /= PROMENADE_SCALE;
            *z = 16. + (*z - 16.) / PROMENADE_SCALE;
        }
        sea
    } else if let Some(r) = &plan.room {
        let mut m = Mesh::default();
        let [x, z, width, _] = r.bounds.map(|v| v as f32);
        // A black surround hides the outdoor clear colour beyond the room.
        let cutout = |a: usize, b: usize| {
            r.cutouts
                .iter()
                .any(|&[u, v, w, h]| (u..u + w).contains(&a) && (v..v + h).contains(&b))
        };
        let wall = |a: usize, b: usize| rows[b][a].terrain() == Blocked && !cutout(a, b);
        let mut previous_back = None;
        let floor_tile = |m: &mut Mesh, a: usize, b: usize, top: f32, w: f32, h: f32| {
            let left = a as f32;
            if r.floor == "hg_i_games" {
                // One 32-pixel diamond pattern spans two tiles on each axis.
                m.floor_patch(&r.floor, [left, top, w, h], 0.,
                    [(a % 2) as f32 * 16., (top % 2.) * 16., w * 16., h * 16.]);
                return;
            }
            if r.tomb.is_some() {
                m.tomb_tile(rows, a, b, top, h);
                return;
            }
            let region = r.floor_regions.iter().rev().find(|region| {
                let [x, z, width, depth] = region.bounds;
                a >= x && b >= z && a < x + width && b < z + depth
            });
            if let Some(region) = region.filter(|region| {
                region.stretch
                    && top >= b as f32
                    && rows[b][a].texture() == Some(region.texture.as_str())
            }) {
                let [x, z, width, depth] = region.bounds;
                let id = &region.texture;
                let tex = &atlas[id];
                let du = tex.width as f32 / width as f32;
                let dv = tex.height as f32 / depth as f32;
                m.floor_patch(
                    id,
                    [left, top, w, h],
                    0.,
                    [(a - x) as f32 * du, (b - z) as f32 * dv, du * w, dv * h],
                );
            } else if r.floor == btx::TOWER {
                // Continue the five-tile court texture across the whole room.
                let step = 64. / 5.;
                let origin = r.floor_regions.first().map_or(0, |q| q.bounds[1]);
                let v = (top - origin as f32).rem_euclid(5.) * step;
                m.floor_patch(&r.floor, [left, top, w, h], 0., [0., v, w * step, h * step]);
            } else if btx::league_sheet(&r.floor).is_some() {
                let [x, _, width, _] = r.bounds;
                let patch = if rows[b][a].texture() == Some(&r.floor) {
                    32.
                } else if a == x || a == x + width - 1 {
                    16.
                } else {
                    0.
                };
                let horizontal = region.is_some_and(|q| q.bounds[2] > q.bounds[3]);
                let uv = m.floor_patch(
                    &r.floor,
                    [left, top, w, h],
                    0.,
                    [patch, 48., 16. * w, 16. * h],
                );
                if horizontal {
                    uv.rotate_right(1);
                }
            } else if let Some(id) = rows[b][a].texture() {
                let info = &atlas[id];
                let y = if info.transparent {
                    m.floor(&r.floor, left, top, 0., w, h);
                    1. / 32.
                } else {
                    0.
                };
                m.surface_tile(id, info, [left, y, top], w, h);
            } else {
                m.floor(&r.floor, left, top, 0., w, h);
            }
        };
        // Imported materials can clamp. Repeat the floor and wall explicitly.
        for col in 0..r.bounds[2] {
            let left = x + col as f32;
            for row in 0..r.bounds[3] {
                let a = r.bounds[0] + col;
                let b = r.bounds[1] + row;
                if cutout(a, b) {
                    continue;
                }
                if r.floor != btx::POOL && rows[b][a].terrain() == Water {
                    m.floor("sea_mizu1", left, b as f32, 0., 1., 1.);
                    continue;
                }
                if let Some(p) = &r.partitions {
                    if rows[b][a].terrain() == Blocked {
                        let neighbours = [
                            row > 0 && wall(a, b - 1),
                            col + 1 < r.bounds[2] && wall(a + 1, b),
                            row + 1 < r.bounds[3] && wall(a, b + 1),
                            col > 0 && wall(a - 1, b),
                        ];
                        if btx::league_sheet(&p.side).is_some() {
                            m.league_pillar(&p.side, left, b as f32, neighbours);
                        } else {
                            let corners = [
                                neighbours[1] && neighbours[2] && wall(a + 1, b + 1),
                                neighbours[3] && neighbours[2] && wall(a - 1, b + 1),
                            ];
                            if p.railings {
                                floor_tile(&mut m, a, b, b as f32, 1., 1.);
                            }
                            m.partition(p, left, b as f32, neighbours, corners);
                            if p.tall && !neighbours[2] {
                                floor_tile(&mut m, a, b, b as f32 + 0.5, 1., 0.5);
                            }
                        }
                        continue;
                    }
                }
                // The descending stair model extends below floor level.
                // A two-tile south-facing landing opens onto the rotated staircase.
                if let Some(stair) = plan.warps.iter().find(|w| {
                    w.kind == events::Kind::StairsSouth
                        && (w.at[0]..w.at[0] + 2).contains(&a)
                        && (w.at[1]..w.at[1] + 2).contains(&b)
                }) {
                    if b > stair.at[1] {
                        m.floor(&r.floor, left, b as f32 + 0.625, 0., 1., 0.375);
                    }
                    continue;
                }
                if let Some(stair) = plan.warps.iter().find(|w| {
                    w.kind == events::Kind::DownEast && w.at[1] == b && (w.at[0]..=w.at[0] + 1).contains(&a)
                }) {
                    // The east-facing rail ends a quarter tile inside the model.
                    // Keep the landing flush with its first tread.
                    if a == stair.at[0] {
                        floor_tile(&mut m, a, b, z + row as f32, 0.25, 1.);
                    } else {
                        m.floor(&r.floor, left + 0.875, b as f32, 0., 0.125, 1.);
                    }
                    continue;
                }
                if let Some(stair) = plan.warps.iter().find(|w| {
                    w.kind == events::Kind::Down && w.at[1] == b && (a..=a + 1).contains(&w.at[0])
                }) {
                    // The handrail starts a quarter tile inside the opening.
                    if r.bounds[0] + col < stair.at[0] {
                        floor_tile(&mut m, a, b, z + row as f32, 0.375, 1.);
                    }
                    continue;
                }
                if r.floor == btx::POOL {
                    m.pool_tile(rows, r, a, b);
                } else {
                    floor_tile(&mut m, a, b, z + row as f32, 1., 1.);
                }
            }
            let Some(back_row) = r.back_row(r.bounds[0] + col) else {
                previous_back = None;
                continue;
            };
            if r.stepped_walls {
                if let Some(previous) = previous_back {
                    m.wall_step(&r.wall, left, previous, back_row);
                }
                previous_back = Some(back_row);
                if col == 0 {
                    m.wall_panel(
                        &r.wall,
                        [left, back_row as f32],
                        [left, back_row as f32 - WALL_INSET],
                    );
                }
                if col + 1 == r.bounds[2] {
                    m.wall_panel(
                        &r.wall,
                        [left + 1., back_row as f32 - WALL_INSET],
                        [left + 1., back_row as f32],
                    );
                }
            }
            let z = back_row as f32;
            let north = z - WALL_INSET;
            if r.floor == btx::POOL {
                m.pool_quad(
                    [
                        [left, 0., z],
                        [left + 1., 0., z],
                        [left + 1., 0., north],
                        [left, 0., north],
                    ],
                    [48., 0., 16., 10.],
                );
            } else {
                floor_tile(&mut m, r.bounds[0] + col, back_row, north, 1., WALL_INSET);
            }
            m.wall_panel(&r.wall, [left, north], [left + 1., north]);
        }
        // Reuse the entrance from HeartGold land 303. Its original lobby
        // already includes the frame, other rooms only place the two leaves.
        for door in plan.props.iter().filter(|p| p.model == 53311) {
            let [a, b, _, _] = door.bounds;
            let north = b as f32 - WALL_INSET;
            if r.back_row(a) != Some(b) {
                // A second section of the Rocket basement after a cutout.
                for col in a-1..=a+1 {
                    floor_tile(&mut m, col, b, north, 1., WALL_INSET);
                    m.wall_panel(&r.wall, [col as f32, north], [col as f32 + 1., north]);
                }
            }
            m.lift_frame(a as f32 + 0.5, north)?;
        }
        for &[a, b] in &r.pool_ladders {
            let south = rows[b - 1][a].terrain() == Water;
            m.pool_ladder(
                a as f32,
                if south { b as f32 + 1. } else { b as f32 },
                if south { -1. } else { 1. },
            );
        }
        // Wind the panels towards the room. Keep the camera-facing side open.
        for row in 0..r.bounds[3] {
            let front = z + row as f32 + 1.;
            let back = if row == 0 && !r.stepped_walls {
                z - WALL_INSET
            } else {
                front - 1.
            };
            if !cutout(r.bounds[0], r.bounds[1] + row)
                && !plan.warps.iter().any(|w| {
                    w.kind == events::Kind::ExitWest
                        && w.at[0] + 1 == r.bounds[0]
                        && w.at[1] == r.bounds[1] + row
                })
            {
                m.wall_panel(&r.wall, [x, front], [x, back]);
            }
            if !cutout(r.bounds[0] + r.bounds[2] - 1, r.bounds[1] + row) {
                m.wall_panel(&r.wall, [x + width, back], [x + width, front]);
            }
        }
        // An open leaf has to show the way out, not the panelling behind it.
        for door in plan.props.iter().filter(|p| {
            matches!(p.model, 39847 | 40985) && !p.passable && !p.static_pose
        }) {
            let [a, b, _, _] = door.bounds;
            if plan.side_door([a, b]) {
                let [x, z] = [a as f32, b as f32 + 1.];
                m.doorway([x + 0.02, z], [0., -1.]);
                // The leaf swings past the wall. Keep it out of the void beside the room.
                m.quad(
                    BACKDROP,
                    [[x - 1.25, 0., z], [x - 0.02, 0., z], [x - 0.02, 3.25, z], [x - 1.25, 3.25, z]],
                    12.,
                    12.,
                );
            } else if door.rotation() == 0.
                && r.back_row(a) == Some(b)
                && btx::league_sheet(&r.floor).is_none()
            {
                m.doorway([a as f32, b as f32 - WALL_INSET + 0.02], [1., 0.]);
            }
        }
        for item in &r.decor {
            let y = match item.kind {
                DecorKind::Books => r.book_height(item.at, &plan.props).ok_or("Missing book support")?,
                DecorKind::FloorBooks => 0.,
            };
            let [x, z] = item.at.map(|n| n as f32 + 0.5);
            m.books(x, y, z);
        }
        for &[x, z] in &r.binoculars {
            m.binoculars(x as f32 + 0.5, z as f32 + 0.45);
        }
        for fixture in &r.arcade {
            m.arcade_fixture(fixture);
        }
        if let Some(tomb) = &r.tomb {
            m.tomb_decor(tomb, &plan.warps);
        }
        if btx::league_sheet(&r.floor).is_some() {
            for warp in &plan.warps {
                let [a, b] = warp.at.map(|v| v as f32);
                match warp.kind {
                    events::Kind::Door => m.league_gate(&r.floor, a + 0.5, b),
                    events::Kind::Exit => {
                        for i in [-1., 0., 1.] {
                            m.floor_patch(
                                &r.floor,
                                [a + i + 0.05, b + 0.05, 0.9, 0.9],
                                0.035,
                                [0., 32., 16., 16.],
                            );
                        }
                    }
                    _ => {}
                }
            }
        }
        for &pipe in &r.pipes {
            m.pipe(pipe);
        }
        for panel in &r.panels {
            let [x, z] = panel.at.map(|v| v as f32);
            if let PanelKind::Floor(n) | PanelKind::WallFloor(n) = panel.kind {
                let u = (n % 4) as f32 * 16.;
                let v = (n / 4) as f32 * 16.;
                let points = if matches!(panel.kind, PanelKind::WallFloor(_)) {
                    // Reuse the lift number above the shutter on the rear wall.
                    let front = z - WALL_INSET + 0.03125;
                    [
                        [x - 0.125, 1.75, front],
                        [x + 1.125, 1.75, front],
                        [x + 1.125, 3., front],
                        [x - 0.125, 3., front],
                    ]
                } else {
                    let y = 0.0625;
                    [
                        [x, y, z + 1.],
                        [x + 1., y, z + 1.],
                        [x + 1., y, z],
                        [x, y, z],
                    ]
                };
                m.0.entry(btx::LIFT.into()).or_default().push((
                    points,
                    [[u, v + 16.], [u + 16., v + 16.], [u + 16., v], [u, v]],
                ));
                continue;
            }
            let (u, turns) = match panel.kind {
                PanelKind::Floor(_) | PanelKind::WallFloor(_) => unreachable!(),
                PanelKind::Right => (0., 0),
                PanelKind::Down => (0., 1),
                PanelKind::Left => (0., 2),
                PanelKind::Up => (0., 3),
                PanelKind::Stop => (16., 0),
            };
            let mut uv = [[u, 16.], [u + 16., 16.], [u + 16., 0.], [u, 0.]];
            uv.rotate_left(turns);
            let y = 0.0625;
            m.0.entry(btx::PANELS.into()).or_default().push((
                [
                    [x, y, z + 1.],
                    [x + 1., y, z + 1.],
                    [x + 1., y, z],
                    [x, y, z],
                ],
                uv,
            ));
        }
        for &[x, z] in &r.shrubs {
            m.tree(x as f32, z as f32, 1.);
        }
        for &[x, z] in &r.rubble {
            m.rubble([x, z], details::heading(plan.zone, x, z));
        }
        for grave in &r.graves {
            m.grave(grave.at, grave.gold);
        }
        if let (Some(rect), Some(carpet)) = (r.rug, &r.carpet) {
            if btx::league_sheet(carpet).is_some() {
                m.floor_patch(carpet, rect.map(|n| n as f32), 0.025, [16., 0., 48., 48.]);
            } else if (r.full_carpet || r.tiled_carpet)
                && ((carpet == "hg_i_rugred" && rect[3] >= 2)
                    || (carpet == "hg_i_rugpur" && rect[2] >= 2))
            {
                m.bordered_rug(carpet, rect, r.full_carpet);
            } else if r.tiled_carpet {
                let tex = &atlas[carpet];
                m.tiled_carpet(carpet, rect, [tex.width, tex.height]);
            } else {
                let [a, b, c, d] = rect.map(|v| v as f32);
                m.quad(
                    carpet,
                    [
                        [a, 0.02, b + d],
                        [a + c, 0.02, b + d],
                        [a + c, 0.02, b],
                        [a, 0.02, b],
                    ],
                    if r.full_carpet {
                        atlas[carpet].width as f32
                    } else {
                        16.
                    },
                    if r.full_carpet {
                        atlas[carpet].height as f32
                    } else {
                        16.
                    },
                );
            }
        }
        if plan.chunks.len() > 1 {
            // Build in room coordinates so partitions join across the seam.
            // Each quad belongs to exactly one block, including vertical faces.
            for faces in m.0.values_mut() {
                faces.retain_mut(|(p, _)| {
                    let block = |axis: usize, extent: usize| {
                        let center = p.iter().map(|q| q[axis]).sum::<f32>() / 4.;
                        center.min(extent as f32 - 0.01) as usize / 32
                    };
                    if block(0, plan.width()) != first / 32
                        || block(2, plan.rows.len()) != start / 32
                    {
                        return false;
                    }
                    for q in p {
                        q[0] -= first as f32;
                        q[2] -= start as f32;
                    }
                    true
                });
            }
            m.0.retain(|_, faces| !faces.is_empty());
        }
        if r.stairwell {
            m = Mesh::default();
            m.spiral(None);
        }
        if !plan.spiral_stairs() {
            m.room_backdrop(r.bounds, first);
        } else {
            m.floor(BACKDROP, -15., -15., -20., 62., 62.);
            // At the lower pitch, the wide view reaches past the floor
            // backdrop during the turn. Close its horizon on all sides.
            let corners = [[-14., 46.], [-14., -14.], [46., -14.], [46., 46.], [-14., 46.]];
            for edge in corners.windows(2) {
                let [[x, z], [u, v]] = [edge[0], edge[1]];
                m.quad(BACKDROP, [
                    [x, -20., z], [u, -20., v], [u, 22., v], [x, 22., z],
                ], 16., 16.);
            }
        }
        if r.sea_backdrop {
            // The camera cuts south of the cabin. Leave the playable area
            // and its black surround intact, even on wide displays.
            for z in 16..40 {
                m.ground_strip("sea_mizu1", -15., 47., z as f32, WATER_LEVEL, 0.);
            }
        }
        m
    } else {
        let [left, top] = plan.block_origin(index, 0);
        outdoor_geometry(
            rows,
            [first, start],
            atlas,
            plan.ring_road.as_ref(),
            plan.ice_cave,
            plan.pass_margin,
            &|x, z| details::heading(plan.zone, left + x, top + z),
        )
    };
    // Displace shared vertices continuously over each flight. The treads
    // already contain the rise, so only lift them by their base height.
    if !plan.north_flights.is_empty() {
        for (material, faces) in &mut mesh.0 {
            for (points, _) in faces {
                let row =
                    (points.iter().map(|p| p[2]).sum::<f32>() * 0.25 - 0.001).floor() as usize;
                for p in points {
                    p[1] += if material == STAIR_STONE {
                        plan.terrace_height(row) as f32
                    } else {
                        1. + plan
                            .north_flights
                            .iter()
                            .map(|&z| (z as f32 + 1. - p[2]).clamp(0., 1.))
                            .sum::<f32>()
                    };
                }
            }
        }
        // The adjoining block starts one level lower. Close the exposed
        // south edge both under the landing and above the shared cliffs.
        mesh.quad(
            PLATEAU_ROCK,
            [[0., 0., 32.], [32., 0., 32.], [32., 1., 32.], [0., 1., 32.]],
            512.,
            16.,
        );
        let edges: Vec<_> = mesh
            .0
            .get(CLIFF_TOP)
            .into_iter()
            .flatten()
            .filter(|(face, _)| face[0][2] == 32. && face[1][2] == 32.)
            .map(|(face, _)| [face[0], face[1]])
            .collect();
        for [left, right] in edges {
            let below = |[x, y, z]: Point| [x, y - 1., z];
            mesh.quad(
                CLIFF_FACE,
                [below(left), below(right), right, left],
                16.,
                16.,
            );
        }
    }
    // One quad per tile, so a decal follows the ground on a slope.
    let origin = plan.block_origin(index, 0);
    let open = |detail: &details::Detail, x: usize, z: usize| {
        detail.lies_on(&rows[start + z][first + x]) && !blocked[z * 32 + x]
    };
    for (layer, x, z, side) in details::scatter(plan, atlas, origin, open) {
        if layer >= details {
            continue;
        }
        let faces = mesh.0.entry(plan.details[layer].texture.clone()).or_default();
        for (i, j) in (0..side * side).map(|i| (i % side, i / side)) {
            let [a, b] = [(x + i) as f32, (z + j) as f32];
            let [u, v] = [i as f32 * 16., j as f32 * 16.];
            // Above the meadow and below the flowers.
            let y = 1. / 32.;
            faces.push((
                [[a, y, b + 1.], [a + 1., y, b + 1.], [a + 1., y, b], [a, y, b]],
                [[u, v + 16.], [u + 16., v + 16.], [u + 16., v], [u, v]],
            ));
        }
    }
    if let Some(relief) = &plan.ground {
        mesh.margins(plan, index);
        // The strip at the foot of a terrace belongs to the lower ground.
        if let Some(low) = relief.lower_ground(rows, [first, start]) {
            let mut foot = Mesh::default();
            for z in start..start + 32 {
                foot.ground_row(&low, z, first, atlas, plan.ring_road.as_ref());
            }
            for (material, mut faces) in foot.0 {
                for p in faces.iter_mut().flat_map(|(points, _)| points) {
                    p[0] -= first as f32;
                    p[2] -= start as f32;
                }
                mesh.0.insert(format!("{}{material}", relief::FOOT_LAYER), faces);
            }
        }
        relief.apply(&mut mesh.0, [first, start]);
    }
    for w in &plan.warps {
        let [x, z] = w.at;
        if z / 32 * (plan.width() / 32) + x / 32 == index && w.cave_opening(plan) {
            let mut opening = Mesh::default();
            let (dx, dz) = w.kind.approach();
            opening.wall_opening((x % 32) as f32, (z % 32) as f32, (dx, dz));
            let level = plan.ground.as_ref().map_or(0., |ground| {
                ground.level(x.wrapping_add_signed(dx), z.wrapping_add_signed(dz))
            });
            for (material, mut faces) in opening.0 {
                for p in faces.iter_mut().flat_map(|(points, _)| points) {
                    p[1] += level;
                }
                mesh.0.entry(material).or_default().extend(faces);
            }
        }
    }
    // A cave mouth shows as daylight on the floor, brightest where it is left.
    for w in &plan.warps {
        let [x, z] = w.at;
        if z / 32 * (plan.width() / 32) + x / 32 == index && w.daylight(plan) {
            let level = plan.ground.as_ref().map_or(0., |ground| ground.level(x, z - 1));
            // The beam spreads as it falls into the cave.
            let [a, b, width] = [(x % 32) as f32, (z % 32) as f32, w.width as f32];
            let y = level + 0.04;
            mesh.0.entry(DAYLIGHT.into()).or_default().push((
                [
                    [a - 0.5, y, b + 1.],
                    [a + width + 0.5, y, b + 1.],
                    [a + width, y, b - 1.],
                    [a, y, b - 1.],
                ],
                [[0., 16.], [16., 16.], [12., 0.], [4., 0.]],
            ));
        }
    }
    if plan.ground.is_none() {
        mesh.margins(plan, index);
    }
    if plan.forest_edges {
        mesh.forest_edges();
    }
    if let Some([x, z]) = plan.double_gate {
        if z / 32 * (plan.width() / 32) + x / 32 == index {
            mesh.double_gate((x % 32) as f32, (z % 32) as f32);
        }
    }
    let doors = plan
        .mall
        .map(|center| mesh.mall(center, first, start))
        .unwrap_or_default();
    let mut sliding = Vec::new();
    let mut flights = Vec::new();
    if plan.spiral_stairs() {
        mesh.0.entry(btx::GRAVES.into()).or_default();
    }
    // Leave small maps byte-identical. Reserve room for the model header
    // and material tables when the uncompressed quads approach 96 KiB.
    let compact = mesh.0.values().map(Vec::len).sum::<usize>() * 56 > 88 * 1024;
    // Multi-level caves combine dense rubble, walls and staircases. Snap only
    // their rock meshes to the VTX_10 grid to fit the field loader's buffer.
    // Apply this to every block so shared cliff edges stay coincident.
    if plan.ice_cave || rows.iter().flatten().any(|c| c.terrain() == CavePlateau) {
        for material in [ROCK, ROCK_FACE, btx::ICE] {
            if let Some(faces) = mesh.0.get_mut(material) {
                for (points, _) in faces {
                    for coord in points.iter_mut().flatten() {
                        *coord = (*coord * 16.).round() / 16.;
                    }
                }
            }
        }
    }
    if plan.ice_cave || plan.cave_palette.is_some() {
        mesh.floor(BACKDROP, -15., -15., -2., 62., 62.);
    }
    if let Some(palette) = plan.cave_palette {
        mesh.cave_palette(palette);
    }
    if let Some(sand) = mesh.0.remove(btx::CAVE_SAND) {
        mesh.0.insert(plan.sand_material().into(), sand);
    }
    let mut lists = vec![vec![0; 4]; model.shapes.len()];
    let mut free = Vec::new();
    for draw in &model.draws {
        let mat = &model.materials[draw.material];
        if mat.alpha < 31 {
            continue;
        }
        let Some(id) = mat.texture.as_deref() else {
            continue;
        };
        if let Some(faces) = mesh.0.remove(id) {
            lists[draw.shape] = encode_terrain(&faces, compact, id, plan.cave_palette);
        } else if model.materials.iter().filter(|m| m.texture == mat.texture).count() == 1 {
            // Water has two passes sharing the same texture binding.
            free.push((draw, id));
        }
    }
    if mesh.0.len() > free.len() {
        return Err(format!("Too many textures in the block at Z={start}: {} additional materials for {} free slots",mesh.0.len(),free.len()).into());
    }
    let mut bindings = Vec::new();
    for ((id, faces), (draw, old)) in mesh.0.into_iter().zip(free) {
        let info = atlas
            .get(&id)
            .ok_or_else(|| format!("Missing material {id}"))?;
        lists[draw.shape] = encode_terrain(&faces, compact, &id, plan.cave_palette);
        if id == btx::GRAVES && plan.spiral_stairs() {
            if let Some(p) = plan.props.iter().find(|p| p.side_stair() && p.model == 32771) {
                let list = &mut lists[draw.shape];
                list.truncate(list.len() - 4);
                let mut flight = Mesh::default();
                let steps = flight.spiral(Some(p));
                let faces = &flight.0[btx::GRAVES];
                let [x, z, _, _] = p.bounds;
                flights.push((draw.shape, list.len(), [
                    steps as i32, 5,
                    (x * 65536 + 32768) as i32,
                    (z * 65536 + 32768) as i32, 1,
                ]));
                // VTX_16 ignores the high halfword of Z. Preserve the true
                // height there for the overhead cutaway.
                let encoded = encode_faces(faces, false, &id);
                let mut pairs = encoded[12..encoded.len()-4].chunks_exact(28);
                for i in 0..steps {
                    // END, POLYGON_ATTR, BEGIN. Eidos adjusts just the alpha.
                    list.extend(0x00402941u32.to_le_bytes());
                    list.extend(0x001f8081u32.to_le_bytes());
                    list.extend(1u32.to_le_bytes());
                    let count = if i % 2 == 0 { 8 } else { 6 };
                    for _ in 0..count*2 {
                        let pair = pairs.next().ok_or("Missing tread faces")?;
                        let mut words = <[u8; 28]>::try_from(pair).unwrap();
                        for y in [10, 22] {
                            words.copy_within(y..y+2, y+4);
                        }
                        list.extend(words);
                    }
                }
                if pairs.next().is_some() { return Err("Extra tread faces".into()); }
                list.extend(0x00002941u32.to_le_bytes());
                list.extend(0x001f8081u32.to_le_bytes());
            }
        }
        if id == btx::MALL && !doors.is_empty() {
            // Insert ordinary VTX_16 quads before END. Unmodified renderers
            // see the closed doors. Eidos moves just their sliding axis.
            let list = &mut lists[draw.shape];
            list.truncate(list.len() - 4);
            for leaf in &doors {
                let encoded = encode_faces(&[leaf.face], false, &id);
                let axis = if leaf.direction.abs() == 1 { 0 } else { 2 };
                let closed = |i: usize| ((leaf.face.0[i][axis] - 16.) * 1024.).round() as i32;
                sliding.push((
                    draw.shape,
                    list.len(),
                    [
                        leaf.center[0],
                        leaf.center[1],
                        leaf.direction,
                        closed(0),
                        closed(1),
                    ],
                ));
                list.extend_from_slice(&encoded[12..encoded.len() - 4]);
            }
            list.extend(0x41u32.to_le_bytes());
        }
        bindings.push((draw.material, old, id, info));
    }
    let mut body = nsbmd::replace_map_lists(bmd, &lists).ok_or("Cannot re-encode block 3")?;
    if template != TEMPLATES[0] {
        // Give every material the look it has in the usual template, or its
        // plain ground look, so the block matches its neighbours.
        let raw = b.member(Member { arc: 8, index: TEMPLATES[0] })?;
        let usual = raw.get(20..).ok_or("Incomplete template block")?;
        let looks = nsbmd::parse(usual).ok_or("Cannot read the usual template")?;
        let mut passes = BTreeMap::<&str, usize>::new();
        for (at, mat) in model.materials.iter().enumerate() {
            let Some(old) = mat.texture.as_deref() else {
                continue;
            };
            let id = bindings.iter().find(|(m, ..)| *m == at).map_or(old, |(.., id, _)| id.as_str());
            // Water draws the same picture twice.
            let pass = passes.entry(id).or_default();
            let look = |id: &str, pass| {
                let mut same = (0..looks.materials.len())
                    .filter(|&i| looks.materials[i].texture.as_deref() == Some(id));
                same.nth(pass)
            };
            let source = look(id, *pass).or_else(|| look("michi01b", 0)).ok_or("Missing ground look")?;
            *pass += 1;
            nsbmd::copy_map_material(&mut body, at, usual, source)
                .ok_or_else(|| format!("Cannot copy the look of {id}"))?;
        }
    }
    for (mat, old, id, info) in bindings {
        nsbmd::retarget_map_material(
            &mut body,
            mat,
            old,
            &id,
            info.width as u16,
            info.height as u16,
            // Ground strips span multiple tiles. The borrowed material may clamp S.
            id == CAVE_FLOOR || id == btx::FROST || btx::town_sheet(&id).is_some()
                || plan.cave_palette.is_some_and(|p| id == p.materials()[0])
                || (!plan.scenery.is_empty() && matches!(id.as_str(), CLIFF_TOP | CLIFF_FACE)),
            // Loose ground runs on across blocks, so its shade must match.
            spreads(&id, open_air(rows)),
        )
        .ok_or_else(|| format!("Cannot bind {id} to material {old}"))?;
    }
    // replace_map_lists writes the lists contiguously at the end of BMD.
    // The optional directory sits outside the BMD, before the grid.
    if plan.spiral_stairs() {
        nsbmd::set_map_box_height(&mut body, -20, 22).ok_or("Invalid stairwell bounds")?;
    }
    if let Some(relief) = &plan.ground {
        let [low, high] = relief.range();
        nsbmd::set_map_box_height(&mut body, low.floor() as i16 - 2, high.ceil() as i16 + 5)
            .ok_or("Invalid relief bounds")?;
    }
    if !flights.is_empty() {
        let end = 20 + body.len();
        for (shape, at, record) in &flights {
            let offset = end - lists[*shape..].iter().map(Vec::len).sum::<usize>() + at;
            body.extend(u32::try_from(offset)?.to_le_bytes());
            body.extend(record.map(i32::to_le_bytes).concat());
        }
        body.extend(u32::try_from(flights.len())?.to_le_bytes());
        body.extend(b"HEL2");
    }
    if !sliding.is_empty() {
        let end = 20 + body.len();
        for (shape, at, record) in &sliding {
            let offset = end - lists[*shape..].iter().map(Vec::len).sum::<usize>() + at;
            body.extend(u32::try_from(offset)?.to_le_bytes());
            body.extend(record.map(i32::to_le_bytes).concat());
        }
        body.extend(u32::try_from(sliding.len())?.to_le_bytes());
        body.extend(b"SLID");
    }
    if plan.props.iter().any(|p| plan.shape(p) == packs::Shape::Promenade) {
        nsbmd::set_rigid_scale(&mut body, (64. * PROMENADE_SCALE) as u16).ok_or("Invalid sea scale")?;
    }
    let block = wrap_block(&body, plan, rows, blocked, [first, start], index)?;
    if block.len() > BLOCK_BYTES {
        return Err(format!(
            "The block at X={first}, Z={start} needs {} bytes. The field loader reserves {BLOCK_BYTES}: simplify its terrain",
            block.len()
        )
        .into());
    }
    Ok(block)
}

fn wrap_block(
    body: &[u8],
    plan: &Plan,
    rows: &[Row],
    blocked: &[bool],
    [first, start]: [usize; 2],
    index: usize,
) -> Result<Vec<u8>> {
    let grid = 20 + body.len() as u32;
    let objects = grid + 4 + 1024 * 8;
    let mut out = b"WB\x03\0".to_vec();
    for offset in [20, grid, objects, objects + 4] {
        out.extend(offset.to_le_bytes())
    }
    out.extend(body);
    out.extend([32, 0, 32, 0]);
    let [base_x, base_z] = plan.block_origin(index, 0);
    for (i, &solid) in blocked.iter().enumerate() {
        let terrain = rows[start + i / 32][first + i % 32].terrain();
        let kind: u16 = match terrain {
            TallGrass => 4,
            Ledge | PathLedge => 0x75,
            WestLedge => 0x73,
            EastLedge => 0x72,
            Water => 0x3d,
            Waterfall => 0x40,
            Snow => 0xe,
            PathTile => 3,
            _ => 0,
        };
        let row = i / 32;
        let level = plan.tile_height(base_x + i % 32, base_z + row);
        if plan.silph_lobby() && index == 0 && matches!(row, 11 | 12) && matches!(i % 32, 4 | 18) {
            // Overlay 21 planes for the two lateral flights, in block coordinates.
            // West: y = -160 - x. East: y = x - 16.
            let (normal, dist) = if i % 32 == 4 { (6u32, 103) } else { (1, 96) };
            out.extend((normal << 2 | dist << 16).to_le_bytes());
        } else if let Some(relief) = &plan.ground {
            let (normal, dist) = relief.plane(base_x + i % 32, base_z + row);
            out.extend((normal << 2 | dist << 16).to_le_bytes());
        } else if level == 0 || terrain == StairsNorth {
            out.extend(walk_plane(terrain, row + level));
        } else {
            // Horizontal planes at 16-unit intervals up to 96 units in overlay 21.
            let distance = [0u32, 14, 35, 463, 102, 406, 101][level];
            out.extend((distance << 16).to_le_bytes());
        }
        let encounter_floor = !solid
            && plan.floor_encounters
            && (matches!(terrain, CaveFloor | CavePlateau | CaveSwitch | Grass | PathTile)
                // Scripted shafts keep the floor's encounter flag. Native
                // fall warps must transfer the player before any encounter.
                || (terrain == CavePit && !plan.warps.iter().any(|warp| {
                    warp.kind == events::Kind::Fall && warp.at == [base_x + i % 32, base_z + row]
                })));
        // Black picks phenomena from the tile kind: a cave floor raises dust
        // and a bridge deck shows the shadow of a flying Pokemon.
        let kind = if encounter_floor && plan.spot_encounters.is_some() && terrain != CavePit {
            10
        } else if !solid && plan.bridge_shadows && matches!(terrain, BridgeTile | BridgeEw) {
            0x20
        } else {
            kind
        };
        out.extend(kind.to_le_bytes());
        // Keep the walking flood fill blocked even when Surf is allowed.
        out.extend(
            if terrain == Water && plan.can_surf(base_x + i % 32, base_z + i / 32) {
                SURF_FLAGS.to_le_bytes()
            } else if terrain == Waterfall {
                [0x13, 0]
            } else if solid {
                [1, 0]
            } else if terrain == Snow {
                [8, 0]
            } else if kind == 4 {
                [36, 0]
            } else if encounter_floor {
                [132, 0] // normal walkable floor plus the native encounter bit
            } else if plan
                .neutral_grass
                .contains(&[base_x + i % 32, base_z + i / 32])
            {
                [0, 0]
            } else {
                [128, 0]
            },
        );
    }
    out.extend([0; 4]);
    Ok(out)
}

#[test]
fn champion_generator_matches_the_plan() -> Result<()> {
    let mut plan: Plan = serde_json::from_str(include_str!("../../../../../maps/plans/champion.json"))?;
    plan.expand_room()?;
    let blocked = plan.validate()?;
    let league = rom_asset!("assets/models/hgss/league/291.nsbmd");
    let hall = rom_asset!("assets/models/hgss/league/295.nsbmd");
    let body = champion::model(league, hall)?;
    let expected = wrap_block(&body, &plan, &plan.rows, &blocked, [0, 0], 0)?;
    assert!(champion::block(league, hall)? == expected);
    Ok(())
}

#[test]
fn compact_blocks_keep_the_fold_of_path_corners() {
    let mut mesh = Mesh::default();
    let path = |x: i32, z: i32| (0..4).contains(&x) && (0..4).contains(&z);
    for z in 0..4 {
        for x in 0..4 {
            mesh.path_border(x, z, ["michi01a", "michi01b"], 0., |dx, dz| path(x + dx, z + dz));
        }
    }
    let faces = &mesh.0["michi01a"];
    let (turned, straight): (Vec<Face>, Vec<Face>) = faces
        .iter()
        .partition(|(_, uv)| uv[0][0] - uv[1][0] + uv[2][0] - uv[3][0] != 0.);
    assert_eq!(turned.len(), 4);
    let strips = |faces: &[Face]| {
        pack_terrain(faces, None).chunks_exact(4).any(|w| w == 3u32.to_le_bytes())
    };
    assert!(strips(&straight));
    for corner in turned {
        assert!(straight.iter().all(|edge| !strips(&[corner, *edge])));
    }
}

#[test]
fn league_arch_leaves_three_tiles_clear_over_land_or_water() {
    let mut plan = Plan::blank();
    plan.rows[5][4] = Cell::Auto(LeagueArch);
    assert!(plan.validate().is_err());
    plan.rows[5][8] = Cell::Auto(LeagueWall);
    for terrain in [PathTile, Water] {
        plan.rows[5][5..8].fill(Cell::Auto(terrain));
        let blocked = plan.validate().unwrap();
        assert!(blocked[5 * 32 + 4] && blocked[5 * 32 + 8]);
        assert!((5..8).all(|x| blocked[5 * 32 + x] == (terrain == Water)));
        let mut mesh = Mesh::default();
        mesh.league_wall(&plan.rows, 4, 5);
        let roof = &mesh.0[LEAGUE_MATERIALS[0]];
        for x in 5..8 {
            assert!(roof.iter().any(|(face, _)| face[0][0] == x as f32
                && face[1][0] == x as f32 + 1.
                && face.iter().all(|p| p[1] > 2.)));
        }
    }
}

#[test]
fn forest_edges_leave_the_northern_approach_and_paths_clear() {
    let mut mesh = Mesh::default();
    mesh.forest_edges();
    let crowns = &mesh.0["ki02dx"];
    assert_eq!(crowns.len(), 16 * 8);
    for (points, _) in crowns {
        let [x, _, z] = points[0];
        let margin = if z <= 0. { 0. } else { 1. };
        assert!(x + 2. <= margin || x >= 32. - margin);
        assert!(x >= -12. && x + 2. <= 44.);
    }
}

#[test]
fn plateau_steps_meet_the_landing_across_a_block_boundary() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 64];
    for row in &mut rows[28..=32] {
        row[29..35].fill(Cell::Auto(PlateauEdge));
    }
    rows[31][31..33].fill(Cell::Auto(Plateau));
    rows[32][31..33].fill(Cell::Auto(StairsNorth));
    for first in [0, 32] {
        let upper = outdoor_geometry(&rows, [first, 0], &Atlas::new(), None, false, None, &|_, _| 0.);
        let lower = outdoor_geometry(&rows, [first, 32], &Atlas::new(), None, false, None, &|_, _| 0.);
        let x = if first == 0 { 31. } else { 0. };
        let steps = &lower.0[STAIR_STONE];
        assert_eq!(steps.len(), 16);
        assert_eq!(steps[0].0[0], [x, 0., 1.]);
        assert_eq!(steps[15].0[3], [x, 1., 0.]);
        assert!(upper.0[PLATEAU_TOP]
            .iter()
            .any(|(face, _)| { face[0] == [x, 1., 32.] && face[1] == [x + 1., 1., 32.] }));
        for pair in steps.windows(2) {
            assert_eq!(pair[0].0[3], pair[1].0[0]);
            assert_eq!(pair[0].0[2], pair[1].0[1]);
        }
    }
    assert_eq!(walk_plane(Grass, 0), [0; 4]);
    for terrain in [Plateau, CavePlateau, CaveLadderUp, CaveLadderDown] {
        assert_eq!(walk_plane(terrain, 31), [0, 0, 14, 0]);
    }
    assert_eq!(walk_plane(StairsNorth, 0), [8, 0, 248, 1]);
    assert_eq!(walk_plane(StairsNorth, 15), [8, 0, 0, 0]);
    assert_eq!(walk_plane(StairsNorth, 24), [8, 0, 68, 0]);
}

#[test]
fn circular_kerbs_cover_every_cut_tile_and_leave_crossings_intact() {
    let road = RingRoad {
        center: [32, 32],
        radii: [19, 20, 24, 25],
        crossing_half_width: 4,
        materials: ["inner", "kerb", "road", "kerb", "outer"].map(String::from),
    };
    let mut atlas = Atlas::new();
    for id in &road.materials {
        atlas.insert(
            id.clone(),
            textures::Surface::new(kenon_core::image::Rgba::new(16, 16)),
        );
    }
    let mut split = 0;
    for x in 0..64 {
        for z in 0..64 {
            let mut mesh = Mesh::default();
            if !mesh.road_tile(&road, x as f32, z as f32, &atlas) {
                continue;
            }
            split += 1;
            assert!(!(28..36).contains(&x) && !(28..36).contains(&z));
            let mut area = 0.;
            for (p, uv) in mesh.0.values().flatten() {
                for i in 0..4 {
                    let a = p[i];
                    let b = p[(i + 1) % 4];
                    area += (b[0] - a[0]) * (a[2] + b[2]) / 2.;
                    assert!((a[0] - x as f32 - uv[i][0] / 16.).abs() < 1e-5);
                    assert!((a[2] - z as f32 - uv[i][1] / 16.).abs() < 1e-5);
                }
            }
            assert!((area - 1.).abs() < 1e-4, "({x},{z}) area={area}");
        }
    }
    assert!(split > 300);
}

#[test]
fn pool_edges_join_the_deck_without_walls_between_water_tiles() {
    let source = include_str!("../../../../../maps/plans/cerulean-gym.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let mut m = Mesh::default();
    let room = plan.room.as_ref().unwrap();
    // Middle of the basin, then a tile below a straight walkway.
    m.pool_tile(&plan.rows, room, 14, 12);
    let water = &m.0["sea_mizu1"];
    assert_eq!(water.len(), 1);
    assert!(water[0].0.iter().all(|v| v[1] == WATER_LEVEL));
    assert!(!m.0.contains_key(btx::POOL));
    m.pool_tile(&plan.rows, room, 6, 11);
    assert_eq!(m.0["sea_mizu1"].len(), 2);
    let faces = &m.0[btx::POOL];
    assert_eq!(faces.len(), 2);
    assert_eq!(faces[0].0.map(|v| v[1]), [WATER_LEVEL, WATER_LEVEL, 0., 0.]);
    m.pool_tile(&plan.rows, room, 6, 10);
    assert_eq!(m.0["sea_mizu1"].len(), 2);
    assert!(m.0[btx::POOL][2].0.iter().all(|v| v[1] == 0.));
    let image = btx::preview(btx::POOL).unwrap();
    assert_eq!((image.width, image.height), (64, 64));
    assert_ne!(image.get(51, 3), image.get(35, 3));
    let mut bad: Plan = serde_json::from_str(source).unwrap();
    bad.room.as_mut().unwrap().pool_ladders.push([14, 12]);
    assert!(bad.expand_room().is_err());
}

#[test]
fn pass_margin_extends_only_the_outer_block() {
    let rows = vec![vec![Cell::Auto(Grass); 32]; 64];
    for (margin, start, expected) in [
        (PassMargin::North, 0, (-6, 32)),
        (PassMargin::North, 32, (0, 32)),
        (PassMargin::South, 0, (0, 32)),
        (PassMargin::South, 32, (0, 38)),
    ] {
        let mesh = outdoor_geometry(&rows, [0, start], &Atlas::new(), None, false, Some(margin), &|_, _| 0.);
        let z = mesh.0["grass01ax"]
            .iter()
            .flat_map(|(points, _)| points.map(|p| p[2] as i32));
        assert_eq!((z.clone().min().unwrap(), z.max().unwrap()), expected);
    }
}

#[test]
fn cliffs_share_the_rim_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[10][31..33].fill(Cell::Auto(Cliff));
    let mut m = Mesh::default();
    m.cliff(&rows, 31, 10);
    m.cliff(&rows, 32, 10);
    let roofs = &m.0[CLIFF_TOP];
    assert_eq!(roofs[0].0[1], roofs[1].0[0]);
    assert_eq!(roofs[0].0[2], roofs[1].0[3]);
    assert_eq!(m.0[CLIFF_FACE].len(), 6);
}

#[test]
fn upper_cliff_meets_the_lower_terrace_at_a_chunk_boundary() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[10][31] = Cell::Auto(Cliff);
    rows[10][32] = Cell::Auto(UpperCliff);
    let mut m = Mesh::default();
    m.cliff(&rows, 31, 10);
    m.cliff(&rows, 32, 10);
    let roofs = &m.0[CLIFF_TOP];
    let wall = m.0[CLIFF_FACE]
        .iter()
        .find(|(p, _)| p[0] == roofs[0].0[2] && p[1] == roofs[0].0[1])
        .unwrap()
        .0;
    assert_eq!(wall[2], roofs[1].0[0]);
    assert_eq!(wall[3], roofs[1].0[3]);
    assert!(wall[2][1] > wall[1][1] + 1.);
}

#[test]
fn cave_rock_keeps_the_bare_floor_it_stands_on() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 5]; 5];
    rows[2][2] = Cell::Auto(CaveRock);
    rows[1][3] = Cell::Texture("km118_080".into());
    assert_eq!(ground_id(&rows, 2, 2, false), None);
    rows[2][1..4].fill(Cell::Texture("km118_080".into()));
    rows[1][2] = Cell::Texture("km118_080".into());
    rows[2][2] = Cell::Auto(CaveRock);
    assert_eq!(ground_id(&rows, 2, 2, false), Some("km118_080"));
}

#[test]
fn compact_vertices_preserve_positions_and_uvs() {
    let mut m = Mesh::default();
    m.floor("grass", 0., 0., 0., 32., 32.);
    m.floor("grass", 0., 0., 0.125, 1.125, 1. / 32.);
    // Two tiles sharing an edge and its UVs, off the 1/16 grid and sloped.
    let row = |x: f32, u: f32| {
        (
            [[x, 0., 1.], [x + 0.9, 0., 1.], [x + 0.9, 1.03, 0.2], [x, 1.03, 0.2]],
            [[u, 16.], [u + 16., 16.], [u + 16., 0.], [u, 0.]],
        )
    };
    m.0.get_mut("grass").unwrap().extend([row(0., 0.), row(0.9, 16.), row(9.3, 0.)]);
    let faces = &m.0["grass"];
    let full = display_list(faces);
    let compact = encode_faces(faces, true, "");
    assert!(compact.len() < full.len() * 3 / 4);
    let decode = |bytes: &[u8]| {
        let mut corners: Vec<_> = nsbmd::decode_list(bytes)
            .into_iter()
            .flatten()
            .map(|v| (v.pos.map(f32::to_bits), v.uv.map(f32::to_bits)))
            .collect();
        corners.sort();
        corners.dedup();
        corners
    };
    assert_eq!(decode(&full), decode(&compact));
    // Strips keep every triangle on the same side.
    let area = |bytes: &[u8]| {
        nsbmd::decode_list(bytes)
            .into_iter()
            .map(|[a, b, c]| {
                let edge = |v: &nsbmd::Vertex, i: usize| v.pos[i] - a.pos[i];
                edge(&b, 2) * edge(&c, 0) - edge(&b, 0) * edge(&c, 2)
            })
            .fold((0., 0.), |(up, down): (f32, f32), v| (up + v.max(0.), down + v.min(0.)))
    };
    let (full, compact) = (area(&full), area(&compact));
    assert!((full.0 - compact.0).abs() < 1e-3 && (full.1 - compact.1).abs() < 1e-3);
}

#[test]
fn round_trip_ground_quad() {
    let mut m = Mesh::default();
    m.floor("grass", 0., 0., 0., 32., 32.);
    let triangles = nsbmd::decode_list(&display_list(&m.0["grass"]));
    assert_eq!(triangles.len(), 2);
    for v in triangles.into_iter().flatten() {
        assert_eq!(v.pos[0].abs(), 4.);
        assert_eq!(v.pos[2].abs(), 4.);
        assert_eq!(v.uv, [(v.pos[0] + 4.) * 64., (v.pos[2] + 4.) * 64.]);
    }
}

#[test]
fn all_path_neighbourhoods() {
    // Clockwise from north. Every quadrant must cover one quarter tile
    // and meet the adjoining path at sand, or grass at an open edge.
    let neighbours = [
        (0, -1),
        (1, -1),
        (1, 0),
        (1, 1),
        (0, 1),
        (-1, 1),
        (-1, 0),
        (-1, -1),
    ];
    for mask in 0u16..256 {
        let path = |x, z| {
            neighbours
                .iter()
                .enumerate()
                .any(|(i, &p)| p == (x, z) && mask & (1 << i) != 0)
        };
        let mut mesh = Mesh::default();
        mesh.path_border(16, 16, ["michi01a", "michi01b"], 0., path);
        let mut area = 0.;
        let mut midpoints = [0; 4];
        for (mat, faces) in mesh.0 {
            for [a, b, c] in nsbmd::decode_list(&display_list(&faces)) {
                let [x, _, z] = a.pos;
                let twice_area = (b.pos[2] - z) * (c.pos[0] - x) - (b.pos[0] - x) * (c.pos[2] - z);
                assert!(twice_area > 0., "reversed triangle for mask {mask}");
                area += twice_area * 8.;
                for vertex in [a, b, c] {
                    let dx = (vertex.pos[0] * 8.) as i32 - 1;
                    let dz = (vertex.pos[2] * 8.) as i32 - 1;
                    let sand = mat == "michi01b" || vertex.uv[1] == 16.;
                    let expected = match (dx, dz) {
                        (0, 0) => true,
                        (0, _) | (_, 0) => {
                            let side = neighbours.iter().position(|&p| p == (dx, dz)).unwrap() / 2;
                            midpoints[side] += 1;
                            path(dx, dz)
                        }
                        _ => path(dx, 0) && path(0, dz) && path(dx, dz),
                    };
                    assert_eq!(sand, expected, "mask {mask} at {dx},{dz}");
                }
            }
        }
        assert_eq!(area, 1.);
        assert_eq!(midpoints, [2; 4]);
    }
}

#[test]
fn pavement_covers_each_inside_corner_once() {
    let slab = textures::Surface::new(kenon_core::image::Rgba::new(16, 16));
    let corners = [(-1, -1), (1, -1), (-1, 1), (1, 1)];
    for mask in 0u8..16 {
        let mut mesh = Mesh::default();
        mesh.pavement(0, 0, "slab", &slab, |x, z| {
            !corners
                .iter()
                .enumerate()
                .any(|(i, &pos)| pos == (x, z) && mask & (1 << i) != 0)
        });
        let mut covered = [[None; 16]; 16];
        for (mat, quads) in &mesh.0 {
            for (points, _) in quads {
                let xs = points.map(|p| (p[0] * 16.) as usize);
                let zs = points.map(|p| (p[2] * 16.) as usize);
                for z in *zs.iter().min().unwrap()..*zs.iter().max().unwrap() {
                    for x in *xs.iter().min().unwrap()..*xs.iter().max().unwrap() {
                        assert!(covered[z][x].replace(mat.as_str()).is_none());
                    }
                }
            }
        }
        for (z, row) in covered.iter().enumerate() {
            for (x, &mat) in row.iter().enumerate() {
                let i = usize::from(x >= 8) + 2 * usize::from(z >= 8);
                let edge = x.min(15 - x) < 3 && z.min(15 - z) < 3 && mask & (1 << i) != 0;
                assert_eq!(mat, Some(if edge { "michi01a" } else { "slab" }));
            }
        }
    }
}

#[test]
fn vermilion_crossroads_join_across_blocks_without_a_curb() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    let mut atlas = Atlas::new();
    for (x, id) in [(31, "hg_ve_ew"), (32, "hg_ve_ns")] {
        rows[10][x] = Cell::Texture(id.into());
        atlas.insert(id.into(), textures::Surface::new(btx::preview(id).unwrap()));
    }
    for (first, id, inner, u) in [(0, "hg_ve_ew", 1, 32.), (32, "hg_ve_ns", 0, 0.)] {
        let mut mesh = Mesh::default();
        mesh.ground_row(&rows, 10, first, &atlas, None);
        let faces = &mesh.0[id];
        assert_eq!(faces.len(), 4); // one slab and three exposed sides
        let (points, uv) = faces[0];
        assert_eq!(points[inner][0], 32.);
        assert_eq!(uv[inner][0], u);
        for (_, uv) in &faces[1..] {
            assert!(uv.iter().all(|p| (32.0..=48.0).contains(&p[1])));
        }
    }
}

#[test]
fn saffron_barriers_keep_openings_above_the_paving() {
    let mut rows = vec![vec![Cell::Auto(PathTile); 32]; 32];
    rows[10][5..9].fill(Cell::Painted {
        terrain: Fence,
        texture: "hg_sa_walk".into(),
    });
    let mut atlas = Atlas::new();
    for id in ["hg_sa_walk", btx::SAFFRON_FENCE] {
        atlas.insert(id.into(), textures::Surface::new(btx::preview(id).unwrap()));
    }
    let mesh = geometry(&rows, [0, 0], &atlas);
    assert_eq!(mesh.0["hg_sa_walk"].len(), 1);
    assert_eq!(mesh.0[btx::SAFFRON_FENCE].len(), 1);
    assert!(atlas[btx::SAFFRON_FENCE].transparent);
    assert!(!atlas["hg_sa_walk"].transparent);
}

#[test]
fn pavement_meets_other_paths_without_a_grass_seam() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[10][30] = Cell::Auto(PathTile);
    rows[10][31..33].fill(Cell::Pavement {
        pavement: "slab".into(),
    });
    let mut atlas = Atlas::new();
    let mut slab = kenon_core::image::Rgba::new(16, 16);
    slab.pixels.fill(255);
    atlas.insert("slab".into(), textures::Surface::new(slab));
    for (first, edges, width) in [(0, 2, 16.), (32, 3, 13.)] {
        let mut mesh = Mesh::default();
        mesh.ground_row(&rows, 10, first, &atlas, None);
        let (points, uv) = mesh.0["slab"][0];
        assert_eq!(uv, [[0., 13.], [width, 13.], [width, 3.], [0., 3.]]);
        assert_eq!(points[0][0], if first == 0 { 31. } else { 32. });
        assert_eq!(
            mesh.0["michi01a"]
                .iter()
                .filter(|(p, _)| p[0][0] >= 31.)
                .filter(|(_, uv)| uv[2][1] == 5.)
                .count(),
            edges
        );
    }
}

#[test]
fn lawn_blends_at_the_perimeter_but_not_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    for row in &mut rows[9..12] {
        row[30..34].fill(Cell::Texture("michi03b".into()));
    }
    for first in [0, 32] {
        let mut mesh = Mesh::default();
        mesh.ground_row(&rows, 10, first, &Atlas::new(), None);
        // Only the two outward-facing quarters of the end tile need a border.
        assert_eq!(mesh.0["michi03a"].len(), 2);
        assert_eq!(mesh.0["michi03b"].len(), 6);
    }
}

#[test]
fn path_replaces_grass_without_overlapping_it() {
    let mut plan = Plan::blank();
    for row in &mut plan.rows[9..12] {
        row[5..27].fill(Cell::Auto(PathTile));
    }
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    assert_eq!(
        mesh.0["michi01b"]
            .iter()
            .filter(|(p, _)| p[1][0] - p[0][0] == 20.)
            .count(),
        1
    );
    let mut coverage = [[0; 64]; 64];
    for (p, _) in mesh.0.values().flatten() {
        let x = p.map(|v| (v[0] * 2.) as usize);
        let z = p.map(|v| (v[2] * 2.) as usize);
        for row in &mut coverage[*z.iter().min().unwrap()..*z.iter().max().unwrap()] {
            for count in &mut row[*x.iter().min().unwrap()..*x.iter().max().unwrap()] {
                *count += 1;
            }
        }
    }
    assert!(coverage.iter().flatten().all(|&count| count == 1));
}

#[test]
fn transparent_water_overlay_keeps_the_wave_surface_and_collision() {
    let mut plan = Plan::blank();
    plan.rows[5][6..9].fill(Cell::Auto(Water));
    plan.rows[5][7] = Cell::Painted {
        terrain: Water,
        texture: "stone".into(),
    };
    let mut atlas = Atlas::new();
    atlas.insert(
        "stone".into(),
        textures::Surface::new(kenon_core::image::Rgba::new(32, 32)),
    );
    assert!(plan.validate().unwrap()[5 * 32 + 7]);
    let mesh = geometry(&plan.rows, [0, 0], &atlas);
    let wave = &mesh.0["sea_mizu1"];
    assert_eq!(wave.len(), 3);
    assert_eq!(wave[0].1[1], wave[1].1[0]);
    assert_eq!(wave[1].1[1], wave[2].1[0]);
    assert_eq!(wave[1].0[0][1], WATER_LEVEL);
    assert!(mesh.0["stone"][0].0[0][1] > WATER_LEVEL);
}

#[test]
fn transparent_reef_preserves_water_level_and_uvs() {
    let mut plan = Plan::blank();
    plan.rows[7][10] = Cell::Painted {
        terrain: Water,
        texture: "reef".into(),
    };
    let mut atlas = Atlas::new();
    atlas.insert(
        "reef".into(),
        textures::Surface::new(kenon_core::image::Rgba::new(16, 16)),
    );
    let mesh = geometry(&plan.rows, [0, 0], &atlas);
    let (pos, uv) = &mesh.0["sea_mizu1"][0];
    assert_eq!(pos[0], [10., WATER_LEVEL, 8.]);
    assert_eq!(uv[0], [160., 128.]);
    assert!(mesh.0["reef"][0].0[0][1] > WATER_LEVEL);
}

#[test]
fn canal_has_connected_banks_and_an_open_exit() {
    let mut plan = Plan::blank();
    for row in &mut plan.rows[23..] {
        row[10..14].fill(Cell::Auto(Water));
    }
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let edges = 4 + 2 * 9;
    assert_eq!(mesh.0["sea_gake01"].len(), edges * 2);
    assert_eq!(mesh.0["sea_gake02"].len(), edges);
    let water = &mesh.0["sea_mizu1"];
    assert_eq!(water.len(), 9);
    for (pos, uv) in water {
        for (p, t) in pos.iter().zip(uv) {
            assert_eq!(p[1], WATER_LEVEL);
            assert_eq!(*t, [p[0] * 16., p[2] * 16.]);
        }
    }
    let mut ends = Vec::new();
    for (p, _) in &mesh.0["sea_gake02"] {
        ends.extend([p[0], p[1]]);
    }
    // Only the two points on the south boundary have no adjoining bank.
    for p in &ends {
        assert_eq!(
            ends.iter().filter(|q| *q == p).count(),
            if p[2] == 32. { 1 } else { 2 }
        );
    }
}

#[test]
fn projecting_land_joins_at_the_waterline() {
    let mut plan = Plan::blank();
    plan.rows[10][10..12].clone_from_slice(&tile::legacy(".~").unwrap());
    plan.rows[11][10..12].clone_from_slice(&tile::legacy("~~").unwrap());
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let corner = [11.3125, WATER_LEVEL, 11.3125];
    assert_eq!(
        mesh.0["sea_gake02"]
            .iter()
            .filter(|(p, _)| p.contains(&corner))
            .count(),
        2
    );
}

#[test]
fn ledge_is_opaque_and_closed_after_gx_encoding() {
    for width in [1., 10.] {
        let mut mesh = Mesh::default();
        mesh.ledge(2., 4., width, [true, true]);
        let mut edges = BTreeMap::new();
        for (mat, faces) in mesh.0 {
            for tri in nsbmd::decode_list(&display_list(&faces)) {
                if mat == "sea_gake01" {
                    assert!(tri.iter().all(|v| v.uv[1] >= 3. && v.uv[1] <= 16.));
                }
                let [a, b, c] = tri.map(|v| v.pos);
                assert!((b[2] - a[2]) * (c[0] - a[0]) > (b[0] - a[0]) * (c[2] - a[2]));
                let points = tri.map(|v| v.pos.map(|x| (x * 4096.).round() as i32));
                for i in 0..3 {
                    let mut edge = [points[i], points[(i + 1) % 3]];
                    edge.sort();
                    *edges.entry(edge).or_insert(0) += 1;
                }
            }
        }
        // Only the perimeter sitting on the floor can have an unpaired edge.
        for ([a, b], count) in edges {
            assert_eq!(count, if a[1] == 0 && b[1] == 0 { 1 } else { 2 });
        }
    }
}

#[test]
fn ledge_continues_across_a_path() {
    let mut plan = Plan::blank();
    plan.rows[5][3..8].clone_from_slice(&tile::legacy("vvVVv").unwrap());
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    assert_eq!(mesh.0["sea_gake01"].len(), 5);
}

#[test]
fn ledge_bends_meet_both_slopes_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 64];
    rows[31][30] = Cell::Auto(WestLedge);
    rows[31][33] = Cell::Auto(EastLedge);
    rows[32][30..34].fill(Cell::Auto(Ledge));
    let blocks = [[0, 0], [32, 0], [0, 32], [32, 32]].map(|at| {
        let mut mesh = geometry(&rows, at, &Atlas::new());
        for (points, _) in mesh.0.values_mut().flatten() {
            for p in points {
                p[0] += at[0] as f32;
                p[2] += at[1] as f32;
            }
        }
        mesh
    });
    for (mat, depth, _, _) in LEDGE_SLOPES {
        let faces: Vec<_> = blocks.iter().flat_map(|m| &m.0[mat]).collect();
        for (d, h) in [(0., LEDGE_HEIGHT), (depth, 0.)] {
            for p in [
                [30.5 - d, h, 32.],
                [31., h, 32.5 + d],
                [33., h, 32.5 + d],
                [33.5 + d, h, 32.],
            ] {
                assert_eq!(
                    faces.iter().filter(|(pts, _)| pts.contains(&p)).count(),
                    2,
                    "{mat} {p:?}"
                );
            }
        }
    }
}

#[test]
fn fence_turns_at_both_corners_without_gaps() {
    let mut plan = Plan::blank();
    for row in &mut plan.rows[5..=7] {
        row[3] = Cell::Auto(Fence);
    }
    for z in [5, 7] {
        plan.rows[z][4] = Cell::Auto(Fence);
    }
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let rails: Vec<_> = mesh.0["saku01a"]
        .chunks_exact(2)
        .map(|pair| (pair[0].0[0], pair[0].0[1]))
        .collect();
    assert_eq!(
        rails,
        [
            ([3.5, 0., 5.5], [5., 0., 5.5]),
            ([3.5, 0., 5.5], [3.5, 0., 6.]),
            ([3.5, 0., 6.], [3.5, 0., 7.]),
            ([3.5, 0., 7.5], [5., 0., 7.5]),
            ([3.5, 0., 7.], [3.5, 0., 7.5]),
        ]
    );
}

#[test]
fn fence_cap_meets_the_crossbar_below_the_pickets() {
    let mut mesh = Mesh::default();
    mesh.fence([9., 18.5], [12., 18.5]);
    let faces = &mesh.0["saku01a"];
    let (posts, _) = faces[0];
    let (cap, uv) = faces[1];
    let rail_y = posts[0][1] + (posts[3][1] - posts[0][1]) * 11. / 16.;
    assert!(cap.iter().all(|p| p[1] == rail_y));
    assert!(cap[3][2] < posts[0][2] && posts[0][2] < cap[0][2]);
    assert_eq!((uv[0][0], uv[3][0]), (27., 29.));
}

#[test]
fn cave_switches_use_one_castelia_button_per_tile_and_leave_pits_open() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[8][9..11].fill(Cell::Auto(CaveSwitch));
    rows[8][11] = Cell::Auto(CavePit);
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    let buttons = &mesh.0[CAVE_SWITCH];
    assert_eq!(buttons.len(), 2);
    for (i, (points, uv)) in buttons.iter().enumerate() {
        assert_eq!(points[3], [9. + i as f32, 0.03125, 8.]);
        assert_eq!(*uv, [[0., 16.], [16., 16.], [16., 0.], [0., 0.]]);
    }
    assert_eq!(mesh.0[BACKDROP].len(), 9);
    assert_eq!(mesh.0[PIT_WALL].len(), 9);
    assert!(!mesh.0.contains_key(STAIR_STONE));
}

#[test]
fn pit_rims_follow_cave_materials_without_changing_the_opening() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[8][11] = Cell::Auto(CavePit);
    let mut stone = geometry(&rows, [0, 0], &Atlas::new());
    stone.cave_palette(CavePalette::Slate);
    let ice = outdoor_geometry(&rows, [0, 0], &Atlas::new(), None, true, None, &|_, _| 0.);
    assert_eq!(stone.0[PIT_WALL], ice.0[PIT_WALL]);
    assert_eq!(stone.0[BACKDROP], ice.0[BACKDROP]);
    let rim = &stone.0[CavePalette::Slate.materials()[2]];
    assert_eq!(rim.len(), 9);
    assert!(rim.iter().map(|f| f.0).eq(ice.0[btx::ICE].iter().map(|f| f.0)));
}

#[test]
fn cave_palettes_keep_geometry_and_water() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[2][4] = Cell::Auto(CaveWall);
    rows[7][9] = Cell::Auto(Water);
    let stone = geometry(&rows, [0, 0], &Atlas::new());
    for palette in [CavePalette::Slate, CavePalette::DarkSlate, CavePalette::Crystal, CavePalette::Volcanic] {
        let mut mesh = geometry(&rows, [0, 0], &Atlas::new());
        mesh.cave_palette(palette);
        for (src, dst) in [CAVE_FLOOR, ROCK, ROCK_FACE].into_iter().zip(palette.materials()) {
            assert!(stone.0[src].iter().map(|f| f.0).eq(mesh.0[dst].iter().map(|f| f.0)));
        }
        assert_eq!(stone.0["sea_mizu1"], mesh.0["sea_mizu1"]);
    }
}

#[test]
fn ice_cave_keeps_the_water_and_walk_plane() -> Result<()> {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[2][4] = Cell::Auto(CaveWall);
    rows[6][8] = Cell::Auto(CaveRock);
    rows[7][9] = Cell::Auto(Water);
    let stone = geometry(&rows, [0, 0], &Atlas::new());
    let ice = outdoor_geometry(&rows, [0, 0], &Atlas::new(), None, true, None, &|_, _| 0.);
    assert_eq!(stone.0[CAVE_FLOOR], ice.0[btx::FROST]);
    assert_eq!(stone.0["sea_mizu1"], ice.0["sea_mizu1"]);
    assert!(!ice.0.contains_key(ROCK_FACE));
    assert!(!stone.0.contains_key(btx::ICE));
    for id in [btx::ICE, btx::FROST] {
        assert!(!textures::Surface::new(btx::preview(id)?).transparent);
        assert_eq!(encode_faces(&ice.0[id], true, id)[0], 0x20);
    }
    assert!(ice.0[btx::ICE].iter().any(|(face, _)| {
        face.iter()
            .any(|&[x, y, z]| (8.0..9.0).contains(&x) && (6.0..7.0).contains(&z) && y > 1.)
    }));
    Ok(())
}

#[test]
#[ignore = "requires locally extracted Black/White game data"]
fn seafoam_floor_repeats_on_both_axes() -> Result<()> {
    let path = env::var_os("DATA")
        .map(PathBuf::from)
        .or_else(data_root::eidos_default)
        .unwrap();
    let b = Bridge::new(source::open(&path).1.unwrap());
    let mut atlas = textures::load(&b)?;
    let plans = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
    for suffix in ["", "-b1f", "-b2f", "-b3f", "-b4f"] {
        let file = plans.join(format!("seafoam-islands{suffix}.json"));
        let plan: Plan = serde_json::from_slice(&fs::read(file)?)?;
        for id in plan.textures() {
            if btx::is_generated(id) {
                atlas.insert(id.to_string(), textures::Surface::new(btx::preview(id)?));
            } else if let Some(img) = maprender::imported_ground(&b, id) {
                atlas.insert(id.to_string(), textures::Surface::new(img));
            }
        }
        let bytes = block(&b, &plan.rows, &plan.validate()?, [0, 0], 0, &atlas, &plan)?;
        let model = nsbmd::parse(&bytes[20..]).unwrap();
        let floor = model
            .materials
            .iter()
            .find(|m| m.texture.as_deref() == Some(btx::FROST))
            .unwrap();
        assert_eq!(floor.repeat, [true, true], "zone {}", plan.zone);
        assert_eq!(floor.flip, [false, false]);
    }
    Ok(())
}

#[test]
fn beach_edges_follow_grass_across_blocks_but_stop_at_cliffs() {
    let mut rows = vec![vec![Cell::Auto(Cliff); 64]; 32];
    rows[8][31] = Cell::Texture(btx::CAVE_SAND.into());
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 8, 0, &Atlas::new(), None);
    // The sand runs under the neighbouring cliff, without a grass fringe.
    assert_eq!(mesh.0[btx::CAVE_SAND].len(), 2);
    assert!(!mesh.0.contains_key("michi01a"));
    rows[8][32] = Cell::Auto(TallGrass);
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 8, 0, &Atlas::new(), None);
    assert_eq!(mesh.0["michi01a"].len(), 2);
    assert_eq!(mesh.0[btx::CAVE_SAND].len(), 3);
}

#[test]
fn cave_sand_blends_across_block_boundaries() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 64]; 32];
    rows[8][31] = Cell::Texture(btx::CAVE_SAND.into());
    let left = geometry(&rows, [0, 0], &Atlas::new());
    let right = geometry(&rows, [32, 0], &Atlas::new());
    let seam = |mesh: &Mesh, local_x: f32| {
        let mut points = Vec::new();
        for (face, uv) in &mesh.0[btx::CAVE_SAND] {
            for (p, t) in face.iter().zip(uv) {
                if p[0] == local_x {
                    points.push((p[2] * 2.0, *t));
                }
            }
        }
        points
    };
    assert!(!seam(&left, 32.).is_empty());
    assert_eq!(seam(&left, 32.), seam(&right, 0.));
}

#[test]
fn distant_ground_repeats_without_saturating_uvs() {
    let rows = vec![vec![Cell::Auto(Grass); 160]; 160];
    let near = geometry(&rows, [0, 0], &Atlas::new());
    let far = geometry(&rows, [128, 128], &Atlas::new());
    assert_eq!(near.0, far.0);
}

#[test]
fn cave_has_a_solid_footprint_and_a_south_opening() {
    let mut plan = Plan::blank();
    plan.rows[5][6] = Cell::Auto(Cave);
    let blocked = plan.validate().unwrap();
    for row in 5..11 {
        assert!(blocked[row * 32 + 6..row * 32 + 14].iter().all(|&b| b));
    }
    assert!(!blocked[11 * 32 + 10]);
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    assert!(mesh.0[BACKDROP]
        .iter()
        .all(|(face, _)| face.iter().all(|p| p[1] > 0.)));
    let horizontal = |height| {
        mesh.0["gake_futa"]
            .iter()
            .any(|(face, _)| face.iter().all(|p| p[1] == height))
    };
    assert!(horizontal(1.875) && horizontal(3.125));
    assert!(mesh.0[BACKDROP]
        .iter()
        .any(|(face, _)| face.iter().all(|p| p[2] < 11.)));
}

#[test]
fn shrub_fits_one_cell_at_block_edge() {
    let mut plan = Plan::blank();
    plan.rows[31][30] = Cell::Auto(Grass);
    plan.rows[30][31] = Cell::Auto(Grass);
    plan.rows[31][31] = Cell::Auto(Shrub);
    let collision = plan.validate().unwrap();
    assert!(collision[1023] && !collision[1022] && !collision[991]);
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    for (points, _) in &mesh.0["ki02ax"] {
        for &[x, y, z] in points {
            assert!((31.0..=32.0).contains(&x) && (31.0..=32.0).contains(&z));
            assert!(y <= 1.1);
        }
    }
}

#[test]
fn hedge_turns_across_the_route_boundary_without_a_gap() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    for (x, z) in [(31, 12), (32, 12), (32, 13)] {
        rows[z][x] = Cell::Auto(Hedge);
    }
    let mut m = Mesh::default();
    m.hedge(&rows, 31, 12);
    m.hedge(&rows, 32, 12);
    m.hedge(&rows, 32, 13);
    let roofs = &m.0["ki02bx"];
    assert_eq!(roofs[0].0[1], roofs[1].0[0]);
    assert_eq!(roofs[0].0[2], roofs[1].0[3]);
    assert_eq!(roofs[1].0[0], roofs[2].0[3]);
    assert_eq!(roofs[1].0[1], roofs[2].0[2]);
    assert_eq!(m.0["mori01a"].len(), 8 * 2);
}

#[test]
fn flower_hedge_runs_on_and_closes_its_ends() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[12][31] = Cell::Auto(FlowerHedge);
    rows[12][32] = Cell::Auto(FlowerHedge);
    let mut m = Mesh::default();
    m.flower_hedge(&rows, 31, 12);
    m.flower_hedge(&rows, 32, 12);
    let faces = &m.0["plant01"];
    // Two tops, two sides each and one end each.
    assert_eq!(faces.len(), 2 * 4);
    assert_eq!(faces[0].0[1], faces[4].0[0]);
    // The front sides meet at the block boundary.
    assert_eq!(faces[1].0[1], faces[5].0[0]);
    assert_eq!(faces[1].0[1][0], 32.);
}

#[test]
fn cottage_pipe_spans_the_machines_without_blocking_the_floor() {
    let source = include_str!("../../../../../maps/plans/route-25-house.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let before = plan.validate().unwrap();
    let pipe = plan.room.as_ref().unwrap().pipes[0];
    let mut m = Mesh::default();
    m.pipe(pipe);
    let faces = &m.0[btx::PIPE];
    assert!(faces
        .iter()
        .all(|(points, _)| points.iter().all(|p| p[1] > 1.8)));
    for machine in plan.props.iter().filter(|p| p.model == 32936) {
        assert!(faces
            .iter()
            .any(|(points, _)| points.iter().any(|p| p[0] == machine.at[0])));
    }
    plan.rows.clear();
    plan.room.as_mut().unwrap().pipes.clear();
    plan.expand_room().unwrap();
    assert_eq!(before, plan.validate().unwrap());
    for bad in [[5, 7, 5], [12, 5, 5], [5, 17, 5], [5, 12, 12]] {
        plan.rows.clear();
        plan.room.as_mut().unwrap().pipes = vec![bad];
        assert!(plan.expand_room().is_err());
    }
}

#[test]
fn east_west_bridge_rotates_and_repeats_across_chunk_seams() {
    let mut rows = vec![vec![Cell::Auto(Water); 64]; 64];
    for row in &mut rows[31..33] {
        row[25..39].fill(Cell::Auto(BridgeEw));
    }
    for first in [0, 32] {
        for start in [0, 32] {
            let mesh = geometry(&rows, [first, start], &Atlas::new());
            let wood = &mesh.0["hashi01a"];
            assert_eq!(wood.len(), 7);
            for ([a, b, c, _], uv) in wood {
                assert_eq!(b[2] - a[2], 1.);
                assert_eq!(c[0] - b[0], 1.);
                assert_eq!(uv[0][0], if start == 0 { 11. } else { 27. });
                assert_eq!((uv[0][0] - uv[1][0]).abs(), 16.);
                assert_eq!(uv[1][1] - uv[2][1], 16.);
            }
        }
    }
}

#[test]
fn bridge_deck_meets_both_rails_and_turns_at_the_bank() {
    let mut plan = Plan::blank();
    plan.rows[5][6] = Cell::Auto(Water);
    plan.rows[5][7] = Cell::Auto(Fence);
    for row in &mut plan.rows[6..10] {
        row[7] = Cell::Auto(Fence);
        row[8..11].fill(Cell::Auto(BridgeTile));
        row[11] = Cell::Auto(Fence);
    }
    let blocked = plan.validate().unwrap();
    assert_eq!(
        &blocked[6 * 32 + 7..6 * 32 + 12],
        &[true, false, false, false, true]
    );
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let wood = &mesh.0["hashi01a"];
    for x in [7.5, 11.5] {
        for z in [6., 10.] {
            assert!(wood.iter().any(|(face, _)| face.contains(&[x, 0.03125, z])));
            assert!(wood
                .iter()
                .any(|(face, _)| face.contains(&[x - 0.09375, 11. / 16., z])));
        }
    }
    let bank = &mesh.0["saku01a"];
    assert_eq!(bank[0].0[0], [7., 0., 5.5]);
    assert_eq!(bank[0].0[1], bank[2].0[0]);
    assert_eq!(bank[2].0[1], [7.5, 0., 6.]);
}

#[test]
fn fence_corners_and_junctions_match_on_both_sides_of_a_block_seam() {
    // At the cottage the corner is the last column of the western block.
    // Mirror it and also exercise a rail that continues through a junction.
    for corner in [31, 32] {
        for branch in [false, true] {
            let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
            rows[26][corner] = Cell::Auto(Fence);
            rows[27][31] = Cell::Auto(Fence);
            rows[27][32] = Cell::Auto(Fence);
            if branch {
                rows[27][if corner == 31 { 30 } else { 33 }] = Cell::Auto(Fence);
            }
            let mut spans = Vec::new();
            for first in [0, 32] {
                let mesh = geometry(&rows, [first, 0], &Atlas::new());
                for pair in mesh.0["saku01a"].chunks_exact(2) {
                    let [a, b, _, _] = pair[0].0;
                    if a[2] == b[2] {
                        assert_eq!(a[2], 27.5);
                        spans.push((a[0] + first as f32, b[0] + first as f32));
                    } else if a[2] == 27. {
                        assert_eq!(b[2], 27.5);
                    }
                }
            }
            let expected = match (corner, branch) {
                (31, false) => [(31.5, 32.), (32., 33.)],
                (32, false) => [(31., 32.), (32., 32.5)],
                (31, true) => [(30., 32.), (32., 33.)],
                _ => [(31., 32.), (32., 34.)],
            };
            assert_eq!(spans, expected);
        }
    }
}

#[test]
fn spiral_preserves_landings_and_collisions() {
    let source = include_str!("../../../../../maps/plans/lavender-tower-2.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let blocked = plan.validate().unwrap();
    let events = events::encode(&plan, [0, 0]).unwrap();
    assert_eq!(plan.placed_props().count(), 1);
    let stair = plan.props.iter().find(|p| p.model == 32771).unwrap();
    let mut flight = Mesh::default();
    let steps = flight.spiral(Some(stair));
    let faces = &flight.0[btx::GRAVES];
    // Eidos cuts away a whole tread, including its handrail and posts.
    assert_eq!(steps, 72);
    assert_eq!(faces.len(), steps * 7);
    for i in 0..64 {
        let tread = &faces[i / 2 * 14 + (i % 2) * 8].0;
        assert!(tread.iter().all(|v| v[1] == (i+1) as f32 * 10. / 64.));
    }
    let area = plan.spiral_area(0, 0).unwrap();
    assert_eq!(&area[8..12], b"SPRL");
    for (word, tile) in area[12..].chunks_exact(4).zip([6, 13, 22, 13]) {
        assert_eq!(word, ((tile * 16 + 8) * 4096i32).to_le_bytes());
    }
    plan.room.as_mut().unwrap().spiral_stairs = false;
    assert_eq!(plan.placed_props().count(), 2);
    assert_eq!(plan.validate().unwrap(), blocked);
    assert_eq!(events::encode(&plan, [0, 0]).unwrap(), events);
}

#[test]
fn graves_have_distinct_finishes_and_block_one_tile() {
    let source = include_str!("../../../../../maps/plans/route-2-house.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    let grave = || super::Grave {
        at: [3, 6],
        gold: true,
    };
    plan.room.as_mut().unwrap().graves.push(grave());
    plan.expand_room().unwrap();
    let blocked = plan.validate().unwrap();
    assert!(blocked[6 * 32 + 3]);
    assert!(!blocked[6 * 32 + 4]);
    let mut m = Mesh::default();
    m.grave([3, 6], false);
    m.grave([4, 6], true);
    let faces = &m.0[btx::GRAVES];
    assert_eq!(faces.len(), 10);
    assert_ne!(faces[0].1, faces[5].1);
    btx::preview(btx::GRAVES).unwrap();
    let mut bad: Plan = serde_json::from_str(source).unwrap();
    bad.room.as_mut().unwrap().graves = vec![grave(), grave()];
    assert!(bad.expand_room().is_err());
}

#[test]
fn stepped_wall_panels_face_the_longer_column() {
    let mut m = Mesh::default();
    m.wall_step("wall", 2., 8, 6);
    m.wall_step("wall", 3., 6, 8);
    m.wall_step("wall", 4., 8, 8);
    let faces = &m.0["wall"];
    assert_eq!(faces.len(), 4);
    for i in 0..2 {
        assert_eq!(faces[i].0[0][2], faces[i + 2].0[1][2]);
        assert_eq!(faces[i].0[1][2], (6 + i) as f32 - WALL_INSET);
    }
}

#[test]
fn gate_has_two_entries_on_each_side() {
    let mut m = Mesh::default();
    m.double_gate(11., 2.);
    let awnings: Vec<_> = m.0[GATE_MATERIALS[0]]
        .iter()
        .filter(|(p, _)| p[0][1] == 2.5)
        .collect();
    assert_eq!(awnings.len(), 4);
    for (p, _) in awnings {
        assert!((p[1][2] - p[0][2]) * (p[2][0] - p[0][0]) > 0.);
    }
    let faces = &m.0[GATE_MATERIALS[3]];
    for x in [11., 17.] {
        let mut spans: Vec<_> = faces
            .iter()
            .filter(|(p, _)| p.iter().all(|q| q[0] == x))
            .map(|(p, _)| (p[0][2].min(p[1][2]), p[0][2].max(p[1][2])))
            .collect();
        spans.sort_by(|a, b| a.0.total_cmp(&b.0));
        assert_eq!(spans, [(3., 6.), (10., 13.)]);
    }
}

#[test]
fn bedroom_rug_keeps_the_checks_between_two_borders() {
    let mut m = Mesh::default();
    m.bordered_rug("hg_i_rugpur", [5, 5, 6, 4], true);
    let strips = &m.0["hg_i_rugpur"];
    assert_eq!(strips.len(), 6);
    for (col, (p, uv)) in strips.iter().enumerate() {
        assert_eq!(p[0][0], 5. + col as f32);
        assert_eq!(p[1][0], 6. + col as f32);
        assert_eq!(uv[0][0], [0., 8., 8., 8., 8., 24.][col]);
        assert_eq!(uv[1][0] - uv[0][0], 16.);
    }
}

#[test]
fn runner_keeps_bands_only_at_the_ends() {
    let mut m = Mesh::default();
    m.bordered_rug("hg_i_rugred", [6, 4, 3, 6], true);
    let strips = &m.0["hg_i_rugred"];
    assert_eq!(strips.len(), 6);
    for (row, (p, uv)) in strips.iter().enumerate() {
        assert_eq!(p[3][2], 4. + row as f32);
        assert_eq!(p[0][2], 5. + row as f32);
        assert_eq!(uv[3][1], if row == 0 { 0. } else { 16. });
        assert_eq!(uv[0][1], [16., 32., 32., 32., 32., 0.][row]);
    }
}

#[test]
fn long_rugs_repeat_only_the_center_at_native_scale() {
    let mut m = Mesh::default();
    for (id, w, h) in [("hg_i_rugred", 19, 2), ("hg_i_rugpur", 3, 12)] {
        m.bordered_rug(id, [0, 0, w, h], false);
        let mut area = 0.;
        for (p, uv) in &m.0[id] {
            let width = p[1][0] - p[0][0];
            let height = p[0][2] - p[3][2];
            area += width * height;
            assert_eq!(uv[1][0] - uv[0][0], width * 16.);
            assert_eq!((uv[0][1] - uv[3][1]).abs(), height * 16.);
            assert!(uv.iter().flatten().all(|v| (0.0..=64.0).contains(v)));
        }
        assert_eq!(area, (w * h) as f32);
    }
}

#[test]
fn carpet_repeats_at_sixteen_texels_per_tile() {
    let mut m = Mesh::default();
    m.tiled_carpet("rug", [5, 5, 6, 4], [32, 32]);
    assert_eq!(m.0["rug"].len(), 6);
    for (p, uv) in &m.0["rug"] {
        assert_eq!(uv[1], [32., 32.]);
        assert_eq!(p[1][0] - p[0][0], 2.);
        assert_eq!(p[0][2] - p[3][2], 2.);
    }
}

#[test]
fn rocks_turn_by_tile_and_stay_on_it() {
    // Faces of one tile, from its corner and without the variation in height.
    let shape = |mesh: &Mesh, material: &str, x: usize, z: usize| -> Vec<[i32; 2]> {
        let on = |p: &Point| (0. ..=1.).contains(&(p[0] - x as f32)) && (0. ..=1.).contains(&(p[2] - z as f32));
        mesh.0[material].iter().map(|(points, _)| points).filter(|p| p.iter().all(on))
            .flatten()
            .map(|p| [p[0] - x as f32, p[2] - z as f32].map(|v| (v * 512.).round() as i32))
            .collect()
    };
    let heading = |x: usize, z: usize| details::heading(874, x, z);
    for (terrain, ground, ice, material, faces) in [
        (CaveRock, CaveFloor, false, ROCK_FACE, 4),
        (CaveRock, CaveFloor, true, btx::ICE, 18),
        (SeaRock, Water, false, SEA_ROCK, 11),
    ] {
        let mut rows = vec![vec![Cell::Auto(ground); 64]; 32];
        for row in &mut rows[4..8] {
            row[36..44].fill(Cell::Auto(terrain));
        }
        let build = |rows: &[Row], first| {
            outdoor_geometry(rows, [first, 0], &Atlas::new(), None, ice, None, &heading)
        };
        let mesh = build(&rows, 32);
        // Side by side rocks touch at most: each one keeps every face on its tile.
        assert_eq!(mesh.0[material].len(), 32 * faces);
        for z in 4..8 {
            for x in 4..12 {
                let rock = shape(&mesh, material, x, z);
                assert_eq!(rock.len(), faces * 4, "{material} at {x}, {z}");
                assert_ne!(rock, shape(&mesh, material, x + 1, z));
                assert_ne!(rock, shape(&mesh, material, x, z + 1));
            }
        }
        // The same tile of the same zone gives the same rock, wherever the
        // zone lies in its matrix.
        let moved: Vec<Row> = rows.iter().map(|row| row[32..].to_vec()).collect();
        let again = build(&moved, 0);
        for z in 4..8 {
            for x in 4..12 {
                let (a, b) = (shape(&mesh, material, x, z), shape(&again, material, x, z));
                // Positions far into the matrix round differently.
                assert!(a.iter().flatten().zip(b.iter().flatten()).all(|(a, b)| a.abs_diff(*b) <= 1));
            }
        }
    }
}

#[test]
fn a_rock_in_a_meadow_shows_grass_around_its_foot() {
    let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
    rows[8][8] = Cell::Auto(CaveRock);
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    assert!(!mesh.0.contains_key(CAVE_FLOOR));
    assert!(turf(&rows, 8, 8, true));
}

#[test]
fn sea_rocks_rise_from_the_water_without_banks() {
    let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
    rows[4][3] = Cell::Auto(SeaRock);
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    assert_eq!(mesh.0.len(), 2);
    assert_eq!(mesh.0["sea_mizu1"].len(), 32);
    let rock = &mesh.0[SEA_ROCK];
    assert_eq!(rock.len(), 11);
    for (points, _) in &rock[..8] {
        assert_eq!(points[0][1], WATER_LEVEL);
        assert!(points[2][1] > 0.);
    }
}

#[test]
fn rounded_ground_keeps_the_four_outer_vertices_grassy() {
    let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
    for row in &mut rows[4..7] {
        row[3..6].fill(Cell::Rounded {
            rounded: "soil".into(),
        });
    }
    let mut atlas = Atlas::new();
    atlas.insert(
        "soil".into(),
        textures::Surface::new(kenon_core::image::Rgba::new(16, 16)),
    );
    let mesh = geometry(&rows, [0, 0], &atlas);
    let soil = &mesh.0["soil"];
    assert_eq!(soil.len(), 4 * 4 + 5);
    for (points, _) in soil {
        for [x, _, z] in points {
            assert!(!([3., 6.].contains(x) && [4., 7.].contains(z)));
        }
    }
}

#[test]
fn three_row_pier_keeps_nails_on_the_edges() {
    let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
    for row in &mut rows[2..5] {
        row[5] = Cell::Auto(BridgeEw);
    }
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    let boards = &mesh.0["hashi01a"];
    assert_eq!(boards.len(), 3);
    assert_eq!(boards[1].1[0][0], 16.);
    assert_eq!(boards[1].1[1][0], 32.);
}

#[test]
fn deckhouse_has_no_internal_walls_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[9][31..33].fill(Cell::Auto(Deckhouse));
    for x in [0, 32] {
        let mesh = geometry(&rows, [x, 0], &Atlas::new());
        assert_eq!(mesh.0[CABIN_WALL].len(), 3);
        assert_eq!(mesh.0[CABIN_ROOF].len(), 1);
    }
}

#[test]
fn bow_joins_both_halves_of_the_hull_at_a_block_seam() {
    for slope in [BowNorth, BowSouth] {
        let mut rows = vec![vec![Cell::Auto(Water); 64]; 32];
        rows[9][31..33].fill(Cell::Auto(slope));
        for (x, corner) in [(0, 1), (32, 0)] {
            let mesh = geometry(&rows, [x, 0], &Atlas::new());
            assert_eq!(
                mesh.0[DECK_PLANKS][1].0[corner],
                [32. - x as f32, WATER_LEVEL, 9.5]
            );
            assert_eq!(mesh.0["saku01a"][0].0[corner], [32. - x as f32, 0., 9.5]);
        }
    }
}

#[test]
fn room_at_eastern_edge_masks_the_sky_behind_the_stairs() {
    let mut mesh = Mesh::default();
    mesh.room_backdrop([3, 3, 29, 18], 0);
    mesh.room_backdrop([2, 3, 12, 7], 0);
    mesh.room_backdrop([5, 5, 19, 16], 0);
    assert_eq!(mesh.0[BACKDROP][0].0[1][0], 47.);
    assert_eq!(mesh.0[BACKDROP][2].0[1][0], 47.);
    assert_eq!(mesh.0[BACKDROP][1].0[1][0], 36.);
}

#[test]
fn imported_floor_tiles_keep_texel_density_on_partial_cells() {
    let mut m = Mesh::default();
    let info = textures::Surface::new(kenon_core::image::Rgba::new(32, 16));
    for (x, w, h) in [
        (0., 1., 1.),
        (1., 1., 1.),
        (2., 0.375, 1.),
        (3., 1., WALL_INSET),
    ] {
        m.surface_tile("sand", &info, [x, 0., 0.], w, h);
    }
    for (points, uv) in &m.0["sand"] {
        assert_eq!(uv[3], [0., 0.]);
        assert_eq!(
            uv[1],
            [(points[1][0] - points[0][0]) * 32., points[0][2] * 16.]
        );
    }
}

#[test]
fn long_decks_repeat_boards_on_both_sides_of_a_block_boundary() {
    let mut rows = vec![vec![Cell::Auto(Water); 64]; 32];
    rows[5][25..39].fill(Cell::Auto(BridgeTile));
    for first in [0, 32] {
        let m = geometry(&rows, [first, 0], &Atlas::new());
        let mut width = 0.;
        for (face, uv) in &m.0["hashi01a"] {
            let span = face[1][0] - face[0][0];
            assert!(span > 0. && span <= 2.);
            assert_eq!((uv[1][0] - uv[0][0]).abs(), 16. * span);
            for (p, t) in face.iter().zip(uv) {
                if p[0] + first as f32 == 32. {
                    assert_eq!(t[0], 27.);
                }
            }
            width += span;
        }
        assert_eq!(width, 7.);
    }
}

#[test]
fn sand_runs_under_rocks_and_fades_into_grass_only() {
    let sand = || Cell::Texture(btx::CAVE_SAND.into());
    let mut rows = vec![vec![sand(); 32]; 32];
    for row in &mut rows {
        row[20..].fill(Cell::Auto(Grass));
    }
    rows[10][10] = Cell::Auto(CaveRock);
    rows[10][14] = Cell::Auto(Cliff);
    rows[10][25] = Cell::Auto(Cliff);
    assert_eq!(ground_id(&rows, 10, 10, true), Some(btx::CAVE_SAND));
    assert_eq!(ground_id(&rows, 14, 10, true), Some(btx::CAVE_SAND));
    assert_eq!(ground_id(&rows, 25, 10, true), None);
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 10, 0, &Atlas::new(), None);
    // Only the two quarters facing the grass use the seasonal fringe.
    assert_eq!(mesh.0["michi01a"].len(), 2);
    assert!(!mesh.0.contains_key(CAVE_FLOOR));
}

#[test]
fn beaches_slope_into_the_water_without_a_stone_rim() {
    for (land, sandy) in [
        (Cell::Texture(btx::CAVE_SAND.into()), true),
        (Cell::Auto(Grass), false),
    ] {
        let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
        rows[8].fill(land);
        let mut mesh = Mesh::default();
        mesh.banks(&rows, 4, 9, true);
        assert_eq!(mesh.0.contains_key(btx::CAVE_SAND), sandy);
        assert_eq!(mesh.0.contains_key("sea_gake01"), !sandy);
        assert_eq!(mesh.0["sea_gake02"].len(), 1);
    }
}

#[test]
fn beaches_round_headlands_and_coves_within_the_water() {
    let sand = Cell::Texture(btx::CAVE_SAND.into());
    // Land fills all but the north-west quarter, then only the south-east one.
    for (cove, cells) in [(true, [[9, 9]].as_slice()), (false, [[9, 10], [10, 9]].as_slice())] {
        let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
        for (z, row) in rows.iter_mut().enumerate() {
            for (x, cell) in row.iter_mut().enumerate() {
                if (cove && (x > 9 || z > 9)) || (x > 9 && z > 9) {
                    *cell = sand.clone();
                }
            }
        }
        let mut mesh = Mesh::default();
        for &[x, z] in cells {
            mesh.banks(&rows, x, z, true);
        }
        // Both endpoints of each sloping sand edge must meet a matching
        // edge on the next face. A flat lip used to leave a triangular gap.
        let mut seams = Vec::new();
        for (p, _) in &mesh.0[btx::CAVE_SAND] {
            for j in 0..4 {
                let (a, b) = (p[j], p[(j + 1) % 4]);
                if a[1] < b[1] {
                    seams.push([a, b]);
                } else if b[1] < a[1] {
                    seams.push([b, a]);
                }
            }
        }
        let open = seams.iter().filter(|edge| {
            seams.iter().filter(|other| edge.iter().flatten().zip(other.iter().flatten())
                .all(|(a, b)| (a - b).abs() < 1e-4)).count() == 1
        }).count();
        assert_eq!(open, 2, "only the ends of the strip can be open");
        // Every arc meets the straight foam at the same distance from the land.
        let foam = &mesh.0["sea_gake02"];
        assert_eq!(foam.len(), 6);
        assert!(!mesh.0.contains_key("sea_gake01"));
        let ends: Vec<_> = foam
            .iter()
            .flat_map(|(p, _)| [(p[0], p[1])])
            .flat_map(|(a, b)| [a, b])
            .collect();
        for p in &ends {
            assert_eq!(p[1], WATER_LEVEL);
            // Joined on one side, except at the two outer ends.
            let shared = ends.iter().filter(|q| (0..3).all(|i| (p[i] - q[i]).abs() < 1e-4)).count();
            assert!(shared == 2 || p[0].fract() == 0. || p[2].fract() == 0., "{p:?}");
        }
        // The visible water edge never crosses the centre of a water tile.
        let limit = if cove { 9.5 } else { 9.62 };
        assert!(ends.iter().all(|p| p[0] > limit || p[2] > limit));
    }
}

#[test]
fn town_lawn_meets_the_meadow_under_a_fringe() {
    let mut rows = vec![vec![Cell::Texture("hg_grass".into()); 32]; 32];
    for row in &mut rows {
        row[20..].fill(Cell::Auto(Grass));
    }
    let mut atlas = Atlas::new();
    atlas.insert("hg_grass".into(), textures::Surface::new(btx::preview("hg_grass").unwrap()));
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 10, 0, &atlas, None);
    assert_eq!(mesh.0["michi01a"].len(), 1);
    // One long strip, then the trimmed tile along the joint.
    assert_eq!(mesh.0["hg_grass"].len(), 2);
}

#[test]
fn a_road_stops_at_the_foot_of_a_fence() {
    let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
    rows[10][10] = Cell::Verge {
        terrain: Fence,
        verge: "michi01b".into(),
        outer: None,
    };
    rows[10][11] = Cell::Auto(PathTile);
    let mut mesh = Mesh::default();
    mesh.verge(&rows, 10, 10, "michi01b");
    let span = |id: &str| {
        let xs = mesh.0[id][0].0.map(|p| p[0]);
        (xs[0].min(xs[1]), xs[0].max(xs[1]))
    };
    assert_eq!(span("grass01ax"), (10., 10.5));
    assert_eq!(span("michi01b"), (10.5, 11.));
    assert!(!turf(&rows, 10, 10, true));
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
