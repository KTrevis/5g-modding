//! Real ground levels for outdoor maps and caves. Each `stairs` cell climbs one
//! level northward. The solver floods the walkable ground from flight to flight,
//! seats buildings and trees on the level around them and lets cliffs, which
//! nobody walks on, join the levels on both sides.
use super::*;

/// Planes of the game's distance table (overlay 21), by half tile of height.
/// A block is 32 tiles wide and centred, hence the negative intercepts.
const FLAT: ([usize; 33], i32) = (
    [
        114, 1, 4, 24, 0, 120, 14, 111, 35, 565, 463, 175, 102, 577, 406, 226, 101, 346, 586, 280,
        278, 54, 98, 366, 260,
        // The table has nothing near 10.5 and 11.5. Only slopes pass there.
        57, 259, 347, 290, 429, 388, 274, 51,
    ],
    -4,
);
const FULL: ([usize; 87], i32) = (
    [
        514, 515, 11, 479, 504, 569, 3, 496, 122, 590, 60, 412, 63, 570, 103, 497, 56, 594, 59,
        499, 115, 566, 75, 481, 104, 522, 71, 483, 12, 46, 47, 564, 96, 568, 0, 498, 9, 563, 2,
        571, 73, 482, 69, 521, 7, 501, 6, 503, 76, 502, 72, 292, 68, 477, 10, 561, 118, 562, 54,
        110, 119, 480, 58, 426, 57, 197, 53, 513, 290, 531, 377, 388, 579, 599, 578, 336, 299, 492,
        365, 418, 205, 181, 330, 244, 423, 389, 357,
    ],
    -34,
);
const HALF: ([usize; 57], i32) = (
    [
        231, 415, 589, 542, 478, 66, 49, 65, 62, 61, 19, 23, 52, 44, 112, 13, 46, 18, 38, 472, 0,
        17, 16, 113, 15, 40, 30, 48, 116, 45, 50, 383, 379, 382, 540, 477, 285, 266, 434, 54, 375,
        209, 294, 426, 572, 282, 431, 290, 429, 305, 288, 599, 283, 354, 492, 557, 205,
    ],
    -20,
);
const HIGHEST: f32 = 10.;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Side {
    North,
    South,
    East,
    West,
}

#[derive(Serialize, Deserialize, Default)]
#[serde(deny_unknown_fields)]
pub struct Spec {
    /// Total climb of a flight, by any of its cells. By default each row climbs half a tile.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub flights: Vec<Flight>,
    /// Plain ground that slopes, where a level also rejoins another on foot.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub slopes: Vec<Slope>,
    /// Height of a stretch of ground that no walk joins to the rest of the map,
    /// such as the far side of a cave. Its other parts follow.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub levels: Vec<Level>,
    /// Scenery nobody walks on, such as a wood, raised above the ground around it
    /// or sunk below when the rise is negative.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub banks: Vec<Bank>,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Bank {
    pub bounds: [usize; 4],
    pub rise: f32,
    /// Sides where the bank comes back to the ground, half a tile per tile.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub fade: Vec<Side>,
}

