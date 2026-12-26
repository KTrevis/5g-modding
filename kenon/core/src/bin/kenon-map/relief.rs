//! Real ground levels for outdoor maps and caves. Each `stairs` cell climbs one
//! level northward. The solver floods the walkable ground from flight to flight,
//! seats buildings and trees on the level around them and lets cliffs, which
//! nobody walks on, join the levels on both sides.
use super::*;

/// Planes of the game's distance table (overlay 21), by half tile of height.
/// A block is 32 tiles wide and centred, hence the negative intercepts.
const FLAT: ([usize; 25], i32) = (
    [
        114, 1, 4, 24, 0, 120, 14, 111, 35, 565, 463, 175, 102, 577, 406, 226, 101, 346, 586, 280,
        278, 54, 98, 366, 260,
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
    Block,
    Rock,
}

pub struct Relief {
    width: usize,
    cells: Vec<Corners>,
    kinds: Vec<Kind>,
    corners: Vec<f32>,
    cave: bool,
}

fn climb(up: Side, rise: f32) -> Corners {
    match up {
        Side::North => [0., 0., rise, rise],
        Side::South => [rise, rise, 0., 0.],
        Side::East => [0., rise, rise, 0.],
        Side::West => [rise, 0., 0., rise],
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

pub fn solve(plan: &Plan, blocked: &[bool]) -> Result<Option<Relief>> {
    let has = plan.rows.iter().flatten().any(|c| c.terrain() == Stairs);
    if !has {
        return if plan.relief.is_some() {
            Err(format!("Zone {}: relief without stairs", plan.zone).into())
        } else {
            Ok(None)
        };
    }
    if plan.room.is_some()
        || !plan.north_flights.is_empty()
        || !plan.scenery.is_empty()
        || plan.forest_edges
        || plan.pass_margin.is_some()
        || plan.north.is_some()
        || plan.south.is_some()
        || plan.west.is_some()
        || plan.rows.iter().flatten().any(|c| {
            matches!(
                c.terrain(),
                Plateau | PlateauEdge | CavePlateau | StairsNorth | CaveLadderUp | CaveLadderDown
            )
        })
    {
        return Err(format!(
            "Zone {}: stairs need a standalone map without plateaus",
            plan.zone
        )
        .into());
    }
    let (w, h) = (plan.width(), plan.rows.len());
    let at = |x: i32, z: i32| {
        (x >= 0 && z >= 0 && x < w as i32 && z < h as i32).then(|| z as usize * w + x as usize)
    };
    let mut kinds: Vec<Kind> = (0..w * h)
        .map(|i| {
            let terrain = plan.rows[i / w][i % w].terrain();
            match terrain {
                Water | SeaRock => Kind::Water,
                Stairs => Kind::Stairs,
                Cliff | UpperCliff | CliffEntrance | CaveWall | CaveRim => Kind::Rock,
                Blocked if plan.rows[i / w][i % w].texture() == Some(mesh::BACKDROP) => Kind::Rock,
                _ if blocked[i] => Kind::Block,
                _ => Kind::Walk,
            }
        })
        .collect();
    // Doors and ladders are blocked for the mesh but the player stands there.
    for warp in &plan.warps {
        let i = warp.at[1] * w + warp.at[0];
        if kinds[i] == Kind::Rock {
            kinds[i] = Kind::Block;
        }
    }

    // Shape of each cell above its lowest corner.
    let mut shape = vec![[0f32; 4]; w * h];
    let mut used = vec![false; plan.relief.as_ref().map_or(0, |r| r.flights.len())];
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
                        plan.zone
                    )
                    .into());
                }
                seen[b * w + a] = true;
            }
        }
        let mut rise = deep as f32 / 2.;
        if let Some(spec) = &plan.relief {
            for (k, flight) in spec
                .flights
                .iter()
                .enumerate()
                .filter(|(_, f)| inside(f.at))
            {
                rise = flight.rise;
                used[k] = true;
            }
        }
        let step = rise / deep as f32;
        if step != 1. && step != 0.5 {
            return Err(format!(
                "Zone {}: the flight at ({x}, {z}) must climb 0.5 or 1 per row",
                plan.zone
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
            plan.zone
        )
        .into());
    }
    for slope in plan.relief.iter().flat_map(|r| &r.slopes) {
        let [x, z, sw, sh] = slope.bounds;
        let length = if matches!(slope.up, Side::North | Side::South) {
            sh
        } else {
            sw
        };
        let step = slope.rise / length as f32;
        if x + sw > w || z + sh > h || (step != 0.5 && step != 1.) {
            return Err(format!("Zone {}: invalid slope {:?}", plan.zone, slope.bounds).into());
        }
        for b in z..z + sh {
            for a in x..x + sw {
                if kinds[b * w + a] == Kind::Walk {
                    shape[b * w + a] = climb(slope.up, step);
                }
            }
        }
    }

    // Flood each stretch of ground and collect every disagreement.
    let ground = |i: usize| matches!(kinds[i], Kind::Walk | Kind::Stairs);
    let mut base: Vec<Option<f32>> = vec![None; w * h];
    let mut faults = Vec::new();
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
        }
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
            plan.zone,
            list.join(", ")
        )
        .into());
    }

    // A pond lies level with its lowest bank.
    let mut cells: Vec<Option<Corners>> = (0..w * h)
        .map(|i| base[i].map(|b| shape[i].map(|v| v + b)))
        .collect();
    for seed in 0..w * h {
        if kinds[seed] != Kind::Water || cells[seed].is_some() {
            continue;
        }
        let mut part = vec![seed];
        cells[seed] = Some([0.; 4]);
        let mut level = f32::MAX;
        let mut next = 0;
        while let Some(&i) = part.get(next) {
            next += 1;
            for (dx, dz, _, _) in SIDES {
                let Some(j) = at((i % w) as i32 + dx, (i / w) as i32 + dz) else {
                    continue;
                };
                if kinds[j] == Kind::Water && cells[j].is_none() {
                    cells[j] = Some([0.; 4]);
                    part.push(j);
                } else if ground(j) {
                    level = level.min(base[j].unwrap());
                }
            }
        }
        if level < f32::MAX {
            for i in part {
                cells[i] = Some([level; 4]);
            }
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
    let mut footprints: Vec<[usize; 4]> = plan.props.iter().map(|p| p.bounds).collect();
    for (z, row) in plan.rows.iter().enumerate() {
        for (x, cell) in row.iter().enumerate() {
            match cell.terrain() {
                Tree => footprints.push([x, z, 2, 2]),
                ForestTree => footprints.push([x, z, 3, 2]),
                _ => {}
            }
        }
    }
    for [x, z, fw, fh] in footprints {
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

    // Rock joins whatever touches it, then relaxes across the massif.
    let cw = w + 1;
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
            plan.zone,
            i % w,
            i / w,
            cells[i]
        )
        .into());
    }
    let cave = plan
        .rows
        .iter()
        .flatten()
        .any(|c| matches!(c.terrain(), CaveWall | CaveRim | CaveFloor));
    Ok(Some(Relief {
        width: w,
        cells,
        kinds,
        corners,
        cave,
    }))
}