impl Bank {
    /// Height added at a corner of the grid, in local tiles.
    fn rise_at(&self, x: usize, z: usize) -> f32 {
        let [x0, z0, w, d] = self.bounds;
        let near = self.fade.iter().map(|side| match side {
            Side::North => z - z0,
            Side::South => z0 + d - z,
            Side::West => x - x0,
            Side::East => x0 + w - x,
        });
        let tall = near.min().map_or(f32::MAX, |n| n as f32 / 2.);
        self.rise.signum() * self.rise.abs().min(tall)
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Level {
    pub at: [usize; 2],
    pub height: f32,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Flight {
    pub at: [usize; 2],
    pub rise: f32,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Slope {
    pub bounds: [usize; 4],
    pub up: Side,
    pub rise: f32,
}

/// Corner heights in tiles, in the order SW, SE, NE, NW.
pub type Corners = [f32; 4];

#[derive(Clone, Copy, PartialEq)]
enum Kind {
    Walk,
    Stairs,
    Water,
    /// Jumped one way. As in the original games, both sides lie level.
    Ledge,
    Block,
    Rock,
    /// Edge of the upper level, with a rock face down to the lower one.
    Terrace,
}

/// Ground of one zone, read from the map it shares with its neighbours.
pub struct Relief {
    field: Arc<Field>,
    origin: [usize; 2],
    size: [usize; 2],
}

pub struct Field {
    width: usize,
    cells: Vec<Corners>,
    kinds: Vec<Kind>,
    corners: Vec<f32>,
    cave: bool,
    /// Rock with nothing but rock around it.
    buried: Vec<bool>,
    /// Tiles of loose sand, which meet the water as a beach.
    sand: Vec<bool>,
    /// Ground above and below each terrace edge. `None` is the plain grass.
    terraces: BTreeMap<usize, [Option<String>; 2]>,
}

impl Relief {
    /// Whether the game's table holds this plane, sloped over `run` tiles.
    pub fn fits(height: f32, run: Option<usize>) -> bool {
        match run {
            None => (height * 2.).fract() == 0. && (0. ..=14.).contains(&height)
                && !matches!(height, 10.5 | 11.5),
            Some(run) => height.fract() == 0. && height >= 0. && height + run as f32 <= 14.,
        }
    }

    /// Ground whose planes are already known, such as a HeartGold map.
    pub fn imported(rows: &[Row], planes: &[land::Plane]) -> Self {
        let (width, depth) = (rows.first().map_or(0, Vec::len), rows.len());
        let mut cells = vec![[0.; 4]; width * depth];
        for plane in planes {
            let [x, z, w, d] = plane.bounds;
            for (a, b) in (x..x + w).flat_map(|a| (z..z + d).map(move |b| (a, b))) {
                let Some(cell) = (a < width).then(|| cells.get_mut(b * width + a)).flatten() else {
                    continue;
                };
                let (shape, step) = match plane.up {
                    None => ([0.; 4], 0),
                    Some(side) => (climb(side, 1.), match side {
                        Side::North => z + d - 1 - b,
                        Side::South => b - z,
                        Side::East => a - x,
                        Side::West => x + w - 1 - a,
                    }),
                };
                *cell = shape.map(|y| y + plane.height + step as f32);
            }
        }
        let kinds = rows.iter().flatten().map(|c| match c.terrain() {
            Water | Waterfall => Kind::Water,
            Ledge | WestLedge | EastLedge => Kind::Ledge,
            Blocked => Kind::Block,
            _ => Kind::Walk,
        }).collect();
        let field = Field {
            width,
            corners: vec![0.; (width + 1) * (depth + 1)],
            buried: vec![false; cells.len()],
            sand: vec![false; cells.len()],
            terraces: BTreeMap::new(),
            cave: false,
            cells,
            kinds,
        };
        Self { field: Arc::new(field), origin: [0, 0], size: [width, depth] }
    }
}

/// Prefix of the ground meshes that only show below a terrace edge.
pub const FOOT_LAYER: &str = "foot:";

fn climb(up: Side, rise: f32) -> Corners {
    match up {
        Side::North => [0., 0., rise, rise],
        Side::South => [rise, rise, 0., 0.],
        Side::East => [0., rise, rise, 0.],
        Side::West => [rise, 0., 0., rise],
    }
}

/// Least drop that shows as rock. Ground may tilt on either side of it.
const LEAST: f32 = 0.4;

/// Lowest and highest corner of a terrace edge, and those above the drop.
fn steps_of(c: &Corners) -> ([f32; 2], [bool; 4]) {
    let (low, high) = (c.iter().copied().fold(f32::MAX, f32::min), c.iter().copied().fold(f32::MIN, f32::max));
    ([low, high], c.map(|y| y - low > LEAST))
}

/// Where the rock face starts and ends, from the upper side to the lower one.
const RIM: f32 = 0.4;
const FOOT: f32 = 0.75;

/// Lines across the edge of a terrace, from the upper side to the lower one:
/// start, rim, foot and end, as tile units and height. A corner turns in a fan.
fn ribs(c: &Corners) -> Option<Vec<[[f32; 3]; 4]>> {
    ribs_above(c, steps_of(c).1)
}

fn ribs_above(c: &Corners, up: [bool; 4]) -> Option<Vec<[[f32; 3]; 4]>> {
    const AT: [[f32; 2]; 4] = [[0., 1.], [1., 1.], [1., 0.], [0., 0.]];
    let ([low, high], _) = steps_of(c);
    if high - low <= LEAST {
        return None;
    }
    let mix = |a: [f32; 2], b: [f32; 2], k: f32| [0, 1].map(|n| a[n] + (b[n] - a[n]) * k);
    let count = up.iter().filter(|u| **u).count();
    if count == 2 {
        let k = (0..4).find(|&k| up[k] && up[(k + 1) % 4])?;
        return Some(
            [(k, (k + 3) % 4), ((k + 1) % 4, (k + 2) % 4)]
                .map(|(a, b)| {
                    let [s, e] = [AT[a], AT[b]];
                    let (rim, foot) = (mix(s, e, RIM), mix(s, e, FOOT));
                    [[s[0], s[1], c[a]], [rim[0], rim[1], c[a]], [foot[0], foot[1], c[b]], [e[0], e[1], c[b]]]
                })
                .into(),
        );
    }
    // One corner stands apart. Its distance fades along both sides.
    let k = (0..4).find(|&k| up[k] == (count == 1))?;
    let [p, q, r] = [AT[k], AT[(k + 1) % 4], AT[(k + 3) % 4]];
    let far = AT[(k + 2) % 4];
    let [cq, cr, cf] = [c[(k + 1) % 4], c[(k + 3) % 4], c[(k + 2) % 4]];
    let ends = [
        (q, cq),
        (mix(q, far, 0.45), cq + (cf - cq) * 0.45),
        (far, cf),
        (mix(r, far, 0.45), cr + (cf - cr) * 0.45),
        (r, cr),
    ];
    Some(
        ends.map(|(end, y)| {
            let near = |goal: f32| {
                let (u, v) = ((end[0] - p[0]).abs(), (end[1] - p[1]).abs());
                let (mut a, mut b) = (0., 1.);
                for _ in 0..20 {
                    let s = (a + b) / 2.;
                    if 1. - (1. - s * u) * (1. - s * v) < goal { a = s } else { b = s }
                }
                mix(p, end, a)
            };
            let at = |v: [f32; 2], y: f32| [v[0], v[1], y];
            if count == 1 {
                [at(p, c[k]), at(near(RIM), c[k]), at(near(FOOT), y), at(end, y)]
            } else {
                [at(end, y), at(near(1. - RIM), y), at(near(1. - FOOT), c[k]), at(p, c[k])]
            }
        })
        .into(),
    )
}

fn terrace(ground: &Option<String>) -> Cell {
    match ground {
        Some(id) => Cell::Painted { terrain: Terrace, texture: id.clone() },
        None => Cell::Auto(Terrace),
    }
}

/// Order a quad like the ground, so that it faces up.
fn facing_up<T: Copy>(p: [[f32; 3]; 4], uv: [T; 4]) -> ([[f32; 3]; 4], [T; 4]) {
    let area: f32 = (0..4).map(|k| p[k][0] * p[(k + 1) % 4][2] - p[(k + 1) % 4][0] * p[k][2]).sum();
    if area > 0. {
        ([p[1], p[0], p[3], p[2]], [uv[1], uv[0], uv[3], uv[2]])
    } else {
        (p, uv)
    }
}

/// The two corners shared with a neighbour, west to east or south to north.
fn edge(c: &Corners, side: Side) -> [f32; 2] {
    match side {
        Side::North => [c[3], c[2]],
        Side::South => [c[0], c[1]],
        Side::East => [c[1], c[2]],
        Side::West => [c[0], c[3]],
    }
}

const SIDES: [(i32, i32, Side, Side); 4] = [
    (0, -1, Side::North, Side::South),
    (0, 1, Side::South, Side::North),
    (1, 0, Side::East, Side::West),
    (-1, 0, Side::West, Side::East),
];

/// Terrain with its own fixed heights cannot follow the solved ground.
pub fn validate(plan: &Plan) -> Result<()> {
    if plan.room.is_some()
        || !plan.north_flights.is_empty()
        || plan.forest_edges
        || plan.pass_margin.is_some()
        || plan.rows.iter().flatten().any(|c| {
            matches!(
                c.terrain(),
                Plateau | PlateauEdge | CavePlateau | StairsNorth | CaveLadderUp | CaveLadderDown
            )
        })
    {
        return Err(format!("Zone {}: relief needs a map without plateaus", plan.zone).into());
    }
    Ok(())
}

/// One zone and its first tile on the map.
pub type Part<'a> = (&'a Plan, &'a [bool], [usize; 2]);

/// Solve a zone on its own, as if its neighbours did not exist.
pub fn solve(plan: &Plan, blocked: &[bool]) -> Result<Option<Relief>> {
    let map = solve_map(&plan.rows, &[(plan, blocked, [0, 0])])?;
    Ok(map.and_then(|field| field.zone(plan, [0, 0])))
}

/// Solve every zone of a map at once, so that levels continue across borders.
pub fn solve_map(rows: &[Row], parts: &[Part]) -> Result<Option<Arc<Field>>> {
    let zone = parts.iter().map(|(p, ..)| p.zone).min().ok_or("Empty map")?;
    for (plan, ..) in parts {
        let flights = plan.relief.as_ref().is_some_and(|r| !r.flights.is_empty());
        if flights && !plan.rows.iter().flatten().any(|c| c.terrain() == Stairs) {
            return Err(format!("Zone {}: relief without stairs", plan.zone).into());
        }
    }
    let wanted = parts.iter().any(|(p, ..)| p.relief.is_some())
        || rows.iter().flatten().any(|c| c.terrain() == Stairs);
    if !wanted {
        return Ok(None);
    }
    let (w, h) = (rows[0].len(), rows.len());
    let at = |x: i32, z: i32| {
        (x >= 0 && z >= 0 && x < w as i32 && z < h as i32).then(|| z as usize * w + x as usize)
    };
    // Tiles outside every zone are mountain, as far as heights are concerned.
    let mut blocked: Vec<Option<bool>> = vec![None; w * h];
    for (plan, solid, [ox, oz]) in parts {
        for (i, &solid) in solid.iter().enumerate() {
            let (x, z) = (i % plan.width(), i / plan.width());
            if plan.chunks[z / 32 * (plan.width() / 32) + x / 32] != 0 {
                blocked[(oz + z) * w + ox + x] = Some(solid);
            }
        }
    }
    let mut kinds: Vec<Kind> = (0..w * h)
        .map(|i| {
            let cell = &rows[i / w][i % w];
            match cell.terrain() {
                Water | SeaRock => Kind::Water,
                Stairs => Kind::Stairs,
                Ledge | PathLedge | WestLedge | EastLedge => Kind::Ledge,
                Cliff | UpperCliff | CliffEntrance | CaveWall | CaveRim => Kind::Rock,
                Blocked if cell.texture() == Some(mesh::BACKDROP) => Kind::Rock,
                _ => match blocked[i] {
                    None => Kind::Rock,
                    Some(true) => Kind::Block,
                    Some(false) => Kind::Walk,
                },
            }
        })
        .collect();
    // Doors and ladders are blocked for the mesh but the player stands there.
    for (plan, _, [ox, oz]) in parts {
        for warp in &plan.warps {
            let i = (oz + warp.at[1]) * w + ox + warp.at[0];
            if kinds[i] == Kind::Rock {
                kinds[i] = Kind::Block;
            }
        }
    }
    let flights: Vec<([usize; 2], f32)> = parts
        .iter()
        .flat_map(|(p, _, [ox, oz])| {
            p.relief.iter().flat_map(|r| &r.flights).map(move |f| ([ox + f.at[0], oz + f.at[1]], f.rise))
        })
        .collect();

    // Shape of each cell above its lowest corner.
    let mut shape = vec![[0f32; 4]; w * h];
    let mut used = vec![false; flights.len()];
    let mut seen = vec![false; w * h];
    for i in 0..w * h {
        if kinds[i] != Kind::Stairs || seen[i] {
            continue;
        }
        let (x, z) = (i % w, i / w);
        let wide = (x..w)
            .take_while(|&a| kinds[z * w + a] == Kind::Stairs)
            .count();
        let deep = (z..h)
            .take_while(|&b| kinds[b * w + x] == Kind::Stairs)
            .count();
        let inside = |[a, b]: [usize; 2]| a >= x && b >= z && a < x + wide && b < z + deep;
        for b in z..z + deep {
            for a in x..x + wide {
                if kinds[b * w + a] != Kind::Stairs {
                    return Err(format!(
                        "Zone {}: the flight at ({x}, {z}) is not a rectangle",
                        zone
                    )
                    .into());
                }
                seen[b * w + a] = true;
            }
        }
        let mut rise = deep as f32 / 2.;
        for (k, flight) in flights.iter().enumerate().filter(|(_, f)| inside(f.0)) {
            rise = flight.1;
            used[k] = true;
        }
        let step = rise / deep as f32;
        if step != 1. && step != 0.5 {
            return Err(format!(
                "Zone {}: the flight at ({x}, {z}) must climb 0.5 or 1 per row",
                zone
            )
            .into());
        }
        for b in z..z + deep {
            for a in x..x + wide {
                shape[b * w + a] = climb(Side::North, step);
            }
        }
    }
    if used.contains(&false) {
        return Err(format!(
            "Zone {}: relief names a flight that does not exist",
            zone
        )
        .into());
    }
    let slopes = parts
        .iter()
        .flat_map(|(p, _, o)| p.relief.iter().flat_map(|r| &r.slopes).map(move |s| (*p, *o, s)));
    for (plan, [ox, oz], slope) in slopes {
        let [x, z, sw, sh] = slope.bounds;
        let length = if matches!(slope.up, Side::North | Side::South) {
            sh
        } else {
            sw
        };
        let step = slope.rise / length as f32;
        if x + sw > plan.width() || z + sh > plan.rows.len() || (step != 0.5 && step != 1.) {
            return Err(format!("Zone {}: invalid slope {:?}", plan.zone, slope.bounds).into());
        }
        for b in oz + z..oz + z + sh {
            for a in ox + x..ox + x + sw {
                if kinds[b * w + a] == Kind::Walk {
                    shape[b * w + a] = climb(slope.up, step);
                }
            }
        }
    }

    // Flood each stretch of ground and collect every disagreement.
    let ground = |i: usize| matches!(kinds[i], Kind::Walk | Kind::Stairs | Kind::Ledge);
    let mut base: Vec<Option<f32>> = vec![None; w * h];
    let mut faults = Vec::new();
    let mut stretches: Vec<Vec<usize>> = Vec::new();
    let mut owner = vec![usize::MAX; w * h];
    for seed in 0..w * h {
        if base[seed].is_some() || !ground(seed) {
            continue;
        }
        base[seed] = Some(0.);
        let mut part = vec![seed];
        let mut next = 0;
        while let Some(&i) = part.get(next) {
            next += 1;
            let here = shape[i].map(|v| v + base[i].unwrap());
            for (dx, dz, side, back) in SIDES {
                let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz).filter(|&j| ground(j))
                else {
                    continue;
                };
                let (a, b) = (edge(&here, side), edge(&shape[j], back));
                let want = a[0] - b[0];
                let fits = (a[1] - b[1] - want).abs() < 0.01;
                match base[j] {
                    None if fits => {
                        base[j] = Some(want);
                        part.push(j);
                    }
                    Some(v) if fits && (v - want).abs() < 0.01 => {}
                    None => {
                        faults.push([i % w, i / w, j % w, j / w]);
                    }
                    Some(_) => faults.push([i % w, i / w, j % w, j / w]),
                }
            }
        }
        // Warp heights are unsigned. Anchor each connected route at its lowest point.
        let origin = part
            .iter()
            .map(|&i| base[i].unwrap())
            .fold(f32::MAX, f32::min);
        for &i in &part {
            *base[i].as_mut().unwrap() -= origin;
            owner[i] = stretches.len();
        }
        stretches.push(part);
    }
    if !faults.is_empty() {
        let list: Vec<_> = faults
            .iter()
            .filter(|f| (f[0], f[1]) < (f[2], f[3]))
            .take(40)
            .map(|[a, b, c, d]| format!("({a}, {b})-({c}, {d})"))
            .collect();
        return Err(format!(
            "Zone {}: the ground is not level between {}. Add a slope to relief",
            zone,
            list.join(", ")
        )
        .into());
    }

    // Name the bodies of water and the banks each of them touches.
    let mut lake = vec![usize::MAX; w * h];
    let mut lakes: Vec<(Vec<usize>, BTreeMap<usize, f32>)> = Vec::new();
    for seed in 0..w * h {
        if kinds[seed] != Kind::Water || lake[seed] != usize::MAX {
            continue;
        }
        let mut part = vec![seed];
        let mut shores = BTreeMap::new();
        lake[seed] = lakes.len();
        let mut next = 0;
        while let Some(&i) = part.get(next) {
            next += 1;
            for (dx, dz, _, _) in SIDES {
                let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz) else {
                    continue;
                };
                if kinds[j] == Kind::Water && lake[j] == usize::MAX {
                    lake[j] = lakes.len();
                    part.push(j);
                } else if ground(j) {
                    let low = shores.entry(owner[j]).or_insert(f32::MAX);
                    *low = f32::min(*low, base[j].unwrap());
                }
            }
        }
        lakes.push((part, shores));
    }

    // Raise the stretches a plan names, then the islets of each lake, so that
    // one body of water never meets the same bank at two heights.
    let mut lift: Vec<Option<f32>> = vec![None; stretches.len()];
    for (plan, _, [ox, oz]) in parts {
        for level in plan.relief.iter().flat_map(|r| &r.levels) {
            let i = at((ox + level.at[0]) as i32, (oz + level.at[1]) as i32)
                .filter(|&i| ground(i) && shape[i] == [0.; 4]);
            let Some(i) = i else {
                return Err(format!("Zone {}: no level ground at {:?}", plan.zone, level.at).into());
            };
            let up = level.height - base[i].unwrap();
            if up < 0. || (up * 2.).fract() != 0. || lift[owner[i]].is_some_and(|v| v != up) {
                return Err(format!("Zone {}: invalid level at {:?}", plan.zone, level.at).into());
            }
            lift[owner[i]] = Some(up);
        }
    }
    let mut order: Vec<usize> = (0..stretches.len()).collect();
    order.sort_by_key(|&k| std::cmp::Reverse((lift[k].is_some(), stretches[k].len())));
    for first in order {
        lift[first].get_or_insert(0.);
        let mut next = vec![first];
        while let Some(k) = next.pop() {
            for (_, shores) in lakes.iter().filter(|(_, s)| s.contains_key(&k)) {
                let water = shores
                    .iter()
                    .filter_map(|(k, low)| lift[*k].map(|up| low + up))
                    .fold(f32::MAX, f32::min);
                for (&other, low) in shores {
                    if lift[other].is_none() {
                        lift[other] = Some((water - low).max(0.));
                        next.push(other);
                    }
                }
            }
        }
    }
    for (part, up) in stretches.iter().zip(&lift) {
        for &i in part {
            *base[i].as_mut().unwrap() += up.unwrap();
        }
    }

    // Water lies level with its lowest bank.
    let mut cells: Vec<Option<Corners>> = (0..w * h)
        .map(|i| base[i].map(|b| shape[i].map(|v| v + b)))
        .collect();
    for (part, shores) in &lakes {
        let level = shores
            .iter()
            .map(|(&k, low)| low + lift[k].unwrap())
            .fold(f32::MAX, f32::min);
        for &i in part {
            cells[i] = Some([if level < f32::MAX { level } else { 0. }; 4]);
        }
    }

    // Trees and buildings stand on the nearest level ground.
    let mut queue: Vec<usize> = (0..w * h)
        .filter(|&i| ground(i) && shape[i] == [0.; 4])
        .collect();
    let mut next = 0;
    while let Some(&i) = queue.get(next) {
        next += 1;
        for (dx, dz, _, _) in SIDES {
            let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz) else {
                continue;
            };
            if kinds[j] == Kind::Block && cells[j].is_none() {
                cells[j] = cells[i];
                queue.push(j);
            }
        }
    }
    // A fence between two terraces stays in line where a tree hides one of them.
    for z in 0..h {
        let mut x = 0;
        while x < w {
            let run = (x..w).take_while(|&a| rows[z][a].terrain() == Fence).count();
            let row = z * w + x..z * w + x + run;
            x += run.max(1);
            let held = |i: usize| i >= w && ground(i - w) && shape[i - w] == [0.; 4];
            let north: Vec<_> = row.clone().filter(|&i| held(i)).map(|i| cells[i - w]).collect();
            if north.first().is_some_and(|f| north.iter().all(|c| c == f)) {
                for i in row {
                    let tops = [i.checked_sub(w), i.checked_add(w).filter(|&i| i < w * h)];
                    let joins = tops.into_iter().flatten().any(|j| rows[j / w][j % w].terrain() == Fence);
                    if kinds[i] == Kind::Block && !joins {
                        cells[i] = north[0];
                    }
                }
            }
        }
    }
    // A fence along a slope climbs with it, then keeps to the same side.
    let mut climbing: Vec<usize> = Vec::new();
    for i in 0..w * h {
        let (x, z) = ((i % w) as i32, (i / w) as i32);
        if kinds[i] != Kind::Block || rows[i / w][i % w].terrain() != Fence {
            continue;
        }
        let beside = SIDES.iter().find_map(|&(dx, dz, _, _)| {
            let j = at(x + dx, z + dz)?;
            let c = shape[j];
            let along = if dx == 0 { c[0] == c[3] } else { c[0] == c[1] };
            (kinds[j] == Kind::Walk && c != [0.; 4] && along).then_some(cells[j])
        });
        if let Some(c) = beside {
            cells[i] = c;
            climbing.push(i);
        }
    }
    let mut settled: std::collections::BTreeSet<usize> = climbing.iter().copied().collect();
    while let Some(i) = climbing.pop() {
        let (x, z) = ((i % w) as i32, (i / w) as i32);
        for (dx, dz, side, _) in SIDES {
            let Some(j) = at(x + dx, z + dz) else { continue };
            let [a, b] = edge(&cells[i].unwrap(), side);
            let touches = SIDES.iter().any(|&(u, v, _, _)| {
                at(x + dx + u, z + dz + v)
                    .is_some_and(|k| ground(k) && cells[k] == Some([a; 4]))
            });
            if a == b && touches && kinds[j] == Kind::Block && rows[j / w][j % w].terrain() == Fence && settled.insert(j) {
                cells[j] = Some([a; 4]);
                climbing.push(j);
            }
        }
    }
    let mut footprints: Vec<[usize; 4]> = parts
        .iter()
        .flat_map(|(p, _, [ox, oz])| {
            p.props.iter().map(move |p| [ox + p.bounds[0], oz + p.bounds[1], p.bounds[2], p.bounds[3]])
        })
        .collect();
    for (z, row) in rows.iter().enumerate() {
        for (x, cell) in row.iter().enumerate() {
            match cell.terrain() {
                Tree => footprints.push([x, z, 2, 2]),
                ForestTree => footprints.push([x, z, 3, 2]),
                _ => {}
            }
        }
    }
    let mut posed = vec![false; w * h];
    for [x, z, fw, fh] in footprints {
        if fw == 1 && fh == 1 && x < w && z < h {
            posed[z * w + x] = true;
        }
        // A boulder or a sign beside a slope sits on it.
        if fw == 1 && fh == 1 {
            let sloped = [(-1, 0), (1, 0), (0, -1), (0, 1)].into_iter().find_map(|(dx, dz)| {
                let j = at(x as i32 + dx, z as i32 + dz)?;
                let along = if dx == 0 { shape[j][0] == shape[j][3] } else { shape[j][0] == shape[j][1] };
                (kinds[j] == Kind::Walk && shape[j] != [0.; 4] && along).then_some(cells[j])
            });
            if let (Some(c), Kind::Block) = (sloped, kinds[z * w + x]) {
                cells[z * w + x] = c;
                continue;
            }
        }
        // The front of a building faces south. Its door sets the level.
        let front = (x..x + fw)
            .filter_map(|a| at(a as i32, (z + fh) as i32))
            .find(|&i| kinds[i] == Kind::Walk && shape[i] == [0.; 4])
            .and_then(|i| cells[i])
            .or_else(|| cells[(z + fh - 1) * w + x]);
        for b in z..(z + fh).min(h) {
            for a in x..(x + fw).min(w) {
                let i = b * w + a;
                if kinds[i] != Kind::Walk && front.is_some() {
                    cells[i] = front;
                }
            }
        }
    }

    for (plan, _, [ox, oz]) in parts {
        for bank in plan.relief.iter().flat_map(|r| &r.banks) {
            let [x, z, bw, bd] = bank.bounds;
            if x + bw > plan.width() || z + bd > plan.rows.len() || (bank.rise * 2.).fract() != 0. {
                return Err(format!("Zone {}: invalid bank {:?}", plan.zone, bank.bounds).into());
            }
            for (a, b) in (x..x + bw).flat_map(|a| (z..z + bd).map(move |b| (a, b))) {
                let i = (oz + b) * w + ox + a;
                if kinds[i] != Kind::Block {
                    return Err(format!("Zone {}: open ground on the bank at ({a}, {b})", plan.zone).into());
                }
                if let Some(c) = &mut cells[i] {
                    for (y, (a, b)) in c.iter_mut().zip([(a, b + 1), (a + 1, b + 1), (a + 1, b), (a, b)]) {
                        *y += bank.rise_at(a, b);
                    }
                }
            }
        }
    }

    // A thin cliff between two levels is the edge of the upper one, not a wall.
    let cw = w + 1;
    let around_corner = |k: usize| {
        let (x, z) = ((k % cw) as i32, (k / cw) as i32);
        [(0, -1, 0), (-1, -1, 1), (-1, 0, 2), (0, 0, 3)]
            .into_iter()
            .filter_map(move |(dx, dz, c)| at(x + dx, z + dz).map(|i| (i, c)))
    };
    let tops: Vec<Option<f32>> = (0..cw * (h + 1))
        .map(|k| {
            let top = |walk: bool| {
                around_corner(k)
                    .filter(|&(i, _)| !walk || ground(i) || (posed[i] && kinds[i] == Kind::Block))
                    .filter_map(|(i, c)| cells[i].map(|v| v[c]))
                    .reduce(f32::max)
            };
            top(true).or_else(|| top(false))
        })
        .collect();
    // A cliff two or three tiles deep goes down in as many steps, like the
    // flights beside it. Name its inner corners by even division.
    let mut stepped = vec![false; w * h];
    let mut shares: BTreeMap<usize, Vec<f32>> = BTreeMap::new();
    let is_cliff = |i: usize| kinds[i] == Kind::Rock && rows[i / w][i % w].terrain() == Cliff;
    for i in 0..w * h {
        for (stride, side, back) in [(1, [1, 2], [0, 3]), (w, [0, 1], [3, 2])] {
            let last = if stride == 1 { i / w * w + w - 1 } else { w * h - 1 };
            let deep = (1..=4)
                .take_while(|n| i + n * stride <= last && is_cliff(i + n * stride))
                .count();
            let end = i + (deep + 1) * stride;
            if !(2..=3).contains(&deep) || !ground(i) || end > last || !ground(end) {
                continue;
            }
            let (a, b) = (cells[i].unwrap(), cells[end].unwrap());
            let (from, to) = (side.map(|c| a[c]), back.map(|c| b[c]));
            if from[0] != from[1] || to[0] != to[1] || (from[0] - to[0]).abs() < deep as f32 / 2. {
                continue;
            }
            for n in 1..=deep {
                stepped[i + n * stride] = true;
                if n < deep {
                    let level = from[0] + (to[0] - from[0]) * n as f32 / deep as f32;
                    let k = (i + n * stride) / w * cw + i % w;
                    let pair = if stride == 1 {
                        let k = i / w * cw + i % w + n + 1;
                        [k, k + cw]
                    } else {
                        [k + cw, k + cw + 1]
                    };
                    for k in pair {
                        shares.entry(k).or_default().push(level);
                    }
                }
            }
        }
    }
    let top = |k: usize| {
        let share = shares.get(&k).map(|v| v.iter().sum::<f32>() / v.len() as f32);
        tops[k].or(share).or_else(|| {
            let (x, z) = (k % cw, k / cw);
            [(x > 0, k.wrapping_sub(1)), (x < w, k + 1), (z > 0, k.wrapping_sub(cw)), (z < h, k + cw)]
                .into_iter()
                .filter(|(inside, _)| *inside)
                .filter_map(|(_, j)| tops[j])
                .reduce(f32::min)
        })
    };
    let rock = |x: i32, z: i32| at(x, z).is_none_or(|i| kinds[i] == Kind::Rock);
    let terraces: Vec<(usize, Corners)> = (0..w * h)
        .filter(|&i| kinds[i] == Kind::Rock && rows[i / w][i % w].terrain() == Cliff)
        .filter_map(|i| {
            let (x, z) = ((i % w) as i32, (i / w) as i32);
            let massif = [(-1, -1), (0, -1), (-1, 0), (0, 0)].into_iter().any(|(a, b)| {
                (0..4).all(|k| rock(x + a + k % 2, z + b + k / 2))
            });
            let k = i / w * cw + i % w;
            let c = [top(k + cw)?, top(k + cw + 1)?, top(k + 1)?, top(k)?];
            ((!massif || stepped[i]) && ribs(&c).is_some()).then_some((i, c))
        })
        .collect();
    let mut kinds = kinds.clone();
    let open = mesh::open_air(rows);
    let mut painted = BTreeMap::new();
    for (i, c) in terraces {
        let ([low, high], _) = steps_of(&c);
        kinds[i] = Kind::Terrace;
        let (x, z) = ((i % w) as i32, (i / w) as i32);
        painted.insert(i, [high, low].map(|level| {
            let mut votes: Vec<(Option<&str>, u32)> = Vec::new();
            // A shelf halfway down takes whatever ground is near.
            for (slack, reach) in [(0.3, 1), (f32::MAX, 2)] {
            if !votes.is_empty() {
                break;
            }
            for (dx, dz) in (-reach..=reach).flat_map(|a| (-reach..=reach).map(move |b| (a, b))) {
                let Some(j) = at(x + dx, z + dz).filter(|&j| matches!(kinds[j], Kind::Walk | Kind::Ledge)) else {
                    continue;
                };
                if cells[j].is_none_or(|c| (c.iter().sum::<f32>() / 4. - level).abs() > slack) {
                    continue;
                }
                let id = rows[j / w][j % w].texture().filter(|id| mesh::spreads(id, open));
                let weight = if dx == 0 || dz == 0 { 2 } else { 1 };
                match votes.iter_mut().find(|v| v.0 == id) {
                    Some(v) => v.1 += weight,
                    None => votes.push((id, weight)),
                }
            }
            }
            votes.into_iter().max_by_key(|v| v.1).and_then(|v| v.0).map(String::from)
        }));
        cells[i] = Some(c);
    }
    let ground = |i: usize| matches!(kinds[i], Kind::Walk | Kind::Stairs | Kind::Ledge);

    // Rock joins whatever touches it, then relaxes across the massif.
    let mut corners = vec![f32::MAX; cw * (h + 1)];
    for i in 0..w * h {
        if let Some(c) = cells[i] {
            let (x, z) = (i % w, i / w);
            for (k, y) in [
                (z + 1) * cw + x,
                (z + 1) * cw + x + 1,
                z * cw + x + 1,
                z * cw + x,
            ]
            .into_iter()
            .zip(c)
            {
                corners[k] = corners[k].min(y);
            }
        }
    }
    let fixed: Vec<bool> = corners.iter().map(|&y| y < f32::MAX).collect();
    let mut queue: Vec<usize> = (0..corners.len()).filter(|&k| fixed[k]).collect();
    let around = |k: usize| {
        let (x, z) = (k % cw, k / cw);
        [
            (x > 0).then(|| k - 1),
            (x < w).then(|| k + 1),
            (z > 0).then(|| k - cw),
            (z < h).then(|| k + cw),
        ]
        .into_iter()
        .flatten()
    };
    let mut next = 0;
    while let Some(&k) = queue.get(next) {
        next += 1;
        for j in around(k) {
            if corners[j] == f32::MAX {
                corners[j] = corners[k];
                queue.push(j);
            }
        }
    }
    for _ in 0..60 {
        for k in 0..corners.len() {
            if !fixed[k] {
                let (sum, n) = around(k).fold((0., 0.), |(s, n), j| (s + corners[j], n + 1.));
                corners[k] = sum / n;
            }
        }
    }
    let cells: Vec<Corners> = cells
        .into_iter()
        .enumerate()
        .map(|(i, c)| {
            let (x, z) = (i % w, i / w);
            c.unwrap_or_else(|| {
                [
                    (z + 1) * cw + x,
                    (z + 1) * cw + x + 1,
                    z * cw + x + 1,
                    z * cw + x,
                ]
                .map(|k| corners[k])
            })
        })
        .collect();
    if let Some(i) =
        (0..w * h).find(|&i| ground(i) && !cells[i].iter().all(|y| (0. ..=HIGHEST).contains(y)))
    {
        return Err(format!(
            "Zone {}: ({}, {}) is out of range at {:?}",
            zone,
            i % w,
            i / w,
            cells[i]
        )
        .into());
    }
    let cave = rows
        .iter()
        .flatten()
        .any(|c| matches!(c.terrain(), CaveWall | CaveRim | CaveFloor));
    let solid = |x: i32, z: i32| {
        at(x, z).is_some_and(|i| kinds[i] == Kind::Rock && matches!(rows[i / w][i % w].terrain(), Cliff | UpperCliff))
    };
    let buried = (0..w * h)
        .map(|i| {
            let (x, z) = ((i % w) as i32, (i / w) as i32);
            (0..9).all(|k| solid(x + k % 3 - 1, z + k / 3 - 1))
        })
        .collect();
    Ok(Some(Arc::new(Field {
        buried,
        sand: rows.iter().flatten().map(|c| c.texture() == Some(btx::CAVE_SAND)).collect(),
        width: w,
        cells,
        kinds,
        corners,
        cave,
        terraces: painted,
    })))
}

/// Write the solved ground of every zone for `maps/relief.py`. Corners are
/// stored in half tiles, SW, SE, NE and NW, row by row.
pub fn export(plans: &BTreeMap<usize, Plan>, file: &Path) -> Result<()> {
    let zones: BTreeMap<_, _> = plans
        .iter()
        .filter_map(|(zone, plan)| {
            let ground = plan.ground.as_ref()?;
            let kinds: String = ground
                .tiles()
                .map(|i| match ground.field.kinds[i] {
                    Kind::Walk => '.',
                    Kind::Stairs => 'S',
                    Kind::Water => '~',
                    Kind::Ledge => 'v',
                    Kind::Block => 'o',
                    Kind::Rock => '#',
                    Kind::Terrace => 't',
                })
                .collect();
            let cells: Vec<_> = ground
                .tiles()
                .map(|i| ground.field.cells[i].map(|y| (y * 2.).round() as i32))
                .collect();
            Some((
                zone,
                serde_json::json!({
                    "name": plan.name, "width": ground.size[0], "kinds": kinds, "cells": cells,
                    "warps": plan.warps.iter().map(|w| w.at).collect::<Vec<_>>(),
                }),
            ))
        })
        .collect();
    save(file, &serde_json::to_vec(&zones)?)
}

impl Relief {
    /// Matrix index of each tile, row by row.
    fn tiles(&self) -> impl Iterator<Item = usize> + '_ {
        let ([ox, oz], [w, h], stride) = (self.origin, self.size, self.field.width);
        (oz..oz + h).flat_map(move |z| (ox..ox + w).map(move |x| z * stride + x))
    }

    /// Height at the centre of a tile.
    pub fn level(&self, x: usize, z: usize) -> f32 {
        self.field.level(self.origin[0] + x, self.origin[1] + z)
    }

    /// Normal and distance indices of the walking plane, for the game's grid.
    pub fn plane(&self, x: usize, z: usize) -> (u32, u32) {
        self.field.plane(self.origin[0] + x, self.origin[1] + z)
    }

    /// Lift a finished block. `origin` is its first tile on the shared map.
    pub fn apply(&self, mesh: &mut BTreeMap<String, Vec<mesh::Face>>, origin: [usize; 2]) {
        self.field.apply(mesh, origin);
    }

    pub fn range(&self) -> [f32; 2] {
        self.tiles()
            .flat_map(|i| self.field.cells[i])
            .fold([0., 0.], |[a, b], y| [f32::min(a, y), f32::max(b, y)])
    }

    /// Rows as seen from below the terraces, when the block holds any.
    pub fn lower_ground(&self, rows: &[Row], [ox, oz]: [usize; 2]) -> Option<Vec<Row>> {
        let width = self.field.width;
        let edges = || self.field.terraces.iter().map(|(i, [_, low])| (i % width, i / width, low));
        // An edge just across the seam runs on under the rock of this block.
        edges().find(|(x, z, _)| (ox..ox + 34).contains(&(x + 1)) && (oz..oz + 34).contains(&(z + 1)))?;
        let mut rows = rows.to_vec();
        for (x, z, low) in edges() {
            rows[z][x] = terrace(low);
        }
        Some(rows)
    }