impl Relief {
    /// Height at the centre of a tile.
    pub fn level(&self, x: usize, z: usize) -> f32 {
        self.cells[z * self.width + x].iter().sum::<f32>() / 4.
    }

    fn flat(&self, i: usize) -> bool {
        self.kinds[i] != Kind::Rock && self.cells[i].iter().all(|&y| y == self.cells[i][0])
    }

    /// Normal and distance indices of the walking plane, for the game's grid.
    pub fn plane(&self, x: usize, z: usize) -> (u32, u32) {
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
    pub fn apply(&self, mesh: &mut BTreeMap<String, Vec<mesh::Face>>, origin: [usize; 2]) {
        let [ox, oz] = origin.map(|v| v as f32);
        for faces in mesh.values_mut() {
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
                    for v in &mut q {
                        v[1] += self.height(owner, v[0], v[2]);
                        v[0] -= ox;
                        v[2] -= oz;
                    }
                    lifted.push((q, uv));
                }
            }
            *faces = lifted;
        }
        for z in origin[1]..origin[1] + 32 {
            for x in origin[0]..origin[0] + 32 {
                self.steps(mesh, x, z, [ox, oz]);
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
            let (high, low) = (edge(&self.cells[i], side), edge(&self.cells[j], back));
            if high[0] - low[0] < 0.02 && high[1] - low[1] < 0.02 {
                continue;
            }
            let ends = match side {
                Side::North => [[x + 1, z], [x, z]],
                Side::South => [[x, z + 1], [x + 1, z + 1]],
                Side::East => [[x + 1, z + 1], [x + 1, z]],
                Side::West => [[x, z], [x, z + 1]],
            };
            let flip = matches!(side, Side::North | Side::West);
            let pick = |e: [f32; 2]| if flip { [e[1], e[0]] } else { e };
            let (top, foot) = (pick(high), pick(low));
            let point = |k: usize, y: f32| [ends[k][0] as f32 - ox, y, ends[k][1] as f32 - oz];
            let u = ((x + z) % 2) as f32 * 16.;
            let (material, density) = if self.cave {
                (mesh::ROCK_FACE, 16.)
            } else {
                (mesh::CLIFF_FACE, 24.)
            };
            let v = |k: usize| (top[k] - foot[k]).max(0.) * density;
            mesh.entry(material.into()).or_default().push((
                [
                    point(0, foot[0].min(top[0])),
                    point(1, foot[1].min(top[1])),
                    point(1, top[1]),
                    point(0, top[0]),
                ],
                [[u, v(0)], [u + 16., v(1)], [u + 16., 0.], [u, 0.]],
            ));
        }
    }

    /// Ground next to water standing above it.
    pub fn high_banks(&self) -> Vec<([usize; 2], f32)> {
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

    pub fn range(&self) -> [f32; 2] {
        self.cells
            .iter()
            .flatten()
            .fold([0., 0.], |[a, b], &y| [f32::min(a, y), f32::max(b, y)])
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