    pub fn mark(&self, rows: &mut [Row]) {
        self.field.mark(rows, self.origin);
    }

    /// Ground next to water standing above it.
    pub fn high_banks(&self) -> Vec<([usize; 2], f32)> {
        let ([ox, oz], [w, h]) = (self.origin, self.size);
        self.field
            .high_banks()
            .into_iter()
            .filter(|([x, z], _)| (ox..ox + w).contains(x) && (oz..oz + h).contains(z))
            .map(|([x, z], gap)| ([x - ox, z - oz], gap))
            .collect()
    }
}

impl Field {
    /// Draw the edges of the terraces as such, no longer as rock.
    pub fn mark(&self, rows: &mut [Row], [ox, oz]: [usize; 2]) {
        for (z, row) in rows.iter_mut().enumerate() {
            for (x, cell) in row.iter_mut().enumerate() {
                let i = (oz + z) * self.width + ox + x;
                if let Some([high, _]) = self.terraces.get(&i) {
                    *cell = terrace(high);
                }
            }
        }
    }

    /// The zone's share of the map, unless it lies flat at the base level.
    pub fn zone(self: &Arc<Self>, plan: &Plan, origin: [usize; 2]) -> Option<Relief> {
        let zone = Relief {
            field: self.clone(),
            origin,
            size: [plan.width(), plan.rows.len()],
        };
        let raised = plan.relief.is_some()
            || zone.tiles().any(|i| {
                self.kinds[i] == Kind::Stairs || self.cells[i].iter().any(|y| y.abs() > 0.02)
            });
        raised.then_some(zone)
    }

    /// Height at the centre of a tile.
    fn level(&self, x: usize, z: usize) -> f32 {
        self.cells[z * self.width + x].iter().sum::<f32>() / 4.
    }

    fn flat(&self, i: usize) -> bool {
        !matches!(self.kinds[i], Kind::Rock | Kind::Terrace) && self.cells[i].iter().all(|&y| y == self.cells[i][0])
    }

    /// Normal and distance indices of the walking plane, for the game's grid.
    fn plane(&self, x: usize, z: usize) -> (u32, u32) {
        let i = z * self.width + x;
        let c = self.cells[i];
        let (px, pz) = ((x % 32) as f32 - 16., (z % 32) as f32 - 16.);
        let pick = |(table, first): (&[usize], i32), y: f32| {
            let k = ((y * 2.).round() as i32 - first).clamp(0, table.len() as i32 - 1);
            table[k as usize] as u32
        };
        // y = c - g·z for north, and the same along the three other axes.
        let slope = |g: f32, normals: [u32; 2], c: f32| {
            if g == 1. {
                (normals[0], pick((&FULL.0, FULL.1), c))
            } else {
                (normals[1], pick((&HALF.0, HALF.1), c))
            }
        };
        if !matches!(self.kinds[i], Kind::Walk | Kind::Stairs) || self.flat(i) {
            let y = self.level(x, z);
            return (0, pick((&FLAT.0, FLAT.1), y));
        }
        let (ew, ns) = (c[1] - c[0], c[3] - c[0]);
        if ns > 0. {
            slope(ns, [2, 10], c[0] + ns * (pz + 1.))
        } else if ns < 0. {
            slope(-ns, [4, 7], c[3] + ns * pz)
        } else if ew > 0. {
            slope(ew, [1, 8], c[0] - ew * px)
        } else {
            slope(-ew, [6, 9], c[0] - ew * px)
        }
    }

    fn cell(&self, x: f32, z: f32) -> Option<usize> {
        let (a, b) = (x.floor() as i32, z.floor() as i32);
        (a >= 0 && b >= 0 && a < self.width as i32)
            .then(|| b as usize * self.width + a as usize)
            .filter(|&i| i < self.cells.len())
    }

    fn height(&self, owner: Option<usize>, x: f32, z: f32) -> f32 {
        let deep = self.cells.len() / self.width;
        let (x, z) = (x.clamp(0., self.width as f32), z.clamp(0., deep as f32));
        let blend = |[sw, se, ne, nw]: Corners, u: f32, v: f32| {
            (sw * (1. - u) + se * u) * v + (nw * (1. - u) + ne * u) * (1. - v)
        };
        match owner {
            Some(i) if self.kinds[i] != Kind::Rock => {
                let (u, v) = (x - (i % self.width) as f32, z - (i / self.width) as f32);
                blend(self.cells[i], u.clamp(0., 1.), v.clamp(0., 1.))
            }
            // Rock overhangs its tile. Read the shared surface where it is.
            _ => {
                let a = (x.floor() as usize).min(self.width - 1);
                let b = (z.floor() as usize).min(deep - 1);
                let cw = self.width + 1;
                let c = [
                    (b + 1) * cw + a,
                    (b + 1) * cw + a + 1,
                    b * cw + a + 1,
                    b * cw + a,
                ]
                .map(|k| self.corners[k]);
                blend(c, x - a as f32, z - b as f32)
            }
        }
    }

    /// Cut a strip crossing several tiles wherever the ground changes level.
    fn cuts(&self, p: &[[f32; 3]; 4]) -> Vec<f32> {
        let (a, b) = (p[0][0].min(p[1][0]), p[0][0].max(p[1][0]));
        let level = p.iter().all(|q| q[1] == p[0][1]) && p[0][0] == p[3][0] && p[1][0] == p[2][0];
        if !level || b - a <= 1.01 || p[0][0] > p[1][0] {
            return vec![0., 1.];
        }
        let z = (p[0][2] + p[3][2]) / 2.;
        let mut out = vec![0.];
        let mut x = a.floor() + 1.;
        while x < b - 0.001 {
            let (l, r) = (self.cell(x - 0.5, z), self.cell(x + 0.5, z));
            let same = match (l, r) {
                (Some(l), Some(r)) => {
                    self.flat(l)
                        && self.flat(r)
                        && self.cells[l][0] == self.cells[r][0]
                        && self.kinds[l] != Kind::Stairs
                        && self.kinds[r] != Kind::Stairs
                }
                _ => false,
            };
            if !same {
                out.push((x - a) / (b - a));
            }
            x += 1.;
        }
        out.push(1.);
        out
    }

    /// Lift a finished block. `origin` is its first tile.
    fn apply(&self, mesh: &mut BTreeMap<String, Vec<mesh::Face>>, origin: [usize; 2]) {
        let [ox, oz] = origin.map(|v| v as f32);
        let mut rocks: Vec<(String, mesh::Face)> = Vec::new();
        let edged = (0..32 * 32)
            .map(|k| (origin[1] + k / 32) * self.width + origin[0] + k % 32)
            .any(|i| self.kinds.get(i) == Some(&Kind::Terrace));
        for (material, faces) in mesh.iter_mut() {
            let foot = material.starts_with(FOOT_LAYER);
            let sand = material == btx::CAVE_SAND;
            let mut lifted = Vec::with_capacity(faces.len());
            for (mut p, uv) in faces.drain(..) {
                for q in &mut p {
                    q[0] += ox;
                    q[2] += oz;
                }
                let cuts = self.cuts(&p);
                for pair in cuts.windows(2) {
                    let (s, t) = (pair[0], pair[1]);
                    let mix = |a: f32, b: f32, k: f32| a + (b - a) * k;
                    let point =
                        |i: usize, j: usize, k: f32| [0, 1, 2].map(|n| mix(p[i][n], p[j][n], k));
                    let texel =
                        |i: usize, j: usize, k: f32| [0, 1].map(|n| mix(uv[i][n], uv[j][n], k));
                    let mut q = [
                        point(0, 1, s),
                        point(0, 1, t),
                        point(3, 2, t),
                        point(3, 2, s),
                    ];
                    let uv = [
                        texel(0, 1, s),
                        texel(0, 1, t),
                        texel(3, 2, t),
                        texel(3, 2, s),
                    ];
                    let mean = |n: usize| q.iter().map(|v| v[n]).sum::<f32>() / 4.;
                    let owner = self.cell(mean(0), mean(2));
                    if owner.is_some_and(|i| self.kinds[i] == Kind::Stairs) {
                        continue;
                    }
                    // Terraces weigh on the field loader. Nobody sees the
                    // ground deep under a massif, so leave it out there.
                    if edged && owner.is_some_and(|i| self.buried[i]) && q.iter().all(|v| v[1].abs() < 0.1) {
                        continue;
                    }
                    if let Some(i) = owner.filter(|&i| {
                        ((self.kinds[i] == Kind::Terrace && !self.bank(i)) || self.joint(i))
                            && q.iter().all(|v| v[1].abs() < 0.1)
                    }) {
                        self.shelf(i, foot, &q, &uv, [ox, oz], &mut lifted);
                        continue;
                    }
                    if foot {
                        continue;
                    }
                    // A beach whose sand stands above the water drops to it by a
                    // band of rock, round where the shore is.
                    let mut uv = uv;
                    let mut material = None;
                    if sand {
                        let tops = q.map(|v| if v[1].abs() < 0.01 { self.high_sand(owner, v[0], v[2]) } else { 0. });
                        for (v, top) in q.iter_mut().zip(tops) {
                            v[1] += top;
                        }
                        let flat = tops.iter().all(|&t| t > 0.);
                        if !flat && tops.iter().any(|&t| t > 0.) {
                            material = Some(mesh::CLIFF_FACE);
                            for (k, t) in uv.iter_mut().enumerate() {
                                let other = 3 - k;
                                let run = (0..3).map(|n| (q[k][n] - q[other][n]).powi(2)).sum::<f32>().sqrt();
                                // The sand lies in the last patch of its sheet.
                                *t = [t[0] - 48., if k < 2 { run * 24. } else { 0. }];
                            }
                        }
                    }
                    let wall = q[0][1].abs() + q[1][1].abs() < 0.01 && q[2][1].min(q[3][1]) > 0.5;
                    for v in &mut q {
                        v[1] += self.height(owner, v[0], v[2]);
                        v[0] -= ox;
                        v[2] -= oz;
                    }
                    // The rock beside a terrace edge reaches the lower ground.
                    if let Some(i) = owner.filter(|&i| wall && self.joint(i)) {
                        let low = steps_of(&self.cells[i]).0[0];
                        if q[0][1].max(q[1][1]) - low > 0.02 {
                            let foot = [0, 1].map(|k| [q[k][0], low.min(q[k][1]), q[k][2]]);
                            let deep = [0, 1].map(|k| {
                                let rate = (uv[k][1] - uv[3 - k][1]) / (q[3 - k][1] - q[k][1]);
                                [uv[k][0], uv[k][1] + rate * (q[k][1] - foot[k][1])]
                            });
                            lifted.push(([foot[0], foot[1], q[1], q[0]], [deep[0], deep[1], uv[1], uv[0]]));
                        }
                    }
                    match material {
                        Some(name) => rocks.push((name.to_string(), (q, uv))),
                        None => lifted.push((q, uv)),
                    }
                }
            }
            *faces = lifted;
        }
        let feet: Vec<_> = mesh.keys().filter(|k| k.starts_with(FOOT_LAYER)).cloned().collect();
        for name in feet {
            let faces = mesh.remove(&name).unwrap();
            mesh.entry(name[FOOT_LAYER.len()..].into()).or_default().extend(faces);
        }
        for (name, face) in rocks {
            mesh.entry(name).or_default().push(face);
        }
        for z in origin[1]..origin[1] + 32 {
            for x in origin[0]..origin[0] + 32 {
                self.steps(mesh, x, z, [ox, oz]);
                self.cliff_edge(mesh, x, z, [ox, oz]);
                self.skirts(mesh, x, z, [ox, oz]);
            }
        }
        mesh.retain(|_, faces| !faces.is_empty());
    }

    // Each step shows one period of the step texture: light tread, dark riser.
    fn steps(
        &self,
        mesh: &mut BTreeMap<String, Vec<mesh::Face>>,
        x: usize,
        z: usize,
        [ox, oz]: [f32; 2],
    ) {
        let i = z * self.width + x;
        if self.kinds[i] != Kind::Stairs {
            return;
        }
        let stairs = |x: usize| x < self.width && self.kinds[z * self.width + x] == Kind::Stairs;
        // Columns 0 and 1 hold the edge of a flight. Mirror them on the right.
        let [u, v] = if x == 0 || !stairs(x - 1) {
            [0., 16.]
        } else if !stairs(x + 1) {
            [16., 0.]
        } else {
            [16., 32.]
        };
        let (base, rise) = (self.cells[i][0], self.cells[i][3] - self.cells[i][0]);
        let (l, r) = (x as f32 - ox, x as f32 + 1. - ox);
        let south = z as f32 + 1. - oz;
        let faces = mesh.entry(mesh::STEP.into()).or_default();
        for step in 0..4 {
            let k = step as f32 / 4.;
            let (low, high) = (base + k * rise, base + (k + 0.25) * rise);
            let (front, back) = (south - k, south - k - 0.25);
            let foot = 5. + rise * 4.;
            faces.push((
                [
                    [l, low, front],
                    [r, low, front],
                    [r, high, front],
                    [l, high, front],
                ],
                [[u, foot], [v, foot], [v, 5.], [u, 5.]],
            ));
            faces.push((
                [
                    [l, high, front],
                    [r, high, front],
                    [r, high, back],
                    [l, high, back],
                ],
                [[u, 5.], [v, 5.], [v, 1.], [u, 1.]],
            ));
        }
    }

    /// How far the nearest sand stands above the water of this tile.
    fn high_sand(&self, owner: Option<usize>, x: f32, z: f32) -> f32 {
        let Some(i) = owner.filter(|&i| self.kinds[i] == Kind::Water) else { return 0. };
        let (a, b) = ((i % self.width) as i32, (i / self.width) as i32);
        let deep = (self.cells.len() / self.width) as i32;
        (0..9)
            .map(|k| (a + k % 3 - 1, b + k / 3 - 1))
            .filter(|&(u, v)| u >= 0 && v >= 0 && u < self.width as i32 && v < deep)
            .map(|(u, v)| (v as usize * self.width + u as usize, u as f32, v as f32))
            .filter(|&(j, _, _)| (self.sand[j] || self.kinds[j] == Kind::Terrace) && self.kinds[j] != Kind::Water)
            .map(|(j, u, v)| {
                let (near_x, near_z) = (x.clamp(u, u + 1.), z.clamp(v, v + 1.));
                ((x - near_x).hypot(z - near_z), self.height(Some(j), near_x, near_z) - self.cells[i][0])
            })
            .min_by(|p, q| p.0.total_cmp(&q.0).then(q.1.total_cmp(&p.1)))
            .map_or(0., |(_, top)| if top > 0.1 { top } else { 0. })
    }

    fn beside(&self, i: usize, side: Side) -> Option<(usize, Side)> {
        let (dx, dz, _, back) = *SIDES.iter().find(|s| s.2 == side)?;
        let (x, z) = ((i % self.width) as i32 + dx, (i / self.width) as i32 + dz);
        (x >= 0 && z >= 0 && x < self.width as i32)
            .then(|| (z as usize * self.width + x as usize, back))
            .filter(|(j, _)| *j < self.cells.len())
    }

    /// Corners of an edge above its drop. Where the lower ground slopes along a
    /// straight edge, the high end of that slope still lies below the drop.
    fn above(&self, i: usize) -> [bool; 4] {
        let c = &self.cells[i];
        let ([low, high], mut up) = steps_of(c);
        let Some(k) = (0..4).find(|&k| {
            up.iter().filter(|u| **u).count() == 3
                && up[k]
                && up[(k + 2) % 4]
                && c[k] - low < high - c[k] + 0.01
                && (0..4).all(|n| n == k || !up[n] || c[n] == high)
        }) else {
            return up;
        };
        // The side towards the lowest corner, then the one towards the top.
        let foot = (0..4).find(|&n| !up[n]);
        let edged = |low: bool| {
            SIDES.iter().any(|&(_, _, side, _)| {
                let ends = edge(&[0., 1., 2., 3.], side).map(|n| Some(n as usize));
                ends.contains(&Some(k))
                    && ends.contains(&foot) == low
                    && self.beside(i, side).is_some_and(|(j, _)| self.kinds[j] == Kind::Terrace)
            })
        };
        // An edge that only carries on from the foot makes it a true corner.
        up[k] = edged(true) && !edged(false);
        up
    }

    /// Whether the rock face of an edge crosses this side of its tile.
    fn split(&self, i: usize, side: Side) -> bool {
        let up = self.above(i);
        let [a, b] = edge(&up.map(|u| if u { 1. } else { 0. }), side);
        a != b
    }

    /// Rock where the edge of a terrace runs into a massif. Its bevelled
    /// corner leaves some ground in view, so the edge carries on below it.
    fn joint(&self, i: usize) -> bool {
        self.kinds[i] == Kind::Rock
            && ribs(&self.cells[i]).is_some()
            && SIDES.iter().any(|&(_, _, side, back)| {
                self.split(i, side)
                    && self.beside(i, side).is_some_and(|(j, _)| {
                        self.kinds[j] == Kind::Terrace && self.split(j, back)
                    })
            })
    }

    /// Whether an edge dies away on this side, into ground that slopes too.
    fn fades(&self, i: usize, side: Side) -> bool {
        self.kinds[i] == Kind::Terrace
            && self.split(i, side)
            && self.beside(i, side).is_some_and(|(j, back)| match self.kinds[j] {
                Kind::Rock | Kind::Stairs => false,
                Kind::Terrace => !self.split(j, back),
                _ => {
                    let ([a, b], [c, d]) = (edge(&self.cells[i], side), edge(&self.cells[j], back));
                    (a - b) * (c - d) > 0.05
                }
            })
    }

    /// An edge that dies away at both ends of one tile is only a steep bank.
    fn bank(&self, i: usize) -> bool {
        let mut ends = SIDES.iter().map(|s| s.2).filter(|&side| self.split(i, side)).peekable();
        ends.peek().is_some() && ends.all(|side| self.fades(i, side))
    }

    /// Lines across an edge, drawn together at mid-height where it dies away.
    fn lines(&self, i: usize) -> Vec<[[f32; 3]; 4]> {
        if self.bank(i) {
            return Vec::new();
        }
        let mut lines = ribs_above(&self.cells[i], self.above(i)).unwrap_or_default();
        let last = lines.len().saturating_sub(1);
        for k in [0, last] {
            let Some(line) = lines.get_mut(k) else { break };
            let (s, e) = (line[0], line[3]);
            let side = match (s[0] == e[0], s[0] > 0.5, s[1] > 0.5) {
                (true, true, _) => Side::East,
                (true, false, _) => Side::West,
                (false, _, true) => Side::South,
                (false, _, false) => Side::North,
            };
            if self.fades(i, side) {
                let middle = [0, 1, 2].map(|n| (s[n] + e[n]) / 2.);
                *line = [s, middle, middle, e];
            }
        }
        lines
    }

    // Cut the ground of a terrace edge at the rim and at the foot of its face.
    fn shelf(
        &self,
        i: usize,
        foot: bool,
        q: &[[f32; 3]; 4],
        uv: &[[f32; 2]; 4],
        [ox, oz]: [f32; 2],
        out: &mut Vec<mesh::Face>,
    ) {
        let (x, z) = ((i % self.width) as f32, (i / self.width) as f32);
        // Barycentric weights over each half carry the folded path corners.
        // Everything else is cut in one piece, to spare the field loader.
        let gap = |n: usize, v: &dyn Fn(usize, usize) -> f32| {
            (v(0, n) - v(1, n) + v(2, n) - v(3, n)).abs() > 0.01
        };
        let folded = [0, 2].iter().any(|&n| gap(n, &|k, n| q[k][n]))
            || [0, 1].iter().any(|&n| gap(n, &|k, n| uv[k][n]));
        let halves: &[[usize; 3]] = if folded { &[[0, 1, 2], [0, 2, 3]] } else { &[[0, 1, 2]] };
        for &half in halves {
            let [a, b, c] = half.map(|k| [q[k][0], q[k][2]]);
            let area = |a: [f32; 2], b: [f32; 2], c: [f32; 2]| {
                (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
            };
            let whole = area(a, b, c);
            if whole.abs() < 0.0001 {
                continue;
            }
            for pair in self.lines(i).windows(2) {
                let from = if foot { 2 } else { 0 };
                let ring = [pair[0][from], pair[1][from], pair[1][from + 1], pair[0][from + 1]]
                    .map(|[u, v, y]| [x + u, z + v, y]);
                let rise = |[a, b, c]: [[f32; 3]; 3], p: [f32; 2]| {
                    let [u, v, t] = [a, b, c].map(|p| [p[0], p[1]]);
                    (area(v, t, p) * a[2] + area(t, u, p) * b[2] + area(u, v, p) * c[2]) / area(u, v, t)
                };
                // An even plane is cut in one piece, a twisted one in two.
                let halves = [[ring[0], ring[1], ring[2]], [ring[0], ring[2], ring[3]]];
                let solid: Vec<_> = halves
                    .into_iter()
                    .filter(|h| area([h[0][0], h[0][1]], [h[1][0], h[1][1]], [h[2][0], h[2][1]]).abs() > 0.0001)
                    .collect();
                let even = solid.first().is_some_and(|h| ring.iter().all(|p| (rise(*h, [p[0], p[1]]) - p[2]).abs() < 0.001));
                let pieces: Vec<(Vec<[f32; 3]>, [[f32; 3]; 3])> = if even {
                    vec![(ring.into(), solid[0])]
                } else {
                    solid.into_iter().map(|h| (h.into(), h)).collect()
                };
                for (piece, plane) in pieces {
                    let lift = |p: [f32; 2]| rise(plane, p);
                    let mut shape: Vec<[f32; 2]> = piece.iter().map(|p| [p[0], p[1]]).collect();
                    let d = [q[3][0], q[3][2]];
                    let sides = if folded {
                        vec![(a, b), (b, c), (c, a)]
                    } else {
                        vec![(a, b), (b, c), (c, d), (d, a)]
                    };
                    for (s, t) in sides {
                        let side = |p: [f32; 2]| area(s, t, p) * whole.signum();
                        let mut next = Vec::new();
                        for k in 0..shape.len() {
                            let (p, r) = (shape[k], shape[(k + 1) % shape.len()]);
                            let (d, e) = (side(p), side(r));
                            if d >= -0.00001 {
                                next.push(p);
                            }
                            if (d > 0.00001 && e < -0.00001) || (d < -0.00001 && e > 0.00001) {
                                next.push([0, 1].map(|n| p[n] + (r[n] - p[n]) * d / (d - e)));
                            }
                        }
                        shape = next;
                    }
                    shape.dedup_by(|p, r| (p[0] - r[0]).abs() + (p[1] - r[1]).abs() < 0.001);
                    while shape.len() > 1 && {
                        let (p, r) = (shape[0], shape[shape.len() - 1]);
                        (p[0] - r[0]).abs() + (p[1] - r[1]).abs() < 0.001
                    } {
                        shape.pop();
                    }
                    let mut k = 1;
                    while k + 1 < shape.len() {
                        let last = (k + 2).min(shape.len() - 1);
                        let points = [shape[0], shape[k], shape[k + 1], shape[last]];
                        k += 2;
                        let texels = points.map(|p| {
                            let w = [area(b, c, p), area(c, a, p), area(a, b, p)].map(|v| v / whole);
                            [0, 1].map(|n| (0..3).map(|m| w[m] * uv[half[m]][n]).sum::<f32>())
                        });
                        out.push(facing_up(points.map(|p| [p[0] - ox, q[0][1] + lift(p), p[1] - oz]), texels));
                    }
                }
            }
        }
    }

    fn cliff_edge(
        &self,
        mesh: &mut BTreeMap<String, Vec<mesh::Face>>,
        x: usize,
        z: usize,
        [ox, oz]: [f32; 2],
    ) {
        let i = z * self.width + x;
        if self.kinds[i] != Kind::Terrace && !self.joint(i) {
            return;
        }
        let lines = self.lines(i);
        if lines.is_empty() {
            return;
        }
        let start = ((x + z) % 2) as f32 * 16.;
        let count = (lines.len() - 1) as f32;
        let at = |[u, v, y]: [f32; 3]| [x as f32 + u - ox, y, z as f32 + v - oz];
        let faces = mesh.entry(mesh::CLIFF_FACE.into()).or_default();
        for (k, pair) in lines.windows(2).enumerate() {
            let [u, v] = [k, k + 1].map(|k| start + k as f32 * 16. / count);
            let drop = [0, 1].map(|k| {
                let [_, a, b, _] = pair[k];
                (a[2] - b[2]).hypot(a[0] - b[0]).hypot(a[1] - b[1]) * 24.
            });
            faces.push(facing_up(
                [at(pair[0][2]), at(pair[1][2]), at(pair[1][1]), at(pair[0][1])],
                [[u, drop[0]], [v, drop[1]], [v, 0.], [u, 0.]],
            ));
        }
    }

    /// Height along one side of a tile, west to east or south to north.
    fn profile(&self, i: usize, side: Side) -> Vec<[f32; 2]> {
        let [a, b] = edge(&self.cells[i], side);
        let edged = self.kinds[i] == Kind::Terrace || self.joint(i);
        if edged && self.split(i, side) && !self.fades(i, side) {
            let (s, t) = if a > b { (RIM, FOOT) } else { (1. - FOOT, 1. - RIM) };
            vec![[0., a], [s, a], [t, b], [1., b]]
        } else {
            vec![[0., a], [1., b]]
        }
    }

    // Close the drop between two neighbours that do not share an edge height.
    fn skirts(
        &self,
        mesh: &mut BTreeMap<String, Vec<mesh::Face>>,
        x: usize,
        z: usize,
        [ox, oz]: [f32; 2],
    ) {
        let i = z * self.width + x;
        let deep = self.cells.len() / self.width;
        for (dx, dz, side, back) in SIDES {
            let (a, b) = (x as i32 + dx, z as i32 + dz);
            if a < 0 || b < 0 || a >= self.width as i32 || b >= deep as i32 {
                continue;
            }
            let j = b as usize * self.width + a as usize;
            let (mut high, low) = (self.profile(i, side), self.profile(j, back));
            if self.kinds[i] == Kind::Stairs && matches!(side, Side::East | Side::West) {
                // Reach the nose of each step, above the slope they stand for.
                let [a, b] = edge(&self.cells[i], side);
                if self.kinds[j] != Kind::Stairs {
                    high = vec![[0., a + (b - a) / 4.], [0.75, b], [1., b]];
                }
            }
            let read = |line: &[[f32; 2]], s: f32| {
                let k = line.windows(2).position(|p| s <= p[1][0]).unwrap_or(line.len() - 2);
                let [[a, y], [b, w]] = [line[k], line[k + 1]];
                y + (w - y) * (s - a) / (b - a)
            };
            let mut marks: Vec<f32> = high.iter().chain(&low).map(|p| p[0]).collect();
            marks.sort_by(f32::total_cmp);
            marks.dedup();
            let ends = match side {
                Side::North => [[x + 1, z], [x, z]],
                Side::South => [[x, z + 1], [x + 1, z + 1]],
                Side::East => [[x + 1, z + 1], [x + 1, z]],
                Side::West => [[x, z], [x, z + 1]],
            };
            let flip = matches!(side, Side::North | Side::West);
            let point = |s: f32, y: f32| {
                let [a, b] = [0, 1].map(|n| ends[0][n] as f32 + (ends[1][n] as f32 - ends[0][n] as f32) * s);
                [a - ox, y, b - oz]
            };
            let start = ((x + z) % 2) as f32 * 16.;
            let (material, density) = if self.cave {
                (mesh::ROCK_FACE, 16.)
            } else {
                (mesh::CLIFF_FACE, 24.)
            };
            for pair in marks.windows(2) {
                let span = if flip { [pair[1], pair[0]] } else { [pair[0], pair[1]] };
                let (top, foot) = (span.map(|s| read(&high, s)), span.map(|s| read(&low, s)));
                if top[0] - foot[0] < 0.02 && top[1] - foot[1] < 0.02 {
                    continue;
                }
                let [s, t] = if flip { span.map(|s| 1. - s) } else { span };
                let v = |k: usize| (top[k] - foot[k]).max(0.) * density;
                mesh.entry(material.into()).or_default().push((
                    [
                        point(s, foot[0].min(top[0])),
                        point(t, foot[1].min(top[1])),
                        point(t, top[1]),
                        point(s, top[0]),
                    ],
                    [
                        [start + s * 16., v(0)],
                        [start + t * 16., v(1)],
                        [start + t * 16., 0.],
                        [start + s * 16., 0.],
                    ],
                ));
            }
        }
    }

    /// Ground next to water standing above it.
    fn high_banks(&self) -> Vec<([usize; 2], f32)> {
        let mut out = Vec::new();
        for (i, cell) in self.cells.iter().enumerate() {
            let (x, z) = ((i % self.width) as i32, (i / self.width) as i32);
            if !matches!(self.kinds[i], Kind::Walk | Kind::Stairs) {
                continue;
            }
            for (dx, dz, side, back) in SIDES {
                let (a, b) = (x + dx, z + dz);
                if a < 0 || b < 0 || a >= self.width as i32 {
                    continue;
                }
                let j = b as usize * self.width + a as usize;
                if j < self.cells.len() && self.kinds[j] == Kind::Water {
                    let gap = edge(cell, side)[0].max(edge(cell, side)[1])
                        - edge(&self.cells[j], back)[0];
                    if gap > 0. {
                        out.push(([x as usize, z as usize], gap));
                    }
                }
            }
        }
        out
    }
}

#[test]
fn pier_stairs_join_the_town_and_move_the_walking_plane() {
    let file = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans/sevii-island-1.json");
    let plan = read_plans(&file).unwrap().remove(&810).unwrap();
    let ground = solve(&plan, &plan.validate().unwrap()).unwrap().unwrap();
    for x in 19..=21 {
        assert_eq!(ground.level(x, 145), 0.);
        assert_eq!(ground.level(x, 144), 0.5);
        assert_eq!(ground.level(x, 143), 1.);
        assert_eq!(ground.plane(x, 145), (0, 0));
        assert_eq!(ground.plane(x, 144).0, 2);
        assert_eq!(ground.plane(x, 143), (0, 14));
    }
}

#[test]
fn stairs_cannot_end_in_a_flat_loop() {
    let mut plan = Plan::blank();
    plan.rows[5][6] = Cell::Auto(Stairs);
    assert!(solve(&plan, &vec![false; 32 * 32]).is_err());
}

#[test]
fn kindle_road_grass_and_stairs_reach_the_same_landing() {
    let file = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans/sevii-island-1.json");
    let plan = read_plans(&file).unwrap().remove(&810).unwrap();
    let ground = solve(&plan, &plan.validate().unwrap()).unwrap().unwrap();
    for x in 39..=41 {
        assert_eq!(ground.level(x, 95), 0.);
        assert_eq!(ground.level(x, 94), 0.25);
        assert_eq!(ground.level(x, 93), 0.75);
        assert_eq!(ground.plane(x, 94).0, 10);
        assert_eq!(ground.plane(x, 93).0, 10);
    }
    for x in 44..=45 {
        assert_eq!(ground.level(x, 95), 0.);
        assert_eq!(ground.level(x, 94), 0.5);
        assert_eq!(ground.level(x, 93), 1.);
    }
    for x in (39..=41).chain(43..=48) {
        assert_eq!(ground.level(x, 92), 1.);
    }
    // Follow the ridge around the rocks until the path descends to the spa.
    for (x, start, end) in [(44, 85, 92), (41, 77, 85), (43, 76, 77), (45, 72, 76)] {
        for z in start..=end {
            assert_eq!(ground.level(x, z), 1., "at ({x}, {z})");
        }
    }
    assert_eq!(ground.level(45, 71), 0.75);
    assert_eq!(ground.level(45, 70), 0.25);
    assert_eq!(ground.level(45, 69), 0.);
    // The eastern beach has a separate descent, falling as X increases.
    assert_eq!(ground.level(48, 87), 1.);
    assert_eq!(ground.plane(49, 87).0, 6);
    assert_eq!(ground.level(50, 87), 0.);
}

#[test]
fn thin_cliff_between_two_levels_becomes_a_terrace() {
    let mut plan = Plan::blank();
    for x in 0..32 {
        plan.rows[10][x] = Cell::Auto(Cliff);
        plan.rows[20][x] = Cell::Auto(Cliff);
        plan.rows[21][x] = Cell::Auto(Cliff);
    }
    // One flight beside each cliff, and a spur with the same ground all round.
    plan.rows[10][5] = Cell::Auto(Stairs);
    plan.rows[20][5] = Cell::Auto(Stairs);
    plan.rows[21][5] = Cell::Auto(Stairs);
    for z in 14..17 {
        plan.rows[z][12] = Cell::Auto(Cliff);
    }
    let blocked = plan.validate().unwrap();
    let ground = solve(&plan, &blocked).unwrap().unwrap();
    let cell = |x: usize, z: usize| ground.field.cells[z * 32 + x];
    // The edge joins the upper ground to the lower one, half a tile per row.
    assert_eq!(cell(15, 10), [1., 1., 1.5, 1.5]);
    assert_eq!(cell(15, 20), [0.5, 0.5, 1., 1.]);
    assert_eq!(cell(15, 21), [0., 0., 0.5, 0.5]);
    assert!(ground.field.kinds[15 * 32 + 12] == Kind::Rock);
    // It stays closed to the player.
    assert!(blocked[10 * 32 + 15]);
    ground.mark(&mut plan.rows);
    assert_eq!(plan.rows[10][15].terrain(), Terrace);
    assert_eq!(plan.rows[15][12].terrain(), Cliff);
}

#[test]
fn edge_stays_straight_beside_a_sloping_foot() {
    let mut plan = Plan::blank();
    // The west stands one tile up, by a flight at the north end of the edge.
    for z in 4..20 {
        plan.rows[z][10] = Cell::Auto(Cliff);
    }
    for x in 0..10 {
        plan.rows[20][x] = Cell::Auto(Cliff);
    }
    plan.relief = serde_json::from_str(
        r#"{"slopes": [{"bounds": [0, 3, 32, 1], "up": "north", "rise": 0.5},
            {"bounds": [11, 10, 21, 1], "up": "north", "rise": 0.5}]}"#,
    )
    .unwrap();
    let field = solve(&plan, &plan.validate().unwrap()).unwrap().unwrap().field;
    let at = |z: usize| z * 32 + 10;
    assert_eq!(field.above(at(12)), [true, false, false, true]);
    // Two straight ends meet beside the slope, so the face goes on.
    assert!(!field.fades(at(11), Side::North));
    assert_eq!(field.lines(at(11)).len(), 2);
}

#[test]
fn bank_raises_a_wood_behind_its_edge() {
    let mut plan = Plan::blank();
    for x in 10..20 {
        plan.rows[12][x] = Cell::Auto(Cliff);
        for z in 6..12 {
            plan.rows[z][x] = Cell::Auto(Fence);
        }
    }
    plan.relief = serde_json::from_str(
        r#"{"banks": [{"bounds": [10, 6, 10, 6], "rise": 1, "fade": ["north", "west", "east"]}]}"#,
    )
    .unwrap();
    let ground = solve(&plan, &plan.validate().unwrap()).unwrap().unwrap();
    let cell = |x: usize, z: usize| ground.field.cells[z * 32 + x];
    // Level inside, back to the ground on three sides, a terrace on the fourth.
    assert_eq!(cell(15, 10), [1.; 4]);
    assert_eq!(cell(15, 6), [0.5, 0.5, 0., 0.]);
    assert_eq!(cell(10, 6), [0., 0.5, 0., 0.]);
    assert_eq!(cell(15, 12), [0., 0., 1., 1.]);
    assert!(ground.field.kinds[12 * 32 + 15] == Kind::Terrace);
    // Nobody may stand on it.
    plan.rows[8][15] = Cell::Auto(Grass);
    let open = vec![false; 32 * 32];
    assert!(solve(&plan, &open).is_err());
}

#[test]
fn terrace_corners_meet_the_straight_edges() {
    // A straight side cuts its ends where the fan of a corner does.
    let straight = ribs(&[0., 0., 1., 1.]).unwrap();
    for (corner, side) in [([0., 0., 0., 1.], 4), ([0., 1., 1., 1.], 4)] {
        let fan = ribs(&corner).unwrap();
        assert_eq!(fan.len(), 5);
        for end in [&fan[0], &fan[side]] {
            let run = |a: [f32; 3], b: [f32; 3]| (a[0] - b[0]).hypot(a[1] - b[1]);
            assert!((run(end[0], end[1]) - RIM).abs() < 0.001);
            assert!((run(end[0], end[2]) - FOOT).abs() < 0.001);
        }
    }
    assert_eq!(straight.len(), 2);
    // Level ground and two opposite corners keep their rock.
    assert!(ribs(&[1.; 4]).is_none() && ribs(&[0., 1., 0., 1.]).is_none());
}

#[test]
fn terrace_ends_fade_into_slopes_and_run_under_rock() {
    let mut plan = Plan::blank();
    for x in 0..32 {
        plan.rows[10][x] = Cell::Auto(Cliff);
    }
    // A slope opens the edge at one end, a massif closes it at the other.
    plan.rows[10][5] = Cell::Auto(Grass);
    for (x, z) in (20..32).flat_map(|x| (8..13).map(move |z| (x, z))) {
        plan.rows[z][x] = Cell::Auto(Cliff);
    }
    plan.relief = serde_json::from_str(r#"{"slopes": [{"bounds": [5, 10, 1, 1], "up": "north", "rise": 1}]}"#).unwrap();
    let blocked = plan.validate().unwrap();
    let field = solve(&plan, &blocked).unwrap().unwrap().field;
    let at = |x: usize| 10 * 32 + x;
    assert!(field.fades(at(4), Side::East) && field.fades(at(6), Side::West));
    assert!(!field.fades(at(8), Side::West) && !field.fades(at(19), Side::East));
    // The face closes to a point halfway up, on the line of the slope.
    let tip = field.lines(at(4)).into_iter().find(|l| l[0][0] == 1.).unwrap();
    assert_eq!(tip[1], tip[2]);
    assert_eq!(field.profile(at(4), Side::East), field.profile(at(5), Side::West));
    assert!(field.joint(at(20)) && !field.joint(at(21)));
    assert_eq!(field.profile(at(19), Side::East), field.profile(at(20), Side::West));
}

#[test]
fn high_sand_drops_to_the_water_by_a_round_band_of_rock() {
    let mut plan = Plan::blank();
    let sand = || Cell::Painted { terrain: Grass, texture: btx::CAVE_SAND.into() };
    for (x, z) in (0..32).flat_map(|x| (0..32).map(move |z| (x, z))) {
        plan.rows[z][x] = if x < 24 { sand() } else { Cell::Auto(Water) };
    }
    // The north stands one tile above the south, which holds the water.
    for x in 0..24 {
        plan.rows[16][x] = Cell::Auto(if x == 4 { Stairs } else { Cliff });
    }
    plan.relief = serde_json::from_str(r#"{"flights": [{"at": [4, 16], "rise": 1}]}"#).unwrap();
    plan.spawn = [12, 24];
    let blocked = plan.validate().unwrap();
    let field = solve(&plan, &blocked).unwrap().unwrap().field;
    let water = |z: usize| Some(z * 32 + 24);
    assert_eq!(field.high_sand(water(5), 24., 5.5), 1.);
    assert_eq!(field.high_sand(water(25), 24., 25.5), 0.);
    // Land never moves.
    assert_eq!(field.high_sand(Some(5 * 32 + 23), 24., 5.5), 0.);
}
